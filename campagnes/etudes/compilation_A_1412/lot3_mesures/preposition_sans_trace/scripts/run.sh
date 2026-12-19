#!/bin/sh
# Rejoue la mesure L3-28 / E1 (lecture seule ; K Iconclass non chargé). Usage : run.sh INDEX DOSSIER_DE_SORTIE
# Dépend de : /home/user/oedipamaas-lot3b-wt (code, tête 26ce748), /home/user/donnees/base (wordnet.qlf, ressources.qlf, libelles_lus.pl), l'index donné.
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
ICI=$(cd "$(dirname "$0")" && pwd)
INDEX=${1:?index requetes_index.pl}
OUT=${2:?dossier de sortie}
mkdir -p "$OUT"
cd "$ICI"
env -u OEDIPAMAAS_NECESSAIRE_PALIERS swipl -q mesure.pl -- "$INDEX" "$OUT" < /dev/null
