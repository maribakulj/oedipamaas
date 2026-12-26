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
        rôle est un titre de saint (noms_propres:role_titre_de_saint/1, A3). Aucun autre rôle n'est admis.
    Ne sont gardées que les clés (normaliser_nom/2) qui contiennent, ailleurs qu'en tête, une particule
    (noms_propres:particule_de_nom_joint/1) : un mot entier entre deux mots, ou une élision d'/d’ collée au mot suivant.

    Demande : iconclass et wordnet chargés, la morphologie indexée (outils/noms_joints/construire_noms_joints.pl).

    Une source de plus, à part (R-P3, docs/CAMPAGNE_B_RP.md, § 7) : les FORMES RELATIONNELLES des individus à nom
    relationnel (noms_relationnels:formes_du_nom/4 : Kn, mots clés de la forme « X'S R » / « R OF X » / « R DE X »,
    alternant anglais, partagés par les notations de même nom). Le lecteur ne les joint plus au référent de la tête : la
    désignation relationnelle les remplace (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 8, Q-3). Elles restent écrites
    comme nom_relationnel(Cle), et n'entrent pas dans nom_joint/1 : la règle R-J et les libellés sont lus comme avant. Sans les libellés analysés (que le lexique précède), le type d'une
    notation est celui que donnent son code, son gabarit et la marque de récit de son libellé ; le test rp_base de
    tests/plunit/test_rp_impl.pl contrôle que ces formes sont celles que les définitions mettent dans les listes.

    Demande en plus, pour les formes relationnelles : ressources chargées (WOLF, la traduction de la relation).

    Écrit BASE/noms_joints_index.pl : le module noms_joints_index, nom_joint(Cle) et nom_relationnel(Cle), triés, sans
    doublon. Un lexique vide (un Iconclass sans nom à particule) est une donnée valide ; seul un lexique absent est une
    erreur (au lecteur).  */
:- module(noms_joints, [ cles_des_noms_joints/1,      % -Cles (triées, sans doublon)
                         cles_des_noms_relationnels/1,   % -Cles (triées, sans doublon)
                         cle_d_individu_du_code/1,   % +U (capitales) : le nom d'une notation d'individu (aussi pour le lecteur, § 7.3)
                         cle_a_particule/1,           % +Cle
                         ecrire_noms_joints/2,        % +Fichier, +Cles (sans forme relationnelle)
                         ecrire_noms_joints/3         % +Fichier, +Cles, +ClesRelationnelles
                       ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(noms_propres, [normaliser_nom/2, tete_mot_cle/2, particule_de_nom_joint/1, role_titre_de_saint/1]).
:- use_module(notation).
:- use_module(libelles_iconclass, []).
:- use_module(noms_relationnels, [nom_de_la_notation/2, formes_du_nom/4]).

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
    sub_atom(Mot, _, _, _, ' ('), role_titre_de_saint(Mot), tete_mot_cle(Mot, Nom),
    normaliser_nom(Nom, K), cle_a_particule(K).

% --- R-P3 : les formes relationnelles des individus à nom relationnel -----------------------------------------------

% Un nom est retenu dès qu'un individu ou un récit le porte ; ses formes viennent de toutes les notations qui le portent
% (formes partagées, § 7.1), comme dans les listes (definitions.pl).
cles_des_noms_relationnels(Cles) :-
    findall(Kn, ( iconclass:n(N), nom_de_la_notation(N, [Kn]), notation_relationnelle(N, Kn) ), Kns0),
    sort(Kns0, Kns),
    findall(K, ( member(Kn, Kns), formes_du_nom(Kn, cle_d_individu_du_code, En, Fr), ( member(K, En) ; member(K, Fr) ) ),
            Ks),
    sort(Ks, Cles).

% un individu ou un récit à nom relationnel (le nom d'abord : le typage du gabarit coûte davantage)
notation_relationnelle(N, Kn) :-
    noms_relationnels:relationnel(Kn, noms_joints:cle_d_individu_du_code, _, _),
    once(( libelles_iconclass:gabarit_de_personnes(N) ; heros_de_legende(N) ; recit_marque(N) )).
recit_marque(N) :-
    iconclass:libelle(N, en, T), libelles_iconclass:pretraiter(T, _, Ms), memberchk(recit, Ms).

% U est le nom d'une notation d'individu (« 11H(JOHN) ») : « john » n'est pas alors un nom commun de relation
:- table cle_d_individu_du_code/1.
cle_d_individu_du_code(U) :-
    atomic_list_concat(['(', U, ')'], P),
    iconclass:n(N), sub_atom(N, _, _, _, P),
    once(( libelles_iconclass:gabarit_de_personnes(N) ; heros_de_legende(N) )), !.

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

ecrire_noms_joints(Fichier, Cles) :- ecrire_noms_joints(Fichier, Cles, []).

ecrire_noms_joints(Fichier, Cles, Relationnelles) :-
    must_be(atom, Fichier), must_be(list(atom), Cles), must_be(list(atom), Relationnelles),
    setup_call_cleanup(open(Fichier, write, S, [encoding(utf8)]),
        ( format(S, ":- module(noms_joints_index, [nom_joint/1, nom_relationnel/1]).~n:- encoding(utf8).~n", []),
          ecrire_cles(S, nom_joint, Cles),
          ecrire_cles(S, nom_relationnel, Relationnelles) ),
        close(S)).
ecrire_cles(S, P, Cles) :-
    (   Cles == [] -> format(S, ":- dynamic ~w/1.~n", [P]) ; true ),     % vide : défini, et non absent
    forall(member(K, Cles), format(S, "~w(~q).~n", [P, K])).
