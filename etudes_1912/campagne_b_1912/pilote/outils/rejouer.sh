#!/bin/sh
# Rejoue la préparation des fiches du pilote de la campagne B : fiches, tests, manifeste.
# Usage : sh rejouer.sh [DOSSIER_PILOTE]      (par défaut : le dossier parent de ce script)
# Lecture seule sur les entrées (base, corpus agrégé, diagnostic, procédure) et sur le dépôt du moteur (swipl charge noms_propres.pl pour les tests).
set -eu
RACINE="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
export LC_ALL=C.UTF-8 PYTHONDONTWRITEBYTECODE=1
cd "$RACINE"
python3 -I outils/construire_fiches.py --sortie "$RACINE" > outils/construire_fiches.log
python3 -I -m pytest -q -p no:cacheprovider tests > outils/tests.log 2>&1 || { cat outils/tests.log; exit 1; }
tail -1 outils/tests.log
# manifeste : tous les fichiers sauf lui-même et les caches
find . -type f ! -name MANIFESTE.sha256 ! -path '*/__pycache__/*' ! -path '*/.pytest_cache/*' | LC_ALL=C sort | xargs sha256sum > MANIFESTE.sha256
echo "manifeste : $(wc -l < MANIFESTE.sha256) fichiers"
