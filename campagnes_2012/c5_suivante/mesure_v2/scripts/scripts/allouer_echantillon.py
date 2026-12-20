#!/usr/bin/env python3
"""Plan de la campagne suivante : allocation minimale de l'échantillon par strate (délégation « intervalle-garanti », décision n° 2 de l'orchestration).

    python3 allouer_echantillon.py [--campagne DIR] [--resultats resultats_v2.json] [--sortie allocation.json] [--objectif-fr 0.03] [--objectif-en 0.03]
                                   [--repetitions 4000] [--repetitions-finales 10000] [--processus 4] [--graine 20261219]

NE TIRE RIEN : le programme calcule des effectifs n_h par strate à partir des effectifs N_h (par défaut ceux du 19/12 : echantillon/tirage.json) et d'hypothèses de taux
déclarées ; aucun couple n'est choisi, aucun jugement n'est lu (les taux « observés du 19/12 » viennent de `strates_clopper_pearson` de resultats_v2.json).

Diagnostic de la décision de l'orchestration : aucune méthode asymptotique ne couvre quand une strate de 72 % du volume n'a que 20 tirés (avec un taux vrai de 2 %, elle n'a
aucun juste 2 fois sur 3, et aucune estimation de variance ne voit ce qui n'est pas tiré). C'est un défaut du plan, pas de l'estimateur : ce programme corrige le plan.

Contraintes (allocation minimale par langue, strates = cellules de pondération, tirage simple sans remise dans chaque cellule) :
  (a) P(0 juste observé | taux de 2 %) <= 5 % dans toute strate de plus de 5 % du volume de la langue (probabilité hypergéométrique exacte, K = arrondi(2 % N_h)) ;
  (b) couverture simulée de l'intervalle de Korn-Graubard >= 93 % dans tous les scénarios (les 8 scénarios par langue du protocole § 5 : taux vrais 0 ; 0,5 ; 2 ; 10 % de S2,
      homogènes ou réalistes (S1 à 45 %), plus le scénario des taux observés du 19/12) ;
  (c) demi-largeur de l'intervalle GARANTI (Clopper-Pearson simultané, mesurer_v2.intervalle_garanti_precision) <= objectif (défaut 3 points, en fr et en en) ; la demi-largeur est
      l'ESPÉRANCE sur le tirage, dans chacune des hypothèses de taux (0,5 ; 2 ; 10 %, homogènes ou réalistes, et observés du 19/12 ; le taux 0 n'y figure pas).
  Planchers : 15 couples par strate (toute la strate si elle est plus petite) et 30 par strate de transition (gagné, perdu) ou toute la strate si elle est plus petite
  (PROTOCOLE_C5_SUIVANTE_RAPPEL.md § 5).

Méthode : étape 1 (analytique, exacte) : planchers, puis minimum de (a), puis algorithme glouton sur (c) (on augmente la strate qui réduit le plus l'espérance de demi-largeur par
couple ajouté, dans l'hypothèse la plus défavorable, jusqu'à satisfaire toutes les hypothèses), avec la forme littérale du garanti (somme W_h x demi-largeur CP à 1 - alpha/H) dont
l'espérance se calcule exactement (loi hypergéométrique). Étape 2 (simulation, graine publiée) : mise à l'échelle n_h = ceil(lambda n_h^1), lambda minimal au pas de 2 % tel que (b) et (c),
cette fois sur l'intervalle garanti publié (avec la boîte sur les poids) soient atteints dans la simulation ; vérification finale à 10^4 répétitions ; si un critère échoue, lambda est
augmenté d'un pas et la vérification refaite. Aucun repli : un critère non atteint à lambda maximal est déclaré (`atteint: false`), l'allocation reste celle calculée.
L'allocation est minimale à la précision de cette procédure (glouton + pas de lambda), non au sens d'un optimum exact.

Deux effectifs sont publiés (PROTOCOLE § 5 : « les couples déjà jugés le 19/12 comptent dans l'échantillon de leur strate ») : `n_h` = échantillon TOTAL de la strate (déjà jugés
compris) et `charge` = max(0, n_h - déjà jugés) = couples À JUGER ; leurs totaux sont `echantillon_total` et `charge_totale` (par langue, et au niveau de la sortie : fr, en, total).
Une strate dont les couples déjà jugés dépassent n_h a une charge nulle (son échantillon réel est alors plus grand que n_h : les critères n'en sont que mieux tenus).

Limites déclarées : le critère (c) vaut pour le domaine « langue entière » ; un filtre ou un état de lecture ne porte qu'une fraction des couples tirés et sera plus large ;
les populations sont celles du 19/12 (les effectifs de la campagne suivante les changeront : `--effectifs` pour les remplacer).
"""
import argparse
import concurrent.futures
import hashlib
import json
import math
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import mesurer_v2 as M  # noqa: E402

GRAINE = 20261219
ALPHA = 0.05
TAUX_HYPOTHESES = (0.005, 0.02, 0.10)
TAUX_PROTOCOLE = (0.0, 0.005, 0.02, 0.10)
TAUX_S1_REALISTE = 0.45
CAMPAGNE_19_12 = '/home/user/donnees/campagnes_1912/c5_ablations'
LAMBDA_MAX = 12.0
PAS_LAMBDA = 0.02


# ------------------------------------------------------------------ entrées
def lire_strates(camp, effectifs=None):
    """Retourne {langue: [{nom, N, n19}]} : effectifs de la population par cellule de tirage (19/12 par défaut) et nombre de couples déjà tirés et jugés alors (n19 :
    tous les jugements, indécidables compris : ils appartiennent à l'échantillon de la strate, qu'ils soient comptés ou non parmi les « couples jugés » J + F de la mesure)."""
    if effectifs:
        e = json.loads(pathlib.Path(effectifs).read_text(encoding='utf-8'))
        return {lg: [{'nom': nom, 'N': int(N), 'n19': int(e.get('deja_juges', {}).get(nom, 0))} for nom, N in sorted(d.items())] for lg, d in e['effectifs'].items()}
    t = json.loads((pathlib.Path(camp) / 'echantillon' / 'tirage.json').read_text(encoding='utf-8'))
    out = {}
    for nom, c in sorted(t['cellules'].items()):
        out.setdefault(nom.split('|')[0], []).append({'nom': nom, 'N': int(c['population']), 'n19': int(c['echantillon'])})
    return out


def taux_observes(resultats):
    """Taux observés du 19/12 par strate : justes / (justes + fausses) tirés (resultats_v2.json, strates_clopper_pearson)."""
    r = json.loads(pathlib.Path(resultats).read_text(encoding='utf-8'))['strates_clopper_pearson']
    return {nom: (c['juste'] / (c['juste'] + c['fausse']) if c['juste'] + c['fausse'] else 0.0) for nom, c in r.items()}


def hypotheses(strates, observes):
    """Hypothèses de taux : {nom: [taux par strate]} ; 'homogene' : même taux partout ; 'realiste' : S1 à 45 %, le reste au taux visé ; 'observe_19_12' : taux observés."""
    S1 = [('|S1|' in s['nom']) for s in strates]
    h = {}
    for t in TAUX_PROTOCOLE:
        h['homogene|%g' % t] = [t] * len(strates)
        h['realiste|%g' % t] = [TAUX_S1_REALISTE if s1 else t for s1 in S1]
    h['observe_19_12'] = [observes.get(s['nom'], 0.0) for s in strates]
    return h


def est_transition(nom):
    return '|gagne|' in nom or '|perdu|' in nom


# ------------------------------------------------------------------ étape 1 : calculs exacts
def lg_comb(a, b):
    return math.lgamma(a + 1) - math.lgamma(b + 1) - math.lgamma(a - b + 1)


def p_zero_juste(N, K, n):
    """P(0 juste dans un tirage de n couples sans remise d'une strate de N couples dont K justes) (hypergéométrique exacte)."""
    if n > N - K:
        return 0.0
    return math.exp(lg_comb(N - K, n) - lg_comb(N, n))


def n_min_zero_juste(N, taux, seuil=0.05):
    """Plus petit n tel que P(0 juste observé | K = arrondi(taux N)) <= seuil (borne exacte ; N si inatteignable)."""
    K = int(round(taux * N))
    lo, hi = 0, N
    while lo < hi:
        m = (lo + hi) // 2
        if p_zero_juste(N, K, m) <= seuil:
            hi = m
        else:
            lo = m + 1
    return lo


_CACHE_HW = {}


def esp_demi_largeur(N, K, n, q):
    """Espérance de la demi-largeur (U - L)/2 de l'intervalle de Clopper-Pearson (queue q de chaque côté) pour x justes parmi n tirés sans remise de N dont K justes
    (loi hypergéométrique exacte, fenêtre de 12 écarts-types). Strate entièrement tirée : 0."""
    if n >= N:
        return 0.0
    cle = (N, K, n, q)
    if cle in _CACHE_HW:
        return _CACHE_HW[cle]
    p = K / N
    sd = math.sqrt(max(n * p * (1 - p) * (N - n) / max(N - 1, 1), 0.0))
    mu = n * p
    xlo, xhi = max(0, n - (N - K), int(mu - 12 * sd) - 1), min(n, K, int(mu + 12 * sd) + 2)
    base = lg_comb(N, n)
    tot = acc = 0.0
    for x in range(xlo, xhi + 1):
        pm = math.exp(lg_comb(K, x) + lg_comb(N - K, n - x) - base)
        if pm < 1e-14:
            continue
        lo, hi = M.cp_queue(x, n, q)
        tot += pm
        acc += pm * (hi - lo) / 2.0
    r = _CACHE_HW[cle] = acc / tot
    return r


def demi_largeur_litterale(strates, n, K, q):
    """Espérance de la demi-largeur de l'intervalle garanti sous sa forme littérale : somme_h W_h x E[(U_h - L_h)/2], W_h = poids de volume de la strate."""
    Ntot = sum(s['N'] for s in strates)
    return sum(s['N'] / Ntot * esp_demi_largeur(s['N'], K[i], n[i], q) for i, s in enumerate(strates))


def etape1(strates, hyp, objectif, plancher, plancher_transition, part_grande=0.05, taux_a=0.02):
    """Planchers, minimum (a), glouton (c). Retourne (n, details)."""
    H = len(strates)
    q = ALPHA / (2.0 * H)
    Ntot = sum(s['N'] for s in strates)
    n = []
    det = []
    for s in strates:
        flo = min(s['N'], plancher_transition if est_transition(s['nom']) else plancher)
        a = n_min_zero_juste(s['N'], taux_a) if s['N'] / Ntot > part_grande else 0
        n.append(max(flo, a))
        det.append({'plancher': flo, 'minimum_a': a if a else None})
    Ks = {j: [int(round(t * s['N'])) for t, s in zip(taux, strates)] for j, taux in hyp.items()}
    cibles = [j for j in hyp if not j.endswith('|0')]               # le taux 0 ne sert qu'à (b)
    n_apres_a = list(n)
    while True:
        hw = {j: demi_largeur_litterale(strates, n, Ks[j], q) for j in cibles}
        pire = max(hw, key=hw.get)
        if hw[pire] <= objectif:
            break
        meilleur, gain_max = None, 0.0
        for i, s in enumerate(strates):
            if n[i] >= s['N']:
                continue
            n2 = min(s['N'], n[i] + max(1, int(round(0.05 * n[i]))))
            Ntot_ = Ntot
            g = s['N'] / Ntot_ * (esp_demi_largeur(s['N'], Ks[pire][i], n[i], q) - esp_demi_largeur(s['N'], Ks[pire][i], n2, q)) / (n2 - n[i])
            if g > gain_max:
                meilleur, gain_max = (i, n2), g
        if meilleur is None:                                          # plus rien ne réduit la demi-largeur de cette hypothèse : on prend la strate la plus grande restante
            restantes = [i for i, s in enumerate(strates) if n[i] < s['N']]
            if not restantes:
                break
            i = max(restantes, key=lambda i: strates[i]['N'])
            meilleur = (i, min(strates[i]['N'], n[i] + max(1, int(round(0.05 * n[i])))))
        n[meilleur[0]] = meilleur[1]
    hw = {j: demi_largeur_litterale(strates, n, Ks[j], q) for j in cibles}
    return n, {'strates': det, 'n_apres_a': n_apres_a, 'demi_largeur_litterale_attendue': hw, 'atteint': max(hw.values()) <= objectif}


def charge_nette(strates, n):
    """Couples À JUGER : somme des max(0, n_h - déjà jugés) (les couples déjà jugés comptent dans l'échantillon de leur strate, PROTOCOLE § 5)."""
    return sum(max(0, n[i] - s['n19']) for i, s in enumerate(strates))


def charge_c_seule(strates, hyp, objectif, plancher, plancher_transition):
    """Charge de l'étape 1 quand on ne retient QU'UNE hypothèse (lecture de ce qui coûte) : {hypothèse: charge}."""
    out = {}
    for j in hyp:
        if j.endswith('|0'):
            continue
        n, d = etape1(strates, {j: hyp[j]}, objectif, plancher, plancher_transition)
        out[j] = {'echantillon_total': sum(n), 'charge': charge_nette(strates, n), 'atteint': d['atteint']}
    return out


# ------------------------------------------------------------------ étape 2 : simulation
def graine_de(graine, nom):
    h = int(hashlib.sha256(nom.encode('utf-8')).hexdigest()[:12], 16)
    return np.random.default_rng([graine, h])


def simuler(args):
    """Un scénario de taux, une allocation : couverture de Korn-Graubard, du garanti, espérance de la demi-largeur du garanti (et de sa forme littérale)."""
    nom, N, n, taux, reps, graine = args
    N, n = np.array(N), np.array(n)
    K = np.rint(np.array(taux) * N).astype(np.int64)
    P_vrai = K.sum() / N.sum()
    rng = graine_de(graine, nom + '|' + ','.join(map(str, n.tolist())))
    zeros = np.zeros(len(N), dtype=np.int64)
    kg_ok = cp_ok = 0
    hw = hwl = 0.0
    sous_objectif = 0
    for _ in range(reps):
        J = rng.hypergeometric(K, N - K, n)
        F = n - J
        iv = M.intervalles_precision(J, F, n, N)
        lo, hi = iv['kg']['intervalle']
        kg_ok += int(lo <= P_vrai <= hi)
        ig = M.intervalle_garanti_precision(J, F, zeros, N)
        cp_ok += int(ig['intervalle'][0] <= P_vrai <= ig['intervalle'][1])
        hw += (ig['intervalle'][1] - ig['intervalle'][0]) / 2.0
        hwl += (ig['precision_litterale'][1] - ig['precision_litterale'][0]) / 2.0
    return {'scenario': nom, 'precision_vraie': float(P_vrai), 'repetitions': reps, 'couverture_korn_graubard': kg_ok / reps, 'couverture_garanti': cp_ok / reps,
            'demi_largeur_moyenne_garanti': hw / reps, 'demi_largeur_moyenne_garanti_litteral': hwl / reps}


def evaluer(ex, strates, hyp, n, reps, graine, objectif, critere_kg):
    """Simule tous les scénarios pour l'allocation n ; retourne (résultats par scénario, (b) atteint, (c) atteint)."""
    N = [s['N'] for s in strates]
    jobs = [(nom, N, list(n), taux, reps, graine) for nom, taux in hyp.items()]
    res = list(ex.map(simuler, jobs))
    b = all(r['couverture_korn_graubard'] >= critere_kg for r in res)
    c = all(r['demi_largeur_moyenne_garanti'] <= objectif for r in res if not r['scenario'].endswith('|0'))
    return res, b, c


def mettre_a_l_echelle(strates, n1, lam, planchers):
    return [min(s['N'], max(planchers[i], int(math.ceil(lam * n1[i] - 1e-9)))) for i, s in enumerate(strates)]


def etape2(ex, strates, hyp, n1, planchers, objectif, critere_kg, reps, reps_finales, graine):
    """lambda minimal au pas de 2 % tel que (b) et (c) tiennent à `reps` répétitions, puis vérification à `reps_finales` (lambda augmenté d'un pas tant qu'elle échoue)."""
    historique = []

    def essai(lam, r):
        n = mettre_a_l_echelle(strates, n1, lam, planchers)
        res, b, c = evaluer(ex, strates, hyp, n, r, graine, objectif, critere_kg)
        historique.append({'lambda': lam, 'echantillon_total': sum(n), 'charge': charge_nette(strates, n), 'repetitions': r, 'b': b, 'c': c,
                           'couverture_kg_minimale': min(x['couverture_korn_graubard'] for x in res),
                           'demi_largeur_garanti_maximale': max(x['demi_largeur_moyenne_garanti'] for x in res if not x['scenario'].endswith('|0'))})
        return n, res, b, c
    lam = 1.0
    n, res, b, c = essai(lam, reps)
    # recherche par paliers de 10 % puis dichotomie au pas de 2 %
    bas = None
    while not (b and c) and lam < LAMBDA_MAX:
        bas = lam
        lam = round(lam * 1.1, 4)
        n, res, b, c = essai(lam, reps)
    if b and c and bas is not None:
        lo, hi = bas, lam
        while hi - lo > PAS_LAMBDA * lo:
            mid = round((lo + hi) / 2, 4)
            n_m, res_m, b_m, c_m = essai(mid, reps)
            if b_m and c_m:
                hi, n, res = mid, n_m, res_m
            else:
                lo = mid
        lam = hi
    atteint = b and c
    n, res, b, c = essai(lam, reps_finales)
    while not (b and c) and lam < LAMBDA_MAX:
        lam = round(lam * (1 + PAS_LAMBDA), 4)
        n, res, b, c = essai(lam, reps_finales)
    return n, res, lam, b, c, historique


# ------------------------------------------------------------------ sortie
def table_markdown(lang, d):
    lignes = ['| strate | N_h | part du volume | déjà jugés (19/12) | n_h (échantillon total) | charge (couples à juger) | contrainte déterminante |', '|---|---|---|---|---|---|---|']
    for s in d['strates']:
        lignes.append('| %s | %d | %s %% | %d | %d | %d | %s |' % (s['strate'], s['N_h'], ('%.2f' % (100 * s['part_du_volume'])).replace('.', ','), s['deja_juges_19_12'], s['n_h'], s['charge'], s['contrainte_determinante']))
    lignes.append('| **total %s** | %d | 100 %% | %d | %d | **%d** | |' % (lang, d['N_total'], d['deja_juges_19_12_total'], d['echantillon_total'], d['charge_totale']))
    return '\n'.join(lignes)


def main(argv=None):
    ap = argparse.ArgumentParser(description="Allocation minimale de l'échantillon par strate (ne tire rien)")
    ap.add_argument('--campagne', default=CAMPAGNE_19_12, help="campagne du 19/12 (lecture seule) : effectifs des strates (echantillon/tirage.json)")
    ap.add_argument('--effectifs', default=None, help="JSON {\"effectifs\": {\"fr\": {strate: N_h}, \"en\": {...}}, \"deja_juges\": {strate: n}} qui remplace les effectifs du 19/12")
    ap.add_argument('--resultats', default=str(pathlib.Path(__file__).resolve().parent.parent / 'resultats_v2.json'), help="resultats_v2.json : taux observés du 19/12 par strate")
    ap.add_argument('--sortie', default='allocation.json')
    ap.add_argument('--table', default=None, help="table (strate, N_h, n_h, charge) en Markdown (défaut : la sortie avec l'extension .md)")
    ap.add_argument('--objectif-fr', type=float, default=0.03, help="demi-largeur visée du garanti, en proportion (0,03 = 3 points)")
    ap.add_argument('--objectif-en', type=float, default=0.03)
    ap.add_argument('--plancher', type=int, default=15)
    ap.add_argument('--plancher-transition', type=int, default=30)
    ap.add_argument('--critere-kg', type=float, default=0.93)
    ap.add_argument('--repetitions', type=int, default=4000, help="répétitions de la recherche de lambda")
    ap.add_argument('--repetitions-finales', type=int, default=10000)
    ap.add_argument('--processus', type=int, default=4)
    ap.add_argument('--graine', type=int, default=GRAINE)
    a = ap.parse_args(argv)
    strates_l = lire_strates(a.campagne, a.effectifs)
    observes = taux_observes(a.resultats)
    objectifs = {'fr': a.objectif_fr, 'en': a.objectif_en}
    sortie = {'version': 'allocation_v1', 'ne_tire_rien': True, 'graine': a.graine,
              'parametres': {'objectif_demi_largeur': objectifs, 'plancher': a.plancher, 'plancher_transition': a.plancher_transition, 'critere_couverture_kg': a.critere_kg,
                             'a': "P(0 juste | taux 2 %) <= 5 % dans toute strate de plus de 5 % du volume", 'repetitions_recherche': a.repetitions, 'repetitions_finales': a.repetitions_finales,
                             'alpha': ALPHA, 'taux_des_hypotheses': list(TAUX_HYPOTHESES), 'taux_s1_realiste': TAUX_S1_REALISTE},
              'source_des_effectifs': a.effectifs or (a.campagne + '/echantillon/tirage.json'), 'source_des_taux_observes': a.resultats, 'langues': {}}
    with concurrent.futures.ProcessPoolExecutor(max_workers=a.processus) as ex:
        for lg in sorted(strates_l):
            strates = strates_l[lg]
            hyp = hypotheses(strates, observes)
            Ntot = sum(s['N'] for s in strates)
            planchers = [min(s['N'], a.plancher_transition if est_transition(s['nom']) else a.plancher) for s in strates]
            n1, det1 = etape1(strates, hyp, objectifs[lg], a.plancher, a.plancher_transition)
            n, res, lam, b, c, hist = etape2(ex, strates, hyp, n1, planchers, objectifs[lg], a.critere_kg, a.repetitions, a.repetitions_finales, a.graine)
            ok_a = all(p_zero_juste(s['N'], int(round(0.02 * s['N'])), n[i]) <= 0.05 for i, s in enumerate(strates) if s['N'] / Ntot > 0.05)
            lignes = []
            for i, s in enumerate(strates):
                base = max(planchers[i], det1['strates'][i]['minimum_a'] or 0)
                if n[i] >= s['N']:
                    cause = 'strate entière'
                else:
                    cause = ('(a)' if det1['strates'][i]['minimum_a'] and base == det1['strates'][i]['minimum_a'] and base > planchers[i] else 'plancher') if n1[i] <= base else '(c) glouton'
                    if n[i] > n1[i]:
                        cause += (" x échelle %g (simulation : (b) et (c) sur le garanti publié)" % lam).replace('.', ',')
                lignes.append({'strate': s['nom'], 'N_h': s['N'], 'part_du_volume': s['N'] / Ntot, 'deja_juges_19_12': s['n19'], 'n_h': n[i], 'charge': max(0, n[i] - s['n19']), 'plancher': planchers[i],
                               'minimum_a': det1['strates'][i]['minimum_a'], 'n_etape_1': n1[i], 'contrainte_determinante': cause,
                               'p_zero_juste_taux_2_pour_cent': p_zero_juste(s['N'], int(round(0.02 * s['N'])), n[i]), 'tirage_complet': n[i] >= s['N']})
            sortie['langues'][lg] = {
                'N_total': Ntot, 'nombre_de_strates': len(strates), 'objectif_demi_largeur': objectifs[lg], 'echantillon_total': sum(n), 'charge_totale': charge_nette(strates, n), 'deja_juges_19_12_total': sum(s['n19'] for s in strates),
                'strates': lignes, 'lambda': lam,
                'controles': {'a_atteint': ok_a, 'b_atteint': b, 'c_atteint': c, 'atteint': bool(ok_a and b and c),
                              'b': "couverture simulée de l'intervalle de Korn-Graubard >= %.0f %% dans tous les scénarios (%d répétitions)" % (100 * a.critere_kg, a.repetitions_finales),
                              'c': "espérance simulée de la demi-largeur du garanti <= objectif dans les hypothèses (0,5 ; 2 ; 10 % homogène et réaliste ; observés)"},
                'simulation_finale': res, 'historique_de_la_mise_a_l_echelle': hist, 'etape_1': {'echantillon_total': sum(n1), 'charge': charge_nette(strates, n1), 'n': n1, 'demi_largeur_litterale_attendue': det1['demi_largeur_litterale_attendue']},
                'charge_c_seule_par_hypothese_forme_litterale': charge_c_seule(strates, hyp, objectifs[lg], a.plancher, a.plancher_transition),
                'sensibilite_a_l_objectif_etape_1': {('%g' % o): {'echantillon_total': sum(n_o), 'charge': charge_nette(strates, n_o)}
                                                     for o, n_o in ((o, etape1(strates, hyp, o, a.plancher, a.plancher_transition)[0]) for o in (0.02, 0.03, 0.05, 0.10))}}
    sortie['charge_totale'] = {lg: d['charge_totale'] for lg, d in sortie['langues'].items()}
    sortie['charge_totale']['total'] = sum(sortie['charge_totale'].values())
    sortie['echantillon_total'] = {lg: d['echantillon_total'] for lg, d in sortie['langues'].items()}
    sortie['echantillon_total']['total'] = sum(sortie['echantillon_total'].values())
    sortie['atteint'] = all(d['controles']['atteint'] for d in sortie['langues'].values())
    pathlib.Path(a.sortie).write_text(json.dumps(sortie, ensure_ascii=False, indent=1, sort_keys=True) + '\n', encoding='utf-8')
    md = ['# Allocation proposée pour la campagne suivante (ne tire rien)\n']
    for lg, d in sortie['langues'].items():
        md.append(('## %s (objectif de demi-largeur : %g points, lambda %g, tous les contrôles : %s)\n' % (lg, 100 * d['objectif_demi_largeur'], d['lambda'], d['controles']['atteint'])).replace('.', ','))
        md.append(table_markdown(lg, d) + '\n')
    md.append('Échantillon total (n_h, couples déjà jugés compris) : %s. Charge totale (couples à juger = n_h moins les couples déjà jugés, au moins 0 par strate) : %s. '
              'Tous les critères atteints : %s.\n' % (', '.join('%s %d' % (k, v) for k, v in sortie['echantillon_total'].items()),
                                                    ', '.join('%s %d' % (k, v) for k, v in sortie['charge_totale'].items()), sortie['atteint']))
    pathlib.Path(a.table or str(pathlib.Path(a.sortie).with_suffix('.md'))).write_text('\n'.join(md), encoding='utf-8')
    print('\n'.join(md))
    if not sortie['atteint']:
        sys.stderr.write("CRITÈRE(S) NON ATTEINT(S) à lambda maximal : voir controles de allocation.json (rien n'est ajusté)\n")
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
