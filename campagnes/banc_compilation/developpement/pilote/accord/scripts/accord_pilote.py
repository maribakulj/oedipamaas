"""Accord entre les annotateurs A et B du pilote du banc de compilation (PROTOCOLE_BANC.md, § 5).

    python3 -I accord_pilote.py --fiches-a FICHES_A.json --fiches-b FICHES_B.json --cle CLE_PILOTE.tsv --sortie DOSSIER
    python3 -I accord_pilote.py --autotest

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python de mesure statistique hors du moteur, non distribué avec lui
(même statut que les estimateurs des campagnes précédentes, p. ex. lexicalisation_fr_1412/qualification_couples/scripts/04_estimateur.py,
dont la fonction kappa est reprise). Bibliothèque standard seulement.

C'est une MESURE : aucune adjudication, aucune fiche modifiée. La clé du pilote ne sert qu'à la ventilation par strate de tirage.
Sorties (dans DOSSIER) : resultats_accord.json, RESULTATS_ACCORD.md, SHA256SUMS.txt. Déterministe : pas d'horodatage, graine fixe.

Règles citées (PROTOCOLE_BANC.md) :
  § 5  « sur la fonction : κ de Cohen (nominal) » ; « sur la représentabilité (trois classes) et sur l'ambiguïté (binaire) : κ » ;
       « sur la lecture : la part des unités où Φ_A et Φ_B sont mutuellement incluses [...] » (ici : indicateur d'identité normalisée,
       puisque inclusion.pl n'est pas branché pour le pilote) ; « Seuil proposé : κ ≥ 0,70 sur la fonction ».
  § 4  le contenu d'une fiche (constructions, étendue, Φ, représentabilité, ambiguïté, confiance, commentaire).
  fiche.schema.json / GUIDE_ANNOTATION.md § 3 : une construction a une fonction, ou plusieurs si l'unité est ambiguë sur ce point
       (champ `choix` des lectures) ; l'étendue est une sous-chaîne exacte du libellé.
"""
import sys, json, re, math, random, hashlib, pathlib, itertools, collections, csv
from fractions import Fraction

GRAINE = 1412
N_BOOT = 2000
SEUIL_KAPPA = 0.70
ABSENTE = 'absente'
MOTS_VIDES = frozenset('a an the of and or in to le la les l d de du des un une et ou en à au aux'.split())
EXTRAIT = 140


# ----------------------------------------------------------------------------------------------------------------- statistiques

def kappa(a, b):
    """κ de Cohen sur deux listes parallèles d'étiquettes (repris de 04_estimateur.py). None si l'accord attendu vaut 1."""
    n = len(a)
    assert n == len(b) and n > 0
    po = sum(1 for x, y in zip(a, b) if x == y) / n
    ca, cb = collections.Counter(a), collections.Counter(b)
    pe = sum(ca[k] * cb.get(k, 0) for k in ca) / (n * n)
    return None if pe == 1 else (po - pe) / (1 - pe)


def quantile(vals, q):
    v = sorted(vals)
    pos = q * (len(v) - 1)
    lo = int(math.floor(pos))
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def bootstrap_kappa(unites, graine=GRAINE, n_boot=N_BOOT):
    """unites : liste (une entrée par unité) de listes de couples (étiquette A, étiquette B).
    Rééchantillonnage des UNITÉS avec remise ; intervalle à 95 % par percentiles (2,5 % ; 97,5 %). Tirages à κ indéfini écartés et comptés."""
    rng = random.Random(graine)
    n = len(unites)
    vals, ecartes = [], 0
    for _ in range(n_boot):
        a, b = [], []
        for _ in range(n):
            for x, y in unites[rng.randrange(n)]:
                a.append(x)
                b.append(y)
        k = kappa(a, b) if a else None
        if k is None:
            ecartes += 1
        else:
            vals.append(k)
    if not vals:
        return {'bas': None, 'haut': None, 'tirages': n_boot, 'tirages_ecartes_kappa_indefini': ecartes}
    return {'bas': quantile(vals, 0.025), 'haut': quantile(vals, 0.975), 'tirages': n_boot, 'tirages_ecartes_kappa_indefini': ecartes}


def mesure_kappa(unites, avec_ic=True):
    """unites : liste de listes de couples. Retourne κ, accord brut, effectifs, matrice de confusion et intervalle."""
    a = [x for u in unites for x, _ in u]
    b = [y for u in unites for _, y in u]
    out = {'n_elements': len(a), 'n_unites': len(unites)}
    if not a:
        out.update({'kappa': None, 'accord_brut': None})
        return out
    out['accord_brut'] = sum(1 for x, y in zip(a, b) if x == y) / len(a)
    out['kappa'] = kappa(a, b)
    if avec_ic:
        out['ic95_bootstrap_unites'] = bootstrap_kappa(unites)
    return out


def matrice(paires, etiquettes=None):
    labs = sorted(set(x for x, _ in paires) | set(y for _, y in paires)) if etiquettes is None else list(etiquettes)
    m = {x: {y: 0 for y in labs} for x in labs}
    for x, y in paires:
        m[x][y] += 1
    return {'etiquettes': labs, 'lignes_A_colonnes_B': m}


# ------------------------------------------------------------------------------------------------------------------- alignement

def mots(s, mots_vides=False):
    t = [w for w in re.findall(r'[^\W_]+', s.lower())]
    if mots_vides:
        t = [w for w in t if w not in MOTS_VIDES]
    return frozenset(t)


def aligner(cA, cB, objectif='recouvrement', seuil_jaccard=None, mots_vides=False, departage_fonction=False):
    """Appariement un-à-un des constructions de A et de B par leur étendue (« recouvrement maximal de mots »).
    Une paire est admissible si les deux étendues partagent au moins un mot (et, si seuil_jaccard, si Jaccard >= seuil).
    On choisit, par énumération exhaustive des appariements partiels (au plus quelques constructions par fiche), celui qui maximise :
      objectif 'recouvrement' : (somme des mots communs, somme des Jaccard) ; objectif 'jaccard' : (somme des Jaccard, somme des mots communs).
    Égalité restante : l'appariement qui apparie le plus de constructions, puis le plus petit (indices de A croissants, puis de B).
    Variante de sensibilité departage_fonction=True (borne optimiste, jamais le principal) : avant ces égalités, on préfère l'appariement
    qui réunit le plus de constructions de même ensemble de fonctions.
    Retourne une liste de (i, j) et les listes des indices non appariés."""
    tA = [mots(c['etendue'], mots_vides) for c in cA]
    tB = [mots(c['etendue'], mots_vides) for c in cB]
    adm = {}
    for i, x in enumerate(tA):
        for j, y in enumerate(tB):
            inter = len(x & y)
            union = len(x | y)
            jac = Fraction(inter, union) if union else Fraction(0)
            if inter >= 1 and (seuil_jaccard is None or jac >= seuil_jaccard):
                adm[(i, j)] = (inter, jac)
    meilleur = [None, None]

    def cle(paires):
        s_int = sum(adm[p][0] for p in paires)
        s_jac = sum(adm[p][1] for p in paires)
        prim = (s_int, s_jac) if objectif == 'recouvrement' else (s_jac, s_int)
        egales = sum(1 for i, j in paires if etiquette(cA[i]) == etiquette(cB[j])) if departage_fonction else 0
        return (prim, egales, len(paires), tuple(-i for i, _ in paires), tuple(-j for _, j in paires))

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


def etiquette(c):
    return '+'.join(sorted(c['fonctions']))


def construire_items(fA, fB, **opts):
    """Pour chaque unité : la liste des items de fonction. Un item = dict(statut, a, b, ca, cb) ;
    a, b = étiquettes (ensemble de fonctions joint par « + », ou « absente »)."""
    paires, nonA, nonB, adm = aligner(fA['constructions'], fB['constructions'], **opts)
    items = []
    for i, j in paires:
        ca, cb = fA['constructions'][i], fB['constructions'][j]
        items.append({'statut': 'appariee', 'a': etiquette(ca), 'b': etiquette(cb), 'ca': ca, 'cb': cb,
                      'recouvrement_mots': adm[(i, j)][0]})
    for i in nonA:
        ca = fA['constructions'][i]
        items.append({'statut': 'non_appariee_A', 'a': etiquette(ca), 'b': ABSENTE, 'ca': ca, 'cb': None})
    for j in nonB:
        cb = fB['constructions'][j]
        items.append({'statut': 'non_appariee_B', 'a': ABSENTE, 'b': etiquette(cb), 'ca': None, 'cb': cb})
    return items


def harmoniser(a, b):
    """Variante « recouvrement non vide » : si les deux ensembles de fonctions se recoupent sans être égaux, les deux étiquettes sont
    remplacées par la plus petite (ordre alphabétique) fonction de l'intersection, pour que κ traite ce couple comme un accord."""
    if a == b or a == ABSENTE or b == ABSENTE:
        return a, b
    inter = set(a.split('+')) & set(b.split('+'))
    if inter:
        m = sorted(inter)[0]
        return m, m
    return a, b


# --------------------------------------------------------------------------------------------------------- normalisation de Φ

REFS_SCHEMA = ('evenement', 'participant', 'de', 'vers', 'porte_sur', 'symbole', 'symbolise', 'entre', 'sujets', 'aspect', 'portee', 'classe')
IGNORES_ELEMENT = ('id', 'mots', 'herite')


def h(x):
    return hashlib.sha256(json.dumps(x, sort_keys=True, ensure_ascii=False).encode('utf-8')).hexdigest()[:16]


def norm_type(t):
    """type_lex : les unions et conjonctions sont commutatives (listes triées)."""
    if isinstance(t, dict):
        for k in ('union', 'conjonction'):
            if k in t:
                return {k: sorted((json.dumps(norm_type(x), sort_keys=True) for x in t[k]))}
    return t


def forme_normale_schema(phi, avec_marque=False):
    """Φ schema_controle -> forme normale. Les identifiants e1, e2, ... sont renommés canoniquement : la couleur d'un élément est
    l'empreinte de ses attributs propres (hors id, mots, herite, et marque sauf avec_marque) et, par raffinement itératif (de type
    Weisfeiler-Lehman), des couleurs des éléments qu'il référence (champ par champ ; les listes de références sont des ensembles).
    La forme normale est la liste TRIÉE des couleurs finales (tri des atomes) et les disjonctions (branches triées)."""
    els = {e['id']: e for e in phi['elements']}
    ign = set(IGNORES_ELEMENT) | ({'marque'} if not avec_marque else set())
    propre, refs = {}, {}
    for i, e in els.items():
        p = {k: (norm_type(v) if k in ('type', 'predicat', 'relation', 'propriete', 'genre') else v) for k, v in e.items() if k not in ign and k not in REFS_SCHEMA}
        propre[i] = h(p)
        refs[i] = {k: e[k] for k in REFS_SCHEMA if k in e}
    col = dict(propre)
    for _ in range(len(els) + 1):
        nouv = {}
        for i in els:
            r = {}
            for k, v in refs[i].items():
                if isinstance(v, list):
                    r[k] = sorted(col.get(x, 'DANGLING') for x in v)
                else:
                    r[k] = col.get(v, 'DANGLING')
            nouv[i] = h([propre[i], r])
        col = nouv
    disj = sorted(sorted(sorted(col.get(x, 'DANGLING') for x in br) for br in d['branches']) for d in phi.get('disjonctions', []))
    return {'elements': sorted(col.values()), 'disjonctions': disj}


def _nv(x):
    """Nom de variable d'un argument : « ?x » -> « x » (les déclarations de variables s'écrivent sans « ? »)."""
    return x[1:] if x.startswith('?') else x


def _atome_sig(a, couleur, avec_marque, soi=None):
    d = {k: v for k, v in a.items() if k not in ('args', 'mots', 'herite') and (avec_marque or k != 'marque')}
    if 'type' in d:
        d['type'] = norm_type(d['type'])
    args = [('SOI' if _nv(x) == soi else couleur.get(_nv(x), 'LIBRE:' + x)) for x in a['args']]
    return h([d, args])


def _collecter(f, atomes, decl):
    """Parcourt une formule nr1 : liste tous les atomes, toutes les déclarations de variables (nom -> sorte)."""
    if 'pred' in f:
        atomes.append(f)
    elif 'et' in f or 'ou' in f:
        for g in f.get('et', f.get('ou')):
            _collecter(g, atomes, decl)
    elif 'non' in f:
        _collecter(f['non'], atomes, decl)
    elif 'existe' in f:
        for v, s in f['existe']['variables']:
            decl[v] = s
        _collecter(f['existe']['corps'], atomes, decl)
    elif 'compte' in f:
        c = f['compte']
        decl[c['variable'][0]] = c['variable'][1]
        for a in c['restriction']:
            atomes.append(a)
        if 'portee' in c:
            _collecter(c['portee'], atomes, decl)


def forme_normale_nr1(phi, avec_marque=False):
    """Φ nr1 -> forme normale. Les variables sont renommées canoniquement par leur couleur (sorte déclarée puis raffinement par les atomes
    où elles apparaissent) ; et/ou sont commutatifs (enfants triés) ; la formule est sérialisée avec les couleurs à la place des noms."""
    atomes, decl = [], {}
    for v, s in phi['variables']:
        decl[v] = s
    _collecter(phi['formule'], atomes, decl)
    col = {v: h(['sorte', s]) for v, s in decl.items()}
    for _ in range(len(decl) + 1):
        nouv = {}
        for v in decl:
            ctx = sorted(_atome_sig(a, col, avec_marque, soi=v) for a in atomes if v in [_nv(x) for x in a['args']])
            nouv[v] = h([col[v], ctx])
        col = nouv

    def canon(f):
        if 'pred' in f:
            return {'atome': _atome_sig(f, col, avec_marque)}
        if 'et' in f:
            return {'et': sorted((canon(g) for g in f['et']), key=lambda x: json.dumps(x, sort_keys=True))}
        if 'ou' in f:
            return {'ou': sorted((canon(g) for g in f['ou']), key=lambda x: json.dumps(x, sort_keys=True))}
        if 'non' in f:
            d = {'non': canon(f['non'])}
            if avec_marque:
                d['marque'] = f.get('marque')
            return d
        if 'existe' in f:
            return {'existe': sorted(col[v] for v, _ in f['existe']['variables']), 'corps': canon(f['existe']['corps'])}
        if 'compte' in f:
            c = f['compte']
            d = {'compte': {'quant': c['quant'], 'n': c.get('n'), 'variable': col[c['variable'][0]],
                            'restriction': sorted(_atome_sig(a, col, avec_marque) for a in c['restriction']),
                            'membres': sorted(col.get(_nv(x), 'LIBRE:' + x) for x in c.get('membres', []))}}
            if 'portee' in c:
                d['portee'] = canon(c['portee'])
            if avec_marque:
                d['marque'] = f.get('marque')
            return d
        raise ValueError('formule nr1 inconnue : %r' % (f,))

    return {'variables': sorted(col[v] for v, _ in phi['variables']), 'formule': canon(phi['formule'])}


def forme_normale(lecture, avec_marque=False):
    phi = lecture['phi']
    if phi['forme'] == 'schema_controle':
        return ('schema_controle', h(forme_normale_schema(phi, avec_marque)))
    if phi['forme'] == 'nr1':
        return ('nr1', h(forme_normale_nr1(phi, avec_marque)))
    raise ValueError('forme de Φ inconnue : %s' % phi['forme'])


def nb_elements(lecture):
    phi = lecture['phi']
    if phi['forme'] == 'schema_controle':
        return len(phi['elements'])
    atomes, decl = [], {}
    _collecter(phi['formule'], atomes, decl)
    return len(atomes)


def comparer_phi(fA, fB, avec_marque):
    """Φ identiques si les listes triées des formes normales de TOUTES les lectures (forme comprise) sont égales."""
    na = sorted(forme_normale(l, avec_marque) for l in fA['lectures'])
    nb = sorted(forme_normale(l, avec_marque) for l in fB['lectures'])
    formesA = sorted({f for f, _ in na})
    formesB = sorted({f for f, _ in nb})
    return na == nb, formesA != formesB


# ----------------------------------------------------------------------------------------------------------------- dimensions

def classe_premiere(f):
    return f['lectures'][0]['representabilite']['classe']


def classes_multiensemble(f):
    return '|'.join(sorted(l['representabilite']['classe'] for l in f['lectures']))


def extrait(s):
    s = ' '.join(s.split())
    return s if len(s) <= EXTRAIT else s[:EXTRAIT].rstrip() + '…'


def court(s, n=60):
    s = ' '.join(s.split())
    return s if len(s) <= n else s[:n].rstrip() + '…'


def desc_construction(c):
    return '%s [%s] « %s »' % (c['id'], '+'.join(c['fonctions']), court(c['etendue']))


def resume_phi(f):
    return '%s ; %d lecture(s) ; %s éléments/atomes' % ('/'.join(sorted({l['phi']['forme'] for l in f['lectures']})), len(f['lectures']),
                                                      '+'.join(str(nb_elements(l)) for l in f['lectures']))


def lire_json(chemin):
    with open(chemin, encoding='utf-8') as fh:
        return json.load(fh)


def sha256_fichier(chemin):
    return hashlib.sha256(pathlib.Path(chemin).read_bytes()).hexdigest()


def mesurer(fichesA, fichesB, cle):
    cA = {(f['unite']['notation'], f['unite']['langue']): f for f in fichesA}
    cB = {(f['unite']['notation'], f['unite']['langue']): f for f in fichesB}
    assert len(cA) == len(fichesA) and len(cB) == len(fichesB), 'unité en double'
    assert set(cA) == set(cB), 'les deux jeux de fiches ne portent pas sur les mêmes unités'
    strate = {(r['notation'], r['langue']): r['strate_tirage'] for r in cle}
    assert set(strate) == set(cA), 'la clé ne couvre pas les mêmes unités'
    cles = sorted(cA)

    # ---- 1. fonction
    def passe_fonction(**opts):
        par_unite = {k: construire_items(cA[k], cB[k], **opts) for k in cles}
        return par_unite

    princ = passe_fonction()
    nb = collections.Counter(it['statut'] for k in cles for it in princ[k])
    strict = [[(it['a'], it['b']) for it in princ[k]] for k in cles]
    recouv = [[harmoniser(it['a'], it['b']) for it in princ[k]] for k in cles]
    appariees_seules = [[(it['a'], it['b']) for it in princ[k] if it['statut'] == 'appariee'] for k in cles]
    fonction = {
        'alignement': {
            'methode': "appariement un-à-un des constructions de A et de B par leur étendue : mots = suites de lettres/chiffres en minuscules ; "
                       "paire admissible si au moins un mot commun ; choix de l'appariement maximisant le nombre total de mots communs, "
                       "puis la somme des Jaccard ; égalités : plus d'appariées, puis indices croissants",
            'appariees': nb['appariee'], 'non_appariees_A': nb['non_appariee_A'], 'non_appariees_B': nb['non_appariee_B'],
            'constructions_A': sum(len(cA[k]['constructions']) for k in cles), 'constructions_B': sum(len(cB[k]['constructions']) for k in cles),
            'appariees_dont_etendues_identiques': sum(1 for k in cles for it in princ[k] if it['statut'] == 'appariee' and
                                                       ' '.join(it['ca']['etendue'].lower().split()) == ' '.join(it['cb']['etendue'].lower().split())),
            'appariees_dont_mots_communs_tous_vides': sum(1 for k in cles for it in princ[k] if it['statut'] == 'appariee' and
                                                           not (mots(it['ca']['etendue'], True) & mots(it['cb']['etendue'], True))),
        },
        'strict_ensembles_egaux': mesure_kappa(strict),
        'recouvrement_non_vide': mesure_kappa(recouv),
        'appariees_seulement_ensembles_egaux': mesure_kappa([u for u in appariees_seules if u] if any(appariees_seules) else [], avec_ic=False),
        'matrice_confusion_strict': matrice([p for u in strict for p in u]),
        'accords_strict': sum(1 for u in strict for x, y in u if x == y),
        'accords_recouvrement_non_vide': sum(1 for u in recouv for x, y in u if x == y),
        'constructions_a_plusieurs_fonctions': [
            {'unite': '%s|%s' % k, 'annotateur': ann, 'construction': c['id'], 'fonctions': c['fonctions']}
            for k in cles for ann, f in (('A', cA[k]), ('B', cB[k])) for c in f['constructions'] if len(c['fonctions']) > 1],
    }
    # sensibilité de l'alignement (κ sans intervalle)
    sens = {}
    for nom, opts in (('principal', {}), ('objectif_jaccard', {'objectif': 'jaccard'}), ('sans_mots_vides', {'mots_vides': True}),
                      ('departage_par_fonction_(borne_optimiste)', {'departage_fonction': True}), ('seuil_jaccard_0.3', {'seuil_jaccard': Fraction(3, 10)}), ('seuil_jaccard_0.5', {'seuil_jaccard': Fraction(1, 2)})):
        p = passe_fonction(**opts)
        c = collections.Counter(it['statut'] for k in cles for it in p[k])
        m1 = mesure_kappa([[(it['a'], it['b']) for it in p[k]] for k in cles], avec_ic=False)
        m2 = mesure_kappa([[harmoniser(it['a'], it['b']) for it in p[k]] for k in cles], avec_ic=False)
        sens[nom] = {'appariees': c['appariee'], 'non_appariees_A': c['non_appariee_A'], 'non_appariees_B': c['non_appariee_B'],
                     'kappa_strict': m1['kappa'], 'accord_brut_strict': m1['accord_brut'],
                     'kappa_recouvrement_non_vide': m2['kappa'], 'accord_brut_recouvrement_non_vide': m2['accord_brut']}
    fonction['sensibilite_alignement'] = sens

    # ---- 2. représentabilité
    rep1 = [[(classe_premiere(cA[k]), classe_premiere(cB[k]))] for k in cles]
    repm = [[(classes_multiensemble(cA[k]), classes_multiensemble(cB[k]))] for k in cles]
    representabilite = {
        'premiere_lecture': mesure_kappa(rep1),
        'multiensemble_des_classes': mesure_kappa(repm),
        'matrice_confusion_premiere_lecture': matrice([u[0] for u in rep1]),
        'matrice_confusion_multiensemble': matrice([u[0] for u in repm]),
    }

    # ---- 3. ambiguïté
    amb = [[(cA[k]['ambiguite'], cB[k]['ambiguite'])] for k in cles]
    ambiguite = {
        **mesure_kappa(amb),
        'matrice_confusion': matrice([u[0] for u in amb], ['aucune', 'intrinseque']),
        'unites_en_desaccord': [{'unite': '%s|%s' % k, 'A': cA[k]['ambiguite'], 'B': cB[k]['ambiguite'],
                                 'lectures_A': len(cA[k]['lectures']), 'lectures_B': len(cB[k]['lectures'])}
                                for k in cles if cA[k]['ambiguite'] != cB[k]['ambiguite']],
    }

    # ---- 4. Φ
    phi = {'note': "Indicateur seulement : inclusion.pl n'est pas branché pour le pilote ; ce n'est pas l'inclusion mutuelle du § 5 mais l'identité "
                   "des formes normales. Normalisation : voir 'normalisation'. Une unité dont les formes (nr1 / schema_controle) diffèrent entre A et B n'est "
                   "pas comparable : comptée non identique.",
           'normalisation': "schema_controle : identifiants e1.. renommés canoniquement par raffinement itératif d'empreintes (type Weisfeiler-Lehman) sur "
                            "les attributs propres et les éléments référencés ; mots, herite et id ignorés ; listes de références prises comme ensembles ; "
                            "formes normales = liste triée des empreintes, disjonctions triées. nr1 : variables renommées par empreinte (sorte puis atomes "
                            "où elles figurent) ; et/ou commutatifs, enfants triés. Variante 'avec marque' : difference/non_distinctif comparés aussi. "
                            "Φ d'une unité = liste triée des formes normales de toutes ses lectures. Limite : le raffinement n'est pas un test complet "
                            "d'isomorphisme de graphes (suffisant pour des graphes de cette taille, non prouvé).",
           }
    detail_phi = {}
    for nom, am in (('sans_marque', False), ('avec_marque', True)):
        res = {k: comparer_phi(cA[k], cB[k], am) for k in cles}
        ident = [k for k in cles if res[k][0]]
        noncomp = [k for k in cles if res[k][1]]
        phi[nom] = {'unites_identiques': len(ident), 'sur': len(cles), 'part': len(ident) / len(cles),
                    'unites_formes_differentes_non_comparables': len(noncomp),
                    'part_parmi_comparables': (len(ident) / (len(cles) - len(noncomp))) if len(cles) > len(noncomp) else None,
                    'liste_identiques': ['%s|%s' % k for k in ident]}
        detail_phi[nom] = res
    # première lecture seule (variante)
    p1 = [k for k in cles if forme_normale(cA[k]['lectures'][0]) == forme_normale(cB[k]['lectures'][0])]
    phi['premiere_lecture_seule_sans_marque'] = {'unites_identiques': len(p1), 'sur': len(cles), 'part': len(p1) / len(cles)}

    # ---- 5. confiance
    conf = [(cA[k]['confiance'], cB[k]['confiance']) for k in cles]
    ordre = ['haute', 'moyenne', 'basse']
    confiance = {'matrice_A_lignes_B_colonnes': matrice(conf, ordre), 'accord_brut': sum(1 for x, y in conf if x == y) / len(conf),
                 'kappa': kappa([x for x, _ in conf], [y for _, y in conf]),
                 'A_plus_confiant_que_B': sum(1 for x, y in conf if ordre.index(x) < ordre.index(y)),
                 'B_plus_confiant_que_A': sum(1 for x, y in conf if ordre.index(x) > ordre.index(y))}

    # ---- 7. liste des désaccords (avant 6, qui s'en sert)
    des = []
    for k in cles:
        u = '%s|%s' % k
        base = {'unite': u, 'strate': strate[k], 'commentaire_A': extrait(cA[k]['commentaire']), 'commentaire_B': extrait(cB[k]['commentaire'])}
        for it in princ[k]:
            if it['a'] != it['b']:
                dim = 'fonction' if it['statut'] == 'appariee' else 'fonction (construction %s)' % ('sans correspondante chez B' if it['statut'] == 'non_appariee_A' else 'sans correspondante chez A')
                vA = desc_construction(it['ca']) if it['ca'] else ABSENTE
                vB = desc_construction(it['cb']) if it['cb'] else ABSENTE
                des.append({**base, 'dimension': dim, 'valeur_A': vA, 'valeur_B': vB,
                            'recouvrement_non_vide': harmoniser(it['a'], it['b'])[0] == harmoniser(it['a'], it['b'])[1]})
        if rep1[cles.index(k)][0][0] != rep1[cles.index(k)][0][1]:
            des.append({**base, 'dimension': 'representabilite (1re lecture)', 'valeur_A': classe_premiere(cA[k]), 'valeur_B': classe_premiere(cB[k])})
        elif repm[cles.index(k)][0][0] != repm[cles.index(k)][0][1]:
            des.append({**base, 'dimension': 'representabilite (multiensemble seulement)', 'valeur_A': classes_multiensemble(cA[k]), 'valeur_B': classes_multiensemble(cB[k])})
        if cA[k]['ambiguite'] != cB[k]['ambiguite']:
            des.append({**base, 'dimension': 'ambiguite', 'valeur_A': cA[k]['ambiguite'], 'valeur_B': cB[k]['ambiguite']})
    des_phi = []
    for k in cles:
        if not detail_phi['sans_marque'][k][0]:
            des_phi.append({'unite': '%s|%s' % k, 'strate': strate[k], 'valeur_A': resume_phi(cA[k]), 'valeur_B': resume_phi(cB[k]),
                            'formes_differentes': detail_phi['sans_marque'][k][1],
                            'identique_a_la_marque_pres': None})

    # ---- 6. ventilation par strate
    strates = {}
    for k in cles:
        s = strate[k]
        e = strates.setdefault(s, {'unites': [], 'fonction_constructions_accord': 0, 'fonction_constructions_total': 0, 'fonction_unites_accord': 0,
                                   'representabilite_accord': 0, 'ambiguite_accord': 0, 'phi_identique': 0, 'confiance_accord': 0, 'n_unites': 0})
        e['unites'].append('%s|%s' % k)
        e['n_unites'] += 1
        its = princ[k]
        e['fonction_constructions_total'] += len(its)
        e['fonction_constructions_accord'] += sum(1 for it in its if it['a'] == it['b'])
        e['fonction_unites_accord'] += int(all(it['a'] == it['b'] for it in its))
        e['representabilite_accord'] += int(classe_premiere(cA[k]) == classe_premiere(cB[k]))
        e['ambiguite_accord'] += int(cA[k]['ambiguite'] == cB[k]['ambiguite'])
        e['phi_identique'] += int(detail_phi['sans_marque'][k][0])
        e['confiance_accord'] += int(cA[k]['confiance'] == cB[k]['confiance'])
    tot_des = 0
    for s, e in strates.items():
        e['desaccords_fonction_representabilite_ambiguite'] = sum(1 for d in des if d['strate'] == s)
        tot_des += e['desaccords_fonction_representabilite_ambiguite']
    for s, e in strates.items():
        e['part_des_desaccords'] = (e['desaccords_fonction_representabilite_ambiguite'] / tot_des) if tot_des else None
    classement = sorted(strates, key=lambda s: (-strates[s]['desaccords_fonction_representabilite_ambiguite'], s))

    # ---- seuil
    kf = fonction['strict_ensembles_egaux']
    ic = kf['ic95_bootstrap_unites']
    seuil = {'seuil': SEUIL_KAPPA, 'kappa_fonction': kf['kappa'], 'ic95': [ic['bas'], ic['haut']],
             'atteint_estimation_ponctuelle': (kf['kappa'] is not None and kf['kappa'] >= SEUIL_KAPPA),
             'borne_basse_ic_au_dessus_du_seuil': (ic['bas'] is not None and ic['bas'] >= SEUIL_KAPPA)}
    return {
        'ventilation_strates': {'strates': {s: strates[s] for s in sorted(strates, key=lambda x: int(x[1:]))}, 'classement_par_desaccords': classement,
                                'total_desaccords_fonction_representabilite_ambiguite': tot_des},
        'fonction': fonction, 'representabilite': representabilite, 'ambiguite': ambiguite, 'lecture_phi': phi, 'confiance': confiance,
        'seuil_protocole': seuil, 'desaccords': des, 'desaccords_phi': des_phi,
    }


# ------------------------------------------------------------------------------------------------------------------------ rendu

def f3(x):
    return 'n.d.' if x is None else ('%.3f' % x).replace('.', ',')


def pct(x):
    return 'n.d.' if x is None else ('%.1f' % (100 * x)).replace('.', ',') + ' %'


def table_md(entetes, lignes):
    s = '| ' + ' | '.join(entetes) + ' |\n|' + '|'.join('---' for _ in entetes) + '|\n'
    for l in lignes:
        s += '| ' + ' | '.join(str(c).replace('|', '\\|') for c in l) + ' |\n'
    return s


def matrice_md(m, libelle_lignes='A \\ B', court_idx=False):
    labs = m['etiquettes']
    if court_idx:
        ent = [libelle_lignes] + [str(i + 1) for i in range(len(labs))]
        lig = [['%d %s' % (i + 1, a)] + [m['lignes_A_colonnes_B'][a][b] or '' for b in labs] for i, a in enumerate(labs)]
        leg = ''
    else:
        ent = [libelle_lignes] + labs
        lig = [[a] + [m['lignes_A_colonnes_B'][a][b] or '' for b in labs] for a in labs]
    return table_md(ent, lig)


def rendre_md(res, meta):
    fo, rp, am, ph, cf, sp = res['fonction'], res['representabilite'], res['ambiguite'], res['lecture_phi'], res['confiance'], res['seuil_protocole']
    al = fo['alignement']
    ic = fo['strict_ensembles_egaux']['ic95_bootstrap_unites']
    o = []
    o.append('# Accord entre annotateurs A et B, pilote du banc de compilation (PROTOCOLE_BANC.md, § 5)\n')
    o.append('Mesure seule : aucune adjudication, aucune fiche modifiée. %d unités (notation × langue). Script : `scripts/accord_pilote.py`, '
             'graine %d, %d tirages bootstrap sur les unités. Empreintes des entrées : voir `resultats_accord.json`.\n' % (meta['n_unites'], GRAINE, N_BOOT))
    o.append('## Seuil du protocole (κ ≥ 0,70 sur la fonction)\n')
    k = fo['strict_ensembles_egaux']['kappa']
    o.append('- κ de la fonction (ensembles de fonctions égaux) = **%s**, IC 95 %% bootstrap [%s ; %s]. Seuil %s : estimation ponctuelle %s ; borne basse de l\'IC %s le seuil.\n'
             % (f3(k), f3(ic['bas']), f3(ic['haut']), f3(SEUIL_KAPPA), 'atteinte' if sp['atteint_estimation_ponctuelle'] else 'NON atteinte',
                'au-dessus de' if sp['borne_basse_ic_au_dessus_du_seuil'] else 'sous'))
    o.append('## 1. Fonction\n')
    o.append('Alignement des constructions par leur étendue (appariement un-à-un, recouvrement maximal de mots ; détail dans le JSON). '
             'Les constructions sans correspondante comptent comme désaccord contre « absente ».\n')
    o.append(table_md(['', 'A', 'B'], [['constructions', al['constructions_A'], al['constructions_B']],
                                       ['appariées', al['appariees'], al['appariees']],
                                       ['non appariées', al['non_appariees_A'], al['non_appariees_B']]]))
    o.append('Parmi les %d appariées : %d ont des étendues identiques à la casse près ; pour %d, les seuls mots communs sont des mots vides.\n'
             % (al['appariees'], al['appariees_dont_etendues_identiques'], al['appariees_dont_mots_communs_tous_vides']))
    rows = []
    for nom, cle in (('ensembles de fonctions égaux (principal)', 'strict_ensembles_egaux'), ('recouvrement non vide', 'recouvrement_non_vide')):
        m = fo[cle]
        i = m['ic95_bootstrap_unites']
        rows.append([nom, m['n_elements'], pct(m['accord_brut']), f3(m['kappa']), '[%s ; %s]' % (f3(i['bas']), f3(i['haut']))])
    m = fo['appariees_seulement_ensembles_egaux']
    rows.append(['appariées seulement (info, sans IC)', m['n_elements'], pct(m['accord_brut']), f3(m['kappa']), ''])
    o.append(table_md(['variante', 'éléments', 'accord brut', 'κ', 'IC 95 % (unités)'], rows))
    o.append('Matrice de confusion (lignes A, colonnes B), ensembles égaux ; un `+` joint les fonctions d\'un `choix` :\n')
    o.append(matrice_md(fo['matrice_confusion_strict'], 'A \\ B', court_idx=True))
    o.append('Sensibilité à l\'alignement (κ sans IC ; principal = première ligne) :\n')
    o.append(table_md(['alignement', 'appariées', 'non app. A', 'non app. B', 'κ strict', 'κ recouvrement non vide'],
                      [[n, s['appariees'], s['non_appariees_A'], s['non_appariees_B'], f3(s['kappa_strict']), f3(s['kappa_recouvrement_non_vide'])]
                       for n, s in fo['sensibilite_alignement'].items()]))
    o.append('Limites de l\'alignement : un-à-un (une étendue large de B ne peut pas couvrir deux constructions de A) ; quand plusieurs constructions ont des '
             'étendues identiques, l\'appariement est indifférent au contenu et suit l\'ordre des indices (la ligne « départage par fonction » donne la borne optimiste) ; '
             'les seuils de Jaccard montrent la sensibilité aux étendues de tailles différentes.\n')
    o.append('## 2. Représentabilité (trois classes)\n')
    o.append(table_md(['variante', 'unités', 'accord brut', 'κ', 'IC 95 % (unités)'],
                      [[n, m['n_unites'], pct(m['accord_brut']), f3(m['kappa']), '[%s ; %s]' % (f3(m['ic95_bootstrap_unites']['bas']), f3(m['ic95_bootstrap_unites']['haut']))]
                       for n, m in (('classe de la première lecture', rp['premiere_lecture']), ('multiensemble des classes égal', rp['multiensemble_des_classes']))]))
    o.append(matrice_md(rp['matrice_confusion_premiere_lecture']))
    o.append('## 3. Ambiguïté (aucune / intrinsèque)\n')
    o.append('κ = %s ; accord brut = %s (%d unités). Matrice (A lignes, B colonnes) :\n' % (f3(am['kappa']), pct(am['accord_brut']), am['n_unites']))
    o.append(matrice_md(am['matrice_confusion']))
    o.append('Unités en désaccord : ' + ('; '.join('`%s` (A %s, %d lect. ; B %s, %d lect.)' % (d['unite'], d['A'], d['lectures_A'], d['B'], d['lectures_B']) for d in am['unites_en_desaccord']) or 'aucune') + '.\n')
    o.append('## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)\n')
    o.append('`inclusion.pl` n\'est pas branché pour le pilote. Normalisation : renommage canonique des variables/identifiants par empreintes itérées, '
             'tri des atomes ; `mots`, `herite`, `id` ignorés. Φ d\'une unité = toutes ses lectures. Limite : raffinement non prouvé complet.\n')
    o.append(table_md(['variante', 'unités identiques', 'part', 'non comparables (formes différentes)', 'part parmi comparables'],
                      [[n, '%d / %d' % (ph[c]['unites_identiques'], ph[c]['sur']), pct(ph[c]['part']), ph[c]['unites_formes_differentes_non_comparables'], pct(ph[c]['part_parmi_comparables'])]
                       for n, c in (('sans marque (principal)', 'sans_marque'), ('avec marque difference/non_distinctif', 'avec_marque'))]) +
             '\nPremière lecture seule, sans marque : %d / %d (%s).\n' % (ph['premiere_lecture_seule_sans_marque']['unites_identiques'], ph['premiere_lecture_seule_sans_marque']['sur'], pct(ph['premiere_lecture_seule_sans_marque']['part'])))
    o.append('## 5. Confiance (A lignes, B colonnes)\n')
    o.append(matrice_md(cf['matrice_A_lignes_B_colonnes']))
    o.append('Accord brut %s ; κ %s ; A plus confiant que B : %d ; B plus confiant que A : %d.\n' % (pct(cf['accord_brut']), f3(cf['kappa']), cf['A_plus_confiant_que_B'], cf['B_plus_confiant_que_A']))
    o.append('## 6. Ventilation par strate de tirage (accord brut ; 2 unités par strate, pas de κ)\n')
    vs = res['ventilation_strates']
    rows = []
    for s, e in vs['strates'].items():
        rows.append([s, e['n_unites'], '%d/%d' % (e['fonction_constructions_accord'], e['fonction_constructions_total']), '%d/%d' % (e['fonction_unites_accord'], e['n_unites']),
                     '%d/%d' % (e['representabilite_accord'], e['n_unites']), '%d/%d' % (e['ambiguite_accord'], e['n_unites']), '%d/%d' % (e['phi_identique'], e['n_unites']),
                     '%d/%d' % (e['confiance_accord'], e['n_unites']), e['desaccords_fonction_representabilite_ambiguite']])
    o.append(table_md(['strate', 'unités', 'fonction (constructions)', 'fonction (unités sans désaccord)', 'représentabilité', 'ambiguïté', 'Φ identique', 'confiance', 'désaccords f/r/a'], rows))
    o.append('Désaccords (fonction, représentabilité, ambiguïté ; total %d) par strate, du plus au moins concentré : %s.\n' % (
        vs['total_desaccords_fonction_representabilite_ambiguite'],
        ', '.join('%s (%d)' % (s, vs['strates'][s]['desaccords_fonction_representabilite_ambiguite']) for s in vs['classement_par_desaccords'] if vs['strates'][s]['desaccords_fonction_representabilite_ambiguite'])))
    o.append('## 7. Liste des désaccords (fonction, représentabilité, ambiguïté)\n')
    o.append('Extraits des commentaires (%d signes au plus). Φ et confiance : voir plus haut et ci-dessous.\n' % EXTRAIT)
    groupes = collections.OrderedDict()
    for d in res['desaccords']:
        groupes.setdefault(d['unite'], []).append(d)
    for u, L in groupes.items():
        o.append('### `%s` (strate %s)\n' % (u, L[0]['strate']))
        o.append('Commentaire A : %s\n\nCommentaire B : %s\n' % (L[0]['commentaire_A'] or '(vide)', L[0]['commentaire_B'] or '(vide)'))
        o.append(table_md(['dimension', 'valeur A', 'valeur B'], [[d['dimension'], d['valeur_A'], d['valeur_B']] for d in L]))
    o.append('### Φ non identique (forme normale, sans marque)\n')
    o.append(table_md(['unité', 'strate', 'A', 'B', 'formes différentes'], [[d['unite'], d['strate'], d['valeur_A'], d['valeur_B'], 'oui' if d['formes_differentes'] else 'non'] for d in res['desaccords_phi']]))
    return '\n'.join(o) + '\n'


# ----------------------------------------------------------------------------------------------------------------------- tests

def autotest():
    assert abs(kappa(list('aabb'), list('aabb')) - 1) < 1e-12 and abs(kappa(list('aabb'), list('abab'))) < 1e-12
    assert kappa(list('aaaa'), list('aaaa')) is None
    # Φ : renommage invariant, ordre invariant, différence détectée
    def el(i, **k):
        return dict(id=i, marque='difference', **k)
    p1 = {'forme': 'schema_controle', 'elements': [el('e1', nature='referent', sorte='individu', type='lex:monk'), el('e2', nature='referent', sorte='individu', type='lex:nun'),
                                                  el('e3', nature='distincts', entre=['e1', 'e2']), el('e4', nature='nombre', porte_sur='e1', valeur=2, mots='x')]}
    p2 = {'forme': 'schema_controle', 'elements': [el('e9', nature='nombre', porte_sur='e7', valeur=2), el('e8', nature='distincts', entre=['e5', 'e7']),
                                                  el('e5', nature='referent', sorte='individu', type='lex:nun'), el('e7', nature='referent', sorte='individu', type='lex:monk', herite=True)]}
    p3 = {'forme': 'schema_controle', 'elements': [el('e1', nature='referent', sorte='individu', type='lex:monk'), el('e2', nature='referent', sorte='individu', type='lex:nun'),
                                                  el('e3', nature='distincts', entre=['e1', 'e2']), el('e4', nature='nombre', porte_sur='e2', valeur=2)]}
    assert forme_normale_schema(p1) == forme_normale_schema(p2)
    assert forme_normale_schema(p1) != forme_normale_schema(p3)
    assert forme_normale_schema(p1, True) == forme_normale_schema(p2, True)
    q = dict(forme='nr1', variables=[['x', 'individu'], ['y', 'individu']],
             formule={'et': [{'pred': 'type', 'args': ['?x'], 'type': 'lex:monk', 'marque': 'difference'}, {'pred': 'type', 'args': ['?y'], 'type': 'lex:nun', 'marque': 'difference'},
                             {'pred': 'distinct', 'args': ['?x', '?y'], 'marque': 'non_distinctif'}]})
    r = dict(forme='nr1', variables=[['b', 'individu'], ['a', 'individu']],
             formule={'et': [{'pred': 'distinct', 'args': ['?b', '?a'], 'marque': 'non_distinctif'}, {'pred': 'type', 'args': ['?a'], 'type': 'lex:nun', 'marque': 'difference'},
                             {'pred': 'type', 'args': ['?b'], 'type': 'lex:monk', 'marque': 'difference'}]})
    s = json.loads(json.dumps(r).replace('lex:nun', 'lex:abbess'))
    assert forme_normale_nr1(q) == forme_normale_nr1(r) and forme_normale_nr1(q) != forme_normale_nr1(s)
    # alignement : un-à-un, par recouvrement
    cA = [{'etendue': 'monks and nuns', 'fonctions': ['enumeration']}, {'etendue': 'story of', 'fonctions': ['autre']}]
    cB = [{'etendue': '(story of)', 'fonctions': ['autre']}, {'etendue': 'monks and nuns together', 'fonctions': ['enumeration']}, {'etendue': 'zzz', 'fonctions': ['numeral']}]
    pa, nA, nB, _ = aligner(cA, cB)
    assert pa == [(0, 1), (1, 0)] and nA == [] and nB == [2], (pa, nA, nB)
    assert harmoniser('a+b', 'b+c') == ('b', 'b') and harmoniser('a', 'b') == ('a', 'b')
    # bootstrap déterministe
    u = [[('a', 'a'), ('b', 'b')], [('a', 'b')], [('b', 'b'), ('a', 'a')]] * 4
    assert bootstrap_kappa(u, n_boot=50) == bootstrap_kappa(u, n_boot=50)
    print('autotest : OK')


# ------------------------------------------------------------------------------------------------------------------------- main

def main(argv):
    if argv[:1] == ['--autotest']:
        autotest()
        return
    args = dict(zip(argv[::2], argv[1::2]))
    for k in ('--fiches-a', '--fiches-b', '--cle', '--sortie'):
        if k not in args:
            sys.exit(__doc__)
    fichesA, fichesB = lire_json(args['--fiches-a']), lire_json(args['--fiches-b'])
    with open(args['--cle'], encoding='utf-8', newline='') as fh:
        cle = list(csv.DictReader(fh, delimiter='\t'))
    sortie = pathlib.Path(args['--sortie'])
    sortie.mkdir(parents=True, exist_ok=True)
    res = mesurer(fichesA, fichesB, cle)
    meta = {'n_unites': len(fichesA), 'graine_bootstrap': GRAINE, 'tirages_bootstrap': N_BOOT,
            'entrees_sha256': {'fiches_A.json': sha256_fichier(args['--fiches-a']), 'fiches_B.json': sha256_fichier(args['--fiches-b']),
                               'cle_pilote.tsv': sha256_fichier(args['--cle'])},
            'protocole': 'PROTOCOLE_BANC.md § 5'}
    (sortie / 'resultats_accord.json').write_text(json.dumps({'meta': meta, **res}, ensure_ascii=False, indent=1, sort_keys=False) + '\n', encoding='utf-8')
    (sortie / 'RESULTATS_ACCORD.md').write_text(rendre_md(res, meta), encoding='utf-8')
    lignes = []
    for chemin in (sortie / 'RESULTATS_ACCORD.md', sortie / 'resultats_accord.json', pathlib.Path(__file__).resolve()):
        nom = ('scripts/' + chemin.name) if chemin.name.endswith('.py') else chemin.name
        lignes.append('%s  %s' % (sha256_fichier(chemin), nom))
    (sortie / 'SHA256SUMS.txt').write_text('\n'.join(sorted(lignes, key=lambda l: l.split('  ')[1])) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main(sys.argv[1:])
