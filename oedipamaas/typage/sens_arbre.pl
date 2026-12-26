/*  Le sens d'un mot de libellé fixé par l'arbre (docs/SENS_LIBELLE_PAR_L_ARBRE.md, § 2). Module pur : il ne lit ni la
    base, ni K, ni l'arbre. L'appelant lui donne les inventaires du point et de son contexte, lecture par lecture, et le
    voisinage N. Il ne se branche ni sur le noyau ni sur la commande, et il ne change aucun code. Aucun score, aucun seuil,
    aucune liste : la décision ne dépend que de l'existence de relations de N.

    Les sens (amendement L1_2612, D1) : V_K est celui du K que l'appelant emploie, et il n'est jamais réduit à ce que N sait
    relier. Un sens est l'un des trois :
      S                    un entier, synset de l'édition Prolog de WordNet ; son image pour N est S ;
      ouvert_wn(S, Noeud)  un sens ouvert de K qui est le synset S de WordNet ; son image est S ;
      hors_wn(Cat, Noeud)  un nœud de K qui n'est aucun synset (concept AAT, entrée DBnary sans concept) ; il n'a pas d'image,
                           sauf par une correspondance déclarée.
    Un sens du point qui n'a pas d'image n'est pas écarté : il compte comme non départagé, et le point n'est pas fixé. Au
    contexte, un sens sans image ne soutient rien (aucune relation de N).

    fixer(+Voisinage, +Cat, +Lectures, +Contexte, -Resultat)
    fixer(+Voisinage, +Cat, +Lectures, +Contexte, +Options, -Resultat)
      Options    [correspondances(L)] : L = [correspondance(Noeud, Synset, provenance(P))], au plus une par nœud, employées
                 seulement si elles sont déclarées ici ; fixer/5 n'en déclare aucune
      Voisinage  v(Soutenus, Voisin, Haut) : call(Soutenus, Ss, Ts, S1) les s de Ss soutenus par un t de Ts ;
                 call(Voisin, S, T) : t ∈ N(s) ; call(Haut, T) : t ∈ H
      Cat        n | v | a : la catégorie de l'atome ; les synsets d'une autre catégorie ne comptent pas (F4)
      Lectures   les lectures admissibles du point (§ 4.8), non vides : chacune une liste de synsets (l'inventaire du point
                 dans cette lecture) ou absente (lecture où le point n'existe pas, absorbé dans un composé)
      Contexte   [c(Sorte, Source, Lectures)] : les points nominaux de Ctx(p), p et les points identifiés à lui exclus
                 (c'est à l'appelant), donnés dans l'ordre de priorité du témoin déterminant ; Sorte : entete,
                 ascendant(M) ou soeur(M) ; les lectures d'un point du contexte sont indépendantes de celles des autres
      Resultat   fixe(S, Temoins, Determinant) : H_b(p) ≡ i(p) ∈ {S, ⊥} ; S et T sont des sens sous leur forme d'entrée ;
                 Temoins = tous les supports de S,
                 [temoin(Sorte, Source, T)] ; Determinant = c(Sorte, Source) du premier point du contexte qui soutient S
                 par un t hors de H dans chaque lecture
               | echec(Conditions, Raison) : Conditions = [f4] | [f1] | une liste non vide de f2, f3

    Ordre des conditions : F4 (aucun sens de la catégorie), puis le point absorbé par un composé, puis les sens sans image
    (echec([f1], sens_non_reliable(Sens))), puis F1, puis F2 et F3 ensemble, qui ne se disent que du seul sens s* que F1
    désigne. F1 vaut dans chaque lecture : A_r(p) = {s*}. Comme les lectures du point et de chaque point du
    contexte sont indépendantes :
      - aucun autre sens n'est soutenu dans une lecture : aucun autre sens de l'union des inventaires du point n'a de
        support dans l'union des inventaires du contexte ;
      - s* est dans chaque lecture du point ;
      - s* a un support dans chaque lecture jointe du contexte : un point du contexte le soutient dans chacune des siennes.
    F3 demande de même un support hors de H dans chaque lecture. Une lecture vide ([]) ne soutient rien.

    Aucune lecture n'est écartée et ⊥ n'est jamais retiré : H_b est {s*, ⊥} (F5, § 2.3).

    hypothese_de_branche(+S, -Domaine)   Domaine = [S, bot] : ce que H_b laisse au point (S : un sens ou son nœud de K)  */
:- module(typage_sens_arbre, [ fixer/5, fixer/6, hypothese_de_branche/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(ordsets)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(yall)).
:- use_module(library(pairs)).

:- meta_predicate fixer(:, +, +, +, -), fixer(:, +, +, +, +, -).

hypothese_de_branche(S, [S, bot]) :- must_be(ground, S), ( S == bot -> domain_error(sens, S) ; true ).

fixer(Voisinage, Cat, Lectures, Contexte, Resultat) :- fixer(Voisinage, Cat, Lectures, Contexte, [], Resultat).

fixer(M:v(Soutenus0, Voisin0, Haut0), Cat, Lectures0, Contexte, Options, Resultat) :-
    must_be(oneof([n, v, a]), Cat), must_be(list, Lectures0), must_be(list, Contexte), must_be(list, Options),
    ( Lectures0 \== [] -> true ; domain_error(lectures_non_vides, Lectures0) ),
    V = v(M:Soutenus0, M:Voisin0, M:Haut0),
    correspondances_declarees(Options, Cs),
    code_categorie(Cat, Code),
    maplist(restreindre(Cat, Code), Lectures0, Lectures),
    union_des_lectures(Lectures, Vp),
    (   Vp == []
    ->  (   member(L, Lectures0), L \== absente, L \== []
        ->  Resultat = echec([f4], aucun_sens_de_la_categorie)
        ;   Resultat = echec([f1], sans_inventaire) )
    ;   memberchk(absente, Lectures) -> Resultat = echec([f1], point_absorbe_par_un_compose)
    ;   exclude({Cs}/[S]>>image(Cs, S, _), Vp, SansImage), SansImage \== []
    ->  Resultat = echec([f1], sens_non_reliable(SansImage))
    ;   maplist(contexte_restreint(Cat, Code, Cs), Contexte, Ctx),
        maplist({Cs}/[S, S-I]>>image(Cs, S, I), Vp, VpI),
        f1(V, VpI, Lectures, Ctx, F1),
        (   F1 = echec(Raison) -> Resultat = echec([f1], Raison)
        ;   F1 = seul(S, I), conditions_suivantes(V, S-I, VpI, Ctx, Resultat) )
    ), !.

code_categorie(n, 1).
code_categorie(v, 2).
code_categorie(a, 3).

controler_sens(S) :-
    (   integer(S) -> must_be(positive_integer, S)
    ;   nonvar(S), S = ouvert_wn(I, N) -> must_be(positive_integer, I), must_be(ground, N)
    ;   nonvar(S), S = hors_wn(C, N) -> must_be(oneof([n, v, a, r]), C), must_be(ground, N)
    ;   type_error(sens, S) ).

de_la_categorie(Cat, Code, S) :-
    (   integer(S) -> S // 100000000 =:= Code
    ;   S = ouvert_wn(I, _) -> I // 100000000 =:= Code
    ;   S = hors_wn(C, _), C == Cat ).

restreindre(_, _, absente, absente) :- !.
restreindre(Cat, Code, L, R) :-
    must_be(list, L), maplist(controler_sens, L),
    include(de_la_categorie(Cat, Code), L, R0), sort(R0, R).

% les correspondances déclarées : [Noeud-Synset], au plus une par nœud, chacune avec sa provenance
correspondances_declarees(Options, Paires) :-
    option(correspondances(L), Options, []), must_be(list, L),
    maplist([C, N-S]>>( ( nonvar(C), C = correspondance(N, S, provenance(P)) -> true
                        ; domain_error(correspondance_avec_provenance, C) ),
                        must_be(ground, N), must_be(positive_integer, S), must_be(ground, P) ),
            L, Paires0),
    sort(Paires0, Paires), pairs_keys(Paires, Ns), sort(Ns, Us),
    ( same_length(Ns, Us) -> true ; domain_error(une_correspondance_par_noeud, L) ).

image(_, S, S) :- integer(S), !.
image(_, ouvert_wn(S, _), S) :- !.
image(Cs, hors_wn(_, N), S) :- memberchk(N-S, Cs).

% au contexte, chaque lecture devient la liste des Sens-Image ; un sens sans image ne soutient rien
contexte_restreint(Cat, Code, Cs, c(Sorte, Source, Ls0), c(Sorte, Source, Ls)) :-
    ( sorte_connue(Sorte) -> true ; domain_error(sorte_de_temoin, Sorte) ),
    ( Ls0 \== [] -> true ; domain_error(lectures_non_vides, Source) ),
    maplist(restreindre(Cat, Code), Ls0, Ls1),
    maplist(avec_images(Cs), Ls1, Ls).

avec_images(_, absente, absente) :- !.
avec_images(Cs, L, Ps) :- findall(S-I, ( member(S, L), image(Cs, S, I) ), Ps).

sorte_connue(entete).
sorte_connue(ascendant(_)).
sorte_connue(soeur(_)).

union_des_lectures(Lectures, U) :-
    exclude(==(absente), Lectures, Ls), append(Ls, U0), sort(U0, U).

union_du_contexte(Ctx, U) :-
    findall(I, ( member(c(_, _, Ls), Ctx), member(L, Ls), L \== absente, member(_-I, L) ), I0), sort(I0, U).

% A_r(p) = {s*} dans chaque lecture r ; VpI : les Sens-Image du point
f1(v(Soutenus, Voisin, _), VpI, Lectures, Ctx, R) :-
    union_du_contexte(Ctx, U),
    pairs_values(VpI, Is0), sort(Is0, Is),
    call(Soutenus, Is, U, SupI0), sort(SupI0, SupI),
    findall(S-I, ( member(S-I, VpI), ord_memberchk(I, SupI) ), Sup),
    (   Sup == [] -> R = echec(aucun_soutien)
    ;   Sup = [S-I] ->
        (   member(L, Lectures), \+ ord_memberchk(S, L) -> R = echec(sens_absent_d_une_lecture)
        ;   member(C, Ctx), soutient_partout(Voisin, I, C) -> R = seul(S, I)
        ;   R = echec(soutien_dans_une_lecture_seulement) )
    ;   pairs_keys(Sup, Ss), R = echec(plusieurs_sens(Ss)) ).

conditions_suivantes(v(_, Voisin, Haut), S-I, VpI, Ctx, Resultat) :-
    findall(Autre, ( member(Autre-J, VpI), Autre \== S, once(call(Voisin, I, J)) ), Voisins),
    ( Voisins == [] -> F2 = [] ; F2 = [f2] ),
    (   member(C, Ctx), soutient_hors_haut(Voisin, Haut, I, C) -> F3 = [] ; F3 = [f3] ),
    append(F2, F3, Conds),
    (   Conds == []
    ->  once(( member(c(So, Src, Ls), Ctx), soutient_hors_haut(Voisin, Haut, I, c(So, Src, Ls)) )),
        temoins(Voisin, I, Ctx, Temoins),
        Resultat = fixe(S, Temoins, c(So, Src))
    ;   Resultat = echec(Conds, voisins_du_sens(S, Voisins)) ).

% le point du contexte soutient s (d'image I) dans chacune de ses lectures
soutient_partout(Voisin, I, c(_, _, Ls)) :-
    forall(member(L, Ls), ( L \== absente, member(_-J, L), call(Voisin, I, J) )).
soutient_hors_haut(Voisin, Haut, I, c(_, _, Ls)) :-
    forall(member(L, Ls), ( L \== absente, member(_-J, L), call(Voisin, I, J), \+ call(Haut, J) )).

temoins(Voisin, I, Ctx, Temoins) :-
    findall(temoin(So, Src, T),
            ( member(c(So, Src, Ls), Ctx), member(L, Ls), L \== absente, member(T-J, L), once(call(Voisin, I, J)) ),
            T0),
    sort(T0, Temoins).
