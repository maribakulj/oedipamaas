:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèle O-D4 : R-PROJ peut faire MONTER un statut.

    PROPOSITIONS § 3.3 : « R-PROJ ne crée aucun appui ; elle en retire, comme R-ANT. Le statut d'une requête peut donc
    baisser, de conditionnel à inconnue, jamais monter. […] C'est le même invariant que R-ANT. »
    Or l'invariant écrit de R-ANT (docs/ASSERTIONS.md, « L'antériorité ») dit le contraire : « Le statut peut donc passer
    de `contradictoire` à un autre statut : « The woman, not having danced, dances » est `etablie` ».
    Retirer un appui NÉGATIF fait passer B à V. R-PROJ « retire aussi l'appui négatif d'un événement projeté nié »
    (§ 3.3) : même effet.

    Modèle de Belnap jouet (comme contre_modeles.pl) ; le noyau ne compte que la modalité `affirme`
    (satisfaction.pl:207-208, qualifie/5).
    Exemple : « Le bourreau lève l'épée pour ne pas tuer l'enfant d'un coup ; à droite, il tue l'enfant. »
    (déclencheur R-PROJ de l'esquisse : rproj_declencheur(fr, pour, advcl) ; « ne pas tuer » nié par verbe_nie,
    interpretation.pl:506).

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_rproj.pl
*/
:- module(cm_rproj, [principal/0]).

% a(Id, Signe, Atome, Modalite)
avant([ a(v1, neg, tuer(bourreau, enfant), affirme),      % « pour ne pas tuer » : lu nié, affirmé (état actuel)
        a(v2, pos, tuer(bourreau, enfant), affirme) ]).   % « il tue l'enfant »

% R-PROJ : l'événement sous « pour » (advcl) passe en modalité projete ; aucune polarité n'est changée.
rproj(a(v1, S, A, _), a(v1, S, A, projete)) :- !.
rproj(X, X).

belnap(Base, A, V) :-
    ( memberchk(a(_, pos, A, affirme), Base) -> P = 1 ; P = 0 ),
    ( memberchk(a(_, neg, A, affirme), Base) -> N = 1 ; N = 0 ),
    valeur(P, N, V).
valeur(1, 0, v). valeur(0, 1, f). valeur(1, 1, b). valeur(0, 0, n).
statut(v, satisfaite).  statut(b, contradictoire).  statut(f, ecartee).  statut(n, inconnue).

principal :-
    avant(B0), maplist(rproj, B0, B1),
    belnap(B0, tuer(bourreau, enfant), V0), statut(V0, S0),
    belnap(B1, tuer(bourreau, enfant), V1), statut(V1, S1),
    format("O-D4  tuer(bourreau, enfant) : avant R-PROJ ~w (~w) ; après R-PROJ ~w (~w)~n", [V0, S0, V1, S1]),
    ( S0 == contradictoire, S1 == satisfaite
    -> format("      le statut MONTE : l'énoncé « jamais monter » de § 3.3 est faux (comme pour R-ANT, ASSERTIONS.md).~n")
    ;  true ).
