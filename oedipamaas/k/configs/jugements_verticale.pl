% Les jugements de la première verticale, écrits à la main, en ajout seul (INV-J1).
% jugement(Etiquette, Selecteur, Statut, Source, Methode, Perimetre, Version, Date, Justification, CitesParEtiquette)
% Ce sont des jugements d'essai : leurs sources (`fixture_*`) sont des relecteurs de test, pas des personnes. Un jugement
% s'ajoute ; on n'en retire ni n'en modifie aucun. Le qualifier remplace les étiquettes par des empreintes de contenu.

% --- les textes de la seconde passe, rétablis tels quels (INV-J1), AVANT les jugements qui les citent ----------------------------------------------------------------
% Quatre jugements de la seconde passe de correction avaient été réécrits en place : leur texte d'origine est rétabli ici, sans
% changement, et les jugements corrigés plus bas le citent. Un jugement dont le texte change est un autre jugement.
jugement(j_orig3_licorne_minuscule, lexicalisation(wolf, '10737964-n/licorne', 'wn30:10737964-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'l animal imaginaire : le seul sens de licorne dans WordNet, WOLF et DBnary', []).
jugement(j_orig3_licorne_majuscule, lexicalisation(wolf, '10737964-n/Licorne', 'wn30:10737964-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'la même forme avec une majuscule (collision de clés INV-N1, un seul sens)', []).
jugement(j_orig3_licorne_dbnary, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/licorne__nom__1', 'wn30:10737964-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'Wiktionnaire : animal fabuleux à une corne', []).
jugement(j_orig3_wolf_ai, lexicalisation(wolf, '01613294-n/ai', 'wn30:01613294-n'), rejetee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'faux : « ai » est le paresseux (Bradypus), une erreur de WOLF', []).

% une attestation : le français « lion » désigne le lion (félin)
jugement(j_lion, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens iconographique central : le roi des animaux', []).
jugement(j_lion_b, lexicalisation(wolf, '02129165-n/lion', 'wn30:02129165-n'), attestee, personne(fixture_b), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'second avis concordant', []).
jugement(j_felin_mot, lexicalisation(wolf, '02127808-n/félin', 'wn30:02127808-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'félin désigne bien le synset des grands félins', []).
jugement(j_dragon_myth, lexicalisation(wolf, '09494388-n/dragon', 'wn30:09494388-n'), attestee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'le dragon des bestiaires', []).

% « lion » et « félin » : les sens réels jugés ici (WordNet, WOLF et DBnary) sont attestés, jamais rejetés pour rendre le mot monosémique
% (§ 7.1 : un jugement d'essai ne dit que ce qui est vrai des ressources). Mais l'inventaire d'une clé se calcule sur les ressources lues
% EN ENTIER, pas sur l'extrait (§ 7.1, règle 2) : « lion » et « félin » ont d'autres sens hors de l'extrait (« félin » en 00901476-n dans
% WOLF), et des entrées de même clé sans lexicalisation vers un concept de K (« Lion » nom propre, « Lion » nom 1 de DBnary). Aucun
% de ces sens n'est attesté : les deux mots sont donc retenus, invisibles du noyau, et « un lion » comme « pas de lion » ne concluent rien.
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

% « licorne » : l'animal imaginaire (synset 10737964, en WordNet et en WOLF ; « licorne__nom__1 » en DBnary). Ces lexicalisations sont
% vraies, et attestées. Elles ne font PAS de « licorne » un mot monosémique : l'entrée DBnary « licorne__nom__1 » a quatre sens, dont
% un seul (le sens 1) est couvert par une lexicalisation attestée ; les trois autres, et l'entrée « Licorne » (nom propre), ne le sont pas. Le mot est
% donc retenu (§ 7.1, règle 2 : chaque sens d'une entrée compte pour lui-même).
% (le texte d'origine de ces trois jugements disait « le seul sens de licorne » : c'est faux. Il est rétabli plus bas, tel quel ;
% chacun des trois jugements ci-dessous le cite et le corrige)
jugement(j_licorne_minuscule, lexicalisation(wolf, '10737964-n/licorne', 'wn30:10737964-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-02', 'l animal imaginaire (synset 10737964), dans WordNet et dans WOLF ; ce n est pas le seul sens de licorne', [j_orig3_licorne_minuscule]).
jugement(j_licorne_majuscule, lexicalisation(wolf, '10737964-n/Licorne', 'wn30:10737964-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-02', 'la même forme avec une majuscule (collision de clés INV-N1) : le même animal imaginaire, et non le seul sens', [j_orig3_licorne_majuscule]).
jugement(j_licorne_dbnary, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/licorne__nom__1', 'wn30:10737964-n'), attestee,
         personne(fixture_adjudicateur), adjudication, iconographie_fr, guide_0_1, '2026-12-02',
         'Wiktionnaire, sens 1 : animal fabuleux à une corne (les trois autres sens de l entrée ne sont pas jugés ici)', [j_orig3_licorne_dbnary]).

% une lexicalisation vraiment fausse de WOLF, rejetée avec sa raison (un rejet n'établit aucune disjonction) : le paresseux s'écrit « aï »,
% et « ai » n'est pas un nom de l'aigle (WOLF aligne la forme « ai » sur le synset de l'aigle)
% (la raison d'origine, « ai est le paresseux », était inexacte : elle est rétablie plus bas, telle quelle, et corrigée par ce jugement)
jugement(j_wolf_ai, lexicalisation(wolf, '01613294-n/ai', 'wn30:01613294-n'), rejetee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-02', 'faux : le paresseux s écrit « aï », et « ai » n est pas un nom de l aigle (une erreur de WOLF)', [j_orig3_wolf_ai]).

% « dragon » : le sens de personne (WordNet « dragon, tartar » ; Wiktionnaire « personne autoritaire, acariâtre ») est un sens réel : attesté.
% (Il avait été rejeté le 29/11, à tort : ce rejet est rétabli plus bas, avec les autres, et corrigé par une adjudication.)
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

% --- l'historique rétabli (INV-J1) ----------------------------------------------------------------------------------------------
% Sept jugements du 29/11 avaient disparu de ce fichier lors d'une correction, et le K qui les portait a été réécrit : ils sont
% rétablis ici TELS QUELS (même contenu, donc même empreinte), dans l'ordre de leur sortie d'origine, et jamais retirés. Trois sont
% des rejets de sens RÉELS (« lion » : le sens de célébrité, en WOLF et en DBnary ; « dragon » : le sens de personne) : ils étaient
% faux, et le restent dans l'historique. Les adjudications qui suivent les citent, avec le jugement d'attestation qui les contredit,
% et les corrigent. Un jugement ne se réécrit pas : il est corrigé par un jugement qui le cite.
jugement(j_orig_db_lion1_celebrite_rejet, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:10265070-n'), rejetee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'sens figuré', []).
jugement(j_orig_db_Lion2_celebrite, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/Lion__nom__2', 'wn30:10265070-n'), rejetee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', idem, []).
jugement(j_orig_lion_celebrite_rejet, lexicalisation(wolf, '10265070-n/lion', 'wn30:10265070-n'), rejetee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens figuré (une célébrité), hors du périmètre iconographique', []).
jugement(j_orig_db_felin, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/félin__nom__1', 'wn30:02120997-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'le synset générique des félins', []).
jugement(j_orig_db_Lion2_lion, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/Lion__nom__2', 'wn30:02129165-n'), rejetee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'l entrée Lion (nom 2) n est pas l animal', []).
jugement(j_orig_dragon_pers_rejet, lexicalisation(wolf, '10029729-n/dragon', 'wn30:10029729-n'), rejetee, personne(fixture_a), relecture_de_test,
         iconographie_fr, guide_0_1, '2026-11-29', 'sens de personne, hors du périmètre iconographique', []).
jugement(j_orig_db_lion1_lion, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:02129165-n'), attestee,
         personne(fixture_a), relecture_de_test, iconographie_fr, guide_0_1, '2026-11-29', 'le même sens que WOLF', []).

% les adjudications qui citent et corrigent les trois rejets de sens réels : un sens réel ne se rejette pas (§ 7.1)
jugement(j_adj_lion_celebrite_wolf, lexicalisation(wolf, '10265070-n/lion', 'wn30:10265070-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-02',
         'le rejet cité est une erreur : le sens de célébrité est un sens réel de « lion » (WordNet « lion, social lion ») ; un sens réel ne se rejette pas',
         [j_orig_lion_celebrite_rejet, j_lion_celebrite]).
jugement(j_adj_db_lion1_celebrite, lexicalisation(dbnary_fr, 'http://kaiko.getalp.org/dbnary/fra/lion__nom__1', 'wn30:10265070-n'), attestee,
         personne(fixture_adjudicateur), adjudication, iconographie_fr, guide_0_1, '2026-12-02',
         'le rejet cité est une erreur : le sens 5 de « lion » au Wiktionnaire (homme en vue, célèbre) est un sens réel ; un sens réel ne se rejette pas',
         [j_orig_db_lion1_celebrite_rejet, j_db_lion1_celebrite]).
jugement(j_adj_dragon_pers, lexicalisation(wolf, '10029729-n/dragon', 'wn30:10029729-n'), attestee, personne(fixture_adjudicateur), adjudication,
         iconographie_fr, guide_0_1, '2026-12-02',
         'le rejet cité est une erreur : « dragon » désigne aussi une personne acariâtre (WordNet « dragon, tartar ») ; un sens réel ne se rejette pas',
         [j_orig_dragon_pers_rejet, j_dragon_pers]).
