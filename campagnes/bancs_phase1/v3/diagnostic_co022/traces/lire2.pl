% Brouillon : lit des textes et imprime jetons + assertions d'événement (lecture seule ; ne modifie rien)
:- initialization(main, main).
:- multifile user:file_search_path/2.
:- dynamic user:file_search_path/2.
:- asserta(user:file_search_path(socle, '/home/user/oedipamaas-n04-wt/oedipamaas/socle')).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
main :-
    current_prolog_flag(argv, [Base, Entree, Genre|_]),
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    use_module(socle(conllu)), use_module(socle(udpipe)),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), json_read_dict(S, Ps), close(S)),
    forall(member(P, Ps), traiter(P, Genre)).
traiter(P, Genre) :-
    atom_string(La, P.langue), 
    udpipe:analyser_lot([P.texte], La, [Phr]),
    atom_string(G, Genre),
    interpretation:interpreter(P.texte, La, G, 0, Phr, Fs),
    format("~n##### ~w (~w, genre ~w)~n~w~n", [P.id, La, G, P.texte]),
    forall(member(phrase(Ms), Phr), forall(member(M, Ms), format("  ~q~n", [M]))),
    forall(( member(F, Fs), ( F = evenement(_,_,_) ; F = role(_,_,_) ; F = propriete(_,_,_,_) ) ), format("~q~n", [F])),
    forall(( member(evenement(V,_,_), Fs), member(Q, Fs), Q =.. [N,V|R], memberchk(N,[polarite,modalite,portee,enonciateur]) ), format("   ~q~n", [Q])), 
    ( R = [] -> true ; true ).
