#!/usr/bin/env python3
"""Construit registre.jsonl et corrections_proposees.jsonl (version 1.0.0).
Entrée : textes Iconclass sous /home/user/donnees (lecture seule). Sortie : dossier donné en argument.
Usage : python3 -I construire_registre.py <dossier_sortie>
Les textes originaux sont recopiés des fichiers (jamais saisis à la main) ; chaque copie est contrôlée par verifier_registre.py.
Aucune correction n'est écrite dans registre.jsonl."""
import sys, os, re, json, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib_iconclass import *
from types_histoire import typ

OUT = sys.argv[1]
DATE = '2026-12-15'
VERSION = '1.0.0'
E = load_lang('en'); F = load_lang('fr')
CH, PAR, INFO = load_notations()
OTHER = {}
def other(lang):
    if lang not in OTHER: OTHER[lang] = load_lang(lang)
    return OTHER[lang]

def T(lang, n, role, occ=0):
    d = {'en': E, 'fr': F}.get(lang) or other(lang)
    rel, ln, t = d[n][occ]
    return {'langue': lang, 'notation': n, 'texte': t, 'fichier': rel, 'ligne': ln, 'role': role}

def lab(lang, n, occ=0):
    return ({'en': E, 'fr': F}.get(lang) or other(lang))[n][occ][2]

def autres_langues(n):
    out = {}
    for lg in LANGS:
        if lg in ('en', 'fr'): continue
        d = other(lg)
        if n in d:
            rel, ln, t = d[n][0]
            out[lg] = {'texte': t, 'fichier': rel, 'ligne': ln}
    return out

KW = {'fr': load_kw('fr'), 'en': load_kw('en')}
def mots_cles(n):
    out = {}
    for lg in ('fr', 'en'):
        l = KW[lg].get(n, [])[:40]
        if l: out[lg] = [{'valeur': k, 'fichier': f, 'ligne': i} for f, i, k in l]
    return out

ENTRIES = []; CORR = []
def add(**kw):
    e = {'id': 'RES-%04d' % (len(ENTRIES) + 1)}
    e.update(kw)
    e.setdefault('version_introduite', VERSION)
    e['mots_cles'] = mots_cles(e['notation'])
    ENTRIES.append(e)
    return e['id']

def corr(rid, notation, langue, orig, proposee, nature, provenance, justification, confiance):
    CORR.append({'id': 'COR-%04d' % (len(CORR) + 1), 'id_registre': rid, 'notation': notation, 'langue': langue,
                 'champ': 'libelle', 'valeur_originale': {'texte': orig['texte'], 'fichier': orig['fichier'], 'ligne': orig['ligne']},
                 'valeur_proposee': proposee, 'nature': nature, 'provenance': provenance, 'justification': justification,
                 'confiance': confiance, 'statut': 'proposee_non_appliquee', 'validation_requise': True,
                 'version_introduite': VERSION})

EFFET_FR_FAUX = ("Toute lecture du libellé fr de cette notation lit un texte qui ne la décrit pas. L'adjudication ne retient pas ce libellé comme "
                 "source et suit l'autre langue (E-7, E-8) ; chaque langue reste jugée sur son propre libellé (E-9). "
                 "Les mots-clés fr (kw/fr, champ mots_cles) suivent le libellé fr fautif dans les cas relus (racines 95B : 48 sur 49 ; 25F72(SQUID) ; 11H(JOHN)4 ; 92L7211 ; 92L7216) : l'index fr par mots-clés est faux pour ces notations.")
EFFET_FR_FAUX_EXT = ("Même effet que pour les entrées citées aux errata (E-7, E-8), appliqué ici par extension : la décision de l'orchestrateur "
                     "n'a pas encore été prise pour cette notation. En attendant, un libellé fr de ce type ne devrait pas servir de source. "
                     "Les mots-clés fr (champ mots_cles) suivent en général le libellé fr fautif (voir LISEZMOI, § mots-clés) : à contrôler avant tout usage.")
VERIF_CHERCHEUR = lambda methode, resultat: {'statut': 'verifiee', 'par': 'chercheur (agent, rôle chercheur)', 'date': DATE, 'methode': methode, 'resultat': resultat}
def prov(*items): return list(items)
P_ERR = lambda n, qui=None, extra='': {'type': 'erratum', 'ref': 'ERRATA_GUIDE_V2_1.md, ' + n + (' ; ' + qui if qui else '') + (' ; ' + extra if extra else ''),
        'chemin': '/home/user/donnees/etudes/compilation_A_1412/banc/ERRATA_GUIDE_V2_1.md'}
P_CH = lambda ref: {'type': 'releve_chercheur', 'ref': ref, 'chemin': '/home/user/donnees/registre_ressources/scripts/'}
V1 = {'par': 'orchestrateur', 'date': '2026-12-15', 'ref': 'errata'}   # première vérification citée par l'errata
SIGNALE = lambda qui, ref: {'par': qui + ' (signalement)', 'statut': 'non_verifiee_a_l_errata', 'date': '2026-12-15', 'ref': ref}

# ---------------------------------------------------------------- blocs de libellés fr décalés (détecteur de bloc)
def one(lbl, lang):
    t = typ(lbl, lang); return t[0] if len(t) == 1 else None
BLOCS = []
for P, cs in CH.items():
    cs = [c for c in cs if c in E and c in F]
    if len(cs) < 4: continue
    ET = [one(E[c][0][2], 'en') for c in cs]; FT = [one(F[c][0][2], 'fr') for c in cs]
    base = sum(1 for i in range(len(cs)) if ET[i] and ET[i] == FT[i]); best = None
    for k in (1, 2, 3, -1, -2, -3):
        m = [i for i in range(len(cs)) if 0 <= i + k < len(cs) and FT[i] and FT[i] == ET[i + k] and ET[i] != FT[i]]
        if len(m) >= 3 and len(m) > base and (best is None or len(m) > len(best[1])): best = (k, m)
    if best: BLOCS.append((P, best[0], cs, best[1]))
BLOC_PARENTS = {b[0]: b for b in BLOCS}
assert sorted(BLOC_PARENTS) == ['92L721', '92L722', '95B(...)', '96A191'], sorted(BLOC_PARENTS)
TYPE_NOM = {'jeunesse': 'première période de la vie', 'amours': 'les amours', 'exploits': 'exploits majeurs', 'agressif': 'activités agressives, hostiles', 'non_agressif': 'activités non-agressives, amicales ou neutres', 'souffrance': 'souffrance, mésaventures', 'aspects': 'aspects spécifiques, allégoriques', 'attributs': 'attributs', 'progeniture': 'progéniture, compagnons, suite', 'triomphe': 'triomphe', 'veneration': 'culte, honoré par', 'naissance': 'naissance', 'enfance': 'enfance, éducation', 'apotheose': 'apothéose, déification'}
FR_CANON = {'jeunesse': 'première période de la vie, petite enfance', 'amours': 'les amours'}

# ---------------------------------------------------------------- racines 95B(NOM)
ROOTS = sorted([n for n in CH if re.fullmatch(r'95B\(.+\)', n) and n != '95B(...)'], key=lambda n: INFO[n])
SEQ = ['95B(...)7', '95B(...)8'] + ROOTS            # SEQ[i] porte (à tort) le libellé de ROOTS[i-2+2]... voir contrôle ci-dessous
def nom_histoire(t):
    m = re.match(r'^\(histoire [^)]*\)\s*(.*)$', t); return m.group(1) if m else t
for i, r in enumerate(ROOTS):                         # contrôle de la règle : le libellé au rang i de SEQ est celui de ROOTS[i]
    kids = [F[c][0][2] for c in CH[r] if c in F]
    if kids:
        assert any(nom_histoire(F[SEQ[i]][0][2]) in k for k in kids), (r, SEQ[i])
    else:
        assert r in ('95B(THEONOE)', '95B(TYRO)')

EFFET_ROOT = EFFET_FR_FAUX
# ============================================================ GROUPE A : entrées citées par l'errata
# A1 : 25F72(SQUID) -- E-4
n = '25F72(SQUID)'
rid_squid = add(notation=n, langues=['fr', 'de'], categorie='erreur_confirmee', famille=None,
    textes_originaux=[T('fr', n, 'concerne'), T('de', n, 'concerne'), T('en', n, 'reference'), T('fr', '25F72(SNAIL)', 'contexte'), T('fr', '25F72(OYSTER)', 'contexte')],
    constat=("Le libellé fr de 25F72(SQUID) est « Persès (+ apothéose, déification) » ; le libellé en est « molluscs: squid » et les libellés fr des frères sont de la forme "
             "« mollusques : X ». Le libellé de de est « Perses (+ Apotheose, Vergöttlichung) » : même défaut. Les autres langues présentes (fi, it, jp, pt, zh) portent un libellé de mollusque ; cz a le libellé anglais (identique à en). "
             "La chaîne exacte du libellé fr n'apparaît sur aucune autre notation des textes en et fr ; la plus proche est 91B133 (en « Perses », fr « Persès »), sans « (+ apothéose, déification) ». "
             "L'affirmation de E-4 selon laquelle ces libellés « appartiennent à une autre notation » est donc vérifiée pour la partie « étranger à 25F72(SQUID) » ; la notation d'origine n'est pas identifiable dans les textes de libellés. Les mots-clés fr de 25F72(SQUID) (Gaia, Persès, Titans, Uranus, apothéose, cosmogonie, théogonie, souffrance…) relèvent de la mythologie de Persès (91B133), non des mollusques : le défaut est donc aussi dans kw/fr, et l'origine est à chercher dans le sous-arbre de 91B133 (non identifiée précisément)."),
    critere_de_decision="Libellé démontrablement étranger à la notation (aucun lien avec « calmar » ni avec la forme « mollusques : X »), constaté par comparaison avec en et avec les frères : erreur_confirmee.",
    verification=VERIF_CHERCHEUR("Lecture des lignes exactes dans txt_fr_2_3.txt et iconclass-data/txt/de/txt_de_2_3.txt ; recherche de la chaîne exacte dans tous les libellés fr et en ; comparaison avec les 13 langues.",
        "Défaut confirmé en fr (l. 1041) et en de (l. 1041). Origine de la chaîne non retrouvée."),
    verification_anterieure=dict(V1, ref='E-4 (vérifié dans entrees/iconclass.pl, l. 291805 fr et 184990 de)'),
    effet_traitements=EFFET_FR_FAUX + " Les annotateurs ne se sont pas servis de ces libellés (E-4).",
    provenance=prov(P_ERR('E-4', 'chantier B, distinction ressource / transformation'), P_CH('re-vérification dans les textes bruts, 15/12')),
    autres_langues=autres_langues(n), correction_proposable='non',
    note_correction="Aucune correction dérivable des textes : le libellé juste (« mollusques : calmar » ?) serait une traduction nouvelle, hors de ce qu'établissent les données.")

# A2 : 95B(HERO & LEANDER) -- E-4 ; A3 : 95B(POLYXENA) -- E-7 ; A4 : 95B(COMAETHO) -- E-9
CITED_ROOTS = {
 '95B(HERO & LEANDER)': (prov(P_ERR('E-4', 'annotateur E ; vérifié par l\'orchestrateur dans iconclass.pl, l. 314533')),
                        "Le parent français de 95B(HERO & LEANDER) dit « Ino » alors que l'anglais dit « Hero and Leander »."),
 '95B(POLYXENA)': (prov(P_ERR('E-7', 'relevé par les annotateurs ; vérifié par l\'orchestrateur dans iconclass.pl, l. 314939')),
                   "Le libellé fr est « (histoire de) Scylla » ; le libellé en est « Polyxena »."),
 '95B(COMAETHO)': (prov(P_ERR('E-9', 'parent fr de l\'unité 2f8c4d84 signalé par l\'arbitre A5 comme défaut de la ressource')),
                   "Le parent fr « (histoire des) Danaïdes » (unité 2f8c4d84) est incohérent avec la notation, l'arbitre ayant suivi le parent anglais."),
}
RID = {}
def entree_racine95B(r, cited=None):
    i = ROOTS.index(r)
    fr_lbl = F[r][0][2]
    src = SEQ[i]                                       # position qui porte à tort le libellé voisin ; ici : libellé juste = F[SEQ[i]]
    juste = F[SEQ[i]][0][2]
    # la notation dont le libellé fr courant est celui de la racine r + 2 rangs
    qui_porte_le_notre = [x for x in ROOTS if F.get(x) and nom_histoire(F[x][0][2]) == nom_histoire(F[r][0][2])]
    # l'unique notation dont le libellé juste (dérivé) est le libellé courant de r :
    j = ROOTS.index(r) + 2
    destin = ROOTS[j] if j < len(ROOTS) else None
    textes = [T('fr', r, 'concerne'), T('en', r, 'reference')]
    k1 = r + '1'
    if k1 in F: textes.append(T('fr', k1, 'contexte'))
    if destin and destin in F: textes.append(T('fr', destin + '1', 'contexte') if destin + '1' in F else T('fr', destin, 'contexte'))
    textes.append(T('fr', SEQ[i], 'contexte')) if SEQ[i] != r else None
    constat = ("Le libellé fr de la racine %s est « %s » ; le libellé en est « %s »." % (r, fr_lbl, E[r][0][2]))
    if destin and destin in F:
        constat += (" Ce libellé fr est celui de la racine %s (son enfant fr %s s'intitule « %s ») : les libellés fr des racines 95B(NOM) sont décalés de deux rangs "
                    "(règle contrôlée sur les 49 racines dont les enfants existent en fr, 49 sur 49)." % (destin, destin + '1', F[destin + '1'][0][2]))
    elif destin:
        constat += (" Ce libellé fr est celui de la racine %s, qui n'a aucune ligne en fr (ni elle ni ses enfants) : les libellés fr des racines 95B(NOM) sont décalés de deux rangs "
                    "(règle contrôlée sur les 49 racines dont les enfants existent en fr, 49 sur 49)." % destin)
    if k1 in F:
        constat += " Les enfants fr de la notation portent le nom correct (« %s »)." % F[k1][0][2]
    constat += " Le libellé fr attendu, « %s », se lit sur %s (l. %d)." % (juste, SEQ[i], F[SEQ[i]][0][1])
    base = dict(notation=r, langues=['fr'], categorie='erreur_confirmee', famille='F-DECALAGE-95B-RACINES',
        textes_originaux=textes, constat=constat,
        critere_de_decision="Libellé fr d'une autre notation, démontré par la règle de décalage de deux rangs et par la cohérence avec les libellés fr des enfants : erreur_confirmee. Il ne s'agit pas d'une divergence réelle entre langues.",
        verification=VERIF_CHERCHEUR("Script construire_registre.py : pour chacune des 51 racines 95B(NOM) (ordre de notations.txt), le nom du libellé fr courant de la racine i-2 de la séquence [95B(...)7, 95B(...)8, racines...] "
                                     "est cherché dans les libellés fr des enfants de la racine i.", "Confirmé pour 49/49 racines dont les enfants existent en fr."),
        effet_traitements=EFFET_FR_FAUX if cited else EFFET_FR_FAUX_EXT,
        autres_langues=autres_langues(r), correction_proposable='oui')
    if cited:
        base['provenance'] = cited[0] + [P_CH('famille 95B contrôlée par script')]
        base['constat'] = cited[1] + ' ' + base['constat']
        base['verification_anterieure'] = (SIGNALE('arbitre A5', cited[0][0]['ref']) if r == '95B(COMAETHO)' else dict(V1, ref=cited[0][0]['ref']))
    else:
        base['provenance'] = [P_CH('relevé de la même famille que E-4, E-7, E-9 ; détecteur de décalage de racines 95B')]
    rid = add(**base); RID[r] = rid
    # correction (si les enfants du texte confirment)
    if i >= 0:
        just = ("Libellé fr de la position i-2 de la séquence des racines (donc déjà présent dans la ressource) ; le nom correspond au nom des enfants fr de la notation. "
                "Aucun libellé en n'est utilisé : la forme fr (« histoire de » ou non) suit les enfants fr, sans converger vers l'anglais.")
        conf = 'eleve' if k1 in F else 'moyen'
        if k1 not in F:
            just += " Les enfants fr sont absents : confiance moyenne (voir RES de la même famille)."
        corr(rid, r, 'fr', {'texte': fr_lbl, 'fichier': F[r][0][0], 'ligne': F[r][0][1]}, juste, 'restauration_interne',
             [{'type': 'derivation_interne', 'ref': 'libellé fr de %s (%s:%d)' % (SEQ[i], F[SEQ[i]][0][0], F[SEQ[i]][0][1])}], just, conf)
    return rid

for r in ('95B(HERO & LEANDER)', '95B(POLYXENA)', '95B(COMAETHO)'):
    entree_racine95B(r, CITED_ROOTS[r])
# complément pour A4 : identification de la notation du parent
ENTRIES[[e['notation'] for e in ENTRIES].index('95B(COMAETHO)')]['constat'] += (
    " Vérification demandée : la seule notation dont le libellé fr est exactement « (histoire des) Danaïdes » est 95B(COMAETHO) (l. 4643) ; le libellé fr de 95B(DANAIDS) est « (histoire d') Hécube ». "
    "L'unité 2f8c4d84 est donc un descendant de 95B(COMAETHO) (le libellé en du parent est « (story of) Comaetho », incohérent avec « Danaïdes ») ; la correspondance exacte unité-notation n'a pas été consultée (fichiers du banc interdits).")

# A5 : 92L7213 (E-7) et A6 : 92L7216 (parent de 92L72168, E-8) : membres du bloc 92L721, traités plus bas avec provenance spéciale
SPECIAL_BLOC = {
 '92L7213': (prov(P_ERR('E-7', 'relevé par les annotateurs ; vérifié par l\'orchestrateur dans iconclass.pl, l. 311439 (fr) et l. 245321 (en)')),
             "Les deux langues ne disent pas la même chose (E-7)."),
 '92L7216': (prov(P_ERR('E-8', 'lecture première du lot 04 ; unité 51184852, notation 92L72168, parent fr 92L7216')),
             "Le parent fr de 92L72168 (unité 51184852) se lit « Chiron - attributs », incohérent avec la notation ; le parent anglais est cohérent."),
}

# A7 : 11H(JOHN)4 -- E-10
n = '11H(JOHN)4'
rid_john = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille=None,
    textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'reference'), T('fr', '97HH9(...)', 'contexte'), T('fr', '11H(JOHN)5', 'contexte')],
    constat=("Le libellé fr de 11H(JOHN)4 est « autres métamorphoses de femmes (avec NOM) en eau, air ou un autre élément (+ variante) », sans rapport avec saint Jean ; le libellé en décrit l'apôtre Jean l'Évangéliste "
             "(« … non-miraculous activities and events ~ male saint »). Les frères fr (11H(JOHN)5, 11H(JOHN)6…) décrivent l'apôtre. Le même texte, sans « (+ variante) », est le libellé fr de 97HH9(...) (l. 6120 de txt_fr_9.txt). "
             "Les autres langues disponibles (cz, de, fi, it, jp, pt) décrivent saint Jean (le libellé fi est resté en partie en anglais)."),
    critere_de_decision="Libellé fr étranger à la notation et retrouvé (à « (+ variante) » près) sur une autre notation : erreur_confirmee.",
    verification=VERIF_CHERCHEUR("Lecture de txt_fr_0_1.txt l. 3953 et txt_en_0_1.txt l. 3953 ; recherche de la chaîne dans txt_fr_9.txt ; comparaison avec les frères et les autres langues.", "Défaut confirmé."),
    verification_anterieure=dict(V1, ref='E-10 (txt_fr_0_1.txt)'),
    effet_traitements=EFFET_FR_FAUX + " (E-10 : l'adjudication ne prend pas ce libellé comme source.)",
    provenance=prov(P_ERR('E-10', 'lectures premières des lots 09 et 10 ; sœur citée à la feuille ff1dcede'), P_CH('re-vérification, 15/12')),
    autres_langues=autres_langues(n), correction_proposable='non',
    note_correction="Le libellé fr juste n'est dérivable d'aucun autre libellé fr de la ressource (les frères ont une autre forme) : pas de correction proposée.")

# A8 : 98B(VESPASIAN)9 -- E-10 (erreur de langue) ; traité avec le groupe erreur de langue plus bas
# A9 : 71N1342 -- E-10
n = '71N1342'
rid_elisha = add(notation=n, langues=['fr'], categorie='erreur_de_traduction', famille=None,
    textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'reference')],
    constat=("Le libellé en dit que le roi d'Israël parle avec « Elisha's servant » ; le libellé fr dit « en conversation avec Élisée » : le fr omet « servant » et désigne le prophète lui-même. "
             "Toutes les autres langues disponibles portent « le serviteur / les serviteurs d'Élisée » : es « el siervo de Eliseo », it « il servo di Eliseo », pt « o servo de Eliseu », de « Elischas Dienern », cz « Elíšovým služebníkem », jp « エリシャの従者 ». "
             "Le reste de la phrase est équivalent (traduction clause à clause)."),
    critere_de_decision="Même énoncé, structure parallèle, un seul élément omis, et six autres langues indépendantes alignées sur en : erreur_de_traduction (omission), non divergence réelle. Le récit biblique (2 R 8,4-6) place le roi en conversation avec le serviteur Guéhazi, non avec Élisée : indice externe, non vérifié ici dans une édition.",
    verification=VERIF_CHERCHEUR("Lecture des lignes 3962 (en) et 3961 (fr) de txt_*_5_6_7_8.txt ; comparaison avec les 6 autres langues disponibles de iconclass-data (même commit).", "Omission de « serviteur » confirmée en fr ; en, de, es, it, pt, cz, jp concordent."),
    verification_anterieure=SIGNALE('arbitre A10', "E-10 : non encore vérifié par l'orchestrateur"),
    effet_traitements="Chaque langue est jugée sur son propre libellé (E-10) : un lecteur fr lit « Élisée » comme interlocuteur du roi ; un lecteur en lit « le serviteur d'Élisée ». Le libellé fr ne doit pas être aligné sur l'anglais par le moteur ; la correction proposée est séparée.",
    provenance=prov(P_ERR('E-10', "signalé par l'arbitre A10, lecture première des lots 09 et 10"), P_CH('vérification, 15/12')),
    autres_langues=autres_langues(n), correction_proposable='oui')
corr(rid_elisha, n, 'fr', {'texte': lab('fr', n), 'fichier': F[n][0][0], 'ligne': F[n][0][1]},
     lab('fr', n).replace("en conversation avec Élisée", "en conversation avec le serviteur d'Élisée"), 'traduction_a_valider',
     [{'type': 'alignement_multilingue', 'ref': 'es, it, pt, de, cz, jp : « serviteur d\'Élisée » ; en : « Elisha\'s servant »'}],
     "Insertion de « le serviteur d'» seule, le reste du libellé fr inchangé. Fondée sur l'accord de 6 autres langues (cz, de, es, it, jp, pt), pas sur l'anglais seul.", 'eleve')

# A10 : 11H(LUKE)52 -- E-9 : divergence sémantique réelle (aucune correction)
n = '11H(LUKE)52'
rid_luke = add(notation=n, langues=['fr', 'en'], categorie='divergence_semantique', famille=None,
    textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'concerne')],
    constat=("Le libellé fr est « St Luc montrant le portrait à la Madone » : la Madone est la destinataire de la présentation. Le libellé en est « St. Luke showing the portrait of the Madonna » : la Madone est le sujet du portrait. "
             "Les deux scènes existent dans l'iconographie (E-9). Les cinq autres langues disponibles (cz, de, it, jp, pt) lisent « portrait de la Madone » comme l'anglais ; le fr est donc isolé parmi sept langues, ce qui rend plausible une erreur de traduction (« de » rendu par « à »), sans l'établir : "
             "la lecture fr dénote une scène iconographique existante, contrairement au cas 71N1342."),
    critere_de_decision="Les deux libellés sont intelligibles, attribuables à la notation, et dénotent deux scènes iconographiques valides : divergence_semantique. L'isolement du fr parmi 7 langues est un indice, non une preuve ; on ne tranche pas.",
    verification=VERIF_CHERCHEUR("Lecture de la ligne 4522 de txt_fr_0_1.txt et txt_en_0_1.txt ; comparaison avec cz, de, it, jp, pt.", "Divergence confirmée ; cause (erreur de traduction ou choix de lecture) non établie."),
    verification_anterieure=dict(V1, ref="E-9 (vérifiée par l'orchestrateur dans les textes de la ressource)"),
    effet_traitements="L'adjudication juge chaque langue sur son propre libellé (E-9). Les représentations fr et en ne sont pas rapprochées : la divergence est conservée. Un texte fr et un texte en décrivant la même œuvre peuvent donc être rattachés à des lectures différentes de 11H(LUKE)52.",
    provenance=prov(P_ERR('E-9', 'lecture première des lots 05 et 07 de l\'adjudication (unité 5a6fb55f)'), P_CH('comparaison multilingue, 15/12')),
    autres_langues=autres_langues(n), correction_proposable='non',
    note_correction="Aucune correction proposée : divergence réelle entre langues, à ne pas faire converger (décision de la propriétaire du 15/12).")

# A11 : 73B31 (et 73B3) -- E-8 ambiguïté du référentiel
n = '73B31'
rid_73 = add(notation=n, notations_liees=['73B3'], langues=['fr', 'en'], categorie='ambiguite_du_referentiel', famille=None,
    textes_originaux=[T('en', '73B3', 'contexte'), T('fr', '73B3', 'contexte'), T('en', n, 'concerne'), T('fr', n, 'concerne'), T('nl', '73B3', 'contexte')],
    constat=("73B3 est libellé « circumcision of the Christ-child by the priest in the temple (Luke 2:21) » (fr « … par le prêtre dans le temple … ») et son enfant 73B31 « circumcision of the Christ-child by Mary » (fr « … par Marie »). "
             "Un enfant qui précise « par Marie » ne peut pas être une spécialisation d'un parent « par le prêtre ». Le conflit est identique en en et en fr, et dans cz, de, es, it, jp, pt (libellés parallèles). "
             "Le libellé nl de 73B3 est « de besnijdenis », sans « par le prêtre » : le parent est plus étroit que l'enfant dans la plupart des langues, non dans toutes."),
    critere_de_decision="Le défaut est dans la structure du référentiel (parent plus étroit que son enfant), identique dans toutes les langues : ambiguite_du_referentiel ; ce n'est ni une erreur de langue ni de traduction. Qu'il s'agisse d'une erreur d'édition d'Iconclass n'est pas établi.",
    verification=VERIF_CHERCHEUR("Lecture de 73B3 et 73B31 (en l. 5272-5273 ; fr l. 5271-5272) ; filiation lue dans notations.txt ; comparaison avec les autres langues.", "Conflit confirmé ; ancien libellé nl suggère que le libellé de 73B3 a été précisé plus tard (hypothèse, non vérifiée)."),
    verification_anterieure=dict(V1, ref="E-8 : conflit interne à la feuille (libellé contre enfant) ; l'enfant n'exclut aucune lecture du libellé (pratique K21 de l'arbitre A1)"),
    effet_traitements="Une feuille de 73B3 (unité ddb3a703) a un enfant en conflit avec le libellé du parent ; l'enfant n'exclut aucune lecture du libellé (E-8). Pas de différence entre le traitement fr et en.",
    provenance=prov(P_ERR('E-8', 'lecture première du lot 04 ; feuille de 73B3, unité ddb3a703, enfant 73B31'), P_CH('vérification, 15/12')),
    autres_langues=autres_langues(n), correction_proposable='non', note_correction="Aucune correction : propriété du référentiel, identique dans les langues.")

# A12/A13 : E-6 lettres doublées
for n, p, qui in [('46AA63', '46A63', 'annotateur T'), ('11HH(PETRONILLA)13', '11HH(PETRONILLA)1', 'annotateur T')]:
    ref44 = '44GG522'
    add(notation=n, notations_liees=[p], langues=['fr', 'en'], categorie='ambiguite_du_referentiel', famille='F-LETTRE-DOUBLEE-UN-PARENT',
        textes_originaux=[T('en', n, 'concerne'), T('fr', n, 'concerne'), T('en', p, 'contexte'), T('fr', p, 'contexte')],
        constat=("%s n'a qu'un seul parent dans notations.txt (%s). À titre de comparaison, 44GG522 en a deux (44G522 et 44GG52). "
                 "La lettre doublée n'implique donc pas toujours un second parent (le parent « simple-lettre » n'existe pas : %s)." % (n, p, '46AA6' if n == '46AA63' else '11H(PETRONILLA)13')),
        critere_de_decision="Propriété de la structure du référentiel (convention des lettres doublées appliquée de façon non uniforme), indépendante de la langue : ambiguite_du_referentiel.",
        verification=VERIF_CHERCHEUR("Lecture des champs C de notations.txt (inversion en table des parents).", "1 parent confirmé pour %s ; 2 parents pour 44GG522." % n),
        verification_anterieure=dict(V1, ref='E-6 (annotateur T, vérifié dans entrees/iconclass.pl)'),
        effet_traitements="Le générateur de feuilles rend tous les parents de la ressource (E-6) ; la règle du guide § 4.10 supposant deux parents doit dire comment marquer la lettre doublée sans parent qualifié (v2.2).",
        provenance=prov(P_ERR('E-6', qui), P_CH('vérification dans notations.txt, 15/12')),
        autres_langues={}, correction_proposable='non', note_correction="Aucune correction : le référentiel n'est pas modifié.")

# ============================================================ GROUPE B : racines 95B(NOM) restantes
for r in ROOTS:
    if r in RID: continue
    if r in ('95B(THEONOE)', '95B(TYRO)'):
        i = ROOTS.index(r)
        add(notation=r, langues=['fr'], categorie='anomalie_suspectee', famille='F-DECALAGE-95B-RACINES',
            textes_originaux=[T('en', r, 'reference'), T('fr', SEQ[i], 'contexte')],
            constat=("La racine %s et ses 8 enfants (%s1 à %s8) existent en en mais n'ont aucune ligne dans les textes fr. Le libellé fr « %s » figure sur %s, deux rangs plus haut : "
                     "il semble être le libellé de %s, déplacé. La cause (décalage de deux libellés en fin de série) est cohérente avec la famille F-DECALAGE-95B-RACINES mais non établie pour les enfants manquants."
                     % (r, r, r, F[SEQ[i]][0][2], SEQ[i], r)),
            critere_de_decision="Absence de libellés fr, associée à un libellé fr étranger sur une autre notation ; l'absence elle-même est vérifiée, sa cause est une hypothèse : anomalie_suspectee.",
            verification=VERIF_CHERCHEUR("Comparaison des ensembles de clés en et fr ; lecture du libellé voisin.", "Absence de %s(…) en fr confirmée ; cause non établie." % r),
            effet_traitements="Aucun libellé fr pour cette notation ni pour ses enfants : le moteur ne peut lire que l'anglais pour ces notations (pas de repli silencieux à prévoir côté ressource ; à signaler au traitement).",
            provenance=[P_CH('relevé de la famille 95B ; détecteur de clés absentes en fr')], autres_langues=autres_langues(r), correction_proposable='non',
            note_correction="Aucune correction proposée : les libellés fr manquants seraient des traductions nouvelles.")
    else:
        entree_racine95B(r)

# ============================================================ GROUPE B : blocs d'enfants décalés
def entrees_bloc(P, k, cs, idx):
    aff = [cs[i] for i in idx]
    famille = 'F-DECALAGE-BLOC-FR:' + P
    for i in idx:
        c = cs[i]
        fr_l = F[c][0][2]; en_l = E[c][0][2]
        src = cs[i - k] if i - k >= 0 else None
        textes = [T('fr', c, 'concerne'), T('en', c, 'reference'), T('fr', P, 'contexte'), T('en', P, 'contexte')]
        # un enfant fr de c, pour montrer l'incohérence interne
        kid = next((x for x in CH.get(c, []) if x in F), None)
        if kid: textes.append(T('fr', kid, 'contexte')); textes.append(T('en', kid, 'contexte'))
        cited = SPECIAL_BLOC.get(c)
        constat = ("Dans les enfants de %s, le libellé fr de %s énonce le type « %s » alors que le libellé en énonce « %s » : le libellé fr a le type du frère de rang +%d (décalage constant de %d rangs, relevé sur %d frères consécutifs). "
                   % (P, c, TYPE_NOM[one(fr_l, 'fr')], TYPE_NOM[one(en_l, 'en')], k, k, len(idx)))
        if kid:
            constat += "Incohérence interne au fr : l'enfant %s est libellé « %s »." % (kid, F[kid][0][2])
        if cited: constat = cited[1] + ' ' + constat
        e = dict(notation=c, langues=['fr'], categorie='erreur_confirmee', famille=famille, textes_originaux=textes, constat=constat,
            critere_de_decision="Libellé fr d'un autre rang de la même famille (décalage constant), démontré par le détecteur de bloc ; contraire au libellé en et aux enfants fr : erreur_confirmee. Pas une divergence réelle entre langues.",
            verification=VERIF_CHERCHEUR("Script construire_registre.py (détecteur de bloc : pour un parent à ≥4 enfants, décalage k tel que le type fr de l'enfant i égale le type en de l'enfant i+k, sur ≥3 enfants et plus qu'à k=0). Résultat : 4 blocs dans toute la ressource.", "Confirmé."),
            effet_traitements=EFFET_FR_FAUX if cited else EFFET_FR_FAUX_EXT,
            autres_langues=autres_langues(c), correction_proposable='oui')
        if cited:
            e['provenance'] = cited[0] + [P_CH('famille de décalage contrôlée par script')]
            e['verification_anterieure'] = (SIGNALE('lecture première du lot 04', cited[0][0]['ref']) if c == '92L7216' else dict(V1, ref=cited[0][0]['ref']))
        else:
            e['provenance'] = [P_CH('relevé de la même famille que E-7 et E-8 (détecteur de bloc décalé)')]
        rid = add(**e); RID[c] = rid
        # correction
        if src is not None:
            val = F[src][0][2]
            corr(rid, c, 'fr', {'texte': fr_l, 'fichier': F[c][0][0], 'ligne': F[c][0][1]}, val, 'restauration_interne',
                 [{'type': 'derivation_interne', 'ref': 'libellé fr de %s (%s:%d)' % (src, F[src][0][0], F[src][0][1])}],
                 "Libellé fr du frère de rang -%d, dont le type (« %s ») est celui du libellé en de %s ; aucun mot de l'anglais n'est introduit." % (k, one(en_l, 'en'), c), 'eleve')
        else:
            t = one(en_l, 'en')
            pfx = F[P][0][2]
            if t in FR_CANON:
                val = pfx + ' - ' + FR_CANON[t]
                corr(rid, c, 'fr', {'texte': fr_l, 'fichier': F[c][0][0], 'ligne': F[c][0][1]}, val, 'reconstruction_a_valider',
                     [{'type': 'derivation_famille', 'ref': "libellé fr du parent (%s) + suffixe fr canonique du type « %s » attesté dans la ressource (ex. 95B(HERO & LEANDER)1, 95B(POLYXENA)2)" % (P, t)}],
                     "Le libellé fr de ce rang n'existe plus dans la série décalée (deux libellés perdus en tête de bloc) ; reconstruction par la forme « parent - suffixe » des autres familles. À valider.", 'moyen')
for P in ['92L721', '92L722', '95B(...)', '96A191']:
    _, k, cs, idx = BLOC_PARENTS[P]
    entrees_bloc(P, k, cs, idx)
# 95B(...)7 et 95B(...)8 : leurs libellés fr sont ceux des racines 95B(AEDON...) (membres du bloc 95B(...), hors détection par type)
for c, destin in (('95B(...)7', '95B(AEDON, WIFE OF POLYTECHNUS)'), ('95B(...)8', '95B(AEDON, WIFE OF ZETHUS)')):
    P = '95B(...)'
    src = '95B(...)5' if c == '95B(...)7' else '95B(...)6'
    rid = add(notation=c, langues=['fr'], categorie='erreur_confirmee', famille='F-DECALAGE-BLOC-FR:95B(...)',
        textes_originaux=[T('fr', c, 'concerne'), T('en', c, 'reference'), T('fr', destin, 'contexte'), T('fr', destin + '1', 'contexte'), T('fr', src, 'contexte')],
        constat=("Le libellé fr de %s est « %s », libellé de la racine %s (dont l'enfant fr %s1 se lit « %s »). Le libellé en de %s est « %s ». Fait suite au décalage de deux rangs des enfants 95B(...)1 à 95B(...)6."
                 % (c, F[c][0][2], destin, destin, F[destin + '1'][0][2], c, E[c][0][2])),
        critere_de_decision="Libellé fr d'une autre notation (nom propre d'une racine 95B), démontré par la cohérence avec ses enfants fr : erreur_confirmee.",
        verification=VERIF_CHERCHEUR("Lecture des lignes ; comparaison avec l'enfant fr de la racine nommée.", "Confirmé."),
        effet_traitements=EFFET_FR_FAUX_EXT, provenance=[P_CH('relevé de la même famille que E-4 et E-7')], autres_langues=autres_langues(c), correction_proposable='oui')
    RID[c] = rid
    corr(rid, c, 'fr', {'texte': F[c][0][2], 'fichier': F[c][0][0], 'ligne': F[c][0][1]}, F[src][0][2], 'restauration_interne',
         [{'type': 'derivation_interne', 'ref': 'libellé fr de %s (%s:%d)' % (src, F[src][0][0], F[src][0][1])}],
         "Même décalage de deux rangs que 95B(...)1 à 95B(...)6 : le libellé fr du rang -2 (« %s ») a le type du libellé en de %s." % (F[src][0][2][-40:], c), 'eleve')

# 92L723 : libellé fr déplacé de la série Chiron
n = '92L723'
rid = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille='F-DECALAGE-BLOC-FR:92L721',
    textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'reference'), T('fr', '92L7211', 'contexte'), T('fr', '92L724', 'contexte')],
    constat=("Le libellé fr de 92L723 est « %s » ; le libellé en est « Nessus ». Ce libellé fr est celui qui manque à 92L7211 (type « première période de la vie, petite enfance » de Chiron) : "
             "il semble être le libellé perdu en tête du bloc décalé 92L721. La notation voisine 92L724 est correcte (fr « (histoire de) Cyllarus »)." % F[n][0][2]),
    critere_de_decision="Libellé fr d'une autre notation (nom propre différent) : erreur_confirmee.",
    verification=VERIF_CHERCHEUR("Lecture des lignes ; recherche de la chaîne exacte dans les libellés fr (une seule occurrence).", "Confirmé."),
    effet_traitements=EFFET_FR_FAUX_EXT, provenance=[P_CH('relevé de la même famille que E-7 et E-8')], autres_langues=autres_langues(n), correction_proposable='oui')
corr(rid, n, 'fr', {'texte': F[n][0][2], 'fichier': F[n][0][0], 'ligne': F[n][0][1]}, 'Nessus', 'reconstruction_a_valider',
     [{'type': 'derivation_famille', 'ref': "92L723 n'a pas d'enfant fr ; le nom propre du libellé en est repris tel quel (nom propre invariant) ; la forme « (histoire de) Nessus » du voisin 92L724 est possible"}],
     "Le libellé fr ne se déduit pas d'enfants fr. Proposition minimale : le nom « Nessus ». À valider.", 'faible')

# ============================================================ GROUPE B : erreurs de langue (fr identique à en, ou fragment anglais)
EN_FUNC = set('the of and with in on for to a an as by from at is are his her their its or story portrait death apotheosis deification'.split())
LANG_ERR = []
for n_, lst in F.items():
    t = lst[0][2]
    if n_.startswith('85(') or n_ not in E: continue
    if t == E[n_][0][2]:
        w = set(re.findall(r"[A-Za-z']+", t.lower()))
        if len(w & EN_FUNC) >= 2: LANG_ERR.append(n_)
LANG_ERR.append('73EE162')   # fragment anglais dans un libellé fr (détecté séparément : fr ≠ en)
LANG_ERR = sorted(set(LANG_ERR), key=lambda x: (x != '98B(VESPASIAN)9', INFO.get(x, 10**9)))
assert LANG_ERR[0] == '98B(VESPASIAN)9', LANG_ERR
for n_ in LANG_ERR:
    cited = (n_ == '98B(VESPASIAN)9')
    t = F[n_][0][2]
    if n_ == '73EE162':
        constat = "Le libellé fr de 73EE162 est « %s » : son premier segment (« sleeping soldiers at the tomb of Christ ») est en anglais, le segment « - EE - le tombeau fermé » est en français. 73E162 (sa notation sans lettre doublée) a le libellé fr intégralement anglais." % t
    else:
        constat = "Le libellé fr de %s est « %s », identique caractère pour caractère au libellé en et formé de mots anglais (« %s »). Il s'agit d'un texte anglais dans le fichier fr, non d'un nom propre ou d'une citation latine." % (n_, t, ', '.join(sorted(set(re.findall(r"[A-Za-z']+", t.lower())) & EN_FUNC)))
    textes = [T('fr', n_, 'concerne'), T('en', n_, 'reference')]
    e = dict(notation=n_, langues=['fr'], categorie='erreur_de_langue', famille='F-FR-EN-ANGLAIS', textes_originaux=textes, constat=constat,
        critere_de_decision=("Segment anglais à la place d'un texte français (le reste du libellé est en français) : erreur_de_langue. Le sens est celui de en : aucune divergence sémantique." if n_ == '73EE162' else
                             "Texte anglais à la place d'un texte français (libellé fr identique à en et composé de mots grammaticaux anglais) : erreur_de_langue. Le sens est celui de en : aucune divergence sémantique."),
        verification=VERIF_CHERCHEUR("Script : libellés fr identiques aux libellés en (720 sur %d clés fr), filtrés par ≥2 mots grammaticaux anglais, hors fables latines 85(...) ; complété par la recherche de fragments anglais dans les libellés fr." % len(F), "Confirmé par lecture."),
        effet_traitements="Le libellé fr de cette notation est écrit en anglais : un lecteur fr ne reconnaît aucun mot français ; le moteur lit en pratique un second libellé en. Chaque langue reste jugée sur son libellé (E-10).",
        autres_langues=autres_langues(n_), correction_proposable='oui')
    if cited:
        e['provenance'] = [P_ERR('E-10', "signalé par l'arbitre A9"), P_CH('vérification et détection systématique, 15/12')]
        e['verification_anterieure'] = SIGNALE('arbitre A9', "E-10 : non encore vérifié par l'orchestrateur")
    else:
        e['provenance'] = [P_CH("relevé de la même famille que E-10 (98B(VESPASIAN)9) par détection fr = en")]
    rid = add(**e); RID[n_] = rid

# traductions proposées pour les erreurs de langue : seulement quand le motif fr existe dans la ressource
def trad_propose(n_):
    t = F[n_][0][2]
    m = re.match(r'^portrait of (.+)$', t)
    if m:
        # forme fr de ' - portrait' ? Aucun modèle fr « portrait de X » : on cherche dans fr la forme.
        return None
    return None
for n_ in LANG_ERR:
    t = F[n_][0][2]
    rid = RID[n_]
    if n_ == '98B(CHARONDAS)69' or n_ == '98B(GRACCHUS, C.S.)69':
        # modèle fr attesté : « (histoire de) X - apothéose, déification »
        parent = n_[:-2]
        if parent in F:
            val = F[parent][0][2] + ' - apothéose, déification'
            corr(rid, n_, 'fr', {'texte': t, 'fichier': F[n_][0][0], 'ligne': F[n_][0][1]}, val, 'restauration_interne',
                 [{'type': 'derivation_interne', 'ref': "libellé fr de %s (%s:%d) + suffixe « - apothéose, déification » attesté (ex. 95B(DANAIDS)69, 91B13169)" % (parent, F[parent][0][0], F[parent][0][1])}],
                 "Forme « parent fr - apothéose, déification » attestée dans la ressource pour la même position (…69).", 'eleve')
    elif n_ == '73EE162':
        corr(rid, n_, 'fr', {'texte': t, 'fichier': F[n_][0][0], 'ligne': F[n_][0][1]}, None, 'traduction_a_valider',
             [{'type': 'absence', 'ref': 'aucun libellé fr correct de 73E162 dans la ressource'}], "Aucune valeur proposée (traduction nouvelle nécessaire).", 'faible')
        CORR.pop()
for e in ENTRIES:
    if e['categorie'] == 'erreur_de_langue' and e['id'] not in {c['id_registre'] for c in CORR}:
        e['note_correction'] = "Aucune correction dérivable des textes (traduction nouvelle nécessaire, à confier à un relecteur) : non proposée dans ce fichier."
        e['correction_proposable'] = 'non'

# ============================================================ GROUPE B : omission « - OO - » (12OO13 et enfants)
N12 = sorted([n_ for n_ in F if n_.startswith('12OO13') and ('12O13' + n_[6:]) in F and F[n_][0][2] == F['12O13' + n_[6:]][0][2] and E[n_][0][2] != E['12O13' + n_[6:]][0][2]], key=lambda x: INFO.get(x, 10**9))
assert len(N12) == 17, len(N12)
for n_ in N12:
    s = '12O13' + n_[6:]
    add(notation=n_, notations_liees=[s], langues=['fr'], categorie='erreur_de_traduction', famille='F-LETTRE-DOUBLEE-FR-IDENTIQUE',
        textes_originaux=[T('fr', n_, 'concerne'), T('en', n_, 'reference'), T('fr', s, 'contexte'), T('en', s, 'contexte')],
        constat=("Le libellé fr de %s est identique caractère pour caractère à celui de %s (« %s »). Les libellés en diffèrent : « %s » contre « %s ». Le libellé fr omet le segment propre à la lettre doublée OO (« - OO - … » : déesses, demi-déesses, héroïnes) "
                 "et dit « dieux, demi-dieux, héros » là où en dit « goddesses… » pour la racine." % (n_, s, F[n_][0][2], E[n_][0][2], E[s][0][2])),
        critere_de_decision="Même énoncé de base, segment de lettre doublée omis et sens plus large en fr ; le fr est la copie du fr de la notation sans OO : erreur_de_traduction (omission). Sur 3 341 paires lettre simple / lettre doublée présentes dans en et fr, ces 17 sont les seules dont le fr est identique pour des libellés en différents.",
        verification=VERIF_CHERCHEUR("Script : 3 341 paires (notation à lettre doublée, notation simple correspondante) ; comparaison des libellés fr et en.", "17 paires confirmées, toutes dans 12OO13."),
        effet_traitements="Le libellé fr de 12OO13… ne distingue pas les représentations féminines : même libellé que 12O13…. Le moteur ne peut pas séparer les deux notations par le fr ; l'anglais les sépare. Les deux langues ne sont pas rapprochées.",
        provenance=[P_CH("découvert lors de l'étude des divergences (détecteur : libellés fr identiques pour des libellés en différents)")], autres_langues=autres_langues(n_), correction_proposable='non',
        note_correction="Une correction supposerait une traduction nouvelle (« déesses, demi-déesses, héroïnes ») : non proposée ici ; à valider par un relecteur si besoin.")

# ============================================================ GROUPE B : structure des clés
# fr : clé tapée avec une lettre en moins (25G3(ORANGE-TREE) l. 1699 ; 48A7211 l. 5118) ; doublons exacts 49G359 ; orphelines 41A77111, 73C941 ; en : doublon Othello
def occ_txt(lang, n_, occ): return T(lang, n_, 'concerne', occ)
n = '25G3(ORANGE-TREE)'
rid = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille='F-CLE-FR-DOUBLE',
    textes_originaux=[occ_txt('fr', n, 0), occ_txt('fr', n, 1), T('en', '25GG3(ORANGE-TREE)', 'reference'), T('fr', '25GG3(PALM-TREE)', 'contexte')],
    constat=("La clé « %s » apparaît deux fois dans txt_fr_2_3.txt, avec deux libellés différents (l. 1495 « arbres : oranger » ; l. 1699 « arbres : oranger - GG - plantes fantastiques, végétation fictive »). "
             "La seconde ligne est dans le bloc des clés 25GG3(…) (voisins 25GG3(OLIVE-TREE), 25GG3(PALM-TREE)) et son libellé porte « - GG - » : la clé attendue est 25GG3(ORANGE-TREE) (l. 1700 de txt_en_2_3.txt). "
             "Le libellé fr de 25GG3(ORANGE-TREE) est donc absent de la ressource fr, et la clé 25G3(ORANGE-TREE) est dupliquée." % n),
    critere_de_decision="Clé dupliquée avec libellés contradictoires, l'une d'elles manifestement mal saisie (bloc, « - GG - ») : erreur_confirmee (erreur de clé).",
    verification=VERIF_CHERCHEUR("Lecture des clés de txt_fr_2_3.txt ; recherche de doublons (4 clés dupliquées dans fr) ; comparaison avec les clés en.", "Confirmé."),
    effet_traitements="Un chargeur qui garde la dernière occurrence attribue le libellé « … - GG - … » à 25G3(ORANGE-TREE) ; un chargeur qui garde la première laisse 25GG3(ORANGE-TREE) sans libellé fr. Le comportement exact de nos chargeurs n'a pas été vérifié ici.",
    provenance=[P_CH('contrôle structurel des clés fr / en, 15/12')], autres_langues={}, correction_proposable='oui')
corr(rid, n, 'fr', {'texte': F[n][1][2], 'fichier': F[n][1][0], 'ligne': F[n][1][1]}, None, 'correction_de_cle',
     [{'type': 'derivation_interne', 'ref': "clé 25GG3(ORANGE-TREE) de txt_en_2_3.txt l. 1700, absente de txt_fr_2_3.txt"}],
     "Correction de la clé de la ligne 1699 : « 25G3(ORANGE-TREE) » → « 25GG3(ORANGE-TREE) » ; le libellé est inchangé.", 'eleve')
CORR[-1]['valeur_proposee'] = {'cle': '25GG3(ORANGE-TREE)', 'ligne': F[n][1][1]}

n = '48A7211'
rid = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille='F-CLE-FR-DOUBLE',
    textes_originaux=[occ_txt('fr', n, 0), occ_txt('fr', n, 1), T('en', '48AA7211', 'reference'), T('fr', '48AA722', 'contexte')],
    constat=("La clé « %s » apparaît deux fois dans txt_fr_4.txt (l. 5008 « amphithéâtre » ; l. 5118 « amphithéâtre - AA - spectacle en plein air »). "
             "La ligne 5118 est dans le bloc 48AA… (voisins 48AA721, 48AA722) : la clé attendue est 48AA7211 (txt_en_4.txt l. 5118 « amphitheatre - AA - open-air performances »). Le libellé fr de 48AA7211 est absent." % n),
    critere_de_decision="Même structure que 25G3(ORANGE-TREE) : clé dupliquée, une occurrence mal saisie : erreur_confirmee.",
    verification=VERIF_CHERCHEUR("Lecture des clés de txt_fr_4.txt ; comparaison avec txt_en_4.txt.", "Confirmé."),
    effet_traitements="Identique à RES de 25G3(ORANGE-TREE) (chargeur, première ou dernière occurrence).",
    provenance=[P_CH('contrôle structurel des clés fr / en, 15/12')], autres_langues={}, correction_proposable='oui')
corr(rid, n, 'fr', {'texte': F[n][1][2], 'fichier': F[n][1][0], 'ligne': F[n][1][1]}, None, 'correction_de_cle',
     [{'type': 'derivation_interne', 'ref': "clé 48AA7211 de txt_en_4.txt l. 5118, absente de txt_fr_4.txt"}],
     "Correction de la clé de la ligne 5118 : « 48A7211 » → « 48AA7211 » ; le libellé est inchangé.", 'eleve')
CORR[-1]['valeur_proposee'] = {'cle': '48AA7211', 'ligne': F[n][1][1]}

for n in ('49G359', '49G359(...)'):
    rid = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille='F-CLE-FR-DOUBLE',
        textes_originaux=[occ_txt('fr', n, 0), occ_txt('fr', n, 1), T('en', n, 'reference')],
        constat=("La ligne « %s|%s » est écrite deux fois dans txt_fr_4.txt (l. %d et l. %d), avec le même texte ; en n'a qu'une occurrence (l. %d)." % (n, F[n][0][2], F[n][0][1], F[n][1][1], E[n][0][1])),
        critere_de_decision="Doublon exact d'une ligne (clé et texte identiques) : erreur_confirmee, sans effet sémantique.",
        verification=VERIF_CHERCHEUR("Recherche de clés dupliquées dans txt_fr_4.txt.", "Confirmé."),
        effet_traitements="Aucun effet sur le sens (textes identiques) ; une comptabilité des libellés compte 2 lignes pour 1 notation.",
        provenance=[P_CH('contrôle structurel des clés fr, 15/12')], autres_langues={}, correction_proposable='oui')
    corr(rid, n, 'fr', {'texte': F[n][1][2], 'fichier': F[n][1][0], 'ligne': F[n][1][1]}, None, 'suppression_doublon',
         [{'type': 'derivation_interne', 'ref': 'ligne identique %s:%d' % (F[n][0][0], F[n][0][1])}], "Suppression de la seconde ligne (identique).", 'eleve')
    CORR[-1]['valeur_proposee'] = {'supprimer_ligne': F[n][1][1]}

for n, why in (('41A77111', "La clé n'existe ni dans notations.txt ni dans txt_en_4.txt ; son libellé fr est vide (ligne 264, après « 41A7711|récipient en métal précieux, aiguière »)."),
               ('73C941', "La clé n'existe ni dans notations.txt ni dans txt_en_5_6_7_8.txt ; son libellé fr est celui de 73D144 (« Philippe et André en route vers le Christ… (Jean 12:20-22) »), qui existe en fr (l. 5877) et en en (l. 5877).")):
    ts = [T('fr', n, 'concerne')]
    if n == '73C941': ts.append(T('fr', '73D144', 'contexte')); ts.append(T('en', '73D144', 'contexte'))
    else: ts.append(T('fr', '41A7711', 'contexte')); ts.append(T('en', '41A7711', 'contexte'))
    add(notation=n, langues=['fr'], categorie='anomalie_suspectee', famille='F-CLE-FR-ORPHELINE', textes_originaux=ts, constat="Clé présente en fr seulement. " + why,
        critere_de_decision="Clé sans équivalent dans notations.txt ni dans en ; le caractère fautif est probable, l'intention (notation ajoutée en fr ?) n'est pas établie : anomalie_suspectee.",
        verification=VERIF_CHERCHEUR("Différence d'ensembles de clés fr / en / notations.txt.", "Orpheline confirmée (2 clés fr absentes de en et de notations.txt)."),
        effet_traitements="Un chargeur fr indexe une notation qui n'existe pas dans la hiérarchie.",
        provenance=[P_CH('contrôle structurel des clés fr / en, 15/12')], autres_langues={}, correction_proposable='non',
        note_correction="Aucune correction proposée : cause non établie.")

n = '83(SHAKESPEARE, Othello, Act 4, scene 1)'
add(notation=n, langues=['en'], categorie='erreur_confirmee', famille='F-CLE-EN-DOUBLE',
    textes_originaux=[occ_txt('en', n, 0), occ_txt('en', n, 1), T('en', '83(SHAKESPEARE, Othello, Act 4, scene 3)', 'contexte'), T('en', '83(SHAKESPEARE, Othello, Act 5, scene 2)', 'contexte')],
    constat=("La clé « %s » apparaît deux fois dans txt_en_shakespeare.txt, avec deux résumés différents (l. 483 Iago/Othello/Cassio ; l. 486 Cassio et Roderigo se battent). La séquence est Act 4 scene 1, 2, 3, [doublon], Act 5 scene 2 : la clé attendue de la ligne 486 est Act 5, scene 1 (déduction par l'ordre, non vérifiée dans la pièce)." % n),
    critere_de_decision="Clé dupliquée avec libellés contradictoires dans une séquence ordonnée : erreur_confirmee (erreur de clé) ; la clé juste est déduite de l'ordre.",
    verification=VERIF_CHERCHEUR("Recherche de clés dupliquées dans txt_en_shakespeare.txt (1 seule dans en).", "Confirmé ; clé attendue non confirmée par une édition de la pièce."),
    effet_traitements="Hors périmètre des traitements courants sur les notations 0-9 ; un chargeur garde une seule des deux scènes.",
    provenance=[P_CH('contrôle structurel des clés en, 15/12')], autres_langues={}, correction_proposable='oui')
corr(ENTRIES[-1]['id'], n, 'en', {'texte': E[n][1][2], 'fichier': E[n][1][0], 'ligne': E[n][1][1]}, None, 'correction_de_cle',
     [{'type': 'derivation_interne', 'ref': 'ordre des scènes (Act 4 sc. 3 puis Act 5 sc. 2 : Act 5 sc. 1 absente)'}], "Clé de la ligne 486 : « Act 4, scene 1 » → « Act 5, scene 1 » (déduction par l'ordre ; à confirmer dans le texte de la pièce).", 'moyen')
CORR[-1]['valeur_proposee'] = {'cle': '83(SHAKESPEARE, Othello, Act 5, scene 1)', 'ligne': E[n][1][1]}

# ============================================================ GROUPE B : 98B(CHARONDAS)2 (libellé d'une autre notation) et suspectes
n = '98B(CHARONDAS)2'
rid = add(notation=n, langues=['fr'], categorie='erreur_confirmee', famille=None,
    textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'reference'), T('fr', '98B(THEMISTOCLES)51', 'contexte')],
    constat=("Le libellé fr de 98B(CHARONDAS)2 commence par « Thémistocle devant le trône d'Artaxerxès à la cour du roi perse », qui est le libellé fr de 98B(THEMISTOCLES)51 (l. 8370), suivi d'un suffixe « (+ dans un cadre, un décor allégorique ou symbolique ; avec accessoires allégoriques ou symboliques) ». "
             "Le libellé en est « (story of) Charondas the lawgiver - love-affairs of person from classical history »."),
    critere_de_decision="Libellé fr dont le début est celui d'une autre notation (nom propre différent) : erreur_confirmee.",
    verification=VERIF_CHERCHEUR("Recherche de la chaîne dans txt_fr_9.txt (2 occurrences : celle-ci et 98B(THEMISTOCLES)51).", "Confirmé."),
    effet_traitements=EFFET_FR_FAUX_EXT, provenance=[P_CH("trouvé lors de l'essai de détection, 15/12")], autres_langues=autres_langues(n), correction_proposable='non',
    note_correction="Le libellé fr juste (« (histoire de) Charondas, le législateur - les amours… ») est une traduction nouvelle : non proposée.")

SUSPECTES = ['92D2227', '92D2229', '94R3', '94R7', '95A(JASON)12', '95A(MELAMPUS)5', '95A(SISYPHUS)3', '95A(ATHAMAS)78', '95A(MINOTAUR)78', '95B(BYBLIS)79', '96C(AMULIUS)78', '98C(VETURIA)1', '98B(CHARONDAS)4']
for n in SUSPECTES:
    te = one(E[n][0][2], 'en'); tf = one(F[n][0][2], 'fr')
    add(notation=n, langues=['fr'], categorie='anomalie_suspectee', famille='F-TYPE-DISJOINT',
        textes_originaux=[T('fr', n, 'concerne'), T('en', n, 'reference')],
        constat="Le libellé en énonce le type « %s » ; le libellé fr énonce le type « %s » (types reconnus par motifs lexicaux ; voir ETUDE_DIVERGENCES.md). Les deux types sont disjoints ou l'un d'eux n'est pas reconnu. La nature du défaut (décalage, copie, divergence réelle) n'a pas été examinée à la main."
                % (TYPE_NOM.get(te, 'aucun type reconnu'), TYPE_NOM.get(tf, 'aucun type reconnu')),
        critere_de_decision="Écart de type signalé par détection automatique, sans preuve du mécanisme : anomalie_suspectee.",
        verification={'statut': 'non_verifiee', 'par': 'détection automatique (script), sans relecture', 'date': DATE, 'methode': "Détecteur de type disjoint (types_histoire.py), notations 9…, hors blocs décalés.", 'resultat': "Non examiné à la main."},
        effet_traitements="À décider après examen. En attendant, ne pas tenir le libellé fr de cette notation pour fiable.",
        provenance=[P_CH('essai de détection systématique, 15/12')], autres_langues=autres_langues(n), correction_proposable='a_etudier')

# ---------------------------------------------------------------- sortie
os.makedirs(OUT, exist_ok=True)
with open(os.path.join(OUT, 'registre.jsonl'), 'w', encoding='utf-8') as fh:
    for e in ENTRIES: fh.write(json.dumps(e, ensure_ascii=False, sort_keys=True) + '\n')
with open(os.path.join(OUT, 'corrections_proposees.jsonl'), 'w', encoding='utf-8') as fh:
    for c in CORR: fh.write(json.dumps(c, ensure_ascii=False, sort_keys=True) + '\n')
cnt = collections.Counter(e['categorie'] for e in ENTRIES)
print(len(ENTRIES), dict(cnt), len(CORR))
