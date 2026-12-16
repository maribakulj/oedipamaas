#!/bin/bash
# usage : lancer_codage.sh NOM LIMITE_VIRTUELLE_Go PAS [options K…]   (sélectivité : outils/vertical/coder.pl sur textes.json du développement)
O=/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53
D=$O/scripts
N=$1; LIM=$2; PAS=$3; shift 3
export LANG=C.UTF-8 LC_ALL=C.UTF-8
export OEDIPAMAAS_DELAI=300      # garde-fou par texte (mur), jamais la limite d'une mesure ; aucun budget d'inférences
ulimit -v $((LIM*1024*1024))
cd /home/user/oedipamaas-mesk-wt
python3 -I $D/chrono.py $O/brut/ressources_codage_$N.json -- swipl --stack-limit=3g outils/vertical/coder.pl /home/user/donnees/base \
  /home/user/donnees/vertical/textes.json $O/selectivite/codage_$N.json $PAS "$@" > $O/brut/codage_$N.out 2> $O/brut/codage_$N.err
echo "code $?" >> $O/brut/codage_$N.out
