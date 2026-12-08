:- encoding(utf8).
/*  Les cas de la propriété (i) de NOYAU 0.4 (§ 8 : « avec un K tout certain, exhaustif et sans langue, la vue 0.4 égale la
    vue 0.3 hors INC-3 ») : un K « historique » au format 0.3 (sens/3, sous/2, inclus/2 : des synsets entiers, leur
    lexicalisation en pas `sous`), un texte, une requête. Les vues 0.3 sont calculées par le moteur 0.3, dans un arbre 0.3,
    par t_generer_vues_03.pl ; elles sont rangées dans t_vues_03.pl (données). Ce fichier ne dépend d'aucun moteur.  */
:- module(t_gen03, [ cas03_aleatoire/2, k03_module/3, graphe_03/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

peut_etre(P) :- random(X), X < P.
un_de(L, X) :- random_member(X, L).

mots([w1, w2, w3, w4, w5]).
synsets([101, 102, 103, 104, 105, 106, 107, 108]).

% cas03_aleatoire(-Faits03, -c(TexteFaits, Requete)) ; Faits03 = [s(W, N)..., h(A, B)...]
cas03_aleatoire(Faits03, c(Fs, Q)) :-
    mots(Ms), synsets(Ss),
    findall(s(W, N), ( member(W, Ms), random_between(0, 3, K), random_permutation(Ss, P), length(Pre, K), append(Pre, _, P), member(N, Pre) ), Sens),
    findall(h(A, B), ( nth1(I, Ss, A), nth1(J, Ss, B), I < J, peut_etre(0.22) ), Hyp),
    append(Sens, Hyp, Faits03),
    random_between(1, 4, NE), numlist(1, NE, Is),
    findall(E-W, ( member(I, Is), atom_concat(e, I, E), un_de([zz|Ms], W) ), Es),
    findall(entite(E, W, P), ( nth1(I, Is, _), nth1(I, Es, E-W), atom_concat(p_, I, P) ), Ents),
    findall(neg(E), ( member(E-_, Es), E \== e1, peut_etre(0.35) ), Negs),
    append(Ents, Negs, Fs),
    random_between(1, 3, NA), length(As, NA), maplist(atome03(Ms, Ss, Faits03, Es), As),
    (   NA =:= 1 -> As = [F] ; peut_etre(0.75) -> F = et(As) ; F = ou(As) ),
    Q = requete(q, F).
atome03(Ms, Ss, Faits03, Es, type(v(V), T)) :-
    ( peut_etre(0.7) -> V = x ; un_de([y, z], V) ),
    (   peut_etre(0.65), cible03(Faits03, Es, T0) -> T = T0
    ;   peut_etre(0.7) -> un_de([zz|Ms], T)
    ;   un_de(Ss, T)
    ).
% un type atteignable depuis le mot d'une entité : un synset de ses ancêtres, ou un mot qui l'a pour sens
cible03(Faits03, Es, T) :-
    random_member(_-W, Es), findall(N, member(s(W, N), Faits03), Ns), Ns \== [],
    random_member(N0, Ns), monte03(Faits03, [N0], Haut), random_member(A, Haut),
    (   peut_etre(0.5) -> T = A
    ;   findall(W2, member(s(W2, A), Faits03), Ws), Ws \== [] -> random_member(T, Ws)
    ;   T = A
    ).
monte03(Faits03, Acc, Haut) :-
    findall(B, ( member(A, Acc), member(h(A, B), Faits03), \+ memberchk(B, Acc) ), Bs0), sort(Bs0, Bs),
    (   Bs == [] -> Haut = Acc ; append(Acc, Bs, Acc1), monte03(Faits03, Acc1, Haut) ).

% le module de K au format 0.3 (docs/NOYAU.md, § 2)
k03_module(M, Nom, Faits) :-
    forall(member(N/A, [sens/3, sous/2, inclus/2, cle_de_nom/2, alias/2, distincts_documentes/3, version/1]), dynamic(M:N/A)),
    assertz(M:version(Nom)),
    assertz(M:(sens(_, W, W) :- atom(W))),
    assertz(M:(cle_de_nom(X, C) :- upcase_atom(X, C))),
    forall(member(s(W, N), Faits), ( assertz(M:sens(n, W, N)), assertz(M:sous(N, W)) )),     % le pas de lexicalisation : sous, pas inclus
    forall(member(h(A, B), Faits), ( assertz(M:sous(A, B)), assertz(M:inclus(A, B)) )).

% le graphe d'un texte, en anglais (comme t_harnais:graphe_de/3)
graphe_03(Fs0, G) :-
    exclude(marqueur, Fs0, Fs1), include(marqueur, Fs0, Ms),
    findall(A, member(entite(A, _, _), Fs1), As),
    findall(Q, ( member(A, As), qualif(A, Ms, Q) ), Qs),
    findall(passage(P, 0, 1), ( member(entite(_, _, P), Fs1) ), Ps0), sort(Ps0, Ps),
    append([[texte("x"), doc(en, inconnu)], Fs1, Qs, Ps], G).
marqueur(neg(_)).
qualif(A, Ms, polarite(A, Po)) :- ( memberchk(neg(A), Ms) -> Po = neg ; Po = pos ).
qualif(A, _, modalite(A, affirme)).
qualif(A, _, portee(A, represente)).
qualif(A, _, enonciateur(A, auteur)).
