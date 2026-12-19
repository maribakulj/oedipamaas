/*  D2 : le CONTEXTE de chaque nom propre du premier segment d'un libellé d'individu (même parcours que definitions:noms/2 :
    suite_propre/2), pour mesurer la règle générale proposée : « un nom propre introduit par une préposition de liaison (of, de, du, des, d',
    von…) dont le mot précédent est un nom COMMUN est le complément d'un nom de relation (« père de Marie », « évêque de Paris »), pas un nom de
    la personne ».
        ctx = debut           aucun mot avant le nom (ou ponctuation seule)
              apres_commun    précédé directement d'un mot non propre (« the apostle Peter », « le charpentier Joseph »)
              complement      précédé d'un lien (of/de/du/des/d'/d’) lui-même précédé d'un mot NON propre : « the father of Mary », « évêque de Paris »
              apres_propre    précédé d'un lien précédé d'un mot propre (le nom composé « Joseph of Nazareth » est UNE suite : ce cas ne se produit que si
                              le dépôt ne l'a pas joint ; compté pour le voir)
    Sortie : notation, langue, cle, ctx, mot_avant, gardee_par_le_filtre(oui|non)
    swipl d2_contexte.pl BASE SORTIE.tsv   */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(definitions)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(error)).

main([Base, Sortie]) :-
    absolute_file_name(Base, B, [file_type(directory), access(read)]),
    oedipamaas:charger_base(B),
    forall(member(F, ['/libelles_lus', '/definitions_index']), ( atom_concat(B, F, C), use_module(C, []) )),
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]) ), Ps0), sort(Ps0, Ps),
    open(Sortie, write, S), nb_setval(n, 0),
    format(S, "notation\tlangue\tcle\tctx\tmot_avant\tgardee\n", []),
    nb_setval(echecs, 0),
    forall(member(N-L, Ps), traiter(N, L, S)),
    close(S), nb_getval(n, Nb), nb_getval(echecs, Ne), must_be(positive_integer, Nb),
    format(user_error, "individus lus : ~d ; lectures en echec (conditions/7 aurait donne []) : ~d~n", [Nb, Ne]).

traiter(N, L, S) :-
    definitions:type_libelle(N, Type), memberchk(Type, [individu, recit]),
    libelles_lus:partie(N, L, 1, _, _, _, Ph), !,
    (   traiter_(N, L, Ph, S) -> true ; nb_getval(echecs, E), E1 is E + 1, nb_setval(echecs, E1) ).
traiter(_, _, _).
traiter_(N, L, Ph, S) :-
    b_setval(definitions_langue, L),
    definitions:mots(Ph, Ws), definitions:avant_deux_points(Ws, Ws0), definitions:premier_segment(Ws0, Ws1),
    definitions:nom_de_la_notation(N, Kn),
    definitions:noms(Ws1, Ks00), definitions:noms_de_la_personne(Kn, Ks00, Ks0),
    nb_getval(n, X), X1 is X + 1, nb_setval(n, X1),
    forall(( append(Avant, [M|Reste], Ws1), definitions:propre(M), \+ definitions:dans_une_suite(Avant),
             definitions:suite(Reste, S1), Suite = [M|S1], definitions:noms_de(Suite, K) ),
           ( contexte(Avant, Ctx, MA), ( memberchk(K, Ks0) -> G = oui ; G = non ),
             format(S, "~w\t~w\t~w\t~w\t~w\t~w\n", [N, L, K, Ctx, MA, G]) )).

forme(mot(_, F, _, _, _, _, _, _, _), F).
lien(F) :- downcase_atom(F, W), memberchk(W, [of, de, du, des, 'd\'', 'd’', von, van, da, di]).
contexte([], debut, '-') :- !.
contexte(Avant, Ctx, MA) :-
    last(Avant, P), forme(P, FP),
    (   lien(FP)
    ->  ( append(Av2, [_], Avant), last(Av2, Q) -> forme(Q, FQ), MA0 = FQ ; Q = none, MA0 = '-' ),
        atomic_list_concat([FP, '<', MA0], MA),
        (   Q \== none, definitions:propre(Q) -> Ctx = apres_propre ; Ctx = complement )
    ;   MA = FP, ( definitions:propre(P) -> Ctx = apres_propre ; Ctx = apres_commun )
    ).
