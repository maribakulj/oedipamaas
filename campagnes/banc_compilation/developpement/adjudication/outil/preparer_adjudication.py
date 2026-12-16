"""Préparation de l'adjudication des lots de développement du banc de compilation, guide v2.1 (GUIDE_ADJUDICATION.md).

    python3 -I preparer_adjudication.py preparer  [--lots-dir LOTS] [--sortie DOSSIER] [--lots 01-06]
    python3 -I preparer_adjudication.py controles [--lots-dir LOTS] [--sortie DOSSIER] [--lots 01-06]

`preparer` écrit, dans DOSSIER (défaut : /home/user/donnees/banc_compilation/developpement/adjudication) :
    releve/releve_lot_NN.json, RELEVE.md                      relevé des désaccords (§ 2), comptes par motif et par lot
    paquets/lot_NN/phase1/<id>.md, paquets/lot_NN/index_phase1.md       la feuille seule (§ 3.1), dans un ordre tiré par sha256
    paquets/lot_NN/phase2/<id>/{fiche_X.json, fiche_Y.json, releve.md}  les fiches anonymes et le relevé (§ 1, § 4)
    correspondance_xy.tsv (réservée à l'orchestrateur), MANIFESTE.json, SHA256SUMS.txt
`controles` vérifie le déterminisme (deux exécutions), l'anonymat, les mots interdits dans paquets/ et les sommes de
annotations_initiales/SHA256SUMS.txt, et écrit CONTROLES.md.

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : Python. Mesure externe sur des fiches JSON, construite comme
`accord_lots_v21.py` dont elle réutilise les fonctions sans les modifier (alignement par (déclencheur, étendue), normalisation de Φ,
écart de clé E-3, lanceur de l'analyseur de conformité). Aucune construction ni manipulation de connaissances du moteur. Bibliothèque
standard seulement. C'est une MESURE : aucune fiche n'est jugée ni modifiée.

Règles citées (GUIDE_ADJUDICATION.md v2.1 sauf mention contraire) :
  § 1   : les fiches sont anonymes (X, Y), tirage par unité avec une graine publiée au manifeste ; la correspondance est rangée à part.
          Tirage : si le premier octet de sha256("xy-" + id) est pair, la fiche 1 du lot est X ; sinon, elle est Y.
  § 2   : les cinq désaccords. (1) constructions : sans correspondante (appariement (déclencheur, étendue) de accord_pilote_v2.aligner_v2)
          ou ensembles de `fonctions` différents ; (2) ambiguïté : `aucune` contre `intrinseque` ; (3) lectures : deux lectures de Φ normalisé
          identique (sans marque) sont équivalentes ; pour toute autre paire, le comparateur d'inclusion (interpréteur de référence indépendant,
          `comparateur_inclusion.py`) en décide quand les deux lectures sont `representable_equivalente` et que leurs `q_ref` se traduisent (inclusion
          mutuelle : équivalentes par inclusion ; non-inclusion : différentes ; sinon : « à juger », avec la raison) ;
          (4) représentabilité de deux lectures correspondantes (Φ identique, ou équivalentes par inclusion) ; (5) marquage d'un élément correspondant
          (désaccord mineur, compté à part ; comparé sur les lectures de Φ identique seulement : deux lectures de Φ différent n'ont pas d'élément correspondant).
          La confiance et le commentaire ne font pas de désaccord. Les précisions ne sont pas un point du § 2 : elles sont notées pour
          information (§ 4.2 bis : elles se jugent par leur effet sur Φ).
  § 3.1 : la feuille seule, sans mention du motif.
  § 4.4 : le relevé accompagne les fiches X et Y.
  § 6   : la correspondance X/Y sert aux comptes par annotateur.
  ERRATA_GUIDE_V2_1.md E-3 : écart de clé dû au schéma, même définition que accord_lots_v21.py (Φ non identique en brut, identique après
          normalisation « modulo la clé de notation ») : marqué, jamais retiré ; l'arbitre en décide.
  ERRATA_GUIDE_V2_1.md E-5 (décision de l'orchestrateur, complète le § 2) : une unité SANS désaccord dont une fiche est non_conforme ou
          indetermine au contrôle R-F1 va aussi à l'arbitre, avec le motif « conformité », marqué à part.
  § 2, point 3 (comparateur) : voir `comparateur_inclusion.py` (traduction des `q_ref`, garanties et limites). L'arbitre ne dépend d'aucune sortie du moteur.
Déterministe : aucun horodatage, tris explicites, aucune dépendance à l'ordre d'un ensemble ; budgets du comparateur fixés par la taille des requêtes.
"""
import sys, os, re, json, copy, csv, pathlib, hashlib, importlib.util, subprocess, tempfile, shutil, argparse, collections

ICI = pathlib.Path(__file__).resolve().parent
LOTS_DIR_DEFAUT = pathlib.Path('/home/user/donnees/banc_compilation/developpement/lots')
SORTIE_DEFAUT = pathlib.Path('/home/user/donnees/banc_compilation/developpement/adjudication')
OUTIL_CONFORMITE = pathlib.Path('/home/user/donnees/banc_compilation/outils_controle/controle_conformite.py')
GUIDE_ADJUDICATION = pathlib.Path('/home/user/donnees/etudes/compilation_A_1412/banc/guide_v2_1/GUIDE_ADJUDICATION.md')
ERRATA = pathlib.Path('/home/user/donnees/etudes/compilation_A_1412/banc/ERRATA_GUIDE_V2_1.md')

# Les paires d'annotateurs par lot (fiche 1, fiche 2).
LOTS = {'01': ('E', 'F'), '02': ('G', 'H'), '03': ('I', 'J'), '04': ('K', 'M'), '05': ('N', 'O'), '06': ('P', 'Q'),
        '07': ('R', 'T'), '08': ('U', 'V'), '09': ('W', 'X'), '10': ('Y', 'Z')}

PREFIXE_XY = 'xy-'
PREFIXE_PHASE1 = 'adj-phase1-'
MOTIFS = ('constructions', 'ambiguite', 'lectures', 'representabilite', 'sorte', 'ecart_q_ref', 'marquage')      # § 2, points 1 à 5 (le 5e est mineur) ;
MOTIFS_MAJEURS = MOTIFS[:-1]                                                                                   # « sorte » et « ecart_q_ref » : décisions de l'orchestrateur (voir LISEZMOI)
BUDGET_ISOMORPHISME = 20000
VERDICTS_A_ADJUGER = ('non_conforme', 'indetermine')                                          # E-5
MOTS_INTERDITS = ('strate', 'quota', 'F11', 'compilee', 'partielle')

ACC = V2 = V1 = None        # accord_lots_v21, accord_pilote_v2, accord_pilote (importés sans modification)
CI = None                   # comparateur_inclusion (adaptateur de l'interpréteur de référence indépendant)


def initialiser(accord_lots=None):
    """Charge accord_lots_v21.py (et, par lui, accord_pilote_v2.py et accord_pilote.py) sans les modifier."""
    global ACC, V2, V1
    chemin = pathlib.Path(accord_lots) if accord_lots else LOTS_DIR_DEFAUT / 'accord' / 'scripts' / 'accord_lots_v21.py'
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location('accord_lots_v21_importe', str(chemin))
    ACC = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ACC)
    ACC.init()
    V2, V1 = ACC.V2, ACC.V1
    charger_comparateur()
    return ACC


def charger_comparateur(racine_interprete=None):
    """Charge comparateur_inclusion.py (même dossier que cet outil), puis l'interpréteur de référence indépendant, en lecture seule."""
    global CI
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location('comparateur_inclusion_importe', str(ICI / 'comparateur_inclusion.py'))
    CI = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(CI)
    CI.charger_interprete(racine_interprete)
    return CI


# --------------------------------------------------------------------------------------------------------------------- tirages (§ 1, § 3.1)

def octet_xy(i):
    return hashlib.sha256((PREFIXE_XY + i).encode('utf-8')).digest()[0]


def fiche1_est_x(i):
    """§ 1 : le premier octet de sha256("xy-" + id) est pair -> la fiche 1 du lot est X ; sinon, elle est Y."""
    return octet_xy(i) % 2 == 0


def cle_ordre_phase1(i):
    """§ 3.1 : l'ordre de présentation des feuilles est tiré par sha256("adj-phase1-" + id)."""
    return hashlib.sha256((PREFIXE_PHASE1 + i).encode('utf-8')).hexdigest()


def sha256_fichier(chemin):
    return hashlib.sha256(pathlib.Path(chemin).read_bytes()).hexdigest()


# ------------------------------------------------------------------------------------------------------------------------ § 2 : les désaccords

def xy(na, a, b):
    """Les valeurs des deux côtés, rangées sous les clés 'X' et 'Y' dans cet ordre, a étant celle de la fiche nommée na."""
    return {'X': a if na == 'X' else b, 'Y': b if na == 'X' else a}


def desc_construction(c):
    return {'id': c['id'], 'fonctions': sorted(c['fonctions']), 'etendue': c['etendue']}


def desc_lecture(l):
    return {'id': l['id'], 'paraphrase': l['paraphrase'], 'forme_phi': l['phi']['forme'], 'representabilite': l['representabilite']['classe']}


def comparer_constructions(fA, fB, nA, nB):
    """§ 2, point 1. Appariement de accord_pilote_v2.aligner_v2 (même ensemble de déclencheurs et au moins un mot d'étendue commun, appariement un-à-un
    qui maximise les mots communs). Désaccord : une construction sans correspondante, ou deux constructions correspondantes d'ensembles de `fonctions` différents."""
    items = V2.items_v2(fA, fB)
    non_appariees, fonctions, n_app = [], [], 0
    for it in items:
        if it['statut'] == 'appariee':
            n_app += 1
            if it['a'] != it['b']:
                fonctions.append({'declencheurs': V2.lab_decl(it['decl']), **xy(nA, desc_construction(it['ca']), desc_construction(it['cb']))})
        elif it['statut'] == 'non_appariee_A':
            non_appariees.append({'fiche': nA, 'declencheurs': V2.lab_decl(it['decl']), 'construction': desc_construction(it['ca'])})
        else:
            non_appariees.append({'fiche': nB, 'declencheurs': V2.lab_decl(it['decl_b']), 'construction': desc_construction(it['cb'])})
    non_appariees.sort(key=lambda d: (d['fiche'], d['construction']['id']))
    infos = []
    for it in items:                        # information : précisions différentes sur deux constructions de mêmes fonctions (§ 4.2 bis ; pas un point du § 2)
        if it['statut'] == 'appariee' and it['a'] == it['b'] and V2.label_precision(it['ca']) != V2.label_precision(it['cb']):
            infos.append({'fonctions': it['a'], **xy(nA, {'construction': it['ca']['id'], 'precisions': V2.label_precision(it['ca']) or '(aucune)'},
                                                      {'construction': it['cb']['id'], 'precisions': V2.label_precision(it['cb']) or '(aucune)'})})
    res = {'n_X': len(fA['constructions']) if nA == 'X' else len(fB['constructions']),
           'n_Y': len(fB['constructions']) if nA == 'X' else len(fA['constructions']),
           'appariees': n_app, 'non_appariees': non_appariees, 'fonctions_differentes': fonctions, 'desaccord': bool(non_appariees or fonctions)}
    return res, infos


def cle_marque(lecture):
    """Forme normale AVEC marque d'une lecture. accord_pilote_v2 convertit un élément `type` en type du référent visé et perd alors sa marque ; le § 2,
    point 5, compare « le marquage d'un élément correspondant » : la marque de l'élément `type` (guide § 5.13 : « avec sa propre marque ») est donc
    jointe au type avant la conversion. Les autres éléments sont traités exactement comme V2.forme_normale_v2(avec_marque=True)."""
    phi = lecture['phi']
    if phi['forme'] != 'schema_controle':
        return V2.forme_normale_v2(lecture, avec_marque=True)
    g = copy.deepcopy(lecture)
    ids = {e['id'] for e in g['phi']['elements']}
    for e in g['phi']['elements']:
        if e['nature'] == 'type' and e.get('porte_sur') in ids:
            e['type'] = {'__marque': e['marque'], '__type': V1.norm_type(e['type'])}
    return V2.forme_normale_v2(g, avec_marque=True)


def marques_lecture(lecture):
    """Les éléments (ou atomes nr1) d'une lecture : (id, nature, mots, marque), pour le détail d'un désaccord de marquage."""
    phi = lecture['phi']
    if phi['forme'] == 'schema_controle':
        return [(e['id'], e['nature'], e.get('mots', ''), e['marque']) for e in phi['elements']]
    atomes, decl = [], {}
    V1._collecter(phi['formule'], atomes, decl)
    return [('', a['pred'], a.get('mots', ''), a['marque']) for a in atomes if 'marque' in a]


def detail_marquage(lA, lB, nA, nB):
    """Pour le détail d'un désaccord de marquage : par nature d'élément (par prédicat en nr1), si les marques des deux côtés ne sont pas les mêmes (multiensembles),
    tous les éléments de cette nature, avec leur identifiant, leurs mots et leur marque. Le désaccord lui-même est décidé par `cle_marque`, non par ce détail."""
    mA, mB = marques_lecture(lA), marques_lecture(lB)
    par = lambda m: {n: sorted(e[3] for e in m if e[1] == n) for n in {e[1] for e in m}}
    pA, pB = par(mA), par(mB)
    natures = sorted(n for n in set(pA) | set(pB) if pA.get(n) != pB.get(n))
    mk = lambda m: [{'element': e[0], 'nature': e[1], 'mots': e[2], 'marque': e[3]} for n in natures for e in m if e[1] == n]
    return xy(nA, mk(mA), mk(mB))


def apparier_lectures(fA, fB):
    """§ 2, point 3, premier temps : deux lectures de même forme normale de Φ, sans marque, sont équivalentes ; appariement
    un-à-un dans l'ordre des lectures. Retourne les paires (i, j) et les indices restants de chaque côté."""
    kA = [V2.forme_normale_v2(l) for l in fA['lectures']]
    kB = [V2.forme_normale_v2(l) for l in fB['lectures']]
    pris, paires = set(), []
    for i, k in enumerate(kA):
        for j, kk in enumerate(kB):
            if j not in pris and k == kk:
                paires.append((i, j))
                pris.add(j)
                break
    resteA = [i for i in range(len(kA)) if i not in {p[0] for p in paires}]
    resteB = [j for j in range(len(kB)) if j not in pris]
    return paires, resteA, resteB


# ------------------------------------------------------------------------------------------------------------------------ motifs « sorte » et « écart q_ref/Φ »
# Décision de l'orchestrateur (complète le § 2, point 3) : le comparateur d'inclusion ne voit que les `q_ref`. Il ne voit ni la sorte des référents (individu, entité,
# collection, concept, état, processus : elle change la sémantique de compilation), ni ce que le `q_ref` ne dit pas de Φ. Une paire appariée par inclusion garde donc
# l'unité à adjuger (a) quand les sortes des référents correspondants diffèrent (motif « sorte ») ; (b) quand le `q_ref` d'une des deux lectures ne dit pas le même
# vocabulaire que son Φ (motif « ecart_q_ref » : un `oui` d'inclusion ne vaut que si le `q_ref` dit Φ).

def _atomes_type(t):
    """Les atomes d'une expression de type de Φ : une conjonction se défait en ses membres ; une union reste un atome (l'ensemble de ses mots). None si non pris en charge."""
    if t is None:
        return set()
    if isinstance(t, str):
        return {frozenset([t])}
    if isinstance(t, dict) and set(t) == {'union'} and all(isinstance(x, str) for x in t['union']):
        return {frozenset(t['union'])}
    if isinstance(t, dict) and set(t) == {'conjonction'}:
        out = set()
        for m in t['conjonction']:
            a = _atomes_type(m)
            if a is None or len(a) != 1 and not isinstance(m, dict):
                return None
            out |= a
        return out
    return None


def graphe_phi(lecture):
    """Φ (forme `schema_controle`) comme graphe : des noeuds (référents, événements) à attributs (noms, types, propriétés, nombres), des arêtes (relations, rôles, distinctions,
    identités). Les éléments `type`, `propriete`, `nombre` deviennent des attributs de leur référent (la forme d'écriture, un type conjoint ou deux éléments, ne compte pas).
    None si la forme ou une nature d'élément n'est pas prise en charge (la correspondance n'est alors pas établie)."""
    if lecture['phi']['forme'] != 'schema_controle':
        return None
    els = lecture['phi']['elements']
    noeuds, aretes = {}, []
    for e in els:
        if e['nature'] == 'referent':
            noms = [e['nom']] if isinstance(e.get('nom'), str) else list(e.get('nom', []))
            t = _atomes_type(e.get('type'))
            if t is None:
                return None
            noeuds[e['id']] = {'kind': 'ref', 'sorte': e['sorte'], 'noms': set(noms), 'types': set(t), 'props': set(), 'nombres': set(), 'pred': None,
                               'label': (noms[0] if noms else sorted(next(iter(t)))[0][4:] if t else e['id'])}
        elif e['nature'] == 'evenement':
            p = _atomes_type(e['predicat'])
            if p is None:
                return None
            noeuds[e['id']] = {'kind': 'evt', 'sorte': None, 'noms': set(), 'types': set(), 'props': set(), 'nombres': set(), 'pred': frozenset(p), 'label': e['id']}
    for e in els:
        n = e['nature']
        if n in ('referent', 'evenement'):
            continue
        if n in ('type', 'propriete', 'nombre'):
            cible = noeuds.get(e['porte_sur'])
            if cible is None:
                return None
            if n == 'nombre':
                cible['nombres'].add(e['valeur'])
                continue
            a = _atomes_type(e[n])
            if a is None:
                return None
            cible['types' if n == 'type' else 'props'].update(a)
        elif n == 'relation':
            r = _atomes_type(e['relation'])
            if e['de'] not in noeuds or e['vers'] not in noeuds or r is None or len(r) != 1:
                return None
            aretes.append(('rel', e['de'], e['vers'], next(iter(r)), True))
        elif n == 'role':
            if e['evenement'] not in noeuds or e['participant'] not in noeuds:
                return None
            aretes.append(('role', e['evenement'], e['participant'], e['role'], True))
        elif n in ('distincts', 'meme'):
            if len(e['entre']) != 2 or any(x not in noeuds for x in e['entre']):
                return None
            aretes.append((n, e['entre'][0], e['entre'][1], None, False))
        else:
            return None
    return noeuds, aretes


def _fiches_aretes(noeuds, aretes):
    """Pour chaque couple ordonné (a, c) de noeuds, le multiensemble des arêtes qui vont de a à c (une arête non orientée compte dans les deux sens)."""
    adj = collections.defaultdict(collections.Counter)
    for k, a, b, lab, orient in aretes:
        adj[(a, b)][(k, lab, 'o' if orient else 'n')] += 1
        if orient:
            adj[(b, a)][(k, lab, 'i')] += 1
        else:
            adj[(b, a)][(k, lab, 'n')] += 1
    return adj


def _couleurs(g1, g2, avec_sorte):
    """Raffinement de couleurs commun aux deux graphes. Retourne (couleurs 1, couleurs 2)."""
    def init(g):
        return {i: (n['kind'], n['sorte'] if avec_sorte else None, frozenset(n['noms']), frozenset(n['types']), frozenset(n['props']), frozenset(n['nombres']), n['pred'])
                for i, n in g[0].items()}
    c1, c2 = init(g1), init(g2)
    adj1, adj2 = _fiches_aretes(*g1), _fiches_aretes(*g2)
    for _ in range(len(c1) + 1):
        def pas(c, adj, noeuds):
            nouv = {}
            for i in noeuds:
                vois = sorted((repr(sorted(m.items(), key=repr)), repr(c[j])) for (a, j), m in adj.items() if a == i)
                nouv[i] = (repr(c[i]), tuple(vois))
            return nouv
        n1, n2 = pas(c1, adj1, g1[0]), pas(c2, adj2, g2[0])
        table = {}
        for v in sorted(set(n1.values()) | set(n2.values()), key=repr):
            table[v] = len(table)
        c1, c2 = {i: table[v] for i, v in n1.items()}, {i: table[v] for i, v in n2.items()}
    return c1, c2


def isomorphismes(g1, g2, avec_sorte, limite=2):
    """Les bijections noeuds 1 -> noeuds 2 qui conservent attributs et arêtes (jusqu'à `limite`). Rend (liste, budget_depasse)."""
    if len(g1[0]) != len(g2[0]):
        return [], False
    c1, c2 = _couleurs(g1, g2, avec_sorte)
    if sorted(c1.values()) != sorted(c2.values()):
        return [], False
    adj1, adj2 = _fiches_aretes(*g1), _fiches_aretes(*g2)
    ordre = sorted(g1[0], key=lambda i: (sum(1 for v in c1.values() if v == c1[i]), c1[i], i))
    sols, pas = [], [0]

    def rec(k, m, pris):
        if len(sols) >= limite:
            return
        pas[0] += 1
        if pas[0] > BUDGET_ISOMORPHISME:
            return
        if k == len(ordre):
            sols.append(dict(m))
            return
        a = ordre[k]
        for b in sorted(g2[0]):
            if b in pris or c2[b] != c1[a]:
                continue
            ok = adj1.get((a, a), collections.Counter()) == adj2.get((b, b), collections.Counter())
            for x, y in m.items():
                if not ok:
                    break
                ok = adj1.get((a, x), collections.Counter()) == adj2.get((b, y), collections.Counter())
            if ok:
                m[a] = b
                pris.add(b)
                rec(k + 1, m, pris)
                del m[a]
                pris.discard(b)
    rec(0, {}, set())
    return sols, pas[0] > BUDGET_ISOMORPHISME


def correspondance_sortes(lx, ly):
    """Les référents correspondants de deux lectures équivalentes par inclusion, et leurs sortes. `differe` : le motif « sorte » est levé.
    - Φ isomorphes (hors sorte) avec les mêmes sortes : aucun désaccord. - Φ isomorphes hors sorte, aucun isomorphisme ne conserve les sortes : `differe`, avec la
    correspondance (une seule, ou la première de plusieurs : `plusieurs`). - sinon (forme non prise en charge, Φ non isomorphes, budget) : `non_etablie` et `differe`
    (pas de repli silencieux : la mention « correspondance non établie » est dans le relevé)."""
    gx, gy = graphe_phi(lx), graphe_phi(ly)
    if gx is None or gy is None:
        return {'correspondance': 'non_etablie', 'differe': True, 'raison': 'forme de Φ ou nature d\'élément non prise en charge', 'referents': []}
    sols, bud = isomorphismes(gx, gy, True)
    if sols:
        return {'correspondance': 'etablie', 'differe': False, 'raison': 'aucun désaccord de sorte', 'referents': [], 'plusieurs': False}
    sols, bud2 = isomorphismes(gx, gy, False)
    if not sols:
        return {'correspondance': 'non_etablie', 'differe': True, 'referents': [],
                'raison': 'budget dépassé' if (bud or bud2) else 'les Φ des deux lectures ne sont pas isomorphes (hors sorte) : pas de correspondance sûre des référents'}
    m = sols[0]
    refs = [{'X': {'id': a, 'sorte': gx[0][a]['sorte'], 'label': gx[0][a]['label']}, 'Y': {'id': b, 'sorte': gy[0][b]['sorte'], 'label': gy[0][b]['label']},
             'differe': gx[0][a]['sorte'] != gy[0][b]['sorte']} for a, b in sorted(m.items()) if gx[0][a]['kind'] == 'ref']
    return {'correspondance': 'etablie', 'differe': any(r['differe'] for r in refs), 'plusieurs': len(sols) > 1, 'referents': refs,
            'raison': 'les sortes de référents correspondants diffèrent'}



def verdict_paire(lx, ly):
    """§ 2, point 3, second temps : le verdict du comparateur d'inclusion pour la lecture X `lx` et la lecture Y `ly` (voir `comparateur_inclusion.juger_paire`)."""
    r = lambda l: l['representabilite']
    return CI.juger_paire(r(lx)['classe'], r(lx).get('q_ref'), r(ly)['classe'], r(ly).get('q_ref'))


CLES_COMPACTES = ('statut', 'code', 'raison', 'sens', 'difference', 'inclusion_X_dans_Y', 'inclusion_Y_dans_X')


def phi_identique_hors_sorte(lx, ly):
    """Information (non un motif) : les Φ des deux lectures, déjà non identiques, le deviennent-ils quand on ignore la `sorte` des référents ? (La sorte n'a pas
    d'expression dans les `q_ref` : le comparateur ne la voit pas.) None si l'une des lectures n'est pas en forme `schema_controle`."""
    if lx['phi']['forme'] != 'schema_controle' or ly['phi']['forme'] != 'schema_controle':
        return None
    def sans_sorte(l):
        g = copy.deepcopy(l)
        for e in g['phi']['elements']:
            if 'sorte' in e:
                e['sorte'] = '*'
        return V2.forme_normale_v2(g)
    return sans_sorte(lx) == sans_sorte(ly)


def _ids_type(t):
    if isinstance(t, str):
        return [t]
    if isinstance(t, dict):
        return [i for m in t.values() for x in (m if isinstance(m, list) else [m]) for i in _ids_type(x)]
    return []


def vocabulaire_phi(l):
    """Les mots de Φ (même catégories que `comparateur_inclusion.vocabulaire_q_ref`). None si Φ n'est pas en forme `schema_controle`."""
    if l['phi']['forme'] != 'schema_controle':
        return None
    sans = lambda i: i[4:] if i.startswith('lex:') else i
    v = set()
    for e in l['phi']['elements']:
        n = e['nature']
        if n in ('referent', 'type'):
            v.update('type:' + sans(i) for i in _ids_type(e.get('type')))
            v.update('nom:' + k for k in ([e['nom']] if isinstance(e.get('nom'), str) else e.get('nom', [])))
        elif n == 'propriete':
            v.update('prop:' + sans(i) for i in _ids_type(e['propriete']))
        elif n == 'relation':
            v.update('rel:' + sans(i) for i in _ids_type(e['relation']))
        elif n == 'evenement':
            v.update('evt:' + sans(i) for i in _ids_type(e['predicat']))
    return v


def ecart_vocabulaire(l):
    """Information : les mots de Φ que le `q_ref` de la lecture n'a pas, et ceux du `q_ref` que Φ n'a pas (un `q_ref` `representable_equivalente` dit exactement Φ :
    un écart signale un `q_ref` qui ne dit pas tout Φ, ou autre chose). None si l'un des deux n'est pas lisible."""
    a, b = vocabulaire_phi(l), CI.vocabulaire_q_ref(l['representabilite'].get('q_ref') or '')
    if a is None or b is None:
        return None
    return {'phi_sans_q_ref': sorted(a - b), 'q_ref_sans_phi': sorted(b - a)}


def compact(v):
    """Le verdict d'une paire, sans la preuve (les traductions) : pour le relevé d'une paire qui reste."""
    return {k: v[k] for k in CLES_COMPACTES if k in v}


def apparier_par_inclusion(lA, lB, rA, rB, nA):
    """§ 2, point 3, second temps. Pour chaque paire (i, j) des lectures restantes (sans équivalente de Φ identique), le verdict du comparateur d'inclusion,
    puis un appariement un-à-un, dans l'ordre des lectures, des paires équivalentes par inclusion mutuelle (comme pour Φ identique : une lecture de plus dans
    une fiche reste sans candidate). Retourne (verdicts {(i, j): verdict orienté X/Y}, paires équivalentes (i, j))."""
    verdicts = {}
    for i in rA:
        for j in rB:
            lx, ly = (lA[i], lB[j]) if nA == 'X' else (lB[j], lA[i])
            verdicts[(i, j)] = verdict_paire(lx, ly)
            verdicts[(i, j)]['phi_identique_hors_sorte'] = phi_identique_hors_sorte(lx, ly)
            verdicts[(i, j)]['ecart_vocabulaire_X'], verdicts[(i, j)]['ecart_vocabulaire_Y'] = ecart_vocabulaire(lx), ecart_vocabulaire(ly)
    pris, eq = set(), []
    for i in rA:
        for j in rB:
            if j not in pris and verdicts[(i, j)]['statut'] == 'equivalente_par_inclusion':
                eq.append((i, j))
                pris.add(j)
                break
    return verdicts, eq


def ecart_cle_e3(fA, fB):
    """ERRATA E-3, même définition que ACC.mesurer_e3 : l'unité est concernée (clé de notation avec « , » ou « & »), son Φ n'est pas identique en brut
    et il l'est après la normalisation « modulo la clé »."""
    if not ACC.cles_derivees_e3(fA['unite']['notation']):
        return False
    a, _ = ACC.normaliser_e3(fA)
    b, _ = ACC.normaliser_e3(fB)
    return (not V2.comparer_phi_v2(fA, fB)[0]) and V2.comparer_phi_v2(a, b)[0]


def comparer_lectures(fA, fB, nA, nB, inclusion=True):
    """§ 2, points 3, 4 et 5 sur les lectures. `inclusion=False` rend le comportement d'avant le comparateur (toute paire de Φ non identique est « à juger »)."""
    paires, rA, rB = apparier_lectures(fA, fB)
    lA, lB = fA['lectures'], fB['lectures']
    verdicts, eq = apparier_par_inclusion(lA, lB, rA, rB, nA) if inclusion else ({}, [])
    rA2 = [i for i in rA if i not in {p[0] for p in eq}]
    rB2 = [j for j in rB if j not in {p[1] for p in eq}]
    a_juger, sans_candidate = [], []
    for i in rA2:
        for j in rB2:
            d = {**xy(nA, desc_lecture(lA[i]), desc_lecture(lB[j])),
                 'representabilite_differe': lA[i]['representabilite']['classe'] != lB[j]['representabilite']['classe']}
            if inclusion:
                d['comparateur'] = compact(verdicts[(i, j)])
            a_juger.append(d)
    if rA2 and not rB2:     # des lectures de A, et aucune lecture de B restante pour former une paire : le relevé le dit, l'arbitre décide
        sans_candidate += [{'fiche': nA, 'lecture': desc_lecture(lA[i])} for i in rA2]
    if rB2 and not rA2:
        sans_candidate += [{'fiche': nB, 'lecture': desc_lecture(lB[j])} for j in rB2]
    a_juger.sort(key=lambda p: (p['X']['id'], p['Y']['id']))
    sans_candidate.sort(key=lambda p: (p['fiche'], p['lecture']['id']))
    repr_, marq = [], []
    for i, j in paires + eq:
        ca, cb = lA[i]['representabilite']['classe'], lB[j]['representabilite']['classe']
        if ca != cb:
            repr_.append({**xy(nA, {'lecture': lA[i]['id'], 'classe': ca}, {'lecture': lB[j]['id'], 'classe': cb})})
    for i, j in paires:     # le marquage se compare sur des éléments correspondants : deux lectures de Φ identique (non sur deux lectures équivalentes par inclusion)
        if cle_marque(lA[i]) != cle_marque(lB[j]):
            marq.append({**xy(nA, {'lecture': lA[i]['id']}, {'lecture': lB[j]['id']}), 'elements_differents': detail_marquage(lA[i], lB[j], nA, nB),
                         'vu_par_accord_pilote_v2': V2.forme_normale_v2(lA[i], avec_marque=True) != V2.forme_normale_v2(lB[j], avec_marque=True)})
    repr_.sort(key=lambda d: (d['X']['lecture'], d['Y']['lecture']))
    marq.sort(key=lambda d: (d['X']['lecture'], d['Y']['lecture']))
    sortes, ecarts_q = [], []
    for i, j in eq:         # les motifs « sorte » et « ecart_q_ref » : voir plus haut
        lx, ly = (lA[i], lB[j]) if nA == 'X' else (lB[j], lA[i])
        sortes.append({'X': lx['id'], 'Y': ly['id'], **correspondance_sortes(lx, ly)})
        ex, ey = verdicts[(i, j)]['ecart_vocabulaire_X'], verdicts[(i, j)]['ecart_vocabulaire_Y']
        verifie = ex is not None and ey is not None
        ecarts_q.append({'X': lx['id'], 'Y': ly['id'], 'ecart_X': ex, 'ecart_Y': ey,
                         'differe': (not verifie) or any(e['phi_sans_q_ref'] or e['q_ref_sans_phi'] for e in (ex, ey))})
    sortes.sort(key=lambda d: (d['X'], d['Y']))
    ecarts_q.sort(key=lambda d: (d['X'], d['Y']))
    ev = sorted(({**xy(nA, {'id': lA[i]['id']}, {'id': lB[j]['id']}), **verdicts[(i, j)]} for (i, j) in verdicts),
                key=lambda d: (d['X']['id'], d['Y']['id']))
    for d in ev:            # {'X': {'id'}, 'Y': {'id'}} -> 'lecture_X', 'lecture_Y' (les clés 'X' et 'Y' du dictionnaire des paires ne servent qu'à l'ordre)
        d['lecture_X'], d['lecture_Y'] = d.pop('X')['id'], d.pop('Y')['id']
    lect = {'n_X': len(lA) if nA == 'X' else len(lB), 'n_Y': len(lB) if nA == 'X' else len(lA),
            'equivalentes': sorted([xy(nA, lA[i]['id'], lB[j]['id']) for i, j in paires], key=lambda d: (d['X'], d['Y'])),
            'equivalentes_par_inclusion': sorted([xy(nA, lA[i]['id'], lB[j]['id']) for i, j in eq], key=lambda d: (d['X'], d['Y'])),
            'a_juger': a_juger, 'sans_candidate': sans_candidate, 'paires_evaluees': ev, 'sortes_referents': sortes, 'ecarts_q_ref_phi': ecarts_q}
    lect['desaccord'] = bool(rA2 or rB2)
    lect['desaccord_sorte'] = any(d['differe'] for d in sortes)
    lect['desaccord_ecart_q_ref'] = any(d['differe'] for d in ecarts_q)
    return lect, repr_, marq


def motifs_de(cons, amb_differe, lect, repr_, marq):
    motifs = []
    if cons['desaccord']:
        motifs.append('constructions')
    if amb_differe:
        motifs.append('ambiguite')
    if lect['desaccord']:
        motifs.append('lectures')
    if repr_:
        motifs.append('representabilite')
    if lect.get('desaccord_sorte'):
        motifs.append('sorte')
    if lect.get('desaccord_ecart_q_ref'):
        motifs.append('ecart_q_ref')
    if marq:
        motifs.append('marquage')
    return motifs


def comparer_unite(fA, fB, nA='X', nB='Y', inclusion=True):
    """Le relevé des désaccords d'une unité (§ 2). fA, fB : les deux fiches (fA est la fiche 1 du lot, qui fixe l'ordre de l'appariement, comme dans les scripts
    d'accord) ; nA, nB : leurs noms anonymes. Retourne un dict dont `motifs` liste, dans l'ordre du § 2, les points en désaccord.
    `inclusion` : le comparateur d'inclusion décide les paires de lectures (§ 2, point 3) ; `avant_inclusion` garde les motifs que l'identité de Φ seule donnerait."""
    assert fA['unite']['id'] == fB['unite']['id'], 'deux unités différentes'
    assert {nA, nB} == {'X', 'Y'}
    cons, infos_prec = comparer_constructions(fA, fB, nA, nB)
    lect, repr_, marq = comparer_lectures(fA, fB, nA, nB, inclusion)
    amb = xy(nA, fA['ambiguite'], fB['ambiguite'])
    e3 = ecart_cle_e3(fA, fB)
    info = {'precisions_differentes': infos_prec}
    if e3:
        a, _ = ACC.normaliser_e3(fA)
        b, _ = ACC.normaliser_e3(fB)
        _, _, marq_e3 = comparer_lectures(a, b, nA, nB, False)
        info['marquage_modulo_cle_E3'] = len(marq_e3)
    lect['ecart_cle_E3'] = e3
    motifs = motifs_de(cons, fA['ambiguite'] != fB['ambiguite'], lect, repr_, marq)
    res = {'motifs': motifs, 'constructions': cons, 'ambiguite': {**amb, 'desaccord': fA['ambiguite'] != fB['ambiguite']},
           'lectures': lect, 'representabilite': repr_, 'marquage': marq, 'ecart_cle_E3': e3,
           'seul_ecart_cle_E3': e3 and motifs == ['lectures'], 'information': info}
    if inclusion:
        l0, r0, m0 = comparer_lectures(fA, fB, nA, nB, False)
        res['avant_inclusion'] = {'motifs': motifs_de(cons, fA['ambiguite'] != fB['ambiguite'], l0, r0, m0)}
    return res


# ------------------------------------------------------------------------------------------------------------------------ conformité (R-F1, E-5)

def lancer_conformite(fiches, tmp):
    """Lance controle_conformite.py (non modifié) sur un fichier de fiches. Retourne id -> verdict et constructions qui ne sont ni conformes ni sans objet."""
    env = dict(os.environ, LANG='C.UTF-8', LC_ALL='C.UTF-8')
    tmp = pathlib.Path(tmp)
    tmp.mkdir(parents=True, exist_ok=True)
    p = subprocess.run([sys.executable, '-I', str(OUTIL_CONFORMITE), '--fiches', str(fiches), '--sortie', str(tmp)], capture_output=True, text=True, env=env)
    if p.returncode != 0:
        raise SystemExit('controle_conformite a échoué sur %s (code %d) : %s' % (fiches, p.returncode, p.stderr))
    out = {}
    for ch in sorted(tmp.glob('*.json')):
        if ch.name == '_RESUME.json':
            continue
        d = V1.lire_json(ch)
        cs = [{'construction': '%s@%s' % (c['id'], c['lecture']), 'fonction': c['fonction'], 'verdict': c['verdict'], 'raison': ' '.join(c['raison'].split())}
              for c in d['construction'] if c['verdict'] in VERDICTS_A_ADJUGER]
        out[d['id']] = {'verdict': d['verdict'], 'constructions': cs}
    return out


# ------------------------------------------------------------------------------------------------------------------------ feuilles

def decouper_feuille(texte):
    """feuille_1.md -> dict id -> section de l'unité, telle qu'elle figure dans le fichier (de « ### id — » jusqu'à la suivante, sans les lignes vides finales)."""
    reperes = [(m.start(), m.group(1)) for m in re.finditer(r'^### ([A-Za-z0-9_-]+) — ', texte, re.M)]
    d = {}
    for k, (debut, i) in enumerate(reperes):
        fin = reperes[k + 1][0] if k + 1 < len(reperes) else len(texte)
        if i in d:
            raise SystemExit('feuille : id en double %s' % i)
        d[i] = texte[debut:fin].rstrip('\n') + '\n'
    return d


# ------------------------------------------------------------------------------------------------------------------------ rendu d'un relevé (phase 2)

def _lec(d):
    return '%s (« %s » ; représentabilité : %s)' % (d['id'], d['paraphrase'], d['representabilite'])


SENS = {'X_strictement_dans_Y': 'inclusion dans un seul sens : ce que dit X implique ce que dit Y, non l\'inverse',
        'Y_strictement_dans_X': 'inclusion dans un seul sens : ce que dit Y implique ce que dit X, non l\'inverse',
        'incomparables': 'aucune des deux lectures n\'implique l\'autre',
        'X_non_inclus_dans_Y': 'ce que dit X n\'implique pas ce que dit Y (l\'autre sens n\'est pas décidé)',
        'Y_non_inclus_dans_X': 'ce que dit Y n\'implique pas ce que dit X (l\'autre sens n\'est pas décidé)'}


LIBELLES_CODES = {'classe': 'les deux lectures ne sont pas toutes deux « representable_equivalente » : l\'inclusion des requêtes ne dit rien de Φ',
                  'q_ref_absent': 'une lecture n\'a pas de requête',
                  'syntaxe': 'une requête n\'est pas lisible comme terme', 'sorte': 'une variable est employée à la fois comme événement et comme référent (sorte unique)',
                  'budget': 'une requête dépasse le budget du comparateur', 'genre': 'l\'atome `genre` n\'a pas d\'équivalent exact',
                  'contrainte_evenement': 'une contrainte porte sur une variable d\'événement', 'distincts_x_x': 'une requête contient une distinction d\'une variable avec elle-même',
                  'contrainte_non_liee': 'une contrainte porte sur une variable absente de sa branche', 'forme': 'une requête n\'est pas bien formée', 'terme': 'un terme n\'est pas reconnu',
                  'role': 'un rôle est hors de la liste fermée', 'nom': 'une liste de noms est mal formée', 'nombre': 'un nombre est mal formé', 'arite': 'un atome a un mauvais nombre d\'arguments',
                  'variable': 'une variable est mal écrite', 'formation': 'une requête est refusée par les règles de formation de l\'interpréteur'}


def _cmp(c):
    """Ce que le comparateur d'inclusion dit d'une paire qui reste : un fait, non un jugement (le relevé ne juge aucune fiche). Le détail (traductions, raisons de
    l'interpréteur) est dans `inclusion/`, réservé à l'orchestrateur. Le texte ne contient aucune lettre isolée autre que X et Y (anonymat)."""
    if c['statut'] == 'differente':
        portee = {'structurelle': 'la non-inclusion subsiste pour tout lexique',
                  'lexicale_seule': 'la différence ne tient qu\'aux mots : un lexique qui lierait deux mots différents pourrait la lever',
                  'non_decidee': 'relativement à un lexique sans lien entre deux mots différents'}[c['difference']]
        return ' Comparateur d\'inclusion : non-inclusion démontrée, %s ; %s.' % (SENS[c['sens']], portee)
    code = c['code']
    if code.startswith('traduction:'):
        quoi = 'traduction impossible (%s)' % ' ; '.join(LIBELLES_CODES.get(k, k) for k in code.split(':', 1)[1].split('+'))
    elif code == 'indetermine':
        quoi = 'le comparateur rend « inconnu » (cas hors de sa méthode, ou non établi)'
    elif code == 'echec':
        quoi = 'le comparateur a échoué'
    else:
        quoi = LIBELLES_CODES.get(code, code)
    return ' Comparateur d\'inclusion : sans verdict, %s.' % quoi


def _cons(d):
    return '%s [%s] « %s »' % (d['id'], ' + '.join(d['fonctions']), d['etendue'])


def rendre_releve_phase2(rec):
    """Le relevé de l'unité pour l'arbitre (§ 4) : X et Y seulement. Il ne cite jamais une lettre d'annotateur."""
    o = ['# Relevé des désaccords : unité %s (%s, %s)\n' % (rec['id'], rec['notation'], rec['langue']),
         'Calculé par un script avant votre décision (GUIDE_ADJUDICATION.md, § 2), sur les fiches X et Y. Il ne dit rien de la justesse des fiches : '
         'il relève des différences. La confiance et le commentaire ne font pas de désaccord.\n']
    c, lect = rec['constructions'], rec['lectures']
    o.append('## 1. Constructions (appariement par déclencheur et étendue)\n')
    o.append('X : %d construction(s) ; Y : %d ; appariées : %d.\n' % (c['n_X'], c['n_Y'], c['appariees']))
    if not c['desaccord']:
        o.append('Aucun désaccord.\n')
    for n in c['non_appariees']:
        o.append('- Sans correspondante dans l\'autre fiche : construction de %s, %s, déclencheur(s) %s.' % (n['fiche'], _cons(n['construction']), n['declencheurs']))
    for f in c['fonctions_differentes']:
        o.append('- Fonctions différentes (déclencheur(s) %s) : X : %s ; Y : %s.' % (f['declencheurs'], _cons(f['X']), _cons(f['Y'])))
    if c['desaccord']:
        o.append('')
    o.append('## 2. Ambiguïté\n')
    a = rec['ambiguite']
    o.append(('Désaccord : X : %s ; Y : %s.\n' % (a['X'], a['Y'])) if a['desaccord'] else 'Aucun désaccord (X : %s ; Y : %s).\n' % (a['X'], a['Y']))
    o.append('## 3. Lectures (identité de Φ normalisé, puis comparateur d\'inclusion de l\'interpréteur de référence)\n')
    o.append('X : %d lecture(s) ; Y : %d.\n' % (lect['n_X'], lect['n_Y']))
    if lect['equivalentes']:
        o.append('Équivalentes (Φ normalisé identique) : ' + ' ; '.join('X %s = Y %s' % (p['X'], p['Y']) for p in lect['equivalentes']) + '.\n')
    if lect['equivalentes_par_inclusion']:
        o.append('Équivalentes par inclusion mutuelle (comparateur d\'inclusion, les `q_ref` des deux lectures traduites sans perte) : '
                 + ' ; '.join('X %s = Y %s' % (p['X'], p['Y']) for p in lect['equivalentes_par_inclusion']) + '.\n')
    if not lect['desaccord']:
        o.append('Aucun désaccord.\n')
    for p in lect['a_juger']:
        o.append('- **%s** : X %s / Y %s%s.%s' % ('Différente' if p['comparateur']['statut'] == 'differente' else 'À juger', _lec(p['X']), _lec(p['Y']),
                                                 ' ; les classes de représentabilité diffèrent' if p['representabilite_differe'] else '', _cmp(p['comparateur'])))
    for s_ in lect['sans_candidate']:
        o.append('- Lecture de %s sans lecture à lui comparer dans l\'autre fiche : %s.' % (s_['fiche'], _lec(s_['lecture'])))
    if lect['ecart_cle_E3']:
        o.append('\nÉcart de clé de nom dû au schéma (ERRATA_GUIDE_V2_1.md, E-3) : le Φ des deux fiches ne diffère que par la clé de la notation (virgule ou esperluette que '
                 'le motif `cle_nom` refuse). L\'écart est relevé comme désaccord de lecture, non retiré : vous en décidez.')
    o.append('')
    o.append('## 4. Représentabilité (lectures correspondantes)\n')
    if not rec['representabilite']:
        o.append('Aucun désaccord.\n')
    for r in rec['representabilite']:
        o.append('- Lecture X %s : %s ; lecture Y %s : %s.' % (r['X']['lecture'], r['X']['classe'], r['Y']['lecture'], r['Y']['classe']))
    if rec['representabilite']:
        o.append('')
    o.append('## 4 bis. Sorte des référents (lectures équivalentes par inclusion)\n')
    o.append('Le comparateur d\'inclusion ne voit pas la sorte des référents (individu, entité, collection, concept, état, processus) : elle est relevée ici, pour les lectures qu\'il apparie.\n')
    if not lect['equivalentes_par_inclusion']:
        o.append('Aucune lecture appariée par inclusion.\n')
    for d in lect['sortes_referents']:
        if d['correspondance'] == 'non_etablie':
            o.append('- Lectures X %s / Y %s : **correspondance des référents non établie** (%s) ; le motif « sorte » est levé.' % (d['X'], d['Y'], d['raison']))
        elif not d['differe']:
            o.append('- Lectures X %s / Y %s : les sortes des référents correspondants sont les mêmes.' % (d['X'], d['Y']))
        else:
            o.append('- Lectures X %s / Y %s : sortes différentes entre référents correspondants%s.' % (d['X'], d['Y'], ' (plusieurs correspondances sont possibles : la première est montrée)' if d.get('plusieurs') else ''))
            for r_ in d['referents']:
                o.append('  - X %s « %s » : %s ; Y %s « %s » : %s%s.' % (r_['X']['id'], r_['X']['label'], r_['X']['sorte'], r_['Y']['id'], r_['Y']['label'], r_['Y']['sorte'], ' (différent)' if r_['differe'] else ''))
    o.append('')
    o.append('## 4 ter. Écart entre Φ et son `q_ref` (lectures équivalentes par inclusion)\n')
    o.append('Un `oui` d\'inclusion ne vaut que si le `q_ref` de chaque lecture dit son Φ : on compare les mots (types, propriétés, événements, relations, noms).\n')
    if not lect['equivalentes_par_inclusion']:
        o.append('Aucune lecture appariée par inclusion.\n')
    for d in lect['ecarts_q_ref_phi']:
        if not d['differe']:
            o.append('- Lectures X %s / Y %s : aucun écart.' % (d['X'], d['Y']))
            continue
        for cote in ('X', 'Y'):
            e = d['ecart_' + cote]
            if e is None:
                o.append('- Lecture %s %s : écart non vérifiable (forme de Φ ou `q_ref` illisible).' % (cote, d[cote]))
            elif e['phi_sans_q_ref'] or e['q_ref_sans_phi']:
                o.append('- Lecture %s %s : mots de Φ absents du `q_ref` : %s ; mots du `q_ref` absents de Φ : %s.' % (
                    cote, d[cote], ', '.join(e['phi_sans_q_ref']) or 'aucun', ', '.join(e['q_ref_sans_phi']) or 'aucun'))
    o.append('')
    o.append('## 5. Marquage (désaccord mineur, compté à part)\n')
    if not rec['marquage']:
        o.append('Aucun désaccord.\n')
    for m in rec['marquage']:
        o.append('- Lectures X %s / Y %s, de Φ identique : marques différentes.' % (m['X']['lecture'], m['Y']['lecture']))
        if not (m['elements_differents']['X'] or m['elements_differents']['Y']):
            o.append('  - les marques diffèrent entre éléments de même nature (mêmes marques en nombre) : voir les fiches.')
        for cote in ('X', 'Y'):
            for e in m['elements_differents'][cote]:
                o.append('  - %s %s%s « %s » : %s.' % (cote, e['element'] + ' ' if e['element'] else '', e['nature'], e['mots'], e['marque']))
    if rec['marquage']:
        o.append('')
    o.append('## 6. Conformité structurelle (contrôle externe R-F1, ERRATA_GUIDE_V2_1.md E-5)\n')
    cf = rec['conformite']
    o.append('Verdicts : X : %s ; Y : %s.\n' % (cf['X']['verdict'], cf['Y']['verdict']))
    for cote in ('X', 'Y'):
        for k in cf[cote]['constructions']:
            o.append('- %s, construction %s (fonction %s) : %s. %s' % (cote, k['construction'], k['fonction'], k['verdict'], k['raison']))
    if any(cf[c]['constructions'] for c in ('X', 'Y')):
        o.append('')
    if rec['motif_conformite_seul']:
        o.append('## Motif de l\'envoi\n')
        o.append('Aucun des cinq désaccords du § 2 ne sépare X et Y. L\'unité est soumise à l\'adjudication pour le seul motif de conformité (un accord ne prouve pas la justesse).\n')
    return '\n'.join(o).rstrip('\n') + '\n'


# ------------------------------------------------------------------------------------------------------------------------ un lot

def fiches_du_lot(lots_dir, num, a1, a2, cle):
    """Les deux jeux de fiches du lot, indexés par unite.id, avec les contrôles de cohérence (accord_lots_v21.indexer, clé, feuille)."""
    idx, declares = {}, {}
    for a in (a1, a2):
        chemin = lots_dir / 'annotations_initiales' / a / 'fiches.json'
        brut = V1.lire_json(chemin)
        idx[a] = ACC.indexer(brut, a)
        ACC.controler_cle(idx[a], cle, a, num)
        declares[a] = sorted({f['annotateur'] for f in brut})
    if set(idx[a1]) != set(idx[a2]):
        raise SystemExit('lot %s : les deux annotateurs ne portent pas sur les mêmes unités : %s' % (num, sorted(set(idx[a1]) ^ set(idx[a2]))))
    for i in idx[a1]:
        if ACC.V2.cle_unite(idx[a1][i]) != ACC.V2.cle_unite(idx[a2][i]):
            raise SystemExit('lot %s : notation/langue différentes pour %s' % (num, i))
    feuille = decouper_feuille((lots_dir / ('lot_%s' % num) / 'feuille_1.md').read_text(encoding='utf-8'))
    if set(feuille) != set(idx[a1]):
        raise SystemExit('lot %s : les unités de feuille_1.md et des fiches diffèrent : %s' % (num, sorted(set(feuille) ^ set(idx[a1]))))
    return idx[a1], idx[a2], feuille, declares


def statut_unite(motifs, conformite, motifs_avant=None):
    """§ 2 + ERRATA E-5. Une unité va à l'arbitre si elle a au moins un désaccord (points 1 à 5) OU si l'une de ses fiches est `non_conforme` ou `indetermine`
    au contrôle R-F1 (motif « conformité », marqué à part ; « seul » quand aucun des cinq désaccords n'existe). Le marquage seul est un désaccord mineur.
    `motifs_avant` : les motifs que l'identité de Φ seule donnerait (avant le comparateur d'inclusion) ; une unité en sort (`sortie_par_inclusion`) quand elle
    était à adjuger avant et que tous ses motifs tombent (une conformité à adjuger la retient)."""
    conf = any(conformite[c]['verdict'] in VERDICTS_A_ADJUGER for c in ('X', 'Y'))
    st = {'motif_conformite': conf, 'motif_conformite_seul': conf and not motifs, 'a_adjuger': bool(motifs) or conf, 'mineur_seul': list(motifs) == ['marquage']}
    if motifs_avant is not None:
        avant = bool(motifs_avant) or conf
        st['a_adjuger_avant_inclusion'] = avant
        st['sortie_par_inclusion'] = avant and not st['a_adjuger']
    return st


def traiter_lot(lots_dir, num, a1, a2, cle, tmp):
    f1, f2, feuille, declares = fiches_du_lot(lots_dir, num, a1, a2, cle)
    conf = {a: lancer_conformite(lots_dir / 'annotations_initiales' / a / 'fiches.json', pathlib.Path(tmp) / ('conf_' + a)) for a in (a1, a2)}
    ids = sorted(f1, key=lambda i: (ACC.V2.cle_unite(f1[i]), i))
    unites = []
    for i in ids:
        if i not in conf[a1] or i not in conf[a2]:
            raise SystemExit('lot %s : unité %s absente de la sortie du contrôle de conformité' % (num, i))
        un_est_x = fiche1_est_x(i)
        nA, nB = ('X', 'Y') if un_est_x else ('Y', 'X')
        r = comparer_unite(f1[i], f2[i], nA, nB)
        cf = xy(nA, conf[a1][i], conf[a2][i])
        rec = {'id': i, 'notation': f1[i]['unite']['notation'], 'langue': f1[i]['unite']['langue'], **r, 'conformite': cf, **statut_unite(r['motifs'], cf, r['avant_inclusion']['motifs']),
               'tirage': {'octet': octet_xy(i), 'fiche_1_est': nA}}
        unites.append(rec)
    # contrôle croisé avec ACC.mesurer_e3 : mêmes unités à écart de clé E-3
    ecarts = {c['id'] for c in ACC.mesurer_e3(f1, f2, ids, a1, a2)[0]['liste_ecarts_de_cle_dus_au_schema']}
    mien = {u['id'] for u in unites if u['ecart_cle_E3']}
    if ecarts != mien:
        raise SystemExit('lot %s : écart de clé E-3 incohérent avec accord_lots_v21.mesurer_e3 : %s' % (num, sorted(ecarts ^ mien)))
    return {'lot': num, 'annotateurs': {'fiche_1': a1, 'fiche_2': a2}, 'annotateur_declare_dans_les_fiches': declares, 'n_unites': len(ids),
            'unites': unites}, f1, f2, feuille


def comptes_lot(lot):
    u = lot['unites']
    n = lambda pred: sum(1 for x in u if pred(x))
    return collections.OrderedDict([
        ('unites', len(u)),
        ('a_adjuger', n(lambda x: x['a_adjuger'])),
        ('avec_desaccord', n(lambda x: x['motifs'])),
        ('desaccord_majeur', n(lambda x: any(m in x['motifs'] for m in MOTIFS_MAJEURS))),
        ('desaccord_mineur_seul', n(lambda x: x['mineur_seul'])),
        ('constructions', n(lambda x: 'constructions' in x['motifs'])),
        ('constructions_non_appariees', n(lambda x: x['constructions']['non_appariees'])),
        ('constructions_fonctions_differentes', n(lambda x: x['constructions']['fonctions_differentes'])),
        ('ambiguite', n(lambda x: 'ambiguite' in x['motifs'])),
        ('lectures', n(lambda x: 'lectures' in x['motifs'])),
        ('a_adjuger_avant_inclusion', n(lambda x: x['a_adjuger_avant_inclusion'])),
        ('sorties_par_inclusion', n(lambda x: x['sortie_par_inclusion'])),
        ('sorties_par_inclusion_ou_les_phi_ne_different_que_par_la_sorte', n(lambda x: x['sortie_par_inclusion'] and all(
            p.get('phi_identique_hors_sorte') for p in x['lectures']['paires_evaluees'] if p['statut'] == 'equivalente_par_inclusion'
            and (p['lecture_X'], p['lecture_Y']) in {(q['X'], q['Y']) for q in x['lectures']['equivalentes_par_inclusion']}))),
        ('sorties_par_inclusion_avec_ecart_cle_E3', n(lambda x: x['sortie_par_inclusion'] and x['ecart_cle_E3'])),
        ('sorte', n(lambda x: 'sorte' in x['motifs'])),
        ('sorte_seul', n(lambda x: x['motifs'] == ['sorte'])),
        ('sorte_correspondance_non_etablie', n(lambda x: any(d['correspondance'] == 'non_etablie' for d in x['lectures']['sortes_referents']))),
        ('ecart_q_ref', n(lambda x: 'ecart_q_ref' in x['motifs'])),
        ('ecart_q_ref_seul', n(lambda x: x['motifs'] == ['ecart_q_ref'])),
        ('sorte_et_ecart_q_ref_seuls', n(lambda x: x['motifs'] and set(x['motifs']) <= {'sorte', 'ecart_q_ref'} and len(x['motifs']) == 2)),
        ('a_adjuger_sans_motifs_sorte_ecart', n(lambda x: bool(set(x['motifs']) - {'sorte', 'ecart_q_ref'}) or x['motif_conformite'])),
        ('lectures_avant_inclusion', n(lambda x: 'lectures' in x['avant_inclusion']['motifs'])),
        ('paires_evaluees', sum(len(x['lectures']['paires_evaluees']) for x in u)),
        ('paires_non_eligibles_classe', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['code'] == 'classe')),
        ('paires_eligibles', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['code'] not in ('classe', 'q_ref_absent'))),
        ('paires_traduction_impossible', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['code'].startswith('traduction'))),
        ('paires_equivalentes_par_inclusion', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['statut'] == 'equivalente_par_inclusion')),
        ('paires_differentes', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['statut'] == 'differente')),
        ('paires_indeterminees_ou_echec', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['code'] in ('indetermine', 'echec'))),
        ('lectures_apparies_par_inclusion', sum(len(x['lectures']['equivalentes_par_inclusion']) for x in u)),
        ('apparies_phi_identique_hors_sorte', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['statut'] == 'equivalente_par_inclusion' and p.get('phi_identique_hors_sorte'))),
        ('apparies_avec_ecart_de_vocabulaire', sum(1 for x in u for p in x['lectures']['paires_evaluees'] if p['statut'] == 'equivalente_par_inclusion'
                                                   and any(p.get(k) and (p[k]['phi_sans_q_ref'] or p[k]['q_ref_sans_phi']) for k in ('ecart_vocabulaire_X', 'ecart_vocabulaire_Y')))),
        ('lectures_paires_a_juger', sum(len(x['lectures']['a_juger']) for x in u)),
        ('lectures_sans_candidate', sum(len(x['lectures']['sans_candidate']) for x in u)),
        ('representabilite', n(lambda x: 'representabilite' in x['motifs'])),
        ('representabilite_dans_paires_a_juger', n(lambda x: any(p['representabilite_differe'] for p in x['lectures']['a_juger']))),
        ('marquage_mineur', n(lambda x: 'marquage' in x['motifs'])),
        ('marquage_vu_seulement_par_le_type', n(lambda x: x['marquage'] and not any(m['vu_par_accord_pilote_v2'] for m in x['marquage']))),
        ('conformite_toutes', n(lambda x: x['motif_conformite'])),
        ('conformite_seule', n(lambda x: x['motif_conformite_seul'])),
        ('conformite_avec_desaccord', n(lambda x: x['motif_conformite'] and x['motifs'])),
        ('ecart_cle_E3', n(lambda x: x['ecart_cle_E3'])),
        ('ecart_cle_E3_seul_desaccord', n(lambda x: x['seul_ecart_cle_E3'])),
        ('precisions_differentes_information', n(lambda x: x['information']['precisions_differentes'])),
    ])


# ------------------------------------------------------------------------------------------------------------------------ écriture

def ecrire(chemin, texte):
    chemin = pathlib.Path(chemin)
    chemin.parent.mkdir(parents=True, exist_ok=True)
    chemin.write_text(texte, encoding='utf-8', newline='\n')


def json_txt(x, indent=1):
    return json.dumps(x, ensure_ascii=False, indent=indent) + '\n'


def rendre_releve_md(lots, ignores, comptes, entrees):
    tab = V1.table_md
    o = ['# Relevé des désaccords pour l\'adjudication des lots de développement (guide v2.1)\n',
         'Calculé par `outil/preparer_adjudication.py` (mesure seule : aucune fiche n\'est jugée ni modifiée). Règles : `GUIDE_ADJUDICATION.md` § 2 ; '
         'motif « conformité » : `ERRATA_GUIDE_V2_1.md` E-5. Détail par unité : `releve/releve_lot_NN.json`. Les définitions sont dans `outil/LISEZMOI.md`.\n']
    if ignores:
        o.append('## Lots ignorés\n')
        o.append(tab(['lot', 'annotateurs attendus', 'raison'], [[g['lot'], ' + '.join(g['annotateurs']), g['raison']] for g in ignores]))
    else:
        o.append('Aucun lot ignoré.\n')
    o.append('## Unités à adjuger, par lot\n')
    cols = [('unites', 'unités'), ('a_adjuger_avant_inclusion', 'à adjuger avant le comparateur'), ('a_adjuger', 'à adjuger'), ('sorties_par_inclusion', 'sorties par inclusion'),
            ('sorte_seul', 'dont à adjuger par le seul motif sorte'), ('ecart_q_ref_seul', 'dont à adjuger par le seul motif écart `q_ref`/Φ'),
            ('avec_desaccord', 'avec désaccord (1 à 5)'), ('desaccord_majeur', 'dont majeur (1 à 4, sorte, écart)'),
            ('desaccord_mineur_seul', 'mineur seul (marquage)'), ('conformite_seule', 'conformité seule'), ('conformite_avec_desaccord', 'conformité aussi, avec désaccord')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols])
    o.append(tab(['lot'] + [t for _, t in cols], rows))
    o.append('« À adjuger » = unités avec au moins un désaccord (points 1 à 5 du § 2) + unités sans désaccord dont une fiche est `non_conforme` ou `indetermine` '
             '(motif « conformité seule », ERRATA E-5). « Conformité aussi » compte les unités déjà en désaccord dont une fiche est aussi `non_conforme` ou `indetermine` (information).\n')
    o.append('## Désaccords par motif (nombre d\'unités ; une unité peut compter pour plusieurs motifs)\n')
    cols2 = [('constructions', '1. constructions'), ('constructions_non_appariees', 'dont sans correspondante'), ('constructions_fonctions_differentes', 'dont fonctions différentes'),
             ('ambiguite', '2. ambiguïté'), ('lectures', '3. lectures'), ('representabilite', '4. représentabilité'), ('sorte', 'sorte des référents'), ('ecart_q_ref', 'écart `q_ref`/Φ'),
             ('marquage_mineur', '5. marquage (mineur)'),
             ('conformite_toutes', 'conformité (toutes)')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols2] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols2])
    o.append(tab(['lot'] + [t for _, t in cols2], rows))
    o.append('## Lectures « à juger » et écart de clé E-3\n')
    cols3 = [('lectures_avant_inclusion', 'unités à désaccord de lecture avant le comparateur'), ('lectures_paires_a_juger', 'paires de lectures restantes (différentes ou à juger)'), ('lectures_sans_candidate', 'lectures sans lecture à comparer'), ('representabilite_dans_paires_a_juger', 'unités dont une paire à juger a des classes de représentabilité différentes (information)'),
             ('ecart_cle_E3', 'unités à écart de clé E-3'),
             ('ecart_cle_E3_seul_desaccord', 'dont E-3 est le seul désaccord'), ('marquage_vu_seulement_par_le_type', 'marquages visibles seulement par l\'élément `type`'),
             ('precisions_differentes_information', 'unités à précisions différentes (information)')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols3] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols3])
    o.append(tab(['lot'] + [t for _, t in cols3], rows))
    o.append('L\'écart de clé E-3 est marqué, jamais retiré : il reste un désaccord de lecture que l\'arbitre juge, sauf si le comparateur d\'inclusion démontre l\'équivalence des deux lectures '
             '(`sorties_par_inclusion_avec_ecart_cle_E3` dans `releve/`).\n')
    o.append('## Comparateur d\'inclusion (GUIDE_ADJUDICATION.md § 2, point 3)\n')
    o.append('Interpréteur de référence indépendant (`semantique_reference/inclusion.py`) ; aucune sortie du moteur. Une paire de lectures de Φ non identique est éligible quand les deux lectures '
             'sont `representable_equivalente` (GUIDE_ANNOTATION.md § 7.2) ; elle est ensuite traduite sans perte, ou reste « à juger » avec la raison. Détail, traductions et preuves : `inclusion/`. '
             'Les décisions sont dans `outil/LISEZMOI.md`.\n')
    cols4 = [('paires_evaluees', 'paires évaluées'), ('paires_non_eligibles_classe', 'non éligibles (classe)'), ('paires_eligibles', 'éligibles'),
             ('paires_traduction_impossible', 'traduction impossible'), ('paires_equivalentes_par_inclusion', 'équivalentes par inclusion'), ('paires_differentes', 'différentes'),
             ('paires_indeterminees_ou_echec', 'inconnu ou échec'), ('lectures_apparies_par_inclusion', 'lectures appariées par inclusion'),
             ('apparies_phi_identique_hors_sorte', 'dont Φ identique hors sorte'), ('apparies_avec_ecart_de_vocabulaire', 'dont écart de vocabulaire Φ / `q_ref`'), ('sorties_par_inclusion', 'unités sorties'),
             ('sorties_par_inclusion_ou_les_phi_ne_different_que_par_la_sorte', 'dont Φ de toutes leurs paires identiques hors sorte')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols4] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols4])
    o.append(tab(['lot'] + [t for _, t in cols4], rows))
    codes = collections.Counter((p['statut'], p['code']) for l in lots for u in l['unites'] for p in u['lectures']['paires_evaluees'])
    o.append('Paires évaluées, par verdict et par raison :\n')
    o.append(tab(['verdict', 'code', 'paires'], [[k[0], k[1], n] for k, n in sorted(codes.items())]))
    o.append('## Annotateurs des lots traités\n')
    o.append(tab(['lot', 'fiche 1', 'fiche 2', '`annotateur` écrit dans les fiches (fiche 1 ; fiche 2)'],
                 [[l['lot'], l['annotateurs']['fiche_1'], l['annotateurs']['fiche_2'], '%s ; %s' % (' / '.join(l['annotateur_declare_dans_les_fiches'][l['annotateurs']['fiche_1']]),
                                                                                                    ' / '.join(l['annotateur_declare_dans_les_fiches'][l['annotateurs']['fiche_2']]))] for l in lots]))
    o.append('## Entrées\n')
    o.append('Les empreintes sont dans `MANIFESTE.json`. Fiches lues : %s.\n' % ', '.join(sorted(k for k in entrees if k.endswith('fiches.json'))))
    return '\n'.join(o) + '\n'


def lister_fichiers(racine, exclure=()):
    racine = pathlib.Path(racine)
    return sorted(p for p in racine.rglob('*') if p.is_file() and p.relative_to(racine).as_posix() not in exclure)


def lire_selection(texte):
    """`--lots` : « 01-06 » ou « 01,02,05 » (ou un mélange). None : tous les lots disponibles. Un numéro hors de 01 à 10 est une erreur."""
    if not texte:
        return None
    out = set()
    for part in texte.split(','):
        m = re.fullmatch(r'(\d{2})(?:-(\d{2}))?', part.strip())
        if not m:
            raise SystemExit('--lots : « %s » illisible (attendu : 01-06 ou 01,02)' % part)
        a, b = int(m.group(1)), int(m.group(2) or m.group(1))
        out |= {'%02d' % k for k in range(a, b + 1)}
    if not out <= set(LOTS):
        raise SystemExit('--lots : lots inconnus %s' % sorted(out - set(LOTS)))
    return out


def preparer(lots_dir, sortie, commande, selection=None):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    cle_chemin = lots_dir / 'cle_lots.tsv'
    cle = ACC.lire_cle(cle_chemin)
    dispo, ignores = [], []
    for num, (a1, a2) in LOTS.items():
        if selection is not None and num not in selection:
            ignores.append({'lot': num, 'annotateurs': [a1, a2], 'raison': 'hors de la sélection demandée (--lots)'})
            continue
        absents = [a for a in (a1, a2) if not (lots_dir / 'annotations_initiales' / a / 'fiches.json').exists()]
        if not (lots_dir / ('lot_%s' % num) / 'feuille_1.md').exists():
            absents.append('feuille_1.md')
        if absents:
            ignores.append({'lot': num, 'annotateurs': [a1, a2], 'raison': 'absent : ' + ', '.join(absents) + ' (lot non annoté ou en cours d\'annotation)'})
        else:
            dispo.append((num, a1, a2))
    if not dispo:
        raise SystemExit('aucun lot disponible')
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='prep_adjudication_'))
    try:
        lots, comptes, par_lot = [], {}, {}
        for num, a1, a2 in dispo:
            lot, f1, f2, feuille = traiter_lot(lots_dir, num, a1, a2, cle, tmp / ('lot_' + num))
            lots.append(lot)
            comptes[num] = comptes_lot(lot)
            par_lot[num] = (f1, f2, feuille)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    # --- sorties : on remplace seulement ce que l'outil écrit
    for nom in ('releve', 'paquets', 'inclusion'):
        if (sortie / nom).exists():
            shutil.rmtree(sortie / nom)
    for nom in ('RELEVE.md', 'correspondance_xy.tsv', 'MANIFESTE.json', 'SHA256SUMS.txt'):
        if (sortie / nom).exists():
            (sortie / nom).unlink()
    sortie.mkdir(parents=True, exist_ok=True)
    corr = ['id\tlot\tX\tY']
    for lot in lots:
        num = lot['lot']
        a1, a2 = lot['annotateurs']['fiche_1'], lot['annotateurs']['fiche_2']
        f1, f2, feuille = par_lot[num]
        ecrire(sortie / 'releve' / ('releve_lot_%s.json' % num), json_txt({**lot, 'comptes': comptes[num]}))
        a_adj = [u for u in lot['unites'] if u['a_adjuger']]
        index = ['# Phase 1 : feuilles du lot %s, dans l\'ordre de présentation\n' % num,
                 'Ordre tiré par sha256("%s" + id), croissant. Un fichier par unité : `phase1/<id>.md`.\n' % PREFIXE_PHASE1]
        for k, u in enumerate(sorted(a_adj, key=lambda u: cle_ordre_phase1(u['id'])), 1):
            i = u['id']
            ecrire(sortie / 'paquets' / ('lot_%s' % num) / 'phase1' / (i + '.md'), feuille[i])
            index.append('%d. %s' % (k, i))
            fiche_x, fiche_y = ((f1[i], f2[i]) if u['tirage']['fiche_1_est'] == 'X' else (f2[i], f1[i]))
            gx, gy = dict(fiche_x, annotateur='X'), dict(fiche_y, annotateur='Y')
            d2 = sortie / 'paquets' / ('lot_%s' % num) / 'phase2' / i
            ecrire(d2 / 'fiche_X.json', json_txt(gx))
            ecrire(d2 / 'fiche_Y.json', json_txt(gy))
            ecrire(d2 / 'releve.md', rendre_releve_phase2(u))
            corr.append('%s\t%s\t%s\t%s' % (i, num, a1 if u['tirage']['fiche_1_est'] == 'X' else a2, a2 if u['tirage']['fiche_1_est'] == 'X' else a1))
        ecrire(sortie / 'paquets' / ('lot_%s' % num) / 'index_phase1.md', '\n'.join(index) + '\n')
    ecrire(sortie / 'inclusion' / 'paires_evaluees.json', json_txt(paires_evaluees(lots)))
    ecrire(sortie / 'inclusion' / 'unites_sorties.json', json_txt(unites_sorties(lots)))
    corr_lignes = [corr[0]] + sorted(corr[1:], key=lambda l: (l.split('\t')[1], l.split('\t')[0]))
    ecrire(sortie / 'correspondance_xy.tsv', '\n'.join(corr_lignes) + '\n')
    entrees = {'cle_lots.tsv': sha256_fichier(cle_chemin), 'annotations_initiales/SHA256SUMS.txt': sha256_fichier(lots_dir / 'annotations_initiales' / 'SHA256SUMS.txt')}
    for num, a1, a2 in dispo:
        for a in (a1, a2):
            entrees['annotations_initiales/%s/fiches.json' % a] = sha256_fichier(lots_dir / 'annotations_initiales' / a / 'fiches.json')
        entrees['lot_%s/feuille_1.md' % num] = sha256_fichier(lots_dir / ('lot_%s' % num) / 'feuille_1.md')
    ecrire(sortie / 'RELEVE.md', rendre_releve_md(lots, ignores, comptes, entrees))
    sha_interp, commit_interp = CI.empreintes_interprete()
    scripts = {'preparer_adjudication.py': sha256_fichier(pathlib.Path(__file__).resolve()), 'comparateur_inclusion.py': sha256_fichier(CI.__file__), 'accord_lots_v21.py': sha256_fichier(ACC.__file__),
               'accord_pilote_v2.py': sha256_fichier(V2.__file__), 'accord_pilote.py': sha256_fichier(V1.__file__), 'controle_conformite.py': sha256_fichier(OUTIL_CONFORMITE)}
    reglements = {'GUIDE_ADJUDICATION.md': sha256_fichier(GUIDE_ADJUDICATION), 'ERRATA_GUIDE_V2_1.md': sha256_fichier(ERRATA)}
    total = collections.OrderedDict((k, sum(comptes[l['lot']][k] for l in lots)) for k in comptes[lots[0]['lot']])
    manifeste = {
        'commandes': [commande,
                      'python3 -I %s --fiches <annotations_initiales/LETTRE/fiches.json> --sortie <dossier temporaire>   (une fois par annotateur des lots traités)' % OUTIL_CONFORMITE],
        'environnement': 'LANG=C.UTF-8 LC_ALL=C.UTF-8 ; python3 -I',
        'graine': {'tirage_xy': 'sha256("%s" + id), premier octet pair : la fiche 1 du lot est X, sinon elle est Y' % PREFIXE_XY,
                   'ordre_phase1': 'sha256("%s" + id), ordre croissant de l\'empreinte hexadécimale' % PREFIXE_PHASE1,
                   'prefixe_xy': PREFIXE_XY, 'prefixe_ordre_phase1': PREFIXE_PHASE1},
        'entrees_sha256': entrees, 'scripts_sha256': scripts, 'reglement_sha256': reglements,
        'comparateur_inclusion': {'interpreteur': 'semantique_reference/inclusion.py (langage de référence nr-1), lu en lecture seule dans le worktree de la branche claude/banc-compilation-v0',
                                  'racine': str(CI.RACINE_INTERPRETE), 'commit': commit_interp, 'modules_sha256': sha_interp, 'lexique': 'K vide',
                                  'budgets': {'max_selections': CI.MAX_SELECTIONS, 'max_atomes_par_selection': CI.MAX_ATOMES, 'max_variables': CI.MAX_VARIABLES},
                                  'sortes_mixtes_admises': CI.SORTES_MIXTES_ADMISES},
        'lots_traites': [{'lot': l['lot'], 'fiche_1': l['annotateurs']['fiche_1'], 'fiche_2': l['annotateurs']['fiche_2']} for l in lots],
        'lots_ignores': ignores, 'effectifs_par_lot': comptes, 'effectifs_total': total,
        'regles': ['GUIDE_ADJUDICATION.md § 1, § 2, § 3.1, § 4.4, § 6', 'ERRATA_GUIDE_V2_1.md E-3 (écart de clé : marqué, non retiré)',
                   'ERRATA_GUIDE_V2_1.md E-5 (motif conformité, décision de l\'orchestrateur)',
                   'GUIDE_ADJUDICATION.md § 2, point 3 (comparateur d\'inclusion) ; GUIDE_ANNOTATION.md § 7.1, § 7.2',
                   'décisions de l\'orchestrateur : motifs « sorte » (sortes des référents correspondants) et « ecart_q_ref » (le `q_ref` doit dire Φ) sur les paires appariées par inclusion']}
    ecrire(sortie / 'MANIFESTE.json', json_txt(manifeste))
    ecrire_sommes(sortie)
    return lots, ignores, comptes


def paires_evaluees(lots):
    """Toutes les paires de lectures évaluées par le comparateur d'inclusion (celles qui restent après l'identité de Φ), avec leur preuve : les deux `q_ref`, leurs traductions
    (écriture lisible, et JSON nr-1 passé à l'interpréteur), les deux sens d'inclusion et le verdict. `appariee` : la paire a servi à l'appariement des lectures."""
    out = []
    for lot in lots:
        for u in lot['unites']:
            appariees = {(p['X'], p['Y']) for p in u['lectures']['equivalentes_par_inclusion']}
            for p in u['lectures']['paires_evaluees']:
                out.append({'lot': lot['lot'], 'unite': u['id'], 'notation': u['notation'], **p, 'appariee': (p['lecture_X'], p['lecture_Y']) in appariees})
    out.sort(key=lambda d: (d['lot'], d['unite'], d['lecture_X'], d['lecture_Y']))
    return out


def unites_sorties(lots):
    """Les unités qui sortent de l'adjudication par le comparateur d'inclusion (tous leurs motifs tombent), avec, pour chacune, la preuve de chaque paire : les lectures
    de Φ identique, et les paires évaluées avec les deux `q_ref` traduites et le verdict."""
    out = []
    for lot in lots:
        for u in lot['unites']:
            if not u['sortie_par_inclusion']:
                continue
            L = u['lectures']
            appariees = {(p['X'], p['Y']) for p in L['equivalentes_par_inclusion']}
            out.append({'lot': lot['lot'], 'unite': u['id'], 'notation': u['notation'], 'langue': u['langue'], 'motifs_avant_inclusion': u['avant_inclusion']['motifs'], 'motifs_apres': u['motifs'],
                        'conformite': {c: u['conformite'][c]['verdict'] for c in ('X', 'Y')}, 'ecart_cle_E3': u['ecart_cle_E3'],
                        'lectures_phi_identique': L['equivalentes'], 'lectures_equivalentes_par_inclusion': L['equivalentes_par_inclusion'],
                        'paires_evaluees': [{**p, 'appariee': (p['lecture_X'], p['lecture_Y']) in appariees} for p in L['paires_evaluees']]})
    return out


def ecrire_sommes(sortie):
    sortie = pathlib.Path(sortie)
    lignes = ['%s  %s' % (sha256_fichier(p), p.relative_to(sortie).as_posix()) for p in lister_fichiers(sortie)
              if p.relative_to(sortie).parts[0] in ('releve', 'paquets', 'inclusion') or p.relative_to(sortie).as_posix() in ('RELEVE.md', 'correspondance_xy.tsv', 'MANIFESTE.json')]
    lignes.sort(key=lambda l: l.split('  ', 1)[1])
    ecrire(sortie / 'SHA256SUMS.txt', '\n'.join(lignes) + '\n')


# ------------------------------------------------------------------------------------------------------------------------ contrôles

def somme_dossier(racine):
    racine = pathlib.Path(racine)
    return {p.relative_to(racine).as_posix(): sha256_fichier(p) for p in lister_fichiers(racine)
            if p.relative_to(racine).parts[0] in ('releve', 'paquets', 'inclusion') or p.relative_to(racine).as_posix() in ('RELEVE.md', 'correspondance_xy.tsv', 'MANIFESTE.json', 'SHA256SUMS.txt')}


def controle_anonymat(sortie):
    """Aucune lettre d'annotateur autre que X, Y comme étiquette d'annotateur dans paquets/ : (a) le champ `annotateur` des fiches ; (b) dans le texte des fiches,
    une mention « annotateur(s) <lettre> » ou « fiche <lettre> » ; (c) dans les relevés et index, tout jeton formé d'une seule majuscule autre que X, Y."""
    paquets = pathlib.Path(sortie) / 'paquets'
    lettres = sorted({a for ab in LOTS.values() for a in ab} - {'X', 'Y'})
    L = ''.join(lettres)
    problemes = []
    for p in sorted(paquets.rglob('*')):
        if not p.is_file():
            continue
        rel = p.relative_to(paquets).as_posix()
        texte = p.read_text(encoding='utf-8')
        if p.suffix == '.json':
            f = json.loads(texte)
            attendu = 'X' if p.name == 'fiche_X.json' else 'Y'
            if f.get('annotateur') != attendu:
                problemes.append((rel, 'champ annotateur = %r (attendu %r)' % (f.get('annotateur'), attendu)))
            for m in re.finditer(r'(?i)\b(annotateurs?|annotator)\s*[:=]?\s*[«"\']?\s*(?:annotateur_)?([%s])\b' % L, texte):
                problemes.append((rel, 'mention : %r' % m.group(0)))
            for m in re.finditer(r'\bfiches?\s+([%s])\b' % L, texte):
                problemes.append((rel, 'mention : %r' % m.group(0)))
            if re.search(r'annotateur_[A-Za-z]\b', texte):
                problemes.append((rel, 'étiquette annotateur_<lettre>'))
        elif p.name == 'releve.md' or p.name == 'index_phase1.md':
            propre = re.sub(r'«[^»]*»', '', texte)                       # les citations des fiches (initiales de la notation, etc.) ne sont pas des étiquettes
            propre = re.sub(r'^# .*$', '', propre, flags=re.M)           # le titre porte la notation de l'unité
            for m in re.finditer(r'(?<![\w\-])([%s])(?![\w\-])' % L, propre):
                problemes.append((rel, 'jeton %r' % m.group(0)))
    return problemes


ID_UNITE = re.compile(r'^[0-9a-f]{8}$')


def controle_mots(sortie):
    """Les mots interdits dans paquets/, sans casse. Chaque occurrence est rangée par son origine : `feuille` (copie de feuille_1.md : libellé Iconclass), `fiche`
    (texte d'un annotateur, conservé), `outil` (texte produit par l'outil), et par sa nature : mot entier, ou fragment d'un mot plus long (le mot en entier est alors
    donné ; un identifiant d'unité de 8 chiffres hexadécimaux est signalé comme tel). Une occurrence d'origine `outil` est une anomalie, sauf dans un identifiant d'unité."""
    paquets = pathlib.Path(sortie) / 'paquets'
    hits = []
    for p in sorted(paquets.rglob('*')):
        if not p.is_file():
            continue
        rel = p.relative_to(paquets).as_posix()
        origine = 'feuille' if '/phase1/' in rel and p.suffix == '.md' else 'fiche' if p.suffix == '.json' else 'outil'
        texte = p.read_text(encoding='utf-8')
        for mot in MOTS_INTERDITS:
            for m in re.finditer(re.escape(mot), texte, re.I):
                a, b = m.start(), m.end()
                while a > 0 and (texte[a - 1].isalnum() or texte[a - 1] == '_'):
                    a -= 1
                while b < len(texte) and (texte[b].isalnum() or texte[b] == '_'):
                    b += 1
                token = texte[a:b]
                nature = 'mot entier' if token.lower() == mot.lower() else 'identifiant d\'unité' if ID_UNITE.match(token) else 'fragment d\'un mot plus long'
                hits.append({'fichier': rel, 'mot': mot, 'origine': origine, 'token': token, 'nature': nature,
                             'anomalie': origine == 'outil' and nature != 'identifiant d\'unité'})
    return hits


PREFIXE_CONTROLE_INCLUSION = 'controle-inclusion-v1|'
N_CONTROLE_INCLUSION = 20


def phi_lisible(lecture):
    """Φ d'une lecture, en clair : un élément par ligne (schema_controle), sans les `mots`."""
    phi = lecture['phi']
    if phi['forme'] == 'schema_controle':
        return ['%s %s [%s] %s' % (e['id'], e['nature'], e['marque'], ' '.join('%s=%s' % (k, json.dumps(v, ensure_ascii=False)) for k, v in e.items()
                                                                               if k not in ('id', 'nature', 'marque', 'mots'))) for e in phi['elements']]
    return [json.dumps(phi.get('formule'), ensure_ascii=False)]


def tirage_controle_inclusion(paires):
    """Les N_CONTROLE_INCLUSION paires équivalentes par inclusion et appariées, tirées au sort : tri par sha256(graine fixe + lot, unité, lectures), les N premières."""
    candidates = [p for p in paires if p['statut'] == 'equivalente_par_inclusion' and p['appariee']]
    cle = lambda p: hashlib.sha256((PREFIXE_CONTROLE_INCLUSION + '|'.join((p['lot'], p['unite'], p['lecture_X'], p['lecture_Y']))).encode('utf-8')).hexdigest()
    return sorted(candidates, key=cle)[:N_CONTROLE_INCLUSION], len(candidates)


def controles_inclusion(lots_dir, sortie, o):
    """Sections 7 à 9 de CONTROLES.md. Retourne ok."""
    ok = True
    paires = json.loads((sortie / 'inclusion' / 'paires_evaluees.json').read_text(encoding='utf-8'))
    sorties = json.loads((sortie / 'inclusion' / 'unites_sorties.json').read_text(encoding='utf-8'))
    # 7. traductions relues
    S = CI.SR.syntaxe
    n_ok, ecarts = 0, []
    for p in paires:
        if 'traduction_X_json' not in p:
            continue
        FX = CI.SR.json_concret.lire_formule(p['traduction_X_json'])
        FY = CI.SR.json_concret.lire_formule(p['traduction_Y_json'])
        vxy, _ = CI._comparer_un_sens(FX, p['sortes_X'], FY, p['sortes_Y'])
        vyx, _ = CI._comparer_un_sens(FY, p['sortes_Y'], FX, p['sortes_X'])
        if (vxy, vyx) == (p['inclusion_X_dans_Y'], p['inclusion_Y_dans_X']):
            n_ok += 1
        else:
            ecarts.append('%s/%s %s-%s' % (p['lot'], p['unite'], p['lecture_X'], p['lecture_Y']))
    ok &= not ecarts
    o.append('## 7. Comparateur d\'inclusion : les traductions écrites sont celles qui ont été comparées\n')
    o.append('Pour les %d paires traduites (`inclusion/paires_evaluees.json`), les formules nr-1 écrites en JSON sont relues par `json_concret.lire_formule` et recomparées dans les deux sens : '
             'verdicts identiques pour %d paires ; écarts : %s.\n' % (sum(1 for p in paires if 'traduction_X_json' in p), n_ok, ', '.join(ecarts) or 'aucun'))
    # 8. cohérence avec les sorties d'avant
    avant = sortie / 'avant_inclusion'
    o.append('## 8. Cohérence avec les sorties d\'avant le comparateur (`avant_inclusion/`)\n')
    if not (avant / 'releve').exists():
        o.append('`avant_inclusion/` est absent : la cohérence n\'est PAS vérifiée.\n')
        ok = False
    else:
        pb = []
        corr_avant = {l.split('\t')[0]: l for l in (avant / 'correspondance_xy.tsv').read_text(encoding='utf-8').split('\n')[1:] if l}
        corr_new = {l.split('\t')[0]: l for l in (sortie / 'correspondance_xy.tsv').read_text(encoding='utf-8').split('\n')[1:] if l}
        sortis = {u['unite'] for u in sorties}
        n_unites, sans_avant = 0, []
        for ch in sorted((sortie / 'releve').glob('releve_lot_*.json')):
            nouv = json.loads(ch.read_text(encoding='utf-8'))
            if not (avant / 'releve' / ch.name).exists():          # un lot que l'outil d'avant n'avait pas traité : pas d'état d'avant à comparer (dit plus bas)
                sans_avant.append(nouv['lot'])
                for u in nouv['unites']:
                    if (u['sortie_par_inclusion']) != (u['id'] in sortis) or (u['sortie_par_inclusion'] and (sortie / 'paquets' / ('lot_' + nouv['lot']) / 'phase2' / u['id']).exists()):
                        pb.append('%s : sortie incohérente' % u['id'])
                continue
            anc = json.loads((avant / 'releve' / ch.name).read_text(encoding='utf-8'))
            ancu = {u['id']: u for u in anc['unites']}
            for u in nouv['unites']:
                n_unites += 1
                a = ancu[u['id']]
                if u['avant_inclusion']['motifs'] != a['motifs'] or u['a_adjuger_avant_inclusion'] != a['a_adjuger']:
                    pb.append('%s : motifs ou statut d\'avant recalculés différents' % u['id'])
                for k in ('constructions', 'ambiguite', 'marquage', 'conformite', 'tirage'):          # ces motifs ne changent pas
                    if u[k] != a[k]:
                        pb.append('%s : `%s` a changé' % (u['id'], k))
                if (u['id'] in sortis) != (u['sortie_par_inclusion']):
                    pb.append('%s : liste des sorties incohérente' % u['id'])
                if u['a_adjuger'] != (u['id'] in corr_new) or (u['a_adjuger_avant_inclusion'] != (u['id'] in corr_avant)):
                    pb.append('%s : correspondance X/Y incohérente avec le statut' % u['id'])
                if u['id'] in corr_new and corr_new[u['id']] != corr_avant.get(u['id']):
                    pb.append('%s : tirage X/Y changé' % u['id'])
                if u['sortie_par_inclusion'] and (sortie / 'paquets' / ('lot_' + nouv['lot']) / 'phase2' / u['id']).exists():
                    pb.append('%s : paquet non retiré' % u['id'])
                if not u['sortie_par_inclusion'] and u['a_adjuger'] and not (sortie / 'paquets' / ('lot_' + nouv['lot']) / 'phase2' / u['id'] / 'releve.md').exists():
                    pb.append('%s : paquet absent' % u['id'])
        ok &= not pb
        o.append('Pour les %d unités : les motifs d\'avant, recalculés sans le comparateur, sont ceux du relevé d\'avant ; constructions, ambiguïté, marquage, conformité et tirage X/Y sont inchangés ; '
                 'les %d unités sorties n\'ont plus de paquet, les autres à adjuger en ont un ; le tirage X/Y des unités restantes est celui d\'avant. Écarts : %s.\n' % (
                     n_unites, len(sortis & {u['id'] for l in sorted((sortie / 'releve').glob('releve_lot_*.json')) if json.loads(l.read_text(encoding='utf-8'))['lot'] not in sans_avant
                                             for u in json.loads(l.read_text(encoding='utf-8'))['unites']}), '; '.join(pb) or 'aucun'))
        if sans_avant:
            o.append('Lots sans état d\'avant (l\'outil d\'avant ne les avait pas traités ; `avant_inclusion/` ne les contient pas) : %s. Pour eux, seuls les motifs recalculés sans le comparateur '
                     '(`avant_inclusion.motifs` du relevé) servent de référence, et la liste des unités sorties est vérifiée contre l\'absence de paquet.\n' % ', '.join(sans_avant))
    # 9. le contrôle de sûreté
    tirees, total = tirage_controle_inclusion(paires)
    o.append('## 9. Contrôle de sûreté : %d paires équivalentes par inclusion, tirées au sort, pour la relecture de l\'orchestrateur\n' % len(tirees))
    o.append('Tirage : parmi les %d paires appariées par inclusion, tri croissant par sha256("%s" + lot|unité|lecture X|lecture Y), les %d premières (graine fixe, reproductible). '
             'Pour chacune : Φ de X, Φ de Y (en clair, sans les `mots`), les `q_ref` de X et de Y, leur traduction (la formule nr-1 passée à l\'interpréteur : `?v` une variable, `pred(args):type=valeur`, '
             '`type(?e):evt:…` un événement), les sortes, et le verdict. « Φ identique hors sorte » : les deux Φ ne diffèrent que par la `sorte` des référents, que les `q_ref` ne disent pas. '
             'Les noms ne portent que X et Y.\n' % (total, PREFIXE_CONTROLE_INCLUSION, len(tirees)))
    cache = {}
    for k, p in enumerate(tirees, 1):
        a1, a2 = LOTS[p['lot']]
        ax, ay = (a1, a2) if fiche1_est_x(p['unite']) else (a2, a1)
        lecs = {}
        for cote, a_, lid in (('X', ax, p['lecture_X']), ('Y', ay, p['lecture_Y'])):
            if a_ not in cache:
                cache[a_] = {f['unite']['id']: f for f in V1.lire_json(lots_dir / 'annotations_initiales' / a_ / 'fiches.json')}
            lecs[cote] = next(l for l in cache[a_][p['unite']]['lectures'] if l['id'] == lid)
        o.append('### %d. unité %s (lot %s, %s) : X %s, Y %s%s\n' % (k, p['unite'], p['lot'], p['notation'], p['lecture_X'], p['lecture_Y'],
                                                                 ' ; l\'unité sort de l\'adjudication' if p['unite'] in {u['unite'] for u in sorties} else ' ; l\'unité reste à adjuger (autre motif)'))
        for cote in ('X', 'Y'):
            o.append('- Φ %s :' % cote)
            o += ['  - `%s`' % l for l in phi_lisible(lecs[cote])]
        o.append('- `q_ref` X : `%s`' % p['q_ref_X'])
        o.append('- `q_ref` Y : `%s`' % p['q_ref_Y'])
        o.append('- traduction X : `%s` ; sortes : %s' % (p['traduction_X'], json.dumps(p['sortes_X'], ensure_ascii=False)))
        o.append('- traduction Y : `%s` ; sortes : %s' % (p['traduction_Y'], json.dumps(p['sortes_Y'], ensure_ascii=False)))
        ev = ['%s : %s' % (c, ('mots de Φ absents du `q_ref` %s ; mots du `q_ref` absents de Φ %s' % (e['phi_sans_q_ref'], e['q_ref_sans_phi'])) if e['phi_sans_q_ref'] or e['q_ref_sans_phi'] else 'aucun écart')
              for c, e in (('X', p.get('ecart_vocabulaire_X')), ('Y', p.get('ecart_vocabulaire_Y'))) if e is not None]
        o.append('- verdict : X ⊆ Y : %s ; Y ⊆ X : %s ; Φ identique hors sorte : %s' % (p['inclusion_X_dans_Y'], p['inclusion_Y_dans_X'], p.get('phi_identique_hors_sorte')))
        o.append('- écart de vocabulaire entre Φ et son `q_ref` (information) : %s\n' % ' ; '.join(ev))
    # 10. avant / après / sorties
    lots_json = [json.loads(ch.read_text(encoding='utf-8')) for ch in sorted((sortie / 'releve').glob('releve_lot_*.json'))]
    cols = [('unites', 'unités'), ('a_adjuger_avant_inclusion', 'à adjuger avant le comparateur'), ('a_adjuger', 'à adjuger après'), ('sorties_par_inclusion', 'sorties'),
            ('sorte_seul', 'dont à adjuger par le seul motif sorte'), ('ecart_q_ref_seul', 'dont par le seul motif écart `q_ref`/Φ'), ('sorte_et_ecart_q_ref_seuls', 'dont par les deux seuls'),
            ('a_adjuger_sans_motifs_sorte_ecart', 'à adjuger sans ces deux motifs (état précédent)')]
    o.append('## 10. Unités à adjuger : avant le comparateur, après, sorties (par lot)\n')
    rows = [[l['lot']] + [l['comptes'][k] for k, _ in cols] for l in lots_json]
    rows.append(['total'] + [sum(l['comptes'][k] for l in lots_json) for k, _ in cols])
    o.append(V1.table_md(['lot'] + [t for _, t in cols], rows))
    o.append('Une unité sort quand elle était à adjuger avant le comparateur et que tous ses motifs tombent (aucun motif, aucune conformité). Les unités qui sortent, par lot :\n')
    for l in lots_json:
        o.append('- lot %s (%d) : %s' % (l['lot'], len([u for u in l['unites'] if u['sortie_par_inclusion']]), ', '.join(u['id'] for u in l['unites'] if u['sortie_par_inclusion']) or 'aucune'))
    o.append('')
    # 11. information : sortes mixtes
    avant_opt = CI.SORTES_MIXTES_ADMISES
    try:
        CI.SORTES_MIXTES_ADMISES = True
        CI._CACHE.clear()
        chg = collections.Counter()
        for p in paires:
            if p['code'] == 'classe' or p['code'] == 'q_ref_absent':
                continue
            r = CI.juger_paire(p['classe_X'], p['q_ref_X'], p['classe_Y'], p['q_ref_Y'])
            if r['statut'] != p['statut']:
                chg[(p['statut'], r['statut'])] += 1
    finally:
        CI.SORTES_MIXTES_ADMISES = avant_opt
        CI._CACHE.clear()
    o.append('## 11. Information : variables d\'événement employées comme référents (non retenu)\n')
    o.append('`SORTES_MIXTES_ADMISES = %s` (décision de l\'orchestrateur : les `q_ref` qui emploient une variable d\'événement comme référent restent « à juger » ; noté pour la version 2.2 du guide). '
             'Mesure, à titre d\'information seulement, avec l\'option activée sur les %d paires éligibles : %s.\n' % (
                 avant_opt, sum(1 for p in paires if p['code'] not in ('classe', 'q_ref_absent')),
                 ', '.join('%d paire(s) passeraient de « %s » à « %s »' % (n, a, b) for (a, b), n in sorted(chg.items())) or 'aucun changement'))
    return ok


def lancer_controles(lots_dir, sortie, lots=None):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    env = dict(os.environ, LANG='C.UTF-8', LC_ALL='C.UTF-8')
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='ctrl_adjudication_'))
    o = ['# Contrôles de `preparer_adjudication.py`\n']
    if lots:
        o.append('Lots traités : %s (`--lots %s`).\n' % (lots, lots))
    ok = True
    try:
        sums = []
        for k, seed in enumerate(('1', '2')):
            d = tmp / ('run%d' % k)
            p = subprocess.run([sys.executable, '-I', str(pathlib.Path(__file__).resolve()), 'preparer', '--lots-dir', str(lots_dir), '--sortie', str(d)] + (['--lots', lots] if lots else []),
                               capture_output=True, text=True, env=dict(env, PYTHONHASHSEED=seed))
            if p.returncode != 0:
                raise SystemExit('exécution %d échouée : %s' % (k, p.stderr))
            sums.append(somme_dossier(d))
        officiel = somme_dossier(sortie)
        c1, c2 = sums[0] == sums[1], sums[0] == officiel
        ok &= c1 and c2
        o.append('## 1. Déterminisme\n')
        o.append('Deux exécutions de `preparer` en processus séparés (PYTHONHASHSEED = 1 puis 2) : %d fichiers ; sorties identiques entre elles : **%s** ; identiques aux sorties publiées : **%s**.\n' % (
            len(sums[0]), 'oui' if c1 else 'NON', 'oui' if c2 else 'NON'))
        if not c2:
            o.append('Différences avec les sorties publiées : %s\n' % ', '.join(sorted(set(sums[0]) ^ set(officiel) | {k for k in sums[0] if k in officiel and sums[0][k] != officiel[k]})[:20]))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    attendu = [l.split('  ', 1) for l in (sortie / 'SHA256SUMS.txt').read_text(encoding='utf-8').split('\n') if l]
    mauvais = [n for s, n in attendu if not (sortie / n).exists() or sha256_fichier(sortie / n) != s]
    ok &= not mauvais
    o.append('## 2. Sommes des sorties (`SHA256SUMS.txt`)\n')
    o.append('%d fichiers vérifiés ; non conformes : %s.\n' % (len(attendu), ', '.join(mauvais) or 'aucun'))
    pb = controle_anonymat(sortie)
    ok &= not pb
    o.append('## 3. Anonymat : aucune lettre d\'annotateur dans `paquets/`\n')
    n_json = sum(1 for p in (sortie / 'paquets').rglob('fiche_*.json'))
    o.append('Contrôles : champ `annotateur` des %d fiches (X ou Y seulement) ; mentions « annotateur <lettre> » et « fiche <lettre> » dans leur texte ; étiquettes `annotateur_<lettre>` ; '
             'jetons d\'une seule majuscule (lettres des annotateurs des lots 01 à 10, hors X et Y) dans le texte propre des `releve.md` (titre et citations entre « » exclus : initiales de la notation) et des index. Problèmes : %s.\n' % (
                 n_json, 'aucun' if not pb else ''))
    for r, m in pb:
        o.append('- `%s` : %s' % (r, m))
    hits = controle_mots(sortie)
    anom = [h for h in hits if h['anomalie']]
    ok &= not anom
    o.append('## 4. Mots interdits dans `paquets/` (%s)\n' % ', '.join('`%s`' % m for m in MOTS_INTERDITS))
    o.append('Recherche sans casse. Origine `feuille` : copie verbatim de `feuille_1.md` (libellé Iconclass) ; `fiche` : texte écrit par un annotateur, conservé tel quel ; `outil` : texte produit '
             'par l\'outil. Occurrences : %d, dont **mot entier : %d** ; anomalies (origine `outil`, hors identifiant d\'unité) : **%d**.\n' % (
                 len(hits), sum(1 for h in hits if h['nature'] == 'mot entier'), len(anom)))
    groupes = collections.defaultdict(set)
    for h in hits:
        groupes[(h['origine'], h['mot'], h['nature'], h['token'])].add(h['fichier'])
    if not groupes:
        o.append('Aucune occurrence.\n')
    else:
        o.append(V1.table_md(['origine', 'mot interdit', 'nature', 'mot ou identifiant contenant', 'fichiers'],
                             [[g[0], g[1], g[2], g[3], len(f)] for g, f in sorted(groupes.items())]))
    attendu = [l.split('  ', 1) for l in (lots_dir / 'annotations_initiales' / 'SHA256SUMS.txt').read_text(encoding='utf-8').split('\n') if l]
    bad = [n for s, n in attendu if sha256_fichier(lots_dir / 'annotations_initiales' / n) != s]
    ok &= not bad
    o.append('## 5. Sommes de `annotations_initiales/SHA256SUMS.txt`\n')
    o.append('%d fichiers vérifiés ; non conformes : %s.\n' % (len(attendu), ', '.join(bad) or 'aucun'))
    # 6. les fiches X et Y sont les fiches des annotateurs, au seul champ `annotateur` près ; la feuille est copiée telle quelle
    src, ecarts = {}, []
    corr = [l.split('\t') for l in (sortie / 'correspondance_xy.tsv').read_text(encoding='utf-8').split('\n')[1:] if l]
    for i, lot, ax, ay in corr:
        for cote, a_ in (('X', ax), ('Y', ay)):
            if a_ not in src:
                src[a_] = {f['unite']['id']: f for f in V1.lire_json(lots_dir / 'annotations_initiales' / a_ / 'fiches.json')}
            f = json.loads((sortie / 'paquets' / ('lot_' + lot) / 'phase2' / i / ('fiche_%s.json' % cote)).read_text(encoding='utf-8'))
            if dict(f, annotateur=None) != dict(src[a_][i], annotateur=None) or f['annotateur'] != cote:
                ecarts.append('%s fiche_%s' % (i, cote))
        feuille = decouper_feuille((lots_dir / ('lot_' + lot) / 'feuille_1.md').read_text(encoding='utf-8'))[i]
        if (sortie / 'paquets' / ('lot_' + lot) / 'phase1' / (i + '.md')).read_text(encoding='utf-8') != feuille:
            ecarts.append('%s phase1' % i)
        if fiche1_est_x(i) != (ax == LOTS[lot][0]):
            ecarts.append('%s tirage X/Y' % i)
    ok &= not ecarts
    o.append('## 6. Fiches X et Y, feuilles et tirage\n')
    o.append('Pour les %d unités de `correspondance_xy.tsv` : fiche X et fiche Y identiques à la fiche de l\'annotateur désigné, au champ `annotateur` près ; feuille de phase 1 identique à la section de '
             '`feuille_1.md` ; tirage X/Y conforme à la règle du premier octet de sha256("%s" + id). Écarts : %s.\n' % (len(corr), PREFIXE_XY, ', '.join(ecarts) or 'aucun'))
    ok &= controles_inclusion(lots_dir, sortie, o)
    o.append('## Résultat\n')
    o.append('**%s** (anonymat, déterminisme, sommes, absence de mot interdit produit par l\'outil, traductions relues, cohérence avec les sorties d\'avant). Les occurrences d\'origine `feuille` ou `fiche` sont signalées, non corrigées : '
             'les feuilles et les fiches sont conservées telles quelles.\n' % ('OK' if ok else 'ÉCHEC'))
    ecrire(sortie / 'CONTROLES.md', '\n'.join(o) + '\n')
    return ok


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('cmd', choices=['preparer', 'controles'])
    ap.add_argument('--lots-dir', default=str(LOTS_DIR_DEFAUT))
    ap.add_argument('--sortie', default=str(SORTIE_DEFAUT))
    ap.add_argument('--lots', default=None, help='restreint aux lots donnés (01-06 ou 01,02) ; défaut : tous les lots disponibles')
    a = ap.parse_args(argv)
    selection = lire_selection(a.lots)
    initialiser(pathlib.Path(a.lots_dir) / 'accord' / 'scripts' / 'accord_lots_v21.py')
    if a.cmd == 'preparer':
        lots, ignores, comptes = preparer(a.lots_dir, a.sortie, 'python3 -I outil/preparer_adjudication.py preparer --lots-dir %s%s [--sortie DOSSIER]' % (a.lots_dir, (' --lots ' + a.lots) if a.lots else ''),
                                          selection)
        for l in lots:
            c = comptes[l['lot']]
            print('lot %s : %d unités, %d à adjuger (conformité seule : %d)' % (l['lot'], c['unites'], c['a_adjuger'], c['conformite_seule']))
        for g in ignores:
            print('lot %s ignoré : %s' % (g['lot'], g['raison']))
    else:
        ok = lancer_controles(a.lots_dir, a.sortie, a.lots)
        print('controles : %s' % ('OK' if ok else 'ÉCHEC'))
        if not ok:
            sys.exit(1)


if __name__ == '__main__':
    main(sys.argv[1:])
