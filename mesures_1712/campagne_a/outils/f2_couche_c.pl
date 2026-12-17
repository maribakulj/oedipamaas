:- encoding(utf8).
/*  Campagne A, lot A7 : l'outil F-2 antérieur (f2_conflits.pl, INCHANGÉ) sur un K de la couche C (K compilé par le constructeur ; usage(tests) : `--k-essai`).
    F2_DEPOT=/tmp/wt-ca swipl -g main -t halt f2_couche_c.pl -- K_DIR SORTIE.json
    Les alias et distinctions non attestés ne sont jamais compilés (G-1) : le zéro attendu est STRUCTUREL, ce n'est pas une mesure de fréquence. */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(json)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- ( getenv('F2_DEPOT', D) -> true ; D = '/tmp/wt-ca' ), atom_concat(D, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)),
   atom_concat(D, '/outils/noyau/choix_k', C), use_module(C).
:- use_module(socle(oedipamaas)).
:- use_module(socle(satisfaction)).
:- load_files('/home/user/donnees/mesures/f26_f2_1712/outils/f2_conflits.pl', [silent(true)]).

main :-
    current_prolog_flag(argv, [KDir, Sortie]),
    choix_k:options_k(['--k', KDir, '--k-essai'], Opts, Rest), ( Rest == [] -> true ; throw(error(usage_incorrect(Rest), _)) ),
    choix_k:valider_et_choisir_k(Opts, KInfo), choix_k:k_module(KInfo, K), choix_k:k_mode_json(KInfo, Km),
    rapport(K, R0), R = R0.put(k, Km),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]), json_write_dict(S, R, [width(100)]), close(S)),
    format("~q~n", [R.resume]).
