#!/bin/sh
# v4.1 (SPEC_FUSION_M1.md § 2.9) : une ligne à paires dans et hors de D_M1 est étiquetée « mixte » ; sa paire dans D_M1 est fusionnée.
# Rejoue la mesure de D_M1, C23 et des contrôles de fusion (SPEC_FUSION_M1.md). Lecture seule, sans K.
# Usage : sh lancer_m1.sh INDEX LIBELLES_LUS ENFANTS_PL GROUPES_TSV MESURES_LOT3 TRAVAIL
set -e
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 7300000
H=$(cd "$(dirname "$0")" && pwd)
INDEX=$1; LIB=$2; ENF=$3; GRP=$4; M=$5; T=$6
mkdir -p "$T"
swipl -q -f none "$H/domaine_m1_v4.pl" -- "$INDEX" "$LIB" "$T/paires_D_M1.tsv" "$T/c23.tsv" < /dev/null
awk -F'\t' 'NR>1 && $3=="compilee"{k=$1"\t"$2; if($7=="dans") d[k]=1; else h[k]=1; s[k]=1} END{for(k in s) print k"\t"((k in d)&&(k in h)?"mixte":((k in h)?"hors":"dans"))}' "$T/paires_D_M1.tsv" | sort | sed "1i notation\tlangue\tdomaine" > "$T/lignes_compilee_m1.tsv"
swipl -q -f none "$H/partition.pl" -- "$ENF" "$GRP" "$T/lignes_compilee_m1.tsv" "$T/partition_m1.tsv" < /dev/null
awk -F'\t' 'BEGIN{OFS="\t"}
FILENAME~/partition_m1/{if(FNR>1) pa[$1"\t"$2]=$4; next}
FILENAME~/lignes_m1b/{if(FNR>1) cp[$1"\t"$2]=1; next}
FILENAME~/lieu_instrument/{if(FNR>1) c2021[$1"\t"$2]=c2021[$1"\t"$2] (c2021[$1"\t"$2]?"+":"") ($3=="lieu"?"C20":"C21"); next}
FILENAME~/cstar_marques/{if(FNR>1 && $4==1) c22[$2"\t"$3]=1; next}
FILENAME~/c23/{if(FNR>1 && $3=="compilee") c23[$1"\t"$2]=1; next}
FNR==1{print "notation","langue","partition","domaine","paire_commune_L3_14","C20_C21","C22","C23","statut_final"; next}
{k=$1"\t"$2; b=""; if(k in cp) b=b"L3-14 "; if(k in c2021) b=b c2021[k]" "; if(k in c22) b=b"C22 "; if(k in c23) b=b"C23 ";
 fin = ($3=="hors") ? "partielle(identite_hors_domaine)" : (($3=="mixte") ? "partielle(identite_hors_domaine; fusionnee en partie" (b=="" ? "" : "; " b) ")" : (b=="" ? "compilee(fusionnee)" : "partielle(fusionnee; " b ")"));
 print $1,$2,pa[k],$3,(k in cp)?"oui":"non",(k in c2021)?c2021[k]:"",(k in c22)?"oui":"",(k in c23)?"oui":"",fin}' "$T/partition_m1.tsv" "$M/variantes_virgule/lignes_m1b_compilee_apres_lot2.tsv" "$M/prepositions_lieu/lignes_compilee_lieu_instrument.tsv" "$M/genitif_nom_action_cstar/cstar_marques.tsv" "$T/c23.tsv" "$T/lignes_compilee_m1.tsv" > "$T/lignes_m1_statut.tsv"
awk -F'\t' 'NR>1 && $7=="dans"{gsub(/\x27/,"\\\x27",$1); printf "dans(\x27%s\x27, %s, %s, %s).\n", $1, $2, $4, $5}' "$T/paires_D_M1.tsv" > "$T/dans.pl"
awk -F'\t' 'NR>1 && $9 ~ /^compilee/{gsub(/\x27/,"\\\x27",$1); printf "final(\x27%s\x27, %s).\n", $1, $2}' "$T/lignes_m1_statut.tsv" > "$T/final.pl"
swipl -q -f none "$H/fusion_controles.pl" -- "$INDEX" "$T/dans.pl" "$T/final.pl" "$ENF" < /dev/null > "$T/fusion_controles.out" 2>&1
