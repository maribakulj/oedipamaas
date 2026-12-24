%   Monde d'essai : quelques notations inventées. 2A : deux sœurs « snakes: … » ; 2B : une sœur qui contredit l'en-tête ;
%   2C1 : sous un ancêtre qui porte un verbe de changement d'état ; 2D : deux mots anglais, un seul mot français.
:- module(iconclass, [libelle/3, enfant/3]).
:- encoding(utf8).
libelle('2', en, nature).
libelle('2', fr, nature).
libelle('2A', en, snakes).
libelle('2A', fr, serpents).
libelle('2A(VIPER)', en, 'snakes: viper').
libelle('2A(VIPER)', fr, 'serpents : vipère').
libelle('2A(ASP)', en, 'snakes: asp').
libelle('2A(ASP)', fr, 'serpents : aspic').
libelle('2B', en, birds).
libelle('2B', fr, oiseaux).
libelle('2B(DANDELION)', en, 'birds: dandelion').
libelle('2B(DANDELION)', fr, 'oiseaux : pissenlit').
libelle('2C', en, 'nature turning').
libelle('2C', fr, 'nature transformant').
libelle('2C1', en, snakes).
libelle('2C1', fr, serpents).
libelle('2C1(VIPER)', en, 'snakes: viper').
libelle('2C1(VIPER)', fr, 'serpents : vipère').
libelle('2D', en, 'crown and head').
libelle('2D', fr, 'tête').
enfant('2', '2A', 0).
enfant('2A', '2A(...)', 0).
enfant('2A(...)', '2A(VIPER)', 0).
enfant('2A(...)', '2A(ASP)', 1).
enfant('2', '2B', 1).
enfant('2B', '2B(...)', 0).
enfant('2B(...)', '2B(DANDELION)', 0).
enfant('2', '2C', 2).
enfant('2C', '2C1', 0).
enfant('2C1', '2C1(...)', 0).
enfant('2C1(...)', '2C1(VIPER)', 0).
enfant('2', '2D', 3).
