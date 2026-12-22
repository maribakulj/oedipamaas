#!/bin/bash
# Parents canoniques d'Iconclass, requête fermée (outil Prolog de la PR #82) et contrôle croisé (complement.pl, code de E7). Spécification : § 10.3.
# usage : lancer.sh            (lit mesure_e7/entrees ; écrit mesure_e7/parents.tsv, mesure_e7/requete_fermee/, mesure_e7/complement_E7/)
set -u
export LANG=C.UTF-8 LC_ALL=C.UTF-8
M=/home/user/donnees/campagnes_2012/c5_suivante/r_b/mesure_e7
E=/home/user/donnees/campagnes_1912/c5_ablations
E7=$E/etats/E7
OUTIL=/home/user/wt/requete-fermee/outils/mesure/requete_fermee.pl
RA=/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra/scripts
mkdir -p $M/complement_E7
ulimit -v 9000000
# parents canoniques (script de la campagne du 19/12, inchangé ; arbre.pl de E7)
( cd /home/user/wt/E7 && swipl $E/scripts/03_arbre_parents.pl $E7/base $M/entrees/notations.txt $M/parents.tsv /home/user/wt/E7/oedipamaas/socle ) > $M/parents.journal 2>&1 || exit 1
# requête fermée : base et K de E7, index périmé accepté et déclaré (la base E7 est antérieure au code de l'outil)
OEDIPAMAAS_INDEX_PERIME=accepter swipl --stack-limit=3g $OUTIL $M/entrees/paires.tsv $M/entrees/entrees.jsonl $M/requete_fermee --base $E7/base --k $E7/k > $M/requete_fermee.journal 2>&1 || exit 1
# contrôle croisé : complement.pl (mesure NOYAU 0.4) avec le code de E7 (853b607), même base, même K, mêmes requêtes
OEDIPAMAAS_BASE=$E7/base swipl --stack-limit=3g $RA/complement_E7.pl $E7/base $M/entrees/complement_E7.json $M/complement_E7/complement_E7_sortie.json --k $E7/k > $M/complement_E7/journal 2>&1 || exit 1
echo termine
