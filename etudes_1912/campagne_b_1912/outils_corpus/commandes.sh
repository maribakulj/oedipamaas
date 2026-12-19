#!/bin/sh
# Régénération complète. Les dossiers de ressources doivent être neufs ; lancer depuis un dossier neutre (ex. /tmp).
# La date et le contenu des sources changent : comparer aux empreintes du manifeste.
set -e
R=/home/user/donnees/ressources
O=/home/user/donnees/campagne_b_1912/outils_corpus
S=/home/user/donnees/campagne_b_1912/corpus
mkdir -p "$R/joconde_pop_20261219" && cd "$R/joconde_pop_20261219"
curl -sS -L -A "corpus-descriptions-recherche/0.1" -D entetes_http.txt -o joconde.csv https://ministere-culture.s3.sbg.io.cloud.ovh.net/POP/joconde.csv
cd /tmp
python3 -I "$O/recolte_cleveland.py" "$R/cleveland_oa_20261219"
python3 -I "$O/recolte_aic.py" "$R/aic_api_20261219"
mkdir -p "$S"
python3 -I "$O/construire_corpus.py" --joconde "$R/joconde_pop_20261219" --cleveland "$R/cleveland_oa_20261219" --aic "$R/aic_api_20261219" --sortie "$S"
python3 -I "$O/manifeste.py" --joconde "$R/joconde_pop_20261219" --cleveland "$R/cleveland_oa_20261219" --aic "$R/aic_api_20261219" --sortie "$S"
python3 -I "$O/verifier_corpus.py" --joconde "$R/joconde_pop_20261219" --cleveland "$R/cleveland_oa_20261219" --aic "$R/aic_api_20261219" --sortie "$S"
