:- encoding(utf8).
/* Contre-exemples de la revue sémantique C_E (auditeur). Exécution : cd /home/user/wt-qa1/tests/plunit && swipl /home/user/brouillon/revue_ce/ce_contre_exemples.pl
   Chemin de production : enveloppe des verdicts (oedipamaas:installer_verdicts), codage:coder/5, sortie_noyau:codes_vers_json/5 avec reglage/5. */
:- use_module('/home/user/wt-qa1/tests/plunit/donnees_noyau04/t_harnais').
:- use_module('/home/user/wt-qa1/tests/plunit/inv_nec_relations', [ligne/6, installer_index/1, sauver_index/0, retablir_index/0]).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/codage', [coder/5]).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/satisfaction', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/verificateur', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/sortie_noyau', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/oedipamaas', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/alias_refutes').
:- use_module(library(lists)).
:- dynamic requetes_index:requete_compilee/8.

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).
graphe_inc6([entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)]).
requete_inc6(et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))])).
graphe_david([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
requete_david(et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])])).

% témoin de contrôle : inc6_direct (CF-07)
faits(inc6_direct, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% X1 : INC-6 levée par un CHEMIN réfuté sans arête réfutée (p ~ m ~ q, distincts(p, q)) : K = K⁻ ; Adm vide (e1 = p = q impossible)
faits(x1_inc6_chemin_sans_arete, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% X1bis : le même K sans le chemin (contrôle : non certifiée attendue)
faits(x1_sans_chemin, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [att(distincts(i_p, i_q, src))]], Fs).
% X2 : F2-L1 (C_E marque) + un chemin réfuté sans arête réfutée en parallèle (x ~ m ~ n ~ y, distincts(x, n)) : K ≠ K⁻
faits(x2_f2l1_plus_chemin, david, Fs) :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j)),
                   prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src2))]], Fs).
faits(x2_f2l1_seul, david, Fs) :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j))]], Fs).
% X3 : alias réfuté aux alias certains près (p ~? q2 proposé, q2 ~ q attesté, distincts(p, q)) : C_E doit marquer
faits(x3_refute_par_classe_certaine, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q2)), att(alias(i_q2, i_q)), att(distincts(i_p, i_q, src))]], Fs).
% X4 : non-monotonie : deux alias réfutés a1 = (p, q), a2 = (a, b) ; SETH clos sur {b}, distincts(a, b) : K⁻ certifie (légitime), K - a1 non
faits(x4_non_monotone, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_b], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src)), prop(alias(i_a, i_b)), att(distincts(i_a, i_b, src2))]], Fs).
faits(x4_moins_a1, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_b], C),
    append([A, B, C, [att(distincts(i_p, i_q, src)), prop(alias(i_a, i_b)), att(distincts(i_a, i_b, src2))]], Fs).
% X5 : alias réfuté écrit dans l'autre sens que le distincts (q, p)
faits(x5_sens_inverse, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_q, i_p)), att(distincts(i_p, i_q, src))]], Fs).

% X6 : visibilité de R (E1) : inc6_direct dont l'alias pertinent (z_p, z_q) trie après dix alias réfutés sans rapport avec la requête
faits(x6_r_borne, inc6, Fs) :-
    clos(en, 'ABEL', [i_a, z_p], A), clos(en, 'CAIN', [i_a, z_q], B), clos(en, 'SETH', [i_a], C),
    findall(F, ( between(10, 19, N), atom_concat(b_, N, U), atom_concat(c_, N, V), atom_concat(s, N, S),
                 member(F, [prop(alias(U, V)), att(distincts(U, V, S))]) ), Autres),
    append([A, B, C, [prop(alias(z_p, z_q)), att(distincts(z_p, z_q, src))], Autres], Fs).

donnees(inc6, G, F) :- graphe_inc6(Gf), graphe_de(en, Gf, G), requete_inc6(F).
donnees(david, G, F) :- graphe_david(Gf), graphe_de(en, Gf, G), requete_david(F).

un_k(Nom, M, Gr) :- atom_concat(m_, Nom, M), faits(Nom, Gr, Fs), reconstruire_k(M, Nom, complet, Fs).

document(Nom) :-
    un_k(Nom, M, Gr), donnees(Gr, G, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees([f])) ),
        (   coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
            findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
            findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM)
        ),
        ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    alias_refutes(M, Rs), length(Rs, NR),
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    format("~n=== ~w : alias réfutés = ~d ; verdicts K = ~w ; verdicts K- = ~w~n", [Nom, NR, Vs, VsM]),
    (   Js == [] -> format("   aucun code rendu ; codes du noyau : ~w~n", [R])
    ;   forall(member(J, Js), format("   statut = ~w ; exploitable = ~w ; usage = ~w~n   raison = ~w~n",
                                     [J.satisfaction.statut, J.exploitabilite.exploitable, J.usage.classe, J.exploitabilite.raison]))
    ).

main :-
    sauver_index,
    forall(member(N, [inc6_direct, x1_inc6_chemin_sans_arete, x1_sans_chemin, x2_f2l1_seul, x2_f2l1_plus_chemin,
                      x3_refute_par_classe_certaine, x4_non_monotone, x4_moins_a1, x5_sens_inverse, x6_r_borne]),
           catch(document(N), E, (print_message(error, E), format("=== ~w : EXCEPTION ~q~n", [N, E])))),
    retablir_index.
:- initialization((main, halt)).
