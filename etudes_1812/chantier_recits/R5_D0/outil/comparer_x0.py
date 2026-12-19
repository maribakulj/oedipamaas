#!/usr/bin/env python3
"""X0-titre : outil de mesure déterministe des critères K1 à K6 (PROTOCOLE_X0_TITRE.md, amendements A1, A2, A3).

Spécification (figée, non modifiée) : /home/user/donnees/etudes/chantier_recits/R5_D0/PROTOCOLE_X0_TITRE.md.
Cet outil ne lance pas le moteur et ne modifie aucune donnée : il lit les sorties de ``executer.py`` (resultats.jsonl,
documents.jsonl, brut/, graphes/, manifeste.json), compare « avant » (16e54e6) et « après » (D0), et écrit deux rapports :
un JSON (détail ligne par ligne) et un Markdown court (une ligne par critère, un verdict).

Langage : Python, comme les autres outils de mesure du chantier (docs/ARCHITECTURE_LANGAGES.md, § 5 : mesure indépendante du
moteur, expérimentation) ; bibliothèque standard seule. Lancer avec ``python3 -I``.

Verdicts : ``atteint``, ``non atteint``, ``non évaluable`` (avec sa raison). Un dossier « après » absent ou inachevé donne
toujours ``non évaluable``, jamais un succès. Un écart déjà établi sur les données disponibles donne ``non atteint`` même si
d'autres dossiers manquent (le rejet ne se défait pas), et le rapport le dit.

Définitions (les mots du protocole sont repris tels quels, les choix de lecture sont notés « LECTURE ») :

SORTIE DE FIGURE (protocole, « Critères ») : pour un document, (a) l'ensemble des codes et le statut de chacun
(``codes[].notation``, ``codes[].satisfaction.statut``), (b) les preuves de chaque code (``satisfaction.preuves[]``, chaque preuve
comparée en entier, sous sa forme canonique), (c) l'empreinte du graphe (``graphes/…`` : champ ``empreinte``), (d) ``complet``,
et la cause et la phase de l'interruption (``interruption.cause``, ``interruption.phase``). Les champs ``declarations`` et ``figure``
n'en font pas partie (protocole 1.4). LECTURE : j'ajoute à (d) ``complet_diagnostic`` et ``interruption_diagnostique.cause`` (la
complétude des conditions nécessaires, protocole de sortie 1.3), mais pas le compteur ``necessaires_interrompues`` (dépend du temps).
Les autres champs d'un code (compilation, exploitabilité, qualification, usage...) et ``ecartes`` sont comparés et publiés comme
écarts « hors définition » : ils ne rejettent pas à eux seuls, ils sont signalés.

DOCUMENT INTERROMPU (amendement A1) : ``complet`` faux, ou ``complet_diagnostic`` faux, ou ``interruption`` non nulle, ou
``interruption_diagnostique`` non nulle. La phase est ``interruption.phase`` (ex. verification) ou « diagnostique » quand seules les
conditions nécessaires ont été interrompues. Un couple est interrompu si l'un OU l'autre document l'est.

« APPUYÉE SUR UN MOT DU TITRE » (K4), à partir du format des preuves et des graphes :
  * Le graphe (graphes/…) porte des faits ``modalite(noeud, valeur)``. Sous 16e54e6, tout nœud issu de la zone du titre
    (``fin_titre`` > 0, le titre étant concaténé au texte analysé) a la modalité ``titre`` : c'est l'identification, par le noyau
    lui-même, des nœuds du titre. Nœuds-titre d'un graphe = {n : modalite(n, titre)}.
  * Une preuve cite des nœuds du DOCUMENT : (i) les ``appui(...)`` et les référents du terme de la preuve, (ii) les valeurs de
    ``referents`` (le côté document ; les clés sont les variables ``v(...)`` de la requête Iconclass, retirées), (iii) les nœuds
    cités par ses hypothèses (``sens_suppose(e_.,mot,sens)``). Un identifiant de passage ``p_s_t`` ou de jeton ``pn_s_a_b`` se
    résout vers le nœud (entité, événement, relation, propriété) qui le porte dans le graphe. Un identifiant qui ne se résout pas est
    compté et publié.
  * Preuve « appuyée sur un mot du titre » = une preuve dont l'un des nœuds du document est un nœud-titre.
  * Assertion de modalité ``titre`` = fait ``modalite(_, titre)`` du graphe.
  * Assertion « mixte » (diagnostic) = fait du graphe (relation, rôle, propriété, événement, nom, coref) qui cite à la fois un
    nœud-titre et un nœud qui ne l'est pas (ex. sous 16e54e6 : la relation r_1_10 de fils-prodigue-taverne-F6.en, « Son in tavern »).
  * Indicateur lexical (publié, hors verdict) : preuve dont le mot d'appui (``chemin(mot,…)``) partage un mot de 4 lettres ou plus
    avec le titre du document ; avec le même décompte sur le document C1 correspondant (témoin sans titre).
Après D0 le titre n'entre plus dans le texte analysé : ``fin_titre`` vaut 0 et aucun nœud n'a la modalité ``titre``. Pour que
« 0 » ne soit pas vide de sens, l'outil publie aussi le même décompte sous 16e54e6, et vérifie que le texte du graphe est la
description seule (``texte_analyse_different`` compte les documents où il ne l'est pas).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import importlib.util
import json
import re
import sys
from collections import Counter
from pathlib import Path

sys.dont_write_bytecode = True

VERSION_OUTIL = "x0-1"
RACINE_DEFAUT = Path("/home/user/donnees/etudes/chantier_recits")
SORTIE_DEFAUT = Path("/home/user/scratch/python-engineer_x0/sortie")
SHA_AVANT = "16e54e63e5e9a9a5ded9e12fd32c8f1044573f44"
SHA_APRES = "e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54"
SHA_ENTREE_PERM = "2bb149ab"
SHA_ENTREE_LANGUE = "3fa17529"
N_LIGNES = 64
MODE = "M0"
# Passages publiés. Amendement A4 : le passage 2 qui fait verdict est « budget_sans_delai » (budget 50 000, délai 3 600 000 ms) ;
# « budget » (délai 30 000 ms) reste publié avec le traitement A1, sans verdict.
PASSAGES = ("complet", "budget", "budget_sans_delai", "contraint")
PASSAGES_VERDICT = ("complet", "budget_sans_delai")
REGLAGES_ATTENDUS = {"complet": {"budget": 300000, "delai_ms": 30000}, "budget": {"budget": 50000, "delai_ms": 30000},
                     "budget_sans_delai": {"budget": 50000, "delai_ms": 3600000}, "contraint": {"budget": 50000, "delai_ms": 5000}}
CONFIGS_K1 = (("C2", "principal"), ("C2-perm", "perm"), ("C2-langue", "langue"))

# Champs exclus de K3 : ceux que nomme le protocole (durées ; amendements A2 et A3), et aucun autre.
CHAMPS_EXCLUS_K3 = (("couts_ms",), ("protocole",), ("versions", "regles"), ("versions", "base"))

# Catégories d'écart. « Définition » : celles de la sortie de figure du protocole (+ le graphe, voir plus haut).
CAT_DEFINITION = {"document", "code_seul", "statut", "preuves", "empreinte", "graphe_absent", "complet", "complet_diagnostic",
                  "cause", "phase", "cause_diagnostique", "assertion_mixte", "erreur"}
CAT_HORS_DEFINITION = {"code_champ", "ecartes", "empreinte_preuves"}
# Contrôle « avant » : les écarts de fond (le contenu de la sortie) et de forme (ce qui change parce que le titre est dans le texte).
CAT_FOND = {"document", "code_seul", "statut", "complet", "complet_diagnostic", "cause", "phase", "cause_diagnostique",
            "assertion_mixte", "erreur"}
ECARTS_CONNUS_AVANT = {("fils-prodigue-taverne-F6.en", "r_1_10"), ("mort-harold-F7.fr", "34F"), ("mort-harold-F7.fr", "41A1")}

PLAFOND_FEUILLES = 40       # nombre de feuilles de différence gardées par document (K3, K6) ; le compte total est exact
RX_ID = re.compile(r"\b(?:n_e|pn|p|e|v|q|r)_\d+_\d+(?:_\d+)?\b")
RX_VAR_REQUETE = re.compile(r"\bv\(\s*[A-Za-z_0-9]+\s*\)")
# Prolog écrit un atome sans guillemets quand il commence par une lettre minuscule (graphe(ed39…)) et avec guillemets quand il commence
# par un chiffre (graphe('5549…')) : les deux formes existent dans les sorties réelles.
RX_GRAPHE = re.compile(r"graphe\('?([0-9a-f]{8,})'?\)")
RX_CHEMIN = re.compile(r"chemin\(([^,\[\]()]+?),\[")
ABSENT = "<absent>"


class Indisponible(Exception):
    """Une donnée requise manque ou n'est pas utilisable : le critère concerné est « non évaluable » (jamais un succès)."""


# ---------------------------------------------------------------------------------------------------------------------
# Lecture des dossiers d'exécution (format de executer.py, version r3-1)
# ---------------------------------------------------------------------------------------------------------------------
def lire_jsonl(chemin: Path) -> list[dict]:
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def sha256_fichier(chemin: Path) -> str:
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


class Dossier:
    """Un dossier de sortie de executer.py, M0 seulement. ``sha_code`` et ``prefixe_entree`` (facultatifs) contrôlent la provenance
    d'après manifeste.json : un écart rend le dossier inutilisable (« non évaluable »), pas ignorable."""

    def __init__(self, chemin, *, sha_code: str | None = None, prefixe_entree: str | None = None, nom: str = "",
                 reglages_attendus: dict | None = None, graphes_verdict: str | None = None):
        self.chemin = Path(chemin) if chemin else None
        self.sha_code, self.prefixe_entree, self.reglages_attendus = sha_code, prefixe_entree, reglages_attendus
        # A5 : sous D0, les graphes qui font verdict (K1, K4) sont dans <dossier>/<graphes_verdict>/M0/<C>.jsonl (lire_graphe_d0.pl) ;
        # ``graphes/`` (lire_graphe.pl r3-1) n'est alors qu'un constat. Côté « avant », graphes_verdict est None : on garde graphes/.
        self.graphes_verdict = graphes_verdict
        self.nom = nom or (self.chemin.name if self.chemin else "?")
        self._etat = None
        self._manifeste = None
        self._docs: dict[str, dict] = {}

    # -- état -------------------------------------------------------------------------------------------------------
    def etat(self) -> tuple[bool, str | None]:
        if self._etat is None:
            self._etat = self._calculer_etat()
        return self._etat

    def _calculer_etat(self):
        if self.chemin is None:
            return False, f"{self.nom} : dossier non prévu"
        if not self.chemin.is_dir():
            return False, f"{self.nom} : dossier absent ({self.chemin})"
        manquants = [n for n in ("manifeste.json", "resultats.jsonl") if not (self.chemin / n).is_file()]
        if manquants:
            partiels = sorted(p.name for p in (self.chemin / "brut" / MODE).glob("*.partiel")) if (self.chemin / "brut" / MODE).is_dir() else []
            return False, (f"{self.nom} : exécution non terminée ({', '.join(manquants)} absent"
                           + (f" ; sorties partielles : {', '.join(partiels)}" if partiels else "") + ")")
        try:
            self._manifeste = json.loads((self.chemin / "manifeste.json").read_text(encoding="utf-8"))
        except (OSError, ValueError) as e:
            return False, f"{self.nom} : manifeste illisible ({e})"
        m = self._manifeste
        if MODE not in ((m.get("options") or {}).get("modes") or []):
            return False, f"{self.nom} : le mode {MODE} n'a pas été exécuté"
        sha = (m.get("code") or {}).get("sha")
        if self.sha_code and sha != self.sha_code:
            return False, f"{self.nom} : code mesuré {sha}, attendu {self.sha_code}"
        sha_e = ((m.get("entree") or {}).get("sha256") or "")
        if self.prefixe_entree and not sha_e.startswith(self.prefixe_entree):
            return False, f"{self.nom} : entrée sha256 {sha_e[:8]}…, attendue {self.prefixe_entree}…"
        if self.reglages_attendus:
            regl = m.get("reglages_effectifs") or {}
            ecart = {k: (regl.get(k), v) for k, v in self.reglages_attendus.items() if regl.get(k) != v}
            if ecart:
                return False, f"{self.nom} : réglages effectifs inattendus pour ce passage (observé, attendu) : {ecart}"
        return True, None

    def exiger(self):
        ok, raison = self.etat()
        if not ok:
            raise Indisponible(raison)

    def manifeste(self) -> dict:
        self.exiger()
        return self._manifeste

    def reglages(self) -> dict | None:
        return self.manifeste().get("reglages_effectifs")

    def alertes(self) -> list[str]:
        m = self.manifeste()
        res = [f"{self.nom} : anomalie au manifeste : {a}" for a in (m.get("anomalies") or [])]
        if m.get("code_de_sortie") not in (0, None):
            res.append(f"{self.nom} : code de sortie {m.get('code_de_sortie')}")
        return res

    # -- documents --------------------------------------------------------------------------------------------------
    def configs(self) -> list[str]:
        self.exiger()
        d = self.chemin / "brut" / MODE
        return sorted(p.stem for p in d.glob("C?.jsonl")) if d.is_dir() else []

    def exiger_graphes(self, config: str):
        """K1 et K4 : sous D0, un fichier de graphes de verdict absent rend le critère non évaluable (A5)."""
        self.exiger()
        if self.graphes_verdict and not (self.chemin / self.graphes_verdict / MODE / f"{config}.jsonl").is_file():
            raise Indisponible(f"{self.nom} : {self.graphes_verdict}/{MODE}/{config}.jsonl absent (A5)")

    def docs(self, config: str) -> dict[str, dict]:
        """{ligne_id: {ligne_id, document, statut, brut, graphe, graphe_r3, entree, fidelite_ecart}} pour une configuration (M0).
        ``graphe`` est le graphe de verdict (graphes_verdict sous D0, sinon graphes/) ; ``graphe_r3`` est toujours celui de graphes/.
        ``fidelite_ecart`` (A5, dossiers D0 seulement) : None si l'empreinte du graphe de verdict égale le graphe(H) des preuves de la
        commande (ou s'il n'y a aucune preuve) ; sinon la raison."""
        self.exiger()
        if config in self._docs:
            return self._docs[config]
        f_brut = self.chemin / "brut" / MODE / f"{config}.jsonl"
        if not f_brut.is_file():
            raise Indisponible(f"{self.nom} : configuration {config} absente (brut/{MODE}/{config}.jsonl)")
        brut = {s.get("document"): s for s in lire_jsonl(f_brut)}
        f_gr = self.chemin / "graphes" / MODE / f"{config}.jsonl"
        graphes = {g.get("id"): g for g in lire_jsonl(f_gr)} if f_gr.is_file() else {}
        f_v = self.chemin / self.graphes_verdict / MODE / f"{config}.jsonl" if self.graphes_verdict else None
        graphes_v = ({g.get("id"): g for g in lire_jsonl(f_v)} if f_v.is_file() else None) if f_v else graphes
        f_en = self.chemin / "entrees" / f"{config}.jsonl"
        entrees = {e.get("id"): e for e in lire_jsonl(f_en)} if f_en.is_file() else {}
        res: dict[str, dict] = {}
        for r in lire_jsonl(self.chemin / "resultats.jsonl"):
            if r.get("mode") != MODE or r.get("config") != config:
                continue
            doc = r.get("document")
            gv = (graphes_v or {}).get(doc)
            res[r["ligne_id"]] = {"ligne_id": r["ligne_id"], "document": doc, "statut": r.get("statut"), "brut": brut.get(doc),
                                  "graphe": gv, "graphe_r3": graphes.get(doc), "entree": entrees.get(doc),
                                  "fidelite_ecart": fidelite(brut.get(doc), gv, graphes_v is not None) if self.graphes_verdict else None}
        if not res:
            raise Indisponible(f"{self.nom} : aucun résultat {MODE}/{config} dans resultats.jsonl")
        self._docs[config] = res
        return res


def fidelite(brut: dict | None, g: dict | None, fichier_present: bool) -> str | None:
    """Contrôle de fidélité (A5) : pour un document qui a au moins une preuve, l'empreinte du graphe de verdict doit égaler le graphe(H)
    de ses preuves. Rend None si le contrôle passe ou ne s'applique pas (aucune preuve), sinon la raison de l'écart."""
    hashes = {h for c in (brut or {}).get("codes") or [] for p in (c.get("satisfaction") or {}).get("preuves") or []
              for h in RX_GRAPHE.findall(p.get("terme") or "")}
    nb = sum(len((c.get("satisfaction") or {}).get("preuves") or []) for c in (brut or {}).get("codes") or [])
    if nb == 0:
        return None
    if not fichier_present:
        return "graphes de verdict absents"
    if g is None:
        return "aucun graphe de verdict pour ce document alors qu'il a des preuves"
    if g.get("erreur_graphe") or g.get("erreur_entree"):
        return f"graphe de verdict en erreur ({g.get('erreur_graphe') or g.get('erreur_entree')}) alors qu'il a des preuves"
    if not hashes:
        return "preuves sans graphe(H)"
    if hashes != {g.get("empreinte")}:
        return f"empreinte {g.get('empreinte')} du graphe de verdict, graphe(H) des preuves : {sorted(hashes)}"
    return None


# ---------------------------------------------------------------------------------------------------------------------
# Interruption (amendement A1)
# ---------------------------------------------------------------------------------------------------------------------
def etat_interruption(brut: dict | None) -> dict:
    if not brut:
        return {"interrompu": False, "decisionnelle": False, "diagnostique": False, "cause": None, "phase": None,
                "cause_diagnostique": None, "necessaires_interrompues": None, "par_delai": False}
    intr, diag = brut.get("interruption"), brut.get("interruption_diagnostique")
    decis = brut.get("complet") is False or intr is not None
    diagn = brut.get("complet_diagnostic") is False or diag is not None
    phase = intr.get("phase") if isinstance(intr, dict) else None
    if phase is None and diagn and not decis:
        phase = "diagnostique"
    return {"interrompu": bool(decis or diagn), "decisionnelle": bool(decis), "diagnostique": bool(diagn),
            "cause": intr.get("cause") if isinstance(intr, dict) else None, "phase": phase,
            "cause_diagnostique": diag.get("cause") if isinstance(diag, dict) else None,
            "necessaires_interrompues": diag.get("necessaires_interrompues") if isinstance(diag, dict) else None,
            "par_delai": (isinstance(intr, dict) and intr.get("cause") == "delai") or (isinstance(diag, dict) and diag.get("cause") == "delai")}


def interruption_couple(a: dict, b: dict) -> dict:
    ia, ib = etat_interruption(a.get("brut")), etat_interruption(b.get("brut"))
    phases = sorted({p for p in (ia["phase"], ib["phase"]) if p})
    causes = sorted({c for i in (ia, ib) for c in (i["cause"], i["cause_diagnostique"]) if c})
    return {"interrompu": ia["interrompu"] or ib["interrompu"], "par_delai": ia["par_delai"] or ib["par_delai"],
            "phases": phases, "causes": causes, "a": ia, "b": ib}


def separe(interr: dict, passage: str) -> bool:
    """Le document est-il compté à part (A1, A4) ? Passage 1, passage 2 historique et passage 3 : toute interruption. Passage 2 sans délai :
    seulement l'interruption par délai ; une interruption par le budget (déterministe) reste soumise à l'égalité."""
    return interr["par_delai"] if passage == "budget_sans_delai" else interr["interrompu"]


# ---------------------------------------------------------------------------------------------------------------------
# Graphes : nœuds-titre, assertions de modalité titre, assertions mixtes, résolution des identifiants
# ---------------------------------------------------------------------------------------------------------------------
FAITS_A_NOEUDS = ("relation", "role", "propriete", "evenement", "nom", "entite", "coref")


def analyser_graphe(g: dict | None) -> dict | None:
    """Nœuds, modalités, alias (passage / jeton vers nœud), nœuds-titre, assertions mixtes. None si le graphe est absent ou en erreur."""
    if not g or g.get("erreur_graphe") or g.get("erreur_entree") or not isinstance(g.get("graphe"), list):
        return None
    faits = g["graphe"]
    modalite = {x["a"][0]: x["a"][1] for x in faits if x.get("f") == "modalite"}
    alias: dict[str, str] = {}
    for x in faits:
        f, a = x.get("f"), x.get("a") or []
        try:
            if f == "entite":
                alias[a[2]] = a[0]
            elif f == "nom":
                alias[a[3]] = a[1]
            elif f == "evenement":
                alias[a[2]] = a[0]
            elif f == "relation":
                alias[a[4]] = a[0]
            elif f == "propriete":
                alias[a[3]] = a[0]
        except IndexError:
            continue
    titre = {n for n, v in modalite.items() if v == "titre"}
    mixtes = []
    for x in faits:
        if x.get("f") in FAITS_A_NOEUDS:
            cites = [a for a in (x.get("a") or []) if isinstance(a, str) and a in modalite]
            if any(c in titre for c in cites) and any(c not in titre for c in cites):
                mixtes.append({"element": x["a"][0], "fait": x})
    texte = next((x["a"][0] for x in faits if x.get("f") == "texte" and x.get("a")), None)
    return {"modalite": modalite, "alias": alias, "titre": titre, "mixtes": mixtes, "texte": texte,
            "n_modalite_titre": len(titre), "fin_titre": g.get("fin_titre"), "empreinte": g.get("empreinte")}


def noeuds_de_preuve(p: dict) -> set[str]:
    """Identifiants du côté DOCUMENT cités par une preuve (voir la définition en tête de fichier)."""
    ids = set(RX_ID.findall(RX_VAR_REQUETE.sub("", p.get("terme") or "")))
    ids |= {v for v in (p.get("referents") or {}).values() if isinstance(v, str)}
    for h in p.get("hypotheses") or []:
        ids |= set(RX_ID.findall(RX_VAR_REQUETE.sub("", h.get("contenu") or "")))
    return ids


def preuve_sur_titre(p: dict, ga: dict) -> tuple[bool, list[str]]:
    """(la preuve cite-t-elle un nœud-titre ?, identifiants non résolus)."""
    non_resolus, titre = [], False
    for i in noeuds_de_preuve(p):
        n = i if i in ga["modalite"] else ga["alias"].get(i)
        if n is None:
            non_resolus.append(i)
        elif n in ga["titre"]:
            titre = True
    return titre, non_resolus


def mots_du_titre(entree: dict | None) -> set[str]:
    if not entree:
        return set()
    t = entree.get("titre") if entree.get("titre") else (entree.get("texte") if entree.get("genre") == "titre" else None)
    return {m for m in re.findall(r"\w+", (t or "").casefold()) if len(m) >= 4}


def preuves_lexicales(brut: dict | None, mots: set[str]) -> int:
    if not brut or not mots:
        return 0
    n = 0
    for c in brut.get("codes") or []:
        for p in (c.get("satisfaction") or {}).get("preuves") or []:
            for w in RX_CHEMIN.findall(p.get("terme") or ""):
                if mots & set(re.findall(r"\w+", w.casefold())):
                    n += 1
                    break
    return n


# ---------------------------------------------------------------------------------------------------------------------
# Sortie de figure : comparaison de deux documents
# ---------------------------------------------------------------------------------------------------------------------
def canon(o) -> str:
    return json.dumps(o, sort_keys=True, ensure_ascii=False)


def court(v, n: int = 160):
    s = v if isinstance(v, str) else json.dumps(v, ensure_ascii=False, sort_keys=True)
    return s if len(s) <= n else s[:n] + "…"


def _diff(cat, element, detail, a=None, b=None) -> dict:
    d = {"categorie": cat, "element": element, "detail": detail}
    if a is not None or b is not None:
        d["a"], d["b"] = court(a), court(b)
    return d


def indexer_codes(brut: dict) -> dict[str, dict]:
    res: dict[str, dict] = {}
    for i, c in enumerate(brut.get("codes") or []):
        n = c.get("notation")
        k = n if n not in res else f"{n}#{i}"
        res[k] = c
    return res


def comparer_figure(a: dict, b: dict, nom_a: str = "C1", nom_b: str = "C2", cle_graphe: str = "graphe", avec_graphe: bool = True) -> list[dict]:
    """Écarts de sortie de figure entre deux documents (formes de ``Dossier.docs``). ``a`` est la référence."""
    ba, bb = a.get("brut"), b.get("brut")
    if ba is None or bb is None:
        return [_diff("document", None, f"sortie absente ou non construite (statut {nom_a} : {a.get('statut')}, {nom_b} : {b.get('statut')})")]
    d: list[dict] = []
    if canon(ba.get("erreur")) != canon(bb.get("erreur")):
        d.append(_diff("erreur", None, "erreur de traitement différente", ba.get("erreur"), bb.get("erreur")))
    ca, cb = indexer_codes(ba), indexer_codes(bb)
    for n in sorted(set(ca) | set(cb), key=str):
        if n not in cb or n not in ca:
            cote, c = (nom_a, ca[n]) if n in ca else (nom_b, cb[n])
            d.append(_diff("code_seul", n, f"code {n} présent côté {cote} seulement (statut {(c.get('satisfaction') or {}).get('statut')})"))
            continue
        sa, sb = ca[n].get("satisfaction") or {}, cb[n].get("satisfaction") or {}
        if sa.get("statut") != sb.get("statut"):
            d.append(_diff("statut", n, f"code {n} : statut {sa.get('statut')} ({nom_a}) contre {sb.get('statut')} ({nom_b})",
                           sa.get("statut"), sb.get("statut")))
        pa, pb = Counter(canon(p) for p in sa.get("preuves") or []), Counter(canon(p) for p in sb.get("preuves") or [])
        if pa != pb:
            seul_a, seul_b = sum((pa - pb).values()), sum((pb - pa).values())
            d.append(_diff("preuves", n, f"code {n} : {seul_a} preuve(s) {nom_a} seulement, {seul_b} preuve(s) {nom_b} seulement "
                                         f"({sum(pa.values())} contre {sum(pb.values())})"))
        autres_a = {k: v for k, v in ca[n].items() if k != "satisfaction"}
        autres_b = {k: v for k, v in cb[n].items() if k != "satisfaction"}
        autres_a.update({"satisfaction." + k: v for k, v in sa.items() if k not in ("statut", "preuves")})
        autres_b.update({"satisfaction." + k: v for k, v in sb.items() if k not in ("statut", "preuves")})
        champs = sorted(k for k in set(autres_a) | set(autres_b) if canon(autres_a.get(k, ABSENT)) != canon(autres_b.get(k, ABSENT)))
        if champs:
            d.append(_diff("code_champ", n, f"code {n} : champ(s) différent(s) : {', '.join(champs)}"))
    # complétude, cause, phase
    ia, ib = etat_interruption(ba), etat_interruption(bb)
    for cat, va, vb in (("complet", ba.get("complet"), bb.get("complet")),
                        ("complet_diagnostic", ba.get("complet_diagnostic"), bb.get("complet_diagnostic")),
                        ("cause", ia["cause"], ib["cause"]), ("phase", ia["phase"], ib["phase"]),
                        ("cause_diagnostique", ia["cause_diagnostique"], ib["cause_diagnostique"])):
        if va != vb:
            d.append(_diff(cat, None, f"{cat} : {va!r} ({nom_a}) contre {vb!r} ({nom_b})", va, vb))
    if canon(ba.get("ecartes")) != canon(bb.get("ecartes")):
        d.append(_diff("ecartes", None, "liste « ecartes » différente", ba.get("ecartes"), bb.get("ecartes")))
    # empreintes de graphe citées par les preuves (graphe('H') du terme) : diagnostic, publié hors définition. Elles viennent du moteur
    # lui-même, alors que `empreinte` vient de lire_graphe.pl (outil de lecture séparé).
    ha = sorted({h for c in ca.values() for p in (c.get("satisfaction") or {}).get("preuves") or [] for h in RX_GRAPHE.findall(p.get("terme") or "")})
    hb = sorted({h for c in cb.values() for p in (c.get("satisfaction") or {}).get("preuves") or [] for h in RX_GRAPHE.findall(p.get("terme") or "")})
    if ha != hb:
        d.append(_diff("empreinte_preuves", None, f"empreintes de graphe citées par les preuves : {ha} ({nom_a}) contre {hb} ({nom_b})", ha, hb))
    # graphe : empreinte, assertions mixtes
    ga, gb = analyser_graphe(a.get(cle_graphe)), analyser_graphe(b.get(cle_graphe))
    if not avec_graphe or (ga is None and gb is None):
        pass
    elif ga is None or gb is None:
        d.append(_diff("graphe_absent", None, f"graphe lisible d'un seul côté ({nom_a} : {ga is not None}, {nom_b} : {gb is not None})"))
    else:
        if ga["empreinte"] != gb["empreinte"]:
            d.append(_diff("empreinte", None, f"empreinte du graphe : {ga['empreinte']} ({nom_a}) contre {gb['empreinte']} ({nom_b})",
                           ga["empreinte"], gb["empreinte"]))
        for cote, g in ((nom_a, ga), (nom_b, gb)):
            for m in g["mixtes"]:
                d.append(_diff("assertion_mixte", m["element"],
                               f"côté {cote} : assertion {m['element']} qui cite un nœud du titre et un nœud hors titre : "
                               f"{json.dumps(m['fait'], ensure_ascii=False)}"))
    return d


# ---------------------------------------------------------------------------------------------------------------------
# K1 et K4 (écarts à C1) : une exécution = un passage
# ---------------------------------------------------------------------------------------------------------------------
def k1_passage(principal: Dossier, autres: dict[str, Dossier], passage: str = "complet", cle_graphe: str = "graphe") -> dict:
    """C2, C2-perm, C2-langue contre C1 de la même exécution (le dossier principal). Rend {configuration: résultat}."""
    res: dict[str, dict] = {}
    verdict = cle_graphe == "graphe"       # sinon : constat sur les sorties r3-1 (graphes/), sans contrôle de fidélité ni verdict
    try:
        if verdict:
            principal.exiger_graphes("C1")
        ref = principal.docs("C1")
    except Indisponible as e:
        return {nom: {"evaluable": False, "raison": str(e)} for nom, _ in CONFIGS_K1}
    for nom, role in CONFIGS_K1:
        dos = principal if role == "principal" else autres.get(role)
        if dos is None:
            res[nom] = {"evaluable": False, "raison": f"dossier {role} non prévu"}
            continue
        try:
            if verdict:
                dos.exiger_graphes("C2")
            cmp_ = dos.docs("C2")
        except Indisponible as e:
            res[nom] = {"evaluable": False, "raison": str(e)}
            continue
        lignes_ecarts, interrompus, ecarts, non_evaluables = [], [], [], []
        for lid in sorted(set(ref) | set(cmp_)):
            a, b = ref.get(lid), cmp_.get(lid)
            if a is None or b is None:
                diffs = [_diff("document", None, f"ligne absente d'un côté (C1 : {a is not None}, {nom} : {b is not None})")]
                interr = {"interrompu": False, "par_delai": False, "phases": [], "causes": []}
            else:
                raisons = [f"{cote} : {x['fidelite_ecart']}" for cote, x in (("C1", a), (nom, b)) if verdict and x.get("fidelite_ecart")]
                if raisons:        # A5 : écart de fidélité => ce document n'est pas évaluable pour ce qui dépend du graphe ; publié
                    non_evaluables.append({"ligne": lid, "raisons": raisons})
                diffs = comparer_figure(a, b, "C1", nom, cle_graphe, avec_graphe=not raisons)
                interr = interruption_couple(a, b)
            if interr["interrompu"]:
                interrompus.append({"ligne": lid, "phases": interr["phases"], "causes": interr["causes"],
                                    "interruption_C1": {k: interr["a"][k] for k in ("decisionnelle", "diagnostique", "cause", "phase", "cause_diagnostique", "necessaires_interrompues")},
                                    f"interruption_{nom}": {k: interr["b"][k] for k in ("decisionnelle", "diagnostique", "cause", "phase", "cause_diagnostique", "necessaires_interrompues")},
                                    "n_ecarts": len(diffs)})
            for x in diffs:
                ecarts.append({"ligne": lid, "configuration": nom, "interrompu": interr["interrompu"], "interrompu_delai": interr["par_delai"],
                               "separe": separe(interr, passage), "phase_interruption": interr["phases"], "causes_interruption": interr["causes"], **x})
            if diffs:
                lignes_ecarts.append(lid)
        par_cat = Counter(e["categorie"] for e in ecarts)
        # Les comptes sont exacts ; la liste gardée ne tronque (25 par ligne et catégorie) que les catégories « de forme » (preuves,
        # champs d'un code, ecartes), qui se chiffrent par dizaines de milliers sous 16e54e6. Les écarts de fond ne sont jamais tronqués.
        vus, gardes = Counter(), []
        for e in ecarts:
            if e["categorie"] in CAT_FOND:
                gardes.append(e)
            else:
                vus[(e["ligne"], e["categorie"])] += 1
                if vus[(e["ligne"], e["categorie"])] <= 25:
                    gardes.append(e)
        res[nom] = {"evaluable": True, "n_lignes": len(set(ref) | set(cmp_)), "dossier": str(dos.chemin), "n_interrompus": len(interrompus),
                    "interrompus": interrompus, "non_evaluables": non_evaluables, "n_non_evaluables": len(non_evaluables), "ecarts": gardes, "ecarts_tronques": len(ecarts) - len(gardes), "n_ecarts": len(ecarts),
                    "n_ecarts_non_interrompus": sum(1 for e in ecarts if not e["interrompu"]),
                    "n_ecarts_interrompus": sum(1 for e in ecarts if e["interrompu"]),
                    "n_lignes_avec_ecart": len(lignes_ecarts),
                    "n_lignes_avec_ecart_non_interrompues": len({e["ligne"] for e in ecarts if not e["interrompu"]}),
                    "par_categorie": dict(sorted(par_cat.items())),
                    "lignes_par_categorie": {c: len({e["ligne"] for e in ecarts if e["categorie"] == c}) for c in sorted(par_cat)},
                    "n_ecarts_definition": sum(1 for e in ecarts if e["categorie"] in CAT_DEFINITION),
                    "n_ecarts_definition_rejetant": sum(1 for e in ecarts if e["categorie"] in CAT_DEFINITION and not e["separe"]),
                    "n_ecarts_hors_definition": sum(1 for e in ecarts if e["categorie"] in CAT_HORS_DEFINITION),
                    "lignes_rejetant": sorted({e["ligne"] for e in ecarts if e["categorie"] in CAT_DEFINITION and not e["separe"]}),
                    "n_interrompus_delai": sum(1 for i in interrompus if "delai" in i["causes"])}
    return res


def rejets_k1(r: dict) -> tuple[int, list[str]]:
    """Les écarts qui rejettent (A1, A4) : ceux des documents non séparés (voir ``separe``), catégories de la définition.
    Rend (nombre d'écarts, lignes concernées)."""
    return r["n_ecarts_definition_rejetant"], r["lignes_rejetant"]


def verdict_k1(k1_apres: dict) -> dict:
    manquants, n_rejets, lignes, hors, interrompus_p2, non_ev = [], 0, set(), 0, 0, []
    for passage in PASSAGES_VERDICT:
        for nom, _ in CONFIGS_K1:
            r = (k1_apres.get(passage) or {}).get(nom)
            if r is None or not r.get("evaluable"):
                manquants.append((r or {}).get("raison", f"{passage}/{nom} non calculé"))
                continue
            n, ls = rejets_k1(r)
            n_rejets += n
            lignes |= {(passage, nom, l) for l in ls}
            hors += r["n_ecarts_hors_definition"]
            non_ev += [f"{passage}/{nom}/{x['ligne']}" for x in r["non_evaluables"]]
            if passage == "budget_sans_delai":
                interrompus_p2 += r["n_interrompus"] - r["n_interrompus_delai"]
    manquants = list(dict.fromkeys(manquants))          # une raison par dossier, sans répétition
    note = (f" ; {hors} écart(s) hors définition (champs d'un code, ecartes) publiés, à arbitrer" if hors else "")
    if interrompus_p2:
        note += f" ; passage 2 sans délai : {interrompus_p2} couple(s) interrompu(s) par le budget, soumis à l'égalité (A4)"
    if non_ev:
        note += f" ; {len(non_ev)} document(s) non évaluable(s) (écart de fidélité des graphes D0, A5) : {', '.join(non_ev[:5])}{'…' if len(non_ev) > 5 else ''}"
        manquants.append(f"{len(non_ev)} document(s) sans fidélité des graphes D0")
    if n_rejets:
        return {"verdict": "non atteint", "raison": f"{n_rejets} écart(s) sur {len(lignes)} (passage, configuration, ligne)"
                + (" ; données incomplètes : " + "; ".join(manquants) if manquants else "") + note, "n_rejets": n_rejets}
    if manquants:
        return {"verdict": "non évaluable", "raison": "; ".join(manquants), "n_rejets": 0}
    return {"verdict": "atteint", "raison": "0 écart en passage 1 (hors interrompus) et en passage 2 sans délai (hors interrompus par délai)" + note, "n_rejets": 0}


def controle_avant(k1_avant_complet: dict) -> dict:
    """Critère d'acceptation : K1 appliqué aux seules sorties « avant », passage 1, C2 contre C1."""
    r = k1_avant_complet.get("C2")
    if not r or not r.get("evaluable"):
        return {"evaluable": False, "raison": (r or {}).get("raison", "non calculé")}
    fond = [e for e in r["ecarts"] if e["categorie"] in CAT_FOND]      # jamais tronqués
    trouves = {(e["ligne"], e["element"]) for e in fond}
    forme = {c: n for c, n in r["par_categorie"].items() if c not in CAT_FOND}
    lignes_forme = {c: n for c, n in r["lignes_par_categorie"].items() if c not in CAT_FOND}
    return {"evaluable": True, "attendus": sorted(ECARTS_CONNUS_AVANT), "trouves_de_fond": sorted(trouves, key=str),
            "manquants": sorted(ECARTS_CONNUS_AVANT - trouves), "en_trop": sorted(trouves - ECARTS_CONNUS_AVANT, key=str),
            "conforme": trouves == ECARTS_CONNUS_AVANT,
            "de_fond": [{k: e[k] for k in ("ligne", "categorie", "element", "detail", "interrompu", "phase_interruption")} for e in fond],
            "de_forme_par_categorie": dict(forme), "de_forme_lignes_par_categorie": lignes_forme,
            "n_interrompus": r["n_interrompus"], "interrompus": [(i["ligne"], i["phases"]) for i in r["interrompus"]]}


# ---------------------------------------------------------------------------------------------------------------------
# K2
# ---------------------------------------------------------------------------------------------------------------------
def k2_config(dos: Dossier, config: str, n_attendu: int) -> dict:
    try:
        docs = dos.docs(config)
    except Indisponible as e:
        return {"evaluable": False, "raison": str(e)}
    n_codes, complets, figures, details, non_exec = 0, 0, Counter(), [], []
    for lid in sorted(docs):
        d = docs[lid]
        b = d["brut"]
        if b is None or d["statut"] != "execute":
            non_exec.append(lid)
            continue
        nc = len(b.get("codes") or [])
        n_codes += nc
        complets += int(b.get("complet") is True)
        figures[str(b.get("figure"))] += 1
        details.append({"ligne": lid, "n_codes": nc, "complet": b.get("complet"), "figure": b.get("figure")})
    ok = (len(docs) == n_attendu and not non_exec and n_codes == 0 and complets == len(details) and figures == Counter({"sans_description": len(details)}))
    return {"evaluable": True, "n_documents": len(docs), "n_non_executes": len(non_exec), "non_executes": non_exec, "n_codes": n_codes,
            "n_documents_avec_code": sum(1 for x in details if x["n_codes"]), "n_complets": complets, "figure": dict(figures),
            "conforme": ok, "details": details}


def k2_passages(principal_par_passage: dict[str, Dossier], n_attendu: int, configs=("C3", "C5")) -> dict:
    return {p: {c: k2_config(principal_par_passage[p], c, n_attendu) for c in configs} for p in PASSAGES if p in principal_par_passage}


def verdict_k2(k2_apres: dict) -> dict:
    manquants, mauvais = [], []
    for passage in PASSAGES_VERDICT:
        for c in ("C3", "C5"):
            r = (k2_apres.get(passage) or {}).get(c)
            if r is None or not r.get("evaluable"):
                manquants.append((r or {}).get("raison", f"{passage}/{c} non calculé"))
            elif not r["conforme"]:
                mauvais.append(f"{passage}/{c} : {r['n_codes']} code(s), {r['n_documents']} doc., complets {r['n_complets']}, figure {r['figure']}"
                               + (f", non exécutés {r['n_non_executes']}" if r["n_non_executes"] else ""))
    manquants = list(dict.fromkeys(manquants))
    if mauvais:
        return {"verdict": "non atteint", "raison": "; ".join(mauvais) + (" ; données incomplètes : " + "; ".join(manquants) if manquants else "")}
    if manquants:
        return {"verdict": "non évaluable", "raison": "; ".join(manquants)}
    return {"verdict": "atteint", "raison": "C3 et C5, passages 1 et 2 : 0 code, tous complets, figure = sans_description"}


# ---------------------------------------------------------------------------------------------------------------------
# K3 et K6 : égalité de la ligne brute avant / après, champ par champ
# ---------------------------------------------------------------------------------------------------------------------
def retirer_exclus(brut: dict) -> dict:
    o = copy.deepcopy(brut)
    for chemin in CHAMPS_EXCLUS_K3:
        cur = o
        for k in chemin[:-1]:
            cur = cur.get(k) if isinstance(cur, dict) else None
        if isinstance(cur, dict):
            cur.pop(chemin[-1], None)
    return o


def _feuille(sortie: list, compteur: list, chemin: str, va, vb):
    compteur[0] += 1
    if len(sortie) < PLAFOND_FEUILLES:
        sortie.append({"chemin": chemin, "avant": court(va), "apres": court(vb)})


def diff_profond(a, b, chemin: str, sortie: list, compteur: list):
    """Différences feuille à feuille ; deux valeurs de types JSON différents (1 et 1.0, 1 et vrai) diffèrent."""
    if isinstance(a, dict) and isinstance(b, dict):
        for k in a:
            if k not in b:
                _feuille(sortie, compteur, f"{chemin}.{k}" if chemin else k, a[k], ABSENT)
        for k in b:
            if k not in a:
                _feuille(sortie, compteur, f"{chemin}.{k}" if chemin else k, ABSENT, b[k])
        for k in a:
            if k in b:
                diff_profond(a[k], b[k], f"{chemin}.{k}" if chemin else k, sortie, compteur)
    elif isinstance(a, list) and isinstance(b, list):
        if (a and b and all(isinstance(x, dict) and "notation" in x for x in a + b)
                and len({x["notation"] for x in a}) == len(a) and len({x["notation"] for x in b}) == len(b)):
            ia, ib = {x["notation"]: x for x in a}, {x["notation"]: x for x in b}
            for n in sorted(set(ia) | set(ib)):
                if n not in ib:
                    _feuille(sortie, compteur, f"{chemin}[{n}]", "présent", ABSENT)
                elif n not in ia:
                    _feuille(sortie, compteur, f"{chemin}[{n}]", ABSENT, "présent")
                else:
                    diff_profond(ia[n], ib[n], f"{chemin}[{n}]", sortie, compteur)
            if [x["notation"] for x in a if x["notation"] in ib] != [x["notation"] for x in b if x["notation"] in ia]:
                _feuille(sortie, compteur, f"{chemin}(ordre des codes)", "ordre différent", "ordre différent")
            return
        if len(a) != len(b):
            _feuille(sortie, compteur, f"{chemin}(longueur)", len(a), len(b))
        for i, (x, y) in enumerate(zip(a, b)):
            diff_profond(x, y, f"{chemin}[{i}]", sortie, compteur)
    elif a != b or type(a) is not type(b):
        _feuille(sortie, compteur, chemin, a, b)


def comparer_brut(a: dict | None, b: dict | None) -> dict:
    """Égalité de deux lignes brutes hors champs exclus. ``identique`` = même sérialisation (ordre des clés conservé)."""
    if a is None or b is None:
        return {"identique": False, "n_feuilles": 1, "feuilles": [{"chemin": "(ligne)", "avant": court(a), "apres": court(b)}]}
    ra, rb = retirer_exclus(a), retirer_exclus(b)
    sa, sb = json.dumps(ra, ensure_ascii=False), json.dumps(rb, ensure_ascii=False)
    if sa == sb:
        return {"identique": True, "n_feuilles": 0, "feuilles": []}
    feuilles, compteur = [], [0]
    diff_profond(ra, rb, "", feuilles, compteur)
    if compteur[0] == 0:
        _feuille(feuilles, compteur, "(sérialisation : ordre des clés ou forme des nombres)", "-", "-")
    return {"identique": False, "n_feuilles": compteur[0], "feuilles": feuilles}


def _valeur(brut: dict | None, chemin: tuple):
    cur = brut
    for k in chemin:
        cur = cur.get(k) if isinstance(cur, dict) else None
    return cur


def champs_exclus_publies(da: dict, db: dict) -> dict:
    """Valeurs avant et après des champs exclus (protocole : « nommés dans le compte rendu, avec leurs valeurs avant et après »)."""
    res = {}
    for chemin in CHAMPS_EXCLUS_K3:
        nom = ".".join(chemin)
        if nom == "couts_ms":
            continue
        va = sorted({json.dumps(_valeur(d["brut"], chemin), ensure_ascii=False) for d in da.values() if d["brut"]})
        vb = sorted({json.dumps(_valeur(d["brut"], chemin), ensure_ascii=False) for d in db.values() if d["brut"]})
        res[nom] = {"avant": va, "apres": vb}

    def somme(docs):
        s = Counter()
        for d in docs.values():
            for k, v in ((d["brut"] or {}).get("couts_ms") or {}).items():
                s[k] += v if isinstance(v, (int, float)) else 0
        return {k: round(v, 3) for k, v in sorted(s.items())}
    res["couts_ms"] = {"avant_somme_par_phase": somme(da), "apres_somme_par_phase": somme(db),
                       "par_ligne": {lid: {"avant": (da[lid]["brut"] or {}).get("couts_ms"), "apres": ((db.get(lid) or {}).get("brut") or {}).get("couts_ms")}
                                     for lid in sorted(da)}}
    return res


def k3_passage(avant: Dossier, apres: Dossier, config: str, passage: str) -> dict:
    """Passage 1 (« complet ») : les documents interrompus (dans l'une ou l'autre exécution) sont comptés à part (A1). Passage 2 sans délai
    (A4) : seuls les documents interrompus par délai sont à part ; une interruption par le budget reste soumise à l'égalité. Passage 2
    historique (délai 30 000 ms) et passage 3 : toute interruption est à part, sans verdict."""
    try:
        da, db = avant.docs(config), apres.docs(config)
    except Indisponible as e:
        return {"evaluable": False, "raison": str(e)}
    lignes, interrompus, ecarts, identiques = sorted(set(da) | set(db)), [], [], 0
    for lid in lignes:
        a, b = da.get(lid), db.get(lid)
        c = comparer_brut(a["brut"] if a else None, b["brut"] if b else None)
        interr = interruption_couple(a or {}, b or {})
        if interr["interrompu"]:
            interrompus.append({"ligne": lid, "phases": interr["phases"], "causes": interr["causes"], "par_delai": interr["par_delai"],
                                "n_feuilles": c["n_feuilles"]})
        if c["identique"]:
            identiques += 1
        else:
            ecarts.append({"ligne": lid, "interrompu": interr["interrompu"], "separe": separe(interr, passage), "phases": interr["phases"], "causes": interr["causes"],
                           "n_feuilles": c["n_feuilles"], "feuilles": c["feuilles"]})
    rej = [e for e in ecarts if not e["separe"]]
    return {"evaluable": True, "config": config, "passage": passage, "dossier_avant": str(avant.chemin), "dossier_apres": str(apres.chemin),
            "n_lignes": len(lignes), "n_identiques": identiques, "n_interrompus": len(interrompus), "interrompus": interrompus,
            "n_ecarts": len(ecarts), "n_ecarts_rejetant": len(rej),
            "n_ecarts_interrompus": sum(1 for e in ecarts if e["interrompu"]), "ecarts": ecarts,
            "champs_exclus": champs_exclus_publies(da, db),
            "reglages": {"avant": avant.reglages(), "apres": apres.reglages()}}


def verdict_k3(k3: dict) -> dict:
    manquants, rejets = [], []
    for passage in PASSAGES_VERDICT:
        r = k3.get(passage)
        if r is None or not r.get("evaluable"):
            manquants.append((r or {}).get("raison", f"{passage} non calculé"))
        elif r["n_ecarts_rejetant"]:
            rejets.append(f"{passage} : {r['n_ecarts_rejetant']} ligne(s) différente(s)")
    manquants = list(dict.fromkeys(manquants))
    if rejets:
        return {"verdict": "non atteint", "raison": "; ".join(rejets) + (" ; données incomplètes : " + "; ".join(manquants) if manquants else "")}
    if manquants:
        return {"verdict": "non évaluable", "raison": "; ".join(manquants)}
    ints = sum(k3[p]["n_interrompus"] for p in ("complet",))
    return {"verdict": "atteint", "raison": f"C1 identique hors champs exclus, passages 1 et 2 sans délai ({ints} document(s) interrompu(s) du passage 1 comptés à part)"}


# ---------------------------------------------------------------------------------------------------------------------
# K4 : passage 3
# ---------------------------------------------------------------------------------------------------------------------
def k4_dossier(dos: Dossier, configs=None, cle_graphe: str = "graphe") -> dict:
    """Pour chaque configuration du dossier : preuves appuyées sur un mot du titre, assertions de modalité titre, assertions mixtes, etc."""
    try:
        presentes = dos.configs()
    except Indisponible as e:
        return {"evaluable": False, "raison": str(e)}
    res = {}
    for c in (configs or presentes):
        if c not in presentes:
            continue
        try:
            if cle_graphe == "graphe":
                dos.exiger_graphes(c)
            docs = dos.docs(c)
        except Indisponible as e:
            return {"evaluable": False, "raison": str(e)}
        t = Counter()
        lignes_preuves, lignes_modalite, lignes_mixtes, sans_graphe, ids_nr = [], [], [], [], Counter()
        non_evaluables = []
        for lid in sorted(docs):
            d = docs[lid]
            b = d["brut"]
            if b is None:
                t["documents_sans_sortie"] += 1
                continue
            t["documents"] += 1
            if cle_graphe == "graphe" and d.get("fidelite_ecart"):
                non_evaluables.append({"ligne": lid, "raison": d["fidelite_ecart"]})     # A5 : publié, ni compté ni ignoré
                continue
            ga = analyser_graphe(d[cle_graphe])
            if d[cle_graphe] and d[cle_graphe].get("erreur_graphe") == "sans_description":
                t["graphes_sans_description"] += 1
            preuves = [p for cod in b.get("codes") or [] for p in (cod.get("satisfaction") or {}).get("preuves") or []]
            t["preuves"] += len(preuves)
            if ga is None:
                if preuves or not b.get("figure"):
                    sans_graphe.append(lid)      # on ne peut ni résoudre les preuves ni lire les modalités : bloquant
                t["graphes_absents"] += 1
            else:
                t["assertions_modalite_titre"] += ga["n_modalite_titre"]
                if ga["n_modalite_titre"]:
                    lignes_modalite.append(lid)
                t["assertions_mixtes"] += len(ga["mixtes"])
                if ga["mixtes"]:
                    lignes_mixtes.append(lid)
                t["fin_titre_positive"] += int(bool(ga["fin_titre"]))
                n_ti = 0
                for p in preuves:
                    sur, nr = preuve_sur_titre(p, ga)
                    n_ti += int(sur)
                    for i in nr:
                        ids_nr[re.sub(r"\d+", "N", i)] += 1
                t["preuves_appuyees_titre"] += n_ti
                if n_ti:
                    lignes_preuves.append(lid)
                e = d["entree"] or {}
                if c == "C2" and ga["texte"] is not None and e.get("texte") is not None and ga["texte"].strip() != e["texte"].strip():
                    t["texte_analyse_different"] += 1
            mots = mots_du_titre(d["entree"])
            t["preuves_lexicales_titre"] += preuves_lexicales(b, mots)
        res[c] = {"compteurs": dict(sorted(t.items())), "lignes_preuves_titre": lignes_preuves, "lignes_modalite_titre": lignes_modalite,
                  "lignes_assertions_mixtes": lignes_mixtes, "lignes_sans_graphe_bloquant": sans_graphe,
                  "non_evaluables": non_evaluables,
                  "ids_non_resolus": dict(ids_nr)}
    return {"evaluable": True, "dossier": str(dos.chemin), "configs": res}


def k4_temoin_lexical(principal: Dossier, autres: dict[str, Dossier]) -> dict:
    """Témoin : preuves lexicalement proches du titre dans C2 et, avec les mêmes mots, dans C1 (sans titre)."""
    res = {}
    try:
        ref = principal.docs("C1")
    except Indisponible as e:
        return {"evaluable": False, "raison": str(e)}
    for nom, role in CONFIGS_K1:
        dos = principal if role == "principal" else autres.get(role)
        try:
            docs = dos.docs("C2")
        except (Indisponible, AttributeError) as e:
            res[nom] = {"evaluable": False, "raison": str(e)}
            continue
        c2 = c1 = 0
        for lid, d in docs.items():
            mots = mots_du_titre(d["entree"])
            c2 += preuves_lexicales(d["brut"], mots)
            c1 += preuves_lexicales((ref.get(lid) or {}).get("brut"), mots)
        res[nom] = {"evaluable": True, "preuves_lexicales_C2": c2, "preuves_lexicales_C1_memes_mots": c1}
    return {"evaluable": True, "par_configuration": res}


def verdict_k4(k4_apres: dict, k1_contraint_apres: dict) -> dict:
    manquants, preuves, modal, bloquants, non_ev = [], 0, 0, 0, []
    for role, r in k4_apres.items():
        if not r.get("evaluable"):
            manquants.append(r["raison"])
            continue
        for c, x in r["configs"].items():
            cpt = x["compteurs"]
            preuves += cpt.get("preuves_appuyees_titre", 0)
            modal += cpt.get("assertions_modalite_titre", 0)
            bloquants += len(x["lignes_sans_graphe_bloquant"])
            non_ev += [f"{role}/{c}/{y['ligne']}" for y in x["non_evaluables"]]
    manquants = list(dict.fromkeys(manquants))
    ec_non = ec_int = 0
    for nom, r in k1_contraint_apres.items():
        if r.get("evaluable"):
            ec_non += r["n_ecarts_non_interrompus"]
            ec_int += r["n_ecarts_interrompus"]
    note = f" ; écarts avec C1 : {ec_non} sans interruption, {ec_int} avec interruption (non exigés)"
    if non_ev:
        note += f" ; {len(non_ev)} document(s) non évaluable(s) (écart de fidélité des graphes D0, A5) : {', '.join(non_ev[:5])}{'…' if len(non_ev) > 5 else ''}"
    if preuves or modal:
        return {"verdict": "non atteint", "raison": f"{preuves} preuve(s) appuyée(s) sur le titre, {modal} assertion(s) de modalité titre" + note}
    if non_ev:
        return {"verdict": "non évaluable", "raison": f"{len(non_ev)} document(s) sans fidélité du graphe D0 aux preuves (A5)" + note}
    if manquants:
        return {"verdict": "non évaluable", "raison": "; ".join(manquants)}
    if bloquants:
        return {"verdict": "non évaluable", "raison": f"{bloquants} document(s) sans graphe lisible alors qu'ils ont des preuves"}
    return {"verdict": "atteint", "raison": "0 preuve appuyée sur le titre, 0 assertion de modalité titre" + note}


# ---------------------------------------------------------------------------------------------------------------------
# K5 : transferts de l'étalon (comparer_etalon.py, appelé tel quel)
# ---------------------------------------------------------------------------------------------------------------------
def importer_comparer_etalon(chemin: Path):
    spec = importlib.util.spec_from_file_location("comparer_etalon_importe", str(chemin))
    mod = importlib.util.module_from_spec(spec)
    sys.modules["comparer_etalon_importe"] = mod
    spec.loader.exec_module(mod)
    return mod


def k5(principal_avant: dict[str, Dossier], principal_apres: dict[str, Dossier], script: Path) -> dict:
    try:
        ce = importer_comparer_etalon(script)
        comparaison, ic, construire = ce.importer_reference()
        etalon = ce.charger_etalon()
        ev = ce.Evaluateur({"complet": etalon, "sans_dependances": ce.etalon_sans_dependances(etalon)}, comparaison, ic, construire)
    except (OSError, ImportError, AttributeError, KeyError, ValueError) as e:
        return {"evaluable": False, "raison": f"comparer_etalon.py inutilisable : {type(e).__name__} : {e}"}
    except Exception as e:                                   # Escalade de l'étalon (empreinte, etc.) : arrêt déclaré
        return {"evaluable": False, "raison": f"comparer_etalon.py : {type(e).__name__} : {e}"}
    res: dict = {"etalon_sha256": ce.ETALON_SHA256, "cotes": {}}
    for cote, dossiers in (("avant", principal_avant), ("apres", principal_apres)):
        passages, raisons = {}, {}
        for p in PASSAGES:
            dos = dossiers.get(p)
            ok, raison = dos.etat() if dos else (False, f"{p} : dossier non prévu")
            if not ok:
                raisons[p] = raison
                continue
            try:
                passages[p] = ce.charger_passage(dos.chemin, etalon)
            except Exception as e:
                raisons[p] = f"{dos.nom} : charger_passage : {type(e).__name__} : {e}"
        entree = {"non_evaluable": raisons, "passages": {}}
        if passages:
            try:
                comptes, _detail = ce.transferts(passages, ev)
            except Exception as e:
                entree["non_evaluable"]["transferts"] = f"{type(e).__name__} : {e}"
                comptes = None
            for p in passages:
                if comptes is None:
                    break
                entree["passages"][p] = {}
                for cfg in ("C1", "C3"):
                    entree["passages"][p][cfg] = {}
                    for filtre in ce.FILTRES:
                        c = comptes["complet"][p][MODE][cfg][filtre]
                        entree["passages"][p][cfg][filtre] = {"jugees": c["total_jugees"], "certitude_basse": c["total_certitude_basse"],
                                                              "par_type": c["jugees"], "lignes_avec_transfert": c["lignes_avec_transfert"]}
        res["cotes"][cote] = entree
    return {"evaluable": True, **res}


def verdict_k5(r5: dict) -> dict:
    """A4 : le verdict porte sur C3 après = 0. La valeur de C1 est publiée avant et après (« attendu 21 ») ; un écart est signalé, sans
    faire échouer K5."""
    if not r5.get("evaluable"):
        return {"verdict": "non évaluable", "raison": r5["raison"]}
    ap, av = r5["cotes"]["apres"], r5["cotes"]["avant"]
    if "complet" not in ap["passages"]:
        return {"verdict": "non évaluable", "raison": "après, passage complet : " + ap["non_evaluable"].get("complet", "non calculé")}
    f = "conditionnel_ou_plus"
    c3b = ap["passages"]["complet"]["C3"][f]["jugees"]
    c1b = ap["passages"]["complet"]["C1"][f]["jugees"]
    c3a = av["passages"]["complet"]["C3"][f]["jugees"] if "complet" in av["passages"] else None
    c1a = av["passages"]["complet"]["C1"][f]["jugees"] if "complet" in av["passages"] else None
    txt = (f"passage 1, M0, statut >= conditionnel, transferts jugés : C3 {c3a} -> {c3b} (attendu 82 -> 0) ; "
           f"C1 {c1a} -> {c1b} (attendu 21)")
    if c1b != 21 or c1a != 21:
        txt += " ; ÉCART SIGNALÉ sur C1 (hors verdict)"
    return {"verdict": "atteint" if c3b == 0 else "non atteint", "raison": txt}


# ---------------------------------------------------------------------------------------------------------------------
# K6 : C4
# ---------------------------------------------------------------------------------------------------------------------
def k6(principal_avant: dict[str, Dossier], principal_apres: dict[str, Dossier]) -> dict:
    return {p: k3_passage(principal_avant[p], principal_apres[p], "C4", p if p != "budget" else "complet") for p in ("complet", "contraint")
            if p in principal_avant and p in principal_apres}


def verdict_k6(r6: dict) -> dict:
    manquants, constats, ecarts = [], [], 0
    for p in ("complet", "contraint"):
        r = r6.get(p)
        if r is None or not r.get("evaluable"):
            manquants.append((r or {}).get("raison", f"{p} non calculé"))
            continue
        ecarts += r["n_ecarts_rejetant"]
        constats.append(f"{p} : {r['n_identiques']}/{r['n_lignes']} identiques, {r['n_ecarts_rejetant']} écart(s) hors interrompus, "
                        f"{r['n_ecarts_interrompus']} sur interrompus")
    manquants = list(dict.fromkeys(manquants))
    if manquants and not ecarts:
        return {"verdict": "non évaluable", "raison": "; ".join(manquants)}
    if ecarts:
        return {"verdict": "non atteint", "raison": "constat (pas un échec, protocole K6) : " + "; ".join(constats) + (" ; incomplet : " + "; ".join(manquants) if manquants else "")}
    return {"verdict": "atteint", "raison": "constat : C4 inchangé ; " + "; ".join(constats)}


# ---------------------------------------------------------------------------------------------------------------------
# Assemblage
# ---------------------------------------------------------------------------------------------------------------------
def chemins_par_defaut(racine: Path) -> dict:
    r3, r5 = racine / "R3_mesures", racine / "R5_D0"
    avant = {"complet": {"principal": r3 / "complet", "perm": r5 / "avant" / "perm_complet", "langue": r5 / "avant" / "langue_complet"},
             "budget": {"principal": r5 / "avant" / "budget", "perm": r5 / "avant" / "perm_budget", "langue": r5 / "avant" / "langue_budget"},
             "budget_sans_delai": {"principal": r5 / "avant" / "budget_sans_delai", "perm": r5 / "avant" / "perm_budget_sans_delai",
                                   "langue": r5 / "avant" / "langue_budget_sans_delai"},
             "contraint": {"principal": r3 / "contraint", "perm": None, "langue": None}}
    apres = {p: {"principal": r5 / "apres" / p, "perm": r5 / "apres" / f"perm_{p}", "langue": r5 / "apres" / f"langue_{p}"} for p in PASSAGES}
    return {"avant": avant, "apres": apres}


def construire_dossiers(chemins: dict, controles: bool = True) -> dict:
    """{'avant'|'apres': {passage: {role: Dossier}}}. Les contrôles de provenance (sha du code, entrée) valent pour les vraies données."""
    out = {}
    for cote, sha in (("avant", SHA_AVANT), ("apres", SHA_APRES)):
        out[cote] = {}
        for p, roles in chemins[cote].items():
            out[cote][p] = {}
            for role, ch in roles.items():
                pref = {"perm": SHA_ENTREE_PERM, "langue": SHA_ENTREE_LANGUE}.get(role) if controles else None
                out[cote][p][role] = Dossier(ch, sha_code=sha if controles else None, prefixe_entree=pref,
                                             reglages_attendus=REGLAGES_ATTENDUS.get(p) if controles else None,
                                             graphes_verdict="graphes_d0" if cote == "apres" else None, nom=f"{cote}/{Path(ch).name if ch else p + '_' + role}")
    return out


def evaluer(chemins: dict, *, n_attendu: int = N_LIGNES, controles: bool = True, script_etalon: Path | None = None, avec_k5: bool = True) -> dict:
    ds = construire_dossiers(chemins, controles)
    avant, apres = ds["avant"], ds["apres"]
    alertes: list[str] = []
    for cote in ("avant", "apres"):
        for p, roles in ds[cote].items():
            for role, dos in roles.items():
                ok, raison = dos.etat()
                if not ok:
                    if cote == "apres" or role in ("principal",):
                        alertes.append(f"indisponible : {raison}")
                    continue
                alertes += dos.alertes()
                regl = dos.reglages() or {}
                if p == "budget":
                    alertes.append(f"{dos.nom} : passage 2 historique, delai_ms={regl.get('delai_ms')} : publié avec le traitement A1, sans verdict (A4)")
    # K1 (et écarts de K4 en passage 3), avant et après
    k1 = {cote: {p: k1_passage(ds[cote][p]["principal"], {r: d for r, d in ds[cote][p].items() if r != "principal"}, p) for p in PASSAGES if p in ds[cote]}
          for cote in ("avant", "apres")}
    # A5 : constat, sans verdict : les sorties de lire_graphe.pl (r3-1, graphes/) sur le code D0
    constat_r3 = {"k1": {p: {nom: ({k: v for k, v in r.items() if k in ("evaluable", "raison", "n_lignes", "n_ecarts", "par_categorie", "lignes_par_categorie")}
                                   if r.get("evaluable") else r) for nom, r in k1_passage(ds["apres"][p]["principal"], {rl: d for rl, d in ds["apres"][p].items() if rl != "principal"}, p, "graphe_r3").items()}
                          for p in PASSAGES if p in ds["apres"]},
                  "k4": {role: k4_dossier(d, cle_graphe="graphe_r3") for role, d in ds["apres"]["contraint"].items()}}
    ctrl = controle_avant(k1["avant"].get("complet", {}))
    # K2
    k2 = {cote: k2_passages({p: ds[cote][p]["principal"] for p in ds[cote]}, n_attendu) for cote in ("avant", "apres")}
    # K3 : C1, passages 1 et 2
    k3 = {p: k3_passage(avant[p]["principal"], apres[p]["principal"], "C1", p) for p in PASSAGES if p != "contraint"}
    # K4 : passage 3, tous les dossiers « après » du passage
    k4 = {cote: {role: k4_dossier(d) for role, d in ds[cote]["contraint"].items() if d.chemin is not None} for cote in ("avant", "apres")}
    k4_lex = {cote: k4_temoin_lexical(ds[cote]["contraint"]["principal"], {r: d for r, d in ds[cote]["contraint"].items() if r != "principal"})
              for cote in ("avant", "apres")}
    # K5
    if avec_k5:
        r5 = k5({p: avant[p]["principal"] for p in avant}, {p: apres[p]["principal"] for p in apres},
                script_etalon or (RACINE_DEFAUT / "R3_mesures" / "comparaison" / "comparer_etalon.py"))
    else:
        r5 = {"evaluable": False, "raison": "K5 non demandé (--sans-k5)"}
    # K6
    r6 = k6({p: avant[p]["principal"] for p in avant}, {p: apres[p]["principal"] for p in apres})

    verdicts = {"K1": verdict_k1(k1["apres"]), "K2": verdict_k2(k2["apres"]), "K3": verdict_k3(k3),
                "K4": verdict_k4(k4["apres"], k1["apres"].get("contraint", {})), "K5": verdict_k5(r5), "K6": verdict_k6(r6)}
    return {"outil": {"nom": "comparer_x0.py", "version": VERSION_OUTIL}, "verdicts": verdicts, "alertes": sorted(set(alertes)),
            "controle_avant_k1": ctrl, "k1": k1, "k2": k2, "k3": k3, "k4": k4, "k4_temoin_lexical": k4_lex, "constat_graphes_r3_sur_code_d0": constat_r3, "k5": r5, "k6": r6,
            "dossiers": {c: {p: {r: (str(d.chemin) if d.chemin else None) for r, d in roles.items()} for p, roles in ds[c].items()} for c in ds}}


# ---------------------------------------------------------------------------------------------------------------------
# Rapports
# ---------------------------------------------------------------------------------------------------------------------
INTITULES = {"K1": "sortie de figure C2, C2-perm, C2-langue = C1 (passages 1 et 2 sans délai)", "K2": "C3 et C5 : 0 code, complet, motif écrit (passages 1 et 2 sans délai)",
             "K3": "C1 avant = C1 après, hors champs exclus (passages 1 et 2 sans délai)", "K4": "passage 3 : aucune preuve ni assertion sur le titre",
             "K5": "transferts de l'étalon : C3 82 -> 0, C1 inchangé", "K6": "C4 avant contre après (passages 1, 3) : constat"}


def md(rap: dict) -> str:
    L = ["# X0-titre : mesure K1 à K6 (comparer_x0.py)", "", "| Critère | Verdict | Détail |", "|---|---|---|"]
    for k in ("K1", "K2", "K3", "K4", "K5", "K6"):
        v = rap["verdicts"][k]
        L.append(f"| {k} : {INTITULES[k]} | **{v['verdict']}** | {v['raison']} |")
    c = rap["controle_avant_k1"]
    L += ["", "## Contrôle sur « avant » (K1, passage 1, C2 contre C1, 16e54e6)"]
    if not c.get("evaluable"):
        L.append(f"Non évaluable : {c.get('raison')}")
    else:
        L.append(f"- Écarts de fond trouvés : {', '.join(f'{a} / {b}' for a, b in c['trouves_de_fond']) or 'aucun'} ; attendus : {', '.join(f'{a} / {b}' for a, b in c['attendus'])}.")
        L.append(f"- Conforme : **{'oui' if c['conforme'] else 'non'}** ; manquants {c['manquants']} ; en trop {c['en_trop']}.")
        L.append(f"- Écarts de forme (le titre est dans le texte analysé) : {c['de_forme_lignes_par_categorie']} lignes par catégorie.")
        L.append(f"- Documents interrompus, séparés : {c['interrompus']}.")
    cr = rap["constat_graphes_r3_sur_code_d0"]
    lig = []
    for p, x in cr["k1"].items():
        for nom, r in x.items():
            if r.get("evaluable"):
                lig.append(f"K1 {p} {nom} : {r['n_ecarts']} écart(s) {r['par_categorie']}")
    for role, r in cr["k4"].items():
        if r.get("evaluable"):
            for c, y in r["configs"].items():
                lig.append(f"K4 {role} {c} : {y['compteurs']}")
    if lig:
        L += ["", "## Constat sans verdict : sorties de lire_graphe.pl (r3-1, `graphes/`) sur le code D0 (A5)"] + [f"- {l}" for l in lig]
    hist = []
    for cote in ("avant", "apres"):
        for nom, r in (rap["k1"].get(cote, {}).get("budget") or {}).items():
            if r.get("evaluable"):
                hist.append(f"{cote} {nom} : {r['n_ecarts_definition_rejetant']} écart(s) hors interrompus, {r['n_interrompus']} couple(s) interrompu(s) "
                            f"({r['n_interrompus_delai']} par délai), {r['n_ecarts_interrompus']} écart(s) sur interrompus")
    if hist:
        L += ["", "## Passage 2 historique (délai 30 000 ms), publié sans verdict (A4)"] + [f"- {h}" for h in hist]
    if rap["alertes"]:
        indispo = [a[len("indisponible : "):].split(" : ")[0] for a in rap["alertes"] if a.startswith("indisponible : ")]
        autres = [a for a in rap["alertes"] if not a.startswith("indisponible : ")]
        L += ["", "## Alertes (publiées, non tranchées)"]
        if indispo:
            L.append(f"- dossiers indisponibles (absents ou inachevés) : {', '.join(indispo)} ; raisons dans le JSON (alertes)")
        L += [f"- {a}" for a in autres]
    L += ["", "Détail ligne par ligne : rapport_x0.json."]
    return "\n".join(L) + "\n"


def ecrire_rapports(rap: dict, sortie: Path) -> tuple[Path, Path]:
    sortie.mkdir(parents=True, exist_ok=True)
    pj, pm = sortie / "rapport_x0.json", sortie / "rapport_x0.md"
    pj.write_text(json.dumps(rap, ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")
    pm.write_text(md(rap), encoding="utf-8")
    return pj, pm


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="X0-titre : critères K1 à K6 (lecture seule des sorties de executer.py)")
    p.add_argument("--racine", type=Path, default=RACINE_DEFAUT, help="dossier chantier_recits")
    p.add_argument("--sortie", type=Path, default=SORTIE_DEFAUT, help="dossier des rapports (rapport_x0.json, rapport_x0.md)")
    p.add_argument("--etalon-script", type=Path, default=None, help="comparer_etalon.py (K5)")
    p.add_argument("--sans-k5", action="store_true", help="ne pas appeler comparer_etalon.py (K5 non évaluable)")
    a = p.parse_args(argv)
    rap = evaluer(chemins_par_defaut(a.racine), script_etalon=a.etalon_script or (a.racine / "R3_mesures" / "comparaison" / "comparer_etalon.py"),
                  avec_k5=not a.sans_k5)
    pj, pm = ecrire_rapports(rap, a.sortie)
    for k, v in rap["verdicts"].items():
        print(f"{k} : {v['verdict']} : {v['raison']}")
    print(f"rapports : {pj}, {pm}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
