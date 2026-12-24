/*  L'appariement forcé de deux côtés (docs/ETAPE2_SENS_LIBELLES.md, § 4.2) : les arêtes « vitales » d'un graphe biparti, celles
    qui appartiennent à TOUT couplage maximum (décomposition de Dulmage-Mendelsohn). Module générique ; un seul module
    d'appariement pour les étapes qui en ont besoin (§ 9).

    Les graphes sont petits (les occurrences d'un texte court) : la définition est calculée telle quelle, une arête e est
    vitale si et seulement si la taille d'un couplage maximum de E \ {e} est inférieure à celle de E. Le résultat ne dépend
    pas de l'ordre des arêtes.

    aretes_vitales(+Aretes, -Vitales)     Aretes : [U-V], U du premier côté, V du second (les deux côtés sont distincts même si
                                          des termes s'y répètent) ; Vitales : triées
    taille_couplage_maximum(+Aretes, -N)  */
:- module(typage_appariement, [ aretes_vitales/2, taille_couplage_maximum/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(error)).
:- use_module(library(pairs)).

aretes_vitales(Aretes0, Vitales) :-
    must_be(list, Aretes0), sort(Aretes0, Aretes),
    taille_couplage_maximum(Aretes, N),
    include({Aretes, N}/[E]>>( selectchk(E, Aretes, Reste), taille_couplage_maximum(Reste, M), M < N ), Aretes, Vitales).

taille_couplage_maximum(Aretes0, N) :-
    must_be(list, Aretes0), sort(Aretes0, Aretes),
    group_pairs_by_key(Aretes, G), list_to_assoc(G, Voisins),
    pairs_keys(G, Us),
    empty_assoc(M0),
    foldl(augmenter(Voisins), Us, M0-0, _-N).

% couplage maximum par chemins augmentants (Kuhn) ; M : assoc V -> U
augmenter(Voisins, U, M0-N0, M-N) :-
    empty_assoc(Vus),
    chemin(Voisins, U, M0, Vus, _, Trouve, M1),
    ( Trouve == oui -> M = M1, N is N0 + 1 ; M = M0, N = N0 ).

chemin(Voisins, U, M0, Vus0, Vus, Trouve, M) :-
    get_assoc(U, Voisins, Vs),
    essayer(Vs, Voisins, U, M0, Vus0, Vus, Trouve, M).

essayer([], _, _, M, Vus, Vus, non, M).
essayer([V|Vs], Voisins, U, M0, Vus0, Vus, Trouve, M) :-
    (   get_assoc(V, Vus0, _)
    ->  essayer(Vs, Voisins, U, M0, Vus0, Vus, Trouve, M)
    ;   put_assoc(V, Vus0, x, Vus1),
        (   get_assoc(V, M0, U2)
        ->  chemin(Voisins, U2, M0, Vus1, Vus2, T2, M2),
            ( T2 == oui -> put_assoc(V, M2, U, M), Trouve = oui, Vus = Vus2
            ; essayer(Vs, Voisins, U, M0, Vus2, Vus, Trouve, M) )
        ;   put_assoc(V, M0, U, M), Trouve = oui, Vus = Vus1
        )
    ).
