:- encoding(utf8).
/*  Contrôle statique des lambdas yall (job `tests` de .github/workflows/tests.yml, bloquant).

        swipl outils/ci/controle_lambdas.pl [--liste] [--racine DOSSIER] [--admises FICHIER]

    Le défaut. Une lambda `Params>>Corps` ne partage une variable de sa clause que si elle est déclarée par `{…}/`. Interprétée, elle
    travaille sur une COPIE (une valeur liée à l'appel est gardée, une sortie reste libre) ; compilée (library(yall) chargée avant le
    fichier, ou SWI-Prolog 11.1.3 par library(aggregate)), elle reçoit une variable NEUVE et la valeur est perdue. Le même code ne fait
    donc pas la même chose selon l'ordre de chargement.

    Ce qui est lu. Tous les fichiers .pl sous oedipamaas/, outils/ et tests/, par read_term : aucun module n'est chargé, aucun but du
    dépôt n'est exécuté. Seuls les opérateurs sont déclarés (directives op/3, exports d'un module, modules importés dont la première
    directive exporte des opérateurs), dans un module temporaire. Une erreur de syntaxe fait échouer le contrôle (code 2).

    Ce qui est une lambda, où qu'elle soit (tête, corps, directive, donnée, lambda imbriquée) :
      - Params>>Corps (et Params>>Corps appliquée à des arguments), Params étant une liste ou Libres/Liste ;
      - Libres/Corps, Libres étant {…} (ou {}), Corps n'étant pas une liste.

    Ce qui est signalé : une variable qui apparaît dans la lambda (hors arguments d'application) ET ailleurs dans la même clause ou
    directive, sans être déclarée par la lambda : ni dans {…}/, ni dans ses paramètres, ni paramètre d'une abstraction \X^ de son
    corps. Une variable qui n'apparaît que dans la lambda est locale. Une lambda imbriquée est jugée de même : ce qu'elle partage avec
    la lambda qui l'entoure doit être déclaré aussi.

    Les variables `_`. yall ne voit pas les noms : il n'y a pas d'exception pour elles. Une variable nommée `_X` présente dans la
    lambda et ailleurs est copiée ou perdue comme une autre : elle est signalée. La variable anonyme `_` est neuve à chaque
    occurrence : elle ne peut pas être partagée.

    Limite. Un paramètre dont la variable sert aussi ailleurs dans la clause n'est pas signalé, alors que la même perte peut s'y
    produire : si la variable est liée à l'appel, la lambda interprétée garde sa valeur et la lambda compilée l'ignore.

    La liste fermée : lambdas_admises.pl, à côté de ce fichier, faits admise(Fichier, Nom/Arite, Variable, Raison). Une entrée couvre
    les alertes de ce fichier, de ce prédicat et de cette variable (dans un fichier plunit, test/1 désigne tous ses tests d'arité 1).
    Une directive a pour prédicat (:-)/1. Une entrée sans alerte, ou en double, fait échouer le contrôle.

    Sortie. Code 0 : aucune alerte hors liste et aucune entrée sans objet ; code 1 sinon ; code 2 : le contrôle n'a pas pu se faire
    (dossier sans fichier .pl, syntaxe, liste mal formée, argument inconnu). --liste affiche aussi les alertes admises.  */
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).

:- initialization(main, main).

:- dynamic dossier_de_l_outil/1.
:- prolog_load_context(directory, D), retractall(dossier_de_l_outil(_)), assertz(dossier_de_l_outil(D)).

main(Argv) :-
    set_stream(user_output, encoding(utf8)),
    set_stream(user_error, encoding(utf8)),
    catch(controler(Argv, Code), E, (print_message(error, E), Code = 2)),
    halt(Code).

% controler(+Argv, -Code)
controler(Argv, Code) :-
    dossier_de_l_outil(Outil),
    directory_file_path(Outil, '../..', Racine0),
    directory_file_path(Outil, 'lambdas_admises.pl', Admises0),
    options(Argv, options(false, Racine0, Admises0), options(Liste, Racine1, Admises)),
    absolute_file_name(Racine1, Racine, [file_type(directory), access(read)]),
    fichiers(Racine, Fichiers),
    lire_admises(Admises, Entrees),
    maplist(alertes_du_fichier(Racine), Fichiers, ParFichier, Comptes),
    append(ParFichier, Alertes),
    sum_list(Comptes, Lambdas),
    (   Lambdas =:= 0 -> throw(error(existence_error(lambdas_du_depot, Racine), _)) ; true ),
    partition(admise_(Entrees), Alertes, Admis, Hors),
    exclude(employee(Alertes), Entrees, SansObjet),
    (   Liste == true -> maplist(ecrire_admise(Entrees), Admis) ; true ),
    maplist(ecrire_alerte, Hors),
    maplist(ecrire_sans_objet, SansObjet),
    length(Fichiers, NF), length(Admis, NA), length(Hors, NH), length(SansObjet, NS),
    format("controle_lambdas : ~d fichiers, ~d lambdas, ~d variables partagées admises, ~d hors liste, ~d entrées sans objet~n",
           [NF, Lambdas, NA, NH, NS]),
    (   NH =:= 0, NS =:= 0 -> Code = 0 ; Code = 1 ).

options([], O, O).
options(['--liste'|As], options(_, R, A), O) :- !, options(As, options(true, R, A), O).
options(['--racine', R|As], options(L, _, A), O) :- !, options(As, options(L, R, A), O).
options(['--admises', A|As], options(L, R, _), O) :- !, options(As, options(L, R, A), O).
options([X|_], _, _) :- domain_error(argument_de_controle_lambdas, X).

% fichiers(+Racine, -Relatifs) : chacun des trois dossiers doit exister et contenir des fichiers .pl
fichiers(Racine, Fichiers) :-
    maplist(fichiers_sous(Racine), ['oedipamaas', 'outils', 'tests'], Listes),
    append(Listes, Fichiers).

fichiers_sous(Racine, Nom, Relatifs) :-
    directory_file_path(Racine, Nom, Dossier),
    must_exister(Dossier),
    findall(R,
            ( directory_member(Dossier, Chemin, [recursive(true), extensions([pl]), file_type(regular)]),
              directory_file_path(Racine, R, Chemin) ),
            Rs),
    sort(Rs, Relatifs),
    (   Relatifs == [] -> throw(error(existence_error(fichiers_pl_sous, Dossier), _)) ; true ).

must_exister(Dossier) :- ( exists_directory(Dossier) -> true ; existence_error(directory, Dossier) ).

% --- La liste fermée ----------------------------------------------------------------------------------------------------------

lire_admises(Fichier, Entrees) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_entrees(S, Entrees), close(S)),
    findall(F-P-V, member(admise(F, P, V, _), Entrees), Cles),
    msort(Cles, Triees),
    (   append(_, [C, C|_], Triees) -> throw(error(permission_error(repeter, entree_admise, C), _)) ; true ).

lire_entrees(S, Entrees) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> Entrees = []
    ;   T = (:- encoding(_)) -> lire_entrees(S, Entrees)
    ;   verifier_entree(T), Entrees = [T|Es], lire_entrees(S, Es)
    ).

verifier_entree(T) :-
    (   subsumes_term(admise(_, _, _, _), T) -> T = admise(F, P, V, R) ; type_error(entree_admise, T) ),
    must_be(atom, F),
    (   subsumes_term(_/_, P) -> P = N/A ; type_error(predicate_indicator, P) ),
    must_be(callable, N), must_be(nonneg, A),
    must_be(atom, V),
    must_be(string, R),
    (   normalize_space(string(""), R) -> domain_error(raison_ecrite, R) ; true ).

% alerte(Fichier, Ligne, Pred, Variables) ; admise_/2 ne vaut que pour une alerte à UNE variable (le fichier en produit une par variable)
admise_(Entrees, alerte(F, _, P, V)) :- memberchk(admise(F, P, V, _), Entrees).
employee(Alertes, admise(F, P, V, _)) :- memberchk(alerte(F, _, P, V), Alertes).

ecrire_alerte(alerte(F, L, P, V)) :-
    format("~w:~d: ~q : variable partagée non déclarée par une lambda : ~w~n", [F, L, P, V]).
ecrire_admise(Entrees, alerte(F, L, P, V)) :-
    memberchk(admise(F, P, V, R), Entrees),
    format("~w:~d: ~q : ~w : admise : ~s~n", [F, L, P, V, R]).
ecrire_sans_objet(admise(F, P, V, _)) :-
    format("~w: ~q : ~w : entrée de la liste sans objet (aucune alerte ne lui correspond)~n", [F, P, V]).

% --- La lecture d'un fichier --------------------------------------------------------------------------------------------------

% alertes_du_fichier(+Racine, +Relatif, -Alertes, -NombreDeLambdas)
alertes_du_fichier(Racine, F, Alertes, N) :-
    directory_file_path(Racine, F, Chemin),
    read_file_to_string(Chemin, Texte, [encoding(utf8)]),
    file_directory_name(Chemin, Dossier),
    in_temporary_module(
        M, true,
        setup_call_cleanup(open_string(Texte, S),
                           catch(lire_clauses(S, M, Dossier, Texte-F, Alertes, N), error(syntax_error(E), C),
                                 throw(error(syntax_error(E), fichier(F, C)))),
                           close(S))).

lire_clauses(S, M, Dossier, Source, Alertes, N) :-
    read_term(S, T, [module(M), variable_names(Noms), subterm_positions(Pos), syntax_errors(error)]),
    (   T == end_of_file
    ->  Alertes = [], N = 0
    ;   operateurs(T, M, Dossier),
        alertes_de_la_clause(T, Pos, Noms, Source, As, N1),
        append(As, Suite, Alertes),
        lire_clauses(S, M, Dossier, Source, Suite, N2),
        N is N1 + N2
    ).

% les opérateurs qu'une directive met en place pour la suite de la lecture
operateurs(T, M, Dossier) :-
    (   nonvar(T), T = (:- D), nonvar(D) -> directive(D, M, Dossier) ; true ).

directive(op(P, A, Noms), M, _) :- !, op(P, A, M:Noms).
directive(module(_, Exports), M, _) :- !, exports_op(Exports, M).
directive(use_module(Spec), M, D) :- !, importer_ops(Spec, M, D).
directive(use_module(Spec, _), M, D) :- !, importer_ops(Spec, M, D).
directive(ensure_loaded(Spec), M, D) :- !, importer_ops(Spec, M, D).
directive(reexport(Spec), M, D) :- !, importer_ops(Spec, M, D).
directive(_, _, _).

exports_op(Exports, M) :-
    (   is_list(Exports)
    ->  forall(( member(E, Exports), nonvar(E), E = op(P, A, Noms) ), op(P, A, M:Noms))
    ;   true
    ).

% un module importé n'est pas chargé : seule sa première directive est lue. Un fichier introuvable n'apporte aucun opérateur ; s'il en
% fallait un, la lecture de la suite échoue sur une erreur de syntaxe.
importer_ops(Spec, M, Dossier) :-
    (   is_list(Spec)
    ->  forall(member(S, Spec), importer_ops_un(S, M, Dossier))
    ;   importer_ops_un(Spec, M, Dossier)
    ).

importer_ops_un(Spec, M, Dossier) :-
    (   ground(Spec),
        absolute_file_name(Spec, Chemin, [file_type(prolog), access(read), relative_to(Dossier), file_errors(fail), solutions(first)]),
        file_name_extension(_, pl, Chemin),
        setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), premiere_clause(S, T), close(S)),
        nonvar(T), T = (:- module(_, Exports))
    ->  exports_op(Exports, M)
    ;   true
    ).

premiere_clause(S, T) :-
    read_term(S, T0, [syntax_errors(error)]),
    (   nonvar(T0), T0 = (:- encoding(_)) -> premiere_clause(S, T) ; T = T0 ).

% --- Les lambdas d'une clause -------------------------------------------------------------------------------------------------

% Les variables de la clause sont liées à '$lv'(I) : deux occurrences d'une variable sont alors deux termes égaux, qu'on compte.
alertes_de_la_clause(T, Pos, Noms, Texte-F, Alertes, N) :-
    copy_term(T-Noms, T1-Noms1),
    numbervars(T1, 0, _, [functor_name('$lv'), attvar(skip)]),
    findall(Depart-Lambda, lambda_dans(T1, Pos, Depart, Lambda), Lambdas),
    length(Lambdas, N),
    (   N =:= 0
    ->  Alertes = []
    ;   predicat(T1, PI),
        occurrences(T1, Toutes),
        findall(alerte(F, Ligne, PI, Nom),
                ( member(Depart-Lambda, Lambdas),
                  partagees(Lambda, Toutes, Vars),
                  Vars \== [],
                  ligne(Texte, Depart, Ligne),
                  member(V, Vars),
                  nom(Noms1, V, Nom) ),
                Alertes0),
        list_to_set(Alertes0, Alertes)                 % deux lambdas d'une même ligne, la même variable : une seule alerte
    ).

nom(Noms, V, Nom) :- member(Nom = W, Noms), W == V, !.

ligne(Texte, Depart, Ligne) :-
    sub_string(Texte, 0, Depart, _, Avant),
    split_string(Avant, "\n", "", Morceaux),
    length(Morceaux, Ligne).

predicat((:- _), (:-)/1) :- !.
predicat((?- _), (:-)/1) :- !.
predicat((Tete :- _), PI) :- !, indicateur(Tete, 0, PI).
predicat((Tete => _), PI) :- !, ( subsumes_term((_, _), Tete) -> Tete = (H, _) ; H = Tete ), indicateur(H, 0, PI).
predicat((Tete --> _), PI) :- !, ( subsumes_term((_, _), Tete) -> Tete = (H, _) ; H = Tete ), indicateur(H, 2, PI).
predicat(Tete, PI) :- indicateur(Tete, 0, PI).

indicateur(M:Tete, Plus, M:PI) :- !, indicateur(Tete, Plus, PI).
indicateur(Tete, Plus, Nom/Arite) :- functor(Tete, Nom, A), Arite is A + Plus.

% lambda_dans(+Terme, +Position, -Depart, -Lambda) : toute lambda de Terme, à toute profondeur, avec son décalage dans le fichier
lambda_dans(T, parentheses_term_position(_, _, Pos), D, L) :- !, lambda_dans(T, Pos, D, L).
lambda_dans(T, Pos, Depart, Lambda) :-
    compound(T),
    T \= '$lv'(_),
    (   lambda(T, Lambda),
        arg(1, Pos, Depart)
    ;   compound_name_arguments(T, _, Args),
        positions_des_arguments(Pos, Args, Positions),
        argument(Args, Positions, Sous, PosSous),
        lambda_dans(Sous, PosSous, Depart, Lambda)
    ).

% Le parcours suit le TERME (aucune lambda ne peut lui échapper) ; la position ne sert qu'au numéro de ligne. Une forme de position sans
% détail par argument (dictionnaire, chaîne lue en liste) donne à chaque argument la position du terme entier.
positions_des_arguments(Pos, Args, Positions) :-
    (   detail(Pos, Ps), same_length(Args, Ps)
    ->  Positions = Ps
    ;   same_length(Args, Positions), maplist(=(Pos), Positions)
    ).

detail(term_position(_, _, _, _, Ps), Ps).
detail(brace_term_position(_, _, P), [P]).
detail(list_position(De, A, [P|Ps], Queue), [P, PosQueue]) :-
    (   Ps \== [] -> PosQueue = list_position(De, A, Ps, Queue)
    ;   Queue == none -> PosQueue = De-A
    ;   PosQueue = Queue
    ).

argument([A|_], [P|_], A, P).
argument([_|As], [_|Ps], A, P) :- argument(As, Ps, A, P).

% lambda(+Terme, -l(Coeur, Declarees)) : le cœur (sans les arguments d'application) et les termes qui déclarent des variables
lambda(T, l(Params-Corps, Libres-Liste-Abstraits)) :-
    compound_name_arguments(T, '>>', [Params, Corps|_]),
    parametres(Params, Libres, Liste),
    callable(Corps), !,
    abstraits(Corps, Abstraits).
lambda(T, l(Libres-Corps, Libres-Abstraits)) :-
    compound_name_arguments(T, /, [Libres, Corps|_]),
    libres(Libres),
    callable(Corps), \+ is_list(Corps),
    abstraits(Corps, Abstraits).

parametres(Params, Libres, Liste) :-
    Params \= '$lv'(_),
    (   Params = F/Liste
    ->  is_list(Liste), ( libres(F) -> Libres = F ; Libres = [] )
    ;   is_list(Params), Libres = [], Liste = Params
    ).

libres(F) :- F \= '$lv'(_), ( F = {_} -> true ; F == {} ).

% abstraits(+Corps, -Termes) : les paramètres des abstractions \X^ du corps (library(lambda))
abstraits(Corps, Termes) :-
    findall(X,
            ( sous(Corps, S), compound(S), compound_name_arguments(S, \, [A|_]), abstraction(A, X) ),
            Termes).

abstraction(A, X) :- A \= '$lv'(_), A = Y^R, ( X = Y ; abstraction(R, X) ).

sous(T, T).
sous(T, S) :- compound(T), T \= '$lv'(_), compound_name_arguments(T, _, As), member(A, As), sous(A, S).

% occurrences(+Terme, -Paires) : Variable-Nombre, triées
occurrences(T, Paires) :-
    findall(V, ( sous(T, V), subsumes_term('$lv'(_), V) ), Vs),
    msort(Vs, Triees),
    clumped(Triees, Paires).

% les variables du cœur, non déclarées, qui apparaissent plus de fois dans la clause que dans le cœur
partagees(l(Coeur, Declarees), Toutes, Partagees) :-
    occurrences(Coeur, Dedans),
    occurrences(Declarees, PairesDeclarees),
    pairs_keys(PairesDeclarees, Vs),
    findall(V,
            ( member(V-N, Dedans), \+ memberchk(V, Vs), memberchk(V-Total, Toutes), Total > N ),
            Partagees).
