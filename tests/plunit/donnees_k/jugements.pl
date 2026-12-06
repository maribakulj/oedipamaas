% Jugements d'essai (inventes) pour les tests des invariants de K : une attestation, un rejet, une contestation non
% departagee, une contestation puis son adjudication, la regle de passage, un jugement d'un autre perimetre.
jugement(j_chose, lexicalisation(wolf, '90000004-n/chose', 'wn30:90000004-n'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sens central', []).
jugement(j_bidule_rejet, lexicalisation(wolf, '90000002-n/bidule', 'wn30:90000002-n'), rejetee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sens hors du perimetre', []).
jugement(j_truc_a, lexicalisation(wolf, '90000003-n/trucmuche', 'wn30:90000003-n'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'premier avis', []).
jugement(j_truc_r, lexicalisation(wolf, '90000003-n/trucmuche', 'wn30:90000003-n'), rejetee, personne(relectrice_b), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'avis contraire', []).
jugement(j_machin_a, lexicalisation(wolf, '90000002-n/machin', 'wn30:90000002-n'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'premier avis', []).
jugement(j_machin_r, lexicalisation(wolf, '90000002-n/machin', 'wn30:90000002-n'), rejetee, personne(relectrice_b), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'avis contraire', []).
jugement(j_machin_adj, lexicalisation(wolf, '90000002-n/machin', 'wn30:90000002-n'), attestee, personne(adjudicatrice), adjudication, iconographie_fr, guide_0_1, '2026-11-29', 'depart des deux avis', [j_machin_a, j_machin_r]).
jugement(j_regle, regle('regle:hyperonymie_vers_inclusion_0_1'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'regle de passage de l essai', []).
jugement(j_dist_paris, distinction('k:paris_berger', 'k:paris_ville'), attestee, personne(relectrice_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'meme cle de recherche sans diacritique du noyau, deux individus', []).
