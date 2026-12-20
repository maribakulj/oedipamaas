#!/bin/bash
# R-A2 : banc de développement (216 cas, 1 494 textes), requête fermée, K de E7. Même commande que mesure_noyau04_6f09031/scripts/lancer.sh
# (c5, K Iconclass), avec le K et la base de l'état, le code du worktree, Stanza (définitions) installé pour la campagne.
# usage : ra2_lancer.sh NOM WORKTREE BASE K      (NOM : E7 ou E10)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
N=$1; WT=$2; BASE=$3; K=$4
Q=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra; S=$Q/scripts; O=$Q/ra2/$N
mkdir -p $O/brut
export PATH=$S/bin:/home/user/scratch/rappel-ra/venv_stanza/bin:$PATH      # swipl --stack-limit=3g ; python3 avec stanza 1.10.1
export OEDIPAMAAS_STANZA=/home/user/donnees/stanza OEDIPAMAAS_BASE=$BASE
ulimit -v $((9*1024*1024))
cd $WT || exit 3
python3 -I $S/origine/chrono.py $O/brut/ressources_mesure_$N.json -- python3 -B outils/bancs/mesurer_moteur.py --dev $Q/entrees/cas \
  --reference $Q/entrees/reference_dev_v3_2.json --base $BASE --sortie $O/resultats_$N.json --tableaux $O/tableaux_$N.md --k $K \
  > $O/brut/journal_$N.out 2> $O/brut/journal_$N.err
echo "code $?" >> $O/brut/journal_$N.out
