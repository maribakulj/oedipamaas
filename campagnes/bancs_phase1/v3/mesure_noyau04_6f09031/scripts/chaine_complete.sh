#!/bin/bash
# Enchaîne toutes les mesures, un seul processus lourd à la fois. Marqueur de fin : brut/fini_chaine
D=$(dirname "$(readlink -f "$0")")
B=$D/../brut
export LANG=C.UTF-8 LC_ALL=C.UTF-8
$D/lancer.sh c1_historique_d30 7 --k-convention d30
$D/chaine_petits_k.sh
PILE3G=1 $D/lancer.sh c5_iconclass 9 --k /home/user/donnees/k/iconclass_04
PILE3G=1 $D/lancer_complement.sh c5_iconclass 9 --k /home/user/donnees/k/iconclass_04
$D/lancer_codage.sh c4_vertical_complet_pas1 7 1 --k /home/user/donnees/k/verticale_04_complet --k-essai
$D/lancer_codage.sh c2_historique_pas1 7 1
$D/lancer_codage.sh c5_iconclass_pas1 9 1 --k /home/user/donnees/k/iconclass_04
echo fini > $B/fini_chaine
