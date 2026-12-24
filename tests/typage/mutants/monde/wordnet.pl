%   Monde d'essai du vérificateur de typage (tests/typage/mutants/) : un WordNet minimal écrit à la main, synsets inventés.
:- module(wordnet, [s/6, hyp/2, ins/2, lexfile/2, exc/3]).
:- encoding(utf8).
:- dynamic ins/2, exc/3.
% sortes
s(100000001, 1, entity, n, 1, 0).
s(100000100, 1, animal, n, 1, 0).
s(100000200, 1, person, n, 1, 0).
s(100000300, 1, plant, n, 1, 0).
s(100000400, 1, artifact, n, 1, 0).
% mots des libellés
s(100000101, 1, snake, n, 1, 0).
s(100000101, 2, serpent, n, 1, 0).
s(100000102, 1, viper, n, 1, 0).
s(100000201, 1, viper, n, 2, 0).
s(100000103, 1, asp, n, 1, 0).
s(100000401, 1, asp, n, 2, 0).
s(100000402, 1, horn, n, 1, 0).
s(100000402, 2, worm, n, 1, 0).
s(100000104, 1, bird, n, 1, 0).
s(100000301, 1, dandelion, n, 1, 0).
s(100000301, 2, taraxacum, n, 1, 0).
s(100000501, 1, crown, n, 1, 0).
s(100000502, 1, crown, n, 2, 0).
s(100000502, 2, head, n, 1, 0).
s(200000001, 1, turn, v, 1, 0).
hyp(100000100, 100000001).
hyp(100000200, 100000001).
hyp(100000300, 100000001).
hyp(100000400, 100000001).
hyp(100000101, 100000100).
hyp(100000102, 100000101).
hyp(100000103, 100000101).
hyp(100000201, 100000200).
hyp(100000401, 100000400).
hyp(100000402, 100000400).
hyp(100000104, 100000100).
hyp(100000301, 100000300).
hyp(100000501, 100000400).
hyp(100000502, 100000001).
lexfile(100000001, 'noun.Tops').
lexfile(100000100, 'noun.Tops').
lexfile(100000200, 'noun.Tops').
lexfile(100000300, 'noun.Tops').
lexfile(100000400, 'noun.Tops').
lexfile(100000101, 'noun.animal').
lexfile(100000102, 'noun.animal').
lexfile(100000103, 'noun.animal').
lexfile(100000201, 'noun.person').
lexfile(100000401, 'noun.artifact').
lexfile(100000402, 'noun.artifact').
lexfile(100000104, 'noun.animal').
lexfile(100000301, 'noun.plant').
lexfile(100000501, 'noun.artifact').
lexfile(100000502, 'noun.body').
lexfile(200000001, 'verb.change').
