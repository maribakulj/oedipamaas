:- encoding(utf8).
/*  Tests unitaires minimaux du module oedipamaas/socle/alias_refutes.pl et de ses raccords (garde C_E ; SPEC_CE, §§ 2, 3, 5 ;
    docs/USAGES_SORTIE.md, « C_E »). Les tests d'acceptation (A1 à A5) sont écrits à part, d'après la spécification.
    Ici : les alias réfutés d'un K, le module K⁻ (même interface, alias/2 filtré, mémoïsation, invalidation), le rendu de R (sans troncature), les
    cinq qualifications d'un code, les raisons d'exploitabilité/12 et leur ordre, le raccord de la commande (verdicts sous K⁻ notés sans
    écraser ceux de K, ni repasser par l'enveloppe), et la sortie identique sur un K sans alias réfuté.
    Le résultat attendu est écrit à la main d'après la spécification (jamais d'après une sortie du moteur). Aucune base, aucune donnée :
    des K de test en mémoire (tests/plunit/donnees_noyau04/t_harnais.pl), un index de requêtes écrit ici.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(inv_nec_relations, [ligne/6, installer_index/1, sauver_index/0, retablir_index/0]).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/alias_refutes').
:- use_module(familles_d_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- dynamic requetes_index:requete_compilee/8.

:- set_test_options([output(on_failure)]).

% --- les K de test (les témoins de l'étude B5) -------------------------------------------------------------------------------

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).

graphe_inc6([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)]).
requete_inc6(et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))])).
graphe_david([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
requete_david(et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])).

% inc6_direct : le conflit direct isolé (p, q) : un alias réfuté
faits(inc6_direct, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% temoin_neutre : un alias certain, aucune réfutation
faits(temoin_neutre, Fs) :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y))]], Fs).
% chemin_sans_arete : un chemin réfuté sans arête réfutée (K = K⁻)
faits(chemin_sans_arete, Fs) :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src))]], Fs).
% k_deux : deux alias réfutés (i_p, i_q) et (i_r, i_s)
faits(k_deux, Fs) :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_s], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src)), prop(alias(i_r, i_s)), att(distincts(i_r, i_s, src2))]], Fs).

donnees(inc6_direct, G, Q) :- graphe_inc6(Gf), graphe_de(en, Gf, G), requete_inc6(F), Q = requete(q, F).
donnees(temoin_neutre, G, Q) :- graphe_david(Gf), graphe_de(en, Gf, G), requete_david(F), Q = requete(q, F).
donnees(chemin_sans_arete, G, Q) :- donnees(temoin_neutre, G, Q).
donnees(k_deux, G, Q) :- donnees(inc6_direct, G, Q).

% le K du nom donné, construit dans le module `m_<Nom>` (même nom : même version de K ; un second appel le reconstruit)
un_k(Nom, M) :-
    atom_concat(m_, Nom, M), faits(Nom, Fs), reconstruire_k(M, Nom, complet, Fs).

% la preuve du noyau (statut etabli) d'un témoin, avec son graphe et sa requête
une_preuve(Nom, M, G, Q, P) :-
    un_k(Nom, M), donnees(Nom, G, Q),
    satisfaction:oublier_tables,
    satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(etablie, Els, _)),
    member(P, Els), P = preuve(_, _, _, _, _, []), !.

empreinte(P, H) :- variant_sha1(P, H).

% --- alias_refutes/2 ------------------------------------------------------------------------------------------------------------

:- begin_tests(alias_refutes).

test(un_alias_refute_avec_ses_fondements) :-
    un_k(inc6_direct, M), alias_refutes(M, Rs),
    assertion(Rs = [refute(alias(i_p, i_q), FA, distincts(i_p, i_q, src), FD)]),
    Rs = [refute(_, FA, _, FD)],
    assertion(FA = hypothese(connaissance_non_attestee, _, _)),     % le fondement de l'alias : K:fondement/2, provenance comprise
    assertion(FD = attestee(_)).
test(un_alias_certain_n_est_jamais_refute) :-
    un_k(temoin_neutre, M), assertion(alias_refutes(M, [])).
test(un_chemin_sans_arete_refutee_n_a_aucun_alias_refute) :-
    un_k(chemin_sans_arete, M), assertion(alias_refutes(M, [])).
test(deux_alias_refutes_triees) :-
    un_k(k_deux, M), alias_refutes(M, Rs),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps),
    assertion(Ps == [i_p-i_q, i_r-i_s]),
    msort(Rs, Rs), assertion(Rs = [_, refute(_, _, distincts(i_r, i_s, src2), _)]).
test(sans_module_de_k_aucun_alias_refute) :-
    assertion(alias_refutes(none, [])),
    assertion(alias_refutes(module_de_k_qui_n_existe_pas, [])).
test(un_nom_de_module_qui_n_herite_alias_que_de_user_n_est_pas_un_k) :-
    % kctx(k_essai, ...) des tests de la traduction : aucun K, aucun alias défini dans le module
    dynamic(user:alias/2), assertz(user:alias(zz_a, zz_b)),
    setup_call_cleanup(true, ( current_module(k_simule) -> true ; assertz(k_simule:fait_bidon) ), true),
    assertion(alias_refutes(k_simule, [])),
    retractall(user:alias(zz_a, zz_b)).
test(un_k_modifie_est_recalcule) :-
    % même nom de module, mêmes version : la mémoïsation par signature de K ne sert pas un résultat périmé
    un_k(inc6_direct, M), alias_refutes(M, Rs1), assertion(Rs1 \== []),
    faits(temoin_neutre, Fs), reconstruire_k(M, inc6_direct, complet, Fs),
    alias_refutes(M, Rs2), assertion(Rs2 == []).

:- end_tests(alias_refutes).

% --- K⁻ ---------------------------------------------------------------------------------------------------------------------------

interface([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2, alias/2,
           designe/3, distincts/3, retenu/3, lexique_partiel/1]).

:- begin_tests(k_moins).

test(sans_alias_refute_k_moins_n_est_pas_construit, [fail]) :-
    un_k(temoin_neutre, M), k_sans_alias_refutes(M, _).
test(sans_alias_refute_aucun_module_cree) :-
    un_k(temoin_neutre, M), atom_concat(M, '__sans_alias_refutes', Km),
    ( k_sans_alias_refutes(M, _) -> true ; true ),
    assertion(\+ current_module(Km)).
test(alias_filtre_et_le_reste_identique) :-
    un_k(inc6_direct, M), k_sans_alias_refutes(M, Km),
    assertion(Km == m_inc6_direct__sans_alias_refutes),
    assertion(\+ Km:alias(i_p, i_q)),
    assertion(M:alias(i_p, i_q)),                                            % K n'est pas modifié
    findall(A-B, M:alias(A, B), AsK), findall(A-B, Km:alias(A, B), AsKm),
    assertion(AsK == [i_p-i_q]), assertion(AsKm == []),
    findall(C, M:cle_de_nom(abel, C), Ck), findall(C, Km:cle_de_nom(abel, C), Ckm), assertion(Ck == Ckm), assertion(Ck == ['ABEL']),
    interface(Is),
    forall(( member(N/A, Is), N \== alias, N \== cle_de_nom, functor(H, N, A) ),
           (   findall(H, M:H, S1), findall(H, Km:H, S2), assertion(N/A-S1 == N/A-S2) )).
test(meme_interface_definie_pour_le_verificateur) :-
    un_k(inc6_direct, M), k_sans_alias_refutes(M, Km), interface(Is),
    forall(( member(N/A, Is), functor(H, N, A) ),
           (   ( predicate_property(M:H, defined) -> D1 = oui ; D1 = non ),
               ( predicate_property(Km:H, defined) -> D2 = oui ; D2 = non ),
               assertion(N/A-D1 == N/A-D2) )),
    assertion(( predicate_property(M:mode(_), defined) -> predicate_property(Km:mode(_), defined) ; \+ predicate_property(Km:mode(_), defined) )).
test(memoise_meme_module_meme_signature) :-
    un_k(inc6_direct, M), k_sans_alias_refutes(M, Km1),
    predicate_property(Km1:alias(_, _), last_modified_generation(G1)),
    k_sans_alias_refutes(M, Km2),
    predicate_property(Km2:alias(_, _), last_modified_generation(G2)),
    assertion(Km1 == Km2), assertion(G1 == G2).                              % pas reconstruit
test(un_k_modifie_refait_k_moins_avec_une_autre_signature) :-
    un_k(k_deux, M), k_sans_alias_refutes(M, Km),
    findall(A-B, Km:alias(A, B), L0), assertion(L0 == []),
    satisfaction:signature_de_k(Km, S0),
    faits(inc6_direct, Fs), reconstruire_k(M, inc6_direct, complet, Fs),     % même module, un seul alias réfuté
    k_sans_alias_refutes(M, Km),
    satisfaction:signature_de_k(Km, S1),
    assertion(S0 \== S1),                                                   % les tables de satisfaction de K⁻ sont invalidées
    findall(A-B, Km:alias(A, B), L1), assertion(L1 == []).
test(les_tables_de_k_moins_ne_se_melent_pas_a_celles_de_k) :-
    % INC-6 : établi sous K, non certifié sous K⁻ (satisfaction rejouée sous K⁻, tables distinctes : le nom du module est la clé)
    un_k(inc6_direct, M), donnees(inc6_direct, G, Q), k_sans_alias_refutes(M, Km),
    satisfaction:oublier_tables,
    satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(S1, _, _)),
    satisfaction:satisfaire(Km, G, Q, [langue_requete(en)], resultat(S2, _, _)),
    satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(S3, _, _)),
    assertion(S1 == etablie), assertion(S2 == non_certifiee), assertion(S3 == etablie).
test(le_verificateur_rejette_la_preuve_de_k_sous_k_moins) :-
    une_preuve(inc6_direct, M, G, Q, P), k_sans_alias_refutes(M, Km),
    verificateur:verifier(M, G, Q, en, P, V1), verificateur:verifier(Km, G, Q, en, P, V2),
    verificateur:verifier(M, G, Q, en, P, V3),                              % le mémo des graphes ne distingue pas K de K⁻ : il n'en dépend pas
    assertion(V1 == accepte), assertion(V2 == rejete([incompatibilites])), assertion(V3 == accepte).

:- end_tests(k_moins).

% --- le rendu de R ----------------------------------------------------------------------------------------------------------------

refute_n(I, refute(alias(A, B), attestee(p), distincts(A, B, s), attestee(q))) :-
    format(atom(A), 'a~|~`0t~d~2+', [I]), format(atom(B), 'b~|~`0t~d~2+', [I]).

:- begin_tests(texte).

test(un_element) :-
    texte_alias_refutes([refute(alias(i_p, i_q), hypothese(connaissance_non_attestee, prov(essai), []), distincts(i_p, i_q, src), attestee(prov(essai)))], T),
    assertion(T == "alias(i_p,i_q) [fondement hypothese(connaissance_non_attestee,prov(essai),[])] réfuté par distincts(i_p,i_q,src) [fondement attestee(prov(essai))]").
test(dix_elements_sans_suite) :-
    numlist(1, 10, Is), maplist(refute_n, Is, Rs), texte_alias_refutes(Rs, T),
    assertion(\+ sub_string(T, _, _, _, "autres")),
    split_string(T, ";", "", Parts), length(Parts, N), assertion(N == 10).
% décision de l'orchestrateur du 20/12 (revue C_E, C2) : plus de troncature à 10 ; tous les éléments, triés (remplace les deux tests de la borne)
test(onze_elements_aucune_troncature) :-
    numlist(1, 11, Is), maplist(refute_n, Is, Rs), texte_alias_refutes(Rs, T),
    assertion(\+ sub_string(T, _, _, _, "autres")),
    split_string(T, ";", "", Parts), length(Parts, N), assertion(N == 11),
    assertion(sub_string(T, _, _, _, "alias(a11,b11)")).
test(vingt_elements_tous_et_tries) :-
    numlist(1, 20, Is), maplist(refute_n, Is, Rs0), reverse(Rs0, Rs), texte_alias_refutes(Rs, T),   % l'ordre d'entrée est sans effet : trié
    assertion(\+ sub_string(T, _, _, _, "autres")),
    split_string(T, ";", "", Parts), length(Parts, N), assertion(N == 20),
    assertion(sub_string(T, 0, _, _, "alias(a01,b01)")), assertion(sub_string(T, _, _, _, "alias(a20,b20)")).
test(vide_est_une_erreur, [throws(error(domain_error(alias_refutes_non_vide, []), _))]) :-
    texte_alias_refutes([], _).

:- end_tests(texte).

% --- la qualification d'un code ---------------------------------------------------------------------------------------------------

preuve_fictive(I, preuve(I, [], figuration, [], [], [])).

:- begin_tests(qualification).

test(k_sans_alias_refute_aucun) :-
    un_k(temoin_neutre, M), P = preuve(a, [], r, [], [], []),
    qualification_alias_refutes(M, [P], [], Q), assertion(Q == aucun).
test(sans_module_aucun) :-
    qualification_alias_refutes(none, [x], [], Q), assertion(Q == aucun).
test(cas_3_toutes_rejetees_par_incompatibilites) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b], Ps),
    findall(H-rejete([incompatibilites]), ( member(P, Ps), empreinte(P, H) ), Vs),
    qualification_alias_refutes(M, Ps, Vs, Q),
    assertion(Q = depend(2, _)), Q = depend(_, T),
    assertion(sub_string(T, _, _, _, "alias(i_p,i_q)")), assertion(sub_string(T, _, _, _, "distincts(i_p,i_q,src)")).
test(cas_2_une_preuve_independante) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b], [P1, P2]), empreinte(P1, H1), empreinte(P2, H2),
    qualification_alias_refutes(M, [P1, P2], [H1-rejete([incompatibilites]), H2-accepte], Q),
    assertion(Q == independante_observee).
test(cas_2_prime_sur_un_autre_motif) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b], [P1, P2]), empreinte(P1, H1), empreinte(P2, H2),
    qualification_alias_refutes(M, [P1, P2], [H1-rejete([liens]), H2-accepte], Q),
    assertion(Q == independante_observee).
test(cas_4_un_autre_motif) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b], [P1, P2]), empreinte(P1, H1), empreinte(P2, H2),
    qualification_alias_refutes(M, [P1, P2], [H1-rejete([incompatibilites]), H2-rejete([chemins, liens])], Q),
    assertion(Q = autre_motif(_)), Q = autre_motif(T),
    assertion(sub_string(T, 0, _, _, "alias réfuté : rejet sans les alias réfutés pour un autre motif (chemins, liens) ; alias réfutés : alias(i_p,i_q)")).
test(cas_4_une_incompatibilite_et_un_autre_motif_dans_la_meme_preuve) :-
    un_k(inc6_direct, M), P = preuve(a, [], r, [], [], []), empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-rejete([incompatibilites, liens])], Q),
    assertion(Q = autre_motif(_)).
test(cas_5_aucun_verdict_fourni) :-                                         % A3 : jamais « aucune des N preuves »
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b, c], Ps),
    qualification_alias_refutes(M, Ps, [], Q),
    assertion(Q = incomplet(0, 3, _)).
test(cas_5_non_verifie) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b], [P1, P2]), empreinte(P1, H1), empreinte(P2, H2),
    qualification_alias_refutes(M, [P1, P2], [H1-non_verifie, H2-non_verifie], Q),
    assertion(Q = incomplet(0, 2, _)).
test(cas_5_une_examinee_sur_trois) :-
    un_k(inc6_direct, M), maplist(preuve_fictive, [a, b, c], [P1, P2, _]), empreinte(P1, H1), empreinte(P2, H2),
    qualification_alias_refutes(M, [P1, P2, preuve(c, [], figuration, [], [], [])], [H1-rejete([incompatibilites]), H2-non_verifie], Q),
    assertion(Q = incomplet(1, 3, _)).
test(verdict_mal_forme_est_une_erreur, [throws(error(domain_error(verdict_sans_alias_refutes, _), _))]) :-
    un_k(inc6_direct, M), P = preuve(a, [], r, [], [], []), empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-"accepte"], _).
test(code_sans_preuve_est_une_erreur, [throws(error(domain_error(code_etabli_avec_preuves, []), _))]) :-
    un_k(inc6_direct, M), qualification_alias_refutes(M, [], [], _).

:- end_tests(qualification).

% --- exploitabilite/12 ------------------------------------------------------------------------------------------------------------

expl(St, Hs, Cl, QCE, E) :-
    sortie_noyau:exploitabilite(St, Hs, compilee, true, true, "normal", true, [], Cl, false, QCE, E).

:- begin_tests(exploitabilite_12).

test(aucun_ou_independante_inchange, [forall(member(Q, [aucun, independante_observee]))]) :-
    expl(etabli, [], false, Q, E), assertion(E.exploitable == true),
    expl(etabli, [], true, Q, E1), assertion(E1.raison == "clôture postulée").
test(la_forme_11_delegue_avec_aucun) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "normal", true, [], true, false, E11),
    expl(etabli, [], true, aucun, E12), assertion(E11.raison == E12.raison), assertion(E11.exploitable == E12.exploitable).
test(depend) :-
    expl(etabli, [], false, depend(3, "R0"), E),
    assertion(E.exploitable == false),
    assertion(E.raison == "alias réfuté : aucune des 3 preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération des preuves non exhaustive : son absence n'est pas établie) ; alias réfutés : R0").
test(incomplet) :-
    expl(etabli, [], false, incomplet(1, 3, "R0"), E),
    assertion(E.exploitable == false),
    assertion(E.raison == "alias réfuté : vérification sans les alias réfutés incomplète (1 sur 3 preuves examinées) ; alias réfutés : R0").
test(autre_motif) :-
    expl(etabli, [], false, autre_motif("alias réfuté : rejet sans les alias réfutés pour un autre motif (liens) ; alias réfutés : R0"), E),
    assertion(E.exploitable == false),
    assertion(E.raison == "alias réfuté : rejet sans les alias réfutés pour un autre motif (liens) ; alias réfutés : R0").
test(c_e_passe_avant_la_cloture_postulee_le_masquage_et_les_incompletudes) :-
    sortie_noyau:exploitabilite(etabli, [], partielle, false, false, "normal", true, [], true, true, depend(1, "R0"), E),
    assertion(sub_string(E.raison, 0, _, _, "alias réfuté : aucune des 1 preuves")).
test(k_d_essai_et_hypothese_passent_avant_c_e) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "tests", true, [], false, false, depend(1, "R0"), E1),
    assertion(E1.raison == "K d'essai (usage tests) : jugements d'essai, non validés"),
    sortie_noyau:exploitabilite(etabli, [hyp(x, y)], compilee, true, true, "normal", true, [], false, false, depend(1, "R0"), E2),
    assertion(E2.raison == "hypothèse non attestée").
test(un_statut_non_etabli_garde_sa_raison) :-
    sortie_noyau:exploitabilite(conditionnel, [], compilee, true, true, "normal", true, [], false, false, depend(1, "R0"), E),
    assertion(E.raison == "conditionnel").
test(qualification_inconnue_est_une_erreur, [throws(error(domain_error(qualification_alias_refutes, _), _))]) :-
    expl(etabli, [], false, foo(1), _).

:- end_tests(exploitabilite_12).

% --- la commande : verdicts sous K⁻ -------------------------------------------------------------------------------------------------

:- begin_tests(commande, [setup(sauver_index), cleanup(retablir_index)]).

% coder un document d'un code (la notation N1) sous le K du témoin, l'enveloppe des verdicts posée ; rend les verdicts sous K, sous K⁻ et
% le JSON du code ; la sortie JSON du document
document(Nom, Reg, Js, Vs, VsM) :-
    un_k(Nom, M), donnees(Nom, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes ),
        (   coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
            findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
            findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM)
        ),
        ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, Reg, R, KC, sortie(Js, _, _, _)).
en_json(sortie(Js, Ec, SS, Co), Texte) :-
    with_output_to(string(Texte), json_write_dict(current_output, _{codes: Js, ecartes: Ec, sans_suffisante: SS, complet: Co}, [width(0)])).

test(le_verdict_sous_k_moins_est_note_sans_ecraser_celui_de_k) :-
    un_k(inc6_direct, M), donnees(inc6_direct, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(( retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes ),
                       coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
                       ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    R = [code(_, etabli, [P], _)],
    empreinte(P, H),
    findall(V, oedipamaas:verdict_preuve(H, V), VsK), findall(V, oedipamaas:verdict_preuve_moins(H, V), VsM),
    assertion(VsK == ["accepte"]),                                           % un seul verdict sous K, intact (l'appel sous K⁻ ne repasse pas par l'enveloppe)
    assertion(VsM == [rejete([incompatibilites])]),
    findall(H1, oedipamaas:verdict_preuve(H1, _), Hs), assertion(Hs == [H]),
    oedipamaas:remettre_couts,
    assertion(\+ oedipamaas:verdict_preuve_moins(_, _)).
test(inc6_direct_inexploitable_raison_c_e) :-
    document(inc6_direct, reglage(100000, 30000, [], Vs, VsM), Js, Vs, VsM),
    assertion(Js = [_]), Js = [J],
    assertion(J.satisfaction.statut == "etabli"),                           % le code reste accessible : statut, preuves, K inchangés
    assertion(J.exploitabilite.exploitable == false),
    Raison = J.exploitabilite.raison,
    assertion(sub_string(Raison, 0, _, _, "alias réfuté : aucune des 1 preuves rendues ne tient sans les alias réfutés")),
    assertion(sub_string(Raison, _, _, _, "alias(i_p,i_q)")), assertion(sub_string(Raison, _, _, _, "distincts(i_p,i_q,src)")),
    assertion(sub_string(Raison, _, _, _, "fondement hypothese(connaissance_non_attestee")),
    assertion(J.usage.classe \== "certifie").
test(sans_verdict_sous_k_moins_prudent) :-                                  % A3
    document(inc6_direct, reglage(100000, 30000, [], Vs, []), Js, Vs, _),
    Js = [J], assertion(J.exploitabilite.exploitable == false),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : vérification sans les alias réfutés incomplète (0 sur 1 preuves examinées)")),
    assertion(\+ sub_string(J.exploitabilite.raison, _, _, _, "aucune des")).
test(un_k_sans_alias_refute_aucun_verdict_moins_et_sortie_identique) :-
    document(temoin_neutre, reglage(100000, 30000, [], [], []), _, Vs, VsM),
    assertion(VsM == []),
    sortie_noyau:kctx_de(m_temoin_neutre, "normal", KC),
    donnees(temoin_neutre, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
    coder(en, G, exhaustif, [k(m_temoin_neutre), normaliser(non), budget(100000)], R),
    retractall(codage:familles_justifiees(_)),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs), R, KC, S4),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, []), R, KC, S5),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, [x-accepte]), R, KC, S5x),   % des verdicts K⁻ sont sans effet sans alias réfuté
    maplist(en_json, [S4, S5, S5x], [T4, T5, T5x]),                         % octet pour octet
    assertion(T4 == T5), assertion(T4 == T5x).
test(echeance_passee_aucun_appel_sous_k_moins) :-
    une_preuve(inc6_direct, M, G, Q, P), empreinte(P, H),
    oedipamaas:remettre_couts,
    oedipamaas:installer_verdicts,
    setup_call_cleanup(
        (   verificateur:verifier(M, G, Q, en, P, V0), assertion(V0 == accepte),       % sous K, avant l'échéance : verdict K noté, K⁻ noté
            assertion(oedipamaas:verdict_preuve_moins(H, rejete([incompatibilites]))),
            retractall(oedipamaas:verdict_preuve_moins(_, _)),
            nb_setval(verification_limite, 0.0)                                  % l'échéance est passée
        ),
        (   verificateur:verifier(M, G, Q, en, P, V1), assertion(V1 == accepte),      % déjà établi sous K : son verdict est servi
            assertion(oedipamaas:verdict_preuve_moins(H, non_verifie))               % K⁻ : on ne commence pas
        ),
        ( oedipamaas:retirer_verdicts, oedipamaas:remettre_couts )).

:- end_tests(commande).
