:- module(k_atomes, [sens/3, sous/2, inclus/2, cle_de_nom/2, alias/2, distincts_documentes/3, version/1]).
% un K à la manière de connaissances_k.pl : le mot lui-même, un synset (entier) et un concept de l'AAT (atome)
version('essai atomes').
sens(_, W, W) :- atom(W).
sens(n, w, 1).
sens(n, w, 'aat:9').
sous(1, t). sous(1, w). sous('aat:9', autre). sous('aat:9', w).
inclus(1, t). inclus('aat:9', autre).
cle_de_nom(N, C) :- upcase_atom(N, C).
alias(_, _) :- fail.
distincts_documentes(_, _, _) :- fail.
