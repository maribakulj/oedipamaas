"""Analyse de la sélectivité de c5 (K Iconclass, mode complet) : d'où viennent les codes conclus (Q1 à Q5 de la demande).
Mesure seule : aucune règle n'est choisie ; aucun rejeu n'est lancé ; tout vient de fichiers existants.

    python3 -I analyser.py CONCL.pkl PARENTS.tsv REQUETES.pkl SORTIE_DIR

CONCL.pkl : construire_conclusions.py. Écrit SORTIE_DIR/resultats_q1.json … resultats_q5.json ; tableaux.py écrit tableaux.md.

Vocabulaire. « Code conclu » = code de statut conditionnel (aucun code `etabli` : codage_preuves.jsonl, `etablis` vide partout). Une « preuve » est
une preuve émise par le moteur pour ce code (liste `ps` de codage_preuves.jsonl). Un « appui lexical » relie un mot du texte (w), par un sens témoin
(s0) et une chaîne d'inclusions hypothétiques (ch, de s0 au nœud sn du type de la requête), au type t de la requête.
  - appui « direct » : chaîne de longueur 1 (s0 est un nœud du type t : aucune inclusion hypothétique) ;
  - appui « mot = type » : direct et mot du texte (lemme) identique au type de la requête ;
  - appui « par inclusion » : chaîne de longueur ≥ 2 (n_incl = longueur − 1 inclusions hypothétiques)."""
import collections, json, pathlib, pickle, re, statistics, sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from outils_communs import *

concl_pkl, parents_tsv, req_pkl, sortie = sys.argv[1:5]
SORTIE = pathlib.Path(sortie)
S = pickle.load(open(concl_pkl, 'rb'))
TEXTES, REQ, INTERROMPUS = S['textes'], S['req'], S['interrompus']
P = lire_parents(parents_tsv)
RIDX = pickle.load(open(req_pkl, 'rb'))
WN_L = lire_wordnet()
K4 = '/home/user/donnees/k/verticale_04_complet_kech_6b374a5/k.pl'       # empreinte 36d14d34… (celle de la passe c4 : k_mode.version)

GENRES = ('positif', 'negatif', 'indetermine')
LANGUES = ('fr', 'en')

# --- le vocabulaire du K de c4 (K vertical, mode complet, usage tests) : (langue, catégorie, mot) ayant un fait sens/4
voc4 = set()
for l in open(K4, encoding='utf-8'):
    if l.startswith('fondement_k(sens('):
        m = re.match(r"fondement_k\(sens\((\w+),(\w),('(?:[^'\\]|\\.|'')*'|[^,]+),", l)
        w = m.group(3)
        w = w[1:-1].replace("\\'", "'") if w.startswith("'") else w
        voc4.add((m.group(1), m.group(2), w))
K4_STATS = {'faits_sens_K4': sum(1 for l in open(K4, encoding='utf-8') if l.startswith('fondement_k(sens(')),
            'faits_inclus_K4': sum(1 for l in open(K4, encoding='utf-8') if l.startswith('fondement_k(inclus('))}
K5 = '/home/user/donnees/k/iconclass_04_3dbbbbf/k.pl'
n5s = n5i = n5ih = 0
for l in open(K5, encoding='utf-8'):
    if l.startswith('fondement_k(sens('):
        n5s += 1
    elif l.startswith('fondement_k(inclus('):
        n5i += 1
        if 'connaissance_non_attestee' in l:
            n5ih += 1
K4_STATS.update({'faits_sens_K5': n5s, 'faits_inclus_K5': n5i, 'faits_inclus_K5_hypotheses_connaissance_non_attestee': n5ih})

cle_info = {}
for l in open(REJEU + 'alternatives.jsonl', encoding='utf-8'):
    d = json.loads(l)
    cle_info[d['id']] = d


def preuve_dans_vocabulaire_k4(p):
    for a in p['apps']:
        if a['s0'].startswith('mot('):
            continue
        ci = cle_info[a['c']]
        if (ci['lt'], ci['cat'], ci['w']) in voc4 or ci['w'] == ci['t']:
            continue
        return False
    return True


# --- les informations de chaque code ---------------------------------------------------------------------------------------------
def info(k):
    ps = k['preuves']
    best = min(ps, key=lambda p: (p['H'], sum(a['n_incl'] for a in p['apps'])))
    d = {'n': k['n'], 'rq': REQ[k['rq']]}
    d['H'] = min(p['H'] for p in ps)
    d['H_opt'] = min(p['H_opt'] for p in ps)
    d['nproofs'] = len(ps)
    d['nat_best'] = tuple(best['nat'])
    d['nat_union'] = frozenset(x for p in ps for x in p['nat'])
    d['aucun_appui'] = any(len(p['apps']) == 0 for p in ps)
    d['direct'] = any(all(a['n_incl'] == 0 for a in p['apps']) for p in ps)
    d['mot_type'] = any(all(a['n_incl'] == 0 and a['w'] == a['t'] for a in p['apps']) for p in ps)
    d['maxincl'] = min(max([a['n_incl'] for a in p['apps']], default=0) for p in ps)
    d['sans_conn'] = any(p['H_conn'] == 0 for p in ps)
    d['hors_voc4'] = not any(preuve_dans_vocabulaire_k4(p) for p in ps)
    d['nb_lex_best'] = len(best['apps'])
    d['x_best'] = best['x']
    d['kinds_appuis'] = tuple(sorted(collections.Counter(a['cat'] for a in best['apps']).items()))
    if d['aucun_appui']:
        d['classe'] = 'aucun_appui_lexical'
    elif d['mot_type']:
        d['classe'] = 'mot_du_texte_egal_type'
    elif d['direct']:
        d['classe'] = 'sens_direct_mot_different_du_type'
    else:
        d['classe'] = 'inclusion_hypothetique'
    return d


for t in TEXTES:
    anc = {}
    codes = {c['n'] for c in t['codes']}
    t['infos'] = [info(k) for k in t['codes']]
    # arbre : un code est une feuille s'il n'a aucun descendant parmi les codes conclus du même texte
    nonfeuille = set()
    for n in codes:
        for a in ancetres(P, n):
            if a in codes:
                nonfeuille.add(a)
    for d in t['infos']:
        d['feuille'] = d['n'] not in nonfeuille
        d['a_ancetre_conclu'] = any(a in codes for a in ancetres(P, d['n']))
    t['n_codes'] = len(t['codes'])


def groupe(langue, genre):
    return [t for t in TEXTES if t['langue'] == langue and t['genre'] == genre]


def tableau(infos_par_texte, cle, ordre=None, ntextes=None):
    """infos_par_texte : liste (par texte) de listes d'infos ; renvoie lignes {valeur: (codes, par texte, part %)}."""
    c = collections.Counter()
    for ds in infos_par_texte:
        for d in ds:
            c[cle(d)] += 1
    tot = sum(c.values())
    nt = ntextes or len(infos_par_texte)
    ks = ordre or sorted(c, key=lambda x: (-c[x], str(x)))
    return [{'valeur': str(k), 'codes': c[k], 'par_texte': round(c[k] / nt, 2), 'part_pct': round(100 * c[k] / tot, 1) if tot else None} for k in ks]


def bucket(v, bornes):
    for i, b in enumerate(bornes):
        if v <= b:
            return ('≤%d' % b) if i == 0 else ('%d–%d' % (bornes[i - 1] + 1, b) if b - bornes[i - 1] > 1 else str(b))
    return '≥%d' % (bornes[-1] + 1)


# =================================================================================================================================
# Q1 : décomposition des codes conclus (par langue ; textes positifs en tête, les deux autres genres dans le JSON)
# =================================================================================================================================
Q1 = {}
for langue in LANGUES:
    for genre in GENRES:
        tx = groupe(langue, genre)
        ds = [t['infos'] for t in tx]
        nt = len(tx)
        r = {'textes_mesures': nt, 'codes_total': sum(len(x) for x in ds), 'codes_par_texte': stats([len(x) for x in ds])}
        r['statut_requete'] = tableau(ds, lambda d: d['rq']['statut'], ntextes=nt)
        r['nombre_atomes_requete'] = tableau(ds, lambda d: d['rq']['n_atomes'] if d['rq']['n_atomes'] <= 6 else '≥7',
                                             ordre=[1, 2, 3, 4, 5, 6, '≥7'], ntextes=nt)
        r['requete_avec_disjonction'] = tableau(ds, lambda d: 'avec ou' if d['rq']['ou'] else 'sans ou', ntextes=nt)
        r['forme_requete'] = tableau(ds, lambda d: ('une seule condition type(X,T)' if d['rq']['seule_type'] else
                                                    'une seule condition autre : ' + d['rq']['seule'] if d['rq']['n_atomes'] == 1 else
                                                    'plusieurs conditions, sans événement' if d['rq']['sans_evenement'] else
                                                    'plusieurs conditions, avec événement'), ntextes=nt)
        r['sans_evenement'] = tableau(ds, lambda d: 'sans événement' if d['rq']['sans_evenement'] else 'avec événement', ntextes=nt)
        r['atomes_presents'] = tableau(ds, lambda d: '+'.join(sorted(d['rq']['kinds'])), ntextes=nt)[:12]
        r['profondeur_notation_arbre'] = tableau(ds, lambda d: d['rq']['profondeur_arbre'] if d['rq']['profondeur_arbre'] <= 7 else '≥8',
                                                 ordre=[0, 1, 2, 3, 4, 5, 6, 7, '≥8'], ntextes=nt)
        r['natures_meilleure_preuve'] = tableau(ds, lambda d: '+'.join(d['nat_best']), ntextes=nt)
        nat = collections.Counter()
        for x in ds:
            for d in x:
                for n_ in d['nat_union']:
                    nat[n_] += 1
        r['codes_avec_au_moins_une_preuve_de_nature'] = {k: {'codes': v, 'par_texte': round(v / nt, 2), 'part_pct': round(100 * v / sum(len(x) for x in ds), 1)}
                                                         for k, v in sorted(nat.items())}
        for nn in ('identite', 'connaissance_contestee', 'etabli'):
            r['codes_avec_au_moins_une_preuve_de_nature'].setdefault(nn, {'codes': 0, 'par_texte': 0.0, 'part_pct': 0.0})
        r['hypotheses_par_conclusion_H_min_des_preuves_emises'] = tableau(ds, lambda d: d['H'] if d['H'] <= 8 else ('9–12' if d['H'] <= 12 else '≥13'),
                                                                         ordre=[0, 1, 2, 3, 4, 5, 6, 7, 8, '9–12', '≥13'], ntextes=nt)
        allH = [d['H'] for x in ds for d in x]
        r['H_min_stats_sur_les_codes'] = stats(allH)
        r['H_opt_stats_sur_les_codes'] = stats([d['H_opt'] for x in ds for d in x])
        r['preuves_par_code'] = tableau(ds, lambda d: d['nproofs'] if d['nproofs'] <= 5 else '≥6', ordre=[1, 2, 3, 4, 5, '≥6'], ntextes=nt)
        r['conditions_appuyees_meilleure_preuve'] = tableau(ds, lambda d: d['nb_lex_best'] + d['x_best'] if d['nb_lex_best'] + d['x_best'] <= 5 else '≥6',
                                                            ordre=[0, 1, 2, 3, 4, 5, '≥6'], ntextes=nt)
        r['categories_des_appuis_meilleure_preuve'] = tableau(ds, lambda d: ' '.join('%s%d' % (c, n_) for c, n_ in d['kinds_appuis']), ntextes=nt)[:10]
        # croisement le plus parlant : forme × statut
        r['croisement_forme_x_statut'] = tableau(ds, lambda d: ('type seul' if d['rq']['seule_type'] else 'autre') + ' / ' + d['rq']['statut'], ntextes=nt)
        Q1['%s_%s' % (langue, genre)] = r
json.dump(Q1, open(SORTIE / 'resultats_q1.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# =================================================================================================================================
# Q2 : appuis par le mot du texte, par inclusion hypothétique ; concepts les plus fréquents
# =================================================================================================================================
Q2 = {}
# l'index : fréquence des types dans les requêtes (généralité d'un type)
freq_type = {l: collections.Counter() for l in LANGUES}
type_seul = {l: collections.Counter() for l in LANGUES}
branches_index = {l: collections.Counter() for l in LANGUES}
branches2_index = {l: collections.Counter() for l in LANGUES}
n_req_index = {l: 0 for l in LANGUES}
for (N, L), v in RIDX.items():
    if L not in LANGUES:
        continue
    r = v[0]
    if r[3] not in ('compilee', 'partielle'):
        continue
    at = atomes(r[1][2])
    n_req_index[L] += 1
    branches_index[L][N[0]] += 1
    branches2_index[L][N[:2]] += 1
    for t_ in {a[2] for a in at if a[0] == 'type'}:
        freq_type[L][t_] += 1
    if len(at) == 1 and at[0][0] == 'type':
        type_seul[L][at[0][2]] += 1

CLASSES = ['mot_du_texte_egal_type', 'sens_direct_mot_different_du_type', 'inclusion_hypothetique', 'aucun_appui_lexical']
for langue in LANGUES:
    for genre in GENRES:
        tx = groupe(langue, genre)
        ds = [t['infos'] for t in tx]
        nt = len(tx)
        r = {'textes_mesures': nt, 'codes_total': sum(len(x) for x in ds)}
        r['classe_du_code'] = tableau(ds, lambda d: d['classe'], ordre=CLASSES, ntextes=nt)
        r['inclusion_hypothetique_nb_pas_min_sur_les_preuves'] = tableau(
            [[d for d in x if d['classe'] == 'inclusion_hypothetique'] for x in ds], lambda d: d['maxincl'] if d['maxincl'] <= 4 else '≥5',
            ordre=[1, 2, 3, 4, '≥5'], ntextes=nt)
        # proportion d'appuis par inclusion (toutes preuves, tous appuis, pondérés une fois par code et par (mot, type, sens))
        r['codes_dont_une_preuve_est_sans_aucune_inclusion'] = sum(1 for x in ds for d in x if d['direct'])
        Q2['%s_%s' % (langue, genre)] = r

    # top 30 des concepts (positifs) : nombre de codes conclus dont une preuve emploie le concept
    tx = groupe(langue, 'positif')
    nt = len(tx)
    cT, cW, cS, cN, cInter, cWT = (collections.Counter() for _ in range(6))
    cStext = collections.Counter()
    for t in tx:
        for k in t['codes']:
            Ts, Ws, Ss, Ns, Is, WTs = set(), set(), set(), set(), set(), set()
            for p in k['preuves']:
                for a in p['apps']:
                    Ts.add(a['t']); Ws.add(a['w']); Ss.add(a['s0']); WTs.add((a['w'], a['t']))
                    if not a['s0'].startswith('mot('):
                        for nd in a['ch'][1:]:
                            Ns.add(nd)
                        for nd in a['ch'][1:-1]:
                            Is.add(nd)
            for x in Ts: cT[x] += 1
            for x in Ws: cW[x] += 1
            for x in Ss: cS[x] += 1
            for x in Ns: cN[x] += 1
            for x in Is: cInter[x] += 1
            for x in WTs: cWT[x] += 1
    tot = sum(len(t['codes']) for t in tx)

    def top(c, n=30, lab=None):
        return [{'concept': (lab(k) if lab else k if isinstance(k, str) else ' → '.join(k)), 'codes': v, 'par_texte': round(v / nt, 2),
                 'part_des_codes_pct': round(100 * v / tot, 1)} for k, v in c.most_common(n)]

    Q2['top30_%s' % langue] = {
        'type_de_la_requete_T': [dict(x, requetes_de_l_index_contenant_T=freq_type[langue][x['concept']]) for x in top(cT)],
        'mot_du_texte_W': top(cW),
        'couple_mot_type': top(cWT),
        'sens_temoin_s0': top(cS, lab=lambda k: '%s [%s]' % (etiquette(WN_L, k), k)),
        'noeuds_de_chaine_hors_sens_de_depart': top(cN, lab=lambda k: '%s [%s]' % (etiquette(WN_L, k), k)),
        'noeuds_intermediaires_de_chaine': top(cInter, lab=lambda k: '%s [%s]' % (etiquette(WN_L, k), k)),
    }
    # le fan-out : combien de couples (mot, type) et de mots par texte, concentration
    nW, nWT, nS, conc = [], [], [], {10: [], 20: [], 50: []}
    codes_par_mot = []
    for t in tx:
        W, WT, SS = set(), set(), set()
        cnt = collections.Counter()
        for k in t['codes']:
            wts = set()
            for p in k['preuves']:
                for a in p['apps']:
                    W.add(a['w']); WT.add((a['w'], a['t'])); SS.add((a['w'], a['s0'])); wts.add((a['w'], a['t']))
            for x in wts:
                cnt[x] += 1
        nW.append(len(W)); nWT.append(len(WT)); nS.append(len(SS))
        for n_ in conc:
            top_wt = {x for x, _ in cnt.most_common(n_)}
            c_ = 0
            for k in t['codes']:
                if any((a['w'], a['t']) in top_wt for p in k['preuves'] for a in p['apps']):
                    c_ += 1
            conc[n_].append(c_ / len(t['codes']) if t['codes'] else 0)
    Q2['fan_out_%s_positif' % langue] = {'mots_distincts_par_texte': stats(nW), 'couples_mot_type_distincts_par_texte': stats(nWT),
                                        'couples_mot_sens_distincts_par_texte': stats(nS),
                                        'part_des_codes_touchant_les_n_couples_mot_type_les_plus_productifs_moyenne': {str(n_): round(statistics.mean(v), 3) for n_, v in conc.items()}}
# la multiplication : mots → sens → nœuds atteints → types → codes, et la généralité des types de la requête dans l'index
for langue in LANGUES:
    tx = groupe(langue, 'positif')
    nt = len(tx)
    cols = collections.defaultdict(list)
    seuils = (500, 100, 20)
    part_T = {s_: [] for s_ in seuils}
    for t in tx:
        W, WS, WSN, SN, TT = set(), set(), set(), set(), set()
        for k in t['codes']:
            for p in k['preuves']:
                for a in p['apps']:
                    W.add(a['w']); WS.add((a['w'], a['s0'])); WSN.add((a['w'], a['s0'], a['sn'])); SN.add(a['sn']); TT.add(a['t'])
        cols['mots'].append(len(W)); cols['couples_mot_sens'].append(len(WS)); cols['triplets_mot_sens_noeud_cible'].append(len(WSN))
        cols['noeuds_cibles'].append(len(SN)); cols['types'].append(len(TT)); cols['codes'].append(len(t['codes']))
        cols['sens_par_mot'].append(len(WS) / len(W) if W else 0)
        cols['noeuds_cibles_par_couple_mot_sens'].append(len(WSN) / len(WS) if WS else 0)
        cols['codes_par_type'].append(len(t['codes']) / len(TT) if TT else 0)
        for s_ in seuils:
            n_ = sum(1 for k in t['codes'] if any(freq_type[langue][a['t']] >= s_ for p in k['preuves'] for a in p['apps']))
            part_T[s_].append(n_ / len(t['codes']))
    Q2['multiplication_%s_positif' % langue] = {k: stats([round(x, 2) for x in v]) for k, v in cols.items()} | {
        'part_des_codes_dont_une_preuve_emploie_un_type_present_dans_au_moins_N_requetes_de_l_index': {str(s_): round(statistics.mean(v), 3) for s_, v in part_T.items()}}
Q2['index'] = {l: {'requetes_compilee_ou_partielle': n_req_index[l], 'requetes_a_une_seule_condition_type': sum(type_seul[l].values()),
                   'top15_types_seuls': type_seul[l].most_common(15), 'top15_types_dans_les_requetes': freq_type[l].most_common(15)} for l in LANGUES}
json.dump(Q2, open(SORTIE / 'resultats_q2.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# =================================================================================================================================
# Q3 : branches, chaînes parent/enfant, feuilles
# =================================================================================================================================
Q3 = {'K_faits': K4_STATS}
for langue in LANGUES:
    for genre in GENRES:
        tx = groupe(langue, genre)
        ds = [t['infos'] for t in tx]
        nt = len(tx)
        r = {'textes_mesures': nt, 'codes_total': sum(len(x) for x in ds)}
        tot = r['codes_total']
        r['premier_chiffre'] = tableau(ds, lambda d: d['n'][0], ordre=sorted({d['n'][0] for x in ds for d in x}), ntextes=nt)
        for row in r['premier_chiffre']:
            row['part_index_pct'] = round(100 * branches_index[langue][row['valeur']] / n_req_index[langue], 1)
            row['enrichissement'] = round(row['part_pct'] / row['part_index_pct'], 2) if row['part_index_pct'] else None
        c2 = collections.Counter(d['n'][:2] for x in ds for d in x)
        r['deux_premiers_caracteres_top15'] = [{'valeur': k, 'codes': v, 'par_texte': round(v / nt, 2), 'part_pct': round(100 * v / tot, 1),
                                                'part_index_pct': round(100 * branches2_index[langue][k] / n_req_index[langue], 1),
                                                'enrichissement': round((100 * v / tot) / (100 * branches2_index[langue][k] / n_req_index[langue]), 2) if branches2_index[langue][k] else None}
                                               for k, v in c2.most_common(15)]
        # concentration : part des 10 / 20 deux-premiers-caractères les plus fréquents
        cs = sorted(c2.values(), reverse=True)
        r['concentration_deux_premiers_caracteres'] = {'branches_distinctes': len(c2), 'top5_pct': round(100 * sum(cs[:5]) / tot, 1),
                                                       'top10_pct': round(100 * sum(cs[:10]) / tot, 1), 'top20_pct': round(100 * sum(cs[:20]) / tot, 1)}
        # sous-ensembles liés à c4 : codes dont aucune preuve n'est dans le vocabulaire sens/4 de K4 (« hors vocabulaire K4 »), codes sans inclusion
        for nom, f in (('hors_vocabulaire_K4', lambda d: d['hors_voc4']), ('avec_inclusion_obligatoire', lambda d: not d['direct'])):
            sub = [[d for d in x if f(d)] for x in ds]
            ns = sum(len(x) for x in sub)
            c1 = collections.Counter(d['n'][0] for x in sub for d in x)
            r['sous_ensemble_' + nom] = {'codes': ns, 'par_texte': round(ns / nt, 2), 'part_pct': round(100 * ns / tot, 1),
                                         'premier_chiffre_part_pct': {k: round(100 * v / ns, 1) for k, v in sorted(c1.items())} if ns else {}}
        # chaînes parent / enfant dans un même texte
        nf = sum(1 for x in ds for d in x if d['feuille'])
        r['feuilles'] = {'codes_feuilles': nf, 'part_pct': round(100 * nf / tot, 1), 'feuilles_par_texte': stats([sum(1 for d in x if d['feuille']) for x in ds]),
                         'codes_non_feuilles': tot - nf}
        r['codes_avec_un_ancetre_conclu_dans_le_meme_texte'] = {'codes': sum(1 for x in ds for d in x if d['a_ancetre_conclu']),
                                                               'part_pct': round(100 * sum(1 for x in ds for d in x if d['a_ancetre_conclu']) / tot, 1)}
        # familles : racines (aucun ancêtre conclu) et taille
        racines = [sum(1 for d in x if not d['a_ancetre_conclu']) for x in ds]
        r['racines_par_texte'] = stats(racines)
        r['codes_par_racine_moyenne'] = round(tot / sum(racines), 2) if sum(racines) else None
        # plus longue chaîne conclue (nombre de codes d'une même lignée)
        longs = []
        for t in tx:
            codes = {c['n'] for c in t['codes']}
            best = 0
            for n in codes:
                best = max(best, 1 + sum(1 for a in ancetres(P, n) if a in codes))
            longs.append(best)
        r['plus_longue_lignee_conclue_par_texte'] = stats(longs)
        Q3['%s_%s' % (langue, genre)] = r
json.dump(Q3, open(SORTIE / 'resultats_q3.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# comparaison de comptes c4 / c5 (les listes de codes de c4 ne sont pas dans les fichiers) : par texte
c4 = json.load(open(SELECT + 'codage_c4_vertical_complet_pas1.json', encoding='utf-8'))
c4c = {}
for f in c4:
    for g in GENRES:
        if 'comptes' in f[g]:
            c4c[(f['langue'], f['k'], g)] = sum(f[g]['comptes'].get(s, 0) for s in ('etabli', 'conditionnel'))
cmp_ = {}
for langue in LANGUES:
    for genre in GENRES:
        a = [(t['n_codes'], c4c[(langue, t['fiche'], genre)]) for t in groupe(langue, genre) if (langue, t['fiche'], genre) in c4c]
        borne = []
        for t in groupe(langue, genre):
            if (langue, t['fiche'], genre) in c4c:
                borne.append(sum(1 for d in t['infos'] if not d['hors_voc4']))
        diffs = [x - y for x, y in a]
        cmp_['%s_%s' % (langue, genre)] = {
            'textes_appaires': len(a), 'c5_moyenne': round(statistics.mean(x for x, _ in a), 2), 'c4_moyenne': round(statistics.mean(y for _, y in a), 2),
            'c5_moins_c4_stats': stats(diffs), 'textes_ou_c5_inferieur_a_c4': sum(1 for x in diffs if x < 0),
            'rapport_c5_sur_c4_moyen': round(statistics.mean(x for x, _ in a) / statistics.mean(y for _, y in a), 1),
            'codes_c5_dans_le_vocabulaire_K4_moyenne': round(statistics.mean(borne), 2),
            'textes_ou_c4_depasse_cette_borne': sum(1 for b, (x, y) in zip(borne, a) if y > b), 'c4_c5_correlation': round(statistics.correlation([x for x, _ in a], [y for _, y in a]), 3)}
json.dump(cmp_, open(SORTIE / 'resultats_q3_comptes_c4_c5.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# =================================================================================================================================
# Q4 : textes négatifs et indéterminés
# =================================================================================================================================
Q4 = {}
for langue in LANGUES:
    r = {}
    par = {g: {t['fiche']: t for t in groupe(langue, g)} for g in GENRES}
    for g in GENRES:
        r['codes_par_texte_' + g] = stats([t['n_codes'] for t in par[g].values()])
        r['textes_' + g] = len(par[g])
    fiches = sorted(set(par['positif']) & set(par['negatif']) & set(par['indetermine']))
    r['fiches_avec_les_trois_textes_mesures'] = len(fiches)
    # rapports par fiche
    for g in ('negatif', 'indetermine'):
        rap = [par[g][f]['n_codes'] / par['positif'][f]['n_codes'] for f in fiches if par['positif'][f]['n_codes']]
        r['rapport_codes_%s_sur_positif_par_fiche' % g] = stats([round(x, 3) for x in rap]) | {'moyenne_des_rapports': round(statistics.mean(rap), 3)}
        r['correlation_nombre_de_codes_positif_%s' % g] = round(statistics.correlation([par['positif'][f]['n_codes'] for f in fiches], [par[g][f]['n_codes'] for f in fiches]), 3)
        r['fiches_ou_%s_a_plus_de_codes_que_positif' % g] = sum(1 for f in fiches if par[g][f]['n_codes'] > par['positif'][f]['n_codes'])
        # recouvrement des codes
        jac, incl = [], []
        for f in fiches:
            a, b = {c['n'] for c in par['positif'][f]['codes']}, {c['n'] for c in par[g][f]['codes']}
            if a | b:
                jac.append(len(a & b) / len(a | b))
            if a:
                incl.append(len(a & b) / len(a))
        r['jaccard_positif_%s_meme_fiche' % g] = stats([round(x, 3) for x in jac]) | {'moyenne': round(statistics.mean(jac), 3)}
        r['part_des_codes_du_positif_aussi_conclus_dans_%s' % g] = {'moyenne': round(statistics.mean(incl), 3), 'mediane': round(statistics.median(incl), 3)}
    # témoin : le même recouvrement entre le positif d'une fiche et le négatif d'une AUTRE fiche (toutes les paires, j != i)
    ens = {g: {f: {c['n'] for c in par[g][f]['codes']} for f in fiches} for g in ('positif', 'negatif')}
    cj = [len(ens['positif'][i] & ens['negatif'][j]) / len(ens['positif'][i] | ens['negatif'][j])
          for i in fiches for j in fiches if i != j and (ens['positif'][i] | ens['negatif'][j])]
    r['temoin_jaccard_positif_fiche_i_negatif_fiche_j_different'] = {'paires': len(cj), 'moyenne': round(statistics.mean(cj), 3), 'mediane': round(statistics.median(cj), 3)}
    # la notation visée
    tab = collections.Counter()
    for f in fiches:
        vis = par['positif'][f]['visee']
        cp = vis in {c['n'] for c in par['positif'][f]['codes']}
        cn = vis in {c['n'] for c in par['negatif'][f]['codes']}
        ci = vis in {c['n'] for c in par['indetermine'][f]['codes']}
        tab[(cp, cn, ci)] += 1
    r['visee_conclue_(positif,negatif,indetermine)_nombre_de_fiches'] = {str(k): v for k, v in sorted(tab.items())}
    r['visee_conclue_par_genre'] = {g: sum(1 for t in par[g].values() if t['visee'] in {c['n'] for c in t['codes']}) for g in GENRES}
    # le code est-il propre au texte ? nombre de textes de la langue qui concluent chaque code
    tous = [t for g in GENRES for t in par[g].values()]
    df = collections.Counter()
    for t in tous:
        for n in {c['n'] for c in t['codes']}:
            df[n] += 1
    nt_ = len(tous)
    pos_codes = [c['n'] for t in par['positif'].values() for c in t['codes']]
    r['codes_distincts_conclus_dans_la_langue'] = len(df)
    r['textes_de_la_langue'] = nt_
    r['part_des_codes_des_positifs_conclus_dans_au_moins_10_pct_des_textes'] = round(sum(1 for n in pos_codes if df[n] >= 0.1 * nt_) / len(pos_codes), 3)
    r['part_des_codes_des_positifs_conclus_dans_au_moins_5_textes'] = round(sum(1 for n in pos_codes if df[n] >= 5) / len(pos_codes), 3)
    r['part_des_codes_des_positifs_conclus_dans_un_seul_texte'] = round(sum(1 for n in pos_codes if df[n] == 1) / len(pos_codes), 3)
    # même diagnostic restreint au vocabulaire hors K4 : les codes en commun entre fiches différentes
    Q4[langue] = r
json.dump(Q4, open(SORTIE / 'resultats_q4.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# =================================================================================================================================
# Q5 : simulations de présentation / classement (aucune n'est choisie)
# =================================================================================================================================
REGLES = [
    ('base', 'aucun filtre', lambda d: True),
    ('a', 'feuilles seulement (aucun descendant conclu dans le texte)', lambda d: d['feuille']),
    ('b1', 'toutes les conditions appuyées par le mot du texte, sans inclusion hypothétique (une preuve sans aucun pas d\'inclusion)', lambda d: d['direct']),
    ('b2', 'idem, et le mot du texte est le type de la requête (lemme identique)', lambda d: d['mot_type']),
    ('c1', 'au plus 1 hypothèse (H min des preuves émises)', lambda d: d['H'] <= 1),
    ('c2', 'au plus 2 hypothèses', lambda d: d['H'] <= 2),
    ('c3', 'au plus 3 hypothèses', lambda d: d['H'] <= 3),
    ('c5', 'au plus 5 hypothèses', lambda d: d['H'] <= 5),
    ('c1o', 'au plus 1 hypothèse (variante optimiste : meilleur sens possible par appui)', lambda d: d['H_opt'] <= 1),
    ('c2o', 'au plus 2 hypothèses (variante optimiste)', lambda d: d['H_opt'] <= 2),
    ('c3o', 'au plus 3 hypothèses (variante optimiste)', lambda d: d['H_opt'] <= 3),
    ('c5o', 'au plus 5 hypothèses (variante optimiste)', lambda d: d['H_opt'] <= 5),
    ('d', 'conclusions inconditionnelles seules (statut établi)', lambda d: False),
    ('e', 'hors demande : une preuve sans fait de connaissance non attesté (seulement lecture de sens / inventaire)', lambda d: d['sans_conn']),
    ('f1', 'hors demande : (a) et (b1)', lambda d: d['feuille'] and d['direct']),
    ('f2', 'hors demande : (a) et au plus 3 hypothèses', lambda d: d['feuille'] and d['H'] <= 3),
]
Q5 = {'regles': {k: v for k, v, _ in REGLES}, 'resultats': {}}
for langue in LANGUES:
    for genre in GENRES:
        tx = groupe(langue, genre)
        for code, nom, f in REGLES:
            cpt = [sum(1 for d in t['infos'] if f(d)) for t in tx]
            visee = sum(1 for t in tx if any(d['n'] == t['visee'] and f(d) for d in t['infos']))
            visee_base = sum(1 for t in tx if any(d['n'] == t['visee'] for d in t['infos']))
            Q5['resultats']['%s_%s_%s' % (langue, genre, code)] = {
                'codes_par_texte': stats(cpt), 'codes_total': sum(cpt), 'textes_sans_aucun_code': sum(1 for x in cpt if x == 0), 'textes': len(tx),
                'visee_conclue': visee, 'visee_conclue_sans_filtre': visee_base}
# recoupement de la notation visée conclue (textes positifs) : c4 (mesure stockée) contre c5 sans filtre, (b1) et (b2)
c4_visee = {(f['langue'], f['k']) for f in c4 if f['positif']['statut'] in ('etabli', 'conditionnel')}
Q5['recoupement_visee_positifs_avec_c4'] = {}
for langue in LANGUES:
    ens = {'c4': {f for (l_, f) in c4_visee if l_ == langue}}
    for nom, f in (('c5', lambda d: True), ('b1', lambda d: d['direct']), ('b2', lambda d: d['mot_type']), ('a', lambda d: d['feuille'])):
        ens[nom] = {t['fiche'] for t in groupe(langue, 'positif') if any(d['n'] == t['visee'] and f(d) for d in t['infos'])}
    Q5['recoupement_visee_positifs_avec_c4'][langue] = {nom: {'fiches': len(v), 'dont_conclues_par_c4': len(v & ens['c4'])} for nom, v in ens.items()}
json.dump(Q5, open(SORTIE / 'resultats_q5.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

json.dump({'interrompus_exclus_des_statistiques': INTERROMPUS, 'textes_mesures': {'%s_%s' % (l, g): len(groupe(l, g)) for l in LANGUES for g in GENRES}},
          open(SORTIE / 'resultats_textes.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('ok')
