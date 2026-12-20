"""Télécharge, page par page, les notices de l'Art Institute of Chicago (API publique) ou du Cleveland Museum of Art (Open Access API).

    python3 -I telecharger_api.py aic|cleveland DOSSIER_NEUF

Garanties : le dossier doit être neuf (absent ou vide) ; chaque réponse est écrite telle quelle (octets) dans page_NNNNN.json avec son
SHA-256 ; aucune clé d'API ; User-Agent générique ; rien d'autre que la requête de collection n'est envoyé ; une pause entre les
requêtes. Le MANIFESTE.json est écrit à la fin (date, URL de base, paramètres, licences lues DANS les réponses, empreintes, comptes).

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de moisson de ressources externes, hors moteur : Python (comme outils/moisson/*.py).
Les données téléchargées sont des données non fiables : ce script ne les interprète pas (il lit seulement la pagination et le champ `info`).
"""
import hashlib
import json
import os
import sys
import time
import urllib.parse
import urllib.request
import datetime

AGENT = "bibliographie-corpus/1.0"
PAUSE = 1.2

AIC_BASE = "https://api.artic.edu/api/v1/artworks/search"
AIC_CHAMPS = ["id", "title", "description", "short_description", "date_display", "place_of_origin", "artwork_type_title",
              "department_title", "classification_titles", "subject_titles", "style_title", "medium_display",
              "is_public_domain", "main_reference_number", "api_link", "updated_at"]
CLE_BASE = "https://openaccess-api.clevelandart.org/api/artworks/"
CLE_CHAMPS = ["id", "accession_number", "share_license_status", "title", "creation_date", "culture", "technique", "department",
              "collection", "type", "description", "did_you_know", "url", "copyright", "creditline", "updated_at"]


def get(url):
    req = urllib.request.Request(url, headers={"User-Agent": AGENT, "Accept": "application/json"})
    for essai in range(4):
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                return r.read(), r.status
        except Exception as e:  # noqa: BLE001 : on réessaie, puis on échoue bruyamment
            print("erreur", essai, url, repr(e)[:200], file=sys.stderr)
            time.sleep(5 * (essai + 1))
    raise SystemExit("échec définitif : " + url)


def main(source, dossier):
    if os.path.exists(dossier) and os.listdir(dossier):
        raise SystemExit("le dossier doit être neuf : " + dossier)
    os.makedirs(dossier, exist_ok=True)
    debut = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    pages, licences, total, total_initial = [], set(), None, None
    if source == "aic":
        # l'API de recherche refuse (403) de paginer au-delà de 1000 résultats : on balaie par identifiants croissants (id > dernier id lu)
        taille, params = 100, [("query[bool][must][0][exists][field]", "description"), ("sort[id]", "asc"), ("fields", ",".join(AIC_CHAMPS))]
        base = AIC_BASE
    elif source == "cleveland":
        taille, params = 1000, [("cc0", "1"), ("fields", ",".join(CLE_CHAMPS))]
        base = CLE_BASE
    else:
        raise SystemExit("source inconnue")
    n = 0
    dernier = 0
    while True:
        if source == "aic":
            q = params + [("query[bool][must][1][range][id][gt]", str(dernier)), ("limit", str(taille)), ("page", "1")]
        else:
            q = params + [("limit", str(taille)), ("skip", str(n * taille))]
        url = base + "?" + urllib.parse.urlencode(q, safe="[],")
        corps, statut = get(url)
        nom = "page_%05d.json" % n
        with open(os.path.join(dossier, nom), "wb") as f:
            f.write(corps)
        d = json.loads(corps.decode("utf-8"))
        data = d.get("data", [])
        if source == "aic":
            total = d["pagination"]["total"]
            lic = d.get("info", {}).get("license_text")
            if lic:
                licences.add(lic)
            fini = len(data) < taille
            if data:
                dernier = max(x["id"] for x in data)
            if n == 0:
                total_initial = total
        else:
            total = d["info"]["total"]
            fini = len(data) == 0 or (n + 1) * taille >= total
        pages.append({"fichier": nom, "url": url, "http": statut, "octets": len(corps), "sha256": hashlib.sha256(corps).hexdigest(),
                      "notices": len(data)})
        n += 1
        if fini:
            break
        time.sleep(PAUSE)
    fin = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    m = {"source": source, "base": base, "parametres": params, "taille_page": taille, "debut": debut, "fin": fin,
         "total_annonce": (total_initial if source == "aic" else total), "notices_lues": sum(p["notices"] for p in pages), "pages": pages,
         "licence_lue_dans_les_reponses": sorted(licences) if source == "aic" else
         "champ share_license_status de chaque notice (filtre cc0=1) ; voir MANIFESTE_LICENCE.md",
         "user_agent": AGENT, "cle_api": None}
    with open(os.path.join(dossier, "MANIFESTE.json"), "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False, indent=1)
    print(json.dumps({k: m[k] for k in ("source", "total_annonce", "notices_lues")}))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
