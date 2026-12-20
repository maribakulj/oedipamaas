#!/bin/bash
# Rejoue la phase B pour un état, comme lancer_rejeu.sh de la baseline : OEDIPAMAAS_DELAI=300, pas 1, 200 fiches, ulimit -v 7300000, --stack-limit=3g.
# usage : coder_etat.sh Ei
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; R=/home/user/donnees/campagnes_1912/c5_ablations/etats; WT=/home/user/wt/$E; B=$R/$E/base; L=$R/$E/logs
ulimit -v 7300000
cd $WT || exit 3
t0=$(date +%s)
OEDIPAMAAS_BASE=$B OEDIPAMAAS_DELAI=300 swipl --stack-limit=3g $R/$E/scripts/rejeu_phase_b.pl $B $R/textes/textes.json /dev/null $R/$E --phases b --k $R/$E/k \
    > $L/rejeu.out 2> $L/rejeu.err
c=$?
echo "rejeu_phase_b code=$c duree=$(( $(date +%s) - t0 ))s debut=$t0" > $L/coder.code
exit $c
