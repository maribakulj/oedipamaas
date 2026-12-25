/*  R-P (campagne B) : le possesseur d'un nom relationnel ne nomme pas l'individu. Tests d'implémentation, écrits d'après
    la spécification SPEC_RP.md (§ 1, § 3, § 4), sans base : les libellés (libelles_lus:partie/7), le libellé brut
    (iconclass:libelle/3), les mots clés (iconclass:mot_cle/3) et un petit WordNet (wordnet:s/6) sont écrits ici.

        cd tests/plunit && swipl -g run_tests -t halt test_rp_impl.pl

    Le dernier groupe (rp_base) demande la base compilée (OEDIPAMAAS_BASE) ; sans elle, il est sauté, avec un message.  */
:- encoding(utf8).
% (déclarées AVANT le chargement des modules : morphologie.pl indexe wordnet:s/6 à son chargement)
:- dynamic iconclass:mot_cle/3, iconclass:libelle/3, libelles_lus:partie/7.
:- dynamic wordnet:s/6, wordnet:lexfile/2, wordnet:hyp/2, wordnet:ins/2, wordnet:exc/3, wordnet:fr/3.
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/raisonnement', []).
:- use_module('../../oedipamaas/socle/sujets', []).
:- use_module('../../oedipamaas/socle/morphologie', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).

% le petit WordNet : des noms communs en minuscules (et « john », que WordNet connaît aussi comme nom commun)
nom_wn(son). nom_wn(wife). nom_wn(daughter). nom_wn(martyr). nom_wn(head). nom_wn(god). nom_wn(table). nom_wn(round).
nom_wn(travel). nom_wn(knight).

installer_lexique :-
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    forall(( nom_wn(W), nom_wn_numero(W, I) ), assertz(wordnet:s(I, 1, W, n, 1, 5))),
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
    retractall(iconclass:libelle(_, _, _)),
    forall(member(lab(L, T, Ms, Brut), Labs),
           ( phrase_de(T, Ph), assertz(libelles_lus:partie(N, L, 1, propre, T, Ms, Ph)), assertz(iconclass:libelle(N, L, Brut)) )),
    forall(member(kw(L, K), Kws), assertz(iconclass:mot_cle(N, L, K))).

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
test(filippo, [true(En-Fr == ['FILIPPO\'S SON']-['FILIPPO\'S SON'])]) :- listes('82A(FILIPPO\'S SON)', En, Fr).
test(dion, [true(En-Fr == ['DION\'S WIFE']-['DION\'S WIFE'])]) :- listes('98C(DION\'S WIFE)', En, Fr).
test(noah, [true(En-Fr == ['NOAH\'S SONS']-['NOAH\'S SONS'])]) :- listes('11I62(NOAH\'S SONS)', En, Fr).
test(orion_pasiphae_hors_rp, [true(En-Fr == ['ORION\'S DAUGHTERS', 'PASIPHAE']-['ORION\'S DAUGHTERS', 'PASIPHAE'])]) :-
    listes('95B(ORION\'S DAUGHTERS)', En, Fr).
test(variante_non_collee_au_complement_gardee, [true(En == ['ARETE', 'DION\'S WIFE'])]) :- listes('82A(DION\'S WIFE)', En, _).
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

% --- Sur la base compilée ---------------------------------------------------------------------------------------------

base(B) :- getenv('OEDIPAMAAS_BASE', B), B \== ''.
charger_base_reelle :-
    base(B),
    retractall(libelles_lus:partie(_, _, _, _, _, _, _)), retractall(iconclass:mot_cle(_, _, _)),
    retractall(iconclass:libelle(_, _, _)),
    forall(member(F, [s/6, lexfile/2, hyp/2, ins/2, exc/3, fr/3]), ( F = N/A, functor(H, N, A), retractall(wordnet:H) )),
    abolish_all_tables,
    use_module('../../oedipamaas/socle/oedipamaas', []),
    oedipamaas:charger_base(B),
    atom_concat(B, '/libelles_lus', Lus), load_files(Lus, []),
    atom_concat(B, '/ressources.qlf', Res), load_files(Res, []),
    use_module('../../oedipamaas/socle/fidelite', []).

attendu('82A(FILIPPO\'S SON)', ['FILIPPO\'S SON']).
attendu('98C(DION\'S WIFE)', ['DION\'S WIFE']).
attendu('98C(HASDRUBAL\'S WIFE)', ['HASDRUBAL\'S WIFE']).
attendu('11I62(NOAH\'S SONS)', ['NOAH\'S SONS']).
attendu('95B(ORION\'S DAUGHTERS)', ['ORION\'S DAUGHTERS', 'PASIPHAE']).
attendu('11H(MARTYRS OF MAROC)', ['MARTYRS', 'MARTYRS OF MAROC']).
attendu('11H(PETER OF ALCANTARA)', ['PETER OF ALCANTARA', 'PIERRE D\'ALCANTARA']).

% sans OEDIPAMAAS_BASE (la CI sans données) le groupe est sauté ; avec elle, rien n'est sauté : une ressource manquante échoue
base_donnee :-
    (   base(_) -> true
    ;   format(user_error, "test_rp_impl : groupe rp_base SAUTÉ : OEDIPAMAAS_BASE n'est pas définie~n", []), fail
    ).

:- begin_tests(rp_base, [condition(base_donnee), setup(charger_base_reelle)]).
test(liste, [forall(( attendu(N, A), member(L, [en, fr]) )), true(Ks == A)]) :-
    findall(K, ( definitions:definition(N, L, def(_, Ex, _, _, _)), member(un_de([[nom(K0)]]), Ex), msort(K0, K) ), [Ks|_]).
% I-P1, cles_propres suit (comme pour D2) : le possesseur n'est pas une clé propre
test(cles_propres, [true(Ks == ['FILIPPO\'S SON'])]) :- once(fidelite:cles_propres('82A(FILIPPO\'S SON)', fr, Ks)).
% « la clé d'un individu » : JOHN et PETER sont des noms communs de WordNet mais ne comptent pas comme tels
test(john_cle_d_un_individu, [fail]) :- definitions:nom_commun('JOHN').
test(john_of_god, [fail]) :- definitions:relationnel('JOHN OF GOD', _, _).
test(son_nom_commun, [true]) :- definitions:nom_commun('SONS').
:- end_tests(rp_base).
