#!/bin/sh
# Requêtes SPARQL générales (aucune donnée du projet) sur le point d'accès public de DBnary, exécutées le 15/12/2026
# (dump français 20261201). Usage : sh requetes_sparql.sh   -> imprime les résultats CSV. Lecture seule.
E=http://kaiko.getalp.org/sparql
Q() { curl -sS -G --max-time 280 "$E" --data-urlencode "query=$1" -H "Accept: text/csv"; echo; }
P='PREFIX dbnary: <http://kaiko.getalp.org/dbnary#>'
G='GRAPH <http://kaiko.getalp.org/dbnary/fra>'
EN='<http://lexvo.org/id/iso639-3/eng>'
echo "# Q1 traductions fr->en";                 Q "$P SELECT (COUNT(?t) AS ?n) WHERE { $G { ?t dbnary:targetLanguage $EN } }"
echo "# Q2 ... avec glose";                     Q "$P SELECT (COUNT(?t) AS ?n) WHERE { $G { ?t dbnary:targetLanguage $EN ; dbnary:gloss ?g } }"
echo "# Q3 ... avec lien de sens (enhancement)"; Q "$P SELECT (COUNT(DISTINCT ?t) AS ?n) WHERE { $G { ?t dbnary:targetLanguage $EN ; dbnary:isTranslationOf ?s . FILTER(CONTAINS(STR(?s),\"__ws_\")) } }"
echo "# Q4 nombre de formes anglaises distinctes par entrée française (histogramme)"
Q "$P SELECT ?n (COUNT(?e) AS ?entrees) WHERE { SELECT ?e (COUNT(DISTINCT ?w) AS ?n) WHERE { $G { ?t dbnary:targetLanguage $EN ; dbnary:isTranslationOf ?e ; dbnary:writtenForm ?w . FILTER(!CONTAINS(STR(?e),\"__ws_\")) } } GROUP BY ?e } GROUP BY ?n ORDER BY ?n"
echo "# Q5 exemple : traductions anglaises de l'entrée nominale « pierre », glose et sens attachés"
Q "$P SELECT ?w ?txt ?s WHERE { ?t dbnary:targetLanguage $EN ; dbnary:isTranslationOf <http://kaiko.getalp.org/dbnary/fra/pierre__nom__1> ; dbnary:writtenForm ?w . OPTIONAL { ?t dbnary:gloss ?gl . ?gl <http://www.w3.org/1999/02/22-rdf-syntax-ns#value> ?txt } OPTIONAL { ?t dbnary:isTranslationOf ?s . FILTER(CONTAINS(STR(?s),\"__ws_\")) } }"
