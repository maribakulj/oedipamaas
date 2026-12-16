#!/bin/bash
# Reproduit les feuilles, la clé, le manifeste et la vérification du diagnostic X7.1 (développement).
# usage : lancer.sh   (écrit dans /home/user/donnees/bancs_phase1/v3/diagnostic_x71_dev ; les sources ne sont jamais modifiées)
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
D=/home/user/donnees/bancs_phase1/v3/diagnostic_x71_dev
S=$D/scripts
mkdir -p $D/cle $D/feuilles $D/intermediaires
python3 -I $S/00_elements.py $D
swipl $S/01_jetons.pl $D/intermediaires/entree_jetons.json $D/intermediaires/jetons.json
python3 -I $S/02_ressources.py $D
python3 -I $S/03_feuilles.py $D
python3 -I $S/05_manifeste.py $D
python3 -I $S/04_verifier.py $D > $D/intermediaires/verification.out
( cd $D && find . -type f ! -name SHA256SUMS.txt | sort | sed 's|^\./||' | xargs sha256sum > SHA256SUMS.txt )
