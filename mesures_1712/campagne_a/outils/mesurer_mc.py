"""Campagne A, lot A7 : le rejeu des mutants du constructeur MC1 à MC5 contre la couche C (SPEC_CAMPAGNE_A.md, § 5.3), maintenant que la couche C existe (lot A6).

    python3 -I mesurer_mc.py [--depot /tmp/wt-ca] [--mutants /home/user/donnees/campagne_a/KSA-2/mutants] [--sortie FICHIER.json]

Pour chaque mutant, un arbre de travail temporaire (copie de oedipamaas/, tests/plunit/, tests/donnees_ci/) reçoit la copie modifiée du fichier du constructeur ; le dépôt n'est
jamais touché. Le juge est tests/plunit/test_campagne_a_couche_c.pl (attendus d'A1 : comptes, fondements AFF-4, usage tests AFF-5, INV-X2, contrôle croisé I/C), exécuté dans
l'arbre. Un mutant est TUÉ s'il fait échouer au moins un test que l'original réussit ; un mutant qui ne se charge pas est `non_charge`, jamais compté tué. Les tests qui échouent
sont rapportés tels quels ; rien n'est ajusté."""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ENV = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", PYTHONDONTWRITEBYTECODE="1")


def arbre(depot: Path, base: Path, mutant: Path | None, fichiers):
    for rel in ("oedipamaas", "tests/plunit", "tests/donnees_ci"):
        shutil.copytree(depot / rel, base / rel, ignore=shutil.ignore_patterns("__pycache__", "*.qlf"))
    for rel in fichiers:
        shutil.copy2(mutant / rel, base / rel)


def jouer(racine: Path, delai=1500):
    p = subprocess.run(["swipl", "-g", "run_tests", "-t", "halt", "test_campagne_a_couche_c.pl"], capture_output=True, text=True, env=ENV,
                       stdin=subprocess.DEVNULL, cwd=racine / "tests/plunit", timeout=delai)
    sortie = p.stdout + p.stderr
    echecs = sorted(set(re.findall(r"test ksa_couche_c:(\S+?)(?: \(.*?\))?: (?:failed|received error)", sortie)))
    setup = re.findall(r"error in setup: (.*)", sortie)
    passes = re.findall(r"(\d+) tests? passed|All (\d+) \(\+\d+ sub-tests\) tests passed", sortie)
    fin = [x for x in sortie.splitlines() if x.startswith("% ") and ("passed" in x or "failed" in x) and "tests" in x]
    return {"code": p.returncode, "echecs": echecs, "setup": setup, "resume": fin[-1][:200] if fin else sortie[-300:], "extrait": sortie[-3000:]}


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--depot", default="/tmp/wt-ca")
    ap.add_argument("--mutants", default="/home/user/donnees/campagne_a/KSA-2/mutants")
    ap.add_argument("--sortie", required=True)
    a = ap.parse_args(argv)
    depot, mut = Path(a.depot), Path(a.mutants)
    sys.path.insert(0, str(depot / "tests/mutations"))
    from mutants import MUTANTS
    res = {}
    with tempfile.TemporaryDirectory(prefix="ksa_mc_") as t:
        t = Path(t)
        arbre(depot, t / "orig", None, [])
        o = jouer(t / "orig")
        res["original"] = {k: o[k] for k in ("code", "echecs", "resume")}
        print("original", res["original"], flush=True)
        if o["code"] != 0:
            raise SystemExit("l'original échoue : aucun mutant n'est jugé (escalade)")
        for m in MUTANTS:
            if m["famille"] != "MC":
                continue
            r = t / m["id"]
            arbre(depot, r, mut / m["id"], list(m["fichiers"]))
            chg = subprocess.run(["swipl", "-g", "use_module('oedipamaas/k/construire')", "-t", "halt"], capture_output=True, text=True, env=ENV,
                                 stdin=subprocess.DEVNULL, cwd=r, timeout=300)
            if chg.returncode != 0 or "Syntax error" in chg.stderr:
                res[m["id"]] = {"statut": "non_charge", "detail": chg.stderr[-600:]}
                continue
            j = jouer(r)
            res[m["id"]] = {"statut": "tue" if j["code"] != 0 else "survivant", "code": j["code"], "echecs": j["echecs"], "setup": j["setup"], "resume": j["resume"],
                            "tueurs_spec": m["tueurs_spec"], "description": m["description"], "extrait_fin": j["extrait"][-1200:] if j["code"] != 0 else ""}
            print(m["id"], res[m["id"]]["statut"], res[m["id"]]["echecs"], res[m["id"]]["resume"], flush=True)
    Path(a.sortie).write_text(json.dumps(res, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
