#!/bin/bash
# R-A1 : requête fermée de la vraie notation (suffisante de l'index de l'état) sur le texte positif français de chaque fiche, état E7.
# usage : ra1_lancer_requete_fermee.sh DOSSIER_SORTIE      (chemins : voir LISEZMOI.md ; pile 3 Go, mémoire virtuelle 9 Go)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
D=$1
Q=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra
E7=/home/user/donnees/campagnes_1912/c5_ablations/etats/E7
S=$Q/scripts
mkdir -p $D
python3 -I $S/ra1_entree_requete_fermee.py $E7/../textes/textes.json $E7/base $D/entree_E7.json $D/index_E7.json || exit 1
sed 's#/home/user/oedipamaas-n04-wt#/home/user/wt/E7#g' $S/origine/complement.pl > $D/complement_E7.pl
export OEDIPAMAAS_BASE=$E7/base
ulimit -v 9437184
python3 -I $S/origine/chrono.py $D/ressources_E7.json -- swipl --stack-limit=3g $D/complement_E7.pl $E7/base $D/entree_E7.json $D/requete_fermee_E7.json --k $E7/k > $D/journal.out 2> $D/journal.err
echo "code $?" >> $D/journal.out
