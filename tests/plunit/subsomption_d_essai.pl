/*  Aide de test_coord_classes_spec.pl : la θ-subsomption entre deux requêtes, écrite pour les tests, sans aucun code du moteur. Ce
    fichier n'est pas un fichier de tests.

      subsume_requete(+S, +S0)   réussit quand « S implique S0 » se prouve par substitution : S est figée ; pour CHAQUE branche de la
                                 forme disjonctive de S, il existe une branche de S0 et une substitution des variables v(_) de S0
                                 telle que chaque atome de la branche de S0 figure parmi les atomes exigés par la branche de S.

    Égalité stricte des atomes : ni synonymie, ni inclusion de listes de noms, ni symétrie de meme ou de distincts. La preuve est
    suffisante, non nécessaire : son échec ne démontre pas un gain. Un terme qui n'est ni et/1, ni ou/1, ni un atome connu du
    langage des requêtes est une erreur (un tel terme pourrait changer le sens : une négation, par exemple).  */
:- module(subsomption_d_essai, [ subsume_requete/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

subsume_requete(requete(N, F), requete(N, F0)) :-
    must_be(ground, F-F0),
    branches(F, Bs),
    branches(F0, Cs),
    couvertes(Bs, Cs).

couvertes([], _).
couvertes([B|Bs], Cs) :-
    \+ \+ ( member(C, Cs), variables(C, C1, [], _), plongee(C1, B) ),
    couvertes(Bs, Cs).

plongee([], _).
plongee([A|As], B) :- member(A, B), plongee(As, B).

% forme disjonctive : une liste de branches, chacune la liste de ses atomes
branches(F, Bs) :- nonvar(F), F = et(Fs), !, foldl(croiser, Fs, [[]], Bs).
branches(F, Bs) :- nonvar(F), F = ou(Fs), !, maplist(branches, Fs, Bss), append(Bss, Bs).
branches(A, [[A]]) :- atome_de_requete(A), !.
branches(A, _) :- domain_error(atome_de_requete, A).

croiser(F, Avant, Apres) :-
    branches(F, Cs),
    findall(B, ( member(A, Avant), member(C, Cs), append(A, C, B) ), Apres).

atome_de_requete(type(v(_), _)).
atome_de_requete(nom(v(_), _)).
atome_de_requete(propriete(v(_), _)).
atome_de_requete(evenement(v(_), _)).
atome_de_requete(role(v(_), _, v(_))).
atome_de_requete(relation(v(_), _, v(_))).
atome_de_requete(genre(_)).
atome_de_requete(meme(v(_), v(_))).
atome_de_requete(distincts(v(_), v(_))).
atome_de_requete(nombre(v(_), _)).

% les v(Nom) d'une branche de S0 deviennent des variables : v(Nom) -> v(X), le même X pour le même Nom
variables(T, v(X), Table0, Table) :-
    nonvar(T), T = v(Nom), !,
    (   memberchk(Nom-X0, Table0) -> X = X0, Table = Table0 ; Table = [Nom-X|Table0] ).
variables(T, T1, Table0, Table) :-
    compound(T), !,
    T =.. [F|As], foldl(variables, As, As1, Table0, Table), T1 =.. [F|As1].
variables(T, T, Table, Table).
