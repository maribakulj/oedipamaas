:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèle O-NI6 : NI (§ 2.2) n'implique pas NT.

    NI quantifie sur (D_titre, D_sujet, N, T) à D_fig FIXÉ. Le contenu narratif écrit DANS la description fait partie de
    D_fig : NI ne le voit pas. Or l'audit R1A (E2, § 4 ; sondes S09, S12, S13) établit que le lecteur verse dans le graphe
    figuré, en affirme/represente/auteur, ce qu'une phrase de la description rapporte d'un récit ou d'une source :
    « In the biblical story, a ram caught in a thicket was sacrificed instead of Isaac » (S12) ;
    « Selon la Genèse, Dieu ordonne à Abraham de sacrifier Isaac » (S13) ; « Dans l'histoire d'Abraham, … » (S09).
    La garantie de la propriétaire (PLAN.md : « jamais de transfert automatique d'une connaissance du récit vers le graphe
    des faits figurés ») est violée, et NI reste vraie. Aucune des architectures D, A, B, C ne traite ce chemin
    (R-PROJ ne couvre que S13, par « ordonner » ; S09 et S12 restent).

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_nt_description.pl
*/
:- module(cm_nt_description, [principal/0]).

% Lecteur jouet fidèle au comportement mesuré : portée par défaut represente, `story`/`histoire` lu comme un lieu figuré.
lire(phrase(rapport(_Source), Fait), [a(Fait, affirme, represente)]).
lire(phrase(vue, Fait), [a(Fait, affirme, represente)]).

fig(Description, _Titre, _N, _T, Fig) :- foldl([P, F0, F]>>(lire(P, As), append(F0, As, F)), Description, [], Fig).

description([ phrase(vue, vieillard_leve_couteau),
              phrase(rapport(bible), sacrifie(belier, a_la_place_de(isaac))) ]).   % S12

principal :-
    description(D),
    fig(D, "Le Sacrifice d'Isaac", n_gn22, table_v1, F1),
    fig(D, "", vide, vide, F2),
    ( F1 == F2 -> NI = tenue ; NI = violee ),
    ( memberchk(a(sacrifie(belier, a_la_place_de(isaac)), affirme, represente), F1) -> NT = violee ; NT = tenue ),
    format("O-NI6  NI (titre, N, T varient, D_fig fixe) : ~w ; NT (aucun fait du récit dans le graphe figuré) : ~w~n", [NI, NT]),
    format("       fait figuré tiré du récit rapporté : sacrifie(belier, a_la_place_de(isaac)) en affirme/represente~n").
