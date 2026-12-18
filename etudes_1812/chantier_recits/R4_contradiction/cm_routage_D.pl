:- encoding(utf8).
/*  Étude contradictoire R4b (semantic-auditor). Contre-modèle O-D1 : l'esquisse de D viole son propre invariant D-R1.

    D-R1 (esquisse_D_minimal.pl, l.264) : « aucun champ autre que la description ne produit une assertion
    (affirme, represente) ».
    Or route(texte, G, par_lecture, par_lecture) pour tout genre G \== titre ; et « par_lecture » est le comportement
    actuel du lecteur, dont la portée par défaut est `represente` (interpretation.pl:448, qualificatif/5 :
    « ( porte(...) -> Por = P ; Por = represente ) ») et la modalité par défaut `affirme` (l.447).
    La configuration C4 du protocole R3 (§ 1 : `texte` = sujet déclaré, `genre` = notice) est exactement ce chemin :
    c'est celui de 41D2651 (candidat, preuve sans hypothèse, TYPOLOGIE E-a). D ne le ferme pas.

    Lancer : LANG=C.UTF-8 swipl -q -g principal -t halt cm_routage_D.pl
*/
:- module(cm_routage_D, [principal/0]).
:- use_module('/home/user/donnees/etudes/chantier_recits/R4_architectures/esquisse_D_minimal.pl').

% Le défaut du lecteur actuel quand la route dit « par_lecture » et que rien ne marque l'assertion (interpretation.pl:447-448).
defaut_lecteur(par_lecture, affirme, represente).

champ_genre(texte, G) :- member(G, [description, cartel, notice, savant, inconnu, titre]).
champ_genre(description, G) :- member(G, [description, notice]).
champ_genre(sujet, G) :- member(G, [notice]).
champ_genre(titre, G) :- member(G, [titre]).

% Un champ « autre que la description » : tout sauf le champ `description` et le couple (texte, description) (C1).
hors_description(description, _) :- !, fail.
hors_description(texte, description) :- !, fail.
hors_description(_, _).

violation(Champ, Genre, Mod, Por) :-
    champ_genre(Champ, Genre), hors_description(Champ, Genre),
    route(Champ, Genre, M0, P0),
    ( M0 == par_lecture, P0 == par_lecture -> defaut_lecteur(par_lecture, Mod, Por) ; Mod = M0, Por = P0 ),
    Mod == affirme, Por == represente.

principal :-
    format("O-D1  invariant D-R1 de l'esquisse D, vérifié sur sa propre table route/4 :~n"),
    forall(violation(C, G, M, P),
           format("  VIOLATION : champ ~w, genre ~w -> (~w, ~w) par le défaut du lecteur~n", [C, G, M, P])),
    ( violation(texte, notice, _, _)
    -> format("  => la configuration C4 du protocole R3 (texte + notice), chemin de 41D2651, reste ouverte sous D.~n")
    ;  format("  C4 fermée.~n") ).
