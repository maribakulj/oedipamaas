:- encoding(utf8).
/*  Un faux UDPipe pour les tests des outils SEL : aucune donnée réelle, aucun modèle. Il lit les arguments de la commande
    d'UDPipe 1 employés par les outils (« --tokenize --tokenizer=ranges|presegmented --tag [--parse] MODELE ENTREE ») et
    écrit du CoNLL-U sur la sortie standard. Le « modèle » est une table de termes Prolog écrite par le test :

        mot(Forme, Lemme, Upos).                     le lexique ; une forme absente : lemme = la forme en minuscules, NOUN
        phrase([t(Forme, Lemme, Upos, Tete, Relation, Traits), ...]).
                                                     une phrase entière, reconnue à la suite de ses formes (Traits : chaîne
                                                     CoNLL-U, « _ » sans trait)

    Les jetons sont séparés par des blancs ; la ponctuation finale est détachée. Une phrase finit à « . » (tokenizer=ranges)
    ou à la fin de ligne (presegmented). Les positions (TokenRange) sont en caractères depuis le début de l'entrée.  */
:- initialization(main, main).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(readutil)).

main(Argv) :-
    set_stream(user_output, encoding(utf8)),
    append(_, [Modele, Entree], Argv), !,
    setup_call_cleanup(open(Modele, read, M, [encoding(utf8)]), lire_termes(M, Table), close(M)),
    setup_call_cleanup(open(Entree, read, S, [encoding(utf8)]), read_string(S, _, Texte), close(S)),
    string_codes(Texte, Codes),
    jetons(Codes, 0, Jetons),
    ( memberchk('--tokenizer=presegmented', Argv) -> Mode = lignes ; Mode = points ),
    phrases(Jetons, Mode, [], Phrases),
    maplist(ecrire_phrase(Table), Phrases).

lire_termes(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_termes(S, R) ).

% j(Forme, Debut, Fin) ; fin_de_ligne
jetons([], _, []).
jetons([0'\n|Cs], P, [fin_de_ligne|Js]) :- !, P1 is P + 1, jetons(Cs, P1, Js).
jetons([C|Cs], P, Js) :- code_type(C, space), !, P1 is P + 1, jetons(Cs, P1, Js).
jetons(Cs, P, Js) :-
    mot_brut(Cs, Mot, Reste),
    length(Mot, N), F is P + N,
    detacher(Mot, P, F, Js, Suite),
    jetons(Reste, F, Suite).

mot_brut([C|Cs], [C|M], R) :- \+ code_type(C, space), !, mot_brut(Cs, M, R).
mot_brut(R, [], R).

detacher(Mot, P, F, [j(Forme, P, F1), j(Ponct, F1, F)|S], S) :-
    append(Debut, [C], Mot), Debut \== [], memberchk(C, [0'., 0',, 0';, 0':, 0'!, 0'?]), !,
    F1 is F - 1, atom_codes(Forme, Debut), atom_codes(Ponct, [C]).
detacher(Mot, P, F, [j(Forme, P, F)|S], S) :- atom_codes(Forme, Mot).

phrases([], _, Acc, Ps) :- clore(Acc, [], Ps).
phrases([fin_de_ligne|Js], Mode, Acc, Ps) :- !,
    ( Mode == lignes -> clore(Acc, Ps1, Ps), phrases(Js, Mode, [], Ps1) ; phrases(Js, Mode, Acc, Ps) ).
phrases([J|Js], Mode, Acc, Ps) :-
    J = j(F, _, _),
    (   Mode == points, memberchk(F, ['.', '!', '?'])
    ->  clore([J|Acc], Ps1, Ps), phrases(Js, Mode, [], Ps1)
    ;   phrases(Js, Mode, [J|Acc], Ps) ).
clore([], Ps, Ps) :- !.
clore(Acc, Reste, [P|Reste]) :- reverse(Acc, P).

ecrire_phrase(Table, Jetons) :-
    maplist([j(F, _, _), F]>>true, Jetons, Formes),
    (   member(phrase(Ts), Table), maplist([t(F, _, _, _, _, _), F]>>true, Ts, Formes)
    ->  true
    ;   maplist(jeton_du_lexique(Table), Formes, Ts0), attacher(Ts0, 1, Ts) ),
    foldl(ecrire_jeton, Jetons, Ts, 1, _),
    nl.

jeton_du_lexique(Table, F, t(F, L, U, _, _, "_")) :-
    (   memberchk(mot(F, L, U), Table) -> true
    ;   memberchk(F, ['.', ',', ';', ':', '!', '?']) -> L = F, U = 'PUNCT'
    ;   downcase_atom(F, L), U = 'NOUN' ).

attacher([], _, []).
attacher([t(F, L, U, H, R, T)|Ts], I, [t(F, L, U, H, R, T)|Us]) :-
    ( I =:= 1 -> H = 0, R = root ; H = 1, R = dep ),
    I1 is I + 1, attacher(Ts, I1, Us).

ecrire_jeton(j(_, D, F), t(Forme, Lemme, Upos, Tete, Rel, Traits), I, I1) :-
    format("~d\t~w\t~w\t~w\t_\t~w\t~w\t~w\t_\tTokenRange=~d:~d~n", [I, Forme, Lemme, Upos, Traits, Tete, Rel, D, F]),
    I1 is I + 1.
