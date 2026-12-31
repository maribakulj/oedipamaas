"""La liste des tests plunit sautés, régénérée à chaque exécution à partir des avertissements SautPlunit de pytest.

tests/test_plunit.py remonte chaque annonce de saut en avertissement « SautPlunit: <fichier> : <annonce> ». Ce script lit les journaux
de pytest des passes du job de nuit et écrit un TSV trié : fichier, passe, élément sauté (groupe, ou groupe:test ; vide quand
l'annonce ne le nomme pas), raison. Aucune liste n'est tenue à la main : la liste est celle de la dernière exécution.

Règles :
- un saut annoncé par la condition (PLUNIT-SAUT) et par un message (« SAUTÉ (groupe X) », « X (groupe) : SAUTÉ », « le groupe X est
  SAUTÉ »...) ne compte qu'une fois ; un message qui porte sur le fichier entier explique les groupes sautés, il ne s'y ajoute pas ;
- un fichier rejoué par la passe 2 (PASSED ou FAILED dans un journal complet) n'est compté que d'après la passe 2 ;
- un journal absent, sans bilan de pytest ou interrompu donne « LISTE INCOMPLÈTE » et le code 1 (les avertissements ne sont écrits
  qu'à la fin de pytest : « 0 saut » n'y voudrait rien dire).
Limite : un groupe dont la condition lève une erreur (PLUNIT-ERREUR) n'est pas un saut ; il fait échouer son fichier.

Usage : python outils/ci/liste_sauts.py SORTIE.tsv PASSE1.log [PASSE2.log]
"""
import re
import sys
from pathlib import Path

_SAUT = re.compile(r"SautPlunit: (?P<fichier>\S+\.pl) : (?P<saut>.*\S)")
# les lignes de tests/plunit_sauts.pl (parfois au milieu d'une ligne de progression de plunit)
_UNITE = re.compile(r"PLUNIT-SAUT unit\((?P<g>.+?)\) : (?P<raison>condition .*)")
_TEST = re.compile(r"PLUNIT-SAUT test\((?P<g>[^,]+),(?P<n>.+?),\d+\) : (?P<raison>condition .*)")
_MESSAGE = re.compile(r"PLUNIT-MESSAGE (?P<g>[^:\s]+):(?P<n>.+?) : (?P<raison>.*)")
_PROGRES = re.compile(r"^% \[\d+/\d+\] \S+ \.{2,}\s*")
# les annonces écrites par les fichiers de tests
_GROUPE_ENTRE_PARENTHESES = re.compile(r"SAUTÉE?S? \(groupe (?P<g>(?:[^()]|\([^()]*\))+)\)\s*:?\s*(?P<raison>.*)")
_FICHIER_ET_GROUPE = re.compile(r"^test_\w+ \((?P<g>[^()]+)\) : SAUTÉE?S?\b\s*(?P<raison>.*)")
_GROUPE_NOMME = re.compile(r"\bgroupe (?P<g>\w+) (?:est )?SAUT[ÉE]E?\b")
_GROUPE_ANNONCE = re.compile(r"^SAUTÉ : le groupe (?P<g>\w+) ")
_GROUPES = re.compile(r"\bles groupes (?P<g>\w+(?:, \w+)*) sont SAUT[ÉE]E?S\b")
_GROUPE_SAUTE = re.compile(r"^(?P<g>\w+) saute : (?P<raison>.*)")
_GENERALE = re.compile(r"^test_\w+ : (?:[^:]*: )?SAUTÉ\b|\bles groupes [^:,]+ sont SAUTÉS\b")

# les journaux de pytest
_BILAN = re.compile(r"^=+ .*\b\d+ (?:passed|failed)\b.* in [0-9.]+s.*=+$", re.M)
_INTERRUPTION = re.compile(r"^!{3,} .*(?:Interrupted|KeyboardInterrupt)", re.M)
_ISSUE = re.compile(r"^(?:\S*/)?test_plunit\.py::test_plunit\[(?P<nom>[^\]]+)\] (?P<issue>PASSED|FAILED)\b", re.M)


def analyser(saut):
    """Une annonce -> [(genre, élément, raison)]. genre : condition (PLUNIT-SAUT), annonce, generale (porte sur le fichier)."""
    m = _UNITE.search(saut)
    if m:
        return [("condition", m["g"], m["raison"])]
    m = _TEST.search(saut)
    if m:
        return [("condition", f"{m['g']}:{m['n']}", m["raison"])]
    m = _MESSAGE.search(saut)
    if m:
        return [("annonce", f"{m['g']}:{m['n']}", m["raison"])]
    texte = _PROGRES.sub("", saut)
    m = _GROUPE_ENTRE_PARENTHESES.search(texte) or _FICHIER_ET_GROUPE.search(texte) or _GROUPE_SAUTE.search(texte)
    if m:
        return [("annonce", m["g"], m["raison"] or texte)]
    m = _GROUPES.search(texte)
    if m:
        return [("annonce", g, texte) for g in m["g"].split(", ")]
    m = _GROUPE_ANNONCE.search(texte) or _GROUPE_NOMME.search(texte)
    if m:
        return [("annonce", m["g"], texte)]
    return [("generale" if _GENERALE.search(texte) else "annonce", "", texte)]


def _fusionner(annonces):
    """Les annonces d'un fichier -> [(élément, raison)] : un élément annoncé plusieurs fois ne compte qu'une fois."""
    elements, sans_nom, generales = {}, {}, {}
    for genre, element, raison in annonces:
        raison = " ".join(raison.split())
        if genre == "generale":
            generales[raison] = None
        elif element:
            elements.setdefault(element, {}).setdefault(genre, {})[raison] = None
        else:
            sans_nom[raison] = None
    # les groupes sautés par leur condition sans message à eux : un message sur le fichier entier les explique
    expliques = [e for e, g in elements.items() if ":" not in e and "annonce" not in g]
    resultat = []
    for element, genres in elements.items():
        raison = " ; ".join(genres.get("annonce") or genres["condition"])
        if generales and element in expliques:
            raison += " ; annonce du fichier : " + " ; ".join(generales)
        resultat.append((element, raison))
    if not expliques:
        resultat += [("", r) for r in generales]
    # un message sans nom que la condition a déjà recopié (plunit_sauts.pl) est le même saut
    captures = [r for g in elements.values() for r in g.get("condition", ())]
    resultat += [("", r) for r in sans_nom if not any(r in c for c in captures)]
    return resultat


def lignes_de_saut(texte):
    """Les sauts (fichier, élément, raison) d'un journal de pytest, sans doublon."""
    annonces = {}
    for ligne in texte.splitlines():
        m = _SAUT.search(ligne)
        if m:
            annonces.setdefault(m["fichier"], []).extend(analyser(m["saut"]))
    return [(fichier, element, raison) for fichier, a in annonces.items() for element, raison in _fusionner(a)]


def complet(texte):
    return bool(_BILAN.search(texte)) and not _INTERRUPTION.search(texte)


def fichiers_joues(texte):
    """{fichier .pl : PASSED ou FAILED} d'après les lignes de pytest -v."""
    return {m["nom"] + ".pl": m["issue"] for m in _ISSUE.finditer(texte)}


def main(argv):
    if len(argv) not in (3, 4):
        sys.exit(__doc__)
    sortie, journaux = argv[1], [Path(j) for j in argv[2:]]
    textes, incomplets = [], []
    for n, j in enumerate(journaux, 1):
        textes.append(j.read_text(encoding="utf-8", errors="replace") if j.is_file() else "")
        if not j.is_file():
            incomplets.append(f"passe {n} : {j.name} absent")
        elif not complet(textes[-1]):
            incomplets.append(f"passe {n} : {j.name} sans bilan de pytest")
    premiere = lignes_de_saut(textes[0])
    seconde = lignes_de_saut(textes[1]) if len(textes) == 2 else []
    rejoues = fichiers_joues(textes[1]) if len(textes) == 2 and complet(textes[1]) else {}
    gardes = [s for s in premiere if s[0] not in rejoues]
    sauts = sorted([(f, "1", e, r) for f, e, r in gardes] + [(f, "2", e, r) for f, e, r in seconde])
    with open(sortie, "w", encoding="utf-8") as f:
        f.write("fichier\tpasse\telement\traison\n")
        for saut in sauts:
            f.write("\t".join(champ.replace("\t", " ") for champ in saut) + "\n")
    print(f"{len(sauts)} sauts nets, {len({s[0] for s in sauts})} fichiers (passe 1 seule : {len(premiere)}, dont "
          f"{len(premiere) - len(gardes)} écartés car leur fichier est rejoué ; passe 2 : {len(seconde)})")
    echecs = sorted(f for f, issue in rejoues.items() if issue == "FAILED")
    if echecs:
        print(f"En échec à la passe 2 (un groupe peut ne pas y avoir été joué) : {', '.join(echecs)}")
    if incomplets:
        print(f"LISTE INCOMPLÈTE : {' ; '.join(incomplets)}")
        sys.exit(1)


if __name__ == "__main__":
    main(sys.argv)
