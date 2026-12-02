:- encoding(utf8).
/*  Les clés de K (docs/SPECIFICATION_K.md, § 4), version 0.1 du calcul.

    cle_recherche : NFC, puis pliage de casse complet (Unicode CaseFolding, statuts C et F), puis NFC ; toute suite de
    caractères White_Space (dont U+00A0) réduite à une seule espace U+0020 ; aucun retrait de diacritique ; pas de NFKC.
    cle_vote : la cle_recherche.

    Le pliage complet n'est pas la mise en minuscules simple : « İ » (U+0130) se plie en « i » suivi de U+0307.
    La forme d'origine n'est jamais remplacée : ces clés ne servent qu'à trouver et à compter.  */
:- module(k_cles, [ cle_recherche/2, cle_vote/2, forme_suspecte/2, blanc/1, version_cles/1 ]).
:- use_module(library(unicode)).
:- use_module(library(lists)).

version_cles('cle_recherche 0.1 : NFC, pliage de casse complet, NFC, espaces blancs réduits à U+0020').

cle_recherche(Forme, Cle) :-
    must_be(atom, Forme),
    unicode_nfc(Forme, N1),
    unicode_map(N1, F, [casefold, compose, stable]),
    atom_codes(F, Cs0),
    unicode_nfc_codes(Cs0, Cs1),
    reduire_blancs(Cs1, Cs),
    atom_codes(Cle, Cs).

unicode_nfc_codes(Cs, Ds) :- atom_codes(A, Cs), unicode_nfc(A, B), atom_codes(B, Ds).

cle_vote(Forme, Cle) :- cle_recherche(Forme, Cle).

reduire_blancs([], []).
reduire_blancs([C|T], [0' |R]) :- blanc(C), !, sauter_blancs(T, T1), reduire_blancs(T1, R).
reduire_blancs([C|T], [C|R]) :- reduire_blancs(T, R).
sauter_blancs([C|T], R) :- blanc(C), !, sauter_blancs(T, R).
sauter_blancs(T, T).

% la propriété Unicode White_Space
blanc(C) :- between(0x9, 0xD, C), !.
blanc(0x20). blanc(0x85). blanc(0xA0). blanc(0x1680).
blanc(C) :- between(0x2000, 0x200A, C), !.
blanc(0x2028). blanc(0x2029). blanc(0x202F). blanc(0x205F). blanc(0x3000).

%!  forme_suspecte(+Forme, -Raison)  (INV-N3) un caractère de contrôle C0 ou C1 dans la forme d'origine.
%   Sont des caractères de contrôle : U+0000 à U+001F (C0, dont CR, LF et tabulation : la fin de ligne du format est
%   retirée par le lecteur avant, § 6.3), U+007F (DEL, rangé avec C0 : le contrôle ASCII) et U+0080 à U+009F (C1). La forme
%   est gardée telle quelle, avec l'attribut `forme_suspecte` ; elle n'est jamais corrigée.
forme_suspecte(Forme, Raison) :-
    atom_codes(Forme, Cs),
    findall(C, ( member(C, Cs), controle(C) ), L0), sort(L0, L),
    L \== [],
    Raison = controle(L).
controle(C) :- C < 0x20.
controle(C) :- between(0x7F, 0x9F, C).
