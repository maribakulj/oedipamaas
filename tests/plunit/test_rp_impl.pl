/*  R-P (campagne B) : le possesseur d'un nom relationnel ne nomme pas l'individu. Tests d'implémentation, écrits d'après
    la spécification docs/CAMPAGNE_B_RP.md (§ 1, § 3, § 4, amendements § 6 et § 7), sans base : les libellés (libelles_lus:partie/7),
    le libellé brut (iconclass:libelle/3), les mots clés (iconclass:mot_cle/3), un petit WordNet (wordnet:s/6) et un petit
    WOLF (ressources:wolf/2) sont écrits ici.

        cd tests/plunit && swipl -g run_tests -t halt test_rp_impl.pl

    Les attendus changés par le § 7 (v3 : les formes relationnelles entrent dans la liste de leur langue, avec l'alternant
    anglais) gardent l'ancien attendu en commentaire (« v2 : »).

    Le dernier groupe (rp_base), qui contient le contrôle des variantes retirées (§ 6), demande la base compilée (OEDIPAMAAS_BASE) ; sans elle, il est sauté, avec un message.  */
:- encoding(utf8).
% (déclarées AVANT le chargement des modules : morphologie.pl indexe wordnet:s/6 à son chargement)
:- dynamic iconclass:mot_cle/3, iconclass:libelle/3, iconclass:n/1, iconclass:enfant/3, libelles_lus:partie/7.
:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, wordnet:fr/3, ressources:wolf/2.
:- use_module('../../oedipamaas/socle/oedipamaas', []).   % chargés au chargement du fichier (chemin relatif au fichier)
:- use_module('../../oedipamaas/socle/fidelite', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/morphologie', []).
:- use_module('../../oedipamaas/socle/noms_joints', []).
:- use_module('../../oedipamaas/socle/noms_relationnels', []).
:- use_module('../../oedipamaas/socle/interpretation', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(solution_sequences)).

% le petit WordNet : des noms communs en minuscules (et « john », que WordNet connaît aussi comme nom commun)
nom_wn(son). nom_wn(wife). nom_wn(daughter). nom_wn(martyr). nom_wn(head). nom_wn(god). nom_wn(table). nom_wn(round).
nom_wn(travel). nom_wn(knight). nom_wn(friend). nom_wn(house). nom_wn(page).
nom_wn(king). nom_wn(prophet). nom_wn(building). nom_wn(ark). nom_wn(young). nom_wn(person).   % § 7.3
nom_wn(city). nom_wn(smith). nom_wn(tower). nom_wn(tour).                                     % § 7.4
% le petit WOLF : les traductions françaises (mêmes synsets)
traduction_wn(son, fils). traduction_wn(wife, femme). traduction_wn(wife, 'épouse'). traduction_wn(daughter, fille).
traduction_wn(friend, ami). traduction_wn(friend, amie). traduction_wn(house, maison). traduction_wn(page, page).

installer_lexique :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    forall(( nom_wn(W), nom_wn_numero(W, I) ), assertz(wordnet:s(I, 1, W, n, 1, 5))),
    retractall(ressources:wolf(_, _)),
    forall(( traduction_wn(E, F), nom_wn_numero(E, I) ), assertz(ressources:wolf(I, F))),
    morphologie:indexer.
nom_wn_numero(W, I) :- findall(X, nom_wn(X), Xs), nth1(I, Xs, W), !.

% les jetons d'un libellé (mot/9) : la forme et la catégorie suffisent à la liste de noms
categorie(W, C) :-
    (   memberchk(W, [',', ';', ':']) -> C = 'PUNCT'
    ;   memberchk(W, [the, a, les, la, le]) -> C = 'DET'
    ;   memberchk(W, [of, de, du, des, 'd\'']) -> C = 'ADP'
    ;   sub_atom(W, 0, 1, _, I), char_type(I, upper(_)) -> C = 'PROPN'
    ;   C = 'NOUN'
    ).
phrase_de(Texte, [phrase(Ms)]) :-
    atomic_list_concat(Ws, ' ', Texte),
    findall(mot(I, W, L, C, [], 0, dep, D, F),
            ( nth1(I, Ws, W), categorie(W, C), ( C == 'PROPN' -> L = W ; downcase_atom(W, L) ), D is I * 10, F is D + 5 ),
            Ms).

% etat(N, [lab(Langue, Texte, Marques, Brut)], [kw(Langue, MotCle)])
etat(N, Labs, Kws) :-
    installer_lexique, abolish_all_tables,
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)), retractall(iconclass:mot_cle(_, _, _)),
    retractall(iconclass:libelle(_, _, _)), retractall(iconclass:n(_)),
    declarer(N),                                   % toute notation d'Iconclass a son fait n/1 (formes partagées, § 7.1)
    forall(member(lab(L, T, Ms, Brut), Labs),
           ( phrase_de(T, Ph), assertz(libelles_lus:partie(N, L, 1, propre, T, Ms, Ph)), assertz(iconclass:libelle(N, L, Brut)) )),
    forall(member(kw(L, K), Kws), assertz(iconclass:mot_cle(N, L, K))).
declarer(N) :- ( iconclass:n(N) -> true ; assertz(iconclass:n(N)) ).

% la liste de noms de (N, L) ; une seule solution attendue (déterminisme contrôlé par findall)
liste(N, L, Ks) :-
    nb_setval(definitions_langue, L),
    findall(K, ( libelles_lus:partie(N, L, 1, _, Net, Ms, Ph),
                 definitions:conditions(individu, N, L, Net, Ph, Ms, Cs), memberchk(nom(r, K), Cs) ), [Ks]).

fix('82A(FILIPPO\'S SON)',
    [ lab(en, 'Filippo \'s son', [], 'Filippo\'s son'), lab(fr, 'fils de Filippe', [variante("Philippe")], 'fils de Filippe (Philippe)') ],
    [ kw(en, 'Filippo\'s son'), kw(fr, 'fils de Filippe') ]).
fix('98C(DION\'S WIFE)',
    [ lab(en, 'the wife of Dion , tyrant of Syracuse', [recit], '(story of) the wife of Dion, tyrant of Syracuse'),
      lab(fr, 'la femme de Dion , tyran de Syracuse', [recit], '(histoire de) la femme de Dion, tyran de Syracuse') ], []).
fix('11I62(NOAH\'S SONS)',
    [ lab(en, 'Noah \'s sons', [], 'Noah\'s sons'), lab(fr, 'les fils de Noé', [], 'les fils de Noé') ],
    [ kw(en, 'Noah\'s sons') ]).
fix('95B(ORION\'S DAUGHTERS)',
    [ lab(en, 'the daughters of Orion', [recit], '(story of) the daughters of Orion'), lab(fr, 'Pasiphaé', [recit], 'Pasiphaé') ], []).
% la variante d'un nom propre qui n'est pas le complément reste (seule l'écriture entre parenthèses collée à X est retirée)
fix('82A(DION\'S WIFE)',
    [ lab(en, 'the wife of Dion', [variante("Arete")], 'the wife of Dion, the tyrant (Arete)') ], []).
% le possesseur et un autre nom par les mots clés (hors R-P)
fix('11H(JOHN OF GOD)',
    [ lab(en, 'John of God', [], 'John of God'), lab(fr, 'Jean de Dieu', [], 'Jean de Dieu') ], [ kw(fr, 'Jean de Dieu (St)') ]).
fix('11H(KNIGHTS OF THE ROUND TABLE)',
    [ lab(en, 'Knights of the Round Table', [], 'Knights of the Round Table'), lab(fr, 'chevaliers de la Table Ronde', [], 'chevaliers de la Table Ronde') ], []).

listes(N, En, Fr) :-
    fix(N, Labs, Kws), etat(N, Labs, Kws),
    liste(N, en, En0), msort(En0, En),
    (   member(lab(fr, _, _, _), Labs) -> liste(N, fr, Fr0), msort(Fr0, Fr) ; Fr = sans ).

:- begin_tests(rp_exemples).
% § 4, tableau : les listes attendues, dans les deux langues
% (v2 : en et fr ['FILIPPO\'S SON'], etc. ; § 7 : l'alternant anglais, et les mots clés de forme relationnelle)
test(filippo, [true(En-Fr == ['FILIPPO\'S SON', 'SON OF FILIPPO']-['FILIPPO\'S SON', 'FILS DE FILIPPE'])]) :-
    listes('82A(FILIPPO\'S SON)', En, Fr).
test(dion, [true(En-Fr == ['DION\'S WIFE', 'WIFE OF DION']-['DION\'S WIFE'])]) :- listes('98C(DION\'S WIFE)', En, Fr).
test(noah, [true(En-Fr == ['NOAH\'S SONS', 'SONS OF NOAH']-['NOAH\'S SONS'])]) :- listes('11I62(NOAH\'S SONS)', En, Fr).
test(orion_pasiphae_hors_rp, [true(En-Fr == ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS', 'PASIPHAE']-['ORION\'S DAUGHTERS', 'PASIPHAE'])]) :-
    listes('95B(ORION\'S DAUGHTERS)', En, Fr).
test(variante_non_collee_au_complement_gardee, [true(En == ['ARETE', 'DION\'S WIFE', 'WIFE OF DION'])]) :- listes('82A(DION\'S WIFE)', En, _).
% § 4, dernière ligne, et § 2 : ni X ni tête nom commun, liste inchangée
test(john_of_god, [true(Ks == ['JEAN DE DIEU', 'JOHN OF GOD'])]) :- listes('11H(JOHN OF GOD)', En, Fr), append(En, Fr, A), sort(A, Ks).
test(round_table_x_noms_communs, [fail]) :-
    etat(x, [], []), definitions:relationnel('KNIGHTS OF THE ROUND TABLE', _, _).
:- end_tests(rp_exemples).

:- begin_tests(rp_relationnel, [setup(etat(x, [], []))]).
forme('FILIPPO\'S SON', ['FILIPPO'], 'SON').
forme('CECROPS\' DAUGHTERS', ['CECROPS'], 'DAUGHTERS').
forme('AEDON, WIFE OF ZETHUS', ['ZETHUS'], 'WIFE').
forme('MARTYRS OF SEBASTE, FORTY', ['SEBASTE'], 'MARTYRS').
forme('SWIFT, GULLIVER\'S TRAVELS', ['GULLIVER'], 'TRAVELS').
forme('JANUS\' HEAD', ['JANUS'], 'HEAD').
forme('WIFE D\'URFE', ['URFE'], 'WIFE').
forme('WIFE DE URFE', ['URFE'], 'WIFE').
non_relationnel('PETER OF ALCANTARA').          % tête nom propre
non_relationnel('D\'URFE, ASTREE').             % pas de R avant D'
non_relationnel('HENRY\'S JOHN').               % tête de R : nom propre
non_relationnel('FILIPPO\'S').                  % R vide
non_relationnel('THE BULL\'S HEAD').            % X : un mot d'une classe fermée
non_relationnel('WIFE OF').                     % X vide
test(forme, [forall(forme(Kn, X, T)), true(R == X-T)]) :- findall(X1-T1, definitions:relationnel(Kn, X1, T1), [R]).
test(non_relationnel, [forall(non_relationnel(Kn)), fail]) :- definitions:relationnel(Kn, _, _).
test(x_nom_commun, [fail]) :- definitions:relationnel('GOD\'S SON', _, _).
:- end_tests(rp_relationnel).

% les protections de D2 ne comptent pas le possesseur parmi les mots de Kn (§ 1)
:- begin_tests(rp_protections, [setup(etat(x, [], []))]).
test(meme_personne, [fail]) :- definitions:meme_personne(['DION\'S WIFE'], 'DION TYRANT').
test(meme_personne_tete, [true]) :- definitions:meme_personne(['DION\'S WIFE'], 'THE WIFE').
test(mot_commun_complement, [fail]) :- definitions:mot_commun_avec_kn(['MARTYRS OF MAROC'], 'MAROC').
test(forme_du_nom, [fail]) :- definitions:forme_du_nom(['FILIPPO\'S SON'], 'FILIPPE').
test(protege_kn, [true]) :- definitions:protege(['CECROPS\' DAUGHTERS'], 'CECROPS\' DAUGHTERS').
test(protege_possesseur, [fail]) :- definitions:protege(['CECROPS\' DAUGHTERS'], 'CECROPS').
test(non_relationnel_inchange, [true]) :- definitions:forme_du_nom(['NERO'], 'NERON'), !.
:- end_tests(rp_protections).

% § 3 : I-P1 (retrait pur, aucune liste vidée, Kn gardé), I-P2 (Kn non relationnel : rien ne change) et la condition du
% retrait (la liste garde une clé qui porte R)
:- begin_tests(rp_invariants, [setup(etat(x, [], []))]).
test(retrait_pur, [true(Ks == ['FILIPPO LIPPI AU LIT', 'MICHEL', 'NOAH\'S SONS'])]) :-
    definitions:sans_possesseur('11I62(NOAH\'S SONS)', ['NOAH\'S SONS'],
                                ['FILIPPO LIPPI AU LIT', 'MICHEL', 'NOAH', 'NOAH\'S SONS'], Ks).
test(sans_cle_portant_r_rien_retire, [true(Ks == ['NOAH'])]) :-
    definitions:sans_possesseur(n, ['NOAH\'S SONS'], ['NOAH'], Ks).
test(kn_vide, [true(Ks == ['NOAH'])]) :- definitions:sans_possesseur(n, [], ['NOAH'], Ks).
test(non_relationnel, [true(Ks == ['ALCANTARA', 'PETER OF ALCANTARA'])]) :-
    definitions:sans_possesseur(n, ['PETER OF ALCANTARA'], ['ALCANTARA', 'PETER OF ALCANTARA'], Ks).
:- end_tests(rp_invariants).

% § 6, amendement v2
fiche(N, En, Fr, Vs, Kws) :-
    findall(variante(S), ( member(V, Vs), atom_string(V, S) ), Ms),
    foldl([V, A0, A]>>format(atom(A), '~w (~w)', [A0, V]), Vs, Fr, Brut),
    etat(N, [lab(en, En, [], En), lab(fr, Fr, Ms, Brut)], Kws).

:- begin_tests(rp_amendement).
% (1) le complément d'une autre relation n'est pas X
test(autre_relation_en, [true(En-Fr == ['ANDREA', 'DION\'S WIFE', 'WIFE OF DION']-['ANDREA', 'DION\'S WIFE'])]) :-   % v2 : sans WIFE OF DION
    N = '98C(DION\'S WIFE)', fiche(N, 'the friend of Andrea', 'une femme', [], [kw(en, 'Andrea (St)')]),
    liste(N, en, En), liste(N, fr, Fr).
test(autre_relation_fr, [true(Ks == ['ANDREA', 'DION\'S WIFE'])]) :-
    N = '98C(DION\'S WIFE)', fiche(N, 'a woman', 'l\' amie d\' Andrea', [], [kw(fr, 'Andrea (St)')]), liste(N, fr, Ks).
% la traduction de la tête de R (FILS, FEMME) désigne la même relation : JACQUES n'a aucun préfixe commun avec JAMES
test(traduction_de_la_tete, [true(En-Fr == ['JAMES\'S SON', 'SON OF JAMES']-['JAMES\'S SON'])]) :-             % v2 : sans SON OF JAMES
    N = '82A(JAMES\'S SON)', fiche(N, 'James \'s son', 'le fils de Jacques', [], [kw(fr, 'Jacques (St)')]),
    liste(N, en, En), liste(N, fr, Fr).
% deux compléments : seul celui de la relation R est X
test(deux_complements, [true(Ks == ['JAMES\'S SON'])]) :-
    N = '82A(JAMES\'S SON)',
    fiche(N, 'the son of James in the house of Andrea', 'le fils de Jacques dans la maison d\' Andrea', [], [kw(fr, 'Jacques (St)')]),
    liste(N, fr, Ks).
% sans traduction de R dans WOLF, la relation française n'est pas reconnue comme la même : pas de rang seul ; la clé que le
% mot clé apporte reste
test(sans_traduction_pas_x, [true(Ks == ['GUILLAUME', 'WILLIAM\'S BROTHER'])]) :-
    N = '82A(WILLIAM\'S BROTHER)',
    fiche(N, 'the brother of William', 'le frere de Guillaume', [], [kw(fr, 'Guillaume (St)')]),
    assertz(wordnet:s(999, 1, brother, n, 1, 5)), morphologie:indexer, abolish_all_tables,
    liste(N, fr, Ks).
% (2) une clé qui contient R ou sa traduction n'est jamais retirée
test(cle_avec_traduction_gardee, [true(Ks == ['FILIPPO FILS', 'FILIPPO\'S SON'])]) :-
    N = '82A(FILIPPO\'S SON)', fiche(N, 'Filippo \'s son', 'un jeune', ['Filippo Fils'], []), liste(N, fr, Ks).
test(cle_avec_r_au_milieu_gardee, [true(Ks == ['FILIPPO\'S SON', 'JEUNE FILS DE FILIPPE'])]) :-
    N = '82A(FILIPPO\'S SON)', fiche(N, 'Filippo \'s son', 'le fils de Filippe', ['Jeune Fils de Filippe'], []),
    liste(N, fr, Ks).
test(contient_r, [forall(member(K-Rs, ['FILIPPO FILS'-[son], 'NOAH\'S SONS'-[son], 'LA FEMME D\'EPOUSE'-[wife],
                                        'DION\'S WIVES'-[wife], 'LES FILLES'-[daughter]])), nondet]) :-
    installer_lexique, assertz(wordnet:exc(n, wives, wife)), definitions:contient_r(Rs, K).
test(ne_contient_pas_r, [forall(member(K, ['THOMSON', 'PERSON', 'SONG'])), fail]) :-
    installer_lexique, definitions:contient_r([son], K).
% la traduction de R suffit à remplir la condition
test(traduction_remplit_la_condition, [true(Ks == ['FILS DE FILIPPE'])]) :-
    N = '82A(FILIPPO\'S SON)', fiche(N, 'Filippo \'s son', 'le fils de Filippe', [], []),
    definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO', 'FILS DE FILIPPE'], Ks).
% (3) R-K s'applique comme avant le lot : « X'S R », X est une forme du premier mot de Kn (D-d), Andrea reste
test(rk_comme_avant_genitif, [true(Ks == ['ANDREA', 'FILIPPO\'S SON', 'SON OF FILIPPO'])]) :-                  % v2 : sans SON OF FILIPPO
    N = '82A(FILIPPO\'S SON)', fiche(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)')]),
    liste(N, en, Ks).
% « R OF X » : X n'est pas une forme du premier mot de Kn, « X (St) » et « Andrea (St) » font deux personnes : R-K retire les
% deux, comme avant le lot (I-P1 : aucune clé gardée que R-K retirait)
test(rk_comme_avant_r_of_x, [true(Ks == ['FILIPPO\'S SON', 'SON OF FILIPPO'])]) :-                              % v2 : ['SON OF FILIPPO']
    N = '82A(SON OF FILIPPO)', fiche(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)')]),
    liste(N, en, Ks).
% deux vraies autres personnes : R-K s'applique comme avant
test(dd_deux_autres_personnes, [true(Ks == ['FILIPPO\'S SON', 'SON OF FILIPPO'])]) :-                           % v2 : ['FILIPPO\'S SON']
    N = '82A(FILIPPO\'S SON)',
    fiche(N, 'a youth', 'un jeune', [], [kw(en, 'Filippo (St)'), kw(en, 'Andrea (St)'), kw(en, 'Menippe (St)')]),
    liste(N, en, Ks).
% WOLF absent : erreur, pas de repli
test(wolf_absent_erreur, [error(existence_error(procedure, _))]) :-
    N = '82A(FILIPPO\'S SON)', fiche(N, 'a youth', 'un jeune', [], []),
    setup_call_cleanup(
        ( findall(S-W, ressources:wolf(S, W), Faits), abolish(ressources:wolf/2) ),
        definitions:sans_possesseur(N, ['FILIPPO\'S SON'], ['FILIPPO', 'FILIPPO\'S SON'], _),
        ( dynamic(ressources:wolf/2), forall(member(S-W, Faits), assertz(ressources:wolf(S, W))) )).
:- end_tests(rp_amendement).

% --- § 7 (v3) : les formes relationnelles ------------------------------------------------------------------------------

% un petit WordNet de plus pour ces tests (martyr, filles)
installer_v3(N, Labs, Kws) :-
    etat(N, Labs, Kws),
    assertz(wordnet:s(800, 1, martyr, n, 1, 5)), assertz(ressources:wolf(800, martyr)),
    morphologie:indexer, abolish_all_tables.

% les formes de N dans les deux langues (deux listes, une seule réponse)
formes(N, En, Fr) :-
    definitions:nom_de_la_notation(N, Kn),
    findall(E-F, ( definitions:formes_de_la_personne(N, en, Kn, E), definitions:formes_de_la_personne(N, fr, Kn, F) ), [En-Fr]).

:- begin_tests(rp_formes_v3).

% inversion d'Iconclass (« fils de Noé (les) ») et traduction par le complément de même relation (NOE) ; alternant en anglais
% seulement
test(noah, [true(En-Fr == ['NOAH\'S SONS', 'SONS OF NOAH']-['FILS DE NOE', 'NOAH\'S SONS'])]) :-
    installer_v3('11I62(NOAH\'S SONS)',
                 [ lab(en, 'Noah \'s sons', [], 'Noah\'s sons (not in biblical context)'),
                   lab(fr, 'les fils de Noé', [], 'les fils de Noé (hors du contexte biblique)') ],
                 [ kw(en, 'Noah\'s sons'), kw(fr, 'fils de Noé (les)'), kw(en, 'history') ]),
    formes('11I62(NOAH\'S SONS)', En, Fr).
% contraction « du » ; « R OF X » -> « X'S R » en anglais ; aucune forme d'une langue dans l'autre, aucune clé faite de X seul
test(maroc, [true(En-Fr == ['MAROC\'S MARTYRS', 'MARTYRS OF MAROC']-['MARTYRS DU MAROC', 'MARTYRS OF MAROC'])]) :-
    installer_v3('11H(MARTYRS OF MAROC)',
                 [ lab(en, 'Martyrs of Maroc', [], 'Martyrs of Maroc'), lab(fr, 'Martyrs du Maroc', [], 'Martyrs du Maroc') ],
                 [ kw(en, 'Martyrs of Maroc'), kw(en, 'Maroc'), kw(en, 'martyr'), kw(fr, 'Martyrs du Maroc'), kw(fr, 'Maroc') ]),
    formes('11H(MARTYRS OF MAROC)', En, Fr).
% autre relation, autre possesseur, « Nom (rôle) », génitif d'une autre tête : écartés
test(ecartes, [true(En-Fr == ['DION\'S WIFE', 'WIFE OF DION']-['DION\'S WIFE'])]) :-
    installer_v3('98C(DION\'S WIFE)',
                 [ lab(en, 'the wife of Dion', [], 'the wife of Dion'), lab(fr, 'la femme de Dion', [], 'la femme de Dion') ],
                 [ kw(en, 'house of Dion'), kw(en, 'wife of Andrea'), kw(en, 'Andrea (wife of Dion)'), kw(en, 'Dion\'s house'),
                   kw(en, 'the wife of Dion, tyrant'), kw(fr, 'maison de Dion'), kw(fr, 'femme d\'Andrea') ]),
    formes('98C(DION\'S WIFE)', En, Fr).
% un X sans support (ni égal, ni forme au sens de D-a, ni complément de même relation dans un libellé) : écarté
test(possesseur_sans_support, [true(Fr == ['PROETUS\' DAUGHTERS'])]) :-
    installer_v3('95B(PROETUS\' DAUGHTERS)',
                 [ lab(en, 'the daughters of Proetus', [], '(story of) the daughters of Proetus'), lab(fr, 'Sémélé', [], '(histoire de) Sémélé') ],
                 [ kw(fr, 'filles de Protée') ]),
    formes('95B(PROETUS\' DAUGHTERS)', _, Fr).
% le même X, avec ce complément dans le libellé : c'est sa traduction (§ 6)
test(possesseur_traduit_par_le_libelle, [true(Fr == ['FILLES DE PROTEE', 'PROETUS\' DAUGHTERS'])]) :-
    installer_v3('95B(PROETUS\' DAUGHTERS)',
                 [ lab(en, 'the daughters of Proetus', [], '(story of) the daughters of Proetus'), lab(fr, 'les filles de Protée', [], '(histoire de) les filles de Protée') ],
                 [ kw(fr, 'filles de Protée') ]),
    formes('95B(PROETUS\' DAUGHTERS)', _, Fr).
% un libellé à aspect (« … - petite enfance ») : le complément s'arrête au tiret d'aspect
test(possesseur_traduit_dans_un_libelle_a_aspect, [true(Fr == ['FILLES DE PROTEE', 'PROETUS\' DAUGHTERS'])]) :-
    installer_v3('95B(PROETUS\' DAUGHTERS)',
                 [ lab(en, 'the daughters of Proetus', [], '(story of) the daughters of Proetus - early life'),
                   lab(fr, 'les filles de Protée', [], '(histoire des) filles de Protée - petite enfance') ],
                 [ kw(fr, 'filles de Protée') ]),
    formes('95B(PROETUS\' DAUGHTERS)', _, Fr).
% les descendantes reçoivent les formes des notations de même nom dont elles descendent, comme elles reçoivent Kn
test(descendantes,[true(En-Fr == ['DION\'S WIFE', 'WIFE OF DION']-['DION\'S WIFE', 'FEMME DE DION'])]) :-
    installer_v3('98C(DION\'S WIFE)',
                 [ lab(en, 'the wife of Dion', [recit], '(story of) the wife of Dion'), lab(fr, 'la femme de Dion', [recit], '(histoire de) la femme de Dion') ],
                 [ kw(en, 'Dion\'s wife'), kw(fr, 'femme de Dion') ]),
    F = '98C(DION\'S WIFE)1',
    declarer(F),
    phrase_de('birth of the wife of Dion', Ph),
    assertz(libelles_lus:partie(F, en, 1, propre, 'birth', [recit], Ph)),
    assertz(libelles_lus:partie(F, fr, 1, propre, 'naissance', [recit], Ph)),
    formes(F, En, Fr).
% § 7.1 : la racine reçoit la forme qu'atteste un mot clé d'une descendante, comme les autres descendantes ; une notation d'un
% autre nom ne donne rien
descendante(N, L, Kw) :- declarer(N), forall(member(K, Kw), assertz(iconclass:mot_cle(N, L, K))).
filles_d_orion :-
    installer_v3('95B(ORION\'S DAUGHTERS)',
                 [ lab(en, 'the daughters of Orion', [recit], '(story of) the daughters of Orion'),
                   lab(fr, 'les filles d\' Orion', [recit], '(histoire de) les filles d\'Orion') ], []),
    descendante('95B(ORION\'S DAUGHTERS)7', fr, []),
    descendante('95B(ORION\'S DAUGHTERS)78', fr, ['filles d\'Orion']),
    descendante('95B(CECROPS\' DAUGHTERS)78', fr, ['filles de Cécrops']),
    abolish_all_tables.
test(partage_de_la_descendante_a_la_racine,
     [forall(member(N, ['95B(ORION\'S DAUGHTERS)', '95B(ORION\'S DAUGHTERS)7', '95B(ORION\'S DAUGHTERS)78'])),
      true(En-Fr == ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS']-['FILLES D\'ORION', 'ORION\'S DAUGHTERS'])]) :-
    filles_d_orion, formes(N, En, Fr).
% le possesseur d'un mot clé est jugé avec les libellés de la notation qui le porte : sans appui là, la forme n'est pas
% attestée, même si une autre notation du nom traduit X
test(possesseur_juge_sur_la_notation_porteuse, [true(Fr == ['PROETUS\' DAUGHTERS'])]) :-
    installer_v3('95B(PROETUS\' DAUGHTERS)',
                 [ lab(en, 'the daughters of Proetus', [], '(story of) the daughters of Proetus'),
                   lab(fr, 'les filles de Protée', [], '(histoire de) les filles de Protée') ], []),
    descendante('95B(PROETUS\' DAUGHTERS)7', fr, ['filles de Protée']),
    abolish_all_tables,
    formes('95B(PROETUS\' DAUGHTERS)', _, Fr).
% un nom qu'aucune notation n'a : erreur, pas une liste vide
test(nom_sans_notation, [error(existence_error(notations_du_nom, 'NOBODY\'S SON'))]) :-
    etat(x, [], []), noms_relationnels:formes_du_nom('NOBODY\'S SON', definitions:cle_d_individu, _, _).
% le lexique prend les mots clés de toutes les notations du nom, dès qu'une d'elles est un individu ou un récit
test(lexique_partage, [true(Ks == ['DAUGHTERS OF ORION', 'FILLES D\'ORION', 'ORION\'S DAUGHTERS'])]) :-
    filles_d_orion,
    noms_joints:cles_des_noms_relationnels(Ks).
% un nom non relationnel n'a pas de forme
test(non_relationnel, [true(En-Fr == []-[])]) :-
    installer_v3('11H(JOHN OF GOD)', [ lab(en, 'John of God', [], 'John of God') ], [ kw(en, 'John of God') ]),
    formes('11H(JOHN OF GOD)', En, Fr).

:- end_tests(rp_formes_v3).

% --- § 7 : le lecteur joint les noms relationnels --------------------------------------------------------------------

lexique_relationnel(Js, Rs) :-
    sans_lexique, dynamic(noms_joints_index:nom_joint/1), dynamic(noms_joints_index:nom_relationnel/1),
    forall(member(K, Js), assertz(noms_joints_index:nom_joint(K))),
    forall(member(K, Rs), assertz(noms_joints_index:nom_relationnel(K))).
sans_lexique :-
    forall(member(P, [nom_joint, nom_relationnel]),
           ( G =.. [P, _], ( predicate_property(noms_joints_index:G, defined) -> abolish(noms_joints_index:P/1) ; true ) )).

% analyses écrites à la main (comme l'analyseur UDPipe les donne) : m(Forme, Lemme, Categorie, Tete, Relation) ; les
% positions sont lues dans le texte
analyse_de(Texte, Specs, [phrase(Ws)]) :- jetons_de(Specs, Texte, 0, 1, Ws).
jetons_de([], _, _, _, []).
jetons_de([m(F, L, C, H, R)|Ms], Texte, P, I, [mot(I, F, L, C, [], H, R, D, Fin)|Ws]) :-
    once(( sub_atom(Texte, D, Lg, _, F), D >= P )),
    Fin is D + Lg, J is I + 1, jetons_de(Ms, Texte, Fin, J, Ws).

lecture(Texte, Specs, Options, Fs) :-
    analyse_de(Texte, Specs, Ph),
    findall(F, interpretation:interpreter(Texte, en, description, 0, Ph, F, Options), [Fs]).
% les noms lus, avec la tête de leur référent
noms_lus(Fs, Ns) :- findall(T-N, ( member(nom(_, E, N, _), Fs), member(entite(E, T, _), Fs) ), Ns0), msort(Ns0, Ns).

noahs_sons(G, [m('Noah', 'Noah', 'PROPN', 3, 'nmod:poss'), m(G, '\'s', 'PART', 1, case), m(sons, son, 'NOUN', 0, root)]).

:- begin_tests(rp_lecture_v3, [cleanup(sans_lexique)]).

% le génitif : un nom de plus sur « sons », Noé reste un référent nommé ; rien d'autre ne change
test(genitif, [true(Ns == [nom_propre-'Noah', son-'Noah\'s sons'])]) :-
    lexique_relationnel([], ['NOAH\'S SONS']), noahs_sons('\'s', S),
    lecture('Noah\'s sons', S, [noms_relationnels(true)], Fs), noms_lus(Fs, Ns).
test(genitif_additif) :-
    lexique_relationnel([], ['NOAH\'S SONS']), noahs_sons('\'s', S),
    lecture('Noah\'s sons', S, [], F0), lecture('Noah\'s sons', S, [noms_relationnels(true)], F1),
    subtract(F0, F1, Retires), assertion(Retires == []),
    subtract(F1, F0, Ajoutes),
    findall(A-P, member(nom(A, _, 'Noah\'s sons', P), Ajoutes), [A-P]),
    % tout fait ajouté parle du nom ajouté (ses qualifications) ou de son passage
    forall(member(X, Ajoutes), assertion(( X =.. [_|Args], ( memberchk(A, Args) -> true ; memberchk(P, Args) ) ))).
test(hors_lexique_sans_changement) :-
    lexique_relationnel([], ['NOAH\'S SONS']),
    S = [m('Noah', 'Noah', 'PROPN', 3, 'nmod:poss'), m('\'s', '\'s', 'PART', 1, case), m('Arcs', 'Arcs', 'NOUN', 0, root)],
    lecture('Noah\'s Arcs', S, [], F0), lecture('Noah\'s Arcs', S, [noms_relationnels(true)], F1),
    assertion(F0 == F1).
% sans l'option (la compilation des libellés) : la lecture d'avant
test(sans_option, [true(Ns == [nom_propre-'Noah'])]) :-
    lexique_relationnel([], ['NOAH\'S SONS']), noahs_sons('\'s', S),
    lecture('Noah\'s sons', S, [], Fs), noms_lus(Fs, Ns).
% l'apostrophe typographique donne la graphie des listes
test(apostrophe_typographique, [true(Ns == [nom_propre-'Noah', son-'Noah\'s sons'])]) :-
    lexique_relationnel([], ['NOAH\'S SONS']), noahs_sons('’s', S),
    lecture('Noah’s sons', S, [noms_relationnels(true)], Fs), noms_lus(Fs, Ns).
% après un « s », le génitif s'écrit « ' » ou « 's » : le nom ajouté est celui du lexique
test(genitif_apres_s, [true(Ns == [daughter-'Proetus\' daughters', nom_propre-'Proetus'])]) :-
    lexique_relationnel([], ['PROETUS\' DAUGHTERS']),
    lecture('Proetus\'s daughters', [m('Proetus', 'Proetus', 'PROPN', 3, 'nmod:poss'), m('\'s', '\'s', 'PART', 1, case),
                                     m(daughters, daughter, 'NOUN', 0, root)], [noms_relationnels(true)], Fs),
    noms_lus(Fs, Ns).
% « R OF X » sous une tête nom commun, précédée d'un article
test(of, [true(Ns == [nom_propre-'Noah', son-'sons of Noah'])]) :-
    lexique_relationnel([], ['SONS OF NOAH']),
    lecture('The sons of Noah', [m('The', the, 'DET', 2, det), m(sons, son, 'NOUN', 0, root), m(of, of, 'ADP', 4, case),
                                 m('Noah', 'Noah', 'PROPN', 2, nmod)], [noms_relationnels(true)], Fs),
    noms_lus(Fs, Ns).
% « d’ » analysé en flat:name (limite C1 de D1c) : la suite de mots est jointe quand même, sur « filles »
test(elision_flat, [true(memberchk(filles-'filles d\'Orion', Ns))]) :-
    lexique_relationnel([], ['FILLES D\'ORION']),
    lecture('Les filles d’Orion', [m('Les', le, 'DET', 2, det), m(filles, filles, 'NOUN', 0, root),
                                   m('d’', 'd’', 'PROPN', 2, appos), m('Orion', 'Orion', 'PROPN', 3, 'flat:name')],
            [noms_relationnels(true)], Fs),
    noms_lus(Fs, Ns).
% plusieurs mots dans R : la tête est le dernier
test(r_de_plusieurs_mots, [true(memberchk(wife-'Dion\'s second wife', Ns))]) :-
    lexique_relationnel([], ['DION\'S SECOND WIFE']),
    lecture('Dion\'s second wife', [m('Dion', 'Dion', 'PROPN', 4, 'nmod:poss'), m('\'s', '\'s', 'PART', 1, case),
                                    m(second, second, 'ADJ', 4, amod), m(wife, wife, 'NOUN', 0, root)],
            [noms_relationnels(true)], Fs),
    noms_lus(Fs, Ns).
% déjà un seul nom par R-J : pas de second nom identique
test(pas_de_doublon_avec_r_j, [true(Ns == [nom_propre-'Martyrs of Maroc'])]) :-
    lexique_relationnel(['MARTYRS OF MAROC'], ['MARTYRS OF MAROC']),
    lecture('Martyrs of Maroc', [m('Martyrs', 'Martyrs', 'PROPN', 0, root), m(of, of, 'ADP', 3, case),
                                 m('Maroc', 'Maroc', 'PROPN', 1, nmod)], [noms_relationnels(true)], Fs),
    noms_lus(Fs, Ns).

:- end_tests(rp_lecture_v3).

% --- § 7.2 (I-P6) : un nom joint ne coupe pas un nom propre plus long ------------------------------------------------
%
% Les analyses sont celles qu'UDPipe 1 (modèles 2.5) donne de ces textes, recopiées à la main.

% les noms relationnels ajoutés par la jonction (ceux que la lecture sans l'option n'a pas)
ajoutes(Lexique, Texte, Specs, Noms) :-
    lexique_relationnel([], Lexique),
    lecture(Texte, Specs, [], F0), lecture(Texte, Specs, [noms_relationnels(true)], F1),
    findall(N, ( member(nom(_, _, N, _), F1), \+ memberchk(nom(_, _, N, _), F0) ), Ns0),
    msort(Ns0, Noms).

% « R OF X » : « The R of X », puis la suite du nom (les jetons à partir du cinquième)
de(Tete, X, Suite, [m('The', the, 'DET', 2, det), m(Tete, Tete, 'NOUN', 0, root), m(of, of, 'ADP', 4, case),
                    m(X, X, 'PROPN', 2, nmod)|Suite]).
% « X'S R », précédé ou non d'autres jetons
genitif_de(Marque, X, R, [m(X, X, 'PROPN', 3, 'nmod:poss'), m(Marque, '\'s', 'PART', 1, case), m(R, R, 'NOUN', 0, root)]).

lex(['SON OF FILIPPO', 'FILIPPO\'S SON', 'WIFE OF DION', 'DION\'S WIFE', 'SONS OF NOAH', 'NOAH\'S SONS',
     'DAUGHTERS OF ORION', 'FILLES D\'ORION', 'ORION\'S DAUGHTERS', 'FEMME DE DION', 'PROETUS\' DAUGHTERS',
     'SWIFT, GULLIVER\'S TRAVELS', 'MARTYRS OF MAROC']).

:- begin_tests(rp_nom_complet, [setup(installer_lexique), cleanup(sans_lexique)]).

% après la suite : un nom propre contigu en flat
test(flat_apres, [forall(member(Tete-X-Y, [son-'Filippo'-'Lippi', wife-'Dion'-'Boucicault', sons-'Noah'-'Webster',
                                            daughters-'Orion'-'Smith'])),
                  true(Ns == [])]) :-
    atomic_list_concat(['The', Tete, of, X, Y], ' ', T), de(Tete, X, [m(Y, Y, 'PROPN', 4, flat)], S),
    lex(L), ajoutes(L, T, S, Ns).
% les mêmes sans la suite : joints (la règle ne refuse rien d'autre)
test(sans_suite, [forall(member(Tete-X, [son-'Filippo', wife-'Dion', sons-'Noah', daughters-'Orion'])), true(Ns == [N])]) :-
    atomic_list_concat(['The', Tete, of, X], ' ', T), atomic_list_concat([Tete, of, X], ' ', N), de(Tete, X, [], S),
    lex(L), ajoutes(L, T, S, Ns).
% un nom propre contigu que l'analyseur rattache ailleurs (appos sur un autre mot)
test(propn_contigu_sans_lien, [true(Ns == [])]) :-
    de(son, 'Filippo', [m('Brunelleschi', 'Brunelleschi', 'PROPN', 2, appos)], S),
    lex(L), ajoutes(L, 'The son of Filippo Brunelleschi', S, Ns).
% § 7.3 : un nom commun voisin ne prolonge pas le nom, même relié par compound (« building »)
% v3.2 : Ns == []
test(compound_apres, [true(Ns == ['sons of Noah'])]) :-
    lex(L),
    ajoutes(L, 'The sons of Noah building', [m('The', the, 'DET', 2, det), m(sons, son, 'NOUN', 0, root), m(of, of, 'ADP', 5, case),
                                             m('Noah', 'Noah', 'PROPN', 5, compound), m(building, building, 'NOUN', 2, nmod)], Ns).
% la ponctuation sépare : ni contigu ni lié
test(virgule_apres, [true(Ns == ['sons of Noah'])]) :-
    de(sons, 'Noah', [m(',', ',', 'PUNCT', 6, punct), m('Webster', 'Webster', 'PROPN', 2, appos)], S),
    lex(L), ajoutes(L, 'The sons of Noah, Webster', S, Ns).
% § 7.3 : une particule suivie d'un mot de nom propre continue le nom, comme dans R-J
% v3.2 : Ns == ['wife of Dion']
test(complement_apres, [true(Ns == [])]) :-
    de(wife, 'Dion', [m(of, of, 'ADP', 6, case), m('Syracuse', 'Syracuse', 'PROPN', 4, nmod)], S),
    lex(L), ajoutes(L, 'The wife of Dion of Syracuse', S, Ns).
% « d’ » rangé en nom propre : Orion et Dupont sont deux parties flat d'un même nom
test(elision_nom_plus_long, [true(Ns == [])]) :-
    lex(L),
    ajoutes(L, 'Les filles d’Orion Dupont', [m('Les', le, 'DET', 2, det), m(filles, filles, 'NOUN', 0, root),
                                             m('d’', 'd’', 'PROPN', 2, appos), m('Orion', 'Orion', 'PROPN', 3, 'flat:name'),
                                             m('Dupont', 'Dupont', 'PROPN', 3, 'flat:name')], Ns).
% « X'S R » : le mot précédent en flat (X dépendant de lui) ou frère flat de X
test(flat_avant, [true(Ns == [])]) :-
    lex(L),
    ajoutes(L, 'John Dion\'s wife', [m('John', 'John', 'PROPN', 4, 'nmod:poss'), m('Dion', 'Dion', 'PROPN', 1, flat),
                                     m('\'s', '\'s', 'PART', 1, case), m(wife, wife, 'NOUN', 0, root)], Ns).
test(frere_flat_avant, [true(Ns == [])]) :-
    lex(L),
    ajoutes(L, 'Lucius Cassius Dion\'s wife', [m('Lucius', 'Lucius', 'PROPN', 5, 'nmod:poss'), m('Cassius', 'Cassius', 'PROPN', 1, flat),
                                               m('Dion', 'Dion', 'PROPN', 1, flat), m('\'s', '\'s', 'PART', 1, case),
                                               m(wife, wife, 'NOUN', 0, root)], Ns).
% § 7.3 : un titre ou un nom commun voisin ne prolonge pas le nom
% v3.2 : Ns == []
test(compound_avant, [true(Ns == ['Dion\'s wife'])]) :-
    lex(L),
    ajoutes(L, 'King Dion\'s wife', [m('King', 'King', 'PROPN', 2, compound), m('Dion', 'Dion', 'PROPN', 4, 'nmod:poss'),
                                     m('\'s', '\'s', 'PART', 2, case), m(wife, wife, 'NOUN', 0, root)], Ns).
% § 7.3 : « Young » (nom commun) ne prolonge pas le nom
test(avant_sans_lien, [true(Ns == ['Noah\'s sons'])]) :-
    lex(L),
    ajoutes(L, 'Young Noah\'s sons', [m('Young', young, 'ADP', 4, case), m('Noah', 'Noah', 'PROPN', 4, 'nmod:poss'),
                                      m('\'s', '\'s', 'PART', 2, case), m(sons, son, 'NOUN', 0, root)], Ns).
% « X'S R » : le nom propre qui suit R n'allonge pas le possesseur
test(propn_apres_le_genitif, [true(Ns == ['Filippo\'s son'])]) :-
    genitif_de('\'s', 'Filippo', son, S0), append(S0, [m('Filippino', 'Filippino', 'PROPN', 3, appos)], S),
    lex(L), ajoutes(L, 'Filippo\'s son Filippino', S, Ns).
% le modèle français donne « Noah's » d'un seul jeton, et sépare « Proetus » de « ' » (ponctuation)
test(genitif_colle, [true(Ns == ['Noah\'s sons'])]) :-
    lex(L), ajoutes(L, 'Noah\'s sons', [m('Noah\'s', 'Noah\'s', 'ADJ', 2, amod), m(sons, sons, 'NOUN', 0, root)], Ns).
test(genitif_colle_flat_avant, [true(Ns == [])]) :-
    lex(L), ajoutes(L, 'John Dion\'s wife', [m('John', 'John', 'PROPN', 0, root), m('Dion\'s', 'Dion\'s', 'PROPN', 1, 'flat:name'),
                                             m(wife, wife, 'NOUN', 1, 'flat:name')], Ns).
test(apostrophe_seule, [true(Ns == ['Proetus\' daughters'])]) :-
    lex(L), ajoutes(L, 'Proetus\' daughters', [m('Proetus', 'Proetus', 'PROPN', 0, root), m('\'', '\'', 'PUNCT', 1, punct),
                                               m(daughters, daughters, 'NOUN', 1, 'flat:name')], Ns).
% « Auteur, Titre » : X est ce qui précède le génitif depuis la virgule ; le prénom de l'auteur ne compte pas, celui du
% personnage compte
auteur_titre(T, Avant, S) :-
    append(Avant, ['Swift', ',', 'Gulliver', '\'s', 'Travels'], Fs), atomic_list_concat(Fs, ' ', T0),
    atomic_list_concat(Ps, ' , ', T0), atomic_list_concat(Ps, ', ', T1),
    atomic_list_concat(Qs, ' \'s', T1), atomic_list_concat(Qs, '\'s', T),
    length(Avant, K), I is K + 1, G is K + 3, R is K + 5,
    findall(m(F, F, 'PROPN', I, flat), member(F, Avant), Ms),
    append(Ms, [m('Swift', 'Swift', 'PROPN', R, list), m(',', ',', 'PUNCT', G, punct),
                m('Gulliver', 'Gulliver', 'PROPN', R, 'nmod:poss'), m('\'s', '\'s', 'PART', G, case),
                m('Travels', 'Travels', 'PROPN', 0, root)], S).
test(auteur_titre, [true(memberchk('Swift, Gulliver\'s Travels', Ns))]) :-
    auteur_titre(T, [], S), lex(L), ajoutes(L, T, S, Ns).
test(prenom_du_personnage, [true(Ns == [])]) :-
    lex(L),
    ajoutes(L, 'Swift, Lemuel Gulliver\'s Travels',
            [m('Swift', 'Swift', 'PROPN', 7, list), m(',', ',', 'PUNCT', 4, punct),
             m('Lemuel', 'Lemuel', 'PROPN', 7, 'nmod:poss'), m('Gulliver', 'Gulliver', 'PROPN', 3, flat),
             m('\'s', '\'s', 'PART', 3, case), m('Travels', 'Travels', 'PROPN', 0, root)], Ns).
% § 7.3 : après « R OF X », la fin du nom se juge sur le mot, quelle que soit son étiquette
apres_x(Tete, X, Mots, Suite) :-                   % The Tete of X Mot...
    findall(m(F, F, C, 4, Rel), member(F-C-Rel, Mots), Ms), de(Tete, X, Ms, Suite).
ajoutes_apres(Tete, X, Mots, Ns) :-
    findall(F, member(F-_-_, Mots), Fs), atomic_list_concat(['The', Tete, of, X|Fs], ' ', T),
    apres_x(Tete, X, Mots, S), lex(L), ajoutes(L, T, S, Ns).
% nom propre contigu : continue, sans aucun lien flat
test(sept3_propre_contigu, [true(Ns == [])]) :- ajoutes_apres(sons, 'Noah', ['Webster'-'NOUN'-dep], Ns).
% nom commun en minuscules, titre (« Saint »), autre mot en minuscules (limite déclarée), mot d'une classe fermée :
% n'allongent pas
% v3.3 : la liste portait aussi 'Ark' (nom commun à majuscule) ; § 7.4 : il prolonge (sept4_majuscule)
test(sept3_voisin_sans_effet, [forall(member(F, [ark, 'Saint', 'St.', webster, gathered, 'In', 'The'])),
                               true(Ns == ['sons of Noah'])]) :-
    ajoutes_apres(sons, 'Noah', [F-'PROPN'-flat], Ns).
% § 7.4 : du côté de X, hors tête de phrase, la majuscule prolonge le nom même si le mot est un nom commun de WordNet
% v3.3 (sept3_patronyme_nom_commun_escalade) : Ns == ['daughters of Orion']
test(sept4_majuscule, [forall(member(Tete-X-F, [daughters-'Orion'-'Smith', sons-'Noah'-'Ark', sons-'Noah'-'Young',
                                                  wife-'Dion'-'King'])),
                       true(Ns == [])]) :-
    ajoutes_apres(Tete, X, [F-'NOUN'-dep], Ns).
test(sept4_maroc_city, [true(Ns == [])]) :- ajoutes_apres(martyrs, 'Maroc', ['City'-'PROPN'-flat], Ns).
% le même en minuscules : un nom commun, joint
test(sept4_maroc_city_minuscule, [true(Ns == ['martyrs of Maroc'])]) :-
    ajoutes_apres(martyrs, 'Maroc', [city-'NOUN'-compound], Ns).
% un nom d'individu d'Iconclass qui est aussi un nom commun de WordNet (« John ») reste un nom, même en tête de phrase
% v3.3 : le texte était « The sons of Noah John » ; hors tête de phrase l'individu ne décide plus (§ 7.4)
jean_en_tete(Ns) :-
    lex(L), ajoutes(L, 'John Noah\'s sons', [m('John', 'John', 'PROPN', 4, 'nmod:poss'), m('Noah', 'Noah', 'PROPN', 1, flat),
                                             m('\'s', '\'s', 'PART', 1, case), m(sons, son, 'NOUN', 0, root)], Ns).
test(sept3_individu_nom_commun,
     [setup(( assertz(wordnet:s(900002, 1, john, n, 1, 5), R4), morphologie:indexer,
              nom_wn_numero(person, I), assertz(wordnet:lexfile(I, 'noun.person'), R0),
              assertz(iconclass:n('11H(JOHN)'), R1), assertz(iconclass:enfant('11H(...)', '11H(JOHN)', 1), R2),
              assertz(iconclass:libelle('11H(...)', en, 'male persons (with NAME)'), R3), abolish_all_tables )),
      cleanup(( maplist(erase, [R0, R1, R2, R3, R4]), abolish_all_tables )), true(Ns == [])]) :-
    jean_en_tete(Ns).
% le même sans la notation : « John » n'est qu'un nom commun de WordNet ; en tête de phrase, il ne prolonge pas le nom
test(sept3_nom_commun_sans_individu,
     [setup(( assertz(wordnet:s(900002, 1, john, n, 1, 5), R), morphologie:indexer, abolish_all_tables )),
      cleanup(( erase(R), abolish_all_tables )), true(Ns == ['Noah\'s sons'])]) :-
    jean_en_tete(Ns).
% § 7.4 : un nom commun à majuscule en tête de phrase ne prolonge pas le nom (un guillemet avant lui n'est pas un mot)
test(sept4_tete_de_phrase, [forall(member(F, ['King', 'Young', 'Smith'])), true(Ns == ['Noah\'s sons'])]) :-
    atomic_list_concat(['" ', F, ' Noah\'s sons'], T), lex(L),
    ajoutes(L, T, [m('"', '"', 'PUNCT', 5, punct), m(F, F, 'PROPN', 3, compound), m('Noah', 'Noah', 'PROPN', 5, 'nmod:poss'),
                   m('\'s', '\'s', 'PART', 3, case), m(sons, son, 'NOUN', 0, root)], Ns).
% § 7.4 : hors tête de phrase, le même mot prolonge le nom ; « King » n'est pas un titre du § 6
test(sept4_hors_tete, [forall(member(F, ['King', 'Young', 'Smith'])), true(Ns == [])]) :-
    atomic_list_concat(['View of ', F, ' Noah\'s sons'], T), lex(L),
    ajoutes(L, T, [m('View', view, 'NOUN', 0, root), m(of, of, 'ADP', 6, case), m(F, F, 'PROPN', 4, compound),
                   m('Noah', 'Noah', 'PROPN', 6, 'nmod:poss'), m('\'s', '\'s', 'PART', 4, case),
                   m(sons, son, 'NOUN', 1, nmod)], Ns).
% § 7.4 : « du côté de X » seulement : après « X'S R », un nom commun à majuscule relié à X reste sans effet (§ 7.3)
test(sept4_apres_r, [true(Ns == ['Noah\'s sons'])]) :-
    genitif_de('\'s', 'Noah', sons, S0), append(S0, [m('Building', building, 'NOUN', 1, compound)], S),
    lex(L), ajoutes(L, 'Noah\'s sons Building', S, Ns).
% « O'Brien » est lu entier (mot_ferme/1 n'en lirait que « o »)
test(sept3_apostrophe_interieure, [true(Ns == [])]) :- ajoutes_apres(sons, 'Noah', ['O\'Brien'-'PROPN'-flat], Ns).
% particule suivie d'un mot de nom propre, avec au plus un article ; « d' » collé
test(sept3_particule, [forall(member(Mots, [[de-'ADP'-case, 'Champaigne'-'PROPN'-nmod],
                                            ['Van'-'PROPN'-flat, 'Dyck'-'PROPN'-flat],
                                            ['d\''-'PROPN'-case, 'Orléans'-'PROPN'-nmod],
                                            ['d’Orléans'-'PROPN'-nmod]])),
                       true(Ns == [])]) :-
    ajoutes_apres(son, 'Filippo', Mots, Ns).
test(sept3_particule_article, [true(Ns == [])]) :-
    lex(L), de(son, 'Filippo', [m(de, de, 'ADP', 7, case), m(la, le, 'DET', 7, det), m('Tour', 'Tour', 'PROPN', 4, nmod)], S),
    ajoutes(L, 'The son of Filippo de la Tour', S, Ns).
% particule sans mot de nom propre : le nom ne continue pas
% v3.3 : le premier cas était 'Ark' (à majuscule) ; § 7.4 : il prolonge (sept4_particule)
test(sept3_particule_sans_nom, [forall(member(Mots, [[of-'ADP'-case, ark-'NOUN'-nmod], [of-'ADP'-case],
                                                     [de-'ADP'-case, ',' -'PUNCT'-punct]])),
                                true(Ns == ['son of Filippo'])]) :-
    ajoutes_apres(son, 'Filippo', Mots, Ns).
% § 7.4 : après la particule, un nom commun à majuscule prolonge aussi le nom (lecture à confirmer)
test(sept4_particule, [forall(member(Mots, [[of-'ADP'-case, 'Ark'-'NOUN'-nmod], [de-'ADP'-case, 'Tower'-'PROPN'-nmod],
                                            ['d\''-'PROPN'-case, 'Tour'-'PROPN'-nmod], ['d’Tour'-'PROPN'-nmod]])),
                       true(Ns == [])]) :-
    ajoutes_apres(son, 'Filippo', Mots, Ns).
% « X'S R » : avant X, un mot de nom propre contigu continue le nom, sans lien flat ; un nom commun non
test(sept3_avant_propre_contigu, [true(Ns == [])]) :-
    lex(L), ajoutes(L, 'John Dion\'s wife', [m('John', 'John', 'X', 0, root), m('Dion', 'Dion', 'PROPN', 4, 'nmod:poss'),
                                             m('\'s', '\'s', 'PART', 2, case), m(wife, wife, 'NOUN', 1, dep)], Ns).
test(sept3_avant_titre, [true(Ns == ['Noah\'s sons'])]) :-
    lex(L), ajoutes(L, 'Prophet Noah\'s sons', [m('Prophet', 'Prophet', 'PROPN', 4, 'nmod:poss'), m('Noah', 'Noah', 'PROPN', 1, flat),
                                               m('\'s', '\'s', 'PART', 1, case), m(sons, son, 'NOUN', 0, root)], Ns).
% « X'S R » : ce qui suit R ne prolonge pas X, sans lien flat avec X ; une particule après R non plus
test(sept3_apres_r, [forall(member(Suite-T, [[m('Shem', 'Shem', 'PROPN', 3, appos)]-'Noah\'s sons Shem',
                                             [m(of, of, 'ADP', 5, case), m('Syracuse', 'Syracuse', 'PROPN', 3, nmod)]-'Noah\'s sons of Syracuse'])),
                     true(Ns == ['Noah\'s sons'])]) :-
    genitif_de('\'s', 'Noah', sons, S0), append(S0, Suite, S), lex(L), ajoutes(L, T, S, Ns).
% la commande demande la jonction au lecteur : sans cette option, rien n'est joint, sans erreur
test(chemin_du_noyau_demande_la_jonction) :-
    oedipamaas:options_de_lecture(ctx{genre: inconnu, strict: false}, doc{genre: inconnu}, _, Os),
    assertion(memberchk(noms_relationnels(true), Os)).
% une suite sans la marque de sa construction est une erreur, pas un refus silencieux
test(marque_absente, [forall(member(Sens, [genitif, lien])), error(existence_error(marque_de_la_forme, _))]) :-
    b_setval(interpretation_texte, 'Noah sons'),
    interpretation:jetons_du_possesseur(Sens, [t(1, 1, 'Noah', 'Noah', 'PROPN', [], 2, compound, 0, 4),
                                               t(1, 2, sons, son, 'NOUN', [], 0, root, 5, 9)], _).

:- end_tests(rp_nom_complet).

% --- § 7 : le lexique -------------------------------------------------------------------------------------------------

:- begin_tests(rp_lexique_v3, [cleanup(sans_lexique)]).

% écrit et relu : les deux prédicats, triés ; vide : défini et non absent
test(ecrit_et_relu, [true(Js-Rs == ['MARY OF EGYPT']-['NOAH\'S SONS', 'SONS OF NOAH'])]) :-
    tmp_file(lexique_rp, D), make_directory(D), directory_file_path(D, 'noms_joints_index.pl', F),
    noms_joints:ecrire_noms_joints(F, ['MARY OF EGYPT'], ['NOAH\'S SONS', 'SONS OF NOAH']),
    sans_lexique, load_files(F, [redefine_module(true)]),
    findall(J, noms_joints_index:nom_joint(J), Js), findall(R, noms_joints_index:nom_relationnel(R), Rs).
test(vide_defini) :-
    tmp_file(lexique_rp_vide, D), make_directory(D), directory_file_path(D, 'noms_joints_index.pl', F),
    noms_joints:ecrire_noms_joints(F, []),
    sans_lexique, load_files(F, [redefine_module(true)]),
    assertion(predicate_property(noms_joints_index:nom_relationnel(_), defined)),
    assertion(\+ noms_joints_index:nom_relationnel(_)).
% un lexique de la base produit sans les noms relationnels est refusé au chargement
test(lexique_ancien_refuse, [error(existence_error(noms_relationnels, F))]) :-
    tmp_file(lexique_rp_ancien, D), make_directory(D), directory_file_path(D, 'noms_joints_index.pl', F),
    setup_call_cleanup(open(F, write, S), format(S, ":- module(noms_joints_index, [nom_joint/1]).~n:- dynamic nom_joint/1.~n", []), close(S)),
    sans_lexique, oedipamaas:charger_noms_joints(D).

:- end_tests(rp_lexique_v3).

% --- Sur la base compilée ---------------------------------------------------------------------------------------------

base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
charger_base_reelle :-
    base(B),
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)), retractall(iconclass:mot_cle(_, _, _)),
    retractall(iconclass:libelle(_, _, _)),
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    abolish_all_tables,
    retractall(ressources:wolf(_, _)),
    % les prédicats que les fixtures de la v3 déclarent sont retirés : charger_base/1 tient iconclass:n/1 présent pour une
    % base déjà chargée, et ne chargerait rien
    abolish(iconclass:n/1), abolish(iconclass:enfant/3),
    oedipamaas:charger_base(B),
    atom_concat(B, '/libelles_lus', Lus), load_files(Lus, []),
    atom_concat(B, '/ressources.qlf', Res), load_files(Res, []),
    true.

% attendu(N, En, Fr) (§ 7 ; v2 : la même liste dans les deux langues, sans alternant ni forme des mots clés)
attendu('82A(FILIPPO\'S SON)', ['FILIPPO\'S SON', 'SON OF FILIPPO'], ['FILIPPO\'S SON', 'FILS DE FILIPPE']).
attendu('98C(DION\'S WIFE)', ['DION\'S WIFE', 'WIFE OF DION'], ['DION\'S WIFE', 'FEMME DE DION']).
attendu('98C(HASDRUBAL\'S WIFE)', ['HASDRUBAL\'S WIFE', 'WIFE OF HASDRUBAL'], ['FEMME D\'HASDRUBAL', 'HASDRUBAL\'S WIFE']).
attendu('11I62(NOAH\'S SONS)', ['NOAH\'S SONS', 'SONS OF NOAH'], ['FILS DE NOE', 'NOAH\'S SONS']).
% § 7.1 : la racine d'Orion n'a pas de mot clé français de forme relationnelle (« Pasiphaé ») ; elle reçoit « filles d'Orion »
% de ses descendantes (v3 : fr ['ORION\'S DAUGHTERS', 'PASIPHAE']). De même Cécrops et Pandaréus
attendu('95B(ORION\'S DAUGHTERS)', ['DAUGHTERS OF ORION', 'ORION\'S DAUGHTERS', 'PASIPHAE'],
        ['FILLES D\'ORION', 'ORION\'S DAUGHTERS', 'PASIPHAE']).
attendu('11H(MARTYRS OF MAROC)', ['MAROC\'S MARTYRS', 'MARTYRS', 'MARTYRS OF MAROC'],
        ['MARTYRS', 'MARTYRS DU MAROC', 'MARTYRS OF MAROC']).
attendu('11H(PETER OF ALCANTARA)', K, K) :- K = ['PETER OF ALCANTARA', 'PIERRE D\'ALCANTARA'].

% attendu/3 est l'attendu d'une base lue par UDPipe 1. attendu_stanza/3 remplace les lignes qui dépendent de l'analyseur,
% pour une base lue par Stanza (D18 bis). Dérivation de 11H(MARTYRS OF MAROC) : la liste de main sur base_ref_3112t
% (requetes_index.pl, en et fr) est MARTYRS DU MAROC, MARTYRS OF MAROC. R-P (§ 1) : Kn « R OF X », X = MAROC ; les deux
% clés contiennent R, aucune n'est X, rien n'est retiré. § 7 : la forme fr « R DU X » (mot clé) est déjà dans la liste ;
% l'alternant anglais MAROC'S MARTYRS entre dans la seule liste anglaise.
attendu_stanza('11H(MARTYRS OF MAROC)', ['MAROC\'S MARTYRS', 'MARTYRS DU MAROC', 'MARTYRS OF MAROC'],
               ['MARTYRS DU MAROC', 'MARTYRS OF MAROC']).
attendu_selon(udpipe1, N, En, Fr) :- attendu(N, En, Fr).
attendu_selon(stanza, N, En, Fr) :-
    attendu(N, En0, Fr0),
    (   attendu_stanza(N, En1, Fr1) -> En = En1, Fr = Fr1 ; En = En0, Fr = Fr0 ).
% l'analyseur inscrit dans la base chargée (libelles_lus:analyseur_des_libelles/1) ; absent, répété ou inconnu : erreur,
% aucun repli
analyseur_de_la_base(Nom) :-
    (   current_predicate(libelles_lus:analyseur_des_libelles/1),
        findall(A, libelles_lus:analyseur_des_libelles(A), [A])
    ->  true
    ;   existence_error(analyseur_des_libelles, libelles_lus)
    ),
    (   nom_d_analyseur(A, Nom) -> true ; domain_error(analyseur_des_libelles, A) ).
nom_d_analyseur(A, udpipe1) :- A == udpipe1.
nom_d_analyseur(A, stanza) :- nonvar(A), A = stanza(V, Ms), atom(V), is_list(Ms), Ms \== [].
attendue(N, L, A) :-
    analyseur_de_la_base(Analyseur),
    once(attendu_selon(Analyseur, N, En, Fr)),
    (   L == en -> A = En ; A = Fr ).

% § 7 : le lexique de la base (construit sans les libellés analysés) contient exactement les formes que les définitions
% mettent dans les listes
notation_a_formes(N, Kn) :-
    distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)),
    definitions:nom_de_la_notation(N, [Kn]), definitions:relationnel(Kn, _, _),
    definitions:type_libelle(N, T), memberchk(T, [individu, recit]).
formes_des_definitions(Ks) :-
    findall(K, ( notation_a_formes(N, Kn), member(L, [en, fr]),
                 definitions:formes_de_la_personne(N, L, [Kn], Fs), member(K, Fs) ),
            Ks0),
    sort(Ks0, Ks).
% § 7.1 : les notations du même nom (individus et récits) ont les mêmes formes dans leurs listes ; Ecarts : les noms pour
% lesquels une liste d'une notation manque d'une forme partagée
formes_absentes_d_une_liste(Ecarts) :-
    findall(Kn-N-L-K, ( notation_a_formes(N, Kn), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _),
                        definitions:definition(N, L, def(_, Ex, _, _, _)), once(member(un_de([[nom(Ks)]]), Ex)),
                        definitions:formes_de_la_personne(N, L, [Kn], Fs), member(K, Fs), \+ memberchk(K, Ks) ),
            Ecarts).
lexique_de_la_base(Js, Rs) :-
    base(B), directory_file_path(B, 'noms_joints_index.pl', F), sans_lexique, load_files(F, [redefine_module(true)]),
    findall(J, noms_joints_index:nom_joint(J), Js), findall(R, noms_joints_index:nom_relationnel(R), Rs).
% I-P5 au niveau des listes : chaque liste d'une notation à nom relationnel contient un nom que le lecteur peut produire
% (un seul mot, un nom joint ou un nom relationnel)
listes_sans_nom_lisible(Js, Rs, Vides) :-
    findall(N-L, ( notation_a_formes(N, _), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _),
                   definitions:definition(N, L, def(_, Ex, _, _, _)), once(member(un_de([[nom(Ks)]]), Ex)),
                   \+ ( member(K, Ks), ( \+ sub_atom(K, _, _, _, ' ') -> true ; memberchk(K, Rs) -> true ; memberchk(K, Js) ) ) ),
            Vides).

% sans OEDIPAMAAS_BASE (la CI sans données) le groupe est sauté ; avec elle, rien n'est sauté : une ressource manquante échoue
base_donnee :-
    (   base(_) -> true
    ;   format(user_error, "test_rp_impl : groupe rp_base SAUTÉ : OEDIPAMAAS_BASE n'est pas définie~n", []), fail
    ).

% § 6 : toutes les variantes que la convention « variante entre parenthèses » retire de la base, à relire à chaque
% reconstruction (une variante qui nommerait l'individu lui-même serait retirée à tort)
variantes_retirees(Vs) :-
    findall(N-L-C-K,
            ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)),
              definitions:type_libelle(N, T), memberchk(T, [individu, recit]),
              definitions:nom_de_la_notation(N, [Kn]), definitions:relationnel(Kn, _, Tete),
              definitions:lemmes_de_r(Tete, Rs), member(L, [en, fr]),
              definitions:complement_du_possesseur(N, L, Rs, C),
              definitions:variante_du_complement(N, L, C, K) ),
            Vs0),
    sort(Vs0, Vs),
    forall(member(V, Vs), format(user_error, "variante retirée par convention : ~q~n", [V])).

:- begin_tests(rp_base, [condition(base_donnee), setup(charger_base_reelle)]).
% une variante de plus ou de moins après une reconstruction : à relire, le test échoue
test(variantes_retirees_par_convention, [true(Vs == ['82A(FILIPPO\'S SON)'-fr-'FILIPPE'-'PHILIPPE'])]) :-
    variantes_retirees(Vs).
test(liste, [forall(( attendu(N, _, _), member(L, [en, fr]) )), true(Ks == A)]) :-
    attendue(N, L, A),
    findall(K, ( definitions:definition(N, L, def(_, Ex, _, _, _)), member(un_de([[nom(K0)]]), Ex), msort(K0, K) ), [Ks|_]).
% I-P1, cles_propres suit (comme pour D2) : le possesseur n'est pas une clé propre
test(cles_propres, [true(Ks == ['FILIPPO\'S SON', 'FILS DE FILIPPE'])]) :- once(fidelite:cles_propres('82A(FILIPPO\'S SON)', fr, Ks)).   % v2 : sans FILS DE FILIPPE
% « la clé d'un individu » : JOHN et PETER sont des noms communs de WordNet mais ne comptent pas comme tels
test(john_cle_d_un_individu, [fail]) :- definitions:nom_commun('JOHN').
test(john_of_god, [fail]) :- definitions:relationnel('JOHN OF GOD', _, _).
test(son_nom_commun, [true]) :- definitions:nom_commun('SONS').
test(lexique_egal_aux_definitions, [true(Rs == Ks)]) :-
    lexique_de_la_base(_, Rs), formes_des_definitions(Ks), assertion(Ks \== []).
test(comptes_du_lexique, [true(NJ-NR == 108-60)]) :-
    lexique_de_la_base(Js, Rs), length(Js, NJ), length(Rs, NR).
test(formes_partagees_dans_chaque_liste, [true(Ecarts == [])]) :- formes_absentes_d_une_liste(Ecarts).
test(racine_recoit_des_descendantes, [forall(member(N-K, ['95B(ORION\'S DAUGHTERS)'-'FILLES D\'ORION',
                                                          '95B(CECROPS\' DAUGHTERS)'-'FILLES DE CECROPS',
                                                          '95B(PANDAREUS\' DAUGHTERS)'-'FILLES DE PANDAREUS']))]) :-
    once(( definitions:definition(N, fr, def(_, Ex, _, _, _)), member(un_de([[nom(Ks)]]), Ex) )),
    assertion(memberchk(K, Ks)).
test(i_p5_listes, [true(Vides == [])]) :- lexique_de_la_base(Js, Rs), listes_sans_nom_lisible(Js, Rs, Vides).
:- end_tests(rp_base).
