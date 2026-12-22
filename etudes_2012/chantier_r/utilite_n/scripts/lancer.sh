#!/bin/bash
# Étude d'utilité de N : moteur (lecture seule, non modifié) puis lecteur sur la population, puis appariement. Base en surcouche dans le brouillon.
set -eu
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
R=/home/user/donnees/etudes/chantier_r_2012/utilite_n; S=$R/scripts; B=/home/user/brouillons/utilite_n; M=/home/user/oedipamaas
BASE=/home/user/brouillons/r-tests/base
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
export OEDIPAMAAS_BASE=$BASE
BL=$B/base_lecture; mkdir -p $BL $R/sorties
for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $BL/$n; else cp -p $f $BL/$n; fi; done
git -C $M rev-parse HEAD > $R/sorties/moteur_HEAD.txt
git -C $M status --short > $R/sorties/moteur_status_avant.txt
ulimit -v 7300000
cd $M
python3 -I $S/mesure.py $R/sorties/cout_moteur.json swipl oedipamaas/socle/commande.pl --base $BL --entree $B/population.jsonl --sortie $R/sorties/moteur.jsonl --budget 300000 --delai-ms 3600000 > $R/sorties/moteur.stdout 2> $R/sorties/moteur.stderr
cd $B
python3 -I $S/mesure.py $R/sorties/cout_lecture.json swipl $S/lecteur.pl $M un $B/population.jsonl $R/sorties/lecture_documents.jsonl 2> $R/sorties/lecture.stderr
python3 -I $S/apparier.py $R/sorties/lecture_documents.jsonl $B/population.jsonl $R/sorties/moteur.jsonl $R/sorties
git -C $M status --short > $R/sorties/moteur_status_apres.txt
