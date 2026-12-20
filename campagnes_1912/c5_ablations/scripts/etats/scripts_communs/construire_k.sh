#!/bin/bash
# Construit le K de l'état avec le code de l'état : graines (outils/k/graines_iconclass.pl sur la base de l'état), configuration adaptée, construire.pl.
# usage : construire_k.sh Ei
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
E=$1; R=/home/user/donnees/campagnes_1912/c5_ablations/etats; WT=/home/user/wt/$E; B=$R/$E/base; L=$R/$E/logs
mkdir -p $R/$E/graines $R/$E/k_config $R/$E/k; cd $WT || exit 3
t0=$(date +%s)
swipl outils/k/graines_iconclass.pl --base $B --sortie $R/$E/graines > $L/graines.out 2> $L/graines.err; c=$?
echo "graines code=$c duree=$(( $(date +%s) - t0 ))s sha256=$(cat $R/$E/graines/graines.pl.sha256 2>/dev/null | cut -c1-16)" > $L/k.code
[ $c -eq 0 ] || exit 1
python3 -I $R/scripts_communs/faire_config_k.py $WT $R/$E/graines $R/$E/k_config/iconclass_04_aat202612.pl > $L/config.out 2>&1 || { echo "config code=1" >> $L/k.code; exit 1; }
cp $WT/oedipamaas/k/configs/jugements_complet.pl $R/$E/k_config/jugements_complet.pl
t1=$(date +%s)
swipl --stack-limit=3g oedipamaas/k/construire.pl --reserver-pile --config $R/$E/k_config/iconclass_04_aat202612.pl --sortie $R/$E/k > $L/k_construction.out 2> $L/k_construction.err; c=$?
echo "construire.pl code=$c duree=$(( $(date +%s) - t1 ))s" >> $L/k.code
exit $c
