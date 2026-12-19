"""Accord entre annotateurs sur les deux premiers lots du banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5 ; CHANGEMENTS_V2.md, § 8).

    python3 -I accord_lots_v21.py accord LOTS_DIR [--sortie DOSSIER]    lot_01 (E, F), lot_02 (G, H), combine (E+G, F+H) -> DOSSIER/{lot_01,lot_02,combine}/
    python3 -I accord_lots_v21.py conformite LOTS_DIR [--sortie DOSSIER]  contrôle R-F1 sur E, F, G, H -> DOSSIER/{E,F,G,H}/, RESUME.md, SHA256SUMS.txt
    python3 -I accord_lots_v21.py controles LOTS_DIR [--sortie DOSSIER]   déterminisme, --jouets de l'ancien script, compatibilité v2 sur C/D du pilote, sommes
    python3 -I accord_lots_v21.py generique --fiches-1 F1.json --fiches-2 F2.json --cle CLE.tsv --sortie DOSSIER [--compat-v2] [--exclure NOTATION|LANGUE ...]
    Options communes : --script-v2 CHEMIN (défaut : pilote/accord/scripts/accord_pilote_v2.py)

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python de mesure statistique hors du moteur, non distribué avec lui, même statut
que accord_pilote_v2.py et accord_pilote.py dont il importe les briques (alignement, κ, bootstrap, normalisation de Φ, rendu) SANS les modifier. Pas de
construction ni de manipulation de connaissances : un estimateur d'accord entre deux annotations et un lanceur de l'outil de contrôle (analyseur externe
indépendant du moteur, banc_compilation/outils_controle/controle_conformite.py). Bibliothèque standard seulement. C'est une MESURE : aucune adjudication,
aucune fiche modifiée.

Règles citées :
  PROTOCOLE_BANC.md § 5 ; CHANGEMENTS_V2.md § 8 E5, E7, E8 : mêmes mesures qu'au pilote v2 (κ de la fonction avec et sans D8 ; alignement par (déclencheur,
       étendue) ; κ de la représentabilité et de l'ambiguïté ; Φ identique après normalisation ; matrice de confusion), mêmes IC bootstrap (sur les unités,
       graine 1412, 2000 tirages) : elles sont calculées par V2.mesurer_v2, appelée telle quelle.
  CHANGEMENTS_V2_1.md § 3 : le schéma passe en `fiche-banc-definitions/2.1`, `version_guide` `2.1` ; le seul changement est la valeur de précision
       `tete_elidee` de `ellipse` (dans `precisions`, `precisions_en_alternative`). Le script accepte 2.1 ; `--compat-v2` accepte 2 (et refuse `tete_elidee`).
  CHANGEMENTS_V2_1.md § 4 (+ consigne de l'orchestrateur) : les deux unités devenues exemples (47D8(PLANE)|en, 98B(HYPERIDES)68|fr) ne sont pas dans les lots :
       aucune exclusion par défaut (`--exclure` reste possible).
  ERRATA_GUIDE_V2_1.md E-3 : le motif `cle_nom` du schéma 2.1 refuse la virgule et l'esperluette (clé de notation « AQUILIUS, M'. », « GERVASE & PROTASE ») ;
       les annotateurs ont contourné, chacun à sa façon ; « l'adjudication des lots compare ces unités modulo la clé ». Le script publie Φ identique SANS
       et AVEC une normalisation « modulo la clé de notation » (voir normaliser_e3), compte à part les unités concernées, et ne normalise rien en silence :
       la mesure principale (V2.mesurer_v2) est brute.
  GUIDE_ANNOTATION.md v2.1 § 5.3 : la clé de la notation s'écrit d'abord, telle quelle (définition de la clé dérivée de la notation, normaliser_e3).
  outils_controle/LISEZMOI.md : règle R-F1, verdicts conforme / non_conforme / indetermine / sans_objet ; le script lance l'outil et ne l'altère pas.
Sorties d'un accord : resultats_accord_lots_v21.json, RESULTATS_ACCORD_LOTS_V21.md, SHA256SUMS.txt. Déterministe (graine fixe, aucun horodatage, tris explicites).
"""
import sys, json, copy, pathlib, importlib.util, collections, csv, re, subprocess, hashlib, argparse, os, tempfile, shutil

ICI = pathlib.Path(__file__).resolve().parent
SCRIPT_V2_DEFAUT = pathlib.Path('/home/user/donnees/banc_compilation/developpement/pilote/accord/scripts/accord_pilote_v2.py')
OUTIL_CONFORMITE = pathlib.Path('/home/user/donnees/banc_compilation/outils_controle/controle_conformite.py')
GUIDE_V2_EXEMPLES = pathlib.Path('/home/user/donnees/etudes/compilation_A_1412/banc/guide_v2/exemples')
PILOTE = pathlib.Path('/home/user/donnees/banc_compilation/developpement/pilote')

SCHEMA_2_1 = 'fiche-banc-definitions/2.1'
SCHEMA_2 = 'fiche-banc-definitions/2'
# fiche.schema.json 2.1, précision `ellipse` ; la 2 n'a pas `tete_elidee` (CHANGEMENTS_V2_1.md § 3).
ELLIPSE_2_1 = frozenset(['tete_seule', 'tete_elidee', 'parallelisme', 'respectivement', 'autre'])
ELLIPSE_2 = ELLIPSE_2_1 - {'tete_elidee'}
SCHEMAS = {SCHEMA_2_1: ('2.1', ELLIPSE_2_1), SCHEMA_2: ('2', ELLIPSE_2)}

LOTS = {'lot_01': ('01', 'E', 'F'), 'lot_02': ('02', 'G', 'H')}


def charger_module(chemin, nom):
    sys.dont_write_bytecode = True
    spec = importlib.util.spec_from_file_location(nom, str(chemin))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


V2 = None   # accord_pilote_v2 (importé sans modification)
V1 = None   # accord_pilote (chargé par V2)


def init(script_v2=SCRIPT_V2_DEFAUT):
    global V2, V1
    V2 = charger_module(script_v2, 'accord_pilote_v2_importe')
    V1 = V2.V1
    return V2


# ------------------------------------------------------------------------------------------------------------------------ lecture

def indexer(fiches, nom, compat_v2=False):
    """Comme V2.indexer, mais accepte `fiche-banc-definitions/2.1` (CHANGEMENTS_V2_1.md § 3) ; `compat_v2` accepte le schéma 2 à la place.
    Refuse une `version_guide` qui ne correspond pas au schéma et une précision `ellipse` hors de l'énumération du schéma (valeur `tete_elidee` comprise en 2.1)."""
    attendu = SCHEMA_2 if compat_v2 else SCHEMA_2_1
    d = {}
    for f in fiches:
        if f.get('version_schema') != attendu:
            raise SystemExit('%s : version_schema %r (attendu %s)' % (nom, f.get('version_schema'), attendu))
        guide, ellipse = SCHEMAS[attendu]
        if f.get('version_guide') != guide:
            raise SystemExit('%s : version_guide %r (attendu %s)' % (nom, f.get('version_guide'), guide))
        for c in f['constructions']:
            for champ in ('precisions', 'precisions_en_alternative'):
                for v in c.get(champ, {}).get('ellipse', []):
                    if v not in ellipse:
                        raise SystemExit('%s : précision ellipse %r hors de l\'énumération du schéma %s (%s)' % (nom, v, attendu, f['unite']['id']))
        i = f['unite']['id']
        if i in d:
            raise SystemExit('%s : unite.id en double : %s' % (nom, i))
        d[i] = f
    return d


def lire_cle(chemin):
    with open(chemin, encoding='utf-8', newline='') as fh:
        rows = list(csv.DictReader(fh, delimiter='\t'))
    d = {}
    for r in rows:
        if r['id'] in d:
            raise SystemExit('cle : id en double %s' % r['id'])
        d[r['id']] = r
    return d


def controler_cle(f, cle, nom, lot=None):
    """Chaque unite.id est dans la clé, avec la même (notation, langue) ; le lot de la clé est celui attendu (si donné)."""
    for i, fi in f.items():
        if i not in cle:
            raise SystemExit('%s : unite.id %s absent de la clé' % (nom, i))
        r = cle[i]
        if (r['notation'], r['langue']) != (fi['unite']['notation'], fi['unite']['langue']):
            raise SystemExit('%s : notation/langue de %s incohérentes avec la clé' % (nom, i))
        if lot is not None and r['lot'] != lot:
            raise SystemExit('%s : %s est du lot %s dans la clé (attendu %s)' % (nom, i, r['lot'], lot))


# --------------------------------------------------------------------------------------------------- E-3 : normalisation modulo la clé

MOTIF_CLE_NOM = re.compile(r"^[A-Z0-9][A-Z0-9 .'-]*$")                       # fiche.schema.json 2.1, $defs/cle_nom
MOTIF_CLE_E3 = re.compile(r"^[A-Z0-9][A-Z0-9 .'\-,&]*$")                   # une clé que seuls « , » et « & » font refuser par cle_nom


def cle_notation(notation):
    """La clé entre parenthèses de la notation (« 98B(AQUILIUS, M'.)1 » -> « AQUILIUS, M'. »), ou None."""
    a, b = notation.find('('), notation.rfind(')')
    return notation[a + 1:b] if 0 < a < b else None


def cles_derivees_e3(notation):
    """ERRATA E-3 : ensemble des clés qu'un annotateur tire de la clé de notation quand celle-ci contient une virgule ou une esperluette (donc refusée par
    `cle_nom`) : ses parties (« JUSTA », « RUFINA » ; « AQUILIUS », « M'. ») et la clé jointe sans la ponctuation refusée (« AQUILIUS M'. »). None si la
    notation n'est pas concernée. Une clé qui contient d'autres caractères refusés (minuscules, chiffres de verset : « OVID, Metamorphoses II:178-200 »,
    « Job 41 ») est une référence à une source, non un nom : non concernée."""
    k = cle_notation(notation)
    if k is None or not re.search(r'[,&]', k) or not MOTIF_CLE_E3.match(k):
        return None
    parties = [p.strip() for p in re.split(r'[,&]', k) if p.strip()]
    jointe = ' '.join(re.sub(r'[,&]', ' ', k).split())
    return set(parties) | {jointe}


def _cles(v):
    return [v] if isinstance(v, str) else list(v)


def normaliser_e3(f):
    """Copie de la fiche où, dans les `nom` des éléments de Φ, les clés dérivées de la clé de notation (cles_derivees_e3) sont retirées ; un `nom` vide est
    supprimé. Le reste (autres clés, alias, éléments) est inchangé. Retourne (copie, clés retirées par lecture). Une unité non concernée est rendue telle quelle.
    Seule la forme `schema_controle` est gérée ; une forme `nr1` dans une unité concernée arrête le script (aucun repli silencieux)."""
    derivees = cles_derivees_e3(f['unite']['notation'])
    if not derivees:
        return f, []
    g = copy.deepcopy(f)
    retirees = []
    for l in g['lectures']:
        r = []
        if l['phi']['forme'] != 'schema_controle':
            raise SystemExit('normalisation E-3 : forme Φ %r non gérée (%s)' % (l['phi']['forme'], f['unite']['id']))
        for e in l['phi']['elements']:
            if 'nom' not in e:
                continue
            ks = _cles(e['nom'])
            gardes = [k for k in ks if k not in derivees]
            r += [k for k in ks if k in derivees]
            if gardes:
                e['nom'] = gardes
            else:
                del e['nom']
        retirees.append(r)
    return g, retirees


def noms_phi(f):
    """Les `nom` écrits dans Φ, par lecture (liste de clés par élément nommé), pour l'affichage."""
    out = []
    for l in f['lectures']:
        p = l['phi']
        out.append([_cles(e['nom']) for e in p['elements'] if 'nom' in e] if p['forme'] == 'schema_controle' else 'nr1')
    return out


def mesurer_e3(f1, f2, ids, n1, n2):
    """Φ identique sans et avec la normalisation E-3, par unité ; l'ensemble des unités dont l'écart ne tient qu'à la clé de notation."""
    par_unite, ecarts, concernees = {}, [], []
    for i in ids:
        a, ra = normaliser_e3(f1[i])
        b, rb = normaliser_e3(f2[i])
        v = {}
        for nm, kw in (('sans_marque', {}), ('avec_marque', {'avec_marque': True})):
            v['brut_' + nm] = V2.comparer_phi_v2(f1[i], f2[i], **kw)[0]
            v['e3_' + nm] = V2.comparer_phi_v2(a, b, **kw)[0]
        par_unite[i] = v
        if cles_derivees_e3(f1[i]['unite']['notation']):
            c = {'unite': V2.cle_unite(f1[i]), 'id': i, 'cle_notation': cle_notation(f1[i]['unite']['notation']),
                 'phi_identique_brut': v['brut_sans_marque'], 'phi_identique_apres_E3': v['e3_sans_marque'],
                 'noms_' + n1: noms_phi(f1[i]), 'noms_' + n2: noms_phi(f2[i]), 'cles_retirees_' + n1: ra, 'cles_retirees_' + n2: rb}
            concernees.append(c)
            if not v['brut_sans_marque'] and v['e3_sans_marque']:
                ecarts.append(c)
    n = len(ids)
    res = {'definition': "Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). "
                         "Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » "
                         "ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. "
                         "Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.",
           'unites_concernees': len(concernees), 'unites_avec_ecart_de_cle_du_au_schema': len(ecarts),
           'phi_identique': {nm: {'sans_E3': sum(v['brut_' + nm] for v in par_unite.values()), 'avec_E3': sum(v['e3_' + nm] for v in par_unite.values()), 'sur': n}
                             for nm in ('sans_marque', 'avec_marque')},
           'liste_ecarts_de_cle_dus_au_schema': ecarts,
           'concernees_sans_ecart_de_cle': [c for c in concernees if c['phi_identique_brut']],
           'concernees_non_identiques_apres_E3': [c for c in concernees if not c['phi_identique_apres_E3']]}
    return res, par_unite


# -------------------------------------------------------------------------------------------------------------------- confusions

def confusions(matrice, appariees_seulement):
    """Paires non ordonnées de fonctions (ensembles de fonctions d'un `choix`, jointes par `+`) confondues, par fréquence décroissante ; `absente` = pas de construction
    correspondante chez l'autre annotateur."""
    m, labs = matrice['lignes_A_colonnes_B'], matrice['etiquettes']
    c = {}
    for a in labs:
        for b in labs:
            if a != b and m[a][b]:
                if appariees_seulement and V1.ABSENTE in (a, b):
                    continue
                k = tuple(sorted((a, b)))
                e = c.setdefault(k, {'n': 0, 'ligne_vers_colonne': {}})
                e['n'] += m[a][b]
                e['ligne_vers_colonne']['%s -> %s' % (a, b)] = m[a][b]
    return [{'fonctions': list(k), 'n': v['n'], 'detail': v['ligne_vers_colonne']} for k, v in sorted(c.items(), key=lambda kv: (-kv[1]['n'], kv[0]))]


# ------------------------------------------------------------------------------------------------------------------------ mesure

def sous_ensemble(f, ids):
    return {i: f[i] for i in ids}


def resume_groupe(res, e3_unites, ids):
    fo, rp, am = res['fonction'], res['representabilite'], res['ambiguite']
    al = fo['alignement']

    def pack(m):
        ic = m.get('ic95_bootstrap_unites') or {}
        return {'kappa': m['kappa'], 'accord_brut': m['accord_brut'], 'n_elements': m['n_elements'], 'ic95': [ic.get('bas'), ic.get('haut')]}
    return {'unites': res['n_unites'], 'constructions_1': al['constructions_1'], 'constructions_2': al['constructions_2'], 'appariees': al['appariees'],
            'non_appariees_1': al['non_appariees_1'], 'non_appariees_2': al['non_appariees_2'],
            'fonction_avec_D8': pack(fo['avec_D8']['ensembles_egaux']), 'fonction_sans_D8': pack(fo['sans_D8']['ensembles_egaux']),
            'representabilite_premiere_lecture': pack(rp['premiere_lecture']), 'ambiguite': pack(am),
            'phi_identique_sans_E3': sum(e3_unites[i]['brut_sans_marque'] for i in ids), 'phi_identique_avec_E3': sum(e3_unites[i]['e3_sans_marque'] for i in ids)}


def mesurer_lot(f1, f2, cle, v1=None, extras=True):
    """f1, f2 : dict unite.id -> fiche ; cle : dict id -> ligne de la clé (ou None). Appelle V2.mesurer_v2 telle quelle ; ajoute (extras) E-3, les confusions
    et les tableaux par quota et par langue."""
    cle_nq = {(r['notation'], r['langue']): r['strate_tirage'] for r in cle.values()} if cle else None
    res = V2.mesurer_v2(f1, f2, cle_nq, v1)
    if not extras:
        return res
    ids = sorted(f1, key=lambda i: (V2.cle_unite(f1[i]), i))
    n1, n2 = res['annotateurs']
    res['e3'], e3u = mesurer_e3(f1, f2, ids, n1, n2)
    fo = res['fonction']
    res['confusions_fonction'] = {
        'avec_D8': {'toutes': confusions(fo['matrice_confusion_avec_D8'], False), 'paires_appariees_seulement': confusions(fo['matrice_confusion_avec_D8'], True)},
        'sans_D8': {'toutes': confusions(fo['matrice_confusion_sans_D8'], False), 'paires_appariees_seulement': confusions(fo['matrice_confusion_sans_D8'], True)}}
    res['tableaux'] = {}
    if cle:
        for dim, champ in (('quota', 'quota'), ('langue', 'langue')):
            groupes = sorted({cle[i][champ] for i in ids})
            t = {}
            for g in groupes:
                gi = [i for i in ids if cle[i][champ] == g]
                r = V2.mesurer_v2(sous_ensemble(f1, gi), sous_ensemble(f2, gi), None)
                t[g] = resume_groupe(r, e3u, gi)
            res['tableaux'][dim] = t
        # croisement quota x langue : non demandé
    res['tableau_ensemble'] = resume_groupe(res, e3u, ids)
    return res


# --------------------------------------------------------------------------------------------------------------------------- rendu

def rendre_md(res, meta, titre, intro):
    f3, pct, tab = V1.f3, V1.pct, V1.table_md
    n1, n2 = res['annotateurs']
    corps = V2.rendre_md_v2(res, {**meta, 'exclues_presentes': meta['exclues_presentes']})
    marque = '## Seuil du protocole'
    corps = corps[corps.index(marque):]
    o = [titre + '\n', intro + '\n']
    fo = res['fonction']
    sp = fo['seuil_protocole']
    o.append('**Chiffres.** κ de la fonction, avec D8 : %s [%s ; %s] ; sans D8 : %s [%s ; %s] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).\n' % (
        f3(sp['avec_D8']['kappa']), f3(sp['avec_D8']['ic95'][0]), f3(sp['avec_D8']['ic95'][1]),
        f3(sp['sans_D8']['kappa']), f3(sp['sans_D8']['ic95'][0]), f3(sp['sans_D8']['ic95'][1])))
    o.append(corps)
    # confusions
    o.append('## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l\'autre annotateur)\n')
    for nm, cle_ in (('avec D8', 'avec_D8'), ('sans D8', 'sans_D8')):
        for sous, lab in (('toutes', 'toutes les paires'), ('paires_appariees_seulement', 'paires appariées seulement')):
            L = res['confusions_fonction'][cle_][sous][:10]
            o.append('%s, %s (10 premières) :\n' % (nm, lab))
            o.append(tab(['fonctions confondues', 'n', 'détail (ligne %s -> colonne %s)' % (n1, n2)], [[' / '.join(x['fonctions']), x['n'], '; '.join('%s : %d' % (k, v) for k, v in sorted(x['detail'].items()))] for x in L]) if L else 'Aucune.\n')
    # E-3
    e3 = res['e3']
    o.append('## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part\n')
    o.append(e3['definition'] + '\n')
    pi = e3['phi_identique']
    o.append(tab(['Φ identique', 'sans normalisation E-3 (mesure principale)', 'avec normalisation E-3', 'sur'],
                 [['sans marque', pi['sans_marque']['sans_E3'], pi['sans_marque']['avec_E3'], pi['sans_marque']['sur']],
                  ['avec marque', pi['avec_marque']['sans_E3'], pi['avec_marque']['avec_E3'], pi['avec_marque']['sur']]]))
    o.append('Unités concernées par la clé de notation : %d. Écart de clé dû au schéma (E-3) : %d unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.\n' % (
        e3['unites_concernees'], e3['unites_avec_ecart_de_cle_du_au_schema']))

    def lignes(L):
        return [[c['unite'], c['cle_notation'], 'oui' if c['phi_identique_brut'] else 'non', 'oui' if c['phi_identique_apres_E3'] else 'non',
                 '%s : %s ; %s : %s' % (n1, json.dumps(c['noms_' + n1], ensure_ascii=False), n2, json.dumps(c['noms_' + n2], ensure_ascii=False)),
                 '%s : %s ; %s : %s' % (n1, json.dumps(c['cles_retirees_' + n1], ensure_ascii=False), n2, json.dumps(c['cles_retirees_' + n2], ensure_ascii=False))] for c in L]
    ent = ['unité', 'clé de notation', 'Φ identique (brut)', 'Φ identique (après E-3)', 'nom écrits dans Φ, par lecture', 'clés retirées, par lecture']
    o.append('Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :\n')
    o.append(tab(ent, lignes(e3['liste_ecarts_de_cle_dus_au_schema'])) if e3['liste_ecarts_de_cle_dus_au_schema'] else 'Aucun.\n')
    o.append('Unités concernées sans écart de clé (Φ déjà identique en brut) :\n')
    o.append(tab(ent, lignes(e3['concernees_sans_ecart_de_cle'])) if e3['concernees_sans_ecart_de_cle'] else 'Aucune.\n')
    o.append('Unités concernées dont Φ reste non identique après normalisation (l\'écart ne tient pas seulement à la clé de notation) :\n')
    o.append(tab(ent, lignes(e3['concernees_non_identiques_apres_E3'])) if e3['concernees_non_identiques_apres_E3'] else 'Aucune.\n')
    # tableaux
    for dim, titre_t, num in (('quota', 'quota (strate / F11)', 10), ('langue', 'langue', 11)):
        t = res['tableaux'].get(dim)
        if not t:
            continue
        o.append('## %d. Par %s (κ avec IC bootstrap sur les unités du groupe ; graine %d ; sur un petit groupe l\'IC est large ou indéfini)\n' % (num, titre_t, V1.GRAINE))
        o.append(tab([dim, 'unités', 'constr. %s / %s' % (n1, n2), 'appariées', 'non app. %s / %s' % (n1, n2), 'κ fonction avec D8', 'IC 95 %', 'κ fonction sans D8', 'IC 95 %',
                      'κ représentabilité (1re lecture)', 'κ ambiguïté', 'Φ identique (sans E-3)', 'Φ identique (avec E-3)'],
                     [[g, r['unites'], '%d / %d' % (r['constructions_1'], r['constructions_2']), r['appariees'], '%d / %d' % (r['non_appariees_1'], r['non_appariees_2']),
                       f3(r['fonction_avec_D8']['kappa']), '[%s ; %s]' % (f3(r['fonction_avec_D8']['ic95'][0]), f3(r['fonction_avec_D8']['ic95'][1])),
                       f3(r['fonction_sans_D8']['kappa']), '[%s ; %s]' % (f3(r['fonction_sans_D8']['ic95'][0]), f3(r['fonction_sans_D8']['ic95'][1])),
                       f3(r['representabilite_premiere_lecture']['kappa']), f3(r['ambiguite']['kappa']),
                       '%d / %d' % (r['phi_identique_sans_E3'], r['unites']), '%d / %d' % (r['phi_identique_avec_E3'], r['unites'])] for g, r in t.items()]))
        o.append('Accord brut de la fonction, avec D8 : ' + ' ; '.join('%s : %s' % (g, pct(r['fonction_avec_D8']['accord_brut'])) for g, r in t.items()) + '.\n')
    return '\n'.join(o) + '\n'


def ecrire_sorties(dossier, res, meta, titre, intro, nom_script):
    dossier = pathlib.Path(dossier)
    dossier.mkdir(parents=True, exist_ok=True)
    (dossier / 'resultats_accord_lots_v21.json').write_text(json.dumps({'meta': meta, **res}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    (dossier / 'RESULTATS_ACCORD_LOTS_V21.md').write_text(rendre_md(res, meta, titre, intro), encoding='utf-8')
    lignes = []
    for chemin in (dossier / 'RESULTATS_ACCORD_LOTS_V21.md', dossier / 'resultats_accord_lots_v21.json', pathlib.Path(nom_script)):
        lignes.append('%s  %s' % (V1.sha256_fichier(chemin), ('scripts/' + chemin.name) if chemin.name.endswith('.py') else chemin.name))
    (dossier / 'SHA256SUMS.txt').write_text('\n'.join(sorted(lignes, key=lambda l: l.split('  ')[1])) + '\n', encoding='utf-8')


def meta_commun(entrees, exclues, presentes, n):
    return {'n_unites': n, 'graine_bootstrap': V1.GRAINE, 'tirages_bootstrap': V1.N_BOOT, 'entrees_sha256': entrees, 'exclues': exclues, 'exclues_presentes': presentes,
            'schema': SCHEMA_2_1, 'protocole': 'PROTOCOLE_BANC.md § 5 ; CHANGEMENTS_V2.md § 8 (E5, E7, E8) ; CHANGEMENTS_V2_1.md § 3 ; ERRATA_GUIDE_V2_1.md E-3',
            'scripts_importes_sha256': {'accord_pilote_v2.py': V1.sha256_fichier(V2.__file__), 'accord_pilote.py': V1.sha256_fichier(V1.__file__)}}


# ------------------------------------------------------------------------------------------------------------------------ accord lots

def produire_accord(lots_dir, sortie, exclues=(), script=None):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    script = script or pathlib.Path(__file__).resolve()
    cle_chemin = lots_dir / 'cle_lots.tsv'
    cle = lire_cle(cle_chemin)
    brut, indexes, entrees = {}, {}, {'cle_lots.tsv': V1.sha256_fichier(cle_chemin)}
    for a in 'EFGH':
        chemin = lots_dir / 'annotations_initiales' / a / 'fiches.json'
        brut[a] = V1.lire_json(chemin)
        entrees['annotations_initiales/%s/fiches.json' % a] = V1.sha256_fichier(chemin)
    for l, (num, a1, a2) in LOTS.items():
        for a in (a1, a2):
            raw = [f for f in brut[a] if V2.cle_unite(f) not in exclues]
            indexes[a] = indexer(raw, a)
            for f in indexes[a].values():
                if f['annotateur'] != a:
                    raise SystemExit('%s : annotateur %r dans le fichier de %s' % (f['unite']['id'], f['annotateur'], a))
            controler_cle(indexes[a], cle, a, num)
        if set(indexes[a1]) != set(indexes[a2]):
            raise SystemExit('%s : les deux annotateurs ne portent pas sur les mêmes unités : %s' % (l, sorted(set(indexes[a1]) ^ set(indexes[a2]))))
    presentes = sorted({V2.cle_unite(f) for a in brut for f in brut[a]} & set(exclues))
    # lots
    for l, (num, a1, a2) in LOTS.items():
        f1, f2 = indexes[a1], indexes[a2]
        sous_cle = {i: cle[i] for i in f1}
        res = mesurer_lot(f1, f2, sous_cle)
        meta = meta_commun({k: v for k, v in entrees.items() if k == 'cle_lots.tsv' or k.split('/')[1] in (a1, a2)}, list(exclues), presentes, res['n_unites'])
        ecrire_sorties(sortie / l, res, meta, '# Accord entre annotateurs %s et %s, %s du banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5)' % (a1, a2, l.replace('_', ' ')),
                       'Mesure seule : aucune adjudication, aucune fiche modifiée. %d unités (unite.id), mêmes unités pour les deux annotateurs. Script : `scripts/accord_lots_v21.py` '
                       '(importe `accord_pilote_v2.py` et `accord_pilote.py` sans modification), graine %d, %d tirages bootstrap sur les unités. Aucune exclusion par défaut. '
                       'La clé `cle_lots.tsv` ne sert qu\'aux tableaux par strate, quota et langue. Empreintes des entrées : `resultats_accord_lots_v21.json`.' % (res['n_unites'], V1.GRAINE, V1.N_BOOT),
                       script)
    # combiné : annotateur 1 = E (lot_01) ou G (lot_02), annotateur 2 = F ou H. Les fiches sont recopiées avec le seul champ `annotateur` relabellisé.
    f1, f2 = {}, {}
    for l, (num, a1, a2) in LOTS.items():
        for i, f in indexes[a1].items():
            f1[i] = dict(f, annotateur='E+G')
        for i, f in indexes[a2].items():
            f2[i] = dict(f, annotateur='F+H')
    if len(f1) != sum(len(indexes[a1]) for _, (_, a1, _) in LOTS.items()):
        raise SystemExit('combiné : unite.id communs à deux lots')
    res = mesurer_lot(f1, f2, {i: cle[i] for i in f1})
    meta = meta_commun(entrees, list(exclues), presentes, res['n_unites'])
    ecrire_sorties(sortie / 'combine', res, meta, '# Accord entre annotateurs, lots 01 et 02 réunis, banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5)',
                   'Mesure seule : aucune adjudication, aucune fiche modifiée. Annotateur 1 = E (lot_01) ou G (lot_02) ; annotateur 2 = F (lot_01) ou H (lot_02) ; %d unités (unite.id), '
                   'les deux annotateurs d\'un lot ayant les mêmes unités. Les κ sont calculés sur la réunion des constructions des deux lots, non comme une moyenne. '
                   'La liste des désaccords, par unité, est dans les rapports de `lot_01` et `lot_02` (E, F ; G, H). Script : `scripts/accord_lots_v21.py`, graine %d, %d tirages bootstrap sur les unités. '
                   'Aucune exclusion par défaut.' % (res['n_unites'], V1.GRAINE, V1.N_BOOT), script)


# ------------------------------------------------------------------------------------------------------------------------ conformité

def produire_conformite(lots_dir, sortie, outil=OUTIL_CONFORMITE):
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    env = dict(os.environ, LANG='C.UTF-8', LC_ALL='C.UTF-8')
    resumes, details = {}, {}
    for a in 'EFGH':
        entree = lots_dir / 'annotations_initiales' / a / 'fiches.json'
        dest = sortie / a
        if dest.exists():
            shutil.rmtree(dest)
        dest.mkdir(parents=True)
        p = subprocess.run([sys.executable, '-I', str(outil), '--fiches', str(entree), '--sortie', str(dest)], capture_output=True, text=True, env=env)
        if p.returncode != 0:
            raise SystemExit('controle_conformite a échoué sur %s (code %d) : %s' % (a, p.returncode, p.stderr))
        resumes[a] = V1.lire_json(dest / '_RESUME.json')
        details[a] = {}
        for ch in sorted(dest.glob('*.json')):
            if ch.name != '_RESUME.json':
                d = V1.lire_json(ch)
                details[a][d['id']] = d
    cle = lire_cle(lots_dir / 'cle_lots.tsv')
    verdicts = ['conforme', 'non_conforme', 'indetermine', 'sans_objet']
    f3, tab = V1.f3, V1.table_md
    o = ['# Conformité structurelle R-F1 : fiches initiales E, F, G, H (lots 01 et 02, guide v2.1)\n',
         "Outil : `banc_compilation/outils_controle/controle_conformite.py` (règle, limites et usage : `LISEZMOI.md` du même dossier), lancé sur chacun des quatre fichiers "
         "`annotations_initiales/{E,F,G,H}/fiches.json`, sans modifier les entrées. Règle R-F1 : une construction dont la fonction choisie est `enumeration` ou `variante_alternative` "
         "doit produire, dans Φ, une union d'au moins deux termes ou une disjonction qui lie les éléments de ses termes (guide v2.1, § 3.1, § 3.2, § 5.12 ; `CHANGEMENTS_V2_1.md`, § 6 F1). "
         "Cette mesure est distincte de l'accord entre annotateurs : elle ne dit rien de la justesse du reste de Φ.\n",
         'Empreintes : outil `%s` ; fiches : %s.\n' % (V1.sha256_fichier(outil), ' ; '.join('%s `%s`' % (a, V1.sha256_fichier(lots_dir / 'annotations_initiales' / a / 'fiches.json')) for a in 'EFGH')),
         '## Comptes par verdict (unités)\n']
    rows = []
    for a in 'EFGH':
        c = resumes[a]['comptes_unites']
        rows.append([a, 'lot_%s' % LOTS['lot_01' if a in 'EF' else 'lot_02'][0], resumes[a]['unites']] + [c.get(v, 0) for v in verdicts])
    rows.append(['total', '', sum(r[2] for r in rows)] + [sum(r[3 + k] for r in rows) for k in range(4)])
    o.append(tab(['annotateur', 'lot', 'unités'] + verdicts, rows))
    o.append('Constructions évaluées (une par couple construction et lecture dont la fonction choisie est visée) : ' + ' ; '.join(
        '%s : %s' % (a, ', '.join('%d %s' % (n, v) for v, n in sorted(resumes[a]['comptes_constructions_evaluees'].items())) or 'aucune') for a in 'EFGH') + '.\n')
    exc = {}
    for a in 'EFGH':
        for i, d in details[a].items():
            for ex in ('3.10', '5.9'):
                if d['verdict'] == 'sans_objet' and 'Exception guide § %s' % ex in d['raison']:
                    exc.setdefault(ex, []).append('%s : %s' % (a, d['notation']))
    o.append('Exceptions du guide jouées (unités `sans_objet` dont la raison cite l\'exception) : ' + ('; '.join('§ %s : %s' % (ex, ', '.join(sorted(v))) for ex, v in sorted(exc.items())) or 'aucune') + '.\n')
    o.append('## Croisement des verdicts des deux annotateurs d\'un lot (mêmes unités)\n')
    for l, (num, a1, a2) in LOTS.items():
        cc = collections.Counter((details[a1][i]['verdict'], details[a2][i]['verdict']) for i in details[a1])
        o.append('%s (lignes %s, colonnes %s) :\n' % (l, a1, a2))
        o.append(tab(['%s \\ %s' % (a1, a2)] + verdicts, [[v] + [cc.get((v, w), 0) or '' for w in verdicts] for v in verdicts]))

    def liste(titre, verdict, cle_resume):
        o.append('## %s\n' % titre)
        L = [(a, i) for a in 'EFGH' for i in sorted(details[a], key=lambda i: (cle[i]['notation'], i)) if details[a][i]['verdict'] == verdict]
        if not L:
            o.append('Aucun.\n')
            return
        rows = []
        for a, i in L:
            d = details[a][i]
            cs = [c for c in d['construction'] if c['verdict'] == verdict]
            for c in cs:
                autre = 'F' if a == 'E' else 'E' if a == 'F' else 'H' if a == 'G' else 'G'
                rows.append([a, i, d['notation'], d['langue'], '%s@%s' % (c['id'], c['lecture']), c['fonction'], details[autre][i]['verdict'],
                             ' '.join(c['raison'].split())])
        o.append(tab(['annotateur', 'unité', 'notation', 'langue', 'construction@lecture', 'fonction choisie', 'verdict de l\'autre annotateur du lot', 'raison de l\'outil'], rows))
        for a in 'EFGH':
            assert sorted(i for aa, i in L if aa == a) == sorted(x['id'] if isinstance(x, dict) else x for x in resumes[a][cle_resume]), (a, verdict)
    liste('Non conformes', 'non_conforme', 'non_conformes')
    liste('Indéterminés', 'indetermine', 'indetermines')
    o.append('## Remarques\n')
    o.append('- Le verdict d\'une unité est le plus grave de ses constructions évaluées ; le détail par construction et lecture est dans `<annotateur>/<id>.json`. Les contrôles de ce rapport '
             '(listes recoupées avec `_RESUME.json` de chaque dossier) sont faits par le script.\n'
             '- Aucun verdict n\'est modifié ni tranché ici : les non conformes et les indéterminés sont rapportés tels que l\'outil les rend.\n')
    (sortie / 'RESUME.md').write_text('\n'.join(o) + '\n', encoding='utf-8')
    lignes = []
    for ch in sorted(sortie.rglob('*')):
        if ch.is_file() and ch.name != 'SHA256SUMS.txt':
            lignes.append('%s  %s' % (V1.sha256_fichier(ch), ch.relative_to(sortie).as_posix()))
    (sortie / 'SHA256SUMS.txt').write_text('\n'.join(lignes) + '\n', encoding='utf-8')
    return {a: resumes[a]['comptes_unites'] for a in 'EFGH'}


# ------------------------------------------------------------------------------------------------------------------------ contrôles

def egaux_json(a, b, chemin='', out=None, limite=30):
    """Liste des chemins où deux structures JSON diffèrent (flottants comparés exactement)."""
    out = [] if out is None else out
    if len(out) >= limite:
        return out
    if type(a) != type(b):
        out.append('%s : type %s / %s' % (chemin, type(a).__name__, type(b).__name__))
    elif isinstance(a, dict):
        for k in sorted(set(a) | set(b)):
            if k not in a or k not in b:
                out.append('%s/%s : clé absente d\'un côté' % (chemin, k))
            else:
                egaux_json(a[k], b[k], '%s/%s' % (chemin, k), out, limite)
    elif isinstance(a, list):
        if len(a) != len(b):
            out.append('%s : longueurs %d / %d' % (chemin, len(a), len(b)))
        else:
            for k, (x, y) in enumerate(zip(a, b)):
                egaux_json(x, y, '%s[%d]' % (chemin, k), out, limite)
    elif a != b:
        out.append('%s : %r / %r' % (chemin, a, b))
    return out


def verifier_pilote(sortie_md=None):
    """Rejoue, avec les briques importées et l'option de compatibilité v2, la mesure du pilote v2 (C, D ; 46 unités ; exclusions par défaut du script v2 ;
    comparaison v1 / v2 comprise) et la compare au résultat publié, clé par clé, puis le rapport MD."""
    P = PILOTE
    publie = V1.lire_json(P / 'accord_v2' / 'resultats_accord_v2.json')
    exclues = list(V2.EXCLUES_PAR_DEFAUT)
    raw1, raw2 = V1.lire_json(P / 'annotations_v2' / 'C' / 'fiches.json'), V1.lire_json(P / 'annotations_v2' / 'D' / 'fiches.json')
    f1 = indexer([f for f in raw1 if V2.cle_unite(f) not in exclues], 'C', compat_v2=True)
    f2 = indexer([f for f in raw2 if V2.cle_unite(f) not in exclues], 'D', compat_v2=True)
    with open(P / 'cle_pilote.tsv', encoding='utf-8', newline='') as fh:
        cle_rows = list(csv.DictReader(fh, delimiter='\t'))
    cle = {r['id']: dict(r, quota='strate', lot='00') for r in cle_rows}
    ids_cle = {r['id']: (r['notation'], r['langue']) for r in cle_rows}
    assert not [i for i, f in f1.items() if i in ids_cle and ids_cle[i] != (f['unite']['notation'], f['unite']['langue'])]
    fa, fb = V1.lire_json(P / 'annotations_initiales' / 'A' / 'fiches_A.json'), V1.lire_json(P / 'annotations_initiales' / 'B' / 'fiches_B.json')
    m48 = V1.mesurer(fa, fb, cle_rows)
    pub1 = V1.lire_json(P / 'accord' / 'resultats_accord.json')['fonction']['strict_ensembles_egaux']['kappa']
    ctrl = {'kappa_recalcule': m48['fonction']['strict_ensembles_egaux']['kappa'], 'kappa_publie': pub1, 'verdict': 'identiques'}
    assert abs(pub1 - ctrl['kappa_recalcule']) < 1e-12
    v1 = ([f for f in fa if V2.cle_unite(f) not in exclues], [f for f in fb if V2.cle_unite(f) not in exclues], cle_rows, ctrl)
    res = mesurer_lot(f1, f2, cle, v1, extras=False)
    meta = publie['meta']
    md_pub = (P / 'accord_v2' / 'RESULTATS_ACCORD_V2.md').read_text(encoding='utf-8')
    md_new = V2.rendre_md_v2(res, meta)
    diffs = {}
    for k in publie:
        if k == 'meta':
            continue
        diffs[k] = egaux_json(json.loads(json.dumps(res[k])), publie[k], k)
    diffs['_cles_en_trop'] = sorted(set(res) - set(publie))
    ok = not any(diffs.values()) and md_new == md_pub
    sp = res['fonction']['seuil_protocole']
    spp = publie['fonction']['seuil_protocole']
    lignes = [
        '# Contrôle : le script redonne les chiffres du pilote v2 (C, D)\n',
        'Option de compatibilité v2 (`indexer(..., compat_v2=True)` : schéma `fiche-banc-definitions/2`), mêmes briques `V2.mesurer_v2` et `V2.rendre_md_v2`, exclusions par défaut du script v2 '
        '(`%s`), comparaison v1 / v2 comprise (fiches A, B, `resultats_accord.json`). Référence : `pilote/accord_v2/resultats_accord_v2.json` et `RESULTATS_ACCORD_V2.md`.\n' % ', '.join(exclues),
        '**Résultat : %s.** Clés comparées (hors `meta`) : %d ; différences : %d ; rapport MD recalculé identique au publié : %s.\n' % (
            'IDENTIQUE' if ok else 'DIFFÉRENCES', len(publie) - 1, sum(len(v) for v in diffs.values()), 'oui' if md_new == md_pub else 'non'),
        V1.table_md(['mesure', 'recalculé', 'publié'], [
            ['κ fonction avec D8', V1.f3(sp['avec_D8']['kappa']), V1.f3(spp['avec_D8']['kappa'])],
            ['IC 95 % avec D8', '[%s ; %s]' % tuple(V1.f3(x) for x in sp['avec_D8']['ic95']), '[%s ; %s]' % tuple(V1.f3(x) for x in spp['avec_D8']['ic95'])],
            ['κ fonction sans D8', V1.f3(sp['sans_D8']['kappa']), V1.f3(spp['sans_D8']['kappa'])],
            ['IC 95 % sans D8', '[%s ; %s]' % tuple(V1.f3(x) for x in sp['sans_D8']['ic95']), '[%s ; %s]' % tuple(V1.f3(x) for x in spp['sans_D8']['ic95'])],
            ['κ représentabilité (1re lecture)', V1.f3(res['representabilite']['premiere_lecture']['kappa']), V1.f3(publie['representabilite']['premiere_lecture']['kappa'])],
            ['κ ambiguïté', V1.f3(res['ambiguite']['kappa']), V1.f3(publie['ambiguite']['kappa'])],
            ['Φ identique (sans marque)', res['lecture_phi']['sans_marque']['unites_identiques'], publie['lecture_phi']['sans_marque']['unites_identiques']],
            ['constructions non appariées (C, D)', '%d, %d' % (res['fonction']['alignement']['non_appariees_1'], res['fonction']['alignement']['non_appariees_2']),
             '%d, %d' % (publie['fonction']['alignement']['non_appariees_1'], publie['fonction']['alignement']['non_appariees_2'])]]),
        'Différences par clé : ' + ('aucune.' if not any(diffs.values()) else '; '.join('%s : %s' % (k, v) for k, v in diffs.items() if v)) + '\n']
    texte = '\n'.join(lignes) + '\n'
    if sortie_md:
        pathlib.Path(sortie_md).parent.mkdir(parents=True, exist_ok=True)
        pathlib.Path(sortie_md).write_text(texte, encoding='utf-8')
    return ok, texte


def lancer_controles(lots_dir, sortie):
    """Déterminisme (deux exécutions en processus séparés, PYTHONHASHSEED différents, comparées au octet près et aux sorties officielles), ancien --jouets,
    compatibilité v2 sur C, D, sommes des annotations."""
    lots_dir, sortie = pathlib.Path(lots_dir), pathlib.Path(sortie)
    sortie.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, LANG='C.UTF-8', LC_ALL='C.UTF-8')
    o = ['# Contrôles du script `accord_lots_v21.py`\n']
    tmp = pathlib.Path(tempfile.mkdtemp(prefix='accord_lots_ctrl_'))
    try:
        # 1. déterminisme
        sums = []
        for k, seed in enumerate(('1', '2')):
            d = tmp / ('run%d' % k)
            e = dict(env, PYTHONHASHSEED=seed)
            p = subprocess.run([sys.executable, '-I', str(pathlib.Path(__file__).resolve()), 'accord', str(lots_dir), '--sortie', str(d), '--script-v2', str(V2.__file__)], capture_output=True, text=True, env=e)
            if p.returncode != 0:
                raise SystemExit('exécution %d échouée : %s' % (k, p.stderr))
            sums.append({ch.relative_to(d).as_posix(): V1.sha256_fichier(ch) for ch in sorted(d.rglob('*')) if ch.is_file()})
        officiel = pathlib.Path(lots_dir) / 'accord'
        ref = {ch.relative_to(officiel).as_posix(): V1.sha256_fichier(ch) for l in ('lot_01', 'lot_02', 'combine') for ch in sorted((officiel / l).rglob('*')) if ch.is_file()}
        o.append('## 1. Déterminisme\n')
        o.append('Deux exécutions de `accord` en processus séparés (PYTHONHASHSEED = 1 puis 2) : %d fichiers ; sorties identiques entre elles : **%s** ; identiques aux sorties publiées dans `accord/` : **%s**.\n' % (
            len(sums[0]), 'oui' if sums[0] == sums[1] else 'NON', 'oui' if sums[0] == ref else 'NON'))
        ok1 = sums[0] == sums[1]
        # 2. jouets
        ancien = pathlib.Path(V2.__file__)
        jd = tmp / 'jouets'
        jd.mkdir()
        p = subprocess.run([sys.executable, '-I', str(ancien), '--jouets', str(GUIDE_V2_EXEMPLES), str(jd)], capture_output=True, text=True, env=env)
        o.append('## 2. Test `--jouets` de `accord_pilote_v2.py` (non modifié)\n')
        o.append('Commande : `python3 -I accord_pilote_v2.py --jouets guide_v2/exemples DEST` ; code de retour %d ; sortie : `%s`.\n' % (p.returncode, p.stdout.strip() or p.stderr.strip()[-300:]))
        ok2 = p.returncode == 0
        # empreinte du script v2 : celle du dossier du pilote
        somme_pilote = dict(reversed(l.split('  ')) for l in (PILOTE / 'accord_v2' / 'SHA256SUMS.txt').read_text(encoding='utf-8').split('\n') if l)
        o.append('Empreinte de `accord_pilote_v2.py` : %s ; empreinte consignée dans `pilote/accord_v2/SHA256SUMS.txt` : %s ; %s.\n' % (
            V1.sha256_fichier(ancien), somme_pilote['scripts/accord_pilote_v2.py'], 'inchangé' if V1.sha256_fichier(ancien) == somme_pilote['scripts/accord_pilote_v2.py'] else 'DIFFÉRENT'))
        # 3. pilote v2
        ok3, texte = verifier_pilote(sortie / 'COMPARAISON_PILOTE_V2.md')
        o.append('## 3. Compatibilité : chiffres du pilote v2 (C, D)\n')
        o.append('Détail et comparaison clé par clé : `COMPARAISON_PILOTE_V2.md`. Résultat : **%s**.\n' % ('identique' if ok3 else 'DIFFÉRENCES'))
        # 4. sommes
        attendu = [l.split('  ') for l in (lots_dir / 'annotations_initiales' / 'SHA256SUMS.txt').read_text(encoding='utf-8').split('\n') if l]
        bad = [n for s, n in attendu if V1.sha256_fichier(lots_dir / 'annotations_initiales' / n) != s]
        o.append('## 4. Sommes de `annotations_initiales/SHA256SUMS.txt`\n')
        o.append('%d fichiers vérifiés ; non conformes : %s.\n' % (len(attendu), ', '.join(bad) or 'aucun'))
        ok4 = not bad
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    (sortie / 'CONTROLES.md').write_text('\n'.join(o) + '\n', encoding='utf-8')
    return ok1 and ok2 and ok3 and ok4


# ------------------------------------------------------------------------------------------------------------------------ générique

def produire_generique(args):
    exclues = list(args.exclure)
    raw1, raw2 = V1.lire_json(args.fiches_1), V1.lire_json(args.fiches_2)
    presentes = sorted({V2.cle_unite(f) for f in raw1 + raw2} & set(exclues))
    f1 = indexer([f for f in raw1 if V2.cle_unite(f) not in exclues], '--fiches-1', args.compat_v2)
    f2 = indexer([f for f in raw2 if V2.cle_unite(f) not in exclues], '--fiches-2', args.compat_v2)
    cle = lire_cle(args.cle)
    controler_cle(f1, cle, '--fiches-1')
    res = mesurer_lot(f1, f2, cle)
    meta = meta_commun({'fiches_1': V1.sha256_fichier(args.fiches_1), 'fiches_2': V1.sha256_fichier(args.fiches_2), 'cle': V1.sha256_fichier(args.cle)}, exclues, presentes, res['n_unites'])
    n1, n2 = res['annotateurs']
    ecrire_sorties(args.sortie, res, meta, '# Accord entre annotateurs %s et %s, guide v2.1 (PROTOCOLE_BANC.md, § 5)' % (n1, n2), 'Mesure seule. %d unités.' % res['n_unites'], pathlib.Path(__file__).resolve())


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--script-v2', default=str(SCRIPT_V2_DEFAUT))
    sp = ap.add_subparsers(dest='cmd', required=True)
    for nom in ('accord', 'conformite', 'controles'):
        s = sp.add_parser(nom)
        s.add_argument('lots_dir')
        s.add_argument('--sortie')
        s.add_argument('--script-v2', default=argparse.SUPPRESS)
    g = sp.add_parser('generique')
    g.add_argument('--fiches-1', required=True)
    g.add_argument('--fiches-2', required=True)
    g.add_argument('--cle', required=True)
    g.add_argument('--sortie', required=True)
    g.add_argument('--compat-v2', action='store_true')
    g.add_argument('--exclure', action='append', default=[])
    g.add_argument('--script-v2', default=argparse.SUPPRESS)
    a = ap.parse_args(argv)
    init(pathlib.Path(a.script_v2))
    if a.cmd == 'accord':
        produire_accord(a.lots_dir, a.sortie or pathlib.Path(a.lots_dir) / 'accord')
    elif a.cmd == 'conformite':
        c = produire_conformite(a.lots_dir, a.sortie or pathlib.Path(a.lots_dir) / 'conformite')
        print(json.dumps(c, sort_keys=True))
    elif a.cmd == 'controles':
        ok = lancer_controles(a.lots_dir, a.sortie or pathlib.Path(a.lots_dir) / 'accord' / 'verification')
        print('controles : %s' % ('OK' if ok else 'ÉCHEC'))
        if not ok:
            sys.exit(1)
    else:
        produire_generique(a)


if __name__ == '__main__':
    main(sys.argv[1:])
