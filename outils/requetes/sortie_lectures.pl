/*  Écrit la sortie des lectures vers l'étape 2 (spécification de l'étape 1, § 13 : E5) pour toutes les lignes scène et classe
    d'une base.
        swipl outils/requetes/sortie_lectures.pl BASE SORTIE
    BASE/requetes_index.pl doit être à jour (son empreinte est contrôlée : un index périmé est une erreur) : les lignes sont les
    siennes, et le statut et les raisons écrits sont les siens (les corrections sur l'ensemble de l'index ne changent que ceux-là).
    Les faits de chaque ligne sont relus par lectures_sortie:sortie_ligne/3. SORTIE ne doit pas exister.
    Une ligne dont la sortie échoue ou lève une erreur arrête la commande : aucun fichier partiel.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(empreinte_code)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).

main :-
    current_prolog_flag(argv, Argv),
    ( Argv = [Base, Sortie] -> true ; domain_error(arguments_base_sortie, Argv) ),
    ( exists_file(Sortie) -> permission_error(ecraser, fichier, Sortie) ; true ),
    racine_du_depot(Racine),
    controler_produit(Base, Racine, requetes_index, Verdict),
    ( Verdict == ok -> true ; throw(error(index_perime(Verdict), context(main/0, Base))) ),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index', '/requetes_index']),
           ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    use_module(socle(lectures_sortie)),
    requetes_iconclass:controler_morphologie,
    findall(N-L, ( requetes_index:requete_compilee(N, L, T, _, _, _, _, _), memberchk(T, [scene, classe]) ), Cles0),
    sort(Cles0, Cles), length(Cles, Total),
    ( Total > 0 -> true ; existence_error(lignes_scene_ou_classe, Base) ),
    format(user_error, "~d lignes~n", [Total]),
    get_time(T0),
    concurrent_maplist(ligne, Cles, Tss),
    append(Tss, Termes),
    lectures_sortie:ecrire_sortie(Sortie, Termes),
    get_time(T1), Dt is T1 - T0, format(user_error, "~1f s~n", [Dt]),
    findall(Foncteur, ( member(Terme, Termes), functor(Terme, Foncteur, _) ), Fs0), msort(Fs0, Fs), clumped(Fs, Comptes),
    format(user_error, "termes écrits : ~w~n", [Comptes]).

ligne(N-L, Termes) :-
    (   lectures_sortie:sortie_ligne(N, L, Ts0) -> true
    ;   throw(error(echec_de_la_sortie(N, L), context(sortie_lectures/0, _)))
    ),
    requetes_index:requete_compilee(N, L, _, _, _, St, Rs, _),
    maplist(statut_de_l_index(St, Rs), Ts0, Termes), !.

statut_de_l_index(St, Rs, lecture_statut(N, L, _, _), lecture_statut(N, L, St, Rs)) :- !.
statut_de_l_index(_, _, T, T).
