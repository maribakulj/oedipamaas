"""Le job de nuit ne tient un commit pour testé que si ses tests ont tourné jusqu'au bout (.github/workflows/nuit.yml).

Les nuits sont simulées : le script du job « changement » est extrait du YAML et lancé avec un faux gh (qui sert les artefacts
d'un fichier, filtre --jq réel compris) ; chaque passe plunit lance outils/ci/passe_plunit.sh avec un faux python (code de sortie
et journal choisis). La condition « if: » du marqueur est vérifiée dans le texte du workflow et reproduite ici."""
import json
import os
import shutil
import subprocess
import textwrap
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parent.parent
WORKFLOW = (RACINE / ".github" / "workflows" / "nuit.yml").read_text(encoding="utf-8")
pytestmark = pytest.mark.skipif(shutil.which("bash") is None or shutil.which("jq") is None, reason="bash ou jq absent")

SHA = "a" * 40
BILAN = "=========== 6 failed, 172 passed, 86 warnings in 4561.84s (1:16:01) ============"
FAUX_GH = """#!/usr/bin/env bash
# gh api CHEMIN?name=N&... --jq FILTRE
[ -z "${API_EN_PANNE:-}" ] || { echo "gh: HTTP 503" >&2; exit 1; }
nom="${2#*name=}"; nom="${nom%%&*}"
jq --arg n "$nom" '{artifacts: [.[] | select(.name == $n)]}' "$ARTEFACTS" | jq -r "$4"
"""
FAUX_PYTHON = """#!/usr/bin/env bash
printf '%s\\n' "$SORTIE_PYTEST"
exit "$CODE_PYTEST"
"""


def script_de_l_etape(identifiant):
    """Le bloc « run: | » de l'étape « id: identifiant » du workflow."""
    apres = WORKFLOW.split(f"        id: {identifiant}\n", 1)[1].split("        run: |\n", 1)[1]
    bloc = []
    for ligne in apres.splitlines():
        if ligne and not ligne.startswith("          "):
            break
        bloc.append(ligne)
    return textwrap.dedent("\n".join(bloc))


@pytest.fixture
def nuit(tmp_path):
    outils = tmp_path / "bin"
    outils.mkdir()
    for nom, texte in (("gh", FAUX_GH), ("python", FAUX_PYTHON)):
        (outils / nom).write_text(texte, encoding="utf-8")
        (outils / nom).chmod(0o755)
    artefacts = tmp_path / "artefacts.json"
    artefacts.write_text("[]", encoding="utf-8")
    return Nuit(tmp_path, outils, artefacts)


class Nuit:
    def __init__(self, dossier, outils, artefacts):
        self.dossier, self.artefacts = dossier, artefacts
        self.env = {**os.environ, "PATH": f"{outils}{os.pathsep}{os.environ['PATH']}", "ARTEFACTS": str(artefacts),
                    "GITHUB_REPOSITORY": "org/depot", "GITHUB_SHA": SHA, "GITHUB_REF": "refs/heads/main", "FORCER": "false"}

    def _lancer(self, commande, **env):
        sortie = self.dossier / "github_output"
        sortie.write_text("", encoding="utf-8")
        r = subprocess.run(commande, capture_output=True, encoding="utf-8", cwd=RACINE,
                           env={**self.env, "GITHUB_OUTPUT": str(sortie), "GITHUB_STEP_SUMMARY": str(self.dossier / "resume"), **env})
        return r.returncode, sortie.read_text(encoding="utf-8").strip()

    def changement(self, **env):
        return self._lancer(["bash", "-e", "-c", script_de_l_etape("comparer")], **env)

    def passe(self, code, journal=BILAN):
        return self._lancer(["bash", "outils/ci/passe_plunit.sh", str(self.dossier / "plunit.log")],
                            CODE_PYTEST=str(code), SORTIE_PYTEST=journal)

    def marquer(self, branche="main", depot_de_tete=1, expire=False):
        liste = json.loads(self.artefacts.read_text(encoding="utf-8"))
        liste.append({"name": f"nuit-tests-joues-{SHA}", "expired": expire,
                      "workflow_run": {"head_branch": branche, "repository_id": 1, "head_repository_id": depot_de_tete}})
        self.artefacts.write_text(json.dumps(liste), encoding="utf-8")

    def jouer(self, *passes):
        """Les deux passes d'une nuit, puis le marqueur si la condition du workflow est remplie."""
        if [self.passe(*p)[1] for p in passes] == ["terminee=oui", "terminee=oui"]:
            self.marquer()


def test_la_condition_du_marqueur_exige_les_deux_passes():
    assert ("if: ${{ !cancelled() && steps.passe1.outputs.terminee == 'oui' && steps.passe2.outputs.terminee == 'oui' }}"
            in WORKFLOW)
    assert WORKFLOW.count("bash outils/ci/passe_plunit.sh ") == 2
    assert "name: nuit-tests-joues-${{ github.sha }}" in WORKFLOW


def test_premiere_nuit(nuit):
    assert nuit.changement() == (0, "executer=oui")


@pytest.mark.parametrize("passes", [
    pytest.param((), id="échec avant les tests"),
    pytest.param(((2,), (0,)), id="passe 1 interrompue"),
    pytest.param(((1,), (2,)), id="passe 2 interrompue"),
    pytest.param(((137, ""), (0,)), id="processus tué"),
    pytest.param(((1, "No module named pytest"), (0,)), id="pytest absent"),
    pytest.param(((5, "=== no tests ran in 0.1s ==="), (0,)), id="rien de collecté"),
    pytest.param(((0,),), id="passe 2 non jouée"),
])
def test_le_commit_non_teste_jusqu_au_bout_est_rejoue(nuit, passes):
    nuit.jouer(*passes)
    assert nuit.changement() == (0, "executer=oui")


@pytest.mark.parametrize("passes", [
    pytest.param(((1,), (0,)), id="tests rouges"),
    pytest.param(((0,), (0,)), id="tests verts"),
])
def test_le_commit_teste_jusqu_au_bout_ne_se_rejoue_pas(nuit, passes):
    nuit.jouer(*passes)
    assert nuit.changement() == (0, "executer=non")
    assert nuit.changement(FORCER="true") == (0, "executer=oui")
    assert nuit.changement(GITHUB_REF="refs/heads/autre") == (0, "executer=oui")


@pytest.mark.parametrize("code, journal, rendu", [(0, BILAN, 0), (1, BILAN, 1), (2, BILAN, 2), (0, "", 1), (137, "", 137)])
def test_une_passe_rend_le_code_de_pytest(nuit, code, journal, rendu):
    assert nuit.passe(code, journal)[0] == rendu


def test_une_api_muette_fait_echouer_le_job(nuit):
    nuit.marquer()
    code, sortie = nuit.changement(API_EN_PANNE="1")
    assert code != 0 and sortie == ""


@pytest.mark.parametrize("marqueur", [{"branche": "autre"}, {"depot_de_tete": 2}], ids=["autre branche", "dépôt fourche"])
def test_seuls_comptent_les_marqueurs_de_main(nuit, marqueur):
    nuit.marquer(**marqueur)
    assert nuit.changement() == (0, "executer=oui")


def test_un_marqueur_expire_ne_compte_pas(nuit):
    nuit.marquer(expire=True)
    assert nuit.changement() == (0, "executer=oui")
    nuit.marquer()                                     # à côté de l'expiré, un marqueur vivant compte
    assert nuit.changement() == (0, "executer=non")
