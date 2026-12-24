/*  La compilation des lectures contextualisées (lectures.pl) en une suffisante et une nécessaire (spécification de l'étape 1, §§ 3, 11
    (A1, A2, A3, A5) et 13). Module général : aucune langue, aucun vocabulaire. Les atomes sont des termes opaques ; seuls « et » et
    « ou » sont des connecteurs.

    compiler_lectures(+Faits, -compilation(Suff, Nec, Statut, Raisons))
        Suff      la conjonction de tous les faits d'au moins une lecture admissible (les options entières, à variables partagées) ;
        Nec       la nécessaire à contextes imbriqués (A1) : les faits du nœud, et pour chaque site ouvert sous lui le « ou » des
                  branches restantes ; un fait dont le contexte n'est pas un nœud n'y entre pas ;
        Statut    compilee si aucune raison, sinon partielle ;
        Raisons   triées : lectures_en_desaccord(Site), aucune_lecture_admissible(Site), trop_de_lectures(Produit).
    Formules en forme canonique : « et » et « ou » aplatis, triés, sans doublon ; un seul élément est rendu nu ; une formule vide
    (vraie de tout) est l'atome aucune. Au-delà de la borne (le produit des arités des « ou » de la suffisante, ou de la nécessaire,
    dépasse 4 096), aucune formule n'est rendue : Suff = Nec = aucune, et l'appelant garde sa compilation d'avant.

    projeter_formule(+Noms, +Formule0, -Formule)   retire (rend vrais) les atomes dont le foncteur n'est pas dans Noms
    retirer_atomes(+Atomes, +Formule0, -Formule)   retire (rend vrais) ces atomes
    implique_formule(+F, +G)                       F implique G, les atomes pris comme des propositions (échec au-delà de la borne)
    clause_de_formule(+F, -Atomes)                 les atomes d'une clause de la forme disjonctive de F, une à une au retour arrière
*/
:- module(lectures_compilation, [ compiler_lectures/2,        % +Faits, -compilation(Suff, Nec, Statut, Raisons)
                                  conjonction_canonique/2,    % +Formules, -Formule
                                  projeter_formule/3,         % +Noms, +Formule0, -Formule
                                  retirer_atomes/3,           % +Atomes, +Formule0, -Formule
                                  implique_formule/2,         % +F, +G
                                  clause_de_formule/2         % +F, -Atomes
                                ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(aggregate)).
:- use_module(library(solution_sequences)).
:- use_module(library(error)).
:- use_module(lectures).

compiler_lectures(Faits, compilation(Suff, Nec, Statut, Raisons)) :-
    must_be(list, Faits),
    analyser_lectures(Faits, analyse(_, Arbre, Restants, Raisons0)),
    simplifier(et(Restants), S0),
    necessaire_du_noeud(Arbre, N1), simplifier(N1, N0),
    borne_des_lectures(Borne),
    produit_des_arites([S0], Ps), produit_des_arites([N0], Pn),
    Produit is max(Ps, Pn),
    (   Produit > Borne
    ->  Suff = aucune, Nec = aucune, sort([trop_de_lectures(Produit)|Raisons0], Raisons)
    ;   rendre(S0, Suff), rendre(N0, Nec), Raisons = Raisons0
    ),
    ( Raisons == [] -> Statut = compilee ; Statut = partielle ).

necessaire_du_noeud(noeud(Faits, Ouverts), et(Cs)) :-
    maplist(necessaire_du_site, Ouverts, Ds),
    append(Faits, Ds, Cs).
necessaire_du_site(ouvert(_, _, Branches), ou(Fs)) :- maplist(necessaire_de_la_branche, Branches, Fs).
necessaire_de_la_branche(_-Noeud, F) :- necessaire_du_noeud(Noeud, F).

conjonction_canonique(Fs, F) :- must_be(list, Fs), simplifier(et(Fs), F0), rendre(F0, F).

rendre(et([]), aucune) :- !.
rendre(F, F).

% la forme canonique : et([]) est « vrai » ; une branche vraie rend son « ou » vrai (A1)
simplifier(et(Fs), G) :- !,
    maplist(simplifier, Fs, Gs0),
    foldl(aplatir(et), Gs0, Gs1, []), sort(Gs1, Gs),
    ( Gs = [U] -> G = U ; G = et(Gs) ).
simplifier(ou(Fs), G) :- !,
    must_be(list, Fs),
    ( Fs == [] -> domain_error(disjonction_non_vide, Fs) ; true ),
    maplist(simplifier, Fs, Gs0),
    (   memberchk(et([]), Gs0) -> G = et([])
    ;   foldl(aplatir(ou), Gs0, Gs1, []), sort(Gs1, Gs),
        ( Gs = [U] -> G = U ; G = ou(Gs) )
    ).
simplifier(A, A).

aplatir(Op, F, L0, L) :- ( F =.. [Op, Fs], is_list(Fs) -> append(Fs, L, L0) ; L0 = [F|L] ).

% --- Les projections ------------------------------------------------------------------------------------------------------------

projeter_formule(Noms, F0, F) :- must_be(list(atom), Noms), formule(F0, F1), filtrer(hors(Noms), F1, F2), simplifier(F2, F3), rendre(F3, F).
hors(Noms, A) :- functor(A, N, _), \+ memberchk(N, Noms).

retirer_atomes(As, F0, F) :- must_be(list, As), formule(F0, F1), filtrer(parmi(As), F1, F2), simplifier(F2, F3), rendre(F3, F).
parmi(As, A) :- memberchk(A, As).

formule(aucune, et([])) :- !.
formule(F, F).

% filtrer(:Retire, +F0, -F) : un atome retiré devient « vrai »
filtrer(R, et(Fs), et(Gs)) :- !, maplist(filtrer(R), Fs, Gs).
filtrer(R, ou(Fs), ou(Gs)) :- !, maplist(filtrer(R), Fs, Gs).
filtrer(R, A, G) :- ( call(R, A) -> G = et([]) ; G = A ).

% --- L'implication propositionnelle ---------------------------------------------------------------------------------------------

implique_formule(F, G) :-
    formule(F, F1), formule(G, G1),
    borne_des_lectures(B), B1 is B + 1,
    aggregate_all(count, limit(B1, clause_de(F1, _)), K), K =< B,
    forall(clause_de(F1, C), satisfaite(G1, C)).

clause_de_formule(F0, C) :- formule(F0, F), clause_de(F, C).

clause_de(et(Fs), C) :- !, clauses_de(Fs, C).
clause_de(ou(Fs), C) :- !, member(F, Fs), clause_de(F, C).
clause_de(A, [A]).
clauses_de([], []).
clauses_de([F|Fs], C) :- clause_de(F, C1), clauses_de(Fs, C2), append(C1, C2, C).
satisfaite(et(Fs), C) :- !, forall(member(F, Fs), satisfaite(F, C)).
satisfaite(ou(Fs), C) :- !, member(F, Fs), satisfaite(F, C), !.
satisfaite(A, C) :- member(X, C), X == A, !.
