% Fichier des seuils de la variante o3s_rang_0_1 (SPEC_VARIANTES_STRUCTURELLES.md, S0 : seuils dans un fichier séparé, empreint avant tout score sur la
% moitié `evaluation`). Lu par outils/k/classer_alignements_s.pl, validé par alignement_sens_s:seuils_s_valides/3, empreint dans MANIFESTE.json
% et dans EMPREINTES_SEUILS_AVANT_MESURE.txt (dossier des sorties). Ne se modifie jamais d'après une sortie du moteur ; un changement donne
% une nouvelle version (nouvel identifiant, nouveau fichier).
version(o3s_rang_0_1).
% Paliers de l'ordre : les couples sans type structurel d'abord, puis pivot_polyseme, puis refute ; à l'intérieur d'un palier, l'ordre O1 (rang_o1).
palier(autres, 0).
palier(pivot_polyseme, 1).
palier(refute, 2).
