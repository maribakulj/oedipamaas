/*  Les cas exécutables de NOYAU 0.4 (CONTRAT_NOYAU_0_4.md). Données seulement : les attendus sont écrits d'après le
    contrat, à la main, avant toute implémentation. À charger par le banc tests/plunit/test_noyau_04.pl, qui fournit le
    harnais décrit ci-dessous.

    HARNAIS (à écrire par l'implémentation, une fois) :
    1. K. k04(Nom, Faits) ; Faits : att(F) | prop(F) | cont(F) | post(Id, F). Le constructeur fait un module qui exporte
       sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2, et selon la
       tranche alias/2 et distincts_documentes/3 (tranche 1 : aucun fait), designe/3, alias/2, distincts/3 (tranche 2) :
         - att(F)     fondement(F, attestee(prov(essai)))
         - prop(F)    fondement(F, hypothese(connaissance_non_attestee, prov(essai), conditions(L, essai)))
         - cont(F)    fondement(F, hypothese(connaissance_contestee, prov(essai, [j_essai_1, j_essai_2]), conditions(L, essai)))
         - post(I, F) fondement(F, postulat(I, prov(essai)))
         L est la langue du fait (sens/4, designe/3, exhaustif(sens(L,_,_)), exhaustif(designe(L,_))), sinon `toutes`.
         Un fait inclus(A,B) rend aussi sous(A,B) visible (INV-K2) ; son fondement est celui de inclus(A,B).
         concept(N) pour tout N cible d'un sens/4 ou argument d'un sous/inclus ; perimetre(essai) ;
         version(essai_0_4(Nom, Mode)) ; cle_de_nom(Nom, C) :- upcase_atom(Nom, C).
       k04_variante(Nom, Base, Retirer, Ajouter) : les faits de Base, moins Retirer, plus Ajouter.
       Mode attestees_seules : le constructeur retire les faits non certains ; pour chaque (L, Cat, W) dont un fait sens
       est retiré, il retire tous ses faits sens et son exhaustif (mot retenu, par langue) ; un inclus retiré retire son sous.
    2. Le graphe : comme tests/plunit/test_noyau_semantique.pl (marqueurs neg/1, mod/2, por/2, enon/2 ; qualificatifs
       par défaut : pos, affirme, represente, auteur), plus texte("x") et doc(LT, inconnu).
    3. L'appel : satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R), et de même le moteur de référence et l'oracle.
       Attendu : attendu(Statut, Hypotheses). Pour etablie et etablie_sous_hypotheses, chaque cas n'a qu'une solution
       certifiable, et Hypotheses est la liste triée de sa preuve ; sinon Hypotheses vaut sans_objet. Chaque preuve rendue
       est soumise à verificateur:verifier(K, G, Q, LQ, P, accepte).
    4. Les mutations : mutation04(Id, Cas, Alteration, Controle) : la preuve du cas, altérée, est rejetée, et Controle est
       parmi les raisons du rejet. forger_preuve(Justifications, Hypotheses) remplace les justifications et les hypothèses
       d'une preuve de forme 0.4 (versions et sigma ceux du cas : x = e1, y = e2), même quand le cas n'en a aucune.

    cas04(Id, Tranche, Garanties, K, Mode, LT, LQ, Faits, Requete, Attendu, Pourquoi)
*/
:- discontiguous k04/2, k04_variante/4, cas04/11.

% =================================================================================================================
% Tranche 1 : le K de base
% =================================================================================================================
k04(k1, [
    % félins ; « lion » polysémique en anglais (l'animal, le signe), monosémique et seulement proposé en français
    att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
    att(inclus(c_lionne,c_lion)), att(inclus(c_lion,c_felin)), att(inclus(c_felin,c_animal)),
    att(sens(en,n,lion,c_lion)), att(sens(en,n,lion,c_leo)), att(exhaustif(sens(en,n,lion))), att(inclus(c_leo,c_signe)),
    att(sens(en,n,feline,c_felin)), att(exhaustif(sens(en,n,feline))),
    att(sens(en,n,animal,c_animal)), att(exhaustif(sens(en,n,animal))),
    att(sens(en,n,tigress,c_tigresse)), att(inclus(c_tigresse,c_felin)),                 % inventaire non déclaré exhaustif
    att(sens(en,n,panther,c_panthere)), att(inclus(c_panthere,c_felin)), prop(exhaustif(sens(en,n,panther))),
    att(sens(en,n,cat,c_chat)), att(sens(en,n,cat,c_felin)), att(exhaustif(sens(en,n,cat))), att(inclus(c_chat,c_felin)),
    prop(sens(fr,n,lion,c_lion)),
    att(sens(fr,n,felin,c_felin)), att(exhaustif(sens(fr,n,felin))),
    att(sens(fr,n,animal,c_animal)), att(exhaustif(sens(fr,n,animal))),
    % homographes français / anglais
    att(sens(en,n,chair,c_chaise)), att(exhaustif(sens(en,n,chair))), att(inclus(c_chaise,c_siege)), att(inclus(c_siege,c_meuble)),
    att(sens(en,n,furniture,c_meuble)), att(exhaustif(sens(en,n,furniture))),
    att(sens(fr,n,chair,c_chair_viande)), att(exhaustif(sens(fr,n,chair))), att(inclus(c_chair_viande,c_matiere)),
    att(sens(en,n,coin,c_piece)), att(exhaustif(sens(en,n,coin))),
    att(sens(fr,n,coin,c_coin_angle)), att(sens(fr,n,coin,c_coin_outil)), att(exhaustif(sens(fr,n,coin))),
    att(inclus(c_coin_angle,c_angle)),
    att(sens(fr,n,angle,c_angle)), att(exhaustif(sens(fr,n,angle))),
    att(sens(en,n,pain,c_douleur)), att(exhaustif(sens(en,n,pain))),
    att(sens(fr,n,pain,c_pain_aliment)), att(exhaustif(sens(fr,n,pain))),
    att(sens(en,n,loaf,c_miche)), att(exhaustif(sens(en,n,loaf))), att(inclus(c_miche,c_pain_aliment)),
    % « dragon » (fr) : un sens attesté, un sens proposé ; « agneau » (fr) : de même
    att(sens(fr,n,dragon,c_dragon_monstre)), prop(sens(fr,n,dragon,c_dragon_soldat)),
    att(inclus(c_dragon_monstre,c_monstre)), att(inclus(c_dragon_soldat,c_soldat)),
    att(sens(fr,n,monstre,c_monstre)), att(exhaustif(sens(fr,n,monstre))),
    att(sens(fr,n,soldat,c_soldat)), att(exhaustif(sens(fr,n,soldat))),
    att(sens(fr,n,agneau,c_agneau_animal)), prop(sens(fr,n,agneau,c_agneau_viande)),
    att(inclus(c_agneau_animal,c_mouton)), att(inclus(c_mouton,c_animal)), att(inclus(c_agneau_viande,c_viande)),
    att(sens(fr,n,viande,c_viande)), att(exhaustif(sens(fr,n,viande))),
    att(sens(fr,n,agnelet,c_agnelet)), att(exhaustif(sens(fr,n,agnelet))), att(inclus(c_agnelet,c_agneau_animal)),
    % des chaînes avec un pas non certain : au milieu (basilisk), au début (wyvern), contesté (griffin)
    att(sens(en,n,basilisk,c_basilic)), att(exhaustif(sens(en,n,basilisk))), att(inclus(c_basilic,c_reptile_fabuleux)),
    prop(inclus(c_reptile_fabuleux,c_dragon_monstre)),
    att(sens(en,n,monster,c_monstre)), att(exhaustif(sens(en,n,monster))),
    att(sens(en,n,dragon,c_dragon_monstre)), att(exhaustif(sens(en,n,dragon))),
    att(sens(en,n,wyvern,c_wyvern)), att(exhaustif(sens(en,n,wyvern))), prop(inclus(c_wyvern,c_dragon_monstre)),
    att(sens(en,n,griffin,c_griffon)), att(exhaustif(sens(en,n,griffin))), cont(inclus(c_griffon,c_monstre)),
    % « bat » : deux sens, chacun au-dessus d'un mot du texte (INC-3)
    att(sens(en,n,bat,c_chauve_souris)), att(sens(en,n,bat,c_batte)), att(exhaustif(sens(en,n,bat))),
    att(sens(en,n,pipistrelle,c_pipistrelle)), att(exhaustif(sens(en,n,pipistrelle))), att(inclus(c_pipistrelle,c_chauve_souris)),
    att(sens(en,n,cricket_bat,c_batte_cricket)), att(exhaustif(sens(en,n,cricket_bat))), att(inclus(c_batte_cricket,c_batte))
]).
k04_variante(k1_agneau_clos, k1, [prop(sens(fr,n,agneau,c_agneau_viande))], [att(exhaustif(sens(fr,n,agneau)))]).
k04_variante(k1_bat_ouvert, k1, [att(exhaustif(sens(en,n,bat)))], []).

% --- G1, et l'exhaustivité (P5) ------------------------------------------------------------------------------------
cas04(c01_lionne_exhaustive, 1, [g1, p5], k1, complet, en, en,
      [entite(e1, lioness, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'un seul sens, attesté, inventaire attesté exhaustif, chaîne attestée : aucune hypothèse').
cas04(c02_tigresse_inventaire_ouvert, 1, [g1, p5], k1, complet, en, en,
      [entite(e1, tigress, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, tigress))]),
      'tous les sens connus atteignent le type, mais rien ne dit que l inventaire est complet').
cas04(c03_panthere_exhaustivite_proposee, 1, [g1, p5], k1, complet, en, en,
      [entite(e1, panther, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en,n,panther)), prov(essai), conditions(en, essai)))]),
      'une exhaustivité seulement proposée est une hypothèse de connaissance, avec sa provenance').
cas04(c29_negation_exhaustive_ecarte, 1, [p5], k1, complet, en, en,
      [entite(e1, lioness, p_1), neg(e1)], requete(q, type(v(x), c_lionne)),
      attendu(ecartee, sans_objet),
      'pas de lionne : inventaire exhaustif attesté, la négation est certaine (refutation de x = e1, fondement auteur)').
cas04(c30_negation_non_exhaustive, 1, [p5, g3], k1, complet, en, en,
      [entite(e1, tigress, p_1), neg(e1)], requete(q, type(v(x), c_tigresse)),
      attendu(inconnue, sans_objet),
      'pas de tigresse : inventaire non déclaré exhaustif, la négation n est que possible et n écarte rien').

% --- « lion » ; les mots français (P8, P2) -------------------------------------------------------------------------
cas04(c04_lion_anglais_polyseme, 1, [d30], k1, complet, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, lion, feline))]),
      'le sens Leo n atteint pas félin : R2, sens témoin c_lion').
cas04(c05_lion_francais_complet, 1, [g1, p8, p4], k1, complet, fr, fr,
      [entite(e1, lion, p_1)], requete(q, type(v(x), felin)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(sens(fr,n,lion,c_lion), prov(essai), conditions(fr, essai))),
               hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]),
      'le mot français devient utilisable, sous l hypothèse de sa lexicalisation proposée ; le sens Leo anglais ne compte pas').
cas04(c06_lion_francais_attestees_seules, 1, [p8], k1, attestees_seules, fr, fr,
      [entite(e1, lion, p_1)], requete(q, type(v(x), felin)),
      attendu(inconnue, sans_objet),
      'mode conservateur : le mot retenu n a aucun sens, repli mot(fr, lion), aucun lien').
cas04(c31_lexicalisation_proposee_cote_requete, 1, [g1, g2], k1, complet, en, fr,
      [entite(e1, lioness, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(sens(fr,n,lion,c_lion), prov(essai), conditions(fr, essai)))]),
      'le dernier fait du chemin, l appartenance de c_lion aux noeuds du type français lion, est proposé').

% --- Homographes interlinguistiques (P4) -----------------------------------------------------------------------------
cas04(c07_chair_homographe, 1, [p4], k1, complet, fr, en,
      [entite(e1, chair, p_1)], requete(q, type(v(x), chair)),
      attendu(inconnue, sans_objet),
      'la chair (fr) n est pas la chaise (en) : aucun pas de lexicalisation sans langue ne les relie').
cas04(c08_chair_anglais_monosemique, 1, [p4], k1, complet, en, en,
      [entite(e1, chair, p_1)], requete(q, type(v(x), furniture)),
      attendu(etablie, []),
      'le sens français de chair ne rend pas le mot anglais polysémique').
cas04(c09_coin_homographe, 1, [p4], k1, complet, fr, en,
      [entite(e1, coin, p_1)], requete(q, type(v(x), coin)),
      attendu(inconnue, sans_objet),
      'l angle (fr) n atteint pas la pièce de monnaie (en) ; en 0.3, par le lemme coin, il l atteignait').
cas04(c10_coin_francais_polyseme, 1, [d30], k1, complet, fr, fr,
      [entite(e1, coin, p_1)], requete(q, type(v(x), angle)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, coin, angle))]),
      'polysémie réelle, dans une seule langue').
cas04(c11_pain_negation_homographe, 1, [p4, g3], k1, complet, en, en,
      [entite(e1, loaf, p_1), entite(e2, pain, p_2), neg(e2)], requete(q, type(v(x), loaf)),
      attendu(etablie, []),
      'no pain (la douleur) ne nie pas le pain : aucune negation_autre_sens, comme en donnerait un inventaire mêlant les langues').
cas04(c12_piano_repli_d20, 1, [d20], k1, complet, fr, fr,
      [entite(e1, piano, p_1)], requete(q, type(v(x), piano)),
      attendu(etablie, []),
      'un mot sans sens dans K est son propre sens, dans sa langue (D20) : mot(fr, piano)').
cas04(c13_piano_repli_interlangue, 1, [p4, d20], k1, complet, fr, en,
      [entite(e1, piano, p_1)], requete(q, type(v(x), piano)),
      attendu(inconnue, sans_objet),
      'mot(fr, piano) et mot(en, piano) sont deux noeuds : D20 ne vaut pas d une langue à l autre').

% --- « dragon », « agneau » : un sens attesté, un sens proposé (P2) -------------------------------------------------
cas04(c14_dragon_sens_atteste, 1, [p2, g3], k1, complet, fr, fr,
      [entite(e1, dragon, p_1)], requete(q, type(v(x), monstre)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, sens_suppose(e1, dragon, monstre))]),
      'le sens proposé (dragon, soldat) ne rend pas inutilisable le sens attesté ; aucune hypothèse de connaissance').
cas04(c15_dragon_sens_propose, 1, [p2, g1], k1, complet, fr, fr,
      [entite(e1, dragon, p_1)], requete(q, type(v(x), soldat)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(sens(fr,n,dragon,c_dragon_soldat), prov(essai), conditions(fr, essai))),
               hyp(lecture_sens, sens_suppose(e1, dragon, soldat))]),
      'le statut de la connaissance (proposée) et l application à l occurrence (sens supposé) sont deux hypothèses').
cas04(c16_dragon_attestees_seules, 1, [p8], k1, attestees_seules, fr, fr,
      [entite(e1, dragon, p_1)], requete(q, type(v(x), monstre)),
      attendu(inconnue, sans_objet),
      'mode conservateur : un seul sens proposé retient tout le mot').
cas04(c17_agneau_negation_incertaine, 1, [g3], k1, complet, fr, fr,
      [entite(e1, agnelet, p_1), entite(e2, agneau, p_2), neg(e2)], requete(q, type(v(x), agnelet)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, negation_autre_sens(fr, type(e1, agnelet)))]),
      'pas d agneau : inventaire non exhaustif et un sens proposé, la négation n est que possible ; elle n écarte pas, elle rend conditionnel').
cas04(c18_agneau_negation_certaine, 1, [g3], k1_agneau_clos, complet, fr, fr,
      [entite(e1, agnelet, p_1), entite(e2, agneau, p_2), neg(e2)], requete(q, type(v(x), agnelet)),
      attendu(contradictoire, sans_objet),
      'contre-épreuve : un seul sens, attesté, inventaire attesté exhaustif : la négation est certaine (contradiction interne)').
cas04(c27_agneau_deux_lectures, 1, [g4], k1, complet, fr, fr,
      [entite(e1, agneau, p_1)], requete(q, et([type(v(x), animal), type(v(x), viande)])),
      attendu(non_certifiee, sans_objet),
      'INC-1 : une occurrence, un sens témoin ; aucun sens n atteint à la fois animal et viande').

% --- G2 : une hypothèse ne disparaît pas dans une chaîne ------------------------------------------------------------
cas04(c19_basilic_pas_propose_au_milieu, 1, [g2, g1], k1, complet, en, en,
      [entite(e1, basilisk, p_1)], requete(q, type(v(x), monster)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(inclus(c_reptile_fabuleux, c_dragon_monstre), prov(essai), conditions(toutes, essai)))]),
      'c_basilic -> c_reptile_fabuleux (attesté) -> c_dragon_monstre (proposé) -> c_monstre (attesté)').
cas04(c20_basilic_attestees_seules, 1, [g2], k1, attestees_seules, en, en,
      [entite(e1, basilisk, p_1)], requete(q, type(v(x), monster)),
      attendu(inconnue, sans_objet),
      'le pas proposé est invisible : la chaîne est coupée, rien n est établi').
cas04(c21_griffon_pas_conteste, 1, [g2, g1], k1, complet, en, en,
      [entite(e1, griffin, p_1)], requete(q, type(v(x), monster)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_contestee, connaissance(inclus(c_griffon, c_monstre), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai)))]),
      'une relation contestée reste identifiable, avec les jugements qui se contredisent').
cas04(c28_chat_couverture, 1, [g2], k1, complet, en, en,
      [entite(e1, cat, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'R1 à deux sens : le lien cité est couverture(cat, c_chat, [[c_chat, c_felin], [c_felin]])').

% --- G1 et G3 : une négation par une connaissance incertaine --------------------------------------------------------
cas04(c22_negation_par_connaissance_seule, 1, [g1, g3], k1, complet, en, en,
      [entite(e1, monster, p_1), neg(e1)], requete(q, type(v(x), c_wyvern)),
      attendu(inconnue, sans_objet),
      'no monster ne nie c_wyvern que par un pas proposé : rien n est écarté (0.3, tout visible certain : ecartee)').
cas04(c23_negation_incertaine_touche_positif, 1, [g3], k1, complet, en, en,
      [entite(e1, wyvern, p_1), entite(e2, monster, p_2), neg(e2)], requete(q, type(v(x), wyvern)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), [inclus(c_wyvern, c_dragon_monstre)]))]),
      'la négation ne s appliquerait que par le pas proposé : conclusion conditionnelle, ni écartée ni contradictoire').

% --- G4 : hypothèses incompatibles -----------------------------------------------------------------------------------
cas04(c24_connaissance_supposee_qui_nie_sa_premisse, 1, [g4], k1, complet, en, en,
      [entite(e1, wyvern, p_1), entite(e2, dragon, p_2), neg(e2)], requete(q, type(v(x), monster)),
      attendu(non_certifiee, sans_objet),
      'INC-4 : le lien suppose inclus(c_wyvern, c_dragon_monstre) ; tenu pour vrai, no dragon nie la prémisse type(e1, wyvern)').
cas04(c25_deux_negations_autre_sens_incompatibles, 1, [g4], k1, complet, en, en,
      [entite(e1, pipistrelle, p_1), entite(e2, cricket_bat, p_2), entite(e3, bat, p_3), neg(e3)],
      requete(q, et([type(v(x), pipistrelle), type(v(y), cricket_bat)])),
      attendu(non_certifiee, sans_objet),
      'INC-3 : no bat, inventaire exhaustif ; chaque sens de bat touche l un des deux atomes (0.3 : etablie_sous_hypotheses)').
cas04(c26_deux_negations_autre_sens_compatibles, 1, [g4], k1_bat_ouvert, complet, en, en,
      [entite(e1, pipistrelle, p_1), entite(e2, cricket_bat, p_2), entite(e3, bat, p_3), neg(e3)],
      requete(q, et([type(v(x), pipistrelle), type(v(y), cricket_bat)])),
      attendu(etablie_sous_hypotheses,
              [hyp(lecture_sens, negation_autre_sens(en, type(e1, pipistrelle))),
               hyp(lecture_sens, negation_autre_sens(en, type(e2, cricket_bat)))]),
      'inventaire de bat non exhaustif : une lecture inconnue évite les deux atomes').

% =================================================================================================================
% Tranche 2 : individus et noms propres
% =================================================================================================================
k04(k2, [
    att(designe(fr,'JESUS',i_jesus)), att(exhaustif(designe(fr,'JESUS'))),
    att(designe(en,'CHRIST',i_christ)), att(exhaustif(designe(en,'CHRIST'))),
    att(alias(i_jesus,i_christ)),
    att(designe(fr,'PIERRE',i_pierre_apotre)), att(designe(fr,'PIERRE',i_pierre_ermite)),     % non close
    att(designe(en,'PETER',i_pierre_apotre)), att(exhaustif(designe(en,'PETER'))),
    att(designe(en,'DAVID',i_david)), att(exhaustif(designe(en,'DAVID'))),
    att(designe(en,'GOLIATH',i_goliath)), att(exhaustif(designe(en,'GOLIATH'))),
    att(distincts(i_david,i_goliath,bible)),
    att(designe(en,'ABEL',i_abel)), att(designe(en,'CAIN',i_cain)), att(distincts(i_abel,i_cain,bible))   % non closes
]).
k04_variante(k2_alias_propose, k2, [att(alias(i_jesus,i_christ))], [prop(alias(i_jesus,i_christ))]).
k04_variante(k2_jesus_ouvert, k2, [att(exhaustif(designe(fr,'JESUS')))], []).

cas04(t2_01_jesus_christ, 2, [p6], k2, complet, fr, en,
      [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])),
      attendu(etablie, []),
      'désignation close et attestée, alias attesté entre identifiants : identité certaine').
cas04(t2_02_jesus_christ_alias_propose, 2, [p6, g1, g2], k2_alias_propose, complet, fr, en,
      [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, connaissance(alias(i_jesus, i_christ), prov(essai), conditions(toutes, essai)))]),
      'l alias proposé est une hypothèse de connaissance sur des identifiants').
cas04(t2_03_jesus_monde_ouvert, 2, [p7], k2_jesus_ouvert, complet, fr, en,
      [entite(e1, homme, p_1), nom(n1, e1, jesus, p_2)], requete(q, nom(v(x), ['CHRIST'])),
      attendu(etablie_sous_hypotheses, [hyp(designation, designation_supposee(n1, 'JESUS', ['CHRIST']))]),
      'sans clôture déclarée, Jésus peut désigner un individu que K ne connaît pas').
cas04(t2_04_pierre_plusieurs_individus, 2, [p6, p7], k2, complet, fr, en,
      [entite(e1, homme, p_1), nom(n1, e1, pierre, p_2)], requete(q, nom(v(x), ['PETER'])),
      attendu(etablie_sous_hypotheses, [hyp(designation, designation_supposee(n1, 'PIERRE', ['PETER']))]),
      'Pierre désigne l apôtre ou l ermite : R2').
cas04(t2_05_cle_sans_individu, 2, [p6], k2, complet, fr, fr,
      [entite(e1, homme, p_1), nom(n1, e1, tobie, p_2)], requete(q, nom(v(x), ['TOBIE'])),
      attendu(etablie_sous_hypotheses, [hyp(designation, designation_supposee(n1, 'TOBIE', ['TOBIE']))]),
      'une égalité de clés n est jamais une preuve d identité (0.3 : etablie)').
cas04(t2_06_david_goliath_distincts, 2, [p6], k2, complet, en, en,
      [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
      requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), distincts(v(x), v(y))])),
      attendu(etablie, []),
      'distinction documentaire certaine : contrainte(documentaire(i_david, i_goliath, bible))').
cas04(t2_07_david_goliath_meme_refute, 2, [p6], k2, complet, en, en,
      [entite(e1, homme, p_1), nom(n1, e1, david, p_2), entite(e2, homme, p_3), nom(n2, e2, goliath, p_4)],
      requete(q, et([nom(v(x), ['DAVID']), nom(v(y), ['GOLIATH']), meme(v(x), v(y))])),
      attendu(ecartee, sans_objet),
      'seule une distinction documentaire certaine réfute meme : refutation([v(x)-e1, v(y)-e2], substitution, [documentaire(bible)])').
cas04(t2_08_abel_cain_meme_non_refute, 2, [p7, g3], k2, complet, en, en,
      [entite(e1, homme, p_1), nom(n1, e1, abel, p_2), entite(e2, homme, p_3), nom(n2, e2, cain, p_4)],
      requete(q, et([nom(v(x), ['ABEL']), nom(v(y), ['CAIN']), meme(v(x), v(y))])),
      attendu(inconnue, sans_objet),
      'désignations non closes : la distinction de K n est que possible et ne réfute rien').

% =================================================================================================================
% Les mutations (G5) : mutation04(Id, Cas, Alteration, Controle)
% =================================================================================================================
mutation04(m01, c19_basilic_pas_propose_au_milieu, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation04(m02, c19_basilic_pas_propose_au_milieu, changer_nature(connaissance_non_attestee, connaissance_contestee), fondements).
mutation04(m03, c19_basilic_pas_propose_au_milieu, changer_provenance(prov(essai), prov(autre)), fondements).
mutation04(m04, c19_basilic_pas_propose_au_milieu, changer_conditions(conditions(toutes, essai), conditions(en, essai)), fondements).
mutation04(m05, c19_basilic_pas_propose_au_milieu, remplacer_lien(couverture(basilisk, c_basilic, [[c_basilic, c_monstre]])), liens).
mutation04(m06, c02_tigresse_inventaire_ouvert, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m07, c28_chat_couverture, remplacer_lien(couverture(cat, c_chat, [[c_chat, c_felin]])), liens).
mutation04(m08, c28_chat_couverture, et([remplacer_lien(chemin(cat, [c_chat, c_felin])),
                                         ajouter_hypothese(hyp(lecture_sens, sens_suppose(e1, cat, feline)))]), liens).
mutation04(m09, c15_dragon_sens_propose, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation04(m10, c17_agneau_negation_incertaine, retirer_hypothese(lecture_sens), hypotheses).
mutation04(m11, c23_negation_incertaine_touche_positif,
           remplacer_hypothese(hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), []))), hypotheses).
mutation04(m12, c25_deux_negations_autre_sens_incompatibles,
           forger_preuve([j([1], type(v(x), pipistrelle), appui(e1, e1, p_1, couverture(pipistrelle, c_pipistrelle, [[c_pipistrelle]]))),
                          j([2], type(v(y), cricket_bat), appui(e2, e2, p_2, couverture(cricket_bat, c_batte_cricket, [[c_batte_cricket]])))],
                         [hyp(lecture_sens, negation_autre_sens(en, type(e1, pipistrelle))),
                          hyp(lecture_sens, negation_autre_sens(en, type(e2, cricket_bat)))]), incompatibilites).
mutation04(m13, c05_lion_francais_complet, changer_langues(langues(fr, fr), langues(fr, en)), langues).
mutation04(m14, c05_lion_francais_complet, verifier_avec_mode(attestees_seules), versions).
mutation04(m15, c27_agneau_deux_lectures,
           forger_preuve([j([1], type(v(x), animal), appui(e1, e1, p_1, chemin(agneau, [c_agneau_animal, c_mouton, c_animal]))),
                          j([2], type(v(x), viande), appui(e1, e1, p_1, chemin(agneau, [c_agneau_viande, c_viande])))],
                         [hyp(connaissance_non_attestee, connaissance(sens(fr,n,agneau,c_agneau_viande), prov(essai), conditions(fr, essai))),
                          hyp(lecture_sens, sens_suppose(e1, agneau, animal)),
                          hyp(lecture_sens, sens_suppose(e1, agneau, viande))]), incompatibilites).
mutation04(m16, c24_connaissance_supposee_qui_nie_sa_premisse,
           forger_preuve([j([], type(v(x), monster), appui(e1, e1, p_1, couverture(wyvern, c_wyvern, [[c_wyvern, c_dragon_monstre, c_monstre]])))],
                         [hyp(connaissance_non_attestee, connaissance(inclus(c_wyvern, c_dragon_monstre), prov(essai), conditions(toutes, essai))),
                          hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, wyvern), [inclus(c_wyvern, c_dragon_monstre)]))]),
           incompatibilites).
mutation04(m17, t2_02_jesus_christ_alias_propose, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation04(m18, t2_04_pierre_plusieurs_individus, retirer_hypothese(designation), hypotheses).
mutation04(m19, t2_05_cle_sans_individu, retirer_hypothese(designation), hypotheses).
mutation04(m20, t2_06_david_goliath_distincts,
           remplacer_contrainte(documentaire(i_david, i_goliath, bible), documentaire(i_david, i_pierre_apotre, bible)), contraintes).
