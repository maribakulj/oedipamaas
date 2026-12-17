"""Campagne A, lot A5 : mesure les mutants (tests/mutations/mutants.py, appliqués par appliquer.py) contre les attendus figés d'A1 et l'oracle O1.

    python3 tests/mutations/mesurer.py [--mutants /home/user/donnees/campagne_a/KSA-2/mutants] [--id MN1,MO2,…] [--jobs 4] [--sans-pytest]

Pour chaque mutant, un ARBRE DE TRAVAIL temporaire (copie de `oedipamaas/`, de `tests/plunit/campagne_a/`, de `tests/plunit/donnees_campagne_a/` et de `tests/oracle/`)
reçoit la copie modifiée du fichier ; le dépôt n'est jamais touché. Le juge tourne dans l'arbre :
  MN (noyau)       tests/plunit/campagne_a/ksa_juge.pl : les instances de KSA-2 exécutées par le harnais d'A2, comparées aux attendus d'A1 ;
  MO (oracle O1)   tests/mutations/juge_o1.py (les mêmes instances et attendus, jugés par l'oracle muté) et la batterie tests/test_oracle_campagne_a3.py
                   (ORACLE04_REPERTOIRE = la copie de tests/oracle/) ;
  MC (constructeur) en attente de la couche C (lot A6) : la copie est seulement vérifiée (elle se charge) ; une mesure INDICATIVE sur les tests existants du
                   constructeur peut être demandée (--indicatif-mc), jamais comptée dans le score.
Un mutant est TUÉ s'il fait échouer au moins une instance qui réussissait sur l'original (verdict `ok` -> `ko`) ; un mutant qui ne se charge pas (erreur de syntaxe,
fichier absent) est `non_charge`, JAMAIS compté comme tué. Un mutant survivant est rapporté tel quel.

Sortie : <mutants>/resultats/<id>.json (par mutant), <mutants>/resultats/original_noyau.jsonl et original_o1.jsonl (le juge sur l'original, sans lequel aucun mutant n'est jugé)."""
import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

DEPOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
from mutants import MUTANTS  # noqa: E402

MUTANTS_DEFAUT = Path("/home/user/donnees/campagne_a/KSA-2/mutants")
INSTANCES_DEFAUT = Path("/home/user/donnees/campagne_a/KSA-2/ksa1/instances.jsonl")
ENV = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", PYTHONDONTWRITEBYTECODE="1")
COPIES = ["oedipamaas", "tests/plunit/campagne_a", "tests/plunit/donnees_campagne_a", "tests/oracle", "tests/mutations", "tests/test_oracle_campagne_a3.py"]


def arbre(base: Path, mutant: Path | None, fichiers: list) -> Path:
    """Un arbre de travail : copie du dépôt (les dossiers utiles) ; le mutant y remplace ses fichiers."""
    base.mkdir(parents=True, exist_ok=True)
    for rel in COPIES:
        src, dst = DEPOT / rel, base / rel
        dst.parent.mkdir(parents=True, exist_ok=True)
        if src.is_dir():
            shutil.copytree(src, dst, ignore=shutil.ignore_patterns("__pycache__", "*.qlf"))
        else:
            shutil.copy2(src, dst)
    for rel in fichiers:
        shutil.copy2(mutant / rel, base / rel)
    return base


def lire_jsonl(p: Path) -> list:
    return [json.loads(x) for x in p.read_text(encoding="utf-8").splitlines() if x.strip()]


def juge_noyau(racine: Path, sortie: Path, delai=1200) -> tuple:
    """(code, stderr) ; la sortie est un JSONL de verdicts."""
    cmd = ["swipl", "-g", "main", "-t", "halt", str(racine / "tests/plunit/campagne_a/ksa_juge.pl"), "--", "--sortie", str(sortie)]
    p = subprocess.run(cmd, capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, timeout=delai, cwd=racine)
    return p.returncode, p.stderr


def attendus_de(racine: Path, sortie: Path):
    cmd = ["swipl", "-g", "main", "-t", "halt", str(racine / "tests/plunit/campagne_a/ksa_juge.pl"), "--", "--attendus", str(sortie)]
    p = subprocess.run(cmd, capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, timeout=600, cwd=racine)
    if p.returncode != 0 or not sortie.exists():
        raise SystemExit(f"export des attendus impossible : {p.stderr[-1500:]}")


def juge_o1(racine: Path, instances: Path, attendus: Path, sortie: Path, rep_oracle: Path, delai=900) -> tuple:
    env = dict(ENV, ORACLE04_REPERTOIRE=str(rep_oracle))
    cmd = [sys.executable, "-I", str(racine / "tests/mutations/juge_o1.py"), "--instances", str(instances), "--attendus", str(attendus), "--sortie", str(sortie)]
    p = subprocess.run(cmd, capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL, timeout=delai, cwd=racine)
    return p.returncode, p.stderr


def pytest_o1(racine: Path, rep_oracle: Path, delai=1200) -> dict:
    env = dict(ENV, ORACLE04_REPERTOIRE=str(rep_oracle))
    cmd = [sys.executable, "-m", "pytest", "-q", "--tb=no", "-p", "no:cacheprovider", "-rf", str(racine / "tests/test_oracle_campagne_a3.py")]
    p = subprocess.run(cmd, capture_output=True, text=True, env=env, stdin=subprocess.DEVNULL, timeout=delai, cwd=racine)
    echecs = [ligne.split(" ", 2)[1].split("::")[-1] for ligne in p.stdout.splitlines() if ligne.startswith("FAILED ")]
    resume = [ligne for ligne in p.stdout.splitlines() if " passed" in ligne or " failed" in ligne or " error" in ligne]
    return {"code": p.returncode, "echecs": echecs, "resume": resume[-1] if resume else p.stdout[-300:]}


def comparer(original: list, mutant: list) -> dict:
    """Instances `ok` sur l'original et `ko` sur le mutant (les tueurs) ; constats du harnais en plus sur le mutant (voie différentielle)."""
    o = {x["instance"]: x for x in original}
    tueurs, diff = [], []
    for x in mutant:
        b = o.get(x["instance"])
        if b is None:
            continue
        if b["verdict"] == "ok" and x["verdict"] == "ko":
            tueurs.append({"instance": x["instance"], "cas": x["cas"], "raisons": x["raisons"][:3]})
        if x.get("differentiel", "[]") != b.get("differentiel", "[]"):
            diff.append({"instance": x["instance"], "cas": x["cas"], "differentiel": x.get("differentiel")})
    return {"tueurs": tueurs, "differentiel": diff}


def mesurer_noyau(m: dict, dossier: Path, original: list, tmp: Path, avec_mk: bool = True) -> dict:
    racine = arbre(tmp / "arbre", dossier, list(m["fichiers"]))
    sortie = tmp / "juge.jsonl"
    t0 = time.time()
    try:
        code, err = juge_noyau(racine, sortie)
    except subprocess.TimeoutExpired:
        return {"statut": "non_charge", "detail": "délai dépassé (processus entier)", "duree_s": round(time.time() - t0, 1)}
    if code != 0 or not sortie.exists():
        return {"statut": "non_charge", "detail": err[-1200:], "duree_s": round(time.time() - t0, 1)}
    res = lire_jsonl(sortie)
    c = comparer(original, res)
    erreurs_chargement = [ligne for ligne in err.splitlines() if "Syntax error" in ligne or "ERROR" in ligne.upper() and "Warning" not in ligne]
    st = "tue" if c["tueurs"] else "survivant"
    r = {"statut": st, "tueurs": c["tueurs"], "differentiel_harnais": c["differentiel"], "erreurs_stderr": erreurs_chargement[:5]}
    if avec_mk:
        r["mk_ksa1"] = mk_sur_arbre(racine, tmp)
    r["duree_s"] = round(time.time() - t0, 1)
    return r


def mk_sur_arbre(racine: Path, tmp: Path) -> dict:
    """Les mutations de K (ksa_mk.pl, instances de KSA-2) sur le noyau de l'arbre : comptes par verdict et par opérateur (voie de détection supplémentaire, non comptée au score)."""
    sortie = tmp / "mk.jsonl"
    cmd = ["swipl", "-g", "main", "-t", "halt", str(racine / "tests/plunit/campagne_a/ksa_mk.pl"), "--", "--ksa1", "--sortie", str(sortie)]
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=racine, timeout=1500)
    except subprocess.TimeoutExpired:
        return {"erreur": "délai dépassé"}
    if p.returncode != 0 or not sortie.exists():
        return {"erreur": p.stderr[-400:]}
    from collections import Counter
    c = Counter((x["op"], x["verdict"]) for x in lire_jsonl(sortie))
    return {"violations": sum(v for (o, k), v in c.items() if k == "violation"), "ecart_spec": sum(v for (o, k), v in c.items() if k == "ecart_spec"),
            "violations_par_operateur": {o: v for (o, k), v in sorted(c.items()) if k == "violation"}}


def mesurer_o1(m: dict, dossier: Path, original: list, tmp: Path, instances: Path, attendus: Path, avec_pytest: bool) -> dict:
    racine = arbre(tmp / "arbre", dossier, list(m["fichiers"]))
    rep = racine / "tests/oracle"
    sortie = tmp / "o1.jsonl"
    t0 = time.time()
    code, err = juge_o1(racine, instances, attendus, sortie, rep)
    if code != 0 or not sortie.exists():
        return {"statut": "non_charge", "detail": err[-1200:], "duree_s": round(time.time() - t0, 1)}
    c = comparer(original, lire_jsonl(sortie))
    out = {"tueurs": c["tueurs"]}
    py = pytest_o1(racine, rep) if avec_pytest else None
    if py is not None:
        out["pytest_oracle_a3"] = py
    tue = bool(c["tueurs"]) or (py is not None and bool(py["echecs"]))
    out.update(statut="tue" if tue else "survivant", duree_s=round(time.time() - t0, 1))
    return out


TESTS_CONSTRUCTEUR = ["test_tranche2.pl", "test_noms_propres.pl", "test_k_invariants.pl"]


def mesurer_mc(m: dict, dossier: Path, tmp: Path, indicatif: bool) -> dict:
    """Le constructeur muté se charge-t-il ? La mesure elle-même attend la couche C (lot A6) : statut `en_attente_A6`. Option --indicatif-mc : les tests EXISTANTS du constructeur
    (tests/plunit/test_tranche2.pl, test_noms_propres.pl, test_k_invariants.pl) rejoués sur la copie : information seulement, jamais comptée au score."""
    racine = arbre(tmp / "arbre", dossier, list(m["fichiers"]))
    cmd = ["swipl", "-g", "use_module('oedipamaas/k/construire')", "-t", "halt"]
    p = subprocess.run(cmd, capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=racine, timeout=300)
    charge = p.returncode == 0 and "Syntax error" not in p.stderr
    r = {"statut": "en_attente_A6" if charge else "non_charge", "raison": m["en_attente"], "se_charge": charge, "detail": "" if charge else p.stderr[-800:]}
    if indicatif and charge:
        for rel in ("tests/plunit", "tests/donnees_ci"):
            if (DEPOT / rel).exists():
                shutil.copytree(DEPOT / rel, racine / rel, ignore=shutil.ignore_patterns("__pycache__", "*.qlf"), dirs_exist_ok=True)
        ind = {}
        for t in TESTS_CONSTRUCTEUR:
            q = subprocess.run(["swipl", "-g", "run_tests", "-t", "halt", t], capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL,
                               cwd=racine / "tests/plunit", timeout=900)
            sortie = q.stdout + q.stderr
            fin = [x for x in sortie.splitlines() if "tests passed" in x or "test failed" in x or "tests failed" in x or "failed" in x.lower() and x.startswith("%")]
            ind[t] = {"code": q.returncode, "resume": fin[-1][:160] if fin else sortie[-160:]}
        r["tests_existants_indicatif"] = ind
        r["tue_par_tests_existants"] = any(v["code"] != 0 for v in ind.values())
    return r


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--mutants", default=str(MUTANTS_DEFAUT))
    ap.add_argument("--instances", default=str(INSTANCES_DEFAUT))
    ap.add_argument("--id")
    ap.add_argument("--jobs", type=int, default=3)
    ap.add_argument("--sans-pytest", action="store_true")
    ap.add_argument("--indicatif-mc", action="store_true", help="rejouer les tests existants du constructeur sur chaque mutant MC (information seulement)")
    ap.add_argument("--sans-mk", action="store_true", help="ne pas rejouer les mutations de K sur chaque mutant du noyau")
    a = ap.parse_args(argv)
    dossier = Path(a.mutants)
    resultats = dossier / "resultats"
    resultats.mkdir(parents=True, exist_ok=True)
    instances = Path(a.instances)
    if not instances.exists():
        raise SystemExit(f"instances absentes : {instances} (python3 -I … ksa_cli.pl exporter --sortie …/KSA-2 : voir FORMAT_EXPORT.md)")
    ids = set(a.id.split(",")) if a.id else None
    with tempfile.TemporaryDirectory(prefix="ksa_mutants_") as t:
        tmp = Path(t)
        # l'original : le juge du noyau et le juge d'O1 sur des arbres non modifiés
        r0 = arbre(tmp / "original", None, [])
        attendus = resultats / "attendus.jsonl"
        attendus_de(r0, attendus)
        s0 = resultats / "original_noyau.jsonl"
        code, err = juge_noyau(r0, s0)
        if code != 0:
            raise SystemExit(f"le juge du noyau échoue sur l'original : {err[-1500:]}")
        orig_noyau = lire_jsonl(s0)
        s1 = resultats / "original_o1.jsonl"
        code, err = juge_o1(r0, instances, attendus, s1, r0 / "tests/oracle")
        if code != 0:
            raise SystemExit(f"le juge d'O1 échoue sur l'original : {err[-1500:]}")
        orig_o1 = lire_jsonl(s1)
        py0 = pytest_o1(r0, r0 / "tests/oracle") if not a.sans_pytest else None
        ko0 = [x["instance"] for x in orig_noyau + orig_o1 if x["verdict"] == "ko"]
        print(f"original : noyau {sum(x['verdict'] == 'ok' for x in orig_noyau)} ok, O1 {sum(x['verdict'] == 'ok' for x in orig_o1)} ok, ko {ko0}, pytest {py0}", flush=True)
        if ko0 or (py0 and py0["echecs"]):
            raise SystemExit("l'original a des écarts : aucun mutant n'est jugé tant que l'original n'est pas conforme (escalade)")

        def un(m):
            d = dossier / m["id"]
            tmpm = tmp / f"m_{m['id']}"
            tmpm.mkdir()
            if m["famille"] in ("MN", "extra"):
                r = mesurer_noyau(m, d, orig_noyau, tmpm, not a.sans_mk)
            elif m["famille"] == "MO":
                r = mesurer_o1(m, d, orig_o1, tmpm, instances, attendus, not a.sans_pytest)
            else:
                r = mesurer_mc(m, d, tmpm, a.indicatif_mc)
            r = dict(id=m["id"], famille=m["famille"], description=m["description"], tueurs_spec=m["tueurs_spec"], **r)
            (resultats / f"{m['id']}.json").write_text(json.dumps(r, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
            shutil.rmtree(tmpm, ignore_errors=True)
            cas = sorted({x["cas"] for x in r.get("tueurs", [])})
            print(f"{m['id']:6s} {r['statut']:14s} {cas}", flush=True)
            return r

        todo = [m for m in MUTANTS if ids is None or m["id"] in ids]
        with ThreadPoolExecutor(max_workers=a.jobs) as ex:
            list(ex.map(un, todo))


if __name__ == "__main__":
    main()
