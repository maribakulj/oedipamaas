#!/bin/bash
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
X=/home/user/scratch/python-engineer_recits_r3/outil/executer.py
P=/home/user/donnees/etudes/chantier_recits/banc/partition_v1_1.tsv
D=/home/user/donnees/etudes/chantier_recits/R5_D0/avant
C=/home/user/oedipamaas-r3-wt
python3 -I $X --entree entree_titres_permutes.jsonl --partition $P --sortie $D/perm_complet --code $C --configs C2 --modes M0 --refuser-scelle-present
python3 -I $X --entree entree_titre_autre_langue.jsonl --partition $P --sortie $D/langue_complet --code $C --configs C2 --modes M0 --refuser-scelle-present
python3 -I $X --entree ../R3_mesures/entree_developpement.jsonl --partition $P --sortie $D/budget --code $C --configs C1 C2 C3 C5 --modes M0 --budget 50000 --refuser-scelle-present
python3 -I $X --entree entree_titres_permutes.jsonl --partition $P --sortie $D/perm_budget --code $C --configs C2 --modes M0 --budget 50000 --refuser-scelle-present
python3 -I $X --entree entree_titre_autre_langue.jsonl --partition $P --sortie $D/langue_budget --code $C --configs C2 --modes M0 --budget 50000 --refuser-scelle-present
echo FIN
