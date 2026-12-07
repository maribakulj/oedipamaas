:- encoding(utf8).
/*  Les corrections de performance du chargeur et du compilateur de K (sans changement de garantie) :
    - compiler:ensemble_assoc/2 donne la même appartenance que ord_memberchk/2 sur une liste ordonnée (comparaison standard, sans unification) ;
    - l'index valider_db:hyper_ab/3 est exactement le motif relation(Rel, hyperonymie, [A, B], lecture, ressource_externe, _) de la règle K1,
      dans l'ordre des relations, et il est vidé avec la base ;
    - valider:verifier_c3_termes_lus/2 rend les mêmes violations que valider:verifier_c3/2 sur des termes valides ;
      verifier_c3/2 refuse toujours (INV-C2) un terme hors schéma, et le chargeur refuse (INV-C2) un k.pl dont un terme est hors schéma,
      avant tout contrôle INV-C3 (c'est ce qui permet au chargeur de ne pas refaire le contrôle de schéma).
    Termes écrits à la main ; aucune lecture de /home/user/donnees. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/k/compiler', []).
:- use_module('../../oedipamaas/k/valider', []).
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/connaissances_k', []).

:- begin_tests(k_perf_ensemble_assoc).

test(appartenance_identique_a_ord_memberchk_sur_atomes_et_termes) :-
    Ens0 = [z, a, 'B', f(x, 1), f(x, 2), g(h(a)), 3, 1.5, [a, b], "s", ''],
    sort(Ens0, Ens),
    compiler:ensemble_assoc(Ens, A),
    Sondes = [z, a, 'B', b, f(x, 1), f(x, 3), f(_, 1), g(h(a)), g(_), 3, 4, 1.5, [a, b], [a], "s", '', y],
    forall(member(S, Sondes),
           (   ( ord_memberchk(S, Ens) -> M1 = oui ; M1 = non ),
               ( get_assoc(S, A, _) -> M2 = oui ; M2 = non ),
               M1 == M2 )).
test(ensemble_vide) :-
    compiler:ensemble_assoc([], A), \+ get_assoc(a, A, _).

:- end_tests(k_perf_ensemble_assoc).

% --- un K minimal à la main : deux hyperonymies lues, une hyperonymie par vote, une instance, une relation d'origine postulat_reference --------------
prov(L, I, prov('f:wordnet30:data.noun', ligne(L), I)).
termes(Termes) :-
    prov(1, r12, P1), prov(2, r23, P2), prov(3, r13, P3), prov(4, rinst, P4), prov(5, rpost, P5), prov(6, r12b, P6),
    Termes = [ ressource(wordnet30, '3.0', 'licence', wordnet, 'source', '2026-12-07'),
               relation(r12, hyperonymie, [a, b], lecture, ressource_externe, P1),
               relation(r12b, hyperonymie, [a, b], lecture, ressource_externe, P6),
               relation(r23, hyperonymie, [b, c], lecture, ressource_externe, P2),
               relation(r13, hyperonymie, [a, c], vote, ressource_externe, P3),
               relation(rinst, instance, [a, b], lecture, ressource_externe, P4),
               relation(rpost, hyperonymie, [c, d], lecture, postulat_reference, P5),
               concept(a, wordnet30, '3.0', prov('f:wordnet30:data.noun', ligne(1), a), [categorie-n]),
               concept(b, wordnet30, '3.0', prov('f:wordnet30:data.noun', ligne(2), b), [categorie-n]) ].

:- begin_tests(k_perf_hyper_ab).

test(hyper_ab_est_le_motif_de_k1_dans_l_ordre_des_relations) :-
    termes(T), valider:charger_db(T),
    findall(A-B-R, valider_db:hyper_ab(A, B, R), Index),
    findall(A-B-R, member(relation(R, hyperonymie, [A, B], lecture, ressource_externe, _), T), Motif),
    Index == Motif, Index == [a-b-r12, a-b-r12b, b-c-r23],
    findall(R, valider_db:hyper_ab(a, b, R), Rs), Rs == [r12, r12b],
    \+ valider_db:hyper_ab(a, c, _),             % le vote n'est pas une lecture
    \+ valider_db:hyper_ab(c, d, _),             % le postulat de référence n'est pas une ressource externe
    valider:liberer_db.
test(la_base_rechargee_remplace_l_index_et_liberer_db_le_vide) :-
    termes(T), valider:charger_db(T),
    valider:charger_db([]),
    \+ valider_db:hyper_ab(_, _, _),
    valider:charger_db(T), valider_db:hyper_ab(a, b, r12),
    valider:liberer_db,
    \+ valider_db:hyper_ab(_, _, _),
    \+ valider_db:relation(_, _, _, _, _, _).

:- end_tests(k_perf_hyper_ab).

:- begin_tests(k_perf_schema).

test(verifier_c3_termes_lus_rend_les_memes_violations_que_verifier_c3) :-
    termes(T),
    valider:verifier_c3(T, V1), valider:verifier_c3_termes_lus(T, V2),
    V1 == V2,
    % avec une violation de K1 (un fondement d'inclusion incohérent avec les statuts) : les mêmes violations des deux côtés
    T2 = [ qualification(r12, attestee, normal, [], []), qualification(r12b, attestee, normal, [], []),
           qualification(r23, attestee, normal, [], []),
           regle_passage('regle:hyperonymie_vers_inclusion_0_1', '0.1', e, j, hyperonymie, inclusion, [c]),
           qualification('regle:hyperonymie_vers_inclusion_0_1', attestee, normal, [], []),
           inclusion_k(a, b, 'regle:hyperonymie_vers_inclusion_0_1', r12, prov('f:wordnet30:data.noun', ligne(1), a)),
           fondement_k(inclus(a, b), hypothese(connaissance_contestee, prov_k([rel(r12)], []), conditions(toutes, iconographie_fr))) | T ],
    valider:verifier_c3(T2, W1), valider:verifier_c3_termes_lus(T2, W2),
    W1 == W2,
    memberchk(violation('INV-K1', _, inclus(a, b), fondement_d_inclusion_incoherent_avec_les_statuts(attendu(attestee), lu(connaissance_contestee))), W1).
test(verifier_c3_refuse_toujours_un_terme_hors_schema, [true(R == 'INV-C2')]) :-
    termes(T), catch(valider:verifier_c3([foo(1)|T], _), error(k_lecture(R, _, _), _), true).
test(le_chargeur_refuse_un_k_dont_un_terme_est_hors_schema_par_la_lecture, [true(R == 'INV-C2'), setup(dossier_k_hors_schema(D)), cleanup(delete_directory_and_contents(D))]) :-
    catch(connaissances_k:charger(D), error(k_lecture(R, _, _), _), true).

% un dossier de K : un manifeste réduit à sa propre empreinte, un k.pl dont le seul terme n'est pas dans le schéma, un violations.pl vide
dossier_k_hors_schema(D) :-
    tmp_file(k_perf, D), make_directory(D),
    empreinte_terme([], H),
    directory_file_path(D, 'manifeste.pl', FM),
    setup_call_cleanup(open(FM, write, S, [encoding(utf8)]), ecrire_terme(S, empreinte_k(H)), close(S)),
    directory_file_path(D, 'k.pl', FK),
    setup_call_cleanup(open(FK, write, S1, [encoding(utf8)]), format(S1, "foo(1).~n", []), close(S1)),
    directory_file_path(D, 'violations.pl', FV),
    setup_call_cleanup(open(FV, write, S2, [encoding(utf8)]), true, close(S2)).

:- end_tests(k_perf_schema).
