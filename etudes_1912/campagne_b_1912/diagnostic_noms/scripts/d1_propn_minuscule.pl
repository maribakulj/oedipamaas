/*  D1 : mots étiquetés PROPN par l'analyseur dans les libellés lus (libelles_lus.pl) dont la première lettre est une MINUSCULE (« angel » dans « the angel Raphael ») :
    ils entrent dans les noms propres du lecteur (interpretation.pl:173, mot_du_nom/2 accepte tout PROPN). Sortie : forme, langue, nb de parties.
    swipl d1_propn_minuscule.pl BASE SORTIE.tsv */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(error)).
:- dynamic occ/3.
main([Base, Sortie]) :-
    atom_concat(Base, '/libelles_lus', F), use_module(F, []),
    forall(( libelles_lus:partie(N, L, _, _, _, _, Ph), member(phrase(Ms), Ph), member(mot(I, Fo, _, 'PROPN', _, _, _, _, _), Ms),
             sub_atom(Fo, 0, 1, _, C), char_type(C, lower(_)), atom_length(Fo, Lg), Lg >= 2 ),
           ( I >= 1, assertz(occ(L, Fo, N)) )),
    aggregate_all(count, occ(_, _, _), Tot), must_be(positive_integer, Tot),
    findall(L-Fo, occ(L, Fo, _), Ps0), sort(Ps0, Ps),
    open(Sortie, write, S), format(S, "langue\tforme\tnb_notations\n", []),
    forall(member(L-Fo, Ps), ( findall(N, occ(L, Fo, N), Ns0), sort(Ns0, Ns), length(Ns, K), format(S, "~w\t~w\t~d\n", [L, Fo, K]) )),
    close(S).
