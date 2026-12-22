#!/usr/bin/env python3
"""Mise en commun (pool) et tirage des couples (texte, notation) à juger, hybrides H1 à H3, feuilles d'annotation
aveugles et clé de désaveuglement (banc comparatif du codage libre, lot 5).

Spécification : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, « BANC » ci-dessous (§ 1.2, § 2.1, § 2.7, § 3.1 à § 3.5),
et FORMAT_SORTIE.md du dossier de données du banc. L'estimateur est dans estimation_pool.py. Python est justifié au
§ 9.1 du protocole (mise en commun et mesures ; indépendance envers le moteur : aucun import de oedipamaas/ ni de
tests/oracle/). Bibliothèque standard seulement. Aucun appel réseau.

Interface, formats, décisions et choix provisoires : README.md du dossier, section « Lot 5 ».
"""
import argparse
import hashlib
import json
import os
import subprocess
import sys
from fractions import Fraction

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import iconclass                                     # noqa: E402

DONNEES = "/home/user/donnees"
GRAINE = 20261220                                    # BANC § 1.1 : graine publique
PLAFOND = 4000                                       # BANC § 3.2 : au plus 4 000 nouveaux couples, par exécution
TEXTES_PAR_LANGUE = 10                               # BANC § 3.2 : pilote de 10 textes par langue (T-c5)
TYPES = ("positif", "negatif", "indetermine")
SOURCES = ("O", "L0", "L1a", "L1b")                  # systèmes exécutés (lots 1 et 3)
HYBRIDES = ("H1", "H2", "H3")                        # BANC § 2.7
SYSTEMES = SOURCES + HYBRIDES                        # tous dans l'union du pool (BANC § 3.2, § 3.5)
ETATS = ("complet", "interrompu", "erreur")          # FORMAT_SORTIE.md, fichier compagnon
STATUTS_CONCLUS = ("etabli", "conditionnel")         # conclus : établie, établie sous hypothèses (CAMPAGNE_C5 § 4.2)
# BANC § 3.2, tableau : (rang maximal, probabilité d'inclusion) ; au-delà du dernier rang : PROBA_AU_DELA
BANDES = ((10, Fraction(1)), (50, Fraction(1, 5)), (200, Fraction(1, 20)))
PROBA_AU_DELA = Fraction(1, 100)


class Erreur(Exception):
    """Entrée incohérente : on s'arrête, aucun repli silencieux."""


# ------------------------------------------------------------------ petits utilitaires
def chaine(parties):
    """Clé canonique d'un hachage : liste JSON compacte, UTF-8."""
    return json.dumps(parties, ensure_ascii=False, separators=(",", ":"))


def empreinte(parties):
    return hashlib.sha256(chaine(parties).encode("utf-8")).hexdigest()


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def sha256_dossier(dossier):
    h = hashlib.sha256()
    for racine, sous, fichiers in os.walk(dossier):
        sous.sort()
        for f in sorted(fichiers):
            chemin = os.path.join(racine, f)
            h.update((os.path.relpath(chemin, dossier) + "\0" + sha256_fichier(chemin) + "\n").encode("utf-8"))
    return h.hexdigest()


def json_ligne(o):
    return json.dumps(o, ensure_ascii=False, separators=(", ", ": "))


def lire_jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        for num, ligne in enumerate(f, 1):
            if ligne.strip():
                try:
                    yield json.loads(ligne)
                except ValueError as e:
                    raise Erreur("%s ligne %d : %s" % (chemin, num, e))


def lire_json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


def ecrire_jsonl(chemin, lignes):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        for o in lignes:
            f.write(json_ligne(o) + "\n")


def ecrire_json(chemin, objet):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        json.dump(objet, f, ensure_ascii=False, indent=2, sort_keys=True)
        f.write("\n")


# ------------------------------------------------------------------ probabilités et tirage (BANC § 3.2)
def probabilite_rang(rang):
    """Probabilité d'inclusion d'un couple par la liste d'un système, selon son rang (BANC § 3.2)."""
    if rang < 1:
        raise Erreur("rang < 1 : %r" % rang)
    for maximum, p in BANDES:
        if rang <= maximum:
            return p
    return PROBA_AU_DELA


def probabilite_union(probas):
    """1 - produit (1 - p_s) : les tirages par système sont indépendants (BANC § 3.2). Exacte (Fraction)."""
    reste = Fraction(1)
    for p in probas:
        reste *= 1 - p
    return 1 - reste


def tire(proba, graine, systeme, texte, notation):
    """Tirage de Bernoulli(proba) indépendant par (système, texte, notation) : l'entier u des 64 premiers bits de
    SHA-256 de la liste JSON [graine, "tirage", systeme, langue, fiche, type_de_texte, notation] ; retenu si
    u / 2^64 < proba (comparaison entière exacte). Ainsi l'ajout d'un texte ne change pas le tirage des autres
    (BANC § 3.2 ; consigne du lot 5)."""
    u = int(empreinte([graine, "tirage", systeme] + list(texte) + [notation])[:16], 16)
    return u * proba.denominator < proba.numerator << 64


# ------------------------------------------------------------------ vue O-c (BANC § 2.1)
def vue_c(ligne):
    """Vue (c) d'une ligne O : niveau 2 ou 3 du score ordinal, ou champ de vue (c) dans `details` (`s1_b2`, ou
    classe d'usage `appui_lexical_direct`). Choix provisoire (README) : union des trois critères ; un couple
    exploitable (niveau 1) de la vue (c) n'est pas perdu."""
    d = ligne["details"]
    return d.get("niveau") in (2, 3) or d.get("s1_b2") is True or d.get("classe_d_usage") == "appui_lexical_direct"


# ------------------------------------------------------------------ lecture et contrôle des entrées
def cle_texte(o):
    return (o["langue"], o["fiche"], o["type_de_texte"])


def charger_corpus(chemin):
    """{(langue, fiche, type_de_texte): texte} ; un texte null n'est pas un texte (FORMAT_SORTIE.md)."""
    res = {}
    for d in lire_json(chemin):
        for t in TYPES:
            if d.get(t) is not None:
                k = (d["langue"], d["k"], t)
                if k in res:
                    raise Erreur("texte en double dans le corpus : %r" % (k,))
                res[k] = d[t]
    return res


def charger_systeme(nom, chemin, corpus, univers):
    """Lit <nom>.jsonl et son compagnon <nom>.textes.jsonl ; contrôle format, univers, rangs, tri et comptes
    (FORMAT_SORTIE.md). Renvoie (listes : texte -> lignes triées par rang, etats : texte -> etat)."""
    if not chemin.endswith(".jsonl"):
        raise Erreur("fichier de système attendu en .jsonl : %s" % chemin)
    etats, comptes = {}, {}
    for o in lire_jsonl(chemin[:-len(".jsonl")] + ".textes.jsonl"):
        k = cle_texte(o)
        if k in etats:
            raise Erreur("%s : texte en double dans le fichier compagnon : %r" % (nom, k))
        if o["etat"] not in ETATS:
            raise Erreur("%s : état inconnu : %r" % (nom, o["etat"]))
        if o["systeme"] != nom:
            raise Erreur("%s : ligne d'un autre système : %r" % (nom, o["systeme"]))
        if k not in corpus:
            raise Erreur("%s : texte absent du corpus : %r" % (nom, k))
        etats[k] = o["etat"]
        comptes[k] = o["nombre_couples"]
    listes = {}
    for o in lire_jsonl(chemin):
        k = cle_texte(o)
        if o["systeme"] != nom:
            raise Erreur("%s : ligne d'un autre système : %r" % (nom, o["systeme"]))
        if k not in etats:
            raise Erreur("%s : couple d'un texte absent du fichier compagnon : %r" % (nom, k))
        if o["notation"] not in univers:
            raise Erreur("%s : notation hors univers U-tout : %r" % (nom, o["notation"]))
        listes.setdefault(k, []).append(o)
    for k, etat in etats.items():
        lignes = sorted(listes.get(k, []), key=lambda o: o["rang"])
        listes[k] = lignes
        if [o["rang"] for o in lignes] != list(range(1, len(lignes) + 1)):
            raise Erreur("%s : rangs non contigus pour %r" % (nom, k))
        if len({o["notation"] for o in lignes}) != len(lignes):
            raise Erreur("%s : notation en double pour %r" % (nom, k))
        for a, b in zip(lignes, lignes[1:]):
            if not (a["score"] > b["score"] or (a["score"] == b["score"] and a["notation"] < b["notation"])):
                raise Erreur("%s : rangs contraires au score puis à la notation pour %r" % (nom, k))
        if etat == "complet" and comptes[k] != len(lignes):
            raise Erreur("%s : %d couples lus, %d annoncés pour %r" % (nom, len(lignes), comptes[k], k))
    return listes, etats


def ensemble_commun(corpus, exclus_perimetre, etats_par_systeme):
    """BANC § 1.2 : seuls les textes complets pour tous les systèmes, les autres exclus et comptés. `exclus_perimetre` :
    texte -> raison (périmètre du corpus, BANC § 1.1). Renvoie (liste triée, liste des exclus avec raisons)."""
    communs, exclus = [], []
    for k in sorted(corpus):
        raisons = []
        if k in exclus_perimetre:
            raisons.append(exclus_perimetre[k])
        for s in sorted(etats_par_systeme):
            etat = etats_par_systeme[s].get(k, "absent")
            if etat != "complet":
                raisons.append("%s : %s" % (s, etat))
        if raisons:
            exclus.append({"langue": k[0], "fiche": k[1], "type_de_texte": k[2], "raisons": raisons})
        else:
            communs.append(k)
    return communs, exclus


# ------------------------------------------------------------------ hybrides (BANC § 2.7)
def _ligne_hybride(nom, version, texte, notation, score, rang, details):
    return {"systeme": nom, "version": version, "langue": texte[0], "fiche": texte[1], "type_de_texte": texte[2],
            "notation": notation, "score": score, "rang": rang, "details": details}


def hybrides_du_texte(texte, l1b, o, univers_k, versions):
    """H1 : L1b restreint aux notations conclues par O-tout pour ce texte. H2 : codes de O-tout ordonnés par le score
    de L1b ; les absents de L1b après, dans l'ordre du score ordinal puis de la notation. H3 : L1b restreint à U-K
    (BANC § 2.7). `l1b` et `o` sont les lignes du texte, triées par rang. Limite déclarée (README) : L1b s'arrête au
    rang 200, le score BM25 d'un code absent de L1b n'est pas connu."""
    for x in o:
        if x["details"].get("statut") not in STATUTS_CONCLUS:
            raise Erreur("O : statut non prévu parmi les codes conclus : %r" % x["details"].get("statut"))
    conclus = {x["notation"] for x in o}
    res = {}
    for nom, garde in (("H1", conclus), ("H3", univers_k)):
        res[nom] = [_ligne_hybride(nom, versions[nom], texte, x["notation"], x["score"], r, {"rang_l1b": x["rang"]})
                    for r, x in enumerate((x for x in l1b if x["notation"] in garde), 1)]
    par_l1b = {x["notation"]: x for x in l1b}
    presents = sorted((x for x in o if x["notation"] in par_l1b), key=lambda x: par_l1b[x["notation"]]["rang"])
    absents = sorted((x for x in o if x["notation"] not in par_l1b), key=lambda x: (-x["score"], x["notation"]))
    h2 = []
    for x in presents:
        y = par_l1b[x["notation"]]
        h2.append(_ligne_hybride("H2", versions["H2"], texte, x["notation"], y["score"], len(h2) + 1,
                                 {"dans_l1b": True, "rang_l1b": y["rang"], "rang_o": x["rang"]}))
    # score des absents : négatif, donc sous tout score BM25 (positif), décroissant avec le rang (README)
    for i, x in enumerate(absents, 1):
        h2.append(_ligne_hybride("H2", versions["H2"], texte, x["notation"], -i, len(h2) + 1,
                                 {"dans_l1b": False, "rang_l1b": None, "rang_o": x["rang"]}))
    res["H2"] = h2
    return res


# ------------------------------------------------------------------ pool d'un texte (BANC § 3.2)
def candidats_du_texte(listes, univers_k):
    """`listes` : système -> lignes du texte triées par rang. Renvoie notation -> {rangs, rangs_u_k, o_c, probas}.
    `rangs_u_k` : rang renuméroté dans la liste du système restreinte à U-K (BANC § 2.7 ; README)."""
    res = {}
    for s in SYSTEMES:
        rang_uk = 0
        for x in listes.get(s, []):
            n = x["notation"]
            c = res.setdefault(n, {"rangs": {}, "rangs_u_k": {}, "o_c": False, "probas": {}})
            c["rangs"][s] = x["rang"]
            if n in univers_k:
                rang_uk += 1
                c["rangs_u_k"][s] = rang_uk
            p = probabilite_rang(x["rang"])
            if s == "O" and vue_c(x):                  # BANC § 3.2 : toute la vue O-c, probabilité 1
                c["o_c"] = True
                p = Fraction(1)
            c["probas"][s] = p
    return res


def pool_du_texte(texte, listes, univers_k, graine=GRAINE):
    """Couples tirés d'un texte, triés par notation, avec leur probabilité d'inclusion exacte (union)."""
    res = []
    for n, c in sorted(candidats_du_texte(listes, univers_k).items()):
        tire_par = [s for s in SYSTEMES if s in c["probas"] and tire(c["probas"][s], graine, s, texte, n)]
        if not tire_par:
            continue
        res.append({"notation": n, "rangs": c["rangs"], "rangs_u_k": c["rangs_u_k"], "o_c": c["o_c"],
                    "probabilite": probabilite_union(c["probas"].values()), "tire_par": tire_par})
    return res


# ------------------------------------------------------------------ textes annotés et plafond (BANC § 3.2)
def ordre_textes(textes, graine=GRAINE):
    """Ordre des textes d'une langue, tiré d'avance : tri par SHA-256 de [graine, "ordre-textes", langue, fiche,
    type_de_texte]. Indépendant des sorties des systèmes."""
    return sorted(textes, key=lambda k: empreinte([graine, "ordre-textes"] + list(k)))


def taille_attendue(texte, listes, univers_k, jugements):
    """Nombre ATTENDU de couples nouveaux du pool d'un texte, avant tout tirage : somme exacte des probabilités
    d'inclusion (union des systèmes) des couples candidats non jugés dans c5 (BANC § 3.2 : le plafond porte sur les
    nouveaux couples et le nombre de textes est réduit avant le tirage)."""
    return sum((probabilite_union(c["probas"].values())
                for n, c in candidats_du_texte(listes, univers_k).items() if texte + (n,) not in jugements),
               Fraction(0))


def selectionner_textes(textes, attendus_par_texte, par_langue=TEXTES_PAR_LANGUE, plafond=PLAFOND, graine=GRAINE):
    """Les `par_langue` premiers textes de chaque langue dans l'ordre tiré d'avance, entrelacés (en, fr, en, fr, ...).
    Le nombre de textes gardés se fixe AVANT tout tirage (BANC § 3.2) : on parcourt cet entrelacement et on s'arrête
    avant que la somme des tailles attendues dépasse le plafond. Les profondeurs ne changent jamais, rien n'est retiré
    après le tirage ; la taille réalisée peut dépasser le plafond par le hasard. `attendus_par_texte` : fonction
    texte -> nombre attendu de couples nouveaux (taille_attendue). Renvoie (retenus, retirés_par_le_plafond)."""
    ordres = [ordre_textes([k for k in textes if k[0] == lg], graine)[:par_langue]
              for lg in sorted({k[0] for k in textes})]
    entrelaces = [o[i] for i in range(par_langue) for o in ordres if i < len(o)]
    total, n = 0, 0
    for k in entrelaces:
        total += attendus_par_texte(k)
        if total > plafond:
            break
        n += 1
    return entrelaces[:n], entrelaces[n:]


# ------------------------------------------------------------------ jugements c5 (BANC § 3.1)
def charger_c5(dossier, corpus):
    """Copie de c5 (dossier c5_ablations/) : reference.json + echantillon/cle.json (jugements adjugés),
    echantillon/reemplois.json (couples du 14/12 repris par c5), feuilles/{fr,en}.json (contrôle d'identité : le texte
    jugé doit être, à l'octet, celui du corpus) et etats/E0/textes_exclus_1412.json (périmètre comparable de c5,
    BANC § 1.1). Identité d'un couple : (langue, fiche, type_de_texte, notation) (BANC § 10).
    Renvoie (jugements : identité -> jugement, exclus du périmètre : texte -> raison, chemins lus)."""
    noms = ["reference.json", "echantillon/cle.json", "echantillon/reemplois.json", "feuilles/fr.json",
            "feuilles/en.json", "etats/E0/textes_exclus_1412.json"]
    chemins = {n: os.path.join(dossier, n) for n in noms}
    manquants = [n for n, c in chemins.items() if not os.path.isfile(c)]
    if manquants:
        raise Erreur("jugements c5 introuvables sous %s : %s" % (dossier, ", ".join(manquants)))
    reference, cle = lire_json(chemins["reference.json"]), lire_json(chemins["echantillon/cle.json"])
    if set(reference) != set(cle):
        raise Erreur("c5 : reference.json et cle.json ne couvrent pas les mêmes identifiants")
    feuilles = {}
    for lg in ("fr", "en"):
        for e in lire_json(chemins["feuilles/%s.json" % lg])["elements"]:
            feuilles[e["id"]] = e
    if set(feuilles) != set(cle):
        raise Erreur("c5 : les feuilles et la clé ne couvrent pas les mêmes identifiants")
    jugements = {}

    def ajouter(c, reponse, specificite, origine):
        k = cle_texte(c) + (c["notation"],)
        verifier_jugement(reponse, specificite, "c5 %r" % (k,))
        if k[:3] not in corpus:
            raise Erreur("c5 : couple d'un texte absent du corpus : %r" % (k,))
        if k in jugements:
            raise Erreur("c5 : couple jugé deux fois : %r" % (k,))
        jugements[k] = {"reponse": reponse, "specificite": specificite, "origine": origine}

    for i in sorted(cle):
        c = cle[i]
        if feuilles[i]["notation"] != c["notation"] or corpus.get(cle_texte(c)) != feuilles[i]["texte"]:
            raise Erreur("c5 : l'identité du couple %s ne correspond pas au corpus (texte ou notation)" % i)
        ajouter(c, reference[i]["reponse"], reference[i]["specificite"], "c5")
    for r in lire_json(chemins["echantillon/reemplois.json"]):
        ajouter(r, r["reponse"], r["specificite"], "c5_reemploi_1412")
    exclus = {cle_texte(x): "hors du périmètre comparable de c5 (exclu au 14/12)"
              for x in lire_json(chemins["etats/E0/textes_exclus_1412.json"])}
    return jugements, exclus, chemins


def verifier_jugement(reponse, specificite, ou):
    """Réponses et spécificité (BANC § 3.1 ; format de réponse de la consigne c5)."""
    if reponse not in ("juste", "fausse", "indecidable"):
        raise Erreur("%s : réponse inconnue : %r" % (ou, reponse))
    if reponse == "juste":
        if specificite not in ("adequate", "trop_generale"):
            raise Erreur("%s : spécificité attendue pour « juste » : %r" % (ou, specificite))
    elif specificite is not None:
        raise Erreur("%s : spécificité donnée pour « %s »" % (ou, reponse))


# ------------------------------------------------------------------ feuilles aveugles et clé (BANC § 3.4)
class Libelles:
    """Libellés Iconclass (langue du texte et anglais) et ancêtres, comme les feuilles de c5. Un libellé absent dans
    la langue du texte est écrit null (pas de repli) ; absent en français ET en anglais : erreur."""

    def __init__(self, dossier, langues):
        _, enfants, _ = iconclass.lire_notations(os.path.join(dossier, "notations.txt"))
        self.parents = iconclass.parents_depuis_enfants(enfants)
        self.lib = {lg: iconclass.lire_libelles(dossier, lg)[0] for lg in set(langues) | {"en"}}
        self.memo = {}

    def _entree(self, n, langue):
        return {"notation": n, "libelle_langue_du_texte": self.lib[langue].get(n), "libelle_en": self.lib["en"].get(n)}

    def entree(self, n, langue):
        e = self._entree(n, langue)
        if e["libelle_langue_du_texte"] is None and e["libelle_en"] is None:
            raise Erreur("aucun libellé pour la notation %r : couple non jugeable" % n)
        anc = iconclass.ancetres(n, self.parents, self.memo, set())
        e["ancetres"] = [self._entree(a, langue) for a in sorted(anc, key=lambda a: (len(a), a))]
        return e


def identifiant_couple(graine, texte, notation):
    """Identifiant opaque : 12 chiffres hexadécimaux, sans rien qui dise le système ou le rang."""
    return empreinte([graine, "id"] + list(texte) + [notation])[:12]


def identifiant_texte(graine, texte):
    return empreinte([graine, "texte"] + list(texte))[:12]


def feuilles_et_cle(textes, pools, corpus, libelles, graine=GRAINE):
    """Une ligne de feuille par texte : texte_id, langue, texte, couples [identifiant, notation, libellés, ancêtres].
    Ni système, ni rang, ni score, ni nombre de systèmes, ni type de texte (BANC § 3.4). Ordre des couples et des
    textes aléatoire à graine. La clé porte tout le reste, dans un fichier séparé. Les couples réemployés n'y sont
    pas. Renvoie (feuilles : langue -> lignes, lignes de clé)."""
    feuilles, cle, vus = {}, [], {}
    for k in sorted(textes, key=lambda k: empreinte([graine, "ordre-feuille"] + list(k))):
        texte_id = identifiant_texte(graine, k)
        nouveaux = [c for c in pools[k] if not c["reemploi"]]
        nouveaux.sort(key=lambda c: empreinte([graine, "ordre", c["id"]]))
        for i, quoi in [(texte_id, k)] + [(c["id"], k + (c["notation"],)) for c in nouveaux]:
            if vus.setdefault(i, quoi) != quoi:
                raise Erreur("collision d'identifiants opaques : %s" % i)
        if not nouveaux:
            continue
        couples = []
        for c in nouveaux:
            e = {"id": c["id"]}
            e.update(libelles.entree(c["notation"], k[0]))
            couples.append(e)
            cle.append({"id": c["id"], "texte_id": texte_id, "langue": k[0], "fiche": k[1], "type_de_texte": k[2],
                        "notation": c["notation"], "systemes": [s for s in SYSTEMES if s in c["rangs"]],
                        "rangs": c["rangs"], "rangs_u_k": c["rangs_u_k"], "o_c": c["o_c"],
                        "tire_par": c["tire_par"], "probabilite": float(c["probabilite"]),
                        "probabilite_fraction": str(c["probabilite"])})
        feuilles.setdefault(k[0], []).append(
            {"texte_id": texte_id, "langue": k[0], "texte": corpus[k], "couples": couples})
    cle.sort(key=lambda o: o["id"])
    return feuilles, cle


REFERENCE_CONSIGNE = """Consigne et réponses : celles de la campagne c5, sans changement.
Référence : docs/mesures/CAMPAGNE_C5_1912.md, § 4.5, qui renvoie au protocole du 14/12 (PROTOCOLE.md,
« Ce que voit l'annotateur », « Question et réponses », « Annotation et adjudication » ; branche donnees/banc-graphes).
Réponses : un fichier JSON ou JSONL, un objet par couple : id, reponse (juste | fausse | indecidable), specificite
(adequate | trop_generale, pour « juste » seulement), justification.
"""


# ------------------------------------------------------------------ construction complète
def _git(dossier, *args):
    return subprocess.run(["git", "-C", dossier] + list(args), capture_output=True, text=True, check=True).stdout.strip()


def construire(systemes, textes, univers_tout, univers_k, c5, dossier_iconclass, sortie,
               par_langue=TEXTES_PAR_LANGUE, plafond=PLAFOND, graine=GRAINE):
    """Construit le dossier `sortie` (qui doit être absent ou vide). `systemes` : {"O": chemin, "L0": ..., "L1a": ...,
    "L1b": ...} ; `c5` : dossier c5_ablations/. Renvoie le rapport."""
    if set(systemes) != set(SOURCES):
        raise Erreur("systèmes attendus : %s" % ", ".join(SOURCES))
    if os.path.isdir(sortie) and os.listdir(sortie):
        raise Erreur("le dossier de sortie n'est pas vide : %s" % sortie)
    code = os.path.dirname(os.path.abspath(__file__))
    corpus = charger_corpus(textes)
    u_tout = set(open(univers_tout, encoding="utf-8").read().split())
    u_k = set(open(univers_k, encoding="utf-8").read().split())
    jugements, exclus_perimetre, chemins_c5 = charger_c5(c5, corpus)

    entrees = {"textes": textes, "univers_tout": univers_tout, "univers_k": univers_k,
               "notations.txt": os.path.join(dossier_iconclass, "notations.txt")}
    entrees.update({"c5/" + n: c for n, c in chemins_c5.items()})
    listes, etats = {}, {}
    for s in SOURCES:
        listes[s], etats[s] = charger_systeme(s, systemes[s], corpus, u_tout)
        entrees[s] = systemes[s]
        entrees[s + ".textes"] = systemes[s][:-len(".jsonl")] + ".textes.jsonl"
    empreintes = {n: sha256_fichier(c) for n, c in entrees.items()}
    empreintes["iconclass_txt"] = sha256_dossier(os.path.join(dossier_iconclass, "txt"))
    empreintes_code = {f: sha256_fichier(os.path.join(code, f)) for f in ("pool.py", "iconclass.py")}
    commit = _git(code, "rev-parse", "HEAD")
    config = {"graine": graine, "par_langue": par_langue, "plafond": plafond, "code": empreintes_code,
              "entrees": empreintes}
    versions = {s: "%s+%s" % (commit, empreinte([s, chaine(config)])[:12]) for s in HYBRIDES}

    communs, exclus = ensemble_commun(corpus, exclus_perimetre, etats)
    if not communs:
        raise Erreur("ensemble commun vide")

    # hybrides sur tout l'ensemble commun (BANC § 2.7), puis pool de chaque texte commun
    hybrides = {s: [] for s in HYBRIDES}
    hybrides_textes = {s: [] for s in HYBRIDES}
    par_texte = {}
    for k in communs:
        h = hybrides_du_texte(k, listes["L1b"][k], listes["O"][k], u_k, versions)
        for s in HYBRIDES:
            hybrides[s].extend(h[s])
            hybrides_textes[s].append({"systeme": s, "version": versions[s], "langue": k[0], "fiche": k[1],
                                       "type_de_texte": k[2], "etat": "complet", "temps_cpu": None,
                                       "temps_mur": None, "nombre_couples": len(h[s])})
        par_texte[k] = {s: listes[s][k] for s in SOURCES}
        par_texte[k].update(h)

    # BANC § 3.2 : textes gardés d'après la taille attendue, AVANT tout tirage ; puis tirage sur ces seuls textes
    attendus = {}

    def attendu(k):
        if k not in attendus:
            attendus[k] = taille_attendue(k, par_texte[k], u_k, jugements)
        return attendus[k]

    retenus, retires = selectionner_textes(communs, attendu, par_langue, plafond, graine)
    for k in retires:
        attendu(k)                                           # pour le rapport (textes au-delà de l'arrêt)
    pools = {}
    for k in retenus:
        pools[k] = pool_du_texte(k, par_texte[k], u_k, graine)
        for c in pools[k]:
            j = jugements.get(k + (c["notation"],))          # BANC § 3.1 : réemploi des seuls couples tirés (README)
            c["reemploi"] = j is not None
            c["jugement"] = j
            c["id"] = None if j else identifiant_couple(graine, k, c["notation"])
    libelles = Libelles(dossier_iconclass, {k[0] for k in retenus})
    feuilles, cle = feuilles_et_cle(retenus, pools, corpus, libelles, graine)

    # --- écriture
    sorties = []

    def jsonl(rel, lignes):
        ecrire_jsonl(os.path.join(sortie, rel), lignes)
        sorties.append(rel)

    lignes_pool = []
    for k in sorted(retenus):
        for c in pools[k]:
            o = {"langue": k[0], "fiche": k[1], "type_de_texte": k[2]}
            o.update(c)
            o["probabilite"] = float(c["probabilite"])
            o["probabilite_fraction"] = str(c["probabilite"])
            lignes_pool.append(o)
    jsonl("pool.jsonl", lignes_pool)
    for lg in sorted(feuilles):
        jsonl("feuilles/feuille_%s.jsonl" % lg, feuilles[lg])
    os.makedirs(os.path.join(sortie, "feuilles"), exist_ok=True)
    with open(os.path.join(sortie, "feuilles", "CONSIGNE.txt"), "w", encoding="utf-8", newline="\n") as f:
        f.write(REFERENCE_CONSIGNE)
    sorties.append("feuilles/CONSIGNE.txt")
    jsonl("cle/cle.jsonl", cle)
    for s in HYBRIDES:
        jsonl("hybrides/%s.jsonl" % s, hybrides[s])
        jsonl("hybrides/%s.textes.jsonl" % s, hybrides_textes[s])

    rapport = faire_rapport(corpus, communs, exclus, retenus, retires, par_texte, pools, jugements, feuilles,
                            attendus, par_langue, plafond, graine)
    ecrire_json(os.path.join(sortie, "rapport_pool.json"), rapport)
    sorties.append("rapport_pool.json")
    manifeste = {
        "commit": commit,
        "arbre_modifie": _git(code, "status", "--porcelain", "--", code).splitlines(),
        "configuration": config,
        "versions_hybrides": versions,
        "chemins_entrees": entrees,
        "chemin_iconclass": dossier_iconclass,
        "sorties": {rel: sha256_fichier(os.path.join(sortie, rel)) for rel in sorted(sorties)},
    }
    ecrire_json(os.path.join(sortie, "MANIFESTE.json"), manifeste)
    return rapport


def faire_rapport(corpus, communs, exclus, retenus, retires, par_texte, pools, jugements, feuilles,
                  attendus, par_langue, plafond, graine):
    """rapport_pool.json : tailles par texte, par langue, par système ; nouveaux, réemplois ; taille attendue (celle
    que le plafond borne) et réalisée (BANC § 3.2) ; exclus (BANC § 5)."""
    langues = sorted({k[0] for k in corpus})

    def ident(k):
        return {"langue": k[0], "fiche": k[1], "type_de_texte": k[2]}

    textes = []
    totaux = {lg: {"textes": 0, "couples_du_pool": 0, "couples_nouveaux": 0, "reemplois": 0} for lg in langues}
    systemes = {s: {"codes_des_listes": 0, "couples_du_pool": 0, "couples_de_probabilite_1": 0,
                    "couples_nouveaux": 0} for s in SYSTEMES}
    o_c = {"couples": 0, "desaccords_entre_criteres": 0}
    juges_non_tires = 0
    retenus_tries = sorted(retenus)
    for k in retenus_tries:
        p = pools[k]
        t = ident(k)
        t.update({"texte_id": identifiant_texte(graine, k), "candidats": len({x["notation"] for s in SYSTEMES
                                                                             for x in par_texte[k][s]}),
                  "couples_du_pool": len(p), "couples_nouveaux": sum(not c["reemploi"] for c in p),
                  "reemplois": sum(c["reemploi"] for c in p),
                  "couples_nouveaux_attendus": float(attendus[k]),
                  "par_systeme": {s: sum(s in c["rangs"] for c in p) for s in SYSTEMES}})
        textes.append(t)
        tot = totaux[k[0]]
        tot["textes"] += 1
        for cle in ("couples_du_pool", "couples_nouveaux", "reemplois"):
            tot[cle] += t[cle]
        for s in SYSTEMES:
            systemes[s]["codes_des_listes"] += len(par_texte[k][s])
            for c in p:
                if s in c["rangs"]:
                    systemes[s]["couples_du_pool"] += 1
                    systemes[s]["couples_de_probabilite_1"] += c["probabilite"] == 1
                    systemes[s]["couples_nouveaux"] += not c["reemploi"]
        for x in par_texte[k]["O"]:
            if vue_c(x):
                d = x["details"]
                o_c["couples"] += 1
                o_c["desaccords_entre_criteres"] += len({d.get("niveau") in (2, 3), d.get("s1_b2") is True,
                                                         d.get("classe_d_usage") == "appui_lexical_direct"}) > 1
        tires = {c["notation"] for c in p}
        juges_non_tires += sum(1 for j in jugements if j[:3] == k and j[3] not in tires)
    return {
        "graine": graine, "plafond": plafond, "textes_par_langue_demandes": par_langue,
        "corpus": {lg: sum(k[0] == lg for k in corpus) for lg in langues},
        "ensemble_commun": {lg: sum(k[0] == lg for k in communs) for lg in langues},
        "textes_exclus": exclus,
        "textes_retenus": textes,
        "textes_retires_par_le_plafond": [dict(ident(k), couples_nouveaux_attendus=float(attendus[k]))
                                          for k in retires],
        "taille_attendue": {                                  # BANC § 3.2 : couples nouveaux des textes gardés
            "total": float(sum((attendus[k] for k in retenus), Fraction(0))),
            "par_langue": {lg: float(sum((attendus[k] for k in retenus if k[0] == lg), Fraction(0)))
                           for lg in langues}},
        "taille_realisee": {"total": sum(t["couples_nouveaux"] for t in totaux.values()),
                            "par_langue": {lg: totaux[lg]["couples_nouveaux"] for lg in langues}},
        "plafond_applique": bool(retires),
        "par_langue": totaux,
        "par_systeme": systemes,
        "total": {cle: sum(t[cle] for t in totaux.values()) for cle in
                  ("textes", "couples_du_pool", "couples_nouveaux", "reemplois")},
        "vue_o_c": o_c,
        "c5": {"jugements_charges": len(jugements), "reemplois_dans_le_pool": sum(t["reemplois"] for t in textes),
               "juges_des_textes_retenus_non_tires": juges_non_tires},
        "feuilles": {lg: {"textes": len(f), "couples": sum(len(x["couples"]) for x in f),
                          "libelles_absents_dans_la_langue": sum(c["libelle_langue_du_texte"] is None
                                                                 for x in f for c in x["couples"])}
                     for lg, f in sorted(feuilles.items())},
    }


def lire_args(argv=None):
    b = os.path.join(DONNEES, "banc_comparatif")
    p = argparse.ArgumentParser(description="Pool, tirage, hybrides et feuilles aveugles (lot 5 du banc comparatif).")
    p.add_argument("--O", default=os.path.join(b, "lot3", "O.jsonl"), help="sortie de O (délai de 300 s)")
    p.add_argument("--L0", default=os.path.join(b, "lot1", "L0.jsonl"))
    p.add_argument("--L1a", default=os.path.join(b, "lot1", "L1a.jsonl"))
    p.add_argument("--L1b", default=os.path.join(b, "lot1", "L1b.jsonl"))
    p.add_argument("--textes", default=os.path.join(b, "textes", "textes_c5.json"))
    p.add_argument("--univers-tout", default=os.path.join(b, "lot1", "univers_tout.txt"))
    p.add_argument("--univers-k", default=os.path.join(b, "lot3", "univers_k.txt"))
    p.add_argument("--iconclass", default=os.path.join(DONNEES, "iconclass-data"))
    p.add_argument("--c5", required=True, help="dossier c5_ablations/ extrait de la copie privée de c5")
    p.add_argument("--sortie", required=True, help="dossier de sortie, absent ou vide, hors du dépôt")
    p.add_argument("--textes-par-langue", type=int, default=TEXTES_PAR_LANGUE)
    p.add_argument("--plafond", type=int, default=PLAFOND)
    p.add_argument("--graine", type=int, default=GRAINE)
    return p.parse_args(argv)


def main(argv=None):
    a = lire_args(argv)
    try:
        r = construire({s: getattr(a, s) for s in SOURCES}, a.textes, a.univers_tout, a.univers_k, a.c5, a.iconclass,
                       a.sortie, a.textes_par_langue, a.plafond, a.graine)
    except Erreur as e:
        print("erreur : %s" % e, file=sys.stderr)
        return 1
    print(json.dumps({"total": r["total"], "par_langue": r["par_langue"], "textes_exclus": len(r["textes_exclus"]),
                      "plafond": r["plafond"], "plafond_applique": r["plafond_applique"],
                      "taille_attendue": r["taille_attendue"], "taille_realisee": r["taille_realisee"]},
                     ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
