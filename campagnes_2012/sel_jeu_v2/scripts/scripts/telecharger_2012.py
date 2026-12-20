"""Télécharge une ressource de descriptions visuelles (complément du 20/12/2026) dans un dossier neuf, avec manifeste.

    python3 -I telecharger_2012.py aic_dump|smithsonian|palissy|merimee DOSSIER_NEUF

Garanties : dossier neuf (absent ou vide) ; octets écrits tels quels ; SHA-256, taille, en-têtes HTTP utiles (Last-Modified, ETag), date ; aucune
clé d'API, aucun compte, User-Agent générique, rien d'autre que l'URL de la ressource n'est envoyé ; les données téléchargées ne sont pas interprétées ici.
Les licences ne sont PAS déduites ici : elles sont lues à la source par une étape à part (champ licence_lue du MANIFESTE, écrit par ecrire_manifestes_2012.py).
Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : moisson de ressources externes, hors moteur.
"""
import datetime
import hashlib
import json
import os
import sys
import time
import urllib.request

AGENT = "bibliographie-corpus/1.0"
S3_SI = "https://smithsonian-open-access.s3-us-west-2.amazonaws.com/metadata/edan"
SI_UNITES = {"chndm": 16, "nmafa": 16, "hac": 16, "acm": 16, "nmaahc": 16}  # unité -> nombre de fragments (00, 01, ... par préfixe de hachage)
CIBLES = {
    "aic_dump": [("https://artic-api-data.s3.amazonaws.com/artic-api-data.tar.bz2", "artic-api-data.tar.bz2")],
    "palissy": [("https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/palissy.csv", "palissy.csv")],
    "merimee": [("https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/merimee.csv", "merimee.csv")],
    "smithsonian": [("%s/%s/%02x.txt" % (S3_SI, u, k), "%s_%02x.txt" % (u, k)) for u, n in SI_UNITES.items() for k in range(n)],
}


def telecharger(url, chemin):
    req = urllib.request.Request(url, headers={"User-Agent": AGENT})
    for essai in range(4):
        try:
            h = hashlib.sha256()
            n = 0
            with urllib.request.urlopen(req, timeout=300) as r, open(chemin, "wb") as f:
                ent = {k: r.headers.get(k) for k in ("Last-Modified", "ETag", "Content-Length", "Content-Type")}
                while True:
                    b = r.read(1 << 20)
                    if not b:
                        break
                    f.write(b)
                    h.update(b)
                    n += len(b)
                statut = r.status
            return {"http": statut, "octets": n, "sha256": h.hexdigest(), "entetes": ent}
        except Exception as e:  # noqa: BLE001 : on réessaie puis on échoue bruyamment
            print("erreur", essai, url, repr(e)[:200], file=sys.stderr)
            time.sleep(5 * (essai + 1))
    raise SystemExit("échec définitif : " + url)


def main(source, dossier):
    if source not in CIBLES:
        raise SystemExit("source inconnue")
    if os.path.exists(dossier) and os.listdir(dossier):
        raise SystemExit("le dossier doit être neuf : " + dossier)
    os.makedirs(dossier, exist_ok=True)
    debut = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    fichiers = []
    for url, nom in CIBLES[source]:
        t0 = time.time()
        info = telecharger(url, os.path.join(dossier, nom))
        info.update({"url": url, "fichier": nom, "secondes": round(time.time() - t0, 1)})
        fichiers.append(info)
        print(nom, info["octets"], info["sha256"][:12], flush=True)
        time.sleep(0.5)
    fin = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    m = {"source": source, "debut": debut, "fin": fin, "user_agent": AGENT, "cle_api": None, "compte": None, "fichiers": fichiers,
         "licence_lue": "à renseigner par ecrire_manifestes_2012.py (lecture à la source, avec URL et date de consultation)"}
    with open(os.path.join(dossier, "MANIFESTE.json"), "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
