/*  Les tests des opérations de la chaîne de K (oedipamaas/k/), sur des entrées fabriquées à la main : les lecteurs durcis,
    la lecture sûre, les clés, la validation (violations primaires et dérivées, § 6.2), le statut effectif et
    l'adjudication (§ 3.3), l'écriture atomique. Ils reprennent les reproductions du rapport de robustesse
    (docs/SPECIFICATION_K.md, § 6.1) comme tests de non-régression. Aucune ressource externe n'est lue.  */
:- use_module('../../oedipamaas/k/flux').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/cles').
:- use_module('../../oedipamaas/k/valider').
:- use_module('../../oedipamaas/k/qualifier').
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/compiler').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(readutil)).
:- encoding(utf8).

ecrire_fichier(Nom, Octets) :-
    tmp_file(k_chaine, Base), atom_concat(Base, Nom, F),
    setup_call_cleanup(open(F, write, S, [type(binary)]), forall(member(B, Octets), put_byte(S, B)), close(S)),
    nb_setval(k_chaine_fichier, F).
fichier(F) :- nb_getval(k_chaine_fichier, F).
lire_tout(F, Lignes) :-
    findall(N-L, true, _), nb_setval(k_chaine_lignes, []),
    lire_lignes(fichier(F), [], [N, L]>>( nb_getval(k_chaine_lignes, A), nb_setval(k_chaine_lignes, [N-L|A]) )),
    nb_getval(k_chaine_lignes, R), reverse(R, Lignes).
erreur_regle(Goal, Regle) :- catch(( call(Goal), fail ), error(k_lecture(Regle, _, _), _), true).

:- begin_tests(k_flux).

test(lecture_exacte_et_empreinte_sur_les_octets_lus) :-
    atom_codes('a\tb\nc\n', Cs), ecrire_fichier('.tsv', Cs), fichier(F),
    lire_tout(F, Ls), Ls == [1-"a\tb", 2-"c"],
    fichiers_lus(Lus), memberchk(fichier_lu(F, H, 6), Lus), empreinte_fichier(F, H).
test(octet_utf8_invalide_est_une_erreur_de_lecture_rattachee_au_fichier, [true(R == 'INV-R3')]) :-
    ecrire_fichier('.tsv', [0'a, 10, 0xE9, 0'x, 10]), fichier(F),
    catch(lire_tout(F, _), error(k_lecture(R, fichier(Nom), _), _), ( Nom == F )).
test(derniere_ligne_sans_fin_de_ligne_est_un_fichier_tronque, [true(R == 'INV-R3')]) :-
    ecrire_fichier('.tsv', [0'a, 10, 0'b]), fichier(F),
    catch(lire_tout(F, _), error(k_lecture(R, _, _), _), true).
% RÉVISÉ d'après la spécification 0.2 (§ 6.4, INV-E1 : « un ensemble attendu non vide qui est vide est une violation primaire (code 1) »).
% Ce test fixait « le lecteur lève INV-E1 sur un fichier vide » : c'était une erreur de lecture. Le lecteur lit fidèlement (zéro ligne, aucune
% erreur : un fichier vide est un fichier correctement lu) ; l'ensemble attendu vide est constaté plus haut, par l'opération, et rapporté comme
% violation primaire INV-E1 (tests de commande : test_k_invariants.pl, unité k_vides). Jamais une sortie vide avec le code 0 : voir ces tests.
test(fichier_vide_est_lu_fidelement_comme_zero_ligne_l_ensemble_attendu_vide_est_une_violation_ailleurs) :-
    ecrire_fichier('.tsv', []), fichier(F),
    catch(( lire_tout(F, Ls), Ls == [] ), error(k_lecture(_, _, _), _), fail),
    fichiers_lus(Lus), memberchk(fichier_lu(F, H, 0), Lus), empreinte_fichier(F, H).
test(fichier_inexistant, [true(R == 'INV-R3')]) :-
    catch(lire_tout('/nonexistant/k.tsv', _), error(k_lecture(R, _, _), _), true).
% RÉVISÉ d'après § 6.3 (précision du 29/11) : « Les lecteurs des formats à lignes acceptent LF et CRLF : un CR immédiatement suivi de LF
% appartient à la fin de ligne. Tout autre CR est un caractère de contrôle de la forme (INV-N3). » Ce test fixait que le CR de « \r\n »
% restait dans le champ ; il est maintenant consommé avec la fin de ligne. U+0085 et U+2028 restent des caractères.
test(u0085_u2028_ne_sont_pas_des_fins_de_ligne_et_crlf_est_une_fin_de_ligne) :-
    ecrire_fichier('.tsv', [0'a, 0xC2, 0x85, 0'b, 0xE2, 0x80, 0xA8, 0'c, 13, 10, 0'd, 10]), fichier(F),
    lire_tout(F, Ls), length(Ls, 2), Ls = [1-L1, 2-"d"],
    string_codes(L1, Cs), Cs == [0'a, 0x85, 0'b, 0x2028, 0'c].
test(un_cr_qui_n_est_pas_suivi_d_un_lf_reste_un_caractere_de_controle) :-
    ecrire_fichier('.tsv', [0'a, 13, 0'b, 10, 0'c, 13, 13, 10]), fichier(F),
    lire_tout(F, Ls), Ls = [1-L1, 2-L2],
    string_codes(L1, C1), C1 == [0'a, 13, 0'b],
    string_codes(L2, C2), C2 == [0'c, 13].
test(bz2_tronque_est_une_erreur, [true(R == 'INV-R3')]) :-
    % le début d'un flux bzip2 sans sa fin : bzcat sort en erreur
    ecrire_fichier('.bz2', [0x42, 0x5A, 0x68, 0x39, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59, 0, 0]), fichier(F),
    catch(( lire_lignes(bz2(F), [], [_, _]>>true) ), error(k_lecture(R, _, _), _), true).

:- end_tests(k_flux).

:- begin_tests(k_lecture_sure).

lit(Texte, R) :-
    catch(( lire_termes_texte(Texte, t, k, Ts), R = ok(Ts) ), error(k_lecture(Regle, _, _), _), R = refus(Regle)).

test(un_terme_declare_est_lu) :-
    lit("ressource(a,'1',l,f,s,d).", ok([ressource(a, '1', l, f, s, d)])).
test(une_directive_est_refusee, [true(R == refus('INV-C2'))]) :- lit(":- shell(ls).", R).
test(un_terme_hors_de_la_liste_est_refuse, [true(R == refus('INV-C2'))]) :- lit("foo(1).", R).
test(une_arite_fausse_est_refusee_et_non_ignoree, [true(R == refus('INV-C2'))]) :- lit("ressource(a,'1',l,f,s).", R).
test(une_variable_est_refusee, [true(R == refus('INV-C2'))]) :- lit("ressource(a,'1',l,f,s,X).", R).
test(une_chaine_est_refusee, [true(R == refus('INV-C2'))]) :- lit("ressource(a,'1',l,f,s,\"d\").", R).
test(un_operateur_est_refuse, [true(R == refus('INV-C2'))]) :-
    lit("entree(r,'1',id,x,prov(f,ligne(1),id),[k-v]).", R).
test(un_terme_tronque_est_refuse, [true(R == refus('INV-C2'))]) :- lit("ressource(a,'1',l,f,s,d)", R).
test(les_separateurs_dans_un_litteral_sont_quotes_et_relus_exactement) :-
    F = 'a,b\tc\nd\u0085e f\\g\'h"i', atom(F),
    T = entree(r, '1', id, F, prov(f1, ligne(1), id), [categorie-n]),
    terme_canonique(T, A), atom_concat(A, '.', A1),
    atom_string(A1, S), lit(S, ok([T1])), T1 == T.
test(le_litteral_vide_est_une_entree_lisible_que_le_validateur_signale) :-
    T = entree(r, '1', id, '', prov(f1, ligne(1), id), []),
    terme_canonique(T, A), atom_concat(A, '.', A1), atom_string(A1, S), lit(S, ok([T])).

:- end_tests(k_lecture_sure).

:- begin_tests(k_cles).

test(chose_et_Chose_ont_la_meme_cle) :- cle_recherche('Chose', K1), cle_recherche(chose, K2), K1 == K2.
test(nfc_et_nfd_ont_la_meme_cle) :- cle_recherche('été', K1), cle_recherche('été', K2), K1 == K2.
test(pas_de_retrait_de_diacritique) :- cle_recherche('Pâris', K1), cle_recherche('Paris', K2), K1 \== K2.
test(pliage_complet_et_non_minuscule_simple) :-
    % « İ » (U+0130) se plie en « i » suivi de U+0307 : la mise en minuscules simple s'y trompe (§ 4)
    cle_recherche('İ', K), atom_codes(K, Cs), Cs == [0'i, 0x307].
test(ss_et_eszett) :- cle_recherche('Straße', K1), cle_recherche('STRASSE', K2), K1 == K2.
test(espaces_blancs_reduits_nbsp_compris) :- cle_recherche('a   b\tc', K), K == 'a b c'.
test(pas_de_nfkc) :- cle_recherche('x\u00B2', K1), cle_recherche(x2, K2), K1 \== K2.
test(c1_et_c0_sont_des_formes_suspectes) :-
    forme_suspecte('\u009Cuvre', controle([0x9C])), forme_suspecte('a\u0001', controle([1])), \+ forme_suspecte('œuvre', _).

:- end_tests(k_cles).

% --- la validation : un K minimal, valide, puis des mutants --------------------------------------------------------------

k_minimal([ ressource(wn, '3.0', 'lic', wordnet, src, d), ressource(wolf, 'v1', 'lic', wolf, src, d),
            ressource(db, 'v2', 'lic', dbnary, src, d),
            fichier(f_wn, wn, 'wn.tab', sha1, 10), fichier(f_wolf, wolf, 'wolf.tab', sha2, 10),
            fichier(f_db, db, 'db.ttl', sha3, 10),
            concept('wn30:1-n', wn, '3.0', prov(f_wn, ligne(1), 'wn30:1-n'), []),
            entree(wolf, 'v1', 's1/lion', lion, prov(f_wolf, ligne(1), 's1/lion'), []),
            entree(db, 'v2', 'iri:lion', lion, prov(f_db, bloc('iri:lion'), 'iri:lion'), []),
            cle(wolf, 'v1', 's1/lion', lion, lion), cle(db, 'v2', 'iri:lion', lion, lion),
            alignement(a1, wolf, 'v1', 's1/lion', wn, '3.0', 'wn30:1-n', alignement_automatique(r), proposee, []),
            alignement(a2, db, 'v2', 'iri:lion', wn, '3.0', 'wn30:1-n', alignement_automatique(r), proposee, []),
            vote(v1, lion, 'wn30:1-n', [e(db, 'v2', 'iri:lion'), e(wolf, 'v1', 's1/lion')], [dbnary, wolf], proposee)
          ]).
% (la famille d'une ressource est son 4e argument : wolf -> wolf, db -> dbnary)

viol(T, V) :- valider(T, [], V).
regles(V, Rs) :- findall(R, member(violation(R, _, _, _), V), Rs0), sort(Rs0, Rs).

:- begin_tests(k_valider).

test(le_k_minimal_n_a_aucune_violation) :- k_minimal(T), viol(T, V), V == [].
test(m01_source_inexistante_primaire_puis_derivees) :-
    % l'entrée WOLF cite une ressource non déclarée : INV-R1 primaire sur l'entrée ; INV-A1 et INV-V1 dérivées de celle-ci
    k_minimal(T0), exclude([X]>>( X = ressource(wolf, _, _, _, _, _) ), T0, T), viol(T, V),
    memberchk(violation('INV-R1', primaire, e(wolf, 'v1', 's1/lion'), _), V),
    memberchk(violation('INV-A1', derivee('INV-R1', e(wolf, 'v1', 's1/lion')), alignement(a1), _), V),
    memberchk(violation('INV-V1', derivee('INV-R1', e(wolf, 'v1', 's1/lion')), vote(v1), _), V).
test(la_cascade_ne_depend_pas_des_donnees) :-
    % le vote cite aussi une entrée de la même famille valide : la dérivée est toujours rapportée (§ 6.2)
    k_minimal(T0), exclude([X]>>( X = ressource(wolf, _, _, _, _, _) ), T0, T), viol(T, V1),
    T2 = [entree(db, 'v2', 'iri:lion2', 'Lion', prov(f_db, bloc('iri:lion2'), 'iri:lion2'), []),
          cle(db, 'v2', 'iri:lion2', lion, lion),
          alignement(a3, db, 'v2', 'iri:lion2', wn, '3.0', 'wn30:1-n', alignement_automatique(r), proposee, [])|T],
    exclude([X]>>( X = vote(_, _, _, _, _, _) ), T2, T3),
    VoteBis = vote(v1, lion, 'wn30:1-n', [e(db, 'v2', 'iri:lion'), e(db, 'v2', 'iri:lion2'), e(wolf, 'v1', 's1/lion')],
                   [dbnary, inconnue], proposee),
    viol([VoteBis|T3], V2),
    memberchk(violation('INV-V1', derivee('INV-R1', _), vote(v1), _), V1),
    memberchk(violation('INV-V1', derivee('INV-R1', e(wolf, 'v1', 's1/lion')), vote(v1), _), V2).
test(inv7_version_qui_differe_d_un_caractere) :-
    k_minimal(T0), select(alignement(a1, wolf, 'v1', E, wn, '3.0', C, M, S, Vi), T0, T1),
    viol([alignement(a1, wolf, 'v1', E, wn, '3.0 ', C, M, S, Vi)|T1], V),
    memberchk(violation('INV-A1', primaire, alignement(a1), version_pivot(_, _)), V), !.
test(inv8_vote_supprime) :-
    k_minimal(T0), exclude([X]>>( X = vote(_, _, _, _, _, _) ), T0, T), viol(T, V),
    memberchk(violation('INV-V1', primaire, couple(lion, 'wn30:1-n'), vote_absent), V).
test(inv8_vote_ampute) :-
    k_minimal(T0), exclude([X]>>( X = vote(_, _, _, _, _, _) ), T0, T1),
    viol([vote(v1, lion, 'wn30:1-n', [e(wolf, 'v1', 's1/lion')], [wolf], proposee)|T1], V),
    memberchk(violation('INV-V1', primaire, vote(v1), entrees(manque([e(db, 'v2', 'iri:lion')]), _)), V),
    memberchk(violation('INV-V1', primaire, vote(v1), familles(_, _)), V).
test(inv_v2_un_vote_n_atteste_jamais) :-
    k_minimal(T0), exclude([X]>>( X = vote(_, _, _, _, _, _) ), T0, T1),
    viol([vote(v1, lion, 'wn30:1-n', [e(db, 'v2', 'iri:lion'), e(wolf, 'v1', 's1/lion')], [dbnary, wolf], attestee)|T1], V),
    memberchk(violation('INV-V2', primaire, vote(v1), _), V).
% RÉVISÉ d'après § 6.2 et § 6.4 : INV-ID3 est un SIGNALEMENT (nature `signalement`, non `primaire`), dont le compte est celui des occurrences
% au-delà de la première (deux occurrences : 1, non 2). INV-ID2 reste une violation primaire. Ce test fixait `primaire` et `doublon_exact(2)`.
test(doublon_exact_compte_et_contenus_differents_signales) :-
    k_minimal(T),
    E = entree(wolf, 'v1', 's1/lion', lion, prov(f_wolf, ligne(1), 's1/lion'), []),
    E2 = entree(wolf, 'v1', 's1/lion', lion, prov(f_wolf, ligne(2), 's1/lion'), []),
    E3 = entree(wolf, 'v1', 's1/lion', lionne, prov(f_wolf, ligne(3), 's1/lion'), []),
    viol([E2|T], V1), memberchk(violation('INV-ID3', signalement, _, D1), V1), sub_term(1, D1), \+ sub_term(2, D1),
    \+ memberchk(violation('INV-ID3', primaire, _, _), V1),
    viol([E3|T], V2), memberchk(violation('INV-ID2', primaire, e(wolf, 'v1', 's1/lion'), _), V2),
    \+ memberchk(violation('INV-ID3', _, _, _), V2), E = E.
test(forme_vide_et_id_origine_vide) :-
    k_minimal(T),
    viol([entree(wolf, 'v1', '', x, prov(f_wolf, ligne(5), ''), []),
          entree(wolf, 'v1', 's2/x', '  ', prov(f_wolf, ligne(6), 's2/x'), []),
          entree(wolf, 'v1', 's3/y', ' ', prov(f_wolf, ligne(7), 's3/y'), [])|T], V),
    memberchk(violation('INV-ID1', primaire, e(wolf, 'v1', ''), _), V),
    memberchk(violation('INV-E2', primaire, e(wolf, 'v1', 's2/x'), _), V),
    memberchk(violation('INV-E2', primaire, e(wolf, 'v1', 's3/y'), _), V).
% RÉVISÉ d'après § 6.2 : INV-N1 et INV-N2 sont des signalements (nature `signalement`) ; ce test fixait `primaire`.
test(collision_de_cles_et_collision_dans_un_vote) :-
    k_minimal(T0), exclude([X]>>( X = vote(_, _, _, _, _, _) ; X = entree(db, _, _, _, _, _) ), T0, T1),
    % « Lion » (db) et « lion » (wolf) : même clé, deux formes d'origine
    T = [entree(db, 'v2', 'iri:lion', 'Lion', prov(f_db, bloc('iri:lion'), 'iri:lion'), []), vote(v1, lion, 'wn30:1-n', [e(db, 'v2', 'iri:lion'), e(wolf, 'v1', 's1/lion')],
                                                  [dbnary, wolf], proposee)|T1],
    viol(T, V),
    memberchk(violation('INV-N1', signalement, cle(lion), collision_de_formes(['Lion', lion])), V),
    memberchk(violation('INV-N2', signalement, vote(v1), collision_dans_le_vote(lion, 'wn30:1-n', ['Lion', lion])), V),
    \+ ( member(violation(_, primaire, _, _), V) ).
% RÉVISÉ d'après § 6.2 : INV-N3 est un signalement ; ce test fixait `primaire`.
test(forme_suspecte_c1_signalee_et_gardee) :-
    k_minimal(T), F = '\u009Cuvre',
    viol([entree(wolf, 'v1', 's4/oeuvre', F, prov(f_wolf, ligne(8), 's4/oeuvre'), [forme_suspecte-['U+009C']])|T], V),
    memberchk(violation('INV-N3', signalement, e(wolf, 'v1', 's4/oeuvre'), forme_suspecte(['U+009C'])), V).
test(jugements_attestation_et_rejet_sans_source_nommee) :-
    k_minimal(T),
    viol([jugement(j1, r1, attestee, personne(anonyme), relecture, p, v, d, j, [])|T], V),
    memberchk(violation('INV-Q1', primaire, jugement(j1), source_non_nommee), V).
test(un_postulat_n_a_aucun_statut_de_qualification) :-
    k_minimal(T),
    R = relation(r_p, inclusion, [tenir, avec], redaction, postulat_reference, prov(f_wn, bloc(p), p)),
    viol([R, jugement(j2, r_p, attestee, personne(x), m, p, v, d, j, [])|T], V),
    memberchk(violation('INV-Q2', primaire, jugement(j2), jugement_sur_un_postulat), V).
test(l_historique_des_jugements_est_en_ajout_seul) :-
    k_minimal(T), J = jugement(j1, r1, attestee, personne(x), m, p, v, d, j, []),
    valider([J|T], [historique([J])], V0), V0 == [],
    valider(T, [historique([J])], V1),
    memberchk(violation('INV-J1', primaire, jugement(j1), jugement_disparu_ou_modifie), V1).
test(une_empreinte_declaree_qui_differe_est_une_violation) :-
    k_minimal(T), valider(T, [declarees([f_wn-sha_autre])], V),
    memberchk(violation('INV-R2', primaire, fichier(f_wn), _), V).
test(un_fait_compile_dont_le_statut_ne_le_permet_pas) :-
    k_minimal(T),
    valider([relation(r9, hyperonymie, ['wn30:1-n', 'wn30:2-n'], lecture, ressource_externe, prov(f_wn, ligne(1), 'wn30:1-n')),
             qualification(r9, proposee, normal, [], []),
             inclusion_k('wn30:1-n', 'wn30:2-n', 'regle:x', r9, prov(f_wn, ligne(1), 'wn30:1-n'))|T], [], V),
    memberchk(violation('INV-C3', primaire, fait(inclusion_k, r9), statut_effectif(proposee, normal)), V).
test(un_fait_compile_sans_provenance_resolue) :-
    k_minimal(T),
    valider([qualification(r9, attestee, normal, [], []),
             inclusion_k('wn30:1-n', 'wn30:2-n', 'regle:x', r9, prov(f_inconnu, ligne(1), 'wn30:1-n'))|T], [], V),
    memberchk(violation('INV-C1', primaire, fait(inclusion_k, r9), fichier_de_provenance_inconnu(f_inconnu)), V).
test(un_terme_hors_du_schema_est_une_erreur_et_non_une_violation, [true(R == 'INV-C2')]) :-
    k_minimal(T), catch(valider([foo(1)|T], [], _), error(k_lecture(R, _, _), _), true).
% RÉVISÉ d'après § 6.4 : INV-E1 est une VIOLATION PRIMAIRE (code 1), non une erreur de lecture (code 2) ; une ressource déclarée sans entrée est
% un ensemble attendu vide (« ses entrées »). Ce test attendait une exception INV-E1.
test(une_ressource_declaree_sans_entree_est_une_violation_primaire) :-
    catch(valider([ressource(x, '1', l, f, s, d)], [], V), error(k_lecture(_, _, _), _), fail),
    memberchk(violation('INV-E1', primaire, _, _), V).
test(la_licence_est_verifiee_pour_une_diffusion_publique) :-
    k_minimal(T), valider(T, [diffusion(publique)], V),
    memberchk(violation('INV-L1', primaire, ressource(wn), licence_non_declaree), V).
test(la_validation_est_deterministe) :-
    k_minimal(T), viol(T, V1), reverse(T, Tr), viol(Tr, V2), V1 == V2.

:- end_tests(k_valider).

% --- le statut effectif (§ 3.3) ----------------------------------------------------------------------------------------------

jg(Id, Statut, Methode, Per, Cites, jugement(Id, r, Statut, personne(x), Methode, Per, v, d, j, Cites)).
eff(Js, Statut-Etat) :- statut_effectif(r, lecture-wordnet, [wordnet], p, Js, Statut-Etat, _).
eff_auto(Js, Statut-Etat) :- statut_effectif(r, alignement_automatique(x)-wolf, [wordnet], p, Js, Statut-Etat, _).

:- begin_tests(k_statut_effectif).

test(sans_jugement_une_lecture_editoriale_est_attestee) :- eff([], attestee-normal).
test(sans_jugement_une_methode_automatique_est_proposee) :- eff_auto([], proposee-normal).
test(des_jugements_qui_s_accordent) :-
    jg(a, attestee, relecture, p, [], A), jg(b, attestee, relecture, p, [], B), eff_auto([A, B], attestee-normal).
test(attestee_et_rejetee_de_meme_perimetre_donnent_l_etat_contesté) :-
    jg(a, attestee, relecture, p, [], A), jg(b, rejetee, relecture, p, [], B), eff_auto([A, B], proposee-contestee).
test(un_autre_perimetre_ne_s_applique_pas) :-
    jg(a, attestee, relecture, autre, [], A), eff_auto([A], proposee-normal),
    jg(b, rejetee, relecture, p, [], B), eff_auto([A, B], rejetee-normal).
test(le_rejet_seul_est_rejetee) :- jg(b, rejetee, relecture, p, [], B), eff_auto([B], rejetee-normal).
test(l_adjudication_prime_sur_les_jugements_qu_elle_cite) :-
    jg(a, attestee, relecture, p, [], A), jg(b, rejetee, relecture, p, [], B),
    jg(c, attestee, adjudication, p, [a, b], C), eff_auto([A, B, C], attestee-normal),
    statut_effectif(r, alignement_automatique(x)-wolf, [wordnet], p, [A, B, C], _, Eff-_), Eff == [c].
test(un_jugement_posterieur_non_cite_qui_contredit_rouvre_la_contestation) :-
    jg(a, attestee, relecture, p, [], A), jg(b, rejetee, relecture, p, [], B),
    jg(c, attestee, adjudication, p, [a, b], C), jg(d, rejetee, relecture, p, [], D),
    eff_auto([A, B, C, D], proposee-contestee).
test(l_adjudication_ne_prime_que_sur_les_jugements_cites) :-
    jg(a, attestee, relecture, p, [], A), jg(b, rejetee, relecture, p, [], B), jg(e, rejetee, relecture, p, [], E),
    jg(c, attestee, adjudication, p, [a, b], C), eff_auto([A, B, C, E], proposee-contestee).
test(un_jugement_propose_ne_contredit_rien) :-
    jg(a, attestee, relecture, p, [], A), jg(b, proposee, relecture, p, [], B), eff_auto([A, B], attestee-normal).
test(le_calcul_ne_depend_pas_de_l_ordre) :-
    jg(a, attestee, relecture, p, [], A), jg(b, rejetee, relecture, p, [], B),
    jg(c, attestee, adjudication, p, [a, b], C),
    forall(permutation([A, B, C], L), eff_auto(L, attestee-normal)).

:- end_tests(k_statut_effectif).

% --- l'écriture atomique ----------------------------------------------------------------------------------------------------------

:- begin_tests(k_ecriture_atomique).

test(aller_retour_et_aucun_fichier_temporaire) :-
    tmp_file(k_ecrit, D), make_directory(D),
    k_minimal(T),
    ecrire_atomique(D, 'k.pl', k, T),
    directory_file_path(D, 'k.pl', F), lire_termes(F, k, Relus), Relus == T,
    \+ exists_file('k.pl.tmp'), directory_files(D, Fs), \+ ( member(X, Fs), sub_atom(X, _, _, 0, '.tmp') ).
test(un_terme_hors_schema_n_est_jamais_ecrit_sous_son_nom_final, [true(R == 'INV-C2')]) :-
    tmp_file(k_ecrit, D), make_directory(D),
    catch(ecrire_atomique(D, 'k.pl', k, [foo(1)]), error(k_lecture(R, _, _), _), true),
    directory_file_path(D, 'k.pl', F), \+ exists_file(F).

:- end_tests(k_ecriture_atomique).
