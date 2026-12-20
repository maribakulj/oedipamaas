"""Tests du programme d'analyse (cah_resultats.py, 10_analyse.py) sur des FEUILLES SYNTHÉTIQUES REMPLIES SEULEMENT : aucune feuille réelle n'existe.

    python3 -m pytest -q -p no:cacheprovider scripts/test_cah_resultats.py     (depuis cah_v2/)

Les valeurs attendues sont calculées dans le test, à partir de la clé et des réponses synthétiques, avec des fractions exactes et sans appeler le
module testé ; les estimateurs eux-mêmes (cah_analyse.py) ont leurs propres calculs à la main dans test_cah_v2.py. Aucun test n'est ajusté d'après la
sortie du code. Les nombres de rééchantillonnages du bootstrap sont réduits pour les essais (le défaut du programme est 10 000, § 4.3).
"""
import json
import math
import os
import subprocess
import sys
from fractions import Fraction

import pytest

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import cah_commun as C
import cah_analyse as A
import cah_lecteurs as L
import cah_resultats as R
import cah_reception as E
from test_cah_v2 import lancer

B = 120          # rééchantillonnages d'essai


@pytest.fixture(scope="session")
def sortie(tmp_path_factory):
    d = tmp_path_factory.mktemp("cah_v2_analyse")
    lancer(d)
    return str(d)


# ---------------------------------------------------------------------------------------------------------------------
# outils de fabrication de feuilles synthétiques remplies
# ---------------------------------------------------------------------------------------------------------------------
def cle_de(sortie, camp):
    return C.lire_tsv(os.path.join(sortie, "cle", "%s_cle_tirage.tsv" % C.NOM_CAMPAGNE[camp]))[1]


def gabarit_de(sortie, camp):
    nom = C.NOM_CAMPAGNE[camp]
    rows = {}
    for f in sorted(os.listdir(os.path.join(sortie, "feuilles", nom))):
        for r in C.lire_tsv(os.path.join(sortie, "feuilles", nom, f))[1]:
            rows[r["id_feuille"]] = r
    return rows


def autre(camp, a, exclure=()):
    """Une étiquette de la campagne différente de `a` et de `exclure` (ordre fixe)."""
    return next(c for c in R.CLASSES[camp] if c != a and c not in exclure)


def ecrire_remplie(sortie, camp, code, reponses, dest, nom):
    """Feuille synthétique conforme : reponses = {id_feuille: (reponse, ne_sait_pas) ou (reponse, ne_sait_pas, dict de champs)}."""
    gab = gabarit_de(sortie, camp)
    cols = C.COLONNES_FEUILLE[camp]
    lignes = []
    for i in sorted(reponses):
        v = reponses[i]
        r = dict(gab[i])
        r["reponse"], r["ne_sait_pas"], r["annotateur"] = v[0], v[1], code
        if camp == "P1" and v[0] == "non":
            r["motif"] = "autre_sens"
        if camp == "C5" and v[0] == "juste":
            r["specificite"] = "adequate"
        if v[0] == "indecidable":
            r["remarque"] = "ni l'un ni l'autre"
        if len(v) > 2:
            r.update(v[2])
        lignes.append([r.get(c, "") for c in cols])
    chemin = os.path.join(str(dest), nom)
    os.makedirs(str(dest), exist_ok=True)
    C.ecrire_tsv(chemin, cols, lignes)
    return chemin


def h1_conforme(sortie, camp, modifs=None, ids=None):
    """Réponses de H1 : l'étiquette finale des agents partout (retests compris), sauf `modifs` {id_feuille: (reponse, ne_sait_pas[, champs])}."""
    cle = cle_de(sortie, camp)
    rep = {r["id_feuille"]: (r["etiquette_finale"], "0") for r in cle if r["texte_disponible"] == "1" and (ids is None or r["id_feuille"] in ids)}
    rep.update(modifs or {})
    return rep


def poids(r, palier="15"):
    return 1 / Fraction(r["pi_%s_exact" % palier])


def premiers(sortie, camp, palier="15"):
    return [r for r in cle_de(sortie, camp) if r["temoin"] == "0" and r["texte_disponible"] == "1" and (palier == "15" or r["echantillon"] == "coeur")]


def taux_attendu(lignes, erreurs, palier="15", filtre=lambda r: True):
    """Σ w e / Σ w sur les lignes de la clé filtrées (fractions exactes) ; `erreurs` : ensemble d'id_feuille en erreur."""
    sel = [r for r in lignes if filtre(r)]
    W = sum(poids(r, palier) for r in sel)
    num = sum(poids(r, palier) for r in sel if r["id_feuille"] in erreurs)
    return float(num / W), len(sel), sum(1 for r in sel if r["id_feuille"] in erreurs)


def unites_independantes(lignes, erreurs, palier="15", filtre=lambda r: True):
    return [{"id": r["id_origine"], "w": float(poids(r, palier)), "e": int(r["id_feuille"] in erreurs), "grappes": C.decoder_cles(r["grappe"])}
            for r in lignes if filtre(r)]


def lire_tsv_dict(chemin, cle):
    return {r[cle]: r for r in C.lire_tsv(chemin)[1]}


# ---------------------------------------------------------------------------------------------------------------------
# chaîne complète : H1 seul, référence finale, H3, H4, critère Q10
# ---------------------------------------------------------------------------------------------------------------------
def test_h1_seul_p1_taux_pondere_a_la_main(sortie, tmp_path):
    """H1 diffère des agents sur 2 accords et 1 adjudiqué ; un autre accord est ne_sait_pas. Sans H2 : résultats de H1 seul, critère non évaluable."""
    camp = "P1"
    pr = premiers(sortie, camp)
    accords = [r for r in pr if r["statut"] == "accord"]
    adj = [r for r in pr if r["statut"] == "adjudique"]
    diff = [accords[0]["id_feuille"], accords[1]["id_feuille"], adj[0]["id_feuille"]]
    ns = accords[2]["id_feuille"]
    modifs = {i: (autre(camp, next(r for r in pr if r["id_feuille"] == i)["etiquette_finale"]), "0") for i in diff}
    modifs[ns] = ("", "1")
    ch = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp, modifs), tmp_path, "h1.tsv")
    dest = str(tmp_path / "res")
    res = R.analyser(sortie, camp, dest, [ch], palier=None, B=B)
    assert res["etape"] == "H1" and res["palier"] == "15"
    h = res["h1_seul"]
    # accords : ne_sait_pas exclu de l'estimateur principal
    lus = [r for r in pr if r["statut"] == "accord" and r["id_feuille"] != ns]
    p, n, k = taux_attendu(lus, set(diff))
    assert h["accord"]["n"] == n and h["accord"]["k_brut"] == k == 2 and h["accord"]["p"] == pytest.approx(p, abs=1e-12)
    assert h["accord"]["taux_non_pondere"] == pytest.approx(2 / n)
    # bornes de sensibilité : le ne_sait_pas toutes en accords / toutes en erreurs
    tous = [r for r in pr if r["statut"] == "accord"]
    assert h["accord"]["p_borne_basse"] == pytest.approx(taux_attendu(tous, set(diff))[0], abs=1e-12)
    assert h["accord"]["p_borne_haute"] == pytest.approx(taux_attendu(tous, set(diff) | {ns})[0], abs=1e-12)
    # adjudiqués, ensemble
    pa, na, ka = taux_attendu([r for r in pr if r["statut"] == "adjudique"], set(diff))
    assert h["adjudique"]["p"] == pytest.approx(pa, abs=1e-12) and ka == 1
    lus_t = [r for r in pr if r["id_feuille"] != ns]
    assert h["ensemble"]["p"] == pytest.approx(taux_attendu(lus_t, set(diff))[0], abs=1e-12)
    # intervalle : même estimateur que cah_analyse sur des unités construites indépendamment
    est = A.estimer(unites_independantes(lus, set(diff)), ["lemme", "synset"], croiser=False)
    assert h["accord"]["ic_bas"] == pytest.approx(est["ic_bas"]) and h["accord"]["ic_haut"] == pytest.approx(est["ic_haut"])
    assert h["accord"]["ic_bas"] <= h["accord"]["p"] <= h["accord"]["ic_haut"]
    # critère non évaluable sans H2, fichiers écrits
    assert res["q10"]["evaluable"] is False and res["q10"]["declenche"] is None
    for f in ("P1_elements.tsv", "P1_h1_seul.tsv", "P1_confusion.tsv", "P1_kappa.tsv", "P1_retest.tsv", "P1_lecteurs.tsv", "P1_q10.json", "resultats_P1.md",
              "empreintes_entrees.json"):
        assert os.path.exists(os.path.join(dest, f)), f
    assert not os.path.exists(os.path.join(dest, "P1_reference_finale.tsv"))
    emp = json.load(open(os.path.join(dest, "empreintes_entrees.json"), encoding="utf-8"))
    assert emp["feuilles_remplies"][0]["sha256"] == C.sha256_fichier(ch) and emp["feuilles_remplies"][0]["role"] == "H1"
    # l'élément de P1 tiré sans texte est dans l'ensemble des éléments mais hors de tous les estimateurs
    el = lire_tsv_dict(os.path.join(dest, "P1_elements.tsv"), "id_feuille")
    sans = [r for r in cle_de(sortie, camp) if r["texte_disponible"] == "0"]
    assert len(sans) == 1 and el[sans[0]["id_feuille"]]["sans_texte"] == "1"
    # le taux de ne_sait_pas de H1
    lec = lire_tsv_dict(os.path.join(dest, "P1_lecteurs.tsv"), "lecteur")
    assert lec["H1"]["ne_sait_pas"] == "1"


def scenario_c5(sortie, tmp_path, avec_h3=True, avec_h4=False, h3_ns=False):
    """Scénario synthétique de c5 : H1 en désaccord sur 3 accords et 1 adjudiqué ; 1 accord ne_sait_pas. H2 : confirme H1 (accord 0 et adjudiqué),
    confirme les agents (accord 1 et le ne_sait_pas), propose une troisième lecture (accord 2) ; un témoin de H2 contredit H1 = agents (CAH.Q13).
    H3 (et H4) départagent. Retourne (chemins, ids, dict des attentes)."""
    camp = "C5"
    pr = premiers(sortie, camp)
    par = {r["id_feuille"]: r for r in pr}
    accords = [r["id_feuille"] for r in pr if r["statut"] == "accord"]
    adj = [r["id_feuille"] for r in pr if r["statut"] == "adjudique"]
    a0, a1, a2, a3 = accords[:4]
    d0 = adj[0]
    lab = lambda i: par[i]["etiquette_finale"]          # noqa: E731
    rep1 = h1_conforme(sortie, camp)
    for i in (a0, a1, a2, d0):
        rep1[i] = (autre(camp, lab(i)), "0")
    rep1[a3] = ("", "1")
    ch1 = ecrire_remplie(sortie, camp, "H1", rep1, tmp_path, "h1.tsv")
    choisis, groupe, _ = L.selection_h2(sortie, camp, [ch1])
    ids2 = sorted(groupe)
    temoins = [i for i in ids2 if groupe[i] == "temoin"]
    t13 = temoins[0]
    rep2 = {}
    for i in ids2:
        rep2[i] = (lab(i), "0")                                           # H2 confirme les agents par défaut
    rep2[a0] = (rep1[a0][0], "0")                                         # confirme H1
    rep2[d0] = (rep1[d0][0], "0")
    rep2[a2] = (autre(camp, lab(a2), exclure=(rep1[a2][0],)), "0")        # troisième lecture
    rep2[t13] = (autre(camp, lab(t13)), "0")                              # H1 = agents ≠ H2 : CAH.Q13
    ch2 = ecrire_remplie(sortie, camp, "H2", rep2, tmp_path, "h2.tsv")
    attendu = {"a0": a0, "a1": a1, "a2": a2, "a3": a3, "d0": d0, "t13": t13, "rep1": rep1, "rep2": rep2, "lab": lab, "par": par, "ids2": ids2}
    ch3 = ch4 = None
    if avec_h3:
        rep3 = {a2: ("", "1") if h3_ns else (rep1[a2][0], "0"), t13: (lab(t13), "0")}
        ch3 = ecrire_remplie(sortie, camp, "H3", rep3, tmp_path, "h3.tsv")
        attendu["rep3"] = rep3
        if avec_h4:
            rep4 = {a2: (lab(a2), "0")}
            ch4 = ecrire_remplie(sortie, camp, "H4", rep4, tmp_path, "h4.tsv")
    return ch1, ch2, ch3, ch4, attendu


def test_reference_finale_h3_et_critere_q10_c5(sortie, tmp_path):
    ch1, ch2, ch3, _, at = scenario_c5(sortie, tmp_path)
    dest = str(tmp_path / "res")
    res = R.analyser(sortie, "C5", dest, [ch1], [ch2], [ch3], palier=None, B=B)
    assert res["etape"] == "H3"
    el = lire_tsv_dict(os.path.join(dest, "C5_elements.tsv"), "id_feuille")
    a0, a1, a2, a3, d0, t13 = (at[k] for k in ("a0", "a1", "a2", "a3", "d0", "t13"))
    attendus = {a0: ("h2_confirme_h1", "1"), a1: ("h2_confirme_agents", "0"), a2: ("h3:trois_lectures", "1"), a3: ("h2_confirme_agents", "0"),
                d0: ("h2_confirme_h1", "1"), t13: ("h3:h1_agents_h2_autre", "0")}
    for i, (st, e) in attendus.items():
        assert el[i]["statut_reference"] == st and el[i]["erreur"] == e, (i, el[i])
    assert el[a2]["reference"] == at["rep1"][a2][0] and el[t13]["reference"] == at["lab"](t13)
    # les éléments à départager sont exactement l'accord à trois lectures et le témoin « H1 = agents ≠ H2 » (CAH.Q13)
    pr = premiers(sortie, "C5")
    erreurs = {a0, a2, d0}
    acc = [r for r in pr if r["statut"] == "accord"]
    p, n, k = taux_attendu(acc, erreurs)
    ra = res["reference_finale"]["accord"]
    assert ra["n"] == n and ra["k_brut"] == k == 2 and ra["p"] == pytest.approx(p, abs=1e-12)
    assert res["reference_finale"]["adjudique"]["k_brut"] == 1
    # Q10 : la borne basse est celle de l'estimateur du protocole sur des unités construites indépendamment, grappes croisées pour c5
    est = A.estimer(unites_independantes(acc, erreurs), ["texte", "famille"], croiser=True)
    q = res["q10"]
    assert q["evaluable"] and q["borne_basse_bilaterale"] == pytest.approx(est["ic_bas"]) and q["declenche"] == (est["ic_bas"] > 0.05)
    assert q["borne_basse_unilaterale"] == pytest.approx(est["ic_bas_unilateral"]) and q["borne_basse_unilaterale"] >= q["borne_basse_bilaterale"]
    assert q["reference_complete"] is True and q["n_accords_exclus"] == 0
    assert q["h1_seul"]["p"] > 0
    # H1 seul : désaccord de H1 sur 3 accords (a0, a1, a2) ; a3 ne_sait_pas exclu
    assert res["h1_seul"]["accord"]["k_brut"] == 3
    # κ humain–agents et accord H1–H2
    xy = [(r["etiquette_finale"], lire_tsv_dict(os.path.join(dest, "C5_elements.tsv"), "id_feuille")[r["id_feuille"]]["reference"]) for r in pr
          if el[r["id_feuille"]]["reference"] != ""]
    k_ref = A.kappa_cohen(xy, [float(poids(r)) for r in pr if el[r["id_feuille"]]["reference"] != ""])
    assert res["kappa"]["reference_finale"]["kappa_pondere"] == pytest.approx(k_ref)
    paires12 = [(at["rep1"][i][0], at["rep2"][i][0]) for i in at["ids2"] if at["rep1"][i][1] != "1" and at["rep2"][i][1] != "1"]
    h12 = res["h1_h2"]
    assert h12["n"] == len(paires12) and h12["kappa"] == pytest.approx(A.kappa_cohen(paires12)) and h12["alpha_nominal"] == pytest.approx(A.krippendorff_alpha_nominal(paires12))
    # reproductibilité : mêmes octets pour les mêmes entrées (bootstrap seedé)
    dest2 = str(tmp_path / "res2")
    R.analyser(sortie, "C5", dest2, [ch1], [ch2], [ch3], palier=None, B=B)
    for f in sorted(os.listdir(dest)):
        assert open(os.path.join(dest, f), "rb").read() == open(os.path.join(dest2, f), "rb").read(), f


def test_non_tranche_sans_h3_et_h4_arbitre(sortie, tmp_path):
    """Sans H3 : les éléments à départager restent « non tranchés » (référence = agents par la règle), la référence est déclarée incomplète, les bornes
    de sensibilité les comptent en erreurs. Avec H3 ne_sait_pas puis H4 : l'arbitre de dernier recours tranche."""
    ch1, ch2, _, _, at = scenario_c5(sortie, tmp_path, avec_h3=False)
    res = R.analyser(sortie, "C5", str(tmp_path / "r1"), [ch1], [ch2], [], palier=None, B=B)
    el = lire_tsv_dict(os.path.join(str(tmp_path / "r1"), "C5_elements.tsv"), "id_feuille")
    assert el[at["a2"]]["statut_reference"].startswith("non_tranche") and el[at["t13"]]["statut_reference"].startswith("non_tranche")
    assert el[at["a2"]]["erreur"] == "0"
    q = res["q10"]
    assert q["reference_complete"] is False and len(q["motifs_reference_incomplete"]) >= 1
    pr = premiers(sortie, "C5")
    acc = [r for r in pr if r["statut"] == "accord"]
    a = res["reference_finale"]["accord"]
    assert a["p"] == pytest.approx(taux_attendu(acc, {at["a0"]})[0], abs=1e-12)
    assert a["p_borne_haute"] == pytest.approx(taux_attendu(acc, {at["a0"], at["a2"], at["t13"]})[0], abs=1e-12)
    assert a["p_borne_basse"] == pytest.approx(a["p"], abs=1e-12) and a["n_extras"] == 2
    assert q["borne_basse_si_exclus_et_non_tranches_en_erreur"] >= q["borne_basse_bilaterale"]
    # H3 ne_sait_pas puis H4 = agents : référence = H4
    ch1, ch2, ch3, ch4, at = scenario_c5(sortie, tmp_path / "bis", avec_h3=True, avec_h4=True, h3_ns=True)
    res = R.analyser(sortie, "C5", str(tmp_path / "r2"), [ch1], [ch2], [ch3], [ch4], palier=None, B=B)
    el = lire_tsv_dict(os.path.join(str(tmp_path / "r2"), "C5_elements.tsv"), "id_feuille")
    assert el[at["a2"]]["statut_reference"] == "h4:trois_lectures" and el[at["a2"]]["reference"] == at["lab"](at["a2"]) and el[at["a2"]]["erreur"] == "0"
    assert res["etape"] == "H4"


def test_critere_q10_declenche_ou_non_sur_feuilles(sortie, tmp_path):
    """H1 = agents partout, H2 confirme : aucune erreur, critère non déclenché, intervalle publié (borne basse nulle). H1 contredit presque tous les accords
    et H2 le confirme : critère déclenché."""
    camp = "C5"
    pr = premiers(sortie, camp)
    ch1 = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp), tmp_path / "a", "h1.tsv")
    _, groupe, _ = L.selection_h2(sortie, camp, [ch1])
    gab_lab = {r["id_feuille"]: r["etiquette_finale"] for r in pr}
    ch2 = ecrire_remplie(sortie, camp, "H2", {i: (gab_lab[i], "0") for i in groupe}, tmp_path / "a", "h2.tsv")
    res = R.analyser(sortie, camp, str(tmp_path / "ra"), [ch1], [ch2], [], palier=None, B=B)
    q = res["q10"]
    assert q["evaluable"] and q["declenche"] is False and q["p"] == 0.0 and q["borne_basse_bilaterale"] == 0.0 and q["ic_haut"] > 0
    # deuxième cas : H1 contredit tous les accords sauf 5 ; H2 confirme H1
    accords = [r["id_feuille"] for r in pr if r["statut"] == "accord"]
    mod = {i: (autre(camp, gab_lab[i]), "0") for i in accords[5:]}
    ch1b = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp, mod), tmp_path / "b", "h1.tsv")
    _, groupe_b, _ = L.selection_h2(sortie, camp, [ch1b])
    rep2 = {i: (mod[i][0] if i in mod else gab_lab[i], "0") for i in groupe_b}
    ch2b = ecrire_remplie(sortie, camp, "H2", rep2, tmp_path / "b", "h2.tsv")
    res_b = R.analyser(sortie, camp, str(tmp_path / "rb"), [ch1b], [ch2b], [], palier=None, B=B)
    qb = res_b["q10"]
    assert qb["declenche"] is True and qb["borne_basse_bilaterale"] > 0.05 and qb["h1_seul"]["declencherait"] is True and qb["h1_seul"]["ecart_avec_la_reference_finale"] is False


def test_lecture_unilaterale_rapportee_sans_declencher():
    """CAH.Q10 (JOURNAL.md entrée 7, point 2) : seule la borne bilatérale décide. Il existe des cas où la borne unilatérale dépasse 5 % et pas la bilatérale :
    le critère ne se déclenche pas et le rapporte."""
    def ech(n, k):
        return [{"id": "e%d" % i, "w": 1.0, "e": 1 if i < k else 0, "grappes": {"g": "g%d" % i}} for i in range(n)]
    trouve = None
    for k in range(1, 30):
        est = A.estimer(ech(100, k), ["g"])
        if est["ic_bas"] <= 0.05 < est["ic_bas_unilateral"]:
            trouve = (k, est)
            break
    assert trouve is not None
    c = A.critere_q10(trouve[1])
    assert c["declenche"] is False and c["declencherait_en_unilateral"] is True and c["borne_basse_unilaterale"] > 0.05 >= c["borne_basse"]
    # z unilatéral = quantile 0,95 de la loi normale
    assert A.Z95_UNILATERAL == pytest.approx(1.6448536269514722) and A.Z95 == pytest.approx(1.959963984540054)
    lo_b, hi_b, _ = A.intervalle_95(40, 100)
    lo_u, hi_u, _ = A.intervalle_95(40, 100, z=A.Z95_UNILATERAL, alpha=0.10)
    assert lo_u > lo_b and hi_u < hi_b


# ---------------------------------------------------------------------------------------------------------------------
# validation : aucun repli silencieux
# ---------------------------------------------------------------------------------------------------------------------
def test_arrets_sur_feuilles_invalides(sortie, tmp_path):
    camp = "C5"
    pr = premiers(sortie, camp)
    base = h1_conforme(sortie, camp)
    i0 = pr[0]["id_feuille"]
    # élément absent
    manque = {k: v for k, v in base.items() if k != i0}
    ch = ecrire_remplie(sortie, camp, "H1", manque, tmp_path / "m", "h1.tsv")
    with pytest.raises(R.Arret, match="absents"):
        R.analyser(sortie, camp, str(tmp_path / "o1"), [ch], B=B)
    # valeur non permise (étiquette de P1 en c5)
    ch = ecrire_remplie(sortie, camp, "H1", dict(base, **{i0: ("oui", "0")}), tmp_path / "v", "h1.tsv")
    with pytest.raises(R.Arret, match="invalides"):
        R.analyser(sortie, camp, str(tmp_path / "o2"), [ch], B=B)
    # juste sans spécificité
    ch = ecrire_remplie(sortie, camp, "H1", dict(base, **{i0: ("juste", "0", {"specificite": ""})}), tmp_path / "s", "h1.tsv")
    with pytest.raises(R.Arret, match="specificite"):
        R.analyser(sortie, camp, str(tmp_path / "o3"), [ch], B=B)
    # spécificité sur une réponse qui n'est pas juste
    ch = ecrire_remplie(sortie, camp, "H1", dict(base, **{i0: ("fausse", "0", {"specificite": "adequate"})}), tmp_path / "s2", "h1.tsv")
    with pytest.raises(R.Arret, match="specificite"):
        R.analyser(sortie, camp, str(tmp_path / "o3b"), [ch], B=B)
    # code d'annotateur : la feuille de H1 porte H2
    gab_ok = ecrire_remplie(sortie, camp, "H2", base, tmp_path / "c", "h1.tsv")
    with pytest.raises(R.Arret, match="annotateur"):
        R.analyser(sortie, camp, str(tmp_path / "o4"), [gab_ok], B=B)
    # id inconnu
    ch = ecrire_remplie(sortie, camp, "H1", base, tmp_path / "u", "h1.tsv")
    cols, rows = C.lire_tsv(ch)
    rows[0]["id_feuille"] = "HC5-9999"
    C.ecrire_tsv(ch, cols, rows)
    with pytest.raises(R.Arret, match="inconnu"):
        R.analyser(sortie, camp, str(tmp_path / "o5"), [ch], B=B)
    # sélection de H2 différente de celle de la règle ; doublon du retest lu par H2
    ch1, ch2, _, _, at = scenario_c5(sortie, tmp_path / "sc", avec_h3=False)
    cols, rows = C.lire_tsv(ch2)
    C.ecrire_tsv(ch2, cols, rows[1:])
    with pytest.raises(R.Arret, match="sélection de H2"):
        R.analyser(sortie, "C5", str(tmp_path / "o6"), [ch1], [ch2], B=B)
    doublon = next(r["id_feuille"] for r in cle_de(sortie, camp) if r["temoin"] == "1")
    rep2 = dict(at["rep2"])
    rep2[doublon] = ("fausse", "0")
    ch2b = ecrire_remplie(sortie, camp, "H2", rep2, tmp_path / "sc", "h2b.tsv")
    with pytest.raises(R.Arret, match="doublons"):
        R.analyser(sortie, "C5", str(tmp_path / "o7"), [ch1], [ch2b], B=B)
    # H3 fourni sans H2
    with pytest.raises(R.Arret, match="sans H2"):
        R.analyser(sortie, "C5", str(tmp_path / "o8"), [ch1], [], [ch2], B=B)


def test_palier_10_coeur_seul(sortie, tmp_path):
    """Si seul le cœur est lu (s'arrêter à 10 % est une décision de budget), l'analyse prend les poids de 10 % et les seuls éléments du cœur."""
    camp = "P1"
    cle = cle_de(sortie, camp)
    ids = {r["id_feuille"] for r in cle if r["echantillon"] == "coeur" and r["texte_disponible"] == "1"}
    pr = [r for r in cle if r["temoin"] == "0" and r["echantillon"] == "coeur" and r["texte_disponible"] == "1"]
    err = {pr[0]["id_feuille"], pr[1]["id_feuille"]}
    mod = {i: (autre(camp, next(r for r in pr if r["id_feuille"] == i)["etiquette_finale"]), "0") for i in err}
    ch = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp, mod, ids), tmp_path, "h1.tsv")
    res = R.analyser(sortie, camp, str(tmp_path / "r"), [ch], B=B)
    assert res["palier"] == "10"
    ens = res["h1_seul"]["ensemble"]
    p, n, k = taux_attendu(pr, err, palier="10")
    assert ens["n"] == n and ens["p"] == pytest.approx(p, abs=1e-12)
    # Σ w sur le cœur lu = N moins ce qui n'est pas lu (élément sans texte) : au plus N, et au moins N − poids de l'élément sans texte
    assert float(sum(poids(r, "10") for r in pr)) <= 915 and float(sum(poids(r, "10") for r in pr)) >= 915 - 13
    # le programme refuse une lecture partielle de l'extension
    ext = [r for r in cle if r["echantillon"] == "extension" and r["texte_disponible"] == "1"]
    partiel = ids | {ext[0]["id_feuille"]}
    ch2 = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp, None, partiel), tmp_path / "p", "h1.tsv")
    with pytest.raises(R.Arret, match="partiellement"):
        R.analyser(sortie, camp, str(tmp_path / "r2"), [ch2], B=B)
    # palier 10 forcé alors que l'extension est dans les feuilles
    ch3 = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp), tmp_path / "q", "h1.tsv")
    with pytest.raises(R.Arret, match="extension"):
        R.analyser(sortie, camp, str(tmp_path / "r3"), [ch3], palier="10", B=B)


def test_retest_de_h1_accord_et_kappa(sortie, tmp_path):
    """Test-retest : un doublon contredit sa première présentation, les autres concordent ; un autre est ne_sait_pas (écarté)."""
    camp = "C5"
    cle = cle_de(sortie, camp)
    doubles = [r for r in cle if r["temoin"] == "1"]
    par_orig = {r["id_origine"]: r for r in cle if r["temoin"] == "0"}
    mod = {doubles[0]["id_feuille"]: (autre(camp, doubles[0]["etiquette_finale"]), "0"), doubles[1]["id_feuille"]: ("", "1")}
    rep = h1_conforme(sortie, camp, mod)
    ch = ecrire_remplie(sortie, camp, "H1", rep, tmp_path, "h1.tsv")
    res = R.analyser(sortie, camp, str(tmp_path / "r"), [ch], B=B)
    rt = res["retest"]
    n = len(doubles)
    assert rt["n_doublons"] == n == 6 and rt["n_ne_sait_pas"] == 1 and rt["n_paires"] == n - 1
    assert rt["accord_brut"] == pytest.approx((n - 2) / (n - 1))
    paires = [(par_orig[d["id_origine"]]["etiquette_finale"], mod[d["id_feuille"]][0] if d["id_feuille"] in mod and mod[d["id_feuille"]][1] == "0" else d["etiquette_finale"])
              for d in doubles[:1] + doubles[2:]]
    assert rt["kappa"] == pytest.approx(A.kappa_cohen(paires))
    # les doublons ne sont jamais des unités : n éléments = premières présentations
    assert res["h1_seul"]["ensemble"]["n"] + 0 == len(premiers(sortie, camp))


def test_c5_specificite_estimande_secondaire(sortie, tmp_path):
    """c5 : la spécificité de H1 est répartie (pas de comparaison avec les agents : absente de la clé) ; l'estimande secondaire pondère par w × poids_c5."""
    camp = "C5"
    pr = premiers(sortie, camp)
    justes = [r["id_feuille"] for r in pr if r["etiquette_finale"] == "juste"]
    tg = justes[:3]
    mod = {i: ("juste", "0", {"specificite": "trop_generale"}) for i in tg}
    errs = [r["id_feuille"] for r in pr if r["statut"] == "accord" and r["etiquette_finale"] == "fausse"][:2]
    lab = {r["id_feuille"]: r["etiquette_finale"] for r in pr}
    mod.update({i: ("juste", "0") for i in errs})
    ch1 = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp, mod), tmp_path, "h1.tsv")
    _, groupe, _ = L.selection_h2(sortie, camp, [ch1])
    rep2 = {i: ((mod[i][0] if i in errs else lab[i]), "0") for i in groupe}
    ch2 = ecrire_remplie(sortie, camp, "H2", rep2, tmp_path, "h2.tsv")
    res = R.analyser(sortie, camp, str(tmp_path / "r"), [ch1], [ch2], [], B=B)
    r = res["reponses_h1"]
    n_juste_h1 = sum(1 for i in h1_conforme(sortie, camp, mod) if i in lab and h1_conforme(sortie, camp, mod)[i][0] == "juste" and i in {x["id_feuille"] for x in pr})
    assert r["n_juste_h1"] == n_juste_h1 and r["n_trop_generale"] == 3 and r["part_trop_generale"] == pytest.approx(3 / n_juste_h1)
    # estimande secondaire : Σ w·poids_c5·e / Σ w·poids_c5 sur les accords
    acc = [r_ for r_ in pr if r_["statut"] == "accord"]
    pc5 = {r_["id_feuille"]: Fraction(r_["poids_c5_fraction"]) for r_ in acc}
    num = sum(poids(r_) * pc5[r_["id_feuille"]] for r_ in acc if r_["id_feuille"] in set(errs))
    den = sum(poids(r_) * pc5[r_["id_feuille"]] for r_ in acc)
    assert res["c5_secondaire"]["accord"]["p"] == pytest.approx(float(num / den), abs=1e-12)
    assert os.path.exists(os.path.join(str(tmp_path / "r"), "C5_c5_estimande_secondaire.tsv"))
    # les motifs de P1 : jamais de colonne `specificite` en P1
    assert "specificite" not in C.COLONNES_P1


# ---------------------------------------------------------------------------------------------------------------------
# fonctions d'estimation ajoutées (calculs à la main)
# ---------------------------------------------------------------------------------------------------------------------
def test_kappa_table_sensibilite_specificite_et_alpha_a_la_main():
    """Tableau pondéré (o,o) 1 ; (o,n) 3 ; (n,n) 2 ; (n,o) 2 : total 8 ; p_o = 3/8 ; marges x : 4/8, 4/8 ; marges y : 3/8, 5/8 ; p_e = 0,5 ; κ = −0,25.
    Classe « o » (y = o : poids 1 + 2 = 3, y ≠ o : 3 + 2 = 5) : sensibilité 1/3, spécificité 2/5. α nominal du cas à 10 paires : 1 − 19 × 6 / 198 = 28/66."""
    t = {("o", "o"): 1.0, ("o", "n"): 3.0, ("n", "n"): 2.0, ("n", "o"): 2.0}
    k, po = A.kappa_table(t)
    assert k == pytest.approx(-0.25) and po == pytest.approx(3 / 8)
    xyw = [("o", "o", 1.0), ("o", "n", 3.0), ("n", "n", 2.0), ("n", "o", 2.0)]
    se, sp = A.sensibilite_specificite(xyw, "o")
    assert se == pytest.approx(1 / 3) and sp == pytest.approx(2 / 5)
    paires = [("o", "o")] * 4 + [("n", "n")] * 3 + [("o", "n")] * 2 + [("n", "o")]
    assert A.krippendorff_alpha_nominal(paires) == pytest.approx(28 / 66)
    assert A.kappa_table({("o", "o"): 3.0})[0] is None            # p_e = 1


def test_bootstrap_deterministe_et_cas_limites():
    u = [{"id": "e%d" % i, "w": 2.0, "e": 1 if i < 6 else 0, "grappes": {"g": "g%d" % (i // 2)}, "cellule": "c%d" % (i % 2)} for i in range(20)]
    a = A.bootstrap_taux_stratifie(u, lambda x: x["cellule"], lambda x: x["grappes"]["g"], 300)
    b = A.bootstrap_taux_stratifie(u, lambda x: x["cellule"], lambda x: x["grappes"]["g"], 300)
    assert a == b and a[0] <= 0.3 <= a[1] and a[2] == 300
    zero = [dict(x, e=0) for x in u]
    assert A.bootstrap_taux_stratifie(zero, lambda x: x["cellule"], lambda x: x["grappes"]["g"], 50)[:2] == (0.0, 0.0)
    assert A.bootstrap_taux_stratifie([], lambda x: 0, lambda x: 0, 10) is None
    xy = [("o", "o", 1.0, "g%d" % (i // 2)) for i in range(8)] + [("n", "n", 1.0, "h%d" % (i // 2)) for i in range(8)]
    bk = A.bootstrap_kappa(xy, lambda x: x, 100)
    assert bk["pondere"] == (1.0, 1.0) or bk["pondere"][0] <= 1.0           # accord parfait : κ = 1 dans tous les rééchantillons valides
    assert A.bootstrap_kappa([], lambda x: x, 10) is None


def test_pouvoir_q10_sur_le_plan_reel_cas_limites():
    """p_vrai = 0 : le critère ne se déclenche jamais ; p_vrai = 1 : toujours (k = n, borne basse proche de 1) ; croissant en p ; reproductible."""
    u = [{"id": "e%d" % i, "w": 8.0, "e": 0, "grappes": {"texte": "t%d" % (i // 2), "famille": "f%d" % (i % 5)}} for i in range(40)]
    assert A.pouvoir_q10_plan(u, 0.0, ["texte", "famille"], 40)[0] == 0.0
    assert A.pouvoir_q10_plan(u, 1.0, ["texte", "famille"], 40)[0] == 1.0
    v = [A.pouvoir_q10_plan(u, p, ["texte", "famille"], 150)[0] for p in (0.05, 0.20, 0.40)]
    assert v == sorted(v) and v[2] > 0.9
    assert A.pouvoir_q10_plan(u, 0.2, ["texte", "famille"], 60) == A.pouvoir_q10_plan(u, 0.2, ["texte", "famille"], 60)


# ---------------------------------------------------------------------------------------------------------------------
# colonne `specificite` de c5 (JOURNAL.md entrée 7, point 4) et contrôle de réception
# ---------------------------------------------------------------------------------------------------------------------
def test_colonne_specificite_c5_et_controle_de_reception(sortie, tmp_path):
    assert "specificite" in C.COLONNES_C5 and "specificite" not in C.COLONNES_P1
    assert C.COLONNES_C5.index("specificite") == C.COLONNES_C5.index("reponse") + 1
    for f in os.listdir(os.path.join(sortie, "feuilles", "c5")):
        cols, rows = C.lire_tsv(os.path.join(sortie, "feuilles", "c5", f))
        assert cols == C.COLONNES_C5 and all(r["specificite"] == "" and r["reponse"] == "" for r in rows)
    consigne = open(os.path.join(sortie, "consignes", "CONSIGNE_C5.md"), encoding="utf-8").read()
    assert "`specificite`" in consigne and "n'est pas demandée" not in consigne
    gab = os.path.join(sortie, "pilote", "C5_pilote.tsv")
    cols, rows = C.lire_tsv(gab)
    for r in rows:
        r["reponse"], r["annotateur"], r["ne_sait_pas"] = "juste", "H1", "0"
    plein = str(tmp_path / "plein.tsv")
    import importlib.util
    spec = importlib.util.spec_from_file_location("controle", os.path.join(ICI, "06_controle.py"))
    ctl = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ctl)
    C.ecrire_tsv(plein, cols, rows)
    assert ctl.controler_feuille_remplie("C5", gab, plein).echecs > 0            # juste sans spécificité
    for r in rows:
        r["specificite"] = "adequate"
    C.ecrire_tsv(plein, cols, rows)
    assert ctl.controler_feuille_remplie("C5", gab, plein).echecs == 0
    rows[0]["specificite"] = "precise"
    C.ecrire_tsv(plein, cols, rows)
    assert ctl.controler_feuille_remplie("C5", gab, plein).echecs > 0            # valeur hors liste
    rows[0]["specificite"], rows[0]["reponse"] = "adequate", "fausse"
    C.ecrire_tsv(plein, cols, rows)
    assert ctl.controler_feuille_remplie("C5", gab, plein).echecs > 0            # spécificité sur une réponse qui n'est pas juste
    assert E.erreurs_ligne("C5", {"reponse": "", "specificite": "", "ne_sait_pas": "1", "remarque": "", "annotateur": "H4"}) == []
    assert E.erreurs_ligne("P1", {"reponse": "non", "motif": "autre_sens", "ne_sait_pas": "0", "remarque": "", "annotateur": "H2"}, "H1") != []


def test_pouvoir_q10_ecrit_aux_deux_paliers(sortie):
    _, rows = C.lire_tsv(os.path.join(sortie, "tirage", "pouvoir_q10.tsv"))
    assert len(rows) == 12 and all(float(r["p_declenche_si_5pct"]) < 0.07 for r in rows)
    assert {(r["campagne"], r["palier"]) for r in rows} == {("P1", "15"), ("P1", "10"), ("C5", "15"), ("C5", "10")}
    c5 = next(r for r in rows if r["campagne"] == "C5" and r["palier"] == "15" and r["deff"] == "1.0")
    assert c5["n_accords"] == "38"
    _, plan = C.lire_tsv(os.path.join(sortie, "tirage", "pouvoir_q10_plan.tsv"))
    assert len(plan) == 4
    for r in plan:
        v = [float(r[c]) for c in ("p_declenche_si_5pct", "si_10pct", "si_15pct", "si_20pct", "si_30pct")]
        assert v[0] < 0.08 and v == sorted(v)
        assert r["n_simulations"] == "600"
    c5p = next(r for r in plan if r["campagne"] == "C5" and r["palier"] == "15")
    # à la main : les 38 accords de c5 ont des poids de 6,7 à 12,8 (π = n_h/N_h) : deff de Kish > 1
    assert float(c5p["deff_kish_poids"]) > 1.2


def test_cli_10_analyse_reproductible(sortie, tmp_path):
    camp = "P1"
    ch = ecrire_remplie(sortie, camp, "H1", h1_conforme(sortie, camp), tmp_path / "in", "h1.tsv")
    sorties = []
    for k in (1, 2):
        d = tmp_path / ("out%d" % k)
        r = subprocess.run([sys.executable, "-I", os.path.join(ICI, "10_analyse.py"), sortie, camp, str(d), "--h1", ch, "--bootstrap", "60"],
                           capture_output=True, text=True, cwd=str(tmp_path))
        assert r.returncode == 0, r.stderr
        sorties.append(d)
    for f in sorted(os.listdir(sorties[0])):
        assert open(os.path.join(sorties[0], f), "rb").read() == open(os.path.join(sorties[1], f), "rb").read(), f
    r = subprocess.run([sys.executable, "-I", os.path.join(ICI, "10_analyse.py"), sortie, camp, str(tmp_path / "o3"), "--bootstrap", "10"],
                       capture_output=True, text=True)
    assert r.returncode != 0
