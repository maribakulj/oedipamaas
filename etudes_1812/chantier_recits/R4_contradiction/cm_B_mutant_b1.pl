:- encoding(utf8).
/*  Chantier R, R4a, architecture B (désignation de sujet comme hypothèse abductive nommée) : esquisse, non chargée
    par le moteur. Couche externe au noyau : elle lit les sorties du noyau (preuves des schémas, monde figuré) et le
    monde documentaire ; elle écrit seulement sortie_abd. Démonstration : LANG=C.UTF-8 swipl -q -g demo -t halt esquisse_B_abduction.pl

    Règles (FONDEMENTS_SEMANTIQUES § 5) : une explication explique des OBSERVATIONS (assertions du monde figuré), non la
    requête ; ses concurrentes sont calculées et gardées ; les coûts sont fixés à l'avance par sorte ; la requête est
    évaluée après. Ajouts propres à B : B-1 le titre n'est jamais une observation à expliquer qui suffise seule ; B-2 la
    nature `identification_iconographique` est fixée à la naissance (règle de conservation) ; B-3 aucune sortie de B
    n'est lue par le noyau ni par le canal de figure ; B-4 rien n'est retiré par le rang.
*/
:- module(cm_B_mutant_b1, [demo/0]).
% MUTANT (semantic-auditor, R4b) : mode B1 « ancré » réalisé par un filtre sur les candidats (seuls les épisodes que
% désigne le titre). Copie de esquisse_B_abduction.pl ; seule la clause explication/6 change.
indice_designe(Doc, E) :- indice_titre(Doc, E).

% observation(Doc, Id, Atome) : assertions (affirme, represente) du graphe figuré, telles que le noyau les lit.
observation(d6, o1, bourreaux(x)).
observation(d6, o2, dresser(x, c)).
observation(d6, o3, cordes(r)).
observation(d6, o4, cloue(j, c)).

% schema(Episode, Source, ObservationsCouvertes) : obtenu en évaluant sur le graphe figuré le schéma anonyme de
% l'épisode (architecture A, ou base N de l'architecture C). Ici, le résultat de cette évaluation, posé à la main.
schema_couvre(e_crucifixion,    src(iconclass_compile), [o4]).
schema_couvre(e_erection_croix, src(iconclass_compile), [o1, o2, o3, o4]).

% Indice documentaire : l'épisode que désigne le titre (sortie de A). Il ordonne ; il n'exclut rien.
indice_titre(d6, e_crucifixion).

% Coûts fixés à l'avance par sorte (DÉCISION, § 8 Q-R7) : une identification coûte 3 ; chaque observation laissée
% inexpliquée coûte 1. L'indice du titre n'entre pas dans le coût (il n'est pas une observation) : il départage.
cout_identification(3).

explication(Doc, E, h(identification_iconographique, episode(E)), Expl, NonExpl, Cout) :-
    schema_couvre(E, _, Expl), indice_designe(Doc, E),   % MUTANT : filtre B1
    Expl \== [],
    findall(O, ( observation(Doc, O, _), \+ memberchk(O, Expl) ), NonExpl),
    cout_identification(C0), length(NonExpl, N), Cout is C0 + N.

% Admissibilité : l'explication ne contredit aucune assertion de l'auteur (y compris par une négation de K). Ici, un
% bouchon : aucune négation dans l'exemple.
admissible(_Doc, _E).

% identification(Doc, E, Statut, Hypotheses, Expliquees, Cout, Rang) : TOUTES les explications admissibles, ordonnées.
identifications(Doc, Liste) :-
    findall(k(Cout, Titre)-id(E, Expl, NonExpl, Cout, Titre),
            ( explication(Doc, E, _, Expl, NonExpl, Cout), admissible(Doc, E),
              ( indice_titre(Doc, E) -> Titre = 0 ; Titre = 1 ) ),
            KL),
    keysort(KL, Tri), pairs_values(Tri, Ordonne),
    numerote(Ordonne, 1, Doc, Liste).

numerote([], _, _, []).
numerote([id(E, X, NX, C, T)|R], I, Doc,
         [identification(Doc, E, conditionnel,
                         [h(identification_iconographique, episode(E)), h(inventaire_non_exhaustif, episodes(table))],
                         explique(X), non_explique(NX), cout(C), indice_titre(T), rang(I))|R2]) :-
    I1 is I + 1, numerote(R, I1, Doc, R2).

% Garanties vérifiables sur la sortie : G1 (aucun statut au-dessus de conditionnel), G7 (rien n'est retiré).
g1(Liste) :- forall(member(identification(_, _, S, H, _, _, _, _, _), Liste), ( S == conditionnel, H \== [] )).
g7(Doc, Liste) :-
    findall(E, ( explication(Doc, E, _, _, _, _), admissible(Doc, E) ), Es0), sort(Es0, Es),
    findall(E, member(identification(_, E, _, _, _, _, _, _, _), Liste), Ls0), sort(Ls0, Es).

demo :-
    identifications(d6, L),
    forall(member(I, L), (print(I), nl)),
    ( g1(L) -> format("G1 : tenue~n") ; format("G1 : VIOLÉE~n") ),
    ( g7(d6, L) -> format("G7 : tenue (toutes les explications admissibles sont rendues)~n") ; format("G7 : VIOLÉE~n") ).
