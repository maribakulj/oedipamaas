/* Diagnostic : imprime la première preuve d'une paire (id, n) pour un K. swipl inspecter.pl BASE ENTREE.json ID N [options K] */
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-qualif04b-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module('/home/user/oedipamaas-qualif04b-wt/outils/noyau/choix_k').
main :-
    current_prolog_flag(argv, [Base, Entree, Id, N|Args]),
    options_k(Args, Opts, _),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(codage)), use_module(socle(satisfaction)), use_module(socle(verificateur)),
    use_module(socle(conllu)), use_module(socle(udpipe)),
    valider_et_choisir_k(Opts, KInfo), k_module(KInfo, K),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), json_read_dict(S, Ps), close(S)),
    member(P, Ps), atom_string(Id, P.id), format(atom(N0), "~w", [P.n]), N0 == N, !,
    atom_string(La, P.langue), atom_string(Lq, P.langue_requete), term_string(Su, P.suffisante),
    udpipe:analyser_lot([P.description], La, [Phr]),
    interpretation:interpreter(P.description, La, description, 0, Phr, Fs),
    satisfaction:satisfaire(K, Fs, Su, [langue_requete(Lq)], resultat(St, Els, _)),
    format("statut ~w~n", [St]),
    ( Els = [E|_] -> print_term(E, [right_margin(160)]), nl ; true ),
    forall(member(F, Fs), ( F = entite(_,_,_) -> format("~q~n", [F]) ; F = evenement(_,_,_) -> format("~q~n", [F]) ; true )).
