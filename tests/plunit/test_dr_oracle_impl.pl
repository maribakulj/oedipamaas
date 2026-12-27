/*  La désignation relationnelle : l'ORACLE (satisfaction_reference.pl) et le VÉRIFICATEUR (verificateur.pl), d'après la
    spécification (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, §§ 6 à 14) et l'interface commune. Les contre-modèles c1 à c10
    de la relecture, chacun avec son jumeau positif, sous un K ouvert (aucune désignation exhaustive) et un K clos ; l'accord
    oracle / vérificateur ; les rejets de preuves forgées. Le moteur optimisé n'est pas appelé. Les décisions du § 9 (portée,
    mention, deux relata, branches au même X) sont en fin de fichier. Sans base.

        cd tests/plunit && swipl -g run_tests -t halt test_dr_oracle_impl.pl
*/
:- encoding(utf8).
:- use_module('donnees_noyau04/t_harnais', [graphe_de/3, reconstruire_k/4]).
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

% --- les requêtes ------------------------------------------------------------------------------------------------------

ks_noe(['NOAH\'S SONS', 'SONS OF NOAH']).
% la branche anglaise : les trois marques
disj_en(ou([relation(v(p), '\'s', v(dr_x1)), relation(v(p), '\'', v(dr_x1)), relation(v(p), of, v(dr_x1))])).
branche(Nb, Tete, Ks, KsX, D, relationnelle(v(p), r(Nb, Tete, [Tete], Ks), v(dr_x1),
        [type(v(p), Tete), D, nom(v(dr_x1), KsX)])).
q_nom(Ks, requete(q, nom(v(p), Ks))).
q_ou(Nb, Tete, Ks, KsX, requete(q, ou([nom(v(p), Ks), B]))) :- disj_en(D), branche(Nb, Tete, Ks, KsX, D, B).
q_noe(Q) :- ks_noe(Ks), q_ou(pluriel, son, Ks, ['NOAH'], Q).
q_mere(Q) :- q_ou(singulier, mother, ['DION\'S MOTHER'], ['DION'], Q).

% --- les K ---------------------------------------------------------------------------------------------------------------

base([ att(sens(en, n, son, c_son)), att(exhaustif(sens(en, n, son))),
       att(designe(en, 'NOAH', i_noah)), att(designe(en, 'NOAH\'S SONS', i_ns)), att(designe(en, 'SONS OF NOAH', i_ns)) ]).
clos([ att(exhaustif(designe(en, 'NOAH'))), att(exhaustif(designe(en, 'NOAH\'S SONS'))),
       att(exhaustif(designe(en, 'SONS OF NOAH'))) ]).
ham([ att(designe(en, 'HAM', i_ham)), att(distincts(i_ham, i_ns, bible)) ]).
faits_k(ouvert, F) :- base(F).
faits_k(clos, F) :- base(B), clos(C), append(B, C, F).
faits_k(ham_ouvert, F) :- faits_k(ouvert, B), ham(H), append(B, H, F).
faits_k(ham_clos, F) :- faits_k(clos, B), ham(H), append([att(exhaustif(designe(en, 'HAM')))|B], H, F).
faits_k(mere_ouvert, [ att(sens(en, n, 'mother-in-law', c_mil)), att(exhaustif(sens(en, n, 'mother-in-law'))),
        att(sens(en, n, mother, c_mother)), att(exhaustif(sens(en, n, mother))), att(inclus(c_mil, c_mother)),
        att(designe(en, 'DION', i_dion)) ]).
faits_k(mere_clos, [att(exhaustif(designe(en, 'DION')))|F]) :- faits_k(mere_ouvert, F).
faits_k(bilingue, [ att(sens(fr, n, son, c_son)), att(exhaustif(sens(fr, n, son))), att(designe(fr, 'NOAH', i_noah)),
                    att(sens(fr, n, fils, c_son)), att(exhaustif(sens(fr, n, fils))) | F ]) :- faits_k(clos, F).
faits_k(partiel, [lexique_partiel(en)|F]) :- faits_k(clos, F).
% § 9, A : la marque a un sens dans K, déclaré non exhaustif, exhaustif, ou incertain
faits_k(marque_sens, [att(sens(en, r, of, c_of))|F]) :- faits_k(clos, F).
faits_k(marque_exh, [att(sens(en, r, of, c_of)), att(exhaustif(sens(en, r, of)))|F]) :- faits_k(clos, F).
faits_k(marque_prop, [prop(sens(en, r, of, c_of))|F]) :- faits_k(clos, F).
% § 9, C : la forme titrée d'un nom porté par la tête désigne un individu distinct, la forme sans titre non
faits_k(roi, [att(designe(en, 'KING HAM', i_kh)), att(distincts(i_kh, i_ns, bible))|F]) :- faits_k(clos, F).
% l'ordre des faits n'importe pas ; les K sont reconstruits sous un module par nom
k(Nom, M) :-
    faits_k(Nom, F), atom_concat(m_dro_, Nom, M),
    ( current_module(M) -> true ; reconstruire_k(M, Nom, complet, F) ).
deux_k(clos). deux_k(ouvert).

% --- les graphes ---------------------------------------------------------------------------------------------------------

% « the sons of Noah » et ses traits
fils([ entite(e1, son, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, of, e2, p_4),
       nombre_grammatical(e1, pluriel), determination(e1, defini) ]).
graphe(Faits, G) :- graphe_de(en, Faits, G).
avec(Extra, G) :- fils(F0), append(F0, Extra, F), graphe(F, G).
sans(Modele, Extra, G) :- fils(F0), exclude(subsumes_term(Modele), F0, F1), append(F1, Extra, F), graphe(F, G).
dion(Tete, G) :-
    graphe([ entite(e1, Tete, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Dion', p_3), relation(r1, e1, of, e2, p_4),
             nombre_grammatical(e1, singulier), determination(e1, defini) ], G).

% --- les appels ----------------------------------------------------------------------------------------------------------

statut(K, G, Q, S) :- statut_reference(K, G, Q, [langue_requete(en)], S0), !, S = S0.
preuves(K, G, Q, Ps) :- preuves_reference(K, G, Q, [langue_requete(en)], Ps).
hyps(preuve(_, _, _, _, _, Hs), Hs).
relationnelle(hyp(designation, designation_relationnelle_supposee(_, _, _, _))).
a_la_branche(preuve(_, _, _, _, Js, _)) :- member(j(C, _, _), Js), C = [2|_], !.
accepte(K, G, Q, P) :- verifier(K, G, Q, en, P, V), assertion(V == accepte).
% toutes les preuves de l'oracle sont acceptées ; celles qui passent par la branche portent l'hypothèse et aucune n'est certifiée
accord(K, G, Q, Ps) :-
    preuves(K, G, Q, Ps),
    forall(member(P, Ps), accepte(K, G, Q, P)),
    forall(( member(P, Ps), a_la_branche(P) ), ( hyps(P, Hs), assertion(( member(H, Hs), relationnelle(H) )) )).

% la preuve P0 (d'un autre graphe) replacée sur G : seule l'empreinte du graphe change
replacee(G, preuve(I, [N, C, graphe(_), L], R, S, J, H), preuve(I, [N, C, graphe(E), L], R, S, J, H)) :-
    msort(G, Gs), variant_sha1(Gs, E).
rejets(K, G, Q, P, Rs) :- verifier(K, G, Q, en, P, V), V = rejete(Rs).

% --- c1 : sous K clos, jamais certifiée (D-R2) --------------------------------------------------------------------------

:- begin_tests(dr_oracle_c1).

test(c1_k_clos_hypothese_seule) :-
    k(clos, K), avec([], G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses),
    accord(K, G, Q, Ps), assertion(Ps = [_]), Ps = [P], hyps(P, Hs), ks_noe(Ks),
    assertion(Hs == [hyp(designation, designation_relationnelle_supposee(e1, son, n2, Ks))]).
test(c1_nom_seul_inconnu) :-
    k(clos, K), avec([], G), ks_noe(Ks), q_nom(Ks, Q), statut(K, G, Q, S), assertion(S == inconnue).
test(c1_c2_k_ouvert_les_deux_hypotheses) :-
    k(ouvert, K), avec([], G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses),
    accord(K, G, Q, Ps), assertion(Ps = [_]), Ps = [P], hyps(P, Hs), ks_noe(Ks),
    assertion(memberchk(hyp(designation, designation_relationnelle_supposee(e1, son, n2, Ks)), Hs)),
    assertion(memberchk(hyp(designation, designation_supposee(n2, 'NOAH', ['NOAH'])), Hs)).
test(jamais_certifiee_la_preuve_sans_hypothese_est_refusee, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([], G), q_noe(Q), preuves(K, G, Q, [P]),
    P = preuve(I, V, R, S, J, Hs), exclude(relationnelle, Hs, Hs1), assertion(Hs1 \== Hs),
    rejets(K, G, Q, preuve(I, V, R, S, J, Hs1), Rs), assertion(Rs == [hypotheses]).
test(hypothese_alteree_refusee) :-
    k(clos, K), avec([], G), q_noe(Q), preuves(K, G, Q, [preuve(I, V, R, S, J, [hyp(N, H0)])]),
    H0 = designation_relationnelle_supposee(_, T, Ox, Ks),
    forall(member(H, [designation_relationnelle_supposee(e2, T, Ox, Ks),
                      designation_relationnelle_supposee(e1, daughter, Ox, Ks),
                      designation_relationnelle_supposee(e1, T, n9, Ks),
                      designation_relationnelle_supposee(e1, T, Ox, ['NOAH'])]),
           ( rejets(K, G, Q, preuve(I, V, R, S, J, [hyp(N, H)]), Rs), assertion(Rs == [hypotheses]) )).

:- end_tests(dr_oracle_c1).

% --- la sélection, les chemins, la compatibilité (c8) ------------------------------------------------------------------

:- begin_tests(dr_oracle_c8).

test(chemins_et_selection) :-
    k(clos, K), avec([], G), q_noe(Q), preuves(K, G, Q, [preuve(_, _, _, _, Js, _)]),
    findall(C, member(j(C, _, _), Js), Cs),
    assertion(Cs == [[2, 1], [2, 2, 3], [2, 3]]).
test(c8_preuve_de_main_contre_la_requete_de_main, [forall(deux_k(Nom))]) :-
    k(Nom, K), graphe([entite(e1, son, p_1), nom(n1, e1, 'NOAH\'S SONS', p_5)], G),
    ks_noe(Ks), q_nom(Ks, QA), q_noe(Q), preuves(K, G, QA, [P]),
    accepte(K, G, QA, P),
    rejets(K, G, Q, P, Rs), assertion(Rs == [chemins, selection]),
    % monotonie (D-R4) : un certifiable de même sigma et de mêmes hypothèses existe contre la requête nouvelle
    preuves(K, G, Q, Ps2), P = preuve(_, _, _, S, _, Hs),
    assertion(member(preuve(_, _, _, S, _, Hs), Ps2)),
    forall(member(P2, Ps2), accepte(K, G, Q, P2)).

:- end_tests(dr_oracle_c8).

% --- c3, c6 : les statuts de Belnap (D-R3) ------------------------------------------------------------------------------

:- begin_tests(dr_oracle_c3_c6).

test(c3_refutation_du_nom_seul_devient_inconnue) :-
    k(clos, K), graphe([entite(e1, son, p_1), nom(n1, e1, 'noah\'s sons', p_5), neg(n1)], G), ks_noe(Ks), q_nom(Ks, QA),
    q_noe(Q), statut(K, G, QA, SA), assertion(SA == ecartee), statut(K, G, Q, S), assertion(S == inconnue).
test(c3_jumeau_nom_affirme) :-
    k(clos, K), graphe([entite(e1, son, p_1), nom(n1, e1, 'noah\'s sons', p_5)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == etablie).
test(c3_k_ouvert_aucune_refutation_de_la_branche) :-
    k(ouvert, K), graphe([entite(e1, son, p_1), nom(n1, e1, 'noah\'s sons', p_5), neg(n1)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S \== ecartee).
test(c6_nom_du_possesseur_affirme_et_nie) :-
    k(clos, K), avec([nom(n5, e2, 'Noah', p_9), neg(n5)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(memberchk(S, [non_certifiee, contradictoire])),
    preuves(K, G, Q, Ps), assertion(Ps == []).
% N1 : les restrictions de la branche ne produisent ni réfutation ni rejet
test(n1_relation_niee) :-
    k(clos, K), avec([neg(r1)], G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue).
test(n1_partitif_non_rejete) :-
    k(clos, K), avec([quantification(e1, partitif)], G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue).

:- end_tests(dr_oracle_c3_c6).

% --- c4 : le contrôle des noms portés par p (D-R2) ---------------------------------------------------------------------

ham_nomme(G) :- avec([entite(e3, homme, p_5), nom(n3, e3, 'Ham', p_6), coref(e1, e3)], G).
ham_anonyme(G) :- avec([entite(e3, homme, p_5), coref(e1, e3)], G).

:- begin_tests(dr_oracle_c4).

test(c4_nom_distinct, [forall(member(Nom, [ham_clos, ham_ouvert]))]) :-
    k(Nom, K), ham_nomme(G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps),
    assertion(Ps == []).
test(c4_jumeau, [forall(member(Nom, [ham_clos, ham_ouvert]))]) :-
    k(Nom, K), ham_anonyme(G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps),
    assertion(Ps \== []).
% la preuve du jumeau, replacée sur le graphe qui nomme Cham, est refusée pour la tête
test(c4_preuve_replacee_refusee) :-
    k(ham_clos, K), ham_anonyme(G0), ham_nomme(G), q_noe(Q), preuves(K, G0, Q, [P0]), replacee(G, P0, P),
    rejets(K, G, Q, P, Rs), assertion(memberchk(appuis, Rs)).
% un nom non distinct de la notation n'annule pas
test(c4_nom_non_distinct) :-
    k(ham_clos, K), avec([nom(n6, e1, 'Sons of Noah', p_6)], G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie).

:- end_tests(dr_oracle_c4).

% --- c5, P-7 : la coordination ; D-R6 et c7 : le même synset ; c9 : la portée ; c10 : la langue -------------------------

:- begin_tests(dr_oracle_contre_modeles).

test(c5_coordination, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8), coordonne(e2),
                     coordonne(e4)], G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps),
    assertion(Ps == []).
test(c5_jumeau, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([], G), q_noe(Q), accord(K, G, Q, Ps), assertion(Ps \== []).
test(c5_preuve_replacee_refusee) :-
    k(clos, K), avec([], G0), avec([coordonne(e2)], G), q_noe(Q), preuves(K, G0, Q, [P0]), replacee(G, P0, P),
    rejets(K, G, Q, P, Rs), assertion(memberchk(appuis, Rs)).

% c5 tel que la relecture l'écrit : une entité, deux relations, sans le trait coordonne (P-7) : ni l'un ni l'autre relatum
c5_brut(G) :- avec([entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8)], G).
test(c5_deux_relata_sans_trait, [forall(deux_k(Nom))]) :-
    k(Nom, K), c5_brut(G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
test(c5_deux_relata_preuve_replacee_refusee) :-
    k(clos, K), avec([], G0), c5_brut(G), q_noe(Q), preuves(K, G0, Q, [P0]), replacee(G, P0, P),
    rejets(K, G, Q, P, Rs), assertion(memberchk(appuis, Rs)).
% deux relations vers la même entité, ou vers deux entités coréférentes, ne font qu'un relatum
test(c5_un_seul_relatum, [forall(member(Extra, [[relation(r2, e1, '\'s', e2, p_8)],
                                                [entite(e4, homme, p_6), coref(e2, e4), relation(r2, e1, of, e4, p_8)]]))]) :-
    k(clos, K), avec(Extra, G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps),
    assertion(Ps \== []).

test(c7_hyponyme, [forall(member(Nom, [mere_clos, mere_ouvert]))]) :-
    k(Nom, K), dion('mother-in-law', G), q_mere(Q), statut(K, G, Q, S), assertion(S == inconnue).
test(c7_jumeau_meme_synset, [forall(member(Nom, [mere_clos, mere_ouvert]))]) :-
    k(Nom, K), dion(mother, G), q_mere(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses),
    accord(K, G, Q, Ps), assertion(Ps \== []).

% c10 : un texte français, une requête anglaise : la branche est inerte (limite déclarée, P-2)
test(c10_entre_langues) :-
    k(bilingue, K),
    graphe_de(fr, [ entite(e1, fils, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, de, e2, p_4),
                    nombre_grammatical(e1, pluriel), determination(e1, defini) ], G),
    q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
test(c10_jumeau_meme_langue) :-
    k(bilingue, K),
    graphe_de(fr, [ entite(e1, fils, p_1), entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), relation(r1, e1, de, e2, p_4),
                    nombre_grammatical(e1, pluriel), determination(e1, defini) ], G),
    ks_noe(Ks), Q = requete(q, ou([nom(v(p), Ks), relationnelle(v(p), r(pluriel, fils, [son], Ks), v(dr_x1),
        [type(v(p), fils), ou([relation(v(p), de, v(dr_x1)), relation(v(p), du, v(dr_x1))]), nom(v(dr_x1), ['NOAH'])])])),
    statut_reference(K, G, Q, [langue_requete(fr)], S), assertion(S == etablie_sous_hypotheses),
    preuves_reference(K, G, Q, [langue_requete(fr)], [P]), verifier(K, G, Q, fr, P, V), assertion(V == accepte).
test(marque_hors_de_la_langue) :-
    k(clos, K), sans(relation(_, _, _, _, _), [relation(r1, e1, from, e2, p_4)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == inconnue).

:- end_tests(dr_oracle_contre_modeles).

% --- la tête admise (P-5, Q-1, P-7, D-R6, D-R7) : chaque condition retirée annule la branche ; la preuve replacée est refusée ----

refus(G) :-
    k(clos, K), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []),
    avec([], G0), preuves(K, G0, Q, [P0]), replacee(G, P0, P), rejets(K, G, Q, P, Rs),
    assertion(( memberchk(appuis, Rs) ; memberchk(liens, Rs) )).
admis(G) :-
    k(clos, K), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps),
    assertion(Ps \== []).

:- begin_tests(dr_oracle_tete).

test(numeral_defini_q1) :- avec([quantification(e1, numeral), nombre(e1, 3)], G), admis(G).
test(genitif) :- sans(determination(_, _), [determination(e1, genitif)], G), admis(G).
test(propriete_subsective) :- avec([propriete(a1, e1, young, p_1)], G), admis(G).
test(partitif) :- avec([quantification(e1, partitif)], G), refus(G).
test(singulier) :- sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier)], G), refus(G).
test(deux_nombres) :- avec([nombre_grammatical(e1, singulier)], G), refus(G).
test(nombre_inconnu) :- sans(nombre_grammatical(_, _), [], G), refus(G).
test(sans_determinant) :- sans(determination(_, _), [], G), refus(G).
test(modifieur_du_lecteur) :- avec([modifieur_non_subsectif(e1)], G), refus(G).
test(propriete_adoptive) :- avec([propriete(a1, e1, adoptive, p_1)], G), refus(G).
test(propriete_ex) :- avec([propriete(a1, e1, 'ex-wife', p_1)], G), refus(G).
test(tete_possible) :- avec([mod(e1, possible)], G), refus(G).
test(tete_mentionnee) :- avec([por(e1, source)], G), refus(G).
test(nom_incomplet) :- avec([nom_incomplet(n2)], G), refus(G).

test(singulier_notation_singuliere) :-
    k(clos, K), sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier)], G), ks_noe(Ks),
    q_ou(singulier, son, Ks, ['NOAH'], Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses),
    accord(K, G, Q, Ps), assertion(Ps \== []).
test(singulier_partitif) :-
    k(clos, K), sans(nombre_grammatical(_, _), [nombre_grammatical(e1, singulier), quantification(e1, partitif)], G),
    ks_noe(Ks), q_ou(singulier, son, Ks, ['NOAH'], Q), statut(K, G, Q, S), assertion(S == inconnue).

:- end_tests(dr_oracle_tete).

% --- le relatum (D-R8, Q-2, D-R7) ----------------------------------------------------------------------------------------

:- begin_tests(dr_oracle_relatum).

% Q-2 : le relatum seulement mentionné, pour le nom ET la relation
test(q2_relatum_mentionne, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([por(e2, source), por(n2, source)], G), q_noe(Q), statut(K, G, Q, S),
    assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps), assertion(Ps \== []).
% l'exception ne vaut pas hors de la branche : « sons » ne devient pas présent parce que Noé est mentionné
test(q2_hors_branche) :-
    k(clos, K), graphe([entite(e2, homme, p_2), nom(n2, e2, 'Noah', p_3), por(e2, source), por(n2, source)], G),
    q_nom(['NOAH'], Q), statut(K, G, Q, S), assertion(S == inconnue).
% § 9, H : toute portée (tour 1 : « oeuvre » n'était pas une mention, attendu inconnue)
test(q2_toute_portee_oeuvre_comprise) :-
    k(clos, K), avec([por(e2, oeuvre), por(n2, oeuvre)], G), q_noe(Q), statut(K, G, Q, S),
    assertion(S == etablie_sous_hypotheses).
% l'atome relation est un atome ordinaire (D-R1) : sous lexique partiel, le mot de la marque porte l'hypothèse d'inventaire
test(marque_sous_lexique_partiel) :-
    k(partiel, K), avec([], G), q_noe(Q), statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses),
    accord(K, G, Q, [P]), hyps(P, Hs), assertion(memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(r1, of)), Hs)).
test(relatum_possible) :-
    k(clos, K), avec([mod(e2, possible), mod(n2, possible)], G), q_noe(Q), statut(K, G, Q, S), assertion(S == inconnue).
test(nom_sans_titre) :-
    sans(nom(n2, _, _, _), [nom(n2, e2, 'Patriarch Noah', p_3), nom_sans_titre(n2, 'Noah')], G), admis(G).
test(nom_avec_prenom) :-
    sans(nom(n2, _, _, _), [nom(n2, e2, 'Rose Noah', p_3)], G), k(clos, K), q_noe(Q), statut(K, G, Q, S),
    assertion(S == inconnue).

:- end_tests(dr_oracle_relatum).

% --- la forme de la requête ----------------------------------------------------------------------------------------------

:- begin_tests(dr_oracle_requete).

test(branche_mal_formee_oracle, [error(requete_invalide(_))]) :-
    k(clos, K), avec([], G),
    Q = requete(q, ou([nom(v(p), ['A']), relationnelle(v(p), r(pluriel, son, [son], ['A']), v(x),
        [type(v(p), daughter), relation(v(p), of, v(x)), nom(v(x), ['B'])])])),
    statut_reference(K, G, Q, [langue_requete(en)], _).
test(branche_mal_formee_verificateur) :-
    k(clos, K), avec([], G), q_noe(Q), preuves(K, G, Q, [P]),
    Q1 = requete(q, ou([nom(v(p), ['NOAH\'S SONS']), relationnelle(v(p), r(pluriel, son, [son], ['A']), v(x),
        [type(v(p), daughter), relation(v(p), of, v(x)), nom(v(x), ['B'])])])),
    rejets(K, G, Q1, P, Rs), assertion(Rs == [requete_mal_formee]).
test(variable_de_branche_partagee) :-
    k(clos, K), avec([], G), q_noe(Q), preuves(K, G, Q, [P]), Q = requete(I, ou([A, B])),
    Q1 = requete(I, et([ou([A, B]), type(v(dr_x1), son)])),
    rejets(K, G, Q1, P, Rs), assertion(Rs == [requete_mal_formee]).
% une preuve qui cite l'appui d'une tête que la branche refuse, avec l'hypothèse, est refusée ; les mêmes appuis sans branche
% (requête ordinaire) sont admis
test(preuve_ordinaire_non_restreinte) :-
    k(clos, K), avec([quantification(e1, partitif)], G), Q = requete(q, type(v(p), son)),
    preuves(K, G, Q, [P]), accepte(K, G, Q, P).

:- end_tests(dr_oracle_requete).

% --- § 9, P-6 : la portée (un nom de personne gouverne) ------------------------------------------------------------------

% §§ 9 et 11 : la tête de l'entité qui gouverne est un nom de personne quand le lecteur a écrit tete_personne/1 (son premier
% sens nominal de WordNet sous person.n.01, jugé par le lecteur) ; l'oracle et le vérificateur ne lisent que ce fait
gouverneur(Mot, Extra, G) :- avec([entite(e5, Mot, p_8), relation(r3, e5, of, e1, p_9)|Extra], G).
personne(Mot, Extra, G) :- gouverneur(Mot, [tete_personne(e5)|Extra], G).

:- begin_tests(dr_oracle_portee).

% c9 : « the wife of Noah's son » : le fils est complément d'une autre entité ; jumeau : une relation qui n'est pas une marque
test(c9_portee, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([entite(e5, wife, p_8), relation(r3, e5, of, e1, p_9), tete_personne(e5)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
test(c9_jumeau, [forall(deux_k(Nom))]) :-
    k(Nom, K), avec([entite(e5, portrait, p_8), relation(r3, e1, before, e5, p_9)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps), assertion(Ps \== []).
test(c9_preuve_replacee_refusee) :-
    k(clos, K), avec([], G0), avec([entite(e5, wife, p_8), relation(r3, e5, of, e1, p_9), tete_personne(e5)], G), q_noe(Q),
    preuves(K, G0, Q, [P0]), replacee(G, P0, P), rejets(K, G, Q, P, Rs), assertion(memberchk(appuis, Rs)).

% une œuvre, un objet, un lieu n'écarte pas (« a painting of the daughters of Orion ») : sans tete_personne/1
test(p6_non_personne_n_ecarte_pas, [forall(member(Mot, [painting, portrait, statue, house, camp]))]) :-
    gouverneur(Mot, [], G), admis(G).
test(p6_personne_ecarte) :- personne(wife, [], G), refus(G).
% B : quelle que soit la polarité ; I : quelle que soit la présence de l'entité qui gouverne
test(p6_toute_polarite_et_presence,
     [forall(member(Extra, [[neg(r3)], [neg(e5)], [por(e5, autre_oeuvre), por(r3, autre_oeuvre)], [por(e5, source)],
                            [por(e5, histoire)], [mod(e5, possible), mod(r3, possible)]]))]) :-
    personne(wife, Extra, G), refus(G).
% la tête de personne se lit sur toutes les mentions de la classe qui gouverne
test(p6_tete_sur_les_coreferents) :-
    gouverneur(nom_propre, [entite(e6, wife, p_7), coref(e5, e6), tete_personne(e6)], G), refus(G).
% § 10 (E), l'écart du différentiel du tour 2 : la mention qui gouverne n'est pas un nom de personne, sa coréférente l'est
test(p6_coreferent_d_un_gouverneur_qui_n_est_pas_une_personne) :-
    avec([entite(j1, thing, p_8), entite(j2, wife, p_7), coref(j1, j2), tete_personne(j2), relation(r6, j1, of, e1, p_9)], G),
    refus(G).
% la mention d'une tête de personne qui ne gouverne pas la tête n'écarte rien
test(p6_personne_ailleurs) :-
    gouverneur(portrait, [entite(e7, wife, p_7), tete_personne(e7)], G), admis(G).

:- end_tests(dr_oracle_portee).

% --- § 9 : H (toute portée de la mention), G (deux branches au même X) ------------------------------------------------

:- begin_tests(dr_oracle_s9).

test(h_toute_portee, [forall(( member(Por, [represente, oeuvre, source, autre_oeuvre, histoire, non_ancre]), deux_k(Nom) ))]) :-
    k(Nom, K), avec([por(e2, Por), por(n2, Por)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, Ps), assertion(Ps \== []).
% la tête, elle, doit toujours être présente
test(h_tete_non_presente, [forall(member(Por, [source, autre_oeuvre, histoire, non_ancre]))]) :-
    avec([por(e1, Por)], G), refus(G).
% deux relations de la tête vers deux entités différentes, l'une niée : une coordination, pas de désignation
test(g_second_relatum_nie) :-
    avec([entite(e4, homme, p_6), nom(n4, e4, 'Lot', p_7), relation(r2, e1, of, e4, p_8), neg(r2)], G), refus(G).

deux_branches(requete(q, ou([nom(v(p), Ks), B1, B2]))) :-
    ks_noe(Ks), disj_en(D), branche(pluriel, son, Ks, ['NOAH'], D, B1), branche(pluriel, child, Ks, ['NOAH'], D, B2).
test(g_deux_branches_au_meme_x_oracle, [error(requete_invalide(variable_de_branche_partagee(v(dr_x1))))]) :-
    k(clos, K), avec([], G), deux_branches(Q), statut_reference(K, G, Q, [langue_requete(en)], _).
test(g_deux_branches_au_meme_x_verificateur) :-
    k(clos, K), avec([], G), q_noe(Q0), preuves(K, G, Q0, [P]), deux_branches(Q),
    rejets(K, G, Q, P, Rs), assertion(Rs == [requete_mal_formee]).

:- end_tests(dr_oracle_s9).

% --- § 9 : A (la marque suit les règles ordinaires des sens), C (le contrôle des noms lit la forme sans titre) ---------

lien_de_la_marque(P, L) :- P = preuve(_, _, _, _, Js, _), member(j(_, relation(_, _, _), appui(_, _, _, L)), Js), !.

:- begin_tests(dr_oracle_s9_marque_et_titre).

test(a_sens_non_exhaustif) :-
    k(marque_sens, K), avec([], G), q_noe(Q), accord(K, G, Q, [P]), lien_de_la_marque(P, L),
    assertion(L == couverture(of, c_of, [[c_of]])), hyps(P, Hs),
    assertion(memberchk(hyp(inventaire_non_exhaustif, sens_inventorie(r1, of)), Hs)).
test(a_sens_exhaustif) :-
    k(marque_exh, K), avec([], G), q_noe(Q), accord(K, G, Q, [P]), lien_de_la_marque(P, L),
    assertion(L == couverture(of, c_of, [[c_of]])), hyps(P, Hs),
    assertion(\+ memberchk(hyp(_, sens_inventorie(r1, _)), Hs)).
test(a_sens_incertain_hypothese_du_fait) :-
    k(marque_prop, K), avec([], G), q_noe(Q), accord(K, G, Q, [P]), hyps(P, Hs),
    assertion(member(hyp(_, connaissance(sens(en, r, of, c_of), _, _)), Hs)).
test(a_lien_litteral_refuse_quand_k_a_un_sens) :-
    k(marque_sens, K), avec([], G), q_noe(Q), preuves(K, G, Q, [preuve(I, V, R, S, J0, Hs)]),
    maplist(litterale, J0, J), rejets(K, G, Q, preuve(I, V, R, S, J, Hs), Rs), assertion(memberchk(liens, Rs)).
litterale(j(C, relation(X, M, Y), appui(A, E, P, _)), j(C, relation(X, M, Y), appui(A, E, P, L))) :- !,
    L = couverture(M, mot(en, M), [[mot(en, M)]]).
litterale(J, J).

ham_titre(G) :-
    avec([entite(e3, homme, p_5), nom(n3, e3, 'King Ham', p_6), nom_sans_titre(n3, 'Ham'), coref(e1, e3)], G).
test(c_la_forme_titree_n_est_pas_lue) :- k(roi, K), ham_titre(G), q_noe(Q), accord(K, G, Q, Ps), assertion(Ps \== []),
    statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses).
% § 14 : deux formes sans titre pour une assertion font un graphe hors contrat, refusé par le vérificateur et par l'oracle
% (graphe_de/3 valide les graphes : le fait est ajouté après)
test(c_deux_formes_sans_titre_verificateur) :-
    k(ham_clos, K), ham_titre(G0), append(G0, [nom_sans_titre(n3, 'Lot')], G1), q_noe(Q),
    avec([], Gb), preuves(K, Gb, Q, [P0]), replacee(G1, P0, P), rejets(K, G1, Q, P, Rs),
    assertion(Rs == [graphe_invalide]).
test(c_deux_formes_sans_titre_oracle, [error(graphe_invalide(nom_sans_titre_multiple(n3)))]) :-
    k(ham_clos, K), ham_titre(G0), append(G0, [nom_sans_titre(n3, 'Lot')], G1), q_noe(Q), statut(K, G1, Q, _).
% sans branche dans la requête, le refus est le même
test(c_deux_formes_identiques_requete_ordinaire, [error(graphe_invalide(nom_sans_titre_multiple(n3)))]) :-
    k(ham_clos, K), ham_titre(G0), append(G0, [nom_sans_titre(n3, 'Ham')], G1), ks_noe(Ks), q_nom(Ks, Q),
    statut(K, G1, Q, _).
test(c_la_forme_sans_titre_est_lue) :- k(ham_clos, K), ham_titre(G), q_noe(Q), statut(K, G, Q, S),
    assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).

:- end_tests(dr_oracle_s9_marque_et_titre).

% --- § 14, B-1 : les modifieurs non subsectifs se lisent sur toute la classe de la tête (contre-exemple E1 de la revue) -----

% « man » coréférent de la tête, avec le trait du lecteur ou la propriété ; et les mêmes hors de la classe
coreferent(Extra, G) :- avec([entite(e9, man, p_8), coref(e1, e9)|Extra], G).

:- begin_tests(dr_oracle_s14_b1).

test(trait_sur_un_coreferent, [forall(deux_k(Nom))]) :-
    k(Nom, K), coreferent([modifieur_non_subsectif(e9)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
% la preuve de l'oracle d'avant la correction est celle du graphe sans le trait, replacée : le vérificateur la refuse
test(preuve_replacee_refusee, [forall(deux_k(Nom))]) :-
    k(Nom, K), q_noe(Q), coreferent([], G0), preuves(K, G0, Q, [P0]),
    coreferent([modifieur_non_subsectif(e9)], G), replacee(G, P0, P), rejets(K, G, Q, P, Rs), assertion(Rs == [appuis]).
test(jumeau_coreferent_sans_trait) :- coreferent([], G), admis(G).
test(jumeau_trait_hors_de_la_classe) :-
    avec([entite(e9, man, p_8), modifieur_non_subsectif(e9)], G), admis(G).
% le trait sur la tête désignée par le coréférent : la mention qui porte la relation est e1, le trait est sur e0 < e1
test(trait_sur_le_representant) :-
    avec([entite(e0, man, p_8), coref(e0, e1), modifieur_non_subsectif(e0)], G), refus(G).

:- end_tests(dr_oracle_s14_b1).

% --- § 14, D-1 (a) : le nom de la notation nié sur la classe de p ---------------------------------------------------------

nom_nie(Extra, G) :- avec([nom(n1, e1, 'noah\'s sons', p_5), neg(n1)|Extra], G).
negation_de_la_notation(Ks, hyp(designation, negation_autre_designation(nom(e1, Ks)))).
sans_hyp(H, preuve(I, V, R, S, J, Hs0), preuve(I, V, R, S, J, Hs)) :- selectchk(H, Hs0, Hs).

:- begin_tests(dr_oracle_s14_d1).

% négation certaine (K clos) : la branche n'a plus d'appui positif ; la réfutation de la seule branche A devient inconnue (c3)
test(certaine_exclut_la_branche) :-
    k(clos, K), nom_nie([], G), ks_noe(Ks), q_nom(Ks, QA), q_noe(Q),
    statut(K, G, QA, SA), assertion(SA == ecartee),
    statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
% la réfutation de main tient quand la branche est elle-même niée (le nom du possesseur affirmé et nié)
test(certaine_la_refutation_tient) :-
    k(clos, K), nom_nie([nom(n5, e2, 'Noah', p_9), neg(n5)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == ecartee).
test(certaine_preuve_replacee_refusee) :-
    k(clos, K), q_noe(Q), avec([], G0), preuves(K, G0, Q, [P0]), nom_nie([], G), replacee(G, P0, P),
    rejets(K, G, Q, P, Rs), assertion(memberchk(pas_d_appui_negatif, Rs)), assertion(\+ memberchk(appuis, Rs)).
% la négation portée par un coréférent de la tête touche la classe
test(certaine_sur_un_coreferent) :-
    k(clos, K), coreferent([nom(n1, e9, 'noah\'s sons', p_5), neg(n1)], G), q_noe(Q),
    statut(K, G, Q, S), assertion(S == inconnue), preuves(K, G, Q, Ps), assertion(Ps == []).
% jumeau : la négation hors de la classe de p ne touche pas la branche
test(jumeau_negation_hors_de_la_classe) :-
    avec([entite(e9, man, p_8), nom(n1, e9, 'noah\'s sons', p_5), neg(n1)], G), admis(G).
% jumeau : la négation d'un nom d'un autre individu ne touche pas la notation
test(jumeau_autre_nom_nie) :-
    k(clos, K), avec([nom(n1, e1, 'Lot', p_5), neg(n1)], G), q_noe(Q), statut(K, G, Q, S),
    assertion(S == etablie_sous_hypotheses), accord(K, G, Q, [P]), hyps(P, Hs),
    assertion(\+ memberchk(hyp(designation, negation_autre_designation(_)), Hs)).
% négation seulement possible (K ouvert) : la branche vaut, sous negation_autre_designation, comme sur main
test(possible_hypothese) :-
    k(ouvert, K), nom_nie([], G), ks_noe(Ks), q_noe(Q),
    statut(K, G, Q, S), assertion(S == etablie_sous_hypotheses), accord(K, G, Q, [P]), hyps(P, Hs),
    negation_de_la_notation(Ks, H), assertion(memberchk(H, Hs)).
test(possible_sans_l_hypothese_refusee) :-
    k(ouvert, K), nom_nie([], G), ks_noe(Ks), q_noe(Q), preuves(K, G, Q, [P0]), negation_de_la_notation(Ks, H),
    sans_hyp(H, P0, P), rejets(K, G, Q, P, Rs), assertion(Rs == [hypotheses]).
% la preuve du graphe sans la négation, replacée sur le graphe qui la porte : il manque l'hypothèse
test(possible_preuve_replacee_refusee) :-
    k(ouvert, K), q_noe(Q), avec([], G0), preuves(K, G0, Q, [P0]), nom_nie([], G), replacee(G, P0, P),
    rejets(K, G, Q, P, Rs), assertion(Rs == [hypotheses]).
test(jumeau_sans_negation_sans_hypothese) :-
    k(ouvert, K), avec([], G), q_noe(Q), accord(K, G, Q, [P]), hyps(P, Hs),
    assertion(\+ memberchk(hyp(designation, negation_autre_designation(_)), Hs)).

:- end_tests(dr_oracle_s14_d1).

% --- § 14, B-2 : le test commun des modifieurs (minuscules, préfixe « ex- » d'une propriété ou d'un nom) -------------------

adoptive_prop(W, G) :- avec([propriete(a1, e1, W, p_1)], G).

:- begin_tests(dr_oracle_s14_b2).

test(propriete_refusee, [forall(member(W, ['Former', 'Adoptive', 'FORMER', 'ex-royal', 'Ex-royal', 'ex-wife', former, ex]))]) :-
    adoptive_prop(W, G), refus(G).
test(propriete_admise, [forall(member(W, ['Young', young, extra, exiled, 'Exotic']))]) :-
    adoptive_prop(W, G), admis(G).
% le mot d'une mention de la classe : le préfixe seulement
test(nom_ex_sur_un_coreferent, [forall(member(W, ['ex-wife', 'Ex-wife', 'EX-KING']))]) :-
    avec([entite(e9, W, p_8), coref(e1, e9)], G), refus(G).
test(nom_de_la_classe_fermee_sans_prefixe_admis, [forall(member(W, [former, ex, exile, man]))]) :-
    avec([entite(e9, W, p_8), coref(e1, e9)], G), admis(G).
test(nom_ex_hors_de_la_classe) :- avec([entite(e9, 'ex-wife', p_8)], G), admis(G).

:- end_tests(dr_oracle_s14_b2).
