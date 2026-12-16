#!/bin/bash
D=$(dirname "$(readlink -f "$0")")
$D/lancer_complement.sh c1_historique_d30 --k-convention d30 &
$D/lancer_complement.sh c2_historique &
$D/lancer_complement.sh c3_vertical_attestees --k /home/user/donnees/k/verticale_04_attestees --k-essai &
$D/lancer_complement.sh c4_vertical_complet --k /home/user/donnees/k/verticale_04_complet --k-essai &
wait
echo fini > $D/../brut/fini_complements
