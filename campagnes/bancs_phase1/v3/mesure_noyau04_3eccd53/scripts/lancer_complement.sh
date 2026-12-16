#!/bin/bash
# usage : lancer_complement.sh NOM LIMITE_VIRTUELLE_Go [options K…]
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53
D=$O/scripts
S=/tmp/claude-0/-home-user-oedipamaas/d0859811-5c3e-5c8f-a763-617b9258ee72/scratchpad/python-engineer_qualif_kic
N=$1; LIM=$2; shift 2
export LANG=C.UTF-8 LC_ALL=C.UTF-8
[ "$PILE3G" = 1 ] && export PATH=$D/bin:$PATH
mkdir -p $S/brouillon_complement
python3 -I $D/entree_complement.py $O/resultats_$N.json $S/brouillon_complement/entree_$N.json > /dev/null || exit 1
ulimit -v $((LIM*1024*1024))
cd $S/brouillon_complement
python3 -I $D/chrono.py $O/brut/ressources_complement_$N.json -- swipl $D/complement.pl /home/user/donnees/base $S/brouillon_complement/entree_$N.json $O/complement_$N.json "$@" > $O/brut/complement_$N.out 2> $O/brut/complement_$N.err
echo "code $?" >> $O/brut/complement_$N.out
