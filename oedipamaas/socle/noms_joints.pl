/*  Le lexique des noms joints par une particule (lot 1 bis, D1c, règle R-J) : une donnée de la ressource, construite une
    fois avec la base, depuis Iconclass seul (jamais depuis l'index des requêtes : le lexique sert à la compilation des
    libellés). Le lecteur (interpretation.pl) le consulte pour joindre « Joseph of Arimathaea » en un seul nom.

    Sources, les deux :
      - le nom entre parenthèses des notations d'individu : une notation à nom (11H(JOSEPH OF ARIMATHAEA)) dont le
        gabarit parle de personnes (libelles_iconclass:nom_de_notation/1 et gabarit_de_personnes/1 : la clause qui type
        « individu », qui ne demande pas les libellés analysés ; WordNet classe la tête du gabarit) ;
      - la tête des mots clés en et fr de la forme « Nom (rôle) » (noms_propres:tete_mot_cle/2).
    Ne sont gardées que les clés (normaliser_nom/2) qui contiennent, ailleurs qu'en tête, une particule
    (noms_propres:particule_de_nom_joint/1) : un mot entier entre deux mots, ou une élision d'/d’ collée au mot suivant.

    Demande : iconclass et wordnet chargés, la morphologie indexée (outils/noms_joints/construire_noms_joints.pl).

    Écrit BASE/noms_joints_index.pl : le module noms_joints_index, nom_joint(Cle), trié, sans doublon.  */
:- module(noms_joints, [ cles_des_noms_joints/1,      % -Cles (triées, sans doublon)
                         cle_a_particule/1,           % +Cle
                         ecrire_noms_joints/2         % +Fichier, +Cles
                       ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(noms_propres, [normaliser_nom/2, tete_mot_cle/2, particule_de_nom_joint/1]).
:- use_module(notation).
:- use_module(libelles_iconclass, []).

cles_des_noms_joints(Cles) :-
    findall(K, cle_de_notation_d_individu(K), Ks1),
    findall(K, cle_de_mot_cle(K), Ks2),
    append(Ks1, Ks2, Ks),
    sort(Ks, Cles),
    (   Cles \== [] -> true
    ;   throw(error(existence_error(noms_joints, iconclass),
                    context(noms_joints:cles_des_noms_joints/1, 'aucun nom à particule dans Iconclass : la base chargée est-elle la bonne ?')))
    ).

% (le filtre des particules d'abord : le typage du gabarit coûte davantage)
cle_de_notation_d_individu(K) :-
    iconclass:n(N),
    libelles_iconclass:nom_de_notation(N),
    notation:analyser(N, Niveaux), Niveaux \= composee(_), last(Niveaux, nom(Nom)),
    normaliser_nom(Nom, K), cle_a_particule(K),
    libelles_iconclass:gabarit_de_personnes(N).

cle_de_mot_cle(K) :-
    iconclass:mot_cle(_, Langue, Mot), memberchk(Langue, [en, fr]),
    sub_atom(Mot, _, _, _, ' ('), tete_mot_cle(Mot, Nom),
    normaliser_nom(Nom, K), cle_a_particule(K).

cle_a_particule(K) :-
    atomic_list_concat([_|Suite], ' ', K),
    append(_, [Mot|Apres], Suite),
    (   Apres \== [], mot_particule(Mot) -> true
    ;   elision_collee(Mot)
    ),
    !.

% les clés sont en capitales : les particules aussi
mot_particule(Mot) :- particule_de_nom_joint(P), upcase_atom(P, Mot), !.

elision_collee(Mot) :-
    member(Elision, ['D\'', 'D’']), atom_concat(Elision, Reste, Mot), Reste \== '', !.

ecrire_noms_joints(Fichier, Cles) :-
    must_be(atom, Fichier), must_be(list(atom), Cles),
    (   Cles \== [] -> true ; domain_error(liste_non_vide, Cles) ),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        ( format(S, ":- module(noms_joints_index, [nom_joint/1]).~n:- encoding(utf8).~n", []),
          forall(member(K, Cles), format(S, "nom_joint(~q).~n", [K])) ),
        close(S)).
