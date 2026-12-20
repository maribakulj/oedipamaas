"""Contrôles des feuilles de la campagne c5 du 19/12 : aucune colonne interdite, tous les éléments présents, réemplois absents, cohérence clé/tirage/poids.

    python3 -I 05_verifier.py SORTIE_RACINE DIR_1412 ETATS_DIR    -> écrit echantillon/verification.json ; sortie non nulle au premier échec.

Imite 05_verifier.py du 14/12 (CAMPAGNE_C5_1912.md § 4.5 : les feuilles ne disent ni l'état, ni la signature, ni la strate, ni le filtre)."""
import json, sys, re, pathlib, statistics, collections

R = pathlib.Path(sys.argv[1])
D14 = pathlib.Path(sys.argv[2])
ETATS = pathlib.Path(sys.argv[3])
E = R / 'echantillon'
cle = json.load(open(E / 'cle.json', encoding='utf-8'))
tir = json.load(open(E / 'tirage.json', encoding='utf-8'))
reemplois = json.load(open(E / 'reemplois.json', encoding='utf-8'))
cle14 = json.load(open(D14 / 'echantillon' / 'cle.json', encoding='utf-8'))
f14 = json.load(open(D14 / 'feuilles' / 'fr.json', encoding='utf-8'))
res = {}
echecs = []


def ok(nom, cond, detail=None):
    res[nom] = {'ok': bool(cond), 'detail': detail}
    if not cond:
        echecs.append(nom)


CLES_ELEMENT = ['id', 'texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres']
CLES_ANCETRE = ['notation', 'libelle_langue_du_texte', 'libelle_en']
CLES_TETE = ['titre', 'langue_du_texte', 'question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse', 'elements']
# valeurs exactes qui trahiraient une information de la clé (strate, classe, type de texte, statut, signature, état)
VALEURS_INTERDITES = {'S1', 'S2', 'commun', 'perdu', 'gagne', 'transitoire', 'positif', 'negatif', 'indetermine', 'conditionnel', 'etabli', 'etablie',
                      'etablie_sous_hypotheses'} | {'E%d' % i for i in range(8)}
TERMES_TETE_INTERDITS = ['strate', 's1', 's2', 'statut', 'positif', 'negatif', 'négatif', 'indetermine', 'indéterminé', 'visée', 'visee', 'preuve', 'hypoth',
                         'conditionnel', 'moteur', 'signature', 'classe', 'commun', 'perdu', 'gagne', 'transitoire', 'filtre', 'certifi', 'renforc', 'poids', 'état']


def mann_whitney_z(a, b):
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


def valeurs_chaines(x):
    if isinstance(x, str):
        yield x
    elif isinstance(x, dict):
        for v in x.values():
            yield from valeurs_chaines(v)
    elif isinstance(x, list):
        for v in x:
            yield from valeurs_chaines(v)


a_placer = collections.Counter((t['langue'], t['fiche'], t['type_de_texte'], t['notation']) for t in tir['tirage'] if not t['reemploi_1412'])
cles_reemploi = {(r['langue'], r['fiche'], r['type_de_texte'], r['notation']) for r in reemplois}
ok('reemplois_coherents_avec_tirage', cles_reemploi == {(t['langue'], t['fiche'], t['type_de_texte'], t['notation']) for t in tir['tirage'] if t['reemploi_1412']}
   and len(reemplois) == tir['nombre_reemplois'])
ok('reemplois_sont_des_couples_du_1412', all(r['id_1412'] in cle14 and (cle14[r['id_1412']]['langue'], cle14[r['id_1412']]['fiche'], cle14[r['id_1412']]['type_de_texte'],
                                                                       cle14[r['id_1412']]['notation']) == (r['langue'], r['fiche'], r['type_de_texte'], r['notation']) for r in reemplois))
ok('reemplois_ont_une_reference', all(r['reponse'] in ('juste', 'fausse', 'indecidable') for r in reemplois))
ok('couples_a_placer_distincts', all(v == 1 for v in a_placer.values()))

tous_ids, vus = [], []
for lg in ('fr', 'en'):
    f = json.load(open(R / 'feuilles' / ('%s.json' % lg), encoding='utf-8'))
    els = f['elements']
    ids = [e['id'] for e in els]
    tous_ids += ids
    attendu = sum(1 for k in a_placer if k[0] == lg)
    ok('%s_nombre_d_elements_attendu' % lg, len(els) == attendu, {'feuille': len(els), 'attendu': attendu})
    ok('%s_cles_de_tete_attendues' % lg, list(f) == CLES_TETE)
    ok('%s_cles_identiques_tous_elements' % lg, all(list(e) == CLES_ELEMENT and all(list(a) == CLES_ANCETRE for a in e['ancetres']) for e in els))
    ok('%s_ids_hex8_uniques_et_distincts_du_1412' % lg, all(re.fullmatch(r'[0-9a-f]{8}', i) for i in ids) and len(set(ids)) == len(ids) and not set(ids) & set(cle14))
    ids_ok = all(i in cle and cle[i]['langue'] == lg for i in ids) and sorted(ids) == sorted(k for k, v in cle.items() if v['langue'] == lg)
    ok('%s_ids_dans_la_cle_et_langue' % lg, ids_ok)
    vus += [(lg, e['texte'], e['notation']) for e in els]
    if not ids_ok:
        continue          # les contrôles suivants lisent la clé : l'échec est déjà consigné
    # en-tête identique à la feuille fr du 14/12 (mot pour mot), titre de même forme
    ok('%s_entete_identique_au_1412' % lg, all(f[k] == f14[k] for k in ('question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse')) and
       f['titre'] == f14['titre'].replace('langue des textes : fr', 'langue des textes : %s' % lg))
    tete = json.dumps({k: v for k, v in f.items() if k != 'elements'}, ensure_ascii=False).lower()
    ok('%s_tete_sans_terme_interdit' % lg, not [t for t in TERMES_TETE_INTERDITS if t in tete], [t for t in TERMES_TETE_INTERDITS if t in tete])
    # aucune valeur exacte de la clé dans les éléments
    fuite = sorted({v for e in els for v in valeurs_chaines(e) if v in VALEURS_INTERDITES})
    ok('%s_aucune_valeur_de_la_cle_dans_les_elements' % lg, not fuite, fuite)
    ok('%s_aucun_motif_de_signature_dans_les_elements' % lg, not any(re.fullmatch(r'[01]{8}', v) for e in els for v in valeurs_chaines({k: x for k, x in e.items() if k != 'texte'})))
    # chaque couple à placer figure une fois ; aucun couple réemployé sur la feuille
    ok('%s_couples_de_la_cle_presents_une_fois' % lg, sorted((cle[i]['fiche'], cle[i]['type_de_texte'], cle[i]['notation']) for i in ids) ==
       sorted((k[1], k[2], k[3]) for k in a_placer if k[0] == lg))
    # position et id indépendants de la strate et de la classe (Mann-Whitney, |z| < 3)
    pos = {e['id']: n for n, e in enumerate(els)}
    val = {i: int(i, 16) for i in ids}
    # le complément (phase 2, écart de mise en œuvre du 20/12) et les filtres A-pref / A-lex ne doivent pas se lire dans l'ordre ni dans les identifiants
    cibles_indep = [('strate_S1', lambda c: c['strate'] == 'S1'), ('phase_2', lambda c: c['phase'] == 2), ('a_pref_rang', lambda c: bool(c['a_pref_rang'])),
                    ('a_pref_historique', lambda c: bool(c['a_pref_historique']))] + ([('a_lex', lambda c: bool(c['a_lex']))] if lg == 'fr' else [])
    for cible, cond in cibles_indep + [('classe_%s' % cl, (lambda cl: lambda c: c['classe'] == cl)(cl)) for cl in ('commun', 'perdu', 'gagne')]:
        a = [i for i in ids if cond(cle[i])]
        b = [i for i in ids if not cond(cle[i])]
        if len(a) >= 5 and len(b) >= 5:
            zp = mann_whitney_z([pos[i] for i in a], [pos[i] for i in b])
            zi = mann_whitney_z([val[i] for i in a], [val[i] for i in b])
            ok('%s_position_independante_de_%s' % (lg, cible), abs(zp) < 3, {'z': round(zp, 3), 'n': [len(a), len(b)]})
            ok('%s_id_independant_de_%s' % (lg, cible), abs(zi) < 3, {'z': round(zi, 3)})
        else:
            res['%s_independance_%s_non_testee' % (lg, cible)] = {'raison': 'groupe de moins de 5 éléments', 'n': [len(a), len(b)]}
    # caractéristiques visibles par classe (descriptif)
    desc = {}
    for cl in ('commun', 'perdu', 'gagne'):
        es = [e for e in els if cle[e['id']]['classe'] == cl]
        if es:
            desc[cl] = {'n': len(es), 'longueur_texte_moy': round(statistics.mean(len(e['texte']) for e in es), 1), 'nb_ancetres_moy': round(statistics.mean(len(e['ancetres']) for e in es), 2)}
    res['%s_caracteristiques_visibles_par_classe_descriptif' % lg] = desc
    md = (R / 'feuilles' / ('%s.md' % lg)).read_text(encoding='utf-8')
    ok('%s_md_contient_tous_les_ids_dans_le_meme_ordre' % lg, re.findall(r'^### \d+\. `([0-9a-f]{8})`', md, re.M) == ids)
ok('ids_uniques_entre_langues', len(set(tous_ids)) == len(tous_ids) == len(cle))

# réemplois absents des feuilles : par couple (langue, texte, notation) et par identifiant du 14/12
textes = {}
for x in json.load(open(ETATS / 'textes' / 'textes.json', encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        if x[g] is not None:
            textes[(x['langue'], g, x['k'])] = x[g]
couples_reemploi_texte = {(r['langue'], textes[(r['langue'], r['type_de_texte'], r['fiche'])], r['notation']) for r in reemplois}
ok('reemplois_absents_des_feuilles_par_texte_et_notation', not (couples_reemploi_texte & set(vus)))
ids_1412 = {r['id_1412'] for r in reemplois}
ok('reemplois_absents_des_feuilles_par_id', not (ids_1412 & set(tous_ids)))
ok('reemplois_absents_de_la_cle', not any((v['langue'], v['fiche'], v['type_de_texte'], v['notation']) in cles_reemploi for v in cle.values()))
ok('cle_marque_non_reemploi', all(v['reemploi_1412'] is False for v in cle.values()))

# cohérence échantillon / population / poids
n_cell = collections.Counter(t['cellule'] for t in tir['tirage'])
ok('effectifs_par_cellule_egaux_aux_quotas', all(n_cell[nom] == d['echantillon'] for nom, d in tir['cellules'].items()) and sum(n_cell.values()) == tir['nombre_tire'])
ok('chaque_cellule_non_vide_est_representee', all(d['echantillon'] >= 1 for d in tir['cellules'].values() if d['population'] > 0))
ok('somme_des_poids_egale_effectif_de_cellule', all(abs(sum(t['poids'] for t in tir['tirage'] if t['cellule'] == nom) - d['population']) < 1e-9 for nom, d in tir['cellules'].items()))
par_cle_tirage = {(t['langue'], t['fiche'], t['type_de_texte'], t['notation']): t for t in tir['tirage']}
ok('cle_poids_egal_poids_du_tirage', all(c['poids'] == par_cle_tirage[(c['langue'], c['fiche'], c['type_de_texte'], c['notation'])]['poids'] and
   c['cellule'] == par_cle_tirage[(c['langue'], c['fiche'], c['type_de_texte'], c['notation'])]['cellule'] for c in cle.values()))
pop = {}
for l in open(E / 'population.jsonl', encoding='utf-8'):
    r = json.loads(l)
    pop[(r['langue'], r['fiche'], r['type_de_texte'], r['notation'])] = r
ok('tires_dans_la_population_avec_memes_attributs', all((t['langue'], t['fiche'], t['type_de_texte'], t['notation']) in pop and
   pop[(t['langue'], t['fiche'], t['type_de_texte'], t['notation'])]['signature'] == t['signature'] and
   pop[(t['langue'], t['fiche'], t['type_de_texte'], t['notation'])]['strate'] == t['strate'] and
   pop[(t['langue'], t['fiche'], t['type_de_texte'], t['notation'])]['classe'] == t['classe'] for t in tir['tirage']))
ok('tires_distincts', len({(t['langue'], t['fiche'], t['type_de_texte'], t['notation']) for t in tir['tirage']}) == len(tir['tirage']))
ok('classe_strate_conformes_aux_regles', all((t['classe'] == 'commun') == (t['signature'][0] == '1' and t['signature'][7] == '1') for t in tir['tirage']))
# --- deuxième phase (écart de mise en œuvre du 20/12) : préfixe, sous-cellules, poids
def k_t(t):
    return (t['langue'], t['fiche'], t['type_de_texte'], t['notation'])


ph1 = [t for t in tir['tirage'] if t['phase'] == 1]
ph2 = [t for t in tir['tirage'] if t['phase'] == 2]
ok('phases_1_ou_2_seulement', len(ph1) + len(ph2) == len(tir['tirage']) == tir['nombre_tire'] and len(ph1) == tir['nombre_phase1'])
ok('tirage_commence_par_la_phase_1', all(t['phase'] == 1 for t in tir['tirage'][:len(ph1)]))
ok('complement_seulement_dans_les_cellules_commun', all(t['classe'] == 'commun' for t in ph2))
ok('complement_dans_le_plafond_d_escalade', len(ph2) == tir['complement']['nombre'] <= tir['complement']['plafond_escalade'])
sous = {nom: d for nom, d in tir['cellules'].items() if '|commun|' in nom}
ok('sous_cellules_commun_nombre_attendu', len(sous) > 0 and all(len(nom.split('|')) == 5 for nom in sous))
ok('sous_cellules_effectif_15_ou_toute_la_sous_cellule_ou_phase_1', all(d['echantillon'] == max(d['phase1'], min(15, d['population'])) and d['phase1'] + d['phase2'] == d['echantillon'] for d in sous.values()))
ok('sous_cellules_effectifs_conformes_aux_tires', all(sum(1 for t in tir['tirage'] if t['cellule'] == nom and t['phase'] == 1) == d['phase1'] and
   sum(1 for t in tir['tirage'] if t['cellule'] == nom and t['phase'] == 2) == d['phase2'] for nom, d in sous.items()))
ok('motif_conforme_aux_filtres_de_la_population', all(t['motif_filtres'] == ('pr%dlx%d' % (bool(pop[k_t(t)]['a_pref_rang']), bool(pop[k_t(t)]['a_lex'])) if t['langue'] == 'fr' else 'pr%d' % bool(pop[k_t(t)]['a_pref_rang']))
   and t['cellule'] == t['cellule_phase1'] + '|' + t['motif_filtres'] for t in tir['tirage'] if t['classe'] == 'commun'))
ok('sous_cellules_couvrent_exactement_les_cellules_commun_de_la_population', sum(d['population'] for d in sous.values()) == sum(1 for p in pop.values() if p['classe'] == 'commun'))
ok('cle_porte_la_phase_et_les_filtres', all(c['phase'] in (1, 2) and 'a_pref_rang' in c and 'a_pref_historique' in c and 'a_lex' in c and 'motif_filtres' in c for c in cle.values()))
json.dump(res, open(E / 'verification.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: v['ok'] if isinstance(v, dict) and 'ok' in v else v for k, v in res.items()}, ensure_ascii=False, indent=1))
if echecs:
    print('ECHECS :', echecs)
    sys.exit(1)
