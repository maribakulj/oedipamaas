:- encoding(utf8).
/*  KSA-4 : les cas ciblés ajoutés par l'amendement du 20/12 (contre-modèles du déblocage d'INC-6) : CF-07 à CF-11 ; et par la revue sémantique du 20/12 : CF-12 (forme X1), CF-13 (forme X2).
    Spécification : AMENDEMENT_CAMPAGNE_A_V2.md, § 2.5 (donnees/etudes/arbitrages_ca_1912/) ; SPEC_CE.md, § 7 (A1).
    Données seulement, au format de ksa_cas.pl (voir LISEZMOI.md), chargées dans un module à part (ksa_cas_ksa4) : le fichier ksa_cas.pl
    (KSA-3 : 77 cas) n'est ni modifié ni rechargé, KSA-3 garde son nom et ses cas.

    Les attendus ne viennent pas d'une sortie du noyau :
      - CF-07 : le tableau de l'amendement (`etablie` ; `non_certifiee` ; O2 : 0 monde admissible) ;
      - CF-08 à CF-11 (« à rejouer ») : fixés après confrontation à l'oracle O1 (tests/oracle/oracle_noyau_04.py : statut sous K, sous K⁻, en
        `attestees_seules`) et à l'oracle O2 (tests/oracle/oracle_monde_t2.py : mondes admissibles sous Π_tous, avec la borne des atomes de requête portée
        à 4 : Q6 a quatre feuilles). Les deux oracles s'accordent sur chaque valeur écrite ici ; aucun attendu ne vient du seul noyau.
        Script de la confrontation : tests/test_oracle_ksa4_cibles.py (rejoue les deux oracles ; il est la source de ces valeurs).
    Le noyau les rejoue dans tests/plunit/test_campagne_a_ksa4_cibles.pl ; un désaccord noyau/oracle est une escalade, jamais un attendu changé.

    Notation de l'amendement : clos(L, C, Is) = att(designe(L, C, I)) pour I dans Is, et att(exhaustif(designe(L, C))).  */
version_jeu('KSA-4', '2026-12-20').
:- discontiguous ksa_k/2, ksa_k_variante/4, ksa_graphe/2, ksa_requete/2, ksa_cas/9, ksa_monde/3, ksa_nb_mondes/2, ksa_c_e/2.

% ---------------------------------------------------------------------------------------------------------------------
% G6, Q6 (amendement, § 2.5) : e1 homme nommé « abel » et « cain », e2 homme nommé « seth », distinct(e1, e2)
% ---------------------------------------------------------------------------------------------------------------------
ksa_graphe(g6, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3),
                entite(e2, homme, p_4), nom(n3, e2, seth, p_5), distinct(e1, e2)]).
ksa_requete(q6, requete(q, et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN']), nom(v(y), ['SETH']), distincts(v(x), v(y))]))).
% le graphe et la requête de CF-01 (ksa_cas.pl : g_david_et_goliath, q_david_et_goliath), recopiés : ce fichier ne dépend pas de ksa_cas.pl
ksa_graphe(g_cf01, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
ksa_requete(q_cf01, requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]))).

% ---------------------------------------------------------------------------------------------------------------------
% CF-07 inc6_direct : conflit direct isolé (i_p, i_q) ; INC-6 débloquée ; vérité vide
% ---------------------------------------------------------------------------------------------------------------------
ksa_k(k_cf07, [att(designe(en,'ABEL',i_a), r_aa), att(designe(en,'ABEL',i_p), r_ap), att(exhaustif(designe(en,'ABEL')), r_xa),
               att(designe(en,'CAIN',i_a), r_ca), att(designe(en,'CAIN',i_q), r_cq), att(exhaustif(designe(en,'CAIN')), r_xc),
               att(designe(en,'SETH',i_a), r_sa), att(exhaustif(designe(en,'SETH')), r_xs),
               prop(alias(i_p,i_q), r_al), att(distincts(i_p,i_q,src), r_d),
               conflit_declare(i_p, i_q, direct)]).
ksa_k_variante(k_cf07_sans_arete, k_cf07, [prop(alias(i_p,i_q), r_al), conflit_declare(i_p, i_q, direct)], []).
ksa_cas(cf_07, f8i, k_cf07, en, en, g6, q6,
        [attendu([mode(complet)], etablie, [], [], [], [amendement_cf07, o1, o2_vide]),
         attendu([mode(complet), k(k_cf07_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [amendement_cf07, o1]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'INC-6 debloquee par un conflit direct isole : ABEL clos sur {a,p}, CAIN sur {a,q}, SETH sur {a}, distincts(p,q) atteste, alias(p,q) propose ; etablie sous K, non_certifiee sous K-').
ksa_monde(cf_07, pi_tous, vide).
ksa_nb_mondes(cf_07, 0).
ksa_c_e(cf_07, oui).

% ---------------------------------------------------------------------------------------------------------------------
% CF-08 inc6_direct_non_vide : CF-07 avec i_r dans les clôtures d'ABEL et de CAIN et prop(alias(i_a, i_r)) ; mondes non vides
% ---------------------------------------------------------------------------------------------------------------------
ksa_k(k_cf08, [att(designe(en,'ABEL',i_a), r_aa), att(designe(en,'ABEL',i_p), r_ap), att(designe(en,'ABEL',i_r), r_ar), att(exhaustif(designe(en,'ABEL')), r_xa),
               att(designe(en,'CAIN',i_a), r_ca), att(designe(en,'CAIN',i_q), r_cq), att(designe(en,'CAIN',i_r), r_cr), att(exhaustif(designe(en,'CAIN')), r_xc),
               att(designe(en,'SETH',i_a), r_sa), att(exhaustif(designe(en,'SETH')), r_xs),
               prop(alias(i_a,i_r), r_aar), prop(alias(i_p,i_q), r_al), att(distincts(i_p,i_q,src), r_d),
               conflit_declare(i_p, i_q, direct)]).
ksa_k_variante(k_cf08_sans_arete, k_cf08, [prop(alias(i_p,i_q), r_al), conflit_declare(i_p, i_q, direct)], []).
ksa_cas(cf_08, f8i, k_cf08, en, en, g6, q6,
        [attendu([mode(complet)], etablie, [], [], [], [amendement_cf08, o1, o2_non_vide]),
         attendu([mode(complet), k(k_cf08_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [amendement_cf08, o1]),
         attendu([mode(attestees_seules)], etablie, [], [], [], [o1])],
        'comme cf_07 avec i_r ajoute aux clotures d ABEL et de CAIN et alias(a,r) propose : 7 mondes ; en attestees_seules les deux alias sont invisibles et la conclusion est etablie').
ksa_monde(cf_08, pi_tous, vrai).
ksa_nb_mondes(cf_08, 7).
ksa_c_e(cf_08, oui).

% ---------------------------------------------------------------------------------------------------------------------
% CF-09 inc6_chemin : l'arête directe est remplacée par le chemin p ~ m ~ n ~ q, distincts(m, n) : l'arête réfutée est (m, n), au milieu
% ---------------------------------------------------------------------------------------------------------------------
ksa_k(k_cf09, [att(designe(en,'ABEL',i_a), r_aa), att(designe(en,'ABEL',i_p), r_ap), att(exhaustif(designe(en,'ABEL')), r_xa),
               att(designe(en,'CAIN',i_a), r_ca), att(designe(en,'CAIN',i_q), r_cq), att(exhaustif(designe(en,'CAIN')), r_xc),
               att(designe(en,'SETH',i_a), r_sa), att(exhaustif(designe(en,'SETH')), r_xs),
               prop(alias(i_p,i_m), r_pm), prop(alias(i_m,i_n), r_mn), prop(alias(i_n,i_q), r_nq), att(distincts(i_m,i_n,src), r_d),
               conflit_declare(i_m, i_n, chemin)]).
ksa_k_variante(k_cf09_sans_arete, k_cf09, [prop(alias(i_m,i_n), r_mn), conflit_declare(i_m, i_n, chemin)], []).
ksa_cas(cf_09, f8i, k_cf09, en, en, g6, q6,
        [attendu([mode(complet)], etablie, [], [], [], [amendement_cf09, o1, o2_non_vide]),
         attendu([mode(complet), k(k_cf09_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [amendement_cf09, o1]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'INC-6 debloquee par une arete refutee intermediaire (m,n) : 7 mondes ; sous K- la composante de p n est plus reliee a celle de q').
ksa_monde(cf_09, pi_tous, vrai).
ksa_nb_mondes(cf_09, 7).
ksa_c_e(cf_09, oui).

% ---------------------------------------------------------------------------------------------------------------------
% CF-10 l1_trois : témoin minimal INC-5 (3 identifiants), arête réfutée (x, m) en tête de chemin
% ---------------------------------------------------------------------------------------------------------------------
ksa_k(k_cf10, [att(designe(en,'DAVID',i_x), r_dx), att(exhaustif(designe(en,'DAVID')), r_xx),
               att(designe(en,'GOLIATH',i_y), r_dy), att(exhaustif(designe(en,'GOLIATH')), r_xy),
               prop(alias(i_x,i_m), r_xm), prop(alias(i_m,i_y), r_my), att(distincts(i_x,i_m,src), r_d),
               conflit_declare(i_x, i_m, chemin)]).
ksa_k_variante(k_cf10_sans_arete, k_cf10, [prop(alias(i_x,i_m), r_xm), conflit_declare(i_x, i_m, chemin)], []).
ksa_cas(cf_10, f8, k_cf10, en, en, g_cf01, q_cf01,
        [attendu([mode(complet)], etablie, [], [], [], [amendement_cf10, o1, o2_non_vide]),
         attendu([mode(complet), k(k_cf10_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [amendement_cf10, o1]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'limite B5 (F2-L1) a trois identifiants : etablie sous K, non_certifiee sous K- ; 1 monde').
ksa_monde(cf_10, pi_tous, vrai).
ksa_nb_mondes(cf_10, 1).
ksa_c_e(cf_10, oui).

% ---------------------------------------------------------------------------------------------------------------------
% CF-11 chemin_sans_arete : chemin x ~ m ~ n ~ y et distincts(x, n) : aucune arête réfutée, K = K⁻ ; limite non couverte (déclarée)
% ---------------------------------------------------------------------------------------------------------------------
ksa_k(k_cf11, [att(designe(en,'DAVID',i_x), r_dx), att(exhaustif(designe(en,'DAVID')), r_xx),
               att(designe(en,'GOLIATH',i_y), r_dy), att(exhaustif(designe(en,'GOLIATH')), r_xy),
               prop(alias(i_x,i_m), r_xm), prop(alias(i_m,i_n), r_mn), prop(alias(i_n,i_y), r_ny), att(distincts(i_x,i_n,src), r_d)]).
ksa_cas(cf_11, f8, k_cf11, en, en, g_cf01, q_cf01,
        [attendu([mode(complet)], etablie, [], [], [], [amendement_cf11, o1, o2_non_vide]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'aucune arete refutee (distincts(x,n) ne separe aucun alias non certain) : K = K- ; la garde C_E ne couvre pas ce cas (limite declaree) ; 3 mondes').
ksa_monde(cf_11, pi_tous, vrai).
ksa_nb_mondes(cf_11, 3).
ksa_c_e(cf_11, non).

% ---------------------------------------------------------------------------------------------------------------------
% CF-12 chemin_refute_sans_arete_inc6 (forme X1 de la revue du 20/12) : p ~ m ~ q et distincts(p, q) : aucune arête réfutée, K = K⁻ ; INC-6 levée ; vérité vide
% ---------------------------------------------------------------------------------------------------------------------
% Limite déclarée L-INC6, NON COUVERTE par la garde C_E (amendement, § 2.2) : aucune arête d'alias n'a ses extrémités séparées (distincts(p, q) ne sépare aucun alias
% non certain : (p, m) et (m, q) ont chacun une extrémité hors de la distinction), donc K = K⁻ ; le chemin lève INC-6 et la conclusion est `etablie` alors que
% O2 ne trouve aucun monde admissible. Les attendus (O1 : etablie, etablie ; O2 : 0 monde) sont ceux de tests/test_oracle_ksa4_cibles.py.
ksa_k(k_cf12, [att(designe(en,'ABEL',i_a), r_aa), att(designe(en,'ABEL',i_p), r_ap), att(exhaustif(designe(en,'ABEL')), r_xa),
               att(designe(en,'CAIN',i_a), r_ca), att(designe(en,'CAIN',i_q), r_cq), att(exhaustif(designe(en,'CAIN')), r_xc),
               att(designe(en,'SETH',i_a), r_sa), att(exhaustif(designe(en,'SETH')), r_xs),
               prop(alias(i_p,i_m), r_pm), prop(alias(i_m,i_q), r_mq), att(distincts(i_p,i_q,src), r_d)]).
ksa_cas(cf_12, f8i, k_cf12, en, en, g6, q6,
        [attendu([mode(complet)], etablie, [], [], [], [revue_x1, o1, o2_vide]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'forme X1 : chemin reflute sans arete reflutee (p ~ m ~ q, distincts(p,q)) : K = K- ; INC-6 levee, etablie a verite vide (0 monde) ; limite L-INC6 non couverte par la garde C_E').
ksa_monde(cf_12, pi_tous, vide).
ksa_nb_mondes(cf_12, 0).
ksa_c_e(cf_12, non).

% ---------------------------------------------------------------------------------------------------------------------
% CF-13 f2_l1_chemin_parallele (forme X2 de la revue du 20/12) : F2-L1 (arête réfutée (i, j)) plus un chemin x ~ m ~ n ~ y avec distincts(x, n)
% ---------------------------------------------------------------------------------------------------------------------
% Limite non couverte : K⁻ perd l'arête réfutée (i, j) mais garde le chemin réfuté sans arête réfutée ; la preuve est acceptée sous K⁻ (« indépendante »)
% et la garde C_E ne marque pas le code. Sans le chemin parallèle (variante k_cf13_sans_chemin = f2_l1 / cf_03 de KSA-3 ; sans l'arête non plus : k_cf13_sans_chemin_sans_arete), K⁻ est `non_certifiee`.
ksa_k(k_cf13, [att(designe(en,'DAVID',i_x), r_dx), att(exhaustif(designe(en,'DAVID')), r_xx),
               att(designe(en,'GOLIATH',i_y), r_dy), att(exhaustif(designe(en,'GOLIATH')), r_xy),
               prop(alias(i_x,i_i), r_xi), prop(alias(i_j,i_y), r_jy), att(distincts(i_i,i_j,src), r_d), prop(alias(i_i,i_j), r_ij),
               prop(alias(i_x,i_m), r_xm), prop(alias(i_m,i_n), r_mn), prop(alias(i_n,i_y), r_ny), att(distincts(i_x,i_n,src2), r_d2),
               conflit_declare(i_i, i_j, chemin)]).
ksa_k_variante(k_cf13_sans_arete, k_cf13, [prop(alias(i_i,i_j), r_ij), conflit_declare(i_i, i_j, chemin)], []).
ksa_k_variante(k_cf13_sans_chemin, k_cf13, [prop(alias(i_x,i_m), r_xm), prop(alias(i_m,i_n), r_mn), prop(alias(i_n,i_y), r_ny), att(distincts(i_x,i_n,src2), r_d2)], []).
ksa_k_variante(k_cf13_sans_chemin_sans_arete, k_cf13, [prop(alias(i_x,i_m), r_xm), prop(alias(i_m,i_n), r_mn), prop(alias(i_n,i_y), r_ny), att(distincts(i_x,i_n,src2), r_d2),
                                                       prop(alias(i_i,i_j), r_ij), conflit_declare(i_i, i_j, chemin)], []).
ksa_cas(cf_13, f8, k_cf13, en, en, g_cf01, q_cf01,
        [attendu([mode(complet)], etablie, [], [], [], [revue_x2, o1, o2_non_vide]),
         attendu([mode(complet), k(k_cf13_sans_arete)], etablie, [], [], [], [revue_x2, o1]),
         attendu([mode(complet), k(k_cf13_sans_chemin)], etablie, [], [], [], [etude_b5, o1, o2_non_vide]),
         attendu([mode(complet), k(k_cf13_sans_chemin_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [etude_b5, o1]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [o1])],
        'forme X2 : F2-L1 (arete reflutee (i,j)) plus un chemin reflute x ~ m ~ n ~ y avec distincts(x,n) : K- (sans l arete) reste etablie, la preuve y est acceptee ; 27 mondes ; limite non couverte').
ksa_monde(cf_13, pi_tous, vrai).
ksa_nb_mondes(cf_13, 27).
ksa_c_e(cf_13, non).

% les témoins de l'étude B5 qui ne sont pas des CF numérotés (A1 de SPEC_CE.md, § 7), pour mémoire : leur description est dans
% tests/plunit/test_garde_alias_refutes.pl ; les statuts K / K⁻ de f2_l1 (= cf_03 de ksa_cas.pl), direct_isole (= cf_01), temoin_neutre
% sont ceux de l'étude B5, confrontés à O1 et O2 par tests/test_oracle_ksa4_cibles.py.
