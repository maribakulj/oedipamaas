/*  Les lectures concurrentes, en faits contextualisés (Maxwell et Kaplan, 1991 ; docs/PRINCIPES_INTERPRETATION.md, § 2 ;
    spécification de l'étape 1, §§ 2, 11 (A1, A2, A3, A5, A6)). Module général : aucune langue, aucun vocabulaire, aucun atome de
    requête n'est connu ici. La grammaire qui ouvre les sites et la mise en forme des requêtes sont à l'appelant.

    Les faits (une liste) :
      choix(Site, Dimension, Valeurs)                    un site ouvert dans toutes les lectures ;
      fait_en(Contexte, choix(Site, Dimension, Valeurs)) un site ouvert sous Contexte seulement (son contexte d'ouverture, ctx) ;
      fait_en(Contexte, Fait)                            Fait vaut dans les lectures qui satisfont Contexte ;
      exclu(Contexte, justif(Principe, Source, Provenance))
                                                         aucune lecture admissible ne satisfait Contexte ;
      exclusion_non_attestee(Contexte, Justification)    un indice, gardé et jamais appliqué (PRINCIPES_INTERPRETATION, § 3.2) ;
      prefere(Contexte, justif(Principe, Source, Provenance))
                                                         une préférence (accord pronom-antécédent, expression figée) : elle n'entre
                                                         ni dans la suffisante, ni dans la nécessaire, ni dans le statut (§ 13).

    Formes exigées (sinon une erreur : aucun fait n'est ignoré ni corrigé) :
      Site      site(Partie, Phrase, Rang), trois entiers positifs ou nuls ;
      Contexte  une liste de Site=Valeur, triée et sans doublon (l'ordre standard des termes) ; [] : toutes les lectures ;
      Valeurs   une liste non vide, sans doublon, de termes clos ; la valeur bot (inventaire non déclaré complet) n'ajoute aucun
                fait et ne porte aucune exclusion ;
      un mot peut porter plusieurs choix de dimensions différentes si leurs valeurs sont disjointes (sinon Site=Valeur ne
      désignerait pas un choix) ;
      les contextes d'ouverture forment un arbre : ctx d'un site est [] ou le contexte d'ouverture d'un autre site augmenté d'une
      de ses valeurs.

    Une lecture grammaticale donne une valeur à chaque site ouvert sous elle, et à lui seul ; elle est admissible si elle ne
    satisfait le contexte d'aucune exclusion. L'affectation d'une lecture est la liste triée de ses Site=Valeur.

    lectures_admissibles/2 et faits_de_la_lecture/3 servent au diagnostic et aux tests. La production emploie temoin_admissible/2 et
    analyser_lectures/2, qui ne développent pas les lectures.  */
:- module(lectures, [ lectures_admissibles/2,     % +Faits, -Affectations
                      faits_de_la_lecture/3,      % +Faits, +Affectation, -Liste
                      temoin_admissible/2,        % +Faits, -Affectation
                      analyser_lectures/2,        % +Faits, -Analyse
                      variable_locale/3,          % +Site, +K, -v(Nom)
                      borne_des_lectures/1,       % -Borne
                      produit_des_arites/2        % +Formules, -Produit
                    ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(ordsets)).

% --- La borne (A5) --------------------------------------------------------------------------------------------------------------

borne_des_lectures(4096).

% produit_des_arites(+Formules, -Produit) : le produit des arités de tous les « ou » des formules (la suffisante et la nécessaire
% d'une ligne : un seul produit pour la ligne). La liste vide vaut 1.
produit_des_arites(Fs, P) :- must_be(list, Fs), foldl(arites, Fs, 1, P).

arites(F, P0, P) :- must_be(nonvar, F), arites_(F, P0, P).
arites_(et(Fs), P0, P) :- !, foldl(arites, Fs, P0, P).
arites_(ou(Fs), P0, P) :- !, length(Fs, N), P1 is P0 * N, foldl(arites, Fs, P1, P).
arites_(_, P, P).

% --- Les variables locales à un site (A6) ----------------------------------------------------------------------------------------

% variable_locale(+Site, +K, -V) : la K-ième variable propre au site (lecture distributive, antécédent) ; le nom est tiré de
% l'identifiant du site et ne touche pas au schéma des variables de mots (e_P_I, v_P_I).
variable_locale(site(P, Ph, R), K, v(Nom)) :-
    must_be(nonneg, P), must_be(nonneg, Ph), must_be(nonneg, R), must_be(nonneg, K),
    atomic_list_concat([l, P, Ph, R, K], '_', Nom).

site_de_la_variable(v(Nom), site(P, Ph, R)) :-
    atom(Nom), atomic_list_concat([l, AP, APh, AR, AK], '_', Nom),
    maplist(entier, [AP, APh, AR, AK], [P, Ph, R, _]).
entier(A, N) :- atom_number(A, N), integer(N).

% --- Le modèle : les faits contrôlés ------------------------------------------------------------------------------------------------
%
% modele(Sites, Faits, Exclusions)
%   Sites       liste ordonnée (parents d'abord, puis l'ordre canonique : site, dimension) de s(Site, Dimension, Valeurs, Ctx)
%   Faits       liste de f(Cloture, Fait) : Cloture est le contexte du fait, augmenté des contextes d'ouverture de ses sites
%   Exclusions  liste de contextes clos (leur cloture)

modele(Termes, modele(Sites, Faits, Exclusions)) :-
    must_be(list, Termes),
    maplist(controler_terme, Termes),
    findall(s(S, D, Vs, C), ( member(T, Termes), declaration(T, S, D, Vs0, C), sort(Vs0, Vs) ), Sites0),
    controler_sites(Sites0),
    maplist(controler_contexte(Sites0), Termes),
    controler_arbre(Sites0),
    ordonner_sites(Sites0, Sites),
    findall(f(Cl, F), ( member(fait_en(C, F), Termes), F \= choix(_, _, _), cloture(Sites, C, Cl) ), Faits0),
    sort(Faits0, Faits),
    findall(Cl, ( member(exclu(C, _), Termes), cloture(Sites, C, Cl) ), Exclusions0),
    sort(Exclusions0, Exclusions).

declaration(choix(S, D, Vs), S, D, Vs, []).
declaration(fait_en(C, choix(S, D, Vs)), S, D, Vs, C).

controler_terme(T) :- must_be(nonvar, T), controler_terme_(T), !.
controler_terme(T) :- domain_error(fait_des_lectures, T).

controler_terme_(choix(S, D, Vs)) :- !, controler_choix(S, D, Vs).
controler_terme_(fait_en(C, F)) :- !,
    controler_forme_du_contexte(C),
    must_be(ground, F),
    ( F = choix(S, D, Vs) -> controler_choix(S, D, Vs) ; true ).
controler_terme_(exclu(C, J)) :- !, controler_forme_du_contexte(C), controler_justification(J).
controler_terme_(exclusion_non_attestee(C, J)) :- !, controler_forme_du_contexte(C), controler_justification(J).
controler_terme_(prefere(C, J)) :- controler_forme_du_contexte(C), controler_justification(J).

controler_choix(S, D, Vs) :-
    controler_site(S),
    must_be(oneof([structure, coordination, portee, voix, argument, relation, antecedent, designe, sens]), D),
    must_be(list, Vs), must_be(ground, Vs),
    ( Vs == [] -> domain_error(domaine_non_vide, Vs) ; true ),
    sort(Vs, Ws), length(Vs, N), ( length(Ws, N) -> true ; domain_error(domaine_sans_doublon, Vs) ).

controler_site(S) :-
    ( nonvar(S), S = site(P, Ph, R) -> must_be(nonneg, P), must_be(nonneg, Ph), must_be(nonneg, R) ; type_error(site, S) ).

% le principe est un atome : les deux documents qui le nomment (p1..p6 et diathese ; les noms des contraintes du § 3.1) ne donnent
% pas la même liste, aucune n'est imposée ici
controler_justification(J) :-
    ( nonvar(J), J = justif(Principe, Source, Provenance) -> must_be(atom, Principe), must_be(ground, Source-Provenance)
    ; type_error(justification, J) ).

controler_forme_du_contexte(C) :-
    must_be(list, C), must_be(ground, C),
    ( forall(member(X, C), X = (site(_, _, _)=_)) -> true ; type_error(contexte, C) ),
    ( sort(C, C) -> true ; domain_error(contexte_trie, C) ).

controler_sites(Sites) :-
    findall(S-D, member(s(S, D, _, _), Sites), Cles0), msort(Cles0, Cles),
    ( append(_, [X, Y|_], Cles), X == Y -> domain_error(site_declare_une_fois, X) ; true ),
    (   member(s(S1, D1, V1, _), Sites), member(s(S2, D2, V2, _), Sites), S1 == S2, D1 @< D2, ord_intersect(V1, V2)
    ->  domain_error(valeurs_disjointes_entre_dimensions, S1)
    ;   true
    ).

controler_contexte(Sites, Terme) :-
    ( contexte_de(Terme, C) -> controler_references(Sites, C) ; true ).
contexte_de(fait_en(C, _), C).
contexte_de(exclu(C, _), C).
contexte_de(exclusion_non_attestee(C, _), C).
contexte_de(prefere(C, _), C).

% chaque Site=Valeur désigne un choix déclaré ; aucun choix n'est pris deux fois ; rien ne pend à bot
controler_references(Sites, C) :-
    forall(member(S=V, C),
           ( cle_du_choix(Sites, S=V, _) -> ( V == bot -> domain_error(contexte_sans_bot, C) ; true )
           ; existence_error(choix, S=V) )),
    findall(K, ( member(X, C), cle_du_choix(Sites, X, K) ), Ks0), msort(Ks0, Ks),
    ( append(_, [A, B|_], Ks), A == B -> domain_error(contexte_une_valeur_par_choix, C) ; true ).

cle_du_choix(Sites, S=V, S-D) :- member(s(S, D, Vs, _), Sites), ord_memberchk(V, Vs), !.

% les contextes d'ouverture forment un arbre (A1) : ctx est [] ou ctx(parent) augmenté d'une valeur du parent
controler_arbre(Sites) :- maplist(controler_ouverture(Sites), Sites).
controler_ouverture(Sites, s(S, D, _, C)) :-
    (   C == [] -> true
    ;   select(X, C, Reste),
        cle_du_choix(Sites, X, Sp-Dp), \+ ( Sp == S, Dp == D ),
        memberchk(s(Sp, Dp, _, Reste), Sites)
    ->  true
    ;   domain_error(contexte_d_ouverture_en_arbre, S-C)
    ).

% parents d'abord : un contexte d'ouverture est strictement plus court que celui de ses enfants
ordonner_sites(Sites0, Sites) :-
    map_list_to_pairs([s(S, D, _, C), N-S-D]>>length(C, N), Sites0, Ps),
    keysort(Ps, Ps1), pairs_values(Ps1, Sites).

% le contexte augmenté des contextes d'ouverture de ses sites (les contextes d'ouverture sont déjà clos : l'arbre). Un contexte
% dont la clôture prend deux valeurs d'un même choix n'est satisfait par aucune lecture : c'est une erreur
cloture(Sites, C, Cl) :-
    findall(X, ( member(S=V, C), ( X = (S=V) ; member(s(S, _, Vs, Ctx), Sites), ord_memberchk(V, Vs), member(X, Ctx) ) ), Xs),
    sort(Xs, Cl),
    findall(K, ( member(Y, Cl), cle_du_choix(Sites, Y, K) ), Ks0), msort(Ks0, Ks),
    ( append(_, [A, B|_], Ks), A == B -> domain_error(contexte_satisfiable, C) ; true ).

% --- L'admissibilité ----------------------------------------------------------------------------------------------------------------

% completer(+Sites, +Impose, +Exclusions, +Partielle0, -Affectation) : une affectation complète des sites (parents d'abord) qui
% ouvre et prend chaque choix de Impose et ne satisfait aucune exclusion
completer(Sites, Impose, Excl, Affectation) :-
    \+ memberchk([], Excl),
    completer_(Sites, Impose, Excl, [], Affectation),
    ord_subset(Impose, Affectation).
completer_([], _, _, A, A).
completer_([s(S, _, Vs, Ctx)|Ss], Impose, Excl, A0, A) :-
    (   ord_subset(Ctx, A0)
    ->  ( member(S=Vf, Impose), ord_memberchk(Vf, Vs) -> V = Vf ; member(V, Vs) ),
        ord_add_element(A0, S=V, A1),
        \+ ( member(E, Excl), memberchk(S=V, E), ord_subset(E, A1) ),
        completer_(Ss, Impose, Excl, A1, A)
    ;   completer_(Ss, Impose, Excl, A0, A)
    ).

% les composantes : les sites liés par un contexte d'ouverture ou par une exclusion ; elles se résolvent séparément, sans quoi une
% contradiction entre deux sites ferait parcourir le produit de tous les autres
composantes(modele(Sites, _, Excl), Comps) :-
    findall(Ks, ( member(s(S, D, _, C), Sites), C \== [], cles(Sites, C, Kc), sort([S-D|Kc], Ks) ), Liens1),
    findall(Ks, ( member(E, Excl), E \== [], cles(Sites, E, Ks) ), Liens2),
    findall([S-D], member(s(S, D, _, _), Sites), Seuls),
    append([Liens1, Liens2, Seuls], Liens),
    fusionner(Liens, Groupes),
    maplist(composante(Sites, Excl), Groupes, Comps).

cles(Sites, C, Ks) :- findall(K, ( member(X, C), cle_du_choix(Sites, X, K) ), Ks0), sort(Ks0, Ks).

fusionner([], []).
fusionner([G|Gs], R) :-
    (   select(H, Gs, Autres), ord_intersect(G, H)
    ->  ord_union(G, H, GH), fusionner([GH|Autres], R)
    ;   R = [G|R1], fusionner(Gs, R1)
    ).

composante(Sites, Excl, Cles, comp(Cles, SitesC, ExclC)) :-
    include(site_de_la_composante(Cles), Sites, SitesC),
    include(exclusion_de_la_composante(Sites, Cles), Excl, ExclC).
% (aucune lambda à variable globale : sous library(yall) déjà chargée, l'expansion à la compilation la rendrait locale)
site_de_la_composante(Cles, s(S, D, _, _)) :- memberchk(S-D, Cles).
exclusion_de_la_composante(Sites, Cles, E) :- cles(Sites, E, Ks), ord_intersect(Ks, Cles).
choix_du_site(Sites, S=V) :- member(s(S, _, Vs, _), Sites), ord_memberchk(V, Vs).

% possible(+Modele, +Composantes, +Impose) : il existe une lecture admissible qui satisfait Impose
possible(modele(Sites, _, Excl), Comps, Impose) :-
    \+ memberchk([], Excl),
    cles(Sites, Impose, Ki),
    forall(member(comp(Cles, SitesC, ExclC), Comps),
           (   ord_intersect(Cles, Ki)
           ->  include(choix_du_site(SitesC), Impose, ImposeC),
               once(completer(SitesC, ImposeC, ExclC, _))
           ;   once(completer(SitesC, [], ExclC, _))
           )).

temoin_admissible(Termes, Affectation) :-
    modele(Termes, M),
    composantes(M, Comps),
    temoin(M, Comps, Affectation).

temoin(modele(_, _, Excl), Comps, Affectation) :-
    \+ memberchk([], Excl),
    maplist([comp(_, S, E), A]>>once(completer(S, [], E, A)), Comps, As),
    ord_union(As, Affectation).

% --- Le diagnostic : les lectures développées ----------------------------------------------------------------------------------------

lectures_admissibles(Termes, Affectations) :-
    modele(Termes, modele(Sites, _, Excl)),
    findall(A, completer(Sites, [], Excl, A), As),
    sort(As, Affectations).

% (toute lecture grammaticale complète est acceptée, admissible ou non ; une affectation partielle ou étrangère est une erreur)
faits_de_la_lecture(Termes, Affectation, Liste) :-
    modele(Termes, modele(Sites, Faits, _)),
    must_be(list, Affectation),
    sort(Affectation, A),
    ( completer(Sites, A, [], A) -> true ; domain_error(lecture_grammaticale, Affectation) ),
    findall(F, ( member(f(C, F), Faits), ord_subset(C, A) ), Fs),
    sort(Fs, Liste).

% --- L'analyse : témoin, arbre des contextes, désaccords -------------------------------------------------------------------------------
%
% analyser_lectures(+Faits, -Analyse) : Analyse = analyse(Temoin, Arbre, Restants, Raisons)
%   Temoin     temoin(Affectation) : une lecture admissible complète ; aucun s'il n'en existe pas
%   Arbre      noeud(Faits, Sites) : les faits de contexte exactement ce nœud, et les sites ouverts sous lui, chacun
%              ouvert(Site, Dimension, Branches) avec Branches = [Valeur-Noeud] pour les valeurs restantes (A1). Un fait dont le
%              contexte n'est pas un nœud (conjonction de sites indépendants) n'est pas dans l'arbre : la nécessaire en est plus
%              faible, jamais plus forte
%   Restants   les faits d'au moins une lecture admissible, triés (le contenu de la suffisante : options entières)
%   Raisons    triées : lectures_en_desaccord(Site) (A3 : les sous-arbres d'un site ne sont pas syntaxiquement identiques ; et
%              § 13 : un fait dont le contexte cite plusieurs sites qui ne sont pas sur un même chemin de l'arbre, sauf si chacun
%              n'a qu'une option restante) et aucune_lecture_admissible(Site) (A2, seulement quand R_adm est vide : un site vidé sous
%              un contexte, R_adm non vide, écarte ce contexte comme le ferait une exclusion)
% A2 : sans lecture admissible, les exclusions sont déclarées inopérantes pour cet ensemble de faits : l'arbre et Restants sont
% calculés sur les lectures grammaticales, et la raison le dit. Jamais un ensemble vide de branches.
analyser_lectures(Termes, analyse(Temoin, Arbre, Restants, Raisons)) :-
    modele(Termes, M),
    composantes(M, Comps),
    (   temoin(M, Comps, A)
    ->  Temoin = temoin(A), M1 = M, Comps1 = Comps, Vides = []
    ;   Temoin = aucun,
        sites_sans_lecture(M, Vides),
        M = modele(Sites, Faits, _), M1 = modele(Sites, Faits, []), composantes(M1, Comps1)
    ),
    arbre(M1, Comps1, [], Arbre),
    M1 = modele(Sites1, Faits1, _),
    findall(F, ( member(f(C, F), Faits1), possible(M1, Comps1, C) ), Restants0),
    sort(Restants0, Restants),
    desaccords(Sites1, Arbre, Desaccords0),
    desaccords_des_contextes_joints(Sites1, Faits1, M1, Comps1, Arbre, Joints),
    ord_union(Desaccords0, Joints, Desaccords),
    findall(lectures_en_desaccord(S), member(S, Desaccords), R1),
    findall(aucune_lecture_admissible(S), member(S, Vides), R2),
    append(R1, R2, R0), sort(R0, Raisons).

% § 13 (contexte joignant plusieurs sites) : un fait possible dont le contexte clos n'est celui d'aucun nœud de l'arbre n'est pas sur
% un seul chemin ; il n'est pas dans la nécessaire. Si l'un des choix qu'il cite a plus d'une option restante, tous les sites cités
% sont en désaccord
desaccords_des_contextes_joints(Sites, Faits, M, Comps, Arbre, Ss) :-
    findall(C, contexte_de_noeud(Arbre, [], C), Noeuds0), sort(Noeuds0, Noeuds),
    findall(K-N, ( options_restantes(Arbre, K, N) ), Restantes),
    findall(S, ( member(f(C, _), Faits), C \== [], \+ ord_memberchk(C, Noeuds), possible(M, Comps, C),
                 plusieurs_options(Sites, Restantes, C), member(S=_, C) ), Ss0),
    sort(Ss0, Ss).

contexte_de_noeud(noeud(_, _), C, C).
contexte_de_noeud(noeud(_, Ouverts), C, C2) :-
    member(ouvert(S, _, Branches), Ouverts), member(V-N, Branches), ord_add_element(C, S=V, C1), contexte_de_noeud(N, C1, C2).

options_restantes(noeud(_, Ouverts), K, N) :-
    member(ouvert(S, D, Branches), Ouverts),
    (   K = S-D, length(Branches, N)
    ;   member(_-Noeud, Branches), options_restantes(Noeud, K, N)
    ).

plusieurs_options(Sites, Restantes, C) :-
    member(X, C), cle_du_choix(Sites, X, K), member(K-N, Restantes), N > 1, !.

% les sites à nommer quand R_adm est vide : ceux dont chaque valeur est exclue à elle seule ; à défaut (exclusions conjointes),
% tous les sites que citent les exclusions
sites_sans_lecture(modele(Sites, _, Excl), Ss) :-
    findall(S, ( member(s(S, _, Vs, Ctx), Sites),
                 forall(member(V, Vs), ( ord_add_element(Ctx, S=V, C), member(E, Excl), ord_subset(E, C) )) ), Ss0),
    (   Ss0 \== [] -> sort(Ss0, Ss)
    ;   findall(S, ( member(E, Excl), member(S=_, E) ), Ss1), sort(Ss1, Ss),
        ( Ss == [] -> domain_error(exclusion_d_un_site, Excl) ; true )
    ).

arbre(M, Comps, Ctx, noeud(Ici, Ouverts)) :-
    M = modele(Sites, Faits, _),
    findall(F, member(f(Ctx, F), Faits), Ici0), sort(Ici0, Ici),
    findall(S-D-Vs, member(s(S, D, Vs, Ctx), Sites), Ss0), sort(Ss0, Ss),
    maplist(site_ouvert(M, Comps, Ctx), Ss, Ouverts).

site_ouvert(M, Comps, Ctx, S-D-Vs, ouvert(S, D, Branches)) :-
    findall(V-N, ( member(V, Vs), ord_add_element(Ctx, S=V, C), possible(M, Comps, C), arbre(M, Comps, C, N) ), Branches).

% --- L'identité syntaxique des sous-arbres (A3) -------------------------------------------------------------------------------------
%
% Forme canonique : aplatir, trier, dédoublonner, renommer les seules variables locales aux sites de la branche (le site comparé et
% ceux qui s'ouvrent sous lui) ; les variables partagées ne se renomment pas ; aucune normalisation de sens.

desaccords(Sites, Arbre, Ss) :-
    findall(S, desaccord(Sites, Arbre, S), Ss0), sort(Ss0, Ss).

desaccord(Sites, noeud(_, Ouverts), S) :-
    member(ouvert(Site, _, Branches), Ouverts),
    (   findall(F, ( member(_-N, Branches), forme_de_branche(Sites, Site, N, F) ), Fs), sort(Fs, [_, _|_]), S = Site
    ;   member(_-N, Branches), desaccord(Sites, N, S)
    ).

forme_de_branche(Sites, Site, Noeud, Forme) :-
    descendants(Sites, Site, Locaux),
    conjoints(Noeud, Cs0),
    canonique(et(Cs0), F1),
    renommer(Locaux, F1, F2),
    canonique(F2, Forme).

% les sites ouverts sous Site, et lui-même : ceux dont les variables locales sont propres à une branche
descendants(Sites, Site, Ds) :-
    findall(S, ( member(s(S, _, _, Ctx), Sites), memberchk(Site=_, Ctx) ), Ds0),
    sort([Site|Ds0], Ds).

% le nœud comme liste de conjoints : ses faits, puis pour chaque site ouvert le « ou » de ses branches
conjoints(noeud(Faits, Ouverts), Cs) :-
    maplist(disjonction, Ouverts, Ds),
    append(Faits, Ds, Cs).
disjonction(ouvert(_, _, Branches), ou(Fs)) :-
    maplist([_-N, et(Cs)]>>conjoints(N, Cs), Branches, Fs).

% aplatir, trier, dédoublonner ; un « et » ou un « ou » d'un seul élément est cet élément
canonique(et(Fs), G) :- !, canonique_liste(et, Fs, G).
canonique(ou(Fs), G) :- !, canonique_liste(ou, Fs, G).
canonique(F, F).

canonique_liste(Op, Fs, G) :-
    maplist(canonique, Fs, Gs0),
    foldl(aplatir(Op), Gs0, Gs1, []),
    sort(Gs1, Gs),
    ( Gs = [U] -> G = U ; G =.. [Op, Gs] ).

aplatir(Op, F, L0, L) :-
    (   F =.. [Op, Fs], is_list(Fs) -> append(Fs, L, L0) ; L0 = [F|L] ).

% les variables locales renommées dans l'ordre de leur première rencontre, les membres d'un « et » et d'un « ou » étant d'abord
% rangés sans leurs noms. Deux formes égales ne diffèrent que par ces noms ; deux formes qui ne diffèrent que par ces noms peuvent
% rester distinctes (à rang égal) : le désaccord est alors signalé, ce qui n'ajoute que des abstentions
renommer(Locaux, F, G) :-
    ranger(Locaux, F, F1),
    renommer_(F1, Locaux, G, 1-[], _).

ranger(Locaux, F, G) :-
    (   ( F = et(Fs) ; F = ou(Fs) )
    ->  F =.. [Op, _], maplist(ranger(Locaux), Fs, Gs0),
        map_list_to_pairs(sans_noms(Locaux), Gs0, Ps0), keysort(Ps0, Ps), pairs_values(Ps, Gs),
        G =.. [Op, Gs]
    ;   G = F
    ).

sans_noms(Locaux, T, E) :-
    (   locale(Locaux, T) -> E = v(locale)
    ;   compound(T) -> T =.. [N|As], maplist(sans_noms(Locaux), As, Es), E =.. [N|Es]
    ;   E = T
    ).

locale(Locaux, T) :- compound(T), T = v(_), site_de_la_variable(T, S), memberchk(S, Locaux).

renommer_(T, Locaux, R, E0, E) :-
    (   locale(Locaux, T)
    ->  E0 = K-Vus,
        (   memberchk(T-R0, Vus) -> R = R0, E = E0
        ;   R = v(locale(K)), K1 is K + 1, E = K1-[T-R|Vus]
        )
    ;   compound(T)
    ->  T =.. [N|As], foldl(renommer_arg(Locaux), As, Bs, E0, E), R =.. [N|Bs]
    ;   R = T, E = E0
    ).

renommer_arg(Locaux, A, B, E0, E) :- renommer_(A, Locaux, B, E0, E).
