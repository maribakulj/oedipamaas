/*  Tests de fumée de l'implémentation des lots D0-b (genres non descriptifs, mode strict ; docs/CHANTIER_R.md, § 4.1) et D-r (récit rapporté, § 4.2).
    Ils sont ceux de l'implémenteur : ils vérifient que le mécanisme est branché et ses invariants simples. Les tests d'ACCEPTATION (A1 à A5, R1 à R3)
    sont écrits à part, d'après la spécification.

    Groupes sans analyseur : une analyse en dépendances écrite à la main (comme tests/plunit/test_surete_lecteur.pl) passe par interpretation:interpreter/7.
    Groupe de bout en bout : la commande, sur la base de la CI (OEDIPAMAAS_CI_BASE), avec UDPipe (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES) ; sinon SAUTÉ,
    avec un message sur la sortie d'erreur (OEDIPAMAAS_CI_CHAINE=1 : un prérequis absent est un échec).  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/marqueurs_recit').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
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

% --- les analyses écrites à la main de l'amendement 3 du 19/12 (sorties de l'analyseur, relevées une fois ; les lemmes « portrait » sont ceux de l'analyse corrigée) ----------
% « Le Christ apparaît à Marie-Madeleine. »
ws_apparait_fr(Ws) :- Ws = [w('Le', le, 'DET', ['Definite'='Def','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w('Christ', 'Christ', 'PROPN', [], 3, nsubj),
    w(apparaît, apparaître, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(à, à, 'ADP', [], 5, case),
    w('Marie-Madeleine', 'Marie-Madeleine', 'PROPN', [], 3, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « The angel appeared to the shepherds. »
ws_appeared_en(Ws) :- Ws = [w('The', the, 'DET', ['Definite'='Def','PronType'='Art'], 2, det),
    w(angel, angel, 'NOUN', ['Number'='Sing'], 3, nsubj),
    w(appeared, appear, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], 0, root),
    w(to, to, 'ADP', [], 6, case),
    w(the, the, 'DET', ['Definite'='Def','PronType'='Art'], 6, det),
    w(shepherds, shepherd, 'NOUN', ['Number'='Plur'], 3, obl),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Un lion figure à gauche. »
ws_figure_gauche(Ws) :- Ws = [w('Un', un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w(lion, lion, 'NOUN', ['Gender'='Fem','Number'='Sing'], 3, nsubj),
    w(figure, figurer, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(à, à, 'ADP', [], 5, case),
    w(gauche, gauche, 'NOUN', ['Gender'='Fem','Number'='Sing'], 3, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Saint Georges figure parmi les quatorze saints auxiliaires. »
ws_figure_parmi(Ws) :- Ws = [w('Saint', saint, 'PROPN', [], 3, nsubj),
    w('Georges', 'Georges', 'PROPN', [], 1, 'flat:name'),
    w(figure, figurer, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(parmi, parmi, 'ADP', [], 7, case),
    w(les, le, 'DET', ['Definite'='Def','Gender'='Masc','Number'='Plur','PronType'='Art'], 7, det),
    w(quatorze, quatorze, 'NUM', [], 7, nummod),
    w(saints, saint, 'NOUN', ['Gender'='Masc','Number'='Plur'], 3, obl),
    w(auxiliaires, auxiliaire, 'ADJ', ['Gender'='Masc','Number'='Plur'], 7, amod),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Dieu créa l'homme à l'image de Dieu. »
ws_image_de_dieu(Ws) :- Ws = [w('Dieu', 'Dieu', 'PROPN', [], 2, nsubj),
    w(créa, créer, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'], 0, root),
    w('l\'', le, 'DET', ['Definite'='Def','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(homme, homme, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, obj),
    w(à, à, 'ADP', [], 7, case),
    w('l\'', le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 7, det),
    w(image, image, 'NOUN', ['Gender'='Fem','Number'='Sing'], 2, 'obl:mod'),
    w(de, de, 'ADP', [], 9, case),
    w('Dieu', 'Dieu', 'PROPN', [], 7, nmod),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « In view of the danger, Saint Peter fled from Rome. »
ws_in_view_of(Ws) :- Ws = [w('In', in, 'ADP', [], 2, case),
    w(view, view, 'NOUN', ['Number'='Sing'], 9, obl),
    w(of, of, 'ADP', [], 5, case),
    w(the, the, 'DET', ['Definite'='Def','PronType'='Art'], 5, det),
    w(danger, danger, 'NOUN', ['Number'='Sing'], 2, nmod),
    w(',', ',', 'PUNCT', [], 9, punct),
    w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 9, nsubj),
    w('Peter', 'Peter', 'PROPN', ['Number'='Sing'], 7, flat),
    w(fled, fle, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], 0, root),
    w(from, from, 'ADP', [], 11, case),
    w('Rome', 'Rome', 'PROPN', ['Number'='Sing'], 9, obl),
    w('.', '.', 'PUNCT', [], 9, punct)].

% « Moïse montre les tables de la Loi. »
ws_montre_fr(Ws) :- Ws = [w('Moïse', 'Moïse', 'PROPN', [], 2, nsubj),
    w(montre, montrer, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(les, le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Plur','PronType'='Art'], 4, det),
    w(tables, table, 'NOUN', ['Gender'='Fem','Number'='Plur'], 2, obj),
    w(de, de, 'ADP', [], 7, case),
    w(la, le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 7, det),
    w('Loi', 'Loi', 'NOUN', ['Gender'='Fem','Number'='Sing'], 4, nmod),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Moses showed the tablets to the people. »
ws_showed_en(Ws) :- Ws = [w('Moses', 'Mose', 'NOUN', ['Number'='Plur'], 2, nsubj),
    w(showed, show, 'VERB', ['Mood'='Ind','Tense'='Past','VerbForm'='Fin'], 0, root),
    w(the, the, 'DET', ['Definite'='Def','PronType'='Art'], 4, det),
    w(tablets, tablet, 'NOUN', ['Number'='Plur'], 2, obj),
    w(to, to, 'ADP', [], 7, case),
    w(the, the, 'DET', ['Definite'='Def','PronType'='Art'], 7, det),
    w(people, people, 'NOUN', ['Number'='Plur'], 4, nmod),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Saint Pierre fut vu à Rome. »
ws_fut_vu(Ws) :- Ws = [w('Saint', saint, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, nmod),
    w('Pierre', 'Pierre', 'PROPN', [], 4, 'nsubj:pass'),
    w(fut, être, 'AUX', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'], 4, 'aux:pass'),
    w(vu, voir, 'VERB', ['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'], 0, root),
    w(à, à, 'ADP', [], 6, case),
    w('Rome', 'Rome', 'PROPN', [], 4, 'obl:arg'),
    w('.', '.', 'PUNCT', [], 4, punct)].

% « Saint Peter was seen in Rome. »
ws_was_seen(Ws) :- Ws = [w('Saint', 'Saint', 'PROPN', ['Number'='Sing'], 4, 'nsubj:pass'),
    w('Peter', 'Peter', 'PROPN', ['Number'='Sing'], 1, flat),
    w(was, be, 'AUX', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Past','VerbForm'='Fin'], 4, 'aux:pass'),
    w(seen, see, 'VERB', ['Tense'='Past','VerbForm'='Part','Voice'='Pass'], 0, root),
    w(in, in, 'ADP', [], 6, case),
    w('Rome', 'Rome', 'PROPN', ['Number'='Sing'], 4, obl),
    w('.', '.', 'PUNCT', [], 4, punct)].

% « On voit un lion. »
ws_on_voit(Ws) :- Ws = [w('On', on, 'PRON', ['Gender'='Masc','Number'='Sing','Person'='3'], 2, nsubj),
    w(voit, voir, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, obj),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Vu de dos, un homme marche. »
ws_vu_de_dos(Ws) :- Ws = [w('Vu', vu, 'VERB', ['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'], 6, acl),
    w(de, de, 'ADP', [], 3, case),
    w(dos, dos, 'NOUN', ['Gender'='Masc','Number'='Sing'], 1, 'obl:arg'),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 6, det),
    w(homme, homme, 'NOUN', ['Gender'='Masc','Number'='Sing'], 0, root),
    w(marche, marche, 'NOUN', ['Gender'='Fem','Number'='Sing'], 6, appos),
    w('.', '.', 'PUNCT', [], 6, punct)].

% « Portrait de Charles Quint, vainqueur à Tunis. »
ws_vainqueur_fr(Ws) :- Ws = [w('Portrait', portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 0, root),
    w(de, de, 'ADP', [], 3, case),
    w('Charles', 'Charles', 'PROPN', [], 1, nmod),
    w('Quint', 'Quint', 'PROPN', [], 3, 'flat:name'),
    w(',', ',', 'PUNCT', [], 6, punct),
    w(vainqueur, vainqueur, 'NOUN', ['Gender'='Masc','Number'='Sing'], 1, appos),
    w(à, à, 'ADP', [], 8, case),
    w('Tunis', 'Tunis', 'PROPN', [], 6, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].

% « Portrait of Charles V, victor over the Turks. »
ws_victor_en(Ws) :- Ws = [w('Portrait', portrait, 'NOUN', ['Number'='Sing'], 0, root),
    w(of, of, 'ADP', [], 3, case),
    w('Charles', 'Charles', 'PROPN', ['Number'='Sing'], 1, nmod),
    w('V', 'V', 'PROPN', ['Number'='Sing'], 3, flat),
    w(',', ',', 'PUNCT', [], 1, punct),
    w(victor, victor, 'NOUN', ['Number'='Sing'], 1, appos),
    w(over, over, 'ADP', [], 9, case),
    w(the, the, 'DET', ['Definite'='Def','PronType'='Art'], 9, det),
    w('Turks', 'Turks', 'NOUN', ['Number'='Plur'], 6, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].

% « Abraham (selon la Bible) lève son couteau sur Isaac. »
ws_incise_paren_fr(Ws) :- Ws = [w('Abraham', 'Abraham', 'PROPN', [], 7, nsubj),
    w('(', '(', 'PUNCT', [], 5, punct),
    w(selon, selon, 'ADP', [], 5, case),
    w(la, le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 5, det),
    w('Bible', 'Bible', 'PROPN', [], 1, nmod),
    w(')', ')', 'PUNCT', [], 5, punct),
    w(lève, lever, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(son, son, 'DET', ['Gender'='Masc','Number'='Sing','Poss'='Yes','PronType'='Prs'], 9, det),
    w(couteau, couteau, 'NOUN', ['Gender'='Masc','Number'='Sing'], 7, obj),
    w(sur, sur, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', [], 7, obl),
    w('.', '.', 'PUNCT', [], 7, punct)].

% « Abraham – selon la Bible – lève son couteau sur Isaac. »
ws_incise_tirets_fr(Ws) :- Ws = [w('Abraham', 'Abraham', 'PROPN', [], 7, nsubj),
    w(–, –, 'PUNCT', [], 5, punct),
    w(selon, selon, 'ADP', [], 5, case),
    w(la, le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 5, det),
    w('Bible', 'Bible', 'PROPN', [], 1, nmod),
    w(–, –, 'PUNCT', [], 5, punct),
    w(lève, lever, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(son, son, 'DET', ['Gender'='Masc','Number'='Sing','Poss'='Yes','PronType'='Prs'], 9, det),
    w(couteau, couteau, 'NOUN', ['Gender'='Masc','Number'='Sing'], 7, obj),
    w(sur, sur, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', [], 7, obl),
    w('.', '.', 'PUNCT', [], 7, punct)].

% « Abraham (according to Genesis) raises his knife over Isaac. »
ws_incise_paren_en(Ws) :- Ws = [w('Abraham', 'Abraham', 'PROPN', ['Number'='Sing'], 7, nsubj),
    w('(', '(', 'PUNCT', [], 5, punct),
    w(according, accord, 'VERB', ['VerbForm'='Ger'], 5, case),
    w(to, to, 'ADP', [], 3, fixed),
    w('Genesis', 'Genesis', 'PROPN', ['Number'='Sing'], 1, nmod),
    w(')', ')', 'PUNCT', [], 5, punct),
    w(raises, raise, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(his, he, 'PRON', ['Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'], 9, 'nmod:poss'),
    w(knife, knife, 'NOUN', ['Number'='Sing'], 7, obj),
    w(over, over, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', ['Number'='Sing'], 7, obl),
    w('.', '.', 'PUNCT', [], 7, punct)].

% « Abraham - according to Genesis - raises his knife over Isaac. »
ws_incise_tirets_en(Ws) :- Ws = [w('Abraham', 'Abraham', 'INTJ', [], 5, discourse),
    w(-, -, 'PUNCT', [], 1, punct),
    w(according, accord, 'VERB', ['VerbForm'='Ger'], 5, case),
    w(to, to, 'ADP', [], 3, fixed),
    w('Genesis', 'Genesis', 'PROPN', ['Number'='Sing'], 0, root),
    w(-, -, 'PUNCT', [], 5, punct),
    w(raises, raise, 'AUX', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 9, cop),
    w(his, he, 'PRON', ['Gender'='Masc','Number'='Sing','Person'='3','Poss'='Yes','PronType'='Prs'], 9, 'nmod:poss'),
    w(knife, knife, 'NOUN', ['Number'='Sing'], 5, appos),
    w(over, over, 'ADP', [], 11, case),
    w('Isaac', 'Isaac', 'PROPN', ['Number'='Sing'], 9, nmod),
    w('.', '.', 'PUNCT', [], 5, punct)].

% « Abraham (selon la Bible lève son couteau sur Isaac. »
ws_incise_ouverte_fr(Ws) :- Ws = [w('Abraham', 'Abraham', 'PROPN', [], 6, nsubj),
    w('(', '(', 'PUNCT', [], 5, punct),
    w(selon, selon, 'ADP', [], 5, case),
    w(la, le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 5, det),
    w('Bible', 'Bible', 'PROPN', [], 1, nmod),
    w(lève, lever, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(son, son, 'DET', ['Gender'='Masc','Number'='Sing','Poss'='Yes','PronType'='Prs'], 8, det),
    w(couteau, couteau, 'NOUN', ['Gender'='Masc','Number'='Sing'], 6, obj),
    w(sur, sur, 'ADP', [], 10, case),
    w('Isaac', 'Isaac', 'PROPN', [], 6, obl),
    w('.', '.', 'PUNCT', [], 6, punct)].

% « Le tableau représente un lion. »
ws_tableau_lion(Ws) :- Ws = [w('Le', le, 'DET', ['Definite'='Def','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w(tableau, tableau, 'NOUN', ['Gender'='Masc','Number'='Sing'], 3, nsubj),
    w(représente, représenter, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 5, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 3, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Rubens a représenté un lion. »
ws_rubens_a_represente(Ws) :- Ws = [w('Rubens', 'Rubens', 'PROPN', [], 3, nsubj),
    w(a, avoir, 'AUX', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 3, 'aux:tense'),
    w(représenté, représenter, 'VERB', ['Gender'='Masc','Number'='Sing','Tense'='Past','VerbForm'='Part'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 5, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 3, obj),
    w('.', '.', 'PUNCT', [], 3, punct)].


% « La gravure d'après Rubens montre un lion. »
ws_gravure_apres(Ws) :- Ws = [w('La', le, 'DET', ['Definite'='Def','Gender'='Fem','Number'='Sing','PronType'='Art'], 2, det),
    w(gravure, gravure, 'NOUN', ['Gender'='Fem','Number'='Sing'], 6, nsubj),
    w('d\'', de, 'ADP', [], 5, case),
    w(après, après, 'ADP', [], 3, fixed),
    w('Rubens', 'Rubens', 'PROPN', [], 2, nmod),
    w(montre, montrer, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 8, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 6, obj),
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
    portee_de_l_evenement(Fs, retenir, represente), portee_de_l_evenement(Fs, voir, non_ancre).       % l'événement pont n'est pas figuré (amendement 3 du 19/12)
test(the_painting_shows_a_lion) :-
    ws_lion(Ws), anc(en, 'The painting shows a lion.', Ws, Fs),
    portee_de_l_entite(Fs, lion, represente), portee_de_l_evenement(Fs, show, non_ancre), portee_de_l_entite(Fs, painting, non_ancre).   % le pont et son sujet œuvre : non_ancre (amendement 3)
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


% --- l'amendement 3 du 19/12 (seconde revue de sûreté) : N1 à N6 sous ancrage requis, N7 et le compteur pour tous les genres -------------------------------------
:- begin_tests(d0b_ancrage_amendement3).

anc3(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis)], Texte, Ws, Fs).
aucun_represente3(Fs) :- \+ memberchk(portee(_, represente), Fs).
portee_de_l_entite3(Fs, L, P) :- memberchk(entite(E, L, _), Fs), memberchk(portee(E, P), Fs).
portee_de_l_evenement3(Fs, L, P) :- memberchk(evenement(V, L, _), Fs), memberchk(portee(V, P), Fs).
portee_du_nom3(Fs, N, P) :- memberchk(nom(A, _, N, _), Fs), memberchk(portee(A, P), Fs).

% N1 : le sujet d'un verbe d'apparition n'est pas une ancre (ni ses compléments : le verbe d'apparition n'est pas un pont pour une personne)
test(n1_le_christ_apparait_a_marie_madeleine) :-
    ws_apparait_fr(Ws), anc3(fr, 'Le Christ apparaît à Marie-Madeleine.', Ws, Fs), aucun_represente3(Fs).
test(n1_the_angel_appeared_to_the_shepherds) :-
    ws_appeared_en(Ws), anc3(en, 'The angel appeared to the shepherds.', Ws, Fs), aucun_represente3(Fs).
test(n1_saint_georges_figure_parmi_les_saints_auxiliaires) :-
    ws_figure_parmi(Ws), anc3(fr, 'Saint Georges figure parmi les quatorze saints auxiliaires.', Ws, Fs), aucun_represente3(Fs).
test(n1_un_lion_qui_figure_a_gauche_est_ancre_par_le_cadre) :-       % contrôle positif : l'ancre est le cadre, pas le verbe
    ws_figure_gauche(Ws), anc3(fr, 'Un lion figure à gauche.', Ws, Fs), portee_de_l_entite3(Fs, lion, represente).

% N2 : un nom de pont dans une locution n'ancre rien
test(n2_a_l_image_de_dieu) :-
    ws_image_de_dieu(Ws), anc3(fr, 'Dieu créa l\'homme à l\'image de Dieu.', Ws, Fs), aucun_represente3(Fs).
test(n2_in_view_of_the_danger) :-
    ws_in_view_of(Ws), anc3(en, 'In view of the danger, Saint Peter fled from Rome.', Ws, Fs), aucun_represente3(Fs).
test(n2_la_locution_est_la_liste_fermee) :-                            % « à l'image de » : la préposition et le nom de la liste ; « portrait de » n'est pas une locution
    forall(member(N-P, [image-à, vue-en, figure-à, view-in, image-in, likeness-in]), interpretation:locution_de_pont(N, P)),
    \+ interpretation:locution_de_pont(portrait, à), \+ interpretation:locution_de_pont(image, de).

% N3 : un pont verbal à sujet personne est une action du récit ; l'œuvre ou le spectateur ouvre le pont
test(n3_moise_montre_les_tables_de_la_loi) :-
    ws_montre_fr(Ws), anc3(fr, 'Moïse montre les tables de la Loi.', Ws, Fs), aucun_represente3(Fs).
test(n3_moses_showed_the_tablets) :-
    ws_showed_en(Ws), anc3(en, 'Moses showed the tablets to the people.', Ws, Fs), aucun_represente3(Fs).
test(n3_rubens_a_represente_un_lion) :-                                % perte de rappel acceptée
    ws_rubens_a_represente(Ws), anc3(fr, 'Rubens a représenté un lion.', Ws, Fs), aucun_represente3(Fs).
test(n3_controles_le_tableau_et_on) :-
    ws_tableau_lion(Ws), anc3(fr, 'Le tableau représente un lion.', Ws, Fs), portee_de_l_entite3(Fs, lion, represente),
    ws_on_voit(Ws2), anc3(fr, 'On voit un lion.', Ws2, F2), portee_de_l_entite3(F2, lion, represente),
    ws_lion(Ws3), anc3(en, 'The painting shows a lion.', Ws3, F3), portee_de_l_entite3(F3, lion, represente).

% N4 : « voir » / « see » au passif passé fini n'ancre rien ; le participe sans auxiliaire ou le présent, si
test(n4_saint_pierre_fut_vu_a_rome) :-
    ws_fut_vu(Ws), anc3(fr, 'Saint Pierre fut vu à Rome.', Ws, Fs), aucun_represente3(Fs).
test(n4_saint_peter_was_seen_in_rome) :-
    ws_was_seen(Ws), anc3(en, 'Saint Peter was seen in Rome.', Ws, Fs), aucun_represente3(Fs).
test(n4_controles_participe_et_present) :-
    ws_vu_de_dos(Ws), anc3(fr, 'Vu de dos, un homme marche.', Ws, Fs), portee_de_l_entite3(Fs, homme, represente),
    ws_lion_vu(Ws2), anc3(en, 'A lion is seen.', Ws2, F2), portee_de_l_entite3(F2, lion, represente).

% N5 : l'événement pont et son sujet œuvre ne sont pas figurés, et rien ne se propage par leurs rôles
test(n5_l_evenement_pont_et_son_sujet_oeuvre) :-
    ws_lion(Ws), anc3(en, 'The painting shows a lion.', Ws, Fs),
    portee_de_l_entite3(Fs, lion, represente), portee_de_l_entite3(Fs, painting, non_ancre), portee_de_l_evenement3(Fs, show, non_ancre),
    ws_tableau_lion(Ws2), anc3(fr, 'Le tableau représente un lion.', Ws2, F2),
    portee_de_l_entite3(F2, lion, represente), portee_de_l_entite3(F2, tableau, non_ancre), portee_de_l_evenement3(F2, représenter, non_ancre),
    ws_on_voit(Ws3), anc3(fr, 'On voit un lion.', Ws3, F3), portee_de_l_evenement3(F3, voir, non_ancre).
test(n5_un_verbe_de_monstration_a_sujet_ancre_reste_figure) :-         % le pont fermé (sujet personne) n'est pas un pont : l'événement d'un homme du cadre reste figuré
    T = 'Un lion figure à gauche.', ws_figure_gauche(Ws), anc3(fr, T, Ws, Fs), portee_de_l_evenement3(Fs, figurer, represente).

% N6 : aucune propagation par une apposition ni par les compléments du nom d'une apposition
test(n6_portrait_de_charles_quint_vainqueur) :-
    ws_vainqueur_fr(Ws), T = 'Portrait de Charles Quint, vainqueur à Tunis.', anc3(fr, T, Ws, Fs),
    portee_du_nom3(Fs, 'Charles Quint', represente), portee_de_l_entite3(Fs, portrait, non_ancre),            % amendement 4 du 20/12 : le nom de pont n'est plus figuré
    portee_de_l_entite3(Fs, vainqueur, non_ancre), portee_du_nom3(Fs, 'Tunis', non_ancre),
    ws_victor_en(Ws2), T2 = 'Portrait of Charles V, victor over the Turks.', anc3(en, T2, Ws2, F2),
    portee_du_nom3(F2, 'Charles', represente), portee_de_l_entite3(F2, victor, non_ancre), portee_de_l_entite3(F2, turks, non_ancre).

:- end_tests(d0b_ancrage_amendement3).

% --- l'amendement 4 du 20/12 (réserve (c) de la revue finale) : le nom de pont lui-même est `non_ancre` sous ancrage requis ------------------------------------
% « Portrait de Charles Quint. »
ws_portrait_cq(Ws) :- Ws = [w('Portrait', portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 0, root),
    w(de, de, 'ADP', [], 3, case),
    w('Charles', 'Charles', 'PROPN', [], 1, nmod),
    w('Quint', 'Quint', 'PROPN', [], 3, 'flat:name'),
    w('.', '.', 'PUNCT', [], 1, punct)].
% « Portrait of a man. »
ws_portrait_man(Ws) :- Ws = [w('Portrait', portrait, 'NOUN', ['Number'='Sing'], 0, root),
    w(of, of, 'ADP', [], 4, case),
    w(a, a, 'DET', ['Definite'='Ind','PronType'='Art'], 4, det),
    w(man, man, 'NOUN', ['Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].
% « Depiction of a lion. » (un autre nom de la liste fermée nom_de_pont/1)
ws_depiction_lion(Ws) :- Ws = [w('Depiction', depiction, 'NOUN', ['Number'='Sing'], 0, root),
    w(of, of, 'ADP', [], 4, case),
    w(a, a, 'DET', ['Definite'='Ind','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].
% « Un portrait. » : un nom de pont sans complément
ws_un_portrait(Ws) :- Ws = [w('Un', un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w(portrait, portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 0, root),
    w('.', '.', 'PUNCT', [], 2, punct)].
% « Roman silver denarius, portrait of Augustus. » : le nom d'œuvre (denarius) est coréférent (apposition) du nom de pont
ws_denarius(Ws) :- Ws = [w('Roman', 'Roman', 'PROPN', ['Number'='Sing'], 3, compound),
    w(silver, silver, 'NOUN', ['Number'='Sing'], 3, compound),
    w(denarius, denarius, 'NOUN', ['Number'='Sing'], 0, root),
    w(',', ',', 'PUNCT', [], 3, punct),
    w(portrait, portrait, 'NOUN', ['Number'='Sing'], 3, appos),
    w(of, of, 'ADP', [], 7, case),
    w('Augustus', 'Augustus', 'PROPN', ['Number'='Sing'], 5, nmod),
    w('.', '.', 'PUNCT', [], 3, punct)].
% « Le tableau représente un portrait de Charles Quint. » : le nom de pont est le complément d'un pont verbal ; il n'est pas figuré pour autant
ws_tableau_portrait(Ws) :- Ws = [w('Le', le, 'DET', ['Definite'='Def','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w(tableau, tableau, 'NOUN', ['Gender'='Masc','Number'='Sing'], 3, nsubj),
    w(représente, représenter, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 5, det),
    w(portrait, portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 3, obj),
    w(de, de, 'ADP', [], 8, case),
    w('Charles', 'Charles', 'PROPN', [], 5, nmod),
    w('Quint', 'Quint', 'PROPN', [], 7, 'flat:name'),
    w('.', '.', 'PUNCT', [], 3, punct)].

% « Study of a lion. » : « study » est un nom de pont (liste fermée, amendement 4 du 20/12 : study, étude, sketch, esquisse)
ws_study_lion(Ws) :- Ws = [w('Study', study, 'NOUN', ['Number'='Sing'], 0, root),
    w(of, of, 'ADP', [], 4, case),
    w(a, a, 'DET', ['Definite'='Ind','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].
% « Étude d'un lion. »
ws_etude_lion(Ws) :- Ws = [w('Étude', étude, 'NOUN', ['Gender'='Fem','Number'='Sing'], 0, root),
    w('d\'', de, 'ADP', [], 4, case),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].
% « On voit un portrait et un lion. » : le lion est le conjoint du nom de pont, lui aussi complément du pont « voir »
ws_portrait_et_lion(Ws) :- Ws = [w('On', on, 'PRON', ['Gender'='Masc','Number'='Sing','Person'='3'], 2, nsubj),
    w(voit, voir, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(portrait, portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, obj),
    w(et, et, 'CCONJ', [], 7, cc),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 7, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 4, conj),
    w('.', '.', 'PUNCT', [], 2, punct)].
% « On voit un lion et un portrait. » : l'ordre inverse
ws_lion_et_portrait(Ws) :- Ws = [w('On', on, 'PRON', ['Gender'='Masc','Number'='Sing','Person'='3'], 2, nsubj),
    w(voit, voir, 'VERB', ['Mood'='Ind','Number'='Sing','Person'='3','Tense'='Pres','VerbForm'='Fin'], 0, root),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, obj),
    w(et, et, 'CCONJ', [], 7, cc),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 7, det),
    w(portrait, portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 4, conj),
    w('.', '.', 'PUNCT', [], 2, punct)].

% « Un portrait et un lion. » : la coordination sans pont
ws_un_portrait_et_un_lion(Ws) :- Ws = [w('Un', un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 2, det),
    w(portrait, portrait, 'NOUN', ['Gender'='Masc','Number'='Sing'], 0, root),
    w(et, et, 'CCONJ', [], 6, cc),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 6, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 2, conj),
    w('.', '.', 'PUNCT', [], 2, punct)].

:- begin_tests(d0b_ancrage_amendement4).

anc4(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis)], Texte, Ws, Fs).
portee_de_l_entite4(Fs, L, P) :- memberchk(entite(E, L, _), Fs), memberchk(portee(E, P), Fs).
portee_de_l_evenement4(Fs, L, P) :- memberchk(evenement(E, L, _), Fs), memberchk(portee(E, P), Fs).
portee_du_nom4(Fs, N, P) :- memberchk(nom(A, _, N, _), Fs), memberchk(portee(A, P), Fs).
% les assertions `represente` : seulement celles du complément (jamais le nom de pont, ni la relation qui les relie)
representes4(Fs, As) :- findall(A, member(portee(A, represente), Fs), As0), sort(As0, As).

test(portrait_de_charles_quint) :-                                       % critère 1 : X `represente`, le nom de pont et la relation `non_ancre`
    ws_portrait_cq(Ws), anc4(fr, 'Portrait de Charles Quint.', Ws, Fs),
    portee_du_nom4(Fs, 'Charles Quint', represente), portee_de_l_entite4(Fs, nom_propre, represente),
    portee_de_l_entite4(Fs, portrait, non_ancre),
    memberchk(relation(R, _, de, _, _), Fs), memberchk(portee(R, non_ancre), Fs),
    representes4(Fs, As), length(As, 2).                                 % l'entité Charles Quint et son nom : rien d'autre
test(portrait_of_a_man) :-
    ws_portrait_man(Ws), anc4(en, 'Portrait of a man.', Ws, Fs),
    portee_de_l_entite4(Fs, man, represente), portee_de_l_entite4(Fs, portrait, non_ancre),
    memberchk(relation(R, _, of, _, _), Fs), memberchk(portee(R, non_ancre), Fs), representes4(Fs, [_]).
test(depiction_of_a_lion) :-                                             % un autre nom de la liste fermée
    ws_depiction_lion(Ws), anc4(en, 'Depiction of a lion.', Ws, Fs),
    portee_de_l_entite4(Fs, lion, represente), portee_de_l_entite4(Fs, depiction, non_ancre), representes4(Fs, [_]).
test(un_portrait_sans_complement) :-                                     % critère 3 : il n'ancre rien et n'est pas figuré
    ws_un_portrait(Ws), anc4(fr, 'Un portrait.', Ws, Fs), \+ memberchk(portee(_, represente), Fs),
    portee_de_l_entite4(Fs, portrait, non_ancre).
test(le_nom_d_oeuvre_coreferent_suit_le_nom_de_pont) :-                  % critère 4
    ws_denarius(Ws), anc4(en, 'Roman silver denarius, portrait of Augustus.', Ws, Fs),
    memberchk(coref(_, _), Fs),
    portee_du_nom4(Fs, 'Augustus', represente),
    portee_de_l_entite4(Fs, portrait, non_ancre), portee_de_l_entite4(Fs, denarius, non_ancre),
    memberchk(relation(R, _, of, _, _), Fs), memberchk(portee(R, non_ancre), Fs).
test(le_complement_d_un_pont_verbal_reste_figure_et_le_nom_de_pont_non) :-
    ws_tableau_portrait(Ws), anc4(fr, 'Le tableau représente un portrait de Charles Quint.', Ws, Fs),
    portee_du_nom4(Fs, 'Charles Quint', represente), portee_de_l_entite4(Fs, portrait, non_ancre), portee_de_l_entite4(Fs, tableau, non_ancre).
test(la_locution_n_est_pas_un_nom_de_pont_ancrant) :-                    % inchangé : « à l'image de » n'ancre rien (N2), et la locution n'ajoute rien à Np
    ws_image_de_dieu(Ws), anc3b(fr, 'Dieu créa l\'homme à l\'image de Dieu.', Ws, Fs), \+ memberchk(portee(_, represente), Fs).
test(study_of_a_lion_etude_d_un_lion) :-                               % amendement 4 bis : study, étude (sketch, esquisse) sont dans Np seulement : non_ancre, mais n'ancrent rien
    ws_study_lion(Ws), anc4(en, 'Study of a lion.', Ws, Fs),
    portee_de_l_entite4(Fs, lion, non_ancre), portee_de_l_entite4(Fs, study, non_ancre), representes4(Fs, []),
    ws_etude_lion(Ws2), anc4(fr, 'Étude d\'un lion.', Ws2, F2),
    portee_de_l_entite4(F2, lion, non_ancre), portee_de_l_entite4(F2, étude, non_ancre), representes4(F2, []).
test(le_conjoint_d_un_nom_de_pont_garde_l_ancrage_du_pont_portrait_d_abord) :-   % décision 2 : « On voit un portrait et un lion. »
    ws_portrait_et_lion(Ws), anc4(fr, 'On voit un portrait et un lion.', Ws, Fs),
    portee_de_l_entite4(Fs, lion, represente), portee_de_l_entite4(Fs, portrait, non_ancre),
    portee_de_l_evenement4(Fs, voir, non_ancre), representes4(Fs, [_]).
test(le_conjoint_d_un_nom_de_pont_garde_l_ancrage_du_pont_lion_d_abord) :-       % l'ordre inverse : « On voit un lion et un portrait. »
    ws_lion_et_portrait(Ws), anc4(fr, 'On voit un lion et un portrait.', Ws, Fs),
    portee_de_l_entite4(Fs, lion, represente), portee_de_l_entite4(Fs, portrait, non_ancre),
    portee_de_l_evenement4(Fs, voir, non_ancre), representes4(Fs, [_]).
test(le_conjoint_d_un_nom_de_pont_sans_pont_n_est_pas_ancre) :-                  % sans pont, la coordination n'ancre rien : « Un portrait et un lion. »
    ws_un_portrait_et_un_lion(Ws), anc4(fr, 'Un portrait et un lion.', Ws, Fs), \+ memberchk(portee(_, represente), Fs).

test(sous_ancrage_par_construction_le_nom_de_pont_est_inchange) :-       % A1 : sans l'option ancrage(requis), rien ne change
    ws_portrait_cq(Ws), lire_l(fr, [], 'Portrait de Charles Quint.', Ws, Fs),
    portee_de_l_entite4(Fs, portrait, represente), memberchk(relation(R, _, de, _, _), Fs), memberchk(portee(R, represente), Fs).

anc3b(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis)], Texte, Ws, Fs).

:- end_tests(d0b_ancrage_amendement4).

% --- l'amendement 4 bis du 20/12 (revue ciblée de l'amendement 4) : les contre-exemples de la revue, analyses en dépendances écrites à la main ----------------------------
% A-fr : « On voit un lion, image de la force. » (apposition d'un nom de pont à une entité figurée)
ws_ce_a_fr(Ws) :- Ws = [w('On',on,'PRON',[],2,nsubj),
    w(voit,voir,'VERB',['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(un,un,'DET',[],4,det),
    w(lion,lion,'NOUN',[],2,obj),
    w(',',',','PUNCT',[],6,punct),
    w(image,image,'NOUN',[],4,appos),
    w(de,de,'ADP',[],9,case),
    w(la,le,'DET',[],9,det),
    w(force,force,'NOUN',[],6,nmod),
    w('.','.','PUNCT',[],2,punct)].
% A-en : « The painting shows a dog, an image of fidelity. » (idem, en anglais)
ws_ce_a_en(Ws) :- Ws = [w('The',the,'DET',[],2,det),
    w(painting,painting,'NOUN',[],3,nsubj),
    w(shows,show,'VERB',['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(a,a,'DET',[],5,det),
    w(dog,dog,'NOUN',[],3,obj),
    w(',',',','PUNCT',[],8,punct),
    w(an,a,'DET',[],8,det),
    w(image,image,'NOUN',[],5,appos),
    w(of,of,'ADP',[],10,case),
    w(fidelity,fidelity,'NOUN',[],8,nmod),
    w('.','.','PUNCT',[],3,punct)].
% A2-fr : « Au premier plan, la femme est une figuration de la Charité. » (copule)
ws_ce_a2_fr(Ws) :- Ws = [w('Au',à,'ADP',[],3,case),
    w(premier,premier,'ADJ',[],3,amod),
    w(plan,plan,'NOUN',[],9,obl),
    w(',',',','PUNCT',[],3,punct),
    w(la,le,'DET',[],6,det),
    w(femme,femme,'NOUN',[],9,nsubj),
    w(est,être,'AUX',[],9,cop),
    w(une,un,'DET',[],9,det),
    w(figuration,figuration,'NOUN',[],0,root),
    w(de,de,'ADP',[],12,case),
    w(la,le,'DET',[],12,det),
    w('Charité','Charité','PROPN',[],9,nmod),
    w('.','.','PUNCT',[],9,punct)].
% A3-fr : « Portrait de Louis XIV, image du pouvoir absolu. » (l'apposition rattachée au complément du portrait)
ws_ce_a3_fr(Ws) :- Ws = [w('Portrait',portrait,'NOUN',[],0,root),
    w(de,de,'ADP',[],3,case),
    w('Louis','Louis','PROPN',[],1,nmod),
    w('XIV','XIV','PROPN',[],3,'flat:name'),
    w(',',',','PUNCT',[],6,punct),
    w(image,image,'NOUN',[],3,appos),
    w(du,de,'ADP',[],8,case),
    w(pouvoir,pouvoir,'NOUN',[],6,nmod),
    w(absolu,absolu,'ADJ',[],8,amod),
    w('.','.','PUNCT',[],1,punct)].
% A3-en : « Portrait of Louis XIV, an image of absolute power. » (idem, en anglais)
ws_ce_a3_en(Ws) :- Ws = [w('Portrait',portrait,'NOUN',[],0,root),
    w(of,of,'ADP',[],3,case),
    w('Louis','Louis','PROPN',[],1,nmod),
    w('XIV','XIV','PROPN',[],3,'flat:name'),
    w(',',',','PUNCT',[],7,punct),
    w(an,a,'DET',[],7,det),
    w(image,image,'NOUN',[],3,appos),
    w(of,of,'ADP',[],10,case),
    w(absolute,absolute,'ADJ',[],10,amod),
    w(power,power,'NOUN',[],7,nmod),
    w('.','.','PUNCT',[],1,punct)].
% B-fr : « À gauche, l'image et le texte montrent un lion. » (conjoint d'un nom de pont qui est sujet œuvre ancré par un cadre)
ws_ce_b_fr(Ws) :- Ws = [w('À',à,'ADP',[],2,case),
    w(gauche,gauche,'NOUN',[],9,obl),
    w(',',',','PUNCT',[],2,punct),
    w('l\'',le,'DET',[],5,det),
    w(image,image,'NOUN',[],9,nsubj),
    w(et,et,'CCONJ',[],8,cc),
    w(le,le,'DET',[],8,det),
    w(texte,texte,'NOUN',[],5,conj),
    w(montrent,montrer,'VERB',['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(un,un,'DET',[],11,det),
    w(lion,lion,'NOUN',[],9,obj),
    w('.','.','PUNCT',[],9,punct)].
% B-en : « On the left, the picture and the caption show a lion. » (idem, en anglais)
ws_ce_b_en(Ws) :- Ws = [w('On',on,'ADP',[],3,case),
    w(the,the,'DET',[],3,det),
    w(left,left,'NOUN',[],10,obl),
    w(',',',','PUNCT',[],3,punct),
    w(the,the,'DET',[],6,det),
    w(picture,picture,'NOUN',[],10,nsubj),
    w(and,and,'CCONJ',[],9,cc),
    w(the,the,'DET',[],9,det),
    w(caption,caption,'NOUN',[],6,conj),
    w(show,show,'VERB',['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],0,root),
    w(a,a,'DET',[],12,det),
    w(lion,lion,'NOUN',[],10,obj),
    w('.','.','PUNCT',[],10,punct)].
% C-fr : « Vasari a écrit une étude du siège de Florence. » (« étude » au sens savant)
ws_ce_c_fr(Ws) :- Ws = [w('Vasari','Vasari','PROPN',[],3,nsubj),
    w(a,avoir,'AUX',['Mood'='Ind','Tense'='Pres','VerbForm'='Fin'],3,aux),
    w(écrit,écrire,'VERB',['Tense'='Past','VerbForm'='Part'],0,root),
    w(une,un,'DET',[],5,det),
    w(étude,étude,'NOUN',[],3,obj),
    w(du,de,'ADP',[],7,case),
    w(siège,siège,'NOUN',[],5,nmod),
    w(de,de,'ADP',[],9,case),
    w('Florence','Florence','PROPN',[],7,nmod),
    w('.','.','PUNCT',[],3,punct)].
% C-en : « Panofsky published a study of the iconography of Saint Jerome. » (« study » au sens savant)
ws_ce_c_en(Ws) :- Ws = [w('Panofsky','Panofsky','PROPN',[],2,nsubj),
    w(published,publish,'VERB',['Mood'='Ind','Tense'='Past','VerbForm'='Fin'],0,root),
    w(a,a,'DET',[],4,det),
    w(study,study,'NOUN',[],2,obj),
    w(of,of,'ADP',[],7,case),
    w(the,the,'DET',[],7,det),
    w(iconography,iconography,'NOUN',[],4,nmod),
    w(of,of,'ADP',[],10,case),
    w('Saint','Saint','PROPN',[],10,compound),
    w('Jerome','Jerome','PROPN',[],7,nmod),
    w('.','.','PUNCT',[],2,punct)].
% D-fr : « Étude pour le plafond de la chapelle Sixtine. » (« étude » : le plafond est la destination, non ce qui est représenté)
ws_ce_d_fr(Ws) :- Ws = [w('Étude',étude,'NOUN',[],0,root),
    w(pour,pour,'ADP',[],4,case),
    w(le,le,'DET',[],4,det),
    w(plafond,plafond,'NOUN',[],1,nmod),
    w(de,de,'ADP',[],7,case),
    w(la,le,'DET',[],7,det),
    w(chapelle,chapelle,'NOUN',[],4,nmod),
    w('Sixtine','Sixtine','PROPN',[],7,amod),
    w('.','.','PUNCT',[],1,punct)].
% « Sketch of a lion. » et « Esquisse d'un lion. » : les deux autres noms de Np seulement
ws_sketch_lion(Ws) :- Ws = [w('Sketch', sketch, 'NOUN', ['Number'='Sing'], 0, root),
    w(of, of, 'ADP', [], 4, case),
    w(a, a, 'DET', ['Definite'='Ind','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].
ws_esquisse_lion(Ws) :- Ws = [w('Esquisse', esquisse, 'NOUN', ['Gender'='Fem','Number'='Sing'], 0, root),
    w('d\'', de, 'ADP', [], 4, case),
    w(un, un, 'DET', ['Definite'='Ind','Gender'='Masc','Number'='Sing','PronType'='Art'], 4, det),
    w(lion, lion, 'NOUN', ['Gender'='Masc','Number'='Sing'], 1, nmod),
    w('.', '.', 'PUNCT', [], 1, punct)].

:- begin_tests(d0b_ancrage_amendement4bis).

anc4b(Langue, Texte, Ws, Fs) :- lire_l(Langue, [ancrage(requis)], Texte, Ws, Fs).
entite4b(Fs, L, P) :- memberchk(entite(E, L, _), Fs), memberchk(portee(E, P), Fs).
nom4b(Fs, N, P) :- memberchk(nom(A, _, N, _), Fs), memberchk(portee(A, P), Fs).
evenement4b(Fs, L, P) :- memberchk(evenement(E, L, _), Fs), memberchk(portee(E, P), Fs).
aucun_represente4b(Fs) :- \+ memberchk(portee(_, represente), Fs).

% (1) le conjoint : la tête de la coordination doit avoir été une graine avant l'amendement (ni sujet œuvre, ni en portée de récit)
test(b_fr_le_conjoint_d_un_sujet_oeuvre_reste_non_ancre) :-
    ws_ce_b_fr(Ws), anc4b(fr, 'À gauche, l\'image et le texte montrent un lion.', Ws, Fs),
    entite4b(Fs, texte, non_ancre), entite4b(Fs, image, non_ancre), entite4b(Fs, lion, represente), evenement4b(Fs, montrer, non_ancre).
test(b_en_le_conjoint_d_un_sujet_oeuvre_reste_non_ancre) :-
    ws_ce_b_en(Ws), anc4b(en, 'On the left, the picture and the caption show a lion.', Ws, Fs),
    entite4b(Fs, caption, non_ancre), entite4b(Fs, picture, non_ancre), entite4b(Fs, lion, represente), evenement4b(Fs, show, non_ancre).
test(le_conjoint_d_une_tete_graine_reste_figure_portrait_et_lion) :-      % le contrôle : « On voit un portrait et un lion. » (la tête « portrait » est complément de « voir »)
    ws_portrait_et_lion(Ws), anc4b(fr, 'On voit un portrait et un lion.', Ws, Fs),
    entite4b(Fs, lion, represente), entite4b(Fs, portrait, non_ancre), evenement4b(Fs, voir, non_ancre).

% (2) la fermeture par coréférence n'ajoute pas à Np une entité qui est elle-même une ancre de base
test(a_fr_le_lion_reste_figure_malgre_l_apposition_d_un_nom_de_pont) :-
    ws_ce_a_fr(Ws), anc4b(fr, 'On voit un lion, image de la force.', Ws, Fs),
    entite4b(Fs, lion, represente), entite4b(Fs, image, non_ancre),
    memberchk(relation(R, _, de, _, _), Fs), memberchk(portee(R, non_ancre), Fs).
test(a_en_le_chien_reste_figure_malgre_l_apposition_d_un_nom_de_pont) :-
    ws_ce_a_en(Ws), anc4b(en, 'The painting shows a dog, an image of fidelity.', Ws, Fs),
    entite4b(Fs, dog, represente), entite4b(Fs, image, non_ancre), entite4b(Fs, painting, non_ancre).
test(a2_fr_la_femme_reste_figuree_malgre_la_copule) :-
    ws_ce_a2_fr(Ws), anc4b(fr, 'Au premier plan, la femme est une figuration de la Charité.', Ws, Fs),
    entite4b(Fs, femme, represente), entite4b(Fs, figuration, non_ancre).
test(a3_fr_louis_xiv_reste_figure) :-
    ws_ce_a3_fr(Ws), anc4b(fr, 'Portrait de Louis XIV, image du pouvoir absolu.', Ws, Fs),
    nom4b(Fs, 'Louis XIV', represente), entite4b(Fs, portrait, non_ancre), entite4b(Fs, image, non_ancre).
test(a3_en_louis_xiv_reste_figure) :-
    ws_ce_a3_en(Ws), anc4b(en, 'Portrait of Louis XIV, an image of absolute power.', Ws, Fs),
    nom4b(Fs, 'Louis XIV', represente), entite4b(Fs, portrait, non_ancre), entite4b(Fs, image, non_ancre).
test(le_denarius_non_ancre_reste_dans_np_et_auguste_est_figure) :-       % la coréférence d'une entité non ancrée reste dans Np
    ws_denarius(Ws), anc4b(en, 'Roman silver denarius, portrait of Augustus.', Ws, Fs),
    entite4b(Fs, denarius, non_ancre), entite4b(Fs, portrait, non_ancre), nom4b(Fs, 'Augustus', represente).

% (3) study, étude, sketch, esquisse : dans Np seulement, leur complément n'est pas une ancre
test(c_fr_etude_du_siege_de_florence_n_ancre_rien) :-
    ws_ce_c_fr(Ws), anc4b(fr, 'Vasari a écrit une étude du siège de Florence.', Ws, Fs), aucun_represente4b(Fs), entite4b(Fs, étude, non_ancre).
test(c_en_study_of_the_iconography_n_ancre_rien) :-
    ws_ce_c_en(Ws), anc4b(en, 'Panofsky published a study of the iconography of Saint Jerome.', Ws, Fs), aucun_represente4b(Fs), entite4b(Fs, study, non_ancre).
test(d_fr_etude_pour_le_plafond_n_ancre_rien) :-
    ws_ce_d_fr(Ws), anc4b(fr, 'Étude pour le plafond de la chapelle Sixtine.', Ws, Fs), aucun_represente4b(Fs), entite4b(Fs, étude, non_ancre).
test(study_of_a_lion_n_ancre_rien) :-
    ws_study_lion(Ws), anc4b(en, 'Study of a lion.', Ws, Fs), aucun_represente4b(Fs), entite4b(Fs, study, non_ancre), entite4b(Fs, lion, non_ancre).
test(sketch_et_esquisse_n_ancrent_rien) :-
    ws_sketch_lion(Ws), anc4b(en, 'Sketch of a lion.', Ws, Fs), aucun_represente4b(Fs), entite4b(Fs, sketch, non_ancre),
    ws_esquisse_lion(Ws2), anc4b(fr, 'Esquisse d\'un lion.', Ws2, F2), aucun_represente4b(F2), entite4b(F2, esquisse, non_ancre).

% les noms d'origine gardent leur comportement : leur complément reste figuré
test(portrait_de_charles_quint_garde_son_complement) :-
    ws_portrait_cq(Ws), anc4b(fr, 'Portrait de Charles Quint.', Ws, Fs), nom4b(Fs, 'Charles Quint', represente), entite4b(Fs, portrait, non_ancre).
test(depiction_of_a_lion_garde_son_complement) :-
    ws_depiction_lion(Ws), anc4b(en, 'Depiction of a lion.', Ws, Fs), entite4b(Fs, lion, represente), entite4b(Fs, depiction, non_ancre).

% hors ancrage(requis), rien ne change : « Study of a lion. » sans l'option garde tout figuré
test(sans_option_study_of_a_lion_est_inchange) :-
    ws_study_lion(Ws), lire_l(en, [], 'Study of a lion.', Ws, Fs), entite4b(Fs, lion, represente), entite4b(Fs, study, represente).

:- end_tests(d0b_ancrage_amendement4bis).

% --- l'amendement 3 du 19/12, D-r : l'incise entre parenthèses ou entre tirets ; le compteur de marqueurs sans portée -------------------------------------------
:- begin_tests(dr_incise_et_compteur).

lire_c(Langue, Options, Texte, Ws, Fs, N) :-
    phrase_de(Texte, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    once(interpretation:interpreter(Texte, Langue, description, 0, [P], Fs, Options, N)).
aucun_represente4(Fs) :- \+ memberchk(portee(_, represente), Fs).

% N7 : une incise entre parenthèses ou entre tirets vaut une incise entre virgules (genre description : aucun `represente` dans la portée)
test(n7_incise_entre_parentheses_fr) :-
    ws_incise_paren_fr(Ws), T = 'Abraham (selon la Bible) lève son couteau sur Isaac.',
    lire_c(fr, [recit_rapporte(true)], T, Ws, Fs, N), aucun_represente4(Fs), memberchk(enonciateur(_, cite('Bible')), Fs), N == 0,
    lire_c(fr, [], T, Ws, F0, N0), memberchk(portee(_, represente), F0), N0 == 0.
test(n7_incise_entre_tirets_fr) :-
    ws_incise_tirets_fr(Ws), T = 'Abraham – selon la Bible – lève son couteau sur Isaac.',
    lire_c(fr, [recit_rapporte(true)], T, Ws, Fs, N), aucun_represente4(Fs), N == 0.
test(n7_incise_entre_parentheses_en) :-
    ws_incise_paren_en(Ws), T = 'Abraham (according to Genesis) raises his knife over Isaac.',
    lire_c(en, [recit_rapporte(true)], T, Ws, Fs, N), aucun_represente4(Fs), N == 0.
test(n7_incise_entre_tirets_en) :-
    ws_incise_tirets_en(Ws), T = 'Abraham - according to Genesis - raises his knife over Isaac.',
    lire_c(en, [recit_rapporte(true)], T, Ws, Fs, N), aucun_represente4(Fs), N == 0.
test(n7_une_incise_non_fermee_n_ouvre_rien_et_se_compte) :-          % « Abraham (selon la Bible lève… » : la parenthèse n'est pas fermée
    ws_incise_ouverte_fr(Ws), T = 'Abraham (selon la Bible lève son couteau sur Isaac.',
    lire_c(fr, [recit_rapporte(true)], T, Ws, Fs, N), N == 1, lire_c(fr, [], T, Ws, F0, _), Fs == F0.

% le compteur : les occurrences d'un marqueur de M qui n'ont ouvert aucune portée
test(compteur_nul_quand_chaque_marqueur_ouvre_une_portee) :-
    vasari(Ws), lire_c(en, [recit_rapporte(true)], 'According to Vasari, the bishop holds a book.', Ws, _, 0),
    vasari_droite(Ws2), lire_c(en, [recit_rapporte(true)], 'The bishop holds a book according to Vasari.', Ws2, _, 0),
    ws_abraham_incise_fr(Ws3), lire_c(fr, [recit_rapporte(true)], 'Abraham, selon la Bible, lève son couteau sur Isaac.', Ws3, _, 0),
    ws_coord_fr(Ws4), lire_c(fr, [recit_rapporte(true)], 'Selon la Genèse, Abraham sacrifie Isaac, et un ange arrête son bras.', Ws4, _, 0).
test(compteur_un_marqueur_rattache_a_un_nom) :-
    ws_gravure_apres(Ws), lire_c(fr, [recit_rapporte(true)], 'La gravure d\'après Rubens montre un lion.', Ws, Fs, 1), lire_c(fr, [], 'La gravure d\'après Rubens montre un lion.', Ws, F0, _), Fs == F0.
test(compteur_une_incise_sur_un_nom_d_oeuvre) :-
    ws_gravure_incise(Ws), lire_c(fr, [recit_rapporte(true)], 'Gravure, d\'après Rubens, montre un lion.', Ws, _, 1).
test(compteur_un_contre_exemple_n_est_pas_une_occurrence) :-         % « according to the inscription » : X désigne une partie de l'œuvre, pas une source
    inscription(Ws), lire_c(en, [recit_rapporte(true)], 'According to the inscription, the bishop holds a book.', Ws, _, 0).
test(compteur_sans_la_liste_m_est_nul) :-                            % sans l'option, la liste M n'est pas lue
    gravure(Ws), lire_c(en, [], 'The engraving after Rubens shows a lion.', Ws, _, 0).
test(compteur_deterministe) :-
    gravure(Ws), T = 'The engraving after Rubens shows a lion.',
    lire_c(en, [recit_rapporte(true)], T, Ws, F1, N1), lire_c(en, [recit_rapporte(true)], T, Ws, F2, N2), F1 == F2, N1 == N2.
test(interpreter_7_est_interpreter_8_sans_le_compte) :-
    gravure(Ws), T = 'The engraving after Rubens shows a lion.', phrase_de(T, Ws, P),
    unsetenv('OEDIPAMAAS_SURETE'), unsetenv('OEDIPAMAAS_REFONTE'),
    interpretation:interpreter(T, en, description, 0, [P], F7, [recit_rapporte(true)]),
    interpretation:interpreter(T, en, description, 0, [P], F8, [recit_rapporte(true)], _), F7 == F8.

:- end_tests(dr_incise_et_compteur).


% --- lecture.marqueurs_sans_portee : d'où vient le compte (oedipamaas.pl) ---------------------------------------------------------------------------------
:- begin_tests(d0b_lecture_du_document).

doc_de_lecture(Doc) :-
    oedipamaas:lire_entree(_{id: "x1", texte: "La gravure d'après Rubens montre un lion.", langue: "fr", genre: "notice"}, ok(Doc), inconnu).

% la lecture a abouti : son compte est celui de la ligne
test(le_compte_de_la_lecture_est_celui_de_la_ligne) :-
    doc_de_lecture(Doc), Ctx = ctx{genre: inconnu, strict: false},
    nb_setval(marqueurs_sans_portee, document("x1", 5)),
    oedipamaas:lecture_du_document(Ctx, Doc, analyse([], 0), Lec), Lec.marqueurs_sans_portee == 5, Lec.genre == "notice", Lec.ancrage == "requis".
% la lecture n'a pas abouti (interrompue par le délai pendant la phase de lecture : la ligne n'a aucun code) : le compte est refait sur la même analyse ;
% celui d'un autre document n'est jamais repris
test(une_lecture_interrompue_voit_son_compte_refait) :-
    doc_de_lecture(Doc), Ctx = ctx{genre: inconnu, strict: false},
    ws_gravure_apres(Ws), phrase_de('La gravure d\'après Rubens montre un lion.', Ws, P),
    nb_setval(marqueurs_sans_portee, aucun),
    oedipamaas:lecture_du_document(Ctx, Doc, analyse([P], 0), Lec1), Lec1.marqueurs_sans_portee == 1,
    nb_setval(marqueurs_sans_portee, document("autre", 7)),
    oedipamaas:lecture_du_document(Ctx, Doc, analyse([P], 0), Lec2), Lec2.marqueurs_sans_portee == 1.
% ni analyse ni compte : le compte ne se devine pas, jamais 0 par défaut
test(sans_analyse_le_compte_ne_se_devine_pas, [throws(error(lecture_sans_compte_de_marqueurs("x1"), _))]) :-
    doc_de_lecture(Doc), Ctx = ctx{genre: inconnu, strict: false},
    nb_setval(marqueurs_sans_portee, aucun),
    oedipamaas:lecture_du_document(Ctx, Doc, erreur("x"), _).

:- end_tests(d0b_lecture_du_document).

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
               % docs/USAGES_SORTIE.md, § 4 : la commande écrit le protocole en vigueur (lu dans socle/protocole.pl)
               protocole:version_protocole(Vp), L.protocole == Vp, L.erreur == null,
               L.lecture.ancrage == Anc, atom_string(G, GS), L.lecture.genre == GS,
               ( Strict == [] -> Sv = false ; Sv = true ), L.lecture.strict == Sv,
               L.lecture.marqueurs_sans_portee == 0,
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
    A.lecture = _{genre: "inconnu", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0},
    B.lecture = _{genre: "inconnu", ancrage: "requis", strict: true, marqueurs_sans_portee: 0},
    C.lecture = _{genre: "notice", ancrage: "requis", strict: true, marqueurs_sans_portee: 0},
    file_name_extension(Racine, _, Sortie), atom_concat(Racine, '.manifeste.json', FM),
    setup_call_cleanup(open(FM, read, M, [encoding(utf8)]), json_read_dict(M, Man), close(M)),
    % docs/USAGES_SORTIE.md, § 4 : le manifeste porte le protocole en vigueur (lu dans socle/protocole.pl)
    Man.documents_par_ancrage = _{requis: 2, par_construction: 1}, protocole:version_protocole(Vp), Man.protocole == Vp,
    protocole:valider_manifeste(Man, []),
    delete_file(Sortie), delete_file(FM).
test(le_validateur_refuse) :-
    commande(['--texte', 'Un lion couché.', '--genre', notice, '--langue', fr], [L]),
    protocole:valider_sortie(L, []),
    del_dict(lecture, L, _, SansLecture), protocole:valider_sortie(SansLecture, [_|_]),
    L1 = L.put(lecture, L.lecture.put(ancrage, "par_construction")), protocole:valider_sortie(L1, [_|_]),
    L2 = L.put(lecture, L.lecture.put(genre, "titre")), protocole:valider_sortie(L2, [_|_]),
    L3 = L.put(lecture, L.lecture.put(extra, 1)), protocole:valider_sortie(L3, [_|_]),
    del_dict(marqueurs_sans_portee, L.lecture, _, Lec5), L5 = L.put(lecture, Lec5), protocole:valider_sortie(L5, [_|_]),            % le compte est obligatoire
    forall(member(V, [-1, 1.5, "0", null, true]), ( L6 = L.put(lecture, L.lecture.put(marqueurs_sans_portee, V)), protocole:valider_sortie(L6, [_|_]) )),
    L7 = L.put(lecture, L.lecture.put(marqueurs_sans_portee, 3)), protocole:valider_sortie(L7, []),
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
          k30-en-cartel-false-'Saint Jerome lived in the desert and wore a red hat.',
          % amendement 3 du 19/12, la seconde revue de sûreté : N1 (le sujet d'un verbe d'apparition), N2 (un nom de pont dans une locution), N3 (un pont verbal à
          % sujet personne), N4 (« voir » au passif passé fini), N7 (l'incise entre parenthèses ou tirets : genre description, rien dans la portée)
          n1a-fr-notice-false-'Le Christ apparaît à Marie-Madeleine.',
          n1b-en-notice-false-'The angel appeared to the shepherds.',
          n1c-fr-notice-false-'Saint Georges figure parmi les quatorze saints auxiliaires.',
          n1d-en-notice-false-'An angel appears to Joseph in a dream.',
          n1e-fr-notice-false-'Le Christ apparut à Marie-Madeleine après sa résurrection.',
          n1f-fr-inconnu-true-'Le Christ apparaît aux apôtres.',
          n2a-fr-notice-false-'Saint François vécut à l\'image du Christ.',
          n2b-en-notice-false-'In view of the danger, Saint Peter fled from Rome.',
          n2c-fr-notice-false-'Dieu créa l\'homme à l\'image de Dieu.',
          n2d-fr-cartel-false-'L\'homme est créé à l\'image de Dieu.',
          n3a-fr-notice-false-'Moïse montre les tables de la Loi au peuple.',
          n3b-fr-notice-false-'Le Christ montre ses plaies à saint Thomas.',
          n3c-en-notice-false-'Moses showed the tablets to the people.',
          n3d-fr-savant-false-'Talleyrand représenta la France au congrès de Vienne.',
          n4a-fr-notice-false-'Saint Pierre fut vu à Rome.',
          n4b-en-notice-false-'Saint Peter was seen in Rome.',
          n4c-en-inconnu-true-'Saint Peter was seen in Rome.',
          n7a-fr-description-false-'Abraham (selon la Bible) lève son couteau sur Isaac.',
          n7b-fr-description-false-'Abraham – selon la Bible – lève son couteau sur Isaac.',
          n7c-fr-inconnu-false-'Abraham (selon la Bible) lève son couteau sur Isaac.',
          % amendement 4 du 20/12 : le nom de pont n'est pas figuré (« Portrait de X » : plus aucun code issu de « portrait » ; « Un portrait. » : aucun)
          q1a-fr-notice-false-'Portrait de Charles Quint.',
          q1b-fr-cartel-false-'Portrait de Charles Quint.',
          q1c-fr-inconnu-true-'Portrait de Charles Quint.',
          q1d-fr-notice-false-'Un portrait.',
          q1e-en-notice-false-'A portrait.' ]).
% les contrôles positifs (le lion de saint Marc : le lion est représenté, des codes restent) : au moins un code >= conditionnel
controle_positif_e2e(Id, Langue, Genre, Strict, Texte) :-
    member(Id-Langue-Genre-Strict-Texte,
        [ c01-fr-notice-false-'On y voit un ange qui retient le bras d\'Abraham.',
          c02-en-notice-false-'The painting shows a lion.',
          c03-fr-notice-false-'Au premier plan, un homme lit.',
          c04-fr-cartel-false-'On y voit un ange qui retient le bras d\'Abraham.',
          c05-en-inconnu-true-'The painting shows a lion.',
          c06-fr-savant-false-'Au premier plan, un homme lit.',
          k14-fr-notice-false-'Le tableau représente le lion de saint Marc, qui mourut à Alexandrie.',
          % amendement 3 : les contrôles positifs de la seconde revue
          p01-fr-notice-false-'On voit un lion.',
          p02-en-notice-false-'A lion is visible.',
          p03-fr-notice-false-'Au premier plan, un homme lit.',
          p04-fr-notice-false-'Un lion figure au centre.',
          p05-fr-notice-false-'Vu de dos, un homme marche.',
          p06-en-savant-false-'Roman silver denarius, portrait of Augustus.',
          p07-fr-notice-false-'Le tableau représente un lion.',
          p08-en-cartel-false-'The painting shows a lion.',
          p09-fr-inconnu-true-'On voit un lion.' ]).
% N6 : une apposition ne propage pas l'ancrage (« Portrait de Charles Quint, vainqueur des Turcs à Tunis. ») : les mêmes codes que le portrait seul
paires_n6([n6a-n6b, n6c-n6d, n6e-n6f]).
paire_non_vide(n6e-n6f).                  % amendement 4 : « Charles Quint » n'a plus aucun code ; la paire d'Auguste garde un contrôle non trivial (CB \== [])
paire_e2e(n6a, fr, notice, false, 'Portrait de Charles Quint, vainqueur des Turcs à Tunis.').
paire_e2e(n6b, fr, notice, false, 'Portrait de Charles Quint.').
paire_e2e(n6c, en, notice, false, 'Portrait of Charles V, victor over the Turks.').
paire_e2e(n6d, en, notice, false, 'Portrait of Charles V.').
paire_e2e(n6e, en, notice, false, 'Portrait of Augustus, victor over the Turks.').
paire_e2e(n6f, en, notice, false, 'Portrait of Augustus.').
% amendement 4 : le nom de pont ne tire aucun code (les codes de la revue : 45E portrait, 45E1, 46A54, 48C514, 49E3949, et pour « portrait de X » à la française 48A71, 82B) ;
% le complément X garde les siens. Id-Langue-Texte : les codes issus de « portrait » / « depiction » sont absents, ceux de X (non vide, ou AUGUSTUS) restent
codes_parasites_du_nom_de_pont(['45E', '45E1', '46A54', '48C514', '49E3949', '48A71']).
portrait_e2e(r1, en, 'Portrait of a man.', non_vide).
portrait_e2e(r2, en, 'Depiction of a lion.', non_vide).
portrait_e2e(r3, en, 'Portrait of Augustus.', 'AUGUSTUS').
portrait_e2e(r4, en, 'Roman silver denarius, portrait of Augustus.', 'AUGUSTUS').
portrait_e2e(r5, fr, 'Portrait de Charles Quint.', vide).

:- begin_tests(d0b_contre_exemples_e2e, [condition(groupe_voulu(d0b_contre_exemples_e2e))]).

test(zero_code_pour_les_contre_exemples_et_des_codes_pour_les_controles, [setup(tmp_file(jsonl, F)), cleanup(( catch(delete_file(F), _, true) ))]) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        forall(( contre_exemple_e2e(Id, La, G, St, T) ; controle_positif_e2e(Id, La, G, St, T) ; paire_e2e(Id, La, G, St, T)
                 ; ( portrait_e2e(Id, La, T, _), G = notice, St = false ) ),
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
           ( ligne_du_document(Ls, Id, L), get_dict(erreur, L, Er), assertion(Er == null), codes_forts(L, Cs), assertion(Cs \== []) )),
    % N6 : les mêmes codes qu'avec le portrait seul
    forall(( paires_n6(Ps), member(A-B, Ps) ),
           ( ligne_du_document(Ls, A, LA), ligne_du_document(Ls, B, LB), codes_forts(LA, CA), codes_forts(LB, CB),
             ( paire_non_vide(A-B) -> assertion(CB \== []) ; true ), assertion(CA == CB) )),
    % amendement 4 : aucun code issu du nom de pont ; les codes de X restent
    codes_parasites_du_nom_de_pont(Parasites),
    forall(portrait_e2e(Id, _, _, Attendu),
           ( ligne_du_document(Ls, Id, L), get_dict(erreur, L, Er), assertion(Er == null), codes_forts(L, Cs),
             forall(member(Pa, Parasites), ( atom_string(Pa, PS), assertion(\+ memberchk(PS, Cs)) )),
             (   Attendu == non_vide -> assertion(Cs \== [])
             ;   Attendu == vide -> assertion(Cs == [])
             ;   atom_string(Attendu, AS), assertion(( member(N, Cs), sub_string(N, _, _, _, AS) ))
             ) )),
    % « Roman silver denarius, portrait of Augustus. » garde Augustus
    ligne_du_document(Ls, p06, L06), codes_forts(L06, C06), assertion(( member(N, C06), sub_string(N, _, _, _, "AUGUSTUS") )),
    % chaque ligne : lecture.marqueurs_sans_portee entier >= 0, et la ligne est valide
    forall(( member(L, Ls) ),
           ( get_dict(lecture, L, Lec), get_dict(marqueurs_sans_portee, Lec, M), assertion(( integer(M), M >= 0 )), assertion(protocole:valider_sortie(L, [])) )).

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
