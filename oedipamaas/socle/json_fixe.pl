/*  L'écriture JSON à mise en forme fixée, indépendante de la version de SWI-Prolog.

    Pourquoi. La mise en forme de json_write_dict/3 change d'une version de SWI-Prolog à l'autre (11.1.x : `"k": v`, ou aucun
    espace avec width(0) ; 11.0.x : `"k":v`, une espace avant chaque objet ou liste imbriqué et avant chaque `]`). Les sorties du
    moteur sont comparées octet pour octet à leurs références : elles sont écrites ici, dans la mise en forme de 11.0.x, qu'aucune
    option de l'écrivain de 11.1.x ne redonne.

    Repris de library(json) de SWI-Prolog 11.0.3 (packages/json/json.pl, installé sous library/ext/json/json.pl), réduit à ce que
    json_write_dict/3 fait avec les options width/1, null/1, true/1 et false/1 ; une autre option est une erreur, et les crochets
    json_write_hook/4 et json_dict_pairs/2 ne sont pas lus. Les chaînes et les fins de ligne restent écrites par les primitives C de la bibliothèque
    (json_write_string/2, json_write_indent/3).

    La notice du fichier repris (BSD-2) suit, recopiée telle quelle.  */
/*  Part of SWI-Prolog

    Author:        Jan Wielemaker
    E-mail:        jan@swi-prolog.org
    WWW:           http://www.swi-prolog.org
    Copyright (c)  2007-2026, University of Amsterdam
                              VU University Amsterdam
                              CWI, Amsterdam
                              SWI-Prolog Solutions b.v.
    All rights reserved.

    Redistribution and use in source and binary forms, with or without
    modification, are permitted provided that the following conditions
    are met:

    1. Redistributions of source code must retain the above copyright
       notice, this list of conditions and the following disclaimer.

    2. Redistributions in binary form must reproduce the above copyright
       notice, this list of conditions and the following disclaimer in
       the documentation and/or other materials provided with the
       distribution.

    THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
    "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
    LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
    FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE
    COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
    INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING,
    BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
    LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
    CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
    LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN
    ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
    POSSIBILITY OF SUCH DAMAGE.
*/
:- module(json_fixe, [ json_fixe_ecrire/3 ]).      % +Flux, +Dict, +Options
:- encoding(utf8).
:- use_module(library(json), []).                  % les primitives C json_write_string/2 et json_write_indent/3
:- use_module(library(error)).

% json_fixe_ecrire(+Flux, +Terme, +Options) : comme json_write_dict/3 de 11.0.x. Options : width(+W) (défaut 72 ; 0 : une seule
% ligne), null(+N), true(+T), false(+F) (défauts : les atomes null, true, false).
json_fixe_ecrire(Flux, Terme, Options) :-
    must_be(acyclic, Terme),
    must_be(list, Options),
    foldl_options(Options, o(72, null, true, false), o(Largeur, N, T, F)),
    must_be(nonneg, Largeur),
    terme(Terme, Flux, e(0, Largeur), c(N, T, F)).

foldl_options([], O, O).
foldl_options([Option|Options], O0, O) :-
    (   option_connue(Option, O0, O1) -> foldl_options(Options, O1, O)
    ;   domain_error(option_de_json_fixe, Option)
    ).

option_connue(width(W), o(_, N, T, F), o(W, N, T, F)).
option_connue(null(N), o(W, _, T, F), o(W, N, T, F)).
option_connue(true(T), o(W, N, _, F), o(W, N, T, F)).
option_connue(false(F), o(W, N, T, _), o(W, N, T, F)).

% e(Retrait, Largeur) : le retrait courant et la largeur visée ; c(Null, True, False) : les constantes
terme(V, _, _, _) :- var(V), !, instantiation_error(V).
terme(json(Paires), S, E, C) :- !, objet(Paires, S, E, C).
terme(Dict, S, E, C) :-
    is_dict(Dict),
    !,
    dict_pairs(Dict, _, Paires),
    objet(Paires, S, E, C).
terme(Liste, S, E, C) :-
    is_list(Liste),
    !,
    espace_hors_marge(S, E),
    write(S, '['),
    (   tient(Liste, E, C)
    ->  E = e(I, _), elements_en_ligne(Liste, S, e(I, 0), C), write(S, ']')
    ;   retrait_suivant(E, E1), elements_en_colonne(Liste, S, E1, C), aller_au_retrait(S, E), write(S, ']')
    ).
terme(Nombre, S, _, _) :-
    number(Nombre),
    !,
    (   integer(Nombre) -> write(S, Nombre)
    ;   X is float(Nombre),
        (   fini(X) -> write(S, X) ; domain_error(json_number, X) )
    ).
terme(V, S, _, c(_, T, _)) :- V == T, !, write(S, true).
terme(V, S, _, c(_, _, F)) :- V == F, !, write(S, false).
terme(V, S, _, c(N, _, _)) :- V == N, !, write(S, null).
terme(#(Texte), S, _, _) :-
    !,
    (   ( atom(Texte) ; string(Texte) ) -> json:json_write_string(S, Texte)
    ;   term_string(Texte, Chaine), json:json_write_string(S, Chaine)
    ).
terme(A, S, _, _) :- atom(A), !, json:json_write_string(S, A).
terme(Chaine, S, _, _) :- string(Chaine), !, json:json_write_string(S, Chaine).
terme(Autre, _, _, _) :- type_error(json_term, Autre).

fini(X) :- float_class(X, Classe), Classe \== nan, Classe \== infinite.

objet(Paires, S, E, C) :-
    espace_hors_marge(S, E),
    write(S, '{'),
    (   tient(json(Paires), E, C)
    ->  E = e(I, _), paires_en_ligne(Paires, S, e(I, 0), C), write(S, '}')
    ;   retrait_suivant(E, E1), paires_en_colonne(Paires, S, E1, C), aller_au_retrait(S, E), write(S, '}')
    ).

% tient(+Terme, +Etat, +Constantes) : le terme s'écrit sur une ligne (largeur nulle, ou longueur estimée dans la largeur)
tient(Terme, e(I, Largeur), C) :-
    (   Largeur == 0 -> true ; longueur(Terme, C, Largeur, I, _) ).

paires_en_ligne([], _, _, _).
paires_en_ligne([P|Ps], S, E, C) :-
    paire(P, Nom, Valeur),
    json:json_write_string(S, Nom),
    write(S, ':'),
    terme(Valeur, S, E, C),
    (   Ps == [] -> true ; write(S, ','), paires_en_ligne(Ps, S, E, C) ).

paires_en_colonne([], _, _, _).
paires_en_colonne([P|Ps], S, E, C) :-
    aller_au_retrait(S, E),
    paire(P, Nom, Valeur),
    json:json_write_string(S, Nom),
    write(S, ':'),
    terme(Valeur, S, E, C),
    (   Ps == [] -> true ; write(S, ','), paires_en_colonne(Ps, S, E, C) ).

paire(V, _, _) :- var(V), !, instantiation_error(V).
paire(Nom=Valeur, Nom, Valeur) :- !.
paire(Nom-Valeur, Nom, Valeur) :- !.
paire(Terme, Nom, Valeur) :- compound(Terme), Terme =.. [Nom, Valeur], !.
paire(P, _, _) :- type_error(json_pair, P).

% en ligne : `, ` entre les éléments et une espace après le dernier (avant le `]`) ; la liste vide s'écrit `[]`
elements_en_ligne([], _, _, _).
elements_en_ligne([X|Xs], S, E, C) :-
    terme(X, S, E, C),
    (   Xs == [] -> write(S, ' ') ; write(S, ', '), elements_en_ligne(Xs, S, E, C) ).

elements_en_colonne([], _, _, _).
elements_en_colonne([X|Xs], S, E, C) :-
    aller_au_retrait(S, E),
    terme(X, S, E, C),
    (   Xs == [] -> true ; write(S, ','), elements_en_colonne(Xs, S, E, C) ).

aller_au_retrait(S, e(I, _)) :- json:json_write_indent(S, I, 8).

retrait_suivant(e(I, L), e(I1, L)) :- I1 is I + 2.

espace_hors_marge(S, e(I, _)) :-
    stream_pair(S, _, Ecriture),
    line_position(Ecriture, Position),
    (   Position == 0 ; I = Position ),
    !.
espace_hors_marge(S, _) :- put_char(S, ' ').

% longueur(+Terme, +Constantes, +Max, +Long0, -Long) : la longueur estimée sur une ligne, bornée par Max (échoue au-delà)
longueur(V, _, _, _, _) :- var(V), !, instantiation_error(V).
longueur(json(Paires), C, Max, L0, L) :-
    !,
    L1 is L0 + 2,
    L1 =< Max,
    must_be(list, Paires),
    longueur_paires(Paires, C, Max, L1, L).
longueur(Dict, C, Max, L0, L) :-
    is_dict(Dict),
    !,
    dict_pairs(Dict, _, Paires),
    L1 is L0 + 2,
    L1 =< Max,
    longueur_paires(Paires, C, Max, L1, L).
longueur(Liste, C, Max, L0, L) :-
    is_list(Liste),
    !,
    L1 is L0 + 2,
    L1 =< Max,
    longueur_elements(Liste, C, Max, L1, L).
longueur(V, c(N, _, _), Max, L0, L) :- V == N, !, L is L0 + 4, L =< Max.
longueur(V, c(_, _, F), Max, L0, L) :- V == F, !, L is L0 + 5, L =< Max.
longueur(V, c(_, T, _), Max, L0, L) :- V == T, !, L is L0 + 4, L =< Max.
longueur(Nombre, _, Max, L0, L) :-
    number(Nombre),
    !,
    (   float(Nombre), \+ fini(Nombre) -> A = 9 ; write_size(Nombre, A, _, []) ),
    L is L0 + A,
    L =< Max.
longueur(@(Id), _, Max, L0, L) :-
    atom(Id),
    !,
    atom_length(Id, A),
    L is L0 + A,
    L =< Max.
longueur(Texte, _, Max, L0, L) :-
    longueur_texte(Texte, L0, L),
    !,
    L =< Max.
longueur(Autre, _, Max, L0, L) :-
    write_size(Autre, A, _, []),
    L is L0 + A + 2,
    L =< Max.

longueur_paires([], _, _, L, L).
longueur_paires([P|Ps], C, Max, L0, L) :-
    longueur_paire(P, C, Max, L0, L1),
    (   Ps == [] -> L = L1
    ;   L2 is L1 + 2, L2 =< Max, longueur_paires(Ps, C, Max, L2, L)
    ).

longueur_paire(P, C, Max, L0, L) :-
    compound(P),
    nom_valeur(P, Nom, Valeur),
    !,
    longueur_texte(Nom, L0, L1),
    L2 is L1 + 2,
    L2 =< Max,
    longueur(Valeur, C, Max, L2, L).
longueur_paire(P, _, _, _, _) :- type_error(pair, P).

nom_valeur(Nom=Valeur, Nom, Valeur) :- !.
nom_valeur(Nom-Valeur, Nom, Valeur) :- !.
nom_valeur(Terme, Nom, Valeur) :- compound_name_arguments(Terme, Nom, [Valeur]).

longueur_elements([], _, _, L, L).
longueur_elements([X|Xs], C, Max, L0, L) :-
    longueur(X, C, Max, L0, L1),
    (   Xs == [] -> L = L1
    ;   L2 is L1 + 2, L2 =< Max, longueur_elements(Xs, C, Max, L2, L)
    ).

longueur_texte(A, L0, L) :- atom(A), !, atom_length(A, N), L is L0 + N + 2.
longueur_texte(Chaine, L0, L) :- string(Chaine), !, string_length(Chaine, N), L is L0 + N + 2.
longueur_texte(Entier, L0, L) :- integer(Entier), !, write_size(Entier, N, _, []), L is L0 + N + 2.
