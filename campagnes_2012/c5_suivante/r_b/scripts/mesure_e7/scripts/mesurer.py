"""Rappel R-B de E7 sur les textes P-comp : mesures, attribution des omissions, contrôle de R-A1.
Spécification : docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2 (rappel, filtres), § 10.3 (attribution), § 10.1 (R-A1), § 9
(ventilations : familles, cellules de moins de 20 codes), § 8 (contrôles de cohérence). Justification du langage : voir commun.py.

    python3 -B mesurer.py           (écrit mesure_e7/rappel_rb_e7.json)"""
import collections
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import causes as A
import commun as C
import estimer as S

POPULATION = {'pcomp_fr_positif': 100, 'pcomp_fr_negatif': 100, 'pcomp_fr_indetermine': 100, 'pcomp_en_indetermine': 100}


def lire_parents(p):
    par, vues = {}, set()
    for l in open(p, encoding='utf-8'):
        n, _, pa = l.rstrip('\n').partition('\t')
        vues.add(n)
        if pa != '-':
            par[n] = pa
    return par, vues


def ancetres(par, n):
    """Ancêtres stricts par les parents canoniques d'Iconclass (arbre:parent/2), du plus proche au plus lointain."""
    out, vus = [], {n}
    while n in par and par[n] not in vus:
        n = par[n]
        vus.add(n)
        out.append(n)
    return out


def famille(n):
    """§ 9 : premier chiffre ; les notations à nom (parenthèses, crochets) et à clé sont des familles à part."""
    if '(+' in n:
        return 'cle'
    if '(' in n or '[' in n:
        return 'nom'
    return n[0]


def classer(ref_code, produits, anc):
    """§ 10.2 : exact (le code est produit) ; en_amont (un ancêtre strict est produit, pas le code) ; omis."""
    if ref_code in produits:
        return 'exact', None
    for d, a in enumerate(anc, 1):
        if a in produits:
            return 'en_amont', d
    return 'omis', None


def main():
    textes = C.textes_pcomp()
    ref = C.reference(textes)
    par, vues = lire_parents(C.MESURE / 'parents.tsv')
    # contrôle bloquant : l'arbre a été demandé pour chaque notation de référence et de fiche
    manquantes = ({n for r in ref.values() for n in r} | {t['notation_fiche'] for t in textes.values()}) - vues
    if manquantes:
        raise SystemExit('notations sans parents calculés : %r' % sorted(manquantes))
    anc = {n: ancetres(par, n) for r in ref.values() for n in r}
    manifeste = json.load(open(C.RB / 'tirage/MANIFESTE.json', encoding='utf-8'))
    compte_strate = collections.Counter(t['strate'] for t in textes.values())
    for s, n in compte_strate.items():
        m = manifeste['comptes_par_strate'][s]
        assert m['tires'] == n and m['population'] == POPULATION[s], (s, m)
    w = {rb: POPULATION[t['strate']] / compte_strate[t['strate']] for rb, t in textes.items()}

    # --- sorties de E7 : codes produits, tout statut (couples.jsonl : conditionnel, établi ; candidats.jsonl : établissable, candidat)
    cles = {(t['langue'], t['fiche'], t['type']): rb for rb, t in textes.items()}
    produits = {rb: {} for rb in textes}
    for nom in ('couples.jsonl', 'candidats.jsonl'):
        for c in C.lire_jsonl(C.E7 / nom):
            rb = cles.get((c['langue'], c['fiche'], c['type_de_texte']))
            if rb:
                assert c['notation'] not in produits[rb], (rb, c['notation'])
                produits[rb][c['notation']] = c
    interrompus = {cles[k] for x in json.load(open(C.E7 / 'textes_exclus.json', encoding='utf-8'))
                   for k in [(x['langue'], x['fiche'], x['type_de_texte'])] if k in cles}

    codes = []                                   # un élément par (texte, code de référence)
    for rb in sorted(ref):
        for n, l in sorted(ref[rb].items()):
            cl, dist = classer(n, produits[rb], anc[n])
            codes.append({'rb': rb, 'id': textes[rb]['id'], 'langue': textes[rb]['langue'], 'type': textes[rb]['type'], 'notation': n,
                          'origine': l['origine'], 'famille': famille(n), 'classe': cl, 'distance': dist})

    reps, strates = {}, {}
    for lg in ('fr', 'en'):
        st = collections.defaultdict(list)
        for rb, t in sorted(textes.items()):
            if t['langue'] == lg:
                st[t['strate']].append(rb)
        strates[lg] = dict(st)
        reps[lg] = S.repliques(st)

    def mesure(lg, succes, domaine=lambda c: True, filtre_texte=lambda rb: True):
        tx = [rb for rb in sorted(textes) if textes[rb]['langue'] == lg]
        kn = {rb: [0, 0] for rb in tx}
        for c in codes:
            if c['langue'] == lg and domaine(c):
                kn[c['rb']][1] += 1
                kn[c['rb']][0] += bool(succes(c))
        tx_d = [rb for rb in tx if filtre_texte(rb)]
        rp = reps[lg] if len(tx_d) == len(tx) else [[t for t in r if filtre_texte(t)] for r in reps[lg]]
        return S.estimer(tx_d, kn, w, rp)

    EXACT = lambda c: c['classe'] == 'exact'
    AMONT = lambda c: c['classe'] == 'en_amont'
    CUMUL = lambda c: c['classe'] != 'omis'
    res = {'specification': 'docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md, §§ 10.2, 10.3, 10.1, 9, 8',
           'etat': 'E7 (853b607a)', 'partie': 'P-comp seule (P-réel sans sorties)', 'phase_de_la_reference': 'phase 1 seule',
           'bootstrap': {'graine': S.GRAINE, 'repliques': S.REPLIQUES, 'tirage': 'textes, dans chaque strate'},
           'poids_des_strates': {s: POPULATION[s] / compte_strate[s] for s in sorted(compte_strate)},
           'textes': {lg: {'n': sum(t['langue'] == lg for t in textes.values()),
                           'codes_de_reference': sum(c['langue'] == lg for c in codes),
                           'textes_vides_de_reference': sum(1 for rb, t in textes.items() if t['langue'] == lg and not ref[rb]),
                           'textes_interrompus_en_E7': sorted(textes[rb]['id'] for rb in interrompus if textes[rb]['langue'] == lg)}
                      for lg in ('fr', 'en')},
           'rappel': {}}
    for lg in ('fr', 'en'):
        bloc = {'exact': mesure(lg, EXACT), 'en_amont_seul': mesure(lg, AMONT), 'exact_ou_amont': mesure(lg, CUMUL)}
        ventil = {}
        for dim in ('origine', 'famille', 'type'):
            ventil[dim] = {}
            for v in sorted({c[dim] for c in codes if c['langue'] == lg}):
                dom = lambda c, dim=dim, v=v: c[dim] == v
                ft = (lambda rb, v=v: textes[rb]['type'] == v) if dim == 'type' else (lambda rb: True)
                ventil[dim][v] = {'exact': mesure(lg, EXACT, dom, ft), 'exact_ou_amont': mesure(lg, CUMUL, dom, ft)}
        n2 = collections.Counter(c['notation'][:2] for c in codes if c['langue'] == lg and c['famille'] not in ('nom', 'cle'))
        ventil['deux_caracteres_20_codes_au_moins'] = {
            v: {'exact': mesure(lg, EXACT, lambda c, v=v: c['famille'] not in ('nom', 'cle') and c['notation'][:2] == v)}
            for v, k in sorted(n2.items()) if k >= 20}
        bloc['ventilations'] = ventil
        bloc['distance_en_amont_en_pas'] = dict(sorted(collections.Counter(
            str(min(c['distance'], 3)) + ('+' if c['distance'] >= 3 else '') for c in codes if c['langue'] == lg and c['classe'] == 'en_amont').items()))
        res['rappel'][lg] = bloc
    # contrôle § 8.2 : un seul décompte des codes produits
    for lg in ('fr', 'en'):
        r = res['rappel'][lg]
        assert r['exact']['k'] + r['en_amont_seul']['k'] == r['exact_ou_amont']['k']
        for dim in ('origine', 'famille', 'type'):
            assert sum(v['exact']['n'] for v in r['ventilations'][dim].values()) == r['exact']['n']
            assert sum(v['exact']['k'] for v in r['ventilations'][dim].values()) == r['exact']['k']

    # --- § 10.2 / tâche 2 : précision « sur la référence » (indicatif : la phase 2 n'est pas faite)
    dans = {rb: set(ref[rb]) for rb in textes}
    haut = {rb: {a for n in ref[rb] for a in anc[n]} for rb in textes}
    res['precision_sur_la_reference_indicative'] = {}
    for lg in ('fr', 'en'):
        tx = [rb for rb in sorted(textes) if textes[rb]['langue'] == lg]
        bloc = {}
        for nom, f in (('notation_dans_la_reference_ou_ancetre_d_une_notation_de_reference', lambda rb, n: n in dans[rb] or n in haut[rb]),
                       ('dont_notation_exacte', lambda rb, n: n in dans[rb]),
                       ('dont_ancetre_strict', lambda rb, n: n not in dans[rb] and n in haut[rb])):
            kn = {rb: (sum(1 for n in produits[rb] if f(rb, n)), len(produits[rb])) for rb in tx}
            bloc[nom] = S.estimer(tx, kn, w, reps[lg])
        bloc['couples_de_E7_par_texte_moyenne'] = sum(len(produits[rb]) for rb in tx) / len(tx)
        bloc['textes_sans_couple'] = sum(1 for rb in tx if not produits[rb])
        res['precision_sur_la_reference_indicative'][lg] = bloc

    # --- § 10.2 : pertes des lectures filtrées (un code de la référence produit par E7 puis écarté)
    pref = {(x['langue'], x['fiche'], x['type_de_texte'], x['notation']): x for x in C.lire_jsonl(C.ETATS / 'E7_pref/filtre_a_pref.jsonl')}
    lex = {(x['langue'], x['fiche'], x['type_de_texte'], x['notation']): x for x in C.lire_jsonl(C.ETATS / 'E7_lex/filtre_a_lex.jsonl')}

    def cle_c(c):
        t = textes[c['rb']]
        return (t['langue'], t['fiche'], t['type'], c['notation'])
    filtres = {'A-c': (('fr', 'en'), lambda c: produits[c['rb']][c['notation']]['s1_b2']),
               'A-pref': (('fr', 'en'), lambda c: pref[cle_c(c)]['a_pref_rang']),
               'A-pref (historique)': (('fr', 'en'), lambda c: pref[cle_c(c)]['a_pref_historique']),
               'A-lex': (('fr',), lambda c: lex[cle_c(c)]['a_lex']),
               'A-lex (vacuité vraie)': (('fr',), lambda c: lex[cle_c(c)]['a_lex_avec_vacuite'])}
    res['filtres'] = {}
    for nom, (langues, f) in filtres.items():
        res['filtres'][nom] = {}
        for lg in ('fr', 'en'):
            if lg not in langues:
                res['filtres'][nom][lg] = None
                continue
            val = {(c['rb'], c['notation']): f(c) for c in codes if c['langue'] == lg and c['classe'] == 'exact'}
            garde = lambda c: c['classe'] == 'exact' and val[(c['rb'], c['notation'])] is True
            perte = lambda c: val[(c['rb'], c['notation'])] is not True
            res['filtres'][nom][lg] = {
                'codes_produits_par_E7': len(val), 'gardes': sum(v is True for v in val.values()),
                'ecartes': sum(v is False for v in val.values()), 'null_comptes_non_retenus': sum(v is None for v in val.values()),
                'null_du_texte_interrompu_dans_le_rejeu_pref': sorted(
                    '%s %s' % (textes[rb]['id'], n) for (rb, n), v in val.items() if v is None and textes[rb]['id'] == 'fr-156-positif'),
                'part_des_codes_produits_perdue': mesure(lg, perte, EXACT),
                'rappel_exact_apres_filtre': mesure(lg, garde)}

    # --- § 10.3 : attribution de chaque omission exacte, par la requête fermée de la vraie notation
    index = {tuple(k.split('|')): v for k, v in json.load(open(C.MESURE / 'entrees/index_E7.json', encoding='utf-8')).items()}
    rf = {(x['id_texte'], x['notation']): x for x in C.lire_jsonl(C.MESURE / 'requete_fermee/requete_fermee.jsonl')}
    attendus = {(c['id'], c['notation']) for c in codes if (c['notation'], c['langue']) in index}
    assert set(rf) == attendus, 'la requête fermée ne couvre pas exactement les paires de référence'
    accord = collections.Counter()
    for c in codes:
        x = rf.get((c['id'], c['notation']))
        concl = bool(x) and x['statut'] in A.CONCLUS
        accord['%s|%s' % ('produit' if c['classe'] == 'exact' else 'omis',
                           'conclut' if concl else ('sans_requete_en_base' if x is None else x['statut']))] += 1
        c['statut_requete_fermee'] = x['statut'] if x else None
        ix = index.get((c['notation'], c['langue']))
        c['statut_compilation'] = ix['statut'] if ix else None
        if c['classe'] == 'exact':
            continue
        c['causes'] = {}
        for lec in ('litterale', 'stricte'):
            prem, ens, det = A.attribuer(ix, x, lec, texte_interrompu=c['rb'] in interrompus)
            c['causes'][lec] = {'premiere': prem, 'ensemble': sorted(ens), **det}
        if x:
            c['atomes_manquants'] = [a['atome'] for a in x['atomes'] if a['satisfait'] is False]
    att = {'controle_accord_codage_libre_et_requete_fermee': dict(sorted(accord.items()))}
    for lg in ('fr', 'en'):
        om = [c for c in codes if c['langue'] == lg and c['classe'] != 'exact']
        bl = {}
        for lec in ('litterale', 'stricte'):
            bl[lec] = {}
            for nom, flt in (('toutes', lambda c: True), ('omis', lambda c: c['classe'] == 'omis'),
                             ('en_amont', lambda c: c['classe'] == 'en_amont'), ('commune', lambda c: c['origine'] == 'commune'),
                             ('adjugee', lambda c: c['origine'] == 'adjugee'), ('precisee', lambda c: c['origine'] == 'precisee')):
                bl[lec][nom] = A.comptes([(c['causes'][lec]['premiere'], set(c['causes'][lec]['ensemble'])) for c in om if flt(c)])
            d = [c['causes'][lec] for c in om]
            bl[lec]['detail'] = {
                'atomes_manquants': sum(x['atomes_manquants'] for x in d),
                'atomes_lecteur_refuses_vers_non_attribuee': sum(x['atomes_lecteur_refuses'] for x in d),
                'omissions_avec_un_tel_atome': sum(bool(x['atomes_lecteur_refuses']) for x in d),
                'mixtes_dont_non_attribuee': sum(x['premiere'] == 'mixte' and 'non_attribuee' in x['ensemble'] for x in d),
                'causes_K_donnees_a_un_atome_marque_plus_strict': sum(x['atomes_cause_K_marques_plus_stricts'] for x in d)}
        bl['hors_portee_par_motif'] = dict(collections.Counter(c['causes']['litterale']['motif'] for c in om
                                                              if c['causes']['litterale']['premiere'] == 'hors_portee'))
        bl['compilation_par_statut'] = dict(collections.Counter(c['statut_compilation'] for c in om
                                                               if c['causes']['litterale']['premiere'] == 'compilation'))
        bl['compilation_par_statut_de_la_requete_fermee'] = dict(collections.Counter(c['statut_requete_fermee'] for c in om
                                                                 if c['causes']['litterale']['premiere'] == 'compilation'))
        bl['statuts_de_compilation_de_toute_la_reference'] = dict(collections.Counter(
            str(c['statut_compilation']) for c in codes if c['langue'] == lg))
        att[lg] = bl
    res['attribution'] = att

    # --- § 10.1 : contrôle de l'hypothèse de R-A1 (la notation de fiche d'un texte positif est-elle dans la référence R-B ?)
    ctrl = []
    for rb, t in sorted(textes.items(), key=lambda x: x[1]['id']):
        if t['type'] != 'positif':
            continue
        f = t['notation_fiche']
        r = set(ref[rb])
        anc_fiche = ancetres(par, f)
        cat = ('exacte' if f in r else
               'reference_plus_precise' if any(f in anc[n] for n in r) else
               'reference_plus_generale' if set(anc_fiche) & r else 'absente')
        cl, dist = classer(f, produits[rb], anc_fiche)
        ctrl.append({'rb': rb, 'id': t['id'], 'notation_fiche': f, 'dans_la_reference': cat,
                     'notations_de_reference_apparentees': sorted(n for n in r if n == f or f in anc[n] or n in anc_fiche),
                     'origine': ref[rb][f]['origine'] if f in r else None, 'classe_E7_de_la_fiche': cl,
                     'reference_du_texte': sorted(r)})
    res['controle_R_A1'] = {'textes_positifs': len(ctrl), 'comptes': dict(collections.Counter(x['dans_la_reference'] for x in ctrl)),
                            'liste': ctrl}
    res['codes'] = codes
    res['empreintes_des_entrees'] = {str(p): C.sha256(p) for p in [
        C.RB / 'reference_phase1.jsonl', C.RB / 'tirage/cle_ids.json', C.RB / 'tirage/MANIFESTE.json', C.E7 / 'couples.jsonl',
        C.E7 / 'candidats.jsonl', C.E7 / 'textes_exclus.json', C.ETATS / 'E7_pref/filtre_a_pref.jsonl', C.ETATS / 'E7_lex/filtre_a_lex.jsonl',
        C.MESURE / 'parents.tsv', C.MESURE / 'requete_fermee/requete_fermee.jsonl', C.MESURE / 'entrees/index_E7.json']}
    json.dump(res, open(C.MESURE / 'rappel_rb_e7.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    return res


if __name__ == '__main__':
    r = main()
    for lg in ('fr', 'en'):
        for k in ('exact', 'en_amont_seul', 'exact_ou_amont'):
            x = r['rappel'][lg][k]
            print(lg, k, x['k'], x['n'], x['moyenne_par_texte']['estimation'], x['moyenne_par_texte']['ic95_bootstrap'], x['rapport_pondere']['estimation'], x['clopper_pearson_brut'])
    print(json.dumps(r['attribution'], ensure_ascii=False)[:6000])
    print(r['controle_R_A1']['comptes'])
