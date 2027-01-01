/*  Tests de la tranche 2 de NOYAU 0.4 (individus et noms propres), côté moteur de référence et vérificateur
    (docs/NOYAU_0_4.md, § 6, § 5 V1 à V7, § 4, § 2 INC-5 et INC-6, § 8 « Tranche 2 »).

    Le moteur optimisé et ses tests (test_tranche2.pl, test_tranche2_spec.pl) ne sont pas lus ici. Les K sont de petits modules
    synthétiques construits dans ce fichier, qui fournissent les primitives du § 6 : K:designe(L, Cle, I), K:alias(I1, I2),
    K:distincts(I1, I2, Source), K:exhaustif(designe(L, Cle)), chacune avec son K:fondement. Les attendus sont écrits à la main
    d'après le § 6 ; aucun n'est tiré d'une sortie du moteur. Les cas t2_01 à t2_08 et les mutations m17 à m20 sont ceux de
    tests/plunit/donnees_noyau04/cas_0_4.pl.

    Les lectures retenues pour ce que le § 6 laisse ouvert sont écrites dans satisfaction_reference.pl et verificateur.pl ; les tests
    de ce fichier les fixent (elles sont marquées « lecture » ci-dessous).  */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('donnees_noyau04/verif_harnais', [graphe_du_cas/3]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% =====================================================================================================================
% L'outillage : un K synthétique de tranche 2
% =====================================================================================================================

% k_t2(+Nom, +Faits, -Module) : Faits = att(F) | prop(F) | cont(F) | post(Id, F), F = designe(L,Cle,I) | alias(I1,I2) |
% distincts(I1,I2,Src) | exhaustif(designe(L,Cle)) ; le fondement est celui du harnais de cas_0_4.pl (L est la langue du fait, ou `toutes`)
k_t2(Nom, Faits, Mod) :-
    atomic_list_concat([k_t2, Nom], '_', Mod),
    forall(member(P/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2,
                        alias/2, distincts/3, designe/3, retenu/3, lexique_partiel/1]),
           ( functor(H, P, A), dynamic(Mod:P/A), retractall(Mod:H) )),
    forall(member(X, Faits), ( fond_de(X, Fait, Fd), assertz(Mod:fondement(Fait, Fd)), visible(Mod, Fait) )),
    assertz(Mod:perimetre(essai)), assertz(Mod:version(essai_0_4(Nom, complet))),
    assertz((Mod:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))).
visible(M, designe(L, C, I)) :- assertz(M:designe(L, C, I)).
visible(M, alias(A, B)) :- assertz(M:alias(A, B)).
visible(M, distincts(A, B, S)) :- assertz(M:distincts(A, B, S)).
visible(M, exhaustif(I)) :- assertz(M:exhaustif(I)).
fond_de(att(F), F, attestee(prov(essai))).
fond_de(post(I, F), F, postulat(I, prov(essai))).
fond_de(prop(F), F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai))) :- langue_de(F, L).
fond_de(cont(F), F, hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai))) :- langue_de(F, L).
langue_de(designe(L, _, _), L) :- !.
langue_de(exhaustif(designe(L, _)), L) :- !.
langue_de(_, toutes).

% les K du fichier de cas (cas_0_4.pl), construits par le constructeur ci-dessus
faits_de_k(Nom, Fs) :- cas_0_4:k04(Nom, Fs), !.
faits_de_k(Nom, Fs) :-
    cas_0_4:k04_variante(Nom, Base, Retirer, Ajouter),
    faits_de_k(Base, Fs0), exclude({Retirer}/[X]>>memberchk(X, Retirer), Fs0, Fs1), append(Fs1, Ajouter, Fs).

cas2(Id, K, G, Q, LT, LQ, Attendu) :-
    cas_0_4:cas04(Id, 2, _, Kn, Mode, LT, LQ, Fs, Q, Attendu, _),
    faits_de_k(Kn, KFs0), t2v_visibles(Mode, KFs0, KFs), atomic_list_concat([Kn, Mode], '_', Nk),
    k_t2(Nk, KFs, K), graphe_du_cas(LT, Fs, G).

% les faits visibles selon le mode. En attestees_seules : seuls les faits certains ; INV-K4 étendu aux désignations (docs/NOYAU_0_4.md,
% § 6, arbitrage de la tranche 2, point E) : une clé (L, Cle) dont un designe(L, Cle, I) non certain est retiré garde ses designe
% certains et n'a aucun exhaustif(designe(L, Cle)) visible, même certain.
t2v_visibles(complet, Fs, Fs).
t2v_visibles(attestees_seules, Fs, Vis) :-
    findall(L-C, ( member(X, Fs), \+ t2v_certain(X), t2v_fait(X, designe(L, C, _)) ), A0), sort(A0, Amputees),
    include(t2v_garde(Amputees), Fs, Vis).
t2v_garde(Amputees, X) :- t2v_certain(X), \+ ( t2v_fait(X, exhaustif(designe(L, C))), memberchk(L-C, Amputees) ).
t2v_certain(att(_)). t2v_certain(post(_, _)).
t2v_fait(att(F), F). t2v_fait(prop(F), F). t2v_fait(cont(F), F). t2v_fait(post(_, F), F).

% =====================================================================================================================
% Les scénarios de tranche 2 (écrits à la main d'après le § 6)
% =====================================================================================================================

% les K : k(Nom, Faits)
k(jc,  [att(designe(en, 'JESUS', i_jesus)), att(exhaustif(designe(en, 'JESUS'))),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(jc_jesus_ouvert, [att(designe(en, 'JESUS', i_jesus)),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(jc_alias_propose, [att(designe(en, 'JESUS', i_jesus)), att(exhaustif(designe(en, 'JESUS'))),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), prop(alias(i_jesus, i_christ))]).
k(jc_david, [att(designe(en, 'JESUS', i_jesus)), att(exhaustif(designe(en, 'JESUS'))),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ)),
        att(designe(en, 'DAVID', i_david))]).
k(vide, []).
k(simon_pierre, [att(designe(fr, 'SIMON', i_simon)), att(exhaustif(designe(fr, 'SIMON'))), att(alias(i_simon, i_cephas)),
        prop(alias(i_peter, i_cephas)), att(designe(en, 'PETER', i_peter)), att(exhaustif(designe(en, 'PETER')))]).
k(deux_routes, [att(designe(fr, 'A', i_a)), att(exhaustif(designe(fr, 'A'))), att(designe(en, 'Z', i_z)), att(exhaustif(designe(en, 'Z'))),
        att(alias(i_a, i_b)), att(alias(i_b, i_z)), prop(alias(i_a, i_z))]).
k(designe_propose, [post(p_ex, exhaustif(designe(fr, 'JESUS'))), prop(designe(fr, 'JESUS', i_jesus)),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(exh_postulat, [post(p_ex, exhaustif(designe(fr, 'JESUS'))), att(designe(fr, 'JESUS', i_jesus)),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(exh_propose, [prop(exhaustif(designe(fr, 'JESUS'))), att(designe(fr, 'JESUS', i_jesus)),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(exh_conteste, [cont(exhaustif(designe(fr, 'JESUS'))), att(designe(fr, 'JESUS', i_jesus)),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(jesus_clos_fr, [att(designe(fr, 'JESUS', i_jesus)), att(exhaustif(designe(fr, 'JESUS')))]).
k(jesus_ouvert_fr, [att(designe(fr, 'JESUS', i_jesus))]).
k(pierre_ermite, [att(designe(fr, 'PIERRE', i_apotre)), att(designe(fr, 'PIERRE', i_ermite)),
        att(designe(en, 'PETER', i_apotre)), att(exhaustif(designe(en, 'PETER'))), prop(alias(i_ermite, i_apotre))]).
k(dg, [att(designe(en, 'DAVID', i_david)), att(exhaustif(designe(en, 'DAVID'))),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david, i_goliath, bible))]).
k(dg_alias_certain, [att(designe(en, 'DAVID', i_david)), att(exhaustif(designe(en, 'DAVID'))), att(alias(i_david, i_david_bis)),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david_bis, i_goliath, bible))]).
k(dg_alias_propose, [att(designe(en, 'DAVID', i_david)), att(exhaustif(designe(en, 'DAVID'))), prop(alias(i_david, i_david_bis)),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david_bis, i_goliath, bible))]).
k(dg_dawid, [att(designe(en, 'DAVID', i_david)), att(exhaustif(designe(en, 'DAVID'))),
       att(designe(en, 'DAWID', i_david)), att(exhaustif(designe(en, 'DAWID'))),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david, i_goliath, bible))]).
k(ac_clos_distincts_propose, [att(designe(en, 'ABEL', i_abel)), att(exhaustif(designe(en, 'ABEL'))),
       att(designe(en, 'CAIN', i_cain)), att(exhaustif(designe(en, 'CAIN'))), prop(distincts(i_abel, i_cain, bible))]).
% (c4473a2) variante de ac_clos_distincts_propose où les deux individus sont reliés par un alias seulement proposé : INC-5 (alias quelconques) ne
% s'applique pas, la distinction reste seulement possible (distincts proposé), `meme` reste testé
k(ac_clos_distincts_propose_alias_propose, [att(designe(en, 'ABEL', i_abel)), att(exhaustif(designe(en, 'ABEL'))),
       att(designe(en, 'CAIN', i_cain)), att(exhaustif(designe(en, 'CAIN'))), prop(distincts(i_abel, i_cain, bible)), prop(alias(i_abel, i_cain))]).
% V3 : une même clé Kq doit tenir le lien, Cibles, les hypothèses et les négations. A, P et Q ouverts ; P et A sur i_a, Q sur i_b, alias i_a-i_b proposé
k(v3_mix, [att(designe(en, 'A', i_a)), att(designe(en, 'P', i_a)), att(designe(en, 'Q', i_b)), prop(alias(i_a, i_b))]).
k(v3_neg, [att(designe(en, 'A', i_a)), att(designe(en, 'P', i_a)), att(exhaustif(designe(en, 'P'))), att(designe(en, 'Q', i_b)), prop(alias(i_a, i_b))]).
k(ac_clos_distincts_atteste, [att(designe(en, 'ABEL', i_abel)), att(exhaustif(designe(en, 'ABEL'))),
       att(designe(en, 'CAIN', i_cain)), att(exhaustif(designe(en, 'CAIN'))), att(distincts(i_abel, i_cain, bible))]).
k(ac_ouvert, [att(designe(en, 'ABEL', i_abel)), att(designe(en, 'CAIN', i_cain)), att(distincts(i_abel, i_cain, bible))]).
% les clés ABELX et CAINX n'égalent aucun nom du texte : pas de lien par la clé
k(ac_ouvert_x, [att(designe(en, 'ABEL', i_abel)), att(designe(en, 'CAIN', i_cain)),
       att(designe(en, 'ABELX', i_abel)), att(designe(en, 'CAINX', i_cain))]).
k(ac_ouvert_x_alias, [att(designe(en, 'ABEL', i_abel)), att(designe(en, 'CAIN', i_cain)),
       att(designe(en, 'ABELX', i_abel)), att(designe(en, 'CAINX', i_cain)), att(alias(i_abel, i_cain))]).
k(ac_clos_aucune_distinction, [att(designe(en, 'ABEL', i_abel)), att(exhaustif(designe(en, 'ABEL'))),
       att(designe(en, 'CAIN', i_cain)), att(exhaustif(designe(en, 'CAIN')))]).
k(pierre_sans_ermite_x, [att(designe(fr, 'PIERRE', i_apotre)), att(designe(fr, 'PIERRE', i_ermite)),
        att(designe(en, 'PETER', i_apotre)), att(exhaustif(designe(en, 'PETER'))), att(alias(i_apotre, i_x))]).
k(arrivee_proposee, [att(designe(fr, 'JESUS', i_jesus)), att(exhaustif(designe(fr, 'JESUS'))), prop(designe(en, 'CHRIST', i_christ)),
        post(p_ex, exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ))]).
k(arrivee_deux_cles_une_certaine, [att(designe(fr, 'JESUS', i_jesus)), att(exhaustif(designe(fr, 'JESUS'))),
        prop(designe(en, 'CHRIST', i_christ)), att(designe(en, 'MESSIAH', i_christ)), att(alias(i_jesus, i_christ))]).
k(arrivee_deux_cles_proposees, [att(designe(fr, 'JESUS', i_jesus)), att(exhaustif(designe(fr, 'JESUS'))),
        prop(designe(en, 'CHRIST', i_christ)), prop(designe(en, 'MESSIAH', i_christ)), att(alias(i_jesus, i_christ))]).
k(dg_deux_david, [att(designe(en, 'DAVID', i_david1)), att(designe(en, 'DAVID', i_david2)), att(exhaustif(designe(en, 'DAVID'))),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david1, i_goliath, bible))]).
k(david_dawid, [att(designe(en, 'DAVID', i_david)), att(designe(en, 'DAWID', i_david))]).
k(dg_dawid_clos, [att(designe(en, 'DAVID', i_david)), att(exhaustif(designe(en, 'DAVID'))),
       att(designe(en, 'DAWID', i_david)), att(exhaustif(designe(en, 'DAWID'))),
       att(designe(en, 'GOLIATH', i_goliath)), att(exhaustif(designe(en, 'GOLIATH'))), att(distincts(i_david, i_goliath, bible))]).
% arbitrage de la tranche 2 : K de Jésus, Christ et Barabbas, en anglais, désignations closes
k(jcb, [att(designe(en, 'JESUS', i_jesus)), att(exhaustif(designe(en, 'JESUS'))),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), att(alias(i_jesus, i_christ)),
        att(designe(en, 'BARABBAS', i_barabbas)), att(exhaustif(designe(en, 'BARABBAS')))]).
k(jcb_alias_propose, [att(designe(en, 'JESUS', i_jesus)), att(exhaustif(designe(en, 'JESUS'))),
        att(designe(en, 'CHRIST', i_christ)), att(exhaustif(designe(en, 'CHRIST'))), prop(alias(i_jesus, i_christ)),
        att(designe(en, 'BARABBAS', i_barabbas)), att(exhaustif(designe(en, 'BARABBAS')))]).
k(pierre_paul, [att(designe(en, 'PIERRE', i_pierre)), att(exhaustif(designe(en, 'PIERRE'))),
        att(designe(en, 'PAUL', i_paul)), att(exhaustif(designe(en, 'PAUL')))]).
% Jésus et Christ non clos, alias attesté (INC-5 : candidats reliés)
k(jc_ouvert_alias, [att(designe(en, 'JESUS', i_j)), att(designe(en, 'CHRIST', i_c)), att(alias(i_j, i_c))]).
% INC-6 par intersection : A suppose {i1, i2} puis {i2}, B suppose {i3} (ou {i2}, ou {i1})
k(inc6_inter, [att(designe(en, 'P', i1)), att(designe(en, 'P', i2)), att(designe(en, 'Q', i2)), att(designe(en, 'S', i3))]).
k(inc6_inter_i2, [att(designe(en, 'P', i1)), att(designe(en, 'P', i2)), att(designe(en, 'Q', i2)), att(designe(en, 'S', i2))]).
k(inc6_inter_i1, [att(designe(en, 'P', i1)), att(designe(en, 'P', i2)), att(designe(en, 'Q', i2)), att(designe(en, 'S', i1))]).
k(trois_un, [att(designe(fr, 'TROIS', i3)), att(exhaustif(designe(fr, 'TROIS'))), att(designe(en, 'UN', i3)), post(p_exh, exhaustif(designe(en, 'UN')))]).
k(simon, [att(designe(fr, 'PIERRE', i_ap)), att(designe(fr, 'PIERRE', i_er)), att(exhaustif(designe(fr, 'PIERRE'))),
          att(designe(fr, 'SIMON', i_ap)), att(exhaustif(designe(fr, 'SIMON'))),
          att(designe(fr, 'ERMITE', i_er)), att(exhaustif(designe(fr, 'ERMITE'))),
          att(designe(fr, 'B', i_b)), att(exhaustif(designe(fr, 'B')))]).
k(saul_ouvert, [att(designe(en, 'DAVID', i_d)), att(exhaustif(designe(en, 'DAVID'))), att(designe(en, 'GOLIATH', i_g)), att(exhaustif(designe(en, 'GOLIATH'))),
                att(distincts(i_d, i_g, bible)), att(designe(en, 'SAUL', i_s))]).
k(saul_clos, [att(designe(en, 'SAUL', i_s)), att(exhaustif(designe(en, 'SAUL')))]).
k(saul_clos_deux, [att(designe(en, 'SAUL', i_s)), att(designe(en, 'SAUL', i_t)), att(exhaustif(designe(en, 'SAUL')))]).
k(u_w_clos, [att(designe(en, 'A', i_u)), att(exhaustif(designe(en, 'A'))), att(designe(en, 'C', i_w)), att(exhaustif(designe(en, 'C')))]).
k(u_w_clos_alias, [att(designe(en, 'A', i_u)), att(exhaustif(designe(en, 'A'))), att(designe(en, 'C', i_w)), att(exhaustif(designe(en, 'C'))), att(alias(i_u, i_w))]).
k(u2_ab_c, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_u)), att(designe(en, 'C', i_w))]).
k(u2_ab_c_alias, [att(designe(en, 'A', i_u)), att(designe(en, 'C', i_w)), att(alias(i_w, i_u))]).
k(u_deux_cles, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_u))]).
k(u_deux_individus, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_w))]).

% sc(Nom, K, LT, LQ, FaitsDuGraphe, Requete, Statut, Hypotheses | sans_objet)
% (Hypotheses : l'ensemble attendu ; une liste, comparée triée)
c_conn(F, N, L, hyp(N, connaissance(F, prov(essai), conditions(L, essai)))).
sup(O, Cle, Ks, hyp(designation, designation_supposee(O, Cle, Ks))).
nad(A, hyp(designation, negation_autre_designation(A))).

sc(s1_chaine_deux_pas_pas_inverse, simon_pierre, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, simon, p_2)], requete(q, nom(v(x), ['PETER'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(alias(i_peter, i_cephas), prov(essai), conditions(toutes, essai)))]).
sc(s2_chaine_canonique_la_plus_certaine, deux_routes, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, a, p_2)], requete(q, nom(v(x), ['Z'])), etablie, []).
sc(s3_designe_non_certain, designe_propose, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(designe(fr, 'JESUS', i_jesus), prov(essai), conditions(fr, essai)))]).
sc(s4_exhaustif_postulat_certain, exh_postulat, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), etablie, []).
sc(s5_exhaustif_propose_ne_ferme_pas, exh_propose, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))]).
sc(s6_exhaustif_conteste_ne_ferme_pas, exh_conteste, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))]).
sc(s7a_sans_individu_par_la_cle, vide, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['JESUS'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS']))]).
sc(s7b_sans_individu_cles_differentes, vide, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), inconnue, sans_objet).
sc(s8a_cle_close_dans_une_autre_langue, jesus_clos_fr, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['JESUS'])), inconnue, sans_objet).
sc(s8b_cle_close_meme_langue, jesus_clos_fr, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['JESUS'])), etablie, []).
sc(s9_cle_et_chaine_a_egalite, jesus_ouvert_fr, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['JESUS'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS']))]).
sc(s10_deux_chaines, pierre_ermite, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, pierre, p_2)], requete(q, nom(v(x), ['PETER'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(alias(i_ermite, i_apotre), prov(essai), conditions(toutes, essai))),
    hyp(designation, designation_supposee(n1, 'PIERRE', ['PETER']))]).
% la négation d'un nom (§ 6)
sc(n1_negation_certaine_meme_cle, jc, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, christ, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, nom(v(x), ['CHRIST'])), contradictoire, sans_objet).
sc(n2_negation_certaine_par_alias, jc, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, christ, p_2), nom(n2, e1, jesus, p_3), neg(n2)],
   requete(q, nom(v(x), ['CHRIST'])), contradictoire, sans_objet).
sc(n3_negation_possible, jc_jesus_ouvert, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)],
   requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST'])),
    hyp(designation, negation_autre_designation(nom(e1, ['CHRIST']))),
    hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))]).
sc(n4_premisse_niee_par_la_meme_forme, vide, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, jesus, p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS'])), non_certifiee, sans_objet).
sc(n5_premisse_meme_cle_autre_forme, vide, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS'])),
    hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))]).
sc(n6_negation_sans_rapport, jc_david, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, david, p_3), neg(n2)],
   requete(q, nom(v(x), ['CHRIST'])), etablie, []).
sc(n7_inc4_alias_suppose_vrai_nie_l_atome, jc_alias_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)],
   requete(q, nom(v(x), ['CHRIST'])), non_certifiee, sans_objet).
sc(n7b_sans_la_negation_l_alias_propose_passe, jc_alias_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)],
   requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(alias(i_jesus, i_christ), prov(essai), conditions(toutes, essai)))]).
% ---- l'arbitrage de la tranche 2 (docs/NOYAU_0_4.md, § 6 réécrit) : A (liste = disjonction, D24) et E1 (prémisse niée par K) ------------
% A : « Paul, pas Pierre » ; la liste et la disjonction ont le même statut
sc(a1_liste_paul_pas_pierre, pierre_paul, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, paul, p_2), nom(n2, e1, pierre, p_3), neg(n2)],
   requete(q, nom(v(x), ['PIERRE', 'PAUL'])), etablie, []).
sc(a2_disjonction_paul_pas_pierre, pierre_paul, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, paul, p_2), nom(n2, e1, pierre, p_3), neg(n2)],
   requete(q, ou([nom(v(x), ['PIERRE']), nom(v(x), ['PAUL'])])), etablie, []).
% REQUALIFIÉ (point A, § 6 « Négation d'un nom »). Ancien attendu : sur K vide, « trois » nié et « deux » affirmé, nom(y,[DEUX,TROIS]) vraie
% sous negation_autre_designation (une clé de Ks possiblement touchée suffisait) ; maintenant chaque clé de Ks doit être touchée
% (DEUX ne l'est par rien) : l'atome est intact, et seule designation_supposee demeure.
% REQUALIFIÉ une seconde fois (« Arbitrage de la tranche 2, suite », f87452e) : nom(X, Ks) est exactement la disjonction de ses clés, un appui passe
% par UNE clé Kq et ses hypothèses s'écrivent avec [Kq]. ANCIEN ATTENDU : designation_supposee(n2,'DEUX',['DEUX','TROIS']).
sc(a3_liste_partiellement_niee_k_vide, vide, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, trois, p_2), neg(n1), nom(n2, e1, deux, p_3)],
   requete(q, nom(v(y), ['DEUX', 'TROIS'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n2, 'DEUX', ['DEUX']))]).
% E1 : K (Jésus = Christ, désignations closes) nie la prémisse nom(e1,[JESUS]) de façon certaine : ne certifie rien
sc(e1a_premisse_niee_par_k_liste, jcb, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS', 'BARABBAS'])), non_certifiee, sans_objet).
sc(e1b_premisse_niee_par_k_atome, jcb, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS'])), contradictoire, sans_objet).
sc(e1c_premisse_niee_par_k_disjonction, jcb, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, ou([nom(v(x), ['JESUS']), nom(v(x), ['BARABBAS'])])), non_certifiee, sans_objet).
% l'alias n'est que proposé : la prémisse n'est que possiblement niée
sc(e1d_premisse_possiblement_niee, jcb_alias_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS', 'BARABBAS'])), etablie_sous_hypotheses,
   [hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))]).
% la même clé sous une autre forme, désignation close : les deux formes désignent le même individu : niée de façon certaine
sc(e1e_meme_cle_designation_close, jcb, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, 'Jesus', p_3), neg(n2)],
   requete(q, nom(v(x), ['JESUS', 'BARABBAS'])), non_certifiee, sans_objet).

% ---- l'arbitrage de la tranche 2, suite (f87452e) : la liste est exactement la disjonction ; INC-6 étendue -------------------------------------
sc(a1_liste_trois_un, trois_un, en, fr,
   [entite(e2, homme, p_1), nom(n21, e2, trois, p_2), neg(n21), nom(n22, e2, un, p_3)], requete(q, nom(v(x), ['TROIS', 'UN'])), etablie_sous_hypotheses,
   [hyp(designation, negation_autre_designation(nom(e2, ['TROIS'])))]).
sc(a1_disjonction_trois_un, trois_un, en, fr,
   [entite(e2, homme, p_1), nom(n21, e2, trois, p_2), neg(n21), nom(n22, e2, un, p_3)],
   requete(q, ou([nom(v(x), ['TROIS']), nom(v(x), ['UN'])])), etablie_sous_hypotheses, [hyp(designation, negation_autre_designation(nom(e2, ['TROIS'])))]).
sc(a3_liste_simon, simon, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, simon, p_2), nom(n2, e1, ermite, p_3), neg(n2)], requete(q, nom(v(x), ['PIERRE', 'B'])), etablie_sous_hypotheses,
   [hyp(designation, negation_autre_designation(nom(e1, ['PIERRE'])))]).
sc(a3_disjonction_simon, simon, fr, fr,
   [entite(e1, homme, p_1), nom(n1, e1, simon, p_2), nom(n2, e1, ermite, p_3), neg(n2)], requete(q, ou([nom(v(x), ['PIERRE']), nom(v(x), ['B'])])),
   etablie_sous_hypotheses, [hyp(designation, negation_autre_designation(nom(e1, ['PIERRE'])))]).
sc(d1_inc6_atteignable, saul_ouvert, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, 'Saul', p_3), nom(n3, e1, saul, p_4), neg(n3),
    entite(e2, homme, p_5), nom(n4, e2, goliath, p_6), nom(n5, e2, 'Saul', p_7), nom(n6, e2, saul, p_8), neg(n6)],
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), non_certifiee, sans_objet).
sc(d1_temoin_documentaire, saul_ouvert, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n2, e1, 'Saul', p_3), nom(n3, e1, saul, p_4), neg(n3),
    entite(e2, homme, p_5), nom(n4, e2, goliath, p_6), nom(n5, e2, 'Saul', p_7), nom(n6, e2, saul, p_8), neg(n6)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie, []).
sc(d1b_identite_close_et_distinction, saul_clos, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, saul, p_2), entite(e2, homme, p_3), nom(n2, e2, saul, p_4), distinct(e1, e2)],
   requete(q, et([nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), non_certifiee, sans_objet).
% (les deux entités ont des types différents : la solution est unique, sans quoi σ et son symétrique donneraient deux preuves)
sc(d1b_deux_individus_clos, saul_clos_deux, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, saul, p_2), entite(e2, femme, p_3), nom(n2, e2, saul, p_4), distinct(e1, e2)],
   requete(q, et([type(v(x), homme), type(v(y), femme), nom(v(x), ['SAUL']), nom(v(y), ['SAUL']), distincts(v(x), v(y))])), etablie, []).

% la distinction documentaire, `meme` et `distincts`
sc(d1a_dg_distincts, dg, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie, []).
sc(d1b_d26_un_nom_porte_par_l_autre, dg, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4),
    nom(n3, e2, david, p_5), enon(n3, cite(x))],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), inconnue, sans_objet).
% REQUALIFIÉ (c4473a2, § 6 INC-5 : « deux appuis de nom d'une même classe dont les candidats sont non vides et n'ont aucun couple relié »,
% candidats d'un appui à désignation close : Dom(LT, C) relié à Dom(LQ, Kq)). ANCIEN SCÉNARIO : ABEL et CAIN clos vers i_abel et i_cain SANS lien, dans
% une même classe, attendu etablie_sous_hypotheses sous negation_autre_designation(meme(X,Y)) : c'est maintenant une violation d'INC-5 (voir
% d2_ancien_inc5_designations_closes_sans_lien, non_certifiee). NOUVEAU SCÉNARIO : les deux individus sont reliés par un alias seulement proposé
% (alias quelconque : INC-5 ne s'applique pas), la distinction reste seulement possible (distincts proposé) : la règle de `meme` est inchangée.
sc(d2_meme_dans_la_classe_distinction_possible, ac_clos_distincts_propose_alias_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])), etablie_sous_hypotheses,
   [hyp(designation, negation_autre_designation(meme(v(x), v(y))))]).
sc(d2_ancien_inc5_designations_closes_sans_lien, ac_clos_distincts_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])), non_certifiee, sans_objet).
sc(d3_meme_dans_la_classe_distinction_certaine, ac_clos_distincts_atteste, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])), contradictoire, sans_objet).
sc(d3b_meme_dans_la_classe_distinction_ouverte, ac_ouvert, en, en,       % désignations non closes : la distinction n'est que possible
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, meme(v(x), v(y))), inconnue, sans_objet).
sc(d4a_inc5_deux_designations_supposees_sans_individu_commun, ac_ouvert_x, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABELX']), nom(v(x), ['CAINX'])])), non_certifiee, sans_objet).
% REQUALIFIÉ (arbitrage de la tranche 2, point C, § 6 « Les candidats retenus »). Ancien attendu : etablie_sous_hypotheses avec
% [designation_supposee(n1,'ABEL',['ABEL']), designation_supposee(n2,'CAIN',['CAIN'])], sur la lecture « une désignation par la clé
% ne retient aucun individu, donc elle ne viole pas INC-5 » : cette variante est écartée. Ret(O, C, Ks) ne dépend que du contenu de
% l'hypothèse (jamais du lien cité) : ici Ret = {i_abel} et {i_cain}, sans couple relié : INC-5, non_certifiee.
sc(d4a2_inc5_la_cle_ne_retient_aucun_individu, ac_ouvert, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN'])])), non_certifiee, sans_objet).
% REQUALIFIÉ (c4473a2, § 6 INC-5). ANCIEN ATTENDU : etablie, [] (désignations closes, aucune designation_supposee, donc aucune INC-5 sur des
% suppositions). Raison : INC-5 porte sur TOUS les appuis de nom ; ici deux appuis de nom d'une même classe visent i_abel et i_cain, sans couple
% relié : incompatible (non_certifiee) ; le vérificateur rejette avec `incompatibilites` (test d4b_preuve_forgee_rejetee).
sc(d4b_inc5_designations_closes_pas_de_designation_supposee, ac_clos_aucune_distinction, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(x), ['CAIN'])])), non_certifiee, sans_objet).
sc(d4c_inc5_individus_relies_par_alias, ac_ouvert_x_alias, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), nom(n2, e1, cain, p_3)],
   requete(q, et([nom(v(x), ['ABELX']), nom(v(x), ['CAINX'])])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'ABEL', ['ABELX'])), hyp(designation, designation_supposee(n1, 'ABEL', ['CAINX']))]).
sc(d5_distinction_supposee_de_deux_noms, ac_ouvert, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), entite(e2, homme, p_3), nom(n2, e2, cain, p_4)],
   requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), distincts(v(x), v(y))])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'ABEL', ['ABEL'])), hyp(designation, designation_supposee(n2, 'CAIN', ['CAIN'])),
    hyp(identite, distinction_supposee(v(x), v(y), ['ABEL'], ['CAIN']))]).
sc(d6a_distinction_aux_alias_certains_pres, dg_alias_certain, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie, []).
sc(d6b_alias_propose_pas_de_distinction_certaine, dg_alias_propose, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie_sous_hypotheses,
   [hyp(identite, distinction_supposee(v(x), v(y), ['DAVID'], ['GOLIATH']))]).

sc(s11_chaine_sans_ermite, pierre_sans_ermite_x, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, pierre, p_2)], requete(q, nom(v(x), ['PETER'])), etablie_sous_hypotheses,
   [hyp(designation, designation_supposee(n1, 'PIERRE', ['PETER']))]).
sc(s12_arrivee_proposee, arrivee_proposee, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(designe(en, 'CHRIST', i_christ), prov(essai), conditions(en, essai)))]).
% lecture : plusieurs clés de Ks désignent l'arrivée : le fait nommé est le certain, sinon le plus petit
sc(s13a_arrivee_deux_cles_une_certaine, arrivee_deux_cles_une_certaine, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST', 'MESSIAH'])), etablie, []).
sc(s13b_arrivee_deux_cles_proposees, arrivee_deux_cles_proposees, fr, en,
   [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST', 'MESSIAH'])), etablie_sous_hypotheses,
   [hyp(connaissance_non_attestee, connaissance(designe(en, 'CHRIST', i_christ), prov(essai), conditions(en, essai)))]).
sc(d7_un_candidat_non_distinct, dg_deux_david, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie_sous_hypotheses,
   [hyp(identite, distinction_supposee(v(x), v(y), ['DAVID'], ['GOLIATH']))]).
sc(d8_distinction_supposee_refusee_candidats_relies, david_dawid, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, dawid, p_4)],
   requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['DAWID']), distincts(v(x), v(y))])), inconnue, sans_objet).
sc(d9a_nom_admissible, dg_dawid_clos, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([type(v(x), homme), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), etablie, []).
sc(d9b_nom_conteste_par_un_nom_de_candidats_relies, dg_dawid_clos, en, en,
   [entite(e1, homme, p_1), nom(n1, e1, david, p_2), nom(n3, e1, dawid, p_5), neg(n3), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
   requete(q, et([type(v(x), homme), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])), inconnue, sans_objet).

nom_de_sc(Nom) :- sc(Nom, _, _, _, _, _, _, _).
sc_k_g(Nom, K, G, Q, LQ) :-
    sc(Nom, Kn, LT, LQ, Fs, Q, _, _), k(Kn, KFs), atomic_list_concat([Nom, Kn], '_', Nk), k_t2(Nk, KFs, K), graphe_du_cas(LT, Fs, G).
% la preuve de référence d'un scénario (la seule : chaque scénario n'a qu'une solution certifiable)
preuve_sc(Nom, K, G, Q, LQ, P) :-
    sc_k_g(Nom, K, G, Q, LQ), preuves_reference(K, G, Q, [langue_requete(LQ)], [P]).

% une preuve forgée (versions et empreinte du K et du graphe donnés)
forger(K, G, LT, LQ, Sigma, Js, Hs, preuve(q, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], figuration, Sigma, Js, Hs1)) :-
    K:version(Vk), msort(G, Gs), variant_sha1(Gs, H), sort(Hs, Hs1).

ver(K, G, Q, LQ, P, V) :- verifier(K, G, Q, LQ, P, V).
rejetee_par(V, Ctl) :- V = rejete(Rs), memberchk(Ctl, Rs).

% =====================================================================================================================
% Les cas du contrat (cas_0_4.pl, tranche 2) : le moteur de référence et le vérificateur
% =====================================================================================================================

:- begin_tests(t2_cas_du_contrat).

cas_t2(Id) :- cas_0_4:cas04(Id, 2, _, _, _, _, _, _, _, _, _).

test(statut_et_hypotheses, [forall(cas_t2(Id))]) :-
    cas2(Id, K, G, Q, _, LQ, attendu(St0, Hs0)),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], resultat(St, Ps, _)),
    (   St == St0 -> true ; format(user_error, "~w : statut attendu ~w, obtenu ~w~n", [Id, St0, St]), fail ),
    (   memberchk(St0, [etablie, etablie_sous_hypotheses])
    ->  (   Ps = [preuve(_, _, _, _, _, Hs)]
        ->  (   Hs == Hs0 -> true ; format(user_error, "~w : hypotheses attendues ~q, obtenues ~q~n", [Id, Hs0, Hs]), fail )
        ;   format(user_error, "~w : une preuve attendue, obtenu ~q~n", [Id, Ps]), fail )
    ;   Ps == []
    ).

test(preuves_acceptees_par_le_verificateur, [forall(cas_t2(Id))]) :-
    cas2(Id, K, G, Q, _, LQ, attendu(St, _)),
    (   memberchk(St, [etablie, etablie_sous_hypotheses])
    ->  preuves_reference(K, G, Q, [langue_requete(LQ)], Ps), Ps \== [],
        forall(member(P, Ps), ( ver(K, G, Q, LQ, P, V), ( V == accepte -> true ; format(user_error, "~w : ~q~n", [Id, V]), fail ) ))
    ;   true ).

test(determinisme, [forall(cas_t2(Id))]) :-
    cas2(Id, K, G, Q, _, LQ, _),
    vue_reference(K, G, Q, [langue_requete(LQ)], V1), vue_reference(K, G, Q, [langue_requete(LQ)], V2), V1 == V2,
    preuves_reference(K, G, Q, [langue_requete(LQ)], P1), preuves_reference(K, G, Q, [langue_requete(LQ)], P2), P1 == P2.

% les liens du § 4 : designation (R1), designation_chaine (R2), designation_par_cle
test(liens_des_cas) :-
    lien_du_cas(t2_01_jesus_christ, designation('JESUS', i_jesus, [[i_jesus, i_christ]])),
    lien_du_cas(t2_04_pierre_plusieurs_individus, designation_chaine('PIERRE', [i_pierre_apotre])),
    lien_du_cas(t2_05_cle_sans_individu, designation_par_cle('TOBIE')).
lien_du_cas(Id, Lien) :-
    cas2(Id, K, G, Q, _, LQ, _), preuves_reference(K, G, Q, [langue_requete(LQ)], [preuve(_, _, _, _, [j(_, _, appui(_, _, _, L))|_], _)]),
    (   L == Lien -> true ; format(user_error, "~w : lien attendu ~q, obtenu ~q~n", [Id, Lien, L]), fail ).

% la contrainte documentaire de t2_06 : sur des identifiants, avec la source
test(contrainte_documentaire_t2_06) :-
    cas2(t2_06_david_goliath_distincts, K, G, Q, _, LQ, _),
    preuves_reference(K, G, Q, [langue_requete(LQ)], [preuve(_, _, _, _, Js, _)]),
    % REQUALIFIÉ (B1, 14/12, forme documentaire/5). ANCIEN ATTENDU : documentaire(i_david, i_goliath, bible). Clés des noms admissibles : DAVID, GOLIATH.
    memberchk(j(_, distincts(_, _), contrainte(J)), Js), J == documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']).

:- end_tests(t2_cas_du_contrat).

% =====================================================================================================================
% Le moteur de référence : les lectures du § 6 sur des scénarios écrits à la main
% =====================================================================================================================

:- begin_tests(t2_reference_scenarios).

test(statut_et_hypotheses, [forall(nom_de_sc(Nom))]) :-
    sc(Nom, _, _, _, _, _, St0, Hs0),
    sc_k_g(Nom, K, G, Q, LQ),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], resultat(St, Ps, _)),
    (   St == St0 -> true ; format(user_error, "~w : statut attendu ~w, obtenu ~w~n", [Nom, St0, St]), fail ),
    (   memberchk(St0, [etablie, etablie_sous_hypotheses])
    ->  (   Ps = [preuve(_, _, _, _, _, Hs)]
        ->  msort(Hs0, Attendu), msort(Hs, Obtenu),
            (   Obtenu == Attendu -> true ; format(user_error, "~w : hypotheses attendues ~q, obtenues ~q~n", [Nom, Attendu, Obtenu]), fail )
        ;   format(user_error, "~w : une preuve attendue, obtenu ~q~n", [Nom, Ps]), fail )
    ;   Ps == []
    ).

test(preuves_acceptees_et_deterministes, [forall(nom_de_sc(Nom))]) :-
    sc(Nom, _, _, _, _, _, St, _),
    sc_k_g(Nom, K, G, Q, LQ),
    (   memberchk(St, [etablie, etablie_sous_hypotheses])
    ->  preuves_reference(K, G, Q, [langue_requete(LQ)], Ps), Ps = [_|_], preuves_reference(K, G, Q, [langue_requete(LQ)], Ps2), Ps == Ps2,
        forall(member(P, Ps), ( ver(K, G, Q, LQ, P, V), ( V == accepte -> true ; format(user_error, "~w : ~q~n", [Nom, V]), fail ) ))
    ;   true ).

% les liens (lecture : § 4 et § 6)
lien_attendu(s1_chaine_deux_pas_pas_inverse, designation('SIMON', i_simon, [[i_simon, i_cephas, i_peter]])).
lien_attendu(s2_chaine_canonique_la_plus_certaine, designation('A', i_a, [[i_a, i_b, i_z]])).
lien_attendu(s7a_sans_individu_par_la_cle, designation_par_cle('JESUS')).
lien_attendu(s8b_cle_close_meme_langue, designation('JESUS', i_jesus, [[i_jesus]])).
lien_attendu(s9_cle_et_chaine_a_egalite, designation_par_cle('JESUS')).      % lecture : à hypothèses égales, l'ordre standard de l'appui (arité 1 avant 3)
lien_attendu(s11_chaine_sans_ermite, designation_chaine('PIERRE', [i_apotre])).
lien_attendu(s10_deux_chaines, designation('PIERRE', i_apotre, [[i_apotre], [i_ermite, i_apotre]])).
lien_attendu(n3_negation_possible, designation('JESUS', i_jesus, [[i_jesus, i_christ]])).
test(liens, [forall(lien_attendu(Nom, Lien))]) :-
    preuve_sc(Nom, _, _, _, _, preuve(_, _, _, _, [j(_, _, appui(_, _, _, L))|_], _)),
    (   L == Lien -> true ; format(user_error, "~w : lien attendu ~q, obtenu ~q~n", [Nom, Lien, L]), fail ).

% « un individu nommé ne ferme pas le domaine » : sans exhaustivité certaine d'une désignation, la désignation est supposée
test(un_individu_nomme_ne_ferme_pas_le_domaine) :-
    sc_k_g(s5_exhaustif_propose_ne_ferme_pas, K, G, Q, LQ),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], resultat(St, _, _)), St \== etablie,
    sc_k_g(s7b_sans_individu_cles_differentes, K2, G2, Q2, LQ2),
    satisfaire_reference(K2, G2, Q2, [langue_requete(LQ2)], resultat(St2, [], _)), St2 == inconnue.

% sans individus dans K, toutes les conclusions par nom sont conditionnelles (E8)
test(sans_individu_aucune_conclusion_sans_hypothese, [forall(member(Nom, [s7a_sans_individu_par_la_cle, s7b_sans_individu_cles_differentes]))]) :-
    sc_k_g(Nom, K, G, Q, LQ),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], resultat(St, _, _)), St \== etablie.

% un fait sans fondement est une erreur, jamais un repli
test(fondement_absent_d_un_designe, [throws(error(fondement_absent(_), _))]) :-
    sc_k_g(s1_chaine_deux_pas_pas_inverse, K, G, Q, LQ),
    retractall(K:fondement(designe(fr, 'SIMON', i_simon), _)),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], _).
test(fondement_multiple_d_un_alias, [throws(error(fondement_multiple(_), _))]) :-
    sc_k_g(s1_chaine_deux_pas_pas_inverse, K, G, Q, LQ),
    assertz(K:fondement(alias(i_simon, i_cephas), postulat(p, prov(essai)))),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], _).

% un K qui ne définit pas les primitives de la tranche 2 vaut un K sans individus (jamais une erreur)
test(k_de_la_tranche_1_sans_individus) :-
    Mod = k_t2_sans_primitives,
    forall(member(P/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2]),
           ( functor(H, P, A), dynamic(Mod:P/A), retractall(Mod:H) )),
    assertz(Mod:perimetre(essai)), assertz(Mod:version(essai_0_4(sans_primitives, complet))),
    assertz((Mod:cle_de_nom(Nm, C) :- upcase_atom(Nm, C))),
    graphe_du_cas(fr, [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], G),
    satisfaire_reference(Mod, G, requete(q, nom(v(x), ['JESUS'])), [langue_requete(fr)], resultat(etablie_sous_hypotheses, [P], _)),
    P = preuve(_, _, _, _, [j(_, _, appui(_, _, _, designation_par_cle('JESUS')))], [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS']))]),
    verifier(Mod, G, requete(q, nom(v(x), ['JESUS'])), fr, P, accepte).

% INC-5 et INC-6 de la référence, REMONTÉS AU NIVEAU PUBLIC (statut du moteur de référence, puis verdict du vérificateur sur des preuves forgées).
% Les trois tests précédents appelaient satisfaction_reference:inc5/3 et inc6/4 sur des candidats construits à la main ; cette interface interne
% est remplacée (inc5/2, inc6/4 lisent le graphe et K). Les propriétés sont les mêmes : une classe, deux individus sans lien : violation ; un même
% individu, deux individus reliés, ou deux classes : compatible ; INC-6 : deux classes distinctes, un même individu : violation ; un individu
% chacune, ou aucune contrainte distincts : compatible.
g_inc5_une_classe(Cle1, Cle2, G) :- graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, Cle1, p_2), nom(n2, e1, Cle2, p_3)], G).
st_ref(K, G, Q, St) :- satisfaire_reference(K, G, Q, [langue_requete(en)], resultat(St, _, _)).
% une preuve forgée à deux appuis de nom (par la clé) dans la classe e1, avec ses deux designation_supposee
forger_inc5(K, G, Ca, Cb, P) :-
    Js = [j([1], nom(v(x), [Ca]), appui(n1, e1, p_2, designation_par_cle(Ca))), j([2], nom(v(x), [Cb]), appui(n2, e1, p_3, designation_par_cle(Cb)))],
    Hs = [hyp(designation, designation_supposee(n1, Ca, [Ca])), hyp(designation, designation_supposee(n2, Cb, [Cb]))],
    forger(K, G, en, en, [v(x)-e1], Js, Hs, P).
test(inc5_de_la_reference) :-
    k(u2_ab_c, F), k_t2(inc56, F, K),
    g_inc5_une_classe(a, c, G1), Q1 = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    st_ref(K, G1, Q1, S1), S1 == non_certifiee,                         % une classe, i_u et i_w : aucun individu relié
    forger_inc5(K, G1, 'A', 'C', P1), ver(K, G1, Q1, en, P1, V1), rejetee_par(V1, incompatibilites),
    g_inc5_une_classe(a, b, G2), Q2 = requete(q, et([nom(v(x), ['A']), nom(v(x), ['B'])])),
    st_ref(K, G2, Q2, S2), S2 == etablie_sous_hypotheses,               % une classe, i_u et i_u
    forger_inc5(K, G2, 'A', 'B', P2), ver(K, G2, Q2, en, P2, V2), \+ rejetee_par(V2, incompatibilites),
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), entite(e2, homme, p_3), nom(n2, e2, c, p_4)], G3),
    Q3 = requete(q, et([nom(v(x), ['A']), nom(v(y), ['C'])])),
    st_ref(K, G3, Q3, S3), S3 == etablie_sous_hypotheses.               % deux classes
test(inc5_individus_relies_par_alias_de_la_reference) :-
    k(u2_ab_c_alias, F), k_t2(inc56b, F, K),
    g_inc5_une_classe(a, c, G), Q = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    st_ref(K, G, Q, S), S == etablie_sous_hypotheses,                   % i_u et i_w reliés par un alias
    forger_inc5(K, G, 'A', 'C', P), ver(K, G, Q, en, P, V), \+ rejetee_par(V, incompatibilites).
test(inc6_de_la_reference) :-
    k(u2_ab_c, F), k_t2(inc56c, F, K),
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), entite(e2, homme, p_3), nom(n2, e2, b, p_4)], Gab),
    % deux classes que K fait désigner i_u : la distinction n'est ni documentaire ni supposée (candidats confondus) : jamais établie
    st_ref(K, Gab, requete(q, et([nom(v(x), ['A']), nom(v(y), ['B']), distincts(v(x), v(y))])), S1),
    \+ memberchk(S1, [etablie, etablie_sous_hypotheses]),
    % la même preuve forgée avec une distinction supposée (hypothèse) : rejetée par incompatibilites (INC-6)
    Js = [j([1], nom(v(x), ['A']), appui(n1, e1, p_2, designation_par_cle('A'))), j([2], nom(v(y), ['B']), appui(n2, e2, p_4, designation_par_cle('B'))),
          j([3], distincts(v(x), v(y)), contrainte(hypothese))],
    Hs = [hyp(designation, designation_supposee(n1, 'A', ['A'])), hyp(designation, designation_supposee(n2, 'B', ['B'])),
          hyp(identite, distinction_supposee(v(x), v(y), ['A'], ['B']))],
    forger(K, Gab, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P), ver(K, Gab, requete(q, et([nom(v(x), ['A']), nom(v(y), ['B']), distincts(v(x), v(y))])), en, P, V),
    rejetee_par(V, incompatibilites),
    % un individu chacune (i_u, i_w) : etablie_sous_hypotheses ; aucune contrainte distincts : jamais d'incompatibilité
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), entite(e2, homme, p_3), nom(n2, e2, c, p_4)], Gac),
    st_ref(K, Gac, requete(q, et([nom(v(x), ['A']), nom(v(y), ['C']), distincts(v(x), v(y))])), S2), S2 == etablie_sous_hypotheses,
    st_ref(K, Gab, requete(q, et([nom(v(x), ['A']), nom(v(y), ['B'])])), S3), S3 == etablie_sous_hypotheses.
% INC-5 sur des désignations closes (l'ancien « point de contrat à confirmer » est tranché par c4473a2, § 6 INC-5 : tous les appuis de nom) :
% deux appuis de nom d'une même classe dont des désignations closes visent deux individus sans lien : non_certifiee (la seule preuve est incompatible).
% Limite : les mêmes individus reliés par un alias certain : etablie.
test(inc5_analogue_designations_closes_jamais_etablie) :-
    k(u_w_clos, F), k_t2(inc5_clos, F, K), g_inc5_une_classe(a, c, G), Q = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    st_ref(K, G, Q, S), S == non_certifiee.
test(inc5_analogue_designations_closes_reliees_etablie) :-
    k(u_w_clos_alias, F), k_t2(inc5_clos_alias, F, K), g_inc5_une_classe(a, c, G), Q = requete(q, et([nom(v(x), ['A']), nom(v(x), ['C'])])),
    st_ref(K, G, Q, S), S == etablie.

:- end_tests(t2_reference_scenarios).

% =====================================================================================================================
% Le vérificateur : le banc de mutations de la tranche 2 (chacune rejetée, avec le nom du contrôle)
% =====================================================================================================================

% une spécification de scénario : cas(Id) (cas_0_4.pl) ou sc(Nom) (ce fichier)
contexte(cas(Id), K, G, Q, LT, LQ) :- cas2(Id, K, G, Q, LT, LQ, _).
contexte(sc(Nom), K, G, Q, LT, LQ) :- sc_k_g(Nom, K, G, Q, LQ), sc(Nom, _, LT, _, _, _, _, _).
preuve_de(Spec, K, G, Q, LQ, P) :- contexte(Spec, K, G, Q, _, LQ), preuves_reference(K, G, Q, [langue_requete(LQ)], [P|_]).

% les mutations : mut(Id, Spec, Alteration, Controle)
mut(t2m01, cas(t2_03_jesus_monde_ouvert),        retirer_hyp(designation_supposee), hypotheses).             % designation_supposee retirée
mut(t2m02, cas(t2_04_pierre_plusieurs_individus), retirer_hyp(designation_supposee), hypotheses).
mut(t2m03, cas(t2_05_cle_sans_individu),         retirer_hyp(designation_supposee), hypotheses).             % designation_par_cle sans designation_supposee
mut(t2m04, cas(t2_05_cle_sans_individu),         remplacer_lien(designation_par_cle('AUTRE')), liens).        % une autre clé que celle du nom
mut(t2m05, sc(s1_chaine_deux_pas_pas_inverse),    remplacer_lien(designation('SIMON', i_simon, [[i_simon, i_inconnu, i_peter]])), liens).   % pas alias inventé
mut(t2m06, sc(s1_chaine_deux_pas_pas_inverse),    remplacer_lien(designation('SIMON', i_simon, [[i_simon, i_peter]])), liens).   % pas alias inventé (sauté)
mut(t2m07, cas(t2_01_jesus_christ),              remplacer_lien(designation('JESUS', i_jesus, [[i_christ, i_jesus]])), liens).    % chaîne inversée à tort
mut(t2m08, cas(t2_02_jesus_christ_alias_propose), changer_fait(alias(i_jesus, i_christ), alias(i_christ, i_jesus)), fondements).  % fait inversé
mut(t2m09, sc(s10_deux_chaines),                 remplacer_lien(designation('PIERRE', i_apotre, [[i_apotre]])), liens).       % une chaîne retirée
mut(t2m10, sc(s10_deux_chaines),                 remplacer_lien(designation('PIERRE', i_apotre, [[i_ermite, i_apotre]])), liens).   % l'autre chaîne retirée
mut(t2m11, cas(t2_01_jesus_christ),              remplacer_lien(designation_chaine('JESUS', [i_jesus, i_christ])), liens).     % réécrite sans hypothèse
mut(t2m12, cas(t2_01_jesus_christ),              et([remplacer_lien(designation_chaine('JESUS', [i_jesus, i_christ])),
                                                     ajouter_hyp(hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST'])))]), liens).   % même avec l'hypothèse
mut(t2m13, sc(s5_exhaustif_propose_ne_ferme_pas), retirer_hyp(designation_supposee), hypotheses).             % exhaustivité proposée prise pour certaine
mut(t2m14, sc(s6_exhaustif_conteste_ne_ferme_pas), retirer_hyp(designation_supposee), hypotheses).            % exhaustivité contestée prise pour certaine
mut(t2m15, sc(s5_exhaustif_propose_ne_ferme_pas), ajouter_hyp(hyp(connaissance_non_attestee,
        connaissance(exhaustif(designe(fr, 'JESUS')), prov(essai), conditions(fr, essai)))), hypotheses).     % lecture : pas de connaissance(exhaustif) en tranche 2
mut(t2m16, cas(t2_06_david_goliath_distincts),   remplacer_lien_de(n1, designation_par_cle('DAVID')), liens).  % la clé alors que la désignation est close
mut(t2m17, sc(s5_exhaustif_propose_ne_ferme_pas), changer_nature(designation_supposee, lecture_sens), hypotheses).     % nature changée
mut(t2m18, sc(s5_exhaustif_propose_ne_ferme_pas), changer_nature(designation_supposee, identite), hypotheses).
mut(t2m19, sc(s5_exhaustif_propose_ne_ferme_pas), changer_nature(designation_supposee, connaissance_non_attestee), hypotheses).
mut(t2m20, sc(n3_negation_possible),             changer_nature(negation_autre_designation, lecture_sens), hypotheses).
mut(t2m21, sc(n3_negation_possible),             retirer_hyp(negation_autre_designation), hypotheses).       % négation possible de l'atome et de la prémisse retirées
mut(t2m22, sc(n5_premisse_meme_cle_autre_forme), retirer_hyp(negation_autre_designation), hypotheses).       % la prémisse de même clé seulement
mut(t2m23, sc(n6_negation_sans_rapport),         ajouter_hyp(hyp(designation, negation_autre_designation(nom(e1, ['CHRIST'])))), hypotheses).   % en trop
mut(t2m24, sc(s3_designe_non_certain),           retirer_hyp(connaissance), hypotheses).
mut(t2m25, sc(s3_designe_non_certain),           changer_provenance(prov(essai), prov(autre)), fondements).
mut(t2m26, sc(s3_designe_non_certain),           changer_conditions(conditions(fr, essai), conditions(en, essai)), fondements).   % langue du fait designe
mut(t2m27, sc(s3_designe_non_certain),           changer_nature_de(connaissance_non_attestee, connaissance_contestee), fondements).
mut(t2m28, sc(s1_chaine_deux_pas_pas_inverse),   retirer_hyp(connaissance), hypotheses).
% REQUALIFIÉES (B1, 14/12, forme documentaire/5) : t2m29 à t2m33, t2m36, t2m37 et t2m42 (« sans effet » avec l'ancienne forme à trois arguments :
% documentaire(i_david, i_goliath, bible), etc.). Mêmes substitutions ; clés des noms admissibles tirées du contrat (['DAVID'], ['GOLIATH'] ; ['ABEL'], ['CAIN'] pour d5).
% t2m45 à t2m47 : les clés sont recalculées par le vérificateur (liste tronquée, clé en trop, clés échangées).
mut(t2m45, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, [], ['GOLIATH'])), contraintes).
mut(t2m46, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, ['DAVID', 'ZZZ'], ['GOLIATH'])), contraintes).
mut(t2m47, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, bible, ['GOLIATH'], ['DAVID'])), contraintes).
mut(t2m29, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_pierre_apotre, bible, ['DAVID'], ['GOLIATH'])), contraintes).   % m20
mut(t2m30, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david, i_goliath, autre, ['DAVID'], ['GOLIATH'])), contraintes).
mut(t2m31, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_goliath, i_david, bible, ['DAVID'], ['GOLIATH'])), contraintes).
mut(t2m32, cas(t2_06_david_goliath_distincts),   remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), egalite), contraintes).
mut(t2m33, sc(d5_distinction_supposee_de_deux_noms), remplacer_contrainte(hypothese, documentaire(i_abel, i_cain, bible, ['ABEL'], ['CAIN'])), contraintes).   % distinction seulement possible prise pour documentaire
mut(t2m34, sc(d5_distinction_supposee_de_deux_noms), retirer_hyp(distinction_supposee), hypotheses).
mut(t2m35, sc(d2_meme_dans_la_classe_distinction_possible), retirer_hyp(negation_autre_designation), hypotheses).   % une distinction seulement possible touche meme
mut(t2m36, sc(d6a_distinction_aux_alias_certains_pres), remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), documentaire(i_david_bis, i_goliath, bible, ['DAVID'], ['GOLIATH'])), contraintes).
mut(t2m38, cas(t2_03_jesus_monde_ouvert),        remplacer_lien(designation_par_cle('JESUS')), liens).         % la clé du nom n'est pas dans Ks
mut(t2m39, sc(s11_chaine_sans_ermite),           remplacer_lien(designation_chaine('PIERRE', [i_x, i_apotre])), liens).   % départ hors de Dom
mut(t2m40, sc(s11_chaine_sans_ermite),           remplacer_lien(designation_chaine('PIERRE', [i_apotre, i_x])), liens).   % arrivée hors des Cibles
mut(t2m41, cas(t2_01_jesus_christ),              remplacer_lien(designation('JESUS', i_christ, [[i_jesus, i_christ]])), liens).   % I0 hors de Dom
mut(t2m42, sc(d7_un_candidat_non_distinct),      remplacer_contrainte(hypothese, documentaire(i_david1, i_goliath, bible, ['DAVID'], ['GOLIATH'])), contraintes).   % un candidat non distinct
mut(t2m43, sc(s12_arrivee_proposee),             retirer_hyp(connaissance), hypotheses).                      % le fait d'arrivée est un fait cité
mut(t2m44, sc(s12_arrivee_proposee),             changer_fait(designe(en, 'CHRIST', i_christ), designe(en, 'MESSIAH', i_christ)), fondements).
mut(t2m37, sc(d6a_distinction_aux_alias_certains_pres), remplacer_contrainte(documentaire(i_david, i_goliath, bible, ['DAVID'], ['GOLIATH']), hypothese), contraintes).

% les altérations
muter(retirer_hyp(F), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    exclude(hyp_de(F), Hs, Hs2), Hs2 \== Hs.
muter(changer_nature(F, N2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    partition(hyp_de(F), Hs, Hsf, Hsr), Hsf \== [],
    findall(hyp(N2, C), member(hyp(_, C), Hsf), Hsg), append(Hsr, Hsg, Hs1), sort(Hs1, Hs2).
muter(changer_nature_de(N1, N2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N1, C), Hs, Hs1), sort([hyp(N2, C)|Hs1], Hs2).
muter(ajouter_hyp(H), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :- sort([H|Hs], Hs2).
muter(remplacer_lien(L), preuve(I, V, R, S, [j(C, A, appui(As, E, P, _))|Js], Hs), preuve(I, V, R, S, [j(C, A, appui(As, E, P, L))|Js], Hs)).
muter(remplacer_lien_de(Ass, L), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, appui(Ass, E, P, _)), Js, j(C, A, appui(Ass, E, P, L)), Js2).
muter(remplacer_contrainte(J1, J2), preuve(I, V, R, S, Js, Hs), preuve(I, V, R, S, Js2, Hs)) :-
    select(j(C, A, contrainte(J1)), Js, j(C, A, contrainte(J2)), Js2).
muter(changer_fait(F1, F2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, connaissance(F1, P, C)), Hs, Hs1), sort([hyp(N, connaissance(F2, P, C))|Hs1], Hs2).
muter(changer_provenance(P1, P2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, connaissance(F, P1, C)), Hs, Hs1), sort([hyp(N, connaissance(F, P2, C))|Hs1], Hs2).
muter(changer_conditions(C1, C2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, connaissance(F, P, C1)), Hs, Hs1), sort([hyp(N, connaissance(F, P, C2))|Hs1], Hs2).
muter(et(Ms), P, P2) :- foldl([M, A, B]>>muter(M, A, B), Ms, P, P2).
hyp_de(F, hyp(_, C)) :- functor(C, F, _).

:- begin_tests(t2_verificateur_mutations).

test(le_banc_est_complet) :-                                   % chaque catégorie de mutation de la tâche a au moins une mutation
    forall(member(Id, [t2m01, t2m03, t2m05, t2m07, t2m09, t2m11, t2m13, t2m17, t2m29, t2m33, t2m35]), mut(Id, _, _, _)).

% le témoin : la preuve non mutée de chaque scénario d'une mutation est acceptée
test(temoins_acceptes, [forall(mut(_, Spec, _, _))]) :-
    preuve_de(Spec, K, G, Q, LQ, P),
    ver(K, G, Q, LQ, P, V),
    (   V == accepte -> true ; format(user_error, "témoin ~q : ~q~n", [Spec, V]), fail ).

test(mutation_rejetee, [forall(mut(Id, _, _, _))]) :-
    mut(Id, Spec, Alt, Ctl),
    preuve_de(Spec, K, G, Q, LQ, P),
    (   muter(Alt, P, P2) -> true ; format(user_error, "~w : la mutation ne s'applique pas~n", [Id]), fail ),
    (   P2 \== P -> true ; format(user_error, "~w : la mutation ne change pas la preuve~n", [Id]), fail ),
    ver(K, G, Q, LQ, P2, V),
    (   rejetee_par(V, Ctl) -> true ; format(user_error, "~w : verdict ~q, raison attendue ~w~n", [Id, V, Ctl]), fail ).

% la distinction supposée suppose qu'aucun candidat n'est relié (d8) : la preuve forgée avec cette distinction est rejetée
test(distinction_supposee_forgee_candidats_relies_rejetee) :-
    sc_k_g(d8_distinction_supposee_refusee_candidats_relies, K, G, Q, LQ),
    Js = [j([1], nom(v(x), ['DAVID']), appui(n1, e1, p_2, designation_par_cle('DAVID'))),
          j([2], nom(v(y), ['DAWID']), appui(n2, e2, p_4, designation_par_cle('DAWID'))),
          j([3], distincts(v(x), v(y)), contrainte(hypothese))],
    Hs = [hyp(designation, designation_supposee(n1, 'DAVID', ['DAVID'])), hyp(designation, designation_supposee(n2, 'DAWID', ['DAWID'])),
          hyp(identite, distinction_supposee(v(x), v(y), ['DAVID'], ['DAWID']))],
    forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, contraintes).

% INC-5 : deux designation_supposee d'une même classe dont les candidats retenus n'ont aucun individu relié
js_inc5([j([1], nom(v(x), ['ABELX']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
         j([2], nom(v(x), ['CAINX']), appui(n2, e1, p_3, designation('CAIN', i_cain, [[i_cain]])))]).
hs_inc5([hyp(designation, designation_supposee(n1, 'ABEL', ['ABELX'])), hyp(designation, designation_supposee(n2, 'CAIN', ['CAINX']))]).
test(inc5_violee_rejetee) :-
    sc_k_g(d4a_inc5_deux_designations_supposees_sans_individu_commun, K, G, Q, LQ),
    js_inc5(Js), hs_inc5(Hs), forger(K, G, en, en, [v(x)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), V == rejete([incompatibilites]).
test(inc5_temoin_individus_relies_par_alias_accepte) :-
    sc_k_g(d4c_inc5_individus_relies_par_alias, K, G, Q, LQ),
    js_inc5(Js), hs_inc5(Hs), forger(K, G, en, en, [v(x)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), V == accepte.
% INC-6 : deux classes tenues pour distinctes dont les désignations supposées ne retiennent qu'un même individu
js_inc6(Iy, [j([1], nom(v(x), ['A']), appui(n1, e1, p_2, designation('A', i_u, [[i_u]]))),
             j([2], nom(v(y), ['B']), appui(n2, e2, p_4, designation('B', Iy, [[Iy]]))),
             j([3], distincts(v(x), v(y)), contrainte(hypothese))]).
hs_inc6([hyp(designation, designation_supposee(n1, 'A', ['A'])), hyp(designation, designation_supposee(n2, 'B', ['B'])),
         hyp(identite, distinction_supposee(v(x), v(y), ['A'], ['B']))]).
g_inc6(G) :- graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), entite(e2, homme, p_3), nom(n2, e2, b, p_4)], G).
q_inc6(requete(q, et([nom(v(x), ['A']), nom(v(y), ['B']), distincts(v(x), v(y))]))).
test(inc6_violee_rejetee) :-
    k_t2(u2c, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_u))], K), g_inc6(G), q_inc6(Q),
    js_inc6(i_u, Js), hs_inc6(Hs), forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P),
    ver(K, G, Q, en, P, V), rejetee_par(V, incompatibilites).
test(inc6_temoin_deux_individus_accepte) :-
    k_t2(u2i, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_w))], K), g_inc6(G), q_inc6(Q),
    js_inc6(i_w, Js), hs_inc6(Hs), forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P),
    ver(K, G, Q, en, P, V), V == accepte.
test(inc6_individus_relies_par_alias_rejetee) :-
    k_t2(u2a, [att(designe(en, 'A', i_u)), att(designe(en, 'B', i_w)), att(alias(i_w, i_u))], K), g_inc6(G), q_inc6(Q),
    js_inc6(i_w, Js), hs_inc6(Hs), forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P),
    ver(K, G, Q, en, P, V), rejetee_par(V, incompatibilites).

% INC-4 sur un nom : l'alias proposé, tenu pour vrai, ferait nier l'atome de façon certaine
test(inc4_un_alias_propose_tenu_pour_vrai_nie_l_atome) :-
    sc_k_g(n7_inc4_alias_suppose_vrai_nie_l_atome, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['CHRIST']), appui(n1, e1, p_2, designation('JESUS', i_jesus, [[i_jesus, i_christ]])))],
    Hs = [hyp(connaissance_non_attestee, connaissance(alias(i_jesus, i_christ), prov(essai), conditions(toutes, essai))),
          hyp(designation, negation_autre_designation(nom(e1, ['CHRIST']))),
          hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))],
    forger(K, G, en, en, [v(x)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V),
    % REQUALIFIÉ (arbitrage de la tranche 2, E1, § 6 « La prémisse d'un appui de nom » et § 5 V6). Ancien attendu : V == rejete([incompatibilites])
    % seule. Ici la désignation de JESUS est close : « Jesus » nié touche certainement la clé JESUS, la prémisse nom(e1,[JESUS]) est niée de
    % façon certaine (pas_d_appui_negatif), et la négation JESUS n'est plus une négation possible (hypotheses). INC-4 reste violée et
    % `incompatibilites` est donnée « même quand un autre contrôle échoue aussi ».
    rejetee_par(V, incompatibilites), rejetee_par(V, pas_d_appui_negatif).

% V7 : une négation certaine d'un nom est un appui négatif
test(appui_negatif_certain_rejete) :-
    sc_k_g(n2_negation_certaine_par_alias, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['CHRIST']), appui(n1, e1, p_2, designation('CHRIST', i_christ, [[i_christ]])))],
    forger(K, G, en, en, [v(x)-e1], Js, [], P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, pas_d_appui_negatif).
test(appui_negatif_meme_forme_rejete) :-                      % la prémisse d'un appui de nom niée par la même forme d'origine
    sc_k_g(n4_premisse_niee_par_la_meme_forme, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['JESUS']), appui(n1, e1, p_2, designation_par_cle('JESUS')))],
    Hs = [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS']))],
    forger(K, G, en, en, [v(x)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, pas_d_appui_negatif).

% `meme` dans une classe que K dit une et deux : la contrainte n'est pas justifiée (la preuve d'une classe où la distinction n'est
% que possible, présentée avec un K où elle est certaine)
test(meme_refute_par_une_distinction_documentaire_certaine) :-
    preuve_de(sc(d2_meme_dans_la_classe_distinction_possible), _, G, Q, LQ, preuve(I, [N, _, graphe(H), L], R, S, J, Hs)),
    sc_k_g(d3_meme_dans_la_classe_distinction_certaine, K3, G3, _, _), G3 == G,
    K3:version(Vk), P = preuve(I, [N, connaissances(Vk), graphe(H), L], R, S, J, Hs),
    ver(K3, G, Q, LQ, P, V), rejetee_par(V, contraintes).
% une distinction seulement possible ne réfute rien : la preuve d'un meme est acceptée sous negation_autre_designation(meme(X, Y))
test(meme_sous_une_distinction_seulement_possible_accepte) :-
    preuve_de(sc(d2_meme_dans_la_classe_distinction_possible), K, G, Q, LQ, P),
    P = preuve(_, _, _, _, Js, Hs), memberchk(j(_, meme(_, _), contrainte(egalite)), Js),
    Hs == [hyp(designation, negation_autre_designation(meme(v(x), v(y))))],
    ver(K, G, Q, LQ, P, accepte).
% la distinction documentaire du graphe d1a, présentée pour le graphe d1b (D26 : un nom porté par l'autre classe)
test(documentaire_refusee_par_d26) :-
    preuve_de(sc(d1a_dg_distincts), _, _, _, _, preuve(I, [N, _, graphe(_), L], R, S, J, Hs)),
    sc_k_g(d1b_d26_un_nom_porte_par_l_autre, K, G, Q, LQ),
    K:version(Vk), msort(G, Gs), variant_sha1(Gs, H),
    P = preuve(I, [N, connaissances(Vk), graphe(H), L], R, S, J, Hs),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, contraintes).
% la distinction documentaire sans désignation close (d5 : désignations ouvertes)
test(documentaire_sans_designation_close_rejetee) :-
    sc_k_g(d5_distinction_supposee_de_deux_noms, K, G, Q, LQ),
    Js = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation_par_cle('ABEL'))),
          j([2], nom(v(y), ['CAIN']), appui(n2, e2, p_4, designation_par_cle('CAIN'))),
          j([3], distincts(v(x), v(y)), contrainte(documentaire(i_abel, i_cain, bible, ['ABEL'], ['CAIN'])))],   % (B1, 14/12 : forme documentaire/5 ; ancien : documentaire(i_abel, i_cain, bible))
    Hs = [hyp(designation, designation_supposee(n1, 'ABEL', ['ABEL'])), hyp(designation, designation_supposee(n2, 'CAIN', ['CAIN']))],
    forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), V == rejete([contraintes]).

% V4 : le fondement d'un fait cité est unique
test(fondement_multiple_d_un_alias_rejete) :-
    preuve_de(sc(s1_chaine_deux_pas_pas_inverse), K, G, Q, LQ, P),
    assertz(K:fondement(alias(i_simon, i_cephas), postulat(p, prov(essai)))),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, fondements).
test(fondement_absent_d_un_designe_rejete) :-
    preuve_de(sc(s1_chaine_deux_pas_pas_inverse), K, G, Q, LQ, P),
    retractall(K:fondement(designe(fr, 'SIMON', i_simon), _)),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, fondements).
test(fondement_absent_d_une_exhaustivite_de_designation_rejete) :-
    preuve_de(sc(s4_exhaustif_postulat_certain), K, G, Q, LQ, P),
    retractall(K:fondement(exhaustif(designe(fr, 'JESUS')), _)),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, fondements).

% K change : la preuve n'est plus valable (versions), et le même K sans l'alias (liens)
test(preuve_presentee_avec_un_k_sans_alias_rejetee) :-
    preuve_de(sc(s1_chaine_deux_pas_pas_inverse), K, G, Q, LQ, P),
    retractall(K:alias(i_simon, i_cephas)),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, liens).
test(preuve_presentee_avec_une_exhaustivite_de_moins_rejetee) :-    % une désignation close devient ouverte : l'hypothèse manque
    preuve_de(sc(s4_exhaustif_postulat_certain), K, G, Q, LQ, P),
    retractall(K:exhaustif(designe(fr, 'JESUS'))),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, hypotheses).

:- end_tests(t2_verificateur_mutations).

% =====================================================================================================================
% L'arbitrage de la tranche 2 (docs/NOYAU_0_4.md, « Arbitrage de la tranche 2 », § 6 réécrit, § 5 V6) : les attendus viennent du contrat
% =====================================================================================================================

:- begin_tests(t2_arbitrage).

% E1 : la prémisse d'un appui de nom, niée de façon certaine par K, ne certifie rien : une preuve qui s'en sert est rejetée (V7)
test(e1_premisse_niee_par_k_rejetee) :-
    sc_k_g(e1a_premisse_niee_par_k_liste, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['JESUS', 'BARABBAS']), appui(n1, e1, p_2, designation('JESUS', i_jesus, [[i_jesus]])))],
    forger(K, G, en, en, [v(x)-e1], Js, [], P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, pas_d_appui_negatif).
% négatif : la prémisse seulement possiblement niée se prouve sous negation_autre_designation, et la preuve est acceptée
test(e1_premisse_possiblement_niee_acceptee) :-
    sc_k_g(e1d_premisse_possiblement_niee, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['JESUS', 'BARABBAS']), appui(n1, e1, p_2, designation('JESUS', i_jesus, [[i_jesus]])))],
    Hs = [hyp(designation, negation_autre_designation(nom(e1, ['JESUS'])))],
    forger(K, G, en, en, [v(x)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), V == accepte.
% limite : la même preuve sans l'hypothèse de négation possible manque une hypothèse (G2)
test(e1_premisse_possiblement_niee_sans_l_hypothese_rejetee) :-
    sc_k_g(e1d_premisse_possiblement_niee, K, G, Q, LQ),
    Js = [j([], nom(v(x), ['JESUS', 'BARABBAS']), appui(n1, e1, p_2, designation('JESUS', i_jesus, [[i_jesus]])))],
    forger(K, G, en, en, [v(x)-e1], Js, [], P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, hypotheses).

% A : une liste partiellement niée sur K vide n'a aucune negation_autre_designation : en ajouter une est une hypothèse en trop
test(a_liste_partiellement_niee_hypothese_en_trop_rejetee) :-
    sc_k_g(a3_liste_partiellement_niee_k_vide, K, G, Q, LQ),
    Js = [j([], nom(v(y), ['DEUX', 'TROIS']), appui(n2, e1, p_3, designation_par_cle('DEUX')))],
    Hs = [hyp(designation, designation_supposee(n2, 'DEUX', ['DEUX'])),
          hyp(designation, negation_autre_designation(nom(e1, ['DEUX'])))],
    forger(K, G, en, en, [v(y)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, hypotheses).
test(a_liste_partiellement_niee_preuve_exacte_acceptee) :-
    sc_k_g(a3_liste_partiellement_niee_k_vide, K, G, Q, LQ),
    Js = [j([], nom(v(y), ['DEUX', 'TROIS']), appui(n2, e1, p_3, designation_par_cle('DEUX')))],
    Hs = [hyp(designation, designation_supposee(n2, 'DEUX', ['DEUX']))],
    forger(K, G, en, en, [v(y)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), V == accepte.

% F : INV-K5 est une précondition de K ; le vérificateur rejette avec la raison `fondements`
t2v_k5_faits(Fs) :- Fs = [att(designe(fr, 'X1', i_a)), att(designe(fr, 'Y1', i_b)), att(alias(i_a, i_b))].
test(inv_k5_k_viole_rejete_par_fondements) :-
    t2v_k5_faits(F0), g_k5(G), Q = requete(q, nom(v(x), ['Y1'])),
    Js = [j([], nom(v(x), ['Y1']), appui(n1, e1, p_2, designation('X1', i_a, [[i_a, i_b]])))],
    Hs = [hyp(designation, designation_supposee(n1, 'X1', ['Y1']))],
    k_t2(k5_sain, F0, Ks), forger(Ks, G, fr, fr, [v(x)-e1], Js, Hs, Ps), ver(Ks, G, Q, fr, Ps, accepte),      % témoin : K sain
    k_t2(k5_viole, [att(distincts(i_a, i_b, src))|F0], Kv), forger(Kv, G, fr, fr, [v(x)-e1], Js, Hs, Pv),
    ver(Kv, G, Q, fr, Pv, V), rejetee_par(V, fondements).
% limite : un alias seulement proposé, ou une distinction seulement proposée, n'est pas certain : K admis
test(inv_k5_non_certain_admis) :-
    g_k5(G), Q = requete(q, nom(v(x), ['Y1'])),
    forall(member(Nom-Fs, [k5_alias_prop-[att(designe(fr, 'X1', i_a)), att(designe(fr, 'Y1', i_b)), prop(alias(i_a, i_b)), att(distincts(i_a, i_b, src))],
                           k5_dist_prop-[att(designe(fr, 'X1', i_a)), att(designe(fr, 'Y1', i_b)), att(alias(i_a, i_b)), prop(distincts(i_a, i_b, src))]]),
           (   k_t2(Nom, Fs, K), t2v_preuve_k5(Nom, K, G, Q, P),
               ver(K, G, Q, fr, P, V), \+ rejetee_par(V, fondements) )).
% REQUALIFIÉ (B4, 14/12 : INC-4 étendue). ANCIEN : la preuve était prise par preuves_reference(K, G, Q, [langue_requete(fr)], [P|_]) pour les deux K.
% Pour k5_alias_prop (alias proposé, distincts attesté entre les mêmes individus), la preuve par l'alias est désormais incompatible : la référence
% n'en rend plus. Elle est forgée à la main (chaîne [i_a, i_b], hypothèse de connaissance de l'alias) ; le vérificateur la rejette par V6, mais l'objet
% du test, « K est admis par INV-K5 » (aucun rejet `fondements`), est inchangé.
t2v_preuve_k5(k5_alias_prop, K, G, _, P) :- !,
    Js = [j([], nom(v(x), ['Y1']), appui(n1, e1, p_2, designation('X1', i_a, [[i_a, i_b]])))],
    Hs = [hyp(connaissance_non_attestee, connaissance(alias(i_a, i_b), prov(essai), conditions(toutes, essai)))],
    forger(K, G, fr, fr, [v(x)-e1], Js, Hs, P).
t2v_preuve_k5(_, K, G, Q, P) :- preuves_reference(K, G, Q, [langue_requete(fr)], [P|_]).
g_k5(G) :- graphe_du_cas(fr, [entite(e1, homme, p_1), nom(n1, e1, x1, p_2)], G).

% C : deux preuves de mêmes hypothèses et de liens différents (par la clé, ou une désignation) reçoivent la même décision sur INC-5
test(inc5_meme_decision_quel_que_soit_le_lien_violation) :-
    sc_k_g(d4a2_inc5_la_cle_ne_retient_aucun_individu, K, G, Q, LQ),
    Hs = [hyp(designation, designation_supposee(n1, 'ABEL', ['ABEL'])), hyp(designation, designation_supposee(n2, 'CAIN', ['CAIN']))],
    Ja = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation_par_cle('ABEL'))),
          j([2], nom(v(x), ['CAIN']), appui(n2, e1, p_3, designation_par_cle('CAIN')))],
    Jb = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
          j([2], nom(v(x), ['CAIN']), appui(n2, e1, p_3, designation('CAIN', i_cain, [[i_cain]])))],
    forger(K, G, en, en, [v(x)-e1], Ja, Hs, Pa), forger(K, G, en, en, [v(x)-e1], Jb, Hs, Pb),
    ver(K, G, Q, LQ, Pa, Va), ver(K, G, Q, LQ, Pb, Vb),
    rejetee_par(Va, incompatibilites), rejetee_par(Vb, incompatibilites).
test(inc5_meme_decision_quel_que_soit_le_lien_compatibles) :-
    k(jc_ouvert_alias, Fs), k_t2(jc_ouvert_alias, Fs, K),
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2), nom(n2, e1, christ, p_3)], G),
    Q = requete(q, et([nom(v(x), ['JESUS']), nom(v(x), ['CHRIST'])])),
    Hs = [hyp(designation, designation_supposee(n1, 'JESUS', ['JESUS'])), hyp(designation, designation_supposee(n2, 'CHRIST', ['CHRIST']))],
    Ja = [j([1], nom(v(x), ['JESUS']), appui(n1, e1, p_2, designation_par_cle('JESUS'))),
          j([2], nom(v(x), ['CHRIST']), appui(n2, e1, p_3, designation_par_cle('CHRIST')))],
    Jb = [j([1], nom(v(x), ['JESUS']), appui(n1, e1, p_2, designation('JESUS', i_j, [[i_j]]))),
          j([2], nom(v(x), ['CHRIST']), appui(n2, e1, p_3, designation('CHRIST', i_c, [[i_c]])))],
    forger(K, G, en, en, [v(x)-e1], Ja, Hs, Pa), forger(K, G, en, en, [v(x)-e1], Jb, Hs, Pb),
    ver(K, G, Q, en, Pa, Va), ver(K, G, Q, en, Pb, Vb),
    \+ rejetee_par(Va, incompatibilites), \+ rejetee_par(Vb, incompatibilites).

% C : INC-6 par intersection des composantes. A suppose {i1, i2} puis {i2}, B suppose {i2} : A et B sont forcés sur i2 alors que la preuve
% les tient pour distincts (la lecture « union » ne le voit pas). B suppose {i3} : aucune violation. B suppose {i1} : A est forcé sur i2, B sur
% i1, deux composantes : aucune violation.
g_inc6_inter(G) :-
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, p, p_2), nom(n2, e1, q, p_3), entite(e2, homme, p_4), nom(n3, e2, s, p_5)], G).
q_inc6_inter(requete(q, et([nom(v(x), ['P']), nom(v(x), ['Q']), nom(v(y), ['S']), distincts(v(x), v(y))]))).
t2v_subst(Old, New, T0, T) :-
    (   T0 == Old -> T = New
    ;   compound(T0) -> T0 =.. [F|As0], maplist(t2v_subst(Old, New), As0, As), T =.. [F|As]
    ;   T = T0 ).
inc6_inter_preuve(KB, K, G, Q, P) :-
    k(inc6_inter, F0), k_t2(inc6_inter, F0, K0), g_inc6_inter(G), q_inc6_inter(Q),
    preuves_reference(K0, G, Q, [langue_requete(en)], [preuve(I, [N, _, Gr, L], R, S, J0, H0)|_]),
    k(KB, FB), k_t2(KB, FB, K), K:version(Vk),
    (   KB == inc6_inter -> J = J0
    ;   KB == inc6_inter_i2 -> t2v_subst(i3, i2, J0, J)
    ;   KB == inc6_inter_i1 -> t2v_subst(i3, i1, J0, J)
    ),
    P = preuve(I, [N, connaissances(Vk), Gr, L], R, S, J, H0).
test(inc6_intersection_violee_rejetee) :-
    inc6_inter_preuve(inc6_inter_i2, K, G, Q, P),
    ver(K, G, Q, en, P, V), rejetee_par(V, incompatibilites).
test(inc6_temoin_b_suppose_i3_accepte) :-
    inc6_inter_preuve(inc6_inter, K, G, Q, P),
    ver(K, G, Q, en, P, V), V == accepte.
test(inc6_deux_composantes_pas_de_violation) :-
    inc6_inter_preuve(inc6_inter_i1, K, G, Q, P),
    ver(K, G, Q, en, P, V), \+ rejetee_par(V, incompatibilites).

% INC-6 étendue (§ 6, « Arbitrage de la tranche 2, suite ») : la contrainte distincts n'est justifiée NI par documentaire NI par distinction_supposee
% (distinction établie par le texte) ; les appuis sont à désignation close (aucune designation_supposee) : une preuve forgée est rejetée
test(inc6_etendue_d1b_preuve_forgee_rejetee) :-
    sc_k_g(d1b_identite_close_et_distinction, K, G, Q, LQ),
    Js = [j([1], nom(v(x), ['SAUL']), appui(n1, e1, p_2, designation('SAUL', i_s, [[i_s]]))),
          j([2], nom(v(y), ['SAUL']), appui(n2, e2, p_4, designation('SAUL', i_s, [[i_s]]))),
          j([3], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2))))],
    forger(K, G, en, en, [v(x)-e1, v(y)-e2], Js, [], P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, incompatibilites).
% limite : deux individus clos sous Saul : la preuve du moteur de référence est acceptée, sans incompatibilité (deux composantes)
test(inc6_etendue_deux_individus_clos_preuve_acceptee) :-
    preuve_de(sc(d1b_deux_individus_clos), K, G, Q, LQ, P), ver(K, G, Q, LQ, P, V), V == accepte.

% c4473a2 : INC-5 porte sur tous les appuis de nom ; deux appuis à désignation close vers deux individus sans lien : preuve forgée rejetée
test(d4b_preuve_forgee_rejetee) :-
    sc_k_g(d4b_inc5_designations_closes_pas_de_designation_supposee, K, G, Q, LQ),
    Js = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
          j([2], nom(v(x), ['CAIN']), appui(n2, e1, p_3, designation('CAIN', i_cain, [[i_cain]])))],
    forger(K, G, en, en, [v(x)-e1], Js, [], P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, incompatibilites).
test(d2_ancien_scenario_preuve_forgee_rejetee) :-
    sc_k_g(d2_ancien_inc5_designations_closes_sans_lien, K, G, Q, LQ),
    Js = [j([1], nom(v(x), ['ABEL']), appui(n1, e1, p_2, designation('ABEL', i_abel, [[i_abel]]))),
          j([2], nom(v(y), ['CAIN']), appui(n2, e1, p_3, designation('CAIN', i_cain, [[i_cain]]))),
          j([3], meme(v(x), v(y)), contrainte(egalite))],
    Hs = [hyp(designation, negation_autre_designation(meme(v(x), v(y))))],
    forger(K, G, en, en, [v(x)-e1, v(y)-e1], Js, Hs, P),
    ver(K, G, Q, LQ, P, V), rejetee_par(V, incompatibilites).

% V3 (§ 5, « Arbitrage de la tranche 2, suite ») : pour nom(X, Ks), le lien est valable s'il existe UNE clé Kq pour laquelle le lien, Cibles = Dom(LQ, Kq),
% les hypothèses exactes et les négations conviennent toutes ensemble. Deux clés qui satisferaient chacune un contrôle séparément, aucune tous : rejet.
v3_graphe(G) :- graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2)], G).
v3_q(requete(q, nom(v(x), ['P', 'Q']))).
v3_lien_p(designation('A', i_a, [[i_a]])).
v3_lien_q(designation('A', i_a, [[i_a, i_b]])).
v3_hyps_p([hyp(designation, designation_supposee(n1, 'A', ['P']))]).
v3_hyps_q([hyp(designation, designation_supposee(n1, 'A', ['Q'])),
           hyp(connaissance_non_attestee, connaissance(alias(i_a, i_b), prov(essai), conditions(toutes, essai)))]).
v3_preuve(Lien, Hs, K, G, Q, P) :-
    k(v3_mix, F), k_t2(v3_mix, F, K), v3_graphe(G), v3_q(Q),
    forger(K, G, en, en, [v(x)-e1], [j([], nom(v(x), ['P', 'Q']), appui(n1, e1, p_2, Lien))], Hs, P).
% témoins : chacune des deux clés, prise entièrement, est acceptée
test(v3_une_cle_entiere_acceptee) :-
    forall(member(Lien-Hs, [designation('A', i_a, [[i_a]])-[hyp(designation, designation_supposee(n1, 'A', ['P']))],
                            designation('A', i_a, [[i_a, i_b]])-[hyp(designation, designation_supposee(n1, 'A', ['Q'])),
                                 hyp(connaissance_non_attestee, connaissance(alias(i_a, i_b), prov(essai), conditions(toutes, essai)))]]),
           ( v3_preuve(Lien, Hs, K, G, Q, P), ver(K, G, Q, en, P, V), V == accepte )).
% le lien de la clé P avec les hypothèses de la clé Q, et le lien de la clé Q avec les hypothèses de la clé P : rejetés
test(v3_lien_d_une_cle_hypotheses_de_l_autre_rejete) :-
    v3_lien_p(LP), v3_hyps_q(HQ), v3_lien_q(LQ), v3_hyps_p(HP),
    forall(member(Lien-Hs, [LP-HQ, LQ-HP]),
           ( v3_preuve(Lien, Hs, K, G, Q, P), ver(K, G, Q, en, P, V), V = rejete(Rs), Rs \== [] )).
% négations : la clé P est certainement touchée par « p » nié (P clos sur i_a) ; la clé Q ne l'est pas. Le lien et les hypothèses de la clé Q sont acceptés
% (preuve du moteur de référence), le lien de la clé P avec les hypothèses de la clé Q est rejeté
test(v3_negation_certaine_de_la_cle_du_lien_rejete) :-
    k(v3_neg, F), k_t2(v3_neg, F, K),
    graphe_du_cas(en, [entite(e1, homme, p_1), nom(n1, e1, a, p_2), nom(n2, e1, p, p_3), neg(n2)], G), v3_q(Q),
    preuves_reference(K, G, Q, [langue_requete(en)], [P0|_]),
    ver(K, G, Q, en, P0, V0), V0 == accepte,
    P0 = preuve(I, Vs, R, S, [j(C, A, appui(As, E, Ps, Lien0))], Hs),
    Lien0 = designation('A', i_a, [[i_a, i_b]]),
    P = preuve(I, Vs, R, S, [j(C, A, appui(As, E, Ps, designation('A', i_a, [[i_a]])))], Hs),
    ver(K, G, Q, en, P, V), V = rejete(Rs), Rs \== [].

:- end_tests(t2_arbitrage).
