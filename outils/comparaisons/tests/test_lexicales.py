"""Tests minimaux de fonctionnement des lignes de base lexicales (format, déterminisme). Les tests de conformité à
la spécification (protocole § 2.2, 2.3, 2.7) sont écrits à part."""
import json
import os
from collections import Counter

import pytest

import iconclass
import l1_bm25
import lancer_lexicales
from l0_appui_lexical import lemme_mot_cle, noyau_libelle
from lemmes import lemmes_contenu

UDPIPE = os.environ.get("UDPIPE_BINAIRE", "/home/user/donnees/udpipe-src/src/udpipe")
MODELES = os.environ.get("UDPIPE_MODELES", "/home/user/donnees/udpipe-modeles")
SANS_UDPIPE = not (os.path.exists(UDPIPE) and os.path.isdir(MODELES))


def test_univers_exclut_cles_et_parentheses():
    assert iconclass.univers_tout(["1", "11D(...)", "25F+1", "11", "1"]) == ["1", "11"]


def test_ancetres_fermeture_transitive_et_plusieurs_parents():
    parents = iconclass.parents_depuis_enfants({"1": ["11"], "11": ["111"], "2": ["111"]})
    assert iconclass.ancetres("111", parents) == {"1", "11", "2"}
    assert iconclass.ancetres("1", parents) == frozenset()


def test_lemmes_de_contenu():
    jetons = [("le", "DET"), ("Homme", "NOUN"), ("être", "AUX"), ("faire", "VERB"), ("grand", "ADJ"), ("~", "SYM"),
              ("~", "NOUN"), ("trois", "NUM")]
    assert lemmes_contenu(jetons, "fr") == ["homme", "grand"]


def test_appuis_l0():
    assert lemme_mot_cle([("Dieu", "PROPN")]) == "dieu"
    assert lemme_mot_cle([("cercle", "NOUN"), ("concentrique", "ADJ")]) == "cercle"
    assert lemme_mot_cle([("très", "ADV"), ("grand", "ADJ")]) is None
    assert noyau_libelle([("le", "DET"), ("Dieu", "PROPN"), ("créateur", "NOUN")]) == "dieu"


def test_bm25_classement_deterministe_et_egalites():
    docs = [("B", Counter({"chat": 1})), ("A", Counter({"chat": 1})), ("C", Counter({"chien": 2})), ("D", Counter())]
    idx = l1_bm25.IndexBM25(docs)
    r = idx.classer(["chat", "chat", "inconnu"])
    assert [x[0] for x in r] == ["A", "B"]          # égalité de score : notation croissante
    assert r[0][1] == r[1][1] > 0 and r[0][2] == ["chat"]
    assert idx.classer(["chat"], top=1)[0][0] == "A"


@pytest.fixture
def mini(tmp_path):
    ic = tmp_path / "ic"
    for d in ("txt/fr", "txt/en", "kw/fr", "kw/en"):
        (ic / d).mkdir(parents=True)
    (ic / "notations.txt").write_text(
        "N 1\nC 11\n; 12\n$\nN 11\nC 111\n$\nN 111\n$\nN 12\n$\nN 12(...)\n$\nN 13+1\n$\n", encoding="utf-8")
    (ic / "txt/fr/txt_fr_0.txt").write_text("1|Religion\n11|Dieu le Créateur\n111|la main de Dieu\n", encoding="utf-8")
    (ic / "txt/en/txt_en_0.txt").write_text("1|Religion\n11|God the Creator\n111|the hand of God\n12|a tree\n",
                                            encoding="utf-8")
    (ic / "kw/fr/kw_fr_0.txt").write_text("11|créateur\n111|main\n111|main de Dieu\n", encoding="utf-8")
    (ic / "kw/en/kw_en_0.txt").write_text("11|creator\n111|hand\n12|tree\n", encoding="utf-8")
    textes = tmp_path / "textes.json"
    textes.write_text(json.dumps([
        {"k": 2, "notation": "11", "langue": "fr", "positif": "Dieu le créateur tient la main d'un enfant.",
         "negatif": None, "indetermine": "Une main."},
        {"k": 1, "notation": "12", "langue": "en", "positif": None, "negatif": "Nothing here.",
         "indetermine": "A hand under a tree."}]), encoding="utf-8")
    return ic, textes


def lancer(mini, sortie, tmp_path):
    ic, textes = mini
    a = lancer_lexicales.lire_args(["--iconclass", str(ic), "--textes", str(textes), "--sortie", str(sortie),
                                    "--cache", str(tmp_path / "cache"), "--udpipe", UDPIPE, "--modeles", MODELES,
                                    "--temps-fige"])
    return lancer_lexicales.executer(a)


@pytest.mark.skipif(SANS_UDPIPE, reason="binaire ou modèles UDPipe absents")
def test_format_et_determinisme(mini, tmp_path):
    s1, s2 = tmp_path / "s1", tmp_path / "s2"
    lancer(mini, s1, tmp_path)
    lancer(mini, s2, tmp_path)                       # deuxième exécution : cache de lemmatisation réutilisé
    noms = ["L0.jsonl", "L1a.jsonl", "L1b.jsonl", "L0.textes.jsonl", "L1a.textes.jsonl", "L1b.textes.jsonl",
            "univers_tout.txt"]
    for n in noms:
        assert (s1 / n).read_bytes() == (s2 / n).read_bytes(), n
    assert (s1 / "univers_tout.txt").read_text().split() == ["1", "11", "111", "12"]
    for sysn in ("L0", "L1a", "L1b"):
        lignes = [json.loads(l) for l in (s1 / (sysn + ".jsonl")).read_text(encoding="utf-8").splitlines()]
        assert lignes
        for o in lignes:
            assert list(o) == ["systeme", "version", "langue", "fiche", "type_de_texte", "notation", "score", "rang",
                               "details"]
            assert o["systeme"] == sysn and o["notation"] in {"1", "11", "111", "12"}
            assert o["score"] > 0 and "mots_apparies" in o["details"] and o["details"]["mots_apparies"]
        cles = [(o["langue"], o["fiche"], o["type_de_texte"], o["rang"]) for o in lignes]
        assert cles == sorted(cles)
        textes = [json.loads(l) for l in (s1 / (sysn + ".textes.jsonl")).read_text(encoding="utf-8").splitlines()]
        assert len(textes) == 4                      # les textes null ne figurent pas
        assert sum(t["nombre_couples"] for t in textes) == len(lignes)
        assert all(t["etat"] == "complet" for t in textes)
    m = json.loads((s1 / "MANIFESTE.json").read_text(encoding="utf-8"))
    assert m["commit"] and set(m["versions"]) == {"L0", "L1a", "L1b"} and "L0.jsonl" in m["sorties"]
    assert (s1 / "rapport.md").exists()
