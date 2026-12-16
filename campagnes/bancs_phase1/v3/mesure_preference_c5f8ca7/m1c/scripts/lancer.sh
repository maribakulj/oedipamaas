#!/bin/bash
# Reproduit la préparation de M1 (c) (feuilles, clé, vérification de non-fuite, manifeste). Aucune annotation. Les sources ne sont jamais modifiées.
#   usage : lancer.sh CODAGE_H_DIR CODAGE_R_DIR [N_PAR_STRATE]
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
D=$(dirname "$(dirname "$(readlink -f "$0")")")
S=$D/scripts
H=$1; R=$2; N=${3:-40}
mkdir -p $D/cle $D/feuilles $D/intermediaires
python3 -I $S/00_elements.py $D $H $R $N
[ -s $D/intermediaires/jetons.json ] || swipl $S/01_jetons.pl $D/intermediaires/entree_jetons.json $D/intermediaires/jetons.json
python3 -I $S/02_ressources.py $D
python3 -I $S/03_feuilles.py $D
python3 -I $S/05_manifeste.py $D $H $R
python3 -I $S/04_verifier.py $D $H $R > $D/intermediaires/verification.out
( cd $D && find . -type f ! -name SHA256SUMS.txt | sort | sed 's|^\./||' | xargs sha256sum > SHA256SUMS.txt )
