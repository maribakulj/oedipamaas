"""Outils communs des tests des sauts plunit (tests/test_sauts_*.py). Rien n'est écrit dans l'arbre : les fichiers d'essai vont
dans tmp_path. Toute variable OEDIPAMAAS_* de l'appelant est retirée de l'environnement des sous-processus."""
import os
import re
import shutil
import subprocess
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parent.parent
RAPPORT = RACINE / "tests" / "plunit_sauts.pl"
GENERATEUR = RACINE / "outils" / "ci" / "liste_tests_sautes.pl"
TSV = RACINE / "outils" / "ci" / "tests_sautes.tsv"
REGLES = RACINE / "outils" / "ci" / "regles_sauts.pl"
GRAINE = int(os.environ.get("OEDIPAMAAS_GRAINE_SAUTS", "20270101"))
GRAINES = sorted({20270101, 7, GRAINE})

_LIGNE = re.compile(r"(PLUNIT-SAUT-HORS-CONTROLE|PLUNIT-ECHEC-SAUT|PLUNIT-SAUT|PLUNIT-ERREUR) (.*)")


def environnement(**plus):
    env = {k: v for k, v in os.environ.items() if not k.startswith("OEDIPAMAAS_")}
    env.update(LANG="C.UTF-8", LC_ALL="C.UTF-8")
    env.update({k: str(v) for k, v in plus.items()})
    return env


def exiger(base, **plus):
    return environnement(OEDIPAMAAS_EXIGER_DONNEES="1", OEDIPAMAAS_BASE=base, **plus)


def jouer(fichier, env, rapport=None, buts=("run_tests",), delai=600):
    """La commande de docs/TESTS_BASE_INTEGRALE.md, « Lancement »."""
    cmd = ["swipl", "-g", f"use_module('{rapport or RAPPORT}')", "-g", "installer_plunit_sauts"]
    for b in buts:
        cmd += ["-g", b]
    cmd += ["-t", "halt", str(fichier)]
    r = subprocess.run(cmd, capture_output=True, encoding="utf-8", errors="replace", env=env,
                       cwd=str(Path(fichier).parent), timeout=delai, stdin=subprocess.DEVNULL)
    return Sortie(r.returncode, r.stdout + "\n" + r.stderr)


class Sortie:
    def __init__(self, code, texte):
        self.code, self.texte = code, texte

    def lignes(self, genre):
        t = re.sub(r"\x1b\[[0-9;]*m", "", self.texte)
        return [m.group(2).strip() for l in t.splitlines() for m in [_LIGNE.search(l)] if m and m.group(1) == genre]

    def echecs(self):
        """{(fichier, élément): (condition, donnée manquante)} des lignes PLUNIT-ECHEC-SAUT (hors bilan)."""
        d = {}
        for l in self.lignes("PLUNIT-ECHEC-SAUT"):
            m = re.match(r"(\S+) (.+?) : condition (.*?) fausse ; donnée manquante : (.*)$", l)
            if m:
                d[(m[1], m[2])] = (m[3], m[4])
        return d

    def hors(self):
        d = {}
        for l in self.lignes("PLUNIT-SAUT-HORS-CONTROLE"):
            m = re.match(r"(\S+) (.+?) : (.*)$", l)
            assert m, l
            d[(m[1], m[2])] = m[3]
        return d

    def sauts(self):
        """Les éléments sautés, sous la forme « groupe » ou « groupe:test »."""
        res = []
        for l in self.lignes("PLUNIT-SAUT"):
            m = re.match(r"unit\((.+?)\) : condition ", l)
            if m:
                res.append(m[1])
                continue
            m = re.match(r"test\(([^,]+),([^,]+),\d+\) : condition ", l)
            assert m, l
            res.append(f"{m[1]}:{m[2]}")
        return res


# un fichier d'essai porte le nom d'un vrai fichier de tests : les règles sont par (fichier, condition)
def ecrire_essai(dossier, nom, corps):
    dossier = Path(dossier)
    dossier.mkdir(parents=True, exist_ok=True)
    f = dossier / nom
    f.write_text(":- encoding(utf8).\n:- use_module(library(plunit)).\n" + corps, encoding="utf-8")
    return f


def groupe(nom, condition, corps="test(x) :- true."):
    options = f", [condition({condition})]" if condition else ""
    return f":- begin_tests({nom}{options}).\n{corps}\n:- end_tests({nom}).\n"


SANS_SWIPL = pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
