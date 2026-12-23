/*  Le début d'un texte lu seul (docs/REPRODUCTIBILITE_LECTURE.md, § 8 ; udpipe:relire_debuts/5).

    Avec --immediate, chaque texte est lu à part, et le segmenteur d'UDPipe 1 repart d'un état vide à son premier
    caractère. Là (et seulement là), il coupe une abréviation (« St. Adrian » lu « St » « . » « Adrian ») et colle un
    guillemet ouvrant au mot qui suit (« 'Anna selbdritt' » lu « 'Anna »). Constaté sur les libellés d'Iconclass (base de
    main a22866fa : 645 libellés anglais distincts commencent par une abréviation coupée, 260 par un guillemet collé) :
    « St. Joseph of Arimathaea » donnait les noms JOSEPH et ARIMATHAEA, les noms à apostrophe initiale passaient de 12 à
    65. Un tel texte est relu précédé d'une phrase « . », et la relecture est retenue si ce point est seul dans sa phrase.

    Textes : des libellés anglais d'Iconclass (« St. Adrian as plague-patron » : 11H(ADRIAN)11 ; « 'Anna selbdritt'
    with Joseph present » : 73A2221 ; « L. Junius Brutus » : 98B(BRUTUS, L.J.)2) et des phrases écrites pour ce test. Aucune notice de musée.

    Demande OEDIPAMAAS_UDPIPE et OEDIPAMAAS_MODELES ; sinon le groupe est sauté, avec un message, sauf sous
    OEDIPAMAAS_CI_CHAINE=1 (le job de la chaîne complète), où un prérequis absent est un échec. */
:- use_module('../../oedipamaas/socle/udpipe').
:- use_module(library(plunit)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- encoding(utf8).

formes(Phrases, Fs) :- findall(F, ( member(phrase(Ms), Phrases), member(mot(_, F, _, _, _, _, _, _, _), Ms) ), Fs).
positions(Phrases, Ps) :- findall(F-D-E, ( member(phrase(Ms), Phrases), member(mot(_, F, _, _, _, _, _, D, E), Ms) ), Ps).

seul(T, L, Ps) :- udpipe:analyser_lot([T], L, [Ps]).

udpipe_present :- getenv('OEDIPAMAAS_UDPIPE', U), U \== '', getenv('OEDIPAMAAS_MODELES', M), exists_directory(M).
condition_debut :-
    (   udpipe_present -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_debut_de_texte : SAUTÉ (OEDIPAMAAS_UDPIPE ou OEDIPAMAAS_MODELES absent)~n", []), fail
    ).

textes([ "St. Adrian as plague-patron", "St. Joseph of Arimathaea", "'Anna selbdritt' with Joseph present",
         "the Jewish councillor Joseph of Arimathaea;", "personal devotion of St. Joseph of Arimathaea", "Mt. Sinai", "L. Junius Brutus" ]).

:- begin_tests(debut_de_texte, [condition(condition_debut)]).

% l'abréviation de tête reste un seul mot, comme au milieu d'un texte, et le nom qui la suit est un nom propre
test(abreviation_de_tete) :-
    seul("St. Adrian as plague-patron", en, Ps), formes(Ps, [F1, F2|_]),
    assertion(F1 == 'St.'), assertion(F2 == 'Adrian'),
    Ps = [phrase([_, mot(_, _, _, C2, _, _, _, _, _)|_])|_], assertion(C2 == 'PROPN'),
    seul("St. Joseph of Arimathaea", en, Pj), formes(Pj, Fj), assertion(Fj == ['St.', 'Joseph', of, 'Arimathaea']).

% l'abréviation de tête que le segmenteur isole dans une phrase à part (« L » « . », puis « Junius Brutus ») : une seule
% phrase, « L. » un seul mot (libellé de 98B(BRUTUS, L.J.)2)
test(abreviation_phrase_a_part) :-
    seul("L. Junius Brutus", en, Ps), formes(Ps, Fs),
    assertion(Fs == ['L.', 'Junius', 'Brutus']), assertion(length(Ps, 1)).

% le guillemet ouvrant est un mot à part
test(guillemet_de_tete) :-
    seul("'Anna selbdritt' with Joseph present", en, Ps), formes(Ps, [F1, F2|_]),
    assertion(F1 == '\''), assertion(F2 == 'Anna').

% les positions sont celles du texte d'origine (la phrase « . » ajoutée n'en laisse aucune trace)
test(positions_du_texte) :-
    T = "St. Adrian as plague-patron", seul(T, en, Ps), positions(Ps, Pos),
    assertion(Pos = ['St.'-0-3, 'Adrian'-4-10|_]),
    forall(member(F-D-E, Pos), ( L is E - D, sub_atom(T, D, L, _, S), assertion(S == F) )).

% un texte sans début défectueux n'est pas relu : sa lecture est celle d'UDPipe seul (comparée à la même phrase au
% milieu d'un texte, où l'abréviation n'est pas en tête)
test(milieu_inchange) :-
    seul("personal devotion of St. Joseph of Arimathaea", en, Ps), formes(Ps, Fs),
    assertion(Fs == [personal, devotion, of, 'St.', 'Joseph', of, 'Arimathaea']).

% la correction garde la propriété du lot : chaque texte est lu comme seul, dans le lot et dans le lot retourné
test(lot_indifferent) :-
    textes(Ts), reverse(Ts, Rs),
    udpipe:analyser_lot(Ts, en, Ls), udpipe:analyser_lot(Rs, en, Lr), reverse(Lr, Lr1),
    assertion(Ls == Lr1),
    findall(T, ( nth1(I, Ts, T), nth1(I, Ls, PsLot), seul(T, en, PsSeul), PsLot \== PsSeul ), Ecarts),
    assertion(Ecarts == []).

% deux lectures du même lot sont identiques
test(deux_lectures) :-
    textes(Ts), udpipe:analyser_lot(Ts, en, L1), udpipe:analyser_lot(Ts, en, L2), assertion(L1 == L2).

:- end_tests(debut_de_texte).
