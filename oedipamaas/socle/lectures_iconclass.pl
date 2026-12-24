/*  L'adaptateur d'Iconclass pour les lectures multiples (spécification de l'étape 1, § 6 et § 13 : E2 et E3). Tout ce qui tient à
    la manière dont Iconclass écrit ses libellés et range ses notations est ici ; la grammaire (lectures_grammaire.pl) et la
    compilation (lectures_compilation.pl) n'en savent rien.

    Conventions d'écriture, déclarées et comptées (exclu avec justif(convention, adaptateur_iconclass, declaree)) :
      - dans une classe, la coordination de plus haut niveau du segment se lit en union, « and » compris (une classe est l'union de
        ses rubriques ; la coupe en segments de definitions.pl est la forme de cette convention là où la grammaire n'ouvre rien
        d'autre) ;
      - dans une scène, « and » (et, &) au plus haut niveau se lit en coprésence ; « or » est une union par la langue ;
      - les coordinations imbriquées gardent leurs options de langue ; plusieurs partenaires restent des options ;
      - P5 : le référent d'un pronom sans antécédent est la personne nommée par l'ancêtre le plus proche qui en nomme une ; les
        autres options (les autres ancêtres et un référent nouveau) sont écartées.
    Types de libellés qui passent par les lectures au premier incrément : scene et classe.
    Limite déclarée (§ 14) : les ancêtres de type scène ne donnent aucune personne à P5.

    lectures_de_la_ligne(+N, +L, +Type, +Phrases, +Atomes, +Personnes, :Lire, :Distinguer, -Resultat)
        Atomes      les atomes de la lecture du libellé, sans héritage (antécédents de P5)
        Personnes   [ancetre(A)-Noms], la plus proche d'abord (personnes_des_ancetres/4)
        Resultat    lus(FaitsCoordination, FaitsP5, Raisons, CoordinationActive, Dependants, Copies)
          CoordinationActive   oui si la compilation de la ligne doit passer par les faits : dans une scène, toute coordination à
                               effet ; dans une classe, seulement si elle dit autre chose que l'union des rubriques (plusieurs
                               partenaires, partenaire imbriqué, distribution possible). Sinon la compilation par segments est
                               déjà la lecture que la convention déclare.
*/
:- module(lectures_iconclass, [ lectures_de_la_ligne/9,
                                type_lu_par_les_lectures/1,  % ?Type
                                personnes_des_ancetres/3,    % +Ancetres, :PersonneDe, -[ancetre(A)-Noms]
                                ancetres_du_plus_proche/2,   % +N, -[A]
                                rubriques_non_lues/1         % +Phrases
                              ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(arbre, []).
:- use_module(definitions, []).
:- use_module(lectures_grammaire).

:- meta_predicate lectures_de_la_ligne(+, +, +, +, +, +, 2, 2, -),
                  personnes_des_ancetres(+, 2, -).

type_lu_par_les_lectures(scene).
type_lu_par_les_lectures(classe).

justification_de_convention(justif(convention, adaptateur_iconclass, declaree)).

% convention(+Type, +Coordinateur, +Haut, -ValeurEcartee, -Justification)
convention(classe, _, oui, copresence, J) :- justification_de_convention(J).
convention(scene, Mot, oui, union, J) :- memberchk(Mot, [and, et, '&']), justification_de_convention(J).

lectures_de_la_ligne(N, L, Type, Ph, Atomes, Personnes, Lire, Distinguer, lus(FaitsC, FaitsP, Raisons, Active, Dependants, Copies)) :-
    must_be(oneof([scene, classe]), Type), must_be(list, Ph), must_be(list, Personnes), must_be(atom, N),
    faits_des_coordinations(L, Ph, Lire, convention(Type), Distinguer, coord(FaitsC, Raisons, Sites, Dependants0, Copies)),
    active(Type, Sites, Active),
    faits_des_pronoms(L, Ph, Atomes, Personnes, FaitsP, AtomesP),
    findall(A, ( member(Ph1-I-A, AtomesP), mot_dans_une_coordination(Ph, Ph1-I) ), DependantsP),
    append(Dependants0, DependantsP, Dependants).

active(_, [], non) :- !.
active(scene, _, oui).
active(classe, Sites, Active) :-
    (   member(s(_, Ws, _, Hauts, Distributions, _), Sites), ( Ws = [_, _|_] ; memberchk(_-non, Hauts) ; Distributions \== [] )
    ->  Active = oui
    ;   Active = non
    ).

% P5 : un site par pronom sans antécédent, s'il y a une personne nommée par un ancêtre (sans elle, la seule option est le
% référent nouveau, qui n'ajoute rien)
faits_des_pronoms(_, _, _, [], [], []) :- !.
faits_des_pronoms(L, Ph, Atomes, Personnes, Faits, AtomesP) :-
    pronoms_sans_antecedent(L, Ph, Atomes, Pronoms),
    maplist(faits_du_pronom(Personnes), Pronoms, Fss, Ats),
    append(Fss, Faits), append(Ats, AtomesP).

faits_du_pronom(Personnes, Ph-I, Faits, [Ph-I-nom(v(V), Proche)]) :-
    S = site(1, Ph, I),
    atomic_list_concat([e, Ph, I], '_', V),
    findall(A, member(A-_, Personnes), Ancetres),
    append(Ancetres, [nouveau], Valeurs),
    Personnes = [PlusProche-Proche|_],
    justification_de_convention(J),
    findall(fait_en([S=A], nom(v(V), Noms)), member(A-Noms, Personnes), Fn),
    findall(exclu([S=A], J), ( member(A, Valeurs), A \== PlusProche ), Fe),
    append([[choix(S, antecedent, Valeurs)], Fn, Fe], Faits).

% les ancêtres d'une notation par les parents canoniques, du plus proche au plus lointain
ancetres_du_plus_proche(N, Ancetres) :-
    (   arbre:parent(N, P) -> ancetres_du_plus_proche(P, As), Ancetres = [P|As] ; Ancetres = [] ).

% la personne que nomme chaque ancêtre (PersonneDe(+Ancetre, -Noms) : requetes_iconclass, héritage § 3.4)
personnes_des_ancetres(Ancetres, PersonneDe, Personnes) :-
    findall(ancetre(A)-Noms, ( member(A, Ancetres), once(call(PersonneDe, A, Noms)) ), Personnes).

% les rubriques d'une classe que l'analyse ne lit pas comme des conjoints : un séparateur de la coupe en segments (definitions.pl)
% qui n'est ni le « cc » ni la virgule d'un conjoint. La compilation par les faits ne les réunirait pas.
rubriques_non_lues(Ph) :-
    Ph = [phrase(Ms)|_], definitions:defini(Ms, D),
    member(mot(I, F, _, _, _, H, R, _, _), D), downcase_atom(F, W), memberchk(W, [',', ';', and, or, et, ou, '&']),
    \+ ( ( sub_atom(R, 0, _, _, cc) ; sub_atom(R, 0, _, _, punct) ), H \== I,
         member(mot(H, _, _, _, _, _, RH, _, _), D), sub_atom(RH, 0, _, _, conj) ), !.
