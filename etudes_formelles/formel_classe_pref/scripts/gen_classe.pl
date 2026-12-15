% Recherche systématique d'un contre-exemple à l'invariance de la classe (vraie / sous hypothèses) et du statut, en calcul
% complet, sous la politique rang_traduction_cumule (index simulé en mémoire) et sous des politiques adverses dont la clé
% ne varie que sur les candidats lexicaux ; témoins : des politiques dont la clé varie sur les candidats de nom.
% Aucun fichier du dépôt n'est modifié : K, graphe, index et politiques de test sont en mémoire.
% Usage : swipl gen_classe.pl RACINE N GRAINE SORTIE
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(random)).
:- use_module(library(pairs)).
:- initialization(main, main).

:- dynamic rangs_sens:rang_sens/6.

main :-
    current_prolog_flag(argv, [Racine, NA, GA, Sortie|_]),
    atom_number(NA, N), atom_number(GA, Graine),
    atom_concat(Racine, '/tests/plunit/donnees_noyau04/t_harnais', H), use_module(H),
    atom_concat(Racine, '/oedipamaas/socle/preference', Pr), use_module(Pr, []),
    atom_concat(Racine, '/oedipamaas/k/cles', Cl), use_module(Cl, []),
    enregistrer_politiques,
    assertz(preference:index_pret(rang_traduction_cumule, simule)),
    open(Sortie, write, S),
    nb_setval(compte, c{cas:0, erreurs:0, lex_ecart:0, rang_ecart:0, nom_ecart:0, rejets:0,
                        incomplet_h:0, z_oui:0, pred_faux:0, deux_phases_change:0, statut_nom_ecart:0}),
    forall(between(1, N, I), un_cas(S, Graine, I)),
    nb_getval(compte, C), format(S, "~nBILAN ~q~n", [C]), close(S),
    format("~q~n", [C]).

politiques([historique, rang_traduction_cumule, lexA, lexB, nomA, nomB]).
enregistrer_politiques :-
    forall(member(P, [lexA, lexB, nomA, nomB]), assertz(preference:politique(P, 1, aucune))),
    assertz((preference:cle_candidat(lexA, _, candidat(_, appui(_, _, _, Lien), _, _), C) :-
                ( lexical(Lien, S0) -> nb_getval(graine_pol, G), term_hash(G-a-S0, C) ; C = 0 ))),
    assertz((preference:cle_candidat(lexB, _, candidat(_, appui(O, _, _, Lien), _, _), C) :-
                ( lexical(Lien, _) -> nb_getval(graine_pol, G), term_hash(G-b-O-Lien, C) ; C = 0 ))),
    assertz((preference:cle_candidat(nomA, _, candidat(At, appui(O, _, _, Lien), _, _), C) :-
                ( At = nom(_, _) -> nb_getval(graine_pol, G), term_hash(G-c-O-Lien, C) ; C = 0 ))),
    assertz((preference:cle_candidat(nomB, _, candidat(At, appui(O, _, _, _), _, _), C) :-
                ( At = nom(_, Ks) -> nb_getval(graine_pol, G), term_hash(G-d-O-Ks, C0), C is -C0 ; C = 0 ))).
lexical(couverture(_, S0, _), S0).
lexical(chemin(_, [S0|_]), S0).
:- multifile preference:cle_candidat/4.

% --- le tirage ---------------------------------------------------------------------------------------------------
tirer(Ps, X) :- random(R), tirer_(Ps, R, X).
tirer_([P-X|_], R, X) :- R < P, !.
tirer_([P-_|Ps], R, X) :- R1 is R - P, tirer_(Ps, R1, X).

fo(att, F, att(F)). fo(prop, F, prop(F)).
ajouter(none, _, Fs, Fs) :- !.
ajouter(M, F, Fs, [E|Fs]) :- fo(M, F, E).

k_aleatoire(Fs, Sw, W2) :-
    tirer([0.6-[sa, sb], 0.4-[sa, sb, sc]], Sw),
    tirer([0.6-att, 0.2-prop, 0.2-none], Exw),
    foldl(sens_alea(Exw), Sw, [], F1),
    ajouter(Exw, exhaustif(sens(en, n, w)), F1, F2),
    findall(S-T, ( member(S, Sw), member(T, [t1, t2]) ), STs),
    foldl([S-T, A0, A]>>( tirer([0.45-att, 0.25-prop, 0.30-none], M), ajouter(M, sous(S, T), A0, A) ), STs, F2, F3),
    tirer([0.35-oui, 0.65-non], W2),
    (   W2 == oui
    ->  F4 = [att(sens(en, n, w2, s2)), att(exhaustif(sens(en, n, w2)))|F3],
        foldl([S, A0, A]>>( tirer([0.25-att, 0.25-prop, 0.5-none], M), ajouter(M, inclus(S, s2), A0, A) ), [t1|Sw], F4, F5)
    ;   F5 = F3
    ),
    tirer([0.7-att, 0.3-prop], Mv), ajouter(Mv, sens(en, v, tenir, st), F5, F5a), ajouter(att, exhaustif(sens(en, v, tenir)), F5a, F5b),
    tirer([0.6-att, 0.4-prop], Mt), ajouter(Mt, sous(st, tv), F5b, F5c),
    % les individus
    Cles = ['AAA', 'BBB', 'CCC', 'DDD'],
    foldl(cle_aleatoire, Cles, F5c, F6),
    tirer([0.3-att, 0.25-prop, 0.45-none], A12), ajouter(A12, alias(i1, i2), F6, F7),
    tirer([0.3-att, 0.25-prop, 0.45-none], A23), ajouter(A23, alias(i2, i3), F7, F8),
    (   \+ ( A12 == att, A23 == att ), maybe(0.3) -> F9 = [att(distincts(i1, i3, essai))|F8] ; F9 = F8 ),
    (   A12 == none, maybe(0.2) -> Fs = [att(distincts(i1, i2, essai))|F9] ; Fs = F9 ).
cle_aleatoire(C, A0, A) :-
    getenv('GEN_FOCAL', _), !,
    tirer([0.4-[i1], 0.4-[i2], 0.2-[]], Is),
    foldl(designe_alea(att, C), Is, A0, A1),
    ( Is == [] -> A = A1 ; ajouter(att, exhaustif(designe(en, C)), A1, A) ).
cle_aleatoire(C, A0, A) :-
    (   nb_getval(mode_gen, gabarit)
    ->  tirer([0.8-att, 0.05-prop, 0.15-none], Ex), tirer([0.15-0, 0.75-1, 0.1-2], NI)
    ;   tirer([0.65-att, 0.1-prop, 0.25-none], Ex), tirer([0.2-0, 0.55-1, 0.25-2], NI)
    ), random_permutation([i1, i2, i3], Is0), length(Is, NI), append(Is, _, Is0),
    foldl(designe_alea(Ex, C), Is, A0, A1),
    ( Is == [], Ex == att -> A = A1 ; ajouter(Ex, exhaustif(designe(en, C)), A1, A) ).

sens_alea(Exw, S, A0, A) :- ( Exw == att -> M = att ; tirer([0.85-att, 0.15-prop], M) ), ajouter(M, sens(en, n, w, S), A0, A).
designe_alea(Ex, C, I, B0, B) :- ( Ex == att -> M = att ; tirer([0.85-att, 0.15-prop], M) ), ajouter(M, designe(en, C, I), B0, B).
formes([aaa, bbb, ccc, ddd]).
cles_alea(Ks) :- ( nb_getval(mode_gen, gabarit) -> tirer([0.25-1, 0.75-2], N) ; random_between(1, 2, N) ), random_permutation(['AAA', 'BBB', 'CCC', 'DDD'], P), length(Ks0, N), append(Ks0, _, P), msort(Ks0, Ks).
graphe_et_requete(W2, GF, F) :-
    formes(Fo),
    (   nb_getval(mode_gen, gabarit)
    ->  random_between(3, 4, NN), random_permutation(Fo, FoP),
        findall(nom(Id, e1, X, P), ( between(1, NN, J), nth1(J, FoP, X), atom_concat(n, J, Id), atom_concat(p_n, J, P) ), Ns)
    ;   random_between(2, 4, NN),
        findall(nom(Id, e1, X, P), ( between(1, NN, J), random_member(X, Fo), atom_concat(n, J, Id), atom_concat(p_n, J, P) ), Ns)
    ),
    ( maybe(0.08) -> random_member(Xz, Fo), Nz = [nom(nz, e1, Xz, p_nz), neg(nz)] ; Nz = [] ),
    ( W2 == oui, maybe(0.7) -> E3 = [entite(e3, w2, p_e3), neg(e3)] ; E3 = [] ),
    ( maybe(0.3)
    ->  random_member(Xy, Fo), Y = [entite(e2, w, p_e2), nom(ny, e2, Xy, p_ny)],
        ( maybe(0.5) -> Yd = [distinct(e1, e2)] ; Yd = [] ),
        cles_alea(Ksy), Ay = [nom(v(y), Ksy), distincts(v(x), v(y))],
        ( maybe(0.3) -> Ay2 = [type(v(y), t1)] ; Ay2 = [] )
    ;   Y = [], Yd = [], Ay = [], Ay2 = []
    ),
    ( maybe(0.3) -> Ev = [evenement(v1, tenir, p_v1), role(v1, agent, e1)], Aev = [evenement(v(e), tv), role(v(e), agent, v(x))] ; Ev = [], Aev = [] ),
    append([[entite(e1, w, p_e1)], Ns, Nz, E3, Y, Yd, Ev], GF),
    cles_alea(K1), cles_alea(K2),
    ( maybe(0.3) -> cles_alea(K3), A3 = [nom(v(x), K3)] ; A3 = [] ),
    ( maybe(0.6) -> T1 = [type(v(x), t1)] ; T1 = [] ),
    ( maybe(0.5) -> T2 = [type(v(x), t2)] ; T2 = [] ),
    append([[nom(v(x), K1), nom(v(x), K2)], A3, T1, T2, Ay, Ay2, Aev], As0),
    random_permutation(As0, As), F = et(As).

rangs_aleatoires(Sw) :-
    retractall(rangs_sens:rang_sens(_, _, _, _, _, _)),
    k_cles:cles_du_lemme(w, Cles),
    forall(member(S, Sw), ( maybe(0.8) -> random_between(1, 3, R), forall(member(C, Cles), assertz(rangs_sens:rang_sens(en, n, C, S, R, b))) ; true )).

% --- un cas ----------------------------------------------------------------------------------------------------------
un_cas(S, Graine, I) :-
    Sd is Graine * 100003 + I, set_random(seed(Sd)), nb_setval(graine_pol, Sd),
    ( getenv('GEN_FOCAL', _) -> nb_setval(mode_gen, gabarit) ; maybe(0.6) -> nb_setval(mode_gen, gabarit) ; nb_setval(mode_gen, libre) ),
    k_aleatoire(Fs, Sw, W2), graphe_et_requete(W2, GF, F),
    rangs_aleatoires(Sw),
    atom_concat(kgen_, I, KNom),
    catch(( t_harnais:reconstruire_k(KNom, KNom, complet, Fs), t_harnais:graphe_de(en, GF, G),
            jouer(KNom, G, F, Res) ),
          E, Res = erreur(E)),
    compter(cas),
    (   Res = erreur(E2)
    ->  compter(erreurs), format(S, "~d ERREUR ~q~n", [I, E2])
    ;   analyser(S, I, Fs, GF, F, Res)
    ),
    ( current_module(KNom) -> true ; true ).

jouer(K, G, F, r(Rs, Z)) :-
    politiques(Ps),
    findall(P-x(St, Cpl, Proj, Verdicts),
            ( member(P, Ps),
              Opts = [langue_requete(en), preference(P), budget(inf)],
              satisfaction:satisfaire(K, G, requete(q, F), Opts, resultat(St, Els, Cpl)),
              satisfaction:solutions_classees(K, G, requete(q, F), [langue_requete(en), preference(P)], vue(Cert, _, _, _)),
              findall(Sg-Sel-Kd, ( member(cert(Cl, Sg, Sel), Cert), ( Cl == vraie -> Kd = vraie ; Kd = sous ) ), Proj0), msort(Proj0, Proj),
              include([X]>>( X = preuve(_, _, _, _, _, _) ), Els, Prs),
              findall(V, ( member(Pv, Prs), verificateur:verifier(K, G, requete(q, F), en, Pv, V) ), Verdicts) ),
            Rs),
    exact(K, G, F, Z).

% Z : pour chaque certifiable sous historique, l'existence d'une combinaison de L = 0 partout (compatible, INC-6 comprise),
% et la prédiction de la proposition 2 corrigée (parcours réduit aux atomes nom)
exact(K, G, F, Z) :-
    Opts = [langue_requete(en), preference(historique)],
    satisfaction:avec_session(K, Opts,
        user:in_temporary_module(M, satisfaction:charger(M, G),
            user:exact_(K, M, F, Opts, Z))).
exact_(K, M, F, Opts, Z) :-
    satisfaction:poser_langues(M, Opts), satisfaction:poser_preference(M, Opts),
    satisfaction:vue(K, M, F, [budget(inf)], vue(Cert, _, _, _)),
    findall(z(Sg, Sel, Kd, Ze, Pred), ( member(cert(Cl, Sg, Sel), Cert), ( Cl == vraie -> Kd = vraie ; Kd = sous ),
                                       z_existe(K, M, Sg, Sel, Ze, Pred) ), Z).
z_existe(K, M, S, Sel, Ze, Pred) :-
    findall(A, ( member(_-A, Sel), requetes:atome(A) ), As),
    satisfaction:hyps_contraintes(K, M, S, Sel, Hc), satisfaction:entites_citees(K, M, S, Sel, Es),
    satisfaction:classes_distinctes(K, M, S, Sel, Ds),
    maplist(satisfaction:candidats_d_atome(K, M, S), As, Css),
    (   Hc \== [] -> Ze = hc, Pred = sous
    ;   maplist(zeros, Css, Css0),
        ( once(( satisfaction:choix_conjoint(K, M, Css0, [], Hc, Es, Ch), \+ satisfaction:inc6_violee(K, M, Ch, Hc, Ds) )) -> Ze = oui ; Ze = non ),
        % la prédiction : tout atome hors nom a un candidat de L = 0, et le parcours réduit aux atomes nom rend L = 0 partout
        partition([Ai-_]>>( Ai = nom(_, _) ), Css, CsN, CsF),
        (   forall(member(_-Cs, CsF), memberchk((0-_)-_, Cs)),
            once(( satisfaction:choix_conjoint(K, M, CsN, [], Hc, Es, ChN), \+ satisfaction:inc6_violee(K, M, ChN, Hc, Ds) )),
            forall(member(r(_, _, H), ChN), H == [])
        ->  Pred = vraie ; Pred = sous )
    ).
zeros(Ai-Cs, Ai-Cs0) :- include([(L-_)-_]>>( L =:= 0 ), Cs, Cs0).

compter_libre(Cle) :- nb_getval(compte, C0), ( V0 = C0.get(Cle) -> true ; V0 = 0 ), V is V0 + 1, C = C0.put(Cle, V), nb_setval(compte, C).
compter(Cle) :- nb_getval(compte, C0), V is C0.get(Cle) + 1, C = C0.put(Cle, V), nb_setval(compte, C).

analyser(S, I, Fs, GF, F, r(Rs, Z)) :-
    memberchk(historique-x(Sh, Ch, Ph, _), Rs),
    format(S, "~d statut_h ~w nb_cert ~d z ~q~n", [I, Sh, 0, Z]), atom_concat(st_, Sh, Cst), compter_libre(Cst),
    forall(( member(_-x(_, _, _, Vs), Rs), member(V, Vs), V \== accepte ), ( compter(rejets), format(S, "~d REJET ~q~n", [I, V]) )),
    forall(( member(P-x(Sp, Cp, Pp, _), Rs), P \== historique, ( Sp-Cp-Pp \== Sh-Ch-Ph ) ),
           ( (   memberchk(P, [lexA, lexB]) -> compter(lex_ecart), Tag = 'ECART_LEX'
             ;   P == rang_traduction_cumule -> compter(rang_ecart), Tag = 'ECART_RANG'
             ;   compter(nom_ecart), Tag = ecart_nom, ( Sp \== Sh -> compter(statut_nom_ecart) ; true )
             ),
           format(S, "~d ~w ~w : ~w/~w contre historique ~w/~w~n   K=~q~n   G=~q~n   F=~q~n", [I, Tag, P, Sp, Pp, Sh, Ph, Fs, GF, F]) ) ),
    forall(member(z(Sg, Sel, Kd, Ze, Pred), Z),
           (   ( Ze == oui -> compter(z_oui) ; true ),
               ( Kd == sous, Ze == oui -> compter(incomplet_h), compter(deux_phases_change),
                                         format(S, "~d incompletude_historique ~q~n   F=~q~n", [I, Sg-Sel, F]) ; true ),
               ( Kd \== Pred -> compter(pred_faux), format(S, "~d PREDICTION_FAUSSE ~q ~w ~w~n   K=~q~n   G=~q~n   F=~q~n", [I, Sg, Kd, Pred, Fs, GF, F]) ; true ) )).
