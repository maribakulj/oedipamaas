:- encoding(utf8).
/*  Rôles et structure argumentative (docs/PRINCIPES_INTERPRETATION.md, § 4 ; § 3.2 et § 3.4) : préférer les sens d'un verbe
    dont un cadre de WordNet s'accorde avec les arguments que l'analyse réalise, et les sens d'un nom de la sorte que les
    cadres du verbe attendent à la position de son rôle. Préférence seulement : aucun candidat n'est retiré ; la sorte
    « somebody » ou « something » d'un cadre est un indice d'usage, jamais une exclusion. Les cadres, les rôles du moteur et
    les sortes des noms sont donnés par l'appelant (outils/sel/classer_x7_67.pl) ; ce module ne lit aucune ressource.

    Un cadre est cadre(Sujet, Complements), comme schema_cadre/4 (PR 111) : Sujet somebody | something | it |
    partie_du_corps(somebody) ; les objets sont objet(Sorte), les compléments prépositionnels pp(Prep, Sorte).
    Sortes d'un argument : l'ensemble de celles (somebody, something, it) que ses sens permettent ; « il existe un sens »
    (§ 3.4) ; [somebody, something, it] quand on ne sait rien.

    cadre_compatible(+Cadre, +A1, +A2)
        A1, A2 : absent | present(Sortes). a2 réalisé si et seulement si le cadre a un objet ; les sortes du sujet et du
        premier objet doivent être satisfaisables ; a3 n'est pas contraint.
    cle_verbe(+Cadres, +A1, +A2, -Cle)      rv(0) un cadre compatible ; rv(1) aucun cadre pour ce sens ; rv(2) des cadres,
        aucun compatible.
    sortes_attendues(+Role, +Cadres, -Sortes)
        Role : agent | patient | theme | destinataire | instrument | lieu ; l'union des sortes (somebody, something) des
        cadres à la position du rôle ; [] si aucune.
    cle_nom(+Attendues, +Sorte, -Cle)
        Attendues : ensemble ordonné ; Sorte du sens : somebody | something | inconnu. rn(0) le sens est de la seule sorte
        attendue, rn(1) inconnu, rn(2) l'autre ; si Attendues n'est pas un singleton, rn(0) pour tous (abstention).  */
:- module(contexte_roles, [cadre_compatible/3, cle_verbe/4, sortes_attendues/3, cle_nom/3]).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).

argument(absent) :- !.
argument(present(S)) :- must_be(list(oneof([somebody, something, it])), S), !.
argument(A) :- domain_error(argument_de_role, A).

cadre_compatible(cadre(Sujet, Complements), A1, A2) :-
    argument(A1), argument(A2),
    must_be(list, Complements),
    (   memberchk(objet(_), Complements) -> A2 = present(_) ; A2 == absent ),
    sujet_compatible(A1, Sujet),
    objet_compatible(A2, Complements).

sujet_compatible(absent, _).
sujet_compatible(present(Sortes), Sujet) :- sorte_de_position(Sujet, S), memberchk(S, Sortes), !.

objet_compatible(absent, _).
objet_compatible(present(Sortes), Complements) :-
    memberchk(objet(S0), Complements),                 % le premier objet
    sorte_de_position(S0, S),
    memberchk(S, Sortes).

sorte_de_position(somebody, somebody) :- !.
sorte_de_position(something, something) :- !.
sorte_de_position(it, it) :- !.
sorte_de_position(partie_du_corps(_), something) :- !.
sorte_de_position(S, _) :- domain_error(sorte_de_cadre, S).

cle_verbe(Cadres, A1, A2, rv(N)) :-
    must_be(list, Cadres),
    (   Cadres == [] -> N = 1
    ;   member(C, Cadres), cadre_compatible(C, A1, A2) -> N = 0
    ;   N = 2
    ).

sortes_attendues(Role, Cadres, Sortes) :-
    must_be(oneof([agent, patient, theme, destinataire, instrument, lieu]), Role),
    must_be(list, Cadres),
    findall(S, ( member(C, Cadres), position(Role, C, S0), sorte_de_position(S0, S), S \== it ), Ss0),
    sort(Ss0, Sortes).

position(agent, cadre(S, _), S).
position(patient, cadre(_, C), S) :- memberchk(objet(S), C).
position(theme, cadre(_, C), S) :- memberchk(objet(S), C).
position(destinataire, cadre(_, C), S) :- member(pp(to, S), C), atom(S).
position(destinataire, cadre(_, C), S) :- C = [objet(S), objet(_)|_].
position(instrument, cadre(_, C), S) :- member(pp(with, S), C), atom(S).
position(lieu, _, _) :- fail.

cle_nom(Attendues, Sorte, rn(N)) :-
    must_be(list(oneof([somebody, something])), Attendues),
    must_be(oneof([somebody, something, inconnu]), Sorte),
    (   Attendues = [A]
    ->  (   Sorte == A -> N = 0 ; Sorte == inconnu -> N = 1 ; N = 2 )
    ;   N = 0
    ).
