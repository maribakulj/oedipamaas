/*  Le lexique des noms joints par une particule (lot 1 bis, D1c, règle R-J) : une donnée de la ressource, construite une
    fois avec la base, depuis Iconclass seul (jamais depuis l'index des requêtes : le lexique sert à la compilation des
    libellés). Le lecteur (interpretation.pl) le consulte pour joindre « Joseph of Arimathaea » en un seul nom.

    Seules les notations d'individu comptent (docs/CAMPAGNE_B_D1C.md, § 7) : une notation à nom propre (son code porte un
    nom entre parenthèses, libelles_iconclass:nom_de_notation/1) dont le gabarit parle de personnes
    (libelles_iconclass:gabarit_de_personnes/1 : la clause qui type « individu », qui ne demande pas les libellés analysés ;
    WordNet classe la tête du gabarit), ou un héros ou une héroïne des légendes grecques (95A(…), 95B(…), que le § 7 cite
    et que le libellé « … (II): heroes » soustrait à la lecture du gabarit).
    Sources, les deux :
      - le nom entre parenthèses de ces notations (11H(JOSEPH OF ARIMATHAEA)) ;
      - la tête des mots clés en et fr de CES NOTATIONS, de la forme « Nom (rôle) » (noms_propres:tete_mot_cle/2) dont le
        tête commence par une capitale (un nom propre ; « fils de Noé (les) » n'en est pas un), quel que soit le rôle entre
        parenthèses : titre de saint, rôle (« Icarus of Caria (King) »), article (« Chastelaine de Vergi (la) »)
        (docs/CAMPAGNE_B_D1C.md, § 9 : la restriction aux notations d'individu suffit, sans liste de rôles).
    Ne sont gardées que les clés (normaliser_nom/2) qui contiennent, ailleurs qu'en tête, une particule
    (noms_propres:particule_de_nom_joint/1) : un mot entier entre deux mots, ou une élision d'/d’ collée au mot suivant.

    Demande : iconclass et wordnet chargés, la morphologie indexée (outils/noms_joints/construire_noms_joints.pl).

    Écrit BASE/noms_joints_index.pl : le module noms_joints_index, nom_joint(Cle), trié, sans doublon. Un lexique vide
    (un Iconclass sans nom à particule) est une donnée valide ; seul un lexique absent est une erreur (au lecteur).  */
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
    findall(N, notation_d_individu(N), Ns),
    findall(K, ( member(N, Ns), cle_du_nom(N, K) ), Ks1),
    findall(K, ( member(N, Ns), cle_de_mot_cle(N, K) ), Ks2),
    append(Ks1, Ks2, Ks),
    sort(Ks, Cles).

% les notations à nom propre qui désignent une personne (seules celles qui ont un nom ou un mot clé à particule sont
% typées : le typage du gabarit coûte davantage que le filtre des particules)
notation_d_individu(N) :-
    iconclass:n(N),
    libelles_iconclass:nom_de_notation(N),
    once(( cle_du_nom(N, _) ; cle_de_mot_cle(N, _) )),
    once(( libelles_iconclass:gabarit_de_personnes(N) ; heros_de_legende(N) )).

heros_de_legende(N) :-
    libelles_iconclass:gabarit_ou_soi(N, G), memberchk(G, ['95A(...)', '95B(...)']).

cle_du_nom(N, K) :-
    notation:analyser(N, Niveaux), Niveaux \= composee(_), last(Niveaux, nom(Nom)),
    normaliser_nom(Nom, K), cle_a_particule(K).

cle_de_mot_cle(N, K) :-
    iconclass:mot_cle(N, Langue, Mot), memberchk(Langue, [en, fr]),
    sub_atom(Mot, _, _, _, ' ('), sub_atom(Mot, 0, 1, _, Ini), char_type(Ini, upper(_)), tete_mot_cle(Mot, Nom),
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
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        ( format(S, ":- module(noms_joints_index, [nom_joint/1]).~n:- encoding(utf8).~n", []),
          ( Cles == [] -> format(S, ":- dynamic nom_joint/1.~n", []) ; true ),     % vide : défini, et non absent
          forall(member(K, Cles), format(S, "nom_joint(~q).~n", [K])) ),
        close(S)).
