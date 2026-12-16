"""Préparation de l'adjudication des lots de développement du banc de compilation, guide v2.1 (GUIDE_ADJUDICATION.md).

    python3 -I preparer_adjudication.py preparer  [--lots-dir LOTS] [--sortie DOSSIER]
    python3 -I preparer_adjudication.py controles [--lots-dir LOTS] [--sortie DOSSIER]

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
          ou ensembles de `fonctions` différents ; (2) ambiguïté : `aucune` contre `intrinseque` ; (3) lectures : le comparateur d'inclusion
          n'est pas branché, donc deux lectures de Φ normalisé identique (sans marque) sont équivalentes et toute autre paire est « à juger » ;
          (4) représentabilité de deux lectures correspondantes ; (5) marquage d'un élément correspondant (désaccord mineur, compté à part).
          La confiance et le commentaire ne font pas de désaccord. Les précisions ne sont pas un point du § 2 : elles sont notées pour
          information (§ 4.2 bis : elles se jugent par leur effet sur Φ).
  § 3.1 : la feuille seule, sans mention du motif.
  § 4.4 : le relevé accompagne les fiches X et Y.
  § 6   : la correspondance X/Y sert aux comptes par annotateur.
  ERRATA_GUIDE_V2_1.md E-3 : écart de clé dû au schéma, même définition que accord_lots_v21.py (Φ non identique en brut, identique après
          normalisation « modulo la clé de notation ») : marqué, jamais retiré ; l'arbitre en décide.
  ERRATA_GUIDE_V2_1.md E-5 (décision de l'orchestrateur, complète le § 2) : une unité SANS désaccord dont une fiche est non_conforme ou
          indetermine au contrôle R-F1 va aussi à l'arbitre, avec le motif « conformité », marqué à part.
Déterministe : aucun horodatage, tris explicites, aucune dépendance à l'ordre d'un ensemble.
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
MOTIFS = ('constructions', 'ambiguite', 'lectures', 'representabilite', 'marquage')      # § 2, points 1 à 5 ; le 5e est mineur
MOTIFS_MAJEURS = MOTIFS[:4]
VERDICTS_A_ADJUGER = ('non_conforme', 'indetermine')                                          # E-5
MOTS_INTERDITS = ('strate', 'quota', 'F11', 'compilee', 'partielle')

ACC = V2 = V1 = None        # accord_lots_v21, accord_pilote_v2, accord_pilote (importés sans modification)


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
    return ACC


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
    """§ 2, point 3 (le comparateur d'inclusion n'est pas branché) : deux lectures de même forme normale de Φ, sans marque, sont équivalentes ; appariement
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


def ecart_cle_e3(fA, fB):
    """ERRATA E-3, même définition que ACC.mesurer_e3 : l'unité est concernée (clé de notation avec « , » ou « & »), son Φ n'est pas identique en brut
    et il l'est après la normalisation « modulo la clé »."""
    if not ACC.cles_derivees_e3(fA['unite']['notation']):
        return False
    a, _ = ACC.normaliser_e3(fA)
    b, _ = ACC.normaliser_e3(fB)
    return (not V2.comparer_phi_v2(fA, fB)[0]) and V2.comparer_phi_v2(a, b)[0]


def comparer_lectures(fA, fB, nA, nB):
    """§ 2, points 3, 4 et 5 sur les lectures."""
    paires, rA, rB = apparier_lectures(fA, fB)
    lA, lB = fA['lectures'], fB['lectures']
    a_juger, sans_candidate = [], []
    for i in rA:
        for j in rB:
            a_juger.append({**xy(nA, desc_lecture(lA[i]), desc_lecture(lB[j])),
                            'representabilite_differe': lA[i]['representabilite']['classe'] != lB[j]['representabilite']['classe']})
    if rA and not rB:       # des lectures de A, et aucune lecture de B restante pour former une paire : le relevé le dit, l'arbitre décide
        sans_candidate += [{'fiche': nA, 'lecture': desc_lecture(lA[i])} for i in rA]
    if rB and not rA:
        sans_candidate += [{'fiche': nB, 'lecture': desc_lecture(lB[j])} for j in rB]
    a_juger.sort(key=lambda p: (p['X']['id'], p['Y']['id']))
    sans_candidate.sort(key=lambda p: (p['fiche'], p['lecture']['id']))
    repr_, marq = [], []
    for i, j in paires:
        ca, cb = lA[i]['representabilite']['classe'], lB[j]['representabilite']['classe']
        if ca != cb:
            repr_.append({**xy(nA, {'lecture': lA[i]['id'], 'classe': ca}, {'lecture': lB[j]['id'], 'classe': cb})})
        if cle_marque(lA[i]) != cle_marque(lB[j]):
            marq.append({**xy(nA, {'lecture': lA[i]['id']}, {'lecture': lB[j]['id']}), 'elements_differents': detail_marquage(lA[i], lB[j], nA, nB),
                         'vu_par_accord_pilote_v2': V2.forme_normale_v2(lA[i], avec_marque=True) != V2.forme_normale_v2(lB[j], avec_marque=True)})
    repr_.sort(key=lambda d: (d['X']['lecture'], d['Y']['lecture']))
    marq.sort(key=lambda d: (d['X']['lecture'], d['Y']['lecture']))
    lect = {'n_X': len(lA) if nA == 'X' else len(lB), 'n_Y': len(lB) if nA == 'X' else len(lA),
            'equivalentes': sorted([xy(nA, lA[i]['id'], lB[j]['id']) for i, j in paires], key=lambda d: (d['X'], d['Y'])),
            'a_juger': a_juger, 'sans_candidate': sans_candidate}
    lect['desaccord'] = bool(rA or rB)
    return lect, repr_, marq


def comparer_unite(fA, fB, nA='X', nB='Y'):
    """Le relevé des désaccords d'une unité (§ 2). fA, fB : les deux fiches (fA est la fiche 1 du lot, qui fixe l'ordre de l'appariement, comme dans les scripts
    d'accord) ; nA, nB : leurs noms anonymes. Retourne un dict dont `motifs` liste, dans l'ordre du § 2, les points en désaccord."""
    assert fA['unite']['id'] == fB['unite']['id'], 'deux unités différentes'
    assert {nA, nB} == {'X', 'Y'}
    cons, infos_prec = comparer_constructions(fA, fB, nA, nB)
    lect, repr_, marq = comparer_lectures(fA, fB, nA, nB)
    amb = xy(nA, fA['ambiguite'], fB['ambiguite'])
    e3 = ecart_cle_e3(fA, fB)
    info = {'precisions_differentes': infos_prec}
    if e3:
        a, _ = ACC.normaliser_e3(fA)
        b, _ = ACC.normaliser_e3(fB)
        _, _, marq_e3 = comparer_lectures(a, b, nA, nB)
        info['marquage_modulo_cle_E3'] = len(marq_e3)
    lect['ecart_cle_E3'] = e3
    motifs = []
    if cons['desaccord']:
        motifs.append('constructions')
    if fA['ambiguite'] != fB['ambiguite']:
        motifs.append('ambiguite')
    if lect['desaccord']:
        motifs.append('lectures')
    if repr_:
        motifs.append('representabilite')
    if marq:
        motifs.append('marquage')
    return {'motifs': motifs, 'constructions': cons, 'ambiguite': {**amb, 'desaccord': fA['ambiguite'] != fB['ambiguite']},
            'lectures': lect, 'representabilite': repr_, 'marquage': marq, 'ecart_cle_E3': e3,
            'seul_ecart_cle_E3': e3 and motifs == ['lectures'], 'information': info}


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
    o.append('## 3. Lectures (le comparateur d\'inclusion n\'est pas branché : l\'identité de Φ normalisé, sans marque, tient lieu d\'équivalence)\n')
    o.append('X : %d lecture(s) ; Y : %d.\n' % (lect['n_X'], lect['n_Y']))
    if lect['equivalentes']:
        o.append('Équivalentes (Φ normalisé identique) : ' + ' ; '.join('X %s = Y %s' % (p['X'], p['Y']) for p in lect['equivalentes']) + '.\n')
    if not lect['desaccord']:
        o.append('Aucun désaccord.\n')
    for p in lect['a_juger']:
        o.append('- **À juger** : X %s / Y %s%s.' % (_lec(p['X']), _lec(p['Y']), ' ; les classes de représentabilité diffèrent' if p['representabilite_differe'] else ''))
    for s in lect['sans_candidate']:
        o.append('- Lecture de %s sans lecture à lui comparer dans l\'autre fiche : %s.' % (s['fiche'], _lec(s['lecture'])))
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


def statut_unite(motifs, conformite):
    """§ 2 + ERRATA E-5. Une unité va à l'arbitre si elle a au moins un désaccord (points 1 à 5) OU si l'une de ses fiches est `non_conforme` ou `indetermine`
    au contrôle R-F1 (motif « conformité », marqué à part ; « seul » quand aucun des cinq désaccords n'existe). Le marquage seul est un désaccord mineur."""
    conf = any(conformite[c]['verdict'] in VERDICTS_A_ADJUGER for c in ('X', 'Y'))
    return {'motif_conformite': conf, 'motif_conformite_seul': conf and not motifs, 'a_adjuger': bool(motifs) or conf, 'mineur_seul': list(motifs) == ['marquage']}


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
        rec = {'id': i, 'notation': f1[i]['unite']['notation'], 'langue': f1[i]['unite']['langue'], **r, 'conformite': cf, **statut_unite(r['motifs'], cf),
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
    cols = [('unites', 'unités'), ('a_adjuger', 'à adjuger'), ('avec_desaccord', 'avec désaccord (1 à 5)'), ('desaccord_majeur', 'dont majeur (1 à 4)'),
            ('desaccord_mineur_seul', 'mineur seul (marquage)'), ('conformite_seule', 'conformité seule'), ('conformite_avec_desaccord', 'conformité aussi, avec désaccord')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols])
    o.append(tab(['lot'] + [t for _, t in cols], rows))
    o.append('« À adjuger » = unités avec au moins un désaccord (points 1 à 5 du § 2) + unités sans désaccord dont une fiche est `non_conforme` ou `indetermine` '
             '(motif « conformité seule », ERRATA E-5). « Conformité aussi » compte les unités déjà en désaccord dont une fiche est aussi `non_conforme` ou `indetermine` (information).\n')
    o.append('## Désaccords par motif (nombre d\'unités ; une unité peut compter pour plusieurs motifs)\n')
    cols2 = [('constructions', '1. constructions'), ('constructions_non_appariees', 'dont sans correspondante'), ('constructions_fonctions_differentes', 'dont fonctions différentes'),
             ('ambiguite', '2. ambiguïté'), ('lectures', '3. lectures'), ('representabilite', '4. représentabilité'), ('marquage_mineur', '5. marquage (mineur)'),
             ('conformite_toutes', 'conformité (toutes)')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols2] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols2])
    o.append(tab(['lot'] + [t for _, t in cols2], rows))
    o.append('## Lectures « à juger » et écart de clé E-3\n')
    cols3 = [('lectures_paires_a_juger', 'paires de lectures à juger'), ('lectures_sans_candidate', 'lectures sans lecture à comparer'), ('representabilite_dans_paires_a_juger', 'unités dont une paire à juger a des classes de représentabilité différentes (information)'),
             ('ecart_cle_E3', 'unités à écart de clé E-3'),
             ('ecart_cle_E3_seul_desaccord', 'dont E-3 est le seul désaccord'), ('marquage_vu_seulement_par_le_type', 'marquages visibles seulement par l\'élément `type`'),
             ('precisions_differentes_information', 'unités à précisions différentes (information)')]
    rows = [[l['lot']] + [comptes[l['lot']][k] for k, _ in cols3] for l in lots]
    rows.append(['total'] + [sum(comptes[l['lot']][k] for l in lots) for k, _ in cols3])
    o.append(tab(['lot'] + [t for _, t in cols3], rows))
    o.append('Le comparateur d\'inclusion n\'est pas branché : deux lectures de Φ normalisé identique (sans marque) sont équivalentes, toute autre paire est « à juger ». '
             'L\'écart de clé E-3 est marqué, jamais retiré : il reste un désaccord de lecture que l\'arbitre juge.\n')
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


def preparer(lots_dir, sortie, commande):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    cle_chemin = lots_dir / 'cle_lots.tsv'
    cle = ACC.lire_cle(cle_chemin)
    dispo, ignores = [], []
    for num, (a1, a2) in LOTS.items():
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
    for nom in ('releve', 'paquets'):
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
    corr_lignes = [corr[0]] + sorted(corr[1:], key=lambda l: (l.split('\t')[1], l.split('\t')[0]))
    ecrire(sortie / 'correspondance_xy.tsv', '\n'.join(corr_lignes) + '\n')
    entrees = {'cle_lots.tsv': sha256_fichier(cle_chemin), 'annotations_initiales/SHA256SUMS.txt': sha256_fichier(lots_dir / 'annotations_initiales' / 'SHA256SUMS.txt')}
    for num, a1, a2 in dispo:
        for a in (a1, a2):
            entrees['annotations_initiales/%s/fiches.json' % a] = sha256_fichier(lots_dir / 'annotations_initiales' / a / 'fiches.json')
        entrees['lot_%s/feuille_1.md' % num] = sha256_fichier(lots_dir / ('lot_%s' % num) / 'feuille_1.md')
    ecrire(sortie / 'RELEVE.md', rendre_releve_md(lots, ignores, comptes, entrees))
    scripts = {'preparer_adjudication.py': sha256_fichier(pathlib.Path(__file__).resolve()), 'accord_lots_v21.py': sha256_fichier(ACC.__file__),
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
        'lots_traites': [{'lot': l['lot'], 'fiche_1': l['annotateurs']['fiche_1'], 'fiche_2': l['annotateurs']['fiche_2']} for l in lots],
        'lots_ignores': ignores, 'effectifs_par_lot': comptes, 'effectifs_total': total,
        'regles': ['GUIDE_ADJUDICATION.md § 1, § 2, § 3.1, § 4.4, § 6', 'ERRATA_GUIDE_V2_1.md E-3 (écart de clé : marqué, non retiré)',
                   'ERRATA_GUIDE_V2_1.md E-5 (motif conformité, décision de l\'orchestrateur)']}
    ecrire(sortie / 'MANIFESTE.json', json_txt(manifeste))
    ecrire_sommes(sortie)
    return lots, ignores, comptes


def ecrire_sommes(sortie):
    sortie = pathlib.Path(sortie)
    lignes = ['%s  %s' % (sha256_fichier(p), p.relative_to(sortie).as_posix()) for p in lister_fichiers(sortie)
              if p.relative_to(sortie).parts[0] in ('releve', 'paquets') or p.name in ('RELEVE.md', 'correspondance_xy.tsv', 'MANIFESTE.json')]
    lignes.sort(key=lambda l: l.split('  ', 1)[1])
    ecrire(sortie / 'SHA256SUMS.txt', '\n'.join(lignes) + '\n')


# ------------------------------------------------------------------------------------------------------------------------ contrôles

def somme_dossier(racine):
    racine = pathlib.Path(racine)
    return {p.relative_to(racine).as_posix(): sha256_fichier(p) for p in lister_fichiers(racine)
            if p.relative_to(racine).parts[0] in ('releve', 'paquets') or p.name in ('RELEVE.md', 'correspondance_xy.tsv', 'MANIFESTE.json', 'SHA256SUMS.txt')}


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


def lancer_controles(lots_dir, sortie):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    env = dict(os.environ, LANG='C.UTF-8', LC_ALL='C.UTF-8')
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='ctrl_adjudication_'))
    o = ['# Contrôles de `preparer_adjudication.py`\n']
    ok = True
    try:
        sums = []
        for k, seed in enumerate(('1', '2')):
            d = tmp / ('run%d' % k)
            p = subprocess.run([sys.executable, '-I', str(pathlib.Path(__file__).resolve()), 'preparer', '--lots-dir', str(lots_dir), '--sortie', str(d)],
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
    o.append('## Résultat\n')
    o.append('**%s** (anonymat, déterminisme, sommes, absence de mot interdit produit par l\'outil). Les occurrences d\'origine `feuille` ou `fiche` sont signalées, non corrigées : '
             'les feuilles et les fiches sont conservées telles quelles.\n' % ('OK' if ok else 'ÉCHEC'))
    ecrire(sortie / 'CONTROLES.md', '\n'.join(o) + '\n')
    return ok


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('cmd', choices=['preparer', 'controles'])
    ap.add_argument('--lots-dir', default=str(LOTS_DIR_DEFAUT))
    ap.add_argument('--sortie', default=str(SORTIE_DEFAUT))
    a = ap.parse_args(argv)
    initialiser(pathlib.Path(a.lots_dir) / 'accord' / 'scripts' / 'accord_lots_v21.py')
    if a.cmd == 'preparer':
        lots, ignores, comptes = preparer(a.lots_dir, a.sortie, 'python3 -I outil/preparer_adjudication.py preparer --lots-dir %s [--sortie DOSSIER]' % a.lots_dir)
        for l in lots:
            c = comptes[l['lot']]
            print('lot %s : %d unités, %d à adjuger (conformité seule : %d)' % (l['lot'], c['unites'], c['a_adjuger'], c['conformite_seule']))
        for g in ignores:
            print('lot %s ignoré : %s' % (g['lot'], g['raison']))
    else:
        ok = lancer_controles(a.lots_dir, a.sortie)
        print('controles : %s' % ('OK' if ok else 'ÉCHEC'))
        if not ok:
            sys.exit(1)


if __name__ == '__main__':
    main(sys.argv[1:])
