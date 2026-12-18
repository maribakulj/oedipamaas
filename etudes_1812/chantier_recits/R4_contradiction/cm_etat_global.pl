:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèle O-NI5 : un graphe de dépendance des prédicats propre
    (condition S de § 2.3 vraie, « théorème de découpage » applicable au programme pur) n'empêche pas l'interférence
    dans un programme Prolog qui a un état global et une échéance.

    Modèle jouet du noyau (satisfaction.pl, en-tête : « tables de K partagées d'un document à l'autre (session) » ;
    une échéance par document ; F-27, NOYAU 0.4 § 3.4 (b)) : une consultation de K coûte 3 pas si la table est froide,
    1 pas si elle est chaude ; le calcul de figure d'un document a une échéance de 6 pas.
    La couche aval `cmp` consulte les mêmes clés de K (schémas anonymes). Elle tourne APRÈS la figure de son document
    (S3 respectée au sens de PROPOSITIONS § 2.3), mais AVANT la figure du document suivant d'un lot.

    Le contrôle statique (accessibilité dans le graphe d'appel, calculé ici sur les clauses mêmes) ne trouve aucun
    chemin de fig vers cmp. Pourtant la sortie de figure de d2 change selon que cmp(d1) a tourné.

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_etat_global.pl
*/
:- module(cm_etat_global, [principal/0]).
:- dynamic table_k/1.

cles_doc(d1, [homme]).
cles_doc(d2, [homme, couteau, ange]).
cles_schema(d1, [couteau, ange]).   % schéma anonyme de la phase désignée par le titre de d1

consulter(Cle, Cout) :- ( table_k(Cle) -> Cout = 1 ; assertz(table_k(Cle)), Cout = 3 ).

% Le canal de figure : il ne lit que la description (ses clés) et K.
fig(Doc, Statut) :-
    cles_doc(Doc, Cs),
    foldl([C, T0, T]>>(consulter(C, X), T is T0 + X), Cs, 0, Temps),
    ( Temps =< 6 -> Statut = complet(Temps) ; Statut = incomplet(Temps) ).

% La couche aval : comparaison par schéma anonyme, sur les mêmes clés de K.
cmp(Doc) :- cles_schema(Doc, Cs), forall(member(C, Cs), consulter(C, _)).

% Graphe d'appel statique des clauses du module (S : la tête fig n'atteint que fig, cles_doc, consulter, table_k).
appelle(P, Q) :-
    member(P, [fig/2, cmp/1, consulter/2, cles_doc/2, cles_schema/2]),
    P = N/A, functor(H, N, A), clause(cm_etat_global:H, B),
    sous_but(B, G), callable(G), functor(G, QN, QA), Q = QN/QA,
    memberchk(Q, [fig/2, cmp/1, consulter/2, cles_doc/2, cles_schema/2, table_k/1]).
sous_but(B, B).
sous_but((A, B), G) :- ( sous_but(A, G) ; sous_but(B, G) ).
sous_but((A -> B ; C), G) :- ( sous_but(A, G) ; sous_but(B, G) ; sous_but(C, G) ).
sous_but((A ; B), G) :- ( sous_but(A, G) ; sous_but(B, G) ).
sous_but(forall(A, B), G) :- ( sous_but(A, G) ; sous_but(B, G) ).
sous_but(foldl(F, _, _, _), G) :- F = [_, _, _]>>Corps, sous_but(Corps, G).
accessible(P, Q) :- acc(P, Q, [P]).
acc(P, Q, _) :- appelle(P, Q).
acc(P, Q, Vus) :- appelle(P, R), \+ memberchk(R, Vus), acc(R, Q, [R|Vus]).

lot(AvecCmp, S2) :-
    retractall(table_k(_)),
    fig(d1, _), ( AvecCmp == oui -> cmp(d1) ; true ),
    fig(d2, S2).

principal :-
    ( accessible(fig/2, cmp/1) -> Acc = oui ; Acc = non ),
    format("O-NI5  graphe d'appel : fig atteint cmp ? ~w (condition S tenue)~n", [Acc]),
    lot(non, SansCmp), lot(oui, AvecCmp),
    format("       lot (d1, d2), couches aval inactives : fig(d2) = ~w ; couches aval actives : fig(d2) = ~w~n", [SansCmp, AvecCmp]),
    format("       => Π_fig(d2) dépend de l'exécution d'autres documents et des couches aval, sans arête dans le graphe.~n"),
    format("       (sens inverse aussi possible : une couche aval qui VIDE ou SATURE les tables, ou consomme l'échéance.)~n").
