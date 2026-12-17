#!/bin/sh
# Rejoue toute la chaîne de la campagne B (sélection des clés). Usage : lancer.sh DOSSIER_SORTIE
# Entrées : base locale (requetes_index.pl, iconclass.pl) et sorties du moteur du 17/12 (brut_dev_v3_avec_crochet.json), hors jeu scellé.
# Aucun fichier d'entrée n'est modifié. Python en mode isolé (-I).
set -eu
ICI="$(cd "$(dirname "$0")" && pwd)"; S="$(dirname "$ICI")"; OUT="$1"; mkdir -p "$OUT"
BASE=/home/user/donnees/base
BRUT=/home/user/donnees/mesures/f26_f2_1712/brut/brut_dev_v3_avec_crochet.json
python3 -I "$ICI/extraire_nom_cles.py" "$BASE/requetes_index.pl" "$OUT/nom_cles.tsv"
python3 -I "$ICI/frequences_banc.py" "$BRUT" - "$OUT/freq_dev.tsv"
python3 -I "$ICI/agreger_cles.py" "$OUT/nom_cles.tsv" "$OUT/freq_dev.tsv" "$BRUT" "$OUT/agreg.tsv"
python3 -I "$ICI/selectionner_cles.py" "$OUT/agreg.tsv" "$OUT/nom_cles.tsv" "$S/entrees_manuelles/typologie_cles.tsv" "$BASE/iconclass.pl" "$OUT/cles_prioritaires.tsv" "$OUT/ecartees.tsv" "$OUT/couverture.txt"
python3 -I "$ICI/candidats_iconclass.py" "$OUT/cles_prioritaires.tsv" "$OUT/nom_cles.tsv" "$BASE/iconclass.pl" "$OUT/candidats_iconclass.tsv"
python3 -I "$ICI/exemples_banc.py" "$OUT/cles_prioritaires.tsv" "$BRUT" "$OUT/exemples_banc.tsv"
python3 -I "$ICI/couverture_gloutonne.py" "$OUT/nom_cles.tsv" "$OUT/couverture_gloutonne.txt"
python3 -I "$ICI/charge.py" "$S/entrees_manuelles/familles.tsv" "$S/entrees_manuelles/hypotheses_charge.tsv" "$OUT/cles_prioritaires.tsv" "$OUT/charge.tsv"
