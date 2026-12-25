"""Règles de la spécification de l'évaluateur X7.3 / X7.4 (outils/sel/evaluer_x7_34.py), sur des jeux factices.

Sources des valeurs attendues :
  - docs/mesures/SEL_X7_3_X7_4.md, § 2.4 et § 3, et sa préinscription (reference.exclusion : « occurrence marquée X par un
    annotateur ou par l'arbitrage » ; intervalles : « bootstrap apparié par texte » ; comparaisons X7.3 : « occurrences à
    candidats de domaines différents » ; critères d'arrêt ; McNemar exact avec correction de Holm sur les 4 comparaisons) ;
  - docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 4.5, § 4.7 et § 5.3 (tableau X7).

Graine des générateurs : fixée (20261225) et variable (OEDIPAMAAS_GRAINE_SEL, 7 par défaut)."""

import importlib.util
import json
import os
import random
import sys
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RACINE / "outils" / "sel"))
spec = importlib.util.spec_from_file_location("evaluer_x7_34_regles", RACINE / "outils" / "sel" / "evaluer_x7_34.py")
ev = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ev)

GRAINES = sorted({20261225, int(os.environ.get("OEDIPAMAAS_GRAINE_SEL", "7"))})
POLITIQUES = ("b2", "b3", "lesk", "lesk_puis_b2", "b2_puis_lesk", "domaines", "domaines_puis_b2", "b2_puis_domaines",
              "lesk_sans_propre", "lesk_sans_propre_puis_b2")


# ------------------------------------------------------------------ jeu factice : deux sens, s01 et s02

def occurrence(oid, langue, texte=None, etiquettes=(("A", "A"), ("N", "N")), x=(False, False), domaines="oui",
               groupes=None):
    """groupes : {politique: "bon" | "mauvais" | "egal"} : le sens en tête est s01, s02, ou les deux à égalité."""
    return {"id": oid, "langue": langue, "texte": texte or f"t-{oid}", "etiquettes": etiquettes, "x": x,
            "domaines": domaines, "groupes": groupes or {}}


def ecrire_jeu(d, occurrences, arbitrage=()):
    for n in (0, 1):
        a = d / f"annotateur_{n + 1}"
        a.mkdir(parents=True, exist_ok=True)
        for langue in ("fr", "en"):
            lignes = ["occurrence\tsens\tetiquette_A_P_N_I"]
            for o in (o for o in occurrences if o["langue"] == langue):
                marque = o["x"][n]
                for i, e in enumerate(o["etiquettes"], start=1):
                    lignes.append(f"{o['id']}\t{o['id']}-s{i:02d}\t{'' if marque else e[n]}")
                lignes.append(f"{o['id']}\t{o['id']}-M\t{'X' if marque else 'non'}")
            (a / f"sel_{langue}_lot1.tsv").write_text("\n".join(lignes) + "\n", encoding="utf-8")
    (d / "arbitrage.tsv").write_text("sens\tetiquette\n" + "".join(f"{s}\t{e}\n" for s, e in arbitrage), encoding="utf-8")


def ecrire_entrees(d, occurrences):
    classements = ["occurrence\tsens\tpolitique\tgroupe"]
    occ = ["occurrence\ttexte\tlangue\tcat\tclasse\tgenre_groupe\tsource\tpoids"]
    infos = ["occurrence\tlangue\tnb_candidats\tdomaines_differents\tdeux_domaines_non_vides_distincts"]
    noeuds = ["sens_fiche\tnature"]
    for o in occurrences:
        ids = [f"{o['id']}-s{i:02d}" for i in range(1, len(o["etiquettes"]) + 1)]
        for p in POLITIQUES:
            choix = o["groupes"].get(p, "egal")
            if p == "b3" and choix == "egal":
                choix = "bon"                                   # l'ordre du nœud est total
            if choix == "egal":
                rangs = [1] * len(ids)
            elif choix == "bon":
                rangs = list(range(1, len(ids) + 1))
            else:
                rangs = list(range(len(ids), 0, -1))
            classements += [f"{o['id']}\t{s}\t{p}\t{g}" for s, g in zip(ids, rangs)]
        occ.append(f"{o['id']}\t{o['texte']}\t{o['langue']}\tnom\t2\tg\ts\t1.0")
        infos.append(f"{o['id']}\t{o['langue']}\t{len(ids)}\t{o['domaines']}\tnon")
        noeuds += [f"{s}\twordnet" for s in ids]
    for nom, lignes in (("classements", classements), ("occ", occ), ("infos", infos), ("noeuds", noeuds)):
        (d / f"{nom}.tsv").write_text("\n".join(lignes) + "\n", encoding="utf-8")


def mesurer(d, occurrences, arbitrage=(), tirages=200):
    """La commande publique « mesurer », sur le jeu factice. Les tests qui ne lisent que des comptes, des valeurs ponctuelles
    ou des verdicts ponctuels réduisent le nombre de tirages (durée) ; ceux qui lisent un intervalle passent tirages=None."""
    d.mkdir(parents=True, exist_ok=True)
    ecrire_jeu(d, occurrences, arbitrage)
    ecrire_entrees(d, occurrences)
    specifie = ev.TIRAGES
    ev.TIRAGES = specifie if tirages is None else tirages
    try:
        code = ev.main(["mesurer", "--annotations", str(d), "--arbitrage", str(d / "arbitrage.tsv"),
                        "--classements", str(d / "classements.tsv"), "--infos", str(d / "infos.tsv"),
                        "--occurrences", str(d / "occ.tsv"), "--noeuds", str(d / "noeuds.tsv"), "--sortie", str(d / "r")])
    finally:
        ev.TIRAGES = specifie
    assert code == 0
    return json.loads((d / "r" / "resultats.json").read_text(encoding="utf-8"))


def lire_reference(d, occurrences, arbitrage=()):
    ecrire_jeu(d, occurrences, arbitrage)
    return ev.construire_reference(d, d / "arbitrage.tsv")[0]


def ensemble(r, langue):
    return r["mesures"][langue]["ensemble"]["ensemble"]


# ------------------------------------------------------------------ X : exclue dès qu'UN annotateur la marque

@pytest.mark.parametrize("x", [(True, False), (False, True), (True, True)])
def test_x_d_un_seul_annotateur_exclut_des_denominateurs(tmp_path, x):
    """Préinscription, reference.exclusion : « occurrence marquée X par un annotateur ou par l'arbitrage »."""
    occs = [occurrence("fr-1", "fr"), occurrence("fr-2", "fr", x=x, groupes={"b2": "mauvais"}),
            occurrence("en-1", "en")]
    r = mesurer(tmp_path, occs)
    c = r["couverture"]["fr"]
    assert (c["occurrences"], c["exclues_x"], c["evaluees"]) == (2, 1, 1)
    assert ensemble(r, "fr")["occurrences"] == 1
    # l'occurrence marquée X ne pèse pas : A@1 de B2 reste celui de fr-1 seule
    assert ensemble(r, "fr")["politiques"]["b2"]["sans_poids"]["a_strict"] == {"valeur": 0.5, "ic95": [0.5, 0.5], "n": 1}
    assert r["tests"]["x7_4_fr"]["occurrences"] == 1
    lignes = (tmp_path / "r" / "reference.tsv").read_text(encoding="utf-8").split("\n")
    assert {l.split("\t")[4] for l in lignes if l.startswith("fr-2\t")} == {"oui"}


def test_x_exclue_meme_si_les_deux_annotateurs_ont_etiquete_les_sens(tmp_path):
    occs = [occurrence("fr-1", "fr"), occurrence("fr-2", "fr"), occurrence("en-1", "en")]
    ecrire_jeu(tmp_path, occs)
    f = tmp_path / "annotateur_1" / "sel_fr_lot1.tsv"
    f.write_text(f.read_text(encoding="utf-8").replace("fr-2\tfr-2-M\tnon", "fr-2\tfr-2-M\tX"), encoding="utf-8")
    reference = ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")[0]
    assert reference["fr-2"]["x"] is True and reference["fr-1"]["x"] is False


def test_sans_marque_x_aucune_exclusion_et_une_etiquette_vide_est_refusee(tmp_path):
    occs = [occurrence("fr-1", "fr"), occurrence("fr-2", "fr"), occurrence("en-1", "en")]
    assert not any(o["x"] for o in lire_reference(tmp_path, occs).values())
    r = mesurer(tmp_path / "m", occs)
    assert r["couverture"]["fr"]["exclues_x"] == 0 and ensemble(r, "fr")["occurrences"] == 2


def test_x_dispense_d_arbitrer_un_desaccord_a_n(tmp_path):
    """Cas limite : une occurrence exclue n'exige pas d'arbitrage ; la même sans X l'exige."""
    desaccord = (("A", "N"), ("N", "N"))
    occs = [occurrence("fr-1", "fr"), occurrence("fr-2", "fr", etiquettes=desaccord), occurrence("en-1", "en")]
    ecrire_jeu(tmp_path, occs)
    with pytest.raises(ev.Erreur, match="non arbitré"):
        ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")
    f = tmp_path / "annotateur_2" / "sel_fr_lot1.tsv"
    f.write_text(f.read_text(encoding="utf-8").replace("fr-2\tfr-2-M\tnon", "fr-2\tfr-2-M\tX"), encoding="utf-8")
    assert ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")[0]["fr-2"]["x"] is True


@pytest.mark.parametrize("graine", GRAINES)
def test_x_propriete_les_exclues_sont_exactement_les_marquees(tmp_path, graine):
    rng = random.Random(graine)
    occs = []
    for langue in ("fr", "en"):
        occs.append(occurrence(f"{langue}-0", langue))                       # au moins une évaluée par langue
        for i in range(1, 20):
            occs.append(occurrence(f"{langue}-{i}", langue,
                                   x=(rng.random() < 0.3, rng.random() < 0.3)))
    r = mesurer(tmp_path, occs)
    for langue in ("fr", "en"):
        marquees = sum(1 for o in occs if o["langue"] == langue and any(o["x"]))
        assert r["couverture"][langue]["exclues_x"] == marquees, f"graine {graine}"
        assert ensemble(r, langue)["occurrences"] == 20 - marquees, f"graine {graine}"


# ------------------------------------------------------------------ bootstrap apparié PAR TEXTE (§ 4.5)

def groupe(valeurs_par_texte):
    """{texte: [valeur, ...]} -> un Groupe dont la politique « p », métrique « m », vaut ces valeurs."""
    vals, texte_de = {}, {}
    for t, vs in valeurs_par_texte.items():
        for i, v in enumerate(vs):
            o = f"{t}-{i}"
            vals[o], texte_de[o] = {"p": {"m": v}}, t
    g = ev.Groupe(list(vals), vals, texte_de, {o: 1.0 for o in vals})
    return g, g.estimer(g.colonne("p", "m"), "sans_poids")


def test_bootstrap_reechantillonne_les_textes_et_non_les_occurrences():
    """Deux textes de dix occurrences, l'un tout juste, l'autre tout faux : par texte, un tirage sur quatre ne contient que
    le premier texte, un sur quatre que le second : l'intervalle à 95 % va de 0 à 1. Par occurrence (20 tirages), il serait
    d'environ [0,3 ; 0,7]."""
    g, e = groupe({"t1": [1.0] * 10, "t2": [0.0] * 10})
    assert g.n_textes == 2
    assert e["valeur"] == 0.5 and e["ic95"] == [0.0, 1.0] and e["n"] == 20


def test_bootstrap_dix_mille_tirages_graine_fixee():
    """Préinscription, intervalles : « 10 000 rééchantillonnages, graine 20261219 »."""
    g, a = groupe({"t1": [1.0, 0.0], "t2": [0.0], "t3": [1.0]})
    assert (ev.TIRAGES, ev.GRAINE) == (10000, 20261219) and g.tirages.shape == (10000, 3)
    assert groupe({"t1": [1.0, 0.0], "t2": [0.0], "t3": [1.0]})[1] == a


def test_bootstrap_un_seul_texte_donne_un_intervalle_degenere():
    """Cas limite : une seule unité de tirage, quel que soit le nombre d'occurrences."""
    _, e = groupe({"t1": [1.0] * 7 + [0.0] * 3})
    assert e["ic95"] == [e["valeur"], e["valeur"]] == [0.7, 0.7]


def test_bootstrap_textes_distincts_pas_d_intervalle_degenere():
    """Négatif du précédent : les mêmes dix valeurs dans dix textes différents donnent un intervalle étalé."""
    _, e = groupe({f"t{i}": [1.0 if i < 7 else 0.0] for i in range(10)})
    assert e["ic95"][0] < 0.7 < e["ic95"][1]


@pytest.mark.parametrize("graine", GRAINES)
def test_bootstrap_propriete_repeter_les_occurrences_dans_leur_texte_ne_change_rien(graine):
    """Unité = texte : si chaque occurrence est répétée k fois dans son texte, chaque tirage a le même rapport ;
    valeur et intervalle sont inchangés. Ce n'est pas vrai d'un tirage par occurrence (l'intervalle se resserrerait)."""
    rng = random.Random(graine)
    for essai in range(5):
        textes = {f"t{i}": [float(rng.random() < 0.5) for _ in range(rng.randint(1, 4))] for i in range(rng.randint(3, 8))}
        k = rng.randint(2, 6)
        _, a = groupe(textes)
        _, b = groupe({t: vs * k for t, vs in textes.items()})
        assert b["valeur"] == pytest.approx(a["valeur"]), f"graine {graine}, essai {essai}"
        assert b["ic95"] == pytest.approx(a["ic95"]), f"graine {graine}, essai {essai}"


def test_bootstrap_de_bout_en_bout_compte_les_textes(tmp_path):
    """La commande prend le texte dans la clé du jeu : 12 occurrences de 2 textes, A@1 de B2 à 1 dans l'un, 0 dans l'autre."""
    occs = []
    for langue in ("fr", "en"):
        for i in range(12):
            occs.append(occurrence(f"{langue}-{i}", langue, texte=f"{langue}-t{i % 2}",
                                   groupes={"b2": "bon" if i % 2 == 0 else "mauvais"}))
    r = mesurer(tmp_path, occs, tirages=None)
    assert (r["bootstrap"]["tirages"], r["bootstrap"]["graine"]) == (10000, 20261219)
    assert ensemble(r, "fr")["textes"] == 2 and r["couverture"]["fr"]["textes"] == 2
    assert ensemble(r, "fr")["politiques"]["b2"]["sans_poids"]["a_strict"] == {"valeur": 0.5, "ic95": [0.0, 1.0], "n": 12}


# ------------------------------------------------------------------ critère d'arrêt X7.4 (tableau X7, préinscription)

def jeu_x7_4(gagnees_fr, gagnees_en, n=100):
    """n occurrences par langue ; B2 se trompe partout, (Lesk, B2) a raison sur les « gagnées » premières :
    ΔA@1 = gagnées / n."""
    occs = []
    for langue, g in (("fr", gagnees_fr), ("en", gagnees_en)):
        for i in range(n):
            occs.append(occurrence(f"{langue}-{i:03d}", langue, groupes={
                "b2": "mauvais", "lesk_puis_b2": "bon" if i < g else "mauvais"}))
    return occs


@pytest.mark.parametrize("fr, en, arret", [
    (20, 20, False),        # gain dans les deux langues
    (20, 0, False),         # gain en français seul : pas d'arrêt
    (0, 20, False),         # gain en anglais seul : pas d'arrêt
    (0, 0, True),           # aucun gain : arrêt
    (2, 2, True),           # +0,02 dans les deux langues : sous le seuil
    (3, 0, False),          # cas limite : exactement +0,03 n'est pas « inférieur à 0,03 »
])
def test_arret_x7_4_seulement_si_les_deux_langues_sont_sous_le_seuil(tmp_path, fr, en, arret):
    """« arrêt si le ΔA@1 ponctuel de (Lesk, B2) contre B2 est inférieur à 0,03 dans les deux langues »."""
    r = mesurer(tmp_path, jeu_x7_4(fr, en))
    for lecture in ("a_strict", "a_indulgent"):
        assert r["verdicts"]["x7_4"][lecture]["delta"]["fr"]["valeur"] == pytest.approx(fr / 100)
        assert r["verdicts"]["x7_4"][lecture]["arret"] is arret


@pytest.mark.parametrize("graine", GRAINES)
def test_arret_x7_4_propriete(tmp_path, graine):
    rng = random.Random(graine)
    for essai in range(3):
        fr, en = rng.randint(0, 6), rng.randint(0, 6)
        r = mesurer(tmp_path / str(essai), jeu_x7_4(fr, en))
        assert r["verdicts"]["x7_4"]["a_strict"]["arret"] is (fr < 3 and en < 3), f"graine {graine} : {fr}, {en}"


# ------------------------------------------------------------------ X7.3 : la population à domaines différents

def jeu_x7_3(oui_gagnees, oui_perdues, non_gagnees, non_perdues, n_oui=10, n_non=10):
    """Par langue : n_oui occurrences à candidats de domaines différents, n_non aux domaines identiques. Sur les « gagnées »
    (domaines, B2) a raison et B2 tort ; sur les « perdues » l'inverse ; ailleurs les deux ont raison."""
    occs = []
    for langue in ("fr", "en"):
        for marque, n, gagnees, perdues in (("oui", n_oui, oui_gagnees, oui_perdues), ("non", n_non, non_gagnees, non_perdues)):
            for i in range(n):
                if i < gagnees:
                    groupes = {"b2": "mauvais", "domaines_puis_b2": "bon"}
                elif i < gagnees + perdues:
                    groupes = {"b2": "bon", "domaines_puis_b2": "mauvais"}
                else:
                    groupes = {"b2": "bon", "domaines_puis_b2": "bon"}
                occs.append(occurrence(f"{langue}-{marque}-{i}", langue, domaines=marque, groupes=groupes))
    return occs


def test_arret_x7_3_mesure_sur_les_domaines_differents_gain_local(tmp_path):
    """Gain sur la population préinscrite, perte plus forte ailleurs : pas d'arrêt."""
    r = mesurer(tmp_path, jeu_x7_3(3, 0, 0, 8))
    for lecture in ("a_strict", "a_indulgent"):
        v = r["verdicts"]["x7_3"][lecture]
        assert v["delta"]["fr"]["valeur"] == pytest.approx(0.3) and v["delta"]["fr"]["n"] == 10
        assert v["arret"] == {"fr": False, "en": False}


def test_arret_x7_3_mesure_sur_les_domaines_differents_perte_locale(tmp_path):
    """Perte sur la population préinscrite, gain plus fort ailleurs : arrêt."""
    r = mesurer(tmp_path, jeu_x7_3(0, 3, 8, 0))
    assert r["verdicts"]["x7_3"]["a_strict"]["delta"]["en"]["valeur"] == pytest.approx(-0.3)
    assert r["verdicts"]["x7_3"]["a_strict"]["arret"] == {"fr": True, "en": True}


def test_arret_x7_3_cas_limite_ecart_nul(tmp_path):
    """« arrêt […] si le ΔA@1 ponctuel […] est nul ou négatif » : écart nul sur la population, gain ailleurs."""
    r = mesurer(tmp_path, jeu_x7_3(2, 2, 8, 0))
    assert r["verdicts"]["x7_3"]["a_strict"]["delta"]["fr"]["valeur"] == 0.0
    assert r["verdicts"]["x7_3"]["a_strict"]["arret"] == {"fr": True, "en": True}


# ------------------------------------------------------------------ McNemar : portée de chaque comparaison, Holm

def test_mcnemar_x7_3_ne_compte_que_les_domaines_differents(tmp_path):
    r = mesurer(tmp_path, jeu_x7_3(3, 1, 0, 8))
    for langue in ("fr", "en"):
        t = r["tests"][f"x7_3_{langue}"]
        assert (t["occurrences"], t["gagnees"], t["perdues"]) == (10, 3, 1)


def test_mcnemar_x7_4_compte_toutes_les_occurrences(tmp_path):
    """Négatif du précédent : la portée « domaines différents » ne s'applique pas à X7.4."""
    occs = jeu_x7_3(3, 1, 0, 8)
    for o in occs:
        o["groupes"]["lesk_puis_b2"] = o["groupes"]["domaines_puis_b2"]
    r = mesurer(tmp_path, occs)
    t = r["tests"]["x7_4_fr"]
    assert (t["occurrences"], t["gagnees"], t["perdues"]) == (20, 3, 9)
    assert r["tests"]["x7_3_fr"]["occurrences"] == 10


def test_mcnemar_x7_3_cas_limite_sans_sens_a_strict_hors_denominateur(tmp_path):
    occs = jeu_x7_3(3, 1, 0, 0)
    for langue in ("fr", "en"):
        occs.append(occurrence(f"{langue}-sans-A", langue, domaines="oui", etiquettes=(("P", "P"), ("N", "N")),
                               groupes={"b2": "mauvais", "domaines_puis_b2": "bon"}))
    r = mesurer(tmp_path, occs)
    assert (r["tests"]["x7_3_fr"]["occurrences"], r["tests"]["x7_3_fr"]["gagnees"]) == (10, 3)


def rejets_holm(valeurs_p, alpha):
    """La procédure séquentielle de Holm (1979), sans p ajustée : rejeter dans l'ordre croissant tant que
    p(i) <= alpha / (m - i + 1)."""
    m, rejetees = len(valeurs_p), set()
    for i, (nom, p) in enumerate(sorted(valeurs_p.items(), key=lambda kv: kv[1])):
        if p > alpha / (m - i):
            break
        rejetees.add(nom)
    return rejetees


@pytest.mark.parametrize("graine", GRAINES)
def test_holm_propriete_contre_la_procedure_sequentielle(graine):
    rng = random.Random(graine)
    for essai in range(300):
        ps = {f"c{i}": rng.choice([rng.random(), rng.random() / 20]) for i in range(rng.randint(1, 8))}
        ajustees = ev.holm(ps)
        for _ in range(5):
            alpha = rng.random() / 2
            assert {n for n, p in ajustees.items() if p <= alpha} == rejets_holm(ps, alpha), f"graine {graine}, {essai}"


def test_holm_sur_les_quatre_comparaisons_principales(tmp_path):
    """La correction porte sur les quatre comparaisons ensemble : fr 6 gagnées / 0 perdue (p = 2/64) devient 4 p."""
    occs = []
    for langue in ("fr", "en"):
        for i in range(10):
            g = "bon" if (langue == "fr" and i < 6) else "mauvais"
            occs.append(occurrence(f"{langue}-{i}", langue, domaines="oui",
                                   groupes={"b2": "mauvais", "lesk_puis_b2": g, "domaines_puis_b2": "mauvais"}))
    r = mesurer(tmp_path, occs)
    assert sorted(r["tests"]) == ["x7_3_en", "x7_3_fr", "x7_4_en", "x7_4_fr"]
    assert r["tests"]["x7_4_fr"]["p"] == pytest.approx(2 / 64)
    assert r["tests"]["x7_4_fr"]["p_holm"] == pytest.approx(4 * 2 / 64)
    assert [r["tests"][n]["p_holm"] for n in ("x7_3_en", "x7_3_fr", "x7_4_en")] == [1.0, 1.0, 1.0]


# ------------------------------------------------------------------ X décidé à l'arbitrage ; X7.3 sans objet

def test_x_decide_a_l_arbitrage_exclut_l_occurrence(tmp_path):
    """reference.exclusion : « marquée X par un annotateur ou par l'arbitrage » ; ligne « <occurrence>-M » à X."""
    occs = [occurrence("fr-1", "fr"), occurrence("fr-2", "fr", etiquettes=(("A", "N"), ("N", "N"))),
            occurrence("en-1", "en")]
    reference = lire_reference(tmp_path, occs, arbitrage=[("fr-2-M", "X")])
    assert [reference[o]["x"] for o in ("fr-1", "fr-2", "en-1")] == [False, True, False]


@pytest.mark.parametrize("sens, etiquette", [("fr-1-s01", "X"), ("fr-1-M", "A"), ("fr-1-M", "non"), ("fr-9-M", "X")])
def test_arbitrage_x_seulement_sur_une_ligne_m_existante(tmp_path, sens, etiquette):
    occs = [occurrence("fr-1", "fr", etiquettes=(("A", "N"), ("N", "N"))), occurrence("en-1", "en")]
    with pytest.raises(ev.Erreur):
        lire_reference(tmp_path, occs, arbitrage=[(sens, etiquette)])


def test_x7_3_sans_objet_si_une_langue_n_a_pas_de_domaines_differents(tmp_path):
    occs = [occurrence("fr-1", "fr", domaines="oui"), occurrence("en-1", "en", domaines="non")]
    r = mesurer(tmp_path, occs)
    for lecture in ("a_strict", "a_indulgent"):
        v = r["verdicts"]["x7_3"][lecture]
        assert v["delta"]["en"] == "sans_objet"
        assert v["arret"]["en"] == v["succes_4_7"]["en"] == v["abandon_4_7"]["en"] == "sans_objet"
        assert v["arret"]["fr"] is True and v["delta"]["fr"]["n"] == 1
