% Tests unitaires de l'implémentation des trois catégories de codes (protocole 1.10 ; categories.pl) : la décision, les natures
% d'hypothèse, la fidélité des versions, les strates, la fusion, le validateur. Les tests d'après la spécification sont écrits à part.
:- encoding(utf8).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/categories').
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/signature_famille', [signature/3]).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module(connaissances_essai, []).
:- use_module(adaptation_04, [k04/3]).

sig(S) :- signature(classe, requete(n, type(v(x), lion)), S).

avec_strates(Entrees, Goal) :-
    setup_call_cleanup(assertz(categories:strates_qualifiees(Entrees), Ref), once(Goal), erase(Ref)).

strate(Id, S, strate(Id, fr, S, [designation], 'A', mesure_1, versions(k1, b1, r1))).

% les faits d'un code qui remplit toutes les conditions de la règle 2 ; Modifs : les clés changées
faits(Modifs, F) :-
    sig(S), strate(s1, S, E),
    avec_strates([E], strates_de_la_politique(Strates)),
    F0 = faits{statut: conditionnel, usage: "exploratoire", exploitabilite: "hypothèse non attestée", code_complet: true,
               document_complet: true, rang: 1, compilation: compilee, renforcee: false, famille_justifiee: true, k_essai: false,
               cloture: false, masque: false, fidelite: etablie, preuves: [preuve(true, [designation], true)], langue: fr, signature: S,
               strates: Strates, versions: versions(k1, b1, r1)},
    foldl([K-V, D0, D]>>put_dict(K, D0, V, D), Modifs, F0, F).

cat(Modifs, C) :- faits(Modifs, F), categorie_du_code(F, C).

:- begin_tests(categories_decision).

test(toutes_les_conditions, [true(C == "conditionnel_qualifie"-"s1")]) :-
    cat([], R), C = R.classe-R.strate.
test(regle_1, [true(C == "etabli"-null)]) :-
    cat([statut-etabli, usage-"certifie"], R), C = R.classe-R.strate.
test(etabli_sans_fidelite, [true(C-T == "exploratoire_non_qualifie"-"fidélité des versions linguistiques non évaluée (VER-26)")]) :-
    cat([statut-etabli, usage-"certifie", fidelite-non_evaluee], R), C = R.classe, T = R.raison.
test(etabli_non_certifie, [true(C == "exploratoire_non_qualifie")]) :-
    cat([statut-etabli, exploitabilite-"clôture postulée"], R), C = R.classe, assertion(sub_string(R.raison, _, _, _, "clôture postulée")).
test(hors_categorie, [true(C-S == "hors_categorie"-null)]) :- cat([usage-"hors_usage"], R), C = R.classe, S = R.strate.
% chaque condition de la règle 2, une à la fois : règle 3, raison en clair, strate nulle
condition(statut-etablissable, "pas conditionnel").
condition(code_complet-false, "code incomplet").
condition(document_complet-false, "document incomplet").
condition(rang-2, "rang 2").
condition(compilation-partielle, "compilation partielle").
condition(renforcee-true, "renforcée").
condition(famille_justifiee-false, "famille").
condition(k_essai-true, "K d'essai").
condition(cloture-true, "clôture").
condition(masque-true, "attestees_seules").
condition(fidelite-non_etablie(traduction_divergente), "VER-26").
condition(fidelite-non_evaluee, "VER-26").
condition(preuves-[preuve(true, [designation], false)], "coréférence").
condition(preuves-[preuve(true, [non_admise(x)], true)], "aucune strate").
condition(preuves-[preuve(true, [designation, inventaire_mot_egal], true)], "aucune strate").
condition(preuves-[preuve(false, [designation], true)], "aucune strate").
condition(versions-versions(k2, b1, r1), "autres versions").
condition(versions-versions(k1, b2, r1), "autres versions").
condition(versions-versions(k1, b1, r2), "autres versions").
condition(langue-en, "aucune strate").
condition(signature-"signature(classe,type(v1,w2))", "aucune strate").
condition(strates-[], "aucune strate").

test(condition_manquante, [forall(condition(K-V, Mot))]) :-
    cat([K-V], R), assertion(R.classe == "exploratoire_non_qualifie"), assertion(R.strate == null),
    assertion(sub_string(R.raison, _, _, _, Mot)).

test(une_preuve_qualifiee_parmi_d_autres, [true(C == "conditionnel_qualifie")]) :-
    cat([preuves-[preuve(true, [designation], false), preuve(true, [non_admise(x)], true), preuve(true, [designation], true)]], R), C = R.classe.
test(rien_de_qualifie_sans_strate_ni_fidelite, [forall(member(S-U, [conditionnel-"exploratoire", etabli-"certifie"])),
                                                 true(C == "exploratoire_non_qualifie")]) :-
    cat([statut-S, usage-U, fidelite-non_evaluee, strates-[]], R), C = R.classe.
test(deterministe, [true(N == 1)]) :- faits([], F), findall(C, categorie_du_code(F, C), Cs), length(Cs, N).
test(usage_inconnu, [throws(error(type_error(oneof(_), "autre"), _))]) :- cat([usage-"autre"], _).
test(versions_absentes_avec_strates, [throws(error(domain_error(versions_courantes_pour_les_strates, aucune), _))]) :-
    cat([versions-aucune], _).

:- end_tests(categories_decision).

:- begin_tests(categories_fidelite).

test(par_defaut_non_evaluee, [true(E == non_evaluee)]) :- fidelite_des_versions('25F23', fr, E).
test(un_fait, [setup(assertz(categories:fidelite_declaree(a, fr, etablie), R)), cleanup(erase(R)), true(E == etablie)]) :-
    fidelite_des_versions(a, fr, E).
test(etat_invalide, [setup(assertz(categories:fidelite_declaree(b, fr, peut_etre), R)), cleanup(erase(R)),
                     throws(error(domain_error(etat_de_fidelite, peut_etre), _))]) :- fidelite_des_versions(b, fr, _).
test(deux_etats, [setup((assertz(categories:fidelite_declaree(c, fr, etablie), R1),
                         assertz(categories:fidelite_declaree(c, fr, non_evaluee), R2))),
                  cleanup((erase(R1), erase(R2))), throws(error(domain_error(etat_unique_de_fidelite, _), _))]) :-
    fidelite_des_versions(c, fr, _).

:- end_tests(categories_fidelite).

:- begin_tests(categories_natures).

preuve(Hs, preuve(p, [], regime, [], [j([], type(v(x), lion), appui(o, r, passage, chemin(lion, [])))], Hs)).

nature(Hs, Classe, Ns) :- preuve(Hs, P), natures_de_la_preuve(P, Classe, true, Ns).

test(sans_hypothese, [true(Ns == [])]) :- nature([], mot_egal_type, Ns).
test(inventaire_mot_egal, [true(Ns == [inventaire_mot_egal])]) :-
    nature([hyp(inventaire_non_exhaustif, inventaire(a))], mot_egal_type, Ns).
test(inventaire_hors_mot_egal, [true(Ns == [non_admise(inventaire_non_exhaustif)])]) :-
    nature([hyp(inventaire_non_exhaustif, inventaire(a))], direct, Ns).
test(designation, [true(Ns == [designation])]) :- nature([hyp(x, designation_supposee(a, b, c))], direct, Ns).
test(lien_partage, [true(Ns == [lien_non_atteste_mot_partage])]) :-
    nature([hyp(connaissance_non_attestee, connaissance(sens(fr, n, lion, c), a, b))], mot_egal_type, Ns).
test(lien_non_partage, [true(Ns == [non_admise(connaissance_non_attestee)])]) :-
    nature([hyp(connaissance_non_attestee, connaissance(sens(fr, n, tigre, c), a, b))], mot_egal_type, Ns).
test(ensemble_trie_sans_doublon, [true(Ns == [designation, non_admise(autre)])]) :-
    nature([hyp(autre, c), hyp(x, designation_supposee(a, b, c)), hyp(autre, d)], direct, Ns).
test(hypothese_mal_formee, [throws(error(domain_error(hypothese_du_noyau_0_4, _), _))]) :- nature([rien], direct, _).

:- end_tests(categories_natures).

:- begin_tests(categories_strates).

test(vide_en_production, [true(S == [])]) :- strates_de_la_politique(S).
test(triees_par_id, [true(Ids == ["s1", "s2"])]) :-
    sig(S), strate(s2, S, E2), strate(s1, S, E1), avec_strates([E2, E1], strates_de_la_politique(L)),
    maplist([strate(I, _, _, _, _, _, _), I]>>true, L, Ids).
test(id_en_double, [throws(error(domain_error(identifiant_de_strate_unique, "s1"), _))]) :-
    sig(S), strate(s1, S, E), avec_strates([E, E], strates_de_la_politique(_)).

non_conforme(1, rien, identifiant_de_strate).
non_conforme(2, en_langue(""), langue_de_strate).
non_conforme(3, en_signature("n"), signature_de_strate).
non_conforme(4, en_natures([]), natures_de_strate).
non_conforme(5, en_natures([designation, designation]), natures_de_strate).
non_conforme(6, en_natures([non_admise(x)]), natures_de_strate).
non_conforme(7, en_natures([lien_non_atteste_mot_partage, designation]), natures_de_strate).
non_conforme(8, en_niveau('C'), niveau_de_strate).
non_conforme(9, en_mesure(''), mesure_de_strate).
non_conforme(10, en_versions(versions(k, b)), versions_de_strate).

entree(S, Modif, E) :-
    E0 = strate(s1, fr, S, [designation], 'A', m, versions(k, b, r)),
    ( Modif = rien -> E0 = strate(_, L, S, N, Ni, M, V), E = strate("", L, S, N, Ni, M, V)
    ; Modif = en_langue(L1) -> E0 = strate(I, _, S, N, Ni, M, V), E = strate(I, L1, S, N, Ni, M, V)
    ; Modif = en_signature(S1) -> E0 = strate(I, L, _, N, Ni, M, V), E = strate(I, L, S1, N, Ni, M, V)
    ; Modif = en_natures(N1) -> E0 = strate(I, L, S, _, Ni, M, V), E = strate(I, L, S, N1, Ni, M, V)
    ; Modif = en_niveau(Ni1) -> E0 = strate(I, L, S, N, _, M, V), E = strate(I, L, S, N, Ni1, M, V)
    ; Modif = en_mesure(M1) -> E0 = strate(I, L, S, N, Ni, _, V), E = strate(I, L, S, N, Ni, M1, V)
    ; Modif = en_versions(V1) -> E0 = strate(I, L, S, N, Ni, M, _), E = strate(I, L, S, N, Ni, M, V1) ).

test(entree_non_conforme, [forall(non_conforme(_, Modif, Cause))]) :-
    sig(S), entree(S, Modif, E),
    catch(( avec_strates([E], strates_de_la_politique(_)), R = accepte ), error(domain_error(R, _), _), true),
    assertion(R == Cause).
test(liste_attendue, [throws(error(type_error(list, _), _))]) :-
    sig(S), strate(s1, S, E), setup_call_cleanup(assertz(categories:strates_qualifiees(E), Ref), strates_de_la_politique(_), erase(Ref)).

:- end_tests(categories_strates).

:- begin_tests(categories_fusion).

classe_de(K, C) :- get_dict(classe, K, C).

code(Rang, Classe, Usage, _{usage: _{rang: Rang, classe: Usage}, categorie: _{classe: Classe, raison: "r", strate: null}}).

test(rang_1_inchange, [true(C == "conditionnel_qualifie")]) :-
    code(1, "conditionnel_qualifie", "exploratoire", J), categorie_fusionnee(J, K), classe_de(K, C).
test(rang_2_au_mieux_regle_3, [forall(member(Cl-U, ["etabli"-"certifie", "conditionnel_qualifie"-"exploratoire"]))]) :-
    code(2, Cl, U, J), categorie_fusionnee(J, K), get_dict(classe, K, C), get_dict(strate, K, St),
    assertion(C == "exploratoire_non_qualifie"), assertion(St == null).
test(rang_2_hors_categorie_reste, [true(C == "hors_categorie")]) :-
    code(2, "hors_categorie", "hors_usage", J), categorie_fusionnee(J, K), classe_de(K, C).
test(incoherence_avec_l_usage, [throws(error(domain_error(categorie_coherente_avec_l_usage, _), _))]) :-
    code(1, "hors_categorie", "exploratoire", J), categorie_fusionnee(J, _).

:- end_tests(categories_fusion).

:- begin_tests(categories_protocole).

test(version_1_10, [true(V == "1.10")]) :- protocole:version_protocole(V).
test(quatre_classes, [true(N == 4)]) :- protocole:classes_de_categorie(Cs), length(Cs, N).
% sans strate, l'identité de la politique est celle de la 1.9 ; avec, elle la couvre
test(identite_de_politique_sans_strate, [true(A == B)]) :-
    protocole:identite_de_politique([], A1, A2, A3), protocole:identite_de_politique([], [], B1, B2, B3), A = A1-A2-A3, B = B1-B2-B3.
test(identite_de_politique_avec_strate, [true(I1 \== I2)]) :-
    sig(S), strate(s1, S, E), strate(s2, S, E2),
    avec_strates([E], strates_de_la_politique(L1)), avec_strates([E2], strates_de_la_politique(L2)),
    protocole:identite_de_politique([], L1, I1, _, _), protocole:identite_de_politique([], L2, I2, _, _),
    assertion(sub_string(I1, 0, _, _, "politique-")).

:- end_tests(categories_protocole).

% --- De bout en bout par la traduction (sortie_noyau.pl) : le branchement des faits sur la décision ------------------------------

% une preuve réelle d'un code conditionnel, dont l'hypothèse est remplacée par une désignation supposée (le K d'essai n'en produit pas)
code_traduit(VersionsCourantes, Categorie) :-
    F = type(v(x), fruit),
    G = [texte("homme pomme"), doc(fr, inconnu), entite(e2, pomme, p_2), polarite(e2, pos), modalite(e2, affirme),
         portee(e2, represente), enonciateur(e2, auteur), passage(p_2, 6, 11)],
    signature(classe, requete('H', F), Sig),
    k04(connaissances_essai, [fr, en], K),
    setup_call_cleanup(
        ( retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          assertz(requetes_index:requete_compilee('H', fr, classe, requete('H', F), aucune, compilee, [], classe/1/[[type]])),
          codage:reindexer,
          assertz(codage:familles_justifiees([famille_justifiee(Sig, fr)]), R1),
          assertz(categories:fidelite_declaree('H', fr, etablie), R2),
          assertz(categories:strates_qualifiees([strate(s_fruit, fr, Sig, [designation], 'B', m1, versions("k", "b", "r"))]), R3) ),
        ( codage:coder(fr, G, indexe, [k(K), normaliser(non)], [code('H', conditionnel, [preuve(I, N, Rg, S, Js, _)], A)]),
          P = preuve(I, N, Rg, S, Js, [hyp(lecture_sens, designation_supposee(e2, fruit, pomme))]),
          variant_sha1(P, H),
          sortie_noyau:codes_vers_json(fr, reglage(300000, 30000, [], [H-"accepte"]), [code('H', conditionnel, [P], A)],
                                       kctx(K, "essai", "normal"), source(G, "texte", "homme pomme"), VersionsCourantes,
                                       sortie([J], _, _, _)),
          get_dict(categorie, J, Categorie) ),
        ( erase(R1), erase(R2), erase(R3), retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
          codage:reindexer )).

:- begin_tests(categories_traduction).

test(conditionnel_qualifie_de_bout_en_bout, [true(C-S == "conditionnel_qualifie"-"s_fruit")]) :-
    code_traduit(versions("k", "b", "r"), Cat), get_dict(classe, Cat, C), get_dict(strate, Cat, S).
test(autres_versions_courantes, [true(C-R == "exploratoire_non_qualifie"-"règle 2 : strate mesurée sur d'autres versions")]) :-
    code_traduit(versions("k2", "b", "r"), Cat), get_dict(classe, Cat, C), get_dict(raison, Cat, R).

:- end_tests(categories_traduction).
