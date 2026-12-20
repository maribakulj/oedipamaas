"""Outils communs des tests d'après la spécification (PROTOCOLE_C5_SUIVANTE_RAPPEL.md §§ 4 à 9, RESULTATS_V2.md § 0).

Rien ici ne reprend un résultat du programme testé :
  - `cp_exact` : Clopper-Pearson par inversion de la loi binomiale (bissection, module `math` seul) ;
  - `fabriquer_campagne` : écrit une campagne minimale au FORMAT que lit mesurer_v2.py (population, clé de tirage, jugements, états, preuves) ;
  - `couverture_exacte` : couverture par énumération de TOUS les échantillons d'une petite population (fractions exactes) ;
  - `graines` : graine fixe, plus une graine variable reproductible par la variable d'environnement TESTS_SPEC_GRAINE.
"""
import itertools
import json
import math
import os
import pathlib
import subprocess
import sys
from fractions import Fraction

ICI = pathlib.Path(__file__).resolve().parent
RACINE = ICI.parent
# dossier des scripts testés ; SCRIPTS_MESURE_V2 permet de pointer une copie (contrôle par mutants) sans toucher aux scripts livrés
SCRIPTS = pathlib.Path(os.environ.get('SCRIPTS_MESURE_V2') or (RACINE / 'scripts'))
GRAINE_FIXE = 20261220


def graines():
    """Graine fixe, et la graine de TESTS_SPEC_GRAINE si elle est définie (reproductible : la relancer avec la même valeur)."""
    g = [GRAINE_FIXE]
    v = os.environ.get('TESTS_SPEC_GRAINE')
    if v:
        g.append(int(v))
    return g


# ---------------------------------------------------------------- Clopper-Pearson indépendant
def _queue_haute(x, n, p):
    """P(X >= x) pour X ~ Binomiale(n, p)."""
    return sum(math.comb(n, k) * p ** k * (1.0 - p) ** (n - k) for k in range(x, n + 1))


def _queue_basse(x, n, p):
    """P(X <= x)."""
    return sum(math.comb(n, k) * p ** k * (1.0 - p) ** (n - k) for k in range(0, x + 1))


def cp_exact(x, n, q):
    """Clopper-Pearson exact avec la probabilité q dans CHAQUE queue (niveau 1 - 2q) : par définition,
    borne basse L : plus petit p tel que P(X >= x | p) >= q ; borne haute U : plus grand p tel que P(X <= x | p) >= q.
    Résolution par bissection sur la loi binomiale (aucune loi bêta)."""
    if n <= 0:
        return (0.0, 1.0)
    if x <= 0:
        lo = 0.0
    else:
        a, b = 0.0, 1.0
        for _ in range(200):
            m = (a + b) / 2
            if _queue_haute(x, n, m) >= q:
                b = m
            else:
                a = m
        lo = (a + b) / 2
    if x >= n:
        hi = 1.0
    else:
        a, b = 0.0, 1.0
        for _ in range(200):
            m = (a + b) / 2
            if _queue_basse(x, n, m) >= q:
                a = m
            else:
                b = m
        hi = (a + b) / 2
    return (lo, hi)


# ---------------------------------------------------------------- couverture exacte par énumération
def _compositions(n, parts):
    """Toutes les (j, f, i) entiers >= 0 de somme n."""
    for j in range(n + 1):
        for f in range(n - j + 1):
            yield (j, f, n - j - f)


def echantillons_strate(N, K, U, n):
    """Tous les résultats (j, f, i) d'un tirage de n couples sans remise dans une strate de N couples (K justes, U indécidables, N-K-U fausses), avec leur probabilité exacte."""
    F = N - K - U
    tot = math.comb(N, n)
    for j, f, i in _compositions(n, 3):
        if j <= K and f <= F and i <= U:
            yield (j, f, i), Fraction(math.comb(K, j) * math.comb(F, f) * math.comb(U, i), tot)


def couverture_exacte(config, intervalle, vrai):
    """config : liste de strates (N, K, U, n). `intervalle(J, F, I, Nd)` -> (lo, hi) ou None ; `vrai(config)` -> valeur à couvrir.
    Retourne (couverture exacte (Fraction), nombre d'échantillons, liste de contre-exemples (premiers))."""
    cible = vrai(config)
    Nd = [c[0] for c in config]
    listes = [list(echantillons_strate(*c)) for c in config]
    couv = Fraction(0)
    n_ech = 0
    contre = []
    for combo in itertools.product(*listes):
        p = Fraction(1)
        for _, pr in combo:
            p *= pr
        J = [c[0][0] for c in combo]
        F = [c[0][1] for c in combo]
        I = [c[0][2] for c in combo]
        n_ech += 1
        iv = intervalle(J, F, I, Nd)
        dedans = iv is not None and iv[0] - 1e-12 <= cible <= iv[1] + 1e-12
        if dedans:
            couv += p
        elif len(contre) < 3:
            contre.append({'J': J, 'F': F, 'I': I, 'intervalle': iv, 'vrai': cible})
    return couv, n_ech, contre


# ---------------------------------------------------------------- campagne minimale
ETATS = ['E%d' % i for i in range(8)]


def couple(langue, fiche, notation, sig='11111111', strate='S2', classe='commun', pr=False, lx=False, type_de_texte='positif', s1_b2=False,
           preuves=None, statuts=None, nhyp=None, **autres):
    d = dict(langue=langue, fiche=fiche, notation=notation, signature=sig, strate=strate, classe=classe, pr=pr, lx=lx, type_de_texte=type_de_texte,
             s1_b2=s1_b2, preuves=preuves, statuts=statuts or {}, nhyp=nhyp or {})
    d.update(autres)
    return d


def cellule_de(c):
    """Nom de la strate de tirage (CAMPAGNE_C5_1912.md § 4.2 : langue|classe|strate|signature[|motif de filtres])."""
    base = '%s|%s|%s|%s' % (c['langue'], c['classe'], c['strate'], c['signature'])
    if c['classe'] == 'commun':
        pr = 1 if c['pr'] else 0
        base += ('|pr%dlx%d' % (pr, 1 if c['lx'] else 0)) if c['langue'] == 'fr' else '|pr%d' % pr
    return base


def cle_couple(c):
    return (c['langue'], c['fiche'], c['type_de_texte'], c['notation'])


def _ecrire_json(p, o):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(o, ensure_ascii=False), encoding='utf-8')


def _ecrire_jsonl(p, lignes):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(''.join(json.dumps(l, ensure_ascii=False) + '\n' for l in lignes), encoding='utf-8')


PREUVE_DEFAUT = [{'j': ['mot'], 'n': [], 'sk': [], 'x': 0}]


def fabriquer_campagne(racine, couples, reponses, interrompus=None, interrompus_1412=(), tirage_nombre=None):
    """Écrit sous `racine` une campagne minimale au format de mesurer_v2.py.
    couples   : liste de dicts `couple(...)` (la population d'union) ;
    reponses  : {(langue, fiche, type, notation): 'juste'|'fausse'|'indecidable'} (couples tirés) ;
    interrompus : {etat: [(langue, type, fiche), ...]} (textes interrompus de l'état ; clé 'E7_pref' admise) ;
    Retourne le chemin de la campagne."""
    racine = pathlib.Path(racine)
    ech, etats = racine / 'echantillon', racine / 'etats'
    pop = []
    for c in couples:
        pop.append({'langue': c['langue'], 'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'], 'signature': c['signature'],
                    'strate': c['strate'], 'classe': c['classe'], 'comparable': c.get('comparable', True),
                    'a_c': c.get('a_c', True), 'a_cert': c.get('a_cert', True), 'a_renf': c.get('a_renf', True),
                    'a_pref_rang': bool(c['pr']), 'a_pref_historique': bool(c['pr']), 'a_lex': bool(c['lx'])})
    _ecrire_jsonl(ech / 'population.jsonl', pop)
    effectif = {}
    for c in couples:
        effectif[cellule_de(c)] = effectif.get(cellule_de(c), 0) + 1
    par_cle = {cle_couple(c): c for c in couples}
    tires_par_cellule = {}
    for k in reponses:
        cel = cellule_de(par_cle[k])
        tires_par_cellule[cel] = tires_par_cellule.get(cel, 0) + 1
    cle, ref = {}, {}
    for i, (k, rep) in enumerate(sorted(reponses.items())):
        cel = cellule_de(par_cle[k])
        ident = 'p%04d' % i
        cle[ident] = {'langue': k[0], 'fiche': k[1], 'type_de_texte': k[2], 'notation': k[3], 'cellule': cel, 'N_cellule': effectif[cel],
                      'n_cellule': tires_par_cellule[cel], 'poids': effectif[cel] / tires_par_cellule[cel]}
        ref[ident] = {'reponse': rep}
    _ecrire_json(ech / 'cle.json', cle)
    _ecrire_json(racine / 'reference.json', ref)
    _ecrire_json(ech / 'reemplois.json', [])
    _ecrire_json(ech / 'tirage.json', {'nombre_tire': len(reponses) if tirage_nombre is None else tirage_nombre})
    textes = {}
    for c in couples:
        textes.setdefault((c['langue'], c['fiche']), {'langue': c['langue'], 'k': c['fiche']})[c['type_de_texte']] = 'texte'
    _ecrire_json(etats / 'textes' / 'textes.json', list(textes.values()))
    interrompus = interrompus or {}
    for nom in ETATS + ['E7_pref']:
        _ecrire_json(etats / nom / 'textes_exclus.json',
                     [{'langue': l, 'type_de_texte': t, 'fiche': f, 'statut': 'interrompu', 'interruption': 'delai', 'phase': 'lecture', 'temps': 300.0}
                      for (l, t, f) in interrompus.get(nom, [])])
    _ecrire_json(etats / 'E0' / 'textes_exclus_1412.json', [{'langue': l, 'type_de_texte': t, 'fiche': f} for (l, t, f) in interrompus_1412])
    _ecrire_jsonl(etats / 'E7_lex' / 'filtre_a_lex.jsonl',
                  [{'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'], 'a_lex_avec_vacuite': bool(c['lx'])}
                   for c in couples if c['langue'] == 'fr' and c['signature'][7] == '1'])
    for i, nom in enumerate(ETATS):
        lignes, preuves = [], []
        for c in couples:
            if c['signature'][i] != '1':
                continue
            lignes.append({'langue': c['langue'], 'fiche': c['fiche'], 'type_de_texte': c['type_de_texte'], 'notation': c['notation'],
                           'statut': c['statuts'].get(nom, 'conclu'), 'nombre_hypotheses': c['nhyp'].get(nom, 1), 's1_b2': bool(c['s1_b2'])})
            preuves.append({'langue': c['langue'], 'k': c['fiche'], 'g': c['type_de_texte'],
                            'etablis': [{'n': c['notation'], 'ps': c['preuves'] if c['preuves'] is not None else PREUVE_DEFAUT}]})
        _ecrire_jsonl(etats / nom / 'couples.jsonl', lignes)
        _ecrire_jsonl(etats / nom / 'codage_preuves.jsonl', preuves)
    _ecrire_json(racine / 'mesures' / 'mesures.json', {'par_langue': {}})
    return racine


# ---------------------------------------------------------------- exécution du programme
def lancer_mesure(campagne, sortie, *args, couverture=None, tirages_beta=300, tirages_bootstrap=1500, graine=None, interne=False):
    """Lance `mesurer_v2.py` en sous-processus. Retourne (code, stdout, stderr, resultats | None)."""
    cmd = [sys.executable, '-B', str(SCRIPTS / 'mesurer_v2.py'), '--campagne', str(campagne), '--sortie', str(sortie),
           '--tirages-beta', str(tirages_beta), '--tirages-bootstrap', str(tirages_bootstrap)]
    if graine is not None:
        cmd += ['--graine', str(graine)]
    if couverture:
        cmd += ['--couverture', str(couverture)]
    cmd += list(args)
    r = subprocess.run(cmd, capture_output=True, text=True)
    res = None
    f = pathlib.Path(sortie) / 'resultats_v2.json'
    if f.exists():
        res = json.loads(f.read_text(encoding='utf-8'))
    return r.returncode, r.stdout, r.stderr, res


def dom_etat(res, perim, langue, etat):
    return res['par_perimetre'][perim][langue]['etats'][etat]
