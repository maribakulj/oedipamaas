:- use_module(library(json)).
:- use_module('/home/user/wt-qr5/oedipamaas/socle/presomption').
:- initialization(main, main).
main :-
    Cibles = ['B009'-'44G5111','B041'-'44G5111','B061'-'44G5111','B030'-'31E1','B058'-'31E1','B032'-'11L541411','B032'-'31F27','B062'-'11L541411','B062'-'31F27','B051'-'42D4','sonde_S02'-'71C131','sonde_S03'-'71C131','sonde_S03'-'43C1131'],
    open('sorties/base.jsonl', read, S, [encoding(utf8)]),
    lire(S, Cibles), close(S).
lire(S, Cibles) :-
    read_line_to_string(S, L),
    (   L == end_of_file -> true
    ;   atom_json_dict(L, D, []),
        atom_string(DocA, D.document),
        (   get_dict(codes, D, Cs) -> true ; Cs = [] ),
        forall(( member(C, Cs), atom_string(N, C.notation), memberchk(DocA-N, Cibles) ), traite(DocA, N, C)),
        lire(S, Cibles)
    ).
traite(Doc, N, C) :-
    forall(member(P, C.satisfaction.preuves),
           (   term_string(T, P.terme), T = preuve(_, [_,_,_,langues(_, LQ)], _, _, _, _),
               findall(V-R, ( member(V, [v1,v2,v3]), ( presomption:preuve_presomptive(V-LQ, scene, T, R) -> true ; R = non ) ), Rs),
               format("~w ~w ~w : ~w~n", [Doc, N, LQ, Rs]) )).
