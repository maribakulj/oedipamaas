% Fichier des seuils de la variante o3s_sens_source_sans_f17_0_1 (SPEC_VARIANTES_STRUCTURELLES.md, S0 : seuils dans un fichier séparé, empreint avant tout score sur la
% moitié `evaluation`). Lu par outils/k/classer_alignements_s.pl, validé par alignement_sens_s:seuils_s_valides/3, empreint dans MANIFESTE.json
% et dans EMPREINTES_SEUILS_AVANT_MESURE.txt (dossier des sorties). Ne se modifie jamais d'après une sortie du moteur ; un changement donne
% une nouvelle version (nouvel identifiant, nouveau fichier).
version(o3s_sens_source_sans_f17_0_1).
% Ablation F-17 : les liens de sens (sens-Ss) ne sont pas lus ; la convergence se compte au niveau de l'entrée.
seuil(sens_min_entree, 2).
seuil(convergence_entree, 2).     % au moins deux traductions (formes distinctes) de l'entrée atteignent le synset
