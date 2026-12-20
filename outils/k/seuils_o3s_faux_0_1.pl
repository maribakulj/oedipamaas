% Fichier des seuils de la variante o3s_faux_0_1 (SPEC_VARIANTES_STRUCTURELLES.md, S0 : seuils dans un fichier séparé, empreint avant tout score sur la
% moitié `evaluation`). Lu par outils/k/classer_alignements_s.pl, validé par alignement_sens_s:seuils_s_valides/3, empreint dans MANIFESTE.json
% et dans EMPREINTES_SEUILS_AVANT_MESURE.txt (dossier des sorties). Ne se modifie jamais d'après une sortie du moteur ; un changement donne
% une nouvelle version (nouvel identifiant, nouveau fichier).
version(o3s_faux_0_1).
% Union des refute à certificat : variantes casse, pivot, sens_source (aucune des trois n'a de certificat de refus hors la casse) et O3-A (R-F1, R-F2).
composant(o3a_0_1).
composant(o3s_casse_0_1).
composant(o3s_pivot_0_1).
composant(o3s_sens_source_0_1).
