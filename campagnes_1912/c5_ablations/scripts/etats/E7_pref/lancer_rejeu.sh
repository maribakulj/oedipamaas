#!/bin/bash
# Rejeu de la phase B de E7 en 4 morceaux reprenables (comme etats/scripts_communs/coder_etat_morceaux.sh : mêmes textes, mêmes réglages :
# ulimit -v 7300000, --stack-limit=3g, OEDIPAMAAS_DELAI=300), sous une politique de préférence donnée.
#   lancer_rejeu.sh pref|historique    pref -> etats/E7_pref/ ; historique -> etats/E7_pref/rejeu_historique/
# Le code est celui de /home/user/wt/E7 (853b607), la base est etats/E7_pref/base (copie de celle de E7 + rangs_sens.pl), K = etats/E7/k.
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
V=$1; R=/home/user/donnees/campagnes_1912/c5_ablations/etats; P=$R/E7_pref; WT=/home/user/wt/E7; B=$P/base
case $V in pref) S=$P/scripts/rejeu_phase_b_pref.pl; O=$P ;; historique) S=$P/scripts/rejeu_phase_b_historique.pl; O=$P/rejeu_historique ;; *) exit 2 ;; esac
mkdir -p $O/logs; L=$O/logs
ulimit -v 7300000
cd $WT || exit 3
t0=$(date +%s)
for M in en_indetermine fr_positif fr_negatif fr_indetermine; do
  D=$O/morceaux/$M; mkdir -p $D
  [ -e $D/FINI ] && continue
  python3 -I $R/scripts_communs/decouper_textes.py $R/textes/textes.json $M $D/textes.json || exit 4
  t1=$(date +%s)
  OEDIPAMAAS_BASE=$B OEDIPAMAAS_DELAI=300 swipl --stack-limit=3g $S $B $D/textes.json /dev/null $D --phases b --k $R/E7/k > $D/rejeu.out 2> $D/rejeu.err
  c=$?
  echo "morceau $M code=$c duree=$(( $(date +%s) - t1 ))s debut=$t1" >> $L/coder_morceaux.code
  [ $c -eq 0 ] || exit $c
  touch $D/FINI
done
python3 -I $R/scripts_communs/fusionner_morceaux.py $O || exit 5
echo "rejeu_phase_b $V (4 morceaux) code=0 duree_cumulee_depuis_ce_lancement=$(( $(date +%s) - t0 ))s debut=$t0" > $L/coder.code
