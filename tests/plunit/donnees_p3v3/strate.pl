:- encoding(utf8).
/*  P3 v0.3 : contrôles de la strate Λ rendue par le lecteur (SPEC_P3_v03.md § 2.1, Λ1 à Λ6 ; § 2.2, rôle décidé).
    ecarts_lambda(+Cases, +Faits, -Ecarts) : Cases, la liste des rangs des jetons « case » des phrases lues.  */
:- module(strate, [ sans_p3/2, ecarts_lambda/3, decides/2 ]).
:- use_module('../../../oedipamaas/socle/assertions', []).
:- use_module('../../../oedipamaas/socle/requetes', []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).

sans_p3(Fs, Fs0) :-
    exclude([F]>>( F = complement(_, _, _) ; F = choix(_, _, _) ; F = fait_en(_, _) ; F = exclu(_, _)
                 ; F = prefere(_, _) ; F = exclusion_non_attestee(_, _) ), Fs, Fs0).

% la forme de Λ (§ 2.1) : la liste des écarts
ecarts_lambda(Cases, Fs, Es) :- findall(E, ecart_lambda(Cases, Fs, E), Es).
ecart_lambda(_, Fs, valider(E)) :- assertions:valider(Fs, E), E \== [].
ecart_lambda(Cases, Fs, lambda1(S)) :-
    member(choix(S, Dim, _), Fs),
    \+ ( S = site(_, _, Rang), Dim == relation, memberchk(Rang, Cases) ).
ecart_lambda(_, Fs, lambda2(S, V)) :-
    member(choix(S, _, Vs), Fs), member(V, Vs), \+ valeur_admise(V).
ecart_lambda(_, Fs, lambda3(S, V)) :-
    member(choix(S, _, Vs), Fs), member(V, Vs), V = role(R),
    findall(x, member(fait_en([S=role(R)], role_de_complement(_, _, _, R)), Fs), Xs), Xs \== [x].
ecart_lambda(_, Fs, lambda3_fait(C, F)) :-
    member(fait_en(C, F), Fs),
    \+ ( F = role_de_complement(_, _, _, R), ( C == [] -> true ; C = [S=V], V == role(R), memberchk(choix(S, _, _), Fs) ) ).
ecart_lambda(_, Fs, lambda4(V, L, E)) :-
    member(fait_en(_, role_de_complement(V, L, E, _)), Fs), \+ memberchk(complement(V, L, E), Fs).
ecart_lambda(_, Fs, lambda5(C)) :- member(exclu(C, _), Fs), C \= [_=role(_)].
valeur_admise(bot).
valeur_admise(role(R)) :- ground(R), requetes:roles(Rs), memberchk(R, Rs).

% les rôles décidés (§ 2.2)
decides(Fs, D) :-
    findall(F, ( member(fait_en(C, F), Fs), decide_sous(Fs, C) ), D).
decide_sous(_, []) :- !.
decide_sous(Fs, [S=V]) :-
    memberchk(choix(S, _, Vs), Fs),
    exclude({Fs, S}/[X]>>memberchk(exclu([S=X], _), Fs), Vs, [V]).
