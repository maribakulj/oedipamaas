#!/bin/sh
# Refait TOUT depuis les sources gelées (lecture seule) : populations, tirage, clés, feuilles, consignes, charge, contrôle, sommes.
#   sh lancer.sh [SRC_P1 [SRC_C5 [OUT]]]
# SRC_P1 : copie locale de la branche donnees/banc-graphes (défaut ci-dessous). SRC_C5 : campagne c5 du 19/12 (défaut ci-dessous).
# OUT : dossier de sortie (défaut : le dossier parent de scripts/). Les sous-dossiers générés de OUT sont d'abord vidés.
# Déterministe : relancer donne les mêmes octets (SHA256SUMS identiques). Les tests se lancent à part :
#   python3 -m pytest -q -p no:cacheprovider scripts/test_cah_v2.py scripts/test_cah_resultats.py
# JOURNAL.md, LISEZMOI.md, PROTOCOLE_ANALYSE.md et CONDITIONS_ANNOTATEUR.md sont écrits à la main et ne sont pas touchés.
set -eu
ICI=$(cd "$(dirname "$0")" && pwd)
SRC_P1=${1:-/home/user/donnees/campagnes_1912/sources_1412}
SRC_C5=${2:-/home/user/donnees/campagnes_1912/c5_ablations}
OUT=${3:-$(dirname "$ICI")}
mkdir -p "$OUT"
for d in population tirage feuilles cle pilote consignes; do rm -rf "$OUT/$d"; done
cd "$ICI"
python3 -I 01_population.py "$SRC_P1" "$SRC_C5" "$OUT"
python3 -I 02_tirage.py "$OUT" > /dev/null
python3 -I 03_feuilles.py "$OUT" > /dev/null
python3 -I 04_consignes.py "$SRC_P1" "$SRC_C5" "$OUT"
python3 -I 05_charge.py "$OUT" > /dev/null
python3 -I 06_controle.py "$OUT" | tail -n 1
python3 -I 07_sommes.py "$OUT"
