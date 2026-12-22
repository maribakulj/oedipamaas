% Index de requêtes minimal des tests (écrit à la main : notations fictives T1, T2, T3), sans empreinte de code : la commande et l'outil le refusent
% (index_perime) sauf OEDIPAMAAS_INDEX_PERIME=accepter.
:- module(requetes_index, [requete_compilee/8]).
requete_compilee('T1', fr, classe, requete('T1', type(v(x), licorne)), aucune, compilee, [], essai).
requete_compilee('T2', fr, classe, aucune, aucune, non_prise_en_charge, [lettres_doublees], essai).
requete_compilee('T3', fr, classe, requete('T3', et([type(v(x), licorne), type(v(y), dragon)])), aucune, partielle, [essai], essai).
% atomes genre, rôle et événement, nom (les trois autres sortes d'atome)
requete_compilee('T4', fr, classe, requete('T4', genre(portrait)), aucune, compilee, [], essai).
requete_compilee('T5', fr, classe, requete('T5', et([evenement(v(e), tenir), role(v(e), agent, v(x)), type(v(x), femme)])), aucune, compilee, [], essai).
requete_compilee('T6', fr, classe, requete('T6', nom(v(x), ['Saint Georges'])), aucune, compilee, [], essai).
