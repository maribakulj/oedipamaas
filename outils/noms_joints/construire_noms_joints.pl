/*  Construit le lexique des noms joints par une particule (oedipamaas/socle/noms_joints.pl ; règle R-J, lot 1 bis D1c) :
        swipl outils/noms_joints/construire_noms_joints.pl BASE
    BASE contient iconclass.qlf, wordnet.qlf et ressources.qlf (WOLF : les formes relationnelles de R-P3). Écrit BASE/noms_joints_index.pl, puis BASE/noms_joints_index.code.empreinte
    (le code chargé et les fichiers de la base lus : socle/empreinte_code.pl ; la commande refuse un lexique que le code chargé
    n'a pas produit). Le lexique est lu par la compilation des définitions et des requêtes : il est une entrée de ces deux
    maillons, et le reconstruire avec un autre contenu les périme (outils/base/reconstruire_chaine.pl).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(empreinte_code)).
:- use_module(socle(noms_joints)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module(library(main)).

main(Argv) :-
    (   Argv = [Base0] -> true
    ;   throw(error(domain_error(arguments, Argv), context(main/1, 'usage : construire_noms_joints.pl BASE')))
    ),
    absolute_file_name(Base0, Base, [file_type(directory), access(read)]),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(Base, F, C), load_files(C, [redefine_module(true)]) )),
    use_module(socle(morphologie)),              % après WordNet : son index se construit à la demande
    morphologie:indexer,
    cles_des_noms_joints(Cles),
    cles_des_noms_relationnels(Relationnelles),
    length(Cles, N), length(Relationnelles, NR),
    directory_file_path(Base, 'noms_joints_index.pl', Sortie),
    ecrire_noms_joints(Sortie, Cles, Relationnelles),
    format(user_error, "~d noms joints, ~d noms relationnels~n", [N, NR]),
    ecrire_empreinte_du_programme(Base, noms_joints_index, [], []).
