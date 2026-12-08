:- encoding(utf8).
/*  Les générateurs aléatoires de NOYAU 0.4 (docs/NOYAU_0_4.md, § 8, « générateurs étendus : deux langues, homographes,
    fondements et exhaustivités tirés »). La graine est fixée et déclarée :
      OEDIPAMAAS_GRAINE_NOYAU04   (entier ; défaut 20261206)     le nombre de cas : OEDIPAMAAS_CAS_NOYAU04 (défaut 120)
    Un K tiré est une liste de faits au format de cas_0_4.pl (att/prop/cont/post), compilée par t_harnais:construire_k.
    Invariants respectés par construction : INV-K1 (un fondement par fait), INV-K2, INV-K3 (aucun atome n'est à la fois
    nœud et mot qui a des sens : les mots sont a1.., b1.., chair, coin, pain, zzz ; les nœuds c1 à c8), INV-X1 (un
    exhaustif attesté n'a que des membres attestés).  */
:- module(t_gen, [ graine/1, nombre_cas/1, k_faits_aleatoires/1, texte_aleatoire/3, requete_aleatoire/5,
                   langues_aleatoires/2, mots_de/2, certains/2 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).

graine(S) :- ( getenv('OEDIPAMAAS_GRAINE_NOYAU04', A), atom_number(A, S0), integer(S0) -> S = S0 ; S = 20261206 ).
nombre_cas(N) :- ( getenv('OEDIPAMAAS_CAS_NOYAU04', A), atom_number(A, N0), integer(N0), N0 > 0 -> N = N0 ; N = 120 ).

mots_de(en, [a1, a2, a3, a4, chair, coin, pain]).
mots_de(fr, [b1, b2, b3, chair, coin, pain]).
homographes([chair, coin, pain]).
concepts([c1, c2, c3, c4, c5, c6, c7, c8]).

peut_etre(P) :- random(X), X < P.
un_de(L, X) :- random_member(X, L).

certain_f(att(_)). certain_f(post(_, _)).
certains(Fs, Cs) :- include(certain_f, Fs, Cs).

% un fondement tiré pour un fait : 55 % attesté, 23 % proposé, 12 % contesté, 10 % postulat
fond_alea(F, E) :-
    random(X),
    (   X < 0.55 -> E = att(F) ; X < 0.78 -> E = prop(F) ; X < 0.90 -> E = cont(F) ; E = post(p_alea, F) ).

% les faits d'un K tiré
k_faits_aleatoires(Faits) :-
    concepts(Cs),
    findall(E, ( nth1(I, Cs, A), nth1(J, Cs, B), I < J, peut_etre(0.2), fond_alea(inclus(A, B), E) ), Incl),
    findall(att(sous(A, B)), ( nth1(I, Cs, A), nth1(J, Cs, B), I < J, peut_etre(0.04), \+ pas_inclus(Incl, A, B) ), Sous),
    findall(Fs, ( member(L, [en, fr]), mots_de(L, Ms), member(W, Ms), sens_du_mot(L, W, Fs) ), Fss),
    append(Fss, SensFs),
    append([Incl, Sous, SensFs], Faits).
pas_inclus(Incl, A, B) :- member(E, Incl), ( arg(1, E, inclus(A, B)) ; arg(2, E, inclus(A, B)) ), !.

% les sens d'un mot dans une langue (les homographes en ont toujours, disjoints entre langues), et son exhaustivité
sens_du_mot(L, W, Fs) :-
    concepts(Cs), homographes(Hs),
    (   memberchk(W, Hs)
    ->  ( L == en -> Pool = [c1, c3, c5, c7] ; Pool = [c2, c4, c6, c8] ), random_between(1, 2, N)
    ;   Pool = Cs, un_de([0, 1, 1, 2, 2, 3], N)
    ),
    random_permutation(Pool, P), length(Pre, N), append(Pre, _, P),
    findall(E, ( member(C, Pre), fond_alea(sens(L, n, W, C), E) ), SensEs),
    exhaustivite_tiree(L, W, SensEs, ExEs),
    append(SensEs, ExEs, Fs).
exhaustivite_tiree(_, _, [], []) :- !.
exhaustivite_tiree(L, W, SensEs, ExEs) :-
    F = exhaustif(sens(L, n, W)), random(X),
    (   forall(member(E, SensEs), E = att(_))
    ->  ( X < 0.65 -> ExEs = [att(F)] ; X < 0.80 -> ExEs = [prop(F)] ; X < 0.88 -> ExEs = [post(p_exh, F)] ; ExEs = [] )
    ;   forall(member(E, SensEs), certain_f(E))
    ->  ( X < 0.4 -> ExEs = [post(p_exh, F)] ; X < 0.6 -> ExEs = [prop(F)] ; ExEs = [] )
    ;   ( X < 0.35 -> ExEs = [prop(F)] ; X < 0.45 -> ExEs = [cont(F)] ; ExEs = [] )
    ).

% les langues d'un cas : (LT, LQ), souvent identiques
langues_aleatoires(LT, LQ) :-
    un_de([en, fr], LT), ( peut_etre(0.6) -> LQ = LT ; un_de([en, fr], LQ) ).

% le texte : de 1 à 4 entités (la première affirmée), des mots de LT ou un mot sans sens (zzz), quelques négations
texte_aleatoire(LT, Fs, Es) :-
    mots_de(LT, Ms), random_between(1, 4, N), numlist(1, N, Is),
    findall(E-W, ( member(I, Is), atom_concat(e, I, E), un_de([zzz|Ms], W) ), Es),
    findall(entite(E, W, P), ( member(I, Is), atom_concat(e, I, E), memberchk(E-W, Es), atom_concat(p_, I, P) ), Ents),
    findall(neg(E), ( member(E-_, Es), E \== e1, peut_etre(0.35) ), Negs),
    append(Ents, Negs, Fs).

% la requête : de 1 à 3 atomes type(v(V), T), T un mot de LQ (ou zzz) ou un nœud ; dans 60 % des cas, un type atteignable
% depuis le mot d'une entité du texte (par les faits de K, quel que soit leur fondement), pour que les requêtes aboutissent
requete_aleatoire(LQ, LT, Faits, Es, requete(q, F)) :-
    mots_de(LQ, Ms), concepts(Cs), random_between(1, 3, N), length(As, N),
    maplist(atome_alea(LQ, LT, Faits, Es, Ms, Cs), As),
    (   N =:= 1 -> As = [F]
    ;   peut_etre(0.75) -> F = et(As)
    ;   F = ou(As)
    ).
atome_alea(LQ, LT, Faits, Es, Ms, Cs, type(v(V), T)) :-
    ( peut_etre(0.7) -> V = x ; un_de([y, z], V) ),
    (   peut_etre(0.6), cible_atteignable(LQ, LT, Faits, Es, T0) -> T = T0
    ;   peut_etre(0.7) -> un_de([zzz|Ms], T)
    ;   un_de(Cs, T)
    ).
fait_de(att(F), F). fait_de(prop(F), F). fait_de(cont(F), F). fait_de(post(_, F), F).
cible_atteignable(LQ, LT, Faits, Es, T) :-
    random_member(_-W, Es),
    findall(C, ( member(E, Faits), fait_de(E, sens(LT, n, W, C)) ), Cs0), Cs0 \== [],
    random_member(C0, Cs0), monte(Faits, [C0], Haut), random_member(A, Haut),
    (   peut_etre(0.5) -> T = A
    ;   findall(W2, ( member(E, Faits), fait_de(E, sens(LQ, n, W2, A)) ), Ws), Ws \== [] -> random_member(T, Ws)
    ;   T = A
    ).
monte(Faits, Acc, Haut) :-
    findall(B, ( member(A, Acc), member(E, Faits), fait_de(E, inclus(A, B)), \+ memberchk(B, Acc) ), Bs0), sort(Bs0, Bs),
    (   Bs == [] -> Haut = Acc ; append(Acc, Bs, Acc1), monte(Faits, Acc1, Haut) ).
