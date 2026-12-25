:- encoding(utf8).
/*  Le classement d'une politique contextuelle : un ordre faible sur les candidats d'UNE occurrence, sans retrait
    (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 5.1, invariants I1, I2 et I6 ; docs/PRINCIPES_INTERPRETATION.md, § 3.2 : une
    connaissance sur le monde fait préférer, elle n'exclut pas).

    Un candidat est Id-Cle : Id est l'identifiant du sens (clos), Cle un terme clos ; la plus petite clé est préférée.
    Ce module ne lit ni K, ni le graphe, ni une preuve. Il n'est PAS branché au moteur : l'interface de politique
    (docs/POLITIQUE_PREFERENCE.md, § 4) ne transmet en version 1 que les langues, et son registre de production est figé.

    classer(+Candidats, -Groupes)
        Groupes : les ex æquo, du préféré au dernier ; chaque groupe est la liste, en ordre standard, des identifiants de même
        clé. La réunion des groupes est exactement l'ensemble des identifiants reçus : aucun n'est ajouté ni retiré.
    composer(+Principale, +Secondaire, -Composee)
        départage lexicographique : la secondaire départage les ex æquo de la principale. Les deux listes portent exactement les
        mêmes identifiants (sinon erreur) ; l'ordre des listes est indifférent.
    abstention(+Groupes)
        la politique n'a aucune information : un seul groupe. L'abstention est dite, jamais remplacée par un premier sens.  */
:- module(contexte_classement, [classer/2, composer/3, abstention/1]).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(pairs)).

classer(Candidats, Groupes) :-
    candidats_valides(Candidats),
    transposer(Candidats, ParCle0),
    msort(ParCle0, ParCle),                              % (clé, identifiant) : indépendant de l'ordre reçu
    group_pairs_by_key(ParCle, Cles),
    pairs_values(Cles, Groupes).

transposer(Candidats, Paires) :- maplist([Id-Cle, Cle-Id]>>true, Candidats, Paires).

% l'ensemble est non vide, les identifiants et les clés sont clos, les identifiants distincts
candidats_valides(Candidats) :-
    must_be(list, Candidats),
    (   Candidats == [] -> domain_error(candidats_non_vides, Candidats) ; true ),
    forall(member(C, Candidats),
           (   C = Id-Cle -> must_be(ground, Id), must_be(ground, Cle) ; type_error(candidat, C) )),
    pairs_keys(Candidats, Ids), msort(Ids, Tries),
    (   append(_, [X, Y|_], Tries), X == Y -> domain_error(identifiants_distincts, X) ; true ).

composer(Principale, Secondaire, Composee) :-
    candidats_valides(Principale),
    candidats_valides(Secondaire),
    msort(Principale, P), msort(Secondaire, S),
    pairs_keys(P, IdsP), pairs_keys(S, IdsS),
    (   IdsP == IdsS -> true ; domain_error(memes_identifiants, IdsP-IdsS) ),
    maplist([Id-K1, Id-K2, Id-k(K1, K2)]>>true, P, S, Composee).

abstention(Groupes) :-
    must_be(list, Groupes),
    Groupes = [_].
