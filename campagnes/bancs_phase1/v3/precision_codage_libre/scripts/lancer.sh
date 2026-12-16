#!/bin/bash
# Rejoue la chaîne à partir du rejeu (rejeu_6c9eadb/, produit une fois par lancer_rejeu.sh : un seul chargement de K, ~95 min).
# Aucun K n'est chargé ici. usage : lancer.sh [DOSSIER_PRECISION]
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
P=${1:-/home/user/donnees/bancs_phase1/v3/precision_codage_libre}
S=$P/scripts
python3 -I $S/00_controle_comptes.py $P/rejeu_6c9eadb $P/echantillon/controle_comptes.json > /dev/null
python3 -I $S/01_population.py $P/echantillon > /dev/null
python3 -I $S/02_tirage.py $P/echantillon/population.jsonl $P/echantillon > /dev/null
( ulimit -v 7300000; swipl -q --stack-limit=3g $S/03_arbre_parents.pl /home/user/donnees/base $P/echantillon/notations_tirees.txt $P/echantillon/parents.tsv )
python3 -I $S/04_feuilles.py $P > /dev/null
python3 -I $S/05_verifier.py $P > /dev/null
