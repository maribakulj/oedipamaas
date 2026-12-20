#!/bin/bash
# Le rejeu de la phase B d'un état en 4 morceaux reprenables (en|indetermine, fr|positif, fr|negatif, fr|indetermine), puis la fusion.
# Raison (JOURNAL.md) : la machine a été redémarrée deux fois pendant des rejeux d'une heure ; un morceau terminé n'est pas refait.
# Mêmes réglages que coder_etat.sh. usage : coder_etat_morceaux.sh Ei
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; R=/home/user/donnees/campagnes_1912/c5_ablations/etats; WT=/home/user/wt/$E; B=$R/$E/base; L=$R/$E/logs
ulimit -v 7300000
cd $WT || exit 3
t0=$(date +%s)
for M in en_indetermine fr_positif fr_negatif fr_indetermine; do
  D=$R/$E/morceaux/$M; mkdir -p $D
  [ -e $D/FINI ] && continue
  python3 -I $R/scripts_communs/decouper_textes.py $R/textes/textes.json $M $D/textes.json || exit 4
  t1=$(date +%s)
  OEDIPAMAAS_BASE=$B OEDIPAMAAS_DELAI=300 swipl --stack-limit=3g $R/$E/scripts/rejeu_phase_b.pl $B $D/textes.json /dev/null $D --phases b --k $R/$E/k > $D/rejeu.out 2> $D/rejeu.err
  c=$?
  echo "morceau $M code=$c duree=$(( $(date +%s) - t1 ))s debut=$t1" >> $L/coder_morceaux.code
  [ $c -eq 0 ] || exit $c
  touch $D/FINI
done
python3 -I $R/scripts_communs/fusionner_morceaux.py $R/$E || exit 5
echo "rejeu_phase_b (4 morceaux) code=0 duree_cumulee_depuis_ce_lancement=$(( $(date +%s) - t0 ))s debut=$t0" > $L/coder.code
