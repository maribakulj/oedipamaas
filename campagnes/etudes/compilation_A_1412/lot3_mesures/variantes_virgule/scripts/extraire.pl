/*  extraire.pl : les lignes de l'index dont la suffisante porte un meme(X, Y) entre deux variables qui ont chacune un type
    (le motif M1b de motifs.pl : types_of non vides), avec leur lecture (partie 1, lecture brute de libelles_lus.pl).
    Aucune connaissance K n'est chargée. Lecture seule.
        swipl -q -f none extraire.pl -- INDEX LIBELLES_LUS SORTIE
    SORTIE : des faits cand(N, L, Statut, Raisons, Qs, Qn, Libelle, Paires, Jetons), écrits par write_canonical.
    Paires : liste de VX-VY (meme(v(VX), v(VY)) tel qu'écrit dans Q_s). Jetons : t(P, I, Forme, Lemme, Pos, Tete, Dep). */
:- initialization(main, main).
:- encoding(utf8).
:- use_module(library(occurs)).
:- use_module(library(lists)).

main([Index, Lib, Sortie]) :-
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    open(Index, read, S, [encoding(utf8)]),
    open(Sortie, write, O, [encoding(utf8)]),
    format(O, ":- encoding(utf8).~n:- discontiguous cand/9, participes/3, type_ligne/3.~n", []),
    boucle(S, O, 0, NL, 0, NC),
    close(S), close(O),
    format(user_error, "lignes lues : ~d ; candidates : ~d~n", [NL, NC]).

boucle(S, O, N0, N, C0, C) :-
    read_term(S, T, []),
    (   T == end_of_file -> N = N0, C = C0
    ;   T = requete_compilee(Not, Lg, Ty, Qs, Qn, St, Rs, _Fam), Qs \== aucune,
        findall(A-B, ( sub_term(meme(v(A), v(B)), Qs), sub_term(type(v(A), _), Qs), sub_term(type(v(B), _), Qs) ), Ps0),
        Ps0 \== []
    ->  sort(Ps0, Ps), N1 is N0 + 1,
        (   libelles_lus:partie(Not, Lg, 1, _, Net, _, Ph)
        ->  findall(t(P, I, F, Le, Pos, H, D), ( nth1(P, Ph, phrase(Ms)), member(mot(I, F, Le, Pos, _, H, D, _, _), Ms) ), Ts)
        ;   Net = '', Ts = [], Ph = []
        ),
        findall(P-I, ( nth1(P, Ph, phrase(Ms)), member(mot(I, _, _, _, Fe, _, _, _, _), Ms), memberchk('VerbForm'='Part', Fe) ), Parts),
        format(O, "~q.~n", [cand(Not, Lg, St, Rs, Qs, Qn, Net, Ps, Ts)]),
        format(O, "~q.~n", [participes(Not, Lg, Parts)]),
        format(O, "~q.~n", [type_ligne(Not, Lg, Ty)]),
        C1 is C0 + 1, boucle(S, O, N1, N, C1, C)
    ;   N1 is N0 + 1, boucle(S, O, N1, N, C0, C)
    ).
