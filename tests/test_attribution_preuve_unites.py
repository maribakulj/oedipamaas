"""Quelques tests unitaires de outils/mesure/attribution_preuve.py (spécification de l'étape 0, §§ B1 à B4 et B6), sur des
documents fabriqués. Les tests de conformité sont écrits à part, d'après la spécification."""
import json
import pathlib
import sys

import pytest

R = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(R / "outils" / "mesure"))
import attribution_preuve as ap  # noqa: E402


def code(notation, statut="compilee", appui="mot_egal_type", classe="appui_lexical_direct", exploitable=False):
    return {"notation": notation, "compilation": {"statut": statut, "raisons": []},
            "usage": {"classe": classe, "appui_lexical": appui}, "exploitabilite": {"exploitable": exploitable},
            "hypotheses": [{"nature": "lecture_sens", "contenu": "x"}],
            "satisfaction": {"preuves": [{"verificateur": "accepte"}, {"verificateur": "rejete"}]}}


def document(nom, codes, erreur=None):
    return {"document": nom, "protocole": "1.5", "erreur": erreur, "codes": None if erreur else codes,
            "versions": {"langues": {"texte": "fr", "requete": "fr"}}}


def ecrire(chemin, objets):
    chemin.write_text("".join(json.dumps(o) + "\n" for o in objets), encoding="utf-8")
    return str(chemin)


def test_cases_precision_ponderee_et_jointure(tmp_path):
    s = ecrire(tmp_path / "s.jsonl", [
        document("d1", [code("a"), code("b", appui="direct"), code("c", appui="inclusion")]),
        document("d2", None, erreur={"code": "delai_depasse"})])
    j = ecrire(tmp_path / "j.jsonl", [
        {"document": "d1", "notation": "a", "reponse": "juste", "poids": "3/2"},
        {"document": "d1", "notation": "b", "reponse": "trop_generale", "poids": 0.5},
        {"document": "d1", "notation": "c", "reponse": "indecidable"},
        {"document": "d1", "notation": "z", "reponse": "fausse"}])
    r = ap.calculer([s], j)
    fr = r["langues"]["fr"]
    cases = fr["tableau"]["compilee"]
    assert cases["mot_egal_type"]["precision_ponderee"] == 1.0
    assert cases["inclusion_entre_sens"]["codes"] == 2 and cases["inclusion_entre_sens"]["precision_ponderee"] == 0.0
    assert cases["inclusion_entre_sens"]["indecidables"] == 1
    assert cases["direct"]["codes"] == 1 and cases["inclusion"]["codes"] == 1
    assert fr["total"]["precision_ponderee"] == 0.75 and fr["total"]["preuves_acceptees"] == 3
    assert cases["mot_egal_type"]["part_du_volume_ponderee"] == 0.5
    assert fr["certifies"]["codes"] == 0 and fr["certifies"]["precision_ponderee"] is None
    assert r["jointure"]["liste_jugements_sans_code"] == [{"document": "d1", "notation": "z"}]
    assert r["jointure"]["codes_sans_jugement"] == 0
    assert r["documents"]["en_erreur"] == 1
    assert "| compilee | mot_egal_type |" in ap.rendre_markdown(r)


def test_champ_absent_donne_son_chemin(tmp_path):
    c = code("a")
    del c["usage"]["appui_lexical"]
    s = ecrire(tmp_path / "s.jsonl", [document("d1", [c])])
    with pytest.raises(ap.EntreeRefusee, match=r"codes\[0\]\.usage\.appui_lexical"):
        ap.calculer([s])


@pytest.mark.parametrize("jugements", [
    [{"document": "d1", "notation": "a", "reponse": "juste"}] * 2,
    [{"document": "d1", "notation": "a", "reponse": "peut-être"}],
    [{"document": "d1", "notation": "a", "reponse": "juste", "poids": 0}],
])
def test_jugements_refuses_rien_n_est_ecrit(tmp_path, jugements):
    s = ecrire(tmp_path / "s.jsonl", [document("d1", [code("a")])])
    j = ecrire(tmp_path / "j.jsonl", jugements)
    sortie, md = tmp_path / "r.json", tmp_path / "r.md"
    assert ap.main([s, "--jugements", j, "--json", str(sortie), "--md", str(md)]) == 2
    assert not sortie.exists() and not md.exists()


def test_familles_et_natures_non_classees(tmp_path):
    a = code("a", statut="partielle", appui="direct")
    a["compilation"]["raisons"] = ["non_couvert(x)", "non_couvert(y)"]
    a["hypotheses"] = [{"nature": n, "contenu": "x"} for n in ("connaissance_non_attestee", "nature_nouvelle")]
    b = code("b")
    b["hypotheses"] = []
    s = ecrire(tmp_path / "s.jsonl", [document("d1", [a, b])])
    j = ecrire(tmp_path / "j.jsonl", [{"document": "d1", "notation": "a", "reponse": "fausse"},
                                      {"document": "d1", "notation": "b", "reponse": "juste"}])
    f = ap.calculer([s], j)["langues"]["fr"]["familles"]
    assert f["par_famille"]["compilation_des_definitions"]["part_des_faux"] == 1.0
    assert f["par_famille"]["interpretation_syntaxique_et_semantique"]["codes"] == 0
    assert f["par_indicateur"]["compilation_des_definitions"]["raison:non_couvert"]["codes"] == 1
    assert set(f["par_indicateur"]["selection_des_sens"]) == {"appui:direct"}
    assert set(f["par_combinaison"]) == {
        "aucune", "compilation_des_definitions + alignement_lexical + selection_des_sens + non_classee"}
    assert f["natures_non_classees"] == {"nature_nouvelle": 1}
    assert f["raisonnement_formel"]["preuves_rejetees"] == 2
    assert f["raisonnement_formel"]["preuves_rejetees_de_codes_faux"] == 1


def test_echantillon_de_faux_reproductible_et_sans_texte(tmp_path):
    codes = [code(f"n{i}") for i in range(6)]
    docs = [document("d1", codes)]
    s = ecrire(tmp_path / "s.jsonl", docs)
    j = ecrire(tmp_path / "j.jsonl", [{"document": "d1", "notation": c["notation"], "reponse": "fausse"} for c in codes])
    args = [s, "--jugements", j, "--json", str(tmp_path / "r.json"), "--md", str(tmp_path / "r.md"),
            "--echantillon-faux", "3", "--graine", "1"]
    assert ap.main(args) == 0
    premier = (tmp_path / "faux_a_classer.jsonl").read_bytes()
    ecrire(tmp_path / "s.jsonl", [document("d1", codes[::-1])])
    assert ap.main(args) == 0
    assert (tmp_path / "faux_a_classer.jsonl").read_bytes() == premier
    lignes = [json.loads(x) for x in premier.decode().splitlines()]
    assert len(lignes) == 3
    assert all(set(x) == {"document", "notation", "langue", "case", "indicateurs"} for x in lignes)
    assert ap.main(args[:-2]) == 2                                                  # sans graine


@pytest.mark.parametrize("poids, attendu", [(("3", None), (1, True)), ((None, None), (2, False)), (("3", "1"), (0, False))])
def test_jugements_sans_poids_comptes_et_melange_signale(tmp_path, capsys, poids, attendu):
    s = ecrire(tmp_path / "s.jsonl", [document("d1", [code("a"), code("b")])])
    j = ecrire(tmp_path / "j.jsonl", [{"document": "d1", "notation": n, "reponse": "juste", **({"poids": p} if p else {})}
                                      for n, p in zip("ab", poids)])
    assert ap.main([s, "--jugements", j, "--json", str(tmp_path / "r.json"), "--md", str(tmp_path / "r.md")]) == 0
    d = json.loads((tmp_path / "r.json").read_text(encoding="utf-8"))["entrees"]["jugements"]
    assert (d["sans_poids"], d["melange_pondere"]) == attendu
    for texte in (capsys.readouterr().err, (tmp_path / "r.md").read_text(encoding="utf-8")):
        assert ("mêle des lignes pondérées et non pondérées" in texte) is attendu[1]
