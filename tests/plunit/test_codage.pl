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
