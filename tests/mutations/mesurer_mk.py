"""Campagne A, lot A5 : mesure les MUTATIONS DE K (MK1 à MK11, SPEC_CAMPAGNE_A.md, § 5.1) sur le noyau du dépôt et sur O1.

    python3 tests/mutations/mesurer_mk.py [--sortie /home/user/donnees/campagne_a/KSA-1/mutants/resultats] [--n 100] [--graines 17120001,17120002]

  - noyau : tests/plunit/campagne_a/ksa_mk.pl sur les instances de KSA-1 (sans interrupteur ni politique) puis sur N cas générés par famille et par graine, dans les deux modes ;
  - O1    : tests/mutations/mk_o1.py (MK6 (ii) et (iv), MK4 : F26-P1) sur les mêmes instances, d'après les fichiers d'export d'A2 (KSA-1/ksa1/instances.jsonl et KSA-1/generes/).
Variables d'environnement : OEDIPAMAAS_KSA_GRAINES (liste de graines de générateur, défaut 17120001) et OEDIPAMAAS_KSA_MK_GRAINE (graine des permutations de MK8, défaut 20261217) :
une graine variable est reproductible en la donnant. Sortie : mk_ksa1.jsonl, mk_generes_<graine>.jsonl, mk_o1_ksa1.jsonl, mk_o1_generes_<graine>.jsonl."""
import argparse
import os
import subprocess
import sys
from pathlib import Path

DEPOT = Path(__file__).resolve().parents[2]
ENV = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", PYTHONDONTWRITEBYTECODE="1")
KSA = Path("/home/user/donnees/campagne_a/KSA-1")
FAMILLES = ["f1", "f2", "f3", "f4", "f5", "f6", "f7", "f8", "f9", "f10"]


def noyau(args, sortie):
    cmd = ["swipl", "-g", "main", "-t", "halt", str(DEPOT / "tests/plunit/campagne_a/ksa_mk.pl"), "--", *args, "--sortie", str(sortie)]
    p = subprocess.run(cmd, capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=DEPOT)
    if p.returncode != 0:
        raise SystemExit(f"ksa_mk.pl a échoué : {p.stderr[-1500:]}")


def o1(instances, sortie):
    p = subprocess.run([sys.executable, "-I", str(DEPOT / "tests/mutations/mk_o1.py"), "--instances", str(instances), "--sortie", str(sortie)],
                       capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=DEPOT)
    if p.returncode != 0:
        raise SystemExit(f"mk_o1.py a échoué : {p.stderr[-1500:]}")
    print(p.stderr.strip(), flush=True)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--sortie", default=str(KSA / "mutants" / "resultats"))
    ap.add_argument("--n", type=int, default=100)
    ap.add_argument("--graines", default=os.environ.get("OEDIPAMAAS_KSA_GRAINES", "17120001"))
    a = ap.parse_args(argv)
    out = Path(a.sortie)
    out.mkdir(parents=True, exist_ok=True)
    noyau(["--ksa1"], out / "mk_ksa1.jsonl")
    o1(KSA / "ksa1" / "instances.jsonl", out / "mk_o1_ksa1.jsonl")
    for g in a.graines.split(","):
        noyau(["--generes", "--n", str(a.n), "--graines", g], out / f"mk_generes_{g}.jsonl")
        # les n premiers cas de chaque famille, deux instances (deux modes) par cas, dans l'export d'A2
        lignes = []
        for f in FAMILLES:
            fichier = KSA / "generes" / f"{f}_{g}.jsonl"
            if fichier.exists():
                with open(fichier, encoding="utf-8") as h:
                    lignes += [x for _, x in zip(range(2 * a.n), h)]
        tmp = out / f"_instances_generes_{g}.jsonl"
        tmp.write_text("".join(lignes), encoding="utf-8")
        o1(tmp, out / f"mk_o1_generes_{g}.jsonl")
        tmp.unlink()


if __name__ == "__main__":
    main()
