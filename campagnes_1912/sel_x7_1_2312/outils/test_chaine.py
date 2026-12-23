"""La chaîne classer_pilote.pl -> evaluer_x7_1.py (diagnostic X7.1, § 6 : formats compatibles), hors dépôt comme le
classeur. Le test et ses aides viennent de tests/sel/test_evaluer_x7_1.py du dépôt, donné par la variable obligatoire
OEDIPAMAAS_DEPOT ; le classeur est le fichier voisin.

    OEDIPAMAAS_DEPOT=DIR python3 -m pytest -q -p no:cacheprovider test_chaine.py
"""

import importlib.util
import os
import shutil
import subprocess
import sys
from pathlib import Path

import pytest

if not os.environ.get("OEDIPAMAAS_DEPOT"):
    raise RuntimeError("la variable d'environnement OEDIPAMAAS_DEPOT (racine du dépôt) est obligatoire")
RACINE = Path(os.environ["OEDIPAMAAS_DEPOT"]).resolve(strict=True)
CLASSEUR = Path(__file__).resolve().parent / "classer_pilote.pl"

sys.dont_write_bytecode = True          # ni le dossier de campagne ni le dépôt ne reçoivent de .pyc
_spec = importlib.util.spec_from_file_location("test_evaluer_x7_1_du_depot",
                                               RACINE / "tests" / "sel" / "test_evaluer_x7_1.py")
_depot = importlib.util.module_from_spec(_spec)
sys.modules[_spec.name] = _depot        # requis par les dataclasses du module
_spec.loader.exec_module(_depot)
ATTENDU_FR, CODE_CATEGORIE = _depot.ATTENDU_FR, _depot.CODE_CATEGORIE
ecrire_campagne, groupes_de, jeu_principal = _depot.ecrire_campagne, _depot.groupes_de, _depot.jeu_principal
lignes_classements, lire, mesurer = _depot.lignes_classements, _depot.lire, _depot.mesurer
quadruplet, reussir, tsv = _depot.quadruplet, _depot.reussir, _depot.tsv


@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
def test_chaine_classer_pilote_puis_mesurer(tmp_path):
    """Base d'index jouet (§ 7.7 de POLITIQUE_PREFERENCE.md), classement par l'outil Prolog, mesure par l'évaluateur."""
    occs = jeu_principal()
    base = tmp_path / "base"
    base.mkdir()
    # un lemme par occurrence, en minuscules (l'index porte le mot sous la forme du constructeur de K, § 7.7)
    lemme = lambda o: (o.lemme + o.id).lower()
    faits = ["rang_sens(%s, %s, %s, %d, %d, %s)." % (o.langue, CODE_CATEGORIE[o.categorie], lemme(o),
                                                      s.noeud, s.rang, "lemme" if o.langue == "en" else "trad(t)")
             for o in occs for _, s in o.paires() if s.rang is not None]
    (base / "rangs_sens.pl").write_text(
        ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).\n:- encoding(utf8).\n"
        "index_rangs(definition(1), parametres([casse(exacte)]), ressources([]), "
        "convention_noeuds(wn30_pos_offset), couverture([])).\n" + "\n".join(faits) + "\n", encoding="utf-8")
    signature = (
        "empreinte_code:racine_du_depot(R), Rel = 'oedipamaas/socle/preference.pl', directory_file_path(R, Rel, F), "
        "empreinte_code:sha256_fichier(F, S), "
        f"empreinte_code:ecrire_empreinte_produit('{base}', rangs_sens, R, [Rel-S], [], [])")
    s = subprocess.run(["swipl", "-g", signature, "-t", "halt", str(RACINE / "oedipamaas/socle/empreinte_code.pl")],
                       capture_output=True, text=True, env={**os.environ, "LANG": "C.UTF-8"})
    assert s.returncode == 0 and (base / "rangs_sens.code.empreinte").exists(), s.stderr
    cle = tsv(tmp_path / "cle.tsv", ["occurrence", "sens", "langue", "cat", "lemme", "noeud_k", "fondement"],
              [{"occurrence": o.id, "sens": sid, "langue": o.langue, "cat": CODE_CATEGORIE[o.categorie],
                "lemme": lemme(o), "noeud_k": s.noeud, "fondement": "attestee" if s.fond == 0 else "postulat"}
               for o in occs for sid, s in o.paires()])
    sortie = tmp_path / "classements" / "classements.tsv"
    c = subprocess.run(["swipl", str(CLASSEUR), f"--depot={RACINE}", f"--base={base}", f"--sortie={sortie}", str(cle)],
                       capture_output=True, text=True, env={**os.environ, "LANG": "C.UTF-8"})
    assert c.returncode == 0, c.stderr
    _, produites = lire(sortie)
    assert {(l["sens"], l["cle_b2"], l["rang_b2"], l["rang_b2f"], l["rang_b3"]) for l in produites} == {
        (l["sens"], l["cle_b2"], str(l["rang_b2"]), str(l["rang_b2f"]), str(l["rang_b3"]))
        for l in lignes_classements(occs)}
    ecrire_campagne(tmp_path, occs)
    reussir("reference", "--campagne", tmp_path / "annotations", tmp_path / "arbitrage", "--sortie", tmp_path / "ref")
    r = mesurer(tmp_path / "mesure", tmp_path / "ref" / "reference_dev.tsv", sortie)
    g = groupes_de(r, "fr")[("ensemble", "ensemble")]
    for politique, attendu in ATTENDU_FR[("ensemble", "ensemble")].items():
        assert quadruplet(g, politique) == attendu, politique
