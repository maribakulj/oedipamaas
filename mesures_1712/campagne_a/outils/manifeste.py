"""Campagne A, lot A7 : le manifeste des mesures (SPEC_CAMPAGNE_A.md, § 3.3) : version KSA, SHA-256 de chaque fichier de cas, du générateur, des oracles, de la configuration de la
couche C, des outils de mesure et des sorties brutes ; HEAD du dépôt ; versions de SWI-Prolog et de Python ; graines.

    python3 -I manifeste.py [--depot /tmp/wt-ca] [--dossier /home/user/donnees/mesures/campagne_a_1712]"""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path


def sha(p: Path):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for b in iter(lambda: f.read(1 << 20), b""):
            h.update(b)
    return h.hexdigest()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--depot", default="/tmp/wt-ca")
    ap.add_argument("--dossier", default="/home/user/donnees/mesures/campagne_a_1712")
    a = ap.parse_args()
    d, dep = Path(a.dossier), Path(a.depot)
    ksa = Path("/home/user/donnees/campagne_a/KSA-2")
    git = lambda *x: subprocess.run(["git", "-C", str(dep), *x], capture_output=True, text=True).stdout.strip()
    man = {"jeu": "KSA-2", "date_mesure": "2026-12-17", "depot": str(dep), "head": git("rev-parse", "HEAD"), "branche": git("rev-parse", "--abbrev-ref", "HEAD"),
           "arbre_modifie": bool(git("status", "--porcelain")),
           "swipl": subprocess.run(["swipl", "--version"], capture_output=True, text=True).stdout.strip(), "python": sys.version.split()[0],
           "graines": [17120001, 17120002, 17120003], "variables_d_environnement": "LC_ALL=C.UTF-8",
           "export_ksa2": json.loads((ksa / "manifeste.json").read_text())["fichiers_exportes"]}
    groupes = {
        "cas_et_attendus": ["tests/plunit/donnees_campagne_a/ksa_cas.pl"],
        "generateurs_harnais_export": [f"tests/plunit/campagne_a/{n}" for n in sorted(x.name for x in (dep / "tests/plunit/campagne_a").glob("*.pl"))],
        "oracles": ["tests/oracle/oracle_noyau.py", "tests/oracle/oracle_noyau_04.py", "tests/oracle/oracle_monde_t2.py"],
        "mutations": [f"tests/mutations/{n}" for n in sorted(x.name for x in (dep / "tests/mutations").glob("*.py"))] + ["tests/mutations/cas_proposes.pl"],
        "couche_c": [f"oedipamaas/k/configs/{n}" for n in sorted(x.name for x in (dep / "oedipamaas/k/configs").glob("*synthetique_a*.pl"))]
        + ["oedipamaas/k/compiler.pl", "oedipamaas/k/construire.pl", "oedipamaas/k/qualifier.pl", "tests/plunit/test_campagne_a_couche_c.pl"],
        "noyau": [f"oedipamaas/socle/{n}" for n in ("satisfaction.pl", "satisfaction_reference.pl", "verificateur.pl", "sortie_noyau.pl", "codage.pl", "preference.pl")],
    }
    man["fichiers_du_depot"] = {g: {f: sha(dep / f) for f in fs if (dep / f).exists()} for g, fs in groupes.items()}
    anc = Path("/home/user/donnees/mesures/f26_f2_1712/outils")
    man["outils_anterieurs_reutilises"] = {n: sha(anc / n) for n in ("hook_f26.pl", "f2_conflits.pl", "controle_positif_f26.pl")}
    man["outils_a7"] = {p.name: sha(p) for p in sorted((d / "outils").iterdir()) if p.is_file()}
    man["mutants"] = {p.name: sha(p / "SHA256SUMS") for p in sorted((ksa / "mutants").iterdir()) if p.is_dir() and (p / "SHA256SUMS").exists() and p.name != "resultats"}
    (d / "MANIFESTE.json").write_text(json.dumps(man, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    # SHA256SUMS de tout le dossier (hors lui-même)
    lignes = []
    for p in sorted(d.rglob("*")):
        if p.is_file() and p.name != "SHA256SUMS" and "__pycache__" not in p.parts:
            lignes.append(f"{sha(p)}  {p.relative_to(d)}")
    (d / "SHA256SUMS").write_text("\n".join(lignes) + "\n", encoding="utf-8")
    print(len(lignes), "fichiers empreints")


main()
