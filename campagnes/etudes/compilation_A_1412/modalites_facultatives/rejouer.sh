#!/bin/bash
# Rejoue toute l'étude (lecture seule sur /home/user/donnees/ressources/iconclass et sur la base). Usage : ./rejouer.sh [DOSSIER_RESULTATS]
set -euo pipefail
export LANG=C.UTF-8 LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
D="$(cd "$(dirname "$0")" && pwd)"
R="${1:-$D/resultats}"
INDEX=/home/user/donnees/base/requetes_index.pl
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
mkdir -p "$R"
echo "index source : $(sha256sum "$INDEX")"
swipl -q "$D/scripts/00_export_index.pl" -- "$INDEX" "$W/index.tsv"
python3 -I "$D/scripts/00b_pickle.py" "$W/index.tsv" "$W/index.pkl"
python3 -I "$D/scripts/01_inventaire.py" "$R/inventaire"
python3 -I "$D/scripts/02_portee.py" "$R/inventaire"
python3 -I "$D/scripts/03_etat_effet.py" "$W/index.pkl" "$R/effet"
python3 -I "$D/scripts/04_typologie.py" "$R/inventaire" "$R/typologie"
python3 -I "$D/scripts/05_alternatives.py" "$W/index.pkl" "$R/typologie"
python3 -I "$D/scripts/06_synthese.py" "$W/index.pkl" "$R/effet" "$R/synthese"
python3 -I "$D/scripts/07_marqueur_devenu_atome.py" "$W/index.pkl" "$R/synthese"
echo "terminé : $R"
