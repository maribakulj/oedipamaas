"""Tests de comparer.py sur des décisions fabriquées (aucune donnée du banc)."""
import hashlib
import json
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import comparer as c  # noqa: E402


def point(nom, x, y, retenue, classement, premiere="lecture première", decision="décision"):
    return {
        "point": nom, "valeur_X": x, "valeur_Y": y, "valeur_premiere": premiere, "decision": decision,
        "retenue": retenue, "classement": classement, "erreur_de": [], "sources": [], "motif": "m", "regles": [],
    }


def decision(notation, langue, points):
    return {"version_schema": "decision-arbitre/2", "version_guide": "2.1", "unite": {"notation": notation, "langue": langue},
            "arbitre": "A1", "points": points}


@pytest.fixture
def monde(tmp_path):
    """Trois unités tirées. Premier arbitre : fichiers sous arbitrage/. Correspondance fabriquée."""
    arb = tmp_path / "arbitrage"
    (arb / "lot_01" / "decisions").mkdir(parents=True)
    unites = {
        "u001": ("lot_01/decisions/N1_fr.json", "N1", "fr", "01",
                 [point("l1.phi", "vx1", "vy1", "X", "erreur_annotation"),
                  point("constructions", "cx", "cy", "premiere", "erreur_des_deux", premiere="lp")]),
        "u002": ("lot_01/decisions/N2_en.json", "N2", "en", "01",
                 [point("l1.phi", "same", "same", "premiere", "erreur_des_deux", premiere="PP"),
                  point("l1.phi", "same", "same", "nouvelle", "erreur_des_deux", decision="D1")]),
        "u003": ("lot_01/decisions/N3_en.json", "N3", "en", "01",
                 [point("c1.fonctions", "fx", "fy", "Y", "desaccord_de_forme")]),
    }
    lignes = ["id_anonyme\tordre\tstrate\tlot\tid_unite\tnotation\tlangue\tfichier_decision\tsha256_decision\tindice_point\tpoint\tsource_reperage"]
    strates = {"u001": ["P2", "P3"], "u002": ["P1", "P1"], "u003": ["P3"]}
    for ida, (fichier, notation, langue, lot, pts) in unites.items():
        chemin = arb / fichier
        chemin.write_text(json.dumps(decision(notation, langue, pts)), encoding="utf-8")
        sha = hashlib.sha256(chemin.read_bytes()).hexdigest()
        for i, p in enumerate(pts):
            lignes.append("\t".join([ida, "1", strates[ida][i], lot, "id" + ida, notation, langue, fichier, sha, str(i), p["point"], ""]))
    corr = tmp_path / "correspondance.tsv"
    corr.write_text("\n".join(lignes) + "\n", encoding="utf-8")
    sec = tmp_path / "second"
    sec.mkdir()
    return {"arb": arb, "corr": corr, "sec": sec, "tmp": tmp_path}


def ecrire_second(monde, nom, notation, langue, points):
    (monde["sec"] / nom).write_text(json.dumps(decision(notation, langue, points)), encoding="utf-8")


def second_conforme(monde):
    ecrire_second(monde, "u001.json", "N1", "fr",
                  [point("l1.phi", "vx1", "vy1", "X", "erreur_annotation"),
                   point("constructions", "cx", "cy", "premiere", "erreur_des_deux", premiere="lp2")])
    ecrire_second(monde, "u002.json", "N2", "en",
                  [point("l1.phi", "same", "same", "premiere", "erreur_des_deux", premiere="PP"),
                   point("l1.phi", "same", "same", "nouvelle", "erreur_des_deux", decision="D1")])
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "Y", "desaccord_de_forme")])


def lancer(monde, jugements=None):
    lignes = c.lire_correspondance(monde["corr"])
    premiers = c.charger_premier(lignes, monde["arb"])
    seconds = c.charger_second(monde["sec"], lignes)
    return c.analyser(lignes, premiers, seconds, jugements)


# ---- Wilson


def test_wilson_valeurs_connues():
    lo, hi = c.wilson(8, 10)
    assert lo == pytest.approx(0.4902, abs=1e-3) and hi == pytest.approx(0.9433, abs=1e-3)
    lo, hi = c.wilson(10, 10)
    assert lo == pytest.approx(0.7225, abs=1e-3) and hi == 1.0
    lo, hi = c.wilson(0, 10)
    assert lo == 0.0 and hi == pytest.approx(0.2775, abs=1e-3)
    assert c.wilson(0, 0) == (None, None)


def test_wilson_encadre_la_proportion():
    for n in (1, 5, 40, 100):
        for k in range(n + 1):
            lo, hi = c.wilson(k, n)
            assert 0 <= lo <= k / n <= hi <= 1


# ---- règle de comparaison de la valeur retenue


def test_retenue_xy():
    p = lambda r: point("l1.phi", "vx", "vy", r, "erreur_annotation")  # noqa: E731
    assert c.comparer_retenue(p("X"), p("X")) == "accord"
    assert c.comparer_retenue(p("X"), p("Y")) == "desaccord"
    assert c.comparer_retenue(p("les_deux"), p("les_deux")) == "accord"
    assert c.comparer_retenue(p("les_deux"), p("X")) == "desaccord"


def test_retenue_xy_contre_libre():
    a = point("l1.phi", "vx", "vy", "X", "erreur_annotation")
    nouvelle = point("l1.phi", "vx", "vy", "nouvelle", "erreur_annotation", decision="autre")
    prem_autre = point("l1.phi", "vx", "vy", "premiere", "erreur_annotation", premiere="autre lecture")
    prem_egale_x = point("l1.phi", "vx", "vy", "premiere", "erreur_annotation", premiere="  vx ")
    assert c.comparer_retenue(a, nouvelle) == "desaccord"
    assert c.comparer_retenue(nouvelle, a) == "desaccord"
    assert c.comparer_retenue(a, prem_autre) == "desaccord"
    assert c.comparer_retenue(prem_egale_x, a) == "accord"
    b = point("l1.phi", "vx", "vy", "Y", "erreur_annotation")
    assert c.comparer_retenue(prem_egale_x, b) == "desaccord"


def test_retenue_libre_contre_libre():
    p1 = point("l1.phi", "vx", "vy", "premiere", "erreur_des_deux", premiere="A  b")
    p2 = point("l1.phi", "vx", "vy", "premiere", "erreur_des_deux", premiere="A b")
    p3 = point("l1.phi", "vx", "vy", "premiere", "erreur_des_deux", premiere="C")
    assert c.comparer_retenue(p1, p2) == "accord"
    assert c.comparer_retenue(p1, p3) == "indetermine"
    n1 = point("l1.phi", "vx", "vy", "nouvelle", "erreur_des_deux", decision="D")
    n2 = point("l1.phi", "vx", "vy", "nouvelle", "erreur_des_deux", decision="E")
    assert c.comparer_retenue(n1, n2) == "indetermine"
    assert c.comparer_retenue(n1, p3) == "indetermine"


# ---- analyse complète


def test_accord_total_sauf_un_indetermine(monde):
    second_conforme(monde)
    r = lancer(monde)
    # u001 constructions : premiere / premiere avec valeur_premiere différente -> indéterminé
    assert r["points_manquants"] == [] and r["points_hors_echantillon"] == []
    p2 = r["par_strate"]["P2"]
    assert p2["n_points"] == 1 and p2["valeur_retenue_borne_basse"]["k"] == 1
    p3 = r["par_strate"]["P3"]
    assert p3["n_points"] == 2
    assert p3["valeur_retenue_borne_basse"]["k"] == 1 and p3["valeur_retenue_borne_haute"]["k"] == 2
    assert p3["valeur_retenue_indetermines"] == 1
    assert p3["classement"]["k"] == 2
    p1 = r["par_strate"]["P1"]
    assert p1["valeur_retenue_borne_basse"]["k"] == 2 and p1["valeur_retenue_borne_basse"]["n"] == 2
    assert [d["statut_retenue"] for d in r["desaccords"]] == ["indetermine"]


def test_jugement_resout_l_indetermine(monde):
    second_conforme(monde)
    r = lancer(monde, {"u001#1": "desaccord"})
    assert r["par_strate"]["P3"]["valeur_retenue_borne_haute"]["k"] == 1
    assert r["par_strate"]["P3"]["valeur_retenue_indetermines"] == 0
    r = lancer(monde, {"u001#1": "accord"})
    assert r["par_strate"]["P3"]["valeur_retenue_borne_basse"]["k"] == 2
    assert r["desaccords"] == []


def test_jugement_ignore_si_comparaison_determinee(monde):
    second_conforme(monde)
    r = lancer(monde, {"u003#0": "desaccord"})
    assert any("ignoré" in a for a in r["avertissements"])


def test_desaccord_de_valeur_et_de_classement(monde):
    ecrire_second(monde, "u001.json", "N1", "fr",
                  [point("l1.phi", "vx1", "vy1", "Y", "erreur_des_deux"),
                   point("constructions", "cx", "cy", "premiere", "erreur_des_deux", premiere="lp")])
    ecrire_second(monde, "u002.json", "N2", "en",
                  [point("l1.phi", "same", "same", "premiere", "erreur_des_deux", premiere="PP"),
                   point("l1.phi", "same", "same", "nouvelle", "erreur_annotation", decision="D1")])
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "X", "desaccord_de_forme")])
    r = lancer(monde)
    p2 = r["par_strate"]["P2"]
    assert p2["valeur_retenue_borne_basse"]["k"] == 0 and p2["classement"]["k"] == 0
    assert p2["classement"]["n"] == 1
    liste = {(d["id_anonyme"], d["indice_point"]) for d in r["desaccords"]}
    assert liste == {("u001", 0), ("u002", 1), ("u003", 0)}
    # u001 point 0 : P2, X contre Y et classement différent
    d = next(d for d in r["desaccords"] if d["id_anonyme"] == "u001" and d["indice_point"] == 0)
    assert d["statut_retenue"] == "desaccord" and not d["classement_accord"]
    assert r["par_strate"]["P1"]["classement"]["k"] == 1


def test_appariement_de_points_de_meme_nom_dans_l_ordre(monde):
    # u002 : deux points l1.phi de mêmes valeurs ; le second arbitre les écrit dans l'ordre inverse
    ecrire_second(monde, "u001.json", "N1", "fr",
                  [point("l1.phi", "vx1", "vy1", "X", "erreur_annotation"),
                   point("constructions", "cx", "cy", "premiere", "erreur_des_deux", premiere="lp")])
    ecrire_second(monde, "u002.json", "N2", "en",
                  [point("l1.phi", "same", "same", "nouvelle", "erreur_des_deux", decision="D1"),
                   point("l1.phi", "same", "same", "premiere", "erreur_des_deux", premiere="PP")])
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "Y", "desaccord_de_forme")])
    r = lancer(monde)
    # l'appariement se fait dans l'ordre : le point 0 du premier (premiere) rencontre le premier écrit (nouvelle)
    assert r["points_manquants"] == [] and r["points_hors_echantillon"] == []
    assert r["par_strate"]["P1"]["n_points"] == 2


def test_point_manquant_et_hors_echantillon(monde):
    ecrire_second(monde, "u001.json", "N1", "fr", [point("l1.phi", "vx1", "vy1", "X", "erreur_annotation"),
                                                 point("l1.phi", "inconnu", "inconnu", "X", "erreur_annotation")])
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "Y", "desaccord_de_forme")])
    r = lancer(monde)
    assert {(m["id_anonyme"], m["indice_point"]) for m in r["points_manquants"]} == {("u001", 1), ("u002", 0), ("u002", 1)}
    assert len(r["points_hors_echantillon"]) == 1
    assert r["points_hors_echantillon"][0]["valeur_X"] == "inconnu"


def test_identification_par_notation_et_langue(monde):
    second_conforme(monde)
    for f in monde["sec"].glob("*.json"):
        f.rename(monde["sec"] / ("autre_" + f.name))
    r = lancer(monde)
    assert r["points_manquants"] == []


def test_unite_non_identifiable(monde):
    second_conforme(monde)
    (monde["sec"] / "zzz.json").write_text(json.dumps(decision("INCONNU", "fr", [point("l1.phi", "a", "b", "X", "erreur_annotation")])))
    with pytest.raises(c.ErreurEntree):
        lancer(monde)


def test_empreinte_du_premier_arbitre_verifiee(monde):
    second_conforme(monde)
    f = monde["arb"] / "lot_01" / "decisions" / "N3_en.json"
    f.write_text(f.read_text() + " ", encoding="utf-8")
    with pytest.raises(c.ErreurEntree, match="empreinte"):
        lancer(monde)


def test_champ_invalide(monde):
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "peut-etre", "desaccord_de_forme")])
    with pytest.raises(c.ErreurEntree, match="retenue inconnue"):
        lancer(monde)
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "Y", "inconnu")])
    with pytest.raises(c.ErreurEntree, match="classement inconnu"):
        lancer(monde)
    ecrire_second(monde, "u003.json", "N3", "en", [point("c1.fonctions", "fx", "fy", "premiere", "erreur_annotation", premiere="")])
    with pytest.raises(c.ErreurEntree, match="valeur_premiere"):
        lancer(monde)


def test_ponderation_p3():
    res = [
        {"strate": "P3", "lot": "01", "statut_retenue": "accord", "classement_accord": True},
        {"strate": "P3", "lot": "01", "statut_retenue": "desaccord", "classement_accord": True},
        {"strate": "P3", "lot": "02", "statut_retenue": "accord", "classement_accord": False},
    ]
    w = c.pondere_p3(res, {"01": 100, "02": 100})
    # lot 01 : poids 50 par point, lot 02 : poids 100
    assert w["valeur_retenue_borne_basse"] == pytest.approx((50 + 100) / 200)
    assert w["classement"] == pytest.approx(100 / 200)


def test_rendu_et_code_de_sortie(monde, capsys):
    second_conforme(monde)
    code = c.main(["--second", str(monde["sec"]), "--correspondance", str(monde["corr"]), "--arbitrage", str(monde["arb"]),
                   "--sortie-json", str(monde["tmp"] / "o.json"), "--sortie-md", str(monde["tmp"] / "o.md")])
    assert code == 0
    sortie = capsys.readouterr().out
    assert "IC95" in sortie and "Désaccords" in sortie
    assert json.loads((monde["tmp"] / "o.json").read_text())["par_strate"]["P1"]["n_points"] == 2
    (monde["sec"] / "u003.json").unlink()
    assert c.main(["--second", str(monde["sec"]), "--correspondance", str(monde["corr"]), "--arbitrage", str(monde["arb"])]) == 2
