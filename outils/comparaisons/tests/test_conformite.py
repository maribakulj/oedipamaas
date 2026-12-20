"""Tests de conformité des lignes de base lexicales L0, L1a, L1b et de l'univers U-tout (banc comparatif, lot 1).

Sources des attendus (et seulement elles) :
- docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2 (introduction), 2.2 (L0), 2.3 (L1), 2.7 (univers) ;
- FORMAT_SORTIE.md du dossier de données du banc ;
- les précisions de l'orchestrateur (contrat de l'implémenteur) : lemmes de contenu = UPOS NOUN, PROPN, ADJ, VERB, en
  minuscules, hors mots vides ; L0 : lemme d'un mot-clé d'un mot, ou dernier NOUN/PROPN d'un mot-clé de plusieurs mots,
  ou premier NOUN/PROPN du libellé, dans la langue du texte, score = somme des IDF ln(N/df) ; L1 : BM25 k1 = 1,2,
  b = 0,75, IDF ln(1 + (N - df + 0,5)/(df + 0,5)), L1a = libellé + mots-clés, L1b = plus les libellés des ancêtres ;
  200 premières notations par texte, score > 0 ; repli sur le libellé anglais ; rang par score décroissant, égalités
  par notation ; déterminisme.

Méthode. Les attendus numériques viennent de tables écrites à la main dans ce fichier (documents de chaque notation du
mini-Iconclass, lemmes de chaque texte, notations, ancêtres) et de formules du protocole appliquées ici par une
référence indépendante (`ref_l0`, `ref_bm25`) ; aucune valeur n'est lue dans le code testé. Quelques valeurs sont en
plus dérivées à la main, terme à terme, dans les tests nommés « main ».

Injection des lemmes (documentée). L'étiqueteur UDPipe n'est pas nécessaire aux attendus numériques : le test
remplace la classe `UDPipe` de `lancer_lexicales` par `FauxUDPipe`, qui donne des (lemme, UPOS) d'après un lexique écrit
ici (même interface publique : `empreinte`, `version`, `lemmatiser(fragments, langue)`, `stats`). Tout le reste du
programme (lecture d'Iconclass, cache, vues, indexes, écriture) est exécuté tel quel par `lancer_lexicales.executer`.
Les tests « UDPipe réel » (marqués) vérifient des propriétés, pas des valeurs.

Graine : les tests de propriétés générales utilisent la graine fixe 20241220 ; la variable d'environnement
`CONFORMITE_GRAINE` donne une graine variable reproductible (rapportée dans le message d'échec).
"""
import hashlib
import json
import math
import os
import random
import re
import subprocess
from collections import Counter, defaultdict

import pytest

import lancer_lexicales

# ----------------------------------------------------------------------------------------------------------------
# Constantes et chemins
# ----------------------------------------------------------------------------------------------------------------
TOL = 1e-9
GRAINE = int(os.environ.get("CONFORMITE_GRAINE", "20241220"))
SYSTEMES = ("L0", "L1a", "L1b")
TYPES = ("positif", "negatif", "indetermine")
CHAMPS = ["systeme", "version", "langue", "fiche", "type_de_texte", "notation", "score", "rang", "details"]

DONNEES = "/home/user/donnees"
LOT1 = os.path.join(DONNEES, "banc_comparatif", "lot1")
IC_REEL = os.path.join(DONNEES, "iconclass-data")
TEXTES_C5 = os.path.join(DONNEES, "banc_comparatif", "textes", "textes_c5.json")
UDPIPE = os.environ.get("UDPIPE_BINAIRE", os.path.join(DONNEES, "udpipe-src", "src", "udpipe"))
MODELES = os.environ.get("UDPIPE_MODELES", os.path.join(DONNEES, "udpipe-modeles"))
SANS_UDPIPE = not (os.path.exists(UDPIPE) and os.path.isdir(MODELES))
SANS_LOT1 = not (os.path.isdir(LOT1) and os.path.exists(TEXTES_C5) and os.path.exists(os.path.join(IC_REEL, "notations.txt")))


# ----------------------------------------------------------------------------------------------------------------
# Faux UDPipe : lemmes injectés d'après un lexique écrit à la main
# ----------------------------------------------------------------------------------------------------------------
# surface en minuscule -> (lemme, UPOS). Les lemmes de PROPN sont donnés avec une majuscule, pour que le test détecte
# l'absence de passage en minuscules. Un mot absent du lexique reçoit l'UPOS X (jamais un lemme de contenu).
LEXIQUE = {
    "fr": {
        "dieu": ("Dieu", "PROPN"), "le": ("le", "DET"), "la": ("le", "DET"), "un": ("un", "DET"), "une": ("un", "DET"),
        "de": ("de", "ADP"), "d": ("de", "ADP"), "l": ("le", "DET"), "il": ("il", "PRON"), "là": ("là", "ADV"),
        "très": ("très", "ADV"), "créateur": ("créateur", "NOUN"), "père": ("père", "NOUN"),
        "éternel": ("éternel", "ADJ"), "main": ("main", "NOUN"), "tient": ("tenir", "VERB"),
        "enfant": ("enfant", "NOUN"), "arbre": ("arbre", "NOUN"), "sacré": ("sacré", "ADJ"),
        "sacrée": ("sacré", "ADJ"), "sacre": ("sacré", "INTJ"), "feuille": ("feuille", "NOUN"),
        "chêne": ("chêne", "NOUN"), "religion": ("religion", "NOUN"), "nature": ("nature", "NOUN"),
        "vaste": ("vaste", "ADJ"), "grand": ("grand", "ADJ"), "chien": ("chien", "NOUN"),
        "cheval": ("cheval", "NOUN"), "pegasus": ("Pegasus", "PROPN"), "vole": ("voler", "VERB"),
        "noir": ("noir", "ADJ"), "blanc": ("blanc", "ADJ"), "être": ("être", "VERB"), "avoir": ("avoir", "VERB"),
        "faire": ("faire", "VERB"), "god": ("God", "PROPN"), "pierre": ("pierre", "NOUN"),
    },
    "en": {
        "god": ("God", "PROPN"), "holds": ("hold", "VERB"), "a": ("a", "DET"), "the": ("the", "DET"),
        "of": ("of", "ADP"), "hand": ("hand", "NOUN"), "be": ("be", "VERB"), "have": ("have", "VERB"),
        "do": ("do", "VERB"), "big": ("big", "ADJ"), "dog": ("dog", "NOUN"), "horse": ("horse", "NOUN"),
        "pegasus": ("Pegasus", "PROPN"), "sacred": ("sacred", "ADJ"), "tree": ("tree", "NOUN"),
        "oak": ("oak", "NOUN"), "leaf": ("leaf", "NOUN"), "nature": ("nature", "NOUN"),
        "religion": ("religion", "NOUN"), "creator": ("creator", "NOUN"), "black": ("black", "ADJ"),
        "white": ("white", "ADJ"), "dieu": ("Dieu", "PROPN"),
    },
}
_JETON = re.compile(r"\w+|[^\w\s]", re.UNICODE)


class FauxUDPipe:
    """Même interface publique que lemmes.UDPipe, sans binaire : le lexique ci-dessus fait foi."""
    appels = []

    def __init__(self, binaire, dossier_modeles):
        self.binaire, self.dossier_modeles = binaire, dossier_modeles
        self.stats = {"appels": 0, "cpu_enfant": 0.0, "mur": 0.0, "ecarts_forme": 0}

    def version(self):
        return "faux-udpipe 0"

    def empreinte(self, langue):
        return {"modele": "faux-" + langue, "modele_sha256": "0" * 64, "binaire_sha256": "1" * 64,
                "version": self.version(), "options": []}

    def lemmatiser(self, fragments, langue, taille_lot=40000):
        FauxUDPipe.appels.append((langue, list(fragments)))
        self.stats["appels"] += 1
        lex = LEXIQUE.get(langue, {})
        res = []
        for f in fragments:
            jets = []
            for m in _JETON.finditer(f):
                s = m.group(0)
                if not (s[0].isalnum() or s[0] == "_"):
                    jets.append((s, "PUNCT"))
                else:
                    jets.append(lex.get(s.lower(), (s.lower(), "X")))
            res.append(jets)
        return res


# ----------------------------------------------------------------------------------------------------------------
# Mini-Iconclass écrit à la main
# ----------------------------------------------------------------------------------------------------------------
# Hiérarchie (champ C de notations.txt) :
#   1 -> 11, 12 ;  11 -> 111 ;  12 -> 111, 121   (111 a deux parents : 11 et 12) ;  2 -> 21, 2+1, 21(abc)
#   3, 9, 10 sans enfant. 2+1 (clé) et 21(abc) (texte libre) sont hors U-tout.
NOTATIONS_TXT = """N 1
C 11
; 12
$
N 11
C 111
$
N 12
C 111
; 121
$
N 111
$
N 121
$
N 2
C 21
; 2+1
; 21(abc)
$
N 21
$
N 2+1
$
N 21(abc)
$
N 3
$
N 9
$
N 10
$
"""
UNIVERS = ["1", "10", "11", "111", "12", "121", "2", "21", "3", "9"]      # ordre lexicographique
HORS_UNIVERS = ["2+1", "21(abc)"]
N = len(UNIVERS)

TXT_FR_0 = """1|Religion
11|Dieu le Créateur
12|Arbre sacré
111|la main de Dieu
"""
TXT_FR_1 = """121|Feuille de chêne
2|Nature
21|grand chien
9|Cheval
10|Cheval
2+1|chien noir
21(abc)|chien blanc
"""
KW_FR_0 = """11|créateur
11|père éternel
111|main
111|main de Dieu
12|arbre
2|vaste
21|très grand
21|chien
2+1|chien
21(abc)|chien
"""
# 3 : aucun libellé français (repli anglais « Pegasus »)
TXT_EN_0 = """1|Religion
11|God the Creator
12|a sacred tree
111|the hand of God
121|oak leaf
2|Nature
21|big dog
3|Pegasus
9|Horse
10|Horse
2+1|black dog
21(abc)|white dog
"""
KW_EN_0 = """11|creator
111|hand
12|tree
21|dog
2+1|dog
21(abc)|dog
"""

# Documents de L1a (lemmes de contenu du libellé et des mots-clés, avec répétitions), comptés à la main.
DOCS_A = {
    "fr": {
        "1": {"religion": 1},
        "10": {"cheval": 1},
        "11": {"dieu": 1, "créateur": 2, "père": 1, "éternel": 1},
        "111": {"main": 3, "dieu": 2},
        "12": {"arbre": 2, "sacré": 1},
        "121": {"feuille": 1, "chêne": 1},
        "2": {"nature": 1, "vaste": 1},
        "21": {"grand": 2, "chien": 2},
        "3": {"pegasus": 1},                    # libellé anglais de repli
        "9": {"cheval": 1},
    },
    "en": {
        "1": {"religion": 1},
        "10": {"horse": 1},
        "11": {"god": 1, "creator": 2},
        "111": {"hand": 2, "god": 1},
        "12": {"sacred": 1, "tree": 2},
        "121": {"oak": 1, "leaf": 1},
        "2": {"nature": 1},
        "21": {"big": 1, "dog": 2},
        "3": {"pegasus": 1},
        "9": {"horse": 1},
    },
}
# Documents de L1b : L1a plus les libellés (et seulement les libellés) des ancêtres, chaque ancêtre une fois
# (fermeture transitive : 111 a pour ancêtres 11, 12 et 1).
DOCS_B = {
    "fr": dict(DOCS_A["fr"], **{
        "11": {"dieu": 1, "créateur": 2, "père": 1, "éternel": 1, "religion": 1},
        "12": {"arbre": 2, "sacré": 1, "religion": 1},
        "111": {"main": 3, "dieu": 3, "créateur": 1, "arbre": 1, "sacré": 1, "religion": 1},
        "121": {"feuille": 1, "chêne": 1, "arbre": 1, "sacré": 1, "religion": 1},
        "21": {"grand": 2, "chien": 2, "nature": 1},
    }),
    "en": dict(DOCS_A["en"], **{
        "11": {"god": 1, "creator": 2, "religion": 1},
        "12": {"sacred": 1, "tree": 2, "religion": 1},
        "111": {"hand": 2, "god": 2, "creator": 1, "sacred": 1, "tree": 1, "religion": 1},
        "121": {"oak": 1, "leaf": 1, "sacred": 1, "tree": 1, "religion": 1},
        "21": {"big": 1, "dog": 2, "nature": 1},
    }),
}
# Appuis de L0 (lemmes d'un mot-clé d'un mot, dernier NOUN/PROPN d'un mot-clé de plusieurs mots, premier NOUN/PROPN
# du libellé), dans la langue du texte, sans repli anglais.
APPUIS = {
    "fr": {"1": {"religion"}, "10": {"cheval"}, "9": {"cheval"}, "11": {"dieu", "créateur", "père"},
           "111": {"main", "dieu"}, "12": {"arbre"}, "121": {"feuille"}, "2": {"nature", "vaste"},
           "21": {"chien"}, "3": set()},
    "en": {"1": {"religion"}, "10": {"horse"}, "9": {"horse"}, "11": {"god", "creator"}, "111": {"hand"},
           "12": {"tree"}, "121": {"oak"}, "2": {"nature"}, "21": {"dog"}, "3": {"pegasus"}},
}

# Textes : (langue, fiche, type) -> (texte, lemmes de contenu attendus, écrits à la main). None = texte perdu.
TEXTES = {
    ("fr", 1, "positif"): ("Dieu tient la main d'un enfant.", {"dieu", "tenir", "main", "enfant"}),
    ("fr", 1, "negatif"): ("Un cheval.", {"cheval"}),
    ("fr", 1, "indetermine"): ("Pegasus vole.", {"pegasus", "voler"}),
    ("fr", 2, "positif"): ("Un enfant tient.", {"enfant", "tenir"}),
    ("fr", 2, "negatif"): ("Être avoir faire.", set()),
    ("fr", 2, "indetermine"): None,
    ("fr", 3, "positif"): ("Avoir un chien.", {"chien"}),
    ("fr", 3, "negatif"): ("Chien chien chien.", {"chien"}),
    ("fr", 3, "indetermine"): None,
    ("fr", 10, "positif"): ("Sacre.", set()),
    ("fr", 10, "negatif"): ("Sacrée.", {"sacré"}),
    ("fr", 10, "indetermine"): ("Religion.", {"religion"}),
    ("fr", 11, "positif"): ("Dieu.", {"dieu"}),
    ("fr", 11, "negatif"): ("Éternel.", {"éternel"}),
    ("fr", 11, "indetermine"): ("Grand.", {"grand"}),
    ("fr", 12, "positif"): ("Chêne.", {"chêne"}),
    ("fr", 12, "negatif"): ("Feuille.", {"feuille"}),
    ("fr", 12, "indetermine"): ("Vaste.", {"vaste"}),
    ("fr", 13, "positif"): ("Arbre.", {"arbre"}),
    ("fr", 13, "negatif"): ("Créateur.", {"créateur"}),
    ("fr", 13, "indetermine"): ("Noir blanc.", {"noir", "blanc"}),
    ("fr", 14, "positif"): ("Père.", {"père"}),
    ("fr", 14, "negatif"): ("God.", {"god"}),
    ("fr", 14, "indetermine"): None,
    ("fr", 15, "positif"): ("Le grand chien de Dieu.", {"grand", "chien", "dieu"}),
    ("fr", 15, "negatif"): None,
    ("fr", 15, "indetermine"): None,
    ("en", 1, "positif"): ("God holds a hand.", {"god", "hold", "hand"}),
    ("en", 1, "negatif"): ("Dieu.", {"dieu"}),
    ("en", 1, "indetermine"): None,
    ("en", 2, "positif"): ("Be have do.", set()),
    ("en", 2, "negatif"): ("A big dog.", {"big", "dog"}),
    ("en", 2, "indetermine"): None,
    ("en", 3, "positif"): ("Horse.", {"horse"}),
    ("en", 3, "negatif"): ("Pegasus.", {"pegasus"}),
    ("en", 3, "indetermine"): None,
    ("en", 4, "positif"): ("Sacred tree.", {"sacred", "tree"}),
    ("en", 4, "negatif"): None,
    ("en", 4, "indetermine"): None,
}
PRESENTS = sorted(k for k, v in TEXTES.items() if v is not None)
PERDUS = sorted(k for k, v in TEXTES.items() if v is None)


# ----------------------------------------------------------------------------------------------------------------
# Références indépendantes (formules du protocole)
# ----------------------------------------------------------------------------------------------------------------
def ref_l0(langue, lemmes, docs_a=None, appuis=None):
    """§ 2.2 : notations dont un appui égale un lemme du texte ; score = somme, sur les lemmes distincts appariés,
    de ln(N/df), df = nombre de notations de l'univers dont le libellé ou les mots-clés contiennent le lemme."""
    docs_a = docs_a if docs_a is not None else DOCS_A[langue]
    appuis = appuis if appuis is not None else APPUIS[langue]
    n = len(docs_a)
    res = []
    for notation, ap in appuis.items():
        m = sorted(l for l in set(lemmes) if l in ap)
        if m:
            s = sum(math.log(n / sum(1 for d in docs_a.values() if l in d)) for l in m)
            res.append((notation, s, m))
    res.sort(key=lambda x: (-x[1], x[0]))
    return res


def ref_bm25(docs, lemmes, k1=1.2, b=0.75, top=200):
    """§ 2.3 : BM25, IDF = ln(1 + (N - df + 0,5)/(df + 0,5)), requête = lemmes distincts du texte ; seules les `top`
    premières notations de score > 0 ; tri par score décroissant puis notation."""
    n = len(docs)
    longueurs = {k: sum(d.values()) for k, d in docs.items()}
    avgdl = sum(longueurs.values()) / n
    res = []
    for notation, d in docs.items():
        s, m = 0.0, []
        for t in sorted(set(lemmes)):
            tf = d.get(t, 0)
            if tf == 0:
                continue
            df = sum(1 for dd in docs.values() if t in dd)
            idf = math.log(1 + (n - df + 0.5) / (df + 0.5))
            s += idf * tf * (k1 + 1) / (tf + k1 * (1 - b + b * longueurs[notation] / avgdl))
            m.append(t)
        if s > 0:
            res.append((notation, s, m))
    res.sort(key=lambda x: (-x[1], x[0]))
    return res[:top]


def attendu(systeme, langue, lemmes):
    if systeme == "L0":
        return ref_l0(langue, lemmes)
    return ref_bm25((DOCS_A if systeme == "L1a" else DOCS_B)[langue], lemmes)


# ----------------------------------------------------------------------------------------------------------------
# Utilitaires d'exécution
# ----------------------------------------------------------------------------------------------------------------
def ecrire_iconclass(dossier, notations, txt, kw):
    """txt, kw : {langue: [contenu de fichier, ...]}."""
    os.makedirs(dossier, exist_ok=True)
    with open(os.path.join(dossier, "notations.txt"), "w", encoding="utf-8") as f:
        f.write(notations)
    for typ, tables in (("txt", txt), ("kw", kw)):
        for langue in ("fr", "en"):
            d = os.path.join(dossier, typ, langue)
            os.makedirs(d, exist_ok=True)
            for i, contenu in enumerate(tables.get(langue, [])):
                with open(os.path.join(d, "%s_%s_%d.txt" % (typ, langue, i)), "w", encoding="utf-8") as f:
                    f.write(contenu)


def ecrire_textes(chemin, textes):
    """textes : {(langue, fiche, type): texte ou None} -> liste de fiches au format de textes_c5.json."""
    fiches = {}
    for (langue, k, typ), v in textes.items():
        d = fiches.setdefault((langue, k), {"k": k, "notation": "1", "langue": langue,
                                            "positif": None, "negatif": None, "indetermine": None})
        d[typ] = None if v is None else (v[0] if isinstance(v, tuple) else v)
    with open(chemin, "w", encoding="utf-8") as f:
        json.dump([fiches[c] for c in sorted(fiches)], f, ensure_ascii=False)


def lancer(iconclass, textes, sortie, cache, reel=False, fige=True):
    argv = ["--iconclass", str(iconclass), "--textes", str(textes), "--sortie", str(sortie), "--cache", str(cache),
            "--udpipe", UDPIPE if reel else "/inexistant/udpipe", "--modeles", MODELES if reel else "/inexistant"]
    if fige:
        argv.append("--temps-fige")
    a = lancer_lexicales.lire_args(argv)
    if reel:
        return lancer_lexicales.executer(a)
    with pytest.MonkeyPatch.context() as mp:
        mp.setattr(lancer_lexicales, "UDPipe", FauxUDPipe)
        return lancer_lexicales.executer(a)


def lire_jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f.read().splitlines()]


def par_texte(lignes):
    res = defaultdict(list)
    for o in lignes:
        res[(o["langue"], o["fiche"], o["type_de_texte"])].append(o)
    return res


def cle_mots(details):
    """Clé des mots appariés dans `details` (FORMAT_SORTIE.md : « mots appariés pour L0 et L1 »)."""
    cles = [k for k in details if k.startswith("mots")]
    assert cles, "details sans liste de mots appariés : %r" % (details,)
    return cles[0]


@pytest.fixture(scope="module")
def mini(tmp_path_factory):
    """Une exécution complète sur le mini-Iconclass, lemmes injectés."""
    base = tmp_path_factory.mktemp("mini")
    ic = base / "ic"
    ecrire_iconclass(str(ic), NOTATIONS_TXT, {"fr": [TXT_FR_0, TXT_FR_1], "en": [TXT_EN_0]},
                     {"fr": [KW_FR_0], "en": [KW_EN_0]})
    textes = base / "textes.json"
    ecrire_textes(str(textes), TEXTES)
    FauxUDPipe.appels = []
    manifeste = lancer(ic, textes, base / "sortie", base / "cache")
    sortie = base / "sortie"
    return {"base": base, "ic": ic, "textes": textes, "sortie": sortie, "manifeste": manifeste,
            "rows": {s: lire_jsonl(sortie / (s + ".jsonl")) for s in SYSTEMES},
            "tx": {s: lire_jsonl(sortie / (s + ".textes.jsonl")) for s in SYSTEMES}}


# ----------------------------------------------------------------------------------------------------------------
# 1. Valeurs numériques, rangs et départage sur le mini-Iconclass
# ----------------------------------------------------------------------------------------------------------------
@pytest.mark.parametrize("systeme", SYSTEMES)
@pytest.mark.parametrize("cle", PRESENTS, ids=lambda c: "%s-%s-%s" % c)
def test_scores_rangs_et_notations_contre_reference(mini, systeme, cle):
    """§ 2.2, 2.3 : notations, scores (1e-9), rangs 1..n, mots appariés, pour chaque texte du mini-Iconclass."""
    langue = cle[0]
    attendus = attendu(systeme, langue, TEXTES[cle][1])
    obtenus = par_texte(mini["rows"][systeme]).get(cle, [])
    assert [o["notation"] for o in obtenus] == [n for n, _, _ in attendus]
    for i, (o, (n, s, m)) in enumerate(zip(obtenus, attendus), 1):
        assert o["rang"] == i
        assert abs(o["score"] - s) <= TOL, (cle, systeme, n, o["score"], s)
        assert set(o["details"][cle_mots(o["details"])]) == set(m), (cle, systeme, n)


# Classements dérivés à la main (vérification de la référence elle-même : ordres calculés sans la formule).
ORDRES_MAIN = {
    # texte: (L0, L1a, L1b)
    ("fr", 1, "positif"): (["111", "11"], ["111", "11"], ["111", "11"]),
    ("fr", 1, "negatif"): (["10", "9"], ["10", "9"], ["10", "9"]),        # égalité : notation, ordre des chaînes
    ("fr", 1, "indetermine"): ([], ["3"], ["3"]),                          # 3 : libellé anglais de repli, pas en L0
    ("fr", 3, "positif"): (["21"], ["21"], ["21"]),
    ("fr", 3, "negatif"): (["21"], ["21"], ["21"]),
    ("fr", 10, "negatif"): ([], ["12"], ["12", "121", "111"]),             # sacré : 12 (|d|=4), 121 (5), 111 (10)
    ("fr", 10, "indetermine"): (["1"], ["1"], ["1", "12", "121", "11", "111"]),   # religion, tf = 1 partout
    ("fr", 11, "positif"): (["11", "111"], ["111", "11"], ["111", "11"]),
    ("fr", 11, "negatif"): ([], ["11"], ["11"]),                           # mots-clés des ancêtres non repris
    ("fr", 11, "indetermine"): ([], ["21"], ["21"]),                       # grand : ADJ, pas de noyau en L0
    ("fr", 12, "positif"): ([], ["121"], ["121"]),                         # chêne n'est pas le noyau de « Feuille de chêne »
    ("fr", 12, "negatif"): (["121"], ["121"], ["121"]),
    ("fr", 12, "indetermine"): (["2"], ["2"], ["2"]),                      # mot-clé d'un mot, ADJ
    ("fr", 13, "positif"): (["12"], ["12"], ["12", "121", "111"]),
    ("fr", 13, "negatif"): (["11"], ["11"], ["11", "111"]),
    ("fr", 14, "positif"): (["11"], ["11"], ["11"]),                       # dernier nom de « père éternel »
    ("fr", 15, "positif"): (["21", "11", "111"], None, None),
    ("en", 1, "positif"): (["111", "11"], ["111", "11"], None),
    ("en", 2, "negatif"): (["21"], ["21"], ["21"]),
    ("en", 3, "positif"): (["10", "9"], ["10", "9"], ["10", "9"]),
    ("en", 3, "negatif"): (["3"], ["3"], ["3"]),
    ("en", 4, "positif"): (["12"], ["12"], ["12", "121", "111"]),
}


@pytest.mark.parametrize("systeme_i,cle", [(i, c) for c in sorted(ORDRES_MAIN) for i in range(3) if ORDRES_MAIN[c][i] is not None],
                         ids=lambda v: v if isinstance(v, int) else "%s-%s-%s" % v)
def test_ordres_derives_a_la_main(mini, systeme_i, cle):
    attendu_ordre = ORDRES_MAIN[cle][systeme_i]
    systeme = SYSTEMES[systeme_i]
    obtenus = par_texte(mini["rows"][systeme]).get(cle, [])
    assert [o["notation"] for o in obtenus] == attendu_ordre


def test_main_l0_valeurs_texte_dieu_main():
    """Valeurs L0 du texte « Dieu tient la main d'un enfant. », dérivées à la main : lemmes appariés dieu (df = 2 : 11 et
    111) et main (df = 1 : 111), N = 10 : 11 -> ln 5 ; 111 -> ln 5 + ln 10 = ln 50."""
    assert ref_l0("fr", {"dieu", "tenir", "main", "enfant"}) == [("111", pytest.approx(math.log(50), abs=TOL), ["dieu", "main"]),
                                                                  ("11", pytest.approx(math.log(5), abs=TOL), ["dieu"])]


def test_main_l0_valeurs_dans_les_sorties(mini):
    r = par_texte(mini["rows"]["L0"])[("fr", 1, "positif")]
    assert [o["notation"] for o in r] == ["111", "11"]
    assert abs(r[0]["score"] - math.log(50)) <= TOL        # 3,912023005428146
    assert abs(r[1]["score"] - math.log(5)) <= TOL         # 1,6094379124341003
    assert set(r[0]["details"][cle_mots(r[0]["details"])]) == {"dieu", "main"}
    assert set(r[1]["details"][cle_mots(r[1]["details"])]) == {"dieu"}


def test_main_bm25_valeurs_texte_dieu_main(mini):
    """Valeurs BM25 dérivées terme à terme. N = 10 ; IDF(dieu) = ln(1 + 8,5/2,5) = ln 4,4 ; IDF(main) = ln(1 + 9,5/1,5)
    = ln(22/3). L1a : avgdl = 25/10 = 2,5. 11 (|d| = 5, dieu 1) : K = 1,2 (0,25 + 0,75*5/2,5) = 2,1 ;
    111 (|d| = 5, dieu 2, main 3). L1b : avgdl = 36/10 = 3,6. 11 (|d| = 6) : K = 1,8 ; 111 (|d| = 10) : K = 2,8,
    dieu 3, main 3 (111 a pour ancêtres 11, 12 et 1 : le libellé « Dieu le Créateur » de 11 ajoute un dieu)."""
    a, b = math.log(4.4), math.log(22 / 3)
    l1a_11 = a * 1 * 2.2 / (1 + 2.1)
    l1a_111 = a * 2 * 2.2 / (2 + 2.1) + b * 3 * 2.2 / (3 + 2.1)
    l1b_11 = a * 1 * 2.2 / (1 + 1.8)
    l1b_111 = a * 3 * 2.2 / (3 + 2.8) + b * 3 * 2.2 / (3 + 2.8)
    # contrôle de ces valeurs main par des littéraux calculés à part
    assert abs(l1a_11 - 1.051461287107508) < 1e-12 and abs(l1a_111 - 4.1684536659424385) < 1e-12
    assert abs(l1b_11 - 1.1641178535833123) < 1e-12 and abs(l1b_111 - 3.953211906388825) < 1e-12
    cle = ("fr", 1, "positif")
    ra, rb = par_texte(mini["rows"]["L1a"])[cle], par_texte(mini["rows"]["L1b"])[cle]
    assert [o["notation"] for o in ra] == ["111", "11"] and [o["notation"] for o in rb] == ["111", "11"]
    assert abs(ra[0]["score"] - l1a_111) <= TOL and abs(ra[1]["score"] - l1a_11) <= TOL
    assert abs(rb[0]["score"] - l1b_111) <= TOL and abs(rb[1]["score"] - l1b_11) <= TOL


def test_main_idf_l0_chien_ne_compte_pas_les_notations_hors_univers(mini):
    """« chien » figure dans le libellé et les mots-clés de 21 ET de 2+1 et de 21(abc) (hors univers). § 2.2 : l'IDF est
    calculé sur l'univers : df = 1, score = ln(10/1). Avec les hors-univers on aurait ln(10/3) (ou N = 12)."""
    for cle in (("fr", 3, "positif"), ("fr", 3, "negatif")):
        r = par_texte(mini["rows"]["L0"])[cle]
        assert len(r) == 1 and r[0]["notation"] == "21" and abs(r[0]["score"] - math.log(10)) <= TOL


def test_main_egalite_departagee_par_notation_chaine(mini):
    """10 et 9 ont des documents identiques : score exactement égal, rang 1 à « 10 » (« 10 » < « 9 » en ordre
    lexicographique des chaînes, pas en ordre numérique)."""
    for s in SYSTEMES:
        r = par_texte(mini["rows"][s])[("fr", 1, "negatif")]
        assert [o["notation"] for o in r] == ["10", "9"]
        assert r[0]["score"] == r[1]["score"]
        assert [o["rang"] for o in r] == [1, 2]


def test_multi_mots_cles_dernier_nom_et_noyau_libelle_l0(mini):
    """Un mot-clé de plusieurs mots appuie sur son DERNIER NOUN/PROPN : « main de Dieu » (111) appuie sur dieu (et non
    main seul) ; « père éternel » appuie sur père ; « très grand » (aucun nom) n'appuie sur rien. Le libellé appuie sur
    son PREMIER NOUN/PROPN : « Dieu le Créateur » -> dieu (11), « Feuille de chêne » -> feuille, « grand chien » ->
    chien (pas grand)."""
    l0 = par_texte(mini["rows"]["L0"])
    assert [o["notation"] for o in l0[("fr", 11, "positif")]] == ["11", "111"]     # dieu : 111 par « main de Dieu »
    assert [o["notation"] for o in l0[("fr", 14, "positif")]] == ["11"]             # père
    assert l0.get(("fr", 11, "indetermine"), []) == []                              # grand : aucun appui
    assert l0.get(("fr", 12, "positif"), []) == []                                  # chêne : pas premier nom
    assert [o["notation"] for o in l0[("fr", 12, "negatif")]] == ["121"]            # feuille


def test_repli_anglais_l1_mais_pas_l0(mini):
    """§ 2.3 : une notation sans libellé dans la langue reçoit son libellé anglais (consigné). § 2.2 ne prévoit pas ce
    repli pour L0. La notation 3 n'a pas de libellé français ; son libellé anglais est « Pegasus »."""
    cle = ("fr", 1, "indetermine")
    assert par_texte(mini["rows"]["L0"]).get(cle, []) == []
    for s in ("L1a", "L1b"):
        r = par_texte(mini["rows"][s])[cle]
        assert [o["notation"] for o in r] == ["3"]
    # « consigné » : au niveau de la ligne (clé de details mentionnant le repli) ou dans le rapport
    d = par_texte(mini["rows"]["L1a"])[cle][0]["details"]
    rapport = (mini["sortie"] / "rapport.md").read_text(encoding="utf-8").lower()
    assert any("repli" in k and v for k, v in d.items()) or "repli" in rapport
    # en anglais, 3 a un libellé : pas de repli, et L0 l'apparie
    r0 = par_texte(mini["rows"]["L0"])[("en", 3, "negatif")]
    assert [o["notation"] for o in r0] == ["3"]
    d_en = par_texte(mini["rows"]["L1a"])[("en", 3, "negatif")][0]["details"]
    assert not any("repli" in k and v for k, v in d_en.items())


def test_langue_du_texte_les_libelles_d_une_autre_langue_ne_servent_pas(mini):
    """Dans la langue du texte : « Dieu. » en anglais n'apparie rien (aucun libellé ni mot-clé anglais ne le contient),
    alors que le même texte en français apparie 11 et 111 ; « God. » en français n'apparie rien non plus."""
    for s in SYSTEMES:
        assert par_texte(mini["rows"][s]).get(("en", 1, "negatif"), []) == []
        assert par_texte(mini["rows"][s]).get(("fr", 14, "negatif"), []) == []
    assert [o["notation"] for o in par_texte(mini["rows"]["L0"])[("fr", 11, "positif")]] == ["11", "111"]


def test_fermeture_des_ancetres_deux_parents_l1b(mini):
    """§ 2.3 : L1b ajoute les libellés des ancêtres. 111 a deux parents (11 et 12) : « créateur » (libellé de 11) et
    « arbre » (libellé de 12) l'atteignent en L1b, jamais en L1a ; « religion » (grand-parent par les deux voies) est
    dans le document de 111 une seule fois (valeur du score contrôlée par la référence, tf = 1)."""
    b, a = par_texte(mini["rows"]["L1b"]), par_texte(mini["rows"]["L1a"])
    assert "111" in [o["notation"] for o in b[("fr", 13, "negatif")]]       # créateur, via 11
    assert "111" in [o["notation"] for o in b[("fr", 13, "positif")]]       # arbre, via 12
    assert "111" in [o["notation"] for o in b[("fr", 10, "indetermine")]]   # religion, via 11 et 12
    for cle in (("fr", 13, "negatif"), ("fr", 13, "positif"), ("fr", 10, "indetermine")):
        assert "111" not in [o["notation"] for o in a[cle]]
    r = {o["notation"]: o["score"] for o in b[("fr", 10, "indetermine")]}
    assert abs(r["111"] - ref_bm25(DOCS_B["fr"], {"religion"})[-1][1]) <= TOL


def test_ancetre_n_est_pas_un_descendant(mini):
    """Un parent ne reçoit pas le libellé de ses enfants : « main » (libellé de 111) n'atteint ni 11 ni 12 ni 1."""
    for s in ("L1a", "L1b"):
        assert not any(o["notation"] in ("1", "11", "12") for cle, lignes in par_texte(mini["rows"][s]).items()
                       if cle[0] == "fr" for o in lignes if "main" in o["details"][cle_mots(o["details"])])


# ----------------------------------------------------------------------------------------------------------------
# 2. Négatifs
# ----------------------------------------------------------------------------------------------------------------
SANS_APPARIEMENT = [(l, f, t) for (l, f, t) in PRESENTS if not TEXTES[(l, f, t)][1] or
                    all(not ref_l0(l, TEXTES[(l, f, t)][1]) and not ref_bm25(DOCS_A[l], TEXTES[(l, f, t)][1])
                        and not ref_bm25(DOCS_B[l], TEXTES[(l, f, t)][1]) for _ in [0])]


def test_selection_des_textes_sans_appariement_non_vide():
    assert len(SANS_APPARIEMENT) >= 6      # garde-fou : ces textes existent dans le jeu de test


@pytest.mark.parametrize("systeme", SYSTEMES)
@pytest.mark.parametrize("cle", SANS_APPARIEMENT, ids=lambda c: "%s-%s-%s" % c)
def test_texte_sans_lemme_apparie_ne_produit_rien(mini, systeme, cle):
    """Un texte sans lemme apparié ne produit aucun couple, mais figure dans .textes.jsonl avec 0 couple, complet."""
    assert [o for o in mini["rows"][systeme] if (o["langue"], o["fiche"], o["type_de_texte"]) == cle] == []
    t = [x for x in mini["tx"][systeme] if (x["langue"], x["fiche"], x["type_de_texte"]) == cle]
    assert len(t) == 1 and t[0]["etat"] == "complet"
    assert t[0][[k for k in t[0] if "couples" in k][0]] == 0


def test_mots_vides_et_upos_hors_contenu_ignores(mini):
    """« Être avoir faire. » (mots vides), « Sacre. » (le lemme sacré est un INTJ, pas un lemme de contenu), « Noir
    blanc. » (lemmes absents des documents de l'univers) : rien. Avec un mot de contenu en plus, les mots vides ne
    changent pas le résultat : « Avoir un chien. » donne exactement le résultat de « Chien chien chien. »."""
    for s in SYSTEMES:
        rows = par_texte(mini["rows"][s])
        for cle in (("fr", 2, "negatif"), ("fr", 10, "positif"), ("fr", 13, "indetermine"), ("en", 2, "positif")):
            assert cle not in rows
        a, b = rows[("fr", 3, "positif")], rows[("fr", 3, "negatif")]
        assert [(o["notation"], o["score"], o["rang"]) for o in a] == [(o["notation"], o["score"], o["rang"]) for o in b]
        assert "avoir" not in a[0]["details"][cle_mots(a[0]["details"])]


def test_repetition_dans_le_texte_sans_effet(mini):
    """Lecture retenue (AMBIGUÏTÉ du protocole : « requête : le texte entier » ne dit rien de la fréquence de requête) :
    les lemmes comptent une fois. « Chien chien chien. » = « Chien. »."""
    for s in SYSTEMES:
        r = par_texte(mini["rows"][s])[("fr", 3, "negatif")]
        e = attendu(s, "fr", {"chien"})
        assert [o["notation"] for o in r] == [n for n, _, _ in e]
        assert abs(r[0]["score"] - e[0][1]) <= TOL


def test_notations_hors_univers_jamais_emises(mini):
    for s in SYSTEMES:
        emises = {o["notation"] for o in mini["rows"][s]}
        assert emises <= set(UNIVERS), emises - set(UNIVERS)
        assert not (emises & set(HORS_UNIVERS))


def test_textes_qui_ne_visent_que_les_hors_univers_ne_produisent_rien(mini):
    """Les libellés de 2+1 (« chien noir ») et 21(abc) (« chien blanc ») contiennent « noir » et « blanc » : le texte
    « Noir blanc. » ne produit rien (les hors-univers ne sont pas indexés, même comme documents)."""
    for s in SYSTEMES:
        assert ("fr", 13, "indetermine") not in par_texte(mini["rows"][s])


def test_univers_tout_mini(mini):
    """§ 2.7 : toutes les notations sauf celles qui contiennent « + » ou « ( »."""
    lignes = (mini["sortie"] / "univers_tout.txt").read_text(encoding="utf-8").splitlines()
    assert sorted(lignes) == UNIVERS and len(lignes) == len(set(lignes))
    assert not any("+" in n or "(" in n for n in lignes)


def test_univers_tout_contient_les_notations_a_plusieurs_parents_une_fois(mini):
    lignes = (mini["sortie"] / "univers_tout.txt").read_text(encoding="utf-8").splitlines()
    assert lignes.count("111") == 1


# ----------------------------------------------------------------------------------------------------------------
# 3. Format
# ----------------------------------------------------------------------------------------------------------------
VERSION_RE = re.compile(r"^[0-9a-f]{7,40}\+[0-9a-f]{12}$")


def verifier_format(lignes, systeme, univers, plafond=None):
    cles = []
    vus = set()
    for o in lignes:
        for c in CHAMPS:
            assert c in o, "champ manquant %s : %r" % (c, o)
        assert o["systeme"] == systeme
        assert isinstance(o["version"], str) and VERSION_RE.match(o["version"]), o["version"]
        assert o["langue"] in ("fr", "en")
        assert isinstance(o["fiche"], int) and not isinstance(o["fiche"], bool)
        assert o["type_de_texte"] in TYPES
        assert isinstance(o["notation"], str) and o["notation"] in univers
        assert isinstance(o["score"], (int, float)) and not isinstance(o["score"], bool) and math.isfinite(o["score"])
        assert isinstance(o["rang"], int) and not isinstance(o["rang"], bool) and o["rang"] >= 1
        assert isinstance(o["details"], dict) and o["details"]
        m = o["details"][cle_mots(o["details"])]
        assert isinstance(m, list) and m and all(isinstance(x, str) and x for x in m)
        cles.append((o["langue"], o["fiche"], o["type_de_texte"], o["rang"]))
        c = (o["langue"], o["fiche"], o["type_de_texte"], o["notation"])
        assert c not in vus, "couple dupliqué %r" % (c,)
        vus.add(c)
    assert cles == sorted(cles), "non trié par (langue, fiche, type_de_texte, rang)"
    assert len(set(cles)) == len(cles)
    groupes = par_texte(lignes)
    for cle, g in groupes.items():
        assert [o["rang"] for o in g] == list(range(1, len(g) + 1)), "rang sans trou à partir de 1 : %r" % (cle,)
        suite = [(-o["score"], o["notation"]) for o in g]
        assert suite == sorted(suite) and len(set(suite)) == len(suite), "score décroissant, égalités par notation"
        if plafond is not None:
            assert len(g) <= plafond
        if systeme != "L0":
            assert all(o["score"] > 0 for o in g)
    return groupes


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_format_des_sorties_mini(mini, systeme):
    verifier_format(mini["rows"][systeme], systeme, set(UNIVERS), plafond=200 if systeme != "L0" else None)


def test_champs_exacts_de_la_ligne(mini):
    """FORMAT_SORTIE.md : les neuf champs de la ligne sont présents ; aucun autre n'est prévu."""
    for s in SYSTEMES:
        for o in mini["rows"][s]:
            assert set(o) == set(CHAMPS), set(o) ^ set(CHAMPS)


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_fichier_textes_compagnon_mini(mini, systeme):
    """Un texte non null = une ligne, avec identité, état, temps, nombre de couples ; un texte null n'y figure pas."""
    tx = mini["tx"][systeme]
    ident = [(t["langue"], t["fiche"], t["type_de_texte"]) for t in tx]
    assert sorted(ident) == PRESENTS and len(set(ident)) == len(ident)
    for cle in PERDUS:
        assert cle not in ident
        assert not any((o["langue"], o["fiche"], o["type_de_texte"]) == cle for o in mini["rows"][systeme])
    rows = par_texte(mini["rows"][systeme])
    for t in tx:
        assert t["systeme"] == systeme and t["etat"] in ("complet", "interrompu", "erreur")
        assert t["etat"] == "complet", t
        assert "temps_cpu" in t and "temps_mur" in t
        cles = [k for k in t if "couples" in k]
        assert len(cles) == 1
        assert t[cles[0]] == len(rows.get((t["langue"], t["fiche"], t["type_de_texte"]), []))
    assert sum(t[[k for k in t if "couples" in k][0]] for t in tx) == len(mini["rows"][systeme])


def test_ordre_du_fichier_compagnon_mini(mini):
    for s in SYSTEMES:
        ident = [(t["langue"], t["fiche"], t["type_de_texte"]) for t in mini["tx"][s]]
        assert ident == sorted(ident)


def test_versions_distinctes_et_coherentes(mini):
    """`version` = <commit>+<sha256[:12] de la configuration> ; commit = HEAD du dépôt ; une version par système, et des
    configurations différentes (L0, L1a, L1b) donnent des empreintes différentes."""
    code = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    head = subprocess.run(["git", "-C", code, "rev-parse", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
    vs = {}
    for s in SYSTEMES:
        v = {o["version"] for o in mini["rows"][s]} | {t["version"] for t in mini["tx"][s]}
        assert len(v) == 1
        vs[s] = next(iter(v))
        assert vs[s].split("+")[0] == head
    assert len({v.split("+")[1] for v in vs.values()}) == 3


def test_ne_modifie_pas_l_entree_et_ecrit_les_fichiers_prevus(mini):
    attendus = {"L0.jsonl", "L1a.jsonl", "L1b.jsonl", "L0.textes.jsonl", "L1a.textes.jsonl", "L1b.textes.jsonl",
                "univers_tout.txt"}
    assert attendus <= set(os.listdir(mini["sortie"]))


# ----------------------------------------------------------------------------------------------------------------
# 4. Plafond de 200 (L1), L0 sans plafond
# ----------------------------------------------------------------------------------------------------------------
def construire_gros(base):
    """260 notations « n000..n259 » dont le libellé contient « arbre » une fois et « pierre » g fois, où g = 4 -
    index // 52 (g décroît quand l'index croît : les meilleurs scores sont aux index élevés) ; 10 notations
    « n260..n269 » libellées « Pierre ». Structure plate. N = 270."""
    ic = base / "ic_gros"
    lignes = []
    notations = ["n%03d" % i for i in range(270)]
    for i in range(260):
        g = 4 - i // 52
        lignes.append("n%03d|Arbre%s" % (i, " pierre" * g))
    for i in range(260, 270):
        lignes.append("n%03d|Pierre" % i)
    ecrire_iconclass(str(ic), "".join("N %s\n$\n" % n for n in notations), {"fr": ["\n".join(lignes) + "\n"], "en": []},
                     {"fr": [""], "en": []})
    textes = base / "textes_gros.json"
    ecrire_textes(str(textes), {("fr", 1, "positif"): "Arbre.", ("fr", 1, "negatif"): "Pierre."})
    lancer(ic, textes, base / "sortie_gros", base / "cache_gros")
    return base / "sortie_gros"


@pytest.fixture(scope="module")
def gros(tmp_path_factory):
    return construire_gros(tmp_path_factory.mktemp("gros"))


def docs_gros():
    d = {}
    for i in range(260):
        g = 4 - i // 52
        d["n%03d" % i] = {"arbre": 1, **({"pierre": g} if g else {})}
    for i in range(260, 270):
        d["n%03d" % i] = {"pierre": 1}
    return d


@pytest.mark.parametrize("systeme", ["L1a", "L1b"])
def test_plafond_200_premieres_notations(gros, systeme):
    """§ 2.3 (contrat) : 200 premières notations de score > 0. 260 notations contiennent « arbre » ; le meilleur score va
    aux plus courts documents (g = 0 : n208..n259, 52 notations ex æquo, puis g = 1 : n156..n207, puis g = 2 : n104..n155,
    puis g = 3 : n052..n103 dont seules les 44 premières par notation, n052..n095, entrent dans les 200)."""
    r = par_texte(lire_jsonl(gros / (systeme + ".jsonl")))[("fr", 1, "positif")]
    attendu_notations = (["n%03d" % i for i in range(208, 260)] + ["n%03d" % i for i in range(156, 208)] +
                         ["n%03d" % i for i in range(104, 156)] + ["n%03d" % i for i in range(52, 96)])
    assert len(attendu_notations) == 200
    assert [o["notation"] for o in r] == attendu_notations
    assert [o["rang"] for o in r] == list(range(1, 201))
    # valeurs : N = 270, df(arbre) = 260, avgdl = (52 (1+2+3+4+5) + 10)/270 = 790/270 ; premier groupe |d| = 1
    avg = 790 / 270
    idf = math.log(1 + (270 - 260 + 0.5) / (260 + 0.5))
    k = lambda dl: 1.2 * (0.25 + 0.75 * dl / avg)
    assert abs(r[0]["score"] - idf * 2.2 / (1 + k(1))) <= TOL
    assert abs(r[52]["score"] - idf * 2.2 / (1 + k(2))) <= TOL
    assert abs(r[199]["score"] - idf * 2.2 / (1 + k(4))) <= TOL
    ref = ref_bm25(docs_gros(), {"arbre"})
    assert [(o["notation"], o["score"]) for o in r] == [(n, pytest.approx(s, abs=TOL)) for n, s, _ in ref]


@pytest.mark.parametrize("systeme", ["L1a", "L1b"])
def test_plafond_200_deuxieme_texte(gros, systeme):
    r = par_texte(lire_jsonl(gros / (systeme + ".jsonl")))[("fr", 1, "negatif")]
    ref = ref_bm25(docs_gros(), {"pierre"})
    assert len(r) == 200 and len(ref) == 200
    assert [o["notation"] for o in r] == [n for n, _, _ in ref]


def test_compagnon_compte_200_et_pas_plus(gros):
    for s in ("L1a", "L1b"):
        tx = lire_jsonl(gros / (s + ".textes.jsonl"))
        assert [t["nombre_couples"] for t in tx] == [200, 200]


def test_l0_sans_plafond(gros):
    """§ 2.2 : « une notation est proposée quand … » : toutes les notations appariées, sans coupure (260 ici ; 260 + 10
    pour « Pierre. » : le noyau du libellé est le premier nom, « Arbre » pour n000..n259, « Pierre » pour n260..n269 :
    seules les 10 dernières sont appuyées par « pierre »)."""
    r = par_texte(lire_jsonl(gros / "L0.jsonl"))
    a = r[("fr", 1, "positif")]
    assert len(a) == 260 and [o["notation"] for o in a] == ["n%03d" % i for i in range(260)]
    assert all(abs(o["score"] - math.log(270 / 260)) <= TOL for o in a)        # df(arbre) = 260
    p = r[("fr", 1, "negatif")]
    assert [o["notation"] for o in p] == ["n%03d" % i for i in range(260, 270)]
    assert all(abs(o["score"] - math.log(270 / 218)) <= TOL for o in p)        # df(pierre) = 208 + 10 = 218


# ----------------------------------------------------------------------------------------------------------------
# 5. Déterminisme
# ----------------------------------------------------------------------------------------------------------------
FICHIERS_STABLES = ["L0.jsonl", "L1a.jsonl", "L1b.jsonl", "L0.textes.jsonl", "L1a.textes.jsonl", "L1b.textes.jsonl",
                    "univers_tout.txt"]


def test_determinisme_deux_executions_identiques_a_l_octet(tmp_path):
    ic = tmp_path / "ic"
    ecrire_iconclass(str(ic), NOTATIONS_TXT, {"fr": [TXT_FR_0, TXT_FR_1], "en": [TXT_EN_0]}, {"fr": [KW_FR_0], "en": [KW_EN_0]})
    textes = tmp_path / "t.json"
    ecrire_textes(str(textes), TEXTES)
    lancer(ic, textes, tmp_path / "s1", tmp_path / "c1")
    lancer(ic, textes, tmp_path / "s2", tmp_path / "c2")            # cache vide aussi
    lancer(ic, textes, tmp_path / "s3", tmp_path / "c1")            # cache de la première exécution réutilisé
    for n in FICHIERS_STABLES:
        b1 = (tmp_path / "s1" / n).read_bytes()
        assert b1 == (tmp_path / "s2" / n).read_bytes(), n
        assert b1 == (tmp_path / "s3" / n).read_bytes(), n


def test_determinisme_hors_temps_sans_option_temps_fige(tmp_path):
    """Sans --temps-fige, seuls temps_cpu et temps_mur peuvent varier."""
    ic = tmp_path / "ic"
    ecrire_iconclass(str(ic), NOTATIONS_TXT, {"fr": [TXT_FR_0, TXT_FR_1], "en": [TXT_EN_0]}, {"fr": [KW_FR_0], "en": [KW_EN_0]})
    textes = tmp_path / "t.json"
    ecrire_textes(str(textes), TEXTES)
    lancer(ic, textes, tmp_path / "s1", tmp_path / "c1", fige=False)
    lancer(ic, textes, tmp_path / "s2", tmp_path / "c2", fige=False)

    def sans_temps(chemin):
        res = []
        for o in lire_jsonl(chemin):
            o.pop("temps_cpu", None)
            o.pop("temps_mur", None)
            res.append(o)
        return res
    for n in FICHIERS_STABLES:
        assert sans_temps(tmp_path / "s1" / n) == sans_temps(tmp_path / "s2" / n) if n.endswith(".jsonl") else \
            (tmp_path / "s1" / n).read_bytes() == (tmp_path / "s2" / n).read_bytes(), n


def test_determinisme_insensible_a_l_ordre_des_fiches_et_des_fichiers(tmp_path):
    """Les sorties ne dépendent pas de l'ordre des fiches dans textes.json (tri par identité) ni de la répartition des
    libellés en fichiers txt_*."""
    ic1, ic2 = tmp_path / "ic1", tmp_path / "ic2"
    ecrire_iconclass(str(ic1), NOTATIONS_TXT, {"fr": [TXT_FR_0, TXT_FR_1], "en": [TXT_EN_0]}, {"fr": [KW_FR_0], "en": [KW_EN_0]})
    tout_fr = (TXT_FR_0 + TXT_FR_1).splitlines()
    ecrire_iconclass(str(ic2), NOTATIONS_TXT, {"fr": ["\n".join(reversed(tout_fr)) + "\n"], "en": [TXT_EN_0]},
                     {"fr": [KW_FR_0], "en": [KW_EN_0]})
    t1, t2 = tmp_path / "t1.json", tmp_path / "t2.json"
    ecrire_textes(str(t1), TEXTES)
    fiches = json.load(open(t1, encoding="utf-8"))
    random.Random(GRAINE).shuffle(fiches)
    json.dump(fiches, open(t2, "w", encoding="utf-8"), ensure_ascii=False)
    lancer(ic1, t1, tmp_path / "s1", tmp_path / "c1")
    lancer(ic2, t2, tmp_path / "s2", tmp_path / "c2")
    for n in ["L0.jsonl", "L1a.jsonl", "L1b.jsonl", "univers_tout.txt"]:
        a, b = (tmp_path / "s1" / n).read_bytes(), (tmp_path / "s2" / n).read_bytes()
        if n.endswith(".jsonl"):
            # `version` contient l'empreinte des entrées (ordre des fichiers) : comparé hors version
            ja, jb = [dict(o, version=None) for o in lire_jsonl(tmp_path / "s1" / n)], [dict(o, version=None) for o in lire_jsonl(tmp_path / "s2" / n)]
            assert ja == jb, n
        else:
            assert a == b, n


# ----------------------------------------------------------------------------------------------------------------
# 6. Propriété générale : mini-univers aléatoire contre la référence (graine fixe + graine variable reproductible)
# ----------------------------------------------------------------------------------------------------------------
def monde_aleatoire(rng):
    """Univers plat ou à deux niveaux avec libellés tirés d'un petit vocabulaire ; renvoie les tables à la main."""
    vocab = ["arbre", "chien", "main", "nature", "cheval", "religion", "enfant", "feuille", "chêne", "père"]
    n_not = rng.randint(6, 25)
    notations = ["%d" % rng.randint(1, 9) + "".join(rng.choice("ABC12") for _ in range(rng.randint(0, 3))) for _ in range(n_not)]
    notations = sorted(set(notations))
    lib = {n: [rng.choice(vocab) for _ in range(rng.randint(1, 3))] for n in notations}
    parent = {}
    for n in notations:                               # parent = plus long préfixe strict présent, sinon aucun
        p = [m for m in notations if n.startswith(m) and m != n]
        if p:
            parent[n] = {max(p, key=len)}
            if len(p) > 1 and rng.random() < 0.5:
                parent[n].add(min(p, key=len))        # deux parents possibles
    return notations, lib, parent


def ancetres_main(n, parent):
    res, pile = set(), list(parent.get(n, ()))
    while pile:
        p = pile.pop()
        if p not in res:
            res.add(p)
            pile.extend(parent.get(p, ()))
    return res


@pytest.mark.parametrize("graine", sorted({20241220, 1, 2, 3, GRAINE}))
def test_propriete_generale_monde_aleatoire(tmp_path, graine):
    """Pour des mini-Iconclass tirés au hasard (libellés sur un vocabulaire du lexique fr, un mot par lemme, tous NOUN),
    les sorties de L0, L1a, L1b égalent la référence (scores à 1e-9, mêmes notations, mêmes rangs). Graines : 20241220,
    1, 2, 3 et CONFORMITE_GRAINE (reproduire avec CONFORMITE_GRAINE=<graine>)."""
    rng = random.Random(graine)
    notations, lib, parent = monde_aleatoire(rng)
    ic = tmp_path / "ic"
    enfants = defaultdict(list)
    for n, ps in parent.items():
        for p in ps:
            enfants[p].append(n)
    nt = "".join("N %s\n%s$\n" % (n, "".join(("C %s\n" if i == 0 else "; %s\n") % c for i, c in enumerate(sorted(enfants.get(n, []))))) for n in notations)
    ecrire_iconclass(str(ic), nt, {"fr": ["\n".join("%s|%s" % (n, " ".join(w.capitalize() if i == 0 else w for i, w in enumerate(lib[n]))) for n in notations) + "\n"]},
                     {"fr": [""]})
    vocab_lex = LEXIQUE["fr"]
    for w in set(w for ws in lib.values() for w in ws):
        assert w in vocab_lex and vocab_lex[w][1] in ("NOUN",)
    texts = {}
    for i in range(1, 7):
        texts[("fr", i, "positif")] = " ".join(rng.choice(sorted(set(w for ws in lib.values() for w in ws)) + ["enfant"])
                                               for _ in range(rng.randint(1, 5))) + "."
    t = tmp_path / "t.json"
    ecrire_textes(str(t), texts)
    lancer(ic, t, tmp_path / "s", tmp_path / "c")
    docs_a = {n: dict(Counter(lib[n])) for n in notations}
    docs_b = {}
    for n in notations:
        c = Counter(lib[n])
        for a in ancetres_main(n, parent):
            c.update(lib[a])
        docs_b[n] = dict(c)
    appuis = {n: {lib[n][0]} for n in notations}                  # noyau du libellé = premier nom (tous NOUN ici)
    for systeme in SYSTEMES:
        obtenu = par_texte(lire_jsonl(tmp_path / "s" / (systeme + ".jsonl")))
        for cle, txt in texts.items():
            lem = {LEXIQUE["fr"][w.lower()][0] for w in re.findall(r"\w+", txt)}
            if systeme == "L0":
                e = ref_l0("fr", lem, docs_a, appuis)
            else:
                e = ref_bm25(docs_a if systeme == "L1a" else docs_b, lem)
            o = obtenu.get(cle, [])
            assert [x["notation"] for x in o] == [x[0] for x in e], (graine, systeme, cle, txt)
            assert all(abs(x["score"] - y[1]) <= TOL for x, y in zip(o, e)), (graine, systeme, cle, txt)


# ----------------------------------------------------------------------------------------------------------------
# 7. Avec l'étiqueteur réel (propriétés, pas valeurs)
# ----------------------------------------------------------------------------------------------------------------
@pytest.fixture(scope="module")
def mini_reel(tmp_path_factory):
    if SANS_UDPIPE:
        pytest.skip("binaire ou modèles UDPipe absents")
    base = tmp_path_factory.mktemp("mini_reel")
    ic = base / "ic"
    ecrire_iconclass(str(ic), NOTATIONS_TXT, {"fr": [TXT_FR_0, TXT_FR_1], "en": [TXT_EN_0]}, {"fr": [KW_FR_0], "en": [KW_EN_0]})
    textes = base / "t.json"
    ecrire_textes(str(textes), {("fr", 1, "positif"): "Un grand chien.", ("fr", 1, "negatif"): "Le cheval.",
                                ("fr", 2, "positif"): "Il est là.", ("en", 1, "positif"): "A big dog.",
                                ("en", 1, "negatif"): "The horse.", ("fr", 2, "negatif"): "Le chien de la main de Dieu."})
    lancer(ic, textes, base / "s1", base / "c1", reel=True)
    lancer(ic, textes, base / "s2", base / "c2", reel=True)
    return base


@pytest.mark.skipif(SANS_UDPIPE, reason="binaire ou modèles UDPipe absents")
def test_udpipe_reel_proprietes(mini_reel):
    s = mini_reel / "s1"
    for sysn in SYSTEMES:
        lignes = lire_jsonl(s / (sysn + ".jsonl"))
        groupes = verifier_format(lignes, sysn, set(UNIVERS), plafond=200 if sysn != "L0" else None)
        assert not ({o["notation"] for o in lignes} & set(HORS_UNIVERS))
        assert "21" in [o["notation"] for o in groupes[("fr", 1, "positif")]]
        assert "21" in [o["notation"] for o in groupes[("en", 1, "positif")]]
        cheval = [o["notation"] for o in groupes[("fr", 1, "negatif")]]
        assert cheval[:2] == ["10", "9"], (sysn, cheval)
        assert [o["notation"] for o in groupes[("en", 1, "negatif")]][:2] == ["10", "9"]
        assert ("fr", 2, "positif") not in groupes          # « Il est là. » : aucun lemme de contenu apparié
        tx = lire_jsonl(s / (sysn + ".textes.jsonl"))
        assert len(tx) == 6 and all(t["etat"] == "complet" for t in tx)
    # le texte qui contient « main de Dieu » atteint 111 et 11 en L0 (dieu) : propriété sous réserve de l'étiquetage
    l0 = par_texte(lire_jsonl(s / "L0.jsonl"))[("fr", 2, "negatif")]
    assert {"111"} <= {o["notation"] for o in l0}


@pytest.mark.skipif(SANS_UDPIPE, reason="binaire ou modèles UDPipe absents")
def test_udpipe_reel_determinisme_a_l_octet(mini_reel):
    for n in FICHIERS_STABLES:
        assert (mini_reel / "s1" / n).read_bytes() == (mini_reel / "s2" / n).read_bytes(), n


# ----------------------------------------------------------------------------------------------------------------
# 8. Sorties réelles du lot 1
# ----------------------------------------------------------------------------------------------------------------
def univers_reel():
    """U-tout recalculé ici, indépendamment : toutes les notations « N » de notations.txt sans « + » ni « ( »."""
    tout = set()
    with open(os.path.join(IC_REEL, "notations.txt"), encoding="utf-8") as f:
        for l in f:
            if l.startswith("N "):
                tout.add(l.rstrip("\n")[2:])
    return tout, {n for n in tout if "+" not in n and "(" not in n}


@pytest.fixture(scope="module")
def reel():
    if SANS_LOT1:
        pytest.skip("sorties du lot 1 ou données absentes")
    tout, univers = univers_reel()
    with open(TEXTES_C5, encoding="utf-8") as f:
        fiches = json.load(f)
    presents = {(d["langue"], d["k"], t) for d in fiches for t in TYPES if d.get(t) is not None}
    perdus = {(d["langue"], d["k"], t) for d in fiches for t in TYPES if d.get(t) is None}
    return {"tout": tout, "univers": univers, "presents": presents, "perdus": perdus,
            "rows": {s: lire_jsonl(os.path.join(LOT1, s + ".jsonl")) for s in SYSTEMES},
            "tx": {s: lire_jsonl(os.path.join(LOT1, s + ".textes.jsonl")) for s in SYSTEMES}}


def test_lot1_univers_tout(reel):
    lignes = open(os.path.join(LOT1, "univers_tout.txt"), encoding="utf-8").read().split("\n")
    assert lignes[-1] == "" and "" not in lignes[:-1]
    lignes = lignes[:-1]
    assert len(lignes) == len(set(lignes))
    assert set(lignes) == reel["univers"]
    assert not any("+" in n or "(" in n for n in lignes)
    assert (reel["tout"] - reel["univers"]), "le jeu contient des clés ou notations à texte libre : l'exclusion se vérifie"
    assert all(n in reel["tout"] for n in lignes)


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_lot1_format(reel, systeme):
    verifier_format(reel["rows"][systeme], systeme, reel["univers"], plafond=200 if systeme != "L0" else None)


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_lot1_notations_hors_univers_jamais_emises(reel, systeme):
    emises = {o["notation"] for o in reel["rows"][systeme]}
    assert emises <= reel["univers"]
    assert not any("+" in n or "(" in n for n in emises)


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_lot1_compagnon_400_textes_aucun_null(reel, systeme):
    tx = reel["tx"][systeme]
    ident = [(t["langue"], t["fiche"], t["type_de_texte"]) for t in tx]
    assert len(ident) == 400 and len(set(ident)) == 400
    assert set(ident) == reel["presents"]
    assert len(reel["presents"]) == 400
    assert not (set(ident) & reel["perdus"])
    assert not any((o["langue"], o["fiche"], o["type_de_texte"]) in reel["perdus"] for o in reel["rows"][systeme])
    assert ident == sorted(ident)
    for t in tx:
        assert t["systeme"] == systeme and t["etat"] in ("complet", "interrompu", "erreur")
        assert t["temps_cpu"] >= 0 and t["temps_mur"] >= 0
        assert isinstance(t["nombre_couples"], int) and t["nombre_couples"] >= 0


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_lot1_aucun_texte_en_erreur_ou_interrompu(reel, systeme):
    mauvais = [t for t in reel["tx"][systeme] if t["etat"] != "complet"]
    assert not mauvais, mauvais[:3]


@pytest.mark.parametrize("systeme", SYSTEMES)
def test_lot1_comptes_coherents_avec_compagnon(reel, systeme):
    rows = par_texte(reel["rows"][systeme])
    cles_tx = set()
    for t in reel["tx"][systeme]:
        cle = (t["langue"], t["fiche"], t["type_de_texte"])
        cles_tx.add(cle)
        assert t["nombre_couples"] == len(rows.get(cle, [])), cle
    assert set(rows) <= cles_tx
    assert sum(t["nombre_couples"] for t in reel["tx"][systeme]) == len(reel["rows"][systeme])


def test_lot1_une_version_par_systeme_et_manifeste(reel):
    man = json.load(open(os.path.join(LOT1, "MANIFESTE.json"), encoding="utf-8"))
    for s in SYSTEMES:
        v = {o["version"] for o in reel["rows"][s]} | {t["version"] for t in reel["tx"][s]}
        assert v == {man["versions"][s]}
        assert man["versions"][s].split("+")[0] == man["commit"]
    for nom, h in man["sorties"].items():
        assert hashlib.sha256(open(os.path.join(LOT1, nom), "rb").read()).hexdigest() == h, nom


def test_lot1_commit_du_manifeste_existe_dans_le_depot(reel):
    man = json.load(open(os.path.join(LOT1, "MANIFESTE.json"), encoding="utf-8"))
    code = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    r = subprocess.run(["git", "-C", code, "cat-file", "-t", man["commit"]], capture_output=True, text=True)
    assert r.returncode == 0 and r.stdout.strip() == "commit"


def test_lot1_l0_scores_sont_des_sommes_d_idf_coherents(reel):
    """§ 2.2 : score = somme des ln(N/df) des lemmes appariés. Contrôles sans connaître df : (1) pour chaque lemme, tous les
    couples à un seul lemme apparié (même langue) donnent le même score ; (2) exp(score) = N/df avec df entier entre 1 et
    N ; (3) un couple à plusieurs lemmes dont tous les lemmes ont un score connu vaut la somme ; (4) score > 0."""
    rows = reel["rows"]["L0"]
    Nu = len(reel["univers"])
    idf = {}
    for o in rows:
        m = o["details"][cle_mots(o["details"])]
        if len(m) == 1:
            k = (o["langue"], m[0])
            if k in idf:
                assert abs(idf[k] - o["score"]) <= 1e-9, (k, idf[k], o["score"])
            else:
                idf[k] = o["score"]
    assert idf, "aucun couple à un seul lemme"
    for k, s in idf.items():
        df = Nu / math.exp(s)
        assert abs(df - round(df)) <= 1e-6 * max(1, df) and 1 <= round(df) <= Nu, (k, s, df)
    verifies = 0
    for o in rows:
        m = o["details"][cle_mots(o["details"])]
        assert len(m) == len(set(m)) and o["score"] > 0
        if len(m) > 1 and all((o["langue"], x) in idf for x in m):
            assert abs(sum(idf[(o["langue"], x)] for x in m) - o["score"]) <= 1e-9, o
            verifies += 1
    assert verifies > 0


def test_lot1_l0_ordre_et_details_distincts(reel):
    """Les mots appariés d'un couple sont distincts (pas de double compte d'un même lemme)."""
    for o in reel["rows"]["L0"]:
        m = o["details"][cle_mots(o["details"])]
        assert len(m) == len(set(m))


def test_lot1_l1_compagnon_atteint_le_plafond_mais_pas_au_dela(reel):
    for s in ("L1a", "L1b"):
        n = [t["nombre_couples"] for t in reel["tx"][s]]
        assert max(n) == 200


def test_lot1_les_mots_appariés_l1_sont_distincts_et_minuscules(reel):
    for s in ("L1a", "L1b"):
        for o in reel["rows"][s]:
            m = o["details"][cle_mots(o["details"])]
            assert len(m) == len(set(m))
            assert all(x == x.lower() for x in m), (s, m)
    for o in reel["rows"]["L0"]:
        assert all(x == x.lower() for x in o["details"][cle_mots(o["details"])])


# ----------------------------------------------------------------------------------------------------------------
# 9. Mots vides : des notations dont le libellé ou un mot-clé EST un mot vide (le test précédent ne suffit pas :
#    sans notation appuyée sur un mot vide, l'absence de couple ne prouve rien)
# ----------------------------------------------------------------------------------------------------------------
def test_mots_vides_ecartes_de_la_requete_meme_quand_un_document_les_contient(tmp_path):
    """§ 2.3 : « le texte entier, lemmatisé comme en L0, sans mots vides ». a1 : libellé « Cheval être » ; a2 : libellé
    « Avoir », mot-clé « faire » (appui L0 d'un mot-clé d'un mot) ; a3 : libellé « Chien ». Les lemmes être, avoir, faire
    sont des mots vides (VERB) : un texte qui n'en contient que ne produit rien ; avec « cheval » en plus, seul a1
    sort, apparié sur « cheval » seul. (La façon dont les documents traitent les mots vides n'est pas imposée : on ne
    teste que la requête.)"""
    ic = tmp_path / "ic"
    ecrire_iconclass(str(ic), "N a1\n$\nN a2\n$\nN a3\n$\n",
                     {"fr": ["a1|Cheval être\na2|Avoir\na3|Chien\n"], "en": []}, {"fr": ["a2|faire\n"], "en": []})
    t = tmp_path / "t.json"
    ecrire_textes(str(t), {("fr", 1, "positif"): "Être avoir faire.", ("fr", 1, "negatif"): "Être cheval.",
                           ("fr", 1, "indetermine"): "Faire avoir."})
    lancer(ic, t, tmp_path / "s", tmp_path / "c")
    for s in SYSTEMES:
        g = par_texte(lire_jsonl(tmp_path / "s" / (s + ".jsonl")))
        assert list(g) == [("fr", 1, "negatif")], (s, list(g))
        assert [o["notation"] for o in g[("fr", 1, "negatif")]] == ["a1"]
        assert g[("fr", 1, "negatif")][0]["details"][cle_mots(g[("fr", 1, "negatif")][0]["details"])] == ["cheval"]
