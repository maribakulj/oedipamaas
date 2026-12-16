#!/usr/bin/env python3
"""Compare les décisions du second arbitre à celles du premier, point par point.

Langage : Python, bibliothèque standard seulement. Justification : outillage de mesure du banc de compilation,
indépendant du moteur ; il ne juge rien, il compte des accords.

Usage :
    export LANG=C.UTF-8 LC_ALL=C.UTF-8
    python3 -I comparer.py --second DOSSIER_DECISIONS_SECOND_ARBITRE
        [--racine R] [--correspondance TSV] [--arbitrage DOSSIER] [--echantillon JSON]
        [--jugements JSON] [--sortie-json F] [--sortie-md F]

Entrée : un dossier de décisions du second arbitre au format `decision-arbitre/2`, restreintes aux points tirés
(une décision par unité, nommée `<id_anonyme>.json` ; à défaut, l'unité est retrouvée par `unite.notation` et
`unite.langue`). Chaque point est apparié au point tiré du premier arbitre par (point, valeur_X, valeur_Y) normalisés
(NFC, espaces réduits) ; deux points de même clé se répartissent dans l'ordre. Un point tiré non décidé, ou décidé
sans avoir été tiré, est signalé et fait sortir le programme avec le code 2 : aucun repli silencieux.

Sorties, par strate (P1 accords rouverts, P2 erreurs fondées sur une règle, P3 tirage de contrôle) :
  - accord sur la valeur retenue, accord sur le classement, accord conjoint, avec intervalle de Wilson à 95 % ;
  - la liste des désaccords.

Accord sur la valeur retenue (champ `retenue` : X, Y, premiere, nouvelle, les_deux). Les libellés `premiere` et
`nouvelle` ne désignent pas la même lecture d'un arbitre à l'autre ; la comparaison est donc :
  - X ou Y des deux côtés : accord si le même, désaccord sinon ;
  - les_deux des deux côtés : accord ; les_deux contre autre chose : désaccord ;
  - X ou Y d'un côté, `nouvelle` de l'autre : désaccord (une lecture nouvelle n'est ni X ni Y) ;
  - X ou Y d'un côté, `premiere` de l'autre : accord seulement si `valeur_premiere` de ce dernier égale (normalisée)
    la valeur de X (ou Y) du premier, sinon désaccord ;
  - `premiere` ou `nouvelle` des deux côtés : accord si les textes comparés (valeur_premiere pour `premiere`,
    decision pour `nouvelle`) sont égaux après normalisation, sinon INDÉTERMINÉ : deux lectures libres, qu'un
    jugement humain doit comparer. Les indéterminés sont comptés à part ; les taux sont donnés en borne basse
    (indéterminés en désaccord) et en borne haute (en accord). Un fichier `--jugements` (JSON
    {"<id_anonyme>#<indice_point>": "accord" | "desaccord"}) les résout.
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import math
import sys
import unicodedata
from pathlib import Path

RACINE_DEFAUT = Path("/home/user/donnees/banc_compilation/developpement/adjudication")
Z95 = 1.959963984540054
RETENUES = {"X", "Y", "premiere", "nouvelle", "les_deux"}
CLASSEMENTS = {"erreur_annotation", "intrinseque", "erreur_des_deux", "lecture_ajoutee", "desaccord_de_forme"}
STRATES = ("P1", "P2", "P3")


class ErreurEntree(Exception):
    pass


def norm(s: str) -> str:
    return " ".join(unicodedata.normalize("NFC", s).split())


def wilson(k: int, n: int, z: float = Z95):
    """Intervalle de Wilson (proportion k/n). Renvoie (None, None) si n == 0."""
    if n == 0:
        return (None, None)
    p = k / n
    d = 1 + z * z / n
    centre = (p + z * z / (2 * n)) / d
    demi = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    bas = 0.0 if k == 0 else max(0.0, centre - demi)
    haut = 1.0 if k == n else min(1.0, centre + demi)
    return (bas, haut)


# --------------------------------------------------------------------------------------------- comparaison


def comparer_retenue(p1: dict, p2: dict) -> str:
    """'accord', 'desaccord' ou 'indetermine' (voir la docstring du module)."""
    r1, r2 = p1["retenue"], p2["retenue"]
    xy = {"X", "Y"}
    if r1 in xy and r2 in xy:
        return "accord" if r1 == r2 else "desaccord"
    if r1 == "les_deux" or r2 == "les_deux":
        return "accord" if r1 == r2 else "desaccord"
    if r1 in xy or r2 in xy:
        (a, pa), (b, pb) = ((r1, p1), (r2, p2)) if r1 in xy else ((r2, p2), (r1, p1))
        # a est X ou Y (valeur dans pa), b est premiere ou nouvelle (dans pb)
        if b == "nouvelle":
            return "desaccord"
        return "accord" if norm(pb["valeur_premiere"]) == norm(pa["valeur_" + a]) else "desaccord"
    # premiere / nouvelle des deux côtés
    t1 = p1["valeur_premiere"] if r1 == "premiere" else p1["decision"]
    t2 = p2["valeur_premiere"] if r2 == "premiere" else p2["decision"]
    return "accord" if norm(t1) == norm(t2) else "indetermine"


def comparer_classement(p1: dict, p2: dict) -> bool:
    return p1["classement"] == p2["classement"]


# --------------------------------------------------------------------------------------------- chargement


def lire_correspondance(chemin: Path):
    with open(chemin, encoding="utf-8", newline="") as f:
        lecteur = csv.DictReader(f, delimiter="\t", quoting=csv.QUOTE_NONE)
        return list(lecteur)


def charger_premier(lignes, dossier_arbitrage: Path):
    """Charge les décisions du premier arbitre citées par la correspondance, vérifie leur empreinte."""
    cache = {}
    for l in lignes:
        f = l["fichier_decision"]
        if f not in cache:
            chemin = dossier_arbitrage / f
            if not chemin.is_file():
                raise ErreurEntree(f"décision du premier arbitre introuvable : {chemin}")
            h = hashlib.sha256(chemin.read_bytes()).hexdigest()
            if h != l["sha256_decision"]:
                raise ErreurEntree(f"empreinte différente pour {chemin} (la décision du premier arbitre a changé)")
            cache[f] = json.loads(chemin.read_text(encoding="utf-8"))
    return cache


def valider_point(p, ou: str):
    for k in ("point", "valeur_X", "valeur_Y", "retenue", "classement"):
        if k not in p or not isinstance(p[k], str) or not p[k]:
            raise ErreurEntree(f"{ou} : champ `{k}` absent ou vide")
    if p["retenue"] not in RETENUES:
        raise ErreurEntree(f"{ou} : retenue inconnue {p['retenue']!r}")
    if p["classement"] not in CLASSEMENTS:
        raise ErreurEntree(f"{ou} : classement inconnu {p['classement']!r}")
    if p["retenue"] == "premiere" and not p.get("valeur_premiere"):
        raise ErreurEntree(f"{ou} : `valeur_premiere` requise quand retenue = premiere")
    if p["retenue"] in ("premiere", "nouvelle") and not p.get("decision"):
        raise ErreurEntree(f"{ou} : `decision` requise quand retenue = {p['retenue']}")


def charger_second(dossier: Path, lignes):
    """Renvoie {id_anonyme: decision} ; identifie l'unité par le nom du fichier, sinon par notation et langue."""
    ids = {l["id_anonyme"] for l in lignes}
    par_nl = {}
    for l in lignes:
        par_nl.setdefault((l["notation"], l["langue"]), set()).add(l["id_anonyme"])
    res = {}
    fichiers = sorted(dossier.glob("*.json"))
    if not fichiers:
        raise ErreurEntree(f"aucune décision `*.json` dans {dossier}")
    for chemin in fichiers:
        d = json.loads(chemin.read_text(encoding="utf-8"))
        if d.get("version_schema") != "decision-arbitre/2":
            raise ErreurEntree(f"{chemin.name} : version_schema attendu decision-arbitre/2")
        if not isinstance(d.get("points"), list):
            raise ErreurEntree(f"{chemin.name} : `points` absent")
        if chemin.stem in ids:
            ida = chemin.stem
        else:
            u = d.get("unite") or {}
            cand = par_nl.get((u.get("notation"), u.get("langue")), set())
            if len(cand) != 1:
                raise ErreurEntree(f"{chemin.name} : unité non identifiable ({len(cand)} candidat(s))")
            ida = next(iter(cand))
        if ida in res:
            raise ErreurEntree(f"{chemin.name} : deux décisions pour l'unité {ida}")
        for i, p in enumerate(d["points"]):
            valider_point(p, f"{chemin.name}, point {i}")
        res[ida] = d
    return res


def apparier(lignes, premiers, seconds):
    """Apparie les points tirés aux points du second arbitre. Renvoie (paires, manquants, hors_echantillon)."""
    paires, manquants = [], []
    par_unite = {}
    for l in lignes:
        par_unite.setdefault(l["id_anonyme"], []).append(l)
    hors = []
    for ida, ls in par_unite.items():
        d2 = seconds.get(ida)
        pts2 = list(d2["points"]) if d2 else []
        utilises = [False] * len(pts2)
        for l in sorted(ls, key=lambda x: int(x["indice_point"])):
            p1 = premiers[l["fichier_decision"]]["points"][int(l["indice_point"])]
            cle = (norm(p1["point"]), norm(p1["valeur_X"]), norm(p1["valeur_Y"]))
            trouve = None
            for j, p2 in enumerate(pts2):
                if not utilises[j] and (norm(p2["point"]), norm(p2["valeur_X"]), norm(p2["valeur_Y"])) == cle:
                    trouve = j
                    break
            if trouve is None:
                manquants.append(l)
            else:
                utilises[trouve] = True
                paires.append((l, p1, pts2[trouve]))
        for j, p2 in enumerate(pts2):
            if not utilises[j]:
                hors.append({"id_anonyme": ida, "point": p2["point"], "valeur_X": p2["valeur_X"], "valeur_Y": p2["valeur_Y"]})
    for ida in seconds:
        if ida not in par_unite:
            hors.append({"id_anonyme": ida, "point": "(unité entière)", "valeur_X": "", "valeur_Y": ""})
    return paires, manquants, hors


# --------------------------------------------------------------------------------------------- statistiques


def taux(k: int, n: int):
    lo, hi = wilson(k, n)
    return {"k": k, "n": n, "taux": (k / n if n else None), "ic95_bas": lo, "ic95_haut": hi}


def resumer(resultats, strate: str | None):
    lst = [r for r in resultats if strate is None or r["strate"] == strate]
    n = len(lst)
    ret_acc = sum(1 for r in lst if r["statut_retenue"] == "accord")
    ret_ind = sum(1 for r in lst if r["statut_retenue"] == "indetermine")
    cl_acc = sum(1 for r in lst if r["classement_accord"])
    conj_min = sum(1 for r in lst if r["statut_retenue"] == "accord" and r["classement_accord"])
    conj_ind = sum(1 for r in lst if r["statut_retenue"] == "indetermine" and r["classement_accord"])
    return {
        "n_points": n,
        "valeur_retenue_borne_basse": taux(ret_acc, n),
        "valeur_retenue_borne_haute": taux(ret_acc + ret_ind, n),
        "valeur_retenue_indetermines": ret_ind,
        "classement": taux(cl_acc, n),
        "conjoint_borne_basse": taux(conj_min, n),
        "conjoint_borne_haute": taux(conj_min + conj_ind, n),
        "matrice_classement": matrice(lst),
    }


def matrice(lst):
    m = {}
    for r in lst:
        c = f"{r['classement_premier']} -> {r['classement_second']}"
        m[c] = m.get(c, 0) + 1
    return dict(sorted(m.items()))


def pondere_p3(resultats, pools_par_lot):
    """Estimation de l'accord sur P3 pondérée par lot (poids = taille du pool du lot / effectif tiré du lot)."""
    lst = [r for r in resultats if r["strate"] == "P3"]
    out = {}
    for nom, test in (("valeur_retenue_borne_basse", lambda r: r["statut_retenue"] == "accord"),
                      ("valeur_retenue_borne_haute", lambda r: r["statut_retenue"] in ("accord", "indetermine")),
                      ("classement", lambda r: r["classement_accord"])):
        num = den = 0.0
        for lot in sorted({r["lot"] for r in lst}):
            sel = [r for r in lst if r["lot"] == lot]
            poids = pools_par_lot[lot] / len(sel)
            num += poids * sum(1 for r in sel if test(r))
            den += poids * len(sel)
        out[nom] = (num / den) if den else None
    return out


def analyser(lignes, premiers, seconds, jugements=None, pools=None):
    jugements = jugements or {}
    paires, manquants, hors = apparier(lignes, premiers, seconds)
    resultats = []
    avert = []
    utilises = set()
    for l, p1, p2 in paires:
        cle_j = f"{l['id_anonyme']}#{l['indice_point']}"
        st = comparer_retenue(p1, p2)
        if cle_j in jugements:
            if st == "indetermine":
                if jugements[cle_j] not in ("accord", "desaccord"):
                    raise ErreurEntree(f"jugement invalide pour {cle_j} : {jugements[cle_j]!r}")
                st = jugements[cle_j]
                utilises.add(cle_j)
            else:
                avert.append(f"jugement fourni pour {cle_j}, ignoré : la comparaison est déterminée ({st})")
        resultats.append(
            {
                "id_anonyme": l["id_anonyme"], "strate": l["strate"], "lot": l["lot"], "notation": l["notation"],
                "langue": l["langue"], "indice_point": int(l["indice_point"]), "point": p1["point"],
                "retenue_premier": p1["retenue"], "retenue_second": p2["retenue"],
                "statut_retenue": st,
                "classement_premier": p1["classement"], "classement_second": p2["classement"],
                "classement_accord": comparer_classement(p1, p2),
                "cle_jugement": cle_j,
            }
        )
    for cle_j in jugements:
        if cle_j not in utilises and not any(r["cle_jugement"] == cle_j for r in resultats):
            avert.append(f"jugement fourni pour {cle_j}, absent des résultats")
    rapport = {
        "par_strate": {s: resumer(resultats, s) for s in STRATES},
        "toutes_strates_non_ponderees": resumer(resultats, None),
        "desaccords": [r for r in resultats if r["statut_retenue"] != "accord" or not r["classement_accord"]],
        "points_manquants": [
            {"id_anonyme": l["id_anonyme"], "strate": l["strate"], "indice_point": int(l["indice_point"]), "point": l["point"]}
            for l in manquants
        ],
        "points_hors_echantillon": hors,
        "avertissements": avert,
    }
    if pools:
        rapport["p3_pondere_par_lot"] = pondere_p3(resultats, pools)
    return rapport


# --------------------------------------------------------------------------------------------- rendu


def pct(t):
    if t["taux"] is None:
        return "n/a"
    return f"{100 * t['taux']:.1f} % ({t['k']}/{t['n']}), IC95 [{100 * t['ic95_bas']:.1f} ; {100 * t['ic95_haut']:.1f}]"


def rendre_md(rapport) -> str:
    L = ["# Comparaison second arbitre / premier arbitre", ""]
    if rapport["points_manquants"] or rapport["points_hors_echantillon"]:
        L += ["**ATTENTION : appariement incomplet.**", "",
              f"- points tirés non décidés par le second arbitre : {len(rapport['points_manquants'])}",
              f"- points décidés sans avoir été tirés : {len(rapport['points_hors_echantillon'])}", ""]
    for nom, titre in (("P1", "P1 : accords rouverts"), ("P2", "P2 : erreurs fondées sur une règle"),
                       ("P3", "P3 : tirage de contrôle"), (None, "Toutes strates, non pondéré (indicatif : les strates n'ont pas la même probabilité de tirage)")):
        r = rapport["par_strate"][nom] if nom else rapport["toutes_strates_non_ponderees"]
        L += [f"## {titre}", "", f"- points comparés : {r['n_points']}",
              f"- valeur retenue, borne basse (indéterminés en désaccord) : {pct(r['valeur_retenue_borne_basse'])}"]
        if r["valeur_retenue_indetermines"]:
            L.append(f"- valeur retenue, borne haute (indéterminés en accord) : {pct(r['valeur_retenue_borne_haute'])} "
                     f"({r['valeur_retenue_indetermines']} indéterminé(s))")
        L += [f"- classement : {pct(r['classement'])}",
              f"- accord conjoint, borne basse : {pct(r['conjoint_borne_basse'])}"]
        if r["valeur_retenue_indetermines"]:
            L.append(f"- accord conjoint, borne haute : {pct(r['conjoint_borne_haute'])}")
        if r["matrice_classement"]:
            L += ["", "Classements (premier -> second) :", ""] + [f"- {k} : {v}" for k, v in r["matrice_classement"].items()]
        L.append("")
    if "p3_pondere_par_lot" in rapport:
        w = rapport["p3_pondere_par_lot"]
        L += ["## P3 pondéré par lot (estimation ponctuelle)", ""] + [
            f"- {k} : {100 * v:.1f} %" for k, v in w.items() if v is not None] + [""]
    L += ["## Désaccords", ""]
    if not rapport["desaccords"]:
        L += ["Aucun.", ""]
    for r in rapport["desaccords"]:
        L.append(
            f"- {r['id_anonyme']} [{r['strate']}, lot {r['lot']}, {r['notation']} ({r['langue']})] `{r['point']}` "
            f"(point n° {r['indice_point']} de la décision) : retenue {r['retenue_premier']} / {r['retenue_second']} "
            f"({r['statut_retenue']}) ; classement {r['classement_premier']} / {r['classement_second']}"
            f"{'' if r['classement_accord'] else ' (différent)'}")
    if rapport["points_manquants"]:
        L += ["", "## Points tirés non décidés", ""] + [
            f"- {m['id_anonyme']} [{m['strate']}] `{m['point']}` (n° {m['indice_point']})" for m in rapport["points_manquants"]]
    if rapport["points_hors_echantillon"]:
        L += ["", "## Points décidés hors échantillon", ""] + [
            f"- {m['id_anonyme']} `{m['point']}`" for m in rapport["points_hors_echantillon"]]
    if rapport["avertissements"]:
        L += ["", "## Avertissements", ""] + [f"- {a}" for a in rapport["avertissements"]]
    return "\n".join(L) + "\n"


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--second", type=Path, required=True, help="dossier des décisions du second arbitre")
    ap.add_argument("--racine", type=Path, default=RACINE_DEFAUT)
    ap.add_argument("--correspondance", type=Path)
    ap.add_argument("--arbitrage", type=Path)
    ap.add_argument("--echantillon", type=Path, help="prive/echantillon.json (pour la pondération de P3)")
    ap.add_argument("--jugements", type=Path)
    ap.add_argument("--sortie-json", type=Path)
    ap.add_argument("--sortie-md", type=Path)
    a = ap.parse_args(argv)
    corr = a.correspondance or a.racine / "second_arbitre" / "prive" / "correspondance.tsv"
    arb = a.arbitrage or a.racine / "arbitrage"
    try:
        lignes = lire_correspondance(corr)
        premiers = charger_premier(lignes, arb)
        seconds = charger_second(a.second, lignes)
        jug = json.loads(a.jugements.read_text(encoding="utf-8")) if a.jugements else None
        pools = None
        if a.echantillon:
            ech = json.loads(a.echantillon.read_text(encoding="utf-8"))
            pools = ech["pools_par_lot"]["hors_P1 (pool de P3)"]
        rapport = analyser(lignes, premiers, seconds, jug, pools)
    except ErreurEntree as e:
        print(f"erreur : {e}", file=sys.stderr)
        return 1
    md = rendre_md(rapport)
    print(md)
    if a.sortie_md:
        a.sortie_md.write_text(md, encoding="utf-8")
    if a.sortie_json:
        a.sortie_json.write_text(json.dumps(rapport, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return 2 if (rapport["points_manquants"] or rapport["points_hors_echantillon"]) else 0


if __name__ == "__main__":
    sys.exit(main())
