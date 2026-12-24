"""Tests de l'outil de mise en commun et de tirage (lot 5), d'après BANC_COMPARATIF_CODAGE_LIBRE.md, § 1.2, § 2.7,
§ 3.1, § 3.2, § 3.4 et § 4.1. Textes et notations factices ; aucune donnée du banc."""
import hashlib
import hmac
import json
import shutil
import subprocess
import sys
from fractions import Fraction

import pytest

import estimation_pool
import pool

K1 = ("fr", 1, "positif")
K2 = ("fr", 2, "negatif")
K3 = ("en", 3, "indetermine")


def ligne(systeme, texte, notation, rang, score=None, details=None):
    return {"systeme": systeme, "version": "v", "langue": texte[0], "fiche": texte[1], "type_de_texte": texte[2],
            "notation": notation, "score": 1000 - rang if score is None else score, "rang": rang,
            "details": details or {}}


def liste(systeme, texte, notations, details=None):
    return [ligne(systeme, texte, n, r, details=details) for r, n in enumerate(notations, 1)]


def notations(prefixe, n):
    return ["%s%03d" % (prefixe, i) for i in range(1, n + 1)]


O_DETAILS = {"statut": "conditionnel", "niveau": 6, "s1_b2": False, "classe_d_usage": "autre"}


def test_probabilites_par_rang():
    assert [pool.probabilite_rang(r) for r in (1, 10, 11, 50, 51, 200, 201, 5000)] == [
        1, 1, Fraction(1, 5), Fraction(1, 5), Fraction(1, 20), Fraction(1, 20), Fraction(1, 100), Fraction(1, 100)]


def test_probabilite_union_trois_systemes():
    # rangs 12, 60 et 300 : 1 - (4/5)(19/20)(99/100) = 1 - 7524/10000 = 619/2500
    p = pool.probabilite_union([pool.probabilite_rang(r) for r in (12, 60, 300)])
    assert p == Fraction(619, 2500)
    assert pool.probabilite_union([Fraction(1, 5), Fraction(1)]) == 1


def test_candidats_union_et_vue_c():
    lx = liste("L0", K1, notations("A", 11) )
    o = liste("O", K1, notations("B", 11) + ["A011"], details=O_DETAILS)
    o[10]["details"] = dict(O_DETAILS, niveau=3, s1_b2=True)      # B011, rang 11, vue (c)
    c = pool.candidats_du_texte({"L0": lx, "O": o}, univers_k={"A011", "B011"})
    assert c["B011"]["o_c"] and pool.probabilite_union(c["B011"]["probas"].values()) == 1
    # A011 : rang 11 dans L0, rang 12 dans O : 1 - (4/5)^2
    assert pool.probabilite_union(c["A011"]["probas"].values()) == Fraction(9, 25)
    assert c["B011"]["rangs_u_k"] == {"O": 1} and c["A011"]["rangs_u_k"] == {"L0": 1, "O": 2}


def test_tirage_stable_quand_on_ajoute_un_texte():
    listes = {k: {"L0": liste("L0", k, notations("A", 300))} for k in (K1, K2, K3)}
    avant = {k: pool.pool_du_texte(k, listes[k], set()) for k in (K1, K2)}
    apres = {k: pool.pool_du_texte(k, listes[k], set()) for k in (K3, K1, K2)}
    assert all(avant[k] == apres[k] for k in (K1, K2))
    assert avant[K1] != avant[K2]                                  # tirages distincts d'un texte à l'autre
    rangs = {c["rangs"]["L0"] for c in avant[K1]}
    assert set(range(1, 11)) <= rangs < set(range(1, 301))         # tête entière, profondeur tirée


def test_ordre_des_textes_stable():
    textes = [("fr", i, "positif") for i in range(20)]
    o = pool.ordre_textes(textes)
    assert [k for k in pool.ordre_textes(textes + [("fr", 99, "positif")]) if k[1] != 99] == o


def test_plafond_retire_des_textes_pas_des_profondeurs():
    textes = [(lg, i, "positif") for lg in ("en", "fr") for i in range(5)]
    sans, rien = pool.selectionner_textes(textes, lambda k: 30, par_langue=3, plafond=1000)
    assert len(sans) == 6 and rien == [] and [k[0] for k in sans] == ["en", "fr"] * 3
    # part de chaque langue : 100 / 2 = 50 ; k = partie entière de 50 / 30 = 1 (README, lot 5)
    avec, retires = pool.selectionner_textes(textes, lambda k: 30, par_langue=3, plafond=100)
    assert avec == sans[:2] and retires == sans[2:]                # préfixe de l'ordre tiré d'avance


def test_hybrides():
    l1b = liste("L1b", K1, ["n1", "n2", "n3", "n4"])
    o = [ligne("O", K1, "n9", 1, score=50, details=O_DETAILS), ligne("O", K1, "n3", 2, score=40, details=O_DETAILS),
         ligne("O", K1, "n1", 3, score=30, details=O_DETAILS), ligne("O", K1, "n8", 4, score=30, details=O_DETAILS)]
    h = pool.hybrides_du_texte(K1, l1b, o, {"n2", "n4"}, dict.fromkeys(pool.HYBRIDES, "v"))
    assert [(x["notation"], x["rang"]) for x in h["H1"]] == [("n1", 1), ("n3", 2)]
    assert [(x["notation"], x["rang"]) for x in h["H2"]] == [("n1", 1), ("n3", 2), ("n9", 3), ("n8", 4)]
    assert [x["score"] for x in h["H2"]] == sorted((x["score"] for x in h["H2"]), reverse=True)
    assert [(x["notation"], x["rang"]) for x in h["H3"]] == [("n2", 1), ("n4", 2)]
    with pytest.raises(pool.Erreur):
        pool.hybrides_du_texte(K1, l1b, liste("O", K1, ["n1"], details={"statut": "candidat"}), set(),
                               dict.fromkeys(pool.HYBRIDES, "v"))


def test_estimateur_calcule_a_la_main():
    def couple(n, rang, pi, reponse, specificite=None, langue="fr"):
        return {"notation": n, "langue": langue, "rangs": {"L0": rang}, "rangs_u_k": {}, "o_c": False,
                "pi": Fraction(pi), "reponse": reponse, "specificite": specificite}

    couples = [couple("a", 1, 1, "juste", "adequate"), couple("b", 2, 1, "fausse"),
               couple("c", 11, "1/5", "juste", "trop_generale"), couple("d", 12, "1/5", "indecidable"),
               couple("e", 60, "1/20", "fausse")]
    textes = [{"langue": "fr"}, {"langue": "fr"}]
    r = {(x["systeme"], x["langue"], x["seuil"]): x for x in estimation_pool.estimer(couples, textes, seuils=[10, 200])}
    x = r["L0", "fr", 10]
    assert x["precision_large"] == x["precision_stricte"] == 0.5 and x["justes_estimes_larges"] == 1
    x = r["L0", "globale", 200]
    # poids : a 1, b 1, c 5, d 5 (indécidable), e 20 ; large 6/27, stricte 1/27
    assert x["justes_estimes_larges"] == 6 and x["justes_estimes_stricts"] == 1
    assert x["precision_large"] == pytest.approx(6 / 27) and x["precision_stricte"] == pytest.approx(1 / 27)
    assert x["indecidables"] == 1 and x["indecidables_estimes"] == 5 and x["codes_estimes"] == 32
    assert x["justes_larges_pour_100_textes"] == 300
    assert r["O", "fr", 10]["precision_large"] is None


def test_estimateur_globale_ponderee_par_la_fraction_de_tirage():
    """Décision du lot 5 (§ 3.2) : fr, 2 textes annotés sur 10 (poids 5) ; en, 1 sur 2 (poids 2).
    fr : juste π = 1 (1/π = 1), faux π = 1/5 (5) ; en : juste π = 1/5 (5), faux π = 1 (1).
    globale : justes 5×1 + 2×5 = 15, faux 5×5 + 2×1 = 27, précision 15/42 ; somme brute : 6 et 6."""
    def couple(n, langue, pi, reponse, specificite=None):
        return {"notation": n, "langue": langue, "rangs": {"L0": 1}, "rangs_u_k": {}, "o_c": False,
                "pi": Fraction(pi), "reponse": reponse, "specificite": specificite}

    couples = [couple("a", "fr", 1, "juste", "adequate"), couple("b", "fr", "1/5", "fausse"),
               couple("c", "en", "1/5", "juste", "adequate"), couple("d", "en", 1, "fausse")]
    textes = [{"langue": "fr"}, {"langue": "fr"}, {"langue": "en"}]
    lignes = estimation_pool.estimer(couples, textes, seuils=[10], ensemble_commun={"fr": 10, "en": 2})
    assert [x["langue"] for x in lignes if x["systeme"] == "L0"] == ["en", "fr", "globale", "globale_somme_brute"]
    r = {x["langue"]: x for x in lignes if x["systeme"] == "L0"}
    assert r["fr"]["precision_large"] == pytest.approx(1 / 6) and r["en"]["precision_large"] == pytest.approx(5 / 6)
    g = r["globale"]
    assert g["poids_des_textes"] == {"en": 2.0, "fr": 5.0} and g["textes"] == 3 and g["textes_representes"] == 12
    assert g["justes_estimes_larges"] == 15 and g["codes_estimes"] == 42
    assert g["precision_large"] == pytest.approx(15 / 42) and g["justes_larges_pour_100_textes"] == 125
    b = r["globale_somme_brute"]
    assert b["justes_estimes_larges"] == 6 and b["codes_estimes"] == 12 and b["precision_large"] == 0.5
    assert b["textes_representes"] == 3 and b["justes_larges_pour_100_textes"] == 200

    # une langue de l'ensemble commun sans texte annoté : pas de valeur globale ; la somme brute reste
    lignes = estimation_pool.estimer(couples[:2], textes[:2], seuils=[10], ensemble_commun={"fr": 10, "en": 2})
    r = {x["langue"]: x for x in lignes if x["systeme"] == "L0"}
    assert r["globale"]["langues_non_representees"] == ["en"] and r["globale"]["precision_large"] is None
    assert r["globale"]["codes_estimes"] is None and r["globale_somme_brute"]["precision_large"] == pytest.approx(1 / 6)

    with pytest.raises(pool.Erreur):                   # plus de textes annotés que dans l'ensemble commun
        estimation_pool.estimer(couples, textes, ensemble_commun={"fr": 1, "en": 2})


def test_taille_attendue_calculee_a_la_main():
    """§ 3.2 : L0 seul, 200 rangs : 10 + 40/5 + 150/20 = 51/2 ; un couple déjà jugé dans c5 ne compte pas."""
    listes = {"L0": liste("L0", K1, notations("A", 200))}
    assert pool.taille_attendue(K1, listes, set(), {}) == Fraction(51, 2)
    juges = {K1 + ("A001",): {}, K1 + ("A011",): {}, K2 + ("A002",): {}}     # le dernier est d'un autre texte
    assert pool.taille_attendue(K1, listes, set(), juges) == Fraction(51, 2) - 1 - Fraction(1, 5)


# ------------------------------------------------------------------ bout en bout sur des données factices
def jsonl(chemin, lignes):
    chemin.write_text("".join(json.dumps(o) + "\n" for o in lignes), encoding="utf-8")


def monter(tmp):
    univers = notations("1A", 30)
    ic = tmp / "iconclass"
    (ic / "txt" / "fr").mkdir(parents=True)
    (ic / "txt" / "en").mkdir(parents=True)
    (ic / "notations.txt").write_text("N 1A\nC " + univers[0] + "\n; " + "\n; ".join(univers[1:]) + "\n$\n"
                                      + "".join("N %s\n$\n" % n for n in univers), encoding="utf-8")
    for lg in ("fr", "en"):
        (ic / "txt" / lg / ("txt_%s_1.txt" % lg)).write_text(
            "".join("%s|libellé %s %s\n" % (n, lg, n) for n in ["1A"] + univers), encoding="utf-8")
    fiches = [{"k": 1, "langue": "fr", "positif": "texte factice un", "negatif": None, "indetermine": None},
              {"k": 2, "langue": "fr", "positif": None, "negatif": "texte factice deux", "indetermine": None},
              {"k": 3, "langue": "en", "positif": None, "negatif": None, "indetermine": "invented text three"},
              {"k": 4, "langue": "en", "positif": None, "negatif": None, "indetermine": "invented text four"},
              {"k": 5, "langue": "fr", "positif": "texte factice cinq", "negatif": None, "indetermine": None}]
    (tmp / "textes.json").write_text(json.dumps(fiches), encoding="utf-8")
    textes = [K1, K2, K3, ("en", 4, "indetermine"), ("fr", 5, "positif")]
    systemes = {}
    for i, s in enumerate(pool.SOURCES):
        lignes, etats = [], []
        for k in textes:
            complet = not (s == "O" and k[1] == 4)
            lx = liste(s, k, univers[i:i + 20], details=O_DETAILS if s == "O" else None) if complet else []
            lignes += lx
            etats.append({"systeme": s, "langue": k[0], "fiche": k[1], "type_de_texte": k[2],
                          "etat": "complet" if complet else "interrompu", "nombre_couples": len(lx)})
        jsonl(tmp / (s + ".jsonl"), lignes)
        jsonl(tmp / (s + ".textes.jsonl"), etats)
        systemes[s] = str(tmp / (s + ".jsonl"))
    (tmp / "u_tout.txt").write_text("\n".join(univers) + "\n", encoding="utf-8")
    (tmp / "u_k.txt").write_text("\n".join(univers[::2]) + "\n", encoding="utf-8")
    c5 = tmp / "c5"
    for d in ("echantillon", "feuilles", "etats/E0"):
        (c5 / d).mkdir(parents=True)
    couple = {"langue": "fr", "fiche": 1, "type_de_texte": "positif", "notation": univers[1]}   # tiré (rang <= 10)
    (c5 / "echantillon" / "cle.json").write_text(json.dumps({"abcd": couple}))
    (c5 / "reference.json").write_text(json.dumps({"abcd": {"reponse": "juste", "specificite": "adequate"}}))
    (c5 / "echantillon" / "reemplois.json").write_text("[]")
    (c5 / "feuilles" / "fr.json").write_text(json.dumps(
        {"elements": [{"id": "abcd", "notation": univers[1], "texte": "texte factice un"}]}))
    (c5 / "feuilles" / "en.json").write_text(json.dumps({"elements": []}))
    (c5 / "etats" / "E0" / "textes_exclus_1412.json").write_text(
        json.dumps([{"langue": "fr", "fiche": 5, "type_de_texte": "positif"}]))
    return dict(systemes=systemes, textes=str(tmp / "textes.json"), univers_tout=str(tmp / "u_tout.txt"),
                univers_k=str(tmp / "u_k.txt"), c5=str(c5), dossier_iconclass=str(ic))


def lire(chemin):
    return [json.loads(l) for l in chemin.read_text(encoding="utf-8").splitlines()]


def test_bout_en_bout(tmp_path):
    args = monter(tmp_path)
    r = pool.construire(sortie=str(tmp_path / "s1"), **args)
    s1 = tmp_path / "s1"
    assert {(x["langue"], x["fiche"]) for x in r["textes_exclus"]} == {("en", 4), ("fr", 5)}
    assert r["total"]["textes"] == 3 and r["total"]["reemplois"] == 1 and not r["plafond_applique"]

    # feuilles : aucune clé ne dit le système, le rang, le score, le type ni le nombre de systèmes
    elements = []
    for f in sorted((s1 / "feuilles").glob("*.jsonl")):
        for t in lire(f):
            assert set(t) == {"texte_id", "langue", "texte", "couples"}
            for c in t["couples"]:
                assert set(c) == {"id", "notation", "libelle_langue_du_texte", "libelle_en", "ancetres"}
                for a in c["ancetres"]:
                    assert set(a) == {"notation", "libelle_langue_du_texte", "libelle_en"}
                elements.append((t["texte"], c["notation"], c["id"]))
    assert not list((s1 / "feuilles").glob("*cle*"))

    # réemploi c5 : marqué, sans identifiant, hors des feuilles
    lignes = lire(s1 / "pool.jsonl")
    reemplois = [c for c in lignes if c["reemploi"]]
    assert [(c["fiche"], c["notation"], c["id"]) for c in reemplois] == [(1, "1A002", None)]
    assert reemplois[0]["jugement"]["origine"] == "c5"
    assert ("texte factice un", "1A002") not in {(t, n) for t, n, _ in elements}
    assert sorted(i for _, _, i in elements) == sorted(c["id"] for c in lignes if not c["reemploi"])
    assert sorted(i for _, _, i in elements) == [c["id"] for c in lire(s1 / "cle" / "cle.jsonl")]
    for s in pool.HYBRIDES:
        assert (s1 / "hybrides" / (s + ".jsonl")).is_file()

    # deux exécutions identiques à l'octet
    pool.construire(sortie=str(tmp_path / "s2"), **args)
    for f in sorted(p for p in s1.rglob("*") if p.is_file()):
        assert f.read_bytes() == (tmp_path / "s2" / f.relative_to(s1)).read_bytes(), f

    # un dossier non vide n'est pas écrasé
    with pytest.raises(pool.Erreur):
        pool.construire(sortie=str(s1), **args)

    # plafond : moins de textes, mêmes couples pour les textes gardés
    n = r["textes_retenus"][0]["couples_nouveaux"] + 30
    r3 = pool.construire(sortie=str(tmp_path / "s3"), plafond=n, **args)
    assert r3["plafond_applique"] and r3["total"]["textes"] < 3 and r3["total"]["couples_nouveaux"] <= n
    gardes = {(t["langue"], t["fiche"]) for t in r3["textes_retenus"]}
    assert lire(tmp_path / "s3" / "pool.jsonl") == [c for c in lignes if (c["langue"], c["fiche"]) in gardes]

    # estimateur en ligne de commande : jugement manquant refusé, puis accepté
    sortie = str(tmp_path / "est.json")
    assert estimation_pool.main(["--dossier", str(s1), "--sortie", sortie]) == 1
    jsonl(tmp_path / "j.jsonl", [{"id": i, "reponse": "fausse"} for _, _, i in elements])
    for u in ("u_tout", "u_k"):
        assert estimation_pool.main(["--dossier", str(s1), "--jugements", str(tmp_path / "j.jsonl"),
                                     "--univers", u, "--sortie", sortie]) == 0


def test_plafond_sur_la_taille_attendue(tmp_path):
    """§ 3.2 : quatre textes communs, L0 seul avec 30 codes (attendu 10 + 20/5 = 14 par texte), dont un couple jugé
    dans c5 au rang 2 (13 pour ce texte, en fr) : 55 attendus. Moyennes : en 14, fr 13,5 ; part = plafond / 2. Plafond
    56 : part 28, deux textes par langue ; 54 : part 27, un texte en en, deux en fr, quel que soit le tirage."""
    args = monter(tmp_path)
    textes = [K1, K2, K3, ("en", 4, "indetermine"), ("fr", 5, "positif")]
    for s in pool.SOURCES:
        lx = [x for k in textes for x in liste(s, k, notations("1A", 30))] if s == "L0" else []
        jsonl(tmp_path / (s + ".jsonl"), lx)
        jsonl(tmp_path / (s + ".textes.jsonl"),
              [{"systeme": s, "langue": k[0], "fiche": k[1], "type_de_texte": k[2], "etat": "complet",
                "nombre_couples": 30 if s == "L0" else 0} for k in textes])
    r = pool.construire(sortie=str(tmp_path / "s56"), plafond=56, **args)
    assert r["total"]["textes"] == 4 and not r["plafond_applique"]
    assert r["taille_attendue"] == {"total": 55.0, "par_langue": {"en": 28.0, "fr": 27.0}}
    assert r["taille_realisee"]["total"] == r["total"]["couples_nouveaux"]
    r = pool.construire(sortie=str(tmp_path / "s54"), plafond=54, **args)
    assert r["total"]["textes"] == 3 and r["plafond_applique"]
    assert r["selection_des_textes"] == {
        "en": {"textes_retenus": 1, "textes_de_l_ensemble_commun": 2, "taille_attendue_moyenne": 14.0,
               "part_du_plafond": 27.0},
        "fr": {"textes_retenus": 2, "textes_de_l_ensemble_commun": 2, "taille_attendue_moyenne": 13.5,
               "part_du_plafond": 27.0}}
    (retire,) = r["textes_retires_par_le_plafond"]
    assert r["taille_attendue"]["total"] == 55.0 - retire["couples_nouveaux_attendus"]


def test_c5_identite_differente_arrete(tmp_path):
    args = monter(tmp_path)
    (tmp_path / "c5" / "feuilles" / "fr.json").write_text(json.dumps(
        {"elements": [{"id": "abcd", "notation": "1A002", "texte": "un autre texte"}]}))
    with pytest.raises(pool.Erreur, match="identité"):
        pool.construire(sortie=str(tmp_path / "s"), **args)


# ------------------------------------------------------------------ suites de la revue du lot 5 (R1, R2, R4, R5)
SEL_A, SEL_B = bytes(range(32)), bytes(range(1, 33))


def elements_des_feuilles(dossier):
    return [(t["texte"], c["notation"], c["id"], t["texte_id"])
            for f in sorted((dossier / "feuilles").glob("*.jsonl")) for t in lire(f) for c in t["couples"]]


def couples_sans_id(dossier):
    return [{k: v for k, v in c.items() if k != "id"} for c in lire(dossier / "pool.jsonl")]


def test_identifiants_non_deductibles_sans_le_sel(tmp_path):
    """R1 (BANC § 3.4) : sans le sel, les feuilles et le code ne retrouvent pas le couple d'un identifiant ; le tirage,
    lui, ne dépend que de la graine publique."""
    args = monter(tmp_path)
    pool.construire(sortie=str(tmp_path / "a"), sel=SEL_A, **args)
    pool.construire(sortie=str(tmp_path / "b"), sel=SEL_B, **args)
    a, b = elements_des_feuilles(tmp_path / "a"), elements_des_feuilles(tmp_path / "b")
    assert couples_sans_id(tmp_path / "a") == couples_sans_id(tmp_path / "b")
    assert sorted((t, n) for t, n, _, _ in a) == sorted((t, n) for t, n, _, _ in b)
    ids = {i for x in a for i in x[2:]}
    assert not ids & {i for x in b for i in x[2:]}

    # recherche exhaustive d'un annotateur qui a le code : dérivations publiques sur toutes les identités possibles
    identites = [(lg, f, t) for lg in ("fr", "en") for f in range(1, 40) for t in pool.TYPES]
    g = pool.GRAINE
    notations_vues = {n for _, n, _, _ in a}
    publiques = set()
    for k in identites:
        for n in notations_vues:
            for parties in ([g, "id"] + list(k) + [n], [g, "texte"] + list(k)):
                publiques.add(pool.empreinte(parties)[:12])
                for cle_devinee in (b"", str(g).encode(), g.to_bytes(32, "big"), bytes(32)):
                    publiques.add(hmac.new(cle_devinee, pool.chaine(parties).encode(), hashlib.sha256).hexdigest()[:12])
    assert not ids & publiques

    # avec le sel écrit sous cle/, et lui seul, la dérivation se retrouve
    sel = pool.lire_sel(str(tmp_path / "a" / "cle" / "sel.hex"))
    assert sel == SEL_A
    for c in lire(tmp_path / "a" / "cle" / "cle.jsonl"):
        k = (c["langue"], c["fiche"], c["type_de_texte"])
        assert c["id"] == pool.identifiant_couple(g, k, c["notation"], sel)
        assert c["texte_id"] == pool.identifiant_texte(g, k, sel)
    assert not list((tmp_path / "a" / "feuilles").glob("*sel*"))
    for f in (tmp_path / "a" / "feuilles").iterdir():
        assert SEL_A.hex() not in f.read_text(encoding="utf-8")


def commande(args, sortie, *suite):
    cmd = [sys.executable, pool.__file__, "--c5", args["c5"], "--sortie", str(sortie), "--textes", args["textes"],
           "--univers-tout", args["univers_tout"], "--univers-k", args["univers_k"], "--iconclass",
           args["dossier_iconclass"]]
    for s, chemin in args["systemes"].items():
        cmd += ["--" + s, chemin]
    return subprocess.run(cmd + list(suite), capture_output=True, text=True)


def test_sel_tire_a_chaque_execution_et_rejouable(tmp_path):
    """R1 : sel neuf (32 octets) à chaque processus, écrit dans cle/ ; --sel rejoue à l'identique, à l'octet."""
    args = monter(tmp_path)
    assert commande(args, tmp_path / "a").returncode == 0
    assert commande(args, tmp_path / "b").returncode == 0
    sel_a, sel_b = (tmp_path / d / "cle" / "sel.hex" for d in ("a", "b"))
    assert len(pool.lire_sel(str(sel_a))) == 32 and sel_a.read_text() != sel_b.read_text()
    assert couples_sans_id(tmp_path / "a") == couples_sans_id(tmp_path / "b")
    assert {x[2] for x in elements_des_feuilles(tmp_path / "a")}.isdisjoint(
        x[2] for x in elements_des_feuilles(tmp_path / "b"))
    assert commande(args, tmp_path / "c", "--sel", str(sel_a)).returncode == 0
    for f in sorted(p for p in (tmp_path / "a").rglob("*") if p.is_file()):
        assert f.read_bytes() == (tmp_path / "c" / f.relative_to(tmp_path / "a")).read_bytes(), f
    (tmp_path / "faux").write_text("abc\n")
    r = commande(args, tmp_path / "d", "--sel", str(tmp_path / "faux"))
    assert r.returncode == 1 and "sel mal formé" in r.stderr and not (tmp_path / "d").exists()


def juger(dossier, chemin, reponse="fausse"):
    jsonl(chemin, [{"id": i, "reponse": reponse} for _, _, i, _ in elements_des_feuilles(dossier)])
    return str(chemin)


def test_reemploi_d_une_execution_precedente(tmp_path):
    """R2 (BANC § 3.1) : les couples jugés au pilote reprennent leur jugement, marqué de son origine, et ne retournent
    pas en feuille ; ils ne consomment pas le plafond."""
    args = monter(tmp_path)
    pilote, suite = tmp_path / "pilote", tmp_path / "suite"
    rp = pool.construire(sortie=str(pilote), par_langue=1, **args)
    j = juger(pilote, tmp_path / "j1.jsonl")
    r = pool.construire(sortie=str(suite), reemplois=[(str(pilote), [j])], **args)
    deja = {(t, n) for t, n, _, _ in elements_des_feuilles(pilote)}
    nouveaux = {(t, n) for t, n, _, _ in elements_des_feuilles(suite)}
    assert deja and nouveaux and not deja & nouveaux
    (ex,) = r["executions_precedentes"]
    assert ex["jugements_charges"] == ex["reemplois_dans_le_pool"] == len(deja) == rp["total"]["couples_nouveaux"]
    assert ex["juges_des_textes_retenus_non_tires"] == 0
    assert r["total"]["couples_nouveaux"] == len(nouveaux)
    origines = [c["jugement"]["origine"] for c in lire(suite / "pool.jsonl") if c["reemploi"]]
    assert sorted(set(origines)) == ["c5", ex["origine"]] and origines.count(ex["origine"]) == len(deja)
    assert r["c5"]["jugements_charges"] == 1 and r["c5"]["reemplois_dans_le_pool"] == 1

    # plafond : comme pour c5, les couples jugés sortent de la taille attendue (somme de leurs probabilités). Les
    # candidats non tirés au pilote y restent (limite, README)
    plein = pool.construire(sortie=str(tmp_path / "plein"), **args)
    attendus = {(t["langue"], t["fiche"]): t["couples_nouveaux_attendus"] for t in plein["textes_retenus"]}
    apres = {(t["langue"], t["fiche"]): t["couples_nouveaux_attendus"] for t in r["textes_retenus"]}
    for t in rp["textes_retenus"]:
        k = (t["langue"], t["fiche"])
        juges = sum((Fraction(c["probabilite_fraction"]) for c in lire(pilote / "pool.jsonl")
                     if not c["reemploi"] and (c["langue"], c["fiche"]) == k), Fraction(0))
        assert apres[k] == pytest.approx(attendus[k] - float(juges))

    # l'estimateur prend le jugement repris et les jugements des seules nouvelles feuilles
    j2 = juger(suite, tmp_path / "j2.jsonl")
    sortie = str(tmp_path / "est.json")
    assert estimation_pool.main(["--dossier", str(suite), "--jugements", j2, "--sortie", sortie]) == 0
    res = json.loads((tmp_path / "est.json").read_text(encoding="utf-8"))
    assert res["empreintes"]["pool.jsonl"] == pool.sha256_fichier(str(suite / "pool.jsonl"))
    assert res["empreintes"]["rapport_pool.json"] == pool.sha256_fichier(str(suite / "rapport_pool.json"))
    assert res["empreintes"]["jugements"] == [{"fichier": j2, "sha256": pool.sha256_fichier(j2)}]

    # troisième exécution : il faut aussi le pilote, dont la deuxième a repris les jugements
    with pytest.raises(pool.Erreur, match="sans jugement d'origine"):
        pool.construire(sortie=str(tmp_path / "t"), reemplois=[(str(suite), [j2])], **args)
    cmd = commande(args, tmp_path / "t3", "--reemploi", str(pilote), j, "--reemploi", str(suite), j2)
    assert cmd.returncode == 0, cmd.stderr
    assert not elements_des_feuilles(tmp_path / "t3")


def test_reemploi_refuse_les_entrees_incoherentes(tmp_path):
    """R2 : jugement manquant ou sans couple, texte changé, couple jugé deux fois : arrêt, rien n'est écrit."""
    args = monter(tmp_path)
    pilote = tmp_path / "pilote"
    pool.construire(sortie=str(pilote), par_langue=1, **args)
    ids = [i for _, _, i, _ in elements_des_feuilles(pilote)]
    bon = [{"id": i, "reponse": "fausse"} for i in ids]

    def refuse(lignes, message, executions=1):
        jsonl(tmp_path / "j.jsonl", lignes)
        with pytest.raises(pool.Erreur, match=message):
            pool.construire(sortie=str(tmp_path / "s"), reemplois=[(str(pilote), [str(tmp_path / "j.jsonl")])]
                            * executions, **args)
        assert not (tmp_path / "s").exists()

    refuse(bon[1:], "sans jugement")
    refuse(bon + [{"id": "inconnu", "reponse": "fausse"}], "sans couple")
    refuse(bon, "jugé deux fois", executions=2)
    feuille = next((pilote / "feuilles").glob("*.jsonl"))
    lignes = lire(feuille)
    lignes[0]["texte"] += " modifié"
    jsonl(feuille, lignes)
    refuse(bon, "identité")


def test_vue_o_c_sans_ses_champs_arrete(tmp_path):
    """R4 (BANC § 2.1)."""
    args = monter(tmp_path)
    for champ, valeur in (("niveau", None), ("s1_b2", "True"), ("classe_d_usage", None)):
        d = dict(O_DETAILS)
        d[champ] = valeur
        with pytest.raises(pool.Erreur, match="vue"):
            pool.vue_c(ligne("O", K1, "n", 1, details=d))
    lignes = lire(tmp_path / "O.jsonl")
    for x in lignes:
        x["details"] = {"statut": "etabli"}
    jsonl(tmp_path / "O.jsonl", lignes)
    with pytest.raises(pool.Erreur, match="vue"):
        pool.construire(sortie=str(tmp_path / "s"), **args)
    assert not (tmp_path / "s").exists()


@pytest.mark.parametrize("langue", ["fr", "en"])
def test_libelles_absents_arretent(tmp_path, langue):
    """R4."""
    args = monter(tmp_path)
    shutil.rmtree(tmp_path / "iconclass" / "txt" / langue)
    with pytest.raises(pool.Erreur, match="libellés absents"):
        pool.construire(sortie=str(tmp_path / "s"), **args)
    assert not (tmp_path / "s").exists()


@pytest.mark.parametrize("options", [{"plafond": 0}, {"plafond": 3}, {"par_langue": 0}])
def test_plafond_sans_aucun_texte_arrete(tmp_path, options):
    """R4 (BANC § 3.2)."""
    args = monter(tmp_path)
    with pytest.raises(pool.Erreur, match="aucun texte"):
        pool.construire(sortie=str(tmp_path / "s"), **dict(args, **options))
    assert not (tmp_path / "s").exists()


@pytest.mark.parametrize("contenu,message", [("1A001\nZZ999\n", "hors U-tout"), ("", "U-K vide")])
def test_univers_k_controle(tmp_path, contenu, message):
    """R4 (BANC § 2.7)."""
    args = monter(tmp_path)
    (tmp_path / "u_k.txt").write_text(contenu, encoding="utf-8")
    with pytest.raises(pool.Erreur, match=message):
        pool.construire(sortie=str(tmp_path / "s"), **args)
    assert not (tmp_path / "s").exists()


def test_univers_k_notations_a_parentheses(tmp_path):
    """§ 2.7 : les notations à texte entre parenthèses (avec espaces) et les clés sont hors U-tout par définition ; K
    peut les compiler. Une ligne est une notation."""
    args = monter(tmp_path)
    contenu = "1A001\n1A001(DEUX MOTS)\n1A001(+1)\n1A001(+ TROIS PETITS MOTS)\n"
    (tmp_path / "u_k.txt").write_text(contenu, encoding="utf-8")
    assert pool.lire_univers(str(tmp_path / "u_k.txt")) == set(contenu.splitlines())
    pool.construire(sortie=str(tmp_path / "s"), **args)


def test_consigne_autonome(tmp_path):
    """R5 (BANC § 3.1, § 3.4) : la question et les réponses de c5 sont dans feuilles/, sans renvoi au dépôt."""
    args = monter(tmp_path)
    pool.construire(sortie=str(tmp_path / "s"), **args)
    consigne = (tmp_path / "s" / "feuilles" / "CONSIGNE.txt").read_text(encoding="utf-8")
    for attendu in ("« La description justifie-t-elle d'attribuer cette notation à l'œuvre décrite ? »", "| `juste` |",
                    "| `fausse` |", "| `indecidable` |", "`trop_generale`", "`justification`"):
        assert attendu in consigne
    for interdit in ("docs/", "PROTOCOLE", "donnees/", "texte factice"):
        assert interdit not in consigne


def test_reemploi_1412_sans_texte_controlable_declare(tmp_path):
    """BANC § 3.1 « même texte » : un réemploi du 14/12 dont aucune feuille de c5 ne porte le texte est déclaré."""
    args = monter(tmp_path)
    r = pool.construire(sortie=str(tmp_path / "a"), **args)
    assert r["c5"]["reemplois_1412_texte_non_controle"] == []
    meme = {"langue": "fr", "fiche": 1, "type_de_texte": "positif", "notation": "1A003", "reponse": "fausse",
            "specificite": None}
    autre = {"langue": "en", "fiche": 3, "type_de_texte": "indetermine", "notation": "1A003", "reponse": "fausse",
             "specificite": None}
    (tmp_path / "c5" / "echantillon" / "reemplois.json").write_text(json.dumps([meme, autre]))
    r = pool.construire(sortie=str(tmp_path / "b"), **args)
    assert r["c5"]["reemplois_1412_texte_non_controle"] == [
        {"langue": "en", "fiche": 3, "type_de_texte": "indetermine", "notation": "1A003"}]
