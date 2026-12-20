"""R-A1 : rappel de bout en bout sur les fiches de P-comp (français), par dépouillement des sorties existantes de E0 à E7.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant du moteur, qui ne fait que lire
des fichiers JSON déjà produits (protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1 et § 12 : Python, « outil de mesure
indépendant du moteur »). Aucune connaissance n'est construite ni transformée ici ; aucun nouveau codage n'est fait.

Protocole PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.1 « R-A1, fiches de P-comp » (citée dans le code sous la balise « § 10.1 ») :
  - le code attendu d'un texte positif de P-comp est la notation de sa fiche, SOUS L'HYPOTHESE DECLAREE que le texte la justifie
    (hypothèse non vérifiée : R-B la contrôle) ;
  - retrouvé : le codage libre de l'état produit le code, quel que soit le statut ;
  - retrouvé en amont : un ancêtre strict du code est produit (et le code lui-même ne l'est pas) ;
  - omis : ni l'un ni l'autre ; français seulement (les textes anglais positifs sont perdus).
« Code produit, tout statut » : les statuts conclus de couples.jsonl (conditionnel, établi) et les statuts de candidats.jsonl
(etablissable, candidat : E0 seulement, 233 codes) ; chaque catégorie est ventilée par statut. Un texte interrompu par le délai
(textes_exclus.json) n'a pas de couples : il est dit « omis » avec la sous-catégorie « texte interrompu ».
Ancêtre : arbre:ancetre/2, les parents canoniques d'Iconclass (étage « parents_fr.tsv », produit par 03_arbre_parents.pl de la
campagne du 19/12, inchangé).

Filtres (§ 3 du protocole du 19/12, lectures de E7) : « perte » d'un filtre = un code attendu produit par E7 et écarté par la
lecture ; un null de filtre (vacuité non tranchée) compte comme non retenu (règle de l'orchestrateur du 20/12, comme mesurer.py),
et les null sont comptés à part.

    python3 -I ra1_depouillement.py ETATS_DIR PARENTS_TSV SORTIE.json
"""
import collections
import json
import pathlib
import sys

ETATS = ['E%d' % i for i in range(8)]


def lire_jsonl(p):
    with open(p, encoding='utf-8') as f:
        return [json.loads(l) for l in f if l.strip()]


def lire_parents(p):
    par = {}
    for l in open(p, encoding='utf-8'):
        n, _, pa = l.rstrip('\n').partition('\t')
        if pa and pa != '-':
            par[n] = pa
    return par


def ancetres_stricts(par, n):
    out, vus = [], {n}
    while n in par and par[n] not in vus:
        n = par[n]
        vus.add(n)
        out.append(n)
    return out


def main(etats_dir, parents_tsv, sortie):
    R = pathlib.Path(etats_dir)
    par = lire_parents(parents_tsv)
    textes = json.load(open(R / 'textes' / 'textes.json', encoding='utf-8'))
    fiches = {t['k']: t for t in textes if t['langue'] == 'fr' and t['positif']}      # § 10.1 : français positifs seulement
    assert len(fiches) == 100, len(fiches)
    anc = {k: ancetres_stricts(par, t['notation']) for k, t in fiches.items()}
    res = {'hypothese_declaree': "le texte positif justifie la notation de sa fiche (non vérifiée ; R-B la contrôle)",
           'population': {'fiches_fr_positives': len(fiches)}, 'etats': {}, 'par_fiche': {}}
    produits_par_etat = {}
    for e in ETATS:
        couples = [c for c in lire_jsonl(R / e / 'couples.jsonl') if c['langue'] == 'fr' and c['type_de_texte'] == 'positif']
        cands = [c for c in lire_jsonl(R / e / 'candidats.jsonl') if c['langue'] == 'fr' and c['type_de_texte'] == 'positif']
        exclus = {(x['fiche']) for x in json.load(open(R / e / 'textes_exclus.json', encoding='utf-8'))
                  if x['langue'] == 'fr' and x['type_de_texte'] == 'positif'}
        prod = collections.defaultdict(lambda: collections.defaultdict(set))      # fiche -> notation -> statuts
        meta = {}
        for c in couples + cands:
            prod[c['fiche']][c['notation']].add(c['statut'])
            meta[(c['fiche'], c['notation'])] = c
        produits_par_etat[e] = (prod, meta, exclus)
        cat = collections.Counter()
        par_statut = collections.Counter()
        amont_statut = collections.Counter()
        det = {}
        for k, t in fiches.items():
            N = t['notation']
            p = prod.get(k, {})
            if N in p:
                cl = 'retrouve'
                par_statut['+'.join(sorted(p[N]))] += 1
                info = {'statuts': sorted(p[N])}
            else:
                am = [a for a in anc[k] if a in p]
                if am:
                    cl = 'en_amont'
                    d = anc[k].index(am[0]) + 1           # nombre de pas du code attendu à l'ancêtre produit le plus proche
                    info = {'ancetres_produits': am, 'plus_proche': am[0], 'distance': d, 'statuts': sorted(p[am[0]])}
                    amont_statut['+'.join(sorted(p[am[0]]))] += 1
                else:
                    cl = 'omis'
                    info = {'texte_interrompu': k in exclus}
            cat[cl] += 1
            if cl == 'omis' and k in exclus:
                cat['omis_dont_texte_interrompu'] += 1
            det[k] = dict(info, classe=cl, notation=N, codes_produits_dans_le_texte=len(p))
        dist = collections.Counter(('1' if v['distance'] == 1 else '2' if v['distance'] == 2 else '3_ou_plus')
                                   for v in det.values() if v['classe'] == 'en_amont')
        racine = sum(1 for v in det.values() if v['classe'] == 'en_amont' and v['plus_proche'] not in par)   # l'ancêtre est une racine de l'arbre
        nb = [len(prod.get(k, {})) for k in fiches]
        res['etats'][e] = {'retrouve': cat['retrouve'], 'en_amont': cat['en_amont'], 'omis': cat['omis'],
                           'omis_dont_texte_interrompu': cat['omis_dont_texte_interrompu'],
                           'retrouve_ou_en_amont': cat['retrouve'] + cat['en_amont'],
                           'retrouve_par_statut_produit': dict(par_statut), 'en_amont_par_statut_de_l_ancetre': dict(amont_statut),
                           'en_amont_par_distance_en_pas': dict(sorted(dist.items())), 'en_amont_dont_ancetre_racine': racine,
                           'textes_positifs_non_codes_interrompus': sorted(exclus),
                           'codes_produits_par_texte_moyenne': round(sum(nb) / len(fiches), 1)}
        res['par_fiche'][e] = det
    # transitions : fiches dont la classe change
    res['transitions_de_classe'] = {}
    for a, b in zip(ETATS, ETATS[1:]):
        ch = {k: (res['par_fiche'][a][k]['classe'], res['par_fiche'][b][k]['classe']) for k in fiches
              if res['par_fiche'][a][k]['classe'] != res['par_fiche'][b][k]['classe']}
        res['transitions_de_classe'][a + '->' + b] = {str(k): v for k, v in ch.items()}
    # --- pertes des lectures filtrées de E7
    prod7, meta7, _ = produits_par_etat['E7']
    pref = {(x['fiche'], x['notation']): x for x in lire_jsonl(R / 'E7_pref' / 'filtre_a_pref.jsonl')
            if x['langue'] == 'fr' and x['type_de_texte'] == 'positif'}
    lex = {(x['fiche'], x['notation']): x for x in lire_jsonl(R / 'E7_lex' / 'filtre_a_lex.jsonl')
           if x['langue'] == 'fr' and x['type_de_texte'] == 'positif'}
    filtres = {'A-c': lambda c, k, n: c['s1_b2'],
               'A-pref (rang_traduction_cumule)': lambda c, k, n: pref[(k, n)]['a_pref_rang'] if (k, n) in pref else None,
               'A-pref (historique)': lambda c, k, n: pref[(k, n)]['a_pref_historique'] if (k, n) in pref else None,
               'A-lex': lambda c, k, n: lex[(k, n)]['a_lex'] if (k, n) in lex else None,
               'A-lex (variante vacuité vraie)': lambda c, k, n: lex[(k, n)]['a_lex_avec_vacuite'] if (k, n) in lex else None,
               'A-cert': lambda c, k, n: c['certifie'], 'A-renf': lambda c, k, n: not c['note_renforcee']}
    retrouves = [(k, t['notation']) for k, t in fiches.items() if res['par_fiche']['E7'][k]['classe'] == 'retrouve']
    # contrôle : A-c (s1_b2) coïncide avec la classe d'usage « appui_lexical_direct »
    for k, n in retrouves:
        c = meta7[(k, n)]
        assert c['s1_b2'] == (c['classe_d_usage'] == 'appui_lexical_direct'), (k, n)
    res['filtres_E7'] = {'codes_attendus_produits_par_E7': len(retrouves), 'lectures': {}, 'par_fiche': {}}
    for nom, f in filtres.items():
        v = [f(meta7[(k, n)], k, n) for k, n in retrouves]
        res['filtres_E7']['lectures'][nom] = {'gardes': sum(1 for x in v if x is True), 'ecartes_false': sum(1 for x in v if x is False),
                                              'null_compte_comme_non_retenu': sum(1 for x in v if x is None),
                                              'pertes_total_null_compris': sum(1 for x in v if x is not True)}
    for k, n in retrouves:
        res['filtres_E7']['par_fiche'][str(k)] = {'notation': n, **{nom: f(meta7[(k, n)], k, n) for nom, f in filtres.items()}}
    # rappel des lectures filtrées, sur les 100 fiches : retrouvé après filtre (exact)
    res['filtres_E7']['rappel_exact_apres_filtre_sur_100_fiches'] = {
        nom: res['filtres_E7']['lectures'][nom]['gardes'] for nom in filtres}
    json.dump(res, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    for e in ETATS:
        r = res['etats'][e]
        print(e, {k: r[k] for k in ('retrouve', 'en_amont', 'omis', 'omis_dont_texte_interrompu')}, r['retrouve_par_statut_produit'])
    print(json.dumps(res['filtres_E7']['lectures'], ensure_ascii=False))


if __name__ == '__main__':
    main(*sys.argv[1:4])
