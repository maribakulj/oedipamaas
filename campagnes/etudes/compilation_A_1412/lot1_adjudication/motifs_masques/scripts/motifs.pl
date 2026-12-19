% motifs.pl : évalue les motifs M1, M1b, M2, M3 sur les lignes `compilee`
% de requetes_index.pl, avec le libellé 'propre' d'indice 1 (libelles_propres.tsv).
% Sortie : une ligne TSV par ligne compilee :
%   N, L, Libellé, Q_s, M1, M1b, M2, M2_strict, M3, mots_M2
% M2 : mot temporel présent dans le libellé (frontière de mot, casse ignorée)
%      et aucune forme de ce mot dans les relation/3 de Q_s
%      (forme = égalité après retrait casse+accents, ou mot suffixé de e, s, es).
% M2_strict : même test, mais égalité exacte (minuscules, sans accents retirés, sans suffixe).
% Usage : swipl -q -f none -t halt motifs.pl -- INDEX LIBELLES_TSV SORTIE
:- initialization(main, main).
:- use_module(library(occurs)).
:- use_module(library(lists)).
:- use_module(library(assoc)).

main([Index, LibTsv, Out]) :-
    selftest,
    load_libs(LibTsv, Assoc),
    open(Out, write, O, [encoding(utf8)]),
    open(Index, read, S, [encoding(utf8)]),
    loop(S, O, Assoc, 0, NL, 0, NC),
    close(S), close(O),
    format(user_error, "lignes requete_compilee lues (compilee) : ~d ; ecrites : ~d~n", [NL, NC]).

selftest :-
    (   char_type('é', alnum), fold('Après', 'apres'), fold('Jusqu', 'jusqu')
    ->  true
    ;   throw(error(selftest_echec, _))
    ).

fold(A, F) :-
    downcase_atom(A, LA), atom_chars(LA, Cs),
    maplist(fold_char, Cs, Ds), atomic_list_concat(Ds, F).

fold_char(C, D) :- acc(C, D), !.
fold_char(C, C).

acc(é, e). acc(è, e). acc(ê, e). acc(ë, e).
acc(à, a). acc(â, a). acc(ä, a).
acc(ô, o). acc(ö, o).
acc(î, i). acc(ï, i).
acc(û, u). acc(ù, u). acc(ü, u).
acc(ç, c). acc(ÿ, y). acc(œ, oe). acc(æ, ae).

load_libs(File, Assoc) :-
    open(File, read, S, [encoding(utf8)]),
    empty_assoc(A0),
    read_libs(S, A0, Assoc),
    close(S).

read_libs(S, A0, A) :-
    read_line_to_string(S, Line),
    (   Line == end_of_file
    ->  A = A0
    ;   split_string(Line, "\t", "", [N, L, T]),
        Key = N-L,
        (   get_assoc(Key, A0, Old)
        ->  ( Old == T -> A1 = A0 ; throw(error(libelle_contradictoire(Key), _)) )
        ;   put_assoc(Key, A0, T, A1)
        ),
        read_libs(S, A1, A)
    ).

loop(S, O, Assoc, N0, N, C0, C) :-
    read_term(S, T, []),
    (   T == end_of_file
    ->  N = N0, C = C0
    ;   T = requete_compilee(Not, Lg, _Ty, Qs, _Qn, Statut, _Ra, _Fam),
        Statut == compilee
    ->  N1 is N0 + 1,
        atom_string(Not, NS), atom_string(Lg, LS),
        (   get_assoc(NS-LS, Assoc, Lib) -> true ; Lib = "MANQUANT" ),
        with_output_to(string(QsS), write_canonical(Qs)),
        flag_m1(Qs, M1), flag_m1b(Qs, M1b),
        flag_m2(Lib, LS, Qs, M2, M2s, Mots),
        flag_m3(Qs, M3),
        format(O, "~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w\t~w~n",
               [NS, LS, Lib, QsS, M1, M1b, M2, M2s, M3, Mots]),
        C1 is C0 + 1,
        loop(S, O, Assoc, N1, N, C1, C)
    ;   loop(S, O, Assoc, N0, N, C0, C)
    ).

has_type(Qs, X) :- sub_term(type(v(X), _), Qs), !.
has_nom(Qs, X)  :- sub_term(nom(v(X), _), Qs), !.
has_evt(Qs, X)  :- sub_term(evenement(v(X), _), Qs), !.
types_of(Qs, X, Ts) :- findall(T, sub_term(type(v(X), T), Qs), Ts0), sort(Ts0, Ts).

bool(true, 1) :- !.
bool(false, 0).

% M1 : apposition nom commun / nom propre dans meme/2
flag_m1(Qs, B) :-
    (   sub_term(meme(v(A), v(Bv)), Qs),
        (   has_type(Qs, A), has_nom(Qs, Bv)
        ;   has_nom(Qs, A), has_type(Qs, Bv)
        )
    ->  V = true ; V = false ),
    bool(V, B).

% M1b : identité entre deux noms communs de types différents
flag_m1b(Qs, B) :-
    (   sub_term(meme(v(A), v(Bv)), Qs),
        types_of(Qs, A, Ta), types_of(Qs, Bv, Tb),
        member(T1, Ta), member(T2, Tb), T1 \== T2
    ->  V = true ; V = false ),
    bool(V, B).

% M3 : contre / against rattaché à un nom propre seul
flag_m3(Qs, B) :-
    (   sub_term(relation(v(X), R, v(_)), Qs),
        memberchk(R, [contre, against]),
        has_nom(Qs, X),
        \+ has_type(Qs, X),
        \+ has_evt(Qs, X)
    ->  V = true ; V = false ),
    bool(V, B).

kw(fr, [avant, après, pendant, lors, durant, depuis, jusqu]).
kw(en, [before, after, during, while, since, until]).

is_w(C) :- char_type(C, alnum), !.
is_w('_').

hit(Chars, KW) :-
    atom_chars(KW, K),
    append(Pre, Rest, Chars),
    append(K, Post, Rest),
    ( Pre == [] ; last(Pre, C1), \+ is_w(C1) ),
    ( Post == [] ; Post = [C2|_], \+ is_w(C2) ),
    !.

relation_words(Qs, Rs) :-
    findall(R, (sub_term(relation(_, R, _), Qs), atom(R)), Rs0),
    sort(Rs0, Rs).

forme_ok(W, Rs) :-
    fold(W, FW),
    member(R, Rs), fold(R, FR),
    (   FR == FW
    ;   atom_concat(FW, e, FR)
    ;   atom_concat(FW, s, FR)
    ;   atom_concat(FW, es, FR)
    ),
    !.

strict_ok(W, Rs) :- memberchk(W, Rs).

flag_m2(Lib, LS, Qs, M2, M2s, MotsS) :-
    string_lower(Lib, LowS), string_chars(LowS, Chars),
    atom_string(LgA, LS),
    findall(W, (kw(LgA, KWs), member(W, KWs), hit(Chars, W)), Hits0),
    sort(Hits0, Hits),
    relation_words(Qs, Rs),
    findall(W, (member(W, Hits), \+ forme_ok(W, Rs)), Perdus),
    findall(W, (member(W, Hits), \+ strict_ok(W, Rs)), PerdusS),
    ( Perdus == [] -> V = false ; V = true ),
    ( PerdusS == [] -> VS = false ; VS = true ),
    bool(V, M2), bool(VS, M2s),
    atomic_list_concat(Perdus, ',', MotsS).
