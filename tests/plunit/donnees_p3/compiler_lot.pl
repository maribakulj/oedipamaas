/*  Compile un lot de libellés avec le moteur d'une racine donnée (test_p3_libelles_base.pl).
    Usage :  RACINE=<dossier contenant oedipamaas/> swipl -q compiler_lot.pl -- BASE LISTE SORTIE
    LISTE : des clauses c(Notation, Langue). SORTIE : res(Notation, Langue, Suffisante, Statut, Raisons), ou
    res(Notation, Langue, erreur(E), erreur, []). Aucune interprétation ici.  */
:- encoding(utf8).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/oedipamaas', M), use_module(M, []).
:- getenv('RACINE', R), atom_concat(R, '/oedipamaas/socle/requetes_iconclass', M), use_module(M, []).

charger(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, []) ).

lire_flux(S, L) :- read_term(S, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_flux(S, R) ).

compiler(N, L, S) :-
    (   catch(requetes_iconclass:compiler(N, L, compilation(_, _, _, Su, _, St, Rs, _)), E, true)
    ->  ( var(E) -> T = res(N, L, Su, St, Rs) ; T = res(N, L, erreur(E), erreur, []) )
    ;   T = res(N, L, erreur(echec), erreur, []) ),
    format(S, "~q.~n", [T]).

main :-
    current_prolog_flag(argv, [Base, Liste, Sortie|_]),
    oedipamaas:charger_base(Base),
    forall(member(F, [ressources, libelles_lus, definitions_index]), charger(Base, F)),
    setup_call_cleanup(open(Liste, read, SL, [encoding(utf8)]), lire_flux(SL, Cs), close(SL)),
    setup_call_cleanup(open(Sortie, write, SS, [encoding(utf8)]),
        forall(member(c(N, L), Cs), compiler(N, L, SS)),
        close(SS)).
:- initialization((main, halt)).
