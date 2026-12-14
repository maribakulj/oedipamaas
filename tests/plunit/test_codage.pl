/*  Tests du codage (codage.pl), sans donnée : un index de requêtes compilées écrit ici, les K de test. Contre-exemples
    du 27/11 : la complétude perdue entre le noyau et le résultat ; l'index qui excluait les types entiers et ne fermait
    pas les alias ; la condition suffisante et la nécessaire confondues (une suffisante réfutée prise pour une notation
    réfutée).  */
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(connaissances_essai).
:- use_module(connaissances_gen, []).          % appelé qualifié ; connaissances_essai est importé
:- use_module(adaptation_04, [k04/3]).        % 0.3 -> 0.4 : les K de test, adaptés (adaptation_04.pl)
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- consult(test_noyau_semantique).          % graphe_cas/2
:- consult(generateur_noyau).               % graphe_aleatoire/1, requete_aleatoire/1

:- dynamic requetes_index:requete_compilee/8.

index_essai :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree(N, Su, Ne, St), assertz(requetes_index:requete_compilee(N, essai, classe, Su, Ne, St, [], f))),
    codage:reindexer.
entree('A', requete('A', type(v(x), lion)), aucune, compilee).
entree('B', requete('B', type(v(x), 1000)), aucune, compilee).                    % un type entier
entree('C', requete('C', nom(v(x), ['HIERONYMUS'])), aucune, compilee).           % par une chaîne d'alias
entree('D', requete('D', et([type(v(x), homme), nom(v(x), ['PIERRE'])])), requete('D', type(v(x), homme)), compilee).
entree('E', requete('E', role(v(e), agent, v(x))), aucune, partielle).            % sans atome lexical : « toujours »
entree('F', requete('F', type(v(x), tigre)), requete('F', type(v(x), felin)), compilee).
entree('G', requete('G', ou([type(v(x), lion)])), requete('G', type(v(x), lion)), compilee).   % suffisante mal formée

graphe_essai(G) :-
    graphe_cas([entite(e1, lionne, p_1), entite(e2, homme, p_2), nom(n1, e2, pierre, p_3), neg(n1),
                entite(e3, homme, p_4), nom(n2, e3, girolamo, p_5), evenement(v1, tenir, p_6), role(v1, agent, e3)], G).

coder_essai(Mode, Opts, R) :-
    graphe_essai(G), k04(connaissances_essai, [fr, essai], K), coder(essai, G, Mode, [k(K), normaliser(non)|Opts], R).

positifs(R, Ps) :-
    findall(N-S, ( member(code(N, S, _, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]) ), Ps0),
    sort(Ps0, Ps).

:- begin_tests(codage, [setup(index_essai)]).

test(type_entier_trouve_par_l_index) :-
    coder_essai(indexe, [], R), memberchk(code('B', etablissable, _, annexe(complet, aucune)), R).
test(alias_en_chaine_trouve_par_l_index) :-
    coder_essai(indexe, [], R), memberchk(code('C', etablissable, _, _), R).
test(indexe_egal_exhaustif) :-
    coder_essai(indexe, [], Ri), coder_essai(exhaustif, [], Rx), positifs(Ri, Pi), positifs(Rx, Px), Pi == Px, Pi \== [].
test(suffisante_refutee_n_est_pas_la_notation_refutee) :-
    coder_essai(exhaustif, [], R), memberchk(code('D', S, _, annexe(_, Nec)), R),
    S == suffisante_ecartee, Nec == etablie.            % la nécessaire (un homme) est établie
test(necessaire_seule) :-                                % la suffisante (un tigre) est inconnue ; la nécessaire établie
    coder_essai(exhaustif, [], R), memberchk(code('F', sans_suffisante, [], annexe(complet, etablie)), R).
test(incomplet_garde_jusqu_a_la_sortie) :-
    coder_essai(exhaustif, [budget(1)], R),
    forall(member(code(_, S, _, annexe(C, _)), R), ( S == incomplet -> C == incomplet ; true )),
    once(member(code(_, _, _, annexe(incomplet, _)), R)).
test(mal_formee_signalee_jamais_perdue) :-
    coder_essai(exhaustif, [], R), memberchk(code('G', suffisante_mal_formee, _, annexe(complet, etablie)), R).
test(rejet_explicite_de_rien) :-                          % aucun statut ne dit « notation réfutée »
    coder_essai(exhaustif, [], R), \+ member(code(_, ecarte, _, _), R).

:- end_tests(codage).

% --- Les assertions dérivées (lot 3) : jamais des prémisses déductives ; une conclusion qui en dépend les cite -------

index_derivations :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree_d(N, Su, St), assertz(requetes_index:requete_compilee(N, essai, classe, Su, aucune, St, [], f))),
    codage:reindexer.
% « l'arche flotte » : l'agent n'est pas dit (R2, hypothétique : le participant unique est aussi agent)
entree_d('H', requete('H', et([type(v(x), arche), evenement(v(e), flotter), role(v(e), agent, v(x))])), compilee).
entree_d('I', requete('I', et([type(v(x), arche), evenement(v(e), flotter), role(v(e), theme, v(x))])), compilee).
arche_d(G) :- graphe_cas([entite(e1, arche, p_1), evenement(v1, flotter, p_2), role(v1, theme, e1)], G).
coder_d(Opts, R) :- arche_d(G), k04(connaissances_essai, [fr, essai], K), coder(essai, G, indexe, [k(K)|Opts], R).

:- begin_tests(codage_derivations, [setup(index_derivations)]).

test(sans_l_option_rien_n_est_derive) :-
    coder_d([], R), \+ memberchk(code('H', conditionnel_par_derivation, _, _), R),
    \+ ( memberchk(code('H', S, _, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]) ).
test(conditionnel_par_derivation_avec_sa_provenance) :-
    coder_d([derivations(oui)], R),
    memberchk(code('H', conditionnel_par_derivation, derivation(Hs, Ps), annexe(complet, aucune)), R),
    Hs == [derivation(role(v1, agent, e1), r2, hypothetique, [evenement(v1, flotter, p_2), role(v1, theme, e1)])],
    Ps = [_|_].
test(les_preuves_valent_sur_le_graphe_et_les_seules_hypotheses) :-
    coder_d([derivations(oui)], R), memberchk(code('H', _, derivation(Hs, Ps), _), R),
    arche_d(G0), findall(F, member(derivation(F, _, _, _), Hs), Fs), append(G0, Fs, G1), sort(G1, G),
    requetes_index:requete_compilee('H', essai, _, Q, _, _, _, _), k04(connaissances_essai, [fr, essai], K),
    forall(member(P, Ps), verificateur:verifier(K, G, Q, essai, P, accepte)),
    arche_d(Gs), \+ forall(member(P, Ps), verificateur:verifier(K, Gs, Q, essai, P, accepte)).
test(le_codage_deductif_est_inchange) :-
    coder_d([], R0), coder_d([derivations(oui)], R1),
    exclude([code(_, S, _, _)]>>(S == conditionnel_par_derivation), R1, R1d),
    findall(N, member(code(N, conditionnel_par_derivation, _, _), R1), Nd),
    exclude([code(N, _, _, _)]>>memberchk(N, ['H']), R0, R0d),
    Nd == ['H'], R1d == R0d,
    memberchk(code('I', etablissable, _, _), R1).

:- end_tests(codage_derivations).

% --- NOYAU 0.4, Q3 : les preuves conditionnelles trouvées avant une interruption (docs/NOYAU_0_4.md, l. 21-24) ----------------
%
% Spécification : codage:preuves_avant_interruption/1 rend, pour chaque notation dont la suffisante a été interrompue
% (échéance ou budget) après avoir certifié des solutions sous hypothèses, ces preuves : COMPLÈTES (une solution entière :
% toutes les variables de la requête liées, une justification par atome), jamais partielles, acceptées par le vérificateur sur le
% graphe et la requête rendus avec elles ; elles ne sont dans aucun code, dont le statut reste « incomplet » (D32) ; sans
% interruption, la liste est vide ; chaque coder/5 repart d'une liste vide.
% Le moteur n'a pas de point d'arrêt à une date donnée : l'échéance est SIMULÉE de façon déterministe par une enveloppe de
% satisfaction:certifiable/5 (appelé une fois par solution certifiée, juste avant qu'elle soit gardée) qui, après la première
% solution sous hypothèses de chaque requête, met l'échéance de la requête dans le passé : la requête suivante (le prochain appui
% examiné) lève temps_depasse. L'enveloppe est retirée au nettoyage. Le budget, lui, est réel : un budget de 2 appuis.

index_q3 :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree_q3(N, Su), assertz(requetes_index:requete_compilee(N, essai, classe, Su, aucune, compilee, [], f))),
    codage:reindexer.
entree_q3('P', requete('P', type(v(x), fruit))).                                          % une variable
entree_q3('Q', requete('Q', et([type(v(x), fruit), type(v(y), forme)]))).                  % deux variables
% « pomme » est un fruit ou un objet, « poire » un fruit ou une forme : chaque solution est sous hypothèse de sens
graphe_q3(G) :-
    graphe_cas([entite(e1, pomme, p_1), entite(e2, pomme, p_2), entite(e3, poire, p_3), entite(e4, poire, p_4)], G).
nettoyer_q3 :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.

coder_q3(Opts, R, K, G) :-
    graphe_q3(G), k04(connaissances_essai, [fr, essai], K),
    coder(essai, G, indexe, [k(K), normaliser(non)|Opts], R).

% l'échéance simulée : après la première solution sous hypothèses de chaque requête, l'échéance de son module est passée
avec_echeance_simulee(Goal) :-
    setup_call_cleanup(
        wrap_predicate(satisfaction:certifiable(_, M, _, _, Cl), echeance_q3, W,
                       ( call(W),
                         (   nonvar(Cl), Cl = sous_hypotheses(_)
                         ->  get_time(T), Passee is T - 1.0, retractall(M:echeance(_)), assertz(M:echeance(Passee))
                         ;   true
                         ))),
        once(Goal),
        unwrap_predicate(satisfaction:certifiable/5, echeance_q3)).

% les preuves de chaque notation d'un calcul COMPLET : la référence de ce qu'une interruption peut avoir trouvé
preuves_completes(R, N, Ps) :- memberchk(code(N, conditionnel, Ps, _), R).

:- begin_tests(codage_preuves_avant_interruption, [setup(index_q3), cleanup(nettoyer_q3)]).

test(sans_interruption_la_liste_est_vide) :-
    coder_q3([], R, _, _), codage:preuves_avant_interruption(L),
    assertion(L == []),
    assertion(memberchk(code('P', conditionnel, _, annexe(complet, _)), R)).

test(echeance_apres_une_preuve_conditionnelle) :-
    coder_q3([], Rc, _, _), preuves_completes(Rc, 'P', Tous), length(Tous, NTous), assertion(NTous >= 2),
    get_time(T0), Loin is T0 + 3600.0,
    avec_echeance_simulee(coder_q3([echeance(Loin)], R, K, G)),
    codage:preuves_avant_interruption(L),
    % le statut : « incomplet », sans conclusion, sans preuve dans le code (D32) ; le complet vaut incomplet
    assertion(memberchk(code('P', incomplet, [temps_depasse], annexe(incomplet, _)), R)),
    assertion(\+ ( member(code(_, _, D, _), R), sub_term(preuve(_, _, _, _, _, _), D) )),
    % la preuve trouvée avant l'interruption : une, complète, la même que celle du calcul complet, et que le vérificateur accepte
    memberchk(interrompue('P', G1, Q1, Ps), L),
    assertion(G1 == G), assertion(Q1 = requete('P', type(v(x), fruit))),
    Ps = [P1], assertion(memberchk(P1, Tous)),
    assertion(verificateur:verifier(K, G1, Q1, essai, P1, accepte)),
    assertion(P1 = preuve('P', _, _, [v(x)-_], [_], [hyp(lecture_sens, sens_suppose(_, _, fruit))])).

test(jamais_une_preuve_partielle) :-          % la requête à deux variables : aucune substitution partielle
    coder_q3([], Rc, _, _), preuves_completes(Rc, 'Q', Tous), assertion(Tous = [_, _|_]),
    get_time(T0), Loin is T0 + 3600.0,
    avec_echeance_simulee(coder_q3([echeance(Loin)], _, K, _)),
    codage:preuves_avant_interruption(L),
    memberchk(interrompue('Q', G, Q, Ps), L), Ps = [_|_],
    forall(member(P, Ps),
           ( assertion(P = preuve('Q', _, _, [v(x)-_, v(y)-_], [_, _], [_, _])),
             assertion(memberchk(P, Tous)),
             assertion(verificateur:verifier(K, G, Q, essai, P, accepte)) )).

test(les_preuves_ne_changent_ni_les_codes_ni_leur_statut) :-
    % les codes d'un calcul interrompu sont ceux que le calcul interrompu aurait rendus sans demander les preuves : le même
    % calcul, rejoué, rend les mêmes codes et les mêmes preuves (déterminisme)
    get_time(T0), Loin is T0 + 3600.0,
    avec_echeance_simulee(coder_q3([echeance(Loin)], R1, _, _)), codage:preuves_avant_interruption(L1),
    avec_echeance_simulee(coder_q3([echeance(Loin)], R2, _, _)), codage:preuves_avant_interruption(L2),
    assertion(R1 == R2), assertion(L1 == L2), assertion(L1 = [_, _]),
    assertion(forall(member(code(_, S, _, _), R1), S == incomplet)).

test(chaque_calcul_repart_d_une_liste_vide) :-
    get_time(T0), Loin is T0 + 3600.0,
    avec_echeance_simulee(coder_q3([echeance(Loin)], _, _, _)),
    codage:preuves_avant_interruption(L1), assertion(L1 = [_|_]),
    coder_q3([echeance(Loin)], R, _, _), codage:preuves_avant_interruption(L2),
    assertion(L2 == []), assertion(memberchk(code('P', conditionnel, _, annexe(complet, _)), R)).

test(budget_epuise_apres_des_preuves_conditionnelles) :-          % interruption réelle, sans simulation
    coder_q3([], Rc, _, _), preuves_completes(Rc, 'P', Tous),
    coder_q3([budget(2)], R, K, _), codage:preuves_avant_interruption(L),
    assertion(memberchk(code('P', incomplet, [partiel(_, _)], annexe(incomplet, _)), R)),
    memberchk(interrompue('P', G, Q, Ps), L), Ps = [_|_],
    forall(member(P, Ps),
           ( assertion(memberchk(P, Tous)), assertion(verificateur:verifier(K, G, Q, essai, P, accepte)) )),
    length(Ps, N), length(Tous, NT), assertion(N < NT).

test(l_enveloppe_de_la_simulation_est_retiree) :-                 % aucun état laissé derrière les tests
    avec_echeance_simulee(true),
    assertion(\+ current_predicate_wrapper(satisfaction:certifiable(_, _, _, _, _), echeance_q3, _, _)).

:- end_tests(codage_preuves_avant_interruption).

% --- Indexé et exhaustif : mêmes résultats positifs, sur des graphes et des requêtes tirés ---------------------------

index_genere(N) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(between(1, N, I), ( atom_concat(q, I, Id), requete_aleatoire(requete(_, F)),
                               assertz(requetes_index:requete_compilee(Id, gen, classe, requete(Id, F), aucune, compilee, [], f)) )),
    forall(member(Id-F, [qi1-type(v(x), 801), qi2-type(v(x), a1), qa-nom(v(x), ['X']), qb-nom(v(x), ['XA'])]),
           assertz(requetes_index:requete_compilee(Id, gen, classe, requete(Id, F), aucune, compilee, [], f))),
    codage:reindexer.

:- begin_tests(codage_generatif).

test(indexe_egal_exhaustif_sur_des_tirages) :-
    set_random(seed(20261127)), index_genere(80),
    findall(G, ( between(1, 120, _), graphe_aleatoire(G) ), Gs),
    forall(member(G, Gs),
           ( k04(connaissances_gen, [fr, gen], Kg),
             coder(gen, G, indexe, [k(Kg), normaliser(non)], Ri),
             coder(gen, G, exhaustif, [k(Kg), normaliser(non)], Rx),
             positifs(Ri, Pi), positifs(Rx, Px),
             ( Pi == Px -> true ; format(user_error, "indexé ~w, exhaustif ~w~n", [Pi, Px]), fail ) )),
    k04(connaissances_gen, [fr, gen], Kg2),
    aggregate_all(count, ( member(G, Gs), coder(gen, G, exhaustif, [k(Kg2), normaliser(non)], R),
                           positifs(R, [_|_]) ), Np),
    Np > 10.

:- end_tests(codage_generatif).
