:- encoding(utf8).
/*  Les politiques contextuelles de sens (X7.3 domaines, X7.4 Lesk étendu) et leur classement : les invariants de
    docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 5.1 (I1 ensemble inchangé, I2 déterminisme, I6 abstention dite), l'ordre total
    (faible) sur les candidats et l'indépendance vis-à-vis de l'ordre reçu ; les définitions de docs/mesures/SEL_X7_3_X7_4.md,
    § 2. Les valeurs attendues sont calculées à la main. Aucune ressource extérieure n'est lue (données synthétiques).  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(ordsets)).
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/contexte_classement').
:- use_module('../../oedipamaas/socle/contexte_lesk').
:- use_module('../../oedipamaas/socle/contexte_domaines').
:- use_module('../../outils/sel/ressources_contexte', [ligne_data/4, mots_pleins_conllu/2]).

:- prolog_load_context(directory, D), directory_file_path(D, '../../oedipamaas/socle', S), asserta(prolog_load_context_dossier(S)).

% --- un monde synthétique : trois sens de « banc » et leurs voisins -------------------------------------------------------
base(s1, [bois, asseoir, parc]).          base(n1, [dossier, jardin]).
base(s2, [poisson, groupe, mer]).         base(n2, [pecheur]).
base(s3, [sable, riviere]).
voisins(s1, [n1]). voisins(s2, [n2]). voisins(s3, []).

% idf fixes (entiers), tous les lemmes non listés valent 1
idf(bois, 30). idf(asseoir, 40). idf(parc, 25). idf(dossier, 50). idf(jardin, 20).
idf(poisson, 60). idf(mer, 10). idf(groupe, 5). idf(pecheur, 70). idf(sable, 35). idf(riviere, 15).
idf_test(M, V) :- ( idf(M, V0) -> V = V0 ; V = 1 ).

signature(S, Sig) :- voisins(S, Vs), signature_etendue(base, Vs, S, Sig).

cles_lesk(Cible, Phrase, Texte, Senses, Paires) :-
    maplist(cle_de_sens(Cible, Phrase, Texte), Senses, Paires).
cle_de_sens(Cible, Phrase, Texte, S, S-K) :- signature(S, Sig), cle_lesk(Cible, Phrase, Texte, Sig, idf_test, K).

union_des_groupes(Gs, U) :- append(Gs, L), msort(L, U).

:- begin_tests(classement).

test(groupes_du_prefere_au_dernier, all(G == [[[b], [a, c], [d]]])) :-
    classer([a-2, b-1, c-2, d-3], G).

test(aucun_candidat_retire_ni_ajoute, true(U == [a, b, c, d])) :-
    classer([d-3, b-1, a-2, c-2], G), union_des_groupes(G, U).

test(invariance_a_toute_permutation, true(Gs == [G])) :-
    Cands = [a-x(2), b-x(1), c-x(2), d-x(9), e-x(1)],
    findall(G0, ( permutation(Cands, P), classer(P, G0) ), All), sort(All, Gs),
    classer(Cands, G).

test(deterministe, true(N == 1)) :-
    aggregate_all(count, classer([a-1, b-2], _), N).

test(abstention_quand_tout_est_ex_aequo) :-
    classer([a-k, b-k, c-k], G), assertion(abstention(G)), assertion(G == [[a, b, c]]).

test(pas_d_abstention_des_qu_un_candidat_se_distingue, fail) :-
    classer([a-1, b-2], G), abstention(G).

test(ensemble_vide_refuse, error(domain_error(candidats_non_vides, _))) :- classer([], _).
test(identifiant_en_double_refuse, error(domain_error(identifiants_distincts, _))) :- classer([a-1, a-2], _).
test(cle_non_close_refusee, error(instantiation_error)) :- classer([a-_], _).

test(composition_lexicographique, true(G == [[b], [a], [c]])) :-
    composer([a-1, b-1, c-2], [c-0, b-0, a-5], C), classer(C, G).

test(la_secondaire_ne_departage_que_les_ex_aequo, true(G == [[a], [b]])) :-
    composer([a-0, b-1], [a-9, b-0], C), classer(C, G).

test(composition_independante_de_l_ordre, true(G1 == G2)) :-
    composer([a-1, b-2, c-1], [a-3, b-1, c-2], C1), classer(C1, G1),
    composer([c-1, b-2, a-1], [b-1, c-2, a-3], C2), classer(C2, G2).

test(identifiants_differents_refuses, error(domain_error(memes_identifiants, _))) :-
    composer([a-1], [b-1], _).

:- end_tests(classement).

:- begin_tests(lesk).

test(signature_reunit_le_sens_et_ses_voisins, true(Sig == [asseoir, bois, dossier, jardin, parc])) :-
    signature(s1, Sig).

test(idf_micro_a_la_main, true(V-W == 405465-1098612)) :-       % ln(3/2) = 0,405465 ; ln 3 = 1,098612
    idf_micro(2, 1, V), idf_micro(2, 0, W).

test(idf_decroit_avec_la_frequence, true(A > B)) :- idf_micro(100, 1, A), idf_micro(100, 50, B).

test(frequence_superieure_au_nombre_de_documents_refusee, error(domain_error(frequence_documentaire, 3))) :-
    idf_micro(2, 3, _).

test(recouvrement_somme_des_idf_sans_normalisation, true(S == 70)) :-
    score_recouvrement([asseoir, bois], [asseoir, bois, parc], idf_test, S).

test(liste_non_ordonnee_refusee, error(domain_error(ensemble_ordonne, _))) :-
    score_recouvrement([bois, asseoir], [asseoir, bois], idf_test, _).

% la phrase d'abord, le texte ensuite : s1 a 30+40 dans la phrase ; s2 n'a rien dans la phrase, 60+70 dans le texte
test(la_phrase_prime_sur_le_texte, true(G == [[s1], [s2], [s3]])) :-
    cles_lesk(banc, [banc, bois, asseoir], [banc, bois, asseoir, poisson, pecheur], [s3, s2, s1], P),
    classer(P, G).

test(le_texte_departage_la_phrase_muette, true(G == [[s2], [s3], [s1]])) :-
    cles_lesk(banc, [banc], [banc, poisson, pecheur, sable], [s1, s2, s3], P),
    classer(P, G).

test(cle_attendue, true(K == lesk(-70, -200))) :-
    signature(s1, Sig), cle_lesk(banc, [bois, asseoir], [bois, asseoir, parc, dossier, jardin, jardin], Sig, idf_test_somme, K).
idf_test_somme(M, V) :- ( M == bois -> V = 30 ; M == asseoir -> V = 40 ; M == parc -> V = 60 ; M == dossier -> V = 50 ; V = 20 ).

test(le_lemme_cible_ne_compte_pas, true(K == lesk(0, 0))) :-
    cle_lesk(bois, [bois], [bois, bois], [bois], idf_test, K).

test(abstention_sans_recouvrement) :-
    cles_lesk(banc, [ciel], [ciel, nuage], [s1, s2, s3], P), classer(P, G), assertion(abstention(G)).

test(aucun_sens_retire, true(U == [s1, s2, s3])) :-
    cles_lesk(banc, [poisson], [poisson], [s1, s2, s3], P), classer(P, G), union_des_groupes(G, U).

test(invariance_a_l_ordre_des_candidats_et_du_contexte, true(Gs == [G])) :-
    findall(G0, ( permutation([s1, s2, s3], Ss), permutation([bois, mer, sable], Ph),
                  cles_lesk(banc, Ph, Ph, Ss, P), classer(P, G0) ), All), sort(All, Gs),
    cles_lesk(banc, [bois, mer, sable], [bois, mer, sable], [s1, s2, s3], P0), classer(P0, G).

test(deterministe, true(N == 1)) :-
    aggregate_all(count, cles_lesk(banc, [mer], [mer], [s2], _), N).

test(base_absente_est_une_erreur, error(existence_error(base_de_glose, zz))) :-
    signature_etendue(base, [], zz, _).

test(idf_absent_est_une_erreur, error(existence_error(idf, w))) :-
    score_recouvrement([w], [w], idf_absent, _).
idf_absent(_, _) :- fail.

:- end_tests(lesk).

:- begin_tests(domaines).

% trois mots : deux sens dont un « sport » ; un sens « sport » ; deux sens sans domaine et un « musique »
mots([[[sport], []], [[sport]], [[], [musique], []]]).

test(profil_a_la_main, true(P == [musique-M, sport-S])) :-
    mots(Ms), profil_domaines(Ms, P), M is 1 rdiv 3, S is 3 rdiv 2.

test(profil_independant_de_l_ordre, true(Ps == [P])) :-
    mots(Ms), findall(P0, ( permutation(Ms, Pm), maplist(reverse, Pm, Pr), profil_domaines(Pr, P0) ), All),
    sort(All, Ps), profil_domaines(Ms, P).

test(un_mot_sans_sens_ne_pese_rien, true(P == [])) :- profil_domaines([[]], P).

test(cle_a_la_main, true(K == dom(N))) :-
    mots(Ms), profil_domaines(Ms, P), cle_domaines(P, [sport, musique], K), N is -(11 rdiv 6).

test(sans_domaine_score_nul, true(K == dom(0))) :-
    mots(Ms), profil_domaines(Ms, P), cle_domaines(P, [], K).

test(classement_sans_retrait, true(G == [[b], [c], [a, d]])) :-
    mots(Ms), profil_domaines(Ms, P),
    maplist(cle_de_domaines(P), [a-[], b-[sport], c-[musique], d-[botanique]], Paires),
    classer(Paires, G).

test(abstention_sans_profil) :-
    profil_domaines([], P),
    maplist(cle_de_domaines(P), [a-[sport], b-[]], Paires),
    classer(Paires, G), assertion(abstention(G)).

cle_de_domaines(P, I-Ds, I-K) :- cle_domaines(P, Ds, K).

test(deterministe, true(N == 1)) :-
    mots(Ms), aggregate_all(count, ( profil_domaines(Ms, P), cle_domaines(P, [sport], _) ), N).

:- end_tests(domaines).

% --- un contrôle génératif à graine fixée : I1, I2, ordre faible total et invariance, pour les deux politiques ------------
:- begin_tests(invariants_generatifs).

vocabulaire([a, b, c, d, e, f, g, h]).
sous_ensemble(L, S) :- include(tirage, L, S).
tirage(_) :- random(X), X < 0.4.

sous_ensemble_de(V, _, S) :- sous_ensemble(V, S).
% un mot : 1 à 3 sens, chacun un sous-ensemble de domaines
mot_aleatoire(W) :- random_between(1, 3, K), length(Places, K), maplist(domaines_aleatoires, Places, W).
domaines_aleatoires(_, D) :- sous_ensemble([musique, sport], D).

cas(Senses, Sigs, Phrase, Texte, Mots) :-
    vocabulaire(V),
    random_between(1, 6, N), numlist(1, N, Senses),
    maplist(sous_ensemble_de(V), Senses, Sigs),
    sous_ensemble(V, Phrase), sous_ensemble(V, T0), ord_union(Phrase, T0, Texte),
    random_between(0, 4, M), length(Mots, M),
    maplist(mot_aleatoire, Mots).

idf_gen(M, V) :- atom_codes(M, [C]), V is C * 7.

lesk_de(Sigs, Phrase, Texte, I, I-K) :- nth1(I, Sigs, S), cle_lesk(zzz, Phrase, Texte, S, idf_gen, K).
dom_de(P, Sigs, I, I-K) :- nth1(I, Sigs, S), ord_intersection(S, [a, b], D0), maplist(domaine_de, D0, D), cle_domaines(P, D, K).
domaine_de(a, sport).
domaine_de(b, musique).

verifier(Paires) :-
    classer(Paires, G),
    pairs_keys(Paires, Ids0), msort(Ids0, Ids), append(G, Plat), msort(Plat, Ids),
    random_permutation(Paires, P2), classer(P2, G),
    ordre_des_groupes(Paires, G).
% ordre faible total : les clés strictement croissantes d'un groupe au suivant, égales dans un groupe
ordre_des_groupes(Paires, G) :-
    maplist({Paires}/[Gr, K]>>( Gr = [X|_], memberchk(X-K, Paires), forall(member(Y, Gr), memberchk(Y-K, Paires)) ), G, Ks),
    strictement_croissantes(Ks).
strictement_croissantes([]).
strictement_croissantes([_]).
strictement_croissantes([A, B|T]) :- A @< B, strictement_croissantes([B|T]).

% le contrôle d'ordre n'est pas vide : il accepte des groupes ordonnés et refuse un ordre inversé ou des clés mêlées
test(ordre_des_groupes_accepte_des_groupes_ordonnes) :-
    ordre_des_groupes([a-1, b-2, c-1], [[a, c], [b]]).
test(ordre_des_groupes_refuse_un_ordre_inverse, [fail]) :-
    ordre_des_groupes([a-1, b-2], [[b], [a]]).
test(ordre_des_groupes_refuse_des_cles_differentes_dans_un_groupe, [fail]) :-
    ordre_des_groupes([a-1, b-2], [[a, b]]).
test(ordre_des_groupes_refuse_deux_groupes_de_meme_cle, [fail]) :-
    ordre_des_groupes([a-1, b-1], [[a], [b]]).
test(ordre_des_groupes_sans_groupe) :-
    ordre_des_groupes([], []).

test(lesk_et_domaines_sur_300_cas) :-
    set_random(seed(20261224)),
    forall(between(1, 300, _),
           (   cas(Senses, Sigs, Phrase, Texte, Mots),
               maplist(lesk_de(Sigs, Phrase, Texte), Senses, PL), assertion(verifier(PL)),
               profil_domaines(Mots, P),
               maplist(dom_de(P, Sigs), Senses, PD), assertion(verifier(PD)),
               composer(PL, PD, C), assertion(verifier(C))
           )).

:- end_tests(invariants_generatifs).

% --- les lecteurs de ressources -------------------------------------------------------------------------------------------
:- begin_tests(ressources_contexte).

test(ligne_data_wordnet, true(Id-Glose-Ps == 'wn30:00006484-n'-"the basic structural unit; \"cells divide\""-
                                              ['@'-'wn30:00004258-n', ';c'-'wn30:06037666-n', '+'-'wn30:00327031-a'])) :-
    ligne_data("00006484 03 n 01 cell 0 003 @ 00004258 n 0000 ;c 06037666 n 0000 + 00327031 s 0101 | the basic structural unit; \"cells divide\"  ",
               Id, Glose, Ps).

test(ligne_sans_glose_refusee, error(domain_error(ligne_data_avec_glose, _))) :-
    ligne_data("00006484 03 n 01 cell 0 000", _, _, _).

test(mots_pleins_seuls_en_minuscules, true(L == [paris, voir, joli])) :-
    mots_pleins_conllu([ jeton("1", "Le", "le", "DET", 0-2), jeton("2", "Paris", "Paris", "PROPN", 3-8),
                         jeton("3", "voit", "voir", "VERB", 9-13), jeton("4", "joli", "joli", "ADJ", 14-18),
                         jeton("5", "12", "12", "NUM", 19-21), jeton("6", "a", "avoir", "AUX", 22-23),
                         jeton("7", "1er", "1", "ADJ", 24-27) ], L).

:- end_tests(ressources_contexte).

% --- le périmètre : des politiques pures, hors du moteur ------------------------------------------------------------------
% elles n'importent que des bibliothèques : ni le noyau, ni le module de préférence, ni K
dependances(Fichier, Specs) :-
    prolog_load_context_dossier(D), directory_file_path(D, Fichier, Chemin),
    setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), lire_directives(S, Specs), close(S)).
lire_directives(S, Specs) :-
    read_term(S, T, [module(contexte_lecture)]),
    (   T == end_of_file -> Specs = []
    ;   T = (:- use_module(Sp)) -> Specs = [Sp|R], lire_directives(S, R)
    ;   T = (:- use_module(Sp, _)) -> Specs = [Sp|R], lire_directives(S, R)
    ;   lire_directives(S, Specs)
    ).

:- begin_tests(contexte_statique).

test(les_politiques_n_importent_que_des_bibliotheques) :-
    forall(member(F, ['contexte_classement.pl', 'contexte_lesk.pl', 'contexte_domaines.pl']),
           (   dependances(F, Specs), assertion(Specs \== []),
               forall(member(Sp, Specs), assertion(Sp = library(_))) )).

:- end_tests(contexte_statique).
