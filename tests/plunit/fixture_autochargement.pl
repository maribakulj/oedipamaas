/*  Fixture de test_autochargement_resolution.pl (pas un test). Chaque clause emploie un prédicat de bibliothèque autochargeable que
    le module n'importe pas, chacun dans UNE construction distincte (SPEC « aucun autochargement sous délai », S1). La base du module est
    `system` : ce que le processus de test importe dans `user` ne s'y voit pas.
    Effet de bord témoin : chaque clause commence par effet/1 (et la lambda du corps aussi) : la résolution n'appelle AUCUN but, donc
    appele/1 reste vide après elle.
    Ce fichier doit être chargé AVANT library(yall) : ses lambdas restent interprétées (contrôlé par le test).  */
:- module(fixture_autochargement, []).
:- set_module(base(system)).
:- encoding(utf8).

:- dynamic appele/1.
effet(Nom) :- assertz(appele(Nom)).

% une lambda dont le corps appelle un prédicat de bibliothèque
cas_lambda_corps(L) :- effet(cas_lambda_corps), maplist([X]>>( effet(dans_la_lambda), list_to_heap(X, _) ), L).

% des fermetures de méta-prédicats : 0, 1 argument déjà donnés, 2 arguments ajoutés, fermeture de fermeture
cas_fermeture(Ls) :- effet(cas_fermeture), maplist(empty_nb_set, Ls).
cas_fermeture_partielle(K, Ss) :- effet(cas_fermeture_partielle), maplist(add_nb_set(K), Ss).
cas_fermeture_deux(Gs, Cs) :- effet(cas_fermeture_deux), maplist(transitive_closure, Gs, Cs).
cas_fermeture_imbriquee(Ls, Ss) :- effet(cas_fermeture_imbriquee), maplist(maplist(list_to_ord_set), Ls, Ss).

% des lambdas rangées dans des faits, puis appelées ; les trois formes : Params>>Corps, \X^Corps, Libres/Lambda
rangee([G, C]>>top_sort(G, C)).
cas_rangee(G, C) :- effet(cas_rangee), rangee(L), call(L, G, C).

rangee_barre(\X^rb_new(X)).
cas_rangee_barre(T) :- effet(cas_rangee_barre), rangee_barre(L), call(L, T).

% (les variables libres sont entre accolades : la forme que yall reconnaît)
rangee_libres({Cle}/([H0, H]>>add_to_heap(H0, Cle, v, H))).
cas_rangee_libres(H0, H) :- effet(cas_rangee_libres), rangee_libres(L), call(L, H0, H).

% une lambda dans la TÊTE d'une clause
en_tete([L, T]>>list_to_rbtree(L, T), ok).
cas_en_tete(L, T) :- effet(cas_en_tete), en_tete(F, ok), call(F, L, T).

% une lambda enfouie dans une donnée (liste, paire) : « N'IMPORTE OÙ dans la tête ou le corps »
table([cle-([H]>>empty_heap(H))]).
cas_table(H) :- effet(cas_table), table([cle-L]), call(L, H).

% une lambda rangée dans une variable du corps puis appelée
cas_variable(H, N) :- effet(cas_variable), G = [X, Y]>>heap_size(X, Y), call(G, H, N).

% les structures de contrôle
cas_si(X) :- effet(cas_si), ( X == a -> rb_lookup(_, _, t) ; \+ base64(X, _) ).
cas_forall(X) :- effet(cas_forall), forall(dedent_lines(X, " ", _), indent_lines("> ", X, _)).
cas_findall(X, L) :- effet(cas_findall), findall(Y, reachable(Y, X, _), L).
cas_catch(G) :- effet(cas_catch), catch(neighbours(a, G, _), _, ugraph_layers(G, _)).

% spécification ^
cas_chapeau(L) :- effet(cas_chapeau), setof(X-Y, Z^ord_union([X], [Y, Z], _), L).

% spécification // (corps DCG : csv//1 devient csv/3)
cas_dcg(Codes) :- effet(cas_dcg), phrase(csv(_), Codes).

% méta-prédicat de bibliothèque lui-même non importé
cas_aggregat(T, N) :- effet(cas_aggregat), aggregate_all(count, rb_insert(T, k, v, _), N).

% M2:G2 et fermeture qualifiée : la résolution se fait dans M2
cas_module(G) :- effet(cas_module), fixture_autochargement_autre:vertices_edges_to_ugraph([a], [], G).
cas_module_fermeture(Ps, Qs) :- effet(cas_module_fermeture), maplist(fixture_autochargement_autre:transpose_pairs, Ps, Qs).

% limites : un but variable, un module variable, un prédicat qui n'existe nulle part : rien à résoudre, et aucune erreur
cas_but_variable(G) :- effet(cas_but_variable), call(G).
cas_module_variable(M) :- effet(cas_module_variable), M:predicat_absent_partout_zz(x).
cas_inconnu :- effet(cas_inconnu), predicat_absent_partout_yy(1).

% négatif : des DONNÉES qui ressemblent à des buts mais ne sont ni des lambdas ni des arguments de méta-prédicat : rien n'est parcouru
donnee(terme(map_list_to_pairs(a, b, c))).
donnee_texte("size_nb_set(S, N)").
indicateur(subtree/3).
