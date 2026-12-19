"""Tests de comparer_x0.py (pytest). Données synthétiques minuscules : aucune donnée réelle, aucun moteur."""
import copy
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import comparer_x0 as X  # noqa: E402


# ---------------------------------------------------------------------------------------------------------------------
# Fabrique de documents et de dossiers au format de executer.py
# ---------------------------------------------------------------------------------------------------------------------
def code(notation, statut="conditionnel", preuves=("p1",)):
    return {"notation": notation, "complet": True, "usage": {"classe": "exploratoire"},
            "satisfaction": {"necessaire": True, "statut": statut,
                             "preuves": [{"terme": f"preuve('{notation}',[graphe('a1b2c3d4e5f60718293a4b5c6d7e8f9012345678')],{p})", "verificateur": "accepte", "referents": {}} for p in preuves]}}


def brut(doc_id, codes=(), *, complet=True, interruption=None, diag=None, protocole="1.4", regles="r1", base="b1", figure=None,
         couts=None, reglages=None):
    b = {"codes": [copy.deepcopy(c) for c in codes], "complet": complet, "complet_diagnostic": diag is None, "couts_ms": couts or {"lecture": 1.0},
         "diagnostic": None, "document": doc_id, "ecartes": [], "erreur": None, "interruption": interruption,
         "interruption_diagnostique": diag, "protocole": protocole, "qualification": "q", "raisonneur": "noyau-0.4",
         "versions": {"analyseur": "a", "base": base, "k": "k", "regles": regles, "reglages": reglages or {"budget": 300000, "delai_ms": 30000}}}
    if figure:
        b["figure"] = figure
    return b


def graphe(doc_id, texte="La description.", empreinte="a1b2c3d4e5f60718293a4b5c6d7e8f9012345678", faits=(), fin_titre=0):
    return {"id": doc_id, "empreinte": empreinte, "erreur_entree": None, "erreur_graphe": None, "fin_titre": fin_titre, "genre": "description",
            "langue": "fr", "graphe": [{"f": "texte", "a": [texte]}] + list(faits)}


def ecrire(chemin: Path, lignes):
    chemin.parent.mkdir(parents=True, exist_ok=True)
    chemin.write_text("".join(json.dumps(l, ensure_ascii=False) + "\n" for l in lignes), encoding="utf-8")


def faire_dossier(racine: Path, nom: str, configs: dict, *, termine=True, sha="s", reglages=None, entrees=None, graphes=None,
                  d0=False, empreinte_d0=None) -> Path:
    """configs : {config: {ligne_id: brut}}. graphes : {config: {ligne_id: graphe}}. d0 : écrit aussi graphes_d0/ (A5) : un document
    ``figure`` y porte erreur_graphe « sans_description » ; sinon l'empreinte est ``empreinte_d0`` (défaut : celle de graphes/)."""
    d = racine / nom
    d.mkdir(parents=True, exist_ok=True)
    resultats = []
    for cfg, docs in configs.items():
        ecrire(d / "brut" / "M0" / f"{cfg}.jsonl", list(docs.values()))
        for lid, b in docs.items():
            resultats.append({"mode": "M0", "config": cfg, "ligne_id": lid, "document": b["document"], "statut": "execute", "erreur": None,
                              "complet": b["complet"], "interruption": b["interruption"]})
        g = (graphes or {}).get(cfg, {lid: graphe(b["document"]) for lid, b in docs.items()})
        ecrire(d / "graphes" / "M0" / f"{cfg}.jsonl", list(g.values()))
        if d0:
            gd0 = []
            for lid, b in docs.items():
                if b.get("figure"):
                    gd0.append({"id": b["document"], "empreinte": None, "erreur_entree": None, "erreur_graphe": "sans_description", "fin_titre": 0, "graphe": None})
                else:
                    x = copy.deepcopy(g.get(lid) or graphe(b["document"]))
                    if empreinte_d0:
                        x["empreinte"] = empreinte_d0
                    gd0.append(x)
            ecrire(d / "graphes_d0" / "M0" / f"{cfg}.jsonl", gd0)
        if entrees and cfg in entrees:
            ecrire(d / "entrees" / f"{cfg}.jsonl", list(entrees[cfg].values()))
    if termine:
        ecrire(d / "resultats.jsonl", resultats)
        (d / "manifeste.json").write_text(json.dumps({"code": {"sha": sha}, "options": {"modes": ["M0"], "configs": list(configs)},
                                                      "entree": {"sha256": "00" * 32}, "reglages_effectifs": reglages or {"budget": 300000, "delai_ms": 30000},
                                                      "anomalies": [], "code_de_sortie": 0}), encoding="utf-8")
    return d


def doc(lid, config, **kw):
    return {lid: brut(f"{lid}::{config}", **kw)}


def D(chemin, nom="t"):
    return X.Dossier(chemin, nom=nom)


# ---------------------------------------------------------------------------------------------------------------------
# comparer_figure
# ---------------------------------------------------------------------------------------------------------------------
def un_doc(b, g=None):
    return {"ligne_id": "l", "document": b["document"], "statut": "execute", "brut": b, "graphe": g or graphe(b["document"]), "entree": None}


def test_document_identique():
    b1 = brut("l::C1", [code("11H"), code("25F")])
    b2 = brut("l::C2", [code("11H"), code("25F")], protocole="1.4", couts={"lecture": 99.0})   # les durées ne comptent pas
    assert X.comparer_figure(un_doc(b1), un_doc(b2)) == []


def test_code_en_plus():
    b1 = brut("l::C1", [code("11H")])
    b2 = brut("l::C2", [code("11H"), code("25F", statut="candidat")])
    d = X.comparer_figure(un_doc(b1), un_doc(b2), "C1", "C2")
    assert len(d) == 1
    assert d[0]["categorie"] == "code_seul" and d[0]["element"] == "25F"
    assert "côté C2 seulement" in d[0]["detail"] and "candidat" in d[0]["detail"]


def test_statut_preuve_empreinte_et_declarations_exclues():
    b1 = brut("l::C1", [code("11H")])
    b2 = brut("l::C2", [code("11H", statut="incomplet", preuves=("p1", "p2"))])
    b2["declarations"] = {"titre": "Un titre"}          # exclu de la sortie de figure (protocole 1.4)
    d = X.comparer_figure(un_doc(b1, graphe("l::C1", empreinte="h1")), un_doc(b2, graphe("l::C2", empreinte="h2")))
    assert sorted(x["categorie"] for x in d) == ["empreinte", "preuves", "statut"]


def test_assertion_mixte_est_detectee():
    faits = [{"f": "modalite", "a": ["e_1_3", "titre"]}, {"f": "modalite", "a": ["e_1_10", "affirme"]}, {"f": "modalite", "a": ["r_1_10", "affirme"]},
             {"f": "relation", "a": ["r_1_10", "e_1_3", "in", "e_1_10", "p_1_10"]}]
    b = brut("l::C2", [])
    d = X.comparer_figure(un_doc(brut("l::C1", [])), un_doc(b, graphe("l::C2", faits=faits)))
    assert [(x["categorie"], x["element"]) for x in d if x["categorie"] == "assertion_mixte"] == [("assertion_mixte", "r_1_10")]


# ---------------------------------------------------------------------------------------------------------------------
# Interruption (amendement A1)
# ---------------------------------------------------------------------------------------------------------------------
def test_interruption_separee_au_passage_1(tmp_path):
    inter = {"cause": "delai", "phase": "verification"}
    c1 = {**doc("a", "C1", codes=[code("34F")]), **doc("b", "C1", codes=[code("11H")])}
    c2 = {**doc("a", "C2", codes=[code("34F", statut="incomplet")], complet=False, interruption=inter),
          **doc("b", "C2", codes=[code("11H")])}
    c1["a"]["complet"] = False
    c1["a"]["interruption"] = inter
    p = D(faire_dossier(tmp_path, "p", {"C1": c1, "C2": c2}))
    r = X.k1_passage(p, {})["C2"]
    assert r["evaluable"] and r["n_interrompus"] == 1
    assert r["interrompus"][0]["ligne"] == "a" and r["interrompus"][0]["phases"] == ["verification"]
    assert r["n_ecarts_non_interrompus"] == 0 and r["n_ecarts_interrompus"] == 1
    assert X.rejets_k1(r) == (0, [])                        # passage 1 : le document interrompu ne rejette pas (A1)
    # passage 2 sans délai (A4) : interrompu par délai = à part ; interrompu par le budget = l'égalité reste exigée
    assert X.rejets_k1(X.k1_passage(p, {}, "budget_sans_delai")["C2"]) == (0, [])
    inter_b = {"cause": "budget", "phase": "verification"}
    c1b = {**doc("a", "C1", codes=[code("34F")], complet=False, interruption=inter_b)}
    c2b = {**doc("a", "C2", codes=[code("34F", statut="incomplet")], complet=False, interruption=inter_b)}
    pb = D(faire_dossier(tmp_path, "pb", {"C1": c1b, "C2": c2b}))
    assert X.rejets_k1(X.k1_passage(pb, {}, "budget_sans_delai")["C2"]) == (1, ["a"])
    assert X.rejets_k1(X.k1_passage(pb, {}, "complet")["C2"]) == (0, [])
    # les autres configurations ne sont pas fournies : non évaluables, pas ignorées
    assert not X.k1_passage(p, {})["C2-perm"]["evaluable"]


def test_interruption_diagnostique_seule_est_une_interruption():
    b = brut("l::C1", [], diag={"cause": "delai", "necessaires_interrompues": 12})
    i = X.etat_interruption(b)
    assert i["interrompu"] and i["phase"] == "diagnostique" and i["cause_diagnostique"] == "delai" and not i["decisionnelle"]


# ---------------------------------------------------------------------------------------------------------------------
# K2, K3, K4
# ---------------------------------------------------------------------------------------------------------------------
def test_k2(tmp_path):
    ok = {**doc("a", "C3", figure="sans_description"), **doc("b", "C3", figure="sans_description")}
    mauvais = {**doc("a", "C3", figure="sans_description"), **doc("b", "C3", codes=[code("11H")])}
    assert X.k2_config(D(faire_dossier(tmp_path, "ok", {"C3": ok})), "C3", 2)["conforme"]
    r = X.k2_config(D(faire_dossier(tmp_path, "mauvais", {"C3": mauvais})), "C3", 2)
    assert not r["conforme"] and r["n_codes"] == 1
    sans_motif = {**doc("a", "C3"), **doc("b", "C3")}
    assert not X.k2_config(D(faire_dossier(tmp_path, "sm", {"C3": sans_motif})), "C3", 2)["conforme"]       # pas de motif écrit
    assert not X.k2_config(D(faire_dossier(tmp_path, "ok2", {"C3": ok})), "C3", 3)["conforme"]              # 3 lignes attendues, 2 trouvées


def test_k3_champs_exclus_et_autres_champs(tmp_path):
    a = {**doc("a", "C1", codes=[code("11H")], protocole="1.3", regles="r_avant", base="base_r3", couts={"lecture": 5.0})}
    b = {**doc("a", "C1", codes=[code("11H")], protocole="1.4", regles="r_apres", base="base_d0", couts={"lecture": 9.0})}
    da, db = D(faire_dossier(tmp_path, "av", {"C1": a})), D(faire_dossier(tmp_path, "ap", {"C1": b}))
    r = X.k3_passage(da, db, "C1", "complet")
    assert r["n_identiques"] == 1 and r["n_ecarts"] == 0
    assert r["champs_exclus"]["protocole"] == {"avant": ['"1.3"'], "apres": ['"1.4"']}
    assert r["champs_exclus"]["versions.regles"]["apres"] == ['"r_apres"']
    assert r["champs_exclus"]["versions.base"]["avant"] == ['"base_r3"']
    assert r["champs_exclus"]["couts_ms"]["par_ligne"]["a"] == {"avant": {"lecture": 5.0}, "apres": {"lecture": 9.0}}
    # un autre champ de versions (ici k) rejette ; un champ ajouté (figure) aussi
    b["a"]["versions"]["k"] = "autre"
    b["a"]["figure"] = "sans_description"
    db2 = D(faire_dossier(tmp_path, "ap2", {"C1": b}))
    r2 = X.k3_passage(da, db2, "C1", "complet")
    chemins = sorted(f["chemin"] for f in r2["ecarts"][0]["feuilles"])
    assert r2["n_ecarts_rejetant"] == 1 and chemins == ["figure", "versions.k"]


def test_k4_modalite_titre_et_preuve_sur_titre(tmp_path):
    faits = [{"f": "modalite", "a": ["e_1_1", "titre"]}, {"f": "modalite", "a": ["e_2_5", "affirme"]},
             {"f": "entite", "a": ["e_1_1", "nom_propre", "pn_1_1_1"]}, {"f": "entite", "a": ["e_2_5", "peau", "pn_2_5_5"]}]
    p_titre = {"terme": "preuve('11H',[],figuration,[v(e_9_9)-e_1_1],[j([1],type(v(e_9_9),x),appui(e_1_1,e_1_1,pn_1_1_1,chemin(abel,[1])))],[])",
               "verificateur": "accepte", "referents": {"e_9_9": "e_1_1"}}
    p_desc = {"terme": "preuve('25F',[],figuration,[v(e_9_9)-e_2_5],[j([1],type(v(e_9_9),x),appui(e_2_5,e_2_5,pn_2_5_5,chemin(peau,[1])))],[])",
              "verificateur": "accepte", "referents": {"e_9_9": "e_2_5"}}
    c = code("11H")
    c["satisfaction"]["preuves"] = [p_titre, p_desc]
    docs = {"a": brut("a::C2", [c])}
    d = D(faire_dossier(tmp_path, "k4", {"C2": docs}, graphes={"C2": {"a": graphe("a::C2", faits=faits, fin_titre=5)}}))
    cpt = X.k4_dossier(d)["configs"]["C2"]["compteurs"]
    assert cpt["preuves"] == 2 and cpt["preuves_appuyees_titre"] == 1 and cpt["assertions_modalite_titre"] == 1
    # une preuve qui ne cite que la description : 0
    c["satisfaction"]["preuves"] = [p_desc]
    d2 = D(faire_dossier(tmp_path, "k4b", {"C2": {"a": brut("a::C2", [c])}},
                         graphes={"C2": {"a": graphe("a::C2", faits=[f for f in faits if f["a"][0] != "e_1_1"] + [{"f": "modalite", "a": ["e_1_1", "affirme"]}])}}))
    cpt2 = X.k4_dossier(d2)["configs"]["C2"]["compteurs"]
    assert cpt2.get("preuves_appuyees_titre", 0) == 0 and cpt2.get("assertions_modalite_titre", 0) == 0


# ---------------------------------------------------------------------------------------------------------------------
# Dossier absent, inachevé, provenance
# ---------------------------------------------------------------------------------------------------------------------
def test_dossier_absent_et_inacheve(tmp_path):
    ok, raison = D(tmp_path / "nexiste_pas").etat()
    assert not ok and "absent" in raison
    faire_dossier(tmp_path, "enc", {"C1": doc("a", "C1")}, termine=False)       # ni manifeste ni resultats : exécution en cours
    ok, raison = D(tmp_path / "enc").etat()
    assert not ok and "non terminée" in raison
    d = faire_dossier(tmp_path, "mauvais_code", {"C1": doc("a", "C1")}, sha="autre")
    ok, raison = X.Dossier(d, sha_code="attendu").etat()
    assert not ok and "attendu" in raison


def monde(tmp_path, cote, c2_apres=None, avec_apres=True):
    """Un mini-monde : 2 lignes, tous les dossiers d'un côté. Retourne {passage: {role: chemin}}."""
    res = {}
    for p in X.PASSAGES:
        res[p] = {}
        for role in ("principal", "perm", "langue"):
            if p == "contraint" and cote == "avant" and role != "principal":
                res[p][role] = None
                continue
            nom = f"{cote}_{p}_{role}"
            if cote == "apres" and not avec_apres:
                res[p][role] = tmp_path / nom
                continue
            c1 = {**doc("a", "C1", codes=[code("11H")]), **doc("b", "C1", codes=[code("25F")])}
            c2 = copy.deepcopy(c1)
            for l, b in c2.items():
                b["document"] = f"{l}::C2"
            configs = {"C2": c2} if role != "principal" else {"C1": c1, "C2": c2,
                                                              "C3": {**doc("a", "C3", figure="sans_description"), **doc("b", "C3", figure="sans_description")},
                                                              "C5": {**doc("a", "C5", figure="sans_description"), **doc("b", "C5", figure="sans_description")},
                                                              "C4": {**doc("a", "C4", codes=[code("31A")]), **doc("b", "C4", codes=[code("31B")])}}
            if role != "principal":
                # C1 de la même exécution : l'exécution « perm/langue » ne produit que C2 ; la référence est celle du principal
                pass
            res[p][role] = faire_dossier(tmp_path, nom, configs, d0=(cote == "apres"))
    return res


def test_tout_absent_donne_non_evaluable_jamais_un_succes(tmp_path):
    ch = {"avant": monde(tmp_path, "avant"), "apres": monde(tmp_path, "apres", avec_apres=False)}
    rap = X.evaluer(ch, n_attendu=2, controles=False, avec_k5=False)
    assert {k: v["verdict"] for k, v in rap["verdicts"].items()} == {k: "non évaluable" for k in ("K1", "K2", "K3", "K4", "K5", "K6")}
    assert any("absent" in a for a in rap["alertes"])


def test_monde_identique_atteint(tmp_path):
    ch = {"avant": monde(tmp_path, "avant"), "apres": monde(tmp_path, "apres")}
    rap = X.evaluer(ch, n_attendu=2, controles=False, avec_k5=False)
    assert set(rap["k1"]["apres"]) == set(X.PASSAGES) and "budget_sans_delai" in rap["k3"]
    v = {k: x["verdict"] for k, x in rap["verdicts"].items()}
    assert v["K1"] == "atteint" and v["K2"] == "atteint" and v["K3"] == "atteint" and v["K4"] == "atteint" and v["K6"] == "atteint"
    assert v["K5"] == "non évaluable"                       # K5 non demandé : pas un succès
    pj, pm = X.ecrire_rapports(rap, tmp_path / "rapports")
    assert "K1" in pm.read_text(encoding="utf-8") and json.loads(pj.read_text(encoding="utf-8"))["verdicts"]["K1"]["verdict"] == "atteint"


def test_monde_avec_ecart_k1_rejette(tmp_path):
    ap = monde(tmp_path, "apres")
    # un code en plus dans C2 après, passage 1, document non interrompu
    d = Path(ap["complet"]["principal"])
    lignes = [json.loads(l) for l in (d / "brut" / "M0" / "C2.jsonl").read_text(encoding="utf-8").splitlines()]
    lignes[0]["codes"].append(code("99Z"))
    ecrire(d / "brut" / "M0" / "C2.jsonl", lignes)
    rap = X.evaluer({"avant": monde(tmp_path, "avant"), "apres": ap}, n_attendu=2, controles=False, avec_k5=False)
    assert rap["verdicts"]["K1"]["verdict"] == "non atteint"
    ec = rap["k1"]["apres"]["complet"]["C2"]["ecarts"]
    assert [(e["ligne"], e["categorie"], e["element"]) for e in ec] == [("a", "code_seul", "99Z")]


def test_determinisme(tmp_path):
    ch = {"avant": monde(tmp_path, "avant"), "apres": monde(tmp_path, "apres")}
    a = json.dumps(X.evaluer(ch, n_attendu=2, controles=False, avec_k5=False), sort_keys=True)
    b = json.dumps(X.evaluer(ch, n_attendu=2, controles=False, avec_k5=False), sort_keys=True)
    assert a == b


def test_c3_c5_sans_graphe_ni_preuve_ne_plante_pas_et_n_est_pas_un_ecart(tmp_path):
    figure = {**doc("a", "C3", figure="sans_description"), **doc("b", "C3", figure="sans_description")}
    c5 = {**doc("a", "C5", figure="sans_description"), **doc("b", "C5", figure="sans_description")}
    d = D(faire_dossier(tmp_path, "sg", {"C3": figure, "C5": c5}, graphes={"C3": {}, "C5": {}}))
    assert X.k2_config(d, "C3", 2)["conforme"] and X.k2_config(d, "C5", 2)["conforme"]
    k4 = X.k4_dossier(d)
    assert k4["evaluable"] and not k4["configs"]["C3"]["lignes_sans_graphe_bloquant"]
    # fichier de graphes entièrement absent
    (d.chemin / "graphes" / "M0" / "C3.jsonl").unlink()
    d2 = D(d.chemin)
    assert X.k4_dossier(d2)["configs"]["C3"]["compteurs"]["graphes_absents"] == 2
    assert X.verdict_k4({"principal": X.k4_dossier(d2)}, {})["verdict"] == "atteint"


def test_reglages_inattendus_rendent_le_dossier_inutilisable(tmp_path):
    d = faire_dossier(tmp_path, "r", {"C1": doc("a", "C1")}, reglages={"budget": 50000, "delai_ms": 30000})
    ok, raison = X.Dossier(d, reglages_attendus=X.REGLAGES_ATTENDUS["budget_sans_delai"]).etat()
    assert not ok and "3600000" in raison
    assert X.Dossier(d, reglages_attendus=X.REGLAGES_ATTENDUS["budget"]).etat()[0]


def test_k5_c1_hors_verdict():
    def r5(c3_apres, c1_apres):
        def cote(c3, c1):
            return {"non_evaluable": {}, "passages": {"complet": {"C3": {"conditionnel_ou_plus": {"jugees": c3}}, "C1": {"conditionnel_ou_plus": {"jugees": c1}}}}}
        return {"evaluable": True, "cotes": {"avant": cote(82, 21), "apres": cote(c3_apres, c1_apres)}}
    assert X.verdict_k5(r5(0, 21))["verdict"] == "atteint"
    v = X.verdict_k5(r5(0, 20))
    assert v["verdict"] == "atteint" and "ÉCART SIGNALÉ" in v["raison"]
    assert X.verdict_k5(r5(3, 21))["verdict"] == "non atteint"


def D0(chemin, nom="d0"):
    return X.Dossier(chemin, nom=nom, graphes_verdict="graphes_d0")


def _paire(tmp_path, nom, empreinte_d0=None, d0=True):
    c1 = {**doc("a", "C1", codes=[code("11H")])}
    c2 = {**doc("a", "C2", codes=[code("11H")])}
    return D0(faire_dossier(tmp_path, nom, {"C1": c1, "C2": c2}, d0=d0, empreinte_d0=empreinte_d0))


def test_a5_graphes_d0_font_verdict_et_fidelite_ok(tmp_path):
    p = _paire(tmp_path, "ok")
    r = X.k1_passage(p, {})["C2"]
    assert r["evaluable"] and r["n_non_evaluables"] == 0 and r["n_ecarts"] == 0
    # le graphe de verdict est celui de graphes_d0, pas celui de graphes/ (qui porterait le titre)
    (p.chemin / "graphes" / "M0" / "C2.jsonl").write_text(json.dumps(graphe("a::C2", empreinte="avec_titre")) + "\n", encoding="utf-8")
    p2 = D0(p.chemin)
    assert X.k1_passage(p2, {})["C2"]["n_ecarts"] == 0                      # verdict : graphes_d0
    constat = X.k1_passage(p2, {}, "complet", "graphe_r3")["C2"]            # constat r3-1 : l'écart apparaît, sans verdict
    assert constat["par_categorie"].get("empreinte") == 1


def test_a5_ecart_de_fidelite_rend_k1_et_k4_non_evaluables(tmp_path):
    p = _paire(tmp_path, "infidele", empreinte_d0="autre_empreinte")        # l'empreinte de graphes_d0 diffère du graphe(H) des preuves
    assert "autre_empreinte" in p.docs("C2")["a"]["fidelite_ecart"]
    r = X.k1_passage(p, {})["C2"]
    assert r["n_non_evaluables"] == 1 and r["non_evaluables"][0]["ligne"] == "a"
    assert r["n_ecarts"] == 0                                               # rien n'est compté sur le graphe de ce document
    k1 = {"complet": {"C2": r, "C2-perm": r, "C2-langue": r}, "budget_sans_delai": {"C2": r, "C2-perm": r, "C2-langue": r}}
    assert X.verdict_k1(k1)["verdict"] == "non évaluable"
    k4 = X.k4_dossier(p)["configs"]["C2"]
    assert k4["non_evaluables"][0]["ligne"] == "a" and k4["compteurs"].get("preuves", 0) == 0
    assert X.verdict_k4({"principal": X.k4_dossier(p)}, {})["verdict"] == "non évaluable"


def test_a5_graphes_d0_absents_non_evaluable(tmp_path):
    p = _paire(tmp_path, "sans_d0", d0=False)
    assert not X.k1_passage(p, {})["C2"]["evaluable"]
    assert "graphes_d0" in X.k1_passage(p, {})["C2"]["raison"]
    assert not X.k4_dossier(p)["evaluable"]


def test_a5_un_ecart_reel_reste_un_rejet_malgre_un_document_non_evaluable(tmp_path):
    c1 = {**doc("a", "C1", codes=[code("11H")]), **doc("b", "C1", codes=[code("25F")])}
    c2 = {**doc("a", "C2", codes=[code("11H")]), **doc("b", "C2", codes=[code("25F"), code("99Z")])}
    p = D0(faire_dossier(tmp_path, "mixte", {"C1": c1, "C2": c2}, d0=True))
    r = X.k1_passage(p, {})["C2"]
    ok = {"complet": {"C2": r, "C2-perm": r, "C2-langue": r}, "budget_sans_delai": {"C2": r, "C2-perm": r, "C2-langue": r}}
    assert X.verdict_k1(ok)["verdict"] == "non atteint"


def test_graphe_h_sans_guillemets_forme_reelle(tmp_path):
    """Prolog écrit graphe(ed39…) sans guillemets quand le hachage commence par une lettre, graphe('5549…') quand il commence par un chiffre."""
    h_lettre, h_chiffre = "ed39609435f721a559a1c5fb007a9089769dad84", "55495f3404485400fb664744461a1664769a2d1c"
    assert X.RX_GRAPHE.findall(f"preuve('11D3',[noyau('n'),graphe({h_lettre}),langues(en,en)],figuration)") == [h_lettre]
    assert X.RX_GRAPHE.findall(f"preuve('11D3',[noyau('n'),graphe('{h_chiffre}'),langues(fr,fr)],figuration)") == [h_chiffre]
    for h in (h_lettre, h_chiffre):
        c = code("11D3")
        q = f"'{h}'" if h[0].isdigit() else h
        c["satisfaction"]["preuves"] = [{"terme": f"preuve('11D3',[noyau('n'),graphe({q}),langues(en,en)],figuration)", "verificateur": "accepte"}]
        b = {"x": brut("x::C1", [c])}
        d = D0(faire_dossier(tmp_path, f"f_{h[:2]}", {"C1": b}, graphes={"C1": {"x": graphe("x::C1", empreinte=h)}}, d0=True))
        assert d.docs("C1")["x"]["fidelite_ecart"] is None
    # un vrai écart est toujours détecté pour la forme sans guillemets
    c = code("11D3")
    c["satisfaction"]["preuves"] = [{"terme": f"preuve('11D3',[graphe({h_lettre})],figuration)", "verificateur": "accepte"}]
    d = D0(faire_dossier(tmp_path, "ecart_l", {"C1": {"x": brut("x::C1", [c])}}, graphes={"C1": {"x": graphe("x::C1", empreinte=h_chiffre)}}, d0=True))
    assert h_lettre in d.docs("C1")["x"]["fidelite_ecart"]
