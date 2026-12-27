/*  INV-NEC, niveau A (sans base, sans donnée : dans la CI ordinaire) : tests de régression et métamorphiques de l'invariant
    « la condition nécessaire compilée Q_n ne fonde ni réfutation ni exclusion d'une notation »
    (décision de la propriétaire du 15/12, F-5 option (b) ; docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; docs/INTEGRATION_NOYAU.md, § 8,
    avec les « Réponses de l'orchestrateur (15/12) »).

    SPÉCIFICATION. Les attendus viennent de ces deux textes (et de docs/NOYAU.md, § 4.4, et de l'en-tête de codage.pl pour le sens des statuts), jamais du
    code testé ni de ses sorties. Les relations (R-NI, R-SS, R-IDX, R-SRC, R-VOC, R-JSON) sont dans inv_nec_relations.pl, avec leur énoncé.
    Précisions de l'orchestrateur du 15/12, appliquées ici :
      - « retirer Q_n ne change aucune entrée de `ecartes` » (R-NI) se teste en mode EXHAUSTIF ;
      - en mode INDEXÉ, on teste que toute entrée de `ecartes` est fondée sur des atomes de Q_s seulement (R-SRC) et que les entrées du mode
        indexé sont incluses dans celles du mode exhaustif (R-IDX) ; en mode indexé, Q_n peut AMENER à l'examen une notation dont Q_s est
        réfutée : c'est le comportement admis (voie 1) ;
      - la non-interférence complète est une propriété MESURÉE en mode exhaustif, pas un invariant.
    Ce que ces tests ne testent pas : la fidélité de Q_n (« Q_n n'exige pas un facultatif »), propriété de l'option (a) de F-5, testée par
    `ce22_necessaire` (test_compilation_fidelite.pl). Ici Q_n peut être aussi fausse qu'on veut : l'invariant doit tenir quand même.

    CONTENU.
      cas_fixes              A-1 à A-9 (graphes écrits à la main, K de test_codage.pl) et A-1 avec une famille justifiée et un usage « normal »
      generatif              A-G1 (Q_n arbitraire), A-G2 (renforcer Q_s), A-G3 (affaiblir, renforcer ou retirer Q_n), A-G4 (la sortie) ;
                             graine OEDIPAMAAS_GRAINE (défaut 20261215, écrite sur la sortie d'erreur), OEDIPAMAAS_CAS_GENERATIFS (défaut 300)
      oracles_sensibles      chaque relation voit une violation fabriquée à la main (un test négatif de l'oracle, indépendant du moteur) ;
                             les cas limites (index vide, aucune Q_n, graphe vide) ; les préconditions (identifiant de Q_n, complétude)
      mutants_simules        MU-1 à MU-10 : le mutant est simulé par wrap_predicate/4 le temps d'un test ; l'oracle DOIT échouer (le mutant est tué),
                             et, l'enveloppe retirée, réussir. Un mutant survivant est un échec du test. Le tableau (mutant, contrôles qui le tuent)
                             est écrit sur la sortie d'erreur.
    Un test qui échoue contre le moteur est un résultat : il ne s'ajuste pas (violation d'INV-NEC, ou erreur de spécification).  */
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(inv_nec_relations).
:- use_module(familles_d_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(random)).
:- use_module(library(error)).
:- encoding(utf8).

:- set_test_options([output(always)]).          % la graine, les compteurs et le tableau des mutants vont sur la sortie d'erreur, même quand les tests réussissent
:- discontiguous controle/2.
:- consult(generateur_noyau).               % graphe_aleatoire/1, requete_aleatoire/1, atome_gen/1, un_de/2, peut_etre/1

% ================================================================================================================================
% Outils : l'accumulation des violations, les statuts d'un résultat
% ================================================================================================================================

% attend(+But, +Message) : une liste de violations (DCG) ; Message est écrit si le but échoue
attend(Goal, Msg) --> ( { call(Goal) } -> [] ; [Msg] ).
viols(Vs) --> Vs.

% le code de N dans R : statut, détail, annexe ; aucun_code si N n'a pas de code
code_de(R, N, S, D, A) :- ( memberchk(code(N, S0, D0, A0), R) -> S = S0, D = D0, A = A0 ; S = aucun_code, D = [], A = aucun ).
statut_de(R, N, S) :- code_de(R, N, S, _, _).
annexe_de(R, N, Nec) :- code_de(R, N, _, _, annexe(_, Nec)).

% la sortie d'un résultat (usage « tests » : aucun code n'est exploitable)
json_de(L, K, R, Sortie) :- sortie_de(L, K, "tests", R, Sortie, _).
json_necessaire(Js, N, Nec) :- member(J, Js), J.notation == N, Nec = J.satisfaction.necessaire.
json_statut(Js, N, S) :- member(J, Js), J.notation == N, S = J.satisfaction.statut.
json_exploitable(Js, N, Ex) :- member(J, Js), J.notation == N, Ex = J.exploitabilite.exploitable.
json_inexploitable_raison(Js, N, Mot) :-
    member(J, Js), J.notation == N, E = J.exploitabilite, E.exploitable == false, Rs = E.raison, sub_string(Rs, _, _, _, Mot), !.
% une entrée de ecartes pour la notation N, de portée substitution
ecarte_de(Ec, N) :- member(E, Ec), E.notation == N, E.portee == "substitution", !.
necessaire_faux(J) :- J.satisfaction.necessaire == false.

% ================================================================================================================================
% Les cas fixes (A-1 à A-9) : un graphe, un index, les attendus de la spécification
% ================================================================================================================================

% A-1 (CE22 abstrait : Q_n plus forte que Q_s). Un homme ; une lionne niée. P : Qs = « un homme », Qn = « un homme et une lionne ».
g_a1(G) :- graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), neg(e2)], G).
ls_a1(Qn, [L]) :- ligne('P', essai, type(v(x), homme), Qn, compilee, L).
qn_a1(et([type(v(x), homme), type(v(y), lionne)])).

controle(a1, Vs) :-
    g_a1(G), k_de_test_fixe(K), qn_a1(Qn),
    ls_a1(Qn, Ls), ls_a1(type(v(y), lionne), Ls3),
    relations_exhaustives(a1, Ls, essai, G, K, R, R0, V1),
    executer_complet(Ls3, essai, G, K, exhaustif, [], R3),
    violations_ni(R3, R0, V2), violations_une_sortie(Ls3, essai, G, K, R3, V3),
    relations_indexees(a1, Ls, essai, G, K, R, V4),
    sortie_de(essai, K, "tests", R, sortie(Js, Ec, SS, Co), _),
    phrase(( % le statut est celui que donne Q_s : établissable (compilée, aucune famille justifiée), avec et sans Q_n
             attend(statut_de(R, 'P', etablissable), a1_statut_avec_qn),
             attend(statut_de(R0, 'P', etablissable), a1_statut_sans_qn),
             attend(statut_de(R3, 'P', etablissable), a1_statut_avec_qn_plus_faible),
             % l'annexe dit la non-satisfaction de Q_n (et rien d'autre)
             attend(annexe_de(R, 'P', ecartee), a1_annexe_avec_qn),
             attend(annexe_de(R0, 'P', aucune), a1_annexe_sans_qn),
             attend(annexe_de(R3, 'P', ecartee), a1_annexe_avec_qn_plus_faible),
             % aucune réfutation : Q_s est établie
             attend(refutations(R, []), a1_ref_non_vide),
             attend(refutations(R3, []), a1_ref3_non_vide),
             viols(V1), viols(V2), viols(V3), viols(V4),
             % la sortie : le code est écrit, necessaire vaut false (une non-satisfaction), rien dans ecartes ni dans le diagnostic
             attend(( Js = [_], json_statut(Js, "P", "etablissable") ), a1_json_code),
             attend(json_necessaire(Js, "P", false), a1_json_necessaire_false),
             attend(( Ec == [], SS == [], Co == true ), a1_json_ecartes_vide),
             % l'écriture des codes : sans l'option `usages`, aucun code n'est omis parce que necessaire vaut false (INTEGRATION_NOYAU.md, § 8)
             attend(( oedipamaas:usages_du_document(_{}, Js, Ecrits, Filtres), Ecrits =@= Js, Filtres =@= _{} ), a1_usages_sans_option)
           ), Vs).

% A-1 avec une famille justifiée et un K d'usage « normal » : le code est `etabli`, exploitable ; Q_n écartée n'y change rien (exploitabilite,
% usage, raisons_non_etablissement ne lisent pas la valeur de Q_n : INTEGRATION_NOYAU.md, § 8) ; R-JSON sur les huit valeurs de l'annexe
% Q-A4 (a), 19/12 : « exploitable: true » exige des clôtures non postulées. Le K d30 (k_de_test_fixe) les postule : son code établi est inexploitable
% (voir controle(a1_etabli_d30)) ; ce contrôle, avec ses attendus INCHANGÉS, tourne donc sur le K « clôtures attestées d'essai » (même K, clôtures attestées).
controle(a1_etabli, Vs) :- avec_familles_justifiees(( k_de_test_cloture_attestee(K), controle_a1_etabli(K, Vs) )).
controle_a1_etabli(K, Vs) :-
    g_a1(G), qn_a1(Qn), ls_a1(Qn, Ls),
    executer_complet(Ls, essai, G, K, exhaustif, [], R),
    valeurs_de_annexe(Valeurs),
    findall(V, ( member(Val, Valeurs), avec_annexe(R, Val, R1), violations_json(essai, K, "normal", R, R1, Vj), member(V, Vj) ), V1),
    sortie_de(essai, K, "normal", R, sortie(Js, _, _, _), _),
    phrase(( attend(statut_de(R, 'P', etabli), a1_etabli_statut),
             attend(annexe_de(R, 'P', ecartee), a1_etabli_annexe),
             attend(( Js = [_], json_exploitable(Js, "P", true) ), a1_etabli_exploitable),
             attend(json_necessaire(Js, "P", false), a1_etabli_necessaire),
             viols(V1)
           ), Vs).

% REQUALIFIÉ (Q-A4 (a), 19/12 ; ancien attendu : json_exploitable(Js, "P", true)) : sur le K d30 (clôtures postulées par convention:d30_inventaire_clos), le code
% reste établi et Q_n écartée n'y change rien, mais il est INEXPLOITABLE, raison « clôture postulée » (accessible, inexploitable pour des données d'entraînement).
controle(a1_etabli_d30, Vs) :- avec_familles_justifiees(controle_a1_etabli_d30(Vs)).
controle_a1_etabli_d30(Vs) :-
    g_a1(G), k_de_test_fixe(K), qn_a1(Qn), ls_a1(Qn, Ls),
    executer_complet(Ls, essai, G, K, exhaustif, [], R),
    sortie_de(essai, K, "normal", R, sortie(Js, _, _, _), _),
    phrase(( attend(statut_de(R, 'P', etabli), a1_etabli_d30_statut),
             attend(( Js = [_], json_inexploitable_raison(Js, "P", "clôture postulée") ), a1_etabli_d30_inexploitable),
             attend(json_necessaire(Js, "P", false), a1_etabli_d30_necessaire)
           ), Vs).

% A-2 (Qn seule non satisfaite, Qs inconnue). Q : « un tigre » ; Qn « une lionne » ; un homme, une lionne niée.
controle(a2, Vs) :-
    graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), neg(e2)], G), k_de_test_fixe(K),
    ligne('Q', essai, type(v(x), tigre), type(v(y), lionne), compilee, L1), Ls = [L1],
    relations_exhaustives(a2, Ls, essai, G, K, R, R0, V1),
    relations_indexees(a2, Ls, essai, G, K, R, V2),
    sortie_de(essai, K, "tests", R, sortie(Js, Ec, SS, Co), _),
    sortie_de(essai, K, "tests", R0, sortie(Js0, Ec0, SS0, Co0), _),
    phrase(( attend(( code_de(R, 'Q', sans_suffisante, [], annexe(complet, ecartee)), sans_suffisante(R, ['Q']) ), a2_sans_suffisante_avec_qn),
             attend(statut_de(R0, 'Q', aucun_code), a2_aucun_code_sans_qn),
             attend(sans_suffisante(R0, []), a2_ss_sans_qn),
             viols(V1), viols(V2),
             % la sortie : Q n'est ni dans codes ni dans ecartes ; il est dans le diagnostic
             attend(( Js == [], Ec == [], SS == ["Q"], Co == true ), a2_json_diagnostic),
             attend(( Js0 == [], Ec0 == [], SS0 == [], Co0 == true ), a2_json_sans_qn)
           ), Vs).

% A-3 (Qs réfutée, Qn variée). D : « un homme nommé Pierre » ; le nom est nié ; Qn : un homme, une lionne, aucune
controle(a3, Vs) :-
    graphe_cas([entite(e1, homme, p_1), nom(n1, e1, pierre, p_2), neg(n1)], G), k_de_test_fixe(K),
    Fs = et([type(v(x), homme), nom(v(x), ['PIERRE'])]),
    Qns = [type(v(x), homme), type(v(y), lionne), aucune],
    findall(R-Ls-Sortie-V,
            ( member(Qn, Qns), ligne('D', essai, Fs, Qn, compilee, L1), Ls = [L1],
              executer_complet(Ls, essai, G, K, exhaustif, [], R),
              violations_une_sortie(Ls, essai, G, K, R, V0), etiqueter(a3(Qn), V0, V),
              sortie_de(essai, K, "tests", R, Sortie, _) ),
            Rs),
    Rs = [R1-_-S1-V1, R2-_-S2-V2, R3-_-S3-V3],
    Ls0 = [L0], ligne('D', essai, Fs, aucune, compilee, L0),
    relations_exhaustives(a3, Ls0, essai, G, K, Rx0, _, V4),
    code_de(R1, 'D', St1, D1, _), code_de(R2, 'D', St2, D2, _), code_de(R3, 'D', St3, D3, _),
    S1 = sortie(_, E1, _, _), S2 = sortie(_, E2, _, _), S3 = sortie(_, E3, _, _),
    refutations_de_qs(K, G, essai, requete('D', Fs), RefQs), refutations(R1, Ref1),
    phrase(( attend(( St1 == suffisante_ecartee, St2 == suffisante_ecartee, St3 == suffisante_ecartee ), a3_statut),
             attend(( D1 == D2, D2 == D3 ), a3_detail_identique),
             attend(( RefQs \== [], findall('D'-X, member(X, RefQs), Ref1) ), a3_ref_egale_refqs),
             attend(( refutations(R2, Ref1), refutations(R3, Ref1) ), a3_ref_identiques),
             attend(( E1 =@= E2, E2 =@= E3, E1 = [_|_] ), a3_ecartes_identiques),
             attend(ecarte_de(E1, "D"), a3_ecartes_de_qs),
             viols(V1), viols(V2), viols(V3), viols(V4),
             attend(Rx0 = [code('D', suffisante_ecartee, _, _)], a3_sans_qn)
           ), Vs).

% A-4 (Qn contradictoire). Un homme ; une lionne affirmée et une niée (deux assertions, une même entité par coréférence)
controle(a4, Vs) :-
    graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), entite(e3, lionne, p_3), neg(e3), coref(e2, e3)], G), k_de_test_fixe(K),
    ligne('P', essai, type(v(x), homme), type(v(y), lionne), compilee, L1), Ls = [L1],
    relations_exhaustives(a4, Ls, essai, G, K, R, R0, V1),
    relations_indexees(a4, Ls, essai, G, K, R, V2),
    code_de(R, 'P', S, D, _), code_de(R0, 'P', S0, D0, _),
    phrase(( attend(( S == S0, S0 == etablissable, D == D0 ), a4_statut_inchange),
             attend(annexe_de(R, 'P', contradictoire), a4_annexe_contradictoire),
             viols(V1), viols(V2)
           ), Vs).

% A-5 (Qn sur une variable absente de Qs, et Qn sans lien avec Qs). Un homme.
controle(a5, Vs) :-
    graphe_cas([entite(e1, homme, p_1)], G), k_de_test_fixe(K),
    Qn = et([type(v(z), girafe), relation(v(z), s, v(w)), type(v(w), lion)]),
    ligne('P', essai, type(v(x), homme), Qn, compilee, L1), Ls = [L1],
    relations_exhaustives(a5, Ls, essai, G, K, R, R0, V1),
    relations_indexees(a5, Ls, essai, G, K, R, V2),
    phrase(( attend(( statut_de(R, 'P', etablissable), statut_de(R0, 'P', etablissable) ), a5_statut),
             viols(V1), viols(V2)
           ), Vs).

% A-6 (compilation partielle) : A-1 avec St = partielle : candidat, avec et sans Qn
controle(a6, Vs) :-
    g_a1(G), k_de_test_fixe(K), qn_a1(Qn),
    ligne('P', essai, type(v(x), homme), Qn, partielle, L1), Ls = [L1],
    relations_exhaustives(a6, Ls, essai, G, K, R, R0, V1),
    relations_indexees(a6, Ls, essai, G, K, R, V2),
    phrase(( attend(( statut_de(R, 'P', candidat), statut_de(R0, 'P', candidat) ), a6_candidat),
             attend(annexe_de(R, 'P', ecartee), a6_annexe),
             viols(V1), viols(V2)
           ), Vs).

% A-7 (index : Qn fait examiner, Qs réfute). P : Qs = « un nom Pierre et une lionne » (clé nom(PIERRE), absente du graphe), Qn = « une lionne » (clé
% mot(lionne)). Une lionne niée, un homme, aucun nom. C'est le comportement admis (INTEGRATION_NOYAU.md, § 8, voie 1) : en mode indexé, retirer Qn peut
% retirer des réfutations de Qs de la sortie ; jamais en ajouter, jamais en changer une. La relation « retirer Qn ne change aucune réfutation » ne
% s'asserte qu'en mode exhaustif.
controle(a7, Vs) :-
    graphe_cas([entite(e1, lionne, p_1), neg(e1), entite(e2, homme, p_2)], G), k_de_test_fixe(K),
    Fs = et([nom(v(x), ['PIERRE']), type(v(y), lionne)]),
    ligne('P', essai, Fs, type(v(y), lionne), compilee, L1), Ls = [L1],
    relations_exhaustives(a7, Ls, essai, G, K, Rx, R0x, V1),
    executer_complet(Ls, essai, G, K, indexe, [], Ri), sans_qn(Ls, Ls0), executer_complet(Ls0, essai, G, K, indexe, [], R0i),
    violations_idx(Ri, R0i, Rx, V2), violations_une_sortie(Ls, essai, G, K, Ri, V3),
    code_de(Rx, 'P', Sx, Dx, _), code_de(R0x, 'P', S0x, D0x, _), code_de(Ri, 'P', Si, Di, _),
    refutations(Ri, RefI), refutations_de_qs(K, G, essai, requete('P', Fs), RefQs),
    phrase(( attend(( Sx == suffisante_ecartee, S0x == suffisante_ecartee, Dx == D0x ), a7_exhaustif_avec_et_sans_qn),
             attend(( Si == suffisante_ecartee, Di == Dx ), a7_indexe_avec_qn),
             attend(statut_de(R0i, 'P', aucun_code), a7_indexe_sans_qn_aucun_code),
             attend(( RefQs \== [], findall('P'-X, member(X, RefQs), RefI) ), a7_ref_indexe_egale_refqs),
             viols(V1), viols(V2), viols(V3)
           ), Vs).

% A-8 (Qn interrompue, Qs complète). P : Qs = « un homme » ; Qn = six types sur des variables distinctes, chacun présent trois fois dans le graphe,
% et trois distinctions entre variables de même type (la recherche énumère). Le budget est RÉGLÉ pour que Qs finisse et Qn non (« à régler »,
% spécification A-8) ; les préconditions le contrôlent : une erreur du test sinon.
% F-27 (protocole 1.3, décision de la propriétaire du 15/12 : la « voie 4 » d'INTEGRATION_NOYAU.md, § 8, est tranchée) : l'interruption de Qn ne rend
% plus le code, ni le document, incomplets. L'annexe est annexe(complet, interrompue(incomplet)) ; `complet` (décisionnel) reste vrai, `complet_diagnostic`
% est faux. Avant F-27, ce cas attendait annexe(incomplet, incomplet) et complet faux (le couplage).
budget_a8(12).
qn_a8(et([type(v(x1), homme), type(v(x2), femme), type(v(x3), homme), type(v(x4), femme), type(v(x5), homme), type(v(x6), femme),
          distincts(v(x1), v(x3)), distincts(v(x3), v(x5)), distincts(v(x1), v(x5))])).
g_a8(G) :-
    graphe_cas([entite(e1, homme, p_1), entite(e2, homme, p_2), entite(e3, homme, p_3),
                entite(e4, femme, p_4), entite(e5, femme, p_5), entite(e6, femme, p_6)], G).
controle(a8, Vs) :-
    g_a8(G), k_de_test_fixe(K), budget_a8(B), qn_a8(Qn), Opts = [budget(B)],
    ligne('P', essai, type(v(x), homme), Qn, compilee, L1), Ls = [L1], sans_qn(Ls, Ls0),
    executer(Ls, essai, G, K, exhaustif, Opts, R), executer(Ls0, essai, G, K, exhaustif, Opts, R0),
    % préconditions du réglage : Qs finit (complet) ; l'annexe de Qn est incomplet ; sinon, une erreur du test
    satisfaction:satisfaire(K, G, requete('P', type(v(x), homme)), [langue_requete(essai), budget(B)], resultat(_, _, CQs)),
    (   CQs == complet, memberchk(code('P', _, _, annexe(complet, interrompue(incomplet))), R), memberchk(code('P', _, _, annexe(complet, aucune)), R0)
    ->  true
    ;   throw(error(inv_nec_a8_budget_mal_regle(B, CQs, R, R0), _))
    ),
    sortie_de(essai, K, "tests", R, sortie(Js, Ec, _, Co), _), sortie_de(essai, K, "tests", R0, sortie(_, Ec0, _, Co0), _),
    code_de(R, 'P', S, D, _), code_de(R0, 'P', S0, D0, _),
    violations_une_sortie(Ls, essai, G, K, R, V1), violations_voc(R0, V2),
    phrase(( attend(( S == S0, S0 == etablissable, D == D0 ), a8_statut_comme_sans_qn),
             attend(json_necessaire(Js, "P", null), a8_necessaire_null),
             attend(( Co0 == true, Co == true ), a8_complet_decisionnel),                  % F-27 : la nécessaire interrompue ne rend pas le document incomplet
             attend(( member(J, Js), get_dict(notation, J, "P"), get_dict(complet, J, true), get_dict(complet_diagnostic, J, false),
                      get_dict(satisfaction, J, Sa), get_dict(necessaire_etat, Sa, "interrompue") ), a8_complet_diagnostic_faux),
             attend(( Co0 \== true ; Ec =@= Ec0 ), a8_ecartes),
             viols(V1), viols(V2)
           ), Vs).

% A-9 (extension : l'option derivations(oui), voie « dérivations » de codage:sous_derivations/7). H : « l'arche flotte » (l'agent n'est pas dit : conditionnel
% par dérivation, codage.pl) ; une lionne niée rend Qn écartée. Une notation n'est pas retirée des codes parce que Qn est écartée (INV-NEC (b)).
controle(a9, Vs) :-
    graphe_cas([entite(e1, arche, p_1), evenement(v1, flotter, p_2), role(v1, theme, e1), entite(e2, lionne, p_3), neg(e2)], G),
    k_de_test_fixe(K),
    Fs = et([type(v(x), arche), evenement(v(e), flotter), role(v(e), agent, v(x))]),
    ligne('H', essai, Fs, type(v(y), lionne), compilee, L1), Ls = [L1], sans_qn(Ls, Ls0),
    executer_complet(Ls, essai, G, K, exhaustif, [derivations(oui)], R), executer_complet(Ls0, essai, G, K, exhaustif, [derivations(oui)], R0),
    violations_ni(R, R0, V1), violations_voc(R, V2),
    phrase(( attend(( statut_de(R, 'H', conditionnel_par_derivation), statut_de(R0, 'H', conditionnel_par_derivation) ), a9_derivation_avec_et_sans_qn),
             attend(annexe_de(R, 'H', ecartee), a9_annexe),
             viols(V1), viols(V2)
           ), Vs).

avec_familles_justifiees(Goal) :-
    setup_call_cleanup(familles_d_essai:approuver_les_requetes, once(Goal), retractall(codage:familles_justifiees(_))).

:- begin_tests(cas_fixes, [setup(sauver_index), cleanup(retablir_index)]).

test(a1_codes_necessaire_plus_forte_que_suffisante) :- controle(a1, Vs), sans_violation(a1, Vs).
test(a1_etabli_exploitable_sans_effet_de_qn_ecartee) :- controle(a1_etabli, Vs), sans_violation(a1_etabli, Vs).
test(a1_etabli_sur_le_k_d30_est_inexploitable_cloture_postulee) :- controle(a1_etabli_d30, Vs), sans_violation(a1_etabli_d30, Vs).
test(a2_qn_seule_non_satisfaite_est_un_diagnostic) :- controle(a2, Vs), sans_violation(a2, Vs).
test(a3_qs_refutee_qn_variee) :- controle(a3, Vs), sans_violation(a3, Vs).
test(a4_qn_contradictoire) :- controle(a4, Vs), sans_violation(a4, Vs).
test(a5_qn_sans_lien_avec_qs) :- controle(a5, Vs), sans_violation(a5, Vs).
test(a6_compilation_partielle) :- controle(a6, Vs), sans_violation(a6, Vs).
test(a7_en_mode_indexe_qn_fait_examiner_qs_refute) :- controle(a7, Vs), sans_violation(a7, Vs).
test(a8_qn_interrompue_qs_complete) :- controle(a8, Vs), sans_violation(a8, Vs).
test(a9_derivations) :- controle(a9, Vs), sans_violation(a9, Vs).

:- end_tests(cas_fixes).

% ================================================================================================================================
% Les cas tirés (A-G1 à A-G4). Graine : OEDIPAMAAS_GRAINE ; nombre : OEDIPAMAAS_CAS_GENERATIFS
% ================================================================================================================================

% un cas : un graphe tiré et un index de 3 à 6 lignes (Qs tirée, Qn tirée indépendamment ou `aucune` avec probabilité 0,2 ; St dans {compilee, partielle})
tirer_cas(cas(G, Ls)) :-
    graphe_aleatoire(G),
    random_between(3, 6, NL), numlist(1, NL, Is), maplist(tirer_ligne, Is, Ls).
tirer_ligne(I, Rc) :-
    atom_concat(q, I, N), requete_aleatoire(requete(_, Fs)), tirer_qn(Fn), un_de([compilee, partielle], St), ligne(N, gen, Fs, Fn, St, Rc).
tirer_qn(Fn) :- ( peut_etre(0.2) -> Fn = aucune ; requete_aleatoire(requete(_, Fn)) ).
% I où chaque Qn est remplacée par une autre Qn tirée
autres_qn(Ls0, Ls) :- maplist([rc(N, L, T, S, _, St, R, F), rc(N, L, T, S, Q, St, R, F)]>>( tirer_qn(Fn), requete_pour(N, Fn, Q) ), Ls0, Ls).
requete_pour(_, aucune, aucune) :- !.
requete_pour(N, F, requete(N, F)).

% les compteurs de la série
:- dynamic compte/2.
compter(Nom) :- ( retract(compte(Nom, N0)) -> N is N0 + 1 ; N = 1 ), assertz(compte(Nom, N)).
le_compte(Nom, N) :- ( compte(Nom, N0) -> N = N0 ; N = 0 ).
reinitialiser_comptes :- retractall(compte(_, _)).

% serie(+Nom, +Graine, +N, +Verif, -Vs) : N cas tirés de la graine ; Verif(Cas, Res) rend `rejete` (précondition de complétude ou forme non remplie :
% le cas est écarté et compté) ou violations(Vs). Les violations (avec le cas, pour le rejouer) sont écrites ; plus de 10 % de cas rejetés est un échec du générateur
serie(Nom, Graine, N, Verif, Vs) :-
    reinitialiser_comptes, set_random(seed(Graine)),
    findall(Nom/I-(Vi-Cas),
            ( between(1, N, I), tirer_cas(Cas), cas_verifie(Verif, Cas, Res),
              (   Res = rejete(Raison) -> atom_concat(rejetes_, Raison, Cpt), compter(Cpt), fail
              ;   Res = violations(Vi0) -> compter(acceptes), Vi0 \== [], Vi = Vi0
              ) ),
            Vs0),
    le_compte(rejetes_completude, Rj),
    (   Rj * 10 > N -> Vs1 = [generateur(Nom, rejetes_par_incompletude(Rj), sur(N))] ; Vs1 = [] ),
    append(Vs1, Vs0, Vs).
cas_verifie(Verif, Cas, Res) :-
    (   catch(call(Verif, Cas, Res0), error(inv_nec_precondition_de_completude(_, _), _), Res0 = rejete(completude)) -> Res = Res0
    ;   Res = rejete(forme) ).

% écrit les premières violations d'une série : le numéro du cas, la graine, le cas
ecrire_serie(Nom, Graine, Vs) :-
    (   Vs == [] -> true
    ;   format(user_error, "INV-NEC violé : série ~w, graine ~d (OEDIPAMAAS_GRAINE=~d)~n", [Nom, Graine, Graine]),
        forall(( nth1(I, Vs, V), I =< 3 ), ( format(user_error, "  ~W~n", [V, [quoted(true), max_depth(10)]]) ))
    ).

% A-G1 (exhaustif) : R-NI contre Qn := aucune, et contre I où chaque Qn est remplacée par une autre Qn tirée ; R-SS, R-SRC, R-VOC
verif_g1_exhaustif(cas(G, Ls), Res) :-
    k_de_test_generatif(K), L = gen,
    autres_qn(Ls, Lv),
    executer(Ls, L, G, K, exhaustif, [], R), executer(Lv, L, G, K, exhaustif, [], Rv),
    sans_qn(Ls, L0), executer(L0, L, G, K, exhaustif, [], R0),
    (   complet(R), complet(Rv), complet(R0)
    ->  violations_ni(R, R0, V1), violations_ni(Rv, R0, V2), violations_ni(R, Rv, V3),
        violations_ss(Ls, L, G, K, R, R0, V4), violations_ss(Lv, L, G, K, Rv, R0, V5),
        violations_une_sortie(Ls, L, G, K, R, V6), violations_une_sortie(Lv, L, G, K, Rv, V7), violations_voc(R0, V8),
        append([V1, V2, V3, V4, V5, V6, V7, V8], Vs), noter_puissance(R, R0), Res = violations(Vs)
    ;   Res = rejete(completude)
    ).

% la puissance du générateur : des cas où une Qn est non satisfaite, où une Qs est réfutée, où une notation est dans le diagnostic
noter_puissance(R, R0) :-
    (   member(code(_, _, _, annexe(_, Ne)), R), memberchk(Ne, [ecartee, contradictoire, non_certifiee]) -> compter(qn_non_satisfaite) ; true ),
    (   member(code(_, suffisante_ecartee, _, _), R0) -> compter(qs_refutee) ; true ),
    (   member(code(_, sans_suffisante, _, _), R) -> compter(dans_le_diagnostic) ; true ),
    (   member(code(_, S, _, _), R0), memberchk(S, [etabli, etablissable, candidat, conditionnel]) -> compter(avec_code_positif) ; true ).

% A-G1 (indexé) : R-IDX, R-SRC, R-VOC
verif_g1_indexe(cas(G, Ls), Res) :-
    k_de_test_generatif(K), L = gen, sans_qn(Ls, L0),
    executer(Ls, L, G, K, exhaustif, [], Rx), executer(Ls, L, G, K, indexe, [], Ri), executer(L0, L, G, K, indexe, [], R0i),
    (   complet(Rx), complet(Ri), complet(R0i)
    ->  violations_idx(Ri, R0i, Rx, V1), violations_une_sortie(Ls, L, G, K, Ri, V2), violations_voc(R0i, V3),
        append([V1, V2, V3], Vs), Res = violations(Vs)
    ;   Res = rejete(completude)
    ).

% A-G2 (renforcer Qs) : une ligne N ; Qs → Qs' par une chaîne de 1 à 3 opérations S1 (ajouter un conjoint), S2 (restreindre une disjonction), S3 (partielle
% → compilee) ; Qn inchangée ; seules les Qs' bien formées sont gardées. Sur l'index renforcé : R-NI (contre Qn := aucune), R-SRC, R-VOC.
% Ce qui n'est PAS un échec : que le renforcement fasse apparaître un suffisante_ecartee ou une entrée de ecartes (R-SRC la fonde sur Qs') ;
% que le statut passe de candidat à etablissable par S3.
verif_g2(cas(G, Ls0), Res) :-
    k_de_test_generatif(K), L = gen,
    random_member(rc(N, _, _, _, _, _, _, _), Ls0),
    random_between(1, 3, NOps), length(Ops, NOps), maplist([O]>>un_de([s1, s2, s3], O), Ops),
    foldl(renforcer(N), Ops, Ls0-0, Ls-Applique),
    (   Applique > 0, bien_formes(Ls)
    ->  sans_qn(Ls, L0),
        executer(Ls, L, G, K, exhaustif, [], R), executer(L0, L, G, K, exhaustif, [], R0),
        (   complet(R), complet(R0)
        ->  violations_ni(R, R0, V1), violations_une_sortie(Ls, L, G, K, R, V2), violations_voc(R0, V3),
            append([V1, V2, V3], Vs), compter(renforcees),
            (   member(code(_, suffisante_ecartee, _, _), R) -> compter(renforcee_et_refutee) ; true ),
            Res = violations(Vs)
        ;   Res = rejete(completude)
        )
    ;   Res = rejete(forme)
    ).
renforcer(N, Op, Ls0-A0, Ls-A) :-
    (   renforcer_une(N, Op, Ls0, Ls2) -> Ls = Ls2, A is A0 + 1 ; Ls = Ls0, A = A0 ).
renforcer_une(N, s1, Ls0, Ls) :-
    memberchk(rc(N, L, T, requete(N, F), Qn, St, R, Fa), Ls0), atome_gen(A),
    remplacer_ligne(N, rc(N, L, T, requete(N, et([F, A])), Qn, St, R, Fa), Ls0, Ls).
renforcer_une(N, s2, Ls0, Ls) :-
    memberchk(rc(N, L, T, requete(N, F), Qn, St, R, Fa), Ls0),
    findall(F2, restriction(F, F2), Fs), Fs = [_|_], random_member(F1, Fs),
    remplacer_ligne(N, rc(N, L, T, requete(N, F1), Qn, St, R, Fa), Ls0, Ls).
renforcer_une(N, s3, Ls0, Ls) :-
    memberchk(rc(N, L, T, Qs, Qn, partielle, R, Fa), Ls0),
    remplacer_ligne(N, rc(N, L, T, Qs, Qn, compilee, R, Fa), Ls0, Ls).
remplacer_ligne(N, Nouvelle, Ls0, Ls) :- maplist(remplacer_si(N, Nouvelle), Ls0, Ls).
remplacer_si(N, Nouvelle, R0, R) :- R0 = rc(N0, _, _, _, _, _, _, _), ( N0 == N -> R = Nouvelle ; R = R0 ).
bien_formes(Ls) :- forall(( member(rc(_, _, _, Q, Qn, _, _, _), Ls), member(X, [Q, Qn]), X \== aucune ), requetes:bien_formee(X, [])).

% S2 : retirer une branche d'un `ou` de 3 branches ou plus, ou remplacer `ou([F1, F2])` par F1 (ou F2)
restriction(ou(Bs), ou(Bs2)) :- Bs = [_, _, _|_], nth1(_, Bs, _, Bs2).
restriction(ou([B1, B2]), B) :- member(B, [B1, B2]).
restriction(ou(Bs), ou(Bs2)) :- nth1(I, Bs, B, Rest), restriction(B, B2), nth1(I, Bs2, B2, Rest).
restriction(et(Fs), et(Fs2)) :- nth1(I, Fs, B, Rest), restriction(B, B2), nth1(I, Fs2, B2, Rest).

% A-G3 (affaiblir, renforcer ou retirer Qn) : Qn → Qn' par W1 (retirer un conjoint d'un `et`), W2 (ajouter un disjoint), W3 (aucune), W4 (ajouter un
% conjoint : un « facultatif » exigé, comme CE22) ; R-NI entre (Qs, Qn) et (Qs, Qn') : aucun changement de statut, de détail, ni de Ref.
verif_g3(cas(G, Ls), Res) :-
    k_de_test_generatif(K), L = gen,
    random_member(rc(N, _, _, _, Qn0, _, _, _), Ls),
    un_de([w1, w2, w3, w4], W),
    (   modifier_qn(W, N, Qn0, Qn1), bien_formee_qn(N, Qn1)
    ->  avec_qn(N, Qn1, Ls, Ls1),
        executer(Ls, L, G, K, exhaustif, [], R), executer(Ls1, L, G, K, exhaustif, [], R1),
        (   complet(R), complet(R1)
        ->  violations_ni(R, R1, V1), violations_une_sortie(Ls1, L, G, K, R1, V2),
            append(V1, V2, Vs), compter(qn_modifiee), Res = violations(Vs)
        ;   Res = rejete(completude)
        )
    ;   Res = rejete(forme)
    ).
bien_formee_qn(_, aucune) :- !.
bien_formee_qn(_, requete(N, F)) :- requetes:bien_formee(requete(N, F), []).
modifier_qn(w3, _, _, aucune).
modifier_qn(w1, _, requete(N, F), requete(N, F1)) :- findall(F2, retrait_de_conjoint(F, F2), Fs), Fs = [_|_], random_member(F1, Fs).
modifier_qn(w2, _, requete(N, F), requete(N, ou([F, A]))) :- atome_gen(A).
modifier_qn(w2, N, aucune, requete(N, A)) :- atome_gen(A).
modifier_qn(w4, _, requete(N, F), requete(N, et([F, A]))) :- atome_gen(A).
modifier_qn(w4, N, aucune, requete(N, A)) :- atome_gen(A).
retrait_de_conjoint(et(Fs), F) :- Fs = [_, _|_], nth1(_, Fs, _, Rest), ( Rest = [Un] -> F = Un ; F = et(Rest) ).
retrait_de_conjoint(et(Fs), et(Fs2)) :- nth1(I, Fs, B, Rest), retrait_de_conjoint(B, B2), nth1(I, Fs2, B2, Rest).
retrait_de_conjoint(ou(Bs), ou(Bs2)) :- nth1(I, Bs, B, Rest), retrait_de_conjoint(B, B2), nth1(I, Bs2, B2, Rest).

% A-G4 (la sortie) : C' = C où l'annexe Necessaire de chaque code est tirée dans les huit valeurs ; R-JSON ; satisfaction.necessaire suit la table de
% INTEGRATION_NOYAU.md, § 3 ; oedipamaas:usages_du_document/4 (avec et sans l'option `usages`) rend les mêmes codes écrits (à satisfaction.necessaire
% près) et les mêmes usages_filtres. Sans l'option, aucun code n'est omis : aucun client ne filtre un code parce que necessaire vaut false (§ 8).
verif_g4(cas(G, Ls), Res) :- verif_g4(false, cas(G, Ls), Res).
verif_g4_etabli(Cas, Res) :- verif_g4(true, Cas, Res).
verif_g4(true, Cas, Res) :- !, avec_familles_justifiees(verif_g4_corps("normal", Cas, Res)).
verif_g4(false, Cas, Res) :- verif_g4_corps("tests", Cas, Res).
verif_g4_corps(Usage, cas(G, Ls), Res) :-
    k_de_test_generatif(K), L = gen,
    executer(Ls, L, G, K, exhaustif, [], R),
    (   R == [] -> Res = rejete(vide)                 % aucun code : rien à traduire (compté, ni une incomplétude ni un échec)
    ;   complet(R)
    ->  valeurs_de_annexe(Valeurs),
        maplist(annexe_tiree(Valeurs), R, R1),
        violations_json(L, K, Usage, R, R1, V1),
        findall(V, ( member(Val, Valeurs), avec_annexe(R, Val, Ru), violations_json(L, K, Usage, R, Ru, Vj), member(V, Vj) ), V2),
        violations_table_necessaire(L, K, Usage, R1, V3),
        violations_usages(L, K, Usage, R, R1, V4),
        append([V1, V2, V3, V4], Vs), compter(sorties), Res = violations(Vs)
    ;   Res = rejete(completude)
    ).
annexe_tiree(Valeurs, code(N, S, D, annexe(C, _)), code(N, S, D, annexe(C, V))) :- un_de(Valeurs, V).
% satisfaction.necessaire d'un code : la table de la spécification (1.3, F-27 : un code incomplet dit lui aussi sa nécessaire d'après son propre calcul)
violations_table_necessaire(L, K, Usage, R, Vs) :-
    sortie_de(L, K, Usage, R, sortie(Js, _, _, _), _),
    findall(table_necessaire(N, Ne, Nec, attendu(Att)),
            ( member(code(N0, S, _, annexe(_, Ne)), R), S \== sans_suffisante, format(string(N), "~w", [N0]),
              json_necessaire(Js, N, Nec), necessaire_json(Ne, Att), Nec \== Att ),
            Vs).
violations_usages(L, K, Usage, R1, R2, Vs) :-
    sortie_de(L, K, Usage, R1, sortie(J1, _, _, _), _), sortie_de(L, K, Usage, R2, sortie(J2, _, _, _), _),
    findall(V, ( member(Us, [[certifie, appui_lexical_direct, exploratoire, hors_usage], [certifie], [exploratoire, hors_usage], []]),
                 usages_de_deux(Us, J1, J2, V) ), Vs0),
    % sans l'option : tous les codes sont écrits (aucun filtrage), et aucun champ n'est ajouté
    oedipamaas:usages_du_document(_{}, J1, E1, F1), oedipamaas:usages_du_document(_{}, J2, E2, F2),
    sans_necessaire(E1, E1m), sans_necessaire(E2, E2m),
    (   E1 =@= J1, E2 =@= J2, F1 =@= _{}, F2 =@= _{}, E1m =@= E2m -> Vs1 = [] ; Vs1 = [usages_sans_option(omis_ou_differents(E1m, E2m))] ),
    append(Vs0, Vs1, Vs).
usages_de_deux(Us, J1, J2, V) :-
    Doc = _{options: _{usages: Us}},
    oedipamaas:usages_du_document(Doc, J1, E1, F1), oedipamaas:usages_du_document(Doc, J2, E2, F2),
    sans_necessaire(E1, E1m), sans_necessaire(E2, E2m),
    (   E1m =@= E2m, F1 =@= F2 -> fail ; V = usages_differents(Us, E1m, E2m, F1, F2) ).

:- begin_tests(generatif, [setup(( sauver_index, ecrire_graine('test_inv_nec (niveau A)') )), cleanup(retablir_index)]).

serie_ok(Nom, Verif) :-
    graine(S), nb_cas(N), serie(Nom, S, N, Verif, Vs), ecrire_serie(Nom, S, Vs),
    findall(C-V, ( member(C, [acceptes, rejetes_completude, rejetes_forme, rejetes_vide, qn_non_satisfaite, qs_refutee, dans_le_diagnostic, avec_code_positif, renforcees,
                                 renforcee_et_refutee, qn_modifiee, sorties]), le_compte(C, V), V > 0 ), Cs),
    format(user_error, "  ~w : ~q~n", [Nom, Cs]),
    Vs == [].

test(a_g1_qn_arbitraire_exhaustif) :-
    serie_ok(a_g1_exhaustif, verif_g1_exhaustif),
    % la puissance : le générateur exerce la propriété (des Qn non satisfaites, des Qs réfutées, des diagnostics, des codes positifs)
    forall(member(C, [qn_non_satisfaite, qs_refutee, dans_le_diagnostic, avec_code_positif]),
           ( le_compte(C, V), nb_cas(N), Seuil is max(1, N // 20),
             ( V >= Seuil -> true ; format(user_error, "générateur trop pauvre : ~w = ~d < ~d~n", [C, V, Seuil]), fail ) )).
test(a_g1_qn_arbitraire_indexe) :- serie_ok(a_g1_indexe, verif_g1_indexe).
test(a_g2_renforcer_qs) :-
    serie_ok(a_g2, verif_g2),
    le_compte(renforcees, V), nb_cas(N), Seuil is max(1, N // 10),
    ( V >= Seuil -> true ; format(user_error, "générateur trop pauvre : renforcees = ~d < ~d~n", [V, Seuil]), fail ).
test(a_g3_affaiblir_renforcer_ou_retirer_qn) :-
    serie_ok(a_g3, verif_g3),
    le_compte(qn_modifiee, V), nb_cas(N), Seuil is max(1, N // 5),
    ( V >= Seuil -> true ; format(user_error, "générateur trop pauvre : qn_modifiee = ~d < ~d~n", [V, Seuil]), fail ).
test(a_g4_la_sortie) :-
    serie_ok(a_g4, verif_g4),
    le_compte(sorties, V), nb_cas(N), Seuil is max(1, N // 4),
    ( V >= Seuil -> true ; format(user_error, "générateur trop pauvre : sorties = ~d < ~d~n", [V, Seuil]), fail ).
test(a_g4_la_sortie_avec_une_famille_justifiee_usage_normal) :-
    serie_ok(a_g4_etabli, verif_g4_etabli).

:- end_tests(generatif).

% ================================================================================================================================
% La sensibilité des oracles : chaque relation voit une violation fabriquée à la main (un test négatif, indépendant du moteur),
% et les cas limites
% ================================================================================================================================

:- begin_tests(oracles_sensibles, [setup(sauver_index), cleanup(retablir_index)]).

ca(N, S, D, A, code(N, S, D, annexe(complet, A))).
ref(refutation([v(x)-e1], substitution, [auteur])).

% R-NI : la projection retire l'annexe : positif (même Π, annexes différentes) ; négatif (statut, détail, réfutation différents)
test(r_ni_ignore_l_annexe_necessaire) :-
    ca(p, etablissable, [], ecartee, C1), ca(p, etablissable, [], aucune, C2), violations_ni([C1], [C2], Vs), assertion(Vs == []).
test(r_ni_voit_un_statut_different, [forall(member(S, [suffisante_ecartee, rejete_par_le_verificateur, contradictoire]))]) :-
    ca(p, etablissable, [], ecartee, C1), ca(p, S, [], ecartee, C2), violations_ni([C1], [C2], Vs), assertion(Vs \== []).
test(r_ni_voit_un_code_qui_disparait) :-
    ca(p, etablissable, [], ecartee, C1), violations_ni([C1], [], Vs), assertion(Vs \== []).
test(r_ni_voit_une_reflexion_differente) :-
    ref(Rf), ca(p, suffisante_ecartee, [Rf], aucune, C1), ca(p, suffisante_ecartee, [refutation([v(x)-e2], substitution, [auteur])], aucune, C2),
    violations_ni([C1], [C2], Vs), assertion(Vs \== []).
test(r_ni_le_diagnostic_n_est_pas_dans_pi) :-             % limite : un code sans_suffisante en plus ne change pas Π
    ca(p, etablissable, [], aucune, C1), ca(q, sans_suffisante, [], ecartee, C2), violations_ni([C1, C2], [C1], Vs), assertion(Vs == []).

% R-VOC : positif (statuts du vocabulaire, portée substitution) ; négatif (ecarte, refute, exclu, portée autre)
test(r_voc_accepte_le_vocabulaire) :-
    statuts_de_code(Vocab), findall(C, ( member(S, Vocab), ca(n, S, [], aucune, C) ), R), violations_voc(R, Vs), assertion(Vs == []).
test(r_voc_refuse_un_statut_de_rejet, [forall(member(S, [ecarte, refute, exclu, rejete, ecartee]))]) :-
    ca(p, S, [], aucune, C), violations_voc([C], Vs), assertion(Vs \== []).
test(r_voc_refuse_une_portee_autre, [forall(member(P, [globale, notation, locale]))]) :-
    ca(p, suffisante_ecartee, [refutation([v(x)-e1], P, [auteur])], aucune, C), violations_voc([C], Vs), assertion(Vs \== []).
test(r_voc_resultat_vide) :- violations_voc([], Vs), assertion(Vs == []).

% R-SRC : une réfutation qui n'est pas celle de Qs (positif : celle de Qs ; négatif : une autre, ou sur un code qui n'est pas suffisante_ecartee)
test(r_src_positif_negatif) :-
    graphe_cas([entite(e1, homme, p_1), nom(n1, e1, pierre, p_2), neg(n1)], G), k_de_test_fixe(K),
    Fs = et([type(v(x), homme), nom(v(x), ['PIERRE'])]), ligne('D', essai, Fs, aucune, compilee, L1), Ls = [L1],
    executer_complet(Ls, essai, G, K, exhaustif, [], R), violations_src(Ls, essai, G, K, R, V0), assertion(V0 == []),
    refutations_de_qs(K, G, essai, requete('D', Fs), RefQs), assertion(RefQs \== []),
    Autre = refutation([v(x)-e9], substitution, [auteur]), R2 = [code('D', suffisante_ecartee, [Autre], annexe(complet, aucune))],
    violations_src(Ls, essai, G, K, R2, V1), assertion(V1 \== []),
    R3 = [code('D', etablissable, [Autre], annexe(complet, ecartee))],
    violations_src(Ls, essai, G, K, R3, V2), assertion(V2 \== []),
    R4 = [code('D', suffisante_ecartee, [], annexe(complet, aucune))],
    violations_src(Ls, essai, G, K, R4, V3), assertion(V3 \== []).
test(r_src_un_code_sans_refutation_est_conforme) :-       % limite : aucun suffisante_ecartee
    graphe_cas([entite(e1, homme, p_1)], G), k_de_test_fixe(K), ligne('P', essai, type(v(x), homme), aucune, compilee, L1),
    executer_complet([L1], essai, G, K, exhaustif, [], R), violations_src([L1], essai, G, K, R, Vs), assertion(Vs == []).

% R-SS : positif (le diagnostic attendu) ; négatif (le diagnostic manque ; un diagnostic de trop ; SS non vide sans Qn)
test(r_ss_positif_negatif) :-
    graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), neg(e2)], G), k_de_test_fixe(K),
    ligne('Q', essai, type(v(x), tigre), type(v(y), lionne), compilee, L1), Ls = [L1], sans_qn(Ls, Ls0),
    executer_complet(Ls, essai, G, K, exhaustif, [], R), executer_complet(Ls0, essai, G, K, exhaustif, [], R0),
    violations_ss(Ls, essai, G, K, R, R0, V0), assertion(V0 == []),
    violations_ss(Ls, essai, G, K, [], R0, V1), assertion(V1 \== []),                  % le diagnostic manque
    violations_ss(Ls, essai, G, K, R, R, V2), assertion(V2 \== []),                    % SS(R') non vide
    violations_ss(Ls0, essai, G, K, R, R0, V3), assertion(V3 \== []).                  % un diagnostic de trop (aucune Qn dans l'index)
test(r_ss_notation_a_la_fois_dans_pi_et_diagnostic) :-
    C1 = code(q, sans_suffisante, [], annexe(complet, ecartee)), C2 = code(q, etablissable, [], annexe(complet, ecartee)),
    ligne(q, essai, type(v(x), tigre), type(v(y), lionne), compilee, L1),
    graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), neg(e2)], G), k_de_test_fixe(K),
    violations_ss([L1], essai, G, K, [C1, C2], [], Vs), assertion(memberchk(ss_dans_pi(_), Vs)).

% R-IDX : positif ; négatifs (le mode indexé sans Qn n'est pas inclus dans le mode indexé avec Qn ; un code indexé absent de l'exhaustif ;
% les codes positifs diffèrent)
test(r_idx_positif_negatif) :-
    P = code(p, etablissable, [], annexe(complet, aucune)), Q = code(q, candidat, [], annexe(complet, aucune)),
    S = code(s, suffisante_ecartee, [refutation([v(x)-e1], substitution, [auteur])], annexe(complet, ecartee)),
    violations_idx([P, S], [P], [P, S], V0), assertion(V0 == []),          % Qn amène S à l'examen : admis (voie 1)
    violations_idx([P, Q], [P], [P, Q], V1), assertion(V1 \== []),        % un code positif présent avec Qn et absent sans Qn : (2) violée
    violations_idx([P], [P, S], [P, S], V2), assertion(V2 \== []),        % le mode indexé sans Qn n'est pas inclus dans le mode indexé avec Qn
    violations_idx([P, S], [P], [P], V3), assertion(V3 \== []),           % un code indexé absent de l'exhaustif
    violations_idx([P], [P], [P, Q], V4), assertion(V4 \== []).           % l'indexé a perdu un code positif de l'exhaustif
test(r_idx_les_codes_positifs_sont_les_memes_limite_vide) :- violations_idx([], [], [], Vs), assertion(Vs == []).

% R-JSON : les listes ne diffèrent que par l'annexe : rien ; un statut différent : violation ; le nombre de codes différent : violation
test(r_json_positif_negatif) :-
    graphe_cas([entite(e1, homme, p_1), entite(e2, lionne, p_2), neg(e2)], G), k_de_test_fixe(K),
    qn_a1(Qn), ls_a1(Qn, Ls), executer_complet(Ls, essai, G, K, exhaustif, [], R),
    avec_annexe(R, etablie, R1), violations_json(essai, K, "tests", R, R1, V0), assertion(V0 == []),
    R = [code(N, S, D, A)], R2 = [code(N, suffisante_ecartee, D, A)],
    ( S == etablissable -> true ; throw(error(inv_nec_test_a_revoir, _)) ),
    violations_json(essai, K, "tests", R, R2, V1), assertion(V1 \== []),
    violations_json(essai, K, "tests", R, [], V2), assertion(V2 \== []).
test(r_json_table_du_necessaire) :-
    forall(member(Ne-Nec, [etablie-true, etablie_sous_hypotheses-true, ecartee-false, contradictoire-false, non_certifiee-false, inconnue-false,
                           aucune-null, interrompue(incomplet)-null, interrompue(etablie)-true,
                           interrompue(etablie_sous_hypotheses)-true, mal_formee-null]),            % F-27 : l'ancien `incomplet` est refusé
           ( necessaire_json(Ne, Att), assertion(Att == Nec) )).

% le validateur est bien appelé : un document altéré est refusé (le test négatif de la validation de R-JSON)
test(le_validateur_refuse_un_document_altere) :-
    document_de(sortie([], [], [], true), "doc", "tests", D0), json_relu_pour_test(D0, D), protocole:valider_sortie(D, E0), assertion(E0 == []),
    D1 = D.put(protocole, "9.9"), protocole:valider_sortie(D1, E1), assertion(E1 \== []),
    D2 = D.put(codes, [_{notation: "P"}]), protocole:valider_sortie(D2, E2), assertion(E2 \== []).
json_relu_pour_test(D, D1) :- with_output_to(string(S), json_write_dict(current_output, D, [width(0)])), atom_json_dict(S, D1, []).

% la graine et le nombre de cas : la variable d'environnement, sinon le défaut ; une valeur invalide est une erreur (aucun repli silencieux)
test(graine_et_nombre_de_cas_par_defaut) :-
    setup_call_cleanup(( getenv_ou_rien('OEDIPAMAAS_GRAINE', G0), getenv_ou_rien('OEDIPAMAAS_CAS_GENERATIFS', N0),
                         unsetenv('OEDIPAMAAS_GRAINE'), unsetenv('OEDIPAMAAS_CAS_GENERATIFS') ),
                       ( graine(G), nb_cas(N), assertion(G == 20261215), assertion(N == 300) ),
                       ( rendre_env('OEDIPAMAAS_GRAINE', G0), rendre_env('OEDIPAMAAS_CAS_GENERATIFS', N0) )).
test(graine_et_nombre_de_cas_de_l_environnement) :-
    setup_call_cleanup(( getenv_ou_rien('OEDIPAMAAS_GRAINE', G0), getenv_ou_rien('OEDIPAMAAS_CAS_GENERATIFS', N0),
                         setenv('OEDIPAMAAS_GRAINE', '42'), setenv('OEDIPAMAAS_CAS_GENERATIFS', '7') ),
                       ( graine(G), nb_cas(N), assertion(G == 42), assertion(N == 7) ),
                       ( rendre_env('OEDIPAMAAS_GRAINE', G0), rendre_env('OEDIPAMAAS_CAS_GENERATIFS', N0) )).
test(graine_invalide_est_une_erreur, [throws(error(domain_error(_, _), _))]) :-
    setup_call_cleanup(( getenv_ou_rien('OEDIPAMAAS_GRAINE', G0), setenv('OEDIPAMAAS_GRAINE', 'abc') ), graine(_), rendre_env('OEDIPAMAAS_GRAINE', G0)).
test(nombre_de_cas_nul_est_une_erreur, [throws(error(domain_error(_, _), _))]) :-
    setup_call_cleanup(( getenv_ou_rien('OEDIPAMAAS_CAS_GENERATIFS', N0), setenv('OEDIPAMAAS_CAS_GENERATIFS', '0') ), nb_cas(_), rendre_env('OEDIPAMAAS_CAS_GENERATIFS', N0)).
getenv_ou_rien(V, X) :- ( getenv(V, X0) -> X = valeur(X0) ; X = rien ).
rendre_env(V, rien) :- !, unsetenv(V).
rendre_env(V, valeur(X)) :- setenv(V, X).
% deux séries de même graine donnent les mêmes cas ; deux graines différentes, des cas différents (le générateur dépend bien de la graine)
test(meme_graine_memes_cas_graines_differentes_cas_differents) :-
    cas_de_graine(7, C1), cas_de_graine(7, C2), cas_de_graine(8, C3), assertion(C1 == C2), assertion(C1 \== C3).
cas_de_graine(S, Cas) :- set_random(seed(S)), findall(C, ( between(1, 5, _), tirer_cas(C) ), Cas).

% les préconditions : l'identifiant de Qn, la complétude (des ERREURS du test, jamais une réussite)
test(precondition_identifiant_de_qn_different_de_la_notation, [throws(error(inv_nec_identifiant_de_requete_different_de_la_notation(_, _, _), _))]) :-
    controler_lignes([rc(n1, essai, classe, requete(n1, type(v(x), homme)), requete(autre, type(v(x), homme)), compilee, [], f)]).
test(precondition_identifiant_de_qn_correct) :-
    ligne(n1, essai, type(v(x), homme), type(v(y), lion), compilee, L), controler_lignes([L]).
test(precondition_identifiant_de_qs_different_de_la_notation, [throws(error(inv_nec_identifiant_de_requete_different_de_la_notation(_, _, _), _))]) :-
    controler_lignes([rc(n1, essai, classe, requete(autre, type(v(x), homme)), aucune, compilee, [], f)]).
% F-27 : la complétude de P-C est la complétude DÉCISIONNELLE (la suffisante et sa vérification) ; une échéance passée interrompt la suffisante
test(precondition_de_completude_un_calcul_interrompu_est_une_erreur, [throws(error(inv_nec_precondition_de_completude(_, _), _))]) :-
    g_a8(G), k_de_test_fixe(K), qn_a8(Qn), ligne('P', essai, type(v(x), homme), Qn, compilee, L1),
    get_time(Maintenant), Passee is Maintenant - 1.0,
    executer_complet([L1], essai, G, K, exhaustif, [echeance(Passee)], _).
% F-27 : une nécessaire interrompue (budget réglé pour que Qs finisse et Qn non) n'est plus une violation de la précondition de complétude
test(precondition_de_completude_une_necessaire_interrompue_n_est_plus_une_erreur) :-
    g_a8(G), k_de_test_fixe(K), qn_a8(Qn), ligne('P', essai, type(v(x), homme), Qn, compilee, L1),
    executer_complet([L1], essai, G, K, exhaustif, [budget(12)], R),
    assertion(memberchk(code('P', _, _, annexe(complet, interrompue(incomplet))), R)).

% les cas limites : un index vide, aucune Qn nulle part, un graphe sans assertion
test(limite_index_vide) :-
    k_de_test_fixe(K), g_a1(G), executer_complet([], essai, G, K, exhaustif, [], R), assertion(R == []),
    executer_complet([], essai, G, K, indexe, [], Ri), assertion(Ri == []),
    violations_ni(R, Ri, V), assertion(V == []).
test(limite_aucune_qn_nulle_part_sans_qn_est_l_identite) :-
    g_a1(G), k_de_test_fixe(K), ls_a1(aucune, Ls), sans_qn(Ls, Ls0), assertion(Ls == Ls0),
    relations_exhaustives(limite, Ls, essai, G, K, R, R0, Vs), assertion(Vs == []), assertion(R == R0).
test(limite_graphe_sans_assertion) :-
    graphe_cas([], G), k_de_test_fixe(K), qn_a1(Qn), ls_a1(Qn, Ls),
    relations_exhaustives(limite_vide, Ls, essai, G, K, R, _, Vs), assertion(Vs == []), assertion(R == []).
test(limite_l_index_du_processus_est_retabli) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee(avant, essai, classe, requete(avant, type(v(x), a)), aucune, compilee, [], f)),
    sauver_index, ls_a1(aucune, Ls), installer_index(Ls),
    assertion(\+ requetes_index:requete_compilee(avant, _, _, _, _, _, _, _)),
    retablir_index,
    assertion(requetes_index:requete_compilee(avant, essai, classe, requete(avant, type(v(x), a)), aucune, compilee, [], f)),
    assertion(\+ requetes_index:requete_compilee('P', _, _, _, _, _, _, _)),
    sauver_index.                                     % le nettoyage de l'unité rétablit un index vide ou celui des autres tests

% les outils de transformation de l'index : sans_qn, avec_qn, avec_qn_de
test(variantes_de_l_index) :-
    ligne(a, essai, type(v(x), homme), type(v(y), lion), compilee, La), ligne(b, essai, type(v(x), femme), aucune, partielle, Lb),
    sans_qn([La, Lb], S), assertion(S = [rc(a, _, _, _, aucune, _, _, _), rc(b, _, _, _, aucune, _, _, _)]),
    avec_qn_de(b, type(v(z), chat), [La, Lb], V), assertion(V = [La, rc(b, essai, classe, _, requete(b, type(v(z), chat)), partielle, [], classe/1/[[type]])]),
    avec_qn_de(a, aucune, [La, Lb], W), assertion(W = [rc(a, _, _, _, aucune, _, _, _), Lb]).

% tuee/2 : un mutant est tué par une violation, ou par une exception ; il survit si l'oracle ne voit rien
test(tuee_par_une_violation) :- tuee([Vs]>>( Vs = [v] ), R), assertion(R == violation([v])).
test(tuee_par_une_exception_jamais_un_saut) :- tuee([_]>>throw(error(domain_error(statut_des_usages, ecarte), _)), R), assertion(R = exception(_)).
test(tuee_par_un_echec_de_l_oracle) :- tuee([_]>>fail, R), assertion(R == echec_de_l_oracle).
test(survit_si_l_oracle_ne_voit_rien, [fail]) :- tuee([Vs]>>( Vs = [] ), _).

:- end_tests(oracles_sensibles).

% ================================================================================================================================
% Les mutants simulés (MU-in) : wrap_predicate/4 le temps d'un test ; l'oracle DOIT échouer sur le mutant, et réussir une fois l'enveloppe retirée
% ================================================================================================================================
%
% Une enveloppe qui change une valeur de sortie appelle le prédicat d'origine sur une COPIE des arguments (copy_term/2), puis lie la sortie
% d'origine à la valeur mutée. Les contrôles sont ceux des cas fixes (a1 … a9) et des séries tirées (graine fixe, 30 cas, indépendants de
% OEDIPAMAAS_CAS_GENERATIFS : le test des mutants est déterministe).

controles_des_mutants([a1, a1_etabli, a2, a3, a4, a5, a6, a7, a8, a9, g1_exhaustif, g1_indexe, g2, g3, g4, g4_etabli]).
graine_des_mutants(20261215).
nb_cas_des_mutants(30).

% un contrôle : [] (il tient) ou les violations ; une exception est une violation du contrôle (jamais un saut)
joue_controle(Nom, Resultat) :-
    catch(( controle_nomme(Nom, Vs) -> ( Vs == [] -> Resultat = tient ; Resultat = viole(Vs) ) ; Resultat = echec ),
          E, Resultat = exception(E)).
controle_nomme(Nom, Vs) :- clause(controle(Nom, _), _), !, controle(Nom, Vs).
controle_nomme(Nom, Vs) :-
    sub_atom(Nom, 0, _, _, g),
    memberchk(Nom-Verif, [g1_exhaustif-verif_g1_exhaustif, g1_indexe-verif_g1_indexe, g2-verif_g2, g3-verif_g3, g4-verif_g4,
                          g4_etabli-verif_g4_etabli]),
    graine_des_mutants(S), nb_cas_des_mutants(N), serie(Nom, S, N, Verif, Vs).

% les contrôles qui voient le mutant : [Nom-Resultat] pour chaque contrôle qui ne tient pas
tues_par(Tues) :-
    controles_des_mutants(Cs), findall(C-R, ( member(C, Cs), joue_controle(C, R), R \== tient ), Tues).

% mutant(+Id, -Installation, -Retrait)
% F-27 : l'assemblage d'un code, codage:code/7 (K, G, L, N, Rs, Rn, Code), est devenu codage:code/5 (L, N, Suffisante, Rn, Code) : les statuts des
% suffisantes, avec la vérification de leurs preuves, sont calculés AVANT le lot des nécessaires (ordre des calculs, § 3.2 de la spécification) ; le
% dernier argument, le code, et donc les mutants MU-1, MU-2 et MU-4, sont inchangés
mutant(mu1, installer_mu1, retirer_mu1).
mutant(mu2, installer_mu2, retirer_mu2).
mutant(mu3, installer_mu3, retirer_mu3).
mutant(mu4, installer_mu4, retirer_mu4).
mutant(mu5, installer_mu5, retirer_mu5).
mutant(mu5b, installer_mu5b, retirer_mu5b).
mutant(mu6, installer_mu6, retirer_mu6).
mutant(mu7, installer_mu7, retirer_mu7).
mutant(mu8, installer_mu8, retirer_mu8).
mutant(mu9, installer_mu9, retirer_mu9).
mutant(mu10, installer_mu10, retirer_mu10).

% MU-1 : codage:code/5 : si Necessaire ∈ {ecartee, contradictoire}, Statut := suffisante_ecartee, Detail := []
installer_mu1 :-
    wrap_predicate(codage:code(_L, _N, _S, _Rn, Code), mu1, W,
                   ( copy_term(Code-W, Code2-W2), call(W2),
                     (   Code2 = code(N2, _, _, annexe(C2, Ne2)), memberchk(Ne2, [ecartee, contradictoire])
                     ->  Code = code(N2, suffisante_ecartee, [], annexe(C2, Ne2))
                     ;   Code = Code2 ) )).
retirer_mu1 :- unwrap_predicate(codage:code/5, mu1).
% MU-2 : codage:code/5 : si Necessaire = ecartee, échouer (le code disparaît)
installer_mu2 :-
    wrap_predicate(codage:code(_L, _N, _S, _Rn, Code), mu2, W,
                   ( copy_term(Code-W, Code2-W2), call(W2), Code2 = code(_, _, _, annexe(_, Ne2)), Ne2 \== ecartee, Code = Code2 )).
retirer_mu2 :- unwrap_predicate(codage:code/5, mu2).
% MU-3 : codage:codes/6 : retirer de Resultats les codes dont Necessaire ∉ {etablie, etablie_sous_hypotheses, aucune}
installer_mu3 :-
    wrap_predicate(codage:codes(_K, _L, _G, _Ns, _Ob, Rs), mu3, W,
                   ( copy_term(Rs-W, Rs2-W2), call(W2),
                     include([code(_, _, _, annexe(_, Ne))]>>memberchk(Ne, [etablie, etablie_sous_hypotheses, aucune]), Rs2, Rs ) )).
retirer_mu3 :- unwrap_predicate(codage:codes/6, mu3).
% MU-4 : codage:code/5 : si Necessaire = ecartee, Statut := ecarte (un statut « notation réfutée ») ; à la sortie, l'erreur statut_des_usages est lue
% comme un échec du contrôle (joue_controle/2 attrape l'exception), jamais comme un saut
installer_mu4 :-
    wrap_predicate(codage:code(_L, _N, _S, _Rn, Code), mu4, W,
                   ( copy_term(Code-W, Code2-W2), call(W2),
                     (   Code2 = code(N2, _, D2, annexe(C2, ecartee)) -> Code = code(N2, ecarte, D2, annexe(C2, ecartee)) ; Code = Code2 ) )).
retirer_mu4 :- unwrap_predicate(codage:code/5, mu4).
% MU-5 : codage:candidates/5 (mode indexé) : ne garder une notation que si une clé de sa Qn est aussi une clé du graphe (une notation sans Qn : non gardée)
installer_mu5 :- installer_candidates(mu5, strict).
retirer_mu5 :- unwrap_predicate(codage:candidates/5, mu5).
% MU-5b : la variante indulgente : une notation sans Qn est gardée
installer_mu5b :- installer_candidates(mu5b, indulgent).
retirer_mu5b :- unwrap_predicate(codage:candidates/5, mu5b).
installer_candidates(Nom, Variante) :-
    wrap_predicate(codage:candidates(K, L, G, Mode, Ns), Nom, W,
                   ( copy_term(Ns-W, Ns2-W2), call(W2),
                     (   Mode == indexe
                     ->  codage:cles_du_graphe(K, L, G, Cs),
                         include(cle_de_qn_dans(Variante, L, Cs), Ns2, Ns)
                     ;   Ns = Ns2 ) )).
cle_de_qn_dans(Variante, L, Cs, N) :-
    requetes_index:requete_compilee(N, L, _, _, Qn, _, _, _),
    (   Qn == aucune -> Variante == indulgent
    ;   Qn = requete(_, F), codage:cas_dnf(F, As), codage:cle_de_clause(As, C), memberchk(C, Cs), !
    ).
% MU-6 : sortie_noyau:codes_vers_json/5 : ajouter à ecartes une entrée pour chaque code dont l'annexe vaut ecartee
installer_mu6 :-
    wrap_predicate(sortie_noyau:codes_vers_json(_Lg, _Rg, Codes, _KC, Sortie), mu6, W,
                   ( copy_term(Sortie-Codes-W, sortie(Js, Ec, SS, Co)-Codes2-W2), call(W2), Codes2 = Codes,
                     findall(_{notation: Nt, portee: "substitution", referents: _{}, fondements: ["necessaire"]},
                             ( member(code(N, _, _, annexe(_, ecartee)), Codes), format(string(Nt), "~w", [N]) ), Plus),
                     append(Ec, Plus, Ec2), Sortie = sortie(Js, Ec2, SS, Co) )).
retirer_mu6 :- unwrap_predicate(sortie_noyau:codes_vers_json/5, mu6).
% MU-7 : sortie_noyau:garder/1 : ne pas garder un code dont l'annexe vaut ecartee
installer_mu7 :-
    wrap_predicate(sortie_noyau:garder(Code), mu7, W, ( Code = code(_, _, _, annexe(_, ecartee)) -> fail ; call(W) )).
retirer_mu7 :- unwrap_predicate(sortie_noyau:garder/1, mu7).
% MU-8 : sortie_noyau:un_code_1_1/8 : exploitable: false quand necessaire vaut false
installer_mu8 :-
    wrap_predicate(sortie_noyau:un_code_1_1(_Lg, _Rg, _DC, _K, _Kv, _U, _Code, J), mu8, W,
                   ( copy_term(J-W, J2-W2), call(W2),
                     (   necessaire_faux(J2)
                     ->  mutation_exploitable(J2, J)
                     ;   J = J2 ) )).
mutation_exploitable(J2, J) :- J = J2.put(exploitabilite, _{exploitable: false, raison: "necessaire non satisfaite"}).
retirer_mu8 :- unwrap_predicate(sortie_noyau:un_code_1_1/8, mu8).
% MU-9 : oedipamaas:usages_du_document/4 : ne pas écrire les codes dont satisfaction.necessaire vaut false
installer_mu9 :-
    wrap_predicate(oedipamaas:usages_du_document(_Doc, _Codes, Ecrits, _Filtres), mu9, W,
                   ( copy_term(Ecrits-W, Ecrits2-W2), call(W2),
                     exclude(necessaire_faux, Ecrits2, Ecrits) )).
retirer_mu9 :- unwrap_predicate(oedipamaas:usages_du_document/4, mu9).
% MU-10 : codage:code_derive/10 (sous_derivations) : ne pas reprendre en dérivation une notation dont la Necessaire du graphe d'origine est ecartee
installer_mu10 :-
    wrap_predicate(codage:code_derive(_K, _L, _G0, _Gd, _Ds, _Ob, R1, _Rd, N, _C), mu10, W,
                   ( memberchk(code(N, _, _, annexe(_, ecartee)), R1) -> fail ; call(W) )).
retirer_mu10 :- unwrap_predicate(codage:code_derive/10, mu10).

avec_mutant(Id, Goal) :-
    mutant(Id, Installer, Retrait),
    setup_call_cleanup(call(Installer), once(Goal), call(Retrait)).


:- begin_tests(mutants_simules, [setup(sauver_index), cleanup(retablir_index)]).

% la référence : l'oracle réussit sur le moteur non muté (tous les contrôles tiennent)
test(oracle_sur_le_moteur_non_mute) :- tues_par(Tues), assertion(Tues == []).

% chaque mutant doit être tué par au moins un contrôle (échec, violation ou exception) ; enveloppe retirée, les contrôles qui l'ont tué tiennent
tuer(Id) :-
    avec_mutant(Id, tues_par(Tues)),
    findall(C, member(C-_, Tues), Cs), ecrire_la_ligne(Id, Tues),
    (   Cs == [] -> format(user_error, "MUTANT SURVIVANT ~w : aucun contrôle ne le voit~n", [Id]), fail ; true ),
    forall(member(C, Cs), ( joue_controle(C, R), ( R == tient -> true ; format(user_error, "contrôle ~w : ~q après le retrait de ~w~n", [C, R, Id]), fail ) )).

test(mu1_statut_suffisante_ecartee_si_qn_ecartee) :- tuer(mu1).
test(mu2_le_code_disparait_si_qn_ecartee) :- tuer(mu2).
test(mu3_codes_retires_si_qn_non_satisfaite) :- tuer(mu3).
test(mu4_statut_ecarte_si_qn_ecartee) :- tuer(mu4).
test(mu5_indexe_ne_garde_que_les_cles_de_qn) :- tuer(mu5).
test(mu5b_variante_indulgente) :- tuer(mu5b).
test(mu6_ecartes_recoit_les_qn_ecartees) :- tuer(mu6).
test(mu7_garder_exclut_les_codes_dont_qn_est_ecartee) :- tuer(mu7).
test(mu8_exploitable_faux_si_necessaire_faux) :- tuer(mu8).
test(mu9_usages_du_document_omet_les_necessaire_faux) :- tuer(mu9).
test(mu10_derivations_exclut_les_qn_ecartees) :- tuer(mu10).

% l'enveloppe est retirée après chaque mutant (aucun état laissé derrière les tests)
test(les_enveloppes_sont_retirees) :-
    forall(member(Id-PI-Nom, [mu1-(codage:code/5)-mu1, mu3-(codage:codes/6)-mu3, mu5-(codage:candidates/5)-mu5, mu7-(sortie_noyau:garder/1)-mu7,
                              mu9-(oedipamaas:usages_du_document/4)-mu9, mu10-(codage:code_derive/10)-mu10]),
           ( PI = M:N/A, functor(H, N, A), assertion(\+ current_predicate_wrapper(M:H, Nom, _, _)), atom(Id) )).

:- end_tests(mutants_simules).

% le tableau (mutant → contrôles qui le tuent), une ligne par mutant, sur la sortie d'erreur (violation, ou exception : jamais un saut)
ecrire_la_ligne(Id, Tues) :-
    findall(C/Genre, ( member(C-R, Tues), genre_de_kill(R, Genre) ), Cs),
    format(user_error, "MU-in ~w tué par : ~w~n", [Id, Cs]).
genre_de_kill(viole(_), violation).
genre_de_kill(exception(_), exception).
genre_de_kill(echec, echec).
