#!/bin/bash
# usage: wdq.sh fichier_requete.rq fichier_sortie.json
curl -s -m 120 -G "https://query.wikidata.org/sparql" -H "User-Agent: generic-research-client/1.0" -H "Accept: application/sparql-results+json" --data-urlencode "query@$1" -o "$2" -w "%{http_code} %{size_download}\n"
