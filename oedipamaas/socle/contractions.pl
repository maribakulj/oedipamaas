/*  Les contractions d'une préposition avec l'article défini : une ressource de grammaire déclarée, à part du lecteur
    (PRINCIPES_INTERPRETATION, § 7 : la préposition gardée comme relation). C'est une classe fermée, et un fait de
    grammaire, non une liste lexicale : aucun mot plein n'y figure.

    Pourquoi. Les libellés (lus par Stanza) gardent les lemmes « au » et « aux », les textes (lus par UDPipe 1) développent
    la contraction en « à » + article ; sans cette table, la préposition d'un complément du libellé ne serait jamais égale à
    celle du texte, puisque son lien est l'égalité (NOYAU, § 3). Seul le complément d'un verbe l'emploie
    (interpretation.pl : le terme complement/3) ; la relation entre deux noms (`nmod`) est inchangée.

    contraction(?Langue, ?Forme, ?Preposition) : le lemme Forme, dans la langue Langue, est la préposition Preposition
    contractée avec un article. L'anglais n'en a pas.  */
:- module(contractions, [ contraction/3 ]).
:- encoding(utf8).

contraction(fr, au, 'à').
contraction(fr, aux, 'à').
contraction(fr, du, de).
contraction(fr, des, de).
