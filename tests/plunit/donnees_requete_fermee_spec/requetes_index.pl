% Index de requêtes des tests de spécification, écrit à la main (notations de forme Iconclass, requêtes choisies pour les tests, sans rapport avec la
% définition réelle des codes). Sans empreinte de code : l'outil le refuse (index_perime) sauf OEDIPAMAAS_INDEX_PERIME=accepter.
% requete_compilee(Notation, Langue, Type, Suffisante, Necessaire, Statut, Raisons, Famille).
:- module(requetes_index, [requete_compilee/8]).
requete_compilee('25F(LION)', fr, classe, requete('25F(LION)', type(v(x), lion)), aucune, compilee, [], animaux).
requete_compilee('25F(LION)', en, classe, requete('25F(LION)', type(v(x), lion)), aucune, compilee, [], animaux).
requete_compilee('25F(LICORNE)', fr, classe, requete('25F(LICORNE)', type(v(x), licorne)), aucune, compilee, [], animaux).
requete_compilee('25F(LICORNE)', en, classe, requete('25F(LICORNE)', type(v(x), unicorn)), aucune, compilee, [], animaux).
requete_compilee('25F(LION,LICORNE)', fr, classe, requete('25F(LION,LICORNE)', et([type(v(x), lion), type(v(x), licorne)])), aucune, partielle, [essai], animaux).
requete_compilee('41D(FEMME)(JEUNE)', fr, classe, requete('41D(FEMME)(JEUNE)', et([type(v(x), femme), propriete(v(x), jeune)])), aucune, compilee, [], humains).
requete_compilee('46A(TENIR)', fr, classe, requete('46A(TENIR)', et([evenement(v(e), tenir), role(v(e), agent, v(x)), type(v(x), femme), role(v(e), patient, v(y)), type(v(y), licorne)])), aucune, compilee, [], actions).
requete_compilee('25G(SUR)', fr, classe, requete('25G(SUR)', et([type(v(x), lion), relation(v(x), sur, v(y)), type(v(y), table)])), aucune, compilee, [], relations).
requete_compilee('71(+1)', fr, classe, requete('71(+1)', type(v(x), animal)), aucune, compilee, [], animaux).
requete_compilee('71', fr, classe, requete('71', type(v(x), lion)), aucune, compilee, [], bible).
requete_compilee('11(NOM)', fr, classe, requete('11(NOM)', nom(v(x), ['Saint Georges'])), aucune, compilee, [], noms).
requete_compilee('99(SANS)', fr, classe, aucune, aucune, non_prise_en_charge, [lettres_doublees], essai).
% le statut, les raisons, la famille et la requête écrits ici ne sont pas ceux qu'un compilateur tirerait de la notation : une recompilation les changerait
requete_compilee('25F23(DRAGON)', fr, classe, requete('25F23(DRAGON)', type(v(x), lion)), aucune, statut_ecrit_dans_l_index, [raison_ecrite_dans_l_index], famille_du_test).
