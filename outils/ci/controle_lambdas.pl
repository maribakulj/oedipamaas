:- encoding(utf8).
/*  Contrôle statique des lambdas yall (job `tests` de .github/workflows/tests.yml, bloquant).

        swipl outils/ci/controle_lambdas.pl -- [--liste] [--racine DOSSIER] [--admises FICHIER] [fichiers…]

    Sans fichier : tous les .pl sous oedipamaas/, outils/ et tests/ de la racine (celle du dépôt où est l'outil). Avec des fichiers :
    eux seuls, où qu'ils soient.

    Le défaut. Une lambda `Params>>Corps` ne partage une variable de sa clause que si elle est déclarée par `{…}/`. Interprétée, elle
    travaille sur une COPIE (une valeur liée à l'appel est gardée, une sortie reste libre) ; compilée (library(yall) chargée avant le
    fichier, ou SWI-Prolog 11.1.3 par library(aggregate)), elle reçoit une variable NEUVE et la valeur est perdue. Le même code ne fait
    donc pas la même chose selon l'ordre de chargement.

    Rien n'est chargé. Les fichiers contrôlés sont lus par read_term : aucun module n'est chargé, aucun but n'est exécuté. Seuls les
    opérateurs sont déclarés (directives op/3, exports d'un module, modules importés dont la première directive exporte des
    opérateurs), dans un module temporaire. swipl consulterait les fichiers placés après le script sans `--` : le contrôle s'exécute
    donc PENDANT le chargement de ce fichier et arrête le processus avant qu'un autre fichier de la ligne de commande soit chargé.

    Ce qui est une lambda, où qu'elle soit (tête, corps, directive, donnée, lambda imbriquée) :
      - Params>>Corps (et Params>>Corps appliquée à des arguments), Params étant une liste ou Libres/Liste ;
      - Libres/Corps, Libres étant {…} (ou {}), Corps n'étant pas une liste.

    La variable partagée : elle figure dans la lambda (hors arguments d'application) ET dans la clause (ou la directive) HORS de toute
    lambda ; elle n'est ni dans le {…}/ de la lambda, ni paramètre d'une abstraction \X^ de son corps. Une variable qui ne figure que
    dans des lambdas, même plusieurs, est locale. Pour une lambda imbriquée, la lambda qui l'entoure tient lieu de clause : ce qui
    figure dans ses paramètres, son {…}/ ou son corps hors de toute lambda est « hors » de la lambda intérieure.

    Un paramètre est signalé (`paramètre partagé`) si sa variable figure dans la TÊTE de la clause : compilée, la lambda ignore la
    valeur liée à l'appel.

    Les variables `_`. yall ne voit pas les noms : il n'y a pas d'exception pour elles. Une variable nommée `_X` est jugée comme une
    autre. La variable anonyme `_` est neuve à chaque occurrence : elle ne peut pas être partagée.

    Limites. Un paramètre dont la variable ne figure pas dans la tête mais est liée par un but du corps avant l'appel n'est pas
    signalé. Une variable déclarée par {…}/ dans une lambda et employée sans déclaration par une autre, et qui ne figure nulle part
    ailleurs dans la clause, ne l'est pas non plus (elle ne figure que dans des lambdas).

    La liste fermée : lambdas_admises.pl, à côté de ce fichier, faits admise(Fichier, Nom/Arite, Variable, Debut, Raison). Debut est le
    début du texte de la lambda (les blancs sont normalisés) : --liste le montre. Une entrée couvre UNE lambda : sans alerte, ou si
    elle en désigne plusieurs, ou en double, elle fait échouer le contrôle. Une directive a pour prédicat (:-)/1. Avec des fichiers,
    seules les entrées de ces fichiers sont examinées.

    Sortie. Code 0 : aucune alerte hors liste et aucune entrée sans objet ni ambiguë ; code 1 sinon ; code 2 : le contrôle n'a pas pu
    se faire (fichier absent, dossier sans fichier .pl, syntaxe, liste mal formée, argument inconnu).  */
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(readutil)).

% --- La ligne de commande -----------------------------------------------------------------------------------------------------

% Exécuté par la dernière directive du fichier. Quand ce fichier est le script de la ligne de commande, on contrôle puis on arrête le
% processus avant que swipl ne charge le fichier suivant. Chargé autrement (consult depuis un programme), il ne fait rien.
au_chargement(Source) :-
    current_prolog_flag(os_argv, [_Programme|Argv]),
    (   append(_, [Script|Apres], Argv), est_le_script(Script, Source)
    ->  ( selectchk('--', Apres, Args) -> true ; Args = Apres ),
        (   catch(executer(Args, Code), E, (print_message(error, E), Code = 2)) -> true
        ;   format(user_error, "controle_lambdas : échec inattendu du contrôle~n", []), Code = 2
        ),
        halt(Code)
    ;   true
    ).

est_le_script(Argument, Source) :-
    \+ sub_atom(Argument, 0, _, _, '-'),
    depuis_le_dossier_courant(Argument, [file_type(prolog), access(read), file_errors(fail)], Chemin),
    same_file(Chemin, Source).

% un chemin de la ligne de commande se lit depuis le dossier courant, et non depuis celui du fichier en cours de chargement
depuis_le_dossier_courant(Argument, Options, Chemin) :-
    working_directory(Courant, Courant),
    absolute_file_name(Argument, Chemin, [relative_to(Courant), solutions(first)|Options]).

% executer(+Args, -Code)
executer(Args, Code) :-
    set_stream(user_output, encoding(utf8)),
    set_stream(user_error, encoding(utf8)),
    source_file(executer(_, _), Source),
    file_directory_name(Source, Outil),
    directory_file_path(Outil, '../..', Racine0),
    directory_file_path(Outil, 'lambdas_admises.pl', Admises0),
    options(Args, o(false, Racine0, Admises0, []), o(Liste, Racine1, Admises, Donnes)),
    depuis_le_dossier_courant(Racine1, [file_type(directory), access(read)], Racine),
    controler(Racine, Admises, Donnes, Liste, Code).

options([], o(L, R, A, Fs0), o(L, R, A, Fs)) :- reverse(Fs0, Fs).
options(['--liste'|As], o(_, R, A, Fs), O) :- !, options(As, o(true, R, A, Fs), O).
options(['--racine', R|As], o(L, _, A, Fs), O) :- !, options(As, o(L, R, A, Fs), O).
options(['--admises', A|As], o(L, R, _, Fs), O) :- !, options(As, o(L, R, A, Fs), O).
options([X|_], _, _) :- sub_atom(X, 0, _, _, '-'), !, domain_error(argument_de_controle_lambdas, X).
options([F|As], o(L, R, A, Fs), O) :- options(As, o(L, R, A, [F|Fs]), O).

controler(Racine, Admises, Donnes, Liste, Code) :-
    (   Donnes == []
    ->  Mode = depot, fichiers_du_depot(Racine, Fichiers)
    ;   Mode = fichiers, maplist(fichier_donne(Racine), Donnes, Fs0), sort(Fs0, Fichiers)
    ),
    lire_admises(Admises, Entrees0),
    entrees_examinees(Mode, Fichiers, Entrees0, Entrees),
    maplist(alertes_du_fichier, Fichiers, ParFichier, Comptes),
    append(ParFichier, Alertes),
    sum_list(Comptes, Lambdas),
    (   Mode == depot, Lambdas =:= 0 -> throw(error(existence_error(lambdas_du_depot, Racine), _)) ; true ),
    maplist(portee(Alertes), Entrees, Portees),
    partition(admise_(Portees), Alertes, Admis, Hors),
    (   Liste == true -> maplist(ecrire_admise(Portees), Admis) ; true ),
    maplist(ecrire_alerte(Liste), Hors),
    include(en_defaut, Portees, Defauts),
    maplist(ecrire_defaut, Defauts),
    include(est_parametre, Alertes, Parametres),
    length(Fichiers, NF), length(Admis, NA), length(Hors, NH), length(Defauts, ND), length(Parametres, NP),
    format("controle_lambdas : ~d fichiers, ~d lambdas, ~d alertes admises, ~d hors liste (dont paramètres partagés, admis compris : ~d), ~d entrées sans objet ou ambiguës~n",
           [NF, Lambdas, NA, NH, NP, ND]),
    (   NH =:= 0, ND =:= 0 -> Code = 0 ; Code = 1 ).

% Les fichiers : Relatif-Absolu, Relatif étant le chemin depuis la racine (le chemin absolu hors de la racine)
fichier_donne(Racine, Donne, Relatif-Chemin) :-
    depuis_le_dossier_courant(Donne, [access(read)], Chemin),
    (   atom_concat(Racine, '/', Prefixe), atom_concat(Prefixe, Relatif, Chemin) -> true ; Relatif = Chemin ).

% sans fichier donné, chacun des trois dossiers doit exister et contenir des fichiers .pl
fichiers_du_depot(Racine, Fichiers) :-
    maplist(fichiers_sous(Racine), ['oedipamaas', 'outils', 'tests'], Listes),
    append(Listes, Fichiers).

fichiers_sous(Racine, Nom, Paires) :-
    directory_file_path(Racine, Nom, Dossier),
    (   exists_directory(Dossier) -> true ; existence_error(directory, Dossier) ),
    findall(R-Chemin,
            ( directory_member(Dossier, Chemin, [recursive(true), extensions([pl]), file_type(regular)]),
              directory_file_path(Racine, R, Chemin) ),
            Ps),
    sort(Ps, Paires),
    (   Paires == [] -> throw(error(existence_error(fichiers_pl_sous, Dossier), _)) ; true ).

% --- La liste fermée ----------------------------------------------------------------------------------------------------------

lire_admises(Fichier, Entrees) :-
    setup_call_cleanup(open(Fichier, read, S, [encoding(utf8)]), lire_entrees(S, Entrees), close(S)),
    findall(F-P-V-D, member(admise(F, P, V, D, _), Entrees), Cles),
    msort(Cles, Triees),
    (   append(_, [C, C|_], Triees) -> throw(error(permission_error(repeter, entree_admise, C), _)) ; true ).

lire_entrees(S, Entrees) :-
    read_term(S, T, [syntax_errors(error)]),
    (   T == end_of_file -> Entrees = []
    ;   subsumes_term((:- encoding(_)), T) -> lire_entrees(S, Entrees)
    ;   entree(T, E), Entrees = [E|Es], lire_entrees(S, Es)
    ).

% entree(+Terme, -Entree) : la même, le début de la lambda normalisé
entree(T, admise(F, N/A, V, Debut, R)) :-
    (   subsumes_term(admise(_, _, _, _, _), T) -> T = admise(F, P, V, Debut0, R) ; type_error(entree_admise_5, T) ),
    must_be(atom, F),
    (   subsumes_term(_/_, P) -> P = N/A ; type_error(predicate_indicator, P) ),
    must_be(callable, N), must_be(nonneg, A),
    must_be(atom, V),
    must_be(string, Debut0), must_be(string, R),
    normalize_space(string(Debut), Debut0),
    (   Debut == "" -> domain_error(debut_de_lambda, Debut0) ; true ),
    (   normalize_space(string(""), R) -> domain_error(raison_ecrite, R) ; true ).

entrees_examinees(depot, _, Es, Es).
entrees_examinees(fichiers, Fichiers, Es0, Es) :- include(d_un_fichier(Fichiers), Es0, Es).
d_un_fichier(Fichiers, admise(F, _, _, _, _)) :- memberchk(F-_, Fichiers).

% alerte(Fichier, Ligne, Pred, Variable, Genre, Depart, Texte) ; portee(Entree, Departs) : les lambdas que l'entrée désigne
portee(Alertes, E, E-Departs) :-
    findall(D, ( member(A, Alertes), designe(E, A), A = alerte(_, _, _, _, _, D, _) ), Ds),
    sort(Ds, Departs).

designe(admise(F, P, V, Debut, _), alerte(F, _, P, V, _, _, Texte)) :- sub_string(Texte, 0, _, _, Debut), !.

admise_(Portees, A) :- member(E-[_], Portees), designe(E, A), !.
en_defaut(_-Departs) :- \+ Departs = [_].
est_parametre(alerte(_, _, _, _, parametre, _, _)).

genre_ecrit(parametre, "paramètre partagé avec la clause").
genre_ecrit(non_declaree, "variable partagée non déclarée par une lambda").

ecrire_alerte(Liste, alerte(F, L, P, V, G, _, Texte)) :-
    genre_ecrit(G, Quoi),
    format("~w:~d: ~q : ~s : ~w~n", [F, L, P, Quoi, V]),
    (   Liste == true -> format("    lambda : ~s~n", [Texte]) ; true ).
ecrire_admise(Portees, A) :-
    A = alerte(F, L, P, V, G, _, Texte),
    member(E-[_], Portees), designe(E, A), !,
    E = admise(_, _, _, _, R),
    genre_ecrit(G, Quoi),
    format("~w:~d: ~q : ~s : ~w : admise : ~s~n    lambda : ~s~n", [F, L, P, Quoi, V, R, Texte]).
ecrire_defaut(admise(F, P, V, Debut, _)-Departs) :-
    (   Departs == []
    ->  format("~w: ~q : ~w : entrée de la liste sans objet (aucune alerte ne lui correspond) : ~s~n", [F, P, V, Debut])
    ;   length(Departs, N),
        format("~w: ~q : ~w : entrée de la liste ambiguë (~d lambdas commencent ainsi) : ~s~n", [F, P, V, N, Debut])
    ).

% --- La lecture d'un fichier --------------------------------------------------------------------------------------------------

% alertes_du_fichier(+Relatif-Chemin, -Alertes, -NombreDeLambdas)
alertes_du_fichier(F-Chemin, Alertes, N) :-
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

predicat((:- _), (:-)/1) :- !.
predicat((?- _), (:-)/1) :- !.
predicat((Tete :- _), PI) :- !, indicateur(Tete, 0, PI).
predicat((Tete => _), PI) :- !, ( subsumes_term((_, _), Tete) -> Tete = (H, _) ; H = Tete ), indicateur(H, 0, PI).
predicat((Tete --> _), PI) :- !, ( subsumes_term((_, _), Tete) -> Tete = (H, _) ; H = Tete ), indicateur(H, 2, PI).
predicat(Tete, PI) :- indicateur(Tete, 0, PI).

indicateur(M:Tete, Plus, M:PI) :- !, indicateur(Tete, Plus, PI).
indicateur(Tete, Plus, Nom/Arite) :- functor(Tete, Nom, A), Arite is A + Plus.

% --- Les lambdas d'une clause -------------------------------------------------------------------------------------------------

% Les variables de la clause sont liées à '$lv'(I) : deux occurrences d'une variable sont alors deux termes égaux.
alertes_de_la_clause(T, Pos, Noms, Texte-F, Alertes, N) :-
    copy_term(T-Noms, T1-Noms1),
    numbervars(T1, 0, _, [functor_name('$lv'), attvar(skip)]),
    examiner_tous([T1-Pos], Dehors0, [], Lambdas, []),
    (   Lambdas == []
    ->  Alertes = [], N = 0
    ;   predicat(T1, PI),
        sort(Dehors0, Dehors),
        variables_de_la_tete(T1, Tete),
        juger(Lambdas, Dehors, Tete, Fautes, [], 0, N),
        maplist(alerte(F, Texte, PI, Noms1), Fautes, Alertes)
    ).

alerte(F, Texte, PI, Noms, faute(Depart, Fin, V, Genre), alerte(F, Ligne, PI, Nom, Genre, Depart, Lambda)) :-
    member(Nom = W, Noms), W == V, !,
    sub_string(Texte, 0, Depart, _, Avant),
    split_string(Avant, "\n", "", Morceaux),
    length(Morceaux, Ligne),
    Longueur is Fin - Depart,
    sub_string(Texte, Depart, Longueur, _, Brut),
    normalize_space(string(Lambda), Brut).

% les variables de la tête, hors de ses lambdas (aucune pour une directive)
variables_de_la_tete(Clause, Vs) :-
    (   tete(Clause, Tete) -> examiner_tous([Tete-sans_position], Vs0, [], _, []), sort(Vs0, Vs) ; Vs = [] ).

tete(Clause, _) :- subsumes_term((:- _), Clause), !, fail.
tete(Clause, _) :- subsumes_term((?- _), Clause), !, fail.
tete((Tete0 :- _), Tete) :- !, Tete = Tete0.
tete((Tete0 => _), Tete) :- !, Tete = Tete0.
tete((Tete0 --> _), Tete) :- !, Tete = Tete0.
tete(Tete, Tete).

% juger(+Lambdas, +Dehors, +Tete, -Fautes, ?Suite, +N0, -N) : Dehors : les variables qui figurent, hors de toute lambda, dans la clause
% ou dans les lambdas englobantes ; Tete : celles de la tête
juger([], _, _, Fautes, Fautes, N, N).
juger([l(Pos, Libres, Abstraits, Parties)|Ls], Dehors, Tete, Fautes, Suite, N0, N) :-
    examiner_tous(Parties, Directes0, [], Internes, []),
    term_variables_lv(Parties, Dedans),
    term_variables_lv(Libres-Abstraits, Declarees),
    ord_subtract(Dedans, Declarees, Candidates),
    ord_intersection(Candidates, Dehors, Partagees),
    parametres_de(Parties, Parametres),
    ord_subtract(Parametres, Tete, ParametresAdmis),              % un paramètre absent de la tête n'est pas signalé
    ord_subtract(Partagees, ParametresAdmis, Retenues),
    arg(1, Pos, Depart), arg(2, Pos, Fin),
    foldl(faute(Depart, Fin, Parametres), Retenues, Fautes, Fautes1),
    sort(Directes0, Directes), ord_union(Dehors, Directes, Dehors1),
    N1 is N0 + 1,
    juger(Internes, Dehors1, Tete, Fautes1, Fautes2, N1, N2),
    juger(Ls, Dehors, Tete, Fautes2, Suite, N2, N).

faute(Depart, Fin, Parametres, V, [faute(Depart, Fin, V, Genre)|Fs], Fs) :-
    (   ord_memberchk(V, Parametres) -> Genre = parametre ; Genre = non_declaree ).

% les variables de la liste des paramètres d'une lambda >> (aucune pour la forme Libres/Corps, dont la première partie est {…})
parametres_de([Params-_, _], Vs) :-
    (   libres(Params) -> Vs = []
    ;   ( Params = _/Liste -> true ; Liste = Params ), term_variables_lv(Liste, Vs)
    ).

% les variables ('$lv'(I)) d'un terme, en ensemble ordonné ; les positions jointes aux parties n'en contiennent pas
term_variables_lv(T, Vs) :- findall(V, ( sous(T, V), subsumes_term('$lv'(_), V) ), Vs0), sort(Vs0, Vs).

sous(T, T).
sous(T, S) :- compound(T), T \= '$lv'(_), compound_name_arguments(T, _, As), member(A, As), sous(A, S).

% examiner_tous(+Termes_Positions, -Directes, ?SuiteD, -Lambdas, ?SuiteL) : les variables qui figurent hors de toute lambda, et les
% lambdas les plus extérieures. Les arguments d'application d'une lambda sont hors d'elle.
examiner_tous([], D, D, L, L).
examiner_tous([T-P|Ts], D0, D, L0, L) :-
    examiner(T, P, D0, D1, L0, L1),
    examiner_tous(Ts, D1, D, L1, L).

examiner(T, parentheses_term_position(_, _, Pos), D0, D, L0, L) :- !, examiner(T, Pos, D0, D, L0, L).
examiner(T, _, [T|D], D, L, L) :- subsumes_term('$lv'(_), T), !.
examiner(T, _, D, D, L, L) :- \+ compound(T), !.
examiner(T, Pos, D0, D, L0, L) :-
    compound_name_arguments(T, Nom, Args),
    positions_des_arguments(Pos, Args, Positions),
    pairs_keys_values(Paires, Args, Positions),
    (   lambda(Nom, Paires, Libres, Abstraits, Parties, Application)
    ->  L0 = [l(Pos, Libres, Abstraits, Parties)|L1],
        examiner_tous(Application, D0, D, L1, L)
    ;   examiner_tous(Paires, D0, D, L0, L)
    ).

% lambda(+Nom, +Arguments_Positions, -Libres, -Abstraits, -Parties, -Application)
lambda('>>', [Params-PP, Corps-PC|Application], Libres, Abstraits, [Params-PP, Corps-PC], Application) :-
    parametres(Params, Libres),
    callable(Corps),
    abstraits(Corps, Abstraits).
lambda(/, [Libres-PL, Corps-PC|Application], Libres, Abstraits, [Libres-PL, Corps-PC], Application) :-
    libres(Libres),
    callable(Corps), \+ is_list(Corps),
    abstraits(Corps, Abstraits).

% Le parcours suit le TERME (aucune lambda ne peut lui échapper) ; la position ne sert qu'au numéro de ligne et au texte cité. Une forme de position sans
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

% parametres(+Params, -Libres) : Params est la liste des paramètres d'une lambda, ou Libres/Liste
parametres(Params, Libres) :-
    Params \= '$lv'(_),
    (   Params = F/Liste
    ->  is_list(Liste), ( libres(F) -> Libres = F ; Libres = [] )
    ;   is_list(Params), Libres = []
    ).

libres(F) :- F \= '$lv'(_), ( F = {_} -> true ; F == {} ).

% abstraits(+Corps, -Termes) : les paramètres des abstractions \X^ du corps (library(lambda))
abstraits(Corps, Termes) :-
    findall(X,
            ( sous(Corps, S), compound(S), compound_name_arguments(S, \, [A|_]), abstraction(A, X) ),
            Termes).

abstraction(A, X) :- A \= '$lv'(_), A = Y^R, ( X = Y ; abstraction(R, X) ).

:- prolog_load_context(source, Source), au_chargement(Source).
