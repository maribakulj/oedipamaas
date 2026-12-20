% Fichier des seuils de la variante o3s_sens_source_0_1 (SPEC_VARIANTES_STRUCTURELLES.md, S0 : seuils dans un fichier séparé, empreint avant tout score sur la
% moitié `evaluation`). Lu par outils/k/classer_alignements_s.pl, validé par alignement_sens_s:seuils_s_valides/3, empreint dans MANIFESTE.json
% et dans EMPREINTES_SEUILS_AVANT_MESURE.txt (dossier des sorties). Ne se modifie jamais d'après une sortie du moteur ; un changement donne
% une nouvelle version (nouvel identifiant, nouveau fichier).
version(o3s_sens_source_0_1).
seuil(sens_min_entree, 2).        % l'entrée française a au moins deux sens DBnary
seuil(convergence_meme_sens, 2).  % corrobore : au moins deux traductions (formes distinctes) d'un même sens source atteignent le synset
seuil(k_disperse_min, 2).         % sens_source_disperse(K) : K >= 2 sens sources différents
