#!/bin/bash
# Rejoue toute l'étude A (fidélité sémantique de la compilation). Lecture seule sur le dépôt, la base et iconclass-data ;
# écrit sous SORTIE. Un seul processus swipl à la fois.
#   rejouer.sh DEPOT BASE DATA SORTIE
# DEPOT = /home/user/oedipamaas-mesure-wt (main à jour), BASE = /home/user/donnees/base, DATA = /home/user/donnees/iconclass-data
set -euo pipefail
DEPOT=${1:?depot}; BASE=${2:?base}; DATA=${3:?data}; OUT=${4:?sortie}
HERE=$(cd "$(dirname "$0")" && pwd)
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
mkdir -p "$OUT/csv" "$OUT/echantillon" "$OUT/divergences" "$OUT/ressources"
swipl "$HERE/01_mesure_par_notation.pl" "$DEPOT" "$BASE" "$DATA" "$OUT/par_notation.tsv" 2> "$OUT/01.stderr"
swipl "$HERE/02_agreger.pl" "$OUT/par_notation.tsv" "$OUT/csv"
swipl "$HERE/06_croisements.pl" "$OUT/par_notation.tsv" "$OUT/csv/croisements.csv"
swipl "$HERE/03_echantillon.pl" "$OUT/par_notation.tsv" "$OUT/echantillon"
swipl "$HERE/05_divergences.pl" "$OUT/par_notation.tsv" "$OUT/divergences"
swipl "$HERE/04_ressources.pl" "$DEPOT" "$BASE" "$DATA" "$OUT/par_notation.tsv" "$OUT/ressources"
swipl "$HERE/07_csv_en_md.pl" "$OUT/csv" "$OUT/tableaux.md"
