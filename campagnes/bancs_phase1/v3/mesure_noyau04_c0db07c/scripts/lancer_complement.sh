#!/bin/bash
# usage : lancer_complement.sh NOM [options K…]
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_qualif04
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_c0db07c
N=$1; shift
export LANG=C.UTF-8 LC_ALL=C.UTF-8
D0=$(date +%s)
python3 -I $S/scripts/entree_complement.py $O/resultats_$N.json $S/brouillon_complement/entree_$N.json > /dev/null
cd $S/brouillon_complement
swipl $S/scripts/complement.pl /home/user/donnees/base $S/brouillon_complement/entree_$N.json $O/complement_$N.json "$@" > $O/brut/complement_$N.out 2> $O/brut/complement_$N.err
echo "code $? ; duree_s $(( $(date +%s) - D0 ))" >> $O/brut/complement_$N.out
