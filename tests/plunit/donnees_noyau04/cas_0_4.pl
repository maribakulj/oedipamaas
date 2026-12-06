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
         Il exporte aussi retenu/3 (§ 1.4 et points 9 et 10 des corrections après l'audit de sûreté) : vide en mode complet ;
         en mode attestees_seules, retenu(L, Cat, W) pour chaque (L, Cat, W) dont un fait sens est retiré (mot retenu).
         Une entrée `lexique_partiel(L)` de la liste des faits (ni att, ni prop, ni cont, ni post : ce n'est pas un fait de
         connaissance) déclare K:lexique_partiel(L) (point 13 des corrections) : dans la langue L, un mot sans sens/4 peut avoir
         des sens dans des ressources hors du périmètre de K. Elle ne dépend pas du mode (complet et attestees_seules la
         conservent), n'ajoute aucun sens ni fondement ; sans elle, K:lexique_partiel/1 est vide. Le constructeur exporte
         toujours lexique_partiel/1 (dynamique ; vide sans entrée).
       k04_variante(Nom, Base, Retirer, Ajouter) : les faits de Base, moins Retirer, plus Ajouter (donc une variante peut
       ajouter `lexique_partiel(L)` à un K).
       Mode attestees_seules : le constructeur retire les faits non certains ; un (L, Cat, W) dont un fait sens est retiré
       est un mot retenu : il GARDE ses sens certains (att, post) et perd ses sens non certains (prop, cont) et tout son
       exhaustif (point 10 ; INV-K4) ; un inclus retiré retire son sous.
    2. Le graphe : comme tests/plunit/test_noyau_semantique.pl (marqueurs neg/1, mod/2, por/2, enon/2 ; qualificatifs
       par défaut : pos, affirme, represente, auteur), plus texte("x") et doc(LT, inconnu).
    3. L'appel : satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R), et de même le moteur de référence et l'oracle.
       Attendu : attendu(Statut, Hypotheses). Pour etablie et etablie_sous_hypotheses, chaque cas n'a qu'une solution
       certifiable, et Hypotheses est la liste triée de sa preuve ; sinon Hypotheses vaut sans_objet. Chaque preuve rendue
       est soumise à verificateur:verifier(K, G, Q, LQ, P, accepte).
    4. Les mutations : mutation04(Id, Cas, Alteration, Controle) : la preuve du cas, altérée, est rejetée, et Controle est
       parmi les raisons du rejet. forger_preuve(Justifications, Hypotheses) remplace les justifications et les hypothèses
       d'une preuve de forme 0.4 (versions et sigma ceux du cas : x = e1, y = e2), même quand le cas n'en a aucune.
       verifier_avec_mode(Mode) : la preuve du cas est vérifiée contre le K du même nom dans un autre mode.
       verifier_sans_lexique_partiel : la preuve du cas est vérifiée contre le même K (même version, mêmes faits) privé de
       ses entrées lexique_partiel(L) (point 13 : le vérificateur recalcule lexique_partiel/1).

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
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, dragon))]),
      % ancien attendu : attendu(inconnue, sans_objet), « un seul sens proposé retient tout le mot » ; remplacé par le point 10 (06/12)
      'point 10 : dragon est retenu mais garde son sens attesté c_dragon_monstre (pas certain vers monstre) ; sans exhaustif, R1 porte sens_inventorie ; aucune hypothèse de connaissance').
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
% Tranche 1 : les cas de l'audit de sûreté (corrections 7, 8 et 9 de docs/NOYAU_0_4.md). Attendus écrits d'après le
% contrat (§ 1.4, § 2, § 3.1 à 3.3 et les corrections), jamais d'après une sortie. Les K de ce bloc sont petits et
% propres à chaque cas (ils ne reprennent pas k1).
% =================================================================================================================

% --- Correction 7 : INC-4 lit la négation au sens du § 3.3 (faits de connaissance tenus pour certains) -----------------
% a1 : « pas de beast » ne nie lioness que par un sens PROPOSÉ de beast (n = s, aucun pas) ; une preuve sans hypothèse de
% connaissance ne déclenche jamais INC-4 au titre de ses négations non établies (correction 7, « Conséquence »).
k04(k_aud_a1, [att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
               prop(sens(en,n,beast,c_lionne))]).
cas04(aud7_a1_negation_sens_propose, 1, [g3, g4], k_aud_a1, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, beast, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, lioness), [sens(en,n,beast,c_lionne)]))]),
      'pas de beast : le seul sens de beast est proposé ; negation possible par connaissance seulement (§ 3.3), sans hypothèse de connaissance dans la preuve : INC-4 ne joue pas').
% a2 : de même avec un pas inclus attesté (n != s) et un sens CONTESTÉ du mot nié : la nature de l'hypothèse est contestée
k04(k_aud_a2, [att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))), att(inclus(c_lionne,c_felin)),
               cont(sens(en,n,beast,c_felin))]).
cas04(aud7_a2_negation_sens_conteste, 1, [g3, g4], k_aud_a2, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, beast, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_contestee, negation_non_etablie(en, type(e1, lioness), [sens(en,n,beast,c_felin)]))]),
      'le pas c_lionne -> c_felin est attesté, le sens de beast est contesté : seulement possible par connaissance, de nature contestée (un Fait contesté)').
% a3 : contre-épreuve toute certaine : le sens de beast est attesté et l inventaire exhaustif : la négation est certaine
k04(k_aud_a3, [att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))), att(inclus(c_lionne,c_felin)),
               att(sens(en,n,beast,c_felin)), att(exhaustif(sens(en,n,beast)))]).
cas04(aud7_a3_negation_toute_certaine, 1, [g3], k_aud_a3, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, beast, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'contre-épreuve de a1 et a2 : tout est attesté et exhaustif, la négation est certaine (contradiction interne, comme c18)').
% a7 : la preuve suppose vraie la lexicalisation proposée de w ; sous elle, « pas de v » (sens attesté, inventaire de v non
% déclaré) ne nie plus w que par lecture : INC-4 (correction 7 : « certaine ou possible par lecture »)
k04(k_aud_a7, [prop(sens(en,n,w,c1)), att(sens(en,n,v,c1))]).
cas04(aud7_a7_negation_devient_lecture, 1, [g4], k_aud_a7, complet, en, en,
      [entite(e1, w, p_1), entite(e2, v, p_2), neg(e2)], requete(q, type(v(x), w)),
      attendu(non_certifiee, sans_objet),
      'la preuve cite connaissance(sens(w, c1)) ; tenue pour certaine, la negation_non_etablie devient negation_autre_sens : hypothèses incompatibles (INC-4)').
% a7c : contre-épreuve de a7, tout certain : la négation est certaine, contradiction
k04(k_aud_a7c, [att(sens(en,n,w,c1)), att(exhaustif(sens(en,n,w))), att(sens(en,n,v,c1)), att(exhaustif(sens(en,n,v)))]).
cas04(aud7_a7c_toute_certaine, 1, [g3], k_aud_a7c, complet, en, en,
      [entite(e1, w, p_1), entite(e2, v, p_2), neg(e2)], requete(q, type(v(x), w)),
      attendu(contradictoire, sans_objet),
      'contre-épreuve de a7 : w et v ont le même sens attesté, les deux inventaires sont exhaustifs et attestés').
% a8 : la connaissance de la preuve rend la négation CERTAINE (par un sens et une exhaustivité proposés, cités par le lien)
k04(k_aud_a8, [prop(sens(en,n,w,c1)), prop(exhaustif(sens(en,n,w))),
               att(sens(en,n,v,c1)), att(exhaustif(sens(en,n,v)))]).
cas04(aud7_a8_negation_devient_certaine, 1, [g4], k_aud_a8, complet, en, en,
      [entite(e1, w, p_1), entite(e2, v, p_2), neg(e2)], requete(q, type(v(x), w)),
      attendu(non_certifiee, sans_objet),
      'la preuve cite connaissance(sens(w, c1)) et connaissance(exhaustif(w)) ; tenues pour certaines, pas de v nie e1 de façon certaine : incompatible (INC-4)').
% a9 : la connaissance de la preuve (un pas CONTESTÉ) rend la négation certaine ; même forme que c24, nature contestée
k04(k_aud_a9, [att(sens(en,n,puppy,c_chiot)), att(exhaustif(sens(en,n,puppy))), cont(inclus(c_chiot,c_chien)),
               att(inclus(c_chien,c_canide)),
               att(sens(en,n,dog,c_chien)), att(exhaustif(sens(en,n,dog))),
               att(sens(en,n,canid,c_canide)), att(exhaustif(sens(en,n,canid)))]).
cas04(aud7_a9_negation_certaine_par_pas_conteste, 1, [g4], k_aud_a9, complet, en, en,
      [entite(e1, puppy, p_1), entite(e2, dog, p_2), neg(e2)], requete(q, type(v(x), canid)),
      attendu(non_certifiee, sans_objet),
      'le lien suppose le pas contesté c_chiot -> c_chien ; tenu pour certain, pas de dog nie la prémisse type(e1, puppy) de façon certaine (INC-4)').

% --- Correction 8 : INC-4 couvre les prémisses des contraintes (existence d un porteur) ---------------------------------
k04(k_aud_b, [att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))),
              att(sens(en,n,w,c1)), prop(exhaustif(sens(en,n,w))),
              att(sens(en,n,v,c1)), att(exhaustif(sens(en,n,v)))]).
% b1 : la preuve suppose exhaustif(w) (couverture de y) ; sous elle, « pas de v » (même sens c1, coréférent à e1) nie
% l existence de e1, citée par la contrainte distinct(e1, e2), de façon certaine
cas04(aud8_b1_premisse_distinct, 1, [g4], k_aud_b, complet, en, en,
      [entite(e5, lioness, p_1), entite(e1, w, p_2), entite(e3, v, p_3), neg(e3), coref(e5, e1), coref(e1, e3),
       entite(e2, w, p_4), distinct(e1, e2)],
      requete(q, et([type(v(x), lioness), type(v(y), w), distincts(v(x), v(y))])),
      attendu(non_certifiee, sans_objet),
      'l existence de e1, prémisse citée de distincts(x, y), devient niée de façon certaine sous exhaustif(w) : INC-4 (correction 8)').
% b3 : de même pour nombre(x, 2) : l entité qui porte le nombre
cas04(aud8_b3_premisse_nombre, 1, [g4], k_aud_b, complet, en, en,
      [entite(e5, lioness, p_1), entite(e1, w, p_2), entite(e3, v, p_3), neg(e3), coref(e5, e1), coref(e1, e3),
       entite(e2, w, p_4), nombre(e1, 2)],
      requete(q, et([type(v(x), lioness), type(v(y), w), nombre(v(x), 2)])),
      attendu(non_certifiee, sans_objet),
      'l existence du porteur de nombre(x, 2) devient niée de façon certaine sous exhaustif(w) : INC-4 (correction 8)').
% b2 : contre-épreuve, la même négation sur la prémisse d un APPUI (sans contrainte) : INC-4 la voyait déjà
cas04(aud8_b2_premisse_appui, 1, [g4], k_aud_b, complet, en, en,
      [entite(e1, w, p_2), entite(e3, v, p_3), neg(e3), coref(e1, e3)],
      requete(q, type(v(x), w)),
      attendu(non_certifiee, sans_objet),
      'contre-épreuve de b1 et b3 : sans contrainte, la prémisse de l appui est niée de façon certaine sous exhaustif(w) (INC-4, déjà couvert)').

% --- Correction 9 : un mot retenu n est pas un repli exhaustif (§ 1.4, § 3.1 à 3.3) --------------------------------------
% bat (fr) : un seul sens, PROPOSÉ ; en attestees_seules le mot est retenu et n a AUCUN sens visible (point 10 : il garde
% ses sens attestés, bat n en a pas) : K:retenu(fr, n, bat), aucun sens/4, le repli mot(fr, bat) non exhaustif.
% (Avant le point 10, bat avait aussi un sens attesté c_chauve_souris, retiré à tort ; ce K est devenu k_aud_bat_att, plus bas.)
k04(k_aud_bat, [prop(sens(fr,n,bat,c_batte))]).
% le même K, sans bat : D20 s applique à bat comme à un mot absent de toute ressource (un AUTRE mot, lion, est retenu)
k04(k_aud_sans_bat, [att(sens(fr,n,chat,c_chat)), att(exhaustif(sens(fr,n,chat))), prop(sens(fr,n,lion,c_lion))]).
cas04(aud9_un_bat_pas_de_bat_retenu, 1, [p8, g3], k_aud_bat, attestees_seules, fr, fr,
      [entite(e1, bat, p_1), entite(e2, bat, p_2), neg(e2)], requete(q, type(v(x), bat)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat)),
               hyp(lecture_sens, negation_autre_sens(fr, type(e1, bat)))]),
      'le repli mot(fr, bat) d un mot retenu n est pas exhaustif : sens_inventorie (§ 3.2), la négation n est que possible par lecture (§ 3.3) ; aucune hypothèse de connaissance. 0.4 avant correction : contradictoire').
cas04(aud9_bat_seul_retenu, 1, [p8, g1], k_aud_bat, attestees_seules, fr, fr,
      [entite(e1, bat, p_1)], requete(q, type(v(x), bat)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]),
      'bat retenu : le repli est un lien R1 sans exhaustivité certaine, donc sens_inventorie ; jamais etablie en mode conservateur quand complet est conditionnel').
cas04(aud9_un_bat_pas_de_bat_sans_retenu, 1, [d20, g3], k_aud_sans_bat, attestees_seules, fr, fr,
      [entite(e1, bat, p_1), entite(e2, bat, p_2), neg(e2)], requete(q, type(v(x), bat)),
      attendu(contradictoire, sans_objet),
      'bat absent de toute ressource (K:retenu(fr, n, bat) faux) : D20 inchangé, le repli est exhaustif, la négation est certaine').
cas04(aud9_bat_seul_sans_retenu, 1, [d20], k_aud_sans_bat, attestees_seules, fr, fr,
      [entite(e1, bat, p_1)], requete(q, type(v(x), bat)),
      attendu(etablie, []),
      'bat absent de toute ressource : mot(fr, bat) est son propre sens, aucune hypothèse (D20 inchangé)').

% --- Point 10 : un mot retenu garde ses sens attestés (§ 1.4, INV-K4) ------------------------------------------------------
% bat (fr) : un sens attesté (c_chauve_souris, qui a un pas certain vers c_mammifere), un sens proposé. En attestees_seules
% le mot est retenu mais garde c_chauve_souris, sans exhaustif : en R1 il ajoute sens_inventorie (§ 3.2), et une négation qui
% le touche n est jamais certaine (§ 3.3).
k04(k_aud_bat_att, [att(sens(fr,n,bat,c_chauve_souris)), prop(sens(fr,n,bat,c_batte)),
                    att(inclus(c_chauve_souris,c_mammifere)),
                    att(sens(fr,n,mammifere,c_mammifere)), att(exhaustif(sens(fr,n,mammifere)))]).
cas04(aud10_bat_sens_atteste_appui, 1, [p8, g1], k_aud_bat_att, attestees_seules, fr, fr,
      [entite(e1, bat, p_1)], requete(q, type(v(x), mammifere)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]),
      'bat retenu garde son sens attesté c_chauve_souris : le lien R1 passe par lui (pas de repli mot/2), sans exhaustivité certaine : sens_inventorie, et aucune hypothèse de connaissance').
cas04(aud10_bat_sens_atteste_meme_noeud, 1, [p8, g1], k_aud_bat_att, attestees_seules, fr, fr,
      [entite(e1, bat, p_1)], requete(q, type(v(x), bat)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat))]),
      'le type bat se lit sur le sens attesté visible de bat ; l inventaire visible de bat n est pas exhaustif (retenu) : sens_inventorie').
cas04(aud10_un_bat_pas_de_bat_sens_atteste, 1, [p8, g3], k_aud_bat_att, attestees_seules, fr, fr,
      [entite(e1, bat, p_1), entite(e2, bat, p_2), neg(e2)], requete(q, type(v(x), bat)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, bat)),
               hyp(lecture_sens, negation_autre_sens(fr, type(e1, bat)))]),
      'la négation de bat touche e1 par le sens attesté visible, mais l inventaire de bat n est pas exhaustif : possible par lecture, jamais certaine (§ 3.3, point 10) ; pas contradictoire').

% --- Point 10 : les deux contre-exemples de la propriété (b) d origine (test_noyau_04_audit.pl, décalage 202) ----------------
% Les faits sont ceux du générateur : donnees(202, Ds), nth1(114, Ds, D) et nth1(119, Ds, D), graine 20261206.
% Cas 114 : « a chair … no coin ». coin a un sens attesté c7, partagé avec chair, et un sens proposé c1. En attestees_seules
% coin est retenu mais garde c7 : la négation est possible par lecture (negation_autre_sens). Défaut avant le point 10 :
% coin perdait aussi c7, la négation ne touchait plus rien, et le statut était etablie.
k04(k_aud_114, [
    prop(inclus(c1,c7)), prop(inclus(c1,c8)), att(inclus(c4,c6)), cont(inclus(c6,c7)), att(inclus(c6,c8)),
    att(sous(c1,c6)), prop(sens(en,n,a1,c2)), att(sens(en,n,a2,c8)), att(exhaustif(sens(en,n,a2))),
    prop(sens(en,n,a3,c3)), att(sens(en,n,a4,c3)), att(exhaustif(sens(en,n,a4))), att(sens(en,n,chair,c7)),
    att(exhaustif(sens(en,n,chair))), att(sens(en,n,coin,c7)), prop(sens(en,n,coin,c1)),
    prop(exhaustif(sens(en,n,coin))), post(p_alea,sens(en,n,pain,c7)), post(p_exh,exhaustif(sens(en,n,pain))),
    att(sens(fr,n,b1,c1)), prop(sens(fr,n,b1,c4)), cont(sens(fr,n,b1,c5)), att(sens(fr,n,b3,c2)),
    prop(exhaustif(sens(fr,n,b3))), post(p_alea,sens(fr,n,chair,c6)), post(p_exh,exhaustif(sens(fr,n,chair))),
    att(sens(fr,n,coin,c2)), prop(exhaustif(sens(fr,n,coin))), att(sens(fr,n,pain,c6)), att(sens(fr,n,pain,c2)),
    att(exhaustif(sens(fr,n,pain)))
]).
cas04(aud10_cas114_chair_pas_de_coin, 1, [p8, g3], k_aud_114, attestees_seules, en, en,
      [entite(e1,chair,p_1), entite(e2,coin,p_2), neg(e2)], requete(q, type(v(z), chair)),
      attendu(etablie_sous_hypotheses, [hyp(lecture_sens, negation_autre_sens(en, type(e1, chair)))]),
      'cas 114 de la propriété (b) : coin retenu garde son sens attesté c7, partagé avec chair ; la négation est possible par lecture (point 10)').
% Cas 119 : « … pas de b1 ». b1 n a qu un sens CONTESTÉ (c6), qui atteint chair (c6, attesté). En complet, la négation est
% possible par connaissance (negation_non_etablie, de nature contestée). En attestees_seules, b1 n a aucun sens visible : le
% repli mot(fr, b1) n est relié à aucun nœud de chair, la négation ne touche rien, le statut est etablie. Différence légitime,
% pas un défaut : une connaissance incertaine absente ne peut pas affaiblir une négation (convention de D20 et D30).
k04(k_aud_119, [
    prop(inclus(c1,c3)), cont(inclus(c2,c3)), cont(inclus(c4,c8)), att(inclus(c5,c8)), post(p_alea,inclus(c6,c7)),
    att(sous(c2,c5)), att(sous(c3,c6)), prop(sens(en,n,a1,c3)), att(sens(en,n,a1,c4)), att(sens(en,n,a1,c1)),
    prop(exhaustif(sens(en,n,a1))), post(p_alea,sens(en,n,a2,c5)), post(p_exh,exhaustif(sens(en,n,a2))),
    att(sens(en,n,a3,c2)), prop(sens(en,n,a3,c3)), att(sens(en,n,chair,c5)), att(exhaustif(sens(en,n,chair))),
    post(p_alea,sens(en,n,coin,c1)), post(p_alea,sens(en,n,coin,c5)), prop(exhaustif(sens(en,n,coin))),
    cont(sens(en,n,pain,c3)), att(sens(en,n,pain,c5)), prop(exhaustif(sens(en,n,pain))), cont(sens(fr,n,b1,c6)),
    cont(exhaustif(sens(fr,n,b1))), prop(sens(fr,n,b2,c5)), att(sens(fr,n,b2,c4)), cont(sens(fr,n,b2,c1)),
    prop(exhaustif(sens(fr,n,b2))), att(sens(fr,n,b3,c7)), prop(sens(fr,n,b3,c4)), prop(sens(fr,n,b3,c3)),
    prop(exhaustif(sens(fr,n,b3))), att(sens(fr,n,chair,c6)), att(exhaustif(sens(fr,n,chair))),
    att(sens(fr,n,coin,c2)), att(sens(fr,n,coin,c4)), prop(exhaustif(sens(fr,n,coin))), att(sens(fr,n,pain,c2)),
    att(sens(fr,n,pain,c6)), prop(exhaustif(sens(fr,n,pain)))
]).
cas04(aud10_cas119_pas_de_b1_attestees_seules, 1, [p8, g3], k_aud_119, attestees_seules, fr, fr,
      [entite(e1,b1,p_1), entite(e2,chair,p_2), entite(e3,b3,p_3), entite(e4,b1,p_4), neg(e4)],
      requete(q, type(v(z), chair)),
      attendu(etablie, []),
      'cas 119 de la propriété (b) : b1 retenu sans sens visible, son repli mot(fr, b1) n atteint pas chair : la négation ne touche rien ; etablie (différence légitime avec complet)').
% (En complet, e3 (b3) offrirait une seconde substitution z = e3, par le sens proposé c3 et le pas c3 -> c6 : le harnais n admet
% qu une solution certifiable par cas ; e3 est donc ôté ici, sans effet sur la négation de b1 qui touche l atome de e2.)
cas04(aud10_cas119_pas_de_b1_complet, 1, [p8, g3], k_aud_119, complet, fr, fr,
      [entite(e1,b1,p_1), entite(e2,chair,p_2), entite(e4,b1,p_4), neg(e4)],
      requete(q, type(v(z), chair)),
      attendu(etablie_sous_hypotheses,
              [hyp(connaissance_contestee, negation_non_etablie(fr, type(e2, chair), [sens(fr,n,b1,c6)]))]),
      'cas 119 en complet : le sens contesté de b1 (c6) atteint chair : la négation est possible par connaissance seulement ; nature contestée').

% --- Correction 13 : un K à périmètre restreint n'a pas de repli exhaustif (§ 3.1 à 3.3, D20) -----------------------------
% k_lp : « lion » n'a aucun sens/4, ni en anglais ni en français ; les mots lioness (sens exhaustif attesté), tigress (sens
% attesté, inventaire non déclaré exhaustif) et feline / felin ont des sens/4. Les variantes déclarent lexique_partiel/1.
k04(k_lp, [
    att(sens(en,n,feline,c_felin)), att(exhaustif(sens(en,n,feline))),
    att(sens(en,n,lioness,c_lionne)), att(exhaustif(sens(en,n,lioness))), att(inclus(c_lionne,c_felin)),
    att(sens(en,n,tigress,c_tigresse)), att(inclus(c_tigresse,c_felin)),
    att(sens(fr,n,felin,c_felin)), att(exhaustif(sens(fr,n,felin)))
]).
k04_variante(k_lp_en, k_lp, [], [lexique_partiel(en)]).
k04_variante(k_lp_fr, k_lp, [], [lexique_partiel(fr)]).
% (a) sous lexique_partiel(en), un mot anglais sans sens/4 : son repli n'est pas exhaustif ; R1 ajoute sens_inventorie
cas04(p13_lion_seul_lexique_partiel_en, 1, [p13, d20], k_lp_en, complet, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]),
      'lion sans sens/4 sous lexique_partiel(en) : le repli mot(en, lion) n est pas un inventaire clos (point 13), R1 ajoute sens_inventorie ; avant le point 13 : etablie').
% (b) la même, avec une négation : possible par lecture, jamais certaine ; ni contradictoire ni écartée
cas04(p13_lion_pas_de_lion_lexique_partiel_en, 1, [p13, d20, g3], k_lp_en, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)),
               hyp(lecture_sens, negation_autre_sens(en, type(e1, lion)))]),
      'a lion ... no lion sous lexique_partiel(en) : le mot est peut-être polysème hors périmètre, la négation est possible par lecture (§ 3.3, point 13), aucune hypothèse de connaissance ; avant le point 13 : contradictoire').
% (c) sans lexique_partiel : D20 inchangé (mot absent de toute ressource)
cas04(p13_lion_seul_sans_lexique_partiel, 1, [p13, d20], k_lp, complet, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie, []),
      'sans lexique_partiel : lion est son propre sens, repli exhaustif, aucune hypothèse (D20 inchangé)').
cas04(p13_lion_pas_de_lion_sans_lexique_partiel, 1, [p13, d20, g3], k_lp, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(contradictoire, sans_objet),
      'sans lexique_partiel : D20 inchangé, la négation du repli exhaustif est certaine').
% (d) lexique_partiel(fr) n'affecte pas un texte anglais ; il affecte un texte français
cas04(p13_lexique_partiel_fr_texte_anglais_seul, 1, [p13, d20], k_lp_fr, complet, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie, []),
      'lexique_partiel(fr) ne dit rien de l anglais : le repli mot(en, lion) reste celui de D20').
cas04(p13_lexique_partiel_fr_texte_anglais_negation, 1, [p13, d20, g3], k_lp_fr, complet, en, en,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(contradictoire, sans_objet),
      'lexique_partiel(fr) ne touche pas la négation d un texte anglais : certaine (D20)').
cas04(p13_lexique_partiel_fr_texte_francais_seul, 1, [p13, d20], k_lp_fr, complet, fr, fr,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]),
      'contrôle positif de la langue : sous lexique_partiel(fr), le repli mot(fr, lion) n est pas exhaustif').
cas04(p13_lexique_partiel_fr_texte_francais_negation, 1, [p13, d20, g3], k_lp_fr, complet, fr, fr,
      [entite(e1, lion, p_1), entite(e2, lion, p_2), neg(e2)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses,
              [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion)),
               hyp(lecture_sens, negation_autre_sens(fr, type(e1, lion)))]),
      'sous lexique_partiel(fr), la négation d un texte français est possible par lecture').
% (e) un mot qui a des sens/4 n'est pas touché : exhaustif attesté, ou inventaire non déclaré exhaustif
cas04(p13_mot_avec_sens_exhaustif_lexique_partiel, 1, [p13, g1], k_lp_en, complet, en, en,
      [entite(e1, lioness, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie, []),
      'lioness a des sens/4 et un inventaire exhaustif attesté : lexique_partiel(en) ne le touche pas, aucune hypothèse').
cas04(p13_mot_avec_sens_exhaustif_negation_lexique_partiel, 1, [p13, g3], k_lp_en, complet, en, en,
      [entite(e1, lioness, p_1), entite(e2, lioness, p_2), neg(e2)], requete(q, type(v(x), lioness)),
      attendu(contradictoire, sans_objet),
      'la négation d un mot à inventaire exhaustif attesté reste certaine sous lexique_partiel(en)').
cas04(p13_mot_avec_sens_non_exhaustif_lexique_partiel, 1, [p13, g1], k_lp_en, complet, en, en,
      [entite(e1, tigress, p_1)], requete(q, type(v(x), feline)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, tigress))]),
      'tigress a des sens/4 : sens_inventorie vient de son inventaire non déclaré exhaustif (comme c02), non de lexique_partiel ; une seule hypothèse').
% (f) le mode n'y change rien : un mot absent de toute ressource, en attestees_seules, sous lexique_partiel(en)
cas04(p13_lion_seul_lexique_partiel_en_attestees_seules, 1, [p13, d20], k_lp_en, attestees_seules, en, en,
      [entite(e1, lion, p_1)], requete(q, type(v(x), lion)),
      attendu(etablie_sous_hypotheses, [hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))]),
      'lexique_partiel/1 ne dépend pas du mode : en attestees_seules aussi, le repli de lion n est pas exhaustif').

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

% --- Mutations des cas de l'audit de sûreté (corrections 7, 8, 9) : tranche 1 ---------------------------------------------
% correction 7 : la preuve correcte de a1 et a2 (negation_non_etablie sans hypothèse de connaissance) puis altérée
mutation04(m21, aud7_a1_negation_sens_propose, retirer_hypothese(connaissance_non_attestee), hypotheses).
mutation04(m22, aud7_a2_negation_sens_conteste, changer_nature(connaissance_contestee, connaissance_non_attestee), hypotheses).
mutation04(m23, aud7_a1_negation_sens_propose,
           remplacer_hypothese(hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, lioness), []))), hypotheses).
% correction 7 : les preuves que le moteur doit REFUSER de certifier (INC-4), forgées d'après le § 3.2 et le § 3.3 ; le
% vérificateur les rejette par les incompatibilités
mutation04(m24, aud7_a7_negation_devient_lecture,
           forger_preuve([j([], type(v(x), w), appui(e1, e1, p_1, couverture(w, c1, [[c1]])))],
                         [hyp(connaissance_non_attestee, connaissance(sens(en,n,w,c1), prov(essai), conditions(en, essai))),
                          hyp(inventaire_non_exhaustif, sens_inventorie(e1, w)),
                          hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, w), [sens(en,n,w,c1)]))]),
           incompatibilites).
mutation04(m25, aud7_a8_negation_devient_certaine,
           forger_preuve([j([], type(v(x), w), appui(e1, e1, p_1, couverture(w, c1, [[c1]])))],
                         [hyp(connaissance_non_attestee, connaissance(sens(en,n,w,c1), prov(essai), conditions(en, essai))),
                          hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en,n,w)), prov(essai), conditions(en, essai))),
                          hyp(connaissance_non_attestee, negation_non_etablie(en, type(e1, w), [sens(en,n,w,c1)]))]),
           incompatibilites).
mutation04(m26, aud7_a9_negation_certaine_par_pas_conteste,
           forger_preuve([j([], type(v(x), canid), appui(e1, e1, p_1, couverture(puppy, c_chiot, [[c_chiot, c_chien, c_canide]])))],
                         [hyp(connaissance_contestee, connaissance(inclus(c_chiot, c_chien), prov(essai, [j_essai_1, j_essai_2]), conditions(toutes, essai))),
                          hyp(connaissance_contestee, negation_non_etablie(en, type(e1, puppy), [inclus(c_chiot, c_chien)]))]),
           incompatibilites).
% correction 8 : les prémisses des contraintes distinct/2 et nombre/2
mutation04(m27, aud8_b1_premisse_distinct,
           forger_preuve([j([1], type(v(x), lioness), appui(e5, e5, p_1, couverture(lioness, c_lionne, [[c_lionne]]))),
                          j([2], type(v(y), w), appui(e2, e2, p_4, couverture(w, c1, [[c1]]))),
                          j([3], distincts(v(x), v(y)), contrainte(etablie(distinct(e1, e2))))],
                         [hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en,n,w)), prov(essai), conditions(en, essai))),
                          hyp(lecture_sens, negation_autre_sens(en, type(e1, w)))]),
           incompatibilites).
mutation04(m28, aud8_b3_premisse_nombre,
           forger_preuve([j([1], type(v(x), lioness), appui(e5, e5, p_1, couverture(lioness, c_lionne, [[c_lionne]]))),
                          j([2], type(v(y), w), appui(e2, e2, p_4, couverture(w, c1, [[c1]]))),
                          j([3], nombre(v(x), 2), contrainte(nombre(e1)))],
                         [hyp(connaissance_non_attestee, connaissance(exhaustif(sens(en,n,w)), prov(essai), conditions(en, essai))),
                          hyp(lecture_sens, negation_autre_sens(en, type(e1, w)))]),
           incompatibilites).
% correction 9 : le mot retenu ; sens_inventorie et negation_autre_sens ne peuvent pas être retirés, et K:retenu/3 est recalculé
mutation04(m29, aud9_bat_seul_retenu, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m30, aud9_un_bat_pas_de_bat_retenu, retirer_hypothese(lecture_sens), hypotheses).
mutation04(m31, aud9_un_bat_pas_de_bat_retenu, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m32, aud9_bat_seul_retenu, verifier_avec_mode(complet), versions).

% --- Correction 13 : lexique_partiel/1 ; sens_inventorie et negation_autre_sens ne peuvent pas être retirés, et le vérificateur
% recalcule lexique_partiel/1 (même K, mêmes faits, même version, sans la déclaration) ---------------------------------------
mutation04(m33, p13_lion_seul_lexique_partiel_en, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m34, p13_lion_pas_de_lion_lexique_partiel_en, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m35, p13_lion_pas_de_lion_lexique_partiel_en, retirer_hypothese(lecture_sens), hypotheses).
mutation04(m36, p13_lexique_partiel_fr_texte_francais_seul, retirer_hypothese(inventaire_non_exhaustif), hypotheses).
mutation04(m37, p13_lion_seul_lexique_partiel_en, verifier_sans_lexique_partiel, hypotheses).
% contre-mutation : sans lexique_partiel, un sens_inventorie en trop est rejeté (l'hypothèse ne vient pas de nulle part)
mutation04(m38, p13_lion_seul_sans_lexique_partiel,
           ajouter_hypothese(hyp(inventaire_non_exhaustif, sens_inventorie(e1, lion))), hypotheses).
