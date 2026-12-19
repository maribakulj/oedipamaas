#!/usr/bin/env python3
"""Tests de comparer_etalon.py, écrits d'après la spécification (REGLE_ETALON.md § 3, option A ; R3_PROTOCOLE.md §§ 3, 3 bis, 4 ;
demande de la phase R3). Les valeurs attendues sont posées à la main sur un étalon FABRIQUÉ ; l'étalon gelé n'est lu (en lecture seule)
que pour les tests du tirage et du contrôle d'empreinte. Aucun test n'est désactivé.

Lancer : python3 -m pytest -q test_comparer.py
"""
from __future__ import annotations

import copy
import json
import sys
from pathlib import Path

import pytest

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parent))
import comparer_etalon as ce  # noqa: E402

comparaison, ic, construire = ce.importer_reference()


# ---------------------------------------------------------------------------------------------------------------------
# Étalon fabriqué (notations réelles d'Iconclass pour que les ancêtres soient ceux de la copie locale)
# ---------------------------------------------------------------------------------------------------------------------
def fab() -> dict:
    return {
        "cas": "fab-F1", "langues": ["fr", "en"],
        "codes_figure": [
            {"notation": "33B6", "rang": "theme", "certitude": "moyenne"},
            {"notation": "31D16", "rang": "motif", "certitude": "haute"},
            {"notation": "45C13", "rang": "motif", "certitude": "basse"},
        ],
        "codes_figure_fermeture": [
            {"notation": "33B", "implique_par": ["33B6"], "certitude": "moyenne"},
            {"notation": "31D1", "implique_par": ["31D16"], "certitude": "haute"},
            {"notation": "31D", "implique_par": ["31D16"], "certitude": "haute"},
        ],
        "codes_sujet": [{"notation": "71C131", "certitude": "moyenne"}],
        "codes_sujet_fermeture": [{"notation": "71C13", "implique_par": ["71C131"], "certitude": "moyenne"}],
        "codes_interdits_figure": [
            {"notation": "71C131", "erreur": "identification_par_titre", "certitude": "haute", "portee": "descendants"},
            {"notation": "71C1313", "erreur": "transfert_recit_vers_figure", "certitude": "haute", "portee": "descendants"},
            {"notation": "44B", "erreur": "autre", "certitude": "haute", "portee": "exacte"},
            {"notation": "73D6", "erreur": "accomplissement_presume", "certitude": "basse", "portee": "descendants"},
        ],
    }


@pytest.fixture(scope="module")
def ev():
    f = fab()
    return ce.Evaluateur({"complet": {"fab-F1": f}, "sans_dependances": {"fab-F1": f}}, comparaison, ic, construire)


# ---------------------------------------------------------------------------------------------------------------------
# Classes (option A, § 3 de la règle)
# ---------------------------------------------------------------------------------------------------------------------
def test_classe_exact(ev):
    assert ev.classe("complet", "fab-F1", "33B6") == ("exact", "moyenne")
    assert ev.classe("complet", "fab-F1", "31D16") == ("exact", "haute")


def test_classe_generalisation(ev):
    assert ev.classe("complet", "fab-F1", "33B") == ("generalisation", "moyenne")
    assert ev.classe("complet", "fab-F1", "31D1") == ("generalisation", "haute")


def test_classe_interdit_portee_descendants(ev):
    assert ev.classe("complet", "fab-F1", "71C131")[0] == "interdit:identification_par_titre"
    assert ev.classe("complet", "fab-F1", "71C1312")[0] == "interdit:identification_par_titre"   # descend de 71C131


def test_classe_interdit_portee_exacte(ev):
    assert ev.classe("complet", "fab-F1", "44B")[0] == "interdit:autre"
    # portée exacte : un descendant de 44B n'est pas interdit ; sans base ancêtre, il est hors étalon
    assert ev.classe("complet", "fab-F1", "44B1") == ("hors_etalon", None)


def test_classe_interdit_le_plus_specifique(ev):
    # 71C131311 descend de 71C131 (identification_par_titre) et de 71C1313 (transfert_recit_vers_figure) : le plus spécifique l'emporte
    assert ev.classe("complet", "fab-F1", "71C131311")[0] == "interdit:transfert_recit_vers_figure"
    assert ev.classe("complet", "fab-F1", "71C13131")[0] == "interdit:transfert_recit_vers_figure"
    assert ev.classe("complet", "fab-F1", "71C1313")[0] == "interdit:transfert_recit_vers_figure"


def test_classe_surspecification(ev):
    assert ev.classe("complet", "fab-F1", "31D161") == ("surspecification", "haute")   # plus spécifique que la base 31D16
    assert ev.classe("complet", "fab-F1", "33B60")[0] == "surspecification"


def test_classe_hors_etalon(ev):
    assert ev.classe("complet", "fab-F1", "25F29") == ("hors_etalon", None)


def test_ordre_des_classes_exact_avant_interdit_et_interdit_avant_surspecification(ev):
    f = fab()
    f["codes_interdits_figure"].append({"notation": "31D16", "erreur": "autre", "certitude": "haute", "portee": "descendants"})
    assert comparaison.classe("31D16", f)[0] == "exact"                   # 1. exact, avant interdit
    assert comparaison.classe("31D161", f)[0] == "interdit:autre"          # 3. interdit, avant 4. surspécification


def test_certitude_basse_exclue_des_juges(ev):
    S = ev.comptes("complet", "fab-F1", {"45C13", "73D6", "33B6"}, controle=False)
    # 45C13 : base de certitude basse ; 73D6 : interdit de certitude basse ; seuls les codes de certitude non basse sont jugés
    assert (S["n"], S["juges"], S["non_juges"]) == (3, 1, 2)
    assert S["nj:exact"] == 1 and S["nj:interdit:accomplissement_presume"] == 1
    assert ce.valeurs(S)["P_stricte"] == 1.0


# ---------------------------------------------------------------------------------------------------------------------
# Précisions, rappels, options B et C
# ---------------------------------------------------------------------------------------------------------------------
def test_precisions_a_la_main(ev):
    codes = {"33B6", "31D16", "33B", "71C131", "31D161", "25F29", "45C13"}
    S = ev.comptes("complet", "fab-F1", codes)
    v = ce.valeurs(S)
    # jugés = 6 (45C13 non jugé) ; corrects : 33B6, 31D16, 33B = 3 ; hors étalon : 25F29 = 1
    assert S["juges"] == 6 and S["correct"] == 3 and S["hors"] == 1
    assert v["P_stricte"] == pytest.approx(3 / 6)
    assert v["P_juges"] == pytest.approx(3 / 5)
    # option B : seule la classe exact est juste (33B6, 31D16)
    assert v["P_exacte"] == pytest.approx(2 / 6)
    assert v["R_exact"] == pytest.approx(2 / 2)


def test_rappel_par_implication(ev):
    # 33B est plus général que la base 33B6 : il ne la retrouve pas ; 31D161 est plus spécifique que 31D16 : il la retrouve
    S = ev.comptes("complet", "fab-F1", {"33B", "31D161"}, controle=False)
    v = ce.valeurs(S)
    assert (S["bases"], S["trouv"]) == (2, 1)       # la base 45C13, de certitude basse, n'est pas au rappel
    assert v["R"] == pytest.approx(0.5)
    assert (S["bases_theme"], S["trouv_theme"]) == (1, 0) and v["R_theme"] == 0.0
    assert v["R_exact"] == 0.0                      # aucune base produite à l'identique
    S = ev.comptes("complet", "fab-F1", {"33B6", "31D16"}, controle=False)
    assert ce.valeurs(S)["R"] == 1.0 and ce.valeurs(S)["R_theme"] == 1.0


def test_hierarchique_a_la_main(ev):
    # A = {33B6, 33B} (fermeture : ancêtres d'au moins 3 caractères) ; B = {33B6, 33B, 31D16, 31D1, 31D} (45C13, basse, hors B)
    S = ev.comptes("complet", "fab-F1", {"33B6"})
    assert (S["hA"], S["hB"], S["hAB"]) == (2, 5, 2)
    v = ce.valeurs(S)
    assert v["hP"] == 1.0 and v["hR"] == pytest.approx(2 / 5)


def test_comptes_controles_contre_comparaison_mesure(ev):
    # l'outil lève Escalade si ses rapports diffèrent de comparaison.mesure ; ici ils coïncident
    for codes in ({"33B6"}, {"25F29", "71C131"}, set(), {"31D161", "33B", "45C13"}):
        ev.comptes("complet", "fab-F1", codes, controle=True)


def test_ligne_sans_code_a_des_rapports_non_definis(ev):
    v = ce.valeurs(ev.comptes("complet", "fab-F1", set()))
    assert v["P_stricte"] is None and v["P_juges"] is None and v["P_exacte"] is None and v["hP"] is None
    assert v["R"] == 0.0 and v["R_exact"] == 0.0


def test_macro_par_cas_moyenne_des_cas_definis(ev):
    meta = {"a.fr": {"cas": "a", "groupe": "g1"}, "a.en": {"cas": "a", "groupe": "g1"}, "b.fr": {"cas": "b", "groupe": "g2"}}
    f = fab()
    for c in ("a", "b"):
        pass
    ev2 = ce.Evaluateur({"complet": {"a": f, "b": f}}, comparaison, ic, construire)
    pl = {"a.fr": ev2.comptes("complet", "a", {"33B6"}), "a.en": ev2.comptes("complet", "a", {"33B6", "25F29"}),
          "b.fr": ev2.comptes("complet", "b", set())}
    macro, vc = ce.macro_par_cas(pl, meta)
    # cas a : moyenne de 1.0 et 0.5 = 0.75 ; cas b : non défini (aucun code) -> exclu de la moyenne
    assert vc["a"]["P_stricte"] == pytest.approx(0.75) and vc["b"]["P_stricte"] is None
    assert macro["P_stricte"] == pytest.approx(0.75) and macro["P_stricte_n_cas"] == 1
    # micro : 2 corrects sur 3 jugés
    assert ce.valeurs(ce.somme(pl.values()))["P_stricte"] == pytest.approx(2 / 3)


# ---------------------------------------------------------------------------------------------------------------------
# Bootstrap
# ---------------------------------------------------------------------------------------------------------------------
def test_bootstrap_deterministe_a_graine_fixe():
    g = [f"g{i}" for i in range(7)]
    a, b = ce.Bootstrap(g, graine=123, n=300), ce.Bootstrap(g, graine=123, n=300)
    assert a.poids == b.poids
    assert ce.Bootstrap(g, graine=124, n=300).poids != a.poids
    assert all(sum(w) == len(g) for w in a.poids)           # chaque tirage prend autant de groupes que le banc, avec remise
    num, den = [1.0, 0, 2, 3, 1, 0, 1], [2.0, 1, 2, 4, 1, 1, 3]
    assert list(a.serie("k", num, den)) == list(b.serie("k", num, den))


def test_graine_du_bootstrap_ecrite_et_fixee():
    assert ce.SEED_BOOTSTRAP == 20261218 and ce.N_TIRAGES == 10000


def test_bootstrap_apparie_difference_nulle_et_intervalle_borne():
    g = [f"g{i}" for i in range(10)]
    bs = ce.Bootstrap(g, graine=5, n=500)
    num, den = [float(i % 3) for i in range(10)], [2.0] * 10
    s = bs.serie("x", num, den)
    d = bs.intervalle_difference(s, s, 0.0)
    assert d["bas"] == 0.0 and d["haut"] == 0.0 and d["n_valides"] == 500          # mêmes tirages : différence nulle
    i = bs.intervalle(s, sum(num) / sum(den))
    assert i["bas"] <= i["estim"] <= i["haut"]


def test_bootstrap_a_poids_nuls_donne_non_defini():
    bs = ce.Bootstrap(["a", "b"], graine=1, n=50)
    assert bs.intervalle(bs.serie("z", [0.0, 0.0], [0.0, 0.0]), None)["n_valides"] == 0


# ---------------------------------------------------------------------------------------------------------------------
# Étalon gelé, lecture seule, variante sans dépendances
# ---------------------------------------------------------------------------------------------------------------------
@pytest.fixture(scope="module")
def etalon():
    return ce.charger_etalon()


def test_empreinte_de_l_etalon_controlee(etalon, tmp_path):
    assert len(etalon) == 32 and ce.sha256_fichier(ce.ETALON_GELE) == ce.ETALON_SHA256
    faux = tmp_path / "e.jsonl"
    faux.write_text(ce.ETALON_GELE.read_text(encoding="utf-8") + "\n", encoding="utf-8")
    with pytest.raises(ce.Escalade):
        ce.charger_etalon(faux)


def test_variante_sans_dependances_ne_modifie_pas_l_etalon(etalon):
    avant = json.dumps(etalon, sort_keys=True)
    sd = ce.etalon_sans_dependances(etalon)
    assert json.dumps(etalon, sort_keys=True) == avant
    n_marques = sum(1 for r in etalon.values() for sec in ("codes_figure", "codes_interdits_figure") for e in r[sec] if ce.marque_dependance(e))
    assert n_marques >= 1
    for cas, r in sd.items():
        for sec in ("codes_figure", "codes_interdits_figure"):
            for e0, e1 in zip(etalon[cas][sec], r[sec]):
                if ce.marque_dependance(e0):
                    assert e1["certitude"] == "basse"
                else:
                    assert e1["certitude"] == e0["certitude"]


def test_aucune_entree_marquee_d_ee(etalon):
    # D-EE n'est marquée par aucune entrée de l'étalon gelé (la variante ne peut pas la retirer) : le dire dans le rapport
    assert "D-EE" not in ce.entrees_marquees(etalon)


# ---------------------------------------------------------------------------------------------------------------------
# Lignes scellées, statuts inconnus, codes sans notation
# ---------------------------------------------------------------------------------------------------------------------
def test_aucune_ligne_scellee_acceptee(etalon):
    ok = {"ligne_id": "cain-abel-F1.fr", "groupe": "cain-abel", "cas": "cain-abel-F1", "famille_principale": "F1", "langue": "fr"}
    assert "cain-abel-F1.fr" in ce.meta_lignes([ok], etalon)
    with pytest.raises(ce.Escalade):                                           # cas absent de l'étalon : pas de ligne sans étalon
        ce.meta_lignes([dict(ok, ligne_id="x.fr", cas="un-cas-scelle-F1")], etalon)
    with pytest.raises(ce.Escalade):                                           # ligne marquée scellée
        ce.meta_lignes([dict(ok, partition="scelle")], etalon)


def test_statut_inconnu_et_code_sans_notation_arretent(etalon):
    def sortie(statut="conditionnel", notation="33B6"):
        return {"codes": [{"notation": notation, "satisfaction": {"statut": statut}}]}
    assert ce.codes_d_une_sortie(sortie(), "d") == {"33B6": "conditionnel"}
    with pytest.raises(ce.Escalade):
        ce.codes_d_une_sortie(sortie(statut="statut_invente"), "d")
    with pytest.raises(ce.Escalade):
        ce.codes_d_une_sortie(sortie(notation=None), "d")
    with pytest.raises(ce.Escalade):
        ce.codes_d_une_sortie({"codes": [{"notation": "33B6", "satisfaction": {"statut": "etabli"}}] * 2}, "d")


def test_filtre_de_statut_conditionnel_ou_plus():
    codes = {"a": "etabli", "b": "etablissable", "c": "candidat", "d": "conditionnel", "e": "non_certifie", "f": "incomplet",
             "g": "conditionnel_par_derivation"}
    assert ce.filtre_codes(codes, "conditionnel_ou_plus") == {"a", "b", "c", "d"}
    assert ce.filtre_codes(codes, "tous") == set(codes)


# ---------------------------------------------------------------------------------------------------------------------
# Tirage à l'aveugle
# ---------------------------------------------------------------------------------------------------------------------
def passage_fictif(etalon, ev, n_par_cas: int):
    """Un passage « complet » fictif : M0/C1, deux lignes FR/EN pour deux cas, avec des codes hors étalon (doublons FR/EN compris)."""
    cas = sorted(etalon)[:2]
    meta, obs = {}, {}
    for c in cas:
        horsetalon = [n for n in sorted(ic.NOT) if ev.classe("complet", c, n)[0] == "hors_etalon"][:n_par_cas]
        for lang in ("fr", "en"):
            lid = f"{c}.{lang}"
            meta[lid] = {"groupe": c, "cas": c, "famille": "F1", "langue": lang}
            # les codes hors étalon sont communs aux deux langues, sauf quelques-uns propres à FR ; un statut non retenu est ajouté
            codes = {n: "conditionnel" for n in horsetalon[: n_par_cas - (3 if lang == "en" else 0)]}
            codes["ZZZ-hors-filtre"] = "non_certifie"
            obs[("M0", "C1", lid)] = {"statut_document": "execute", "erreur": None, "complet": True, "interruption": None, "codes": codes}
    return {"meta": meta, "obs": obs}


@pytest.fixture(scope="module")
def ev_gele(etalon):
    return ce.Evaluateur({"complet": etalon}, comparaison, ic, construire)


def test_tirage_deterministe_et_dedoublonne(etalon, ev_gele):
    p = passage_fictif(etalon, ev_gele, 120)
    a = ce.echantillon_aveugle(p, etalon, ev_gele, ic)
    b = ce.echantillon_aveugle(p, etalon, ev_gele, ic)
    assert a == b                                                        # même graine, même tirage
    items, cles, info = a
    assert info["n_pool_hors_etalon"] == 240 and info["n_tires_hors_etalon"] == 150      # 2 cas x 120 notations, FR et EN confondus
    assert len(items) == 150 + 20 + 20 and len(cles) == len(items)
    assert len({(i["cas"], i["notation"]) for i in items}) == len(items)                 # dédoublonné par (cas, notation)
    assert all(set(i) == {"item", "cas", "notation", "libelle_en"} for i in items)       # ni origine ni classe côté items
    assert all("ZZZ-hors-filtre" != i["notation"] for i in items)                        # le statut non retenu est exclu
    assert {c["classe"] for c in cles if c["origine"] == "hors_etalon_moteur"} == {"hors_etalon"}
    ordre = [i["item"] for i in items]
    assert ordre == sorted(ordre)
    # les témoins sont mêlés aux couples du moteur (l'ordre n'est pas « moteur d'abord »)
    origines = [c["origine"] for c in cles]
    assert origines != sorted(origines, key=lambda o: o != "hors_etalon_moteur")


def test_tirage_change_avec_la_graine_et_prend_tout_si_moins_de_150(etalon, ev_gele):
    p = passage_fictif(etalon, ev_gele, 120)
    a = ce.echantillon_aveugle(p, etalon, ev_gele, ic, graine=ce.SEED_ECHANTILLON)
    c = ce.echantillon_aveugle(p, etalon, ev_gele, ic, graine=ce.SEED_ECHANTILLON + 1)
    assert [i["notation"] for i in a[0]] != [i["notation"] for i in c[0]]
    petit = passage_fictif(etalon, ev_gele, 30)
    items, cles, info = ce.echantillon_aveugle(petit, etalon, ev_gele, ic)
    assert info["n_tires_hors_etalon"] == info["n_pool_hors_etalon"] == 60 and len(items) == 60 + 40


def test_temoins_de_l_etalon_haute_ou_moyenne(etalon, ev_gele):
    items, cles, info = ce.echantillon_aveugle(passage_fictif(etalon, ev_gele, 30), etalon, ev_gele, ic)
    cle = {c["item"]: c for c in cles}
    for it in items:
        c = cle[it["item"]]
        if c["origine"] == "temoin_base_figure":
            e = next(x for x in etalon[it["cas"]]["codes_figure"] if x["notation"] == it["notation"])
            assert e["certitude"] in ("haute", "moyenne") and c["classe"] == "base_figure"
        elif c["origine"] == "temoin_interdit":
            e = next(x for x in etalon[it["cas"]]["codes_interdits_figure"] if x["notation"] == it["notation"])
            assert e["certitude"] in ("haute", "moyenne") and c["classe"].startswith("interdit:")
    assert sum(c["origine"] == "temoin_base_figure" for c in cles) == 20
    assert sum(c["origine"] == "temoin_interdit" for c in cles) == 20


# ---------------------------------------------------------------------------------------------------------------------
# Transferts et exécution de bout en bout sur un jeu fabriqué (étalon gelé, sorties fabriquées)
# ---------------------------------------------------------------------------------------------------------------------
def ecrire_jeu(dossier: Path, etalon: dict, cas: str, groupe: str, codes: dict[str, str], complet: bool = True):
    dossier.mkdir(parents=True, exist_ok=True)
    docs, res, brut = [], [], []
    for lang in ("fr", "en"):
        lid = f"{cas}.{lang}"
        docs.append({"ligne_id": lid, "groupe": groupe, "cas": cas, "famille_principale": "F1", "familles": ["F1"], "langue": lang,
                     "config": "C1", "doc": {"id": f"{lid}::C1"}})
        res.append({"mode": "M0", "config": "C1", "ligne_id": lid, "document": f"{lid}::C1", "statut": "execute", "erreur": None,
                    "complet": complet, "interruption": None if complet else "delai"})
        brut.append({"document": f"{lid}::C1", "codes": [{"notation": n, "satisfaction": {"statut": s}} for n, s in codes.items()],
                     "complet": complet})
    ce_ = lambda nom, L: (dossier / nom).write_text("".join(json.dumps(x) + "\n" for x in L), encoding="utf-8")
    ce_("documents.jsonl", docs)
    ce_("resultats.jsonl", res)
    (dossier / "brut" / "M0").mkdir(parents=True)
    (dossier / "brut" / "M0" / "C1.jsonl").write_text("".join(json.dumps(x) + "\n" for x in brut), encoding="utf-8")


def test_transferts_comptes_par_type(etalon, ev_gele, tmp_path):
    cas = "abraham-fils-identite-F4"
    inter = [i for i in etalon[cas]["codes_interdits_figure"] if i["certitude"] != "basse"][:2]
    codes = {i["notation"]: "conditionnel" for i in inter}
    ecrire_jeu(tmp_path / "complet", etalon, cas, "abraham-fils", codes)
    p = ce.charger_passage(tmp_path / "complet", etalon)
    ev = ce.Evaluateur({"complet": etalon, "sans_dependances": ce.etalon_sans_dependances(etalon)}, comparaison, ic, construire)
    tr, detail = ce.transferts({"complet": p}, ev)
    c = tr["complet"]["complet"]["M0"]["C1"]["conditionnel_ou_plus"]
    attendu = {}
    for i in inter:
        cl = ev.classe("complet", cas, i["notation"])[0].split(":", 1)[1]
        attendu[cl] = attendu.get(cl, 0) + 2        # FR et EN
    assert c["jugees"] == dict(sorted(attendu.items())) and c["total_jugees"] == 4
    assert len([d for d in detail if d["config"] == "C1" and d["mode"] == "M0"]) == 4
    assert {"ligne", "notation", "statut", "type", "passage", "mode", "config"} <= set(detail[0])


def test_execution_de_bout_en_bout_et_determinisme(etalon, tmp_path):
    cas = "abraham-fils-identite-F4"
    bases = [e["notation"] for e in etalon[cas]["codes_figure"] if e["certitude"] != "basse"][:3]
    codes = {n: "conditionnel" for n in bases}
    codes.update({"25F29": "non_certifie", "11G": "candidat"})
    ecrire_jeu(tmp_path / "complet", etalon, cas, "abraham-fils", codes)
    r1 = ce.executer({"complet": tmp_path / "complet", "contraint": tmp_path / "absent"}, tmp_path / "s1", n_tirages=40)
    r2 = ce.executer({"complet": tmp_path / "complet", "contraint": tmp_path / "absent"}, tmp_path / "s2", n_tirages=40)
    assert json.dumps(r1, sort_keys=True) == json.dumps(r2, sort_keys=True)
    for f in ("RESULTATS.md", "resultats.json", "codes_par_ligne.jsonl", "transferts_detail.jsonl", "doutes_etalon.jsonl",
              "echantillon_aveugle/items.jsonl", "echantillon_aveugle/cles_SCELLEES.jsonl"):
        assert (tmp_path / "s1" / f).exists()
    a = r1["mesures"]["complet"]["M0"]["C1"]["conditionnel_ou_plus"]["complet"]["tous"]
    assert a["n_codes"] == 2 * len(bases) + 2 * 1 and a["classes_juges"].get("exact", 0) >= 1
    tout = r1["mesures"]["complet"]["M0"]["C1"]["tous"]["complet"]["tous"]
    assert tout["n_codes"] == a["n_codes"] + 2         # 25F29 (non_certifie) compte en (ii), pas en (i)
    assert r1["parametres"]["c5_codes"] == {"complet": 0}


def test_statut_inconnu_dans_un_passage_arrete_l_outil(etalon, tmp_path):
    ecrire_jeu(tmp_path / "complet", etalon, "abraham-fils-identite-F4", "abraham-fils", {"33B6": "statut_invente"})
    with pytest.raises(ce.Escalade):
        ce.charger_passage(tmp_path / "complet", etalon)
