/*  K jouet de la revue C21 : celui des tests (tests/plunit/connaissances_gen.pl, tout mot est son propre concept), à une
    ligne près : la clé d'un nom est la normalisation du moteur (noms_propres:normaliser_nom/2, comme
    k/adaptateur_historique.pl, l. 121), qui ôte les accents comme Q_s (requetes_iconclass, condition nom/2) ; avec
    upcase_atom/2, « Lévite » donnait LÉVITE et Q_s LEVITE. Rien d'Iconclass ; aucune relation entre rôles ni entre
    prépositions. */
:- module(k_c21, [ sens/3, sous/2, inclus/2, cle_de_nom/2, alias/2, distincts_documentes/3, version/1 ]).
:- encoding(utf8).

version('c21 1 (gen 1, clé normalisée)').

sens(_, W, W) :- atom(W).
sens(_, poly, 801).
sens(_, poly, 802).

sous(a1, a). sous(a2, a). sous(a, top). sous(b1, b). sous(b, top).
sous(p1, p). sous(q, p0). sous(p, p0).
sous(r1, r).
sous(s1, s).

sous(c1, c2). sous(c2, c1).
sous(lemme_a, a).
sous(801, a1). sous(802, b1). sous(801, poly). sous(802, poly).
inclus(A, B) :- sous(A, B), A \== lemme_a, B \== poly.

cle_de_nom(Nom, C) :- noms_propres:normaliser_nom(Nom, C).
distincts_documentes('X', 'Z', gen).
alias('XA', 'X').
