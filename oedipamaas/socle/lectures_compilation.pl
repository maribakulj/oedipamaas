/*  La compilation des lectures contextualisées (lectures.pl) en une suffisante et une nécessaire (spécification de l'étape 1, §§ 3, 11
    (A1, A2, A3, A5, A6), 13 et 14). Module général : aucune langue, aucun vocabulaire. Les atomes sont des termes opaques ; seuls « et » et
    « ou » sont des connecteurs.

    compiler_lectures(+Faits, -compilation(Suff, Nec, Statut, Raisons))
        Suff      la conjonction de tous les faits d'au moins une lecture admissible (les options entières, à variables partagées) ;
        Nec       la nécessaire à contextes imbriqués (A1) : les faits du nœud, et pour chaque site ouvert sous lui le « ou » des
                  branches restantes ; un fait dont le contexte n'est pas un nœud n'y entre pas ;
        Statut    compilee si aucune raison, sinon partielle ;
        Raisons   triées : lectures_en_desaccord(Site), aucune_lecture_admissible(Site), trop_de_lectures(Produit).
    Formules en forme canonique : « et » et « ou » aplatis, sans doublon ; un seul élément est rendu nu ; une formule vide
    (vraie de tout) est l'atome aucune ; un « ou » qui a une branche vraie est vrai.

    L'ordre (A6, § 14) : identifiant du site, puis identifiant de la valeur (l'ordre standard du terme) ; puis les atomes du noyau,
    dans l'ordre de leurs identifiants de mot ; un atome commun à deux options prend la place de sa première option. Les branches
    du « ou » d'un site sont dans l'ordre des valeurs. Un identifiant de mot est le (Phrase, Rang) d'une variable v(e_P_I) ou
    v(v_P_I). À place égale, et dans un fait lui-même : les identifiants de mot, les termes sans mot après ceux qui en ont, puis
    l'ordre standard. Au-delà de la borne (le produit des arités des « ou » de la suffisante, ou de la nécessaire,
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
:- use_module(library(pairs)).
:- use_module(library(aggregate)).
:- use_module(library(solution_sequences)).
:- use_module(library(error)).
:- use_module(lectures).

compiler_lectures(Faits, compilation(Suff, Nec, Statut, Raisons)) :-
    must_be(list, Faits),
    analyser_lectures(Faits, analyse(_, Arbre, _, Raisons0), Places),
    suffisante(Places, S0),
    necessaire_du_noeud(Arbre, noyau, N0),
    borne_des_lectures(Borne),
    produit_des_arites([S0], Ps), produit_des_arites([N0], Pn),
    Produit is max(Ps, Pn),
    (   Produit > Borne
    ->  Suff = aucune, Nec = aucune, sort([trop_de_lectures(Produit)|Raisons0], Raisons)
    ;   rendre(S0, Suff), rendre(N0, Nec), Raisons = Raisons0
    ),
    ( Raisons == [] -> Statut = compilee ; Statut = partielle ).

% la suffisante : les atomes des faits admissibles, chacun à la place de son option (le premier, s'il est commun à plusieurs)
suffisante(Places, F) :-
    findall(k(P, M, A)-A,
            ( member(Place-Fait, Places), cle_de_place(Place, P), ordonner_formule(Fait, G), conjoints(G, As),
              member(A, As), cle_de_mots(A, M) ),
            Ks0),
    msort(Ks0, Ks),
    pairs_values(Ks, As0),
    list_to_set(As0, As1),
    conjonction(As1, F).

% la nécessaire du nœud de place Place : les faits du nœud, et pour chaque site ouvert le « ou » de ses branches ; les groupes
% sont rangés par place (les sites avant le noyau) et gardent leur ordre propre
necessaire_du_noeud(noeud(Faits, Ouverts), Place, F) :-
    findall(M-A, ( member(Fait, Faits), ordonner_formule(Fait, G), conjoints(G, Gs), member(A, Gs), cle_de_mots(A, M) ), Ps0),
    msort(Ps0, Ps), pairs_values(Ps, Propres),
    cle_de_place(Place, P),
    maplist(necessaire_du_site, Ouverts, Sites),
    keysort([P-Propres|Sites], Groupes),
    pairs_values(Groupes, Ass),
    append(Ass, As0),
    list_to_set(As0, As),
    conjonction(As, F).

necessaire_du_site(ouvert(S, _, Branches), P-As) :-
    Branches = [V1-_|_],
    cle_de_place(option(S, V1), P),
    maplist(necessaire_de_la_branche(S), Branches, Fs),
    disjonction(Fs, F),
    conjoints(F, As).

necessaire_de_la_branche(S, V-Noeud, F) :- necessaire_du_noeud(Noeud, option(S, V), F).

% la clé d'une place : toute option avant le noyau
cle_de_place(option(S, V), place(0, S, V)).
cle_de_place(noyau, place(1, [], [])).

% la clé des identifiants de mot d'un terme : ceux qui en ont, dans leur ordre ; puis les autres
cle_de_mots(A, Cle) :-
    findall(M, mot_d_un_terme(A, M), Ms0), sort(Ms0, Ms),
    ( Ms == [] -> Cle = mots(1, []) ; Cle = mots(0, Ms) ).

mot_d_un_terme(T, P-I) :-
    compound(T),
    (   T = v(N), atom(N), atomic_list_concat([K, AP, AI], '_', N), memberchk(K, [e, v]), atom_number(AP, P), atom_number(AI, I)
    ->  true
    ;   T =.. [_|As], member(A, As), mot_d_un_terme(A, P-I)
    ).

% ordonner_formule(+F, -G) : la forme d'un fait, aplatie, rangée par identifiants de mot, sans doublon
ordonner_formule(et(Fs), G) :- !,
    maplist(ordonner_formule, Fs, Gs0),
    foldl(aplatir(et), Gs0, Gs1, []),
    ranger_par_mots(Gs1, Gs),
    conjonction(Gs, G).
ordonner_formule(ou(Fs), G) :- !,
    must_be(list, Fs),
    ( Fs == [] -> domain_error(disjonction_non_vide, Fs) ; true ),
    maplist(ordonner_formule, Fs, Gs0),
    (   memberchk(et([]), Gs0) -> G = et([])
    ;   foldl(aplatir(ou), Gs0, Gs1, []), ranger_par_mots(Gs1, Gs), reunion(Gs, G)
    ).
ordonner_formule(A, A).

ranger_par_mots(Fs0, Fs) :-
    findall((M-F)-F, ( member(F, Fs0), cle_de_mots(F, M) ), Ps0),
    msort(Ps0, Ps), pairs_values(Ps, Fs1),
    list_to_set(Fs1, Fs).

conjoints(et(Fs), Fs) :- !.
conjoints(F, [F]).

conjonction([F], F) :- !.
conjonction(Fs, et(Fs)).

reunion([F], F) :- !.
reunion(Fs, ou(Fs)).

% le « ou » des branches d'un site, dans l'ordre des valeurs : vrai si l'une est vraie
disjonction(Fs, F) :-
    (   memberchk(et([]), Fs) -> F = et([])
    ;   foldl(aplatir(ou), Fs, Gs0, []), list_to_set(Gs0, Gs), reunion(Gs, F)
    ).

conjonction_canonique(Fs, F) :- must_be(list, Fs), ordonner_formule(et(Fs), F0), rendre(F0, F).

rendre(et([]), aucune) :- !.
rendre(F, F).

% la simplification des projections : aplatir et dédoublonner sans changer l'ordre ; et([]) est « vrai » ; une branche vraie rend
% son « ou » vrai (A1)
simplifier(et(Fs), G) :- !,
    maplist(simplifier, Fs, Gs0),
    foldl(aplatir(et), Gs0, Gs1, []), list_to_set(Gs1, Gs),
    conjonction(Gs, G).
simplifier(ou(Fs), G) :- !,
    must_be(list, Fs),
    ( Fs == [] -> domain_error(disjonction_non_vide, Fs) ; true ),
    maplist(simplifier, Fs, Gs0),
    disjonction(Gs0, G).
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
