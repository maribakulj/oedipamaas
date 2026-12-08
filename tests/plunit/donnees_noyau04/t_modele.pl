:- encoding(utf8).
/*  Le modèle de test de NOYAU 0.4 (docs/NOYAU_0_4.md, § 2, § 3.1 à 3.3), recalculé par le banc d'après le contrat seul,
    sur l'interface K (sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2). Il ne lit ni le moteur ni le
    vérificateur : il sert d'oracle aux propriétés (G1, G2, INC-1 à INC-4, homographies).

    Périmètre : des graphes d'entités (type seulement, polarité positive ou négative), sans coréférence, nom, événement,
    rôle ni relation ; les atomes sont des `type(v(X), T)`. L'« occurrence » O d'un appui est l'assertion `entite(O, W, _)`.

    Une « connaissance supposée » Ass (INC-4) est une liste de faits tenus pour certains.
*/
:- module(t_modele, [ sens_mot/4, noeuds_type/4, fait_certain/3, atteint_inclus/5, classer_negation/6,
                      faits_de_lien/6, faits_non_certains_de_lien/6, hyps_connaissance_pour/3,
                      s0_du_lien/2, incompatibilites/6, atteint_sous/3, noeuds_atteints_par_sous/3,
                      negations_du_graphe/2, inc3/5, lexique_partiel_k/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).

% =================================================================================================================
% § 3.1 : les nœuds
% =================================================================================================================

% Sens(L, n, W) : les sens de K s'il y en a, sinon le repli mot(L, W) (D20, dans la langue)
sens_mot(K, L, W, Ns) :-
    findall(N, K:sens(L, n, W, N), Ns0), sort(Ns0, Ns1),
    ( Ns1 == [] -> Ns = [mot(L, W)] ; Ns = Ns1 ).
% Noeuds(L, n, T) : {T} si T est un nœud, sinon Sens(L, n, T)
noeuds_type(K, L, T, Ns) :- ( K:concept(T) -> Ns = [T] ; sens_mot(K, L, T, Ns) ).

% =================================================================================================================
% La certitude d'un fait, avec une connaissance supposée
% =================================================================================================================

fait_certain(K, Ass, F) :-
    (   memberchk(F, Ass) -> true
    ;   K:fondement(F, Fo), ( Fo = attestee(_) ; Fo = postulat(_, _) ), !
    ).

% les pas d'inclusion : Mode = certain (fait certain, ou supposé) | tout (tout pas visible)
pas_inclus(K, Ass, Mode, A, B) :-
    K:inclus(A, B),
    (   Mode == tout -> true ; fait_certain(K, Ass, inclus(A, B)) ).

% n atteint s par des pas inclus (ou n = s)
atteint_inclus(K, Ass, Mode, N, S) :-
    (   N == S -> true
    ;   chemin_inclus(K, Ass, Mode, N, S, [N]) -> true
    ).
chemin_inclus(K, Ass, Mode, N, S, Vis) :-
    pas_inclus(K, Ass, Mode, N, M), \+ memberchk(M, Vis),
    (   M == S -> true ; chemin_inclus(K, Ass, Mode, M, S, [M|Vis]) ).

% =================================================================================================================
% § 3.3 : la classe d'une négation (une entité niée de mot WN, langue LN) face à un côté « atome »
%   Cote = type(LA, T) | noeud(N)           (l'atome de type T lu dans LA, ou un nœud pris tel quel : au_sens, INC-2)
%   Classe = certaine | lecture | connaissance(Faits) | aucune
% =================================================================================================================

cote(K, type(L, T), Paires, Exh) :-
    (   K:concept(T) -> Paires = [T-none], Exh = oui
    ;   sens_mot(K, L, T, Ns),
        findall(N-F, ( member(N, Ns), ( N = mot(_, _) -> F = none ; F = sens(L, n, T, N) ) ), Paires),
        Exh = exh(L, T)
    ).
cote(_, noeud(N), [N-none], oui).
cote_mot(K, L, W, Paires, exh(L, W)) :-
    sens_mot(K, L, W, Ns),
    findall(N-F, ( member(N, Ns), ( N = mot(_, _) -> F = none ; F = sens(L, n, W, N) ) ), Paires).

exhaustivite_ok(_, _, oui).
exhaustivite_ok(K, Ass, exh(L, W)) :-
    (   \+ K:sens(L, n, W, _) -> \+ retenu_k(K, L, W), \+ lexique_partiel_k(K, L)
                                                          % repli mot/2 d'un mot absent de toute ressource (D20) ;
                                                          % le repli d'un mot RETENU n'est pas exhaustif (§ 1.4, point 9),
                                                          % ni celui d'un mot sans sens/4 sous lexique_partiel(L) (point 13)
    ;   K:exhaustif(sens(L, n, W)), fait_certain(K, Ass, exhaustif(sens(L, n, W)))
    ).
% K:retenu/3 est une primitive de K 0.4 (§ 1.4) : un K qui ne l'exporte pas est une erreur, jamais un repli
retenu_k(K, L, W) :- K:retenu(L, n, W).
% K:lexique_partiel/1 (point 13) : un K qui ne la définit pas vaut lexique_partiel vide (le contrat l'écrit ainsi)
lexique_partiel_k(K, L) :- catch(K:lexique_partiel(L), error(existence_error(procedure, _), _), fail).
fait_ok(_, _, none).
fait_ok(K, Ass, F) :- F \== none, fait_certain(K, Ass, F).

classer_negation(K, Ass, Cote, LN, WN, Classe) :-
    cote(K, Cote, PA, ExhA), cote_mot(K, LN, WN, PN, ExhN),
    findall(c(N, FN, S, FS), ( member(N-FN, PA), member(S-FS, PN) ), Cs),
    (   certaine(K, Ass, PA, PN, ExhA, ExhN, Cs) -> Classe = certaine
    ;   member(c(N, FN, S, FS), Cs), fait_ok(K, Ass, FN), fait_ok(K, Ass, FS),
        atteint_inclus(K, Ass, certain, N, S) -> Classe = lecture
    ;   findall(c(N, FN, S, FS), ( member(c(N, FN, S, FS), Cs), atteint_inclus(K, Ass, tout, N, S) ), Reliees),
        Reliees \== [] -> faits_de_negation(K, Ass, Reliees, Faits), Classe = connaissance(Faits)
    ;   Classe = aucune
    ).

certaine(K, Ass, PA, PN, ExhA, ExhN, Cs) :-
    exhaustivite_ok(K, Ass, ExhA), exhaustivite_ok(K, Ass, ExhN),
    forall(member(_-F, PA), fait_ok(K, Ass, F)), forall(member(_-F, PN), fait_ok(K, Ass, F)),
    forall(member(c(N, _, S, _), Cs), atteint_inclus(K, Ass, certain, N, S)).

% les faits non certains φ d'un chemin reliant un couple (n, s) : par accessibilité (indépendant du chemin)
faits_de_negation(K, Ass, Reliees, Faits) :-
    findall(F, ( member(c(_, FN, _, FS), Reliees), member(F, [FN, FS]), F \== none, \+ fait_certain(K, Ass, F) ), Fs1),
    findall(inclus(A, B), ( K:inclus(A, B), \+ fait_certain(K, Ass, inclus(A, B)),
                            member(c(N, _, S, _), Reliees),
                            atteint_inclus(K, Ass, tout, N, A), atteint_inclus(K, Ass, tout, B, S) ), Fs2),
    append(Fs1, Fs2, Fs), sort(Fs, Faits).

% =================================================================================================================
% § 3.2 : les faits d'un lien cité (couverture ou chemin)
% =================================================================================================================

s0_du_lien(couverture(_, S0, _), S0).
s0_du_lien(chemin(_, [S0|_]), S0).

% faits_de_lien(+K, +LT, +LQ, +T, +Lien, -Faits) : les pas (nommés inclus/sous), sens(LT, W, S0), sens(LQ, T, Sn), et pour
% une couverture l'exhaustif(sens(LT,n,W)) s'il existe (R1)
faits_de_lien(K, LT, LQ, T, Lien, Faits) :-
    chemins_du_lien(Lien, W, Chs, Exh),
    findall(F, ( member(Ch, Chs), faits_chaine(K, LT, LQ, W, T, Ch, F) ), Fs0),
    (   Exh == oui, K:exhaustif(sens(LT, n, W)) -> Fs1 = [exhaustif(sens(LT, n, W))|Fs0] ; Fs1 = Fs0 ),
    sort(Fs1, Faits).
chemins_du_lien(couverture(W, _, Chs), W, Chs, oui).
chemins_du_lien(chemin(W, Ch), W, [Ch], non).
faits_chaine(K, LT, LQ, W, T, Ch, F) :-
    Ch = [S0|_], last(Ch, Sn),
    (   K:sens(LT, n, W, S0), F = sens(LT, n, W, S0)
    ;   \+ K:concept(T), K:sens(LQ, n, T, Sn), F = sens(LQ, n, T, Sn)
    ;   append(_, [A, B|_], Ch), ( K:inclus(A, B) -> F = inclus(A, B) ; F = sous(A, B) )
    ).

faits_non_certains_de_lien(K, LT, LQ, T, Lien, Fs) :-
    faits_de_lien(K, LT, LQ, T, Lien, Faits),
    exclude(fait_certain_k(K), Faits, Fs).
fait_certain_k(K, F) :- fait_certain(K, [], F).

% les hypothèses connaissance(...) qu'exigent ces faits (V4 : K:fondement rend hypothese(Nat, Prov, Cond))
hyps_connaissance_pour(_, [], []).
hyps_connaissance_pour(K, [F|Fs], Hs) :-
    findall(hyp(N, connaissance(F, P, C)), K:fondement(F, hypothese(N, P, C)), H1),
    hyps_connaissance_pour(K, Fs, H2), append(H1, H2, Hs).

% =================================================================================================================
% L'accessibilité par `sous` (R1 / R2 : chaque sens atteint-il le type ?)
% =================================================================================================================

atteint_sous(K, S, Cibles) :-
    (   memberchk(S, Cibles) -> true
    ;   chemin_sous(K, S, Cibles, [S]) -> true
    ).
chemin_sous(K, N, Cibles, Vis) :-
    K:sous(N, M), \+ memberchk(M, Vis),
    (   memberchk(M, Cibles) -> true ; chemin_sous(K, M, Cibles, [M|Vis]) ).
noeuds_atteints_par_sous(K, S, Ns) :-
    findall(M, ( chemin_sous_tous(K, S, [S], M) ), Ns0), sort([S|Ns0], Ns).
chemin_sous_tous(K, N, Vis, M) :-
    K:sous(N, M0), \+ memberchk(M0, Vis),
    (   M = M0 ; chemin_sous_tous(K, M0, [M0|Vis], M) ).

% =================================================================================================================
% § 2 : les incompatibilités, recalculées
% =================================================================================================================

% les négations du graphe : [E-W] (entités niées)
negations_du_graphe(G, Ns) :-
    findall(E-W, ( member(entite(E, W, _), G), memberchk(polarite(E, neg), G) ), Ns).

% occurrences d'une preuve : occ(O, S0, Lien, T, WO) pour chaque justification d'un atome type
occurrences(G, Js, Occs) :-
    findall(occ(O, S0, Lien, T, WO),
            ( member(j(_, type(_, T), appui(O, _, _, Lien)), Js), s0_du_lien(Lien, S0), member(entite(O, WO, _), G) ), Occs).

% incompatibilites(+K, +G, +LT, +LQ, +Preuve, -Violations)
incompatibilites(K, G, LT, LQ, preuve(_, _, _, _, Js, Hs), Viols) :-
    negations_du_graphe(G, Negs), occurrences(G, Js, Occs),
    findall(inc1(O, S1, S2), ( member(occ(O, S1, _, _, _), Occs), member(occ(O, S2, _, _, _), Occs), S1 @< S2 ), V1),
    findall(inc2(O, S0, N), ( member(occ(O, S0, _, _, _), Occs), member(N-WN, Negs),
                              classer_negation(K, [], noeud(S0), LT, WN, certaine) ), V2),
    inc3(K, Negs, LT, Hs, V3),
    inc4(K, Negs, LT, LQ, Occs, Hs, V4),
    append([V1, V2, V3, V4], Viols).

% INC-3 : deux negation_autre_sens(L1,A1) et (L2,A2) qu'une même négation N touche, dont l'inventaire est
% certainement exhaustif, et dont chaque sens inclut tous les nœuds du type de A1 ou tous ceux du type de A2
inc3(K, Negs, LT, Hs, V) :-
    findall(inc3(A1, A2, N),
            ( member(hyp(_, negation_autre_sens(L1, A1)), Hs), member(hyp(_, negation_autre_sens(L2, A2)), Hs), A1 @< A2,
              member(N-WN, Negs), A1 = type(_, T1), A2 = type(_, T2),
              classer_negation(K, [], type(L1, T1), LT, WN, lecture),
              classer_negation(K, [], type(L2, T2), LT, WN, lecture),
              exhaustivite_ok(K, [], exh(LT, WN)),
              sens_mot(K, LT, WN, Ss), noeuds_type(K, L1, T1, N1), noeuds_type(K, L2, T2, N2),
              forall(member(S, Ss), ( inclut_tous(K, S, N1) ; inclut_tous(K, S, N2) )) ),
            V).
inclut_tous(K, S, Ns) :- forall(member(N, Ns), atteint_inclus(K, [], tout, N, S)).

% INC-4 : en tenant pour certains les faits des hypothèses connaissance(...), aucune prémisse citée (l'atome de la
% requête lu dans LQ, l'assertion avec son mot lue dans LT) ne devient niée de façon certaine, et aucune
% negation_non_etablie de la preuve ne trouve de couple relié
inc4(K, Negs, LT, LQ, Occs, Hs, V) :-
    findall(F, member(hyp(_, connaissance(F, _, _)), Hs), Ass0), sort(Ass0, Ass),
    findall(inc4(atome(O, T), N), ( member(occ(O, _, _, T, _), Occs), member(N-WN, Negs),
                                    classer_negation(K, Ass, type(LQ, T), LT, WN, certaine) ), V1),
    findall(inc4(mot(O, WO), N), ( member(occ(O, _, _, _, WO), Occs), member(N-WN, Negs),
                                   classer_negation(K, Ass, type(LT, WO), LT, WN, certaine) ), V2),
    findall(inc4(non_etablie(L, A), N),
            ( member(hyp(_, negation_non_etablie(L, A, Faits)), Hs), A = type(_, T), member(N-WN, Negs),
              classer_negation(K, [], type(L, T), LT, WN, connaissance(Faits)),
              (   classer_negation(K, Ass, type(L, T), LT, WN, certaine)
              ;   classer_negation(K, Ass, type(L, T), LT, WN, lecture) ) ), V3),
    append([V1, V2, V3], V).
