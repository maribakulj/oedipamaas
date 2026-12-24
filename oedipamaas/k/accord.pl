:- encoding(utf8).
/*  L'attestation d'une assertion lexicale par l'accord de deux témoins indépendants (docs/ATTESTATION_ACCORD.md, version
    « accord_0_1 »). Décisions de la propriétaire du 24/12/2026 : un lien lexical est attesté quand deux ressources
    indépendantes s'accordent, sinon le moteur s'abstient ; l'indépendance doit être définie, y compris par les dérivations
    indirectes ; la provenance distingue les assertions originales, dérivées, automatiques, validées indépendamment et les
    contradictions ; l'accord est une condition d'attestation, jamais une garantie de vérité.

    CE MODULE NE LIT ET N'ÉCRIT RIEN, et ne connaît aucune ressource par son nom : il reçoit des faits et rend des classes.
    Rien d'Iconclass ici ; les témoins sont construits ailleurs (outils/k/attester_accord.pl, outils/k/temoins_iconclass.pl).

    LES NOTIONS.
    - Une assertion lexicale : (Langue, Clé, Concept) : « dans cette langue, le mot de cette clé peut désigner ce concept du pivot ».
    - Un témoin : une dérivation de l'assertion, temoin(Langue, Cle, Concept, Lignee, Nature, Preuve).
      Nature : `automatique` (la ressource a choisi le concept par une méthode qui choisit entre plusieurs possibles, et la
      dérivation n'est pas rejouable) ou `derivee` (le concept se déduit, sans choix, d'assertions originales : une
      équivalence de traduction écrite par des rédacteurs et l'inventaire du pivot ; voir determination/3).
    - Une lignée : l'ensemble des sources dont un témoin peut dériver, directement ou indirectement (déclaré, par témoin,
      avec sa justification, dans un fichier de lignées ; lignee(Temoin, Sources, Justification)).
    - Deux témoins sont INDÉPENDANTS quand leurs lignées sont disjointes. Une source commune, même partielle ou indirecte,
      suffit à les rendre dépendants : leur accord peut venir d'une seule assertion recopiée, ou d'une même méthode appliquée
      à la même source, et ne compte alors que pour un témoin. La lecture du pivot lui-même (l'inventaire de ses lemmes) est
      commune à toutes les dérivations ; c'est une ressource éditoriale lue, pas une source de témoignage (voir le document).
    - Une assertion est `validee_independamment` quand elle a deux témoins indépendants ; `temoins_dependants` quand elle a
      plusieurs témoins, tous dépendants deux à deux ; `temoin_unique` sinon.
    - Une divergence : une même assertion originale (un sens source et ses traductions) qui détermine plusieurs concepts.
      Elle ne fonde aucun témoin ; elle est rapportée comme contradiction (ou désaccord de granularité), jamais tranchée.

    Aucun flottant, aucun ordre de hachage : ensembles ordonnés, ordre standard des termes.  */
:- module(accord, [ version_accord/1, determination/3, independants/3, lignees_valides/1, statut_assertion/4,
                    assertions/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).

version_accord(accord_0_1).

%!  determination(+Mots, +Inventaire, -Resultat)
%   Mots : les formes (clés) d'une langue pivot qu'une même assertion originale donne pour équivalentes (les traductions d'un
%   même sens source, les termes d'un même concept d'un thésaurus, le libellé d'une même notice). Inventaire : assoc
%   clé -> ensemble ordonné des concepts du pivot qui ont ce lemme.
%   Le concept est DÉTERMINÉ par l'inventaire quand il n'y a pas de choix :
%     mono(W)         : W n'a qu'un concept dans le pivot ;
%     convergence(A,B) : deux formes distinctes A et B n'ont qu'un concept en commun.
%   D = l'ensemble des concepts ainsi déterminés. Resultat : determine(C, Justification) si D = {C} (la justification est la
%   première dans l'ordre standard) ; divergence(D) si D a plusieurs concepts ; indetermine si D est vide.
determination(Mots0, Inv, Resultat) :-
    must_be(list, Mots0),
    sort(Mots0, Mots),
    findall(C-mono(W), ( member(W, Mots), get_assoc(W, Inv, [C]) ), Ms),
    findall(C-convergence(A, B),
            ( append(_, [A|Reste], Mots), member(B, Reste),
              get_assoc(A, Inv, CA), get_assoc(B, Inv, CB), ord_intersection(CA, CB, [C]) ),
            Cs),
    append(Ms, Cs, Js0), msort(Js0, Js),
    pairs_keys(Js, Ds0), sort(Ds0, Ds),
    (   Ds = [] -> Resultat = indetermine
    ;   Ds = [C] -> memberchk(C-J, Js), Resultat = determine(C, J)
    ;   Resultat = divergence(Ds)
    ).

%!  lignees_valides(+Lignees)
%   Chaque témoin a une seule déclaration, une liste non vide de sources (atomes) et une justification non vide.
lignees_valides(Lignees) :-
    must_be(list, Lignees),
    forall(member(L, Lignees),
           (   L = lignee(T, Ss, J), atom(T), is_list(Ss), Ss \== [], forall(member(S, Ss), atom(S)), atom(J), J \== ''
           ->  true
           ;   domain_error(lignee_declaree, L)
           )),
    findall(T, member(lignee(T, _, _), Lignees), Ts), msort(Ts, TsM), sort(Ts, TsS),
    (   TsM == TsS -> true ; domain_error(lignees_uniques, Ts) ).

%!  independants(+Temoin1, +Temoin2, +Lignees)
%   Deux témoins (deux lignées) sont indépendants quand leurs sources déclarées sont disjointes. Un témoin sans lignée
%   déclarée n'est indépendant de rien (aucune présomption d'indépendance).
independants(T1, T2, Lignees) :-
    T1 \== T2,
    memberchk(lignee(T1, S1, _), Lignees), memberchk(lignee(T2, S2, _), Lignees),
    sort(S1, O1), sort(S2, O2),
    ord_intersection(O1, O2, []).

%!  statut_assertion(+Temoins, +Lignees, -Statut, -Paire)
%   Temoins : les témoins d'UNE assertion. Statut : validee_independamment (Paire = T1-T2, la première paire indépendante dans
%   l'ordre standard), temoins_dependants (Paire = aucune), temoin_unique (Paire = aucune).
statut_assertion(Temoins, Lignees, Statut, Paire) :-
    findall(L, member(temoin(_, _, _, L, _, _), Temoins), Ls0), sort(Ls0, Ls),
    (   append(_, [A|R], Ls), member(B, R), independants(A, B, Lignees)
    ->  Statut = validee_independamment, Paire = A-B
    ;   Ls = [_, _|_]
    ->  Statut = temoins_dependants, Paire = aucune
    ;   Statut = temoin_unique, Paire = aucune
    ).

%!  assertions(+Temoins, +Lignees, -Assertions)
%   Regroupe les témoins par assertion : assertion(Langue, Cle, Concept, Statut, Paire, TemoinsDeLAssertion), triées.
assertions(Temoins, Lignees, Assertions) :-
    lignees_valides(Lignees),
    findall((L-K-C)-T, ( member(T, Temoins), T = temoin(L, K, C, _, _, _) ), Ps0),
    msort(Ps0, Ps), group_pairs_by_key(Ps, Gs),
    findall(assertion(L, K, C, St, P, Ts1),
            ( member((L-K-C)-Ts0, Gs), sort(Ts0, Ts1), statut_assertion(Ts1, Lignees, St, P) ),
            Assertions).
