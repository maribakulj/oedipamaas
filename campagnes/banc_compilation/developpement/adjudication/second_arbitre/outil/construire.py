#!/usr/bin/env python3
"""Construit l'échantillon et les paquets du contrôle par un second arbitre.

Langage : Python, bibliothèque standard seulement. Justification : outillage de mesure du banc de compilation
(comme `../../outil/preparer_adjudication.py`), indépendant du moteur ; il ne juge aucune fiche et ne modifie
rien sous `arbitrage/` ni `paquets/` (lecture seule).

Usage (depuis n'importe quel dossier) :
    export LANG=C.UTF-8 LC_ALL=C.UTF-8
    python3 -I construire.py tirer     [--racine R] [--graine 20261215] [--force]
    python3 -I construire.py manifeste [--racine R]

Échantillon (spécification du contrôle) :
  P1 : tous les points d'accords rouverts (O-9, O-4/O-14 de DECISIONS_ORCHESTRATEUR.md) ;
  P2 : 40 points `erreur_annotation` ou `erreur_des_deux` dont `regles` est non vide, stratifiés par lot ;
  P3 : 40 points parmi tous les autres, stratifiés par lot.
  Exclus : les unités non tranchées (sans décision : O-18 pour 207485a9, 7195d83c du lot 10).
Le tirage est déterministe et ne dépend pas du générateur aléatoire de Python : les points d'une strate et d'un lot
sont classés par sha256("graine|strate|lot|fichier_decision|indice_point") croissant, et les k premiers sont pris.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import os
import re
import shutil
import sys
import unicodedata
from pathlib import Path

RACINE_DEFAUT = Path("/home/user/donnees/banc_compilation/developpement/adjudication")
GRAINE_DEFAUT = 20261215
LOTS = [f"{i:02d}" for i in range(1, 11)]
EXCLUS_ATTENDUS = {"207485a9", "7195d83c"}  # O-18 et bilan du lot 10 : unités non tranchées
N_P2 = 40
N_P3 = 40
MIN_PAR_LOT = 2
CLASSES_P2 = {"erreur_annotation", "erreur_des_deux"}

# Règle de repérage mécanique des accords rouverts (voir REGLE_REPERAGE).
FORMULE_IDENTITE = re.compile(r"^\s*(m[êe]mes?\b|le m[êe]me\b|la m[êe]me\b|identique\b|idem\b)", re.IGNORECASE)

REGLE_REPERAGE = (
    "Un point est un accord rouvert (repérage mécanique) si, après normalisation (NFC, espaces réduits), "
    "(a) valeur_X == valeur_Y et classement != desaccord_de_forme, ou "
    "(b) classement == erreur_des_deux et valeur_X ou valeur_Y commence par une formule d'identité "
    "(même, mêmes, le même, la même, identique, idem). Les points listés par les BILAN_ARBITRE.md "
    "(prive/entrees_bilans.json) sont ajoutés. P1 = repérage mécanique U bilans ; les écarts entre les deux "
    "ensembles sont inscrits au manifeste."
)


def norm(s: str) -> str:
    return " ".join(unicodedata.normalize("NFC", s).split())


def sha256_fichier(chemin: Path) -> str:
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def cle_tirage(graine: int, strate: str, lot: str, fichier: str, indice: int) -> str:
    return hashlib.sha256(f"{graine}|{strate}|{lot}|{fichier}|{indice}".encode("utf-8")).hexdigest()


# --------------------------------------------------------------------------------------------- chargement


def charger_points(racine: Path):
    """Tous les points de toutes les décisions : liste de dicts (lecture seule)."""
    pts = []
    for lot in LOTS:
        for chemin in sorted((racine / "arbitrage" / f"lot_{lot}" / "decisions").glob("*.json")):
            d = json.loads(chemin.read_text(encoding="utf-8"))
            if d.get("version_schema") != "decision-arbitre/2":
                raise SystemExit(f"schéma inattendu : {chemin}")
            parties = d["fiches"]["X"].split("/")
            id_unite = parties[-2]
            if parties[1] != f"lot_{lot}" or d["fiches"]["Y"].split("/")[-2] != id_unite:
                raise SystemExit(f"incohérence de chemins de fiches : {chemin}")
            rel = str(chemin.relative_to(racine / "arbitrage"))
            sha = sha256_fichier(chemin)
            for i, p in enumerate(d["points"]):
                pts.append(
                    {
                        "lot": lot,
                        "id_unite": id_unite,
                        "notation": d["unite"]["notation"],
                        "langue": d["unite"]["langue"],
                        "fichier": rel,
                        "sha256": sha,
                        "indice": i,
                        "point": p,
                    }
                )
    return pts


def unites_sans_decision(racine: Path, pts):
    avec = {(q["lot"], q["id_unite"]) for q in pts}
    sans = set()
    for lot in LOTS:
        for rep in (racine / "paquets" / f"lot_{lot}" / "phase2").iterdir():
            if rep.is_dir() and (lot, rep.name) not in avec:
                sans.add(rep.name)
    return sans


# --------------------------------------------------------------------------------------------- repérage


def accord_mecanique(p: dict) -> str | None:
    x, y = norm(p["valeur_X"]), norm(p["valeur_Y"])
    if x == y and p["classement"] != "desaccord_de_forme":
        return "a"
    if p["classement"] == "erreur_des_deux" and (FORMULE_IDENTITE.search(x) or FORMULE_IDENTITE.search(y)):
        return "b"
    return None


def resoudre_bilans(racine: Path, pts):
    """Résout prive/entrees_bilans.json en clés (fichier, indice). Aucune résolution ambiguë n'est tolérée."""
    donnees = json.loads((racine / "second_arbitre" / "prive" / "entrees_bilans.json").read_text(encoding="utf-8"))
    res = {}
    for e in donnees["entrees"]:
        if "|" in e["unite"]:
            notation, langue = e["unite"].split("|")
            cand = [q for q in pts if q["lot"] == e["lot"] and q["notation"] == notation and q["langue"] == langue]
        else:
            cand = [q for q in pts if q["lot"] == e["lot"] and q["id_unite"] == e["unite"]]
        cand = [q for q in cand if q["point"]["point"] == e["point"]]
        if "classement" in e:
            cand = [q for q in cand if q["point"]["classement"] == e["classement"]]
        if "contient" in e:
            sous = e["contient"].lower()
            cand = [q for q in cand if sous in (q["point"]["valeur_X"] + " " + q["point"]["valeur_Y"]).lower()]
        if len(cand) != 1:
            raise SystemExit(f"entrée de bilan non résolue de façon unique ({len(cand)} candidats) : {e}")
        cle = (cand[0]["fichier"], cand[0]["indice"])
        if cle in res:
            raise SystemExit(f"entrée de bilan en double : {e}")
        res[cle] = e
    return res


# --------------------------------------------------------------------------------------------- allocation


def allouer(effectifs_pool: dict, total: int, minimum: int) -> dict:
    """Allocation proportionnelle par lot avec plancher `minimum` (plus grands restes), plafonnée au pool."""
    lots = sorted(effectifs_pool)
    fixes = {}
    libres = [l for l in lots]
    while True:
        reste = total - sum(fixes.values())
        somme = sum(effectifs_pool[l] for l in libres)
        quotas = {l: reste * effectifs_pool[l] / somme for l in libres}
        nouveaux = [l for l in libres if quotas[l] < minimum]
        if not nouveaux:
            break
        for l in nouveaux:
            fixes[l] = min(minimum, effectifs_pool[l])
            libres.remove(l)
    alloc = dict(fixes)
    plancher = {l: int(math.floor(quotas[l])) for l in libres}
    manque = reste - sum(plancher.values())
    ordre = sorted(libres, key=lambda l: (-(quotas[l] - plancher[l]), l))
    for l in libres:
        alloc[l] = plancher[l]
    for l in ordre[:manque]:
        alloc[l] += 1
    for l in lots:
        if alloc[l] > effectifs_pool[l]:
            raise SystemExit(f"pool trop petit pour le lot {l}")
    if sum(alloc.values()) != total:
        raise SystemExit("allocation incohérente")
    return alloc


def tirer_strate(pool, strate: str, total: int, graine: int):
    par_lot = {l: [q for q in pool if q["lot"] == l] for l in LOTS}
    alloc = allouer({l: len(v) for l, v in par_lot.items()}, total, MIN_PAR_LOT)
    choisis = []
    for l in LOTS:
        classes = sorted(par_lot[l], key=lambda q: cle_tirage(graine, strate, l, q["fichier"], q["indice"]))
        choisis.extend(classes[: alloc[l]])
    return choisis, alloc, {l: len(v) for l, v in par_lot.items()}


# --------------------------------------------------------------------------------------------- paquets


def ecrire_points_md(chemin: Path, id_anon: str, points):
    lignes = [
        f"# Points à décider : unité {id_anon}",
        "",
        "Tu décides **seulement** les points ci-dessous (les autres points de l'unité ne sont pas à adjuger). "
        "Chaque point est donné avec son nom et les valeurs de X et de Y, telles que le relevé de l'unité les cite. "
        "Deux points peuvent porter le même nom : ils se distinguent par leurs valeurs.",
        "",
    ]
    for n, q in enumerate(points, 1):
        p = q["point"]
        lignes += [f"## Point {n} : `{p['point']}`", "", f"- **X** : {p['valeur_X']}", f"- **Y** : {p['valeur_Y']}", ""]
    chemin.write_text("\n".join(lignes), encoding="utf-8")


def tirer(racine: Path, graine: int, force: bool):
    sortie = racine / "second_arbitre"
    if (sortie / "paquets").exists() and any((sortie / "paquets").iterdir()):
        if not force:
            raise SystemExit("paquets déjà présents : relancer avec --force pour les refaire (aucun écrasement silencieux)")
        for rep in (sortie / "paquets").iterdir():
            shutil.rmtree(rep)
        for nom in ("index_phase1.md", "index_phase2.md"):
            if (sortie / nom).exists():
                (sortie / nom).unlink()
        prive = sortie / "prive"
        os.chmod(prive, 0o755)
        for nom in ("correspondance.tsv", "echantillon.json"):
            if (prive / nom).exists():
                os.chmod(prive / nom, 0o644)
                (prive / nom).unlink()

    pts = charger_points(racine)
    sans = unites_sans_decision(racine, pts)
    if sans != EXCLUS_ATTENDUS:
        raise SystemExit(f"unités sans décision inattendues : {sorted(sans)} (attendu {sorted(EXCLUS_ATTENDUS)})")

    # Repérage des accords rouverts.
    bilans = resoudre_bilans(racine, pts)
    meca = {}
    for q in pts:
        r = accord_mecanique(q["point"])
        if r:
            meca[(q["fichier"], q["indice"])] = r
    cles_p1 = set(meca) | set(bilans)
    par_cle = {(q["fichier"], q["indice"]): q for q in pts}

    def decrire(cle):
        q = par_cle[cle]
        return {
            "lot": q["lot"], "id_unite": q["id_unite"], "notation": q["notation"], "langue": q["langue"],
            "point": q["point"]["point"], "indice": q["indice"], "classement": q["point"]["classement"],
        }

    seulement_bilan = sorted((decrire(c) for c in set(bilans) - set(meca)), key=lambda d: (d["lot"], d["id_unite"], d["indice"]))
    seulement_regle = sorted((decrire(c) for c in set(meca) - set(bilans)), key=lambda d: (d["lot"], d["id_unite"], d["indice"]))

    p1 = [par_cle[c] for c in sorted(cles_p1, key=lambda c: (par_cle[c]["lot"], par_cle[c]["id_unite"], c[1]))]
    for q in p1:
        c = (q["fichier"], q["indice"])
        q["source_reperage"] = "+".join(
            s for s, ok in (("regle_" + meca.get(c, ""), c in meca), ("bilan", c in bilans)) if ok
        )

    # P3 d'abord (tous les points hors P1), puis P2 (erreurs à règle, hors P1 et P3).
    pool_p3 = [q for q in pts if (q["fichier"], q["indice"]) not in cles_p1]
    p3, alloc3, pop3 = tirer_strate(pool_p3, "P3", N_P3, graine)
    cles_p3 = {(q["fichier"], q["indice"]) for q in p3}
    pool_p2 = [
        q for q in pool_p3
        if (q["fichier"], q["indice"]) not in cles_p3
        and q["point"]["classement"] in CLASSES_P2
        and q["point"]["regles"]
    ]
    pop2_avant_p3 = {
        l: sum(1 for q in pool_p3 if q["lot"] == l and q["point"]["classement"] in CLASSES_P2 and q["point"]["regles"])
        for l in LOTS
    }
    p2, alloc2, pop2 = tirer_strate(pool_p2, "P2", N_P2, graine)

    strates = {}
    for nom, lst in (("P1", p1), ("P2", p2), ("P3", p3)):
        for q in lst:
            q["strate"] = nom
            strates[(q["fichier"], q["indice"])] = q
    if len(strates) != len(p1) + len(p2) + len(p3):
        raise SystemExit("un point figure dans deux strates")

    # Unités tirées, ordre mélangé par la graine, identifiants anonymes u001, u002, ...
    unites = {}
    for q in strates.values():
        unites.setdefault((q["lot"], q["id_unite"]), []).append(q)
    ordre = sorted(unites, key=lambda u: hashlib.sha256(f"{graine}|ordre|{u[0]}|{u[1]}".encode()).hexdigest())
    ids_anon = {u: f"u{n:03d}" for n, u in enumerate(ordre, 1)}

    pq = sortie / "paquets"
    pq.mkdir(parents=True, exist_ok=True)
    lignes_tsv = [
        "\t".join(["id_anonyme", "ordre", "strate", "lot", "id_unite", "notation", "langue", "fichier_decision",
                   "sha256_decision", "indice_point", "point", "source_reperage"])
    ]
    for u in ordre:
        ida = ids_anon[u]
        lot, idu = u
        rep = pq / ida
        rep.mkdir()
        src1 = racine / "paquets" / f"lot_{lot}" / "phase1" / f"{idu}.md"
        src2 = racine / "paquets" / f"lot_{lot}" / "phase2" / idu
        shutil.copyfile(src1, rep / "feuille.md")
        for nom in ("fiche_X.json", "fiche_Y.json", "releve.md"):
            shutil.copyfile(src2 / nom, rep / nom)
        qs = sorted(unites[u], key=lambda q: q["indice"])
        ecrire_points_md(rep / "points.md", ida, qs)
        for q in qs:
            lignes_tsv.append(
                "\t".join([ida, str(ids_anon_ordre(ordre, u)), q["strate"], lot, idu, q["notation"], q["langue"],
                           q["fichier"], q["sha256"], str(q["indice"]), q["point"]["point"],
                           q.get("source_reperage", "")])
            )

    # Index.
    i1 = ["# Phase 1 : feuilles seules (premier temps)", "",
          "Lis la feuille de chaque unité, dans cet ordre, **sans ouvrir** `fiche_X.json`, `fiche_Y.json`, `releve.md` ni `points.md`. "
          "Écris et scelle ta lecture première de chaque unité avant de passer à la phase 2.", ""]
    i2 = ["# Phase 2 : fiches X et Y, relevé et points à décider (second temps)", "",
          "Une fois toutes les lectures premières scellées, décide les points listés dans `points.md` de chaque unité.", ""]
    for n, u in enumerate(ordre, 1):
        ida = ids_anon[u]
        i1.append(f"{n}. {ida} : `paquets/{ida}/feuille.md`")
        i2.append(f"{n}. {ida} : `paquets/{ida}/fiche_X.json`, `paquets/{ida}/fiche_Y.json`, "
                  f"`paquets/{ida}/releve.md`, `paquets/{ida}/points.md`")
    (sortie / "index_phase1.md").write_text("\n".join(i1) + "\n", encoding="utf-8")
    (sortie / "index_phase2.md").write_text("\n".join(i2) + "\n", encoding="utf-8")

    prive = sortie / "prive"
    (prive / "correspondance.tsv").write_text("\n".join(lignes_tsv) + "\n", encoding="utf-8")

    def par_lot(lst):
        return {l: sum(1 for q in lst if q["lot"] == l) for l in LOTS}

    ech = {
        "graine": graine,
        "methode_tirage": "classement par sha256('graine|strate|lot|fichier_decision|indice_point') croissant, k premiers par lot ; "
                          "ordre des unités par sha256('graine|ordre|lot|id_unite') ; P3 tiré avant P2 ; P2 et P3 disjoints de P1 ; P2 disjoint de P3",
        "allocation": f"proportionnelle au pool du lot, plancher {MIN_PAR_LOT} par lot (plus grands restes), plafonnée au pool",
        "regle_reperage": REGLE_REPERAGE,
        "exclus_unites_non_tranchees": sorted(sans),
        "effectifs_points": {"P1": len(p1), "P2": len(p2), "P3": len(p3), "total": len(strates)},
        "effectifs_points_par_lot": {"P1": par_lot(p1), "P2": par_lot(p2), "P3": par_lot(p3)},
        "pools_par_lot": {
            "tous_points": {l: sum(1 for q in pts if q["lot"] == l) for l in LOTS},
            "hors_P1 (pool de P3)": pop3,
            "erreurs_a_regle_hors_P1": pop2_avant_p3,
            "erreurs_a_regle_hors_P1_et_P3 (pool de P2)": pop2,
        },
        "effectifs_unites": len(ordre),
        "effectifs_unites_par_lot": {l: sum(1 for u in ordre if u[0] == l) for l in LOTS},
        "effectifs_unites_par_strate": {
            s: len({(q["lot"], q["id_unite"]) for q in strates.values() if q["strate"] == s}) for s in ("P1", "P2", "P3")
        },
        "points_par_unite": dict(sorted(
            {str(k): v for k, v in
             __import__("collections").Counter(len(v) for v in unites.values()).items()}.items())),
        "p1_composition": {
            "reperage_mecanique": len(meca),
            "regle_a": sum(1 for v in meca.values() if v == "a"),
            "regle_b": sum(1 for v in meca.values() if v == "b"),
            "bilans": len(bilans),
            "intersection": len(set(meca) & set(bilans)),
            "union": len(cles_p1),
        },
        "ecarts_reperage": {
            "dans_les_bilans_pas_dans_la_regle": seulement_bilan,
            "dans_la_regle_pas_dans_les_bilans": seulement_regle,
        },
        "points_totaux_adjudiques": len(pts),
    }
    (prive / "echantillon.json").write_text(json.dumps(ech, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    for nom in ("correspondance.tsv", "echantillon.json", "entrees_bilans.json"):
        os.chmod(prive / nom, 0o444)
    os.chmod(prive, 0o555)
    print(json.dumps({k: ech[k] for k in ("effectifs_points", "effectifs_points_par_lot", "effectifs_unites",
                                            "effectifs_unites_par_strate", "p1_composition")}, ensure_ascii=False, indent=1))


def ids_anon_ordre(ordre, u):
    return ordre.index(u) + 1


def manifeste(racine: Path):
    sortie = racine / "second_arbitre"
    ech = json.loads((sortie / "prive" / "echantillon.json").read_text(encoding="utf-8"))
    fichiers = {}
    for chemin in sorted(sortie.rglob("*")):
        if chemin.is_file() and chemin.name != "MANIFESTE.json" and "__pycache__" not in chemin.parts \
                and ".pytest_cache" not in chemin.parts:
            fichiers[str(chemin.relative_to(sortie))] = sha256_fichier(chemin)
    man = {
        "description": "Manifeste du contrôle par un second arbitre (partition de développement, dix lots adjugés).",
        "graine": ech["graine"],
        "methode_tirage": ech["methode_tirage"],
        "allocation": ech["allocation"],
        "regle_reperage": ech["regle_reperage"],
        "exclus_unites_non_tranchees": ech["exclus_unites_non_tranchees"],
        "effectifs_points": ech["effectifs_points"],
        "effectifs_points_par_lot": ech["effectifs_points_par_lot"],
        "effectifs_unites": ech["effectifs_unites"],
        "effectifs_unites_par_lot": ech["effectifs_unites_par_lot"],
        "effectifs_unites_par_strate": ech["effectifs_unites_par_strate"],
        "pools_par_lot": ech["pools_par_lot"],
        "p1_composition": ech["p1_composition"],
        "nb_ecarts_reperage": {k: len(v) for k, v in ech["ecarts_reperage"].items()},
        "sha256": fichiers,
    }
    (sortie / "MANIFESTE.json").write_text(json.dumps(man, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(f"{len(fichiers)} fichiers hachés")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sp = ap.add_subparsers(dest="cmd", required=True)
    t = sp.add_parser("tirer")
    t.add_argument("--racine", type=Path, default=RACINE_DEFAUT)
    t.add_argument("--graine", type=int, default=GRAINE_DEFAUT)
    t.add_argument("--force", action="store_true")
    m = sp.add_parser("manifeste")
    m.add_argument("--racine", type=Path, default=RACINE_DEFAUT)
    a = ap.parse_args(argv)
    if a.cmd == "tirer":
        tirer(a.racine, a.graine, a.force)
    else:
        manifeste(a.racine)


if __name__ == "__main__":
    main()
