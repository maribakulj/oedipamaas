/*  F-27 : le découplage de la condition nécessaire Q_n et de la complétude décisionnelle ; protocole de sortie 1.3.

    SPÉCIFICATION : /home/user/donnees/etudes/f27/SPEC_F27.md (décision de la propriétaire du 15/12, F-27, option 2), notée
    « SPEC » ci-dessous : § 2 (les trois notions), § 3 (le moteur : annexe, ordre des calculs, dérivations), § 4 (la sortie 1.3 et
    l'équivalence avec la vue 1.2), § 5 (les invariants I-F27-1 à I-F27-7). Les valeurs attendues viennent de ce texte, jamais du code
    testé ni de ses sorties. Ce que le fichier lit du code : les noms, les signatures et les formats (codage:coder/5,
    sortie_noyau:codes_vers_json/5, protocole:valider_sortie/2, oedipamaas:remettre_couts/0 et installer_verdicts/0).

    Aucune base, aucune donnée : un index de requêtes compilées écrit ici, le K de test (connaissances_essai), des graphes écrits à la
    main ; des cas tirés (graine fixée, ou OEDIPAMAAS_GRAINE_F27 ; nombre de cas : OEDIPAMAAS_CAS_F27, 60 par défaut).

    COMMENT UN CALCUL EST INTERROMPU, DE FAÇON DÉTERMINISTE.
      - Le BUDGET (option budget(N), par requête) : sur le graphe g10 (un lion, cinq hommes), le budget 10 laisse finir une requête
        « un lion » (un appui) et « un homme » ne finit pas (cinq solutions) : Q_s complète et Q_n interrompue (avec une conclusion
        positive : resultat(etablie, _, incomplet)). La conjonction lourde `dur` (trois hommes distincts) ne finit pas : Q_n
        interrompue sans conclusion. Ces propriétés viennent du NOYAU (satisfaction:satisfaire/5, inchangé par F-27) : chaque test
        qui s'en sert les contrôle d'abord (une erreur du test, jamais une réussite, si le réglage est faux).
      - L'ÉCHÉANCE PASSÉE (option echeance(T)) : toute requête rend resultat(incomplet, [temps_depasse], incomplet).
      - L'ÉCHÉANCE SIMULÉE (I-F27-7) : une enveloppe de satisfaction:certifiable/5, comme tests/plunit/test_commande_04.pl, met
        l'échéance du document dans le passé juste après la première solution sous hypothèses d'une requête ; comme seule Q_n a
        une solution sous hypothèses dans ce cas, l'échéance tombe PENDANT LE LOT DES NÉCESSAIRES.

    LES TROIS NIVEAUX.
      codage_annexe          SPEC § 3.1, § 3.2 (échéance), § 3.3 (dérivations) : annexe(Complet, Necessaire) de codage:coder/5
      sortie_1_3_codes       SPEC § 2, § 4 : les champs 1.3 de chaque code (complet, complet_diagnostic, satisfaction.necessaire,
                             necessaire_etat, raisons, exploitabilité) ; I-F27-1, I-F27-3, I-F27-4
      document_1_3           SPEC § 4 : le document (complet décisionnel, sans_suffisante, ecartes) ; la traduction validée par protocole.pl
      ordre_des_calculs      I-F27-7
      vue_1_2                I-F27-2 et I-F27-5 : la sortie de main (bdfba75, lue par git) comme référence de la vue 1.2 déduite
      inv_nec                I-F27-6 : tests métamorphiques (fixes et tirés)
      protocole_1_3          SPEC § 4 : le schéma 1.3 (champs exigés, liste fermée) ; la non-régression 1.0, 1.1 et 1.2

    Un test qui échoue contre le moteur est un résultat : il ne s'ajuste pas.  */
:- use_module(inv_nec_relations, [graphe_cas/2, ligne/6, installer_index/1, sauver_index/0, retablir_index/0,
                                  k_de_test_fixe/1, k_de_test_cloture_attestee/1, k_de_test_generatif/1]).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module(familles_d_essai, []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(random)).
:- use_module(library(sha)).
:- use_module(library(process)).
:- use_module(library(json)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- set_test_options([output(on_failure)]).
:- consult(generateur_noyau).               % graphe_aleatoire/1, requete_aleatoire/1, un_de/2, peut_etre/1
:- dynamic requetes_index:requete_compilee/8.
:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).

% ================================================================================================================================
% Les outils
% ================================================================================================================================

% le K de test, une famille justifiée le temps d'un but (un code établi n'est établi que si sa famille l'est : codage.pl, I3)
:- meta_predicate avec_fj(0).
avec_fj(Goal) :-
    setup_call_cleanup(familles_d_essai:approuver_les_requetes, once(Goal), retractall(codage:familles_justifiees(_))).

% un champ d'un dict, par un chemin ; échoue si le champ est absent (jamais de valeur par défaut)
val(D, [], D) :- !.
val(D, [K|Ks], V) :- is_dict(D), get_dict(K, D, X), val(X, Ks, V).

% le code JSON d'une notation
jcode(Js, N, J) :- atom_string(N, S), member(J, Js), get_dict(notation, J, S), !.

% le résultat de codage:coder/5 : mode exhaustif (Q_n n'amène aucune notation à l'examen), graphe tel quel
executer(Ls, G, K, Opts, R) :- executer(Ls, essai, G, K, Opts, R).
executer(Ls, Lg, G, K, Opts, R) :-
    installer_index(Ls),
    coder(Lg, G, exhaustif, [k(K), normaliser(non)|Opts], R).

code_de(R, N, S, D, A) :- memberchk(code(N, S, D, A), R).
annexe_de(R, N, A) :- memberchk(code(N, _, _, A), R).
% REQUALIFICATION Q-A4 (a), 19/12 (arbitrage de la propriétaire : « toute conclusion dépendant d'une clôture postulée doit rester accessible, mais être
% inexploitable ») : le K de test (k_de_test_fixe : adaptateur historique, exhaustivite(convention_d30)) déclare ses clôtures par le postulat
% `convention:d30_inventaire_clos` ; ses codes établis ont donc `exploitable: false`, raison « clôture postulée » (R4-1, R4-2 : avant « code
% incomplet » et « document incomplet »). L'intention de F-27 est gardée : l'interruption de la nécessaire ne rend pas le code inexploitable. Elle
% se vérifie par (1) la raison, qui n'est ni « code incomplet » ni « document incomplet », (2) `complet` inchangé, (3) l'exploitabilité calculée SANS
% la clôture postulée (sortie_noyau:exploitabilite/9, qui délègue sans clôture ni masquage) : `true`.
exploitabilite_sans_cloture(J, DocCo, Expl) :-
    val(J, [satisfaction, statut], StS), atom_string(St, StS), val(J, [compilation, statut], CsS), atom_string(CompSt, CsS),
    val(J, [hypotheses], Hs), val(J, [complet], CC), val(J, [qualification, famille_justifiee], FJ), val(J, [compilation, raisons], CRs),
    sortie_noyau:exploitabilite(St, Hs, CompSt, CC, DocCo, "normal", FJ, CRs, Expl).
% l'attendu requalifié d'un code établi dont l'inexploitabilité vient de la seule clôture postulée
attend_cloture_postulee_seule(Nt, J, DocCo) :-
    val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Rs),
    assertion(Nt-Ex == Nt-false), assertion(Nt-Rs == Nt-"clôture postulée"),
    assertion(Rs \== "code incomplet"), assertion(Rs \== "document incomplet"),
    exploitabilite_sans_cloture(J, DocCo, E0), get_dict(exploitable, E0, V0), assertion(Nt-V0 == Nt-true).

% les attendus, avec un message court (les listes de codes portent des preuves : on n'en imprime pas)
attend_annexe(R, N, Att) :- ( annexe_de(R, N, A) -> true ; A = aucun_code ), assertion(N-A == N-Att).
attend_code(R, N, S, D, Att) :-
    (   code_de(R, N, S0, D0, A0) -> true ; S0 = aucun_code, D0 = [], A0 = aucun_code ),
    ( var(S) -> S1 = S0 ; S1 = S ),
    assertion(N-S0-A0 == N-S1-Att),
    (   nonvar(D) -> assertion(N-D0 == N-D) ; true ).

% les verdicts du vérificateur, notés comme le fait la commande : chaque preuve d'un code qui en porte est acceptée par codage
verdicts_de(R, Vs) :-
    findall(H-"accepte", ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]),
                           member(P, Det), P = preuve(_, _, _, _, _, _), variant_sha1(P, H) ), Vs).

% la sortie du protocole : sortie(Js, Ecartes, SansSuffisante, Complet) ; la 1.3 peut ajouter des arguments, que ce fichier ignore
% (SPEC § 4 ne fixe pas l'interface Prolog du document : voir RAPPORT, ambiguïté A1)
traduire(K, Usage, R, Vs, Res) :- traduire_lg(essai, K, Usage, R, Vs, Res).
traduire_lg(Lg, K, Usage, R, Vs, Res) :-
    sortie_noyau:kctx_de(K, Usage, KC),
    sortie_noyau:codes_vers_json(Lg, reglage(10, 30000, [], Vs), R, KC, Res).
traduire(K, R, Res) :- verdicts_de(R, Vs), traduire(K, "normal", R, Vs, Res).
traduire(Lg, K, R, Res) :- verdicts_de(R, Vs), traduire_lg(Lg, K, "normal", R, Vs, Res).
champs(Res, Js, Ec, SS, Co) :- Res =.. [sortie, Js, Ec, SS, Co|_].

% le même résultat, dont l'annexe d'un code est remplacée (les codes de statut sans preuve ou avec preuves : le détail est gardé)
avec_annexe([], _, _, []).
avec_annexe([code(M, S, D, A0)|R0], N, A, [code(M, S, D, A1)|R]) :- ( M == N -> A1 = A ; A1 = A0 ), avec_annexe(R0, N, A, R).
avec_statut([], _, _, []).
avec_statut([code(M, S, D, A)|R0], N, S1, [code(M, S2, D, A)|R]) :- ( M == N -> S2 = S1 ; S2 = S ), avec_statut(R0, N, S1, R).

% ce que dit le noyau (satisfaction.pl, inchangé par F-27) d'une requête : la référence des interruptions provoquées par le budget
noyau(K, G, F, Budget, S, Complet) :-
    satisfaction:satisfaire(K, G, requete(r, F), [langue_requete(essai), budget(Budget)], resultat(S, _, Complet)).

% SPEC § 3.1 : l'annexe d'une nécessaire d'après le résultat du noyau : le statut, ou interrompue(statut) si le calcul est incomplet
annexe_attendue(S, complet, S) :- !.
annexe_attendue(S, incomplet, interrompue(S)).

% complétude diagnostique du document (SPEC § 4) : aucun code, sans_suffisante compris, n'a sa Q_n interrompue
cd_document(R) :- \+ member(code(_, _, _, annexe(_, interrompue(_))), R).
nb_interrompues(R, N) :- aggregate_all(count, member(code(_, _, _, annexe(_, interrompue(_))), R), N).
% complétude décisionnelle du document (SPEC § 2) pour des codes sans vérification en défaut : Cs complète pour tous
cs_document(R) :- forall(member(code(_, _, _, annexe(C, _)), R), C == complet).

% ================================================================================================================================
% Les cas : le graphe g10 (un lion, cinq hommes), l'index du document « DOC10 » et ses codes
% ================================================================================================================================

g10(G) :- graphe_cas([entite(e0, lion, p_0), entite(e1, homme, p_1), entite(e2, homme, p_2), entite(e3, homme, p_3),
                      entite(e4, homme, p_4), entite(e5, homme, p_5)], G).
lion(type(v(x), lion)).
homme(type(v(x), homme)).
tigre(type(v(x), tigre)).
felin(type(v(x), felin)).
% trois hommes distincts : une énumération que le budget 10 interrompt, sans conclusion (cinq hommes : elle finit, sans solution
% trouvée certaine, avec le budget par défaut ; le noyau le dit : contrôlé par les tests qui s'en servent)
dur(et([type(v(x1), homme), type(v(x2), homme), type(v(x3), homme), distincts(v(x1), v(x2)), distincts(v(x2), v(x3)),
        distincts(v(x1), v(x3))])).

budget_10(10).

% DOC10 : Q_s (colonne 2), Q_n (colonne 3), à budget 10 sur g10 ; ce que le NOYAU dit de chacune est contrôlé par precondition_doc10/0
%   A  lion     aucune    Cs complète ; pas de Q_n
%   B  lion     homme     Cs complète ; Cn interrompue, avec une conclusion positive (etablie)
%   C  lion     dur       Cs complète ; Cn interrompue, sans conclusion (incomplet)
%   D  tigre    homme     Q_s inconnue (complète) ; Cn interrompue (etablie) : un code sans_suffisante dont seule la Q_n est interrompue
%   F  tigre    dur       Q_s inconnue ; Cn interrompue (incomplet) : sans_suffisante
%   G  dur      aucune    Cs interrompue ; pas de Q_n
%   H  dur      dur       Cs interrompue ; Cn interrompue (incomplet)
%   I  dur      homme     Cs interrompue ; Cn interrompue (etablie)
%   J  lion     tigre     Cs complète ; Cn complète, inconnue
%   K  lion     felin     Cs complète ; Cn complète, etablie
lignes_doc10(Ls) :-
    lion(Li), homme(Ho), tigre(Ti), felin(Fe), dur(Du),
    ligne('A', essai, Li, aucune, compilee, LA), ligne('B', essai, Li, Ho, compilee, LB), ligne('C', essai, Li, Du, compilee, LC),
    ligne('D', essai, Ti, Ho, compilee, LD), ligne('F', essai, Ti, Du, compilee, LF), ligne('G', essai, Du, aucune, compilee, LG),
    ligne('H', essai, Du, Du, compilee, LH), ligne('I', essai, Du, Ho, compilee, LI), ligne('J', essai, Li, Ti, compilee, LJ),
    ligne('K', essai, Li, Fe, compilee, LK),
    Ls = [LA, LB, LC, LD, LF, LG, LH, LI, LJ, LK].
% les notations dont Q_s est complète (tous sauf G, H, I)
codes_cs_complete(['A', 'B', 'C', 'D', 'F', 'J', 'K']).
% DOC10 sans les codes dont Cs est interrompue : le document dont SEULES des Q_n sont interrompues
lignes_doc10_q_n_seules(Ls) :- lignes_doc10(Ls0), exclude([rc(N, _, _, _, _, _, _, _)]>>memberchk(N, ['G', 'H', 'I']), Ls0, Ls).

executer_doc10(Ls, Opts, K, G, R) :- g10(G), k_de_test_fixe(K), executer(Ls, G, K, Opts, R).

% le noyau, seul juge ici de ce que le budget interrompt : une erreur du test si le réglage ne fait pas ce qu'on en attend
precondition_doc10 :-
    g10(G), k_de_test_fixe(K), budget_10(B), lion(Li), homme(Ho), tigre(Ti), dur(Du),
    forall(member(F, [Li, Ti]),
           ( noyau(K, G, F, B, _, C), ( C == complet -> true ; throw(error(f27_budget_mal_regle(F, C), _)) ) )),
    noyau(K, G, Ho, B, SHo, CHo),
    noyau(K, G, Du, B, SDu, CDu),
    (   CHo == incomplet, SHo == etablie, CDu == incomplet, SDu == incomplet -> true
    ;   throw(error(f27_budget_mal_regle(Ho, SHo, CHo, Du, SDu, CDu), _))
    ).

% ================================================================================================================================
% Niveau 1 : l'annexe de codage:coder/5 (SPEC § 3.1)
% ================================================================================================================================

:- begin_tests(codage_annexe, [setup(sauver_index), cleanup(retablir_index)]).

% SPEC § 3.1 : Complet = complétude décisionnelle (Cs seule) ; Necessaire = interrompue(S) quand Cn est incomplet, S le statut atteint.
% I-F27-3 (côté moteur) : seule Q_n interrompue : annexe(complet, interrompue(S)), le statut est celui de Q_s.
test(seule_qn_interrompue_complet_et_interrompue_s) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, G, R),
    homme(Ho), dur(Du), noyau(K, G, Ho, B, SHo, CHo), noyau(K, G, Du, B, SDu, CDu),
    annexe_attendue(SHo, CHo, ABo), annexe_attendue(SDu, CDu, ADu),
    assertion(ABo == interrompue(etablie)), assertion(ADu == interrompue(incomplet)),
    attend_annexe(R, 'B', annexe(complet, ABo)),
    attend_annexe(R, 'C', annexe(complet, ADu)).
% négatif : sur main, l'annexe disait incomplet pour Cs complète quand Cn était incomplet (couplage) ; ici, la même Q_s sans Q_n
% interrompue (A, J, K : Cn complète ou absente) est complète : le contrôle témoin
test(qn_complete_ou_absente_complet_et_statut_du_noyau) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], _, _, R),
    attend_annexe(R, 'A', annexe(complet, aucune)),
    attend_annexe(R, 'J', annexe(complet, inconnue)),
    attend_annexe(R, 'K', annexe(complet, etablie)).
% SPEC § 3.1 : « un code est donné si la suffisante ou la nécessaire n'est pas inconnue ; interrompue(_) n'est ni aucune ni inconnue » :
% D et F (Q_s inconnue, Cn interrompue) sont donnés, sans_suffisante, avec leur Q_n interrompue (SPEC § 2, dernier paragraphe)
test(sans_suffisante_dont_seule_la_qn_est_interrompue_est_donne) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], _, _, R),
    attend_code(R, 'D', sans_suffisante, [], annexe(complet, interrompue(etablie))),
    attend_code(R, 'F', sans_suffisante, [], annexe(complet, interrompue(incomplet))).
% cas limite de la règle d'émission : Q_s inconnue et Q_n absente ou inconnue : aucun code ; seul `interrompue` en donne un
test(sans_suffisante_sans_qn_interrompue_n_est_pas_donne) :-
    precondition_doc10, budget_10(B), tigre(Ti),
    ligne('T1', essai, Ti, aucune, compilee, L1), ligne('T2', essai, Ti, Ti, compilee, L2), Ls = [L1, L2],
    executer_doc10(Ls, [budget(B)], _, _, R), assertion(R == []).
% SPEC § 3.1 : Complet décisionnel aussi quand Cs est interrompue ; la nécessaire se dit d'après son propre calcul (règle « un code
% incomplet ne dit pas sa nécessaire » retirée en 1.3, SPEC § 4)
test(cs_interrompue_complet_incomplet_et_necessaire_de_son_propre_calcul) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], _, _, R),
    attend_code(R, 'G', incomplet, _, annexe(incomplet, aucune)),
    attend_code(R, 'H', incomplet, _, annexe(incomplet, interrompue(incomplet))),
    attend_code(R, 'I', incomplet, _, annexe(incomplet, interrompue(etablie))).
% I-F27-3 : le statut et les preuves d'un code ne dépendent pas de l'interruption de sa Q_n : mêmes statut et détail que sans Q_n
test(statut_et_preuves_ne_dependent_pas_de_la_qn_interrompue) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, G, R), lion(Li),
    forall(member(N, ['B', 'C']),
           ( ligne(N, essai, Li, aucune, compilee, L0), executer([L0], G, K, [budget(B)], R0),
             code_de(R0, N, S0, D0, _), code_de(R, N, S, D, _),
             assertion(S == S0), assertion(D =@= D0) )).
% un calcul complet (budget par défaut) : aucune interruption ; les annexes sont celles de main (non-régression, I-F27-2)
test(calcul_complet_aucune_annexe_interrompue) :-
    lignes_doc10(Ls), executer_doc10(Ls, [], _, _, R),
    assertion(\+ member(code(_, _, _, annexe(_, interrompue(_))), R)),
    assertion(cs_document(R)),
    attend_code(R, 'C', _, _, annexe(complet, inconnue)),
    attend_code(R, 'B', _, _, annexe(complet, etablie)),
    attend_code(R, 'D', sans_suffisante, [], annexe(complet, etablie)).
% la nécessaire mal formée n'est pas calculée : mal_formee, jamais interrompue (SPEC § 2 : « non calculée, ce qui n'est pas une
% interruption ») ; un code avec Q_s établie et Q_n mal formée est donné
test(qn_mal_formee_n_est_pas_une_interruption) :-
    g10(G), k_de_test_fixe(K), lion(Li),
    ligne('M', essai, Li, ou([type(v(x), lion)]), compilee, LM),
    executer([LM], G, K, [], R), attend_code(R, 'M', _, _, annexe(complet, mal_formee)).
% SPEC § 3.2 : le lot des nécessaires reçoit la même échéance : échéance passée, toute requête (Q_s et Q_n) rend temps_depasse :
% Cs interrompue ET Cn interrompue(incomplet) ; aucun temps supplémentaire n'est accordé au diagnostic
test(echeance_passee_interrompt_aussi_le_lot_des_necessaires) :-
    lignes_doc10_q_n_seules(Ls), get_time(T), Passee is T - 1.0, executer_doc10(Ls, [echeance(Passee)], _, _, R),
    attend_code(R, 'A', incomplet, [temps_depasse], annexe(incomplet, aucune)),
    attend_code(R, 'B', incomplet, [temps_depasse], annexe(incomplet, interrompue(incomplet))),
    attend_code(R, 'J', incomplet, [temps_depasse], annexe(incomplet, interrompue(incomplet))),
    attend_code(R, 'D', incomplet, [temps_depasse], annexe(incomplet, interrompue(incomplet))).
% SPEC § 3.3 : les dérivations : Complet est celui de la suffisante sur le graphe augmenté ; la nécessaire (graphe d'origine) suit § 3.1
test(derivations_complet_de_la_suffisante_et_necessaire_interrompue) :-
    graphe_cas([entite(e1, arche, p_1), evenement(v1, flotter, p_2), role(v1, theme, e1), entite(e2, homme, p_3), entite(e3, homme, p_4),
                entite(e4, homme, p_5), entite(e5, homme, p_6), entite(e6, homme, p_7)], G),
    k_de_test_fixe(K), homme(Ho),
    Fs = et([type(v(x), arche), evenement(v(e), flotter), role(v(e), agent, v(x))]),
    ligne('H', essai, Fs, Ho, compilee, LH), ligne('H2', essai, Fs, aucune, compilee, LH2),
    executer([LH, LH2], G, K, [derivations(oui), budget(10)], R),
    code_de(R, 'H2', S2, _, A2), code_de(R, 'H', S, _, A),
    % précondition (le noyau) : la dérivation seule finit à ce budget ; « homme » (cinq solutions) ne finit pas
    assertion(( S2 == conditionnel_par_derivation, A2 == annexe(complet, aucune) )),
    noyau(K, G, Ho, 10, SHo, CHo), assertion(( SHo == etablie, CHo == incomplet )),
    assertion(S == conditionnel_par_derivation),
    assertion(A == annexe(complet, interrompue(etablie))).
test(derivations_calcul_complet_necessaire_etablie) :-        % contrôle témoin : le budget par défaut, tout est complet
    graphe_cas([entite(e1, arche, p_1), evenement(v1, flotter, p_2), role(v1, theme, e1), entite(e2, homme, p_3), entite(e3, homme, p_4)], G),
    k_de_test_fixe(K), homme(Ho),
    Fs = et([type(v(x), arche), evenement(v(e), flotter), role(v(e), agent, v(x))]),
    ligne('H', essai, Fs, Ho, compilee, LH),
    executer([LH], G, K, [derivations(oui)], R), attend_code(R, 'H', conditionnel_par_derivation, _, annexe(complet, etablie)).

:- end_tests(codage_annexe).

% ================================================================================================================================
% Niveau 2 : les champs 1.3 de chaque code (SPEC § 2, § 4)
% ================================================================================================================================

% SPEC § 4, par code : necessaire (true | false | null), necessaire_etat, complet_diagnostic, d'après le statut de la nécessaire
%   true  : etablie, etablie_sous_hypotheses, même interrompue après la conclusion ; false : non établie au terme d'un calcul COMPLET ;
%   null  : aucune, interrompue(incomplet), mal_formee.  necessaire_etat : absente | calculee | interrompue | mal_formee.
nec_attendue(aucune,                        null,  "absente",    true).
nec_attendue(etablie,                       true,  "calculee",   true).
nec_attendue(etablie_sous_hypotheses,       true,  "calculee",   true).
nec_attendue(ecartee,                       false, "calculee",   true).
nec_attendue(contradictoire,                false, "calculee",   true).
nec_attendue(non_certifiee,                 false, "calculee",   true).
nec_attendue(inconnue,                      false, "calculee",   true).
nec_attendue(mal_formee,                    null,  "mal_formee", true).
nec_attendue(interrompue(incomplet),        null,  "interrompue", false).
nec_attendue(interrompue(etablie),          true,  "interrompue", false).
nec_attendue(interrompue(etablie_sous_hypotheses), true, "interrompue", false).

% les codes du document DOC10 (budget 10), traduits avec une famille justifiée (un code établi est alors exploitable)
traduire_doc10(Ls, Res) :-
    budget_10(B), executer_doc10(Ls, [budget(B)], K, _, R), traduire(K, R, Res).

% le code JSON d'un code unique de R dont l'annexe est remplacée : la traduction d'un document d'un seul code
traduire_un_code(N, A, J, Res) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R0),
    memberchk(code(N, S, D, _), R0), traduire(K, [code(N, S, D, A)], Res), champs(Res, Js, _, _, _), jcode(Js, N, J).

traduire_doc10_q_n_seules(K, R, Res) :-
    precondition_doc10, budget_10(B), lignes_doc10_q_n_seules(Ls), executer_doc10(Ls, [budget(B)], K, _, R), traduire(K, R, Res).

:- begin_tests(sortie_1_3_codes, [setup(sauver_index), cleanup(retablir_index)]).

% SPEC § 4 (necessaire, necessaire_etat) et I-F27-4 : la table, pour chaque statut de nécessaire, un code complet (A, établi)
test(necessaire_et_etat_d_un_code_complet, [forall(nec_attendue(Ne, Nec, Etat, Cd))]) :-
    avec_fj(( traduire_un_code('A', annexe(complet, Ne), J, _),
              val(J, [satisfaction, necessaire], V1), val(J, [satisfaction, necessaire_etat], V2),
              val(J, [complet_diagnostic], V3), val(J, [complet], V4),
              assertion(Ne-V1 == Ne-Nec), assertion(Ne-V2 == Ne-Etat), assertion(Ne-V3 == Ne-Cd), assertion(Ne-V4 == Ne-true) )).
% SPEC § 4 : « la règle « un code incomplet ne dit pas sa nécessaire » est retirée en 1.3 » : un code dont Cs est incomplète (G, statut
% incomplet, Complet = incomplet) dit sa nécessaire d'après son propre calcul
test(necessaire_et_etat_d_un_code_incomplet, [forall(nec_attendue(Ne, Nec, Etat, Cd))]) :-
    traduire_un_code('G', annexe(incomplet, Ne), J, _),
    val(J, [satisfaction, statut], St), val(J, [satisfaction, necessaire], V1), val(J, [satisfaction, necessaire_etat], V2),
    val(J, [complet_diagnostic], V3), val(J, [complet], V4),
    assertion(Ne-St == Ne-"incomplet"), assertion(Ne-V1 == Ne-Nec), assertion(Ne-V2 == Ne-Etat), assertion(Ne-V3 == Ne-Cd),
    assertion(Ne-V4 == Ne-false).
% I-F27-4 (cas limite) : necessaire_etat = "absente" <=> Q_n = aucune ; "interrompue" <=> Cn incomplet ; jamais necessaire: false avec
% necessaire_etat: "interrompue" ; sur toutes les valeurs, les deux valeurs de Complet
test(i_f27_4_equivalences_de_necessaire_etat) :-
    forall(( member(N-Co, ['A'-complet, 'G'-incomplet]), nec_attendue(Ne, _, _, _) ),
           (   avec_fj(( traduire_un_code(N, annexe(Co, Ne), J, _),
                         val(J, [satisfaction, necessaire], Nec), val(J, [satisfaction, necessaire_etat], Etat),
                         ( Ne == aucune -> assertion(Etat == "absente") ; assertion(Etat \== "absente") ),
                         ( Ne = interrompue(_) -> assertion(Etat == "interrompue") ; assertion(Etat \== "interrompue") ),
                         ( Etat == "interrompue" -> assertion(Nec \== false) ; true ) )) )).
% SPEC § 3.1 : jamais interrompue d'un autre statut (D32 : un calcul interrompu ne conclut jamais négativement) : domain_error
test(interrompue_d_un_autre_statut_est_une_erreur, [forall(member(S, [ecartee, contradictoire, non_certifiee, inconnue, aucune, mal_formee, n_importe_quoi, 3]))]) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R0),
    memberchk(code('A', St, D, _), R0),
    % témoin : les trois statuts atteints permis sont acceptés (sinon ce test ne prouverait rien : tout interrompue(_) serait refusé)
    forall(member(Ok, [incomplet, etablie, etablie_sous_hypotheses]), traduire(K, [code('A', St, D, annexe(complet, interrompue(Ok)))], _)),
    R = [code('A', St, D, annexe(complet, interrompue(S)))],
    catch(( traduire(K, R, _), Erreur = aucune ), error(Formal, _), Erreur = Formal),
    assertion(S-Erreur = S-domain_error(_, _)).
% le cas limite : interrompue(interrompue(_)) n'est pas un statut atteint
test(interrompue_de_interrompue_est_une_erreur) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R0),
    memberchk(code('A', St, D, _), R0),
    traduire(K, [code('A', St, D, annexe(complet, interrompue(incomplet)))], _),      % témoin : interrompue(incomplet) est accepté (sinon le test serait vide)
    R = [code('A', St, D, annexe(complet, interrompue(interrompue(incomplet))))],
    catch(( traduire(K, R, _), Erreur = aucune ), error(Formal, _), Erreur = Formal),
    assertion(Erreur = domain_error(_, _)).
% A2 (tranchée par l'orchestrateur) : l'atome nu `incomplet` comme Necessaire de l'annexe (l'ancienne forme 1.2) est refusé en 1.3
test(l_atome_nu_incomplet_en_annexe_est_une_erreur) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R0),
    memberchk(code('A', St, D, _), R0),
    traduire(K, [code('A', St, D, annexe(complet, interrompue(incomplet)))], _),      % témoin : la forme 1.3 est acceptée
    R = [code('A', St, D, annexe(complet, incomplet))],
    catch(( traduire(K, R, _), Erreur = aucune ), error(Formal, _), Erreur = Formal),
    assertion(Erreur = domain_error(_, _)).

% I-F27-3 (côté sortie) : un code dont seule la Q_n est interrompue garde son statut, ses preuves et leurs verdicts ; complet: true,
% complet_diagnostic: false, necessaire_etat: "interrompue" ; sa Q_s est celle du même code sans Q_n
test(i_f27_3_seule_qn_interrompue_complet_vrai_diagnostic_faux) :-
    avec_fj(( traduire_doc10_q_n_seules(K, _R, Res), champs(Res, Js, _, _, _),
              forall(member(N, ['B', 'C']),
                     ( jcode(Js, N, J),
                       val(J, [satisfaction, statut], St), val(J, [complet], Co), val(J, [complet_diagnostic], Cd),
                       val(J, [satisfaction, necessaire_etat], Et), val(J, [satisfaction, preuves], Ps),
                       assertion(N-St == N-"etabli"), assertion(N-Co == N-true), assertion(N-Cd == N-false), assertion(N-Et == N-"interrompue"),
                       assertion(Ps = [_|_]),
                       forall(member(P, Ps), ( val(P, [verificateur], V), val(P, [certification, positive], Cp),
                                               assertion(N-V == N-"accepte"), assertion(N-Cp == N-true) )) )),
              % B dit sa nécessaire d'après son calcul interrompu mais positif ; C ne conclut pas
              jcode(Js, 'B', JB), val(JB, [satisfaction, necessaire], NB), assertion(NB == true),
              jcode(Js, 'C', JC), val(JC, [satisfaction, necessaire], NC), assertion(NC == null),
              % mêmes preuves (termes) que le même code sans Q_n
              forall(member(N, ['B', 'C']),
                     ( ligne(N, essai, type(v(x), lion), aucune, compilee, L0), g10(G), executer([L0], G, K, [budget(10)], R0),
                       traduire(K, R0, Res0), champs(Res0, Js0, _, _, _), jcode(Js0, N, J0), jcode(Js, N, J),
                       val(J0, [satisfaction, preuves], Ps0), val(J, [satisfaction, preuves], Ps1),
                       assertion(N-Ps0 =@= N-Ps1) )),
              true )).

% SPEC § 2 (dernier paragraphe) et § 4 : un code sans_suffisante n'est jamais incomplet au sens décisionnel : le document dont seules des
% Q_n (celles de codes écrits et d'un code sans_suffisante) sont interrompues est COMPLET au sens décisionnel
test(document_dont_seules_des_qn_sont_interrompues_est_complet) :-
    avec_fj(( traduire_doc10_q_n_seules(_, R, Res), champs(Res, Js, Ec, SS, Co),
              assertion(cs_document(R)), assertion(\+ cd_document(R)),
              assertion(Co == true), assertion(Ec == []), assertion(SS == ["D", "F"]),
              % la liste complète des codes écrits : A, B, C, J, K (D et F n'y sont pas : E4)
              findall(N, ( member(J, Js), get_dict(notation, J, N) ), Ns), assertion(Ns == ["A", "B", "C", "J", "K"]) )).
% négatif : le document où une Q_s est interrompue (G, H, I) est incomplet au sens décisionnel
test(document_dont_une_qs_est_interrompue_est_incomplet) :-
    avec_fj(( precondition_doc10, lignes_doc10(Ls), traduire_doc10(Ls, Res), champs(Res, _, _, _, Co), assertion(Co == false) )).
% cas limite : un document dont le seul code est sans_suffisante à Q_n interrompue : aucun code écrit, complet
test(document_d_un_seul_code_sans_suffisante_a_qn_interrompue) :-
    precondition_doc10, lignes_doc10(Ls0), include([rc(N, _, _, _, _, _, _, _)]>>(N == 'D'), Ls0, Ls),
    traduire_doc10(Ls, Res), champs(Res, Js, Ec, SS, Co),
    assertion(Js == []), assertion(Ec == []), assertion(SS == ["D"]), assertion(Co == true).

% I-F27-1 : exploitabilité. Un code établi, complet (au sens décisionnel), sans hypothèse, compilé, d'un K normal, d'un document complet
% au sens décisionnel est exploitable, quelle que soit sa Q_n ou celle d'un autre code, interrompue ou non
test(code_etabli_exploitable_malgre_sa_qn_interrompue, [forall(member(Ne, [interrompue(incomplet), interrompue(etablie), interrompue(etablie_sous_hypotheses)]))]) :-
    avec_fj(( traduire_un_code('A', annexe(complet, Ne), J, Res), champs(Res, _, _, _, Co),
              % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : val(J, [exploitabilite, exploitable], Ex), assertion(Ne-Ex == Ne-true)
              attend_cloture_postulee_seule(Ne, J, Co), val(J, [complet], Cj), assertion(Cj == true), assertion(Co == true) )).
test(code_etabli_exploitable_malgre_la_qn_interrompue_d_un_autre_code) :-
    avec_fj(( traduire_doc10_q_n_seules(_, _, Res), champs(Res, Js, _, _, Co), assertion(Co == true),
              % A (sans Q_n), J et K (Q_n complètes) : exploitables ; B et C (leur propre Q_n interrompue) aussi
              forall(member(N, ['A', 'B', 'C', 'J', 'K']),
                     % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : assertion(N-Ex == N-true)
                     ( jcode(Js, N, J), attend_cloture_postulee_seule(N, J, Co), val(J, [complet], Cj), assertion(N-Cj == N-true) )) )).
% jamais exploitable : la suffisante incomplète (G, H, I : statut incomplet), même si leur Q_n est complète (I : interrompue ; G : aucune)
test(code_dont_la_suffisante_est_incomplete_n_est_jamais_exploitable) :-
    avec_fj(( precondition_doc10, lignes_doc10(Ls), traduire_doc10(Ls, Res), champs(Res, Js, _, _, _),
              forall(member(N, ['G', 'H', 'I']),
                     ( jcode(Js, N, J), val(J, [exploitabilite, exploitable], Ex), assertion(N-Ex == N-false) )) )).
% un code établi dont l'annexe dit Cs incomplète (hors statut incomplet : un établi dont le complet décisionnel est faux, SPEC § 2) :
% jamais exploitable, raison « code incomplet » (inchangée)
test(code_etabli_a_cs_incomplete_n_est_pas_exploitable) :-
    avec_fj(( traduire_un_code('A', annexe(incomplet, aucune), J, _),
              val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Rs), val(J, [complet], Co),
              % REQUALIFIÉ (Q-A4 (a), 19/12) : la raison « clôture postulée » précède « code incomplet » (R4-2). ANCIEN ATTENDU : Rs == "code incomplet".
              % L'intention (un code dont Cs est incomplète n'est pas exploitable, pour la raison « code incomplet ») est gardée sans la clôture.
              assertion(Ex == false), assertion(Rs == "clôture postulée"), assertion(Co == false),
              exploitabilite_sans_cloture(J, true, E0), get_dict(exploitable, E0, V0), get_dict(raison, E0, R0),
              assertion(V0 == false), assertion(R0 == "code incomplet") )).
% un document décisionnellement incomplet : aucun code n'est exploitable ; la raison reste « document incomplet »
test(document_incomplet_au_sens_decisionnel_aucun_code_exploitable) :-
    avec_fj(( precondition_doc10, lignes_doc10(Ls), traduire_doc10(Ls, Res), champs(Res, Js, _, _, Co), assertion(Co == false),
              forall(member(N, ['A', 'B', 'J', 'K']),
                     ( jcode(Js, N, J), val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Rs),
                       % REQUALIFIÉ (Q-A4 (a), 19/12) : « clôture postulée » précède « document incomplet » (R4-2). ANCIEN ATTENDU : N-Rs == N-"document incomplet"
                       assertion(N-Ex == N-false), assertion(N-Rs == N-"clôture postulée"),
                       exploitabilite_sans_cloture(J, false, E0), get_dict(exploitable, E0, V0), get_dict(raison, E0, R0),
                       assertion(N-V0 == N-false), assertion(N-R0 == N-"document incomplet") )) )).
% les autres raisons existantes : jamais exploitable, la Q_n interrompue n'y change rien : K d'essai, compilation partielle, conditionnel
test(autres_raisons_d_inexploitabilite_gardees_avec_une_qn_interrompue) :-
    avec_fj(( precondition_doc10, budget_10(B), g10(G), k_de_test_fixe(K), lion(Li), dur(Du),
              % une compilation partielle donne le statut « candidat » (codage.pl), dont la raison d'inexploitabilité passe avant la
              % compilation (ordre existant de la commande) ; la Q_n interrompue n'y change rien : même raison que sans interruption
              ligne('Z', essai, Li, Du, partielle, LZ), executer([LZ], G, K, [budget(B)], R),
              assertion(memberchk(code('Z', _, _, annexe(_, interrompue(_))), R)),
              traduire(K, R, Res), champs(Res, Js, _, _, _), jcode(Js, 'Z', JZ),
              val(JZ, [satisfaction, statut], SZ), val(JZ, [compilation, statut], CZ), assertion(SZ == "candidat"), assertion(CZ == "partielle"),
              val(JZ, [exploitabilite, exploitable], E1), val(JZ, [exploitabilite, raison], R1),
              assertion(E1 == false), assertion(string(R1)), assertion(R1 \== "compilation partielle"),
              executer([LZ], G, K, [], Rt), assertion(\+ memberchk(code('Z', _, _, annexe(_, interrompue(_))), Rt)),
              traduire(K, Rt, Rest), champs(Rest, Jst, _, _, _), jcode(Jst, 'Z', JZt),
              val(JZt, [exploitabilite, raison], R1t), assertion(R1 == R1t),
              % K d'essai (usage tests) : jamais exploitable
              ligne('Y', essai, Li, Du, compilee, LY), executer([LY], G, K, [budget(B)], R2),
              verdicts_de(R2, Vs2), traduire(K, "tests", R2, Vs2, Res2), champs(Res2, Js2, _, _, _), jcode(Js2, 'Y', JY),
              val(JY, [exploitabilite, exploitable], E2), assertion(E2 == false),
              % un code établi du même document et de même K normal est exploitable : le témoin
              traduire(K, "normal", R2, Vs2, Res3), champs(Res3, Js3, _, _, _), jcode(Js3, 'Y', JY3),
              % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : E3 == true. Le témoin est inexploitable pour la seule clôture postulée du K de test
              val(JY3, [exploitabilite, exploitable], E3), assertion(E3 == false),
              val(JY3, [exploitabilite, raison], R3), assertion(R3 == "clôture postulée"),
              exploitabilite_sans_cloture(JY3, true, E30), get_dict(exploitable, E30, V30), assertion(V30 == true) )).
% un conditionnel (hypothèse) : jamais exploitable, avec ou sans Q_n interrompue
test(code_conditionnel_n_est_jamais_exploitable_avec_qn_interrompue) :-
    graphe_cas([entite(e6, pomme, p_6)], G), k_de_test_fixe(K), dur(Du),
    ligne('P', essai, type(v(x), fruit), Du, compilee, LP),
    avec_fj(( executer([LP], G, K, [budget(10)], R), traduire(K, R, Res), champs(Res, Js, _, _, _), jcode(Js, 'P', J),
              val(J, [satisfaction, statut], St), val(J, [exploitabilite, exploitable], Ex), val(J, [exploitabilite, raison], Ra),
              assertion(St == "conditionnel"), assertion(Ex == false), assertion(Ra == "conditionnel") )).

% SPEC § 4 (raisons_non_etablissement) : « la raison budget_interrompu d'un code ne vient que de l'interruption décisionnelle. Une Q_n
% interrompue n'ajoute aucune raison de non-établissement »
test(qn_interrompue_n_ajoute_aucune_raison_de_non_etablissement) :-
    avec_fj(( traduire_doc10_q_n_seules(_, _, Res), champs(Res, Js, _, _, _),
              forall(member(N, ['B', 'C']),
                     ( jcode(Js, N, J), val(J, [raisons_non_etablissement], Rs), assertion(N-Rs == N-[]) )) )),
    % un conditionnel, qui a des raisons : aucune n'est budget_interrompu (sa Q_n est interrompue, sa Q_s complète)
    graphe_cas([entite(e6, pomme, p_6)], G), k_de_test_fixe(K), dur(Du), ligne('P', essai, type(v(x), fruit), Du, compilee, LP),
    executer([LP], G, K, [budget(10)], R), traduire(K, R, Res2), champs(Res2, Js2, _, _, _), jcode(Js2, 'P', JP),
    val(JP, [raisons_non_etablissement], RsP), findall(C, ( member(X, RsP), get_dict(code, X, C) ), Cs),
    assertion(\+ memberchk("budget_interrompu", Cs)), assertion(memberchk("hypothese_requise", Cs)).
% négatif : l'interruption décisionnelle (Cs) porte toujours budget_interrompu, une fois
test(cs_interrompue_porte_budget_interrompu_une_fois) :-
    precondition_doc10, lignes_doc10(Ls), traduire_doc10(Ls, Res), champs(Res, Js, _, _, _),
    forall(member(N, ['G', 'H', 'I']),
           ( jcode(Js, N, J), val(J, [raisons_non_etablissement], Rs),
             findall(X, ( member(X, Rs), get_dict(code, X, "budget_interrompu") ), Bs), length(Bs, NB), assertion(N-NB == N-1) )).

% SPEC § 3.1 et § 4, exception : « le code reclassé incomplet parce que sa vérification n'a pas été commencée (reclasser/3) garde sa
% nécessaire telle que calculée » (elle ne dépend pas de la vérification)
test(code_reclasse_par_verification_non_commencee_garde_sa_necessaire, [forall(member(Ne, [etablie, aucune, interrompue(incomplet), inconnue]))]) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R0), memberchk(code('A', _, [P], _), R0),
    variant_sha1(P, H), T = code('A', rejete_par_le_verificateur, [P], annexe(complet, Ne)),
    traduire(K, "normal", [T], [H-"non_verifie"], Res), champs(Res, Js, _, _, Co), jcode(Js, 'A', J),
    nec_attendue(Ne, Nec, Etat, Cd),
    val(J, [satisfaction, statut], St), val(J, [complet], Cp), val(J, [satisfaction, necessaire], V1),
    val(J, [satisfaction, necessaire_etat], V2), val(J, [complet_diagnostic], V3), val(J, [exploitabilite, exploitable], Ex),
    assertion(Ne-St == Ne-"incomplet"), assertion(Ne-Cp == Ne-false), assertion(Co == false), assertion(Ne-Ex == Ne-false),
    assertion(Ne-V1 == Ne-Nec), assertion(Ne-V2 == Ne-Etat), assertion(Ne-V3 == Ne-Cd).
% un code dont la vérification n'a pas été commencée n'est jamais exploitable, même avec une nécessaire établie et un document sinon complet
% (I-F27-1, « la vérification incomplète »)
test(verification_non_commencee_jamais_exploitable_meme_si_le_reste_est_complet) :-
    % les codes sont calculés et traduits sous la MÊME famille justifiée (avec_fj) : depuis F-28 (R4 bis), un code etablissable dont la
    % famille est justifiée doit porter une note renforcee(_), et un calcul hors de avec_fj suivi d'une traduction dedans le contredirait
    avec_fj(( precondition_doc10, budget_10(B), lignes_doc10_q_n_seules(Ls), executer_doc10(Ls, [budget(B)], K, _, R0),
    memberchk(code('K', _, [P], _), R0), variant_sha1(P, H),
    avec_statut(R0, 'K', rejete_par_le_verificateur, R1),
    verdicts_de(R0, Vs0), findall(H0-V0, ( member(H0-V0, Vs0), H0 \== H ), Vs1),
              traduire(K, "normal", R1, [H-"non_verifie"|Vs1], Res), champs(Res, Js, _, _, Co), jcode(Js, 'K', JK),
              val(JK, [exploitabilite, exploitable], Ex), val(JK, [satisfaction, statut], St),
              assertion(St == "incomplet"), assertion(Ex == false), assertion(Co == false),
              % le document est alors incomplet : aucun autre code n'est exploitable (la vérification fait partie du décisionnel)
              jcode(Js, 'A', JA), val(JA, [exploitabilite, exploitable], ExA), assertion(ExA == false) )).

% SPEC § 5, I-F27-1 comme propriété : exploitable <=> (statut etabli, K normal, aucune hypothèse, compilation compilee, code complet ET
% document complet au sens décisionnel). L'oracle est écrit ici d'après SPEC § 2 : la complétude décisionnelle d'un code est celle de
% sa suffisante seule, et le NOYAU en est le juge (satisfaction:satisfaire/5 sur Q_s, avec le budget et l'échéance du calcul) ; ni
% l'annexe de codage ni le `complet` de la sortie ne servent à l'établir.
cs_complete_selon_le_noyau(K, G, Opts, Ls, N) :-
    memberchk(rc(N, _, _, requete(_, F), _, _, _, _), Ls),
    findall(O, ( member(O, Opts), ( O = budget(_) ; O = echeance(_) ) ), Os),
    satisfaction:satisfaire(K, G, requete(N, F), [langue_requete(essai)|Os], resultat(_, _, C)), C == complet.
exploitable_attendu(J, K, G, Opts, Ls, CoDocAttendu) :-
    val(J, [satisfaction, statut], "etabli"), val(J, [hypotheses], []), val(J, [compilation, statut], "compilee"),
    val(J, [notation], NS), atom_string(N, NS), cs_complete_selon_le_noyau(K, G, Opts, Ls, N), CoDocAttendu == true.
test(i_f27_1_exploitable_si_et_seulement_si_les_conditions_existantes_sur_cinq_calculs) :-
    avec_fj(( precondition_doc10, budget_10(B), g10(G), k_de_test_fixe(K), lignes_doc10(Ls),
              get_time(T0), Passee is T0 - 1.0,
              forall(member(Opts-Sel, [[budget(B)]-tous, []-tous, [budget(B)]-q_n_seules, [budget(2)]-tous, [echeance(Passee)]-q_n_seules]),
                     (   ( Sel == tous -> Ls1 = Ls ; lignes_doc10_q_n_seules(Ls1) ),
                         executer(Ls1, G, K, Opts, R), traduire(K, R, Res), champs(Res, Js, _, _, Co),
                         % le document est complet au sens décisionnel si la suffisante de TOUTE ligne est complète pour le noyau
                         ( forall(member(rc(N, _, _, _, _, _, _, _), Ls1), cs_complete_selon_le_noyau(K, G, Opts, Ls1, N)) -> CoAtt = true ; CoAtt = false ),
                         assertion(Opts-Co == Opts-CoAtt),
                         forall(member(J, Js),
                                ( val(J, [exploitabilite, exploitable], Ex),
                                  ( exploitable_attendu(J, K, G, Opts, Ls1, CoAtt) -> Att = true ; Att = false ),
                                  val(J, [notation], N),
                                  % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : assertion(Opts-N-Ex == Opts-N-Att). Les conditions existantes (Att) sont
                                  % l'exploitabilité SANS clôture postulée ; avec la clôture postulée du K de test, aucun code n'est exploitable ; un code qui
                                  % remplit les conditions existantes l'est pour la seule raison « clôture postulée » (intention de I-F27-1 gardée).
                                  assertion(Opts-N-Ex == Opts-N-false),
                                  (   Att == true
                                  ->  val(J, [exploitabilite, raison], Rs), assertion(Opts-N-Rs == Opts-N-"clôture postulée"),
                                      exploitabilite_sans_cloture(J, CoAtt, E0), get_dict(exploitable, E0, V0), assertion(Opts-N-V0 == Opts-N-true)
                                  ;   true ) )) )) )).

:- end_tests(sortie_1_3_codes).

% ================================================================================================================================
% Les documents du protocole 1.3 écrits à la main (indépendants de la traduction) : la base des tests du validateur
% ================================================================================================================================

% un document 1.3 : un code établi exploitable (certifie), un conditionnel (appui_lexical_direct), un conditionnel (exploratoire).
% Ce que la 1.3 ajoute à la 1.2 (SPEC § 4) : par code, complet_diagnostic et satisfaction.necessaire_etat ; par document,
% complet_diagnostic et interruption_diagnostique.
preuve_13(Pos, Hs, Lex, _{referents: _{x: "e_1"}, belnap: "V", derivation: _{positive: true, negative: false},
                          certification: _{positive: Pos, negative: false}, verificateur: "accepte", hypotheses: Hs,
                          terme: "chose_decrite(e_1)", appui_lexical: Lex}).
hyp_13(_{nature: "lecture_sens", contenu: "sens_suppose(o,w,t)"}).
q_13(_{k: "k-04", famille_justifiee: true, connaissances_non_attestees: [], connaissances_contestees: [], postulats: []}).
raisons_t1t2_13([ _{code: "modalite", disponible: false, detail: "non fournie par le noyau"},
                  _{code: "alternative", disponible: false, detail: "non fournie par le noyau"},
                  _{code: "portee", disponible: false, detail: "non fournie par le noyau"},
                  _{code: "ambigu", disponible: false, detail: "non fournie par le noyau"} ]).
usage_13(Cl, Lex, _{classe: Cl, appui_lexical: Lex, raison: "règle", nature: "presentation"}).

code_etabli_13(_{notation: "25F23(LION)", satisfaction: _{statut: "etabli", necessaire: true, necessaire_etat: "calculee", preuves: [P]},
                 compilation: _{statut: "compilee", raisons: []}, qualification: Q, exploitabilite: _{exploitable: true, raison: "établi"},
                 hypotheses: [], complet: true, complet_diagnostic: true, raisons_non_etablissement: [], usage: U}) :-
    preuve_13(true, [], "mot_egal_type", P), q_13(Q), usage_13("certifie", "mot_egal_type", U).
code_conditionnel_13(N, Lex, Cl, _{notation: N, satisfaction: _{statut: "conditionnel", necessaire: null, necessaire_etat: "absente", preuves: [P]},
                                   compilation: _{statut: "compilee", raisons: []}, qualification: Q,
                                   exploitabilite: _{exploitable: false, raison: "conditionnel"}, hypotheses: [H], complet: true,
                                   complet_diagnostic: true, raisons_non_etablissement: [R|T], usage: U}) :-
    hyp_13(H), preuve_13(false, [H], Lex, P), q_13(Q0), Q = Q0.put(famille_justifiee, false), usage_13(Cl, Lex, U),
    R = _{code: "hypothese_requise", disponible: true, detail: _{hypotheses: ["lecture_sens : sens_suppose(o,w,t)"]}},
    raisons_t1t2_13(T).

versions_13(_{moteur: "1.3.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
              reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000,
                          delai_doux: "noyau"},
              k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"}}).
couts_13(_{lecture: 12, compilation: 3, indexation: 4, raisonnement: 50, verification: 7}).

doc_13(Doc) :-
    code_etabli_13(C1), code_conditionnel_13("41A711", "mot_egal_type", "appui_lexical_direct", C2),
    code_conditionnel_13("41A712", "direct", "exploratoire", C3), versions_13(V), couts_13(Cs),
    Doc = _{protocole: "1.3", document: "d1", raisonneur: "noyau-0.4",
            qualification: "noyau 0.4, non qualifié pour la production ; une famille justifiée",
            versions: V, complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
            codes: [C1, C2, C3], ecartes: [], diagnostic: null, couts_ms: Cs, erreur: null}.

% le même document sous la version 1.2 : sans les champs que la 1.3 ajoute
sans_champs_1_3(D0, D) :-
    del_dict(complet_diagnostic, D0, _, D1), del_dict(interruption_diagnostique, D1, _, D2),
    get_dict(codes, D2, Cs0), maplist(sans_champs_1_3_du_code, Cs0, Cs),
    D = D2.put(_{codes: Cs, protocole: "1.2"}).
sans_champs_1_3_du_code(C0, C) :-
    del_dict(complet_diagnostic, C0, _, C1), get_dict(satisfaction, C1, S1), del_dict(necessaire_etat, S1, _, S2),
    C = C1.put(satisfaction, S2).

maj([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; set_nth(K, D0, V, D) ).
maj([K|Ks], V, D0, D) :- get_in(K, D0, X0), maj(Ks, V, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :- get_in(K, D0, X0), sup(Ks, X0, X), ( is_dict(D0) -> put_dict(K, D0, X, D) ; set_nth(K, D0, X, D) ).
get_in(K, D, X) :- ( is_dict(D) -> get_dict(K, D, X) ; nth0(K, D, X) ).
set_nth(I, L0, X, L) :- length(P, I), append(P, [_|S], L0), append(P, [X|S], L).

% la 1.7 ajoute `usage.rang` et le `rang` des preuves (1 ici : ces K ne publient aucun second rang), hors de la forme des versions antérieures
sans_rang_1_7(C0, C) :-
    get_dict(usage, C0, U0), del_dict(rang, U0, R, U), assertion(R == 1),
    get_dict(satisfaction, C0, S0), get_dict(preuves, S0, Ps0), maplist(preuve_sans_rang_1_7, Ps0, Ps),
    C = C0.put(usage, U).put(satisfaction, S0.put(preuves, Ps)).
preuve_sans_rang_1_7(P0, P) :- del_dict(rang, P0, R, P), assertion(R == 1).

valide(D, Es) :- protocole:valider_sortie(D, Es).
% un document tel que la commande le valide : après l'aller-retour JSON (les atomes deviennent des chaînes à l'écriture)
valide_apres_json(D0, Es) :-
    with_output_to(string(S), json_write_dict(current_output, D0, [width(0)])),
    atom_json_dict(S, D, []),
    valide(D, Es).
nomme(Es, A) :- member(erreur(C, _), Es), C == A, !.
nomme_oui(Es, A, R) :- ( nomme(Es, A) -> R = oui ; R = non ).

% le document 1.3 d'une traduction : les champs de document que la 1.3 ajoute sont calculés ICI d'après SPEC § 4 (complet_diagnostic du
% document ; interruption_diagnostique : nul, ou {cause, necessaires_interrompues} avec le nombre de codes, sans_suffisante compris, dont
% la Q_n est interrompue) ; la cause d'un budget épuisé est "budget"
document_de_la_traduction(R, Res, Doc) :-
    champs(Res, Js0, Ec, _, Co), maplist(sans_rang_1_7, Js0, Js), doc_13(D0), nb_interrompues(R, NI),
    ( cd_document(R) -> Cd = true, Idiag = null ; Cd = false, Idiag = _{cause: "budget", necessaires_interrompues: NI} ),
    ( Co == true -> Int = null, Ec1 = Ec ; Int = _{cause: "budget", phase: "satisfaction"}, Ec1 = null ),
    Doc = D0.put(_{codes: Js, complet: Co, interruption: Int, ecartes: Ec1, complet_diagnostic: Cd, interruption_diagnostique: Idiag}).

% le document « DOCC » : un calcul COMPLET (budget par défaut) sur un graphe plus riche : A, B, C, D (sans_suffisante), J, K comme DOC10,
% M (Q_n mal formée), P (un conditionnel), R (Q_s écartée : une entrée de ecartes), S (Q_n écartée)
gc(G) :- graphe_cas([entite(e0, lion, p_0), entite(e1, homme, p_1), entite(e2, homme, p_2), entite(e3, homme, p_3), entite(e4, homme, p_4),
                     entite(e5, homme, p_5), entite(e6, pomme, p_6), entite(e7, homme, p_7), nom(n7, e7, pierre, p_8), neg(n7),
                     entite(e8, lionne, p_9), neg(e8)], G).
lignes_docc(Ls) :-
    lignes_doc10(Ls0), include([rc(N, _, _, _, _, _, _, _)]>>memberchk(N, ['A', 'B', 'C', 'D', 'J', 'K']), Ls0, Ls1),
    lion(Li), homme(Ho),
    ligne('M', essai, Li, ou([type(v(x), lion)]), compilee, LM), ligne('P', essai, type(v(x), fruit), aucune, compilee, LP),
    ligne('R', essai, et([type(v(x), homme), nom(v(x), ['PIERRE'])]), aucune, compilee, LR),
    ligne('S', essai, Li, et([Ho, type(v(y), lionne)]), compilee, LS),
    append(Ls1, [LM, LP, LR, LS], Ls).
executer_docc(Opts, K, R) :- gc(G), k_de_test_fixe(K), lignes_docc(Ls), executer(Ls, G, K, Opts, R).

:- begin_tests(document_1_3, [setup(sauver_index), cleanup(retablir_index)]).

% SPEC § 4 : la traduction d'un calcul complet, de DOC10 et de son document « Q_n seules » est un document 1.3 conforme au validateur
test(calcul_complet_document_1_3_conforme) :-
    avec_fj(( executer_docc([], K, R), traduire(K, R, Res), document_de_la_traduction(R, Res, Doc), valide_apres_json(Doc, Es), assertion(Es == []),
              champs(Res, Js, Ec, SS, Co),
              % précondition du cas : une réfutation, un sans_suffisante, un conditionnel ; complet de bout en bout
              assertion(Ec = [_|_]), assertion(SS == ["D"]), assertion(Co == true), assertion(cd_document(R)),
              forall(member(J, Js), ( val(J, [complet_diagnostic], Cd), val(J, [complet], C), assertion(Cd == true), assertion(C == true) )) )).
test(document_dont_seules_des_qn_sont_interrompues_document_1_3_conforme) :-
    avec_fj(( traduire_doc10_q_n_seules(_, R, Res), document_de_la_traduction(R, Res, Doc), valide_apres_json(Doc, Es), assertion(Es == []),
              get_dict(complet, Doc, DC), get_dict(complet_diagnostic, Doc, DCd), assertion(DC == true), assertion(DCd == false),
              get_dict(interruption, Doc, DI), assertion(DI == null),
              get_dict(interruption_diagnostique, Doc, ID), assertion(is_dict(ID)),
              get_dict(cause, ID, IC), get_dict(necessaires_interrompues, ID, IN), assertion(IC == "budget"), assertion(IN == 4) )).
test(document_dont_la_suffisante_est_interrompue_document_1_3_conforme) :-
    avec_fj(( precondition_doc10, lignes_doc10(Ls), traduire_doc10(Ls, Res), budget_10(B), executer_doc10(Ls, [budget(B)], _, _, R),
              document_de_la_traduction(R, Res, Doc), valide_apres_json(Doc, Es), assertion(Es == []),
              get_dict(complet, Doc, DC), get_dict(ecartes, Doc, DE), assertion(DC == false), assertion(DE == null) )).

% SPEC § 4 : `ecartes` et diagnostic.sans_suffisante ne sont null que si le document est incomplet au sens décisionnel : dans le document
% dont seules des Q_n sont interrompues, la liste des sans_suffisante est complète (un code dont la Q_n est interrompue y figure)
test(sans_suffisante_est_complete_des_que_les_suffisantes_le_sont) :-
    traduire_doc10_q_n_seules(_, R, Res), champs(Res, _, Ec, SS, Co),
    findall(N, ( member(code(N0, sans_suffisante, _, _), R), atom_string(N0, N) ), SS0),
    assertion(Co == true), assertion(is_list(SS)), assertion(is_list(Ec)), assertion(SS == SS0), assertion(SS == ["D", "F"]).

:- end_tests(document_1_3).

% ================================================================================================================================
% I-F27-7 : l'ordre des calculs (SPEC § 3.2) : (1) le lot des suffisantes ; (2) noter_avant_interruption ; (3) les statuts des
% suffisantes, avec la VÉRIFICATION ; (4) le lot des nécessaires ; (5) l'assemblage. « Sous une échéance qui tombe pendant le lot des
% nécessaires, la vérification des suffisantes a été faite (aucune preuve non_verifie pour ce motif). »
%
% Le cas : le graphe porte un lion et une pomme ; V : Q_s « un lion » (établie, sans hypothèse, une preuve à vérifier), Q_n « un fruit »
% (la pomme est un fruit sous hypothèse de sens : une solution sous hypothèses). L'échéance du document est SIMULÉE de façon déterministe,
% comme tests/plunit/test_commande_04.pl : une enveloppe de satisfaction:certifiable/5 (appelé à chaque solution certifiée) met, après
% la première solution SOUS HYPOTHÈSES, l'échéance de la requête et celle de la vérification (verification_limite, lue par la commande :
% oedipamaas:installer_verdicts/0) dans le passé. Aucune Q_s n'a de solution sous hypothèses : l'échéance ne tombe QUE pendant le lot des
% nécessaires. Dans l'ancien ordre (nécessaires avant la vérification), la vérification n'est pas commencée : la preuve est « non_verifie »
% et le code devient incomplet ; dans le nouvel ordre elle a été faite : « accepte ».
% ================================================================================================================================

graphe_ordre(G) :- graphe_cas([entite(e0, lion, p_0), entite(e1, pomme, p_1)], G).
ligne_ordre(L) :- lion(Li), ligne('V', essai, Li, type(v(x), fruit), compilee, L).

% l'échéance simulée : après la première solution sous hypothèses de n'importe quelle requête, ECHÉANCE de la requête et ÉCHÉANCE DE LA
% VÉRIFICATION passées
avec_echeance_simulee_pendant_les_necessaires(Goal) :-
    setup_call_cleanup(
        wrap_predicate(satisfaction:certifiable(_, M, _, _, Cl), echeance_f27, W,
                       ( call(W),
                         (   nonvar(Cl), Cl = sous_hypotheses(_)
                         ->  get_time(T), Passee is T - 1.0, retractall(M:echeance(_)), assertz(M:echeance(Passee)),
                             nb_setval(verification_limite, Passee)
                         ;   true
                         ))),
        once(Goal),
        unwrap_predicate(satisfaction:certifiable/5, echeance_f27)).

avec_verdicts_notes(Goal) :-
    setup_call_cleanup(( oedipamaas:remettre_couts, oedipamaas:installer_verdicts ),
                       once(Goal),
                       ( oedipamaas:retirer_verdicts, oedipamaas:remettre_couts )).

:- begin_tests(ordre_des_calculs, [setup(sauver_index), cleanup(retablir_index)]).

% I-F27-7 : la vérification des suffisantes a été faite : le verdict de la preuve de V est « accepte », jamais « non_verifie »
test(i_f27_7_la_verification_precede_l_echeance_qui_tombe_pendant_les_necessaires) :-
    graphe_ordre(G), ligne_ordre(L), k_de_test_fixe(K), get_time(T0), Loin is T0 + 3600.0, Future is T0 + 3600.0,
    avec_fj(( installer_index([L]),
              avec_verdicts_notes(
                  ( nb_setval(verification_limite, Future),
                    avec_echeance_simulee_pendant_les_necessaires(coder(essai, G, exhaustif, [k(K), normaliser(non), echeance(Loin)], R)),
                    findall(H-V, oedipamaas:verdict_preuve(H, V), Verdicts), nb_getval(verification_sautee, Sautee),
                    % précondition : l'échéance est bien tombée pendant le lot des nécessaires (Q_n interrompue) et a eu lieu
                    attend_annexe(R, 'V', annexe(complet, interrompue(incomplet))),
                    memberchk(code('V', St, [P], _), R), variant_sha1(P, H0),
                    assertion(St == etabli),
                    assertion(memberchk(H0-"accepte", Verdicts)), assertion(\+ memberchk(_-"non_verifie", Verdicts)),
                    assertion(Sautee == false),
                    % la sortie : le code est exploitable, le document complet au sens décisionnel ; seul le diagnostic est interrompu
                    sortie_noyau:kctx_de(K, "normal", KC),
                    sortie_noyau:codes_vers_json(essai, reglage(300000, 30000, [], Verdicts), R, KC, Res),
                    champs(Res, Js, _, _, Co), jcode(Js, 'V', J),
                    val(J, [exploitabilite, exploitable], Ex), val(J, [complet_diagnostic], Cd), val(J, [satisfaction, statut], SJ),
                    % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : Ex == true. Inexploitable pour la seule clôture postulée du K de test ; le document
                    % reste complet au sens décisionnel et seul le diagnostic est interrompu (intention de I-F27-7 gardée)
                    assertion(SJ == "etabli"), assertion(Ex == false), assertion(Co == true), assertion(Cd == false),
                    val(J, [exploitabilite, raison], Rs7), assertion(Rs7 == "clôture postulée"),
                    exploitabilite_sans_cloture(J, Co, E70), get_dict(exploitable, E70, V70), assertion(V70 == true) )))).

% témoin négatif (contrôle de l'enveloppe, indépendant de l'ordre) : l'enveloppe agit bien : sans elle, la vérification est faite et la
% nécessaire est complète ; avec elle, la Q_n est interrompue : l'échéance simulée tombe bien sur le lot des nécessaires
test(temoin_sans_echeance_simulee_tout_est_complet_et_verifie) :-
    graphe_ordre(G), ligne_ordre(L), k_de_test_fixe(K), get_time(T0), Loin is T0 + 3600.0,
    avec_fj(( installer_index([L]),
              avec_verdicts_notes(
                  ( nb_setval(verification_limite, Loin),
                    coder(essai, G, exhaustif, [k(K), normaliser(non), echeance(Loin)], R),
                    findall(H-V, oedipamaas:verdict_preuve(H, V), Verdicts),
                    memberchk(code('V', St, [P], A), R), variant_sha1(P, H0),
                    assertion(St == etabli), assertion(A \= annexe(_, interrompue(_))), assertion(A = annexe(complet, _)),
                    assertion(memberchk(H0-"accepte", Verdicts)) ))) ).

% cas limite : une échéance déjà passée AVANT le début du calcul : rien n'est calculé ni vérifié ; aucun code n'est exploitable
% (cette fois la vérification n'est pas commencée parce que la suffisante n'a rien trouvé, non par l'ordre) : le témoin que l'ordre n'est
% pas contourné quand l'échéance tombe avant les suffisantes
test(echeance_passee_avant_les_suffisantes_aucun_code_exploitable) :-
    graphe_ordre(G), ligne_ordre(L), k_de_test_fixe(K), get_time(T0), Passee is T0 - 1.0,
    avec_fj(( installer_index([L]),
              avec_verdicts_notes(
                  ( nb_setval(verification_limite, Passee),
                    coder(essai, G, exhaustif, [k(K), normaliser(non), echeance(Passee)], R),
                    findall(H-V, oedipamaas:verdict_preuve(H, V), Verdicts),
                    sortie_noyau:kctx_de(K, "normal", KC),
                    sortie_noyau:codes_vers_json(essai, reglage(300000, 30000, [], Verdicts), R, KC, Res),
                    champs(Res, Js, _, _, Co), jcode(Js, 'V', J),
                    val(J, [exploitabilite, exploitable], Ex), val(J, [complet], Cp),
                    assertion(Ex == false), assertion(Cp == false), assertion(Co == false) ))) ).

:- end_tests(ordre_des_calculs).

% ================================================================================================================================
% I-F27-1 et I-F27-7 sur le K « clôtures attestées d'essai » (Q-A4 (a), 19/12) : les attendus d'origine, `exploitable: true` RÉEL
%
% Le K d30 (k_de_test_fixe) postule ses clôtures : ses codes établis sont inexploitables (« clôture postulée »), ce que les requalifications
% ci-dessus vérifient (avec l'exploitabilité « sans clôture » calculée par sortie_noyau:exploitabilite/9). Pour que l'intention de F-27 (une
% nécessaire interrompue ne rend pas un code établi inexploitable) soit AUSSI testée sans passer par ce calcul, les mêmes cas tournent ici sur
% k_de_test_cloture_attestee/1 : le même K, mais chaque exhaustif(_) est fondé par prov(essai, relecteur(fixture_qa4), cloture_d_essai)
% (inv_nec_relations.pl). Les attendus sont ceux d'AVANT Q-A4 (a), inchangés.
% ================================================================================================================================

executer_doc10_ca(Ls, Opts, K, G, R) :- g10(G), k_de_test_cloture_attestee(K), executer(Ls, G, K, Opts, R).
traduire_un_code_ca(N, A, J, Res) :-
    precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10_ca(Ls, [budget(B)], K, _, R0),
    memberchk(code(N, S, D, _), R0), traduire(K, [code(N, S, D, A)], Res), champs(Res, Js, _, _, _), jcode(Js, N, J).
% (l'oracle de I-F27-1 de sortie_1_3_codes, recopié : il est local à cette unité)
cs_complete_selon_le_noyau_ca(K, G, Opts, Ls, N) :-
    memberchk(rc(N, _, _, requete(_, F), _, _, _, _), Ls),
    findall(O, ( member(O, Opts), ( O = budget(_) ; O = echeance(_) ) ), Os),
    satisfaction:satisfaire(K, G, requete(N, F), [langue_requete(essai)|Os], resultat(_, _, C)), C == complet.
exploitable_attendu_ca(J, K, G, Opts, Ls, CoDocAttendu) :-
    val(J, [satisfaction, statut], "etabli"), val(J, [hypotheses], []), val(J, [compilation, statut], "compilee"),
    val(J, [notation], NS), atom_string(N, NS), cs_complete_selon_le_noyau_ca(K, G, Opts, Ls, N), CoDocAttendu == true.
traduire_doc10_q_n_seules_ca(K, R, Res) :-
    precondition_doc10, budget_10(B), lignes_doc10_q_n_seules(Ls), executer_doc10_ca(Ls, [budget(B)], K, _, R), traduire(K, R, Res).

:- begin_tests(exploitable_cloture_attestee, [setup(sauver_index), cleanup(retablir_index)]).

% la fixture est fidèle : mêmes statuts, mêmes annexes que le K d30 sur le document DOC10 ; seul le fondement des clôtures change
test(le_k_cloture_attestee_donne_les_memes_codes_que_le_k_d30) :-
    avec_fj(( precondition_doc10, budget_10(B), lignes_doc10(Ls),
              executer_doc10(Ls, [budget(B)], _, _, R30), executer_doc10_ca(Ls, [budget(B)], _, _, Rca),
              findall(N-S-A, member(code(N, S, _, A), R30), L30), findall(N-S-A, member(code(N, S, _, A), Rca), Lca),
              assertion(L30 == Lca), assertion(L30 \== []) )).
% un K « clôtures attestées » : aucun postulat de clôture (la raison « clôture postulée » est absente)
test(le_k_cloture_attestee_ne_postule_aucune_cloture) :-
    avec_fj(( traduire_un_code_ca('A', annexe(complet, etablie), J, _),
              val(J, [exploitabilite, raison], Rs), assertion(Rs \== "clôture postulée") )).

% I-F27-1 (attendu d'origine) : établi, complet, sans hypothèse, compilé, K normal, document complet : exploitable, quelle que soit la Q_n
test(code_etabli_exploitable_malgre_sa_qn_interrompue_ca, [forall(member(Ne, [interrompue(incomplet), interrompue(etablie), interrompue(etablie_sous_hypotheses)]))]) :-
    avec_fj(( traduire_un_code_ca('A', annexe(complet, Ne), J, Res), champs(Res, _, _, _, Co),
              val(J, [exploitabilite, exploitable], Ex), assertion(Ne-Ex == Ne-true),
              val(J, [complet], Cj), assertion(Cj == true), assertion(Co == true) )).
test(code_etabli_exploitable_malgre_la_qn_interrompue_d_un_autre_code_ca) :-
    avec_fj(( traduire_doc10_q_n_seules_ca(_, _, Res), champs(Res, Js, _, _, Co), assertion(Co == true),
              forall(member(N, ['A', 'B', 'C', 'J', 'K']),
                     ( jcode(Js, N, J), val(J, [exploitabilite, exploitable], Ex), assertion(N-Ex == N-true),
                       val(J, [complet], Cj), assertion(N-Cj == N-true) )) )).
% le témoin des autres raisons d'inexploitabilité : K d'essai (usage tests) jamais exploitable ; même code, K normal : exploitable
test(temoin_k_normal_exploitable_k_d_essai_non_ca) :-
    avec_fj(( precondition_doc10, budget_10(B), g10(G), k_de_test_cloture_attestee(K), lion(Li), dur(Du),
              ligne('Y', essai, Li, Du, compilee, LY), executer([LY], G, K, [budget(B)], R2),
              assertion(memberchk(code('Y', etabli, _, annexe(_, interrompue(_))), R2)),
              verdicts_de(R2, Vs2), traduire(K, "tests", R2, Vs2, Res2), champs(Res2, Js2, _, _, _), jcode(Js2, 'Y', JY),
              val(JY, [exploitabilite, exploitable], E2), assertion(E2 == false),
              traduire(K, "normal", R2, Vs2, Res3), champs(Res3, Js3, _, _, _), jcode(Js3, 'Y', JY3),
              val(JY3, [exploitabilite, exploitable], E3), assertion(E3 == true) )).
% I-F27-1 comme propriété, sur cinq calculs : exploitable <=> les conditions existantes (attendu d'origine, sans requalification)
test(i_f27_1_exploitable_si_et_seulement_si_les_conditions_existantes_sur_cinq_calculs_ca) :-
    avec_fj(( precondition_doc10, budget_10(B), g10(G), k_de_test_cloture_attestee(K), lignes_doc10(Ls),
              get_time(T0), Passee is T0 - 1.0,
              forall(member(Opts-Sel, [[budget(B)]-tous, []-tous, [budget(B)]-q_n_seules, [budget(2)]-tous, [echeance(Passee)]-q_n_seules]),
                     (   ( Sel == tous -> Ls1 = Ls ; lignes_doc10_q_n_seules(Ls1) ),
                         executer(Ls1, G, K, Opts, R), traduire(K, R, Res), champs(Res, Js, _, _, Co),
                         ( forall(member(rc(N, _, _, _, _, _, _, _), Ls1), cs_complete_selon_le_noyau_ca(K, G, Opts, Ls1, N)) -> CoAtt = true ; CoAtt = false ),
                         assertion(Opts-Co == Opts-CoAtt),
                         forall(member(J, Js),
                                ( val(J, [exploitabilite, exploitable], Ex),
                                  ( exploitable_attendu_ca(J, K, G, Opts, Ls1, CoAtt) -> Att = true ; Att = false ),
                                  val(J, [notation], N),
                                  assertion(Opts-N-Ex == Opts-N-Att) )) )) )).
% I-F27-7 (attendu d'origine) : l'échéance tombe pendant les nécessaires ; le code V est établi, EXPLOITABLE, le document complet ; seul le diagnostic est interrompu
test(i_f27_7_le_code_est_exploitable_quand_l_echeance_tombe_pendant_les_necessaires_ca) :-
    graphe_ordre(G), ligne_ordre(L), k_de_test_cloture_attestee(K), get_time(T0), Loin is T0 + 3600.0, Future is T0 + 3600.0,
    avec_fj(( installer_index([L]),
              avec_verdicts_notes(
                  ( nb_setval(verification_limite, Future),
                    avec_echeance_simulee_pendant_les_necessaires(coder(essai, G, exhaustif, [k(K), normaliser(non), echeance(Loin)], R)),
                    findall(H-V, oedipamaas:verdict_preuve(H, V), Verdicts),
                    attend_annexe(R, 'V', annexe(complet, interrompue(incomplet))),
                    memberchk(code('V', St, [_], _), R), assertion(St == etabli),
                    sortie_noyau:kctx_de(K, "normal", KC),
                    sortie_noyau:codes_vers_json(essai, reglage(300000, 30000, [], Verdicts), R, KC, Res),
                    champs(Res, Js, _, _, Co), jcode(Js, 'V', J),
                    val(J, [exploitabilite, exploitable], Ex), val(J, [complet_diagnostic], Cd), val(J, [satisfaction, statut], SJ),
                    assertion(SJ == "etabli"), assertion(Ex == true), assertion(Co == true), assertion(Cd == false) )))).

:- end_tests(exploitable_cloture_attestee).

% ================================================================================================================================
% I-F27-2 et I-F27-5 : l'équivalence avec l'ancien contrat (SPEC § 4, « Équivalence avec l'ancien contrat ») : « pour un même calcul, la
% vue couplée (1.2) se déduit de la 1.3 : complet_1_2(code) = complet ∧ complet_diagnostic ; complet_1_2(document) = complet ∧
% complet_diagnostic ; exploitable_1_2 = exploitable_1_3 ∧ complet_diagnostic(code) ∧ complet_diagnostic(document) ».
%
% La référence de la 1.2 est LA SORTIE DE MAIN (I-F27-5 : « celle que la commande de main écrit pour le même calcul ») : la traduction
% sortie_noyau.pl du commit de main (bdfba75), lue par git et chargée sous le nom sortie_noyau_main, reçoit les MÊMES codes du noyau
% dans l'ancien format d'annexe (Complet = incomplet si Cs OU Cn est incomplet ; Necessaire = le statut atteint, interrompue(S) -> S)
% et rend la sortie 1.2 ; la sortie 1.3 doit en être la vue décomposée. Sans git ou sans ce commit, le groupe est sauté (message écrit).
% ================================================================================================================================

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R).
commit_de_main('bdfba75').
fichier_de_main("oedipamaas/socle/sortie_noyau.pl").

main_disponible :-
    racine(R), commit_de_main(C), fichier_de_main(F), format(atom(Spec), "~w:~w", [C, F]),
    (   catch(process_create(path(git), ['-C', R, 'cat-file', '-e', Spec], [stderr(null)]), _, fail)
    ->  true
    ;   format(user_error, "~nSAUTÉ : le groupe vue_1_2 demande le commit ~w de main (git cat-file échoue) : la référence de la vue 1.2 est absente~n", [C]),
        fail
    ).

% charge sortie_noyau.pl de main sous le nom sortie_noyau_main (module renommé, protocole.pl du dépôt courant par chemin absolu)
charger_main :-
    (   current_predicate(sortie_noyau_main:codes_vers_json/5) -> true
    ;   racine(R), commit_de_main(C), fichier_de_main(F), format(atom(Spec), "~w:~w", [C, F]),
        setup_call_cleanup(process_create(path(git), ['-C', R, show, Spec], [stdout(pipe(O)), stderr(null)]),
                           ( set_stream(O, encoding(utf8)), read_string(O, _, Src) ), close(O)),
        directory_file_path(R, 'oedipamaas/socle/protocole', Proto),
        remplacer(Src, ":- module(sortie_noyau,", ":- module(sortie_noyau_main,", S1),
        format(string(Use), ":- use_module('~w').", [Proto]),
        remplacer(S1, ":- use_module(protocole).", Use, S2),
        % SUBSTITUTION DE LA RÈGLE DE JUSTIFICATION DES FAMILLES (I-5, protocole 1.9). La référence bdfba75 sert à F-27 (le découplage
        % complet / exploitable / nécessaire), pas à la règle qui dit si une famille est justifiée : celle-ci a changé par décision
        % (signature exacte de la suffisante, dans la langue de la requête ; codage:famille_justifiee/1 n'existe plus). On remplace donc
        % l'appel de la référence `codage:famille_justifiee(Famille)` (famille/3 de l'index) par la règle COURANTE,
        % codage:famille_de_requete_justifiee/3, sur la MÊME requête (N, langue) : l'appelant de la référence passe N et la langue, que la
        % référence a sous la main (compilation/5). Les deux sorties jugent ainsi la famille avec la même règle. Rien d'autre de la
        % référence n'est touché, et le critère du test (les champs comparés, dont [qualification]) est inchangé.
        remplacer(S2, "famille_justifiee(Famille, FJ),", "famille_justifiee(N-Langue-Famille, FJ),", S3),
        remplacer(S3, "famille_justifiee(Famille, Bool) :-\n    (   codage:famille_justifiee(Famille) -> Bool = true ; Bool = false ).",
                      "famille_justifiee(N-L-Famille, Bool) :-\n    (   requetes_index:requete_compilee(N, L, _, Qs, _, _, _, Famille) -> true ; existence_error(requete_compilee, N-L) ),\n    (   codage:famille_de_requete_justifiee(Famille, Qs, L) -> Bool = true ; Bool = false ).",
                  S4),
        tmp_file_stream(utf8, F0, St), close(St), file_name_extension(F0, pl, F1), rename_file(F0, F1),
        setup_call_cleanup(open(F1, write, W, [encoding(utf8)]), write(W, S4), close(W)),
        load_files(F1, [encoding(utf8), must_be_module(true), imports([])]), delete_file(F1)
    ).
remplacer(S0, De, Par, S) :-
    atomic_list_concat(Parts, De, S0), Parts = [_, _|_], atomic_list_concat(Parts, Par, S1), atom_string(S1, S).

% la vue 1.2 d'une annexe 1.3 : Complet = incomplet si Cs ou Cn est incomplet ; Necessaire : le statut atteint
annexe_vue_1_2(annexe(C0, N0), annexe(C, N)) :- ( N0 = interrompue(S) -> C = incomplet, N = S ; C = C0, N = N0 ).
code_vue_1_2(code(N, S, D, A0), code(N, S, D, A)) :- annexe_vue_1_2(A0, A).

% un champ de J1 (1.3) égal à celui de J2 (1.2) : même valeur (variante)
meme_champ(Notation, Ch, J1, J2) :-
    (   val(J1, Ch, V1), val(J2, Ch, V2) -> assertion(Notation-Ch-V1 =@= Notation-Ch-V2)
    ;   assertion(Notation-Ch-champ_absent == Notation-Ch-champ_present)
    ).

% la comparaison de la sortie 1.3 d'un calcul R avec la sortie de main sur la vue 1.2 de R
comparer_avec_main(K, R) :-
    charger_main,
    verdicts_de(R, Vs), traduire(K, "normal", R, Vs, ResN), champs(ResN, JsN17, EcN, SSN, CoN), maplist(sans_rang_1_7, JsN17, JsN),
    maplist(code_vue_1_2, R, R12),
    sortie_noyau:kctx_de(K, "normal", KC),
    sortie_noyau_main:codes_vers_json(essai, reglage(10, 30000, [], Vs), R12, KC, sortie(JsO, EcO, SSO, CoO)),
    ( cd_document(R) -> CdDoc = true ; CdDoc = false ),
    assertion(SSN == SSO), assertion(EcN =@= EcO),
    ( CoN == true, CdDoc == true -> CoAtt = true ; CoAtt = false ), assertion(CoO == CoAtt),
    length(JsN, NJ), length(JsO, NO), assertion(NJ == NO),
    forall(member(JN, JsN),
           ( val(JN, [notation], Nt), jcode(JsO, Nt, JO),
             forall(member(Ch, [[notation], [compilation], [qualification], [hypotheses], [satisfaction, statut], [satisfaction, preuves]]),
                    meme_champ(Nt, Ch, JN, JO)),
             val(JN, [complet], Cn), val(JN, [complet_diagnostic], Cdn), val(JN, [exploitabilite, exploitable], Exn),
             val(JO, [complet], Co1), val(JO, [exploitabilite, exploitable], Ex1),
             ( Cn == true, Cdn == true -> CAtt = true ; CAtt = false ), assertion(Nt-Co1 == Nt-CAtt),
             ( Exn == true, Cdn == true, CdDoc == true -> ExAtt = true ; ExAtt = false ), assertion(Nt-Ex1 == Nt-ExAtt),
             % la nécessaire : celle de main, sauf pour un code de statut incomplet (la règle retirée en 1.3)
             (   val(JN, [satisfaction, statut], "incomplet") -> true ; meme_champ(Nt, [satisfaction, necessaire], JN, JO) ) )).

:- begin_tests(vue_1_2, [condition(main_disponible), setup(sauver_index), cleanup(retablir_index)]).

% I-F27-5 (budget seul) : DOC10, un document dont seules des Q_n sont interrompues, et DOC10 sous une échéance passée
test(i_f27_5_la_vue_1_2_deduite_est_la_sortie_de_main_budget_seul) :-
    avec_fj(( precondition_doc10, budget_10(B), lignes_doc10(Ls), executer_doc10(Ls, [budget(B)], K, _, R), comparer_avec_main(K, R) )).
test(i_f27_5_la_vue_1_2_deduite_est_la_sortie_de_main_qn_seules) :-
    avec_fj(( precondition_doc10, budget_10(B), lignes_doc10_q_n_seules(Ls), executer_doc10(Ls, [budget(B)], K, _, R),
              assertion(\+ cd_document(R)), assertion(cs_document(R)), comparer_avec_main(K, R) )).
test(i_f27_5_la_vue_1_2_deduite_est_la_sortie_de_main_budget_minuscule) :-
    avec_fj(( lignes_doc10(Ls), executer_doc10(Ls, [budget(1)], K, _, R), comparer_avec_main(K, R) )).
test(i_f27_5_echeance_passee) :-                              % le cas d'une échéance qui a déjà tout interrompu : les deux vues sont incomplètes
    avec_fj(( lignes_doc10_q_n_seules(Ls), get_time(T), Passee is T - 1.0, executer_doc10(Ls, [echeance(Passee)], K, _, R),
              comparer_avec_main(K, R) )).

% I-F27-2 : en calcul complet, la sortie 1.3 est celle de main ; seuls s'ajoutent complet_diagnostic: true et necessaire_etat
test(i_f27_2_calcul_complet_meme_sortie_aux_champs_nouveaux_pres) :-
    avec_fj(( executer_docc([], K, R), charger_main, verdicts_de(R, Vs),
              assertion(\+ member(code(_, _, _, annexe(_, interrompue(_))), R)), assertion(cs_document(R)),
              traduire(K, "normal", R, Vs, ResN), champs(ResN, JsN17, EcN, SSN, CoN), maplist(sans_rang_1_7, JsN17, JsN),
              sortie_noyau:kctx_de(K, "normal", KC),
              sortie_noyau_main:codes_vers_json(essai, reglage(10, 30000, [], Vs), R, KC, sortie(JsO, EcO, SSO, CoO)),
              assertion(CoN == CoO), assertion(CoN == true), assertion(EcN =@= EcO), assertion(SSN == SSO),
              length(JsN, NN), length(JsO, NO), assertion(NN == NO),
              forall(member(JN, JsN),
                     ( val(JN, [notation], Nt), jcode(JsO, Nt, JO),
                       val(JN, [complet_diagnostic], Cd), val(JN, [satisfaction, necessaire_etat], Et),
                       assertion(Nt-Cd == Nt-true), assertion(memberchk(Et, ["absente", "calculee", "mal_formee"])),
                       % REQUALIFIÉ (Q-A4 (a), 19/12). ANCIEN ATTENDU : Nt-JN12 =@= Nt-JO, exploitabilité comprise. La sortie de main (bdfba75) n'a pas
                       % la raison « clôture postulée » : l'exploitabilité du code 1.3 est celle de main, sauf que la clôture postulée du K de test la rend
                       % inexploitable ; tout le reste (champs de F-27 retirés) est identique.
                       % `usage` suit l'exploitabilité (USAGES_SORTIE : `certifie` ⇔ `exploitable`, R4-3) : lui aussi est requalifié.
                       retirer_champs_1_3(JN, JN12), del_dict(exploitabilite, JN12, ExN, JN12a), del_dict(exploitabilite, JO, ExO, JOa),
                       del_dict(usage, JN12a, UsN, JN12s), del_dict(usage, JOa, UsO, JOs),
                       assertion(Nt-JN12s =@= Nt-JOs),
                       exploitabilite_sans_cloture(JN, true, E0), assertion(Nt-E0 =@= Nt-ExO),
                       get_dict(exploitable, ExO, VO), get_dict(exploitable, ExN, VN), get_dict(raison, ExN, RN),
                       (   VO == true
                       ->  assertion(Nt-VN == Nt-false), assertion(Nt-RN == Nt-"clôture postulée"),
                           get_dict(classe, UsO, CO), get_dict(classe, UsN, CN), assertion(Nt-CO == Nt-"certifie"), assertion(Nt-CN \== Nt-"certifie")
                       ;   assertion(Nt-ExN =@= Nt-ExO), assertion(Nt-UsN =@= Nt-UsO) ) )) )).

retirer_champs_1_3(J0, J) :-
    ( del_dict(complet_diagnostic, J0, _, J1) -> true ; J1 = J0 ),
    get_dict(satisfaction, J1, S0), ( del_dict(necessaire_etat, S0, _, S1) -> true ; S1 = S0 ), J = J1.put(satisfaction, S1).

:- end_tests(vue_1_2).

% ================================================================================================================================
% I-F27-6 : INV-NEC (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; SPEC § 5) : « aucune valeur de Q_n ne change un statut, une preuve, une
% exploitabilité (tests métamorphiques : remplacer Q_n par `aucune`, par une Q_n insatisfiable, ou la faire interrompre ; statuts et
% exploitabilités égaux) ». Mode exhaustif (en mode indexé, Q_n peut amener à l'examen une notation : test_inv_nec.pl, voie 1).
%
% L'observable : pour chaque code qui n'est pas sans_suffisante : le dict JSON privé des champs qui disent la Q_n (necessaire,
% necessaire_etat, complet_diagnostic) ; plus `ecartes` et le `complet` du document.
% ================================================================================================================================

% le code JSON privé de ce que dit la Q_n
sans_champs_qn(J0, J) :-
    ( del_dict(complet_diagnostic, J0, _, J1) -> true ; J1 = J0 ),
    get_dict(satisfaction, J1, S0),
    ( del_dict(necessaire_etat, S0, _, S1) -> true ; S1 = S0 ),
    ( del_dict(necessaire, S1, _, S2) -> true ; S2 = S1 ),
    J = J1.put(satisfaction, S2).

% l'observable de la relation : [Js privés de la Q_n, ecartes, complet du document, statuts et détails des codes hors sans_suffisante]
observable_inv_nec(K, R, Obs) :- observable_inv_nec(essai, K, R, Obs).
observable_inv_nec(Lg, K, R, obs(Js, Ec, Co, Pi)) :-
    traduire(Lg, K, R, Res), champs(Res, Js0, Ec, _, Co), maplist(sans_champs_qn, Js0, Js),
    findall(N-S-D, ( member(code(N, S, D, _), R), S \== sans_suffisante ), Pi).

% la comparaison de deux observables, avec un message qui nomme le premier code et les champs qui diffèrent
meme_observable(Etiq, obs(Js0, Ec0, Co0, Pi0), obs(Js1, Ec1, Co1, Pi1)) :-
    (   Js0 =@= Js1, Ec0 =@= Ec1, Co0 == Co1, Pi0 =@= Pi1 -> true
    ;   findall(N-Cs, ( member(J0, Js0), get_dict(notation, J0, N),
                        (   member(J1, Js1), get_dict(notation, J1, N)
                        ->  findall(K, ( get_dict(K, J0, V0), ( get_dict(K, J1, V1) -> V0 \=@= V1 ; true ) ), Cs), Cs \== []
                        ;   Cs = absent_de_l_autre ) ),
                Diffs),
        length(Js0, N0), length(Js1, N1), ( Ec0 =@= Ec1 -> Ee = egaux ; Ee = differents ), ( Pi0 =@= Pi1 -> Ep = egaux ; Ep = differents ),
        assertion(Etiq-complet(Co0)-nb_codes(N0)-ecartes(Ee)-statuts(Ep)-Diffs == Etiq-complet(Co1)-nb_codes(N1)-ecartes(egaux)-statuts(egaux)-[])
    ).

% les valeurs de Q_n qu'on met à la place de celle du cas : aucune, une Q_n insatisfiable (aucun lémure n'est de ce type : jamais
% établie), une Q_n qui s'interrompt (trois hommes distincts, au budget du cas)
qn_de_remplacement(aucune, aucune).
qn_de_remplacement(insatisfiable, type(v(y), zzz_absent_du_graphe)).
qn_de_remplacement(interrompue, F) :- dur(F).

% DOCC avec les Q_n remplacées : à budget 10 pour les trois (sur g10, DOC10)
avec_toutes_les_qn(F, Ls0, Ls) :-
    avec_toutes_les_qn_(F, Ls0, Ls).
avec_toutes_les_qn_(_, [], []).
avec_toutes_les_qn_(F, [rc(N, L, T, S, _, St, R, Fa)|Ls0], [rc(N, L, T, S, Qn, St, R, Fa)|Ls]) :-
    ( F == aucune -> Qn = aucune ; Qn = requete(N, F) ), avec_toutes_les_qn_(F, Ls0, Ls).

:- begin_tests(inv_nec, [setup(sauver_index), cleanup(retablir_index)]).

% I-F27-6, cas fixe : le document dont les Q_s sont complètes (A, B, C, D, F, J, K à budget 10) : même observable pour : le cas, aucune Q_n,
% une Q_n insatisfiable, une Q_n interrompue. Le cas d'origine a des Q_n interrompues (B, C, D, F) : la complétude décisionnelle, les
% statuts, les preuves, les exploitabilités et le `complet` du document sont ceux du document sans Q_n.
test(i_f27_6_qn_remplacee_par_aucune_insatisfiable_ou_interrompue_cas_fixe, [forall(member(Qn, [aucune, insatisfiable, interrompue]))]) :-
    avec_fj(( precondition_doc10, budget_10(B), g10(G), k_de_test_fixe(K), lignes_doc10_q_n_seules(Ls0),
              executer(Ls0, G, K, [budget(B)], R0), observable_inv_nec(K, R0, Obs0),
              qn_de_remplacement(Qn, F), avec_toutes_les_qn(F, Ls0, Ls1),
              executer(Ls1, G, K, [budget(B)], R1), observable_inv_nec(K, R1, Obs1),
              % le témoin que la valeur remplacée est celle qu'on dit : une Q_n interrompue interrompt (le noyau)
              (   Qn == interrompue -> assertion(\+ cd_document(R1)) ; true ),
              % le document sans sans_suffisante : tous les codes de R0 qui ne sont pas sans_suffisante sont dans R1, et réciproquement
              meme_observable(Qn, Obs0, Obs1) )).
% négatif (l'oracle voit une violation) : si on change la SUFFISANTE, l'observable change : le test n'est pas vide
test(i_f27_6_temoin_changer_la_suffisante_change_l_observable) :-
    avec_fj(( budget_10(B), g10(G), k_de_test_fixe(K), lignes_doc10_q_n_seules(Ls0), executer(Ls0, G, K, [budget(B)], R0),
              observable_inv_nec(K, R0, Obs0),
              maplist([rc(N, L, T, S, Qn, St, R, Fa), rc(N, L, T, S1, Qn, St, R, Fa)]>>( N == 'A' -> S1 = requete('A', type(v(x), tigre)) ; S1 = S ), Ls0, Ls1),
              executer(Ls1, G, K, [budget(B)], R1), observable_inv_nec(K, R1, Obs1),
              assertion(Obs0 \=@= Obs1) )).
% I-F27-6 sur un calcul complet (budget par défaut) et sur un calcul à budget minuscule (Q_s elle-même interrompue)
test(i_f27_6_calcul_complet_et_budget_minuscule, [forall(member(Opts, [[], [budget(1)], [budget(3)]]))]) :-
    avec_fj(( g10(G), k_de_test_fixe(K), lignes_doc10(Ls0), executer(Ls0, G, K, Opts, R0), observable_inv_nec(K, R0, Obs0),
              forall(member(Qn, [aucune, insatisfiable, interrompue]),
                     ( qn_de_remplacement(Qn, F), avec_toutes_les_qn(F, Ls0, Ls1), executer(Ls1, G, K, Opts, R1),
                       observable_inv_nec(K, R1, Obs1), meme_observable(Opts-Qn, Obs0, Obs1) )) )).
% I-F27-6, ecartes : les réfutations (R : Q_s écartée) ne dépendent pas de Q_n
test(i_f27_6_les_ecartes_ne_dependent_pas_de_qn) :-
    avec_fj(( gc(G), k_de_test_fixe(K), lignes_docc(Ls0), executer(Ls0, G, K, [], R0), traduire(K, R0, Res0), champs(Res0, _, Ec0, _, _),
              assertion(Ec0 = [_|_]),
              forall(member(Qn, [aucune, insatisfiable, interrompue]),
                     ( qn_de_remplacement(Qn, F), avec_toutes_les_qn(F, Ls0, Ls1), executer(Ls1, G, K, [], R1),
                       traduire(K, R1, Res1), champs(Res1, _, Ec1, _, _), assertion(Qn-Ec1 =@= Qn-Ec0) )) )).

% I-F27-6, généralisation : des cas tirés (graine fixée ; OEDIPAMAAS_GRAINE_F27 pour une autre ; OEDIPAMAAS_CAS_F27 pour le nombre)
graine_f27(S) :-
    (   getenv('OEDIPAMAAS_GRAINE_F27', A), A \== ''
    ->  ( atom_number(A, S0), integer(S0) -> S = S0 ; domain_error('OEDIPAMAAS_GRAINE_F27 : un entier', A) )        % pas de repli silencieux
    ;   S = 20261215
    ).
nb_cas_f27(N) :-
    (   getenv('OEDIPAMAAS_CAS_F27', A), A \== ''
    ->  ( atom_number(A, N0), integer(N0), N0 >= 1 -> N = N0 ; domain_error('OEDIPAMAAS_CAS_F27 : un entier >= 1', A) )
    ;   N = 60
    ).

% un cas : un graphe tiré, 3 à 5 requêtes Q_s tirées (Q_n : celle du cas), un budget parmi {2, 3, 5, 300000}
tirer_cas_f27(cas(G, Ls, Opts)) :-
    graphe_aleatoire(G), random_between(3, 5, NL), numlist(1, NL, Is),
    tirer_lignes_f27(Is, G, Ls),
    un_de([2, 3, 5, 300000], B), Opts = [budget(B)].
% une ligne : Q_s tirée (lourde une fois sur dix), Q_n absente (1/5), lourde (2/5) ou tirée (2/5)
tirer_lignes_f27([], _, []).
tirer_lignes_f27([I|Is], G, [L|Ls]) :-
    atom_concat(q, I, N), requete_aleatoire(requete(_, Fs0)),
    ( peut_etre(0.1) -> qn_lourde(H), sub_terme_type(G, H, Fs) ; Fs = Fs0 ),
    random(X),
    (   X < 0.2 -> Fn = aucune
    ;   X < 0.6 -> qn_lourde(H2), sub_terme_type(G, H2, Fn)
    ;   requete_aleatoire(requete(_, Fn))
    ),
    ligne(N, gen, Fs, Fn, compilee, L),
    tirer_lignes_f27(Is, G, Ls).
% la Q_n « lourde » du cas : quatre variables de même type, deux à deux distinctes (de quoi interrompre au budget 2 et 3)
qn_lourde(et([type(v(a), t), type(v(b), t), type(v(c), t), type(v(d), t), distincts(v(a), v(b)), distincts(v(b), v(c)),
              distincts(v(c), v(d)), distincts(v(a), v(c)), distincts(v(a), v(d)), distincts(v(b), v(d))])) :- !.

:- dynamic compte_f27/2.
compter_f27(Cle) :- ( retract(compte_f27(Cle, N0)) -> N is N0 + 1 ; N = 1 ), assertz(compte_f27(Cle, N)).

test(i_f27_6_cas_tires, [setup(retractall(compte_f27(_, _)))]) :-
    graine_f27(Graine), nb_cas_f27(NC), set_random(seed(Graine)),
    format(user_error, "~nF27 I-F27-6 : graine ~w, ~w cas (OEDIPAMAAS_GRAINE_F27, OEDIPAMAAS_CAS_F27)~n", [Graine, NC]),
    k_de_test_generatif(K),
    avec_fj(( forall(between(1, NC, I),
                     ( tirer_cas_f27(cas(G, Ls0, Opts)),
                       executer(Ls0, gen, G, K, Opts, R0), observable_inv_nec(gen, K, R0, Obs0),
                       compter_interruptions_f27(Ls0, G, K, Opts),
                       forall(member(Qn, [aucune, insatisfiable, interrompue]),
                              ( ( Qn == interrompue -> qn_lourde(F0), sub_terme_type(G, F0, F) ; qn_de_remplacement(Qn, F) ),
                                avec_toutes_les_qn(F, Ls0, Ls1), executer(Ls1, gen, G, K, Opts, R1), observable_inv_nec(gen, K, R1, Obs1),
                                (   Obs0 =@= Obs1 -> true
                                ;   format(user_error, "violation : graine ~w, cas ~w, Q_n ~w, budget ~w~n", [Graine, I, Qn, Opts]),
                                    meme_observable(Graine-I-Qn-Opts, Obs0, Obs1) ) )) )) )),
    findall(C-N, compte_f27(C, N), Cs), format(user_error, "F27 I-F27-6 compteurs : ~w~n", [Cs]),
    % la série n'est pas vide : avec la graine par défaut, des cas ont une Q_n interrompue (le test mord)
    (   graine_f27(20261215), nb_cas_f27(60) -> assertion(memberchk(cas_avec_qn_interrompue-_, Cs)) ; true ).

% les compteurs de la série, d'après le noyau seul (indépendant de la forme de l'annexe) : une ligne dont la Q_n (resp. la Q_s) est
% interrompue au budget du cas
compter_interruptions_f27(Ls, G, K, Opts) :-
    ( memberchk(budget(B), Opts) -> true ; B = 10000 ),
    (   member(rc(N, _, _, _, requete(_, Fn), _, _, _), Ls), noyau_gen_incomplet(K, G, N, Fn, B) -> compter_f27(cas_avec_qn_interrompue) ; true ),
    (   member(rc(N, _, _, requete(_, Fs), _, _, _, _), Ls), noyau_gen_incomplet(K, G, N, Fs, B) -> compter_f27(cas_avec_qs_interrompue) ; true ).
% (une requête que le noyau refuse de lire n'est pas comptée : elle n'est pas une interruption)
noyau_gen_incomplet(K, G, N, F, B) :-
    catch(satisfaction:satisfaire(K, G, requete(N, F), [langue_requete(gen), budget(B)], resultat(_, _, incomplet)), _, fail).

% le type `t` de qn_lourde : le type le plus fréquent des entités du graphe (le seul qui rende la conjonction coûteuse)
sub_terme_type(G, F0, F) :-
    findall(T, member(entite(_, T, _), G), Ts), msort(Ts, Ss),
    (   Ss == [] -> T0 = a ; pairs_keys_values_max(Ss, T0) ),
    subst_t(F0, T0, F).
pairs_keys_values_max(Ss, T) :-
    findall(N-X, ( member(X, Ss), \+ ( member(X, []) ), aggregate_all(count, member(X, Ss), N) ), P), sort(P, P1), last(P1, _-T).
subst_t(type(V, t), T, type(V, T)) :- !.
subst_t(et(Fs0), T, et(Fs)) :- !, subst_t_liste(Fs0, T, Fs).
subst_t(F, _, F).
subst_t_liste([], _, []).
subst_t_liste([X|Xs], T, [Y|Ys]) :- subst_t(X, T, Y), subst_t_liste(Xs, T, Ys).

:- end_tests(inv_nec).

% ================================================================================================================================
% Le schéma 1.3 (SPEC § 4) : protocole.pl. « Par code : complet_diagnostic (booléen, nouveau) ; satisfaction.necessaire_etat (chaîne,
% nouveau, liste fermée : "absente" | "calculee" | "interrompue" | "mal_formee") ; par document : complet_diagnostic (booléen),
% interruption_diagnostique : nul si complet_diagnostic ; sinon {cause: "delai" | "budget", necessaires_interrompues: N} ». Les versions
% 1.0 à 1.2 restent contrôlées selon leur version.
% Le contrôle de cohérence ENTRE ces champs (par exemple « jamais necessaire: false avec necessaire_etat: interrompue », ou
% interruption_diagnostique nul <=> complet_diagnostic vrai) n'est pas dit par SPEC pour le validateur : voir RAPPORT, ambiguïté A3 ;
% les tests ci-dessous n'en supposent, hors celle de I-F27-4 (necessaire / necessaire_etat), tranchée par l'orchestrateur : le validateur la
% contrôle ; les valeurs positives sont écrites cohérentes, les valeurs négatives le sont aussi, sauf la valeur mutée.
% ================================================================================================================================

% le document 1.3 dont le deuxième code a sa Q_n interrompue (document complet au sens décisionnel, incomplet au sens diagnostique)
doc_13_diagnostic_interrompu(D) :-
    doc_13(D0),
    maj([codes, 1, complet_diagnostic], false, D0, D1), maj([codes, 1, satisfaction, necessaire_etat], "interrompue", D1, D2),
    maj([complet_diagnostic], false, D2, D3),
    maj([interruption_diagnostique], _{cause: "budget", necessaires_interrompues: 1}, D3, D).

doc_13_valide(D) :- doc_13(D), valide(D, Es), assertion(Es == []).
doc_13_diagnostic_interrompu_valide(D) :- doc_13_diagnostic_interrompu(D), valide(D, Es), assertion(Es == []).

:- begin_tests(protocole_1_3).

test(la_version_ecrite_est_la_1_11_et_la_1_3_reste_connue) :-         % la commande écrit la 1.11 ; la 1.3 reste une version connue
    protocole:version_protocole(V), assertion(V == "1.11"),
    protocole:versions_protocole(Vs), assertion(Vs == ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).
test(le_document_1_3_conforme_est_accepte) :- doc_13(D), valide(D, Es), assertion(Es == []).
test(une_version_inconnue_est_refusee, [forall(member(V, ["2.0", "1.12", "1", "1.3.0"]))]) :-
    doc_13_valide(D0), maj([protocole], V, D0, D), valide(D, Es), nomme_oui(Es, protocole, R), assertion(V-R == V-oui).

% --- les champs exigés ---
test(complet_diagnostic_du_document_est_obligatoire) :-
    doc_13_valide(D0), sup([complet_diagnostic], D0, D), valide(D, Es), assertion(nomme(Es, complet_diagnostic)).
test(interruption_diagnostique_est_obligatoire) :-
    doc_13_valide(D0), sup([interruption_diagnostique], D0, D), valide(D, Es), assertion(nomme(Es, interruption_diagnostique)).
test(complet_diagnostic_du_code_est_obligatoire) :-
    doc_13_valide(D0), sup([codes, 1, complet_diagnostic], D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/complet_diagnostic')).
test(necessaire_etat_est_obligatoire) :-
    doc_13_valide(D0), sup([codes, 1, satisfaction, necessaire_etat], D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/satisfaction/necessaire_etat')).
test(les_champs_de_la_1_2_restent_obligatoires_en_1_3) :-
    doc_13_valide(D0), sup([codes, 1, usage], D0, D), valide(D, Es), assertion(nomme(Es, 'codes/2/usage')),
    sup([codes, 1, satisfaction, preuves, 0, appui_lexical], D0, D1), valide(D1, Es1),
    assertion(nomme(Es1, 'codes/2/satisfaction/preuves/1/appui_lexical')).
% le schéma reste fermé : un champ de plus est refusé, au niveau du document, du code et de satisfaction
test(un_champ_de_plus_est_refuse) :-
    doc_13_valide(D0),
    maj([extra], 1, D0, D1), valide(D1, Es1), assertion(nomme(Es1, extra)),
    maj([codes, 1, extra], 1, D0, D2), valide(D2, Es2), assertion(nomme(Es2, 'codes/2/extra')),
    maj([codes, 1, satisfaction, extra], 1, D0, D3), valide(D3, Es3), assertion(nomme(Es3, 'codes/2/satisfaction/extra')).

% --- les types ---
test(complet_diagnostic_est_un_booleen, [forall(member(V, ["true", "false", null, 1, 0, oui]))]) :-
    doc_13_valide(D0), maj([complet_diagnostic], V, D0, D), valide(D, Es), nomme_oui(Es, complet_diagnostic, R), assertion(V-R == V-oui),
    maj([codes, 1, complet_diagnostic], V, D0, D1), valide(D1, Es1), nomme_oui(Es1, 'codes/2/complet_diagnostic', R1), assertion(V-R1 == V-oui).

% --- la liste fermée de necessaire_etat ---
test(chaque_valeur_de_la_liste_fermee_est_acceptee, [forall(member(Etat-Nec-Cd, ["absente"-null-true, "calculee"-false-true, "calculee"-true-true,
                                                                                  "mal_formee"-null-true, "interrompue"-null-false,
                                                                                  "interrompue"-true-false]))]) :-
    (   Cd == false -> doc_13_diagnostic_interrompu_valide(D0) ; doc_13_valide(D0) ),
    maj([codes, 1, satisfaction, necessaire_etat], Etat, D0, D1), maj([codes, 1, satisfaction, necessaire], Nec, D1, D2),
    maj([codes, 1, complet_diagnostic], Cd, D2, D),
    valide(D, Es), assertion(Etat-Nec-Es == Etat-Nec-[]).
test(une_valeur_hors_de_la_liste_est_refusee, [forall(member(V, ["inconnue", "", "Calculee", "interrompue(incomplet)", "absent", "aucune",
                                                                    "mal_formee ", null, true, false, 3, absente]))]) :-
    doc_13_valide(D0), maj([codes, 1, satisfaction, necessaire_etat], V, D0, D), valide(D, Es),
    nomme_oui(Es, 'codes/2/satisfaction/necessaire_etat', R), assertion(V-R == V-oui).

% --- interruption_diagnostique ---
test(interruption_diagnostique_valide_avec_un_delai_ou_un_budget, [forall(member(C, ["delai", "budget"]))]) :-
    doc_13_diagnostic_interrompu_valide(D0), maj([interruption_diagnostique, cause], C, D0, D), valide(D, Es), assertion(C-Es == C-[]).
test(interruption_diagnostique_non_nulle_est_une_forme_fermee) :-
    doc_13_diagnostic_interrompu_valide(D0), valide(D0, Es0), assertion(Es0 == []),
    forall(member(V, [_{cause: "autre", necessaires_interrompues: 1}, _{cause: "lecture", necessaires_interrompues: 1},
                      _{cause: null, necessaires_interrompues: 1}, _{cause: 1, necessaires_interrompues: 1},
                      _{necessaires_interrompues: 1}, _{cause: "budget"}, _{cause: "budget", necessaires_interrompues: -1},
                      _{cause: "budget", necessaires_interrompues: "1"}, _{cause: "budget", necessaires_interrompues: 1.5},
                      _{cause: "budget", necessaires_interrompues: null}, _{cause: "budget", necessaires_interrompues: 1, extra: 1},
                      "budget", [], true]),
           ( maj([interruption_diagnostique], V, D0, D), valide(D, Es), assertion(V-Es \== V-[]),
             assertion(( member(erreur(C, _), Es), sub_atom(C, 0, _, _, interruption_diagnostique) )) )).

% --- SPEC § 7, A-1 : un document interrompu avant tout lot de nécessaires ; une ligne en erreur ; la baseline ---
% Le document interrompu avant le moindre lot de nécessaires (lecture, compilation, indexation, satisfaction des suffisantes) : incomplet au
% sens décisionnel (interruption {cause, phase}), ecartes nul, aucun code, complet_diagnostic faux, interruption_diagnostique
% {cause, necessaires_interrompues: 0} : le diagnostic n'a pas été calculé (0 admis, ce n'est pas une complétude par vacuité).
doc_13_interrompu_avant_les_necessaires(Cause, N, D) :-
    doc_13(D0),
    D = D0.put(_{complet: false, interruption: _{cause: Cause, phase: "compilation"}, codes: [], ecartes: null,
                 complet_diagnostic: false, interruption_diagnostique: _{cause: Cause, necessaires_interrompues: N}}).
% la ligne en erreur : complet_diagnostic false, interruption_diagnostique null (SPEC § 7, A-1), sans autre champ de document
doc_13_en_erreur(Code, Champ, _{protocole: "1.3", document: "d9", erreur: _{code: Code, champ: Champ, message: "m"},
                                complet_diagnostic: false, interruption_diagnostique: null}).

test(a1_zero_necessaire_interrompue_est_admis, [forall(member(C, ["delai", "budget"]))]) :-
    doc_13_interrompu_avant_les_necessaires(C, 0, D), valide_apres_json(D, Es), assertion(C-Es == C-[]).
test(a1_le_nombre_de_necessaires_interrompues_reste_un_entier_non_negatif, [forall(member(N, [-1, "0", 0.0, null, true]))]) :-
    doc_13_interrompu_avant_les_necessaires("budget", 0, D0), maj([interruption_diagnostique, necessaires_interrompues], N, D0, D),
    valide(D, Es), assertion(N-Es \== N-[]), assertion(( member(erreur(C, _), Es), sub_atom(C, 0, _, _, interruption_diagnostique) )).
test(a1_la_completude_diagnostique_fausse_sans_diagnostic_n_est_pas_admise) :-
    % SPEC § 4 : interruption_diagnostique « nul si complet_diagnostic ; sinon {cause, necessaires_interrompues} » : complet_diagnostic faux
    % avec null, dans un document qui n'est pas en erreur, serait la complétude par vacuité que A-1 écarte
    doc_13_interrompu_avant_les_necessaires("delai", 0, D0), maj([interruption_diagnostique], null, D0, D), valide(D, Es),
    assertion(Es \== []), assertion(( member(erreur(C, _), Es), sub_atom(C, 0, _, _, interruption_diagnostique) )).
test(a1_la_baseline_est_true_et_null) :-
    doc_13(D), get_dict(complet_diagnostic, D, Cd), get_dict(interruption_diagnostique, D, Id), assertion(Cd == true), assertion(Id == null),
    valide_apres_json(D, Es), assertion(Es == []).
test(a1_la_baseline_avec_un_diagnostic_est_refusee) :-
    doc_13(D0), maj([interruption_diagnostique], _{cause: "budget", necessaires_interrompues: 0}, D0, D), valide(D, Es),
    assertion(Es \== []), assertion(( member(erreur(C, _), Es), sub_atom(C, 0, _, _, interruption_diagnostique) )).
test(a1_une_ligne_en_erreur_false_et_null_est_acceptee,
     [forall(member(C-Ch, ["id_manquant"-"id", "texte_absent"-"texte", "delai_depasse"-null, "erreur_interne"-null]))]) :-
    doc_13_en_erreur(C, Ch, D), valide_apres_json(D, Es), assertion(C-Es == C-[]).
test(a1_la_ligne_en_erreur_est_acceptee_en_1_3_avec_ses_champs_et_en_1_2_sans_eux) :-
    % témoin : la même ligne en 1.2 (sans les champs 1.3) est acceptée ; en 1.3 les champs figurent (A-1 : false / null)
    doc_13_en_erreur("id_manquant", "id", D13), del_dict(complet_diagnostic, D13, _, D1), del_dict(interruption_diagnostique, D1, _, D2),
    D12 = D2.put(protocole, "1.2"), valide(D12, Es12), assertion(Es12 == []), valide(D13, Es13), assertion(Es13 == []).

% --- la complétude décisionnelle garde son sens : `interruption` est celle de l'interruption décisionnelle ---
test(interruption_vaut_pour_le_decisionnel_un_diagnostic_interrompu_n_en_est_pas_une) :-
    % un document complet au sens décisionnel (complet: true) dont la Q_n d'un code est interrompue : interruption nulle, accepté ;
    doc_13_diagnostic_interrompu_valide(D), valide(D, Es), assertion(Es == []),
    assertion(get_dict(complet, D, true)), assertion(get_dict(interruption, D, null)).
test(un_code_complet_diagnostic_faux_n_est_pas_un_code_incomplet) :-
    % complet: true avec complet_diagnostic: false : accepté, sans raison budget_interrompu (la règle 1.2 « code incomplet <=> raison
    % budget_interrompu » ne vaut que pour le décisionnel)
    doc_13_diagnostic_interrompu_valide(D), get_dict(codes, D, [_, C2|_]), get_dict(raisons_non_etablissement, C2, Rs),
    assertion(\+ ( member(R, Rs), get_dict(code, R, "budget_interrompu") )), valide(D, Es), assertion(Es == []).
% négatif : un code complet: false dans un document complet reste refusé (règle existante, décisionnelle)
test(un_code_incomplet_rend_toujours_le_document_incomplet) :-
    doc_13_valide(D0), maj([codes, 1, complet], false, D0, D), valide(D, Es), assertion(Es \== []),
    assertion(( nomme(Es, 'codes/2/complet') ; nomme(Es, 'codes/2/usage/classe') ; nomme(Es, 'codes/2/raisons_non_etablissement') ; nomme(Es, 'codes/2/satisfaction/statut') )).

% --- la non-régression : 1.0, 1.1 et 1.2 restent contrôlés selon leur version ---
test(un_document_1_2_reste_valide) :-
    doc_13(D0), sans_champs_1_3(D0, D), assertion(get_dict(protocole, D, "1.2")), valide(D, Es), assertion(Es == []).
test(les_champs_de_la_1_3_sont_hors_de_la_forme_en_1_2) :-
    doc_13(D0), maj([protocole], "1.2", D0, D), valide(D, Es),
    assertion(nomme(Es, complet_diagnostic)), assertion(nomme(Es, interruption_diagnostique)),
    assertion(nomme(Es, 'codes/1/complet_diagnostic')), assertion(nomme(Es, 'codes/1/satisfaction/necessaire_etat')).
test(un_document_1_1_reste_valide_et_refuse_les_champs_de_la_1_2_et_de_la_1_3) :-
    doc_13(D0), sans_champs_1_3(D0, D12), en_1_1(D12, D11), valide(D11, Es), assertion(Es == []),
    maj([protocole], "1.1", D0, D1), valide(D1, Es1), assertion(nomme(Es1, complet_diagnostic)).
% SPEC § 4 : necessaire est null | true | false dans les trois versions ; en 1.3, I-F27-4 lie necessaire à necessaire_etat (SPEC § 4, § 5 :
% « absente » et « mal_formee » disent null ; « interrompue » : jamais false ; « calculee » : true ou false). Chaque valeur est donc
% écrite avec un necessaire_etat qui la permet (décision de l'orchestrateur sur l'ambiguïté A3 : le validateur contrôle cette cohérence).
test(la_necessaire_a_trois_valeurs_en_1_3_chacune_avec_un_etat_coherent,
     [forall(member(V-Etat-Cd, [true-"calculee"-true, false-"calculee"-true, null-"absente"-true, null-"mal_formee"-true,
                                null-"interrompue"-false, true-"interrompue"-false]))]) :-
    (   Cd == false -> doc_13_diagnostic_interrompu_valide(D0) ; doc_13_valide(D0) ),
    maj([codes, 1, satisfaction, necessaire_etat], Etat, D0, D1), maj([codes, 1, satisfaction, necessaire], V, D1, D2),
    maj([codes, 1, complet_diagnostic], Cd, D2, D),
    valide(D, Es), assertion(V-Etat-Es == V-Etat-[]).
% I-F27-4, côté refus : un necessaire incohérent avec necessaire_etat est refusé (erreur sur le code et sa satisfaction)
test(necessaire_incoherent_avec_l_etat_est_refuse,
     [forall(member(V-Etat, [true-"absente", false-"absente", true-"mal_formee", false-"mal_formee", false-"interrompue"]))]) :-
    (   Etat == "interrompue" -> doc_13_diagnostic_interrompu_valide(D0) ; doc_13_valide(D0) ),
    maj([codes, 1, satisfaction, necessaire_etat], Etat, D0, D1), maj([codes, 1, satisfaction, necessaire], V, D1, D),
    valide(D, Es), assertion(V-Etat-Es \== V-Etat-[]),
    assertion(( member(erreur(C, _), Es), sub_atom(C, 0, _, _, 'codes/2/satisfaction/') )).
% le témoin du refus : seul le necessaire change entre le document accepté et le document refusé
test(necessaire_incoherent_le_temoin_de_l_etat_interrompue) :-
    doc_13_diagnostic_interrompu_valide(D0),
    maj([codes, 1, satisfaction, necessaire], null, D0, Dn), valide(Dn, En), assertion(En == []),
    maj([codes, 1, satisfaction, necessaire], true, D0, Dt), valide(Dt, Et), assertion(Et == []),
    maj([codes, 1, satisfaction, necessaire], false, D0, Df), valide(Df, Ef), assertion(Ef \== []).

en_1_1(D0, D) :-
    maj([protocole], "1.1", D0, D1),
    foldl(retirer_1_2, [0, 1, 2], D1, D).
retirer_1_2(I, Da, Db) :- sup([codes, I, usage], Da, Dc), sup([codes, I, satisfaction, preuves, 0, appui_lexical], Dc, Db).

% --- le manifeste ---
manifeste_13(_{protocole: "1.3", raisonneur: "noyau-0.4", versions: V, entree: "e.jsonl", documents: 2, erreurs: 0, incomplets: 0,
               incomplets_diagnostiques: 0, lignes_vides: 0, codes: _{etabli: 1, conditionnel: 2}, duree_s: 1.5,
               couts_ms: _{chargement: 1.0, lecture: null, compilation: null, indexation: null, raisonnement: null, verification: null},
               sha256_sortie: "ab", codes_appui_lexical_direct_sans_appui_lexical: 0, codes_omis_par_usage: _{}}) :-
    versions_13(V0), V = V0.put(langues, _{texte: ["fr"], requete: ["fr"]}).
manifeste_13_valide(M) :- manifeste_13(M), protocole:valider_manifeste(M, Es), assertion(Es == []).
test(le_manifeste_1_3_conforme_est_accepte) :-
    manifeste_13(M), protocole:valider_manifeste(M, Es), assertion(Es == []),
    protocole:valider_manifeste(M.put(incomplets_diagnostiques, 1), Es1), assertion(Es1 == []).
test(incomplets_diagnostiques_est_un_entier_positif_ou_nul, [forall(member(V, [-1, "1", 1.5, null, true]))]) :-
    manifeste_13_valide(M), protocole:valider_manifeste(M.put(incomplets_diagnostiques, V), Es), assertion(V-Es \== V-[]),
    assertion(( member(erreur(C, _), Es), C == incomplets_diagnostiques )).
test(incomplets_diagnostiques_est_hors_de_la_forme_en_1_2) :-
    manifeste_13_valide(M0), M = M0.put(protocole, "1.2"), protocole:valider_manifeste(M, Es), assertion(Es \== []),
    assertion(( member(erreur(C, _), Es), C == incomplets_diagnostiques )).

:- end_tests(protocole_1_3).
