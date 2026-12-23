"""Tests de outils/sel/evaluer_x7_1.py, écrits d'après docs/mesures/SEL_X7_1_DIAGNOSTIC.md seul, par un autre agent que
l'implémenteur. « § n » renvoie à ce document.

Les valeurs attendues sont calculées à la main, ou par le calcul indépendant de ce fichier (définitions du § 2, du § 4 et
du § 5), jamais lues dans les sorties de l'évaluateur. L'évaluateur n'est connu que par son interface (sous-commandes,
options, colonnes des fichiers). Toutes les données sont synthétiques : aucun texte de notice réel.

Couverture :
  § 3  étiquettes finales, désaccords et décisions, occurrences X, occurrences M, lignes sans étiquette
  § 2  contrôle des classements lus ; § 4  A@1, N@1, I@1, B0 exact, espérance des ex æquo, abstention, oracle, M,
       catégories, classes d'ambiguïté, bootstrap par texte à graine fixée
  § 5  feuilles de typage à l'aveugle, sélection des couples (tête B2 ou B3, plus 20 %), accord brut et kappa
  § 1  répartition E1/E2/E3 et règle E2+E3 < 30 %
Générateurs : graine fixée (20261223) et graine variable reproductible (OEDIPAMAAS_GRAINE_X71).
"""

import copy
import csv
import hashlib
import json
import os
import random
import shutil
import subprocess
import sys
from dataclasses import dataclass, field
from fractions import Fraction
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[2]
EVALUATEUR = RACINE / "outils" / "sel" / "evaluer_x7_1.py"
CLASSEUR = RACINE / "outils" / "sel" / "classer_pilote.pl"
GRAINE_FIXE = 20261223


def graines():
    variable = os.environ.get("OEDIPAMAAS_GRAINE_X71")
    return [GRAINE_FIXE] + ([int(variable)] if variable and int(variable) != GRAINE_FIXE else [])


# =====================================================================================================================
# Le modèle synthétique et les fichiers qu'il produit
# =====================================================================================================================

CODE_CATEGORIE = {"nom": "n", "verbe": "v", "adjectif": "a"}


@dataclass
class Sens:
    e1: str                      # étiquette de l'annotateur 1 ("" : ligne sans étiquette)
    e2: str = None               # annotateur 2 (défaut : accord)
    decision: str = None         # phase 2 de l'arbitrage
    noeud: int = 0
    rang: int = None             # rang de traduction ; None : sans rang (r(1,0))
    fond: int = 1                # 0 si attesté, 1 sinon

    def __post_init__(self):
        if self.e2 is None:
            self.e2 = self.e1

    @property
    def finale(self):
        return self.decision if self.decision is not None else self.e1


@dataclass
class Occ:
    id: str
    langue: str
    texte: str
    sens: list
    categorie: str = "nom"
    lemme: str = "zorglub"
    m1: str = "non"
    m2: str = None
    m_decision: str = None

    def __post_init__(self):
        if self.m2 is None:
            self.m2 = self.m1

    def ids(self):
        return [f"{self.id}-{k}" for k in range(1, len(self.sens) + 1)]

    def paires(self):
        return list(zip(self.ids(), self.sens))

    @property
    def exclue(self):
        return "X" in (self.m1, self.m2, self.m_decision)

    @property
    def marque_m(self):
        return self.m_decision if self.m_decision is not None else self.m1


def tsv(chemin, colonnes, lignes):
    chemin.parent.mkdir(parents=True, exist_ok=True)
    texte = "\t".join(colonnes) + "\n" + "".join("\t".join(str(l[c]) for c in colonnes) + "\n" for l in lignes)
    chemin.write_text(texte, encoding="utf-8")
    return chemin


def lire(chemin):
    with open(chemin, encoding="utf-8", newline="") as f:
        lignes = f.read().split("\n")
    if lignes and lignes[-1] == "":
        lignes.pop()
    entetes = lignes[0].split("\t")
    return entetes, [dict(zip(entetes, l.split("\t"))) for l in lignes[1:]]


COL_ANNOTATION = ["occurrence", "texte", "forme", "lemme", "categorie", "rang_affichage", "sens", "lemmes_en",
                  "lemmes_fr", "glose_wordnet_ou_libelle", "definitions_wiktionnaire_entrees_liees",
                  "etiquette_A_P_N_I", "commentaire"]
COL_DECISION = ["occurrence", "sens", "etiquette_finale", "changement_depuis_phase1", "justification"]
COL_CLASSEMENTS = ["occurrence", "sens", "langue", "cat", "lemme", "noeud_k", "fondement", "cle_b2", "rang_b2",
                   "rang_b2f", "rang_b3", "tete_b2", "tete_b2f", "tete_b3", "groupe_tete_b2",
                   "taille_groupe_tete_b2"]


def libelles(sid):
    """Libellés d'un sens, sans rapport avec son identifiant (les feuilles de typage les montrent, § 5)."""
    h = hashlib.sha256(sid.encode()).hexdigest()
    mot = "".join(chr(ord("a") + int(c, 16)) for c in h[:10])
    return {"lemmes_en": f"en-{mot}", "lemmes_fr": f"fr-{mot}", "glose_wordnet_ou_libelle": f"glose {mot}",
            "definitions_wiktionnaire_entrees_liees": f"définition {mot}"}


def lignes_annotation(occ, annotateur):
    base = {"occurrence": occ.id, "texte": occ.texte, "forme": occ.lemme, "lemme": occ.lemme,
            "categorie": occ.categorie, "commentaire": ""}
    for k, (sid, s) in enumerate(occ.paires(), start=1):
        yield dict(base, sens=sid, rang_affichage=k, etiquette_A_P_N_I=s.e1 if annotateur == 1 else s.e2,
                   **libelles(sid))
    yield dict(base, sens=f"{occ.id}-M", rang_affichage="", lemmes_en="", lemmes_fr="", glose_wordnet_ou_libelle="",
               definitions_wiktionnaire_entrees_liees="", etiquette_A_P_N_I=occ.m1 if annotateur == 1 else occ.m2)


def ecrire_campagne(dossier, occs, decisions_en_plus=(), decisions_omises=()):
    """dossier/annotations/annotateur_{1,2}/pilote_{fr,en}.tsv et dossier/arbitrage/phase2_decision.tsv."""
    for annotateur in (1, 2):
        for langue in ("fr", "en"):
            tsv(dossier / "annotations" / f"annotateur_{annotateur}" / f"pilote_{langue}.tsv", COL_ANNOTATION,
                [l for o in occs if o.langue == langue for l in lignes_annotation(o, annotateur)])
    decisions = []
    for o in occs:
        cellules = [(sid, s.decision) for sid, s in o.paires()] + [(f"{o.id}-M", o.m_decision)]
        decisions += [{"occurrence": o.id, "sens": sid, "etiquette_finale": d, "changement_depuis_phase1": "non",
                       "justification": "synthétique"}
                      for sid, d in cellules if d is not None and sid not in decisions_omises]
    decisions += [{"occurrence": o, "sens": s, "etiquette_finale": e, "changement_depuis_phase1": "non",
                   "justification": "synthétique"} for o, s, e in decisions_en_plus]
    tsv(dossier / "arbitrage" / "phase2_decision.tsv", COL_DECISION, decisions)
    return dossier


# --- les classements d'après le § 2 -----------------------------------------------------------------------------------

def cle_de(s):
    return (1, 0) if s.rang is None else (0, s.rang)


def ordres(occ):
    """B2 = (clé, nœud) ; B2-f = (fondement, clé, nœud) ; B3 = nœud (§ 2)."""
    paires = occ.paires()
    return {
        "b2": [sid for sid, s in sorted(paires, key=lambda p: (cle_de(p[1]), p[1].noeud))],
        "b2f": [sid for sid, s in sorted(paires, key=lambda p: (p[1].fond, cle_de(p[1]), p[1].noeud))],
        "b3": [sid for sid, s in sorted(paires, key=lambda p: p[1].noeud)],
    }


def groupe_tete(occ):
    d = dict(occ.paires())
    tete = ordres(occ)["b2"][0]
    return {sid for sid, s in d.items() if cle_de(s) == cle_de(d[tete])}


def lignes_classements(occs):
    for o in occs:
        r, g = ordres(o), groupe_tete(o)
        for sid, s in o.paires():
            rangs = {p: r[p].index(sid) + 1 for p in ("b2", "b2f", "b3")}
            yield dict(occurrence=o.id, sens=sid, langue=o.langue, cat=CODE_CATEGORIE[o.categorie], lemme=o.lemme,
                       noeud_k=s.noeud, fondement=s.fond,
                       cle_b2="r(1,0)" if s.rang is None else f"r(0,{s.rang})",
                       rang_b2=rangs["b2"], rang_b2f=rangs["b2f"], rang_b3=rangs["b3"],
                       tete_b2="oui" if rangs["b2"] == 1 else "non",
                       tete_b2f="oui" if rangs["b2f"] == 1 else "non",
                       tete_b3="oui" if rangs["b3"] == 1 else "non",
                       groupe_tete_b2="oui" if sid in g else "non", taille_groupe_tete_b2=len(g))


# --- le lancement -----------------------------------------------------------------------------------------------------

def lancer(*args, env=None):
    return subprocess.run([sys.executable, str(EVALUATEUR), *map(str, args)], capture_output=True, text=True,
                          env={**os.environ, **(env or {})})


def reussir(*args, env=None):
    r = lancer(*args, env=env)
    assert r.returncode == 0, r.stderr
    return r


def preparer(dossier, occs, **kw):
    """Campagne, référence (par l'outil) et classements (par ce fichier, § 2)."""
    ecrire_campagne(dossier, occs, **kw)
    reussir("reference", "--campagne", dossier / "annotations", dossier / "arbitrage", "--sortie", dossier / "ref")
    classements = tsv(dossier / "classements.tsv", COL_CLASSEMENTS, list(lignes_classements(occs)))
    return dossier / "ref" / "reference_dev.tsv", classements


def reference_refusee(dossier, occs, **kw):
    ecrire_campagne(dossier, occs, **kw)
    r = lancer("reference", "--campagne", dossier / "annotations", dossier / "arbitrage", "--sortie", dossier / "ref")
    assert r.returncode != 0, "une erreur était attendue (§ 3) : " + r.stdout
    assert not (dossier / "ref" / "reference_dev.tsv").exists(), "aucune référence ne doit être écrite après une erreur"
    return r


# =====================================================================================================================
# Le jeu principal, dont les mesures sont calculées à la main
# =====================================================================================================================

T1 = "Un {} zorglub près d'un {} gronk."
TEXTE_O1 = T1.format("⟦grand⟧", "petit")
TEXTE_O2 = T1.format("grand", "⟦petit⟧")          # même texte, autre occurrence marquée


def jeu_principal():
    return [
        Occ("OCCfr1", "fr", TEXTE_O1, [
            Sens("A", noeud=30, rang=2, fond=0),
            Sens("N", noeud=10, rang=1),
            Sens("N", "A", decision="P", noeud=20, rang=1),        # décision : troisième étiquette
        ]),
        Occ("OCCfr2", "fr", TEXTE_O2, [
            Sens("I", noeud=5, fond=0),
            Sens("A", noeud=6, fond=0),
        ], categorie="verbe"),
        Occ("OCCfr3", "fr", "Une ⟦licorne⟧ dort sous un arbre inventé.", [
            Sens("P", noeud=4, rang=1),
            Sens("N", noeud=1, rang=3),
            Sens("N", noeud=2, fond=0),
            Sens("A", "P", decision="A", noeud=3, rang=2),
        ]),
        Occ("OCCfr4", "fr", "Le ⟦gronk⟧ n'a aucun sens ici.", [
            Sens("N", noeud=8, rang=1),
            Sens("P", noeud=7, rang=2, fond=0),
        ], m1="oui", m2="non", m_decision="oui"),
        # exclue : X par le seul annotateur 2, qui laisse les sens sans étiquette
        Occ("OCCfr5", "fr", "Texte mal ⟦analysé⟧ par le lecteur.", [
            Sens("A", "", decision="A", noeud=50, rang=1),
            Sens("N", "", decision="N", noeud=51, rang=2),
        ], m1="non", m2="X", m_decision="X"),
        # deux occurrences anglaises du même texte
        Occ("OCCen1", "en", "A ⟦lonely⟧ wug and another wug.", [Sens("A", noeud=77)]),
        Occ("OCCen2", "en", "A lonely wug and another ⟦wug⟧.", [
            Sens("N", noeud=1, rang=1),
            Sens("A", noeud=2, rang=2),
        ]),
    ]


def F(a, b=1):
    return Fraction(a, b)


# (A@1 strict, A@1 indulgent, N@1, I@1), calculés à la main d'après les § 2 et § 4
ATTENDU_FR = {
    ("ensemble", "ensemble"): {
        "B0": (F(13, 48), F(13, 24), F(1, 3), F(1, 8)),
        "B2": (F(0), F(1, 4), F(1, 2), F(1, 4)),
        "B2_esperance": (F(1, 8), F(1, 2), F(3, 8), F(1, 8)),
        "B2_f": (F(1, 4), F(1, 2), F(1, 4), F(1, 4)),
        "B3": (F(0), F(1, 4), F(1, 2), F(1, 4)),
    },
    ("categorie", "nom"): {"B2": (F(0), F(1, 3), F(2, 3), F(0))},
    ("categorie", "verbe"): {"B2": (F(0), F(0), F(0), F(1))},
    ("classe", "2-3"): {"B2": (F(0), F(0), F(2, 3), F(1, 3))},
    ("classe", "4-9"): {"B2": (F(0), F(1), F(0), F(0))},
}
GLOBALES_FR = {  # (abstention de B2, oracle A, part M), occurrences
    ("ensemble", "ensemble"): (F(1, 4), F(3, 4), F(1, 4), 4),
    ("categorie", "nom"): (F(0), F(2, 3), F(1, 3), 3),
    ("categorie", "verbe"): (F(1), F(1), F(0), 1),
    ("classe", "2-3"): (F(1, 3), F(2, 3), F(1, 3), 3),
    ("classe", "4-9"): (F(0), F(1), F(0), 1),
}
METRIQUES = ("a_strict", "a_indulgent", "n", "i")


def groupes_de(resultats, langue):
    return {(g["dimension"], g["valeur"]): g for g in resultats["mesures"][langue]}


def quadruplet(groupe, politique):
    return tuple(Fraction(groupe["politiques"][politique][m]["exact"]) for m in METRIQUES)


def mesurer(dossier, reference, classements, *plus, env=None):
    reussir("mesurer", "--reference", reference, "--classements", classements, "--sortie", dossier, *plus, env=env)
    return json.loads((dossier / "resultats.json").read_text(encoding="utf-8"))


@pytest.fixture(scope="module")
def principal(tmp_path_factory):
    d = tmp_path_factory.mktemp("principal")
    reference, classements = preparer(d, jeu_principal())
    resultats = mesurer(d / "mesure", reference, classements)
    return {"dossier": d, "reference": reference, "classements": classements, "resultats": resultats}


# =====================================================================================================================
# § 3 : la référence de développement
# =====================================================================================================================

def test_etiquettes_finales_accord_sinon_decision(principal):
    _, lignes = lire(principal["reference"])
    obtenu = {l["sens"]: l["etiquette_finale"] for l in lignes if l["exclue_x"] == "non"}
    attendu = {sid: s.finale for o in jeu_principal() if not o.exclue for sid, s in o.paires()}
    assert obtenu == attendu
    assert obtenu["OCCfr1-3"] == "P"          # la décision l'emporte sur les deux lectures
    assert obtenu["OCCfr3-4"] == "A"
    assert not any(l["sens"].endswith("-M") for l in lignes), "la ligne M n'est pas un sens"


def test_comptes_x_m_et_lignes_sans_etiquette(principal):
    rapport = json.loads((principal["dossier"] / "ref" / "rapport_reference.json").read_text(encoding="utf-8"))
    total = rapport["total"]
    assert total["occurrences"] == 7
    assert total["occurrences_exclues_x"] == 1
    assert total["occurrences_evaluees"] == 6
    assert total["occurrences_m"] == 1          # la M reste évaluée
    assert total["couples"] == 16 and total["couples_evalues"] == 14
    assert rapport["occurrences_exclues_x"] == ["OCCfr5"]
    listees = {(l["occurrence"], l["sens"], l["annotateur"]) for l in rapport["lignes_sans_etiquette"]}
    assert listees == {("OCCfr5", "OCCfr5-1", 2), ("OCCfr5", "OCCfr5-2", 2)}
    assert total["lignes_sans_etiquette"] == 2


@pytest.mark.parametrize("m1,m2,decision", [("X", "non", "X"), ("non", "X", "X"), ("oui", "non", "X"),
                                            ("X", "X", None), ("X", "non", "non")],
                         ids=["x_annotateur_1", "x_annotateur_2", "x_arbitre_seul", "x_des_deux",
                              "x_annotateur_1_arbitre_non"])
def test_x_par_un_annotateur_ou_l_arbitre_exclut(tmp_path, m1, m2, decision):
    """§ 3 : « celles qu'un annotateur ou l'arbitre a marquées X »."""
    occs = jeu_principal()
    cible = occs[2]
    cible.m1, cible.m2, cible.m_decision = m1, m2, decision
    reference, classements = preparer(tmp_path, occs)
    _, lignes = lire(reference)
    assert {l["exclue_x"] for l in lignes if l["occurrence"] == cible.id} == {"oui"}
    r = mesurer(tmp_path / "mesure", reference, classements)
    assert r["reference"]["occurrences_exclues_x"] == 2
    assert r["reference"]["occurrences_evaluees"] == 5
    assert groupes_de(r, "fr")[("ensemble", "ensemble")]["occurrences"] == 3


def test_erreur_desaccord_sans_decision(tmp_path):
    occs = jeu_principal()
    reference_refusee(tmp_path, occs, decisions_omises={"OCCfr1-3"})


def test_erreur_desaccord_m_sans_decision(tmp_path):
    reference_refusee(tmp_path, jeu_principal(), decisions_omises={"OCCfr4-M"})


@pytest.mark.parametrize("couple", [("OCCfr1", "OCCfr1-1", "A"), ("OCCfr1", "OCCfr1-1", "N"),
                                    ("OCCfr1", "OCCfr1-M", "non")],
                         ids=["meme_etiquette", "autre_etiquette", "sur_la_ligne_m"])
def test_erreur_decision_sans_desaccord(tmp_path, couple):
    reference_refusee(tmp_path, jeu_principal(), decisions_en_plus=[couple])


def test_erreur_decision_sur_un_couple_absent(tmp_path):
    reference_refusee(tmp_path, jeu_principal(), decisions_en_plus=[("OCCfr1", "OCCfr1-9", "A")])


@pytest.mark.parametrize("avec_decision", [False, True], ids=["sans_decision", "avec_decision"])
def test_erreur_ligne_sans_etiquette_hors_x(tmp_path, avec_decision):
    """§ 3 : « Si l'une n'est pas une ligne d'occurrence X, l'évaluateur s'arrête. » Une décision n'y change rien."""
    occs = jeu_principal()
    s = occs[0].sens[0]
    s.e2, s.decision = "", ("A" if avec_decision else None)
    reference_refusee(tmp_path, occs)


def test_limite_ligne_sans_etiquette_des_deux_annotateurs_hors_x(tmp_path):
    occs = jeu_principal()
    s = occs[0].sens[0]
    s.e1 = s.e2 = ""
    reference_refusee(tmp_path, occs)


# =====================================================================================================================
# § 4 : les mesures
# =====================================================================================================================

@pytest.mark.parametrize("groupe", sorted(ATTENDU_FR))
def test_mesures_fr_calculees_a_la_main(principal, groupe):
    g = groupes_de(principal["resultats"], "fr")[groupe]
    for politique, attendu in ATTENDU_FR[groupe].items():
        assert quadruplet(g, politique) == attendu, (groupe, politique)
    abstention, oracle, part_m, n = GLOBALES_FR[groupe]
    assert g["occurrences"] == n
    assert Fraction(g["abstention_b2"]["exact"]) == abstention
    assert Fraction(g["oracle_a"]["exact"]) == oracle
    assert Fraction(g["part_m"]["exact"]) == part_m


def test_groupes_attendus_et_textes(principal):
    fr = groupes_de(principal["resultats"], "fr")
    assert set(fr) == set(ATTENDU_FR)
    assert fr[("ensemble", "ensemble")]["textes"] == 3       # OCCfr1 et OCCfr2 : un seul texte
    assert principal["resultats"]["reference"] == {"occurrences_evaluees": 6, "occurrences_exclues_x": 1}


def test_negatif_aucune_politique_n_a_a1_sur_une_occurrence_m(tmp_path):
    """§ 3 : sur une occurrence M, aucune politique ne peut avoir A@1 ; limite : toutes les occurrences sont M."""
    occs = [Occ("m1", "fr", "Un ⟦vide⟧.", [Sens("P", noeud=1, rang=1), Sens("N", noeud=2)], m1="oui"),
            Occ("m2", "fr", "Un autre ⟦vide⟧.", [Sens("N", noeud=1)], m1="oui")]
    reference, classements = preparer(tmp_path, occs)
    g = groupes_de(mesurer(tmp_path / "mesure", reference, classements), "fr")[("ensemble", "ensemble")]
    for politique in ("B0", "B2", "B2_esperance", "B2_f", "B3"):
        assert Fraction(g["politiques"][politique]["a_strict"]["exact"]) == 0
    assert Fraction(g["oracle_a"]["exact"]) == 0
    assert Fraction(g["part_m"]["exact"]) == 1


def test_bootstrap_par_texte_et_non_par_occurrence(principal):
    """Les deux occurrences anglaises (A puis N en tête) sont du même texte : un seul texte à rééchantillonner,
    donc un intervalle réduit au point. Par occurrence il serait [0 ; 1]."""
    g = groupes_de(principal["resultats"], "en")[("ensemble", "ensemble")]
    assert g["textes"] == 1 and g["occurrences"] == 2
    m = g["politiques"]["B2"]["a_strict"]
    assert Fraction(m["exact"]) == F(1, 2)
    assert m["ic95"] == [0.5, 0.5]
    assert Fraction(g["abstention_b2"]["exact"]) == F(1, 2)    # limite : un seul sens, le groupe de tête contient tout


def test_bootstrap_deux_textes_percentiles(tmp_path):
    """Texte 1 : 3 occurrences A@1 ; texte 2 : 1 occurrence N@1. Valeur 3/4 ; les tirages (1,1) et (2,2), de
    probabilité 1/4 chacun, donnent les percentiles 2,5 et 97,5 : [0 ; 1]."""
    bon = lambda i: Occ(f"b{i}", "fr", "Texte " + "⟦a⟧".rjust(3) + " commun.", [Sens("A", noeud=1)])
    occs = [bon(1), bon(2), bon(3), Occ("c", "fr", "Autre ⟦texte⟧.", [Sens("N", noeud=1)])]
    reference, classements = preparer(tmp_path, occs)
    r = mesurer(tmp_path / "mesure", reference, classements)
    g = groupes_de(r, "fr")[("ensemble", "ensemble")]
    assert g["textes"] == 2
    a = g["politiques"]["B2"]["a_strict"]
    assert Fraction(a["exact"]) == F(3, 4) and a["ic95"] == [0.0, 1.0]
    assert r["bootstrap"]["tirages"] == 10000
    assert r["bootstrap"]["percentiles"] == [2.5, 97.5]
    assert "20261223" in r["bootstrap"]["graine"]


def test_bootstrap_deterministe_a_graine_fixee(principal, tmp_path):
    """§ 4 : graine fixée et écrite ; deux passages (graine de hachage différente) : mêmes octets."""
    for nom, graine_hachage in (("a", "1"), ("b", "2")):
        mesurer(tmp_path / nom, principal["reference"], principal["classements"],
                env={"PYTHONHASHSEED": graine_hachage})
    for fichier in ("resultats.json", "RESULTATS_X7_1.md", "SHA256SUMS"):
        assert (tmp_path / "a" / fichier).read_bytes() == (tmp_path / "b" / fichier).read_bytes(), fichier
    for ligne in (tmp_path / "a" / "SHA256SUMS").read_text().splitlines():
        somme, nom = ligne.split("  ")
        assert hashlib.sha256((tmp_path / "a" / nom).read_bytes()).hexdigest() == somme


def test_intervalles_bien_formes(principal):
    for langue in ("fr", "en"):
        for g in principal["resultats"]["mesures"][langue]:
            mesures = [m for p in g["politiques"].values() for m in p.values()]
            mesures += [g["abstention_b2"], g["oracle_a"], g["part_m"]]
            for m in mesures:
                bas, haut = m["ic95"]
                assert -1e-9 <= bas <= haut <= 1 + 1e-9
                assert abs(m["valeur"] - float(Fraction(m["exact"]))) < 1e-12


def test_limites_des_classes_d_ambiguite(tmp_path):
    """Les classes du pilote (2-3, 4-9, 10 et plus) : bornes 3/4 et 9/10."""
    occs = [Occ(f"k{n}", "fr", f"Cas ⟦numéro⟧ {n}.", [Sens("N", noeud=j + 1) for j in range(n)])
            for n in (2, 3, 4, 9, 10, 30)]
    reference, _ = preparer(tmp_path, occs)
    _, lignes = lire(reference)
    classes = {l["occurrence"]: l["classe"] for l in lignes}
    assert classes["k2"] == classes["k3"] == "2-3"
    assert classes["k4"] == classes["k9"] == "4-9"
    assert classes["k10"] == classes["k30"] and classes["k10"].startswith("10")


# --- § 2, § 3 : un classement incohérent avec la référence ou avec les définitions est une erreur -----------------------

def muter_classements(principal, tmp_path, mutation):
    entetes, lignes = lire(principal["classements"])
    lignes = mutation(lignes)
    chemin = tsv(tmp_path / "classements.tsv", entetes, lignes)
    return lancer("mesurer", "--reference", principal["reference"], "--classements", chemin,
                  "--sortie", tmp_path / "mesure")


def ligne_de(lignes, sens):
    return next(l for l in lignes if l["sens"] == sens)


def echanger(lignes, a, b, *colonnes):
    la, lb = ligne_de(lignes, a), ligne_de(lignes, b)
    for c in colonnes:
        la[c], lb[c] = lb[c], la[c]
    return lignes


def modifier(sens, **valeurs):
    def f(lignes):
        ligne_de(lignes, sens).update(valeurs)
        return lignes
    return f


MUTATIONS = {
    "sens_manquant": lambda ls: [l for l in ls if l["sens"] != "OCCfr3-2"],
    "sens_en_trop": lambda ls: ls + [dict(ligne_de(ls, "OCCfr3-2"), sens="OCCfr3-9")],
    "occurrence_manquante": lambda ls: [l for l in ls if l["occurrence"] != "OCCfr2"],
    "occurrence_inconnue": lambda ls: ls + [dict(ls[0], occurrence="OCCzz", sens="OCCzz-1")],
    "couple_en_double": lambda ls: ls + [dict(ls[0])],
    "rang_en_double": modifier("OCCfr1-1", rang_b3="1"),
    "tete_incoherente": modifier("OCCfr1-1", tete_b2="oui"),
    "groupe_incoherent": modifier("OCCfr1-1", groupe_tete_b2="oui"),
    # OCCfr1-2 et -3 ont la même clé : les inverser viole le départage par le nœud
    "ex_aequo_hors_ordre_du_noeud": lambda ls: echanger(ls, "OCCfr1-2", "OCCfr1-3", "rang_b2", "tete_b2"),
    # B2-f qui ne suit pas le fondement
    "b2f_sans_le_fondement": lambda ls: echanger(ls, "OCCfr1-1", "OCCfr1-2", "rang_b2f", "tete_b2f"),
    "langue_differente": modifier("OCCfr1-1", langue="en"),
    "categorie_inconnue": modifier("OCCfr1-1", cat="x"),
}


@pytest.mark.parametrize("nom", sorted(MUTATIONS))
def test_classement_incoherent_refuse(principal, tmp_path, nom):
    r = muter_classements(principal, tmp_path, MUTATIONS[nom])
    assert r.returncode != 0, f"mutation « {nom} » acceptée"
    assert not (tmp_path / "mesure" / "resultats.json").exists()


def test_controle_des_mutations_le_classement_intact_est_accepte(principal, tmp_path):
    r = muter_classements(principal, tmp_path, lambda ls: ls)
    assert r.returncode == 0, r.stderr


# --- générateur : les mesures contre un calcul indépendant ------------------------------------------------------------

def jeu_aleatoire(graine, par_langue=40):
    g = random.Random(graine)
    textes = [f"texte numéro {i} avec un ⟦mot⟧" for i in range(12)]
    occs = []
    for langue in ("fr", "en"):
        for i in range(par_langue):
            n = g.choice((1, 2, 3, 4, 6, 9, 10, 13))
            noeuds = g.sample(range(1, 1000), n)
            sens = []
            for j in range(n):
                e1 = g.choice("AAPNNNI")
                e2 = g.choice("APNI") if g.random() < 0.2 else e1
                decision = g.choice("APNI") if e1 != e2 else None
                sens.append(Sens(e1, e2, decision, noeud=noeuds[j], rang=g.choice((None, None, 1, 2, 3)),
                                 fond=g.randint(0, 1)))
            o = Occ(f"r{langue}{i}", langue, f"{g.choice(textes)} {langue}", sens,
                    categorie=g.choice(("nom", "verbe", "adjectif")))
            if not any(s.finale == "A" for s in sens) and g.random() < 0.4:
                o.m1 = o.m2 = "oui"
            if g.random() < 0.07:
                o.m1 = "X"
                o.m2, o.m_decision = o.marque_m, None
                o.m2 = "X"
            occs.append(o)
    return occs


def classe_attendue(n):
    return "1" if n == 1 else "2-3" if n <= 3 else "4-9" if n <= 9 else "10+"


def mesures_attendues(occs):
    """§ 4, calcul indépendant : {langue: {(dimension, valeur): ({politique: quadruplet}, abstention, oracle, M, n)}}."""
    admises = (("A",), ("A", "P"), ("N",), ("I",))
    resultat = {}
    for langue in ("fr", "en"):
        evaluees = [o for o in occs if o.langue == langue and not o.exclue]
        groupes = {("ensemble", "ensemble"): evaluees}
        for o in evaluees:
            groupes.setdefault(("categorie", o.categorie), []).append(o)
            groupes.setdefault(("classe", classe_attendue(len(o.sens))), []).append(o)
        resultat[langue] = {}
        for cle, liste in groupes.items():
            sommes = {p: [F(0)] * 4 for p in ("B0", "B2", "B2_esperance", "B2_f", "B3")}
            abstention = oracle = m = 0
            for o in liste:
                final = {sid: s.finale for sid, s in o.paires()}
                r = ordres(o)
                tetes = {"B0": list(final.values()), "B2": [final[r["b2"][0]]],
                         "B2_esperance": [final[s] for s in groupe_tete(o)], "B2_f": [final[r["b2f"][0]]],
                         "B3": [final[r["b3"][0]]]}
                for p, etiquettes in tetes.items():
                    for k, a in enumerate(admises):
                        sommes[p][k] += F(sum(e in a for e in etiquettes), len(etiquettes))
                abstention += len(groupe_tete(o)) == len(o.sens)
                oracle += "A" in final.values()
                m += o.marque_m == "oui"
            n = len(liste)
            resultat[langue][cle] = ({p: tuple(x / n for x in v) for p, v in sommes.items()},
                                     F(abstention, n), F(oracle, n), F(m, n), n)
    return resultat


@pytest.mark.parametrize("graine", graines())
def test_generatif_mesures(tmp_path, graine):
    occs = jeu_aleatoire(graine)
    reference, classements = preparer(tmp_path, occs)
    r = mesurer(tmp_path / "mesure", reference, classements)
    for langue, groupes in mesures_attendues(occs).items():
        obtenus = groupes_de(r, langue)
        assert set(obtenus) == set(groupes), f"graine {graine}"
        for cle, (politiques, abstention, oracle, m, n) in groupes.items():
            g = obtenus[cle]
            assert g["occurrences"] == n, (graine, cle)
            for p, attendu in politiques.items():
                assert quadruplet(g, p) == attendu, (graine, langue, cle, p)
            assert (Fraction(g["abstention_b2"]["exact"]), Fraction(g["oracle_a"]["exact"]),
                    Fraction(g["part_m"]["exact"])) == (abstention, oracle, m), (graine, langue, cle)


# =====================================================================================================================
# § 5 : les feuilles de typage à l'aveugle
# =====================================================================================================================

def feuilles(dossier, occs):
    reference, classements = preparer(dossier, occs)
    r = reussir("feuilles-typage", "--reference", reference, "--classements", classements, "--sortie", dossier / "typ")
    _, cle = lire(dossier / "typ" / "cle" / "typage_cle.tsv")
    lignes, entetes = {}, {}
    for langue in ("fr", "en"):
        entetes[langue], ls = lire(dossier / "typ" / "feuilles" / f"typage_{langue}.tsv")
        for l in ls:
            assert l["identifiant"] not in lignes, "identifiant en double"
            lignes[l["identifiant"]] = l
    return {"reference": reference, "classements": classements, "cle": cle, "lignes": lignes, "entetes": entetes,
            "dossier": dossier, "sortie": r.stdout}


def jeu_selection():
    """fr : en tête et N : sel1-1 (B2), sel1-2 (B3), sel2-1 (B2 et B3). Autres N des mêmes occurrences : 4 + 11 = 15,
    donc 3 couples de contrôle. en : 1 en tête, 5 autres, donc 1 de contrôle."""
    n = lambda **kw: Sens("N", **kw)
    return [
        Occ("OCCSEL1", "fr", "Premier ⟦cas⟧ inventé.",
            [n(noeud=987654001, rang=1), n(noeud=987654000)] +
            [n(noeud=987654002 + i, rang=2 + i) for i in range(4)] +
            [Sens("A", noeud=987654100), Sens("P", noeud=987654101), Sens("I", noeud=987654102)]),
        Occ("OCCSEL2", "fr", "Deuxième ⟦cas⟧ inventé.",
            [n(noeud=987655000, rang=1)] + [n(noeud=987655001 + i) for i in range(11)]),
        # têtes B2 et B3 A : ses N ne sont ni en tête ni de contrôle
        Occ("OCCSEL3", "fr", "Troisième ⟦cas⟧ inventé.",
            [Sens("A", noeud=987656000, rang=1)] + [n(noeud=987656001 + i) for i in range(10)]),
        # seul le sens en tête de B2-f est N : B2-f n'entre pas dans la sélection
        Occ("OCCSEL4", "fr", "Quatrième ⟦cas⟧ inventé.",
            [Sens("A", noeud=987657001, rang=1), Sens("P", noeud=987657000), n(noeud=987657002, fond=0)]),
        Occ("OCCSEL5", "fr", "Cinquième ⟦cas⟧ exclu.", [n(noeud=987658000, rang=1), n(noeud=987658001)],
            m1="X"),
        Occ("OCCSELen", "en", "An ⟦invented⟧ case.",
            [n(noeud=987659000, rang=1)] + [n(noeud=987659001 + i) for i in range(5)]),
    ]


def couples(cle, **filtre):
    return {c["sens"] for c in cle if all(c[k] == v for k, v in filtre.items())}


@pytest.fixture(scope="module")
def selection(tmp_path_factory):
    return feuilles(tmp_path_factory.mktemp("selection"), jeu_selection())


def test_selection_tetes_n_de_b2_ou_b3(selection):
    cle = selection["cle"]
    assert couples(cle, controle="non") == {"OCCSEL1-1", "OCCSEL1-2", "OCCSEL2-1", "OCCSELen-1"}
    assert couples(cle, en_tete_b2="oui") == {"OCCSEL1-1", "OCCSEL2-1", "OCCSELen-1"}
    assert couples(cle, en_tete_b3="oui") == {"OCCSEL1-2", "OCCSEL2-1", "OCCSELen-1"}


def test_selection_vingt_pour_cent_de_controle(selection):
    cle = selection["cle"]
    controle_fr = couples(cle, controle="oui", langue="fr")
    controle_en = couples(cle, controle="oui", langue="en")
    assert len(controle_fr) == 3 and len(controle_en) == 1
    autres_fr = {f"OCCSEL1-{i}" for i in (3, 4, 5, 6)} | {f"OCCSEL2-{i}" for i in range(2, 13)}
    assert controle_fr <= autres_fr
    assert controle_en <= {f"OCCSELen-{i}" for i in range(2, 7)}
    assert couples(cle, controle="oui", en_tete_b2="oui") == set()
    assert couples(cle, controle="oui", en_tete_b3="oui") == set()


def test_selection_negatif_ni_a_p_i_ni_exclue_ni_sans_tete_n(selection):
    choisis = {c["sens"] for c in selection["cle"]}
    assert not choisis & {"OCCSEL1-7", "OCCSEL1-8", "OCCSEL1-9"}
    assert not {s for s in choisis if s.startswith(("OCCSEL3-", "OCCSEL4-", "OCCSEL5-"))}
    assert len(choisis) == len(selection["cle"]) == len(selection["lignes"]) == 8


def test_feuilles_sans_colonne_revelant_rang_politique_ou_noeud(selection):
    attendues = {"identifiant", "texte", "lemme", "categorie", "lemmes_en", "lemmes_fr", "glose_wordnet_ou_libelle",
                 "definitions_wiktionnaire_entrees_liees", "etiquette_finale", "etiquette_E1_E2_E3", "justification"}
    for langue, entetes in selection["entetes"].items():
        assert set(entetes) <= attendues, f"{langue} : colonnes en trop {set(entetes) - attendues}"
        assert set(entetes) >= attendues - {"definitions_wiktionnaire_entrees_liees"}
    dossier = selection["dossier"] / "typ" / "feuilles"
    assert sorted(p.name for p in dossier.iterdir()) == ["typage_en.tsv", "typage_fr.tsv"]
    contenu = "".join(p.read_text(encoding="utf-8") for p in dossier.iterdir())
    # les textes et libellés synthétiques ne contiennent aucune de ces chaînes
    for interdit in ("OCCSEL", "987654", "987655", "987659", "r(0,", "r(1,", "tete", "rang", "controle", "b2", "b3"):
        assert interdit not in contenu.lower(), f"« {interdit} » visible dans les feuilles"


def test_feuilles_contenu_montre(selection):
    """§ 5 : texte avec l'occurrence marquée, lemme, catégorie, glose, libellés, étiquette finale N ; rien à remplir."""
    par_sens = {(sid): (o, sid) for o in jeu_selection() for sid in o.ids()}
    for c in selection["cle"]:
        l = selection["lignes"][c["identifiant"]]
        o, sid = par_sens[c["sens"]]
        assert l["texte"] == o.texte and "⟦" in l["texte"]
        assert (l["lemme"], l["categorie"], l["etiquette_finale"]) == (o.lemme, o.categorie, "N")
        for colonne, valeur in libelles(sid).items():
            assert l[colonne] == valeur
        assert l["etiquette_E1_E2_E3"] == "" and l["justification"] == ""


def test_identifiants_opaques(selection):
    for c in selection["cle"]:
        identifiant = c["identifiant"]
        assert c["occurrence"] not in identifiant and c["sens"] not in identifiant
        assert "OCC" not in identifiant and "9876" not in identifiant


def test_feuilles_reproductibles_et_graine_ecrite(selection, tmp_path):
    reussir("feuilles-typage", "--reference", selection["reference"], "--classements", selection["classements"],
            "--sortie", tmp_path / "bis", env={"PYTHONHASHSEED": "12345"})
    for f in ("feuilles/typage_fr.tsv", "feuilles/typage_en.tsv", "cle/typage_cle.tsv"):
        assert (tmp_path / "bis" / f).read_bytes() == (selection["dossier"] / "typ" / f).read_bytes(), f
    assert "20261223:x7_1" in selection["sortie"]


def test_limite_aucun_couple_a_typer(tmp_path):
    """Aucun sens de tête N : des feuilles vides, pas de contrôle tiré."""
    occs = [Occ("v", "fr", "Un ⟦cas⟧.", [Sens("A", noeud=1, rang=1), Sens("N", noeud=2)])]
    f = feuilles(tmp_path, occs)
    assert f["cle"] == [] and f["lignes"] == {}


def test_limite_sans_autre_couple_n_pas_de_controle(tmp_path):
    occs = [Occ("v", "fr", "Un ⟦cas⟧.", [Sens("N", noeud=1, rang=1), Sens("A", noeud=2)])]
    f = feuilles(tmp_path, occs)
    assert [(c["sens"], c["controle"]) for c in f["cle"]] == [("v-1", "non")]


@pytest.mark.parametrize("graine", graines())
def test_generatif_selection_et_melange(tmp_path, graine):
    occs = jeu_aleatoire(graine, par_langue=60)
    f = feuilles(tmp_path, occs)
    for langue in ("fr", "en"):
        tetes, autres, en_b2, en_b3 = set(), set(), set(), set()
        for o in occs:
            if o.langue != langue or o.exclue:
                continue
            r, final = ordres(o), {sid: s.finale for sid, s in o.paires()}
            ici = {s for s in (r["b2"][0], r["b3"][0]) if final[s] == "N"}
            if not ici:
                continue
            tetes |= ici
            autres |= {s for s, e in final.items() if e == "N" and s not in ici}
            en_b2 |= {r["b2"][0]} & ici
            en_b3 |= {r["b3"][0]} & ici
        cle = [c for c in f["cle"] if c["langue"] == langue]
        controle = couples(cle, controle="oui")
        assert couples(cle, controle="non") == tetes, f"graine {graine}"
        assert couples(cle, en_tete_b2="oui") == en_b2 and couples(cle, en_tete_b3="oui") == en_b3
        assert controle <= autres, f"graine {graine}"
        assert abs(len(controle) - 0.2 * len(autres)) < 1, (graine, len(controle), len(autres))
        # § 5 : « mêlés aux premiers dans un ordre aléatoire » : les contrôles ne sont ni tous devant ni tous derrière
        controle_de = {c["identifiant"]: c["controle"] for c in cle}
        _, feuille = lire(tmp_path / "typ" / "feuilles" / f"typage_{langue}.tsv")
        ordre = [controle_de[l["identifiant"]] for l in feuille]
        k = ordre.count("oui")
        assert 1 < k < len(ordre) - 1
        assert ordre != sorted(ordre) and ordre != sorted(ordre, reverse=True), f"graine {graine}"


# =====================================================================================================================
# § 5 : fusion des typages, accord brut et kappa de Cohen
# =====================================================================================================================

COL_CLE = ["identifiant", "langue", "occurrence", "sens", "en_tete_b2", "en_tete_b3", "controle"]
COL_TYPAGE = ["identifiant", "texte", "lemme", "categorie", "lemmes_en", "lemmes_fr", "glose_wordnet_ou_libelle",
              "definitions_wiktionnaire_entrees_liees", "etiquette_finale", "etiquette_E1_E2_E3", "justification"]

# fr : accords sur les couples 1-3, 5-6, 8-9 : 7/10 ; marges (4,3,3) et (4,3,3) : attendu 0,34 ; kappa = 6/11
TYPES_FR_1 = "E1 E1 E1 E1 E2 E2 E2 E3 E3 E3".split()
TYPES_FR_2 = "E1 E1 E1 E2 E2 E2 E3 E3 E3 E1".split()
# en : désaccord total, marges égales : attendu 1/2, kappa = -1
TYPES_EN_1 = ["E1", "E2"]
TYPES_EN_2 = ["E2", "E1"]
# décision sur chaque désaccord ; au couple fr 4, une troisième étiquette
DECISIONS = {"fr-4": "E3", "fr-7": "E2", "fr-10": "E3", "en-1": "E1", "en-2": "E1"}


def ecrire_typages(d, t_fr_1=TYPES_FR_1, t_fr_2=TYPES_FR_2, t_en_1=TYPES_EN_1, t_en_2=TYPES_EN_2,
                   decisions=DECISIONS, justification="motif", omis=()):
    cle, a1, a2 = [], {"fr": [], "en": []}, {"fr": [], "en": []}
    for langue, x1, x2 in (("fr", t_fr_1, t_fr_2), ("en", t_en_1, t_en_2)):
        for i, (t1, t2) in enumerate(zip(x1, x2), start=1):
            identifiant = f"{langue}-{i}"
            cle.append(dict(identifiant=identifiant, langue=langue, occurrence=f"o{i}", sens=f"o{i}-{langue}",
                            en_tete_b2="oui", en_tete_b3="non", controle="non"))
            base = {c: "x" for c in COL_TYPAGE}
            base.update(identifiant=identifiant, etiquette_finale="N")
            a1[langue].append(dict(base, etiquette_E1_E2_E3=t1, justification=justification))
            if identifiant not in omis:
                a2[langue].append(dict(base, etiquette_E1_E2_E3=t2, justification="motif"))
    tsv(d / "cle.tsv", COL_CLE, cle)
    for nom, a in (("a1", a1), ("a2", a2)):
        for langue in ("fr", "en"):
            tsv(d / nom / f"typage_{langue}.tsv", COL_TYPAGE, a[langue])
    tsv(d / "decision.tsv", ["identifiant", "etiquette_finale"],
        [{"identifiant": i, "etiquette_finale": e} for i, e in decisions.items()])
    return d


def typage_final(d):
    return lancer("typage-final", "--cle", d / "cle.tsv",
                  "--annotateur-1", d / "a1" / "typage_fr.tsv", d / "a1" / "typage_en.tsv",
                  "--annotateur-2", d / "a2" / "typage_fr.tsv", d / "a2" / "typage_en.tsv",
                  "--decision", d / "decision.tsv", "--sortie", d / "fusion")


def test_typage_accord_brut_et_kappa_par_langue(tmp_path):
    r = typage_final(ecrire_typages(tmp_path))
    assert r.returncode == 0, r.stderr
    rapport = json.loads((tmp_path / "fusion" / "rapport_typage.json").read_text(encoding="utf-8"))["par_langue"]
    fr, en = rapport["fr"], rapport["en"]
    assert fr["couples"] == 10 and en["couples"] == 2
    assert fr["accord_brut"] == pytest.approx(0.7) and fr["kappa"] == pytest.approx(6 / 11)
    assert en["accord_brut"] == 0 and en["kappa"] == pytest.approx(-1)


def test_typage_etiquette_finale_accord_sinon_decision(tmp_path):
    assert typage_final(ecrire_typages(tmp_path)).returncode == 0
    _, lignes = lire(tmp_path / "fusion" / "typage_final.tsv")
    obtenu = {l["identifiant"]: l["typage_final"] for l in lignes}
    attendu = {f"fr-{i}": t for i, t in enumerate(TYPES_FR_1, start=1)}
    attendu.update({f"en-{i}": t for i, t in enumerate(TYPES_EN_1, start=1)})
    attendu.update(DECISIONS)
    assert obtenu == attendu
    assert obtenu["fr-4"] == "E3"


def test_typage_limite_kappa_indefini(tmp_path):
    """Les deux annotateurs ne donnent qu'une même étiquette : accord brut 1, kappa 0/0, sans valeur inventée."""
    d = ecrire_typages(tmp_path, ["E2"] * 3, ["E2"] * 3, ["E1"], ["E1"], decisions={})
    r = typage_final(d)
    assert r.returncode == 0, r.stderr
    rapport = json.loads((d / "fusion" / "rapport_typage.json").read_text(encoding="utf-8"))["par_langue"]
    assert rapport["fr"]["accord_brut"] == 1 and rapport["fr"]["kappa"] is None


@pytest.mark.parametrize("variante", [
    dict(decisions={k: v for k, v in DECISIONS.items() if k != "fr-7"}),            # désaccord sans décision
    dict(decisions=dict(DECISIONS, **{"fr-1": "E1"})),                              # décision sans désaccord
    dict(decisions=dict(DECISIONS, **{"fr-99": "E1"})),                             # couple inconnu
    dict(decisions=dict(DECISIONS, **{"fr-4": "E4"})),                              # décision inadmise
    dict(t_fr_1=["E4"] + TYPES_FR_1[1:], decisions=dict(DECISIONS, **{"fr-1": "E1"})),  # typage inadmis
    dict(justification=""),                                                         # § 5 : justification d'une ligne
    dict(omis={"fr-2"}),                                                            # couple non typé
], ids=["desaccord_sans_decision", "decision_sans_desaccord", "identifiant_inconnu", "decision_e4", "typage_e4",
        "sans_justification", "couple_non_type"])
def test_typage_erreurs(tmp_path, variante):
    r = typage_final(ecrire_typages(tmp_path, **variante))
    assert r.returncode != 0
    assert not (tmp_path / "fusion" / "typage_final.tsv").exists()


# =====================================================================================================================
# § 1 et § 5 : la répartition E1/E2/E3 et la règle E2+E3 < 30 %
# =====================================================================================================================

def jeu_typage():
    """10 occurrences : B2 en tête sur le sens 1 (N). B3 en tête sur le sens 2 (N) pour les 4 premières, le sens 1 sinon."""
    occs = []
    for i in range(10):
        n1, n2 = (20, 10) if i < 4 else (10, 20)
        occs.append(Occ(f"t{i}", "fr", f"Cas ⟦typé⟧ numéro {i}.",
                        [Sens("N", noeud=n1, rang=1), Sens("N", noeud=n2, rang=2), Sens("A", noeud=30)]))
    return occs


def chaine_typage(dossier, types_sens_1, type_sens_2):
    """Feuilles par l'outil, remplies d'après la clé (les deux annotateurs d'accord), fusion, mesure."""
    f = feuilles(dossier, jeu_typage())
    types = {c["identifiant"]: (types_sens_1[int(c["occurrence"][1:])] if c["sens"].endswith("-1") else type_sens_2)
             for c in f["cle"]}
    for nom in ("a1", "a2"):
        for langue in ("fr", "en"):
            lignes = [dict(f["lignes"][c["identifiant"]], etiquette_E1_E2_E3=types[c["identifiant"]],
                           justification="motif") for c in f["cle"] if c["langue"] == langue]
            tsv(dossier / nom / f"typage_{langue}.tsv", f["entetes"][langue], lignes)
    tsv(dossier / "decision.tsv", ["identifiant", "etiquette_finale"], [])
    reussir("typage-final", "--cle", dossier / "typ" / "cle" / "typage_cle.tsv",
            "--annotateur-1", dossier / "a1" / "typage_fr.tsv", dossier / "a1" / "typage_en.tsv",
            "--annotateur-2", dossier / "a2" / "typage_fr.tsv", dossier / "a2" / "typage_en.tsv",
            "--decision", dossier / "decision.tsv", "--sortie", dossier / "fusion")
    r = mesurer(dossier / "mesure", f["reference"], f["classements"],
                "--typage", dossier / "fusion" / "typage_final.tsv", "--cle", dossier / "typ" / "cle" / "typage_cle.tsv")
    return f, r


@pytest.mark.parametrize("types_1,sous_le_seuil", [
    (["E1"] * 7 + ["E2"] * 2 + ["E3"], False),       # limite : exactement 30 %, pas « < 30 % »
    (["E1"] * 8 + ["E2", "E3"], True),               # 20 %
    (["E2"] * 5 + ["E3"] * 5, False),
    (["E1"] * 10, True),
], ids=["trente_pour_cent", "vingt_pour_cent", "cent_pour_cent", "zero_pour_cent"])
def test_repartition_et_regle_des_trente_pour_cent(tmp_path, types_1, sous_le_seuil):
    _, r = chaine_typage(tmp_path, types_1, "E3")
    b2 = r["typage"]["B2"]
    for portee in ("ensemble", "fr"):
        assert b2[portee]["couples"] == 10
        assert b2[portee]["effectifs"] == {t: types_1.count(t) for t in ("E1", "E2", "E3")}
        assert Fraction(b2[portee]["parts"]["E2+E3"]["exact"]) == F(10 - types_1.count("E1"), 10)
        assert b2[portee]["e2_e3_sous_30_pour_cent"] is sous_le_seuil
    assert b2["en"] == {"couples": 0}


def test_repartition_b3_distincte_et_controle(tmp_path):
    types_1 = ["E1", "E1", "E1", "E1", "E2", "E2", "E1", "E1", "E1", "E1"]
    f, r = chaine_typage(tmp_path, types_1, "E3")
    # B3 : sens 2 (E3) pour t0..t3, sens 1 pour t4..t9 (E2 E2 E1 E1 E1 E1)
    b3 = r["typage"]["B3"]["ensemble"]
    assert b3["effectifs"] == {"E1": 4, "E2": 2, "E3": 4}
    assert r["typage"]["B2"]["ensemble"]["effectifs"] == {"E1": 8, "E2": 2, "E3": 0}
    # contrôle : 6 autres couples N (sens 2 de t4..t9), 20 % : un seul
    controle = r["typage"]["controle"]["ensemble"]
    assert controle["couples"] == 1 and controle["effectifs"] == {"E1": 0, "E2": 0, "E3": 1}


def test_sans_typage_pas_de_regle(principal):
    assert principal["resultats"]["typage"] is None


def test_typage_sans_cle_ou_cle_etrangere_refuse(tmp_path):
    f, _ = chaine_typage(tmp_path / "a", ["E1"] * 10, "E3")
    a = tmp_path / "a"
    base = ["mesurer", "--reference", f["reference"], "--classements", f["classements"], "--sortie", tmp_path / "m"]
    assert lancer(*base, "--typage", a / "fusion" / "typage_final.tsv").returncode != 0
    # une clé qui ne correspond pas à la sélection (un couple en tête déclaré de contrôle)
    entetes, cle = lire(a / "typ" / "cle" / "typage_cle.tsv")
    cle[0] = dict(cle[0], controle="oui" if cle[0]["controle"] == "non" else "non")
    mauvaise = tsv(tmp_path / "cle_fausse.tsv", entetes, cle)
    r = lancer(*base, "--typage", a / "fusion" / "typage_final.tsv", "--cle", mauvaise)
    assert r.returncode != 0
    assert not (tmp_path / "m" / "resultats.json").exists()


# =====================================================================================================================
# § 6 : la chaîne classer_pilote -> évaluateur (formats compatibles)
# =====================================================================================================================

@pytest.mark.skipif(shutil.which("swipl") is None, reason="swipl absent")
def test_chaine_classer_pilote_puis_mesurer(tmp_path):
    """Base d'index jouet (§ 7.7 de POLITIQUE_PREFERENCE.md), classement par l'outil Prolog, mesure par l'évaluateur."""
    occs = jeu_principal()
    base = tmp_path / "base"
    base.mkdir()
    # un lemme par occurrence, en minuscules (l'index porte le mot sous la forme du constructeur de K, § 7.7)
    lemme = lambda o: (o.lemme + o.id).lower()
    faits = ["rang_sens(%s, %s, %s, %d, %d, %s)." % (o.langue, CODE_CATEGORIE[o.categorie], lemme(o),
                                                      s.noeud, s.rang, "lemme" if o.langue == "en" else "trad(t)")
             for o in occs for _, s in o.paires() if s.rang is not None]
    (base / "rangs_sens.pl").write_text(
        ":- module(rangs_sens, [rang_sens/6, index_rangs/5]).\n:- encoding(utf8).\n"
        "index_rangs(definition(1), parametres([casse(exacte)]), ressources([]), "
        "convention_noeuds(wn30_pos_offset), couverture([])).\n" + "\n".join(faits) + "\n", encoding="utf-8")
    signature = (
        "empreinte_code:racine_du_depot(R), Rel = 'oedipamaas/socle/preference.pl', directory_file_path(R, Rel, F), "
        "empreinte_code:sha256_fichier(F, S), "
        f"empreinte_code:ecrire_empreinte_produit('{base}', rangs_sens, R, [Rel-S], [], [])")
    s = subprocess.run(["swipl", "-g", signature, "-t", "halt", str(RACINE / "oedipamaas/socle/empreinte_code.pl")],
                       capture_output=True, text=True, env={**os.environ, "LANG": "C.UTF-8"})
    assert s.returncode == 0 and (base / "rangs_sens.code.empreinte").exists(), s.stderr
    cle = tsv(tmp_path / "cle.tsv", ["occurrence", "sens", "langue", "cat", "lemme", "noeud_k", "fondement"],
              [{"occurrence": o.id, "sens": sid, "langue": o.langue, "cat": CODE_CATEGORIE[o.categorie],
                "lemme": lemme(o), "noeud_k": s.noeud, "fondement": "attestee" if s.fond == 0 else "postulat"}
               for o in occs for sid, s in o.paires()])
    sortie = tmp_path / "classements" / "classements.tsv"
    c = subprocess.run(["swipl", str(CLASSEUR), f"--base={base}", f"--sortie={sortie}", str(cle)],
                       capture_output=True, text=True, env={**os.environ, "LANG": "C.UTF-8"})
    assert c.returncode == 0, c.stderr
    _, produites = lire(sortie)
    assert {(l["sens"], l["cle_b2"], l["rang_b2"], l["rang_b2f"], l["rang_b3"]) for l in produites} == {
        (l["sens"], l["cle_b2"], str(l["rang_b2"]), str(l["rang_b2f"]), str(l["rang_b3"]))
        for l in lignes_classements(occs)}
    ecrire_campagne(tmp_path, occs)
    reussir("reference", "--campagne", tmp_path / "annotations", tmp_path / "arbitrage", "--sortie", tmp_path / "ref")
    r = mesurer(tmp_path / "mesure", tmp_path / "ref" / "reference_dev.tsv", sortie)
    g = groupes_de(r, "fr")[("ensemble", "ensemble")]
    for politique, attendu in ATTENDU_FR[("ensemble", "ensemble")].items():
        assert quadruplet(g, politique) == attendu, politique
