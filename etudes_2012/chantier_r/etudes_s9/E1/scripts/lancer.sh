#!/bin/bash
# E1 : lance le moteur (HEAD d023b4c9, non modifié) sur entrees/docs.jsonl. Base commune en surcouche (liens, copie des fichiers réels).
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
E1=/home/user/donnees/etudes/chantier_r_2012/etudes_s9/E1
BASE=/home/user/brouillons/r-tests/base
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
export OEDIPAMAAS_BASE=$BASE
BL=/home/user/brouillons/e1/base_lecture; mkdir -p $BL $E1/sorties
for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $BL/$n; else cp -p $f $BL/$n; fi; done
ulimit -v 7300000
cd /home/user/oedipamaas
t0=$(date +%s)
swipl oedipamaas/socle/commande.pl --base $BL --entree $E1/entrees/docs.jsonl --sortie $E1/sorties/brut.jsonl --budget 300000 --delai-ms 3600000 > $E1/sorties/brut.stdout 2> $E1/sorties/brut.stderr
echo "rc=$? $(( $(date +%s)-t0 )) s" > $E1/sorties/lancement.txt
