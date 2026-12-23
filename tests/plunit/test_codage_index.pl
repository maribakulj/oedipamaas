:- encoding(utf8).
/*  L'index des clés de codage (codage.pl, cle/3 ; docs/mesures/OPTIMISATION_PISTES_2212.md, P1) : les clés sont rangées avec le
    mot ou le nom en premier argument ; les solutions et leur ordre sont ceux d'un parcours complet de l'index dans l'ordre
    d'indexer/0 (requête par requête, la suffisante avant la nécessaire, clause par clause de la forme normale disjonctive).
    Un index de requêtes compilées écrit ici ; aucune donnée.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(connaissances_essai).
:- use_module(adaptation_04, [k04/3]).
:- consult(test_noyau_semantique).          % graphe_cas/2

:- dynamic requetes_index:requete_compilee/8.

% entree(N, Langue, Suffisante, Necessaire, Statut) : des clés répétées (un même mot sous plusieurs notations, deux fois sous la
% même), un nom et un type de même atome (lion), un type entier, plusieurs noms, les deux langues, une requête sans atome
% lexical (toujours), une requête non compilée (hors de l'index)
entree('A', fr, requete('A', type(v(x), lion)), aucune, compilee).
entree('B', fr, requete('B', nom(v(x), [lion])), requete('B', type(v(x), lion)), compilee).
entree('C', fr, requete('C', type(v(x), 1000)), aucune, partielle).
entree('D', fr, requete('D', ou([type(v(x), lion), type(v(x), lion), genre(lion)])), aucune, compilee).
entree('E', fr, requete('E', role(v(e), agent, v(x))), requete('E', nom(v(x), ['PIERRE', 'PAUL'])), compilee).
entree('F', en, requete('F', type(v(x), lion)), requete('F', evenement(v(e), tenir)), compilee).
entree('G', fr, requete('G', type(v(x), tigre)), aucune, refusee).
entree('H', fr, requete('H', propriete(v(x), rouge)), requete('H', relation(v(x), sur, v(y))), compilee).

% l'index attendu, écrit à la main depuis entree/5
attendu([ c(mot(lion), fr, 'A'),
          c(nom(lion), fr, 'B'), c(mot(lion), fr, 'B'),
          c(mot(1000), fr, 'C'),
          c(mot(lion), fr, 'D'), c(mot(lion), fr, 'D'), c(mot(lion), fr, 'D'),
          c(toujours, fr, 'E'), c(nom('PIERRE'), fr, 'E'), c(nom('PAUL'), fr, 'E'),
          c(mot(lion), en, 'F'), c(mot(tenir), en, 'F'),
          c(mot(rouge), fr, 'H'), c(mot(sur), fr, 'H') ]).

charger_index :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree(N, L, Su, Ne, St), assertz(requetes_index:requete_compilee(N, L, classe, Su, Ne, St, [], f))),
    codage:reindexer.
vider_index :- retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.

tout(Cs) :- findall(c(C, L, N), codage:cle(C, L, N), Cs).

% le parcours complet, filtré : la référence (mêmes unifications que des faits cle/3 parcourus un à un)
exhaustif(Motif, Sols) :- tout(Tout), findall(Motif, member(Motif, Tout), Sols).

motif(c(mot(lion), fr, _)).
motif(c(mot(lion), en, _)).
motif(c(mot(lion), _, _)).
motif(c(nom(lion), fr, _)).
motif(c(nom('PIERRE'), _, _)).
motif(c(mot(1000), fr, _)).
motif(c(toujours, fr, _)).
motif(c(mot(_), fr, _)).                 % l'index inverse des types (index_inverse/2)
motif(c(mot(_), _, _)).
motif(c(nom(_), fr, _)).
motif(c(_, fr, _)).
motif(c(mot(lion), fr, 'D')).
motif(c(_, _, 'B')).
motif(c(mot(absent), fr, _)).
motif(c(nom(tigre), fr, _)).
motif(c(mot(tigre), fr, _)).             % une requête non compilée n'est pas indexée

:- begin_tests(codage_index, [setup(charger_index), cleanup(vider_index)]).

test(l_index_entier_dans_l_ordre_d_indexer) :-
    tout(Cs), attendu(As), assertion(Cs == As), length(Cs, Nb), assertion(Nb == 14).

test(chaque_recherche_egale_le_parcours_complet, [forall(motif(M))]) :-
    M = c(C, L, N),
    exhaustif(M, Ref),
    findall(c(C, L, N), codage:cle(C, L, N), Indexe),
    assertion(Indexe == Ref).

test(comptes) :-
    findall(N, codage:cle(mot(lion), fr, N), Ns), assertion(Ns == ['A', 'B', 'D', 'D', 'D']),
    findall(N, codage:cle(nom(lion), fr, N), Nn), assertion(Nn == ['B']),
    findall(N, codage:cle(mot(absent), fr, N), Na), assertion(Na == []).

test(une_forme_inconnue_n_a_pas_de_solution) :-
    assertion(\+ codage:cle(lion, fr, _)),
    assertion(\+ codage:cle(genre(lion), fr, _)),
    assertion(\+ codage:cle(1000, fr, _)).

test(recherche_d_une_cle_unique_sans_point_de_choix) :-
    findall(N-Det, ( call_cleanup(codage:cle(mot(rouge), fr, N), Det = true), ! ), [N1-D1]),
    assertion(N1 == 'H'), assertion(D1 == true).

test(le_premier_argument_range_est_indexe) :-
    findall(N, codage:cle(mot(lion), fr, N), _),
    predicate_property(codage:cle_fait(_, _, _, _), indexed(Is)),
    assertion(( member(I, Is), get_dict(arguments, I, [1|_]) )).

test(reindexer_ne_double_ni_ne_garde_rien) :-
    codage:reindexer, codage:reindexer, codage:indexer,
    tout(Cs), attendu(As), assertion(Cs == As).

% l'index se vide comme avant par retractall/1 sur cle/3 (test_commande_04.pl s'en sert pour ne laisser aucun état)
test(retractall_sur_cle_vide_l_index_et_indexer_le_refait_sans_doublon) :-
    retractall(codage:cle(_, _, _)), retractall(codage:indexe),
    assertion(\+ codage:cle(_, _, _)),
    codage:indexer,
    tout(Cs), attendu(As), assertion(Cs == As).

:- end_tests(codage_index).

% l'index inverse des types est refait quand l'index des clés change (sa signature porte la génération des clés) : après
% reindexer/0, un type qui n'y était pas est trouvé
un_index(N, Type) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee(N, essai, classe, requete(N, type(v(x), Type)), aucune, compilee, [], f)),
    codage:reindexer.
codes_de(Ns) :-
    graphe_cas([entite(e1, lionne, p_1), entite(e2, homme, p_2)], G), k04(connaissances_essai, [fr, essai], K),
    coder(essai, G, indexe, [k(K), normaliser(non)], R),
    findall(N, member(code(N, _, _, _), R), Ns).

:- begin_tests(codage_index_inverse, [cleanup(vider_index)]).

test(apres_reindexer_les_nouveaux_types_sont_trouves) :-
    un_index('P', lion), codes_de(N1), assertion(N1 == ['P']),
    un_index('Q', homme), codes_de(N2), assertion(N2 == ['Q']).

:- end_tests(codage_index_inverse).
