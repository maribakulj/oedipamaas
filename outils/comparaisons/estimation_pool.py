#!/usr/bin/env python3
"""Précision pondérée par l'inverse de la probabilité d'inclusion, à partir du pool (pool.py) et des jugements
adjugés (banc comparatif du codage libre, lot 5).

Spécification : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 3.2 (estimateur de Horvitz-Thompson par ratio) et
§ 4.1 (grandeurs par système et par seuil). Python : § 9.1 du protocole (mesures). Aucun intervalle ici : le bootstrap
du § 4.3 relève du lot 8.

    y_i = 1 si le couple i est compté juste, 0 sinon ; pi_i = probabilité d'inclusion du couple (union des systèmes).
    J(s, t) = somme des y_i / pi_i sur les couples du pool que le système s classe au rang <= t (§ 3.2).
    P(s, t) = J(s, t) / somme des 1 / pi_i des mêmes couples jugés juste ou fausse (§ 4.1 : « indecidable » exclu).
    Large (mesure principale) : « trop_generale » compté juste ; stricte : compté faux (§ 4.1).
"""
import argparse
import json
import os
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pool import Erreur, SYSTEMES, ecrire_json, lire_json, lire_jsonl, verifier_jugement  # noqa: E402

UNIVERS = {"u_tout": "rangs", "u_k": "rangs_u_k"}    # BANC § 2.7


def lire_jugements(chemins):
    """{id: (reponse, specificite)}. Chaque fichier : un objet JSON {id: {reponse, specificite}} (forme du
    reference.json de c5), ou une liste JSON, ou du JSONL d'objets {id, reponse, specificite}."""
    res = {}
    for chemin in chemins:
        if chemin.endswith(".jsonl"):
            objets = [(o["id"], o) for o in lire_jsonl(chemin)]
        else:
            d = lire_json(chemin)
            objets = list(d.items()) if isinstance(d, dict) else [(o["id"], o) for o in d]
        for i, o in objets:
            if i in res:
                raise Erreur("jugement en double : %s" % i)
            verifier_jugement(o["reponse"], o.get("specificite"), "jugement %s" % i)
            res[i] = (o["reponse"], o.get("specificite"))
    return res


def joindre(pool, jugements):
    """Attache à chaque couple du pool son jugement (réemploi ou feuille). Un couple sans jugement, ou un jugement
    sans couple, est une erreur : aucune donnée manquante n'est ignorée."""
    res, vus, manquants = [], set(), 0
    for c in pool:
        if c["reemploi"]:
            j = (c["jugement"]["reponse"], c["jugement"]["specificite"])
        elif c["id"] in jugements:
            j = jugements[c["id"]]
            vus.add(c["id"])
        else:
            manquants += 1
            continue
        res.append(dict(c, reponse=j[0], specificite=j[1], pi=Fraction(c["probabilite_fraction"])))
    if manquants:
        raise Erreur("%d couple(s) du pool sans jugement" % manquants)
    if set(jugements) - vus:
        raise Erreur("%d jugement(s) sans couple dans le pool" % len(set(jugements) - vus))
    return res


class Cumul:
    """Sommes pondérées, exactes (Fraction), d'un ensemble de couples du pool."""

    def __init__(self):
        self.couples = self.indecidables = 0
        self.poids = self.poids_indecidables = self.adequats = self.generaux = self.faux = Fraction(0)

    def ajouter(self, c):
        w = 1 / c["pi"]
        self.couples += 1
        self.poids += w
        if c["reponse"] == "indecidable":
            self.indecidables += 1
            self.poids_indecidables += w
        elif c["reponse"] == "fausse":
            self.faux += w
        elif c["specificite"] == "adequate":
            self.adequats += w
        else:
            self.generaux += w

    def grandeurs(self, textes):
        larges = self.adequats + self.generaux
        d = larges + self.faux                        # dénominateur : juste ou fausse (« indecidable » exclu)
        return {
            "textes": textes,
            "couples_juges": self.couples,
            "indecidables": self.indecidables,
            "indecidables_estimes": float(self.poids_indecidables),
            "codes_estimes": float(self.poids),
            "justes_estimes_stricts": float(self.adequats),
            "justes_estimes_larges": float(larges),
            "justes_stricts_pour_100_textes": float(100 * self.adequats / textes) if textes else None,
            "justes_larges_pour_100_textes": float(100 * larges / textes) if textes else None,
            "precision_stricte": float(self.adequats / d) if d else None,
            "precision_large": float(larges / d) if d else None,
        }


def estimer(pool, textes, univers="u_tout", seuils=None):
    """`pool` : couples joints (joindre) ; `textes` : textes retenus (objets avec `langue`), y compris sans couple.
    Renvoie les lignes {systeme, langue, seuil, grandeurs...}, langue = "globale" puis chaque langue. `seuil` = rang
    maximal (défaut : 1 à la profondeur observée) ; la vue O-c est un point sans seuil (seuil null). La mesure
    « globale » additionne les textes annotés sans repondération entre langues (README)."""
    champ = UNIVERS[univers]
    langues = ["globale"] + sorted({t["langue"] for t in textes})
    nb = {lg: sum(1 for t in textes if lg in ("globale", t["langue"])) for lg in langues}
    res = []
    for s in SYSTEMES:
        dans = sorted((c for c in pool if s in c[champ]), key=lambda c: c[champ][s])
        profondeur = max((c[champ][s] for c in dans), default=0)
        for lg in langues:
            liste = [c for c in dans if lg in ("globale", c["langue"])]
            cumul, i = Cumul(), 0
            for t in sorted(seuils) if seuils else range(1, profondeur + 1):
                while i < len(liste) and liste[i][champ][s] <= t:
                    cumul.ajouter(liste[i])
                    i += 1
                res.append(dict({"systeme": s, "langue": lg, "seuil": t}, **cumul.grandeurs(nb[lg])))
    for lg in langues:                                # vue O-c (BANC § 2.1, § 4.1)
        cumul = Cumul()
        for c in pool:
            if c["o_c"] and "O" in c[champ] and lg in ("globale", c["langue"]):
                cumul.ajouter(c)
        res.append(dict({"systeme": "O-c", "langue": lg, "seuil": None}, **cumul.grandeurs(nb[lg])))
    return res


def main(argv=None):
    p = argparse.ArgumentParser(description="Précision pondérée par système et par seuil de rang (lot 5).")
    p.add_argument("--dossier", required=True, help="dossier produit par pool.py (pool.jsonl, rapport_pool.json)")
    p.add_argument("--jugements", nargs="*", default=[], help="jugements adjugés des couples des feuilles")
    p.add_argument("--univers", choices=sorted(UNIVERS), default="u_tout")
    p.add_argument("--seuils", help="rangs séparés par des virgules (défaut : tous)")
    p.add_argument("--sortie", required=True, help="fichier JSON de résultats")
    a = p.parse_args(argv)
    try:
        couples = joindre(list(lire_jsonl(os.path.join(a.dossier, "pool.jsonl"))), lire_jugements(a.jugements))
        textes = lire_json(os.path.join(a.dossier, "rapport_pool.json"))["textes_retenus"]
        seuils = [int(x) for x in a.seuils.split(",")] if a.seuils else None
        lignes = estimer(couples, textes, a.univers, seuils)
    except Erreur as e:
        print("erreur : %s" % e, file=sys.stderr)
        return 1
    ecrire_json(os.path.abspath(a.sortie), {"univers": a.univers, "lignes": lignes})
    print(json.dumps({"couples": len(couples), "lignes": len(lignes)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
