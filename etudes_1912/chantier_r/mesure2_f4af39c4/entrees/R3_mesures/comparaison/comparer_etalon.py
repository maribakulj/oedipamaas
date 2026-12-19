#!/usr/bin/env python3
"""Chantier R, phase R3 : comparaison des codes Iconclass du moteur à l'étalon gelé (R3_PROTOCOLE.md, §§ 3, 3 bis, 4).

Outil Python (indépendant du moteur, comme les mesures précédentes ; bibliothèque standard seule). Lecture seule sur l'étalon,
le protocole, le banc et les sorties du moteur ; le moteur n'est pas lancé.

RÈGLE APPLIQUÉE (REGLE_ETALON.md, § 3, option A ; protocole § 3 bis, point 2)
-----------------------------------------------------------------------------
Les fonctions `classe` et `mesure` de R3_etalon/comparaison.py sont IMPORTÉES, non recopiées : la classe d'un code (exact,
generalisation, interdit:<type> avec portée, surspecification, hors_etalon) et sa certitude viennent de `classe`. Les valeurs de
`mesure` (précision stricte, précision sur jugés, rappel, rappel thèmes, hP, hR) sont recalculées ici à partir de comptes (pour
pouvoir agréger) et CONTRÔLÉES, ligne par ligne, contre `mesure` (une différence arrête l'outil). Toute divergence avec la règle
écrite est une escalade, pas un choix : l'outil ne contient aucune règle de classe propre.

Définitions (par ligne = un document, une configuration, un mode ; `codes` = les notations produites, dédoublonnées) :
  jugé / non jugé    un code dont la classe porte la certitude « basse » est non jugé (compté à part, § 3 : « Une entrée de
                     certitude basse rend le code non jugé ») ; les autres sont jugés.
  précision stricte  (exact + generalisation) / jugés ; surspécification, hors_etalon et interdits y sont des erreurs.
  précision sur jugés (exact + generalisation) / (jugés - hors_etalon).
  rappel             par ligne, bases de figure de certitude haute ou moyenne : une base est retrouvée si un code produit lui est
                     égal ou plus spécifique (b == e ou b ancêtre de e). Rappel thèmes : les bases de rang « theme » seules.
  option B (exacte)  seule la classe exact est juste : précision exacte = exact / jugés ; rappel exact = bases (haute+moyenne)
                     égales à un code produit / bases.
  option C (hP, hR)  mesure hiérarchique (Kiritchenko) de `mesure` : ensembles augmentés de leurs ancêtres (fermeture E3 de
                     construire_etalon.fermeture) ; hP = |A inter B| / |A|, hR = |A inter B| / |B|, B = bases hors certitude basse.
  micro              comptes sommés sur toutes les lignes, puis le rapport ; macro par cas : moyenne, sur les cas où la mesure est
                     définie, de la moyenne (sur ses lignes FR et EN) des valeurs par ligne.
  intervalle         bootstrap APPARIÉ PAR GROUPE du banc (colonne `groupe` de documents.jsonl, 30 groupes) : on tire 30 groupes avec
                     remise, 10 000 tirages, graine SEED_BOOTSTRAP ; les MÊMES tirages servent à toutes les mesures, donc aux
                     différences (M1 - M0, C2 - C1, contraint - complet). Intervalle à 2,5 % et 97,5 % (interpolation linéaire).

FILTRES SUR LE STATUT : (i) statut >= conditionnel = etabli, etablissable, candidat, conditionnel (même définition que T2 de
mesurer.py) ; (ii) tous les codes. Un statut hors du vocabulaire du protocole (protocole.pl:93, repris dans mesurer.py) arrête
l'outil (escalade).

VARIANTE « sans dépendances » : une copie de lecture de l'étalon où les entrées marquées D-TYP, D-TYPE, D-INSCR ou D-EE dans leur
justification passent en certitude « basse » (donc non jugées, et hors du rappel). L'étalon lui-même n'est pas modifié.

ÉCHANTILLON À L'AVEUGLE : voir `echantillon_aveugle` (règle fixée avant que les classes aient été vues, dans la demande).
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import math
import random
import re
import sys
from array import array
from collections import Counter, defaultdict
from operator import mul
from pathlib import Path

sys.dont_write_bytecode = True   # on n'écrit rien dans R3_etalon/ en important comparaison.py

DOSSIER_ETUDE = Path("/home/user/donnees/etudes/chantier_recits")
DOSSIER_ETALON = DOSSIER_ETUDE / "R3_etalon"
ETALON_GELE = DOSSIER_ETALON / "etalon_gele.jsonl"
ETALON_SHA256 = "1ca215a5d01fe323005c96da31e70ff64f655d75261bfd0a2be48bcca967472b"
MESURES = DOSSIER_ETUDE / "R3_mesures"
SORTIE_DEFAUT = Path("/home/user/scratch/python-engineer_recits_r3/comparaison")

SEED_BOOTSTRAP = 20261218      # graine fixée et écrite du bootstrap (protocole : « graine fixée et écrite »)
N_TIRAGES = 10000
SEED_ECHANTILLON = 20261219    # graine du tirage à l'aveugle (demande)
N_HORS_ETALON = 150
N_TEMOINS_BASES = 20
N_TEMOINS_INTERDITS = 20

PASSAGES = ("complet", "contraint")
MODES = ("M0", "M1")
CONFIGS = ("C1", "C2", "C3", "C4", "C5")
FILTRES = ("conditionnel_ou_plus", "tous")
VARIANTES = ("complet", "sans_dependances")

# Statuts : « conditionnel ou plus fort » d'après protocole.pl:93 (même définition que T2 de mesurer.py).
STATUTS_CONDITIONNEL_OU_PLUS = ("etabli", "etablissable", "candidat", "conditionnel")
STATUTS_VOCABULAIRE = ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation", "contradictoire",
                       "non_certifie", "suffisante_ecartee", "incomplet", "rejete_par_le_verificateur", "sans_suffisante",
                       "suffisante_mal_formee")
_RX_DEPENDANCE = re.compile(r"D-(?:TYPE|TYP|INSCR|EE)\b")
CLASSES_BASE = ("exact", "generalisation", "surspecification", "hors_etalon")

METRIQUES_A = ("P_stricte", "P_juges", "R", "R_theme")
METRIQUES_B = ("P_exacte", "R_exact")
METRIQUES_C = ("hP", "hR")
METRIQUES = METRIQUES_A + METRIQUES_B + METRIQUES_C


class Escalade(Exception):
    """Un point que la spécification ne tranche pas (statut inconnu, code sans notation, cas absent de l'étalon, divergence)."""


# ---------------------------------------------------------------------------------------------------------------------
# Étalon et règle de comparaison (importée)
# ---------------------------------------------------------------------------------------------------------------------
def importer_reference():
    """Importe comparaison.py (et ses dépendances ic.py, construire_etalon.py) depuis R3_etalon, sans écrire de bytecode."""
    sys.dont_write_bytecode = True
    if str(DOSSIER_ETALON) not in sys.path:
        sys.path.insert(0, str(DOSSIER_ETALON))
    import comparaison  # noqa: E402
    import ic  # noqa: E402
    import construire_etalon  # noqa: E402
    return comparaison, ic, construire_etalon


def sha256_fichier(chemin: Path) -> str:
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def charger_etalon(chemin: Path = ETALON_GELE, sha_attendu: str | None = ETALON_SHA256) -> dict[str, dict]:
    chemin = Path(chemin)
    if sha_attendu is not None:
        sha = sha256_fichier(chemin)
        if sha != sha_attendu:
            raise Escalade(f"l'étalon {chemin} a l'empreinte {sha}, attendue {sha_attendu} : arrêt")
    etalon = {}
    with open(chemin, encoding="utf-8") as f:
        for l in f:
            if l.strip():
                r = json.loads(l)
                etalon[r["cas"]] = r
    return etalon


def marque_dependance(entree: dict) -> bool:
    return bool(_RX_DEPENDANCE.search(json.dumps(entree, ensure_ascii=False)))


def etalon_sans_dependances(etalon: dict[str, dict]) -> dict[str, dict]:
    """Copie de lecture : les entrées marquées D-TYP/D-TYPE/D-INSCR/D-EE passent en certitude « basse » (non jugées)."""
    res = {}
    for cas, rec in etalon.items():
        r = copy.deepcopy(rec)
        marquees = set()
        for e in r["codes_figure"]:
            if marque_dependance(e):
                e["certitude"] = "basse"
                marquees.add(e["notation"])
        for e in r["codes_interdits_figure"]:
            if marque_dependance(e):
                e["certitude"] = "basse"
        for g in r["codes_figure_fermeture"]:
            if g["implique_par"] and all(b in marquees for b in g["implique_par"]):
                g["certitude"] = "basse"
        res[cas] = r
    return res


def entrees_marquees(etalon: dict[str, dict]) -> dict:
    """Décompte des entrées marquées par dépendance (pour le rapport) : {dependance: [(cas, section, notation, certitude)]}."""
    res = defaultdict(list)
    for cas, rec in etalon.items():
        for sec in ("codes_figure", "codes_interdits_figure", "codes_sujet"):
            for e in rec[sec]:
                for m in _RX_DEPENDANCE.findall(json.dumps(e, ensure_ascii=False)):
                    res[m].append((cas, sec, e["notation"], e["certitude"]))
    return dict(res)


# ---------------------------------------------------------------------------------------------------------------------
# Lecture d'un passage
# ---------------------------------------------------------------------------------------------------------------------
def lire_jsonl(chemin: Path) -> list[dict]:
    if not Path(chemin).exists():
        return []
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def meta_lignes(documents: list[dict], etalon: dict[str, dict]) -> dict[str, dict]:
    """Une entrée par ligne du banc. Toute ligne dont le cas n'est pas dans l'étalon de développement est REFUSÉE (une ligne
    scellée n'a pas d'étalon ; une ligne marquée scellée l'est aussi) : on n'accepte jamais une ligne scellée."""
    meta = {}
    for d in documents:
        lid = d["ligne_id"]
        if str(d.get("partition", "developpement")) == "scelle":
            raise Escalade(f"ligne scellée refusée : {lid}")
        if d.get("cas") not in etalon:
            raise Escalade(f"cas absent de l'étalon (ligne non développement ?) : {lid} -> {d.get('cas')}")
        m = {"groupe": d["groupe"], "cas": d["cas"], "famille": d.get("famille_principale") or "?", "langue": d.get("langue") or "?"}
        if lid in meta and meta[lid] != m:
            raise Escalade(f"deux descriptions différentes pour la ligne {lid}")
        meta[lid] = m
    return meta


def codes_d_une_sortie(sortie: dict, document: str) -> dict[str, str]:
    """{notation: statut} d'une ligne de brut/. Statut hors vocabulaire, code sans notation, notation en double : escalade."""
    res: dict[str, str] = {}
    for c in sortie.get("codes") or []:
        n = c.get("notation")
        if not n:
            raise Escalade(f"code sans notation dans {document}")
        st = (c.get("satisfaction") or {}).get("statut")
        if st not in STATUTS_VOCABULAIRE:
            raise Escalade(f"statut inconnu « {st} » (code {n}, document {document}) : hors du vocabulaire du protocole")
        if n in res:
            raise Escalade(f"notation en double {n} dans {document} (statuts {res[n]} et {st})")
        res[n] = st
    return res


def charger_passage(dossier: Path, etalon: dict[str, dict]) -> dict:
    """{'meta', 'obs': {(mode, config, ligne): {...}}, 'termine'}. Une observation absente est absente (passage inachevé)."""
    dossier = Path(dossier)
    meta = meta_lignes(lire_jsonl(dossier / "documents.jsonl"), etalon)
    res = lire_jsonl(dossier / "resultats.jsonl")
    brut = {}
    for mode in MODES:
        for c in CONFIGS:
            for s in lire_jsonl(dossier / "brut" / mode / f"{c}.jsonl"):
                brut[(mode, c, s.get("document"))] = s
    obs = {}
    for r in res:
        lid = r["ligne_id"]
        if lid not in meta:
            raise Escalade(f"résultat pour une ligne absente de documents.jsonl : {lid}")
        sortie = brut.get((r["mode"], r["config"], r.get("document"))) if r.get("document") else None
        codes = {}
        if r["statut"] == "execute":
            if sortie is None:
                raise Escalade(f"document exécuté sans sortie : {r.get('document')}")
            codes = codes_d_une_sortie(sortie, r["document"])
        obs[(r["mode"], r["config"], lid)] = {"statut_document": r["statut"], "erreur": r.get("erreur"), "complet": r.get("complet"),
                                              "interruption": r.get("interruption"), "codes": codes}
    return {"meta": meta, "obs": obs, "dossier": str(dossier)}


def passage_termine(passage: str) -> tuple[bool, str]:
    """Le passage « contraint » est terminé quand R3_mesures/contraint.log se termine par « fin 0 » ; « complet » idem."""
    log = MESURES / f"{passage}.log"
    if not log.exists():
        return False, f"{log} absent"
    lignes = [l.strip() for l in log.read_text(encoding="utf-8").splitlines() if l.strip()]
    ok = bool(lignes) and lignes[-1].startswith("fin 0")
    return ok, (lignes[-1] if lignes else "journal vide")


# ---------------------------------------------------------------------------------------------------------------------
# Comptes par ligne
# ---------------------------------------------------------------------------------------------------------------------
class Evaluateur:
    """Classe les codes et compte, pour un jeu d'étalons (variante). Les classes viennent de comparaison.classe."""

    def __init__(self, etalons: dict[str, dict[str, dict]], comparaison, ic, construire_etalon):
        self.etalons = etalons            # variante -> cas -> enregistrement
        self.refs = (comparaison, ic, construire_etalon)
        self.classe_ref = comparaison.classe
        self.mesure_ref = comparaison.mesure
        self.anc = ic.anc
        self.fermeture = construire_etalon.fermeture
        self._cl: dict = {}
        self._ferm: dict = {}
        self._anc: dict = {}

    def classe(self, variante: str, cas: str, e: str) -> tuple[str, str | None]:
        k = (variante, cas, e)
        if k not in self._cl:
            self._cl[k] = self.classe_ref(e, self.etalons[variante][cas])
        return self._cl[k]

    def ancetres(self, e: str) -> list[str]:
        if e not in self._anc:
            self._anc[e] = self.anc(e)
        return self._anc[e]

    def augmente(self, X) -> set:
        s = set(X)
        for x in X:
            if x not in self._ferm:
                self._ferm[x] = tuple(self.fermeture(x))
            s |= set(self._ferm[x])
        return s

    def comptes(self, variante: str, cas: str, codes: set[str], controle: bool = True, hierarchique: bool = True) -> Counter:
        """Comptes (entiers) pour une ligne. Les clés commencent par : c: (classe, jugés), nj: (classe, non jugés), et les totaux."""
        rec = self.etalons[variante][cas]
        S: Counter = Counter()
        S["n"] = len(codes)
        for e in codes:
            c, cert = self.classe(variante, cas, e)
            if cert == "basse":
                S["non_juges"] += 1
                S["nj:" + c] += 1
            else:
                S["juges"] += 1
                S["c:" + c] += 1
        S["correct"] = S["c:exact"] + S["c:generalisation"]
        S["hors"] = S["c:hors_etalon"]
        S["exact_juges"] = S["c:exact"]
        bases = [x for x in rec["codes_figure"] if x["certitude"] != "basse"]
        for nom, filtre in (("", lambda x: True), ("_theme", lambda x: x["rang"] == "theme")):
            bs = [x["notation"] for x in bases if filtre(x)]
            S["bases" + nom] = len(bs)
            S["trouv" + nom] = sum(1 for b in bs if any(b == e or b in self.ancetres(e) for e in codes))
        S["exact_trouv"] = sum(1 for x in bases if x["notation"] in codes)
        if hierarchique:
            A, B = self.augmente(codes), self.augmente([x["notation"] for x in bases])
            S["hA"], S["hB"], S["hAB"] = len(A), len(B), len(A & B)
        if controle and hierarchique:
            self.verifier(S, rec, codes)
        return S

    def verifier(self, S: Counter, rec: dict, codes: set[str]) -> None:
        """Contrôle : les rapports issus des comptes sont ceux de comparaison.mesure (une différence = divergence : escalade)."""
        m = self.mesure_ref(set(codes), rec)
        mine = valeurs(S)
        for cle_ref, cle in (("precision_stricte", "P_stricte"), ("precision_sur_juges", "P_juges"), ("rappel", "R"),
                             ("rappel_theme", "R_theme"), ("hP", "hP"), ("hR", "hR")):
            a, b = m[cle_ref], mine[cle]
            if (a is None) != (b is None) or (a is not None and not math.isclose(a, b, rel_tol=0, abs_tol=1e-12)):
                raise Escalade(f"divergence avec comparaison.mesure sur {cle_ref} : mesure={a}, comptes={b} "
                               f"(cas {rec['cas']}, codes {len(codes)})")


def rapport(num: float, den: float) -> float | None:
    return (num / den) if den else None


def couples(S) -> dict[str, tuple[float, float]]:
    """(numérateur, dénominateur) de chaque mesure, d'après les comptes S (ligne ou somme)."""
    return {"P_stricte": (S["correct"], S["juges"]),
            "P_juges": (S["correct"], S["juges"] - S["hors"]),
            "R": (S["trouv"], S["bases"]),
            "R_theme": (S["trouv_theme"], S["bases_theme"]),
            "P_exacte": (S["exact_juges"], S["juges"]),
            "R_exact": (S["exact_trouv"], S["bases"]),
            "hP": (S["hAB"], S["hA"]),
            "hR": (S["hAB"], S["hB"])}


def valeurs(S) -> dict[str, float | None]:
    return {k: rapport(n, d) for k, (n, d) in couples(S).items()}


def somme(liste) -> Counter:
    t: Counter = Counter()
    for S in liste:
        t.update(S)
    return t


def macro_par_cas(par_ligne: dict[str, Counter], meta: dict[str, dict]) -> tuple[dict, dict]:
    """Rend (macro, valeurs_par_cas). valeurs_par_cas[cas][mesure] = moyenne des valeurs définies des lignes du cas (ou None)."""
    par_cas = defaultdict(list)
    for lid, S in par_ligne.items():
        par_cas[meta[lid]["cas"]].append(valeurs(S))
    vc = {}
    for cas, vs in par_cas.items():
        vc[cas] = {}
        for m in METRIQUES:
            d = [v[m] for v in vs if v[m] is not None]
            vc[cas][m] = (sum(d) / len(d)) if d else None
    macro = {}
    for m in METRIQUES:
        d = [v[m] for v in vc.values() if v[m] is not None]
        macro[m] = (sum(d) / len(d)) if d else None
        macro[m + "_n_cas"] = len(d)
    return macro, vc


# ---------------------------------------------------------------------------------------------------------------------
# Bootstrap apparié par groupe
# ---------------------------------------------------------------------------------------------------------------------
class Bootstrap:
    """Tirages de groupes avec remise, communs à toutes les mesures (donc appariés)."""

    def __init__(self, groupes: list[str], graine: int = SEED_BOOTSTRAP, n: int = N_TIRAGES):
        self.groupes = sorted(groupes)
        self.graine, self.n = graine, n
        rnd = random.Random(graine)
        k = len(self.groupes)
        self.poids: list[list[int]] = []
        for _ in range(n):
            w = [0] * k
            for _ in range(k):
                w[int(rnd.random() * k)] += 1
            self.poids.append(w)
        self._cache: dict = {}

    def serie(self, cle, num: list[float], den: list[float]) -> array:
        if cle not in self._cache:
            a = array("d")
            nan = float("nan")
            for w in self.poids:
                d = sum(map(mul, w, den))
                a.append(sum(map(mul, w, num)) / d if d else nan)
            self._cache[cle] = a
        return self._cache[cle]

    @staticmethod
    def quantile(tri: list[float], q: float) -> float:
        pos = q * (len(tri) - 1)
        i = int(math.floor(pos))
        j = min(i + 1, len(tri) - 1)
        return tri[i] + (tri[j] - tri[i]) * (pos - i)

    def intervalle(self, serie: array, estim: float | None) -> dict:
        v = sorted(x for x in serie if not math.isnan(x))
        if not v:
            return {"estim": estim, "bas": None, "haut": None, "n_valides": 0}
        return {"estim": estim, "bas": self.quantile(v, 0.025), "haut": self.quantile(v, 0.975), "n_valides": len(v)}

    def intervalle_difference(self, s1: array, s2: array, estim: float | None) -> dict:
        d = [a - b for a, b in zip(s1, s2) if not (math.isnan(a) or math.isnan(b))]
        d.sort()
        if not d:
            return {"estim": estim, "bas": None, "haut": None, "n_valides": 0}
        return {"estim": estim, "bas": self.quantile(d, 0.025), "haut": self.quantile(d, 0.975), "n_valides": len(d)}


def vecteurs_groupes(par_ligne: dict[str, Counter], meta: dict[str, dict], groupes: list[str]) -> dict:
    """Pour chaque agrégat (micro, macro) et chaque mesure : (numérateurs, dénominateurs) par groupe, dans l'ordre de `groupes`."""
    idx = {g: i for i, g in enumerate(groupes)}
    k = len(groupes)
    micro = {m: ([0.0] * k, [0.0] * k) for m in METRIQUES}
    for lid, S in par_ligne.items():
        i = idx[meta[lid]["groupe"]]
        for m, (n, d) in couples(S).items():
            micro[m][0][i] += n
            micro[m][1][i] += d
    _, vc = macro_par_cas(par_ligne, meta)
    groupe_du_cas = {meta[lid]["cas"]: meta[lid]["groupe"] for lid in par_ligne}
    macro = {m: ([0.0] * k, [0.0] * k) for m in METRIQUES}
    for cas, vals in vc.items():
        i = idx[groupe_du_cas[cas]]
        for m in METRIQUES:
            if vals[m] is not None:
                macro[m][0][i] += vals[m]
                macro[m][1][i] += 1
    return {"micro": micro, "macro": macro}


# ---------------------------------------------------------------------------------------------------------------------
# Calcul d'ensemble
# ---------------------------------------------------------------------------------------------------------------------
def filtre_codes(codes: dict[str, str], filtre: str) -> set[str]:
    if filtre == "tous":
        return set(codes)
    return {n for n, s in codes.items() if s in STATUTS_CONDITIONNEL_OU_PLUS}


def tranches(meta: dict[str, dict]) -> dict[str, list[str]]:
    """Les tranches de lignes : tous, famille:F1..F7, langue:fr|en."""
    t = {"tous": sorted(meta)}
    for lid in sorted(meta):
        t.setdefault("famille:" + meta[lid]["famille"], []).append(lid)
        t.setdefault("langue:" + meta[lid]["langue"], []).append(lid)
    return t


def agreger(par_ligne: dict[str, Counter], meta: dict[str, dict], lignes: list[str]) -> dict:
    """Comptes, micro et macro sur un sous-ensemble de lignes."""
    sel = {l: par_ligne[l] for l in lignes if l in par_ligne}
    tot = somme(sel.values())
    macro, _ = macro_par_cas(sel, meta)
    classes = Counter()
    nonjuges = Counter()
    for k, v in tot.items():
        if k.startswith("c:"):
            classes[k[2:]] = v
        elif k.startswith("nj:"):
            nonjuges[k[3:]] = v
    return {"n_lignes": len(sel), "n_codes": tot["n"], "n_juges": tot["juges"], "n_non_juges": tot["non_juges"],
            "classes_juges": dict(sorted(classes.items())), "classes_non_juges": dict(sorted(nonjuges.items())),
            "comptes": {k: tot[k] for k in ("correct", "hors", "exact_juges", "bases", "trouv", "bases_theme", "trouv_theme",
                                            "exact_trouv", "hA", "hB", "hAB")},
            "micro": valeurs(tot), "macro": macro}


def calculer(passages: dict[str, dict], etalon: dict[str, dict], ev: Evaluateur, bs: Bootstrap) -> dict:
    """Toutes les mesures. passages : nom -> charger_passage(...)."""
    meta = next(iter(passages.values()))["meta"]
    for nom, p in passages.items():
        if p["meta"] != meta:
            raise Escalade(f"les lignes du passage {nom} diffèrent de celles du premier passage")
    groupes = sorted({m["groupe"] for m in meta.values()})
    tr = tranches(meta)
    res = {"mesures": {}, "sujet": {}, "ic": {}, "ic_difference": {}}
    PL: dict = {}      # (passage, mode, config, filtre, variante) -> {ligne: Counter}
    for nom, p in passages.items():
        for mode in MODES:
            for cfg in CONFIGS:
                lignes = [l for l in sorted(meta) if (mode, cfg, l) in p["obs"]]
                if not lignes:
                    continue
                for filtre in FILTRES:
                    for var in VARIANTES:
                        PL[(nom, mode, cfg, filtre, var)] = {
                            l: ev.comptes(var, meta[l]["cas"], filtre_codes(p["obs"][(mode, cfg, l)]["codes"], filtre))
                            for l in lignes}
    # mesures par tranche
    for (nom, mode, cfg, filtre, var), pl in PL.items():
        d = res["mesures"].setdefault(nom, {}).setdefault(mode, {}).setdefault(cfg, {}).setdefault(filtre, {}).setdefault(var, {})
        for t, lignes in tr.items():
            d[t] = agreger(pl, meta, lignes)
    # intervalles (variante « complet » seule)
    vec = {}
    for cle, pl in PL.items():
        if cle[4] == "complet":
            vec[cle[:4]] = vecteurs_groupes(pl, meta, groupes)

    def serie(cle4, agg, m):
        v = vec[cle4][agg][m]
        return bs.serie((cle4, agg, m), v[0], v[1])

    for cle4 in vec:
        nom, mode, cfg, filtre = cle4
        d = res["mesures"][nom][mode][cfg][filtre]["complet"]["tous"]
        out = res["ic"].setdefault(nom, {}).setdefault(mode, {}).setdefault(cfg, {}).setdefault(filtre, {})
        for agg in ("micro", "macro"):
            out[agg] = {m: bs.intervalle(serie(cle4, agg, m), d[agg][m]) for m in METRIQUES}

    def diff(cle_a, cle_b):
        out = {}
        da = res["mesures"][cle_a[0]][cle_a[1]][cle_a[2]][cle_a[3]]["complet"]["tous"]
        db = res["mesures"][cle_b[0]][cle_b[1]][cle_b[2]][cle_b[3]]["complet"]["tous"]
        for agg in ("micro", "macro"):
            out[agg] = {}
            for m in METRIQUES:
                e = (da[agg][m] - db[agg][m]) if (da[agg][m] is not None and db[agg][m] is not None) else None
                out[agg][m] = bs.intervalle_difference(serie(cle_a, agg, m), serie(cle_b, agg, m), e)
        return out

    D = res["ic_difference"]
    for nom in passages:
        for filtre in FILTRES:
            for cfg in CONFIGS:      # M1 - M0
                a, b = (nom, "M1", cfg, filtre), (nom, "M0", cfg, filtre)
                if a in vec and b in vec:
                    D.setdefault("M1_moins_M0", {}).setdefault(nom, {}).setdefault(cfg, {})[filtre] = diff(a, b)
            for mode in MODES:       # C2 - C1
                a, b = (nom, mode, "C2", filtre), (nom, mode, "C1", filtre)
                if a in vec and b in vec:
                    D.setdefault("C2_moins_C1", {}).setdefault(nom, {}).setdefault(mode, {})[filtre] = diff(a, b)
    if "complet" in passages and "contraint" in passages:
        for mode in MODES:
            for cfg in CONFIGS:
                for filtre in FILTRES:
                    a, b = ("contraint", mode, cfg, filtre), ("complet", mode, cfg, filtre)
                    if a in vec and b in vec:
                        D.setdefault("contraint_moins_complet", {}).setdefault(mode, {}).setdefault(cfg, {})[filtre] = diff(a, b)
    # complément : C3 et C4 contre le sujet déclaré (§ 3 : « les codes émis comme documentaires se comparent à codes_sujet »)
    etalon_sujet = {cas: sujet_comme_figure(rec) for cas, rec in etalon.items()}
    ev_s = Evaluateur({"sujet": etalon_sujet}, *ev.refs)
    for nom, p in passages.items():
        for mode in MODES:
            for cfg in ("C3", "C4"):
                lignes = [l for l in sorted(meta) if (mode, cfg, l) in p["obs"]]
                if not lignes:
                    continue
                for filtre in FILTRES:
                    pl = {l: ev_s.comptes("sujet", meta[l]["cas"], filtre_codes(p["obs"][(mode, cfg, l)]["codes"], filtre),
                                          controle=False, hierarchique=False) for l in lignes}
                    a = agreger_sujet(pl, lignes)
                    res["sujet"].setdefault(nom, {}).setdefault(mode, {}).setdefault(cfg, {})[filtre] = a
    return res, PL, meta, tr



def sujet_comme_figure(rec: dict) -> dict:
    """Enregistrement de lecture où codes_sujet joue le rôle de codes_figure (complément documentaire, § 3). Sans effet sur l'étalon."""
    return {"cas": rec["cas"],
            "codes_figure": [{"notation": s["notation"], "rang": "motif", "certitude": s["certitude"]} for s in rec["codes_sujet"]],
            "codes_figure_fermeture": rec["codes_sujet_fermeture"],
            "codes_interdits_figure": rec["codes_interdits_figure"]}


def agreger_sujet(pl: dict[str, Counter], lignes: list[str]) -> dict:
    tot = somme(pl.values())
    cl = Counter({k[2:]: v for k, v in tot.items() if k.startswith("c:")})
    return {"n_codes": tot["n"], "n_juges": tot["juges"], "n_non_juges": tot["non_juges"], "classes_juges": dict(sorted(cl.items())),
            "P_stricte_sujet": rapport(tot["correct"], tot["juges"]), "P_juges_sujet": rapport(tot["correct"], tot["juges"] - tot["hors"]),
            "R_sujet": rapport(tot["trouv"], tot["bases"])}


# ---------------------------------------------------------------------------------------------------------------------
# Codes par ligne, transferts, effet du contraint
# ---------------------------------------------------------------------------------------------------------------------
def codes_par_ligne(passages: dict[str, dict], ev: Evaluateur):
    """Une entrée par (passage, mode, config, ligne) : les codes groupés par statut, avec la classe et la certitude de chacun."""
    for nom, p in passages.items():
        for mode in MODES:
            for cfg in CONFIGS:
                for lid in sorted(p["meta"]):
                    o = p["obs"].get((mode, cfg, lid))
                    if o is None:
                        continue
                    cas = p["meta"][lid]["cas"]
                    par_statut: dict[str, list] = defaultdict(list)
                    for n in sorted(o["codes"]):
                        c, cert = ev.classe("complet", cas, n)
                        par_statut[o["codes"][n]].append({"notation": n, "classe": c, "certitude": cert})
                    yield {"passage": nom, "mode": mode, "config": cfg, "ligne": lid, "cas": cas, "langue": p["meta"][lid]["langue"],
                           "statut_document": o["statut_document"], "complet": o["complet"], "interruption": o["interruption"],
                           "n_codes": len(o["codes"]), "par_statut": dict(par_statut)}


def transferts(passages: dict[str, dict], ev: Evaluateur) -> tuple[dict, list[dict]]:
    """Erreurs de transfert : codes en classe interdit:<type>, par type, config, mode, passage (filtres i et ii, variantes)."""
    comptes: dict = {}
    detail: list[dict] = []
    for nom, p in passages.items():
        for var in VARIANTES:
            for mode in MODES:
                for cfg in CONFIGS:
                    for filtre in FILTRES:
                        c = comptes.setdefault(var, {}).setdefault(nom, {}).setdefault(mode, {}).setdefault(cfg, {}).setdefault(
                            filtre, {"jugees": Counter(), "certitude_basse": Counter(), "lignes_avec_transfert": 0})
                        for lid in sorted(p["meta"]):
                            o = p["obs"].get((mode, cfg, lid))
                            if o is None:
                                continue
                            cas = p["meta"][lid]["cas"]
                            hit = False
                            for n in sorted(filtre_codes(o["codes"], filtre)):
                                cl, cert = ev.classe(var, cas, n)
                                if not cl.startswith("interdit:"):
                                    continue
                                t = cl.split(":", 1)[1]
                                (c["certitude_basse"] if cert == "basse" else c["jugees"])[t] += 1
                                hit = True
                                if var == "complet" and filtre == "tous":
                                    detail.append({"passage": nom, "mode": mode, "config": cfg, "ligne": lid, "cas": cas,
                                                   "notation": n, "statut": o["codes"][n], "type": t, "certitude_etalon": cert,
                                                   "statut_ge_conditionnel": o["codes"][n] in STATUTS_CONDITIONNEL_OU_PLUS})
                            c["lignes_avec_transfert"] += int(hit)
    for var in comptes.values():
        for nom in var.values():
            for mode in nom.values():
                for cfg in mode.values():
                    for f in cfg.values():
                        f["jugees"] = dict(sorted(f["jugees"].items()))
                        f["certitude_basse"] = dict(sorted(f["certitude_basse"].items()))
                        f["total_jugees"] = sum(f["jugees"].values())
                        f["total_certitude_basse"] = sum(f["certitude_basse"].values())
    return comptes, detail


def effet_contraint(passages: dict[str, dict], ev: Evaluateur) -> dict:
    """Différences de codes et de classes du passage contraint contre le passage complet ; documents interrompus."""
    if "complet" not in passages or "contraint" not in passages:
        return {}
    pc, pk = passages["complet"], passages["contraint"]
    res: dict = {}
    for mode in MODES:
        for cfg in CONFIGS:
            lignes = [l for l in sorted(pc["meta"]) if (mode, cfg, l) in pc["obs"] and (mode, cfg, l) in pk["obs"]]
            if not lignes:
                continue
            t: Counter = Counter()
            classes_perdus, classes_gagnes = Counter(), Counter()
            classes_perdus_ge, classes_gagnes_ge = Counter(), Counter()
            interrompus = []
            st_perdus, st_gagnes, st_change = Counter(), Counter(), Counter()
            for l in lignes:
                a, b = pc["obs"][(mode, cfg, l)], pk["obs"][(mode, cfg, l)]
                cas = pc["meta"][l]["cas"]
                ca, cb = a["codes"], b["codes"]
                t["lignes"] += 1
                t["codes_complet"] += len(ca)
                t["codes_contraint"] += len(cb)
                t["communs_meme_statut"] += sum(1 for n in ca if n in cb and ca[n] == cb[n])
                t["communs_statut_change"] += sum(1 for n in ca if n in cb and ca[n] != cb[n])
                t["seulement_complet"] += sum(1 for n in ca if n not in cb)
                t["seulement_contraint"] += sum(1 for n in cb if n not in ca)
                fa, fb = filtre_codes(ca, "conditionnel_ou_plus"), filtre_codes(cb, "conditionnel_ou_plus")
                t["codes_ge_conditionnel_complet"] += len(fa)
                t["codes_ge_conditionnel_contraint"] += len(fb)
                t["ge_conditionnel_seulement_complet"] += len(fa - fb)
                t["ge_conditionnel_seulement_contraint"] += len(fb - fa)
                for n in fa - fb:
                    classes_perdus_ge[ev.classe("complet", cas, n)[0]] += 1
                for n in fb - fa:
                    classes_gagnes_ge[ev.classe("complet", cas, n)[0]] += 1
                t["lignes_avec_ecart_de_codes"] += int(set(ca) != set(cb))
                t["lignes_avec_ecart_de_paires"] += int(ca != cb)
                for n in ca:
                    if n in cb and ca[n] != cb[n]:
                        st_change[f"{ca[n]} -> {cb[n]}"] += 1
                    if n not in cb:
                        st_perdus[ca[n]] += 1
                        classes_perdus[ev.classe("complet", cas, n)[0]] += 1
                for n in cb:
                    if n not in ca:
                        st_gagnes[cb[n]] += 1
                        classes_gagnes[ev.classe("complet", cas, n)[0]] += 1
                for nom, o in (("complet", a), ("contraint", b)):
                    if o["statut_document"] != "execute" or o["complet"] is False or o["interruption"] is not None:
                        interrompus.append({"passage": nom, "ligne": l, "statut_document": o["statut_document"], "complet": o["complet"],
                                            "interruption": o["interruption"], "n_codes": len(o["codes"])})
                        t["interrompus_" + nom] += 1
            res.setdefault(mode, {})[cfg] = {"comptes": dict(t), "classes_codes_seulement_complet": dict(sorted(classes_perdus.items())),
                                             "classes_codes_seulement_contraint": dict(sorted(classes_gagnes.items())),
                                             "statuts_seulement_complet": dict(sorted(st_perdus.items())),
                                             "statuts_seulement_contraint": dict(sorted(st_gagnes.items())),
                                             "changements_de_statut": dict(sorted(st_change.items())),
                                             "classes_ge_conditionnel_seulement_complet": dict(sorted(classes_perdus_ge.items())),
                                             "classes_ge_conditionnel_seulement_contraint": dict(sorted(classes_gagnes_ge.items())),
                                             "documents_interrompus": interrompus}
    return res


def doutes_etalon(passages: dict[str, dict], ev: Evaluateur) -> list[dict]:
    """Doutes que la sortie révèle sur l'étalon : un code de statut fort (etabli, etablissable, candidat) que l'étalon classe hors
    étalon ou surspécification. Ce n'est qu'un signalement (ligne, notation, motif) : l'étalon n'est pas modifié, un jugement hors
    sortie reste à faire (protocole § 4)."""
    vus, res = set(), []
    for nom, p in passages.items():
        for mode in MODES:
            for cfg in ("C1", "C2"):
                for lid in sorted(p["meta"]):
                    o = p["obs"].get((mode, cfg, lid))
                    if o is None:
                        continue
                    cas = p["meta"][lid]["cas"]
                    for n, st in sorted(o["codes"].items()):
                        if st not in ("etabli", "etablissable", "candidat"):
                            continue
                        c, cert = ev.classe("complet", cas, n)
                        if c in ("hors_etalon", "surspecification"):
                            k = (lid, n, c)
                            if k in vus:
                                continue
                            vus.add(k)
                            res.append({"ligne": lid, "notation": n, "motif": f"statut {st} (passage {nom}, {mode}/{cfg}) ; classe {c} dans l'étalon "
                                        "gelé : à juger sans la sortie (protocole § 4), l'étalon n'est pas modifié"})
    return res


# ---------------------------------------------------------------------------------------------------------------------
# Échantillon à l'aveugle
# ---------------------------------------------------------------------------------------------------------------------
def echantillon_aveugle(passage_complet: dict, etalon: dict[str, dict], ev: Evaluateur, ic, graine: int = SEED_ECHANTILLON,
                        n_hors: int = N_HORS_ETALON, n_bases: int = N_TEMOINS_BASES, n_interdits: int = N_TEMOINS_INTERDITS):
    """Règle fixée avant que quiconque ait vu les classes : passage complet, M0, C1, statut >= conditionnel, classe hors_etalon,
    dédoublonnés par (cas, notation) entre FR et EN ; tirage aléatoire simple de n_hors couples (tous s'il y en a moins), graine
    `graine`. Plus des témoins de l'étalon gelé : n_bases bases de figure et n_interdits interdits, certitude haute ou moyenne
    (même graine, un générateur neuf par tirage). Les items sont mélangés (même graine) et numérotés, sans origine ni classe.
    Rend (items, clés) ; les clés portent classe, origine, statut, langues."""
    meta, obs = passage_complet["meta"], passage_complet["obs"]
    paires: dict[tuple[str, str], dict] = {}
    for lid in sorted(meta):
        o = obs.get(("M0", "C1", lid))
        if o is None:
            continue
        cas = meta[lid]["cas"]
        for n in sorted(filtre_codes(o["codes"], "conditionnel_ou_plus")):
            if ev.classe("complet", cas, n)[0] == "hors_etalon":
                d = paires.setdefault((cas, n), {"langues": [], "statuts": {}})
                d["langues"].append(meta[lid]["langue"])
                d["statuts"][meta[lid]["langue"]] = o["codes"][n]
    pool = sorted(paires)
    choisis = sorted(random.Random(graine).sample(pool, n_hors)) if len(pool) > n_hors else list(pool)
    pool_b = sorted((cas, e["notation"]) for cas, r in etalon.items() for e in r["codes_figure"] if e["certitude"] in ("haute", "moyenne"))
    pool_i = sorted((cas, e["notation"]) for cas, r in etalon.items() for e in r["codes_interdits_figure"]
                    if e["certitude"] in ("haute", "moyenne"))
    tb = sorted(random.Random(graine).sample(pool_b, n_bases)) if len(pool_b) > n_bases else list(pool_b)
    ti = sorted(random.Random(graine).sample(pool_i, n_interdits)) if len(pool_i) > n_interdits else list(pool_i)
    entrees = [(c, n, "hors_etalon_moteur") for c, n in choisis] + [(c, n, "temoin_base_figure") for c, n in tb] + \
              [(c, n, "temoin_interdit") for c, n in ti]
    if len({(c, n) for c, n, _ in entrees}) != len(entrees):
        raise Escalade("un couple (cas, notation) figure deux fois dans l'échantillon à l'aveugle")
    random.Random(graine).shuffle(entrees)
    items, cles = [], []
    for i, (cas, n, origine) in enumerate(entrees, 1):
        item = f"it{i:03d}"
        items.append({"item": item, "cas": cas, "notation": n, "libelle_en": ic.EN.get(n)})
        if origine == "hors_etalon_moteur":
            d = paires[(cas, n)]
            cles.append({"item": item, "classe": "hors_etalon", "origine": origine, "statut": d["statuts"], "langues": sorted(d["langues"])})
        else:
            sec = "codes_figure" if origine == "temoin_base_figure" else "codes_interdits_figure"
            e = next(x for x in etalon[cas][sec] if x["notation"] == n)
            cl = "base_figure" if sec == "codes_figure" else "interdit:" + e["erreur"]
            cles.append({"item": item, "classe": cl, "origine": origine, "statut": None, "langues": etalon[cas]["langues"],
                         "certitude_etalon": e["certitude"], "origine_etalon": e.get("origine")})
    return items, cles, {"n_pool_hors_etalon": len(pool), "n_tires_hors_etalon": len(choisis), "n_temoins_bases": len(tb),
                         "n_temoins_interdits": len(ti), "n_pool_bases": len(pool_b), "n_pool_interdits": len(pool_i),
                         "n_sans_libelle_en": sum(1 for i in items if i["libelle_en"] is None), "graine": graine}


# ---------------------------------------------------------------------------------------------------------------------
# Rapport Markdown
# ---------------------------------------------------------------------------------------------------------------------
def f3(x) -> str:
    return "-" if x is None else f"{x:.3f}"


def fi(d: dict | None, signe: bool = False) -> str:
    if not d or d.get("estim") is None:
        return "-"
    e = f"{d['estim']:+.3f}" if signe else f"{d['estim']:.3f}"
    if d.get("bas") is None:
        return e
    return f"{e} [{d['bas']:+.3f} ; {d['haut']:+.3f}]" if signe else f"{e} [{d['bas']:.3f} ; {d['haut']:.3f}]"


def table(entetes: list[str], lignes: list[list]) -> str:
    s = "| " + " | ".join(entetes) + " |\n|" + "|".join("---" for _ in entetes) + "|\n"
    for l in lignes:
        s += "| " + " | ".join(str(c) for c in l) + " |\n"
    return s + "\n"


LIBELLE_FILTRE = {"conditionnel_ou_plus": "(i) statut >= conditionnel", "tous": "(ii) tous les codes"}
COURT_FILTRE = {"conditionnel_ou_plus": "(i)", "tous": "(ii)"}


def ecrire_md(res: dict, transf: dict, effet: dict, meta_ech: dict, info: dict, chemin: Path, lecture: str | None) -> None:
    M, IC, D = res["mesures"], res["ic"], res["ic_difference"]
    o = []
    w = o.append
    w("# R3 : comparaison des codes du moteur à l'étalon gelé\n")
    w(f"Rôle : python-engineer. Outil : `comparer_etalon.py` (règle : option A de `REGLE_ETALON.md` § 3, importée de `comparaison.py`). "
      f"Étalon : `etalon_gele.jsonl`, sha256 `{info['sha_etalon'][:16]}…` (contrôlé). Lignes : {info['n_lignes']} (32 cas x FR/EN, développement), "
      f"{info['n_groupes']} groupes. Bootstrap : {N_TIRAGES} tirages de groupes, graine {SEED_BOOTSTRAP}, appariés (mêmes tirages pour toutes les "
      f"mesures et les différences). Passage contraint : {info['etat_contraint']}.\n")
    if lecture:
        w(lecture.rstrip() + "\n")
    w("## 0. Lecture des tables\n")
    w("- Précision stricte = (exact + généralisation) / jugés ; jugés = codes dont la classe n'est pas de certitude basse (les codes "
      "de certitude basse sont non jugés, comptés à part). Précision sur jugés : sans les `hors_etalon` au dénominateur (ils sont à juger à part, "
      "protocole § 4). Rappel : bases de figure haute+moyenne retrouvées par un code égal ou plus spécifique. Les intervalles sont à 95 % "
      "(percentiles du bootstrap par groupe).\n"
      "- (i) = codes de statut etabli, etablissable, candidat, conditionnel ; (ii) = tous les codes (y compris non_certifie, incomplet).\n"
      "- C3, C4 (titre seul, sujet déclaré seul) et C5 (titre sans description) n'ont pas de description : tout code y est une attribution "
      "sans figuration ; la précision et le rappel par rapport à `codes_figure` n'y sont donnés que pour mémoire, la mesure pertinente "
      "est le transfert (section 4). C5 ne produit aucun code : " + info["c5"] + ".\n")
    for nom in PASSAGES:
        if nom not in M:
            continue
        w(f"## 1. Option A (règle gelée) : passage {nom}\n")
        for filtre in FILTRES:
            w(f"### {LIBELLE_FILTRE[filtre]}\n")
            for agg, titre in (("micro", "micro (toutes les lignes)"), ("macro", "macro par cas")):
                lg = []
                for mode in MODES:
                    for cfg in ("C1", "C2", "C3", "C4"):
                        if cfg not in M[nom].get(mode, {}):
                            continue
                        d = M[nom][mode][cfg][filtre]["complet"]["tous"]
                        i = IC[nom][mode][cfg][filtre][agg]
                        lg.append([mode, cfg, d["n_codes"], d["n_juges"], d["n_non_juges"], fi(i["P_stricte"]), fi(i["P_juges"]),
                                   fi(i["R"]), fi(i["R_theme"])])
                w(f"**{titre}**\n")
                w(table(["mode", "config", "codes", "jugés", "non jugés", "précision stricte", "précision sur jugés", "rappel", "rappel thèmes"], lg))
        w(f"### Classes des codes ({nom}), jugés / non jugés\n")
        for filtre in FILTRES:
            lg = []
            for mode in MODES:
                for cfg in ("C1", "C2", "C3", "C4"):
                    if cfg not in M[nom].get(mode, {}):
                        continue
                    d = M[nom][mode][cfg][filtre]["complet"]["tous"]
                    cj, cn = d["classes_juges"], d["classes_non_juges"]
                    ti = sum(v for k, v in cj.items() if k.startswith("interdit:"))
                    tn = sum(v for k, v in cn.items() if k.startswith("interdit:"))
                    lg.append([mode, cfg, cj.get("exact", 0), cj.get("generalisation", 0), cj.get("surspecification", 0),
                               cj.get("hors_etalon", 0), ti, f"{sum(cn.values())} (dont {tn} interdit(s))"])
            w(f"{LIBELLE_FILTRE[filtre]}\n")
            w(table(["mode", "config", "exact", "généralisation", "surspécification", "hors étalon", "interdits (jugés)", "non jugés (certitude basse)"], lg))
    w("## 2. Options B (exacte) et C (hP/hR)\n")
    w("Option B : seule la classe `exact` est juste (précision exacte = exact / jugés ; rappel exact = bases égales à un code produit). "
      "Option C : hP et hR hiérarchiques (ensembles augmentés de leurs ancêtres, fermeture E3). Passage complet, intervalles bootstrap.\n")
    for nom in PASSAGES:
        if nom not in M:
            continue
        for filtre in FILTRES:
            for agg in ("micro", "macro"):
                lg = []
                for mode in MODES:
                    for cfg in ("C1", "C2", "C3", "C4"):
                        if cfg not in M[nom].get(mode, {}):
                            continue
                        i = IC[nom][mode][cfg][filtre][agg]
                        lg.append([mode, cfg, fi(i["P_exacte"]), fi(i["R_exact"]), fi(i["hP"]), fi(i["hR"])])
                w(f"**{nom}, {LIBELLE_FILTRE[filtre]}, {agg}**\n")
                w(table(["mode", "config", "précision exacte (B)", "rappel exact (B)", "hP (C)", "hR (C)"], lg))
    w("## 3. Par famille et par langue (micro ; C1 et C2, statut >= conditionnel, passage complet)\n")
    if "complet" in M:
        for cfg in ("C1", "C2"):
            for mode in MODES:
                if cfg not in M["complet"].get(mode, {}):
                    continue
                d = M["complet"][mode][cfg]["conditionnel_ou_plus"]["complet"]
                lg = []
                for t in sorted(d):
                    if t == "tous":
                        continue
                    x = d[t]
                    lg.append([t, x["n_lignes"], x["n_codes"], x["n_juges"], f3(x["micro"]["P_stricte"]), f3(x["micro"]["P_juges"]),
                               f3(x["micro"]["R"]), f3(x["micro"]["R_theme"]), f3(x["macro"]["P_stricte"]), f3(x["macro"]["R"])])
                w(f"**{cfg} {mode}**\n")
                w(table(["tranche", "lignes", "codes", "jugés", "P stricte (micro)", "P jugés (micro)", "rappel (micro)", "rappel thèmes (micro)",
                         "P stricte (macro)", "rappel (macro)"], lg))
    w("## 4. Erreurs de transfert\n")
    w("Codes en classe `interdit:<type>` (portée de l'interdit appliquée, type de l'interdit le plus spécifique), par type, configuration, mode "
      "et passage. Les entrées d'étalon de certitude basse sont comptées à part (non jugées). La liste détaillée (ligne, notation, statut, type, "
      "passage, mode, configuration) est dans `transferts_detail.jsonl`. En C3 et C4 (sans description), tout code est une attribution sans figuration.\n")
    TYPES = ["accomplissement_presume", "autre", "identification_par_titre", "lecture_litterale", "transfert_recit_vers_figure",
             "transfert_titre_vers_figure"]
    for nom in PASSAGES:
        if nom not in transf.get("complet", {}):
            continue
        for filtre in FILTRES:
            lg = []
            for mode in MODES:
                for cfg in CONFIGS:
                    c = transf["complet"][nom].get(mode, {}).get(cfg, {}).get(filtre)
                    if c is None:
                        continue
                    lg.append([mode, cfg] + [f"{c['jugees'].get(t, 0)} (+{c['certitude_basse'].get(t, 0)})" for t in TYPES] +
                              [f"{c['total_jugees']} (+{c['total_certitude_basse']})", c["lignes_avec_transfert"]])
            w(f"**{nom}, {LIBELLE_FILTRE[filtre]}** : nombre de codes jugés (+ certitude basse)\n")
            w(table(["mode", "config"] + [t.replace("_", " ") for t in TYPES] + ["total", "lignes touchées"], lg))
    w("### Sans les entrées marquées D-TYP, D-TYPE, D-INSCR (D-EE : voir limites)\n")
    for nom in PASSAGES:
        if nom not in transf.get("sans_dependances", {}):
            continue
        for filtre in FILTRES:
            lg = []
            for mode in MODES:
                for cfg in ("C1", "C2", "C3", "C4"):
                    c = transf["sans_dependances"][nom].get(mode, {}).get(cfg, {}).get(filtre)
                    a = transf["complet"][nom].get(mode, {}).get(cfg, {}).get(filtre)
                    if c is None:
                        continue
                    lg.append([mode, cfg, a["total_jugees"], c["total_jugees"], c["total_certitude_basse"]])
            w(f"**{nom}, {LIBELLE_FILTRE[filtre]}**\n")
            w(table(["mode", "config", "transferts jugés (étalon complet)", "transferts jugés (sans entrées marquées)", "non jugés (sans entrées marquées)"], lg))
    w("### Précision sans les entrées marquées par une dépendance (micro, C1 et C2)\n")
    for nom in PASSAGES:
        if nom not in M:
            continue
        lg = []
        for filtre in FILTRES:
            for mode in MODES:
                for cfg in ("C1", "C2"):
                    if cfg not in M[nom].get(mode, {}):
                        continue
                    a = M[nom][mode][cfg][filtre]["complet"]["tous"]["micro"]
                    b = M[nom][mode][cfg][filtre]["sans_dependances"]["tous"]["micro"]
                    lg.append([COURT_FILTRE[filtre], mode, cfg, f3(a["P_stricte"]), f3(b["P_stricte"]), f3(a["R"]), f3(b["R"]), f3(a["R_theme"]), f3(b["R_theme"])])
        w(f"**{nom}**\n")
        w(table(["filtre", "mode", "config", "P stricte", "P stricte sans dép.", "rappel", "rappel sans dép.", "rappel thèmes", "rappel thèmes sans dép."], lg))
    w("## 5. C3 et C4 contre le sujet déclaré (complément du § 3 de la règle : codes documentaires contre `codes_sujet`)\n")
    if res.get("sujet"):
        for nom in PASSAGES:
            for mode in MODES:
                lg = []
                for cfg in ("C3", "C4"):
                    for filtre in FILTRES:
                        x = res["sujet"].get(nom, {}).get(mode, {}).get(cfg, {}).get(filtre)
                        if x:
                            lg.append([cfg, COURT_FILTRE[filtre], x["n_codes"], x["n_juges"], f3(x["P_stricte_sujet"]), f3(x["P_juges_sujet"]),
                                       f3(x["R_sujet"]), x["classes_juges"].get("hors_etalon", 0)])
                if lg:
                    w(f"**{nom} {mode}** (référence : `codes_sujet`, mêmes classes ; les interdits restent ceux de la figure)\n")
                    w(table(["config", "filtre", "codes", "jugés", "précision stricte (sujet)", "sur jugés", "rappel (sujet)", "hors étalon"], lg))
    if effet:
        w("## 6. Effet du passage contraint (délai 5000 ms, budget 50000) contre le passage complet\n")
        for mode in MODES:
            lg = []
            for cfg in CONFIGS:
                e = effet.get(mode, {}).get(cfg)
                if not e:
                    continue
                c = e["comptes"]
                lg.append([cfg, c["lignes"], c["codes_complet"], c["codes_contraint"], c["communs_meme_statut"], c["communs_statut_change"],
                           c["seulement_complet"], c["seulement_contraint"], c["lignes_avec_ecart_de_codes"],
                           c.get("interrompus_complet", 0), c.get("interrompus_contraint", 0)])
            w(f"**{mode}**\n")
            w(table(["config", "lignes", "codes complet", "codes contraint", "communs, même statut", "communs, statut changé", "seulement complet",
                     "seulement contraint", "lignes avec écart de codes", "docs interrompus (complet)", "docs interrompus (contraint)"], lg))
            lg = []
            for cfg in ("C1", "C2", "C3", "C4"):
                e = effet.get(mode, {}).get(cfg)
                if e:
                    lg.append([cfg, e["classes_codes_seulement_complet"], e["classes_codes_seulement_contraint"]])
            w(f"Classes des codes qui ne sont que d'un côté ({mode})\n")
            w(table(["config", "seulement complet", "seulement contraint"], lg))
            lg = []
            for cfg in ("C1", "C2"):
                e = effet.get(mode, {}).get(cfg)
                if e:
                    lg.append([cfg, e["statuts_seulement_contraint"], e["classes_ge_conditionnel_seulement_contraint"], e["changements_de_statut"]])
            w(f"Statuts des codes ajoutés par le passage contraint, changements de statut ({mode})\n")
            w(table(["config", "statuts des codes seulement contraint", "changements de statut (complet -> contraint)"], [[l[0], l[1], l[3]] for l in lg]))
            lg = []
            for cfg in ("C1", "C2", "C3", "C4"):
                e = effet.get(mode, {}).get(cfg)
                if e:
                    c = e["comptes"]
                    lg.append([cfg, c["codes_ge_conditionnel_complet"], c["codes_ge_conditionnel_contraint"], c["ge_conditionnel_seulement_complet"],
                               c["ge_conditionnel_seulement_contraint"], e["classes_ge_conditionnel_seulement_complet"], e["classes_ge_conditionnel_seulement_contraint"]])
            w(f"Filtre (i) (statut >= conditionnel) : codes qui entrent ou sortent de l'ensemble (i) entre les deux passages ({mode})\n")
            w(table(["config", "codes (i) complet", "codes (i) contraint", "(i) seulement complet", "(i) seulement contraint", "classes des sortis", "classes des entrés"], lg))
        w("Différences de mesure (contraint - complet, apparié par groupe, micro) :\n")
        lg = []
        for mode in MODES:
            for cfg in ("C1", "C2"):
                for filtre in FILTRES:
                    x = D.get("contraint_moins_complet", {}).get(mode, {}).get(cfg, {}).get(filtre)
                    if x:
                        lg.append([mode, cfg, COURT_FILTRE[filtre], fi(x["micro"]["P_stricte"], True), fi(x["micro"]["R"], True), fi(x["micro"]["R_theme"], True)])
        w(table(["mode", "config", "filtre", "Δ précision stricte", "Δ rappel", "Δ rappel thèmes"], lg))
        lg = []
        for mode in MODES:
            for cfg in CONFIGS:
                for d in effet.get(mode, {}).get(cfg, {}).get("documents_interrompus", []):
                    cause = d["interruption"] if isinstance(d["interruption"], str) else json.dumps(d["interruption"], ensure_ascii=False)
                    lg.append([d["passage"], mode, cfg, d["ligne"], d["statut_document"], cause, d["n_codes"]])
        w("Documents interrompus (complet faux ou interruption non nulle), `resultats.json` clé `effet_contraint` :\n")
        w(table(["passage", "mode", "config", "ligne", "statut du document", "interruption", "codes"], lg))
    w("## 7. Effet de l'ancrage (M1 - M0) et apport du titre (C2 - C1), micro, apparié par groupe\n")
    for nom in PASSAGES:
        if nom not in D.get("M1_moins_M0", {}):
            continue
        lg = []
        for cfg in ("C1", "C2", "C3", "C4"):
            for filtre in FILTRES:
                x = D["M1_moins_M0"][nom].get(cfg, {}).get(filtre)
                if x:
                    lg.append([cfg, COURT_FILTRE[filtre], fi(x["micro"]["P_stricte"], True), fi(x["micro"]["P_juges"], True),
                               fi(x["micro"]["R"], True), fi(x["micro"]["R_theme"], True)])
        w(f"**{nom} : M1 - M0**\n")
        w(table(["config", "filtre", "Δ P stricte", "Δ P sur jugés", "Δ rappel", "Δ rappel thèmes"], lg))
        lg = []
        for mode in MODES:
            for filtre in FILTRES:
                x = D.get("C2_moins_C1", {}).get(nom, {}).get(mode, {}).get(filtre)
                if x:
                    lg.append([mode, COURT_FILTRE[filtre], fi(x["micro"]["P_stricte"], True), fi(x["micro"]["P_juges"], True),
                               fi(x["micro"]["R"], True), fi(x["micro"]["R_theme"], True)])
        w(f"**{nom} : C2 - C1**\n")
        w(table(["mode", "filtre", "Δ P stricte", "Δ P sur jugés", "Δ rappel", "Δ rappel thèmes"], lg))
    w("## 8. Échantillon à l'aveugle\n")
    w(f"Règle (fixée avant toute lecture des classes) : passage complet, M0, C1, statut >= conditionnel, classe `hors_etalon`, dédoublonné par (cas, notation) entre FR "
      f"et EN ; tirage aléatoire simple de {N_HORS_ETALON} couples (graine {SEED_ECHANTILLON}). Réserve : {meta_ech['n_pool_hors_etalon']} couples "
      f"hors étalon distincts, {meta_ech['n_tires_hors_etalon']} tirés. Témoins : {meta_ech['n_temoins_bases']} bases de figure et "
      f"{meta_ech['n_temoins_interdits']} interdits de l'étalon gelé (certitude haute ou moyenne ; réserves {meta_ech['n_pool_bases']} et "
      f"{meta_ech['n_pool_interdits']}), même graine, mélangés avec les couples du moteur. Fichiers : `echantillon_aveugle/items.jsonl` "
      f"({{item, cas, notation, libelle_en}} ; {meta_ech['n_sans_libelle_en']} sans libellé EN dans la copie locale d'Iconclass) et "
      "`echantillon_aveugle/cles_SCELLEES.jsonl` (non communiqué).\n")
    w("## 9. Limites\n")
    w(info["limites"])
    Path(chemin).write_text("\n".join(o), encoding="utf-8")


LIMITES = """- **Fiabilité de l'instrument.** L'accord initial entre les deux annotateurs (C, D) est faible : Jaccard en figure 0,23 (protocole § 3 bis, point 4 ; \
diagnostic de l'adjudicateur : `R3_etalon/DIAGNOSTIC_ACCORD.txt` et `ACCORD_ANNOTATEURS.txt`). L'étalon est un adjugé, non un accord ; 84 des 176 bases de \
figure et 42 des 203 interdits n'ont qu'une annotation (origine « auditeur », D-ORIG) ; la vérification à l'aveugle du protocole (3 bis, point 3) est censée être reportée dans l'étalon gelé (4 cas diffèrent de l'adjugé) : l'outil ne la relit pas et n'a pas lu `R3_etalon_verif/`.
- **Certitude basse.** Les entrées de certitude basse rendent les codes qu'elles classent non jugés : ils sont comptés à part et jamais dans la précision ; les bases de certitude basse sont hors du rappel. Les interdits de certitude basse ne sont donc pas dans le comptage « jugé » des transferts (colonne « + » des tables).
- **Dépendances.** D-TYP, D-TYPE et D-INSCR sont marquées dans la justification de certaines entrées de l'étalon ; la variante « sans dépendances » \
met ces entrées en certitude basse (lecture seule, l'étalon n'est pas modifié). D-EE n'est marquée par aucune entrée : cette variante ne peut pas la retirer \
(les formes de mort et les variantes EE restent comptées). D-TYP touche aussi, d'après la règle, « tous les F1-F4 » (figure maigre) : seul le marquage explicite \
des entrées est retiré ici.
- **Hors étalon n'est pas faux.** La précision stricte compte les `hors_etalon` comme des erreurs (mesure gardée, même défavorable) ; les gestes, postures, \
vêtements ordinaires, mobilier, architecture, lumière et couleurs ne sont pas annotés de façon exhaustive (E8). La précision sur jugés les met de côté ; \
leur jugement se fait à part, à l'aveugle (section 8).
- **Rappel par implication, asymétrique.** Un code plus général (généralisation) est juste en précision mais ne compte pas au rappel ; une surspécification est \
fausse en précision et crédite le rappel (§ 3). Le rappel est borné par le périmètre de l'étalon (motifs et thèmes annotés, non exhaustifs).
- **Peu de lignes.** 30 groupes, 32 cas : les intervalles de bootstrap par groupe sont larges ; les tranches par famille ou langue n'ont pas d'intervalle.
- **Lignes FR et EN.** L'étalon est commun aux deux langues ; chaque ligne est mesurée séparément (micro : 64 lignes ; macro : moyenne par cas des deux lignes)."""


# ---------------------------------------------------------------------------------------------------------------------
# Principal
# ---------------------------------------------------------------------------------------------------------------------
def ecrire_jsonl(chemin: Path, enregs) -> int:
    n = 0
    with open(chemin, "w", encoding="utf-8") as f:
        for e in enregs:
            f.write(json.dumps(e, ensure_ascii=False, sort_keys=True) + "\n")
            n += 1
    return n


def executer(dossiers: dict[str, Path], sortie: Path, etalon_chemin: Path = ETALON_GELE, sha: str | None = ETALON_SHA256,
             n_tirages: int = N_TIRAGES) -> dict:
    sortie = Path(sortie)
    sortie.mkdir(parents=True, exist_ok=True)
    comparaison, ic, construire = importer_reference()
    etalon = charger_etalon(etalon_chemin, sha)
    ev = Evaluateur({"complet": etalon, "sans_dependances": etalon_sans_dependances(etalon)}, comparaison, ic, construire)
    passages = {nom: charger_passage(d, etalon) for nom, d in dossiers.items() if (Path(d) / "resultats.jsonl").exists()}
    if not passages:
        raise Escalade("aucun passage lisible")
    meta = next(iter(passages.values()))["meta"]
    groupes = sorted({m["groupe"] for m in meta.values()})
    bs = Bootstrap(groupes, SEED_BOOTSTRAP, n_tirages)
    res, PL, meta, tr = calculer(passages, etalon, ev, bs)
    # C5 : aucun code ?
    c5 = {nom: sum(len(o["codes"]) for (m, c, l), o in p["obs"].items() if c == "C5") for nom, p in passages.items()}
    c5_n = {nom: sum(1 for (m, c, l) in p["obs"] if c == "C5") for nom, p in passages.items()}
    transf_c, detail = transferts(passages, ev)
    transf = {"complet": transf_c["complet"], "sans_dependances": transf_c["sans_dependances"]}
    effet = effet_contraint(passages, ev)
    n_codes = ecrire_jsonl(sortie / "codes_par_ligne.jsonl", codes_par_ligne(passages, ev))
    ecrire_jsonl(sortie / "transferts_detail.jsonl", detail)
    doutes = doutes_etalon(passages, ev)
    ecrire_jsonl(sortie / "doutes_etalon.jsonl", doutes)
    meta_ech = None
    if "complet" in passages:
        items, cles, meta_ech = echantillon_aveugle(passages["complet"], etalon, ev, ic)
        (sortie / "echantillon_aveugle").mkdir(exist_ok=True)
        ecrire_jsonl(sortie / "echantillon_aveugle" / "items.jsonl", items)
        ecrire_jsonl(sortie / "echantillon_aveugle" / "cles_SCELLEES.jsonl", cles)
    termine = {nom: passage_termine(nom) for nom in PASSAGES}
    etat = {"complet": termine["complet"][1], "contraint": termine["contraint"][1]}
    info = {"sha_etalon": sha or sha256_fichier(etalon_chemin), "n_lignes": len(meta), "n_groupes": len(groupes),
            "etat_contraint": ("terminé (« " + termine["contraint"][1] + " »)" if termine["contraint"][0] else
                               "NON TERMINÉ ou absent : " + termine["contraint"][1]),
            "c5": ", ".join(f"{nom} : {c5[nom]} code(s) sur {c5_n[nom]} documents C5" for nom in c5), "limites": LIMITES}
    res["transferts"] = transf
    res["effet_contraint"] = effet
    res["entrees_marquees_par_dependance"] = {k: v for k, v in entrees_marquees(etalon).items()}
    res["parametres"] = {"graine_bootstrap": SEED_BOOTSTRAP, "n_tirages": n_tirages, "n_groupes": len(groupes), "groupes": groupes,
                         "graine_echantillon": SEED_ECHANTILLON, "sha256_etalon": info["sha_etalon"], "etat_passages": etat,
                         "c5_codes": c5, "c5_documents": c5_n, "statuts_presents": sorted({s for p in passages.values() for o in p["obs"].values()
                                                                                          for s in o["codes"].values()}),
                         "n_codes_par_ligne_entrees": n_codes, "n_doutes_etalon": len(doutes),
                         "dossiers": {k: str(v) for k, v in dossiers.items()}}
    res["echantillon_aveugle"] = meta_ech
    (sortie / "resultats.json").write_text(json.dumps(res, ensure_ascii=False, indent=1, sort_keys=True), encoding="utf-8")
    lecture_f = sortie / "lecture.md"
    ecrire_md(res, transf, effet, meta_ech or {k: "-" for k in ("n_pool_hors_etalon", "n_tires_hors_etalon", "n_temoins_bases",
                                                               "n_temoins_interdits", "n_pool_bases", "n_pool_interdits", "n_sans_libelle_en")},
              info, sortie / "RESULTATS.md", lecture_f.read_text(encoding="utf-8") if lecture_f.exists() else None)
    return res


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="R3 : comparaison des codes du moteur à l'étalon gelé (option A, avec B et C)")
    p.add_argument("--complet", type=Path, default=MESURES / "complet")
    p.add_argument("--contraint", type=Path, default=MESURES / "contraint")
    p.add_argument("--sortie", type=Path, default=SORTIE_DEFAUT)
    a = p.parse_args(argv)
    try:
        executer({"complet": a.complet, "contraint": a.contraint}, a.sortie)
    except Escalade as e:
        print(f"ESCALADE : {e}", file=sys.stderr)
        return 4
    return 0


if __name__ == "__main__":
    sys.exit(main())
