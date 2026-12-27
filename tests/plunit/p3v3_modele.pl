/*  P3 v0.3 : le « faux moteur conforme », un modèle de la spécification écrit par le testeur, sans lire le code de
    l'implémenteur. Il sert à deux choses :
      - montrer que les attendus des tests sont satisfiables ensemble (OEDIPAMAAS_P3_MOTEUR=faux) ;
      - servir de modèle de comparaison au différentiel génératif (test_p3v3_proprietes.pl).
    Ce n'est PAS la référence indépendante du § 8.2 (satisfaction_reference.pl, écrite par un autre agent) et ce n'est
    pas l'oracle. Il ne traite que le sous-ensemble employé par les tests : atomes type, evenement, role, complement ;
    formules et/ou ; pas de contraintes, pas d'alternative, pas de polysémie.

    Sources : /home/user/donnees/etudes/p3_preposition_2412/SPEC_P3_v03.md (§ 2, § 3, § 4.3, § 4.4, § 4.5, § 8.1),
    SPEC_P3_v02.md (§ 3, § 7), docs/NOYAU.md (§ 1, § 1.1, § 4).

    Les lectures sont développées (définition du § 3.3 : N1-certain = « T_i pour toute i ») : le modèle n'emploie NI
    la formule ReqTous NI le lemme N. N1-possible suit la sur-approximation N1-poss' du § 3.3.

    Fautes injectables (OEDIPAMAAS_P3_FAUTE=i1 … i9, les injections I1 à I9 du § 6.3) : pour vérifier que les tests
    savent échouer, faute de pouvoir écrire des motifs sur un code que le testeur ne lit pas.  */
:- module(p3v3_modele, [ m_satisfaire/4, m_valider/2, m_verifier/5, m_inclusion/3, m_version/1, m_empreinte/2,
                         m_graphe_requete/3, m_liens_apres_heritage/3, m_couvert/2, m_roles/1,
                         m_decide/2, m_dom/3, m_lecture_fausse/4 ]).
:- encoding(utf8).
:- use_module(connaissances_essai, []).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(ordsets)).

faute(F) :- getenv('OEDIPAMAAS_P3_FAUTE', F).

m_version('noyau 0.5').
m_roles([agent, patient, theme, instrument, destinataire, lieu, destination, source, accompagnement, beneficiaire, sujet]).
m_empreinte(G, H) :- msort(G, S), variant_sha1(S, H).

% =================================================================================================================
% La validation (v0.2 § 3.1 ; v0.3 § 2.1, Λ1 à Λ6)
% =================================================================================================================

m_valider(G, Es) :- findall(E, erreur(G, E), Es0), sort(Es0, Es).

est_lambda(choix(_, _, _)).
est_lambda(fait_en(_, _)).
est_lambda(exclu(_, _)).
est_lambda(prefere(_, _)).
est_lambda(exclusion_non_attestee(_, _)).
est_lambda(role_de_complement(_, _, _, _)).

erreur(G, entite_inconnue(complement(V, L, E))) :- member(complement(V, L, E), G), \+ member(entite(E, _, _), G).
erreur(G, evenement_inconnu(complement(V, L, E))) :- member(complement(V, L, E), G), \+ member(evenement(V, _, _), G).
erreur(G, mot(complement(V, L, E))) :- member(complement(V, L, E), G), \+ ( atom(L), L \== '' ).
erreur(G, lambda(forme(F))) :-
    member(F, G), est_lambda(F), \+ forme_lambda(F).
erreur(G, lambda(valeur(S, V))) :-                                                    % Λ2
    member(choix(S, _, Vs), G), member(V, Vs), \+ valeur_valide(V).
erreur(G, lambda(site_en_double(S))) :-
    findall(S0, member(choix(S0, _, _), G), Ss), msort(Ss, M), append(_, [S, S|_], M).
erreur(G, lambda(fait_manquant(S, R))) :-                                            % Λ3 : une fois par valeur role(R)
    member(choix(S, _, Vs), G), member(role(R), Vs),
    findall(x, member(fait_en([S=role(R)], role_de_complement(_, _, _, R)), G), Xs), Xs \= [_].
erreur(G, lambda(contexte(F))) :-                                                    % Λ3 : le rôle du fait est la valeur
    member(F, G), F = fait_en(C, role_de_complement(_, _, _, R)), C \== [],
    \+ ( C = [S=role(R)], member(choix(S, _, Vs), G), memberchk(role(R), Vs) ).
erreur(G, complement_absent(role_de_complement(V, L, E, R))) :-                      % Λ4
    member(fait_en(_, role_de_complement(V, L, E, R)), G), \+ member(complement(V, L, E), G).
erreur(G, lambda(site_melange(S))) :-                                                % Λ4 : un même (V, L, E)
    findall(S0-t(V, L, E), member(fait_en([S0=_], role_de_complement(V, L, E, _)), G), Ps0), sort(Ps0, Ps),
    group_pairs_by_key(Ps, Gr), member(S-Ts, Gr), Ts = [_, _|_].
erreur(G, lambda(exclusion_multiple(C))) :- member(exclu(C, _), G), C \= [_].        % Λ5
erreur(G, lambda(exclusion_inconnue(S=V))) :-
    member(exclu([S=V], _), G), \+ ( member(choix(S, _, Vs), G), memberchk(V, Vs), V \== bot ).
erreur(G, aucune_lecture_admissible(S)) :-                                           % Λ6
    member(choix(S, _, _), G), m_dom(G, S, []).

forme_lambda(choix(site(P, Ph, R), relation, Vs)) :-
    integer(P), integer(Ph), integer(R), P >= 0, Ph >= 0, R >= 0, is_list(Vs), Vs \== [], sort(Vs, S), same_length(S, Vs).
forme_lambda(fait_en(C, role_de_complement(V, L, E, R))) :- is_list(C), atom(V), atom(L), atom(E), atom(R).
forme_lambda(exclu(C, justif(P, _, _))) :- is_list(C), atom(P).
forme_lambda(prefere(C, justif(_, _, _))) :- is_list(C).
forme_lambda(exclusion_non_attestee(C, justif(_, _, _))) :- is_list(C).
valeur_valide(bot).
valeur_valide(role(R)) :- m_roles(Rs), memberchk(R, Rs).

% =================================================================================================================
% Λ : domaine admissible, décision (§ 2.2)
% =================================================================================================================

m_dom(G, S, Dom) :-
    memberchk(choix(S, _, Vs), G),
    findall(V, ( member(V, Vs), \+ exclue(G, S, V), \+ ( faute(i3), V == bot ) ), Dom).
exclue(G, S, V) :- \+ faute(i2), member(exclu([S=V], _), G).

m_decide(G, role_de_complement(V, L, E, R)) :-
    member(fait_en(C, role_de_complement(V, L, E, R)), G),
    (   C == [] -> true
    ;   faute(i1) -> true
    ;   C = [S=role(R)], m_dom(G, S, D), D == [role(R)]
    ).

% =================================================================================================================
% Le graphe de base (NOYAU § 1)
% =================================================================================================================

classe(G, E, R) :- composante(G, [E], [E], Cs), min_member(R, Cs).
composante(G, F, Vu, C) :-
    findall(Y, ( member(X, F), ( member(coref(X, Y), G) ; member(coref(Y, X), G) ), \+ memberchk(Y, Vu) ), N0), sort(N0, N),
    ( N == [] -> C = Vu ; append(Vu, N, Vu1), composante(G, N, Vu1, C) ).

pos_qual(G, A, Q) :- memberchk(polarite(A, pos), G), memberchk(modalite(A, affirme), G),
    memberchk(portee(A, represente), G), memberchk(enonciateur(A, Q), G).
neg_qual(G, A, Q) :- memberchk(polarite(A, neg), G), memberchk(modalite(A, affirme), G),
    memberchk(portee(A, represente), G), memberchk(enonciateur(A, Q), G).
present(G, E) :- pos_qual(G, E, _).
effectif(G, Q0, Es, Q) :-
    (   Q0 == auteur, member(E, Es), \+ pos_qual(G, E, auteur) -> once(pos_qual(G, E, Q)) ; Q = Q0 ).

% lien positif (sous, transitif) et inclusion (inclus, transitif), avec l'identité ; parcours sans cycle
monte(W, T) :- atteint(sous, [W], [W], Ns), memberchk(T, Ns).
inclus_dans(T, W) :- atteint(inclus, [T], [T], Ns), memberchk(W, Ns).
atteint(Pred, Front, Vu, Ns) :-
    findall(Y, ( member(X, Front), pas(Pred, X, Y), \+ memberchk(Y, Vu) ), Y0), sort(Y0, Y),
    ( Y == [] -> Ns = Vu ; append(Vu, Y, Vu1), atteint(Pred, Y, Vu1, Ns) ).
pas(sous, X, Y) :- connaissances_essai:sous(X, Y).
pas(inclus, X, Y) :- connaissances_essai:inclus(X, Y).

meme_classe(G, E1, E2) :- classe(G, E1, R), classe(G, E2, R).

% =================================================================================================================
% N2 : l'entité nue niée (NOYAU § 1.1, v0.2 § 3.4)
% =================================================================================================================

nue(G, E) :-
    \+ member(nom(_, E, _, _), G), \+ member(propriete(_, E, _, _), G), \+ member(relation(_, E, _, _, _), G),
    \+ member(relation(_, _, _, E, _), G), \+ member(role(_, _, E), G), \+ member(complement(_, _, E), G),
    \+ member(nombre(E, _), G), \+ member(distinct(E, _), G), \+ member(distinct(_, E), G).

type_nie(G, Cl, T, Q) :-
    member(entite(E, W, _), G), neg_qual(G, E, Q), nue(G, E), inclus_dans(T, W),
    classe(G, E, R),
    findall(M, ( member(entite(M, _, _), G), classe(G, M, R) ), Ms),
    (   R == Cl, member(M1, Ms), present(G, M1) -> true ; Ms = [_] ).

% =================================================================================================================
% N1 : la négation d'un événement, avec les lectures (§ 3.3)
% =================================================================================================================

roles_g0(G, X, Rs) :- findall(R-E, member(role(X, R, E), G), Rs).
decides(G, X, Rs) :- findall(R-E, m_decide(G, role_de_complement(X, _, E, R)), Rs0), sort(Rs0, Rs).
sites_de(G, X, Ss) :- findall(S, member(fait_en([S=_], role_de_complement(X, _, _, _)), G), S0), sort(S0, Ss).

% les rôles de X dans G_i
roles_i(G, X, A, Rs) :-
    roles_g0(G, X, R0),
    findall(R-E, ( member(fait_en(C, role_de_complement(X, _, E, R)), G), forall(member(L, C), memberchk(L, A)) ), R1),
    append(R0, R1, Rs0), sort(Rs0, Rs).

lecture(G, Sites, A) :- maplist(valeur_du_site(G), Sites, A).
valeur_du_site(G, S, S=V) :- m_dom(G, S, D), member(V, D).

complements_ok(G, N, V) :-
    forall(member(complement(N, L, E), G),
           ( present(G, E), member(complement(V, L, E2), G), meme_classe(G, E, E2) )).
temoin_i(G, N, V, A) :-
    roles_i(G, N, A, Rn), roles_i(G, V, A, Rv),
    forall(member(R-E, Rn), ( present(G, E), member(R-E2, Rv), meme_classe(G, E, E2) )),
    complements_ok(G, N, V).

sites_nv(G, N, V, Ss) :-
    ( faute(i5) -> Ss = [] ; sites_de(G, N, Sn), sites_de(G, V, Sv), union(Sn, Sv, U), sort(U, Ss) ).

certain(G, N, V) :-
    (   faute(i5) -> roles_g0(G, N, Rn), roles_g0(G, V, Rv),
        forall(member(R-E, Rn), ( present(G, E), member(R-E2, Rv), meme_classe(G, E, E2) )), complements_ok(G, N, V)
    ;   faute(i6) -> roles_g0(G, N, Rn0), decides(G, N, Dn), append(Rn0, Dn, Rn), certains_de(G, V, Rv),
        forall(member(R-E, Rn), ( present(G, E), member(R-E2, Rv), meme_classe(G, E, E2) )), complements_ok(G, N, V)
    ;   sites_nv(G, N, V, Ss), forall(lecture(G, Ss, A), temoin_i(G, N, V, A))
    ).
certains_de(G, X, Rs) :- roles_g0(G, X, R0), decides(G, X, D), append(R0, D, Rs).
possibles_de(G, X, Rs) :-
    roles_g0(G, X, R0),
    findall(R-E, ( member(fait_en(C, role_de_complement(X, _, E, R)), G),
                   ( C == [] -> true ; C = [S=Val], m_dom(G, S, D), memberchk(Val, D) ) ), R1),
    append(R0, R1, Rs).

possible(G, N, V) :-
    \+ faute(i5), \+ faute(i7),
    \+ certain(G, N, V),
    certains_de(G, N, Rn), possibles_de(G, V, Rv),
    forall(member(R-E, Rn), ( present(G, E), member(R-E2, Rv), meme_classe(G, E, E2) )),
    complements_ok(G, N, V).

% N nié, V un autre événement présent
paire(G, N, V, Wn, Q) :-
    member(evenement(N, Wn, _), G), neg_qual(G, N, Q),
    member(evenement(V, _, _), G), V \== N, pos_qual(G, V, _).

nie_certain(G, V, P, Q) :- paire(G, N, V, Wn, Q), inclus_dans(P, Wn), certain(G, N, V), !.
nie_possible(G, V, P, N-V) :- paire(G, N, V, Wn, _), inclus_dans(P, Wn), possible(G, N, V).

% le témoin d'admissibilité : une affectation des sites de N et de V sous laquelle T est faux
m_lecture_fausse(G, N, V, A) :- sites_nv(G, N, V, Ss), lecture(G, Ss, A), \+ temoin_i(G, N, V, A).

% =================================================================================================================
% Les appuis (§ 3.1, § 3.2)
% =================================================================================================================

langue_texte(G, L) :- memberchk(doc(L, _), G).

% appui(+G, +LQ, +Atome, +Sigma, -Appui, -Enonciateur, -Cle) : un appui positif ; Cle : ce que demandent les prémisses
appui(G, _, type(X, T), S, appui(E, E, P, chemin), Q, type(E, R, W)) :-
    memberchk(X-R, S), member(entite(E, W, P), G), classe(G, E, R), pos_qual(G, E, Q), monte(W, T).
appui(G, _, evenement(X, Pr), S, appui(V, V, P, chemin), Q, evt(V, W)) :-
    memberchk(X-V, S), member(evenement(V, W, P), G), pos_qual(G, V, Q), monte(W, Pr).
appui(G, _, role(X, R, Y), S, appui(Cite, E, P, egal), Q, part(E, V)) :-
    memberchk(X-V, S), memberchk(Y-C, S), member(evenement(V, _, P), G), pos_qual(G, V, Q0),
    role_cite(G, V, R, E, Cite), classe(G, E, C), present(G, E), effectif(G, Q0, [E], Q).
appui(G, LQ, complement(X, L, Y), S, appui(complement(V, L, E), E, P, egal), Q, part(E, V)) :-
    langue_texte(G, LQ),
    memberchk(X-V, S), memberchk(Y-C, S), member(evenement(V, _, P), G), pos_qual(G, V, Q0),
    member(complement(V, L, E), G), classe(G, E, C), present(G, E), effectif(G, Q0, [E], Q).

role_cite(G, V, R, E, role(V, R, E)) :- member(role(V, R, E), G).                                   % (ρ1)
role_cite(G, V, R, E, role_de_complement(V, L, E, R)) :-                                            % (ρ2)
    member(complement(V, L, E), G), m_decide(G, role_de_complement(V, L, E, R)).
role_cite(G, V, R, E, complement(V, L, E)) :- faute(i4), member(complement(V, L, E), G), m_roles(Rs), member(R, Rs).

negatif(G, type(X, T), S) :- memberchk(X-R, S), type_nie(G, R, T, _).
negatif(G, evenement(X, Pr), S) :- memberchk(X-V, S), nie_certain(G, V, Pr, _).

% les prémisses d'un appui : échec si l'une est niée de façon certaine ; Hyps = les paires (N, V) possibles
premisses(G, type(E, R, W), _, []) :- !, E = E, \+ type_nie(G, R, W, _).
premisses(G, evt(V, W), evenement(_, Pr), Hs) :- !,
    \+ nie_certain(G, V, W, _),
    findall(NV, ( nie_possible(G, V, W, NV) ; nie_possible(G, V, Pr, NV) ), H0), sort(H0, Hs).
premisses(G, part(E, V), _, Hs) :-
    member(entite(E, W, _), G), classe(G, E, R), \+ type_nie(G, R, W, _),
    member(evenement(V, Wv, _), G), \+ nie_certain(G, V, Wv, _),
    findall(NV, nie_possible(G, V, Wv, NV), H0), sort(H0, Hs).

appui_certifiable(G, LQ, A, S, Ap, Hs) :-
    appui(G, LQ, A, S, Ap, auteur, Cle), premisses(G, Cle, A, Hs).

% =================================================================================================================
% Les valeurs et le statut (NOYAU § 4)
% =================================================================================================================

lie(A, S) :- variables_de(A, Vs), forall(member(V, Vs), memberchk(V-_, S)).
variables_de(A, Vs) :- findall(v(N), sous_var(A, N), Vs0), sort(Vs0, Vs).
sous_var(v(N), N) :- !.
sous_var(T, N) :- compound(T), T =.. [_|As], member(A, As), sous_var(A, N).

atome_valeur(G, LQ, A, S, P-N) :-
    (   lie(A, S)
    ->  ( appui(G, LQ, A, S, _, _, _) -> P = 1 ; P = 0 ), ( negatif(G, A, S) -> N = 1 ; N = 0 )
    ;   P = 0, N = 0 ).

valeur(G, LQ, et(Fs), S, P-N) :- !,
    maplist({G,LQ,S}/[F, Pv]>>valeur(G, LQ, F, S, Pv), Fs, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(0, Ps) -> P = 0 ; P = 1 ), ( memberchk(1, Ns) -> N = 1 ; N = 0 ).
valeur(G, LQ, ou(Fs), S, P-N) :- !,
    maplist({G,LQ,S}/[F, Pv]>>valeur(G, LQ, F, S, Pv), Fs, Vs), pairs_keys_values(Vs, Ps, Ns),
    ( memberchk(1, Ps) -> P = 1 ; P = 0 ), ( memberchk(0, Ns) -> N = 0 ; N = 1 ).
valeur(G, LQ, A, S, V) :- atome_valeur(G, LQ, A, S, V).

feuilles(F, Ch, As) :- feuilles_(F, Ch, As).
feuilles_(et(Fs), Ch, As) :- !, findall(A, ( nth1(I, Fs, F), append(Ch, [I], C), feuilles_(F, C, As0), member(A, As0) ), As).
feuilles_(ou(Fs), Ch, As) :- !, findall(A, ( nth1(I, Fs, F), append(Ch, [I], C), feuilles_(F, C, As0), member(A, As0) ), As).
feuilles_(A, Ch, [Ch-A]).
selection(et(Fs), Ch, Sel) :- !, sel_et(Fs, Ch, 1, Sel).
selection(ou(Fs), Ch, Sel) :- !, nth1(I, Fs, F), append(Ch, [I], C), selection(F, C, Sel).
selection(A, Ch, [Ch-A]).
sel_et([], _, _, []).
sel_et([F|Fs], Ch, I, Sel) :- append(Ch, [I], C), selection(F, C, S1), I1 is I + 1, sel_et(Fs, Ch, I1, S2), append(S1, S2, Sel).

variables_evenement(F, Vs) :-
    feuilles(F, [], As),
    findall(V, ( member(_-A, As), ( A = evenement(V, _) ; A = role(V, _, _) ; A = complement(V, _, _) ) ), Vs0), sort(Vs0, Vs).

domaine(G, Ev, V, D) :-
    (   memberchk(V, Ev) -> findall(X, member(evenement(X, _, _), G), D0)
    ;   findall(R, ( member(entite(E, _, _), G), classe(G, E, R) ), D0) ),
    sort(D0, D).

substitution(_, _, [], []).
substitution(G, Ev, [V|Vs], S) :-
    substitution(G, Ev, Vs, S0),
    ( S = S0 ; domaine(G, Ev, V, D), member(X, D), S = [V-X|S0] ).

ancree(G, LQ, F, S) :-
    feuilles(F, [], As),
    forall(member(V-_, S),
           ( member(_-A, As), variables_de(A, Va), memberchk(V, Va), lie(A, S),
             atome_valeur(G, LQ, A, S, P-N), ( P == 1 ; N == 1 ) )).

examinees(G, LQ, F, Ss) :-
    variables_de(F, Vs), variables_evenement(F, Ev),
    findall(S, ( substitution(G, Ev, Vs, S0), sort(S0, S), ancree(G, LQ, F, S) ), Ss0), sort(Ss0, Ss).

% une solution certifiable : sélection et substitution de ses variables
certifiable(G, LQ, F, S, Js, Hs) :-
    variables_evenement(F, Ev),
    selection(F, [], Sel),
    findall(v(N), ( member(_-A, Sel), sous_var(A, N) ), Vs0), sort(Vs0, Vs),
    substitution(G, Ev, Vs, S0), sort(S0, S), length(S, Nv), length(Vs, Nv),
    maplist({G,LQ,S}/[C-A, j(C, A, Ap)-H]>>( atome_valeur(G, LQ, A, S, 1-0),
                                    findall(L-(Ap0-H0), ( appui_certifiable(G, LQ, A, S, Ap0, H0), length(H0, L) ), Cs0),
                                    msort(Cs0, [_-(Ap-H)|_]) ), Sel, JHs),
    pairs_keys_values(JHs, Js, Hss), append(Hss, Hsa), sort(Hsa, Hs).

m_satisfaire(G, requete(Id, F), LQ, resultat(St, El, complet)) :-
    (   m_valider(G, []) -> true ; m_valider(G, Eg), throw(error(graphe_invalide(Eg), _)) ),
    (   certifiable(G, LQ, F, S, Js, []) -> St = etablie, preuve(G, LQ, Id, S, Js, [], P), El = [P]
    ;   certifiable(G, LQ, F, S, Js, Hs) -> St = etablie_sous_hypotheses, preuve(G, LQ, Id, S, Js, Hs, P), El = [P]
    ;   examinees(G, LQ, F, Ss),
        ( member(S, Ss), valeur(G, LQ, F, S, 1-1) -> St = contradictoire, El = [S]
        ; member(S, Ss), valeur(G, LQ, F, S, 1-0) -> St = non_certifiee, El = [S]
        ; member(S, Ss), valeur(G, LQ, F, S, 0-1) -> St = ecartee, El = [S]
        ; St = inconnue, El = [] )
    ), !.

preuve(G, LQ, Id, S, Js, Paires, preuve(Id, [noyau(V), connaissances(Vk), graphe(H), langues(LT, LQ)], figuration, S, Js, Hs)) :-
    m_version(V), connaissances_essai:version(Vk), m_empreinte(G, H), langue_texte(G, LT),
    findall(hyp(lecture(relation), lecture_sans_negation(N, W, A)),
            ( member(N-W, Paires), once(m_lecture_fausse(G, N, W, A)) ), Hs).

% =================================================================================================================
% Le vérificateur (§ 3.6, § 8.1)
% =================================================================================================================

terme_nouveau(T) :- compound(T), ( functor(T, complement, 3) ; est_lambda(T) ; T = lecture_sans_negation(_, _, _) ), !.
terme_nouveau(T) :- compound(T), T =.. [_|As], member(A, As), terme_nouveau(A), !.

m_verifier(G, requete(Id, F), LQ, preuve(Id2, Vs, _, S, Js, Hs), Verdict) :-
    findall(R, raison_de_rejet(G, F, LQ, Id, Id2, Vs, S, Js, Hs, R), Rs0), sort(Rs0, Rs),
    ( Rs == [] -> Verdict = accepte ; Verdict = rejete(Rs) ).

raison_de_rejet(_, _, _, Id, Id2, _, _, _, _, requete) :- Id \== Id2.
raison_de_rejet(G, _, _, _, _, Vs, _, Js, Hs, version_incompatible) :-
    Vs = [noyau(V)|_],
    \+ ( V == 'noyau 0.5' ; V == 'noyau 0.4', ( faute(i9) -> true ; \+ terme_nouveau(f(G, Js, Hs)) ) ).
raison_de_rejet(G, _, _, _, _, _, _, _, _, graphe_invalide) :- \+ m_valider(G, []).
raison_de_rejet(G, _, _, _, _, [_, _, graphe(H), _], _, _, _, versions) :- m_empreinte(G, H1), H \== H1.
raison_de_rejet(_, F, _, _, _, _, _, Js, _, selection) :-
    findall(C-A, member(j(C, A, _), Js), L0), msort(L0, L),
    \+ ( selection(F, [], Sel0), msort(Sel0, Sel), Sel == L ).
raison_de_rejet(G, _, LQ, _, _, _, S, Js, _, appuis) :-
    member(j(_, A, Ap), Js), \+ appui_verifie(G, LQ, A, S, Ap).
raison_de_rejet(G, _, LQ, _, _, _, S, Js, _, pas_d_appui_negatif) :-
    member(j(_, A, _), Js), atome_valeur(G, LQ, A, S, _-1).
raison_de_rejet(G, _, LQ, _, _, _, S, Js, Hs, hypotheses) :-
    findall(NV, ( member(j(_, A, Ap), Js), appui(G, LQ, A, S, Ap, auteur, Cle), premisses(G, Cle, A, H), member(NV, H) ), N0),
    sort(N0, Requises),
    findall(N-V, member(hyp(_, lecture_sans_negation(N, V, _)), Hs), Ds0), msort(Ds0, Ds),
    ( Ds \== Requises ; member(H, Hs), \+ hypothese_valide(G, H) ).

hypothese_valide(G, hyp(lecture(relation), lecture_sans_negation(N, V, A))) :-
    sites_de(G, N, Sn), sites_de(G, V, Sv), union(Sn, Sv, Ss0), sort(Ss0, Ss),
    forall(member(S=Val, A), ( memberchk(S, Ss), m_dom(G, S, D), memberchk(Val, D) )),
    findall(S, member(S=_, A), Sa0), sort(Sa0, Sa), length(A, K), length(Sa, K),
    forall(( lecture(G, Ss, B), forall(member(X, A), memberchk(X, B)) ), \+ temoin_i(G, N, V, B)),
    once(( lecture(G, Ss, B1), forall(member(X, A), memberchk(X, B1)) )).

appui_verifie(G, LQ, A, S, Ap) :-
    (   faute(i8), Ap = appui(role_de_complement(V, L, E, R), E, _, _), A = role(X, R, _), memberchk(X-V, S)
    ->  member(fait_en(_, role_de_complement(V, L, E, R)), G), member(complement(V, L, E), G)
    ;   Ap = appui(C, E, P, L), appui_certifiable(G, LQ, A, S, appui(C, E, P, L0), _),     % le lien lexical (type,
        ( L0 == egal -> L == egal ; true ) -> true                                          % evenement) est propre à K
    ).

% =================================================================================================================
% L'inclusion (§ 3.5 ; NOYAU § 8), sur le graphe canonique, pour les requêtes des tests
% =================================================================================================================

m_inclusion(requete(_, F1), requete(Id2, F2), R) :-
    feuilles(F1, [], As), pairs_values(As, Atomes),
    canonique(Atomes, G),
    (   m_satisfaire(G, requete(a, F1), fr, resultat(etablie, _, _))
    ->  ( m_satisfaire(G, requete(Id2, F2), fr, resultat(etablie, _, _)) -> R = oui ; R = non(G) )
    ;   R = indetermine(cas_non_etabli) ).

canonique(Atomes, [texte("x"), doc(fr, inconnu), passage(p_c, 0, 1)|G]) :-
    findall(v(N), ( member(A, Atomes), sous_var(A, N) ), Vs0), sort(Vs0, Vs),
    findall(V, ( member(A, Atomes), ( A = evenement(V, _) ; A = role(V, _, _) ; A = complement(V, _, _) ) ), Ev0), sort(Ev0, Ev),
    subtract(Vs, Ev, Rf),
    findall(evenement(I, P, p_c), ( member(V, Ev), id_de(V, I), once(( member(evenement(V, P), Atomes) ; P = quelconque )) ), Es),
    findall(Z, ( member(V, Rf), id_de(V, I), findall(T, member(type(V, T), Atomes), Ts0),
                 ( Ts0 == [] -> Ts = [chose] ; Ts = Ts0 ),
                 nth1(K, Ts, T),
                 ( K == 1 -> Xs = [entite(I, T, p_c)] ; atom_concat(I, K, J), Xs = [entite(J, T, p_c), coref(I, J)] ),
                 member(Z, Xs) ), Ers),
    findall(role(I, R, J), ( member(role(X, R, Y), Atomes), id_de(X, I), id_de(Y, J) ), Ros),
    findall(complement(I, L, J), ( member(complement(X, L, Y), Atomes), id_de(X, I), id_de(Y, J) ), Cos),
    append([Es, Ers, Ros, Cos], G0),
    findall(Q, ( member(F, G0), ( F = entite(I, _, _) ; F = evenement(I, _, _) ),
                 member(Q, [polarite(I, pos), modalite(I, affirme), portee(I, represente), enonciateur(I, auteur)]) ), Qs),
    append(G0, Qs, G).
id_de(v(N), I) :- atom_concat(c_, N, I).

% =================================================================================================================
% Le compilateur, pour les seuls prédicats que la spécification nomme (§ 4.3 à § 4.5, § 6.4)
% =================================================================================================================

% graphe_requete sur des faits : types, noms, événements, rôles de G0, compléments, puis jumeaux ; les raisons sont
% calculées sans les jumeaux (§ 4.4)
m_graphe_requete(Fs, Cs, Rs) :-
    findall(C, condition(Fs, C), C0), list_to_set(C0, Cs2),
    findall(role(v(V), R, v(E)), ( member(complement(V, L, E), Fs), m_decide(Fs, role_de_complement(V, L, E, R)) ), J0),
    sort(J0, J), append(Cs2, J, Cs),
    findall(R, raison(Fs, Cs2, R), R0), sort(R0, Rs).
condition(Fs, type(v(E), T)) :- member(entite(E, T, _), Fs), T \== nom_propre.
condition(Fs, nom(v(E), [K])) :- member(nom(_, E, N, _), Fs), upcase_atom(N, K).
condition(Fs, evenement(v(V), P)) :- member(evenement(V, P, _), Fs).
condition(Fs, role(v(V), R, v(E))) :- member(role(V, R, E), Fs).
condition(Fs, complement(v(V), L, v(E))) :- member(complement(V, L, E), Fs).
raison(_, Cs, non_lie(Xs)) :- composantes(Cs, Ks), Ks = [_, _|_], maplist([K, X]>>( K = [X|_] ), Ks, Xs).
raison(_, Cs, evenement_sans_participant(V)) :- member(evenement(v(V), _), Cs), \+ memberchk(role(v(V), _, _), Cs).
raison(Fs, _, role_non_decide(S)) :-                                   % un site dont aucun fait n'est décidé
    member(choix(S, _, _), Fs), \+ ( member(fait_en([S=_], F), Fs), m_decide(Fs, F) ).

composantes(Cs, Ks) :-
    findall(v(N), ( member(A, Cs), sous_var(A, N) ), Vs0), sort(Vs0, Vs), composantes_(Vs, Cs, Ks).
composantes_([], _, []).
composantes_([V|Vs], Cs, [K|Ks]) :- atteint_q(Cs, [V], [V], K), subtract(Vs, K, Vs1), composantes_(Vs1, Cs, Ks).
atteint_q(Cs, F, Vu, K) :-
    findall(Y, ( member(X, F), lien(Cs, X, Y), \+ memberchk(Y, Vu) ), Y0), sort(Y0, Y),
    ( Y == [] -> K = Vu ; append(Vu, Y, V1), atteint_q(Cs, Y, V1, K) ).
lien(Cs, X, Y) :-
    member(C, Cs), ( C = role(A, _, B) ; C = relation(A, _, B) ; C = meme(A, B) ; C = complement(A, _, B) ),
    ( X == A, Y = B ; X == B, Y = A ).

m_liens_apres_heritage(Cs0, Cs1, Rs) :-
    (   Cs0 == Cs1 -> Rs = []
    ;   composantes(Cs1, Ks), Ks = [_, _|_] -> Rs = [personne_heritee_non_liee]
    ;   Rs = [] ).

% couvert : un mot porté par un argument atomique, sauf le rôle de role/3 et la préposition de complement/3 (§ 4.5)
m_couvert(Cs, W) :-
    member(C, Cs),
    (   C = role(_, _, _) -> fail
    ;   C = complement(_, _, _) -> fail
    ;   C = nom(_, Ks) -> upcase_atom(W, Wu), member(K, Ks), mots(K, Ms), memberchk(Wu, Ms)
    ;   arg(_, C, X), atom(X), mots(X, Ms), memberchk(W, Ms) ), !.
mots(X, Ms) :- split_string(X, " -'", " -'", Ps), exclude(==(""), Ps, Ps1), maplist([S, A]>>atom_string(A, S), Ps1, Ms).
