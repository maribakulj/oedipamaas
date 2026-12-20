#!/bin/bash
# A-pref (1) : construit rangs_sens.pl pour la base de E7_pref, avec le code de E7 (commit 853b607), commande documentée (POLITIQUE_PREFERENCE.md § 13.5).
export LANG=C.UTF-8 LC_ALL=C.UTF-8
P=/home/user/donnees/campagnes_1912/c5_ablations/etats/E7_pref
cd /home/user/wt/E7 || exit 3
ulimit -v 7300000
t0=$(date +%s); echo "debut=$t0 $(date -u +%FT%TZ)" > $P/logs/rangs.debut
swipl --stack-limit=3g outils/preference/construire_rangs.pl $P/base > $P/logs/rangs.out 2> $P/logs/rangs.err
c=$?
echo "construire_rangs code=$c duree=$(( $(date +%s) - t0 ))s fin=$(date -u +%FT%TZ)" > $P/logs/rangs.code
