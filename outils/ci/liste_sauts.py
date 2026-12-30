"""La liste des tests plunit sautés, régénérée à chaque exécution à partir des avertissements SautPlunit de pytest.

tests/test_plunit.py remonte chaque saut (ligne PLUNIT-SAUT de tests/plunit_sauts.pl, ou « SAUTÉ » écrit par un fichier de tests)
en avertissement « SautPlunit: <fichier> : <saut> ». Ce script lit les journaux de pytest et écrit un TSV trié, sans doublon :
fichier, élément sauté (groupe ou test, quand le saut le nomme), raison. Aucune liste n'est tenue à la main : la liste est celle
de la dernière exécution, groupes à l'intérieur des fichiers compris.

Usage : python outils/ci/liste_sauts.py SORTIE.tsv JOURNAL.log [JOURNAL.log ...]
"""
import re
import sys

_SAUT = re.compile(r"SautPlunit: (?P<fichier>\S+\.pl) : (?P<saut>.*\S)")
_PLUNIT = re.compile(r"PLUNIT-SAUT (?P<element>\S+) : (?P<raison>.*)")
_ECRIT = re.compile(r"SAUTÉE?S? ?(?:\((?P<element>[^)]*)\))? ?:? ?(?P<raison>.*)")


def lignes_de_saut(texte):
    """Les sauts (fichier, élément, raison) d'un journal de pytest, dans l'ordre, sans doublon."""
    vus = {}
    for ligne in texte.splitlines():
        m = _SAUT.search(ligne)
        if not m:
            continue
        fichier, saut = m.group("fichier"), m.group("saut")
        p = _PLUNIT.match(saut)
        e = None if p else _ECRIT.search(saut)
        if p:
            element, raison = p.group("element"), p.group("raison")
        elif e and e.group("element"):
            element, raison = e.group("element"), e.group("raison") or saut
        else:
            element, raison = "", saut
        cle = (fichier, element, " ".join(raison.split()))
        vus.setdefault(cle, None)
    return list(vus)


def main(argv):
    if len(argv) < 3:
        sys.exit(__doc__)
    sortie, journaux = argv[1], argv[2:]
    sauts = []
    for j in journaux:
        with open(j, encoding="utf-8", errors="replace") as f:
            sauts.extend(lignes_de_saut(f.read()))
    sauts = sorted(set(sauts))
    with open(sortie, "w", encoding="utf-8") as f:
        f.write("fichier\telement\traison\n")
        for fichier, element, raison in sauts:
            f.write(f"{fichier}\t{element}\t{raison.replace(chr(9), ' ')}\n")
    print(f"{len(sauts)} sauts, {len({s[0] for s in sauts})} fichiers")


if __name__ == "__main__":
    main(sys.argv)
