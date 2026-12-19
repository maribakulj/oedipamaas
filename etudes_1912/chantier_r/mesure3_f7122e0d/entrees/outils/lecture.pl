/* Sonde d'audit (hors dépôt) : les assertions que le chemin du noyau donne au noyau pour un document, exactement
   comme calcul_noyau_/7 (texte_et_titre, interpretation:interpreter/6, dit_par_le_titre/3, assertions:valider/2).
   swipl lecture.pl SRC ENTREE.jsonl : une ligne JSON par document en entrée ; écrit les assertions sur la sortie. */
:- initialization(main, main).
:- use_module(library(json)).
main :-
    current_prolog_flag(argv, [Src, Entree]),
    atom_concat(Src, '/oedipamaas/socle/oedipamaas.pl', F), use_module(F),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), lire(S, Ds), close(S)),
    forall(member(D, Ds), un(D)).
lire(S, Ds) :- read_line_to_string(S, L), ( L == end_of_file -> Ds = [] ; L == "" -> lire(S, Ds) ;
    atom_json_dict(L, D, [value_string_as(string)]), Ds = [D|R], lire(S, R) ).
un(D) :-
    oedipamaas:texte_et_titre(D, T, Fin), atom_string(L, D.langue),
    ( get_dict(genre, D, G0) -> atom_string(G, G0) ; G = inconnu ),
    udpipe:analyser(T, L, Ps),
    interpretation:interpreter(T, L, G, Fin, Ps, Fs0),
    oedipamaas:dit_par_le_titre(Fin, Fs0, Fs), assertions:valider(Fs, Err),
    format("=== ~w (fin du titre ~w, erreurs ~q)~n", [D.id, Fin, Err]),
    forall(( member(X, Fs), \+ functor(X, texte, 1), \+ functor(X, passage, 3) ), format("  ~q~n", [X])).
