% Les jugements de la configuration de la CI (oedipamaas/k/configs/ci.pl), écrits à la main.
% jugement(Etiquette, Selecteur, Statut, Source, Methode, Perimetre, Version, Date, Justification, CitesParEtiquette)
% Ce sont des jugements D'ESSAI : leurs sources (`fixture_*`) sont des relecteurs de test, pas des personnes, et le K construit porte
% donc usage(tests). Ils ne disent rien de la justesse des connaissances ; ils font passer à la chaîne chacune de ses règles de
% qualification (attestation concordante, rejet, contestation, adjudication, autre périmètre) sur de vraies lignes de WOLF et de DBnary.
% Aucun mot de ces extraits n'a tous ses sens attestés par ces jugements : chaque mot attesté reste un mot retenu (§ 7.1, règle 2). Depuis la 0.4
% (NOYAU_0_4.md, point 10), un mot retenu garde ses sens attestés : lion, félin, licorne et agneau (par adjudication) ont donc un sens français visible,
% et lui seul ; aucun autre sens français n'est visible (tests/plunit/test_k_ci.pl).

% une attestation, avec un second avis concordant : le français « lion » désigne le lion (félin)
jugement(j_lion, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'sens iconographique central : le roi des animaux', []).
jugement(j_lion_b, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'second avis concordant', []).
jugement(j_felin, lexicalisation(wolf, '02127808-n/félin', 'wn30:02127808-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'félin désigne bien le synset des grands félins', []).
jugement(j_db_lion1_lion, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:02129165-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-12-06', 'Wiktionnaire, sens 1 : grand félin (Panthera leo)', []).

% « licorne » : l'animal imaginaire (synset 10737964, en WordNet et en WOLF ; « licorne__nom__1 » en DBnary). Vrai, et attesté ; cela ne
% fait PAS de « licorne » un mot monosémique : l'entrée DBnary a quatre sens, dont un seul est couvert (§ 7.1, règle 2).
jugement(j_licorne, lexicalisation(wolf, '10737964-n/licorne', 'wn30:10737964-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'l animal imaginaire : un sens de licorne, dans WordNet et dans WOLF', []).
jugement(j_licorne_dbnary, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/licorne__nom__1', 'wn30:10737964-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-12-06', 'Wiktionnaire, sens 1 : animal fabuleux à une corne', []).

% une lexicalisation vraiment fausse de WOLF, rejetée avec sa raison (un rejet n'établit aucune disjonction) : « ai » est une forme du
% paresseux (aï), et WOLF l'aligne aussi sur le synset de l'aigle
jugement(j_wolf_ai, lexicalisation(wolf, '01613294-n/ai', 'wn30:01613294-n'), rejetee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'faux : « ai » n est pas un nom de l aigle (une erreur de WOLF)', []).

% une contestation, puis son adjudication : « agneau » désigne l'agneau (jeune mouton)
jugement(j_agneau_a, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'l agneau symbolique', []).
jugement(j_agneau_r, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), rejetee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'confondu avec la viande d agneau', []).
jugement(j_agneau_adj, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-06', 'le synset est l animal : la viande a son propre synset', [j_agneau_a, j_agneau_r]).

% une contestation non adjudiquée : « aigle » désigne l'oiseau
jugement(j_aigle_a, lexicalisation(wolf, '01613294-n/aigle', 'wn30:01613294-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'l oiseau', []).
jugement(j_aigle_r, lexicalisation(wolf, '01613294-n/aigle', 'wn30:01613294-n'), rejetee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'préférer le synset de l emblème', []).

% un jugement d'un autre périmètre ne s'applique pas
jugement(j_serpent_autre, lexicalisation(wolf, '01726692-n/serpent', 'wn30:01726692-n'), attestee, personne(fixture_a), relecture_de_test,
         autre_perimetre, guide_0_1, '2026-12-06', 'valable pour un autre périmètre seulement', []).

% la règle de passage est une connaissance qualifiée
jugement(j_regle, regle('regle:hyperonymie_vers_inclusion_0_1'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-12-06', 'règle de passage de la CI, avec ses contre-exemples', []).
