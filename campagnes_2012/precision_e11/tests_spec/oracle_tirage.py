"""Reconstruction indépendante du tirage de précision E11, d'après la spécification (contrat de vérification).

N'importe ni n'appelle le script testé (scripts/tirer_precision_e11.py). Sources : sorties de la commande (passe1), comparaison/resultats.json,
population.jsonl du 19/12 et la règle de cellule écrite dans le tirage.json du 19/12 (detail_de_mise_en_oeuvre, ecart_de_mise_en_oeuvre), textes P-comp,
base Iconclass de E11 (lue par read_term, sans exécution) et dépôt de données Iconclass (notations.txt, txt/).
"""
import collections
import glob
import json
import os
import pathlib
import random
import subprocess

SUIV = pathlib.Path('/home/user/donnees/campagnes_2012/c5_suivante')
OBJET = SUIV / 'precision_e11'
E11 = SUIV / 'etats' / 'E11'
C1912 = pathlib.Path('/home/user/donnees/campagnes_1912/c5_ablations')
ICONDATA = pathlib.Path('/home/user/donnees/iconclass-data')
ALLOUER = SUIV / 'mesure_v2' / 'scripts' / 'allouer_echantillon.py'

GRAINE_TIRAGE = 20261223
# graine fixée des contrôles aléatoires ; graine variable reproductible par variable d'environnement
GRAINE_FIXE = 7071
GRAINE_VARIABLE = int(os.environ.get('OEDIPAMAAS_GRAINE_TEST', '424243'))

CONCLUS = frozenset({'conditionnel', 'etabli'})
ECARTE = 'non_certifie'
DOUBLE = '<libellé double dans la base>'
MENTION = {'fr': '(pas de libellé français dans Iconclass)', 'en': '(no English label in Iconclass)'}
CHAMPS_ELEMENT = ['id', 'texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres']
CHAMPS_ANCETRE = ['notation', 'libelle_langue_du_texte', 'libelle_en']
CHAMPS_CLE = {'langue', 'fiche', 'notation', 'type_de_texte', 'strate', 'N_h', 'n_h', 'probabilite_inclusion', 'poids_fraction'}


def lire_json(chemin):
    return json.loads(pathlib.Path(chemin).read_text(encoding='utf-8'))


def lire_jsonl(chemin):
    with open(chemin, encoding='utf-8') as f:
        return [json.loads(l) for l in f if l.strip()]


def couple(r):
    return (r['langue'], r['fiche'], r['notation'], r['type_de_texte'])


def decouper(doc):
    langue, fiche, type_de_texte = doc.split('-')
    assert langue in ('fr', 'en') and type_de_texte in ('positif', 'negatif', 'indetermine'), doc
    return langue, int(fiche), type_de_texte


def doc_de(k):
    return '%s-%d-%s' % (k[0], k[1], k[3])


# ------------------------------------------------------------------ population
def classes_non_identiques():
    r = lire_json(E11 / 'comparaison' / 'resultats.json')['resultats']['commande|P-comp']
    exclus = {d: classe for classe, n in r['classes'].items() if classe != 'identique' for d in r['listes'][classe]}
    assert all(sum(1 for c in exclus.values() if c == classe) == n for classe, n in r['classes'].items() if classe != 'identique')
    return exclus, r


def lire_passe(passe='passe1'):
    """{document: [(notation, statut)]} lu en flux dans les lot_*/sortie.jsonl."""
    out = {}
    fichiers = sorted(glob.glob(str(E11 / passe / 'commande' / 'P-comp' / 'lot_*' / 'sortie.jsonl')))
    assert fichiers, passe
    for f in fichiers:
        with open(f, 'rb') as flux:
            for ligne in flux:
                x = json.loads(ligne)
                assert x['document'] not in out, x['document']
                out[x['document']] = [(c['notation'], c['satisfaction']['statut']) for c in x.get('codes') or []]
    return out


def population(sorties, exclus):
    """(couples conclus {clé: statut}, couples non_certifie [clés]) des textes identiques."""
    conclus, non_cert = {}, []
    for doc, codes in sorties.items():
        if doc in exclus:
            continue
        langue, fiche, type_de_texte = decouper(doc)
        for notation, statut in codes:
            k = (langue, fiche, notation, type_de_texte)
            assert k not in conclus, k
            if statut in CONCLUS:
                conclus[k] = statut
            else:
                assert statut == ECARTE, (k, statut)      # tout autre statut : la spécification ne le prévoit pas
                non_cert.append(k)
    return conclus, non_cert


# ------------------------------------------------------------------ strates
def cellule_1912(p):
    """Cellule de tirage et de pondération du 19/12 : langue|classe|S|signature ; dans « commun », motif des filtres (fr : a_pref_rang x a_lex ;
    en : a_pref_rang ; null compté comme faux)."""
    nom = '{langue}|{classe}|{strate}|{signature}'.format(**p)
    if p['classe'] == 'commun':
        nom += '|pr%d' % bool(p['a_pref_rang'])
        if p['langue'] == 'fr':
            nom += 'lx%d' % bool(p['a_lex'])
    return nom


def lire_population_1912():
    pop = {}
    for p in lire_jsonl(C1912 / 'echantillon' / 'population.jsonl'):
        assert couple(p) not in pop
        pop[couple(p)] = cellule_1912(p)
    return pop


def stratifier(conclus, pop1912):
    """{clé: strate}."""
    return {k: pop1912.get(k, k[0] + '|nouveau_E11') for k in conclus}


# ------------------------------------------------------------------ Iconclass
def lire_base(notations_voulues=None):
    """{(notation, langue): libellé} de la base E11, par read_term de SWI-Prolog (aucune directive exécutée)."""
    prog = pathlib.Path(__file__).with_name('lire_libelles.pl')
    r = subprocess.run(['swipl', '-q', str(prog), '--', str(E11 / 'base' / 'iconclass.pl')], capture_output=True, check=True,
                       env={'LANG': 'C.UTF-8', 'LC_ALL': 'C.UTF-8', 'PATH': '/usr/local/bin:/usr/bin:/bin'})
    lib, doubles = {}, set()
    for ligne in r.stdout.decode('utf-8').splitlines():
        n, lg, t = ligne.split('\t')
        if lib.setdefault((n, lg), t) != t:
            doubles.add((n, lg))
    for k in doubles:      # deux libellés différents dans Iconclass : valeur inutilisable, un besoin sur cette paire est un défaut
        lib[k] = DOUBLE
    return lib


def lire_libelles_bruts():
    """{(notation, langue): libellé} du dépôt de données Iconclass (txt/{fr,en}/*.txt, hors fichiers de clés)."""
    lib = {}
    for lg in ('fr', 'en'):
        for f in sorted((ICONDATA / 'txt' / lg).glob('*.txt')):
            if f.name.endswith('_keys.txt'):
                continue
            for ligne in f.read_text(encoding='utf-8').splitlines():
                if '|' in ligne:
                    n, t = ligne.split('|', 1)
                    lib.setdefault((n, lg), t)
    return lib


def lire_hierarchie():
    """{enfant: parent} d'après les lignes « C » de notations.txt (dépôt de données Iconclass)."""
    parents, connus, enfants = {}, set(), collections.defaultdict(set)
    texte = (ICONDATA / 'notations.txt').read_text(encoding='utf-8')
    for bloc in texte.split('\n$'):
        n, champ = None, None
        for ligne in bloc.strip('\n').split('\n'):
            if ligne.startswith('; '):
                valeur = ligne[2:]
            elif ' ' in ligne:
                champ, valeur = ligne.split(' ', 1)
            else:
                continue
            valeur = valeur.strip()
            if champ == 'N':
                n = valeur
                connus.add(n)
            elif champ == 'C':
                enfants[valeur].add(n)
    for enfant, cands in enfants.items():
        # lettres doublées (11DD31 listé sous 11D31 et sous 11DD3) : le parent de l'arbre est le préfixe textuel de l'enfant
        if len(cands) > 1:
            prefixes = [c for c in cands if enfant.startswith(c) or enfant.startswith(c.replace('(...)', ''))]
            cands = {max(prefixes, key=len)} if prefixes else cands
        assert len(cands) == 1, ('parent ambigu', enfant, enfants[enfant])
        parents[enfant] = cands.pop()
    return parents, connus


def ancetres(parents, n):
    """De la racine au parent. Une notation qui n'a pas de parent doit être une racine (un seul caractère) ; sinon erreur, jamais de liste vide."""
    chaine = []
    while n in parents:
        n = parents[n]
        chaine.append(n)
    if len(n) != 1:
        raise KeyError('notation sans parent hors racines : %r' % n)
    return chaine[::-1]


# ------------------------------------------------------------------ contrôles : chacun rend la liste des défauts (vide = conforme)
def defauts_tirage(tires, strate_de, n_attendus):
    """tires : [dict de tirage.json] ; strate_de : {clé: strate} de la population ; n_attendus : {strate: n_h}."""
    defauts = []
    N = collections.Counter(strate_de.values())
    vus = collections.Counter(couple(t) for t in tires)
    defauts += [('doublon', k) for k, v in vus.items() if v > 1]
    par_strate = collections.Counter()
    for t in tires:
        k = couple(t)
        if k not in strate_de:
            defauts.append(('hors_population', k))
            continue
        s = strate_de[k]
        par_strate[s] += 1
        if t['strate'] != s:
            defauts.append(('mauvaise_strate', k, t['strate'], s))
        if t['N_h'] != N[s] or t['n_h'] != n_attendus.get(s):
            defauts.append(('effectifs', k, t['N_h'], t['n_h']))
        if t['probabilite_inclusion'] != '%d/%d' % (n_attendus.get(s, -1), N[s]):
            defauts.append(('probabilite', k, t['probabilite_inclusion']))
        num, _, den = t['poids_fraction'].partition('/')
        if int(num) * n_attendus.get(s, 0) != int(den or 1) * N[s]:
            defauts.append(('poids', k, t['poids_fraction']))
    for s in sorted(set(N) | set(n_attendus)):
        if not 0 <= n_attendus.get(s, 0) <= N[s]:
            defauts.append(('n_h>N_h', s))
        if par_strate[s] != n_attendus.get(s, 0):
            defauts.append(('taille_realisee', s, par_strate[s], n_attendus.get(s, 0)))
    return defauts


def defauts_cle(cle, feuilles, tires):
    """cle : cle_privee ; feuilles : {(exemplaire, langue): objet} ; tires : [dict]."""
    defauts = []
    par_couple = collections.Counter(couple(v) for v in cle.values())
    defauts += [('couple_deux_fois_dans_la_cle', k) for k, v in par_couple.items() if v > 1]
    if set(par_couple) != {couple(t) for t in tires}:
        defauts.append(('cle!=tirage', len(set(par_couple) ^ {couple(t) for t in tires})))
    for t in tires:
        v = cle.get(t['id_feuille'])
        if v is None or couple(v) != couple(t) or any(v[c] != t[c] for c in ('strate', 'N_h', 'n_h', 'probabilite_inclusion', 'poids_fraction')):
            defauts.append(('id_feuille', t['id_feuille']))
    for lg in ('fr', 'en'):
        attendus = {i for i, v in cle.items() if v['langue'] == lg}
        for ex in 'AB':
            ids = [e['id'] for e in feuilles[(ex, lg)]['elements']]
            if len(ids) != len(set(ids)):
                defauts.append(('id_double', ex, lg))
            if set(ids) != attendus:
                defauts.append(('ids!=cle', ex, lg, len(set(ids) ^ attendus)))
    return defauts


def element_attendu(i, k, textes, lib, parents):
    langue, _, notation, _ = k

    def champs(n):
        return [('libelle_langue_du_texte', lib.get((n, langue), MENTION[langue])), ('libelle_en', lib.get((n, 'en'), MENTION['en']))]
    e = [('id', i), ('texte', textes[doc_de(k)]), ('notation', notation)] + champs(notation)
    e.append(('ancetres', [dict([('notation', a)] + champs(a)) for a in ancetres(parents, notation)]))
    return dict(e)


def defauts_element(e, k, textes, lib, parents):
    """Écarts entre un élément de feuille et l'attendu pour le couple k (valeurs et ordre des champs)."""
    att = element_attendu(e.get('id'), k, textes, lib, parents)
    defauts = []
    if list(e) != CHAMPS_ELEMENT:
        defauts.append(('champs', list(e)))
    if any(list(a) != CHAMPS_ANCETRE for a in e.get('ancetres', [])):
        defauts.append(('champs_ancetre',))
    defauts += [('valeur', c, e.get(c), att[c]) for c in CHAMPS_ELEMENT if e.get(c) != att[c]]
    return defauts


def rendu_md(feuille):
    """Gabarit Markdown déduit des feuilles du 19/12 (validé contre elles par le test test_gabarit_md_reproduit_le_19_12)."""
    f = feuille['format_de_reponse']
    md = ['# ' + feuille['titre'], '', '## Question', '', feuille['question'], '', '## Réponses', '', *feuille['table_des_reponses'], '', '',
          *feuille['accompagnement_des_reponses'], '', '## Format de réponse', '', f['description'], '',
          *['- `%s` : %s' % kv for kv in f['cles'].items()], '', '```json', json.dumps(f['exemple'], ensure_ascii=False, indent=1), '```', '',
          '## Éléments (%d)' % len(feuille['elements']), '']
    for n, e in enumerate(feuille['elements'], 1):
        md += ['### %d. `%s`' % (n, e['id']), '', 'Texte : ' + e['texte'], '',
               'Notation : `%s` — %s (en : %s)' % (e['notation'], e['libelle_langue_du_texte'], e['libelle_en']), '',
               'Ancêtres (de la racine au parent) :', '']
        md += ['- `%s` — %s (en : %s)' % (a['notation'], a['libelle_langue_du_texte'], a['libelle_en']) for a in e['ancetres']]
        md.append('')
    return '\n'.join(md)


# ------------------------------------------------------------------ statistiques (sans scipy) : valeurs p par permutation ou simulation
def p_permutation(stat, etiquettes, rng, reps=1999):
    """Valeur p (queue haute) de stat(étiquettes dans l'ordre de la feuille) sous les permutations uniformes."""
    obs = stat(etiquettes)
    tmp = list(etiquettes)
    sup = 0
    for _ in range(reps):
        rng.shuffle(tmp)
        sup += stat(tmp) >= obs - 1e-12
    return (sup + 1) / (reps + 1)


def stat_kruskal(etiquettes):
    """Somme n_g (rang moyen du groupe - rang moyen)^2 : dépendance entre position et étiquette."""
    s, n = collections.defaultdict(float), collections.Counter()
    for pos, g in enumerate(etiquettes):
        s[g] += pos
        n[g] += 1
    m = (len(etiquettes) - 1) / 2
    return sum(n[g] * (s[g] / n[g] - m) ** 2 for g in n)


def stat_adjacents(etiquettes):
    return sum(a == b for a, b in zip(etiquettes, etiquettes[1:]))


def rangs(v):
    ordre = sorted(range(len(v)), key=v.__getitem__)
    r = [0] * len(v)
    for i, j in enumerate(ordre):
        r[j] = i
    return r


def spearman(a, b):
    ra, rb = rangs(a), rangs(b)
    m = (len(a) - 1) / 2
    return sum((x - m) * (y - m) for x, y in zip(ra, rb)) / sum((x - m) ** 2 for x in ra)


def p_representativite(categories, tires_idx, rng, reps=999):
    """categories : étiquette de chaque couple de la strate (ordre canonique) ; tires_idx : indices tirés. Valeur p par simulation d'un khi-deux
    (catégories d'effectif attendu < 5 regroupées, en ordre trié) sous le tirage aléatoire simple sans remise."""
    N, n = len(categories), len(tires_idx)
    compte = collections.Counter(categories)
    groupe, g, acc = {}, 0, 0.0
    for c in sorted(compte, key=str):
        groupe[c] = g
        acc += compte[c] * n / N
        if acc >= 5:
            g, acc = g + 1, 0.0
    if acc and g:      # reliquat rattaché au dernier groupe complet
        groupe = {c: min(v, g - 1) for c, v in groupe.items()}
    codes = [groupe[c] for c in categories]
    att = collections.Counter(codes)
    if len(att) < 2:
        return None
    attendu = {c: v * n / N for c, v in att.items()}

    def chi2(idx):
        o = collections.Counter(map(codes.__getitem__, idx))
        return sum((o[c] - a) ** 2 / a for c, a in attendu.items())
    obs = chi2(tires_idx)
    tous = range(N)
    sup = sum(chi2(rng.sample(tous, n)) >= obs - 1e-12 for _ in range(reps))
    return (sup + 1) / (reps + 1)


def generateurs():
    return [random.Random(GRAINE_FIXE), random.Random(GRAINE_VARIABLE)]
