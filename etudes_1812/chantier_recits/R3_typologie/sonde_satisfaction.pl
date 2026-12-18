/* Sonde de typologie R3 (hors dépôt, lecture seule) : rejoue la satisfaction du noyau sur un graphe lu et une notation,
   requête entière puis atome par atome, avec le K historique de la commande (sans convention).
   swipl sonde_satisfaction.pl SRC BASE ENTREE.jsonl
   ENTREE : une ligne JSON {id, langue, notation, graphe:[{f,a}]} ; sortie : une ligne JSON par test.
   Ne modifie ni le worktree ni la base : charge les fichiers, n'écrit que sur la sortie standard. */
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
essai_atome(Fs, L, N, At, R) :- essai(Fs, L, N, At, St), format(string(AS), "~q", [At]), R = _{atome: AS, statut: St}.
essai_disjoint(Fs, L, N, Dj, R) :- essai(Fs, L, N, Dj, St), format(string(DS), "~q", [Dj]), R = _{disjoint: DS, statut: St}.
terme(F, Args, T) :- atom_string(Fa, F), maplist(arg_terme(Fa), Args, As), T =.. [Fa|As].
arg_terme(texte, X, X) :- string(X), !.
arg_terme(alternative, X, Y) :- string(X), sub_string(X, 0, 1, _, "["), !, term_string(Y, X).  % liste sérialisée en chaîne par le lecteur de graphe
arg_terme(_, X, Y) :- string(X), !, atom_string(Y, X).
arg_terme(F, X, Y) :- is_list(X), !, maplist(arg_terme(F), X, Y).
arg_terme(_, X, X).

un(D) :-
    get_dict(graphe, D, Gr), maplist(fait, Gr, Fs),
    atom_string(L, D.langue), atom_string(N, D.notation),
    assertions:valider(Fs, Err),
    (   Err \== [] -> format(string(ES), "~q", [Err]), sortir(D.id, _{erreur: "graphe_invalide", detail: ES})
    ;   requetes_index:requete_compilee(N, L, _, requete(_, Suff), _, StatutC, _, _), Suff \== aucune
    ->  essai(Fs, L, N, Suff, Entier),
        atomes(Suff, Ats),
        maplist(essai_atome(Fs, L, N), Ats, Rs),
        disjoints(Suff, Ds),
        maplist(essai_disjoint(Fs, L, N), Ds, Rd),
        format(string(SS), "~q", [Suff]),
        sortir(D.id, _{compilation: StatutC, suff: SS, entier: Entier, atomes: Rs, disjoints: Rd})
    ;   requetes_index:requete_compilee(N, L, Ty, _, _, StatutC, Rais, _)
    ->  format(string(RS), "~q", [Rais]), sortir(D.id, _{compilation: StatutC, type: Ty, suff: "aucune", raisons: RS})
    ;   sortir(D.id, _{compilation: "absente_de_l_index"})
    ).

essai(Fs, L, N, F, St) :-
    catch(( satisfaction:satisfaire(adaptateur_historique, Fs, requete(N, F), [langue_requete(L), budget(300000)], resultat(St0, _, C)),
            format(string(St), "~w/~w", [St0, C]) ),
          E, ( format(string(St), "erreur(~q)", [E]) )), !.
essai(_, _, _, _, "echec").

% les atomes élémentaires d'une formule (type, evenement, nom, propriete, role, relation, meme, ...), sans doublon
atomes(et(L), As) :- !, maplist(atomes, L, Ls), append(Ls, As0), list_to_set(As0, As).
atomes(ou(L), As) :- !, maplist(atomes, L, Ls), append(Ls, As0), list_to_set(As0, As).
atomes(non(_), []) :- !.
atomes(A, [A]).

disjoints(ou(L), L) :- !.
disjoints(_, []).

sortir(Id, Dict0) :- put_dict(id, Dict0, Id, Dict), json_write_dict(current_output, Dict, [width(0)]), nl, flush_output.
