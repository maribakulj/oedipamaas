%   Monde d'essai : l'analyse enregistrée des libellés (mot(I, Forme, Lemme, Pos, Traits, Tete, Relation, Debut, Fin)).
:- module(libelles_lus, [partie/7, type/2]).
:- encoding(utf8).
partie('2A', en, 1, propre, snakes, [], [phrase([mot(1, snakes, snake, 'NOUN', [], 0, root, 0, 6)])]).
partie('2A', fr, 1, propre, serpents, [], [phrase([mot(1, serpents, serpent, 'NOUN', [], 0, root, 0, 8)])]).
partie('2A(VIPER)', en, 1, propre, 'snakes: viper', [],
       [phrase([mot(1, snakes, snake, 'NOUN', [], 0, root, 0, 6), mot(2, ':', ':', 'PUNCT', [], 3, punct, 6, 7),
                mot(3, viper, viper, 'NOUN', [], 1, appos, 8, 13)])]).
partie('2A(VIPER)', fr, 1, propre, 'serpents : vipère', [],
       [phrase([mot(1, serpents, serpent, 'NOUN', [], 0, root, 0, 8), mot(2, ':', ':', 'PUNCT', [], 3, punct, 9, 10),
                mot(3, 'vipère', 'vipère', 'NOUN', [], 1, appos, 11, 17)])]).
partie('2A(ASP)', en, 1, propre, 'snakes: asp', [],
       [phrase([mot(1, snakes, snake, 'NOUN', [], 0, root, 0, 6), mot(2, ':', ':', 'PUNCT', [], 3, punct, 6, 7),
                mot(3, asp, asp, 'NOUN', [], 1, appos, 8, 11)])]).
partie('2A(ASP)', fr, 1, propre, 'serpents : aspic', [],
       [phrase([mot(1, serpents, serpent, 'NOUN', [], 0, root, 0, 8), mot(2, ':', ':', 'PUNCT', [], 3, punct, 9, 10),
                mot(3, aspic, aspic, 'NOUN', [], 1, appos, 11, 16)])]).
partie('2B', en, 1, propre, birds, [], [phrase([mot(1, birds, bird, 'NOUN', [], 0, root, 0, 5)])]).
partie('2B', fr, 1, propre, oiseaux, [], [phrase([mot(1, oiseaux, oiseau, 'NOUN', [], 0, root, 0, 7)])]).
partie('2B(DANDELION)', en, 1, propre, 'birds: dandelion', [],
       [phrase([mot(1, birds, bird, 'NOUN', [], 0, root, 0, 5), mot(2, ':', ':', 'PUNCT', [], 3, punct, 5, 6),
                mot(3, dandelion, dandelion, 'NOUN', [], 1, appos, 7, 16)])]).
partie('2B(DANDELION)', fr, 1, propre, 'oiseaux : pissenlit', [],
       [phrase([mot(1, oiseaux, oiseau, 'NOUN', [], 0, root, 0, 7), mot(2, ':', ':', 'PUNCT', [], 3, punct, 8, 9),
                mot(3, pissenlit, pissenlit, 'NOUN', [], 1, appos, 10, 19)])]).
partie('2C', en, 1, propre, 'nature turning', [],
       [phrase([mot(1, nature, nature, 'NOUN', [], 0, root, 0, 6), mot(2, turning, turn, 'VERB', [], 1, acl, 7, 14)])]).
partie('2C', fr, 1, propre, 'nature transformant', [],
       [phrase([mot(1, nature, nature, 'NOUN', [], 0, root, 0, 6),
                mot(2, transformant, transformer, 'VERB', [], 1, acl, 7, 19)])]).
partie('2C1', en, 1, propre, snakes, [], [phrase([mot(1, snakes, snake, 'NOUN', [], 0, root, 0, 6)])]).
partie('2C1', fr, 1, propre, serpents, [], [phrase([mot(1, serpents, serpent, 'NOUN', [], 0, root, 0, 8)])]).
partie('2C1(VIPER)', en, 1, propre, 'snakes: viper', [],
       [phrase([mot(1, snakes, snake, 'NOUN', [], 0, root, 0, 6), mot(2, ':', ':', 'PUNCT', [], 3, punct, 6, 7),
                mot(3, viper, viper, 'NOUN', [], 1, appos, 8, 13)])]).
partie('2C1(VIPER)', fr, 1, propre, 'serpents : vipère', [],
       [phrase([mot(1, serpents, serpent, 'NOUN', [], 0, root, 0, 8), mot(2, ':', ':', 'PUNCT', [], 3, punct, 9, 10),
                mot(3, 'vipère', 'vipère', 'NOUN', [], 1, appos, 11, 17)])]).
partie('2D', en, 1, propre, 'crown and head', [],
       [phrase([mot(1, crown, crown, 'NOUN', [], 0, root, 0, 5), mot(2, and, and, 'CCONJ', [], 3, cc, 6, 9),
                mot(3, head, head, 'NOUN', [], 1, conj, 10, 14)])]).
partie('2D', fr, 1, propre, 'tête', [], [phrase([mot(1, 'tête', 'tête', 'NOUN', [], 0, root, 0, 4)])]).
type('2', concept).
type('2A', classe).
type('2A(VIPER)', classe).
type('2A(ASP)', classe).
type('2B', classe).
type('2B(DANDELION)', classe).
type('2C', concept).
type('2C1', classe).
type('2C1(VIPER)', classe).
type('2D', concept).
