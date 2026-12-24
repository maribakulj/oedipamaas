%   Les mutants du vérificateur de typage (docs/ETAPE2_SENS_LIBELLES.md, § 6.3 et § 7.1). Chaque mutant altère la ressource
%   d'essai VALIDE (monde/typage_libelles.pl) ; le vérificateur doit le refuser pour la raison dite. Lu par read_term.
%
%   mutant(Nom, Operations, Attendus)
%     Operations : ajouter(Fait) | retirer(Motif) (retire les faits que le motif subsume, au moins un)
%                | premisses(Point, Valeur, sans(Premisse) | avec(Premisse) | aucune)
%     Attendus   : refus(Point, Valeur, Raison) (l'exclusion est refusée pour cette raison) | violation(Motif)

mutant(exclusion_sans_premisse,
       [premisses(p('2A(VIPER)', en, cle('VIPER')), 100000201, aucune)],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, sans_premisse)]).

mutant(premisse_retiree_certificat_insuffisant,
       [premisses(p('2A(VIPER)', en, cle('VIPER')), 100000201, sans(exhaustif(sens(en, n, snake))))],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, premisses_insuffisantes(_))]).

mutant(premisse_inconnue,
       [premisses(p('2A(VIPER)', en, cle('VIPER')), 100000201, avec(inclus(100000101, 100000300)))],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, premisse_inconnue(_))]).

mutant(premisse_fausse,
       [ajouter(premisse(inclus(100000101, 100000300), attestee(prov(wordnet30, hyp)))),
        premisses(p('2A(VIPER)', en, cle('VIPER')), 100000201, avec(inclus(100000101, 100000300)))],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, premisse_fausse(_)),
        violation(premisse_enregistree_non_fondee(premisse_fausse(_)))]).

mutant(fondement_altere,
       [retirer(premisse(paire_disjointe(animal, personne), _)),
        ajouter(premisse(paire_disjointe(animal, personne), attestee(prov(invente, paire))))],
       [refus(p('2A(VIPER)', en, cle('VIPER')), 100000201, fondement_different(_, _))]).

% la paire animal/artefact n'est qu'un indice (§ 4.6) : elle n'exclut rien
mutant(paire_indice_comme_axiome,
       [ajouter(premisse(paire_disjointe(animal, artefact), hypothese(connaissance_non_attestee, table_sortes('essai-1'), []))),
        ajouter(premisse(inclus(100000103, 100000101), attestee(prov(wordnet30, hyp)))),
        ajouter(premisse(inclus(100000401, 100000400), attestee(prov(wordnet30, hyp)))),
        ajouter(premisse(lexfile(100000103, 'noun.animal'), attestee(prov(wordnet30, lexfile)))),
        ajouter(premisse(lexfile(100000401, 'noun.artifact'), attestee(prov(wordnet30, lexfile)))),
        ajouter(premisse(classement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', en, p_1_1), libelle(en, 'snakes: asp')),
                         hypothese(connaissance_non_attestee, adaptateur(p_cls), []))),
        ajouter(exclusion(p('2A(ASP)', en, cle('ASP')), 100000401, cls(p('2A(ASP)', en, p_1_1)),
                          [non_vacuite, exhaustif(sens(en, n, snake)), inclus(100000101, 100000100),
                           inclus(100000103, 100000101), inclus(100000401, 100000400), lexfile(100000103, 'noun.animal'),
                           lexfile(100000401, 'noun.artifact'), paire_disjointe(animal, artefact),
                           prefixe_herite('2A(ASP)', '2A'),
                           classement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', en, p_1_1),
                                      libelle(en, 'snakes: asp'))])),
        retirer(domaine(p('2A(ASP)', en, cle('ASP')), _, _)),
        ajouter(domaine(p('2A(ASP)', en, cle('ASP')), [100000103], fixe))],
       [refus(p('2A(ASP)', en, cle('ASP')), 100000401, paire_non_axiome(animal, artefact))]).

% « crown and head » / « tête » : deux couplages maximaux, aucune arête vitale
mutant(arete_non_vitale,
       [ajouter(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1),
                            vitale([p('2D', en, p_1_1)-p('2D', fr, p_1_1), p('2D', en, p_1_3)-p('2D', fr, p_1_1)]))),
        ajouter(premisse(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1)),
                         hypothese(connaissance_non_attestee, adaptateur(p_trad), []))),
        ajouter(premisse(exhaustif(sens(en, n, head)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(exclusion(p('2D', fr, p_1_1), bot, trad(p('2D', en, p_1_3)),
                          [exhaustif(sens(en, n, head)), appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1))])),
        retirer(domaine(p('2D', fr, p_1_1), _, _)),
        ajouter(domaine(p('2D', fr, p_1_1), [100000502], fixe))],
       [refus(p('2D', fr, p_1_1), bot, arete_non_vitale(_, _, _)),
        violation(appariement_refuse(arete_non_vitale(_, _, _)))]).

% le graphe A_N enregistré omet une arête, ce qui rendrait l'autre vitale
mutant(graphe_tronque,
       [ajouter(appariement('2D', p('2D', en, p_1_3), p('2D', fr, p_1_1),
                            vitale([p('2D', en, p_1_3)-p('2D', fr, p_1_1)])))],
       [violation(appariement_refuse(graphe_different(_)))]).

% l'affectation du témoin viole l'identité des deux langues (asp : serpent en anglais, objet en français)
mutant(temoin_faux_identite,
       [retirer(temoin(comp(p('2A(ASP)', en, cle('ASP'))), _)),
        ajouter(temoin(comp(p('2A(ASP)', en, cle('ASP'))),
                       [p('2A(ASP)', en, cle('ASP'))-100000401, p('2A(ASP)', fr, cle('ASP'))-100000103]))],
       [violation(temoin_faux(id(_, _), _, _))]).

mutant(temoin_hors_domaine,
       [retirer(temoin(comp(p('2D', en, p_1_1)), _)),
        ajouter(temoin(comp(p('2D', en, p_1_1)), [p('2D', en, p_1_1)-100000502])),
        retirer(temoin(comp(p('2D', en, p_1_3)), _)),
        ajouter(temoin(comp(p('2D', en, p_1_3)), [p('2D', en, p_1_3)-100000501]))],
       [violation(temoin_hors_domaine(p('2D', en, p_1_3), 100000501))]).

mutant(temoin_absent,
       [retirer(temoin(comp(p('2D', en, p_1_1)), _))],
       [violation(inv_delta3_sans_temoin(p('2D', en, p_1_1)))]).

% INV-Δ4 : ⊥ n'est interdit par aucune contrainte de compatibilité
mutant(bot_exclu_par_compatibilite,
       [ajouter(exclusion(p('2A(VIPER)', fr, cle('VIPER')), bot, cls(p('2A(VIPER)', fr, p_1_1)),
                          [non_vacuite]))],
       [refus(p('2A(VIPER)', fr, cle('VIPER')), bot, bot_exclu_par_compatibilite),
        violation(inv_delta4_bot(_, _))]).

% aucun inventaire français n'est déclaré clos (Q-C) : C-trad n'élimine aucun sens anglais (T1)
mutant(inventaire_ouvert,
       [ajouter(premisse(exhaustif(sens(fr, n, aspic)), hypothese(inventaire_non_atteste, inventaire_k1(wordnet30), []))),
        ajouter(exclusion(p('2A(ASP)', en, cle('ASP')), 100000401, trad(p('2A(ASP)', fr, cle('ASP'))),
                          [exhaustif(sens(fr, n, aspic)),
                           appariement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', fr, cle('ASP')))])),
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
                           appariement('2A(ASP)', p('2A(ASP)', en, cle('ASP')), p('2A(ASP)', fr, cle('ASP')))])),
        retirer(domaine(p('2A(ASP)', en, cle('ASP')), _, _)),
        ajouter(domaine(p('2A(ASP)', en, cle('ASP')), [100000401], fixe))],
       [refus(p('2A(ASP)', en, cle('ASP')), 100000103, valeur_avec_support(_))]).

% l'axiome animal/personne est suspendu (ancêtre « nature turning ») ; la ressource s'en sert quand même
mutant(suspension_ignoree,
       [ajouter(premisse(classement('2C1(VIPER)', p('2C1(VIPER)', en, cle('VIPER')), p('2C1(VIPER)', en, p_1_1),
                                    libelle(en, 'snakes: viper')),
                         hypothese(connaissance_non_attestee, adaptateur(p_cls), []))),
        ajouter(exclusion(p('2C1(VIPER)', en, cle('VIPER')), 100000201, cls(p('2C1(VIPER)', en, p_1_1)),
                          [non_vacuite, exhaustif(sens(en, n, snake)), inclus(100000101, 100000100),
                           inclus(100000201, 100000200), lexfile(100000101, 'noun.animal'),
                           lexfile(100000201, 'noun.person'), paire_disjointe(animal, personne),
                           prefixe_herite('2C1(VIPER)', '2C1'),
                           classement('2C1(VIPER)', p('2C1(VIPER)', en, cle('VIPER')), p('2C1(VIPER)', en, p_1_1),
                                      libelle(en, 'snakes: viper'))])),
        retirer(domaine(p('2C1(VIPER)', en, cle('VIPER')), _, _)),
        ajouter(domaine(p('2C1(VIPER)', en, cle('VIPER')), [100000102], fixe))],
       [refus(p('2C1(VIPER)', en, cle('VIPER')), 100000201, axiome_suspendu(_, _, _))]).

mutant(suspension_inventee,
       [ajouter(suspension(p('2A(VIPER)', en, cle('VIPER')), cls(p('2A(VIPER)', en, p_1_1)),
                           [verbe_de_changement('2A', en, turn, 200000001)]))],
       [violation(suspension_non_fondee(_, verbe_non_fonde(_))), violation(suspension_partielle(_, _))]).

mutant(exclusion_retiree,
       [retirer(exclusion(p('2A(VIPER)', en, cle('VIPER')), 100000201, _, _))],
       [violation(inv_delta2_retrait_sans_exclusion(p('2A(VIPER)', en, cle('VIPER')), [100000201]))]).

mutant(identification_non_fondee,
       [ajouter(meme_point(p('2A(VIPER)', en, p_1_1), p('2B', en, p_1_1), prefixe_herite('2B')))],
       [violation(identification_non_fondee(_, _, _))]).

mutant(contradiction_retiree,
       [retirer(contradiction(_, _, _))],
       [violation(inv_delta3_vide_sans_contradiction(p('2B', en, p_1_1)))]).

mutant(contradiction_fabriquee,
       [ajouter(contradiction(comp(p('2D', en, p_1_1)), [], []))],
       [violation(contradiction_non_confirmee(p('2D', en, p_1_1), composante_satisfiable))]).

mutant(composante_non_fermee,
       [retirer(domaine(p('2B', en, p_1_1), _, _)), ajouter(domaine(p('2B', en, p_1_1), [100000104], fixe))],
       [violation(composante_contradictoire_non_fermee(_))]).
