/*  La classe lexicale de l'étiquette d'appui (docs/ETIQUETTE_APPUI.md 1.3, § 2, E-sens) : les mots qui sont le nom même de l'œuvre. Des faits
    sur des formes, que la ressource des sens (figuration_lexique.pl) ne porte pas. Comparés au lemme et à la forme en
    minuscules. « oeuvre » est la graphie sans ligature de « œuvre ».

    nom_de_l_oeuvre(?Langue, ?Mot)  */
:- module(etiquette_lexique, [ nom_de_l_oeuvre/2 ]).
:- encoding(utf8).

nom_de_l_oeuvre(en, work).
nom_de_l_oeuvre(en, artwork).
nom_de_l_oeuvre(fr, 'œuvre').
nom_de_l_oeuvre(fr, oeuvre).
