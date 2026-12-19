/*  Tests de fumée de l'implémentation des lots D0-b (genres non descriptifs, mode strict ; docs/CHANTIER_R.md, § 4.1) et D-r (récit rapporté, § 4.2).
    Ils sont ceux de l'implémenteur : ils vérifient que le mécanisme est branché et ses invariants simples. Les tests d'ACCEPTATION (A1 à A5, R1 à R3)
    sont écrits à part, d'après la spécification.

    Groupes sans analyseur : une analyse en dépendances écrite à la main (comme tests/plunit/test_surete_lecteur.pl) passe par interpretation:interpreter/7.
    Groupe de bout en bout : la commande, sur la base de la CI (OEDIPAMAAS_CI_BASE), avec UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sinon SAUTÉ,
    avec un message sur la sortie d'erreur (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec).  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/marqueurs_recit').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(process)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% --- l'analyse écrite à la main -------------------------------------------------------------------------------------------
phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

lire(Options, Texte, Ws, Fs) :-
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(Texte, en, description, 0, [P], Fs, Options)).

% la même, dans une langue donnée (le genre est `description` : seul l'option ancrage(requis) décide de l'ancrage)
lire_l(Langue, Options, Texte, Ws, Fs) :-
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(Texte, Langue, description, 0, [P], Fs, Options)).

portee(Fs, E, P) :- memberchk(portee(E, P), Fs).

% « According to Vasari, the bishop holds a book. » (le marqueur est attaché au verbe : obl)
vasari(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case), w(to, to, 'ADP', [], 1, fixed),
                    w('Vasari', 'Vasari', 'PROPN', [], 7, obl), w(',', ',', 'PUNCT', [], 7, punct),
                    w(the, the, 'DET', ['Definite'='Def'], 6, det), w(bishop, bishop, 'NOUN', [], 7, nsubj),
                    w(holds, hold, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 9, det),
                    w(book, book, 'NOUN', [], 7, obj)].
% « The bishop holds a book according to Vasari. » : même marqueur, à droite
vasari_droite(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(bishop, bishop, 'NOUN', [], 3, nsubj),
                           w(holds, hold, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 5, det),
                           w(book, book, 'NOUN', [], 3, obj), w('according', accord, 'VERB', ['VerbForm'='Ger'], 8, case),
                           w(to, to, 'ADP', [], 6, fixed), w('Vasari', 'Vasari', 'PROPN', [], 3, obl)].
% « According to the inscription, the bishop holds a book. » : le contre-exemple (X désigne une partie de l'œuvre)
inscription(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed),
                         w(the, the, 'DET', ['Definite'='Def'], 4, det), w(inscription, inscription, 'NOUN', [], 8, obl),
                         w(',', ',', 'PUNCT', [], 8, punct), w(the, the, 'DET', ['Definite'='Def'], 7, det),
                         w(bishop, bishop, 'NOUN', [], 8, nsubj), w(holds, hold, 'VERB', [], 0, root),
                         w(a, a, 'DET', ['Definite'='Ind'], 10, det), w(book, book, 'NOUN', [], 8, obj)].
% « The engraving after Rubens shows a lion. » : le marqueur est rattaché à un NOM (nmod) : aucune portée
gravure(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(engraving, engraving, 'NOUN', [], 7, nsubj),
                     w(after, after, 'ADP', [], 4, case), w('Rubens', 'Rubens', 'PROPN', [], 2, nmod),
                     w(shows, show, 'VERB', [], 0, root), w(a, a, 'DET', ['Definite'='Ind'], 7, det),
                     w(lion, lion, 'NOUN', [], 5, obj)].
% « The painter places the figure. » : pour l'ancrage requis (le peintre est du monde réel)
peintre(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painter, painter, 'NOUN', [], 3, nsubj),
                     w(places, place, 'VERB', [], 0, root), w(the, the, 'DET', ['Definite'='Def'], 5, det),
                     w(figure, figure, 'NOUN', [], 3, obj)].

% --- les analyses écrites à la main de l'amendement 2 du 19/12 (sorties de l'analyseur, relevées une fois ; chaque phrase est celle de la revue de sûreté
%     ou son équivalent dans la langue de l'analyse) ---------------------------------------------------------------------------------------
% « David killed Goliath with a stone. »
ws_david(Ws) :- Ws = [w('David', 'David', 'PROPN', ['Number'='Sing'], 2, nsubj),
    w(killed, kill, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w('Goliath', 'Goliath', 'PROPN', ['Number'='Sing'], 2, obj),
    w(with, with, 'ADP', [], 6, case),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det),
    w(stone, stone, 'NOUN', ['Number'='Sing'], 2, obl),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Saint Jerome lived in the middle of the desert. »
ws_jerome_desert(Ws) :- Ws = [w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 3, nsubj),
    w('Jerome', 'Jerome', 'PROPN', ['Number'='Sing'], 1, flat),
    w(lived, live, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(in, in, 'ADP', [], 6, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 6, det),
    w(middle, middle, 'NOUN', ['Number'='Sing'], 3, obl),
    w(of, of, 'ADP', [], 9, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 9, det),
    w(desert, desert, 'NOUN', ['Number'='Sing'], 6, nmod),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « He came from Cappadocia. »
ws_cappadocia(Ws) :- Ws = [w('He', he, 'PRON', ['Case'='Nom', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj),
    w(came, come, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(from, from, 'ADP', [], 4, case),
    w('Cappadocia', 'Cappadocia', 'PROPN', ['Number'='Sing'], 2, obl),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « He fought bravely. »
ws_fought(Ws) :- Ws = [w('He', he, 'PRON', ['Case'='Nom', 'Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj),
    w(fought, fight, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(bravely, bravely, 'ADV', [], 2, advmod),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « The painting shows a lion. »
ws_lion(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 3, nsubj),
    w(shows, show, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 5, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 3, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « In the middle, a man is reading. »
ws_milieu_nu(Ws) :- Ws = [w('In', in, 'ADP', [], 3, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 3, det),
    w(middle, middle, 'NOUN', ['Number'='Sing'], 8, obl),
    w(',', ',', 'PUNCT', [], 8, punct),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 6, det),
    w(man, man, 'NOUN', ['Number'='Sing'], 8, nsubj),
    w(is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 8, cop),
    w(reading, read, 'NOUN', ['Number'='Sing'], 0, root),
    w('.', '.', 'PUNCT', [], 8, punct)].

% « In the middle of the painting, a man is reading. »
ws_milieu_tableau(Ws) :- Ws = [w('In', in, 'ADP', [], 3, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 3, det),
    w(middle, middle, 'NOUN', ['Number'='Sing'], 11, obl),
    w(of, of, 'ADP', [], 6, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 6, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 3, nmod),
    w(',', ',', 'PUNCT', [], 11, punct),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 9, det),
    w(man, man, 'NOUN', ['Number'='Sing'], 11, nsubj),
    w(is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 11, cop),
    w(reading, read, 'NOUN', ['Number'='Sing'], 0, root),
    w('.', '.', 'PUNCT', [], 11, punct)].

% « Bathsheba bathing, seen by David. »
ws_vu_par_david(Ws) :- Ws = [w('Bathsheba', 'Bathsheba', 'PROPN', ['Number'='Sing'], 0, root),
    w(bathing, bathing, 'NOUN', ['Number'='Sing'], 1, flat),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(seen, see, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 1, acl),
    w(by, by, 'ADP', [], 6, case),
    w('David', 'David', 'PROPN', ['Number'='Sing'], 4, obl),
    w('.', '.', 'PUNCT', [], 1, punct)].

% « A lion is seen. »
ws_lion_vu(Ws) :- Ws = [w('A', a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 2, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 4, 'nsubj:pass'),
    w(is, be, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, 'aux:pass'),
    w(seen, see, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root),
    w('.', '.', 'PUNCT', [], 4, punct)].

% « We see a lion. »
ws_we_see(Ws) :- Ws = [w('We', we, 'PRON', ['Case'='Nom', 'Number'='Plur', 'Person'='1', 'PronType'='Prs'], 2, nsubj),
    w(see, see, 'VERB', ['Mood'='Ind', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 2, obj),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « David sees a lion. »
ws_david_sees(Ws) :- Ws = [w('David', 'David', 'PROPN', ['Number'='Sing'], 2, nsubj),
    w(sees, see, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 2, obj),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « The painting shows Saint George, who killed the dragon. »
ws_george_killed(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 3, nsubj),
    w(shows, show, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 3, obj),
    w('George', 'George', 'PROPN', ['Number'='Sing'], 4, flat),
    w(',', ',', 'PUNCT', [], 4, punct),
    w(who, who, 'PRON', ['PronType'='Rel'], 8, nsubj),
    w(killed, kill, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 4, 'acl:relcl'),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 10, det),
    w(dragon, dragon, 'NOUN', ['Number'='Sing'], 8, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « The painting shows Saint George, who has killed the dragon. »
ws_george_has_killed(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 3, nsubj),
    w(shows, show, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 3, obj),
    w('George', 'George', 'PROPN', ['Number'='Sing'], 4, flat),
    w(',', ',', 'PUNCT', [], 4, punct),
    w(who, who, 'PRON', ['PronType'='Rel'], 9, nsubj),
    w(has, have, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 9, aux),
    w(killed, kill, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 4, 'acl:relcl'),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 11, det),
    w(dragon, dragon, 'NOUN', ['Number'='Sing'], 9, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « The painting shows Saint George, who kills the dragon. »
ws_george_kills(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def', 'PronType'='Art'], 2, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 3, nsubj),
    w(shows, show, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 3, obj),
    w('George', 'George', 'PROPN', ['Number'='Sing'], 4, flat),
    w(',', ',', 'PUNCT', [], 4, punct),
    w(who, who, 'PRON', ['PronType'='Rel'], 8, nsubj),
    w(kills, kill, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 4, 'acl:relcl'),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 10, det),
    w(dragon, dragon, 'NOUN', ['Number'='Sing'], 8, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Saint George, who according to the legend kills the dragon, came from Cappadocia. »
ws_george_legende_en(Ws) :- Ws = [w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 13, nsubj),
    w('George', 'George', 'PROPN', ['Number'='Sing'], 1, flat),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(who, who, 'PRON', ['PronType'='Rel'], 9, nsubj),
    w(according, accord, 'VERB', ['VerbForm'='Ger'], 8, case),
    w(to, to, 'ADP', [], 5, fixed),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 8, det),
    w(legend, legend, 'NOUN', ['Number'='Sing'], 9, obl),
    w(kills, kill, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 1, 'acl:relcl'),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 11, det),
    w(dragon, dragon, 'NOUN', ['Number'='Sing'], 9, obj),
    w(',', ',', 'PUNCT', [], 13, punct),
    w(came, come, 'VERB', ['Mood'='Ind', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(from, from, 'ADP', [], 15, case),
    w('Cappadocia', 'Cappadocia', 'PROPN', ['Number'='Sing'], 13, obl),
    w('.', '.', 'PUNCT', [], 13, punct)].

% « According to the legend, the painting shows a lion. »
ws_legende_lion(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case),
    w(to, to, 'ADP', [], 4, case),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 4, det),
    w(legend, legend, 'NOUN', ['Number'='Sing'], 8, obl),
    w(',', ',', 'PUNCT', [], 8, punct),
    w(the, the, 'DET', ['Definite'='Def', 'PronType'='Art'], 7, det),
    w(painting, painting, 'NOUN', ['Number'='Sing'], 8, nsubj),
    w(shows, show, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(a, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 10, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 8, obj),
    w('.', '.', 'PUNCT', [], 8, punct)].

% « Abraham, according to Genesis, raises his knife over Isaac. »
ws_abraham_incise_en(Ws) :- Ws = [w('Abraham', 'Abraham', 'INTJ', [], 9, discourse),
    w(',', ',', 'PUNCT', [], 9, punct),
    w(according, accord, 'VERB', ['VerbForm'='Ger'], 5, case),
    w(to, to, 'ADP', [], 3, fixed),
    w('Genesis', 'Genesis', 'PROPN', ['Number'='Sing'], 9, obl),
    w(',', ',', 'PUNCT', [], 9, punct),
    w(raises, raise, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 9, cop),
    w(his, he, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 9, 'nmod:poss'),
    w(knife, knife, 'NOUN', ['Number'='Sing'], 0, root),
    w(over, over, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', ['Number'='Sing'], 9, nmod),
    w('.', '.', 'PUNCT', [], 9, punct)].

% « Gravure, d'après Rubens, montre un lion. »
ws_gravure_incise(Ws) :- Ws = [w('Gravure', gravure, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 7, nsubj),
    w(',', ',', 'PUNCT', [], 5, punct),
    w('d\'', de, 'ADP', [], 5, case),
    w(après, après, 'ADP', [], 3, fixed),
    w('Rubens', 'Rubens', 'PROPN', [], 1, nmod),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(montre, montrer, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 9, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 7, obj),
    w('.', '.', 'PUNCT', [], 7, punct)].

% « According to Genesis, Abraham sacrifices Isaac, and an angel stops his arm. »
ws_coord_en(Ws) :- Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 3, case),
    w(to, to, 'ADP', [], 3, case),
    w('Genesis', 'Genesis', 'PROPN', ['Number'='Sing'], 12, obl),
    w(',', ',', 'PUNCT', [], 7, punct),
    w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 6, compound),
    w(sacrifices, sacrifices, 'NOUN', ['Number'='Plur'], 7, compound),
    w('Isaac', 'Isaac', 'PROPN', ['Number'='Sing'], 3, flat),
    w(',', ',', 'PUNCT', [], 12, punct),
    w(and, and, 'CCONJ', [], 12, cc),
    w(an, a, 'DET', ['Definite'='Ind', 'PronType'='Art'], 11, det),
    w(angel, angel, 'NOUN', ['Number'='Sing'], 12, nsubj),
    w(stops, stop, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(his, he, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'Poss'='Yes', 'PronType'='Prs'], 14, 'nmod:poss'),
    w(arm, arm, 'NOUN', ['Number'='Sing'], 12, obj),
    w('.', '.', 'PUNCT', [], 12, punct)].

% « Judith tue Holopherne. »
ws_judith(Ws) :- Ws = [w('Judith', 'Judith', 'PROPN', [], 2, nsubj),
    w(tue, tuer, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w('Holopherne', 'Holopherne', 'PROPN', [], 2, obj),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Il mourut en 1520. »
ws_mourut(Ws) :- Ws = [w('Il', il, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj),
    w(mourut, mourir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(en, en, 'ADP', [], 4, case),
    w('1520', '1520', 'NUM', [], 2, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Charlemagne fut couronné empereur à Rome en 800. »
ws_charlemagne(Ws) :- Ws = [w('Charlemagne', 'Charlemagne', 'PROPN', [], 3, 'nsubj:pass'),
    w(fut, être, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 3, 'aux:pass'),
    w(couronné, couronner, 'VERB', ['Gender'='Masc', 'Number'='Sing', 'Tense'='Past', 'VerbForm'='Part'], 0, root),
    w(empereur, empereur, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, xcomp),
    w(à, à, 'ADP', [], 6, case),
    w('Rome', 'Rome', 'PROPN', [], 4, nmod),
    w(en, en, 'ADP', [], 8, case),
    w('800', '800', 'NUM', [], 3, obl),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Elle pria longtemps. »
ws_pria(Ws) :- Ws = [w('Elle', il, 'PRON', ['Gender'='Fem', 'Number'='Sing', 'Person'='3', 'PronType'='Prs'], 2, nsubj),
    w(pria, prier, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(longtemps, longtemps, 'ADV', [], 2, advmod),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Saint Jérôme écrivit la Vulgate. »
ws_vulgate(Ws) :- Ws = [w('Saint', saint, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 2, nmod),
    w('Jérôme', 'Jérôme', 'PROPN', [], 3, nsubj),
    w(écrivit, écrire, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 5, det),
    w('Vulgate', 'Vulgate', 'PROPN', [], 3, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « On y voit un ange qui retient le bras d'Abraham. »
ws_ange(Ws) :- Ws = [w('On', on, 'PRON', ['Gender'='Masc', 'Number'='Sing', 'Person'='3'], 3, nsubj),
    w(y, y, 'PRON', [], 3, 'obl:mod'),
    w(voit, voir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 5, det),
    w(ange, ange, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, obj),
    w(qui, qui, 'PRON', ['PronType'='Rel'], 7, nsubj),
    w(retient, retenir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 5, 'acl:relcl'),
    w(le, le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 9, det),
    w(bras, bras, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 7, obj),
    w('d\'', de, 'ADP', [], 11, case),
    w('Abraham', 'Abraham', 'PROPN', [], 9, nmod),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « À gauche, un homme lit un livre. »
ws_gauche(Ws) :- Ws = [w('À', à, 'ADP', [], 2, case),
    w(gauche, gauche, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 6, 'obl:mod'),
    w(',', ',', 'PUNCT', [], 2, punct),
    w(un, un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 5, det),
    w(homme, homme, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 6, nsubj),
    w(lit, lire, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 8, det),
    w(livre, livre, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 6, obj),
    w('.', '.', 'PUNCT', [], 6, punct)].

% « Saint Georges, qui selon la légende tue le dragon, est originaire de Cappadoce. »
ws_georges_legende(Ws) :- Ws = [w('Saint', saint, 'PROPN', [], 13, nsubj),
    w('Georges', 'Georges', 'PROPN', [], 1, 'flat:name'),
    w(',', ',', 'PUNCT', [], 8, punct),
    w(qui, qui, 'PRON', ['PronType'='Rel'], 8, nsubj),
    w(selon, selon, 'ADP', [], 7, case),
    w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 7, det),
    w(légende, légende, 'NOUN', ['Gender'='Fem', 'Number'='Sing'], 8, 'obl:mod'),
    w(tue, tuer, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 1, 'acl:relcl'),
    w(le, le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 10, det),
    w(dragon, dragon, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 8, obj),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(est, être, 'AUX', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 13, cop),
    w(originaire, originaire, 'ADJ', ['Gender'='Masc', 'Number'='Sing'], 0, root),
    w(de, de, 'ADP', [], 15, case),
    w('Cappadoce', 'Cappadoce', 'PROPN', [], 13, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 13, punct)].

% « Le tableau représente le lion de saint Marc, qui mourut à Alexandrie. »
ws_marc(Ws) :- Ws = [w('Le', le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 2, det),
    w(tableau, tableau, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, nsubj),
    w(représente, représenter, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(le, le, 'DET', ['Definite'='Def', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 5, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 3, obj),
    w(de, de, 'ADP', [], 7, case),
    w(saint, saint, 'PROPN', [], 5, nmod),
    w('Marc', 'Marc', 'PROPN', [], 7, 'flat:name'),
    w(',', ',', 'PUNCT', [], 11, punct),
    w(qui, qui, 'PRON', ['PronType'='Rel'], 11, nsubj),
    w(mourut, mourir, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Past', 'VerbForm'='Fin'], 7, 'acl:relcl'),
    w(à, à, 'ADP', [], 13, case),
    w('Alexandrie', 'Alexandrie', 'PROPN', [], 11, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Abraham, selon la Bible, lève son couteau sur Isaac. »
ws_abraham_incise_fr(Ws) :- Ws = [w('Abraham', 'Abraham', 'PROPN', [], 7, nsubj),
    w(',', ',', 'PUNCT', [], 5, punct),
    w(selon, selon, 'ADP', [], 5, case),
    w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 5, det),
    w('Bible', 'Bible', 'PROPN', [], 1, nmod),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(lève, lever, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w(son, son, 'DET', ['Gender'='Masc', 'Number'='Sing', 'Poss'='Yes', 'PronType'='Prs'], 9, det),
    w(couteau, couteau, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 7, obj),
    w(sur, sur, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', [], 7, obl),
    w('.', '.', 'PUNCT', [], 7, punct)].

% « Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras. »
ws_coord_fr(Ws) :- Ws = [w('Selon', selon, 'ADP', [], 3, case),
    w(la, le, 'DET', ['Definite'='Def', 'Gender'='Fem', 'Number'='Sing', 'PronType'='Art'], 3, det),
    w('Genèse', 'Genèse', 'PROPN', [], 6, 'obl:mod'),
    w(',', ',', 'PUNCT', [], 3, punct),
    w('Abraham', 'Abraham', 'PROPN', [], 6, nsubj),
    w(sacrifie, sacrifier, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 0, root),
    w('Isaac', 'Isaac', 'PROPN', [], 6, obj),
    w(',', ',', 'PUNCT', [], 12, punct),
    w(et, et, 'CCONJ', [], 12, cc),
    w(un, un, 'DET', ['Definite'='Ind', 'Gender'='Masc', 'Number'='Sing', 'PronType'='Art'], 11, det),
    w(ange, ange, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 12, nsubj),
    w(arrête, arrêter, 'VERB', ['Mood'='Ind', 'Number'='Sing', 'Person'='3', 'Tense'='Pres', 'VerbForm'='Fin'], 6, conj),
    w(son, son, 'DET', ['Gender'='Masc', 'Number'='Sing', 'Poss'='Yes', 'PronType'='Prs'], 14, det),
    w(bras, bras, 'NOUN', ['Gender'='Masc', 'Number'='Sing'], 12, obj),
    w('.', '.', 'PUNCT', [], 6, punct)].

:- begin_tests(d0b_ancrage).

test(table_des_genres) :-
    forall(member(G-S-A, [description-false-par_construction, description-true-par_construction,
                          cartel-false-requis, notice-false-requis, savant-false-requis, cartel-true-requis,
                          inconnu-false-par_construction, inconnu-true-requis]),
           ancrage_du_genre(G, S, A)),
    forall(member(G-S-A, [description-false-requis, notice-false-par_construction, inconnu-false-requis, inconnu-true-par_construction]),
           \+ ancrage_du_genre(G, S, A)).

test(genre_inconnu_de_la_table, [throws(error(domain_error(genre, titre), _))]) :- ancrage_du_genre(titre, false, _).
test(strict_non_booleen, [throws(error(type_error(boolean, oui), _))]) :- ancrage_du_genre(notice, oui, _).

% l'option ancrage(_) ne dépend pas de l'environnement : OEDIPAMAAS_REFONTE n'y change rien
test(ancrage_requis_par_l_option) :-
    peintre(Ws), T = 'The painter places the figure.',
    lire([ancrage(requis)], T, Ws, Fs), portee(Fs, e_1_2, non_ancre),                    % l'ancrage requis est la v1 : non_ancre sauf rattachement (amendement du 19/12)
    lire([ancrage(requis), variante_ancrage(v2)], T, Ws, Fv2), portee(Fv2, e_1_2, histoire),   % la v2 (mondes.pl) : réglage de comparaison, demandé par l'option
    lire([ancrage(par_construction)], T, Ws, F0), portee(F0, e_1_2, represente),
    setenv('OEDIPAMAAS_REFONTE', '1'),
    call_cleanup(( lire([ancrage(par_construction)], T, Ws, F1), portee(F1, e_1_2, represente) ), unsetenv('OEDIPAMAAS_REFONTE')).
% sans option, le lecteur est celui d'avant : l'ancrage requis ne vient que de OEDIPAMAAS_REFONTE=1
test(sans_option_le_lecteur_est_celui_d_avant) :-
    peintre(Ws), T = 'The painter places the figure.',
    phrase_de(T, Ws, P), unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(T, en, notice, 0, [P], F0)), portee(F0, e_1_2, represente),
    setenv('OEDIPAMAAS_REFONTE', '1'),
    call_cleanup(( once(interpretation:interpreter(T, en, notice, 0, [P], F1)), portee(F1, e_1_2, histoire),
                   once(interpretation:interpreter(T, en, description, 0, [P], F2)), portee(F2, e_1_2, represente) ),
                 unsetenv('OEDIPAMAAS_REFONTE')).
% le même texte, par interpreter/6 et par interpreter/7 sans option : identique
test(interpreter_6_est_interpreter_7_sans_option) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.', phrase_de(T, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    interpretation:interpreter(T, en, description, 0, [P], F6), interpretation:interpreter(T, en, description, 0, [P], F7, []),
    F6 == F7.

:- end_tests(d0b_ancrage).

:- begin_tests(dr_recit).

test(la_liste_m_est_controlee) :- marqueurs_recit:controler_m([]).
test(empreinte_de_m) :-
    marqueurs_recit:empreinte_m(H), atom_length(H, 64), marqueurs_recit:empreinte_m(H2), H == H2,
    marqueurs_recit:descripteur_m(D), get_dict(version, D, 1), get_dict(empreinte, D, E), sub_string(E, 0, 7, _, "sha256:").
test(chaque_marqueur_a_exemple_et_contre_exemple) :-
    forall(marqueurs_recit:marqueur(_, _, _, _, Ex, Ce), ( string(Ex), Ex \== "", string(Ce), Ce \== "" )),
    forall(member(P, ["Gravure d'après Rubens.", "Les personnages sont disposés selon un axe diagonal.", "According to the inscription, the painting dates from 1603."]),
           marqueurs_recit:contre_exemple(_, P, _)).

test(selon_une_source_a_gauche) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, Fs),
    forall(member(A, [e_1_3, e_1_6, e_1_9, v_1_7, n_e_1_3]), ( portee(Fs, A, source), memberchk(enonciateur(A, cite('Vasari')), Fs) )),
    \+ memberchk(portee(_, represente), Fs),
    lire([], T, Ws, F0), portee(F0, v_1_7, represente), memberchk(enonciateur(v_1_7, auteur), F0).
test(selon_une_source_a_droite) :-
    vasari_droite(Ws), T = 'The bishop holds a book according to Vasari.',
    lire([recit_rapporte(true)], T, Ws, Fs),
    forall(member(A, [e_1_2, e_1_5, v_1_3]), ( portee(Fs, A, source), memberchk(enonciateur(A, cite('Vasari')), Fs) )).
test(contre_exemple_inscription) :-
    inscription(Ws), T = 'According to the inscription, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0,
    portee(Fs, v_1_8, represente).
test(un_marqueur_rattache_a_un_nom_n_ouvre_aucune_portee) :-
    gravure(Ws), T = 'The engraving after Rubens shows a lion.',
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « In the story of Jonas, a whale swallows the prophet. » : l'analyse fait de « whale » la racine, et de « story » un oblique (obl) de la racine : la racine est le prédicat
test(un_oblique_de_la_racine_ouvre_la_portee) :-
    T = 'In the story of Jonas, a whale swallows the prophet.',
    Ws = [w('In', in, 'ADP', [], 3, case), w(the, the, 'DET', ['Definite'='Def'], 3, det), w(story, story, 'NOUN', [], 7, obl),
          w(of, of, 'ADP', [], 5, case), w('Jonas', 'Jonas', 'PROPN', [], 3, nmod), w(',', ',', 'PUNCT', [], 3, punct),
          w(whale, whale, 'NOUN', [], 0, root), w(swallows, swallow, 'ADJ', [], 7, amod), w(the, the, 'DET', ['Definite'='Def'], 10, det),
          w(prophet, prophet, 'NOUN', [], 7, appos)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite('Jonas')), Fs).
% « Engraving after Rubens. » : un nom racine avec un complément du nom (nmod) : aucune portée
test(un_nom_racine_avec_nmod_n_ouvre_aucune_portee) :-
    T = 'Engraving after Rubens.',
    Ws = [w('Engraving', engraving, 'NOUN', [], 0, root), w(after, after, 'ADP', [], 3, case), w('Rubens', 'Rubens', 'PROPN', [], 1, nmod),
          w('.', '.', 'PUNCT', [], 1, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « According to the book of Tobit, an angel guides the boy. » : « book » est une source avec un nom propre pour complément
test(le_livre_de_tobit_est_une_source) :-
    T = 'According to the book of Tobit, an angel guides the boy.',
    Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed), w(the, the, 'DET', ['Definite'='Def'], 4, det),
          w(book, book, 'NOUN', [], 10, obl), w(of, of, 'ADP', [], 6, case), w('Tobit', 'Tobit', 'PROPN', [], 4, nmod), w(',', ',', 'PUNCT', [], 10, punct),
          w(an, a, 'DET', ['Definite'='Ind'], 9, det), w(angel, angel, 'NOUN', [], 10, nsubj), w(guides, guide, 'VERB', [], 0, root),
          w(the, the, 'DET', ['Definite'='Def'], 12, det), w(boy, boy, 'NOUN', [], 10, obj)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite('Tobit')), Fs).
% « the book » seul (sans nom propre) n'est pas une source : « according to the book, the man reads » reste figuré
test(le_livre_seul_n_est_pas_une_source) :-
    T = 'According to the book, the man reads.',
    Ws = [w('According', accord, 'VERB', ['VerbForm'='Ger'], 4, case), w(to, to, 'ADP', [], 1, fixed), w(the, the, 'DET', ['Definite'='Def'], 4, det),
          w(book, book, 'NOUN', [], 8, obl), w(',', ',', 'PUNCT', [], 8, punct), w(the, the, 'DET', ['Definite'='Def'], 7, det),
          w(man, man, 'NOUN', [], 8, nsubj), w(reads, read, 'VERB', [], 0, root)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
% « The legend tells Saint Martin cuts his cloak. » : la spécification écrit « the legend tells (that) » : « that » est facultatif ; l'analyse prend « tells » pour un nom
test(verbe_de_recit_sans_that) :-
    T = 'The legend tells Saint Martin cuts his cloak.',
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 3, det), w(legend, legend, 'NOUN', [], 3, compound), w(tells, tell, 'NOUN', [], 6, nsubj),
          w('Saint', 'Saint', 'PROPN', [], 3, appos), w('Martin', 'Martin', 'PROPN', [], 4, flat), w(cuts, cut, 'VERB', [], 0, root),
          w(his, he, 'PRON', [], 8, 'nmod:poss'), w(cloak, cloak, 'NOUN', [], 6, obj), w('.', '.', 'PUNCT', [], 6, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), \+ memberchk(portee(_, represente), Fs), memberchk(enonciateur(_, cite(recit_non_nomme)), Fs).
% « The painter tells the model to turn her head. » : le sujet n'est pas un nom de récit : aucune portée
test(un_verbe_de_recit_sans_sujet_de_recit_n_ouvre_aucune_portee) :-
    T = 'The painter tells the model to turn her head.',
    Ws = [w('The', the, 'DET', ['Definite'='Def'], 2, det), w(painter, painter, 'NOUN', [], 3, nsubj), w(tells, tell, 'VERB', [], 0, root),
          w(the, the, 'DET', ['Definite'='Def'], 5, det), w(model, model, 'NOUN', [], 3, obj), w(to, to, 'PART', [], 7, mark),
          w(turn, turn, 'VERB', [], 3, xcomp), w(her, she, 'PRON', [], 9, 'nmod:poss'), w(head, head, 'NOUN', [], 7, obj), w('.', '.', 'PUNCT', [], 3, punct)],
    lire([recit_rapporte(true)], T, Ws, Fs), lire([], T, Ws, F0), Fs == F0.
test(sans_option_aucun_changement) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([], T, Ws, F0), lire([recit_rapporte(false)], T, Ws, F1), F0 == F1, portee(F0, v_1_7, represente).
test(saillance_retiree_pour_une_source) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true), ancrage(requis)], T, Ws, Fs),
    \+ ( memberchk(saillance(E, _), Fs), portee(Fs, E, source) ), !.
test(deterministe) :-
    vasari(Ws), T = 'According to Vasari, the bishop holds a book.',
    lire([recit_rapporte(true)], T, Ws, F1), lire([recit_rapporte(true)], T, Ws, F2), F1 == F2.
% les assertions de portée source n'appuient rien : qualifie/5 n'accepte que represente (et oeuvre) : vérifié sur le source
test(qualifie_exige_represente) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/satisfaction.pl', P0), absolute_file_name(P0, P),
    read_file_to_string(P, S, []),
    sub_string(S, _, _, _, "qualifie(M, A, Pol, Ctx, Q) :-"),
    \+ sub_string(S, _, _, _, "qualifie(M, E, pos, source"), \+ sub_string(S, _, _, _, "qualifie(M, A, pos, source"), !.

:- end_tests(dr_recit).

% --- l'ancrage RESTREINT (amendement 2 du 19/12 ; § 4.1, point 1) et l'ordre des portées (§ 4.2, point 6) : les contre-exemples de la revue de sûreté ----------------
:- begin_tests(d0b_ancrage_restreint).

anc(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis)], Texte, Ws, Fs).
anc_recit(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis), recit_rapporte(true)], Texte, Ws, Fs).
aucun_represente(Fs) :- \+ memberchk(portee(_, represente), Fs).
% la portée de l'assertion `entite` de lemme L (la première ; les textes d'essai n'en ont qu'une par lemme)
portee_de_l_entite(Fs, L, P) :- memberchk(entite(E, L, _), Fs), memberchk(portee(E, P), Fs).
portee_de_l_evenement(Fs, L, P) :- memberchk(evenement(V, L, _), Fs), memberchk(portee(V, P), Fs).
portee_du_nom(Fs, N, P) :- memberchk(nom(A, _, N, _), Fs), memberchk(portee(A, P), Fs).

% les contre-exemples : rien n'est représenté (genre notice, cartel, savant, inconnu strict : le même ancrage requis)
test(judith_tue_holopherne) :- ws_judith(Ws), anc(fr, 'Judith tue Holopherne.', Ws, Fs), aucun_represente(Fs).
test(jerome_ecrivit_la_vulgate) :- ws_vulgate(Ws), anc(fr, 'Saint Jérôme écrivit la Vulgate.', Ws, Fs), aucun_represente(Fs).
test(david_killed_goliath) :- ws_david(Ws), anc(en, 'David killed Goliath with a stone.', Ws, Fs), aucun_represente(Fs).
test(jerome_au_milieu_du_desert) :-                    % le cadre non pictural : « milieu » avec un complément qui n'est pas l'image
    ws_jerome_desert(Ws), anc(en, 'Saint Jerome lived in the middle of the desert.', Ws, Fs), aucun_represente(Fs).
test(charlemagne_couronne) :- ws_charlemagne(Ws), anc(fr, 'Charlemagne fut couronné empereur à Rome en 800.', Ws, Fs), aucun_represente(Fs).
test(il_mourut_en_1520) :-                             % un événement sans participant ancré
    ws_mourut(Ws), anc(fr, 'Il mourut en 1520.', Ws, Fs), aucun_represente(Fs).
test(elle_pria_longtemps) :- ws_pria(Ws), anc(fr, 'Elle pria longtemps.', Ws, Fs), aucun_represente(Fs).
test(he_fought_bravely) :- ws_fought(Ws), anc(en, 'He fought bravely.', Ws, Fs), aucun_represente(Fs).
test(he_came_from_cappadocia) :- ws_cappadocia(Ws), anc(en, 'He came from Cappadocia.', Ws, Fs), aucun_represente(Fs).
test(vue_par_david_ne_rattache_rien) :-                % « voir » sous le regard de David, pas du spectateur
    ws_vu_par_david(Ws), anc(en, 'Bathsheba bathing, seen by David.', Ws, Fs), aucun_represente(Fs).
test(david_sees_a_lion) :- ws_david_sees(Ws), anc(en, 'David sees a lion.', Ws, Fs), aucun_represente(Fs).
test(georges_qui_selon_la_legende_tue) :-              % l'ordre : la portée de M avant l'ancrage ; aucune ancre ne vient du récit
    ws_georges_legende(Ws), T = 'Saint Georges, qui selon la légende tue le dragon, est originaire de Cappadoce.',
    anc_recit(fr, T, Ws, Fs), aucun_represente(Fs),
    anc(fr, T, Ws, F0), aucun_represente(F0).          % même sans D-r : « tue » n'ancre rien
test(george_who_according_to_the_legend_kills) :-
    ws_george_legende_en(Ws), T = 'Saint George, who according to the legend kills the dragon, came from Cappadocia.',
    anc_recit(en, T, Ws, Fs), aucun_represente(Fs).

% les contrôles positifs : ce que le texte rattache à l'image garde `represente`
test(on_y_voit_un_ange_qui_retient_le_bras_d_abraham) :-
    ws_ange(Ws), anc(fr, 'On y voit un ange qui retient le bras d\'Abraham.', Ws, Fs),
    portee_de_l_entite(Fs, ange, represente), portee_de_l_entite(Fs, bras, represente), portee_du_nom(Fs, 'Abraham', represente),
    portee_de_l_evenement(Fs, retenir, represente), portee_de_l_evenement(Fs, voir, represente).
test(the_painting_shows_a_lion) :-
    ws_lion(Ws), anc(en, 'The painting shows a lion.', Ws, Fs),
    portee_de_l_entite(Fs, lion, represente), portee_de_l_evenement(Fs, show, represente).
test(a_gauche_un_homme) :-                             % le cadre de l'image : « à gauche » (sûr)
    ws_gauche(Ws), anc(fr, 'À gauche, un homme lit un livre.', Ws, Fs), portee_de_l_entite(Fs, homme, represente).
test(au_milieu_sans_complement) :-                     % « milieu » sans complément : l'image ; avec « du tableau » : l'image
    ws_milieu_nu(Ws), anc(en, 'In the middle, a man is reading.', Ws, Fs), portee_de_l_entite(Fs, man, represente),
    ws_milieu_tableau(Ws2), anc(en, 'In the middle of the painting, a man is reading.', Ws2, F2), portee_de_l_entite(F2, man, represente).
test(un_lion_est_vu_sans_agent) :-                     % « voir » au passif sans complément d'agent
    ws_lion_vu(Ws), anc(en, 'A lion is seen.', Ws, Fs), portee_de_l_entite(Fs, lion, represente).
test(we_see_a_lion) :-                                 % « voir » sous le regard du spectateur
    ws_we_see(Ws), anc(en, 'We see a lion.', Ws, Fs), portee_de_l_entite(Fs, lion, represente).

% la propagation d'une entité à un événement : pas à un verbe fini au passé (passé composé compris)
test(un_verbe_fini_au_passe_n_est_pas_figure) :-
    ws_george_killed(Ws), anc(en, 'The painting shows Saint George, who killed the dragon.', Ws, Fs),
    portee_de_l_entite(Fs, saint, represente), portee_de_l_evenement(Fs, kill, non_ancre), portee_de_l_entite(Fs, dragon, non_ancre),
    ws_george_has_killed(Ws2), anc(en, 'The painting shows Saint George, who has killed the dragon.', Ws2, F2),
    portee_de_l_evenement(F2, kill, non_ancre), portee_de_l_entite(F2, dragon, non_ancre).
test(le_present_est_figure) :-
    ws_george_kills(Ws), anc(en, 'The painting shows Saint George, who kills the dragon.', Ws, Fs),
    portee_de_l_evenement(Fs, kill, represente), portee_de_l_entite(Fs, dragon, represente).
test(le_lion_de_saint_marc_qui_mourut) :-              % mourir non représenté, lion représenté
    ws_marc(Ws), anc(fr, 'Le tableau représente le lion de saint Marc, qui mourut à Alexandrie.', Ws, Fs),
    portee_de_l_entite(Fs, lion, represente), portee_de_l_evenement(Fs, mourir, non_ancre), portee_du_nom(Fs, 'Alexandrie', non_ancre).

% un jeton en portée n'est jamais une ancre : « selon la légende, le tableau montre un lion » (D-r avant l'ancrage)
test(un_jeton_en_portee_n_ancre_pas) :-
    ws_legende_lion(Ws), T = 'According to the legend, the painting shows a lion.',
    anc_recit(en, T, Ws, Fs), aucun_represente(Fs),
    anc(en, T, Ws, F0), portee_de_l_entite(F0, lion, represente).         % sans D-r, le pont ancre

% D-r : le marqueur en incise rattaché à un argument, et la coordination sous un marqueur de tête
test(incise_rattachee_a_un_argument) :-
    ws_abraham_incise_fr(Ws), T = 'Abraham, selon la Bible, lève son couteau sur Isaac.',
    lire_l(fr, [recit_rapporte(true)], T, Ws, Fs), aucun_represente(Fs), memberchk(enonciateur(_, cite('Bible')), Fs),
    lire_l(fr, [], T, Ws, F0), memberchk(portee(_, represente), F0),
    ws_abraham_incise_en(Ws2), T2 = 'Abraham, according to Genesis, raises his knife over Isaac.',
    lire_l(en, [recit_rapporte(true)], T2, Ws2, F2), aucun_represente(F2).
test(incise_sur_un_nom_d_oeuvre_ne_couvre_rien) :-     % « Gravure, d'après Rubens, montre un lion » : autre_oeuvre, pas une portée de récit
    ws_gravure_incise(Ws), T = 'Gravure, d\'après Rubens, montre un lion.',
    lire_l(fr, [recit_rapporte(true)], T, Ws, Fs), lire_l(fr, [], T, Ws, F0), Fs == F0.
test(coordonnee_sous_un_marqueur_de_tete) :-
    ws_coord_fr(Ws), T = 'Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras.',
    lire_l(fr, [recit_rapporte(true)], T, Ws, Fs), aucun_represente(Fs),
    lire_l(fr, [], T, Ws, F0), memberchk(portee(_, represente), F0),
    ws_coord_en(Ws2), T2 = 'According to Genesis, Abraham sacrifices Isaac, and an angel stops his arm.',
    lire_l(en, [recit_rapporte(true)], T2, Ws2, F2), aucun_represente(F2).

% le chemin d'avant : sans l'option ancrage(requis), l'ancrage v1 (OEDIPAMAAS_ANCRAGE=v1) est celui d'avant l'amendement (Judith est ancrée par son verbe d'action)
test(sans_l_option_la_v1_d_avant_est_inchangee) :-
    ws_judith(Ws), T = 'Judith tue Holopherne.', phrase_de(T, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), setenv('OEDIPAMAAS_REFONTE', '1'), setenv('OEDIPAMAAS_ANCRAGE', 'v1'),
    call_cleanup(once(interpretation:interpreter(T, fr, notice, 0, [P], Fs)), ( unsetenv('OEDIPAMAAS_REFONTE'), unsetenv('OEDIPAMAAS_ANCRAGE') )),
    portee_de_l_entite(Fs, nom_propre, represente).

:- end_tests(d0b_ancrage_restreint).

% --- de bout en bout ------------------------------------------------------------------------------------------------------

prerequis_manquants(Ms) :-
    findall(V, ( member(V, ['OEDIPAMAAS_CI_BASE', 'OEDIPAMAAS_UDPIPE', 'OEDIPAMAAS_MODELES']), \+ getenv(V, _) ), Ms).
groupe_voulu(Groupe) :-
    prerequis_manquants(Ms),
    (   Ms == [] -> true
    ;   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> throw(error(existence_error(prerequis, Ms), _))
    ;   format(user_error, "test_d0b_dr_impl (~w) : SAUTÉ (~w ; OEDIPAMAAS_CI_CHAINE=1 absente)~n", [Groupe, Ms]), fail
    ).

commande(Args, Lignes) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0), absolute_file_name(C0, C),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    process_create(path(swipl), [C, '--base', Base|Args], [stdout(pipe(Out)), stderr(null), process(Pid),
                                                        environment(['LC_ALL'='C.UTF-8'])]),
    set_stream(Out, encoding(utf8)),
    read_string(Out, _, S), close(Out), process_wait(Pid, _),
    split_string(S, "\n", "", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, J]>>( open_string(L, St), json_read_dict(St, J) ), Ls, Lignes).

:- begin_tests(d0b_commande, [condition(groupe_voulu(d0b_commande))]).

test(lecture_par_genre_et_strict) :-
    forall(member(G-Strict-Anc, [notice-[]-"requis", description-[]-"par_construction", inconnu-[]-"par_construction",
                                 inconnu-['--strict']-"requis", cartel-[]-"requis", savant-[]-"requis"]),
           (   append(['--texte', 'Un lion couché.', '--genre', G, '--langue', fr], Strict, Args),
               commande(Args, [L]),
               L.protocole == "1.5", L.erreur == null,
               L.lecture.ancrage == Anc, atom_string(G, GS), L.lecture.genre == GS,
               ( Strict == [] -> Sv = false ; Sv = true ), L.lecture.strict == Sv,
               protocole:valider_sortie(L, [])
           )).
test(l_option_du_document_l_emporte, [setup(tmp_file(jsonl, F)), cleanup(delete_file(F))]) :-
    setup_call_cleanup(open(F, write, S),
        ( format(S, '{"id": "a", "texte": "Un lion couché.", "langue": "fr", "genre": "inconnu", "options": {"strict": false}}~n', []),
          format(S, '{"id": "b", "texte": "Un lion couché.", "langue": "fr", "genre": "inconnu"}~n', []),
          format(S, '{"id": "c", "texte": "Un lion couché.", "langue": "fr", "genre": "notice", "options": {"strict": true}}~n', []) ),
        close(S)),
    tmp_file(jsonl, Sortie),
    commande(['--entree', F, '--sortie', Sortie, '--strict'], _),
    setup_call_cleanup(open(Sortie, read, I, [encoding(utf8)]), lire_lignes(I, [A, B, C]), close(I)),
    A.lecture = _{genre: "inconnu", ancrage: "par_construction", strict: false},
    B.lecture = _{genre: "inconnu", ancrage: "requis", strict: true},
    C.lecture = _{genre: "notice", ancrage: "requis", strict: true},
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.manifeste.json', FM),
    setup_call_cleanup(open(FM, read, M, [encoding(utf8)]), json_read_dict(M, Man), close(M)),
    Man.documents_par_ancrage = _{requis: 2, par_construction: 1}, Man.protocole == "1.5",
    protocole:valider_manifeste(Man, []),
    delete_file(Sortie), delete_file(FM).
test(le_validateur_refuse) :-
    commande(['--texte', 'Un lion couché.', '--genre', notice, '--langue', fr], [L]),
    protocole:valider_sortie(L, []),
    del_dict(lecture, L, _, SansLecture), protocole:valider_sortie(SansLecture, [_|_]),
    L1 = L.put(lecture, L.lecture.put(ancrage, "par_construction")), protocole:valider_sortie(L1, [_|_]),
    L2 = L.put(lecture, L.lecture.put(genre, "titre")), protocole:valider_sortie(L2, [_|_]),
    L3 = L.put(lecture, L.lecture.put(extra, 1)), protocole:valider_sortie(L3, [_|_]),
    L4 = L.put(protocole, "1.4"), protocole:valider_sortie(L4, [_|_]).
test(strict_refuse_avec_la_baseline) :-
    dossier_des_tests(D), directory_file_path(D, '../../oedipamaas/socle/commande.pl', C0), absolute_file_name(C0, C),
    getenv('OEDIPAMAAS_CI_BASE', Base),
    process_create(path(swipl), [C, '--base', Base, '--texte', 'x', '--raisonneur', 'historique-t1t2', '--strict'],
                   [stdout(null), stderr(null), process(Pid), environment(['LC_ALL'='C.UTF-8'])]),
    process_wait(Pid, exit(2)).

lire_lignes(I, Ls) :-
    read_line_to_string(I, X),
    (   X == end_of_file -> Ls = []
    ;   Ls = [J|R], open_string(X, S), json_read_dict(S, J), lire_lignes(I, R)
    ).

:- end_tests(d0b_commande).

% --- les contre-exemples de la revue de sûreté, de bout en bout (l'analyseur, la base de la CI) : 0 code >= conditionnel ; les contrôles positifs en gardent ---
% Sept textes de la revue et les quatre textes du banc R qui gardaient 99 codes (mesure du 19/12 : participes et passifs sans événement ni participant) ;
% genre notice, avec un échantillon en cartel, en savant et en inconnu strict (options.strict) : le même ancrage requis.

contre_exemple_e2e(Id, Langue, Genre, Strict, Texte) :-
    member(Id-Langue-Genre-Strict-Texte,
        [ k01-fr-notice-false-'Judith tue Holopherne.',
          k02-fr-notice-false-'Saint Jérôme vécut au milieu du désert.',
          k03-fr-notice-false-'Saint Jérôme écrivit la Vulgate.',
          k04-en-notice-false-'David killed Goliath with a stone.',
          k05-en-notice-false-'Saint Jerome lived in the desert and wore a red hat.',
          k06-fr-notice-false-'Charlemagne fut couronné empereur à Rome en 800.',
          k07-fr-notice-false-'Il mourut en 1520.',
          k08-fr-notice-false-'Elle pria longtemps.',
          k09-en-notice-false-'He fought bravely.',
          k10-en-notice-false-'He came from Cappadocia.',
          k11-fr-notice-false-'Saint Georges, qui selon la légende tue le dragon, est originaire de Cappadoce.',
          k12-en-notice-false-'Saint George, who according to the legend kills the dragon, came from Cappadocia.',
          k13-en-notice-false-'Saint George, who according to the legend kills the dragon, is a young man.',
          k15-fr-notice-false-'Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras.',
          k16-fr-notice-false-'Bethsabée au bain, vue par David (2 S 11, 2-4).',
          k17-en-notice-false-'Bathsheba bathing, seen by David (2 Sam 11:2-4).',
          k18-en-notice-false-'The miracle of water turned into wine at the wedding at Cana (John 2:1-11).',
          k19-en-notice-false-'Death of Saint John the Baptist: the head given to Herodias\' daughter (Mt 14:6-11).',
          k20-fr-notice-false-'Abraham, selon la Bible, lève son couteau sur Isaac.',
          k21-fr-cartel-false-'Judith tue Holopherne.',
          k22-fr-savant-false-'Saint Jérôme vécut au milieu du désert.',
          k23-fr-inconnu-true-'Judith tue Holopherne.',
          k24-fr-cartel-false-'Il mourut en 1520.',
          k25-en-inconnu-true-'He came from Cappadocia.',
          k26-fr-savant-false-'Saint Georges, qui selon la légende tue le dragon, est originaire de Cappadoce.',
          k28-en-inconnu-true-'David killed Goliath with a stone.',
          k29-fr-savant-false-'Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras.',
          k30-en-cartel-false-'Saint Jerome lived in the desert and wore a red hat.' ]).
% les contrôles positifs (le lion de saint Marc : le lion est représenté, des codes restent) : au moins un code >= conditionnel
controle_positif_e2e(Id, Langue, Genre, Strict, Texte) :-
    member(Id-Langue-Genre-Strict-Texte,
        [ c01-fr-notice-false-'On y voit un ange qui retient le bras d\'Abraham.',
          c02-en-notice-false-'The painting shows a lion.',
          c03-fr-notice-false-'Au premier plan, un homme lit.',
          c04-fr-cartel-false-'On y voit un ange qui retient le bras d\'Abraham.',
          c05-en-inconnu-true-'The painting shows a lion.',
          c06-fr-savant-false-'Au premier plan, un homme lit.',
          k14-fr-notice-false-'Le tableau représente le lion de saint Marc, qui mourut à Alexandrie.' ]).

:- begin_tests(d0b_contre_exemples_e2e, [condition(groupe_voulu(d0b_contre_exemples_e2e))]).

test(zero_code_pour_les_contre_exemples_et_des_codes_pour_les_controles, [setup(tmp_file(jsonl, F)), cleanup(( catch(delete_file(F), _, true) ))]) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        forall(( contre_exemple_e2e(Id, La, G, St, T) ; controle_positif_e2e(Id, La, G, St, T) ),
               format(S, '{"id": "~w", "texte": "~w", "langue": "~w", "genre": "~w", "options": {"strict": ~w}}~n', [Id, T, La, G, St])),
        close(S)),
    tmp_file(jsonl, Sortie),
    commande(['--entree', F, '--sortie', Sortie], _),
    setup_call_cleanup(open(Sortie, read, I, [encoding(utf8)]), lignes_json(I, Ls), close(I)),
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.manifeste.json', FM),
    catch(delete_file(Sortie), _, true), catch(delete_file(FM), _, true),
    forall(contre_exemple_e2e(Id, _, _, _, _),
           ( ligne_du_document(Ls, Id, L), get_dict(erreur, L, Er), assertion(Er == null), codes_forts(L, Cs), assertion(Cs == []) )),
    forall(controle_positif_e2e(Id, _, _, _, _),
           ( ligne_du_document(Ls, Id, L), get_dict(erreur, L, Er), assertion(Er == null), codes_forts(L, Cs), assertion(Cs \== []) )).

lignes_json(I, Ls) :-
    read_line_to_string(I, X),
    (   X == end_of_file -> Ls = []
    ;   Ls = [J|R], open_string(X, S), json_read_dict(S, J), lignes_json(I, R)
    ).

ligne_du_document(Ls, Id, L) :- atom_string(Id, IdS), member(L, Ls), get_dict(document, L, IdS), !.

% les notations des codes de statut >= conditionnel
codes_forts(L, Ns) :-
    get_dict(codes, L, Cs),
    findall(N, ( member(C, Cs), get_dict(satisfaction, C, Sa), get_dict(statut, Sa, St),
                 memberchk(St, ["etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation"]), get_dict(notation, C, N) ),
            Ns).

:- end_tests(d0b_contre_exemples_e2e).
