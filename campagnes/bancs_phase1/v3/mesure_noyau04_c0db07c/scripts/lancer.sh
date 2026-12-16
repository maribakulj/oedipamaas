#!/bin/bash
# usage : lancer.sh NOM [options K…]
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_qualif04
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_c0db07c
N=$1; shift
cd /home/user/oedipamaas-qualif04-wt
D0=$(date +%s)
python3 -B outils/bancs/mesurer_moteur.py --dev $S/dev --reference $O/reference_dev_v3_2.json \
  --sortie $O/resultats_$N.json --tableaux $O/tableaux_$N.md "$@" > $O/brut/journal_$N.out 2> $O/brut/journal_$N.err
echo "code $? ; duree_s $(( $(date +%s) - D0 ))" >> $O/brut/journal_$N.out
