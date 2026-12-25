:- encoding(utf8).
/*  X7.6, cohérence entre les occurrences d'un même lemme dans un même texte (docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.5
    et § 5.3) : la seconde passe. Elle ORDONNE les sens d'une occurrence d'après les sens que la première passe préfère dans
    les autres occurrences (les « frères ») ; elle ne retire aucun candidat (PRINCIPES_INTERPRETATION.md, § 3.2 : « même
    lemme, même sens » préfère, il n'exclut pas). Ce module ne lit ni K, ni le texte, ni une preuve : l'appelant donne, pour
    chaque frère, le groupe de tête de la première passe (outils/sel/classer_x7_67.pl).

    bonus_coherence(+Id, +Tetes, -Bonus)
        Tetes : une liste, un élément par frère, chacun le groupe de tête (identifiants de sens, sans doublon, non vide) de la
        première passe. Bonus : somme, sur les frères, de la part de Id dans leur groupe de tête (1/taille s'il y est, 0
        sinon), rationnel exact ; 0 sans frère. L'ordre des frères et des identifiants est indifférent.
    cle_coherence(+Id, +Tetes, -Cle)
        Cle = coh(-Bonus) : la plus petite clé est préférée ; sans frère, toutes les clés sont égales (abstention).  */
:- module(contexte_coherence, [bonus_coherence/3, cle_coherence/3]).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(lists)).

bonus_coherence(Id, Tetes, Bonus) :-
    must_be(ground, Id),
    must_be(list, Tetes),
    maplist(part_dans_la_tete(Id), Tetes, Parts),
    foldl([P, A0, A]>>(A is A0 + P), Parts, 0, Bonus).

part_dans_la_tete(Id, Tete, Part) :-
    must_be(list, Tete),
    (   Tete == [] -> domain_error(groupe_de_tete_non_vide, Tete) ; true ),
    must_be(ground, Tete),
    sort(Tete, T),
    (   same_length(T, Tete) -> true ; domain_error(identifiants_distincts, Tete) ),
    length(T, N),
    (   memberchk(Id, T) -> Part is 1 rdiv N ; Part = 0 ).

cle_coherence(Id, Tetes, coh(MoinsBonus)) :-
    bonus_coherence(Id, Tetes, Bonus),
    MoinsBonus is -Bonus.
