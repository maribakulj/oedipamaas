"""Construit la clé, les feuilles d'annotation (fr, en ; json et md) et le manifeste de l'échantillon (campagne c5 du 19/12).

    python3 -I 04_feuilles.py SORTIE_RACINE ETATS_DIR DIR_1412 SOCLE_DIR

SORTIE_RACINE contient echantillon/ (tirage.json, reemplois.json, parents.tsv, population_effectifs.json, controle_signatures.json, population.jsonl) ;
écrit echantillon/cle.json, echantillon/manifeste.json, feuilles/{fr,en}.{json,md}.
Imite 04_feuilles.py du 14/12 : chaque élément = identifiant opaque, texte, notation, libellé dans la langue du texte et en anglais, libellés des ancêtres.
Rien d'autre : ni état, ni signature, ni classe, ni strate, ni S1/S2, ni statut du moteur, ni type de texte, ni poids (CAMPAGNE_C5_1912.md § 4.5).
L'en-tête de feuille (question, table des réponses, accompagnement, format de réponse) est recopié mot pour mot de feuilles/fr.json du 14/12 et
recontrôlé contre PROTOCOLE.md du 14/12.
Identifiants : 8 caractères hexadécimaux tirés au hasard (random.Random("20261219:ids")), distincts de ceux du 14/12.
Ordre : mélange par random.Random("20261219:ordre:<langue>").
Les feuilles portent tous les éléments, anciens (première phase) et complément (deuxième phase, règle du 20/12 : voir 02_tirage.py) ; rien ne les distingue
(la clé seule porte phase, cellule_phase1, motif de filtres, a_pref_historique, a_pref_rang, a_lex).
Les couples réemployés du 14/12 (reemplois.json) ne vont pas sur les feuilles."""
import json, sys, re, random, pathlib, hashlib, collections

R = pathlib.Path(sys.argv[1])
ETATS = pathlib.Path(sys.argv[2])
D14 = pathlib.Path(sys.argv[3])
SOCLE = pathlib.Path(sys.argv[4])
E = R / 'echantillon'
GRAINE = 20261219
tir = json.load(open(E / 'tirage.json', encoding='utf-8'))
assert tir['graine'] == GRAINE
couples = [t for t in tir['tirage'] if not t['reemploi_1412']]
reemployes = [t for t in tir['tirage'] if t['reemploi_1412']]

# --- textes
textes = {}
for x in json.load(open(ETATS / 'textes' / 'textes.json', encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        if x[g] is not None:
            textes[(x['langue'], g, x['k'])] = x[g]

# --- ancêtres et libellés
parents = {}
for l in open(E / 'parents.tsv', encoding='utf-8'):
    n, p = l.rstrip('\n').split('\t')
    parents[n] = None if p == '-' else p


def ancetres(n):
    out = []
    while parents[n] is not None:
        n = parents[n]
        out.append(n)
    return out[::-1]      # de la racine au parent


besoin = set()
for r in couples:
    besoin.add(r['notation'])
    besoin.update(ancetres(r['notation']))
pat = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(fr|en)', '((?:[^'\\]|\\.)*)'\)\.$")
lib = {}
ICONCLASS = ETATS / 'E7' / 'base' / 'iconclass.pl'
for l in open(ICONCLASS, encoding='utf-8'):
    if l.startswith('libelle('):
        m = pat.match(l.rstrip('\n'))
        if m:
            n = m.group(1).replace("\\'", "'")
            if n in besoin:
                assert (n, m.group(2)) not in lib, 'libellé en double ' + n
                lib[(n, m.group(2))] = m.group(3).replace("\\'", "'")
manq = sorted((n, lg) for n in besoin for lg in ('fr', 'en') if (n, lg) not in lib)
if manq:
    raise SystemExit('libellés absents (protocole inapplicable sur ce point) : %s' % manq)

# --- identifiants opaques (distincts de ceux du 14/12)
ids14 = set(json.load(open(D14 / 'echantillon' / 'cle.json', encoding='utf-8')))
rid = random.Random('%d:ids' % GRAINE)
ids = set()
while len(ids) < len(couples):
    i = '%08x' % rid.getrandbits(32)
    if i not in ids14:
        ids.add(i)
ids = sorted(ids)
rid.shuffle(ids)
cle = {}
elements = collections.defaultdict(list)
for r, i in zip(couples, ids):
    cle[i] = {'langue': r['langue'], 'fiche': r['fiche'], 'type_de_texte': r['type_de_texte'], 'notation': r['notation'], 'classe': r['classe'], 'strate': r['strate'],
              'signature': r['signature'], 'premier_etat': r['premier_etat'], 'cellule': r['cellule'], 'N_cellule': r['N_cellule'], 'n_cellule': r['n_cellule'],
              'poids': r['poids'], 'poids_fraction': r['poids_fraction'], 'a_c': r['a_c'], 'a_cert': r['a_cert'], 'a_renf': r['a_renf'], 'comparable': r['comparable'],
              'cellule_phase1': r['cellule_phase1'], 'phase': r['phase'], 'motif_filtres': r['motif_filtres'],
              'a_pref_historique': r['a_pref_historique'], 'a_pref_rang': r['a_pref_rang'], 'a_lex': r['a_lex'],
              'statut_moteur': r['statut_moteur'], 'nombre_hypotheses': r['nombre_hypotheses'], 'nombre_preuves': r['nombre_preuves'], 'reemploi_1412': False}
    n = r['notation']
    lg = r['langue']
    elements[lg].append({
        'id': i,
        'texte': textes[(lg, r['type_de_texte'], r['fiche'])],
        'notation': n,
        'libelle_langue_du_texte': lib[(n, lg)],
        'libelle_en': lib[(n, 'en')],
        'ancetres': [{'notation': a, 'libelle_langue_du_texte': lib[(a, lg)], 'libelle_en': lib[(a, 'en')]} for a in ancetres(n)]})
json.dump(dict(sorted(cle.items())), open(E / 'cle.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# --- en-tête de feuille : recopié de la feuille fr du 14/12, recontrôlé contre PROTOCOLE.md du 14/12
f14 = json.load(open(D14 / 'feuilles' / 'fr.json', encoding='utf-8'))
question, table, accompagnement, FORMAT = f14['question'], f14['table_des_reponses'], f14['accompagnement_des_reponses'], f14['format_de_reponse']
proto = (D14 / 'PROTOCOLE.md').read_text(encoding='utf-8').split('\n')
i0 = proto.index('## Question et réponses')
i1 = proto.index('## Annotation et adjudication')
bloc = proto[i0 + 1:i1]
assert question == next(l for l in bloc if l.startswith('« '))
assert table == [l for l in bloc if l.startswith('|')]
iacc = next(i for i, l in enumerate(bloc) if l.startswith('Chaque réponse est accompagnée'))
assert accompagnement == [l for l in bloc[iacc:] if l.strip()]
assert len(table) == 5 and len(accompagnement) == 3

for lg in ('fr', 'en'):
    els = elements[lg]
    random.Random('%d:ordre:%s' % (GRAINE, lg)).shuffle(els)
    feuille = {'titre': "Feuille d'annotation : précision de l'indexation libre (langue des textes : %s)" % lg,
               'langue_du_texte': lg,
               'question': question,
               'table_des_reponses': table,
               'accompagnement_des_reponses': accompagnement,
               'format_de_reponse': FORMAT,
               'elements': els}
    json.dump(feuille, open(R / 'feuilles' / ('%s.json' % lg), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    md = ["# " + feuille['titre'], '', '## Question', '', question, '', '## Réponses', ''] + table + ['', ''] + accompagnement + ['',
          '## Format de réponse', '', FORMAT['description'], '']
    md += ['- `%s` : %s' % (k, v) for k, v in FORMAT['cles'].items()]
    md += ['', '```json', json.dumps(FORMAT['exemple'], ensure_ascii=False, indent=1), '```', '', '## Éléments (%d)' % len(els), '']
    for n, e in enumerate(els, 1):
        md += ['### %d. `%s`' % (n, e['id']), '', 'Texte : %s' % e['texte'], '', 'Notation : `%s` — %s (en : %s)' % (e['notation'], e['libelle_langue_du_texte'], e['libelle_en']), '',
               'Ancêtres (de la racine au parent) :', '']
        md += ['- `%s` — %s (en : %s)' % (a['notation'], a['libelle_langue_du_texte'], a['libelle_en']) for a in e['ancetres']]
        md += ['']
    (R / 'feuilles' / ('%s.md' % lg)).write_text('\n'.join(md), encoding='utf-8')


def sha(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for bl in iter(lambda: f.read(1 << 20), b''):
            h.update(bl)
    return h.hexdigest()


sources = {'textes.json': ETATS / 'textes' / 'textes.json', 'iconclass.pl (E7/base)': ICONCLASS,
           'couples.jsonl E0..E7': None, 'arbre.pl (socle)': SOCLE / 'arbre.pl', 'PROTOCOLE.md du 14/12': D14 / 'PROTOCOLE.md',
           'feuilles/fr.json du 14/12': D14 / 'feuilles' / 'fr.json', 'cle.json du 14/12': D14 / 'echantillon' / 'cle.json',
           'decisions.json du 14/12': D14 / 'adjudication' / 'decisions.json',
           'population.jsonl': E / 'population.jsonl'}
manifeste_sources = {}
for nom, chemin in sources.items():
    if chemin is None:
        manifeste_sources[nom] = {('E%d' % i): {'chemin': str(ETATS / ('E%d' % i) / 'couples.jsonl'), 'sha256': sha(ETATS / ('E%d' % i) / 'couples.jsonl')} for i in range(8)}
    else:
        # le chemin de population.jsonl est relatif à SORTIE_RACINE (le manifeste ne dépend pas du dossier de sortie)
        manifeste_sources[nom] = {'chemin': 'echantillon/population.jsonl' if chemin == E / 'population.jsonl' else str(chemin), 'sha256': sha(chemin)}

eff = json.load(open(E / 'population_effectifs.json', encoding='utf-8'))
ech_cellule = collections.OrderedDict()
for nom, d in sorted(tir['cellules'].items()):
    sur_feuille = sum(1 for c in cle.values() if c['cellule'] == nom)
    ech_cellule[nom] = {'population': d['population'], 'effectif_strate_vise': d.get('effectif_strate_vise', d.get('effectif_vise')), 'echantillon': d['echantillon'],
                        'sur_feuille': sur_feuille, 'reemploi_1412': d['echantillon'] - sur_feuille, 'poids_inclusion': d['poids_inclusion']}
    if '|commun|' in nom:          # sous-cellule de la deuxième phase (écart de mise en œuvre du 20/12)
        ech_cellule[nom].update({'cellule_phase1': d['cellule_phase1'], 'phase1': d['phase1'], 'phase2': d['phase2']})
man = {'objet': "Échantillon de la campagne c5 du 19/12 (précision de l'indexation libre, comparable à la baseline du 14/12, avec ablations ; bancs de développement)",
       'protocole': 'docs/mesures/CAMPAGNE_C5_1912.md, §§ 1, 3, 4, 5',
       'graine': GRAINE, 'python': sys.version.split()[0],
       'population_union': eff['union'], 'population_par_langue_classe_strate_signature': eff['effectifs'],
       'population_par_langue_signature': eff['effectifs_par_langue_signature'],
       'controle_signatures': json.load(open(E / 'controle_signatures.json', encoding='utf-8')),
       'budget': tir['budget'],
       'ecart_de_mise_en_oeuvre': tir['ecart_de_mise_en_oeuvre'],
       'cellules': ech_cellule,
       'cellules_phase1': tir['cellules_phase1'],
       'complement': {'nombre': tir['complement']['nombre'], 'plafond_escalade': tir['complement']['plafond_escalade'], 'graine': tir['graine_complement'],
                      'effectif_vise_par_sous_cellule': 15, 'par_sous_cellule': tir['complement']['par_sous_cellule'],
                      'nulls_dans_cellules_commun': tir['complement']['nulls_dans_cellules_commun'],
                      'nulls_dans_E7_toute_la_population': json.load(open(E / 'volumes.json', encoding='utf-8'))['nulls']['comptes'],
                      'note_nulls': "un null de filtre compte comme non retenu (faux) ; aucun null dans les cellules commun ; les null de E7 sont dans les cellules gagne, non subdivisées"},
       'nombre_tire': tir['nombre_tire'], 'nombre_phase1': tir['nombre_phase1'], 'nombre_complement': tir['complement']['nombre'], 'nombre_reemplois': tir['nombre_reemplois'], 'nombre_sur_feuilles': len(couples),
       'elements_par_feuille': {lg: len(elements[lg]) for lg in ('fr', 'en')},
       'reemplois': [{'langue': r['langue'], 'fiche': r['fiche'], 'type_de_texte': r['type_de_texte'], 'notation': r['notation'], 'id_1412': r['id_1412'],
                      'cellule': r['cellule'], 'reponse': r['reponse'], 'specificite': r['specificite']} for r in json.load(open(E / 'reemplois.json', encoding='utf-8'))],
       'info_1412_dans_les_etats': tir['info_1412_dans_les_etats'],
       'concentration_par_texte': {k: v for k, v in eff['concentration_par_texte'].items() if not k.startswith(('fr|commun', 'en|commun'))},
       'sources': manifeste_sources,
       'procedure': {'population': "00_population.py : U = union des couples conclus de E0..E7 ; signature, classe, S1/S2 (s1_b2 du premier état) ; filtres A-pref et A-lex de E7 (etats/E7_pref, etats/E7_lex)",
                     'tirage': "02_tirage.py : phase 1 : random.Random(20261219), une instance ; cellules fr puis en, classes commun/perdu/gagne, S1 puis S2, signatures triées ; sample par cellule, couples triés par (fiche, type, notation) ; phase 2 (complément, écart de mise en œuvre du 20/12) : random.Random('20261219:complement'), sous-cellules des cellules commun par motif de filtres, jusqu'à 15 éléments par sous-cellule",
                     'ancetres': "03_arbre_parents.pl : arbre canonique (socle/arbre.pl de l'état E0, identique à E7)",
                     'feuilles': "04_feuilles.py : identifiants hexadécimaux aléatoires, ordre mélangé (graines '20261219:ids' et '20261219:ordre:<langue>')"},
       'choix_d_execution': ["ÉCART DE MISE EN ŒUVRE au protocole (§ 4.3), règle de l'orchestrateur du 20/12, avant toute annotation et toute remise de feuille : " + tir['ecart_de_mise_en_oeuvre'] + " Les feuilles fr et en sont régénérées avec tous les éléments (nouveaux identifiants opaques, nouvel ordre, mêmes graines nommées) ; rien sur la feuille ne trahit le complément.","Répartition de l'effectif d'une strate entre signatures proportionnellement à leur effectif, plus fort reste (fr gagne S1 : 00000011 et 01111111 ; fr perdu S2 : 11000000 et 11111100) : détail de mise en œuvre, non prévu littéralement par le protocole (consigné comme tel).",
                             "Cellule de pondération = langue|classe|S|signature ; poids d'inclusion N/n, n comptant les couples réemployés.",
                             "Les couples des textes exclus au 14/12 et rendus à bout par le rejeu (fiches fr 28, 84, 142) sont dans U (couples conclus de E0 rejoué) ; le périmètre comparable de mesurer.py les écarte, comme le texte 156 (exclu en E0 à E5, codé en E6 et E7).",
                             "Le budget de 520 nouveaux couples est évalué sur l'effectif prévu avant tirage (réemplois non connus à ce stade)."],
       'limites_declarees': ["Un couple de classe gagne fr 00000011 vient presque tout entier de deux textes (voir concentration_par_texte) : l'attribution E5 -> E6 repose sur peu de textes.",
                             "S1 est perceptible dans les feuilles (règle b2 : un mot du texte est le type de la requête), comme le 14/12.",
                             "Annotateurs agents d'un même type ; bancs de développement seulement (CAMPAGNE_C5_1912.md § 6)."],
       'fichiers': {'cle.json': "id -> langue, fiche, type de texte, notation, classe, strate, signature, cellule (sous-cellule pour commun), cellule_phase1, phase, motif_filtres, poids, filtres E7 dont a_pref_historique, a_pref_rang, a_lex (NE PAS donner aux annotateurs)",
                    'tirage.json': 'tous les couples tirés (feuilles et réemplois), avec cellules et poids', 'reemplois.json': 'couples réemployés du 14/12 avec leur référence adjugée',
                    'population.jsonl': 'population U complète', 'population_effectifs.json': 'effectifs par cellule et concentration par texte',
                    'volumes.json': 'effectifs de couples par groupe de signature et textes codés par état (mesurer.py)', 'parents.tsv': 'ancêtres des notations tirées'}}
json.dump(man, open(E / 'manifeste.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({'sur_feuilles': len(couples), 'par_feuille': man['elements_par_feuille'], 'reemplois': len(reemployes)}))
