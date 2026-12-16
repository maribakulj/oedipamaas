"""Contrôles de non-fuite (strate, statut, type de texte, visée, preuve) des feuilles et de cohérence échantillon/clé.

    python3 -I 05_verifier.py PRECISION_DIR     -> écrit echantillon/verification.json ; sortie non nulle au premier échec."""
import json, sys, re, pathlib, statistics, random, collections

P = pathlib.Path(sys.argv[1])
cle = json.load(open(P / 'echantillon' / 'cle.json', encoding='utf-8'))
res = {}
echecs = []


def ok(nom, cond, detail=None):
    res[nom] = {'ok': bool(cond), 'detail': detail}
    if not cond:
        echecs.append(nom)


proto = (P / 'PROTOCOLE.md').read_text(encoding='utf-8')
CLES_ELEMENT = ['id', 'texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres']
CLES_ANCETRE = ['notation', 'libelle_langue_du_texte', 'libelle_en']
rng = random.Random(1)


def mann_whitney_z(a, b):
    """z de la statistique de Mann-Whitney (approximation normale) : a contre b"""
    allv = sorted([(x, 0) for x in a] + [(x, 1) for x in b], key=lambda t: t[0])
    rang = {}
    i = 0
    while i < len(allv):
        j = i
        while j + 1 < len(allv) and allv[j + 1][0] == allv[i][0]:
            j += 1
        for k in range(i, j + 1):
            rang[k] = (i + j) / 2 + 1
        i = j + 1
    ra = sum(rang[k] for k in range(len(allv)) if allv[k][1] == 0)
    n1, n2 = len(a), len(b)
    u = ra - n1 * (n1 + 1) / 2
    mu, sd = n1 * n2 / 2, (n1 * n2 * (n1 + n2 + 1) / 12) ** 0.5
    return (u - mu) / sd


tous_ids = []
for lg in ('fr', 'en'):
    f = json.load(open(P / 'feuilles' / ('%s.json' % lg), encoding='utf-8'))
    els = f['elements']
    ids = [e['id'] for e in els]
    tous_ids += ids
    ok('%s_100_elements' % lg, len(els) == 100)
    ok('%s_cles_identiques_tous_elements' % lg, all(list(e) == CLES_ELEMENT and all(list(a) == CLES_ANCETRE for a in e['ancetres']) for e in els))
    ok('%s_ids_hex8_uniques' % lg, all(re.fullmatch(r'[0-9a-f]{8}', i) for i in ids) and len(set(ids)) == 100)
    ok('%s_ids_dans_la_cle_et_langue' % lg, all(i in cle and cle[i]['langue'] == lg for i in ids) and sorted(ids) == sorted(k for k, v in cle.items() if v['langue'] == lg))
    ok('%s_cles_de_tete_attendues' % lg, list(f) == ['titre', 'langue_du_texte', 'question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse', 'elements'])
    # question et table recopiées à l'identique
    ok('%s_question_identique_au_protocole' % lg, f['question'] in proto.split('\n') and all(l in proto.split('\n') for l in f['table_des_reponses'] + f['accompagnement_des_reponses']))
    # aucun terme de strate / statut / type de texte / visée / preuve dans la feuille (hors texte des descriptions et libellés)
    tete = json.dumps({k: v for k, v in f.items() if k != 'elements'}, ensure_ascii=False).lower()
    interdits = ['strate', 's1', 's2', 'statut', 'positif', 'negatif', 'négatif', 'indetermine', 'indéterminé', 'visée', 'visee', 'preuve', 'hypoth', 'conditionnel', 'moteur']
    ok('%s_tete_sans_terme_interdit' % lg, not [t for t in interdits if t in tete], [t for t in interdits if t in tete])
    # position dans la feuille et id contre strate : aucun lien (Mann-Whitney, |z| < 3 ; 100 éléments)
    pos = {e['id']: n for n, e in enumerate(els)}
    z_pos = mann_whitney_z([pos[i] for i in ids if cle[i]['strate'] == 'S1'], [pos[i] for i in ids if cle[i]['strate'] == 'S2'])
    val = {i: int(i, 16) for i in ids}
    z_id = mann_whitney_z([val[i] for i in ids if cle[i]['strate'] == 'S1'], [val[i] for i in ids if cle[i]['strate'] == 'S2'])
    ok('%s_position_independante_de_la_strate' % lg, abs(z_pos) < 3, {'z_mann_whitney': round(z_pos, 3)})
    ok('%s_id_independant_de_la_strate' % lg, abs(z_id) < 3, {'z_mann_whitney': round(z_id, 3)})
    # caractéristiques visibles par strate (descriptif, pas un test) : longueur du texte, profondeur d'ancêtres
    desc = {}
    for s in ('S1', 'S2'):
        es = [e for e in els if cle[e['id']]['strate'] == s]
        desc[s] = {'n': len(es), 'longueur_texte_moy': round(statistics.mean(len(e['texte']) for e in es), 1), 'nb_ancetres_moy': round(statistics.mean(len(e['ancetres']) for e in es), 2)}
    res['%s_caracteristiques_visibles_par_strate_descriptif' % lg] = desc
    # préfixes d'id : pas de préfixe commun révélateur
    pref = collections.defaultdict(collections.Counter)
    for i in ids:
        pref[i[0]][cle[i]['strate']] += 1
    res['%s_premier_caractere_id_par_strate_descriptif' % lg] = {k: dict(v) for k, v in sorted(pref.items())}
    # le json de feuille ne contient aucun champ de la clé (fiche, strate...) hors texte
    sans_texte = json.dumps([{k: v for k, v in e.items() if k not in ('texte',)} for e in els], ensure_ascii=False)
    ok('%s_aucune_valeur_de_strate_dans_les_elements' % lg, not re.search(r'"S[12]"', sans_texte))
    # md = json
    md = (P / 'feuilles' / ('%s.md' % lg)).read_text(encoding='utf-8')
    ok('%s_md_contient_tous_les_ids_dans_le_meme_ordre' % lg, re.findall(r'^### \d+\. `([0-9a-f]{8})`', md, re.M) == ids)
ok('ids_uniques_entre_langues', len(set(tous_ids)) == 200)

# échantillon : effectifs par langue x strate, cohérence cle / tirage
eff = collections.Counter((v['langue'], v['strate']) for v in cle.values())
ok('effectifs_40_60_par_langue', all(eff[(l, 'S1')] == 40 and eff[(l, 'S2')] == 60 for l in ('fr', 'en')), {'%s|%s' % k: v for k, v in eff.items()})
ok('couples_distincts', len({(v['langue'], v['type_de_texte'], v['fiche'], v['notation']) for v in cle.values()}) == 200)
# les codes tirés sont bien dans la population avec la strate indiquée
pop = {}
for l in open(P / 'echantillon' / 'population.jsonl', encoding='utf-8'):
    r = json.loads(l)
    pop[(r['langue'], r['texte'], r['fiche'], r['notation'])] = r
ok('tires_dans_la_population_avec_meme_strate', all((v['langue'], v['type_de_texte'], v['fiche'], v['notation']) in pop and
   pop[(v['langue'], v['type_de_texte'], v['fiche'], v['notation'])]['strate'] == v['strate'] for v in cle.values()))
json.dump(res, open(P / 'echantillon' / 'verification.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: v['ok'] if isinstance(v, dict) and 'ok' in v else v for k, v in res.items()}, ensure_ascii=False, indent=1))
if echecs:
    print('ECHECS :', echecs)
    sys.exit(1)
