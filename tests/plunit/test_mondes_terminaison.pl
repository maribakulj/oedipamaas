/*  Régression : une analyse dont les têtes forment un cycle est refusée à l'entrée du lecteur (interpretation:jetons/2) ; la v2 de l'ancrage
    (oedipamaas/socle/mondes.pl) garde, en défense en profondeur, sa propre garde de terminaison.

    Contre-exemple de la contre-revue de l'amendement 4 bis (R2-en) : « We see a portrait and, according to Ovid, a lion. », dont l'analyse écrite à la
    main a deux cycles de têtes (le déterminant « a » est sa propre tête ; « according » et « to » se désignent l'un l'autre). Sous ancrage(requis) avec
    variante_ancrage(v2), la remontée du monde (monde_nominal/4, monde_proposition/4, sous_arbre/4) ne s'arrêtait pas (récursion terminale : ni mémoire
    ni point d'interruption, et le processus ignorait SIGTERM). Contre-exemple de la revue : « The engraving after Rubens shows a lion », où la tête
    d'« engraving » est « engraving » : sous [ancrage(requis)] seul (v1), portee_jeton/3 bouclait de même.

    Attendu : sous toute option (v1, v2, par construction, sans option), un échec explicite, error(arbre_de_dependances_cyclique(S, I), context(_, Raison)),
    en moins de 5 s, au contexte clos (sans variable) ; une tête qui désigne un jeton absent n'est pas un cycle (la sortie ne change pas) ; une analyse bien formée, y compris à
    plusieurs racines (tête 0, une forêt), donne un résultat, une seule fois ; les gardes de mondes.pl, appelées directement, lèvent leur propre erreur.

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

% le même contrôle d'entrée sous les lectures qui ne passent pas par mondes.pl (v1, par construction, sans option) : la même erreur, plus de lecture
test(cycles_sous_v1_requis, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    mots_de_ovid(11, 8, 7, Ws), lire([ancrage(requis), recit_rapporte(true)], notice, Ws, _).
test(cycles_par_construction, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    mots_de_ovid(11, 8, 7, Ws), lire([ancrage(par_construction), recit_rapporte(true)], notice, Ws, _).
test(cycles_sans_option, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    mots_de_ovid(11, 8, 7, Ws), lire([], description, Ws, _).

% le contre-exemple de la revue : la tête d'« engraving » est « engraving » ; sous [ancrage(requis)] seul, portee_jeton/3 bouclait
texte_graveur('The engraving after Rubens shows a lion').
mots_du_graveur(TEng, Ws) :-
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 7, det), w(engraving, engraving, 'NOUN', [], TEng, nsubj), w(after, after, 'ADP', [], 4, case),
          w('Rubens', 'Rubens', 'PROPN', [], 2, nmod), w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 7, det),
          w(lion, lion, 'NOUN', [], 5, obj)].
lire_graveur(Options, Genre, TEng, Fs) :-
    texte_graveur(Texte), mots_du_graveur(TEng, Ws), phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    call_with_time_limit(5, once(interpretation:interpreter(Texte, en, Genre, 0, [P], Fs, Options))).

test(graveur_v1_requis_seul, throws(error(arbre_de_dependances_cyclique(1, 2), context(interpretation:jetons/2, 'cycle de têtes')))) :-
    lire_graveur([ancrage(requis)], description, 2, _).
test(graveur_v2, throws(error(arbre_de_dependances_cyclique(_, _), _))) :-
    lire_graveur([ancrage(requis), variante_ancrage(v2)], description, 2, _).
test(graveur_corrige_v1_requis_seul) :-          % la tête d'« engraving » sur « shows » : un résultat
    lire_graveur([ancrage(requis)], description, 5, Fs), memberchk(portee(_, _), Fs).

% une tête qui désigne un jeton absent (« engraving » sous la tête 42) n'est pas un cycle : la remontée s'arrête, un résultat, aucune erreur (une analyse
% acyclique garde sa sortie ; test_analyse_corrigee.pl en écrit une à la main : « , » sous la tête 9 d'une phrase de 8 jetons)
test(tete_absente_pas_un_cycle) :-
    lire_graveur([ancrage(requis)], description, 42, Fs), memberchk(portee(_, _), Fs).
test(tete_absente_v2_pas_un_cycle) :-
    lire_graveur([ancrage(requis), variante_ancrage(v2)], description, 42, Fs), memberchk(portee(_, _), Fs).

% le contexte d'erreur est clos, et la même erreur sort à chaque exécution
test(contexte_clos_et_stable) :-
    mots_de_ovid(11, 8, 7, Ws), v2_requis(Os),
    findall(E, catch(lire(Os, description, Ws, _), E, true), [E1]),
    findall(E, catch(lire(Os, description, Ws, _), E, true), [E2]),
    E1 = error(arbre_de_dependances_cyclique(_, _), context(interpretation:jetons/2, _)),
    ground(E1), E1 == E2.

% plusieurs racines (tête 0) : une forêt, pas un cycle ; aucune erreur, un résultat
test(plusieurs_racines) :-
    Texte = 'The engraving shows a lion',
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(engraving, engraving, 'NOUN', [], 0, root), w(shows, show, 'VERB', [], 0, root),
          w(a, a, 'DET', ['Definite'='Ind'], 5, det), w(lion, lion, 'NOUN', [], 3, obj)],
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE'),
    call_with_time_limit(5, once(interpretation:interpreter(Texte, en, description, 0, [P], Fs, [ancrage(requis)]))),
    memberchk(portee(_, _), Fs).

% défense en profondeur : les gardes de mondes.pl, appelées directement sur un graphe de têtes à cycle, lèvent leur propre erreur, au contexte clos
test(garde_de_mondes_directe, throws(error(arbre_de_dependances_cyclique(1, 1), context(mondes:visite/4, 'arbre de dépendances cyclique')))) :-
    T = t(1, 1, lion, lion, 'NOUN', [], 1, nmod, 0, 4),
    call_with_time_limit(5, once(mondes:monde_nominal([T], T, _))).

:- end_tests(mondes_terminaison).
