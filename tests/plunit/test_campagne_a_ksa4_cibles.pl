:- encoding(utf8).
/*  KSA-4 : les cas ciblés CF-07 à CF-13 (amendement du 20/12 de la campagne A, § 2.5 ; CF-12 et CF-13 : formes X1 et X2 de la revue du 20/12) rejoués par le NOYAU.

    SPÉCIFICATION : /home/user/donnees/etudes/arbitrages_ca_1912/AMENDEMENT_CAMPAGNE_A_V2.md, § 2.5 ; SPEC_CE.md, § 7 (A1).
    Les attendus sont ceux de tests/plunit/donnees_campagne_a/ksa_cas_ksa4.pl : CF-07 d'après le tableau de l'amendement ; CF-08 à CF-11
    (« à rejouer ») fixés après confrontation aux oracles O1 et O2 (tests/test_oracle_ksa4_cibles.py), jamais d'après la seule sortie du
    noyau. Un désaccord noyau/oracle est une ESCALADE : le test qui échoue ici ne s'ajuste pas.

    Ce que le fichier lit du code : les noms, signatures et formats (ksa_harnais:ksa_executer/2, ksa_struct:ksa_conflits/2, ksa_cas4).
    Aucune donnée générée ; les K sont construits en mémoire (modules temporaires).

    Groupes :
      ksa4_noyau     chaque attendu du fichier : statut sous K, sous K⁻ (variante sans les arêtes réfutées), en attestees_seules ; hypothèses vides
                     pour `etablie` ; aucun constat du harnais (le noyau, la vue de référence et le vérificateur s'accordent) ;
      ksa4_structure les conflits déclarés égalent les conflits structurels (F2-M) ; K⁻ = K moins exactement les arêtes réfutées ; CF-11 n'en a aucune ;
                     les bornes d'O2 : seule la borne des atomes de requête (4 feuilles de Q6) est dépassée, et seulement pour Q6 ;
      ksa4_jeu       KSA-4 est une étiquette distincte, KSA-3 garde son fichier et ses 77 cas.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module('campagne_a/ksa_k').
:- use_module('campagne_a/ksa_struct').
:- use_module('campagne_a/ksa_instances').
:- use_module('campagne_a/ksa_harnais').
:- use_module('campagne_a/ksa_cas4').

:- set_test_options([output(on_failure)]).

% les attendus du fichier de données : attendu(Cas, Mode, KNom, Statut, Hyps)
attendu_de(Cas, Mode, KNom, Statut, Hyps) :-
    ksa4_charger,
    ksa_cas_ksa4:ksa_cas(Cas, _, KBase, _, _, _, _, As, _),
    member(attendu(Cond, Statut, Hyps, _, _, _), As),
    (   memberchk(mode(Mode), Cond) -> true ; memberchk(modes(Ms), Cond) -> member(Mode, Ms) ; Mode = complet ),
    (   memberchk(k(KNom), Cond) -> true ; KNom = KBase ).

% le noyau sur une instance : Statut, les hypothèses de chaque preuve, les constats du harnais
noyau_de(Inst, Statut, Hss, Anoms, Bilan) :-
    ksa_executer(Inst, Res),
    get_dict(bilan, Res, Bilan), get_dict(anomalies, Res, Anoms), get_dict(etapes, Res, Es),
    (   memberchk(noyau-ok(noyau(Statut, _, _, Hss, _)), Es) -> true ; Statut = aucun, Hss = [] ).

:- begin_tests(ksa4_noyau).

test(les_sept_cas_sont_presents) :-
    ksa4_cas_ids(Ids), assertion(Ids == [cf_07, cf_08, cf_09, cf_10, cf_11, cf_12, cf_13]).

% chaque attendu du fichier (un K nommé et un mode) : le statut du noyau
test(statut_de_chaque_attendu) :-
    findall(c(Cas, Mode, KNom, St), attendu_de(Cas, Mode, KNom, St, _), Cs),
    assertion(Cs \== []),
    length(Cs, N), assertion(N =:= 21),                                   % 3 + 3 + 3 + 3 + 2 + 2 + 5
    forall(member(c(Cas, Mode, KNom, StAtt), Cs),
           (   ksa4_instance(Cas, Mode, KNom, I), noyau_de(I, St, _, _, Bilan),
               assertion(Bilan == ok),
               (   St == StAtt -> true
               ;   format(user_error, "ECART ~w ~w ~w : attendu ~w, noyau ~w~n", [Cas, Mode, KNom, StAtt, St]), fail ) )).

% une conclusion `etablie` est sans hypothèse, dans chaque preuve
test(etablie_sans_hypothese) :-
    forall(( attendu_de(Cas, Mode, KNom, etablie, []) ),
           (   ksa4_instance(Cas, Mode, KNom, I), noyau_de(I, etablie, Hss, _, _),
               assertion(Hss \== []), forall(member(Hs, Hss), assertion(Hs == [])) )).

% la vue de référence, le vérificateur et le noyau s'accordent (aucun constat du harnais), sous K, sous K⁻ et en attestees_seules
test(aucun_constat_du_harnais) :-
    forall(( attendu_de(Cas, Mode, KNom, _, _) ),
           (   ksa4_instance(Cas, Mode, KNom, I), noyau_de(I, _, _, Anoms, Bilan),
               assertion(Bilan == ok),
               (   Anoms == [] -> true ; format(user_error, "CONSTAT ~w ~w ~w : ~q~n", [Cas, Mode, KNom, Anoms]), fail ) )).

% négatif : sous K⁻, aucun des cas INC-6 / L1 n'est certifié ; positif : sous K, ils le sont (K plus fort que K⁻)
test(k_plus_fort_que_k_moins_pour_cf07_a_cf10) :-
    forall(member(Cas-KM, [cf_07-k_cf07_sans_arete, cf_08-k_cf08_sans_arete, cf_09-k_cf09_sans_arete, cf_10-k_cf10_sans_arete]),
           (   ksa4_instance(Cas, complet, I), noyau_de(I, S, _, _, _), assertion(S == etablie),
               ksa4_instance(Cas, complet, KM, IM), noyau_de(IM, SM, _, _, _), assertion(SM == non_certifiee) )).

% cas limite : CF-11 n'a pas d'arête réfutée, il n'existe pas de variante K⁻ : K = K⁻, et le statut est `etablie` aussi
test(cf11_k_egal_k_moins) :-
    ksa4_instance(cf_11, complet, I), noyau_de(I, S, _, _, _), assertion(S == etablie),
    get_dict(marques, I, Ms), ksa_struct:ksa_conflits(Ms, Cs), assertion(Cs == []).

% cas limite : CF-08 en attestees_seules : les deux alias proposés (dont alias(i_a, i_r), que K⁻ garde) sont invisibles : etablie ; sous K⁻ (complet) : non_certifiee
test(cf08_alias_ar_garde_par_k_moins_mais_invisible_en_attestees_seules) :-
    ksa4_instance(cf_08, attestees_seules, I), noyau_de(I, S, _, _, _), assertion(S == etablie),
    ksa4_instance(cf_08, complet, k_cf08_sans_arete, IM), noyau_de(IM, SM, _, _, _), assertion(SM == non_certifiee),
    get_dict(marques, IM, Ms), assertion(memberchk(prop(alias(i_a, i_r), _), Ms)).


% CF-12 (forme X1 de la revue du 20/12 : p ~ m ~ q, distincts(p, q)) : `etablie` sous K, aucune arête réfutée (K = K⁻), et la limite L-INC6 non couverte par la garde ;
% la structure le dit : le chemin réfuté reste, et la vérité est vide (lecture d'O2 : 0 monde, tests/test_oracle_ksa4_cibles.py)
test(cf12_x1_k_egal_k_moins_chemin_refute_et_verite_vide) :-
    ksa4_instance(cf_12, complet, I), noyau_de(I, S, Hss, _, _), assertion(S == etablie), forall(member(Hs, Hss), assertion(Hs == [])),
    get_dict(marques, I, Ms), get_dict(lt, I, LT), get_dict(graphe, I, G),
    ksa_struct:ksa_conflits(Ms, Cs), assertion(Cs == []),
    assertion(ksa_struct:ksa_chemin_refute_restant(Ms)),
    assertion(ksa_struct:ksa_verite_vide_structurelle(Ms, LT, G)).

% le négatif de CF-12 : le même K sans le chemin est `non_certifiee` (INC-6 mord), sans chemin réfuté restant ; en attestees_seules (alias invisibles) aussi
test(cf12_sans_le_chemin_inc6_mord) :-
    ksa4_instance(cf_12, complet, I0), get_dict(marques, I0, Ms0),
    exclude([M]>>( M = prop(alias(_, _), _) ), Ms0, Ms1),
    put_dict(marques, I0, Ms1, I1), noyau_de(I1, S, _, _, _), assertion(S == non_certifiee),
    assertion(\+ ksa_struct:ksa_chemin_refute_restant(Ms1)),
    ksa4_instance(cf_12, attestees_seules, IA), noyau_de(IA, SA, _, _, _), assertion(SA == non_certifiee).

% CF-13 (forme X2 : F2-L1 plus un chemin parallèle) : K a une arête réfutée, K⁻ la perd, et reste `etablie` (le chemin parallèle y est resté) ; sans le chemin
% parallèle (F2-L1 seule) K⁻ est `non_certifiee`
test(cf13_k_moins_garde_le_chemin_parallele) :-
    ksa4_instance(cf_13, complet, I), noyau_de(I, S, _, _, _), assertion(S == etablie),
    get_dict(marques, I, Ms), ksa_struct:ksa_conflits(Ms, Cs), assertion(Cs = [conflit(i_i, i_j, chemin)]),
    assertion(ksa_struct:ksa_chemin_refute_restant(Ms)),
    ksa4_instance(cf_13, complet, k_cf13_sans_arete, IM), noyau_de(IM, SM, _, _, _), assertion(SM == etablie),
    get_dict(marques, IM, MsM), assertion(\+ memberchk(prop(alias(i_i, i_j), _), MsM)), assertion(memberchk(prop(alias(i_m, i_n), _), MsM)),
    % le négatif : sans le chemin parallèle, K⁻ perd la certification et aucun chemin réfuté ne reste
    ksa4_instance(cf_13, complet, k_cf13_sans_chemin, I2), noyau_de(I2, S2, _, _, _), assertion(S2 == etablie),
    get_dict(marques, I2, Ms2), assertion(\+ ksa_struct:ksa_chemin_refute_restant(Ms2)),
    ksa4_instance(cf_13, complet, k_cf13_sans_chemin_sans_arete, I3), noyau_de(I3, S3, _, _, _), assertion(S3 == non_certifiee).

% le critère « chemin réfuté restant » sur les autres cas ciblés : CF-11 (aucune arête réfutée mais un chemin réfuté : X1 dans le cadre INC-5) en a un, les autres cas
% de la limite par arête réfutée (CF-07 à CF-10) n'en ont pas
test(chemin_refute_restant_sur_les_cas_cibles) :-
    forall(member(Cas-Att, [cf_07-non, cf_08-non, cf_09-non, cf_10-non, cf_11-oui, cf_12-oui, cf_13-oui]),
           (   ksa4_instance(Cas, complet, I), get_dict(marques, I, Ms),
               (   ksa_struct:ksa_chemin_refute_restant(Ms) -> Obs = oui ; Obs = non ),
               (   Obs == Att -> true ; format(user_error, "chemin réfuté restant ~w : ~w, attendu ~w~n", [Cas, Obs, Att]), fail ) )).

:- end_tests(ksa4_noyau).

:- begin_tests(ksa4_structure).

% F2-M : les conflits déclarés par construction égalent les conflits que la structure du K donne (U-V peut être écrit dans l'un ou l'autre ordre)
test(conflits_declares_egalent_les_conflits_structurels) :-
    ksa4_cas_ids(Ids),
    forall(member(Cas, Ids),
           (   ksa4_instance(Cas, complet, I), get_dict(marques, I, Ms),
               ksa_struct:ksa_conflits(Ms, Cs),
               findall(U-V-T, member(conflit(U, V, T), Cs), Obs0), msort(Obs0, Obs),
               findall(U-V-T, member(conflit_declare(U, V, T), Ms), Dec0), msort(Dec0, Dec),
               (   Obs == Dec -> true ; format(user_error, "CONFLITS ~w : structure ~q, declares ~q~n", [Cas, Obs, Dec]), fail ) )).

% K⁻ de chaque variante : les marques de K moins exactement les arêtes d'alias réfutées (et leur métadonnée), rien d'autre
test(k_moins_est_k_sans_les_aretes_refutees) :-
    forall(member(Cas-KM, [cf_07-k_cf07_sans_arete, cf_08-k_cf08_sans_arete, cf_09-k_cf09_sans_arete, cf_10-k_cf10_sans_arete]),
           (   ksa4_instance(Cas, complet, I), get_dict(marques, I, Ms), ksa_struct:ksa_conflits(Ms, Cs),
               findall(M, ( member(M, Ms),
                            \+ ( member(conflit(U, V, _), Cs), ( M = prop(alias(U, V), _) ; M = prop(alias(V, U), _) ) ),
                            \+ ( M = conflit_declare(_, _, _) ) ),
                       Attendues0),
               ksa4_marques(KM, MsM), exclude([M]>>( M = conflit_declare(_, _, _) ), MsM, MsM1),
               msort(Attendues0, A), msort(MsM1, B),
               (   A == B -> true ; format(user_error, "K- ~w : ~q ~q~n", [Cas, A, B]), fail ) )).

% les bornes du fragment d'O2 (§ 3.1) : Q6 a quatre feuilles et dépasse seulement la borne des atomes de requête (3) ; CF-10 et CF-11 sont dans les bornes
test(bornes_d_o2) :-
    forall(member(Cas-Att, [cf_07-[depasse(atomes_de_requete, 4, 3)], cf_08-[depasse(atomes_de_requete, 4, 3)], cf_09-[depasse(atomes_de_requete, 4, 3)],
                            cf_10-[], cf_11-[], cf_12-[depasse(atomes_de_requete, 4, 3)], cf_13-[]]),
           (   ksa4_instance(Cas, complet, I),
               get_dict(marques, I, Ms), get_dict(lt, I, LT), get_dict(lq, I, LQ), get_dict(graphe, I, G), get_dict(requete, I, R),
               ksa_struct:ksa_bornes(Ms, LT, LQ, G, R, Dep), assertion(Dep == Att) )).

% la validité de K (INV-K1, INV-K5, INV-X1) dans les deux modes : aucune violation structurelle
test(les_k_sont_valides_dans_les_deux_modes) :-
    ksa4_cas_ids(Ids),
    forall(( member(Cas, Ids), member(Mode, [complet, attestees_seules]) ),
           (   ksa4_instance(Cas, Mode, I), get_dict(marques, I, Ms), ksa_struct:ksa_invalidite(Mode, Ms, Vs), assertion(Vs == []) )).

:- end_tests(ksa4_structure).

:- begin_tests(ksa4_jeu).

test(etiquette_ksa4_et_ksa3_inchange) :-
    ksa4_charger, assertion(ksa_cas_ksa4:version_jeu('KSA-4', _)),
    ksa_charger_cas,
    assertion(ksa_cas:version_jeu('KSA-3', _)),
    ksa_cas_ids(Ids), length(Ids, N), assertion(N == 77),
    % les sept cas ne sont PAS dans KSA-3 (leurs identifiants ne s'y trouvent pas)
    forall(member(C, [cf_07, cf_08, cf_09, cf_10, cf_11, cf_12, cf_13]), assertion(\+ memberchk(C, Ids))).

% négatif : le fichier de données n'est pas confondu avec celui de KSA-3 (deux modules, deux fichiers)
test(deux_fichiers_deux_modules) :-
    ksa4_fichier(F4), ksa_fichier_cas(F3), assertion(F4 \== F3),
    ksa4_charger, ksa_charger_cas,
    assertion(\+ ksa_cas:ksa_cas(cf_07, _, _, _, _, _, _, _, _)),
    assertion(\+ ksa_cas_ksa4:ksa_cas(cf_01, _, _, _, _, _, _, _, _)).

:- end_tests(ksa4_jeu).
