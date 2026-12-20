"""Fonctions communes (normalisation du texte, empreintes, détection de langue sommaire) des scripts du jeu SEL.

Justification du langage : outils d'analyse de ressources externes et de préparation de données, hors moteur (docs/ARCHITECTURE_LANGAGES.md, § 5).
Les entrées sont des données non fiables : on ne les exécute jamais, on les lit comme des chaînes.
"""
import hashlib
import html
import re
import unicodedata

GRAINE = 20261219

_BALISES = re.compile(r"<[^>]*>")
_BLANCS = re.compile(r"\s+")
_NON_ALNUM = re.compile(r"[^0-9a-z]+")


def nettoyer_html(s):
    """Texte lisible d'un champ HTML : <br> et </p> deviennent des espaces, les balises sont retirées, les entités décodées."""
    s = re.sub(r"(?i)<br\s*/?>|</p>|</li>", " ", s)
    s = _BALISES.sub("", s)
    s = html.unescape(s)
    return _BLANCS.sub(" ", s).strip()


def nettoyer_espaces(s):
    return _BLANCS.sub(" ", s).strip()


def jetons(s):
    """Normalisation de comparaison : NFKD, sans diacritiques, pliage de casse, tout ce qui n'est pas alphanumérique sépare."""
    s = unicodedata.normalize("NFKD", s)
    s = "".join(c for c in s if not unicodedata.combining(c))
    s = s.casefold()
    s = s.replace("œ", "oe").replace("æ", "ae").replace("ß", "ss")
    return [t for t in _NON_ALNUM.split(s) if t]


def normalise(s):
    return " ".join(jetons(s))


def sha256_texte(s):
    return hashlib.sha256(s.encode("utf-8")).hexdigest()


def empreinte_normalisee(s):
    return sha256_texte(normalise(s))


def h64(s):
    return int.from_bytes(hashlib.blake2b(s.encode("utf-8"), digest_size=8).digest(), "big")


def shingles(toks, n=5):
    """Ensemble des empreintes 64 bits des n-grammes de jetons (n=5)."""
    if len(toks) < n:
        return {h64(" ".join(toks))} if toks else set()
    return {h64(" ".join(toks[i:i + n])) for i in range(len(toks) - n + 1)}


def rang_graine(identifiant, graine=GRAINE, sel=""):
    """Rang pseudo-aléatoire déterministe : SHA-256 de « graine|sel|identifiant »."""
    return hashlib.sha256(("%d|%s|%s" % (graine, sel, identifiant)).encode("utf-8")).hexdigest()


_FR = set("le la les un une des du de d l et est sont dans sur avec au aux en par pour qui que qu ce cette ces son sa ses il elle ils elles ou ne pas plus se s a à y".split())
_EN = set("the a an of and is are in on with at to by for that this these his her its their he she they it as be was were from or not which who".split())


def langue_probable(s):
    """'fr', 'en' ou None : compare la part de mots-outils français et anglais (heuristique, documentée dans le rapport d'extraction)."""
    t = jetons(s)
    if not t:
        return None
    f = sum(1 for x in t if x in _FR)
    e = sum(1 for x in t if x in _EN)
    if f + e < 3:
        return None
    return "fr" if f > e else "en" if e > f else None
