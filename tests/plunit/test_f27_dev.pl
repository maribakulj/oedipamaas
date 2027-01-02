/*  F-27 : le découplage de la condition nécessaire et de la complétude décisionnelle (protocole 1.3). Tests MINIMAUX de l'implémenteur,
    écrits d'après docs/INTEGRATION_NOYAU.md, « Protocole 1.3 » et la spécification de F-27 (annexe de codage.pl, ordre des calculs,
    traduction de sortie_noyau.pl, validateur de protocole.pl, champs de la ligne et du manifeste de oedipamaas.pl). Des tests indépendants,
    écrits d'après la spécification par un autre rôle, les complètent ailleurs.

    Sans donnée ni lecteur ni base : un index de requêtes compilées écrit ici, les K de test, un K d'essai vide pour la traduction.
      codage      l'annexe (Complet décisionnel ; Necessaire : un statut, aucune, mal_formee, interrompue(S)), l'ordre des calculs
                  (les suffisantes, leur vérification, PUIS les nécessaires), le refus des interruptions négatives (domain_error) ;
      sortie      necessaire / necessaire_etat / complet_diagnostic par code, la vérification non commencée qui garde sa nécessaire
                  (reclasser/3), le refus de l'ancien `incomplet`, diagnostic_des_codes/3 ;
      protocole   le document et le manifeste 1.3 : champs exigés, cohérences (I-F27-4), 1.2 inchangée ;
      commande    la séparation des retards suffisantes / nécessaires, la ligne écrite (interruption, interruption_diagnostique).
    INV-NEC (I-F27-6) : remplacer la nécessaire par aucune, par une nécessaire insatisfiable ou la faire interrompre ne change ni les
    statuts ni les preuves ni les exploitabilités (test métamorphique, sur un lot fixe).  */
:- use_module('../../oedipamaas/socle/requetes').
:- use_module(adaptation_04).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/sortie_noyau').
:- use_module('../../oedipamaas/socle/protocole').
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(connaissances_gen, []).
:- use_module(connaissances_essai).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- encoding(utf8).

:- consult(generateur_noyau).               % exigé par test_noyau_semantique
:- consult(test_noyau_semantique).          % graphe_cas/2

:- dynamic requetes_index:requete_compilee/8.

% ------------------------------------------------------------------------------------------------------------------
% L'index et le graphe d'essai. Les nécessaires sont variées : aucune (A), établie (D, F, M), mal formée (H), insatisfiable (J),
% et la suffisante : établissable (A, H, J, M), écartée (D), inconnue (F : sans_suffisante), mal formée (G).

entree('A', requete('A', type(v(x), lion)), aucune).
entree('D', requete('D', et([type(v(x), homme), nom(v(x), ['PIERRE'])])), requete('D', type(v(x), homme))).
entree('F', requete('F', type(v(x), tigre)), requete('F', type(v(x), felin))).
entree('G', requete('G', ou([type(v(x), lion)])), requete('G', type(v(x), lion))).
entree('H', requete('H', type(v(x), lionne)), requete('H', ou([type(v(x), lion)]))).
entree('J', requete('J', type(v(x), lionne)), requete('J', type(v(x), tigre))).
entree('M', requete('M', type(v(x), lionne)), requete('M', type(v(x), felin))).

% l'index avec la nécessaire de chaque entrée remplacée par Qn(N) (INV-NEC : tests métamorphiques)
index_f27 :- index_avec([]).
index_avec(Subst) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(entree(N, Su, Ne0),
           ( familles_d_essai:famille_de_l_index(classe, Su, Fam),
             (   memberchk(Mod, Subst), Mod = nec(Fn) -> call(Fn, N, Ne) ; Ne = Ne0 ),
             assertz(requetes_index:requete_compilee(N, essai, classe, Su, Ne, compilee, [], Fam)) )),
    codage:reindexer.

nec_aucune(_, aucune).
nec_insatisfiable(N, requete(N, type(v(x), inexistant_dans_le_graphe))).

graphe_f27(G) :-
    graphe_cas([entite(e1, lionne, p_1), entite(e2, homme, p_2), nom(n1, e2, pierre, p_3), neg(n1),
                entite(e3, homme, p_4), nom(n2, e3, girolamo, p_5), evenement(v1, tenir, p_6), role(v1, agent, e3)], G).

coder_f27(Opts, R) :-
    graphe_f27(G), adaptation_04:k04(connaissances_essai, [fr, essai], K),
    coder(essai, G, exhaustif, [k(K), normaliser(non)|Opts], R).

passee(T) :- get_time(N), T is N - 1.0.
lointaine(T) :- get_time(N), T is N + 3600.0.

annexe_de(R, N, C, Ne) :- memberchk(code(N, _, _, annexe(C, Ne)), R).
statut_de(R, N, S) :- memberchk(code(N, S, _, _), R).

% ce qui ne doit dépendre d'aucune nécessaire (INV-NEC) : pour chaque code, son statut, son détail (les preuves) et son complet
vue_decisionnelle(R, Vue) :- findall(N-(S-D-C), ( member(code(N, S, D, annexe(C, _)), R), S \== sans_suffisante ), Vue0), sort(Vue0, Vue).

% ------------------------------------------------------------------------------------------------------------------
:- begin_tests(f27_codage, [setup(index_f27)]).

test(annexe_en_calcul_complet) :-
    coder_f27([], R),
    forall(member(code(_, _, _, annexe(C, _)), R), assertion(C == complet)),
    annexe_de(R, 'A', _, NA), assertion(NA == aucune),
    annexe_de(R, 'D', _, ND), assertion(ND == etablie),
    annexe_de(R, 'F', _, NF), assertion(NF == etablie), statut_de(R, 'F', SF), assertion(SF == sans_suffisante),
    annexe_de(R, 'H', _, NH), assertion(NH == mal_formee),                       % non calculée : pas une interruption
    annexe_de(R, 'J', CJ, NJ), assertion(CJ == complet), assertion(NJ == inconnue),
    annexe_de(R, 'G', CG, _), assertion(CG == complet).

test(aucune_annexe_n_est_interrompue_en_calcul_complet) :-
    coder_f27([], R), assertion(\+ ( member(code(_, _, _, annexe(_, interrompue(_))), R) )).

test(echeance_lointaine_ne_change_rien) :-
    lointaine(T), coder_f27([], R0), coder_f27([echeance(T)], R1), assertion(R0 == R1).

test(echeance_passee_suffisante_incomplete_necessaire_interrompue) :-
    passee(T), coder_f27([echeance(T)], R),
    forall(member(code(N, S, D, annexe(C, Ne)), R),
           (   N == 'G' -> assertion(C == complet), assertion(Ne == interrompue(incomplet)), assertion(S == suffisante_mal_formee)
           ;   assertion(C == incomplet), assertion(S == incomplet), assertion(D == [temps_depasse]),
               assertion(memberchk(Ne, [aucune, mal_formee, interrompue(incomplet)]))
           )),
    annexe_de(R, 'A', _, NA), assertion(NA == aucune),
    annexe_de(R, 'H', _, NH), assertion(NH == mal_formee),                        % une nécessaire mal formée n'est pas interrompue
    annexe_de(R, 'J', _, NJ), assertion(NJ == interrompue(incomplet)).

% la nécessaire seule est interrompue (un calcul simulé : la même réponse que le noyau rend sous échéance) : le code garde statut, preuves, complet
test(necessaire_seule_interrompue_ne_change_ni_statut_ni_preuves, [setup(mock_lot_diagnostique(interrompre_sans_conclusion)), cleanup(retirer_mock)]) :-
    coder_f27([], R1),
    retirer_mock, coder_f27([], R0),
    vue_decisionnelle(R0, V0), vue_decisionnelle(R1, V1), assertion(V0 == V1),
    forall(member(code(N, _, _, annexe(C, Ne)), R1),
           (   memberchk(N, ['A']) -> assertion(Ne == aucune)
           ;   N == 'H' -> assertion(Ne == mal_formee)
           ;   assertion(C == complet), assertion(Ne == interrompue(incomplet)) )),
    mock_lot_diagnostique(interrompre_sans_conclusion).

test(necessaire_interrompue_apres_une_conclusion_positive, [setup(mock_lot_diagnostique(interrompre_apres_etablie)), cleanup(retirer_mock)]) :-
    coder_f27([], R),
    annexe_de(R, 'J', C, Ne), assertion(C == complet), assertion(Ne == interrompue(etablie)).

% D32 : un calcul interrompu ne conclut jamais négativement : interrompue(ecartee) est une erreur, pas un repli
test(interrompue_d_un_autre_statut_est_un_domain_error, [setup(mock_lot_diagnostique(interrompre_en_ecartee)), cleanup(retirer_mock)]) :-
    catch(coder_f27([], _), error(domain_error(D, S), _), true),
    assertion(D == statut_de_la_necessaire_interrompue), assertion(S == ecartee).

% l'ordre des calculs (§ 3.2 de la spécification) : le lot des suffisantes, la vérification de leurs preuves, PUIS le lot des nécessaires
test(l_ordre_est_suffisantes_verification_necessaires, [setup(installer_trace), cleanup(retirer_trace)]) :-
    nb_setval(f27_trace, []),
    coder_f27([], _), nb_getval(f27_trace, T0), reverse(T0, Trace),
    assertion(Trace \== []),
    Trace = [Premier|_], assertion(Premier == lot(decisionnel)),
    last(Trace, Dernier), assertion(Dernier == lot(diagnostique)),
    assertion(\+ ( append(_, [lot(diagnostique)|Apres], Trace), memberchk(verification, Apres) )),
    assertion(memberchk(verification, Trace)),
    findall(x, member(lot(diagnostique), Trace), Ds), length(Ds, 1).

test(lot_en_cours_est_decisionnel_hors_du_lot_des_nececessaires) :-
    lot_en_cours(N), assertion(N == decisionnel).

% INV-NEC (I-F27-6), métamorphique : aucune nécessaire, une nécessaire insatisfiable, la nécessaire interrompue : mêmes statuts, preuves, complet
test(inv_nec_les_nécessaires_ne_changent_aucune_vue_decisionnelle) :-
    coder_f27([], R0), vue_decisionnelle(R0, V0),
    index_avec([nec(nec_aucune)]), coder_f27([], R1), vue_decisionnelle(R1, V1),
    index_avec([nec(nec_insatisfiable)]), coder_f27([], R2), vue_decisionnelle(R2, V2),
    passee(T), index_f27, coder_f27([echeance(T)], R3), vue_decisionnelle(R3, V3),
    index_f27,
    assertion(V0 == V1), assertion(V0 == V2),
    % sous échéance, la suffisante est elle-même interrompue : seule la vue décisionnelle des codes à suffisante terminée est comparable
    forall(( member(N-(S-_-complet), V3) ), assertion(memberchk(N-(S-_-complet), V0))).

:- end_tests(f27_codage).

% ------------------------------------------------------------------------------------------------------------------
% Des simulations de la nécessaire interrompue : le lot des nécessaires (lot_en_cours(diagnostique)) rend ce que le noyau rend sous échéance

:- dynamic mock_actif/0.
mock_lot_diagnostique(Mode) :-
    retirer_mock, index_f27, assertz(mock_actif),
    wrap_predicate(satisfaction:satisfaire_lot(K, G, Qs, Os, Rs), f27_mock, W,
                   user:lot_simule(Mode, K, G, Qs, Os, Rs, W)).
retirer_mock :- retractall(mock_actif), nb_setval(f27_dans_mock, false), ( catch(unwrap_predicate(satisfaction:satisfaire_lot/5, f27_mock), _, true) -> true ; true ).
% le lot des nécessaires est calculé pour de vrai (une requête mal formée reste mal_formee), puis chaque résultat bien formé est remplacé par
% celui que le noyau rendrait si l'échéance tombait pendant ce calcul
lot_simule(Mode, K, G, Qs, Os, Rs, W) :-
    (   codage:lot_en_cours(diagnostique), \+ nb_current(f27_dans_mock, true)
    ->  nb_setval(f27_dans_mock, true),
        setup_call_cleanup(true, satisfaction:satisfaire_lot(K, G, Qs, Os, Rs0), nb_setval(f27_dans_mock, false)),
        maplist(resultat_simule(Mode), Rs0, Rs)
    ;   call(W)
    ).
resultat_simule(_, Id-mal_formee(Es), Id-mal_formee(Es)) :- !.
resultat_simule(interrompre_sans_conclusion, Id-_, Id-resultat(incomplet, [temps_depasse], incomplet)).
resultat_simule(interrompre_apres_etablie, Id-_, Id-R) :- ( Id == 'J' -> R = resultat(etablie, [], incomplet) ; R = resultat(incomplet, [temps_depasse], incomplet) ).
resultat_simule(interrompre_en_ecartee, Id-_, Id-resultat(ecartee, [], incomplet)).

% la trace des événements : les lots (décisionnel ou diagnostique) et les vérifications
installer_trace :-
    retirer_trace, index_f27,
    wrap_predicate(satisfaction:satisfaire_lot(_, _, _, _, _), f27_trace_lot, W1,
                   ( codage:lot_en_cours(N), noter(lot(N)), call(W1) )),
    wrap_predicate(verificateur:verifier(_, _, _, _, _, _), f27_trace_verif, W2, ( noter(verification), call(W2) )).
retirer_trace :-
    forall(member(M:P-Id, [satisfaction:satisfaire_lot/5-f27_trace_lot, verificateur:verifier/6-f27_trace_verif]),
           ( catch(unwrap_predicate(M:P, Id), _, true) -> true ; true )).
noter(E) :- ( nb_current(f27_trace, L) -> true ; L = [] ), nb_setval(f27_trace, [E|L]).

% ------------------------------------------------------------------------------------------------------------------
% La traduction : un K d'essai sans aucun fait ; les preuves sont synthétiques

:- dynamic k_f27:sens/4, k_f27:exhaustif/1, k_f27:inclus/2, k_f27:fondement/2.
k_f27:version(f27_essai).

kc(kctx(k_f27, "f27-essai", "normal")).

inscrire(N) :-
    (   requetes_index:requete_compilee(N, fr, _, _, _, _, _, _) -> true
    ;   familles_d_essai:famille_de_l_index(classe, type(v(x), a), Fam),
        assertz(requetes_index:requete_compilee(N, fr, classe, requete(N, type(v(x), a)), aucune, compilee, [], Fam))
    ).
preuve_f27(Id, preuve(Id, [noyau(n), connaissances(c), graphe(g), langues(fr, fr)], r, [v(x)-Id], [], [])).

vers(Codes, Vds, Js, Res) :-
    forall(member(code(N, _, _, _), Codes), inscrire(N)),
    kc(KC), sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], Vds), Codes, KC, Res), Res = sortie(Js, _, _, _).
vers1(Code, Vds, J) :- vers([Code], Vds, [J], _).
% les lignes écrites sont en 1.9 : la traduction avec la source des témoins, celle de la commande
source_f27(G, source(G, "texte", "a")) :- G = [texte("a"), doc(fr, description)].
vers19(Codes, Vds, Res) :-
    forall(member(code(N, _, _, _), Codes), inscrire(N)),
    kc(KC), source_f27(_, Source), sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], Vds), Codes, KC, Source, Res).

:- begin_tests(f27_sortie).

test(la_table_de_la_necessaire, [forall(member(Ne-(Val-Etat-Diag),
        [ aucune-(null-"absente"-true), mal_formee-(null-"mal_formee"-true),
          etablie-(true-"calculee"-true), etablie_sous_hypotheses-(true-"calculee"-true),
          ecartee-(false-"calculee"-true), contradictoire-(false-"calculee"-true), non_certifiee-(false-"calculee"-true),
          inconnue-(false-"calculee"-true),
          interrompue(incomplet)-(null-"interrompue"-false), interrompue(etablie)-(true-"interrompue"-false),
          interrompue(etablie_sous_hypotheses)-(true-"interrompue"-false) ]))]) :-
    vers1(code(f27_a, non_certifie, [[v(x)-e]], annexe(complet, Ne)), [], J),
    assertion(J.satisfaction.necessaire == Val), assertion(J.satisfaction.necessaire_etat == Etat),
    assertion(J.complet_diagnostic == Diag), assertion(J.complet == true),
    % I-F27-4 : jamais necessaire: false avec « interrompue »
    assertion(\+ ( J.satisfaction.necessaire_etat == "interrompue", J.satisfaction.necessaire == false )).

test(l_ancien_incomplet_et_les_interruptions_negatives_sont_refuses,
     [forall(member(Ne, [incomplet, interrompue(ecartee), interrompue(inconnue), interrompue(contradictoire), interrompue(non_certifiee), interrompue(zzz), zzz]))]) :-
    inscrire(f27_a),
    kc(KC),
    catch(sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, []), [code(f27_a, non_certifie, [[v(x)-e]], annexe(complet, Ne))], KC, _),
          error(domain_error(_, _), _), Err = oui),
    assertion(Err == oui).

% la nécessaire interrompue ne change ni l'exploitabilité ni les raisons : un code établi complet reste exploitable ; aucune raison n'est ajoutée
test(une_necessaire_interrompue_n_ote_pas_l_exploitabilite_ni_n_ajoute_de_raison) :-
    preuve_f27(p1, P), variant_sha1(P, H),
    vers1(code(f27_e, etabli, [P], annexe(complet, etablie)), [H-"accepte"], J0),
    vers1(code(f27_e, etabli, [P], annexe(complet, interrompue(incomplet))), [H-"accepte"], J1),
    assertion(J0.exploitabilite =@= J1.exploitabilite), assertion(J1.exploitabilite.exploitable == true),
    assertion(J1.raisons_non_etablissement == []),
    assertion(J1.satisfaction.statut == J0.satisfaction.statut), assertion(J1.satisfaction.preuves =@= J0.satisfaction.preuves),
    assertion(J1.complet == true), assertion(J1.complet_diagnostic == false), assertion(J0.complet_diagnostic == true).

test(un_code_non_etabli_a_une_necessaire_interrompue_sans_budget_interrompu) :-
    vers1(code(f27_c, non_certifie, [[v(x)-e]], annexe(complet, interrompue(incomplet))), [], J),
    get_dict(raisons_non_etablissement, J, Rs), assertion(\+ ( member(R, Rs), get_dict(code, R, "budget_interrompu") )).

% un code incomplet (suffisante interrompue) dit lui aussi sa nécessaire en 1.3, et porte budget_interrompu
test(un_code_incomplet_dit_sa_necessaire) :-
    vers1(code(f27_i, incomplet, [temps_depasse], annexe(incomplet, etablie)), [], J),
    assertion(J.satisfaction.necessaire == true), assertion(J.satisfaction.necessaire_etat == "calculee"),
    assertion(J.complet == false), assertion(J.complet_diagnostic == true),
    get_dict(raisons_non_etablissement, J, Rs), assertion(( member(R, Rs), get_dict(code, R, "budget_interrompu") )).

% la vérification non commencée (reclasser/3) : le code devient incomplet mais garde sa nécessaire telle que calculée
test(la_verification_non_commencee_garde_la_necessaire) :-
    preuve_f27(p1, P), variant_sha1(P, H),
    vers1(code(f27_r, rejete_par_le_verificateur, [P], annexe(complet, etablie)), [H-"non_verifie"], J),
    assertion(J.satisfaction.statut == "incomplet"), assertion(J.complet == false),
    assertion(J.satisfaction.necessaire == true), assertion(J.satisfaction.necessaire_etat == "calculee"),
    assertion(J.exploitabilite.exploitable == false).

test(le_document_est_decisionnellement_complet_malgre_une_necessaire_interrompue) :-
    preuve_f27(p1, P), variant_sha1(P, H),
    vers([code(f27_e, etabli, [P], annexe(complet, interrompue(incomplet))), code(f27_s, sans_suffisante, [], annexe(complet, interrompue(incomplet)))],
         [H-"accepte"], Js, sortie(_, _, SS, Complet)),
    assertion(Complet == true), assertion(SS == ["f27_s"]), length(Js, 1),
    Js = [J], assertion(J.exploitabilite.exploitable == true).

test(diagnostic_des_codes) :-
    diagnostic_des_codes([], D0, N0), assertion(D0-N0 == true-0),
    diagnostic_des_codes([code(a, etabli, [], annexe(complet, etablie)), code(b, sans_suffisante, [], annexe(complet, aucune))], D1, N1), assertion(D1-N1 == true-0),
    diagnostic_des_codes([code(a, etabli, [], annexe(complet, interrompue(etablie))), code(b, sans_suffisante, [], annexe(incomplet, interrompue(incomplet))),
                          code(c, etabli, [], annexe(complet, mal_formee))], D2, N2), assertion(D2-N2 == false-2),
    catch(diagnostic_des_codes([pas_un_code], _, _), error(domain_error(codes_du_noyau, _), _), Err = oui), assertion(Err == oui).

:- end_tests(f27_sortie).

% ------------------------------------------------------------------------------------------------------------------
% Le validateur : un document 1.3 écrit à la main (un code non certifié, sa nécessaire calculée), ses mutations, la 1.2 inchangée

code13(_{notation: "f27_a",
         satisfaction: _{statut: "non_certifie", necessaire: false, necessaire_etat: "calculee", preuves: []},
         compilation: _{statut: "compilee", raisons: []},
         qualification: _{k: "k-1", famille_justifiee: false, connaissances_non_attestees: [], connaissances_contestees: [], postulats: []},
         exploitabilite: _{exploitable: false, raison: "non_certifie"},
         hypotheses: [], complet: true, complet_diagnostic: true,
         raisons_non_etablissement: [ _{code: "modalite", disponible: false, detail: "non fournie"}, _{code: "alternative", disponible: false, detail: "non fournie"},
                                      _{code: "portee", disponible: false, detail: "non fournie"}, _{code: "ambigu", disponible: false, detail: "non fournie"} ],
         usage: _{classe: "hors_usage", appui_lexical: null, raison: "règle 4 : statut non_certifie", nature: "presentation"}}).

versions13(_{moteur: "1.3.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
             reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000, delai_doux: "noyau"},
             k_mode: _{mode: "attestees_seules", options: [], usage: "normal"}, langues: _{texte: "fr", requete: "fr"}}).
versions13_manifeste(V) :- versions13(V0), V = V0.put(langues, _{texte: ["fr"], requete: ["fr"]}).
% la forme de la 1.5 (D0-b, D-r) : versions.marqueurs_recit {version, empreinte} (la commande l'ajoute) et `lecture` {genre, ancrage, strict} (traiter_un_noyau/6 l'ajoute)
versions15(V) :- versions13(V0), V = V0.put(marqueurs_recit, _{version: 1, empreinte: "sha256:0000000000000000000000000000000000000000000000000000000000000000"}).
% la forme de la 1.8 (deux modes), que la commande écrit : la 1.5 plus versions.k_rangs (1.7) et versions.second_rang (1.8)
versions18(V) :- versions15(V0), V = V0.put(_{k_rangs: "absents", second_rang: "sans_objet"}).
% la forme de la 1.9, que la commande écrit : la 1.8 plus versions.politique (la politique chargée, empreinte calculée)
versions19(V) :- versions18(V0), sortie_noyau:politique_du_noyau(P), V = V0.put(politique, P).
lecture15(L0, L) :- L = L0.put(lecture, _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0}).

doc13(_{protocole: "1.3", document: "d1", raisonneur: "noyau-0.4",
        qualification: "noyau 0.4, non qualifié pour la production ; aucune famille justifiée",
        versions: V, complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
        codes: [C], ecartes: [], diagnostic: null,
        couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, erreur: null}) :-
    code13(C), versions13(V).

maj(P, V, D0, D) :- maj_(P, V, D0, D).
maj_([K], V, D0, D) :- !, ( is_dict(D0) -> put_dict(K, D0, V, D) ; nth1(K, D0, _, R), nth1(K, D, V, R) ).
maj_([K|Ks], V, D0, D) :- ( is_dict(D0) -> get_dict(K, D0, X0) ; nth1(K, D0, X0) ), maj_(Ks, V, X0, X),
    ( is_dict(D0) -> put_dict(K, D0, X, D) ; nth1(K, D0, _, R), nth1(K, D, X, R) ).
sup([K], D0, D) :- !, del_dict(K, D0, _, D).
sup([K|Ks], D0, D) :- ( is_dict(D0) -> get_dict(K, D0, X0) ; nth1(K, D0, X0) ), sup(Ks, X0, X),
    ( is_dict(D0) -> put_dict(K, D0, X, D) ; nth1(K, D0, _, R), nth1(K, D, X, R) ).
valide(D, Es) :- protocole:valider_sortie(D, Es).
nomme(Es, Ch) :- member(erreur(Ch, _), Es), !.

:- begin_tests(f27_protocole).

test(la_commande_ecrit_la_1_11_et_les_versions_anterieures_restent_connues) :-         % la 1.10 (identité, catégories) s'ajoute
    version_protocole(V), assertion(V == "1.11"), versions_protocole(Vs), assertion(Vs == ["1.0", "1.1", "1.2", "1.3", "1.4", "1.5", "1.6", "1.7", "1.8", "1.9", "1.10", "1.11"]).

test(le_document_1_3_conforme_est_accepte) :- doc13(D), valide(D, Es), assertion(Es == []).

test(chaque_champ_1_3_est_obligatoire, [forall(member(P, [[complet_diagnostic], [interruption_diagnostique], [codes, 1, complet_diagnostic],
                                                          [codes, 1, satisfaction, necessaire_etat]]))]) :-
    doc13(D0), sup(P, D0, D), valide(D, Es), assertion(Es \== []).

test(les_champs_1_3_sont_refuses_dans_un_document_1_2, [forall(member(K, [complet_diagnostic, interruption_diagnostique,
                                                                        'codes/1/complet_diagnostic', 'codes/1/satisfaction/necessaire_etat']))]) :-
    doc13(D0), maj([protocole], "1.2", D0, D1), valide(D1, Es), assertion(nomme(Es, K)).

test(la_necessaire_etat_est_une_liste_fermee) :-
    doc13(D0), maj([codes, 1, satisfaction, necessaire_etat], "inconnue", D0, D), valide(D, Es), assertion(nomme(Es, 'codes/1/satisfaction/necessaire_etat')).

% I-F27-4
test(necessaire_etat_et_valeur_coherents, [forall(member(Et-Ne-Cd, [ "absente"-true-true, "absente"-false-true, "mal_formee"-true-true, "calculee"-null-true,
                                                                    "interrompue"-false-false, "interrompue"-true-true, "calculee"-true-false ]))]) :-
    doc13(D0), maj([codes, 1, satisfaction, necessaire_etat], Et, D0, D1), maj([codes, 1, satisfaction, necessaire], Ne, D1, D2),
    maj([codes, 1, complet_diagnostic], Cd, D2, D3),
    ( Cd == false -> maj([complet_diagnostic], false, D3, D4), maj([interruption_diagnostique], _{cause: "delai", necessaires_interrompues: 1}, D4, D) ; D = D3 ),
    valide(D, Es), assertion(Es \== []).

test(une_necessaire_interrompue_sans_conclusion_est_acceptee) :-
    doc13(D0), maj([codes, 1, satisfaction, necessaire_etat], "interrompue", D0, D1), maj([codes, 1, satisfaction, necessaire], null, D1, D2),
    maj([codes, 1, complet_diagnostic], false, D2, D3), maj([complet_diagnostic], false, D3, D4),
    maj([interruption_diagnostique], _{cause: "budget", necessaires_interrompues: 1}, D4, D),
    valide(D, Es), assertion(Es == []),
    % complet reste vrai (décisionnel) : le document n'a ni interruption ni code incomplet
    assertion(D.complet == true), assertion(D.interruption == null).

test(complet_diagnostic_du_document_et_interruption_diagnostique_sont_lies) :-
    doc13(D0),
    maj([complet_diagnostic], false, D0, D1), valide(D1, Es1), assertion(Es1 \== []),           % faux sans interruption_diagnostique
    maj([interruption_diagnostique], _{cause: "delai", necessaires_interrompues: 1}, D0, D2), valide(D2, Es2), assertion(Es2 \== []),   % vrai avec
    % un document complet (décisionnel) dont la complétude diagnostique manque a au moins une nécessaire interrompue : 0 est refusé
    maj([complet_diagnostic], false, D0, D3), maj([interruption_diagnostique], _{cause: "delai", necessaires_interrompues: 0}, D3, D4),
    valide(D4, Es4), assertion(Es4 \== []),
    maj([interruption_diagnostique], _{cause: "delai", necessaires_interrompues: 1}, D3, D5), valide(D5, Es5), assertion(Es5 == []).   % sans_suffisante : un code non écrit

test(un_code_dont_la_necessaire_est_interrompue_rend_le_document_incomplet_au_sens_diagnostique) :-
    doc13(D0), maj([codes, 1, satisfaction, necessaire_etat], "interrompue", D0, D1), maj([codes, 1, satisfaction, necessaire], null, D1, D2),
    maj([codes, 1, complet_diagnostic], false, D2, D3), valide(D3, Es), assertion(Es \== []).

test(l_interruption_diagnostique_a_une_cause_de_la_liste_et_un_compte, [forall(member(I, [_{cause: "x", necessaires_interrompues: 1},
                                                                                         _{cause: "delai", necessaires_interrompues: -1},
                                                                                         _{cause: "delai"}, _{necessaires_interrompues: 1},
                                                                                         _{cause: "delai", necessaires_interrompues: 1, en_trop: 1}]))]) :-
    doc13(D0), maj([complet_diagnostic], false, D0, D1), maj([interruption_diagnostique], I, D1, D), valide(D, Es), assertion(Es \== []).

% la raison budget_interrompu ne vient que de l'interruption décisionnelle (1.3) : un code complet ne la porte pas
test(un_code_complet_ne_porte_pas_budget_interrompu) :-
    doc13(D0), get_dict(codes, D0, [C]), get_dict(raisons_non_etablissement, C, Rs),
    maj([codes, 1, raisons_non_etablissement], [_{code: "budget_interrompu", disponible: true, detail: _{budget: 5}}|Rs], D0, D),
    valide(D, Es), assertion(Es \== []).

test(un_document_en_erreur_1_3) :-
    D = _{protocole: "1.3", document: "d1", erreur: _{code: "texte_absent", champ: "texte", message: "aucun texte"}},
    valide(D, Es), assertion(Es == []),
    D1 = D.put(_{complet: false, complet_diagnostic: false, interruption: null, interruption_diagnostique: null}), valide(D1, Es1), assertion(Es1 == []),
    D2 = D.put(complet_diagnostic, true), valide(D2, Es2), assertion(Es2 \== []).

% 1.0 à 1.2 inchangées : un document 1.3 privé des champs 1.3 et du `usage` est un 1.1 conforme ; avec `usage`, un 1.2 conforme
test(le_document_1_3_prive_de_ses_champs_est_un_document_1_2_conforme) :-
    doc13(D0), sup([complet_diagnostic], D0, D1), sup([interruption_diagnostique], D1, D2), sup([codes, 1, complet_diagnostic], D2, D3),
    sup([codes, 1, satisfaction, necessaire_etat], D3, D4), maj([protocole], "1.2", D4, D), valide(D, Es), assertion(Es == []).

manifeste13(_{protocole: "1.3", raisonneur: "noyau-0.4", versions: V, entree: "e.jsonl", documents: 3, erreurs: 0, incomplets: 1, incomplets_diagnostiques: 1,
              lignes_vides: 0, codes: _{etabli: 1}, duree_s: 1.5,
              couts_ms: _{chargement: 1.0, lecture: null, compilation: null, indexation: null, raisonnement: null, verification: null},
              sha256_sortie: "ab", codes_appui_lexical_direct_sans_appui_lexical: 0, codes_omis_par_usage: _{}}) :-
    versions13_manifeste(V).

test(le_manifeste_1_3) :-
    manifeste13(M), protocole:valider_manifeste(M, Es), assertion(Es == []),
    del_dict(incomplets_diagnostiques, M, _, M1), protocole:valider_manifeste(M1, Es1), assertion(Es1 \== []),
    M2 = M.put(incomplets_diagnostiques, 3), protocole:valider_manifeste(M2, Es2), assertion(Es2 \== []),          % 1 + 3 > 3 documents
    M3 = M.put(incomplets_diagnostiques, -1), protocole:valider_manifeste(M3, Es3), assertion(Es3 \== []),
    M4 = M.put(protocole, "1.2"), protocole:valider_manifeste(M4, Es4), assertion(nomme(Es4, incomplets_diagnostiques)).    % champ hors de la forme 1.2

:- end_tests(f27_protocole).

% ------------------------------------------------------------------------------------------------------------------
% La commande (oedipamaas.pl) : les retards séparés, les champs de la ligne

:- begin_tests(f27_commande).

test(les_retards_sont_separes_entre_suffisantes_et_necessaires, [setup(installer_retards), cleanup(retirer_retards)]) :-
    oedipamaas:remettre_couts,
    passee(T), coder_f27([echeance(T)], _),
    nb_getval(ids_en_retard, S), nb_getval(ids_en_retard_necessaires, N),
    msort(S, Ss), msort(N, Ns),
    % toutes les suffisantes bien formées sont interrompues ; les nécessaires bien formées aussi (G : suffisante mal formée, H : nécessaire mal formée)
    assertion(Ss == ['A', 'D', 'F', 'H', 'J', 'M']), assertion(Ns == ['D', 'F', 'G', 'J', 'M']).

test(sans_echeance_aucun_retard, [setup(installer_retards), cleanup(retirer_retards)]) :-
    oedipamaas:remettre_couts, coder_f27([], _),
    nb_getval(ids_en_retard, S), nb_getval(ids_en_retard_necessaires, N), assertion(S == []), assertion(N == []).

test(une_necessaire_seule_en_retard_ne_donne_pas_de_cause_decisionnelle, [setup(installer_retards_et_mock), cleanup(retirer_retards_et_mock)]) :-
    oedipamaas:remettre_couts, coder_f27([], R),
    nb_getval(ids_en_retard, S), nb_getval(ids_en_retard_necessaires, N),
    assertion(S == []), assertion(N \== []),
    forall(member(code(_, _, _, annexe(C, _)), R), assertion(C == complet)).

test(interruption_diagnostique_de_la_commande) :-
    Codes0 = [code(a, etabli, [], annexe(complet, etablie)), code(b, non_certifie, [], annexe(complet, interrompue(incomplet))),
              code(c, sans_suffisante, [], annexe(complet, interrompue(etablie)))],
    oedipamaas:interruption_diagnostique(Codes0, [b], D1, I1), assertion(D1 == false), assertion(I1.cause == "delai"), assertion(I1.necessaires_interrompues == 2),
    oedipamaas:interruption_diagnostique(Codes0, [], D2, I2), assertion(D2 == false), assertion(I2.cause == "budget"), assertion(I2.necessaires_interrompues == 2),
    oedipamaas:interruption_diagnostique([code(a, etabli, [], annexe(complet, etablie))], [], D3, I3), assertion(D3 == true), assertion(I3 == null).

% la ligne écrite d'un document complet au sens décisionnel dont une nécessaire est interrompue : complet vrai, interruption nulle,
% interruption_diagnostique dite, ecartes et sans_suffisante non nuls ; et la ligne est conforme au validateur
test(la_ligne_d_un_document_diagnostiquement_incomplet, [setup(famille_f_justifiee), cleanup(retirer_famille_f)]) :-
    % la ligne écrite est en 1.9 : ses preuves portent leurs témoins (la traduction avec source, celle de la commande) ; la preuve
    % d'essai cite donc l'empreinte du graphe de cette source
    source_f27(G, _), satisfaction:empreinte(G, HG),
    preuve_f27(p1, preuve(Id, [N1, K1, graphe(g), Lg], Rg, S, Js0, Hs)), P = preuve(Id, [N1, K1, graphe(HG), Lg], Rg, S, Js0, Hs),
    variant_sha1(P, H),
    Codes = [code(f27_e, etabli, [P], annexe(complet, interrompue(incomplet))), code(f27_s, sans_suffisante, [], annexe(complet, interrompue(incomplet)))],
    vers19(Codes, [H-"accepte"], sortie(Js, Ecartes, SS, Complet)),
    oedipamaas:interruption_diagnostique(Codes, [f27_e], CD, ID),
    versions19(V0), Vs = V0,
    Doc = _{id: "d1", options: _{}},
    oedipamaas:document_du_calcul(_, Vs, Doc, ok(Js, Ecartes, SS, Complet, "budget", "satisfaction", [], CD, ID), 30000, lecture,
                                  _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, true, L),
    assertion(L.protocole == "1.11"), assertion(L.complet == true), assertion(L.interruption == null),
    assertion(L.complet_diagnostic == false), assertion(L.interruption_diagnostique.cause == "delai"),
    assertion(L.interruption_diagnostique.necessaires_interrompues == 2),
    assertion(L.ecartes == []), assertion(L.diagnostic.sans_suffisante == ["f27_s"]),
    lecture15(L, L15), oedipamaas:atom_json_dict_ecrit(L15, L1), valide(L1, Es), assertion(Es == []).

% la ligne d'un document décisionnellement interrompu : interruption et listes nulles, comme avant ; sa nécessaire reste dite
test(la_ligne_d_un_document_decisionnellement_incomplet) :-
    Codes = [code(f27_i, incomplet, [temps_depasse], annexe(incomplet, interrompue(incomplet)))],
    vers19(Codes, [], sortie(Js, Ecartes, SS, Complet)), assertion(Complet == false),
    oedipamaas:interruption_diagnostique(Codes, [f27_i], CD, ID),
    Doc = _{id: "d1", options: _{}}, versions19(Vs),
    oedipamaas:document_du_calcul(_, Vs, Doc, ok(Js, Ecartes, SS, Complet, "delai", "satisfaction", [], CD, ID), 30000, satisfaction,
                                  _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, true, L),
    assertion(L.complet == false), assertion(L.interruption.cause == "delai"), assertion(L.interruption.phase == "satisfaction"),
    assertion(L.ecartes == null), assertion(L.diagnostic.sans_suffisante == null),
    assertion(L.complet_diagnostic == false), assertion(L.interruption_diagnostique.cause == "delai"),
    lecture15(L, L15), oedipamaas:atom_json_dict_ecrit(L15, L1), valide(L1, Es), assertion(Es == []).

test(une_ligne_en_erreur_est_conforme_en_1_3) :-
    versions19(Vs), Ctx = _{raisonneur: noyau},
    oedipamaas:ligne_en_erreur(Ctx, Vs, "d1", texte_absent, texte, "aucun texte", L),
    assertion(L.complet == false), assertion(L.complet_diagnostic == false), assertion(L.interruption_diagnostique == null),
    oedipamaas:atom_json_dict_ecrit(L, L1), valide(L1, Es), assertion(Es == []).

:- end_tests(f27_commande).

installer_retards :-
    retirer_retards, index_f27,
    wrap_predicate(satisfaction:satisfaire_lot(_, _, _, _, Rs), retards_requetes, W, oedipamaas:noter_retards(Rs, W)).
retirer_retards :- ( catch(unwrap_predicate(satisfaction:satisfaire_lot/5, retards_requetes), _, true) -> true ; true ).
installer_retards_et_mock :-
    mock_lot_diagnostique(interrompre_sans_conclusion),
    wrap_predicate(satisfaction:satisfaire_lot(_, _, _, _, Rs), retards_requetes, W, oedipamaas:noter_retards(Rs, W)).
retirer_retards_et_mock :- retirer_retards, retirer_mock.
% les requêtes d'essai installées sont approuvées le temps du test : un code établi n'écrit alors aucune erreur de cohérence (I3)
% depuis la 1.10 (VER-26), la traduction lit les versions du libellé d'un code dont la famille est justifiée : chaque notation d'essai a
% son libellé dans la langue de la traduction (fr), et l'absence de registre des défauts est déclarée (libelles_d_essai.pl)
famille_f_justifiee :-
    retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
    libelle_d_essai(f27_e, fr), libelle_d_essai(f27_s, fr).
retirer_famille_f :- retractall(codage:familles_justifiees(_)).
