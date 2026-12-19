#!/bin/bash
# X0-titre, amendement A4 : passage 2 au délai neutralisé, avant (16e54e6) puis après (e0935dc)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
cd /home/user/donnees/etudes/chantier_recits/R5_D0
X=/home/user/scratch/python-engineer_recits_r3/outil/executer.py
P=/home/user/donnees/etudes/chantier_recits/banc/partition_v1_1.tsv
E=../R3_mesures/entree_developpement.jsonl
O="--budget 50000 --delai-ms 3600000"
for cote in avant apres; do
  if [ $cote = avant ]; then C=/home/user/oedipamaas-r3-wt; B=/home/user/donnees/base_mesure_r3; S=16e54e63e5e9a9a5ded9e12fd32c8f1044573f44
  else C=/home/user/oedipamaas-d0-wt; B=/home/user/donnees/base_mesure_d0; S=e0935dc4e0e7d240e3bf29b4d6a402cdbad9be54; fi
  R="--partition $P --code $C --base $B --sha-attendu $S --modes M0 --refuser-scelle-present $O"
  python3 -I $X --entree $E $R --sortie $cote/budget_sans_delai --configs C1 C2 C3 C5
  python3 -I $X --entree entree_titres_permutes.jsonl $R --sortie $cote/perm_budget_sans_delai --configs C2
  python3 -I $X --entree entree_titre_autre_langue.jsonl $R --sortie $cote/langue_budget_sans_delai --configs C2
done
echo FIN
