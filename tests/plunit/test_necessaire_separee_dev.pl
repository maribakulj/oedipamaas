/*  Tests MINIMAUX de développement de la compilation séparée de la condition nécessaire (oedipamaas/socle/necessaire_separee.pl ;
    spécification SPEC_F5A, palier P1). Écrits par l'implémenteur pour son développement : ils ne remplacent PAS les tests de la
    règle (TM1 à TM8 et le tableau du § 5), que doit écrire un autre ingénieur d'après la spécification. Aucune donnée : des lectures
    synthétiques (les mots de libelles_lus.pl, positions comprises, recopiés à la main sous une forme compacte).

    lecture(+Texte, +Mots, -Phrases) : Mots = [Forme/UPOS, Forme/Lemme/UPOS, ...] ; les positions se calculent sur Texte (les mots
    se suivent, une espace avant chaque mot sauf avant la ponctuation).  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../../oedipamaas/socle/necessaire_separee').
:- encoding(utf8).

lecture(Mots, [phrase(Ms)]) :- lecture_(Mots, 1, 0, Ms).
lecture_([], _, _, []).
lecture_([W|Ws], I, Pos0, [mot(I, F, Lm, U, Tr, 0, dep, Db, Fn)|Ms]) :-
    (   W = F/Lm/U/Tr -> true ; W = F/Lm/U -> Tr = [] ; W = F/U, Lm = F, Tr = [] ),
    atom_length(F, Lg),
    (   I =:= 1 -> Db = 0 ; memberchk(F, [',', ';', ':', '.']) -> Db = Pos0 ; Db is Pos0 + 1 ),
    Fn is Db + Lg, I1 is I + 1,
    lecture_(Ws, I1, Fn, Ms).

nec(L, Mots, Alts, F0, F, Lims) :- lecture(Mots, Ph), affiner_formule(L, Ph, Alts, F0, F, Lims).

:- begin_tests(necessaire_separee_dev).

% CE22 (11F42122 en) : « sometimes » en R-b ; « (or Mary alone) » après « Madonna » (position 7) : antécédent d'un mot
test(ce22_en) :-
    nec(en, ['Madonna'/'PROPN', on/'ADP', the/'DET', throne/'NOUN', of/'ADP', 'Solomon'/'PROPN', (',')/'PUNCT', sometimes/'ADV',
             surrounded/surround/'VERB'/['VerbForm'='Part'], by/'ADP', virtues/virtue/'NOUN'],
        [alt(7, 'or Mary alone')],
        et([type(v(e_1_11), virtue), type(v(e_1_4), throne), nom(v(e_1_1), ['MADONNA']), nom(v(e_1_6), ['SOLOMON'])]), F, Lims),
    F == et([type(v(e_1_4), throne), nom(v(e_1_6), ['SOLOMON'])]), Lims == [].

% 73D631 : « ; sometimes the soldiers… » : R-a sur la seconde proposition ; l'autre proposition est intacte
test(r_a_proposition_apres_point_virgule) :-
    nec(en, [the/'DET', centurion/'NOUN', confessing/confess/'VERB', his/'PRON', belief/'NOUN', in/'ADP', 'Christ'/'PROPN', (;)/'PUNCT',
             sometimes/'ADV', the/'DET', soldiers/soldier/'NOUN', do/'VERB', the/'DET', same/'ADJ'],
        [], et([type(v(e_1_11), soldier), type(v(e_1_2), centurion), type(v(e_1_5), belief), nom(v(e_1_7), ['CHRIST'])]), F, Lims),
    F == et([type(v(e_1_2), centurion), type(v(e_1_5), belief), nom(v(e_1_7), ['CHRIST'])]), Lims == [].

% 94N322 : « , usually by Meleager » (R-b) ; « wild boar » est un terme de deux mots (provenance : les deux mots)
test(r_b_terme_a_deux_mots) :-
    nec(en, [the/'DET', wild/'ADJ', boar/'NOUN', is/be/'AUX', killed/kill/'VERB', (',')/'PUNCT', usually/'ADV', by/'ADP', 'Meleager'/'PROPN'],
        [], et([type(v(e_1_3), 'wild boar'), nom(v(e_1_9), ['MELEAGER', 'MELEAGRE'])]), F, Lims),
    F == type(v(e_1_3), 'wild boar'), Lims == [].

% 42B54 : « (or another close relative) » après « a parent » : antécédent d'un mot précédé d'un déterminant
test(alternative_parenthesee_antecedent_apres_det) :-
    nec(en, [parricide/'NOUN', (',')/'PUNCT', killing/kill/'VERB', a/'DET', parent/'NOUN'], [alt(27, 'or another close relative')],
        et([type(v(e_1_1), parricide), type(v(e_1_5), parent)]), F, Lims),
    F == type(v(e_1_1), parricide), Lims == [].

% « (or in front of her bosom) » après un groupe (« the child in her lap ») : « lap » suit « her » (ni DET ni ADP) : région haute et limite
test(alternative_parenthesee_groupe_limite) :-
    nec(en, [the/'DET', child/'NOUN', in/'ADP', her/'PRON', lap/'NOUN', and/'CCONJ', a/'DET', dog/'NOUN'], [alt(20, 'or in front of her bosom')],
        et([type(v(e_1_2), child), type(v(e_1_5), lap), type(v(e_1_8), dog)]), F, Lims),
    F == type(v(e_1_8), dog), Lims == [alternative_de_portee_incertaine].

% « (or more) » : alternance de nombre, aucun effet
test(alternative_parenthesee_nombre_sans_effet) :-
    nec(en, [two/'NUM', angels/angel/'NOUN'], [alt(10, 'or more')], type(v(e_1_2), angel), F, Lims),
    F == type(v(e_1_2), angel), Lims == [].

% 73D722 : « either with or without crown of thorns, » : O-1 ; le « or » n'est pas une alternative libre
test(option_with_or_without) :-
    nec(en, ['Christ'/'PROPN', (',')/'PUNCT', either/'CCONJ', with/'ADP', or/'CCONJ', without/'ADP', crown/'NOUN', of/'ADP', thorns/thorn/'NOUN',
             (',')/'PUNCT', mourned/mourn/'VERB', by/'ADP', 'Mary'/'PROPN'],
        [], et([type(v(e_1_7), crown), type(v(e_1_9), thorn), nom(v(e_1_1), ['CHRIST']), nom(v(e_1_13), ['MARY'])]), F, Lims),
    F == et([nom(v(e_1_1), ['CHRIST']), nom(v(e_1_13), ['MARY'])]), Lims == [].

% 73A52 : une virgule suit « usually » : R-d, région haute (la proposition après « : »), limite nommée
test(r_d_portee_incertaine) :-
    nec(en, [the/'DET', 'Annunciation'/'NOUN', (:)/'PUNCT', 'Mary'/'PROPN', (',')/'PUNCT', usually/'ADV', reading/read/'VERB'/['VerbForm'='Part'],
             (',')/'PUNCT', is/be/'AUX', visited/visit/'VERB', by/'ADP', the/'DET', angel/'NOUN'],
        [], et([type(v(e_1_13), angel), type(v(e_1_2), annunciation), nom(v(e_1_4), ['MARY'])]), F, Lims),
    F == type(v(e_1_2), annunciation), Lims == [portee_modale_incertaine(usually)].

% TM6 : « etc. » dans un disjoint (substitution par ⊤, puis simplification : jamais un « ou » renforcé)
test(etc_dans_un_disjoint) :-
    nec(en, [saints/saint/'NOUN', (',')/'PUNCT', etc/'etc.'/'NOUN'], [],
        ou([type(v(e_1_1), a), et([type(v(e_1_3), 'etc.'), type(v(e_1_1), saint)])]), F, Lims),
    F == ou([type(v(e_1_1), a), type(v(e_1_1), saint)]), Lims == [liste_ouverte(etc)].
test(etc_seul_dans_un_disjoint_vide_le_ou) :-
    nec(en, [saints/saint/'NOUN', (',')/'PUNCT', etc/'etc.'/'NOUN'], [],
        ou([type(v(e_1_1), saint), type(v(e_1_3), 'etc.')]), F, Lims),
    F == aucune, Lims == [necessaire_vide, liste_ouverte(etc)].

% « a twig or a flask » : conjoints d'un mot : ou([…]) dans le même « et », sans limite
test(alternative_libre_conjoints_d_un_mot) :-
    nec(en, [gives/give/'VERB', him/'PRON', a/'DET', twig/'NOUN', or/'CCONJ', a/'DET', flask/'NOUN'], [],
        et([type(v(e_1_4), twig), type(v(e_1_7), flask)]), F, Lims),
    F == ou([type(v(e_1_4), twig), type(v(e_1_7), flask)]), Lims == [].

% une classe déjà disjonctive (deux segments dans deux disjoints) : « or » ne change rien
test(alternative_libre_classe_deja_disjonctive) :-
    nec(en, [lions/lion/'NOUN', or/'CCONJ', tigers/tiger/'NOUN'], [],
        ou([type(v(e_1_1), lion), type(v(e_1_3), tiger)]), F, Lims),
    F == ou([type(v(e_1_1), lion), type(v(e_1_3), tiger)]), Lims == [].

% identité sans marqueur ; idempotence
test(identite_sans_marqueur) :-
    nec(en, [the/'DET', lion/'NOUN', eats/eat/'VERB', a/'DET', lamb/'NOUN'], [], et([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), F, Lims),
    F == et([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), Lims == [].
test(idempotence_ce22) :-
    Mots = ['Madonna'/'PROPN', on/'ADP', the/'DET', throne/'NOUN', of/'ADP', 'Solomon'/'PROPN', (',')/'PUNCT', sometimes/'ADV',
            surrounded/surround/'VERB'/['VerbForm'='Part'], by/'ADP', virtues/virtue/'NOUN'],
    nec(en, Mots, [alt(7, 'or Mary alone')],
        et([type(v(e_1_11), virtue), type(v(e_1_4), throne), nom(v(e_1_1), ['MADONNA']), nom(v(e_1_6), ['SOLOMON'])]), F1, _),
    nec(en, Mots, [alt(7, 'or Mary alone')], F1, F2, _),
    F2 == F1.

% frontière : un marqueur après « ; » ne retire aucun atome de l'autre proposition
test(frontiere_point_virgule) :-
    nec(en, [dog/'NOUN', (;)/'PUNCT', often/'ADV', cats/cat/'NOUN'], [], et([type(v(e_1_1), dog), type(v(e_1_4), cat)]), F, _),
    F == type(v(e_1_1), dog).

% un atome de variable externe (v(p), v(x)) n'est jamais retiré
test(variable_externe_jamais_retiree) :-
    nec(en, [often/'ADV', cats/cat/'NOUN'], [], et([type(v(x), cat), nom(v(p), ['X'])]), F, _),
    F == et([type(v(x), cat), nom(v(p), ['X'])]).

% --- les avenants du palier P1 (D4, D5, D7, avis a et b) : un minimum de développement ---

% D5 : « by Ganymede, Hebe or others » (92B181) : les éléments de la liste et « others » passent à ⊤, le reste est exigé
test(avenant_liste_or_others) :-
    nec(en, [the/'DET', eagle/'NOUN', is/'AUX', given/'VERB', by/'ADP', 'Ganymede'/'PROPN', (',')/'PUNCT', 'Hebe'/'PROPN', or/'CCONJ',
             others/other/'NOUN'], [],
        et([type(v(e_1_10), other), type(v(e_1_2), eagle), nom(v(e_1_6), ['GANYMEDE']), nom(v(e_1_8), ['HEBE'])]), F, Lims),
    F == type(v(e_1_2), eagle), Lims == [alternative_de_liste].

% D5 : « Minerva, Mercury and/or other gods » : le hyperonyme nommé reste
test(avenant_liste_other_nomme) :-
    nec(en, ['Minerva'/'PROPN', (',')/'PUNCT', 'Mercury'/'PROPN', and/'CCONJ', (/)/'SYM', or/'CCONJ', other/'ADJ', gods/god/'NOUN'], [],
        et([type(v(e_1_8), god), nom(v(e_1_1), ['MINERVA']), nom(v(e_1_3), ['MERCURY'])]), F, Lims),
    F == type(v(e_1_8), god), Lims == [alternative_de_liste].

% D7 : deux adjectifs ou deux verbes : ou([a, b]) quand les deux ont un atome, le nom reste exigé
test(avenant_conjoints_non_nominaux) :-
    nec(en, [painting/paint/'VERB', or/'CCONJ', drawing/draw/'VERB', the/'DET', 'Madonna'/'PROPN'], [],
        et([type(v(e_1_1), paint), type(v(e_1_3), draw), nom(v(e_1_5), ['MADONNA'])]), F, Lims),
    F == et([ou([type(v(e_1_1), paint), type(v(e_1_3), draw)]), nom(v(e_1_5), ['MADONNA'])]), Lims == [].

% avis (a) : « la, ou les, croix » : aucun effet, le nom reste exigé
test(avenant_alternance_de_determinant) :-
    nec(fr, [la/'DET', (',')/'PUNCT', ou/'CCONJ', les/'DET', croix/'NOUN'], [], type(v(e_1_5), croix), F, Lims),
    F == type(v(e_1_5), croix), Lims == [].

% avis (b) : « a twig or a flask of oil » : ou([a, et([b, x])])
test(avenant_groupe_prepositionnel) :-
    nec(en, [a/'DET', twig/'NOUN', or/'CCONJ', a/'DET', flask/'NOUN', of/'ADP', oil/'NOUN'], [],
        et([type(v(e_1_2), twig), type(v(e_1_5), flask), type(v(e_1_7), oil)]), F, Lims),
    F == ou([type(v(e_1_2), twig), et([type(v(e_1_5), flask), type(v(e_1_7), oil)])]), Lims == [].

% D4 : le garde d'affaiblissement (N0 implique N), sans négation
test(garde_affaiblissement) :-
    necessaire_separee:garde(et([type(v(a), x), type(v(b), y)]), type(v(a), x)),
    necessaire_separee:garde(et([type(v(a), x), type(v(b), y)]), ou([type(v(a), x), type(v(c), z)])),
    necessaire_separee:garde(type(v(a), x), aucune),
    \+ necessaire_separee:garde(type(v(a), x), et([type(v(a), x), type(v(b), y)])),
    \+ necessaire_separee:garde(et([not(type(v(a), x))]), aucune).

% D2 : une valeur inconnue de OEDIPAMAAS_NECESSAIRE_PALIERS est une erreur explicite
test(paliers_valeur_inconnue, [throws(error(domain_error(necessaire_paliers, 'xyz'), _))]) :-
    setup_call_cleanup(setenv('OEDIPAMAAS_NECESSAIRE_PALIERS', xyz), empreinte_code:paliers_de_l_environnement(_), unsetenv('OEDIPAMAAS_NECESSAIRE_PALIERS')).
test(paliers_vide_et_p1) :-
    setup_call_cleanup(setenv('OEDIPAMAAS_NECESSAIRE_PALIERS', ''), empreinte_code:paliers_de_l_environnement(V), unsetenv('OEDIPAMAAS_NECESSAIRE_PALIERS')),
    V == [],
    setup_call_cleanup(setenv('OEDIPAMAAS_NECESSAIRE_PALIERS', p1), empreinte_code:paliers_de_l_environnement(P), unsetenv('OEDIPAMAAS_NECESSAIRE_PALIERS')),
    P == [p1].

% idempotence : le cas du générateur (graine 20261215) : deux alternatives touchent l'atome « trône » (près le épée le trône ou le chien)
test(avenant_idempotence_deux_alternatives) :-
    Mots = [un/'DET', reine/'NOUN', avec/'ADP', agneau/'NOUN', ou/'CCONJ', le/'DET', arbre/'NOUN', près/'ADP', le/'DET', épée/'NOUN',
            le/'DET', trône/'NOUN', ou/'CCONJ', le/'DET', chien/'NOUN'],
    F0 = et([type(v(e_1_2), reine), type(v(e_1_4), agneau), type(v(e_1_7), arbre), type(v(e_1_10), épée), type(v(e_1_12), trône)]),
    nec(fr, Mots, [], F0, F1, Lims1),
    nec(fr, Mots, [], F1, F2, _),
    F2 == F1,
    F1 == et([type(v(e_1_2), reine), ou([type(v(e_1_4), agneau), et([type(v(e_1_7), arbre), type(v(e_1_10), épée)])])]),
    Lims1 == [rattachement_incertain].

% avenant (b), précision : un complément du nom (« of ») est sûr, sans note ; une autre préposition donne la note rattachement_incertain
test(avenant_rattachement_incertain_near) :-
    nec(en, [the/'DET', lion/'NOUN', or/'CCONJ', the/'DET', lamb/'NOUN', near/'ADP', the/'DET', throne/'NOUN'], [],
        et([type(v(e_1_2), lion), type(v(e_1_5), lamb), type(v(e_1_8), throne)]), F, Lims),
    F == ou([type(v(e_1_2), lion), et([type(v(e_1_5), lamb), type(v(e_1_8), throne)])]), Lims == [rattachement_incertain].
% b sans atome (« an eagle » n'a pas d'atome) : ou([lion, throne]), même note
test(avenant_rattachement_incertain_b_sans_atome) :-
    nec(en, [a/'DET', lion/'NOUN', or/'CCONJ', an/'DET', eagle/'NOUN', near/'ADP', the/'DET', throne/'NOUN'], [],
        et([type(v(e_1_2), lion), type(v(e_1_8), throne)]), F, Lims),
    F == ou([type(v(e_1_2), lion), type(v(e_1_8), throne)]), Lims == [rattachement_incertain].

% décision « of/de » : « a jug of wine or water » : lecture étroite gardée (jug exigé, ou([wine, water])), note rattachement_incertain
test(decision_of_amont_note) :-
    nec(en, [a/'DET', jug/'NOUN', of/'ADP', wine/'NOUN', or/'CCONJ', water/'NOUN'], [],
        et([type(v(e_1_2), jug), type(v(e_1_4), wine), type(v(e_1_6), water)]), F, Lims),
    F == et([type(v(e_1_2), jug), ou([type(v(e_1_4), wine), type(v(e_1_6), water)])]), Lims == [rattachement_incertain].
% a non précédé de « of/de » (déterminant) : aucune note ; « of » avant a mais aucun atome touché : aucune note
test(decision_of_amont_sans_of_pas_de_note) :-
    nec(en, [a/'DET', jug/'NOUN', with/'ADP', wine/'NOUN', or/'CCONJ', water/'NOUN'], [],
        et([type(v(e_1_2), jug), type(v(e_1_4), wine), type(v(e_1_6), water)]), F, Lims),
    F == et([type(v(e_1_2), jug), ou([type(v(e_1_4), wine), type(v(e_1_6), water)])]), Lims == [].

% précisions finales, point 1 : « soit A , soit B » corrélatif sans virgule avant le premier « soit » (deux « soit » conjonctifs, CCONJ)
test(soit_correlatif_un_mot) :-
    nec(fr, [il/'PRON', voit/'VERB', soit/'CCONJ', un/'DET', chat/'NOUN', (',')/'PUNCT', soit/'CCONJ', un/'DET', chien/'NOUN'], [],
        et([type(v(e_1_5), chat), type(v(e_1_9), chien)]), F, Lims),
    F == ou([type(v(e_1_5), chat), type(v(e_1_9), chien)]), Lims == [].
% régions de plusieurs mots : toute la proposition, note alternative_de_portee_incertaine ; la nécessaire est vidée (aucune)
test(soit_correlatif_regions_etendues) :-
    nec(fr, [la/'DET', trinité/'NOUN', est/'AUX', représentée/'VERB', soit/'CCONJ', par/'ADP', un/'DET', objet/'NOUN', (',')/'PUNCT',
             soit/'CCONJ', par/'ADP', un/'DET', animal/'NOUN'], [],
        et([type(v(e_1_2), trinité), type(v(e_1_8), objet), type(v(e_1_13), animal)]), F, Lims),
    F == aucune, Lims == [alternative_de_portee_incertaine, necessaire_vide].
% un « soit » conjonctif isolé, et le « soit » du subjonctif (AUX) : aucun effet
test(soit_isole_sans_effet) :-
    nec(fr, [il/'PRON', se/'PRON', peut/'VERB', que/'SCONJ', 'Jesus'/'PROPN', soit/'AUX', apprenti/'NOUN', et/'CCONJ', que/'SCONJ', ce/'PRON', soit/'AUX', lui/'PRON'], [],
        type(v(e_1_7), apprenti), F, Lims),
    F == type(v(e_1_7), apprenti), Lims == [].
test(soit_conjonctif_seul_sans_effet) :-
    nec(fr, [elle/'PRON', tient/'VERB', soit/'CCONJ', un/'DET', livre/'NOUN'], [],
        type(v(e_1_5), livre), F, Lims),
    F == type(v(e_1_5), livre), Lims == [].
% précisions finales, point 4 : un « ou » à un seul élément (46A21 en) est accepté par le garde, N0 n'est pas réécrite
test(ou_unaire_est_accepte) :-
    N0 = requete('46A21', ou([type(v(e_1_1), contrast)])),
    necessaire_separee:bien_formee_acceptee(N0),
    necessaire_separee:bien_formee_acceptee(requete('x', et([type(v(e_1_1), contrast)]))),
    \+ necessaire_separee:bien_formee_acceptee(requete('x', et([]))),
    \+ necessaire_separee:bien_formee_acceptee(requete('x', ou([])) ),
    C0 = compilation('46A21', en, scene, 1, N0, partielle, [], []),
    necessaire_separee:affiner_compilation(C0, C),
    C == C0.

% précisions finales, point 3 : x sans atome (« the sky ») : ou([a, b]) et la note, puisque a et b sont touchés ; avec « of » : aucune note
test(precision_x_sans_atome_note) :-
    nec(en, [a/'DET', lion/'NOUN', or/'CCONJ', a/'DET', lamb/'NOUN', near/'ADP', the/'DET', sky/'NOUN'], [],
        et([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), F, Lims),
    F == ou([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), Lims == [rattachement_incertain].
test(precision_x_sans_atome_of_sans_note) :-
    nec(en, [a/'DET', lion/'NOUN', or/'CCONJ', a/'DET', lamb/'NOUN', of/'ADP', the/'DET', sky/'NOUN'], [],
        et([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), F, Lims),
    F == ou([type(v(e_1_2), lion), type(v(e_1_5), lamb)]), Lims == [].
% précisions finales, point 2 : « N of a or b » : la note dès qu'un atome change (b seul porte un atome : a sans atome passe à ⊤)
test(precision_of_amont_atome_touche) :-
    nec(en, [a/'DET', flask/'NOUN', of/'ADP', oil/'NOUN', or/'CCONJ', water/'NOUN'], [],
        et([type(v(e_1_2), flask), type(v(e_1_6), water)]), F, Lims),
    F == type(v(e_1_2), flask), Lims == [rattachement_incertain].
test(precision_of_amont_aucun_atome_touche) :-
    nec(en, [a/'DET', flask/'NOUN', of/'ADP', oil/'NOUN', or/'CCONJ', water/'NOUN'], [],
        type(v(e_1_2), flask), F, Lims),
    F == type(v(e_1_2), flask), Lims == [].

:- end_tests(necessaire_separee_dev).
