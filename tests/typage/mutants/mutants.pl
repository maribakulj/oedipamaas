%   Les mutants du vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, §§ 4.7, 6.3 et 7.1). Chaque mutant altère la
%   ressource d'essai VALIDE (monde/typage_libelles.pl) ; le vérificateur doit le refuser pour la raison dite. Lu par
%   read_term.
%
%   mutant(Nom, Operations, Attendus)
%     Operations : ajouter(Fait) | retirer(Motif) (retire les faits que le motif subsume, au moins un)
%                | premisses(Point, Valeur, sans(Premisse) | avec(Premisse) | aucune)
%                | fondement(Premisse, Fondement) (remplace le fondement d'une prémisse enregistrée)
%     Attendus   : refus(Point, Valeur, Raison) (l'exclusion est refusée pour cette raison) | violation(Motif)

mutant(exclusion_sans_premisse,
       [premisses(p('2A(VIPER)', fr, cle('VIPER')), bot, aucune)],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, sans_premisse)]).

mutant(premisse_retiree_certificat_insuffisant,
       [premisses(p('2A(VIPER)', fr, cle('VIPER')), bot, sans(exhaustif(sens(en, n, viper))))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, premisses_insuffisantes(_))]).

mutant(premisse_inconnue,
       [premisses(p('2A(VIPER)', fr, cle('VIPER')), bot, avec(inclus(100000101, 100000300)))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, premisse_inconnue(_))]).

mutant(premisse_fausse,
       [ajouter(premisse(inclus(100000101, 100000300), attestee(prov(wordnet30, hyp)))),
        premisses(p('2A(VIPER)', fr, cle('VIPER')), bot, avec(inclus(100000101, 100000300)))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, premisse_fausse(_)),
        violation(premisse_enregistree_non_fondee(premisse_fausse(_)))]).

mutant(fondement_altere,
       [fondement(prefixe_herite('2A(VIPER)', '2A'), attestee(prov(invente, prefixe)))],
       [refus(p('2A(VIPER)', fr, p_1_1), 100000402, fondement_different(_, _))]).

% § 4.7 : une paire de sortes n'exclut plus rien, ni par une contrainte de classement...
mutant(exclusion_par_une_paire_de_sortes,
       [ajouter(premisse(paire_disjointe(animal, personne), hypothese(connaissance_non_attestee, table_sortes('essai-2'), []))),
        ajouter(exclusion(p('2A(VIPER)', en, cle('VIPER')), 100000201, cls(p('2A(VIPER)', en, p_1_1)),
                          [non_vacuite, exhaustif(sens(en, n, viper)), paire_disjointe(animal, personne)])),
        retirer(domaine(p('2A(VIPER)', en, cle('VIPER')), _, _)),
        ajouter(domaine(p('2A(VIPER)', en, cle('VIPER')), [100000102], fixe))],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, exclusion_par_les_sortes),
        violation(premisse_enregistree_non_fondee(paire_non_axiome(animal, personne)))]).

% ... ni citée par une exclusion de C-trad
mutant(paire_de_sortes_citee_par_une_exclusion,
       [ajouter(premisse(paire_disjointe(animal, plante), hypothese(connaissance_non_attestee, table_sortes('essai-2'), []))),
        premisses(p('2A(VIPER)', fr, cle('VIPER')), bot, avec(paire_disjointe(animal, plante)))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, exclusion_par_les_sortes)]).

% § 4.7 : les liens dont dépend chaque arête sont cités
mutant(lien_wolf_omis,
       [premisses(p('2A(VIPER)', fr, p_1_1), 100000402, sans(sens(fr, serpent, 100000101)))],
       [refus(p('2A(VIPER)', fr, p_1_1), 100000402, liens_non_cites([sens(fr, serpent, 100000101)]))]).

mutant(lien_anglais_omis,
       [premisses(p('2A(VIPER)', fr, p_1_1), 100000402, sans(sens(en, snake, 100000101)))],
       [refus(p('2A(VIPER)', fr, p_1_1), 100000402, liens_non_cites([sens(en, snake, 100000101)]))]).

mutant(lien_hypothese_presente_comme_atteste,
       [fondement(sens(fr, 'vipère', 100000102),
                  atteste(accord_0_1, [temoin(fr, 'vipère', 'wn30:00000102-n', wolf, automatique, wolf('00000102-n/vipère'))]))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, lien_presente_comme_atteste(_)),
        violation(premisse_enregistree_non_fondee(lien_presente_comme_atteste(_)))]).

% l'assertion est validée dans le fichier, mais avec d'autres témoins que ceux écrits
mutant(temoins_de_l_attestation_falsifies,
       [fondement(sens(fr, serpent, 100000101), atteste(accord_0_1, []))],
       [refus(p('2A', fr, p_1_1), bot, lien_presente_comme_atteste(_))]).

mutant(lien_atteste_presente_comme_hypothese,
       [fondement(sens(fr, serpent, 100000101), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))],
       [refus(p('2A', fr, p_1_1), bot, fondement_different(_, _))]).

% « crown and head » / « tête » : deux couplages maximaux, aucune arête vitale
mutant(arete_non_vitale,
       [ajouter(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1),
                            vitale([p('2D', en, p_1_1)-p('2D', fr, p_1_1), p('2D', en, p_1_3)-p('2D', fr, p_1_1)]))),
        ajouter(premisse(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, head)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, head, 100000502), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, 'tête', 100000502), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2D', fr, p_1_1), bot, trad(p('2D', en, p_1_3)),
                          [exhaustif(sens(en, n, head)), appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1)),
                           sens(en, head, 100000502), sens(fr, 'tête', 100000502)])),
        retirer(domaine(p('2D', fr, p_1_1), _, _)),
        ajouter(domaine(p('2D', fr, p_1_1), [100000502], fixe))],
       [refus(p('2D', fr, p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(appariement_refuse(arete_non_vitale(_, _, _)))]).

% le graphe A_N enregistré omet une arête, ce qui rendrait l'autre vitale
mutant(graphe_tronque,
       [ajouter(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1),
                            vitale([p('2D', en, p_1_3)-p('2D', fr, p_1_1)])))],
       [violation(appariement_refuse(graphe_different(_)))]).

% § 4.7 : l'arête n'est vitale que si l'on oublie la partie 2 du libellé (« ~ taraxacum »)
mutant(arete_vitale_seulement_sur_la_partie_1,
       [ajouter(appariement('2F', p('2F', en, p_1_1), p('2F', fr, p_1_1), vitale([p('2F', en, p_1_1)-p('2F', fr, p_1_1)]))),
        ajouter(premisse(appariement('2F', p('2F', en, p_1_1), p('2F', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, dandelion)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, dandelion, 100000301), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, pissenlit, 100000301), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2F', fr, p_1_1), bot, trad(p('2F', en, p_1_1)),
                          [exhaustif(sens(en, n, dandelion)), appariement('2F', p('2F', en, p_1_1), p('2F', fr, p_1_1)),
                           sens(en, dandelion, 100000301), sens(fr, pissenlit, 100000301)])),
        retirer(domaine(p('2F', fr, p_1_1), _, _)),
        ajouter(domaine(p('2F', fr, p_1_1), [100000301], fixe))],
       [refus(p('2F', fr, p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        violation(appariement_refuse(arete_non_vitale_avec_tous_les_mots(_, _, _)))]).

% idem pour le mot d'une parenthèse
mutant(arete_vitale_seulement_sans_les_parentheses,
       [ajouter(appariement('2G', p('2G', en, p_1_1), p('2G', fr, p_1_1), vitale([p('2G', en, p_1_1)-p('2G', fr, p_1_1)]))),
        ajouter(premisse(appariement('2G', p('2G', en, p_1_1), p('2G', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, dandelion)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, dandelion, 100000301), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, pissenlit, 100000301), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2G', fr, p_1_1), bot, trad(p('2G', en, p_1_1)),
                          [exhaustif(sens(en, n, dandelion)), appariement('2G', p('2G', en, p_1_1), p('2G', fr, p_1_1)),
                           sens(en, dandelion, 100000301), sens(fr, pissenlit, 100000301)])),
        retirer(domaine(p('2G', fr, p_1_1), _, _)),
        ajouter(domaine(p('2G', fr, p_1_1), [100000301], fixe))],
       [refus(p('2G', fr, p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _))]).

% § 4.7 : « snakes: asp ~ reptiles » n'est pas la recopie stricte de « snakes » : P_pref ne s'applique pas
mutant(recopie_non_stricte_traitee_en_p_pref,
       [ajouter(meme_point(p('2H(ASP)', en, p_1_1), p('2H', en, p_1_1), prefixe_herite('2H'))),
        ajouter(premisse(prefixe_herite('2H(ASP)', '2H'), hypothese(connaissance_non_attestee, adaptateur(p_pref), []))),
        premisses(p('2H', fr, p_1_1), 100000402, avec(prefixe_herite('2H(ASP)', '2H')))],
       [refus(p('2H', fr, p_1_1), 100000402, prefixe_non_fonde(_, prefixe_non_strict)),
        violation(identification_non_fondee(_, _, prefixe_non_strict))]).

% INV-Δ7 : par clôture, deux points de la même notation et de la même langue se trouvent réunis
mutant(fusion_de_deux_points_d_une_meme_notation,
       [ajouter(meme_point(p('2A(VIPER)', fr, cle('VIPER')), p('2A', fr, p_1_1), prefixe_herite('2A')))],
       [violation(inv_delta7('2A(VIPER)', fr, [_, _])), violation(identification_non_fondee(_, _, points_differents))]).

% l'affectation du témoin viole l'identité des deux langues (asp : serpent en anglais, objet en français)
mutant(temoin_faux_identite,
       [retirer(temoin(comp(p('2A(ASP)', en, cle('ASP'))), _)),
        ajouter(temoin(comp(p('2A(ASP)', en, cle('ASP'))), [p('2A(ASP)', en, cle('ASP'))-100000401]))],
       [violation(temoin_faux(id(_, _), _, _))]).

mutant(temoin_hors_domaine,
       [retirer(temoin(comp(p('2D', en, p_1_3)), _)),
        ajouter(temoin(comp(p('2D', en, p_1_3)), [p('2D', en, p_1_3)-100000501]))],
       [violation(temoin_hors_domaine(p('2D', en, p_1_3), 100000501))]).

mutant(temoin_absent,
       [retirer(temoin(comp(p('2D', en, p_1_1)), _))],
       [violation(inv_delta3_sans_temoin(p('2D', en, p_1_1)))]).

% INV-Δ4 : ⊥ n'est interdit par aucune contrainte de compatibilité
mutant(bot_exclu_par_compatibilite,
       [ajouter(exclusion(p('2D', fr, p_1_1), bot, cat, [non_vacuite])),
        retirer(domaine(p('2D', fr, p_1_1), _, _)),
        ajouter(domaine(p('2D', fr, p_1_1), [100000502], fixe))],
       [refus(p('2D', fr, p_1_1), bot, bot_exclu_par_compatibilite), violation(inv_delta4_bot(_, _))]).

% aucun inventaire français n'est déclaré clos (Q-C) : C-trad n'élimine aucun sens anglais (T1)
mutant(inventaire_ouvert,
       [ajouter(premisse(exhaustif(sens(fr, n, aspic)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(exclusion(p('2A(ASP)', en, cle('ASP')), 100000401, trad(p('2A(ASP)', fr, cle('ASP'))),
                          [exhaustif(sens(fr, n, aspic)),
                           appariement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', fr, cle('ASP'))),
                           sens(en, asp, 100000103), sens(fr, aspic, 100000103)])),
        retirer(domaine(p('2A(ASP)', en, cle('ASP')), _, _)),
        ajouter(domaine(p('2A(ASP)', en, cle('ASP')), [100000103], fixe))],
       [refus(p('2A(ASP)', en, cle('ASP')), 100000401, inventaire_non_declare_clos(_))]).

mutant(domaine_francais_declare_clos,
       [retirer(domaine_initial(p('2A(ASP)', fr, cle('ASP')), _, _)),
        ajouter(domaine_initial(p('2A(ASP)', fr, cle('ASP')), [100000103],
                                clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))))],
       [violation(inventaire_non_declare_clos(p('2A(ASP)', fr, cle('ASP'))))]).

mutant(valeur_avec_support,
       [ajouter(exclusion(p('2A(ASP)', en, cle('ASP')), 100000103, trad(p('2A(ASP)', fr, cle('ASP'))),
                          [exhaustif(sens(en, n, asp)),
                           appariement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', fr, cle('ASP'))),
                           sens(en, asp, 100000103), sens(fr, aspic, 100000103)])),
        retirer(domaine(p('2A(ASP)', en, cle('ASP')), _, _)),
        ajouter(domaine(p('2A(ASP)', en, cle('ASP')), [100000401], fixe))],
       [refus(p('2A(ASP)', en, cle('ASP')), 100000103, valeur_avec_support(_))]).

mutant(suspension_inventee,
       [ajouter(suspension(p('2A(VIPER)', en, cle('VIPER')), cls(p('2A(VIPER)', en, p_1_1)),
                           [verbe_de_changement('2A', en, turn, 200000001)]))],
       [violation(suspension_non_fondee(_, verbe_non_fonde(_))), violation(suspension_partielle(_, _))]).

% suspension par référent : un verbe de l'autre langue sans point identifié par C-trad dont la lignée le porte
mutant(suspension_par_referent_sans_partenaire,
       [ajouter(suspension(p('2F', en, p_1_1), cls(p('2F', fr, p_1_1)),
                           [verbe_de_changement('2C', fr, transformer, 200000001)]))],
       [violation(suspension_non_fondee(p('2F', en, p_1_1), verbe_non_fonde(_)))]).

mutant(exclusion_retiree,
       [retirer(exclusion(p('2A(VIPER)', fr, cle('VIPER')), bot, _, _))],
       [violation(inv_delta2_retrait_sans_exclusion(p('2A(VIPER)', fr, cle('VIPER')), [bot]))]).

mutant(identification_non_fondee,
       [ajouter(meme_point(p('2A(VIPER)', en, p_1_1), p('2C1', en, p_1_1), prefixe_herite('2C1')))],
       [violation(identification_non_fondee(_, _, _))]).

mutant(contradiction_retiree,
       [retirer(contradiction(_, _, _))],
       [violation(inv_delta3_vide_sans_contradiction(p('2E', en, p_1_1)))]).

mutant(contradiction_fabriquee,
       [ajouter(contradiction(comp(p('2D', en, p_1_1)), [], []))],
       [violation(contradiction_non_confirmee(p('2D', en, p_1_1), composante_satisfiable))]).

mutant(composante_non_fermee,
       [retirer(domaine(p('2E(B)', en, p_1_1), _, _)), ajouter(domaine(p('2E(B)', en, p_1_1), [100000402], fixe))],
       [violation(composante_contradictoire_non_fermee(_))]).

% --- § 4.7, deuxième série et suivantes -----------------------------------------------------------------------------------

% « crown and head » / « tête (couronne) » : « couronne » n'est pas un point ; avec elle, head–tête est vitale dans le graphe
% complet ; dans le graphe des seuls points elle ne l'est pas : elle doit l'être dans les deux
mutant(arete_vitale_dans_le_seul_graphe_complet,
       [ajouter(appariement('2I', p('2I', en, p_1_3), p('2I', fr, p_1_1),
                            vitale([p('2I', en, p_1_1)-p('2I', fr, p_1_1), p('2I', en, p_1_3)-p('2I', fr, p_1_1)]))),
        ajouter(premisse(appariement('2I', p('2I', en, p_1_3), p('2I', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, head)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, head, 100000502), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, 'tête', 100000502), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2I', fr, p_1_1), bot, trad(p('2I', en, p_1_3)),
                          [exhaustif(sens(en, n, head)), appariement('2I', p('2I', en, p_1_3), p('2I', fr, p_1_1)),
                           sens(en, head, 100000502), sens(fr, 'tête', 100000502)])),
        retirer(domaine(p('2I', fr, p_1_1), _, _)),
        ajouter(domaine(p('2I', fr, p_1_1), [100000502], fixe))],
       [refus(p('2I', fr, p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(appariement_refuse(arete_non_vitale(_, _, _)))]).

% « snakes: horn asp » : la clé n'a pas de sens dans K ; « horn » est un sommet, et snake–serpent n'est pas vitale
mutant(cle_sans_sens_dont_les_mots_sont_oublies,
       [ajouter(appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_1), p('2K(HORN ASP)', fr, p_1_1),
                            vitale([p('2K(HORN ASP)', en, p_1_1)-p('2K(HORN ASP)', fr, p_1_1)]))),
        ajouter(premisse(appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_1), p('2K(HORN ASP)', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(exclusion(p('2K(HORN ASP)', fr, p_1_1), bot, trad(p('2K(HORN ASP)', en, p_1_1)),
                          [exhaustif(sens(en, n, snake)),
                           appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_1), p('2K(HORN ASP)', fr, p_1_1)),
                           sens(en, snake, 100000101), sens(fr, serpent, 100000101)])),
        retirer(domaine(p('2K(HORN ASP)', fr, p_1_1), _, _)),
        ajouter(domaine(p('2K(HORN ASP)', fr, p_1_1), [100000101], fixe))],
       [refus(p('2K(HORN ASP)', fr, p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _))]).

% sommet sans point : « asp », mot de la clé sans sens, déclaré comme point ; il ne reçoit ni n'entraîne aucune exclusion
mutant(sommet_sans_point_portant_une_exclusion,
       [ajouter(point(p('2K(HORN ASP)', en, p_1_4), '2K(HORN ASP)', en, p_1_4, n, asp)),
        ajouter(domaine_initial(p('2K(HORN ASP)', en, p_1_4), [100000103, 100000401],
                                clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2K(HORN ASP)', en, p_1_4), [100000103], fixe)),
        ajouter(appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_4), p('2K(HORN ASP)', fr, cle('HORN ASP')),
                            vitale([p('2K(HORN ASP)', en, p_1_1)-p('2K(HORN ASP)', fr, p_1_1),
                                    p('2K(HORN ASP)', en, p_1_4)-p('2K(HORN ASP)', fr, cle('HORN ASP'))]))),
        ajouter(premisse(appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_4), p('2K(HORN ASP)', fr, cle('HORN ASP'))),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(exclusion(p('2K(HORN ASP)', en, p_1_4), 100000401, trad(p('2K(HORN ASP)', fr, cle('HORN ASP'))),
                          [exhaustif(sens(en, n, asp)),
                           appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_4), p('2K(HORN ASP)', fr, cle('HORN ASP'))),
                           sens(en, asp, 100000103), sens(fr, aspic, 100000103)])),
        ajouter(exclusion(p('2K(HORN ASP)', fr, cle('HORN ASP')), bot, trad(p('2K(HORN ASP)', en, p_1_4)),
                          [exhaustif(sens(en, n, asp)),
                           appariement('2K(HORN ASP)', p('2K(HORN ASP)', en, p_1_4), p('2K(HORN ASP)', fr, cle('HORN ASP'))),
                           sens(en, asp, 100000103), sens(fr, aspic, 100000103)])),
        retirer(domaine(p('2K(HORN ASP)', fr, cle('HORN ASP')), _, _)),
        ajouter(domaine(p('2K(HORN ASP)', fr, cle('HORN ASP')), [100000103], fixe))],
       [violation(point_non_conforme(p('2K(HORN ASP)', en, p_1_4), mot_d_une_cle_sans_sens)),
        violation(appariement_refuse(arete_sur_un_point_non_conforme(_, _, _))),
        refus(p('2K(HORN ASP)', en, p_1_4), 100000401, point_non_conforme(mot_d_une_cle_sans_sens)),
        refus(p('2K(HORN ASP)', fr, cle('HORN ASP')), bot, arete_sur_un_point_non_conforme(_, _, _))]).

% un numéral est un mot plein : avec « 12 », dandelion–pissenlit n'est pas vitale
mutant(numeral_oublie_du_graphe,
       [ajouter(appariement('2N', p('2N', en, p_1_1), p('2N', fr, p_1_1), vitale([p('2N', en, p_1_1)-p('2N', fr, p_1_1)]))),
        ajouter(premisse(appariement('2N', p('2N', en, p_1_1), p('2N', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, dandelion)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, dandelion, 100000301), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, pissenlit, 100000301), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2N', fr, p_1_1), bot, trad(p('2N', en, p_1_1)),
                          [exhaustif(sens(en, n, dandelion)), appariement('2N', p('2N', en, p_1_1), p('2N', fr, p_1_1)),
                           sens(en, dandelion, 100000301), sens(fr, pissenlit, 100000301)])),
        retirer(domaine(p('2N', fr, p_1_1), _, _)),
        ajouter(domaine(p('2N', fr, p_1_1), [100000301], fixe))],
       [refus(p('2N', fr, p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _))]).

% l'arête doit être vitale pour chaque libellé : le second (« … - AA - dent-de-lion ») ajoute un concurrent
mutant(arete_non_vitale_dans_le_second_libelle,
       [ajouter(appariement('2L', p('2L', en, p_1_1), p('2L', fr, p_1_1), vitale([p('2L', en, p_1_1)-p('2L', fr, p_1_1)]))),
        ajouter(premisse(appariement('2L', p('2L', en, p_1_1), p('2L', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, dandelion)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, dandelion, 100000301), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, pissenlit, 100000301), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2L', fr, p_1_1), bot, trad(p('2L', en, p_1_1)),
                          [exhaustif(sens(en, n, dandelion)), appariement('2L', p('2L', en, p_1_1), p('2L', fr, p_1_1)),
                           sens(en, dandelion, 100000301), sens(fr, pissenlit, 100000301)])),
        retirer(domaine(p('2L', fr, p_1_1), _, _)),
        ajouter(domaine(p('2L', fr, p_1_1), [100000301], fixe))],
       [refus(p('2L', fr, p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _))]).

% un mot du seul second libellé n'est pas un point
mutant(point_sur_un_mot_du_second_libelle,
       [ajouter(point(p('2L', fr, r3_1_1), '2L', fr, r3_1_1, n, 'dent-de-lion')),
        ajouter(domaine_initial(p('2L', fr, r3_1_1), [100000301, bot], ouvert)),
        ajouter(domaine(p('2L', fr, r3_1_1), [100000301], fixe)),
        ajouter(exclusion(p('2L', fr, r3_1_1), bot, trad(p('2L', en, p_1_1)), [exhaustif(sens(en, n, dandelion))])),
        ajouter(premisse(exhaustif(sens(en, n, dandelion)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))],
       [violation(point_non_conforme(p('2L', fr, r3_1_1), mot_d_un_second_libelle)),
        refus(p('2L', fr, r3_1_1), bot, point_non_conforme(mot_d_un_second_libelle))]).

% « serpents : vipère » et « serpents : aspic » : les clés diffèrent ; aucun point de clé en français
mutant(point_de_cle_malgre_des_cles_divergentes,
       [ajouter(point(p('2M(VIPER)', fr, cle('VIPER')), '2M(VIPER)', fr, cle('VIPER'), n, 'vipère')),
        ajouter(domaine_initial(p('2M(VIPER)', fr, cle('VIPER')), [100000102, bot], ouvert)),
        ajouter(domaine(p('2M(VIPER)', fr, cle('VIPER')), [100000102, 100000201], ouvert)),
        ajouter(temoin(comp(p('2M(VIPER)', fr, cle('VIPER'))), [p('2M(VIPER)', fr, cle('VIPER'))-100000102])),
        ajouter(appariement('2M(VIPER)', p('2M(VIPER)', en, cle('VIPER')), p('2M(VIPER)', fr, cle('VIPER')),
                            vitale([p('2M(VIPER)', en, cle('VIPER'))-p('2M(VIPER)', fr, cle('VIPER'))]))),
        ajouter(premisse(appariement('2M(VIPER)', p('2M(VIPER)', en, cle('VIPER')), p('2M(VIPER)', fr, cle('VIPER'))),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(exclusion(p('2M(VIPER)', fr, cle('VIPER')), bot, trad(p('2M(VIPER)', en, cle('VIPER'))),
                          [exhaustif(sens(en, n, viper)),
                           appariement('2M(VIPER)', p('2M(VIPER)', en, cle('VIPER')), p('2M(VIPER)', fr, cle('VIPER'))),
                           sens(en, viper, 100000102), sens(fr, 'vipère', 100000102)]))],
       [violation(point_non_conforme(p('2M(VIPER)', fr, cle('VIPER')), cles_divergentes)),
        refus(p('2M(VIPER)', fr, cle('VIPER')), bot, point_non_conforme(cles_divergentes))]).

% --- § 4.7, arbitrage après la revue ciblée (point B1) : le mot d'un point ne masque aucun jeton --------------------------
% « tiara and brow » / « front » (la forme de 11D353) : aucune arête n'est vitale. La fausse exclusion retire de « front » un
% sens de brow (100000513) et bot, en présentant tiara-front comme vitale.

% M1 de la revue : le point « brow » reçoit le mot 'Brow', sans sens dans K. Le graphe déclaré est celui d'où brow a disparu
mutant(mot_de_point_en_majuscule,
       [retirer(point(p('2P',en,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2P',en,p_1_3), _, _)),
        retirer(domaine(p('2P',en,p_1_3), _, _)), retirer(temoin(comp(p('2P',en,p_1_3)), _)),
        ajouter(point(p('2P',en,p_1_3), '2P', en, p_1_3, n, 'Brow')), ajouter(domaine_initial(p('2P',en,p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2P',en,p_1_3), [bot], inchange)), ajouter(temoin(comp(p('2P',en,p_1_3)), [p('2P',en,p_1_3)-bot])),
        ajouter(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1), vitale([p('2P',en,p_1_1)-p('2P',fr,p_1_1)]))),
        ajouter(premisse(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2P',fr,p_1_1), 100000513, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2P',fr,p_1_1), bot, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2P',fr,p_1_1), _, _)), ajouter(domaine(p('2P',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2P',en,p_1_1)), _)), retirer(temoin(comp(p('2P',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2P',en,p_1_1)), [p('2P',en,p_1_1)-100000512, p('2P',fr,p_1_1)-100000512]))],
       [refus(p('2P',fr,p_1_1), 100000513, graphe_different(_)),
        refus(p('2P',fr,p_1_1), bot, graphe_different(_)),
        violation(appariement_refuse(graphe_different(_)))]).

% le même, le graphe des points déclaré avec l'arête de brow : l'arête tiara-front n'est pas vitale
mutant(mot_de_point_en_majuscule_graphe_complet_declare,
       [retirer(point(p('2P',en,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2P',en,p_1_3), _, _)),
        retirer(domaine(p('2P',en,p_1_3), _, _)), retirer(temoin(comp(p('2P',en,p_1_3)), _)),
        ajouter(point(p('2P',en,p_1_3), '2P', en, p_1_3, n, 'Brow')), ajouter(domaine_initial(p('2P',en,p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2P',en,p_1_3), [bot], inchange)), ajouter(temoin(comp(p('2P',en,p_1_3)), [p('2P',en,p_1_3)-bot])),
        ajouter(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1), vitale([p('2P',en,p_1_1)-p('2P',fr,p_1_1), p('2P',en,p_1_3)-p('2P',fr,p_1_1)]))),
        ajouter(premisse(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2P',fr,p_1_1), 100000513, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2P',fr,p_1_1), bot, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2P',fr,p_1_1), _, _)), ajouter(domaine(p('2P',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2P',en,p_1_1)), _)), retirer(temoin(comp(p('2P',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2P',en,p_1_1)), [p('2P',en,p_1_1)-100000512, p('2P',fr,p_1_1)-100000512]))],
       [refus(p('2P',fr,p_1_1), 100000513, arete_non_vitale(_, _, _)),
        refus(p('2P',fr,p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(appariement_refuse(arete_non_vitale(_, _, _)))]).

% M2 de la revue : le point « brow » est remplacé par le composé « and brow », sans sens dans K : il ne couvre rien
mutant(compose_fictif_sans_sens,
       [retirer(point(p('2P',en,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2P',en,p_1_3), _, _)),
        retirer(domaine(p('2P',en,p_1_3), _, _)), retirer(temoin(comp(p('2P',en,p_1_3)), _)),
        ajouter(point(p('2P',en,[p_1_2, p_1_3]), '2P', en, [p_1_2, p_1_3], n, 'and brow')), ajouter(domaine_initial(p('2P',en,[p_1_2, p_1_3]), [bot], ouvert)),
        ajouter(domaine(p('2P',en,[p_1_2, p_1_3]), [bot], inchange)), ajouter(temoin(comp(p('2P',en,[p_1_2, p_1_3])), [p('2P',en,[p_1_2, p_1_3])-bot])),
        ajouter(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1), vitale([p('2P',en,p_1_1)-p('2P',fr,p_1_1)]))),
        ajouter(premisse(appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2P',fr,p_1_1), 100000513, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2P',fr,p_1_1), bot, trad(p('2P',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2P', p('2P',en,p_1_1), p('2P',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2P',fr,p_1_1), _, _)), ajouter(domaine(p('2P',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2P',en,p_1_1)), _)), retirer(temoin(comp(p('2P',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2P',en,p_1_1)), [p('2P',en,p_1_1)-100000512, p('2P',fr,p_1_1)-100000512]))],
       [refus(p('2P',fr,p_1_1), 100000513, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        refus(p('2P',fr,p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        violation(appariement_refuse(arete_non_vitale_avec_tous_les_mots(_, _, _)))]).

% « frontal et bandeaux » : le point « bandeaux » reçoit la forme du pluriel, sans sens dans WOLF ; le lemme en a un
mutant(mot_de_point_au_pluriel_sans_sens,
       [retirer(point(p('2Q',fr,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2Q',fr,p_1_3), _, _)),
        retirer(domaine(p('2Q',fr,p_1_3), _, _)), retirer(temoin(comp(p('2Q',fr,p_1_3)), _)),
        ajouter(point(p('2Q',fr,p_1_3), '2Q', fr, p_1_3, n, bandeaux)), ajouter(domaine_initial(p('2Q',fr,p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2Q',fr,p_1_3), [bot], inchange)), ajouter(temoin(comp(p('2Q',fr,p_1_3)), [p('2Q',fr,p_1_3)-bot])),
        ajouter(appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1), vitale([p('2Q',en,p_1_1)-p('2Q',fr,p_1_1)]))),
        ajouter(premisse(appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, circlet)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, circlet, 100000522), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, frontal, 100000522), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q',fr,p_1_1), 100000523, trad(p('2Q',en,p_1_1)),
                         [exhaustif(sens(en, n, circlet)), appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)),
                  sens(en, circlet, 100000522), sens(fr, frontal, 100000522)])),
        ajouter(exclusion(p('2Q',fr,p_1_1), bot, trad(p('2Q',en,p_1_1)),
                         [exhaustif(sens(en, n, circlet)), appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)),
                  sens(en, circlet, 100000522), sens(fr, frontal, 100000522)])),
        retirer(domaine(p('2Q',fr,p_1_1), _, _)), ajouter(domaine(p('2Q',fr,p_1_1), [100000521, 100000522], ouvert)),
        retirer(temoin(comp(p('2Q',en,p_1_1)), _)), retirer(temoin(comp(p('2Q',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2Q',en,p_1_1)), [p('2Q',en,p_1_1)-100000522, p('2Q',fr,p_1_1)-100000522]))],
       [refus(p('2Q',fr,p_1_1), 100000523, graphe_different(_)),
        refus(p('2Q',fr,p_1_1), bot, graphe_different(_)),
        violation(appariement_refuse(graphe_different(_)))]).

% le même, le graphe des points déclaré en entier
mutant(mot_de_point_au_pluriel_sans_sens_graphe_complet_declare,
       [retirer(point(p('2Q',fr,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2Q',fr,p_1_3), _, _)),
        retirer(domaine(p('2Q',fr,p_1_3), _, _)), retirer(temoin(comp(p('2Q',fr,p_1_3)), _)),
        ajouter(point(p('2Q',fr,p_1_3), '2Q', fr, p_1_3, n, bandeaux)), ajouter(domaine_initial(p('2Q',fr,p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2Q',fr,p_1_3), [bot], inchange)), ajouter(temoin(comp(p('2Q',fr,p_1_3)), [p('2Q',fr,p_1_3)-bot])),
        ajouter(appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1), vitale([p('2Q',en,p_1_1)-p('2Q',fr,p_1_1), p('2Q',en,p_1_1)-p('2Q',fr,p_1_3)]))),
        ajouter(premisse(appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, circlet)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, circlet, 100000522), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, frontal, 100000522), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q',fr,p_1_1), 100000523, trad(p('2Q',en,p_1_1)),
                         [exhaustif(sens(en, n, circlet)), appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)),
                  sens(en, circlet, 100000522), sens(fr, frontal, 100000522)])),
        ajouter(exclusion(p('2Q',fr,p_1_1), bot, trad(p('2Q',en,p_1_1)),
                         [exhaustif(sens(en, n, circlet)), appariement('2Q', p('2Q',en,p_1_1), p('2Q',fr,p_1_1)),
                  sens(en, circlet, 100000522), sens(fr, frontal, 100000522)])),
        retirer(domaine(p('2Q',fr,p_1_1), _, _)), ajouter(domaine(p('2Q',fr,p_1_1), [100000521, 100000522], ouvert)),
        retirer(temoin(comp(p('2Q',en,p_1_1)), _)), retirer(temoin(comp(p('2Q',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2Q',en,p_1_1)), [p('2Q',en,p_1_1)-100000522, p('2Q',fr,p_1_1)-100000522]))],
       [refus(p('2Q',fr,p_1_1), 100000523, arete_non_vitale(_, _, _)),
        refus(p('2Q',fr,p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(appariement_refuse(arete_non_vitale(_, _, _)))]).

% « brows » mal lemmatisé : ni la forme ni le lemme n'ont de sens, le mot retenu « brow » en a ; il entre dans l'union
mutant(concurrent_porte_par_le_seul_mot_retenu,
       [ajouter(appariement('2S', p('2S',en,p_1_1), p('2S',fr,p_1_1), vitale([p('2S',en,p_1_1)-p('2S',fr,p_1_1)]))),
        ajouter(premisse(appariement('2S', p('2S',en,p_1_1), p('2S',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2S',fr,p_1_1), 100000513, trad(p('2S',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2S', p('2S',en,p_1_1), p('2S',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2S',fr,p_1_1), bot, trad(p('2S',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2S', p('2S',en,p_1_1), p('2S',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2S',fr,p_1_1), _, _)), ajouter(domaine(p('2S',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2S',en,p_1_1)), _)), retirer(temoin(comp(p('2S',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2S',en,p_1_1)), [p('2S',en,p_1_1)-100000512, p('2S',fr,p_1_1)-100000512]))],
       [refus(p('2S',fr,p_1_1), 100000513, graphe_different(_)),
        refus(p('2S',fr,p_1_1), bot, graphe_different(_)),
        violation(appariement_refuse(graphe_different(_)))]).

% « brow » lemmatisé « braw », sans point : la forme a un sens ; le jeton reste un concurrent
mutant(concurrent_porte_par_la_seule_forme,
       [ajouter(appariement('2T', p('2T',en,p_1_1), p('2T',fr,p_1_1), vitale([p('2T',en,p_1_1)-p('2T',fr,p_1_1)]))),
        ajouter(premisse(appariement('2T', p('2T',en,p_1_1), p('2T',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2T',fr,p_1_1), 100000513, trad(p('2T',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2T', p('2T',en,p_1_1), p('2T',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2T',fr,p_1_1), bot, trad(p('2T',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2T', p('2T',en,p_1_1), p('2T',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2T',fr,p_1_1), _, _)), ajouter(domaine(p('2T',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2T',en,p_1_1)), _)), retirer(temoin(comp(p('2T',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2T',en,p_1_1)), [p('2T',en,p_1_1)-100000512, p('2T',fr,p_1_1)-100000512]))],
       [refus(p('2T',fr,p_1_1), 100000513, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        refus(p('2T',fr,p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        violation(appariement_refuse(arete_non_vitale_avec_tous_les_mots(_, _, _)))]).

% la même occurrence écrite deux fois (p_1_1 et [p_1_1]) donnerait deux sommets pour un seul jeton
mutant(jeton_en_double_par_une_ancre_en_liste,
       [ajouter(point(p('2P',fr,[p_1_1]), '2P', fr, [p_1_1], n, front)),
        ajouter(domaine_initial(p('2P',fr,[p_1_1]), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2P',fr,[p_1_1]), [100000512, 100000513, bot], inchange)),
        ajouter(temoin(comp(p('2P',fr,[p_1_1])), [p('2P',fr,[p_1_1])-100000512]))],
       [violation(point_non_conforme(p('2P',fr,[p_1_1]), ancre_non_canonique))]).

% « finger ring » a un sens et couvre ses jetons : un point sur « ring » compterait ce jeton une seconde fois
mutant(jeton_partage_entre_un_compose_et_un_point,
       [ajouter(point(p('2R',en,[p_1_1, p_1_2]), '2R', en, [p_1_1, p_1_2], n, 'finger ring')),
        ajouter(domaine_initial(p('2R',en,[p_1_1, p_1_2]), [100000531], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2R',en,[p_1_1, p_1_2]), [100000531], fixe)),
        ajouter(temoin(comp(p('2R',en,[p_1_1, p_1_2])), [p('2R',en,[p_1_1, p_1_2])-100000531])),
        ajouter(point(p('2R',en,p_1_2), '2R', en, p_1_2, n, ring)),
        ajouter(domaine_initial(p('2R',en,p_1_2), [100000531], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2R',en,p_1_2), [100000531], fixe)),
        ajouter(temoin(comp(p('2R',en,p_1_2)), [p('2R',en,p_1_2)-100000531]))],
       [violation(jeton_dans_deux_points('2R', en, _, _))]).

% --- § 4.7, arbitrages après la contre-vérification : composé contigu, mot retenu recalculé, inventaire sans casse ----------
% N1 : « tiara and brow » / « front et bases ». Le point « bases » reçoit « bas », ni la forme ni le lemme ; WOLF donne à
% « bas » un sens de brow : brow s'apparierait à « bases » et tiara-front deviendrait vitale
mutant(n1_mot_retenu_qui_ajoute_un_sens,
       [retirer(point(p('2U',fr,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2U',fr,p_1_3), _, _)),
        retirer(domaine(p('2U',fr,p_1_3), _, _)), retirer(temoin(comp(p('2U',fr,p_1_3)), _)),
        ajouter(point(p('2U',fr,p_1_3), '2U', fr, p_1_3, n, bas)), ajouter(domaine_initial(p('2U',fr,p_1_3), [100000513, bot], ouvert)),
        ajouter(domaine(p('2U',fr,p_1_3), [100000513, bot], inchange)), ajouter(temoin(comp(p('2U',fr,p_1_3)), [p('2U',fr,p_1_3)-100000513])),
        ajouter(appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1), vitale([p('2U',en,p_1_1)-p('2U',fr,p_1_1), p('2U',en,p_1_3)-p('2U',fr,p_1_1), p('2U',en,p_1_3)-p('2U',fr,p_1_3)]))),
        ajouter(premisse(appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2U',fr,p_1_1), 100000513, trad(p('2U',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2U',fr,p_1_1), bot, trad(p('2U',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2U',fr,p_1_1), _, _)), ajouter(domaine(p('2U',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2U',en,p_1_1)), _)), retirer(temoin(comp(p('2U',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2U',en,p_1_1)), [p('2U',en,p_1_1)-100000512, p('2U',fr,p_1_1)-100000512]))],
       [refus(p('2U',fr,p_1_1), 100000513, graphe_different(_)),
        refus(p('2U',fr,p_1_1), bot, graphe_different(_)),
        violation(point_non_conforme(p('2U',fr,p_1_3), mot_non_conforme))]).

% N1, le graphe des seuls points légitimes déclaré : l'arête tiara-front n'y est pas vitale
mutant(n1_mot_retenu_qui_ajoute_un_sens_graphe_sans_lui,
       [retirer(point(p('2U',fr,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2U',fr,p_1_3), _, _)),
        retirer(domaine(p('2U',fr,p_1_3), _, _)), retirer(temoin(comp(p('2U',fr,p_1_3)), _)),
        ajouter(point(p('2U',fr,p_1_3), '2U', fr, p_1_3, n, bas)), ajouter(domaine_initial(p('2U',fr,p_1_3), [100000513, bot], ouvert)),
        ajouter(domaine(p('2U',fr,p_1_3), [100000513, bot], inchange)), ajouter(temoin(comp(p('2U',fr,p_1_3)), [p('2U',fr,p_1_3)-100000513])),
        ajouter(appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1), vitale([p('2U',en,p_1_1)-p('2U',fr,p_1_1), p('2U',en,p_1_3)-p('2U',fr,p_1_1)]))),
        ajouter(premisse(appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2U',fr,p_1_1), 100000513, trad(p('2U',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2U',fr,p_1_1), bot, trad(p('2U',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2U', p('2U',en,p_1_1), p('2U',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2U',fr,p_1_1), _, _)), ajouter(domaine(p('2U',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2U',en,p_1_1)), _)), retirer(temoin(comp(p('2U',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2U',en,p_1_1)), [p('2U',en,p_1_1)-100000512, p('2U',fr,p_1_1)-100000512]))],
       [refus(p('2U',fr,p_1_1), 100000513, arete_non_vitale(_, _, _)),
        refus(p('2U',fr,p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(point_non_conforme(p('2U',fr,p_1_3), mot_non_conforme))]).

% N3 : « tiara and brow and band » / « front ». « brow » et « band », non contigus, deviennent le composé « browband » (un
% sens dans K) : brow disparaîtrait des deux graphes
mutant(n3_compose_non_contigu,
       [retirer(point(p('2V',en,p_1_3), _, _, _, _, _)), retirer(domaine_initial(p('2V',en,p_1_3), _, _)),
        retirer(domaine(p('2V',en,p_1_3), _, _)), retirer(temoin(comp(p('2V',en,p_1_3)), _)),
        retirer(point(p('2V',en,p_1_5), _, _, _, _, _)), retirer(domaine_initial(p('2V',en,p_1_5), _, _)),
        retirer(domaine(p('2V',en,p_1_5), _, _)), retirer(temoin(comp(p('2V',en,p_1_5)), _)),
        ajouter(point(p('2V',en,[p_1_3, p_1_5]), '2V', en, [p_1_3, p_1_5], n, browband)),
        ajouter(domaine_initial(p('2V',en,[p_1_3, p_1_5]), [100000515], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2V',en,[p_1_3, p_1_5]), [100000515], fixe)), ajouter(temoin(comp(p('2V',en,[p_1_3, p_1_5])), [p('2V',en,[p_1_3, p_1_5])-100000515])),
        ajouter(appariement('2V', p('2V',en,p_1_1), p('2V',fr,p_1_1), vitale([p('2V',en,p_1_1)-p('2V',fr,p_1_1)]))),
        ajouter(premisse(appariement('2V', p('2V',en,p_1_1), p('2V',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2V',fr,p_1_1), 100000513, trad(p('2V',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2V', p('2V',en,p_1_1), p('2V',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2V',fr,p_1_1), bot, trad(p('2V',en,p_1_1)),
                         [exhaustif(sens(en, n, tiara)), appariement('2V', p('2V',en,p_1_1), p('2V',fr,p_1_1)),
                  sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        retirer(domaine(p('2V',fr,p_1_1), _, _)), ajouter(domaine(p('2V',fr,p_1_1), [100000511, 100000512], ouvert)),
        retirer(temoin(comp(p('2V',en,p_1_1)), _)), retirer(temoin(comp(p('2V',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2V',en,p_1_1)), [p('2V',en,p_1_1)-100000512, p('2V',fr,p_1_1)-100000512]))],
       [refus(p('2V',fr,p_1_1), 100000513, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        refus(p('2V',fr,p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        violation(point_non_conforme(p('2V',en,[p_1_3, p_1_5]), compose_non_contigu))]).

% la casse : l'inventaire anglais fermé sans le synset du lemme « Cross » retirerait ce sens (et bot) à « croix »
mutant(casse_lemme_a_majuscule_hors_de_l_inventaire,
       [retirer(domaine_initial(p('2W',en,p_1_1), _, _)), ajouter(domaine_initial(p('2W',en,p_1_1), [100000551], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        retirer(domaine(p('2W',en,p_1_1), _, _)), ajouter(domaine(p('2W',en,p_1_1), [100000551], fixe)),
        ajouter(appariement('2W', p('2W',en,p_1_1), p('2W',fr,p_1_1), vitale([p('2W',en,p_1_1)-p('2W',fr,p_1_1)]))),
        ajouter(premisse(appariement('2W', p('2W',en,p_1_1), p('2W',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, cross)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, cross, 100000551), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, croix, 100000551), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2W',fr,p_1_1), 100000552, trad(p('2W',en,p_1_1)),
                         [exhaustif(sens(en, n, cross)), appariement('2W', p('2W',en,p_1_1), p('2W',fr,p_1_1)),
                  sens(en, cross, 100000551), sens(fr, croix, 100000551)])),
        ajouter(exclusion(p('2W',fr,p_1_1), bot, trad(p('2W',en,p_1_1)),
                         [exhaustif(sens(en, n, cross)), appariement('2W', p('2W',en,p_1_1), p('2W',fr,p_1_1)),
                  sens(en, cross, 100000551), sens(fr, croix, 100000551)])),
        retirer(domaine(p('2W',fr,p_1_1), _, _)), ajouter(domaine(p('2W',fr,p_1_1), [100000551], fixe)),
        retirer(temoin(comp(p('2W',en,p_1_1)), _)), retirer(temoin(comp(p('2W',fr,p_1_1)), _)),
        ajouter(temoin(comp(p('2W',en,p_1_1)), [p('2W',en,p_1_1)-100000551, p('2W',fr,p_1_1)-100000551]))],
       [refus(p('2W',fr,p_1_1), 100000552, valeur_avec_support(_)),
        refus(p('2W',fr,p_1_1), bot, liens_non_cites([sens(en, cross, 100000552), sens(fr, croix, 100000552)])),
        violation(domaine_initial_different(p('2W',en,p_1_1), _, _))]).

% --- § 4.8 : un retrait tient dans chaque lecture -----------------------------------------------------------------------

% BADGER : le sens à majuscule (« Badger ») absorbe le concurrent de brush ; à casse exacte, brush-blaireau n'est pas vitale
mutant(retrait_obtenu_seulement_sans_la_casse_badger,
       [ajouter(point(p('2X',en,p_1_1), '2X', en, p_1_1, n, brush)),
        ajouter(point(p('2X',en,p_1_3), '2X', en, p_1_3, n, badger)),
        ajouter(point(p('2X',fr,p_1_1), '2X', fr, p_1_1, n, blaireau)),
        ajouter(point(p('2X',fr,p_1_3), '2X', fr, p_1_3, n, habitant)),
        ajouter(domaine_initial(p('2X',en,p_1_1), [100000603], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2X',en,p_1_3), [100000601, 100000602], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2X',fr,p_1_1), [100000601, 100000603, bot], ouvert)),
        ajouter(domaine_initial(p('2X',fr,p_1_3), [100000602, bot], ouvert)),
        ajouter(domaine(p('2X',en,p_1_1), [100000603], fixe)),
        ajouter(domaine(p('2X',en,p_1_3), [100000601, 100000602], inchange)),
        ajouter(domaine(p('2X',fr,p_1_1), [100000603], fixe)),
        ajouter(domaine(p('2X',fr,p_1_3), [100000602, bot], inchange)),
        ajouter(appariement('2X', p('2X',en,p_1_1), p('2X',fr,p_1_1), vitale([p('2X',en,p_1_1)-p('2X',fr,p_1_1), p('2X',en,p_1_3)-p('2X',fr,p_1_1), p('2X',en,p_1_3)-p('2X',fr,p_1_3)]))),
        ajouter(premisse(appariement('2X', p('2X',en,p_1_1), p('2X',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, brush)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, brush, 100000603), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, blaireau, 100000603), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2X',fr,p_1_1), 100000601, trad(p('2X',en,p_1_1)), [exhaustif(sens(en, n, brush)), appariement('2X', p('2X',en,p_1_1), p('2X',fr,p_1_1)), sens(en, brush, 100000603), sens(fr, blaireau, 100000603)])),
        ajouter(exclusion(p('2X',fr,p_1_1), bot, trad(p('2X',en,p_1_1)), [exhaustif(sens(en, n, brush)), appariement('2X', p('2X',en,p_1_1), p('2X',fr,p_1_1)), sens(en, brush, 100000603), sens(fr, blaireau, 100000603)])),
        ajouter(temoin(comp(p('2X',en,p_1_1)), [p('2X',en,p_1_1)-100000603, p('2X',fr,p_1_1)-100000603])),
        ajouter(temoin(comp(p('2X',en,p_1_3)), [p('2X',en,p_1_3)-100000601])),
        ajouter(temoin(comp(p('2X',fr,p_1_3)), [p('2X',fr,p_1_3)-100000602]))],
       [refus(p('2X',fr,p_1_1), 100000601, valeur_avec_support(100000601)),
        refus(p('2X',fr,p_1_1), bot, valeur_avec_support(bot))]).

% « glasses » / « verre » : avec la forme, le verre à boire disparaît ; avec le lemme « glass », il reste
mutant(retrait_qui_depend_du_mot_retenu_glasses,
       [ajouter(point(p('2Z',en,p_1_1), '2Z', en, p_1_1, n, glasses)),
        ajouter(point(p('2Z',fr,p_1_1), '2Z', fr, p_1_1, n, verre)),
        ajouter(domaine_initial(p('2Z',en,p_1_1), [100000607], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Z',fr,p_1_1), [100000607, 100000608, bot], ouvert)),
        ajouter(domaine(p('2Z',en,p_1_1), [100000607], fixe)),
        ajouter(domaine(p('2Z',fr,p_1_1), [100000607], fixe)),
        ajouter(appariement('2Z', p('2Z',en,p_1_1), p('2Z',fr,p_1_1), vitale([p('2Z',en,p_1_1)-p('2Z',fr,p_1_1)]))),
        ajouter(premisse(appariement('2Z', p('2Z',en,p_1_1), p('2Z',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, glasses)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, glasses, 100000607), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, verre, 100000607), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Z',fr,p_1_1), 100000608, trad(p('2Z',en,p_1_1)), [exhaustif(sens(en, n, glasses)), appariement('2Z', p('2Z',en,p_1_1), p('2Z',fr,p_1_1)), sens(en, glasses, 100000607), sens(fr, verre, 100000607)])),
        ajouter(exclusion(p('2Z',fr,p_1_1), bot, trad(p('2Z',en,p_1_1)), [exhaustif(sens(en, n, glasses)), appariement('2Z', p('2Z',en,p_1_1), p('2Z',fr,p_1_1)), sens(en, glasses, 100000607), sens(fr, verre, 100000607)])),
        ajouter(temoin(comp(p('2Z',en,p_1_1)), [p('2Z',en,p_1_1)-100000607, p('2Z',fr,p_1_1)-100000607]))],
       [refus(p('2Z',fr,p_1_1), 100000608, valeur_avec_support(100000608)),
        violation(valeur_d_une_lecture_absente_du_restant(p('2Z',en,p_1_1), [100000608]))]).

% « tiara and head band » / « front » : le composé « head band », qu'aucun point n'emploie, concurrence tiara
mutant(retrait_obtenu_dans_la_seule_lecture_des_jetons_separes,
       [ajouter(point(p('2ZB',en,p_1_1), '2ZB', en, p_1_1, n, tiara)),
        ajouter(point(p('2ZB',en,p_1_3), '2ZB', en, p_1_3, n, head)),
        ajouter(point(p('2ZB',en,p_1_4), '2ZB', en, p_1_4, n, band)),
        ajouter(point(p('2ZB',fr,p_1_1), '2ZB', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2ZB',en,p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2ZB',en,p_1_3), [100000502], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2ZB',en,p_1_4), [100000516], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2ZB',fr,p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2ZB',en,p_1_1), [100000512], fixe)),
        ajouter(domaine(p('2ZB',en,p_1_3), [100000502], fixe)),
        ajouter(domaine(p('2ZB',en,p_1_4), [100000516], fixe)),
        ajouter(domaine(p('2ZB',fr,p_1_1), [100000512], fixe)),
        ajouter(appariement('2ZB', p('2ZB',en,p_1_1), p('2ZB',fr,p_1_1), vitale([p('2ZB',en,p_1_1)-p('2ZB',fr,p_1_1)]))),
        ajouter(premisse(appariement('2ZB', p('2ZB',en,p_1_1), p('2ZB',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2ZB',fr,p_1_1), 100000513, trad(p('2ZB',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZB', p('2ZB',en,p_1_1), p('2ZB',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2ZB',fr,p_1_1), bot, trad(p('2ZB',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZB', p('2ZB',en,p_1_1), p('2ZB',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2ZB',en,p_1_1), 100000511, trad(p('2ZB',fr,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZB', p('2ZB',en,p_1_1), p('2ZB',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2ZB',en,p_1_1)), [p('2ZB',en,p_1_1)-100000512, p('2ZB',fr,p_1_1)-100000512])),
        ajouter(temoin(comp(p('2ZB',en,p_1_3)), [p('2ZB',en,p_1_3)-100000502])),
        ajouter(temoin(comp(p('2ZB',en,p_1_4)), [p('2ZB',en,p_1_4)-100000516]))],
       [refus(p('2ZB',fr,p_1_1), 100000513, valeur_avec_support(100000513)),
        refus(p('2ZB',fr,p_1_1), bot, valeur_avec_support(bot)),
        refus(p('2ZB',en,p_1_1), 100000511, valeur_avec_support(100000511))]).

% « finger ring » / « bague » : avec « finger » et « ring » séparés, aucun point ne contraint « bague ». Ce cas, accepté au
% § 4.7, est refusé au § 4.8
mutant(retrait_obtenu_dans_la_seule_lecture_du_compose,
       [ajouter(point(p('2R',en,[p_1_1, p_1_2]), '2R', en, [p_1_1, p_1_2], n, 'finger ring')),
        ajouter(point(p('2R',fr,p_1_1), '2R', fr, p_1_1, n, bague)),
        ajouter(domaine_initial(p('2R',en,[p_1_1, p_1_2]), [100000531], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2R',fr,p_1_1), [100000531, bot], ouvert)),
        ajouter(domaine(p('2R',en,[p_1_1, p_1_2]), [100000531], fixe)),
        ajouter(domaine(p('2R',fr,p_1_1), [100000531], fixe)),
        ajouter(appariement('2R', p('2R',en,[p_1_1, p_1_2]), p('2R',fr,p_1_1), vitale([p('2R',en,[p_1_1, p_1_2])-p('2R',fr,p_1_1)]))),
        ajouter(premisse(appariement('2R', p('2R',en,[p_1_1, p_1_2]), p('2R',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, 'finger ring')), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, 'finger ring', 100000531), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, bague, 100000531), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2R',fr,p_1_1), bot, trad(p('2R',en,[p_1_1, p_1_2])), [exhaustif(sens(en, n, 'finger ring')), appariement('2R', p('2R',en,[p_1_1, p_1_2]), p('2R',fr,p_1_1)), sens(en, 'finger ring', 100000531), sens(fr, bague, 100000531)])),
        ajouter(temoin(comp(p('2R',en,[p_1_1, p_1_2])), [p('2R',en,[p_1_1, p_1_2])-100000531, p('2R',fr,p_1_1)-100000531]))],
       [refus(p('2R',fr,p_1_1), bot, valeur_avec_support(bot))]).

% variante sans entrée : « diadems » et « diadem » n'ont aucun sens ; la seule lecture est ouverte et ne retire rien
mutant(retrait_par_un_inventaire_sans_aucune_entree,
       [ajouter(point(p('2ZC',en,p_1_1), '2ZC', en, p_1_1, n, diadem)),
        ajouter(point(p('2ZC',fr,p_1_1), '2ZC', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2ZC',en,p_1_1), [bot], ouvert)),
        ajouter(domaine_initial(p('2ZC',fr,p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2ZC',en,p_1_1), [bot], inchange)),
        ajouter(domaine(p('2ZC',fr,p_1_1), [100000512], fixe)),
        ajouter(appariement('2ZC', p('2ZC',en,p_1_1), p('2ZC',fr,p_1_1), vitale([p('2ZC',en,p_1_1)-p('2ZC',fr,p_1_1)]))),
        ajouter(premisse(appariement('2ZC', p('2ZC',en,p_1_1), p('2ZC',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, diadem)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, diadem, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2ZC',fr,p_1_1), 100000513, trad(p('2ZC',en,p_1_1)), [exhaustif(sens(en, n, diadem)), appariement('2ZC', p('2ZC',en,p_1_1), p('2ZC',fr,p_1_1)), sens(en, diadem, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2ZC',fr,p_1_1), bot, trad(p('2ZC',en,p_1_1)), [exhaustif(sens(en, n, diadem)), appariement('2ZC', p('2ZC',en,p_1_1), p('2ZC',fr,p_1_1)), sens(en, diadem, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2ZC',en,p_1_1)), [p('2ZC',en,p_1_1)-100000512, p('2ZC',fr,p_1_1)-100000512]))],
       [refus(p('2ZC',fr,p_1_1), 100000513, inventaire_non_declare_clos(_)),
        violation(premisse_enregistree_non_fondee(inventaire_non_declare_clos(_)))]).

% composé au sens large : « strike a blow » (verbe de K) couvre « blow », que ses jetons seuls opposent à « coup »
mutant(retrait_qu_un_compose_verbal_evite,
       [ajouter(point(p('2ZD',en,p_1_3), '2ZD', en, p_1_3, n, blow)),
        ajouter(point(p('2ZD',fr,p_1_1), '2ZD', fr, p_1_1, n, coup)),
        ajouter(domaine_initial(p('2ZD',en,p_1_3), [100000702, 100000703], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2ZD',fr,p_1_1), [100000702, 100000704, bot], ouvert)),
        ajouter(domaine(p('2ZD',en,p_1_3), [100000702, 100000703], inchange)),
        ajouter(domaine(p('2ZD',fr,p_1_1), [100000702, 100000703], ouvert)),
        ajouter(appariement('2ZD', p('2ZD',en,p_1_3), p('2ZD',fr,p_1_1), vitale([p('2ZD',en,p_1_3)-p('2ZD',fr,p_1_1)]))),
        ajouter(premisse(appariement('2ZD', p('2ZD',en,p_1_3), p('2ZD',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, blow)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, blow, 100000702), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, coup, 100000702), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2ZD',fr,p_1_1), 100000704, trad(p('2ZD',en,p_1_3)), [exhaustif(sens(en, n, blow)), appariement('2ZD', p('2ZD',en,p_1_3), p('2ZD',fr,p_1_1)), sens(en, blow, 100000702), sens(fr, coup, 100000702)])),
        ajouter(exclusion(p('2ZD',fr,p_1_1), bot, trad(p('2ZD',en,p_1_3)), [exhaustif(sens(en, n, blow)), appariement('2ZD', p('2ZD',en,p_1_3), p('2ZD',fr,p_1_1)), sens(en, blow, 100000702), sens(fr, coup, 100000702)])),
        ajouter(temoin(comp(p('2ZD',en,p_1_3)), [p('2ZD',en,p_1_3)-100000702, p('2ZD',fr,p_1_1)-100000702]))],
       [refus(p('2ZD',fr,p_1_1), 100000704, valeur_avec_support(100000704)),
        refus(p('2ZD',fr,p_1_1), bot, valeur_avec_support(bot))]).

% « head-bands » (lemme fautif, sans entrée) a la base « head-band » : il concurrence tiara auprès de « front »
mutant(retrait_obtenu_sans_la_forme_de_base_d_un_pluriel_a_trait_d_union,
       [ajouter(point(p('2ZE',en,p_1_1), '2ZE', en, p_1_1, n, tiara)),
        ajouter(point(p('2ZE',fr,p_1_1), '2ZE', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2ZE',en,p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2ZE',fr,p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2ZE',en,p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2ZE',fr,p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2ZE', p('2ZE',en,p_1_1), p('2ZE',fr,p_1_1), vitale([p('2ZE',en,p_1_1)-p('2ZE',fr,p_1_1)]))),
        ajouter(premisse(appariement('2ZE', p('2ZE',en,p_1_1), p('2ZE',fr,p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2ZE',fr,p_1_1), 100000513, trad(p('2ZE',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZE', p('2ZE',en,p_1_1), p('2ZE',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2ZE',fr,p_1_1), bot, trad(p('2ZE',en,p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2ZE', p('2ZE',en,p_1_1), p('2ZE',fr,p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2ZE',en,p_1_1)), [p('2ZE',en,p_1_1)-100000512, p('2ZE',fr,p_1_1)-100000512]))],
       [refus(p('2ZE',fr,p_1_1), 100000513, arete_non_vitale_avec_tous_les_mots(_, _, _)),
        refus(p('2ZE',fr,p_1_1), bot, arete_non_vitale_avec_tous_les_mots(_, _, _))]).

% --- la revue finale : union des formes de base (NF1) et singulier régulier français (NF2) ----------------------------

% NF1 : « tiara and browses » / « front ». « browses » a les bases « browse » (règle s) et « brows » (règle ses) ; « brows »
% a le sens que « front » partage. morphy (première règle) ne gardait que « browse »
mutant(nf1_browses,
       [ajouter(point(p('2Q1', en, p_1_3), '2Q1', en, p_1_3, n, browse)),
        ajouter(domaine_initial(p('2Q1', en, p_1_3), [100000591], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2Q1', en, p_1_3), [100000591], fixe)),
        ajouter(temoin(comp(p('2Q1', en, p_1_3)), [p('2Q1', en, p_1_3)-100000591])),
        ajouter(point(p('2Q1', en, p_1_1), '2Q1', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q1', fr, p_1_1), '2Q1', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q1', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q1', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q1', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q1', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1), vitale([p('2Q1', en, p_1_1)-p('2Q1', fr, p_1_1)]))),
        ajouter(premisse(appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q1', fr, p_1_1), 100000513, trad(p('2Q1', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q1', fr, p_1_1), bot, trad(p('2Q1', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q1', en, p_1_1)), [p('2Q1', en, p_1_1)-100000512, p('2Q1', fr, p_1_1)-100000512]))],
       [refus(p('2Q1', fr, p_1_1), 100000513, graphe_different(_)),
        refus(p('2Q1', fr, p_1_1), bot, graphe_different(_)),
        violation(domaine_initial_different(p('2Q1', en, p_1_3), _, _))]).

% le même, l'arête du concurrent déclarée : le retrait n'est pas obtenu dans la lecture « brows »
mutant(nf1_browses_graphe_complet,
       [ajouter(point(p('2Q1', en, p_1_3), '2Q1', en, p_1_3, n, browse)),
        ajouter(domaine_initial(p('2Q1', en, p_1_3), [100000591], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine(p('2Q1', en, p_1_3), [100000591], fixe)),
        ajouter(temoin(comp(p('2Q1', en, p_1_3)), [p('2Q1', en, p_1_3)-100000591])),
        ajouter(point(p('2Q1', en, p_1_1), '2Q1', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q1', fr, p_1_1), '2Q1', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q1', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q1', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q1', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q1', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1), vitale([p('2Q1', en, p_1_1)-p('2Q1', fr, p_1_1), p('2Q1', en, p_1_3)-p('2Q1', fr, p_1_1)]))),
        ajouter(premisse(appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q1', fr, p_1_1), 100000513, trad(p('2Q1', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q1', fr, p_1_1), bot, trad(p('2Q1', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q1', p('2Q1', en, p_1_1), p('2Q1', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q1', en, p_1_1)), [p('2Q1', en, p_1_1)-100000512, p('2Q1', fr, p_1_1)-100000512]))],
       [refus(p('2Q1', fr, p_1_1), 100000513, valeur_avec_support(100000513)),
        refus(p('2Q1', fr, p_1_1), bot, valeur_avec_support(bot))]).

% NF2 : « tiara » / « front et bandelettes », lemme fautif « bandelettes » : le singulier régulier « bandelette » a le
% sens de tiara et concurrence « front »
mutant(nf2_bandelettes,
       [ajouter(point(p('2Q3', fr, p_1_3), '2Q3', fr, p_1_3, n, bandelettes)),
        ajouter(domaine_initial(p('2Q3', fr, p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2Q3', fr, p_1_3), [bot], inchange)),
        ajouter(temoin(comp(p('2Q3', fr, p_1_3)), [p('2Q3', fr, p_1_3)-bot])),
        ajouter(point(p('2Q3', en, p_1_1), '2Q3', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q3', fr, p_1_1), '2Q3', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q3', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q3', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q3', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q3', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1), vitale([p('2Q3', en, p_1_1)-p('2Q3', fr, p_1_1)]))),
        ajouter(premisse(appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q3', fr, p_1_1), 100000513, trad(p('2Q3', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q3', fr, p_1_1), bot, trad(p('2Q3', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q3', en, p_1_1)), [p('2Q3', en, p_1_1)-100000512, p('2Q3', fr, p_1_1)-100000512]))],
       [refus(p('2Q3', fr, p_1_1), 100000513, graphe_different(_)),
        refus(p('2Q3', fr, p_1_1), bot, graphe_different(_)),
        violation(domaine_initial_different(p('2Q3', fr, p_1_3), _, _))]).

% le même, l'arête du concurrent déclarée : « tiara » a deux voisins dans toute lecture, l'arête n'est vitale dans aucune
mutant(nf2_bandelettes_graphe_complet,
       [ajouter(point(p('2Q3', fr, p_1_3), '2Q3', fr, p_1_3, n, bandelettes)),
        ajouter(domaine_initial(p('2Q3', fr, p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2Q3', fr, p_1_3), [bot], inchange)),
        ajouter(temoin(comp(p('2Q3', fr, p_1_3)), [p('2Q3', fr, p_1_3)-bot])),
        ajouter(point(p('2Q3', en, p_1_1), '2Q3', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q3', fr, p_1_1), '2Q3', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q3', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q3', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q3', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q3', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1), vitale([p('2Q3', en, p_1_1)-p('2Q3', fr, p_1_1), p('2Q3', en, p_1_1)-p('2Q3', fr, p_1_3)]))),
        ajouter(premisse(appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q3', fr, p_1_1), 100000513, trad(p('2Q3', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q3', fr, p_1_1), bot, trad(p('2Q3', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q3', p('2Q3', en, p_1_1), p('2Q3', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q3', en, p_1_1)), [p('2Q3', en, p_1_1)-100000512, p('2Q3', fr, p_1_1)-100000512]))],
       [refus(p('2Q3', fr, p_1_1), 100000513, arete_non_vitale(_, _, _)),
        refus(p('2Q3', fr, p_1_1), bot, arete_non_vitale(_, _, _))]).


% --- la contre-revue : l'exception au séparateur près (NFG) et le singulier français dans chaque casse (NFC) -------------

% NFG : « tiara and men-of-war » / « front ». La liste d'exceptions écrit « men_of_war » : le mot à traits d'union a la base
% « man of war », sens que « front » partage. La recherche littérale de « men-of-war » ne la trouvait pas
mutant(nfg_men_of_war,
       [ajouter(point(p('2Q7', en, p_1_3), '2Q7', en, p_1_3, n, 'men-of-war')),
        ajouter(domaine_initial(p('2Q7', en, p_1_3), [bot], ouvert)),
        ajouter(domaine(p('2Q7', en, p_1_3), [bot], inchange)),
        ajouter(temoin(comp(p('2Q7', en, p_1_3)), [p('2Q7', en, p_1_3)-bot])),
        ajouter(point(p('2Q7', en, p_1_1), '2Q7', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q7', fr, p_1_1), '2Q7', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q7', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q7', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q7', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q7', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q7', p('2Q7', en, p_1_1), p('2Q7', fr, p_1_1), vitale([p('2Q7', en, p_1_1)-p('2Q7', fr, p_1_1)]))),
        ajouter(premisse(appariement('2Q7', p('2Q7', en, p_1_1), p('2Q7', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q7', fr, p_1_1), 100000513, trad(p('2Q7', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q7', p('2Q7', en, p_1_1), p('2Q7', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q7', fr, p_1_1), bot, trad(p('2Q7', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q7', p('2Q7', en, p_1_1), p('2Q7', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q7', en, p_1_1)), [p('2Q7', en, p_1_1)-100000512, p('2Q7', fr, p_1_1)-100000512]))],
       [refus(p('2Q7', fr, p_1_1), 100000513, graphe_different(_)),
        refus(p('2Q7', fr, p_1_1), bot, graphe_different(_)),
        violation(domaine_initial_different(p('2Q7', en, p_1_3), _, _))]).

% NFC : « tiara and ribbon » / « front et Galons ». Le singulier « Galon », à casse exacte, n'a que le sens de tiara : dans
% cette lecture, « Galons » concurrence « front » auprès de tiara. Le singulier pris en minuscules seulement (« galon »,
% sens de ribbon) ne lisait pas ce mot à casse exacte, et tiara-front restait vitale dans toutes les lectures
mutant(nfc_galons_casse,
       [ajouter(point(p('2Q9', en, p_1_3), '2Q9', en, p_1_3, n, ribbon)),
        ajouter(point(p('2Q9', fr, p_1_3), '2Q9', fr, p_1_3, n, galons)),
        ajouter(domaine_initial(p('2Q9', en, p_1_3), [100000614], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q9', fr, p_1_3), [100000512, 100000614, bot], ouvert)),
        ajouter(domaine(p('2Q9', en, p_1_3), [100000614], fixe)),
        ajouter(domaine(p('2Q9', fr, p_1_3), [100000512, 100000614, bot], inchange)),
        ajouter(appariement('2Q9', p('2Q9', en, p_1_3), p('2Q9', fr, p_1_3), vitale([p('2Q9', en, p_1_1)-p('2Q9', fr, p_1_1), p('2Q9', en, p_1_1)-p('2Q9', fr, p_1_3), p('2Q9', en, p_1_3)-p('2Q9', fr, p_1_3)]))),
        ajouter(premisse(appariement('2Q9', p('2Q9', en, p_1_3), p('2Q9', fr, p_1_3)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(temoin(comp(p('2Q9', en, p_1_3)), [p('2Q9', en, p_1_3)-100000614, p('2Q9', fr, p_1_3)-100000614])),
        ajouter(point(p('2Q9', en, p_1_1), '2Q9', en, p_1_1, n, tiara)),
        ajouter(point(p('2Q9', fr, p_1_1), '2Q9', fr, p_1_1, n, front)),
        ajouter(domaine_initial(p('2Q9', en, p_1_1), [100000511, 100000512], clos(hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), [])))),
        ajouter(domaine_initial(p('2Q9', fr, p_1_1), [100000512, 100000513, bot], ouvert)),
        ajouter(domaine(p('2Q9', en, p_1_1), [100000511, 100000512], inchange)),
        ajouter(domaine(p('2Q9', fr, p_1_1), [100000511, 100000512], ouvert)),
        ajouter(appariement('2Q9', p('2Q9', en, p_1_1), p('2Q9', fr, p_1_1), vitale([p('2Q9', en, p_1_1)-p('2Q9', fr, p_1_1), p('2Q9', en, p_1_1)-p('2Q9', fr, p_1_3), p('2Q9', en, p_1_3)-p('2Q9', fr, p_1_3)]))),
        ajouter(premisse(appariement('2Q9', p('2Q9', en, p_1_1), p('2Q9', fr, p_1_1)), hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, tiara)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(premisse(sens(en, tiara, 100000512), attestee(prov(wordnet30, synset)))),
        ajouter(premisse(sens(fr, front, 100000512), hypothese(lien_non_atteste, prov(wolf, omw_1_4), []))),
        ajouter(exclusion(p('2Q9', fr, p_1_1), 100000513, trad(p('2Q9', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q9', p('2Q9', en, p_1_1), p('2Q9', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(exclusion(p('2Q9', fr, p_1_1), bot, trad(p('2Q9', en, p_1_1)), [exhaustif(sens(en, n, tiara)), appariement('2Q9', p('2Q9', en, p_1_1), p('2Q9', fr, p_1_1)), sens(en, tiara, 100000512), sens(fr, front, 100000512)])),
        ajouter(temoin(comp(p('2Q9', en, p_1_1)), [p('2Q9', en, p_1_1)-100000512, p('2Q9', fr, p_1_1)-100000512]))],
       [refus(p('2Q9', fr, p_1_1), 100000513, valeur_avec_support(100000513)),
        refus(p('2Q9', fr, p_1_1), bot, valeur_avec_support(bot))]).
