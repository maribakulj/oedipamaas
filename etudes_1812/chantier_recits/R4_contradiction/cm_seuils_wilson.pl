:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). O-X3 et O-X6 : les seuils de X3 et X6 dépendent d'abord de n.

    X3 : « borne basse de la précision des `designe` ≥ 0,8 » (Wilson 95 %).
    X6 : B2 « arrêt si la borne haute de la précision contre codes_sujet est < 0,5 ».
    Le développement a 45 entrées `codes_sujet` (32 cas) : n est petit et inconnu d'avance.

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_seuils_wilson.pl
*/
:- module(cm_seuils_wilson, [principal/0]).

wilson(K, N, Bas, Haut) :-
    Z = 1.959964, P is K / N, Z2 is Z*Z,
    C is (P + Z2/(2*N)) / (1 + Z2/N),
    M is Z * sqrt(P*(1-P)/N + Z2/(4*N*N)) / (1 + Z2/N),
    Bas is C - M, Haut is C + M.

principal :-
    format("O-X3  plus petit n tel qu'une table PARFAITE (n/n) passe le seuil 0,8 :~n"),
    ( between(1, 100, N0), wilson(N0, N0, B0, _), B0 >= 0.8 -> format("  n = ~w (borne basse ~4f)~n", [N0, B0]) ; true ),
    forall(member(K/N, [10/10, 15/15, 19/20, 28/30, 40/45]),
           ( wilson(K, N, B2, _), ( B2 >= 0.8 -> V = passe ; V = echoue ), format("  ~w/~w : borne basse ~4f -> ~w~n", [K, N, B2, V]) )),
    format("O-X6  B2 continue tant que la borne haute ≥ 0,5 :~n"),
    forall(member(K/N, [0/5, 1/5, 1/8, 2/10, 3/15, 4/25]),
           ( wilson(K, N, _, H), P is K/N, ( H < 0.5 -> V = arret ; V = continue ), format("  ~w/~w (précision ~3f) : borne haute ~4f -> ~w~n", [K, N, P, H, V]) )).
