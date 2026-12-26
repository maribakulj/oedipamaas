% Index de requêtes des tests de substitution, écrit à la main (notations de forme Iconclass, sans rapport avec la définition réelle des codes).
% Sans empreinte de code : l'outil le refuse (index_perime) sauf OEDIPAMAAS_INDEX_PERIME=accepter.
% Les types entiers sont des concepts du K de CI (nœuds de sens) : 100015388 (animal), 100007846 (personne), 100004475 (organisme),
% 110737964 (licorne, créature). Ils ne dépendent pas des sens restreints du mot du texte.
% 99A(FORMES1) et 99A(FORMES2) emploient toutes les constructions relevées dans un index réel : et, ou, type, nom, propriete, evenement,
% role, relation, genre, meme, distincts.
% requete_compilee(Notation, Langue, Type, Suffisante, Necessaire, Statut, Raisons, Famille).
:- module(requetes_index, [requete_compilee/8]).
requete_compilee('99A(LION)', fr, classe, requete('99A(LION)', type(v(x), lion)), aucune, compilee, [], animaux).
requete_compilee('99A(LION)', en, classe, requete('99A(LION)', type(v(x), lion)), aucune, compilee, [], animaux).
requete_compilee('99A(LICORNE)', fr, classe, requete('99A(LICORNE)', type(v(x), licorne)), aucune, compilee, [], animaux).
requete_compilee('99A(LICORNE)', en, classe, requete('99A(LICORNE)', type(v(x), unicorn)), aucune, compilee, [], animaux).
requete_compilee('99A(ANIMAL)', fr, classe, requete('99A(ANIMAL)', type(v(x), 100015388)), aucune, compilee, [], animaux).
requete_compilee('99A(ANIMAL)', en, classe, requete('99A(ANIMAL)', type(v(x), 100015388)), aucune, compilee, [], animaux).
requete_compilee('99A(PERSONNE)', en, classe, requete('99A(PERSONNE)', type(v(x), 100007846)), aucune, compilee, [], humains).
requete_compilee('99A(ORGANISME)', en, classe, requete('99A(ORGANISME)', type(v(x), 100004475)), aucune, compilee, [], etres).
requete_compilee('99A(CREATURE)', en, classe, requete('99A(CREATURE)', type(v(x), 110737964)), aucune, compilee, [], etres).
requete_compilee('99A(DRAGON)', fr, classe, requete('99A(DRAGON)', type(v(x), dragon)), aucune, compilee, [], animaux).
requete_compilee('99A(SANS)', fr, classe, aucune, aucune, non_prise_en_charge, [lettres_doublees], essai).
requete_compilee('99A(FORMES1)', fr, classe, requete('99A(FORMES1)', et([type(v(x), femme), propriete(v(x), jeune), nom(v(x), ['Saint Georges']), evenement(v(e), tenir), role(v(e), agent, v(x)), role(v(e), patient, v(y)), type(v(y), licorne), relation(v(x), sur, v(y)), distincts(v(x), v(y)), genre(portrait)])), aucune, compilee, [], essai).
requete_compilee('99A(FORMES2)', fr, classe, requete('99A(FORMES2)', et([ou([type(v(x), lion), type(v(x), licorne)]), type(v(y), lion), meme(v(x), v(y))])), aucune, compilee, [], essai).
% 99B(NN) : notations réservées aux corps donnés par --requetes (une par corps, toutes dans la même exécution).
requete_compilee('99B(01)', fr, classe, requete('99B(01)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(02)', fr, classe, requete('99B(02)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(03)', fr, classe, requete('99B(03)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(04)', fr, classe, requete('99B(04)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(05)', fr, classe, requete('99B(05)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(06)', fr, classe, requete('99B(06)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(07)', fr, classe, requete('99B(07)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(08)', fr, classe, requete('99B(08)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(09)', fr, classe, requete('99B(09)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(10)', fr, classe, requete('99B(10)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(11)', fr, classe, requete('99B(11)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(12)', fr, classe, requete('99B(12)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(13)', fr, classe, requete('99B(13)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(14)', fr, classe, requete('99B(14)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(15)', fr, classe, requete('99B(15)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(16)', fr, classe, requete('99B(16)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(17)', fr, classe, requete('99B(17)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(18)', fr, classe, requete('99B(18)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(19)', fr, classe, requete('99B(19)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(20)', fr, classe, requete('99B(20)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(21)', fr, classe, requete('99B(21)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(22)', fr, classe, requete('99B(22)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(23)', fr, classe, requete('99B(23)', type(v(x), lion)), aucune, compilee, [], essai).
requete_compilee('99B(24)', fr, classe, requete('99B(24)', type(v(x), lion)), aucune, compilee, [], essai).
