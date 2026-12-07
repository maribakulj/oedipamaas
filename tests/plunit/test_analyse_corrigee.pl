/*  Tests de la correction de l'analyse (analyse_corrigee.pl) : F1, un gérondif étiqueté nom (« hermit reading »), et S2, un
    lemme de verbe qui n'est pas un lemme verbal (« spinn »). Ils suivent la spécification de la tâche (étude de la compilation
    des définitions, § 2.3 et § 4) et le plan de la règle ; aucune donnée : un petit lexique écrit ici (wordnet:s/6, lexfile/2,
    exc/3) remplace WordNet, comme dans test_compilateur.pl. Les analyses sont celles de Stanza (mesure des définitions des
    bancs : mot(Id, Forme, Lemme, Categorie, Traits, Tete, Relation, Debut, Fin)).

    Les cas positifs : les défauts nommés par l'étude (dc-007, dc-008, mn-001, mn-018, pi-018, pi-014, rq-018…). Les cas
    négatifs : « painting », « wedding », « building », « clothing », un gérondif dans une composition réellement nominale
    (« wedding feast », « oil painting », « bird watching »), un nom qui n'est pas un agent, deux lemmes, aucun lemme.  */
:- use_module('../../oedipamaas/socle/analyse_corrigee').
:- use_module('../../oedipamaas/socle/requetes_iconclass').
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- encoding(utf8).

:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, ressources:wolf/2,
           libelles_lus:partie/7.

% le petit lexique : s(synset, numéro du mot, mot, catégorie, rang du sens, occurrences), lexfile(synset, fichier), exc(cat, forme, lemme)
lexique([
    % verbes
    s(201, 1, read, v, 1, 5), s(202, 1, shoot, v, 1, 5), s(203, 1, dance, v, 1, 5), s(204, 1, die, v, 1, 5),
    s(205, 1, kneel, v, 1, 5), s(206, 1, stand, v, 1, 5), s(207, 1, hop, v, 1, 5), s(208, 1, hope, v, 1, 5),
    s(209, 1, paint, v, 1, 5), s(210, 1, build, v, 1, 5), s(211, 1, spin, v, 1, 5), s(212, 1, flog, v, 1, 5),
    s(213, 1, enthrone, v, 1, 5), s(214, 1, slay, v, 1, 5), s(215, 1, clothe, v, 1, 5), s(216, 1, dry, v, 1, 5),
    s(217, 1, dream, v, 1, 5), s(218, 1, worship, v, 1, 5), s(219, 1, preach, v, 1, 5), s(220, 1, watch, v, 1, 5),
    s(221, 1, close, v, 1, 5), s(222, 1, carve, v, 1, 5), s(223, 1, dye, v, 1, 5),
    exc(v, dove, dive), exc(v, dropping, drop), s(222, 2, dive, v, 1, 5), exc(v, dying, die), exc(v, spinning, spin), exc(v, slain, slay), exc(v, flogged, flog), exc(v, worshipping, worship),
    % noms agents (premier sens : une personne ou un animal)
    s(301, 1, hermit, n, 1, 5), lexfile(301, 'noun.person'), s(302, 1, centaur, n, 1, 5), lexfile(302, 'noun.person'),
    s(303, 1, dragon, n, 1, 5), lexfile(303, 'noun.person'), s(304, 1, knight, n, 1, 5), lexfile(304, 'noun.person'),
    s(305, 1, apostle, n, 1, 5), lexfile(305, 'noun.person'), s(306, 1, bird, n, 1, 5), lexfile(306, 'noun.animal'),
    s(307, 1, man, n, 1, 5), lexfile(307, 'noun.person'),
    % noms qui ne sont pas des agents, ou dont le premier sens ne l'est pas
    s(311, 1, tonsure, n, 1, 5), lexfile(311, 'noun.body'), s(312, 1, oil, n, 1, 5), lexfile(312, 'noun.substance'),
    s(313, 1, wedding, n, 1, 5), lexfile(313, 'noun.act'), s(314, 1, feast, n, 1, 5), lexfile(314, 'noun.act'),
    s(315, 1, vessel, n, 1, 5), lexfile(315, 'noun.artifact'), s(316, 1, wilderness, n, 1, 5), lexfile(316, 'noun.location'),
    s(317, 1, bow, n, 1, 5), lexfile(317, 'noun.artifact'), s(318, 1, distaff, n, 1, 5), lexfile(318, 'noun.artifact'),
    s(320, 1, 'Friday', n, 1, 5), lexfile(320, 'noun.time'), s(321, 1, 'Rome', n, 1, 5), lexfile(321, 'noun.location'),
    s(322, 1, 'Diana', n, 1, 5), lexfile(322, 'noun.person'), s(323, 1, droppings, n, 1, 5), lexfile(323, 'noun.substance'),
    s(324, 1, dove, n, 1, 5), lexfile(324, 'noun.animal'), s(325, 1, clothes, n, 1, 5), lexfile(325, 'noun.artifact'),
    s(326, 1, drop, v, 1, 5), s(327, 1, slain, n, 1, 5), lexfile(327, 'noun.group'),
    s(319, 1, king, n, 1, 5), lexfile(319, 'noun.person'),
    % noms en -ing
    s(401, 1, reading, n, 1, 5), lexfile(401, 'noun.cognition'), s(402, 1, shooting, n, 1, 5), lexfile(402, 'noun.act'),
    s(403, 1, dying, n, 1, 5), lexfile(403, 'noun.time'), s(404, 1, standing, n, 1, 5), lexfile(404, 'noun.state'),
    s(405, 1, kneeling, n, 1, 5), lexfile(405, 'noun.act'), s(406, 1, preaching, n, 1, 5), lexfile(406, 'noun.communication'),
    s(407, 1, dancing, n, 1, 5), lexfile(407, 'noun.act'), s(408, 1, dreaming, n, 1, 5), lexfile(408, 'noun.cognition'),
    s(410, 1, painting, n, 1, 5), lexfile(410, 'noun.act'), s(411, 2, painting, n, 2, 5), lexfile(411, 'noun.artifact'),
    s(412, 1, building, n, 1, 5), lexfile(412, 'noun.act'), s(413, 2, building, n, 2, 5), lexfile(413, 'noun.artifact'),
    s(414, 1, clothing, n, 1, 5), lexfile(414, 'noun.artifact'), s(415, 1, 'man watching', n, 1, 5), lexfile(415, 'noun.act'),
    s(416, 1, carving, n, 1, 5), lexfile(416, 'noun.artifact'), s(417, 1, hoping, n, 1, 5), lexfile(417, 'noun.feeling'),
    s(418, 1, 'writing desk', n, 1, 5), lexfile(418, 'noun.artifact') ]).

avec_lexique :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    lexique(Fs), forall(member(F, Fs), assertz(wordnet:F)).

% une phrase : liste de Forme-Lemme-Categorie-Tete-Relation (les positions en caractères sont fictives : 10 par mot)
analyse(Specs, [phrase(Ms)]) :-
    findall(M, ( nth1(I, Specs, f(F, L, C, H, R)), D is (I - 1) * 10, Fi is D + 9,
                 ( C == 'VERB' -> Tr = ['VerbForm'='Ger'] ; Tr = ['Number'='Sing'] ), M = mot(I, F, L, C, Tr, H, R, D, Fi) ), Ms).
corrige(Ph0, Ph) :- avec_lexique, analyse_corrigee:corriger_analyse(en, Ph0, Ph).
mot_(Ph, I, M) :- Ph = [phrase(Ms)], member(M, Ms), arg(1, M, I), !.

% « hermit reading in the wilderness » (dc-007) tel que Stanza l'analyse
ph_dc007(Ph) :- analyse([f(hermit, hermit, 'NOUN', 2, compound), f(reading, reading, 'NOUN', 0, root), f(in, in, 'ADP', 5, case),
                        f(the, the, 'DET', 5, det), f(wilderness, wilderness, 'NOUN', 2, nmod)], Ph).

:- begin_tests(gerondif_positif).

test(dc007_le_gerondif_devient_un_verbe) :-
    ph_dc007(Ph0), corrige(Ph0, Ph),
    mot_(Ph, 2, mot(2, reading, read, 'VERB', Tr, 1, acl, _, _)), memberchk('Reecrit'=gerondif, Tr).
test(dc007_le_nom_prend_la_place_du_gerondif) :-
    ph_dc007(Ph0), corrige(Ph0, Ph), mot_(Ph, 1, mot(1, hermit, hermit, 'NOUN', _, 0, root, _, _)).
test(dc007_le_complement_nominal_devient_obl) :-
    ph_dc007(Ph0), corrige(Ph0, Ph), mot_(Ph, 5, mot(5, wilderness, _, _, _, 2, obl, _, _)).
test(dc007_la_preposition_reste_au_complement) :-
    ph_dc007(Ph0), corrige(Ph0, Ph), mot_(Ph, 3, mot(3, in, _, _, _, 5, case, _, _)).
% la lecture : un événement de lire, l'ermite en agent, la nature en lieu ; aucune entité « reading »
test(dc007_le_lecteur_lit_un_evenement) :-
    ph_dc007(Ph0), corrige(Ph0, Ph),
    interpretation:interpreter('hermit reading in the wilderness', en, description, Ph, Fs),
    memberchk(evenement(V, read, _), Fs), memberchk(role(V, agent, E), Fs), memberchk(entite(E, hermit, _), Fs),
    memberchk(role(V, lieu, E2), Fs), memberchk(entite(E2, wilderness, _), Fs),
    \+ memberchk(entite(_, reading, _), Fs).
% avant la correction, l'entité « reading » existait : le test garde la preuve du défaut
test(dc007_avant_la_correction_le_defaut) :-
    ph_dc007(Ph0), avec_lexique, interpretation:interpreter('hermit reading in the wilderness', en, description, Ph0, Fs),
    memberchk(entite(_, reading, _), Fs).

% dc-008 « centaur shooting with a bow » : l'instrument
test(dc008_centaure) :-
    analyse([f(centaur, centaur, 'NOUN', 2, compound), f(shooting, shooting, 'NOUN', 0, root), f(with, with, 'ADP', 5, case),
            f(a, a, 'DET', 5, det), f(bow, bow, 'NOUN', 2, nmod)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, shoot, 'VERB', _, 1, acl, _, _)),
    interpretation:interpreter('centaur shooting with a bow', en, description, Ph, Fs),
    memberchk(evenement(V, shoot, _), Fs), memberchk(role(V, agent, _), Fs), memberchk(role(V, instrument, _), Fs).

% co-022 « Salome dancing before Herod » : un nom propre
test(co022_nom_propre) :-
    analyse([f('Salome', 'Salome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root), f(before, before, 'ADP', 4, case),
            f('Herod', 'Herod', 'PROPN', 2, nmod)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, dance, 'VERB', _, 1, acl, _, _)), mot_(Ph, 1, mot(_, _, _, _, _, 0, root, _, _)).

% mn-018 « a dragon dying » : le lemme vient de la liste d'exceptions (dying -> die) ; le déterminant passe au nom
test(mn018_dragon) :-
    analyse([f(a, a, 'DET', 3, det), f(dragon, dragon, 'NOUN', 3, compound), f(dying, die, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 3, mot(_, dying, die, 'VERB', _, 2, acl, _, _)),
    mot_(Ph, 2, mot(_, _, _, _, _, 0, root, _, _)), mot_(Ph, 1, mot(_, _, _, _, _, 2, det, _, _)).

% mn-001 « aged hermit kneeling before a crucifix » : le gérondif était l'objet d'un adjectif racine ; le nom reprend cette relation
test(mn001_adjectif_racine) :-
    analyse([f(aged, aged, 'ADJ', 0, root), f(hermit, hermit, 'NOUN', 3, compound), f(kneeling, kneeling, 'NOUN', 1, obj),
            f(before, before, 'ADP', 6, case), f(a, a, 'DET', 6, det), f(crucifix, crucifix, 'NOUN', 3, nmod)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, _, _, _, 1, obj, _, _)), mot_(Ph, 3, mot(_, _, kneel, 'VERB', _, 2, acl, _, _)),
    mot_(Ph, 6, mot(_, _, _, _, _, 3, obl, _, _)).

% mn-007 « bearded apostle standing, holding a closed book » : l'adjectif qui précédait passe au nom ; la virgule et « holding » restent
test(mn007_adjectif_avant_le_nom) :-
    analyse([f(bearded, bearded, 'ADJ', 3, amod), f(apostle, apostle, 'NOUN', 3, compound), f(standing, standing, 'NOUN', 0, root),
            f(',', ',', 'PUNCT', 5, punct), f(holding, hold, 'VERB', 3, acl)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 1, mot(_, _, _, _, _, 2, amod, _, _)), mot_(Ph, 3, mot(_, _, stand, 'VERB', _, 2, acl, _, _)),
    mot_(Ph, 5, mot(_, _, _, _, _, 3, acl, _, _)).

% pi-018 « St Jerome reading by candlelight » : « St » est la tête d'un nom propre en deux mots (flat)
test(pi018_titre_et_nom) :-
    analyse([f('St', 'St', 'PROPN', 3, compound), f('Jerome', 'Jerome', 'PROPN', 1, flat), f(reading, reading, 'NOUN', 0, root),
            f(by, by, 'ADP', 5, case), f(candlelight, candlelight, 'NOUN', 3, nmod)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 3, mot(_, _, read, 'VERB', _, 1, acl, _, _)), mot_(Ph, 1, mot(_, _, _, _, _, 0, root, _, _)),
    mot_(Ph, 2, mot(_, _, _, _, _, 1, flat, _, _)).

% pi-014 « St John the Evangelist standing » : deux modificateurs en compound, noms propres : un seul nom
test(pi014_deux_compounds_noms_propres) :-
    analyse([f('St', 'St', 'PROPN', 5, compound), f('John', 'John', 'PROPN', 1, flat), f(the, the, 'DET', 4, det),
            f('Evangelist', 'Evangelist', 'PROPN', 5, compound), f(standing, standing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 5, mot(_, _, stand, 'VERB', _, 1, acl, _, _)), mot_(Ph, 1, mot(_, _, _, _, _, 0, root, _, _)),
    mot_(Ph, 4, mot(_, _, _, _, _, 1, flat, _, _)).

% rq-018 « John the Baptist preaching » : le gérondif est en appos du premier nom propre ; « Baptist » le prend en acl
test(rq018_apposition) :-
    analyse([f('John', 'John', 'PROPN', 0, root), f(the, the, 'DET', 4, det), f('Baptist', 'Baptist', 'PROPN', 4, compound),
            f(preaching, preaching, 'NOUN', 1, appos)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 4, mot(_, _, preach, 'VERB', _, 3, acl, _, _)), mot_(Ph, 3, mot(_, _, _, _, _, 1, appos, _, _)),
    mot_(Ph, 2, mot(_, _, _, _, _, 3, det, _, _)).

% un nom commun dont le premier sens est une personne est un agent possible
test(personne_nom_commun) :-
    analyse([f(man, man, 'NOUN', 2, compound), f(dying, die, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, die, 'VERB', _, 1, acl, _, _)).
% un nom propre inconnu de WordNet est un agent possible ; un nom propre qui y est une personne aussi
test(nom_propre_inconnu) :-
    analyse([f('Belial', 'Belial', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, dance, 'VERB', _, 1, acl, _, _)).
test(nom_propre_personne_dans_wordnet) :-
    analyse([f('Diana', 'Diana', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)], Ph0),
    corrige(Ph0, Ph), mot_(Ph, 2, mot(_, _, dance, 'VERB', _, 1, acl, _, _)).

% la correction ne dépend pas du nombre de gérondifs : deux phrases d'une analyse, deux réécritures
test(deux_phrases) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(reading, reading, 'NOUN', 0, root)], [P1]),
    analyse([f(knight, knight, 'NOUN', 2, compound), f(dreaming, dreaming, 'NOUN', 0, root)], [P2]),
    corrige([P1, P2], [phrase(A), phrase(B)]),
    memberchk(mot(2, _, read, 'VERB', _, 1, acl, _, _), A), memberchk(mot(2, _, dream, 'VERB', _, 1, acl, _, _), B).

:- end_tests(gerondif_positif).

% --- les cas négatifs : la règle ne s'applique pas, l'analyse est rendue telle quelle ---------------------------------------

:- begin_tests(gerondif_negatif).

nul(Specs) :- analyse(Specs, Ph0), corrige(Ph0, Ph), Ph == Ph0.

% de vrais noms en -ing : un nom concret (artéfact) ; l'étiquette NOUN est juste
test(painting_nom) :-
    nul([f(a, a, 'DET', 3, det), f(hermit, hermit, 'NOUN', 3, compound), f(painting, painting, 'NOUN', 0, root)]).
test(painting_seul) :- nul([f(the, the, 'DET', 2, det), f(painting, painting, 'NOUN', 0, root)]).
test(building_nom) :- nul([f(a, a, 'DET', 2, det), f(building, building, 'NOUN', 0, root), f(near, near, 'ADP', 5, case),
                           f(the, the, 'DET', 5, det), f(river, river, 'NOUN', 2, nmod)]).
test(building_avec_agent) :- nul([f(knight, knight, 'NOUN', 2, compound), f(building, building, 'NOUN', 0, root)]).
test(clothing_nom) :- nul([f(a, a, 'DET', 3, det), f(man, man, 'NOUN', 3, compound), f(clothing, clothing, 'NOUN', 0, root)]).
test(carving_nom) :- nul([f(apostle, apostle, 'NOUN', 2, compound), f(carving, carving, 'NOUN', 0, root)]).
% « wedding » n'a aucun lemme verbal dans le lexique
test(wedding_sans_verbe) :- nul([f('Salome', 'Salome', 'PROPN', 2, compound), f(wedding, wedding, 'NOUN', 0, root)]).
% le gérondif est le modificateur d'un composé réellement nominal : jamais la tête
test(wedding_feast) :- nul([f(a, a, 'DET', 3, det), f(wedding, wedding, 'NOUN', 3, compound), f(feast, feast, 'NOUN', 0, root)]).
test(sailing_vessel) :- nul([f(a, a, 'DET', 3, det), f(sailing, sail, 'NOUN', 3, compound), f(vessel, vessel, 'NOUN', 0, root)]).
test(writing_desk) :- nul([f(his, his, 'PRON', 3, 'nmod:poss'), f(writing, writing, 'NOUN', 3, compound), f(desk, desk, 'NOUN', 0, root)]).
% un nom commun qui n'est pas un agent devant le gérondif (« oil painting », « tonsure standing ») : la règle se tait
test(oil_reading) :- nul([f(oil, oil, 'NOUN', 2, compound), f(reading, reading, 'NOUN', 0, root)]).
test(tonsure_standing_nmod) :-
    nul([f(priest, priest, 'NOUN', 0, root), f(with, with, 'ADP', 5, case), f(a, a, 'DET', 5, det), f(tonsure, tonsure, 'NOUN', 5, compound),
         f(standing, standing, 'NOUN', 1, nmod)]).
% un animal n'est pas un agent retenu : « bird hunting », « bird dying » disent autre chose que « un oiseau qui chasse »
test(animal_pas_agent) :- nul([f(bird, bird, 'NOUN', 2, compound), f(dying, die, 'NOUN', 0, root)]).
% un nom propre que WordNet réduit à une date ou à un lieu n'est pas un agent (« Friday evening », « Rome burning »)
test(date_pas_agent) :- nul([f('Friday', 'Friday', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)]).
test(lieu_pas_agent) :- nul([f('Rome', 'Rome', 'PROPN', 2, compound), f(dancing, dancing, 'NOUN', 0, root)]).
% « St. Francis of Assisi preaching » : le nom en compound est le terme de « of », le sujet est Francis ; la règle se tait
test(terme_d_une_preposition) :-
    nul([f('Francis', 'Francis', 'PROPN', 0, root), f(of, of, 'ADP', 4, case), f('Assisi', 'Assisi', 'PROPN', 4, compound),
         f(preaching, preaching, 'NOUN', 1, nmod)]).
% un nom dont WordNet lexicalise le pluriel (« droppings ») est un nom : « man dropping »
test(pluriel_lexicalise) :- nul([f(man, man, 'NOUN', 2, compound), f(dropping, dropping, 'NOUN', 0, root)]).
% un composé que WordNet lexicalise (ici « man watching », fictif ; « bird watching » dans WordNet) est un nom
test(compose_lexicalise) :- nul([f(man, man, 'NOUN', 2, compound), f(watching, watching, 'NOUN', 0, root)]).
% deux lemmes verbaux (hop, hope) : le doute ; la règle ne devine pas
test(deux_lemmes) :- nul([f(hermit, hermit, 'NOUN', 2, compound), f(hoping, hoping, 'NOUN', 0, root)]).
% aucun lemme par -ing : « king », « ring » restent des noms
test(king_nom) :- nul([f('Croesus', 'Croesus', 'PROPN', 2, compound), f(king, king, 'NOUN', 0, root)]).
% le gérondif est lui-même le modificateur d'un composé (« hermit reading room ») : il n'est pas la tête, rien n'est réécrit
test(hermit_reading_room) :-
    nul([f(hermit, hermit, 'NOUN', 2, compound), f(reading, reading, 'NOUN', 3, compound), f(room, room, 'NOUN', 0, root)]).
% deux modificateurs en compound dont l'un est un nom commun (« knight Roland standing ») : un doute, rien n'est réécrit
test(deux_compounds_dont_un_nom_commun) :-
    nul([f(knight, knight, 'NOUN', 3, compound), f('Roland', 'Roland', 'PROPN', 3, compound), f(standing, standing, 'NOUN', 0, root)]).
% un gérondif sans modificateur nominal
test(gerondif_seul) :- nul([f(reading, reading, 'NOUN', 0, root), f(in, in, 'ADP', 4, case), f(the, the, 'DET', 4, det), f(wilderness, wilderness, 'NOUN', 1, nmod)]).
% un gérondif déjà analysé comme un verbe : intact (sauf son lemme, voir S2)
test(deja_verbe) :- nul([f(an, a, 'DET', 3, det), f(hermit, hermit, 'NOUN', 3, compound), f(kneeling, kneel, 'VERB', 0, root)]).
% non adjacent : un mot entre le modificateur et le gérondif
test(non_adjacent) :-
    nul([f(hermit, hermit, 'NOUN', 4, compound), f(old, old, 'ADJ', 4, amod), f(and, and, 'CCONJ', 4, cc), f(reading, reading, 'NOUN', 0, root)]).
% le français n'est pas touché
test(francais_inchange) :-
    analyse([f(hermit, hermit, 'NOUN', 2, compound), f(reading, reading, 'NOUN', 0, root)], Ph0),
    avec_lexique, analyse_corrigee:corriger_analyse(fr, Ph0, Ph), Ph == Ph0.
% la sortie d'une phrase sans gérondif est la même, mot pour mot
test(phrase_sans_gerondif) :-
    nul([f(a, a, 'DET', 2, det), f(hermit, hermit, 'NOUN', 0, root), f(in, in, 'ADP', 5, case), f(the, the, 'DET', 5, det),
         f(wilderness, wilderness, 'NOUN', 2, nmod)]).

:- end_tests(gerondif_negatif).

% --- S2 : le lemme verbal ---------------------------------------------------------------------------------------------------

:- begin_tests(lemme_verbal).

lv(Forme, Lemme0, Lemme, Tr) :-
    avec_lexique,
    analyse_corrigee:corriger_analyse(en, [phrase([mot(1, Forme, Lemme0, 'VERB', ['VerbForm'='Part'], 0, root, 0, 9)])], [phrase([mot(_, _, Lemme, 'VERB', Tr, _, _, _, _)])]).

test(spinning) :- lv(spinning, spinn, L, Tr), L == spin, memberchk('LemmeOrigine'=spinn, Tr).
test(worshipping, L == worship) :- lv(worshipping, worshipp, L, _).
test(flogged, L == flog) :- lv(flogged, flogge, L, _).
test(enthroned, L == enthrone) :- lv(enthroned, enthron, L, _).
% « slain » est aussi un nom de WordNet, mais un groupe (« the slain ») : le lemme est corrigé
test(slain, L == slay) :- lv(slain, slain, L, _).
test(clothed, L == clothe) :- lv(clothed, cloth, L, _).
test(drying, L == dry) :- lv(drying, drying, L, _).
test(dreaming, L == dream) :- lv(dreaming, dreaming, L, _).
% un lemme qui est déjà un verbe n'est pas touché, ni marqué
test(lemme_verbal_intact) :- lv(closed, close, L, Tr), L == close, Tr == ['VerbForm'='Part'].
% deux lemmes possibles : on ne choisit pas
test(deux_lemmes_pas_de_choix, L == hoping) :- lv(hoping, hoping, L, _).
% un lemme qui est déjà un verbe de WordNet n'est pas remplacé, même s'il diffère du lemme que la morphologie donne à la forme
test(lemme_verbal_different_intact, L == dye) :- lv(dying, dye, L, _).
% une forme irrégulière qui est aussi un nom (« dove » : la colombe) : l'étiquette VERB est douteuse, le lemme reste
test(nom_ambigu_dove, L == dove) :- lv(dove, dove, L, _).
test(nom_ambigu_clothes, L == clothes) :- lv(clothes, clothes, L, _).
% aucun lemme verbal (« hopping » : ni hopp ni hoppe) : on n'invente rien
test(aucun_lemme, L == hopping) :- lv(hopping, hopping, L, _).
% seuls les mots VERB sont corrigés
test(nom_intact) :-
    avec_lexique, Ph0 = [phrase([mot(1, spinning, spinn, 'NOUN', [], 0, root, 0, 9)])],
    analyse_corrigee:corriger_analyse(en, Ph0, Ph), Ph == Ph0.

:- end_tests(lemme_verbal).

% --- les traces dans la requête ------------------------------------------------------------------------------------------------

:- begin_tests(traces).

traces(Specs, Texte, Rs, Cs) :-
    analyse(Specs, Ph0), corrige(Ph0, Ph),
    interpretation:interpreter(Texte, en, description, Ph, Fs),
    nb_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, Rs).

test(gerondif_reecrit_est_une_raison) :-
    ph_dc007(Ph0), avec_lexique, analyse_corrigee:corriger_analyse(en, Ph0, Ph),
    interpretation:interpreter('hermit reading in the wilderness', en, description, Ph, Fs),
    nb_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, Ph, all, _, Rs),
    memberchk(gerondif_reecrit(reading, read), Rs).
test(la_requete_est_celle_du_verbe) :-
    ph_dc007(Ph0), avec_lexique, analyse_corrigee:corriger_analyse(en, Ph0, Ph),
    interpretation:interpreter('hermit reading in the wilderness', en, description, Ph, Fs),
    nb_setval(definitions_langue, en),
    requetes_iconclass:graphe_requete(Fs, Ph, all, Cs, _),
    memberchk(evenement(v(V), read), Cs), memberchk(role(v(V), agent, v(E)), Cs), memberchk(type(v(E), hermit), Cs),
    \+ memberchk(type(_, reading), Cs).
test(le_lemme_corrige_est_une_note) :-
    traces([f(a, a, 'DET', 2, det), f(man, man, 'NOUN', 0, root), f(spinning, spinn, 'VERB', 2, acl), f(with, with, 'ADP', 6, case),
            f(a, a, 'DET', 6, det), f(distaff, distaff, 'NOUN', 3, obl)], 'a man spinning with a distaff', Rs, _),
    memberchk(lemme_corrige(spinning, spinn, spin), Rs), analyse_corrigee:note(lemme_corrige(spinning, spinn, spin)).
% une analyse sans correction ne laisse aucune trace
test(rien_a_tracer, Rs == []) :-
    analyse([f(a, a, 'DET', 2, det), f(hermit, hermit, 'NOUN', 0, root)], Ph), analyse_corrigee:reecritures(Ph, all, Rs).
% le gérondif réécrit n'est pas une note : il rend la compilation partielle
test(gerondif_n_est_pas_une_note, fail) :- analyse_corrigee:note(gerondif_reecrit(reading, read)).
% les traces d'un segment : seules celles dont le mot commence dans le segment
test(traces_par_segment, Rs == [lemme_corrige(spinning, spinn, spin)]) :-
    Ph = [phrase([mot(1, spinning, spin, 'VERB', ['LemmeOrigine'=spinn], 0, root, 0, 8), mot(2, flogged, flog, 'VERB', ['LemmeOrigine'=flogge], 1, conj, 9, 16)])],
    analyse_corrigee:reecritures(Ph, [0], Rs).

:- end_tests(traces).
