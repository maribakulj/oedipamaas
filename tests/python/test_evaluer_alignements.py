"""Tests de l'évaluateur indépendant des variantes de classement (outils/mesure/evaluer_alignements.py).

Ce que la spécification dit et que ces tests vérifient (SPEC_PROTOTYPES.md, SHA-256 8915130a...d9c8, § 2 à § 4 ; ETUDE_O3_copie.md, § 3.5 à 3.7 et § 4.2 à 4.5) :
- découpage : `calibrage` si le premier octet du SHA-256 de cle_recherche(lemme) est pair, sinon `evaluation` [SPEC § 3 point 2] ;
- clé de recherche : celle de oedipamaas/k/cles.pl (NFC, pliage de casse complet, NFC, blancs réduits) ;
- politiques R1 (tout garder), R2 (sans couple_non_soutenu), R3 (couple_corrobore seul) [O3 § 3.7] ;
- intervalles par grappes sur le lemme, Wilson, McNemar exact [O3 § 4.5] ; M1 à M4 [SPEC § 4] ;
- rapport T/W : part des erreurs de A reprises par B sur part des corrects de A repris par B ; seuil 0,5 [SPEC § 2] ;
- les chiffres publiés du bilan pour K0 (P1) sont retrouvés (tests sautés si les bancs de développement manquent).
Des fichiers synthétiques (sans valeur statistique) servent à tester le format et les calculs ; aucune référence n'est modifiée."""
import hashlib
import json
import math
import pathlib
import sys

import pytest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2] / "outils" / "mesure"))
import evaluer_alignements as ev  # noqa: E402

BANCS = ev.FICHIERS_REFERENCE["cle_ids"].exists() and ev.FICHIERS_REFERENCE["p1"].exists() and ev.FICHIERS_REFERENCE["x71_cle"].exists()
sauf_bancs = pytest.mark.skipif(not BANCS, reason="les bancs de développement manquent")


# --- clés et découpage ----------------------------------------------------------------------------------------------------
def test_cle_recherche_comme_k():
    # cles.pl : pliage complet (ß -> ss, İ -> i + U+0307), NFC, blancs réduits à une espace, aucun retrait de diacritique
    assert ev.cle_recherche("Straße") == "strasse"
    assert ev.cle_recherche("İ") == "i̇"
    assert ev.cle_recherche("Café") == "café"
    assert ev.cle_recherche("a  \t b") == "a b"
    assert ev.cle_recherche("Abîme") == "abîme"


@pytest.mark.parametrize("lemme", ["abîme", "pierre", "Pierre", "coquille", "sceau", "X"])
def test_decoupage_par_parite_du_premier_octet(lemme):
    h = hashlib.sha256(ev.cle_recherche(lemme).encode("utf-8")).digest()[0]
    assert ev.moitie(lemme) == ("calibrage" if h % 2 == 0 else "evaluation")


def test_decoupage_depend_de_la_cle_pas_de_la_casse():
    assert ev.moitie("PIERRE") == ev.moitie("pierre")


def test_deux_moities_non_vides_et_disjointes():
    mots = ["m%d" % i for i in range(200)]
    m = {ev.moitie(x) for x in mots}
    assert m == {"calibrage", "evaluation"}


def test_synsets_et_entetes():
    assert ev.normaliser_synset("00714477-n") == "00714477-n"
    assert ev.normaliser_synset("wn30:00714477-n") == "00714477-n"
    assert ev.normaliser_synset("n00714477") == "00714477-n"
    with pytest.raises(ev.ErreurFormat):
        ev.normaliser_synset("714477")
    assert ev.normaliser_entete("classe O3-A+") == "classe_o3_a_plus"
    assert ev.normaliser_entete("Entrée DBnary") == "entree_dbnary"


# --- statistiques ---------------------------------------------------------------------------------------------------------
def test_wilson_valeurs_connues():
    lo, hi = ev.wilson(0.5, 100)
    assert abs(lo - 0.4038) < 1e-3 and abs(hi - 0.5962) < 1e-3
    lo, hi = ev.wilson(0.0, 59)  # 59 unités, zéro erreur : borne supérieure d'environ 5 % (O3 § 3.5)
    assert lo == 0.0 and 0.05 < hi < 0.07
    assert ev.wilson(0.3, 0) == (0.0, 1.0)


def test_mcnemar_exact():
    assert ev.mcnemar_exact(0, 0) == 1.0
    assert ev.mcnemar_exact(5, 5) == 1.0
    assert abs(ev.mcnemar_exact(0, 5) - 2 / 32) < 1e-12
    assert abs(ev.mcnemar_exact(5, 0) - 2 / 32) < 1e-12
    assert abs(ev.mcnemar_exact(2, 8) - 2 * (1 + 10 + 45) / 1024) < 1e-12
    assert 0 <= ev.mcnemar_exact(3, 11) <= 1


def _echantillon_strate(strates, graine=3):
    """items synthétiques : strates = {nom: (N_h, n_h, nb_faux)} ; un lemme distinct par item."""
    items = []
    for s, (N, n, nf) in strates.items():
        for k in range(n):
            items.append({"strate": s, "N_h": N, "n_h": n, "poids": N / n, "fkey": "%s_%d" % (s, k), "faux": k < nf})
    return items


def test_rapport_pondere_valeur_connue():
    items = _echantillon_strate({"a": (100, 10, 5), "b": (300, 10, 1)})
    r = ev.rapport(items, lambda it: it["faux"], lambda it: True)
    assert abs(r["estimation"] - (100 * 0.5 + 300 * 0.1) / 400) < 1e-12


def test_grappes_singleton_egal_variance_du_bilan():
    items = _echantillon_strate({"a": (1000, 40, 10), "b": (3000, 40, 30), "c": (500, 20, 5)})
    y = lambda it: it["faux"]
    r0 = ev.rapport(items, y, lambda it: True)
    r1 = ev.rapport(items, y, lambda it: True, lambda it: it["fkey"])
    assert abs(r0["n_eff"] - r1["n_eff"]) < 1e-6 * r0["n_eff"]
    assert abs(r0["bas"] - r1["bas"]) < 1e-9 and abs(r0["haut"] - r1["haut"]) < 1e-9


def test_grappes_elargissent_l_intervalle_quand_un_lemme_a_plusieurs_couples_correles():
    items = _echantillon_strate({"a": (1000, 40, 20), "b": (1000, 40, 20)})
    for it in items:
        # même lemme pour les couples de même étiquette dans les deux strates : corrélation maximale
        it["fkey2"] = "L%d_%s" % (int(it["fkey"].split("_")[1]) % 20, it["faux"])
    y = lambda it: it["faux"]
    sans = ev.rapport(items, y, lambda it: True, lambda it: it["fkey"])
    avec = ev.rapport(items, y, lambda it: True, lambda it: it["fkey2"])
    assert (avec["haut"] - avec["bas"]) >= (sans["haut"] - sans["bas"]) - 1e-12


def test_recensement_variance_nulle():
    items = [{"strate": "a", "N_h": 4, "n_h": 4, "fkey": str(i), "p": i < 1} for i in range(4)]
    r = ev.rapport(items, lambda it: it["p"], lambda it: True, lambda it: it["fkey"])
    assert r["estimation"] == 0.25 and r["bas"] == r["haut"] == 0.25


def test_repli_signale_quand_variance_nulle_sans_recensement():
    items = _echantillon_strate({"a": (1000, 40, 0)})
    r = ev.rapport(items, lambda it: it["faux"], lambda it: True, lambda it: it["fkey"])
    assert r["estimation"] == 0.0 and r["n_eff_repli"] is True and r["haut"] > 0


def test_difference_de_rapports_identiques_est_nulle():
    items = _echantillon_strate({"a": (1000, 40, 10), "b": (3000, 40, 30)})
    y = lambda it: it["faux"]
    d = ev.difference_rapports(items, y, lambda it: True, y, lambda it: True, lambda it: it["fkey"])
    assert abs(d["estimation"]) < 1e-12 and d["es"] == 0.0


# --- format des sorties ---------------------------------------------------------------------------------------------------
ENTETE_APPUIS = "lemme fr\tclé\tentrée DBnary\tforme anglaise\tsynset\tsource\tclasse O3-A\traison\tclasse O3-A+\traison\tcertificat"


def ecrire(chemin, lignes):
    chemin.write_text("\n".join(lignes) + "\n", encoding="utf-8")


def entete_couples(avec_retenu_o3=True):
    cols = ["lemme fr", "synset", "classe de preuve O1", "rang O1", "K0 retenu", "K0 classe", "O1 retenu", "O1 classe", "O2-r retenu", "O2-r classe",
            "O2-e retenu", "O2-e classe"]
    for fam in ("O3-A", "O3-A+"):
        for p in ("R1", "R2", "R3"):
            if avec_retenu_o3:
                cols.append("%s-%s retenu" % (fam, p))
            cols.append("%s-%s classe" % (fam, p))
    return cols


def ligne_couples(lemme, synset, rang, o2r, o2e, ca, cap, preuve="D", retenu_o3=True):
    def ret(c, p):
        return 1 if p == "R1" else (int(c != "couple_non_soutenu") if p == "R2" else int(c == "couple_corrobore"))
    cols = [lemme, synset, preuve, str(rang), "1", "-", "1", "-", str(int(o2r)), "-", str(int(o2e)), "-"]
    for c in (ca, cap):
        for p in ("R1", "R2", "R3"):
            if retenu_o3:
                cols.append(str(ret(c, p)))
            cols.append(c)
    return "\t".join(cols)


def test_lecture_appuis_avec_raison_en_double(tmp_path):
    f = tmp_path / "appuis.tsv"
    ecrire(f, [ENTETE_APPUIS,
               "Pierre\tpierre\tpierre__nom__1\tstone\t09416076-n\tdbnary\tcorrobore\t\tincertain\tsans_signal\tp(x)",
               "pierre\tpierre\tpierre__nom__1\tStone\t11319134-n\tdbnary\trefute\tcasse\trefute\tcasse\tp(y)",
               "pierre\tpierre\t\t\t09416076-n\twolf\tincertain\tsignal_unique\tincertain(sans_signal)\t\t"])
    a = ev.lire_appuis(f)
    assert a[0]["A"] == ("corrobore", "") and a[0]["Aplus"] == ("incertain", "sans_signal")
    assert a[1]["A"] == ("refute", "casse") and a[1]["synset"] == "11319134-n"
    assert a[2]["source"] == "W" and a[2]["Aplus"] == ("incertain", "sans_signal")
    assert a[0]["cle"] == "pierre"


ENTETE_REEL_APPUIS = ("lemme_fr\tcle\tentree_dbnary\tforme_anglaise\tsynset\tsource\tclasse_o3a\traison_o3a\tclasse_o3aplus\traison_o3aplus\t"
                      "certificat_o3a\tcertificat_o3aplus\ttraduction_dbnary\tn2\ts1\ts7")


def test_format_annonce_par_le_classement_appuis_et_couples(tmp_path):
    """Format réel des sorties (noms de colonnes propres, synsets « wn30: », source « dbnary_fr », colonnes n2 s1 s7, pas de colonne O1)."""
    f = tmp_path / "appuis.tsv"
    ecrire(f, [ENTETE_REEL_APPUIS,
               "Pierre\tpierre\thttp://x/pierre__nom__1\tstone\twn30:09416076-n\tdbnary_fr\tcorrobore\ts2_s7\tincertain\tsignal_unique\tc1\tc2\ttr1\t2\tfaux\tvrai",
               "pierre\tpierre\thttp://x/pierre__nom__1\tStone\twn30:11319134-n\tdbnary_fr\trefute\tcasse\trefute\tcasse\tc\tc\ttr1\t0\tfaux\tfaux"])
    a = ev.lire_appuis(f)
    assert a[0]["A"] == ("corrobore", "s2_s7") and a[0]["Aplus"] == ("incertain", "signal_unique") and a[0]["source"] == "D"
    assert (a[0]["n2_fichier"], a[0]["s1_fichier"], a[0]["s7_fichier"]) == (2, False, True) and a[1]["synset"] == "11319134-n"
    g = tmp_path / "couples.tsv"
    cols = ["lemme_fr", "cle", "synset", "classe_preuve_o1", "rang_o1", "source", "rang_wordnet", "K0_retenu", "K0_classe", "O2-r_retenu", "O2-r_classe",
            "O2-e_retenu", "O2-e_classe"]
    for fam in ("O3-A", "O3-A+"):
        for p in ("R1", "R2", "R3"):
            cols += ["%s-%s_retenu" % (fam, p), "%s-%s_classe" % (fam, p)]
    def lg(syn, rang, classe):
        ret = lambda p: {"R1": 1, "R2": int(classe != "couple_non_soutenu"), "R3": int(classe == "couple_corrobore")}[p]
        v = ["Pierre", "pierre", syn, "DW", str(rang), "DW", "1", "1", "-", "1", "-", "0", "-"]
        for _ in range(2):
            for p in ("R1", "R2", "R3"):
                v += [str(ret(p)), classe]
        return "\t".join(v)
    ecrire(g, ["\t".join(cols), lg("wn30:09416076-n", 1, "couple_corrobore"), lg("wn30:13720600-n", 2, "couple_non_soutenu")])
    couples, info = ev.lire_couples(g)
    vues = ev.construire_vues(couples)
    assert ("O1", None) not in info["retenu"] and "O1" not in info["retenu"]
    assert vues["O1"][("pierre", "09416076-n")]["retenu"] is True  # O1 : ordre seul, aucun retrait [SPEC § 2]
    assert vues["O2-e"][("pierre", "09416076-n")]["retenu"] is False and vues["O3-A-R3"][("pierre", "13720600-n")]["retenu"] is False
    assert ev.divergences_retenu(couples) == ({}, {})
    assert ev._ordre_fichier_egal_o1(couples) is True
    assert couples[("pierre", "09416076-n")]["source"] == "DW"


def test_appuis_classe_inconnue_ou_colonne_absente(tmp_path):
    f = tmp_path / "appuis.tsv"
    ecrire(f, [ENTETE_APPUIS, "a\ta\te\tx\t00000001-n\tdbnary\tdemontre\t\tcorrobore\t\tc"])
    with pytest.raises(ev.ErreurFormat):
        ev.lire_appuis(f)
    g = tmp_path / "b.tsv"
    ecrire(g, ["lemme fr\tclé\tsynset", "a\ta\t00000001-n"])
    with pytest.raises(ev.ErreurFormat):
        ev.lire_appuis(g)
    h = tmp_path / "c.tsv"
    ecrire(h, [ENTETE_APPUIS, "a\ta\te\tx\t00000001-n\tdbnary\tcorrobore"])  # nombre de colonnes erroné
    with pytest.raises(ev.ErreurFormat):
        ev.lire_appuis(h)
    i = tmp_path / "d.tsv"
    ecrire(i, [ENTETE_APPUIS, "a\ta\te\tx\t00000001-n\tautre\tcorrobore\t\tcorrobore\t\tc"])  # source inconnue
    with pytest.raises(ev.ErreurFormat):
        ev.lire_appuis(i)


def test_lecture_couples_et_politiques(tmp_path):
    f = tmp_path / "couples.tsv"
    ecrire(f, ["\t".join(entete_couples()),
               ligne_couples("pierre", "09416076-n", 1, 1, 1, "couple_corrobore", "couple_incertain"),
               ligne_couples("pierre", "13720600-n", 2, 0, 0, "couple_non_soutenu", "couple_incertain"),
               ligne_couples("pierre", "04629958-n", 3, 0, 1, "couple_incertain", "couple_non_soutenu")])
    couples, info = ev.lire_couples(f)
    vues = ev.construire_vues(couples)
    cle = lambda s: ("pierre", s)
    # R1 garde tout ; R2 retire couple_non_soutenu ; R3 ne garde que couple_corrobore [O3 § 3.7]
    assert [vues["O3-A-R1"][cle(s)]["retenu"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [True, True, True]
    assert [vues["O3-A-R2"][cle(s)]["retenu"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [True, False, True]
    assert [vues["O3-A-R3"][cle(s)]["retenu"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [True, False, False]
    assert [vues["O3-A+-R2"][cle(s)]["retenu"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [True, True, False]
    assert vues["O2-r"][cle("13720600-n")]["retenu"] is False and vues["O2-e"][cle("04629958-n")]["retenu"] is True
    # ordres : O1 = rang O1 ; O3 R1 = classe puis rang ; rangs parmi les retenus seulement
    assert [vues["O1"][cle(s)]["rang"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [1, 2, 3]
    assert [vues["O3-A-R1"][cle(s)]["rang"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [1, 3, 2]
    assert [vues["O3-A-R2"][cle(s)]["rang"] for s in ("09416076-n", "13720600-n", "04629958-n")] == [1, None, 2]
    assert [vues["K0@offset"][cle(s)]["rang"] for s in ("04629958-n", "09416076-n", "13720600-n")] == [1, 2, 3]
    assert ev.divergences_retenu(couples)[0] == {}


def test_divergence_retenu_signalee_jamais_en_silence(tmp_path):
    f = tmp_path / "couples.tsv"
    lignes = ligne_couples("pierre", "09416076-n", 1, 1, 1, "couple_non_soutenu", "couple_corrobore").split("\t")
    cols = entete_couples()
    i = cols.index("O3-A-R2 retenu")
    lignes[i] = "1"  # le fichier retient un couple_non_soutenu en R2 : contraire à O3 § 3.7
    ecrire(f, ["\t".join(cols), "\t".join(lignes)])
    couples, _ = ev.lire_couples(f)
    ecarts, ex = ev.divergences_retenu(couples)
    assert ecarts == {"O3-A-R2": 1}
    vues = ev.construire_vues(couples)
    assert vues["O3-A-R2"][("pierre", "09416076-n")]["retenu"] is False  # la mesure suit la règle, pas la colonne


def test_couples_sans_colonne_retenu_o3_derivee_de_la_classe(tmp_path):
    f = tmp_path / "couples.tsv"
    ecrire(f, ["\t".join(entete_couples(False)),
               ligne_couples("a", "00000001-n", 1, 1, 1, "couple_non_soutenu", "couple_corrobore", retenu_o3=False)])
    couples, _ = ev.lire_couples(f)
    vues = ev.construire_vues(couples)
    assert vues["O3-A-R2"][("a", "00000001-n")]["retenu"] is False and vues["O3-A+-R3"][("a", "00000001-n")]["retenu"] is True


def test_couples_erreurs_de_format(tmp_path):
    cols = entete_couples()
    ok = ligne_couples("a", "00000001-n", 1, 1, 1, "couple_corrobore", "couple_corrobore")
    f = tmp_path / "x.tsv"
    ecrire(f, ["\t".join(cols), ok, ok])
    with pytest.raises(ev.ErreurFormat):  # couple dupliqué
        ev.lire_couples(f)
    ecrire(f, ["\t".join(cols), ok.replace("couple_corrobore", "demontre", 1)])
    with pytest.raises(ev.ErreurFormat):  # classe inconnue
        ev.lire_couples(f)
    ecrire(f, ["\t".join(c for c in cols if not c.startswith("O3-A+")), ok])
    with pytest.raises(ev.ErreurFormat):  # colonnes absentes (et nombre de colonnes)
        ev.lire_couples(f)
    ecrire(f, ["\t".join(cols), "\t".join(ok.split("\t")[:3] + ["x"] + ok.split("\t")[4:])])
    with pytest.raises(ev.ErreurFormat):  # rang non entier
        ev.lire_couples(f)


# --- mesures sur items synthétiques ---------------------------------------------------------------------------------------
def monter(couples_spec, items_spec):
    """couples_spec : liste (lemme, synset, rang, o2r, ca) ; items P1 synthétiques : (lemme, synset, étiquette, strate, poids)."""
    couples = {}
    n = {}
    for lemme, syn, rang, o2r, ca in couples_spec:
        rec = {"lemme": lemme, "preuve": "D", "rang": rang, "ordre_fichier": n.get(lemme, 0), "retenu_fichier": {}, "classe": {}}
        n[lemme] = n.get(lemme, 0) + 1
        for v in ("K0", "O1"):
            rec["retenu_fichier"][(v, None)] = True
        rec["retenu_fichier"][("O2-r", None)] = bool(o2r)
        rec["retenu_fichier"][("O2-e", None)] = bool(o2r)
        rec["classe"][("O3-A", None)] = ca
        rec["classe"][("O3-A+", None)] = ca
        couples[(ev.cle_recherche(lemme), syn)] = rec
    vues = ev.construire_vues(couples)
    items = []
    for k, (lemme, syn, lab, strate, N, nn) in enumerate(items_spec):
        items.append({"id": "i%d" % k, "fkey": ev.cle_recherche(lemme), "synset": syn, "strate": strate, "N_h": N, "n_h": nn, "poids": N / nn,
                      "source": "D", "label": lab, "motif": None, "moitie": ev.moitie(lemme), "nominal": True})
    absents, hors = ev.preparer_p1(items, couples, vues)
    return couples, vues, items, absents, hors


def test_m1_m3_mcnemar_sur_cas_construit():
    # un lemme choisi par moitié ; on prend la moitié de « pierre »
    lem = "pierre"
    m = ev.moitie(lem)
    couples_spec = [(lem, "00000001-n", 1, 1, "couple_corrobore"), (lem, "00000002-n", 2, 0, "couple_non_soutenu"), (lem, "00000003-n", 3, 0, "couple_incertain"),
                    (lem, "00000004-n", 4, 1, "couple_incertain")]
    # strate unique en recensement partiel : N = 8, n = 4 -> poids 2
    items_spec = [(lem, "00000001-n", "oui", "S", 8, 4), (lem, "00000002-n", "non", "S", 8, 4), (lem, "00000003-n", "oui", "S", 8, 4), (lem, "00000004-n", "non", "S", 8, 4)]
    couples, vues, items, absents, hors = monter(couples_spec, items_spec)
    assert absents == [] and hors == []
    k0 = ev.m1_variante(items, "K0", m)
    assert abs(k0["faux"]["estimation"] - 0.5) < 1e-12
    o2 = ev.m1_variante(items, "O2-r", m)  # retient les couples 1 et 4 : un oui, un non
    assert abs(o2["faux"]["estimation"] - 0.5) < 1e-12 and abs(o2["couverture"]["estimation"] - 0.5) < 1e-12
    r2 = ev.m1_variante(items, "O3-A-R2", m)  # retire couple 2 (non) : retient 1 (oui), 3 (oui), 4 (non)
    assert abs(r2["faux"]["estimation"] - 1 / 3) < 1e-12
    r3 = ev.m1_variante(items, "O3-A-R3", m)  # ne garde que couple 1 (oui)
    assert r3["faux"]["estimation"] == 0.0
    # M3 : vrais perdus (couples 1 et 3 sont oui)
    assert abs(ev.m3_p1(items, "O3-A-R3", m)["estimation"] - 0.5) < 1e-12
    assert ev.m3_p1(items, "K0", m)["estimation"] == 0.0
    # McNemar : R2 retire un non (c = 1), aucun oui perdu (b = 0)
    mc = ev.mcnemar_variante(items, "O3-A-R2", m)
    assert (mc["c_faux_ecartes"], mc["b_vrais_perdus"]) == (1, 0) and abs(mc["p"] - 1.0) < 1e-12
    mc = ev.mcnemar_variante(items, "O2-r", m)  # retient 1 (oui), 4 (non) : retire 2 (non, c), 3 (oui, b)
    assert (mc["c_faux_ecartes"], mc["b_vrais_perdus"]) == (1, 1)
    mc = ev.mcnemar_variante(items, "K0", m)
    assert (mc["c_faux_ecartes"], mc["b_vrais_perdus"]) == (0, 0)
    # autre moitié : aucun item
    autre = "calibrage" if m == "evaluation" else "evaluation"
    assert ev.m1_variante(items, "K0", autre)["faux"]["n_domaine"] == 0


def test_precision_du_premier_sens_et_deux_premiers():
    lem = "pierre"
    m = ev.moitie(lem)
    couples_spec = [(lem, "00000001-n", 2, 1, "couple_corrobore"), (lem, "00000002-n", 1, 1, "couple_incertain"), (lem, "00000003-n", 3, 1, "couple_incertain")]
    items_spec = [(lem, "00000001-n", "non", "S", 3, 3), (lem, "00000002-n", "oui", "S", 3, 3), (lem, "00000003-n", "non", "S", 3, 3)]
    couples, vues, items, _, _ = monter(couples_spec, items_spec)
    # O1 : rang 1 = couple 2 (oui) ; rangs <= 2 = couples 2 (oui) et 1 (non)
    assert ev.precision_rang(items, "O1", m, 1)["estimation"] == 1.0
    assert abs(ev.precision_rang(items, "O1", m, 2)["estimation"] - 0.5) < 1e-12
    # ordre du fichier K0 : couple 1 d'abord (non)
    assert ev.precision_rang(items, "K0", m, 1)["estimation"] == 0.0
    # O3-A R1 : classe puis rang : couple 1 (corrobore) d'abord
    assert ev.precision_rang(items, "O3-A-R1", m, 1)["estimation"] == 0.0
    # ordre aléatoire (espérance) : 3 sens, premier sens : chaque couple 1/3 ; part de oui = 1/3
    assert abs(ev.precision_rang_aleatoire(items, m, 1)["estimation"] - 1 / 3) < 1e-12
    assert abs(ev.precision_rang_aleatoire(items, m, 2)["estimation"] - 1 / 3) < 1e-12


def test_unites_hors_k0_et_hors_perimetre_comptees_a_part():
    couples_spec = [("pierre", "00000001-n", 1, 1, "couple_corrobore")]
    items_spec = [("pierre", "00000001-n", "oui", "S", 4, 3), ("pierre", "00000009-n", "non", "S", 4, 3), ("beau", "00000005-a", "oui", "S", 4, 3)]
    couples, vues, items, absents, hors = monter(couples_spec, [items_spec[0], items_spec[1]])
    assert [a["synset"] for a in absents] == ["00000009-n"]
    items3 = [dict(it) for it in items]
    items3.append({"id": "z", "fkey": "beau", "synset": "00000005-a", "strate": "S", "N_h": 4, "n_h": 3, "poids": 4 / 3, "source": "W", "label": "oui",
                   "motif": None, "moitie": ev.moitie("beau"), "nominal": False})
    absents, hors = ev.preparer_p1(items3, couples, vues)
    assert len(hors) == 1 and hors[0]["id"] == "z"
    assert items3[1]["vues"] is None  # absent des sorties : exclu du domaine de toutes les variantes


def test_m2_lemmes_sans_sens_retenu():
    couples_spec = [("a", "00000001-n", 1, 0, "couple_non_soutenu"), ("a", "00000002-n", 2, 0, "couple_non_soutenu"), ("b", "00000003-n", 1, 1, "couple_corrobore"),
                    ("c", "00000004-n", 1, 0, "couple_incertain")]
    couples, vues, _, _, _ = monter(couples_spec, [])
    for m in ("evaluation", "calibrage"):
        tot = sum(1 for (l, s) in couples if ev.moitie(l) == m)
        if tot == 0:
            continue
        r = ev.m2_lemmes(couples, vues, "O3-A-R3", m)
        attendu = sum(1 for l in {"a", "b", "c"} if ev.moitie(l) == m and l in ("a", "c"))
        assert r["k"] == attendu
        assert ev.m2_lemmes(couples, vues, "K0", m)["k"] == 0


def elements_synth(spec):
    """spec : (lemme, s0, e1, appuis) ; un appui est un défaut (« ok », « E1 »...) sur s0, ou un couple (défaut, synset propre)."""
    def det(ap, s0):
        return [{"defaut": a[0], "synset": a[1]} if isinstance(a, tuple) else {"defaut": a, "synset": s0} for a in ap]
    return [{"id": "e%d" % i, "lemme": l, "synset": s, "e1": e1, "appuis": [a[0] if isinstance(a, tuple) else a for a in ap], "appuis_detail": det(ap, s),
             "moitie": ev.moitie(l), "nominal": s.endswith("-n")} for i, (l, s, e1, ap) in enumerate(spec)]


def test_m3_m4_elements():
    lem = "pierre"
    m = ev.moitie(lem)
    couples_spec = [(lem, "00000001-n", 1, 1, "couple_corrobore"), (lem, "00000002-n", 2, 0, "couple_non_soutenu"), (lem, "00000003-n", 3, 0, "couple_incertain"),
                    (lem, "00000004-n", 4, 1, "couple_incertain")]
    couples, vues, _, _, _ = monter(couples_spec, [])
    els = elements_synth([(lem, "00000001-n", "oui", ["ok", "E2"]), (lem, "00000002-n", "non", ["E1"]), (lem, "00000003-n", "incertain", ["E1", "E1"]),
                          (lem, "00000004-n", "oui", ["ok"]), (lem, "00000009-n", "non", ["E1"]), ("beau", "00000005-a", "oui", ["ok"])])
    out = ev.m3_m4_elements(els, couples, vues, m)
    # ni le 5e (nominal absent de couples.tsv) ni le 6e (non nominal) ne sont comptés ; ils sont signalés à part
    assert out["non_nominaux"] == (1 if ev.moitie("beau") == m else 0)
    assert out["absents"] == ["e4"]
    c = out["variantes"]["O3-A-R3"]
    assert c["E1!=oui|elements|total"] == 2 and c["E1!=oui|elements|ecartes"] == 2
    assert c["E1=oui|elements|total"] == 2 and c["E1=oui|elements|ecartes"] == 1  # le couple 4 (oui) est perdu en R3
    assert c["E1=oui|appuis|total"] == 3 and c["E1=oui|appuis|ecartes"] == 1
    assert c["appuis_ok|appuis|total"] == 2 and c["appuis_ok|appuis|en_tete"] == 1
    c = out["variantes"]["O3-A-R2"]
    assert c["E1!=oui|elements|ecartes"] == 1 and c["E1!=oui|elements|ecartes_ou_retrogrades"] == 2
    c = out["variantes"]["O1"]
    assert c["E1=oui|elements|en_tete"] == 1 and c["E1!=oui|elements|ecartes"] == 0
    c = out["variantes"]["K0"]
    assert c["E1!=oui|elements|ecartes"] == 0 and c["E1=oui|elements|ecartes"] == 0
    assert out["m2_elements"]["O3-A-R3"]["types"]["n"] == 1 and out["m2_elements"]["O3-A-R3"]["types"]["k"] == 0


def test_m4_appuis_apparies_a_leur_propre_couple():
    lem = "pierre"
    m = ev.moitie(lem)
    couples_spec = [(lem, "00000001-n", 1, 1, "couple_corrobore"), (lem, "00000002-n", 2, 0, "couple_non_soutenu"), (lem, "00000003-n", 3, 1, "couple_incertain")]
    couples, vues, _, _, _ = monter(couples_spec, [])
    # e0 : s0 = s1 (oui), trois appuis : un sur s1, un chemin vers s2 (jugé : e1 = non), un chemin vers s3 (sans jugement : pas parmi les éléments),
    # un chemin vers s7 (hors K0), un non nominal ; e1 : s0 = s2 (non), un appui sur s2
    els = elements_synth([(lem, "00000001-n", "oui", ["ok", ("E1", "00000002-n"), ("ok", "00000003-n"), ("E2", "00000007-n"), ("ok", "00000005-a")]),
                          (lem, "00000002-n", "non", ["E1"])])
    out = ev.m3_m4_elements(els, couples, vues, m)
    c = out["variantes"]["O3-A-R2"]  # s2 est couple_non_soutenu : écarté en R2
    assert c["appuis_tous|appuis|total"] == 6 and c["appuis_hors_perimetre_nominal|appuis|total"] == 1 and c["appuis_hors_k0|appuis|total"] == 1
    assert c["appuis_sans_jugement|appuis|total"] == 1  # (lemme, s3) n'est pas un élément
    # jugés : s1 (oui) -> E1=oui, 1 appui ; s2 (non) -> E1 != oui, 2 appuis (celui d'e0 vers s2 et celui d'e1)
    assert c["E1=oui|appuis|total"] == 1 and c["E1=oui|appuis|ecartes"] == 0
    assert c["E1!=oui|appuis|total"] == 2 and c["E1!=oui|appuis|ecartes"] == 2
    # appuis ok : sur s1 (retenu, en tête) et sur s3 (retenu, incertain : pas en tête)
    assert c["appuis_ok|appuis|total"] == 2 and c["appuis_ok|appuis|en_tete"] == 1 and c["appuis_ok|appuis|ecartes"] == 0
    # par élément, e0 compte une fois (couple s0), indépendamment de ses appuis
    assert c["E1=oui|elements|total"] == 1 and c["E1!=oui|elements|total"] == 1


def appui(lemme, forme, synset, entree, classe, raison="", source="D", n2=None, s7=None):
    return {"n2_fichier": n2, "s1_fichier": None, "s7_fichier": s7, "lemme": lemme, "cle": ev.cle_recherche(lemme), "cle_fichier": ev.cle_recherche(lemme), "entree": entree, "forme": ev.normaliser_forme(forme),
            "synset": synset, "source": source, "A": (classe, raison), "Aplus": (classe, raison)}


def unite(i, lemme, synset, w, label, motif=None, id_p1=None):
    return {"id": i, "id_p1": id_p1 or "p" + i, "fkey": lemme, "synset": synset, "w": w, "nsyn": 1, "casse": True, "label": label, "motif": motif, "moitie": ev.moitie(lemme)}


def test_appariement_et_m1b_p2b():
    lem = "pierre"
    m = ev.moitie(lem)
    appuis = [appui(lem, "Stone", "11319134-n", "e1", "refute", "casse"), appui(lem, "stone", "09416076-n", "e1", "corrobore"),
              appui(lem, "stone", "13720600-n", "e1", "incertain", "sans_signal"), appui(lem, "stone", "13720600-n", "e2", "refute", "categorie"),
              appui(lem, "wolf-only", "09416076-n", "", "corrobore", source="W")]
    idx = ev.indexer_appuis(appuis)
    unites = [unite("u1", lem, "11319134-n", "Stone", "non", "autre_casse"), unite("u2", lem, "09416076-n", "stone", "oui"),
              unite("u3", lem, "13720600-n", "stone", "non", "autre_sens_du_mot_anglais"), unite("u4", lem, "04629958-n", "stone", "oui"),
              unite("u5", lem, "09416076-n", "STONE", "oui")]
    app, absentes, repliees = ev.apparier_unites(unites, idx)
    assert absentes == ["u4"] and repliees == 1 and len(app) == 4
    t = ev.m1b_p2b(app, m, "A")
    assert t["refute(casse)"]["non"]["k"] == 1 and t["refute(casse)"]["n"] == 1
    assert t["corrobore"]["oui"]["k"] == 2 and t["corrobore"]["n"] == 2
    assert t["mixte"]["n"] == 1 and t["mixte"]["non"]["k"] == 1  # u3 : deux entrées, classes différentes -> « mixte », jamais choisi
    assert t["refute(casse)"]["motifs"] == {"autre_casse": 1}


def test_independance_T_W_valeurs_connues():
    lem = "pierre"
    m = ev.moitie(lem)
    # n2 >= 2 pour (e1, s1) : deux formes ; pour (e1, s2) : une seule
    appuis = [appui(lem, "stone", "00000001-n", "e1", "corrobore"), appui(lem, "rock", "00000001-n", "e1", "corrobore"),
              appui(lem, "stone", "00000002-n", "e1", "incertain", "sans_signal")]
    assert ev.n2_entree(appuis) == {(lem, "e1", "00000001-n"): 2, (lem, "e1", "00000002-n"): 1}
    idx = ev.indexer_appuis(appuis)
    # 3 unités T (s1) : 2 erreurs dont 1 reprise par W ; 1 correct repris par W ; 1 unité hors T
    unites = [unite("a", lem, "00000001-n", "stone", "non", "autre_sens_du_mot_anglais", "pa"), unite("b", lem, "00000001-n", "rock", "non", "sens_voisin", "pb"),
              unite("c", lem, "00000001-n", "stone", "oui", None, "pc"), unite("d", lem, "00000002-n", "stone", "non", "autre_casse", "pd")]
    app, _, _ = ev.apparier_unites(unites, idx)
    source = {"pa": "DW", "pb": "D", "pc": "DW", "pd": "D"}
    r = ev.independance_T_W(app, appuis, source, m, graine=1, replicas=100)
    assert [x["serie"] for x in r["series"]] == ["T_recompte -> W_bancs"] * 2  # sans colonne n2 dans appuis.tsv : seul le recomptage est possible
    x = r["series"][0]
    assert (x["erreurs_A"], x["erreurs_A_reprises_B"], x["corrects_A"], x["corrects_A_repris_B"]) == (2, 1, 1, 1)
    assert abs(x["part_erreurs"] - 0.5) < 1e-12 and abs(x["part_corrects"] - 1.0) < 1e-12 and abs(x["rapport"] - 0.5) < 1e-12
    assert x["non_independantes"] is False  # le seuil est strict : « s'il dépasse 0,5 » [SPEC § 2]
    # A = W : erreurs de W = {a}, reprise par T (a est T) ; corrects de W = {c}, repris par T
    y = r["series"][1]
    assert y["lecture"] == "W_bancs -> T_recompte"
    assert (y["erreurs_A"], y["erreurs_A_reprises_B"], y["corrects_A"], y["corrects_A_repris_B"]) == (1, 1, 1, 1) and y["rapport"] == 1.0 and y["non_independantes"] is True
    # déterminisme : même graine, même intervalle
    r2 = ev.independance_T_W(app, appuis, source, m, graine=1, replicas=100)
    assert r["series"][0]["rapport_ic95"] == r2["series"][0]["rapport_ic95"]


def test_independance_avec_colonnes_n2_et_s7_du_classement():
    lem = "pierre"
    m = ev.moitie(lem)
    # la colonne n2 du classement (casse exacte) est plus stricte que le recomptage (casse pliée) : T_moteur ne retient que n2 >= 2 du fichier
    appuis = [appui(lem, "stone", "00000001-n", "e1", "corrobore", n2=2, s7=True), appui(lem, "Rock", "00000001-n", "e1", "corrobore", n2=2, s7=True),
              appui(lem, "stone", "00000002-n", "e1", "incertain", "sans_signal", n2=1, s7=False),
              appui(lem, "stone", "00000003-n", "e1", "refute", "casse", n2=0, s7=False), appui(lem, "Stone", "00000003-n", "e1", "refute", "casse", n2=0, s7=False)]
    idx = ev.indexer_appuis(appuis)
    unites = [unite("a", lem, "00000001-n", "stone", "non", "autre_sens_du_mot_anglais", "pa"), unite("b", lem, "00000002-n", "stone", "oui", None, "pb"),
              unite("c", lem, "00000003-n", "Stone", "non", "autre_casse", "pc")]
    app, _, _ = ev.apparier_unites(unites, idx)
    r = ev.independance_T_W(app, appuis, {"pa": "DW", "pb": "D", "pc": "D"}, m, graine=1, replicas=60)
    assert [x["lecture"] for x in r["series"]][:2] == ["T_moteur -> W_bancs", "W_bancs -> T_moteur"]
    x = r["series"][0]
    assert (x["erreurs_A"], x["erreurs_A_reprises_B"], x["corrects_A"]) == (1, 1, 0) and x["rapport"] is None  # aucun correct dans T : rapport non calculable
    assert [y["serie"] for y in r["series"][::2]] == ["T_moteur -> W_bancs", "T_recompte -> W_bancs", "T_moteur -> W_moteur"]


def test_coherence_corrobore_sans_convergence():
    appuis = [appui("a", "x", "00000001-n", "e1", "corrobore"), appui("a", "y", "00000001-n", "e1", "corrobore"), appui("b", "x", "00000002-n", "e2", "corrobore")]
    c = ev.coherence_corrobore(appuis)
    assert c["appuis_corrobore_D"] == 3 and c["sans_n2_2"] == 1 and c["exemples"][0][0] == "b"


# --- bout en bout sur sorties synthétiques ---------------------------------------------------------------------------------
@sauf_bancs
def test_bilan_k0_retrouve():
    """Les chiffres publiés du bilan pour K0 (campagne/RESULTATS_P1.md) sont retrouvés à l'identique, bornes comprises."""
    lignes, ok = ev.reproduire_bilan(ev.charger_p1())
    assert ok, lignes
    pub = {l["ensemble"]: l["calcule"] for l in lignes}
    assert pub["K entier"] == 56.6 and pub["D seul"] == 81.6 and pub["W seul"] == 49.5 and pub["DW"] == 28.3 and pub["pivot à un synset (D|n1)"] == 36.6


@sauf_bancs
def test_x71_appuis_et_references():
    els, incoherents = ev.charger_elements()
    assert len(els) == 152 and incoherents == []
    import collections
    assert collections.Counter(e["e1"] for e in els) == {"non": 82, "incertain": 20, "oui": 50}
    assert collections.Counter(a for e in els for a in e["appuis"]) == {"E1": 128, "E2": 36, "K": 3, "ok": 16}
    assert sum(1 for e in els if not e["nominal"]) == 5


def generer_sorties_synthetiques(dest, graine=1):
    """Sorties SANS VALEUR construites à partir des clés des bancs (couples P1, éléments, unités P2b) : elles servent à vérifier la chaîne."""
    import random
    rng = random.Random(graine)
    dest.mkdir(parents=True, exist_ok=True)
    p1, (els, _), un = ev.charger_p1(), ev.charger_elements(), ev.charger_p2b()
    couples = set()
    for it in p1:
        if it["nominal"]:
            couples.add((it["fkey"], it["synset"]))
    for e in els:
        if e["nominal"]:
            couples.add((e["lemme"], e["synset"]))
    for u in un:
        couples.add((u["fkey"], u["synset"]))
    for l in sorted({l for l, _ in couples}):
        for _ in range(rng.randint(0, 3)):
            couples.add((l, "%08d-n" % rng.randint(1, 99999999)))
    classes = ["couple_corrobore", "couple_incertain", "couple_non_soutenu"]
    lignes = ["\t".join(entete_couples())]
    for (l, s) in sorted(couples):
        lignes.append(ligne_couples(l, s, rng.randint(1, 5), rng.random() < .6, rng.random() < .6, rng.choice(classes), rng.choice(classes)))
    (dest / "couples.tsv").write_text("\n".join(lignes) + "\n", encoding="utf-8")
    ap = [ENTETE_APPUIS]
    for u in un:
        for k in range(rng.randint(1, 2)):
            c = rng.choice(["corrobore", "refute", "incertain"])
            raison = {"corrobore": "", "refute": rng.choice(["casse", "categorie"]), "incertain": "sans_signal"}[c]
            for forme in (u["w"], u["w"] + "s"):
                ap.append("\t".join([u["fkey"], ev.cle_recherche(u["fkey"]), "%s__nom__%d" % (u["fkey"], k + 1), forme, u["synset"], "dbnary", c, raison, c, raison, "c"]))
    (dest / "appuis.tsv").write_text("\n".join(ap) + "\n", encoding="utf-8")
    (dest / "MANIFESTE.json").write_text(json.dumps({"synthetique": True}), encoding="utf-8")


@sauf_bancs
def test_chaine_complete_sur_sorties_synthetiques(tmp_path, monkeypatch):
    generer_sorties_synthetiques(tmp_path / "sorties")
    monkeypatch.setattr(ev, "verifier_spec", lambda: True)  # la spécification n'est pas toujours montée dans l'environnement de test
    rc = ev.main(["evaluer", "--sorties", str(tmp_path / "sorties"), "--sortie", str(tmp_path / "evaluation"), "--graine", "7"])
    assert rc == 0
    md = (tmp_path / "evaluation" / "RESULTATS.md").read_text(encoding="utf-8")
    assert md.index("moitié `evaluation`") < md.index("moitié `calibrage`")  # evaluation d'abord, puis calibrage [SPEC § 3]
    for mot in ("M1b", "McNemar", "Indépendance des familles T (S2) et W (S7)", "Unités à part"):
        assert mot in md
    assert "démontré" not in md  # le mot n'apparaît dans aucune sortie [SPEC T2]
    res = json.loads((tmp_path / "evaluation" / "resultats.json").read_text(encoding="utf-8"))
    assert set(res["res"]) == {"evaluation", "calibrage"}
    # déterminisme : deux exécutions, mêmes sorties
    ev.main(["evaluer", "--sorties", str(tmp_path / "sorties"), "--sortie", str(tmp_path / "evaluation2"), "--graine", "7"])
    a = (tmp_path / "evaluation" / "RESULTATS.md").read_text(encoding="utf-8")
    b = (tmp_path / "evaluation2" / "RESULTATS.md").read_text(encoding="utf-8")
    sans_heure = lambda t: "\n".join(l for l in t.split("\n") if not l.startswith("- empreintes au moment du calcul"))  # l'heure du calcul [M-1] varie
    assert "empreintes au moment du calcul" in a and "calcul : " in a
    assert sans_heure(a) == sans_heure(b)


def test_absence_de_sorties_arrete_l_evaluation(tmp_path, monkeypatch):
    monkeypatch.setattr(ev, "verifier_spec", lambda: True)
    with pytest.raises(SystemExit):
        ev.main(["evaluer", "--sorties", str(tmp_path), "--sortie", str(tmp_path / "o")])
