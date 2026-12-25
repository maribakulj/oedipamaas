"""L'option `--figuration` de la commande, de bout en bout (docs/FIGURATION_ET_MENTION.md, 1.4, § 4 : « Option déclarée
`figuration(Regles)`, `Regles` une liste parmi [f1, f2, f3, f4, f5] ... inscrite dans les versions de la sortie.
Désactivée par défaut : sans l'option, la sortie est identique »). La forme en ligne de commande, `--figuration f1,f2`,
vient du contrat de la tâche. La spécification ne nomme pas le champ : on cherche une clé `figuration` n'importe où sous
`versions`, qui nomme les règles demandées et elles seules. Les textes sont inventés.

Demande swipl, la base compilée (OEDIPAMAAS_BASE) et UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES), comme
test_commande_noyau.py ; sinon les tests sont sautés."""
import json
import re

import pytest

from test_commande_noyau import lot, pytestmark, valider_lignes  # noqa: F401  (pytestmark : les mêmes sauts)

DOCS = [{"id": "fr1", "texte": "Une gravure montre un navire.", "langue": "fr"},
        {"id": "en1", "texte": "A woodcut shows a ship.", "langue": "en"}]
TOUTES = ["f1", "f2", "f3", "f4", "f5"]


@pytest.fixture(scope="module")
def dossier(tmp_path_factory):
    return tmp_path_factory.mktemp("figuration")


def sorties(dossier, nom, *options):
    p, lignes, _ = lot(dossier, nom, DOCS, *options)
    assert p.returncode == 0, f"{nom} : code {p.returncode}\n{p.stdout}\n{p.stderr}"
    assert [l["document"] for l in lignes] == ["fr1", "en1"], (nom, lignes, p.stderr)
    assert [l["erreur"] for l in lignes] == [None, None], [l["erreur"] for l in lignes]
    return lignes


def declarations(objet):
    """Les valeurs de toute clé `figuration` sous `objet`."""
    if isinstance(objet, dict):
        ici = [v for k, v in objet.items() if k == "figuration"]
        return ici + [d for v in objet.values() for d in declarations(v)]
    if isinstance(objet, list):
        return [d for v in objet for d in declarations(v)]
    return []


def regles_nommees(valeur):
    return sorted(set(re.findall(r"\bf[0-9]+\b", json.dumps(valeur))))


@pytest.mark.parametrize("nom,demandees", [("deux", ["f1", "f2"]), ("une", ["f4"]), ("toutes", TOUTES)])
def test_l_option_est_inscrite_dans_versions(dossier, nom, demandees):
    """Positif (f1,f2) et limites (une seule règle, les cinq) : `versions` nomme ces règles, et elles seules."""
    lignes = sorties(dossier, nom, "--figuration", ",".join(demandees))
    for l in lignes:
        trouve = declarations(l["versions"])
        assert trouve, (l["document"], "aucune clé `figuration` sous versions", l["versions"])
        for v in trouve:
            assert regles_nommees(v) == demandees, (l["document"], v)
    erreurs = valider_lignes(dossier, nom, lignes)
    assert erreurs == [[], []], erreurs


def test_sans_l_option_aucune_declaration(dossier):
    """Négatif : désactivée par défaut : aucune clé `figuration` sous `versions`."""
    for l in sorties(dossier, "sans"):
        assert declarations(l["versions"]) == [], (l["document"], l["versions"])


def test_une_regle_inconnue_est_refusee(dossier):
    """`Regles` est « une liste parmi [f1, ..., f5] » ; « pas de repli silencieux » (CLAUDE.md) : f9 arrête la commande,
    avec un message qui parle de l'option."""
    p, lignes, _ = lot(dossier, "inconnue", DOCS, "--figuration", "f1,f9")
    assert p.returncode != 0, ("f9 acceptée", lignes, p.stderr)
    assert "figuration" in p.stderr + p.stdout, p.stderr + p.stdout
