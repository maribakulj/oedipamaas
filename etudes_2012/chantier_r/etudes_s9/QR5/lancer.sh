#!/bin/bash
# usage: lancer.sh NOM RACINE_CODE [ENTREES]  -> /home/user/brouillons/qr5/sorties/NOM.jsonl
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
NOM=$1; ROOT=$2; ENT=${3:-/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E1/entrees/docs.jsonl}
Q=/home/user/brouillons/qr5
BASE=/home/user/brouillons/r-tests/base
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
BL=$Q/base_$NOM; mkdir -p $BL $Q/sorties
for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $BL/$n; else cp -p $f $BL/$n; fi; done
export OEDIPAMAAS_BASE=$BL
ulimit -v 7300000
cd $ROOT
t0=$(date +%s)
swipl oedipamaas/socle/commande.pl --base $BL --entree $ENT --sortie $Q/sorties/$NOM.jsonl --budget 300000 --delai-ms 3600000 > $Q/sorties/$NOM.stdout 2> $Q/sorties/$NOM.stderr
echo "rc=$? $(( $(date +%s)-t0 )) s" > $Q/sorties/$NOM.lancement.txt
