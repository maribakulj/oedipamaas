/* Mesure du chargement d'un K (mur, CPU) comme le fait l'outil : valider_et_choisir_k puis k_module.
   swipl chargement_k.pl BASE [options K] */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module('/home/user/oedipamaas-n04-wt/outils/noyau/choix_k').
main :-
    current_prolog_flag(argv, [Base|Args]),
    options_k(Args, Opts, _),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    statistics(cputime, C0), get_time(T0),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K),
    statistics(cputime, C1), get_time(T1),
    Mur is T1-T0, Cpu is C1-C0,
    format("chargement K ~w : mur ~2f s, cpu ~2f s~n", [K, Mur, Cpu]).
