"""Accord entre deux annotateurs (C, D) du pilote du banc de compilation, guide v2 (PROTOCOLE_BANC.md, § 5 ; CHANGEMENTS_V2.md, § 8).

    python3 -I accord_pilote_v2.py --fiches-1 C/fiches.json --fiches-2 D/fiches.json --sortie DOSSIER
            [--cle cle_pilote.tsv] [--v1-a fiches_A.json --v1-b fiches_B.json --resultats-v1 resultats_accord.json]
            [--exclure NOTATION|LANGUE ...] [--script-v1 accord_pilote.py]
    python3 -I accord_pilote_v2.py --jouets DOSSIER_EXEMPLES DEST     (test sur les fiches exemplaires dupliquées avec modifications connues)

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python de mesure statistique hors du moteur, même statut que
accord_pilote.py (v1), dont il importe les briques génériques (kappa, bootstrap, matrices, rendu de tableaux) sans les modifier.
Bibliothèque standard seulement. C'est une MESURE : aucune adjudication, aucune fiche modifiée.

Règles citées :
  PROTOCOLE_BANC.md § 5 : κ de Cohen nominal sur la fonction ; κ sur la représentabilité (trois classes) et l'ambiguïté ; lecture Φ
       (ici indicateur d'identité normalisée, inclusion.pl n'étant pas branché) ; seuil κ >= 0,70 sur la fonction.
  CHANGEMENTS_V2.md § 8 E5 : « publier κ avec et sans les constructions D8 » (D8 se lit sur la notation : accord presque mécanique).
  CHANGEMENTS_V2.md § 8 E7 : « convertir l'élément `type` en atome `type` du référent, et une liste de clés en une clé et ses alias ».
  CHANGEMENTS_V2.md § 8 E8 : « aligner par la paire (déclencheur, étendue), où le déclencheur se lit sur la fonction ».
  GUIDE_ANNOTATION.md v2 § 2.1 : tableau des déclencheurs D1 à D13 et de leurs fonctions possibles (table DECLENCHEUR ci-dessous).
  fiche.schema.json v2 : `unite.id`, `precisions` (liste par fonction), `precisions_en_alternative`, `choix` = {fonction, precision},
       `nom` = clé ou liste ordonnée de clés, élément `type` (porte_sur, type).
Sorties (DOSSIER) : resultats_accord_v2.json, RESULTATS_ACCORD_V2.md, SHA256SUMS.txt. Déterministe (graine fixe, aucun horodatage).
"""
import sys, json, copy, pathlib, importlib.util, collections, csv, tempfile, subprocess
from fractions import Fraction

ICI = pathlib.Path(__file__).resolve().parent
EXCLUES_PAR_DEFAUT = ['47D8(PLANE)|en', '98B(HYPERIDES)68|fr']   # devenues exemples du guide v2 (consigne de l'orchestrateur)

# GUIDE_ANNOTATION.md v2 § 2.1, colonne « fonctions possibles » ; `autre` est la fonction d'un D1 (§ 2.1, 4.8).
DECLENCHEUR = {}
for _d, _fs in {
    'D1': ['enumeration', 'variante_alternative', 'coordination_entites', 'composition_scene', 'rubrique_thematique', 'paire_lexicalisee',
           'epithetes_coordonnees', 'autre'],
    'D2': ['relation_personnages'], 'D3': ['relation_personnage_objet'], 'D4': ['possession_parente'], 'D5': ['role_apparence'],
    'D6': ['reference_texte'], 'D7': ['genre'], 'D8': ['subdivision'], 'D9': ['deux_points_aspects'], 'D10': ['exclusion'],
    'D11': ['residuel'], 'D12': ['numeral'], 'D13': ['ellipse']}.items():
    for _f in _fs:
        DECLENCHEUR[_f] = _d


def charger_v1(chemin):
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location('accord_pilote_v1', chemin)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


V1 = charger_v1(ICI / 'accord_pilote.py')


# --------------------------------------------------------------------------------------------------------------------- alignement

def declencheurs(c):
    """E8 : le déclencheur se lit sur la fonction. Une construction à plusieurs fonctions a l'ensemble de leurs déclencheurs."""
    try:
        return frozenset(DECLENCHEUR[f] for f in c['fonctions'])
    except KeyError as e:
        raise SystemExit('fonction inconnue de la table des déclencheurs : %s' % e)


def lab_decl(s):
    return '+'.join(sorted(s, key=lambda d: int(d[1:])))


def aligner_v2(cA, cB, mots_vides=False, seuil_jaccard=None):
    """Appariement un-à-un par la paire (déclencheur, étendue) (E8) : une paire est admissible si les deux constructions ont le MÊME ensemble
    de déclencheurs ET au moins un mot d'étendue commun. Parmi les appariements, on maximise (somme des mots communs, somme des Jaccard) ;
    égalités : plus de paires, puis indices croissants (énumération exhaustive)."""
    dA = [declencheurs(c) for c in cA]
    dB = [declencheurs(c) for c in cB]
    tA = [V1.mots(c['etendue'], mots_vides) for c in cA]
    tB = [V1.mots(c['etendue'], mots_vides) for c in cB]
    adm = {}
    for i in range(len(cA)):
        for j in range(len(cB)):
            if dA[i] != dB[j]:
                continue
            inter = len(tA[i] & tB[j])
            union = len(tA[i] | tB[j])
            jac = Fraction(inter, union) if union else Fraction(0)
            if inter >= 1 and (seuil_jaccard is None or jac >= seuil_jaccard):
                adm[(i, j)] = (inter, jac)
    meilleur = [None, None]

    def cle(p):
        return ((sum(adm[x][0] for x in p), sum(adm[x][1] for x in p)), len(p), tuple(-i for i, _ in p), tuple(-j for _, j in p))

    def rec(i, utilisees, courant):
        if i == len(cA):
            k = cle(courant)
            if meilleur[0] is None or k > meilleur[0]:
                meilleur[0], meilleur[1] = k, list(courant)
            return
        rec(i + 1, utilisees, courant)
        for j in range(len(cB)):
            if j not in utilisees and (i, j) in adm:
                courant.append((i, j))
                rec(i + 1, utilisees | {j}, courant)
                courant.pop()

    rec(0, frozenset(), [])
    paires = meilleur[1]
    nonA = [i for i in range(len(cA)) if i not in {p[0] for p in paires}]
    nonB = [j for j in range(len(cB)) if j not in {p[1] for p in paires}]
    return paires, nonA, nonB, adm


def items_v2(fA, fB, **opts):
    cA, cB = fA['constructions'], fB['constructions']
    paires, nonA, nonB, adm = aligner_v2(cA, cB, **opts)
    items = []
    for i, j in paires:
        items.append({'statut': 'appariee', 'a': V1.etiquette(cA[i]), 'b': V1.etiquette(cB[j]), 'ca': cA[i], 'cb': cB[j],
                      'decl': declencheurs(cA[i]), 'decl_b': declencheurs(cB[j])})
    for i in nonA:
        items.append({'statut': 'non_appariee_A', 'a': V1.etiquette(cA[i]), 'b': V1.ABSENTE, 'ca': cA[i], 'cb': None,
                      'decl': declencheurs(cA[i]), 'decl_b': frozenset()})
    for j in nonB:
        items.append({'statut': 'non_appariee_B', 'a': V1.ABSENTE, 'b': V1.etiquette(cB[j]), 'ca': None, 'cb': cB[j],
                      'decl': frozenset(), 'decl_b': declencheurs(cB[j])})
    return items


def items_v1_alignement(fA, fB):
    """Alignement de la v1 (étendue seule), appliqué aux fiches v2 ou v1 (sensibilité)."""
    out = []
    for it in V1.construire_items(fA, fB):
        it = dict(it)
        it['decl'] = declencheurs(it['ca']) if it['ca'] else frozenset()
        it['decl_b'] = declencheurs(it['cb']) if it['cb'] else frozenset()
        out.append(it)
    return out


def est_d8(it):
    return 'D8' in it['decl'] or 'D8' in it['decl_b']


def unites_kappa(par_unite, cles, sans_d8=False, recouvrement=False):
    u = []
    for k in cles:
        L = [it for it in par_unite[k] if not (sans_d8 and est_d8(it))]
        u.append([V1.harmoniser(it['a'], it['b']) if recouvrement else (it['a'], it['b']) for it in L])
    return u


# ------------------------------------------------------------------------------------------------------------------ précisions

def label_precision(c):
    """Précisions d'une construction : par fonction (ordre alphabétique), la liste de ses précisions (ordre du libellé pour D9, ensemble trié sinon),
    et les précisions en alternative (ensemble trié)."""
    parts = []
    pr = c.get('precisions', {})
    alt = c.get('precisions_en_alternative', {})
    for f in sorted(c['fonctions']):
        v = pr.get(f, [])
        v = list(v) if f == 'deux_points_aspects' else sorted(v)
        if v:
            parts.append('%s=%s' % (f, ','.join(v)))
        if f in alt:
            parts.append('%s~alt{%s}' % (f, ','.join(sorted(alt[f]))))
    return ' ; '.join(parts)


# ------------------------------------------------------------------------------------------------- normalisation de Φ (E7)

def norm_nom(v, mode):
    """E7. Une liste de clés = une clé (la première) et ses alias, ensemble trié. mode 'cle_et_alias' (principal) : (clé, alias triés, sans
    doublon) ; mode 'ensemble' (variante) : l'ensemble trié de toutes les clés, sans distinguer la première."""
    ks = [v] if isinstance(v, str) else list(v)
    if mode == 'ensemble':
        return {'cles': sorted(set(ks))}
    return {'cle': ks[0], 'alias': sorted(set(ks[1:]) - {ks[0]})}


def forme_normale_schema_v2(phi, avec_marque=False, mode_nom='cle_et_alias'):
    """Comme V1.forme_normale_schema, avec : (E7) les éléments `type` (porte_sur, type) sont convertis en types du référent visé (l'atome
    type(?x) : T) : le type d'un référent est l'ensemble trié de son type propre et de ceux de ces éléments ; (E7) `nom` = clé + alias."""
    els = {e['id']: e for e in phi['elements']}
    supp = {}
    restants = {}
    for i, e in els.items():
        if e['nature'] == 'type' and e.get('porte_sur') in els:
            supp.setdefault(e['porte_sur'], []).append(V1.norm_type(e['type']))
        else:
            restants[i] = e
    ign = set(V1.IGNORES_ELEMENT) | ({'marque'} if not avec_marque else set())
    propre, refs = {}, {}
    for i, e in restants.items():
        p = {}
        for k, v in e.items():
            if k in ign or k in V1.REFS_SCHEMA:
                continue
            if k == 'nom':
                p[k] = norm_nom(v, mode_nom)
            elif k == 'type' and e['nature'] == 'referent':
                continue
            else:
                p[k] = V1.norm_type(v) if k in ('type', 'predicat', 'relation', 'propriete', 'genre') else v
        if e['nature'] == 'referent':
            ts = ([V1.norm_type(e['type'])] if 'type' in e else []) + supp.get(i, [])
            p['types'] = sorted(set(json.dumps(t, sort_keys=True, ensure_ascii=False) for t in ts))
        elif i in supp:
            p['types_ajoutes'] = sorted(set(json.dumps(t, sort_keys=True, ensure_ascii=False) for t in supp[i]))
        propre[i] = V1.h(p)
        refs[i] = {k: e[k] for k in V1.REFS_SCHEMA if k in e}
    col = dict(propre)
    for _ in range(len(restants) + 1):
        nouv = {}
        for i in restants:
            r = {}
            for k, v in refs[i].items():
                r[k] = sorted(col.get(x, 'DANGLING') for x in v) if isinstance(v, list) else col.get(v, 'DANGLING')
            nouv[i] = V1.h([propre[i], r])
        col = nouv
    disj = sorted(sorted(sorted(col.get(x, 'DANGLING') for x in br) for br in d['branches']) for d in phi.get('disjonctions', []))
    return {'elements': sorted(col.values()), 'disjonctions': disj}


def _nr1_noms(f, mode):
    """Copie d'une formule nr1 où la valeur d'un atome `nom` (clé ou liste de clés) est remplacée par sa forme normalisée (E7)."""
    if isinstance(f, dict):
        g = {k: _nr1_noms(v, mode) for k, v in f.items()}
        if g.get('pred') == 'nom' and 'valeur' in g:
            g['valeur'] = json.dumps(norm_nom(f['valeur'], mode), sort_keys=True, ensure_ascii=False)
        return g
    if isinstance(f, list):
        return [_nr1_noms(x, mode) for x in f]
    return f


def forme_normale_v2(lecture, avec_marque=False, mode_nom='cle_et_alias'):
    phi = lecture['phi']
    if phi['forme'] == 'schema_controle':
        return ('schema_controle', V1.h(forme_normale_schema_v2(phi, avec_marque, mode_nom)))
    if phi['forme'] == 'nr1':
        p = dict(phi)
        p['formule'] = _nr1_noms(phi['formule'], mode_nom)
        return ('nr1', V1.h(V1.forme_normale_nr1(p, avec_marque)))
    raise ValueError('forme de Φ inconnue : %s' % phi['forme'])


def comparer_phi_v2(fA, fB, avec_marque=False, mode_nom='cle_et_alias'):
    na = sorted(forme_normale_v2(l, avec_marque, mode_nom) for l in fA['lectures'])
    nb = sorted(forme_normale_v2(l, avec_marque, mode_nom) for l in fB['lectures'])
    return na == nb, sorted({f for f, _ in na}) != sorted({f for f, _ in nb})


# -------------------------------------------------------------------------------------------------------------------- mesure

def indexer(fiches, nom):
    d = {}
    for f in fiches:
        if f.get('version_schema') != 'fiche-banc-definitions/2':
            raise SystemExit('%s : version_schema %r (attendu fiche-banc-definitions/2)' % (nom, f.get('version_schema')))
        i = f['unite']['id']
        if i in d:
            raise SystemExit('%s : unite.id en double : %s' % (nom, i))
        d[i] = f
    return d


def cle_unite(f):
    return '%s|%s' % (f['unite']['notation'], f['unite']['langue'])


def mesure_fonction(par_unite, cles, avec_ic=True):
    """κ de la fonction, avec et sans D8 (E5), ensembles égaux et recouvrement non vide."""
    out = {}
    for nom_d8, sans in (('avec_D8', False), ('sans_D8', True)):
        out[nom_d8] = {
            'ensembles_egaux': V1.mesure_kappa(unites_kappa(par_unite, cles, sans), avec_ic),
            'recouvrement_non_vide': V1.mesure_kappa(unites_kappa(par_unite, cles, sans, True), avec_ic),
        }
    return out


def comptes(par_unite, cles):
    c = collections.Counter(it['statut'] for k in cles for it in par_unite[k])
    return {'appariees': c['appariee'], 'non_appariees_1': c['non_appariee_A'], 'non_appariees_2': c['non_appariee_B']}


def mesurer_v2(f1, f2, cle=None, v1=None):
    """f1, f2 : dict unite.id -> fiche. cle : dict (notation, langue) -> strate (facultatif). v1 : (fichesA, fichesB, cle_rows) facultatif."""
    assert set(f1) == set(f2), 'les deux jeux de fiches ne portent pas sur les mêmes unite.id : %s' % sorted(set(f1) ^ set(f2))
    for i in f1:
        assert cle_unite(f1[i]) == cle_unite(f2[i]), 'notation/langue différentes pour %s' % i
    ids = sorted(f1, key=lambda i: (cle_unite(f1[i]), i))
    n1, n2 = f1[ids[0]]['annotateur'], f2[ids[0]]['annotateur']
    nom = {i: cle_unite(f1[i]) for i in ids}
    par_unite = {i: items_v2(f1[i], f2[i]) for i in ids}
    cA = f1

    # ---- fonction
    fonction = mesure_fonction(par_unite, ids)
    cnt = comptes(par_unite, ids)
    fonction['alignement'] = {
        'methode': "paire (déclencheur, étendue) (E8) : construction admissible si même ensemble de déclencheurs et au moins un mot d'étendue commun ; "
                   "appariement un-à-un maximisant les mots communs puis la somme des Jaccard ; égalités : plus de paires, indices croissants",
        **cnt, 'constructions_1': sum(len(f1[i]['constructions']) for i in ids), 'constructions_2': sum(len(f2[i]['constructions']) for i in ids),
        'appariees_dont_etendues_identiques': sum(1 for i in ids for it in par_unite[i] if it['statut'] == 'appariee' and
                                                   ' '.join(it['ca']['etendue'].lower().split()) == ' '.join(it['cb']['etendue'].lower().split())),
    }
    paires_tous = [(it['a'], it['b']) for i in ids for it in par_unite[i]]
    fonction['matrice_confusion_avec_D8'] = V1.matrice(paires_tous)
    fonction['matrice_confusion_sans_D8'] = V1.matrice([(it['a'], it['b']) for i in ids for it in par_unite[i] if not est_d8(it)])
    par_decl = {}
    for i in ids:
        for it in par_unite[i]:
            d = lab_decl(it['decl'] | it['decl_b'])
            e = par_decl.setdefault(d, {'appariees': 0, 'non_appariees_1': 0, 'non_appariees_2': 0, 'fonction_accord': 0, 'total': 0})
            e['total'] += 1
            e['appariees'] += it['statut'] == 'appariee'
            e['non_appariees_1'] += it['statut'] == 'non_appariee_A'
            e['non_appariees_2'] += it['statut'] == 'non_appariee_B'
            e['fonction_accord'] += it['a'] == it['b']
    fonction['par_declencheur'] = {d: par_decl[d] for d in sorted(par_decl, key=lambda d: [int(x[1:]) for x in d.split('+')])}
    sens = {}
    for nom_s, fn in (('principal_declencheur_etendue', lambda a, b: items_v2(a, b)),
                      ('sans_mots_vides', lambda a, b: items_v2(a, b, mots_vides=True)),
                      ('seuil_jaccard_0.5', lambda a, b: items_v2(a, b, seuil_jaccard=Fraction(1, 2))),
                      ('etendue_seule_(alignement_v1)', items_v1_alignement)):
        pu = {i: fn(f1[i], f2[i]) for i in ids}
        m = mesure_fonction(pu, ids, avec_ic=False)
        sens[nom_s] = {**comptes(pu, ids), 'kappa_avec_D8': m['avec_D8']['ensembles_egaux']['kappa'], 'kappa_sans_D8': m['sans_D8']['ensembles_egaux']['kappa'],
                       'accord_brut_avec_D8': m['avec_D8']['ensembles_egaux']['accord_brut'], 'accord_brut_sans_D8': m['sans_D8']['ensembles_egaux']['accord_brut']}
    fonction['sensibilite_alignement'] = sens
    prec = [[(label_precision(it['ca']), label_precision(it['cb'])) for it in par_unite[i]
             if it['statut'] == 'appariee' and it['a'] == it['b'] and (label_precision(it['ca']) or label_precision(it['cb']))] for i in ids]
    fonction['precisions_paires_de_meme_fonction'] = {
        'note': "paires appariées de même ensemble de fonctions dont au moins un côté porte une précision ; étiquette = précisions par fonction (D9 : ordre du libellé) et précisions en alternative",
        **V1.mesure_kappa(prec, avec_ic=False)}
    fonction['seuil_protocole'] = {}
    for d8 in ('avec_D8', 'sans_D8'):
        m = fonction[d8]['ensembles_egaux']
        ic = m['ic95_bootstrap_unites']
        fonction['seuil_protocole'][d8] = {'seuil': V1.SEUIL_KAPPA, 'kappa': m['kappa'], 'ic95': [ic['bas'], ic['haut']],
                                           'atteint_estimation_ponctuelle': m['kappa'] is not None and m['kappa'] >= V1.SEUIL_KAPPA,
                                           'borne_basse_ic_au_dessus_du_seuil': ic['bas'] is not None and ic['bas'] >= V1.SEUIL_KAPPA}
    fonction['constructions_a_plusieurs_fonctions'] = [
        {'unite': nom[i], 'annotateur': ann, 'construction': c['id'], 'fonctions': c['fonctions']}
        for i in ids for ann, f in ((n1, f1[i]), (n2, f2[i])) for c in f['constructions'] if len(c['fonctions']) > 1]

    # ---- représentabilité, ambiguïté, confiance (comme v1)
    rep1 = [[(V1.classe_premiere(f1[i]), V1.classe_premiere(f2[i]))] for i in ids]
    repm = [[(V1.classes_multiensemble(f1[i]), V1.classes_multiensemble(f2[i]))] for i in ids]
    representabilite = {'premiere_lecture': V1.mesure_kappa(rep1), 'multiensemble_des_classes': V1.mesure_kappa(repm),
                        'matrice_confusion_premiere_lecture': V1.matrice([u[0] for u in rep1])}
    amb = [[(f1[i]['ambiguite'], f2[i]['ambiguite'])] for i in ids]
    ambiguite = {**V1.mesure_kappa(amb), 'matrice_confusion': V1.matrice([u[0] for u in amb], ['aucune', 'intrinseque']),
                 'unites_en_desaccord': [{'unite': nom[i], 'id': i, n1: f1[i]['ambiguite'], n2: f2[i]['ambiguite'],
                                          'lectures_1': len(f1[i]['lectures']), 'lectures_2': len(f2[i]['lectures'])}
                                         for i in ids if f1[i]['ambiguite'] != f2[i]['ambiguite']]}
    conf = [(f1[i]['confiance'], f2[i]['confiance']) for i in ids]
    ordre = ['haute', 'moyenne', 'basse']
    confiance = {'matrice_1_lignes_2_colonnes': V1.matrice(conf, ordre), 'accord_brut': sum(1 for x, y in conf if x == y) / len(conf),
                 'kappa': V1.kappa([x for x, _ in conf], [y for _, y in conf]),
                 '1_plus_confiant_que_2': sum(1 for x, y in conf if ordre.index(x) < ordre.index(y)),
                 '2_plus_confiant_que_1': sum(1 for x, y in conf if ordre.index(x) > ordre.index(y))}

    # ---- Φ
    phi = {'note': "Indicateur seulement (inclusion.pl non branché) : identité des formes normales, pas inclusion mutuelle. Normalisation v2 : voir 'normalisation'. "
                   "Une unité dont les formes (nr1 / schema_controle) diffèrent entre les deux annotateurs n'est pas comparable : comptée non identique.",
           'normalisation': "Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, "
                            "Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du "
                            "référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = "
                            "la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test "
                            "complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés."}
    res_phi = {}
    for nom_v, kw in (('sans_marque', {}), ('avec_marque', {'avec_marque': True}), ('nom_ensemble_trie_sans_marque', {'mode_nom': 'ensemble'})):
        r = {i: comparer_phi_v2(f1[i], f2[i], **kw) for i in ids}
        ident = [i for i in ids if r[i][0]]
        nc = [i for i in ids if r[i][1]]
        phi[nom_v] = {'unites_identiques': len(ident), 'sur': len(ids), 'part': len(ident) / len(ids), 'unites_formes_differentes_non_comparables': len(nc),
                      'part_parmi_comparables': len(ident) / (len(ids) - len(nc)) if len(ids) > len(nc) else None, 'liste_identiques': [nom[i] for i in ident]}
        res_phi[nom_v] = r
    r1 = {i: V1.comparer_phi(f1[i], f2[i], False) for i in ids}
    phi['sans_conversion_E7_(normalisation_v1)'] = {'unites_identiques': sum(1 for i in ids if r1[i][0]), 'sur': len(ids),
                                                    'part': sum(1 for i in ids if r1[i][0]) / len(ids),
                                                    'note': "témoin : la normalisation de la v1 appliquée aux fiches v2, sans la conversion E7"}

    # ---- désaccords
    strate = {}
    if cle:
        strate = {i: cle.get(tuple(nom[i].split('|'))) for i in ids}
    des = []
    for idx, i in enumerate(ids):
        base = {'unite': nom[i], 'id': i, 'strate': strate.get(i), f'commentaire_{n1}': V1.extrait(f1[i]['commentaire']), f'commentaire_{n2}': V1.extrait(f2[i]['commentaire'])}
        for it in par_unite[i]:
            if it['a'] != it['b']:
                if it['statut'] == 'appariee':
                    dim = 'fonction (%s)' % lab_decl(it['decl'])
                else:
                    dim = 'fonction (construction sans correspondante chez %s ; %s)' % (n2 if it['statut'] == 'non_appariee_A' else n1, lab_decl(it['decl'] | it['decl_b']))
                h_ = V1.harmoniser(it['a'], it['b'])
                des.append({**base, 'dimension': dim, 'est_D8': est_d8(it), f'valeur_{n1}': V1.desc_construction(it['ca']) if it['ca'] else V1.ABSENTE,
                            f'valeur_{n2}': V1.desc_construction(it['cb']) if it['cb'] else V1.ABSENTE, 'recouvrement_non_vide': h_[0] == h_[1]})
            elif it['statut'] == 'appariee' and label_precision(it['ca']) != label_precision(it['cb']):
                des.append({**base, 'dimension': 'precision (%s)' % it['a'], 'est_D8': est_d8(it), f'valeur_{n1}': label_precision(it['ca']) or '(aucune)',
                            f'valeur_{n2}': label_precision(it['cb']) or '(aucune)'})
        if rep1[idx][0][0] != rep1[idx][0][1]:
            des.append({**base, 'dimension': 'representabilite (1re lecture)', f'valeur_{n1}': V1.classe_premiere(f1[i]), f'valeur_{n2}': V1.classe_premiere(f2[i])})
        elif repm[idx][0][0] != repm[idx][0][1]:
            des.append({**base, 'dimension': 'representabilite (multiensemble seulement)', f'valeur_{n1}': V1.classes_multiensemble(f1[i]), f'valeur_{n2}': V1.classes_multiensemble(f2[i])})
        if f1[i]['ambiguite'] != f2[i]['ambiguite']:
            des.append({**base, 'dimension': 'ambiguite', f'valeur_{n1}': f1[i]['ambiguite'], f'valeur_{n2}': f2[i]['ambiguite']})
    des_phi = [{'unite': nom[i], 'id': i, 'strate': strate.get(i), f'valeur_{n1}': V1.resume_phi(f1[i]), f'valeur_{n2}': V1.resume_phi(f2[i]),
                'formes_differentes': res_phi['sans_marque'][i][1]} for i in ids if not res_phi['sans_marque'][i][0]]

    # ---- ventilation par strate
    ventil = None
    if cle:
        st = {}
        for i in ids:
            s = strate[i] or 'S?'
            e = st.setdefault(s, {'unites': [], 'n_unites': 0, 'fonction_constructions_accord': 0, 'fonction_constructions_total': 0, 'fonction_unites_accord': 0,
                                  'representabilite_accord': 0, 'ambiguite_accord': 0, 'phi_identique': 0, 'confiance_accord': 0})
            e['unites'].append(nom[i]); e['n_unites'] += 1
            its = par_unite[i]
            e['fonction_constructions_total'] += len(its)
            e['fonction_constructions_accord'] += sum(1 for it in its if it['a'] == it['b'])
            e['fonction_unites_accord'] += int(all(it['a'] == it['b'] for it in its))
            e['representabilite_accord'] += int(V1.classe_premiere(f1[i]) == V1.classe_premiere(f2[i]))
            e['ambiguite_accord'] += int(f1[i]['ambiguite'] == f2[i]['ambiguite'])
            e['phi_identique'] += int(res_phi['sans_marque'][i][0])
            e['confiance_accord'] += int(f1[i]['confiance'] == f2[i]['confiance'])
        dims = [d for d in des if d['dimension'].split(' ')[0] in ('fonction', 'representabilite', 'ambiguite')]
        for s, e in st.items():
            e['desaccords_fonction_representabilite_ambiguite'] = sum(1 for d in dims if (d['strate'] or 'S?') == s)
        tot = sum(e['desaccords_fonction_representabilite_ambiguite'] for e in st.values())
        for e in st.values():
            e['part_des_desaccords'] = e['desaccords_fonction_representabilite_ambiguite'] / tot if tot else None
        ordre_s = sorted(st, key=lambda s: (int(s[1:]) if s[1:].isdigit() else 999))
        ventil = {'strates': {s: st[s] for s in ordre_s},
                  'classement_par_desaccords': sorted(st, key=lambda s: (-st[s]['desaccords_fonction_representabilite_ambiguite'], s)),
                  'total_desaccords_fonction_representabilite_ambiguite': tot}

    res = {'annotateurs': [n1, n2], 'n_unites': len(ids), 'fonction': fonction, 'representabilite': representabilite, 'ambiguite': ambiguite,
           'lecture_phi': phi, 'confiance': confiance, 'ventilation_strates': ventil, 'desaccords': des, 'desaccords_phi': des_phi}
    if v1:
        res['comparaison_v1_v2'] = comparer_v1(res, f1, f2, ids, v1)
    return res


# ------------------------------------------------------------------------------------------------------ comparaison v1 / v2

def comparer_v1(res2, f1, f2, ids, v1):
    """Les 46 unités communes : le κ v1 est RECALCULÉ avec le script v1 (importé, non modifié) sur les fiches A et B restreintes aux mêmes
    unités (notation, langue). Les deux mesures portent sur des annotateurs différents (A, B contre C, D) et sur deux versions du guide :
    l'écart n'est pas l'effet isolé du guide."""
    fa, fb, cle_rows, controle = v1
    communes = sorted({cle_unite(f1[i]) for i in ids} & {'%s|%s' % (f['unite']['notation'], f['unite']['langue']) for f in fa})
    ka = lambda f: '%s|%s' % (f['unite']['notation'], f['unite']['langue'])
    sa = [f for f in fa if ka(f) in communes]
    sb = [f for f in fb if ka(f) in communes]
    cr = [r for r in cle_rows if '%s|%s' % (r['notation'], r['langue']) in communes]
    m1 = V1.mesurer(sa, sb, cr)
    # κ de la v2 sur les mêmes unités communes (si les fiches v2 couvrent d'autres unités)
    ids_c = [i for i in ids if cle_unite(f1[i]) in communes]
    pu2 = {i: items_v2(f1[i], f2[i]) for i in ids_c}
    m2 = mesure_fonction(pu2, ids_c)
    # fiches v1 sous l'alignement (déclencheur, étendue) : indicatif
    ia = {ka(f): f for f in sa}
    ib = {ka(f): f for f in sb}
    pu1d = {k: items_v2(ia[k], ib[k]) for k in communes}
    m1d = mesure_fonction(pu1d, communes)

    def pack(m):
        return {'kappa': m['kappa'], 'ic95': [m['ic95_bootstrap_unites']['bas'], m['ic95_bootstrap_unites']['haut']] if 'ic95_bootstrap_unites' in m else None,
                'accord_brut': m['accord_brut'], 'n_elements': m['n_elements']}
    # unités v2 : toutes identiques à ids_c si les deux jeux coïncident
    ph2 = {i: comparer_phi_v2(f1[i], f2[i]) for i in ids_c}
    out = {
        'avertissement': "Annotateurs différents (v1 : A, B ; v2 : C, D) et guide différent (v1 / v2) : les deux mesures ne sont pas appariées, leur différence n'est pas l'effet isolé du guide. "
                         "Les intervalles bootstrap portent sur les unités communes.",
        'n_unites_communes': len(communes), 'unites_v2_non_communes': sorted(cle_unite(f1[i]) for i in ids if cle_unite(f1[i]) not in communes),
        'controle_v1_48_unites': controle,
        'fonction': {
            'v1_alignement_etendue_seule_(A,B)': {**pack(m1['fonction']['strict_ensembles_egaux']),
                                                    'appariees': m1['fonction']['alignement']['appariees'], 'non_appariees_A': m1['fonction']['alignement']['non_appariees_A'],
                                                    'non_appariees_B': m1['fonction']['alignement']['non_appariees_B']},
            'v1_recouvrement_non_vide_(A,B)': pack(m1['fonction']['recouvrement_non_vide']),
            'v1_alignement_declencheur_etendue_avec_D8_(A,B)_indicatif': pack(m1d['avec_D8']['ensembles_egaux']),
            'v1_alignement_declencheur_etendue_sans_D8_(A,B)_indicatif': pack(m1d['sans_D8']['ensembles_egaux']),
            'v2_avec_D8_(C,D)': pack(m2['avec_D8']['ensembles_egaux']),
            'v2_sans_D8_(C,D)': pack(m2['sans_D8']['ensembles_egaux']),
            'v2_recouvrement_non_vide_avec_D8_(C,D)': pack(m2['avec_D8']['recouvrement_non_vide']),
        },
        'representabilite_premiere_lecture': {'v1': pack(m1['representabilite']['premiere_lecture']), 'v2': pack(V1.mesure_kappa(
            [[(V1.classe_premiere(f1[i]), V1.classe_premiere(f2[i]))] for i in ids_c]))},
        'ambiguite': {'v1': pack(m1['ambiguite']), 'v2': pack(V1.mesure_kappa([[(f1[i]['ambiguite'], f2[i]['ambiguite'])] for i in ids_c]))},
        'phi_identique': {'v1': m1['lecture_phi']['sans_marque']['unites_identiques'], 'v2': sum(1 for i in ids_c if ph2[i][0]), 'sur': len(communes)},
        'confiance_accord_brut': {'v1': m1['confiance']['accord_brut'], 'v2': sum(1 for i in ids_c if f1[i]['confiance'] == f2[i]['confiance']) / len(ids_c) if ids_c else None},
        'desaccords_v1_fonction_representabilite_ambiguite': len(m1['desaccords']),
        'desaccords_v2_fonction_representabilite_ambiguite': sum(1 for d in res2['desaccords'] if d['dimension'].split(' ')[0] in ('fonction', 'representabilite', 'ambiguite') and
                                                                  cle_unite_str(d) in communes),
    }
    return out


def cle_unite_str(d):
    return d['unite']


# ------------------------------------------------------------------------------------------------------------------------ rendu

def rendre_md_v2(res, meta):
    f3, pct, tab = V1.f3, V1.pct, V1.table_md
    n1, n2 = res['annotateurs']
    fo, rp, am, ph, cf = res['fonction'], res['representabilite'], res['ambiguite'], res['lecture_phi'], res['confiance']
    al = fo['alignement']
    o = ['# Accord entre annotateurs %s et %s, pilote du banc de compilation, guide v2 (PROTOCOLE_BANC.md, § 5)\n' % (n1, n2)]
    o.append('Mesure seule : aucune adjudication, aucune fiche modifiée. %d unités (unite.id). Script : `scripts/accord_pilote_v2.py`, graine %d, %d tirages bootstrap sur les unités. '
             'Unités exclues : %s. Empreintes des entrées : `resultats_accord_v2.json`.\n' % (res['n_unites'], V1.GRAINE, V1.N_BOOT, ', '.join(meta['exclues_presentes']) or 'aucune présente'))
    o.append('## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)\n')
    rows = []
    for d8, nm in (('avec_D8', 'avec D8'), ('sans_D8', 'sans D8')):
        s = fo['seuil_protocole'][d8]
        m = fo[d8]['ensembles_egaux']
        rows.append([nm, m['n_elements'], pct(m['accord_brut']), f3(s['kappa']), '[%s ; %s]' % (f3(s['ic95'][0]), f3(s['ic95'][1])),
                     'oui' if s['atteint_estimation_ponctuelle'] else 'NON', 'oui' if s['borne_basse_ic_au_dessus_du_seuil'] else 'non'])
    o.append(tab(['κ de la fonction (ensembles égaux)', 'éléments', 'accord brut', 'κ', 'IC 95 % (unités)', 'seuil atteint (estimation)', 'borne basse ≥ seuil'], rows))
    cv = res.get('comparaison_v1_v2')
    if cv:
        o.append('## Comparaison v1 / v2 sur les %d unités communes\n' % cv['n_unites_communes'])
        o.append('**%s**\n' % cv['avertissement'])
        rows = [[k, v['n_elements'], pct(v['accord_brut']), f3(v['kappa']), '[%s ; %s]' % (f3(v['ic95'][0]), f3(v['ic95'][1])) if v['ic95'] else ''] for k, v in cv['fonction'].items()]
        o.append(tab(['fonction', 'éléments', 'accord brut', 'κ', 'IC 95 %'], rows))
        o.append(tab(['dimension', 'v1 (A, B)', 'v2 (C, D)'], [
            ['représentabilité, κ (1re lecture)', f3(cv['representabilite_premiere_lecture']['v1']['kappa']), f3(cv['representabilite_premiere_lecture']['v2']['kappa'])],
            ['ambiguïté, κ', f3(cv['ambiguite']['v1']['kappa']), f3(cv['ambiguite']['v2']['kappa'])],
            ['ambiguïté, accord brut', pct(cv['ambiguite']['v1']['accord_brut']), pct(cv['ambiguite']['v2']['accord_brut'])],
            ['Φ identique (normalisation propre à chaque version)', '%d / %d' % (cv['phi_identique']['v1'], cv['phi_identique']['sur']), '%d / %d' % (cv['phi_identique']['v2'], cv['phi_identique']['sur'])],
            ['confiance, accord brut', pct(cv['confiance_accord_brut']['v1']), pct(cv['confiance_accord_brut']['v2'])],
            ['désaccords fonction/représentabilité/ambiguïté (nombre)', cv['desaccords_v1_fonction_representabilite_ambiguite'], cv['desaccords_v2_fonction_representabilite_ambiguite']]]))
        c = cv['controle_v1_48_unites']
        o.append('Contrôle : le κ v1 recalculé sur les 48 unités par le script v1 vaut %s (valeur publiée : %s ; %s).\n' % (f3(c['kappa_recalcule']), f3(c['kappa_publie']), c['verdict']))
        if cv['unites_v2_non_communes']:
            o.append('Unités v2 sans équivalent v1 : %s.\n' % ', '.join(cv['unites_v2_non_communes']))
    o.append('## 1. Fonction\n')
    o.append('Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».\n')
    o.append(tab(['', n1, n2], [['constructions', al['constructions_1'], al['constructions_2']], ['appariées', al['appariees'], al['appariees']],
                               ['non appariées', al['non_appariees_1'], al['non_appariees_2']]]))
    o.append('Parmi les %d appariées, %d ont des étendues identiques à la casse près.\n' % (al['appariees'], al['appariees_dont_etendues_identiques']))
    rows = []
    for d8, nd in (('avec_D8', 'avec D8'), ('sans_D8', 'sans D8')):
        for var, nv in (('ensembles_egaux', 'ensembles égaux'), ('recouvrement_non_vide', 'recouvrement non vide')):
            m = fo[d8][var]
            i = m['ic95_bootstrap_unites']
            rows.append([nd, nv, m['n_elements'], pct(m['accord_brut']), f3(m['kappa']), '[%s ; %s]' % (f3(i['bas']), f3(i['haut']))])
    o.append(tab(['D8', 'variante', 'éléments', 'accord brut', 'κ', 'IC 95 % (unités)'], rows))
    o.append('Par déclencheur (déclencheur lu sur la fonction) :\n')
    o.append(tab(['déclencheur', 'constructions (éléments)', 'appariées', 'non appariées ' + n1, 'non appariées ' + n2, 'accords de fonction'],
                 [[d, e['total'], e['appariees'], e['non_appariees_1'], e['non_appariees_2'], e['fonction_accord']] for d, e in fo['par_declencheur'].items()]))
    o.append('Matrice de confusion de la fonction, avec D8 (lignes %s, colonnes %s) ; `+` joint les fonctions d\'un `choix` :\n' % (n1, n2))
    o.append(V1.matrice_md(fo['matrice_confusion_avec_D8'], '%s \\ %s' % (n1, n2), court_idx=True))
    o.append('Sensibilité à l\'alignement (κ ensembles égaux, sans IC) :\n')
    o.append(tab(['alignement', 'appariées', 'non app. ' + n1, 'non app. ' + n2, 'κ avec D8', 'κ sans D8'],
                 [[k, s['appariees'], s['non_appariees_1'], s['non_appariees_2'], f3(s['kappa_avec_D8']), f3(s['kappa_sans_D8'])] for k, s in fo['sensibilite_alignement'].items()]))
    p = fo['precisions_paires_de_meme_fonction']
    o.append('Précisions (paires de même fonction dont un côté porte une précision) : %d paires, accord brut %s, κ %s.\n' % (p['n_elements'], pct(p.get('accord_brut')), f3(p.get('kappa'))))
    o.append('## 2. Représentabilité (trois classes)\n')
    o.append(tab(['variante', 'unités', 'accord brut', 'κ', 'IC 95 % (unités)'], [
        [n, m['n_unites'], pct(m['accord_brut']), f3(m['kappa']), '[%s ; %s]' % (f3(m['ic95_bootstrap_unites']['bas']), f3(m['ic95_bootstrap_unites']['haut']))]
        for n, m in (('classe de la première lecture', rp['premiere_lecture']), ('multiensemble des classes égal', rp['multiensemble_des_classes']))]))
    o.append(V1.matrice_md(rp['matrice_confusion_premiere_lecture']))
    o.append('## 3. Ambiguïté (aucune / intrinsèque)\n')
    o.append('κ = %s ; accord brut = %s (%d unités). Matrice (lignes %s, colonnes %s) :\n' % (f3(am['kappa']), pct(am['accord_brut']), am['n_unites'], n1, n2))
    o.append(V1.matrice_md(am['matrice_confusion']))
    o.append('Unités en désaccord : ' + ('; '.join('`%s` (%s %s, %d lect. ; %s %s, %d lect.)' % (d['unite'], n1, d[n1], d['lectures_1'], n2, d[n2], d['lectures_2']) for d in am['unites_en_desaccord']) or 'aucune') + '.\n')
    o.append('## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)\n')
    o.append(ph['normalisation'] + '\n')
    rows = [[nv, '%d / %d' % (ph[c]['unites_identiques'], ph[c]['sur']), pct(ph[c]['part']), ph[c].get('unites_formes_differentes_non_comparables', ''), pct(ph[c].get('part_parmi_comparables'))]
            for nv, c in (('sans marque (principal)', 'sans_marque'), ('avec marque difference/non_distinctif', 'avec_marque'), ('nom : ensemble trié de toutes les clés', 'nom_ensemble_trie_sans_marque'),
                          ('témoin : sans conversion E7 (normalisation v1)', 'sans_conversion_E7_(normalisation_v1)'))]
    o.append(tab(['variante', 'unités identiques', 'part', 'non comparables (formes différentes)', 'part parmi comparables'], rows))
    o.append('## 5. Confiance (lignes %s, colonnes %s)\n' % (n1, n2))
    o.append(V1.matrice_md(cf['matrice_1_lignes_2_colonnes']))
    o.append('Accord brut %s ; κ %s ; %s plus confiant : %d ; %s plus confiant : %d.\n' % (pct(cf['accord_brut']), f3(cf['kappa']), n1, cf['1_plus_confiant_que_2'], n2, cf['2_plus_confiant_que_1']))
    vs = res['ventilation_strates']
    if vs:
        o.append('## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)\n')
        rows = [[s, e['n_unites'], '%d/%d' % (e['fonction_constructions_accord'], e['fonction_constructions_total']), '%d/%d' % (e['fonction_unites_accord'], e['n_unites']),
                 '%d/%d' % (e['representabilite_accord'], e['n_unites']), '%d/%d' % (e['ambiguite_accord'], e['n_unites']), '%d/%d' % (e['phi_identique'], e['n_unites']),
                 '%d/%d' % (e['confiance_accord'], e['n_unites']), e['desaccords_fonction_representabilite_ambiguite']] for s, e in vs['strates'].items()]
        o.append(tab(['strate', 'unités', 'fonction (constructions)', 'fonction (unités sans désaccord)', 'représentabilité', 'ambiguïté', 'Φ identique', 'confiance', 'désaccords f/r/a'], rows))
        o.append('Désaccords (total %d) par strate : %s.\n' % (vs['total_desaccords_fonction_representabilite_ambiguite'],
                 ', '.join('%s (%d)' % (s, vs['strates'][s]['desaccords_fonction_representabilite_ambiguite']) for s in vs['classement_par_desaccords'] if vs['strates'][s]['desaccords_fonction_representabilite_ambiguite'])))
    o.append('## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)\n')
    o.append('Extraits des commentaires (%d signes au plus). `D8` : désaccord sur une construction D8.\n' % V1.EXTRAIT)
    g = collections.OrderedDict()
    for d in res['desaccords']:
        g.setdefault(d['unite'], []).append(d)
    for u, L in g.items():
        o.append('### `%s` (strate %s)\n' % (u, L[0]['strate'] or 'n.d.'))
        o.append('Commentaire %s : %s\n\nCommentaire %s : %s\n' % (n1, L[0]['commentaire_' + n1] or '(vide)', n2, L[0]['commentaire_' + n2] or '(vide)'))
        o.append(tab(['dimension', 'valeur ' + n1, 'valeur ' + n2], [[d['dimension'] + (' [D8]' if d.get('est_D8') else ''), d['valeur_' + n1], d['valeur_' + n2]] for d in L]))
    o.append('### Φ non identique (forme normale v2, sans marque)\n')
    o.append(tab(['unité', 'strate', n1, n2, 'formes différentes'], [[d['unite'], d['strate'] or 'n.d.', d['valeur_' + n1], d['valeur_' + n2], 'oui' if d['formes_differentes'] else 'non'] for d in res['desaccords_phi']]))
    return '\n'.join(o) + '\n'


# ----------------------------------------------------------------------------------------------------------------------- jouets

def ecrire_jouets(dir_ex, dest):
    """Duplique les fiches exemplaires en A et B jouets ; B porte des modifications CONNUES (liste dans le test)."""
    dest = pathlib.Path(dest)
    ex = {}
    for p in sorted(pathlib.Path(dir_ex).glob('*.json')):
        f = json.loads(p.read_text(encoding='utf-8'))
        ex[f['unite']['notation']] = f
    A, B = [], []
    for k in sorted(ex):
        a = copy.deepcopy(ex[k]); a['annotateur'] = 'A'
        b = copy.deepcopy(ex[k]); b['annotateur'] = 'B'
        A.append(a); B.append(b)
    Bi = {f['unite']['notation']: f for f in B}
    # T1 : même déclencheur (D1), autre fonction
    Bi['73C9']['constructions'][0]['fonctions'] = ['enumeration']
    # T2 : D4 -> D2 : deux constructions non appariées
    Bi['24C216']['constructions'][1]['fonctions'] = ['relation_personnages']
    # T3 : B ne relève pas le D8
    Bi['98B(HYPERIDES)68']['constructions'] = []
    # T4 : ambiguïté intrinsèque -> aucune ; une seule fonction ; une seule lecture
    b = Bi['11Q73213']; b['ambiguite'] = 'aucune'; b['lectures'] = b['lectures'][:1]; b['constructions'][0]['fonctions'] = ['enumeration']
    # T5 : classe de représentabilité différente
    Bi['71F2']['lectures'][0]['representabilite'] = {'classe': 'representable_equivalente', 'q_ref': 'type(X, judge)'}
    # T7 : Φ équivalent écrit autrement (E7) : le type, d'élément `type` devient attribut du référent ; nom en liste à une clé
    ph = Bi['11D3281']['lectures'][0]['phi']
    e1 = ph['elements'][0]; e2 = ph['elements'][1]
    assert e2['nature'] == 'type'
    e1['type'] = e2['type']; e1['nom'] = [e1['nom']]; ph['elements'] = [e1]
    # T9 / T10 : clés de nom
    def copie(k, nid):
        a = copy.deepcopy(ex[k]); a['unite']['id'] = nid; a['unite']['notation'] = nid; a['annotateur'] = 'A'
        a['lectures'][0]['phi']['elements'][0]['nom'] = ['HYPERIDES', 'HYPERIDE', 'HYPERIDEUS']
        b = copy.deepcopy(a); b['annotateur'] = 'B'
        return a, b
    a9, b9 = copie('98B(HYPERIDES)68', 'toy-alias')
    b9['lectures'][0]['phi']['elements'][0]['nom'] = ['HYPERIDES', 'HYPERIDEUS', 'HYPERIDE']      # alias dans un autre ordre : identique
    a10, b10 = copie('98B(HYPERIDES)68', 'toy-cle')
    b10['lectures'][0]['phi']['elements'][0]['nom'] = ['HYPERIDE', 'HYPERIDES', 'HYPERIDEUS']       # clé différente : différent (identique avec la variante « ensemble »)
    # T11 / E8 : D1 et D9 sur la même étendue, déclarés dans un ordre différent
    a11 = copy.deepcopy(ex['73C9']); a11['unite']['id'] = 'toy-e8'; a11['unite']['notation'] = 'toy-e8'; a11['annotateur'] = 'A'
    c1 = a11['constructions'][0]
    c2 = {'id': 'c2', 'fonctions': ['deux_points_aspects'], 'etendue': c1['etendue'], 'precisions': {'deux_points_aspects': ['aspect']}}
    a11['constructions'] = [c1, c2]
    b11 = copy.deepcopy(a11); b11['annotateur'] = 'B'
    b11['constructions'] = [dict(c2, id='c1'), dict(c1, id='c2')]
    A += [a9, a10, a11]; B += [b9, b10, b11]
    for d, L in (('A', A), ('B', B)):
        (dest / d).mkdir(parents=True, exist_ok=True)
        (dest / d / 'fiches.json').write_text(json.dumps(L, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


def verifier_jouets(res, f1, f2):
    """Les désaccords attendus, écrits d'après les modifications connues de ecrire_jouets (non d'après la sortie)."""
    n = 'A', 'B'
    dim = collections.defaultdict(list)
    for d in res['desaccords']:
        dim[d['dimension'].split(' ')[0]].append(d['unite'])
    # fonction : T1 (1), T2 (2 : D2 et D4 non appariées), T3 (1 : D8 non apparié), T4 (1 : {enumeration, coordination_entites} contre {enumeration}) ; E8 : 0
    assert sorted(dim['fonction']) == sorted(['73C9|en', '24C216|en', '24C216|en', '98B(HYPERIDES)68|fr', '11Q73213|en']), dim['fonction']
    ua = unites_kappa({i: items_v2(f1[i], f2[i]) for i in f1}, sorted(f1))
    tot = sum(len(u) for u in ua)
    ac = sum(1 for u in ua for x, y in u if x == y)
    assert tot - ac == 5, (tot, ac)
    # sans D8 : le désaccord D8 disparaît, il reste 4
    us = unites_kappa({i: items_v2(f1[i], f2[i]) for i in f1}, sorted(f1), sans_d8=True)
    assert sum(1 for u in us for x, y in u if x != y) == 4 and sum(len(u) for u in us) == tot - 3    # D8 : celui de 98B(HYPERIDES)68 et ceux des copies toy-alias, toy-cle
    # recouvrement non vide : T4 devient un accord, les autres non
    ur = unites_kappa({i: items_v2(f1[i], f2[i]) for i in f1}, sorted(f1), recouvrement=True)
    assert sum(1 for u in ur for x, y in u if x != y) == 4
    # E8 : la même unité, alignée par l'étendue seule (v1), donne deux désaccords ; par (déclencheur, étendue), aucun
    e8 = [i for i in f1 if f1[i]['unite']['notation'] == 'toy-e8'][0]
    assert all(it['a'] == it['b'] for it in items_v2(f1[e8], f2[e8])) and len(items_v2(f1[e8], f2[e8])) == 2
    assert sum(1 for it in items_v1_alignement(f1[e8], f2[e8]) if it['a'] != it['b']) == 2
    # représentabilité (71F2), ambiguïté (11Q73213)
    assert dim['representabilite'] == ['71F2|en', '11Q73213|en'] or sorted(dim['representabilite']) == ['11Q73213|en', '71F2|en'], dim['representabilite']
    assert dim['ambiguite'] == ['11Q73213|en']
    # Φ : non identiques = 11Q73213 (une lecture de moins) et toy-cle (clé différente) ; identiques : T7 (E7) et toy-alias
    non = sorted(d['unite'] for d in res['desaccords_phi'])
    assert non == ['11Q73213|en', 'toy-cle|fr'], non      # la copie garde la langue (fr) de 98B(HYPERIDES)68
    p = res['lecture_phi']
    assert p['sans_marque']['unites_identiques'] == res['n_unites'] - 2
    assert p['nom_ensemble_trie_sans_marque']['unites_identiques'] == res['n_unites'] - 1
    assert p['sans_conversion_E7_(normalisation_v1)']['unites_identiques'] == res['n_unites'] - 4      # + 11D3281 (type), toy-alias (ordre des alias)
    print('jouets : désaccords attendus mesurés (fonction 5 dont 1 D8, représentabilité 1, ambiguïté 1, Φ 2 ; E7 et E8 vérifiés)')


# ------------------------------------------------------------------------------------------------------------------------- main

def main(argv):
    global V1
    if argv[:1] == ['--jouets']:
        dossier, dest = argv[1], pathlib.Path(argv[2])
        ecrire_jouets(dossier, dest)
        f1 = indexer(V1.lire_json(dest / 'A' / 'fiches.json'), 'A')
        f2 = indexer(V1.lire_json(dest / 'B' / 'fiches.json'), 'B')
        res = mesurer_v2(f1, f2)
        verifier_jouets(res, f1, f2)
        return
    args, exclure, i = {}, [], 0
    while i < len(argv):
        if argv[i] == '--exclure':
            exclure.append(argv[i + 1])
        else:
            args[argv[i]] = argv[i + 1]
        i += 2
    for k in ('--fiches-1', '--fiches-2', '--sortie'):
        if k not in args:
            sys.exit(__doc__)
    if '--script-v1' in args:
        V1 = charger_v1(args['--script-v1'])
    exclues = exclure or EXCLUES_PAR_DEFAUT
    raw1, raw2 = V1.lire_json(args['--fiches-1']), V1.lire_json(args['--fiches-2'])
    presentes = sorted({cle_unite(f) for f in raw1 + raw2} & set(exclues))
    f1 = indexer([f for f in raw1 if cle_unite(f) not in exclues], '--fiches-1')
    f2 = indexer([f for f in raw2 if cle_unite(f) not in exclues], '--fiches-2')
    cle_rows, cle = None, None
    if '--cle' in args:
        with open(args['--cle'], encoding='utf-8', newline='') as fh:
            cle_rows = list(csv.DictReader(fh, delimiter='\t'))
        cle = {(r['notation'], r['langue']): r['strate_tirage'] for r in cle_rows}
        ids_cle = {r['id']: (r['notation'], r['langue']) for r in cle_rows}
        incoh = sorted(i for i, f in f1.items() if i in ids_cle and ids_cle[i] != (f['unite']['notation'], f['unite']['langue']))
        assert not incoh, 'unite.id incohérent avec la clé : %s' % incoh
    v1 = None
    meta_entrees = {'fiches_1': V1.sha256_fichier(args['--fiches-1']), 'fiches_2': V1.sha256_fichier(args['--fiches-2'])}
    if '--v1-a' in args:
        assert cle_rows is not None, '--v1-a exige --cle'
        fa, fb = V1.lire_json(args['--v1-a']), V1.lire_json(args['--v1-b'])
        # contrôle : le κ v1 recalculé sur les 48 unités par le script v1 doit être la valeur publiée
        m48 = V1.mesurer(fa, fb, cle_rows)
        ctrl = {'kappa_recalcule': m48['fonction']['strict_ensembles_egaux']['kappa'], 'kappa_publie': None, 'verdict': 'non comparé (--resultats-v1 absent)'}
        if '--resultats-v1' in args:
            pub = V1.lire_json(args['--resultats-v1'])['fonction']['strict_ensembles_egaux']['kappa']
            ctrl['kappa_publie'] = pub
            assert abs(pub - ctrl['kappa_recalcule']) < 1e-12, 'le κ v1 recalculé diffère du publié'
            ctrl['verdict'] = 'identiques'
            meta_entrees['resultats_v1'] = V1.sha256_fichier(args['--resultats-v1'])
        v1 = (fa, fb, cle_rows, ctrl)
        meta_entrees.update({'fiches_v1_A': V1.sha256_fichier(args['--v1-a']), 'fiches_v1_B': V1.sha256_fichier(args['--v1-b'])})
    if cle_rows is not None:
        meta_entrees['cle_pilote.tsv'] = V1.sha256_fichier(args['--cle'])
    if v1:
        v1 = (v1[0], v1[1], v1[2], v1[3])
        v1 = ([f for f in v1[0] if cle_unite(f) not in exclues], [f for f in v1[1] if cle_unite(f) not in exclues], v1[2], v1[3])
        cle_unite_v1 = lambda f: '%s|%s' % (f['unite']['notation'], f['unite']['langue'])
    res = mesurer_v2(f1, f2, cle, v1)
    meta = {'n_unites': res['n_unites'], 'graine_bootstrap': V1.GRAINE, 'tirages_bootstrap': V1.N_BOOT, 'entrees_sha256': meta_entrees,
            'exclues': exclues, 'exclues_presentes': presentes, 'protocole': 'PROTOCOLE_BANC.md § 5 ; CHANGEMENTS_V2.md § 8 (E5, E7, E8)'}
    sortie = pathlib.Path(args['--sortie'])
    sortie.mkdir(parents=True, exist_ok=True)
    (sortie / 'resultats_accord_v2.json').write_text(json.dumps({'meta': meta, **res}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    (sortie / 'RESULTATS_ACCORD_V2.md').write_text(rendre_md_v2(res, meta), encoding='utf-8')
    lignes = []
    for chemin in (sortie / 'RESULTATS_ACCORD_V2.md', sortie / 'resultats_accord_v2.json', pathlib.Path(__file__).resolve()):
        lignes.append('%s  %s' % (V1.sha256_fichier(chemin), ('scripts/' + chemin.name) if chemin.name.endswith('.py') else chemin.name))
    (sortie / 'SHA256SUMS.txt').write_text('\n'.join(sorted(lignes, key=lambda l: l.split('  ')[1])) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main(sys.argv[1:])
