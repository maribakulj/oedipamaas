"""Récolte brute de l'Art Institute of Chicago, API publique : les œuvres qui ont un champ `description`
(description sous CC BY 4.0 ; le reste CC0). Une ressource = un dossier neuf.

Usage : python3 -I recolte_aic.py DOSSIER_NEUF
Requêtes : GET https://api.artic.edu/api/v1/artworks/search?params=<JSON>&fields=<CHAMPS>&limit=100&page=P
           avec JSON = {"query": {"bool": {"filter": [{"exists": {"field": "description"}},
                        {"term": {"artwork_type_title.keyword": TYPE}}, {"range": {"id": {"gte": A, "lt": B}}}]}},
                        "sort": [{"id": "asc"}]}.
           L'API refuse (403) toute page au-delà de 10 pages de 100 résultats : pour chaque type, l'intervalle des
           identifiants est bissecté jusqu'à ce que chaque fenêtre compte au plus 1 000 résultats.
Sortie : DOSSIER/artworks.jsonl (trié par id), DOSSIER/requetes.txt, DOSSIER/MANIFESTE.json
"""
import json
import os
import sys
import urllib.parse

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun import maintenant, obtenir_json, ecrire_jsonl, sha256_fichier  # noqa: E402

BASE = "https://api.artic.edu/api/v1/artworks/search"
CHAMPS = "id,title,description,artwork_type_title,department_title,date_display,is_public_domain,copyright_notice,api_link,main_reference_number"


def types():
    q = json.dumps({"query": {"exists": {"field": "description"}}, "aggs": {"t": {"terms": {"field": "artwork_type_title.keyword", "size": 200}}}, "size": 0})
    url = BASE + "?params=" + urllib.parse.quote(q)
    d, _ = obtenir_json(url, pause=1.1)
    return url, [(b["key"], b["doc_count"]) for b in d["aggregations"]["t"]["buckets"]], d["aggregations"]["t"].get("sum_other_doc_count", 0)


MAX_FENETRE = 1000
ID_MAX = 1 << 20


def requete(typ, a, b):
    return {"query": {"bool": {"filter": [{"exists": {"field": "description"}},
                                          {"term": {"artwork_type_title.keyword": typ}},
                                          {"range": {"id": {"gte": a, "lt": b}}}]}},
            "sort": [{"id": "asc"}]}


def url_de(q, limit, page):
    return f"{BASE}?params={urllib.parse.quote(json.dumps(q))}&fields={CHAMPS}&limit={limit}&page={page}"


def fenetres(typ, a, b, requetes):
    """Intervalles [a, b) d'identifiants dont le nombre de résultats est <= MAX_FENETRE (bissection)."""
    url = url_de(requete(typ, a, b), 1, 1)
    requetes.append(url)
    d, _ = obtenir_json(url, pause=1.1)
    n = d["pagination"]["total"]
    if n == 0:
        return []
    if n <= MAX_FENETRE or b - a <= 1:
        return [(a, b, n)]
    m = (a + b) // 2
    return fenetres(typ, a, m, requetes) + fenetres(typ, m, b, requetes)


def main(dossier):
    os.makedirs(dossier)
    debut = maintenant()
    url0, tps, autres = types()
    assert autres == 0, "types non listés"
    requetes, recs = [url0], {}
    for typ, n in tps:
        for a, b, nn in fenetres(typ, 0, ID_MAX, requetes):
            page = 1
            while True:
                url = url_de(requete(typ, a, b), 100, page)
                requetes.append(url)
                d, _ = obtenir_json(url, pause=1.1)
                for x in d["data"]:
                    recs[x["id"]] = x
                if page >= d["pagination"]["total_pages"] or not d["data"]:
                    break
                page += 1
        print(f"  aic : {typ} ({n}) -> {len(recs)} cumulés", file=sys.stderr)
    p = os.path.join(dossier, "artworks.jsonl")
    ecrire_jsonl(p, [recs[k] for k in sorted(recs)])
    open(os.path.join(dossier, "requetes.txt"), "w").write("\n".join(requetes) + "\n")
    m = {"source": BASE, "date_debut": debut, "date_fin": maintenant(), "types": dict(tps), "attendu": sum(n for _, n in tps),
         "enregistrements": len(recs), "champs": CHAMPS, "sha256_artworks.jsonl": sha256_fichier(p),
         "licence": "description : CC BY 4.0 ; reste : CC0 (énoncé dans la réponse de l'API, champ info.license_text)"}
    json.dump(m, open(os.path.join(dossier, "MANIFESTE.json"), "w"), indent=1, ensure_ascii=False)
    print(json.dumps(m, ensure_ascii=False))


if __name__ == "__main__":
    main(sys.argv[1])
