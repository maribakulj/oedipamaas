:- encoding(utf8).
/*  K2, transformer (docs/SPECIFICATION_K.md, § 1, § 4). Cette opération ne raisonne pas : elle calcule des clés,
    propose des alignements par pivot, et vote. Elle n'efface jamais une forme d'origine, ne fusionne aucune entrée et ne
    donne jamais un statut autre que `proposee`.

    transformer(+Cfg, +Termes, -Resultat)
      Termes     : les termes des importeurs (ressource/6, entree/6, concept/5, relation/6, ...)
      Resultat   : les termes de la transformation :
        - les entrées, avec l'attribut `forme_suspecte` quand la forme d'origine contient un caractère de contrôle (INV-N3) ;
        - cle(Ress, Version, IdOrigine, CleRecherche, CleVote), une par entrée (§ 4) ;
        - alignement/10 : par identité du décalage OMW (WOLF) et par pivot de la traduction anglaise (DBnary) ;
        - rang_relation(IdRelation, 2), une par relation de lexicalisation de rang 2 (option `pivot_rang_2`, visible_marque) ;
        - relation(_, lexicalisation, [e(R,V,Id), Concept], alignement_automatique(Regle), ressource_externe, Prov), une
          par alignement de statut `proposee` (aucune pour un alignement de rang 2, `rang_inferieur`) ; la relation est
          `proposee` tant qu'aucun jugement ne la qualifie ;
        - vote/6 : un par couple (clé de vote, concept), recalculable à partir des entrées et des alignements `proposee`.

    La règle du pivot de DBnary (version 0.1) : une traduction anglaise d'une entrée nominale française désigne le concept
    WordNet dont l'un des lemmes a la même clé de recherche que sa forme écrite (les traits de soulignement des
    lemmes WordNet étant des espaces). C'est une méthode automatique : `proposee`.

    La règle 0.2, `pivot_sens_a_sens_0_2` (docs/PIVOT_SENS_A_SENS.md), sur option `config(regle_pivot_dbnary, R)` : un couple
    (entrée, concept) de la règle 0.1 est au rang 1 quand le concept est déterminé sans choix (accord:determination/3) par les
    traductions attachées à un même sens de l'entrée ; les autres sont gardés au rang 2 (`rang_inferieur`), sans relation de
    lexicalisation ni vote. Au rang 1, la liste Via ne garde, des traductions de la règle 0.1, que celles attachées à un sens qui
    détermine le concept (précision 0.2.1) : le compilateur tient pour couverts les sens des traductions citées.

    Rang 2 visible et marqué (précision 0.3, § 3 bis), avec la règle 0.2 seulement : `config(pivot_rang_2, R2)`, R2 = `cache`
    (défaut : le comportement ci-dessus) ou `visible_marque` : un alignement de rang 2 reçoit le statut `proposee`, donc une
    relation de lexicalisation et des votes, et sa relation est marquée par rang_relation(IdRelation, 2).

    Précision 0.3.2 (§ 3 bis) : avec la règle 0.2, dans les deux modes, un jugement de la configuration qui désigne la
    lexicalisation DBnary d'un couple de rang 2 est une erreur de configuration, levée ici, avant la qualification et toute
    écriture de K (le rang d'un couple n'est connu qu'après les importations et le pivot).

    La règle `pivot_sens_a_sens_0_2_2` (précision 0.2.2) est la règle 0.2 (mêmes méthodes, même rang 2, mêmes options), à
    une différence près : l'inventaire de référence de la détermination est l'inventaire nominal COMPLET du fichier
    `wordnet_fichier` de la configuration, lu une fois, sans la sélection par graines. Un synset déterminé hors de K ne
    donne aucun couple (compté : transformer_couples_determines_hors_de_k).  */
:- module(transformer, [ transformer/3, regle_pivot_dbnary/1, regle_pivot_config/2, pivot_rang_2_config/2, regle_wolf/1,
                         cle_de_l_entree/2, alignements_dbnary/4, alignements_dbnary/5, regle_a_deux_rangs/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(accord, [ determination/3 ]).
:- use_module(importer_wordnet, [ lemmes_de_synsets/3 ]).
:- use_module(cles).
:- use_module(commun_k).
:- use_module(flux).

% la règle du pivot de DBnary par défaut (option absente), et les règles que la configuration peut choisir
regle_pivot_dbnary('pivot_traduction_anglaise_0_1').
regles_pivot_dbnary(['pivot_traduction_anglaise_0_1', 'pivot_sens_a_sens_0_2', 'pivot_sens_a_sens_0_2_2']).
% les règles à deux rangs (le K garde un second rang ; `pivot_rang_2` ne vaut qu'avec elles)
regle_a_deux_rangs('pivot_sens_a_sens_0_2').
regle_a_deux_rangs('pivot_sens_a_sens_0_2_2').
% les règles à deux rangs : la méthode de leurs alignements de rang 1 et celle de leurs alignements de rang 2
regle_pivot_rang_1('pivot_sens_a_sens_0_2').
regle_pivot_rang_2('pivot_forme_seule_0_2').
regle_wolf('identite_du_decalage_omw_0_1').

%!  regle_pivot_config(+Cfg, -Regle)
%   La règle que choisit `config(regle_pivot_dbnary, R)` ; absente : la règle par défaut. Une valeur inconnue, ou une clé
%   déclarée plusieurs fois, est une erreur de configuration (aucun repli).
regle_pivot_config(Cfg, Regle) :-
    findall(V, member(config(regle_pivot_dbnary, V), Cfg), Vs),
    regles_pivot_dbnary(Connues),
    (   Vs = [] -> regle_pivot_dbnary(Regle)
    ;   Vs = [V0]
    ->  (   atom(V0), memberchk(V0, Connues) -> Regle = V0
        ;   erreur_config(regle_pivot_dbnary, valeur_mal_typee(oneof(Connues), V0))
        )
    ;   erreur_config(regle_pivot_dbnary, cle_declaree_plusieurs_fois(Vs))
    ).

%!  pivot_rang_2_config(+Cfg, -R2)
%   Ce que choisit `config(pivot_rang_2, R2)` ; absente : `cache`. Une valeur inconnue, une clé déclarée plusieurs fois, ou
%   `visible_marque` sans une règle à deux rangs (0.2 ou 0.2.2), est une erreur de configuration (§ 3 bis ; aucun repli).
pivot_rang_2_config(Cfg, R2) :-
    regle_pivot_config(Cfg, Regle),
    findall(V, member(config(pivot_rang_2, V), Cfg), Vs),
    valeurs_pivot_rang_2(Connues),
    (   Vs = [] -> R2 = cache
    ;   Vs = [V0]
    ->  (   atom(V0), memberchk(V0, Connues) -> R2 = V0
        ;   erreur_config(pivot_rang_2, valeur_mal_typee(oneof(Connues), V0))
        )
    ;   erreur_config(pivot_rang_2, cle_declaree_plusieurs_fois(Vs))
    ),
    (   R2 == visible_marque, \+ regle_a_deux_rangs(Regle)
    ->  erreur_config(pivot_rang_2, exige_la_regle(pivot_sens_a_sens_0_2, Regle))
    ;   true
    ).
valeurs_pivot_rang_2([cache, visible_marque]).

% les alignements tels que la suite les emploie : avec `visible_marque`, un alignement de rang 2 est proposé comme un autre
selon_pivot_rang_2(cache, Als, Als).
selon_pivot_rang_2(visible_marque, Als0, Als) :- maplist(rang_2_propose, Als0, Als).

rang_2_propose(alignement(Id, R, V, E, P, VP, C, M, rang_inferieur, Via),
               alignement(Id, R, V, E, P, VP, C, M, proposee, Via)) :- !.
rang_2_propose(A, A).

%!  controler_jugements_de_rang_2(+Cfg, +Als)
%   Als : les alignements tels que la règle du pivot les rend, avant le choix de `pivot_rang_2`. Le premier jugement de la
%   configuration (ordre de lecture) qui désigne la lexicalisation DBnary d'un couple de rang 2 lève une erreur de
%   configuration qui nomme le jugement et le couple (précision 0.3.2), quels que soient son statut et son périmètre.
%   La règle 0.1 ne rend aucun alignement de rang 2 : elle n'est pas concernée.
controler_jugements_de_rang_2(Cfg, Als) :-
    (   member(jugement(Etiquette, Selecteur, _, _, _, _, _, _, _, _), Cfg),
        designe_un_couple_de_rang_2(Selecteur, Als, Entree, Concept)
    ->  erreur_config(jugements, jugement_sur_un_couple_de_rang_2(Etiquette, Entree, Concept))
    ;   true
    ).

% les deux sélecteurs d'un jugement qui désignent une lexicalisation (qualifier.pl) : par la ressource, l'entrée et le concept, ou
% par l'identifiant de la relation (celui que `visible_marque` lui donne, qu'elle existe ou non dans ce K)
designe_un_couple_de_rang_2(lexicalisation(dbnary_fr, E, C), Als, E, C) :-
    regle_pivot_rang_2(Regle2),
    memberchk(alignement(_, dbnary_fr, _, E, _, _, C, alignement_automatique(Regle2), _, _), Als).
designe_un_couple_de_rang_2(rel(Id), Als, E, C) :-
    regle_pivot_rang_2(Regle2),
    M = alignement_automatique(Regle2),
    member(alignement(_, dbnary_fr, V, E, _, _, C, M, _, _), Als),
    id_relation(lexicalisation, [e(dbnary_fr, V, E), C], M, ressource_externe, Id),
    !.

% les marques : une par relation dont la méthode est celle des alignements de rang 2 (I10)
marques_de_rang_2(Rels, Marques) :-
    regle_pivot_rang_2(Regle2),
    findall(rang_relation(Id, 2),
            member(relation(Id, lexicalisation, _, alignement_automatique(Regle2), _, _), Rels),
            Marques).

transformer(Cfg, Termes, Resultat) :-
    cfg_valeur(Cfg, pivot, Pivot),                     % wordnet30
    regle_pivot_config(Cfg, ReglePivot),
    pivot_rang_2_config(Cfg, Rang2),
    include(est_entree, Termes, Entrees0),
    maplist(marquer_suspecte, Entrees0, Entrees),
    findall(cle(R, V, I, K, K), ( member(E, Entrees), E = entree(R, V, I, _, _, _), cle_de_l_entree(E, K) ), Cles),
    length(Cles, NC), compter(transformer_cles, NC),
    findall(S, ( member(entree(_, _, _, _, _, A), Entrees), memberchk(forme_suspecte-_, A), S = x ), Susp), length(Susp, NSusp),
    compter(transformer_formes_suspectes, NSusp),
    findall(ressource(Id, V, L, Fam, So, D), member(ressource(Id, V, L, Fam, So, D), Termes), Ress),
    versions_du_pivot(Ress, Termes, Pivot, VPivot),
    alignements_wolf(Entrees, Pivot, VPivot, AlW),
    alignements_dbnary_de_la_configuration(ReglePivot, Cfg, Entrees, Pivot, VPivot, AlD0),
    controler_jugements_de_rang_2(Cfg, AlD0),
    selon_pivot_rang_2(Rang2, AlD0, AlD),
    append(AlW, AlD, Als),
    length(Als, NA), compter(transformer_alignements, NA),
    exiger_non_vide('INV-E1', 'alignements', NA),
    % seuls les alignements proposés donnent une relation et des votes (un alignement de rang 2 resté `rang_inferieur` est
    % gardé, sans effet)
    include(alignement_propose, Als, AlsP),
    identites_alignees(AlsP, Need),
    index_des_entrees(Entrees, Need, IdxE),
    findall(R, ( member(A, AlsP), relation_d_alignement(A, IdxE, R) ), Rels0),
    sort(Rels0, Rels),
    marques_de_rang_2(Rels, Marques),
    (   Rang2 == visible_marque
    ->  length(Marques, NM), compter(transformer_relations_de_rang_2, NM)
    ;   true
    ),
    votes(AlsP, Need, Ress, Cles, Votes),
    length(Votes, NV), compter(transformer_votes, NV),
    exiger_non_vide('INV-E1', 'votes', NV),
    append([Entrees, Cles, Als, Rels, Marques, Votes], Resultat).

% la version du pivot : celle de sa déclaration ; un pivot non déclaré n'est pas une erreur de la transformation (INV-R1, sur la
% référence au pivot, le dira : le validateur) : l'alignement cite alors la version de ses concepts, ou la chaîne vide
ressource_version(Ress, Id, V) :-
    (   memberchk(ressource(Id, V0, _, _, _, _), Ress) -> V = V0
    ;   V = ''
    ).

est_entree(entree(_, _, _, _, _, _)).

marquer_suspecte(entree(R, V, I, F, P, A), entree(R, V, I, F, P, A1)) :-
    (   forme_suspecte(F, controle(Cs)), \+ memberchk(forme_suspecte-_, A)
    ->  maplist([C, X]>>format(atom(X), 'U+~|~`0t~16r~4+', [C]), Cs, Xs),
        append(A, [forme_suspecte-Xs], A1)
    ;   A1 = A
    ).

versions_du_pivot(Ress, Termes, Pivot, V) :-
    (   memberchk(ressource(Pivot, V0, _, _, _, _), Ress) -> V = V0
    ;   member(concept(_, Pivot, V1, _, _), Termes) -> V = V1
    ;   V = ''
    ).

% --- WOLF : l'identité du décalage OMW -------------------------------------------------------------------------------
alignements_wolf(Entrees, Pivot, VPivot, Als) :-
    regle_wolf(Regle),
    findall(al(Id, wolf, V, I, Pivot, VPivot, C, alignement_automatique(Regle), proposee, []),
            ( member(entree(wolf, V, I, _, _, A), Entrees), memberchk(concept-C, A),
              id_alignement(wolf, V, I, C, Id) ),
            Als0),
    maplist(al_en_alignement, Als0, Als).

id_alignement(R, V, I, C, Id) :-
    format(atom(T), '~w|~w|~w|~w', [R, V, I, C]),
    crypto_hash(T, H), id_court(H, Cc), atom_concat('aln:', Cc, Id).
crypto_hash(T, H) :- use_module(library(crypto)), crypto_data_hash(T, H, [algorithm(sha256), encoding(utf8)]).

alignement_propose(alignement(_, _, _, _, _, _, _, _, proposee, _)).

% --- DBnary : le pivot de la traduction anglaise ------------------------------------------------------------------------
%!  alignements_dbnary(+Regle, +Entrees, +Pivot, +VPivot, -Als)
%   Les alignements de DBnary selon la règle choisie. alignements_dbnary/4 est la règle 0.1 (celle que l'extraction par graines
%   emploie quelle que soit la règle choisie : les cibles de rang 2 sont gardées dans K, leurs synsets doivent y être).
%   La règle 0.2.2 n'est pas servie ici : elle lit le fichier WordNet de la configuration (ci-dessous).
alignements_dbnary(pivot_traduction_anglaise_0_1, Entrees, Pivot, VPivot, Als) :-
    alignements_dbnary(Entrees, Pivot, VPivot, Als).
alignements_dbnary(pivot_sens_a_sens_0_2, Entrees, Pivot, VPivot, Als) :-
    pivot_traduction(Entrees, Pivot, VPivot, Als01, Index, IriDe),
    determinations_de_rang_1(Entrees, IriDe, Index, Rang1),
    rangs_des_alignements(pivot_sens_a_sens_0_2, Als01, Rang1, Als).

alignements_dbnary_de_la_configuration(pivot_traduction_anglaise_0_1, _, Entrees, Pivot, VPivot, Als) :-
    alignements_dbnary(pivot_traduction_anglaise_0_1, Entrees, Pivot, VPivot, Als).
alignements_dbnary_de_la_configuration(pivot_sens_a_sens_0_2, _, Entrees, Pivot, VPivot, Als) :-
    alignements_dbnary(pivot_sens_a_sens_0_2, Entrees, Pivot, VPivot, Als).
% 0.2.2 : la détermination se calcule sur l'inventaire complet, les couples sont ceux de la règle 0.1 sur K
alignements_dbnary_de_la_configuration(pivot_sens_a_sens_0_2_2, Cfg, Entrees, Pivot, VPivot, Als) :-
    cfg_typee(Cfg, wordnet_fichier, atom, Fichier),
    inventaire_de_reference(Fichier, Reference),
    pivot_traduction(Entrees, Pivot, VPivot, Als01, IndexK, IriDe),
    exiger_extrait_de_la_reference(Fichier, IndexK, Reference),
    determinations_de_rang_1(Entrees, IriDe, Reference, Rang1Reference),
    % un synset déterminé hors de K ne donne aucun couple : écarté avant le contrôle de l'inclusion dans la règle 0.1
    assoc_to_values(IndexK, ConceptsParCle), append(ConceptsParCle, ConceptsK0), sort(ConceptsK0, ConceptsK),
    findall(C-t, member(C, ConceptsK), CKs), list_to_assoc(CKs, DansK),
    partition(couple_dans_k(DansK), Rang1Reference, Rang1, HorsDeK),
    length(HorsDeK, NHors), compter(transformer_couples_determines_hors_de_k, NHors),
    rangs_des_alignements(pivot_sens_a_sens_0_2_2, Als01, Rang1, Als).

couple_dans_k(DansK, (_-C)-_) :- get_assoc(C, DansK, _).

%!  inventaire_de_reference(+Fichier, -Inventaire)
%   Clé de recherche d'un lemme nominal -> ses synsets (liste ordonnée), sur TOUT le fichier data.noun : les lemmes et les clés
%   sont ceux des entrées wordnet30 que l'importeur en tire (traits de soulignement lus comme des espaces).
inventaire_de_reference(Fichier, Inventaire) :-
    lemmes_de_synsets(n, Fichier, Lemmes),
    findall(K-C, ( member(lemme(O, Lemme), Lemmes), format(atom(O8), '~|~`0t~d~8+', [O]), id_wn(O8, n, C),
                   cle_du_lemme(Lemme, K) ),
            Ps0),
    sort(Ps0, Ps),
    list_to_assoc_multi(Ps, Inventaire).

cle_du_lemme(Lemme, Cle) :-
    atomic_list_concat(Mots, '_', Lemme), atomic_list_concat(Mots, ' ', L2), cle_recherche(L2, Cle).

% K est un extrait de la ressource de référence : un couple (clé, synset) de K absent du fichier lu rendrait la détermination
% fausse sans le dire ; c'est une erreur, jamais ignorée
exiger_extrait_de_la_reference(Fichier, IndexK, Reference) :-
    assoc_to_list(IndexK, Paires),
    (   member(K-Cs, Paires), member(C, Cs), \+ ( get_assoc(K, Reference, Rs), memberchk(C, Rs) )
    ->  throw(error(k_lecture('INTERNE', pivot_sens_a_sens_0_2_2,
                              lemme_de_k_absent_de_l_inventaire_de_reference(Fichier, K, C)), _))
    ;   true
    ).

% I1 : le rang 1 est inclus dans la règle 0.1 ; un couple déterminé hors d'elle serait une erreur interne, jamais un oubli
rangs_des_alignements(Regle, Als01, Rang1, Als) :-
    findall(E-C, member(alignement(_, _, _, E, _, _, C, _, _, _), Als01), Couples01), sort(Couples01, Couples),
    pairs_keys(Rang1, Couples1),
    ord_subtract(Couples1, Couples, Hors),
    (   Hors == [] -> true
    ;   throw(error(k_lecture('INTERNE', Regle, rang_1_hors_de_la_regle_0_1(Hors)), _))
    ),
    list_to_assoc(Rang1, R1),
    maplist(rang_de_l_alignement(R1), Als01, Als).

alignements_dbnary(Entrees, Pivot, VPivot, Als) :-
    pivot_traduction(Entrees, Pivot, VPivot, Als, _, _).

rang_de_l_alignement(R1, alignement(Id, R, V, E, P, VP, C, _, _, Via), alignement(Id, R, V, E, P, VP, C, M, S, Via1)) :-
    (   get_assoc(E-C, R1, Sens)
    ->  regle_pivot_rang_1(Regle1), M = alignement_automatique(Regle1), S = proposee,
        findall(T, ( member(d(_, _, Ts), Sens), member(T, Ts) ), Ts0), sort(Ts0, Attachees),
        ord_intersection(Via, Attachees, Traductions),
        findall(determination(Sd, J), member(d(Sd, J, _), Sens), Dets),
        append(Traductions, Dets, Via1)
    ;   regle_pivot_rang_2(Regle2), M = alignement_automatique(Regle2), S = rang_inferieur, Via1 = Via
    ).

%!  determinations_de_rang_1(+Entrees, +IriDe, +Inventaire, -Rang1)
%   Rang1 : les paires (E-C)-[d(S, J, Traductions), ...] triées : pour chaque entrée nominale E (les clés de IriDe) et chaque sens
%   S qu'elle déclare, les clés des formes des traductions de l'entrée lue attachées à S déterminent, ou non, un concept C
%   (accord:determination/3) ; J est la justification, Traductions les identités des traductions attachées à S. Une traduction
%   sans sens attaché n'entre dans aucun ensemble.
determinations_de_rang_1(Entrees, IriDe, Index, Rang1) :-
    findall((Iri-S)-(K-T), ( member(entree(dbnary_fr, _, T, F, _, A), Entrees), memberchk(traduction_de-Iri, A), memberchk(langue-en, A),
                             atom(F), memberchk(sens-Ss, A), member(S, Ss), cle_recherche(F, K) ), KPs0),
    keysort(KPs0, KPs1), group_pairs_by_key(KPs1, KGs), list_to_assoc(KGs, DuSens),
    findall(E-S, ( member(entree(dbnary_fr, _, E, _, _, A), Entrees), memberchk(langue-fr, A), memberchk(categorie-noun, A),
                   memberchk(sens-Ss, A), member(S, Ss) ), ESs0),
    sort(ESs0, ESs),
    findall((E-C)-d(S, J, Ts),
            ( member(E-S, ESs), get_assoc(E, IriDe, IriE), get_assoc(IriE-S, DuSens, KTs),
              pairs_keys_values(KTs, Ks, Ts),
              determination(Ks, Index, determine(C, J)) ),
            Ds0),
    sort(Ds0, Ds), group_pairs_by_key(Ds, Rang1).

% la règle 0.1, avec l'inventaire nominal et l'IRI lue de chaque entrée nominale
pivot_traduction(Entrees, Pivot, VPivot, Als, Index, IriDe) :-
    regle_pivot_dbnary(Regle),
    % l'index des lemmes WordNet : clé de recherche du lemme (traits de soulignement -> espaces) -> concepts
    % (les concepts NOMINAUX seulement : une entrée nominale ne s'aligne jamais sur un verbe ou un adjectif de WordNet, quand
    % WordNet les a lus aussi ; le K de la verticale n'a que des noms)
    findall(K-C, ( member(entree(wordnet30, _, _, Lemme, _, A), Entrees), memberchk(categorie-n, A), memberchk(concept-C, A),
                   cle_du_lemme(Lemme, K) ), Ps0),
    sort(Ps0, Ps),
    list_to_assoc_multi(Ps, Index),
    % les traductions de chaque entrée nominale
    findall(E-Tr, ( member(entree(dbnary_fr, _, Tr, F, _, A), Entrees), memberchk(traduction_de-E, A), memberchk(langue-en, A),
                    atom(F) ), TrPaires),
    % les entrées nominales : leur identité E, et l'IRI de l'entrée lue (le bloc de la provenance) que citent les traductions (`traduction_de`) ;
    % pour une entrée à une étiquette, E est l'IRI ; pour une étiquette d'une entrée à plusieurs étiquettes (importer_dbnary.pl), E est
    % IRI/forme exacte, et ses traductions sont celles de l'entrée
    findall(E-Iri, ( member(entree(dbnary_fr, _, E, _, Prov, A), Entrees), memberchk(langue-fr, A), memberchk(categorie-noun, A),
                     (   Prov = prov(_, bloc(Iri0), _) -> Iri = Iri0 ; Iri = E ) ), EIs0),
    sort(EIs0, EIs1), group_pairs_by_key(EIs1, EIs2), findall(E-I1, member(E-[I1|_], EIs2), EIs),
    pairs_keys(EIs, Es), list_to_assoc(EIs, IriDe),
    % Les index (au lieu d'un parcours de toutes les entrées pour chaque entrée, quadratique) : entrée -> ses traductions (dans
    % l'ordre des entrées), traduction -> ses formes écrites, entrée -> sa version (la première entrée de cette identité)
    keysort(TrPaires, TrPairesTriees), group_pairs_by_key(TrPairesTriees, TrGroupes), list_to_assoc(TrGroupes, TrParEntree),
    % (seules les identités consultées sont indexées : les traductions pour les formes, les entrées nominales pour la version)
    findall(Tr-x, member(_-Tr, TrPaires), TrIds0), sort(TrIds0, TrIds1), list_to_assoc(TrIds1, TrIds),
    findall(Tr-Ft, ( member(entree(dbnary_fr, _, Tr, Ft, _, _), Entrees), get_assoc(Tr, TrIds, _) ), TF0),
    keysort(TF0, TF1), group_pairs_by_key(TF1, TF2), list_to_assoc(TF2, FormesDeTr),
    findall(E-x, member(E, Es), EIds0), list_to_assoc(EIds0, EIds),
    findall(E-V, ( member(entree(dbnary_fr, V, E, _, _, _), Entrees), get_assoc(E, EIds, _) ), EV0),
    keysort(EV0, EV1), group_pairs_by_key(EV1, EV2),
    findall(E-V1, member(E-[V1|_], EV2), EV3), list_to_assoc(EV3, VersionDe),
    findall(al(Id, dbnary_fr, V, E, Pivot, VPivot, C, alignement_automatique(Regle), proposee, Via),
            ( member(E, Es),
              get_assoc(E, VersionDe, V),
              get_assoc(E, IriDe, IriE),
              (   get_assoc(IriE, TrParEntree, Trs) -> true ; Trs = [] ),
              findall(C-Tr, ( member(Tr, Trs), get_assoc(Tr, FormesDeTr, Fts), member(Ft, Fts),
                              cle_recherche(Ft, K), get_assoc(K, Index, Cs), member(C, Cs) ), CTs0),
              sort(CTs0, CTs), pairs_keys(CTs, Cs1), sort(Cs1, Cs2), member(C, Cs2),
              findall(Tr, member(C-Tr, CTs), Via0), sort(Via0, Via),
              id_alignement(dbnary_fr, V, E, C, Id) ),
            Als0),
    maplist(al_en_alignement, Als0, Als).

al_en_alignement(al(A, B, C, D, E, F, G, H, I, J), alignement(A, B, C, D, E, F, G, H, I, J)).

list_to_assoc_multi(Ps, Assoc) :-
    group_pairs_by_key(Ps, Gs), list_to_assoc(Gs, Assoc).

% --- les relations de lexicalisation ---------------------------------------------------------------------------------
% les identités d'entrée e(R,V,I) que citent les alignements : les seules dont les index ci-dessous ont besoin
identites_alignees(Als, Need) :-
    findall(e(R, V, I)-x, member(alignement(_, R, V, I, _, _, _, _, _, _), Als), N0),
    sort(N0, N1), list_to_assoc(N1, Need).

% l'index des entrées par identité : la provenance de la première entrée de chaque identité (le parcours linéaire de toutes les
% entrées pour chaque alignement serait quadratique), pour les seules identités alignées
index_des_entrees(Entrees, Need, Idx) :-
    findall(e(R, V, I)-Prov, ( member(entree(R, V, I, _, Prov, _), Entrees), get_assoc(e(R, V, I), Need, _) ), P0),
    keysort(P0, P1), group_pairs_by_key(P1, P2),
    findall(K-Pr, member(K-[Pr|_], P2), P3), list_to_assoc(P3, Idx).

relation_d_alignement(alignement(_, R, V, I, _, _, C, M, _, _), Idx, Rel) :-
    get_assoc(e(R, V, I), Idx, Prov),
    Args = [e(R, V, I), C],
    id_relation(lexicalisation, Args, M, ressource_externe, Id),
    Rel = relation(Id, lexicalisation, Args, M, ressource_externe, Prov).

% --- les votes ---------------------------------------------------------------------------------------------------------
% un vote par couple (clé de vote, concept) : toutes les entrées alignées qui donnent ce couple, et toutes leurs
% familles ; deux versions d'une même ressource forment une seule famille (par la `famille` de la ressource)
votes(Als, Need, Ress, Cles, Votes) :-
    findall(e(R, V, I)-K, ( member(cle(R, V, I, _, K), Cles), get_assoc(e(R, V, I), Need, _) ), CK0),        % l'index des clés de vote par entrée (non quadratique)
    keysort(CK0, CK1), group_pairs_by_key(CK1, CK2), list_to_assoc(CK2, CleDe),
    findall((K-C)-e(R, V, I),
            ( member(alignement(_, R, V, I, _, _, C, _, _, _), Als), get_assoc(e(R, V, I), CleDe, Ks), member(K, Ks) ), Ps0),
    keysort(Ps0, Ps),
    group_pairs_by_key(Ps, Gs),
    findall(vote(Id, K, C, Es, Fs, proposee),
            ( member((K-C)-Es0, Gs), sort(Es0, Es),
              findall(F, ( member(e(R, V, _), Es), famille(Ress, R, V, F) ), Fs0), sort(Fs0, Fs),
              empreinte_vote(K, C, Id) ),
            Votes),
    true.

famille(Ress, R, _, F) :- ( memberchk(ressource(R, _, _, F0, _, _), Ress) -> F = F0 ; F = inconnue ).

empreinte_vote(K, C, Id) :-
    format(atom(T), '~w|~w', [K, C]), crypto_hash(T, H), id_court(H, Cc), atom_concat('vote:', Cc, Id).
