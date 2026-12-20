#!/usr/bin/env python3
"""Validation des intervalles par couverture simulée (PROTOCOLE_C5_SUIVANTE_RAPPEL.md § 5, « Validation de l'estimateur » ; § 6 pour R_f).

    python3 simuler_couverture.py [--campagne DIR] [--sortie couverture.json] [--repetitions 10000] [--tirages 10000] [--graine 20261219] [--processus 4]

Règle du § 5 : couverture simulée sur des populations synthétiques aux strates de c5, avec des taux vrais de 0 ; 0,5 % ; 2 % ; 10 %. Critère :
couverture >= 93 % pour un intervalle nominal de 95 %. Un échec bloque la campagne et remonte : le programme écrit le résultat tel quel et sort avec le code 1.
Rien n'est ajusté pour faire passer le critère. Critère complémentaire de la délégation « intervalle-kg » : l'estimation ponctuelle est toujours dans l'intervalle.

Méthodes comparées pour la précision (mêmes tirages, mêmes 16 scénarios que la première validation, qui n'avait que la première) :
  beta_jeffreys    combinaison de tirages Beta de Jeffreys par strate (§ 5 du projet 0.1) : l'intervalle principal du premier jet, NON VALIDÉ (couverture 42,5 %) ;
  korn_graubard    Clopper-Pearson à taille effective (Korn et Graubard 1998), variance de Horvitz-Thompson stratifiée par linéarisation ;
  wilson_n_eff     intervalle de Wilson à la même taille effective (comparaison).
  clopper_pearson_bonferroni   intervalle simultané de Clopper-Pearson (Bonferroni), GARANTI par construction (délégation « intervalle-garanti ») : critère de 95 % (le niveau nominal) ;
  clopper_pearson_litteral     la même construction à la lettre de la décision d'orchestration (borne = somme W_h L_h, somme W_h U_h, niveau 1 - alpha/H par strate) : variante publiée, NON candidate
                               (sans indécidable elle coïncide avec la précédente à l'effet près de la boîte sur les poids ; avec des indécidables elle ne garantit pas P = J / (J + F)).
Le bootstrap par texte n'est PAS simulé : les populations synthétiques n'ont pas de textes (pas de grappe) ; il reste publié comme intervalle secondaire.
Choix de la méthode principale (règle de la délégation) : celle qui satisfait le critère dans tous les scénarios ; si plusieurs, la plus étroite en moyenne
(largeur moyenne des scénarios) ; si aucune, aucun choix : `methode_retenue` vaut null et le programme sort avec le code 1.

Plan de la simulation (précision)
- Strates : les cellules de tirage de c5 (échantillon/tirage.json : population N_h et effectif tiré n_h), séparément pour le français et pour l'anglais.
- Populations vraies : dans la strate h, K_h = arrondi(taux x N_h) couples justes (population finie fixée) ; la précision vraie est somme K_h / somme N_h.
  Deux dispositifs de taux : « homogene » (le même taux dans toutes les strates) et « realiste » (les strates S1 à 45 %, les strates S2 au taux visé :
  S1 est l'ensemble des appuis lexicaux directs, 40 à 50 % de justes en c5).
- Échantillons : tirage sans remise de n_h couples par strate (loi hypergéométrique), tous jugés juste ou fausse (pas d'indécidable).
- Estimateurs : mesurer_v2.combinaison_beta / bornes_precision (Beta), mesurer_v2.intervalles_precision (Korn-Graubard, Wilson) : le code même du programme de mesure.
- Mesures : couverture de la précision vraie, part sous la borne basse et au-dessus de la borne haute, largeur moyenne, fréquence de l'estimation ponctuelle
  hors de l'intervalle, part des répétitions où n_eff = n par défaut (p estimé nul ou variance nulle), couverture de Clopper-Pearson par strate.

Plan de la simulation (R_f, § 6)
- Domaine : couples de E7 dans C (par langue) ; filtres A-c, A-pref (fr, en) et A-lex (fr) ; strates = cellules de tirage ; par cellule, les effectifs gardés / écartés
  exacts de la population (mesurer_v2.Donnees), le reste de la cellule est hors du domaine. Le tirage de n_h couples par cellule est sans remise (hypergéométrique
  à trois classes : gardés, écartés, hors domaine).
- Taux vrais, mêmes dispositifs que ci-dessus (S1 à 45 % et S2 au taux visé, ou homogène) ; R_f vrai = J_garde / (J_garde + J_ecarte) de la population simulée ;
  « homogene » à 0 % est exclu (R_f vrai indéfini : 0 / 0).
- Méthodes : composantes_alpha_0.05 et composantes_alpha_0.025 (Korn-Graubard de J_garde et J_ecarte séparément, encadrement monotone, niveau bilatéral de chaque
  composante 5 % ou 2,5 % : mesurer_v2.intervalle_rapport_filtre), kg_direct (Korn-Graubard du rapport R_f lui-même, n = justes tirés).
- Les répétitions où R_f estimé est indéfini (aucun juste tiré dans le domaine) sont comptées à part (`non_estimable`) ; la couverture est celle des répétitions estimables.
Graine publiée : 20261219 (numpy.random.default_rng([graine, h(scénario)])).
"""
import argparse
import concurrent.futures
import hashlib
import json
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import mesurer_v2 as M       # noqa: E402

GRAINE = 20261219
TAUX = (0.0, 0.005, 0.02, 0.10)
CRITERE = 0.93
METHODES = ('beta_jeffreys', 'korn_graubard', 'wilson_n_eff', 'clopper_pearson_bonferroni', 'clopper_pearson_litteral')
CANDIDATES = ('beta_jeffreys', 'korn_graubard', 'wilson_n_eff', 'clopper_pearson_bonferroni')       # la règle de choix ne retient que ces méthodes
CRITERES = {'clopper_pearson_bonferroni': 0.95, 'clopper_pearson_litteral': 0.95}                   # garantie : le niveau nominal ; les autres : CRITERE (93 %)
METHODES_RF = ('composantes_alpha_0.05', 'composantes_alpha_0.025', 'kg_direct')
FILTRES_RF = (('fr', 'A-c'), ('en', 'A-c'), ('fr', 'A-pref'), ('en', 'A-pref'), ('fr', 'A-lex'))


def strates_de(camp, langue):
    t = json.loads((camp / 'echantillon' / 'tirage.json').read_text(encoding='utf-8'))
    out = []
    for nom, c in sorted(t['cellules'].items()):
        if nom.startswith(langue + '|'):
            out.append({'nom': nom, 'N': int(c['population']), 'n': int(c['echantillon']), 'S1': '|S1|' in nom})
    return out


def graine_de(graine, nom):
    h = int(hashlib.sha256(nom.encode('utf-8')).hexdigest()[:12], 16)
    return np.random.default_rng([graine, h])


def un_scenario(args):
    """Précision : une langue, un dispositif, un taux."""
    langue, dispositif, taux, strates, reps, tirages, graine = args
    nom = '%s|%s|%s' % (langue, dispositif, taux)
    rng = graine_de(graine, nom)
    N = np.array([s['N'] for s in strates])
    n = np.array([s['n'] for s in strates])
    S1 = np.array([s['S1'] for s in strates])
    t_h = np.where(S1, 0.45, taux) if dispositif == 'realiste' else np.full(len(strates), taux)
    K = np.rint(t_h * N).astype(int)
    P_vrai = K.sum() / N.sum()
    w = N / n
    acc = {m: {'couvre': 0, 'sous': 0, 'largeur': 0.0, 'ponct_hors': 0} for m in METHODES}
    zeros = np.zeros(len(strates), dtype=np.int64)
    justes_vrais = int(K.sum())
    justes_couverts = 0
    n_eff_defaut = 0
    plafonne = 0
    cp_ok = np.zeros(len(strates))
    cp_n = np.zeros(len(strates))
    biais_post = 0.0
    biais_pt = 0.0
    for _ in range(reps):
        J = rng.hypergeometric(K, N - K, n)
        F = n - J
        Jt, Nh = M.combinaison_beta(J, F, w, rng, tirages)
        pe = float((w * J).sum() / (w * (J + F)).sum())
        iv = M.intervalles_precision(J, F, n, N)
        assert abs(iv['p'] - pe) < 1e-12, 'estimation ponctuelle différente de celle du programme de mesure'
        biais_post += float((Jt / Nh).mean()) - P_vrai
        biais_pt += pe - P_vrai
        n_eff_defaut += int(iv['kg']['n_eff_par_defaut'])
        plafonne += int(iv['kg']['plafonne_a_n'])
        ig = M.intervalle_garanti_precision(J, F, zeros, N)          # intervalle brut (sans extension pour inclure l'estimation ponctuelle)
        ij = M.intervalle_garanti_justes(J, F, zeros, N)
        justes_couverts += int(ij['intervalle'][0] <= justes_vrais <= ij['intervalle'][1])
        for m, (lo, hi) in (('beta_jeffreys', M.bornes_precision(Jt, Nh, int(J.sum()), int(F.sum()))), ('korn_graubard', tuple(iv['kg']['intervalle'])),
                            ('wilson_n_eff', tuple(iv['wilson'])), ('clopper_pearson_bonferroni', tuple(ig['intervalle'])),
                            ('clopper_pearson_litteral', tuple(ig['precision_litterale']))):
            a = acc[m]
            a['couvre'] += int(lo <= P_vrai <= hi)
            a['sous'] += int(P_vrai < lo)
            a['largeur'] += hi - lo
            a['ponct_hors'] += int(not (lo <= pe <= hi))
        for i in range(len(strates)):                        # Clopper-Pearson de la strate : couverture du taux de la strate
            cp = M.cp_binom_upper_lower(int(J[i]), int(n[i]))
            cp_n[i] += 1
            cp_ok[i] += int(cp[0] <= K[i] / N[i] <= cp[1])
    meth = {}
    for m, a in acc.items():
        meth[m] = {'couverture': a['couvre'] / reps, 'verite_sous_la_borne_basse': a['sous'] / reps,
                   'verite_au_dessus_de_la_borne_haute': (reps - a['couvre'] - a['sous']) / reps,
                   'largeur_moyenne': a['largeur'] / reps, 'estimation_ponctuelle_hors_intervalle': a['ponct_hors'] / reps,
                   'critere_couverture_atteint': a['couvre'] / reps >= CRITERES.get(m, CRITERE), 'ponctuelle_toujours_dans_l_intervalle': a['ponct_hors'] == 0}
    return {'langue': langue, 'dispositif': dispositif, 'taux_vrai_S2': taux, 'precision_vraie': float(P_vrai), 'repetitions': reps, 'methodes': meth,
            'couverture_justes_totaux_clopper_pearson_bonferroni': justes_couverts / reps,
            'part_n_eff_par_defaut_korn_graubard': n_eff_defaut / reps, 'part_n_eff_plafonne_a_n_korn_graubard': plafonne / reps,
            'biais_moyen_moyenne_a_posteriori_beta': biais_post / reps, 'biais_moyen_estimation_ponctuelle': biais_pt / reps,
            'couverture_clopper_pearson_par_strate_min': float((cp_ok / cp_n).min()), 'couverture_clopper_pearson_par_strate_moyenne': float((cp_ok / cp_n).mean()),
            'strates': len(strates)}


TAUX_INDECIDABLES = {'indecidables_en_S2': (0.0, 0.10), 'indecidables_en_S1': (0.30, 0.0)}      # part d'indécidables (S1, S2) dans la population


def un_scenario_indecidables(args):
    """Précision J / (J + F) avec des indécidables dans la population (la simulation du protocole n'en a pas) : deux dispositifs, où la part d'indécidables diffère entre S1 et S2
    (elle fausse alors la lecture « précision = moyenne des taux de strate pondérée par le volume »). Seules les deux variantes de Clopper-Pearson sont évaluées : les autres
    estimateurs sont ceux du protocole, sans indécidable simulé. Les indécidables sont tirés d'abord (loi hypergéométrique), puis les justes parmi les jugés restants."""
    langue, dispositif, taux, strates, reps, graine = args
    nom = 'IND|%s|%s|%s' % (langue, dispositif, taux)
    rng = graine_de(graine, nom)
    N = np.array([s['N'] for s in strates])
    n = np.array([s['n'] for s in strates])
    S1 = np.array([s['S1'] for s in strates])
    u_S1, u_S2 = TAUX_INDECIDABLES[dispositif]
    U = np.rint(np.where(S1, u_S1, u_S2) * N).astype(np.int64)
    Mj = N - U                                                    # couples jugés de la population, par strate
    t_h = np.where(S1, 0.45, taux)
    K = np.rint(t_h * Mj).astype(np.int64)
    P_vrai = K.sum() / Mj.sum()
    P_vol = float((N * np.where(Mj > 0, K / np.maximum(Mj, 1), 0.0)).sum() / N.sum())     # lecture « moyenne pondérée par le volume » (sans correction des indécidables)
    w = N / n
    acc = {m: {'couvre': 0, 'sous': 0, 'largeur': 0.0, 'ponct_hors': 0, 'couvre_vol': 0} for m in ('clopper_pearson_bonferroni', 'clopper_pearson_litteral')}
    justes_vrais = int(K.sum())
    justes_couverts = 0
    for _ in range(reps):
        Iu = rng.hypergeometric(U, N - U, n)
        J = rng.hypergeometric(K, Mj - K, n - Iu)
        F = n - Iu - J
        if (J + F).sum() == 0:
            continue
        pe = float((w * J).sum() / (w * (J + F)).sum())
        ig = M.intervalle_garanti_precision(J, F, Iu, N)
        ij = M.intervalle_garanti_justes(J, F, Iu, N)
        justes_couverts += int(ij['intervalle'][0] <= justes_vrais <= ij['intervalle'][1])
        for m, (lo, hi) in (('clopper_pearson_bonferroni', tuple(ig['intervalle'])), ('clopper_pearson_litteral', tuple(ig['precision_litterale']))):
            a = acc[m]
            a['couvre'] += int(lo <= P_vrai <= hi)
            a['couvre_vol'] += int(lo <= P_vol <= hi)
            a['sous'] += int(P_vrai < lo)
            a['largeur'] += hi - lo
            a['ponct_hors'] += int(not (lo <= pe <= hi))
    meth = {m: {'couverture': a['couvre'] / reps, 'verite_sous_la_borne_basse': a['sous'] / reps, 'verite_au_dessus_de_la_borne_haute': (reps - a['couvre'] - a['sous']) / reps,
                'couverture_de_la_moyenne_ponderee_par_le_volume': a['couvre_vol'] / reps, 'largeur_moyenne': a['largeur'] / reps,
                'estimation_ponctuelle_hors_intervalle': a['ponct_hors'] / reps, 'critere_couverture_atteint': a['couvre'] / reps >= CRITERES[m]} for m, a in acc.items()}
    return {'langue': langue, 'dispositif': dispositif, 'taux_vrai_S2': taux, 'part_indecidables_S1_S2': [u_S1, u_S2], 'precision_vraie': float(P_vrai),
            'moyenne_ponderee_par_le_volume': P_vol, 'repetitions': reps, 'methodes': meth, 'couverture_justes_totaux': justes_couverts / reps}


def un_scenario_rf(args):
    """R_f : une langue, un filtre, un dispositif, un taux. cellules = liste de dicts {nom, N, n, Nk, Nd}."""
    langue, filtre, dispositif, taux, cellules, reps, graine = args
    nom = 'Rf|%s|%s|%s|%s' % (langue, filtre, dispositif, taux)
    rng = graine_de(graine, nom)
    N = np.array([c['N'] for c in cellules])
    n = np.array([c['n'] for c in cellules])
    Nk = np.array([c['Nk'] for c in cellules])
    Nd = np.array([c['Nd'] for c in cellules])
    No = N - Nk - Nd
    S1 = np.array(['|S1|' in c['nom'] for c in cellules])
    t_h = np.where(S1, 0.45, taux) if dispositif == 'realiste' else np.full(len(cellules), taux)
    Kk = np.rint(t_h * Nk).astype(np.int64)
    Kd = np.rint(t_h * Nd).astype(np.int64)
    Jg_v, Je_v = int(Kk.sum()), int(Kd.sum())
    R_vrai = Jg_v / (Jg_v + Je_v)
    Vg, Ve = int(Nk.sum()), int(Nd.sum())
    # tirage par répétition et par cellule : (gardés, écartés, hors domaine) puis justes dans les gardés et les écartés tirés
    k = rng.hypergeometric(np.broadcast_to(Nk, (reps, len(N))), np.broadcast_to(N - Nk, (reps, len(N))), np.broadcast_to(n, (reps, len(N))))
    d = rng.hypergeometric(np.broadcast_to(Nd, (reps, len(N))), np.broadcast_to(No, (reps, len(N))), n - k)
    jk = rng.hypergeometric(np.broadcast_to(Kk, (reps, len(N))), np.broadcast_to(Nk - Kk, (reps, len(N))), k)
    jd = rng.hypergeometric(np.broadcast_to(Kd, (reps, len(N))), np.broadcast_to(Nd - Kd, (reps, len(N))), d)
    acc = {m: {'couvre': 0, 'sous': 0, 'largeur': 0.0, 'ponct_hors': 0, 'estimable': 0, 'intervalle_indefini': 0} for m in METHODES_RF}
    non_estimable = 0
    for r in range(reps):
        Jg_c, Je_c = jk[r], jd[r]
        if (Jg_c.sum() + Je_c.sum()) == 0:
            non_estimable += 1
            continue
        pe = None
        for m in METHODES_RF:
            a = acc[m]
            if m == 'kg_direct':
                p, V, den = M.rapport_ht(Jg_c, Je_c, n, N)
                kg = M.korn_graubard(p, V, int(Jg_c.sum() + Je_c.sum()), int(((Jg_c + Je_c) > 0).sum()))
                lo, hi = kg['intervalle']
                pe = p
            else:
                al = float(m.split('_')[-1])
                ir = M.intervalle_rapport_filtre(Jg_c, k[r], Je_c, d[r], n, N, Vg, Ve, al)
                pe = ir['R_f_point']
                lo, hi = ir['R_f']
                if lo is None or hi is None:
                    a['intervalle_indefini'] += 1
                    continue
            a['estimable'] += 1
            a['couvre'] += int(lo <= R_vrai <= hi)
            a['sous'] += int(R_vrai < lo)
            a['largeur'] += hi - lo
            a['ponct_hors'] += int(not (lo <= pe <= hi))
    meth = {}
    for m, a in acc.items():
        e = a['estimable']
        meth[m] = {'couverture': a['couvre'] / e if e else None, 'verite_sous_la_borne_basse': a['sous'] / e if e else None,
                   'verite_au_dessus_de_la_borne_haute': (e - a['couvre'] - a['sous']) / e if e else None,
                   'largeur_moyenne': a['largeur'] / e if e else None, 'estimation_ponctuelle_hors_intervalle': a['ponct_hors'] / e if e else None,
                   'intervalle_indefini': a['intervalle_indefini'],
                   'critere_couverture_atteint': bool(e and a['couvre'] / e >= CRITERE), 'ponctuelle_toujours_dans_l_intervalle': bool(e and a['ponct_hors'] == 0)}
    return {'langue': langue, 'filtre': filtre, 'dispositif': dispositif, 'taux_vrai_S2': taux, 'R_f_vrai': R_vrai, 'J_garde_vrai': Jg_v, 'J_ecarte_vrai': Je_v,
            'repetitions': reps, 'non_estimable': non_estimable, 'part_non_estimable': non_estimable / reps, 'methodes': meth}


def resume_methodes(scenarios, noms, cle_scenario, candidates=None):
    """Pour chaque méthode : couverture minimale et son scénario, ponctuelle hors max, largeur moyenne, critère atteint partout ; puis la règle de choix."""
    out = {}
    for m in noms:
        pires = min(scenarios, key=lambda s: (s['methodes'][m]['couverture'] if s['methodes'][m]['couverture'] is not None else 2.0))
        c_min = pires['methodes'][m]['couverture']
        hors_max = max((s['methodes'][m]['estimation_ponctuelle_hors_intervalle'] or 0.0) for s in scenarios)
        larg = [s['methodes'][m]['largeur_moyenne'] for s in scenarios if s['methodes'][m]['largeur_moyenne'] is not None]
        en_echec = [dict(cle_scenario(s), couverture=s['methodes'][m]['couverture'], ponctuelle_hors=s['methodes'][m]['estimation_ponctuelle_hors_intervalle'])
                    for s in scenarios if not (s['methodes'][m]['critere_couverture_atteint'] and s['methodes'][m]['ponctuelle_toujours_dans_l_intervalle'])]
        out[m] = {'critere_de_couverture': CRITERES.get(m, CRITERE), 'candidate': candidates is None or m in candidates, 'couverture_minimale': c_min, 'scenario_du_minimum': cle_scenario(pires), 'ponctuelle_hors_intervalle_max': hors_max,
                  'largeur_moyenne_sur_les_scenarios': float(np.mean(larg)), 'scenarios_en_echec': en_echec, 'critere_atteint_partout': not en_echec}
    ok = [m for m in noms if out[m]['critere_atteint_partout'] and out[m]['candidate']]
    retenue = min(ok, key=lambda m: out[m]['largeur_moyenne_sur_les_scenarios']) if ok else None
    return out, retenue


def structure_rf(camp):
    """Effectifs exacts gardés / écartés par cellule de tirage, pour chaque (langue, filtre), dans le domaine « E7 dans C »."""
    D = M.Donnees(camp)
    plan = M.Plan(D)
    mot = M.Moteur(D, 10, 10)
    cip = mot.cell_idx_pop()
    out = {}
    for lg, f in FILTRES_RF:
        l = M.LANGUES.index(lg)
        k, e = plan.filtre('C', f, l), plan.filtre('C', f, l, complement=True)
        cel = []
        for c, nom in enumerate(D.noms_cellules):
            if D.cell_langue[c] != l:
                continue
            cel.append({'nom': nom, 'N': int(D.cell_N[c]), 'n': int(D.cell_n[c]), 'Nk': int((cip[k.masque] == c).sum()), 'Nd': int((cip[e.masque] == c).sum())})
        out[(lg, f)] = cel
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description="Couverture simulée des intervalles de précision (§ 5) et de R_f (§ 6)")
    ap.add_argument('--campagne', default='/home/user/donnees/campagnes_1912/c5_ablations')
    ap.add_argument('--sortie', default='couverture.json')
    ap.add_argument('--repetitions', type=int, default=10000)
    ap.add_argument('--tirages', type=int, default=10000)
    ap.add_argument('--graine', type=int, default=GRAINE)
    ap.add_argument('--processus', type=int, default=4)
    a = ap.parse_args(argv)
    camp = pathlib.Path(a.campagne)
    jobs = []
    for langue in ('fr', 'en'):
        st = strates_de(camp, langue)
        for dispositif in ('homogene', 'realiste'):
            for taux in TAUX:
                jobs.append((langue, dispositif, taux, st, a.repetitions, a.tirages, a.graine))
    jobs_ind = [(langue, disp, taux, strates_de(camp, langue), a.repetitions, a.graine) for langue in ('fr', 'en') for disp in TAUX_INDECIDABLES for taux in (0.02, 0.10)]
    struct = structure_rf(camp)
    jobs_rf = []
    for (lg, f), cel in struct.items():
        for dispositif in ('homogene', 'realiste'):
            for taux in TAUX:
                if dispositif == 'homogene' and taux == 0.0:
                    continue            # R_f vrai indéfini (0 / 0)
                jobs_rf.append((lg, f, dispositif, taux, cel, a.repetitions, a.graine))
    with concurrent.futures.ProcessPoolExecutor(max_workers=a.processus) as ex:
        res = list(ex.map(un_scenario, jobs))
        res_ind = list(ex.map(un_scenario_indecidables, jobs_ind))
        res_rf = list(ex.map(un_scenario_rf, jobs_rf))
    cle = lambda s: {k: s[k] for k in ('langue', 'dispositif', 'taux_vrai_S2')}
    cle_rf = lambda s: {k: s[k] for k in ('langue', 'filtre', 'dispositif', 'taux_vrai_S2')}
    resume, retenue = resume_methodes(res, METHODES, cle, CANDIDATES)
    resume_rf, retenue_rf = resume_methodes(res_rf, METHODES_RF, cle_rf)
    ref = resume[retenue] if retenue else resume['korn_graubard']
    out = {'specification': "PROTOCOLE_C5_SUIVANTE_RAPPEL.md § 5 : couverture >= 93 % pour un intervalle nominal de 95 %, taux vrais 0 ; 0,5 % ; 2 % ; 10 % ; "
                            "critère complémentaire : estimation ponctuelle toujours dans l'intervalle (délégation intervalle-kg)",
           'graine': a.graine, 'repetitions': a.repetitions, 'tirages_beta_par_repetition': a.tirages,
           'remarque_tirages': "10^4 tirages Beta par répétition (10^5 en production) : choix de calcul pour les scénarios x répétitions ; l'effet sur le quantile est du second ordre devant "
                               "l'erreur de Monte-Carlo de la couverture (écart-type d'environ 0,2 point à 10^4 répétitions). Korn-Graubard et Wilson n'emploient aucun tirage.",
           'bootstrap_par_texte': "non simulé : les populations synthétiques n'ont pas de textes (pas de grappe)",
           'strates_de_c5': {l: strates_de(camp, l) for l in ('fr', 'en')},
           'critere': CRITERE,
           'regle_de_choix': "méthode qui satisfait le critère (couverture >= 93 % et estimation ponctuelle toujours dans l'intervalle) dans tous les scénarios ; "
                             "si plusieurs, la plus étroite en moyenne ; si aucune, aucun choix (methode_retenue = null)",
           'methodes': resume, 'methode_retenue': retenue,
           'couverture_minimale': ref['couverture_minimale'], 'critere_atteint_partout': bool(retenue is not None),
           'scenarios_en_echec': ref['scenarios_en_echec'],
           'scenarios': res,
           'scenarios_indecidables': {'note': "hors protocole : populations avec des indécidables (S1 / S2 inégaux), seules les deux variantes de Clopper-Pearson y sont évaluées ; "
                                              "couverture de P = J / (J + F) et, séparément, de la moyenne des taux de strate pondérée par le volume", 'scenarios': res_ind},
           'rappel_Rf': {'repetitions': a.repetitions, 'domaine': "couples de E7 dans C, filtres A-c, A-pref, A-lex (fr), strates = cellules de tirage ; voir l'en-tête de simuler_couverture.py",
                         'methodes': resume_rf, 'methode_retenue': retenue_rf,
                         'regle_de_choix': "même règle que pour la précision ; couverture calculée sur les répétitions où R_f est estimable (part_non_estimable à part)",
                         'scenarios': res_rf}}
    pathlib.Path(a.sortie).write_text(json.dumps(out, ensure_ascii=False, indent=1, sort_keys=True) + '\n', encoding='utf-8')
    for r in res:
        print('%s %-8s taux %-5s vraie %.4f ' % (r['langue'], r['dispositif'], r['taux_vrai_S2'], r['precision_vraie'])
              + ' | '.join('%s %.4f (larg %.4f, hors %.3f)' % (m[:12], r['methodes'][m]['couverture'], r['methodes'][m]['largeur_moyenne'],
                                                               r['methodes'][m]['estimation_ponctuelle_hors_intervalle']) for m in METHODES))
    for m, v in resume.items():
        print('PRÉCISION %-14s couverture minimale %.4f (%s) ; ponctuelle hors max %.4f ; largeur moyenne %.4f ; critère atteint partout : %s' % (
            m, v['couverture_minimale'], v['scenario_du_minimum'], v['ponctuelle_hors_intervalle_max'], v['largeur_moyenne_sur_les_scenarios'], v['critere_atteint_partout']))
    for r in res_ind:
        print('IND %s %-19s S2 %-5s ' % (r['langue'], r['dispositif'], r['taux_vrai_S2']) + ' | '.join('%s %.4f (larg %.4f, hors %.3f, vol %.4f)' % (
            m[:19], v['couverture'], v['largeur_moyenne'], v['estimation_ponctuelle_hors_intervalle'], v['couverture_de_la_moyenne_ponderee_par_le_volume']) for m, v in r['methodes'].items()))
    for m, v in resume_rf.items():
        print('R_f %-24s couverture minimale %.4f (%s) ; ponctuelle hors max %.4f ; largeur moyenne %.4f ; critère atteint partout : %s' % (
            m, v['couverture_minimale'], v['scenario_du_minimum'], v['ponctuelle_hors_intervalle_max'], v['largeur_moyenne_sur_les_scenarios'], v['critere_atteint_partout']))
    print('méthode retenue (précision) :', retenue, '; (R_f) :', retenue_rf)
    if retenue is None:
        sys.stderr.write("CRITÈRE DE COUVERTURE NON ATTEINT PAR AUCUNE MÉTHODE (rien n'est ajusté ; aucun choix, voir couverture.json)\n")
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
