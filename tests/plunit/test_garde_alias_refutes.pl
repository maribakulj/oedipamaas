:- encoding(utf8).
/*  Le garde-fou C_E : les conclusions établies sans hypothèse dont la certification dépend d'un alias réfuté (arbitrage du 20/12, QB5-1 (a)).

    SPÉCIFICATION : /home/user/donnees/etudes/arbitrages_ca_1912/SPEC_CE.md, § 2 (définitions), § 3 (la garde et ses cinq cas), § 5 (interfaces :
    alias_refutes/2, k_sans_alias_refutes/2, texte_alias_refutes/2, qualification_alias_refutes/4, reglage/5, exploitabilite/12), § 7 (A1 à A5) ;
    AMENDEMENT_CAMPAGNE_A_V2.md, § 2.5 (CF-07 à CF-11) ; étude docs/mesures/ETUDE_B5_F2L1_1912.md (les témoins). Les attendus viennent de ces
    textes (et, pour les statuts, des oracles O1 et O2 : tests/test_oracle_ksa4_cibles.py), jamais de la sortie testée. Ce que le fichier lit du
    code : les noms, signatures et formats (satisfaction:satisfaire/5, codage:coder/5, verificateur:verifier/6, sortie_noyau:codes_vers_json/5,
    exploitabilite/11 et /12, alias_refutes:*). Un test qui échoue est un résultat : il n'est pas ajusté.

    Les témoins sont construits EN MÉMOIRE (modules temporaires de K, ksa_k.pl). Le K⁻ des tests de la sortie (A1 à A3) est construit
    INDÉPENDAMMENT du module alias_refutes : mêmes marques, sans les arêtes d'alias réfutées que ksa_struct:ksa_conflits/2 calcule sur la structure,
    même identifiant donc même version de K ; les verdicts V⁻ viennent du vérificateur sur ce module. Un groupe à part (ce_k_moins_implementation)
    compare ce K⁻ à celui de alias_refutes:k_sans_alias_refutes/2.

    Groupes :
      ce_interface     alias_refutes/2 (liste triée, fondements de K, alias certains jamais réfutés, K sans alias réfuté), K⁻ (délégation, alias/2
                       filtré, même version, mémoïsation, absent si rien n'est réfuté), texte_alias_refutes/2 (format, tri, SANS troncature : décision du 20/12),
                       qualification_alias_refutes/4 (les cinq formes de Q et leur ordre)
      ce_a1            les témoins : inc6_direct (CF-07), inc6_direct_non_vide (CF-08), inc6_chemin (CF-09), l1_trois (CF-10), f2_l1 : inexploitables,
                       raison « aucune des N preuves rendues », R avec les relations et leurs fondements ; direct_isole, temoin_neutre,
                       temoin_amnon, chemin_sans_arete (CF-11) : aucun effet
      ce_a2            la preuve indépendante : un code à deux preuves rendues, l'une par l'alias réfuté, l'autre non : exploitabilité inchangée ;
                       le jumeau où les deux preuves dépendent : « aucune des 2 preuves »
      ce_a3            la qualification prudente : verdicts K⁻ absents ou non_verifie : « vérification sans les alias réfutés incomplète »,
                       jamais « aucune des N preuves » ; les cas 4 et 5 de § 3 et l'ordre des cas
      ce_ordre         exploitabilite/12 : l'ordre des raisons ; les formes /7, /9, /11 inchangées ; le lot 2 (code sous hypothèses) sans effet
      ce_a4            un K sans alias réfuté : la sortie JSON est identique octet pour octet, quels que soient les verdicts K⁻ fournis
      ce_k_moins_implementation   le K⁻ de l'implémentation rend les mêmes verdicts que le K⁻ construit ici ; aucun effet de cache entre K et K⁻
      ce_a5            la couche C de KSA-3 en `complet` : les codes touchés comptés ; les quatre renforcements sous hypothèses non touchés
      ce_limite_l_inc6 les formes X1 (CF-12) et X2 (CF-13) de la revue du 20/12 : la limite L-INC6 que la garde ne couvre pas : sans effet, nommée comme limite
      ce_k_moins_prudent  la commande autour des verdicts (oedipamaas:installer_verdicts) : K⁻ non constructible, ou vérificateur qui lève une erreur sous K⁻ :
                       verdict non_verifie, raison « vérification sans les alias réfutés incomplète », le document garde ses codes, aucun repli silencieux ; ni
                       soft(_) ni time_limit_exceeded ne sont avalés ; K en module temporaire
      ce_r_pertinent   R ne liste que les alias réfutés pertinents (extrémité dans la composante d'alias quelconques d'un candidat d'une preuve rendue), sans troncature  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).
:- use_module(library(json)).
:- use_module(library(sha)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/socle/codage', []).
:- use_module(familles_d_essai, []).
:- use_module(libelles_d_essai, [libelle_d_essai/2]).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/sortie_noyau', []).
:- use_module('../../oedipamaas/socle/protocole', []).
:- use_module('../../oedipamaas/socle/alias_refutes', []).
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('campagne_a/ksa_k').
:- use_module('campagne_a/ksa_struct').
:- use_module('campagne_a/ksa_harnais').
:- use_module('campagne_a/ksa_cas4').
:- use_module('../../oedipamaas/k/connaissances_k', []).

:- set_test_options([output(on_failure)]).
:- dynamic requetes_index:requete_compilee/8.

% ================================================================================================================================
% Les textes de la spécification (SPEC_CE.md, § 3) ; la ponctuation et les mots sont ceux du texte
% ================================================================================================================================

prefixe_depend(N, P) :-
    format(string(P), "alias réfuté : aucune des ~d preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération des preuves non exhaustive : son absence n'est pas établie) ; alias réfutés : ", [N]).
prefixe_incomplet(K, N, P) :-
    format(string(P), "alias réfuté : vérification sans les alias réfutés incomplète (~d sur ~d preuves examinées) ; alias réfutés : ", [K, N]).
prefixe_autre(P) :- P = "alias réfuté : rejet sans les alias réfutés pour un autre motif (".
raison_etabli("etabli, complet, sans hypothèse, compilation complète").       % l'exploitabilité calculée par les autres règles (USAGES_SORTIE)

debut(Texte, Prefixe) :- string(Texte), string_concat(Prefixe, _, Texte).
contient(Texte, Sous) :- sub_string(Texte, _, _, _, Sous).
est_ce(Raison) :- debut(Raison, "alias réfuté : ").

% ================================================================================================================================
% Les témoins, en mémoire. temoin(Nom, Marques, GrapheFaits, Requete) ; Requete = requete(q, Formule)
% ================================================================================================================================

% clos(C, Is, Marques) : l'amendement (§ 2.5) : att(designe(en, C, I)) pour I dans Is, et att(exhaustif(designe(en, C)))
clos(C, Is, Ms) :-
    findall(att(designe(en, C, I), R), ( member(I, Is), atomic_list_concat([r, C, I], '_', R) ), Ds),
    atomic_list_concat([rx, C], '_', Rx),
    append(Ds, [att(exhaustif(designe(en, C)), Rx)], Ms).
% la même clôture, postulée (le postulat p_C)
clos_post(C, Is, Ms) :-
    findall(att(designe(en, C, I), R), ( member(I, Is), atomic_list_concat([r, C, I], '_', R) ), Ds),
    atomic_list_concat([rx, C], '_', Rx), atomic_list_concat([p, C], '_', P),
    append(Ds, [post(P, exhaustif(designe(en, C)), Rx)], Ms).

g_dg([entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
q_dg(requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]))).

temoin(inc6_direct, M, G, Q)           :- cf(k_cf07, M, G, Q).
temoin(inc6_direct_non_vide, M, G, Q)  :- cf(k_cf08, M, G, Q).
temoin(inc6_chemin, M, G, Q)           :- cf(k_cf09, M, G, Q).
temoin(l1_trois, M, G, Q)              :- cf(k_cf10, M, G, Q).
temoin(chemin_sans_arete, M, G, Q)     :- cf(k_cf11, M, G, Q).
% F2-L1 (SPEC_CAMPAGNE_A, § 2.2) : i_x ~ i_i, i_j ~ i_y non certains, distincts(i_i, i_j), et l'arête réfutée alias(i_i, i_j) au milieu
temoin(f2_l1, M, G, Q) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i), r1), prop(alias(i_j, i_y), r2), att(distincts(i_i, i_j, src), r3), prop(alias(i_i, i_j), r4)]], M),
    g_dg(G), q_dg(Q).
% conflit direct isolé (CF-01 de KSA-3) : INC-5 le neutralise, `non_certifiee`
temoin(direct_isole, M, G, Q) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_y), r1), att(distincts(i_x, i_y, src), r2)]], M), g_dg(G), q_dg(Q).
% contrôle : un alias certain, aucune réfutation
temoin(temoin_neutre, M, G, Q) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B),
    append([A, B, [att(alias(i_x, i_y), r1)]], M), g_dg(G), q_dg(Q).
% F3-P2 (K moins fort que K⁻) : AMNON, ABSALOM, distincts attesté, alias proposé, texte avec distinct(e1, e2), requête distincts(x, y)
temoin(temoin_amnon, M, G, Q) :-
    clos('AMNON', [i_a], A), clos('ABSALOM', [i_b], B),
    append([A, B, [att(distincts(i_a, i_b, bible), r1), prop(alias(i_a, i_b), r2)]], M),
    G = [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)],
    Q = requete(q, et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))])).
% contestation : F2-L1 avec le pas réfuté contesté (fondement connaissance_contestee)
temoin(f2_l1_conteste, M, G, Q) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i), r1), prop(alias(i_j, i_y), r2), att(distincts(i_i, i_j, src), r3), cont(alias(i_i, i_j), r4)]], M),
    g_dg(G), q_dg(Q).
% F2-L1 avec les deux clôtures postulées (convention d30 : la raison « clôture postulée » existerait sans la garde)
temoin(f2_l1_postule, M, G, Q) :-
    clos_post('DAVID', [i_x], A), clos_post('GOLIATH', [i_y], B),
    append([A, B, [prop(alias(i_x, i_i), r1), prop(alias(i_j, i_y), r2), att(distincts(i_i, i_j, src), r3), prop(alias(i_i, i_j), r4)]], M),
    g_dg(G), q_dg(Q).
% F2-L1 sans la clôture de DAVID : une conclusion sous hypothèse (designation_supposee), lot 2
temoin(f2_l1_sans_cloture, M, G, Q) :-
    clos('GOLIATH', [i_y], B),
    append([[att(designe(en, 'DAVID', i_x), r0)], B, [prop(alias(i_x, i_i), r1), prop(alias(i_j, i_y), r2), att(distincts(i_i, i_j, src), r3), prop(alias(i_i, i_j), r4)]], M),
    g_dg(G), q_dg(Q).
% A2 : deux entités ; e1 {david, goliath} : preuve par l'alias réfuté ; e2 {samuel, saul} : preuve par un alias certain (indépendante)
temoin(deux_preuves_independante, M, G, Q) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B), clos('SAMUEL', [i_s], C), clos('SAUL', [i_t], D),
    append([A, B, C, D, [prop(alias(i_x, i_i), r1), prop(alias(i_j, i_y), r2), att(distincts(i_i, i_j, src), r3), prop(alias(i_i, i_j), r4),
                         att(alias(i_s, i_t), r5)]], M),
    G = [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3),
         entite(e2, homme, p_4), nom(n3, e2, samuel, p_5), nom(n4, e2, saul, p_6)],
    Q = requete(q, ou([et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]), et([nom(v(x), ['SAMUEL']), nom(v(x), ['SAUL'])])])).
% le jumeau : deux entités nommées « david » et « goliath » : deux preuves, toutes deux par l'alias réfuté
temoin(deux_preuves_dependantes, M, G, Q) :-
    temoin(f2_l1, M, _, Q),
    G = [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3),
         entite(e2, homme, p_4), nom(n3, e2, david, p_5), nom(n4, e2, goliath, p_6)].

% CF-12 (forme X1 de la revue du 20/12) : p ~ m ~ q, distincts(p, q) : aucune arête réfutée, K = K⁻, vérité vide : limite L-INC6 non couverte
temoin(x1_chemin_sans_arete, M, G, Q) :- cf(k_cf12, M, G, Q).
% CF-13 (forme X2) : F2-L1 plus un chemin parallèle réfuté sans arête réfutée : K⁻ garde le chemin, la preuve y est acceptée : limite non couverte
temoin(x2_chemin_parallele, M, G, Q) :- cf(k_cf13, M, G, Q).
% r6 de la revue : inc6_direct et douze alias réfutés sans rapport avec la requête (i_c01..i_c12 / i_d01..i_d12)
temoin(inc6_douze_hors_sujet, M, G, Q) :-
    cf(k_cf07, M0, G, Q), hors_sujet(12, Hs), append(M0, Hs, M).
% inc6_direct et un seul alias réfuté sans rapport
temoin(inc6_un_hors_sujet, M, G, Q) :-
    cf(k_cf07, M0, G, Q), hors_sujet(1, Hs), append(M0, Hs, M).
% la composante : inc6_direct, p ~ z (non certain, non réfuté), et l'alias réfuté (z, w) : aucune de ses extrémités n'est candidate, z est dans la composante de p
temoin(inc6_alias_dans_la_composante, M, G, Q) :-
    cf(k_cf07, M0, G, Q), append(M0, [prop(alias(i_p, i_z), r_pz), prop(alias(i_z, i_w), r_zw), att(distincts(i_z, i_w, src_zw), r_dzw)], M).
% la composante par un alias certain : p ~ u certain, et l'alias réfuté (u, v)
temoin(inc6_alias_par_un_alias_certain, M, G, Q) :-
    cf(k_cf07, M0, G, Q), append(M0, [att(alias(i_p, i_u), r_pu), prop(alias(i_u, i_v), r_uv), att(distincts(i_u, i_v, src_uv), r_duv)], M).
% douze alias réfutés tous pertinents (chacun a pour extrémité un individu de la composante de p) : aucune troncature
temoin(inc6_douze_pertinents, M, G, Q) :-
    cf(k_cf07, M0, G, Q),
    findall(F, ( between(1, 12, I), format(atom(W), "i_w~|~`0t~d~2+", [I]), format(atom(R1), "r_pw~d", [I]), format(atom(R2), "r_dpw~d", [I]),
                 member(F, [prop(alias(i_p, W), R1), att(distincts(i_p, W, src_w), R2)]) ), Hs),
    append(M0, Hs, M).
% douze alias réfutés dans la composante de p par un intermédiaire non réfuté (z) : pertinents par la composante seulement
temoin(inc6_douze_dans_la_composante, M, G, Q) :-
    cf(k_cf07, M0, G, Q),
    findall(F, ( between(1, 12, I), format(atom(W), "i_w~|~`0t~d~2+", [I]), format(atom(R1), "r_zw~d", [I]), format(atom(R2), "r_dzw~d", [I]),
                 member(F, [prop(alias(i_z, W), R1), att(distincts(i_z, W, src_w), R2)]) ), Hs),
    append(M0, [prop(alias(i_p, i_z), r_pz)|Hs], M).

hors_sujet(N, Fs) :-
    findall(F, ( between(1, N, I), format(atom(U), "i_c~|~`0t~d~2+", [I]), format(atom(V), "i_d~|~`0t~d~2+", [I]),
                 format(atom(R1), "r_c~d", [I]), format(atom(R2), "r_dc~d", [I]),
                 member(F, [prop(alias(U, V), R1), att(distincts(U, V, src_c), R2)]) ), Fs).

cf(KNom, M, G, Q) :-
    ksa4_charger, ksa4_marques(KNom, M0), exclude([X]>>( X = conflit_declare(_, _, _) ), M0, M),
    ksa_cas_ksa4:ksa_cas(_, _, KNom, _, _, GN, QN, _, _), !,
    ksa_cas_ksa4:ksa_graphe(GN, G), ksa_cas_ksa4:ksa_requete(QN, Q).

% ================================================================================================================================
% L'exécution d'un témoin : le noyau, la sortie du protocole 1.3 (usage « normal » par défaut)
%   executer(+Nom|temoin(M,G,Q), +Options, -Res) ; Res = res(Js, Info) ; Info = info(Preuves, Vs, VsMoins)
%   Options : mode(M) (défaut complet), usage(U) (défaut "normal"), vm(Spec), modif(Closure)
%     vm : independant (défaut : K⁻ construit ici, verdicts du vérificateur) | aucun ([]) | tous(V) | liste([V…]) | applique(Closure V0 -> V)
% ================================================================================================================================

executer(Nom, Opts, Res) :-
    (   atom(Nom) -> temoin(Nom, M, G, Q) ; Nom = t(M, G, Q) ),
    executer(M, G, Q, Opts, Res).

executer(Marques, GrapheFaits, requete(_, F), Opts, Res) :-
    option_(mode(Mode), Opts, complet), option_(lt(LT), Opts, en), option_(lq(LQ), Opts, en),
    ksa_graphe_de(LT, GrapheFaits, G),
    ksa_k_temporaire(ce_temoin, Mode, Marques, [], corps(Opts, Mode, LQ, G, F, Marques, Res)).

option_(T, Opts, Defaut) :- arg(1, T, V), functor(T, N, 1), T0 =.. [N, V0], ( memberchk(T0, Opts) -> V = V0 ; V = Defaut ).

corps(Opts, Mode, LQ, G, F, Marques, res(Js, info(Preuves, Vs, VsMoins)), K) :-
    ( memberchk(modif(M), Opts) -> call(M, K) ; true ),
    option_(usage(U), Opts, "normal"),
    setup_call_cleanup(installer_index(ce, LQ, F, Sv),
        (   codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R),
            preuves_des_codes(R, Preuves),
            verdicts_sous_k(K, G, requete(ce, F), LQ, Preuves, Vs),
            option_(vm(Spec), Opts, independant),
            verdicts_moins(Spec, Mode, G, requete(ce, F), LQ, Marques, Preuves, VsMoins),
            sortie_noyau:kctx_de(K, U, KC),
            sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], Vs, VsMoins), R, KC, sortie(Js, _, _, _))
        ),
        retablir_index(Sv)).

preuves_des_codes(R, Ps) :-
    findall(P, ( member(code(_, S, Det, _), R), memberchk(S, [etabli, etablissable, candidat, conditionnel]), member(P, Det), P = preuve(_, _, _, _, _, _) ), Ps).

% les verdicts sous K, comme la commande les note : chaîne « accepte » ou « rejete »
verdicts_sous_k(K, G, Q, LQ, Ps, Vs) :-
    findall(H-V, ( member(P, Ps), variant_sha1(P, H), verificateur:verifier(K, G, Q, LQ, P, V0), ( V0 == accepte -> V = "accepte" ; V = "rejete" ) ), Vs).

% les verdicts sous K⁻ : [Empreinte-accepte | rejete(Raisons) | non_verifie]
verdicts_moins(aucun, _, _, _, _, _, _, []) :- !.
verdicts_moins(tous(V), _, _, _, _, _, Ps, Vs) :- !, findall(H-V, ( member(P, Ps), variant_sha1(P, H) ), Vs).
verdicts_moins(liste(L), _, _, _, _, _, Ps, Vs) :- !,
    findall(H-V, ( nth1(I, Ps, P), nth1(I, L, V), variant_sha1(P, H) ), Vs).
verdicts_moins(independant, Mode, G, Q, LQ, Marques, Ps, Vs) :- !,
    marques_moins(Marques, MM),
    ksa_k_temporaire(ce_temoin, Mode, MM, [], verifier_tous(G, Q, LQ, Ps, Vs)).
verdicts_moins(applique(Cl), Mode, G, Q, LQ, Marques, Ps, Vs) :-
    verdicts_moins(independant, Mode, G, Q, LQ, Marques, Ps, Vs0),
    findall(H-V, ( member(H-V0, Vs0), call(Cl, V0, V) ), Vs).
verifier_tous(G, Q, LQ, Ps, Vs, Km) :-
    findall(H-V, ( member(P, Ps), variant_sha1(P, H), verificateur:verifier(Km, G, Q, LQ, P, V) ), Vs).

% K⁻, par la structure : les marques de K sans les arêtes d'alias non certaines réfutées (ksa_struct:ksa_conflits/2)
marques_moins(Marques, MM) :-
    ksa_struct:ksa_conflits(Marques, Cs),
    findall(M, ( member(M, Marques), \+ ( member(conflit(U, V, _), Cs), arete_de(M, U, V) ) ), MM).
arete_de(prop(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.
arete_de(cont(alias(A, B), _), U, V) :- ( A-B == U-V ; A-B == V-U ), !.

installer_index(Cas, LQ, F, sauve(Index, Familles)) :-
    findall(r(A, B, C, D, E, St, Rs, Fa), requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa), Index),
    findall(Fs, codage:familles_justifiees(Fs), Familles),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    familles_d_essai:famille_de_l_index(classe, F, Famille),
    assertz(requetes_index:requete_compilee(Cas, LQ, classe, requete(Cas, F), aucune, compilee, [], Famille)),
    libelle_d_essai(Cas, LQ),
    retractall(codage:familles_justifiees(_)), familles_d_essai:approuver_les_requetes,
    codage:reindexer.
retablir_index(sauve(Index, Familles)) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(r(A, B, C, D, E, St, Rs, Fa), Index), assertz(requetes_index:requete_compilee(A, B, C, D, E, St, Rs, Fa))),
    retractall(codage:familles_justifiees(_)),
    forall(member(Fs, Familles), assertz(codage:familles_justifiees(Fs))),
    codage:reindexer.

% Un K PERMANENT (module nommé, créé par ksa_k:ksa_construire_k/5) : le K⁻ de alias_refutes délègue à K, ce qu'un module temporaire
% (in_temporary_module, ksa_k_temporaire/5) interdit (« No permission to reference module »). Les K des tests de k_sans_alias_refutes/2 sont donc permanents.
new_k(Marques, Mode, Id, M) :-
    flag(ce_k_perm, N, N + 1), format(atom(M), 'ce_k_~d', [N]),
    ksa_k:ksa_construire_k(M, Id, Mode, Marques, []).
:- meta_predicate avec_k_perm(+, +, 1).
avec_k_perm(Marques, Mode, But) :-
    flag(ce_k_perm_id, N, N + 1), format(atom(Id), 'ce_perm_~d', [N]),
    new_k(Marques, Mode, Id, K), call(But, K).

% le code unique de la sortie : statut, exploitable, raison, nombre de preuves
code_unique(res(Js, _), St, Exp, Raison, NP) :-
    assertion(Js = [_]), Js = [J],
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, St), get_dict(preuves, Sat, Ps), length(Ps, NP),
    get_dict(exploitabilite, J, E), get_dict(exploitable, E, Exp), get_dict(raison, E, Raison).

% le texte R d'une raison : ce qui suit « alias réfutés : » (la première occurrence : « alias réfuté : » et « les alias réfutés » n'ont pas ce suffixe)
partie_r(Raison, R) :-
    once(sub_string(Raison, B, L, _, "alias réfutés : ")), B1 is B + L, sub_string(Raison, B1, _, 0, R).

% la relation « alias(A,B) [fondement F] réfuté par distincts(A',B',Src) [fondement F'] » figure dans R, dans cet ordre, avec les provenances données
relation_visible(R, Alias, RefA, Dist, RefD) :-
    format(string(DebA), "~w [fondement ", [Alias]),
    format(string(Par), " réfuté par ~w [fondement ", [Dist]),
    sub_string(R, B1, _, _, DebA),
    sub_string(R, B2, _, _, Par), B2 > B1,
    sub_string(R, B3, _, _, "]"), B3 > B2,
    sub_string(R, B1, _, 0, Suite),
    contient(Suite, RefA), contient(Suite, RefD).

% ================================================================================================================================
:- begin_tests(ce_interface).
% ================================================================================================================================

% construit le module de K d'un témoin le temps du but
avec_k(Nom, But) :-
    temoin(Nom, M, _, _), avec_k_perm(M, complet, But).
:- meta_predicate avec_k(+, 1).

test(alias_refutes_de_inc6_direct) :-
    avec_k(inc6_direct, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs = [_]),
        Rs = [refute(alias(A, B), FA, distincts(X, Y, Src), FD)],
        assertion(A-B == i_p-i_q), assertion(X-Y-Src == i_p-i_q-src),
        % les fondements sont ceux de K (provenance comprise)
        assertion(K:fondement(alias(i_p, i_q), FA)), assertion(K:fondement(distincts(i_p, i_q, src), FD)),
        assertion(FA = hypothese(connaissance_non_attestee, _, _)), assertion(FD = attestee(_)) )).

% un alias contesté réfuté l'est aussi (fondement proposé OU contesté) : le fondement contesté est conservé
test(alias_conteste_refute) :-
    avec_k(f2_l1_conteste, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs = [refute(alias(i_i, i_j), FA, distincts(i_i, i_j, src), _)]),
        assertion(FA = hypothese(connaissance_contestee, _, _)) )).

% négatifs : les alias qui ne sont pas réfutés (extrémités non certainement distinctes) n'y sont pas ; un alias certain n'est jamais réfuté
test(seule_l_arete_refutee_est_listee) :-
    avec_k(f2_l1, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs = [refute(alias(i_i, i_j), _, _, _)]) )),
    avec_k(inc6_direct_non_vide, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs = [refute(alias(i_p, i_q), _, _, _)]) )).
test(un_alias_certain_n_est_jamais_refute) :-
    avec_k(temoin_neutre, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs == []) )).
test(un_alias_postule_est_certain_donc_jamais_refute) :-
    clos('DAVID', [i_x], A), clos('GOLIATH', [i_y], B), clos('ZOE', [i_z], C),
    append([A, B, C, [post(p_al, alias(i_x, i_y), r1), att(distincts(i_x, i_z, src), r2)]], M),
    avec_k_perm(M, complet, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs == []) )).
% cas limite : un K sans aucun alias (alias/2 vide) et le noyau sans module (la version seule)
test(k_sans_aucun_alias) :-
    clos('DAVID', [i_x], A),
    avec_k_perm(A, complet, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs == []),
                                                     assertion(\+ alias_refutes:k_sans_alias_refutes(K, _)) )).
test(k_sans_alias_refute_n_a_pas_de_k_moins) :-
    avec_k(temoin_neutre, [K]>>( assertion(\+ catch(alias_refutes:k_sans_alias_refutes(K, _), _, fail)) )),
    avec_k(chemin_sans_arete, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs == []),
                                      assertion(\+ catch(alias_refutes:k_sans_alias_refutes(K, _), _, fail)) )).

% la liste est triée (deux alias réfutés, déclarés dans l'ordre inverse du tri)
test(la_liste_est_triee) :-
    clos('ABEL', [i_a], A), clos('CAIN', [i_b], B), clos('DAVID', [i_c], C), clos('GOLIATH', [i_d], D),
    append([A, B, C, D, [prop(alias(i_c, i_d), r1), att(distincts(i_c, i_d, s1), r2), prop(alias(i_a, i_b), r3), att(distincts(i_a, i_b, s2), r4)]], M),
    avec_k_perm(M, complet, [K]>>( alias_refutes:alias_refutes(K, Rs), length(Rs, N), assertion(N == 2),
        msort(Rs, Tri), assertion(Rs == Tri) )).

% K⁻ : même version, alias/2 filtré, tout le reste délégué à K
test(k_moins_delegue_tout_sauf_alias, [forall(member(Nom, [inc6_direct, inc6_chemin, f2_l1, l1_trois]))]) :-
    avec_k(Nom, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs \== []),
        alias_refutes:k_sans_alias_refutes(K, Km), assertion(atom(Km)), assertion(Km \== K),
        K:version(V), assertion(Km:version(V)),
        K:perimetre(P), assertion(Km:perimetre(P)),
        K:mode(Mo), assertion(Km:mode(Mo)),
        forall(K:designe(L, C, I), assertion(Km:designe(L, C, I))),
        forall(Km:designe(L, C, I), assertion(K:designe(L, C, I))),
        forall(K:exhaustif(E), assertion(Km:exhaustif(E))),
        forall(K:distincts(A, B, S), assertion(Km:distincts(A, B, S))),
        forall(K:fondement(F, Fo), assertion(Km:fondement(F, Fo))),
        forall(K:cle_de_nom(foo, Cl), assertion(Km:cle_de_nom(foo, Cl))),
        % alias/2 : K moins les alias réfutés, exactement
        findall(A-B, K:alias(A, B), Tous), findall(A-B, Km:alias(A, B), Gardes),
        findall(A-B, member(refute(alias(A, B), _, _, _), Rs), Retires),
        forall(member(AB, Retires), ( assertion(memberchk(AB, Tous)), assertion(\+ memberchk(AB, Gardes)) )),
        forall(( member(AB, Tous), \+ memberchk(AB, Retires) ), assertion(memberchk(AB, Gardes))),
        length(Tous, NT), length(Retires, NR), length(Gardes, NG), assertion(NG =:= NT - NR) )).

% K⁻ est indiscernable de K pour le vérificateur hors de alias/2 : les mêmes prédicats de l'interface sont définis (SPEC_CE § 5)
test(k_moins_a_les_memes_predicats_definis) :-
    avec_k(inc6_direct, [K]>>( alias_refutes:alias_refutes(K, _), alias_refutes:k_sans_alias_refutes(K, Km),
        ksa_k:ksa_predicats_k(Ps),
        forall(( member(N/A, Ps), functor(H, N, A), predicate_property(K:H, defined) ),
               (   predicate_property(Km:H, defined) -> true ; format(user_error, "K- : ~w/~w non defini~n", [N, A]), fail )) )).

% mémoïsée : le même K donne le même K⁻ (retrouvé, non reconstruit)
test(k_moins_est_memoise) :-
    avec_k(inc6_direct, [K]>>( alias_refutes:k_sans_alias_refutes(K, K1), alias_refutes:k_sans_alias_refutes(K, K2), assertion(K1 == K2) )).

% texte_alias_refutes : « alias(A,B) [fondement F] réfuté par distincts(A',B',Src) [fondement F'] »
test(texte_d_une_relation) :-
    avec_k(inc6_direct, [K]>>( alias_refutes:alias_refutes(K, Rs), alias_refutes:texte_alias_refutes(Rs, T0), text_to_string(T0, T),
        assertion(debut(T, "alias(i_p,i_q) [fondement ")),
        assertion(contient(T, " réfuté par distincts(i_p,i_q,src) [fondement ")),
        assertion(contient(T, "connaissance_non_attestee")), assertion(contient(T, "r_al")),     % le fondement et la provenance de l'alias
        assertion(contient(T, "attestee(")), assertion(contient(T, "r_d")),                        % ceux du distincts
        assertion(\+ contient(T, "autres)")) )).
% SANS TRONCATURE (décision du 20/12 sur R, en remplacement de la borne à 10 et de « (+n autres) » de SPEC_CE § 3 : « la relation en cause est toujours visible »)
% douze éléments : les douze y sont, triés, aucune mention « autres »
test(texte_sans_troncature_douze_elements) :-
    findall(refute(alias(A, B), hypothese(connaissance_non_attestee, p, conditions(toutes, essai)), distincts(A, B, s), attestee(p)),
            ( between(1, 12, I), format(atom(A), "i_~|~`0t~d~2+", [I]), format(atom(B), "j_~|~`0t~d~2+", [I]) ), Rs),
    alias_refutes:texte_alias_refutes(Rs, T0), text_to_string(T0, T),
    assertion(\+ contient(T, "autres)")), assertion(\+ contient(T, "(+")),
    aggregate_all(count, sub_string(T, _, _, _, " réfuté par "), N), assertion(N =:= 12),
    forall(between(1, 12, I), ( format(string(Rel), "alias(i_~|~`0t~d~2+,j_~|~`0t~d~2+)", [I, I]), assertion(contient(T, Rel)) )).

% cas limite : exactement 10 éléments : aucune mention « autres »
test(texte_dix_exactement_sans_autres) :-
    findall(refute(alias(A, B), hypothese(connaissance_non_attestee, p, conditions(toutes, essai)), distincts(A, B, s), attestee(p)),
            ( between(1, 10, I), format(atom(A), "i_~|~`0t~d~2+", [I]), format(atom(B), "j_~|~`0t~d~2+", [I]) ), Rs),
    alias_refutes:texte_alias_refutes(Rs, T0), text_to_string(T0, T),
    assertion(\+ contient(T, "autres)")).

% § 3 : « La liste est triée » : le rendu est celui de la liste triée, quel que soit l'ordre de la liste fournie (ici à l'envers) ; sans troncature : toute la liste
% triée y est (la borne à 10 de la version du 20/12 matin n'existe plus)
test(texte_trie_quel_que_soit_l_ordre_fourni) :-
    findall(refute(alias(A, B), hypothese(connaissance_non_attestee, p, conditions(toutes, essai)), distincts(A, B, s), attestee(p)),
            ( between(1, 12, I), format(atom(A), "i_~|~`0t~d~2+", [I]), format(atom(B), "j_~|~`0t~d~2+", [I]) ), Rs),
    reverse(Rs, Env),
    alias_refutes:texte_alias_refutes(Rs, T0), alias_refutes:texte_alias_refutes(Env, T1),
    text_to_string(T0, TS0), text_to_string(T1, TS1),
    assertion(TS0 == TS1),
    assertion(contient(TS1, "alias(i_01,j_01)")), assertion(contient(TS1, "alias(i_12,j_12)")),
    sub_string(TS1, B01, _, _, "alias(i_01,j_01)"), sub_string(TS1, B12, _, _, "alias(i_12,j_12)"), assertion(B01 < B12).
% un seul élément, un élément de plus que la borne d'autrefois (11) : aucune mention « autres »
test(texte_un_et_onze_elements_sans_autres, [forall(member(N, [1, 11]))]) :-
    findall(refute(alias(A, B), hypothese(connaissance_non_attestee, p, conditions(toutes, essai)), distincts(A, B, s), attestee(p)),
            ( between(1, N, I), format(atom(A), "i_~|~`0t~d~2+", [I]), format(atom(B), "j_~|~`0t~d~2+", [I]) ), Rs),
    alias_refutes:texte_alias_refutes(Rs, T0), text_to_string(T0, T),
    assertion(\+ contient(T, "autres)")),
    aggregate_all(count, sub_string(T, _, _, _, " réfuté par "), C), assertion(C =:= N).

:- end_tests(ce_interface).

% ================================================================================================================================
:- begin_tests(ce_a1).
% ================================================================================================================================

% les témoins établis sans hypothèse sous K : inexploitables, raison « aucune des N preuves rendues », R avec les relations et leurs fondements
%   temoin-alias réfuté-source (distincts) ; les provenances des marques (Ref) sont celles des témoins ci-dessus
temoin_attendu(inc6_direct,          alias(i_p, i_q), "r_al", distincts(i_p, i_q, src), "r_d").
temoin_attendu(inc6_direct_non_vide, alias(i_p, i_q), "r_al", distincts(i_p, i_q, src), "r_d").
temoin_attendu(inc6_chemin,          alias(i_m, i_n), "r_mn", distincts(i_m, i_n, src), "r_d").
temoin_attendu(l1_trois,             alias(i_x, i_m), "r_xm", distincts(i_x, i_m, src), "r_d").
temoin_attendu(f2_l1,                alias(i_i, i_j), "r4", distincts(i_i, i_j, src), "r3").

test(temoin_garde, [forall(temoin_attendu(Nom, _, _, _, _))]) :-
    executer(Nom, [], Res), code_unique(Res, St, Exp, Raison, NP),
    assertion(St == "etabli"), assertion(Exp == false),
    prefixe_depend(NP, Pref), assertion(debut(Raison, Pref)).

% R : la relation, son fondement (non attesté), la distinction qui la réfute, son fondement et sa provenance
test(r_a_les_relations_et_les_fondements, [forall(temoin_attendu(Nom, Alias, RefA, Dist, RefD))]) :-
    executer(Nom, [], Res), code_unique(Res, _, _, Raison, _),
    partie_r(Raison, R), assertion(string(R)),
    (   relation_visible(R, Alias, RefA, Dist, RefD) -> true
    ;   format(user_error, "R de ~w : ~q~n", [Nom, R]), fail ),
    assertion(contient(R, "connaissance_non_attestee")),        % le fondement de l'alias (proposé)
    assertion(contient(R, "attestee(")).                          % celui du distincts (attesté)

% inc6_direct, la forme de l'accord A1 : R contient alias(i_p,i_q) et distincts(i_p,i_q,src), chacun avec son fondement
test(inc6_direct_n_est_pas_exploitable_et_dit_pourquoi) :-
    executer(inc6_direct, [], Res), code_unique(Res, "etabli", false, Raison, NP), assertion(NP == 1),
    assertion(debut(Raison, "alias réfuté : aucune des 1 preuves rendues ne tient sans les alias réfutés (preuve indépendante non observée ; énumération des preuves non exhaustive : son absence n'est pas établie) ; alias réfutés : alias(i_p,i_q) [fondement ")),
    assertion(contient(Raison, "distincts(i_p,i_q,src)")).

% le texte ne dit jamais « toutes les preuves » : la garde n'affirme pas l'absence d'une preuve indépendante (E2)
test(la_raison_ne_pretend_pas_prouver_l_absence, [forall(temoin_attendu(Nom, _, _, _, _))]) :-
    executer(Nom, [], Res), code_unique(Res, _, _, Raison, _),
    assertion(contient(Raison, "preuve indépendante non observée")),
    assertion(contient(Raison, "son absence n'est pas établie")),
    assertion(\+ contient(Raison, "toutes les preuves")), assertion(\+ contient(Raison, "contaminé")).

% R ne liste que les alias réfutés PERTINENTS : les autres alias non certains du témoin n'y sont pas
test(r_ne_contient_que_les_aretes_refutees) :-
    executer(f2_l1, [], Res), code_unique(Res, _, _, Raison, _), partie_r(Raison, R),
    assertion(\+ contient(R, "alias(i_x,i_i)")), assertion(\+ contient(R, "alias(i_j,i_y)")),
    executer(inc6_direct_non_vide, [], Res2), code_unique(Res2, _, _, Raison2, _), partie_r(Raison2, R2),
    assertion(\+ contient(R2, "alias(i_a,i_r)")),
    executer(inc6_chemin, [], Res3), code_unique(Res3, _, _, Raison3, _), partie_r(Raison3, R3),
    assertion(\+ contient(R3, "alias(i_p,i_m)")), assertion(\+ contient(R3, "alias(i_n,i_q)")).

% un alias contesté réfuté : le fondement contesté est visible dans R
test(alias_conteste_visible_dans_r) :-
    executer(f2_l1_conteste, [], Res), code_unique(Res, "etabli", false, Raison, NP),
    prefixe_depend(NP, Pref), assertion(debut(Raison, Pref)),
    partie_r(Raison, R), assertion(contient(R, "connaissance_contestee")).

% le statut, les preuves, la qualification et les autres champs ne changent pas : le code reste accessible (E1)
test(le_code_reste_accessible_statut_et_preuves_inchanges) :-
    executer(inc6_direct, [], res(Js, Info)), Js = [J], Info = info(Ps, _, _),
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, "etabli"), get_dict(preuves, Sat, PJs), length(PJs, N), length(Ps, N), assertion(N >= 1),
    get_dict(hypotheses, J, Hs), assertion(Hs == []),
    get_dict(complet, J, C), assertion(C == true).

% aucun champ nouveau de la garde dans le protocole (document 1.8 : la traduction écrit les rangs ; adaptateur historique : second_rang « sans_objet ») : exploitabilite n'a que `exploitable` et `raison`, et la sortie valide le protocole
test(aucun_champ_nouveau_et_le_protocole_valide) :-
    executer(inc6_direct, [], res(Js, _)), Js = [J],
    get_dict(exploitabilite, J, E), dict_keys(E, Ks), assertion(Ks == [exploitable, raison]),
    dict_keys(J, Kj),
    executer(temoin_neutre, [], res([J2], _)), dict_keys(J2, Kj2), assertion(Kj == Kj2),
    document_(Js, Doc), protocole:valider_sortie(Doc, Es), assertion(Es == []).
dict_keys(D, Ks) :- dict_pairs(D, _, Ps), pairs_keys(Ps, Ks0), msort(Ks0, Ks).
document_(Js, Doc) :-
    format(string(Zeros), "~`0t~64|", []), string_concat("sha256:", Zeros, E),
    Doc = _{protocole: "1.8", document: "d1", raisonneur: "noyau-0.4", qualification: "noyau 0.4, non qualifié pour la production ; une famille justifiée",
            versions: _{moteur: "1.3.0", noyau: "0.4", regles: "sha256:ab", base: "iconclass x ; wordnet 3.0", k: "k-04", analyseur: "udpipe 1.4",
                        reglages: _{refonte: false, genre_par_defaut: "inconnu", surete: [], budget: 300000, delai_ms: 30000, garde_ms: 65000, delai_doux: "noyau"},
                        k_mode: _{mode: "complet", options: [], usage: "normal"}, langues: _{texte: "en", requete: "en"},
                        k_rangs: "absents", second_rang: "sans_objet", marqueurs_recit: _{version: 1, empreinte: E}},
            lecture: _{genre: "description", ancrage: "par_construction", strict: false, marqueurs_sans_portee: 0},
            complet: true, complet_diagnostic: true, interruption: null, interruption_diagnostique: null,
            codes: Js, ecartes: [], diagnostic: null, couts_ms: _{lecture: 1, compilation: 1, indexation: 1, raisonnement: 1, verification: 1}, erreur: null}.

% --- aucun effet de la garde ------------------------------------------------------------------------------------------------

% direct_isole, temoin_amnon : non_certifiee sous K, la garde ne s'applique pas (raison = le statut)
test(direct_isole_et_temoin_amnon_sans_effet, [forall(member(Nom, [direct_isole, temoin_amnon]))]) :-
    executer(Nom, [], Res), code_unique(Res, St, Exp, Raison, _),
    assertion(St == "non_certifie"), assertion(Exp == false), assertion(Raison == "non_certifie"),
    assertion(\+ est_ce(Raison)).

% temoin_neutre : établi, K sans alias réfuté : exploitable, raison inchangée ; les verdicts K⁻ fournis sont sans objet
test(temoin_neutre_sans_effet, [forall(member(Vm, [aucun, independant, tous(non_verifie)]))]) :-
    executer(temoin_neutre, [vm(Vm)], Res), code_unique(Res, St, Exp, Raison, _),
    assertion(St == "etabli"), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re).

% chemin_sans_arete (CF-11) : établi, aucune arête réfutée (K = K⁻) : la limite non couverte est sans effet, exploitable (limite déclarée)
test(chemin_sans_arete_sans_effet, [forall(member(Vm, [aucun, independant, tous(non_verifie)]))]) :-
    executer(chemin_sans_arete, [vm(Vm)], Res), code_unique(Res, St, Exp, Raison, _),
    assertion(St == "etabli"), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re).

% les K de la table de l'amendement : la colonne C_E (ksa_c_e/2) = oui si établie sous K (sinon pas d'effet)
test(colonne_c_e_de_l_amendement, [forall(member(Cas-Nom, [cf_07-inc6_direct, cf_08-inc6_direct_non_vide, cf_09-inc6_chemin, cf_10-l1_trois, cf_11-chemin_sans_arete,
                                                           cf_12-x1_chemin_sans_arete, cf_13-x2_chemin_parallele]))]) :-
    ksa4_charger, ksa_cas_ksa4:ksa_c_e(Cas, CE),
    executer(Nom, [], Res), code_unique(Res, "etabli", Exp, Raison, _),
    (   CE == oui -> assertion(Exp == false), assertion(est_ce(Raison))
    ;   assertion(Exp == true), assertion(\+ est_ce(Raison)) ).

% la garde ne dépend pas de la langue de la requête ni du nombre de preuves : f2_l1 avec LT = LQ = fr aurait le même effet ; ici, le mode
% attestees_seules : les alias proposés sont invisibles, K n'a aucun alias réfuté : aucun effet
test(attestees_seules_sans_alias_refute_visible) :-
    executer(f2_l1, [mode(attestees_seules)], Res), Res = res(Js, _),
    forall(member(J, Js), ( get_dict(exploitabilite, J, E), get_dict(raison, E, Raison), assertion(\+ est_ce(Raison)) )).

:- end_tests(ce_a1).

% ================================================================================================================================
:- begin_tests(ce_a2).
% ================================================================================================================================

% A2 : un code à DEUX preuves rendues, l'une par l'alias réfuté (e1 : david, goliath), l'autre indépendante (e2 : samuel, saul, alias certain) :
% exploitabilité inchangée. Le noyau rend bien deux preuves pour ce code (une par substitution) : le cas n'est pas fabriqué.
test(deux_preuves_l_une_independante_exploitabilite_inchangee) :-
    executer(deux_preuves_independante, [], Res), Res = res(_, info(Ps, _, VsM)),
    code_unique(Res, St, Exp, Raison, NP),
    assertion(NP == 2), length(Ps, NPs), assertion(NPs == 2),
    % les verdicts K⁻ (vérificateur) : une preuve rejetée par la seule raison incompatibilites, l'autre acceptée
    findall(V, member(_-V, VsM), Vs), msort(Vs, VsT), assertion(VsT == [accepte, rejete([incompatibilites])]),
    assertion(St == "etabli"), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re),
    assertion(\+ est_ce(Raison)).

% négatif : le jumeau où les deux preuves dépendent de l'alias réfuté : inexploitable, « aucune des 2 preuves »
test(deux_preuves_dependantes_toutes_les_deux_rejetees) :-
    executer(deux_preuves_dependantes, [], Res), Res = res(_, info(_, _, VsM)),
    code_unique(Res, "etabli", Exp, Raison, NP), assertion(NP == 2), assertion(Exp == false),
    findall(V, member(_-V, VsM), Vs), assertion(Vs == [rejete([incompatibilites]), rejete([incompatibilites])]),
    prefixe_depend(2, Pref), assertion(debut(Raison, Pref)).

% cas limite : la preuve indépendante est observée même si l'autre preuve n'a pas de verdict K⁻ (cas 2 avant le cas 5)
test(preuve_independante_observee_malgre_une_preuve_non_verifiee) :-
    executer(deux_preuves_independante, [vm(applique([V0, V]>>( V0 == accepte -> V = accepte ; V = non_verifie )))], Res),
    Res = res(_, info(_, _, VsM)), findall(V, member(_-V, VsM), Vs), msort(Vs, VsT), assertion(VsT == [accepte, non_verifie]),
    code_unique(Res, "etabli", Exp, Raison, _), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re).

% cas limite : idem avec l'autre preuve rejetée pour un autre motif (cas 2 avant le cas 4)
test(preuve_independante_observee_malgre_un_rejet_pour_un_autre_motif) :-
    executer(deux_preuves_independante, [vm(applique([V0, V]>>( V0 == accepte -> V = accepte ; V = rejete([chemin_non_certain]) )))], Res),
    code_unique(Res, "etabli", Exp, Raison, _), assertion(Exp == true), assertion(\+ est_ce(Raison)).

% l'exploitabilité « calculée par les autres règles » reste appliquée : K d'essai ou clôture postulée rendent la preuve indépendante inexploitable
% pour leur propre raison, non pour C_E
test(preuve_independante_et_autres_regles) :-
    executer(deux_preuves_independante, [usage("tests")], Res), code_unique(Res, "etabli", false, Raison, _),
    assertion(debut(Raison, "K d'essai")), assertion(\+ est_ce(Raison)).

:- end_tests(ce_a2).

% ================================================================================================================================
:- begin_tests(ce_a3).
% ================================================================================================================================

% A3 : la qualification prudente. Aucun verdict K⁻ fourni (VsMoins = []) sur un K à alias réfutés : « vérification incomplète », jamais « aucune des N »
test(aucun_verdict_moins_fourni, [forall(member(Nom, [inc6_direct, inc6_chemin, f2_l1, l1_trois, inc6_direct_non_vide]))]) :-
    executer(Nom, [vm(aucun)], Res), code_unique(Res, "etabli", Exp, Raison, NP), assertion(Exp == false),
    prefixe_incomplet(0, NP, Pref), assertion(debut(Raison, Pref)),
    assertion(\+ contient(Raison, "aucune des")),
    partie_r(Raison, R), assertion(contient(R, "réfuté par distincts(")).

% verdicts non_verifie (par exemple l'échéance passée) : même raison prudente
test(verdicts_non_verifie, [forall(member(Nom, [inc6_direct, f2_l1]))]) :-
    executer(Nom, [vm(tous(non_verifie))], Res), code_unique(Res, "etabli", Exp, Raison, NP), assertion(Exp == false),
    prefixe_incomplet(0, NP, Pref), assertion(debut(Raison, Pref)), assertion(\+ contient(Raison, "aucune des")).

% k = les preuves examinées : sur deux preuves dépendantes, une rejetée (incompatibilites), l'autre non vérifiée : (1 sur 2)
test(une_preuve_examinee_sur_deux) :-
    executer(deux_preuves_dependantes, [vm(liste([rejete([incompatibilites]), non_verifie]))], Res),
    code_unique(Res, "etabli", Exp, Raison, NP), assertion(NP == 2), assertion(Exp == false),
    prefixe_incomplet(1, 2, Pref), assertion(debut(Raison, Pref)), assertion(\+ contient(Raison, "aucune des")).
test(une_preuve_examinee_sur_deux_dans_l_autre_ordre) :-
    executer(deux_preuves_dependantes, [vm(liste([non_verifie, rejete([incompatibilites])]))], Res),
    code_unique(Res, "etabli", false, Raison, _), prefixe_incomplet(1, 2, Pref), assertion(debut(Raison, Pref)).

% une preuve sans verdict : non examinée (le verdict de la seconde preuve est absent de la liste, non noté non_verifie)
test(une_preuve_sans_verdict) :-
    executer(deux_preuves_dependantes, [], res(_, info(Ps, _, _))),
    Ps = [P1|_], variant_sha1(P1, H1),
    avec_verdicts(deux_preuves_dependantes, [H1-rejete([incompatibilites])], Js),
    assertion(Js = [_]), Js = [J], get_dict(exploitabilite, J, E), get_dict(exploitable, E, Exp), get_dict(raison, E, Raison),
    assertion(Exp == false), prefixe_incomplet(1, 2, Pref), assertion(debut(Raison, Pref)).

% le cas 4 : une preuve rejetée sans les alias réfutés pour une AUTRE raison que incompatibilites seule : « rejet ... pour un autre motif (M) »
test(rejet_pour_un_autre_motif, [forall(member(V, [rejete([chemin_non_certain]), rejete([incompatibilites, chemin_non_certain])]))]) :-
    executer(inc6_direct, [vm(tous(V))], Res), code_unique(Res, "etabli", Exp, Raison, _), assertion(Exp == false),
    prefixe_autre(Pref), assertion(debut(Raison, Pref)),
    assertion(contient(Raison, "chemin_non_certain")),
    partie_r(Raison, R), assertion(contient(R, "alias(i_p,i_q)")),
    assertion(\+ contient(Raison, "aucune des")), assertion(\+ contient(Raison, "incomplète")).

% l'ordre des cas : le cas 4 passe avant le cas 5 (un rejet pour un autre motif, une autre preuve non vérifiée)
test(le_cas_4_avant_le_cas_5) :-
    executer(deux_preuves_dependantes, [vm(liste([rejete([chemin_non_certain]), non_verifie]))], Res),
    code_unique(Res, "etabli", false, Raison, _), prefixe_autre(Pref), assertion(debut(Raison, Pref)).
% le cas 4 passe avant le cas 3 : une preuve rejetée par incompatibilites seule, l'autre pour un autre motif
test(le_cas_4_avant_le_cas_3) :-
    executer(deux_preuves_dependantes, [vm(liste([rejete([incompatibilites]), rejete([chemin_non_certain])]))], Res),
    code_unique(Res, "etabli", false, Raison, _), prefixe_autre(Pref), assertion(debut(Raison, Pref)), assertion(\+ contient(Raison, "aucune des")).

% jamais une erreur levée, jamais un repli silencieux : le document garde ses codes
test(le_cas_4_ne_leve_pas_d_erreur_et_garde_le_code) :-
    executer(inc6_direct, [vm(tous(rejete([autre])))], res(Js, _)), assertion(Js = [_]).

% sur les jeux connus (les témoins de A1), le cas 4 ne se produit pas (SPEC § 3, cas 4 : « les tests vérifient qu'il ne se produit pas »)
test(le_cas_4_ne_se_produit_pas_sur_les_temoins_connus,
     [forall(member(Nom, [inc6_direct, inc6_direct_non_vide, inc6_chemin, l1_trois, f2_l1, f2_l1_conteste, f2_l1_postule,
                           deux_preuves_independante, deux_preuves_dependantes, direct_isole, temoin_neutre, temoin_amnon, chemin_sans_arete]))]) :-
    executer(Nom, [], res(Js, _)),
    forall(member(J, Js), ( get_dict(exploitabilite, J, E), get_dict(raison, E, Raison), prefixe_autre(Pref), assertion(\+ debut(Raison, Pref)) )).

% un K sans alias réfuté : les verdicts K⁻ absents n'ont aucun effet (la garde est sans effet ni coût)
test(k_sans_alias_refute_verdicts_absents_sans_effet, [forall(member(Nom, [temoin_neutre, chemin_sans_arete]))]) :-
    executer(Nom, [vm(aucun)], Res), code_unique(Res, "etabli", true, Raison, _), assertion(\+ est_ce(Raison)).

% une exécution avec les verdicts de la commande rejouée sur le K⁻ de l'implémentation : jamais « incomplète » quand tout est examiné
test(verdicts_complets_jamais_incomplets, [forall(member(Nom, [inc6_direct, inc6_chemin, f2_l1, l1_trois]))]) :-
    executer(Nom, [], Res), code_unique(Res, "etabli", _, Raison, _),
    assertion(\+ contient(Raison, "incomplète")), assertion(\+ contient(Raison, "autre motif")).

% --- aide : la sortie avec des verdicts K⁻ explicites (sans repasser par le K⁻ indépendant) ---
avec_verdicts(Nom, VsMoins, Js) :-
    temoin(Nom, M, G0, requete(_, F)), ksa_graphe_de(en, G0, G),
    ksa_k_temporaire(ce_temoin, complet, M, [], sortie_avec(G, F, VsMoins, Js)).
sortie_avec(G, F, VsMoins, Js, K) :-
    setup_call_cleanup(installer_index(ce, en, F, Sv),
        (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R),
            preuves_des_codes(R, Ps), verdicts_sous_k(K, G, requete(ce, F), en, Ps, Vs1),
            sortie_noyau:kctx_de(K, "normal", KC),
            sortie_noyau:codes_vers_json(en, reglage(300000, 30000, [], Vs1, VsMoins), R, KC, sortie(Js, _, _, _)) ),
        retablir_index(Sv)).

:- end_tests(ce_a3).

% ================================================================================================================================
:- begin_tests(ce_ordre).
% ================================================================================================================================

% exploitabilite/12 : l'ordre des raisons (SPEC_CE § 3) : K d'essai ; hypothèse non attestée ; alias réfuté (C_E) ; clôture postulée ; masquage ;
% compilation partielle ; code incomplet ; document incomplet. Les arguments de /11 sont ceux de l'existant ; Q (la qualification C_E) se place avant Expl.

% exploitabilite(St, Hs, CompSt, CodeComplet, DocComplet, Usage, FJ, CompRs, Cloture, Masque, Q, Expl)
exp12(St, Hs, CompSt, CC, DC, Usage, Cloture, Masque, Q, Expl) :-
    sortie_noyau:exploitabilite(St, Hs, CompSt, CC, DC, Usage, true, [], Cloture, Masque, Q, Expl).
exp11(St, Hs, CompSt, CC, DC, Usage, Cloture, Masque, Expl) :-
    sortie_noyau:exploitabilite(St, Hs, CompSt, CC, DC, Usage, true, [], Cloture, Masque, Expl).

qce(depend(2, "alias(i_p,i_q) [fondement F] réfuté par distincts(i_p,i_q,src) [fondement F']")).

test(c_e_inexploitable_et_texte) :-
    qce(Q), exp12(etabli, [], compilee, true, true, "normal", false, false, Q, E),
    assertion(E.exploitable == false), prefixe_depend(2, Pref), assertion(debut(E.raison, Pref)),
    assertion(contient(E.raison, "alias(i_p,i_q) [fondement F] réfuté par distincts(i_p,i_q,src) [fondement F']")).
test(c_e_incomplet_texte) :-
    Q = incomplet(1, 3, "R_TEXTE"), exp12(etabli, [], compilee, true, true, "normal", false, false, Q, E),
    assertion(E.exploitable == false), prefixe_incomplet(1, 3, Pref), assertion(debut(E.raison, Pref)), assertion(contient(E.raison, "R_TEXTE")).

% négatifs : aucun et independante_observee laissent l'exploitabilité aux autres règles
test(aucun_et_independante_observee_inchanges, [forall(member(Q, [aucun, independante_observee]))]) :-
    exp12(etabli, [], compilee, true, true, "normal", false, false, Q, E), assertion(E.exploitable == true),
    raison_etabli(Re), assertion(E.raison == Re),
    exp12(etabli, [], compilee, true, true, "normal", true, false, Q, E1), assertion(E1.raison == "clôture postulée").

% l'ordre : C_E avant clôture postulée, masquage, compilation partielle, code incomplet, document incomplet
test(c_e_avant_cloture_postulee) :-
    qce(Q), exp12(etabli, [], compilee, true, true, "normal", true, false, Q, E), assertion(est_ce(E.raison)).
test(c_e_avant_masquage) :-
    qce(Q), exp12(etabli, [], compilee, true, true, "normal", false, true, Q, E), assertion(est_ce(E.raison)).
test(c_e_avant_cloture_et_masquage) :-
    qce(Q), exp12(etabli, [], compilee, true, true, "normal", true, true, Q, E), assertion(est_ce(E.raison)).
test(c_e_avant_compilation_partielle) :-
    qce(Q), exp12(etabli, [], partielle, true, true, "normal", false, false, Q, E), assertion(est_ce(E.raison)).
test(c_e_avant_code_incomplet) :-
    qce(Q), exp12(etabli, [], compilee, false, true, "normal", false, false, Q, E), assertion(est_ce(E.raison)).
test(c_e_avant_document_incomplet) :-
    qce(Q), exp12(etabli, [], compilee, true, false, "normal", false, false, Q, E), assertion(est_ce(E.raison)).
% ... et après K d'essai et hypothèse non attestée
test(k_d_essai_avant_c_e) :-
    qce(Q), exp12(etabli, [], compilee, true, true, "tests", false, false, Q, E), assertion(debut(E.raison, "K d'essai")).
test(hypothese_non_attestee_avant_c_e) :-
    qce(Q), exp12(etabli, [hyp1], compilee, true, true, "normal", false, false, Q, E), assertion(E.raison == "hypothèse non attestée").

% la garde ne s'applique qu'à un code `etabli` : un autre statut garde sa raison (le lot 2 : codes à hypothèses, conditionnels, est inchangé)
test(les_autres_statuts_gardent_leur_raison, [forall(member(St-Raison, [conditionnel-"conditionnel", non_certifie-"non_certifie", inconnu-"inconnu"]))]) :-
    qce(Q), exp12(St, [], compilee, true, true, "normal", false, false, Q, E), assertion(E.exploitable == false), assertion(E.raison == Raison).

% /11 délègue avec `aucun` : même résultat que /12 avec aucun, sur un échantillon de combinaisons (les formes /7, /9, /11 gardent leur comportement exact)
test(la_forme_11_delegue_avec_aucun) :-
    forall(( member(St, [etabli, conditionnel, non_certifiee]), member(Hs, [[], [h]]), member(Us, ["normal", "tests"]),
             member(Cl, [false, true]), member(Ma, [false, true]), member(CS, [compilee, partielle]), member(CC, [true, false]) ),
           (   exp11(St, Hs, CS, CC, true, Us, Cl, Ma, E11), exp12(St, Hs, CS, CC, true, Us, Cl, Ma, aucun, E12),
               (   dict_pairs(E11, _, P11), dict_pairs(E12, _, P12), P11 == P12 -> true ; format(user_error, "/11 ~q /12 ~q~n", [E11, E12]), fail ) )).
test(les_formes_7_et_9_inchangees) :-
    sortie_noyau:exploitabilite(etabli, [], compilee, true, true, "normal", true, [], E9), assertion(E9.exploitable == true),
    sortie_noyau:exploitabilite(conditionnel, [], compilee, true, true, "normal", E7), assertion(E7.raison == "conditionnel").

% la sortie d'un code établi sous hypothèses (lot 2) : la raison reste « hypothèse non attestée », même si K a un alias réfuté
test(lot_2_code_sous_hypotheses_sans_effet) :-
    executer(f2_l1_sans_cloture, [], Res), Res = res(Js, _), assertion(Js = [_]), Js = [J],
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, St),
    get_dict(hypotheses, J, Hs), assertion(Hs \== []),
    get_dict(exploitabilite, J, E), get_dict(exploitable, E, Exp), get_dict(raison, E, Raison),
    assertion(Exp == false), assertion(\+ est_ce(Raison)),
    (   St == "etabli" -> assertion(Raison == "hypothèse non attestée") ; assertion(Raison == "conditionnel") ).

% convention d30 (clôtures postulées) : C_E reste visible avant « clôture postulée »
test(cloture_postulee_n_efface_pas_c_e) :-
    executer(f2_l1_postule, [], Res), code_unique(Res, "etabli", false, Raison, NP),
    prefixe_depend(NP, Pref), assertion(debut(Raison, Pref)), assertion(\+ contient(Raison, "clôture postulée ;")),
    % sans la garde (K sans alias réfuté : les deux clôtures postulées seules), la raison est « clôture postulée »
    clos_post('DAVID', [i_x], A), clos_post('GOLIATH', [i_y], B), append([A, B, [att(alias(i_x, i_y), r1)]], M),
    g_dg(G), q_dg(Q), executer(t(M, G, Q), [], Res2), code_unique(Res2, "etabli", false, Raison2, _), assertion(Raison2 == "clôture postulée").

% K d'essai (usage tests) avant C_E sur un K à alias réfutés
test(k_d_essai_avant_c_e_bout_en_bout) :-
    executer(inc6_direct, [usage("tests")], Res), code_unique(Res, "etabli", false, Raison, _), assertion(debut(Raison, "K d'essai")).

% masquage : un K en attestees_seules déclaré mais dont les alias restent visibles (K synthétique) : C_E avant le masquage
test(c_e_avant_masquage_bout_en_bout) :-
    executer(inc6_direct, [modif([K]>>( retractall(K:mode(_)), assertz(K:mode(attestees_seules)) ))], Res),
    code_unique(Res, "etabli", false, Raison, _), assertion(est_ce(Raison)).

:- end_tests(ce_ordre).

% ================================================================================================================================
:- begin_tests(ce_a4).
% ================================================================================================================================

% A4 (sur un K sans alias réfuté) : la sortie JSON est identique octet pour octet à celle d'avant (les formes reglage/3 et /4), quels que soient les
% verdicts K⁻ donnés ; les suites existantes (non-régression générale) sont rejouées par la CI.
json_octets(Nom, FormeReglage, Octets) :-
    temoin(Nom, M, G0, requete(_, F)), ksa_graphe_de(en, G0, G),
    ksa_k_temporaire(ce_temoin, complet, M, [], octets(G, F, FormeReglage, Octets)).
octets(G, F, Forme, Octets, K) :-
    setup_call_cleanup(installer_index(ce, en, F, Sv),
        (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R),
            preuves_des_codes(R, Ps), verdicts_sous_k(K, G, requete(ce, F), en, Ps, Vs),
            sortie_noyau:kctx_de(K, "normal", KC),
            (   Forme == trois -> Reg = reglage(300000, 30000, [])
            ;   Forme == quatre -> Reg = reglage(300000, 30000, [], Vs)
            ;   Forme = cinq(Vm) -> Reg = reglage(300000, 30000, [], Vs, Vm)
            ;   Forme = cinq_tous(V) -> findall(H-V, ( member(P, Ps), variant_sha1(P, H) ), VmT), Reg = reglage(300000, 30000, [], Vs, VmT)
            ;   Forme = brut(Vs0, Vm0) -> Reg = reglage(300000, 30000, [], Vs0, Vm0) ),
            sortie_noyau:codes_vers_json(en, Reg, R, KC, sortie(Js, Ec, Ss, Co)),
            with_output_to(string(Octets), json_write_dict(current_output, _{codes: Js, ecartes: Ec, sans: Ss, complet: Co}, [width(0)])) ),
        retablir_index(Sv)).

test(sans_alias_refute_la_sortie_ne_depend_pas_des_verdicts_moins, [forall(member(Nom, [temoin_neutre, chemin_sans_arete, direct_isole, temoin_amnon]))]) :-
    json_octets(Nom, quatre, Av),
    json_octets(Nom, cinq([]), A5),
    json_octets(Nom, cinq_tous(non_verifie), A6),
    json_octets(Nom, cinq_tous(rejete([incompatibilites])), A7),
    assertion(Av == A5), assertion(Av == A6), assertion(Av == A7),
    sha_hash(Av, H, [algorithm(sha256)]), assertion(H \== []).
% reglage/3 vaut Verdicts = [] et VsMoins = [] : même sortie que la forme à cinq arguments vides (K sans alias réfuté, puis K à alias réfutés)
test(la_forme_a_trois_arguments_vaut_deux_listes_vides, [forall(member(Nom, [temoin_neutre, chemin_sans_arete, inc6_direct]))]) :-
    json_octets(Nom, trois, A3), json_octets(Nom, brut([], []), A5), json_octets(Nom, brut([], [x]), A5x),
    assertion(A3 == A5),
    (   alias_refutes_de(Nom) -> true ; assertion(A3 == A5x) ).
alias_refutes_de(Nom) :-
    temoin(Nom, M, _, _), ksa_k_temporaire(ce_temoin, complet, M, [], [K]>>( alias_refutes:alias_refutes(K, Rs), Rs \== [] )).
% négatif : sur un K à alias réfutés, la forme reglage/4 (aucun verdict K⁻) n'est PAS la forme sans effet : la qualification est prudente
test(sur_un_k_a_alias_refutes_la_forme_a_quatre_arguments_est_prudente) :-
    json_octets(inc6_direct, quatre, Av), json_octets(inc6_direct, cinq_tous(rejete([incompatibilites])), A5),
    assertion(Av \== A5),
    assertion(contient(Av, "vérification sans les alias réfutés incomplète")),
    assertion(contient(A5, "aucune des 1 preuves rendues")).
% des formes de reglage invalides restent refusées
test(un_reglage_mal_forme_est_refuse) :-
    catch(sortie_noyau:codes_vers_json(en, reglage(1, 2), [], none, _), error(E, _), true), assertion(nonvar(E)),
    catch(sortie_noyau:codes_vers_json(en, reglage(1, 2, [], [], [], []), [], none, _), error(E2, _), true), assertion(nonvar(E2)).

:- end_tests(ce_a4).

% ================================================================================================================================
:- begin_tests(ce_k_moins_implementation).
% ================================================================================================================================

% le K⁻ de l'implémentation (alias_refutes:k_sans_alias_refutes/2) rend, pour chaque preuve du code, les mêmes verdicts que le K⁻ construit ici
% par la structure : les raisons de rejet sont [incompatibilites] (C_E) pour les témoins de la garde
verdicts_impl(M, G0, F, VsImpl, VsIndep) :-
    ksa_graphe_de(en, G0, G),
    flag(ce_k_perm_id, N, N + 1), format(atom(Id), 'ce_perm_~d', [N]),
    new_k(M, complet, Id, K), marques_moins(M, MM), new_k(MM, complet, Id, Kind),     % même version : le K⁻ indépendant
    setup_call_cleanup(installer_index(ce, en, F, Sv),
        (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R), preuves_des_codes(R, Ps),
            alias_refutes:k_sans_alias_refutes(K, Km),
            findall(V, ( member(P, Ps), verificateur:verifier(Km, G, requete(ce, F), en, P, V) ), VsImpl),
            findall(V, ( member(P, Ps), verificateur:verifier(Kind, G, requete(ce, F), en, P, V) ), VsIndep) ),
        retablir_index(Sv)).

test(verdicts_du_k_moins_de_l_implementation, [forall(member(Nom, [inc6_direct, inc6_direct_non_vide, inc6_chemin, l1_trois, f2_l1, f2_l1_conteste]))]) :-
    temoin(Nom, M, G0, requete(_, F)),
    verdicts_impl(M, G0, F, VsImpl, VsIndep),
    assertion(VsImpl == VsIndep), assertion(VsImpl == [rejete([incompatibilites])]).

% aucun effet de cache : l'ordre K puis K⁻ puis K, sans vider les mémos, donne les mêmes verdicts (SPEC_CE § 5, risques : la mémoïsation du vérificateur)
test(pas_d_effet_de_cache_entre_k_et_k_moins, [forall(member(Nom, [inc6_direct, f2_l1]))]) :-
    temoin(Nom, M, G0, requete(_, F)), ksa_graphe_de(en, G0, G),
    avec_k_perm(M, complet, cache(G, F, V1, V2, V3, V4)),
    assertion(V1 == accepte), assertion(V2 == rejete([incompatibilites])), assertion(V3 == accepte), assertion(V4 == rejete([incompatibilites])).
cache(G, F, V1, V2, V3, V4, K) :-
    setup_call_cleanup(installer_index(ce, en, F, Sv),
        (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R), preuves_des_codes(R, [P|_]),
            Q = requete(ce, F),
            verificateur:verifier(K, G, Q, en, P, V1),
            alias_refutes:k_sans_alias_refutes(K, Km),
            verificateur:verifier(Km, G, Q, en, P, V2),
            verificateur:verifier(K, G, Q, en, P, V3),
            verificateur:verifier(Km, G, Q, en, P, V4) ),
        retablir_index(Sv)).

% les tables du noyau (satisfaction.pl) : un satisfaire sur K⁻ ne modifie pas le statut sous K, et réciproquement
test(les_tables_ne_melangent_pas_k_et_k_moins) :-
    temoin(inc6_direct, M, G0, Q), Q = requete(_, F), ksa_graphe_de(en, G0, G),
    avec_k_perm(M, complet, tables(G, F)).
tables(G, F, K) :-
    alias_refutes:k_sans_alias_refutes(K, Km), Q = requete(q, F),
    satisfaction:satisfaire(K, G, Q, [langue_requete(en)], resultat(S1, _, _)),
    satisfaction:satisfaire(Km, G, Q, [langue_requete(en)], resultat(S2, _, _)),
    satisfaction:satisfaire(K, G, Q, [langue_requete(en)], resultat(S3, _, _)),
    assertion(S1 == etablie), assertion(S2 == non_certifiee), assertion(S3 == etablie).

:- end_tests(ce_k_moins_implementation).

% ================================================================================================================================
:- begin_tests(ce_qualification).
% ================================================================================================================================

% qualification_alias_refutes(+K, +Preuves, +VerdictsMoins, -Q) : les cinq formes de SPEC_CE § 5 ; Preuves : celles du code ; verdicts Empreinte-V
avec_preuves(Nom, But) :-
    temoin(Nom, M, G0, requete(_, F)), ksa_graphe_de(en, G0, G), avec_k_perm(M, complet, prep(G, F, But)).
prep(G, F, But, K) :-
    setup_call_cleanup(installer_index(ce, en, F, Sv),
        (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R), preuves_des_codes(R, Ps), call(But, K, Ps) ),
        retablir_index(Sv)).
:- meta_predicate avec_preuves(+, 2).

emp(P, H) :- variant_sha1(P, H).

% (prédicats ordinaires, sans lambda : les liaisons d'assertion/1 ne sortent pas du but)
q_avec(Nom, Verdict, Q) :- avec_preuves(Nom, q_calcul(Verdict, Q)).
q_calcul(Verdict, Q, K, [P]) :-
    emp(P, H),
    (   Verdict == aucun -> Vs = [] ; Vs = [H-Verdict] ),
    alias_refutes:qualification_alias_refutes(K, [P], Vs, Q).

test(forme_depend) :-
    q_avec(inc6_direct, rejete([incompatibilites]), Q),
    assertion(Q = depend(1, _)), Q = depend(_, T), text_to_string(T, S), assertion(contient(S, "alias(i_p,i_q)")).
test(forme_independante_observee) :-
    q_avec(inc6_direct, accepte, Q), assertion(Q == independante_observee).
test(forme_autre_motif) :-
    q_avec(inc6_direct, rejete([chemin_non_certain]), Q),
    assertion(Q = autre_motif(_)), Q = autre_motif(T), text_to_string(T, S), assertion(contient(S, "chemin_non_certain")).
test(forme_incomplete, [forall(member(V, [aucun, non_verifie]))]) :-
    q_avec(inc6_direct, V, Q), assertion(Q = incomplet(0, 1, _)).
% négatif : un K sans alias réfuté : aucun, quels que soient les verdicts
test(forme_aucun, [forall(member(Nom-V, [temoin_neutre-rejete([incompatibilites]), temoin_neutre-aucun, chemin_sans_arete-accepte, chemin_sans_arete-aucun]))]) :-
    q_avec(Nom, V, Q), assertion(Q == aucun).

:- end_tests(ce_qualification).

% ================================================================================================================================
:- begin_tests(ce_limite_l_inc6).
% ================================================================================================================================
% Les formes X1 (CF-12) et X2 (CF-13) de la revue sémantique du 20/12 : L-INC6, limite DÉCLARÉE et NON COUVERTE par la garde (AMENDEMENT_CAMPAGNE_A_V2.md, § 2.2).
% L'attendu de la garde y est « sans effet » : le code reste exploitable. Ces tests NOMMENT la limite : ils ne disent pas que la conclusion est sûre. La vérité du
% cas (O1 : etablie ; O2 : 0 monde pour CF-12, 27 mondes pour CF-13) est dans tests/test_oracle_ksa4_cibles.py.

% X1 : aucun alias réfuté (K = K⁻) : alias_refutes/2 rend [] et K⁻ n'existe pas
test(x1_k_n_a_aucun_alias_refute_k_egal_k_moins) :-
    temoin(x1_chemin_sans_arete, M, _, _),
    avec_k_perm(M, complet, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs == []),
                                     assertion(\+ catch(alias_refutes:k_sans_alias_refutes(K, _), _, fail)) )).

% X2 : un seul alias réfuté, l'arête (i, j) ; le chemin x ~ m ~ n ~ y reste dans K⁻ (alias/2 de K⁻ le garde)
test(x2_une_arete_refutee_et_le_chemin_reste_dans_k_moins) :-
    temoin(x2_chemin_parallele, M, _, _),
    avec_k_perm(M, complet, [K]>>( alias_refutes:alias_refutes(K, Rs), assertion(Rs = [refute(alias(i_i, i_j), _, distincts(i_i, i_j, src), _)]),
        alias_refutes:k_sans_alias_refutes(K, Km),
        assertion(\+ Km:alias(i_i, i_j)),
        assertion(Km:alias(i_x, i_m)), assertion(Km:alias(i_m, i_n)), assertion(Km:alias(i_n, i_y)) )).

% X1 : sans effet, quels que soient les verdicts K⁻ fournis (K n'a pas d'alias réfuté) ; exploitable, la raison est celle des autres règles
test(x1_limite_non_couverte_sans_effet, [forall(member(Vm, [aucun, independant, tous(non_verifie)]))]) :-
    executer(x1_chemin_sans_arete, [vm(Vm)], Res), code_unique(Res, St, Exp, Raison, _),
    assertion(St == "etabli"), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re), assertion(\+ est_ce(Raison)).

% X2 : la preuve est acceptée sous K⁻ (le chemin y est resté) : « preuve indépendante observée », le code garde son exploitabilité : la limite non couverte
test(x2_limite_non_couverte_la_garde_voit_une_preuve_independante) :-
    executer(x2_chemin_parallele, [], Res), Res = res(_, info(_, _, VsM)),
    findall(V, member(_-V, VsM), Vs), assertion(Vs == [accepte]),
    code_unique(Res, St, Exp, Raison, _),
    assertion(St == "etabli"), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re), assertion(\+ est_ce(Raison)).

% X2, le négatif : sans le chemin parallèle (F2-L1 seule), la garde marque (la preuve ne tient pas sans l'arête réfutée)
test(x2_sans_le_chemin_parallele_la_garde_marque) :-
    temoin(f2_l1, M, G, Q),
    executer(t(M, G, Q), [], Res), code_unique(Res, "etabli", Exp, Raison, NP), assertion(Exp == false),
    prefixe_depend(NP, Pref), assertion(debut(Raison, Pref)).

% X2 : si K⁻ ne peut pas rejouer la preuve (verdict non_verifie), la qualification reste prudente, même pour une limite non couverte
test(x2_verdicts_non_verifie_prudent) :-
    executer(x2_chemin_parallele, [vm(tous(non_verifie))], Res), code_unique(Res, "etabli", Exp, Raison, NP), assertion(Exp == false),
    prefixe_incomplet(0, NP, Pref), assertion(debut(Raison, Pref)).

:- end_tests(ce_limite_l_inc6).

% ================================================================================================================================
% La commande autour des verdicts (oedipamaas:installer_verdicts) : K⁻ non constructible, ou vérificateur qui lève une erreur sous K⁻
% ================================================================================================================================
% Attendu (SPEC_CE § 3, cas 5 ; revue du code du 20/12, C1) : le verdict K⁻ de la preuve est non_verifie, le code est qualifié « alias réfuté : vérification sans les
% alias réfutés incomplète (0 sur N preuves examinées) ; alias réfutés : R », jamais une erreur du document ni « aucune des N preuves » ; le verdict sous K est
% conservé ; l'erreur est SIGNALÉE (message), pas avalée en silence ; seules les erreurs error(_, _) sont rattrapées : le délai doux (soft(_)) et la garde dure
% (time_limit_exceeded(_)) traversent. Les pannes sont injectées par wrap_predicate/3 sur le vérificateur ou sur k_sans_alias_refutes/2, le temps du test.

:- multifile user:message_hook/3.
:- dynamic user:message_hook/3.
:- dynamic ce_message_capte/2.
user:message_hook(Term, Kind, _) :- nb_current(ce_capture, true), memberchk(Kind, [warning, error]), assertz(ce_message_capte(Kind, Term)), fail.

% commande(+Temoin, +Options, -Res) : Res = cmd(Js, Vs, VsMoins) ou cmd_exception(E). Options : panne(verificateur(E)) | panne(k_moins(lever(E))) | panne(k_moins(echouer))
% | k(temporaire|permanent)
commande(Nom, Opts, Res) :-
    temoin(Nom, M, G0, requete(_, F)), ksa_graphe_de(en, G0, G),
    retractall(ce_message_capte(_, _)), nb_setval(ce_capture, true),
    setup_call_cleanup(true,
        catch(commande_(M, G, F, Opts, Res), E, Res = cmd_exception(E)),
        nb_setval(ce_capture, false)).
commande_(M, G, F, Opts, Res) :-
    (   memberchk(k(permanent), Opts)
    ->  avec_k_perm(M, complet, commande_corps(Opts, G, F, Res))
    ;   ksa_k_temporaire(ce_cmd, complet, M, [], commande_corps(Opts, G, F, Res)) ).
commande_corps(Opts, G, F, Res, K) :-
    setup_call_cleanup(
        installer_index(ce, en, F, Sv),
        setup_call_cleanup(
            ( oedipamaas:remettre_couts, oedipamaas:installer_verdicts, poser_panne(Opts, K) ),
            (   codage:coder(en, G, exhaustif, [k(K), normaliser(non)], R),
                findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
                findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM),
                sortie_noyau:kctx_de(K, "normal", KC),
                sortie_noyau:codes_vers_json(en, reglage(300000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
                preuves_des_codes(R, Ps),
                Res = cmd(Js, Vs, VsM, Ps) ),
            ( retirer_panne(Opts), oedipamaas:retirer_verdicts, oedipamaas:remettre_couts ) ),
        retablir_index(Sv)).

poser_panne(Opts, K) :-
    nb_setval(ce_k_sous_test, K),
    (   memberchk(panne(verificateur(E)), Opts)
    ->  wrap_predicate(verificateur:verifier(K0, G, Q, LQ, P, V), ce_panne_verificateur, W, ce_appel_panne_v(K0, G, Q, LQ, P, V, E, W))
    ;   true ),
    (   memberchk(panne(k_moins(Mode)), Opts)
    ->  wrap_predicate(alias_refutes:k_sans_alias_refutes(K1, Km), ce_panne_k_moins, W2, ce_appel_panne_k(K1, Km, Mode, W2))
    ;   true ).
retirer_panne(Opts) :-
    (   memberchk(panne(verificateur(_)), Opts) -> unwrap_predicate(verificateur:verifier/6, ce_panne_verificateur) ; true ),
    (   memberchk(panne(k_moins(_)), Opts) -> unwrap_predicate(alias_refutes:k_sans_alias_refutes/2, ce_panne_k_moins) ; true ).
% la panne : tout appel du vérificateur sous un autre K que celui du test (donc sous K⁻), jamais sous K
ce_appel_panne_v(K0, _, _, _, _, _, E, W) :-
    nb_getval(ce_k_sous_test, K),
    (   K0 \== K -> throw(E) ; call(W) ).
ce_appel_panne_k(_, _, lever(E), _) :- !, throw(E).
ce_appel_panne_k(_, _, echouer, _) :- fail.

% le code unique du document d'une commande
cmd_code_unique(cmd(Js, _, _, _), St, Hs, Exp, Raison) :-
    assertion(Js = [_]), Js = [J],
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, St), get_dict(hypotheses, J, Hs),
    get_dict(exploitabilite, J, E), get_dict(exploitable, E, Exp), get_dict(raison, E, Raison).

% ================================================================================================================================
:- begin_tests(ce_k_moins_prudent).
% ================================================================================================================================

% le contrôle : sans panne, la commande rend K⁻ rejeté pour la seule raison incompatibilites, le code est « aucune des 1 preuves rendues »
test(controle_sans_panne_k_permanent) :-
    commande(inc6_direct, [k(permanent)], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, Vs, VsM, Ps), assertion(Ps = [_]),
    findall(V, member(_-V, Vs), VsK), assertion(VsK == ["accepte"]),
    findall(V, member(_-V, VsM), VsMM), assertion(VsMM == [rejete([incompatibilites])]),
    cmd_code_unique(Res, St, Hs, Exp, Raison),
    assertion(St == "etabli"), assertion(Hs == []), assertion(Exp == false),
    prefixe_depend(1, Pref), assertion(debut(Raison, Pref)).

% le vérificateur lève une erreur sous K⁻ : verdict non_verifie, raison prudente, le code est gardé, le verdict sous K est conservé, l'erreur est signalée
test(erreur_du_verificateur_sous_k_moins, [forall(member(E, [error(resource_error(memoire_de_test), _), error(existence_error(procedure, ce_test/0), _),
                                                             error(type_error(integer, a), context(ce_test/0, _))]))]) :-
    commande(inc6_direct, [k(permanent), panne(verificateur(E))], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, Vs, VsM, Ps), assertion(Ps = [_]),
    findall(V, member(_-V, Vs), VsK), assertion(VsK == ["accepte"]),
    findall(V, member(_-V, VsM), VsMM), assertion(VsMM == [non_verifie]),
    cmd_code_unique(Res, St, Hs, Exp, Raison),
    assertion(St == "etabli"), assertion(Hs == []), assertion(Exp == false),
    prefixe_incomplet(0, 1, Pref), assertion(debut(Raison, Pref)),
    assertion(\+ contient(Raison, "aucune des")),
    partie_r(Raison, R), assertion(contient(R, "alias(i_p,i_q)")),
    assertion(( ce_message_capte(_, _) )).                  % pas de repli silencieux

% K⁻ ne peut pas être construit (erreur levée par k_sans_alias_refutes/2) ; et il échoue (« non construit ») : mêmes verdict et raison
test(k_moins_non_constructible_erreur) :-
    commande(inc6_direct, [k(permanent), panne(k_moins(lever(error(resource_error(memoire_de_test), _))))], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, _, VsM, _), findall(V, member(_-V, VsM), VsMM), assertion(VsMM == [non_verifie]),
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == false),
    prefixe_incomplet(0, 1, Pref), assertion(debut(Raison, Pref)),
    assertion(( ce_message_capte(_, _) )).
test(k_moins_non_constructible_echec) :-
    commande(inc6_direct, [k(permanent), panne(k_moins(echouer))], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, _, VsM, _), findall(V, member(_-V, VsM), VsMM), assertion(VsMM == [non_verifie]),
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == false),
    prefixe_incomplet(0, 1, Pref), assertion(debut(Raison, Pref)),
    assertion(( ce_message_capte(_, _) )).

% les mêmes pannes sur le témoin à deux preuves : le code garde ses deux preuves, « 0 sur 2 preuves examinées »
test(erreur_sous_k_moins_deux_preuves) :-
    commande(deux_preuves_dependantes, [k(permanent), panne(verificateur(error(resource_error(memoire_de_test), _)))], Res), assertion(Res = cmd(_, _, _, _)),
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == false),
    prefixe_incomplet(0, 2, Pref), assertion(debut(Raison, Pref)).

% le négatif : ce qui n'est pas error(_, _) n'est pas rattrapé : le délai doux (soft(_)) et la garde dure (time_limit_exceeded(_)) traversent la commande
test(le_delai_n_est_pas_avale, [forall(member(T, [soft(compilation), time_limit_exceeded(garde), time_limit_exceeded]))]) :-
    commande(inc6_direct, [k(permanent), panne(verificateur(T))], Res),
    assertion(Res == cmd_exception(T)).

% cas limite : une erreur sous K⁻ pour un code qui n'est pas concerné (K sans alias réfuté) : la panne n'est jamais déclenchée, aucun effet
test(k_sans_alias_refute_la_panne_n_est_pas_atteinte) :-
    commande(temoin_neutre, [k(permanent), panne(verificateur(error(resource_error(memoire_de_test), _)))], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, _, VsM, _), assertion(VsM == []),
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re).

% r2 de la revue : K en module TEMPORAIRE (ksa_k_temporaire, comme le harnais de la campagne) : aucune exception ne sort de la commande, le document garde son code,
% jamais exploitable ; la raison dit ce que le verdict K⁻ dit (rejeté pour la seule raison incompatibilites : « aucune des 1 preuves » ; non vérifié : « incomplète »)
test(k_en_module_temporaire_aucune_exception) :-
    commande(inc6_direct, [], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, _, VsM, _), findall(V, member(_-V, VsM), VsMM), assertion(VsMM = [_]), VsMM = [Vm],
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == false),
    (   Vm == rejete([incompatibilites]) -> prefixe_depend(1, Pref)
    ;   Vm == non_verifie -> prefixe_incomplet(0, 1, Pref) ),
    assertion(debut(Raison, Pref)).
% K temporaire et vérificateur en erreur sous K⁻ : la même qualification prudente
test(k_temporaire_et_erreur_sous_k_moins) :-
    commande(inc6_direct, [panne(verificateur(error(resource_error(memoire_de_test), _)))], Res), assertion(Res = cmd(_, _, _, _)),
    Res = cmd(_, _, VsM, _), findall(V, member(_-V, VsM), VsMM), assertion(VsMM == [non_verifie]),
    cmd_code_unique(Res, "etabli", [], Exp, Raison), assertion(Exp == false),
    prefixe_incomplet(0, 1, Pref), assertion(debut(Raison, Pref)).

:- end_tests(ce_k_moins_prudent).

% ================================================================================================================================
:- begin_tests(ce_r_pertinent).
% ================================================================================================================================
% R ne liste que les alias réfutés PERTINENTS (SPEC_CE § 3 : une extrémité dans la composante d'alias quelconques d'un candidat d'une preuve du code), SANS troncature
% (décision du 20/12 : la relation en cause reste toujours visible). Les statuts (`etablie` sous K, `non_certifiee` sous K⁻) viennent d'O1 (voir le journal du test).

nb_relations(R, N) :- aggregate_all(count, sub_string(R, _, _, _, " réfuté par "), N).

% r6 de la revue : douze alias réfutés sans rapport, dont aucun ne précède l'alias en cause : l'alias en cause est visible, les autres non, aucune troncature
test(l_alias_en_cause_est_visible_parmi_douze_hors_sujet) :-
    executer(inc6_douze_hors_sujet, [], Res), code_unique(Res, "etabli", Exp, Raison, NP), assertion(Exp == false),
    prefixe_depend(NP, Pref), assertion(debut(Raison, Pref)),
    partie_r(Raison, R),
    assertion(relation_visible(R, alias(i_p, i_q), "r_al", distincts(i_p, i_q, src), "r_d")),
    assertion(nb_relations(R, 1)),
    assertion(\+ contient(Raison, "autres)")), assertion(\+ contient(Raison, "(+")),
    assertion(\+ contient(Raison, "i_c0")), assertion(\+ contient(Raison, "i_c1")), assertion(\+ contient(Raison, "i_d")).

% un seul alias hors sujet : R ne mélange pas l'alias concerné et l'alias sans rapport (r5 de la revue)
test(un_alias_hors_sujet_n_est_pas_dans_r) :-
    executer(inc6_un_hors_sujet, [], Res), code_unique(Res, "etabli", false, Raison, _),
    partie_r(Raison, R), assertion(nb_relations(R, 1)),
    assertion(contient(R, "alias(i_p,i_q)")), assertion(\+ contient(R, "i_c01")), assertion(\+ contient(R, "i_d01")).

% le contrôle de la texture : inc6_direct sans alias hors sujet : R = l'unique alias réfuté (inchangé)
test(sans_alias_hors_sujet_r_est_l_alias_en_cause) :-
    executer(inc6_direct, [], Res), code_unique(Res, "etabli", false, Raison, _),
    partie_r(Raison, R), assertion(nb_relations(R, 1)), assertion(contient(R, "alias(i_p,i_q)")).

% la composante : (z, w) n'a aucune extrémité candidate, mais z est dans la composante d'alias quelconques de p (p ~ z non réfuté) : (z, w) est pertinent
test(un_alias_dans_la_composante_d_un_candidat_est_pertinent) :-
    executer(inc6_alias_dans_la_composante, [], Res), code_unique(Res, "etabli", false, Raison, _),
    partie_r(Raison, R), assertion(nb_relations(R, 2)),
    assertion(contient(R, "alias(i_p,i_q)")), assertion(contient(R, "alias(i_z,i_w)")),
    assertion(\+ contient(R, "alias(i_p,i_z)")).              % l'alias p ~ z n'est pas réfuté : il n'est pas dans R
% la composante par un alias CERTAIN (u est lié à p par un alias certain) : (u, v) est pertinent aussi
test(un_alias_dans_la_composante_par_un_alias_certain) :-
    executer(inc6_alias_par_un_alias_certain, [], Res), code_unique(Res, "etabli", false, Raison, _),
    partie_r(Raison, R), assertion(contient(R, "alias(i_p,i_q)")), assertion(contient(R, "alias(i_u,i_v)")), assertion(nb_relations(R, 2)).

% sans troncature : treize alias réfutés pertinents (le douze + l'alias en cause), tous visibles, aucune mention « autres »
test(treize_alias_pertinents_sans_troncature, [forall(member(Nom, [inc6_douze_pertinents, inc6_douze_dans_la_composante]))]) :-
    executer(Nom, [], Res), code_unique(Res, "etabli", false, Raison, _),
    partie_r(Raison, R), assertion(nb_relations(R, 13)),
    assertion(\+ contient(Raison, "autres)")), assertion(\+ contient(Raison, "(+")),
    assertion(contient(R, "alias(i_p,i_q)")),
    forall(between(1, 12, I),
           (   format(string(Rel), "~|~`0t~d~2+", [I]), 
               (   Nom == inc6_douze_pertinents -> format(string(A), "alias(i_p,i_w~w)", [Rel]) ; format(string(A), "alias(i_z,i_w~w)", [Rel]) ),
               assertion(contient(R, A)) )).

% R est trié : l'ordre de R ne dépend pas de l'ordre des faits de K (les alias hors sujet déclarés avant ou après)
test(r_ne_depend_pas_de_l_ordre_des_faits) :-
    temoin(inc6_alias_dans_la_composante, M, G, Q), reverse(M, MR),
    executer(t(M, G, Q), [], Res1), executer(t(MR, G, Q), [], Res2),
    code_unique(Res1, _, _, R1, _), code_unique(Res2, _, _, R2, _), assertion(R1 == R2).

% le négatif : K sans alias réfuté pertinent… la garde n'a pas lieu : un alias réfuté hors sujet ne marque pas un code qui n'en dépend pas (K à alias certain)
test(un_alias_hors_sujet_seul_ne_marque_pas) :-
    temoin(temoin_neutre, M0, G, Q), hors_sujet(3, Hs), append(M0, Hs, M),
    executer(t(M, G, Q), [], Res), code_unique(Res, "etabli", Exp, Raison, _),
    assertion(Exp == true), raison_etabli(Re), assertion(Raison == Re).

:- end_tests(ce_r_pertinent).


% ================================================================================================================================
% A5 : la couche C de KSA-3 en `complet` (le K de la campagne, construit par le constructeur sur l'extrait de la CI)
% ================================================================================================================================
% Les requêtes : les formes a à e de l'étude EFFETS_QA1_1912 (docs/mesures), par paire de clés, quatre combinaisons de langues. Par défaut un
% échantillon (les paires entre clés touchées, les formes b, c, e en fr-fr et en-en) ; OEDIPAMAAS_CE_A5=complet rejoue les 2 584 requêtes.
% Le compte des codes touchés est écrit sur la sortie d'erreur ; chaque code touché est rapporté (clé(s), langues, forme, raison).

:- dynamic k_c_dossier/1.
:- prolog_load_context(directory, D), assertz(ici_ce(D)).
:- dynamic ici_ce/1.
racine_ce(R) :- ici_ce(D), file_directory_name(D, D1), file_directory_name(D1, R).

construire_k_couche_c(Dossier) :-
    (   k_c_dossier(D0) -> Dossier = D0
    ;   racine_ce(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
        tmp_file(ce_couche_c, D1), make_directory_path(D1),
        process_create(path(swipl), [P, '--config', 'oedipamaas/k/configs/synthetique_a.pl', '--sortie', D1],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E), process_wait(Pid, St),
        (   St == exit(0) -> true ; format(user_error, "construction de la couche C : ~w~n~s~n", [St, Err]), throw(error(construction_en_echec(St), _)) ),
        assertz(k_c_dossier(D1)), Dossier = D1 ).
:- at_halt(forall(retract(k_c_dossier(D)), catch(delete_directory_and_contents(D), _, true))).

cles_touchees(['ALDOVRAND', 'BERENGUER', 'CADOC', 'DAGOBERT', 'ERWAN', 'FAUSTINE', 'GONTRAN', 'HILDEGARDE', 'IVON', 'YSOLINE']).
cles_temoins(['JOVIN', 'KERLAN', 'LANDRY', 'MAELYS', 'NOLWENN', 'PARIS', 'GAUDRIC', 'EVRARD']).

nom_de_cle(C, N) :- downcase_atom(C, N).

% graphe et requête d'une forme, pour deux clés (K1, K2)
requete_forme(a, [K1|_], G, F) :- nom_de_cle(K1, N1), G = [entite(e1, homme, p_1), nom(n1, e1, N1, p_2)], F = nom(v(x), [K1]).
requete_forme(b, [K1, K2], G, F) :- nom_de_cle(K1, N1), nom_de_cle(K2, N2),
    G = [entite(e1, homme, p_1), nom(n1, e1, N1, p_2), nom(n2, e1, N2, p_3)], F = et([nom(v(x), [K1]), nom(v(x), [K2])]).
requete_forme(c, [K1, K2], G, F) :- nom_de_cle(K1, N1), nom_de_cle(K2, N2),
    G = [entite(e1, homme, p_1), nom(n1, e1, N1, p_2), entite(e2, homme, p_3), nom(n2, e2, N2, p_4), distinct(e1, e2)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), distincts(v(x), v(y))]).
requete_forme(d, [K1, K2], G, F) :- nom_de_cle(K1, N1), nom_de_cle(K2, N2),
    G = [entite(e1, homme, p_1), nom(n1, e1, N1, p_2), entite(e2, homme, p_3), nom(n2, e2, N2, p_4)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), distincts(v(x), v(y))]).
requete_forme(e, [K1, K2], G, F) :- nom_de_cle(K1, N1), nom_de_cle(K2, N2),
    G = [entite(e1, homme, p_1), nom(n1, e1, N1, p_2), entite(e2, homme, p_3), nom(n2, e2, N2, p_4)],
    F = et([nom(v(x), [K1]), nom(v(y), [K2]), meme(v(x), v(y))]).

% l'exécution d'une requête sur le K de la couche C (module connaissances_k, usage « normal ») : le code unique, avec ses verdicts K⁻ (l'implémentation)
requete_c(LT, LQ, Forme, Cles, Res) :-
    requete_forme(Forme, Cles, G0, F), ksa_graphe_de(LT, G0, G), K = connaissances_k,
    setup_call_cleanup(installer_index(ce, LQ, F, Sv),
        (   codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R), preuves_des_codes(R, Ps),
            Q = requete(ce, F),
            verdicts_sous_k(K, G, Q, LQ, Ps, Vs),
            (   alias_refutes:k_sans_alias_refutes(K, Km)
            ->  findall(H-V, ( member(P, Ps), variant_sha1(P, H),
                               ( member(H-"accepte", Vs) -> verificateur:verifier(Km, G, Q, LQ, P, V) ; V = non_verifie ) ), VsM)
            ;   VsM = [] ),
            sortie_noyau:kctx_de(K, "normal", KC),
            sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)) ),
        retablir_index(Sv)),
    Res = res(Js, info(Ps, Vs, VsM)).

% ce que C_E marquerait, calculé par la définition (SPEC § 2, § 3) : établi sans hypothèse, K a des alias réfutés, et chaque preuve est acceptée sous K
% et rejetée sous K⁻ par la seule raison incompatibilites
c_e_attendu(Res) :-
    Res = res(Js, info(Ps, _, VsM)), Js = [J],
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, "etabli"), get_dict(hypotheses, J, []),
    Ps \== [], forall(( member(P, Ps), variant_sha1(P, H) ), memberchk(H-rejete([incompatibilites]), VsM)).

parametres_a5(Parametres) :-
    (   getenv('OEDIPAMAAS_CE_A5', complet)
    ->  cles_touchees(T), cles_temoins(W), append(T, W, Ks),
        findall(LT-LQ, member(LT-LQ, [fr-fr, en-en, fr-en, en-fr]), Ls), Formes = [a, b, c, d, e]
    ;   cles_touchees(Ks), Ls = [fr-fr, en-en], Formes = [b, c, e] ),
    findall(p(LT, LQ, Forme, Cles),
            (   member(Forme, Formes), member(LT-LQ, Ls),
                (   Forme == a -> member(K1, Ks), Cles = [K1]
                ;   member(K1, Ks), member(K2, Ks), K1 @=< K2, Cles = [K1, K2] ) ),
            Parametres).

% le rapport de A5 : sur la sortie d'erreur, et dans le fichier OEDIPAMAAS_CE_A5_SORTIE s'il est donné (plunit masque la sortie d'un test réussi)
rapporter_a5(NR, NV, NT, Touches) :-
    format(string(Tete), "A5 : ~d requetes, ~d sans code, ~d codes touches par la garde~n", [NR, NV, NT]),
    findall(L, ( member(e(LT, LQ, Forme, Cles, St, Raison, _, _), Touches), format(string(L), "A5 touche : ~q~n", [t(LT, LQ, Forme, Cles, St, Raison)]) ), Ls),
    atomics_to_string([Tete|Ls], Texte), format(user_error, "~s", [Texte]),
    (   getenv('OEDIPAMAAS_CE_A5_SORTIE', F), F \== ''
    ->  setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~s", [Texte]), close(S))
    ;   true ).

:- begin_tests(ce_a5, [setup(construire_k_couche_c(_)), cleanup(true)]).

% charge le K de la couche C dans le module connaissances_k
charger_k_c :- construire_k_couche_c(D), connaissances_k:charger(D).

test(k_de_la_couche_c_a_trois_alias_refutes_de_notre_etude) :-
    charger_k_c, alias_refutes:alias_refutes(connaissances_k, Rs), length(Rs, N),
    % l'étude EFFETS_QA1 : 3 conflits F-2 compilés en `complet` (2 directs isolés, 1 sur chemin) : 3 arêtes réfutées
    assertion(N == 3).

% A5 : les quatre renforcements de EFFETS_QA1 (GONTRAN-IVON, forme b, quatre combinaisons de langues) restent sous hypothèses : non touchés (lot 2)
test(les_quatre_renforcements_sous_hypotheses_ne_sont_pas_touches, [forall(member(LT-LQ, [fr-fr, en-en, fr-en, en-fr]))]) :-
    charger_k_c, requete_c(LT, LQ, b, ['GONTRAN', 'IVON'], Res), Res = res(Js, _), assertion(Js = [_]), Js = [J],
    get_dict(exploitabilite, J, E), get_dict(raison, E, Raison), get_dict(exploitable, E, Exp),
    get_dict(hypotheses, J, Hs),
    assertion(Hs \== []),                                          % ils sont restés sous hypothèses
    assertion(Exp == false), assertion(\+ est_ce(Raison)),         % la garde ne les touche pas : leur raison est celle des hypothèses
    get_dict(satisfaction, J, Sat), get_dict(statut, Sat, St),
    (   St == "etabli" -> assertion(Raison == "hypothèse non attestée") ; assertion(Raison == "conditionnel") ).

% la différence entre la sortie et la définition (C_E par le vérificateur sous K⁻) sur toutes les requêtes du jeu : aucune ; le compte des touchés est rapporté
test(sortie_egale_definition_et_compte_des_touches, [timeout(3600)]) :-
    charger_k_c, parametres_a5(Ps), length(Ps, NR),
    findall(r(LT, LQ, Forme, Cles, Res), ( member(p(LT, LQ, Forme, Cles), Ps), requete_c(LT, LQ, Forme, Cles, Res) ), Rs),
    length(Rs, NRs), assertion(NRs =:= NR),
    % une requête sans candidat n'a aucun code dans la sortie (sans_suffisante n'y figure pas) : comptée à part, jamais touchée
    findall(x, ( member(r(_, _, _, _, res([], _)), Rs) ), Vides), length(Vides, NV),
    findall(e(LT, LQ, Forme, Cles, St, Raison, Obs, Att),
            (   member(r(LT, LQ, Forme, Cles, Res), Rs), Res = res([J], _),
                get_dict(exploitabilite, J, E), get_dict(raison, E, Raison), get_dict(satisfaction, J, Sat), get_dict(statut, Sat, St),
                (   est_ce(Raison) -> Obs = oui ; Obs = non ),
                (   c_e_attendu(Res) -> Att = oui ; Att = non ) ),
            Es),
    length(Es, NE), assertion(NE + NV =:= NR),                       % chaque requête : un code, ou aucun
    findall(e(LT, LQ, Forme, Cles, Obs, Att, Raison), ( member(e(LT, LQ, Forme, Cles, _, Raison, Obs, Att), Es), Obs \== Att ), Ecarts),
    forall(member(X, Ecarts), format(user_error, "ECART A5 : ~q~n", [X])),
    assertion(Ecarts == []),                                       % la sortie égale la définition de C_E sur chaque requête
    findall(Eo, ( member(Eo, Es), Eo = e(_, _, _, _, _, _, oui, _) ), Touches), length(Touches, NT),
    rapporter_a5(NR, NV, NT, Touches),
    % aucune des quatre conclusions sous hypothèses (GONTRAN-IVON, forme b) n'est touchée (lot 2)
    assertion(\+ ( member(e(_, _, b, ['GONTRAN', 'IVON'], _, _, oui, _), Es) )).

:- end_tests(ce_a5).
