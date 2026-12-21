:- encoding(utf8).
/*  Lanceur de univers_k.pl (U-K du banc comparatif).
        swipl outils/comparaisons/lancer_univers_k.pl -- --base=DOSSIER_BASE --sortie=DOSSIER_SORTIE [--univers-tout=FICHIER]
    Écrit univers_k.txt (compilee ou partielle), univers_k_compilee.txt (compilee seul), univers_k_en.txt, univers_k_fr.txt et univers_k.comptes.json dans DOSSIER_SORTIE. Une option absente est une erreur.  */
:- initialization(main, main).
:- use_module(library(main)).
:- use_module(library(option)).
:- use_module(library(error)).
:- prolog_load_context(directory, D), assertz(user:file_search_path(comparaisons, D)).
:- use_module(univers_k).

main(Argv) :-
    argv_options(Argv, [], Opts),
    forall(member(K, [base, sortie]), ( Opt =.. [K, _], option(Opt, Opts) -> true ; existence_error(option, K) )),
    option(base(Base), Opts), option(sortie(Dir), Opts),
    ( option(univers_tout(UT), Opts) -> true ; UT = aucun ),
    charger_index(Base),
    ecrire_univers_k(Dir, UT, _).
