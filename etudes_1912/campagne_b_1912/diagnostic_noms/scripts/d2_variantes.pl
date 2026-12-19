/*  D2 : recalcule, avec le code de OEDIPAMAAS_DEPOT (la COPIE de travail du brouillon pour les variantes ; le dépôt pour la référence), la liste
    de noms de chaque notation-langue d'individu ou de récit : definitions:conditions/7, clause `individu`, sans rien écrire dans le dépôt.
    Sortie : notation, langue, type, nb_cles, cles (séparées par « | »).      swipl d2_variantes.pl BASE SORTIE.tsv   */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(definitions)).
:- use_module(library(main)).
:- use_module(library(error)).
main([Base, Sortie]) :-
    absolute_file_name(Base, B, [file_type(directory), access(read)]),
    oedipamaas:charger_base(B),
    forall(member(F, ['/libelles_lus']), ( atom_concat(B, F, C), use_module(C, []) )),
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]) ), Ps0), sort(Ps0, Ps),
    open(Sortie, write, S), nb_setval(n, 0),
    format(S, "notation\tlangue\ttype\tnb\tcles\n", []),
    forall(member(N-L, Ps),
           (   definitions:type_libelle(N, Type), memberchk(Type, [individu, recit]),
               libelles_lus:partie(N, L, 1, _, Net, Ms, Ph), b_setval(definitions_langue, L),
               definitions:conditions(Type, N, L, Net, Ph, Ms, Cs), memberchk(nom(r, Ks), Cs), is_list(Ks)
           ->  length(Ks, Nb), atomic_list_concat(Ks, '|', KS), nb_getval(n, X), X1 is X + 1, nb_setval(n, X1),
               format(S, "~w\t~w\t~w\t~w\t~w\n", [N, L, Type, Nb, KS])
           ;   true )),
    close(S), nb_getval(n, Nb), must_be(positive_integer, Nb), format(user_error, "listes : ~d~n", [Nb]).
