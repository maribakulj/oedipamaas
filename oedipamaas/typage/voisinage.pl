/*  Le voisinage N entre deux synsets d'une même catégorie (docs/ETAPE2_SENS_LIBELLES.md, § 4.9.2), repris tel quel par
    docs/SENS_LIBELLE_PAR_L_ARBRE.md. Module générique : il lit un WordNet donné par un module, qui fournit hyp/2, ins/2,
    mm/2, mp/2, ms/2, sim/2 et lexfile/2.

    Notations du § 4.9.2 : x ⊏ y (y hyperonyme direct de x, ou classe dont x est une instance) ; ⊑ sa clôture réflexive et
    transitive ; Mˢ la méronymie dans les deux sens ; H les sommets exclus (le fichier noun.Tops et les racines nominales
    ou verbales, sans hyperonyme) ; Λ_1(x) : x, ses parents et ses enfants directs.
    t ∈ N(s) si ∃z : z ⊑ s et z ⊑ t (N1) ; ou ∃x ∈ Λ_1(s), y ∈ Λ_1(t) : Lat(x, y), avec x, y ∉ H et soit Mˢ(x, y), soit
    ∃a ∉ H : x ⊏ a et y ⊏ a (sœurs). Pour les adjectifs, sans hyperonymie : sim(x, y), sim(y, x), ou ∃h : sim(h, x) et
    sim(h, y). N est réflexive et symétrique, non transitive.

    Le calcul. Chaque synset a des clés de question Q(s) et des clés de réponse K(t) telles que t ∈ N(s) si et seulement si
    Q(s) et K(t) se rencontrent. Le test d'un sens contre un ensemble de sens est ainsi le même, à l'union près des K : il
    n'y a pas deux définitions à tenir alignées. Les constantes sont k = 1 et H comme ci-dessus : ce sont les paramètres
    voisinage(k(1), hauts(noun_tops, racines)) de la version.

    indexer(+Monde)                 (re)construit les index sur le module Monde ; à appeler avant tout autre prédicat
    voisin(+S, +T)                  t ∈ N(s) ; faux entre deux catégories
    sommet(+S)                      s ∈ H
    soutenus(+Ss, +Ts, -Soutenus)   les s de Ss qui ont au moins un t de Ts dans N(s), dans l'ordre de Ss
    parametres(-P)                  les paramètres de la version  */
:- module(typage_voisinage, [ indexer/1, voisin/2, sommet/1, soutenus/3, parametres/1 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(yall)).

:- dynamic monde/1, mib_de/2, memo_anc/2, memo_q/2, memo_k/2.

parametres(voisinage(k(1), hauts(noun_tops, racines))).

indexer(Monde) :-
    must_be(atom, Monde),
    retractall(monde(_)), retractall(mib_de(_, _)), retractall(memo_anc(_, _)), retractall(memo_q(_, _)),
    retractall(memo_k(_, _)),
    assertz(monde(Monde)),
    % les nœuds à héritage multiple : X -> l'ensemble des ancêtres sous lesquels ils sont
    findall(X-P, ( Monde:hyp(X, P) ; Monde:ins(X, P) ), L0), sort(L0, L),
    group_pairs_by_key(L, G),
    findall(M, member(M-[_, _|_], G), Multiples),
    findall(A-M, ( member(M, Multiples), anc(M, As), member(A, As) ), P0), sort(P0, P1),
    group_pairs_by_key(P1, G1),
    forall(member(A-Ms, G1), assertz(mib_de(A, Ms))).

le_monde(M) :- ( monde(M) -> true ; throw(error(existence_error(index, voisinage), context(typage_voisinage:indexer/1, _))) ).

categorie(S, C) :- must_be(positive_integer, S), C is S // 100000000.

parents(X, Ps) :-
    le_monde(M),
    findall(P, ( M:hyp(X, P) ; M:ins(X, P) ), L), sort(L, Ps).
enfants(X, Cs) :-
    le_monde(M),
    findall(C, ( M:hyp(C, X) ; M:ins(C, X) ), L), sort(L, Cs).

% ancêtres réflexifs et transitifs
anc(X, A) :-
    (   memo_anc(X, A0) -> A = A0
    ;   cloture([X], [X], A), assertz(memo_anc(X, A)) ).
cloture([], Vus, Vus).
cloture([X|Xs], Vus, A) :-
    parents(X, Ps), ord_subtract(Ps, Vus, Neufs), ord_union(Vus, Neufs, Vus1), append(Xs, Neufs, F),
    cloture(F, Vus1, A).

% H : noun.Tops, et les noms et les verbes sans hyperonyme
sommet(S) :-
    le_monde(M), categorie(S, C),
    (   M:lexfile(S, 'noun.Tops') -> true
    ;   memberchk(C, [1, 2]), \+ M:hyp(S, _), \+ M:ins(S, _)
    ).

% Λ_1(x), sans les sommets (Lat exige x ∉ H) ; pour les adjectifs, x seul
lambda_hors_h(X, L) :-
    categorie(X, C),
    (   C =:= 3 -> L0 = [X]
    ;   parents(X, Ps), enfants(X, Cs), ord_union([[X], Ps, Cs], L0) ),
    exclude(sommet, L0, L).

meronymes(X, Ys) :-
    le_monde(M),
    findall(Y, ( M:mm(X, Y) ; M:mm(Y, X) ; M:mp(X, Y) ; M:mp(Y, X) ; M:ms(X, Y) ; M:ms(Y, X) ), L), sort(L, Ys).

% les adjectifs h avec sim(h, x), et les voisins directs de sim
sim_tetes(X, Hs) :- le_monde(M), findall(H, M:sim(H, X), L), sort(L, Hs).
sim_directs(X, Ys) :- le_monde(M), findall(Y, ( M:sim(X, Y) ; M:sim(Y, X) ), L), sort(L, Ys).

% les clés de question de s
q(S, Q) :-
    (   memo_q(S, Q0) -> Q = Q0
    ;   calculer_q(S, Q), assertz(memo_q(S, Q)) ).
calculer_q(S, Q) :-
    categorie(S, C),
    (   C =:= 3
    ->  sim_directs(S, Ds), sim_tetes(S, Hs),
        findall(eq(X), ( X = S ; member(X, Ds) ), Q1), findall(simh(H), member(H, Hs), Q2),
        append(Q1, Q2, Q0)
    ;   anc(S, A), ( mib_de(S, Ms) -> true ; Ms = [] ),
        lambda_hors_h(S, L),
        maplist(parents, L, Pss), append(Pss, Ps0), sort(Ps0, Ps1), exclude(sommet, Ps1, Ps),
        maplist(meronymes, L, Yss), append(Yss, Ys0), sort(Ys0, Ys1), exclude(sommet, Ys1, Ys),
        findall(eq(X), member(X, A), Q1), findall(mib(X), member(X, Ms), Q2),
        findall(par(X), member(X, Ps), Q3), findall(lh(X), member(X, Ys), Q4),
        append([[anc(S)], Q1, Q2, Q3, Q4], Q0)
    ),
    sort(Q0, Q).

% les clés de réponse de t
k(T, K) :-
    (   memo_k(T, K0) -> K = K0
    ;   calculer_k(T, K), assertz(memo_k(T, K)) ).
calculer_k(T, K) :-
    categorie(T, C),
    (   C =:= 3
    ->  sim_tetes(T, Hs), findall(simh(H), member(H, Hs), K1), K0 = [eq(T)|K1]
    ;   anc(T, A), ( mib_de(T, Ms) -> true ; Ms = [] ),
        lambda_hors_h(T, L),
        maplist(parents, L, Pss), append(Pss, Ps0), sort(Ps0, Ps1), exclude(sommet, Ps1, Ps),
        findall(anc(X), member(X, A), K1), findall(mib(X), member(X, Ms), K2),
        findall(par(X), member(X, Ps), K3), findall(lh(X), member(X, L), K4),
        append([[eq(T)], K1, K2, K3, K4], K0)
    ),
    sort(K0, K).

voisin(S, T) :-
    categorie(S, C), categorie(T, C),
    q(S, Q), k(T, K),
    ord_intersect(Q, K), !.

soutenus(Ss, Ts, Soutenus) :-
    (   Ss == [] -> Soutenus = []
    ;   cles_de_reponse(Ts, Ks),
        include({Ks}/[S]>>( q(S, Q), ord_intersect(Q, Ks) ), Ss, Soutenus)
    ).

% l'union des clés de réponse : mêmes clés que la suite des k(T, _), par construction ; les catégories ne se mélangent pas
% (les clés portent des synsets, et un synset n'a qu'une catégorie)
cles_de_reponse(Ts, Ks) :-
    maplist(k, Ts, Kss), append(Kss, Ks0), sort(Ks0, Ks).
