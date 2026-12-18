/* Sonde contrefactuelle (révision R3, hors dépôt, lecture seule) : rejoue satisfaction:satisfaire/5 du noyau sur un graphe
   (éventuellement réécrit par l'appelant : portée neutralisée, lemme corrigé) pour une liste de tests, chacun avec la requête
   compilée de l'index ou une requête de remplacement (« requête stricte » ou « requête corrigée ») donnée en texte.
   swipl sonde_contrefactuelle.pl SRC BASE ENTREE.jsonl
   ENTREE : une ligne JSON {id, langue, graphe:[{f,a}], tests:[{tid, notation, requete?}]} ; sortie : une ligne JSON par test.
   N'écrit que sur la sortie standard. */
:- initialization(main, main).
:- use_module(library(json)).
:- use_module(library(apply)).

main :-
    current_prolog_flag(argv, [Src, Base, Entree]),
    forall(member(F, ['wordnet.qlf', 'ressources.qlf', 'requetes_index.qlf']),
           ( directory_file_path(Base, F, P), load_files(P, [redefine_module(true)]) )),
    atom_concat(Src, '/oedipamaas/k/adaptateur_historique.pl', A), use_module(A, []),
    adaptateur_historique:definir_options([]),
    atom_concat(Src, '/oedipamaas/socle/satisfaction.pl', S), use_module(S),
    atom_concat(Src, '/oedipamaas/socle/assertions.pl', As), use_module(As),
    setup_call_cleanup(open(Entree, read, In, [encoding(utf8)]), lire(In), close(In)).

lire(In) :-
    read_line_to_string(In, L),
    (   L == end_of_file -> true
    ;   L == "" -> lire(In)
    ;   atom_json_dict(L, D, [value_string_as(string)]), un(D), lire(In)
    ).

fait(G, T) :- get_dict(f, G, F), get_dict(a, G, A), terme(F, A, T).
terme(F, Args, T) :- atom_string(Fa, F), maplist(arg_terme(Fa), Args, As), T =.. [Fa|As].
arg_terme(texte, X, X) :- string(X), !.
arg_terme(alternative, X, Y) :- string(X), sub_string(X, 0, 1, _, "["), !, term_string(Y, X).
arg_terme(_, X, Y) :- string(X), !, atom_string(Y, X).
arg_terme(F, X, Y) :- is_list(X), !, maplist(arg_terme(F), X, Y).
arg_terme(_, X, X).

un(D) :-
    get_dict(graphe, D, Gr), maplist(fait, Gr, Fs),
    atom_string(L, D.langue),
    assertions:valider(Fs, Err),
    (   Err \== []
    ->  format(string(ES), "~q", [Err]),
        forall(member(T, D.tests), sortir(_{id: D.id, tid: T.tid, statut: "graphe_invalide", detail: ES}))
    ;   forall(member(T, D.tests), test(Fs, L, D.id, T))
    ).

test(Fs, L, Id, T) :-
    atom_string(N, T.notation),
    (   get_dict(requete, T, RS), RS \== null
    ->  catch(term_string(Suff, RS), E, (format(string(ES), "~q", [E]), sortir(_{id: Id, tid: T.tid, statut: "requete_illisible", detail: ES}), fail)),
        Src = remplacee
    ;   requetes_index:requete_compilee(N, L, _, requete(_, Suff), _, _, _, _), Suff \== aucune
    ->  Src = index
    ;   sortir(_{id: Id, tid: T.tid, statut: "sans_requete"}), fail
    ),
    !,
    essai(Fs, L, N, Suff, St),
    (   get_dict(detail, T, true)
    ->  (   catch(( satisfaction:satisfaire(adaptateur_historique, Fs, requete(N, Suff), [langue_requete(L), budget(300000)], R),
                    format(string(DS), "~q", [R]) ), E2, format(string(DS), "erreur(~q)", [E2]))
        ->  true
        ;   DS = "echec"
        ),
        sortir(_{id: Id, tid: T.tid, source: Src, statut: St, detail: DS})
    ;   sortir(_{id: Id, tid: T.tid, source: Src, statut: St})
    ).
test(_, _, _, _).

essai(Fs, L, N, F, St) :-
    catch(( satisfaction:satisfaire(adaptateur_historique, Fs, requete(N, F), [langue_requete(L), budget(300000)], resultat(St0, _, C)),
            format(string(St), "~w/~w", [St0, C]) ),
          E, ( format(string(St), "erreur(~q)", [E]) )), !.
essai(_, _, _, _, "echec").

sortir(Dict) :- json_write_dict(current_output, Dict, [width(0)]), nl, flush_output.
