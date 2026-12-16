:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
main :-
    current_prolog_flag(argv, [Base, Entree|_]),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(conllu)), use_module(socle(udpipe)),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), json_read_dict(S, Ps), close(S)),
    Ps = [_,P],
    atom_string(La, P.langue),
    udpipe:analyser_lot([P.texte], La, [Phr]),
    b_setval(interpretation_langue, La),
    interpretation:jetons(Phr, Ts),
    interpretation:entites(Ts, Ents),
    findall(F, interpretation:fait(Ts, Ents, F), Fs000), sort(Fs000, Fs00),
    findall(V-T, member(evenement(V,_,passage_de(T)), Fs00), L),
    forall(member(V-T, L), ( mondes:monde_evenement(Ts,T,M) -> format("~w ~w~n",[V,M]) ; format("~w echec~n",[V]))),
    interpretation:identifiants_uniques(Fs00, Fs0),
    interpretation:qualifier(Ts, Ents, Fs0, Fs10),
    forall(member(portee(A,X), Fs10), (sub_atom(A,0,1,_,v) -> format("pre ~w ~w~n",[A,X]) ; true)),
    mondes:mondes(0, Ts, Ents, Fs10, Fs1),
    forall(member(portee(A,X), Fs1), (sub_atom(A,0,1,_,v) -> format("post ~w ~w~n",[A,X]) ; true)).
