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

Le rapport principal est par langue (§ 4.2). Les textes annotés n'étant pas tirés en proportion des langues (§ 3.2 :
même nombre par langue), la valeur « globale » pondère en plus chaque texte annoté par l'inverse de sa fraction de
tirage dans sa langue : textes de l'ensemble commun de la langue / textes annotés de la langue (décision du lot 5,
README). La somme sans cette pondération est rapportée sous le nom « globale_somme_brute ».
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

    def ajouter(self, c, poids_du_texte=1):
        w = poids_du_texte / c["pi"]                  # inclusion du couple (§ 3.2), fois le poids de son texte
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

    def grandeurs(self, textes, representes):
        """`textes` : textes annotés ; `representes` : somme de leurs poids, dénominateur des grandeurs « pour 100
        textes » (égale à `textes` sans pondération des textes)."""
        larges = self.adequats + self.generaux
        d = larges + self.faux                        # dénominateur : juste ou fausse (« indecidable » exclu)
        return {
            "textes": textes,
            "textes_representes": float(representes),
            "couples_juges": self.couples,
            "indecidables": self.indecidables,
            "indecidables_estimes": float(self.poids_indecidables),
            "codes_estimes": float(self.poids),
            "justes_estimes_stricts": float(self.adequats),
            "justes_estimes_larges": float(larges),
            "justes_stricts_pour_100_textes": float(100 * self.adequats / representes) if representes else None,
            "justes_larges_pour_100_textes": float(100 * larges / representes) if representes else None,
            "precision_stricte": float(self.adequats / d) if d else None,
            "precision_large": float(larges / d) if d else None,
        }


# grandeurs qui n'ont pas de sens quand une langue de l'ensemble commun n'a aucun texte annoté
ESTIMATIONS = ("textes_representes", "indecidables_estimes", "codes_estimes", "justes_estimes_stricts",
               "justes_estimes_larges", "justes_stricts_pour_100_textes", "justes_larges_pour_100_textes",
               "precision_stricte", "precision_large")


def vues_par_langue(textes, ensemble_commun):
    """Les vues rapportées, dans l'ordre : chaque langue (rapport principal), puis « globale », puis
    « globale_somme_brute ». Chaque vue : (nom, poids du texte par langue, textes annotés, textes représentés,
    langues de l'ensemble commun sans texte annoté). Poids de « globale » : ensemble commun de la langue / textes
    annotés de la langue, inverse de la fraction de tirage (§ 3.2 ; décision du lot 5)."""
    annotes = {}
    for t in textes:
        annotes[t["langue"]] = annotes.get(t["langue"], 0) + 1
    for lg, n in sorted(annotes.items()):
        if ensemble_commun.get(lg, 0) < n:
            raise Erreur("%s : %d textes annotés pour %d dans l'ensemble commun" % (lg, n, ensemble_commun.get(lg, 0)))
    absentes = sorted(lg for lg, n in ensemble_commun.items() if n and lg not in annotes)
    total = sum(annotes.values())
    vues = [(lg, {lg: Fraction(1)}, annotes[lg], annotes[lg], []) for lg in sorted(annotes)]
    vues.append(("globale", {lg: Fraction(ensemble_commun[lg], n) for lg, n in annotes.items()}, total,
                 sum(ensemble_commun[lg] for lg in annotes), absentes))
    vues.append(("globale_somme_brute", {lg: Fraction(1) for lg in annotes}, total, total, []))
    return vues


def _ligne(systeme, seuil, vue, cumul):
    nom, poids, textes, representes, absentes = vue
    res = dict({"systeme": systeme, "langue": nom, "seuil": seuil}, **cumul.grandeurs(textes, representes))
    if nom == "globale":
        res["poids_des_textes"] = {lg: float(w) for lg, w in sorted(poids.items())}
        res["langues_non_representees"] = absentes
        if absentes:                                  # pas de valeur globale partielle présentée comme globale
            res.update(dict.fromkeys(ESTIMATIONS))
    return res


def estimer(pool, textes, univers="u_tout", seuils=None, ensemble_commun=None):
    """`pool` : couples joints (joindre) ; `textes` : textes retenus (objets avec `langue`), y compris sans couple ;
    `ensemble_commun` : {langue: nombre de textes de l'ensemble commun} (rapport_pool.json). Absent, les textes passés
    sont l'ensemble entier (fraction de tirage 1) ; la ligne de commande le passe toujours. Renvoie les lignes
    {systeme, langue, seuil, grandeurs...}, langue = chaque langue, « globale » (pondérée par texte) puis
    « globale_somme_brute ». `seuil` = rang maximal (défaut : 1 à la profondeur observée) ; la vue O-c est un point
    sans seuil (seuil null)."""
    champ = UNIVERS[univers]
    if ensemble_commun is None:
        ensemble_commun = {}
        for t in textes:
            ensemble_commun[t["langue"]] = ensemble_commun.get(t["langue"], 0) + 1
    vues = vues_par_langue(textes, ensemble_commun)
    annotees = {t["langue"] for t in textes}
    if any(c["langue"] not in annotees for c in pool):
        raise Erreur("couple d'une langue sans texte annoté")
    res = []
    for s in SYSTEMES:
        dans = sorted((c for c in pool if s in c[champ]), key=lambda c: c[champ][s])
        profondeur = max((c[champ][s] for c in dans), default=0)
        for vue in vues:
            poids = vue[1]
            liste = [c for c in dans if c["langue"] in poids]
            cumul, i = Cumul(), 0
            for t in sorted(seuils) if seuils else range(1, profondeur + 1):
                while i < len(liste) and liste[i][champ][s] <= t:
                    cumul.ajouter(liste[i], poids[liste[i]["langue"]])
                    i += 1
                res.append(_ligne(s, t, vue, cumul))
    for vue in vues:                                  # vue O-c (BANC § 2.1, § 4.1)
        cumul = Cumul()
        for c in pool:
            if c["o_c"] and "O" in c[champ] and c["langue"] in vue[1]:
                cumul.ajouter(c, vue[1][c["langue"]])
        res.append(_ligne("O-c", None, vue, cumul))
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
        rapport = lire_json(os.path.join(a.dossier, "rapport_pool.json"))
        seuils = [int(x) for x in a.seuils.split(",")] if a.seuils else None
        lignes = estimer(couples, rapport["textes_retenus"], a.univers, seuils, rapport["ensemble_commun"])
    except Erreur as e:
        print("erreur : %s" % e, file=sys.stderr)
        return 1
    ecrire_json(os.path.abspath(a.sortie), {"univers": a.univers, "rapport_principal": "par langue",
                                           "ensemble_commun": rapport["ensemble_commun"], "lignes": lignes})
    print(json.dumps({"couples": len(couples), "lignes": len(lignes)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
