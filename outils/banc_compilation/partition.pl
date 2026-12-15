:- encoding(utf8).
/*  Partition du banc de compilation (vague 0) : affectation des groupes de fratrie au développement ou au scellé.
    Spécification : SPEC_V0.md § 4, PROTOCOLE_BANC.md § 3 et 6.

    GROUPE DE FRATRIE : l'ensemble des enfants d'un même parent ; son identifiant est le parent (un atome). Une notation
    sans parent forme son propre groupe, d'identifiant racine(Notation) : il est distinct du groupe de ses enfants (dont
    l'identifiant est la notation elle-même). Les deux langues d'une notation sont dans le même groupe, donc dans la même
    partition (le groupe ne dépend pas de la langue).
    Le texte haché d'un groupe est le parent pour une fratrie, et la notation elle-même pour racine(Notation) : une notation
    sans parent tombe ainsi dans la même partition que ses enfants (aucune information de la hiérarchie ne passe d'une
    partition à l'autre par la racine).

    HIÉRARCHIE LUE : strates:parent(+Notation, -Parent), le prédicat d'accès du détecteur (déclaré dynamic et multifile,
    alimenté par strates:charger_donnees/1 ; un test l'alimente par des faits jouets). Deux crochets de même sens sont réunis
    à lui : partition:parent/2 (dynamic, multifile) et iconclass:enfant(Parent, Notation, Rang) quand ce prédicat existe
    (module de la base chargé, ou faits posés par un test). Aucune source n'est définie par clause ici.

    NOTATION À PLUSIEURS PARENTS. Dans la base, 2 632 notations ont plusieurs parents (les notations à lettres doublées,
    comme 11DD31, sont filles de 11DD3 et de 11D31). Les groupes « enfants d'un parent » se recouvrent alors, et la règle
    « toutes les unités d'un groupe vont dans la même partition » ne se tient que si les groupes qui partagent un enfant
    sont fondus. groupe/2 renvoie donc, pour une notation, la composante connexe de ses parents : l'ensemble des parents
    atteints en passant d'un parent à ses enfants, puis des enfants à leurs autres parents, jusqu'à stabilité. L'identifiant
    du groupe est le plus petit parent de la composante (ordre standard des atomes). Pour une notation à parent unique dont
    les sœurs n'ont pas d'autre parent, c'est exactement le parent, comme dans la spécification. Ce choix est à valider
    (la spécification est muette sur ce cas) : voir le rapport.

    PRÉDICATS EXPOSÉS
        groupe(+Notation, -Groupe)
            L'identifiant du groupe de fratrie (un atome, ou racine(Notation) sans parent ; déterministe).
        partition_groupe(+Graine, +Groupe, -Partition)
            Partition = developpement si h(Graine, Groupe) mod 100 < 25, sinon scelle.
        h(+Graine, +Texte, -Entier)
            Empreinte stable entre exécutions : sha256 (crypto_data_hash, texte en UTF-8) de l'atome « Graine-Texte », puis les
            8 premiers chiffres hexadécimaux lus comme un entier. Le tirage de développement l'emploie avec la graine du tirage.
        graine_partition(-Graine)  : 20261215.
        part_developpement(-Pourcent) : 25.  */
:- module(partition, [groupe/2, partition_groupe/3, h/3, graine_partition/1, part_developpement/1]).
:- use_module(library(crypto)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).
:- use_module(strates, []).

:- dynamic parent/2.
:- multifile parent/2.

graine_partition(20261215).
part_developpement(25).

%  h(+Graine, +Texte, -Entier)
h(Graine, Texte, Entier) :-
    must_be(nonvar, Graine), must_be(nonvar, Texte),
    format(atom(A), '~w-~w', [Graine, Texte]),
    crypto_data_hash(A, Hex, [algorithm(sha256), encoding(utf8)]),
    sub_atom(Hex, 0, 8, _, H8),
    atom_concat('0x', H8, Lit), atom_number(Lit, Entier).

partition_groupe(Graine, Groupe, Partition) :-
    texte_groupe(Groupe, Texte),
    h(Graine, Texte, H),
    part_developpement(P),
    (   H mod 100 < P -> Partition = developpement ; Partition = scelle ).

/* ---------- groupes ---------- */

texte_groupe(racine(N), T) :- !, T = N.
texte_groupe(G, G) :- must_be(atomic, G).

parent_de(N, P) :- ( strates:parent(N, P) ; parent(N, P) ; base_enfant(P, N) ).
enfant_de(P, N) :- ( strates:parent(N, P) ; parent(N, P) ; base_enfant(P, N) ).

base_enfant(P, N) :- current_predicate(iconclass:enfant/3), iconclass:enfant(P, N, _).

groupe(N, G) :-
    must_be(atom, N),
    findall(P, parent_de(N, P), Ps0), sort(Ps0, Ps),
    (   Ps == [] -> G = racine(N)
    ;   fermeture(Ps, Ps, Comp), Comp = [G|_]                 % sort/2 : le plus petit en tête
    ).

%  fermeture(+Frontière, +Atteints, -Composante) : parents atteints par partage d'enfants.
fermeture([], Acc, Acc).
fermeture(Front, Acc, Comp) :-
    Front = [_|_],
    findall(Q, ( member(P, Front), enfant_de(P, C), parent_de(C, Q) ), Qs0), sort(Qs0, Qs),
    ord_subtract(Qs, Acc, Nouveaux),
    ord_union(Acc, Nouveaux, Acc1),
    fermeture(Nouveaux, Acc1, Comp).
