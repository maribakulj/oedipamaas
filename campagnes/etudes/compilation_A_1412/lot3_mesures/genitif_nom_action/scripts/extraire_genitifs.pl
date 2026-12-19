% Extraction des lignes `compilee` de l'index des requetes a relation genitive (de / of / 's).
% Langage : Prolog (SWI-Prolog 11). Lecture en flux de l'index ; aucun K Iconclass n'est charge.
% Usage :
%   LANG=C.UTF-8 swipl -q -s extraire_genitifs.pl -g "main(['INDEX.pl','LIBELLES.pl','SORTIE.tsv','STATS.tsv'])" -t halt
% Sortie : une ligne TSV par relation genitive d'une ligne `compilee` (code, langue, prep, portee, tete, complement,
% nombre de relations genitives de la ligne, libelle) ; STATS : comptes par statut et langue.
:- use_module(library(lists)).
:- use_module(library(apply)).
:- dynamic libelle/3.

main([Index, Libelles, Sortie, Stats]) :-
    charger_libelles(Libelles),
    open(Sortie, write, Out, [encoding(utf8)]),
    format(Out, "code\tlangue\tprep\tportee\ttete_types\tcompl\tn_relations_genitives\tlibelle~n", []),
    open(Index, read, In, [encoding(utf8)]),
    read_term(In, _, [module(user)]),            % :- module(...)
    read_term(In, _, [module(user)]),            % :- encoding(utf8)
    boucle(In, Out, [], Compte),
    close(In), close(Out),
    open(Stats, write, S, [encoding(utf8)]),
    forall(member(K-V, Compte), format(S, "~q\t~q~n", [K, V])),
    close(S).

charger_libelles(F) :-
    open(F, read, In, [encoding(utf8)]),
    repeat,
      catch(read_term(In, T, [module(user)]), _, T = erreur),
      (   T == end_of_file -> !
      ;   T = partie(C, L, _I, _G, Txt, _, _) -> assertz(libelle(C, L, Txt)), fail
      ;   fail ),
    close(In).

boucle(In, Out, M0, M) :-
    read_term(In, T, [module(user)]),
    (   T == end_of_file -> M = M0
    ;   traite(T, Out, M0, M1), boucle(In, Out, M1, M)
    ).

traite(requete_compilee(C, L, _K, requete(_, Qs), _Qn, Statut, _Raisons, _Sig), Out, M0, M) :-
    !,
    incr(M0, statut(Statut, L), M1),
    (   Statut == compilee
    ->  atomes(Qs, top, Atomes),
        findall(P-N-X-Pt, ( member(relation(N,P,X)-Pt, Atomes), genitif(P) ), Rels),
        (   Rels == [] -> M = M1
        ;   incr(M1, compilee_genitif(L), M2),
            length(Rels, NR),
            ( NR > 1 -> incr(M2, plusieurs_genitifs(L), M3) ; M3 = M2 ),
            ( forall(member(_-_-_-Pt, Rels), Pt == top) -> M4 = M3 ; incr(M3, genitif_non_top(L), M4) ),
            findall(Txt, libelle(C, L, Txt), Txts), atomic_list_concat(Txts, ' || ', Lib),
            forall(member(P-N-X-Pt, Rels),
                   ( descr(N, Atomes, DN), descr(X, Atomes, DX),
                     term_to_atom(DN, HTa), term_to_atom(DX, DXa),
                     format(Out, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n", [C, L, P, Pt, HTa, DXa, NR, Lib]) )),
            M = M4 )
    ;   M = M1 ).
traite(_, _, M, M).

genitif(de). genitif(of). genitif('\'s').

descr(V, Atomes, D) :-
    findall(t(T), member(type(V,T)-_, Atomes), A),
    findall(n(T), member(nom(V,T)-_, Atomes), B),
    findall(e(T), member(evenement(V,T)-_, Atomes), C),
    findall(p(T), member(propriete(V,T)-_, Atomes), E),
    append([A,B,C,E], D0), sort(D0, D).

% atomes(+Formule, +Portee, -Liste d'Atome-Portee) ; la portee est `top` hors ou/non, `nested` sinon
atomes(F, _, L) :- var(F), !, L = [].
atomes(et(Fs), P, L) :- !, maplist([G,R]>>atomes(G,P,R), Fs, Ls), append(Ls, L).
atomes(ou(Fs), _, L) :- !, maplist([G,R]>>atomes(G,nested,R), Fs, Ls), append(Ls, L).
atomes(non(G), _, L) :- !, atomes(G, nested, L).
atomes(F, P, [F-P]) :- compound(F), melange(F), !.
atomes(F, _, L) :- compound(F), F =.. [_|Args], maplist([G,R]>>atomes(G,nested,R), Args, Ls), append(Ls, L).
atomes(_, _, []).
melange(F) :- functor(F, N, _), memberchk(N, [type,nom,evenement,propriete,relation,role,quantite]).

incr(M0, K, M) :- ( selectchk(K-V0, M0, R) -> V is V0+1, M = [K-V|R] ; M = [K-1|M0] ).
