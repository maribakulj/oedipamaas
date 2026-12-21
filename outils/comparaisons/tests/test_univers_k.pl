:- encoding(utf8).
/*  Tests plunit de outils/comparaisons/univers_k.pl : U-K = notations dont requetes_index porte, pour au moins une langue, une requête `compilee` ou `partielle`
    (§ 2.7 du protocole ; les requêtes que codage.pl essaie).
        swipl -g run_tests -t halt outils/comparaisons/tests/test_univers_k.pl  */
:- use_module(library(plunit)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- use_module('../univers_k').

% un index minuscule, écrit pour le test (format de requetes_index.pl : requete_compilee(N, Langue, Type, Suffisante, Necessaire, Statut, Raisons, Famille))
index_de_test(Dir) :-
    tmp_file(univers_k_test, Dir), make_directory_path(Dir),
    directory_file_path(Dir, 'requetes_index.pl', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
        format(S, "~w~n:- encoding(utf8).~n~w~n", [
':- module(requetes_index, [requete_compilee/8]).',
"requete_compilee('0', en, rubrique, aucune, aucune, non_prise_en_charge, [], r).
requete_compilee('0', fr, rubrique, aucune, aucune, non_prise_en_charge, [], r).
requete_compilee('11A', en, classe, q, q, partielle, [], r).
requete_compilee('11A', fr, classe, q, q, partielle, [], r).
requete_compilee('11A2', en, classe, q, q, compilee, [], r).
requete_compilee('11A2', fr, classe, aucune, aucune, non_prise_en_charge, [], r).
requete_compilee('11B', fr, classe, q, q, compilee, [], r).
requete_compilee('11B(+1)', en, classe, q, q, partielle, [], r).
requete_compilee('1A', en, classe, aucune, aucune, non_prise_en_charge, [], r).
requete_compilee('2B', en, classe, q, q, invalide, [], r).
requete_compilee('2B', fr, classe, q, q, invalide, [], r).
requete_compilee('2C', fr, classe, q, q, invalide, [], r)."]),
        close(S)),
    charger_index_pour_test(Dir).

charger_index_pour_test(Dir) :- directory_file_path(Dir, 'requetes_index.pl', F), load_files(F, [if(true)]).

:- begin_tests(univers_k, [setup(index_de_test(_))]).   % l'index de test est chargé pour chaque test : aucun ne dépend de l'ordre

test(union_compilee_ou_partielle, [true(Ns == ['11A', '11A2', '11B', '11B(+1)'])]) :-
    notations_avec_requete(toutes, [compilee, partielle], Ns).
test(par_langue_en, [true(Ns == ['11A', '11A2', '11B(+1)'])]) :- notations_avec_requete(en, [compilee, partielle], Ns).
test(par_langue_fr, [true(Ns == ['11A', '11B'])]) :- notations_avec_requete(fr, [compilee, partielle], Ns).
test(seulement_compilee, [true(Ns == ['11A2', '11B'])]) :- notations_avec_requete(toutes, [compilee], Ns).
test(non_prise_en_charge_exclue_de_l_univers, [true(\+ memberchk('0', Ns))]) :- notations_avec_requete(toutes, [compilee, partielle], Ns).
test(notation_en_non_prise_en_charge_dans_une_langue_mais_compilee_dans_l_autre, [true(memberchk('11A2', Ns))]) :-
    notations_avec_requete(toutes, [compilee, partielle], Ns).
test(seulement_invalide, [true(Ns == ['2B', '2C'])]) :- notations_avec_requete(toutes, [invalide], Ns).
test(invalide_exclue_de_l_univers, [true(\+ ( memberchk('2B', Ns) ; memberchk('2C', Ns) ))]) :- notations_avec_requete(toutes, [compilee, partielle], Ns).
test(langue_inconnue, [throws(error(type_error(_, de), _))]) :- notations_avec_requete(de, [compilee], _).
test(statut_inconnu, [throws(error(type_error(_, _), _))]) :- notations_avec_requete(toutes, [bizarre], _).
test(ordre_par_points_de_code, [true(Ns == ['11A', '11A2', '11B', '11B(+1)'])]) :- notations_avec_requete(toutes, [compilee, partielle], Ns).
test(ecriture_des_fichiers, [true(Ls == ['11A', '11A2', '11B', '11B(+1)'])]) :-
    tmp_file(univers_k_sortie, Out), ecrire_univers_k(Out, aucun, C),
    lire_liste(Out, 'univers_k.txt', Ls),
    assertion(C.univers_k == 4), assertion(C.contenant_plus_ou_parenthese == 1).
% la lecture stricte (compilee seul) : un fichier à part, son compte, et les requêtes invalides comptées (faits et notations)
test(ecriture_compilee_seul_et_invalides, []) :-
    tmp_file(univers_k_sortie2, Out), ecrire_univers_k(Out, aucun, C),
    lire_liste(Out, 'univers_k_compilee.txt', Ls), assertion(Ls == ['11A2', '11B']),
    assertion(C.univers_k_compilee_seul == 2), assertion(C.univers_k == 4),
    assertion(C.requetes_invalides == 3),                        % trois faits (2B en et fr, 2C fr)
    assertion(C.par_statut_union.invalide == 2),                 % deux notations
    assertion(C.par_statut_union.compilee == 2),
    assertion(C.faits == 12),
    lire_liste(Out, 'univers_k.txt', Large), assertion(\+ memberchk('2B', Large)).

lire_liste(Dir, Nom, Ls) :-
    directory_file_path(Dir, Nom, F), read_file_to_string(F, Str, []), split_string(Str, "\n", "", Ls0), exclude(==(""), Ls0, Ls1),
    maplist([S, A]>>atom_string(A, S), Ls1, Ls).

:- end_tests(univers_k).
