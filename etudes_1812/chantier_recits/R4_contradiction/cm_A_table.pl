:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèles O-A1 et O-A2 sur la table de désignation de A.

    O-A1 (couverture, hypothèse cachée « les titres sont des formes canoniques ») : la normalisation déclarée de
    l'esquisse (minuscules, parenthèse finale et point final retirés) appliquée à des formes courantes, dont l'exemple
    MÊME du PLAN du chantier (« Le Sacrifice d'Isaac par Abraham ») et l'apostrophe typographique U+2019 (celle de la
    LSG 1910 téléchargée : « l’ange », Gn 22,11).
    O-A2 (G1/G2 : hypothèse nécessaire supprimée) : un usage métaphorique du même titre reçoit `designe`, sans hypothèse ;
    or le guide (GUIDE_ANNOTATION.md, R3) dit qu'au niveau `designation_recit` une lecture métaphorique est `faux`.
    La table ne peut pas savoir si l'usage est conventionnel : `designe` inconditionnel supprime l'hypothèse
    « usage conventionnel du titre ».

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_A_table.pl
*/
:- module(cm_A_table, [principal/0]).
:- use_module('/home/user/donnees/etudes/chantier_recits/R4_architectures/esquisse_A_mondes_documentaire.pl').

% Même définition que designe_recit/4 de l'esquisse, appliquée à une forme quelconque (prédicats internes du module).
designe_forme(Forme, L, E-Statut) :-
    esquisse_A:normalise(Forme, Fn),
    esquisse_A:designation(Fn, L, E, _Src, Meth, St),
    esquisse_A:statut_doc(St, Meth, Statut).
resultat(Forme, L, R) :- ( findall(X, designe_forme(Forme, L, X), Xs), Xs \== [] -> R = Xs ; R = non_resolu ).

forme("Le Sacrifice d'Isaac", fr, 'forme de la table').
forme("Le Sacrifice d'Isaac par Abraham", fr, 'exemple du PLAN.md du chantier').
forme("Le Sacrifice d\u2019Isaac", fr, 'apostrophe typographique U+2019').
forme("Le Sacrifice d'Abraham", fr, 'nom français usuel du même épisode').
forme("Sacrifice d'Isaac", fr, 'sans article').
forme("Le Sacrifice d'Isaac, vers 1603", fr, 'titre de catalogue avec date').
forme("The Sacrifice of Isaac.", en, 'forme de la table, point final').
forme("Isaac's Sacrifice", en, 'génitif saxon').
forme("The Binding of Isaac", en, 'alias Wikidata avec article').

principal :-
    format("O-A1  couverture de la normalisation déclarée :~n"),
    forall(forme(F, L, Note), ( resultat(F, L, R), format("  ~w (~w) : ~w~n", [F, Note, R]) )),
    format("O-A2  même forme, usage métaphorique (photographie de 1916 d'un soldat qui part au front, titrée par l'auteur~n"),
    format("      « Le Sacrifice d'Isaac ») : l'entrée de la table ne voit que la forme.~n"),
    resultat("Le Sacrifice d'Isaac", fr, R2),
    format("      résultat : ~w, sans hypothèse ; le guide (R3) attend `faux` au niveau designation_recit.~n", [R2]).
