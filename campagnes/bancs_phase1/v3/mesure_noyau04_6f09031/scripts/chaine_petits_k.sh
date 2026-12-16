#!/bin/bash
# c1 (déjà mesurée) : appoint ; puis c2, c3, c4 : mesure puis appoint ; un seul processus à la fois (en parallèle de c5)
D=$(dirname "$(readlink -f "$0")")
$D/lancer_complement.sh c1_historique_d30 7 --k-convention d30
$D/lancer.sh c2_historique 7
$D/lancer_complement.sh c2_historique 7
$D/lancer.sh c3_vertical_attestees 7 --k /home/user/donnees/k/verticale_04_attestees --k-essai
$D/lancer_complement.sh c3_vertical_attestees 7 --k /home/user/donnees/k/verticale_04_attestees --k-essai
$D/lancer.sh c4_vertical_complet 7 --k /home/user/donnees/k/verticale_04_complet --k-essai
$D/lancer_complement.sh c4_vertical_complet 7 --k /home/user/donnees/k/verticale_04_complet --k-essai
echo fini > $D/../brut/fini_petits_k
