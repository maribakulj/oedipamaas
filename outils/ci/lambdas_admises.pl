/*  Liste fermée des partages inoffensifs de controle_lambdas.pl : admise(Fichier, Predicat/Arite, Variable, Debut, Raison).
    Debut est le début du texte de la lambda, blancs normalisés (--liste le montre) ; il doit désigner une seule lambda.
    Lue par read_term, pas consultée. Une entrée sans alerte, ambiguë ou en double fait échouer le contrôle. Une entrée n'est admise
    que si la variable a le même comportement que la lambda soit interprétée ou compilée ; la raison le dit.  */
:- encoding(utf8).

% --- moteur ---------------------------------------------------------------------------------------------------------------------

admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'R', "{Qs, Lus}/[M-L, (M-L)-As]>>",
       "nom réemployé : hors de la lambda, R n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'K', "{Qs, Lus}/[M-L, (M-L)-As]>>",
       "nom réemployé : hors de la lambda, K n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'T', "{Qs, Lus}/[M-L, (M-L)-As]>>",
       "nom réemployé : hors de la lambda, T n'apparaît que dans des findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', analyses_parentheses/2, 'Ph', "{Qs, Lus}/[M-L, (M-L)-As]>>",
       "nom réemployé : hors de la lambda, Ph n'apparaît que dans un findall ; libre à l'appel, neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', mots_du_compose/4, 'D', "{Jetons}/[A, J]>>( memberchk(j(A, F, Lm,",
       "nom réemployé : hors de la lambda, D n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('oedipamaas/typage/adaptateur_iconclass.pl', mots_du_compose/4, 'E', "{Jetons}/[A, J]>>( memberchk(j(A, F, Lm,",
       "nom réemployé : hors de la lambda, E n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', cylindres/3, 'P', "[Aff, C]>>maplist([P-V, P-[V]]>>true",
       "nom réemployé par un findall postérieur, jamais lié au niveau de la clause ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', cylindres/3, 'V', "[Aff, C]>>maplist([P-V, P-[V]]>>true",
       "nom réemployé par un findall postérieur, jamais lié au niveau de la clause ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', cylindres/3, 'P', "{Doms}/[C, Cy]>>findall(choix(P, Vs)",
       "nom réemployé par un findall voisin, jamais lié au niveau de la clause ; neuve à chaque élément").
admise('oedipamaas/typage/cas.pl', fusion/3, 'Vb', "{B, D}/[P-V, P-W]>>( P == D ->",
       "hors de la lambda, Vb n'apparaît que dans le findall précédent ; libre à l'appel, liée par memberchk à chaque élément").
admise('oedipamaas/typage/contraintes.pl', domaines_materialises/4, 'R', "{CInfos, Rep, W}/[C, C-D]>>",
       "nom réemployé par un findall précédent ; libre à l'appel, neuve à chaque classe").
admise('oedipamaas/typage/contraintes.pl', domaines_materialises/4, 'Vs', "{CInfos, Rep, W}/[C, C-D]>>",
       "nom réemployé : hors de la lambda, Vs n'apparaît que dans un findall ; libre à l'appel, neuve à chaque classe").
admise('oedipamaas/typage/lectures.pl', propager/11, 'Rs', "{ResA, C, U}/[Id, Id-Poss]>>",
       "nom réemployé : hors de la lambda, Rs n'apparaît que dans un findall postérieur ; neuve à chaque unité").
admise('oedipamaas/typage/ressource.pl', ecrire_ressource/2, 'F', "[N/A, Faits]>>forall(member(F, Faits)",
       "nom réemployé : hors de la lambda, F n'apparaît que dans un forall postérieur ; neuve à chaque prédicat").

% --- outils ---------------------------------------------------------------------------------------------------------------------

admise('outils/typage/calculer_typage.pl', rapport/15, 'N', "{Points}/[P]>>( adaptateur_sens(Points, P, N)",
       "nom réemployé : hors de la lambda, N n'apparaît que dans un findall postérieur ; neuve à chaque point").

% --- tests : noms locaux réemployés ----------------------------------------------------------------------------------------------

admise('tests/plunit/test_anteriorite_spec.pl', verifier_cas_neg/3, 'A', "[F0, F]>>( F0 = modalite(A, anterieur) ->",
       "nom réemployé : hors de la lambda, A n'apparaît que dans un findall postérieur ; neuve à chaque fait").
admise('tests/plunit/test_classer_x7_67.pl', debut/5, 'L', "[_-_-F, A0, A]>>( atom_length(F, L)",
       "L n'est liée qu'après le foldl (longueur de la forme trouvée) ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', controle_juxtaposes/9, 'D', "[G, F]>>( findall(D, member(x(_, D), G), Ds)",
       "nom réemployé : hors de la lambda, D n'apparaît que dans des forall ; neuve à chaque groupe").
admise('tests/plunit/test_coord_classes_spec.pl', lectures_dep/2, 'Ids', "{Id, Avants}/[T, F]>>( memberchk(avant(d(Id, T, Ids)",
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', test/1, 'Ids', "{Avants}/[T, F]>>( memberchk(avant(d(T, Ids)",
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_coord_classes_spec.pl', test/2, 'Ids', "{Avants}/[T, F]>>( memberchk(avant(d(T, Ids)",
       "nom réemployé : hors de la lambda, Ids n'apparaît que dans un findall antérieur ; neuve à chaque élément").
admise('tests/plunit/test_fcr_v08.pl', ligne_m1/3, 'U', "{IT, Rel}/[K, W, Extra]>>",
       "nom réemployé : hors de la lambda, U n'apparaît que dans un findall postérieur ; neuve à chaque élément").
admise('tests/plunit/test_lectures_spec.pl', verdict_local/3, 'X', "{Options, Noyau}/[V]>>( options_contenant(V, Options, [_])",
       "nom réemployé : hors de la lambda, X n'apparaît que sous négation, qui ne lie rien").
admise('tests/plunit/test_separation_couches.pl', test/1, 'K', "[Doc, f(Doc, Ns)]>>( random_between(1, 3, K)",
       "nom local de la première lambda, réemployé ensuite pour le numéro de variante ; libre à l'appel").
admise('tests/plunit/test_separation_couches.pl', test/1, 'Doc', "{Fs}/[K, Figs, Suj]>>( maplist([f(Doc, Ns), L]>>",
       "paramètre des lambdas internes, réemploi du nom d'un findall précédent ; libre à l'appel").

% --- tests : lambdas construites comme données (la forme est l'objet du test) -----------------------------------------------------

admise('tests/plunit/fixture_autochargement.pl', rangee_libres/1, 'Cle', "[H0, H]>>add_to_heap(H0, Cle, v, H)",
       "donnée rangée dans un fait, forme {Cle}/(Params>>Corps) éprouvée par le test ; Cle n'est jamais liée").
admise('tests/plunit/test_autochargement_resolution.pl', prechauffer_les_internes_des_bibliotheques/0, 'F', "'/'({}, F)",
       "fermeture de {}/F entièrement variable : yall ne la compile pas, la copie garde la valeur liée de F").
admise('tests/plunit/test_autochargement_resolution.pl', enveloppe/2, 'G', "[_E]>>G",
       "lambda construite comme donnée puis écrite dans un module généré ; G y est substituée, rien n'est appelé ici").
admise('tests/plunit/test_autochargement_resolution.pl', enveloppe/2, 'G', "[_P]>>G",
       "lambda construite comme donnée puis écrite dans un module généré ; G y est substituée, rien n'est appelé ici").
admise('tests/plunit/test_autochargement_resolution.pl', un_cas/4, 'G', "[Y]>>(Y = Libre, G)",
       "lambda construite comme donnée puis écrite dans un module généré ; G y est substituée, rien n'est appelé ici").
admise('tests/plunit/test_autochargement_resolution.pl', un_cas/4, 'Libre', "[Y]>>(Y = Libre, G)",
       "variable du texte généré (préfixe Libre/ d'une lambda enfouie, jamais appelée), écrite telle quelle").
