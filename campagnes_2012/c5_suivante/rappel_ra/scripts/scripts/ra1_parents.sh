#!/bin/bash
# R-A1 : les parents canoniques d'Iconclass des notations des fiches (arbre:parent/2), par le script 03_arbre_parents.pl de la campagne du 19/12 (inchangé).
# usage : ra1_parents.sh DOSSIER_SORTIE
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
D=$1; E=/home/user/donnees/campagnes_1912/c5_ablations; mkdir -p $D
python3 -I -c "
import json
t=json.load(open('$E/etats/textes/textes.json'))
open('$D/notations_fr.txt','w').write('\n'.join(x['notation'] for x in t if x['langue']=='fr')+'\n')"
cd /home/user/wt/E7 && ulimit -v 9000000 && swipl $E/scripts/03_arbre_parents.pl $E/etats/E7/base $D/notations_fr.txt $D/parents_fr.tsv /home/user/wt/E7/oedipamaas/socle
