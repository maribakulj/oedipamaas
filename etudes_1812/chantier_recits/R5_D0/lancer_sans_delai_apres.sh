#!/bin/bash
# reprise de la partie « après » de lancer_sans_delai.sh (le passage précédent a été tué par la limite de temps de l'outil d'orchestration,
# pendant apres/budget_sans_delai : déplacé en apres/budget_sans_delai_INTERROMPU_limite_de_temps, non une mesure), puis graphes D0
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/donnees/etudes/chantier_recits/R5_D0
X=/home/user/scratch/python-engineer_recits_r3/outil/executer.py
P=/home/user/donnees/etudes/chantier_recits/banc/partition_v1_1.tsv
E=../R3_mesures/entree_developpement.jsonl
C=/home/user/oedipamaas-d0-wt; B=/home/user/donnees/base_mesure_d0; S=e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54
R="--partition $P --code $C --base $B --sha-attendu $S --modes M0 --refuser-scelle-present --budget 50000 --delai-ms 3600000"
python3 -I $X --entree $E $R --sortie apres/budget_sans_delai --configs C1 C2 C3 C5
python3 -I $X --entree entree_titres_permutes.jsonl $R --sortie apres/perm_budget_sans_delai --configs C2
python3 -I $X --entree entree_titre_autre_langue.jsonl $R --sortie apres/langue_budget_sans_delai --configs C2
./lancer_graphes_d0.sh
echo FIN_TOUT
