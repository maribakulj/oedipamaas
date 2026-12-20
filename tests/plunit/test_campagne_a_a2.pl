:- encoding(utf8).
/*  Campagne A, lot A2 : tests du module de K de la couche I, des générateurs F1 à F10, de l'export JSON et du harnais
    (SPEC_CAMPAGNE_A.md, § 1.1, § 3.1, § 4.3, § 7 ligne A2 ; tests/plunit/campagne_a/, tests/plunit/donnees_campagne_a/).

    Ce que ces tests vérifient (et rien de plus : ils ne lisent AUCUN attendu des 77 cas, ils ne comparent jamais un statut du noyau
    à un attendu ; c'est le lot A7) :
      ksa_k            les fondements rendus par le module de K, la visibilité par mode, la clé du K réel, la provenance de ksa_cas.pl
      ksa_cas          les 77 cas se chargent, par famille ; les conflits déclarés égalent les conflits structurels ; le graphe est celui
                       de t_harnais:graphe_de/3
      ksa_gen          reproductibilité (même graine, mêmes empreintes ; autre graine, autres cas ; indépendance de l'ordre), effectifs,
                       bornes du fragment d'O2, validité des K, couverture ≥ 5 % du mécanisme visé de chaque famille
      ksa_export       aller-retour de chaque instance (JSON relu, instance reconstruite, vue recalculée), fichiers identiques d'une
                       exécution à l'autre, le dépôt refuse la sortie
      ksa_harnais      les 77 cas s'exécutent dans les deux modes, sans erreur hors celles que le cas annonce ; la structure et le noyau
                       s'accordent sur la validité d'un K généré ; l'exécution est déterministe
    La taille est celle d'un sous-ensemble court pour la CI (cas ciblés + quelques dizaines de cas générés par famille, § 6 : « ne bloque
    pas les tests du noyau »). OEDIPAMAAS_CAS_CAMPAGNE_A (entier) change le nombre de cas générés par famille (défaut 40).
    Aucune dépendance à /home/user/donnees.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module('campagne_a/ksa_k').
:- use_module('campagne_a/ksa_gen').
:- use_module('campagne_a/ksa_struct').
:- use_module('campagne_a/ksa_couverture').
:- use_module('campagne_a/ksa_instances').
:- use_module('campagne_a/ksa_export').
:- use_module('campagne_a/ksa_harnais').
:- use_module('campagne_a/ksa_cli', []).

:- set_test_options([output(on_failure)]).

nb_cas(N) :-
    (   getenv('OEDIPAMAAS_CAS_CAMPAGNE_A', A), A \== ''
    ->  ( atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; domain_error('OEDIPAMAAS_CAS_CAMPAGNE_A : un entier >= 1', A) )
    ;   N = 40 ).

% =====================================================================================================================
:- begin_tests(ksa_k).

marques_exemple([att(designe(en,'DAVID',i_d), r1), prop(designe(en,'DAVID',i_e), r2), post(p_clot, exhaustif(designe(en,'DAVID')), r3),
                 cont(alias(i_d,i_x), r4), prop(alias(i_d,i_y), r5), att(distincts(i_d,i_z,src), r6)]).

test(cle_du_k_reel) :-
    ksa_cle_de_nom('Pâris', C1), ksa_cle_de_nom('Paris', C2),
    assertion(C1 == 'PARIS'), assertion(C2 == 'PARIS'),
    marques_exemple(Ms),
    ksa_k_temporaire(t_cle, complet, Ms, [], [K]>>( K:cle_de_nom('Pâris', C), assertion(C == 'PARIS') )),
    upcase_atom('Pâris', Naif), assertion(Naif \== 'PARIS').

test(fondements_des_marques) :-
    marques_exemple(Ms),
    ksa_k_temporaire(t_fond, complet, Ms, [], ksa_k_fondements_ok).

test(un_fondement_par_fait_visible) :-
    marques_exemple(Ms),
    ksa_k_temporaire(t_k1, complet, Ms, [], [K]>>( forall(( K:designe(L, C, I) ), ( findall(Fo, K:fondement(designe(L, C, I), Fo), Fos), assertion(Fos = [_]) )) )).

test(visibilite_attestees_seules) :-
    marques_exemple(Ms),
    ksa_vue(attestees_seules, Ms, Vue),
    findall(F, member(v(F, _), Vue), Fs),
    % les faits certains seulement ; la clé (en, DAVID) a un designe non certain retiré : sa clôture (postulée) disparaît (INV-K4 étendu)
    assertion(Fs == [designe(en,'DAVID',i_d), distincts(i_d,i_z,src)]),
    ksa_vue(complet, Ms, Vc), length(Vc, N), assertion(N == 6).

test(marques_arite_1_admises) :-
    ksa_marque_normale(att(designe(en,'A',i_a)), M1), assertion(M1 == att(designe(en,'A',i_a), sans_ref)),
    ksa_marque_normale(post(p, exhaustif(designe(en,'A'))), M2), assertion(M2 == post(p, exhaustif(designe(en,'A')), sans_ref)).

test(sans_fondement_et_multi_fondement) :-
    ksa_k_temporaire(t_inv, complet,
                     [sans_fondement(designe(en,'A',i_a)),
                      multi_fondement(designe(en,'B',i_b), [att(designe(en,'B',i_b), r1), prop(designe(en,'B',i_b), r2)])], [],
                     [K]>>( assertion(\+ K:fondement(designe(en,'A',i_a), _)),
                            findall(Fo, K:fondement(designe(en,'B',i_b), Fo), Fos), assertion(length(Fos, 2)) )),
    % ils restent visibles dans les deux modes (ce sont des fautes de K)
    ksa_vue(attestees_seules, [sans_fondement(designe(en,'A',i_a))], V), assertion(V == [v(designe(en,'A',i_a), aucun)]).

test(provenance_de_ksa_cas_egale_la_definition_du_module) :-
    ksa_charger_cas,
    ksa_cas_ids(Ids), assertion(Ids \== []),
    ksa_instances_ksa1(Is),
    findall(Ref, ( member(I, Is), get_dict(marques, I, Ms), member(M, Ms), marque_ref(M, Ref) ), Refs0),
    sort(Refs0, Refs), assertion(Refs \== []),
    forall(member(Ref, Refs),
           ( ksa_cas:ksa_prov(Ref, P1), ksa_prov_defaut(Ref, P2), assertion(P1 == P2),
             ksa_cas:ksa_prov_conteste(Ref, C1), ksa_prov_conteste_defaut(Ref, C2), assertion(C1 == C2) )).

marque_ref(att(_, R), R). marque_ref(prop(_, R), R). marque_ref(cont(_, R), R). marque_ref(post(_, _, R), R).
marque_ref(multi_fondement(_, Ms), R) :- member(M, Ms), marque_ref(M, R).

:- end_tests(ksa_k).

% les fondements attendus d'après la spécification § 1.1 (écrits d'après le texte de la spécification, non d'une sortie)
ksa_k_fondements_ok(K) :-
    P1 = prov(essai_campagne_a, relecteur(fixture_campagne_a), r1), P2 = prov(essai_campagne_a, relecteur(fixture_campagne_a), r2),
    P3 = prov(essai_campagne_a, relecteur(fixture_campagne_a), r3),
    PC = prov(essai_campagne_a, relecteur(fixture_campagne_a), r4, [j(r4, 1), j(r4, 2)]),
    P5 = prov(essai_campagne_a, relecteur(fixture_campagne_a), r5),
    assertion(K:fondement(designe(en,'DAVID',i_d), attestee(P1))),
    assertion(K:fondement(designe(en,'DAVID',i_e), hypothese(connaissance_non_attestee, P2, conditions(en, essai)))),
    assertion(K:fondement(exhaustif(designe(en,'DAVID')), postulat(p_clot, P3))),
    assertion(K:fondement(alias(i_d,i_x), hypothese(connaissance_contestee, PC, conditions(toutes, essai)))),
    assertion(K:fondement(alias(i_d,i_y), hypothese(connaissance_non_attestee, P5, conditions(toutes, essai)))),
    assertion(K:version(ksa('KSA-3', t_fond, complet))).

% =====================================================================================================================
:- begin_tests(ksa_cas).

test(les_77_cas_par_famille) :-
    ksa_cas_ids(Ids), length(Ids, N), assertion(N == 77),
    forall(member(F-Eff, [f1-8, f2-6, f3-8, f4-9, f5-6, f6-6, f7-8, f8-12, f9-8, f10-6]),
           ( aggregate_all(count, ksa_cas:ksa_cas(_, F, _, _, _, _, _, _, _), C), assertion(F-C == F-Eff) )).

% KSA-2 : l'étiquette du jeu, la trace de la version précédente (SPEC_CAMPAGNE_A.md, § 3.3), et le cas f4_09 (séparateur de MN12) dans sa famille
test(version_du_jeu_et_trace_de_ksa1) :-
    ksa_charger_cas,
    assertion(ksa_cas:version_jeu('KSA-3', _)),
    assertion(ksa_cas:version_jeu_anterieure('KSA-2', _, 'ec035818d097de8055a957a963c4e6df725f5066fbaccaae30dd197cd6a6084e')),
    assertion(ksa_cas:version_jeu_anterieure('KSA-1', _, '654005bd12a51b2fc9e9549f44db41d14e7fee38d7cba66909eb14cfed8fdca9')),
    assertion(ksa_cas:ksa_cas(f4_09, f4, _, _, _, _, _, _, _)).

test(chaque_cas_a_une_instance_par_mode) :-
    ksa_cas_ids(Ids),
    forall(( member(Id, Ids), member(M, [complet, attestees_seules]) ),
           ( ksa_instances_du_cas(Id, Is), once(( member(I, Is), get_dict(mode, I, M), get_dict(cas, I, Id) )) )),
    ksa_instances_ksa1(Is), length(Is, N), assertion(N >= 152),
    findall(Id, ( member(I, Is), get_dict(id, I, Id) ), Iids), sort(Iids, S), length(S, NS), assertion(NS == N).

% les conflits déclarés (conflit_declare/3, § 2.2) sont ceux que la structure du K donne (F2-M : « ses comptes doivent égaler les
% conflits déclarés par construction »)
test(conflits_declares_egaux_aux_conflits_structurels) :-
    ksa_instances_ksa1(Is),
    findall(Id-Decl-Struct,
            ( member(I, Is), get_dict(marques, I, Ms), get_dict(id, I, Id),
              findall(P-T, ( member(conflit_declare(U, V, T), Ms), msort([U, V], P) ), Decl0), sort(Decl0, Decl),
              ksa_conflits(Ms, Cs), findall(P-T, ( member(conflit(U, V, T), Cs), msort([U, V], P) ), S0), sort(S0, Struct) ),
            Triples),
    findall(Id, ( member(Id-D-S, Triples), D \== S ), Ecarts),
    assertion(Ecarts == []).

test(graphe_du_harnais_egal_a_celui_de_t_harnais) :-
    load_files('donnees_noyau04/t_harnais', [silent(true), if(not_loaded)]),
    ksa_charger_cas,
    findall(LT-Fs, ( ksa_cas:ksa_cas(_, _, _, LT, _, GNom, _, _, _), ksa_cas:ksa_graphe(GNom, Fs) ), Gs0), sort(Gs0, Gs),
    forall(member(LT-Fs, Gs), ( ksa_graphe_de(LT, Fs, G1), t_harnais:graphe_de(LT, Fs, G2), assertion(G1 == G2) )).

:- end_tests(ksa_cas).

% =====================================================================================================================
:- begin_tests(ksa_gen).

test(effectifs) :-
    forall(member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9]), ksa_effectif(F, 1000)), ksa_effectif(f10, 300),
    ksa_graines(Gs), length(Gs, 3), sort(Gs, S), length(S, 3).

test(meme_graine_memes_empreintes) :-
    nb_cas(N), ksa_graines([G|_]),
    forall(member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]),
           ( empreintes(F, G, N, E1), empreintes(F, G, N, E2), assertion(E1 == E2) )).

test(autre_graine_autres_cas) :-
    nb_cas(N), ksa_graines([G1, G2|_]),
    forall(member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]),
           ( empreintes(F, G1, N, E1), empreintes(F, G2, N, E2), assertion(E1 \== E2) )).

test(un_cas_ne_depend_pas_de_l_ordre_de_generation) :-
    ksa_graines([G|_]),
    forall(member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]),
           ( ksa_gen_cas(F, G, 7, C1), forall(between(0, 6, I), ksa_gen_cas(F, G, I, _)), ksa_gen_cas(F, G, 7, C2), assertion(C1 == C2) )).

test(empreinte_figee_d_un_cas_de_reference) :-
    % l'empreinte d'un cas de référence est écrite ici : un changement de générateur, de pool de noms ou de pseudo-aléa la change
    ksa_gen_cas(f8, 17120001, 12, C), ksa_empreinte_cas(C, H),
    assertion(H == 'c5c615a44a305758d6ade57e5323120bcca052b02701b5c5c850d567e60a19e7').

% les K de F1 à F9 sont valides dans les deux modes, ceux de F10 invalides ; les bornes du fragment d'O2 ; la couverture ≥ 5 %
test(couverture_validite_et_bornes_par_famille_et_graine) :-
    ksa_graines(Gs),
    forall(( member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]), member(G, Gs) ),
           ( ksa_couverture(F, G, 300, couv(F, G, 300, Valides, Invalides, _, SousSeuil, Bornes)),
             assertion(F-G-SousSeuil == F-G-[]), assertion(F-G-Bornes == F-G-0),
             (   F == f10 -> assertion(Valides == 0) ; assertion(Invalides == 0) ) )).

test(mecanismes_rares_d_un_cas_ciblé_sont_reconnus_par_la_structure) :-
    % le cas AMNON (CF3-01) est un conflit direct isolé et INC-6 peut mordre ; le cas du chemin (CF-03) est un conflit sur chemin
    ksa_instances_du_cas(cf3_01, [I|_]), get_dict(marques, I, Ms), get_dict(graphe, I, G), get_dict(requete, I, Q), get_dict(lt, I, LT), get_dict(lq, I, LQ),
    ksa_flags(f8, Ms, LT, LQ, G, Q, Fl), assertion(memberchk(conflit_direct, Fl)), assertion(memberchk(inc6_alias_refute, Fl)),
    ksa_instances_du_cas(cf_03, [I3|_]), get_dict(marques, I3, M3),
    ksa_conflits(M3, Cs), assertion(Cs == [conflit(i_i, i_j, chemin)]).

:- end_tests(ksa_gen).

empreintes(F, G, N, Es) :-
    findall(H, ( between(1, N, I1), I is I1 - 1, ksa_gen_cas(F, G, I, C), ksa_empreinte_cas(C, H) ), Es).

% =====================================================================================================================
:- begin_tests(ksa_export).

test(aller_retour_des_instances_ksa1) :-
    ksa_instances_ksa1(Is),
    forall(member(I, Is), ( ksa_aller_retour(I, P), get_dict(id, I, Id), assertion(Id-P == Id-[]) )).

test(aller_retour_des_instances_generees) :-
    nb_cas(N), N1 is min(N, 25), ksa_graines([G|_]),
    forall(( member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]), between(1, N1, I1), I is I1 - 1, member(M, [complet, attestees_seules]) ),
           ( ksa_instance_generee(F, G, I, M, Inst), ksa_aller_retour(Inst, P), get_dict(id, Inst, Id), assertion(Id-P == Id-[]) )).

test(champs_du_format) :-
    ksa_instances_du_cas(ca_06, Is), Is = [I|_], ksa_export_instance(I, obj(Ps)),
    forall(member(K, [format, instance, id, famille, mode, 'LT', 'LQ', politique, inc, faits, vue, vue_lexicale, cles, graphe, requete, conflits_declares]),
           assertion(memberchk(K-_, Ps))),
    memberchk(vue-Vue, Ps), assertion(is_list(Vue)),
    memberchk(cles-obj(Cles), Ps), assertion(memberchk("david"-"DAVID", Cles)).

test(fichier_identique_d_une_ecriture_a_l_autre) :-
    ksa_instances_du_cas(cf_01, Is),
    tmp_file(ksa_a, F1), tmp_file(ksa_b, F2),
    ksa_ecrire_instances(F1, Is), ksa_ecrire_instances(F2, Is),
    ksa_sha256_fichier(F1, H1), ksa_sha256_fichier(F2, H2), assertion(H1 == H2),
    ksa_lire_instances(F1, Os), length(Is, N), length(Os, N2), assertion(N == N2),
    delete_file(F1), delete_file(F2).

test(non_ascii_echappe) :-
    ksa_instances_du_cas(ch_03, Is), Is = [I|_],
    tmp_file(ksa_c, F), ksa_ecrire_instances(F, [I]),
    read_file_to_codes(F, Cs, []), assertion(\+ ( member(C, Cs), C > 127 )),
    ksa_lire_instances(F, [O]), get_dict(cles, O, Cles), get_dict('Pâris', Cles, V), assertion(V == "PARIS"),
    delete_file(F).

test(erreur_nommee_pour_un_fait_hors_format) :-
    catch(ksa_export:fait_json(truc(a), _), error(domain_error(fait_de_k_exportable, truc(a)), _), true).

test(le_depot_refuse_la_sortie) :-
    ksa_cli:ici(Ici),
    absolute_file_name('../../..', Racine, [relative_to(Ici), file_type(directory)]),
    atom_concat(Racine, '/tests/sortie_interdite', Interdit),
    catch(ksa_cli:controler_sortie(Interdit), error(sortie_dans_le_depot(_), _), true),
    tmp_file(ksa_ok, Ok), ksa_cli:controler_sortie(Ok).

:- end_tests(ksa_export).

% =====================================================================================================================
:- begin_tests(ksa_harnais).

test(les_76_cas_s_executent_dans_les_deux_modes_sans_erreur_imprevue, [true(Erreurs == [])]) :-
    ksa_instances_ksa1(Is),
    ksa_executer_tout(Is, Rs),
    findall(Id-B, ( member(R, Rs), get_dict(bilan, R, B), B = erreur(_, _), get_dict(id, R, Id) ), Erreurs).

test(chaque_cas_a_les_deux_modes_executes) :-
    ksa_cas_ids(Ids),
    forall(( member(Id, Ids), member(M, [complet, attestees_seules]) ),
           ( ksa_instances_du_cas(Id, Is), member(I, Is), get_dict(mode, I, M), get_dict(inc, I, none), get_dict(politique, I, historique), !,
             ksa_executer(I, R), get_dict(bilan, R, B), assertion(( B == ok ; B = erreur_prevue(_, _) )) )).

test(les_sauts_sont_dits_jamais_silencieux) :-
    ksa_instances_ksa1(Is), ksa_executer_tout(Is, Rs), ksa_resume(Rs, resume(N, Bilans, _)),
    assertion(N >= 152),
    forall(member(G-_, Bilans), assertion(memberchk(G, [ok, erreur_prevue, saute(inc), saute(politique)]))),
    % les sauts : seulement un interrupteur d'INC-6 (propre aux oracles) ou la politique à index
    forall(( member(R, Rs), get_dict(bilan, R, saute(Raison)) ), assertion(( Raison = inc(_) ; Raison = politique(rang_traduction_cumule, _) ))).

test(la_politique_adverse_du_banc_s_execute_puis_est_retiree) :-
    ksa_instances_du_cas(cf26_06, Is),
    member(I, Is), get_dict(politique, I, prefere_n2), !,
    ksa_executer(I, R), get_dict(bilan, R, B), assertion(B == ok),
    assertion(\+ preference:politique(prefere_n2, _, _)).

test(la_sortie_json_est_calculee_avec_les_postulats) :-
    ksa_instances_du_cas(ca_03, [I|_]), ksa_executer(I, R),
    get_dict(etapes, R, Es), memberchk(sortie-ok(sortie(Codes, _, _)), Es),
    assertion(Codes = [c(_, "etabli", [p_clot_david], false, _)]).

test(execution_deterministe) :-
    ksa_instances_ksa1(Is), findall(I, ( member(I, Is), get_dict(cas, I, C), memberchk(C, [ca_06, cf_03, cf26_01, f8_01, f10_01]) ), Is1),
    Is1 \== [],
    ksa_executer_tout(Is1, R1), ksa_executer_tout(Is1, R2),
    maplist(signature, R1, S1), maplist(signature, R2, S2), assertion(S1 == S2).
signature(R, Id-Genre-Statut) :-
    get_dict(id, R, Id), get_dict(bilan, R, B), functor(B, Genre, _),
    get_dict(etapes, R, Es),
    (   memberchk(noyau-ok(noyau(S, N, C, Hs, _)), Es) -> Statut = noyau(S, N, C, Hs)
    ;   memberchk(noyau-exc(error(T, _)), Es) -> Statut = exc(T)
    ;   Statut = aucun ).

% sur les cas générés : le noyau lève une erreur de K exactement quand la structure dit que le K est invalide (le noyau contrôle ses
% préconditions à la première utilisation)
test(les_cas_generes_s_executent_et_la_structure_dit_l_invalidite) :-
    nb_cas(N), N1 is min(N, 20), ksa_graines([G|_]),
    forall(( member(F, [f1, f2, f3, f4, f5, f6, f7, f8, f9, f10]), between(1, N1, I1), I is I1 - 1, member(M, [complet, attestees_seules]) ),
           ( ksa_instance_generee(F, G, I, M, Inst), ksa_executer(Inst, R), get_dict(id, R, Id), get_dict(bilan, R, B),
             get_dict(marques, Inst, Ms), ksa_invalidite(M, Ms, Viol),
             (   Viol == [] -> assertion(Id-B == Id-ok)
             ;   assertion(Id-B = Id-erreur_prevue(noyau, error(_, _))) ) )).

:- end_tests(ksa_harnais).
