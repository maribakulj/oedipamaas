#!/bin/bash
# A-lex (1) : le classement de la PR #50 (worktree /home/user/wt/PR50, 3dfd71e, non modifié) appliqué au K de E7 (lecture seule).
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=/home/user/donnees/campagnes_1912/c5_ablations/etats; L=$E/E7_lex
cd /home/user/wt/PR50 || exit 3
ulimit -v 7300000
t0=$(date +%s)
swipl --stack-limit=3g outils/k/classer_alignements.pl --k $E/E7/k --sortie $L/sorties --date 2026-12-20 > $L/logs/classement.out 2> $L/logs/classement.err
c=$?
echo "classer_alignements code=$c duree=$(( $(date +%s) - t0 ))s" > $L/logs/classement.code
