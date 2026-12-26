/*  Les classes fermées de la désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 6 et § 7).

    Ce sont des ressources linguistiques, pas des règles du moteur : le moteur, le lecteur et la compilation les LISENT.
    Aucune liste propre à Iconclass.

    marque_relation(L, M)      les marques du génitif et du complément de nom de la langue L (P-2). M est le mot de
                               l'assertion relation/5 que le lecteur rend (le lemme de l'enfant `case`), en minuscules.
                               L'apostrophe courbe est la même marque que l'apostrophe droite (variante graphique).
    suffixe_agentif(L, S)      les suffixes d'un nom déverbal ou agentif (P-3).
    modifieur_non_subsectif(L, W)  les modifieurs de la tête qui annulent la branche (D-R6), formes du lemme comprises
                               (masculin et féminin en français).
    prefixe_non_subsectif(L, P)    les mêmes, en préfixe collé (« ex-wife »).
    racine_titre(S)            les synsets WordNet 3.0 (identifiant avec le préfixe de catégorie 1) sous lesquels un sens
                               est un titre de personne (P-4) : souverain, aristocrate, dignitaire, chef religieux (« religious
                               leader » et « spiritual leader »), prophète (deux sens). La classe `saint` n'est pas ici :
                               WordNet ne la classe pas ; elle est celle de noms_relationnels:titre/1 (R-P, § 6).
    racine_personne(S)         le synset WordNet 3.0 person.n.01 : un nom de personne est un nom dont le premier sens nominal en
                               descend (§ 11 ; en français, au moins un des synsets nominaux de premier rang, § 12) (P-6
                               amendé : seule une tête complément d'un nom de personne est écartée).
*/
:- module(ressources_designation, [ marque_relation/2, suffixe_agentif/2, modifieur_non_subsectif/2, prefixe_non_subsectif/2,
                                    racine_titre/1, racine_personne/1 ]).
:- encoding(utf8).

marque_relation(en, '\'s').
marque_relation(en, '\'').
marque_relation(en, of).
marque_relation(en, '’s').
marque_relation(en, '’').
marque_relation(fr, de).
marque_relation(fr, 'd\'').
marque_relation(fr, 'd’').
marque_relation(fr, du).
marque_relation(fr, des).

suffixe_agentif(en, er).
suffixe_agentif(en, or).
suffixe_agentif(en, ant).
suffixe_agentif(en, ent).
suffixe_agentif(fr, eur).
suffixe_agentif(fr, euse).
suffixe_agentif(fr, teur).
suffixe_agentif(fr, trice).
suffixe_agentif(fr, ant).

modifieur_non_subsectif(en, W) :- memberchk(W, [adoptive, spiritual, putative, alleged, 'so-called', former, ex, 'would-be', false]).
modifieur_non_subsectif(fr, W) :-
    memberchk(W, [adoptif, adoptive, spirituel, spirituelle, putatif, putative, 'prétendu', 'prétendue', 'soi-disant',
                  ancien, ancienne, ex, faux, fausse]).

prefixe_non_subsectif(_, 'ex-').

racine_titre(110628644).        % sovereign, monarch
racine_titre(109807754).        % aristocrat
racine_titre(110748620).        % dignitary
racine_titre(110519494).        % religious leader
racine_titre(109505153).        % spiritual leader
racine_titre(110483530).        % prophet (seer)
racine_titre(110483890).        % prophet

racine_personne(100007846).     % person, individual (person.n.01)
