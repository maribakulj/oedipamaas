"""Diagnostic X7.1 (version de développement) : les éléments (occurrence, sens témoin) appuyant TOUTES les preuves des 200 codes de l'échantillon c5.

    python3 -I 00_elements.py DIAG_DIR

Entrées (lecture seule) : precision_codage_libre/echantillon/cle.json ; precision_codage_libre/rejeu_6c9eadb/codage_preuves.jsonl (+ vertical/textes.json
pour les textes, dans entree_jetons.json).
Sorties : DIAG_DIR/cle/elements_bruts.json (CACHÉ : contient les notations), DIAG_DIR/intermediaires/entree_jetons.json,
DIAG_DIR/intermediaires/stat_00.json.

Règles (décision de l'orchestrateur du 14/12, X7.1) :
  - on prend TOUTES les preuves de ps pour chaque code (un code n'est faux que si toutes ses preuves le sont) ; l'indice de la preuve dans ps
    est gardé dans la clé (indice_preuve) ;
  - un appui est une entrée de ps[indice_preuve].j (appuis lexicaux : k = 'p' chemin, avec le sens cible sn ; k = 'c' couverture) ;
  - l'élément est le triplet (texte = (langue, fiche, type de texte), nœud o, sens témoin s0), dédoublonné : un élément qui appuie
    plusieurs codes ou plusieurs preuves est unique, tous ses appuis sont rangés dans la clé ;
  - l'indice d'appui est la position dans ps[indice_preuve].j, tel que le fichier le donne.
Constat (au manifeste) : ps est trié dans l'ordre standard de Prolog (sort/2 dans code_compact/5, msort/2 dans preuve_compacte/3 de rejeu_phase_b.pl),
doublons supprimés ; ce n'est pas l'ordre d'émission du moteur."""
import json, sys, pathlib, collections

D = pathlib.Path(sys.argv[1])
P = pathlib.Path('/home/user/donnees/bancs_phase1/v3/precision_codage_libre')
cle = json.load(open(P / 'echantillon' / 'cle.json', encoding='utf-8'))
rec = {}
for l in open(P / 'rejeu_6c9eadb' / 'codage_preuves.jsonl', encoding='utf-8'):
    d = json.loads(l)
    rec[(d['langue'], d['k'], d['g'])] = d

els = collections.OrderedDict()
sans_appui = []
non_lexicaux = collections.defaultdict(list)
nb_preuves = {}
preuves_sans_appui = collections.Counter()
for i in sorted(cle):
    v = cle[i]
    d = rec[(v['langue'], v['fiche'], v['type_de_texte'])]
    ks = [k for k in d['conditionnels'] if k['n'] == v['notation']]
    assert len(ks) == 1, (i, v)
    ps = ks[0]['ps']
    nb_preuves[i] = len(ps)
    n_app = 0
    for ip, p in enumerate(ps):
        if p['x']:
            non_lexicaux[i].append({'indice_preuve': ip, 'nombre': p['x']})
        if not p['j']:
            preuves_sans_appui[v['langue']] += 1
        for idx, j in enumerate(p['j']):
            n_app += 1
            key = (v['langue'], v['fiche'], v['type_de_texte'], j['o'], j['s0'])
            e = els.setdefault(key, {'langue': v['langue'], 'fiche': v['fiche'], 'g': v['type_de_texte'], 'o': j['o'], 's0': j['s0'], 'appuis': []})
            a = {'id_echantillon': i, 'notation': v['notation'], 'indice_preuve': ip, 'indice_appui': idx, 'k': j['k'], 'c': j['c']}
            if j['k'] == 'p':
                a['sn'] = j['sn']
                if j['sn'] == j['s0']:
                    a['k_trivial'] = 'identite'
            e['appuis'].append(a)
    if n_app == 0:
        sans_appui.append({'id_echantillon': i, 'langue': v['langue'], 'fiche': v['fiche'], 'notation': v['notation'],
                           'raison': "aucune des %d preuve(s) de ps n'a d'appui lexical (j vide)" % len(ps)})

elements = list(els.values())
json.dump(elements, open(D / 'cle' / 'elements_bruts.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# entrée du dump des jetons : tous les textes de vertical/textes.json, dans l'ordre du rejeu (rejeu_phase_b.pl : fiches dans l'ordre du
# fichier, puis positif, négatif, indéterminé ; un seul lot UDPipe par langue, comme lire_et_coder/4)
ent = []
for x in json.load(open('/home/user/donnees/vertical/textes.json', encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        ent.append({'langue': x['langue'], 'k': x['k'], 'g': g, 'texte': x[g]})
json.dump(ent, open(D / 'intermediaires' / 'entree_jetons.json', 'w', encoding='utf-8'), ensure_ascii=False)

A = lambda l, f=lambda a: True: sum(1 for e in elements if e['langue'] == l for a in e['appuis'] if f(a))
stat = {
    'codes': len(cle),
    'codes_par_langue': dict(collections.Counter(v['langue'] for v in cle.values())),
    'codes_sans_appui_de_sens': sans_appui,
    'codes_avec_appuis_non_lexicaux_exclus_de_j': dict(non_lexicaux),
    'preuves': sum(nb_preuves.values()),
    'preuves_par_langue': {l: sum(n for i, n in nb_preuves.items() if cle[i]['langue'] == l) for l in ('fr', 'en')},
    'preuves_sans_appui_lexical_par_langue': dict(preuves_sans_appui),
    'codes_avec_plusieurs_preuves': sum(1 for n in nb_preuves.values() if n > 1),
    'appuis': sum(len(e['appuis']) for e in elements),
    'elements': len(elements),
    'elements_par_langue': dict(collections.Counter(e['langue'] for e in elements)),
    'appuis_par_langue': {l: A(l) for l in ('fr', 'en')},
    'appuis_chemin_par_langue': {l: A(l, lambda a: a['k'] == 'p') for l in ('fr', 'en')},
    'appuis_couverture_par_langue': {l: A(l, lambda a: a['k'] == 'c') for l in ('fr', 'en')},
    'appuis_chemin_triviaux_par_langue': {l: A(l, lambda a: a.get('k_trivial')) for l in ('fr', 'en')},
}
json.dump(stat, open(D / 'intermediaires' / 'stat_00.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: v for k, v in stat.items() if k != 'codes_sans_appui_de_sens'}, ensure_ascii=False))
