:- encoding(utf8).
/*  Points, domaines et contraintes (docs/ETAPE2_SENS_LIBELLES.md, § 2 D2-D6, § 3.6, § 4.2 T1 et T2, § 4.3, § 4.4, § 4.6,
    § 5.4, § 7.1 INV-Δ2, Δ3, Δ4, § 7.2). Interface : typage_contraintes (inventaire/7, domaine_initial/7, resoudre/2), § 6.1.

    Les K sont synthétiques (module typ_k : sens/4, exhaustif/1, fondement/2), les concepts sont de petits entiers, la disjonction
    est une table de paires écrite dans le test (call(Disjoints, S, T, Premisses)). Les attendus sont ceux de la spécification ; la
    référence générative est une énumération écrite ici : la consistance d'arc naïve (D4) et toutes les affectations complètes
    (D5, § 4.2 : ⊥ est un concept hors de l'inventaire ; l'identité est l'égalité des concepts, une valeur d'un partenaire est une
    instance de ⊥ pour un point ouvert ; ⊥ n'est disjoint de rien).

    Graine : OEDIPAMAAS_GRAINE_TYPAGE (20261224) ; tirages : OEDIPAMAAS_TYPAGE_CAS (400). */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(yall)).
:- use_module('aide_typage').
:- use_module('../../oedipamaas/typage/contraintes', []).

:- dynamic typ_k:sens/4, typ_k:exhaustif/1, typ_k:paire/2, typ_k:alias_mot/2.

typ_k:fondement(sens(L, C, W, S), attestee(prov(essai, L))) :- typ_k:sens(L, C, W, S).
typ_k:fondement(exhaustif(sens(L, C, W)), attestee(prov(essai_cloture, W))) :- typ_k:exhaustif(sens(L, C, W)).
typ_k:concept(S) :- integer(S).
typ_k:disj(S, T, [paire_disjointe(A, B)-hypothese(connaissance_non_attestee, table(essai), [])]) :-
    ( typ_k:paire(S, T) -> A = S, B = T ; typ_k:paire(T, S) -> A = T, B = S ).

% le mot d'un point ; deux points identifiés (meme_point, même occurrence) portent le même mot
mot(P, W) :- ( typ_k:alias_mot(P, Q) -> true ; Q = P ), atomic_list_concat([mot, '_', Q], W).

% un problème décrit : points p(Id, Langue, Clos (oui|non), Sens), disjonctions [S-T], clôtures de configuration,
% identifications [meme(P,Q)], contraintes [id(P,Q) | comp(Y, Xs)]
installer(pb(Points, Disj, _, Memes, _)) :-
    retractall(typ_k:sens(_, _, _, _)), retractall(typ_k:exhaustif(_)), retractall(typ_k:paire(_, _)), retractall(typ_k:alias_mot(_, _)),
    forall(member(meme(P2, P1), Memes), assertz(typ_k:alias_mot(P2, P1))),
    forall(member(p(P, L, Clos, Ss), Points),
           ( mot(P, W),
             forall(member(S, Ss), assertz(typ_k:sens(L, n, W, S))),
             ( Clos == oui -> assertz(typ_k:exhaustif(sens(L, n, W))) ; true ) )),
    forall(member(S-T, Disj), assertz(typ_k:paire(S, T))).

contrainte_api(id(P, Q), identite(P, Q, [appariement(P, Q)-hypothese(connaissance_non_attestee, essai_appariement, [])])).
contrainte_api(comp(Y, Xs), compatible(Y, Xs, [classement(Y)-hypothese(connaissance_non_attestee, essai_classement, [])])).

resoudre(PB, R) :- resoudre(PB, [], R).
resoudre(PB, Clotures, R) :-
    installer(PB),
    PB = pb(Points, _, _, Memes, Cs),
    maplist([p(P, L, _, _), var(P, L, n, W)]>>mot(P, W), Points, Vars),
    maplist([meme(A, B), meme(A, B, [prefixe(A, B)-hypothese(connaissance_non_attestee, essai_prefixe, [])])]>>true, Memes, Ids),
    maplist(contrainte_api, Cs, CsApi),
    typage_contraintes:resoudre(probleme(typ_k, Clotures, Vars, Ids, CsApi, typ_k:disj), R).

% ---- lecture du résultat

dom(resultat(Ds, _, _, _, _, _), P, Restant, Etat) :- memberchk(domaine(P, _, _, Restant, Etat), Ds).
restant(R, P, V) :- dom(R, P, V, _).
etat(R, P, E) :- dom(R, P, _, E).
exclus(resultat(_, Es, _, _, _, _), P, V, C, K) :- member(exclusion(P, V, C, K), Es).
exclus(R, P, V) :- exclus(R, P, V, _, _).

% ---- un point : raccourcis
pt(P, L, Clos, Ss, p(P, L, Clos, Ss)).

% ---- les invariants de la spécification sur un résultat (§ 7.1)

invariants(PB, R) :-
    PB = pb(Points, _, _, _, _),
    R = resultat(Ds, Es, Ts, Ks, Prems, _),
    % INV-Δ2 : toute valeur initiale absente du restant a une exclusion ; toute valeur exclue est absente du restant
    forall(member(domaine(P, Init, _, Restant, _), Ds),
           forall(( member(V, Init), \+ memberchk(V, Restant) ),
                  assertion(memberchk_exclusion(P, V, Es)))),
    forall(member(exclusion(P, V, _, _), Es), ( memberchk(domaine(P, _, _, Rst, _), Ds), assertion(\+ memberchk(V, Rst)) )),
    % INV-Δ3 : un domaine non vide a un témoin de sa composante ; un domaine vide a une contradiction
    forall(member(domaine(P, _, _, Restant, Etat), Ds),
           (   Etat == vide
           ->  assertion(Restant == []),
               assertion(Ks \== [])
           ;   assertion(Restant \== []),
               assertion(( member(temoin(_, Aff), Ts), member(Q-W, Aff), representant(PB, P, Q), memberchk(W, Restant) )) )),
    % les témoins satisfont toutes les contraintes (D5)
    forall(member(temoin(_, Aff), Ts),
           ( assertion(temoin_admissible(PB, Aff)),
             forall(member(Q-W, Aff), ( memberchk(domaine(Q, _, _, RQ, _), Ds), assertion(memberchk(W, RQ)) )) )),
    % INV-Δ4 : ⊥ ne disparaît que par C-trad (avec un point clos) ou par la fermeture d'une composante contradictoire (§ 4.6)
    forall(member(exclusion(_, bot, C, _), Es), assertion(( C = trad(_) ; C = ac(_, [trad(_)]) ; C = ac(_, [sans_temoin]) ))),
    % § 6.2 : chaque prémisse citée figure dans les prémisses, avec son fondement
    forall(member(exclusion(_, _, _, Cles), Es),
           forall(member(Cle, Cles), assertion(memberchk(Cle-_, Prems)))),
    % un point dont aucune valeur n'est retirée n'est pas « réduit » : états (§ 4.6 : vide, fixe, inchangé, ouvert)
    forall(( member(domaine(P, Init, _, Restant, Etat), Ds), member(p(P, _, _, _), Points) ),
           assertion(etat_attendu(P, Init, Restant, Es, Etat))).

memberchk_exclusion(P, V, Es) :- member(exclusion(P, V, _, _), Es), !.

etat_attendu(P, _Init, Restant, Es, Etat) :-
    (   Restant == [] -> Att = vide
    ;   Restant = [V], V \== bot -> Att = fixe
    ;   \+ member(exclusion(P, _, _, _), Es) -> Att = inchange
    ;   Att = ouvert ),
    Att == Etat.

representant(pb(_, _, _, Memes, _), P, Q) :- ( Q = P ; member(meme(P, Q), Memes) ; member(meme(Q, P), Memes) ).

temoin_admissible(pb(Points, Disj, _, _, Cs), Aff) :-
    forall(member(id(P, Q), Cs),
           ( memberchk(P-V, Aff), memberchk(Q-W, Aff) -> paire_identite(Points, P, V, Q, W) ; true )),
    forall(member(comp(Y, Xs), Cs),
           ( memberchk(Y-V, Aff)
           ->  member_compatible(Disj, V, Xs, Aff)
           ;   true )).
% § 4.2 : (s, s), (bot, bot), (s, bot_Q) si s n'est pas dans V_K(Q) et Q ouvert, symétriquement
paire_identite(_, _, V, _, W) :- V == W, !.
paire_identite(Points, _, V, Q, bot) :- V \== bot, memberchk(p(Q, _, non, S), Points), \+ memberchk(V, S), !.
paire_identite(Points, P, bot, _, W) :- W \== bot, memberchk(p(P, _, non, S), Points), \+ memberchk(W, S).

member_compatible(Disj, V, Xs, Aff) :- member(X, Xs), memberchk(X-W, Aff), \+ disjoints_t(Disj, V, W), !.
disjoints_t(Disj, V, W) :- V \== bot, W \== bot, ( memberchk(V-W, Disj) ; memberchk(W-V, Disj) ), !.

% ---- la référence générative ------------------------------------------------------------------------------------------------

% les points liés par identité (transitivement)
groupe(Cs, P, G) :- fermeture(Cs, [P], [P], G0), sort(G0, G).
fermeture(_, [], Vus, Vus).
fermeture(Cs, [P|File], Vus, G) :-
    findall(Q, ( member(id(P, Q), Cs) ; member(id(Q, P), Cs) ), Qs0), sort(Qs0, Qs), subtract(Qs, Vus, Nv),
    append(Vus, Nv, Vus1), append(File, Nv, File1), fermeture(Cs, File1, Vus1, G).

% V(p) matérialisé : V_K, et pour un point ouvert les concepts de son groupe d'identité, puis ⊥
dom_ref(pb(Points, _, _, _, Cs), P, D) :-
    memberchk(p(P, _, Clos, Ss), Points),
    (   Clos == oui -> sort(Ss, D)
    ;   groupe(Cs, P, G),
        findall(S, ( member(Q, G), memberchk(p(Q, _, _, Sq), Points), member(S, Sq) ), All0),
        append(Ss, All0, All), sort(All, D0), append(D0, [bot], D) ).

% deux lectures de la spécification, qui encadrent le résultat :
%   stricte  : un ⊥ instancié par un concept connu EST ce concept (l'identité est l'égalité des valeurs, T2 : « en concepts ») ;
%   littérale : (s, ⊥_Q) est admis aussi si s n'est pas dans V_K(Q), les deux points ouverts (§ 4.2), et ⊥ reste hors de toute
%               compatibilité (§ 2 D3). Le filtrage ne doit ni exclure une valeur supportée en lecture stricte, ni garder une
%               valeur sans support d'arc en lecture littérale.
ok_contrainte(M, Pts, _, id(P, Q), [V, W]) :-
    (   V == W -> true
    ;   M == litterale, pt_ouvert(Pts, P, SP), pt_ouvert(Pts, Q, SQ),
        ( W == bot, V \== bot, \+ memberchk(V, SQ) ; V == bot, W \== bot, \+ memberchk(W, SP) ) -> true ).
ok_contrainte(_, _, Disj, comp(_, _), [V|Ws]) :- member(W, Ws), \+ disjoints_t(Disj, V, W), !.

pt_ouvert(Points, P, S) :- memberchk(p(P, _, non, S), Points).

pts_contrainte(id(P, Q), [P, Q]).
pts_contrainte(comp(Y, Xs), [Y|Xs]).

% valeur V du point P dans la contrainte C : existe-t-il un tuple dans les domaines courants ?
support(Pts, Disj, Doms, C, P, V) :-
    pts_contrainte(C, Ps),
    maplist(valeur_de(Doms, P, V), Ps, Ws),
    ok_contrainte(litterale, Pts, Disj, C, Ws), !.

valeur_de(Doms, P, V, Q, W) :- ( Q == P -> W = V ; memberchk(Q-D, Doms), member(W, D) ).

arc(PB, Doms0, Doms) :-
    PB = pb(Pts, Disj, _, _, Cs),
    findall(P-D1, ( member(P-D, Doms0), include(partout_soutenue(Pts, Disj, Doms0, Cs, P), D, D1) ), Doms1),
    ( Doms1 == Doms0 -> Doms = Doms0 ; arc(PB, Doms1, Doms) ).

partout_soutenue(Pts, Disj, Doms, Cs, P, V) :-
    forall(( member(C, Cs), pts_contrainte(C, Ps), memberchk(P, Ps) ), support(Pts, Disj, Doms, C, P, V)).

solution(Mode, PB, Doms, Aff) :-
    PB = pb(Pts, Disj, _, _, Cs),
    affecter(Doms, Mode, Pts, Disj, Cs, [], Aff).

affecter([], _, _, _, _, A0, A) :- reverse(A0, A).
affecter([P-D|R], M, Pts, Disj, Cs, A0, A) :-
    member(V, D), A1 = [P-V|A0],
    forall(( member(C, Cs), pts_contrainte(C, Ps), memberchk(P, Ps), forall(member(Q, Ps), memberchk(Q-_, A1)) ),
           ( maplist(valeur_fixee(A1), Ps, Ws), ok_contrainte(M, Pts, Disj, C, Ws) )),
    affecter(R, M, Pts, Disj, Cs, A1, A).

valeur_fixee(Aff, Q, W) :- memberchk(Q-W, Aff).

% la composante d'un point (contraintes, de proche en proche)
composante(pb(_, _, _, _, Cs), P, Comp) :- comp_f(Cs, [P], [P], C0), sort(C0, Comp).
comp_f(_, [], Vus, Vus).
comp_f(Cs, [P|File], Vus, G) :-
    findall(Q, ( member(C, Cs), pts_contrainte(C, Ps), memberchk(P, Ps), member(Q, Ps) ), Qs0), sort(Qs0, Qs),
    subtract(Qs, Vus, Nv), append(Vus, Nv, Vus1), append(File, Nv, File1), comp_f(Cs, File1, Vus1, G).

% attendu : pour chaque point, Supportees (valeurs d'une solution complète, lecture stricte) et Arc (point fixe de la consistance
% d'arc, lecture littérale) ; une composante sans solution, même littérale : tout vide (§ 5.4, D5)
reference(PB, P, Supportees, Arc) :-
    PB = pb(Points, _, _, _, _),
    findall(Q-D, ( member(p(Q, _, _, _), Points), dom_ref(PB, Q, D) ), Doms0),
    composante(PB, P, Comp),
    include(dans(Comp), Doms0, DComp),
    pb_restreint(PB, Comp, PBc),
    arc(PBc, DComp, DArc),
    (   \+ solution(litterale, PBc, DComp, _) -> Supportees = [], Arc = []
    ;   findall(V, ( solution(stricte, PBc, DComp, S), memberchk(P-V, S) ), Vs), sort(Vs, Supportees),
        memberchk(P-Arc, DArc) ).

pb_restreint(pb(Points, D, X, M, Cs), Comp, pb(Points, D, X, M, Cs1)) :-
    include(contrainte_dans(Comp), Cs, Cs1).

dans(Comp, Q-_) :- memberchk(Q, Comp).
contrainte_dans(Comp, C) :- pts_contrainte(C, Ps), subset(Ps, Comp).

comparer_reference(PB, R) :-
    PB = pb(Points, _, _, _, _),
    forall(member(p(P, _, _, _), Points),
           ( reference(PB, P, Supportees, Arc),
             restant(R, P, Obt0), sort(Obt0, Obt),
             % sûreté : aucune valeur avec support n'est exclue ; complétude de l'arc : le filtrage retire les valeurs sans support d'arc
             (   forall(member(C, Supportees), couverte(Points, P, C, Obt)), subset(Obt, Arc) -> true
             ;   format(user_error, "point ~w : supportees ~w, arc ~w, obtenu ~w~n", [P, Supportees, Arc, Obt]), fail ) )).

% une valeur supportée est présente, ou couverte par ⊥ (point ouvert, concept hors de son inventaire)
couverte(Points, P, C, Obt) :-
    ( memberchk(C, Obt) -> true ; memberchk(bot, Obt), memberchk(p(P, _, non, S), Points), \+ memberchk(C, S) ).

% ---- le générateur ----------------------------------------------------------------------------------------------------------

tirer_sens(Ss) :- include([_]>>(random(R), R < 0.45), [1, 2, 3, 4], Ss).

tirer(pb(Points, Disj, [], [], Cs)) :-
    random_between(2, 4, N),
    findall(p(P, L, Clos, Ss),
            ( between(1, N, I), atom_concat(p, I, P), random_member(L, [en, fr]), ( random(R), R < 0.6 -> Clos = oui ; Clos = non ), tirer_sens(Ss) ),
            Points),
    findall(S-T, ( member(S, [1, 2, 3, 4]), member(T, [1, 2, 3, 4]), S < T, random(R), R < 0.3 ), Disj),
    findall(Id, member(p(Id, _, _, _), Points), Ids),
    random_between(0, 3, NC),
    findall(C, ( between(1, NC, _), tirer_contrainte(Points, Ids, C) ), Cs0),
    sort(Cs0, Cs).

tirer_contrainte(Points, Ids, C) :-
    (   random(R), R < 0.4,
        findall(A-B, ( member(p(A, en, _, _), Points), member(p(B, fr, _, _), Points) ), Paires), Paires \== []
    ->  random_member(A-B, Paires), C = id(A, B)
    ;   random_member(Y, Ids), select(Y, Ids, Autres), Autres \== [],
        random_permutation(Autres, [X1|Reste]),
        ( Reste = [X2|_], random(R2), R2 < 0.3 -> sort([X1, X2], Xs) ; Xs = [X1] ),
        C = comp(Y, Xs) ).

% ---- aides métamorphiques

exclusions_pv(resultat(_, Es, _, _, _, _), L) :- findall(P-V, member(exclusion(P, V, _, _), Es), L0), sort(L0, L).
restants(resultat(Ds, _, _, _, _, _), L) :- findall(P-Rs, member(domaine(P, _, _, Rs, _), Ds), L0), sort(L0, L).
etats(resultat(Ds, _, _, _, _, _), L) :- findall(P-E, member(domaine(P, _, _, _, E), Ds), L0), sort(L0, L).

% R2 ne grandit aucun domaine par rapport à R1 : une valeur nouvelle ne peut être qu'une instance de ⊥ d'un domaine qui le contenait
pas_plus_grand(PB2, R1, R2) :-
    PB2 = pb(Points, _, _, _, _),
    forall(member(p(P, _, _, Ss), Points),
           ( restant(R1, P, A), restant(R2, P, B),
             forall(member(V, B), assertion(( memberchk(V, A) ; memberchk(bot, A), \+ memberchk(V, Ss) ))) )).

% ======================================================================================================================
:- begin_tests(typage_inventaire).

test(clos_par_K) :-
    installer(pb([p(a, en, oui, [2, 1])], [], [], [], [])), mot(a, W),
    typage_contraintes:inventaire(typ_k, [], en, n, W, Vs, Inv),
    assertion(Vs == [1, 2]), assertion(Inv = clos(_)),
    typage_contraintes:domaine_initial(typ_k, [], en, n, W, D, _), assertion(D == [1, 2]).

test(ouvert_avec_bot) :-
    installer(pb([p(a, en, non, [1])], [], [], [], [])), mot(a, W),
    typage_contraintes:inventaire(typ_k, [], en, n, W, _, Inv), assertion(Inv == ouvert),
    typage_contraintes:domaine_initial(typ_k, [], en, n, W, D, _), assertion(( memberchk(bot, D), memberchk(1, D) )).

% cas limite : la clôture de configuration ne porte que sur un inventaire non vide (§ 4.6 : K1, « noms anglais non vides »)
test(cloture_de_configuration_non_vide_seulement) :-
    installer(pb([p(a, en, non, [1]), p(b, en, non, []), p(c, fr, non, [1])], [], [], [], [])),
    Cl = [cloture(en, n, hypothese(connaissance_non_attestee, k1, []))],
    mot(a, Wa), mot(b, Wb), mot(c, Wc),
    typage_contraintes:inventaire(typ_k, Cl, en, n, Wa, _, Ia), assertion(Ia = clos(hypothese(_, k1, _))),
    typage_contraintes:inventaire(typ_k, Cl, en, n, Wb, _, Ib), assertion(Ib == ouvert),
    typage_contraintes:inventaire(typ_k, Cl, fr, n, Wc, _, Ic), assertion(Ic == ouvert).

test(aucun_sens_aucune_cloture) :-
    resoudre(pb([p(a, en, non, [])], [], [], [], []), R),
    assertion(restant(R, a, [bot])).

:- end_tests(typage_inventaire).

:- begin_tests(typage_t1_t2).

% T1 : inventaire français ouvert : aucune exclusion anglaise par C-trad
test(t1_aucune_exclusion_anglaise) :-
    PB = pb([p(e, en, oui, [1, 2, 3]), p(f, fr, non, [1])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, e, [1, 2, 3])),
    assertion(\+ exclus(R, e, _)).

% T1, cas limite : français ouvert et vide ; anglais ouvert (⊥_u supporté)
test(t1_francais_vide) :-
    PB = pb([p(e, en, non, [1, 2]), p(f, fr, non, [])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(\+ exclus(R, e, _)).

% T1, symétrie : anglais ouvert, français clos : aucune exclusion française
test(t1_symetrique) :-
    PB = pb([p(e, en, non, [1]), p(f, fr, oui, [1, 2, 3])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(\+ exclus(R, f, _)), assertion(restant(R, f, [1, 2, 3])).

% T1, chaîne : anglais - français - anglais, tout le reste ouvert : rien n'est exclu du point anglais clos
test(t1_chaine_de_deux_identites) :-
    PB = pb([p(e, en, oui, [1, 2]), p(f, fr, non, [1]), p(g, en, non, [1])], [], [], [], [id(e, f), id(g, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, e, [1, 2])).

% T2 : anglais clos, français ouvert : le domaine français devient celui de l'anglais, ⊥_v compris, en concepts
test(t2_transfert) :-
    PB = pb([p(e, en, oui, [1, 2]), p(f, fr, non, [2, 3])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, e, [1, 2])),
    assertion(( restant(R, f, Rf), sort(Rf, [1, 2]) )),
    assertion(exclus(R, f, 3, _, _)), assertion(exclus(R, f, bot, _, _)).

% T2 : les deux clos : intersection
test(t2_intersection) :-
    PB = pb([p(e, en, oui, [1, 2]), p(f, fr, oui, [2, 3])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, e, [2])), assertion(restant(R, f, [2])),
    assertion(etat(R, e, fixe)), assertion(etat(R, f, fixe)),
    assertion(exclus(R, e, 1, trad(f), _)).

% T2, cas limite : intersection vide : contradiction, tout est vide, rien ne revient à l'inventaire initial (§ 5.4)
test(t2_intersection_vide) :-
    PB = pb([p(e, en, oui, [1]), p(f, fr, oui, [2])], [], [], [], [id(e, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(etat(R, e, vide)), assertion(etat(R, f, vide)),
    R = resultat(_, _, _, Ks, _, _), assertion(Ks = [contradiction(comp(_), _, _)]).

% T2 : « après les exclusions anglaises » : le français reçoit le domaine anglais réduit par C-cls
test(transfert_apres_exclusion) :-
    PB = pb([p(y, en, oui, [1, 2]), p(x, en, oui, [10]), p(f, fr, non, [2])], [2-10], [], [], [comp(y, [x]), id(y, f)]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [1])), assertion(( restant(R, f, Rf), Rf == [1] )).

:- end_tests(typage_t1_t2).

:- begin_tests(typage_cls).

% positif : X clos, s disjoint de tous les sens de X : exclu par C-cls, avec la clôture de X parmi les prémisses (§ 4.3)
test(exclusion_avec_cloture) :-
    PB = pb([p(y, en, oui, [1, 2]), p(x, en, oui, [10])], [2-10], [], [], [comp(y, [x])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [1])), assertion(etat(R, y, fixe)),
    assertion(exclus(R, y, 2, cls(x), _)),
    mot(x, Wx),
    assertion(( exclus(R, y, 2, _, Cles), memberchk(exhaustif(sens(en, n, Wx)), Cles),
                memberchk(paire_disjointe(_, _), Cles) )).

% négatif (§ 4.6) : la disjonction ne suffit pas sans inventaire clos du mot qui contredit
test(inventaire_ouvert_aucune_exclusion) :-
    PB = pb([p(y, en, oui, [1, 2]), p(x, en, non, [10])], [2-10], [], [], [comp(y, [x])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [1, 2])), assertion(\+ exclus(R, y, _)).

% négatif : un sens compatible avec l'un des sens de X n'est pas exclu
test(un_support_suffit) :-
    PB = pb([p(y, en, oui, [2]), p(x, en, oui, [10, 11])], [2-10], [], [], [comp(y, [x])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [2])), assertion(\+ exclus(R, y, _)).

% cas limite : X ouvert et vide ; Y ouvert : ⊥ n'est jamais interdit par une compatibilité (INV-Δ4)
test(bot_n_est_jamais_interdit) :-
    PB = pb([p(y, en, non, [2]), p(x, en, oui, [10])], [2-10], [], [], [comp(y, [x])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [bot])), assertion(\+ exclus(R, y, bot)).

% têtes disjonctives (§ 4.3) : s est exclue si disjointe de tous les sens de toutes les têtes
test(tetes_disjonctives_exclusion) :-
    PB = pb([p(y, en, oui, [1, 2]), p(x1, en, oui, [10]), p(x2, en, oui, [11])], [2-10, 2-11, 1-10], [], [], [comp(y, [x1, x2])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, y, [1])), assertion(exclus(R, y, 2, cls([x1, x2]), _)),
    assertion(\+ exclus(R, y, 1)).

test(tetes_disjonctives_une_ouverte) :-
    PB = pb([p(y, en, oui, [2]), p(x1, en, oui, [10]), p(x2, en, non, [11])], [2-10, 2-11], [], [], [comp(y, [x1, x2])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(\+ exclus(R, y, 2)).

% monosémie (§ 3, § 5.3) : un sens sans exclusion, inventaire clos : fixé
test(monosemie_fixee_sans_exclusion) :-
    PB = pb([p(y, en, oui, [1])], [], [], [], []),
    resoudre(PB, R), invariants(PB, R),
    assertion(etat(R, y, fixe)), assertion(\+ exclus(R, y, _)).

:- end_tests(typage_cls).

:- begin_tests(typage_soeurs).

% l'en-tête partagé : une sœur close restreint l'en-tête, qui restreint l'autre sœur (§ 4.4)
test(propagation_par_l_en_tete) :-
    PB = pb([p(h, en, oui, [20, 21]), p(s1, en, oui, [30]), p(s2, en, oui, [31, 32])],
            [30-21, 31-20], [], [], [comp(s1, [h]), comp(s2, [h])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, h, [20])), assertion(restant(R, s2, [32])), assertion(etat(R, s2, fixe)).

% négatif : la clé ouverte (⊥) supporte tout sens de l'en-tête ; rien n'est exclu
test(soeur_ouverte_ne_restreint_pas) :-
    PB = pb([p(h, en, oui, [20, 21]), p(s1, en, non, [30]), p(s2, en, oui, [31, 32])],
            [30-21, 31-20], [], [], [comp(s1, [h]), comp(s2, [h])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, h, [20, 21])), assertion(restant(R, s2, [31, 32])).

% le nombre de sœurs qui fondent l'exclusion de l'en-tête est rapporté, hors de toute preuve (§ 4.4)
test(appui_des_soeurs) :-
    PB = pb([p(h, en, oui, [20, 21]), p(s1, en, oui, [30]), p(s2, en, oui, [33]), p(s3, en, oui, [34])],
            [30-21, 33-21, 34-21], [], [], [comp(s1, [h]), comp(s2, [h]), comp(s3, [h])]),
    resoudre(PB, R), invariants(PB, R),
    R = resultat(_, _, _, _, _, As),
    assertion(restant(R, h, [20])),
    assertion(memberchk(appui(h, 21, _, 3), As)).

% composante contradictoire : tous les points vides, ⊥ compris, contradiction/3 ; une autre composante intacte (§ 4.6, § 5.4)
test(composante_contradictoire_fermee) :-
    PB = pb([p(h, en, oui, [20, 21]), p(s1, en, oui, [30]), p(s2, en, oui, [31]), p(s3, en, non, [30]), p(seul, en, oui, [1, 2])],
            [30-21, 31-20], [], [], [comp(s1, [h]), comp(s2, [h]), comp(s3, [h])]),
    resoudre(PB, R), invariants(PB, R),
    forall(member(P, [h, s1, s2, s3]), ( assertion(restant(R, P, [])), assertion(etat(R, P, vide)) )),
    assertion(restant(R, seul, [1, 2])), assertion(etat(R, seul, inchange)),
    R = resultat(_, _, _, Ks, _, _), assertion(Ks = [contradiction(comp(_), _, _)]),
    assertion(\+ ( exclus(R, _, bot, C, _), C \= ac(_, [sans_temoin]) )).

% D5 : une composante cohérente par arcs mais sans affectation complète : vide, contradiction
test(sans_temoin_malgre_la_consistance_d_arc) :-
    compat_table(Paires),
    findall(S-T, ( member(S-As, [1-[3], 2-[4], 3-[5], 4-[6], 5-[2], 6-[1]]), member(T, [1,2,3,4,5,6]), groupe_de(S, GS), groupe_de(T, GT),
                   autorise(GS, GT), \+ memberchk(T, As) ), Disj0),
    Paires = Disj0,
    PB = pb([p(a, en, oui, [1, 2]), p(b, en, oui, [3, 4]), p(c, en, oui, [5, 6])], Disj0, [], [],
            [comp(a, [b]), comp(b, [c]), comp(c, [a])]),
    resoudre(PB, R), invariants(PB, R),
    forall(member(P, [a, b, c]), assertion(etat(R, P, vide))),
    R = resultat(_, _, Ts, Ks, _, _), assertion(Ks \== []), assertion(Ts == []).

% les disjonctions de la composante circulaire : a=1 va avec b=3, b=3 avec c=5, c=5 avec a=2 (idem 2,4,6)
compat_table(_).
groupe_de(S, G) :- ( S =< 2 -> G = a ; S =< 4 -> G = b ; G = c ).
autorise(a, b). autorise(b, c). autorise(c, a).

% un témoin qui demande un retour arrière : le premier choix en ordre standard échoue
test(temoin_avec_retour_arriere) :-
    PB = pb([p(a, en, oui, [1, 2]), p(b, en, oui, [3, 4]), p(c, en, oui, [5, 6])],
            [1-4, 2-3, 3-6, 4-5, 5-1, 6-2], [], [], [comp(a, [b]), comp(b, [c]), comp(c, [a])]),
    resoudre(PB, R), invariants(PB, R),
    comparer_reference(PB, R).

% P_pref : deux points identifiés ont le même domaine ; une contrainte portant sur l'un restreint l'autre
test(meme_point_un_seul_domaine) :-
    PB = pb([p(h, en, oui, [20, 21]), p(h2, en, oui, [20, 21]), p(s1, en, oui, [30])],
            [30-21], [], [meme(h2, h)], [comp(s1, [h2])]),
    resoudre(PB, R), invariants(PB, R),
    assertion(restant(R, h, [20])), assertion(restant(R, h2, [20])).

:- end_tests(typage_soeurs).

% ======================================================================================================================
:- begin_tests(typage_proprietes).

test(contre_l_enumeration_exhaustive) :-
    graine(G), set_random(seed(G)), nombre_de_cas(400, N),
    flag(typ_excl, _, 0), flag(typ_contra, _, 0), flag(typ_bot, _, 0),
    forall(between(1, N, I),
           ( tirer(PB), resoudre(PB, R),
             (   invariants(PB, R), comparer_reference(PB, R) -> true
             ;   format(user_error, "graine ~w tirage ~w : ~w~n  resultat ~w~n", [G, I, PB, R]), fail ),
             ( exclusions_pv(R, [_|_]) -> flag(typ_excl, E, E + 1) ; true ),
             ( R = resultat(_, _, _, [_|_], _, _) -> flag(typ_contra, C, C + 1) ; true ),
             ( restants(R, Rs), member(_-L, Rs), memberchk(bot, L) -> flag(typ_bot, B, B + 1) ; true ) )),
    flag(typ_excl, NE, NE), flag(typ_contra, NC, NC), flag(typ_bot, NB, NB),
    assertion(NE > 20), assertion(NC > 5), assertion(NB > 20).

% déterminisme et permutation : même résultat (terme identique) sous toute permutation des entrées et des faits de K
test(determinisme_et_permutation) :-
    graine(G), set_random(seed(G)), nombre_de_cas(200, N),
    forall(between(1, N, I),
           ( tirer(PB), resoudre(PB, R1), resoudre(PB, R1b),
             assertion(R1 == R1b),
             PB = pb(Ps, D, X, M, Cs),
             permuter(Ps, Ps0), maplist([p(P, L, C, Ss), p(P, L, C, Ss1)]>>permuter(Ss, Ss1), Ps0, Ps2),
             permuter(D, D2), permuter(Cs, Cs2),
             resoudre(pb(Ps2, D2, X, M, Cs2), R2),
             (   R1 == R2 -> true
             ;   format(user_error, "graine ~w tirage ~w : permutation ~w~n~w~n~w~n", [G, I, PB, R1, R2]), fail ) )).

% M1 : échanger en et fr (avec les inventaires et les clôtures) donne les mêmes domaines
test(echange_des_langues) :-
    graine(G), set_random(seed(G)), nombre_de_cas(200, N),
    forall(between(1, N, I),
           ( tirer(PB), PB = pb(Ps, D, X, M, Cs), resoudre(PB, R1),
             maplist([p(P, L, C, S), p(P, L2, C, S)]>>( L == en -> L2 = fr ; L2 = en ), Ps, Ps2),
             resoudre(pb(Ps2, D, X, M, Cs), R2),
             restants(R1, A1), restants(R2, A2), etats(R1, E1), etats(R2, E2),
             exclusions_pv(R1, X1), exclusions_pv(R2, X2),
             (   A1 == A2, E1 == E2, X1 == X2 -> true
             ;   format(user_error, "graine ~w tirage ~w : echange ~w~n", [G, I, PB]), fail ) )).

% M1 sur la clôture de configuration : clore « en » puis échanger les étiquettes revient à clore « fr »
test(echange_des_clotures) :-
    PB1 = pb([p(y, en, non, [1, 2]), p(x, en, non, [10])], [2-10], [], [], [comp(y, [x])]),
    PB2 = pb([p(y, fr, non, [1, 2]), p(x, fr, non, [10])], [2-10], [], [], [comp(y, [x])]),
    resoudre(PB1, [cloture(en, n, hypothese(connaissance_non_attestee, k1, []))], R1),
    resoudre(PB2, [cloture(fr, n, hypothese(connaissance_non_attestee, k1, []))], R2),
    restants(R1, A), restants(R2, B), assertion(A == B), assertion(restant(R1, y, [1])).

% renommer les points de façon cohérente donne un résultat isomorphe
test(renommage) :-
    graine(G), set_random(seed(G)), nombre_de_cas(200, N),
    forall(between(1, N, I),
           ( tirer(PB), PB = pb(Ps, D, X, M, Cs), resoudre(PB, R1),
             findall(P, member(p(P, _, _, _), Ps), Ids), permuter([q9, q3, q7, q1, q5, q2], Nv0),
             length(Ids, NI), length(Nv, NI), append(Nv, _, Nv0),
             pairs_keys_values(Map, Ids, Nv),
             maplist({Map}/[p(P, L, C, S), p(Q, L, C, S)]>>memberchk(P-Q, Map), Ps, Ps2),
             maplist(renommer_c(Map), Cs, Cs2),
             resoudre(pb(Ps2, D, X, M, Cs2), R2),
             restants(R1, A1), exclusions_pv(R1, X1), etats(R1, E1),
             renommer_cles(Map, A1, A1r), renommer_cles(Map, E1, E1r), renommer_cles(Map, X1, X1r),
             restants(R2, A2), etats(R2, E2), exclusions_pv(R2, X2),
             (   A1r == A2, E1r == E2, X1r == X2 -> true
             ;   format(user_error, "graine ~w tirage ~w : renommage ~w ~w~n", [G, I, Map, PB]), fail ) )).

renommer_c(M, id(P, Q), id(P2, Q2)) :- memberchk(P-P2, M), memberchk(Q-Q2, M).
renommer_c(M, comp(Y, Xs), comp(Y2, Xs2)) :-
    memberchk(Y-Y2, M), maplist({M}/[X, X2]>>memberchk(X-X2, M), Xs, Xs1), sort(Xs1, Xs2).
renommer_cles(M, L, R) :- maplist({M}/[K-V, K2-V]>>memberchk(K-K2, M), L, R0), sort(R0, R).

% antitonie : une contrainte, une disjonction ou une clôture de plus ne fait jamais grandir un domaine
test(antitonie_contrainte) :-
    graine(G), set_random(seed(G)), nombre_de_cas(300, N),
    forall(between(1, N, I),
           ( tirer(PB), PB = pb(Ps, D, X, M, Cs),
             findall(Id, member(p(Id, _, _, _), Ps), Ids),
             tirer_contrainte(Ps, Ids, C), \+ memberchk(C, Cs), !,
             PB2 = pb(Ps, D, X, M, [C|Cs]),
             resoudre(PB, R1), resoudre(PB2, R2),
             (   pas_plus_grand(PB2, R1, R2) -> true
             ;   format(user_error, "graine ~w tirage ~w : ajout de ~w a ~w~n", [G, I, C, PB]), fail )
           ; true )).

test(antitonie_disjonction) :-
    graine(G), set_random(seed(G)), nombre_de_cas(300, N),
    forall(between(1, N, I),
           ( tirer(PB), PB = pb(Ps, D, X, M, Cs),
             random_between(1, 3, S), Sp is S + 1, \+ memberchk(S-Sp, D)
           ->  PB2 = pb(Ps, [S-Sp|D], X, M, Cs),
               resoudre(PB, R1), resoudre(PB2, R2),
               (   pas_plus_grand(PB2, R1, R2) -> true
               ;   format(user_error, "graine ~w tirage ~w : ajout de ~w a ~w~n", [G, I, S-Sp, PB]), fail )
           ;   true )).

test(antitonie_cloture_et_son_retrait) :-
    graine(G), set_random(seed(G)), nombre_de_cas(300, N),
    forall(between(1, N, I),
           ( tirer(PB), PB = pb(Ps, D, X, M, Cs),
             (   select(p(P, L, non, S), Ps, Reste)
             ->  PB2 = pb([p(P, L, oui, S)|Reste], D, X, M, Cs),
                 resoudre(PB, R1), resoudre(PB2, R2),
                 (   pas_plus_grand(PB2, R1, R2) -> true
                 ;   format(user_error, "graine ~w tirage ~w : cloture de ~w dans ~w~n", [G, I, P, PB]), fail ),
                 % retirer la clôture (de PB2 à PB) n'ajoute aucune exclusion sur les valeurs de l'inventaire (M6)
                 exclusions_pv(R1, X1), exclusions_pv(R2, X2),
                 forall(( member(Q-V, X1), memberchk(p(Q, _, _, Sq), Ps), memberchk(V, Sq) ),
                        assertion(( memberchk(Q-V, X2) ; format(user_error, "graine ~w tirage ~w : ~w exclu sans cloture seulement ~w~n", [G, I, Q-V, PB]), fail )))
             ;   true ) )).

:- end_tests(typage_proprietes).
