#!/bin/bash
# usage : lancer.sh NOM [options K…]
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_qualif04b
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_73f4d38
N=$1; shift
export LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /home/user/oedipamaas-qualif04b-wt
D0=$(date +%s)
python3 -B outils/bancs/mesurer_moteur.py --dev /home/user/donnees/bancs_phase1/v3/cas --reference $O/reference_dev_v3_2.json \
  --sortie $O/resultats_$N.json --tableaux $O/tableaux_$N.md "$@" > $O/brut/journal_$N.out 2> $O/brut/journal_$N.err
echo "code $? ; duree_s $(( $(date +%s) - D0 ))" >> $O/brut/journal_$N.out
