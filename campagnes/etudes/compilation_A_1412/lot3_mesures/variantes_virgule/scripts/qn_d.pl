/*  qn_d.pl : la nécessaire Q_n^D (PREUVE_VARIANTES_VIRGULE.md, § 6.1) calculée pour chaque ligne qui a une paire de D, avec
    les contrôles : G_X et G_Y non vides ; G_X sans nom ; tout atome de N0 de la phrase de la paire est dans G_X ou G_Y ;
    N0 ⇒ Q_n^D (propositionnel, atomes pris comme propositions, par table de vérité sur les atomes de N0) ; point fixe.
        swipl -q -f none qn_d.pl -- CANDIDATES SORTIE_TSV */
:- initialization(principal, main).
:- encoding(utf8).
:- include(domaine_predicats).

principal :- current_prolog_flag(argv, [C, Out]),
    load_files(C, [module(user)]),
    open(Out, write, O, [encoding(utf8)]),
    format(O, "notation\tlangue\tstatut\tN0\tQn_D\tcontroles~n", []),
    forall(( cand(N, L, St, Rs, Qs, requete(Id, N0), _Lib, _Ps, Ts),
             ( participes(N, L, Parts) -> true ; Parts = [] ), b_setval(participes, Parts), ligne_contexte(N, L, Rs),
             paires_m1b(Qs, Ps), include(commune(Qs), Ps, Pc),
             findall(X-Y, ( member(X-Y, Pc), condition_d(L, Qs, Ts, X-Y, dans_d) ), Dans), Dans \== [] ),
           ( foldl(appliquer(Ts), Dans, N0-[], Qn-Ctl0),
             ( implique(N0, Qn) -> Ctl1 = [implique_ok|Ctl0] ; Ctl1 = ['IMPLICATION_ECHOUE'|Ctl0] ),
             ( foldl(appliquer(Ts), Dans, Qn-[], Qn2-_), Qn2 == Qn -> Ctl = [point_fixe_ok|Ctl1] ; Ctl = ['POINT_FIXE_ECHOUE'|Ctl1] ),
             format(O, "~w\t~w\t~w\t~q\t~q\t~w~n", [N, L, St, N0, requete(Id, Qn), Ctl]) )),
    close(O).

% une paire : G_X, G_Y pris parmi les conjoints directs de la racine (ou parmi les éléments d'un ou déjà formé, pour le point fixe)
appliquer(Ts, X-Y, F0-C0, F-C) :-
    pos(X, P, I), pos(Y, P, J), descendants(Ts, P, J, Ds0), Sub = [J|Ds0],
    elements(F0, Es),
    partition([A]>>( var_de(A, V), pos(V, P, K), K == I ), Es, Gx0, R1),
    partition([A]>>( var_de(A, V), pos(V, P, K), memberchk(K, Sub) ), R1, Gy0, R0),
    aplatir(Gx0, Gx), aplatir(Gy0, Gy),
    (   Gx == [] -> C1 = ['GX_VIDE'|C0] ; C1 = C0 ),
    (   Gy == [] -> C2 = ['GY_VIDE'|C1] ; C2 = C1 ),
    (   member(nom(_, _), Gx) -> C3 = ['GX_NOM'|C2] ; C3 = C2 ),
    (   member(A, R0), var_de(A, V), pos(V, P, _) -> C = ['ATOME_DE_LA_PHRASE_HORS_GROUPES'|C3] ; C = C3 ),
    un(Gx, Fx), un(Gy, Fy), Ou = ou([Fx, Fy]),
    ( R0 == [] -> F = Ou ; F = et([Ou|R0]) ).

% les éléments à répartir : les conjoints de la racine ; un ou([Fx, Fy]) déjà formé est rouvert (point fixe)
elements(et(Es0), Es) :- !, foldl([E, A0, A]>>( E = ou([_, _]) -> elements(E, Ee), append(A0, Ee, A) ; append(A0, [E], A) ), Es0, [], Es).
elements(ou([Fx, Fy]), Es) :- !, conj(Fx, Ex), conj(Fy, Ey), append(Ex, Ey, Es).
elements(A, [A]).
conj(et(Es), Es) :- !.
conj(A, [A]).
aplatir(Es, Es).
un([A], A) :- !.
un(As, et(As)).
var_de(A, V) :- arg(1, A, v(V)), !.

% N0 ⇒ Qn, propositionnel : pour toute valuation des atomes de N0 ∪ Qn qui rend N0 vraie, Qn est vraie
atomes(et(Es), As) :- !, foldl([E, A0, A]>>( atomes(E, Ae), append(A0, Ae, A) ), Es, [], As).
atomes(ou(Es), As) :- !, foldl([E, A0, A]>>( atomes(E, Ae), append(A0, Ae, A) ), Es, [], As).
atomes(A, [A]).
vrai(et(Es), Vs) :- !, forall(member(E, Es), vrai(E, Vs)).
vrai(ou(Es), Vs) :- !, member(E, Es), vrai(E, Vs), !.
vrai(A, Vs) :- memberchk(A-1, Vs).
implique(F, G) :- atomes(F, A1), atomes(G, A2), append(A1, A2, A0), sort(A0, As), length(As, K), K =< 16,
    forall(valuation(As, Vs), ( vrai(F, Vs) -> vrai(G, Vs) ; true )).
valuation([], []).
valuation([A|As], [A-B|Vs]) :- member(B, [0, 1]), valuation(As, Vs).
