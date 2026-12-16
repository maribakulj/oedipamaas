#!/bin/bash
# Passes « paires » en calcul complet (budget(inf), temps(120)), les deux politiques, une à la fois. Marqueur de fin : brut/fini_chaine_1
D=$(dirname "$(readlink -f "$0")"); B=$D/../brut
$D/lancer_mesure.sh paires_H_complet paires historique complet
$D/lancer_mesure.sh paires_R_complet paires rang_traduction_cumule complet
echo fini > $B/fini_chaine_1
