/*  Les mutualisations du moteur optimisé (satisfaction.pl ; rapport de performance, §§ 6, 8 et 9 ; docs/NOYAU_0_4.md, § 3.4) :
    le mémo des appuis par document et les tables de session par K (chemins canoniques de Dijkstra, accessibilité,
    liens, classes de négation) ne changent RIEN de ce que le moteur rend. Ce que l'on vérifie, d'après la spécification
    (le moteur sans mémo, option memo(non), est celui du contrat) :
      (a) la vue (solutions_classees/5), le résultat (satisfaire/5) et donc les preuves sont identiques avec et sans
          mémo, sur les cas du contrat et sur des cas tirés ;
      (b) sous un budget réduit (budget(B), B petit), le résultat est identique, y compris la date d'épuisement : un
          appui rejoué du mémo compte comme un appui calculé ;
      (c) sous échéance (echeance(T) passée, ou très proche) et sous limite de temps (temps(S)), le résultat est celui
          sans mémo ou resultat(incomplet, [temps_depasse], incomplet) ; jamais une conclusion « sous hypothèses » d'un
          calcul interrompu (D32) ;
      (d) après des interruptions, le résultat complet suivant est celui sans mémo (aucune table n'est réutilisée
          incomplète) ; oublier_tables/0 ne change aucun résultat ;
      (f) un K qui change (ses faits réécrits, même nom de module, même version) invalide les tables : le résultat qui suit est
          celui sans mémo ;
      (e) les tables internes sont entières : chaque fermeture de Dijkstra ou d'accessibilité écrite a son marqueur.
    Les cas : ceux du contrat (cas_0_4.pl) et des cas tirés (graine déclarée de t_gen.pl, décalage propre).  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(donnees_noyau04/t_gen).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/socle/requetes', []).

% =================================================================================================================
% Les cas : (K, G, Q, LQ), du contrat et tirés
% =================================================================================================================

cas_contrat(Id, K, G, Q, LQ) :- cas_tranche_1(Id), preparer(Id, K, G, Q, _, LQ, _).

cas_tires(Ds) :-
    graine(S0), S is S0 + 4242, set_random(seed(S)), nombre_cas(N),
    findall(d(I, Faits, LT, LQ, Fs, Q),
            ( between(1, N, I), k_faits_aleatoires(Faits), langues_aleatoires(LT, LQ), texte_aleatoire(LT, Fs, Es),
              requete_aleatoire(LQ, LT, Faits, Es, Q) ), Ds).
monter(d(I, Faits, LT, LQ, Fs, Q), Mode, K, G, Q, LQ) :-
    atomic_list_concat([k04mut, I, Mode], '_', K), atomic_list_concat([mut, I], '_', Nom),
    reconstruire_k(K, Nom, Mode, Faits), graphe_de(LT, Fs, G).

% tous les cas : Nom-(K, G, Q, LQ)
tous_les_cas(Cs) :-
    findall(Id-c(K, G, Q, LQ), cas_contrat(Id, K, G, Q, LQ), C1),
    cas_tires(Ds),
    findall(t(I, Mode)-c(K, G, Q, LQ), ( member(D, Ds), D = d(I, _, _, _, _, _), member(Mode, [complet, attestees_seules]),
                                          monter(D, Mode, K, G, Q, LQ) ), C2),
    append(C1, C2, Cs).

sat(K, G, Q, LQ, Opts, R) :- catch(satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)|Opts], R), E, R = exception(E)).
vue(K, G, Q, LQ, Opts, V) :- catch(satisfaction:solutions_classees(K, G, Q, [langue_requete(LQ)|Opts], V), E, V = exception(E)).

signaler_mut(Nom, Pbs) :- t_harnais:signaler(Nom, Pbs).

:- begin_tests(noyau_04_mutualisations).

% (a) la vue et le résultat (donc les preuves) : avec mémo, sans mémo, et avec les tables déjà pleines
test(a_vue_et_resultat_identiques_avec_et_sans_memo) :-
    tous_les_cas(Cs), satisfaction:oublier_tables,
    findall(Nom-Pb, ( member(Nom-c(K, G, Q, LQ), Cs),
                      sat(K, G, Q, LQ, [memo(non)], R0), vue(K, G, Q, LQ, [memo(non)], V0),
                      sat(K, G, Q, LQ, [], R1), vue(K, G, Q, LQ, [], V1),      % tables vides, puis pleines
                      sat(K, G, Q, LQ, [], R2), vue(K, G, Q, LQ, [], V2),
                      (   R1 \== R0 -> Pb = resultat(avec(R1), sans(R0))
                      ;   R2 \== R0 -> Pb = resultat_tables_pleines(R2, R0)
                      ;   V1 \== V0 -> Pb = vue(avec(V1), sans(V0))
                      ;   V2 \== V0 -> Pb = vue_tables_pleines(V2, V0) ) ), Mal),
    signaler_mut(a, Mal), Mal == [], length(Cs, N), N > 100.

% (b) budget réduit : même résultat, y compris incomplet et sa date
test(b_budget_reduit_identique_avec_et_sans_memo) :-
    tous_les_cas(Cs), satisfaction:oublier_tables,
    findall(Nom-B-Pb, ( member(Nom-c(K, G, Q, LQ), Cs), member(B, [1, 2, 3, 5, 8, 13, 40]),
                        sat(K, G, Q, LQ, [budget(B), memo(non)], R0), sat(K, G, Q, LQ, [budget(B)], R1),
                        R1 \== R0, Pb = diff(R1, R0) ), Mal),
    signaler_mut(b, Mal), Mal == [],
    % au moins un résultat incomplet à budget réduit : le test éprouve vraiment la date d'épuisement
    aggregate_all(count, ( member(_-c(K, G, Q, LQ), Cs), sat(K, G, Q, LQ, [budget(1)], resultat(incomplet, _, _)) ), Ni),
    Ni > 5.

% (c) échéance passée ou proche, limite de temps : le résultat est complet et celui sans mémo, ou incomplet par temps dépassé
test(c_echeance_passee_identique) :-
    tous_les_cas(Cs), get_time(T0), Passee is T0 - 10,
    findall(Nom-Pb, ( member(Nom-c(K, G, Q, LQ), Cs),
                      sat(K, G, Q, LQ, [echeance(Passee), memo(non)], R0), sat(K, G, Q, LQ, [echeance(Passee)], R1),
                      R1 \== R0, Pb = diff(R1, R0) ), Mal),
    signaler_mut(c1, Mal), Mal == [].
test(c_echeance_proche_complete_ou_interrompue_jamais_conditionnelle) :-
    tous_les_cas(Cs),
    findall(Nom-Pb, ( member(Nom-c(K, G, Q, LQ), Cs), sat(K, G, Q, LQ, [memo(non)], R0),
                      member(D, [0.0, 0.0002, 0.001, 0.005]),
                      get_time(T0), T is T0 + D, sat(K, G, Q, LQ, [echeance(T)], R1),
                      \+ conforme_interruption(R1, R0), Pb = diff(D, R1, R0) ), Mal),
    signaler_mut(c2, Mal), Mal == [].
test(c_limite_de_temps_conforme) :-
    tous_les_cas(Cs),
    findall(Nom-Pb, ( member(Nom-c(K, G, Q, LQ), Cs), sat(K, G, Q, LQ, [memo(non)], R0),
                      member(S, [0.0001, 0.0005, 0.003]), sat(K, G, Q, LQ, [temps(S)], R1),
                      \+ conforme_interruption(R1, R0), Pb = diff(S, R1, R0) ), Mal),
    signaler_mut(c3, Mal), Mal == [].

% un résultat sous échéance : celui du calcul complet, ou le résultat d'un calcul interrompu
conforme_interruption(R, R) :- !.
conforme_interruption(resultat(incomplet, [temps_depasse], incomplet), _).

% (d) après des interruptions, le calcul complet est celui sans mémo ; oublier les tables n'y change rien
test(d_apres_des_interruptions_le_resultat_complet_est_celui_sans_memo) :-
    tous_les_cas(Cs), satisfaction:oublier_tables, get_time(T0), Passee is T0 - 1,
    findall(Nom-Pb, ( member(Nom-c(K, G, Q, LQ), Cs),
                      sat(K, G, Q, LQ, [echeance(Passee)], _),
                      forall(member(B, [1, 2, 3]), sat(K, G, Q, LQ, [budget(B)], _)),
                      forall(member(S, [0.0001, 0.0003]), sat(K, G, Q, LQ, [temps(S)], _)),
                      sat(K, G, Q, LQ, [], R1), vue(K, G, Q, LQ, [], V1),
                      sat(K, G, Q, LQ, [memo(non)], R0), vue(K, G, Q, LQ, [memo(non)], V0),
                      satisfaction:oublier_tables, sat(K, G, Q, LQ, [], R2),
                      (   R1 \== R0 -> Pb = resultat(R1, R0)
                      ;   V1 \== V0 -> Pb = vue(V1, V0)
                      ;   R2 \== R0 -> Pb = apres_oubli(R2, R0) ) ), Mal),
    signaler_mut(d, Mal), Mal == [].

% (e) aucune table entière n'est partielle : chaque fermeture de Dijkstra (t_dij) et d'accessibilité (t_reach_liste, t_reach)
% écrite a son marqueur, après toutes ces interruptions
test(e_les_tables_ne_sont_jamais_incompletes) :-
    tous_les_cas(Cs), get_time(T0), Passee is T0 - 1,
    forall(( member(_-c(K, G, Q, LQ), Cs), member(O, [[echeance(Passee)], [budget(2)], [temps(0.0002)], []]) ),
           sat(K, G, Q, LQ, O, _)),
    findall(K0-S0, ( satisfaction:t_dij(_, K0-S0-_, _), \+ satisfaction:t_dij_ok(_, K0-S0, _) ), M1),
    findall(K0-Mo-N, ( satisfaction:t_reach_liste(_, K0-Mo-N, _), \+ satisfaction:t_reach_ok(_, K0-Mo-N, _) ), M2),
    findall(K0-Mo-N, ( satisfaction:t_reach(_, K0-Mo-N-_, _), \+ satisfaction:t_reach_ok(_, K0-Mo-N, _) ), M3),
    assertion(M1 == []), assertion(M2 == []), assertion(M3 == []).

% (f) le même module de K, réécrit avec d'autres faits : aucune table de l'ancien K ne sert pour le nouveau
test(f_un_k_modifie_invalide_les_tables) :-
    cas_tires(Ds), satisfaction:oublier_tables,
    findall(I-Pb, ( nth1(I, Ds, D1), nth1(I, Ds, D2, _), I2 is I mod 7 + 1, nth1(I2, Ds, D2b),
                    D2 = D1, D1 = d(_, F1, LT1, LQ1, Fs1, Q1), D2b = d(_, F2, LT2, LQ2, Fs2, Q2),
                    M = k04mut_invalidation,
                    reconstruire_k(M, inv, complet, F1), graphe_de(LT1, Fs1, G1),
                    sat(M, G1, Q1, LQ1, [], _), vue(M, G1, Q1, LQ1, [], _),
                    reconstruire_k(M, inv, complet, F2), graphe_de(LT2, Fs2, G2),
                    sat(M, G2, Q2, LQ2, [], R1), vue(M, G2, Q2, LQ2, [], V1),
                    sat(M, G2, Q2, LQ2, [memo(non)], R0), vue(M, G2, Q2, LQ2, [memo(non)], V0),
                    (   R1 \== R0 -> Pb = resultat(R1, R0) ; V1 \== V0 -> Pb = vue(V1, V0) ) ), Mal),
    signaler_mut(f, Mal), Mal == [].

:- end_tests(noyau_04_mutualisations).
