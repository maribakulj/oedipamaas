/* Diagnostic (lecture seule) : les assertions de figure que le chemin du noyau donne au noyau pour des documents,
   par oedipamaas:assertions_de_figure/3 (exporté, protocole 1.5). Usage : swipl diag_assertions.pl DEPOT BASE ENTREE.jsonl */
:- initialization(main, main).
:- use_module(library(json)).
main :-
    current_prolog_flag(argv, [Depot, Base, Entree]),
    atom_concat(Depot, '/oedipamaas/socle/oedipamaas.pl', F), use_module(F),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), lire(S, Ds), close(S)),
    forall(member(D, Ds), un(Base, D)).
lire(S, Ds) :- read_line_to_string(S, L), ( L == end_of_file -> Ds = [] ; L == "" -> lire(S, Ds) ;
    atom_json_dict(L, D, [value_string_as(string)]), Ds = [D|R], lire(S, R) ).
un(Base, D) :-
    format("=== ~w : ~w~n", [D.id, D.texte]),
    (   catch(oedipamaas:assertions_de_figure(Base, D, Fs), E, (print_message(error, E), fail))
    ->  forall(( member(X, Fs), \+ functor(X, texte, 1), \+ functor(X, passage, 3) ), format("  ~q~n", [X]))
    ;   format("  (aucune assertion)~n") ).
