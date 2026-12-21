% Fichier des seuils de la variante o3s_pivot_0_1 (SPEC_VARIANTES_STRUCTURELLES.md, S0 : seuils dans un fichier séparé, empreint avant tout score sur la
% moitié `evaluation`). Lu par outils/k/classer_alignements_s.pl, validé par alignement_sens_s:seuils_s_valides/3, empreint dans MANIFESTE.json
% et dans EMPREINTES_SEUILS_AVANT_MESURE.txt (dossier des sorties). Ne se modifie jamais d'après une sortie du moteur ; un changement donne
% une nouvelle version (nouvel identifiant, nouveau fichier).
version(o3s_pivot_0_1).
seuil(n_polyseme_min, 2).       % N >= 2 synsets nominaux en casse exacte : pivot polysémique (N = 1 : monosémique)
seuil(n2_corroboration, 2).     % corroboration par convergence : au moins deux formes anglaises distinctes de l'entrée parmi les lemmes du synset
seuil(strate_moyenne_des, 3).   % strates de N : 2 ; 3-4 (dès 3) ; >=5 (dès strate_haute_des)
seuil(strate_haute_des, 5).
