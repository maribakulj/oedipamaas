"""Tests de la synthèse quantitative de l'adjudication du banc de compilation
(outils/banc_compilation/synthese_adjudication.py), sur des données fabriquées : classement des causes, IC de Wilson,
désanonymisation, accords rouverts, constructions, conservation (empreintes). Aucune donnée réelle n'est lue."""
import csv
import hashlib
import json
import pathlib
import sys

import pytest

R = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(R / "outils" / "banc_compilation"))
import synthese_adjudication as sa  # noqa: E402


def pt(**kw):
    base = {"point": "l1.phi", "valeur_X": "a", "valeur_Y": "b", "valeur_premiere": "a", "decision": "a", "retenue": "X",
            "classement": "erreur_annotation", "erreur_de": ["Y"], "sources": [], "motif": "Le 5.2 dit a.", "regles": []}
    base.update(kw)
    return base


# ---------------------------------------------------------------- IC de Wilson

def test_wilson_valeurs_connues():
    p, lo, hi = sa.wilson(5, 10)
    assert p == 0.5 and lo == pytest.approx(0.2366, abs=1e-3) and hi == pytest.approx(0.7634, abs=1e-3)
    p, lo, hi = sa.wilson(0, 10)
    assert p == 0 and lo == 0 and hi == pytest.approx(0.2775, abs=1e-3)
    p, lo, hi = sa.wilson(10, 10)
    assert hi == 1 and lo == pytest.approx(0.7225, abs=1e-3)


def test_wilson_vide_et_erreurs():
    assert sa.wilson(0, 0) == (None, None, None)
    with pytest.raises(ValueError):
        sa.wilson(3, 2)


def test_wilson_encadre_la_proportion():
    for n in (1, 7, 50, 893):
        for k in (0, n // 3, n):
            p, lo, hi = sa.wilson(k, n)
            assert 0 <= lo <= p <= hi <= 1


# ---------------------------------------------------------------- désanonymisation

def test_desanonymisation(tmp_path):
    f = tmp_path / "corr.tsv"
    f.write_text("id\tlot\tX\tY\nu1\t09\tX\tW\nu2\t09\tW\tX\n", encoding="utf-8")
    c = sa.charger_correspondance(str(f))
    # l'annotateur « X » du lot 09 n'est pas la fiche anonyme X
    assert sa.desanonymiser(["X"], c["u1"]) == ["ann_X"]
    assert sa.desanonymiser(["X"], c["u2"]) == ["ann_W"]
    assert sa.desanonymiser(["X", "Y"], c["u2"]) == ["ann_W", "ann_X"]
    assert sa.desanonymiser([], c["u1"]) == []


def test_correspondance_en_double(tmp_path):
    f = tmp_path / "corr.tsv"
    f.write_text("id\tlot\tX\tY\nu1\t01\tE\tF\nu1\t01\tF\tE\n", encoding="utf-8")
    with pytest.raises(ValueError):
        sa.charger_correspondance(str(f))


# ---------------------------------------------------------------- famille iconographique

def test_division_et_sous_famille():
    assert sa.division_et_sous_famille("98B(ALEXANDER THE GREAT)514") == ("9", "98")
    assert sa.division_et_sous_famille("29") == ("2", "29")
    assert sa.division_et_sous_famille("1") == ("1", "1")


# ---------------------------------------------------------------- cause

def test_cause_erreur_annotateur_par_defaut():
    r = sa.classer_cause(pt())
    assert r["cause"] == "erreur_annotateur" and r["incertitudes"] == []
    assert sa.classer_cause(pt(classement="erreur_des_deux", erreur_de=["X", "Y"]))["cause"] == "erreur_annotateur"


def test_cause_interpretation_forme_et_intrinseque():
    assert sa.classer_cause(pt(classement="desaccord_de_forme", erreur_de=[]))["cause"] == "interpretation"
    assert sa.classer_cause(pt(classement="intrinseque", erreur_de=[], retenue="les_deux"))["cause"] == "interpretation"


def test_cause_interpretation_par_question_ouverte():
    r = sa.classer_cause(pt(), dependances_fortes=["O-15"])
    assert r["cause"] == "interpretation"
    r = sa.classer_cause(pt(), dependances_heur=["O-15"])      # heuristique seule : classé erreur, mais incertain
    assert r["cause"] == "erreur_annotateur"
    assert any(i.startswith("dependance_heuristique") for i in r["incertitudes"])


def test_cause_limite_du_langage():
    assert sa.classer_cause(pt(point="l1.representabilite"))["cause"] == "limite_langage"
    assert sa.classer_cause(pt(decision="non_representable (L2)"))["cause"] == "limite_langage"
    assert sa.classer_cause(pt(valeur_Y="un élément autre en conjonction"))["cause"] == "limite_langage"
    # une limite citée dans le motif seul n'est pas retenue : point incertain
    r = sa.classer_cause(pt(motif="Le 7 range cela sous L9."))
    assert r["cause"] == "erreur_annotateur" and "limite_dans_le_motif_seul" in r["incertitudes"]
    # « l1 » (nom de point) n'est pas une limite
    assert sa.classer_cause(pt(decision="l1 et l2 s'accordent"))["cause"] == "erreur_annotateur"
    # une forme n'est jamais une limite
    assert sa.classer_cause(pt(classement="desaccord_de_forme", erreur_de=[], decision="non_representable"))["cause"] == "interpretation"


def test_cause_fonction_autre_non_forcee():
    r = sa.classer_cause(pt(point="c1.fonctions", decision="autre"))
    assert r["cause"] == "erreur_annotateur" and "fonction_autre" in r["incertitudes"]


def test_cause_ressource_explicite_et_errata():
    r = sa.classer_cause(pt(motif="Le parent français est un défaut de la ressource (E-7)."))
    assert r["cause"] == "erreur_ressource"
    # une unité d'erratum dont le motif ne le dit pas : pas forcée, mais listée comme incertaine
    r = sa.classer_cause(pt(), errata_unite=["E-4"])
    assert r["cause"] == "erreur_annotateur" and "erratum_unite" in r["incertitudes"]
    # le motif cite le défaut pour dire qu'il n'entre pas dans la décision
    r = sa.classer_cause(pt(motif="Le libellé français fautif de la feuille (E-4) n'entre pas dans la décision."), errata_unite=["E-4"])
    assert r["cause"] == "erreur_annotateur"
    assert "ressource_citee_sans_effet" in r["incertitudes"] and "erratum_unite" in r["incertitudes"]


def test_cause_priorite_et_concurrence():
    # limite et question ouverte : la limite l'emporte, le point est marqué incertain
    r = sa.classer_cause(pt(point="l1.representabilite"), dependances_fortes=["O-17"])
    assert r["cause"] == "limite_langage"
    assert r["candidates"] == ["limite_langage", "interpretation"]
    assert any(i.startswith("causes_concurrentes") for i in r["incertitudes"])
    # ressource explicite avant limite
    r = sa.classer_cause(pt(point="l1.representabilite", motif="défaut de ressource"))
    assert r["cause"] == "erreur_ressource"


def test_classement_inconnu():
    with pytest.raises(ValueError):
        sa.classer_cause(pt(classement="autre_chose"))


# ---------------------------------------------------------------- drapeaux

def test_accord_rouvert():
    assert sa.accord_rouvert_par_le_motif(pt(classement="erreur_des_deux", erreur_de=["X", "Y"], motif="Accord rouvert (O-9 : texte explicite)."))
    assert sa.accord_rouvert_par_le_motif(pt(classement="erreur_des_deux", erreur_de=["X", "Y"], motif="Unité venue par O-4 : rouvert (O-14)."))
    assert sa.accord_rouvert_par_le_motif(pt(classement="desaccord_de_forme", erreur_de=[], motif="Unité venue par O-4 (X indéterminé)."))
    # négations : O-10, O-9
    assert not sa.accord_rouvert_par_le_motif(pt(classement="desaccord_de_forme", erreur_de=[], motif="accord antérieur à la règle, non rouvert (O-10)."))
    assert not sa.accord_rouvert_par_le_motif(pt(classement="erreur_des_deux", erreur_de=["X", "Y"], motif="L'accord n'est pas rouvert (O-9)."))
    # un point d'erreur_annotation qui mentionne O-4 n'est pas un accord rouvert
    assert not sa.accord_rouvert_par_le_motif(pt(motif="Unité venue par O-4 : l'indétermination tient aux mots."))


def test_point_sorte_marquage_regles():
    assert sa.est_point_sorte(pt(motif="Point de sorte (O-5, O-8). Le référent est individu."))
    assert not sa.est_point_sorte(pt())
    assert sa.est_point_marquage(pt(point="marquage:e3"))
    assert not sa.est_point_marquage(pt())
    assert sa.fonde_sur(pt()) == "texte"
    assert sa.fonde_sur(pt(regles=["R-7"])) == "regle"
    assert sa.fonde_sur(pt(motif="règle A4-2 : ...")) == "regle"          # O-13
    assert sa.regles_citees(pt(regles=["R-3"], motif="A10-1 et A10-1"))[1] == ["A10-1"]


def test_dependances():
    f, h = sa.dependances_du_point(pt(motif="Point de rôle (O-15). R-7."), "u", "11H", "fr", [])
    assert f == ["O-15"] and h == []
    f, h = sa.dependances_du_point(pt(regles=["R-7"], valeur_X="rôle patient", valeur_Y="rôle theme"), "u", "11H", "fr", [])
    assert f == [] and h == ["O-15"]
    f, h = sa.dependances_du_point(pt(), "u", "11FF4322", "fr", [])
    assert f == ["O-18"]
    comp = [{"champ": "dependance", "id": "u9", "notation": "", "langue": "*", "point_regex": r"^l\d+\.phi$", "texte_regex": "",
             "exige_sorte": "oui", "valeur": "sorte_nom_action", "source": "test"}]
    assert sa.dependances_du_point(pt(motif="Point de sorte."), "u9", "x", "en", comp)[0] == ["sorte_nom_action"]
    assert sa.dependances_du_point(pt(motif="rien"), "u9", "x", "en", comp)[0] == []     # pas un point de sorte
    assert sa.dependances_du_point(pt(motif="Point de sorte."), "u8", "x", "en", comp)[0] == []  # autre unité


def test_ancrage():
    assert sa.ancrage_du_point(pt(), False) == "oui"
    assert sa.ancrage_du_point(pt(retenue="premiere"), True) == "oui"
    assert sa.ancrage_du_point(pt(retenue="X", valeur_X="Un  type.", valeur_premiere="un type"), True) == "oui"
    assert sa.ancrage_du_point(pt(retenue="nouvelle", valeur_premiere="z", decision="y"), True) == "non"
    assert sa.ancrage_du_point(pt(retenue="Y", valeur_premiere="z", decision="y"), True) == "indetermine"


# ---------------------------------------------------------------- constructions

def test_constructions_du_point():
    assert sa.constructions_du_point(pt(point="constructions", valeur_X="c1 D3 relation_personnage_objet", valeur_Y="pas de D3", decision="pas de D3"), None, {}) == (["D3"], "texte")
    assert sa.constructions_du_point(pt(point="constructions", valeur_X="rien", valeur_Y="rien", decision="rien"), None, {}) == ([], "")
    releve = {"constructions": {"fonctions_differentes": [{"declencheurs": "D1", "X": {"id": "c2", "fonctions": ["enumeration"]}, "Y": {"id": "c1", "fonctions": ["variante_alternative"]}}]}}
    assert sa.constructions_du_point(pt(point="c2.fonctions"), releve, {}) == (["D1"], "releve")
    fiches = {"X": {"constructions": [{"id": "c4", "fonctions": ["possession_parente"]}]}, "Y": None, "adjugee": None}
    assert sa.constructions_du_point(pt(point="c4.etendue"), None, fiches) == (["D4"], "fiches")
    assert sa.constructions_du_point(pt(point="l1.phi"), None, fiches) == ([], "")
    assert sa.constructions_de_l_unite({"constructions": [{"fonctions": ["role_apparence"]}, {"fonctions": ["ellipse", "enumeration"]}]}) == ["D1", "D5", "D13"]


# ---------------------------------------------------------------- conservation

def test_verifier_sha256(tmp_path):
    (tmp_path / "a.txt").write_text("alpha", encoding="utf-8")
    (tmp_path / "b.txt").write_text("beta", encoding="utf-8")
    h = lambda s: hashlib.sha256(s.encode()).hexdigest()
    (tmp_path / "SHA256SUMS.txt").write_text("%s  a.txt\n%s  b.txt\n" % (h("alpha"), h("beta")), encoding="utf-8")
    assert sa.verifier_sha256(str(tmp_path)) == (2, 2, [])
    (tmp_path / "b.txt").write_text("BETA", encoding="utf-8")
    ok, total, anom = sa.verifier_sha256(str(tmp_path))
    assert (ok, total) == (1, 2) and anom == ["empreinte différente : b.txt"]
    (tmp_path / "a.txt").unlink()
    assert "absent : a.txt" in sa.verifier_sha256(str(tmp_path))[2]


# ---------------------------------------------------------------- agrégation et chaîne complète sur données fabriquées

def _ecrire(chemin, contenu):
    chemin.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(contenu, (dict, list)):
        contenu = json.dumps(contenu, ensure_ascii=False)
    chemin.write_text(contenu, encoding="utf-8")


def _decision(uid, notation, langue, points, differe=False):
    return {"version_schema": "decision-arbitre/2", "version_guide": "2.1", "unite": {"notation": notation, "langue": langue},
            "arbitre": "A", "premiere": {"chemin": "premiere/%s.json" % uid, "empreinte": "0" * 64},
            "fiches": {"X": "paquets/lot_01/phase2/%s/fiche_X.json" % uid, "Y": "paquets/lot_01/phase2/%s/fiche_Y.json" % uid},
            "points": points, "premiere_differe": {"valeur": differe}, "fiche_adjugee": "adjugees/%s.json" % uid}


@pytest.fixture
def monde(tmp_path):
    d = tmp_path / "dev"
    adj = d / "adjudication"
    _ecrire(adj / "correspondance_xy.tsv", "id\tlot\tX\tY\naaaaaaa1\t01\tE\tF\naaaaaaa2\t01\tF\tE\naaaaaaa3\t01\tE\tF\n")
    _ecrire(d / "lots" / "cle_lots.tsv",
            "id\tnotation\tlangue\tlot\tstrate_tirage\tquota\naaaaaaa1\t98B(X)1\tfr\t01\tS1\tstrate\naaaaaaa2\t11H(Y)2\ten\t01\tS1\tstrate\naaaaaaa3\t43C3\ten\t01\tS1\tstrate\n")
    _ecrire(adj / "releve" / "releve_lot_01.json", {"unites": [
        {"id": "aaaaaaa1", "a_adjuger": True, "constructions": {"fonctions_differentes": []}},
        {"id": "aaaaaaa2", "a_adjuger": True, "constructions": {"fonctions_differentes": []}},
        {"id": "aaaaaaa3", "a_adjuger": True, "constructions": {"fonctions_differentes": []}}]})
    arb = adj / "arbitrage" / "lot_01"
    p1 = [pt(point="constructions", valeur_X="c1 D3", valeur_Y="pas de D3", decision="pas de D3", erreur_de=["Y"]),
          pt(point="marquage:e2", erreur_de=["X"]),
          pt(point="l1.representabilite", decision="non_representable (L5)", erreur_de=["X", "Y"], classement="erreur_des_deux",
             motif="Accord rouvert (O-9 : contraire à un texte explicite).")]
    p2 = [pt(classement="desaccord_de_forme", erreur_de=[]), pt(motif="Point de sorte (O-8).", regles=["R-4"], erreur_de=["X"])]
    _ecrire(arb / "decisions" / "98B(X)1_fr.json", _decision("aaaaaaa1", "98B(X)1", "fr", p1))
    _ecrire(arb / "decisions" / "11H(Y)2_en.json", _decision("aaaaaaa2", "11H(Y)2", "en", p2, differe=True))
    _ecrire(arb / "adjugees" / "aaaaaaa1.json", {"constructions": [{"id": "c1", "fonctions": ["enumeration"]}]})
    _ecrire(arb / "adjugees" / "aaaaaaa2.json", {"constructions": []})
    ent = tmp_path / "entrees"
    _ecrire(ent / "complements_bilans.tsv", "champ\tid\tnotation\tlangue\tpoint_regex\ttexte_regex\texige_sorte\tvaleur\tsource\n")
    _ecrire(ent / "errata_unites.tsv", "erratum\tid\tnotation_regex\tlangue\tnature\tsource\nE-4\t\t11H\\(Y\\)2\t*\tx\tt\n")
    return d, ent


def test_chaine_complete_sur_donnees_fabriquees(monde):
    d, ent = monde
    points, unites, non_tranchees, ctx = sa.construire(str(d), str(ent))
    assert len(points) == 5 and len(unites) == 2
    assert [n["id_unite"] for n in non_tranchees] == ["aaaaaaa3"]           # à adjuger sans décision : non tranchée
    assert ctx["n_a_adjuger"] == 3 and ctx["n_unites"] == 3
    p = points[0]
    assert p["annotateur_fautif"] == "ann_F" and p["constructions_point"] == "D3" and p["constructions_unite"] == "D1"
    assert p["division"] == "9" and p["sous_famille"] == "98"
    assert points[1]["point_marquage"] == "oui" and points[1]["annotateur_fautif"] == "ann_E"
    assert points[2]["cause"] == "limite_langage" and points[2]["accord_rouvert"] == "oui" and points[2]["annotateur_fautif"] == "ann_E+ann_F"
    # unité 2 : la correspondance est inversée (X = F) ; l'erratum E-4 rend la cause incertaine
    assert points[3]["cause"] == "interpretation" and points[3]["cause_incertaine"] == "oui" and "erratum_unite" in points[3]["raisons_incertitude"]
    assert points[4]["annotateur_fautif"] == "ann_F" and points[4]["point_sorte"] == "oui" and points[4]["fonde_sur"] == "regle"
    # agrégats
    par_langue = sa.agreger(points, unites, lambda p: p["langue"], lambda u: u["langue"])
    fr = [r for r in par_langue if r["valeur"] == "fr"][0]
    assert (fr["unites"], fr["points"], fr["points_erreur"], fr["n_limite_langage"], fr["n_erreur_annotateur"]) == (1, 3, 3, 1, 2)
    assert fr["fiches"] == 2 and fr["fiches_entierement_justes"] == 0
    en = [r for r in par_langue if r["valeur"] == "en"][0]
    assert en["points_erreur"] == 1 and en["n_interpretation"] == 1
    ann = {a["annotateur"]: a for a in sa.tableau_annotateurs(points, unites)}
    assert set(ann) == {"ann_E", "ann_F"}
    assert ann["ann_E"]["points_juges"] == 5 and ann["ann_E"]["points_fautifs"] == 2   # X de l'unité 1 : points 2 et 3
    assert ann["ann_F"]["points_fautifs"] == 2 + 1 or ann["ann_F"]["points_fautifs"] == 3
    # fiche entièrement juste : la fiche Y de l'unité 2 (ann_E) n'est désignée par aucun point
    assert ann["ann_E"]["fiches_justes"] == 1 and ann["ann_E"]["unites"] == 2
    croise = sa.croise_langue_cause(points)
    assert sum(r["n"] for r in croise if r["langue"] == "fr") == 3
    # direct : un seul point de construction
    constr = sa.agreger([p for p in points if p["type_point"] == "constructions"], unites, lambda p: p["constructions_point"].split("+"), None, multi=True)
    assert constr[0]["valeur"] == "D3" and constr[0]["unites"] is None


def test_chaine_ecrit_les_sorties(monde, tmp_path):
    d, ent = monde
    # kappa_existants lit lots/accord : on fabrique le minimum
    base = d / "lots" / "accord"
    ic = {"bas": 0.1, "haut": 0.9}
    res = {"n_unites": 3, "fonction": {"avec_D8": {"ensembles_egaux": {"kappa": 0.5, "ic95_bootstrap_unites": ic}},
                                       "sans_D8": {"ensembles_egaux": {"kappa": 0.4}}},
           "representabilite": {"premiere_lecture": {"kappa": 0.6, "ic95_bootstrap_unites": ic}},
           "ambiguite": {"kappa": 0.7, "ic95_bootstrap_unites": ic}}
    for nom in ["lot_%02d" % i for i in range(1, 11)] + ["combine_01_10"]:
        _ecrire(base / nom / "resultats_accord_lots_v21.json", res)
    for rel in ("lots/annotations_initiales", "lots", "adjudication"):
        dossier = d / rel
        dossier.mkdir(parents=True, exist_ok=True)
        (dossier / "f.txt").write_text(rel, encoding="utf-8")
        (dossier / "SHA256SUMS.txt").write_text("%s  f.txt\n" % hashlib.sha256(rel.encode()).hexdigest(), encoding="utf-8")
    _ecrire(ent / "controle_bilans.tsv", "lot\taccords_rouverts_bilan\tancrage_k_bilan\tancrage_n_bilan\tpoints_bilan\tsource\n01\t1\t3\t5\t5\tt\n")
    sortie = tmp_path / "sortie"
    sa.ecrire_tout(str(d), str(ent), str(sortie), None)
    for nom in ("points.csv", "points_incertains.csv", "SYNTHESE.md", "synthese_annotateur.csv", "croise_langue_cause.csv", "conservation.txt"):
        assert (sortie / nom).is_file(), nom
    with open(sortie / "points.csv", encoding="utf-8") as f:
        lignes = list(csv.DictReader(f))
    assert len(lignes) == 5 and lignes[0]["annotateur_fautif"] == "ann_F"
    assert "aucune" in (sortie / "conservation.txt").read_text(encoding="utf-8")
    md = (sortie / "SYNTHESE.md").read_text(encoding="utf-8")
    assert "unités non tranchées" in md.lower() or "Non tranchées" in md
    assert "aaaaaaa3" in md
