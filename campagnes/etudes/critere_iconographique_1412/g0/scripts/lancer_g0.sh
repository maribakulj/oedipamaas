#!/bin/bash
# Reconstruit les feuilles G0 (déterministe), vérifie la non-fuite, écrit le manifeste et les sommes de contrôle. N'annote rien.
# usage : lancer_g0.sh   (écrit dans le dossier g0/ parent de scripts/)
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
G=$(cd "$(dirname "$0")/.." && pwd)
X=/home/user/donnees/bancs_phase1/v3/diagnostic_x71_dev
P=/home/user/donnees/bancs_phase1/v3/precision_codage_libre
python3 -I $G/scripts/20_g0_construire.py $X $P $G > /dev/null
python3 -I $G/scripts/21_g0_verifier.py $X $P $G $G/verification.json > /dev/null
python3 -I $G/scripts/24_g0_manifeste.py $X $P $G
( cd $G && find . -type f ! -name SHA256SUMS.txt | sort | sed 's|^\./||' | xargs sha256sum > SHA256SUMS.txt )
