/*  P3 v0.3 : outils communs des tests (graphes écrits à la main, strate Λ, appel du moteur).

    Le moteur appelé est le moteur réel (oedipamaas/socle) sauf si OEDIPAMAAS_P3_MOTEUR=faux : le modèle de la
    spécification écrit par le testeur (p3v3_modele.pl). Sous « faux », le socle n'est pas chargé par ce module.

    Spécification : SPEC_P3_v03.md (sha 844ffb25ad71259d), SPEC_P3_v02.md ; docs/NOYAU.md.  */
:- module(p3v3_commun,
          [ graphe/2, s/2, lam/6, decide/5, exclure/3, faux/0,
            statut/3, statut/4, resultat/3, resultat/4, preuve1/3, preuve1/4, verif/4, verif/5,
            erreurs/2, valide/1, refuse/1, inclus/3, version_du_noyau/1, empreinte/2, roles/1,
            hyps_lsn/2, appuis_des_atomes/3, avec_graphe_hash/3, niv/2,
            graphe_requete/3, liens_apres_heritage/3, couvert/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(connaissances_essai, []).

faux :- getenv('OEDIPAMAAS_P3_MOTEUR', faux).

:- if(faux).
:- use_module(p3v3_modele).
:- else.
:- use_module(adaptation_04, []).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module('../../oedipamaas/socle/assertions', []).
:- use_module('../../oedipamaas/socle/requetes', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- endif.

% =================================================================================================================
% Les graphes
% =================================================================================================================

% graphe(+Faits0, -Graphe) : chaque assertion reçoit les qualificatifs par défaut (positive, affirmée, représentée, de
% l'auteur), sauf marqueurs neg(A), mod(A, M), por(A, P), enon(A, Q) ; langue(L) (défaut fr) ; les compléments et les
% termes de Λ passent tels quels
graphe(Fs0, G) :-
    ( select(langue(L), Fs0, Fs1) -> true ; L = fr, Fs1 = Fs0 ),
    exclude(marqueur, Fs1, Fs2), include(marqueur, Fs1, Ms),
    findall(Q, ( member(F, Fs2), identifiant(F, A), qualificatif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(F, Fs2), passage_de(F, P) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(L, inconnu)], Fs2, Qs, Ps], G).
marqueur(neg(_)). marqueur(mod(_, _)). marqueur(por(_, _)). marqueur(enon(_, _)).
identifiant(entite(A, _, _), A). identifiant(nom(A, _, _, _), A). identifiant(propriete(A, _, _, _), A).
identifiant(evenement(A, _, _), A). identifiant(relation(A, _, _, _, _), A).
passage_de(entite(_, _, P), P). passage_de(nom(_, _, _, P), P). passage_de(propriete(_, _, _, P), P).
passage_de(evenement(_, _, P), P). passage_de(relation(_, _, _, _, P), P).
qualificatif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualificatif(A, Ms, modalite(A, M)) :- ( memberchk(mod(A, M), Ms) -> true ; M = affirme ).
qualificatif(A, Ms, portee(A, P)) :- ( memberchk(por(A, P), Ms) -> true ; P = represente ).
qualificatif(A, Ms, enonciateur(A, Q)) :- ( memberchk(enon(A, Q), Ms) -> true ; Q = auteur ).

% Λ (v0.3 § 2.1). Un site est site(Passage, Phrase, Rang) : s(N) = site(1, 1, N).
s(N, site(1, 1, N)).

% lam(+N, +V, +L, +E, +Valeurs, -Termes) : le site N du complément (V, L, E) ; Valeurs : des rôles et/ou bot
lam(N, V, L, E, Valeurs, [choix(S, relation, Vs)|Faits]) :-
    s(N, S),
    maplist([R, T]>>( R == bot -> T = bot ; T = role(R) ), Valeurs, Vs),
    findall(fait_en([S=role(R)], role_de_complement(V, L, E, R)), ( member(R, Valeurs), R \== bot ), Faits).

% un rôle décidé sans choix (§ 2.2)
decide(V, L, E, R, fait_en([], role_de_complement(V, L, E, R))).

exclure(N, R, exclu([S=role(R)], justif(cadre, verbnet, essai))) :- s(N, S).

% =================================================================================================================
% Le moteur
% =================================================================================================================

:- if(faux).

version_du_noyau(V) :- m_version(V).
roles(Rs) :- m_roles(Rs).
empreinte(G, H) :- m_empreinte(G, H).
erreurs(G, E) :- m_valider(G, E).
resultat(G, Q, R) :- resultat(G, Q, fr, R).
resultat(G, Q, LQ, R) :- m_satisfaire(G, Q, LQ, R).
verif(G, Q, P, V) :- verif(G, Q, fr, P, V).
verif(G, Q, LQ, P, V) :- m_verifier(G, Q, LQ, P, V).
inclus(Q1, Q2, R) :- m_inclusion(Q1, Q2, R).
graphe_requete(Fs, Cs, Rs) :- m_graphe_requete(Fs, Cs, Rs).
liens_apres_heritage(Cs0, Cs1, Rs) :- m_liens_apres_heritage(Cs0, Cs1, Rs).
couvert(Cs, W) :- m_couvert(Cs, W).

:- else.

k(K) :- adaptation_04:k04(connaissances_essai, [fr, en], K).
version_du_noyau(V) :- satisfaction:version_noyau(V).
roles(Rs) :- requetes:roles(Rs).
empreinte(G, H) :- satisfaction:empreinte(G, H).
erreurs(G, E) :- assertions:valider(G, E).
resultat(G, Q, R) :- resultat(G, Q, fr, R).
resultat(G, Q, LQ, R) :- k(K), satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], R).
verif(G, Q, P, V) :- verif(G, Q, fr, P, V).
verif(G, Q, LQ, P, V) :- k(K), verificateur:verifier(K, G, Q, LQ, P, V).
inclus(Q1, Q2, R) :- k(K), inclusion:inclusion(K, aucune, Q1, Q2, [langue_requete(fr)], R).
graphe_requete(Fs, Cs, Rs) :- requetes_iconclass:graphe_requete(Fs, all, Cs, Rs).
liens_apres_heritage(Cs0, Cs1, Rs) :- requetes_iconclass:liens_apres_heritage(Cs0, Cs1, Rs).
couvert(Cs, W) :- requetes_iconclass:couvert(Cs, W).

:- endif.

statut(G, Q, St) :- resultat(G, Q, resultat(St, _, _)).
statut(G, Q, LQ, St) :- resultat(G, Q, LQ, resultat(St, _, _)).
% la première preuve d'un résultat établi (avec ou sans hypothèses)
preuve1(G, Q, P) :- preuve1(G, Q, fr, P).
preuve1(G, Q, LQ, P) :-
    resultat(G, Q, LQ, resultat(St, [P|_], _)), memberchk(St, [etablie, etablie_sous_hypotheses]).

valide(G) :- erreurs(G, []).
% refusé par une règle, non parce que le terme serait inconnu (sinon un moteur sans Λ passerait le test) : une liste
% d'erreurs non vide sans inconnu/1, ou une erreur de forme levée (lectures.pl : domaine, type, choix inexistant)
refuse(G) :-
    catch(erreurs(G, E), error(Err, _), true),
    (   nonvar(Err) -> ( Err = domain_error(_, _) ; Err = type_error(_, _) ; Err = existence_error(choix, _) ) -> true
    ;   E \== [], \+ member(inconnu(_), E) ).

niv(etablie, 2) :- !.
niv(etablie_sous_hypotheses, 1) :- !.
niv(_, 0).

% les hypothèses de lecture d'une preuve : lsn(Nature, N, V, A) (§ 3.3)
hyps_lsn(preuve(_, _, _, _, _, Hs), L) :-
    findall(lsn(Nat, N, V, A), member(hyp(Nat, lecture_sans_negation(N, V, A)), Hs), L).

% appuis_des_atomes(+Preuve, ?Foncteur, -Appuis) : les appuis des atomes de ce foncteur
appuis_des_atomes(preuve(_, _, _, _, Js, _), F, As) :-
    findall(Ap, ( member(j(_, A, Ap), Js), functor(A, F, _) ), As).

% la même preuve portée sur un autre graphe, avec son empreinte (NOYAU § 6 : que le contrôle visé rejette)
avec_graphe_hash(preuve(I, [N, K, graphe(_), L], R, S, J, H), G, preuve(I, [N, K, graphe(H1), L], R, S, J, H)) :-
    empreinte(G, H1).
