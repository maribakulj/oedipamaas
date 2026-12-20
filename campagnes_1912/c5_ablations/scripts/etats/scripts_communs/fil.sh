#!/bin/bash
# Un fil d'exécution : attend (facultatif) qu'un fichier existe, puis lance la chaîne de chaque état de la liste, l'un après l'autre.
# usage : fil.sh [--apres FICHIER] E2 E4 E6      (au plus deux fils à la fois : la contrainte « deux états en parallèle »)
R=/home/user/donnees/campagnes_1912/c5_ablations/etats
if [ "${1:-}" = "--apres" ]; then until [ -e "$2" ]; do sleep 20; done; shift 2; fi
for e in "$@"; do $R/scripts_communs/pipeline_etat.sh $e; echo "$e fini code=$? $(date -u +%FT%TZ)"; done
