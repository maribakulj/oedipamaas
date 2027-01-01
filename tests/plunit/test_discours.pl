/*  Ce qu'une notice dit de l'œuvre sans le montrer : docs/DISCOURS_SUR_L_OEUVRE.md 1.4, options
    OEDIPAMAAS_SURETE : discours (D2, D3, D4) et recit_passe (D1). Tests écrits d'après la seule spécification, par un autre agent que l'implémenteur.
    Aucune valeur attendue ne vient d'une sortie du moteur. Les phrases sont inventées ; les analyses
    (donnees_portee/arbres_discours.pl) sont celles d'UDPipe, recopiées telles quelles.

    CE QUE LES TESTS LISENT DANS LA SPÉCIFICATION
      - « retiré » : portee represente devient non_ancre, « et rien d'autre ». Un nom que le lecteur de base met déjà
        ailleurs que dans « represente » (matières en portee oeuvre) reste tel quel ; une assertion niée aussi.
      - « avec ses propriétés » : les propriétés et les noms (nom/4) de l'entité du mot suivent l'entité.
      - L'ancre (§ 1) : ce que l'ancrage restreint garde « represente » (lecture en genre notice) reste « represente »
        sous l'option (D1 à D3 ; D4 ne regarde pas l'ancre).
      - § 3, « sans l'option » : donnees_portee/sorties_sans_discours.pl (lecteur d'avant l'option).

    PHRASES DE LA SPÉCIFICATION que l'analyse réelle d'UDPipe ne porte pas comme la clause le suppose (voir
    specification_non_observable ci-dessous) : « Dessin au crayon » (« Dessin » en ADV, racine « crayon »), « Fusain
    sur papier » (« Fusain » en ADV, racine « papier ») ; dans les deux, crayon et papier sont déjà en portee oeuvre
    dans la lecture de base : rien n'y est observable. Une variante observable est testée à côté. « il bénit » et
    « elle saisit » sont analysés au présent : ils ne mettent pas à l'épreuve la correction, que « Un moine bénit la
    foule », « Le Christ guérit un malade » et « Le chevalier ensevelit le mort » (analysés au passé) portent.

    NON TESTÉ, parce que la spécification ne tranche pas : « vit » (voir) ; les mots étiquetés PROPN dans une fiche
    technique ; le sens retenu pour la racine « metal » (un complément « bronze » : les alliages sont ou non dessous) ;
    « Cette lettre » (WOLF donne à « lettre » un sens de personne, qui l'exclut de D3-a ; D3-b et D3-d ne disent pas si
    un démonstratif les vaut) ; le sort d'un complément non ancré d'un objet ancré (D3-c, « fan ») ; « stands near the
    painting » (X2 ne le tient pas pour l'œuvre désignée) ; les hyponymes de la danse.

    PRÉREQUIS. Les tests de l'effet demandent OEDIPAMAAS_BASE (wordnet.qlf, ressources.qlf : WordNet 3.0 et WOLF) ;
    sans elle ils sont SAUTÉS, avec un message. Le test du chemin du noyau demande en plus OEDIPAMAAS_UDPIPE et
    OEDIPAMAAS_MODELES. Graine du générateur : fixée, et variable par OEDIPAMAAS_GRAINE_DISCOURS.  */
:- use_module(aide_portee).
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

:- use_module(library(process)).
:- use_module(library(readutil)).
:- encoding(utf8).

% --- les données ------------------------------------------------------------------------------------------------------

:- dynamic cas_disc/4, reference_sans/3.

:- prolog_load_context(directory, D), asserta(dossier_discours(D)),
   atomic_list_concat([D, '/donnees_portee/arbres_discours.pl'], F1),
   atomic_list_concat([D, '/donnees_portee/sorties_sans_discours.pl'], F2),
   forall(member(F, [F1, F2]),
          setup_call_cleanup(open(F, read, S, [encoding(utf8)]),
                             ( repeat, read_term(S, T, []),
                               (   T == end_of_file -> !
                               ;   T = cas(I, La, Tx, Ps) -> assertz(cas_disc(I, La, Tx, Ps)), fail
                               ;   T = ref(I2, L, Fs) -> assertz(reference_sans(I2, L, Fs)), fail ) ),
                             close(S))).

base_la(B) :-
    getenv('OEDIPAMAAS_BASE', B), B \== '',
    directory_file_path(B, 'wordnet.qlf', W), exists_file(W),
    directory_file_path(B, 'ressources.qlf', R), exists_file(R).

charger_base_si_possible :-
    (   base_la(B)
    ->  forall(member(F, ['wordnet.qlf', 'ressources.qlf']),
               ( directory_file_path(B, F, C), load_files(C, [redefine_module(true)]) )),
        directory_file_path(B, 'noms_joints_index.pl', J),
        ( exists_file(J) -> load_files(J, [redefine_module(true)]) ; true )
    ;   format(user_error,
               "test_discours : SAUTÉ (les groupes de l'effet : OEDIPAMAAS_BASE absente ou sans wordnet.qlf / ressources.qlf)~n",
               [])
    ).
:- initialization(charger_base_si_possible).

% --- les lectures -----------------------------------------------------------------------------------------------------

genre_de(description, description, par_construction).
genre_de(notice, notice, requis).
genre_de(cartel, cartel, requis).
genre_de(savant, savant, requis).

% lire(+Options de OEDIPAMAAS_SURETE, +Genre, +Id, -Faits)
% (gardée en mémoire : relue par beaucoup de tests)
:- dynamic lecture_gardee/4.
lire_d(Os, Genre, Id, Fs) :-
    (   lecture_gardee(Os, Genre, Id, F) -> Fs = F
    ;   genre_de(Genre, G, A), once(cas_disc(Id, La, T, Ps)),
        lire_analyse(Os, La, G-A, T, Ps, Fs),
        assertz(lecture_gardee(Os, Genre, Id, Fs)) ).

sans(Id, Fs) :- lire_d([], description, Id, Fs).
disc(Id, Fs) :- lire_d([discours, recit_passe], description, Id, Fs).

% --- les assertions d'un mot ------------------------------------------------------------------------------------------

occurrence(Texte, Mot, K, D, F) :-
    atom_length(Mot, L),
    findall(D0-F0, ( sub_atom(Texte, D0, L, _, Mot), F0 is D0 + L, mot_entier(Texte, D0, F0) ), Os),
    nth1(K, Os, D-F).
mot_entier(T, D, F) :-
    ( D =:= 0 -> true ; D1 is D - 1, sub_atom(T, D1, 1, _, C), \+ char_type(C, alnum) ),
    ( sub_atom(T, F, 1, _, C2) -> \+ char_type(C2, alnum) ; true ).

% l'entité ou l'événement dont le passage recouvre le mot
noeud_du_mot(Fs, Texte, M, N) :-
    ( M = Mot-K -> true ; Mot = M, K = 1 ),
    occurrence(Texte, Mot, K, D, F),
    ( member(entite(N, _, P), Fs) ; member(evenement(N, _, P), Fs) ),
    memberchk(passage(P, D2, F2), Fs), D2 < F, D < F2.

% les assertions du mot : ses entités et événements, les propriétés et les noms de ses entités
assertions_du_mot(Fs, Id, M, As) :-
    once(cas_disc(Id, _, Texte, _)),
    findall(N, noeud_du_mot(Fs, Texte, M, N), Ns0), sort(Ns0, Ns),
    findall(A, ( member(E, Ns), ( A = E ; member(propriete(A, E, _, _), Fs) ; member(nom(A, E, _, _), Fs) ) ), As0),
    sort(As0, As).

portee_de(Fs, A, P) :- memberchk(portee(A, P), Fs).
niee(Fs, A) :- memberchk(polarite(A, neg), Fs).
a_represente(Fs, As) :- member(A, As), portee_de(Fs, A, represente), \+ niee(Fs, A), !.

% =====================================================================================================================
% Les cas : retire(Règle, Id, Mots), garde(Règle, Id, Mots), ancre(Règle, Id, Mots)
% =====================================================================================================================

:- discontiguous retire/3, garde/3, ancre/3.

% --- D1, le récit ---
retire(d1, d1_tombe_fr,      ['roi', 'tombé', 'cheval']).
retire(d1, d1_parti_fr,      ['roi', 'parti', 'ville']).
retire(d1, d1_arrive_fr,     ['homme', 'arrivé', 'chien']).
retire(d1, d1_mort_fr,       ['moine', 'mort', 'cellule']).
retire(d1, d1_entre_fr,      ['homme', 'entré', 'maison']).
retire(d1, d1_ne_fr,         ['enfant', 'né', 'étable']).
retire(d1, d1_pron_fr,       ['femme', 'fontaine']).                  % pronominal (« s'est assise »)
retire(d1, d1_pron2_fr,      ['servante', 'feu']).
retire(d1, d1_pron3_fr,      ['anges', 'approchés', 'berceau']).
retire(d1, d1_abeni_fr,      ['moine', 'béni', 'foule']).              % avoir + participe
retire(d1, d1_tue_fr,        ['homme', 'tué', 'lion']).
retire(d1, d1_benissait_fr,  ['moine', 'bénissait', 'foule']).
retire(d1, d1_saisirent_fr,  ['soldats', 'saisirent', 'prisonnier']).  % -ir au pluriel : passé
retire(d1, d1_mourut_fr,     ['reine', 'mourut']).                     % -ir, pas une forme en -it
retire(d1, d1_prit_fr,       ['roi', 'prit', 'épée']).                 % forme en -it d'un infinitif en -re
retire(d1, d1_montait_fr,    ['roi', 'montait', 'cheval']).
retire(d1, d1_rode_en,       ['king', 'rode', 'horse']).
retire(d1, d1_killed_en,     ['soldier', 'killed', 'lion']).
retire(d1, d1_crucified_en,  ['Peter']).                              % avec sa propriété « crucified »
retire(d1, d1_peintre_fr,    ['Tovan', 'parti', 'ville']).
retire(d1, d1_ancre_fr,      ['cerf', 'tué']).                         % non ancrés d'une phrase ancrée
retire(d1, d1_ancre_en,      ['stag', 'killed']).
retire(d1, d1_montrait_fr,   ['montrait']).
retire(d1, d1_showed_en,     ['showed']).
retire(d1, d1_neg_fr,        ['roi']).                                 % l'assertion niée, voir negation_intacte
retire(d1, d1_neg_en,        ['king']).
retire(d1, d1_neg_avoir_fr,   ['soldat', 'lion']).                     % sujet et objet d'un passé nié, eux non niés
retire(d1, d1_neg_objet_en,   ['soldier', 'lion']).
retire(d1, d1_saint_en,       ['George', 'dragon']).                   % l'entité part avec son nom/4
retire(d1, d1_saint_fr,       ['Georges', 'dragon']).

garde(d1, d1_accomp_fr,      ['accompagnée', 'enfant']).               % exemple de la spécification (passif présent)
garde(d1, d1_accomp2_fr,     ['femme', 'accompagnée', 'enfant']).
garde(d1, d1_entoure_fr,     ['saint', 'entouré', 'anges']).
garde(d1, d1_assise_fr,      ['femme', 'puits']).
garde(d1, d1_gardee_fr,      ['porte', 'gardée', 'soldat']).
garde(d1, d1_benit_fr,       ['bénit', 'foule']).                      % exemple : « il bénit »
garde(d1, d1_saisit_fr,      ['saisit', 'épée']).                      % exemple : « elle saisit »
garde(d1, d1_benit_pp_fr,    ['moine', 'bénit', 'foule']).             % analysé au passé : la correction
garde(d1, d1_guerit_fr,      ['Christ', 'guérit', 'malade']).
garde(d1, d1_ensevelit_fr,   ['chevalier', 'ensevelit', 'mort']).
garde(d1, d1_monte_fr,       ['roi', 'monte', 'cheval']).
garde(d1, d1_rides_en,       ['king', 'rides', 'horse']).
garde(d1, d1_kills_en,       ['soldier', 'kills', 'lion']).
garde(d1, d1_haskilled_en,   ['man', 'killed', 'lion']).               % « reprise telle quelle » : present perfect
garde(d1, d1_crowned_en,     ['man', 'crowned', 'angel']).
garde(d1, d1_surrounded_en,  ['king', 'surrounded', 'soldiers']).
garde(d1, d1_partit_fr,      ['roi', 'partit', 'ville']).              % 1.1 : toute forme en -it d'un infinitif en -ir
garde(d1, d1_ouvrit_fr,      ['roi', 'ouvrit', 'porte']).
garde(d1, d1_couvrit_fr,     ['soldat', 'couvrit', 'mort']).
% 1.2 : « -it » d'un infinitif en « -ire » (grammaire du français : pas de pendant anglais)
retire(d1, d1_mit_fr,        ['roi', 'mit', 'couronne']).             % « mettre » : ni -ir ni -ire
retire(d1, d1_ecrivirent_fr, ['moines', 'écrivirent', 'lettre']).      % pluriel : pas une forme en -it
garde(d1, d1_ecrivit_fr,     ['moine', 'écrivit', 'lettre']).
garde(d1, d1_conduisit_fr,   ['ange', 'conduisit', 'enfant']).
% 1.4 : un récit (D1) puis un objet désigné (D3-a) dans le même texte
retire(d1, mix_en,           ['soldier', 'killed', 'lion']).
retire(d1, mix_fr,           ['soldat', 'tua', 'lion']).
retire(d3a, mix_en,          ['cup']).
retire(d3a, mix_fr,          ['coupe']).
garde(d3a, mix_en,           ['rose']).
garde(d3a, mix_fr,           ['rose']).
% 1.3 : en anglais, après un nom commun sans déterminant, la forme en -ed est un participe de titre
garde(d1, d1_artists_en,     ['Artists', 'studio']).                   % exemple : « Artists worked » (on retire moins)
garde(d1, d1_soldiers_en,    ['Soldiers', 'lion']).
retire(d1, d1_thewoman_en,   ['woman', 'bed']).                        % avec déterminant : une phrase au passé
retire(d1, d1_thesoldiers_en, ['soldiers', 'fire']).
retire(d1, d1_elmer_en,      ['Elmer', 'bed']).                        % nom propre absent des noms communs
retire(d1, d1_delorme_en,    ['Delorme', 'lion']).
retire(d1, d1_slew_en,       ['Soldiers', 'lion']).                    % passé qui n'est pas en -ed

ancre(d1, d1_ancre_fr,       ['homme']).
ancre(d1, d1_ancre_en,       ['man']).
ancre(d1, d1_montrait_fr,    ['cerf']).
ancre(d1, d1_showed_en,      ['stag']).

% --- D2, le praticien nommé ---
retire(d2, d2_des_en,        ['artist']).                              % désigné
retire(d2, d2_des_fr,        ['artiste']).
retire(d2, d2_dem_en,        ['artist']).
retire(d2, d2_dem_fr,        ['artiste']).
retire(d2, d2_famous_en,     ['artist']).                              % avec ses propriétés
retire(d2, d2_famous_fr,     ['artiste']).
retire(d2, d2_appos_en,      ['draftsman']).                           % « X, a master draftsman » (apposition)
retire(d2, d2_appos_fr,      ['dessinateur']).
retire(d2, d2_appos2_en,     ['painter']).                             % apposition dans l'autre sens
retire(d2, d2_appos2_fr,     ['peintre']).
retire(d2, d2_compound_en,   ['artist']).                              % compound, sans déterminant
retire(d2, d2_british_en,    ['artist']).                              % « the British artist X »
retire(d2, d2_british_fr,    ['artiste']).
retire(d2, d2_attr_en,       ['artist']).                              % « X is an artist »
retire(d2, d2_attr_fr,       ['sculpteur']).
retire(d2, d2_as_en,         ['printmaker']).                          % as / comme / en tant que
retire(d2, d2_as2_en,        ['sculptor']).
retire(d2, d2_comme_fr,      ['photographe']).
retire(d2, d2_entantque_fr,  ['peintre']).
retire(d2, d2_photo_en,      ['sculptor']).                            % nom propre ancré, praticien non

garde(d2, d2_indef_en,       ['artist', 'horse']).                     % indéfini, sans nom propre
garde(d2, d2_indef_fr,       ['artiste', 'chien']).
garde(d2, d2_chevalet_fr,    ['peintre', 'chevalet']).                 % exemple : « Un peintre à son chevalet »
garde(d2, d2_easel_en,       ['painter', 'easel']).
garde(d2, d2_man_as_en,      ['man', 'painter']).                      % « as » sans nom propre sujet
garde(d2, d2_homme_comme_fr, ['homme', 'peintre']).
garde(d2, d2_watches_en,     ['painter', 'Tovan']).                    % objet : pas un groupe avec le nom propre
garde(d2, d2_conj_fr,        ['peintre', 'Delorme']).                  % coordination : pas dans la liste de D2
garde(d2, d2_musician_en,    ['musician', 'Tovan']).                   % hyponyme d'artist hors des racines
garde(d2, d2_musicien_fr,    ['musicien', 'Delorme']).
garde(d2, d2_fisher_en,      ['fisherman', 'Tovan']).
garde(d2, d2_pecheur_fr,     ['pêcheur', 'Delorme']).
% « Le nom seul est retiré » : le nom propre reste
garde(d2, d2_appos_en,       ['Tovan', 'dog']).
garde(d2, d2_appos_fr,       ['Tovan', 'chien']).
garde(d2, d2_appos2_en,      ['Tovan', 'dog']).
garde(d2, d2_appos2_fr,      ['Delorme', 'chien']).
garde(d2, d2_compound_en,    ['Tovan', 'dog']).
garde(d2, d2_british_fr,     ['Delorme', 'chien']).
garde(d2, d2_attr_en,        ['Tovan']).
garde(d2, d2_attr_fr,        ['Delorme']).
garde(d2, d2_as_en,          ['Tovan']).
garde(d2, d2_comme_fr,       ['Delorme']).
garde(d2, d2_photo_en,       ['Tovan']).
garde(d2, d2_des_en,         ['horse']).
garde(d2, d2_des_fr,         ['chien']).

ancre(d2, d2_image_en,       ['artist']).                              % exemple : « This image depicts … »
ancre(d2, d2_gravure_fr,     ['peintre']).
ancre(d2, d2_voit_fr,        ['artiste']).
ancre(d2, d2_shows_en,       ['artist']).
% 1.2 : possédé
retire(d2, d2_possede_en,     ['painter']).                            % « his painter »
retire(d2, d2_possede2_en,    ['sculptor']).                           % « her sculptor »
retire(d2, d2_possede_fr,     ['peintre']).                            % « son peintre »
% 1.2 : « compound d'un nom propre » ; le nom propre complément ne fait pas un groupe
retire(d2, d2_parisx_en,      ['painter']).                            % « Paris painter Elmer Tovan »
garde(d2, d2_parisx_en,       ['Tovan', 'dog']).
garde(d2, d2_paris_en,        ['painter']).                            % exemple : « a Paris painter »
garde(d2, d2_rome_en,         ['engraver']).
garde(d2, d2_london_en,       ['sculptor']).
garde(d2, d2_venise_fr,       ['peintre']).
% 1.2 : « as » / « comme » d'un verbe qui a un objet (le modèle)
garde(d2, d2_asobj_en,        ['sculptor', 'brother']).                % exemple : « Anna paints her brother as a sculptor »
garde(d2, d2_asobj_fr,        ['sculpteur', 'frère']).
garde(d2, d2_asobj2_en,       ['painter', 'child']).
garde(d2, d2_asobj2_fr,       ['peintre', 'enfant']).
ancre(d2, d2_comme2_fr,      ['illustrateur']).                       % « est présenté comme » : l'ancre l'emporte (§ 1)

% --- D3, l'objet désigné ---
% D3-a : démonstratif et sens d'artefact ou d'écrit
retire(d3a, d3a_cup_en,       ['cup']).                                % exemple : « this cup »
retire(d3a, d3a_assiette_fr,  ['assiette']).                           % exemple : « cette assiette »
retire(d3a, d3a_inscr_en,     ['inscription']).                        % écrit seulement
retire(d3a, d3a_inscr_fr,     ['inscription']).
retire(d3a, d3a_neg_en,       ['cup']).
garde(d3a, d3a_cup_en,        ['lion']).
garde(d3a, d3a_assiette_fr,   ['lion']).
garde(d3a, d3a_indef_en,      ['cup'-1, 'cup'-2, 'rose', 'table']).    % déjà apparu avec un indéfini
garde(d3a, d3a_indef_fr,      ['coupe'-1, 'coupe'-2, 'rose', 'table']).
garde(d3a, d3a_lion_en,       ['lion', 'tree']).                       % ni artefact ni écrit
garde(d3a, d3a_lion_fr,       ['lion', 'arbre']).
garde(d3a, d3a_woman_en,      ['woman', 'book']).
garde(d3a, d3a_moine_fr,      ['moine', 'route']).
garde(d3a, d3a_dog_en,        ['dog', 'tree']).                       % 1.1 : sens d'animal (« this dog »)
garde(d3a, d3a_chien_fr,      ['chien', 'arbre']).
garde(d3a, d3a_man_en,        ['man', 'rose']).                        % 1.1 : sens de personne
garde(d3a, d3a_homme_fr,      ['homme', 'rose']).
garde(d3a, d3a_portrait_en,   ['portrait', 'lion']).                   % nom de pont
garde(d3a, d3a_image_fr,      ['image', 'lion']).
ancre(d3a, d3a_photo_en,      ['cup']).
ancre(d3a, d3a_photo_fr,      ['assiette']).

% D3-b : classe oeuvre, sujet défini ou possédé, ou « each » / « chaque »
retire(d3b, d3b_sculpture_en,  ['sculpture']).                         % exemple : « the sculpture »
retire(d3b, d3b_sculpture_fr,  ['sculpture']).
retire(d3b, d3b_her_en,        ['sculptures']).                        % exemple : « her sculptures »
retire(d3b, d3b_ses_fr,        ['sculptures']).
retire(d3b, d3b_each_en,       ['statue']).                            % « each », en objet d'une action
retire(d3b, d3b_chaque_fr,     ['statue']).
retire(d3b, d3b_painting_en,   ['painting']).
retire(d3b, d3b_tableau_fr,    ['tableau']).
retire(d3b, d3b_drawing_en,    ['drawing']).                           % 1.1 : la forme, le lemme étant « draw »
retire(d3b, d3b_herdrawing_en, ['drawing']).
garde(d3b, d3b_sculpture2_en,  ['sculpture', 'garden']).               % indéfini
garde(d3b, d3b_sculpture2_fr,  ['sculpture', 'jardin']).
garde(d3b, d3b_holds_en,       ['statue', 'woman']).                   % défini, objet d'une action de figure
garde(d3b, d3b_tient_fr,       ['statue', 'femme']).
garde(d3b, d3b_sculpture_en,   ['garden']).
garde(d3b, d3b_each_en,        ['woman']).
garde(d3b, d3b_painting_en,    ['lion']).
garde(d3b, d3b_tableau_fr,     ['lion']).
ancre(d3b, d3b_photo_en,       ['sculpture']).
ancre(d3b, d3b_photo_fr,       ['sculpture']).
ancre(d3b, d3a_neg2_en,        ['sculpture']).                         % « is not painted » : ancrée, et la propriété niée
garde(d3b, d3b_adrawing_en,    ['drawing', 'table']).
% 1.2 : de la classe oeuvre, avec un sens de personne ou de lieu : ne nomme pas une œuvre
garde(d3b, d3b_nu_en,          ['nude']).                              % personne
garde(d3b, d3b_nu_fr,          ['nu']).
garde(d3b, d3b_vierge_fr,      ['vierge']).
garde(d3b, d3b_paysage_en,     ['landscape']).                         % lieu
garde(d3b, d3b_paysage_fr,     ['paysage']).
garde(d3b, d3b_figure_en,      ['figure']).                            % « each », personne
garde(d3b, d3b_figure_fr,      ['figure']).
garde(d3b, d3b_danse_fr,       ['danse']).                             % 1.3 : la danse hors de la classe oeuvre
garde(d3b, d3b_dance_en,       ['dance']).

% D3-c : les compléments de classe oeuvre et leurs compound
retire(d3c, d3c_set_en,        ['set', 'paintings', 'fan']).           % exemple : « this set of fan paintings »
retire(d3c, d3c_serie_fr,      ['série', 'gravures']).
retire(d3c, d3c_apples_en,     ['set']).
retire(d3c, d3c_boite_fr,      ['boîte']).
retire(d3c, d3c_lieu_en,       ['box']).
retire(d3c, d3c_lieu_fr,       ['boîte']).
garde(d3c, d3c_set_en,         ['wall']).
garde(d3c, d3c_serie_fr,       ['table']).
garde(d3c, d3c_apples_en,      ['apples', 'table']).                   % complément hors de la classe
garde(d3c, d3c_boite_fr,       ['pommes', 'table']).
garde(d3c, d3c_lieu_en,        ['painting', 'rose']).                  % préposition de lieu
garde(d3c, d3c_lieu_fr,        ['tableau', 'rose']).
% 1.3 : le complément doit nommer une œuvre
retire(d3c, d3c_virgin_en,     ['painting']).
retire(d3c, d3c_vierge_fr,     ['tableau']).                           % exemple : « Ce tableau de la Vierge est célèbre »
retire(d3c, d3c_nude_en,       ['painting']).
retire(d3c, d3c_nu_fr,         ['tableau']).
retire(d3c, d3c_landscape_en,  ['photograph']).
retire(d3c, d3c_paysage_fr,    ['photographie']).
retire(d3c, d3c_sculpture_en,  ['photograph', 'sculpture']).
retire(d3c, d3c_sculpture_fr,  ['photographie', 'sculpture']).
retire(d3c, d3c_statue_en,     ['engraving', 'statue']).
retire(d3c, d3c_statue_fr,     ['gravure', 'statue']).
retire(d3c, d3c_dance_en,      ['painting']).
retire(d3c, d3c_danse_fr,      ['tableau']).
garde(d3c, d3c_virgin_en,      ['Virgin']).
garde(d3c, d3c_vierge_fr,      ['Vierge']).
garde(d3c, d3c_nude_en,        ['nude']).
garde(d3c, d3c_nu_fr,          ['nu']).
garde(d3c, d3c_landscape_en,   ['landscape']).
garde(d3c, d3c_paysage_fr,     ['paysage']).
garde(d3c, d3c_dance_en,       ['dance']).
garde(d3c, d3c_danse_fr,       ['danse']).
ancre(d3c, d3c_photo_en,       ['set', 'paintings']).
ancre(d3c, d3c_photo_fr,       ['série', 'gravures']).

% D3-d : les cas de l'œuvre désignée de X2, écrits non_ancre
retire(d3d, d3d_plate_en,      ['plate']).                             % sujet d'une figuration
retire(d3d, d3d_affiche_fr,    ['affiche']).
retire(d3d, d3d_admire_en,     ['frame']).                             % désigné, pas objet d'une action de figure
retire(d3d, d3d_admire_fr,     ['statue']).
retire(d3d, d3d_cadre_fr,      ['cadre']).
retire(d3d, d3d_dans_en,       ['photograph']).                        % contenant de la scène
retire(d3d, d3d_sur_fr,        ['statue']).
retire(d3d, d3d_contenant_fr,  ['fresque']).                           % contenant de la scène, en français
garde(d3d, d3d_plate_en,       ['man']).
garde(d3d, d3d_affiche_fr,     ['femme']).
garde(d3d, d3d_child_en,       ['woman', 'child']).                    % destinataire : une action de figure
garde(d3d, d3d_enfant_fr,      ['femme', 'livre', 'enfant']).
garde(d3d, d3d_tient_en,       ['frame', 'woman']).                    % objet d'une action de figure
garde(d3d, d3d_regarde_fr,     ['statue', 'femme']).
garde(d3d, d3d_foret_en,       ['forest', 'lion']).
garde(d3d, d3d_foret_fr,       ['forêt', 'lion']).
garde(d3d, d3d_dans_en,        ['lion']).
garde(d3d, d3d_sur_fr,         ['oiseau']).
garde(d3d, d3d_contenant_fr,   ['lion']).
% 1.2 : l'œuvre désignée demande un lien établi
garde(d3d, d3d_livre_ouvert_en, ['book']).                             % « The book lies open on the table »
garde(d3d, d3d_livre_ouvert_fr, ['livre']).
garde(d3d, d3d_admbook_en,     ['book']).
garde(d3d, d3d_admlivre_fr,    ['livre']).
garde(d3d, d3d_admcol_en,      ['column']).
garde(d3d, d3d_admcolonne_fr,  ['colonne']).
garde(d3d, d3d_admfruit_en,    ['fruit']).
garde(d3d, d3d_admfruits_fr,   ['fruits']).
% 1.2 : le sujet d'une figuration doit nommer une œuvre ou avoir un sens d'écrit
garde(d3d, d3d_figfemme_en,    ['woman', 'lion']).
garde(d3d, d3d_figfemme_fr,    ['femme', 'lion']).
garde(d3d, d3d_figarbre_en,    ['tree', 'nest']).
garde(d3d, d3d_figarbre_fr,    ['arbre', 'nid']).
retire(d3d, d3d_figlivre_en,   ['book']).                              % un livre qui montre : sens d'écrit
retire(d3d, d3d_figlivre_fr,   ['livre']).
retire(d3d, d3d_figcarte_en,   ['card']).
retire(d3d, d3d_figcarte_fr,   ['carte']).
garde(d3d, d3d_figlivre_en,    ['lion']).
garde(d3d, d3d_figlivre_fr,    ['lion']).

% 1.3 : il nomme une œuvre, mais il est l'objet d'un verbe
garde(d3d, d3d_fenetre_en,     ['window', 'woman']).
garde(d3d, d3d_fenetre_fr,     ['fenêtre', 'femme']).                  % exemple : « Une femme ouvre la fenêtre »
garde(d3d, d3d_casse_fr,       ['fenêtre', 'homme']).
garde(d3d, d3d_breaks_en,      ['window', 'man']).
garde(d3d, d3d_burns_en,       ['painting', 'man']).
garde(d3d, d3d_brule_fr,       ['tableau', 'homme']).
retire(d3d, d3d_near2_en,      ['painting']).                          % désigné, nomme une œuvre, pas un objet
retire(d3d, d3d_under2_en,     ['painting']).
retire(d3d, d3d_pres_fr,       ['tableau']).
retire(d3d, d3d_sous_fr,       ['tableau']).
garde(d3d, d3d_near2_en,       ['woman']).
garde(d3d, d3d_under2_en,      ['dog']).
garde(d3d, d3d_pres_fr,        ['femme']).
garde(d3d, d3d_sous_fr,        ['chien']).

% les noms auxquels X2 donne la portée « oeuvre » et que la 1.2 garde : la restriction n'est pas vide (vérifié sous
% « portees »)
x2_donne_oeuvre(d3d_livre_ouvert_en, 'book').     x2_donne_oeuvre(d3d_livre_ouvert_fr, 'livre').
x2_donne_oeuvre(d3d_admbook_en, 'book').          x2_donne_oeuvre(d3d_admlivre_fr, 'livre').
x2_donne_oeuvre(d3d_admcol_en, 'column').         x2_donne_oeuvre(d3d_admcolonne_fr, 'colonne').
x2_donne_oeuvre(d3d_admfruit_en, 'fruit').        x2_donne_oeuvre(d3d_admfruits_fr, 'fruits').
x2_donne_oeuvre(d3d_figfemme_en, 'woman').        x2_donne_oeuvre(d3d_figfemme_fr, 'femme').
x2_donne_oeuvre(d3d_figarbre_en, 'tree').         x2_donne_oeuvre(d3d_figarbre_fr, 'arbre').
x2_donne_oeuvre(d3b_nu_en, 'nude').               x2_donne_oeuvre(d3b_nu_fr, 'nu').
x2_donne_oeuvre(d3b_paysage_en, 'landscape').     x2_donne_oeuvre(d3b_paysage_fr, 'paysage').
x2_donne_oeuvre(d3b_vierge_fr, 'vierge').         x2_donne_oeuvre(titre_nm_fr, 'fruits').
x2_donne_oeuvre(d3d_burns_en, 'painting').        x2_donne_oeuvre(d3d_brule_fr, 'tableau').
ancre(d3d, d3d_photo_en,       ['frame']).
ancre(d3d, d3d_photo_fr,       ['cadre']).

% --- D4, la fiche technique ---
retire(d4, d4_plume_fr,        ['Plume']).                             % exemple : « Plume et encre brune »
retire(d4, d4_dlion_fr,        ['Dessin']).                            % exemple : « Dessin d'un lion »
retire(d4, d4_gravure_fr,      ['Gravure']).                           % racine de la classe oeuvre
retire(d4, d4_lion_fr,         ['Gravure']).
retire(d4, d4_statue_en,       ['Statue']).                            % « bronze » : voir NON TESTÉ
retire(d4, d4_marbre_fr,       ['Sculpture']).
retire(d4, d4_soie_fr,         ['Plume', 'soie']).                     % deux matières
retire(d4, d4_silk_en,         ['Silk', 'wool']).
retire(d4, d4_pen_en,          ['pen']).
retire(d4, d4_pencil_en,       ['Pencil']).
retire(d4, d4_tiers_fr,        ['Plume', 'soie']).                     % un tiers de la liste hors des classes
retire(d4, d4_tiers_en,        ['Silk', 'wool']).
retire(d4, d4_moitie_fr,       ['Plume', 'soie']).                     % limite : exactement la moitié
retire(d4, d4_moitie_en,       ['Silk', 'wool']).
retire(d4, d4_neutre_fr,       ['Plume']).                             % une matière et un nom neutre
retire(d4, d4_neutre_en,       ['Silk']).
retire(d4, d4_fond_fr,         ['Soie', 'laine']).                     % D4 ne regarde pas l'ancre
retire(d4, d4_fond_en,         ['Silk', 'wool']).
retire(d4, d4_neg_fr,          ['Gravure']).
retire(d4, d4_neg_en,          ['Sculpture']).
retire(d4, d4_drawing_en,      ['drawing', 'Pencil']).                 % 1.1 : racine lue par sa forme (lemme « drawe »)
retire(d4, d4_encre_fr,        ['Plume', 'encre']).                    % 1.1 : forme « encre », lemme « encrer »
retire(d4, d4_projet_fr,       ['Projet']).                            % exemple : « Projet d'architecture »
retire(d4, d4_compl_statue_fr, ['Gravure']).
retire(d4, d4_compl_statue_en, ['Sculpture']).
retire(d4, d4_compl_marbre_fr, ['Dessin']).
retire(d4, d4_compl_print_en,  ['Print']).
retire(d4, d4_compl_soie_fr,   ['Sculpture', 'soie']).                 % complément de matiere_ou_outil : retiré
retire(d4, d4_compl_soie_en,   ['Statue', 'silk']).
retire(d4, d4_part_fr,         ['Gravure']).                           % participiale tolérée
retire(d4, d4_part_en,         ['Statue']).
retire(d4, d4_relcl_fr,        ['Dessin']).                            % relative : verbe conjugué et sujet tolérés
retire(d4, d4_relcl_en,        ['Sculpture']).
retire(d4, d4_aux_fr,          ['Sculpture']).                         % auxiliaire dans la subordonnée
garde(d4, d4_dlion_fr,         ['lion']).                              % « garde le lion »
garde(d4, d4_lion_fr,          ['lion']).                              % « et eux seuls »
garde(d4, d4_tiers_fr,         ['lions']).
garde(d4, d4_tiers_en,         ['lions']).
garde(d4, d4_moitie_fr,        ['lions', 'roses']).
garde(d4, d4_moitie_en,        ['lions', 'horses']).
garde(d4, d4_neutre_fr,        ['zorblax']).
garde(d4, d4_neutre_en,        ['zorblax']).
garde(d4, d4_fleurs_fr,        ['fleurs']).                            % exemple : « Petites fleurs jaunes »
garde(d4, d4_flowers_en,       ['flowers']).
garde(d4, d4_plus_fr,          ['Plume', 'soie', 'lions', 'roses', 'chevaux']).   % plus de la moitié hors
garde(d4, d4_plus_en,          ['Silk', 'wool', 'lions', 'dogs', 'horses']).
garde(d4, d4_seul_fr,          ['Plume', 'chevaux']).                  % une matière, aucun neutre
garde(d4, d4_seul_en,          ['Silk', 'horses']).
garde(d4, d4_det_fr,           ['plume', 'soie']).                     % racine avec déterminant
garde(d4, d4_det_en,           ['pen', 'silk']).
garde(d4, d4_verbe_fr,         ['plume', 'soie']).                     % verbe conjugué et sujet
garde(d4, d4_verbe_en,         ['Silk', 'table']).
garde(d4, d4_pont_fr,          ['soie', 'laine']).                     % racine nom de pont
% 1.1 : un complément de la classe oeuvre seule reste
garde(d4, d4_projet_fr,        ['architecture']).                      % exemple : « garde l'architecture »
garde(d4, d4_project_en,       ['Project', 'architecture']).           % « project » hors des classes : pas une fiche
garde(d4, d4_compl_statue_fr,  ['statue']).
garde(d4, d4_compl_statue_en,  ['statue']).
garde(d4, d4_compl_marbre_fr,  ['sculpture', 'marbre']).
garde(d4, d4_compl_print_en,   ['statue', 'marble']).
garde(d4, d4_marbre_fr,        ['marbre']).
garde(d4, d4_encre_fr,         ['statue']).
garde(d4, d4_aux_fr,           ['marbre', 'lion']).
garde(d4, d4_relcl_en,         ['marble', 'lion']).
garde(d4, d4_relcl_fr,         ['lion']).
garde(d4, d4_part_fr,          ['lion']).
garde(d4, d4_part_en,          ['lion']).
garde(d4, d4_compl_det_en,     ['photograph', 'sculpture']).           % racine avec déterminant
garde(d4, d4_parataxe_en,      ['Statue', 'bronze', 'lion']).          % verbe conjugué hors d'une subordonnée
garde(d4, d4_principal_fr,     ['Gravure']).
garde(d4, d4_principal2_fr,    ['Gravure', 'lion']).
% 1.2 : la racine et la liste : « nomme une œuvre » ; la carte à jouer hors de matiere_ou_outil
retire(d4, d4_peinture_fr,     ['Peinture', 'soie']).
retire(d4, d4_painting_en,     ['painting', 'silk']).
retire(d4, d4_figure_fr,       ['Dessin']).
retire(d4, d4_figure_en,       ['drawing']).
retire(d4, d4_grpay_fr,        ['Gravure']).
retire(d4, d4_grpay_en,        ['engraving']).
retire(d4, d4_parchemin_fr,    ['Soie']).                              % « parchemin » : déjà oeuvre sans l'option
retire(d4, d4_parchemin_en,    ['Parchment', 'silk']).
retire(d4, d4_sculproi_fr,     ['Sculpture']).
retire(d4, d4_sculproi_en,     ['Sculpture']).
retire(d4, d4_grreine_fr,      ['Gravure']).
retire(d4, d4_grreine_en,      ['engraving']).
garde(d4, d4_relief_fr,        ['Relief', 'marbre']).                  % « relief » : sens de personne, pas une fiche
garde(d4, d4_paysage_fr,       ['Paysage']).                           % lieu
garde(d4, d4_figure_fr,        ['figure']).                            % dans la liste, ne nomme pas une œuvre
garde(d4, d4_figure_en,        ['figure']).
garde(d4, d4_grpay_fr,         ['paysage']).
garde(d4, d4_grpay_en,         ['landscape']).
garde(d4, d4_rois_en,          ['Kings', 'queens']).                   % exemple : rois et reines
garde(d4, d4_kingqueen_en,     ['king', 'queen']).
garde(d4, d4_rois_fr,          ['rois', 'reine']).
garde(d4, d4_valet_fr,         ['roi']).
garde(d4, d4_sculproi_fr,      ['roi']).
garde(d4, d4_sculproi_en,      ['king']).
garde(d4, d4_grreine_fr,       ['reine']).
garde(d4, d4_grreine_en,       ['queen']).
% 1.3 : la danse est un sujet
retire(d4, d4_dance_en,        ['drawing']).
retire(d4, d4_danse_fr,        ['Dessin']).
garde(d4, d4_dance_en,         ['dance']).
garde(d4, d4_danse_fr,         ['danse']).

% --- les titres iconographiques : des phrases sans verbe dont le sujet doit rester --------------------------------------
titre(titre_vc_fr,  ['Vierge', 'Enfant']).       titre(titre_vc_en,  ['Virgin', 'Child']).
titre(titre_kq_fr,  ['Roi', 'reine']).           titre(titre_kq_en,  ['King', 'queen']).
titre(titre_na_fr,  ['Nu', 'lit']).              titre(titre_na_en,  ['Nude', 'bed']).
titre(titre_na_fr2, ['nu', 'lit']).              titre(titre_nb_en2, ['nude', 'bed']).
titre(titre_lr_fr,  ['Paysage', 'rivière']).     titre(titre_lr_en,  ['Landscape', 'river']).
titre(titre_lr_en2, ['River', 'landscape']).
titre(titre_ms_fr,  ['Scène', 'marché']).        titre(titre_ms_en,  ['Market', 'scene']).
titre(titre_sc_fr,  ['Scène', 'bataille']).      titre(titre_sc_en,  ['scene']).
titre(titre_hw_fr,  ['Tête', 'femme']).          titre(titre_hw_en,  ['woman']).
titre(titre_bm_fr,  ['homme']).                  titre(titre_bm_en,  ['man']).
titre(titre_sg_fr,  ['Georges', 'dragon']).      titre(titre_sg_en,  ['George', 'dragon']).
titre(titre_am_fr,  ['Adoration', 'mages']).     titre(titre_am_en,  ['Adoration', 'Magi']).
titre(titre_mc_fr,  ['Mère', 'enfant']).         titre(titre_mc_en,  ['Mother', 'child']).
titre(titre_vc_en2, ['Mother', 'child']).
titre(titre_dv_fr,  ['Enfant', 'paysage']).      titre(titre_dv_en,  ['Virgin', 'Child', 'landscape']).
titre(titre_dv_fr2, ['Vierge', 'Enfant']).       titre(titre_dv_en2, ['Virgin', 'Child']).
titre(titre_ll_fr,  ['Lion']).                   titre(titre_ll_en,  ['Lion', 'lioness']).
titre(titre_nm_fr,  ['Nature', 'fruits']).       titre(titre_sl_en,  ['life', 'fruit']).
titre(titre_an_fr,  ['Annonciation']).           titre(titre_an_en,  ['Annunciation']).
titre(titre_cr_fr,  ['Crucifixion']).            titre(titre_cr_en,  ['Crucifixion']).
titre(titre_rh_fr,  ['Cavalier', 'cheval']).     titre(titre_rh_en,  ['Rider', 'horse']).
titre(titre_fb_fr2, ['Femme', 'bain']).          titre(titre_wb_en,  ['bathing']).
titre(titre_fe_fr,  ['Fuite', 'Égypte']).        titre(titre_fe_en,  ['Egypt']).
titre(titre_pmp_fr, ['Peintre', 'modèle']).      titre(titre_pm_en,  ['Painter', 'model']).
titre(titre_sa_fr,  ['Berger', 'ange']).         titre(titre_sa_en,  ['Shepherd', 'angel']).
titre(titre_fp_fr,  ['Figure', 'paysage']).      titre(titre_fp_en,  ['Figure', 'landscape']).
titre(titre_np_fr,  ['paysage']).                titre(titre_np_en,  ['Nude', 'landscape']).
% 1.3 : la danse
titre(titre_da_peasant,  ['dance']).             titre(titre_da_paysanne, ['Danse']).
titre(titre_da_wedding,  ['dance']).             titre(titre_da_paysans,  ['Danse', 'paysans']).
titre(titre_da_nymphs,   ['Dance', 'nymphs']).   titre(titre_da_morts,    ['Danse', 'morts']).
titre(titre_da_death,    ['Dance', 'death']).    titre(titre_da_ladanse,  ['Danse']).
titre(titre_da_peasants, ['Dance', 'peasants']). titre(titre_da_noce,     ['Danse', 'noce']).
titre(titre_da_small,    ['dance', 'nymphs']).
% 1.3 : le participe de titre, au singulier et au pluriel sans déterminant
titre(titre_pa_dressed,  ['Woman']).             titre(titre_pa_gathered, ['Peasants', 'fire']).
titre(titre_pa_crowned,  ['Girl', 'flowers']).   titre(titre_pa_killed,   ['Soldiers', 'battle']).
titre(titre_pa_table,    ['Man', 'table']).      titre(titre_pa_window,   ['Woman', 'window']).
titre(titre_pa_sheep,    ['Shepherd', 'sheep']). titre(titre_pa_figure,   ['Figure', 'landscape']).
titre(titre_pa_nymph,    ['Nymph', 'roses']).

% les exemples de la spécification dont l'analyse ne porte rien d'observable : la seule promesse vérifiable est que le
% nom n'appuie rien (il n'est plus « represente ») et que rien d'autre ne change
specification_non_observable(d4_dessin_fr, ['crayon']).                % « Dessin au crayon »
specification_non_observable(d4_fusain_fr, ['papier']).                % « Fusain sur papier »
specification_non_observable(d4_lavis_fr,  ['papier']).                % « Lavis » (catégorie fausse de la racine)

% les assertions niées (polarite neg) que la spécification interdit de toucher
niee_attendue(d1_neg_fr,  'montait').
niee_attendue(d1_neg_en,  'ride').
niee_attendue(d3a_neg_en, 'cup').
niee_attendue(d3a_neg2_en, 'sculpture').
niee_attendue(d4_neg_fr,  'cadre').
niee_attendue(d4_neg_en,  'frame').
niee_attendue(d1_neg_etre_fr,   'tombé').
niee_attendue(d1_neg_avoir_fr,  'tué').
niee_attendue(d1_neg_objet_en,  'kill').
niee_attendue(d1_neg_passif_en, 'Peter').                              % la propriété niée « crucified »

les_deux([discours, recit_passe]).
chaque_option([discours]).  chaque_option([recit_passe]).

verifie_retire(Id, Mot) :- les_deux(Os), verifie_retire(Os, Id, Mot).
verifie_garde(Id, Mot)  :- les_deux(Os), verifie_garde(Os, Id, Mot).
verifie_ancre(Id, Mot)  :- les_deux(Os), verifie_ancre(Os, Id, Mot).

verifie_retire(Os, Id, Mot) :-
    sans(Id, F0), lire_d(Os, description, Id, Fs),
    assertions_du_mot(F0, Id, Mot, As),
    ( a_represente(F0, As) -> true ; throw(error(premisse_non_tenue(Id, Mot, aucune_assertion_represente), _)) ),
    forall(member(A, As),
           ( portee_de(F0, A, P0), ( \+ niee(F0, A), P0 == represente -> Att = non_ancre ; Att = P0 ),
             portee_de(Fs, A, P), assertion(Id-Mot-A-P == Id-Mot-A-Att) )).

verifie_garde(Os, Id, Mot) :-
    sans(Id, F0), lire_d(Os, description, Id, Fs),
    assertions_du_mot(F0, Id, Mot, As),
    ( a_represente(F0, As) -> true ; throw(error(premisse_non_tenue(Id, Mot, aucune_assertion_represente), _)) ),
    forall(member(A, As),
           ( portee_de(F0, A, P0), portee_de(Fs, A, P), assertion(Id-Mot-A-P == Id-Mot-A-P0) )).

verifie_ancre(Os, Id, Mot) :-
    lire_d([], notice, Id, Fn), sans(Id, F0), lire_d(Os, description, Id, Fs),
    assertions_du_mot(F0, Id, Mot, As),
    include({Fn}/[A]>>memberchk(portee(A, represente), Fn), As, Ancrees),
    ( Ancrees == [] -> throw(error(premisse_non_tenue(Id, Mot, non_ancre_en_notice), _)) ; true ),
    forall(member(A, Ancrees), ( portee_de(Fs, A, P), assertion(Id-Mot-A-P == Id-Mot-A-represente) )).

un_mot(Regle, Table, Id, Mot) :- call(Table, Regle, Id, Mots), member(Mot, Mots).

:- begin_tests(discours_d1_recit, [condition(base_la(_))]).
test(retire, [forall(un_mot(d1, retire, Id, M))]) :- verifie_retire(Id, M).
test(garde,  [forall(un_mot(d1, garde, Id, M))])  :- verifie_garde(Id, M).
test(ancre,  [forall(un_mot(d1, ancre, Id, M))])  :- verifie_ancre(Id, M).
:- end_tests(discours_d1_recit).

:- begin_tests(discours_d2_praticien, [condition(base_la(_))]).
test(retire, [forall(un_mot(d2, retire, Id, M))]) :- verifie_retire(Id, M).
test(garde,  [forall(un_mot(d2, garde, Id, M))])  :- verifie_garde(Id, M).
test(ancre,  [forall(un_mot(d2, ancre, Id, M))])  :- verifie_ancre(Id, M).
:- end_tests(discours_d2_praticien).

:- begin_tests(discours_d3_objet, [condition(base_la(_))]).
test(retire, [forall(( member(R, [d3a, d3b, d3c, d3d]), un_mot(R, retire, Id, M) ))]) :- verifie_retire(Id, M).
test(garde,  [forall(( member(R, [d3a, d3b, d3c, d3d]), un_mot(R, garde, Id, M) ))])  :- verifie_garde(Id, M).
test(ancre,  [forall(( member(R, [d3a, d3b, d3c, d3d]), un_mot(R, ancre, Id, M) ))])  :- verifie_ancre(Id, M).
test(restriction_non_vide, [forall(x2_donne_oeuvre(Id, M))]) :-
    lire_d([portees], description, Id, F), assertions_du_mot(F, Id, M, As),
    assertion(Id-M-oui_non(As) \== Id-M-oui_non([])),
    ( member(A, As), portee_de(F, A, oeuvre) -> R = oui ; R = non ), assertion(Id-M-R == Id-M-oui).
% D3-d est défini par X2 : sous « portees » (la règle en vigueur), ces noms ont la portée oeuvre
test(premisse_x2, [forall(un_mot(d3d, retire, Id, M))]) :-
    lire_d([portees], description, Id, F), assertions_du_mot(F, Id, M, As),
    assertion(( member(A, As), portee_de(F, A, oeuvre) )).
:- end_tests(discours_d3_objet).

:- begin_tests(discours_d4_fiche, [condition(base_la(_))]).
test(retire, [forall(un_mot(d4, retire, Id, M))]) :- verifie_retire(Id, M).
test(garde,  [forall(un_mot(d4, garde, Id, M))])  :- verifie_garde(Id, M).
% 1.1, « retirer un nom, c'est retirer son entité, ses nom/4 et ses propriétés » : le nom/4 existe et suit l'entité
test(nom_suit_l_entite, [forall(member(Id-Mot, [d1_saint_en-'George', d1_saint_fr-'Georges']))]) :-
    sans(Id, F0), disc(Id, Fs), assertions_du_mot(F0, Id, Mot, As),
    findall(N, ( member(nom(N, _, _, _), F0), memberchk(N, As) ), Noms), assertion(Noms \== []),
    forall(member(N, Noms), ( portee_de(F0, N, P0), portee_de(Fs, N, P),
                              assertion(Id-P0-P == Id-represente-non_ancre) )).
test(exemples_non_observables, [forall(( specification_non_observable(Id, Mots), member(M, Mots) ))]) :-
    sans(Id, F0), disc(Id, Fs), assertions_du_mot(F0, Id, M, As), assertion(As \== []),
    forall(member(A, As), ( portee_de(Fs, A, P), assertion(Id-M-P \== Id-M-represente) )).
% « D4 n'y regarde pas » : les matières sont bien ancrées en notice, et pourtant retirées
test(premisse_matieres_ancrees, [forall(( member(Id, [d4_fond_fr, d4_fond_en]), retire(d4, Id, Ms), member(M, Ms) ))]) :-
    lire_d([], notice, Id, Fn), assertions_du_mot(Fn, Id, M, As), assertion(a_represente(Fn, As)).
:- end_tests(discours_d4_fiche).

% 1.2 : un titre sans verbe garde son sujet (un test par mot)
:- begin_tests(discours_titres, [condition(base_la(_))]).
test(sujet_reste, [forall(( titre(Id, Mots), member(M, Mots) ))]) :- verifie_garde(Id, M).
:- end_tests(discours_titres).

% =====================================================================================================================
% 1.4 : deux options indépendantes. Chaque option seule n'applique que ses règles : D1 est à recit_passe, D2 à D4 à
% discours. Aucun retrait attendu de D2 à D4 ne porte sur une proposition au passé, aucun retrait attendu de D1 sur un
% nom que D2 à D4 atteignent (les textes « mix » portent les deux sur des noms différents).
% =====================================================================================================================

regle_de(discours, R) :- member(R, [d2, d3a, d3b, d3c, d3d, d4]).
regle_de(recit_passe, d1).
cas_retire(O, Id, M) :- regle_de(O, R), un_mot(R, retire, Id, M).
cas_retire_de_l_autre(discours, Id, M) :- cas_retire(recit_passe, Id, M).
cas_retire_de_l_autre(recit_passe, Id, M) :- cas_retire(discours, Id, M).

:- begin_tests(discours_options_seules, [condition(base_la(_))]).
test(applique_ses_regles, [forall(chaque_option([O]))]) :- forall(cas_retire(O, Id, M), verifie_retire([O], Id, M)).
test(n_applique_pas_les_autres, [forall(chaque_option([O]))]) :-
    forall(cas_retire_de_l_autre(O, Id, M), verifie_garde([O], Id, M)).
test(gardes, [forall(chaque_option(Os))]) :-
    forall(( un_mot(_, garde, Id, M) ; titre(Id, Ms), member(M, Ms) ), verifie_garde(Os, Id, M)).
test(ancres, [forall(chaque_option(Os))]) :- forall(un_mot(_, ancre, Id, M), verifie_ancre(Os, Id, M)).
:- end_tests(discours_options_seules).

% les faits attendus avec les deux options : ceux d'origine, où devient non_ancre ce que l'une ou l'autre retire
reunion(F0, Fd, Fr, F) :- maplist(reunion_fait(Fd, Fr), F0, F).
reunion_fait(Fd, Fr, portee(A, represente), portee(A, non_ancre)) :-
    ( memberchk(portee(A, non_ancre), Fd) ; memberchk(portee(A, non_ancre), Fr) ), !.
reunion_fait(_, _, F, F).

verifie_reunion(C, F0, Fd, Fr, Fb) :-
    retrait_seul(C-discours, F0, Fd), retrait_seul(C-recit_passe, F0, Fr),
    reunion(F0, Fd, Fr, Att), msort(Att, SA), msort(Fb, SB), assertion(C-reunion(SB) == C-reunion(SA)).

:- begin_tests(discours_reunion, [condition(base_la(_))]).
test(union_des_effets, [forall(cas_disc(Id, _, _, _))]) :-
    sans(Id, F0), lire_d([discours], description, Id, Fd), lire_d([recit_passe], description, Id, Fr), disc(Id, Fb),
    verifie_reunion(Id, F0, Fd, Fr, Fb).
% la réunion n'est pas vide : sur les textes « mix », chacune retire ce que l'autre garde
test(chacune_apporte, [forall(member(Id, [mix_en, mix_fr]))]) :-
    lire_d([discours], description, Id, Fd), lire_d([recit_passe], description, Id, Fr),
    assertion(( member(portee(A, non_ancre), Fd), memberchk(portee(A, represente), Fr) )),
    assertion(( member(portee(B, non_ancre), Fr), memberchk(portee(B, represente), Fd) )).
:- end_tests(discours_reunion).

% =====================================================================================================================
% § 1 et § 3 : les invariants
% =====================================================================================================================

% les faits d'avant et d'après ne diffèrent que par des portee(A, represente) devenues portee(A, non_ancre)
retrait_seul(Contexte, F0, Fs) :-
    msort(F0, S0), msort(Fs, S),
    multi_diff(S0, S, Moins), multi_diff(S, S0, Plus),
    findall(A, member(portee(A, represente), Moins), As0), msort(As0, As),
    findall(B, member(portee(B, non_ancre), Plus), Bs0), msort(Bs0, Bs),
    length(Moins, Nm), length(As, Na), length(Plus, Np), length(Bs, Nb),
    assertion(Contexte-moins(Nm, Na) == Contexte-moins(Nm, Nm)),
    assertion(Contexte-plus(Np, Nb) == Contexte-plus(Np, Np)),
    assertion(Contexte-memes_assertions(As) == Contexte-memes_assertions(Bs)),
    assertion(\+ memberchk(portee(_, oeuvre), Plus)),
    forall(( member(A, As), memberchk(polarite(A, neg), F0) ), assertion(Contexte-A-niee_touchee == aucune)).

% soustraction de multiensembles triés
multi_diff([], _, []) :- !.
multi_diff(L, [], L) :- !.
multi_diff([X|Xs], [Y|Ys], R) :-
    compare(O, X, Y),
    (   O = (=) -> multi_diff(Xs, Ys, R)
    ;   O = (<) -> R = [X|R1], multi_diff(Xs, [Y|Ys], R1)
    ;   multi_diff([X|Xs], Ys, R) ).

fiche_technique(Id) :- atom_concat(d4_, _, Id).

:- begin_tests(discours_invariants, [condition(base_la(_))]).
test(retrait_seul, [forall(cas_disc(Id, _, _, _))]) :-
    sans(Id, F0), disc(Id, Fs), retrait_seul(Id, F0, Fs).
test(negation_intacte, [forall(cas_disc(Id, _, _, _))]) :-
    sans(Id, F0), disc(Id, Fs),
    forall(member(polarite(A, neg), F0),
           ( portee_de(F0, A, P0) -> portee_de(Fs, A, P), assertion(Id-A-P == Id-A-P0) ; true )).
% prémisse et invariant sur les phrases niées : il y a bien une assertion niée sur le mot, et elle ne change pas
test(negation_presente_et_intacte, [forall(niee_attendue(Id, Mot))]) :-
    sans(Id, F0), disc(Id, Fs), assertions_du_mot(F0, Id, Mot, As),
    include(niee(F0), As, Ns),
    assertion(Id-Mot-Ns \== Id-Mot-[]),
    forall(member(A, Ns), ( portee_de(F0, A, P0), portee_de(Fs, A, P), assertion(Id-A-P == Id-A-P0) )).
% D1 à D3 : rien de ce que l'ancrage restreint garde n'est retiré
test(ancre, [forall(( cas_disc(Id, _, _, _), \+ fiche_technique(Id) ))]) :-
    lire_d([], notice, Id, Fn), sans(Id, F0), disc(Id, Fs),
    forall(( member(portee(A, represente), Fn), memberchk(portee(A, represente), F0) ),
           ( portee_de(Fs, A, P), assertion(Id-A-P == Id-A-represente) )).
% « Restent hors de portée » (§ 4) : les deux exemples, vérité générale et comparaison, restent tels quels
test(exemples_hors_de_portee, [forall(member(Id, [hors_teabowls_en, hors_song_en]))]) :-
    sans(Id, F0), disc(Id, Fs), assertion(memberchk(portee(_, represente), F0)), assertion(Id-Fs == Id-F0).
% « Elle ne change rien quand il est déjà requis » (notice, cartel, savant)
test(ancrage_requis_sans_effet,
     [forall(( ( chaque_option(Os) ; les_deux(Os) ), member(G, [notice, cartel, savant]) ))]) :-
    forall(cas_disc(Id, _, _, _),
           ( lire_d([], G, Id, F0), lire_d(Os, G, Id, Fs), assertion(Id-G-Os-Fs == Id-G-Os-F0) )).
% « sur le chemin du noyau » : sans l'option ancrage(_), rien ne change
test(hors_du_chemin_du_noyau_sans_effet, [forall(( chaque_option(Os) ; les_deux(Os) ))]) :-
    forall(cas_disc(Id, La, T, Ps),
           ( avec_surete([], interpretation:interpreter(T, La, description, 0, Ps, F0)),
             avec_surete(Os, interpretation:interpreter(T, La, description, 0, Ps, Fs)),
             assertion(Id-Os-Fs == Id-Os-F0) )).
% l'option jointe à une autre ne fait toujours que retirer, par rapport à la lecture avec l'autre seule
test(retrait_seul_avec_portees, [forall(cas_disc(Id, _, _, _))]) :-
    lire_d([portees], description, Id, F0), lire_d([portees, discours], description, Id, Fs),
    retrait_seul(Id-portees, F0, Fs).
:- end_tests(discours_invariants).

% =====================================================================================================================
% § 3, « sans l'option, la sortie est identique » ; les prémisses ; les ressources absentes (sans base)
% =====================================================================================================================

options_de_lecture_ref(description, [ancrage(par_construction), recit_rapporte(true)], description).
options_de_lecture_ref(notice, [ancrage(requis), recit_rapporte(true)], notice).
options_de_lecture_ref(passe_narratif, [ancrage(par_construction), recit_rapporte(true), experience(passe_narratif)],
                       description).

lire_ref(Surete, Id, Lecture, Fs) :-
    options_de_lecture_ref(Lecture, Opts, G), once(cas_disc(Id, La, T, Ps)),
    avec_surete(Surete, interpretation:interpreter(T, La, G, 0, Ps, Fs, Opts)).

:- begin_tests(discours_sans_option).
test(identique_a_la_reference, [forall(reference_sans(Id, L, Ref))]) :-
    lire_ref([], Id, L, Fs), assertion(Id-L-Fs == Id-L-Ref).
% des valeurs voisines du nom de l'option ne l'activent pas
test(valeurs_voisines, [forall(( member(V, [recit, recit_passes, 'recit-passe', discour, discoursx, 'Discours', 'discours_'])
                               , member(Id, [d1_tombe_fr, d2_des_en, d3a_cup_en, d4_plume_fr]) ))]) :-
    once(reference_sans(Id, description, Ref)), lire_ref([V], Id, description, Fs), assertion(Id-V-Fs == Id-V-Ref).
test(references_completes) :-
    forall(cas_disc(Id, _, _, _),
           forall(member(L, [description, notice, passe_narratif]), assertion(reference_sans(Id, L, _)))).

% chaque mot des tables est dans sa phrase et porte une assertion dans la lecture de référence
test(premisse_mots, [forall(( member(Table, [retire, garde, ancre]), call(Table, _, Id, Ms), member(M, Ms) ))]) :-
    once(reference_sans(Id, description, F0)), assertions_du_mot(F0, Id, M, As), assertion(Id-M-As \== Id-M-[]).
% ce qui doit être retiré ou gardé est « represente » sans l'option : le test n'est pas vide
test(premisse_represente, [forall(( member(Table, [retire, garde]), call(Table, _, Id, Ms), member(M, Ms) ))]) :-
    once(reference_sans(Id, description, F0)), assertions_du_mot(F0, Id, M, As),
    ( a_represente(F0, As) -> R = oui ; R = non ), assertion(Id-M-R == Id-M-oui).
% les ancres sont gardées par l'ancrage restreint en vigueur
test(premisse_ancres, [forall(( ancre(_, Id, Ms), member(M, Ms) ))]) :-
    once(reference_sans(Id, notice, Fn)), assertions_du_mot(Fn, Id, M, As),
    ( a_represente(Fn, As) -> R = oui ; R = non ), assertion(Id-M-R == Id-M-oui).
% les phrases des deux corrections de D1 : l'expérience passe_narratif, telle quelle, les retire ; « discours » doit
% donc les garder par ses corrections
test(premisse_corrections_d1,
     [forall(member(Id-M, [d1_accomp_fr-enfant, d1_accomp2_fr-femme, d1_benit_pp_fr-moine, d1_guerit_fr-malade,
                           d1_ensevelit_fr-chevalier, d1_partit_fr-roi, d1_ouvrit_fr-roi, d1_couvrit_fr-soldat,
                           d1_ecrivit_fr-moine, d1_conduisit_fr-ange]))]) :-
    once(reference_sans(Id, passe_narratif, F)), assertions_du_mot(F, Id, M, As),
    assertion(( member(A, As), memberchk(portee(A, non_ancre), F) )).
% § 1 : ce qu'on attend retiré (hors D4) n'est pas ancré par l'ancrage restreint
test(premisse_retire_non_ancre,
     [forall(( retire(R, Id, Ms), R \== d4, member(M, Ms) ))]) :-
    once(reference_sans(Id, description, F0)), once(reference_sans(Id, notice, Fn)),
    assertions_du_mot(F0, Id, M, As),
    findall(A, ( member(A, As), memberchk(portee(A, represente), F0), memberchk(portee(A, represente), Fn) ), Ancrees),
    assertion(Id-M-Ancrees == Id-M-[]).
% la règle « une assertion niée n'est pas réécrite » n'est pas vide : passe_narratif, telle quelle, la réécrirait
test(premisse_negation_d1,
     [forall(member(Id-M, [d1_neg_avoir_fr-'tué', d1_neg_objet_en-kill, d1_neg_passif_en-'Peter']))]) :-
    once(reference_sans(Id, description, F0)), once(reference_sans(Id, passe_narratif, F)),
    assertions_du_mot(F0, Id, M, As),
    assertion(( member(A, As), niee(F0, A), memberchk(portee(A, represente), F0),
                memberchk(portee(A, non_ancre), F) )).
test(premisse_participe_de_titre,
     [forall(member(Id-M, [titre_na_en-'Nude', titre_pa_dressed-'Woman', titre_pa_gathered-'Peasants',
                           titre_pa_crowned-'Girl', titre_pa_window-'Woman', titre_pa_figure-'Figure',
                           titre_pa_nymph-'Nymph', d1_artists_en-'Artists', d1_soldiers_en-'Soldiers']))]) :-
    once(reference_sans(Id, passe_narratif, F)), assertions_du_mot(F, Id, M, As),
    ( member(A, As), memberchk(portee(A, non_ancre), F) -> R = oui ; R = non ), assertion(Id-M-R == Id-M-oui).
test(premisse_titres, [forall(( titre(Id, Ms), member(M, Ms) ))]) :-
    once(reference_sans(Id, description, F0)), assertions_du_mot(F0, Id, M, As),
    ( a_represente(F0, As) -> R = oui ; R = non ), assertion(Id-M-R == Id-M-oui).
test(au_moins_vingt_titres_par_langue, [forall(member(La, [fr, en]))]) :-
    aggregate_all(count, ( titre(Id, _), cas_disc(Id, La, _, _) ), N), assertion(N >= 20).
test(tables_couvrent_les_deux_langues,
     [forall(( member(R, [d1, d2, d3a, d3b, d3c, d3d, d4]), member(Table, [retire, garde]),
               member(La, [fr, en]) ))]) :-
    assertion(( call(Table, R, Id, _), cas_disc(Id, La, _, _) )).
:- end_tests(discours_sans_option).

% --- « Une ressource absente est une erreur » : dans un processus à part, sans base -----------------------------------

% le processus fils : Mode = sans_wordnet (ni WordNet ni WOLF) | sans_wolf (WordNet minuscule, pas de WOLF)
abolir_wordnet :-
    forall(member(N/A, [s/6, hyp/2, ins/2, sim/2, mp/2, mm/2, ms/2, lexfile/2, der/4, per/4]), abolish(wordnet:N/A)).
abolir_la_base_vide :- abolish(ressources:wolf/2), abolir_wordnet.

% aide_portee déclare les prédicats de la base « dynamic » (vides, ils échoueraient sans rien dire) : ils sont abolis
% ici, pour que la base absente le soit comme à l'exécution (prédicat inexistant).
enfant_ressource(Mode, Id, Surete) :-
    abolish(ressources:wolf/2),
    ( Mode == sans_wordnet -> abolir_wordnet ; true ),
    (   Mode == sans_wolf
    ->  assertz(wordnet:s(100000001, 1, cup, n, 1, 0)), assertz(wordnet:lexfile(100000001, 'noun.artifact')),
        assertz(wordnet:hyp(100000001, 100000002))
    ;   true ),
    (   catch(lire_d(Surete, description, Id, _), error(F, _), true)
    ->  ( nonvar(F) -> format("ERREUR ~q~n", [F]) ; format("SANS_ERREUR~n") )
    ;   format("ECHEC~n") ).

fils(Buts, Sortie) :-
    dossier_discours(D), directory_file_path(D, 'test_discours.pl', Fichier),
    atom(Buts),
    process_create(path(swipl), ['-q', '-g', Buts, '-t', 'halt', Fichier],
                   [ stdout(pipe(O)), stderr(null), process(Pid),
                     environment(['OEDIPAMAAS_BASE'='', 'LANG'='C.UTF-8']) ]),
    set_stream(O, encoding(utf8)),
    read_string(O, _, Sortie), close(O), process_wait(Pid, _).

lire_fils(Mode, Id, Surete, Sortie) :-
    format(atom(But), "~q", [enfant_ressource(Mode, Id, Surete)]), fils(But, Sortie).

:- begin_tests(discours_ressources_absentes).
test(temoin_sans_option,
     [forall(member(Mode-Id, [sans_wordnet-d3a_cup_en, sans_wolf-d3a_assiette_fr, sans_wordnet-titre_pa_dressed]))]) :-
    lire_fils(Mode, Id, [], S), assertion(Mode-S == Mode-"SANS_ERREUR\n").
% discours (seule, et avec recit_passe) : les classes de WordNet et de WOLF
test(absente_est_une_erreur,
     [forall(( member(Os, [[discours], [discours, recit_passe]]),
               member(Mode-Id, [sans_wordnet-d3a_cup_en, sans_wordnet-d2_des_en, sans_wordnet-d4_silk_en,
                                sans_wordnet-d3a_assiette_fr, sans_wolf-d3a_assiette_fr, sans_wolf-d2_des_fr,
                                sans_wolf-d4_soie_fr]) ))]) :-
    lire_fils(Mode, Id, Os, S),
    assertion(sub_string(S, 0, _, _, "ERREUR existence_error(")).
% recit_passe seule : la correction du participe de titre lit la ressource pour un premier mot lu comme nom propre
test(absente_est_une_erreur_pour_le_recit,
     [forall(member(Id, [titre_pa_dressed, titre_pa_window]))]) :-
    lire_fils(sans_wordnet, Id, [recit_passe], S),
    assertion(sub_string(S, 0, _, _, "ERREUR existence_error(")).
:- end_tests(discours_ressources_absentes).

% =====================================================================================================================
% Le chemin du noyau : assertions_de_figure charge ce que l'option demande (dont WOLF pour le français)
% =====================================================================================================================

chaine_la(B) :-
    base_la(B), getenv('OEDIPAMAAS_UDPIPE', U), exists_file(U), getenv('OEDIPAMAAS_MODELES', M), exists_directory(M).

chaine_ou_saut :-
    (   chaine_la(_) -> true
    ;   format(user_error, "test_discours : SAUTÉ (chemin du noyau : il manque la base, UDPipe ou ses modèles)~n", []),
        fail ).

% comme pour les ressources absentes, les déclarations « dynamic » d'aide_portee sont abolies : avec un wolf/2 vide,
% la commande croirait WOLF déjà chargé
enfant_noyau(Base, Langue, Texte) :-
    abolir_la_base_vide,
    dossier_discours(D), directory_file_path(D, '../../oedipamaas/socle/oedipamaas', Moteur), use_module(Moteur, []),
    setenv('OEDIPAMAAS_SURETE', 'discours,recit_passe'),
    oedipamaas:assertions_de_figure(Base, _{id: "x", texte: Texte, langue: Langue, genre: "description"}, Fs),
    forall(( member(entite(E, T, _), Fs), memberchk(portee(E, P), Fs) ), format("~w=~w~n", [T, P])).

:- begin_tests(discours_chemin_du_noyau, [condition(chaine_ou_saut)]).
test(assertions_de_figure,
     [forall(member(c(Langue, Texte, Retire, Garde),
                    [ c("fr", "Cette assiette est ornée d'un lion.", assiette, lion),
                      c("en", "This cup is decorated with a lion.", cup, lion) ]))]) :-
    base_la(B),
    format(atom(But), "~q", [enfant_noyau(B, Langue, Texte)]), fils(But, S),
    split_string(S, "\n", "", Ls),
    format(string(L1), "~w=non_ancre", [Retire]), format(string(L2), "~w=represente", [Garde]),
    assertion(memberchk(L1, Ls)), assertion(memberchk(L2, Ls)).
:- end_tests(discours_chemin_du_noyau).

% =====================================================================================================================
% Le générateur : analyses faites à la main dans la forme d'UDPipe ; attentes tirées des règles
% =====================================================================================================================

graine(fixee, 20261231).
graine(variable, G) :-
    (   getenv('OEDIPAMAAS_GRAINE_DISCOURS', A), atom_number(A, G), integer(G) -> true ; G = 11 ).

% nom(Langue, Classe, Forme, Genre) : praticien, objet (artefact hors oeuvre), oeuvre, neutre (ni artefact ni écrit),
% vivant (sens de personne ou d'animal ET sens d'artefact : exclu de D3-a)
nom_g(en, praticien, painter, x).   nom_g(en, praticien, sculptor, x).  nom_g(en, praticien, artist, x).
nom_g(en, objet, cup, x).           nom_g(en, objet, box, x).
nom_g(en, oeuvre, statue, x).       nom_g(en, oeuvre, sculpture, x).
nom_g(en, neutre, lion, x).
nom_g(en, vivant, man, x).          nom_g(en, vivant, dog, x).
nom_g(fr, praticien, peintre, m).   nom_g(fr, praticien, sculpteur, m). nom_g(fr, praticien, artiste, m).
nom_g(fr, objet, coupe, f).         nom_g(fr, objet, 'boîte', f).
nom_g(fr, oeuvre, statue, f).       nom_g(fr, oeuvre, sculpture, f).
nom_g(fr, neutre, lion, m).
nom_g(fr, vivant, homme, m).        nom_g(fr, vivant, chien, m).

det_g(en, x, indefini, 'A', a, ['Definite'='Ind', 'PronType'='Art']).
det_g(en, x, defini, 'The', the, ['Definite'='Def', 'PronType'='Art']).
det_g(en, x, demonstratif, 'This', this, ['Number'='Sing', 'PronType'='Dem']).
det_g(en, x, possessif, 'His', he, ['Number'='Sing', 'Poss'='Yes', 'PronType'='Prs']).
det_g(fr, m, indefini, 'Un', un, ['Definite'='Ind', 'PronType'='Art']).
det_g(fr, f, indefini, 'Une', un, ['Definite'='Ind', 'PronType'='Art']).
det_g(fr, m, defini, 'Le', le, ['Definite'='Def', 'PronType'='Art']).
det_g(fr, f, defini, 'La', le, ['Definite'='Def', 'PronType'='Art']).
det_g(fr, m, demonstratif, 'Ce', ce, ['PronType'='Dem']).
det_g(fr, f, demonstratif, 'Cette', ce, ['PronType'='Dem']).
det_g(fr, m, possessif, 'Son', son, ['Poss'='Yes', 'PronType'='Prs']).
det_g(fr, f, possessif, 'Sa', son, ['Poss'='Yes', 'PronType'='Prs']).

% jetons j(Etiquette, Forme, Lemme, Categorie, Traits, Tête, Relation)
numeroter(Js, Ws) :-
    findall(E, member(j(E, _, _, _, _, _, _), Js), Es),
    maplist(numero(Es), Js, Ws).
numero(Es, j(_, F, L, C, Tr, H, R), w(F, L, C, Tr, I, R)) :- ( H == racine -> I = 0 ; once(nth1(I, Es, H)) ).

lire_j(Os, G-A, La, Js, Fs, Texte) :-
    numeroter(Js, Ws),
    findall(F, member(w(F, _, _, _, _, _), Ws), Formes), atomic_list_concat(Formes, ' ', At), atom_string(At, Texte),
    phrase_main(Ws, Texte, 0, _, P),
    lire_analyse(Os, La, G-A, Texte, [P], Fs).

det_jeton(La, Poss, Forme, Lemme, Tr, j(d, Forme, Lemme, Cat, Tr, n, Rel)) :-
    ( La == en, Poss == possessif -> Cat = 'PRON', Rel = 'nmod:poss' ; Cat = 'DET', Rel = det ).

% les phrases « Det N verbe . » (cadre sujet) et « On voit Det N . » (cadre pont : N est ancré)
tirer_p(p(La, Cadre, Classe, N, G, TypeDet, Temps, Neg)) :-
    random_member(La, [fr, en]), random_member(Cadre, [sujet, sujet, sujet, pont]),
    random_member(Classe, [praticien, objet, oeuvre, neutre, vivant]),
    findall(N0-G0, nom_g(La, Classe, N0, G0), Ns), random_member(N-G, Ns),
    random_member(TypeDet, [indefini, defini, demonstratif, possessif]),
    random_member(Temps, [present, present, passe]),
    ( Cadre == sujet -> random_member(Neg, [non, non, non, oui]) ; Neg = non ).

verbe_g(en, present, non, [j(v, sleeps, sleep, 'VERB', ['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'], racine, root)]).
verbe_g(en, passe, non, [j(v, slept, sleep, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], racine, root)]).
verbe_g(en, T, oui, [j(ax, Do, do, 'AUX', ['Mood'='Ind','Tense'=Te,'VerbForm'='Fin'], v, aux),
                     j(ng, not, not, 'PART', [], v, advmod),
                     j(v, sleep, sleep, 'VERB', ['VerbForm'='Inf'], racine, root)]) :-
    ( T == present -> Do = does, Te = 'Pres' ; Do = did, Te = 'Past' ).
verbe_g(fr, T, Neg, Js) :-
    ( T == present -> F = dort, Te = 'Pres' ; F = dormait, Te = 'Imp' ),
    V = j(v, F, dormir, 'VERB', ['Mood'='Ind','Tense'=Te,'VerbForm'='Fin'], racine, root),
    (   Neg == oui
    ->  Js = [j(ne, ne, ne, 'ADV', ['Polarity'='Neg'], v, advmod), V, j(pas, pas, pas, 'ADV', ['Polarity'='Neg'], v, advmod)]
    ;   Js = [V] ).

phrase_p(p(La, Cadre, _, N, G, TypeDet, Temps, Neg), Js) :-
    det_g(La, G, TypeDet, DF, DL, DTr), det_jeton(La, TypeDet, DF, DL, DTr, D0),
    (   Cadre == sujet
    ->  verbe_g(La, Temps, Neg, Vs),
        append([[D0, j(n, N, N, 'NOUN', [], v, nsubj)], Vs, [j(pt, '.', '.', 'PUNCT', [], v, punct)]], Js)
    ;   ( La == en -> S = j(s, 'We', we, 'PRON', ['PronType'='Prs'], v, nsubj) ; S = j(s, 'On', on, 'PRON', [], v, nsubj) ),
        ( Temps == present -> Te = 'Pres' ; La == fr -> Te = 'Imp' ; Te = 'Past' ),
        forme_voir(La, Temps, FV, LV),
        downcase_atom(DF, DFm), D0 = j(d, _, DL2, Cat, Tr2, H, R),
        Js = [S, j(v, FV, LV, 'VERB', ['Mood'='Ind','Tense'=Te,'VerbForm'='Fin'], racine, root),
              j(d, DFm, DL2, Cat, Tr2, H, R), j(n, N, N, 'NOUN', [], v, obj), j(pt, '.', '.', 'PUNCT', [], v, punct)] ).
forme_voir(en, present, see, see).  forme_voir(en, passe, saw, see).
forme_voir(fr, present, voit, voir). forme_voir(fr, passe, voyait, voir).

% l'attente, d'après les règles, pour le nom dans le cadre sujet : D1 (passé), D2 (praticien désigné), D3-a
% (démonstratif et artefact, sans sens de personne ni d'animal : cup, box, statue, sculpture), D3-b (oeuvre, sujet défini
% ou possédé) ; dans le cadre pont, le nom est ancré : jamais retiré
attendu_p(C, P) :- les_deux(Os), attendu_p(Os, C, P).
attendu_p(_, p(_, pont, _, _, _, _, _, _), represente) :- !.
attendu_p(Os, C, P) :- ( member(O, Os), retire_p(O, C) -> P = non_ancre ; P = represente ).
retire_p(recit_passe, p(_, sujet, _, _, _, _, passe, _)).
retire_p(discours, p(_, sujet, Classe, _, _, TD, _, _)) :-
    (   Classe == praticien, TD \== indefini
    ;   TD == demonstratif, memberchk(Classe, [objet, oeuvre])
    ;   Classe == oeuvre, TD \== indefini ).

verifier_p(C) :-
    C = p(La, _, _, N, _, _, _, _), phrase_p(C, Js),
    lire_j([], description-par_construction, La, Js, F0, T),
    lire_j([discours, recit_passe], description-par_construction, La, Js, Fs, T),
    lire_j([], notice-requis, La, Js, N0, T),
    lire_j([discours, recit_passe], notice-requis, La, Js, Nd, T),
    retrait_seul(C, F0, Fs),
    assertion(C-Nd == C-N0),
    lire_j([discours], description-par_construction, La, Js, Fd, T),
    lire_j([recit_passe], description-par_construction, La, Js, Fr, T),
    verifie_reunion(C, F0, Fd, Fr, Fs),
    atom_length(N, L), once(( sub_string(T, D, L, _, Forme), atom_string(N, Forme) )), Fin is D + L,
    findall(E, ( member(entite(E, _, Pa), F0), memberchk(passage(Pa, D2, Fin2), F0), D2 < Fin, D < Fin2 ), Es0),
    sort(Es0, Es),
    assertion(C-Es \== C-[]),
    forall(member(E, Es), ( portee_de(F0, E, P0), assertion(C-T-premisse(P0) == C-T-premisse(represente)) )),
    attendu_p(C, Att),
    % prémisse du cadre pont : l'ancrage restreint garde l'objet du verbe de monstration
    ( C = p(_, pont, _, _, _, _, _, _) -> forall(member(E, Es), ( portee_de(N0, E, PN), assertion(C-T-pont_en_notice(PN) == C-T-pont_en_notice(represente)) )) ; true ),
    % une assertion niée n'est jamais touchée
    forall(member(E, Es),
           ( ( niee(F0, E) -> portee_de(F0, E, AttE) ; AttE = Att ), portee_de(Fs, E, P), assertion(C-T-P == C-T-AttE) )),
    forall(( chaque_option(Os1), member(E1, Es), \+ niee(F0, E1) ),
           ( attendu_p(Os1, C, A1), ( Os1 == [discours] -> F1 = Fd ; F1 = Fr ), portee_de(F1, E1, P1),
             assertion(C-T-Os1-P1 == C-T-Os1-A1) )),
    forall(( member(portee(A, represente), N0), memberchk(portee(A, represente), F0) ),
           ( portee_de(Fs, A, PA), assertion(C-ancre(A, PA) == C-ancre(A, represente)) )).

% --- les fiches : listes coordonnées sans verbe ni déterminant ---
terme(en, matiere, silk).    terme(en, matiere, wool).
terme(en, oeuvre, statue).   terme(en, oeuvre, sculpture).
terme(en, neutre, zorblax).
terme(en, autre, lion).      terme(en, autre, rose).      terme(en, autre, king).
terme(fr, matiere, soie).    terme(fr, matiere, laine).
terme(fr, oeuvre, statue).   terme(fr, oeuvre, sculpture).
terme(fr, neutre, zorblax).
terme(fr, autre, lion).      terme(fr, autre, rose).      terme(fr, autre, roi).

% f(Langue, Liste, Compléments, Déterminant) : la liste est la racine et ses conj, les compléments des nmod de la racine
tirer_f(f(La, Items, Comps, Det)) :-
    random_member(La, [fr, en]), random_between(1, 5, K), random_member(Kc, [0, 0, 1, 2]),
    findall(C-M, terme(La, C, M), Tous), random_permutation(Tous, Mel),
    length(Items, K), length(Comps, Kc), append([Items, Comps, _], Mel),
    random_member(Det, [non, non, non, oui]).

phrase_f(f(La, [_-M1|Reste], Comps, Det), Js) :-
    R = j(t1, M1, M1, 'NOUN', [], racine, root),
    (   Det == oui
    ->  ( La == en -> A = a ; member(M1-G, [soie-f, laine-f, statue-f, sculpture-f, zorblax-m, lion-m, rose-f, roi-m]),
                             ( G == f -> A = une ; A = un ) ),
        Debut = [j(d0, A, A, 'DET', ['Definite'='Ind','PronType'='Art'], t1, det), R]
    ;   Debut = [R] ),
    ( La == en -> Et = and, De = of ; Et = et, De = de ),
    suite(Reste, 2, Et, Suite),
    complements(Comps, 1, De, Cs),
    append([Debut, Suite, Cs, [j(pt, '.', '.', 'PUNCT', [], t1, punct)]], Js).
suite([], _, _, []).
suite([_-M|Rs], I, Et, Js) :-
    atom_concat(t, I, T), atom_concat(c, I, C), I1 is I + 1,
    (   Rs == [] -> Sep = j(C, Et, Et, 'CCONJ', [], T, cc) ; Sep = j(C, ',', ',', 'PUNCT', [], T, punct) ),
    Js = [Sep, j(T, M, M, 'NOUN', [], t1, conj)|Js1],
    suite(Rs, I1, Et, Js1).
complements([], _, _, []).
complements([_-M|Rs], I, De, [j(P, De, De, 'ADP', [], E, case), j(E, M, M, 'NOUN', [], t1, nmod)|Js]) :-
    atom_concat(e, I, E), atom_concat(p, I, P), I1 is I + 1,
    complements(Rs, I1, De, Js).

% § 2, D4 : racine sans déterminant ; racine oeuvre, ou deux matières (liste et compléments), ou une avec un neutre,
% et au plus la moitié de la LISTE hors des deux classes
est_fiche([oeuvre-_|_], _, non) :- !.
est_fiche(Items, Comps, non) :-
    Items \= [oeuvre-_|_],
    append(Items, Comps, Tous), aggregate_n(matiere, Tous, Nm), aggregate_n(neutre, Tous, Nn),
    findall(x, ( member(C-_, Items), memberchk(C, [neutre, autre]) ), Hs), length(Hs, Nh), length(Items, N),
    ( Nm >= 2 -> true ; Nm =:= 1, Nn >= 1 ),
    2 * Nh =< N.
aggregate_n(C, Items, N) :- findall(x, member(C-_, Items), L), length(L, N).

% l'assertion du nom après la règle : retirée dans la liste si matiere ou oeuvre, dans les compléments si matiere
attendu_f(oui, liste, Classe, represente, non_ancre) :- memberchk(Classe, [matiere, oeuvre]), !.
attendu_f(oui, complement, matiere, represente, non_ancre) :- !.
attendu_f(_, _, _, P0, P0).

verifier_f(C) :-
    C = f(La, Items, Comps, Det), phrase_f(C, Js),
    lire_j([], description-par_construction, La, Js, F0, T),
    lire_j([discours, recit_passe], description-par_construction, La, Js, Fs, T),
    lire_j([], notice-requis, La, Js, N0, T),
    lire_j([discours, recit_passe], notice-requis, La, Js, Nd, T),
    retrait_seul(C, F0, Fs),
    assertion(C-Nd == C-N0),
    lire_j([discours], description-par_construction, La, Js, Fd, T),
    lire_j([recit_passe], description-par_construction, La, Js, Fr, T),
    msort(F0, S0), msort(Fs, S), msort(Fd, Sd), msort(Fr, Sr),
    assertion(C-discours(Sd) == C-discours(S)), assertion(C-recit_passe(Sr) == C-recit_passe(S0)),
    ( est_fiche(Items, Comps, Det) -> Fiche = oui ; Fiche = non ),
    forall(( member(Role-Noms, [liste-Items, complement-Comps]), member(Classe-M, Noms) ),
           ( findall(E-P0, ( member(entite(E, M, _), F0), memberchk(portee(E, P0), F0) ), Es),
             assertion(C-T-M-premisse(Es) \== C-T-M-premisse([])),
             % la liste est « represente » sans l'option (un complément peut déjà être « oeuvre » dans la lecture de base)
             ( Role == liste -> forall(member(E-P0, Es), assertion(C-T-M-premisse(P0) == C-T-M-premisse(represente)))
             ; true ),
             forall(member(E-P0, Es),
                    ( attendu_f(Fiche, Role, Classe, P0, Att), portee_de(Fs, E, P), assertion(C-T-M-P == C-T-M-Att) )) )).

:- begin_tests(discours_generateur, [condition(base_la(_))]).
test(noms_et_determinants, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur discours, noms : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 300, _), ( tirer_p(C), verifier_p(C) )).
test(fiches, [forall(graine(Nom, G))]) :-
    format(user_error, "générateur discours, fiches : graine ~w = ~w~n", [Nom, G]),
    set_random(seed(G)), forall(between(1, 300, _), ( tirer_f(C), verifier_f(C) )).
:- end_tests(discours_generateur).

% les tirages ne sont pas vides (sans base)
:- begin_tests(discours_tirages).
test(noms, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(La-K-C, ( between(1, 300, _), tirer_p(p(La, K, C, _, _, _, _, _)) ), L0), sort(L0, L),
    assertion(length(L, 20)).
test(fiches, [forall(graine(_, G))]) :-
    set_random(seed(G)),
    findall(f(La, I, Cs, D), ( between(1, 300, _), tirer_f(f(La, I, Cs, D)) ), Tirs),
    findall(La-F, ( member(f(La, I, Cs, D), Tirs), ( est_fiche(I, Cs, D) -> F = oui ; F = non ) ), L0),
    sort(L0, L), assertion(L == [en-non, en-oui, fr-non, fr-oui]),
    % des fiches avec un complément à retirer et avec un complément oeuvre à garder
    assertion(( member(f(_, I1, C1, D1), Tirs), est_fiche(I1, C1, D1), memberchk(matiere-_, C1) )),
    assertion(( member(f(_, I2, C2, D2), Tirs), est_fiche(I2, C2, D2), memberchk(oeuvre-_, C2) )).
test(fiche_attendue_aux_limites) :-
    assertion(est_fiche([matiere-a, matiere-b, autre-c, autre-d], [], non)),       % exactement la moitié
    assertion(\+ est_fiche([matiere-a, matiere-b, autre-c, autre-d, autre-e], [], non)),
    assertion(est_fiche([matiere-a, neutre-b], [], non)),
    assertion(\+ est_fiche([matiere-a, autre-b], [], non)),
    assertion(est_fiche([matiere-a], [matiere-b], non)),                           % un complément compte
    assertion(\+ est_fiche([autre-a], [matiere-b, matiere-c], non)),              % mais pas dans « la moitié de la liste »
    assertion(est_fiche([oeuvre-a, autre-b, autre-c], [], non)),
    assertion(\+ est_fiche([oeuvre-a], [], oui)),
    assertion(\+ est_fiche([matiere-a, matiere-b], [], oui)).
:- end_tests(discours_tirages).
