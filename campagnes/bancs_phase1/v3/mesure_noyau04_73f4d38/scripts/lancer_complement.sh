#!/bin/bash
# usage : lancer_complement.sh NOM [options K…]   (NOM = c1_historique_d30, …) ; depuis le dossier de mesure
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_qualif04b
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_73f4d38
N=$1; shift
export LANG=C.UTF-8 LC_ALL=C.UTF-8
D0=$(date +%s)
python3 -I $O/scripts/entree_complement.py $O/resultats_$N.json $S/brouillon_complement/entree_$N.json > /dev/null || exit 1
cd $S/brouillon_complement
swipl $O/scripts/complement.pl /home/user/donnees/base $S/brouillon_complement/entree_$N.json $O/complement_$N.json "$@" > $O/brut/complement_$N.out 2> $O/brut/complement_$N.err
R=$?
echo "code $R ; duree_s $(( $(date +%s) - D0 ))" >> $O/brut/complement_$N.out
