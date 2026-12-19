"""Écrit corpus/manifeste.json : sources, licences vérifiées (URL, date), requêtes, graine, effectifs, empreintes SHA-256.

Usage : python3 -I manifeste.py --joconde DOSSIER --cleveland DOSSIER --aic DOSSIER --sortie DOSSIER_CORPUS
"""
import argparse
import collections
import json
import os
import platform
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import maintenant, sha256_fichier, lire_jsonl  # noqa: E402

ICI = os.path.dirname(os.path.abspath(__file__))


def main():
    a = argparse.ArgumentParser()
    for k in ("joconde", "cleveland", "aic", "sortie"):
        a.add_argument("--" + k, required=True)
    x = a.parse_args()
    tir = json.load(open(os.path.join(x.sortie, "intermediaires", "tirage.json"), encoding="utf-8"))
    lic = json.load(open(os.path.join(ICI, "licences_verifiees.json"), encoding="utf-8"))
    ressources = {}
    for nom, d in (("joconde", x.joconde), ("cleveland", x.cleveland), ("aic", x.aic)):
        r = {"dossier": d}
        mf = os.path.join(d, "MANIFESTE.json")
        if os.path.exists(mf):
            r["manifeste_ressource"] = json.load(open(mf, encoding="utf-8"))
        ressources[nom] = r
    ressources["joconde"]["fichier"] = "joconde.csv"
    ressources["joconde"]["sha256"] = sha256_fichier(os.path.join(x.joconde, "joconde.csv"))
    ressources["joconde"]["url"] = "https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv"
    ressources["joconde"]["entetes_http"] = open(os.path.join(x.joconde, "entetes_http.txt"), encoding="utf-8").read()
    sortie = {}
    for langue in ("fr", "en"):
        p = os.path.join(x.sortie, f"textes_{langue}.jsonl")
        docs = list(lire_jsonl(p))
        sortie[f"textes_{langue}.jsonl"] = {
            "sha256": sha256_fichier(p), "documents": len(docs),
            "mots": sum(len(d["texte"].split()) for d in docs),
            "par_source": dict(collections.Counter(d["source"] for d in docs)),
            "par_strate": dict(collections.Counter(d["strate"] for d in docs)),
            "par_source_et_strate": {f"{s}/{t}": n for (s, t), n in sorted(collections.Counter((d["source"], d["strate"]) for d in docs).items())},
            "institutions": len({d["cle_institution"] for d in docs}),
            "max_par_institution": max(collections.Counter(d["cle_institution"] for d in docs).values())}
    pe = os.path.join(x.sortie, "exclusion_qualification.txt")
    sortie["exclusion_qualification.txt"] = {"sha256": sha256_fichier(pe), "identifiants": sum(1 for _ in open(pe, encoding="utf-8"))}
    sortie["intermediaires/tirage.json"] = {"sha256": sha256_fichier(os.path.join(x.sortie, "intermediaires", "tirage.json"))}
    scripts = {f: sha256_fichier(os.path.join(ICI, f)) for f in sorted(os.listdir(ICI)) if f.endswith((".py", ".json", ".sh"))}
    m = {
        "objet": "échantillon de descriptions réelles d'œuvres (titre + description), FR et EN, pour recalculer la fréquence des noms propres (campagne B)",
        "date_construction": maintenant(),
        "python": sys.version.split()[0], "plateforme": platform.platform(),
        "graine": tir["graine"],
        "tirage": {k: tir[k] for k in ("cible", "part_longue", "seuil_mots", "plafond_musee_fr", "plafond_institution_en", "bucket_tirage3", "ids_exclus_fournis")},
        "comptes_filtrage": {"joconde": tir["joconde"], "cleveland": tir["cleveland"], "aic": tir["aic"]},
        "journal_tirage": {"fr": tir["tirage_fr"], "en": tir["tirage_en"]},
        "resultat": tir["resultat"],
        "ressources_brutes": ressources,
        "licences_verifiees": lic,
        "requetes": {
            "joconde": "GET " + ressources["joconde"]["url"] + " (fichier complet, flux ; en-têtes HTTP conservés ci-dessus)",
            "cleveland": "voir requetes.txt de la ressource : " + os.path.join(x.cleveland, "requetes.txt"),
            "aic": "voir requetes.txt de la ressource : " + os.path.join(x.aic, "requetes.txt")},
        "sorties": sortie,
        "scripts_sha256": scripts,
        "regeneration": "recolte_cleveland.py et recolte_aic.py (dossiers neufs) ; joconde.csv par curl sur l'URL ; puis construire_corpus.py et manifeste.py "
                        "(voir commandes.sh). Le contenu des API et de Joconde évolue : à jour différente, les empreintes diffèrent ; les empreintes "
                        "de ressources brutes ci-dessus identifient l'état exact utilisé.",
        "exclusions": {
            "joconde": "notices dont sha256(Reference)[:8] < 0,03 × 2^32 écartées (tirage3 de 3 % qui contient tirage.jsonl à 0,5 % et le corpus de mesure_ressources_lexicales) ; "
                       "les fichiers entree.jsonl, entree_desc.jsonl, tirage.jsonl ne sont pas sur cette machine : exclusion par construction, non vérifiée sur les identifiants",
            "cleveland_aic": "aucune liste d'identifiants déjà employés n'est disponible (les textes de bancs V2 et banc-refonte, 41 Cleveland, 27 Chicago, ne sont pas listés par identifiant dans les fichiers lus) ; "
                             "l'option --exclure de construire_corpus.py permet d'en fournir une"},
        "usage_reserve_qualification": "exclusion_qualification.txt : identifiants source de tout l'échantillon ; les jeux de qualification futurs ne doivent pas les tirer"}
    json.dump(m, open(os.path.join(x.sortie, "manifeste.json"), "w"), indent=1, ensure_ascii=False)
    print("manifeste.json écrit")


if __name__ == "__main__":
    main()
