/*  Contrôle des extraits de la base de la CI (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 12.1) : tout synset de WOLF
    compilé a son mot de tête (le mot 1 de wn_s.pl) dans le WordNet compilé ; pour un synset nominal, ce mot est nominal
    (ce que demande interpretation:rang_du_synset/2). Lancé par outils/ci/construire_base_ci.sh, sur la base que le moteur lit.

      swipl outils/ci/controler_cloture.pl DOSSIER_DE_LA_BASE

    Code 0 : la base est close. Code 1 : des synsets sont sans mot de tête, ou le contrôle n'a rien pu lire (ressource
    absente, aucun synset de WOLF, usage). Aucun repli. */
:- initialization(main, main).

main(Argv) :-
    catch(controler(Argv), E, (print_message(error, E), halt(1))), !.
main(_) :-
    format(user_error, "controler_cloture : le contrôle a échoué sans rendre de verdict~n", []),
    halt(1).

controler(Argv) :-
    (   Argv = [Base] -> true ; throw(error(syntax_error('usage : controler_cloture.pl DOSSIER_DE_LA_BASE'), _)) ),
    must_be(atom, Base),
    charger(Base, 'wordnet.qlf'), charger(Base, 'ressources.qlf'),
    findall(S, ressources:wolf(S, _), L), sort(L, Synsets),
    (   Synsets == [] -> throw(error(existence_error(synsets_de_wolf, Base), _)) ; true ),
    exclude(a_son_mot_de_tete, Synsets, Sans),
    length(Synsets, N), length(Sans, M),
    (   M =:= 0
    ->  format("extraits clos (§ 12.1) : ~d synsets de WOLF, tous avec leur mot de tête dans WordNet~n", [N])
    ;   format(user_error, "extraits non clos (§ 12.1) : ~d synsets de WOLF sur ~d sans mot de tête dans WordNet : ~p~n", [M, N, Sans]),
        halt(1)
    ).

charger(Base, Fichier) :-
    directory_file_path(Base, Fichier, Chemin),
    (   exists_file(Chemin) -> load_files(Chemin, []) ; throw(error(existence_error(file, Chemin), _)) ).

a_son_mot_de_tete(S) :-
    (   S // 100000000 =:= 1 -> wordnet:s(S, 1, _, n, _, _) ; wordnet:s(S, 1, _, _, _, _) ), !.
