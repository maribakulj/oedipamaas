"""Récolte brute du Cleveland Museum of Art, API d'accès ouvert (CC0). Une ressource = un dossier neuf.

Usage : python3 -I recolte_cleveland.py DOSSIER_NEUF
Requêtes : GET https://openaccess-api.clevelandart.org/api/artworks/?limit=1000&skip=N&fields=<CHAMPS>  (N = 0, 1000, …)
Sortie : DOSSIER/artworks.jsonl (un enregistrement par ligne, trié par id, champs tels que renvoyés),
         DOSSIER/requetes.txt, DOSSIER/MANIFESTE.json
Le champ `description` (cartel) remplace wall_description et digital_description depuis la v3.1.1 de l'API.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import maintenant, obtenir_json, ecrire_jsonl, sha256_fichier  # noqa: E402
import json  # noqa: E402

BASE = "https://openaccess-api.clevelandart.org/api/artworks/"
CHAMPS = "id,accession_number,title,description,type,department,collection,url,share_license_status,creation_date,culture,technique,copyright"


def main(dossier):
    os.makedirs(dossier)  # échoue si le dossier existe : toujours un dossier neuf
    debut = maintenant()
    recs, requetes, skip, total = {}, [], 0, None
    while True:
        url = f"{BASE}?limit=1000&skip={skip}&fields={CHAMPS}"
        requetes.append(url)
        d, _ = obtenir_json(url)
        total = d["info"]["total"]
        if not d["data"]:
            break
        for x in d["data"]:
            recs[x["id"]] = x
        skip += 1000
        print(f"  cleveland : {skip}/{total}, {len(recs)} enregistrements", file=sys.stderr)
        if skip >= total:
            break
    p = os.path.join(dossier, "artworks.jsonl")
    ecrire_jsonl(p, [recs[k] for k in sorted(recs)])
    open(os.path.join(dossier, "requetes.txt"), "w").write("\n".join(requetes) + "\n")
    m = {"source": BASE, "date_debut": debut, "date_fin": maintenant(), "total_annonce": total, "enregistrements": len(recs),
         "champs": CHAMPS, "sha256_artworks.jsonl": sha256_fichier(p),
         "licence": "CC0 1.0 (jeu de données, y compris le champ description) ; verifiee : voir manifeste du corpus"}
    json.dump(m, open(os.path.join(dossier, "MANIFESTE.json"), "w"), indent=1, ensure_ascii=False)
    print(json.dumps(m, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1])
