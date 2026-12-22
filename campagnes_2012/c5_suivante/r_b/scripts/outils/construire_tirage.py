#!/usr/bin/env python3
"""Tirage des textes de R-B et feuilles d'annotation.

Spécification : PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2 (« Échantillon » : 60 textes de P-comp, 40 fr et 20 en, et 60 de
P-réel, 12 par strate, tirés avant toute sortie des nouveaux états ; « Phase 1 » : deux annotateurs indépendants) ;
§ 3 (population P-comp et P-réel) ; contrat rb-tirage (rang, pilote, identifiants opaques, champs des feuilles).

Aucune sortie de moteur n'est lue : seuls les textes d'entrée de P-comp (lot_*.jsonl) et population.jsonl de P-réel.

    construire_tirage.py --sortie DOSSIER     écrit DOSSIER/tirage et DOSSIER/feuilles (qui ne doivent pas exister)
    construire_tirage.py --verifier DOSSIER   reconstruit en mémoire et compare à l'octet, sans rien écrire
"""

import argparse
import collections
import glob
import hashlib
import json
import os
import re
import sys

CAMPAGNES = "/home/user/donnees"
P_COMP = (CAMPAGNES + "/campagnes_1912/sources_1412/bancs_phase1/v3/mesure_preference_c5f8ca7/brut/"
          "commande_production/entrees")
P_REEL = CAMPAGNES + "/campagnes_2012/c5_suivante/p_reel/population.jsonl"

# Contrat rb-tirage : « Rang = SHA-256(« rb-2212-v1 » ‖ id) » ; concaténation sans séparateur, en UTF-8,
# comme « c5-reel-v1 » (§ 3 et construire_p_reel.py).
GRAINE = "rb-2212-v1"
# Contrat : l'ordre des identifiants opaques ne doit rien dire de la strate ni du rang : seconde empreinte.
ORDRE_OPAQUE = "ordre"

# § 10.2 : 40 fr et 20 en de P-comp ; 12 par strate de P-réel.
P_COMP_QUOTAS = {"fr": 40, "en": 20}
P_REEL_PAR_STRATE = 12
# Contrat : « en fr, stratifier par type positif / négatif / indéterminé au prorata » ; ordre du contrat,
# qui départage les restes égaux.
TYPES = ("positif", "negatif", "indetermine")
# Contrôle de la population (§ 3 : « fr 300, en indéterminé 100 » ; P-réel : 40 textes par strate).
EFFECTIFS = {
    "pcomp_fr_positif": 100, "pcomp_fr_negatif": 100, "pcomp_fr_indetermine": 100, "pcomp_en_indetermine": 100,
    "preel_fr_notice_joconde": 40, "preel_fr_description_palissy": 40, "preel_en_etiquette_aic": 40,
    "preel_en_etiquette_cleveland": 40, "preel_en_description_visuelle": 40,
}
# Contrat : « Pilote = les 10 premiers par rang de l'ensemble des 120 (au moins 4 fr et 4 en) ».
PILOTE = 10
PILOTE_PAR_LANGUE = 4
ANNOTATEURS = ("A", "B")


def exiger(condition, message):
    if not condition:
        raise SystemExit("tirage arrêté : " + message)


def sha256(octets):
    return hashlib.sha256(octets).hexdigest()


def rang(identifiant):
    return sha256((GRAINE + identifiant).encode("utf-8"))


def lire_jsonl(chemin):
    with open(chemin, "rb") as f:
        octets = f.read()
    return [json.loads(l) for l in octets.decode("utf-8").split("\n") if l.strip()], sha256(octets)


def lire_p_comp(dossier):
    textes, entrees = {}, []
    for chemin in sorted(glob.glob(os.path.join(dossier, "lot_*.jsonl"))):
        lignes, empreinte = lire_jsonl(chemin)
        entrees.append({"fichier": chemin, "sha256": empreinte, "lignes": len(lignes)})
        for d in lignes:
            ancien = textes.setdefault(d["id"], d)
            exiger(ancien == d, "P-comp : même identifiant, contenus différents : " + d["id"])
    population = []
    for identifiant in sorted(textes):
        d = textes[identifiant]
        m = re.fullmatch(r"(fr|en)-\d+-(positif|negatif|indetermine)", identifiant)
        exiger(m and m.group(1) == d["langue"], "P-comp : identifiant inattendu : " + identifiant)
        population.append({"id": identifiant, "corpus": "P-comp", "strate": "pcomp_%s_%s" % m.groups(),
                           "langue": d["langue"], "titre": d.get("titre", ""), "description": d["texte"]})
    return population, entrees


def lire_p_reel(chemin):
    lignes, empreinte = lire_jsonl(chemin)
    population = [{"id": d["id"], "corpus": "P-réel", "strate": "preel_" + d["strate"], "langue": d["langue"],
                   "titre": d.get("titre", ""), "description": d["texte"]} for d in lignes]
    return population, [{"fichier": chemin, "sha256": empreinte, "lignes": len(lignes)}]


def prorata(total, effectifs, ordre):
    """Plus forts restes ; à restes égaux, l'ordre donné."""
    somme = sum(effectifs[s] for s in ordre)
    parts = {s: total * effectifs[s] // somme for s in ordre}
    restes = sorted(ordre, key=lambda s: (-(total * effectifs[s] % somme), ordre.index(s)))
    for s in restes[:total - sum(parts.values())]:
        parts[s] += 1
    return parts


def quotas(effectifs):
    q = prorata(P_COMP_QUOTAS["fr"], effectifs, ["pcomp_fr_" + t for t in TYPES])
    q["pcomp_en_indetermine"] = P_COMP_QUOTAS["en"]  # seul type anglais disponible (§ 13)
    q.update({s: P_REEL_PAR_STRATE for s in effectifs if s.startswith("preel_")})
    return q


def choisir_pilote(tires):
    """Les premiers par rang ; si une langue en a moins de 4, ses suivants remplacent les derniers de l'autre."""
    pilote = tires[:PILOTE]
    ajustements = []
    for langue in ("fr", "en"):
        while sum(t["langue"] == langue for t in pilote) < PILOTE_PAR_LANGUE:
            sortant = [t for t in pilote if t["langue"] != langue][-1]
            entrant = next(t for t in tires if t["langue"] == langue and t not in pilote)
            pilote = [t for t in pilote if t is not sortant] + [entrant]
            ajustements.append({"sort": sortant["id"], "entre": entrant["id"], "langue_completee": langue})
    return sorted(pilote, key=lambda t: t["rang"]), ajustements


def json_octets(objet):
    return (json.dumps(objet, ensure_ascii=False, indent=1, sort_keys=True) + "\n").encode("utf-8")


def construire(p_comp=P_COMP, p_reel=P_REEL):
    """Renvoie {chemin relatif : octets} : tirage/ et feuilles/."""
    comp, entrees_comp = lire_p_comp(p_comp)
    reel, entrees_reel = lire_p_reel(p_reel)
    population = comp + reel
    exiger(len({d["id"] for d in population}) == len(population), "identifiants en double")
    effectifs = dict(collections.Counter(d["strate"] for d in population))
    exiger(effectifs == EFFECTIFS, "effectifs de strate inattendus : %r" % effectifs)

    q = quotas(effectifs)
    tires = []
    for strate in EFFECTIFS:
        membres = sorted((dict(d, rang=rang(d["id"])) for d in population if d["strate"] == strate),
                         key=lambda d: d["rang"])
        tires += membres[:q[strate]]
    tires.sort(key=lambda d: d["rang"])
    exiger(len(tires) == 120, "120 textes attendus")
    exiger(len({d["description"] for d in tires}) == len(tires), "descriptions en double dans le tirage")

    pilote, ajustements = choisir_pilote(tires)
    ids_pilote = {d["id"] for d in pilote}
    opaques = sorted(tires, key=lambda d: sha256((GRAINE + ORDRE_OPAQUE + d["id"]).encode("utf-8")))
    for numero, d in enumerate(opaques, 1):
        d["rb"] = "rb-%03d" % numero
    rb = {d["id"]: d["rb"] for d in opaques}

    # Contrat : id_texte, langue, titre s'il existe, description, et aucun autre champ.
    def feuille(textes):
        lignes = []
        for d in textes:
            ligne = {"id_texte": d["rb"], "langue": d["langue"]}
            if d["titre"].strip():
                ligne["titre"] = d["titre"]
            ligne["description"] = d["description"]
            lignes.append(json.dumps(ligne, ensure_ascii=False) + "\n")
        return "".join(lignes).encode("utf-8")

    fichiers = {}
    for nom, textes in (("pilote", [d for d in opaques if d["id"] in ids_pilote]), ("complet", opaques)):
        octets = feuille(textes)
        for annotateur in ANNOTATEURS:  # § 10.2 : deux annotateurs, feuilles identiques
            fichiers["feuilles/%s/%s/textes.jsonl" % (nom, annotateur)] = octets
    fichiers["tirage/cle_ids.json"] = json_octets(
        {d["rb"]: {"id": d["id"], "corpus": d["corpus"], "strate": d["strate"], "rang": d["rang"],
                   "pilote": d["id"] in ids_pilote} for d in opaques})

    comptes = {s: {"population": effectifs[s], "tires": q[s],
                   "pilote": sum(d["strate"] == s for d in pilote)} for s in EFFECTIFS}
    fichiers["tirage/MANIFESTE.json"] = json_octets({
        "protocole": "PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2",
        "graine": GRAINE,
        "rang": "SHA-256(graine ‖ id), concaténation sans séparateur, UTF-8 ; premiers par rang dans chaque strate",
        "identifiants_opaques": "rb-NNN dans l'ordre de SHA-256(graine ‖ « %s » ‖ id)" % ORDRE_OPAQUE,
        "prorata_fr": "plus forts restes ; restes égaux départagés dans l'ordre %s" % ", ".join(TYPES),
        "entrees": entrees_comp + entrees_reel,
        "comptes_par_strate": comptes,
        "comptes_par_langue": {lg: {"tires": sum(d["langue"] == lg for d in tires),
                                    "pilote": sum(d["langue"] == lg for d in pilote)} for lg in ("fr", "en")},
        "total_tires": len(tires),
        "pilote": [{"id_texte": rb[d["id"]], "id": d["id"], "strate": d["strate"]} for d in pilote],
        "ajustements_pilote": ajustements,
        "titres_avec_balises_html": sorted(d["rb"] for d in tires if re.search(r"</?[A-Za-z][^>]*>", d["titre"])),
        "textes_avec_titre": sum(bool(d["titre"].strip()) for d in tires),
        "sha256_sorties": {chemin: sha256(octets) for chemin, octets in sorted(fichiers.items())},
    })
    return fichiers


def main(argv=None):
    analyseur = argparse.ArgumentParser(description="Tirage R-B et feuilles d'annotation.")
    analyseur.add_argument("--p-comp", default=P_COMP)
    analyseur.add_argument("--p-reel", default=P_REEL)
    mode = analyseur.add_mutually_exclusive_group(required=True)
    mode.add_argument("--sortie")
    mode.add_argument("--verifier")
    a = analyseur.parse_args(argv)
    fichiers = construire(a.p_comp, a.p_reel)
    if a.verifier:
        differents = []
        for chemin, octets in sorted(fichiers.items()):
            complet = os.path.join(a.verifier, chemin)
            if not os.path.exists(complet):
                differents.append(chemin + " (absent)")
                continue
            with open(complet, "rb") as f:
                if f.read() != octets:
                    differents.append(chemin)
        print("\n".join("différent : " + c for c in differents) if differents
              else "identique à l'octet : %d fichiers" % len(fichiers))
        return 1 if differents else 0
    for dossier in ("tirage", "feuilles"):
        exiger(not os.path.exists(os.path.join(a.sortie, dossier)),
               "%s existe déjà : un tirage ne s'écrase pas" % os.path.join(a.sortie, dossier))
    for chemin, octets in sorted(fichiers.items()):
        complet = os.path.join(a.sortie, chemin)
        os.makedirs(os.path.dirname(complet), exist_ok=True)
        with open(complet, "wb") as f:
            f.write(octets)
    print("écrit : %d fichiers sous %s" % (len(fichiers), a.sortie))
    return 0


if __name__ == "__main__":
    sys.exit(main())
