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


# =============================================================================================================================
# Variantes structurelles O3-S (SPEC_VARIANTES_STRUCTURELLES.md, § 1 à § 4, noté [V § x]) : jeux écrits à la main
# =============================================================================================================================
def _lemmes_de_la_moitie(moitie, n, prefixe="lem"):
    out, i = [], 0
    while len(out) < n:
        if ev.moitie("%s%d" % (prefixe, i)) == moitie:
            out.append("%s%d" % (prefixe, i))
        i += 1
    return out


def ecrire_couples_o3s(chemin, specs, variantes):
    """specs : liste de dict(lemme, synset, rang, type, v={id_colonne: (classe, retenu, ordre)}) ; variantes : liste d'identifiants de colonnes (casse, pivot,
    faux, rang, tout, sens_source, sens_source_sans_f17). Les colonnes O3-A et O2 sont celles du format de la PR #50."""
    entete = entete_couples() + ["type d'erreur présumé"]
    for v in variantes:
        entete += ["classe o3s_%s" % v, "retenu o3s_%s" % v] + (["rang o3s_%s" % v] if v.split("_sans")[0] in ("rang", "tout") else [])
    lignes = ["\t".join(entete)]
    for s in specs:
        base = ligne_couples(s["lemme"], s["synset"], s["rang"], 1, 1, "couple_corrobore", "couple_corrobore")
        extra = [s["type"]]
        for v in variantes:
            cl, ret, od = s["v"].get(v, ("corrobore", 1, s["rang"]))
            extra += [cl, str(ret)] + ([str(od)] if v.split("_sans")[0] in ("rang", "tout") else [])
        lignes.append(base + "\t" + "\t".join(extra))
    ecrire(chemin, lignes)


def monter_o3s(tmp_path, specs, labels, variantes, strate=("S", 12, 6)):
    """Charge couples.tsv O3-S et monte des items P1 synthétiques (un item par couple étiqueté de `labels` : {(lemme, synset): étiquette})."""
    f = tmp_path / "couples.tsv"
    ecrire_couples_o3s(f, specs, variantes)
    couples, info = ev.lire_couples(f)
    vues = ev.construire_vues(couples)
    vues.update(ev.construire_vues_o3s(couples, info["o3s_variantes"]))
    items = []
    for k, ((lem, syn), lab) in enumerate(labels.items()):
        items.append({"id": "i%d" % k, "fkey": ev.cle_recherche(lem), "synset": syn, "strate": strate[0], "N_h": strate[1], "n_h": strate[2], "poids": strate[1] / strate[2],
                      "source": "D", "label": lab, "motif": None, "moitie": ev.moitie(lem), "nominal": True})
    ev.preparer_p1(items, couples, vues)
    ev.rattacher_types(items, couples)
    return couples, info, vues, items


def jeu_principal(tmp_path):
    """Deux lemmes de la même moitié ; six couples ; P1 : a oui, b non, c non, d non, e oui, f non (voir les attentes dans les tests)."""
    m = ev.moitie("pierre")
    L1, L2 = "pierre", _lemmes_de_la_moitie(m, 1, "deux")[0]
    V = {"pivot": {}, "casse": {}, "faux": {}, "rang": {}, "tout": {}, "sens_source": {}}
    def spec(lem, syn, r, typ, **v):
        return {"lemme": lem, "synset": syn, "rang": r, "type": typ, "v": v}
    specs = [
        spec(L1, "00000001-n", 1, "aucun", rang=("corrobore", 1, 3), tout=("refute(casse)", 0, 3), faux=("corrobore", 1, 1)),
        spec(L1, "00000002-n", 2, "pivot_polyseme(2)", pivot=("incertain(pivot_polyseme(2))", 1, 2), rang=("incertain(pivot_polyseme(2))", 1, 1), tout=("incertain(pivot_polyseme(2))", 1, 1)),
        spec(L1, "00000003-n", 3, "pivot_polyseme(6)", pivot=("incertain(pivot_polyseme(6))", 1, 3), rang=("incertain(pivot_polyseme(6))", 1, 2), tout=("incertain(pivot_polyseme(6))", 1, 2)),
        spec(L1, "00000004-n", 4, "refute_certifie(casse)", casse=("refute(casse)", 1, 4), faux=("refute(casse)", 0, 4), rang=("refute(casse)", 1, 4), tout=("refute(casse)", 0, 4)),
        spec(L2, "00000005-n", 1, "aucun", rang=("corrobore", 1, 1), tout=("corrobore", 1, 1)),
        spec(L2, "00000006-n", 2, "pivot_polyseme(5)", pivot=("incertain(pivot_polyseme(5))", 1, 2), rang=("incertain(pivot_polyseme(5))", 1, 2), tout=("incertain(pivot_polyseme(5))", 1, 2)),
    ]
    labels = {(L1, "00000001-n"): "oui", (L1, "00000002-n"): "non", (L1, "00000003-n"): "non", (L1, "00000004-n"): "non",
              (L2, "00000005-n"): "oui", (L2, "00000006-n"): "non"}
    return m, L1, L2, monter_o3s(tmp_path, specs, labels, list(V))


# --- Wilson aux bornes, critère de refute(R) ----------------------------------------------------------------------------------
@pytest.mark.parametrize("n", [1, 10, 73, 500])
def test_wilson_aux_bornes_0_et_n(n):
    z2 = ev.Z ** 2
    lo, hi = ev.wilson(0.0, n)  # 0 faux sur n : borne basse 0, borne haute z² / (n + z²)
    assert abs(lo) < 1e-12 and abs(hi - z2 / (n + z2)) < 1e-12
    lo, hi = ev.wilson(1.0, n)  # n faux sur n : borne basse n / (n + z²), borne haute 1
    assert abs(lo - n / (n + z2)) < 1e-12 and abs(hi - 1.0) < 1e-12
    w0, wn = ev.wilson_comptes(0, n), ev.wilson_comptes(n, n)
    assert (w0["k"], w0["n"], w0["p"]) == (0, n, 0.0) and abs(w0["bas"]) < 1e-12 and wn["p"] == 1.0 and abs(wn["haut"] - 1.0) < 1e-12


def test_wilson_effectif_nul_est_vide_pas_zero():
    w = ev.wilson_comptes(0, 0)
    assert w["p"] is None and w["bas"] is None and w["n"] == 0
    assert ev.icwv(w) == "vide (0)"
    assert ev.icv({"estimation": None}) == "vide" and ev.icv(None) == "vide"


def test_critere_refute_borne_basse_95():
    # n faux sur n : la borne basse n / (n + z²) atteint 95 % à partir de n = 73 (72 / 75,84 = 94,9 % ; 73 / 76,84 = 95,0 %)
    assert ev.SEUIL_REFUTE == 0.95
    assert ev.verdict_refute(ev.wilson_comptes(72, 72)).startswith("non qualifiée")
    assert ev.verdict_refute(ev.wilson_comptes(73, 73)).startswith("utile")
    assert ev.verdict_refute(ev.wilson_comptes(72, 73)).startswith("non qualifiée")  # une erreur sur 73 : trop bas
    assert ev.verdict_refute(ev.wilson_comptes(0, 50)).startswith("non qualifiée")  # 0 % de faux : jamais utile
    assert ev.verdict_refute(ev.wilson_comptes(0, 0)).startswith("non évaluable")  # aucun couple refuté jugé : ni utile ni 0 %
    assert ev.verdict_refute(None).startswith("non évaluable")


# --- grammaires du format O3-S ---------------------------------------------------------------------------------------------------
def test_parse_type_erreur_et_strates():
    assert ev.parse_type_erreur("pivot_polyseme(3)") == ("pivot_polyseme", 3)
    assert ev.parse_type_erreur("sens_source_disperse(2)") == ("sens_source_disperse", 2)
    assert ev.parse_type_erreur("refute_certifie(casse)") == ("refute_certifie", "casse")
    assert ev.parse_type_erreur("casse_repliee") == ("casse_repliee", None) and ev.parse_type_erreur("aucun") == ("aucun", None)
    for mauvais in ("pivot_polyseme(1)", "pivot_polyseme(x)", "pivot_polyseme", "refute_certifie()", "inconnu", ""):
        with pytest.raises(ev.ErreurFormat):
            ev.parse_type_erreur(mauvais)
    assert [ev.strate_pivot(n) for n in (2, 3, 4, 5, 9)] == ["2", "3-4", "3-4", ">=5", ">=5"]
    with pytest.raises(ev.ErreurFormat):
        ev.strate_pivot(1)


def test_parse_classe_o3s():
    assert ev.parse_classe_o3s("corrobore") == ("corrobore", "")
    assert ev.parse_classe_o3s("refute(casse)") == ("refute", "casse")
    assert ev.parse_classe_o3s("incertain(pivot_polyseme(3))") == ("incertain", "pivot_polyseme(3)")  # parenthèses imbriquées
    assert ev.parse_classe_o3s("couple_incertain", "sans_signal") == ("incertain", "sans_signal")
    assert ev.parse_classe_o3s("incertain", "x") == ("incertain", "x")
    with pytest.raises(ev.ErreurFormat):  # refute sans certificat typé [V § 1, S2]
        ev.parse_classe_o3s("refute")
    with pytest.raises(ev.ErreurFormat):  # couple_non_soutenu ne dit pas quel certificat
        ev.parse_classe_o3s("couple_non_soutenu")
    with pytest.raises(ev.ErreurFormat):
        ev.parse_classe_o3s("demontre")


def test_colonnes_o3s_reconnues_et_doublons():
    v = ev.colonnes_o3s(["classe_o3s_pivot", "retenu_o3s_faux", "rang_o3s_rang", "classe_o3s_sens_source_sans_f17", "lemme_fr"])
    assert set(v) == {"O3S-pivot", "O3S-faux", "O3S-rang", "O3S-sens_source/sans-F17"}
    assert v["O3S-sens_source/sans-F17"]["ablation"] and v["O3S-rang"]["cols"] == {"ordre": "rang_o3s_rang"}
    with pytest.raises(ev.ErreurFormat):
        ev.colonnes_o3s(["classe_o3s_pivot", "classe_o3s_pivot_avec_f17", "classe_o3s_pivot"])  # doublon
    with pytest.raises(ev.ErreurFormat):
        ev.colonnes_o3s(["o3s_pivot"])  # nature inconnue


def test_format_o3s_erreurs_explicites(tmp_path):
    f = tmp_path / "c.tsv"
    ligne = {"lemme": "pierre", "synset": "00000001-n", "rang": 1, "type": "aucun", "v": {}}
    ecrire_couples_o3s(f, [ligne], ["pivot"])
    assert ev.lire_couples(f)[1]["o3s_variantes"]  # base valide
    # type d'erreur absent
    t = f.read_text(encoding="utf-8").replace("type d'erreur présumé", "autre colonne")
    f.write_text(t, encoding="utf-8")
    with pytest.raises(ev.ErreurFormat):
        ev.lire_couples(f)
    # vue avec retrait (faux) sans colonne retenu
    ecrire_couples_o3s(f, [ligne], ["faux"])
    t = f.read_text(encoding="utf-8").replace("retenu o3s_faux", "autre o3s_x")
    f.write_text(t, encoding="utf-8")
    with pytest.raises(ev.ErreurFormat):
        ev.lire_couples(f)
    # ordre qui n'est pas une permutation de 1..m
    ecrire_couples_o3s(f, [dict(ligne, v={"rang": ("corrobore", 1, 2)})], ["rang"])
    with pytest.raises(ev.ErreurFormat):
        ev.lire_couples(f)
    # sorties sans colonne O3-S : aucune variante, le format de la PR #50 est inchangé
    g = tmp_path / "g.tsv"
    ecrire(g, ["\t".join(entete_couples()), ligne_couples("a", "00000001-n", 1, 1, 1, "couple_corrobore", "couple_corrobore")])
    assert ev.lire_couples(g)[1]["o3s_variantes"] == {}


# --- vues O3-S -------------------------------------------------------------------------------------------------------------------
def test_vues_o3s_retenu_rang_type(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    c = lambda l, s: (ev.cle_recherche(l), s)
    # qualifier, pas retirer : sans colonne retenue décisive, o3s_pivot garde tout [V § 1, S1] ; faux et tout retirent d'après leur colonne
    assert all(x["retenu"] for x in vues["O3S-pivot"].values()) and all(x["retenu"] for x in vues["O3S-rang"].values())
    assert [vues["O3S-faux"][c(L1, s)]["retenu"] for s in ("00000001-n", "00000004-n")] == [True, False]
    assert [vues["O3S-tout"][c(L1, s)]["retenu"] for s in ("00000001-n", "00000004-n")] == [False, False]
    # o3s_rang : ordre propre b, c, a, d (colonne d'ordre) ; o3s_pivot n'en a pas : rang O1
    assert [vues["O3S-rang"][c(L1, s)]["rang"] for s in ("00000002-n", "00000003-n", "00000001-n", "00000004-n")] == [1, 2, 3, 4]
    # o3s_tout : rangs recalculés parmi les retenus (b, c)
    assert [vues["O3S-tout"][c(L1, s)]["rang"] for s in ("00000002-n", "00000003-n", "00000001-n", "00000004-n")] == [1, 2, None, None]
    assert vues["O3S-pivot"][c(L1, "00000002-n")]["classe"] == "incertain" and vues["O3S-pivot"][c(L1, "00000002-n")]["raison"] == "pivot_polyseme(2)"
    assert vues["O3S-casse"][c(L1, "00000004-n")]["type"] == ("refute_certifie", "casse")
    assert ev.a_retrait(vues, "O3S-faux") and not ev.a_retrait(vues, "O3S-pivot")


def test_incoherences_internes_listees_jamais_corrigees(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    d = ev.divergences_o3s(couples, info["o3s_variantes"])
    # o3s_tout refute(casse) sur un couple de type « aucun » : refute sans type correspondant
    assert d["refute_sans_type"] == {"O3S-tout": 1}
    assert d["retenu_contre_refute"] == {}
    assert d["pivot_classe_contre_type"] == {}


def test_ablation_f17_manquante_signalee(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    # sens_source et tout utilisent F-17 et n'ont pas d'ablation dans le jeu : listées, jamais passées sous silence [V § 1, S4]
    assert ev.ablations_manquantes(info["o3s_variantes"]) == ["O3S-sens_source", "O3S-tout"]
    specs = [{"lemme": "pierre", "synset": "00000001-n", "rang": 1, "type": "aucun", "v": {}}]
    f = tmp_path / "abl.tsv"
    ecrire_couples_o3s(f, specs, ["sens_source", "sens_source_sans_f17"])
    var = ev.lire_couples(f)[1]["o3s_variantes"]
    assert ev.ablations_manquantes(var) == []


# --- mesures par type d'erreur, strates vides --------------------------------------------------------------------------------------
def test_m1_m2_m3_par_type_et_strates(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    g = lambda grp, v: ev.m_par_groupe(items, couples, vues, m, v, grp)
    # groupe « pivot N=2 » : un couple (b, non) ; K0 le retient : M1 = 100 % de faux ; M3 : aucun oui dans le groupe -> vide
    x = g("pivot_polyseme N=2", "K0")
    assert x["m1"]["estimation"] == 1.0 and x["m3"]["estimation"] is None and x["n_couples"] == 1 and x["n_p1_jugeables"] == 1 and x["n_p1_oui"] == 0
    # strate N = 3-4 : AUCUN couple : rapportée vide, pas 0 %
    x = g("pivot_polyseme N=3-4", "K0")
    assert x["n_couples"] == 0 and x["m1"]["estimation"] is None and x["m2"]["p"] is None and x["m3"]["estimation"] is None
    # N >= 5 : c (non) et f (non)
    x = g("pivot_polyseme N>=5", "K0")
    assert x["n_couples"] == 2 and x["m1"]["estimation"] == 1.0
    assert g("pivot_polyseme (tous N)", "K0")["n_couples"] == 3
    # type « aucun » : a (oui), e (oui) ; la vue o3s_tout retire a : M3 = 50 %, M1 sans faux
    x = g("aucun", "O3S-tout")
    assert x["m3"]["estimation"] == 0.5 and x["m1"]["estimation"] == 0.0 and x["n_p1_oui"] == 2
    # refute_certifie(casse) : d (non) ; la vue o3s_faux le retire : M1 vide (aucun retenu), et M2 : le lemme garde d'autres sens
    x = g("refute_certifie(casse)", "O3S-faux")
    assert x["m1"]["estimation"] is None and x["m2"]["k"] == 0 and x["m2"]["n"] == 1 and x["n_couples"] == 1
    assert ev.liste_groupes(couples).count("refute_certifie(casse)") == 1


def test_classes_p1_et_precision_de_refute(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    t = ev.classes_p1(items, "O3S-casse", m)
    # o3s_casse : refute(casse) sur d seul (P1 = non) ; une unité : Wilson sur 1 : borne basse 0,21 : non qualifiée, jamais « utile »
    assert t["refute(casse)"]["non"] == 1 and t["refute(casse)"]["oui"] == 0
    assert t["refute(casse)"]["faux"]["p"] == 1.0 and t["refute(casse)"]["verdict"] == "non qualifiée"
    assert t["refute (toutes R)"]["faux"]["n"] == 1
    # o3s_tout : refute(casse) sur a (oui) et d (non) : précision 1/2
    t = ev.classes_p1(items, "O3S-tout", m)
    assert t["refute(casse)"]["oui"] == 1 and t["refute(casse)"]["non"] == 1 and t["refute(casse)"]["faux"]["p"] == 0.5
    # variante sans refute : pas de ligne refute, donc rien à qualifier
    assert not [c for c in ev.classes_p1(items, "O3S-pivot", m) if c.startswith("refute")]


def _jeu_pivot_large(tmp_path, faux_pivot):
    """100 lemmes de la moitié evaluation, un couple chacun ; 40 couples incertain(pivot_polyseme(3)) et 60 autres. Étiquettes : faux_pivot = part de `non`
    dans le groupe pivot ; les autres sont tous `oui` (ou tous `non` si faux_pivot = 0)."""
    lem = _lemmes_de_la_moitie("evaluation", 100)
    specs, labels = [], {}
    for i, l in enumerate(lem):
        piv = i < 40
        specs.append({"lemme": l, "synset": "%08d-n" % (i + 1), "rang": 1, "type": "pivot_polyseme(3)" if piv else "aucun",
                      "v": {"pivot": ("incertain(pivot_polyseme(3))" if piv else "corrobore", 1, 1)}})
        labels[(l, "%08d-n" % (i + 1))] = ("non" if faux_pivot else "oui") if piv else ("oui" if faux_pivot else "non")
    return monter_o3s(tmp_path, specs, labels, ["pivot"], strate=("S", 200, 100))


def test_pivot_diagnostic_utile_si_intervalles_disjoints(tmp_path):
    couples, info, vues, items = _jeu_pivot_large(tmp_path, faux_pivot=True)
    t = ev.taux_faux_pivot(items, vues, "O3S-pivot", "evaluation")
    assert t["tous N"]["groupe"]["estimation"] == 1.0 and t["tous N"]["autres"]["estimation"] == 0.0
    assert t["tous N"]["verdict"] == "utile comme diagnostic"
    assert t["3-4"]["verdict"] == "utile comme diagnostic"  # N = 3 : strate 3-4
    assert t["2"]["groupe"]["estimation"] is None and t["2"]["verdict"].startswith("vide")  # strate vide : vide, pas 0 %
    assert t[">=5"]["verdict"].startswith("vide")


def test_pivot_diagnostic_non_etabli_quand_le_taux_n_est_pas_superieur(tmp_path):
    couples, info, vues, items = _jeu_pivot_large(tmp_path, faux_pivot=False)  # pivot tous oui, autres tous non
    t = ev.taux_faux_pivot(items, vues, "O3S-pivot", "evaluation")
    assert t["tous N"]["groupe"]["estimation"] == 0.0 and t["tous N"]["autres"]["estimation"] == 1.0
    assert t["tous N"]["verdict"].startswith("non établi")


# --- classement : différence appariée par lemme, bootstrap à graine fixe ----------------------------------------------------------------
def test_precision_rang_et_difference_appariee(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    # O1 : rang 1 = a (oui) et e (oui) ; rang <= 2 : a, b, e, f -> 2 oui sur 4
    assert ev.precision_rang(items, "O1", m, 1)["estimation"] == 1.0 and ev.precision_rang(items, "O1", m, 2)["estimation"] == 0.5
    # O3S-rang : rang 1 = b (non) et e (oui) ; rang <= 2 : b, c, e, f -> 1 oui sur 4
    assert ev.precision_rang(items, "O3S-rang", m, 1)["estimation"] == 0.5 and ev.precision_rang(items, "O3S-rang", m, 2)["estimation"] == 0.25
    b = ev.diff_rang_bootstrap(items, "O3S-rang", "O1", 1, m, 7)
    assert abs(b["diff"] - (-0.5)) < 1e-12 and b["A"] == 0.5 and b["B"] == 1.0 and b["n_lemmes"] == 2
    b2 = ev.diff_rang_bootstrap(items, "O3S-rang", "O1", 2, m, 7)
    assert abs(b2["diff"] - (-0.25)) < 1e-12
    # déterminisme : même graine, même intervalle ; l'intervalle contient la différence ponctuelle ou à défaut reste borné par [-1 ; 1]
    again = ev.diff_rang_bootstrap(items, "O3S-rang", "O1", 1, m, 7)
    assert (again["bas"], again["haut"], again["replicas_valides"]) == (b["bas"], b["haut"], b["replicas_valides"])
    assert -1 <= b["bas"] <= b["haut"] <= 1
    # différence d'un ordre avec lui-même : nulle, intervalle réduit à 0, jamais un gain
    z = ev.diff_rang_bootstrap(items, "O1", "O1", 1, m, 7)
    assert z["diff"] == 0 and z["bas"] == 0 and z["haut"] == 0 and z["conclusion"].startswith("non établi")


def test_bootstrap_gain_utile_quand_l_intervalle_exclut_zero(tmp_path):
    # 60 lemmes de deux couples : l'ordre A met l'oui en tête partout, l'ordre B (O1) met le non en tête partout
    lem = _lemmes_de_la_moitie("evaluation", 60, "gain")
    specs, labels = [], {}
    for l in lem:
        specs.append({"lemme": l, "synset": "00000001-n", "rang": 1, "type": "aucun", "v": {"rang": ("corrobore", 1, 2)}})
        specs.append({"lemme": l, "synset": "00000002-n", "rang": 2, "type": "aucun", "v": {"rang": ("corrobore", 1, 1)}})
        labels[(l, "00000001-n")] = "non"
        labels[(l, "00000002-n")] = "oui"
    couples, info, vues, items = monter_o3s(tmp_path, specs, labels, ["rang"], strate=("S", 240, 120))
    b = ev.diff_rang_bootstrap(items, "O3S-rang", "O1", 1, "evaluation", 20261220)
    assert b["diff"] == 1.0 and b["conclusion"].startswith("gain utile") and b["bas"] > 0
    inv = ev.diff_rang_bootstrap(items, "O1", "O3S-rang", 1, "evaluation", 20261220)
    assert inv["diff"] == -1.0 and inv["conclusion"].startswith("perte")


# --- rappel lexical -------------------------------------------------------------------------------------------------------------------
def test_vrais_perdus_et_lemmes_dont_le_bon_sens_n_est_plus_en_tete(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    # o3s_tout retire a (oui) et d : un vrai perdu sur deux (M3 = 50 %)
    assert ev.m3_p1(items, "O3S-tout", m)["estimation"] == 0.5
    assert ev.mcnemar_variante(items, "O3S-tout", m)["b_vrais_perdus"] == 1
    t = ev.tete_perdue(items, "O3S-tout", "O1", m)
    # deux lemmes ont un bon sens connu et en tête sous O1 ; L1 le perd (retiré), L2 le garde
    assert t["lemmes_bon_sens_connu"] == 2 and t["lemmes_bon_sens_en_tete_reference"] == 2
    assert (t["perdus"]["k"], t["perdus"]["n"]) == (1, 2) and t["dont_bon_sens_retire"] == 1
    # o3s_faux ne retire que d (non) : le bon sens reste en tête (ordre O1)
    f = ev.tete_perdue(items, "O3S-faux", "O1", m)
    assert (f["perdus"]["k"], f["perdus"]["n"], f["dont_bon_sens_retire"]) == (0, 2, 0)
    # o3s_rang : aucun retrait, mais l'ordre met b (non) devant a (oui) : le bon sens est « plus en tête » sans avoir été retiré
    r = ev.tete_perdue(items, "O3S-rang", "O1", m)
    assert (r["perdus"]["k"], r["perdus"]["n"], r["dont_bon_sens_retire"]) == (1, 2, 0)
    # lemme sans aucun oui : hors dénominateur ; moitié sans item : vide, pas 0 %
    autre = "calibrage" if m == "evaluation" else "evaluation"
    v = ev.tete_perdue(items, "O3S-tout", "O1", autre)
    assert v["lemmes_bon_sens_connu"] == 0 and v["perdus"]["p"] is None


# --- chaîne complète d'une moitié et rapport ----------------------------------------------------------------------------------------------
def test_mesurer_o3s_et_rendu_sans_zero_trompeur(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    r = ev.mesurer_o3s(m, items, couples, vues, None, None, set(), info["o3s_variantes"], ev._ordre_fichier_egal_o1(couples), 5)
    assert r["variantes"]["O3S-faux"]["retrait"] and not r["variantes"]["O3S-pivot"]["retrait"]
    assert set(r["rappel"]) == {"O3S-faux", "O3S-rang", "O3S-tout"}  # vues avec retrait ou ordre propre
    assert {x["variante"] for x in r["classement"]} == {"O3S-rang", "O3S-tout"}
    assert "O3S-pivot" in r["pivot"] and "O3S-casse" in r["refute"] and "O3S-rang" not in r["refute"]  # rang n'a pas de classe
    assert r["f17"] == []
    texte = "\n".join(ev.rendre_o3s(r, info["o3s_variantes"], {}))
    for mot in ("M1b", "refute(casse)", "non qualifiée", "Rappel lexical", "Ablation F-17", "bootstrap par lemme", "pivot_polyseme N=3-4"):
        assert mot in texte
    # la strate N = 3-4 est vide : la ligne le dit
    ligne = next(l for l in texte.split("\n") if l.startswith("| pivot_polyseme N=3-4"))
    assert "vide" in ligne and "0,0 %" not in ligne
    assert "démontré" not in texte  # [SPEC § 4, T2]
    # moitié sans item : aucune valeur inventée
    autre = "calibrage" if m == "evaluation" else "evaluation"
    r2 = ev.mesurer_o3s(autre, items, couples, vues, None, None, set(), info["o3s_variantes"], True, 5)
    assert r2["par_type"]["aucun"]["K0"]["m1"]["estimation"] is None


def test_o3s_deux_moities_separees(tmp_path):
    """Les mêmes fonctions que `evaluer`, appelées pour les deux moitiés : `evaluation` et `calibrage` ressortent séparément."""
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    res = {}
    for moitie_ in ("evaluation", "calibrage"):
        res[moitie_] = {"o3s": ev.mesurer_o3s(moitie_, items, couples, vues, None, None, set(), info["o3s_variantes"], True, 3)}
    # tous les items sont dans la moitié m ; l'autre moitié est vide, rapportée vide
    autre = "calibrage" if m == "evaluation" else "evaluation"
    assert res[m]["o3s"]["variantes"]["K0"]["m1"]["faux"]["estimation"] is not None
    assert res[autre]["o3s"]["variantes"]["K0"]["m1"]["faux"]["estimation"] is None


def test_evaluer_de_bout_en_bout_avec_sorties_o3s(tmp_path, monkeypatch):
    """`evaluer` complet sur des sorties O3-S écrites à la main et de faux bancs (jamais les références réelles) : evaluation d'abord, calibrage à part,
    section O3-S rendue, P2b lue pour refute(casse), ablation F-17 manquante signalée dans le rapport."""
    (tmp_path / "mont").mkdir()
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path / "mont")
    sorties = tmp_path / "sorties"
    sorties.mkdir()
    (sorties / "couples.tsv").write_text((tmp_path / "mont" / "couples.tsv").read_text(encoding="utf-8"), encoding="utf-8")
    ecrire(sorties / "appuis.tsv", [ENTETE_APPUIS + "\tclasse o3s_casse",
                                    "pierre\tpierre\tpierre__nom__1\tStone\t00000004-n\tdbnary\trefute\tcasse\trefute\tcasse\tc\trefute(casse)",
                                    "pierre\tpierre\tpierre__nom__1\tstone\t00000001-n\tdbnary\tcorrobore\t\tcorrobore\t\tc\tcorrobore"])
    (sorties / "MANIFESTE.json").write_text(json.dumps({"synthetique": True}), encoding="utf-8")
    faux_p1 = [dict(id="i%d" % k, fkey=it["fkey"], synset=it["synset"], strate="S", N_h=12, n_h=6, poids=2.0, source="D", categorie="n", nsyn_min=1,
                    casse_repliee=False, label=it["label"], motif=None, moitie=it["moitie"], nominal=True) for k, it in enumerate(items)]
    cle_ids = {"P1": {it["id"]: {"source": "D"} for it in faux_p1}}
    reel_json = ev._json
    monkeypatch.setattr(ev, "_json", lambda p: cle_ids if pathlib.Path(p).name == "cle_ids.json" else reel_json(p))
    monkeypatch.setattr(ev, "verifier_spec", lambda: True)
    monkeypatch.setattr(ev, "charger_p1", lambda: faux_p1)
    monkeypatch.setattr(ev, "reproduire_bilan", lambda it: ([{"ensemble": "synthétique", "calcule": 0.0}], True))
    monkeypatch.setattr(ev, "charger_elements", lambda: ([], []))
    monkeypatch.setattr(ev, "charger_p2b", lambda: [dict(id="u1", id_p1="i3", fkey="pierre", synset="00000004-n", w="Stone", nsyn=1, casse=True, label="non",
                                                           motif="autre_casse", moitie=ev.moitie("pierre"))])
    rc = ev.main(["evaluer", "--sorties", str(sorties), "--sortie", str(tmp_path / "ev"), "--graine", "11"])
    assert rc == 0
    md = (tmp_path / "ev" / "RESULTATS.md").read_text(encoding="utf-8")
    assert md.count("### O3-S : variantes structurelles") == 2
    assert md.index("moitié `evaluation`") < md.index("moitié `calibrage`")
    assert "**ABLATION ABSENTE** pour O3S-sens_source, O3S-tout" in md
    assert "Selon P2b" in md and "refute(casse)" in md
    res = json.loads((tmp_path / "ev" / "resultats.json").read_text(encoding="utf-8"))
    o = res["res"][m]["o3s"]
    assert o["variantes"]["O3S-tout"]["m3"]["estimation"] == 0.5
    assert o["refute"]["O3S-casse"]["p2b"]["refute"]["refute(casse)"]["non"]["k"] == 1
    autre = "calibrage" if m == "evaluation" else "evaluation"
    assert res["res"][autre]["o3s"]["variantes"]["K0"]["m1"]["faux"]["estimation"] is None  # moitié sans couple P1 : vide
    # sans aucune colonne O3-S : pas de section O3-S, comportement de la PR #50 inchangé
    nu = tmp_path / "sorties_nu"
    nu.mkdir()
    ecrire(nu / "couples.tsv", ["\t".join(entete_couples()), ligne_couples("pierre", "00000001-n", 1, 1, 1, "couple_corrobore", "couple_corrobore")])
    (nu / "appuis.tsv").write_text((sorties / "appuis.tsv").read_text(encoding="utf-8").split("\n")[0] + "\n", encoding="utf-8")
    (nu / "MANIFESTE.json").write_text("{}", encoding="utf-8")
    assert ev.main(["evaluer", "--sorties", str(nu), "--sortie", str(tmp_path / "ev2"), "--graine", "11"]) == 0
    assert "O3-S" not in (tmp_path / "ev2" / "RESULTATS.md").read_text(encoding="utf-8").split("## 3.")[0]


def test_ablation_f17_rapportee_avec_et_sans(tmp_path):
    lem = _lemmes_de_la_moitie("evaluation", 2, "abl")
    specs = [{"lemme": lem[0], "synset": "00000001-n", "rang": 1, "type": "sens_source_disperse(2)",
              "v": {"sens_source": ("incertain(sens_source_disperse(2))", 1, 1), "sens_source_sans_f17": ("corrobore", 1, 1)}},
             {"lemme": lem[1], "synset": "00000002-n", "rang": 1, "type": "aucun", "v": {}}]
    labels = {(lem[0], "00000001-n"): "non", (lem[1], "00000002-n"): "oui"}
    couples, info, vues, items = monter_o3s(tmp_path, specs, labels, ["sens_source", "sens_source_sans_f17"], strate=("S", 4, 2))
    assert ev.ablations_manquantes(info["o3s_variantes"]) == []
    r = ev.mesurer_o3s("evaluation", items, couples, vues, None, None, set(), info["o3s_variantes"], True, 1)
    assert [(x["avec"], x["sans"], x["couples_differents"]) for x in r["f17"]] == [("O3S-sens_source", "O3S-sens_source/sans-F17", 1)]
    texte = "\n".join(ev.rendre_o3s(r, info["o3s_variantes"], {}))
    assert "O3S-sens_source/sans-F17" in texte and "incertain(sens_source_disperse(2))" in texte


def test_m3_elements_pour_les_variantes_o3s(tmp_path):
    m, L1, L2, (couples, info, vues, items) = jeu_principal(tmp_path)
    els = elements_synth([(L1, "00000001-n", "oui", ["ok"]), (L1, "00000004-n", "non", ["E1"]), (L2, "00000005-n", "oui", ["ok"])])
    out = ev.m3_m4_elements(els, couples, vues, m, ["K0", "O3S-faux", "O3S-tout"])
    assert set(out["variantes"]) == {"K0", "O3S-faux", "O3S-tout"}
    c = out["variantes"]["O3S-tout"]  # a (E1 = oui) et d (E1 = non) sont retirés ; e (E1 = oui) reste, et il est en tête (rang 1)
    assert c["E1=oui|elements|total"] == 2 and c["E1=oui|elements|ecartes"] == 1 and c["E1=oui|elements|en_tete"] == 1
    assert c["E1!=oui|elements|ecartes"] == 1
    assert out["variantes"]["O3S-faux"]["E1=oui|elements|ecartes"] == 0
