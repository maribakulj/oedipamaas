/*  R-J (D1c) : les noms joints par une particule.

    SPÉCIFICATION (fait foi) : SPEC_D1C.md, v1, lot 1 bis de la campagne B (22/12). Les valeurs attendues viennent de ce
    texte (§§ 1 à 4) et jamais de la sortie du moteur. La clé est, comme l'écrit la spécification, celle de
    noms_propres:normaliser_nom/2.

    ---------------------------------------------------------------------------------------------------------------------
    INTERFACE (la consultation a été supposée avant de lire l'implémentation et s'est trouvée exacte ; la construction a
    été adaptée ensuite, commit dca8c9b). Seuls les adaptateurs de la section « ADAPTATEURS » dépendent de l'interface ;
    aucun attendu n'a été changé.

      Consultation par le lecteur : module noms_joints_index, prédicat nom_joint(?Cle), Cle un atome normalisé
      (normaliser_nom/2). Un test fournit un lexique en remplaçant les clauses de nom_joint/1 ; « lexique absent » =
      le prédicat n'existe pas.
      Construction : noms_joints:cles_des_noms_joints/1 puis noms_joints:ecrire_noms_joints/2, depuis les faits
      iconclass chargés (WordNet chargé et morphologie indexée). « Aucun nom à particule » y est signalé par
      existence_error(noms_joints, iconclass) : l'adaptateur le traduit en liste vide (choix non fixé par la spec).
      La construction demande donc OEDIPAMAAS_BASE (wordnet.qlf) : sans elle, les deux groupes d1c_lexique_* sont sautés,
      avec un message.

    ANALYSES. La plupart des groupes fabriquent leur analyse CoNLL-U à la main (termes mot/9) : la règle est testée sur
    une structure choisie, sans dépendre de l'analyseur. Le groupe d1c_udpipe relit les exemples du § 4 avec UDPipe
    (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES ; LANG en UTF-8) ; sans eux il est sauté, avec un message.

    CONSTRUCTION SUR LA BASE RÉELLE (groupe d1c_lexique_base) : OEDIPAMAAS_BASE (iconclass.qlf) ; sinon sauté, avec un
    message.

    GÉNÉRATEUR : 200 cas, graine fixée 20261222 ; graine variable : OEDIPAMAAS_GRAINE_D1C=<entier> (200 cas de plus,
    à partir d'elle). Un échec écrit la graine et le cas sur la sortie d'erreur.

    Lancement (depuis tests/plunit) : swipl -g run_tests -t halt test_d1c_noms_joints_spec.pl  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/noms_propres').
:- use_module('../../oedipamaas/socle/noms_joints', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- encoding(utf8).
:- set_prolog_flag(encoding, utf8).

% ===================================================================================================================
% ADAPTATEURS (seule partie à changer si l'interface de l'implémentation diffère)
% ===================================================================================================================

% avec_lexique(+Cles, :But) : But est exécuté avec exactement les clés Cles (atomes ou chaînes, normalisées ici)
:- meta_predicate avec_lexique(+, 0).
avec_lexique(Cles, But) :-
    maplist(normaliser_nom, Cles, Ks0), sort(Ks0, Ks),
    setup_call_cleanup(
        poser_lexique(Ks),
        once(But),
        retirer_lexique).

poser_lexique(Ks) :-
    retirer_lexique,
    dynamic(noms_joints_index:nom_joint/1),
    forall(member(K, Ks), assertz(noms_joints_index:nom_joint(K))).

retirer_lexique :-
    (   current_predicate(noms_joints_index:nom_joint/1) -> retractall(noms_joints_index:nom_joint(_)) ; true ).

% sans_lexique(:But) : le lexique est absent (le prédicat n'existe pas)
:- meta_predicate sans_lexique(0).
sans_lexique(But) :-
    (   current_predicate(noms_joints_index:nom_joint/1) -> abolish(noms_joints_index:nom_joint/1) ; true ),
    call(But).

% construire_fichier(+Chemin) : écrit le lexique construit depuis les faits du module iconclass chargés
construire_fichier(Chemin) :-
    catch(( noms_joints:cles_des_noms_joints(Cles), noms_joints:ecrire_noms_joints(Chemin, Cles) ),
          error(existence_error(noms_joints, iconclass), _),
          setup_call_cleanup(open(Chemin, write, S, [encoding(utf8)]), true, close(S))).

% WordNet et la morphologie, demandés par la construction (une fois par processus)
:- dynamic wordnet_pret/0.
preparer_wordnet :- wordnet_pret, !.
preparer_wordnet :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'wordnet.qlf', F),
    load_files(F, [redefine_module(true)]),
    use_module('../../oedipamaas/socle/morphologie', []),        % après WordNet, comme le programme de construction
    morphologie:indexer, assertz(wordnet_pret).

% ===================================================================================================================
% Fabrication d'une analyse et lecture
% ===================================================================================================================

/*  Un jeton : j(Forme, Lemme, Categorie, Tete, Relation) ; colle(...) : collé au précédent (élision « d' » suivie du
    nom : on écrit j sur le nom avec colle/1) ; contraction(Forme, [j...]) : « du » -> « de » + « le », mêmes positions.
*/
analyse(Jetons, Texte, [phrase(Mots)]) :-
    fabriquer(Jetons, 1, 0, "", Texte, Mots).

fabriquer([], _, _, T, T, []).
fabriquer([X|Xs], I, D0, T0, T, Mots) :-
    (   X = colle(Y) -> Sep = "" ; Sep = " ", Y = X ),
    (   T0 == "" -> S1 = "" ; S1 = Sep ),
    string_concat(T0, S1, T1), string_length(T1, D),
    (   Y = contraction(FormeSurface, Parties)
    ->  string_concat(T1, FormeSurface, T2), string_length(T2, F),
        foldl({D, F}/[j(Fo, Le, C, H, R), M, K0-L, K-L1]>>
                  ( M = mot(K0, Fo, Le, C, [], H, R, D, F), K is K0 + 1, L = L1 ),
              Parties, Ms1, I-_, I2-_),
        append(Ms1, Reste, Mots),
        fabriquer(Xs, I2, D0, T2, T, Reste)
    ;   Y = j(Fo, Le, C, H, R),
        string_concat(T1, Fo, T2), string_length(T2, F),
        Mots = [mot(I, Fo, Le, C, [], H, R, D, F)|Reste],
        I1 is I + 1,
        fabriquer(Xs, I1, D0, T2, T, Reste)
    ).

% lire(+Langue, +Texte, +Phrases, -Faits) : la lecture, sans option
lire(L, T, Ph, Fs) :- interpretation:interpreter(T, L, description, Ph, Fs).

lire_jetons(L, Jetons, Texte, Faits) :- analyse(Jetons, Texte, Ph), lire(L, Texte, Ph, Faits).

lire_avec(L, Jetons, Cles, Faits) :- avec_lexique(Cles, lire_jetons(L, Jetons, _, Faits)).

% les noms lus, normalisés, triés
noms(Faits, Ks) :- findall(K, ( member(nom(_, _, N, _), Faits), normaliser_nom(N, K) ), L), msort(L, Ks).
noms_ecrits(Faits, Ns) :- findall(N, member(nom(_, _, N, _), Faits), L), msort(L, Ns).

a_relation(Faits, R) :- member(relation(_, _, R, _, _), Faits), !.

% le bloc « A C B » : A tête, B nmod de A, C le mot de cas de B
%   nom_de(FormeA, FormeC, LemmeC, FormeB) -> [A, C, B, fin]
nom_de(A, C, LC, B, [j(A, A, 'PROPN', 0, root), j(C, LC, 'ADP', 3, case), j(B, B, 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)]).
% élision : « A d'B » (d' collé à B)
nom_d(A, C, LC, B, [j(A, A, 'PROPN', 0, root), j(C, LC, 'ADP', 3, case), colle(j(B, B, 'PROPN', 1, nmod)), j(".", ".", 'PUNCT', 1, punct)]).

% « Joseph of Arimathaea holds the Grail. » : la phrase du § 4, analyse écrite à la main
joseph_en(B, [ j("Joseph", "Joseph", 'PROPN', 4, nsubj), j("of", "of", 'ADP', 3, case), j(B, B, 'PROPN', 1, nmod),
               j("holds", "hold", 'VERB', 0, root), j("the", "the", 'DET', 6, det), j("Grail", "grail", 'NOUN', 4, obj),
               j(".", ".", 'PUNCT', 4, punct) ]).
joseph_fr([ j("Joseph", "Joseph", 'PROPN', 4, nsubj), j("d'", "de", 'ADP', 3, case),
            colle(j("Arimathie", "Arimathie", 'PROPN', 1, nmod)), j("tient", "tenir", 'VERB', 0, root),
            j("le", "le", 'DET', 6, det), j("Graal", "Graal", 'PROPN', 4, obj), j(".", ".", 'PUNCT', 4, punct) ]).

% « Saint Catherine of Siena. » : le titre est joint par les règles d'avant
catherine([ j("Saint", "Saint", 'PROPN', 0, root), j("Catherine", "Catherine", 'PROPN', 1, flat),
            j("of", "of", 'ADP', 4, case), j("Siena", "Siena", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 1, punct) ]).

% ===================================================================================================================
% § 4 : les exemples de la spécification (analyses à la main)
% ===================================================================================================================

:- begin_tests(d1c_exemples, [cleanup(retirer_lexique)]).

test(joseph_of_arimathaea_un_seul_nom) :-
    joseph_en("Arimathaea", J), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F),
    noms(F, Ks), assertion(Ks == ['JOSEPH OF ARIMATHAEA']),
    assertion(\+ memberchk('JOSEPH', Ks)).

test(joseph_of_arimathaea_nom_ecrit_et_passage) :-
    joseph_en("Arimathaea", J), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F),
    noms_ecrits(F, Ns), assertion(Ns == ['Joseph of Arimathaea']),
    member(nom(_, E, _, P), F), !,
    assertion(memberchk(passage(P, 0, 20), F)),
    assertion(\+ a_relation(F, of)),
    findall(X, member(entite(X, nom_propre, _), F), Es), assertion(Es == [E]).

test(joseph_d_arimathie_fr) :-
    joseph_fr(J), lire_avec(fr, J, ["JOSEPH D'ARIMATHIE"], F),
    noms(F, Ks), assertion(Ks == ['GRAAL', 'JOSEPH D\'ARIMATHIE']),
    noms_ecrits(F, Ns), assertion(memberchk('Joseph d\'Arimathie', Ns)),
    assertion(\+ a_relation(F, de)).

test(saint_catherine_inchangee_sans_lexique_utile) :-
    catherine(J), lire_avec(en, J, [], F0), lire_avec(en, J, ["CATHERINE OF SIENA", "SAINT CATHERINE OF SIENA"], F1),
    assertion(F0 == F1),
    noms(F0, Ks), assertion(Ks == ['CATHERINE OF SIENA']).

test(graphie_absente_du_lexique_inchangee) :-
    joseph_en("Arimathea", J), lire_avec(en, J, [], F0), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F1),
    assertion(F0 == F1),
    noms(F1, Ks), assertion(Ks == ['ARIMATHEA', 'JOSEPH']), assertion(a_relation(F1, of)).

test(adoration_of_the_magi_inchangee) :-
    J = [j("The", "the", 'DET', 2, det), j("Adoration", "Adoration", 'PROPN', 0, root), j("of", "of", 'ADP', 5, case),
         j("the", "the", 'DET', 5, det), j("Magi", "Magi", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 2, punct)],
    lire_avec(en, J, [], F0), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA", "MARY OF EGYPT"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['ADORATION', 'MAGI']).

test(adoration_of_the_magi_suit_le_lexique) :-      % limite : « si et seulement si » ; un lexique qui l'atteste joint
    J = [j("The", "the", 'DET', 2, det), j("Adoration", "Adoration", 'PROPN', 0, root), j("of", "of", 'ADP', 5, case),
         j("the", "the", 'DET', 5, det), j("Magi", "Magi", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 2, punct)],
    lire_avec(en, J, ["ADORATION OF THE MAGI"], F), noms(F, Ks), assertion(Ks == ['ADORATION OF THE MAGI']).

test(crucifixion_de_rubens_nom_commun) :-           % « tête » nom commun : R-J ne s'applique pas, même avec la clé
    J = [j("Crucifixion", "crucifixion", 'NOUN', 0, root), j("de", "de", 'ADP', 3, case),
         j("Rubens", "Rubens", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, [], F0), lire_avec(fr, J, ["CRUCIFIXION DE RUBENS"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['RUBENS']).

test(crucifixion_de_rubens_tete_propn_absente) :-
    nom_de("Crucifixion", "de", "de", "Rubens", J), lire_avec(fr, J, ["JOSEPH D'ARIMATHIE"], F),
    noms(F, Ks), assertion(Ks == ['CRUCIFIXION', 'RUBENS']).

test(sacrifice_d_isaac_inchange) :-
    nom_d("Sacrifice", "d'", "de", "Isaac", J), lire_avec(fr, J, [], F0), lire_avec(fr, J, ["JEANNE D'ARC"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['ISAAC', 'SACRIFICE']).

test(paris_of_troy_dans_le_lexique) :-
    nom_de("Paris", "of", "of", "Troy", J), lire_avec(en, J, ["PARIS OF TROY"], F),
    noms(F, Ks), assertion(Ks == ['PARIS OF TROY']).
test(paris_of_troy_hors_lexique) :-
    nom_de("Paris", "of", "of", "Troy", J), lire_avec(en, J, ["PARIS OF TROIA"], F),
    noms(F, Ks), assertion(Ks == ['PARIS', 'TROY']).

test(mary_of_burgundy_inchangee) :-
    nom_de("Mary", "of", "of", "Burgundy", J),
    lire_avec(en, J, [], F0), lire_avec(en, J, ["MARY OF EGYPT", "MARY", "BURGUNDY"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['BURGUNDY', 'MARY']).

:- end_tests(d1c_exemples).

% ===================================================================================================================
% § 4 avec UDPipe
% ===================================================================================================================

udpipe_la :- getenv('OEDIPAMAAS_UDPIPE', B), exists_file(B), getenv('OEDIPAMAAS_MODELES', _).
% le message de saut est écrit au chargement (plunit retient la sortie des conditions)
:- (   udpipe_la -> true
   ;   format(user_error, "d1c_udpipe saute : OEDIPAMAAS_UDPIPE / OEDIPAMAAS_MODELES absents~n", []) ).

phrase_lue(L, Texte, Faits) :-
    use_module('../../oedipamaas/socle/udpipe', []),
    udpipe:analyser(Texte, L, Ph), lire(L, Texte, Ph, Faits).

lue_avec(L, T, Cles, F) :- avec_lexique(Cles, phrase_lue(L, T, F)).

:- begin_tests(d1c_udpipe, [condition(udpipe_la), cleanup(retirer_lexique)]).

test(joseph_of_arimathaea) :-
    lue_avec(en, "Joseph of Arimathaea holds the Grail.", ["JOSEPH OF ARIMATHAEA"], F),
    noms(F, Ks), assertion(memberchk('JOSEPH OF ARIMATHAEA', Ks)), assertion(\+ memberchk('JOSEPH', Ks)).
test(joseph_d_arimathie) :-
    lue_avec(fr, "Joseph d'Arimathie tient le Graal.", ["JOSEPH D'ARIMATHIE"], F),
    noms(F, Ks), assertion(memberchk('JOSEPH D\'ARIMATHIE', Ks)), assertion(\+ memberchk('JOSEPH', Ks)).
test(saint_catherine_of_siena) :-
    lue_avec(en, "Saint Catherine of Siena.", [], F0), lue_avec(en, "Saint Catherine of Siena.", ["CATHERINE OF SIENA"], F1),
    assertion(F0 == F1), noms(F0, Ks), assertion(Ks == ['CATHERINE OF SIENA']).
test(arimathea_graphie_absente) :-
    T = "Joseph of Arimathea holds the Grail.",
    lue_avec(en, T, [], F0), lue_avec(en, T, ["JOSEPH OF ARIMATHAEA"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(memberchk('JOSEPH', Ks)), assertion(memberchk('ARIMATHEA', Ks)).
test(adoration_of_the_magi) :-
    T = "The Adoration of the Magi.", lue_avec(en, T, [], F0), lue_avec(en, T, ["JOSEPH OF ARIMATHAEA"], F1),
    assertion(F0 == F1).
test(crucifixion_de_rubens) :-
    T = "Crucifixion de Rubens.", lue_avec(fr, T, [], F0), lue_avec(fr, T, ["JOSEPH D'ARIMATHIE"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['RUBENS']).
test(sacrifice_d_isaac) :-
    T = "Sacrifice d'Isaac.", lue_avec(fr, T, [], F0), lue_avec(fr, T, ["JOSEPH D'ARIMATHIE"], F1),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['ISAAC']).
test(paris_of_troy_joint) :-
    lue_avec(en, "Paris of Troy holds an apple.", ["PARIS OF TROY"], F), noms(F, Ks), assertion(Ks == ['PARIS OF TROY']).
test(paris_of_troy_non_joint) :-
    lue_avec(en, "Paris of Troy holds an apple.", [], F), noms(F, Ks), assertion(Ks == ['PARIS', 'TROY']).
test(mary_of_burgundy) :-
    T = "Mary of Burgundy rides a horse.", lue_avec(en, T, ["MARY OF EGYPT"], F),
    noms(F, Ks), assertion(Ks == ['BURGUNDY', 'MARY']).
test(deux_langues_un_seul_lexique) :-             % § 2 : commun aux deux langues
    Cles = ["JOSEPH OF ARIMATHAEA", "JOSEPH D'ARIMATHIE"],
    lue_avec(en, "We see Joseph of Arimathaea.", Cles, Fe), lue_avec(fr, "On voit Joseph d'Arimathie.", Cles, Ff),
    noms(Fe, Ke), noms(Ff, Kf),
    assertion(Ke == ['JOSEPH OF ARIMATHAEA']), assertion(Kf == ['JOSEPH D\'ARIMATHIE']).
test(article_apres_la_particule) :-
    lue_avec(en, "John of the Cross holds a book.", ["JOHN OF THE CROSS"], F),
    noms(F, Ks), assertion(Ks == ['JOHN OF THE CROSS']).

:- end_tests(d1c_udpipe).

% ===================================================================================================================
% § 1 : les conditions de la règle
% ===================================================================================================================

particule_du_1(P) :- member(P, ["of", "de", "von", "van", "da", "di"]).

article_apres("of", "the", "the"). article_apres("de", "la", "le"). article_apres("de", "les", "le").
article_apres("von", "der", "der"). article_apres("van", "den", "den").

avec_article(P, A, LA, [j("Alix", "Alix", 'PROPN', 0, root), j(P, P, 'ADP', 4, case), j(A, LA, 'DET', 4, det),
                        j("Croix", "Croix", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)]).

% les noms de plusieurs mots : P = « Marie Madeleine », T = « Pazzi » ; puis T = « Sacred Heart »
marie_pazzi([j("Marie", "Marie", 'PROPN', 0, root), j("Madeleine", "Madeleine", 'PROPN', 1, flat),
             j("de", "de", 'ADP', 4, case), j("Pazzi", "Pazzi", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)]).
francis_coeur([j("Francis", "Francis", 'PROPN', 0, root), j("of", "of", 'ADP', 4, case), j("the", "the", 'DET', 4, det),
               j("Sacred", "Sacred", 'PROPN', 1, nmod), j("Heart", "Heart", 'PROPN', 4, flat), j(".", ".", 'PUNCT', 1, punct)]).

:- begin_tests(d1c_regle, [cleanup(retirer_lexique)]).

test(particules_detachees, [forall(particule_du_1(P))]) :-
    nom_de("Alix", P, P, "Brun", J), format(string(K), "ALIX ~w BRUN", [P]),
    lire_avec(fr, J, [K], F), noms(F, Ks), normaliser_nom(K, Kn), assertion(Ks == [Kn]).

test(particules_elidees, [forall(member(C-LC, ["d'"-"d'", "d’"-"d’", "d'"-"de", "d’"-"de"]))]) :-
    nom_d("Alix", C, LC, "Orso", J), format(string(K), "ALIX ~wORSO", [C]),
    lire_avec(fr, J, [K], F), noms(F, Ks), normaliser_nom(K, Kn), assertion(Ks == [Kn]).

test(contraction_du_graphie_de_surface) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root),
         contraction("du", [j("de", "de", 'ADP', 4, case), j("le", "le", 'DET', 4, det)]),
         j("Mont", "Mont", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DU MONT"], F), noms(F, Ks), assertion(Ks == ['ALIX DU MONT']).

test(contraction_du_pas_la_forme_decomposee) :-    % la clé est la graphie de surface : « de le » n'est pas écrit
    J = [j("Alix", "Alix", 'PROPN', 0, root),
         contraction("du", [j("de", "de", 'ADP', 4, case), j("le", "le", 'DET', 4, det)]),
         j("Mont", "Mont", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DE LE MONT", "ALIX DE MONT"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'MONT']).

test(contraction_des) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root),
         contraction("des", [j("de", "de", 'ADP', 4, case), j("les", "le", 'DET', 4, det)]),
         j("Ursins", "Ursins", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DES URSINS"], F), noms(F, Ks), assertion(Ks == ['ALIX DES URSINS']).

test(article_apres_la_particule, [forall(article_apres(P, A, LA))]) :-
    avec_article(P, A, LA, J), format(string(K), "ALIX ~w ~w CROIX", [P, A]),
    lire_avec(fr, J, [K], F), noms(F, Ks), normaliser_nom(K, Kn), assertion(Ks == [Kn]).

test(article_manquant_dans_la_cle) :-              % négatif : la clé doit porter l'article du texte
    avec_article("de", "la", "le", J), lire_avec(fr, J, ["ALIX DE CROIX"], F),
    noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

test(article_en_trop_dans_la_cle) :-
    nom_de("Alix", "de", "de", "Croix", J), lire_avec(fr, J, ["ALIX DE LA CROIX"], F),
    noms(F, Ks), assertion(Ks == ['ALIX', 'CROIX']).

test(article_elide) :-                             % « de l'Incarnation »
    J = [j("Marie", "Marie", 'PROPN', 0, root), j("de", "de", 'ADP', 4, case), j("l'", "le", 'DET', 4, det),
         colle(j("Incarnation", "Incarnation", 'PROPN', 1, nmod)), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["MARIE DE L'INCARNATION"], F), noms(F, Ks), assertion(Ks == ['MARIE DE L\'INCARNATION']),
    noms_ecrits(F, Ns), assertion(Ns == ['Marie de l\'Incarnation']).

test(particule_hors_ensemble, [forall(member(P, ["with", "in", "à", "en", "for", "sur", "at"]))]) :-
    nom_de("Alix", P, P, "Brun", J), format(string(K), "ALIX ~w BRUN", [P]),
    lire_avec(fr, J, [K], F1), lire_avec(fr, J, [], F0),
    assertion(F0 == F1), noms(F1, Ks), assertion(Ks == ['ALIX', 'BRUN']).

test(relation_autre_que_nmod, [forall(member(Rel, [obl, conj, obj, nsubj, dep, parataxis]))]) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, Rel),
         j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DE BRUN"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'BRUN']).

test(sans_mot_de_cas) :-                           % nmod sans particule : rien à joindre
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("Brun", "Brun", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX BRUN"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'BRUN']).

test(tete_nom_commun) :-
    J = [j("Portrait", "portrait", 'NOUN', 0, root), j("de", "de", 'ADP', 3, case), j("Brun", "Brun", 'PROPN', 1, nmod),
         j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["PORTRAIT DE BRUN"], F), noms(F, Ks), assertion(Ks == ['BRUN']).

test(dependant_nom_commun_en_capitale) :-           % T n'est pas un nom propre (et aucun titre) : R-J ne joint pas
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("de", "de", 'ADP', 4, case), j("la", "le", 'DET', 4, det),
         j("Visitation", "visitation", 'NOUN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["ALIX DE LA VISITATION"], F), noms(F, Ks), assertion(Ks == ['ALIX']).

test(pas_d_un_seul_tenant_adjectif) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root), j("of", "of", 'ADP', 4, case), j("old", "old", 'ADJ', 4, amod),
         j("Troy", "Troy", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(en, J, ["ALIX OF TROY", "ALIX OF OLD TROY"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'TROY']).

test(pas_d_un_seul_tenant_virgule) :-
    J = [j("Alix", "Alix", 'PROPN', 0, root), j(",", ",", 'PUNCT', 4, punct), j("of", "of", 'ADP', 4, case),
         j("Troy", "Troy", 'PROPN', 1, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(en, J, ["ALIX OF TROY", "ALIX, OF TROY"], F), noms(F, Ks), assertion(Ks == ['ALIX', 'TROY']).

test(tete_de_plusieurs_mots) :-
    marie_pazzi(J), lire_avec(fr, J, ["MARIE MADELEINE DE PAZZI"], F),
    noms(F, Ks), assertion(Ks == ['MARIE MADELEINE DE PAZZI']).
test(tete_de_plusieurs_mots_cle_partielle) :-
    marie_pazzi(J), lire_avec(fr, J, ["MARIE DE PAZZI", "MADELEINE DE PAZZI"], F),
    noms(F, Ks), assertion(Ks == ['MARIE MADELEINE', 'PAZZI']).
test(dependant_de_plusieurs_mots) :-
    francis_coeur(J), lire_avec(en, J, ["FRANCIS OF THE SACRED HEART"], F),
    noms(F, Ks), assertion(Ks == ['FRANCIS OF THE SACRED HEART']).
test(dependant_de_plusieurs_mots_cle_partielle) :-
    francis_coeur(J), lire_avec(en, J, ["FRANCIS OF THE SACRED", "FRANCIS OF THE HEART"], F),
    noms(F, Ks), assertion(Ks == ['FRANCIS', 'SACRED HEART']).

test(dependant_d_un_membre_qui_n_est_pas_la_tete) :-   % P est la racine de grappe : le nom de P est « Marie Madeleine »
    J = [j("Marie", "Marie", 'PROPN', 0, root), j("Madeleine", "Madeleine", 'PROPN', 1, flat),
         j("de", "de", 'ADP', 4, case), j("Pazzi", "Pazzi", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(fr, J, ["MADELEINE DE PAZZI"], F), noms(F, Ks), assertion(Ks == ['MARIE MADELEINE', 'PAZZI']).

test(cle_incluse_ou_incluante, [forall(member(K, ["OF TROY", "ALIX OF", "ALIX OF TROY THE ELDER", "SAINT ALIX OF TROY",
                                                  "ALIXOF TROY", "ALIX OF TROYE"]))]) :-
    nom_de("Alix", "of", "of", "Troy", J), lire_avec(en, J, [K], F), noms(F, Ks), assertion(Ks == ['ALIX', 'TROY']).

test(cle_normalisee_accents_et_casse) :-           % clé v1 : capitales sans accents
    nom_de("Jérôme", "de", "de", "Égine", J), lire_avec(fr, J, ["JEROME DE EGINE"], F),
    noms(F, Ks), assertion(Ks == ['JEROME DE EGINE']),
    noms_ecrits(F, Ns), assertion(Ns == ['Jérôme de Égine']).

test(particule_en_capitale) :-
    nom_de("Mary", "Of", "of", "Egypt", J), lire_avec(en, J, ["MARY OF EGYPT"], F),
    noms(F, Ks), assertion(Ks == ['MARY OF EGYPT']).

test(deux_occurrences_et_une_hors_lexique) :-
    J = [j("Mary", "Mary", 'PROPN', 0, root), j("of", "of", 'ADP', 3, case), j("Egypt", "Egypt", 'PROPN', 1, nmod),
         j("and", "and", 'CCONJ', 5, cc), j("Joseph", "Joseph", 'PROPN', 1, conj), j("of", "of", 'ADP', 7, case),
         j("Nazareth", "Nazareth", 'PROPN', 5, nmod), j("and", "and", 'CCONJ', 9, cc),
         j("Mary", "Mary", 'PROPN', 1, conj), j("of", "of", 'ADP', 11, case), j("Burgundy", "Burgundy", 'PROPN', 9, nmod),
         j(".", ".", 'PUNCT', 1, punct)],
    lire_avec(en, J, ["MARY OF EGYPT", "JOSEPH OF NAZARETH"], F),
    noms(F, Ks), assertion(Ks == ['BURGUNDY', 'JOSEPH OF NAZARETH', 'MARY', 'MARY OF EGYPT']).

test(title_attache_joint_meme_hors_lexique) :-      % le titre suffit, comme avant
    J = [j("sainte", "saint", 'ADJ', 2, amod), j("Catherine", "Catherine", 'PROPN', 0, root),
         j("de", "de", 'ADP', 4, case), j("Sienne", "Sienne", 'PROPN', 2, nmod), j(".", ".", 'PUNCT', 2, punct)],
    lire_avec(fr, J, [], F), noms(F, Ks), assertion(Ks == ['CATHERINE DE SIENNE']).

test(titre_ailleurs_ne_joint_pas) :-                % un titre qui n'est ni dépendant ni tête du nom ne compte pas
    J = [j("Saint", "Saint", 'PROPN', 3, nsubj), j("Pierre", "Pierre", 'PROPN', 1, flat),
         j("blesses", "bless", 'VERB', 0, root), j("Alix", "Alix", 'PROPN', 3, obj), j("of", "of", 'ADP', 6, case),
         j("Troy", "Troy", 'PROPN', 4, nmod), j(".", ".", 'PUNCT', 3, punct)],
    lire_avec(en, J, [], F), noms(F, Ks), assertion(Ks == ['ALIX', 'PIERRE', 'TROY']).

test(chemin_du_noyau_avec_options) :-               % la même règle sous interpreter/7 (la commande)
    joseph_en("Arimathaea", J), analyse(J, T, Ph),
    avec_lexique(["JOSEPH OF ARIMATHAEA"],
                 interpretation:interpreter(T, en, description, 0, Ph, F, [ancrage(par_construction)])),
    noms(F, Ks), assertion(Ks == ['JOSEPH OF ARIMATHAEA']).

:- end_tests(d1c_regle).

% ===================================================================================================================
% I-J1 : rien ne change sans forme jointe du lexique
% ===================================================================================================================

% un lexique volumineux et sans rapport avec les textes du groupe
lexique_etranger(Ks) :-
    findall(K, ( member(A, ["BRUN", "ORSO", "LUCIE", "PIERRE", "JEAN"]), member(P, ["DE", "OF", "VON", "D'"]),
                 member(B, ["TROY", "SIENA", "PAZZI", "AVILA"]),
                 ( P == "D'" -> format(string(K), "~w D'~w", [A, B]) ; format(string(K), "~w ~w ~w", [A, P, B]) ) ), Ks).

phrase_i_j1(en, J) :- joseph_en("Arimathaea", J).
phrase_i_j1(fr, J) :- joseph_fr(J).
phrase_i_j1(en, J) :- catherine(J).
phrase_i_j1(fr, J) :- marie_pazzi(J).
phrase_i_j1(en, J) :- francis_coeur(J).
phrase_i_j1(en, J) :- nom_de("Mary", "of", "of", "Burgundy", J).
phrase_i_j1(fr, J) :- nom_d("Sacrifice", "d'", "de", "Isaac", J).

:- begin_tests(d1c_i_j1, [cleanup(retirer_lexique)]).

test(lexique_etranger_ne_change_rien, [forall(phrase_i_j1(L, J))]) :-
    lexique_etranger(Ks), lire_avec(L, J, [], F0), lire_avec(L, J, Ks, F1), assertion(F0 == F1).

test(retirer_la_cle_rend_la_lecture_d_avant) :-
    joseph_en("Arimathaea", J), lire_avec(en, J, [], F0),
    lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F1), lire_avec(en, J, ["JOSEPH OF NAZARETH"], F2),
    assertion(F1 \== F0), assertion(F2 == F0).

test(remplacer_la_particule, [forall(member(P, ["in", "de", "von", "with"]))]) :-
    nom_de("Joseph", P, P, "Arimathaea", J),
    lire_avec(en, J, [], F0), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F1), assertion(F0 == F1).

test(changer_la_graphie, [forall(member(B, ["Arimathea", "Arimathaeus", "Arimatea"]))]) :-
    nom_de("Joseph", "of", "of", B, J),
    lire_avec(en, J, [], F0), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F1), assertion(F0 == F1).

test(forme_presente_mais_structure_absente) :-     % la suite de mots est là, mais T dépend d'un autre : pas de R-J
    J = [j("Alix", "Alix", 'PROPN', 4, nsubj), j("of", "of", 'ADP', 3, case), j("Troy", "Troy", 'PROPN', 4, nmod),
         j("Town", "Town", 'PROPN', 0, root), j(".", ".", 'PUNCT', 4, punct)],
    lire_avec(en, J, [], F0), lire_avec(en, J, ["ALIX OF TROY"], F1), assertion(F0 == F1).

:- end_tests(d1c_i_j1).

% ===================================================================================================================
% I-J2 : la seule différence est la fusion de deux faits nom (et la relation de/of entre eux)
% ===================================================================================================================

qualification(F) :- F =.. [N, _, _], memberchk(N, [enonciateur, modalite, polarite, portee]).

% fusion_seule(+Avant, +Apres) : vrai si Apres diffère d'Avant d'exactement une fusion de deux noms
fusion_seule(Fa, Fb) :-
    findall(n(E, N, P), member(nom(_, E, N, P), Fa), Na),
    findall(n(E, N, P), member(nom(_, E, N, P), Fb), Nb),
    subtract(Nb, Na, [n(EJ, NJ, PJ)]),
    subtract(Na, Nb, Perdus), Perdus = [_, _],
    select(n(EJ, _, PP), Perdus, [n(ET, _, PT)]),
    % le passage couvre P..T
    memberchk(passage(PP, DP, _), Fa), memberchk(passage(PT, _, FT), Fa),
    memberchk(passage(PJ, DP, FT), Fb),
    % le nom joint est la suite de surface
    memberchk(texte(Texte), Fa), L is FT - DP, sub_string(Texte, DP, L, _, S), atom_string(NJ, S),
    % les entités : celle de T disparaît, les autres restent (mêmes têtes)
    findall(E-T, member(entite(E, T, _), Fa), Ea0), selectchk(ET-_, Ea0, Ea1),
    findall(E-T, member(entite(E, T, _), Fb), Eb0), msort(Ea1, Es), msort(Eb0, Es),
    % les autres faits : ceux d'avant, T remplacé par P, sans la relation entre P et T
    reste(Fa, ET, EJ, Ra), reste(Fb, ET, EJ, Rb),
    (   Ra == Rb -> true ; format(user_error, "I-J2 : avant seulement ~q~n apres seulement ~q~n", [Ra, Rb]), fail ),
    memberchk(relation(Rid, EJ, _, ET, _), Fa),
    \+ member(relation(_, EJ, _, EJ, _), Fb),
    % les qualifications des assertions qui restent sont inchangées
    atom_concat(n_, ET, NT),
    findall(Q, ( member(Q, Fa), qualification(Q), arg(1, Q, I), \+ memberchk(I, [ET, NT, Rid]) ), Qa0),
    findall(Q, ( member(Q, Fb), qualification(Q) ), Qb0),
    msort(Qa0, Qs), msort(Qb0, Qs).

reste(Fs, ET, EP, R) :-
    findall(F1, ( member(F, Fs), F \= nom(_, _, _, _), F \= entite(_, _, _), F \= passage(_, _, _),
                  \+ qualification(F),
                  \+ ( F = relation(_, EP, _, ET, _) ),
                  renommer(F, ET, EP, F1) ), R0),
    msort(R0, R).

renommer(F, A, B, G) :- F == A, !, G = B.
renommer(F, A, B, G) :- compound(F), !, F =.. [N|As], maplist({A, B}/[X, Y]>>renommer(X, A, B, Y), As, Bs), G =.. [N|Bs].
renommer(F, _, _, F).

% des phrases plus riches : rôles, propriété, autre relation, alternative
riche(en, ["JOSEPH OF ARIMATHAEA"],
      [j("The", "the", 'DET', 3, det), j("old", "old", 'ADJ', 3, amod), j("Joseph", "Joseph", 'PROPN', 6, nsubj),
       j("of", "of", 'ADP', 5, case), j("Arimathaea", "Arimathaea", 'PROPN', 3, nmod), j("holds", "hold", 'VERB', 0, root),
       j("the", "the", 'DET', 8, det), j("Grail", "grail", 'NOUN', 6, obj), j("near", "near", 'ADP', 11, case),
       j("a", "a", 'DET', 11, det), j("cross", "cross", 'NOUN', 6, obl), j(".", ".", 'PUNCT', 6, punct)]).
riche(en, ["JOSEPH OF ARIMATHAEA"],
      [j("Joseph", "Joseph", 'PROPN', 0, root), j("of", "of", 'ADP', 3, case), j("Arimathaea", "Arimathaea", 'PROPN', 1, nmod),
       j("with", "with", 'ADP', 6, case), j("a", "a", 'DET', 6, det), j("book", "book", 'NOUN', 1, nmod),
       j(".", ".", 'PUNCT', 1, punct)]).
riche(en, ["JOSEPH OF ARIMATHAEA"],
      [j("Joseph", "Joseph", 'PROPN', 0, root), j("of", "of", 'ADP', 3, case), j("Arimathaea", "Arimathaea", 'PROPN', 1, nmod),
       j("or", "or", 'CCONJ', 5, cc), j("Nicodemus", "Nicodemus", 'PROPN', 1, conj), j(".", ".", 'PUNCT', 1, punct)]).
riche(fr, ["JOSEPH D'ARIMATHIE"], J) :- joseph_fr(J).

:- begin_tests(d1c_i_j2, [cleanup(retirer_lexique)]).

% le comparateur renomme T en P à toute profondeur (« les autres faits : ceux d'avant, T remplacé par P ») : sans ce contrôle,
% une lambda qui perd A et B laisse les faits inchangés
test(renommer_descend_dans_les_sous_termes, [true(G == r(ep, g(ep, [ep-x, y])))]) :-
    renommer(r(et, g(et, [et-x, y])), et, ep, G).

test(renommer_ne_renomme_que_le_terme_vise, [true(G == r(eta, "et", g(x)))]) :-
    renommer(r(eta, "et", g(x)), et, ep, G).

test(renommer_un_terme_egal_au_vise, [true(G == ep)]) :-
    renommer(et, et, ep, G).

test(seule_la_fusion_change, [forall(riche(L, K, J))]) :-
    lire_avec(L, J, [], F0), lire_avec(L, J, K, F1),
    assertion(F0 \== F1), assertion(fusion_seule(F0, F1)).

test(verificateur_de_fusion_refuse_l_identite, [fail]) :-    % négatif : le contrôle n'est pas vide
    joseph_en("Arimathaea", J), lire_avec(en, J, [], F), fusion_seule(F, F).

test(verificateur_de_fusion_refuse_un_fait_en_plus, [fail]) :-
    joseph_en("Arimathaea", J), lire_avec(en, J, [], F0), lire_avec(en, J, ["JOSEPH OF ARIMATHAEA"], F1),
    fusion_seule(F0, [propriete(q_9, e_1_1, intrus, p_9)|F1]).

:- end_tests(d1c_i_j2).

% ===================================================================================================================
% § 2 : « si le lexique est absent, la lecture s'arrête avec une erreur explicite »
% ===================================================================================================================

erreur_de_lecture(L, J, Erreur) :-
    catch(( sans_lexique(lire_jetons(L, J, _, _)) -> Erreur = aucune ; Erreur = echec ), E, Erreur = E).

explicite(E) :-
    E \== aucune, E \== echec,
    format(string(S), "~q", [E]),
    once(( sub_string(S, _, _, _, "noms_joints") ; sub_string(S, _, _, _, "nom_joint")
         ; sub_string(S, _, _, _, "lexique") )).

:- begin_tests(d1c_lexique_absent, [cleanup(retirer_lexique)]).

test(absent_erreur_explicite) :-
    joseph_en("Arimathaea", J), erreur_de_lecture(en, J, E), assertion(explicite(E)).
test(absent_erreur_explicite_fr) :-
    joseph_fr(J), erreur_de_lecture(fr, J, E), assertion(explicite(E)).
test(vide_n_est_pas_absent) :-                      % négatif : un lexique vide fourni n'est pas une erreur
    joseph_en("Arimathaea", J), lire_avec(en, J, [], F), noms(F, Ks), assertion(Ks == ['ARIMATHAEA', 'JOSEPH']).

:- end_tests(d1c_lexique_absent).

% ===================================================================================================================
% Générateur : « Nom particule [article] Nom », lexique tiré au hasard, contre un oracle écrit d'après la spec
% ===================================================================================================================

nom_tire(N) :- random_member(N, ["Abel", "Brun", "Céleste", "Dorval", "Égide", "Fabre", "Gaston", "Hélène", "Isidore",
                                 "Lucien", "Moreau", "Noël", "Orso", "Pazzi", "Quint", "Raoul", "Siena", "Troy", "Ursule",
                                 "Véra"]).

% particule(Surface, Lemme, Glue) : Glue vrai si le nom qui suit est collé
particule("of", "of", non). particule("de", "de", non). particule("von", "von", non). particule("van", "van", non).
particule("da", "da", non). particule("di", "di", non). particule("d'", "de", oui). particule("d’", "de", oui).
particule("du", "de", contraction("le")). particule("des", "de", contraction("les")).
particule_hors(P) :- member(P, ["with", "in", "à", "en", "for", "at", "sur"]).

article_tire(P, aucun) :- memberchk(P, ["d'", "d’", "du", "des", "da", "di"]), !.
article_tire(P, A) :- random_member(A0, [aucun, aucun, art]),
    ( A0 == aucun -> A = aucun ; art_de(P, As), random_member(A, As) ).
art_de("of", [art("the", "the")]) :- !.
art_de("von", [art("der", "der")]) :- !.
art_de("van", [art("den", "den")]) :- !.
art_de(_, [art("la", "le"), art("le", "le"), art("les", "le")]).

nom_de_mots(N) :- random_member(K, [1, 1, 1, 2]), length(N, K), maplist(nom_tire, N).

% un cas : cas(PNom, TNom, Particule, Article, Rel, CatP, CatT, Coupure, Titre)
tirer_cas(cas(P, T, Part, A, Rel, CatP, CatT, Coupure, Titre)) :-
    nom_de_mots(P), nom_de_mots(T),
    (   maybe(0.9) -> findall(S-L-G, particule(S, L, G), Ps), random_member(Part, Ps)
    ;   findall(H, particule_hors(H), Hs), random_member(H, Hs), Part = H-H-non ),
    Part = S-_-G,
    (   G = contraction(_) -> A = aucun ; article_tire(S, A) ),
    ( maybe(0.9) -> Rel = nmod ; random_member(Rel, [obl, conj]) ),
    ( maybe(0.92) -> CatP = 'PROPN' ; CatP = 'NOUN' ),
    ( maybe(0.92) -> CatT = 'PROPN' ; CatT = 'NOUN' ),
    ( maybe(0.9) -> Coupure = non ; random_member(Coupure, [adjectif, virgule]) ),
    random_member(Titre, [non, non, non, non, oui]).

% l'analyse d'un cas. Les indices : [Titre] P1 [P2] Particule [Art] [Coupure] T1 [T2] .
jetons_du_cas(cas(P, T, S-L-G, A, Rel, CatP, CatT, Coupure, Titre), Jetons) :-
    length(P, LP), length(T, LT),
    ( Titre == oui -> Dt = 1 ; Dt = 0 ),
    IP is Dt + 1,
    ( G = contraction(_) -> NC = 2 ; NC = 1 ),
    ( A == aucun -> NA = 0 ; NA = 1 ),
    ( Coupure == non -> NK = 0 ; NK = 1 ),
    IT is IP + LP + NC + NA + NK,
    % titre : dépendant « amod » de la tête P (le titre est attaché à la tête)
    ( Titre == oui -> JT = [j("saint", "saint", 'ADJ', IP, amod)] ; JT = [] ),
    P = [P1|PR],
    findall(j(X, X, CatP, IP, flat), member(X, PR), JPR),
    ( G = contraction(LeA) ->
        JC = [contraction(S, [j(L, L, 'ADP', IT, case), j(LeA, "le", 'DET', IT, det)])]
    ;   JC = [j(S, L, 'ADP', IT, case)] ),
    ( A = art(AF, AL) -> JA = [j(AF, AL, 'DET', IT, det)] ; JA = [] ),
    ( Coupure == adjectif -> JK = [j("vieux", "vieux", 'ADJ', IT, amod)]
    ; Coupure == virgule -> JK = [j(",", ",", 'PUNCT', IT, punct)]
    ; JK = [] ),
    T = [T1|TR],
    TeteT = j(T1, T1, CatT, IP, Rel),
    findall(j(X, X, CatT, IT, flat), member(X, TR), JTR),
    % le premier mot de T est collé à la particule élidée quand rien ne s'intercale
    (   G == oui, JA == [], JK == [] -> JTete = colle(TeteT) ; JTete = TeteT ),
    Fin = j(".", ".", 'PUNCT', IP, punct),
    append([JT, [j(P1, P1, CatP, 0, root)], JPR, JC, JA, JK, [JTete], JTR, [Fin]], Jetons),
    LT > 0.

% la clé de la forme jointe (§ 1) : mots du nom de P, C, [article,] mots du nom de T, élision sans espace
cle_jointe(cas(P, T, S-_-G, A, _, _, _, _, _), K) :-
    atomics_to_string(P, " ", Sp), atomics_to_string(T, " ", St),
    ( A = art(AF, _) -> format(string(Ct), "~w ~w", [S, AF]) ; Ct = S ),
    ( G == oui -> format(string(F), "~w ~w~w", [Sp, Ct, St]) ; format(string(F), "~w ~w ~w", [Sp, Ct, St]) ),
    normaliser_nom(F, K).

% un lexique : la clé exacte (cas 1), ou seulement des clés voisines (cas 0), plus du bruit
tirer_lexique(Cas, Ks, Contient) :-
    cle_jointe(Cas, K),
    Cas = cas(P, T, S-_-_, _, _, _, _, _, _),
    atomics_to_string(P, " ", Sp), atomics_to_string(T, " ", St),
    format(string(V1), "~w ~w", [Sp, St]),
    ( S == "of" -> Autre = "de" ; Autre = "of" ),
    format(string(V2), "~w ~w ~w", [Sp, Autre, St]),
    format(string(V3), "~w ~w ~wus", [Sp, S, St]),
    format(string(V4), "X ~w ~w ~w", [Sp, S, St]),
    format(string(V5), "~w", [St]),
    findall(N, ( between(1, 3, _), nom_tire(A), nom_tire(B), format(string(N), "~w de ~w", [A, B]) ), Bruit),
    maplist(normaliser_nom, [V1, V2, V3, V4, V5|Bruit], Voisines0),
    exclude(==(K), Voisines0, Voisines),
    include([_]>>maybe(0.6), Voisines, Choisies),
    ( maybe(0.75) -> Contient = oui, Ks = [K|Choisies] ; Contient = non, Ks = Choisies ).

% l'oracle. Vrai « joint » si : titre attaché et particule de/of/d' (règle d'avant), ou les conditions de R-J et la clé.
% Dans tous les cas : d'un seul tenant, relation nmod, T nom propre (aucun titre sur T), P nom propre ou titre.
% attendu(+Cas, +Contient, -Jugement) : joint | separe
attendu(cas(_, _, S-L-_, _, Rel, CatP, CatT, Coupure, Titre), Contient, J) :-
    (   Coupure == non, Rel == nmod, CatT == 'PROPN', CatP == 'PROPN',
        (   Titre == oui, memberchk(L, ["de", "of", "d'"]) -> true
        ;   particule(S, _, _), Contient == oui )
    ->  J = joint
    ;   J = separe
    ).

noms_attendus(Cas, joint, [K]) :- !, cle_jointe(Cas, K).
noms_attendus(cas(P, T, _, _, _, CatP, CatT, _, _), separe, Ks) :-
    atomics_to_string(P, " ", Sp), atomics_to_string(T, " ", St),
    ( CatP == 'PROPN' -> L1 = [Sp] ; L1 = [] ),
    ( CatT == 'PROPN' -> L2 = [St] ; L2 = [] ),
    append(L1, L2, L), maplist(normaliser_nom, L, Ks0), msort(Ks0, Ks).

% un nom propre pris pour tête ou dépendant « NOUN » en capitale n'est pas un nom, sauf rattaché à un titre
% (mot_du_nom) : avec un titre, la tête NOUN l'est ; ces cas ne sont pas tirés (hors de la spec R-J)
cas_dans_la_spec(cas(_, _, _, _, _, CatP, _, _, Titre)) :- \+ ( Titre == oui, CatP == 'NOUN' ).

tirer(Graine, Cas, Lex, Contient) :-
    set_random(seed(Graine)),
    repeat, tirer_cas(Cas), cas_dans_la_spec(Cas), !,
    tirer_lexique(Cas, Lex, Contient).

un_cas(Graine, Echecs0, Echecs) :-
    (   catch(verifier_cas(Graine), E, ( format(user_error, "graine ~w : ~q~n", [Graine, E]), fail ))
    ->  Echecs = Echecs0
    ;   Echecs = [Graine|Echecs0]
    ).

verifier_cas(Graine) :-
    tirer(Graine, Cas, Lex, Contient),
    attendu(Cas, Contient, J),
    jetons_du_cas(Cas, Jetons),
    lire_avec(fr, Jetons, [], F0),
    lire_avec(fr, Jetons, Lex, F1),
    noms_attendus(Cas, J, Ka),
    noms(F1, Ks),
    Cas = cas(_, _, _, _, _, _, _, _, Titre),
    (   Ks == Ka,
        % I-J1 : sans la clé, rien ne change ; I-J2 : avec la clé, seule la fusion (hors jonction par titre)
        ( ( J == separe ; Titre == oui, F0 == F1 ) -> F0 == F1
        ; fusion_seule(F0, F1) )
    ->  true
    ;   format(user_error, "graine ~w : cas ~q~n lexique ~q~n attendu ~w ~q, obtenu ~q~n", [Graine, Cas, Lex, J, Ka, Ks]),
        fail
    ).

graines(Base, Gs) :- findall(G, ( between(0, 199, I), G is Base + I ), Gs).

:- begin_tests(d1c_generatif, [cleanup(retirer_lexique)]).

test(graine_fixe) :-
    graines(20261222, Gs), foldl(un_cas, Gs, [], Echecs),
    assertion(Echecs == []).

test(graine_variable, [condition(getenv('OEDIPAMAAS_GRAINE_D1C', _))]) :-
    getenv('OEDIPAMAAS_GRAINE_D1C', A), atom_number(A, B),
    format(user_error, "graine variable D1C : ~w~n", [B]),
    graines(B, Gs), foldl(un_cas, Gs, [], Echecs), assertion(Echecs == []).

% le générateur n'est pas vide : les deux jugements sont fréquents et chaque particule du § 1 est tirée et jointe
test(couverture_du_generateur) :-
    graines(20261222, Gs),
    findall(J-S, ( member(G, Gs), tirer(G, Cas, _, C), attendu(Cas, C, J), Cas = cas(_, _, S-_-_, _, _, _, _, _, _) ), L),
    include([X]>>(X = joint-_), L, Js), length(Js, NJ), assertion(NJ >= 40),
    include([X]>>(X = separe-_), L, Sp), length(Sp, NS), assertion(NS >= 40),
    findall(S, particule(S, _, _), Ps),
    forall(member(S, Ps), assertion(memberchk(joint-S, L))).

:- end_tests(d1c_generatif).

% ===================================================================================================================
% § 2 : la construction du lexique, depuis Iconclass seul
% ===================================================================================================================

% un petit Iconclass : des individus sous les gabarits « saints » et « persons », des mots clés en/fr/de.
petit_iconclass(Tous) :- petit_iconclass_noyau(Fs), rattacher(Fs, Tous).

% comme dans Iconclass, une notation à nom est un enfant de son gabarit
rattacher(Fs, Tous) :-
    findall(enfant(G, N, I),
            ( nth1(I, Fs, n(N)), member(P-G, ['11H('-'11H(...)', '11HH('-'11HH(...)', '25F35('-'25F35(...)']),
              sub_atom(N, 0, _, _, P), N \== G ), Es),
    append(Fs, Es, Tous).

petit_iconclass_noyau(
    [ n('11H(...)'), n('11HH(...)'), enfant('11H', '11H(...)', 0), enfant('11HH', '11HH(...)', 0),
      libelle('11H(...)', en, 'male saints (with NAME)'), libelle('11HH(...)', en, 'female saints (with NAME)'),
      n('11H(JOSEPH OF ARIMATHAEA)'), n('11H(JOSEPH)'), n('11HH(JOAN OF ARC)'), n('11HH(JUDITH)'),
      n('11H(AMADIS DE GAULA)'), n('11H(DIETRICH VON BERN)'), n('11H(LUCAS VAN LEYDEN)'), n('11H(LEONARDO DA VINCI)'),
      n('11H(DIEGO DI SAN PEDRO)'), n('11H(JEAN DU PONT)'), n('11H(MARIE DES VALLEES)'), n('11H(DE SADE)'),
      n('11H(D\'ARTAGNAN)'), n('11H(ODETTE CHARLES)'),
      mot_cle('11H(JOSEPH OF ARIMATHAEA)', fr, 'Joseph d\'Arimathie (St)'),
      mot_cle('11H(JOSEPH OF ARIMATHAEA)', en, 'Joseph of Arimathaea (St.)'),
      mot_cle('11HH(JOAN OF ARC)', fr, 'Jeanne d’Arc (Ste)'),
      mot_cle('11H(JOSEPH)', de, 'Gertrud von Helfta (Hl.)'),
      mot_cle('11H(JOSEPH)', fr, 'Thérèse d\'Avila (Ste)'),
      mot_cle('11H(JOSEPH)', en, 'Adoration of the Magi'),
      mot_cle('11H(JOSEPH)', en, 'Crucifixion de Rubens'),
      mot_cle('11H(JOSEPH)', en, 'Psammetichus (king of Egypt)'),
      mot_cle('11H(JOSEPH)', en, 'Joseph (of Nazareth)'),
      mot_cle('11H(JOSEPH)', en, 'Gertrud of Helfta (St.)'),      % une tête anglaise qu'aucune parenthèse ne donne
      mot_cle('11H(JOSEPH)', en, 'Jeanne d\' (St)'),              % élision sans mot suivant : pas « entre deux mots »
      n('25F35(...)'), libelle('25F35(...)', en, 'tropical birds (with NAME)'), enfant('25F35', '25F35(...)', 0),
      n('25F35(BIRD OF PARADISE)') ]).                            % un oiseau n'est pas un individu

% le lexique construit depuis les faits donnés
construire_depuis(Faits, Ks) :-
    preparer_wordnet, charger_iconclass(Faits),
    tmp_file(noms_joints, Base), atom_concat(Base, '_index.pl', Chemin),
    setup_call_cleanup(true,
        ( construire_fichier(Chemin), cles_du_fichier(Chemin, Ks) ),
        ( decharger_iconclass, ( exists_file(Chemin) -> delete_file(Chemin) ; true ) )).

charger_iconclass(Faits) :-
    decharger_iconclass,
    forall(member(P, [n/1, enfant/3, libelle/3, mot_cle/3, renvoi/2, equivalent/2, famille_cle/2, suffixe_cle/3,
                      libelle_cle/4, mot_cle_cle/4, renvoi_mot/4, libelle_hors_arbre/3]),
           ( P = N/A, dynamic(iconclass:N/A) )),
    forall(member(F, Faits), assertz(iconclass:F)),
    abolish_all_tables.
decharger_iconclass :-
    forall(( member(N/A, [n/1, enfant/3, libelle/3, mot_cle/3]), current_predicate(iconclass:N/A) ),
           ( functor(H, N, A), retractall(iconclass:H) )),
    abolish_all_tables.

cles_du_fichier(Chemin, Ks) :-
    setup_call_cleanup(open(Chemin, read, S, [encoding(utf8)]), cles(S, L), close(S)),
    sort(L, Ks).
cles(S, L) :-
    read_term(S, T, []),
    (   T == end_of_file -> L = []
    ;   T = nom_joint(K) -> L = [K|R], cles(S, R)
    ;   cles(S, L)
    ).

construit_petit(Ks) :- petit_iconclass(F), construire_depuis(F, Ks).

% Les tests synthétiques sont placés avant le groupe de la base réelle : celui-ci remplace le module iconclass.
base_la :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'iconclass.qlf', F), exists_file(F).
:- (   base_la -> true
   ;   format(user_error, "d1c_lexique_construction et d1c_lexique_base sautes : OEDIPAMAAS_BASE absente~n", []) ).

:- begin_tests(d1c_lexique_construction, [condition(base_la)]).

test(noms_entre_parentheses_des_individus) :-
    construit_petit(Ks),
    forall(member(K, ['JOSEPH OF ARIMATHAEA', 'JOAN OF ARC', 'AMADIS DE GAULA', 'DIETRICH VON BERN',
                      'LUCAS VAN LEYDEN', 'LEONARDO DA VINCI', 'DIEGO DI SAN PEDRO', 'JEAN DU PONT',
                      'MARIE DES VALLEES']),
           assertion(memberchk(K, Ks))).

test(tetes_de_mots_cles_fr_et_en) :-
    construit_petit(Ks), assertion(memberchk('JOSEPH D\'ARIMATHIE', Ks)),
    assertion(memberchk('THERESE D\'AVILA', Ks)), assertion(memberchk('GERTRUD OF HELFTA', Ks)).

test(tete_de_mot_cle_apostrophe_typographique) :-  % élision « d’ » collée : particule, clé v1 telle quelle
    construit_petit(Ks), assertion(memberchk('JEANNE D’ARC', Ks)).

test(sans_particule_entre_deux_mots, [forall(member(K, ['JOSEPH', 'JUDITH', 'DE SADE', 'D\'ARTAGNAN', 'ODETTE CHARLES', 'JEANNE D\'']))]) :-
    construit_petit(Ks), assertion(\+ memberchk(K, Ks)).

test(nom_entre_parentheses_hors_individu) :-
    construit_petit(Ks), assertion(\+ memberchk('BIRD OF PARADISE', Ks)).

test(mots_cles_allemands_exclus) :-
    construit_petit(Ks), assertion(\+ memberchk('GERTRUD VON HELFTA', Ks)).

test(mot_cle_sans_parentheses_exclu) :-
    construit_petit(Ks), assertion(\+ memberchk('ADORATION OF THE MAGI', Ks)),
    assertion(\+ memberchk('CRUCIFIXION DE RUBENS', Ks)).

test(la_tete_seule_pas_le_role) :-
    construit_petit(Ks), assertion(\+ memberchk('PSAMMETICHUS (KING OF EGYPT)', Ks)),
    assertion(\+ memberchk('KING OF EGYPT', Ks)), assertion(\+ memberchk('JOSEPH (OF NAZARETH)', Ks)),
    assertion(\+ memberchk('PSAMMETICHUS', Ks)).

test(toutes_les_cles_ont_une_particule_entre_deux_mots) :-
    construit_petit(Ks), assertion(Ks \== []), forall(member(K, Ks), assertion(particule_entre_deux_mots(K))).

test(cles_normalisees) :-
    construit_petit(Ks), forall(member(K, Ks), ( normaliser_nom(K, K1), assertion(K1 == K) )).

test(iconclass_sans_nom_joint_donne_un_lexique_vide) :-
    rattacher([n('11H(...)'), libelle('11H(...)', en, 'male saints (with NAME)'), n('11H(JOSEPH)'),
               enfant('11H', '11H(...)', 0)], Faits),
    construire_depuis(Faits, Ks),
    assertion(Ks == []).

:- end_tests(d1c_lexique_construction).

% « entre deux mots, une particule : mot entier, ou élision d'/d’ collée au mot suivant » (§ 2)
particule_entre_deux_mots(K) :-
    atomic_list_concat(Ms, ' ', K), Ms = [_|Suite], Suite \== [],
    member(M, Suite),
    (   memberchk(M, ['OF', 'DE', 'D\'', 'D’', 'DU', 'DES', 'VON', 'VAN', 'DA', 'DI']), append(_, [M, _|_], Suite) -> true
    ;   ( atom_concat('D\'', R, M) ; atom_concat('D’', R, M) ), R \== ''
    ), !.

% -- sur la base réelle : un encadrement qui ne dépend pas de la définition d'« individu » --------------------------

charger_base :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'iconclass.qlf', F),
    decharger_iconclass, load_files(F, [redefine_module(true)]), abolish_all_tables.

lexique_de_la_base(Ks) :-
    preparer_wordnet, charger_base,
    tmp_file(noms_joints_base, T), atom_concat(T, '_index.pl', Chemin),
    setup_call_cleanup(true, ( construire_fichier(Chemin), cles_du_fichier(Chemin, Ks) ),
                       ( exists_file(Chemin) -> delete_file(Chemin) ; true )).

nom_de_parenthese(N, K) :- iconclass:n(N), entre_parentheses(N, K).
entre_parentheses(N, K) :-
    once(( sub_atom(N, B, 1, _, '('), B1 is B + 1, sub_atom(N, E, 1, _, ')'), E > B1 )),
    L is E - B1, sub_atom(N, B1, L, _, Nom), normaliser_nom(Nom, K).

% borne large : tout nom entre parenthèses, toute tête de mot clé en/fr « X (…) », avec une particule
borne_large(Ks) :-
    findall(K, ( nom_de_parenthese(_, K), particule_entre_deux_mots(K) ), L1),
    findall(K, ( iconclass:mot_cle(_, Lg, M), memberchk(Lg, [en, fr]), sub_atom(M, _, _, _, ' ('),
                 tete_mot_cle(M, T), normaliser_nom(T, K), particule_entre_deux_mots(K) ), L2),
    append(L1, L2, L), sort(L, Ks).
% borne étroite : les noms entre parenthèses des notations de saints (11H, 11HH : des individus sans conteste)
borne_etroite(Ks) :-
    findall(K, ( iconclass:n(N), ( sub_atom(N, 0, _, _, '11H(') ; sub_atom(N, 0, _, _, '11HH(') ),
                 sub_atom(N, _, 1, 0, ')'), nom_de_parenthese(N, K), K \== '...',
                 particule_entre_deux_mots(K) ), L),
    sort(L, Ks).

:- begin_tests(d1c_lexique_base, [condition(base_la)]).

test(borne_etroite_incluse) :-
    lexique_de_la_base(Ks), charger_base, borne_etroite(E), assertion(E \== []),
    subtract(E, Ks, M), assertion(M == []).
test(borne_large_respectee) :-
    lexique_de_la_base(Ks), charger_base, borne_large(L), subtract(Ks, L, X), assertion(X == []).
test(exemples_de_la_spec) :-                        % § 2 : les deux mots clés cités
    lexique_de_la_base(Ks),
    assertion(memberchk('JOSEPH OF ARIMATHAEA', Ks)), assertion(memberchk('JOSEPH D\'ARIMATHIE', Ks)).
test(exemples_negatifs_de_la_spec) :-               % § 4 : « n'est pas un nom du lexique »
    lexique_de_la_base(Ks),
    forall(member(K, ['ADORATION OF THE MAGI', 'CRUCIFIXION DE RUBENS', 'SACRIFICE D\'ISAAC', 'JOSEPH OF ARIMATHEA']),
           assertion(\+ memberchk(K, Ks))).

:- end_tests(d1c_lexique_base).
