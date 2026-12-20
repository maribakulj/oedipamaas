#!/bin/bash
# Reprise du 19/12 après l'arrêt de la machine (17:38 UTC) : E4 et E5 rejouent la phase B (base et K intacts), puis E6 et E7 font leur chaîne entière.
# usage : reprise_apres_arret_machine.sh Ei Ej    (Ei : reprise au pas coder ; Ej : chaîne entière)
R=/home/user/donnees/campagnes_1912/c5_ablations/etats
$R/scripts_communs/pipeline_etat.sh $1 --depuis=coder; echo "$1 fini code=$? $(date -u +%FT%TZ)"
$R/scripts_communs/pipeline_etat.sh $2; echo "$2 fini code=$? $(date -u +%FT%TZ)"
