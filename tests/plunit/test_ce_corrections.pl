:- encoding(utf8).
/*  Corrections de la revue du garde-fou C_E (20/12) : tests de ces corrections (SPEC_CE.md, §§ 3 et 5 ; décisions de l'orchestrateur du 20/12).

      - R, la liste des alias réfutés, ne liste que les alias PERTINENTS pour le code (une extrémité dans la composante d'alias quelconques, K complet, d'un
        identifiant candidat d'une preuve rendue), sans troncature : la relation en cause est toujours visible (contre-exemple X6 de la revue sémantique :
        l'alias pertinent se trie après dix alias étrangers) ; si l'ensemble pertinent est vide, repli sur tous, dit dans le texte ;
      - K⁻ se construit aussi sur un module TEMPORAIRE de K (lu à l'exécution, aucune clause compilée ne le référence) ;
      - la commande est prudente quand K⁻ ne peut pas être construit ou quand le vérificateur sous K⁻ lève error(_, _) : verdict `non_verifie`, un avertissement,
        qualification « vérification sans les alias réfutés incomplète », jamais un document en erreur pour ces erreurs de construction de K⁻ ou du vérificateur
        sous K⁻ ; ni soft(_) ni time_limit_exceeded ne sont rattrapés. Une K INVALIDE (INV-K1) lève son erreur dans alias_refutes/2 : le document est en erreur,
        aucun code n'est exploitable (CE-1 de la contre-revue) ;
      - un alias/2 (et l'interface de K) importé d'un autre module est traité comme défini dans K : même garde (CE-2 de la contre-revue).

    Les attendus sont écrits à la main d'après la spécification et la revue (jamais d'après une sortie du moteur).
    Aucune base, aucune donnée : des K de test en mémoire (tests/plunit/donnees_noyau04/t_harnais.pl), un index de requêtes écrit ici.  */
:- use_module(donnees_noyau04/t_harnais).
:- use_module(inv_nec_relations, [ligne/6, installer_index/1, sauver_index/0, retablir_index/0]).
:- use_module(familles_d_essai, []).
:- use_module('../../oedipamaas/socle/codage', [coder/5]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/alias_refutes').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(prolog_wrap)).
:- dynamic requetes_index:requete_compilee/8.
:- dynamic message_vu/1.

:- set_test_options([output(on_failure)]).

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).

graphe_inc6([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)]).
requete_inc6(et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))])).

% N alias réfutés étrangers à la requête (b_01-c_01, ..., b_NN-c_NN), chacun avec son distincts attesté
etrangers(N, Fs) :-
    findall(F, ( between(1, N, I), format(atom(U), 'b_~|~`0t~d~2+', [I]), format(atom(V), 'c_~|~`0t~d~2+', [I]),
                 format(atom(S), 'sx~d', [I]), member(F, [prop(alias(U, V)), att(distincts(U, V, S))]) ),
            Fs).

% inc6_direct : l'alias pertinent est (i_p, i_q)
faits(inc6_direct, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% douze alias étrangers (r6 de la revue de code)
faits(inc6_douze_etrangers, Fs) :- faits(inc6_direct, F0), etrangers(12, Es), append(F0, Es, Fs).
% X6 de la revue sémantique : l'alias pertinent (z_p, z_q) se trie APRÈS dix alias étrangers (b_10 ... c_19 < z_p)
faits(inc6_x6, Fs) :-
    clos(en, 'ABEL', [i_a, z_p], A), clos(en, 'CAIN', [i_a, z_q], B), clos(en, 'SETH', [i_a], C),
    findall(F, ( between(10, 19, I), atom_concat(b_, I, U), atom_concat(c_, I, V), atom_concat(s, I, S), member(F, [prop(alias(U, V)), att(distincts(U, V, S))]) ), Es),
    append([A, B, C, [prop(alias(z_p, z_q)), att(distincts(z_p, z_q, src))], Es], Fs).
% deux alias pertinents (i_p, i_q) et (i_r, i_s) et un étranger
faits(deux_pertinents, Fs) :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_s], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src)), prop(alias(i_r, i_s)), att(distincts(i_r, i_s, src2)),
                      prop(alias(e_1, e_2)), att(distincts(e_1, e_2, src3))]], Fs).
% la composante d'un candidat passe par un alias CERTAIN puis un alias réfuté (i_a ~ i_u certain, i_u ~ i_w réfuté) ; un autre alias réfuté est étranger
faits(par_alias_certain, Fs) :-
    clos(en, 'ABEL', [i_a], A),
    append([A, [att(alias(i_a, i_u)), prop(alias(i_u, i_w)), att(distincts(i_u, i_w, src)), prop(alias(e_1, e_2)), att(distincts(e_1, e_2, src3))]], Fs).
% la composante d'un candidat passe par un alias RÉFUTÉ seulement : la composante est celle de K complet, non de K⁻ (i_a ~ i_u réfuté, i_u ~ i_w réfuté)
faits(par_alias_refute, Fs) :-
    clos(en, 'ABEL', [i_a], A),
    append([A, [prop(alias(i_a, i_u)), att(distincts(i_a, i_u, src0)), prop(alias(i_u, i_w)), att(distincts(i_u, i_w, src)), prop(alias(e_1, e_2)), att(distincts(e_1, e_2, src3))]], Fs).

donnees(_, G, Q) :- graphe_inc6(Gf), graphe_de(en, Gf, G), requete_inc6(F), Q = requete(q, F).

un_k(Nom, M) :- atom_concat(m_c_, Nom, M), faits(Nom, Fs), reconstruire_k(M, Nom, complet, Fs).

une_preuve(Nom, M, G, Q, P) :-
    un_k(Nom, M), donnees(Nom, G, Q),
    satisfaction:oublier_tables,
    satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(etablie, Els, _)),
    member(P, Els), P = preuve(_, _, _, _, _, []), !.

alias_dans(T, A, B) :- format(string(S), "alias(~w,~w)", [A, B]), sub_string(T, _, _, _, S).
nb_refutes(T, N) :- aggregate_all(count, sub_string(T, _, _, _, " réfuté par "), N).

% ================================================================================================================================
:- begin_tests(alias_pertinents).
% ================================================================================================================================

test(douze_alias_etrangers_seul_le_pertinent_est_liste) :-          % r6 de la revue de code : (i_p, i_q) était dans les « autres »
    une_preuve(inc6_douze_etrangers, M, _, _, P),
    alias_refutes(M, Tous), length(Tous, NT), assertion(NT == 13),
    alias_refutes_pertinents(M, [P], Rs, Restreint),
    assertion(Restreint == oui),
    assertion(Rs = [refute(alias(i_p, i_q), _, distincts(i_p, i_q, src), _)]),
    empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-rejete([incompatibilites])], Q),
    assertion(Q = depend(1, _)), Q = depend(_, T),
    assertion(alias_dans(T, i_p, i_q)), assertion(sub_string(T, _, _, _, "distincts(i_p,i_q,src)")),
    nb_refutes(T, N), assertion(N == 1),
    assertion(\+ sub_string(T, _, _, _, "b_")), assertion(\+ sub_string(T, _, _, _, "autres")),
    assertion(\+ sub_string(T, _, _, _, "non restreinte")).
test(x6_l_alias_pertinent_se_trie_apres_dix_etrangers_il_reste_visible) :-
    une_preuve(inc6_x6, M, _, _, P),
    alias_refutes(M, Tous), length(Tous, NT), assertion(NT == 11),
    empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-rejete([incompatibilites])], Q),
    assertion(Q = depend(1, _)), Q = depend(_, T),
    assertion(alias_dans(T, z_p, z_q)), nb_refutes(T, N), assertion(N == 1),
    assertion(\+ sub_string(T, _, _, _, "b_1")), assertion(\+ sub_string(T, _, _, _, "autres")).
test(deux_pertinents_un_etranger) :-
    une_preuve(deux_pertinents, M, _, _, P),
    alias_refutes_pertinents(M, [P], Rs, Restreint), assertion(Restreint == oui),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps),
    assertion(Ps == [i_p-i_q, i_r-i_s]).
test(la_composante_est_celle_de_k_complet_alias_certain_puis_refute) :-
    un_k(par_alias_certain, M),
    P = preuve(fictive, [], r, [], [j('ABEL')], []),                       % un candidat : les individus de la clé ABEL (i_a), puis sa composante
    alias_refutes_pertinents(M, [P], Rs, Restreint), assertion(Restreint == oui),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps),
    assertion(Ps == [i_u-i_w]).
test(la_composante_est_celle_de_k_complet_non_celle_de_k_moins) :-
    un_k(par_alias_refute, M),
    P = preuve(fictive, [], r, [], [j('ABEL')], []),
    alias_refutes_pertinents(M, [P], Rs, Restreint), assertion(Restreint == oui),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps),
    assertion(Ps == [i_a-i_u, i_u-i_w]).                                    % i_a ~ i_u est réfuté, i_w n'est atteint que par lui : K⁻ ne l'aurait pas vu
test(un_candidat_qui_est_une_extremite_directement) :-                   % l'identifiant cité par la preuve (sans clé)
    un_k(par_alias_certain, M),
    P = preuve(fictive, [], r, [], [chaine(i_w)], []),
    alias_refutes_pertinents(M, [P], Rs, _),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps), assertion(Ps == [i_u-i_w]).
test(repli_sur_tous_quand_aucun_n_est_pertinent_et_le_texte_le_dit) :-
    un_k(deux_pertinents, M),
    P = preuve(fictive, [], r, [], [], []),                                 % aucun candidat
    alias_refutes_pertinents(M, [P], Rs, Restreint),
    assertion(Restreint == non), alias_refutes(M, Tous), assertion(Rs == Tous),
    empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-rejete([incompatibilites])], Q),
    assertion(Q = depend(1, _)), Q = depend(_, T),
    assertion(sub_string(T, _, _, 0, " (liste non restreinte)")),
    nb_refutes(T, N), assertion(N == 3).
test(le_repli_est_dit_aussi_dans_les_autres_formes) :-
    un_k(deux_pertinents, M),
    P = preuve(fictive, [], r, [], [], []), empreinte(P, H),
    qualification_alias_refutes(M, [P], [H-rejete([liens])], Q1),
    assertion(Q1 = autre_motif(_)), Q1 = autre_motif(T1), assertion(sub_string(T1, _, _, 0, " (liste non restreinte)")),
    qualification_alias_refutes(M, [P], [], Q2),
    assertion(Q2 = incomplet(0, 1, _)), Q2 = incomplet(_, _, T2), assertion(sub_string(T2, _, _, 0, " (liste non restreinte)")).
test(plusieurs_preuves_la_reunion_des_candidats) :-
    un_k(deux_pertinents, M),
    P1 = preuve(p1, [], r, [], [j('ABEL')], []), P2 = preuve(p2, [], r, [], [chaine(e_1)], []),
    alias_refutes_pertinents(M, [P1, P2], Rs, Restreint), assertion(Restreint == oui),
    findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Ps),
    assertion(Ps == [e_1-e_2, i_p-i_q, i_r-i_s]).
test(sans_alias_refute_aucun_pertinent) :-
    atom_concat(m_c_, neutre, M), clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y))]], Fs), reconstruire_k(M, neutre, complet, Fs),
    alias_refutes_pertinents(M, [preuve(x, [], r, [], [], [])], Rs, R), assertion(Rs == []), assertion(R == oui).

empreinte(P, H) :- variant_sha1(P, H).

:- end_tests(alias_pertinents).

% ================================================================================================================================
:- begin_tests(k_moins_module_temporaire).
% ================================================================================================================================

% K temporaire (in_temporary_module) : K⁻ lit K à l'exécution ; aucune clause compilée ne référence le module

:- meta_predicate corps_temporaire(+, -, 1).
corps_temporaire(Nom, M, Goal) :-
    faits(Nom, Fs),
    in_temporary_module(M, t_harnais:construire_k(M, Nom, complet, Fs), call(Goal, M)).

test(k_moins_sur_un_module_temporaire) :-
    corps_temporaire(inc6_direct, M, verifie_k_moins_temporaire(inc6_direct)),
    atom_concat(M, '__sans_alias_refutes', Km),
    assertion(\+ ( current_predicate(_, Km:H), predicate_property(Km:H, number_of_clauses(N)), N > 0 )).     % K⁻ vidé
verifie_k_moins_temporaire(_, M) :-
    alias_refutes(M, Rs), assertion(Rs = [_]),
    (   k_sans_alias_refutes(M, Km) -> true ; Km = absent ),
    assertion(Km \== absent),
    findall(A-B, M:alias(A, B), AsK), findall(A-B, Km:alias(A, B), AsKm),
    assertion(AsK == [i_p-i_q]), assertion(AsKm == []),                    % alias/2 filtré
    forall(member(N/Ar, [designe/3, distincts/3, fondement/2, version/1, exhaustif/1]),
           (   functor(H, N, Ar), findall(H, M:H, Hs), findall(H, Km:H, HsM), assertion(Hs == HsM) )),
    k_sans_alias_refutes(M, Km2), assertion(Km2 == Km),
    oublier_k_moins(M),
    assertion(\+ ( current_predicate(_, Km:H), predicate_property(Km:H, number_of_clauses(N)), N > 0 )).

test(oublier_k_moins_sur_un_k_sans_module_k_moins) :- oublier_k_moins(un_module_qui_n_existe_pas).

test(la_garde_complete_sur_un_k_temporaire, [setup(sauver_index), cleanup(retablir_index)]) :-
    % le scénario r2 de la revue de code : coder + enveloppe des verdicts + codes_vers_json sous un K temporaire
    corps_temporaire(inc6_direct, M, garde_complete(M)).
garde_complete(_, M) :-
    donnees(inc6_direct, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes ),
        (   coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
            findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
            findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM) ),
        ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    assertion(VsM = [_-rejete([incompatibilites])]),
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    assertion(Js = [_]), Js = [J],
    assertion(J.exploitabilite.exploitable == false),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : aucune des 1 preuves rendues ne tient sans les alias réfutés")),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "alias(i_p,i_q)")),
    oublier_k_moins(M).

:- end_tests(k_moins_module_temporaire).

% ================================================================================================================================
:- begin_tests(commande_prudente, [setup(sauver_index), cleanup(retablir_index)]).
% ================================================================================================================================
% K⁻ ne se construit pas, ou le vérificateur sous K⁻ lève une exception : seul error(_, _) est rattrapé (verdict non_verifie + avertissement)

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
capter(Term, warning, _) :- Term = format(Fmt, _), sub_string(Fmt, _, _, _, "garde des alias réfutés"), assertz(message_vu(Fmt)).

% une panne injectée : le prédicat enveloppé lève Exception (seulement quand la commande l'appelle sous K⁻)
avec_panne(alias_refutes:k_sans_alias_refutes(_, _), Exception, But) :-
    wrap_predicate(alias_refutes:k_sans_alias_refutes(_, _), panne_ce, _, throw(Exception)),
    setup_call_cleanup(true, But, unwrap_predicate(alias_refutes:k_sans_alias_refutes/2, panne_ce)).
avec_panne(verificateur:verifier(_, _, _, _, _, _), Exception, But) :-
    wrap_predicate(verificateur:verifier(K, G, Q, LQ, P, V), panne_ce, W,
                   ( nb_current(verdict_moins_en_cours, true) -> throw(Exception) ; ( true, K = K, G = G, Q = Q, LQ = LQ, P = P, V = V, call(W) ) )),
    setup_call_cleanup(true, But, unwrap_predicate(verificateur:verifier/6, panne_ce)).

% coder le témoin sous la panne ; rend les verdicts sous K⁻ et le JSON du code
document_en_panne(Panne, Exception, VsM, J) :-
    un_k(inc6_direct, M), donnees(inc6_direct, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    retractall(message_vu(_)),
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
          asserta((user:message_hook(T, Kind, Ls) :- capter(T, Kind, Ls), fail)) ),
        avec_panne(Panne, Exception, coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R)),
        ( retractall(user:message_hook(_, _, _)), oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM),
    findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    Js = [J].

test(k_moins_non_constructible_est_non_verifie_avec_avertissement,
     [forall(member(Ex, [error(resource_error(memory), _), error(permission_error(reference, module, tmp), _), error(existence_error(procedure, x/0), _)]))]) :-
    document_en_panne(alias_refutes:k_sans_alias_refutes(_, _), Ex, VsM, J),
    assertion(VsM = [_-non_verifie]),
    assertion(J.satisfaction.statut == "etabli"),                           % le document garde son code : pas de document en erreur pour une panne de K⁻
    assertion(J.exploitabilite.exploitable == false),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : vérification sans les alias réfutés incomplète (0 sur 1 preuves examinées)")),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "alias(i_p,i_q)")),
    assertion(\+ sub_string(J.exploitabilite.raison, _, _, _, "aucune des")),
    assertion(message_vu(_)).                                              % pas de repli silencieux

test(verificateur_en_erreur_sous_k_moins_est_non_verifie_avec_avertissement) :-
    document_en_panne(verificateur:verifier(_, _, _, _, _, _), error(resource_error(stack), _), VsM, J),
    assertion(VsM = [_-non_verifie]),
    assertion(J.exploitabilite.exploitable == false),
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : vérification sans les alias réfutés incomplète (0 sur 1")),
    assertion(message_vu(_)),
    assertion(nb_current(verdict_moins_en_cours, false)).                   % le drapeau est remis : le verdict sous K n'est pas écrasé par la suite

test(le_verdict_sous_k_reste_accepte_malgre_la_panne_sous_k_moins) :-
    document_en_panne(alias_refutes:k_sans_alias_refutes(_, _), error(resource_error(memory), _), _, _),
    findall(V, oedipamaas:verdict_preuve(_, V), Vs), assertion(Vs == ["accepte"]).

% ni soft(_), ni time_limit_exceeded, ni un terme quelconque ne sont rattrapés (le délai doux et la garde dure traversent)
test(soft_n_est_pas_rattrape) :-
    catch(document_en_panne(verificateur:verifier(_, _, _, _, _, _), soft(verification), _, _), E, true),
    assertion(E == soft(verification)),
    assertion(nb_current(verdict_moins_en_cours, false)).
test(time_limit_exceeded_n_est_pas_rattrape) :-
    catch(document_en_panne(alias_refutes:k_sans_alias_refutes(_, _), time_limit_exceeded, _, _), E, true),
    assertion(E == time_limit_exceeded).
test(un_terme_quelconque_n_est_pas_rattrape) :-
    catch(document_en_panne(alias_refutes:k_sans_alias_refutes(_, _), un_terme_quelconque, _, _), E, true),
    assertion(E == un_terme_quelconque).

un_k(Nom, M) :- atom_concat(m_c_, Nom, M), faits(Nom, Fs), reconstruire_k(M, Nom, complet, Fs).

:- end_tests(commande_prudente).

% ================================================================================================================================
:- begin_tests(interface_importee_et_k_invalide, [setup(sauver_index), cleanup(retablir_index)]).
% ================================================================================================================================
% CE-2 de la contre-revue : un alias/2 (et l'interface de K) importé d'un autre module est traité comme défini dans K (c'est ce que voient le noyau
% et le vérificateur) ; CE-1 : une K invalide (INV-K1) lève son erreur dans le calcul des alias réfutés, le document est en erreur, aucun code
% n'est rendu exploitable. Attendus d'après SPEC_CE (§ 2 : « visible dans K ») et les décisions de l'orchestrateur du 20/12.

interface_de_k([sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2, alias/2,
                distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]).

% K dont toute l'interface est importée de Base (les avertissements « not exported » de import/1 sont tus)
importer_interface(Base, Imp) :-
    interface_de_k(Is),
    setup_call_cleanup(
        asserta((user:message_hook(import_private(_, _), warning, _) :- true)),
        forall(member(N/A, Is), Imp:import(Base:N/A)),
        retractall(user:message_hook(import_private(_, _), warning, _))).

% coder le témoin, puis la sortie JSON du code (les verdicts sous K et sous K⁻ sont ceux que l'enveloppe a notés)
document_json(M, J, VsM) :-
    donnees(inc6_direct, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes ),
        (   coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
            findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
            findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM) ),
        ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    Js = [J].

test(ce2_alias_importe_est_vu_comme_local) :-
    faits(inc6_direct, Fs), reconstruire_k(m_ce2_base, ce2b, complet, Fs),
    importer_interface(m_ce2_base, m_ce2_imp),
    assertion(predicate_property(m_ce2_imp:alias(_, _), imported_from(m_ce2_base))),
    alias_refutes(m_ce2_base, Rb), alias_refutes(m_ce2_imp, Ri),
    assertion(Rb = [refute(alias(i_p, i_q), _, distincts(i_p, i_q, src), _)]),
    assertion(Ri == Rb),
    assertion(k_sans_alias_refutes(m_ce2_imp, _)),
    k_sans_alias_refutes(m_ce2_imp, Km),
    findall(A-B, Km:alias(A, B), AsKm), assertion(AsKm == []),               % alias/2 filtré
    findall(A-B, m_ce2_imp:alias(A, B), AsK), assertion(AsK == [i_p-i_q]),
    forall(member(N/Ar, [designe/3, distincts/3, fondement/2, version/1, exhaustif/1, concept/1]),   % l'interface importée est déléguée
           (   functor(H, N, Ar), findall(H, m_ce2_imp:H, Hs), findall(H, Km:H, HsM), assertion(Hs == HsM) )),
    oublier_k_moins(m_ce2_imp), oublier_k_moins(m_ce2_base).

test(ce2_document_marque_comme_le_meme_k_defini_localement) :-
    faits(inc6_direct, Fs), reconstruire_k(m_ce2_base2, ce2c, complet, Fs),
    importer_interface(m_ce2_base2, m_ce2_imp2),
    document_json(m_ce2_imp2, J, VsM),
    assertion(VsM = [_-rejete([incompatibilites])]),                         % le verdict sous K⁻ est noté : la garde est active
    assertion(J.satisfaction.statut == "etabli"),
    assertion(J.exploitabilite.exploitable == false),                        % inexploitable, raison C_E
    assertion(sub_string(J.exploitabilite.raison, 0, _, _, "alias réfuté : aucune des 1 preuves rendues ne tient sans les alias réfutés")),
    assertion(sub_string(J.exploitabilite.raison, _, _, _, "alias(i_p,i_q)")),
    document_json(m_ce2_base2, JL, _),
    assertion(J.exploitabilite.raison == JL.exploitabilite.raison),
    oublier_k_moins(m_ce2_imp2), oublier_k_moins(m_ce2_base2).

% un K qui n'a aucun alias/2 propre (hérité de user ou de system) n'a toujours aucun alias réfuté
test(k_sans_alias_propre_reste_sans_alias_refute) :-
    atom_concat(m_c_, sans_alias, M),
    clos(en, 'DAVID', [i_x], Fs), reconstruire_k(M, sans_alias, complet, Fs),
    alias_refutes(M, Rs), assertion(Rs == []),
    assertion(\+ k_sans_alias_refutes(M, _)),
    alias_refutes(un_module_inexistant, Rs2), assertion(Rs2 == []),
    alias_refutes(none, Rs3), assertion(Rs3 == []).

% CE-1 : un alias étranger SANS fondement (INV-K1 violé) : le noyau ne le lit pas ; le calcul des alias réfutés lève l'erreur, comme pour toute K
% invalide : le document est en erreur, aucun code n'est rendu exploitable, aucun repli
test(ce1_k_invalide_alias_sans_fondement_le_document_est_en_erreur) :-
    faits(inc6_direct, Fs), reconstruire_k(m_ce1, ce1, complet, Fs),
    assertz(m_ce1:alias(e_1, e_2)),                                          % aucun fondement/2 pour ce fait
    satisfaction:oublier_tables,
    donnees(inc6_direct, G, Q),
    satisfaction:satisfaire(m_ce1, G, Q, [langue_requete(en)], resultat(St, _, _)),
    assertion(St == etablie),                                                % le noyau seul ne lit pas cet alias
    catch(alias_refutes(m_ce1, _), E0, true),
    assertion(E0 = error(fondement_absent(alias(e_1, e_2)), _)),
    catch(( document_json(m_ce1, J, _), Resultat = json(J) ), E, Resultat = erreur(E)),
    assertion(Resultat = erreur(error(fondement_absent(alias(e_1, e_2)), _))),
    assertion(\+ nb_current(verdict_moins_en_cours, true)),                  % rien ne reste actif après l'erreur
    oublier_k_moins(m_ce1).

:- end_tests(interface_importee_et_k_invalide).
