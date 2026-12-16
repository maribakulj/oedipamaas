#!/bin/bash
# La suite de M7, un seul chargement du K Iconclass à la fois : le codage des 600 textes en calcul complet (H puis R), puis la commande aux réglages de production
# en ordre ALTERNÉ (R puis H), puis les paires aux réglages de production (R puis H). Marqueur de fin : brut/fini_chaine_2
D=$(dirname "$(readlink -f "$0")"); B=$D/../brut
$D/lancer_mesure.sh codage_H_complet codage historique complet
$D/lancer_mesure.sh codage_R_complet codage rang_traduction_cumule complet
echo fini_codage > $B/fini_chaine_2_codage
$D/lancer_commande.sh commande_R_production rang_traduction_cumule
$D/lancer_commande.sh commande_H_production historique
$D/lancer_mesure.sh paires_R_production paires rang_traduction_cumule production
$D/lancer_mesure.sh paires_H_production paires historique production
echo fini > $B/fini_chaine_2
