"""Les ÉCHECS de outils/ci/construire_base_ci.sh et de outils/campagne_integrale.sh quand les liens morphosémantiques de Princeton manquent
(décision L3-29 : le fichier est téléchargé par la CI, empreinte contrôlée ; jamais de repli vers `--sans-morphosemantique`).

Ce test ne demande NI le vrai fichier, NI UDPipe, NI swipl : il tourne dans le job `tests` de la CI. Le script de la base échoue AVANT toute
compilation (aucun fichier de la base n'est écrit), c'est ce que ces tests fixent :
  - variable OEDIPAMAAS_MORPHOSEM_XLS absente ou vide ;
  - variable SHA_MORPHOSEM absente ou vide ;
  - fichier absent ;
  - fichier d'une autre empreinte (un faux fichier de quelques octets : l'empreinte attendue est volontairement celle d'un autre contenu).
Chaque échec : code de sortie non nul, message qui dit le manque, aucune base produite, et le message dit qu'il n'y a pas de repli.
La campagne intégrale (le prérequis du fichier, code 2) est jouée sur un dossier de données vide : elle s'arrête au contrôle des prérequis.

Les valeurs attendues viennent de la décision L3-29 (docs/INSTALLATION.md, « La CI et les extraits redistribuables »), pas d'une sortie."""
import hashlib
import os
import re
import shutil
import subprocess
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
SCRIPT = RACINE / "outils" / "ci" / "construire_base_ci.sh"
CAMPAGNE = RACINE / "outils" / "campagne_integrale.sh"
WORKFLOW = RACINE / ".github" / "workflows" / "tests.yml"

pytestmark = pytest.mark.skipif(shutil.which("bash") is None, reason="bash absent")


def env_de_base(**en_plus):
    """L'environnement du script : UDPipe factice (le script exige seulement que les deux variables soient posées), sans les variables des liens."""
    e = {k: v for k, v in os.environ.items()
         if k not in ("OEDIPAMAAS_MORPHOSEM_XLS", "SHA_MORPHOSEM", "OEDIPAMAAS_BASE", "OEDIPAMAAS_CI_BASE")}
    e.update({"OEDIPAMAAS_UDPIPE": "/bin/true", "OEDIPAMAAS_MODELES": "/nonexistent", "LANG": "C.UTF-8", "LC_ALL": "C.UTF-8"})
    e.update(en_plus)
    return e


def lancer_base(tmp_path, **en_plus):
    base = tmp_path / "base"
    p = subprocess.run(["bash", str(SCRIPT), str(base)], capture_output=True, text=True, env=env_de_base(**en_plus), cwd=RACINE, timeout=60)
    return p, base


def rien_compile(base):
    """Aucune compilation n'a eu lieu : le dossier de la base est absent ou vide."""
    assert not base.exists() or not any(base.iterdir()), sorted(x.name for x in base.iterdir())


def test_variable_du_fichier_absente(tmp_path):
    p, base = lancer_base(tmp_path, SHA_MORPHOSEM="0" * 64)
    assert p.returncode != 0
    assert "OEDIPAMAAS_MORPHOSEM_XLS" in p.stderr and "sans repli" in p.stderr, p.stderr
    rien_compile(base)


def test_variable_du_fichier_vide(tmp_path):
    p, base = lancer_base(tmp_path, OEDIPAMAAS_MORPHOSEM_XLS="", SHA_MORPHOSEM="0" * 64)
    assert p.returncode != 0 and "OEDIPAMAAS_MORPHOSEM_XLS" in p.stderr, p.stderr
    rien_compile(base)


def test_variable_de_l_empreinte_absente(tmp_path):
    fichier = tmp_path / "morphosemantic-links.xls"
    fichier.write_bytes(b"pas un vrai fichier")
    p, base = lancer_base(tmp_path, OEDIPAMAAS_MORPHOSEM_XLS=str(fichier))
    assert p.returncode != 0 and "SHA_MORPHOSEM" in p.stderr, p.stderr
    rien_compile(base)


def test_variable_de_l_empreinte_vide(tmp_path):
    fichier = tmp_path / "morphosemantic-links.xls"
    fichier.write_bytes(b"pas un vrai fichier")
    p, base = lancer_base(tmp_path, OEDIPAMAAS_MORPHOSEM_XLS=str(fichier), SHA_MORPHOSEM="")
    assert p.returncode != 0 and "SHA_MORPHOSEM" in p.stderr, p.stderr
    rien_compile(base)


def test_fichier_absent(tmp_path):
    absent = tmp_path / "n_existe_pas" / "morphosemantic-links.xls"
    p, base = lancer_base(tmp_path, OEDIPAMAAS_MORPHOSEM_XLS=str(absent), SHA_MORPHOSEM="0" * 64)
    assert p.returncode != 0
    assert "absent" in p.stderr and str(absent) in p.stderr and "pas de repli" in p.stderr, p.stderr
    rien_compile(base)


def test_empreinte_differente(tmp_path):
    fichier = tmp_path / "morphosemantic-links.xls"
    fichier.write_bytes(b"pas le fichier de Princeton")
    effective = hashlib.sha256(fichier.read_bytes()).hexdigest()
    attendue = hashlib.sha256(b"un autre contenu").hexdigest()
    p, base = lancer_base(tmp_path, OEDIPAMAAS_MORPHOSEM_XLS=str(fichier), SHA_MORPHOSEM=attendue)
    assert p.returncode != 0
    assert "empreinte" in p.stderr and attendue in p.stderr and effective in p.stderr and "pas de repli" in p.stderr, p.stderr
    # le script a échoué au contrôle, avant la compilation : aucune ressource compilée dans la base
    assert not (base / "ressources.pl").exists() and not (base / "iconclass.pl").exists()


def test_le_script_n_emploie_pas_le_repli():
    """Régression : la CI ne compile plus `--sans-morphosemantique` (une ligne de commande ; les commentaires peuvent le nommer)."""
    lignes = [l for l in SCRIPT.read_text(encoding="utf-8").splitlines() if not l.lstrip().startswith("#")]
    for l in lignes:
        if "compiler_ressources" in l:
            assert "--sans-morphosemantique" not in l.split("#", 1)[0], l


def sha_du_workflow():
    m = re.search(r"^  SHA_MORPHOSEM: *([0-9a-f]{64})\b", WORKFLOW.read_text(encoding="utf-8"), re.M)
    assert m, "SHA_MORPHOSEM introuvable dans le workflow"
    return m.group(1)


def lancer_campagne(tmp_path, donnees, **en_plus):
    e = env_de_base(OEDIPAMAAS_DONNEES=str(donnees), **en_plus)
    for k in ("OEDIPAMAAS_UDPIPE", "OEDIPAMAAS_MODELES"):           # la campagne pose ses propres valeurs
        e.pop(k, None)
    for k in [k for k in e if k.startswith("OEDIPAMAAS_") and ("SAUT" in k or "SKIP" in k)]:
        e.pop(k)
    return subprocess.run(["bash", str(CAMPAGNE), str(tmp_path / "journaux")], capture_output=True, text=True, env=e, cwd=RACINE, timeout=120)


def test_campagne_sans_le_fichier_des_liens_s_arrete_au_controle_des_prerequis(tmp_path):
    donnees = tmp_path / "donnees"
    donnees.mkdir()
    p = lancer_campagne(tmp_path, donnees)
    assert p.returncode == 2, (p.returncode, p.stderr)
    assert "prérequis manquants" in p.stderr and "morphosemantic-links.xls" in p.stderr, p.stderr
    assert not (tmp_path / "journaux").exists()          # aucun test n'a été lancé, aucun journal écrit


def test_campagne_avec_un_fichier_d_une_autre_empreinte_s_arrete(tmp_path):
    donnees = tmp_path / "donnees"
    donnees.mkdir()
    faux = tmp_path / "morphosemantic-links.xls"
    faux.write_bytes(b"pas le fichier de Princeton")
    p = lancer_campagne(tmp_path, donnees, OEDIPAMAAS_MORPHOSEM_XLS=str(faux))
    assert p.returncode == 2, (p.returncode, p.stderr)
    assert str(faux) in p.stderr and "empreinte SHA-256 différente" in p.stderr and sha_du_workflow() in p.stderr, p.stderr


def test_campagne_ne_laisse_pas_surcharger_l_empreinte(tmp_path):
    """L'empreinte attendue a une source, le workflow : une SHA_MORPHOSEM de l'environnement ne la remplace pas."""
    donnees = tmp_path / "donnees"
    donnees.mkdir()
    faux = tmp_path / "morphosemantic-links.xls"
    faux.write_bytes(b"pas le fichier de Princeton")
    p = lancer_campagne(tmp_path, donnees, OEDIPAMAAS_MORPHOSEM_XLS=str(faux), SHA_MORPHOSEM=hashlib.sha256(faux.read_bytes()).hexdigest())
    assert p.returncode == 2 and "empreinte SHA-256 différente" in p.stderr, (p.returncode, p.stderr)
