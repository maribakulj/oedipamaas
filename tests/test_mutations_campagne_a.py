"""Campagne A, lot A5 : tests des outils de mutation (tests/mutations/, tests/plunit/campagne_a/ksa_juge.pl). Aucune dépendance à /home/user/donnees.

  - chaque mutant de `mutants.py` s'applique exactement (l'ancien texte apparaît UNE fois, le fichier change) ;
  - le juge du noyau ne rend aucun écart sur le noyau du dépôt (les attendus d'A1 sont tenus) ;
  - un mutant du noyau (MN1 : INC-5 sans B5) est tué par CF-01 et CF-02 ; un mutant d'oracle (MO1) est tué par le juge d'O1 sur ces mêmes cas.
Pour appliquer un mutant sans toucher au dépôt : arbre de travail temporaire (mesurer.arbre)."""
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import pytest

DEPOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(DEPOT / "tests" / "mutations"))
import mesurer  # noqa: E402
import mutants as MU  # noqa: E402

pytestmark = pytest.mark.campagne_a
ENV = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8", PYTHONDONTWRITEBYTECODE="1")


@pytest.mark.parametrize("m", MU.MUTANTS, ids=lambda m: m["id"])
def test_chaque_mutant_s_applique_exactement(m):
    for rel, remplacements in m["fichiers"].items():
        texte = (DEPOT / rel).read_text(encoding="utf-8")
        for ancien, nouveau in remplacements:
            assert texte.count(ancien) == 1, f"{m['id']} : le texte à remplacer apparaît {texte.count(ancien)} fois dans {rel}"
            assert ancien != nouveau
            texte = texte.replace(ancien, nouveau)


def lire(p):
    return [json.loads(x) for x in Path(p).read_text(encoding="utf-8").splitlines() if x.strip()]


def juger(racine, sortie):
    p = subprocess.run(["swipl", "-g", "main", "-t", "halt", str(racine / "tests/plunit/campagne_a/ksa_juge.pl"), "--", "--sortie", str(sortie)],
                       capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=racine, timeout=600)
    assert p.returncode == 0, p.stderr[-1500:]
    return lire(sortie)


def test_le_noyau_du_depot_tient_les_attendus_d_a1(tmp_path):
    res = juger(DEPOT, tmp_path / "j.jsonl")
    assert [x["instance"] for x in res if x["verdict"] == "ko"] == []
    assert sum(x["verdict"] == "ok" for x in res) >= 150


def test_mn1_est_tue_par_cf_01_et_cf_02(tmp_path):
    mutant = next(m for m in MU.MUTANTS if m["id"] == "MN1")
    dossier = tmp_path / "mn1"
    for rel, remplacements in mutant["fichiers"].items():
        texte = (DEPOT / rel).read_text(encoding="utf-8")
        for ancien, nouveau in remplacements:
            texte = texte.replace(ancien, nouveau)
        (dossier / rel).parent.mkdir(parents=True, exist_ok=True)
        (dossier / rel).write_text(texte, encoding="utf-8")
    racine = mesurer.arbre(tmp_path / "arbre", dossier, list(mutant["fichiers"]))
    ko = {x["cas"] for x in juger(racine, tmp_path / "m.jsonl") if x["verdict"] == "ko"}
    assert {"cf_01", "cf_02"} <= ko


def test_mo1_est_tue_par_le_juge_d_o1(tmp_path):
    """Le mutant d'oracle MO1 (B5 désactivé) : le juge d'O1 sur l'original ne rend aucun écart, sur le mutant il en rend sur CF-01 et CF-02."""
    attendus = tmp_path / "attendus.jsonl"
    mesurer.attendus_de(DEPOT, attendus)
    instances = tmp_path / "instances.jsonl"
    p = subprocess.run(["swipl", "-g", "main", "-t", "halt", str(DEPOT / "tests/plunit/campagne_a/ksa_cli.pl"), "--", "exporter", "--ksa1", "--sortie", str(tmp_path / "ksa")],
                       capture_output=True, text=True, env=ENV, stdin=subprocess.DEVNULL, cwd=DEPOT, timeout=600)
    if p.returncode != 0:
        pytest.skip("export d'A2 indisponible : " + p.stderr[-300:])
    instances = tmp_path / "ksa" / "ksa1" / "instances.jsonl"
    code, err = mesurer.juge_o1(DEPOT, instances, attendus, tmp_path / "o.jsonl", DEPOT / "tests/oracle")
    assert code == 0, err
    assert [x["instance"] for x in lire(tmp_path / "o.jsonl") if x["verdict"] == "ko"] == []
    mutant = next(m for m in MU.MUTANTS if m["id"] == "MO1")
    copie = tmp_path / "oracle_mo1"
    copie.mkdir()
    for f in (DEPOT / "tests/oracle").glob("*.py"):
        (copie / f.name).write_text(f.read_text(encoding="utf-8"), encoding="utf-8")
    (rel,) = mutant["fichiers"]
    texte = (copie / Path(rel).name).read_text(encoding="utf-8")
    for ancien, nouveau in mutant["fichiers"][rel]:
        texte = texte.replace(ancien, nouveau)
    (copie / Path(rel).name).write_text(texte, encoding="utf-8")
    code, err = mesurer.juge_o1(DEPOT, instances, attendus, tmp_path / "om.jsonl", copie)
    assert code == 0, err
    ko = {x["cas"] for x in lire(tmp_path / "om.jsonl") if x["verdict"] == "ko"}
    assert {"cf_01", "cf_02"} <= ko
