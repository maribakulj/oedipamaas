/*  Tests de l'implémentation de R-J (lot 1 bis, D1c : noms joints par une particule ; interpretation.pl, noms_joints.pl).
    Analyses en dépendances écrites à la main (sans analyseur ni base), lexique fourni par le test (module noms_joints_index).
    Ils vérifient la mécanique : la clé consultée, la forme exacte, les chaînes, la racine, l'absence du lexique, le filtre
    des particules et le contrôle de fraîcheur du lexique ; les exemples de la spécification sont testés à part.  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/noms_joints').
:- use_module('../../oedipamaas/socle/noms_propres', []).
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% le lexique fourni par le test
lexique(Cles) :-
    absence_du_lexique,
    dynamic(noms_joints_index:nom_joint/1),
    forall(member(K, Cles), assertz(noms_joints_index:nom_joint(K))).
absence_du_lexique :-
    (   predicate_property(noms_joints_index:nom_joint(_), defined) -> abolish(noms_joints_index:nom_joint/1) ; true ).

% mots(+Texte, +Specs, -Mots) : Specs = m(Forme, Lemme, Categorie, Tete, Relation) ; les positions sont lues dans le texte
mots(Texte, Specs, Mots) :- mots(Specs, Texte, 0, 1, Mots).
mots([], _, _, _, []).
mots([m(F, L, C, H, R)|Ms], Texte, P, I, [mot(I, F, L, C, [], H, R, D, Fin)|Ws]) :-
    sub_atom(Texte, D, Lg, _, F), D >= P, !,
    Fin is D + Lg, J is I + 1, mots(Ms, Texte, Fin, J, Ws).

noms(Texte, Specs, Noms) :-
    mots(Texte, Specs, Ms),
    once(interpretation:interpreter(Texte, en, description, [phrase(Ms)], Fs)),
    findall(N, member(nom(_, _, N, _), Fs), Ns0), msort(Ns0, Noms).

% « Joseph of Arimathaea holds the Grail » (les catégories comme un analyseur les donne)
joseph(T, Ms) :-
    T = 'Joseph of Arimathaea holds the Grail',
    Ms = [m('Joseph', 'Joseph', 'PROPN', 4, nsubj), m(of, of, 'ADP', 3, case), m('Arimathaea', 'Arimathaea', 'PROPN', 1, nmod),
          m(holds, hold, 'VERB', 0, root), m(the, the, 'DET', 6, det), m('Grail', 'Grail', 'PROPN', 4, obj)].

:- begin_tests(noms_joints_lecture, [cleanup(absence_du_lexique)]).

test(forme_dans_le_lexique_un_seul_nom) :-
    lexique(['JOSEPH OF ARIMATHAEA']), joseph(T, S), noms(T, S, Ns),
    assertion(Ns == ['Grail', 'Joseph of Arimathaea']).

test(forme_absente_rien_ne_change) :-
    lexique(['MARY OF EGYPT']), joseph(T, S), noms(T, S, Ns),
    assertion(Ns == ['Arimathaea', 'Grail', 'Joseph']).

test(seule_difference_un_nom_et_la_relation_de_retirees) :-
    joseph(T, S), mots(T, S, Ms),
    lexique(['AUCUN NOM']), once(interpretation:interpreter(T, en, description, [phrase(Ms)], F0)),
    lexique(['JOSEPH OF ARIMATHAEA']), once(interpretation:interpreter(T, en, description, [phrase(Ms)], F1)),
    include([F]>>(functor(F, relation, _)), F0, R0), include([F]>>(functor(F, relation, _)), F1, R1),
    assertion(R0 = [relation(_, _, of, _, _)]), assertion(R1 == []),
    include([F]>>(functor(F, entite, _)), F0, E0), include([F]>>(functor(F, entite, _)), F1, E1),
    length(E0, N0), length(E1, N1), assertion(N1 =:= N0 - 1),
    include([F]>>(F = evenement(_, _, _) ; F = role(_, _, _)), F0, V0), include([F]>>(F = evenement(_, _, _) ; F = role(_, _, _)), F1, V1),
    assertion(V0 == V1).

test(deux_lectures_identiques) :-
    lexique(['JOSEPH OF ARIMATHAEA']), joseph(T, S), mots(T, S, Ms),
    once(interpretation:interpreter(T, en, description, [phrase(Ms)], F0)),
    once(interpretation:interpreter(T, en, description, [phrase(Ms)], F1)),
    assertion(F0 == F1).

% l'élision collée, avec un article : la clé est la graphie de surface
test(elision_et_article) :-
    lexique(['JEAN DE L\'ESSAI']),
    T = 'Jean de l\'Essai prie',
    noms(T, [m('Jean', 'Jean', 'PROPN', 5, nsubj), m(de, de, 'ADP', 4, case), m('l\'', le, 'DET', 4, det),
             m('Essai', 'Essai', 'PROPN', 1, nmod), m(prie, prier, 'VERB', 0, root)], Ns),
    assertion(Ns == ['Jean de l\'Essai']).

% deux compléments du même nom : le nom grandit, dans l'ordre du texte
test(deux_complements_du_meme_nom) :-
    lexique(['ANNE OF GREEN', 'ANNE OF GREEN OF HILL']),
    T = 'Anne of Green of Hill',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod),
             m(of, of, 'ADP', 5, case), m('Hill', 'Hill', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == ['Anne of Green of Hill']).

% la tête doit être la racine de sa grappe : « B of C » joint à « A » d'abord, C ne se joint plus à B
test(tete_deja_jointe_par_le_lexique) :-
    lexique(['ANNE OF GREEN', 'GREEN OF HILL']),
    T = 'Anne of Green of Hill',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod),
             m(of, of, 'ADP', 5, case), m('Hill', 'Hill', 'PROPN', 3, nmod)], Ns),
    assertion(Ns == ['Anne of Green', 'Hill']).

% la tête, elle-même complément d'un nom propre sans jonction, reste une racine
test(tete_complement_non_joint) :-
    lexique(['GREEN OF HILL']),
    T = 'Anne of Green of Hill',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod),
             m(of, of, 'ADP', 5, case), m('Hill', 'Hill', 'PROPN', 3, nmod)], Ns),
    assertion(Ns == ['Anne', 'Green of Hill']).

% un titre entre la particule et le nom n'est pas la forme de la règle
test(titre_entre_les_deux_pas_de_jonction) :-
    lexique(['ANNE OF GREEN', 'ANNE OF SAINT GREEN']),
    T = 'Anne of Saint Green',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 4, case), m('Saint', saint, 'NOUN', 4, compound),
             m('Green', 'Green', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == ['Anne', 'Green']).

% une autre préposition n'est pas une particule
test(autre_preposition_pas_de_jonction) :-
    lexique(['ANNE IN GREEN']),
    T = 'Anne in Green',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(in, in, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == ['Anne', 'Green']).

% les articles du § 7 (der, den, die, het, del, della)
test(articles_etendus, [forall(member(A, [der, den, die, het, del, della]))]) :-
    format(atom(T), 'Alix van ~w Berg', [A]), format(atom(K), 'ALIX VAN ~w BERG', [A]), upcase_atom(K, Cle),
    lexique([Cle]),
    noms(T, [m('Alix', 'Alix', 'PROPN', 0, root), m(van, van, 'ADP', 4, case), m(A, A, 'DET', 4, det),
             m('Berg', 'Berg', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == [T]).

% ’ vaut ' pour la seule consultation, dans un sens comme dans l'autre ; le nom écrit garde la graphie du texte
test(apostrophes_equivalentes, [forall(member(C-K, ['d’'-'ALIX D\'ORSO', 'd\''-'ALIX D’ORSO', 'd’'-'ALIX D’ORSO']))]) :-
    lexique([K]), atomic_list_concat(['Alix ', C, 'Orso'], T),
    noms(T, [m('Alix', 'Alix', 'PROPN', 0, root), m(C, de, 'ADP', 3, case), m('Orso', 'Orso', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == [T]).

% la plus longue clé qui commence à la tête, sans que la plus courte soit au lexique
test(plus_longue_cle_des_complements_directs) :-
    lexique(['ANNE OF GREEN OF HILL']),
    T = 'Anne of Green of Hill',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod),
             m(of, of, 'ADP', 5, case), m('Hill', 'Hill', 'PROPN', 1, nmod)], Ns),
    assertion(Ns == ['Anne of Green of Hill']).

% un seul niveau : « A de B de C » avec C complément de B ; seul B, complément direct de A, est examiné
test(un_seul_niveau) :-
    lexique(['ANNE OF GREEN', 'ANNE OF GREEN OF HILL']),
    T = 'Anne of Green of Hill',
    noms(T, [m('Anne', 'Anne', 'PROPN', 0, root), m(of, of, 'ADP', 3, case), m('Green', 'Green', 'PROPN', 1, nmod),
             m(of, of, 'ADP', 5, case), m('Hill', 'Hill', 'PROPN', 3, nmod)], Ns),
    assertion(Ns == ['Anne of Green', 'Hill']).

test(sans_lexique_la_lecture_s_arrete, [throws(error(existence_error(lexique_des_noms_joints, _), _))]) :-
    absence_du_lexique, joseph(T, S), noms(T, S, _).

test(sans_forme_candidate_le_lexique_n_est_pas_consulte) :-
    absence_du_lexique,
    T = 'Anne holds a book',
    noms(T, [m('Anne', 'Anne', 'PROPN', 2, nsubj), m(holds, hold, 'VERB', 0, root), m(a, a, 'DET', 4, det),
             m(book, book, 'NOUN', 2, obj)], Ns),
    assertion(Ns == ['Anne']).

test(sans_positions_erreur, [throws(error(existence_error(positions_des_jetons, _), _))]) :-
    lexique(['ANNE OF GREEN']),
    Ms = [mot(1, 'Anne', 'Anne', 'PROPN', [], 0, root, -1, -1), mot(2, of, of, 'ADP', [], 3, case, -1, -1),
          mot(3, 'Green', 'Green', 'PROPN', [], 1, nmod, -1, -1)],
    once(interpretation:interpreter('Anne of Green', en, description, [phrase(Ms)], _)).

:- end_tests(noms_joints_lecture).

:- begin_tests(noms_joints_lexique).

test(particules_entre_deux_mots,
     [forall(member(K, ['JOSEPH OF ARIMATHAEA', 'JOSEPH D\'ARIMATHIE', 'JOSEPH D’ARIMATHIE', 'ANE D\'OR', 'A VON B', 'A DA B']))]) :-
    assertion(cle_a_particule(K)).

test(pas_de_particule_entre_deux_mots,
     [forall(member(K, ['MARY', 'OF MICE', 'D\'ALEMBERT', 'KING OF', 'A D\'', 'OFFICE CLERK', 'A OFF B', 'A THE B', '']))]) :-
    assertion(\+ cle_a_particule(K)).

% vide : une donnée valide, chargée comme un prédicat défini (et non un lexique absent)
test(le_lexique_vide_est_defini) :-
    tmp_file(lexique_vide, D), make_directory(D), directory_file_path(D, 'noms_joints_index.pl', F),
    ecrire_noms_joints(F, []),
    absence_du_lexique, load_files(F, [redefine_module(true)]),
    assertion(predicate_property(noms_joints_index:nom_joint(_), defined)),
    findall(K, noms_joints_index:nom_joint(K), Ks), assertion(Ks == []),
    joseph(T, S), noms(T, S, Ns), assertion(Ns == ['Arimathaea', 'Grail', 'Joseph']),
    absence_du_lexique.

test(role_titre_de_saint, [forall(member(M, ['Joseph (St)', 'Joseph (St.)', 'Anne (Ste)', 'Dormants (Sts)', 'X (Saint)',
                                             'X (Sainte)']))]) :-
    assertion(noms_propres:role_titre_de_saint(M)).
test(role_qui_n_est_pas_un_titre, [forall(member(M, ['fils de Noé (les)', 'Icare de Carie (roi)', 'Icarus of Caria (King)',
                                                     'Nef des fous (la)', 'Ivo Luke (order)', 'Joseph of Nazareth']))]) :-
    assertion(\+ noms_propres:role_titre_de_saint(M)).

test(le_lexique_ecrit_est_un_module_lisible) :-
    tmp_file(lexique, D), make_directory(D), directory_file_path(D, 'noms_joints_index.pl', F),
    ecrire_noms_joints(F, ['ANE D\'OR', 'MARY OF EGYPT']),
    absence_du_lexique, load_files(F, [redefine_module(true)]),
    findall(K, noms_joints_index:nom_joint(K), Ks), assertion(Ks == ['ANE D\'OR', 'MARY OF EGYPT']),
    absence_du_lexique.

% le lexique présent dans la base est contrôlé comme les maillons : sans empreinte, ou remplacé, il est refusé
test(fraicheur_du_lexique) :-
    tmp_file(base_lexique, B), make_directory(B), racine_du_depot(R),
    directory_file_path(B, 'noms_joints_index.pl', F),
    ecrire_noms_joints(F, ['MARY OF EGYPT']),
    controler_chaine(B, R, M0), assertion(M0 == [noms_joints_index-sans_empreinte_de_code]),
    fichiers_du_code(R, [], Fs), ecrire_empreinte_produit(B, noms_joints_index, R, Fs, [], []),
    controler_chaine(B, R, M1), assertion(M1 == []),
    ecrire_noms_joints(F, ['ANE D\'OR']),
    controler_chaine(B, R, M2), assertion(M2 == [noms_joints_index-produit_remplace]).

:- end_tests(noms_joints_lexique).

% --- le chargement depuis la base (docs/CAMPAGNE_B_D1C.md, § 7) : la commande exige le lexique, les autres lectures
% échouent au premier candidat
base_sans_lexique(B) :- tmp_file(base_sans_lexique, B), make_directory(B).

:- begin_tests(noms_joints_chargement, [cleanup(absence_du_lexique)]).

test(la_commande_exige_le_lexique, [error(existence_error(file, F))]) :-
    absence_du_lexique, base_sans_lexique(B), directory_file_path(B, 'noms_joints_index.pl', F),
    oedipamaas:exiger_noms_joints(B).

test(chargement_sans_lexique_rien_n_est_mis_a_sa_place) :-
    absence_du_lexique, base_sans_lexique(B),
    oedipamaas:charger_noms_joints(B),
    assertion(\+ predicate_property(noms_joints_index:nom_joint(_), defined)).

test(sans_lexique_un_candidat_arrete_la_lecture, [error(existence_error(lexique_des_noms_joints, noms_joints_index))]) :-
    absence_du_lexique, base_sans_lexique(B), oedipamaas:charger_noms_joints(B), joseph(T, S), noms(T, S, _).

test(le_lexique_de_la_base_satisfait_la_commande) :-
    absence_du_lexique, base_sans_lexique(B), directory_file_path(B, 'noms_joints_index.pl', F),
    ecrire_noms_joints(F, ['JOSEPH OF ARIMATHAEA']),
    oedipamaas:exiger_noms_joints(B),
    findall(K, noms_joints_index:nom_joint(K), Ks), assertion(Ks == ['JOSEPH OF ARIMATHAEA']).

:- end_tests(noms_joints_chargement).

% --- la construction : les notations d'individu seules (docs/CAMPAGNE_B_D1C.md, § 7) ; demande OEDIPAMAAS_BASE (WordNet)
base_la :- getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'wordnet.qlf', F), exists_file(F).
:- (   base_la -> true ; format(user_error, "noms_joints_construction saute : OEDIPAMAAS_BASE absente~n", []) ).

faits_individus(
    [ n('11H(...)'), libelle('11H(...)', en, 'male saints (with NAME)'), enfant('11H', '11H(...)', 0),
      n('11H(ANNE)'), enfant('11H(...)', '11H(ANNE)', 1),
      n('95A(...)'), libelle('95A(...)', en, 'the Greek heroic legends (II): heroes (with NAME)'), enfant('95A', '95A(...)', 0),
      n('95A(GLAUCUS OF CRETE)'), enfant('95A(...)', '95A(GLAUCUS OF CRETE)', 1),
      n('25F35(...)'), libelle('25F35(...)', en, 'tropical birds (with NAME)'), enfant('25F35', '25F35(...)', 0),
      n('25F35(BIRD OF PARADISE)'), enfant('25F35(...)', '25F35(BIRD OF PARADISE)', 1),
      n('11L61'), libelle('11L61', en, 'church'),
      mot_cle('11H(ANNE)', fr, 'Anne de Bretagne (Ste)'),
      mot_cle('11H(ANNE)', en, 'Anne of Brittany (St.)'),
      mot_cle('11H(ANNE)', en, 'Icarus of Caria (King)'),
      mot_cle('11H(ANNE)', fr, 'fils de Noé (les)'),
      mot_cle('11L61', fr, 'Cité de Dieu (St)'),                      % pas une notation d'individu
      mot_cle('25F35(BIRD OF PARADISE)', en, 'Oiseau de Paradis (St)') ]).    % nom entre parenthèses, pas une personne

construire_individus(Ks) :-
    getenv('OEDIPAMAAS_BASE', B), directory_file_path(B, 'wordnet.qlf', W), load_files(W, [redefine_module(true)]),
    use_module('../../oedipamaas/socle/morphologie', []), morphologie:indexer,
    faits_individus(Faits),
    forall(member(N/A, [n/1, enfant/3, libelle/3, mot_cle/3, renvoi/2, equivalent/2, famille_cle/2, suffixe_cle/3,
                        libelle_cle/4, mot_cle_cle/4, renvoi_mot/4, libelle_hors_arbre/3]),
           dynamic(iconclass:N/A)),
    forall(member(F, Faits), assertz(iconclass:F)),
    abolish_all_tables,
    noms_joints:cles_des_noms_joints(Ks).

:- begin_tests(noms_joints_construction, [condition(base_la)]).

% docs/CAMPAGNE_B_D1C.md § 9 : tout rôle entre parenthèses est admis pour un mot clé d'une notation d'individu dont la tête
% commence par une capitale ; ancien attendu (§ 7, titres de saint seuls), gardé pour mémoire :
%   assertion(Ks == ['ANNE DE BRETAGNE', 'ANNE OF BRITTANY', 'GLAUCUS OF CRETE']).
test(seuls_les_individus_et_les_noms_propres) :-
    construire_individus(Ks),
    assertion(Ks == ['ANNE DE BRETAGNE', 'ANNE OF BRITTANY', 'GLAUCUS OF CRETE', 'ICARUS OF CARIA']).

:- end_tests(noms_joints_construction).
