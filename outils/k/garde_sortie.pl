:- encoding(utf8).
/*  Les gardes communes des commandes qui écrivent à côté de K (outils/k/attester_accord.pl, outils/k/importer_cadres_verbaux.pl).

    options_connues(+Argv, +Noms)   chaque argument de la forme --x est une option connue suivie de sa valeur ; sinon une erreur
                                    domain_error(option_connue, X) : une option mal écrite n'est jamais ignorée (aucun repli sur
                                    les défauts).
    garde_sortie(+Sortie, +Interdits, +Depot)
                                    refuse (permission_error) un dossier de sortie qui est l'un des dossiers Interdits (le K lu),
                                    qui contient déjà un k.pl (un K construit, dont rapport.txt serait écrasé), qui est dans le
                                    dépôt Depot ou dans toute copie de travail git (un ancêtre porte un .git) : les données ne
                                    vont jamais dans une branche de code. Les liens symboliques sont résolus avant la comparaison.  */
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
    chemin_physique(Sortie0, Sortie),
    chemin_physique(Depot0, Depot),
    (   member(I0, Interdits), chemin_physique(I0, I), I == Sortie
    ->  permission_error(ecrire, sortie_egale_au_k_lu, Sortie)
    ;   directory_file_path(Sortie, 'k.pl', FK), exists_file(FK)
    ->  permission_error(ecrire, sortie_contenant_un_k, Sortie)
    ;   ( dans(Sortie, Depot) ; dans_un_depot_git(Sortie) )
    ->  permission_error(ecrire, sortie_dans_le_depot, Sortie)
    ;   true
    ).

%!  chemin_physique(+Chemin, -Physique)
%   Le chemin absolu, liens symboliques résolus composant par composant (read_link/3) ; la partie qui n'existe pas encore est
%   gardée telle quelle.
chemin_physique(C0, P) :-
    absolute_file_name(C0, C),
    atomic_list_concat(Ps0, '/', C), exclude(==(''), Ps0, Ps),
    resoudre(Ps, '/', P).
resoudre([], D, D).
resoudre([X|Xs], D, P) :-
    ( D == '/' -> atom_concat('/', X, D1) ; atomic_list_concat([D, X], '/', D1) ),
    (   read_link(D1, Lien, _)
    ->  absolute_file_name(Lien, Cible, [relative_to(D)]),
        atomic_list_concat(Cs0, '/', Cible), exclude(==(''), Cs0, Cs),
        append(Cs, Xs, Tout), resoudre(Tout, '/', P)
    ;   resoudre(Xs, D1, P)
    ).

% un dossier dont un ancêtre (ou lui-même) porte un .git : toute copie de travail, pas seulement celle d'où l'on lance
dans_un_depot_git(D) :-
    D \== '/',
    (   directory_file_path(D, '.git', G), ( exists_directory(G) ; exists_file(G) ) -> true
    ;   file_directory_name(D, P), P \== D, dans_un_depot_git(P)
    ).

dans(D, D) :- !.
dans(D, Racine) :- atom_concat(Racine, '/', P), sub_atom(D, 0, _, _, P).
