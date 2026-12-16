"""Construit la clé, les feuilles d'annotation (fr, en ; json et md) et le manifeste de l'échantillon.

    python3 -I 04_feuilles.py PRECISION_DIR

Entrées (dans PRECISION_DIR) : echantillon/tirage.json, echantillon/parents.tsv (ancêtres, arbre canonique : 03_arbre_parents.pl),
echantillon/population_effectifs.json ; /home/user/donnees/vertical/textes.json (textes des fiches) ; /home/user/donnees/base/iconclass.pl (libellés).
Protocole (PROTOCOLE.md, § « Ce que voit l'annotateur, et seulement cela ») : chaque élément = identifiant opaque, texte, notation, libellé dans la langue du
texte et en anglais, libellés des ancêtres. Rien d'autre : ni strate, ni statut, ni type de texte, ni visée, ni preuve, ni nombre d'hypothèses.
Identifiants : 8 caractères hexadécimaux tirés au hasard (random.Random("20261214:ids")), sans rapport avec l'ordre, la strate ou la langue.
Ordre des feuilles : mélange par random.Random("20261214:ordre:<langue>") de la liste des 100 éléments."""
import json, sys, re, random, pathlib, hashlib, collections

P = pathlib.Path(sys.argv[1])
GRAINE = 20261214
tir = json.load(open(P / 'echantillon' / 'tirage.json', encoding='utf-8'))
assert tir['graine'] == GRAINE
couples = tir['tirage']

# --- textes
textes = {}
for x in json.load(open('/home/user/donnees/vertical/textes.json', encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        textes[(x['langue'], g, x['k'])] = x[g]

# --- ancêtres et libellés
parents = {}
for l in open(P / 'echantillon' / 'parents.tsv', encoding='utf-8'):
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
for l in open('/home/user/donnees/base/iconclass.pl', encoding='utf-8'):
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

# --- identifiants opaques
rid = random.Random('%d:ids' % GRAINE)
ids = set()
while len(ids) < len(couples):
    ids.add('%08x' % rid.getrandbits(32))
ids = sorted(ids)
rid.shuffle(ids)
cle = {}
elements = collections.defaultdict(list)
for r, i in zip(couples, ids):
    cle[i] = {'langue': r['langue'], 'fiche': r['fiche'], 'type_de_texte': r['texte'], 'notation': r['notation'], 'strate': r['strate'],
              'statut_moteur': r['statut_moteur'], 'nombre_hypotheses': r['nb_hypotheses'], 'nombre_preuves': r['nb_preuves']}
    n = r['notation']
    lg = r['langue']
    elements[lg].append({
        'id': i,
        'texte': textes[(lg, r['texte'], r['fiche'])],
        'notation': n,
        'libelle_langue_du_texte': lib[(n, lg)],
        'libelle_en': lib[(n, 'en')],
        'ancetres': [{'notation': a, 'libelle_langue_du_texte': lib[(a, lg)], 'libelle_en': lib[(a, 'en')]} for a in ancetres(n)]})
json.dump(dict(sorted(cle.items())), open(P / 'echantillon' / 'cle.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# --- en-tête de feuille : texte du protocole recopié à l'identique (extraction mécanique)
proto = (P / 'PROTOCOLE.md').read_text(encoding='utf-8').split('\n')
i0 = proto.index('## Question et réponses')
i1 = proto.index('## Annotation et adjudication')
bloc = proto[i0 + 1:i1]
question = next(l for l in bloc if l.startswith('« '))
table = [l for l in bloc if l.startswith('|')]
iacc = next(i for i, l in enumerate(bloc) if l.startswith('Chaque réponse est accompagnée'))
accompagnement = [l for l in bloc[iacc:] if l.strip()]
assert len(table) == 5 and len(accompagnement) == 3

FORMAT = {
    'description': "Réponse attendue : un fichier json, une liste d'objets, un par élément de la feuille, avec les clés ci-dessous.",
    'cles': {
        'id': "l'identifiant opaque de l'élément, recopié",
        'reponse': "juste | fausse | indecidable",
        'specificite': "adequate | trop_generale ; pour une réponse juste seulement (la clé est absente pour fausse et indecidable)",
        'justification': "une ligne"},
    'exemple': [{'id': '00000000', 'reponse': 'juste', 'specificite': 'adequate', 'justification': '...'},
                {'id': '00000001', 'reponse': 'fausse', 'justification': '...'},
                {'id': '00000002', 'reponse': 'indecidable', 'justification': '...'}]}

manifeste_sources = {}
for nom, chemin in (('textes', '/home/user/donnees/vertical/textes.json'), ('iconclass.pl', '/home/user/donnees/base/iconclass.pl'),
                    ('codage_preuves.jsonl', str(P / 'rejeu_6c9eadb' / 'codage_preuves.jsonl')),
                    ('alternatives.jsonl', str(P / 'rejeu_6c9eadb' / 'alternatives.jsonl')),
                    ('k.pl (K iconclass_04)', '/home/user/donnees/k/iconclass_04/k.pl'),
                    ('codage_c5_iconclass_pas1.json', '/home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json'),
                    ('PROTOCOLE.md', str(P / 'PROTOCOLE.md'))):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for bl in iter(lambda: f.read(1 << 20), b''):
            h.update(bl)
    manifeste_sources[nom] = {'chemin': chemin, 'sha256': h.hexdigest()}

for lg in ('fr', 'en'):
    els = elements[lg]
    random.Random('%d:ordre:%s' % (GRAINE, lg)).shuffle(els)
    assert len(els) == 100
    feuille = {'titre': "Feuille d'annotation : précision de l'indexation libre (langue des textes : %s)" % lg,
               'langue_du_texte': lg,
               'question': question,
               'table_des_reponses': table,
               'accompagnement_des_reponses': accompagnement,
               'format_de_reponse': FORMAT,
               'elements': els}
    json.dump(feuille, open(P / 'feuilles' / ('%s.json' % lg), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    md = ["# " + feuille['titre'], '', '## Question', '', question, '', '## Réponses', ''] + table + ['', ''] + accompagnement + ['',
          '## Format de réponse', '', FORMAT['description'], '']
    md += ['- `%s` : %s' % (k, v) for k, v in FORMAT['cles'].items()]
    md += ['', '```json', json.dumps(FORMAT['exemple'], ensure_ascii=False, indent=1), '```', '', '## Éléments (%d)' % len(els), '']
    for n, e in enumerate(els, 1):
        md += ['### %d. `%s`' % (n, e['id']), '', 'Texte : %s' % e['texte'], '', 'Notation : `%s` — %s (en : %s)' % (e['notation'], e['libelle_langue_du_texte'], e['libelle_en']), '',
               'Ancêtres (de la racine au parent) :', '']
        md += ['- `%s` — %s (en : %s)' % (a['notation'], a['libelle_langue_du_texte'], a['libelle_en']) for a in e['ancetres']]
        md += ['']
    (P / 'feuilles' / ('%s.md' % lg)).write_text('\n'.join(md), encoding='utf-8')

eff = json.load(open(P / 'echantillon' / 'population_effectifs.json', encoding='utf-8'))
ech = collections.Counter('%s|%s|%s' % (c['langue'], c['strate'], c['type_de_texte']) for c in cle.values())
man = {'objet': "Échantillon de la mesure de précision de l'indexation libre (protocole PROTOCOLE.md ; bancs de développement)",
       'graine': GRAINE, 'python': sys.version.split()[0],
       'procedure': {
           'population': "01_population.py : codes conclus de c5 (statut conditionnel = etablie_sous_hypotheses du protocole de sortie ; aucun code etabli), listes issues d'un rejeu du codage c5 sur le moteur fusionné (worktree /home/user/oedipamaas-mesure-wt, HEAD 6c9eadb ; K /home/user/donnees/k/iconclass_04 ; base /home/user/donnees/base ; OEDIPAMAAS_DELAI=300 ; 200 fiches, pas 1 ; rejeu_phase_b.pl), dont les comptes par texte ont été contrôlés égaux à ceux de la mesure 6f09031 (controle_comptes.json)",
           'strate': "S1 = règle b2 de etude_selectivite_c5 (mot du texte = type de la requête, sans inclusion) ; S2 = reste",
           'tirage': "02_tirage.py : par langue S1 40 et S2 60 ; répartition positif/négatif/indéterminé proportionnelle (plus fort reste) ; random.Random(20261214).sample par cellule",
           'ancetres': "03_arbre_parents.pl : arbre canonique (socle/arbre.pl du dépôt courant, parent/2)",
           'feuilles': "04_feuilles.py : identifiants hexadécimaux aléatoires, ordre mélangé (graines '20261214:ids' et '20261214:ordre:<langue>')"},
       'population_effectifs': eff['effectifs'], 'population_par_langue_strate': eff['effectifs_par_langue_strate'],
       'textes_exclus': eff['textes_exclus'],
       'quotas': tir['quotas'], 'echantillon_effectifs': dict(sorted(ech.items())),
       'sources': manifeste_sources,
       'passe_du_rejeu': json.load(open(P / 'rejeu_6c9eadb' / 'passe_rejeu.json', encoding='utf-8')),
       'controle_comptes': json.load(open(P / 'echantillon' / 'controle_comptes.json', encoding='utf-8')),
       'tirage_abandonne': "Un premier tirage (même graine 20261214) avait été fait sur les listes du rejeu etude_hypotheses_kic/rejeu (commit 3eccd53, K 90cfde6d), faute de listes pour le moteur 6f09031/6c9eadb. Il est abandonné : la population doit être exactement celle du moteur fusionné (6c9eadb). Ses fichiers sont remplacés ; aucun annotateur ne les avait vus.",
       'limites_declarees': ["S1 est perceptible dans les feuilles : par construction (règle b2), le mot du texte est le type de la requête, donc des mots du libellé de la notation figurent plus souvent dans le texte pour S1. Aucun champ ne révèle la strate, mais l'annotateur peut le percevoir.",
                             "Les annotateurs sont des agents, bancs de développement seulement (PROTOCOLE.md, limites)."],
       'choix_d_execution': {'arrondi_des_quotas': 'plus fort reste (égalité départagée par l ordre positif, négatif, indéterminé)', 'nombre_d_hypotheses': "H reconstruit comme dans etude_selectivite_c5 (minimum des preuves émises), absent des feuilles"},
       'fichiers': {'cle.json': "id -> langue, fiche, type de texte, notation, strate, statut moteur, nombre d'hypothèses, nombre de preuves (NE PAS donner aux annotateurs)",
                    'tirage.json': 'couples tirés (avec strate)', 'population.jsonl': 'population complète (avec strate)',
                    'population_effectifs.json': 'effectifs et textes exclus', 'parents.tsv': 'ancêtres des notations tirées'}}
json.dump(man, open(P / 'echantillon' / 'manifeste.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(man['echantillon_effectifs'], indent=1))
