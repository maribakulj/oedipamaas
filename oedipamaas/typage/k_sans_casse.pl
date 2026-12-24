/*  Le K des inventaires du typage (docs/ETAPE2_SENS_LIBELLES.md, § 4.7, « Casse ») : l'inventaire d'un mot est clos sans tenir
    compte de la casse. Les synsets d'un lemme à majuscule appartiennent à l'inventaire du mot en minuscules, et réciproquement.
    Les deux langues. Les faits et leur fondement restent ceux de K (k/adaptateur_historique.pl), lu sous chaque graphie de
    casse ; K lui-même n'est pas modifié, et rien hors du typage ne lit ce module.

    indexer                     (re)construit l'index des lemmes à majuscule sur le WordNet et le WOLF chargés ; à appeler après
                                tout (re)chargement, avant le premier appel : sans index, sens/4 lève une erreur
    sens(L, Cat, Mot, S)        les synsets de Mot, de ses lemmes d'autre casse compris (sans doublon, triés)
    exhaustif/1, fondement/2    ceux de K  */
:- module(typage_k_sans_casse, [ indexer/0, sens/4, exhaustif/1, fondement/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module('../k/adaptateur_historique', []).

% autre_casse(Langue, Minuscules, Lemme) : un lemme qui porte au moins une majuscule ; indexe : l'index est construit
:- dynamic autre_casse/3, indexe/0.

indexer :-
    retractall(autre_casse(_, _, _)), retractall(indexe),
    findall(M, wordnet:s(_, _, M, _, _, _), En), indexer_langue(en, En),
    findall(M, ressources:wolf(_, M), Fr), indexer_langue(fr, Fr),
    assertz(indexe).

indexer_langue(L, Mots0) :-
    ( Mots0 \== [] -> true ; domain_error(ensemble_non_vide, lemmes(L)) ),
    sort(Mots0, Mots),
    forall(( member(M, Mots), downcase_atom(M, C), C \== M ), assertz(autre_casse(L, C, M))).

% le mot en minuscules et les lemmes d'autre casse qui l'écrivent (avec les graphies de K : espaces ou traits d'union)
graphie_de_casse(L, Mot, G) :-
    ( indexe -> true ; throw(error(existence_error(index_de_casse, L), context(typage_k_sans_casse:sens/4, _))) ),
    downcase_atom(Mot, Min),
    (   G = Min
    ;   espacement(Min, E), autre_casse(L, E, G)
    ).

espacement(W, W).
espacement(W, E) :- sub_atom(W, _, _, _, '-'), atomic_list_concat(Ps, '-', W), atomic_list_concat(Ps, ' ', E).
espacement(W, E) :- sub_atom(W, _, _, _, ' '), atomic_list_concat(Ps, ' ', W), atomic_list_concat(Ps, '-', E).

porte(L, Cat, Mot, S, G) :- graphie_de_casse(L, Mot, G), adaptateur_historique:sens(L, Cat, G, S).

sens(L, Cat, Mot, S) :-
    atom(Mot),
    findall(S0, porte(L, Cat, Mot, S0, _), Ss0), sort(Ss0, Ss),
    member(S, Ss).

exhaustif(Fait) :- adaptateur_historique:exhaustif(Fait).

fondement(sens(L, Cat, Mot, S), F) :- !,
    atom(Mot),
    findall(G, porte(L, Cat, Mot, S, G), Gs0), sort(Gs0, [G1|_]),
    adaptateur_historique:fondement(sens(L, Cat, G1, S), F).
fondement(Fait, F) :- adaptateur_historique:fondement(Fait, F).
