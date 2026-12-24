:- encoding(utf8).
/*  Les gardes communes des commandes qui écrivent à côté de K (outils/k/attester_accord.pl, outils/k/importer_cadres_verbaux.pl).

    options_connues(+Argv, +Noms)   chaque argument de la forme --x est une option connue suivie de sa valeur ; sinon une erreur
                                    domain_error(option_connue, X) : une option mal écrite n'est jamais ignorée (aucun repli sur
                                    les défauts).
    garde_sortie(+Sortie, +Interdits, +Depot)
                                    refuse (permission_error) un dossier de sortie qui est l'un des dossiers Interdits (le K lu),
                                    qui contient déjà un k.pl (un K construit, dont rapport.txt serait écrasé) ou qui est dans le
                                    dépôt Depot (les données ne vont jamais dans une branche de code).  */
:- module(garde_sortie, [options_connues/2, garde_sortie/3]).
:- use_module(library(lists)).
:- use_module(library(filesex)).

options_connues([], _).
options_connues([A|R], Noms) :-
    (   sub_atom(A, 0, 2, _, '--')
    ->  (   memberchk(A, Noms), R = [_|R1]
        ->  options_connues(R1, Noms)
        ;   domain_error(option_connue, A)
        )
    ;   domain_error(option_connue, A)
    ).

garde_sortie(Sortie0, Interdits, Depot0) :-
    absolute_file_name(Sortie0, Sortie),
    absolute_file_name(Depot0, Depot),
    (   member(I0, Interdits), absolute_file_name(I0, I), I == Sortie
    ->  permission_error(ecrire, sortie_egale_au_k_lu, Sortie)
    ;   directory_file_path(Sortie, 'k.pl', FK), exists_file(FK)
    ->  permission_error(ecrire, sortie_contenant_un_k, Sortie)
    ;   dans(Sortie, Depot)
    ->  permission_error(ecrire, sortie_dans_le_depot, Sortie)
    ;   true
    ).

dans(D, D) :- !.
dans(D, Racine) :- atom_concat(Racine, '/', P), sub_atom(D, 0, _, _, P).
