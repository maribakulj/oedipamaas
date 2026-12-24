/*  Les points, leurs domaines et les contraintes qui en excluent des valeurs (docs/ETAPE2_SENS_LIBELLES.md, § 2, § 4, § 5.4).
    Module générique, hors du noyau : il ne connaît ni l'origine des points ni celle des prémisses ; un adaptateur les lui donne.
    Aucune politique de préférence n'est appelée (INV-Δ6) : tous les ordres sont l'ordre standard des termes.

    Les valeurs d'un domaine sont des concepts de K (des entiers) et bot (⊥ : un concept hors de l'inventaire de K).

    inventaire(+K, +Clotures, +Langue, +Cat, +Mot, -Valeurs, -Inventaire)
        Valeurs = V_K(p) (les sens de K, triés) ; Inventaire = clos(Fondement) | ouvert (D2). Clos si K le déclare
        (K:exhaustif(sens(Langue, Cat, Mot))), ou si Clotures contient cloture(Langue, Cat, Fondement) et que l'inventaire n'est pas
        vide (la clôture supposée d'un inventaire, paramètre de la configuration) ; ouvert sinon.
    domaine_initial(+K, +Clotures, +Langue, +Cat, +Mot, -Domaine, -Inventaire)
        V(p) : Valeurs, avec bot si l'inventaire est ouvert.

    resoudre(+Probleme, -Resultat)
        Probleme = probleme(K, Clotures, Variables, Identifications, Contraintes, Disjoints)
                 | probleme(K, Clotures, Variables, Identifications, Contraintes, Disjoints, Restrictions)
          Variables        [var(P, Langue, Cat, Mot)] : les points (P clos et unique). Mot peut aussi être
                           inventaire(Valeurs, Inventaire, Premisses) : l'inventaire d'une lecture de la ressource (§ 4.8),
                           donné avec ses prémisses (les faits sens/4 et la clôture) ; K n'est alors pas interrogé
          Restrictions     [restriction(P, V, Contrainte, Premisses)] : V, retiré à P hors de ce problème (les autres
                           notations d'une famille, § 4.8), est retiré d'emblée ; les retraits qui en dépendent citent
                           Premisses
                           [ecrits(P, Valeurs)] : les concepts que ⊥ de P désignait hors de son inventaire et que la famille lui
                           laisse : écrits dans les domaines ouverts de sa composante d'identité (retirer ⊥ à un point
                           partagé ne retire pas ces concepts, § 4.8). Une valeur écrite puis retirée figure dans les
                           exclusions, avec ses prémisses
          Identifications  [meme(P1, P2, Premisses)] : P1 et P2 sont le même point (une seule variable) ; Premisses justifient P1
          Contraintes      [identite(P, Q, Premisses), compatible(Y, [X|...], Premisses)]
                           identite : les deux points contribuent le même concept ; (s, bot_Q) admis si s n'est pas dans V_K(Q),
                           (bot_P, t) si t n'est pas dans V_K(P), (bot, bot) admis (§ 4.2)
                           compatible : Y n'est pas disjoint d'au moins un des X (disjonction, § 4.3) ; bot n'est interdit par aucune
          Disjoints        call(Disjoints, S, T, Premisses) : S et T disjoints, déterministe
          Premisses : liste de Premisse-Fondement ; une même Premisse avec deux fondements est une erreur.
        Resultat = resultat(Domaines, Exclusions, Temoins, Contradictions, Premisses, Appuis), tous triés :
          domaine(P, DomaineInitial, Inventaire, Restant, Etat)  Etat = vide | fixe | inchange | ouvert (dans cet ordre de priorité :
                                                                 fixe = un seul concept sans bot ; inchange = aucune exclusion ;
                                                                 ouvert = réduit et encore ouvert, ou sans exclusion impossible)
          exclusion(P, V, Contrainte, Cles)   Contrainte = trad(Q) | cls(X) | cls([X|...]) (disjonction de têtes)
                                              | ac(comp(C), [Contrainte0]) quand le retrait dépend de retraits antérieurs
                                              | ac(comp(C), [sans_temoin]) ; Cles : les prémisses (triées) qui le fondent
          temoin(comp(C), [P-V])              une affectation complète admissible d'une composante ; C : son plus petit point
          contradiction(comp(C), Contraintes, Cles)
          Premisses                           [Premisse-Fondement] citées
          Appuis                              appui(P, V, Contrainte, N) : hors de toute preuve, N contraintes du même genre
                                              retiraient V à elles seules (les N sœurs d'un en-tête partagé, § 4.4)

    Le filtrage est une consistance d'arc généralisée, par tours synchrones (tous les retraits d'un tour se décident sur les
    domaines du début du tour) : le résultat ne dépend pas de l'ordre des entrées. Il ne retire que des valeurs sans support ; un
    domaine restant n'est affirmé qu'avec un témoin (D5), sinon la composante est contradictoire. Dans une composante
    contradictoire, toutes les valeurs encore présentes (bot compris) sont retirées au titre de la contradiction
    (ac(comp(C), [sans_temoin])), qui n'est pas une contrainte de compatibilité (INV-Δ4). */
:- module(typage_contraintes, [ inventaire/7, domaine_initial/7, resoudre/2 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).

:- meta_predicate resoudre(:, -).

% --- les inventaires ------------------------------------------------------------------------------------------------------

inventaire(K, Clotures, L, Cat, W, Vs, Inv) :-
    must_be(atom, L), must_be(oneof([n, v, a]), Cat), must_be(atom, W), must_be(list, Clotures),
    findall(S, K:sens(L, Cat, W, S), Vs0), sort(Vs0, Vs),
    (   Vs \== [] -> must_be(list(integer), Vs) ; true ),
    (   K:exhaustif(sens(L, Cat, W))
    ->  findall(F, K:fondement(exhaustif(sens(L, Cat, W)), F), Fs0), sort(Fs0, Fs),
        ( Fs = [F1|_] -> Inv = clos(F1) ; existence_error(fondement, exhaustif(sens(L, Cat, W))) )
    ;   Vs \== [], memberchk(cloture(L, Cat, F2), Clotures)
    ->  Inv = clos(F2)
    ;   Inv = ouvert
    ).

domaine_initial(K, Clotures, L, Cat, W, D, Inv) :-
    inventaire(K, Clotures, L, Cat, W, Vs, Inv),
    ( Inv == ouvert -> append(Vs, [bot], D) ; D = Vs ).

% --- la résolution --------------------------------------------------------------------------------------------------------

resoudre(M:probleme(K, Clotures, Variables, Ids, Contraintes, Disj), Resultat) :- !,
    resoudre(M:probleme(K, Clotures, Variables, Ids, Contraintes, Disj, []), Resultat).
resoudre(M:probleme(K, Clotures, Variables0, Ids0, Contraintes0, Disj0, Restrictions), Resultat) :-
    must_be(list, Restrictions),
    strip_module(M:Disj0, DM, DG), Disj = DM:DG,
    must_be(list, Variables0), must_be(list, Ids0), must_be(list, Contraintes0),
    sort(Variables0, Variables), sort(Ids0, Ids), sort(Contraintes0, Contraintes),
    points_uniques(Variables, Points),
    forall(( member(C, Contraintes), point_de(C, P) ), ( memberchk(P, Points) -> true ; existence_error(point, P) )),
    forall(( member(meme(P1, P2, _), Ids), member(P, [P1, P2]) ), ( memberchk(P, Points) -> true ; existence_error(point, P) )),
    infos_des_points(Variables, K, Clotures, Infos),
    partition([T]>>( T = ecrits(_, _) ), Restrictions, Ecrits0, Retirees),
    classes(Points, Ids, Classe),
    verifier_fusions(Points, Classe, Infos),
    fusions_premisses(Ids, Fus),
    ctx_classes(Points, Classe, Infos, Membres, CInfos),
    normaliser_contraintes(Contraintes, Classe, Ks),
    valeurs_ecrites(Ecrits0, Classe, CInfos, Ecrites),
    domaines_materialises(CInfos, Ks, Ecrites, Dom0),
    composantes(CInfos, Ks, Comps),
    restreindre(Retirees, Classe, Comps, Dom0, DomR, Retraits0),
    Ctx = ctx(K, Disj, Membres, CInfos, Fus, Dom0, DomR, Retraits0),
    maplist(resoudre_composante(Ctx), Comps, Rs),
    assembler(Rs, Ctx, Ecrites, Points, Classe, Resultat).

% Ecrites : assoc C -> [V] : les valeurs écrites des classes d'inventaire ouvert (une classe close n'a pas de ⊥)
valeurs_ecrites(Ecrits, Classe, CInfos, Ecrites) :-
    findall(C-V,
            ( member(ecrits(P, Vs), Ecrits),
              ( get_assoc(P, Classe, C) -> true ; existence_error(point, P) ),
              get_assoc(C, CInfos, inv(_, _, _, _, ouvert)),
              must_be(list(integer), Vs), member(V, Vs) ),
            L0),
    sort(L0, L), group_pairs_by_key(L, G), list_to_assoc(G, Ecrites).

ecrites_de(Ecrites, C, Vs) :- ( get_assoc(C, Ecrites, Vs) -> true ; Vs = [] ).

points_uniques(Variables, Points) :-
    findall(P, member(var(P, _, _, _), Variables), Ps), msort(Ps, Ps1), sort(Ps1, Points),
    ( same_length(Ps1, Points) -> true ; domain_error(points_uniques, Ps) ),
    ( ground(Points) -> true ; instantiation_error(Points) ).

point_de(identite(P, _, _), P).
point_de(identite(_, Q, _), Q).
point_de(compatible(Y, _, _), Y).
point_de(compatible(_, Xs, _), X) :- member(X, Xs).

infos_des_points(Variables, K, Clotures, Infos) :-
    maplist(info_du_point(K, Clotures), Variables, Ps),
    list_to_assoc(Ps, Infos).

info_du_point(_, _, var(P, L, Cat, inventaire(Vs0, Inv, Prs0)), P-inv(L, Cat, explicite(Prs), Vs, Inv)) :- !,
    must_be(list(integer), Vs0), sort(Vs0, Vs), sort(Prs0, Prs),
    ( Inv == ouvert -> true ; Inv = clos(F), ground(F) -> true ; type_error(inventaire, Inv) ).
info_du_point(K, Clotures, var(P, L, Cat, W), P-inv(L, Cat, W, Vs, Inv)) :-
    inventaire(K, Clotures, L, Cat, W, Vs, Inv).

% les valeurs retirées hors du problème : ôtées des domaines de départ, consignées comme des retraits avec leurs prémisses
restreindre(Restrictions, Classe, Comps, Dom0, Dom, Retraits) :-
    empty_assoc(Re0),
    foldl(restreindre_une(Classe, Comps), Restrictions, Dom0-Re0, Dom-Retraits).

restreindre_une(Classe, Comps, restriction(P, V, Co, Prems), D0-Re0, D-Re) :-
    ( get_assoc(P, Classe, C) -> true ; existence_error(point, P) ),
    get_assoc(C, D0, Dc),
    (   ord_memberchk(V, Dc)
    ->  ord_del_element(Dc, V, Dc1), put_assoc(C, D0, Dc1, D),
        ( member(comp(_, Vars, _), Comps), memberchk(C, Vars) -> Vars = [R|_] ; R = C ),
        sort(Prems, Ps),
        put_assoc(C-V, Re0, r(ac(comp(R), [Co]), Ps, []), Re)
    ;   D = D0, Re = Re0
    ).

% union-find : la classe d'un point est son plus petit représentant
classes(Points, Ids, Classe) :-
    pairs_keys_values(Init, Points, Points), list_to_assoc(Init, A0),
    foldl([meme(P1, P2, _), Am, An]>>unir(P1, P2, Am, An), Ids, A0, A1),
    maplist({A1}/[P, P-R]>>racine(A1, P, R), Points, Ps), list_to_assoc(Ps, Classe).

racine(A, P, R) :- get_assoc(P, A, Q), ( Q == P -> R = P ; racine(A, Q, R) ).
unir(P, Q, A0, A) :-
    racine(A0, P, RP), racine(A0, Q, RQ),
    ( RP == RQ -> A = A0 ; RP @< RQ -> put_assoc(RQ, A0, RP, A) ; put_assoc(RP, A0, RQ, A) ).

verifier_fusions(Points, Classe, Infos) :-
    forall(member(P, Points),
           ( get_assoc(P, Classe, C), get_assoc(P, Infos, I), get_assoc(C, Infos, J),
             ( I == J -> true ; domain_error(points_identiques_de_meme_mot, P-C) ) )).

% les prémisses qui rattachent un point à sa classe
fusions_premisses(Ids, Fus) :-
    findall(P1-Pr, ( member(meme(P1, _, Prs), Ids), member(Pr, Prs) ), L0), sort(L0, L),
    group_pairs_by_key(L, G), list_to_assoc(G, Fus).

fus(Fus, P, Prs) :- ( get_assoc(P, Fus, Prs) -> true ; Prs = [] ).

ctx_classes(Points, Classe, Infos, Membres, CInfos) :-
    findall(C-P, ( member(P, Points), get_assoc(P, Classe, C) ), L0), sort(L0, L),
    group_pairs_by_key(L, G), list_to_assoc(G, Membres),
    pairs_keys(G, Cs),
    maplist({Infos}/[C, C-I]>>get_assoc(C, Infos, I), Cs, Ps), list_to_assoc(Ps, CInfos).

% chaque contrainte sur les classes : k(Genre, classes, contrainte d'origine) ; des doublons (mêmes classes) on garde la plus petite
normaliser_contraintes(Contraintes, Classe, Ks) :-
    findall(Cle-C, ( member(C, Contraintes), cle_contrainte(C, Classe, Cle) ), L0),
    sort(L0, L), group_pairs_by_key(L, G),
    findall(k(Cle, Orig), ( member(Cle-[Orig0|_], G), orienter(Cle, Classe, Orig0, Orig) ), Ks).

% dans k(id(A, B), identite(P, Q, _)), P est de la classe A et Q de la classe B
orienter(id(A, _), Classe, identite(P, Q, Pr), O) :- !,
    ( get_assoc(P, Classe, A) -> O = identite(P, Q, Pr) ; O = identite(Q, P, Pr) ).
orienter(_, _, O, O).

cle_contrainte(identite(P, Q, _), Classe, id(A, B)) :-
    get_assoc(P, Classe, CP), get_assoc(Q, Classe, CQ), CP \== CQ,
    ( CP @< CQ -> A = CP, B = CQ ; A = CQ, B = CP ).
cle_contrainte(compatible(Y, Xs, _), Classe, co(CY, CXs)) :-
    get_assoc(Y, Classe, CY),
    maplist({Classe}/[X, C]>>get_assoc(X, Classe, C), Xs, CXs0), sort(CXs0, CXs),
    CXs \== [],
    ( memberchk(CY, CXs) -> domain_error(contrainte_sur_des_points_distincts, compatible(Y, Xs)) ; true ).

variables_de(id(A, B), [A, B]).
variables_de(co(Y, Xs), [Y|Xs]).

% le domaine matérialisé : V_K, et pour un inventaire ouvert les concepts des partenaires d'identité et les valeurs écrites de
% la composante (les instances connues de bot) puis bot
domaines_materialises(CInfos, Ks, Ecrites, Dom0) :-
    assoc_to_keys(CInfos, Cs),
    findall(A-B, member(k(id(A, B), _), Ks), Aretes),
    union_classes(Cs, Aretes, Rep),
    findall(R-Vs, ( member(C, Cs), get_assoc(C, Rep, R),
                    ( get_assoc(C, CInfos, inv(_, _, _, Vs, _)) ; get_assoc(C, Ecrites, Vs) ) ), RVs0),
    keysort(RVs0, RVs), group_pairs_by_key(RVs, GV),
    maplist([R-Ls, R-U]>>( append(Ls, L1), sort(L1, U) ), GV, GU), list_to_assoc(GU, W),
    maplist({CInfos, Rep, W}/[C, C-D]>>(
                get_assoc(C, CInfos, inv(_, _, _, Vs, Inv)),
                ( Inv = clos(_) -> D = Vs
                ; get_assoc(C, Rep, R), get_assoc(R, W, U), ord_union(Vs, U, D1), append(D1, [bot], D) ) ),
            Cs, Ps),
    list_to_assoc(Ps, Dom0).

union_classes(Cs, Aretes, Rep) :-
    pairs_keys_values(Init, Cs, Cs), list_to_assoc(Init, A0),
    foldl([A-B, Am, An]>>unir(A, B, Am, An), Aretes, A0, A1),
    maplist({A1}/[C, C-R]>>racine(A1, C, R), Cs, Ps), list_to_assoc(Ps, Rep).

% les composantes du graphe des contraintes : comp(Racine, Classes, Contraintes)
composantes(CInfos, Ks, Comps) :-
    assoc_to_keys(CInfos, Cs),
    findall(A-B, ( member(k(Cle, _), Ks), variables_de(Cle, [A|Vs]), member(B, Vs) ), Aretes),
    union_classes(Cs, Aretes, Rep),
    findall(R-C, ( member(C, Cs), get_assoc(C, Rep, R) ), L0), sort(L0, L), group_pairs_by_key(L, G),
    findall(R-K, ( member(K, Ks), K = k(Cle, _), variables_de(Cle, [V|_]), get_assoc(V, Rep, R) ), KL0),
    keysort(KL0, KL), group_pairs_by_key(KL, KG), list_to_assoc(KG, KA),
    findall(comp(R, Vars, KsR), ( member(R-Vars, G), ( get_assoc(R, KA, KsR) -> true ; KsR = [] ) ), Comps).

% --- le filtrage ---------------------------------------------------------------------------------------------------------

resoudre_composante(Ctx, comp(R, Vars, Ks), rc(R, Vars, Ks, Dom, Retraits, Temoin, Vide)) :-
    Ctx = ctx(_, Disj, _, _, _, Dom0, DomR, Retraits0),
    % le domaine initial (avant restriction) sert à reconnaître un retrait direct ; le filtrage part du domaine restreint
    maplist({Dom0}/[C, C-D]>>get_assoc(C, Dom0, D), Vars, Ps), list_to_assoc(Ps, D0),
    maplist({DomR}/[C, C-D]>>get_assoc(C, DomR, D), Vars, PsR), list_to_assoc(PsR, DR),
    findall((C-V)-Rt, ( assoc_to_list(Retraits0, L0), member((C-V)-Rt, L0), memberchk(C, Vars) ), Prealables),
    list_to_assoc(Prealables, Re0),
    filtrer(Ctx, R, Vars, Ks, D0, DR, Re0, D1, Re1),
    (   un_domaine_vide(Vars, D1)
    ->  vider_composante(Ctx, R, Vars, Ks, D1, Re1, Dom, Retraits), Temoin = aucun, Vide = oui
    ;   assignation(Disj, Ks, D1, Aff)
    ->  Dom = D1, Retraits = Re1, Temoin = Aff, Vide = non
    ;   vider_composante(Ctx, R, Vars, Ks, D1, Re1, Dom, Retraits), Temoin = aucun, Vide = oui
    ).

un_domaine_vide(Vars, D) :- member(V, Vars), get_assoc(V, D, []), !.

% tours synchrones jusqu'au point fixe, ou jusqu'au premier domaine vide : la composante est alors contradictoire (§ 5.4) et
% ses autres valeurs sont retirées à ce titre (ac(Comp, [sans_temoin])), jamais au titre d'une contrainte de compatibilité (bot
% n'est interdit par aucune, INV-Δ4)
filtrer(Ctx, R, Vars, Ks, DInit, D0, Re0, D, Re) :-
    Ctx = ctx(_, Disj, _, _, _, _, _, _),
    ( un_domaine_vide(Vars, D0) -> Sans0 = [] ; sans_support(Disj, Ks, D0, Sans0) ),
    (   Sans0 == []
    ->  D = D0, Re = Re0
    ;   sort(Sans0, Sans), group_pairs_by_key(Sans, G),
        maplist(retrait(Ctx, R, DInit, D0, Re0), G, Recs),
        foldl([r(C-V, Desc, Prem, Ap), A0, A1]>>put_assoc(C-V, A0, r(Desc, Prem, Ap), A1), Recs, Re0, Re1),
        foldl([r(C-V, _, _, _), A0, A1]>>( get_assoc(C, A0, L0), ord_del_element(L0, V, L1), put_assoc(C, A0, L1, A1) ), Recs, D0, D1),
        filtrer(Ctx, R, Vars, Ks, DInit, D1, Re1, D, Re)
    ).

% les couples (classe-valeur)-contrainte sans support
sans_support(Disj, Ks, D, Sans) :-
    findall((C-V)-K,
            ( member(K, Ks), K = k(Cle, _), variables_de(Cle, Vars), member(C, Vars), get_assoc(C, D, Dc), member(V, Dc),
              \+ supporte(Disj, Cle, D, C, V) ),
            Sans).

supporte(_, id(A, B), D, C, V) :- ( C == A -> O = B ; O = A ), get_assoc(O, D, Do), ord_memberchk(V, Do).
supporte(Disj, co(Y, Xs), D, C, V) :-
    forall(( member(Z, [Y|Xs]), Z \== C ), ( get_assoc(Z, D, Dz), Dz \== [] )),
    (   C == Y
    ->  member(X, Xs), get_assoc(X, D, Dx), member(T, Dx), compatibles(Disj, V, T)
    ;   get_assoc(Y, D, Dy), member(S, Dy),
        ( compatibles(Disj, S, V)
        ; member(X, Xs), X \== C, get_assoc(X, D, Dx), member(T, Dx), compatibles(Disj, S, T) )
    ), !.

compatibles(Disj, S, T) :- ( S == bot -> true ; T == bot -> true ; \+ call(Disj, S, T, _) ).

% un retrait : la justification directe (le retrait ne dépend d'aucun autre) si elle existe, sinon la justification propagée
retrait(Ctx, R, DInit, D, Re, (C-V)-Ks, r(C-V, Desc, Prem, Appuis)) :-
    Ctx = ctx(_, Disj, _, _, _, _, _, _),
    include({Disj, DInit, C, V}/[k(Cle, _)]>>( \+ supporte(Disj, Cle, DInit, C, V) ), Ks, Directes),
    (   Directes \== []
    ->  findall(Ge-(De-K), ( member(K, Directes), descripteur(K, C, De), functor(De, Ge, _) ), L0),
        sort(L0, L), group_pairs_by_key(L, G),
        findall(De-K, member(_-[De-K|_], G), Choisies),
        findall(j(De, Pr), ( member(De-K, Choisies), premisses(Ctx, K, C, V, DInit, none, Pr) ), Js),
        Desc = directes(Js), Prem = [],
        findall(De-N, ( member(Ge-Xs, G), Xs = [De-_|_], length(Xs, N), Ge \== ac ), Appuis)
    ;   Ks = [K|_], descripteur(K, C, De0),
        premisses(Ctx, K, C, V, D, Re, Prem),
        Desc = ac(comp(R), [De0]), Appuis = []
    ).

% le terme de la contrainte, vu du point dont on retire la valeur
descripteur(k(id(A, _), identite(P, Q, _)), C, trad(O)) :- !,
    ( C == A -> O = Q ; O = P ).
descripteur(k(co(Y, _), compatible(OY, OXs, _)), C, cls(O)) :-
    ( C == Y -> ( OXs = [X] -> O = X ; sort(OXs, O) ) ; O = OY ).

% les prémisses d'un retrait de V sur la classe C par la contrainte K, les domaines des autres étant D ; Re : les retraits
% antérieurs dont les prémisses comptent (none : retrait direct)
premisses(Ctx, k(Cle, Orig), C, V, D, Re, Prem) :-
    Ctx = ctx(K, Disj, _, CInfos, Fus, _, _, _),
    contrainte_parties(Orig, Pts, PrC),
    foldl({Fus}/[P, A0, A1]>>( fus(Fus, P, Prs), append(Prs, A0, A1) ), Pts, PrC, P0),
    variables_de(Cle, Vars), exclude(==(C), Vars, Autres),
    maplist(premisses_inventaire(K, CInfos), Autres, Invs), append(Invs, P1),
    premisses_disjonction(Cle, Disj, D, C, V, P2),
    (   Re == none -> P3 = []
    ;   findall(Pr, ( member(O, Autres), assoc_to_list(Re, L), member((O-_)-r(De, Pr0, _), L), premisses_du_retrait(De, Pr0, Pr) ), Pr3),
        append(Pr3, P3)
    ),
    append([P0, P1, P2, P3], All), sort(All, Prem).

premisses_du_retrait(directes(Js), _, Pr) :- !, member(j(_, Pr), Js).
premisses_du_retrait(_, Pr, Pr).

contrainte_parties(identite(P, Q, Pr), [P, Q], Pr).
contrainte_parties(compatible(Y, Xs, Pr), [Y|Xs], Pr).

premisses_inventaire(K, CInfos, C, Ps) :-
    get_assoc(C, CInfos, inv(L, Cat, W, Vs, Inv)),
    premisses_de_l_inventaire(W, K, L, Cat, Vs, Inv, Ps).

premisses_de_l_inventaire(explicite(Ps), _, _, _, _, _, Ps) :- !.
premisses_de_l_inventaire(W, K, L, Cat, Vs, Inv, Ps) :-
    findall(sens(L, Cat, W, S)-F, ( member(S, Vs), premiere(F, K:fondement(sens(L, Cat, W, S), F)) ), P0),
    ( Inv = clos(FC) -> Ps = [exhaustif(sens(L, Cat, W))-FC|P0] ; Ps = P0 ),
    ( length(P0, N), length(Vs, N) -> true ; existence_error(fondement, sens(L, Cat, W)) ).

premiere(F, But) :- findall(F, But, L0), L0 \== [], sort(L0, [F|_]).

premisses_disjonction(id(_, _), _, _, _, _, []).
premisses_disjonction(co(Y, Xs), Disj, D, C, V, Ps) :-
    (   C == Y
    ->  findall(S-T, ( member(X, Xs), get_assoc(X, D, Dx), member(T, Dx), S = V ), Paires)
    ;   get_assoc(Y, D, Dy),
        findall(S-V, member(S, Dy), P1),
        findall(S-T, ( member(S, Dy), member(X, Xs), X \== C, get_assoc(X, D, Dx), member(T, Dx) ), P2),
        append(P1, P2, Paires)
    ),
    sort(Paires, Uniques),
    maplist(premisses_paire(Disj), Uniques, Ls), append(Ls, Ps).

premisses_paire(Disj, S-T, Ps) :-
    (   call(Disj, S, T, Ps0) -> Ps = Ps0 ; domain_error(paire_disjointe_attendue, S-T) ).

% --- le témoin -------------------------------------------------------------------------------------------------------------

% une affectation complète : choix dans l'ordre standard, propagation après chaque choix, retour arrière
assignation(Disj, Ks, D0, Aff) :-
    assoc_to_list(D0, L),
    (   member(C-[V0, V1|Vs], L)
    ->  !,
        member(V, [V0, V1|Vs]), put_assoc(C, D0, [V], D1), propager(Disj, Ks, D1, D2),
        assignation(Disj, Ks, D2, Aff)
    ;   maplist([C-[V], C-V]>>true, L, Aff)
    ).

propager(Disj, Ks, D0, D) :-
    sans_support(Disj, Ks, D0, Sans0),
    (   Sans0 == [] -> D = D0
    ;   findall(C-V, member((C-V)-_, Sans0), L0), sort(L0, L),
        foldl([C-V, A0, A1]>>( get_assoc(C, A0, X0), ord_del_element(X0, V, X1), put_assoc(C, A0, X1, A1) ), L, D0, D1),
        forall(member(C-_, L), ( get_assoc(C, D1, X), X \== [] )),
        propager(Disj, Ks, D1, D)
    ).

% sans témoin, le domaine est traité comme vide (D5, § 5.4) : toutes les valeurs restantes sont retirées
vider_composante(Ctx, R, Vars, Ks, D0, Re0, D, Re) :-
    Ctx = ctx(K, _, _, CInfos, Fus, _, _, _),
    findall(Pr, ( member(k(_, Orig), Ks), contrainte_parties(Orig, Pts, PrC),
                  ( member(Pr, PrC) ; member(P, Pts), fus(Fus, P, Prs), member(Pr, Prs) ) ), P0),
    maplist(premisses_inventaire(K, CInfos), Vars, Is), append(Is, P1),
    findall(Pr, ( assoc_to_values(Re0, Rs), member(r(De, Pr0, _), Rs), premisses_du_retrait(De, Pr0, Pr0s), member(Pr, Pr0s) ), P2),
    append([P0, P1, P2], All), sort(All, Prem),
    findall(C-V, ( member(C, Vars), get_assoc(C, D0, Dc), member(V, Dc) ), Restes),
    foldl({R, Prem}/[C-V, A0, A1]>>put_assoc(C-V, A0, r(ac(comp(R), [sans_temoin]), Prem, []), A1), Restes, Re0, Re),
    foldl([C, A0, A1]>>put_assoc(C, A0, [], A1), Vars, D0, D).

% --- l'assemblage ----------------------------------------------------------------------------------------------------------

assembler(Rs, Ctx, Ecrites, Points, Classe, resultat(Domaines, Exclusions, Temoins, Contradictions, Premisses, Appuis)) :-
    Ctx = ctx(_, _, Membres, CInfos, Fus, _, _, _),
    findall(e(P, V, Co, Pr, Ap),
            ( member(rc(_, _, _, _, Re, _, _), Rs), assoc_to_list(Re, L), member((C-V)-r(Desc, Prem, Appui), L),
              get_assoc(C, Membres, Ms), member(P, Ms),
              ( dans_le_domaine_initial(CInfos, C, V) -> true ; ecrites_de(Ecrites, C, Es), ord_memberchk(V, Es) ),
              justification(Desc, Prem, Co, Pr0), fus(Fus, P, FP), append(FP, Pr0, Pr1), sort(Pr1, Pr),
              ( memberchk(Co-N, Appui) -> Ap = N ; Ap = 0 ) ),
            Es0),
    sort(Es0, Es),
    findall(exclusion(P, V, Co, Cles), ( member(e(P, V, Co, Pr, _), Es), pairs_keys(Pr, Cles) ), Ex0), sort(Ex0, Exclusions),
    findall(appui(P, V, Co, N), ( member(e(P, V, Co, _, N), Es), N > 0 ), Ap0), sort(Ap0, Appuis),
    findall(C-D, ( member(rc(_, Vars, _, Dom, _, _, _), Rs), member(C, Vars), get_assoc(C, Dom, D) ), Finals0),
    list_to_assoc(Finals0, Finals),
    findall(domaine(P, DI, Inv, Rest, Etat),
            ( member(P, Points), get_assoc(P, Classe, C), get_assoc(C, CInfos, inv(L, Cat, W, Vs, Inv)),
              ( Inv == ouvert -> append(Vs, [bot], DI) ; DI = Vs ),
              get_assoc(C, Finals, Df), restant(Df, Vs, Rest),
              ( memberchk(exclusion(P, _, _, _), Exclusions) -> Exclu = oui ; Exclu = non ),
              etat(Rest, Exclu, Etat) ),
            Doms0),
    sort(Doms0, Domaines),
    findall(temoin(comp(R), Aff),
            ( member(rc(R, _, _, _, _, A, non), Rs), affectation_des_points(A, Membres, CInfos, Finals, Aff) ), T0),
    sort(T0, Temoins),
    findall(contradiction(comp(R), Cos, Cles),
            ( member(rc(R, Vars, Ks, _, Re, _, oui), Rs), contradiction_de(Ctx, Vars, Ks, Re, Cos, Pr), pairs_keys(Pr, Cles) ),
            Cd0),
    sort(Cd0, Contradictions),
    % toutes les prémisses citées, avec leur fondement
    findall(Pr, ( member(e(_, _, _, Prs, _), Es), member(Pr, Prs) ), Pa),
    findall(Pr, ( member(rc(_, Vars, Ks, _, Re, _, oui), Rs), contradiction_de(Ctx, Vars, Ks, Re, _, Prs), member(Pr, Prs) ), Pb),
    findall(Pr,
            ( member(P, Points), get_assoc(P, Classe, C), get_assoc(C, CInfos, inv(L, Cat, W, _, clos(F))),
              cloture_citee(W, L, Cat, F, Pr) ), Pc),
    append([Pa, Pb, Pc], Toutes0), sort(Toutes0, Premisses),
    pairs_keys(Premisses, Cles0), msort(Cles0, Cles1), sort(Cles1, Cles2),
    ( same_length(Cles1, Cles2) -> true ; premisse_a_deux_fondements(Premisses) ).

% les clôtures d'inventaire d'un point clos (citées même sans exclusion)
cloture_citee(explicite(Ps), _, _, _, exhaustif(S)-F) :- !, member(exhaustif(S)-F, Ps).
cloture_citee(W, L, Cat, F, exhaustif(sens(L, Cat, W))-F).

premisse_a_deux_fondements(Ps) :-
    append(_, [P-F1, P-F2|_], Ps), !, domain_error(un_fondement_par_premisse, P-[F1, F2]).

dans_le_domaine_initial(CInfos, C, V) :-
    get_assoc(C, CInfos, inv(_, _, _, Vs, Inv)),
    ( V == bot -> Inv == ouvert ; ord_memberchk(V, Vs) ).

justification(directes(Js), _, Co, Pr) :- !, member(j(Co, Pr), Js).
justification(Co, Pr, Co, Pr).

restant(Df, Vs, Rest) :-
    ( ord_memberchk(bot, Df) -> ord_intersection(Df, Vs, R0), append(R0, [bot], Rest) ; Rest = Df ).

etat([], _, vide) :- !.
etat([V], _, fixe) :- V \== bot, !.
etat(_, non, inchange) :- !.
etat(_, oui, ouvert).

affectation_des_points(A, Membres, CInfos, Finals, Aff) :-
    findall(P-V1,
            ( member(C-V, A), get_assoc(C, Membres, Ms), get_assoc(C, CInfos, inv(_, _, _, Vs, _)), get_assoc(C, Finals, Df),
              ( V \== bot, ord_memberchk(bot, Df), \+ ord_memberchk(V, Vs) -> V1 = bot ; V1 = V ),
              member(P, Ms) ),
            L0),
    sort(L0, Aff).

contradiction_de(Ctx, Vars, Ks, Re, Cos, Pr) :-
    Ctx = ctx(K, _, _, CInfos, Fus, _, _, _),
    findall(Co, ( member(k(Cle, Orig), Ks), variables_de(Cle, [V|_]), descripteur(k(Cle, Orig), V, Co) ), Cos0), sort(Cos0, Cos),
    findall(P, ( assoc_to_values(Re, Rs), member(r(De, Pr0, _), Rs), premisses_du_retrait(De, Pr0, Ps), member(P, Ps) ), P0),
    maplist(premisses_inventaire(K, CInfos), Vars, Is), append(Is, P1),
    findall(P, ( member(k(_, Orig), Ks), contrainte_parties(Orig, Pts, PrC),
                 ( member(P, PrC) ; member(Pt, Pts), fus(Fus, Pt, Prs), member(P, Prs) ) ), P2),
    append([P0, P1, P2], All), sort(All, Pr).
