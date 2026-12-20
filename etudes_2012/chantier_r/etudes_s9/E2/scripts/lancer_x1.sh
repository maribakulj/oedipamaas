#!/bin/bash
# E2 : X1 (textes non descriptifs du banc R) : lance le moteur (wt-e2, 9c36ed73) sur entrees/x1_<C>.jsonl, sans et avec --experience passe_narratif.
# Usage : lancer_x1.sh sans|avec. Mêmes réglages que lancer.sh.
set -u
MODE=$1
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
E2=/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E2
BASE=/home/user/brouillons/r-tests/base
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
export OEDIPAMAAS_BASE=$BASE
BL=/home/user/brouillons/e2_mesure/base_x1_$MODE; mkdir -p $BL $E2/sorties
for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $BL/$n; else cp -p $f $BL/$n; fi; done
ulimit -v 7300000
cd /home/user/wt-e2
OPT=""; [ "$MODE" = avec ] && OPT="--experience passe_narratif"
for C in C4 C8inconnu C8strict; do
  t0=$(date +%s)
  swipl oedipamaas/socle/commande.pl --base $BL --entree $E2/entrees/x1_$C.jsonl --sortie $E2/sorties/x1_${C}_$MODE.jsonl --budget 300000 --delai-ms 3600000 $OPT > $E2/sorties/x1_${C}_$MODE.stdout 2> $E2/sorties/x1_${C}_$MODE.stderr
  echo "$C rc=$? $(( $(date +%s)-t0 )) s" >> $E2/sorties/lancement_x1_$MODE.txt
done
