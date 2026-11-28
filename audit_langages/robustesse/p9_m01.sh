#!/usr/bin/env bash
# Point 9 : le mutant M01 (« source inexistante ») ; le résultat défavorable (INV8 en plus) est GARDÉ, l'attendu n'est pas modifié.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
M=$ICI/modif.py
MUT=$PILOTE/mutants/s400; PIV=$PILOTE/echantillon/s400/wn30_ids.txt
titre "9a : M01 tel que fourni (une entrée WOLF dont source = src:fantome)"
echo "  différence M00_sain / M01 :"; diff $MUT/M00_sain.tsv $MUT/M01_source_inexistante.tsv | cut -f1-2,5-6 | cut -c1-110 | sed 's/^/    /'
echo "  attendu écrit à la main (attendus.tsv) :"; grep '^M01_' $MUT/attendus.tsv | cut -f2,3 | sed 's/^/    /'
controler_deux $MUT/M01_source_inexistante.tsv $PIV
echo "  le vote qui cite l'entrée : $(grep -P '^V\tvote:00009046-a:tempérant\t' $MUT/M01_source_inexistante.tsv | cut -f1,2,4,5,6,7)"
echo "  (une seule entrée, de source src:fantome : sa famille n'est définie nulle part ; le vote déclare rang=1, familles=WOLF)"
echo "  (calcul de INV8 : familles(entrées citées) = {} car src:fantome n'est pas dans S ; |{}| = 0 <> rang 1 -> violation)"
# variantes sur le mini-échantillon : la cascade dépend des DONNÉES, pas d'une règle
mini_echantillon $WORK/e; ECH=$WORK/e
printf '00001740-n\tfra:lemma\tChose\n00001740-n\tfra:lemma\tchose\n00001930-n\tfra:lemma\tobjet\n' > $ECH/wolf.tab
$PY construire $ECH $WORK/base.tsv
python3 -I $M set $WORK/base.tsv $WORK/v1.tsv E lex:src:wolf:00001740-n:Chose source src:fantome
titre "9b : variante : l'entrée orpheline (« Chose », source src:fantome) partage son vote avec une autre entrée de la MÊME famille (« chose », WOLF)"
grep -P '^V\tvote:00001740-n:chose\t' $WORK/v1.tsv | cut -f1,2,4,5,6 | sed 's/^/    /'
controler_deux $WORK/v1.tsv
python3 -I $M set $WORK/base.tsv $WORK/v2.tsv E lex:src:wonef-f:00001740-n:chose source src:fantome
titre "9c : variante : l'entrée orpheline est l'entrée WoNeF du vote « chose » (WOLF + WoNeF, rang 2)"
grep -P '^V\tvote:00001740-n:chose\t' $WORK/v2.tsv | cut -f1,2,4,5,6 | sed 's/^/    /'
controler_deux $WORK/v2.tsv
titre "9d : variante : la source n'est pas absente mais SANS famille (S.famille vide) : l'entrée viole INV1 ? et INV8 ?"
python3 -I $M set $WORK/base.tsv $WORK/v3.tsv S src:wolf famille ""
controler_deux $WORK/v3.tsv
titre "9e : cohérence avec les autres attendus du pilote : M05 (alignement vers un pivot inconnu) attend une CASCADE INV3 -> INV7 ; M01 en attend une INV1 -> INV7 mais pas INV1 -> INV8"
grep -E '^M0[15]_' $MUT/attendus.tsv | cut -f1,2 | sort | uniq -c | sed 's/^/    /'
