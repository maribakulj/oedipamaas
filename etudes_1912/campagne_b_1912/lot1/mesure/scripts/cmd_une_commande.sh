#!/usr/bin/env bash
# usage: cmd.sh ETAT(avant|d2seul|apres) BASE LANGUE "TEXTE" [options]
set -euo pipefail
export LANG=C.utf8 LC_ALL=C.utf8 OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
cd /home/user/brouillons/python-engineer_mesure_lot1_b/code/$1
shift; b=$1; l=$2; t=$3; shift 3
swipl oedipamaas/socle/commande.pl --base "$b" --texte "$t" --langue "$l" "$@"
