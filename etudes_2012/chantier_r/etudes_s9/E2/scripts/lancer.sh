#!/bin/bash
# E2 : lance le moteur (worktree /home/user/wt-e2, commit 9c36ed73, non modifié) sur entrees/docs.jsonl, SANS ou AVEC --experience passe_narratif.
# Usage : lancer.sh sans|avec. Mêmes réglages que E1/scripts/lancer.sh (base commune en surcouche, budget 300000, délai neutralisé).
set -u
MODE=$1
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
E2=/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E2
BASE=/home/user/brouillons/r-tests/base
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
export OEDIPAMAAS_BASE=$BASE
BL=/home/user/brouillons/e2_mesure/base_lecture_$MODE; mkdir -p $BL $E2/sorties
for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $BL/$n; else cp -p $f $BL/$n; fi; done
ulimit -v 7300000
cd /home/user/wt-e2
git rev-parse HEAD > $E2/sorties/moteur_HEAD.txt
OPT=""; [ "$MODE" = avec ] && OPT="--experience passe_narratif"
t0=$(date +%s)
swipl oedipamaas/socle/commande.pl --base $BL --entree $E2/entrees/docs.jsonl --sortie $E2/sorties/$MODE.jsonl --budget 300000 --delai-ms 3600000 $OPT > $E2/sorties/$MODE.stdout 2> $E2/sorties/$MODE.stderr
echo "rc=$? $(( $(date +%s)-t0 )) s" > $E2/sorties/lancement_$MODE.txt
