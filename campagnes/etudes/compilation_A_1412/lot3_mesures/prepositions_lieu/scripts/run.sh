#!/bin/sh
# Rejoue la mesure (lecture seule ; K Iconclass non chargé). Usage : run.sh DOSSIER_DE_SORTIE
# Dépend de : /home/user/oedipamaas-lot2-wt (code), /home/user/scratch/prolog-engineer_lot2/base_apres (index après lot 2),
# /home/user/donnees/base/wordnet.qlf. Environ 1 minute, < 3 Go.
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
ICI=$(cd "$(dirname "$0")" && pwd)
OUT=${1:?dossier de sortie}
mkdir -p "$OUT"
cd "$ICI"
swipl -q extraire.pl "$OUT/atomes.tsv"
swipl -q gerondif.pl "$OUT/gerondif.tsv"
swipl -q synthese.pl "$OUT"
swipl -q soeurs_texte.pl "$OUT"
