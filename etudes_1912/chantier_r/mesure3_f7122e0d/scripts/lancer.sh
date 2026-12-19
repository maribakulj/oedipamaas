#!/bin/bash
# Usage : lancer.sh COTE(avant|apres) CODE_WORKTREE CONFIG...   (depuis n'importe où)
# Environnement : LANG/LC_ALL C.UTF-8, OEDIPAMAAS_INDEX_PERIME=accepter ; base commune en surcouche (liens, copie des fichiers réels).
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8 OEDIPAMAAS_INDEX_PERIME=accepter
R=/home/user/donnees/etudes/chantier_r_1912/mesure3_f7122e0d
BASE=/home/user/brouillons/r-tests/base
cote=$1; code=$2; shift 2
for v in $(env | grep -o '^OEDIPAMAAS_[A-Z_]*' ); do case $v in OEDIPAMAAS_UDPIPE|OEDIPAMAAS_MODELES|OEDIPAMAAS_INDEX_PERIME) ;; *) unset $v;; esac; done
export OEDIPAMAAS_BASE=$BASE
S=$R/sorties/$cote; mkdir -p $S/brut $S/base_lecture
if [ ! -e $S/base_lecture/.pret ]; then
  for f in $BASE/*; do n=$(basename $f); if [ -L $f ]; then ln -sfn "$(readlink -f $f)" $S/base_lecture/$n; else cp -p $f $S/base_lecture/$n; fi; done
  touch $S/base_lecture/.pret
fi
ulimit -v 7300000
cd $code
for c in "$@"; do
  if [ -e $S/brut/$c.jsonl ]; then echo "existe déjà : $c" >&2; continue; fi
  t0=$(date +%s)
  swipl oedipamaas/socle/commande.pl --base $S/base_lecture --entree $R/entrees/docs/$c.jsonl --sortie $S/brut/$c.jsonl --budget 300000 --delai-ms 3600000 > $S/brut/$c.stdout 2> $S/brut/$c.stderr
  echo "$cote $c rc=$? $(( $(date +%s)-t0 )) s"
done
