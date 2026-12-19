/*  D4 : collisions de la normalisation (normaliser_nom/2) sur le vocabulaire PROPRE des libellés d'Iconclass (mots de catégorie PROPN de libelles_lus.pl, partie 1) :
    des formes d'origine distinctes (hors casse) qui reçoivent la MÊME clé. Sortie : cle, langue, nb_formes, formes (séparées par « | »).
    swipl d4_collisions_accents.pl BASE SORTIE.tsv */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- dynamic forme/3.
main([Base, Sortie]) :-
    atom_concat(Base, '/libelles_lus', F), use_module(F, []),
    forall(( libelles_lus:partie(_, L, _, _, _, _, Ph), member(phrase(Ms), Ph), member(M, Ms),
             M = mot(_, Fo, _, 'PROPN', _, _, _, _, _), atom_length(Fo, Lg), Lg >= 2 ),
           ( downcase_atom(Fo, Fm), ( forme(L, Fm, _) -> true ; noms_propres:normaliser_nom(Fo, K), assertz(forme(L, Fm, K)) ) )),
    aggregate_all(count, forme(_, _, _), Nf), must_be(positive_integer, Nf),
    findall(L-K, forme(L, _, K), LKs0), sort(LKs0, LKs),
    open(Sortie, write, S), format(S, "langue\tcle\tnb_formes\tformes\n", []),
    forall(member(L-K, LKs),
           ( findall(Fm, forme(L, Fm, K), Fs0), sort(Fs0, Fs),
             (   Fs = [_, _|_] -> length(Fs, N), atomic_list_concat(Fs, '|', FS), format(S, "~w\t~w\t~d\t~w\n", [L, K, N, FS]) ; true ) )),
    close(S), format(user_error, "formes propres distinctes : ~d~n", [Nf]).
