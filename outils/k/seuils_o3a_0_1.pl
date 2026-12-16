% Le fichier des seuils de la règle o3a_0_1 (SPEC_PROTOTYPES.md, § 3, point 1 : « O3-A n'a qu'un seuil (n2 >= 2), fixé ici »).
% Lu par outils/k/classer_alignements.pl (option --seuils), validé par alignement_sens:seuils_valides/2, empreint dans MANIFESTE.json.
% Ne se modifie qu'avant tout score sur la moitié `evaluation` (protocole, § 3 de la spécification) ; jamais d'après une sortie du moteur.
version(o3a_0_1).
seuil(n2_convergence, 2).      % S2 : au moins deux formes distinctes de Λ(σ) parmi les formes anglaises de l'entrée (ou du sens)
