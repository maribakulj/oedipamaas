"""Tests de la préparation de la contre-annotation P1 et c5 (docs/CONTRE_ANNOTATION_HUMAINE.md).

    python3 -m pytest -q scripts/test_cah.py       (depuis cah_p1_c5/ ; les scripts eux-mêmes se lancent avec python3 -I)

Tests demandés : reproductibilité (deux exécutions, mêmes empreintes), emboîtement (10 % préfixe de 15 % dans chaque cellule),
absence de colonnes interdites. Les autres vérifient les comptes du document (§ 1.1), l'allocation (§ 2.3), l'aveugle (§ 2.6),
le pilote, le retest, la charge (§ 7), le contrôle de réception (§ 6) et le dispositif A (§ 3.2). Aucun test n'est ajusté d'après
la sortie du code : les valeurs attendues viennent de la spécification.
"""
import json
import os
import random
import re
import shutil
import subprocess
import sys

import pytest

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import cah_commun as C
import cah_sources as S
import cah_tirage as T
import cah_remise as R

SRC = "/home/user/donnees/campagnes_1912/sources_1412"


def lancer(dest):
    subprocess.run(["sh", os.path.join(ICI, "lancer.sh"), SRC, str(dest)], check=True, capture_output=True, text=True, cwd=ICI)


@pytest.fixture(scope="session")
def sortie(tmp_path_factory):
    d = tmp_path_factory.mktemp("cah_a")
    lancer(d)
    return str(d)


def lire_pop(out, nom):
    return C.lire_tsv(os.path.join(out, "population", "%s_population.tsv" % nom))[1]


# ---------------------------------------------------------------------------------------------------------------------
# tests demandés
# ---------------------------------------------------------------------------------------------------------------------
def test_reproductibilite_deux_executions(sortie, tmp_path):
    """Relancer donne les mêmes octets : mêmes empreintes pour tous les fichiers générés (§ 2.1 point 3)."""
    b = tmp_path / "cah_b"
    lancer(b)
    sums_a = open(os.path.join(sortie, "SHA256SUMS"), encoding="utf-8").read()
    sums_b = open(os.path.join(str(b), "SHA256SUMS"), encoding="utf-8").read()
    assert sums_a == sums_b
    assert len(sums_a.splitlines()) > 30


def test_emboitement_10_prefixe_de_15_dans_chaque_cellule(sortie):
    """§ 2.5 : l'échantillon à 10 % est un préfixe de la séquence de chaque cellule, inclus dans celui à 15 %."""
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        pop = lire_pop(sortie, nom)
        emp = "sha256:" + C.sha256_fichier(os.path.join(sortie, "population", "%s_population.tsv" % nom))
        seed = C.graine_effective(camp, emp)
        cfg = T.CONFIG[camp]
        tailles = {p: T.effectif_total(len(pop), int(p), cfg["plancher"][p]) for p in ("10", "15")}
        cellules, _ = T.construire_cellules(camp, pop)
        res = T.tirer(camp, pop, seed, tailles, cellules)
        assert res["10"]["echantillon"] <= res["15"]["echantillon"]
        a10, _ = T.allouer(camp, cellules, lambda e: e["grappe"], tailles["10"])
        a15, _ = T.allouer(camp, cellules, lambda e: e["grappe"], tailles["15"])
        for k, membres in cellules.items():
            assert a10[k] <= a15[k], T.nom_cellule(k)
            seq = [i for (i, g, m) in T.sequence_cellule(seed, k, membres, lambda e: e["grappe"])]
            p10 = set(seq[:a10[k]])
            p15 = set(seq[:a15[k]])
            assert p10 <= p15
            ids_cellule = {e["id"] for e in membres}
            assert p10 <= res["10"]["echantillon"]
            assert (res["10"]["echantillon"] & ids_cellule) - res["10"]["complement"] == p10
        # même chose lue dans la clé écrite
        cle = C.lire_tsv(os.path.join(sortie, "cle", "%s_cle_tirage.tsv" % nom))[1]
        ids10 = {r["id_origine"] for r in cle if r["pi_10"] != ""}
        ids15 = {r["id_origine"] for r in cle}
        assert ids10 <= ids15 and len(ids10) == tailles["10"] and len(ids15) == tailles["15"]


def test_absence_de_colonnes_interdites(sortie):
    """§ 6 : aucune feuille (ni gabarit de pilote) ne porte une colonne interdite ; liste blanche exacte (annexe A)."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("controle", os.path.join(ICI, "06_controle.py"))
    ctl = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ctl)
    vus = 0
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        chemins = [os.path.join(sortie, "feuilles", nom, f) for f in sorted(os.listdir(os.path.join(sortie, "feuilles", nom)))]
        chemins.append(os.path.join(sortie, "pilote", "%s_pilote.tsv" % camp))
        for ch in chemins:
            cols, _ = C.lire_tsv(ch)
            assert cols == C.COLONNES_FEUILLE[camp], ch
            assert ctl.colonnes_interdites(cols) == [], ch
            vus += 1
    assert vus >= 8
    # le détecteur voit bien une colonne interdite (contrôle négatif) et laisse passer la colonne de réponse « motif »
    for mauvais in ("statut", "strate", "source", "id_origine", "poids", "etiquette_agent", "justification", "rang", "score", "preuve",
                    "statut_compilation", "classe_attribution", "regle", "motif_agent", "accord"):
        assert ctl.colonnes_interdites(["id_feuille", mauvais]), mauvais
    assert ctl.colonnes_interdites(C.COLONNES_P1) == [] and ctl.colonnes_interdites(C.COLONNES_C5) == []
    # la clé, elle, porte ces colonnes et reste dans cle/
    cle_cols, _ = C.lire_tsv(os.path.join(sortie, "cle", "p1_cle_tirage.tsv"))
    assert "id_origine" in cle_cols and "statut" in cle_cols
    assert not os.path.exists(os.path.join(sortie, "feuilles", "p1", "p1_cle_tirage.tsv"))


# ---------------------------------------------------------------------------------------------------------------------
# comptes, allocation, poids
# ---------------------------------------------------------------------------------------------------------------------
def test_comptes_du_document(sortie):
    """§ 1.1 : P1 915 = 823 accords + 92 adjudiqués ; c5 200 = 194 + 6."""
    p1, c5 = lire_pop(sortie, "p1"), lire_pop(sortie, "c5")
    assert len(p1) == 915 and sum(e["statut"] == "accord" for e in p1) == 823 and sum(e["statut"] == "adjudique" for e in p1) == 92
    assert len(c5) == 200 and sum(e["statut"] == "accord" for e in c5) == 194 and sum(e["statut"] == "adjudique" for e in c5) == 6
    assert [e["id"] for e in p1] == sorted(e["id"] for e in p1)


def test_effectifs_et_poids(sortie):
    """§ 2.3 : n(10 %) = 92 dont 23 adjudiqués ; n(15 %) = 138 dont 35 (P1) ; c5 : plancher de 40, les 6 adjudiqués tous retenus."""
    res = json.load(open(os.path.join(sortie, "tirage", "resume.json"), encoding="utf-8"))
    assert (res["P1"]["n_10"], res["P1"]["adjudiques_10"], res["P1"]["n_15"], res["P1"]["adjudiques_15"]) == (92, 23, 138, 35)
    assert (res["C5"]["n_10"], res["C5"]["n_15"], res["C5"]["adjudiques_10"], res["C5"]["adjudiques_15"]) == (40, 40, 6, 6)
    _, st = C.lire_tsv(os.path.join(sortie, "tirage", "p1_poids_par_statut.tsv"))
    d = {r["statut"]: r for r in st}
    assert abs(float(d["accord"]["poids_10"]) - 823 / 69) < 1e-4 and abs(float(d["adjudique"]["poids_10"]) - 92 / 23) < 1e-4
    # § 2.3 : un tirage ne retient jamais plus d'adjudiqués que disponibles ; les adjudiqués sont au moins 25 % quand c'est possible
    assert res["P1"]["adjudiques_10"] >= 0.25 * 92 and res["P1"]["adjudiques_15"] >= 0.25 * 138


def test_au_moins_trois_par_cellule_et_cellules_de_six(sortie):
    """§ 2.3 : au moins 3 éléments par cellule non vide quand l'effectif le permet ; cellules de moins de 6 fusionnées."""
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        _, eff = C.lire_tsv(os.path.join(sortie, "tirage", "%s_effectifs.tsv" % nom))
        for r in eff:
            assert int(r["N_h"]) >= C.TAILLE_MIN_CELLULE or r["cellule"].startswith("statut=adjudique"), r["cellule"]
            assert int(r["n_h_10"]) >= min(C.MIN_PAR_CELLULE, int(r["N_h"])), r["cellule"]


def test_tirage_independant_de_l_ordre_des_lignes_de_la_population(sortie):
    """§ 2.4 : le tirage est une fonction du contenu de la population, non de l'ordre de lecture."""
    pop = lire_pop(sortie, "p1")
    emp = "sha256:" + C.sha256_fichier(os.path.join(sortie, "population", "p1_population.tsv"))
    seed = C.graine_effective("P1", emp)
    tailles = {"10": 92, "15": 138}
    a = T.tirer("P1", pop, seed, tailles)["15"]["echantillon"]
    melange = list(pop)
    random.Random(1).shuffle(melange)
    b = T.tirer("P1", melange, seed, tailles)["15"]["echantillon"]
    assert a == b
    # une autre graine donne un autre échantillon (le tirage dépend bien de la graine)
    c = T.tirer("P1", pop, C.graine_effective("P1", emp, "autre-graine"), tailles)["15"]["echantillon"]
    assert a != c


def test_repartir_proportionnel_et_bornes():
    cel = [("a", 100, 3, 100), ("b", 50, 3, 50), ("c", 7, 3, 7)]
    r = T.repartir(30, cel)
    assert sum(r.values()) == 30 and all(3 <= r[k] for k in r) and r["c"] <= 7
    r2 = T.repartir(1000, cel)       # total supérieur aux capacités : plafonné
    assert sum(r2.values()) == 157
    assert T.effectif_total(915, 10, 0) == 92 and T.effectif_total(915, 15, 0) == 138 and T.effectif_total(687, 15, 0) == 104
    assert T.effectif_total(200, 10, 40) == 40


# ---------------------------------------------------------------------------------------------------------------------
# aveugle, opacité, pilote, retest, clé
# ---------------------------------------------------------------------------------------------------------------------
def test_script_de_controle_passe_et_detecte_une_fuite(sortie, tmp_path):
    import importlib.util
    spec = importlib.util.spec_from_file_location("controle", os.path.join(ICI, "06_controle.py"))
    ctl = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(ctl)
    assert ctl.controler_dossier(sortie).echecs == 0
    copie = tmp_path / "copie"
    shutil.copytree(sortie, copie)
    # contrôle négatif 1 : un identifiant d'origine dans une feuille
    f = copie / "feuilles" / "p1" / "P1_coeur-lot01.tsv"
    cle = C.lire_tsv(os.path.join(sortie, "cle", "p1_cle_tirage.tsv"))[1]
    t = f.read_text(encoding="utf-8").split("\n")
    cellules = t[1].split("\t")
    cellules[1] += " " + cle[0]["id_origine"]
    t[1] = "\t".join(cellules)
    f.write_text("\n".join(t), encoding="utf-8")
    assert ctl.controler_dossier(str(copie)).echecs >= 1
    # contrôle négatif 2 : colonne interdite
    copie2 = tmp_path / "copie2"
    shutil.copytree(sortie, copie2)
    f2 = copie2 / "feuilles" / "c5" / "C5_coeur-lot01.tsv"
    lignes = f2.read_text(encoding="utf-8").split("\n")
    lignes = [l + ("\tstatut" if k == 0 else "\taccord") if l else l for k, l in enumerate(lignes)]
    f2.write_text("\n".join(lignes), encoding="utf-8")
    assert ctl.controler_dossier(str(copie2)).echecs >= 1


def test_feuilles_sans_etiquette_ni_strate(sortie):
    """§ 3.1 et § 2.6 point 4 : aucun mot interdit hors contenu, aucune strate, aucune source ; l'ordre ne suit pas le statut."""
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        for f in sorted(os.listdir(os.path.join(sortie, "feuilles", nom))):
            brut = open(os.path.join(sortie, "feuilles", nom, f), encoding="utf-8").read()
            assert "DBnary" not in brut and "WOLF" not in brut
            _, rows = C.lire_tsv(os.path.join(sortie, "feuilles", nom, f))
            for r in rows:
                assert re.match(r"^H(P1|C5)-\d{4}$", r["id_feuille"])
                assert all(r[c] == "" for c in C.COLONNES_REPONSE[camp])
    # l'identifiant de feuille ne se déduit pas du statut : corrélation rang / statut faible dans la clé
    cle = C.lire_tsv(os.path.join(sortie, "cle", "p1_cle_tirage.tsv"))[1]
    adj = [int(r["id_feuille"][-4:]) for r in cle if r["statut"] == "adjudique" and r["echantillon"] == "coeur"]
    acc = [int(r["id_feuille"][-4:]) for r in cle if r["statut"] == "accord" and r["echantillon"] == "coeur"]
    assert abs(sum(adj) / len(adj) - sum(acc) / len(acc)) < 0.2 * (len(adj) + len(acc))


def test_pilote_hors_echantillon_et_retest(sortie):
    for camp, nom in (("P1", "p1"), ("C5", "c5")):
        cle = C.lire_tsv(os.path.join(sortie, "cle", "%s_cle_tirage.tsv" % nom))[1]
        pil = C.lire_tsv(os.path.join(sortie, "cle", "%s_cle_pilote.tsv" % nom))[1]
        assert len(pil) == C.TAILLE_PILOTE
        assert not ({r["id_origine"] for r in pil} & {r["id_origine"] for r in cle})
        dups = [r for r in cle if r["temoin"] == "1"]
        assert len(dups) >= 1
        for d in dups:
            orig = [r for r in cle if r["id_origine"] == d["id_origine"] and r["temoin"] == "0"]
            assert len(orig) == 1 and orig[0]["id_feuille"] != d["id_feuille"] and orig[0]["lot"] < d["lot"]
        for r in cle:
            assert int(r["id_feuille"][-4:]) >= 1 and r["lot"].split("-")[1].startswith("lot")
        # tailles de lot (§ 6)
        for f in os.listdir(os.path.join(sortie, "feuilles", nom)):
            assert len(C.lire_tsv(os.path.join(sortie, "feuilles", nom, f))[1]) <= C.TAILLE_LOT[camp]


def test_c5_en_attente_de_texte(sortie):
    """Aucun texte inventé : les éléments en dont le texte manque n'ont pas de ligne et sont listés explicitement."""
    pop = lire_pop(sortie, "c5")
    contenu = {json.loads(l)["id"] for l in open(os.path.join(sortie, "population", "c5_contenu.jsonl"), encoding="utf-8")}
    sans = [e["id"] for e in pop if e["id"] not in contenu]
    assert len(sans) == 70 and all("langue=en" in e["strates"] for e in pop if e["id"] in sans)
    att = C.lire_tsv(os.path.join(sortie, "cle", "c5_attente_texte.tsv"))[1]
    cle = C.lire_tsv(os.path.join(sortie, "cle", "c5_cle_tirage.tsv"))[1]
    assert {r["id_origine"] for r in att} == {r["id_origine"] for r in cle if r["texte_disponible"] == "0"} and len(att) >= 1
    assert all(r["id_origine"] in set(sans) for r in att)
    # population et tirage portent bien sur les 200
    assert len(pop) == 200


def test_contenu_c5_identique_aux_feuilles_gelees():
    """Les textes, libellés et ancêtres reconstruits sont identiques à ceux de feuilles/fr.json et des feuilles d'adjudication."""
    _, contenus, _ = S.lire_c5(SRC)
    base = os.path.join(SRC, S.C5_REL)

    def rendu(e, lg):
        lab = lambda a: (a["libelle_langue_du_texte"] + " (en : " + a["libelle_en"] + ")") if lg == "fr" else a["libelle_en"]
        return (lab(e), " > ".join(a["notation"] + " — " + lab(a) for a in e["ancetres"]))
    n = 0
    for nom, lg in (("feuilles/fr.json", "fr"), ("adjudication/adjudication_en.json", "en"), ("adjudication/adjudication_fr.json", "fr")):
        for e in json.load(open(os.path.join(base, nom), encoding="utf-8"))["elements"]:
            c = contenus[e["id"]]
            assert (c["libelle"], c["libelles_ancetres"]) == rendu(e, lg) and c["texte"] == e["texte"] and c["notation"] == e["notation"]
            n += 1
    assert n >= 100


def test_consignes_reproduisent_la_consigne_gelee(sortie):
    t = open(os.path.join(sortie, "consignes", "CONSIGNE_P1.md"), encoding="utf-8").read()
    gel = open(os.path.join(SRC, S.P1_REL, "annot", "A", "CONSIGNES_P1.md"), encoding="utf-8").read()
    assert gel in t
    c5 = open(os.path.join(sortie, "consignes", "CONSIGNE_C5.md"), encoding="utf-8").read()
    proto = open(os.path.join(SRC, S.C5_REL, "PROTOCOLE.md"), encoding="utf-8").read()
    bloc = proto[proto.index("## Question et réponses"):proto.index("## Annotation et adjudication")].rstrip("\n")
    assert bloc in c5
    for texte in (t, c5):
        assert "non mesurée" in texte


# ---------------------------------------------------------------------------------------------------------------------
# charge (§ 7), réception (§ 6), dispositif A (§ 3.2), indépendance
# ---------------------------------------------------------------------------------------------------------------------
def charger_module(nom):
    import importlib.util
    spec = importlib.util.spec_from_file_location("m_" + nom.replace(".", "_"), os.path.join(ICI, nom))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def test_charge_formule_du_paragraphe_7():
    ch = charger_module("05_charge.py")
    assert abs(ch.h1(92, 0.75) - 1.38) < 1e-9 and abs(ch.h1(138, 0.75) - 2.07) < 1e-9     # § 7.2 : 1,4 et 2,1
    assert abs(ch.h1(20, 3.0) - 1.2) < 1e-9 and abs(ch.h1(30, 3.0) - 1.8) < 1e-9           # § 7.2 : c5 1,2 et 1,8
    assert abs(ch.dispositif_A(100, 1.0) / ch.h1(100, 1.0) - (1 + 0.32 * 1.3)) < 1e-9
    assert abs(ch.dispositif_B(100, 1.0) / ch.h1(100, 1.0) - (2 + 0.15 * 3 * 2)) < 1e-9


def test_charge_ecrite_avec_les_effectifs_reels(sortie):
    md = open(os.path.join(sortie, "tirage", "charge_p1_c5.md"), encoding="utf-8").read()
    assert "| P1 (tiré) | 92 | 1,4 |" in md and "| c5 (tiré, plancher de 40) | 40 | 2,4 |" in md
    assert "non mesurée" in md


def test_controle_de_reception(sortie, tmp_path):
    ctl = charger_module("06_controle.py")
    gab = os.path.join(sortie, "feuilles", "p1", "P1_coeur-lot01.tsv")
    cols, rows = C.lire_tsv(gab)
    cle = {r["id_feuille"]: r for r in C.lire_tsv(os.path.join(sortie, "cle", "p1_cle_tirage.tsv"))[1]}
    remp = tmp_path / "rempli.tsv"
    lignes = []
    for r in rows:
        r = dict(r)
        r["reponse"] = cle[r["id_feuille"]]["etiquette_finale"]
        if r["reponse"] == "non":
            r["motif"] = "autre_sens"
        if r["reponse"] == "indecidable":
            r["remarque"] = "dit ce qui manque"
        r["annotateur"] = "H1"
        lignes.append(r)
    C.ecrire_tsv(str(remp), cols, lignes)
    assert ctl.controler_feuille_remplie("P1", gab, str(remp)).echecs == 0
    # ligne manquante, valeur non permise, motif sans non
    lignes2 = [dict(l) for l in lignes[1:]]
    lignes2[0]["reponse"] = "peut-etre"
    lignes2[1]["reponse"], lignes2[1]["motif"] = "oui", "autre_sens"
    mauvais = tmp_path / "mauvais.tsv"
    C.ecrire_tsv(str(mauvais), cols, lignes2)
    assert ctl.controler_feuille_remplie("P1", gab, str(mauvais)).echecs >= 2


def test_feuilles_h2_dispositif_a(sortie, tmp_path):
    h2 = charger_module("08_feuilles_h2.py")
    cle = C.lire_tsv(os.path.join(sortie, "cle", "c5_cle_tirage.tsv"))[1]
    par = {r["id_feuille"]: r for r in cle}
    h1 = []
    rng = random.Random(7)
    d = tmp_path / "h1"
    for f in sorted(os.listdir(os.path.join(sortie, "feuilles", "c5"))):
        cols, rows = C.lire_tsv(os.path.join(sortie, "feuilles", "c5", f))
        for r in rows:
            vrai = par[r["id_feuille"]]["etiquette_finale"]
            r["reponse"] = vrai if rng.random() > 0.3 else ("fausse" if vrai == "juste" else "juste")
        ch = d / f
        C.ecrire_tsv(str(ch), cols, rows)
        h1.append(str(ch))
    dest = tmp_path / "h2"
    r = h2.construire_h2(sortie, "C5", str(dest), h1)
    assert r["contestes"] >= 1 and r["temoins"] >= 1
    sel = C.lire_tsv(str(dest / "cle_h2_C5.tsv"))[1]
    # tous les contestés sont présents ; les témoins sont ⌈20 %⌉ des autres ; aucun doublon de retest
    n_prem = sum(1 for x in cle if x["temoin"] == "0" and x["texte_disponible"] == "1")
    assert sum(1 for x in sel if x["groupe"] == "conteste") == r["contestes"]
    assert r["temoins"] == -(-(n_prem - r["contestes"]) // 5)
    assert all(par[x["id_feuille"]]["temoin"] == "0" for x in sel)
    for f in os.listdir(str(dest)):
        if f.startswith("C5_H2"):
            assert C.lire_tsv(os.path.join(str(dest), f))[0] == C.COLONNES_C5


def test_independance_de_la_mesure():
    """semantique_reference/ et l'oracle ne sont pas des dépendances ; aucun import du moteur ni de tests/oracle/."""
    for f in os.listdir(ICI):
        if f.endswith(".py"):
            t = open(os.path.join(ICI, f), encoding="utf-8").read()
            assert not re.search(r"^\s*(import|from)\s+(oedipamaas|oracle|semantique_reference|tests)\b", t, re.M), f
