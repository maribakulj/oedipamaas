/*  Le sens d'un mot de libellé fixé par l'arbre (docs/SENS_LIBELLE_PAR_L_ARBRE.md, § 2). Module pur : il ne lit ni la
    base, ni K, ni l'arbre. L'appelant lui donne les inventaires du point et de son contexte, lecture par lecture, et le
    voisinage N. Il ne se branche ni sur le noyau ni sur la commande, et il ne change aucun code. Aucun score, aucun seuil,
    aucune liste : la décision ne dépend que de l'existence de relations de N.

    fixer(+Voisinage, +Cat, +Lectures, +Contexte, -Resultat)
      Voisinage  v(Soutenus, Voisin, Haut) : call(Soutenus, Ss, Ts, S1) les s de Ss soutenus par un t de Ts ;
                 call(Voisin, S, T) : t ∈ N(s) ; call(Haut, T) : t ∈ H
      Cat        n | v | a : la catégorie de l'atome ; les synsets d'une autre catégorie ne comptent pas (F4)
      Lectures   les lectures admissibles du point (§ 4.8), non vides : chacune une liste de synsets (l'inventaire du point
                 dans cette lecture) ou absente (lecture où le point n'existe pas, absorbé dans un composé)
      Contexte   [c(Sorte, Source, Lectures)] : les points nominaux de Ctx(p), p et les points identifiés à lui exclus
                 (c'est à l'appelant), donnés dans l'ordre de priorité du témoin déterminant ; Sorte : entete,
                 ascendant(M) ou soeur(M) ; les lectures d'un point du contexte sont indépendantes de celles des autres
      Resultat   fixe(S, Temoins, Determinant) : H_b(p) ≡ i(p) ∈ {S, ⊥} ; Temoins = tous les supports de S,
                 [temoin(Sorte, Source, T)] ; Determinant = c(Sorte, Source) du premier point du contexte qui soutient S
                 par un t hors de H dans chaque lecture
               | echec(Conditions, Raison) : Conditions = [f4] | [f1] | une liste non vide de f2, f3

    Ordre des conditions : F4 (aucun sens de la catégorie), puis F1, puis F2 et F3 ensemble, qui ne se disent que du seul
    sens s* que F1 désigne. F1 vaut dans chaque lecture : A_r(p) = {s*}. Comme les lectures du point et de chaque point du
    contexte sont indépendantes :
      - aucun autre sens n'est soutenu dans une lecture : aucun autre sens de l'union des inventaires du point n'a de
        support dans l'union des inventaires du contexte ;
      - s* est dans chaque lecture du point ;
      - s* a un support dans chaque lecture jointe du contexte : un point du contexte le soutient dans chacune des siennes.
    F3 demande de même un support hors de H dans chaque lecture. Une lecture vide ([]) ne soutient rien.

    Aucune lecture n'est écartée et ⊥ n'est jamais retiré : H_b est {s*, ⊥} (F5, § 2.3).

    hypothese_de_branche(+S, -Domaine)   Domaine = [S, bot] : ce que H_b laisse au point  */
:- module(typage_sens_arbre, [ fixer/5, hypothese_de_branche/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(library(yall)).

:- meta_predicate fixer(:, +, +, +, -).

hypothese_de_branche(S, [S, bot]) :- must_be(positive_integer, S).

fixer(M:v(Soutenus0, Voisin0, Haut0), Cat, Lectures0, Contexte, Resultat) :-
    must_be(oneof([n, v, a]), Cat), must_be(list, Lectures0), must_be(list, Contexte),
    ( Lectures0 \== [] -> true ; domain_error(lectures_non_vides, Lectures0) ),
    V = v(M:Soutenus0, M:Voisin0, M:Haut0),
    code_categorie(Cat, Code),
    maplist(restreindre(Code), Lectures0, Lectures),
    union_des_lectures(Lectures, Vp),
    (   Vp == []
    ->  (   member(L, Lectures0), L \== absente, L \== []
        ->  Resultat = echec([f4], aucun_sens_de_la_categorie)
        ;   Resultat = echec([f1], sans_inventaire) )
    ;   memberchk(absente, Lectures) -> Resultat = echec([f1], point_absorbe_par_un_compose)
    ;   maplist(contexte_restreint(Code), Contexte, Ctx),
        f1(V, Vp, Lectures, Ctx, F1),
        (   F1 = echec(Raison) -> Resultat = echec([f1], Raison)
        ;   F1 = seul(S), conditions_suivantes(V, S, Vp, Ctx, Resultat) )
    ), !.

code_categorie(n, 1).
code_categorie(v, 2).
code_categorie(a, 3).

restreindre(_, absente, absente) :- !.
restreindre(Code, L, R) :-
    must_be(list(positive_integer), L),
    include({Code}/[S]>>( S // 100000000 =:= Code ), L, R0), sort(R0, R).

contexte_restreint(Code, c(Sorte, Source, Ls0), c(Sorte, Source, Ls)) :-
    ( sorte_connue(Sorte) -> true ; domain_error(sorte_de_temoin, Sorte) ),
    ( Ls0 \== [] -> true ; domain_error(lectures_non_vides, Source) ),
    maplist(restreindre(Code), Ls0, Ls).

sorte_connue(entete).
sorte_connue(ascendant(_)).
sorte_connue(soeur(_)).

union_des_lectures(Lectures, U) :-
    exclude(==(absente), Lectures, Ls), append(Ls, U0), sort(U0, U).

union_du_contexte(Ctx, U) :-
    findall(T, ( member(c(_, _, Ls), Ctx), member(L, Ls), L \== absente, member(T, L) ), T0), sort(T0, U).

% A_r(p) = {s*} dans chaque lecture r
f1(v(Soutenus, Voisin, _), Vp, Lectures, Ctx, R) :-
    union_du_contexte(Ctx, U),
    call(Soutenus, Vp, U, Sup),
    (   Sup == [] -> R = echec(aucun_soutien)
    ;   Sup = [S] ->
        (   member(L, Lectures), \+ ord_memberchk(S, L) -> R = echec(sens_absent_d_une_lecture)
        ;   member(C, Ctx), soutient_partout(Voisin, S, C) -> R = seul(S)
        ;   R = echec(soutien_dans_une_lecture_seulement) )
    ;   R = echec(plusieurs_sens(Sup)) ).

conditions_suivantes(v(_, Voisin, Haut), S, Vp, Ctx, Resultat) :-
    ( member(Autre, Vp), Autre \== S, call(Voisin, S, Autre) -> F2 = [f2] ; F2 = [] ),
    (   member(C, Ctx), soutient_hors_haut(Voisin, Haut, S, C) -> F3 = [] ; F3 = [f3] ),
    append(F2, F3, Conds),
    (   Conds == []
    ->  once(( member(c(So, Src, Ls), Ctx), soutient_hors_haut(Voisin, Haut, S, c(So, Src, Ls)) )),
        temoins(Voisin, S, Ctx, Temoins),
        Resultat = fixe(S, Temoins, c(So, Src))
    ;   findall(Autre, ( member(Autre, Vp), Autre \== S, call(Voisin, S, Autre) ), Voisins),
        Resultat = echec(Conds, voisins_du_sens(S, Voisins)) ).

% le point du contexte soutient s dans chacune de ses lectures
soutient_partout(Voisin, S, c(_, _, Ls)) :-
    forall(member(L, Ls), ( L \== absente, member(T, L), call(Voisin, S, T) )).
soutient_hors_haut(Voisin, Haut, S, c(_, _, Ls)) :-
    forall(member(L, Ls), ( L \== absente, member(T, L), call(Voisin, S, T), \+ call(Haut, T) )).

temoins(Voisin, S, Ctx, Temoins) :-
    findall(temoin(So, Src, T),
            ( member(c(So, Src, Ls), Ctx), union_des_lectures(Ls, U), member(T, U), call(Voisin, S, T) ),
            T0),
    sort(T0, Temoins).
