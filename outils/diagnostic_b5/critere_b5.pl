:- encoding(utf8).
/*  Critères C_E, C_X et C_C de l'étude B5 / F2-L1 (docs/mesures/ETUDE_B5_F2L1_1912.md), portés du prototype de l'architecte formel
    (19/12) en outil de mesure hors production (QB5-2, SPEC_CE.md, § 6). Aucun changement du noyau : le module ne lit que les
    primitives de K (alias/2, distincts/3, designe/3, fondement/2) et la preuve preuve/6 rendue par le noyau. La clé du nom du texte est
    dans le lien cité (designation(C, _, _), designation_chaine(C, _), designation_par_cle(C)), les langues dans l'en-tête
    (langues(LT, LQ)), les classes dans σ. Ni le graphe ni le noyau ne sont nécessaires.

    Différences avec le prototype (les définitions et les verdicts sont inchangés ; chaque différence est sans effet sur d(E, X, C, T)) :
      - la mémoïsation des relevés de K (aretes/2, aretes_certaines/2, distincts_certains/2, paires_interdites/2) : un K fixe n'est pas
        relu à chaque appel (oublier_cache/0 la vide : à appeler quand K change) ;
      - le message d'avertissement « la preuve viole INC-5/6 sous K » est remplacé par critere_b5_ext/4, qui rend les violations sous K
        (V5-V6), attendues vides pour une conclusion établie sans hypothèse ;
      - critere_b5_ext/4 rend aussi les violations d'INC-6 sous K⁻ (INC-6 « par arête », instrument de diagnostic).

    critere_b5(+K, +Preuve, -Verdict)    Verdict = d(E, X, C, Temoins)
      E (C_E, par arête)       depend | independant : la combinaison citée satisfait INC-5 et INC-6 sous K, et l'une des deux est
                               violée sous K⁻ (K privé de ses alias non certains réfutés, § 2.0 de la campagne A).
      X (C_X, lecture exacte d'INC-5, bornée)  depend | independant | indetermine : un groupe INC-5 est satisfait sous K (B5) mais
                               aucun de ses couples n'est relié par un chemin dont la promotion respecte INV-K5. Calcul exact par
                               choix d'une classe exclue dans chaque couple certainement distinct de la composante : O(2^k (V+E)),
                               k = nombre de couples de classes certainement distinctes de la composante ; indetermine si k > 16.
      C (C_C, par composante)  contamine | sain : un groupe INC-5 n'est satisfait sous K que par des couples dont la composante
                               d'alias quelconques contient deux classes certainement distinctes (sur-approximation de C_X).
      Temoins : inc5(R, D1, D2) (sous K⁻) | inc6(A, B) (sous K⁻) | inc5x(R, D1, D2) | inc5c(R, D1, D2).
    Seule la combinaison citée est regardée (aucune recherche d'une autre combinaison).

    critere_b5_ext(+K, +Preuve, -Verdict, -Details)    Details = details(ViolK, Inc6Moins) : ViolK = V5-V6 les violations d'INC-5 et d'INC-6
      sous K (listes vides pour une preuve que le noyau a établie) ; Inc6Moins = les inc6(A, B) violées sous K⁻ ([] : INC-6 « par arête »
      ne retirerait pas cette combinaison).  */
:- module(critere_b5, [ critere_b5/3, critere_b5_ext/4, composante_contaminee/3, aretes_refutees/2, certainement_distincts/3, oublier_cache/0 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).

k_max(16).

% --- les faits de K -------------------------------------------------------------------------------------------------------
defini(K, N/A) :- functor(H, N, A), catch(predicate_property(K:H, defined), _, fail).
certain_fait(K, F) :- K:fondement(F, Fo), ( Fo = attestee(_) ; Fo = postulat(_, _) ), !.
% les relevés de K sont mémoïsés (K ne change pas pendant l'examen d'un document) ; oublier_cache/0 quand K change
:- dynamic cache_/3.
oublier_cache :- retractall(cache_(_, _, _)).
memo(K, Cle, Val, Calcul) :-
    (   cache_(K, Cle, V0) -> Val = V0
    ;   call(Calcul, V1), assertz(cache_(K, Cle, V1)), Val = V1 ).

aretes(K, Es) :- memo(K, aretes, Es, aretes_(K)).
aretes_(K, Es) :- ( defini(K, alias/2) -> findall(A-B, K:alias(A, B), Es0) ; Es0 = [] ), sort(Es0, Es).
aretes_certaines(K, Es) :- memo(K, aretes_certaines, Es, aretes_certaines_(K)).
aretes_certaines_(K, Es) :- aretes(K, As), findall(A-B, ( member(A-B, As), certain_fait(K, alias(A, B)) ), Es).
distincts_certains(K, Ds) :- memo(K, distincts_certains, Ds, distincts_certains_(K)).
distincts_certains_(K, Ds) :-
    ( defini(K, distincts/3) -> findall(A-B, ( K:distincts(A, B, S), certain_fait(K, distincts(A, B, S)) ), Ds0) ; Ds0 = [] ),
    sort(Ds0, Ds).

voisins(Es, X, Ys) :- findall(Y, ( member(X-Y, Es) ; member(Y-X, Es) ), Ys0), sort(Ys0, Ys).
atteints(Es, X, Vus) :- atteints_(Es, [X], [X], Vus0), sort(Vus0, Vus).
atteints_(_, [], Vus, Vus).
atteints_(Es, [X|F], Vus0, Vus) :-
    voisins(Es, X, Ys), findall(Y, ( member(Y, Ys), \+ memberchk(Y, Vus0) ), Ns),
    append(Vus0, Ns, Vus1), append(F, Ns, F1), atteints_(Es, F1, Vus1, Vus).
relies(Es, I, J) :- ( I == J -> true ; atteints(Es, I, V), memberchk(J, V) ).

% la classe d'alias certains d'un individu, nommée par son plus petit membre
classe(K, I, Rep) :- aretes_certaines(K, Ec), atteints(Ec, I, [Rep|_]).
paires_interdites(K, Fs) :- memo(K, paires_interdites, Fs, paires_interdites_(K)).
paires_interdites_(K, Fs) :-
    distincts_certains(K, Ds), findall(CA-CB, ( member(A-B, Ds), classe(K, A, CA), classe(K, B, CB) ), Fs0), sort(Fs0, Fs).
% deux individus certainement distincts : un distincts certain entre leurs classes d'alias certains
certainement_distincts(K, I, J) :-
    classe(K, I, CI), classe(K, J, CJ), paires_interdites(K, Fs), ( memberchk(CI-CJ, Fs) ; memberchk(CJ-CI, Fs) ), !.

% les arêtes réfutées : non certaines, dont les extrémités sont certainement distinctes (§ 2.0)
aretes_refutees(K, Rs) :-
    aretes(K, As), findall(A-B, ( member(A-B, As), \+ certain_fait(K, alias(A, B)), certainement_distincts(K, A, B) ), Rs).

% --- la preuve ------------------------------------------------------------------------------------------------------------
dom(K, L, C, D) :- ( defini(K, designe/3) -> findall(I, K:designe(L, C, I), D0) ; D0 = [] ), sort(D0, D).
cibles(K, L, Ks, D) :- findall(I, ( member(Kq, Ks), dom(K, L, Kq, D1), member(I, D1) ), D0), sort(D0, D).
retenus(K, Es, LT, LQ, C, Ks, Ret) :-
    dom(K, LT, C, Dom), cibles(K, LQ, Ks, Cib),
    findall(I, ( member(I, Dom), once(( member(J, Cib), relies(Es, I, J) )) ), Ret).

% la clé C du nom du texte (dans le lien) et la clé Kq de l'atome par laquelle passe l'appui (celle qui désigne la fin de la chaîne
% citée ; « par la clé » : C). Lecture du prototype : une désignation R1 dont les chaînes finissent sur des clés différentes est
% traitée par sa plus petite clé ; la sortie réelle reprendrait la lecture du vérificateur (un appui passe par une clé Kq).
cle_et_kq(_, _, _, designation_par_cle(C), C, [C]) :- !.
cle_et_kq(K, LQ, Ks, Lien, C, Kqs) :-
    ( Lien = designation(C, _, Chs) -> true ; Lien = designation_chaine(C, Ch), Chs = [Ch] ),
    findall(Kq, ( member(Ch1, Chs), last(Ch1, J), member(Kq, Ks), dom(K, LQ, Kq, D), memberchk(J, D) ), Kqs0),
    sort(Kqs0, Kqs1), ( Kqs1 = [Kq1|_] -> Kqs = [Kq1] ; Kqs = Ks ).

appuis_nom(K, LQ, S, Js, Ap) :-
    findall(a(R, C, Kqs),
            ( member(j(_, nom(X, Ks), appui(_, _, _, Lien)), Js), memberchk(X-R, S), cle_et_kq(K, LQ, Ks, Lien, C, Kqs) ),
            Ap).
groupes(K, Es, LT, LQ, Ap, Gs) :-
    findall(g(R, D1, D2),
            ( nth1(N1, Ap, a(R, C1, K1)), nth1(N2, Ap, a(R, C2, K2)), N1 < N2,
              retenus(K, Es, LT, LQ, C1, K1, D1), D1 \== [], retenus(K, Es, LT, LQ, C2, K2, D2), D2 \== [] ),
            Gs).

% INC-5 (B5) dans le graphe Es
lie_b5(K, Es, I, J) :- relies(Es, I, J), \+ certainement_distincts(K, I, J).
inc5_viol(K, Es, LT, LQ, Ap, Viol) :-
    groupes(K, Es, LT, LQ, Ap, Gs),
    findall(inc5(R, D1, D2), ( member(g(R, D1, D2), Gs), \+ ( member(I, D1), member(J, D2), lie_b5(K, Es, I, J) ) ), Viol).
% INC-6 dans le graphe Es
comp_classe(K, Es, LT, LQ, Ap, R, Comp) :-
    findall(Cl, ( member(a(R, C, Kq), Ap), retenus(K, Es, LT, LQ, C, Kq, D), D \== [],
                  findall(Y, ( member(I, D), atteints(Es, I, Ys), member(Y, Ys) ), Cl0), sort(Cl0, Cl) ), Cls),
    (   Cls = [C1|Rs] -> foldl(inter, Rs, C1, Comp) ; Comp = [] ).
inter(X, A0, A) :- ord_intersection(A0, X, A).
inc6_viol(K, Es, LT, LQ, S, Js, Ap, Viol) :-
    findall(inc6(A, B),
            ( member(j(_, distincts(X, Y), contrainte(_)), Js), memberchk(X-A, S), memberchk(Y-B, S), A \== B,
              comp_classe(K, Es, LT, LQ, Ap, A, Ca), Ca \== [], comp_classe(K, Es, LT, LQ, Ap, B, Cb), Cb \== [],
              append(Ca, Cb, Is), Is = [I0|_], forall(member(Z, Is), relies(Es, I0, Z)) ),
            Viol0), sort(Viol0, Viol).

% --- C_X : la lecture exacte, pour un couple (I, J) : un chemin du graphe des classes dont la promotion respecte INV-K5, c'est-à-dire
% un chemin de cl(I) à cl(J) qui ne passe jamais par les deux classes d'un couple certainement distinct. Il existe ssi, pour un choix
% d'une classe exclue dans chaque couple interdit de la composante (jamais cl(I) ni cl(J)), cl(I) et cl(J) restent reliées.
graphe_classes(K, Es, Eq) :- findall(CA-CB, ( member(A-B, Es), classe(K, A, CA), classe(K, B, CB), CA \== CB ), Eq0), sort(Eq0, Eq).
lie_exact(K, Es, I, J, R) :-
    classe(K, I, CI), classe(K, J, CJ),
    (   certainement_distincts(K, I, J) -> R = non
    ;   CI == CJ -> R = oui
    ;   graphe_classes(K, Es, Eq), atteints(Eq, CI, Comp),
        (   \+ memberchk(CJ, Comp) -> R = non
        ;   paires_interdites(K, Fs0), findall(A-B, ( member(A-B, Fs0), memberchk(A, Comp), memberchk(B, Comp) ), Fs),
            length(Fs, Nk), k_max(Km),
            (   Nk > Km -> R = indetermine
            ;   choix_exclus(Fs, CI, CJ, Ex), exclude_aretes(Eq, Ex, Eq1), relies(Eq1, CI, CJ) -> R = oui
            ;   R = non )
        )
    ).
choix_exclus([], _, _, []).
choix_exclus([A-B|Fs], CI, CJ, Ex) :-
    choix_exclus(Fs, CI, CJ, Ex0),
    member(X, [A, B]), X \== CI, X \== CJ,
    ord_add_element(Ex0, X, Ex).
exclude_aretes(Eq, Ex, Eq1) :- findall(A-B, ( member(A-B, Eq), \+ memberchk(A, Ex), \+ memberchk(B, Ex) ), Eq1).

inc5_exact(K, Es, LT, LQ, Ap, Tx, Indet) :-
    groupes(K, Es, LT, LQ, Ap, Gs),
    findall(inc5x(R, D1, D2),
            ( member(g(R, D1, D2), Gs), once(( member(I, D1), member(J, D2), lie_b5(K, Es, I, J) )),
              \+ ( member(I2, D1), member(J2, D2), lie_exact(K, Es, I2, J2, Rx), Rx \== non ) ),
            Tx),
    (   member(g(_, E1, E2), Gs), member(I3, E1), member(J3, E2), lie_exact(K, Es, I3, J3, indetermine) -> Indet = oui ; Indet = non ).

% --- C_C : la composante d'un couple lié contient deux classes certainement distinctes
contamine(K, Es, I) :- atteints(Es, I, C), paires_interdites(K, Fs), member(A-B, Fs), memberchk(A, C), memberchk(B, C), !.
inc5_contamine(K, Es, LT, LQ, Ap, Tc) :-
    groupes(K, Es, LT, LQ, Ap, Gs),
    findall(inc5c(R, D1, D2),
            ( member(g(R, D1, D2), Gs),
              findall(I, ( member(I, D1), member(J, D2), lie_b5(K, Es, I, J) ), Ls), Ls \== [],
              forall(member(I, Ls), contamine(K, Es, I)) ),
            Tc).

critere_b5(K, Preuve, Verdict) :- critere_b5_ext(K, Preuve, Verdict, _).

critere_b5_ext(K, preuve(_, En, _, S, Js, _), d(E, X, C, Temoins), details(V5-V6, V6m)) :-
    memberchk(langues(LT, LQ), En),
    aretes(K, Es), aretes_refutees(K, Rs), subtract(Es, Rs, Em),
    appuis_nom(K, LQ, S, Js, Ap),
    inc5_viol(K, Es, LT, LQ, Ap, V5), inc6_viol(K, Es, LT, LQ, S, Js, Ap, V6),
    inc5_viol(K, Em, LT, LQ, Ap, V5m), inc6_viol(K, Em, LT, LQ, S, Js, Ap, V6m),
    (   V5 == [], V6 == [], ( V5m \== [] ; V6m \== [] ) -> E = depend ; E = independant ),
    inc5_exact(K, Es, LT, LQ, Ap, Tx, Indet),
    (   Tx \== [] -> X = depend ; Indet == oui -> X = indetermine ; X = independant ),
    inc5_contamine(K, Es, LT, LQ, Ap, Tc),
    ( Tc \== [] -> C = contamine ; C = sain ),
    append([V5m, V6m, Tx, Tc], T0), sort(T0, Temoins).

%!  composante_contaminee(+K, +Preuve, -Contaminee)    Contaminee = vrai | faux  (QB5-2, option (b) de l'escalade E-1 : diagnostic seulement)
%   vrai si une composante d'alias QUELCONQUES (K complet : toutes les arêtes de K, réfutées comprises) employée pour la preuve contient deux
%   identifiants certainement distincts (critere_b5:certainement_distincts/3 : un distincts certain entre leurs classes d'alias certains, c'est-à-dire
%   contamine/3). Les composantes employées : celles des candidats retenus (individus de Dom(LT, C) reliés à Cibles(LQ, Kq)) de chaque appui de nom
%   de la preuve, que lisent INC-5 (groupes d'appuis) et INC-6 (composantes de classes distinguées) : pour voir aussi les preuves dont la requête n'a
%   aucune contrainte distincts (INC-6 n'y est pas évaluée), on regarde les composantes de TOUS les appuis de nom. Sur-approximation : une composante
%   contaminée ne fait pas toujours une preuve fausse. Elle ne rend pas ce que C_E, C_X ou C_C rendent ; elle ne retire rien.
composante_contaminee(K, preuve(_, En, _, S, Js, _), Contaminee) :-
    memberchk(langues(LT, LQ), En),
    aretes(K, Es),
    appuis_nom(K, LQ, S, Js, Ap),
    (   member(a(_, C, Kqs), Ap), retenus(K, Es, LT, LQ, C, Kqs, D), member(I, D), contamine(K, Es, I)
    ->  Contaminee = vrai
    ;   Contaminee = faux
    ).
