:- encoding(utf8).
/*  L'historique des jugements, hors du dossier de sortie (SPECIFICATION_K.md, § 6.3 ; INV-J1).

    Un jugement ne se retire ni ne se modifie. Un dossier de sortie se réécrit, et son contenu ne peut donc pas garder l'histoire :
    la configuration du K nommé déclare un fichier d'historique, en ajout seul, avec une chaîne d'empreintes.

        config(historique_jugements, '/chemin/du/fichier.jugements.pl').

    Le fichier contient un terme par ajout :

        ajout(Numero, EmpreintePrecedente, Jugements, Empreinte).

    Numero compte depuis 1 ; EmpreintePrecedente vaut `origine` pour le premier ajout, puis l'empreinte de l'ajout précédent ;
    Empreinte est celle de (EmpreintePrecedente, Jugements). Retirer, modifier ou réordonner un ajout casse la chaîne. Un ajout
    nouveau s'écrit en copiant les octets du fichier tels quels, puis la ligne nouvelle, dans un fichier temporaire renommé.

    Ce que la construction vérifie, avant de prolonger l'historique :
    - la chaîne est intacte, et aucun jugement n'y figure deux fois avec un contenu différent ;
    - l'état que donne le manifeste de la construction précédente (historique/3) est dans la chaîne, au numéro dit : sinon
      l'historique a été tronqué ou réécrit ;
    - chaque jugement de l'historique figure dans la configuration, tel quel (valider.pl, option historique/1) ;
    - un historique déclaré mais absent est une violation primaire INV-J1 : il n'est créé que sur demande explicite.  */
:- module(k_historique, [ lire_historique/3,         % +Fichier, -Blocs, -Violations
                          jugements_de_l_historique/2,   % +Blocs, -Jugements
                          etat_de_l_historique/3,    % +Blocs, -Empreinte, -Nombre
                          controler_etat_precedent/5, % +Fichier, +Blocs, +ManifestePrecedent, -Violations, -Anomalies
                          controler_ancre/4,         % +Fichier, +Blocs, +Ancre, -Violations
                          verifier_etat_nomme/4,     % +Fichier, +Etat, +N, -Blocs   (lève : le chargeur)
                          ajouter_a_l_historique/3,  % +Fichier, +Blocs, +JugementsNouveaux
                          creer_l_historique/2       % +Fichier, +Jugements
                        ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(filesex)).
:- use_module(library(error)).
:- use_module(flux).
:- use_module(format_k).
:- use_module(lire_k).

%!  lire_historique(+Fichier, -Blocs, -Violations)
%   Les blocs sont ajout(N, Precedente, Jugements, Empreinte). La lecture est la lecture sûre de K ; une chaîne qui ne se
%   vérifie pas est une violation primaire INV-J1 (les blocs lus restent rendus, pour que le reste de la construction les voie).
lire_historique(Fichier, Blocs, Violations) :-
    lire_fichier_k(Fichier, chaine, Blocs), retirer_fichier_lu(Fichier),
    findall(V, violation_de_chaine(Fichier, Blocs, V), Violations).

violation_de_chaine(Fichier, Blocs, violation('INV-J1', primaire, historique(Fichier), Detail)) :-
    (   Blocs == [] -> Detail = historique_vide
    ;   chaine_rompue(Blocs, Detail)
    ;   jugement_modifie_dans_la_chaine(Blocs, Detail)
    ).

chaine_rompue(Blocs, chaine_rompue(N, Raison)) :-
    nth1(I, Blocs, ajout(N, Prec, Js, H)),
    (   N =\= I -> Raison = numero_attendu(I)
    ;   I =:= 1, Prec \== origine -> Raison = premier_ajout_sans_origine
    ;   I > 1, J is I - 1, nth1(J, Blocs, ajout(_, _, _, HPrec)), Prec \== HPrec -> Raison = precedente_differente
    ;   empreinte_ajout(Prec, Js, Calc), Calc \== H -> Raison = empreinte_recalculee_differente
    ).

jugement_modifie_dans_la_chaine(Blocs, jugement_modifie(Id)) :-
    findall(J, ( member(ajout(_, _, Js, _), Blocs), member(J, Js) ), Tous),
    member(J1, Tous), J1 = jugement(Id, _, _, _, _, _, _, _, _, _),
    member(J2, Tous), J2 = jugement(Id, _, _, _, _, _, _, _, _, _), J1 \== J2, !.

jugements_de_l_historique(Blocs, Jugements) :-
    findall(J, ( member(ajout(_, _, Js, _), Blocs), member(J, Js) ), J0), list_to_set(J0, Jugements).

etat_de_l_historique([], origine, 0) :- !.
etat_de_l_historique(Blocs, H, N) :- last(Blocs, ajout(N, _, _, H)).

%!  controler_etat_precedent(+Fichier, +Blocs, +Manifeste, -Violations, -Anomalies)
%   Le manifeste de la construction précédente dit l'état de l'historique tel qu'il l'a laissé : cet état doit être dans la chaîne.
controler_etat_precedent(Fichier, Blocs, Man, Violations, Anomalies) :-
    (   Man == aucun
    ->  Violations = [], Anomalies = [anomalie(construire, historique_sans_manifeste_precedent, 'pas de manifeste precedent : l etat de l historique ne peut pas etre compare')]
    ;   memberchk(historique(F, Etat, N), Man), F == Fichier
    ->  (   memberchk(ajout(N, _, _, Etat), Blocs)
        ->  Violations = [], Anomalies = []
        ;   Violations = [violation('INV-J1', primaire, historique(Fichier), etat_du_manifeste_absent_de_la_chaine(N, Etat))],
            Anomalies = []
        )
    ;   Violations = [],
        Anomalies = [anomalie(construire, historique_sans_etat_precedent, 'le manifeste precedent ne dit rien de cet historique : premier controle')]
    ).

%!  controler_ancre(+Fichier, +Blocs, +Ancre, -Violations)
%   Ancres : la liste des ancre(N, Empreinte) déclarées par la configuration (dans le dépôt). La chaîne doit contenir ce bloc à ce rang :
%   une troncature ou une réécriture se voit donc, même quand la sortie (et son manifeste) a été vidée.
% sans ancre : admis (en anomalie, à l'initialisation) tant que la chaîne est vide ; dès qu'elle a un bloc, c'est une violation (§ 6.3)
controler_ancre(_, [], [], []) :- !.
controler_ancre(Fichier, _, [], [violation('INV-J1', primaire, historique(Fichier), historique_sans_ancre)]) :- !.
controler_ancre(Fichier, Blocs, Ancres, Violations) :-          % toutes les ancres déclarées doivent tenir
    findall(violation('INV-J1', primaire, historique(Fichier), ancre_absente_de_la_chaine(N, E)),
            ( member(ancre(N, E), Ancres), \+ memberchk(ajout(N, _, _, E), Blocs) ),
            Violations).

%!  verifier_etat_nomme(+Fichier, +Etat, +N, -Blocs)
%   Pour le chargeur : relit la chaîne, la vérifie, et exige que le bloc N ait l'empreinte Etat que le manifeste nomme.
verifier_etat_nomme(Fichier, Etat, N, Blocs) :-
    (   exists_file(Fichier) -> true
    ;   throw(error(k_lecture('INV-J1', historique(Fichier), historique_absent), _)) ),
    lire_historique(Fichier, Blocs, Vs),
    (   Vs = [violation(_, _, _, Detail)|_] -> throw(error(k_lecture('INV-J1', historique(Fichier), Detail), _)) ; true ),
    (   memberchk(ajout(N, _, _, Etat), Blocs) -> true
    ;   throw(error(k_lecture('INV-J1', historique(Fichier), etat_du_manifeste_absent_de_la_chaine(N, Etat)), _)) ).

%!  ajouter_a_l_historique(+Fichier, +Blocs, +Nouveaux)
%   Prolonge la chaîne d'un ajout. Les octets du fichier ne sont pas réécrits : ils sont recopiés, puis la ligne nouvelle.
ajouter_a_l_historique(_, _, []) :- !.
ajouter_a_l_historique(Fichier, Blocs, Nouveaux) :-
    must_be(list, Nouveaux),
    etat_de_l_historique(Blocs, Prec, N0), N is N0 + 1,
    empreinte_ajout(Prec, Nouveaux, H),
    atom_concat(Fichier, '.tmp', Tmp),
    copy_file(Fichier, Tmp),
    setup_call_cleanup(open(Tmp, append, Out, [encoding(utf8)]),
                       ecrire_terme(Out, ajout(N, Prec, Nouveaux, H)),
                       close(Out)),
    rename_file(Tmp, Fichier).

%!  creer_l_historique(+Fichier, +Jugements)  La création est explicite (`--initialiser-historique`), jamais implicite.
creer_l_historique(Fichier, Jugements) :-
    (   exists_file(Fichier) -> throw(error(k_lecture('INV-J1', historique(Fichier), existe_deja), _)) ; true ),
    file_directory_name(Fichier, Dir), make_directory_path(Dir),
    empreinte_ajout(origine, Jugements, H),
    atom_concat(Fichier, '.tmp', Tmp),
    setup_call_cleanup(open(Tmp, write, Out, [encoding(utf8)]),
                       ecrire_terme(Out, ajout(1, origine, Jugements, H)), close(Out)),
    rename_file(Tmp, Fichier).
