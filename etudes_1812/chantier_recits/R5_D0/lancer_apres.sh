#!/bin/bash
# X0-titre, « après » : code e0935dc (tête de claude/r-d0-titre), base base_mesure_d0, M0 seul (PROTOCOLE_X0_TITRE.md, A1 à A3)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/donnees/etudes/chantier_recits/R5_D0
X=/home/user/scratch/python-engineer_recits_r3/outil/executer.py
P=/home/user/donnees/etudes/chantier_recits/banc/partition_v1_1.tsv
D=/home/user/donnees/etudes/chantier_recits/R5_D0/apres
C=/home/user/oedipamaas-d0-wt
B=/home/user/donnees/base_mesure_d0
S=e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54
E=../R3_mesures/entree_developpement.jsonl
R="--partition $P --code $C --base $B --sha-attendu $S --modes M0 --refuser-scelle-present"
# passage 1 (complet, réglages par défaut)
python3 -I $X --entree $E $R --sortie $D/complet --configs C1 C2 C3 C4 C5
python3 -I $X --entree entree_titres_permutes.jsonl $R --sortie $D/perm_complet --configs C2
python3 -I $X --entree entree_titre_autre_langue.jsonl $R --sortie $D/langue_complet --configs C2
# passage 2 (budget seul)
python3 -I $X --entree $E $R --sortie $D/budget --configs C1 C2 C3 C5 --budget 50000
python3 -I $X --entree entree_titres_permutes.jsonl $R --sortie $D/perm_budget --configs C2 --budget 50000
python3 -I $X --entree entree_titre_autre_langue.jsonl $R --sortie $D/langue_budget --configs C2 --budget 50000
# passage 3 (contraint, délai 5000 et budget 50000)
python3 -I $X --entree $E $R --sortie $D/contraint --configs C1 C2 C3 C4 C5 --budget 50000 --delai-ms 5000
python3 -I $X --entree entree_titres_permutes.jsonl $R --sortie $D/perm_contraint --configs C2 --budget 50000 --delai-ms 5000
python3 -I $X --entree entree_titre_autre_langue.jsonl $R --sortie $D/langue_contraint --configs C2 --budget 50000 --delai-ms 5000
echo FIN
