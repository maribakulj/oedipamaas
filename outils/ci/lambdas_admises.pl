/*  Liste fermée des partages inoffensifs de controle_lambdas.pl : admise(Fichier, Predicat/Arite, Variable, Raison).
    Lue par read_term, pas consultée. Une entrée sans alerte, ou en double, fait échouer le contrôle. Une entrée n'est admise que si la
    variable a le même comportement que la lambda soit interprétée ou compilée ; la raison le dit.  */
:- encoding(utf8).

% --- moteur ---------------------------------------------------------------------------------------------------------------------

admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'R',
       "nom réemployé : hors de la lambda, R n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'K',
       "nom réemployé : hors de la lambda, K n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'T',
       "nom réemployé : hors de la lambda, T n'apparaît que dans des findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'Ph',
       "nom réemployé : hors de la lambda, Ph n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', mots_du_compose/4, 'D',
       "nom réemployé : hors de la lambda, D n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', mots_du_compose/4, 'E',
       "nom réemployé : hors de la lambda, E n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', cylindres/3, 'P',
       "nom réemployé par des lambdas et des findall voisins, jamais lié au niveau de la clause ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', cylindres/3, 'V',
       "nom réemployé par des lambdas et des findall voisins, jamais lié au niveau de la clause ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', fusion/3, 'Vb',
       "hors de la lambda, Vb n'apparaît que dans le findall précédent ; libre à l'appel, liée par memberchk à chaque élément").
admise('oedipamaas/typage/contraintes.pl', domaines_materialises/4, 'R',
       "nom réemployé par un findall et par les paramètres de la lambda précédente ; libre à l'appel, neuve à chaque classe").
admise('oedipamaas/typage/contraintes.pl', domaines_materialises/4, 'Vs',
       "nom réemployé : hors de la lambda, Vs n'apparaît que dans un findall ; libre à l'appel, neuve à chaque classe").
admise('oedipamaas/typage/contraintes.pl', domaines_materialises/4, 'U',
       "nom réemployé par les paramètres de la lambda précédente, jamais lié au niveau de la clause ; neuve à chaque classe").
admise('oedipamaas/typage/lectures.pl', propager/11, 'Rs',
       "nom réemployé : hors de la lambda, Rs n'apparaît que dans un findall postérieur ; neuve à chaque unité").
admise('oedipamaas/typage/ressource.pl', ecrire_ressource/2, 'F',
       "nom réemployé : hors de la lambda, F n'apparaît que dans un forall postérieur ; neuve à chaque prédicat").

% --- outils ---------------------------------------------------------------------------------------------------------------------

admise('outils/diagnostic_b5/tests/test_diagnostic_b5.pl', test/1, 'L0',
       "ligne intermédiaire de deux lambdas sœurs, jamais liée hors d'elles ; neuve à chaque élément").
admise('outils/typage/calculer_typage.pl', rapport/15, 'N',
       "nom réemployé : hors de la lambda, N n'apparaît que dans un findall postérieur ; neuve à chaque point").

% --- tests : noms locaux réemployés ----------------------------------------------------------------------------------------------

admise('tests/plunit/test_anteriorite_spec.pl', verifier_cas_neg/3, 'A',
       "nom réemployé : hors de la lambda, A n'apparaît que dans un findall postérieur ; neuve à chaque fait").
admise('tests/plunit/test_autochargement_imports_paresseux.pl', ecrire_noeud/3, 'Q',
       "nom local de deux lambdas sœurs, absent du reste de la clause ; neuve à chaque élément").
admise('tests/plunit/test_candidats_k.pl', test/1, 'L',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_candidats_k.pl', test/1, 'C',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_candidats_k.pl', test/1, 'W',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_candidats_k.pl', test/1, 'La',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_candidats_k.pl', test/1, 'Ca',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_candidats_k.pl', test/1, 'Wa',
       "nom local d'une lambda, repris comme paramètre par sa sœur ; jamais lié hors d'elles").
admise('tests/plunit/test_classer_x7_67.pl', debut/5, 'L',
       "L n'est liée qu'après le foldl (longueur de la forme trouvée) ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', controle_juxtaposes/9, 'D',
       "nom réemployé : hors de la lambda, D n'apparaît que dans des forall et findall ; neuve à chaque groupe").
admise('tests/plunit/test_coord_classes_spec.pl', lectures_dep/2, 'Ids',
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', test/1, 'Ids',
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', test/2, 'Ids',
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_fcr_v08.pl', ligne_m1/3, 'U',
       "nom réemployé : hors de la lambda, U n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('tests/plunit/test_garde_alias_refutes.pl', test/1, 'Rs',
       "nom local de deux lambdas sœurs, jamais lié hors d'elles ; neuve à chaque appel").
admise('tests/plunit/test_lectures_spec.pl', faits_de/2, 'C',
       "nom local de trois lambdas sœurs, absent du reste de la clause ; neuve à chaque élément").
admise('tests/plunit/test_lectures_spec.pl', faits_de/2, 'Cs',
       "nom local de trois lambdas sœurs, absent du reste de la clause ; neuve à chaque élément").
admise('tests/plunit/test_lectures_spec.pl', verdict_local/3, 'X',
       "nom réemployé : hors de la lambda, X n'apparaît que sous négation, qui ne lie rien").
admise('tests/plunit/test_rangs_spec.pl', un_cas_de_reserve/2, 'D1',
       "document intermédiaire de deux lambdas sœurs, jamais lié hors d'elles ; neuve à chaque élément").
admise('tests/plunit/test_separation_couches.pl', test/1, 'K',
       "nom local de la première lambda, réemployé ensuite pour le numéro de variante ; libre à l'appel").
admise('tests/plunit/test_separation_couches.pl', test/1, 'Doc',
       "paramètre des lambdas internes de Variante, réemploi du nom ; libre à l'appel de Variante").
admise('tests/plunit/test_separation_couches.pl', test/1, 'Ns',
       "paramètre des lambdas internes de Variante, réemploi du nom ; libre à l'appel de Variante").

% --- tests : lambdas construites comme données (la forme est l'objet du test) -----------------------------------------------------

admise('tests/plunit/fixture_autochargement.pl', rangee_libres/1, 'Cle',
       "donnée rangée dans un fait, forme {Cle}/(Params>>Corps) éprouvée par le test ; Cle n'est jamais liée").
admise('tests/plunit/test_autochargement_resolution.pl', prechauffer_les_internes_des_bibliotheques/0, 'F',
       "fermeture de {}/F entièrement variable : yall ne la compile pas, la copie garde la valeur liée de F").
admise('tests/plunit/test_autochargement_resolution.pl', enveloppe/2, 'G',
       "lambda construite comme donnée puis écrite dans un module généré ; G y est substituée, rien n'est appelé ici").
admise('tests/plunit/test_autochargement_resolution.pl', un_cas/4, 'G',
       "lambda construite comme donnée puis écrite dans un module généré ; G y est substituée, rien n'est appelé ici").
admise('tests/plunit/test_autochargement_resolution.pl', un_cas/4, 'Libre',
       "variable du texte généré (préfixe Libre/ d'une lambda enfouie, jamais appelée), écrite telle quelle").
