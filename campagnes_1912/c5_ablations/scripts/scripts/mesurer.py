"""Mesures de la campagne c5 du 19/12 (CAMPAGNE_C5_1912.md, § 5), à partir des références adjugées.

    python3 -I mesurer.py --echantillon DIR --reference reference.json --sortie mesures.json
                          [--annotations DIR] [--baseline DIR_1412] [--tirages 10000] [--graine 20261219]

Entrées
- DIR (echantillon/) : cle.json (couples sur feuille : cellule, poids d'inclusion, signature, filtres de E7), reemplois.json (couples réemployés du 14/12, avec
  leur référence adjugée), volumes.json (effectifs de couples par groupe de signature ; textes codés par état), manifeste.json (contrôle du nombre de couples).
- reference.json : id -> {"reponse": juste|fausse|indecidable, "specificite": adequate|trop_generale|null} (ou id -> "juste"|"fausse"|"indecidable").
  Un id de cle.json sans référence arrête le script (pas de repli).
- --annotations DIR : {fr,en}_{A,B}.json (annotations avant adjudication), pour le kappa de Cohen. Absent : le kappa est déclaré non calculé.
- --baseline DIR_1412 : precision_codage_libre du 14/12 (adjudication/mesures.json, echantillon/population_effectifs.json) pour la comparaison à la baseline.

Deux phases de tirage (règle de l'orchestrateur du 20/12, écart de mise en œuvre au § 4.3, consigné dans echantillon/manifeste.json) : dans les cellules « commun »,
la cellule de pondération est la sous-cellule langue|commun|S|signature|motif de filtres, poids N_sous-cellule / n_sous-cellule (tirage uniforme conditionnel) ; le
script lit seulement cellule, N_cellule, n_cellule et poids de cle.json : l'estimateur de Horvitz-Thompson et le bootstrap sont inchangés. Les filtres de la
section 3 sont tous calculés : A-c, A-cert, A-renf, A-pref (sous historique, sous rang, « retenu sous rang seulement » = rang et non historique), A-lex (fr seulement), par
langue, par S (S1/S2 du premier état ; mêmes textes codés de E7 au dénominateur, pour « par texte ») et pour E7 entier. Un null de filtre compte comme non retenu ; le
nombre de null (volumes.json) est reporté dans la sortie.

Règles du § 5 citées dans le code (balises « § 5 »). Estimation de la précision : Horvitz-Thompson par cellule (poids N_cellule / n_cellule), précision =
juste / (juste + fausse) estimés ; les indecidable sont comptés à part. Intervalles : bootstrap stratifié par texte (voir bootstrap())."""
import json, sys, math, random, argparse, pathlib, collections

NOMS = ['E%d' % i for i in range(8)]
TYPES = ('positif', 'negatif', 'indetermine')
GRAINE = 20261219
# § 2 : cause principale déclarée de chaque transition (classée avant mesure)
CAUSES = {'E1': 'connaissances (noms propres, individus)', 'E2': 'compilation', 'E3': 'connaissances (défauts de ressource)', 'E4': 'abstention (renforcement)',
          'E5': 'compilation (nécessaire) ; F-27 : complétude', 'E6': 'compilation (récupération)', 'E7': 'connaissances (construction de K)'}
# § 3 : filtres de lecture de E7 (jamais un retrait de K ni du moteur). Un prédicat lit la clé de groupe (voir cle_groupe) :
# indices 4 a_c, 5 a_cert, 6 a_renf, 7 strate (S1/S2 du premier état), 8 a_pref_historique, 9 a_pref_rang, 10 a_lex.
# A-pref (§ 3 : première preuve, sous rang_traduction_cumule, n'emploie que des sens de rang 1 ; contre le même filtre sous historique) : filtres
# etats/E7_pref/filtre_a_pref.jsonl ; « retenu sous rang seulement » = retenu sous rang et non sous historique. A-lex (§ 3 : au moins une preuve dont chaque appui
# lexical français a deux signaux indépendants ; fr seulement) : etats/E7_lex/filtre_a_lex.jsonl. Un null de filtre compte comme non retenu (règle de
# l'orchestrateur du 20/12) ; le nombre de null est rapporté (volumes.json, champ nulls).
FILTRES = {'A-c': (lambda g: g[4], 'abstention (présentation)', ('fr', 'en')),
           'A-cert': (lambda g: g[5], 'abstention (certification)', ('fr', 'en')),
           'A-renf': (lambda g: g[6], 'abstention (renforcement)', ('fr', 'en')),
           'A-pref-historique': (lambda g: g[8], 'sélection des preuves (politique historique)', ('fr', 'en')),
           'A-pref-rang': (lambda g: g[9], 'sélection des preuves (politique rang_traduction_cumule)', ('fr', 'en')),
           'A-pref-rang-seulement': (lambda g: g[9] and not g[8], 'sélection des preuves (retenu sous rang seulement)', ('fr', 'en')),
           'A-lex': (lambda g: g[10], 'connaissances qualifiées, lues comme abstention ; exploratoire tant que la PR #50 n\'est pas fusionnée', ('fr',))}
STRATES_S = ('S1', 'S2')


# ------------------------------------------------------------------ lecture
def lire_reponse(v):
    if isinstance(v, str):
        v = {'reponse': v}
    if v['reponse'] not in ('juste', 'fausse', 'indecidable'):
        raise SystemExit('réponse inconnue : %r' % (v,))
    return v['reponse'], v.get('specificite')


def charger(ech, ref_path):
    cle = json.load(open(ech / 'cle.json', encoding='utf-8'))
    reemplois = json.load(open(ech / 'reemplois.json', encoding='utf-8'))
    ref = json.load(open(ref_path, encoding='utf-8'))
    manquants = sorted(i for i in cle if i not in ref)
    if manquants:
        raise SystemExit('références manquantes pour %d éléments des feuilles : %s...' % (len(manquants), manquants[:5]))
    inconnus = sorted(i for i in ref if i not in cle)
    if inconnus:
        raise SystemExit('références pour des identifiants absents de la clé : %s...' % inconnus[:5])
    elements = []
    for i, c in sorted(cle.items()):
        rep, spec = lire_reponse(ref[i])
        elements.append(dict(c, id=i, reponse=rep, specificite=spec, reemploi=False))
    for r in reemplois:
        elements.append(dict(r, id='reemploi_1412:' + r['id_1412'], reemploi=True))
    for e in elements:
        if e['reponse'] not in ('juste', 'fausse', 'indecidable'):
            raise SystemExit('réponse invalide %r' % (e,))
    man_p = ech / 'manifeste.json'
    if man_p.exists():
        man = json.load(open(man_p, encoding='utf-8'))
        if man['nombre_tire'] != len(elements):
            raise SystemExit('nombre de couples (%d) différent du manifeste (%d)' % (len(elements), man['nombre_tire']))
    return elements


def cle_groupe(e):
    # un null de filtre (None) compte comme non retenu (règle du 20/12)
    return (e['langue'], e['type_de_texte'], bool(e['comparable']), e['signature'], bool(e['a_c']), bool(e['a_cert']), bool(e['a_renf']),
            e['strate'], bool(e['a_pref_historique']), bool(e['a_pref_rang']), bool(e['a_lex']))


# ------------------------------------------------------------------ domaines
def construire_domaines(volumes):
    """Registre des domaines mesurés (§ 5) : chaque état E0..E7 (par type de texte pour fr), les filtres de E7 (§ 3), et pour chaque transition Ei-1 -> Ei
    l'ensemble des couples ajoutés et celui des couples retirés. Un domaine = (langue, périmètre, prédicat sur la clé de groupe)."""
    doms = []
    for langue in ('fr', 'en'):
        perims = ('complet', 'comparable') if langue == 'fr' else ('complet',)   # § 1 : en = indéterminé seulement, tout est comparable
        types = ('tous',) + TYPES if langue == 'fr' else ('tous',)
        for per in perims:
            def base(g, per=per):
                return per == 'complet' or g[2]
            for i, nom in enumerate(NOMS):
                for t in types:
                    doms.append({'nom': '%s|%s|%s|%s' % (langue, per, nom, t), 'langue': langue, 'perimetre': per, 'sorte': 'etat', 'etat': nom, 'type': t,
                                 'pred': (lambda g, i=i, t=t, base=base: g[3][i] == '1' and (t == 'tous' or g[1] == t) and base(g)), 'etat_textes': nom})
            # E7 entier par S (S1/S2 du premier état ; dénominateur des textes : tous les textes codés de E7)
            for S in STRATES_S:
                doms.append({'nom': '%s|%s|E7|tous|S:%s' % (langue, per, S), 'langue': langue, 'perimetre': per, 'sorte': 'etat_par_S', 'etat': 'E7', 'type': 'tous', 'S': S,
                             'pred': (lambda g, S=S, base=base: g[3][7] == '1' and g[7] == S and base(g)), 'etat_textes': 'E7'})
            for f, (pf, cause, langues) in FILTRES.items():
                if langue not in langues:
                    continue
                doms.append({'nom': '%s|%s|E7|%s' % (langue, per, f), 'langue': langue, 'perimetre': per, 'sorte': 'filtre', 'filtre': f, 'type': 'tous', 'cause': cause,
                             'pred': (lambda g, pf=pf, base=base: g[3][7] == '1' and pf(g) and base(g)), 'etat_textes': 'E7'})
                for S in STRATES_S:
                    doms.append({'nom': '%s|%s|E7|%s|S:%s' % (langue, per, f, S), 'langue': langue, 'perimetre': per, 'sorte': 'filtre_par_S', 'filtre': f, 'type': 'tous', 'S': S,
                                 'cause': cause, 'pred': (lambda g, pf=pf, S=S, base=base: g[3][7] == '1' and g[7] == S and pf(g) and base(g)), 'etat_textes': 'E7'})
            for i in range(1, 8):
                a, b = NOMS[i - 1], NOMS[i]
                doms.append({'nom': '%s|%s|%s->%s|ajoutes' % (langue, per, a, b), 'langue': langue, 'perimetre': per, 'sorte': 'ajoutes', 'etat': b, 'type': 'tous',
                             'pred': (lambda g, i=i, base=base: g[3][i] == '1' and g[3][i - 1] == '0' and base(g)), 'etat_textes': b})
                doms.append({'nom': '%s|%s|%s->%s|retires' % (langue, per, a, b), 'langue': langue, 'perimetre': per, 'sorte': 'retires', 'etat': a, 'type': 'tous',
                             'pred': (lambda g, i=i, base=base: g[3][i - 1] == '1' and g[3][i] == '0' and base(g)), 'etat_textes': a})
    return doms


def construire_contrastes(doms):
    noms = {d['nom'] for d in doms}
    out = []
    for langue in ('fr', 'en'):
        for per in (('complet', 'comparable') if langue == 'fr' else ('complet',)):
            p = '%s|%s|' % (langue, per)
            for i in range(1, 8):
                out.append({'nom': '%s%s->%s|delta' % (p, NOMS[i - 1], NOMS[i]), 'a': '%s%s|tous' % (p, NOMS[i]), 'b': '%s%s|tous' % (p, NOMS[i - 1])})
            out.append({'nom': '%sE0->E7|delta' % p, 'a': '%sE7|tous' % p, 'b': '%sE0|tous' % p})
            for f, (_, _, langues) in FILTRES.items():
                if langue not in langues:
                    continue
                out.append({'nom': '%sE7|%s|moins_E7' % (p, f), 'a': '%sE7|%s' % (p, f), 'b': '%sE7|tous' % p})
                for S in STRATES_S:
                    out.append({'nom': '%sE7|%s|S:%s|moins_E7' % (p, f, S), 'a': '%sE7|%s|S:%s' % (p, f, S), 'b': '%sE7|tous|S:%s' % (p, S)})
            # § 3 : A-pref sous rang contre le même filtre sous historique
            out.append({'nom': '%sE7|A-pref-rang|moins_A-pref-historique' % p, 'a': '%sE7|A-pref-rang' % p, 'b': '%sE7|A-pref-historique' % p})
            for S in STRATES_S:
                out.append({'nom': '%sE7|A-pref-rang|S:%s|moins_A-pref-historique' % (p, S), 'a': '%sE7|A-pref-rang|S:%s' % (p, S), 'b': '%sE7|A-pref-historique|S:%s' % (p, S)})
    for c in out:
        assert c['a'] in noms and c['b'] in noms, c
    return out


def textes_du_domaine(volumes, d):
    tc = volumes['textes_codes'][d['etat_textes']][d['langue']]
    cle_p = d['perimetre']
    types = TYPES if d['type'] == 'tous' else (d['type'],)
    return sum(tc[t][cle_p] for t in types if t in tc)


# ------------------------------------------------------------------ estimation
def precision(j, f):
    return j / (j + f) if j + f > 0 else None


def percentile(vals, q):
    """interpolation linéaire entre statistiques d'ordre"""
    v = sorted(vals)
    if not v:
        return None
    pos = q * (len(v) - 1)
    lo = int(math.floor(pos))
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def intervalle(vals):
    vals = [x for x in vals if x is not None]
    if not vals:
        return {'ic95': None, 'tirages_valides': 0}
    return {'ic95': [round(percentile(vals, 0.025), 6), round(percentile(vals, 0.975), 6)], 'tirages_valides': len(vals)}


def mesurer(elements, volumes, tirages, graine):
    doms = construire_domaines(volumes)
    contrastes = construire_contrastes(doms)
    # groupes de la population (volume exact) et de l'échantillon
    vol_groupe = collections.defaultdict(int)
    for g in volumes['groupes']:
        k = (g['langue'], g['type_de_texte'], g['comparable'], g['signature'], g['a_c'], g['a_cert'], g['a_renf'], g['strate'], g['a_pref_historique'], g['a_pref_rang'], g['a_lex'])
        vol_groupe[k] += g['n']
    for e in elements:
        k = cle_groupe(e)
        if k not in vol_groupe:
            raise SystemExit("couple de l'échantillon absent de la population (volumes.json) : %s" % (e['id'],))
    ordre = sorted(vol_groupe)
    gi = {k: n for n, k in enumerate(ordre)}
    # indices de groupes de chaque domaine
    for d in doms:
        d['idx'] = [gi[k] for k in ordre if k[0] == d['langue'] and d['pred'](k)]
        d['volume'] = sum(vol_groupe[ordre[n]] for n in d['idx'])
        d['n_textes'] = textes_du_domaine(volumes, d)
    # amas : (langue, type de texte, fiche) ; cellules d'échantillonnage
    cellules = collections.defaultdict(lambda: collections.defaultdict(list))
    for e in elements:
        cellules[(e['langue'], e['cellule'])][(e['langue'], e['type_de_texte'], e['fiche'])].append((gi[cle_groupe(e)], e['poids'], e['reponse']))
    G = len(ordre)

    def cumul(dest_J, dest_F, dest_I, items, mult=1):
        for g, w, rep in items:
            if rep == 'juste':
                dest_J[g] += w * mult
            elif rep == 'fausse':
                dest_F[g] += w * mult
            else:
                dest_I[g] += w * mult

    # --- estimation sur l'échantillon observé (Horvitz-Thompson)
    J0, F0, I0 = [0.0] * G, [0.0] * G, [0.0] * G
    nj, nf, ni = [0] * G, [0] * G, [0] * G
    amas_par_groupe = [set() for _ in range(G)]
    for (langue, _), amas in cellules.items():
        for cl, items in amas.items():
            cumul(J0, F0, I0, items)
            for g, w, rep in items:
                {'juste': nj, 'fausse': nf, 'indecidable': ni}[rep][g] += 1
                amas_par_groupe[g].add(cl)
    point = {}
    for n, d in enumerate(doms):
        j = sum(J0[g] for g in d['idx'])
        f = sum(F0[g] for g in d['idx'])
        i_est = sum(I0[g] for g in d['idx'])
        p = precision(j, f)
        v, nt = d['volume'], d['n_textes']
        n_ech = [sum(x[g] for g in d['idx']) for x in (nj, nf, ni)]
        point[d['nom']] = {'precision': p, 'justes_estimes': j, 'fausses_estimees': f, 'indecidables_estimes': i_est,
                           'part_indecidable_estimee': i_est / (j + f + i_est) if (j + f + i_est) > 0 else None,
                           'volume_couples': v, 'textes_codes': nt, 'volume_par_texte': v / nt if nt else None,
                           'justes_par_texte': p * v / nt if (p is not None and nt) else None,
                           'echantillon': {'juste': n_ech[0], 'fausse': n_ech[1], 'indecidable': n_ech[2]},
                           'textes_dans_echantillon': len(set().union(*[amas_par_groupe[g] for g in d['idx']])) if d['idx'] else 0}

    # --- bootstrap stratifié par texte (§ 5) : dans chaque cellule d'échantillonnage (strate de tirage), on retire avec remise autant de textes
    # (amas = tous les couples tirés du texte dans la cellule) que la cellule en compte ; poids d'inclusion inchangés (N_cellule / n_cellule d'origine).
    rng = random.Random(graine)
    cellules_ord = [(k, [v for _, v in sorted(amas.items())]) for k, amas in sorted(cellules.items())]
    dist_P = {d['nom']: [] for d in doms}
    dist_J = {d['nom']: [] for d in doms}
    for _ in range(tirages):
        J, F = [0.0] * G, [0.0] * G
        for _, amas in cellules_ord:
            m = len(amas)
            for _ in range(m):
                for g, w, rep in amas[rng.randrange(m)]:
                    if rep == 'juste':
                        J[g] += w
                    elif rep == 'fausse':
                        F[g] += w
        for d in doms:
            j = sum(J[g] for g in d['idx'])
            f = sum(F[g] for g in d['idx'])
            p = j / (j + f) if j + f > 0 else None
            dist_P[d['nom']].append(p)
            dist_J[d['nom']].append(p * d['volume'] / d['n_textes'] if (p is not None and d['n_textes']) else None)
    res_dom = {}
    for d in doms:
        m = dict(point[d['nom']])
        m['precision_bootstrap'] = intervalle(dist_P[d['nom']])
        m['justes_par_texte_bootstrap'] = intervalle(dist_J[d['nom']])
        if d['volume'] == 0:
            m['vide'] = True
            m['note'] = "ensemble vide dans la population (aucun couple) : précision non définie"
        elif m['precision'] is None:
            m['note'] = "aucun couple juste ou fausse dans l'échantillon pour ce domaine : précision non estimable"
        res_dom[d['nom']] = m
    res_con = {}
    for c in contrastes:
        a, b = c['a'], c['b']
        dP = [None if (x is None or y is None) else x - y for x, y in zip(dist_P[a], dist_P[b])]
        dJ = [None if (x is None or y is None) else x - y for x, y in zip(dist_J[a], dist_J[b])]
        pa, pb = point[a]['precision'], point[b]['precision']
        ja, jb = point[a]['justes_par_texte'], point[b]['justes_par_texte']
        res_con[c['nom']] = {'a': a, 'b': b,
                             'delta_precision': None if pa is None or pb is None else pa - pb, 'delta_precision_bootstrap': intervalle(dP),
                             'delta_justes_par_texte': None if ja is None or jb is None else ja - jb, 'delta_justes_par_texte_bootstrap': intervalle(dJ)}
    return doms, res_dom, res_con


def assembler(doms, res_dom, res_con):
    """organisation de la sortie : par langue et périmètre, états, filtres, transitions avec la cause déclarée (§ 2, § 3) et l'indicateur de requalification (§ 5)"""
    out = {}
    for langue in ('fr', 'en'):
        out[langue] = {}
        for per in (('complet', 'comparable') if langue == 'fr' else ('complet',)):
            p = '%s|%s|' % (langue, per)
            bloc = {'etats': {}, 'filtres_de_E7': {}, 'transitions': {}}
            for nom in NOMS:
                bloc['etats'][nom] = {t: res_dom['%s%s|%s' % (p, nom, t)] for t in (('tous',) + TYPES if langue == 'fr' else ('tous',))}
            bloc['E7_par_S'] = {S: res_dom['%sE7|tous|S:%s' % (p, S)] for S in STRATES_S}
            for f, (_, cause, langues) in FILTRES.items():
                if langue not in langues:
                    continue

                def noter(m, ref):
                    m['cause_declaree'] = cause
                    if m['volume_couples'] == ref['volume_couples']:
                        m['note_filtre'] = "le filtre ne retire aucun couple de E7 : ensemble identique à E7"
                    if m['volume_couples'] == 0:
                        m['note_filtre'] = "le filtre est vide : aucun couple de E7 n'y appartient"
                    return m
                m = noter(dict(res_dom['%sE7|%s' % (p, f)]), res_dom['%sE7|tous' % p])
                bloc['filtres_de_E7'][f] = m
                m['contraste_a_E7'] = res_con['%sE7|%s|moins_E7' % (p, f)]
                m['par_S'] = {}
                for S in STRATES_S:
                    mS = noter(dict(res_dom['%sE7|%s|S:%s' % (p, f, S)]), res_dom['%sE7|tous|S:%s' % (p, S)])
                    mS['contraste_a_E7'] = res_con['%sE7|%s|S:%s|moins_E7' % (p, f, S)]
                    m['par_S'][S] = mS
            # § 3 : A-pref, la politique rang_traduction_cumule contre le même filtre sous historique
            bloc['A-pref_rang_contre_historique'] = {'tous': res_con['%sE7|A-pref-rang|moins_A-pref-historique' % p],
                                                      'par_S': {S: res_con['%sE7|A-pref-rang|S:%s|moins_A-pref-historique' % (p, S)] for S in STRATES_S}}
            for i in range(1, 8):
                a, b = NOMS[i - 1], NOMS[i]
                aj, re_ = res_dom['%s%s->%s|ajoutes' % (p, a, b)], res_dom['%s%s->%s|retires' % (p, a, b)]
                t = {'cause_declaree': CAUSES[b], 'ajoutes': aj, 'retires': re_, 'contraste': res_con['%s%s->%s|delta' % (p, a, b)]}
                # § 5 : « si elle retire surtout des couples faux sans en ajouter, elle est requalifiée abstention » : indicateur mécanique
                # (aucun ajout et précision estimée de l'ensemble retiré < 0,5) ; la requalification reste à confirmer par l'orchestrateur.
                if aj['volume_couples'] == 0 and re_['volume_couples'] > 0 and re_['precision'] is not None and re_['precision'] < 0.5:
                    t['requalification_abstention_indicateur'] = True
                else:
                    t['requalification_abstention_indicateur'] = False
                if aj['volume_couples'] == 0 and re_['volume_couples'] == 0:
                    t['note'] = "aucun couple ajouté ni retiré (ensembles identiques)"
                bloc['transitions']['%s->%s' % (a, b)] = t
            bloc['E0_vers_E7'] = res_con['%sE0->E7|delta' % p]
            out[langue][per] = bloc
    return out


# ------------------------------------------------------------------ baseline
def comparaison_baseline(D14, res_dom):
    """§ 5 : trois lectures sur le périmètre comparable (§ 1) : 14/12 publié ; E0 rejoué ; E7. fr hors textes exclus au 14/12 ; en indéterminé seulement."""
    mes = json.load(open(D14 / 'adjudication' / 'mesures.json', encoding='utf-8'))
    pe = json.load(open(D14 / 'echantillon' / 'population_effectifs.json', encoding='utf-8'))
    pub = {}
    f = mes['estimation_ponderee_fr']
    nt = sum(v for k, v in pe['textes_retenus_par_langue_texte'].items() if k.startswith('fr|'))
    v = pe['effectifs_par_langue']['fr']
    pub['fr'] = {'precision': f['precision'], 'ic95': f['ic95_normal'], 'methode_ic': "approximation normale stratifiée (mesurer_precision.py du 14/12)", 'volume_couples': v,
                 'textes_codes': nt, 'volume_par_texte': v / nt, 'justes_par_texte': f['precision'] * v / nt, 'source': "estimation_ponderee_fr de adjudication/mesures.json"}
    # en|indetermine : cellule de la baseline, jamais l'estimation anglaise pondérée (§ 1) ; strates S1/S2 de la baseline
    N = {s: pe['effectifs']['en|%s|indetermine' % s] for s in ('S1', 'S2')}
    g = {s: mes['groupes']['en|%s|indetermine' % s] for s in ('S1', 'S2')}
    Nt = sum(N.values())
    p = sum(N[s] / Nt * g[s]['precision'] for s in N)
    var = 0.0
    for s in N:
        n = g[s]['juste'] + g[s]['fausse']
        ps = g[s]['precision']
        var += (N[s] / Nt) ** 2 * ps * (1 - ps) / n * (1 - n / N[s])
    nt_en = pe['textes_retenus_par_langue_texte']['en|indetermine']
    pub['en'] = {'precision': p, 'ic95': [p - 1.96 * math.sqrt(var), p + 1.96 * math.sqrt(var)], 'methode_ic': "approximation normale stratifiée S1/S2 de la cellule en|indetermine",
                 'volume_couples': Nt, 'textes_codes': nt_en, 'volume_par_texte': Nt / nt_en, 'justes_par_texte': p * Nt / nt_en,
                 'source': "groupes en|S1|indetermine et en|S2|indetermine de mesures.json, pondérés par les effectifs de population_effectifs.json",
                 'echantillon_14_12': {s: {'juste': g[s]['juste'], 'fausse': g[s]['fausse']} for s in g}}
    out = {'perimetre': "fr : 300 textes moins les 8 textes exclus au 14/12 ; en : les 100 textes indéterminés (§ 1)", 'lectures': {}}
    for langue in ('fr', 'en'):
        per = 'comparable' if langue == 'fr' else 'complet'
        lect = {'14_12_publie': pub[langue]}
        for nom, lib in (('E0', 'E0_rejoue'), ('E7', 'E7')):
            m = res_dom['%s|%s|%s|tous' % (langue, per, nom)]
            lect[lib] = {'precision': m['precision'], 'ic95': m['precision_bootstrap']['ic95'], 'methode_ic': 'bootstrap stratifié par texte', 'volume_couples': m['volume_couples'],
                         'textes_codes': m['textes_codes'], 'volume_par_texte': m['volume_par_texte'], 'justes_par_texte': m['justes_par_texte'],
                         'justes_par_texte_ic95': m['justes_par_texte_bootstrap']['ic95']}
        lect['ecarts'] = {'E0_rejoue_moins_14_12': None if lect['E0_rejoue']['precision'] is None else lect['E0_rejoue']['precision'] - pub[langue]['precision'],
                          'E7_moins_E0_rejoue': None if lect['E7']['precision'] is None or lect['E0_rejoue']['precision'] is None else lect['E7']['precision'] - lect['E0_rejoue']['precision'],
                          'E7_moins_14_12': None if lect['E7']['precision'] is None else lect['E7']['precision'] - pub[langue]['precision'],
                          'note': "l'écart E0 rejoué - 14/12 mesure la dérive des ressources et de l'échantillon ; les deux intervalles sont de natures différentes, sans test joint"}
        out['lectures'][langue] = lect
    return out


# ------------------------------------------------------------------ accord
def kappa_cohen(a, b):
    cats = sorted(set(a) | set(b))
    n = len(a)
    po = sum(x == y for x, y in zip(a, b)) / n
    pe = sum((a.count(c) / n) * (b.count(c) / n) for c in cats)
    return None if pe == 1 else (po - pe) / (1 - pe)


def accord(annot_dir, cle):
    """§ 5 : κ de Cohen avant adjudication, par langue (réponses juste / fausse / indecidable), sur les éléments des feuilles"""
    out = {}
    for langue in ('fr', 'en'):
        pa, pb = annot_dir / ('%s_A.json' % langue), annot_dir / ('%s_B.json' % langue)
        if not (pa.exists() and pb.exists()):
            out[langue] = {'non_calcule': "annotations absentes (%s, %s)" % (pa.name, pb.name)}
            continue
        A = {r['id']: r for r in json.load(open(pa, encoding='utf-8'))}
        B = {r['id']: r for r in json.load(open(pb, encoding='utf-8'))}
        ids = sorted(i for i, c in cle.items() if c['langue'] == langue)
        if set(A) != set(ids) or set(B) != set(ids):
            raise SystemExit("les annotations %s ne couvrent pas exactement les éléments de la feuille" % langue)
        ra = [A[i]['reponse'] for i in ids]
        rb = [B[i]['reponse'] for i in ids]
        out[langue] = {'n': len(ids), 'accord_brut': sum(x == y for x, y in zip(ra, rb)), 'kappa_reponse': kappa_cohen(ra, rb),
                       'accord_avec_specificite': sum(A[i]['reponse'] == B[i]['reponse'] and A[i].get('specificite') == B[i].get('specificite') for i in ids),
                       'desaccords_reponse': [i for i, x, y in zip(ids, ra, rb) if x != y]}
    return out


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('--echantillon', required=True)
    ap.add_argument('--reference', required=True)
    ap.add_argument('--sortie', required=True)
    ap.add_argument('--annotations')
    ap.add_argument('--baseline')
    ap.add_argument('--tirages', type=int, default=10000)
    ap.add_argument('--graine', type=int, default=GRAINE)
    a = ap.parse_args(argv)
    ech = pathlib.Path(a.echantillon)
    elements = charger(ech, a.reference)
    volumes = json.load(open(ech / 'volumes.json', encoding='utf-8'))
    doms, res_dom, res_con = mesurer(elements, volumes, a.tirages, a.graine)
    cle = json.load(open(ech / 'cle.json', encoding='utf-8'))
    if 'nulls' not in volumes:
        raise SystemExit("volumes.json sans champ nulls : le nombre de null des filtres A-pref et A-lex doit être rapporté (pas de repli)")
    comptes = collections.Counter((e['langue'], e['reponse']) for e in elements)
    sortie = {'protocole': 'docs/mesures/CAMPAGNE_C5_1912.md § 5', 'graine_bootstrap': a.graine, 'tirages_bootstrap': a.tirages,
              'methode': {'estimation': "Horvitz-Thompson par cellule (poids N_cellule/n_cellule) ; précision = juste/(juste+fausse) estimés ; indécidables à part",
                          'bootstrap': "stratifié par texte : dans chaque cellule d'échantillonnage, tirage avec remise d'autant de textes (langue, type, fiche) que la cellule en compte, poids inchangés ; intervalle = percentiles 2,5 et 97,5 %, tirages où la précision est définie",
                          'volume': "couples conclus par texte codé (exact, population) ; justes estimés par texte = précision x volume / textes codés"},
              'elements': {'total': len(elements), 'reemplois_1412': sum(e['reemploi'] for e in elements),
                           'reponses_par_langue': {'%s|%s' % k: v for k, v in sorted(comptes.items())}},
              'filtres_null_comptes_comme_non_retenus': volumes['nulls'],
              'par_langue': assembler(doms, res_dom, res_con)}
    if a.annotations:
        sortie['accord_avant_adjudication'] = accord(pathlib.Path(a.annotations), cle)
    else:
        sortie['accord_avant_adjudication'] = {'non_calcule': "--annotations absent"}
    if a.baseline:
        sortie['comparaison_baseline'] = comparaison_baseline(pathlib.Path(a.baseline), res_dom)
    else:
        sortie['comparaison_baseline'] = {'non_calcule': "--baseline absent"}
    json.dump(sortie, open(a.sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    return sortie


if __name__ == '__main__':
    main()
