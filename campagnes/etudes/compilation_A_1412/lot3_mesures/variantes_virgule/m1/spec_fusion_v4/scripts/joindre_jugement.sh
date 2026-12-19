#!/bin/sh
# Joint le jugement aveugle à la clé et aux domaines v2, v3 et v4. Lecture seule.
# Usage : sh joindre_jugement.sh FICHES_JUGEES CLE PAIRES_V2 PAIRES_V3 PAIRES_V4 > mesure_jugement.tsv
export LANG=C.UTF-8 LC_ALL=C.UTF-8
awk -F"\t" -v f1="$1" -v f2="$3" -v f3="$4" -v f4="$5" 'BEGIN{OFS="\t"}
FILENAME==f1{if(FNR>1){j[$1]=$8; n[$1]=$9}; next}
FILENAME==f2{if(FNR>1) d2[$1"|"$2"|"$4"|"$5]=$7; next}
FILENAME==f3{if(FNR>1) d3[$1"|"$2"|"$4"|"$5]=$7; next}
FILENAME==f4{if(FNR>1){d4[$1"|"$2"|"$4"|"$5]=$7; e4[$1"|"$2"|"$4"|"$5]=$6}; next}
FNR==1{print "fiche","notation","langue","X","Y","statut_apres_lot2","jugement","domaine_v2","domaine_v3","domaine_v4","echecs_v4","note_juge"; next}
{k=$2"|"$3"|"$4"|"$5; print $1,$2,$3,$4,$5,$6,j[$1],d2[k],d3[k],d4[k],e4[k],n[$1]}' "$1" "$3" "$4" "$5" "$2"
