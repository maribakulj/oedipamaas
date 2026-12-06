"""Les extraits redistribuables de tests/donnees_ci/ : intégrité, taille, licences, absences.

Ce test ne lit AUCUNE ressource intégrale : il contrôle ce qui est dans le dépôt contre MANIFESTE.json, et ce que
`outils/ci/extraire_donnees_ci.py` y a écrit. La reproduction de l'extraction (`--verifier`, qui relit les ressources
intégrales) fait partie de la campagne intégrale (outils/campagne_integrale.sh), pas de la CI.

Règles vérifiées (inventaire des licences du 29/11, § 3) :
  - au total moins de 2 Mo ;
  - chaque extrait a son dossier, et son LICENCES.md qui dit sa licence ; le dépôt est sous MIT, les extraits gardent la leur ;
  - WordNet : la notice de Princeton accompagne les copies (LICENSE, et l'en-tête des fichiers de dict/) ;
  - WOLF : la licence CeCILL-C est jointe ;
  - ne sont PAS redistribués : WoNeF (litige), les listes d'autorités de Joconde (litige), le fichier morphosémantique de
    Princeton (non vérifié), les modèles d'UDPipe (CC BY-NC-SA 4.0) ;
  - les empreintes déclarées par oedipamaas/k/configs/ci.pl sont celles des extraits."""
import hashlib
import json
import re
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
DONNEES = RACINE / "tests" / "donnees_ci"
MANIFESTE = DONNEES / "MANIFESTE.json"
# ce qui est dans le dossier sans venir de l'extraction : écrit à la main (licences) ou entrée du script (textes)
ECRIT_A_LA_MAIN = {"LICENCES.md", "MANIFESTE.json", "textes/descriptions.jsonl", "textes/LICENCES.md"}
DOSSIERS = ["iconclass", "wordnet", "wolf", "dbnary", "aat", "textes"]


def manifeste():
    return json.loads(MANIFESTE.read_text(encoding="utf-8"))


def fichiers_du_dossier():
    return {str(p.relative_to(DONNEES)) for p in DONNEES.rglob("*") if p.is_file()}


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def test_les_extraits_sont_ceux_du_manifeste():
    m = manifeste()
    extraits = m["extraits"]
    assert extraits, "le manifeste ne liste aucun extrait"
    for rel, info in extraits.items():
        f = DONNEES / rel
        assert f.is_file(), f"extrait manquant : {rel}"
        assert f.stat().st_size == info["octets"], rel
        assert sha(f) == info["sha256"], f"{rel} ne correspond plus au manifeste (relancer outils/ci/extraire_donnees_ci.py)"
    en_trop = fichiers_du_dossier() - set(extraits) - ECRIT_A_LA_MAIN - {f"{d}/LICENCES.md" for d in DOSSIERS}
    assert not en_trop, f"fichiers hors manifeste : {sorted(en_trop)}"


def test_au_total_moins_de_2_mo():
    total = sum((DONNEES / f).stat().st_size for f in fichiers_du_dossier())
    assert total < 2_000_000, f"{total} octets"
    assert manifeste()["octets_total"] <= total


@pytest.mark.parametrize("dossier", DOSSIERS)
def test_chaque_extrait_dit_sa_licence(dossier):
    f = DONNEES / dossier / "LICENCES.md"
    assert f.is_file(), f"{dossier}/LICENCES.md manquant"
    t = f.read_text(encoding="utf-8")
    attendu = {"iconclass": "CC0", "wordnet": "Princeton", "wolf": "CeCILL-C", "dbnary": "CC BY-SA 4.0", "aat": "ODC-By",
               "textes": "CC0"}[dossier]
    assert attendu in t, f"{dossier}/LICENCES.md ne nomme pas {attendu}"
    assert "MIT" in (DONNEES / "LICENCES.md").read_text(encoding="utf-8"), "le LICENCES.md de tête doit dire que le dépôt est sous MIT"


def test_la_notice_de_princeton_accompagne_wordnet():
    assert "Princeton University" in (DONNEES / "wordnet" / "LICENSE").read_text(encoding="latin-1")
    for nom in ("data.noun", "data.verb"):
        tete = (DONNEES / "wordnet" / "dict" / nom).read_text(encoding="latin-1").splitlines()[:30]
        assert any("THIS SOFTWARE AND DATABASE IS PROVIDED" in l for l in tete), f"{nom} : l'en-tête de licence a disparu"


def test_la_licence_cecill_c_de_wolf_est_jointe():
    t = (DONNEES / "wolf" / "LICENSE").read_text(encoding="latin-1")
    assert "CeCILL-C" in t
    assert "CeCILL-C" in (DONNEES / "wolf" / "wn-data-fra.tab").read_text(encoding="utf-8").splitlines()[0]


def test_la_licence_cc0_d_iconclass_est_jointe():
    assert "CC0" in (DONNEES / "iconclass" / "LICENSE").read_text(encoding="utf-8") or \
        "Creative Commons" in (DONNEES / "iconclass" / "LICENSE").read_text(encoding="utf-8")
    assert re.fullmatch(r"[0-9a-f]{40}", (DONNEES / "iconclass" / "COMMIT").read_text().strip())


INTERDITS = [r"wonef", r"morphosem", r"\.udpipe$", r"joconde", r"autorit", r"reference.*\.json", r"jeu\.json", r"banc"]


def test_aucune_ressource_non_redistribuable():
    """WoNeF, listes Joconde, liens morphosémantiques de Princeton, modèles UDPipe : jamais dans les extraits ni dans leurs sources."""
    m = manifeste()
    noms = set(fichiers_du_dossier()) | set(m["sources"]) | set(m["extraits"])
    for nom in noms:
        for motif in INTERDITS:
            assert not re.search(motif, nom, re.I), f"{nom} : motif interdit {motif}"
    for f in fichiers_du_dossier():
        assert (DONNEES / f).stat().st_size < 1_500_000, f"{f} : trop gros pour un extrait"


def test_les_textes_sont_dix_dont_cinq_par_langue():
    docs = [json.loads(l) for l in (DONNEES / "textes" / "descriptions.jsonl").read_text(encoding="utf-8").splitlines() if l.strip()]
    assert len(docs) == 10
    assert sorted(d["langue"] for d in docs) == ["en"] * 5 + ["fr"] * 5
    assert len({d["id"] for d in docs}) == 10
    assert all(d["genre"] == "description" and d["texte"].strip() for d in docs)
    assert "CC0" in (DONNEES / "textes" / "LICENCES.md").read_text(encoding="utf-8")


def test_les_empreintes_declarees_de_ci_pl_sont_celles_des_extraits():
    """INV-R2 : ci.pl déclare l'empreinte de chaque fichier que K lit ; ce sont celles des extraits."""
    t = (RACINE / "oedipamaas" / "k" / "configs" / "ci.pl").read_text(encoding="utf-8")
    declarees = re.findall(r"config\(empreinte_declaree,\s*d\('([^']+)',\s*'([0-9a-f]{64})'\)\)\.", t)
    assert len(declarees) == 6, declarees
    for chemin, empreinte in declarees:
        assert (RACINE / chemin).is_file(), chemin
        assert sha(RACINE / chemin) == empreinte, f"{chemin} : l'empreinte déclarée par ci.pl n'est plus celle de l'extrait"
