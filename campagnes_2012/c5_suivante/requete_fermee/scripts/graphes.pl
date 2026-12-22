% Les graphes du chemin de la commande (lire_la_figure) et de complement.pl (interpreter/6), texte par texte.
:- initialization(main, main).
:- asserta(user:file_search_path(socle, '/home/user/wt/requete-fermee/oedipamaas/socle')).
:- use_module(socle(oedipamaas), []).
:- use_module(socle(interpretation)).
:- use_module(socle(udpipe)).
:- use_module(library(json)).
main([Base, Entrees]) :-
    oedipamaas:charger_base(Base),
    atom_concat(Base, '/ressources.qlf', R), load_files(R, []),
    oedipamaas:lire_entree_jsonl(Entrees, ctx{genre: inconnu}, Items, _),
    findall(D, member(item(_, ok(D)), Items), Ds),
    findall(T, ( member(D, Ds), oedipamaas:texte_de_figure(D, T) ), Ts),
    length(Ds, N), length(Ts, N),
    udpipe:analyser_lot(Ts, fr, Phs),
    findall(Id-Diff, ( nth1(I, Ds, D), nth1(I, Ts, T), nth1(I, Phs, Ph), Id = D.id,
                       interpretation:interpreter(T, fr, description, 0, Ph, A),
                       oedipamaas:lire_la_figure(ctx{genre: inconnu, strict: false}, D, Ph, B),
                       ( A == B -> fail ; subtract(A, B, X), subtract(B, A, Y), Diff = X/Y ) ), L),
    length(L, NL), format("textes ~d, graphes différents ~d~n", [N, NL]),
    forall(member(E, L), format("~q~n", [E])).
