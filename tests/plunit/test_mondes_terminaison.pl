/*  Régression : la v2 de l'ancrage (oedipamaas/socle/mondes.pl) termine sur un graphe de têtes à cycle.

    Contre-exemple de la contre-revue de l'amendement 4 bis (R2-en) : « We see a portrait and, according to Ovid, a lion. », dont l'analyse écrite à la
    main a deux cycles de têtes (le déterminant « a » est sa propre tête ; « according » et « to » se désignent l'un l'autre). Sous ancrage(requis) avec
    variante_ancrage(v2), la remontée du monde (monde_nominal/4, monde_proposition/4, sous_arbre/4) ne s'arrêtait pas (récursion terminale : ni mémoire
    ni point d'interruption, et le processus ignorait SIGTERM).

    Attendu : un échec explicite, error(arbre_de_dependances_cyclique(S, I), _), en moins de 5 s ; les lectures qui ne passent pas par mondes.pl (v1,
    ancrage par construction, sans option) sont inchangées et terminent ; une analyse bien formée donne un résultat, une seule fois.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl -g "run_tests,halt(0)" -t "halt(1)" test_mondes_terminaison.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/marqueurs_recit').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(time)).
:- encoding(utf8).

:- set_test_options([output(always)]).

phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

texte('We see a portrait and, according to Ovid, a lion.').

% Les têtes de « a » (11), de « according » (7) et de « to » (8) sont les paramètres : T11, TAcc, TTo.
mots_de_ovid(T11, TAcc, TTo, Ws) :-
    Fin = ['Mood'='Ind', 'Tense'='Pres', 'VerbForm'='Fin'],
    Ws = [w('We', we, 'PRON', [], 2, nsubj), w(see, see, 'VERB', Fin, 0, root), w(a, a, 'DET', [], 4, det), w(portrait, portrait, 'NOUN', [], 2, obj),
          w(and, and, 'CCONJ', [], T11, cc), w(',', ',', 'PUNCT', [], 7, punct), w(according, accord, 'VERB', [], TAcc, case),
          w(to, to, 'ADP', [], TTo, fixed), w('Ovid', 'Ovid', 'PROPN', [], T11, obl), w(',', ',', 'PUNCT', [], 8, punct),
          w(a, a, 'DET', [], T11, det), w(lion, lion, 'NOUN', [], 4, conj), w('.', '.', 'PUNCT', [], 2, punct)].

% la lecture sous des options, avec une borne de 5 s (une régression ne doit pas suspendre la suite)
lire(Options, Genre, Ws, Fs) :-
    texte(Texte), phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    call_with_time_limit(5, once(interpretation:interpreter(Texte, en, Genre, 0, [P], Fs, Options))).

v2_requis([ancrage(requis), variante_ancrage(v2)]).
v2_recit([ancrage(requis), variante_ancrage(v2), recit_rapporte(true)]).

:- begin_tests(mondes_terminaison).

% les deux cycles de R2-en
test(r2en_deux_cycles_v2_description, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    v2_requis(Os), mots_de_ovid(11, 8, 7, Ws), lire(Os, description, Ws, _).
test(r2en_deux_cycles_v2_notice_recit, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    v2_recit(Os), mots_de_ovid(11, 8, 7, Ws), lire(Os, notice, Ws, _).
% chaque cycle seul
test(auto_boucle_seule, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    v2_requis(Os), mots_de_ovid(11, 12, 7, Ws), lire(Os, description, Ws, _).     % « a » est sa propre tête
test(deux_jetons_qui_se_designent, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    v2_requis(Os), mots_de_ovid(12, 8, 7, Ws), lire(Os, description, Ws, _).

% une analyse bien formée (les têtes de « a », « and », « Ovid » et « according » sur « lion », 12) : un résultat, aucune erreur
test(analyse_bien_formee_v2) :-
    v2_requis(Os), mots_de_ovid(12, 12, 7, Ws), lire(Os, description, Ws, Fs), memberchk(portee(_, _), Fs).

% les lectures qui ne passent pas par mondes.pl ne changent pas : elles terminent, sur la même entrée à cycles
test(cycles_sous_v1_requis) :-
    mots_de_ovid(11, 8, 7, Ws), lire([ancrage(requis), recit_rapporte(true)], notice, Ws, Fs), memberchk(portee(_, _), Fs).
test(cycles_par_construction) :-
    mots_de_ovid(11, 8, 7, Ws), lire([ancrage(par_construction), recit_rapporte(true)], notice, Ws, Fs), memberchk(portee(_, _), Fs).
test(cycles_sans_option) :-
    mots_de_ovid(11, 8, 7, Ws), lire([], description, Ws, Fs), memberchk(portee(_, _), Fs).

:- end_tests(mondes_terminaison).
