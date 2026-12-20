#!/bin/bash
# E2 : rejoue la mesure de bout en bout (moteur : /home/user/wt-e2, commit 9c36ed73, non modifié). Durée : ~15 min (deux lots de 81 documents en parallèle), puis X1, X-desc, lecture, analyse.
# Prérequis : OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES dans l'environnement ; swipl ; python3.
set -eu
E2=/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E2; S=$E2/scripts
export LANG=C.UTF-8 LC_ALL=C.UTF-8
# entrées : entrees/docs.jsonl est la copie de E1/entrees/docs.jsonl (même sha256, voir EMPREINTES.tsv) ; X1 : construire_x1.py
python3 -I $S/construire_x1.py $E2
$S/lancer.sh sans & $S/lancer.sh avec & wait
$S/lancer_x1.sh sans & $S/lancer_x1.sh avec & wait
cd /home/user/wt-e2
swipl $S/lecture.pl xdesc /home/user/wt-e2 $E2/sorties/xdesc.jsonl
swipl $S/lecture.pl docs /home/user/wt-e2 $E2/entrees/docs.jsonl $E2/sorties/lecture_docs.jsonl
python3 -I $S/analyser.py $E2
