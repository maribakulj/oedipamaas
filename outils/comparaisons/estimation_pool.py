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

Intervalles (§ 7.3), clé « intervalles » de la sortie, par famille de notations, système ou vue et langue : borne de
décision (Clopper-Pearson unilatéral, loi bêta, sur la taille effective n' = n / d et les erreurs effectives
e' = n' (1 - p), avec d = n × somme des W_t² / (somme des W_t)², W_t somme des poids des codes jugés du texte t : d ne
dépend pas des jugements) ;
intervalle descriptif par bootstrap PAR TEXTE (les textes annotés sont rééchantillonnés avec remise dans chaque strate
de leur tirage, avec tous leurs couples jugés et leurs poids d'inclusion), publié et qui ne décide pas ; repère de
Clopper-Pearson sur les comptes bruts et indicateurs des niveaux A et B du critère R1 (§ 7.2), avec leur statut
(« decisionnel » seulement pour la vue nommée par la déclaration du plan à probabilités égales et si les
probabilités d'inclusion de la cellule sont égales, « indicatif » sinon, § 7.3).
"""
import argparse
import json
import math
import numbers
import os
import random
import re
import sys
from fractions import Fraction
from operator import add

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from pool import (Erreur, GRAINE, SYSTEMES, chaine, ecrire_json, empreinte, lire_json,  # noqa: E402
                  lire_jsonl, lire_jugements, sha256_fichier)

UNIVERS = {"u_tout": "rangs", "u_k": "rangs_u_k"}    # BANC § 2.7
REPLIQUES = 10000                                    # BANC § 7.3 : 10 000 répliques
# BANC § 7.2, R1 : (niveau, borne de décision minimale de la précision STRICTE) ; § 7.3 : « pas de seuil séparé sur n' »
NIVEAUX = (("B", 0.92), ("A", 0.95))
TOLERANCE = 1e-9                                     # arrondis des flottants : répliques toutes égales
ETIQUETTE_CP = "repère, observations supposées indépendantes"


def _verifier_pi(v):
    """BANC § 3.2 : probabilité d'inclusion d'un couple, nombre fini, 0 < pi <= 1, non booléen ; renvoyée en Fraction
    exacte. Toute autre valeur est une erreur."""
    if isinstance(v, bool) or not isinstance(v, numbers.Real) or not 0 < v <= 1:     # NaN et infinis refusés ici
        raise Erreur("probabilité d'inclusion invalide (attendu : nombre fini, 0 < pi <= 1, non booléen) : %r" % (v,))
    return Fraction(v)


def _lire_pi(v):
    """Comme `_verifier_pi`, pour la valeur écrite dans le pool (`probabilite_fraction`, chaîne « a/b »)."""
    if isinstance(v, str):
        try:
            v = Fraction(v)
        except (ValueError, ZeroDivisionError):
            pass                                          # la chaîne est refusée par _verifier_pi
    return _verifier_pi(v)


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
        res.append(dict(c, reponse=j[0], specificite=j[1], pi=_lire_pi(c.get("probabilite_fraction"))))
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
    pool = [dict(c, pi=_verifier_pi(c.get("pi"))) for c in pool]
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


def _fraction_continue_beta(a, b, x):
    """Fraction continue de la fonction bêta incomplète (méthode de Lentz), convergente pour x <= (a+1)/(a+b+2)."""
    petit = 1e-300
    c, d = 1.0, 1.0 - (a + b) * x / (a + 1)
    d = 1.0 / (d if abs(d) > petit else petit)
    h = d
    for m in range(1, 10000):
        m2 = 2 * m
        for coef in (m * (b - m) * x / ((a + m2 - 1) * (a + m2)),
                     -(a + m) * (a + b + m) * x / ((a + m2) * (a + m2 + 1))):
            d = 1.0 + coef * d
            d = 1.0 / (d if abs(d) > petit else petit)
            c = 1.0 + coef / c
            c = c if abs(c) > petit else petit
            h *= d * c
        if abs(d * c - 1.0) < 1e-15:
            return h
    raise Erreur("bêta incomplète sans convergence : a = %r, b = %r, x = %r" % (a, b, x))


def beta_incomplete_regularisee(x, a, b):
    """I_x(a, b), fonction de répartition de la loi Beta(a, b), a et b réels strictement positifs (BANC § 7.3 : « un
    e' non entier traité par la loi bêta »)."""
    if not (a > 0 and b > 0 and 0 <= x <= 1):
        raise Erreur("bêta incomplète hors domaine : a = %r, b = %r, x = %r" % (a, b, x))
    if x in (0, 1):
        return float(x)
    if x > (a + 1) / (a + b + 2):                     # symétrie I_x(a, b) = 1 - I_{1-x}(b, a)
        # la fraction continue est appelée directement : refaire le test sur (1 - x, b, a) pouvait, à un ulp près, le
        # réussir aussi et boucler sans fin
        return 1.0 - _beta_par_fraction(1 - x, b, a)
    return _beta_par_fraction(x, a, b)


def _beta_par_fraction(x, a, b):
    """I_x(a, b) par la fraction continue, sans symétrie ; x dans [0, 1]."""
    if x in (0, 1):                                   # 1 - x peut s'arrondir à 1
        return float(x)
    devant = math.exp(math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log1p(-x))
    return devant * _fraction_continue_beta(a, b, x) / a


def quantile_beta(q, a, b):
    """Quantile d'ordre q de la loi Beta(a, b), par bissection."""
    bas, haut = 0.0, 1.0
    for _ in range(60):
        x = (bas + haut) / 2
        bas, haut = (x, haut) if beta_incomplete_regularisee(x, a, b) < q else (bas, x)
    return (bas + haut) / 2


def _verifier_comptes(justes, n):
    if not (n > 0 and 0 <= justes <= n):
        raise Erreur("comptes impossibles pour Clopper-Pearson : %r sur %r" % (justes, n))


def clopper_pearson_inferieure(justes, n, risque=0.05):
    """Borne inférieure exacte unilatérale (BANC § 7.2, « convention de la borne ») : quantile `risque` de
    Beta(justes, n - justes + 1) ; 0 sans juste. `justes` et `n` réels (§ 7.3 : n' - e' sur n') ; sans erreur,
    la valeur est 0,05^(1/n)."""
    _verifier_comptes(justes, n)
    return quantile_beta(risque, justes, n - justes + 1) if justes else 0.0


def clopper_pearson_superieure(justes, n, risque=0.05):
    """Borne supérieure exacte unilatérale (BANC § 7.3) : quantile 1 - `risque` de Beta(justes + 1, n - justes) ;
    1 sans erreur."""
    _verifier_comptes(justes, n)
    return quantile_beta(1 - risque, justes + 1, n - justes) if justes < n else 1.0


def niveaux(borne):
    """Critère R1 seul (BANC § 7.2), sur la borne de décision du § 7.3. Renvoie les indicateurs des deux niveaux et,
    quand l'un est faux, sa raison.

    Aucune tolérance sur les seuils (§ 7.2 : borne « >= 0,92 », « >= 0,95 ») : une marge ne pourrait qu'attribuer un
    niveau à une borne située sous le seuil. Précision de la borne calculée : écart avec la série de référence au pire
    de l'ordre de 5e-13, au seuil de symétrie (contre-revue de la PR 104)."""
    res = {}
    for nom, seuil in NIVEAUX:
        raison = None
        if borne is None:
            raison = "borne non calculable"
        elif borne < seuil:
            ecrite = "%.6f" % borne
            if float(ecrite) >= seuil:                # arrondie, la borne paraîtrait atteindre le seuil : valeur exacte
                ecrite = repr(borne)
            raison = "borne de décision %s < %.2f" % (ecrite, seuil)
        res["niveau_%s" % nom] = raison is None
        res["raison_niveau_%s" % nom] = raison
    return res


def _colonne(valeurs, colonnes, repliques):
    """Somme, par réplique, des valeurs {texte: poids} multipliées par la multiplicité du texte."""
    res = [0.0] * repliques
    for t, v in sorted(valeurs.items()):
        if v:
            res = list(map(add, res, map(float(v).__mul__, colonnes[t])))
    return res


def effet_de_plan(poids_des_textes, n):
    """BANC § 7.3, « borne de décision » : « un effet de plan fixé par la seule structure de l'échantillon,
    d = n × Σ_t W_t² / (Σ_t W_t)², où W_t est la somme des poids (inverses des probabilités d'inclusion) des codes jugés
    du texte t » (corrélation intra-texte totale combinée à l'inégalité des poids). `poids_des_textes` : les W_t exacts
    (Fraction) ; `n` : nombre de codes jugés juste ou fausse. Résultat exact, entre 1 et n."""
    total = sum(poids_des_textes, Fraction(0))
    return n * sum((w * w for w in poids_des_textes), Fraction(0)) / (total * total)


def _mesure(num, den, colonne_num, colonne_den, justes, n, effet):
    """Une précision (stricte ou large) d'une cellule : `num`/`den` sommes pondérées exactes de l'échantillon
    d'origine ; `colonne_num`/`colonne_den` les mêmes par réplique (descriptif seulement) ; `justes`/`n` les comptes
    bruts ; `effet` : effet de plan exact de la cellule (`effet_de_plan`), None sans couple jugé."""
    p = float(num / den) if den else None
    valeurs = sorted(a / b for a, b in zip(colonne_num, colonne_den) if b > 0) if den else []
    res = {"estimation": p, "borne_inferieure_95": None, "borne_superieure_95": None,
           "percentile_5": None, "percentile_95": None, "bilaterale_95": None,
           "effet_de_plan": None, "taille_effective": None, "erreurs_effectives": None, "degenere": None,
           # répliques qui ne tirent aucun couple de la cellule : précision non définie, hors des quantiles
           "repliques_sans_code": len(colonne_den) - len(valeurs) if den else None,
           "clopper_pearson": {"justes": justes, "n": n, "etiquette": ETIQUETTE_CP,
                               "borne_inferieure_95": clopper_pearson_inferieure(justes, n) if n else None}}
    if not den:
        return res
    taille = float(n / effet)                                 # BANC § 7.3 : n' = n / d
    erreurs = taille * float(1 - num / den)                   # e' = n' x (1 - p), p pondérée
    # BANC § 7.3 : « borne unilatérale de Clopper-Pearson sur la taille effective », « e' non entier : loi bêta » ;
    # en haut (R3), la borne symétrique sur les mêmes n' et e'
    res.update(effet_de_plan=float(effet), taille_effective=taille, erreurs_effectives=erreurs,
               borne_inferieure_95=clopper_pearson_inferieure(taille - erreurs, taille),
               borne_superieure_95=clopper_pearson_superieure(taille - erreurs, taille))
    # BANC § 7.3, « estimation descriptive » : l'intervalle par bootstrap par texte « est publié, il ne décide pas »
    if len(valeurs) < 2:
        return res
    res["degenere"] = valeurs[-1] - valeurs[0] <= TOLERANCE
    if not res["degenere"]:                  # BANC § 4.3 : aucun intervalle de largeur nulle
        res["percentile_5"] = quantile(valeurs, 50)
        res["percentile_95"] = quantile(valeurs, 950)
        res["bilaterale_95"] = [quantile(valeurs, 25), quantile(valeurs, 975)]     # § 7.2 : pour information
    return res


def _vue_declaree(vue, selections):
    """BANC § 7.3 : « La déclaration nomme la vue tirée ». `vue` : None (pas de déclaration), « SYSTEME » (ligne de
    `seuil` null) ou « SYSTEME@SEUIL » ; `selections` : les (système, seuil) des lignes de la sortie. Renvoie le couple
    (système, seuil) déclaré, ou None. Toute autre valeur est une erreur, sans repli : en particulier un booléen, qui ne
    nomme pas de vue, et une vue qu'aucune ligne ne porte (la déclaration serait sans effet, sans le dire)."""
    if vue is None:
        return None
    if not isinstance(vue, str):
        raise Erreur("plan à probabilités égales : la déclaration doit nommer la vue tirée (SYSTEME ou SYSTEME@SEUIL), "
                     "reçu %r" % (vue,))
    des_lignes = {s if t is None else "%s@%s" % (s, t): (s, t) for s, t in selections}
    if vue not in des_lignes:
        raise Erreur("plan à probabilités égales : vue inconnue %r (vues des lignes : %s)"
                     % (vue, ", ".join(des_lignes)))
    return des_lignes[vue]


def _dans_la_vue(c, champ, systeme, seuil):
    """Appartenance d'un couple à la vue (système, seuil) de l'univers `champ` ; O-c : BANC § 2.1, un point."""
    if systeme == "O-c":
        return bool(c["o_c"]) and "O" in c[champ]
    return systeme in c[champ] and (seuil is None or c[champ][systeme] <= seuil)


def _controler_plan_declare(couples, champ, declaree, vue, familles):
    """BANC § 7.3, conditions nécessaires (non suffisantes) d'un plan déclaré, sur le pool entier : l'échantillon de
    qualification est un seul tirage dans la vue, quelles que soient les familles demandées en sortie. Le tirage précède
    le jugement : les indécidables comptent. `couples` : [(clé du texte, couple)] ; `familles` : les préfixes des lignes
    de la sortie. Pas de repli : `Erreur`."""
    cellules = {}                                    # (famille N3 ou None, langue) -> codes tirés
    for _, c in couples:
        cellules.setdefault((famille_n3(c["notation"]), c["langue"]), []).append(c)
    ordonnees = sorted(cellules.items(), key=lambda x: (x[0][0] is None, x[0][0] or "", x[0][1]))
    # BANC § 7.3 : « Sous une déclaration, tout code du pool, toutes familles et toutes langues, indécidables compris,
    # appartient à la vue nommée ; sinon la déclaration est refusée. »
    for (famille, langue), codes in ordonnees:
        hors = sum(not _dans_la_vue(c, champ, *declaree) for c in codes)
        if hors:
            raise Erreur("plan à probabilités égales : code hors de la vue déclarée : famille %s, vue %s, langue %s, "
                         "%d code(s) tiré(s) sur %d hors de la vue (la déclaration est réservée à un échantillon tiré "
                         "dans cette seule vue)" % (famille or "sans N3", vue, langue, hors, len(codes)))
    # BANC § 7.3 : « Une décision de qualification n'est donc prise que sur un échantillon à probabilités égales » ;
    # « les codes tirés ont la même probabilité d'inclusion dans chaque famille demandée en sortie et chaque langue, et
    # dans chaque famille N3 du pool et chaque langue, sortie ou non ». Des pi différents entre des cellules qu'aucune de
    # ces deux familles de cellules ne réunit sont admis.
    a_controler = [(cle, codes) for cle, codes in ordonnees if cle[0] is not None]     # famille N3 × langue, tout le pool
    for famille in familles:                                                          # famille demandée × langue
        par_langue = {}
        for _, c in couples:
            if c["notation"].startswith(famille):                 # y compris les codes sans famille N3
                par_langue.setdefault(c["langue"], []).append(c)
        a_controler.extend(((famille, langue), codes) for langue, codes in sorted(par_langue.items()))
    for (famille, langue), codes in a_controler:
        distinctes = sorted({c["pi"] for c in codes})
        if len(distinctes) > 1:
            raise Erreur("plan à probabilités égales déclaré mais contredit : famille %s, vue %s, langue %s, "
                         "%d probabilités d'inclusion différentes (de %s à %s)"
                         % (famille, vue, langue, len(distinctes), distinctes[0], distinctes[-1]))


def intervalles(pool, textes, univers="u_tout", seuils=None, ensemble_commun=None, familles=None,
                repliques=REPLIQUES, graine=GRAINE, plan_probabilites_egales=None):
    """Intervalles selon le plan (BANC § 7.3). Arguments comme `estimer` ; chaque texte et chaque couple porte en plus
    `fiche` et `type_de_texte`. `familles` : préfixes Iconclass ; absent : les familles N3 du pool. Une ligne par
    famille, système (liste entière, `seuil` null, puis chaque seuil demandé) ou vue O-c, et langue (chaque langue,
    puis « globale »).

    `plan_probabilites_egales` (§ 7.3) : None, ou la vue (« SYSTEME » ou « SYSTEME@SEUIL ») que l'on déclare tirée à
    probabilités égales, un code par texte, par une procédure qui le garantit. Seules les lignes de cette vue peuvent
    être « decisionnel » : sans déclaration aucune, car des pi tirés égaux ne prouvent pas un plan à probabilités égales
    (nécessaire, pas suffisant). La déclaration est réservée à un échantillon de qualification, un seul tirage dans
    cette vue : sous elle, tout code du pool (toutes familles, y compris hors de `familles`, toutes langues,
    indécidables compris) doit appartenir à la vue (système présent dans les rangs de `univers`, rang <= seuil ; O-c :
    `o_c` vrai et O présent), sinon `Erreur` ; un pool qui réunit des tirages de plusieurs vues ne peut donc pas être
    déclaré. Des pi différents la contredisent aussi (`Erreur`), dans une cellule famille demandée (celle des lignes,
    quel que soit son niveau) × langue ou famille N3 × langue du pool."""
    champ = UNIVERS[univers]
    if familles is not None and not all(familles):
        raise Erreur("préfixe de famille vide")
    selections = [(s, t) for s in SYSTEMES for t in [None] + sorted(set(seuils or []))] + [("O-c", None)]
    declaree = _vue_declaree(plan_probabilites_egales, selections)
    if ensemble_commun is None:
        ensemble_commun = {}
        for t in textes:
            ensemble_commun[t["langue"]] = ensemble_commun.get(t["langue"], 0) + 1
    strates = strates_des_textes(textes)
    connus = {k for v in strates.values() for k in v}
    couples = [(_cle_texte(c), dict(c, pi=_verifier_pi(c.get("pi")))) for c in pool]
    for k, _ in couples:
        if k not in connus:
            raise Erreur("couple d'un texte absent des textes annotés : %s" % k)
    colonnes = multiplicites(strates, repliques, graine)
    sans_famille = None
    if familles is None:
        familles = sorted({famille_n3(c["notation"]) for _, c in couples} - {None})
        sans_famille = sum(famille_n3(c["notation"]) is None for _, c in couples)
    familles = list(dict.fromkeys(familles))
    vues = [v for v in vues_par_langue(textes, ensemble_commun) if v[0] != "globale_somme_brute"]
    memo = {}

    def colonne(valeurs):
        cle = tuple(sorted(valeurs.items()))
        if cle not in memo:
            memo[cle] = _colonne(valeurs, colonnes, repliques)
        return memo[cle]

    if declaree is not None:
        _controler_plan_declare(couples, champ, declaree, plan_probabilites_egales, familles)
    lignes = []
    for famille in familles:
        de_la_famille = [(k, c) for k, c in couples if c["notation"].startswith(famille)]
        for systeme, seuil in selections:
            dans = [(k, c) for k, c in de_la_famille if _dans_la_vue(c, champ, systeme, seuil)]
            for langue, poids, _, _, absentes in vues:
                # poids exacts par texte : [justes stricts, justes larges, justes ou faux] (BANC § 3.2, § 4.1)
                sommes, comptes, indecidables = {}, [0, 0, 0], 0
                probabilites = set()                   # pi distincts des codes décidés de la cellule (§ 7.3)
                if not absentes:                       # pas de valeur globale partielle (README)
                    for k, c in dans:
                        if c["langue"] not in poids:
                            continue
                        if c["reponse"] == "indecidable":
                            indecidables += 1
                            continue
                        probabilites.add(c["pi"])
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
                # BANC § 7.3 : W_t = somme des poids des codes jugés (juste ou fausse) du texte t ; ce sont les poids de
                # l'estimateur, donc, pour « globale », avec la fraction de tirage des textes (§ 3.2)
                effet = effet_de_plan(par_grandeur[2].values(), comptes[2]) if comptes[2] else None
                for i, nom in enumerate(("stricte", "large")):
                    ligne[nom] = _mesure(totaux[i], totaux[2], colonne(par_grandeur[i]), den, comptes[i], comptes[2],
                                         effet)
                ligne.update(niveaux(ligne["stricte"]["borne_inferieure_95"]))
                if langue == "globale":                # BANC § 7.2 : une famille se qualifie par langue
                    for nom, _ in NIVEAUX:
                        ligne["niveau_%s" % nom] = False
                        ligne["raison_niveau_%s" % nom] = "la qualification se fait par langue (§ 7.2)"
                # BANC § 7.3 : « Une décision de qualification n'est donc prise que sur un échantillon à probabilités
                # égales ; ailleurs, les niveaux sont » émis avec le statut « indicatif ». L'échantillon, c'est le plan
                # déclaré ; l'égalité exacte (Fraction) des pi tirés est nécessaire, pas suffisante. Les niveaux
                # eux-mêmes ne changent pas. « globale » n'a jamais de niveau (§ 7.2), donc pas de statut.
                de_la_vue_declaree = (systeme, seuil) == declaree
                ligne["probabilites_egales"] = len(probabilites) == 1 if probabilites else None
                ligne["statut_niveaux"] = (None if not probabilites or langue == "globale"
                                           else "decisionnel"
                                           if de_la_vue_declaree and ligne["probabilites_egales"]
                                           else "indicatif")
                lignes.append(ligne)
    return {"methode": {"bootstrap": "par texte, stratifié par langue", "repliques": repliques, "graine": graine,
                        "textes_par_strate": {lg: len(v) for lg, v in strates.items()},
                        "familles": "N3" if sans_famille is not None else familles,
                        "niveaux": "critère R1 seul (précision stricte, § 7.2) ; R2 à R9 et le jeu indépendant "
                                   "(§ 7.1) ne sont pas vérifiés ici",
                        "plan_probabilites_egales": plan_probabilites_egales,
                        "statut_niveaux": "decisionnel si la ligne est de la vue déclarée tirée à probabilités égales "
                                          "(plan_probabilites_egales : même système et même seuil) et si tous les codes "
                                          "décidés de la cellule ont la même probabilité d'inclusion "
                                          "(probabilites_egales, comparaison exacte), indicatif sinon (§ 7.3), null sans "
                                          "code décidé et pour la ligne globale ; les niveaux sont émis dans tous les "
                                          "cas"},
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
    p.add_argument("--plan-probabilites-egales", metavar="VUE", action="append",
                   help="déclare que la VUE (SYSTEME ou SYSTEME@SEUIL) a été tirée à probabilités égales, un code par "
                        "texte, par une procédure qui le garantit ; les autres vues, et tout sans cette option, sont "
                        "indicatives ; tout code du pool doit appartenir à la VUE ; option non répétable (protocole § 7.3)")
    a = p.parse_args(argv)
    chemin_pool, chemin_rapport = (os.path.join(a.dossier, n) for n in ("pool.jsonl", "rapport_pool.json"))
    try:
        declarations = a.plan_probabilites_egales or [None]
        if len(declarations) > 1:     # BANC § 7.3 : « La déclaration nomme la vue tirée » : une seule, aucune écartée
            raise Erreur("--plan-probabilites-egales répétée (%s) : une seule vue peut être déclarée"
                         % ", ".join(map(repr, declarations)))
        couples = joindre(list(lire_jsonl(chemin_pool)), lire_jugements(a.jugements))
        rapport = lire_json(chemin_rapport)
        seuils = [int(x) for x in a.seuils.split(",")] if a.seuils else None
        lignes = estimer(couples, rapport["textes_retenus"], a.univers, seuils, rapport["ensemble_commun"])
        selon_le_plan = intervalles(couples, rapport["textes_retenus"], a.univers, seuils, rapport["ensemble_commun"],
                                    a.famille, a.repliques, a.graine, declarations[0])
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
