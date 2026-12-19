/*  Appelle normaliser_nom/2 du moteur (oedipamaas/socle/noms_propres.pl) sur des noms donnés en points de code hexadécimaux.
    Entrée standard : une ligne par nom, les points de code en hexadécimal séparés par des espaces (ligne vide = nom vide, écrite « - »).
    Sortie standard : une ligne par nom, les points de code de la clé, même convention.
    Usage : LC_ALL=C.UTF-8 swipl -q moteur_cles.pl -- CHEMIN/noms_propres.pl < entree > sortie
    Lecture seule : le fichier du dépôt n'est que chargé. Aucun repli : une erreur du moteur arrête le script (code non nul).            */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(apply)).
main(Argv) :-
    Argv = [Fichier|_],
    use_module(Fichier, [normaliser_nom/2]),
    lire_lignes(user_input, Ls),
    forall(member(L, Ls), traiter(L)).

lire_lignes(In, Ls) :-
    read_line_to_string(In, S),
    (   S == end_of_file -> Ls = []
    ;   Ls = [S|R], lire_lignes(In, R)
    ).

traiter(L) :-
    split_string(L, " ", "", Parts0), exclude(==(""), Parts0, Parts),
    (   Parts == ["-"] -> Cs = [] ; maplist(hex_code, Parts, Cs) ),
    atom_codes(A, Cs),
    noms_propres:normaliser_nom(A, K),
    atom_codes(K, Ks),
    (   Ks == [] -> write('-') ; hex_list(Ks) ),
    nl.

hex_code(S, C) :- atom_string(A, S), atom_concat('0x', A, H), atom_number(H, C).
hex_list(Cs) :- forall(nth1(I, Cs, C), ( ( I > 1 -> write(' ') ; true ), format("~16r", [C]) )).
