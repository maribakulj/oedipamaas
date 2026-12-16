#!/bin/bash
# usage : lancer.sh NOM LIMITE_VIRTUELLE_Go [options K…]   (PILE3G=1 : swipl avec --stack-limit=3g)
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53
D=$O/scripts
N=$1; LIM=$2; shift 2
export LANG=C.UTF-8 LC_ALL=C.UTF-8
[ "$PILE3G" = 1 ] && export PATH=$D/bin:$PATH
ulimit -v $((LIM*1024*1024))
cd /home/user/oedipamaas-mesk-wt
python3 -I $D/chrono.py $O/brut/ressources_mesure_$N.json -- python3 -B outils/bancs/mesurer_moteur.py --dev /home/user/donnees/bancs_phase1/v3/cas \
  --reference $O/reference_dev_v3_2.json --sortie $O/resultats_$N.json --tableaux $O/tableaux_$N.md "$@" > $O/brut/journal_$N.out 2> $O/brut/journal_$N.err
echo "code $?" >> $O/brut/journal_$N.out
