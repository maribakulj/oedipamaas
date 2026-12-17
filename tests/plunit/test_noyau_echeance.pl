/*  L'échéance du noyau (docs/NOYAU.md, § 4.5 ; docs/INTEGRATION_NOYAU.md, « le délai doux passe par le noyau ») : l'option
    echeance(T), un instant absolu (get_time/1), honorée par satisfaire/5 et par satisfaire_lot/5, transmise par codage:coder/5.
    Sans donnée ni lecteur. Ce que ces tests tiennent, d'après la spécification et non d'après la sortie du moteur :
      1. une échéance lointaine ne change rien : mêmes résultats que sans option (satisfaire, satisfaire_lot, codage), avec
         ou sans budget ;
      2. une échéance déjà passée donne resultat(incomplet, [temps_depasse], incomplet) à chaque requête bien formée, et
         jamais autre chose : ni conclusion négative, ni etablie_sous_hypotheses, ni preuve (D32) ; une requête mal formée
         reste une erreur (satisfaire/5) ou mal_formee(Erreurs) (satisfaire_lot/5), un graphe invalide une erreur ;
      3. une échéance au milieu du calcul : le résultat est celui du calcul complet (alors complet, ses preuves passent par
         le vérificateur) ou resultat(incomplet, [temps_depasse], incomplet), jamais un statut négatif d'un calcul interrompu ;
      4. un code interrompu a satisfaction.necessaire nul dans la sortie (sortie_noyau.pl) ;
      5. le contrôle est coopératif : aucun call_with_time_limit dans le noyau pour l'échéance.  */
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(adaptation_04).                  % 0.3 -> 0.4 : K adapté, langue_requete(fr) (adaptation_04.pl)
:- use_module('../../oedipamaas/socle/verificateur', []).   % verifier/5 : adaptation_04.pl
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module(connaissances_gen, []).
:- use_module(connaissances_essai).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- encoding(utf8).

:- consult(generateur_noyau).               % graphe_aleatoire/1, requete_aleatoire/1, cas_generatifs/1
:- consult(test_noyau_semantique).          % graphe_cas/2

kg(connaissances_gen).

dans(Secondes, T) :- get_time(N), T is N + Secondes.
passee(T) :- get_time(N), T is N - 1.0.
lointaine(T) :- dans(3600.0, T).

kes(connaissances_essai).

cas(G, Q) :- graphe_aleatoire(G), requete_aleatoire(Q).

% un lot de quelques requêtes tirées au hasard, plus une mal formée et un terme qui n'est pas une requête
lot_de_requetes([requete(r1, F1), requete(r2, F2), requete(r3, F3), requete(mauvaise, ou([type(v(x), a)])), pas_une_requete]) :-
    requete_aleatoire(requete(_, F1)), requete_aleatoire(requete(_, F2)), requete_aleatoire(requete(_, F3)).
nombre_de_cas(N) :- cas_generatifs(N0), N is min(N0, 400).

interrompu(resultat(incomplet, [temps_depasse], incomplet)).

% un graphe lourd : N entités avec tous les qualificatifs d'une assertion de l'auteur.
%   pos     N entités positives de types a1/a2 (sous a) : trois référents de type a, N^3 solutions certifiables (etablie) ;
%   mixte   une sur trois niée : des solutions vraies non certifiables (non_certifiee) ;
%   neg     N entités niées de type a, chacune seule dans sa classe : « pas de a » nie le type de tout référent ancré, N^3
%           substitutions fausses (ecartee) ;
%   contra  N entités positives de type a, chacune jumelée (coref) à une entité niée : la classe a un membre présent, la
%           négation est prédicative, les atomes ont des appuis des deux signes (contradictoire).
% Un calcul de l'ordre de la demi-seconde pour N = 8, que les échéances viennent couper à diverses hauteurs.
lourd(N, Signe, G) :-
    numlist(1, N, Is),
    findall(entite(E, T, p_0), ( member(I, Is), atom_concat(e, I, E), type_de(Signe, I, T) ), Es0),
    findall(entite(J, a, p_0), ( Signe == contra, member(I, Is), atom_concat(j, I, J) ), Es1),
    findall(coref(E, J), ( Signe == contra, member(I, Is), atom_concat(e, I, E), atom_concat(j, I, J) ), Cs),
    append(Es0, Es1, Es),
    findall(Q, ( member(entite(E, _, _), Es), polarite_de(Signe, E, Po),
                 member(Q, [polarite(E, Po), modalite(E, affirme), portee(E, represente), enonciateur(E, auteur)]) ), Qs),
    append([[texte("x"), doc(fr, inconnu)], Es, Cs, Qs, [passage(p_0, 0, 1)]], G).
type_de(pos, I, T) :- ( I mod 2 =:= 0 -> T = a1 ; T = a2 ).
type_de(mixte, I, T) :- type_de(pos, I, T).
type_de(neg, _, a).
type_de(contra, _, a).
polarite_de(pos, _, pos).
polarite_de(neg, _, neg).
polarite_de(contra, E, Po) :- ( sub_atom(E, 0, _, _, j) -> Po = neg ; Po = pos ).
polarite_de(mixte, E, Po) :- sub_atom(E, 1, _, 0, I0), atom_number(I0, I), ( I mod 3 =:= 0 -> Po = neg ; Po = pos ).
q_lourde(requete(q, et([type(v(x), a), type(v(y), a), type(v(z), a)]))).

:- begin_tests(echeance_lointaine).

test(satisfaire_identique_sans_option) :-
    set_random(seed(20261206)), nombre_de_cas(N), kg(K), lointaine(T),
    findall(G-Q, ( between(1, N, _), cas(G, Q),
                   satisfaire(K, G, Q, [], R0), satisfaire(K, G, Q, [echeance(T)], R1), R0 \== R1 ), Ecarts),
    assertion(Ecarts == []).
test(satisfaire_identique_avec_budget) :-       % le budget reste le seul à interrompre : mêmes résultats, mêmes incomplets
    set_random(seed(20261207)), nombre_de_cas(N), kg(K), lointaine(T),
    findall(B-G-Q, ( between(1, N, _), cas(G, Q), member(B, [1, 2, 3, 5, 8, inf]),
                     satisfaire(K, G, Q, [budget(B)], R0), satisfaire(K, G, Q, [budget(B), echeance(T)], R1), R0 \== R1 ),
            Ecarts),
    assertion(Ecarts == []).
test(lot_identique_sans_option) :-
    set_random(seed(20261208)), nombre_de_cas(N), kg(K), lointaine(T),
    findall(G-Qs, ( between(1, N, _), graphe_aleatoire(G), lot_de_requetes(Qs),
                    satisfaire_lot(K, G, Qs, [], R0), satisfaire_lot(K, G, Qs, [echeance(T)], R1), R0 \== R1 ), Ecarts),
    assertion(Ecarts == []).
test(lot_identique_avec_budget) :-
    set_random(seed(20261209)), nombre_de_cas(N), kg(K), lointaine(T),
    findall(B-G-Qs, ( between(1, N, _), graphe_aleatoire(G), lot_de_requetes(Qs), member(B, [1, 3, 6]),
                      satisfaire_lot(K, G, Qs, [budget(B)], R0), satisfaire_lot(K, G, Qs, [budget(B), echeance(T)], R1),
                      R0 \== R1 ), Ecarts),
    assertion(Ecarts == []).
test(le_lot_est_identique_aux_requetes_prises_une_a_une) :-
    set_random(seed(20261210)), nombre_de_cas(N), kg(K), lointaine(T),
    findall(G-Qs, ( between(1, N, _), graphe_aleatoire(G), lot_de_requetes(Qs),
                    satisfaire_lot(K, G, Qs, [echeance(T)], Rs),
                    \+ forall(( member(Q, Qs), Q = requete(Id, _), \+ memberchk(Id-mal_formee(_), Rs) ),
                              ( memberchk(Id-R, Rs), satisfaire(K, G, Q, R1), R == R1 )) ), Ecarts),
    assertion(Ecarts == []).
test(les_preuves_rendues_avant_l_echeance_sont_completes_et_verifiees) :-
    kg(K), lourd(4, pos, G), q_lourde(Q), lointaine(T),
    satisfaire(K, G, Q, [budget(inf), echeance(T)], resultat(etablie, Ps, complet)),
    length(Ps, 64),
    forall(member(P, Ps), verifier(K, G, Q, P, accepte)).
test(le_budget_epuise_garde_sa_regle_avec_une_echeance) :-    % NOYAU § 4.5 : budget épuisé après une solution vraie : etablie
    kg(K), lointaine(T),
    graphe_cas([entite(e1, lion, p_1)], G), kes(Ke),
    satisfaire(Ke, G, requete(f, type(v(x), lion)), [budget(1), echeance(T)], resultat(etablie, [_|_], incomplet)),
    K == K.
:- end_tests(echeance_lointaine).

:- begin_tests(echeance_passee).

test(satisfaire_toute_requete_bien_formee_est_incomplete) :-
    set_random(seed(20261211)), nombre_de_cas(N), kg(K), passee(T),
    findall(G-Q-R, ( between(1, N, _), cas(G, Q), satisfaire(K, G, Q, [echeance(T)], R), \+ interrompu(R) ), Ecarts),
    assertion(Ecarts == []).
test(satisfaire_budget_ou_non_toujours_incomplet) :-          % même avec un budget : l'échéance prime, rien de partiel
    set_random(seed(20261212)), nombre_de_cas(N), kg(K), passee(T),
    findall(G-Q-R, ( between(1, N, _), cas(G, Q), member(B, [1, 4, inf]),
                     satisfaire(K, G, Q, [budget(B), echeance(T)], R), \+ interrompu(R) ), Ecarts),
    assertion(Ecarts == []).
test(lot_incomplet_pour_toute_requete_bien_formee_erreur_dite_pour_les_autres) :-
    set_random(seed(20261213)), nombre_de_cas(N), kg(K), passee(T),
    findall(G-Qs-Rs, ( between(1, N, _), graphe_aleatoire(G), lot_de_requetes(Qs), satisfaire_lot(K, G, Qs, [echeance(T)], Rs),
                       \+ lot_en_retard(Qs, Rs) ), Ecarts),
    assertion(Ecarts == []).
% chaque requête bien formée : Id-incomplet ; une mal formée garde mal_formee(Erreurs) ; ce qui n'est pas une requête, inconnu
lot_en_retard(Qs, Rs) :-
    length(Qs, N), length(Rs, N),
    forall(( nth1(I, Qs, Q), nth1(I, Rs, Id-R) ),
           (   nonvar(Q), Q = requete(Id0, F)
           ->  Id == Id0,
               (   requetes:bien_formee(requete(Id0, F), []) -> interrompu(R) ; R = mal_formee([_|_]) )
           ;   Id == inconnu, R = mal_formee([pas_une_requete(Q)])
           )).
test(jamais_une_conclusion_negative_ni_sous_hypotheses_ni_preuve) :-
    set_random(seed(20261214)), nombre_de_cas(N), kg(K), passee(T),
    findall(S, ( between(1, N, _), cas(G, Q), satisfaire(K, G, Q, [echeance(T)], resultat(S, Els, _)),
                 ( S \== incomplet ; Els \== [temps_depasse] ) ), Ecarts),
    assertion(Ecarts == []).
test(une_requete_qui_aurait_ete_ecartee_ou_etablie_est_incomplete) :-    % le calcul complet dit autre chose
    kg(K), passee(T), kes(Ke),
    graphe_cas([entite(e1, lion, p_1), neg(e1)], G1), graphe_cas([entite(e1, lion, p_1)], G2),
    Q = requete(q, type(v(x), lion)),
    satisfaire(Ke, G1, Q, resultat(ecartee, _, complet)), satisfaire(Ke, G2, Q, resultat(etablie, _, complet)),
    satisfaire(Ke, G1, Q, [echeance(T)], R1), satisfaire(Ke, G2, Q, [echeance(T)], R2),
    interrompu(R1), interrompu(R2), K == K.
test(requete_mal_formee_reste_une_erreur, [throws(error(requete_mal_formee(q, _), _))]) :-
    kg(K), passee(T), graphe_cas([entite(e1, lion, p_1)], G),
    satisfaire(K, G, requete(q, ou([type(v(x), lion)])), [echeance(T)], _).
test(requete_pas_une_requete_reste_une_erreur, [throws(error(requete_mal_formee(_, _), _))]) :-
    kg(K), passee(T), graphe_cas([entite(e1, lion, p_1)], G), satisfaire(K, G, pas_une_requete, [echeance(T)], _).
test(graphe_invalide_reste_une_erreur, [throws(error(graphe_invalide(_), _))]) :-
    kg(K), passee(T), satisfaire(K, [bizarre(1)], requete(q, type(v(x), lion)), [echeance(T)], _).
test(lot_graphe_invalide_reste_une_erreur, [throws(error(graphe_invalide(_), _))]) :-
    kg(K), passee(T), satisfaire_lot(K, [bizarre(1)], [requete(q, type(v(x), lion))], [echeance(T)], _).
test(echeance_invalide, [forall(member(O, [[echeance(abc)], [echeance(_)], [echeance(1, 2)]])),
                         throws(error(options_invalides(_), _))]) :-
    kg(K), graphe_cas([entite(e1, lion, p_1)], G),
    satisfaire(K, G, requete(q, type(v(x), lion)), O, _).
test(le_module_temporaire_est_nettoye) :-
    kg(K), passee(T), graphe_cas([entite(e1, lion, p_1)], G),
    findall(M, ( current_module(M), sub_atom(M, 0, _, _, '$temp') ), M0),
    satisfaire(K, G, requete(q, type(v(x), lion)), [echeance(T)], _),
    findall(M, ( current_module(M), sub_atom(M, 0, _, _, '$temp') ), M1),
    assertion(M0 == M1).

:- end_tests(echeance_passee).

% --- Une échéance au milieu du calcul ------------------------------------------------------------------------------------
%
% Le calcul complet donne le statut de référence et sa durée D ; des échéances à diverses fractions de D coupent le calcul à
% diverses hauteurs (la lecture du graphe, l'examen des appuis, la mise en forme des preuves). Chaque résultat est celui du
% calcul complet ou resultat(incomplet, [temps_depasse], incomplet) : un calcul interrompu n'est jamais un autre statut.

duree_et_reference(K, G, Q, D, R0) :-
    get_time(T0), satisfaire(K, G, Q, [budget(inf)], R0), get_time(T1), D is T1 - T0.

au_milieu(Signe, StatutAttendu) :- au_milieu(Signe, StatutAttendu, 8, lourd).
% Lourd = lourd : le calcul est assez long pour que la plus petite fraction le coupe ; leger : on ne vérifie que la règle
au_milieu(Signe, StatutAttendu, N, Lourd) :-
    kg(K), lourd(N, Signe, G), q_lourde(Q),
    duree_et_reference(K, G, Q, D, R0), R0 = resultat(StatutAttendu, _, complet),
    ( Lourd == lourd -> assertion(D > 0.02) ; true ),            % assez long pour que des fractions aient un sens
    findall(F-R, ( member(F, [0.02, 0.1, 0.25, 0.4, 0.55, 0.7, 0.85, 1.1, lointaine]),
                   ( F == lointaine -> lointaine(T) ; dans(F * D, T) ),
                   satisfaire(K, G, Q, [budget(inf), echeance(T)], R) ), Rs),
    forall(member(_-R, Rs), ( R == R0 ; interrompu(R) )),
    forall(member(_-resultat(S, Els, _), Rs),
           ( S == StatutAttendu -> true ; S == incomplet, Els == [temps_depasse] )),
    ( Lourd == lourd -> Rs = [_-Premier|_], assertion(interrompu(Premier)) ; true ),   % 2 % de D : coupé
    last(Rs, _-Dernier), assertion(Dernier == R0).                           % échéance lointaine : complet, identique

:- begin_tests(echeance_au_milieu).

test(etablie_coupee_ou_complete) :- au_milieu(pos, etablie).
test(ecartee_jamais_coupee_en_negatif) :- au_milieu(neg, ecartee, 8, leger).
test(contradictoire_jamais_coupee_en_negatif) :- au_milieu(contra, contradictoire).
test(non_certifiee_jamais_coupee_en_negatif) :- au_milieu(mixte, non_certifiee, 10, lourd).
test(une_echeance_au_milieu_ne_donne_jamais_etablie_sous_hypotheses_ni_conclusion_negative) :-
    set_random(seed(20261215)), nombre_de_cas(N), kg(K),
    findall(S, ( between(1, N, _), cas(G, Q), duree_et_reference(K, G, Q, D, _),
                 member(F, [0.05, 0.3, 0.6]), dans(F * D, T), satisfaire(K, G, Q, [echeance(T)], resultat(S, Els, C)),
                 C == incomplet, \+ ( S == incomplet, Els == [temps_depasse] ) ), Ecarts),
    assertion(Ecarts == []).
test(le_lot_coupe_au_milieu_rend_une_liste_de_resultats_coherents) :-
    % les requêtes d'avant l'échéance sont complètes, celles d'après sont toutes incomplètes (l'échéance est commune)
    kg(K), lourd(7, pos, G), q_lourde(Q), Q = requete(_, F),
    Qs = [requete(a, F), requete(b, F), requete(c, F), requete(d, F), requete(e, F), requete(f, F)],
    get_time(T0), satisfaire_lot(K, G, Qs, [budget(inf)], R0), get_time(T1), D is T1 - T0,
    dans(D / 3, T), satisfaire_lot(K, G, Qs, [budget(inf), echeance(T)], Rs),
    pairs_keys(Rs, Ids), assertion(Ids == [a, b, c, d, e, f]), pairs_values(Rs, Vs), pairs_values(R0, Vs0),
    findall(X, ( nth1(I, Vs, V), nth1(I, Vs0, V0), ( V == V0 -> X = complet ; interrompu(V) -> X = coupe ; X = autre ) ), Xs),
    assertion(\+ memberchk(autre, Xs)),
    assertion(memberchk(coupe, Xs)),
    % dès qu'une requête est coupée, toutes les suivantes le sont
    append(_, [coupe|Apres], Xs), !, assertion(\+ memberchk(complet, Apres)).

:- end_tests(echeance_au_milieu).

% --- Le codage et la sortie ------------------------------------------------------------------------------------------------

:- dynamic requetes_index:requete_compilee/8.

index_echeance :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree(N, Su, Ne, St), assertz(requetes_index:requete_compilee(N, essai, classe, Su, Ne, St, [], f))),
    codage:reindexer.
entree('A', requete('A', type(v(x), lion)), aucune, compilee).
entree('D', requete('D', et([type(v(x), homme), nom(v(x), ['PIERRE'])])), requete('D', type(v(x), homme)), compilee).
entree('F', requete('F', type(v(x), tigre)), requete('F', type(v(x), felin)), compilee).
entree('G', requete('G', ou([type(v(x), lion)])), requete('G', type(v(x), lion)), compilee).   % suffisante mal formée

graphe_echeance(G) :-
    graphe_cas([entite(e1, lionne, p_1), entite(e2, homme, p_2), nom(n1, e2, pierre, p_3), neg(n1),
                entite(e3, homme, p_4), nom(n2, e3, girolamo, p_5), evenement(v1, tenir, p_6), role(v1, agent, e3)], G).

coder_e(Opts, R) :-
    graphe_echeance(G), adaptation_04:k04(connaissances_essai, [fr, essai], K),
    coder(essai, G, exhaustif, [k(K), normaliser(non)|Opts], R).

:- begin_tests(echeance_codage, [setup(index_echeance)]).

test(echeance_lointaine_codes_identiques) :-
    lointaine(T), coder_e([], R0), coder_e([echeance(T)], R1), assertion(R0 == R1), assertion(R0 \== []).
test(echeance_lointaine_avec_budget_codes_identiques) :-
    lointaine(T), coder_e([budget(1)], R0), coder_e([budget(1), echeance(T)], R1), assertion(R0 == R1).
% F-27 (protocole 1.3, docs/INTEGRATION_NOYAU.md) : Complet est la complétude DÉCISIONNELLE (la suffisante et sa vérification), la nécessaire
% interrompue se dit interrompue(incomplet) ; une suffisante mal formée n'a rien à calculer : elle est complète, seule sa nécessaire est interrompue
% (avant F-27 : annexe(incomplet, incomplet), la nécessaire interrompue rendant le code incomplet)
test(echeance_passee_tout_code_est_incomplet_sans_conclusion_negative) :-
    passee(T), coder_e([echeance(T)], R), assertion(R \== []),
    forall(member(code(N, S, Det, annexe(C, Ne)), R),
           (   S == suffisante_mal_formee -> assertion(C == complet), assertion(Ne == interrompue(incomplet))
           ;   assertion(C == incomplet), assertion(S == incomplet), assertion(Det == [temps_depasse]),
               assertion(memberchk(Ne, [interrompue(incomplet), aucune])), assertion(atom(N))
           )),
    forall(( member(code(_, S, _, _), R) ),
           assertion(\+ memberchk(S, [etabli, etablissable, candidat, conditionnel, contradictoire, non_certifie,
                                        suffisante_ecartee, sans_suffisante, rejete_par_le_verificateur]))).
test(echeance_passee_la_suffisante_mal_formee_reste_dite) :-
    passee(T), coder_e([echeance(T)], R), memberchk(code('G', S, Det, _), R),
    assertion(S == suffisante_mal_formee), assertion(Det = [_|_]).
% F-27 : la nécessaire dont le calcul est interrompu sans conclusion reste null (D32), pour tous les codes, y compris celui dont la suffisante est
% mal formée ; `complet` est décisionnel : faux pour une suffisante interrompue, vrai pour la suffisante mal formée (rien à calculer)
test(echeance_passee_satisfaction_necessaire_nulle_dans_la_sortie) :-
    passee(T), coder_e([echeance(T)], R),
    sortie_noyau:codes_vers_json(essai, reglage(300000, 1, []), R, 'k de test', sortie(Js, _, _, Complet)),
    assertion(Complet == false), assertion(Js \== []),
    forall(member(J, Js), ( assertion(J.satisfaction.necessaire == null), assertion(J.satisfaction.preuves == []),
                            (   J.satisfaction.statut == "suffisante_mal_formee"
                            ->  assertion(J.complet == true), assertion(J.complet_diagnostic == false)
                            ;   assertion(J.complet == false)
                            ) )).
test(les_notations_en_retard_disent_le_delai_pas_le_budget) :-
    passee(T), coder_e([echeance(T)], R),
    findall(N, member(code(N, _, _, _), R), Ns0), sort(Ns0, Ns),
    sortie_noyau:codes_vers_json(essai, reglage(300000, 7, Ns), R, 'k de test', sortie(Js, _, _, _)),
    % F-27 : la raison budget_interrompu ne vient que de l'interruption décisionnelle : le code à suffisante mal formée (complet, sa nécessaire seule
    % est interrompue) n'en porte pas
    forall(( member(J, Js), get_dict(complet, J, false) ),
           ( once(( member(Rn, J.raisons_non_etablissement), Rn.code == "budget_interrompu" )),
             assertion(get_dict(delai_ms, Rn.detail, 7)) )),
    forall(( member(J, Js), get_dict(complet, J, true) ),
           ( get_dict(raisons_non_etablissement, J, Rs), assertion(\+ ( member(Rn, Rs), get_dict(code, Rn, "budget_interrompu") )) )).

:- end_tests(echeance_codage).

% --- Aucune limite de temps dans le noyau --------------------------------------------------------------------------------

:- begin_tests(echeance_cooperative).

test(le_noyau_n_utilise_call_with_time_limit_que_pour_temps_s) :-
    % temps(S) (satisfaire/5, inchangé) est le seul emploi ; l'échéance (satisfaire_lot/5 et satisfaire/5) est un contrôle
    % coopératif, aux points où le budget est consommé et au début de chaque requête
    read_file_to_string('../../oedipamaas/socle/satisfaction.pl', S, []),
    findall(P, sub_string(S, P, _, _, "call_with_time_limit("), Ps), length(Ps, N), assertion(N == 1),
    once(sub_string(S, _, _, _, "catch(call_with_time_limit(T, ( controler(")).

:- end_tests(echeance_cooperative).
