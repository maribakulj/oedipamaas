:- encoding(utf8).
/*  X7.4, Lesk étendu (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.1 et § 5.3) : le recouvrement, pondéré par l'idf, entre le
    contexte d'une occurrence (la phrase, puis le texte) et la glose d'un sens étendue par ses voisins WordNet.

    Ce module ne fait que le calcul ; il ne lit aucune ressource. Les bases de glose (lemmes des définitions, lemmes de
    traduction), les voisins et les idf lui sont donnés par l'appelant (outils/sel/preparer_contexte.pl).
    Il ne retire aucun candidat : il rend une clé par sens (contexte_classement:classer/2 en fait un ordre faible).

    signature_etendue(:Base, +Voisins, +Sens, -Signature)
        Base(Noeud, Lemmes) donne l'ensemble des lemmes de la glose d'un nœud (det). La signature est la réunion de la base du
        sens et de celles de ses voisins.
    idf_micro(+N, +Df, -Idf)        arrondi(10^6 x ln((N+1)/(Df+1))), entier (N documents, dont Df contiennent le lemme)
    score_recouvrement(+Contexte, +Signature, :Idf, -Score)
        somme des idf des lemmes distincts communs (Contexte et Signature : ensembles ordonnés, sinon erreur), sans
        normalisation par la longueur
    cle_lesk(+Cible, +Phrase, +Texte, +Signature, :Idf, -Cle)
        Cible : le lemme de l'occurrence, retiré du contexte et de la signature. Phrase, Texte : listes de lemmes pleins.
        Cle = lesk(-ScorePhrase, -ScoreTexte) : d'abord la phrase, puis le texte ; la plus petite clé est préférée.  */
:- module(contexte_lesk, [ signature_etendue/4, idf_micro/3, score_recouvrement/4, cle_lesk/6 ]).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).
:- use_module(library(ordsets)).

:- meta_predicate signature_etendue(2, +, +, -), score_recouvrement(+, +, 2, -), cle_lesk(+, +, +, +, 2, -).

signature_etendue(Base, Voisins, Sens, Signature) :-
    must_be(list, Voisins),
    must_be(ground, Sens),
    maplist(base_en_ensemble(Base), [Sens|Voisins], Bases),
    ord_union(Bases, Signature).

base_en_ensemble(Base, Noeud, Ensemble) :-
    (   call(Base, Noeud, Lemmes) -> true ; existence_error(base_de_glose, Noeud) ),
    must_be(list(atom), Lemmes),
    sort(Lemmes, Ensemble).

idf_micro(N, Df, Idf) :-
    must_be(positive_integer, N),
    must_be(nonneg, Df),
    (   Df =< N -> true ; domain_error(frequence_documentaire, Df) ),
    Idf is round(1000000 * log((N + 1) / (Df + 1))).

score_recouvrement(Contexte, Signature, Idf, Score) :-
    must_be(list(atom), Contexte), must_be(list(atom), Signature),
    ensemble_ordonne(Contexte), ensemble_ordonne(Signature),        % une liste non ordonnée fausserait l'intersection
    ord_intersection(Contexte, Signature, Communs),
    foldl(ajouter_idf(Idf), Communs, 0, Score).

ensemble_ordonne(L) :- ( is_ordset(L) -> true ; domain_error(ensemble_ordonne, L) ).

ajouter_idf(Idf, Lemme, S0, S) :-
    (   call(Idf, Lemme, V) -> true ; existence_error(idf, Lemme) ),
    must_be(nonneg, V),
    S is S0 + V.

cle_lesk(Cible, Phrase, Texte, Signature, Idf, lesk(NP, NT)) :-
    must_be(atom, Cible),
    must_be(list(atom), Phrase), must_be(list(atom), Texte), must_be(list(atom), Signature),
    sans_cible(Cible, Phrase, P), sans_cible(Cible, Texte, T), sans_cible(Cible, Signature, S),
    score_recouvrement(P, S, Idf, SP),
    score_recouvrement(T, S, Idf, ST),
    NP is -SP, NT is -ST.

sans_cible(Cible, Lemmes, Ensemble) :- sort(Lemmes, E), ord_del_element(E, Cible, Ensemble).
