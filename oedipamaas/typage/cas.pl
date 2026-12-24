/*  Les cas d'une requête à partir des domaines des points, et le statut agrégé (docs/ETAPE2_SENS_LIBELLES.md, § 5.2, § 5.3 ;
    INTERPRETATIONS_ADMISSIBLES, § 3.5, définition 10). Module générique ; il n'est branché à aucune couche de codage (§ 9 :
    l'expansion dans la couche appelante attend l'ancre de chaque atome, étape 1). Aucune politique de préférence : les cas sont
    dans l'ordre standard des affectations.

    cas_de_requete(+Source, +Atomes, +Requete, +B, -Resultat)
        Source   un module qui donne domaine(P, Restant, Etat) et meme_point(P1, P2, _) (la ressource chargée, ou un module de test)
        Atomes   [atome_point(Chemin, P)] : la position (requetes:sous_formule/3) de chaque atome lexical type/2, evenement/2 ou
                 propriete/2 et son point
        Requete  requete(Id, Formule)
        B        la borne du nombre de cas (un entier positif, déclaré par la ressource)
        Resultat, dans cet ordre de priorité :
          aucune_interpretation(Points)      un point au moins a un domaine vide (I = ∅) ; aucun cas
          incomplet(borne_des_cas(B), N)     N > B cas : aucun calcul, jamais un choix
          cas(Cas, NonFermes)                Cas = [cas(Affectation, Q)] ; Affectation = [P-V] triée (les points de la ressource) ;
                                             Q = la requête où chaque atome lit le concept V, ou sans_appui (une valeur bot :
                                             sans appel au noyau, § 3.2) ; NonFermes : les points absents de la ressource, dont
                                             l'atome garde son lemme (diagnostic seulement)

    agreger(+Resultats, +Certificat, +NonFermes, -Statut)
        Resultats   [Affectation-S], un par cas, non vide ; S = etablie | etablie_sous_hypotheses(Hs) | ecartee
                    | ecartee_sous_hypotheses(Hs) | contradictoire | non_certifiee | inconnue | incomplet
        Certificat  [Premisse-Fondement] des exclusions et des domaines employés : une prémisse non certaine devient une
                    hypothèse hyp(Nature, connaissance(Premisse, Prov, Cond)) (§ 5.3)
        Statut      incomplet | divergent(Positifs, Negatifs) | etabli | conditionnel(Couverture, Hypotheses) | ecartee
                    | ecartee_sous_hypotheses(Couverture, Hypotheses) | contradictoire | non_certifie | sans_suffisante
                    Couverture = totale | couverture(Cylindres), Cylindres = [[choix(P, Valeurs)]] : une description exacte des
                    cas de ce signe (non minimale). etabli et ecartee demandent un certificat certain et aucun point non fermé ;
                    un point non fermé donne au plus conditionnel, avec point_non_ferme(P) parmi les hypothèses. */
:- module(typage_cas, [ cas_de_requete/5, agreger/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(yall)).

:- meta_predicate cas_de_requete(:, +, +, +, -).

cas_de_requete(_:Source, Atomes, requete(Id, F), B, Resultat) :- !,
    must_be(atom, Source), must_be(list, Atomes), must_be(positive_integer, B),
    findall(P, member(atome_point(_, P), Atomes), Ps0), sort(Ps0, Points),
    findall(P, ( member(P, Points), once(Source:domaine(P, _, _)) ), Presents),
    findall(P, ( member(P, Points), \+ Source:domaine(P, _, _) ), Absents),
    findall(P, ( member(P, Presents), Source:domaine(P, _, vide) ), Vides),
    (   Vides \== []
    ->  Resultat = aucune_interpretation(Vides)
    ;   classes_de_points(Source, Presents, Classes),
        maplist(domaine_de_classe(Source), Classes, Doms),
        foldl([_-D, N0, N1]>>( length(D, L), N1 is N0 * L ), Doms, 1, N),
        (   N > B
        ->  Resultat = incomplet(borne_des_cas(B), N)
        ;   findall(cas(Aff, Q),
                    ( affectation(Doms, Classes, Aff), requete_du_cas(Aff, Atomes, Id, F, Q) ),
                    Cas0),
            sort(Cas0, Cas),
            Resultat = cas(Cas, Absents)
        )
    ).
cas_de_requete(_, _, Requete, _, _) :- type_error(requete, Requete).

% les points présents, groupés par « même point » (clôture de meme_point) : [Representant-[Points]]
classes_de_points(Source, Points, Classes) :-
    findall(R-P, ( member(P, Points), representant(Source, P, R) ), L0), sort(L0, L),
    group_pairs_by_key(L, Classes).

representant(Source, P, R) :- lies(Source, [P], [P], Tous), Tous = [R|_].
lies(_, [], Vus, Vus).
lies(Source, [P|Front], Vus0, Vus) :-
    findall(Q, ( Source:meme_point(P, Q, _) ; Source:meme_point(Q, P, _) ), Qs0), sort(Qs0, Qs),
    subtract(Qs, Vus0, Neufs), append(Neufs, Front, Front1), append(Vus0, Neufs, V1), sort(V1, V2),
    lies(Source, Front1, V2, Vus).

domaine_de_classe(Source, R-Ps, R-D) :-
    findall(Rest, ( member(P, Ps), Source:domaine(P, Rest, _) ), Ds0), sort(Ds0, Ds),
    ( Ds = [D] -> true ; domain_error(meme_point_meme_domaine, Ps-Ds) ),
    ( D \== [] -> true ; domain_error(domaine_non_vide, R) ).

affectation(Doms, Classes, Aff) :-
    maplist([R-D, R-V]>>member(V, D), Doms, Choix),
    findall(P-V, ( member(R-Ps, Classes), memberchk(R-V, Choix), member(P, Ps) ), Aff0), sort(Aff0, Aff).

requete_du_cas(Aff, Atomes, Id, F, Q) :-
    (   member(atome_point(_, P), Atomes), memberchk(P-bot, Aff)
    ->  Q = sans_appui
    ;   foldl({Aff}/[atome_point(Ch, P), F0, F1]>>( memberchk(P-V, Aff) -> remplacer(Ch, F0, V, F1) ; F1 = F0 ), Atomes, F, G),
        Q = requete(Id, G)
    ), !.

remplacer([], A, V, B) :- !, ( remplacer_atome(A, V, B) -> true ; domain_error(atome_lexical, A) ).
remplacer([I|Is], F, V, G) :-
    F =.. [Op, Fs], memberchk(Op, [et, ou]), !,
    nth1(I, Fs, Fi, Reste), remplacer(Is, Fi, V, Gi), nth1(I, Gs, Gi, Reste), G =.. [Op, Gs].
remplacer(Ch, F, _, _) :- domain_error(chemin_dans_la_formule, Ch-F).

remplacer_atome(type(X, _), V, type(X, V)).
remplacer_atome(evenement(X, _), V, evenement(X, V)).
remplacer_atome(propriete(X, _), V, propriete(X, V)).

% --- l'agrégation (définition 10) ---------------------------------------------------------------------------------------

agreger(Resultats, Certificat, NonFermes, Statut) :-
    must_be(list, Resultats), must_be(list, Certificat), must_be(list, NonFermes),
    ( Resultats \== [] -> true ; domain_error(liste_de_cas_non_vide, Resultats) ),
    forall(member(_-S, Resultats), ( statut_connu(S) -> true ; domain_error(statut_d_un_cas, S) )),
    partition([_-S]>>positif(S), Resultats, Pos, _),
    partition([_-S]>>negatif(S), Resultats, Neg, _),
    hypotheses(Certificat, NonFermes, Resultats, Hyps),
    length(Resultats, N), length(Pos, NP), length(Neg, NN),
    (   member(_-incomplet, Resultats) -> Statut = incomplet
    ;   NP > 0, NN > 0 -> pairs_keys(Pos, AP), pairs_keys(Neg, AN), Statut = divergent(AP, AN)
    ;   NP =:= N
    ->  ( forall(member(_-S, Resultats), S == etablie), Hyps == [] -> Statut = etabli ; Statut = conditionnel(totale, Hyps) )
    ;   NP > 0 -> cylindres(Pos, Resultats, C), Statut = conditionnel(couverture(C), Hyps)
    ;   NN =:= N
    ->  ( forall(member(_-S, Resultats), S == ecartee), Hyps == [] -> Statut = ecartee
        ; Statut = ecartee_sous_hypotheses(totale, Hyps) )
    ;   NN > 0 -> cylindres(Neg, Resultats, C2), Statut = ecartee_sous_hypotheses(couverture(C2), Hyps)
    ;   member(_-contradictoire, Resultats) -> Statut = contradictoire
    ;   member(_-non_certifiee, Resultats) -> Statut = non_certifie
    ;   Statut = sans_suffisante
    ).

statut_connu(etablie).
statut_connu(etablie_sous_hypotheses(_)).
statut_connu(ecartee).
statut_connu(ecartee_sous_hypotheses(_)).
statut_connu(contradictoire).
statut_connu(non_certifiee).
statut_connu(inconnue).
statut_connu(incomplet).
positif(etablie).
positif(etablie_sous_hypotheses(_)).
negatif(ecartee).
negatif(ecartee_sous_hypotheses(_)).

hypotheses(Certificat, NonFermes, Resultats, Hyps) :-
    findall(hyp(Nature, connaissance(Pr, Prov, Cond)), member(Pr-hypothese(Nature, Prov, Cond), Certificat), H1),
    forall(member(Pr-F, Certificat), ( fondement_connu(F) -> true ; domain_error(fondement, Pr-F) )),
    findall(point_non_ferme(P), member(P, NonFermes), H2),
    findall(H, ( member(_-S, Resultats), ( S = etablie_sous_hypotheses(Hs) ; S = ecartee_sous_hypotheses(Hs) ), member(H, Hs) ), H3),
    append([H1, H2, H3], H0), sort(H0, Hyps).

fondement_connu(attestee(_)).
fondement_connu(atteste(_, _)).              % un lien lexical attesté par accord (§ 4.7) : certain, aucune hypothèse
fondement_connu(postulat(_, _)).
fondement_connu(hypothese(_, _, _)).

% la description exacte des cas d'un signe : un cylindre par affectation, puis fusion des cylindres qui ne diffèrent que sur un
% point ; un choix égal au domaine entier est retiré
cylindres(Signe, Tous, Cylindres) :-
    pairs_keys(Signe, Affs), pairs_keys(Tous, ToutesAffs),
    maplist([Aff, C]>>maplist([P-V, P-[V]]>>true, Aff, C), Affs, C0), sort(C0, C1),
    fusionner(C1, C2),
    findall(P-V, ( member(A, ToutesAffs), member(P-V, A) ), PV0), sort(PV0, PV), group_pairs_by_key(PV, Doms),
    maplist({Doms}/[C, Cy]>>findall(choix(P, Vs), ( member(P-Vs, C), memberchk(P-D, Doms), Vs \== D ), Cy), C2, C3),
    sort(C3, Cylindres).

fusionner(Cs0, Cs) :-
    (   select(A, Cs0, R0), select(B, R0, R), fusion(A, B, AB)
    ->  sort([AB|R], Cs1), fusionner(Cs1, Cs)
    ;   Cs = Cs0
    ).

fusion(A, B, AB) :-
    maplist([P-_, P-_]>>true, A, B),
    findall(P, ( member(P-Va, A), memberchk(P-Vb, B), Va \== Vb ), [D]),
    maplist({B, D}/[P-V, P-W]>>( P == D -> memberchk(P-Vb, B), union(V, Vb, U), sort(U, W) ; W = V ), A, AB).
