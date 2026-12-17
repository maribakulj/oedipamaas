"""Campagne A, lot A5 : applique les mutants (tests/mutations/mutants.py) : écrit, pour chacun, une COPIE modifiée du ou des fichiers du dépôt, son diff, ses empreintes.

    python3 tests/mutations/appliquer.py [--dest /home/user/donnees/campagne_a/KSA-2/mutants] [--id MN1,MN2,…]

Sortie, par mutant : <dest>/<id>/<chemin du fichier dans le dépôt> (la copie modifiée), <dest>/<id>/diff.patch, <dest>/<id>/SHA256SUMS (original et muté),
<dest>/<id>/mutant.json. Aucun fichier du dépôt n'est modifié ; une destination dans le dépôt est refusée. Un remplacement dont l'ancien texte n'apparaît pas exactement
une fois est une erreur : jamais de repli."""
import argparse
import difflib
import hashlib
import json
import sys
from pathlib import Path

DEPOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from mutants import MUTANTS  # noqa: E402

DEST_DEFAUT = Path("/home/user/donnees/campagne_a/KSA-2/mutants")


def sha(t: bytes) -> str:
    return hashlib.sha256(t).hexdigest()


def appliquer(m: dict, dest: Path) -> dict:
    rep = dest / m["id"]
    rep.mkdir(parents=True, exist_ok=True)
    diffs, sommes, fichiers = [], [], []
    for rel, remplacements in m["fichiers"].items():
        src = DEPOT / rel
        orig = src.read_text(encoding="utf-8")
        nouveau = orig
        for i, (ancien, neuf) in enumerate(remplacements, 1):
            n = nouveau.count(ancien)
            if n != 1:
                raise SystemExit(f"{m['id']} : le remplacement {i} de {rel} apparaît {n} fois (une seule exigée)")
            nouveau = nouveau.replace(ancien, neuf)
        if nouveau == orig:
            raise SystemExit(f"{m['id']} : {rel} est inchangé")
        cible = rep / rel
        cible.parent.mkdir(parents=True, exist_ok=True)
        cible.write_text(nouveau, encoding="utf-8")
        diffs.extend(difflib.unified_diff(orig.splitlines(keepends=True), nouveau.splitlines(keepends=True), f"a/{rel}", f"b/{rel}"))
        sommes.append(f"{sha(orig.encode())}  original  {rel}")
        sommes.append(f"{sha(nouveau.encode())}  mute      {rel}")
        fichiers.append(rel)
    (rep / "diff.patch").write_text("".join(diffs), encoding="utf-8")
    (rep / "SHA256SUMS").write_text("\n".join(sommes) + "\n", encoding="utf-8")
    info = {k: m[k] for k in ("id", "famille", "description", "tueurs_spec", "en_attente")}
    info["fichiers"] = fichiers
    (rep / "mutant.json").write_text(json.dumps(info, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return info


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--dest", default=str(DEST_DEFAUT))
    ap.add_argument("--id")
    a = ap.parse_args(argv)
    dest = Path(a.dest).resolve()
    if dest == DEPOT or DEPOT in dest.parents:
        raise SystemExit(f"destination dans le dépôt refusée : {dest}")
    ids = set(a.id.split(",")) if a.id else None
    n = 0
    for m in MUTANTS:
        if ids is None or m["id"] in ids:
            appliquer(m, dest)
            n += 1
    print(f"{n} mutants écrits sous {dest}")


if __name__ == "__main__":
    main()
