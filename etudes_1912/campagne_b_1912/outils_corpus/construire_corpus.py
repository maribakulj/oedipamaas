"""Constitue l'échantillon reproductible de descriptions réelles d'œuvres (campagne B, 19/12/2026), FR et EN.

Usage :
  python3 -I construire_corpus.py --joconde DOSSIER_JOCONDE --cleveland DOSSIER_CMA --aic DOSSIER_AIC --sortie DOSSIER_SORTIE
         [--exclure FICHIER_IDS]...     un identifiant par ligne (ids déjà passés dans des mesures, quand ils sont connus)

Entrées : les trois dossiers de ressources bruts (recolte_cleveland.py, recolte_aic.py ; Joconde = joconde.csv téléchargé tel quel).
Sorties : textes_fr.jsonl, textes_en.jsonl, exclusion_qualification.txt, intermediaires/tirage.json (comptes détaillés).
Le manifeste est écrit par manifeste.py (qui relit ces sorties).

Population : œuvres figuratives indexables en Iconclass ; Joconde : champ Domaine contenant peinture, dessin, estampe,
sculpture, arts graphiques, arts décoratifs, céramique, beaux-arts, textile, art contemporain, vitrail (le Domaine sert au
filtrage seulement, il n'entre jamais dans le texte) ; Cleveland et AIC : types listés ci-dessous.
Texte = titre + description (+ précisions sur le sujet pour Joconde), champs verbatim, séparés par un saut de ligne.
Exclus du texte : Sujet_Represente (Garnier), Domaine, Genre, Onomastique, Source_de_la_representation, tout code.
AUCUN filtre sur la présence de noms propres. Seuls filtres : population (ci-dessus), titre non vide, description ou
précisions non vide (une notice réduite au titre n'est pas une description), texte non dupliqué.

Strates de longueur (comme outils/ressources/corpus.py) : « longue » = description d'au moins 15 mots, « courte » =
description plus brève, ou absente avec précisions sur le sujet (Joconde). Cibles : 60 % longues, 40 % courtes.
Plafonds : Joconde 60 notices par musée (clé Code_Museofile, à défaut nom+ville) ; EN 1 000 par institution.
Graine : 20261219 (random.Random avec une chaîne ; un tirage indépendant par langue).
Exclusion de non-recouvrement avec les mesures passées de Joconde : on n'écarte que les notices dont
sha256(Reference)[:8] < 0,03 × 2^32 (le « tirage3 » de 3 %, dont joconde.py tire aussi tirage.jsonl à 0,5 %), c'est-à-dire
que les listes d'identifiants entree.jsonl, entree_desc.jsonl, tirage.jsonl et le corpus de mesure_ressources_lexicales,
absentes de cette machine, sont écartées par construction, pas par liste.
"""
import argparse
import csv
import hashlib
import json
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import GRAINE, a_balisage, lire_jsonl, sans_balises  # noqa: E402

CIBLE = 2000
PART_LONGUE = 0.6
SEUIL_MOTS = 15
PLAFOND_MUSEE = 60
PLAFOND_INSTITUTION_EN = 1000
BUCKET_TIRAGE3 = int(0.03 * 2 ** 32)

DOMAINES_JOCONDE = {"peinture", "dessin", "estampe", "sculpture", "arts graphiques", "arts décoratifs", "céramique",
                    "beaux-arts", "textile", "art contemporain", "vitrail"}
TYPES_CLEVELAND = {"Painting", "Drawing", "Print", "Sculpture", "Portrait Miniature", "Ceramic", "Textile", "Tapestry", "Embroidery",
                   "Metalwork", "Silver", "Glass", "Enamel", "Lacquer", "Ivory", "Furniture and woodwork", "Manuscript",
                   "Mosaic", "Woodblock", "Relief"}
TYPES_AIC = {"Painting", "Drawing and Watercolor", "Print", "Sculpture", "Architectural Drawing", "Textile", "Vessel",
             "Ceramics", "Glass", "Metalwork", "Decorative Arts", "Furniture", "Miniature Painting"}


def nmots(s):
    return len(s.split())


def composer(titre, description, precisions):
    parts = [p.strip() for p in (titre, description, precisions) if p and p.strip()]
    return "\n".join(parts)


def strate(description):
    return "longue" if nmots(description) >= SEUIL_MOTS else "courte"


def candidats_joconde(dossier):
    csv.field_size_limit(10 ** 8)
    chemin = os.path.join(dossier, "joconde.csv")
    out, comptes = [], {"lignes": 0, "hors_population": 0, "sans_titre": 0, "titre_seul": 0, "dans_tirage3_ecartes": 0}
    with open(chemin, encoding="utf-8", errors="replace", newline="") as f:
        for d in csv.DictReader(f, delimiter="|"):
            comptes["lignes"] += 1
            doms = {x.strip() for x in (d.get("Domaine") or "").split(";")}
            if not doms & DOMAINES_JOCONDE:
                comptes["hors_population"] += 1
                continue
            titre = (d.get("Titre") or "").strip()
            desc = (d.get("Description") or "").strip()
            prec = (d.get("Precisions_sujets_representes") or "").strip()
            if not titre:
                comptes["sans_titre"] += 1
                continue
            if not (desc or prec):
                comptes["titre_seul"] += 1
                continue
            ref = (d.get("Reference") or "").strip()
            if int(hashlib.sha256(ref.encode()).hexdigest()[:8], 16) < BUCKET_TIRAGE3:
                comptes["dans_tirage3_ecartes"] += 1
                continue
            nom = (d.get("Nom_officiel_musee") or "").strip()
            ville = (d.get("Ville") or "").strip()
            cle = (d.get("Code_Museofile") or "").strip() or f"{nom}|{ville}"
            out.append({"id": f"joconde:{ref}", "source": "joconde", "institution": nom + (f" ({ville})" if ville else ""),
                        "cle_institution": cle, "langue": "fr", "titre": titre, "description": desc, "precisions": prec,
                        "url": f"https://www.pop.culture.gouv.fr/notice/joconde/{ref}", "licence": "Licence Ouverte v2.0 (Etalab)",
                        "balisage_retire": False, "strate": strate(desc), "domaine_filtrage": "; ".join(sorted(doms & DOMAINES_JOCONDE))})
    comptes["candidats"] = len(out)
    return out, comptes


def candidats_cma(dossier):
    out, c = [], {"enregistrements": 0, "hors_population": 0, "sans_titre": 0, "sans_description": 0, "types_hors_population": {}}
    for x in lire_jsonl(os.path.join(dossier, "artworks.jsonl")):
        c["enregistrements"] += 1
        typ = x.get("type") or ""
        if typ not in TYPES_CLEVELAND:
            c["hors_population"] += 1
            c["types_hors_population"][typ] = c["types_hors_population"].get(typ, 0) + 1
            continue
        brut = x.get("description") or ""
        desc = sans_balises(brut)
        titre = sans_balises(x.get("title") or "")
        if not titre:
            c["sans_titre"] += 1
            continue
        if not desc:
            c["sans_description"] += 1
            continue
        out.append({"id": f"cma:{x['id']}", "source": "cleveland", "institution": "Cleveland Museum of Art", "cle_institution": "cma",
                    "langue": "en", "titre": titre, "description": desc, "precisions": "", "url": x.get("url") or f"https://clevelandart.org/art/{x.get('accession_number')}",
                    "licence": "CC0 1.0", "balisage_retire": a_balisage(brut), "strate": strate(desc), "domaine_filtrage": typ,
                    "share_license_status": x.get("share_license_status")})
    c["candidats"] = len(out)
    return out, c


def candidats_aic(dossier):
    out, c = [], {"enregistrements": 0, "hors_population": 0, "sans_titre": 0, "sans_description": 0, "types_hors_population": {}}
    for x in lire_jsonl(os.path.join(dossier, "artworks.jsonl")):
        c["enregistrements"] += 1
        typ = x.get("artwork_type_title") or ""
        if typ not in TYPES_AIC:
            c["hors_population"] += 1
            c["types_hors_population"][typ] = c["types_hors_population"].get(typ, 0) + 1
            continue
        brut = x.get("description") or ""
        desc = sans_balises(brut)
        titre = sans_balises(x.get("title") or "")
        if not titre:
            c["sans_titre"] += 1
            continue
        if not desc:
            c["sans_description"] += 1
            continue
        out.append({"id": f"aic:{x['id']}", "source": "aic", "institution": "Art Institute of Chicago", "cle_institution": "aic",
                    "langue": "en", "titre": titre, "description": desc, "precisions": "",
                    "url": f"https://www.artic.edu/artworks/{x['id']}", "licence": "CC BY 4.0 (description) ; CC0 1.0 (titre)",
                    "balisage_retire": a_balisage(brut), "strate": strate(desc), "domaine_filtrage": typ})
    c["candidats"] = len(out)
    return out, c


def tirer(candidats, langue, exclus, plafond, cible, rnd_graine, par_institution_cible=None):
    """Tirage seedé : les deux strates (60/40) ; plafond par clé d'institution ; dédoublonnage des textes identiques.

    par_institution_cible : si donné (EN), la cible de chaque institution est cible/ n_institutions et les deux strates sont
    tirées dans chaque institution ; le manque d'une strate est comblé par l'autre (compté dans le manifeste)."""
    rnd = random.Random(f"{GRAINE}:{rnd_graine}")
    pool = [c for c in candidats if c["id"] not in exclus]
    for c in pool:
        c["texte"] = composer(c["titre"], c["description"], c["precisions"])
    groupes = {}
    for c in pool:
        groupes.setdefault(par_institution_cible and c["cle_institution"] or "_", []).append(c)
    choix, textes_vus, journal = [], set(), {"manque_comble": {}, "doublons_ecartes": 0}
    par_inst = {}

    def prendre(liste, n, cle_groupe):
        ordre = sorted(liste, key=lambda c: c["id"])
        rnd.shuffle(ordre)
        pris = 0
        for c in ordre:
            if pris >= n:
                break
            if par_inst.get(c["cle_institution"], 0) >= plafond:
                continue
            if c["texte"] in textes_vus:
                journal["doublons_ecartes"] += 1
                continue
            textes_vus.add(c["texte"])
            par_inst[c["cle_institution"]] = par_inst.get(c["cle_institution"], 0) + 1
            choix.append(c)
            pris += 1
        return pris

    for g in sorted(groupes):
        cible_g = cible // len(groupes) if par_institution_cible else cible
        n_long = round(cible_g * PART_LONGUE)
        n_court = cible_g - n_long
        longs = [c for c in groupes[g] if c["strate"] == "longue"]
        courts = [c for c in groupes[g] if c["strate"] == "courte"]
        p_l = prendre(longs, n_long, g)
        p_c = prendre(courts, n_court, g)
        # manque d'une strate comblé par l'autre (avec le plafond), tracé
        if p_c < n_court:
            pris_ids = {c["id"] for c in choix}
            reste = [c for c in longs if c["id"] not in pris_ids]
            sup = prendre(reste, n_court - p_c, g)
            journal["manque_comble"][f"{g}:courte->longue"] = sup
        if p_l < n_long:
            pris_ids = {c["id"] for c in choix}
            reste = [c for c in courts if c["id"] not in pris_ids]
            sup = prendre(reste, n_long - p_l, g)
            journal["manque_comble"][f"{g}:longue->courte"] = sup
    choix.sort(key=lambda c: c["id"])
    journal["pool_apres_exclusion"] = len(pool)
    journal["pool_par_strate"] = {s: sum(1 for c in pool if c["strate"] == s) for s in ("longue", "courte")}
    return choix, journal


def ecrire(chemin, docs):
    champs = ["id", "source", "institution", "langue", "texte", "url", "licence", "titre", "description", "precisions",
              "strate", "domaine_filtrage", "balisage_retire", "cle_institution"]
    with open(chemin, "w", encoding="utf-8") as f:
        for d in docs:
            o = {k: d[k] for k in champs}
            if "share_license_status" in d:
                o["share_license_status"] = d["share_license_status"]
            f.write(json.dumps(o, ensure_ascii=False, sort_keys=False) + "\n")


def main():
    a = argparse.ArgumentParser()
    a.add_argument("--joconde", required=True)
    a.add_argument("--cleveland", required=True)
    a.add_argument("--aic", required=True)
    a.add_argument("--sortie", required=True)
    a.add_argument("--exclure", action="append", default=[])
    x = a.parse_args()
    os.makedirs(os.path.join(x.sortie, "intermediaires"), exist_ok=True)
    exclus = set()
    for f in x.exclure:
        exclus |= {l.strip() for l in open(f, encoding="utf-8") if l.strip()}
    cj, comptes_j = candidats_joconde(x.joconde)
    cc, comptes_c = candidats_cma(x.cleveland)
    ca, comptes_a = candidats_aic(x.aic)
    fr, jr = tirer(cj, "fr", exclus, PLAFOND_MUSEE, CIBLE, "fr")
    en, je = tirer(cc + ca, "en", exclus, PLAFOND_INSTITUTION_EN, CIBLE, "en", par_institution_cible=True)
    ecrire(os.path.join(x.sortie, "textes_fr.jsonl"), fr)
    ecrire(os.path.join(x.sortie, "textes_en.jsonl"), en)
    with open(os.path.join(x.sortie, "exclusion_qualification.txt"), "w", encoding="utf-8") as f:
        for i in sorted(d["id"] for d in fr + en):
            f.write(i + "\n")
    compte = {"fr": {"n": len(fr), "musees": len({d["cle_institution"] for d in fr}),
                     "par_strate": {s: sum(1 for d in fr if d["strate"] == s) for s in ("longue", "courte")}},
              "en": {"n": len(en), "par_institution": {i: sum(1 for d in en if d["institution"] == i) for i in sorted({d["institution"] for d in en})},
                     "par_strate": {s: sum(1 for d in en if d["strate"] == s) for s in ("longue", "courte")}}}
    detail = {"graine": GRAINE, "cible": CIBLE, "part_longue": PART_LONGUE, "seuil_mots": SEUIL_MOTS, "plafond_musee_fr": PLAFOND_MUSEE,
              "plafond_institution_en": PLAFOND_INSTITUTION_EN, "bucket_tirage3": BUCKET_TIRAGE3, "ids_exclus_fournis": len(exclus),
              "joconde": comptes_j, "cleveland": comptes_c, "aic": comptes_a, "tirage_fr": jr, "tirage_en": je, "resultat": compte,
              "par_musee_fr": sorted(({k: sum(1 for d in fr if d["cle_institution"] == k) for k in {d["cle_institution"] for d in fr}}).items(),
                                     key=lambda kv: (-kv[1], kv[0]))[:15]}
    json.dump(detail, open(os.path.join(x.sortie, "intermediaires", "tirage.json"), "w"), indent=1, ensure_ascii=False)
    print(json.dumps(compte, indent=1, ensure_ascii=False))


if __name__ == "__main__":
    main()
