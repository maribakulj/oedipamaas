#!/bin/bash
# c1 et c2 en parallèle, puis c3 et c4 en parallèle (comme la mesure c0db07c)
D=$(dirname "$(readlink -f "$0")")
$D/lancer.sh c1_historique_d30 --k-convention d30 &
$D/lancer.sh c2_historique &
wait
$D/lancer.sh c3_vertical_attestees --k /home/user/donnees/k/verticale_04_attestees --k-essai &
$D/lancer.sh c4_vertical_complet --k /home/user/donnees/k/verticale_04_complet --k-essai &
wait
echo fini > $D/../brut/fini_mesures
