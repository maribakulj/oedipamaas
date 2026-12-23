#!/usr/bin/env python3
"""Précision pondérée par l'inverse de la probabilité d'inclusion, à partir du pool (pool.py) et des jugements
adjugés (banc comparatif du codage libre, lot 5).

Spécification : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 3.2 (estimateur de Horvitz-Thompson par ratio) et
§ 4.1 (grandeurs par système et par seuil), § 7.2 et § 7.3 (critère R1 et borne selon le plan de tirage ; version du
protocole de la PR 103). Python : § 9.1 du protocole (mesures). Bibliothèque standard seulement. Les comparaisons
appariées du § 4.3 et leurs intervalles relèvent du lot 8.

    y_i = 1 si le couple i est compté juste, 0 sinon ; pi_i = probabilité d'inclusion du couple (union des systèmes).
    J(s, t) = somme des y_i / pi_i sur les couples du pool que le système s classe au rang <= t (§ 3.2).
    P(s, t) = J(s, t) / somme des 1 / pi_i des mêmes couples jugés juste ou fausse (§ 4.1 : « indecidable » exclu).
    Large (mesure principale) : « trop_generale » compté juste ; stricte : compté faux (§ 4.1).

Le rapport principal est par langue (§ 4.2). Les textes annotés n'étant pas tirés en proportion des langues (§ 3.2 :
même nombre par langue), la valeur « globale » pondère en plus chaque texte annoté par l'inverse de sa fraction de
tirage dans sa langue : textes de l'ensemble commun de la langue / textes annotés de la langue (décision du lot 5,
README). La somme sans cette pondération est rapportée sous le nom « globale_somme_brute ».

Intervalles (§ 7.3), clé « intervalles » de la sortie, par famille de notations, système ou vue et langue : bootstrap
PAR TEXTE (les textes annotés sont rééchantillonnés avec remise dans chaque strate de leur tirage, avec tous leurs
couples jugés et leurs poids d'inclusion), estimateur recalculé à chaque réplique, effet de plan, taille effective,
repère de Clopper-Pearson et indicateurs des niveaux A et B du critère R1 (§ 7.2).
"""
import argparse
import json
import math
import os
import random
import re
import statistics
import sys
from fractions import Fraction
from operator import add

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pool import (Erreur, GRAINE, SYSTEMES, chaine, ecrire_json, empreinte, lire_json,  # noqa: E402
                  lire_jsonl, lire_jugements, sha256_fichier)

UNIVERS = {"u_tout": "rangs", "u_k": "rangs_u_k"}    # BANC § 2.7
REPLIQUES = 10000                                    # BANC § 7.3 : 10 000 répliques
# BANC § 7.2, R1 : (niveau, borne inférieure minimale de la précision STRICTE) ; § 7.3 : taille effective minimale
NIVEAUX = (("B", 0.92), ("A", 0.95))
TAILLE_EFFECTIVE_MINIMALE = 200
TOLERANCE = 1e-9                                     # arrondis des flottants : répliques égales, seuils atteints
ETIQUETTE_CP = "repère, observations supposées indépendantes"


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


# ------------------------------------------------------------------ intervalles selon le plan de tirage (BANC § 7.3)
def famille_n3(notation):
    """Famille de niveau N3 (BANC § 6.1 : « 25F, 41D, 31A ») : deux chiffres et une lettre ; None pour une notation
    plus courte ou d'une autre forme (ces couples sont comptés, jamais écartés sans le dire)."""
    return notation[:3] if re.match(r"[0-9]{2}[A-Z]", notation) else None


def _cle_texte(o):
    try:
        return chaine([o["langue"], o["fiche"], o["type_de_texte"]])
    except KeyError as e:
        raise Erreur("bootstrap par texte : champ %s absent d'un texte ou d'un couple" % e)


def strates_des_textes(textes):
    """Strates du tirage des textes (BANC § 7.3) : pool.py tire les textes par langue, sans autre stratification
    (README, « Lot 5 », choix 5). Renvoie {langue: identités des textes, triées} : le résultat ne dépend pas de
    l'ordre des entrées."""
    res, vus = {}, set()
    for t in textes:
        k = _cle_texte(t)
        if k in vus:
            raise Erreur("texte annoté en double : %s" % k)
        vus.add(k)
        res.setdefault(t["langue"], []).append(k)
    return {lg: sorted(v) for lg, v in sorted(res.items())}


def multiplicites(strates, repliques=REPLIQUES, graine=GRAINE):
    """Bootstrap par texte (BANC § 7.3) : dans chaque strate, chaque réplique tire avec remise autant de textes que la
    strate en a. Renvoie {texte: [nombre de fois qu'il est tiré dans chaque réplique]}. La suite d'une strate ne dépend
    que de la graine publique et de la strate (seul random() est employé, reproductible d'une version à l'autre)."""
    if repliques < 2:
        raise Erreur("au moins 2 répliques : %r" % repliques)
    res = {}
    for strate, textes in sorted(strates.items()):
        alea = random.Random(int(empreinte([graine, "bootstrap", strate])[:16], 16)).random
        n = len(textes)
        colonnes = [[0] * repliques for _ in range(n)]
        for r in range(repliques):
            for _ in range(n):
                colonnes[int(alea() * n)][r] += 1
        res.update(zip(textes, colonnes))
    return res


def quantile(tries, pour_mille):
    """Quantile au rang le plus proche : la valeur de rang ceil(n * pour_mille / 1000) d'une liste triée."""
    return tries[max(-(-len(tries) * pour_mille // 1000), 1) - 1]


def clopper_pearson_inferieure(justes, n, risque=0.05):
    """Borne inférieure exacte unilatérale (BANC § 7.2, « convention de la borne ») : le p tel que
    P(Bin(n, p) >= justes) = risque, par dichotomie."""
    if not 0 <= justes <= n or n < 1:
        raise Erreur("comptes impossibles pour Clopper-Pearson : %r sur %r" % (justes, n))
    if justes == 0:
        return 0.0
    logs = [math.lgamma(n + 1) - math.lgamma(k + 1) - math.lgamma(n - k + 1) for k in range(justes, n + 1)]
    bas, haut = 0.0, 1.0
    for _ in range(60):
        p = (bas + haut) / 2
        lp, lq = math.log(p), math.log1p(-p)
        queue = math.fsum(math.exp(c + k * lp + (n - k) * lq) for k, c in enumerate(logs, justes))
        bas, haut = (p, haut) if queue < risque else (bas, p)
    return (bas + haut) / 2


def niveaux(borne, taille_effective):
    """Critère R1 seul (BANC § 7.2) avec la taille effective exigée par le § 7.3. Renvoie les indicateurs des deux
    niveaux et, quand l'un est faux, ses raisons."""
    res = {}
    for nom, seuil in NIVEAUX:
        raisons = []
        if borne is None:
            raisons.append("borne non calculable")
        elif borne < seuil - TOLERANCE:
            raisons.append("borne inférieure %.4f < %.2f" % (borne, seuil))
        if taille_effective is None:
            raisons.append("taille effective non calculable")
        elif taille_effective < TAILLE_EFFECTIVE_MINIMALE:
            raisons.append("taille effective %.1f < %d" % (taille_effective, TAILLE_EFFECTIVE_MINIMALE))
        res["niveau_%s" % nom] = not raisons
        res["raison_niveau_%s" % nom] = " ; ".join(raisons) or None
    return res


def _colonne(valeurs, colonnes, repliques):
    """Somme, par réplique, des valeurs {texte: poids} multipliées par la multiplicité du texte."""
    res = [0.0] * repliques
    for t, v in sorted(valeurs.items()):
        if v:
            res = list(map(add, res, map(float(v).__mul__, colonnes[t])))
    return res


def _mesure(num, den, colonne_num, colonne_den, justes, n):
    """Une précision (stricte ou large) d'une cellule : `num`/`den` sommes pondérées exactes de l'échantillon
    d'origine ; `colonne_num`/`colonne_den` les mêmes par réplique ; `justes`/`n` les comptes bruts."""
    p = float(num / den) if den else None
    valeurs = sorted(a / b for a, b in zip(colonne_num, colonne_den) if b > 0) if den else []
    res = {"estimation": p, "borne_inferieure_95": None, "borne_superieure_95": None, "bilaterale_95": None,
           "effet_de_plan": None, "taille_effective": None, "degenere": None,
           # répliques qui ne tirent aucun couple de la cellule : précision non définie, hors des quantiles
           "repliques_sans_code": len(colonne_den) - len(valeurs) if den else None,
           "clopper_pearson": {"justes": justes, "n": n, "etiquette": ETIQUETTE_CP,
                               "borne_inferieure_95": clopper_pearson_inferieure(justes, n) if n else None}}
    if len(valeurs) < 2:
        return res
    # BANC § 4.3 : « aucune strate ne reçoit un intervalle de largeur nulle » ; des répliques toutes égales ne
    # donnent ni borne ni effet de plan (le § 7.3 ne dit pas quoi mettre à leur place : README)
    res["degenere"] = valeurs[-1] - valeurs[0] <= TOLERANCE
    if res["degenere"]:
        return res
    variance = statistics.variance(valeurs)
    res["borne_inferieure_95"] = quantile(valeurs, 50)        # BANC § 7.3 : unilatérale, percentile 5
    res["borne_superieure_95"] = quantile(valeurs, 950)       # unilatérale, percentile 95
    res["bilaterale_95"] = [quantile(valeurs, 25), quantile(valeurs, 975)]     # § 7.2 : pour information
    if 0 < num < den:
        # variance bootstrap / variance binomiale d'un tirage simple de même taille n ; taille effective = n / effet
        res["effet_de_plan"] = variance / (p * (1 - p) / n)
        res["taille_effective"] = n / res["effet_de_plan"]
    return res


def intervalles(pool, textes, univers="u_tout", seuils=None, ensemble_commun=None, familles=None,
                repliques=REPLIQUES, graine=GRAINE):
    """Intervalles selon le plan (BANC § 7.3). Arguments comme `estimer` ; chaque texte et chaque couple porte en plus
    `fiche` et `type_de_texte`. `familles` : préfixes Iconclass ; absent : les familles N3 du pool. Une ligne par
    famille, système (liste entière, `seuil` null, puis chaque seuil demandé) ou vue O-c, et langue (chaque langue,
    puis « globale »)."""
    champ = UNIVERS[univers]
    if familles is not None and not all(familles):
        raise Erreur("préfixe de famille vide")
    if ensemble_commun is None:
        ensemble_commun = {}
        for t in textes:
            ensemble_commun[t["langue"]] = ensemble_commun.get(t["langue"], 0) + 1
    strates = strates_des_textes(textes)
    connus = {k for v in strates.values() for k in v}
    couples = [(_cle_texte(c), c) for c in pool]
    for k, _ in couples:
        if k not in connus:
            raise Erreur("couple d'un texte absent des textes annotés : %s" % k)
    colonnes = multiplicites(strates, repliques, graine)
    sans_famille = None
    if familles is None:
        familles = sorted({famille_n3(c["notation"]) for _, c in couples} - {None})
        sans_famille = sum(famille_n3(c["notation"]) is None for _, c in couples)
    familles = list(dict.fromkeys(familles))
    selections = [(s, t) for s in SYSTEMES for t in [None] + sorted(set(seuils or []))] + [("O-c", None)]
    vues = [v for v in vues_par_langue(textes, ensemble_commun) if v[0] != "globale_somme_brute"]
    memo = {}

    def colonne(valeurs):
        cle = tuple(sorted(valeurs.items()))
        if cle not in memo:
            memo[cle] = _colonne(valeurs, colonnes, repliques)
        return memo[cle]

    lignes = []
    for famille in familles:
        de_la_famille = [(k, c) for k, c in couples if c["notation"].startswith(famille)]
        for systeme, seuil in selections:
            if systeme == "O-c":                       # BANC § 2.1 : la vue O-c, un point
                dans = [(k, c) for k, c in de_la_famille if c["o_c"] and "O" in c[champ]]
            else:
                dans = [(k, c) for k, c in de_la_famille
                        if systeme in c[champ] and (seuil is None or c[champ][systeme] <= seuil)]
            for langue, poids, _, _, absentes in vues:
                # poids exacts par texte : [justes stricts, justes larges, justes ou faux] (BANC § 3.2, § 4.1)
                sommes, comptes, indecidables = {}, [0, 0, 0], 0
                if not absentes:                       # pas de valeur globale partielle (README)
                    for k, c in dans:
                        if c["langue"] not in poids:
                            continue
                        if c["reponse"] == "indecidable":
                            indecidables += 1
                            continue
                        w = poids[c["langue"]] / c["pi"]
                        large = c["reponse"] == "juste"
                        parts = (large and c["specificite"] == "adequate", large, True)
                        somme = sommes.setdefault(k, [Fraction(0)] * 3)
                        for i, part in enumerate(parts):
                            somme[i] += w * part
                            comptes[i] += part
                par_grandeur = [{k: v[i] for k, v in sommes.items()} for i in range(3)]
                totaux = [sum(d.values(), Fraction(0)) for d in par_grandeur]
                den = colonne(par_grandeur[2])
                ligne = {"famille": famille, "systeme": systeme, "seuil": seuil, "langue": langue,
                         "textes_du_tirage": sum(len(strates[lg]) for lg in poids), "textes": len(sommes),
                         "couples": comptes[2], "indecidables": indecidables, "langues_non_representees": absentes}
                for i, nom in enumerate(("stricte", "large")):
                    ligne[nom] = _mesure(totaux[i], totaux[2], colonne(par_grandeur[i]), den, comptes[i], comptes[2])
                st = ligne["stricte"]
                ligne.update(niveaux(st["borne_inferieure_95"], st["taille_effective"]))
                if langue == "globale":                # BANC § 7.2 : une famille se qualifie par langue
                    for nom, _ in NIVEAUX:
                        ligne["niveau_%s" % nom] = False
                        ligne["raison_niveau_%s" % nom] = "la qualification se fait par langue (§ 7.2)"
                lignes.append(ligne)
    return {"methode": {"bootstrap": "par texte, stratifié par langue", "repliques": repliques, "graine": graine,
                        "textes_par_strate": {lg: len(v) for lg, v in strates.items()},
                        "familles": "N3" if sans_famille is not None else familles,
                        "niveaux": "critère R1 seul (précision stricte, § 7.2) ; R2 à R9 et le jeu indépendant "
                                   "(§ 7.1) ne sont pas vérifiés ici"},
            "couples_sans_famille_N3": sans_famille, "lignes": lignes}


def main(argv=None):
    p = argparse.ArgumentParser(description="Précision pondérée par système et par seuil de rang (lot 5).")
    p.add_argument("--dossier", required=True, help="dossier produit par pool.py (pool.jsonl, rapport_pool.json)")
    p.add_argument("--jugements", nargs="*", default=[], help="jugements adjugés des couples des feuilles")
    p.add_argument("--univers", choices=sorted(UNIVERS), default="u_tout")
    p.add_argument("--seuils", help="rangs séparés par des virgules (défaut : tous)")
    p.add_argument("--sortie", required=True, help="fichier JSON de résultats")
    p.add_argument("--famille", action="append", metavar="PREFIXE",
                   help="préfixe Iconclass d'une famille, répétable (défaut : les familles N3 du pool)")
    p.add_argument("--repliques", type=int, default=REPLIQUES, help="répliques du bootstrap par texte")
    p.add_argument("--graine", type=int, default=GRAINE, help="graine publique du bootstrap")
    a = p.parse_args(argv)
    chemin_pool, chemin_rapport = (os.path.join(a.dossier, n) for n in ("pool.jsonl", "rapport_pool.json"))
    try:
        couples = joindre(list(lire_jsonl(chemin_pool)), lire_jugements(a.jugements))
        rapport = lire_json(chemin_rapport)
        seuils = [int(x) for x in a.seuils.split(",")] if a.seuils else None
        lignes = estimer(couples, rapport["textes_retenus"], a.univers, seuils, rapport["ensemble_commun"])
        selon_le_plan = intervalles(couples, rapport["textes_retenus"], a.univers, seuils, rapport["ensemble_commun"],
                                    a.famille, a.repliques, a.graine)
    except Erreur as e:
        print("erreur : %s" % e, file=sys.stderr)
        return 1
    ecrire_json(os.path.abspath(a.sortie), {"univers": a.univers, "rapport_principal": "par langue",
                                           "ensemble_commun": rapport["ensemble_commun"], "lignes": lignes,
                                           "intervalles": selon_le_plan,
                                           # BANC § 8 (reproductibilité) : les entrées de ces chiffres
                                           "empreintes": {
                                               "pool.jsonl": sha256_fichier(chemin_pool),
                                               "rapport_pool.json": sha256_fichier(chemin_rapport),
                                               "jugements": [{"fichier": f, "sha256": sha256_fichier(f)}
                                                             for f in a.jugements]}})
    print(json.dumps({"couples": len(couples), "lignes": len(lignes)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
