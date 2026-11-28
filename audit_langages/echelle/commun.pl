:- encoding(utf8).
% commun.pl -- utilitaires partagés des mesures d'échelle (SWI-Prolog 11).
% Mesure uniquement : aucun composant du dépôt n'est touché.
%
% Contenu :
%   - compteur de messages d'erreur/avertissement (message_hook), jamais silencieux ;
%   - lecture de la mémoire du processus (/proc/self/status) ;
%   - ouverture d'une source en flux (bzcat, unzip -p) avec contrôle du code de sortie ;
%   - écriture canonique d'un enregistrement retenu (comparable entre modes et avec Python).

:- module(commun,
          [ incr/1, incr/2, valeur/2,
            res/2,
            memoire_ko/2,
            rapporter_messages/0,
            ouvrir_source/3,
            fermer_source/1,
            ouvrir_sortie/1,
            fermer_sortie/0,
            emet/4,
            forme/2,
            chrono_debut/1,
            chrono_fin/2,
            exiger_non_vide/2,
            lang_fr_en/1
          ]).

:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(error)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(option)).

:- dynamic nb_msg/3, ex_msg/3.
:- multifile user:message_hook/3.
:- dynamic   user:message_hook/3.

% ---------------------------------------------------------------- messages
% Tout message de gravité error ou warning est compté par type et conservé
% (les 8 premiers exemples par type) ; le hook échoue ensuite, donc le message
% est quand même imprimé sur stderr : rien n'est avalé.

user:message_hook(Term, Kind, Lines) :-
    memberchk(Kind, [error, warning]),
    commun:compter_message(Term, Kind, Lines),
    fail.

type_message(error(Formal, _), T) :- !, type_formel(Formal, T).
type_message(Term, T) :- callable(Term), !, functor(Term, N, A), T = N/A.
type_message(_, autre).

type_formel(syntax_error(S), T) :- !, ( callable(S) -> functor(S, N, _) ; N = S ), T = syntax_error(N).
type_formel(F, T) :- callable(F), !, functor(F, N, A), T = N/A.
type_formel(_, autre).

compter_message(Term, Kind, Lines) :-
    type_message(Term, T),
    (   retract(nb_msg(Kind, T, N0)) -> N is N0+1 ; N = 1 ),
    assertz(nb_msg(Kind, T, N)),
    (   aggregate_all(count, ex_msg(Kind, T, _), C), C < 8
    ->  catch(with_output_to(string(S0),
                             print_message_lines(current_output, '', Lines)),
              _, S0 = "(message illisible)"),
        string_length(S0, L),
        ( L > 400 -> sub_string(S0, 0, 400, _, S) ; S = S0 ),
        assertz(ex_msg(Kind, T, S))
    ;   true
    ).

rapporter_messages :-
    findall(K-T-N, nb_msg(K, T, N), L),
    (   L == []
    ->  res(messages_erreur_ou_avertissement, 0)
    ;   forall(member(K-T-N, L),
               format("RES\tmessage\t~w ~q\t~w~n", [K, T, N])),
        forall(ex_msg(K, T, S),
               ( split_string(S, "\n", "", [P|_]),
                 format("RES\texemple_message\t~w ~q\t~w~n", [K, T, P]) ))
    ),
    aggregate_all(sum(N), nb_msg(_, _, N), Tot),
    res(messages_total, Tot).

% ---------------------------------------------------------------- compteurs

cle(K, A) :- ( atom(K) -> A = K ; term_to_atom(K, A) ).

incr(K) :- incr(K, 1).
incr(K0, D) :-
    cle(K0, K),
    (   nb_current(K, V) -> true ; V = 0 ),
    V1 is V+D,
    nb_setval(K, V1).

valeur(K0, V) :- cle(K0, K), ( nb_current(K, V0) -> V = V0 ; V = 0 ).

res(K, V) :- format("RES\t~w\t~w~n", [K, V]), flush_output.

% ---------------------------------------------------------------- mémoire

%% memoire_ko(-PicKo, -CourantKo)  : VmHWM et VmRSS du processus (Ko)
memoire_ko(Pic, Cour) :-
    read_file_to_string('/proc/self/status', S, []),
    split_string(S, "\n", "", Lines),
    champ(Lines, "VmHWM:", Pic),
    champ(Lines, "VmRSS:", Cour).

champ(Lines, Pref, V) :-
    member(L, Lines), string_concat(Pref, Rest, L), !,
    split_string(Rest, " ", " \t", Parts),
    exclude(==(""), Parts, [N|_]),
    number_string(V, N).

chrono_debut(t(W, C)) :- get_time(W), statistics(cputime, C).
chrono_fin(t(W0, C0), t(W, C)) :-
    get_time(W1), statistics(cputime, C1),
    W is W1-W0, C is C1-C0.

% ---------------------------------------------------------------- sources

%% ouvrir_source(+Spec, -Stream, -Ferm)
%  Spec = bz2(Fichier) | zip(Archive, Membre) | fichier(Fichier)
ouvrir_source(Spec, Stream, ferm(Stream, Pid, Spec)) :-
    commande(Spec, Exe, Args),
    must_be(atom, Exe), must_be(list(atomic), Args),
    process_create(path(Exe), Args,
                   [ stdout(pipe(Stream, [encoding(utf8)])),
                     stderr(std), process(Pid) ]).

commande(bz2(F), bzcat, [F]) :- exists_file(F), !.
commande(zip(Z, M), unzip, ['-p', Z, M]) :- exists_file(Z), !.
commande(fichier(F), cat, [F]) :- exists_file(F), !.
commande(Spec, _, _) :- existence_error(source, Spec).

%% fermer_source(+Ferm) : ferme le flux et exige un code de sortie 0
fermer_source(ferm(Stream, Pid, Spec)) :-
    close(Stream),
    process_wait(Pid, Status),
    (   Status == exit(0) -> true
    ;   throw(error(source_terminee_en_erreur(Spec, Status), _))
    ).

% ---------------------------------------------------------------- sortie

ouvrir_sortie(Fichier) :-
    must_be(atom, Fichier),
    open(Fichier, write, S, [encoding(utf8)]),
    nb_setval(sortie, S).
fermer_sortie :-
    nb_getval(sortie, S), close(S).

%% emet(+Kind, +S, +P, +O) : écrit un enregistrement retenu
emet(Kind, S, P, O) :-
    nb_getval(sortie, Out),
    forme(S, FS), forme(P, FP), forme(O, FO),
    format(Out, "~w\t~w\t~w\t~w~n", [Kind, FS, FP, FO]),
    incr(retenus), incr(retenus_kind(Kind)).

%% forme(+Terme, -Atom) : forme canonique N-Triples (échappements \\ \" \n \r \t)
forme(literal(lang(L, V)), F) :- !, echappe(V, E), format(atom(F), '"~w"@~w', [E, L]).
forme(literal(type(T, V)), F) :- !, echappe(V, E), format(atom(F), '"~w"^^<~w>', [E, T]).
forme(literal(V), F) :- !, echappe(V, E), format(atom(F), '"~w"', [E]).
forme(node(N), F) :- !, format(atom(F), '_:~w', [N]).
forme(A, F) :- atom(A), sub_atom(A, 0, _, _, '_:'), !, F = A.
forme(A, F) :- atom(A), !, format(atom(F), '<~w>', [A]).
forme(X, _) :- type_error(terme_rdf, X).

echappe(V, E) :-
    format(string(S), '~w', [V]),
    string_codes(S, Cs),
    phrase(esc_codes(Cs), Out),
    string_codes(E, Out).

esc_codes([]) --> [].
esc_codes([C|T]) --> esc_code(C), esc_codes(T).
esc_code(0'\\) --> !, "\\\\".
esc_code(0'")  --> !, "\\\"".
esc_code(0'\n) --> !, "\\n".
esc_code(0'\r) --> !, "\\r".
esc_code(0'\t) --> !, "\\t".
esc_code(C) --> [C].

% ---------------------------------------------------------------- divers

exiger_non_vide(Nom, N) :-
    (   N > 0 -> true
    ;   throw(error(ensemble_attendu_vide(Nom), _))
    ).

%% lang_fr_en(+Tag) : étiquette de langue fr, en, ou fr-*, en-*
lang_fr_en(Tag) :-
    atom(Tag),
    (   memberchk(Tag, [fr, en]) -> true
    ;   sub_atom(Tag, 0, _, _, 'fr-') -> true
    ;   sub_atom(Tag, 0, _, _, 'en-')
    ).
