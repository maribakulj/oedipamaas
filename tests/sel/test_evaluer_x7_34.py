"""Cas calculés à la main pour l'évaluateur X7.3 / X7.4 (outils/sel/evaluer_x7_34.py)."""

import importlib.util
import json
import math
import sys
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RACINE / "outils" / "sel"))
spec = importlib.util.spec_from_file_location("evaluer_x7_34", RACINE / "outils" / "sel" / "evaluer_x7_34.py")
ev = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ev)

SENS = {"s1": ("A", "A"), "s2": ("A", "P"), "s3": ("N", "N"), "s4": ("P", "P")}
NOEUD = {"s1": 0, "s2": 1, "s3": 2, "s4": 3}


def test_tete_ex_aequo_en_esperance():
    v = ev.mesures_occurrence(SENS, [["s1", "s3"], ["s2", "s4"]], NOEUD)
    assert v["a_strict"] == 0.5            # s1 seul est A des deux
    assert v["a_indulgent"] == 0.5         # s1 ; s3 est N
    assert v["n"] == 0.5
    assert v["a_strict_noeud"] == 1.0      # s1 précède s3 dans le nœud
    assert v["n_noeud"] == 0.0
    assert v["abstention"] == 0.0
    assert v["rappel_a1"] == 0.5           # espérance : un des deux ex æquo, |adm| = 1
    assert v["rappel_a2"] == 1.0


def test_ndcg3_espere():
    # gains : s1 = 2, s2 = 1,5, s3 = 0, s4 = 1 ; idéal = 2 + 1,5/log2(3) + 1/2
    v = ev.mesures_occurrence(SENS, [["s1", "s3"], ["s2", "s4"]], NOEUD)
    d = [1.0, 1 / math.log2(3), 0.5]
    dcg = (2 + 0) * (d[0] + d[1]) / 2 + (1.5 + 1) * d[2] / 2   # le groupe 2 occupe les rangs 3 et 4
    ideal = 2 * d[0] + 1.5 * d[1] + 1 * d[2]
    assert v["ndcg3"] == pytest.approx(dcg / ideal)


def test_abstention_et_denominateurs():
    v = ev.mesures_occurrence({"s1": ("N", "N"), "s2": ("A", "N")}, [["s1", "s2"]], {"s1": 0, "s2": 1})
    assert v["a_strict"] is None and v["a_indulgent"] is None and v["ndcg3"] is None
    assert v["a_strict_tout"] == 0.0
    assert v["abstention"] == 1.0 and v["a_strict_selectif"] is None
    assert v["n"] == 0.5 and v["n_au_moins_un"] == 1.0


def test_rappel_espere():
    assert ev.rappel_espere([["a"], ["b", "c"], ["d"]], {"c", "d"}, 2) == pytest.approx(0.25)
    assert ev.rappel_espere([["a"], ["b", "c"], ["d"]], {"c", "d"}, 3) == pytest.approx(0.5)


def test_estimation_ponderee_et_appariee():
    vals = {o: {"p": {"m": x}} for o, x in (("o1", 1.0), ("o2", 0.0), ("o3", None))}
    g = ev.Groupe(["o1", "o2", "o3"], vals, {"o1": "t1", "o2": "t2", "o3": "t2"}, {"o1": 3.0, "o2": 1.0, "o3": 9.0})
    x = g.colonne("p", "m")
    sans, avec = g.estimer(x, "sans_poids"), g.estimer(x, "avec_poids")
    assert sans["valeur"] == 0.5 and avec["valeur"] == 0.75 and sans["n"] == 2
    assert g.estimer(x - x, "sans_poids")["ic95"] == [0.0, 0.0]
    assert g.estimer(x, "sans_poids") == sans       # déterminisme
    assert sans["ic95"] == [0.0, 1.0]


def test_mcnemar_et_holm():
    assert ev.mcnemar_exact(0, 0) == 1.0
    assert ev.mcnemar_exact(5, 0) == pytest.approx(2 * 0.5 ** 5)
    assert ev.mcnemar_exact(3, 3) == 1.0
    assert ev.holm({"a": 0.01, "b": 0.04, "c": 0.03, "d": 0.5}) == pytest.approx(
        {"a": 0.04, "c": 0.09, "b": 0.09, "d": 0.5})


def test_echantillon_r_gloses():
    par_langue = {"fr": [f"f{i}" for i in range(52)], "en": [f"e{i}" for i in range(10)]}
    choisies = ev.echantillon_r_gloses(par_langue)
    assert len([o for o in choisies if o.startswith("f")]) == 10      # 20 % de 52, arrondi
    assert len([o for o in choisies if o.startswith("e")]) == 2
    assert choisies == ev.echantillon_r_gloses(par_langue)


# ------------------------------------------------------------------ jeu synthétique de bout en bout

ENTETE = "occurrence\tsens\tetiquette_A_P_N_I\n"


def ecrire_jeu(d, etiquettes_2_fr="N", arbitrage="SEL-fr-1-s02\tP\n"):
    for n, e2 in (("1", "A"), ("2", etiquettes_2_fr)):
        a = d / f"annotateur_{n}"
        a.mkdir(parents=True, exist_ok=True)
        for langue in ("fr", "en"):
            o = f"SEL-{langue}-1"
            e = e2 if langue == "fr" else "A"
            (a / f"sel_{langue}_lot1.tsv").write_text(
                ENTETE + f"{o}\t{o}-s01\tA\n{o}\t{o}-s02\t{e}\n{o}\t{o}-M\tnon\n", encoding="utf-8")
    (d / "arbitrage.tsv").write_text("sens\tetiquette\n" + arbitrage, encoding="utf-8")


def test_reference_arbitre_les_desaccords_a_n(tmp_path):
    ecrire_jeu(tmp_path)
    reference, comptes, _ = ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")
    assert reference["SEL-fr-1"]["sens"] == {"SEL-fr-1-s01": ("A", "A"), "SEL-fr-1-s02": ("P", "P")}
    assert comptes == {"desaccords_sens": 1, "arbitres": 1, "desaccords_m": 0}


@pytest.mark.parametrize("e2, arbitrage", [
    ("N", ""),                                  # désaccord A/N non arbitré
    ("P", "SEL-fr-1-s02\tP\n"),                 # arbitrage d'un couple qui n'est pas A/N
    ("", ""),                                   # étiquette vide
])
def test_reference_refuse(tmp_path, e2, arbitrage):
    ecrire_jeu(tmp_path, e2, arbitrage)
    with pytest.raises(ev.Erreur):
        ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")


def classements_tsv(chemin, sens_par_occurrence, retirer=None):
    lignes = ["occurrence\tsens\tpolitique\tgroupe"]
    for o, sens in sens_par_occurrence.items():
        for p in ev.POLITIQUES:
            for i, s in enumerate(sens):
                if (o, p, s) == retirer:
                    continue
                # lesk* met le second sens en tête, b3 l'ordre du nœud, le reste est ex æquo
                g = 2 - i if p.startswith("lesk") else (i + 1 if p == "b3" else 1)
                lignes.append(f"{o}\t{s}\t{p}\t{g}")
    chemin.write_text("\n".join(lignes) + "\n", encoding="utf-8")


def test_classements_refusent_un_retrait(tmp_path):
    ecrire_jeu(tmp_path)
    reference, _, _ = ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")
    sens = {o: list(r["sens"]) for o, r in reference.items()}
    classements_tsv(tmp_path / "c.tsv", sens)
    ev.lire_classements(tmp_path / "c.tsv", reference)
    classements_tsv(tmp_path / "c.tsv", sens, retirer=("SEL-fr-1", "b2", "SEL-fr-1-s02"))
    with pytest.raises(ev.Erreur, match="retrait"):
        ev.lire_classements(tmp_path / "c.tsv", reference)


def test_mesurer_de_bout_en_bout_et_deterministe(tmp_path):
    ecrire_jeu(tmp_path)
    reference, _, _ = ev.construire_reference(tmp_path, tmp_path / "arbitrage.tsv")
    sens = {o: list(r["sens"]) for o, r in reference.items()}
    classements_tsv(tmp_path / "classements.tsv", sens)
    (tmp_path / "occ.tsv").write_text(
        "occurrence\ttexte\tlangue\tcat\tclasse\tgenre_groupe\tsource\tpoids\n"
        + "".join(f"SEL-{l}-1\tt-{l}\t{l}\tnom\t2\tg\ts\t2.0\n" for l in ("fr", "en")), encoding="utf-8")
    (tmp_path / "infos.tsv").write_text(
        "occurrence\tlangue\tnb_candidats\tdomaines_differents\tdeux_domaines_non_vides_distincts\n"
        + "".join(f"SEL-{l}-1\t{l}\t2\toui\tnon\n" for l in ("fr", "en")), encoding="utf-8")
    (tmp_path / "noeuds.tsv").write_text(
        "sens_fiche\tnature\n" + "".join(f"{s}\twordnet\n" for v in sens.values() for s in v), encoding="utf-8")
    sorties = []
    for nom in ("r1", "r2"):
        code = ev.main(["mesurer", "--annotations", str(tmp_path), "--arbitrage", str(tmp_path / "arbitrage.tsv"),
                        "--classements", str(tmp_path / "classements.tsv"), "--infos", str(tmp_path / "infos.tsv"),
                        "--occurrences", str(tmp_path / "occ.tsv"), "--noeuds", str(tmp_path / "noeuds.tsv"),
                        "--sortie", str(tmp_path / nom)])
        assert code == 0
        sorties.append((tmp_path / nom / "resultats.json").read_bytes())
    assert sorties[0] == sorties[1]
    r = json.loads(sorties[0])
    ens = r["mesures"]["fr"]["ensemble"]["ensemble"]
    # fr : s02 est P après arbitrage ; le mettre en tête fait perdre A@1 strict, pas l'indulgent
    assert ens["politiques"]["b2"]["sans_poids"]["a_strict"]["valeur"] == 0.5
    assert ens["politiques"]["lesk_puis_b2"]["sans_poids"]["a_strict"]["valeur"] == 0.0
    assert ens["ecarts_b2"]["lesk_puis_b2"]["sans_poids"]["a_strict"]["valeur"] == -0.5
    assert ens["ecarts_b2"]["lesk_puis_b2"]["sans_poids"]["a_indulgent"]["valeur"] == 0.0
    # en : les deux sens sont A, l'écart est nul dans les deux lectures
    assert r["mesures"]["en"]["ensemble"]["ensemble"]["ecarts_b2"]["lesk_puis_b2"]["sans_poids"]["a_strict"]["valeur"] == 0.0
    assert r["verdicts"]["x7_4"]["a_strict"]["arret"] is True
    assert r["couverture"]["fr"]["evaluees"] == 1
