#!/bin/bash
# R-A2 : appoint de mesure (atomes manquants et éléments d'attribution) = scripts de mesure_noyau04_6f09031 (entree_complement.py, complement.pl),
# complement.pl copié avec ses deux chemins absolus (socle et choix_k) remplacés par ceux du worktree de l'état (sed ; aucune autre modification).
# usage : ra2_complement.sh NOM WORKTREE BASE K
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
N=$1; WT=$2; BASE=$3; K=$4
Q=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra; S=$Q/scripts; O=$Q/ra2/$N
export PATH=$S/bin:$PATH
export OEDIPAMAAS_BASE=$BASE
sed "s#/home/user/oedipamaas-n04-wt#$WT#g" $S/origine/complement.pl > $O/complement_$N.pl
python3 -I $S/origine/entree_complement.py $O/resultats_$N.json $O/entree_complement_$N.json > /dev/null || exit 1
ulimit -v $((9*1024*1024))
cd $O
python3 -I $S/origine/chrono.py $O/brut/ressources_complement_$N.json -- swipl $O/complement_$N.pl $BASE $O/entree_complement_$N.json $O/complement_$N.json --k $K \
  > $O/brut/complement_$N.out 2> $O/brut/complement_$N.err
echo "code $?" >> $O/brut/complement_$N.out
