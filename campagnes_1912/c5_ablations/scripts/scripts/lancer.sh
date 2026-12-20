#!/bin/bash
# Refait tout l'échantillon de la campagne c5 du 19/12 : population, tirage, ancêtres, feuilles, vérification, SHA256SUMS.
# usage : lancer.sh [SORTIE_RACINE]   (défaut : le dossier c5_ablations ; echantillon/ et feuilles/ sont écrits sous SORTIE_RACINE)
# Variables : ETATS (défaut c5_ablations/etats), D14 (baseline du 14/12), SOCLE (socle/ de l'état E0, commit 6c9eadb ; arbre.pl identique à celui de E7).
# Aucun K n'est chargé ; aucun moteur n'est lancé. Écrit seulement sous SORTIE_RACINE.
# Tirage en deux phases : 02_tirage.py (phase 1 du § 4.3 ; complément du 20/12 par sous-cellule de filtres A-pref / A-lex dans les cellules commun, écart de mise en œuvre consigné au manifeste).
# Entrées supplémentaires de 00_population.py : ETATS/E7_pref/filtre_a_pref.jsonl et ETATS/E7_lex/filtre_a_lex.jsonl.
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
S=$(cd "$(dirname "$0")" && pwd)
C5=$(dirname "$S")
OUT=${1:-$C5}
ETATS=${ETATS:-$C5/etats}
D14=${D14:-/home/user/donnees/campagnes_1912/sources_1412/bancs_phase1/v3/precision_codage_libre}
SOCLE=${SOCLE:-/home/user/wt/E0/oedipamaas/socle}
mkdir -p "$OUT/echantillon" "$OUT/feuilles"
E=$OUT/echantillon
rm -f "$E"/{population.jsonl,population_effectifs.json,volumes.json,controle_signatures.json,tirage.json,reemplois.json,notations_tirees.txt,parents.tsv,cle.json,manifeste.json,verification.json,SHA256SUMS} \
      "$OUT"/feuilles/{fr,en}.{json,md}
python3 -I "$S/00_population.py" "$ETATS" "$E" > /dev/null
python3 -I "$S/02_tirage.py" "$E/population.jsonl" "$E" "$D14" > /dev/null
( ulimit -v 7300000; swipl -q --stack-limit=3g "$S/03_arbre_parents.pl" "$ETATS/E7/base" "$E/notations_tirees.txt" "$E/parents.tsv" "$SOCLE" )
python3 -I "$S/04_feuilles.py" "$OUT" "$ETATS" "$D14" "$SOCLE" > /dev/null
python3 -I "$S/05_verifier.py" "$OUT" "$D14" "$ETATS" > /dev/null
# SHA256SUMS : produits (echantillon/, feuilles/) et scripts (chemins relatifs, ordre C)
( cd "$OUT" && find echantillon feuilles -type f ! -name SHA256SUMS | LC_ALL=C sort | xargs sha256sum > echantillon/SHA256SUMS )
( cd "$C5" && ls scripts/*.py scripts/*.pl scripts/lancer.sh | LC_ALL=C sort | xargs sha256sum >> "$E/SHA256SUMS" )
echo "ok : $E/SHA256SUMS"
