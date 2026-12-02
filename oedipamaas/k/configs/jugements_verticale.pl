% Les jugements de la première verticale, écrits à la main, en ajout seul (INV-J1).
% jugement(Etiquette, Selecteur, Statut, Source, Methode, Perimetre, Version, Date, Justification, CitesParEtiquette)
% Ce sont des jugements d'essai : leurs sources (`fixture_*`) sont des relecteurs de test, pas des personnes. Un jugement
% s'ajoute ; on n'en retire ni n'en modifie aucun. Le qualifier remplace les étiquettes par des empreintes de contenu.

% une attestation : le français « lion » désigne le lion (félin)
jugement(j_lion, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens iconographique central : le roi des animaux', []).
jugement(j_lion_b, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'second avis concordant', []).
jugement(j_felin_mot, lexicalisation(wolf, '02127808-n/félin', 'wn30:02127808-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'félin désigne bien le synset des grands félins', []).
jugement(j_dragon_myth, lexicalisation(wolf, '09494388-n/dragon', 'wn30:09494388-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'le dragon des bestiaires', []).

% « lion » et « félin » : TOUS leurs sens réels sont attestés (WordNet, WOLF et DBnary), jamais rejetés pour rendre le mot monosémique
% (§ 7.1 : un jugement d'essai ne dit que ce qui est vrai des ressources). Le mot reste donc polysémique pour le noyau : « un lion »
% fonde une hypothèse de sens (le sens de célébrité n'atteint pas « félin »), et « pas de lion » ne réfute rien.
jugement(j_lion_celebrite, lexicalisation(wolf, '10265070-n/lion', 'wn30:10265070-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens figuré réel : WordNet « lion, social lion » (une célébrité), Wiktionnaire « homme en vue, célèbre »', []).
% DBnary propose les mêmes sens par le pivot de la traduction anglaise : ses lexicalisations proposées pour « lion » et « félin » sont jugées
% aussi, car tout l'inventaire du mot doit être attesté ou rejeté (§ 7.1, règle 2)
jugement(j_db_lion1_lion, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:02129165-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'Wiktionnaire, sens 1 : grand félin (Panthera leo)', []).
jugement(j_db_lion1_celebrite, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:10265070-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'Wiktionnaire, sens 5 : (sens figuré) homme en vue, célèbre', []).
% deux lexicalisations vraiment fausses, rejetées avec leur raison : l'entrée « Lion » (nom 2) du Wiktionnaire est un membre d'un Lions
% Club ; le pivot de la traduction anglaise « Lion » l'aligne à tort sur l'animal et sur la célébrité
jugement(j_db_Lion2_lion, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/Lion__nom__2', 'wn30:02129165-n'), rejetee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'faux : Lion (nom 2) est un membre d un Lions Club, pas l animal', []).
jugement(j_db_Lion2_celebrite, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/Lion__nom__2', 'wn30:10265070-n'), rejetee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'faux : membre d un Lions Club, pas une célébrité', []).
jugement(j_db_felin, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/félin__nom__1', 'wn30:02120997-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'le synset générique des félins (Wiktionnaire : mammifère de la famille des félidés)', []).
jugement(j_felin_generique, lexicalisation(wolf, '02120997-n/félin', 'wn30:02120997-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'félin désigne aussi le synset générique des félins', []).

% « licorne » : l'exemple d'un mot que TOUTES les ressources importées rendent monosémique (un seul synset, 10737964, en WordNet, en WOLF
% et en DBnary) : toutes ses lexicalisations sont attestées, sans aucun rejet ; il est visible du noyau, et ses conclusions sont certaines.
jugement(j_licorne_minuscule, lexicalisation(wolf, '10737964-n/licorne', 'wn30:10737964-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'l animal imaginaire : le seul sens de licorne dans WordNet, WOLF et DBnary', []).
jugement(j_licorne_majuscule, lexicalisation(wolf, '10737964-n/Licorne', 'wn30:10737964-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'la même forme avec une majuscule (collision de clés INV-N1, un seul sens)', []).
jugement(j_licorne_dbnary, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/licorne__nom__1', 'wn30:10737964-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'Wiktionnaire : animal fabuleux à une corne', []).

% une lexicalisation vraiment fausse de WOLF, rejetée avec sa raison (un rejet n'établit aucune disjonction) : « ai » désigne le paresseux,
% non l'aigle
jugement(j_wolf_ai, lexicalisation(wolf, '01613294-n/ai', 'wn30:01613294-n'), rejetee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'faux : « ai » est le paresseux (Bradypus), une erreur de WOLF', []).

% « dragon » : le sens de personne (WordNet « dragon, tartar » ; Wiktionnaire « personne autoritaire, acariâtre ») est un sens réel : attesté.
jugement(j_dragon_pers, lexicalisation(wolf, '10029729-n/dragon', 'wn30:10029729-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens figuré réel (une personne acariâtre) ; le dragon des bestiaires est un autre sens attesté', []).

% une contestation, puis son adjudication : « agneau » désigne l'agneau (jeune mouton)
jugement(j_agneau_a, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'l agneau symbolique', []).
jugement(j_agneau_r, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), rejetee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'confondu avec la viande d agneau', []).
jugement(j_agneau_adj, lexicalisation(wolf, '02412440-n/agneau', 'wn30:02412440-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-11-29', 'le synset est l animal : la viande a son propre synset', [j_agneau_a, j_agneau_r]).

% une contestation non adjudiquée : « aigle » désigne l'oiseau
jugement(j_aigle_a, lexicalisation(wolf, '01613294-n/aigle', 'wn30:01613294-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'l oiseau', []).
jugement(j_aigle_r, lexicalisation(wolf, '01613294-n/aigle', 'wn30:01613294-n'), rejetee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'préférer le synset de l emblème', []).

% un jugement d'un autre périmètre ne s'applique pas
jugement(j_serpent_autre, lexicalisation(wolf, '01726692-n/serpent', 'wn30:01726692-n'), attestee, personne(fixture_a), relecture_de_test,
         autre_perimetre, guide_0_1, '2026-11-29', 'valable pour un autre périmètre seulement', []).

% la règle de passage est une connaissance qualifiée
jugement(j_regle, regle('regle:hyperonymie_vers_inclusion_0_1'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'règle de passage de la verticale, avec ses contre-exemples', []).

% l'alias et les distinctions entre individus (identifiants), attestés
jugement(j_alias_jerome, alias('k:jerome', 'k:hieronymus'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'saint Jérôme et Hieronymus : le même saint', []).
jugement(j_dist_jerome, distinction('k:jerome', 'k:jerome_de_prague'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'deux personnes', []).
jugement(j_dist_paris, distinction('k:paris_berger', 'k:paris_ville'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'le berger troyen et la ville : même clé, deux individus', []).
jugement(j_alias_paris_alexandros, alias('k:paris_berger', 'k:alexandros'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'Pâris est aussi appelé Alexandros', []).
