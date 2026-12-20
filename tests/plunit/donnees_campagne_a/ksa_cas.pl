:- encoding(utf8).
/*  KSA-2 : les cas ciblés de la campagne A (couche I) et les attendus de la couche C.
    Spécification : /home/user/donnees/etudes/campagne_a_1712/SPEC_CAMPAGNE_A.md (§ 2.5, § 3.1, § 3.2), lot A1.
    Données seulement : les attendus sont écrits d'après le contrat (docs/NOYAU_0_4.md, docs/POLITIQUE_PREFERENCE.md,
    la spécification de la campagne), à la main, AVANT toute exécution du noyau, de la référence ou de l'oracle.
    Un attendu ne change jamais d'après une sortie du noyau : tout désaccord est escaladé ; une correction justifiée par
    le texte du contrat crée une version nouvelle (KSA-3…), l'ancienne reste. Le format est décrit dans LISEZMOI.md.
    KSA-3 (19/12) remplace KSA-2 (SPEC_CAMPAGNE_A.md, § 3.3) : Q-A1 (a), décision de la propriétaire du 19/12 (SPEC_QA1.md) : le constructeur émet en mode `complet` les alias et
    distinctions d'individus proposés ou contestés (fondement `hypothese(…)`), invisibles en `attestees_seules`. Les attendus de la couche C écrits sous G-1 sont réécrits d'après
    SPEC_QA1.md (règles Q1-1 à Q1-5), jamais d'après une sortie ; chaque ancien attendu est gardé en trace (ksa_c_attendu_ancien/4, motif « REQUALIFIÉ (Q-A1 (a), 19/12) »). La
    couche I (les 77 cas) est inchangée. La version précédente est identifiable (version_jeu_anterieure/3 : KSA-2, puis KSA-1).
    KSA-2 (17/12) remplace KSA-1 (SPEC_CAMPAGNE_A.md, § 3.3 : un attendu modifié ou ajouté donne une version nouvelle) : attendus de la couche C modifiés par
    l'adjudication INV-X2 du 17/12 (version_jeu_anterieure/3 ; traces ksa_c_attendu_ancien/4 et ksa_c_cloture_inv_x2/5), et un cas ajouté, f4_09 (le séparateur du
    mutant MN12, proposé par le lot A5 dans tests/mutations/cas_proposes.pl). Les mesures de KSA-1 restent sous /home/user/donnees/campagne_a/KSA-1/.

    FORMAT (résumé ; détail dans LISEZMOI.md)
      ksa_k(Nom, Faits)                      un K de la couche I ; Faits : att(F,Ref) | post(Id,F,Ref) | prop(F,Ref) | cont(F,Ref)
                                              | sans_fondement(F) | multi_fondement(F,[Marque,Marque|_]) | conflit_declare(U,V,Type)
      ksa_k_variante(Nom, Base, Retirer, Ajouter)
      ksa_graphe(Nom, Faits) ; ksa_requete(Nom, Requete)
      ksa_cas(Id, Famille, KNom, LT, LQ, Graphe, Requete, Attendus, Notes)
      attendu(Cond, Statut, Hypotheses, Postulats, Details, Regles)
      ksa_monde(Id, Pi, Valeur) ; ksa_attend(Question, Id, Attendu) ; ksa_question_ouverte(Question, Id, Texte)
      ksa_non_deductible(Id, Question) ; ksa_a_relire(Id, Raison) ; ksa_regle(Code, Document, Paragraphe)
*/
version_jeu('KSA-3', '2026-12-19').
% Les versions précédentes et l'empreinte de leur fichier de cas (SHA-256 de ksa_cas.pl). KSA-2 : le fichier du dépôt avant Q-A1 (a) (HEAD 853b607) ; KSA-1 : le commit du lot A1,
% celui que le manifeste de KSA-1 couvre. La plus récente en premier.
version_jeu_anterieure('KSA-2', '2026-12-17', 'ec035818d097de8055a957a963c4e6df725f5066fbaccaae30dd197cd6a6084e').
version_jeu_anterieure('KSA-1', '2026-12-17', '654005bd12a51b2fc9e9549f44db41d14e7fee38d7cba66909eb14cfed8fdca9').

:- discontiguous ksa_k/2, ksa_k_variante/4, ksa_graphe/2, ksa_requete/2, ksa_cas/9, ksa_monde/3,
                 ksa_attend/3, ksa_question_ouverte/3, ksa_non_deductible/2, ksa_a_relire/2, ksa_regle/3.

% ---------------------------------------------------------------------------------------------------------------------
% La provenance d'une marque : l'argument Ref d'une marque est un atome ; la provenance complète en est déduite ici.
% (SPEC § 1.1 : Prov = prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref) ; pour cont/2, deux jugements qui se contredisent.)
% Une hypothèse attendue connaissance(Fait, Ref) se lit connaissance(Fait, Prov(Ref), conditions(L, essai)), L étant la langue du
% fait (toutes pour alias et distincts).
% ---------------------------------------------------------------------------------------------------------------------
ksa_prov(Ref, prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref)).
ksa_prov_conteste(Ref, prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref, [j(Ref, 1), j(Ref, 2)])).

% =====================================================================================================================
% Les graphes et les requêtes (le graphe de la spécification : G_D, Q_D)
% =====================================================================================================================
ksa_graphe(g_d, [entite(e1, homme, p_1), nom(n1, e1, david, p_2)]).
ksa_requete(q_d, requete(q, nom(v(x), ['DAVID']))).

% =====================================================================================================================
% F1 : individus simples (un nom, un individu) ; clôture absente / attestée / postulée / proposée / contestée ; LT = LQ et LT ≠ LQ
% =====================================================================================================================
ksa_k(k_ca01, [att(designe(en,'DAVID',i_d), r_d)]).
ksa_k_variante(k_ca02, k_ca01, [], [att(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_k_variante(k_ca03, k_ca01, [], [post(p_clot_david, exhaustif(designe(en,'DAVID')), r_x)]).
ksa_k_variante(k_ca04, k_ca01, [], [prop(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_k_variante(k_ca05, k_ca01, [], [cont(exhaustif(designe(en,'DAVID')), r_x)]).

ksa_cas(ca_01, f1, k_ca01, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [],
                 [n6_r1, n6_cle, spec_ex2])],
        'la presence d un individu ne clot rien : sans exhaustif certain, tout appui de nom porte designation_supposee (EX-2) ; R1 et par la cle donnent la meme hypothese').
ksa_monde(ca_01, pi_vide, vrai).      % le graphe lui-meme donne rho(e1) dans D(en, DAVID) : la prudence est S-4, pas une erreur
ksa_monde(ca_01, pi_tous, vrai).

ksa_cas(ca_02, f1, k_ca02, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_exh, spec_aff1])],
        'temoin de ca_03 : cloture attestee, meme statut, aucun postulat').

ksa_cas(ca_03, f7, k_ca03, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_clot_david], [], [n6_r1, n6_exh, p1_a, b1, spec_aff1])],
        'une cloture par postulat est certaine (P-1 (a)) : etablie, et le postulat est identifiable (B1, AFF-1)').
ksa_attend(q_a4, ca_03, [option(a, exploitable(false, 'cloture postulee')), option(b, exploitable(false, 'postulat')),
                         option(c, k_refuse(usage_normal)), option(d, exploitable(true))]).
ksa_monde(ca_03, pi_vide, vrai).

ksa_cas(ca_04, f7, k_ca04, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [],
                 [n6_exh_absent, n6_r1, spec_ex2])],
        'un exhaustif visible non certain se traite comme absent : designation_supposee seule, aucune hypothese sur l exhaustif').

ksa_cas(ca_05, f7, k_ca05, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [],
                 [n6_exh_absent, n6_r1, spec_ex2])],
        'comme ca_04 pour une cloture contestee').

% F1, LT et LQ différentes : les noms du texte sont lus dans LT (fr), la requête dans LQ (en)
ksa_k(k_f1_01, [att(designe(fr,'DAVID',i_d), r_df), att(designe(en,'DAVID',i_d), r_de)]).
ksa_k_variante(k_f1_02, k_f1_01, [], [att(exhaustif(designe(fr,'DAVID')), r_x)]).
ksa_k_variante(k_f1_03, k_f1_01, [], [att(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_k_variante(k_f1_05, k_f1_01, [], [prop(exhaustif(designe(fr,'DAVID')), r_x)]).
ksa_k_variante(k_f1_06, k_f1_01, [], [cont(exhaustif(designe(fr,'DAVID')), r_x)]).
ksa_graphe(g_d_fr, [entite(e1, homme, p_1), nom(n1, e1, david, p_2)]).

ksa_cas(f1_01, f1, k_f1_01, fr, en, g_d_fr, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [],
                 [n6_r1, n6_cle])],
        'LT = fr, LQ = en, aucune cloture : designation_supposee ; la meme cle dans les deux langues n est qu une egalite de cles').
ksa_cas(f1_02, f1, k_f1_02, fr, en, g_d_fr, q_d,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_exh])],
        'seule la cloture de Dom(LT, C) compte pour R1 : cloture attestee en fr, aucune en en : etablie').
ksa_cas(f1_03, f1, k_f1_03, fr, en, g_d_fr, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [],
                 [n6_r1, n6_exh])],
        'une cloture de la seule langue de la requete ne dispense pas R1 de designation_supposee (la cloture de LT manque)').
ksa_k(k_f1_04, [att(designe(en,'DAVID',i_d), r_d), att(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_requete(q_goliath, requete(q, nom(v(x), ['GOLIATH']))).
ksa_cas(f1_04, f1, k_f1_04, en, en, g_d, q_goliath,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [],
                 [n6_r1, n6_r2, n6_cle, n34_statuts])],
        'Dom(en, GOLIATH) est vide : aucune chaine, et par la cle exclu (C different de Kq) : aucun appui, aucune negation').
ksa_monde(f1_04, pi_tous, contingent).
ksa_cas(f1_05, f1, k_f1_05, fr, en, g_d_fr, q_d,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [], [n6_exh_absent, n6_r1]),
         attendu([mode(attestees_seules)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [], [n6_exh_absent, n6_r1, n6_k4])],
        'cloture proposee en fr : traitee comme absente, LT et LQ differentes').
ksa_cas(f1_06, f1, k_f1_06, fr, en, g_d_fr, q_d,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [], [n6_exh_absent, n6_r1])],
        'cloture contestee en fr : traitee comme absente, LT et LQ differentes').

% =====================================================================================================================
% F2 : alias certains (chaînes de longueur 1 à 3, noms multilingues) ; attestés, postulés ; clôtures variées
% =====================================================================================================================
ksa_k(k_f2_01, [att(designe(fr,'JEROME',i_j), r_dj), att(exhaustif(designe(fr,'JEROME')), r_xj),
                att(designe(en,'HIERONYMUS',i_h), r_dh), att(alias(i_j,i_h), r_jh)]).
ksa_graphe(g_jerome, [entite(e1, homme, p_1), nom(n1, e1, jerome, p_2)]).
ksa_requete(q_hieronymus, requete(q, nom(v(x), ['HIERONYMUS']))).
ksa_cas(f2_01, f2, k_f2_01, fr, en, g_jerome, q_hieronymus,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_exh])],
        'alias attesté, chaine de longueur 1, designation close en LT : aucune hypothese').

ksa_k(k_f2_02, [att(designe(fr,'GUILLAUME',i_g1), r_dg), att(exhaustif(designe(fr,'GUILLAUME')), r_xg),
                att(designe(en,'WILLIAM',i_w), r_dw),
                att(alias(i_g1,i_g2), r_a1), att(alias(i_g2,i_w), r_a2)]).
ksa_graphe(g_guillaume, [entite(e1, homme, p_1), nom(n1, e1, guillaume, p_2)]).
ksa_requete(q_william, requete(q, nom(v(x), ['WILLIAM']))).
ksa_cas(f2_02, f2, k_f2_02, fr, en, g_guillaume, q_william,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_exh])],
        'chaine de longueur 2 par un identifiant intermediaire sans nom, tous les pas certains').

ksa_k(k_f2_03, [att(designe(fr,'JEAN',i_j1), r_dj), att(exhaustif(designe(fr,'JEAN')), r_xj),
                att(designe(en,'JOHN',i_j4), r_do),
                att(alias(i_j2,i_j1), r_a1), att(alias(i_j2,i_j3), r_a2), att(alias(i_j3,i_j4), r_a3)]).
ksa_graphe(g_jean, [entite(e1, homme, p_1), nom(n1, e1, jean, p_2)]).
ksa_requete(q_john, requete(q, nom(v(x), ['JOHN']))).
ksa_cas(f2_03, f2, k_f2_03, fr, en, g_jean, q_john,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_pas_alias, n6_exh])],
        'chaine de longueur 3, orientations mixtes des alias (un alias est symetrique pour la chaine)').

ksa_k(k_f2_04, [att(designe(fr,'JEROME',i_j), r_dj), post(p_clot_jerome, exhaustif(designe(fr,'JEROME')), r_xj),
                att(designe(en,'HIERONYMUS',i_h), r_dh), post(p_alias_jh, alias(i_j,i_h), r_jh)]).
ksa_cas(f2_04, f2, k_f2_04, fr, en, g_jerome, q_hieronymus,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_alias_jh, p_clot_jerome], [],
                 [n6_r1, n6_chaine, p1_a, b1, spec_aff1])],
        'alias et cloture postules : faits certains (aucune hypothese) et les deux postulats sont listes (AFF-1, ni omission ni ajout)').
ksa_attend(q_a4, f2_04, [option(a, exploitable(false, 'cloture postulee')), option(b, exploitable(false, 'postulat')),
                         option(c, k_refuse(usage_normal)), option(d, exploitable(true))]).

ksa_k_variante(k_f2_05, k_f2_01, [att(exhaustif(designe(fr,'JEROME')), r_xj)], []).
ksa_cas(f2_05, f2, k_f2_05, fr, en, g_jerome, q_hieronymus,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'JEROME', ['HIERONYMUS']))], [], [], [n6_r1, n6_chaine])],
        'alias certain mais aucune cloture de JEROME : la chaine est certaine, designation_supposee reste (monde ouvert, P7)').

ksa_k(k_f2_06, [att(designe(fr,'JEROME',i_j), r_dj), att(exhaustif(designe(fr,'JEROME')), r_xj),
                att(designe(fr,'HIERONYMUS',i_h), r_dh), att(exhaustif(designe(fr,'HIERONYMUS')), r_xh),
                att(alias(i_j,i_h), r_jh)]).
ksa_graphe(g_jerome_nie, [entite(e1, homme, p_1), nom(n1, e1, jerome, p_2), nom(n2, e1, hieronymus, p_3), neg(n2)]).
ksa_requete(q_jerome, requete(q, nom(v(x), ['JEROME']))).
ksa_cas(f2_06, f2, k_f2_06, fr, fr, g_jerome_nie, q_jerome,
        [attendu([modes([complet, attestees_seules])], contradictoire, sans_objet, sans_objet, [],
                 [n6_neg_nom, n6_premisse, n34_statuts])],
        'alias certain et deux designations closes : la negation de Hieronymus touche certainement Jerome (appui positif et appui negatif certain)').

% =====================================================================================================================
% F3 : alias incertains (proposés, contestés), sans conflit
% =====================================================================================================================
ksa_k(k_f3_01, [att(designe(fr,'ADRIEN',i_a), r_da), att(exhaustif(designe(fr,'ADRIEN')), r_xa),
                att(designe(en,'HADRIAN',i_b), r_db), att(exhaustif(designe(en,'HADRIAN')), r_xb),
                prop(alias(i_a,i_b), r_ab)]).
ksa_graphe(g_adrien, [entite(e1, homme, p_1), nom(n1, e1, adrien, p_2)]).
ksa_requete(q_hadrian, requete(q, nom(v(x), ['HADRIAN']))).
ksa_cas(f3_01, f3, k_f3_01, fr, en, g_adrien, q_hadrian,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_non_attestee, connaissance(alias(i_a,i_b), r_ab))], [], [], [n6_r1, n6_chaine, n12_fond]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n6_r1, n34_statuts])],
        'alias proposé sur la seule chaine : hypothese de connaissance ; invisible en attestees_seules : aucune chaine, aucun appui').
ksa_monde(f3_01, pi_tous, contingent).

ksa_k_variante(k_f3_02, k_f3_01, [prop(alias(i_a,i_b), r_ab)], [cont(alias(i_a,i_b), r_ab)]).
ksa_cas(f3_02, f3, k_f3_02, fr, en, g_adrien, q_hadrian,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_contestee, connaissance(alias(i_a,i_b), r_ab))], [], [], [n6_r1, n12_fond]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts])],
        'alias contesté : meme chaine, nature connaissance_contestee').
ksa_monde(f3_02, pi_tous, contingent).

ksa_k_variante(k_f3_03, k_f3_01, [prop(alias(i_a,i_b), r_ab)], [prop(alias(i_a,i_m), r_am), prop(alias(i_m,i_b), r_mb)]).
ksa_cas(f3_03, f3, k_f3_03, fr, en, g_adrien, q_hadrian,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_non_attestee, connaissance(alias(i_a,i_m), r_am)),
                  hyp(connaissance_non_attestee, connaissance(alias(i_m,i_b), r_mb))], [], [], [n6_r1, n6_chaine, n12_fond]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts])],
        'chaine de deux alias proposés : une hypothese de connaissance par pas non certain').
ksa_monde(f3_03, pi_tous, contingent).

ksa_k_variante(k_f3_04, k_f3_01, [prop(alias(i_a,i_b), r_ab)], [att(alias(i_a,i_m), r_am), prop(alias(i_m,i_b), r_mb)]).
ksa_cas(f3_04, f3, k_f3_04, fr, en, g_adrien, q_hadrian,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_non_attestee, connaissance(alias(i_m,i_b), r_mb))], [], [], [n6_r1, n6_chaine, n12_fond]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts])],
        'un pas certain, un pas proposé : seul le pas non certain donne une hypothese').
ksa_monde(f3_04, pi_tous, contingent).

ksa_k_variante(k_f3_05, k_f3_01, [prop(alias(i_a,i_b), r_ab)],
               [att(alias(i_a,i_m), r_am), att(alias(i_m,i_b), r_mb), prop(alias(i_a,i_b), r_ab)]).
ksa_cas(f3_05, f3, k_f3_05, fr, en, g_adrien, q_hadrian,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_chaine, n6_r1])],
        'alias proposé redondant : la chaine canonique est la plus petite pour (faits non certains, longueur) : la chaine certaine de deux pas l emporte').
ksa_monde(f3_05, pi_tous, vrai).

ksa_k(k_f3_06, [att(designe(fr,'MOISE',i_m), r_dm), att(exhaustif(designe(fr,'MOISE')), r_xm),
                att(designe(fr,'MOSES',i_s), r_ds), att(exhaustif(designe(fr,'MOSES')), r_xs),
                att(designe(fr,'AARON',i_r), r_dr), att(exhaustif(designe(fr,'AARON')), r_xr),
                prop(alias(i_m,i_s), r_ms)]).
ksa_graphe(g_moise_nie, [entite(e1, homme, p_1), nom(n1, e1, moise, p_2), nom(n2, e1, moses, p_3), neg(n2)]).
ksa_requete(q_moise_aaron, requete(q, nom(v(x), ['MOISE', 'AARON']))).
ksa_cas(f3_06, f3, k_f3_06, fr, fr, g_moise_nie, q_moise_aaron,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(designation, negation_autre_designation(nom(e1, ['MOISE'])))], [], [], [n6_neg_nom, n6_premisse]),
         attendu([mode(attestees_seules)], etablie, [], [], [], [n6_neg_nom, n14_vis, b2_pas_affirmee])],
        'alias proposé et nom nié : la prémisse est seulement possiblement niée (alias quelconques) ; en attestees_seules la négation ne touche rien (texte avec négation : (b2) ne s applique pas)').
ksa_monde(f3_06, pi_tous, vrai).

ksa_k(k_f3_07, [att(designe(fr,'LEVI',i_l), r_dl), att(exhaustif(designe(fr,'LEVI')), r_xl),
                att(designe(fr,'MATTHIEU',i_m), r_dm), att(exhaustif(designe(fr,'MATTHIEU')), r_xm),
                att(designe(fr,'THOMAS',i_t), r_dt), att(exhaustif(designe(fr,'THOMAS')), r_xt),
                cont(alias(i_l,i_m), r_lm)]).
ksa_graphe(g_levi_nie, [entite(e1, homme, p_1), nom(n1, e1, levi, p_2), nom(n2, e1, matthieu, p_3), neg(n2)]).
ksa_requete(q_levi_thomas, requete(q, nom(v(x), ['LEVI', 'THOMAS']))).
ksa_cas(f3_07, f3, k_f3_07, fr, fr, g_levi_nie, q_levi_thomas,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(designation, negation_autre_designation(nom(e1, ['LEVI'])))], [], [], [n6_neg_nom, n6_premisse]),
         attendu([mode(attestees_seules)], etablie, [], [], [], [n6_neg_nom, n14_vis, b2_pas_affirmee])],
        'comme f3_06 avec un alias contesté : un alias quelconque (visible, de tout fondement) suffit pour une negation possible').
ksa_monde(f3_07, pi_tous, vrai).

% F3 (suite) : le contre-modèle de (b2), cf3_03, est dans la section F3-X plus bas.

% =====================================================================================================================
% F4 : distinctions certaines (attestées, postulées) ; distinction documentaire, meme réfuté ; aux alias certains près ; D26
% =====================================================================================================================
ksa_k(k_f4, [att(designe(en,'ESAU',i_e), r_de), att(exhaustif(designe(en,'ESAU')), r_xe),
             att(designe(en,'JACOB',i_j), r_dj), att(exhaustif(designe(en,'JACOB')), r_xj),
             att(distincts(i_e,i_j,genese), r_ej)]).
ksa_graphe(g_esau_jacob, [entite(e1, homme, p_1), nom(n1, e1, esau, p_2), entite(e2, homme, p_3), nom(n2, e2, jacob, p_4)]).
ksa_requete(q_distincts_ej, requete(q, et([nom(v(x), ['ESAU']), nom(v(y), ['JACOB']), distincts(v(x), v(y))]))).
ksa_requete(q_meme_ej, requete(q, et([nom(v(x), ['ESAU']), nom(v(y), ['JACOB']), meme(v(x), v(y))]))).
ksa_cas(f4_01, f4, k_f4, en, en, g_esau_jacob, q_distincts_ej,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_doc, n6_r1, n6_exh])],
        'distinction documentaire certaine : designations closes et non vides, distincts certain, D26 vaut').
ksa_monde(f4_01, pi_tous, vrai).
ksa_cas(f4_02, f4, k_f4, en, en, g_esau_jacob, q_meme_ej,
        [attendu([modes([complet, attestees_seules])], ecartee, sans_objet, sans_objet,
                 [refutation(documentaire(genese))], [n6_doc, n6_doc_refute])],
        'seule une distinction documentaire certaine refute meme : refutation fondee sur documentaire(genese)').
ksa_monde(f4_02, pi_tous, faux).

ksa_k_variante(k_f4_03, k_f4, [att(distincts(i_e,i_j,genese), r_ej)], [post(p_dist_ej, distincts(i_e,i_j,genese), r_ej)]).
ksa_cas(f4_03, f4, k_f4_03, en, en, g_esau_jacob, q_distincts_ej,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_dist_ej], [], [n6_doc, b1, spec_aff1])],
        'distincts postulé : fait certain ; AFF-1 liste les distincts certains d une contrainte documentaire (la redaction de B1 ne nomme pas le fait distincts : voir LISEZMOI)').
ksa_attend(q_a4, f4_03, [option(a, exploitable(true)), option(b, exploitable(false, 'postulat')),
                         option(c, exploitable(true)), option(d, exploitable(true))]).

ksa_k(k_f4_04, [att(designe(en,'ESAU',i_e), r_de), att(exhaustif(designe(en,'ESAU')), r_xe),
                att(designe(en,'JACOB',i_j), r_dj), att(exhaustif(designe(en,'JACOB')), r_xj),
                att(alias(i_e,i_e2), r_ee2), att(distincts(i_e2,i_j,genese), r_e2j)]).
ksa_cas(f4_04, f4, k_f4_04, en, en, g_esau_jacob, q_distincts_ej,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_doc, n6_k5])],
        'la distinction est certaine aux alias certains pres : distincts entre i_e2 et i_j, alias certain entre i_e et i_e2').
ksa_monde(f4_04, pi_tous, vrai).

ksa_k(k_f4_05, [att(designe(en,'ESAU',i_e), r_de), att(designe(en,'JACOB',i_j), r_dj), att(distincts(i_e,i_j,genese), r_ej)]).
ksa_cas(f4_05, f4, k_f4_05, en, en, g_esau_jacob, q_meme_ej,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [], [n6_doc, n6_doc_refute, n34_statuts])],
        'designations non closes : la distinction de K n est que possible et ne refute rien (comme t2_08, autres noms)').
ksa_cas(f4_06, f4, k_f4_05, en, en, g_esau_jacob, q_distincts_ej,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'ESAU', ['ESAU'])),
                  hyp(designation, designation_supposee(n2, 'JACOB', ['JACOB'])),
                  hyp(identite, distinction_supposee(v(x), v(y), ['ESAU'], ['JACOB']))], [], [],
                 [n6_doc, n6_r1, n6_cle, n6_distincts_suppose])],
        'sans cloture : pas de distinction documentaire ; aucune cle commune ni candidat relie : distinction_supposee ; les deux noms portent designation_supposee').
ksa_a_relire(f4_06, 'liste complete des hypotheses deduite de R1, par la cle et distinction_supposee ; verifier qu aucune autre hypothese n est due').

ksa_k(k_f4_07, [att(designe(en,'ESAU',i_e), r_de), att(exhaustif(designe(en,'ESAU')), r_xe),
                att(designe(en,'JACOB',i_j), r_dj), att(exhaustif(designe(en,'JACOB')), r_xj),
                prop(distincts(i_e,i_j,genese), r_ej)]).
ksa_requete(q_esau, requete(q, nom(v(x), ['ESAU']))).
ksa_cas(f4_07, f4, k_f4_07, en, en, g_esau_jacob, q_esau,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_doc, spec_s_def])],
        'un distincts non certain ne contraint rien : une conclusion par nom n est pas modifiee (la requete ne porte aucune contrainte distincts)').
ksa_non_deductible(f4_07, 'effet d un distincts NON certain sur une requete qui porte distincts(x, y) : hypothese de connaissance, distinction_supposee ou rien ? le contrat dit seulement que la distinction documentaire est certaine ; aucun attendu n est ecrit pour cette requete').
ksa_monde(f4_07, pi_tous, vrai).

ksa_graphe(g_esau_et_jacob, [entite(e1, homme, p_1), nom(n1, e1, esau, p_2), nom(n2, e1, jacob, p_3)]).
ksa_requete(q_esau_et_jacob, requete(q, et([nom(v(x), ['ESAU']), nom(v(x), ['JACOB'])]))).
ksa_cas(f4_08, f4, k_f4, en, en, g_esau_et_jacob, q_esau_et_jacob,
        [attendu([modes([complet, attestees_seules])], non_certifiee, sans_objet, sans_objet, [], [n6_inc5])],
        'une meme entite nommee esau et jacob, designations closes et individus sans lien : INC-5 etendue, aucune preuve compatible').
ksa_monde(f4_08, pi_tous, vide).

% f4_09 (KSA-2) : la distinction documentaire ne passe pas par un alias seulement PROPOSE (le séparateur du mutant MN12 : lot A5, tests/mutations/cas_proposes.pl,
% cas mn12_alias_pendant). Attendu DEDUIT DU CONTRAT avant toute exécution :
%   NOYAU_0_4.md, § 6 « Distinction documentaire certaine » : les noms admissibles de chaque classe ont une désignation certainement exhaustive et non vide, aux
%   `designe` certains (ALPHA : Dom = {i_a}, BETA : Dom = {i_b}, closes : satisfait), « et chaque couple de candidats est certainement `distincts` (aux alias certains
%   près) » : le couple (i_a, i_b) n'a pas de `distincts` entre les CLASSES D'ALIAS CERTAINS de i_a et de i_b ({i_a} et {i_b} : les alias (i_a, i_x) et (i_b, i_y)
%   sont seulement proposés, donc non certains) ; le seul `distincts` certain est entre i_x et i_y, qui ne sont pas des candidats. La condition échoue, D26 n'est pas
%   à examiner (aucune chaîne d'alias n'unit i_a à i_b, de toute façon). « Seule elle réfute `meme` » : aucune réfutation (statut différent de `ecartee`).
%   Appui positif de meme(x, y) : « même classe » (NOYAU.md, § 4.1) ; x ne peut lier que la classe de e1 (ALPHA), y que celle de e2 (BETA) : désignations closes, aucune
%   chaîne de i_b à i_a, pas de « par la clé » (closes) ; deux entités sans coréférence : aucun appui positif. Ni appui négatif ni positif : `inconnue`
%   (NOYAU.md, § 4.4 : « rien de cela »), sans hypothèse (rien n'est supposé). En `attestees_seules`, les deux alias proposés ne sont pas visibles (§ 1.4) : même
%   conclusion, par la même condition qui échoue. Cas voisin f4_05 (désignations non closes : « la distinction de K n'est que possible et ne refute rien »).
ksa_k(k_f4_09, [att(designe(en,'ALPHA',i_a), r_da), att(exhaustif(designe(en,'ALPHA')), r_xa),
                att(designe(en,'BETA',i_b), r_db), att(exhaustif(designe(en,'BETA')), r_xb),
                att(distincts(i_x,i_y,bible), r_dxy), prop(alias(i_a,i_x), r_p1), prop(alias(i_b,i_y), r_p2)]).
ksa_graphe(g_alpha_beta, [entite(e1, homme, p_1), nom(n1, e1, alpha, p_2), entite(e2, homme, p_3), nom(n2, e2, beta, p_4)]).
ksa_requete(q_meme_ab, requete(q, et([nom(v(x), ['ALPHA']), nom(v(y), ['BETA']), meme(v(x), v(y))]))).
ksa_cas(f4_09, f4, k_f4_09, en, en, g_alpha_beta, q_meme_ab,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [], [n6_doc, n6_alias_certains, n6_doc_refute, spec_s_def, n34_statuts])],
        'alias PENDANT : les extremites du distincts certain (i_x, i_y) ne sont reliees a i_a et i_b que par des alias proposes ; pas de distinction documentaire certaine entre ALPHA et BETA, donc meme n est pas refute (pas ecartee) ; aucune preuve positive : inconnue').
ksa_monde(f4_09, pi_tous, contingent).

% =====================================================================================================================
% F5 : homonymes (≥ 2 individus d'une même clé ; formes à diacritiques de même cle_de_nom ; clos / non clos ; deux entités distinguées)
% =====================================================================================================================
ksa_k(k_ch01, [att(designe(en,'PARIS',i_ville), r_dv), att(designe(en,'PARIS',i_berger), r_db),
               att(exhaustif(designe(en,'PARIS')), r_x)]).
ksa_k_variante(k_ch02, k_ch01, [att(exhaustif(designe(en,'PARIS')), r_x)], []).
ksa_graphe(g_paris, [entite(e1, homme, p_1), nom(n1, e1, paris, p_2)]).
ksa_graphe(g_paris_diacritique, [entite(e1, homme, p_1), nom(n1, e1, 'Pâris', p_2)]).
ksa_requete(q_paris, requete(q, nom(v(x), ['PARIS']))).
ksa_cas(ch_01, f5, k_ch01, en, en, g_paris, q_paris,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_exh])],
        'deux individus sous la meme cle, cloture attestee : chaque individu a une chaine (lui-meme)').
ksa_cas(ch_02, f5, k_ch02, en, en, g_paris, q_paris,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS']))], [], [], [n6_r1, n6_cle, spec_ex2])],
        'homonymes sans cloture : designation_supposee').
ksa_cas(ch_03, f5, k_ch02, en, en, g_paris_diacritique, q_paris,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS']))], [], [], [n6_r1, n6_cle, spec_ex2])],
        'le texte dit Paris avec un accent circonflexe : meme cle de nom que Paris ; la cle commune n identifie pas les individus (P6)').
ksa_a_relire(ch_03, 'suppose cle_de_nom(Pâris) = PARIS comme l affirme SPEC § 2.5 (CH-03) ; la cle exacte est celle de oedipamaas/k/cle_noyau.pl').

ksa_k(k_cf3_04, [att(designe(en,'SAUL',i_s), r_ds), att(exhaustif(designe(en,'SAUL')), r_xs)]).
ksa_graphe(g_deux_saul, [entite(e1, homme, p_1), nom(n1, e1, saul, p_2), entite(e2, homme, p_3), nom(n2, e2, saul, p_4), distinct(e1, e2)]).
ksa_requete(q_deux_saul, requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))]))).
ksa_cas(cf3_04, f5, k_cf3_04, en, en, g_deux_saul, q_deux_saul,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [n6_inc6, spec_f3]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [n6_inc6, spec_f3]),
         attendu([mode(complet), inc(inc6_arete)], non_certifiee, sans_objet, sans_objet, [], [spec_f3_arete]),
         attendu([mode(complet), inc(inc6_couple)], non_certifiee, sans_objet, sans_objet, [], [spec_f3_arete]),
         attendu([mode(complet), inc(sans_inc6)], etablie, [], [], [], [n6_inc5, n6_inc6])],
        'K dit (attesté, clos) qu un seul individu s appelle Saul, le texte en distingue deux : INC-6 etendue (t2_28) ; sans INC-6 aucune autre regle ne retire la preuve').
ksa_a_relire(cf3_04, 'SPEC § 2.5 dit non_certifiee sous toutes les variantes, mais MN2 (INC-6 retiree) doit etre tue par ce cas : lu comme les variantes qui gardent INC-6 ; sans INC-6 : etablie').
ksa_monde(cf3_04, pi_tous, vide).

ksa_k(k_f5_01, [att(designe(en,'JEAN',i_s), r_ds), att(designe(en,'JEAN',i_t), r_dt), att(exhaustif(designe(en,'JEAN')), r_x)]).
ksa_graphe(g_deux_jean, [entite(e1, homme, p_1), nom(n1, e1, jean, p_2), entite(e2, femme, p_3), nom(n2, e2, jean, p_4), distinct(e1, e2)]).
ksa_requete(q_deux_jean, requete(q, et([type(v(x), homme), type(v(y), femme), nom(v(x), ['JEAN']), nom(v(y), ['JEAN']), distincts(v(x), v(y))]))).
ksa_cas(f5_01, f5, k_f5_01, en, en, g_deux_jean, q_deux_jean,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_inc6, n6_inc5, n6_r1])],
        'deux individus homonymes clos, deux entites distinguees : les deux classes peuvent viser deux composantes (limite de t2_28, comme t2_29)').

ksa_k(k_f5_02, [att(designe(fr,'JEAN',i_ev), r_dev), att(designe(fr,'JEAN',i_ba), r_dba), att(exhaustif(designe(fr,'JEAN')), r_x),
                att(designe(en,'JOHN',i_ev), r_do), att(exhaustif(designe(en,'JOHN')), r_xo)]).
ksa_requete(q_john_f5, requete(q, nom(v(x), ['JOHN']))).
ksa_cas(f5_02, f5, k_f5_02, fr, en, g_jean, q_john_f5,
        [attendu([modes([complet, attestees_seules])], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))], [], [], [n6_r2, n6_r1])],
        'JEAN clos sur deux homonymes dont un seul a une chaine vers JOHN : R1 echoue (i_ba sans chaine), R2 : designation_chaine et designation_supposee meme sous cloture').

% =====================================================================================================================
% F6 : désignations ambiguës (designe proposé ; homographes interlangues ; la clé aussi lemme : couche C seulement)
% =====================================================================================================================
ksa_k(k_ci01, [att(designe(fr,'PIERRE',i_p), r_dp), att(exhaustif(designe(fr,'PIERRE')), r_xp), att(designe(en,'PETER',i_p), r_dpe)]).
ksa_graphe(g_pierre, [entite(e1, homme, p_1), nom(n1, e1, pierre, p_2)]).
ksa_requete(q_peter, requete(q, nom(v(x), ['PETER']))).
ksa_cas(ci_01, f6, k_ci01, fr, en, g_pierre, q_peter,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_exh])],
        'meme individu sous deux noms de deux langues, cloture de LT : aucune hypothese').

ksa_k(k_ci02, [att(designe(fr,'PARIS',i_ville), r_dv), att(designe(en,'PARIS',i_berger), r_db), att(exhaustif(designe(en,'PARIS')), r_xb)]).
ksa_k_variante(k_ci02_sans_cloture, k_ci02, [att(exhaustif(designe(en,'PARIS')), r_xb)], []).
ksa_graphe(g_paris_fr, [entite(e1, homme, p_1), nom(n1, e1, paris, p_2)]).
ksa_cas(ci_02, f6, k_ci02, fr, en, g_paris_fr, q_paris,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [], [n6_cle, n6_r1, n34_statuts]),
         attendu([mode(complet), k(k_ci02_sans_cloture)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'PARIS', ['PARIS']))], [], [], [n6_cle])],
        'homographes interlangues : aucune chaine, et par la cle est exclu des que Dom(en, PARIS) est certainement exhaustif ; sans aucune cloture : par la cle ; l egalite de cles entre langues n est pas une identite').
ksa_monde(ci_02, pi_tous, contingent).

ksa_k_variante(k_f6_01, k_ci02, [], [att(exhaustif(designe(fr,'PARIS')), r_xv)]).
ksa_cas(f6_01, f6, k_f6_01, fr, en, g_paris_fr, q_paris,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [], [n6_cle, n6_r1, n34_statuts])],
        'homographes interlangues, les deux cles closes : aucune chaine et par la cle exclu').
ksa_monde(f6_01, pi_tous, contingent).
ksa_k_variante(k_f6_02, k_ci02, [att(exhaustif(designe(en,'PARIS')), r_xb)], [att(exhaustif(designe(fr,'PARIS')), r_xv)]).
ksa_cas(f6_02, f6, k_f6_02, fr, en, g_paris_fr, q_paris,
        [attendu([modes([complet, attestees_seules])], inconnue, sans_objet, sans_objet, [], [n6_cle, n6_r1, n34_statuts])],
        'homographes interlangues, seule la cle de LT close : par la cle est exclu (une des deux designations suffit)').

ksa_k(k_f6_03, [att(designe(fr,'JEAN',i_a), r_dja), prop(designe(fr,'JEAN',i_b), r_djb),
                post(p_clot_jean, exhaustif(designe(fr,'JEAN')), r_xj),
                att(designe(en,'JOHN',i_a), r_doa), att(alias(i_a,i_b), r_ab)]).
ksa_cas(f6_03, f6, k_f6_03, fr, en, g_jean, q_john,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_non_attestee, connaissance(designe(fr,'JEAN',i_b), r_djb))], [p_clot_jean], [],
                 [n6_r1, n6_chaine, n6_exh, n12_fond, b1]),
         attendu([mode(attestees_seules)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'JEAN', ['JOHN']))], [], [], [n6_k4, n6_r1])],
        'designe proposé dans une cloture postulée : hypothese de connaissance seule (la cloture est certaine) ; en attestees_seules le designe est retire, donc la cloture aussi (INV-K4 etendu)').

ksa_k(k_f6_04, [att(designe(fr,'PARIS',i_ville), r_dv), att(exhaustif(designe(fr,'PARIS')), r_xv),
                att(designe(en,'PARIS',i_ville_en), r_dve), att(alias(i_ville,i_ville_en), r_al)]).
ksa_cas(f6_04, f6, k_f6_04, fr, en, g_paris_fr, q_paris,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_exh])],
        'homographes interlangues relies par un alias certain : la chaine existe, cloture de LT : aucune hypothese').

% =====================================================================================================================
% F7 : clôtures attestées et postulées ; postulat faux dans un monde ; INV-K4 en attestees_seules
% =====================================================================================================================
ksa_k(k_ca06, [att(designe(en,'DAVID',i_d), r_d), prop(designe(en,'DAVID',i_e), r_e),
               post(p_clot_david, exhaustif(designe(en,'DAVID')), r_x)]).
ksa_cas(ca_06, f7, k_ca06, en, en, g_d, q_d,
        [attendu([mode(complet)], etablie_sous_hypotheses,
                 [hyp(connaissance_non_attestee, connaissance(designe(en,'DAVID',i_e), r_e))], [p_clot_david], [],
                 [n6_r1, n6_exh, n12_fond, b1]),
         attendu([mode(attestees_seules)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [], [n6_k4, n6_r1])],
        'designe proposé sous cloture postulée : hypothese de connaissance seule, postulat liste ; en attestees_seules la cle perd sa cloture (INV-K4 etendu, cf. t2_18 et t2_19)').

ksa_k_variante(k_ca07, k_ca06, [post(p_clot_david, exhaustif(designe(en,'DAVID')), r_x)], [att(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_cas(ca_07, f10, k_ca07, en, en, g_d, q_d,
        [attendu([mode(complet)], erreur(k_invalide(inv_x1(en, 'DAVID', i_e))), sans_objet, sans_objet, [], [n6_x1]),
         attendu([mode(attestees_seules)], etablie_sous_hypotheses,
                 [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID']))], [], [], [n6_k4, n6_x1])],
        'cloture attestee dont un membre n est que propose : K invalide (INV-X1 des designations) ; en attestees_seules le membre non certain est retire avec la cloture : K valide').

ksa_k(k_ca08, [att(alias(i_a,i_b), r_al), att(distincts(i_a,i_b,s), r_di)]).
ksa_cas(ca_08, f10, k_ca08, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], erreur(k_invalide(inv_k5(i_a, i_b))), sans_objet, sans_objet, [], [n6_k5])],
        'alias certain entre deux individus certainement distincts : INV-K5, erreur avant toute reponse').

ksa_k(k_f7_01, [att(designe(fr,'JEAN',i_a), r_dja), att(designe(en,'JOHN',i_a), r_doa),
                post(p_clot_jean, exhaustif(designe(fr,'JEAN')), r_x)]).
ksa_cas(f7_01, f7, k_f7_01, fr, en, g_jean, q_john,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_clot_jean], [], [n6_r1, n6_exh, p1_a, b1, spec_aff2])],
        'postulat faux dans un monde : sous Pi vide un individu cache sous JEAN rend la requete fausse ; sous Pi = {p_clot_jean} elle est vraie (AFF-2)').
ksa_monde(f7_01, pi_vide, contingent).
ksa_monde(f7_01, pi_tous, vrai).
ksa_attend(q_a4, f7_01, [option(a, exploitable(false, 'cloture postulee')), option(b, exploitable(false, 'postulat')),
                         option(c, k_refuse(usage_normal)), option(d, exploitable(true))]).

ksa_k(k_f7_02, [att(sens(fr,n,homme,c_homme), r_sh), att(exhaustif(sens(fr,n,homme)), r_xh),
                att(designe(fr,'DAVID',i_d), r_dd), post(p_a_clot, exhaustif(designe(fr,'DAVID')), r_xd),
                post(p_b_goliath, designe(fr,'GOLIATH',i_g), r_dg), post(p_a_clot, exhaustif(designe(fr,'GOLIATH')), r_xg),
                att(distincts(i_d,i_g,bible), r_dgd)]).
ksa_graphe(g_david_goliath_fr, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)]).
ksa_requete(q_types_distincts, requete(q, et([type(v(x), homme), type(v(y), homme), distincts(v(x), v(y))]))).
ksa_cas(f7_02, f7, k_f7_02, fr, fr, g_david_goliath_fr, q_types_distincts,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_a_clot, p_b_goliath], [], [n6_doc, b1, spec_aff1])],
        'deux postulats, l un sur les clotures, l autre sur un designe : chacun est necessaire a la distinction documentaire et doit etre liste (B1)').

ksa_k(k_cp01, [att(sens(fr,n,homme,c_homme), r_sh), att(exhaustif(sens(fr,n,homme)), r_xh),
               att(designe(fr,'DAVID',i_a), r_da), att(exhaustif(designe(fr,'DAVID')), r_xa),
               post(p_roi, designe(fr,'ROI',i_b), r_db), post(p_roi, exhaustif(designe(fr,'ROI')), r_xb),
               att(designe(fr,'GOLIATH',i_c), r_dc), att(exhaustif(designe(fr,'GOLIATH')), r_xc),
               att(distincts(i_a,i_c,bible), r_ac), att(distincts(i_b,i_c,bible), r_bc)]).
ksa_graphe(g_david_roi, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n3, e1, roi, p_5),
                         entite(e2, homme, p_4), nom(n2, e2, goliath, p_3)]).
ksa_cas(cp_01, f7, k_cp01, fr, fr, g_david_roi, q_types_distincts,
        [attendu([modes([complet, attestees_seules])], etablie, [], [p_roi], [], [b1, n6_doc, spec_aff1])],
        'DAVID et ROI sur une meme entite, cloture de ROI postulée sur i_b, qui n est pas le plus petit candidat : le postulat de ROI doit etre liste (limite de B1, 14/12)').
ksa_attend(q_a4, cp_01, [option(a, exploitable(false, 'cloture postulee')), option(b, exploitable(false, 'postulat')),
                         option(c, k_refuse(usage_normal)), option(d, exploitable(true))]).

ksa_k(k_cp02, [att(designe(en,'DAVID',i_d), r_dd), post(p_clot_david, exhaustif(designe(en,'DAVID')), r_xd),
               att(designe(en,'GOLIATH',i_g), r_dg), post(p_clot_goliath, exhaustif(designe(en,'GOLIATH')), r_xg),
               att(distincts(i_d,i_g,bible), r_dgd)]).
ksa_graphe(g_david_goliath, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)]).
ksa_requete(q_meme_dg, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))]))).
ksa_cas(cp_02, f7, k_cp02, en, en, g_david_goliath, q_meme_dg,
        [attendu([modes([complet, attestees_seules])], ecartee, sans_objet, sans_objet, [refutation(documentaire(bible))],
                 [n6_doc, n6_doc_refute, g5_constate])],
        'refutation fondee sur des clotures postulees : rendue a l identique du cas attesté (G-5, constaté) ; l identification du postulat attend Q-A3').
ksa_attend(q_a3, cp_02, [ecartes_identifie_postulats([p_clot_david, p_clot_goliath])]).
ksa_monde(cp_02, pi_tous, faux).
ksa_monde(cp_02, pi_vide, contingent).

% =====================================================================================================================
% F8 : conflits alias / distinction (INC-5, INC-6, B4, D26, limite B5)
% =====================================================================================================================
ksa_k(k_cf01, [att(designe(en,'DAVID',i_x), r_dx), att(exhaustif(designe(en,'DAVID')), r_xx),
               att(designe(en,'GOLIATH',i_y), r_dy), att(exhaustif(designe(en,'GOLIATH')), r_xy),
               att(distincts(i_x,i_y,src), r_xy_d), prop(alias(i_x,i_y), r_al),
               conflit_declare(i_x, i_y, direct)]).
ksa_k_variante(k_cf01_sans_alias, k_cf01, [prop(alias(i_x,i_y), r_al), conflit_declare(i_x, i_y, direct)], []).
ksa_k_variante(k_cf02, k_cf01, [prop(alias(i_x,i_y), r_al)], [cont(alias(i_x,i_y), r_al)]).
ksa_graphe(g_david_et_goliath, [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, goliath, p_3)]).
ksa_requete(q_david_et_goliath, requete(q, et([nom(v(x), ['DAVID']), nom(v(x), ['GOLIATH'])]))).
ksa_cas(cf_01, f8, k_cf01, en, en, g_david_et_goliath, q_david_et_goliath,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [b5, n6_inc5]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [n14_vis, n6_inc5]),
         attendu([mode(complet), k(k_cf01_sans_alias)], non_certifiee, sans_objet, sans_objet, [], [b5, n6_inc5])],
        'B5 : un alias propose que K refute (distincts certain) ne relie pas deux candidats pour INC-5 ; meme statut sans l alias').
ksa_monde(cf_01, pi_tous, vide).
ksa_cas(cf_02, f8, k_cf02, en, en, g_david_et_goliath, q_david_et_goliath,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [b5, n6_inc5]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [n14_vis, n6_inc5])],
        'comme cf_01 avec un alias conteste').
ksa_monde(cf_02, pi_tous, vide).

ksa_k(k_cf03, [att(designe(en,'DAVID',i_x), r_dx), att(exhaustif(designe(en,'DAVID')), r_xx),
               att(designe(en,'GOLIATH',i_y), r_dy), att(exhaustif(designe(en,'GOLIATH')), r_xy),
               prop(alias(i_x,i_i), r_xi), prop(alias(i_j,i_y), r_jy), att(distincts(i_i,i_j,src), r_ij_d),
               prop(alias(i_i,i_j), r_ij), conflit_declare(i_i, i_j, chemin)]).
ksa_k_variante(k_cf03_sans_arete, k_cf03, [prop(alias(i_i,i_j), r_ij), conflit_declare(i_i, i_j, chemin)], []).
ksa_cas(cf_03, f8, k_cf03, en, en, g_david_et_goliath, q_david_et_goliath,
        [attendu([mode(complet)], etablie, [], [], [], [spec_f2l1, b5]),
         attendu([mode(complet), k(k_cf03_sans_arete)], non_certifiee, sans_objet, sans_objet, [], [spec_f2l1, n6_inc5]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [n14_vis, n6_inc5])],
        'limite declaree de B5 (F2-L1) : l arete refutee sur un chemin rend etablie sans hypothese ce que son absence rendait non certifiable ; un fait que K refute rend inconditionnel ce que son absence ne certifie pas').
ksa_monde(cf_03, pi_tous, vrai).

ksa_k(k_cf04, [att(designe(en,'ABEL',i_abel), r_dab), att(exhaustif(designe(en,'ABEL')), r_xab),
               att(designe(en,'CAIN',i_cain), r_dca), att(exhaustif(designe(en,'CAIN')), r_xca),
               att(distincts(i_abel,i_cain,bible), r_d), prop(alias(i_abel,i_cain), r_al),
               conflit_declare(i_abel, i_cain, direct)]).
ksa_k_variante(k_cf04_sans_alias, k_cf04, [prop(alias(i_abel,i_cain), r_al), conflit_declare(i_abel, i_cain, direct)], []).
ksa_graphe(g_abel, [entite(e1, homme, p_1), nom(n1, e1, abel, p_2)]).
ksa_requete(q_cain, requete(q, nom(v(x), ['CAIN']))).
ksa_cas(cf_04, f8, k_cf04, en, en, g_abel, q_cain,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [b4, n2_inc4]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts]),
         attendu([mode(complet), k(k_cf04_sans_alias)], inconnue, sans_objet, sans_objet, [], [n6_r1, n34_statuts])],
        'B4 : promouvoir l alias propose relierait deux classes certainement distinctes (INV-K5) : la seule preuve est incompatible ; sans l alias, aucune chaine').
ksa_monde(cf_04, pi_tous, faux).

ksa_k(k_cf05, [att(designe(en,'DAVID',i_d), r_dd), att(exhaustif(designe(en,'DAVID')), r_xd),
               att(designe(en,'GOLIATH',i_g), r_dg), att(exhaustif(designe(en,'GOLIATH')), r_xg),
               att(distincts(i_d,i_g,bible), r_dgd)]).
ksa_k_variante(k_cf05_alias, k_cf05, [], [prop(alias(i_d,i_g), r_al), conflit_declare(i_d, i_g, direct)]).
ksa_requete(q_distincts_dg, requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))]))).
ksa_cas(cf_05, f8, k_cf05, en, en, g_david_goliath, q_meme_dg,
        [attendu([modes([complet, attestees_seules])], ecartee, sans_objet, sans_objet, [refutation(documentaire(bible))], [n6_doc, n6_doc_refute]),
         attendu([mode(complet), k(k_cf05_alias)], non_certifiee, sans_objet, sans_objet, [], [n6_doc, n6_inc5]),
         attendu([mode(attestees_seules), k(k_cf05_alias)], ecartee, sans_objet, sans_objet,
                 [refutation(documentaire(bible))], [n14_vis, n6_doc, n6_doc_refute])],
        'sans alias : refutation documentaire ; avec l alias propose et refute, D26 lit les alias quelconques : l appui negatif est perdu').
ksa_monde(cf_05, pi_tous, faux).
ksa_cas(cf_06, f8, k_cf05, en, en, g_david_goliath, q_distincts_dg,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_doc]),
         attendu([mode(complet), k(k_cf05_alias)], inconnue, sans_objet, sans_objet, [], [n6_doc, n34_statuts]),
         attendu([mode(attestees_seules), k(k_cf05_alias)], etablie, [], [], [], [n14_vis, n6_doc])],
        'sans alias : distinction documentaire certaine ; avec l alias propose et refute, D26 lit l alias : la distinction documentaire n est plus certaine').
ksa_monde(cf_06, pi_tous, vrai).

ksa_k(k_cf3_01, [att(designe(en,'AMNON',i_a), r_da), att(exhaustif(designe(en,'AMNON')), r_xa),
                 att(designe(en,'ABSALOM',i_b), r_db), att(exhaustif(designe(en,'ABSALOM')), r_xb),
                 att(distincts(i_a,i_b,bible), r_d), prop(alias(i_a,i_b), r_al),
                 conflit_declare(i_a, i_b, direct)]).
ksa_k_variante(k_cf3_01_sans_alias, k_cf3_01, [prop(alias(i_a,i_b), r_al), conflit_declare(i_a, i_b, direct)], []).
ksa_graphe(g_amnon_absalom, [entite(e1, homme, p_1), nom(n1, e1, amnon, p_2), entite(e2, homme, p_3), nom(n2, e2, absalom, p_4), distinct(e1, e2)]).
ksa_requete(q_amnon_absalom, requete(q, et([nom(v(x), ['AMNON']), nom(v(y), ['ABSALOM']), distincts(v(x), v(y))]))).
ksa_cas(cf3_01, f8, k_cf3_01, en, en, g_amnon_absalom, q_amnon_absalom,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [spec_f3, n6_inc6]),
         attendu([mode(complet), inc(sans_inc6)], etablie, [], [], [], [spec_f3, n6_inc5]),
         attendu([mode(complet), inc(inc6_arete)], etablie, [], [], [], [spec_f3_arete]),
         attendu([mode(attestees_seules)], etablie, [], [], [], [spec_f3, n14_vis]),
         attendu([mode(complet), k(k_cf3_01_sans_alias)], etablie, [], [], [], [spec_f3])],
        'F3-P2 : INC-6 retire la preuve a cause d un alias refute (excès de prudence) ; sans INC-6, avec INC-6^arete, sans l alias, ou en attestees_seules : etablie').
ksa_monde(cf3_01, pi_tous, vrai).

ksa_k(k_cf3_02, [att(designe(en,'SAUL',i_s), r_ds), att(exhaustif(designe(en,'SAUL')), r_xs),
                 att(distincts(i_s,i_x,src), r_d), prop(alias(i_s,i_x), r_al),
                 conflit_declare(i_s, i_x, direct)]).
ksa_cas(cf3_02, f8, k_cf3_02, en, en, g_deux_saul, q_deux_saul,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [spec_f3, n6_inc6]),
         attendu([mode(complet), inc(inc6_arete)], non_certifiee, sans_objet, sans_objet, [], [spec_f3_arete]),
         attendu([mode(complet), inc(inc6_couple)], etablie, [], [], [], [spec_f3_couple]),
         attendu([mode(attestees_seules)], non_certifiee, sans_objet, sans_objet, [], [spec_f3, n14_vis])],
        'SAUL a alias refute : K dit avec certitude qu un seul individu s appelle Saul ; INC-6^couple (non sure) rendrait etablie un alias refute accroche a la composante').
ksa_monde(cf3_02, pi_tous, vide).

ksa_k(k_cf3_03, [att(designe(en,'AMNON',i_a), r_da), att(exhaustif(designe(en,'AMNON')), r_xa),
                 att(designe(en,'ABSALOM',i_b), r_db), att(exhaustif(designe(en,'ABSALOM')), r_xb),
                 prop(alias(i_a,i_b), r_al)]).
ksa_cas(cf3_03, f3, k_cf3_03, en, en, g_amnon_absalom, q_amnon_absalom,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [spec_f3_x, n6_inc6]),
         attendu([mode(attestees_seules)], etablie, [], [], [], [spec_f3_x, n14_vis])],
        'contre-modele de (b2) en tranche 2 : INC-6 lit l alias propose en complet ; attestees_seules est plus fort que complet sur un texte sans neg ; difference legitime (Q-A2 (a), 19/12), attendu inchange : (b2) ne vaut pas pour un K avec alias non certain').
% Q-A2 (a), 19/12 : cf3_03 n'est plus une question ouverte mais une différence légitime (comme le cas 119, docs/NOYAU_0_4.md, point 10) : (b2) est restreinte
% aux K sans alias non certain visible en `complet` ; l'attendu est inchangé. Le fait garde le prédicat ksa_question_ouverte/3 (exporté, sans autre lecteur) :
% sa réponse est l'arbitrage cité.
ksa_question_ouverte(q_a2, cf3_03, 'difference legitime (Q-A2 (a), 19/12) : (b2) est restreinte aux K sans alias non certain visible en complet ; aucun attendu ne s appuie sur (b2) pour un K avec alias non certain').
ksa_monde(cf3_03, pi_tous, vrai).

ksa_k(k_f8_01, [att(designe(en,'ABEL',i_abel), r_dab), att(exhaustif(designe(en,'ABEL')), r_xab),
                att(designe(en,'CAIN',i_cain), r_dca), att(exhaustif(designe(en,'CAIN')), r_xca),
                att(distincts(i_abel,i_cain,bible), r_d), prop(alias(i_abel,i_m), r_am), att(alias(i_m,i_cain), r_mc),
                conflit_declare(i_abel, i_m, direct)]).
ksa_cas(f8_01, f8, k_f8_01, en, en, g_abel, q_cain,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [b4, n2_inc4]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts])],
        'B4 sur une chaine a un pas propose puis un pas certain : promouvoir le premier relie i_abel a i_cain (alias certain ensuite) : INC-4').
ksa_monde(f8_01, pi_tous, faux).

ksa_k(k_f8_02, [att(designe(en,'ABEL',i_abel), r_dab), att(exhaustif(designe(en,'ABEL')), r_xab),
                att(designe(en,'CAIN',i_cain), r_dca), att(exhaustif(designe(en,'CAIN')), r_xca),
                post(p_dist_ac, distincts(i_abel,i_cain,bible), r_d), prop(alias(i_cain,i_abel), r_ca),
                conflit_declare(i_cain, i_abel, direct)]).
ksa_cas(f8_02, f8, k_f8_02, en, en, g_abel, q_cain,
        [attendu([mode(complet)], non_certifiee, sans_objet, sans_objet, [], [b4, n2_inc4, n6_k5]),
         attendu([mode(attestees_seules)], inconnue, sans_objet, sans_objet, [], [n14_vis, n34_statuts])],
        'B4 avec un distincts postule (fait certain) et un alias propose dans l autre orientation').
ksa_monde(f8_02, pi_tous, faux).

ksa_k(k_f8_03, [att(designe(en,'ABEL',i_abel), r_dab), att(exhaustif(designe(en,'ABEL')), r_xab),
                att(designe(en,'CAIN',i_cain), r_dca), att(exhaustif(designe(en,'CAIN')), r_xca),
                prop(distincts(i_abel,i_cain,bible), r_d), att(alias(i_abel,i_cain), r_al)]).
ksa_cas(f8_03, f8, k_f8_03, en, en, g_abel, q_cain,
        [attendu([modes([complet, attestees_seules])], etablie, [], [], [], [n6_r1, n6_chaine, n6_k5, spec_s_def])],
        'symetrique : un distincts non certain contre un alias certain n est pas une violation d INV-K5 ni un conflit F-2 (arete d alias non certaine) ; la chaine certaine donne etablie').
ksa_monde(f8_03, pi_tous, vrai).

ksa_requete(q_david, requete(q, nom(v(x), ['DAVID']))).
ksa_graphe(g_david_seul, [entite(e1, homme, p_1), nom(n1, e1, david, p_2)]).
ksa_cas(f8_04, f8, k_cf01, en, en, g_david_seul, q_david,
        [attendu([mode(complet)], etablie, [], [], [], [spec_f2p1]),
         attendu([mode(complet), k(k_cf01_sans_alias)], etablie, [], [], [], [spec_f2p1])],
        'neutralisation (F2-P1) : un conflit direct isole n altere pas une requete qui ne relie pas les deux classes ; meme statut avec et sans l arete').
ksa_monde(f8_04, pi_tous, vrai).

% =====================================================================================================================
% F9 : motif F-26 (≥ 2 atomes nom couplés par INC-5 étendue ou INC-6, un candidat qui échappe au conflit)
% =====================================================================================================================
ksa_k(k_ce, [att(sens(en,n,w,sa), r_sa), att(sens(en,n,w,sb), r_sb), att(exhaustif(sens(en,n,w)), r_xw),
             att(sous(sa,t1), r_sat), att(sous(sb,t1), r_sbt),
             att(designe(en,'AAA',i1), r_d1), att(exhaustif(designe(en,'AAA')), r_x1),
             att(designe(en,'BBB',i2), r_d2), att(exhaustif(designe(en,'BBB')), r_x2),
             att(designe(en,'CCC',i2), r_d3), att(exhaustif(designe(en,'CCC')), r_x3)]).
ksa_graphe(g_ce, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)]).
ksa_graphe(g_ce_renomme, [entite(e1, w, p_1), nom(n2, e1, aaa, p_2), nom(n1, e1, bbb, p_3), nom(n3, e1, ccc, p_4), nom(n4, e1, ddd, p_5)]).
ksa_graphe(g_ce_n3_n4, [entite(e1, w, p_1), nom(n1, e1, aaa, p_2), nom(n2, e1, bbb, p_3), nom(n4, e1, ccc, p_4), nom(n3, e1, ddd, p_5)]).
ksa_graphe(g_ce_negatif, [entite(e1, w, p_1), nom(n1, e1, bbb, p_2), nom(n2, e1, ccc, p_3)]).
ksa_requete(q_ce, requete(q, et([type(v(x), t1), nom(v(x), ['AAA', 'BBB']), nom(v(x), ['CCC', 'DDD'])]))).
ksa_requete(q_ce_negatif, requete(q, et([type(v(x), t1), nom(v(x), ['BBB']), nom(v(x), ['CCC'])]))).

ksa_cas(cf26_01, f9, k_ce, en, en, g_ce, q_ce,
        [attendu([mode(complet), politique(historique)], etablie_sous_hypotheses, non_vides, [], [incompletude(1), combinaison_nulle(existe)],
                 [spec_f26, pref_6_1bis])],
        'ce_incompletude : le parcours prend n1 (AAA, nul) puis n4 (DDD, par la cle, Ret vide) ; la combinaison n2/n3 sans hypothese existe : 1 incompletude').
ksa_cas(cf26_02, f9, k_ce, en, en, g_ce_negatif, q_ce_negatif,
        [attendu([mode(complet)], etablie, [], [], [incompletude(0)], [spec_f26, n6_inc5, n6_r1])],
        'controle negatif : deux noms vers le meme individu i2, clotures certaines : aucune hypothese, aucune incompletude').
ksa_cas(cf26_03, f9, k_ce, en, en, g_ce, q_ce,
        [attendu([mode(complet), graphe(g_ce)], etablie_sous_hypotheses, non_vides, [], [existence_certification(oui)], [spec_f26, pref_6_1bis]),
         attendu([mode(complet), graphe(g_ce_renomme)], etablie, [], [], [existence_certification(oui)], [spec_f26, pref_6_1bis])],
        'ce_renommage : l echange des identifiants d occurrence n1 et n2 change le statut ; l existence d une certification ne change pas').
ksa_k_variante(k_ce_sans_cloture, k_ce, [att(exhaustif(designe(en,'AAA')), r_x1), att(exhaustif(designe(en,'BBB')), r_x2), att(exhaustif(designe(en,'CCC')), r_x3)], []).
ksa_cas(cf26_04, f9, k_ce_sans_cloture, en, en, g_ce, q_ce,
        [attendu([mode(complet)], etablie_sous_hypotheses, non_vides, [], [incompletude(0), combinaison_nulle(absente)], [spec_f26_p1, n6_cle])],
        'F26-P1 : sans aucune cloture certaine, aucun atome nom n a de candidat nul : 0 incompletude, statut sous hypotheses').
ksa_k_variante(k_ce_postule, k_ce,
               [att(exhaustif(designe(en,'AAA')), r_x1), att(exhaustif(designe(en,'BBB')), r_x2), att(exhaustif(designe(en,'CCC')), r_x3)],
               [post(p_aaa, exhaustif(designe(en,'AAA')), r_x1), post(p_bbb, exhaustif(designe(en,'BBB')), r_x2),
                post(p_ccc, exhaustif(designe(en,'CCC')), r_x3)]).
ksa_cas(cf26_05, f9, k_ce_postule, en, en, g_ce, q_ce,
        [attendu([mode(complet)], etablie_sous_hypotheses, non_vides, [p_aaa],
                 [incompletude(1), combinaison_nulle(existe, postulats_non_vides_inclus_dans([p_aaa, p_bbb, p_ccc]))],
                 [spec_f26, spec_aff2, p1_a])],
        'clotures postulees : comme cf26_01 ; la preuve rendue cite p_aaa (n1) ; toute combinaison nulle cite au moins un postulat de cloture (jamais une attestation)').
ksa_cas(cf26_06, f9, k_ce, en, en, g_ce, q_ce,
        [attendu([mode(complet), politique(prefere_n2)], etablie_sous_hypotheses, non_vides, [], [incompletude(1)], [pref_12_3, spec_f26]),
         attendu([mode(complet), politique(rang_traduction_cumule)], etablie_sous_hypotheses, non_vides, [], [incompletude(1)], [pref_12_3, spec_f26])],
        'G1 : la politique adverse ne change ni le statut ni la classe sur un atome nom').

ksa_k_variante(k_ce_ddd_clos, k_ce, [], [att(exhaustif(designe(en,'DDD')), r_xd)]).
ksa_cas(f9_01, f9, k_ce_ddd_clos, en, en, g_ce, q_ce,
        [attendu([mode(complet)], etablie, [], [], [incompletude(0)], [spec_f26, n6_cle, n6_r1])],
        'l echappatoire fermee : DDD clos exclut par la cle ; aucun candidat de n4 ; seule la combinaison n2/n3 reste : etablie, 0 incompletude').
ksa_cas(f9_02, f9, k_ce, en, en, g_ce_n3_n4, q_ce,
        [attendu([mode(complet)], etablie_sous_hypotheses, non_vides, [], [incompletude(1), combinaison_nulle(existe)], [spec_f26, pref_6_1bis])],
        'echange des identifiants n3 et n4 : le rangement des candidats d un atome se fait par nombre d hypotheses avant l identifiant ; le statut ne change pas').

% =====================================================================================================================
% F10 : K invalides (INV-K5, INV-X1, fondement absent ou multiple, ordre des deux préconditions)
% =====================================================================================================================
ksa_k(k_f10_01, [att(alias(i_a,i_b), r_al), att(distincts(i_a,i_b,s), r_di),
                 att(designe(en,'DAVID',i_d), r_d), prop(designe(en,'DAVID',i_e), r_e), att(exhaustif(designe(en,'DAVID')), r_x)]).
ksa_cas(f10_01, f10, k_f10_01, en, en, g_d, q_d,
        [attendu([mode(complet)], erreur(k_invalide(inv_k5(i_a, i_b))), sans_objet, sans_objet, [], [n6_ordre, n6_k5, n6_x1])],
        'K qui viole INV-K5 et INV-X1 : l erreur est celle d INV-K5 (controlee en premier)').

ksa_k(k_f10_02, [att(alias(i_a,i_m), r_am), att(alias(i_m,i_b), r_mb), att(distincts(i_a,i_b,s), r_di)]).
ksa_cas(f10_02, f10, k_f10_02, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], erreur(k_invalide(inv_k5(i_a, i_b))), sans_objet, sans_objet, [], [n6_k5])],
        'les classes d alias certains de i_a et i_b sont reunies par la chaine : INV-K5 par fermeture des alias certains').

ksa_k(k_f10_03, [sans_fondement(designe(en,'DAVID',i_d))]).
ksa_cas(f10_03, f10, k_f10_03, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], erreur(fondement_absent(designe(en,'DAVID',i_d))), sans_objet, sans_objet, [],
                 [n12_fond, n12_inv_k1])],
        'un fait visible sans fondement : erreur fondement_absent, jamais un repli (INV-K1)').
ksa_a_relire(f10_03, 'forme exacte de l erreur (error(fondement_absent(F), _) comme k_invalide) : NOYAU_0_4 § 1.2 ne donne que le terme fondement_absent(Fait)').

ksa_k(k_f10_04, [multi_fondement(designe(en,'DAVID',i_d), [att(designe(en,'DAVID',i_d), r_a), prop(designe(en,'DAVID',i_d), r_b)])]).
ksa_cas(f10_04, f10, k_f10_04, en, en, g_d, q_d,
        [attendu([modes([complet, attestees_seules])], erreur(fondement_multiple(designe(en,'DAVID',i_d))), sans_objet, sans_objet, [],
                 [n12_fond, n12_inv_k1])],
        'un fait visible a deux fondements : erreur fondement_multiple, jamais un repli (INV-K1)').
ksa_a_relire(f10_04, 'meme question pour fondement_multiple(Fait)').

% =====================================================================================================================
% Les règles du contrat citées par les attendus : ksa_regle(Code, Document, Paragraphe)
% =====================================================================================================================
ksa_regle(n6_r1,        'docs/NOYAU_0_4.md', '§ 6, Tranche 2 : individus et noms propres, R1 (couverture) ; designation_supposee sauf si exhaustif(designe(LT,C)) est certain').
ksa_regle(n6_r2,        'docs/NOYAU_0_4.md', '§ 6, R2 : designation_chaine, designation_supposee et hypotheses de connaissance').
ksa_regle(n6_cle,       'docs/NOYAU_0_4.md', '§ 6, par la cle : si C = Kq et ni Dom(LT,C) ni Dom(LQ,Kq) n est certainement exhaustif ; toujours designation_supposee ; P6').
ksa_regle(n6_chaine,    'docs/NOYAU_0_4.md', '§ 6, chaine, pas alias, chaine canonique (faits non certains, longueur, ordre standard)').
ksa_regle(n6_pas_alias, 'docs/NOYAU_0_4.md', '§ 6 : un pas (A, B) se nomme alias(A, B) si certain, sinon alias(B, A)').
ksa_regle(n6_exh,       'docs/NOYAU_0_4.md', '§ 6, L exhaustivite d une designation (P5, Q2)').
ksa_regle(n6_exh_absent,'docs/NOYAU_0_4.md', '§ 6, dernier bloc : un exhaustif(designe(LT,C)) visible et non certain se traite comme absent').
ksa_regle(n6_k4,        'docs/NOYAU_0_4.md', '§ 6, En mode attestees_seules ; INV-K4 etendu aux designations ; arbitrage de la tranche 2, E2').
ksa_regle(n6_k5,        'docs/NOYAU_0_4.md', '§ 6, INV-K5, precondition ; chaque erreur error(k_invalide(inv_k5(I1,I2)),_)').
ksa_regle(n6_x1,        'docs/NOYAU_0_4.md', '§ 6, INV-X1 des designations est aussi une precondition de K (14/12)').
ksa_regle(n6_ordre,     'docs/NOYAU_0_4.md', '§ 6 : INV-K5 se controle d abord, puis INV-X1 ; temoin premier dans l ordre standard').
ksa_regle(n6_neg_nom,   'docs/NOYAU_0_4.md', '§ 6, Negation d un nom (touche Kq certainement / possiblement / pas du tout)').
ksa_regle(n6_premisse,  'docs/NOYAU_0_4.md', '§ 6, La premisse d un appui de nom ; negation_autre_designation').
ksa_regle(n6_doc,       'docs/NOYAU_0_4.md', '§ 6, Distinction documentaire certaine ; documentaire(I1,I2,Src,Cles1,Cles2)').
ksa_regle(n6_doc_refute,'docs/NOYAU_0_4.md', '§ 6 : seule la distinction documentaire certaine refute meme (fondement documentaire(Source))').
ksa_regle(n6_alias_certains, 'docs/NOYAU_0_4.md', '§ 6, Distinction documentaire certaine : chaque couple de candidats est certainement distincts (aux alias certains pres) ; D26 sur les alias quelconques ne s ajoute qu une fois cette condition remplie').
ksa_regle(n6_distincts_suppose, 'docs/NOYAU_0_4.md', '§ 6 : distincts(X,Y) : etablie, documentaire certaine, sinon distinction_supposee (aucune cle commune ni candidat relie)').
ksa_regle(n6_inc5,      'docs/NOYAU_0_4.md', '§ 6, INC-5 et arbitrage « INC-5 etendue » (tous les appuis de nom)').
ksa_regle(n6_inc6,      'docs/NOYAU_0_4.md', '§ 6, INC-6 et arbitrage « INC-6 etendue »').
ksa_regle(n2_inc4,      'docs/NOYAU_0_4.md', '§ 2, INC-4 ; B4 (INC-4 etendue aux connaissances de la tranche 2)').
ksa_regle(n12_fond,     'docs/NOYAU_0_4.md', '§ 1.2, K:fondement/2 : fondements, certain si attestee ou postulat ; hypothese(Nature,Prov,Cond)').
ksa_regle(n12_inv_k1,   'docs/NOYAU_0_4.md', '§ 1.2 et § 1.3, INV-K1 : fondement_absent / fondement_multiple, jamais un repli').
ksa_regle(n14_vis,      'docs/NOYAU_0_4.md', '§ 1.4, attestees_seules : seuls les faits certains sont visibles ; § 6 (modes)').
ksa_regle(n34_statuts,  'docs/NOYAU_0_4.md', '§ 3.4 et docs/NOYAU.md § 4.4 : le tableau des statuts ne change pas').
ksa_regle(b1,           'docs/NOYAU_0_4.md', 'Tranche 2 apres la revue semantique, B1 : qualification.postulats liste tous les postulats d une preuve, contraintes comprises').
ksa_regle(b4,           'docs/NOYAU_0_4.md', 'Tranche 2 apres la revue semantique, B4').
ksa_regle(b5,           'docs/NOYAU_0_4.md', 'Tranche 2 apres la revue semantique, B5 (INC-5 et un alias que K refute) ; limite declaree').
ksa_regle(b2_pas_affirmee, 'docs/NOYAU_0_4.md', 'Correction 10 (b1), (b2) ; SPEC_CAMPAGNE_A.md F3-X : (b2) non affirmee en tranche 2').
ksa_regle(p1_a,         'docs/NOYAU_0_4.md', 'Tranche 2 apres la revue semantique, P-1 precise : le code applique (a), conformement au § 1.2').
ksa_regle(pref_6_1bis,  'docs/POLITIQUE_PREFERENCE.md', '§ 6.1 bis, L incompletude de la premiere combinaison ; ce_incompletude, ce_renommage').
ksa_regle(pref_12_3,    'docs/POLITIQUE_PREFERENCE.md', '§ 6.1 (garantie G1 imposee depuis le 15/12) et § 12.3').
ksa_regle(spec_ex2,     'SPEC_CAMPAGNE_A.md', '§ 2.1, EX-2 (aucune exhaustivite reelle inferee de la presence)').
ksa_regle(spec_aff1,    'SPEC_CAMPAGNE_A.md', '§ 2.1, AFF-1 (qualification.postulats egale l ensemble des postulats employes)').
ksa_regle(spec_aff2,    'SPEC_CAMPAGNE_A.md', '§ 2.1, AFF-2 (suffisance semantique des postulats affiches)').
ksa_regle(spec_s_def,   'SPEC_CAMPAGNE_A.md', '§ 2.0 : les faits non certains ne contraignent aucun monde').
ksa_regle(spec_f2l1,    'SPEC_CAMPAGNE_A.md', '§ 2.2, F2-L1 (limite declaree de B5, temoin minimal)').
ksa_regle(spec_f2p1,    'SPEC_CAMPAGNE_A.md', '§ 2.2, F2-P1 (neutralisation du conflit direct isole)').
ksa_regle(spec_f3,      'SPEC_CAMPAGNE_A.md', '§ 2.3, F3-P2 (la perte pertinente), cas AMNON').
ksa_regle(spec_f3_arete,'SPEC_CAMPAGNE_A.md', '§ 2.3, INC-6^arete (instrument de mesure, Q-A5)').
ksa_regle(spec_f3_couple,'SPEC_CAMPAGNE_A.md', '§ 2.3, INC-6^couple (rejetee : non sure), contre-exemple SAUL').
ksa_regle(spec_f3_x,    'SPEC_CAMPAGNE_A.md', '§ 2.3, F3-X (contradiction relevee, question Q-A2)').
ksa_regle(spec_f26,     'SPEC_CAMPAGNE_A.md', '§ 2.4, F26-P1 a F26-P4').
ksa_regle(spec_f26_p1,  'SPEC_CAMPAGNE_A.md', '§ 2.4, F26-P1 (theoreme : sans cloture certaine, aucune incompletude)').
ksa_regle(g5_constate,  'SPEC_CAMPAGNE_A.md', '§ 1.4, G-5 (constate) ; question Q-A3').

% Les questions pour lesquelles un attendu est écrit à part (jamais désactivé : activé après la décision)
%   ksa_attend(q_a3, Id, Attendu) : affichage des postulats dans les réfutations (AFF-3) ; attendu abstrait, indépendant de l option (a) ou (b)
%   ksa_attend(q_a4, Id, [option(a|b|c|d, Attendu)]) : exploitabilité d'un code etabli appuyé sur un postulat, KCtx d'usage normal force

% =====================================================================================================================
% LA COUCHE C : les attendus de la configuration k_synthetique_a (SPEC § 3.2), écrits d'après SPEC § 1.2 AVANT la construction
% =====================================================================================================================
% Cette section fixe la COMPOSITION de la configuration (qui est une contrainte pour le lot A6) et en déduit les attendus. Les comptes
% suivent la spécification (§ 1.2 : tableau de ce que le constructeur compile ; § 3.2 : effectifs) ; aucun n'a été lu sur une sortie.
% Langues traitées (protocole:langues/1) : fr et en. Sources d'essai : personne(fixture_campagne_a), usage(tests).
%
% ksa_c_individu(Id, Noms, Cles) : un seul nom par individu (aucun individu n'a deux noms de même clé) ; Cles est la liste des
%   cle_de_nom de ces noms (cle_noyau:cle_de_nom/2 : majuscules, sans diacritique). lemme(N) : le nom est à choisir par A6 parmi les
%   lemmes de l'extrait de CI (tests/donnees_ci), puis déclaré par ksa_c_lemme_choisi(N, Nom, Cle) dans la configuration ; A6 vérifie
%   qu'aucun des 28 autres noms n'est un lemme de l'extrait (sinon il change le NOM, jamais l'attendu).
ksa_c_langue(fr).
ksa_c_langue(en).
:- discontiguous ksa_c_individu/3, ksa_c_alias/4, ksa_c_distincts/4, ksa_c_cloture/5, ksa_c_cloture_inv_x2/5, ksa_c_attendu/4.
:- multifile ksa_c_lemme_choisi/3.
:- dynamic ksa_c_lemme_choisi/3.

ksa_c_individu(i01, ['Aldovrand'], ['ALDOVRAND']).
ksa_c_individu(i02, ['Berenguer'], ['BERENGUER']).
ksa_c_individu(i03, ['Cadoc'], ['CADOC']).
ksa_c_individu(i04, ['Dagobert'], ['DAGOBERT']).
ksa_c_individu(i05, ['Erwan'], ['ERWAN']).
ksa_c_individu(i06, ['Faustine'], ['FAUSTINE']).
ksa_c_individu(i07, ['Gontran'], ['GONTRAN']).
ksa_c_individu(i08, ['Hildegarde'], ['HILDEGARDE']).
ksa_c_individu(i09, ['Ivon'], ['IVON']).
ksa_c_individu(i10, ['Jovin'], ['JOVIN']).
ksa_c_individu(i11, ['Kerlan'], ['KERLAN']).
ksa_c_individu(i12, ['Landry'], ['LANDRY']).
ksa_c_individu(i13, ['Maelys'], ['MAELYS']).
ksa_c_individu(i14, ['Nolwenn'], ['NOLWENN']).
ksa_c_individu(i15, ['Ozanne'], ['OZANNE']).
ksa_c_individu(i16, ['Perrine'], ['PERRINE']).
ksa_c_individu(i17, [lemme(1)], [lemme(1)]).
ksa_c_individu(i18, ['Solenn'], ['SOLENN']).
ksa_c_individu(i19, ['Tiphaine'], ['TIPHAINE']).
ksa_c_individu(i20, [lemme(2)], [lemme(2)]).
ksa_c_individu(i21, ['Pâris'], ['PARIS']).          % homonymes à diacritiques : deux formes, une clé
ksa_c_individu(i22, ['Paris'], ['PARIS']).
ksa_c_individu(i23, ['Gaudric'], ['GAUDRIC']).
ksa_c_individu(i24, ['Gaudric'], ['GAUDRIC']).
ksa_c_individu(i25, ['Evrard'], ['EVRARD']).
ksa_c_individu(i26, ['Evrard'], ['EVRARD']).
ksa_c_individu(i27, ['Ysoline'], ['YSOLINE']).
ksa_c_individu(i28, ['Ysoline'], ['YSOLINE']).
ksa_c_individu(i29, ['Valdemar'], ['VALDEMAR']).
ksa_c_individu(i30, ['Wulfran'], ['WULFRAN']).

% Les 4 groupes d'homonymes (clés partagées) : PARIS, GAUDRIC, EVRARD, YSOLINE.
ksa_c_homonymes('PARIS', [i21, i22]).
ksa_c_homonymes('GAUDRIC', [i23, i24]).
ksa_c_homonymes('EVRARD', [i25, i26]).
ksa_c_homonymes('YSOLINE', [i27, i28]).

% ksa_c_alias(U, V, Statut, Declare) : 12 relations d'alias. attestee : jugement d'essai recevable ; proposee ; contestee :
% attestation et rejet d'essai (deux jugements qui se contredisent). Declare : le conflit F-2 voulu par construction.
ksa_c_alias(i10, i11, attestee, aucun).
ksa_c_alias(i11, i12, attestee, aucun).                 % chaîne de longueur 2 : i10 - i11 - i12
ksa_c_alias(i13, i14, attestee, aucun).
ksa_c_alias(i15, i16, attestee, aucun).
ksa_c_alias(i16, i17, attestee, aucun).
ksa_c_alias(i17, i18, attestee, aucun).                 % chaîne de longueur 3 : i15 - i16 - i17 - i18
ksa_c_alias(i19, i20, attestee, aucun).
ksa_c_alias(i29, i30, attestee, aucun).
ksa_c_alias(i03, i04, proposee, conflit(direct)).       % contre distincts attesté (i03, i04)
ksa_c_alias(i05, i06, proposee, conflit(direct)).       % contre distincts attesté (i05, i06)
ksa_c_alias(i07, i08, contestee, conflit(chemin)).      % contre distincts attesté (i07, i08) ; i08 est aussi sur l'alias non certain suivant
ksa_c_alias(i08, i09, contestee, aucun).

% ksa_c_distincts(U, V, Statut, Source) : 8 distinctions
ksa_c_distincts(i03, i04, attestee, bible).
ksa_c_distincts(i05, i06, attestee, bible).
ksa_c_distincts(i07, i08, attestee, bible).
ksa_c_distincts(i21, i22, attestee, bible).
ksa_c_distincts(i23, i24, attestee, bible).
ksa_c_distincts(i25, i26, attestee, bible).
ksa_c_distincts(i01, i02, proposee, bible).
ksa_c_distincts(i27, i28, proposee, bible).

% ADJUDICATION DE L'ORCHESTRATEUR DU 17/12 (lot A6 bis) : la couche C se scinde en deux configurations.
%   (a) la configuration principale `synthetique_a` (et `synthetique_a_attestees`) : 17 clôtures déclarées, toutes conformes à INV-X2 ; elle se construit avec le code 0 et se charge ;
%   (b) la configuration négative `synthetique_a_inv_x2` (mode complet) : les 17 mêmes et les 2 non conformes ci-dessous (ksa_c_cloture_inv_x2/5) ; attendus : ksa_c_attendu_inv_x2/3.
%   Motif : SPECIFICATION_K.md (INV-X2) : une liste déclarée différente de l'inventaire compilé n'est pas compilée et la violation est rapportée ; cette violation est PRIMAIRE
%   (valider.pl ; test x2_une_liste_declaree_differente) ; « un K qui a une violation primaire n'est pas chargeable » (§ 6.3, précision du 29/11). L'attendu antérieur de ce fichier
%   (construction code 0, K chargeable, 2 clôtures non conformes comptées) contredisait ce contrat ; il est conservé en trace (ksa_c_attendu_ancien/4), jamais ajusté sur une sortie.
% ksa_c_cloture(Langue, Cle, Individus, Declaration, Conformite) : les clôtures déclarées de la configuration principale (17, toutes conformes)
%   Declaration : relation | postulat(P) | relation_et_postulat(P) | relation_proposee ; Conformite : conforme (les non conformes à INV-X2 : ksa_c_cloture_inv_x2/5)
% 6 attestées
ksa_c_cloture(fr, 'ALDOVRAND', [i01],        relation, conforme).
ksa_c_cloture(en, 'BERENGUER', [i02],        relation, conforme).
ksa_c_cloture(fr, 'DAGOBERT',  [i04],        relation, conforme).
ksa_c_cloture(en, 'FAUSTINE',  [i06],        relation, conforme).
ksa_c_cloture(fr, 'YSOLINE',   [i27, i28],   relation, conforme).
ksa_c_cloture(en, 'GAUDRIC',   [i23, i24],   relation, conforme).
% 6 postulées
ksa_c_cloture(fr, 'HILDEGARDE', [i08],       postulat(p_c_hildegarde), conforme).
ksa_c_cloture(en, 'IVON',       [i09],       postulat(p_c_ivon), conforme).
ksa_c_cloture(fr, 'PARIS',      [i21, i22],  postulat(p_c_paris), conforme).
ksa_c_cloture(en, 'EVRARD',     [i25, i26],  postulat(p_c_evrard), conforme).
ksa_c_cloture(fr, 'JOVIN',      [i10],       postulat(p_c_jovin), conforme).
ksa_c_cloture(en, 'KERLAN',     [i11],       postulat(p_c_kerlan), conforme).
% 2 par les deux (relation attestée ET postulat cité par le K nommé : l'attestation l'emporte, NOYAU_0_4 § 1.2 de la spécification de campagne, AFF-4)
ksa_c_cloture(fr, 'LANDRY',     [i12],       relation_et_postulat(p_c_landry), conforme).
ksa_c_cloture(en, 'MAELYS',     [i13],       relation_et_postulat(p_c_maelys), conforme).
% 3 proposées (relation seulement proposée : fondement hypothese, visible en complet seulement)
ksa_c_cloture(fr, 'NOLWENN',    [i14],       relation_proposee, conforme).
ksa_c_cloture(en, 'OZANNE',     [i15],       relation_proposee, conforme).
ksa_c_cloture(fr, 'PERRINE',    [i16],       relation_proposee, conforme).
% 2 non conformes à INV-X2 (liste différente de Dom(L, Cle) compilé) : CONFIGURATION NÉGATIVE `synthetique_a_inv_x2` seulement (adjudication du 17/12) ; relations r_clo_fr_gaudric, r_clo_en_solenn
ksa_c_cloture_inv_x2(fr, 'GAUDRIC',    [i23],       relation, non_conforme).    % Dom(fr, GAUDRIC) = {i23, i24}
ksa_c_cloture_inv_x2(en, 'SOLENN',     [i18, i19],  relation, non_conforme).    % Dom(en, SOLENN) = {i18}

ksa_c_cle(Id, Cle) :- ksa_c_individu(Id, _, Cles), member(C, Cles), ( C = lemme(N) -> ksa_c_lemme_choisi(N, _, Cle) ; Cle = C ).

% --- La vue attendue de la couche C : le sous-ensemble constructible (relations attestées seulement : G-1) -----------------------
% ksa_c_vue(Mode, Fait, Classe) ; Classe : attestee | postulat(P) | hypothese(connaissance_non_attestee) | hypothese(connaissance_contestee)
ksa_c_vue(Mode, Fait, Classe) :- member(Mode, [complet, attestees_seules]), ksa_c_vue_(Mode, Fait, Classe).
% adjudication du 17/12 : la vue de la configuration négative (mode complet) égale celle de `complet` : les deux clôtures non conformes (ksa_c_cloture_inv_x2/5) n'y sont jamais compilées (INV-X2),
% elles ne figuraient pas non plus dans la vue d'avant l'adjudication (conforme seulement) ; le contrôle croisé I/C de la configuration principale n'est donc pas modifié.
ksa_c_vue(inv_x2, Fait, Classe) :- ksa_c_vue_(complet, Fait, Classe).
ksa_c_vue_(_, designe(L, Cle, Id), attestee) :- ksa_c_langue(L), ksa_c_cle(Id, Cle).
ksa_c_vue_(_, alias(U, V), attestee) :- ksa_c_alias(U, V, attestee, _).
ksa_c_vue_(_, distincts(U, V), attestee) :- ksa_c_distincts(U, V, attestee, _).
% Q-A1 (a), 19/12 (SPEC_QA1.md, Q1-1) : en `complet`, les relations d'individus proposées ou contestées (non rejetées) sont compilées avec un fondement d'hypothèse ;
% en `attestees_seules` (Q1-2) elles sont invisibles. (ANCIEN ATTENDU, KSA-2, G-1 : aucune de ces quatre lignes ; aucun alias ni distinction non attesté n'était compilé.)
ksa_c_vue_(complet, alias(U, V), hypothese(connaissance_non_attestee)) :- ksa_c_alias(U, V, proposee, _).
ksa_c_vue_(complet, alias(U, V), hypothese(connaissance_contestee)) :- ksa_c_alias(U, V, contestee, _).
ksa_c_vue_(complet, distincts(U, V), hypothese(connaissance_non_attestee)) :- ksa_c_distincts(U, V, proposee, _).
ksa_c_vue_(_, exhaustif(designe(L, Cle)), attestee) :- ksa_c_cloture(L, Cle, _, relation, conforme).
ksa_c_vue_(_, exhaustif(designe(L, Cle)), attestee) :- ksa_c_cloture(L, Cle, _, relation_et_postulat(_), conforme).
ksa_c_vue_(_, exhaustif(designe(L, Cle)), postulat(P)) :- ksa_c_cloture(L, Cle, _, postulat(P), conforme).
ksa_c_vue_(complet, exhaustif(designe(L, Cle)), hypothese(connaissance_non_attestee)) :- ksa_c_cloture(L, Cle, _, relation_proposee, conforme).

% --- Les attendus : ksa_c_attendu(Compteur, Mode, Valeur, Regles) ------------------------------------------------------------------
% les comptes de compilation (noms de compteurs de la spécification § 3.2)
ksa_c_attendu(compiler_designe, complet, 60, [c_1_2_individu]).                  % 30 noms x 2 langues (fr, en)
ksa_c_attendu(compiler_designe, attestees_seules, 60, [c_1_2_individu, c_3_designe_toujours_attestee]).
% Q-A1 (a), 19/12 (SPEC_QA1.md, Q1-1, Q1-2, Q1-5) : `compiler_alias` et `compiler_distincts` comptent TOUS les faits émis. Complet : 8 attestés + 2 proposés + 2 contestés = 12 alias ;
% 6 attestées + 2 proposées = 8 distinctions (aucune relation rejetée dans la configuration principale). Attestees_seules : seuls les attestés non contestés (8 et 6).
ksa_c_attendu(compiler_alias, complet, 12, [q1_1, q1_5]).
ksa_c_attendu(compiler_alias, attestees_seules, 8, [q1_2, q1_5]).
ksa_c_attendu(compiler_distincts, complet, 8, [q1_1, q1_5]).
ksa_c_attendu(compiler_distincts, attestees_seules, 6, [q1_2, q1_5]).
% nouveaux compteurs (Q1-5) : les faits compilés de fondement `hypothese` ; 2 proposés + 2 contestés = 4 alias, 2 distinctions proposées ; 0 en attestees_seules.
ksa_c_attendu(compiler_alias_non_certains, complet, 4, [q1_5]).
ksa_c_attendu(compiler_alias_non_certains, attestees_seules, 0, [q1_5]).
ksa_c_attendu(compiler_distincts_non_certains, complet, 2, [q1_5]).
ksa_c_attendu(compiler_distincts_non_certains, attestees_seules, 0, [q1_5]).
% sens inchangé (Q1-5) : les relations non attestées rencontrées (2 alias proposés + 2 contestés + 2 distinctions proposées), compilées ou non
ksa_c_attendu(compiler_relations_d_individus_non_attestees, complet, 6, [q1_5]).
ksa_c_attendu(compiler_relations_d_individus_non_attestees, attestees_seules, 6, [q1_5]).
% compiler_exhaustifs_designation : DÉDUIT après G-8 (lot A6 bis), non plus « non déductible ». Règle : SPEC_CAMPAGNE_A.md § 1.2 (lignes `rd` et `rp` du tableau) : chaque déclaration conforme compile
%   un fait exhaustif_designe_k(L, Cle, Source) PAR SOURCE (relation(Rel) pour un rd, postulat(P, Rel) pour un rp) ; et AFF-4 : « le manifeste compte les deux sources » d'une clôture par relation ET postulat.
%   Le compteur compte donc les faits compilés, un par source, et non les couples (L, Cle). Complet : 11 rd conformes (6 attestées + 2 par les deux + 3 proposées) + 8 rp (6 postulées + 2 par les deux) = 19.
%   Attestees_seules : les 3 rd proposées sont des hypothèses, invisibles hors `complet` (§ 1.2, dernière colonne) : 19 - 3 = 16.
ksa_c_attendu(compiler_exhaustifs_designation, complet, 19, [c_1_2_exhaustif, aff4_deux_sources]).
ksa_c_attendu(compiler_exhaustifs_designation, attestees_seules, 16, [c_1_2_exhaustif, aff4_deux_sources, c_1_2_exhaustif_proposee_invisible]).
ksa_c_attendu(compiler_exhaustivites_designation_non_conformes, complet, 0, [inv_x2, adjudication_17_12]).      % adjudication du 17/12 : 0 dans la configuration principale
ksa_c_attendu(compiler_exhaustivites_designation_non_conformes, attestees_seules, 0, [inv_x2, adjudication_17_12]).
ksa_c_attendu(cle_ambigue_k, complet, 6, [c_1_2_cle_ambigue]).                    % 4 clés d'homonymes + 2 clés lemmes (rapport seulement)
ksa_c_attendu(cle_ambigue_k, attestees_seules, 6, [c_1_2_cle_ambigue]).
% Q-A1 (a), 19/12 : les conflits F-2 (alias non certain compilé entre deux individus reliés par une distinction attestée compilée) sont ceux que la configuration DÉCLARE
% (conflit_declare, ksa_c_alias/4 conflit(_)) : 3 en `complet` (2 directs, 1 sur chemin), puisque leurs deux côtés sont compilés (Q1-1, admis : Q1-4) ; 0 en `attestees_seules`,
% où l'alias non certain est invisible (Q1-2). Ce n'est plus un zéro structurel.
ksa_c_attendu(conflits_f2_compiles, complet, 3, [q1_1, q1_4, spec_3_2]).
ksa_c_attendu(conflits_f2_compiles, attestees_seules, 0, [q1_2, spec_3_2]).
ksa_c_attendu(conflits_f2_declares, par_construction, 3, [spec_3_2]).             % 2 directs + 1 sur chemin, déclarés dans ce fichier

% TRACE (KSA-1, version antérieure à l'adjudication du 17/12, conservée) : ksa_c_attendu_ancien(Compteur, Mode, Valeur, Motif)
ksa_c_attendu_ancien(construction_code, complet, 0, 'K chargeable avec 2 clotures non conformes comptees : contredit SPECIFICATION_K (INV-X2 primaire ; K a violation primaire non chargeable)').
ksa_c_attendu_ancien(compiler_exhaustivites_designation_non_conformes, complet, 2, 'configuration principale : devient 0 ; le 2 passe a la configuration negative synthetique_a_inv_x2').
ksa_c_attendu_ancien(compiler_exhaustivites_designation_non_conformes, attestees_seules, 2, 'idem').
ksa_c_attendu_ancien(compiler_exhaustifs_designation, complet, 17, 'lecture « couples (L, Cle) » de A1 ; non deductible par A1 ; remplace par 19 (un fait par source, AFF-4)').
ksa_c_attendu_ancien(compiler_exhaustifs_designation, attestees_seules, 14, 'idem ; remplace par 16').

% TRACE (KSA-2, version antérieure à Q-A1 (a) du 19/12, conservée) : les attendus écrits sous G-1 (le constructeur ne compilait aucun alias ni aucune distinction non attesté).
ksa_c_attendu_ancien(compiler_alias, complet, 8, 'REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : 8 (G-1 : seuls les alias attestés) ; devient 12 en complet (+2 proposés, +2 contestés)').
ksa_c_attendu_ancien(compiler_alias, attestees_seules, 8, 'inchangé en KSA-3 (Q1-2) ; gardé pour la trace complète du compteur').
ksa_c_attendu_ancien(compiler_distincts, complet, 6, 'REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : 6 (G-1 : seules les distinctions attestées) ; devient 8 en complet (+2 proposées)').
ksa_c_attendu_ancien(compiler_distincts, attestees_seules, 6, 'inchangé en KSA-3 (Q1-2) ; gardé pour la trace complète du compteur').
ksa_c_attendu_ancien(conflits_f2_compiles, complet, 0, 'REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : 0, zéro structurel (G-1, G-7 : aucun alias non certain compilé) ; devient 3, les conflits déclarés (Q1-1, Q1-4)').
ksa_c_attendu_ancien(conflits_f2_compiles, attestees_seules, 0, 'inchangé en KSA-3 (Q1-2), mais ce n est plus un zéro structurel : l alias non certain est invisible dans ce mode').
ksa_c_vue_ancien(complet, 'REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : la vue ne contenait que les alias et distinctions attestés (aucun fait d individu en hypothèse) ; elle contient aussi alias proposés (hypothese(connaissance_non_attestee)), alias contestés (hypothese(connaissance_contestee)) et distinctions proposées (hypothese(connaissance_non_attestee))').
ksa_c_vue_ancien(attestees_seules, 'inchangée en KSA-3 (Q1-2)').
ksa_c_vue_ancien(inv_x2, 'REQUALIFIÉ (Q-A1 (a), 19/12) : la vue de la configuration négative égale celle de complet ; même requalification').

% LA CONFIGURATION NÉGATIVE `synthetique_a_inv_x2` (adjudication du 17/12) : ksa_c_attendu_inv_x2(Objet, Valeur, Regles)
%   Elle se construit avec le code 1 ; son K n'est pas chargeable ; les deux clôtures non conformes y sont rapportées comme violations PRIMAIRES et n'y sont pas compilées.
ksa_c_attendu_inv_x2(construction_code, 1, [spec_k_6_3, inv_x2, adjudication_17_12]).
ksa_c_attendu_inv_x2(violations_primaires_inv_x2, [fr-'GAUDRIC'-[i23]-[i23, i24], en-'SOLENN'-[i18, i19]-[i18]], [inv_x2, spec_k_6_3]).    % Langue-Cle-Declares-Compiles ; exactement ces deux, aucune autre primaire
ksa_c_attendu_inv_x2(compiler_exhaustivites_designation_non_conformes, 2, [inv_x2]).
ksa_c_attendu_inv_x2(sans_exhaustif_designe_k, [fr-'GAUDRIC', en-'SOLENN'], [inv_x2]).                          % aucun fait pour ces deux clés ; en GAUDRIC (conforme) reste compilé
ksa_c_attendu_inv_x2(chargeur, k_non_chargeable(primaires(2)), [spec_k_6_3, adjudication_17_12]).               % error(k_lecture('INV-C3', violations, k_non_chargeable(primaires(2), derivees(0))), _)

% les fondements des clôtures (AFF-4) : ksa_c_fondement_attendu(Langue, Cle, FondementComplet, FondementAttesteesSeules)
%   attestee : attestee(prov_k(…, Jugements)) ; postulat(P) : postulat(P, prov_k([rel(Rel)], [])) ; hypothese : hypothese(connaissance_non_attestee, …,
%   conditions(L, Perimetre)) ; invisible : aucun fait ; non_compilee : INV-X2
ksa_c_fondement_attendu(L, Cle, F, Fa) :- ksa_c_cloture(L, Cle, _, D, C), ksa_c_fondement_(C, D, F, Fa).
ksa_c_fondement_inv_x2(L, Cle, non_compilee) :- ksa_c_cloture_inv_x2(L, Cle, _, _, non_conforme).    % INV-X2 : aucun fait compilé (configuration négative)
ksa_c_fondement_(conforme, relation, attestee, attestee).
ksa_c_fondement_(conforme, relation_et_postulat(_), attestee, attestee).      % AFF-4 : la relation attestée l'emporte
ksa_c_fondement_(conforme, postulat(P), postulat(P), postulat(P)).            % jamais attestee/1 (MC1)
ksa_c_fondement_(conforme, relation_proposee, hypothese(connaissance_non_attestee), invisible).

% usage et exploitabilité (AFF-5) : tout K de la campagne dont un jugement vient d'un relecteur d'essai
ksa_c_attendu(manifeste_usage, complet, usage(tests), [aff5]).
ksa_c_attendu(manifeste_usage, attestees_seules, usage(tests), [aff5]).
ksa_c_attendu(exploitable_de_tout_code, par_construction, exploitable(false, 'K d essai'), [aff5]).

% le contrôle croisé I/C : la vue de la couche C égale la vue de la couche I restreinte au sous-ensemble constructible (§ 3.2)
%   attendu : pour chaque mode, l'ensemble {Fait-Classe} lu dans le k.pl compilé égale {Fait-Classe : ksa_c_vue(Mode, Fait, Classe)} ;
%   la couche I équivalente se déduit de ksa_c_vue/3 ; en `complet` y figurent aussi les alias et distinctions proposés ou contestés, en hypothèse (Q-A1 (a), 19/12 : Q1-1) ; les désignations non attestées n'y figurent toujours pas (G-3, Q1-6)
ksa_c_attendu(vue_croisee_i_c, par_construction, egalite_sur(ksa_c_vue), [spec_3_2]).

% les règles citées par la couche C
ksa_regle(c_1_2_individu,  'SPEC_CAMPAGNE_A.md', '§ 1.2 : un designe_k par nom et par langue de protocole:langues/1, toujours attestee(prov_k([individu(Id)], []))').
ksa_regle(c_3_designe_toujours_attestee, 'SPEC_CAMPAGNE_A.md', '§ 1.4, G-3 : designe_k est toujours attestee, donc identique dans les deux modes').
ksa_regle(c_1_2_alias,     'SPEC_CAMPAGNE_A.md', '§ 1.2 : alias_k si et seulement si la relation est attestee, non contestee, sur jugements recevables. REQUALIFIÉ (Q-A1 (a), 19/12) : en attestees_seules seulement ; en complet voir q1_1').
ksa_regle(c_1_2_distinction,'SPEC_CAMPAGNE_A.md', '§ 1.2 : distincts_k et distinction_individus_k, memes conditions. REQUALIFIÉ (Q-A1 (a), 19/12) : en attestees_seules seulement ; en complet voir q1_1').
ksa_regle(g1,              'SPEC_CAMPAGNE_A.md', '§ 1.4, G-1 : le constructeur ne compile aucun alias ni aucune distinction non attestes ; ils sont comptes (Q-A1 (c) : constructeur inchange). REQUALIFIÉ (Q-A1 (a), 19/12) : regle de KSA-2, remplacee par q1_1 a q1_5 ; gardee en trace').
ksa_regle(g7,              'SPEC_CAMPAGNE_A.md', '§ 1.4, G-7 : zero structurel de la mesure F-2 sur la couche C. REQUALIFIÉ (Q-A1 (a), 19/12) : remplace par q1_1 et q1_4 (les conflits declares sont compiles en complet) ; gardee en trace').
ksa_regle(q1_1,            'SPEC_QA1.md', 'Q1-1 : en complet, les relations d individus proposees ou contestees (non rejetees) sont compilees (alias_k, distincts_k, distinction_individus_k) avec le fondement hypothese(connaissance_non_attestee | connaissance_contestee, prov_k, conditions(toutes, Perimetre))').
ksa_regle(q1_2,            'SPEC_QA1.md', 'Q1-2 : en attestees_seules, rien ne change : seules les relations attestees et non contestees sont emises').
ksa_regle(q1_4,            'SPEC_QA1.md', 'Q1-4 : un alias non certain entre deux individus certainement distincts est admis (conflit F-2 dans K, neutralise par le noyau) ; INV-K5 ne porte que sur les alias certains').
ksa_regle(q1_5,            'SPEC_QA1.md', 'Q1-5 : compiler_alias et compiler_distincts comptent tous les faits emis ; compiler_alias_non_certains et compiler_distincts_non_certains comptent ceux de fondement hypothese (0 en attestees_seules) ; compiler_relations_d_individus_non_attestees garde son sens').
ksa_regle(c_1_2_exhaustif, 'SPEC_CAMPAGNE_A.md', '§ 1.2 : exhaustif_designe_k si la liste egale Dom(L, Cle) compile, non vide (INV-X2) ; relation(Rel) ou postulat(P, Rel)').
ksa_regle(aff4,            'SPEC_CAMPAGNE_A.md', '§ 2.1, AFF-4 : une cloture postulee seule a postulat/2 jamais attestee/1 ; relation et postulat : attestee/1').
ksa_regle(aff4_deux_sources, 'SPEC_CAMPAGNE_A.md', '§ 1.2 (lignes rd et rp) et § 2.1, AFF-4 : un fait exhaustif_designe_k par source ; le manifeste compte les deux sources d une cloture par relation et postulat').
ksa_regle(c_1_2_exhaustif_proposee_invisible, 'SPEC_CAMPAGNE_A.md', '§ 1.2 (ligne rd) : hypothese(...) si proposee ou contestee, visible en complet seulement').
ksa_regle(spec_k_6_3,      'docs/SPECIFICATION_K.md', '§ 6.3, precision du 29/11 : un K qui a une violation primaire n est pas chargeable ; INV-X2 : liste declaree differente = violation primaire, fait non compile').
ksa_regle(adjudication_17_12, 'SPEC_CAMPAGNE_A.md', 'adjudication de l orchestrateur du 17/12 (lot A6 bis) : la couche C se scinde en configuration principale (0 non conforme) et configuration negative synthetique_a_inv_x2').
ksa_regle(inv_x2,          'docs/NOYAU_0_4.md', '§ 1.3, INV-X2 : la liste declaree egale l inventaire compile ; sinon le fait n est pas compile (violation rapportee)').
ksa_regle(c_1_2_cle_ambigue,'SPEC_CAMPAGNE_A.md', '§ 1.2 : cle_ambigue_k(Cle, Individus, Causes) : plusieurs individus, ou cle aussi lemme d une ressource ; rapport seulement').
ksa_regle(aff5,            'SPEC_CAMPAGNE_A.md', '§ 2.1, AFF-5 ; § 1.2 : source d essai personne(fixture_...) => usage(tests), aucun code exploitable (K d essai)').
ksa_regle(spec_3_2,        'SPEC_CAMPAGNE_A.md', '§ 3.2 : composition et attendus de la couche C').

% Les attendus non déductibles du contrat sans ambiguïté (aucun attendu n'est écrit, ou l'attendu est limité à ce que le contrat fixe)
ksa_non_deductible(cf26_01, 'les hypotheses exactes de la preuve rendue pour ce_incompletude (et cf26_04, cf26_05, f9_02) ne sont pas fixees par le contrat : attendu limite au statut, a la non-vacuite des hypotheses, aux postulats et au compte d incompletudes').
% RÉSOLUS le 17/12 (lot A6 bis, après le correctif G-8 du constructeur) : c_manifeste et c_compteur_exhaustifs se déduisent du contrat (§ 1.2 lignes rd et rp, AFF-4 « le manifeste compte les deux sources ») :
%   le champ est compiler_exhaustifs_designation, qui compte un fait par source ; attendus 19 (complet) et 16 (attestees_seules) : voir ksa_c_attendu/4. Anciennes lectures : ksa_c_attendu_ancien/4.
%   Reste non déductible : AUCUN champ du manifeste autre que ce compteur n'est fixé par le contrat.
