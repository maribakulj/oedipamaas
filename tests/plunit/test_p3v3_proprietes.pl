/*  P3 v0.3 : les propriétés générales, sur des graphes à compléments, lectures et négations tirés au hasard. Attendus
    écrits d'après la spécification seule : SPEC_P3_v03.md § 1.2, § 2.2, § 3, § 5.1 (R0), § 5.2 (T1), § 5.3 (T2),
    § 5.4 (T3, lemme N), § 5.5 (T4), § 8.2 (distributions), § 9 (I-R1) ; SPEC_P3_v02.md § 5.3 (M1, M2), § 5.4 (P-G).

    Le différentiel compare le moteur au modèle de la spécification écrit par le testeur (p3v3_modele.pl : les lectures
    y sont énumérées, sans ReqTous ni lemme N). La conservativité (T2) compare le moteur à celui de l'arbre de base.

    Graines : 20261227 (fixe) ; OEDIPAMAAS_GRAINE_P3 (variable, défaut 1) ; nombre de cas OEDIPAMAAS_CAS_P3 (défaut
    600). Chaque échec donne la graine, l'indice et le plus petit cas fautif.

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_proprietes.pl  */
:- use_module(p3v3_commun).
:- use_module(p3v3_modele, [m_satisfaire/4, m_verifier/5, m_decide/2]).
:- use_module(donnees_p3v3/arbre_de_base).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).

:- prolog_load_context(directory, D), asserta(dossier(D)).
:- set_test_options([output(always)]).            % les distributions sont publiées, succès compris (§ 8.2)

graine_variable(G) :- ( getenv('OEDIPAMAAS_GRAINE_P3', A), atom_number(A, G), integer(G) -> true ; G = 1 ).
graine(20261227).
graine(G) :- graine_variable(G).
nombre(N) :- ( getenv('OEDIPAMAAS_CAS_P3', A), atom_number(A, N), integer(N), N > 0 -> true ; N = 600 ).

% =================================================================================================================
% Le générateur
% =================================================================================================================

% cas(I, c(Faits, Lambda), Q) : Faits sans les qualificatifs (graphe/2 les ajoute)
generer(Graine, Sorte, Cas) :-
    nombre(N), set_random(seed(Graine)), numlist(1, N, Is),
    maplist(tirer(Sorte), Is, Cas).
tirer(Sorte, I, C) :- once(cas_tire(Sorte, I, C)).

hasard(P) :- X is random_float, X < P.

entite_tiree(E) :- random_member(E, [e_h, e_p, e_r]).

cas_tire(Sorte, I, cas(I, c(Faits, Lambda), requete(q, F))) :-
    Base = [entite(e_h, homme, p_1), entite(e_p, homme, p_1), entite(e_r, roi, p_1)],
    ( hasard(0.1) -> Coref = [coref(e_p, e_h)] ; Coref = [] ),
    ( hasard(0.08) -> Nue = [neg(e_n), entite(e_n, roi, p_1)] ; Nue = [] ),
    ( hasard(0.07) -> Ancre = [por(e_r, non_ancre)] ; Ancre = [] ),
    random_between(1, 3, NV), numlist(1, NV, Ks),
    maplist(evenement_tire(Sorte), Ks, Evs0, Comps00),
    miroir(Sorte, Evs0, Comps00, Evs, Comps0),
    append(Evs, EvFaits), append(Comps0, Comps1), sort(Comps1, Comps),
    complements_tires(Sorte, Comps, 1, CFaits, Lambda),
    append([Base, Coref, Nue, Ancre, EvFaits, CFaits], Faits),
    requete_tiree(Sorte, F).

evenement_tire(Sorte, K, Fs, Comps) :-
    atomic_concat(v, K, V),
    random_member(P, [parler, parler, tenir, bercer]),
    ( hasard(0.35), Sorte \== sans_negation -> Q0 = [neg(V)] ; Q0 = [] ),
    ( hasard(0.08) -> Q1 = [mod(V, possible)|Q0] ; Q1 = Q0 ),
    ( hasard(0.06) -> Q2 = [enon(V, cite(etude))|Q1] ; Q2 = Q1 ),
    ( hasard(0.75) -> ( hasard(0.8) -> A = e_h ; entite_tiree(A) ), R1 = [role(V, agent, A)] ; R1 = [] ),
    ( hasard(0.2) -> random_member(Ro, [destinataire, lieu, instrument]), entite_tiree(B), R2 = [role(V, Ro, B)] ; R2 = [] ),
    append([[evenement(V, P, p_1)|Q2], R1, R2], Fs),
    (   Sorte == sans_complement -> Comps = []
    ;   random_member(NC, [0, 1, 1, 2]), length(L, NC),
        maplist({V}/[C]>>( random_member(Pr, ['à', 'à', avec]), ( hasard(0.7) -> E = e_r ; entite_tiree(E) ),
                       C = complement(V, Pr, E) ), L), Comps = L
    ).

% un événement nié « miroir » du premier (même prédicat, mêmes rôles de G0), avec un rôle ou un complément du même
% participant : la forme qui fait jouer N1 avec les lectures (CM-R7 à R10)
miroir(Sorte, [[evenement(v1, P, Pa)|R1], _|Evs], [C1, _|Cs], [[evenement(v1, P, Pa)|R1], [evenement(v2, P, p_1), neg(v2)|R2]|Evs],
       [C1b, C2|Cs]) :-
    Sorte \== sans_negation, hasard(0.35), !,
    findall(role(v2, R, E), member(role(v1, R, E), R1), R20),
    (   Sorte == sans_complement -> C1b = [], C2 = [], R2 = R20
    ;   C1 = [complement(v1, L, E)|_] -> C1b = C1
    ;   L = 'à', E = e_r, C1b = [complement(v1, L, E)] ),
    (   Sorte == sans_complement -> true
    ;   hasard(0.5) -> random_member(Ro, [destinataire, destinataire, lieu]), R2 = [role(v2, Ro, E)|R20], C2 = []
    ;   R2 = R20, C2 = [complement(v2, L, E)] ).
miroir(_, Evs, Cs, Evs, Cs).

% une lecture par complément : aucune, fait décidé sans choix, ou un site (1 à 3 rôles, parfois bot, exclusions)
complements_tires(_, [], _, [], []).
complements_tires(Sorte, [complement(V, L, E)|Cs], N, [complement(V, L, E)|Fs], Lambda) :-
    (   Sorte == sans_lambda -> T = [], N1 = N
    ;   X is random_float,
        (   X < 0.2 -> T = [], N1 = N
        ;   X < 0.4 -> random_member(R, [destinataire, destinataire, lieu, instrument]),
            T = [fait_en([], role_de_complement(V, L, E, R))], N1 = N
        ;   roles_tires(Sorte, Vals), lam(N, V, L, E, Vals, T0), exclusions_tirees(N, Vals, X0), append(T0, X0, T),
            N1 is N + 1
        )
    ),
    complements_tires(Sorte, Cs, N1, Fs, Lambda0),
    append(T, Lambda0, Lambda).

roles_tires(Sorte, Vals) :-
    random_permutation([destinataire, lieu, instrument, accompagnement], P),
    random_member(K, [1, 2, 2, 3]), length(Pre, K), append(Pre, _, P),
    ( Sorte \== sans_bot, hasard(0.2) -> append(Pre, [bot], Vals) ; Vals = Pre ).

% des exclusions qui ne vident jamais le domaine (Λ6)
exclusions_tirees(N, Vals, Xs) :-
    include([V]>>( V \== bot, hasard(0.25) ), Vals, Ex0),
    ( subtract(Vals, Ex0, []) -> Ex0 = [_|Ex] ; Ex = Ex0 ),
    maplist({N}/[R, X]>>exclure(N, R, X), Ex, Xs).

requete_tiree(Sorte, F) :-
    random_member(P, [parler, parler, tenir]),
    ( Sorte == sans_complement -> Roles = [agent, destinataire, destinataire, lieu, instrument]   % les rôles de la base
    ; Roles = [agent, destinataire, destinataire, lieu, instrument, accompagnement] ),
    random_member(R, Roles),
    ( hasard(0.75) -> A1 = [evenement(v(e), P)] ; A1 = [] ),
    ( hasard(0.75) -> A2 = [role(v(e), R, v(x))] ; A2 = [] ),
    ( Sorte \== sans_complement, hasard(0.25) -> random_member(L, ['à', avec]), A3 = [complement(v(e), L, v(y))] ; A3 = [] ),
    ( A2 \== [], hasard(0.5) -> random_member(T, [homme, roi]), A4 = [type(v(x), T)] ; A4 = [] ),
    append([A1, A2, A3, A4], As0),
    ( As0 == [] -> As = [evenement(v(e), P)] ; As = As0 ),
    (   hasard(0.1), memberchk(role(v(e), R, v(x)), As)
    ->  select(role(v(e), R, v(x)), As, Reste),
        F = et([ou([role(v(e), R, v(x)), role(v(e), lieu, v(x))])|Reste])
    ;   As = [F] -> true
    ;   F = et(As) ).

gr(c(Faits, Lambda), G) :- append(Faits, Lambda, L), graphe(L, G).
sans_lambda(c(Faits, _), c(Faits, [])).

% =================================================================================================================
% Les contrôles : chacun rend la liste des cas fautifs ; l'échec montre le plus petit
% =================================================================================================================

verdict_des_cas(Nom, Graine, Cas, Controle) :-
    findall(N-I-E, ( member(Cas1, Cas), Cas1 = cas(I, C, Q),
                     once(( catch(call(Controle, C, Q, E), Ex, E = exception(Ex)) -> true ; E = echec )),
                     E \== ok, C = c(F, L), term_size(F-L-Q, N) ), Fautifs),
    (   Fautifs == [] -> true
    ;   msort(Fautifs, [_-I0-E0|_]), memberchk(cas(I0, C0, Q0), Cas), length(Fautifs, K), gr(C0, G0),
        format(user_error, "~n~w : ~d cas fautifs (graine ~w) ; le plus petit, ~w :~n  ~q~n  requête ~q~n  ~q~n",
               [Nom, K, Graine, I0, G0, Q0, E0]),
        fail ).

publier(Nom, Graine, Xs) :-
    msort(Xs, S), clumped(S, P), format(user_error, "~n~w (graine ~w) : ~q~n", [Nom, Graine, P]).

% différentiel : même statut que le modèle de la spécification
c_differentiel(C, Q, E) :-
    gr(C, G), statut(G, Q, S), m_satisfaire(G, Q, fr, resultat(SM, _, _)),
    ( S == SM -> E = ok ; E = statuts(moteur(S), modele(SM)) ).
% les preuves produites sont acceptées par le vérificateur, et par le vérificateur du modèle
c_preuves(C, Q, E) :-
    gr(C, G),
    (   preuve1(G, Q, P)
    ->  verif(G, Q, P, V1), m_verifier(G, Q, fr, P, V2),
        ( V1 == accepte, V2 == accepte -> E = ok ; E = preuve(P, moteur(V1), modele(V2)) )
    ;   E = ok ).
% T1, R0, I-R1 : tout fait cité est décidé, c'est-à-dire vrai dans toute lecture admissible (énumérée ici) ; aucun
% appui de role ne cite un complement
c_t1(C, Q, E) :-
    gr(C, G),
    (   preuve1(G, Q, P)
    ->  appuis_des_atomes(P, role, As),
        findall(A, ( member(appui(A, _, _, _), As), ( A = complement(_, _, _)
                                                    ; A = role_de_complement(_, _, _, _), \+ dans_toute_lecture(G, A) ) ), B),
        ( B == [] -> E = ok ; E = appuis_interdits(B) )
    ;   E = ok ).
dans_toute_lecture(G, F) :-
    findall(S-Vs, ( member(choix(S, _, Vs0), G),
                    findall(V, ( member(V, Vs0), \+ member(exclu([S=V], _), G) ), Vs) ), Sites),
    forall(maplist([S-Vs, S=V]>>member(V, Vs), Sites, A),
           ( member(fait_en(Ctx, F), G), forall(member(X, Ctx), memberchk(X, A)) )).

% T3 : un jumeau ou un complément en conjonction n'augmente jamais le niveau ; une disjonction ne le baisse jamais
c_t3(C, requete(I, F), E) :-
    gr(C, G), statut(G, requete(I, F), S0), niv(S0, N0),
    findall(A-S, ( ajout(F, A), statut(G, requete(I, et([F, A])), S), niv(S, N), N > N0 ), Plus),
    statut(G, requete(I, ou([F, evenement(v(z), chanter)])), Sou), niv(Sou, Nou),
    ( Plus == [], Nou >= N0 -> E = ok ; E = monotonie(S0, Plus, ou(Sou)) ).
ajout(F, A) :-
    requetes_vars(F, Vs), memberchk(v(e), Vs),
    member(X, [v(x), v(y), v(z)]), ( memberchk(X, Vs) -> true ; X == v(z) ),
    ( member(R, [destinataire, lieu, instrument, accompagnement]), A = role(v(e), R, X)
    ; member(L, ['à', avec]), A = complement(v(e), L, X) ).
requetes_vars(T, Vs) :- findall(v(N), sous_v(T, N), L), sort(L, Vs).
sous_v(v(N), N) :- !.
sous_v(T, N) :- compound(T), T =.. [_|As], member(A, As), sous_v(A, N).

% T4 : sans événement nié, ajouter Λ ne fait jamais baisser le niveau
c_t4(C, Q, E) :-
    sans_lambda(C, C0), gr(C0, G0), gr(C, G), statut(G0, Q, S0), statut(G, Q, S), niv(S0, N0), niv(S, N),
    ( N >= N0 -> E = ok ; E = t4(sans(S0), avec(S)) ).

% P-G (v0.2 § 5.4) : sur une requête sans complement, ajouter des compléments ne fait jamais perdre un niveau
c_pg(c(F, _), Q, E) :-
    exclude([X]>>( X = complement(_, _, _) ), F, F0), gr(c(F0, []), G0), gr(c(F, []), G),
    statut(G0, Q, S0), statut(G, Q, S), niv(S0, N0), niv(S, N),
    ( N >= N0 -> E = ok ; E = pg(sans(S0), avec(S)) ).

% métamorphique : des faits tous décidés se comportent comme les rôles de G0 correspondants (§ 3.1, § 3.3)
c_g0(c(F, L), Q, E) :-
    findall(fait_en([], D), member(fait_en([], D), L), Dec),
    findall(role(V, R, En), member(fait_en([], role_de_complement(V, _, En, R)), Dec), Roles),
    gr(c(F, Dec), G1), append(F, Roles, F2), gr(c(F2, []), G2),
    statut(G1, Q, S1), statut(G2, Q, S2), ( S1 == S2 -> E = ok ; E = lambda(S1)-g0(S2) ).

% le vérificateur est sûr : une preuve altérée qu'il accepte est aussi acceptée par celui du modèle
c_alterees(C, Q, E) :-
    gr(C, G),
    (   preuve1(G, Q, P), findall(P1, alteration(G, P, P1), P1s0), sort(P1s0, P1s)
    ->  findall(P1, ( member(P1, P1s), P1 \== P, verif(G, Q, P1, accepte), \+ m_verifier(G, Q, fr, P1, accepte) ), B),
        ( B == [] -> E = ok ; B = [B1|_], E = alteree_acceptee(B1) )
    ;   E = ok ).
alteration(_, preuve(I, V, R, S, J, H), preuve(I, V, R, S, J, H1)) :- select(_, H, H1).
alteration(G, preuve(I, V, R, S, J, H), preuve(I, V, R, S, J, H1)) :-
    select(hyp(N, lecture_sans_negation(A, B, L)), H, Reste), select(Site=_, L, L0),
    member(choix(Site, _, Vs), G), member(Val, Vs),
    msort([Site=Val|L0], L1), H1 = [hyp(N, lecture_sans_negation(A, B, L1))|Reste].
alteration(G, preuve(I, V, R, S, J, H), preuve(I, V, R, S, J1, H)) :-
    append(A, [j(C, At, appui(_, En, P, K))|B], J), At = role(_, _, _),
    ( member(fait_en(_, D), G), D = role_de_complement(_, _, En, _), X = D ; member(complement(Ev, Pr, En), G), X = complement(Ev, Pr, En) ),
    append(A, [j(C, At, appui(X, En, P, K))|B], J1).

:- begin_tests(p3v3_prop).

test(differentiel_modele, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas), verdict_des_cas(differentiel, Gr, Cas, c_differentiel).
% § 8.2 point 5 : les distributions, avec au moins un etablie par (ρ2), un contradictoire par N1-certain venu de Λ et
% un etablie_sous_hypotheses par N1-possible
test(couverture_du_generateur, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas),
    findall(S-S0-H-R2,
            ( member(cas(_, C, Q), Cas), gr(C, G), statut(G, Q, S), sans_lambda(C, C0), gr(C0, G0), statut(G0, Q, S0),
              ( preuve1(G, Q, P) -> hyps_lsn(P, H0), ( H0 == [] -> H = sans ; H = lsn ),
                  appuis_des_atomes(P, role, As),
                  ( memberchk(appui(role_de_complement(_, _, _, _), _, _, _), As) -> R2 = rho2 ; R2 = non )
              ; H = sans, R2 = non ) ), L),
    findall(S, member(S-_-_-_, L), Ss), publier('statuts', Gr, Ss),
    findall(S-S0, ( member(S-S0-_-_, L), S \== S0 ), D), publier('statuts changés par Λ (avec-sans)', Gr, D),
    aggregate_all(count, member(etablie-_-_-rho2, L), N1),
    aggregate_all(count, ( member(contradictoire-X-_-_, L), X \== contradictoire ), N2),
    aggregate_all(count, member(etablie_sous_hypotheses-_-lsn-_, L), N3),
    format(user_error, "couverture (graine ~w) : etablie par rho2 ~d ; contradictoire venu de lambda ~d ; sous hypothèses de lecture ~d~n",
           [Gr, N1, N2, N3]),
    assertion(N1 > 0), assertion(N2 > 0), assertion(N3 > 0).
test(preuves_acceptees, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas), verdict_des_cas(preuves, Gr, Cas, c_preuves).
test(t1_appuis_decides, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas), verdict_des_cas(t1, Gr, Cas, c_t1).
test(t3_monotonie_en_la_requete, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas0), findall(C, ( nth1(K, Cas0, C), K mod 3 =:= 0 ), Cas),
    verdict_des_cas(t3, Gr, Cas, c_t3).
test(t4_lambda_sans_negation, [forall(graine(Gr))]) :-
    generer(Gr, sans_negation, Cas), verdict_des_cas(t4, Gr, Cas, c_t4).
test(pg_complements_sans_perte, [forall(graine(Gr))]) :-
    generer(Gr, sans_lambda, Cas0),
    findall(cas(I, C, requete(q, F)),
            ( member(cas(I, C, requete(q, F)), Cas0), \+ sous_complement(F) ), Cas),
    assertion(Cas \== []), verdict_des_cas(pg, Gr, Cas, c_pg).
sous_complement(complement(_, _, _)) :- !.
sous_complement(T) :- compound(T), T =.. [_|As], member(A, As), sous_complement(A).
test(decide_comme_role_de_g0, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas), verdict_des_cas(g0, Gr, Cas, c_g0).
test(verificateur_sur_des_preuves_alterees, [forall(graine(Gr))]) :-
    generer(Gr, tout, Cas), verdict_des_cas(alterees, Gr, Cas, c_alterees).

:- end_tests(p3v3_prop).

% =================================================================================================================
% T2 (§ 5.3) : la conservativité contre l'arbre de base ; les preuves 0.4 de la base sont revérifiées (§ 8.1, C4)
% =================================================================================================================

comparer_a_la_base(Cas0, Sorties) :-
    findall(cas(I, G, Q), ( member(cas(I, C, Q), Cas0), gr(C, G) ), Entrees),
    dossier(D), directory_file_path(D, 'donnees_p3v3/base_noyau.pl', Script),
    lancer_sur_la_base(Script, Entrees, [], Sorties).

norme(resultat(S, El, C), resultat(S, El1, C)) :- maplist(norme_el, El, El1).
norme_el(preuve(I, [noyau(_), connaissances(_), H, L], R, S, J, Hs), preuve(I, [H, L], R, S, J, Hs)) :- !.
norme_el(X, X).

% la version des connaissances du processus courant (elle porte des numéros de génération, propres à chaque processus)
connaissances_courantes(Vk) :-
    adaptation_04:k04(connaissances_essai, [fr, en], K), K:version(Vk).

base_presente :-
    \+ faux,
    (   base_disponible -> true
    ;   commit_de_base(C),
        format(user_error, "~nAVERTISSEMENT : conservativité contre la base SAUTÉE (commit ~w absent du dépôt).~n", [C]),
        fail ).

:- if(\+ faux).
:- use_module(adaptation_04, []).
:- endif.

:- begin_tests(p3v3_conservativite, [condition(base_presente)]).

% graphes sans Λ ni complement : mêmes valeurs, statuts et preuves ; les preuves 0.4 restent acceptées
test(anciens_graphes_memes_resultats_et_preuves, [forall(graine(Gr))]) :-
    generer(Gr, sans_complement, Cas0), maplist([cas(I, C0, Q), cas(I, C, Q)]>>sans_lambda(C0, C), Cas0, Cas),
    comparer_a_la_base(Cas, Sorties), length(Cas, N), assertion(length(Sorties, N)),
    connaissances_courantes(Vk),
    findall(I-E,
            ( member(res(I, RB), Sorties), memberchk(cas(I, C, Q), Cas), gr(C, G),
              ecart_base(G, Q, RB, Vk, E), E \== ok ), Ecarts),
    findall(S, member(res(_, resultat(S, _, _)), Sorties), Ss), publier('statuts de la base', Gr, Ss),
    assertion(memberchk(etablie, Ss)),
    ( Ecarts == [] -> true ; Ecarts = [I1-E1|_], memberchk(cas(I1, C1, Q1), Cas),
      format(user_error, "~nécarts : ~q~n  ~q ~q~n  ~q~n", [I1, C1, Q1, E1]), fail ).

ecart_base(G, Q, RB, Vk, E) :-
    resultat(G, Q, R), norme(RB, A), norme(R, B),
    (   A =@= B -> E0 = ok ; E0 = resultats(base(A), courant(B)) ),
    (   E0 == ok, RB = resultat(St, Ps, _), memberchk(St, [etablie, etablie_sous_hypotheses]),
        member(preuve(I, [Nv, connaissances(_), H, L], Rg, S, J, Hs), Ps),
        verif(G, Q, preuve(I, [Nv, connaissances(Vk), H, L], Rg, S, J, Hs), V), V \== accepte
    ->  E = preuve_0_4_rejetee(V)
    ;   E = E0 ).

:- end_tests(p3v3_conservativite).
