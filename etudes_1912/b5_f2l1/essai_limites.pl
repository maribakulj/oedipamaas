:- encoding(utf8).
/*  Étude B5 / F2-L1 (architecte formel, 19/12) : témoins minimaux exécutés sur le noyau, le vérificateur et le prototype de critère.
    LC_ALL=C.UTF-8 swipl essai_limites.pl
    Pour chaque cas : statut du noyau sous K et sous K⁻ (mêmes faits moins les alias non certains réfutés, même version de K),
    hypothèses de la première preuve, verdict du vérificateur sur la preuve de K rejouée contre K⁻, verdict du critère (C_E, C_C).
    Rien du dépôt n'est modifié : le harnais t_harnais du worktree construit des modules de K en mémoire.  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- initialization((current_prolog_flag(argv, [r|_]) -> reference ; current_prolog_flag(argv, [modes|_]) -> modes ; main), main).
:- use_module('/home/user/wt-pr61/tests/plunit/donnees_noyau04/t_harnais').
:- use_module(critere_b5).

clos(L, C, Is, Fs) :- findall(att(designe(L, C, I)), member(I, Is), F1), append(F1, [att(exhaustif(designe(L, C)))], Fs).

% cas(Nom, Faits, GrapheFaits, Requete, Commentaire)
cas(f2_l1, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'F2-L1 (spec § 2.2) : arête réfutée intermédiaire') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i)), prop(alias(i_j, i_y)), att(distincts(i_i, i_j, src)), prop(alias(i_i, i_j))]], Fs).
cas(l1_trois, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'témoin à 3 identifiants : arête réfutée (i_x, i_m) en tête de chemin') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_y)), att(distincts(i_x, i_m, src))]], Fs).
cas(direct_isole, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'conflit direct isolé (F2-P1) : B5 neutralise') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), att(distincts(i_x, i_y, src))]], Fs).
cas(chemin_sans_arete, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'chemin réfuté sans arête réfutée (distincts(i_x, i_n)) : K = K⁻') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_y)), att(distincts(i_x, i_n, src))]], Fs).
cas(inc6_direct, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
cas(inc6_chemin, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par une arête réfutée intermédiaire (m, n)') :-
    clos(en, 'ABEL', [i_a, i_p], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_p, i_m)), prop(alias(i_m, i_n)), prop(alias(i_n, i_q)), att(distincts(i_m, i_n, src))]], Fs).
cas(inc6_direct_non_vide, Fs, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3), entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)],
    et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]),
    'INC-6 débloquée par un conflit direct isolé (p, q), mondes non vides (r possible)') :-
    clos(en, 'ABEL', [i_a, i_p, i_r], A), clos(en, 'CAIN', [i_a, i_q, i_r], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_a, i_r)), prop(alias(i_p, i_q)), att(distincts(i_p, i_q, src))]], Fs).
cas(cc_sur_approx, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'C_C sur-approxime : chemin direct valide, composante contaminée par distincts(i_x, i_m)') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y)), prop(alias(i_y, i_m)), att(distincts(i_x, i_m, src))]], Fs).
cas(temoin_neutre, Fs, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)],
    et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), 'contrôle : alias certain (i_x, i_y), aucune réfutation') :-
    clos(en, 'DAVID', [i_x], A), clos(en, 'GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y))]], Fs).
cas(temoin_amnon, Fs, [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)],
    et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))]), 'contrôle F3-P2 (K moins fort que K⁻)') :-
    clos(en, 'AMNON', [i_a], A), clos(en, 'ABSALOM', [i_b], B),
    append([A, B, [att(distincts(i_a, i_b, bible)), prop(alias(i_a, i_b))]], Fs).

sans_refutees(Fs, Rs, Fm) :-
    findall(Mq, ( member(Mq, Fs), \+ refutee(Mq, Rs) ), Fm).
refutee(Mq, Rs) :- Mq =.. [Mar, alias(A, B)|_], Mar \== att, Mar \== post, ( memberchk(A-B, Rs) ; memberchk(B-A, Rs) ).

statut(M, G, Q, St, P) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(St, Els, _)),
    ( member(P, Els), P = preuve(_, _, _, _, _, _) -> true ; P = aucune ).

main :-
    forall(cas(N, Fs, GF, Q0, Com),
      (   t_harnais:graphe_de(en, GF, G), Q = requete(q, Q0),
          atom_concat(k_, N, M1), atom_concat(km_, N, M2),
          t_harnais:reconstruire_k(M1, N, complet, Fs),
          statut(M1, G, Q, St, P),
          critere_b5:aretes_refutees(M1, Rs),
          sans_refutees(Fs, Rs, Fm),
          t_harnais:reconstruire_k(M2, N, complet, Fm),          % même Nom : même version de K
          statut(M2, G, Q, Stm, _),
          (   P = preuve(_, _, _, _, _, Hs)
          ->  verificateur:vider_memo_graphes, verificateur:verifier(M1, G, Q, en, P, VK),
              verificateur:vider_memo_graphes, verificateur:verifier(M2, G, Q, en, P, VKm),
              critere_b5:critere_b5(M1, P, Cr)
          ;   Hs = '-', VK = '-', VKm = '-', Cr = '-' ),
          format("~w  (~w)~n  aretes refutees ~q~n  K : ~w  hyps ~q~n  K- : ~w~n  verificateur(preuve de K) sous K : ~q ; sous K- : ~q~n  critere : ~q~n~n",
                 [N, Com, Rs, St, Hs, Stm, VK, VKm, Cr])
      )).

% l'interpréteur de référence sur les cas INC-6 (lecture seule) : LC_ALL=C.UTF-8 swipl -g reference -t halt essai_limites.pl
reference :-
    forall(( member(N, [inc6_direct, inc6_chemin, inc6_direct_non_vide, f2_l1]), cas(N, Fs, GF, Q0, _) ),
      (   t_harnais:graphe_de(en, GF, G), Q = requete(q, Q0),
          atom_concat(r_, N, M1), atom_concat(rm_, N, M2),
          t_harnais:reconstruire_k(M1, N, complet, Fs), critere_b5:aretes_refutees(M1, Rs), sans_refutees(Fs, Rs, Fm),
          t_harnais:reconstruire_k(M2, N, complet, Fm),
          satisfaction:oublier_tables, t_harnais:statut_de_reference(M1, G, Q, en, S1),
          satisfaction:oublier_tables, t_harnais:statut_de_reference(M2, G, Q, en, S2),
          format("reference ~w : K ~q ; K- ~q~n", [N, S1, S2]) )).

% le mode attestees_seules sur les témoins : LC_ALL=C.UTF-8 swipl essai_limites.pl modes
modes :-
    forall(( member(N, [f2_l1, l1_trois, inc6_direct, inc6_chemin, inc6_direct_non_vide, chemin_sans_arete]), cas(N, Fs, GF, Q0, _) ),
      (   t_harnais:graphe_de(en, GF, G), Q = requete(q, Q0),
          atom_concat(a_, N, M1), t_harnais:reconstruire_k(M1, N, attestees_seules, Fs),
          statut(M1, G, Q, St, _), format("attestees_seules ~w : ~w~n", [N, St]) )).
