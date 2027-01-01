/*  L'identité des entités dans l'approbation d'une famille (protocole 1.10 ; arbitrages de la propriétaire du 31/12, Q-P1 ;
    docs/INTEGRATION_NOYAU.md, « Protocole 1.10 »). Indépendant de K et d'Iconclass : il ne lit que la forme des requêtes
    (docs/NOYAU.md, § 3) et des preuves (preuve/6).

    Une sélection prend tous les enfants d'un « et », un enfant d'un « ou ». Deux variables de référent X et Y différentes, présentes dans
    des atomes d'une même sélection S, sont « identiques » si les meme/2 de S les relient (fermeture réflexive, symétrique, transitive),
    « distinctes » si S a distincts(X', Y') ou distincts(Y', X') avec X' identique à X et Y' identique à Y, « libres » sinon. Une paire est
    libre dans la requête si elle l'est dans au moins une sélection. Les variables d'événement (premier argument de evenement/2 et role/3)
    n'ont pas de paire. Une paire libre est « coargumentale » si, dans une sélection où elle est libre, un même événement a pour rôles
    X' identique à X et Y' identique à Y (role(E,_,X'), role(E,_,Y') ; les événements n'ont pas de coréférence), sinon « simple ».

    paires_libres(+Formule, -Paires)            la liste triée des paire(X, Y, Nature), X @< Y, X et Y des variables v(_) de la formule ;
                                                Formule doit être bien formée (requetes:bien_formee/2), sinon une erreur
    paires_libres_de_signature(+Sig, -Paires)   la même chose sur la forme écrite d'une signature : X et Y sont les variables v1, v2…
                                                (atomes) ; une chaîne qui n'est pas une signature canonique : domain_error
    deux_evenements_dans_une_selection(+Sig)    une sélection de la signature porte deux variables d'événement non identifiées par meme/2
                                                (W3 : la famille n'est approuvable sous aucun régime)
    preuve_dans_le_regime(+Regime, +Formule, +Preuve)
                                                Regime : sans_objet | coreference_comprise (toute preuve y est) | classes_distinctes (pour
                                                chaque paire libre dont les deux variables sont liées par la substitution de la preuve et
                                                présentes dans un atome de la sélection prouvée, les deux valeurs, représentants de
                                                classe, diffèrent)
    identites_de_preuve(+Paires, +Preuve, -Identites)
                                                les paires (de paires_libres/2) liées par la preuve : identite(X, Y, Nature, meme |
                                                differentes), dans l'ordre des paires

    Les sélections ne sont pas énumérées : la formule est réduite en « profils » (variables, meme, distincts, rôles), dédoublonnés à
    chaque « et » et « ou ». Au-delà de selections_max/1 profils, une erreur resource_error, jamais un résultat partiel.
*/
:- module(identite_famille, [ paires_libres/2, paires_libres_de_signature/2, deux_evenements_dans_une_selection/1,
                              preuve_dans_le_regime/3, identites_de_preuve/3 ]).
:- encoding(utf8).
:- use_module(option_fermee).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(requetes, []).
:- use_module(signature_famille, [signature_valide/1]).

selections_max(100000).

paires_libres(Formule, Paires) :-
    must_be(nonvar, Formule),
    requetes:bien_formee(requete(identite, Formule), Es),
    (   Es == [] -> true
    ;   throw(error(requete_mal_formee(identite, Es), context(identite_famille:paires_libres/2, _)))
    ),
    paires_de_formule(Formule, Paires).

paires_libres_de_signature(Sig, Paires) :-
    must_be(string, Sig),
    ( signature_valide(Sig) -> true ; domain_error(signature_de_famille, Sig) ),
    paires_d_une_signature(Sig, Paires).

% la politique est relue à chaque statut : chaque signature n'est analysée qu'une fois par fil
:- table paires_d_une_signature/2.
paires_d_une_signature(Sig, Paires) :-
    term_string(signature(_, Formule), Sig),
    paires_de_formule(Formule, Paires).

deux_evenements_dans_une_selection(Sig) :-
    must_be(string, Sig),
    ( signature_valide(Sig) -> true ; domain_error(signature_de_famille, Sig) ),
    evenements_multiples(Sig, Reponse),
    Reponse == oui.
:- table evenements_multiples/2.
evenements_multiples(Sig, Reponse) :-
    term_string(signature(_, F), Sig),
    evenements(F, Evs0), sort(Evs0, Evs),
    profils(F, Profils),
    (   member(p(Vars, Meme, _, _), Profils),
        ord_intersection(Vars, Evs, Presents),
        maplist(classe(Meme), Presents, Classes), sort(Classes, [_, _|_])
    ->  Reponse = oui
    ;   Reponse = non
    ).

% --- Les profils des sélections -------------------------------------------------------------------------------------------

% paires_de_formule(+Formule, -Paires) : les variables sont les arguments des atomes, quelle que soit leur écriture (v(x) d'une requête,
% v1 d'une signature)
paires_de_formule(F, Paires) :-
    evenements(F, Evs0), sort(Evs0, Evs),
    profils(F, Profils),
    findall(X-Y-N, ( member(P, Profils), paire_libre_du_profil(Evs, P, X, Y, N) ), Trouvees0),
    sort(Trouvees0, Trouvees),
    findall(X-Y, member(X-Y-_, Trouvees), XYs0), sort(XYs0, XYs),
    maplist(nature_de_la_paire(Trouvees), XYs, Paires).

nature_de_la_paire(Trouvees, X-Y, paire(X, Y, N)) :-
    ( memberchk(X-Y-coargumentale, Trouvees) -> N = coargumentale ; N = simple ).

evenements(F, Evs) :- findall(E, evenement_de(F, E), Evs).
evenement_de(et(Fs), E) :- !, member(F, Fs), evenement_de(F, E).
evenement_de(ou(Fs), E) :- !, member(F, Fs), evenement_de(F, E).
evenement_de(relationnelle(_, _, _, Fs), E) :- !, member(F, Fs), evenement_de(F, E).
evenement_de(evenement(E, _), E).
evenement_de(role(E, _, _), E).

% profils(+Formule, -Profils) : triés, sans doublon ; p(Variables, Meme, Distincts, Roles)
profils(et(Fs), Ps) :- !, foldl(conjoindre, Fs, [p([], [], [], [])], Ps).
profils(ou(Fs), Ps) :- !,
    maplist(profils, Fs, Listes),
    append(Listes, Ps0), sort(Ps0, Ps),
    borner(Ps).
profils(relationnelle(_, _, _, Fs), Ps) :- !, profils(et(Fs), Ps).          % la branche relationnelle (PR 132) : une conjonction d'atomes ordinaires
profils(A, [P]) :- profil_d_atome(A, P).

conjoindre(F, Ps0, Ps) :-
    profils(F, Qs),
    length(Ps0, N0), length(Qs, N1),
    selections_max(Max),
    ( N0 * N1 =< Max -> true ; trop_de_selections ),
    findall(R, ( member(P, Ps0), member(Q, Qs), unir(P, Q, R) ), Rs),
    sort(Rs, Ps).

borner(Ps) :- length(Ps, N), selections_max(Max), ( N =< Max -> true ; trop_de_selections ).
trop_de_selections :-
    throw(error(resource_error(selections_de_la_requete), context(identite_famille:paires_libres/2, 'trop de sélections distinctes'))).

unir(p(V1, M1, D1, R1), p(V2, M2, D2, R2), p(V, M, D, R)) :-
    ord_union(V1, V2, V), ord_union(M1, M2, M), ord_union(D1, D2, D), ord_union(R1, R2, R).

% les variables « présentes » sont celles des atomes : celles d'une contrainte ne comptent pas
profil_d_atome(type(X, _), p([X], [], [], [])) :- !.
profil_d_atome(nom(X, _), p([X], [], [], [])) :- !.
profil_d_atome(propriete(X, _), p([X], [], [], [])) :- !.
profil_d_atome(evenement(E, _), p([E], [], [], [])) :- !.
profil_d_atome(role(E, _, X), p(Vs, [], [], [E-X])) :- !, sort([E, X], Vs).
profil_d_atome(relation(X, _, Y), p(Vs, [], [], [])) :- !, sort([X, Y], Vs).
profil_d_atome(genre(_), p([], [], [], [])) :- !.
profil_d_atome(meme(X, Y), p([], [X-Y], [], [])) :- !.
profil_d_atome(distincts(X, Y), p([], [], [X-Y], [])) :- !.
profil_d_atome(nombre(_, _), p([], [], [], [])) :- !.
profil_d_atome(A, _) :- domain_error(atome_de_requete, A).

paire_libre_du_profil(Evs, p(Vars, Meme, Dist, Roles), X, Y, Nature) :-
    ord_subtract(Vars, Evs, Refs),
    member(X, Refs), member(Y, Refs), X @< Y,
    classe(Meme, X, Cx), classe(Meme, Y, Cy), Cx \== Cy,
    \+ ( member(A-B, Dist), classe(Meme, A, Ca), classe(Meme, B, Cb), ( Ca-Cb == Cx-Cy ; Ca-Cb == Cy-Cx ) ),
    (   member(E-X1, Roles), classe(Meme, X1, C1), C1 == Cx, member(E2-Y1, Roles), E2 == E, classe(Meme, Y1, C2), C2 == Cy
    ->  Nature = coargumentale
    ;   Nature = simple
    ).

% classe(+Meme, +V, -Representant) : le plus petit élément de la composante de V
classe(Meme, V, C) :- composante(Meme, [V], [V], Vs), min_member(C, Vs).
composante(_, [], Vus, Vus).
composante(Meme, [X|Xs], Vus, C) :-
    findall(Y, ( ( member(A-Y, Meme), A == X ; member(Y-B, Meme), B == X ), \+ memberchk(Y, Vus) ), Ys0),
    sort(Ys0, Ys),
    append(Vus, Ys, Vus1), append(Xs, Ys, Xs1),
    composante(Meme, Xs1, Vus1, C).

% --- Les preuves --------------------------------------------------------------------------------------------------------------

preuve_dans_le_regime(Regime, Formule, Preuve) :-
    parmi([sans_objet, classes_distinctes, coreference_comprise], Regime),
    (   Regime == classes_distinctes
    ->  paires_libres(Formule, Paires),
        identites_de_preuve(Paires, Preuve, Is),
        \+ memberchk(identite(_, _, _, meme), Is)
    ;   true
    ).

identites_de_preuve(Paires, Preuve, Identites) :-
    must_be(list, Paires),
    (   Preuve = preuve(_, _, _, Sigma, Js, _) -> true ; domain_error(preuve_du_noyau, Preuve) ),
    variables_prouvees(Js, Presentes),
    findall(identite(X, Y, N, Classes),
            ( member(paire(X, Y, N), Paires),
              memberchk(X, Presentes), memberchk(Y, Presentes),
              memberchk(X-A, Sigma), memberchk(Y-B, Sigma),
              ( A == B -> Classes = meme ; Classes = differentes ) ),
            Identites).

% les variables des atomes (hors contraintes) de la sélection prouvée
variables_prouvees(Js, Vs) :-
    findall(V, ( member(j(_, A, Appui), Js), Appui \= contrainte(_), requetes:variables(A, Va), member(V, Va) ), Vs0),
    sort(Vs0, Vs).
