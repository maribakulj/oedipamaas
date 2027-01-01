/*  Les relations de l'invariant INV-NEC (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; docs/INTEGRATION_NOYAU.md, § 8, avec les
    « Réponses de l'orchestrateur (15/12) »), écrites d'après la spécification des tests (R-NI, R-SS, R-IDX, R-SRC, R-VOC, R-JSON),
    et les outils que partagent les trois niveaux de tests (test_inv_nec.pl, test_inv_nec_chaine_ci.pl, test_inv_nec_base.pl).

    Ce fichier n'est PAS un test (son nom n'est pas test_*.pl : tests/test_plunit.py ne le lance pas). Il ne déduit aucune valeur
    attendue des sorties du moteur : une relation compare deux exécutions du moteur entre elles, ou une exécution à ce que le
    noyau dit de la seule condition suffisante (RefQs) ou de la seule condition nécessaire (statut de Q_n, pour R-SS).

    L'INVARIANT (§ 2.8). La non-satisfaction de la condition nécessaire compilée Q_n (a) ne fonde aucune réfutation de la notation,
    (b) ne fonde aucune exclusion (ni de l'examen, ni des codes, ni des candidats ; aucun statut vers un rejet), (c) ne dépend pas de
    Q_s, (d) n'est dite, à la sortie, que comme une non-satisfaction de Q_n.

    LES OBSERVABLES.
      Π(R)   les code(N, Statut, Detail) de R qui ne sont pas `sans_suffisante` (l'annexe est retirée), triés
      SS(R)  l'ensemble des N de statut `sans_suffisante`
      Ref(R) l'ensemble des N-refutation(Sigma, Portee, Fondements) du Detail des codes `suffisante_ecartee`
    LES VIOLATIONS. Chaque relation rend la liste de ses violations (vide : la relation tient) ; un test asserte [] ; un mutant est
    « tué » quand elle n'est pas vide (ou qu'une exception l'interrompt : jamais lue comme un saut).

    L'INDEX. Une ligne est rc(N, L, Type, Qs, Qn, Statut, Raisons, Famille), le terme de requetes_index:requete_compilee/8. Qn est
    `aucune` ou requete(N, F) : l'identifiant de la requête de Qn DOIT être N (codage:code/7 apparie les résultats du lot par
    identifiant ; une Qn d'un autre identifiant serait ignorée en silence, et le test serait vide) : controler_lignes/1 le vérifie
    sur chaque entrée et lève une erreur du test sinon.  */
:- module(inv_nec, [ ligne/6, ligne_depuis/2, controler_lignes/1, installer_index/1, sauver_index/0, retablir_index/0,
                     sans_qn/2, avec_qn/4, avec_qn_de/4, qn_de/2, qs_de/2,
                     executer/7, executer_complet/7,
                     projection/2, sans_suffisante/2, refutations/2, complet/1, statuts_de_code/1,
                     refutations_de_qs/5, statut_de_requete/5, soit_qs_seule/5,
                     violations_ni/3, violations_ss/7, violations_idx/4, violations_src/6, violations_voc/2, violations_json/6,
                     violations_une_sortie/6,
                     sans_violation/2, tuee/2,
                     sortie_de/6, sans_necessaire/2, document_de/4, valeurs_de_annexe/1, necessaire_json/2,
                     retirer_necessaire_des_codes/2, avec_annexe/3,
                     graphe_cas/2, graphe_items/3, graphe_valide/3,
                     dnf/2, clauses_de/3, realisations/5, niee/3, absente/3,
                     graine/1, nb_cas/1, ecrire_graine/1,
                     k_de_test_generatif/1, k_de_test_fixe/1, k_de_test_cloture_attestee/1,
                     formule_de/2,
                     relations_exhaustives/8, relations_indexees/7, etiqueter/3, relations_json/5, graphes_generiques/4, battery_graphe/7,
                     verifier_ligne/4, reinitialiser_annexes/0, annexes_vues/1, resume_vide/1, ajouter_resume/3, ecrire_resume/2 ]).
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module(libelles_d_essai, [libeller_les_requetes/0]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module(familles_d_essai, []).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module(connaissances_gen, []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).
:- use_module(library(sha)).
:- use_module(library(json)).
:- use_module(library(error)).

:- dynamic requetes_index:requete_compilee/8.
:- dynamic index_sauve/1.

% ================================================================================================================================
% Le K de test, la graine
% ================================================================================================================================

% les cas fixes : le K de test_codage.pl (chaque mot est son propre type ; une petite hiérarchie), langues du texte « fr » et de la requête « essai »
k_de_test_fixe(K) :- k04(connaissances_essai, [fr, essai], K).
% LE K « CLÔTURES ATTESTÉES D'ESSAI » (Q-A4 (a), 19/12 ; SPEC_QA2_QA3_QA4.md, R4-1). k_de_test_fixe est l'adaptateur historique avec la convention d30 :
% ses clôtures exhaustif(_) sont fondées par le POSTULAT `convention:d30_inventaire_clos` (et `convention:cle_individu`), donc tout code établi qui en
% dépend est, depuis Q-A4 (a), « accessible mais inexploitable » (exploitable: false, raison « clôture postulée »). Pour garder un TÉMOIN de code
% établi RÉELLEMENT exploitable (les contrôles a1_etabli, les mutants mu1..mu10 et les cas F-27 qui exigent « exploitable: true »), ce K reprend EXACTEMENT
% k_de_test_fixe (mêmes sens, mêmes inventaires, mêmes faits exhaustifs, mêmes autres fondements) mais fonde chaque exhaustif(_) par une attestation
% d'essai nommée, prov(essai, relecteur(fixture_qa4), cloture_d_essai), au lieu du postulat de la convention. Le K d30 reste testé pour son
% propre attendu (inexploitable) ; ce K n'est qu'une fixture : aucune clôture générale n'est présumée en production (F-1).
cloture_d_essai(attestee(prov(essai, relecteur(fixture_qa4), cloture_d_essai))).

k_de_test_cloture_attestee(K) :-
    k_de_test_fixe(K0),
    format(atom(K), '~w__clotures_attestees', [K0]),
    (   current_module(K), catch(K:cloture_attestee_de(K0), _, fail) -> true
    ;   definir_cloture_attestee(K0, K)
    ).

definir_cloture_attestee(K0, K) :-
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, designe/3, alias/2, distincts/3, cloture_attestee_de/1]),
           ( functor(H, N, A), K:dynamic(N/A), K:retractall(H) )),
    assertz(K:cloture_attestee_de(K0)),
    cloture_d_essai(Att),
    assertz((K:version(V) :- K0:version(V0), format(atom(V), '~w ; clotures_attestees_d_essai', [V0]))),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, perimetre/1, cle_de_nom/2, designe/3, alias/2, distincts/3]),
           ( functor(H, N, A), assertz((K:H :- K0:H)) )),
    assertz((K:fondement(exhaustif(X), Att) :- !, K0:exhaustif(X))),
    assertz((K:fondement(F, V) :- F \= exhaustif(_), K0:fondement(F, V))).

% les cas tirés : connaissances_gen (generateur_noyau.pl)
k_de_test_generatif(K) :- k04(connaissances_gen, [fr, gen], K).

graine(S) :-
    (   getenv('OEDIPAMAAS_GRAINE', A), A \== ''
    ->  ( atom_number(A, S0), integer(S0) -> S = S0 ; domain_error('OEDIPAMAAS_GRAINE : un entier', A) )     % pas de repli silencieux
    ;   S = 20261215
    ).
nb_cas(N) :-
    (   getenv('OEDIPAMAAS_CAS_GENERATIFS', A), A \== ''
    ->  ( atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; domain_error('OEDIPAMAAS_CAS_GENERATIFS : un entier >= 1', A) )
    ;   N = 300
    ).
ecrire_graine(Qui) :-
    graine(S), nb_cas(N),
    format(user_error, "~w : graine ~d (OEDIPAMAAS_GRAINE), ~d cas (OEDIPAMAAS_CAS_GENERATIFS)~n", [Qui, S, N]).

% ================================================================================================================================
% L'index : des lignes, leurs variantes, l'installation (et le rétablissement de l'index du processus)
% ================================================================================================================================

% ligne(+N, +Langue, +Fs, +Fn, +Statut, -Ligne) : Fs, Fn : une formule (la requête porte l'identifiant N) ou `aucune`
% la famille de la ligne (8e argument) est celle que l'index porte pour sa suffisante (protocole 1.9 : la règle de statut y lit le type)
ligne(N, L, Fs, Fn, St, rc(N, L, classe, Qs, Qn, St, [], Famille)) :-
    requete_de(N, Fs, Qs), requete_de(N, Fn, Qn), familles_d_essai:famille_de_l_index(classe, Qs, Famille).
requete_de(_, aucune, aucune) :- !.
requete_de(N, F, requete(N, F)).

% ligne_depuis(+Compilation, -Ligne) : une compilation de requetes_iconclass:compiler/3 (niveaux B et C)
ligne_depuis(compilation(N, L, Ty, Su, Ne, St, Rs, Fa), rc(N, L, Ty, Su, Ne, St, Rs, Fa)).

qs_de(rc(_, _, _, Qs, _, _, _, _), Qs).
qn_de(rc(_, _, _, _, Qn, _, _, _), Qn).
formule_de(requete(_, F), F).

% la précondition de la spécification (§ 0) : l'identifiant de la requête de Qn (et de Qs) est la notation
controler_lignes(Ls) :-
    forall(member(rc(N, _, _, Qs, Qn, _, _, _), Ls),
           (   forall(member(Q, [Qs, Qn]), ( Q == aucune ; Q = requete(N, _) ))
           ->  true
           ;   throw(error(inv_nec_identifiant_de_requete_different_de_la_notation(N, Qs, Qn), _))
           )).

installer_index(Ls) :-
    controler_lignes(Ls),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(rc(N, L, Ty, Qs, Qn, St, Rs, Fa), Ls), assertz(requetes_index:requete_compilee(N, L, Ty, Qs, Qn, St, Rs, Fa))),
    libeller_les_requetes,
    codage:reindexer.

% l'index du processus est remplacé le temps d'un test et rétabli ensuite
sauver_index :-
    retractall(index_sauve(_)),
    findall(rc(A, B, C, D, E, F, G, H), requetes_index:requete_compilee(A, B, C, D, E, F, G, H), Avant),
    assertz(index_sauve(Avant)).
retablir_index :-
    ( index_sauve(Avant) -> true ; Avant = [] ),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(rc(A, B, C, D, E, F, G, H), Avant), assertz(requetes_index:requete_compilee(A, B, C, D, E, F, G, H))),
    codage:reindexer,
    retractall(index_sauve(_)).

% I[Qn := aucune]
sans_qn(Ls0, Ls) :- maplist([rc(N, L, T, S, _, St, R, F), rc(N, L, T, S, aucune, St, R, F)]>>true, Ls0, Ls).
% I[N : Qn := X] : X est `aucune` ou une requête (de l'identifiant N)
avec_qn(N, X, Ls0, Ls) :- maplist(remplacer_qn(N, X), Ls0, Ls).
remplacer_qn(N, X, rc(N1, L, T, S, Q0, St, R, F), rc(N1, L, T, S, Q, St, R, F)) :- ( N1 == N -> Q = X ; Q = Q0 ).
% de même, X étant une formule (ou `aucune`)
avec_qn_de(N, Fn, Ls0, Ls) :- requete_de(N, Fn, X), avec_qn(N, X, Ls0, Ls).

% ================================================================================================================================
% L'exécution : R = coder(L, G, Mode, [k(K), normaliser(non)|Opts], R) après reindexer
% ================================================================================================================================

executer(Ls, L, G, K, Mode, Opts, R) :-
    installer_index(Ls),
    coder(L, G, Mode, [k(K), normaliser(non)|Opts], R).

% la précondition de complétude (P-C) : tous les codes ont annexe(complet, _)
complet(R) :- forall(member(code(_, _, _, annexe(C, _)), R), C == complet).
% pour un cas fixe : une exécution incomplète est une ERREUR du test (entrée mal choisie), jamais une réussite
executer_complet(Ls, L, G, K, Mode, Opts, R) :-
    executer(Ls, L, G, K, Mode, Opts, R),
    (   complet(R) -> true
    ;   throw(error(inv_nec_precondition_de_completude(Mode, Opts), _))
    ).

% ================================================================================================================================
% Les projections
% ================================================================================================================================

projection(R, Pi) :-
    findall(code(N, S, D), ( member(code(N, S, D, _), R), S \== sans_suffisante ), Ps0), msort(Ps0, Pi).
sans_suffisante(R, SS) :- findall(N, member(code(N, sans_suffisante, _, _), R), Ns), sort(Ns, SS).
refutations(R, Ref) :-
    findall(N-Rf, ( member(code(N, suffisante_ecartee, D, _), R), member(Rf, D), Rf = refutation(_, _, _) ), Rs), sort(Rs, Ref).

% le vocabulaire fermé des statuts de code (codage.pl, en-tête)
statuts_de_code([ etabli, etablissable, candidat, conditionnel, conditionnel_par_derivation, rejete_par_le_verificateur,
                  contradictoire, non_certifie, suffisante_ecartee, incomplet, sans_suffisante, suffisante_mal_formee ]).

% ================================================================================================================================
% Ce que le noyau dit de la condition suffisante seule (RefQs), et le statut d'une requête (R-SS)
% ================================================================================================================================

% statut_de_requete(+K, +G, +L, +Q, -Statut) : le statut du noyau ; `aucune` pour une requête absente, `mal_formee` si elle l'est
statut_de_requete(_, _, _, aucune, aucune) :- !.
statut_de_requete(K, G, L, Q, S) :-
    satisfaction:satisfaire(K, G, Q, [langue_requete(L)], Res),
    (   Res = resultat(S0, _, _) -> S = S0 ; Res = mal_formee(_) -> S = mal_formee ; domain_error(resultat_du_noyau, Res) ).

% RefQs(N) : les refutation(...) de satisfaire(K, G, Qs(N), ...) quand son statut est `ecartee` ; vide sinon
refutations_de_qs(K, G, L, Qs, Refs) :-
    (   Qs \== aucune, satisfaction:satisfaire(K, G, Qs, [langue_requete(L)], resultat(ecartee, Els, _))
    ->  findall(Rf, ( member(Rf, Els), Rf = refutation(_, _, _) ), Rs), sort(Rs, Refs)
    ;   Refs = []
    ).

% soit_qs_seule(+K, +G, +L, +Ligne, -Statut) : le statut de la condition suffisante d'une ligne, pour elle seule
soit_qs_seule(K, G, L, rc(_, _, _, Qs, _, _, _, _), S) :-
    (   Qs == aucune -> S = inconnue ; statut_de_requete(K, G, L, Qs, S) ).

% ================================================================================================================================
% Les relations (leurs violations)
% ================================================================================================================================

% R-NI : deux exécutions R et R' (mêmes G, K, Qs ; Qn quelconques), P-C dans les deux : Π(R) = Π(R') et Ref(R) = Ref(R')
violations_ni(R, R2, Vs) :-
    projection(R, P), projection(R2, P2), refutations(R, F), refutations(R2, F2),
    (   P == P2 -> V1 = [] ; subtract(P, P2, S1), subtract(P2, P, S2), V1 = [ni_pi(seulement_dans_la_premiere(S1), seulement_dans_la_seconde(S2))] ),
    (   F == F2 -> V2 = [] ; subtract(F, F2, T1), subtract(F2, F, T2), V2 = [ni_ref(seulement_dans_la_premiere(T1), seulement_dans_la_seconde(T2))] ),
    append(V1, V2, Vs).

% R-SS : avec I' = I[Qn := aucune] : SS(R') = ∅, et SS(R) = {N : Qs(N) inconnue sur G, Qn(N) ≠ aucune, statut de Qn(N) ∉ {aucune, inconnue}} ;
% aucun N de SS(R) n'est dans Π(R). Les lignes sont celles de la langue L, de compilation compilee ou partielle (les seules examinées).
violations_ss(Ls, L, G, K, R, R0, Vs) :-
    sans_suffisante(R0, SS0),
    (   SS0 == [] -> V1 = [] ; V1 = [ss_sans_qn_non_vide(SS0)] ),
    findall(N, ( member(rc(N, L, _, Qs, Qn, St, _, _), Ls), memberchk(St, [compilee, partielle]), Qn \== aucune,
                 ( Qs == aucune -> true ; statut_de_requete(K, G, L, Qs, inconnue) ),
                 statut_de_requete(K, G, L, Qn, SN), \+ memberchk(SN, [aucune, inconnue]) ),
            Ns0), sort(Ns0, Attendu),
    sans_suffisante(R, SS),
    (   SS == Attendu -> V2 = [] ; V2 = [ss(attendu(Attendu), obtenu(SS))] ),
    projection(R, Pi),
    findall(N, ( member(N, SS), memberchk(code(N, _, _), Pi) ), Dans),
    (   Dans == [] -> V3 = [] ; V3 = [ss_dans_pi(Dans)] ),
    append([V1, V2, V3], Vs).

% R-IDX (le mode indexé : Qn ajoute, ne retire pas), avec R_i = indexé sur I, R'_i = indexé sur I[Qn := aucune], R_x = exhaustif sur I :
% (1) Π(R'_i) ⊆ Π(R_i) ⊆ Π(R_x) (inclusion d'éléments : même N, même statut, même détail) ;
% (2) les codes de statut etabli, etablissable, candidat, conditionnel sont les mêmes dans R'_i, R_i et R_x
violations_idx(Ri, R0i, Rx, Vs) :-
    projection(Ri, Pi), projection(R0i, P0i), projection(Rx, Px),
    manquants(P0i, Pi, M1), ( M1 == [] -> V1 = [] ; V1 = [idx_sans_qn_pas_dans_avec_qn(M1)] ),
    manquants(Pi, Px, M2), ( M2 == [] -> V2 = [] ; V2 = [idx_indexe_pas_dans_exhaustif(M2)] ),
    positifs(R0i, Q0), positifs(Ri, Qi), positifs(Rx, Qx),
    (   Q0 == Qi, Qi == Qx -> V3 = [] ; V3 = [idx_positifs_differents(sans_qn(Q0), avec_qn(Qi), exhaustif(Qx))] ),
    append([V1, V2, V3], Vs).
manquants(A, B, Manquants) :- findall(X, ( member(X, A), \+ memberchk(X, B) ), Manquants).
positifs(R, Ps) :-
    findall(code(N, S, D), ( member(code(N, S, D, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]) ), Ps0), msort(Ps0, Ps).

% R-SRC (toute réfutation vient de Qs) : pour tout N, {r : N-r ∈ Ref(R)} = RefQs(N) si le statut de N est suffisante_ecartee, vide sinon
% (aucune autre sorte de code ne porte une refutation(...) dans son détail)
violations_src(Ls, L, G, K, R, Vs) :-
    findall(V, violation_src(Ls, L, G, K, R, V), Vs).
violation_src(Ls, L, G, K, R, V) :-
    member(code(N, S, D, _), R),
    (   S == suffisante_ecartee
    ->  findall(Rf, ( member(Rf, D), Rf = refutation(_, _, _) ), Rs0), sort(Rs0, Rs),
        member(rc(N, L, _, Qs, _, _, _, _), Ls),
        refutations_de_qs(K, G, L, Qs, Attendu),
        Rs \== Attendu,
        V = src(N, obtenu(Rs), attendu_de_qs(Attendu))
    ;   sub_term(Rf, D), nonvar(Rf), Rf = refutation(_, _, _),
        V = src_refutation_hors_suffisante_ecartee(N, S, Rf)
    ).

% R-VOC : tout statut de R est dans le vocabulaire fermé ; toute portée de Ref(R) vaut `substitution`
violations_voc(R, Vs) :-
    statuts_de_code(Vocab),
    findall(voc_statut(N, S), ( member(code(N, S, _, _), R), \+ memberchk(S, Vocab) ), V1),
    findall(voc_portee(N, P), ( member(code(N, suffisante_ecartee, D, _), R), member(refutation(_, P, _), D), P \== substitution ), V2),
    append(V1, V2, Vs).

% les violations d'une exécution sur une seule entrée : R-SRC et R-VOC
violations_une_sortie(Ls, L, G, K, R, Vs) :-
    violations_src(Ls, L, G, K, R, V1), violations_voc(R, V2), append(V1, V2, Vs).

% sans_violation(+Etiquette, +Violations) : réussit si la liste est vide ; sinon écrit les violations et échoue
sans_violation(_, []) :- !.
sans_violation(Etiquette, Vs) :-
    format(user_error, "INV-NEC violé : ~w~n", [Etiquette]),
    forall(( nth1(I, Vs, V), I =< 6 ), format(user_error, "    ~W~n", [V, [quoted(true), max_depth(8)]])),
    length(Vs, N), ( N > 6 -> format(user_error, "    ... (~d violations)~n", [N]) ; true ),
    fail.

% tuee(+Violations, -Raison) : un mutant est tué quand l'oracle voit une violation, ou qu'une exception l'interrompt (jamais lue comme un saut)
tuee(Goal, Raison) :-
    catch(( call(Goal, Vs) -> ( Vs == [] -> fail ; Raison = violation(Vs) ) ; Raison = echec_de_l_oracle ),
          E, Raison = exception(E)).

% ================================================================================================================================
% La sortie : codes_vers_json/5, le document, R-JSON
% ================================================================================================================================

% F-27 (protocole 1.3) : l'annexe Necessaire d'un calcul interrompu est interrompue(S), S : incomplet, etablie ou etablie_sous_hypotheses (l'ancien
% `incomplet` n'existe plus ; la traduction le refuse)
valeurs_de_annexe([etablie, etablie_sous_hypotheses, ecartee, contradictoire, non_certifiee, inconnue, aucune, mal_formee,
                   interrompue(incomplet), interrompue(etablie), interrompue(etablie_sous_hypotheses)]).

% satisfaction.necessaire attendu d'après INTEGRATION_NOYAU.md, § 3 (5e précision ; 1.3, F-27) et § 8 : true (établie, sous hypothèses, même interrompue
% après cette conclusion), false (ecartee, contradictoire, non_certifiee, inconnue : un non-établissement au terme d'un calcul complet), null
% (aucune, interrompue sans conclusion, mal_formee)
necessaire_json(etablie, true).
necessaire_json(etablie_sous_hypotheses, true).
necessaire_json(ecartee, false).
necessaire_json(contradictoire, false).
necessaire_json(non_certifiee, false).
necessaire_json(inconnue, false).
necessaire_json(aucune, null).
necessaire_json(interrompue(incomplet), null).
necessaire_json(interrompue(etablie), true).
necessaire_json(interrompue(etablie_sous_hypotheses), true).
necessaire_json(mal_formee, null).

% avec_annexe(+Codes, +Valeur, -Codes') : la même liste de codes, l'annexe Necessaire de chacun remplacée
avec_annexe(Cs0, V, Cs) :- maplist({V}/[code(N, S, D, annexe(C, _)), code(N, S, D, annexe(C, V))]>>true, Cs0, Cs).

% les verdicts du vérificateur : chaque preuve d'un code est acceptée par codage (le statut en dépend) ; ils sont notés comme le fait la commande
verdicts_de(R, Vs) :-
    findall(H-"accepte", ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]),
                           member(P, Det), P = preuve(_, _, _, _, _, _), variant_sha1(P, H) ), Vs).

% sortie_de(+Langue, +K, +Usage, +Codes, -Sortie, +Reglage) ; Sortie = sortie(Js, Ec, SS, Co)
sortie_de(L, K, Usage, R, Sortie, _) :-
    sortie_noyau:kctx_de(K, Usage, KC),
    verdicts_de(R, Vs),
    sortie_noyau:codes_vers_json(L, reglage(300000, 30000, [], Vs), R, KC, Sortie).

% Js⁻ : ce que dit la condition nécessaire de chaque code est retiré : satisfaction.necessaire, et, depuis la 1.3 (F-27), satisfaction.necessaire_etat et
% complet_diagnostic (qui ne lisent que la nécessaire : tout le reste du code, `complet` décisionnel compris, ne dépend pas d'elle)
sans_necessaire(Js0, Js) :- maplist(retirer_un, Js0, Js).
retirer_un(J0, J) :-
    get_dict(satisfaction, J0, S0), del_dict(necessaire, S0, _, S1), del_dict(necessaire_etat, S1, _, S),
    del_dict(complet_diagnostic, J0, _, J1), J = J1.put(satisfaction, S).
retirer_necessaire_des_codes(Js0, Js) :- sans_necessaire(Js0, Js).

% R-JSON : deux listes de codes C et C' qui ne diffèrent que par le second argument de annexe/2, à Complet égal :
% Js⁻ = Js'⁻, Ec = Ec', SS = SS', Co = Co' ; le validateur accepte les deux documents (si le document est complet)
violations_json(L, K, Usage, R1, R2, Vs) :-
    sortie_de(L, K, Usage, R1, sortie(J1, E1, S1, C1), _), sortie_de(L, K, Usage, R2, sortie(J2, E2, S2, C2), _),
    sans_necessaire(J1, M1), sans_necessaire(J2, M2),
    ( M1 =@= M2 -> V1 = [] ; V1 = [json_codes_differents(M1, M2)] ),         % =@= : les dicts anonymes ont des étiquettes distinctes
    ( E1 =@= E2 -> V2 = [] ; V2 = [json_ecartes_differents(E1, E2)] ),
    ( S1 == S2 -> V3 = [] ; V3 = [json_sans_suffisante_differents(S1, S2)] ),
    ( C1 == C2 -> V4 = [] ; V4 = [json_complet_different(C1, C2)] ),
    valide_le_document(Usage, sortie(J1, E1, S1, C1), W1), valide_le_document(Usage, sortie(J2, E2, S2, C2), W2),
    append([V1, V2, V3, V4, W1, W2], Vs).

% le document 1.3 autour d'une sortie complète, contrôlé par le validateur (protocole:valider_sortie/2)
valide_le_document(Usage, Sortie, Vs) :-
    (   Sortie = sortie(_, _, _, true)
    ->  document_de(Sortie, "doc", Usage, Doc0), json_relu(Doc0, Doc), protocole:valider_sortie(Doc, Es),
        (   Es == [] -> Vs = [] ; Vs = [validateur_refuse(Es)] )
    ;   Vs = []
    ).

% le dict tel que le relira un client : écrit en JSON puis relu (comme oedipamaas:valider_ligne/4 avant de valider)
json_relu(D, D1) :-
    with_output_to(string(S), json_write_dict(current_output, D, [width(0)])),
    atom_json_dict(S, D1, []).

document_de(sortie(Js0, Ec, SS, Co), Id, Usage, Doc) :-
    maplist(sans_rang_1_7, Js0, Js),
    (   Co == true -> Int = null ; Int = _{cause: "budget", phase: "satisfaction"} ),
    % F-27 : la complétude diagnostique du document d'après les codes écrits (les codes sans_suffisante ne sont pas écrits)
    findall(x, ( member(J, Js), get_dict(complet_diagnostic, J, false) ), Xs), length(Xs, NI),
    (   NI =:= 0 -> CD = true, IntD = null ; CD = false, IntD = _{cause: "budget", necessaires_interrompues: NI} ),
    Doc = _{ protocole: "1.3", document: Id, raisonneur: "noyau-0.4", complet_diagnostic: CD, interruption_diagnostique: IntD,
             qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
             versions: _{moteur: "1.3.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
                         reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                                     delai_doux: "noyau"},
                         k_mode: _{mode: "attestees_seules", options: [], usage: Usage}, langues: _{texte: "fr", requete: "fr"}},
             complet: Co, interruption: Int, codes: Js, ecartes: Ec,
             diagnostic: _{sans_suffisante: SS, preuves_avant_interruption: []},
             couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, erreur: null }.

% la 1.7 ajoute `usage.rang` et le `rang` des preuves (1 ici : ces K ne publient aucun second rang), hors de la forme des versions antérieures
sans_rang_1_7(C0, C) :-
    get_dict(usage, C0, U0), del_dict(rang, U0, R, U), assertion(R == 1),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_rang_1_7, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_rang_1_7(P0, P) :- del_dict(rang, P0, R, P), assertion(R == 1).

% ================================================================================================================================
% Les graphes : graphe_cas/2 (test_noyau_semantique.pl) et le langage de poche de test_compilation_fidelite.pl
% ================================================================================================================================

% graphe_cas(+Faits, -G) : comme test_noyau_semantique.pl (neg(Id), mod(Id, M), por(Id, P), enon(Id, E) : marqueurs ; alternative_de(A, B))
graphe_cas(Fs0, G) :-
    exclude([F]>>( F = alternative_de(_, _) ), Fs0, Fs1), graphe_nu(Fs1, G0),
    findall(alternative(Gr, [A, B]), ( member(alternative_de(A, B), Fs0), atom_concat(g_, A, Gr) ), Alts),
    append(G0, Alts, G).
graphe_nu(Fs0, G) :-
    exclude(marqueur_c, Fs0, Fs1), include(marqueur_c, Fs0, Ms),
    findall(A, ( member(F, Fs1), identifiant_c(F, A) ), As),
    findall(Q, ( member(A, As), qualificatif_c(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs1), identifiant_c(F, _), arg(_, F, P), atom(P), sub_atom(P, 0, 2, _, p_) ), Ps0),
    sort(Ps0, Ps), append([[texte("x"), doc(fr, inconnu)], Fs1, Qs, Ps], G).
marqueur_c(neg(_)). marqueur_c(mod(_, _)). marqueur_c(por(_, _)). marqueur_c(enon(_, _)).
identifiant_c(entite(A, _, _), A). identifiant_c(nom(A, _, _, _), A). identifiant_c(propriete(A, _, _, _), A).
identifiant_c(evenement(A, _, _), A). identifiant_c(relation(A, _, _, _, _), A).
qualificatif_c(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif_c(A, Ms, modalite(A, M)) :- ( memberchk(mod(A, M), Ms) -> true ; M = affirme ).
qualificatif_c(A, Ms, portee(A, P)) :- ( memberchk(por(A, P), Ms) -> true ; P = represente ).
qualificatif_c(A, Ms, enonciateur(A, Q)) :- ( memberchk(enon(A, Q), Ms) -> true ; Q = auteur ).

% graphe_items(+Langue, +Items, -G) : le langage de poche de test_compilation_fidelite.pl
%   e(Id, Tete)  n(Id, Entite, Nom)  pr(Id, Entite, Propriete)  v(Id, Predicat)  r(Evenement, Role, Entite)
%   rel(Id, E1, Mot, E2)  nb(Entite, N)  dis(A, B)  cor(A, B)  neg(Id)  por(Id, Portee)
graphe_items(L, Items, G) :-
    exclude(marqueur, Items, Fs), include(marqueur, Items, Ms),
    findall(F, ( member(I, Fs), fait(I, F) ), Faits),
    findall(A, ( member(I, Fs), identifiant(I, A) ), As),
    findall(Q, ( member(A, As), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(A, As), atom_concat(p_, A, P) ), Ps),
    G = [texte("x"), doc(L, inconnu)|Reste], append([Faits, Qs, Ps], Reste).
marqueur(neg(_)). marqueur(por(_, _)).
identifiant(e(A, _), A). identifiant(n(A, _, _), A). identifiant(pr(A, _, _), A). identifiant(v(A, _), A). identifiant(rel(A, _, _, _), A).
fait(e(A, T), entite(A, T, P)) :- atom_concat(p_, A, P).
fait(n(A, E, N), nom(A, E, N, P)) :- atom_concat(p_, A, P).
fait(pr(A, E, W), propriete(A, E, W, P)) :- atom_concat(p_, A, P).
fait(v(A, W), evenement(A, W, P)) :- atom_concat(p_, A, P).
fait(r(V, R, E), role(V, R, E)).
fait(rel(A, E1, W, E2), relation(A, E1, W, E2, P)) :- atom_concat(p_, A, P).
fait(nb(E, N), nombre(E, N)).
fait(dis(A, B), distinct(A, B)).
fait(cor(A, B), coref(A, B)).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, _, modalite(A, affirme)).
qualificatif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P0), Ms) -> P = P0 ; P = represente ).
qualificatif(A, _, enonciateur(A, auteur)).

% un graphe invalide est une erreur du test lui-même, jamais un résultat
graphe_valide(L, Items, G) :-
    graphe_items(L, Items, G),
    assertions:valider(G, Es),
    (   Es == [] -> true ; throw(error(graphe_de_test_invalide(Items, Es), _)) ).

% ================================================================================================================================
% Les graphes génériques d'une requête compilée (§ 4 de la spécification) : G⁺(C), G⁻_k, G⁰_k
% ================================================================================================================================

% dnf(+Formule, -Clause) : une clause conjonctive de la forme normale disjonctive (la liste de ses atomes et contraintes), par retour arrière
dnf(et(Fs), As) :- !, dnf_liste(Fs, As).
dnf(ou(Fs), As) :- !, member(F, Fs), dnf(F, As).
dnf(A, [A]).
dnf_liste([], []).
dnf_liste([F|Fs], As) :- dnf(F, A1), dnf_liste(Fs, A2), append(A1, A2, As).

% clauses_de(+Requete, +Max, -Clauses) : au plus Max clauses, dans l'ordre
clauses_de(requete(_, F), Max, Cs) :-
    findall(C, dnf(F, C), Cs0), ( length(Cs0, N), N > Max -> length(Cs, Max), append(Cs, _, Cs0) ; Cs = Cs0 ).

% realisations(+Clause, +Qn, -Items, -Realises, -Sautee) :
%   Items : G⁺(C) dans le langage de poche (toutes positives, affirmées, de portée « represente », de l'auteur) ;
%   Realises : [a_k-Id], pour chaque atome a_k de type `type` ou `nom` de Qn qui est aussi un atome de C : Id est l'identifiant de
%              l'assertion qui le réalise (l'entité e_v pour un type, le nom n_v pour un nom) ;
%   Sautee : true si la clause porte genre/1 (elle est sautée, comptée par l'appelant)
realisations(C, Qn, Items, Realises, Sautee) :-
    (   memberchk(genre(_), C) -> Sautee = true, Items = [], Realises = []
    ;   Sautee = false,
        variables_de(C, Vs),
        findall(I, ( member(V, Vs), entite_de(C, V, I) ), Ents),
        findall(I, ( member(A, C), fait_de_atome(C, A, I) ), Faits),
        append(Ents, Faits, Items0), sans_doublons(Items0, Items),
        atomes_de_qn(Qn, QAs),
        findall(A-R, ( member(A, QAs), memberchk(A, C), realisation_de(C, A, R) ), Realises)
    ).
sans_doublons(L, S) :- sans_doublons(L, [], S).
sans_doublons([], _, []).
sans_doublons([X|Xs], Vus, Ys) :- ( memberchk(X, Vus) -> Ys = Ys1 ; Ys = [X|Ys1] ), sans_doublons(Xs, [X|Vus], Ys1).

atomes_de_qn(aucune, []) :- !.
atomes_de_qn(requete(_, F), As) :- findall(A, ( dnf(F, C), member(A, C), ( A = type(_, _) ; A = nom(_, _) ) ), As0), sort(As0, As).

% G⁻ : l'assertion Id est niée ; G⁰ : l'assertion Id est absente, et avec elle ce qui la cite (rôles, relations, contraintes)
niee(Items, Id, Items1) :- append(Items, [neg(Id)], Items1).
absente(Items, Id, Items1) :- exclude(cite_ou_est(Id), Items, Items1).
cite_ou_est(Id, I) :- identifiant_de_item(I, Id), !.
cite_ou_est(Id, I) :- cite(I, Id).
identifiant_de_item(e(Id, _), Id). identifiant_de_item(n(Id, _, _), Id). identifiant_de_item(pr(Id, _, _), Id).
identifiant_de_item(v(Id, _), Id). identifiant_de_item(rel(Id, _, _, _), Id).
cite(n(_, E, _), E). cite(pr(_, E, _), E). cite(r(V, _, E), X) :- ( X == V ; X == E ). cite(v(Id, _), Id).
cite(rel(_, E1, _, E2), X) :- ( X == E1 ; X == E2 ). cite(nb(E, _), E). cite(dis(A, B), X) :- ( X == A ; X == B ).
cite(cor(A, B), X) :- ( X == A ; X == B ).
% un nom retiré ne retire pas son entité (le nom n'est cité par rien) ; mais l'entité retirée retire son nom, ses rôles, ses relations

% les variables d'une clause (ordre d'apparition)
variables_de(C, Vs) :- findall(V, ( member(A, C), A =.. [_|Args], member(X, Args), nonvar(X), X = v(V) ), Vs0), list_to_set(Vs0, Vs).
evenement_var(C, V) :- ( member(evenement(v(V), _), C) ; member(role(v(V), _, _), C) ), !.
id_entite(V, Id) :- atom_concat(e_, V, Id).

% l'entité d'une variable : sa première assertion `type`, sinon un nom (une entité nom_propre), sinon une chose sans type dit
entite_de(C, V, e(Id, T)) :-
    \+ evenement_var(C, V), id_entite(V, Id),
    (   memberchk(type(v(V), T0), C) -> T = T0
    ;   memberchk(nom(v(V), _), C) -> T = nom_propre
    ;   T = chose
    ).
% les autres assertions : un type supplémentaire (une seconde entité coréférente), un nom, une propriété, un événement, un rôle, une relation
fait_de_atome(C, type(v(V), T), I) :-
    id_entite(V, Id),
    findall(T1, member(type(v(V), T1), C), [T0|Autres]),
    T \== T0,
    nth1(K, Autres, T), !,
    atom_concat(Id, '_t', P0), atom_concat(P0, K, Id2),
    ( I = e(Id2, T) ; I = cor(Id, Id2) ).
fait_de_atome(C, nom(v(V), Ks), n(NId, Id, Cle)) :-
    id_entite(V, Id), Ks = [Cle|_],
    findall(K1, member(nom(v(V), K1), C), Kss), nth1(K, Kss, Ks), !,
    atom_concat(n_, V, N0), ( K =:= 1 -> NId = N0 ; atom_concat(N0, K, NId) ).
fait_de_atome(_, propriete(v(V), P), pr(A, Id, P)) :- id_entite(V, Id), atomic_list_concat([a_, V, '_', P], A).
fait_de_atome(_, evenement(v(V), P), v(Id, P)) :- id_entite(V, Id).
fait_de_atome(_, role(v(V), R, v(X)), r(Ev, R, En)) :- id_entite(V, Ev), id_entite(X, En).
fait_de_atome(_, relation(v(X), R, v(Y)), rel(Id, E1, R, E2)) :- id_entite(X, E1), id_entite(Y, E2), atomic_list_concat([r_, X, '_', R, '_', Y], Id).
fait_de_atome(_, meme(v(X), v(Y)), cor(E1, E2)) :- id_entite(X, E1), id_entite(Y, E2).
fait_de_atome(_, distincts(v(X), v(Y)), dis(E1, E2)) :- id_entite(X, E1), id_entite(Y, E2).
fait_de_atome(_, nombre(v(X), N), nb(E, N)) :- id_entite(X, E).

% l'assertion qui réalise un atome type ou nom
realisation_de(C, type(v(V), T), Id) :-
    id_entite(V, Id0), findall(T1, member(type(v(V), T1), C), [T0|Autres]),
    (   T == T0 -> Id = Id0 ; nth1(K, Autres, T), !, atom_concat(Id0, '_t', P0), atom_concat(P0, K, Id) ).
realisation_de(C, nom(v(V), Ks), Id) :-
    findall(K1, member(nom(v(V), K1), C), Kss), nth1(K, Kss, Ks), !,
    atom_concat(n_, V, N0), ( K =:= 1 -> Id = N0 ; atom_concat(N0, K, Id) ).

% ================================================================================================================================
% La batterie de relations sur un graphe (partagée par les niveaux A, B et C), et sur une ligne compilée (niveaux B et C)
% ================================================================================================================================

% les relations d'un cas en mode exhaustif : R (index I), R0 (I[Qn := aucune]) ; P-C exigée (une erreur du test sinon) : R-NI, R-SS, R-SRC, R-VOC
relations_exhaustives(Etiq, Ls, L, G, K, Rx, R0x, Vs) :-
    executer_complet(Ls, L, G, K, exhaustif, [], Rx),
    sans_qn(Ls, Ls0), executer_complet(Ls0, L, G, K, exhaustif, [], R0x),
    violations_ni(Rx, R0x, V1), violations_ss(Ls, L, G, K, Rx, R0x, V2),
    violations_une_sortie(Ls, L, G, K, Rx, V3), violations_voc(R0x, V4),
    append([V1, V2, V3, V4], Vs0), etiqueter(Etiq, Vs0, Vs).

% les relations du mode indexé (R-IDX, R-SRC, R-VOC), Rx étant le résultat exhaustif sur I
relations_indexees(Etiq, Ls, L, G, K, Rx, Vs) :-
    executer_complet(Ls, L, G, K, indexe, [], Ri),
    sans_qn(Ls, Ls0), executer_complet(Ls0, L, G, K, indexe, [], R0i),
    violations_idx(Ri, R0i, Rx, V1), violations_une_sortie(Ls, L, G, K, Ri, V2), violations_voc(R0i, V3),
    append([V1, V2, V3], Vs0), etiqueter(Etiq, Vs0, Vs).

etiqueter(Etiq, Vs0, Vs) :- findall(Etiq-V, member(V, Vs0), Vs).

% R-JSON sur un résultat : l'annexe Necessaire de chaque code remplacée par une valeur, pour une liste de valeurs ; la table de satisfaction.necessaire
relations_json(Etiq, L, K, R, Vs) :-
    (   R == [] -> Vs = []
    ;   findall(V, ( member(Val, [etablie, ecartee, interrompue(incomplet), interrompue(etablie)]), avec_annexe(R, Val, R1), violations_json(L, K, "tests", R, R1, Vj), member(V, Vj) ), V1),
        sortie_de(L, K, "tests", R, sortie(Js, _, _, _), _),
        findall(table_necessaire(N, Ne, Nec, attendu(Att)),
                ( member(code(N0, S, _, annexe(_, Ne)), R), S \== sans_suffisante, format(string(N), "~w", [N0]),
                  member(J, Js), get_dict(notation, J, N), get_dict(satisfaction, J, Sat), get_dict(necessaire, Sat, Nec),
                  necessaire_json(Ne, Att), Nec \== Att ),
                V2),
        append(V1, V2, Vs0), etiqueter(Etiq, Vs0, Vs)
    ).

% battery_graphe(+Etiq, +Ls, +L, +G, +K, -Stats, -Vs) : R-NI, R-SS, R-SRC, R-VOC (exhaustif), R-IDX (indexé), R-JSON sur un graphe valide
% Stats : s(Codes, QnNonSatisfaite, DansLeDiagnostic, Refutees) pour la mesure
battery_graphe(Etiq, Ls, L, G, K, s(NC, NQ, NS, NR), Vs) :-
    relations_exhaustives(Etiq, Ls, L, G, K, Rx, _, V1),
    relations_indexees(Etiq, Ls, L, G, K, Rx, V2),
    relations_json(Etiq, L, K, Rx, V3),
    append([V1, V2, V3], Vs),
    length(Rx, NC),
    forall(member(code(_, _, _, annexe(_, Va)), Rx), noter_annexe(Va)),
    findall(x, ( member(code(_, _, _, annexe(_, Ne)), Rx), memberchk(Ne, [ecartee, contradictoire, non_certifiee]) ), Qs), length(Qs, NQ),
    findall(x, member(code(_, sans_suffisante, _, _), Rx), Ss), length(Ss, NS),
    findall(x, member(code(_, suffisante_ecartee, _, _), Rx), Rs), length(Rs, NR).

% les graphes génériques d'une requête compilée : G⁺(C), G⁻_k, G⁰_k (§ 4), au plus 4 clauses par ligne, prises dans l'ordre ;
% Graphes : [g(Etiquette, Items)] ; NbSautees : le nombre de clauses sautées (genre/1)
graphes_generiques(Qs, Qn, Graphes, NbSautees) :-
    clauses_de(Qs, 4, Cs),
    findall(I-Gs-Sautee, ( nth1(I, Cs, C), realisations(C, Qn, Items, Rea, Sautee), graphes_de_clause(I, Items, Rea, Sautee, Gs) ), Lots),
    findall(G, ( member(_-Gs-_, Lots), member(G, Gs) ), Graphes),
    findall(x, member(_-_-true, Lots), Sautees), length(Sautees, NbSautees).
graphes_de_clause(_, _, _, true, []) :- !.
graphes_de_clause(I, Items, Rea, false, [g(plus(I), Items)|Gs]) :-
    findall(G, ( nth1(K, Rea, At-Id),
                 (   niee(Items, Id, It), G = g(moins(I, K, At), It)
                 ;   absente(Items, Id, It), G = g(zero(I, K, At), It) ) ),
            Gs).

% verifier_ligne(+Compilation, +K, -Resume, -Vs) : une ligne compilée de requetes_iconclass:compiler/3 ; Resume : resume(N, L, Etat, Graphes, Sautees, Stats)
%   Etat : vacue (Qn = aucune : comptée et rapportée, jamais un échec), non_examinee(Statut) (ni compilee ni partielle), examinee
verifier_ligne(Comp, K, resume(N, L, Etat, NbG, NbS, Stats), Vs) :-
    Comp = compilation(N, L, _, Su, Ne, St, _, _),
    (   Ne == aucune -> Etat = vacue, NbG = 0, NbS = 0, Stats = s(0, 0, 0, 0), Vs = []     % comptée et rapportée, jamais un échec
    ;   \+ memberchk(St, [compilee, partielle]) -> Etat = non_examinee(St), NbG = 0, NbS = 0, Stats = s(0, 0, 0, 0), Vs = []
    ;   Su == aucune -> Etat = non_examinee(sans_suffisante_compilee), NbG = 0, NbS = 0, Stats = s(0, 0, 0, 0), Vs = []
    ;   Etat = examinee,
        ligne_depuis(Comp, Ln), Ls = [Ln],
        graphes_generiques(Su, Ne, Graphes, NbS), length(Graphes, NbG),
        foldl(un_graphe(N, L, K, Ls), Graphes, s(0, 0, 0, 0)-[], Stats-VsR), reverse(VsR, Vs1), append(Vs1, Vs2), Vs = Vs2
    ).
un_graphe(N, L, K, Ls, g(Etiq, Items), S0-V0, S-[Vs|V0]) :-
    graphe_valide(L, Items, G),
    battery_graphe(N/L/Etiq, Ls, L, G, K, S1, Vs),
    S0 = s(A0, B0, C0, D0), S1 = s(A1, B1, C1, D1), A is A0 + A1, B is B0 + B1, C is C0 + C1, D is D0 + D1, S = s(A, B, C, D).

% la distribution des valeurs de l'annexe Necessaire sur les codes vus (pour mesurer la puissance de la série)
:- dynamic annexe_vue/2.
noter_annexe(V) :- ( retract(annexe_vue(V, N0)) -> N is N0 + 1 ; N = 1 ), assertz(annexe_vue(V, N)).
annexes_vues(Ps) :- findall(V-N, annexe_vue(V, N), Ps0), msort(Ps0, Ps).
reinitialiser_annexes :- retractall(annexe_vue(_, _)).

resume_vide(r(0, 0, 0, 0, 0, 0, 0)).
% ajouter_resume(+Resume, +R0, -R) : r(Lignes, Vacues, NonExaminees, Graphes, Codes, QnNonSatisfaite, Refutees)
ajouter_resume(resume(_, _, Etat, NbG, _, s(NC, NQ, _, NR)), r(L0, V0, E0, G0, C0, Q0, R0), r(L, V, E, G, C, Q, R)) :-
    L is L0 + 1, ( Etat == vacue -> V is V0 + 1 ; V = V0 ), ( Etat = non_examinee(_) -> E is E0 + 1 ; E = E0 ),
    G is G0 + NbG, C is C0 + NC, Q is Q0 + NQ, R is R0 + NR.
ecrire_resume(Qui, r(L, V, E, G, C, Q, R)) :-
    annexes_vues(Ps),
    format(user_error, "~w : ~d lignes (~d vacues : Qn = aucune ; ~d non examinées), ~d graphes, ~d codes, ~d codes à Qn non satisfaite, ~d codes suffisante_ecartee ; annexe Necessaire : ~w~n",
           [Qui, L, V, E, G, C, Q, R, Ps]).
