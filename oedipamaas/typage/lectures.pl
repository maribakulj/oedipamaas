/*  Les lectures de la ressource (docs/ETAPE2_SENS_LIBELLES.md, § 4.8) : un retrait n'est admis que s'il est obtenu dans chaque
    lecture, et le domaine restant d'un point est l'union de ses domaines restants sur les lectures. Module générique : il ne
    connaît ni l'origine des points, ni celle des variantes ; un adaptateur les lui donne. Aucune politique de préférence.

    Une unité (ce qui est lu d'un bloc et borné d'un bloc) : unite(Id, Emplacements, Graphes, Identifications).
      Emplacement   empl(Cle, partagee|propre, Alternatives) : un choix de la ressource. Deux unités qui ont un emplacement
                    partagé de même Cle font le même choix (mêmes alternatives, mêmes sous-emplacements)
      Alternative   alt(CleAlt, Apports, SousEmplacements) : les sous-emplacements ne comptent que sous cette alternative
      Apport        point(P, L, Cat, Inventaire, Lex) : Inventaire = inventaire(Valeurs, Inv, Premisses) (Inv = clos(F) |
                    ouvert ; Premisses : les faits de l'inventaire) ; Lex : donnée opaque rendue au citeur des arêtes
                    sommet(Graphe, a|b, Sommet, Sens, Positions) : un sommet d'un côté d'un graphe biparti, et les positions
                    qu'il occupe (termes opaques)
                    fusion(Positions, Graphes, Sommets) : un découpage choisi : dans Graphes, les sommets qui occupent une de ces
                    positions sont retirés et les Sommets (sommet/4, sans position) ajoutés
                    bloc(Positions) : des positions déjà réunies en un sommet : une fusion qui les touche est abandonnée
      Graphes       les graphes d'appariement de l'unité ; une arête entre deux points est retenue si elle est vitale dans
                    chacun (le premier est celui des arêtes rendues pour les faits d'appariement)
      Identifications  [meme(P1, P2, Premisses)]

    Une lecture d'une unité est un choix d'une alternative par emplacement présent. Le nombre de lectures est celui de ces
    choix ; l'adaptateur borne et rassemble les alternatives de même effet.

    nombre_de_lectures(+Unite, -N)
    lectures_de_l_unite(+Unite, -Lectures)
        Lectures : [lecture(Partages, Points, Retenues, Aretes)], Partages : les choix des emplacements partagés ;
        Points : [pt(P, L, Cat, Inventaire, Lex)] ; Retenues : [U-V] ; Aretes : les arêtes du premier graphe
    resoudre_familles(+Unites, +Disjoints, -Resultat, -Stats)
        Unites : [u(Id, Lectures, Identifications, Compatibles, Citeur)] ; Compatibles : les contraintes compatible/3 de
        l'unité (les mêmes dans chaque lecture) ; call(Citeur, U, V, LexU, LexV, Premisses) donne les prémisses d'une arête
        retenue. Disjoints : voir typage_contraintes.
        Resultat = familles(DomainesInitiaux, Exclusions, Domaines, Temoins, Contradictions, Premisses, Appuis), tous triés,
        dans la forme de typage_contraintes (domaine_initial/3, exclusion/4, domaine/3, temoin/2, contradiction/3 ; les
        premisses : Premisse-Fondement citées ; appui/4).

    La composition. Les unités qui partagent des points forment une famille ; leur lecture jointe est un choix par unité,
    compatible sur les emplacements partagés, et leur nombre est le produit des nombres par unité : elles ne sont pas
    énumérées. Pour chaque choix σ des emplacements partagés, chaque unité est résolue dans chacune de ses lectures ; un point
    partagé garde l'intersection, sur les unités, de l'union, sur leurs lectures, des valeurs possibles ; une valeur ainsi
    retirée d'un point partagé est retirée de toutes les unités de la famille (avec les prémisses de celle qui la retire), et
    on recommence jusqu'au point fixe. Retirer ⊥ d'un point partagé ne retire pas les concepts que ⊥ couvrait dans une sœur
    (§ 4.8) : les concepts de la classe dans la famille (son univers), moins ceux qui lui sont retirés, sont écrits dans les
    domaines des unités. La composition sur-approche ainsi la lecture jointe : une valeur n'est retirée que si elle l'est dans
    chaque lecture jointe (sûr) ; elle est exacte quand aucun retrait ne se propage d'un point partagé à un autre.

    Une valeur v d'un point est possible dans une lecture si elle reste dans son domaine, ou si ⊥ y reste et que v n'est pas
    dans son inventaire (⊥ désigne un concept hors de l'inventaire, § 2, D2). L'exclusion d'une valeur cite les prémisses de
    chaque lecture de l'unité qui la retire (union) : les retraits de la lecture, et, où la valeur n'est pas dans
    l'inventaire, les faits de cet inventaire et le retrait de ⊥. Sa contrainte est celle de la lecture, ou lectures([C1,…])
    quand les lectures n'ont pas la même.  */
:- module(typage_lectures, [ nombre_de_lectures/2, lectures_de_l_unite/2, resoudre_familles/4 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(pairs)).
:- use_module(library(error)).
:- use_module(library(yall)).
:- use_module(contraintes).
:- use_module(appariement).

:- meta_predicate resoudre_familles(+, :, -, -).

% --- les lectures d'une unité ------------------------------------------------------------------------------------------------

nombre_de_lectures(unite(_, Es, _, _), N) :- produit(Es, N).

produit(Es, N) :- foldl([E, N0, N1]>>( nombre_de_l_emplacement(E, M), N1 is N0 * M ), Es, 1, N).

nombre_de_l_emplacement(empl(Cle, _, Alts), N) :-
    ( Alts \== [] -> true ; domain_error(emplacement_avec_une_alternative, Cle) ),
    foldl([alt(_, _, Sous), N0, N1]>>( produit(Sous, M), N1 is N0 + M ), Alts, 0, N).

lectures_de_l_unite(unite(_, Es, Graphes, _), Lectures) :-
    ( Graphes = [_|_] -> true ; domain_error(graphes_non_vides, Graphes) ),
    findall(lecture(Partages, Points, Retenues, Aretes),
            ( choisir_tous(Es, Chemins, Apports),
              include([C]>>(C = partage(_)), Chemins, Partages0), sort(Partages0, Partages),
              points_des_apports(Apports, Points),
              aretes_des_apports(Apports, Graphes, Points, Retenues, Aretes) ),
            Lectures),
    ( Lectures \== [] -> true ; domain_error(ensemble_non_vide, lectures) ).

choisir_tous([], [], []).
choisir_tous([E|Es], [C|Cs], Apports) :-
    choisir(E, C, A), choisir_tous(Es, Cs, B), append(A, B, Apports).

choisir(empl(Cle, Partage, Alts), Chemin, Apports) :-
    member(alt(CleAlt, Propres, Sous), Alts),
    choisir_tous(Sous, CheminsSous, ApportsSous),
    append(Propres, ApportsSous, Apports),
    ( Partage == partagee -> Chemin = partage(chemin(Cle, CleAlt, CheminsSous)) ; Chemin = propre ).

points_des_apports(Apports, Points) :-
    findall(pt(P, L, Cat, Inv, Lex), member(point(P, L, Cat, Inv, Lex), Apports), Ps0), sort(Ps0, Points),
    findall(P, member(pt(P, _, _, _, _), Points), Ids0), msort(Ids0, Ids1), sort(Ids0, Ids),
    ( same_length(Ids, Ids1) -> true ; domain_error(un_choix_par_point, Ids1) ).

aretes_des_apports(Apports, [G1|Gs], Points, Retenues, Aretes1) :-
    findall(P, member(pt(P, _, _, _, _), Points), Pts),
    fusions_retenues(Apports, Fusions),
    aretes_du_graphe(Apports, Fusions, G1, Aretes1), aretes_vitales(Aretes1, V1),
    foldl({Apports, Fusions}/[G, V0, V]>>( aretes_du_graphe(Apports, Fusions, G, A), aretes_vitales(A, VG),
                                           ord_intersection(V0, VG, V) ),
          Gs, V1, Vitales),
    include({Pts}/[U-V]>>( ord_memberchk(U, Pts), ord_memberchk(V, Pts) ), Vitales, Retenues).

% les découpages de la lecture : une fusion qui chevauche un bloc est abandonnée (le bloc couvre déjà ces positions)
fusions_retenues(Apports, Fusions) :-
    findall(X, ( member(bloc(Ps), Apports), member(X, Ps) ), B0), sort(B0, Blocs),
    findall(f(Ps, Gs, Vs), ( member(fusion(Ps0, Gs, Vs), Apports), sort(Ps0, Ps), \+ ord_intersect(Ps, Blocs) ), Fusions).

aretes_du_graphe(Apports, Fusions, G, Aretes) :-
    findall(X, ( member(f(Ps, Gs, _), Fusions), memberchk(G, Gs), member(X, Ps) ), M0), sort(M0, Masquees),
    sommets_du_graphe(Apports, Fusions, Masquees, G, a, A),
    sommets_du_graphe(Apports, Fusions, Masquees, G, b, B),
    findall(U-V, ( member(U-SU, A), member(V-SV, B), ord_intersect(SU, SV) ), As0),
    sort(As0, Aretes).

sommets_du_graphe(Apports, Fusions, Masquees, G, Cote, Sommets) :-
    findall(U-SU, ( member(sommet(G, Cote, U, SU, Ps0), Apports), sort(Ps0, Ps), \+ ord_intersect(Ps, Masquees)
                  ; member(f(_, _, Vs), Fusions), member(sommet(G, Cote, U, SU), Vs) ),
            L),
    sort(L, Sommets).

% --- les familles ---------------------------------------------------------------------------------------------------------------

resoudre_familles(Unites0, M:Disj0, familles(DIs, Exclusions, Domaines, Temoins, Contradictions, Premisses, Appuis), Stats) :-
    strip_module(M:Disj0, DM, DG), Disj = DM:DG,
    must_be(list, Unites0), sort(Unites0, Unites),
    findall(Id, member(u(Id, _, _, _, _), Unites), Is0), msort(Is0, Is1), sort(Is0, Is),
    ( same_length(Is, Is1) -> true ; domain_error(unites_uniques, Is1) ),
    identifications(Unites, Ids, Classe),
    familles(Unites, Classe, Familles),
    maplist(resoudre_famille(Disj, Classe, Ids), Familles, Rs),
    findall(X, ( member(rf(D, _, _, _, _, _, _), Rs), member(X, D) ), DI0), sort(DI0, DIs),
    findall(X, ( member(rf(_, E, _, _, _, _, _), Rs), member(X, E) ), E0), sort(E0, Exclusions),
    findall(X, ( member(rf(_, _, D, _, _, _, _), Rs), member(X, D) ), D0), sort(D0, Domaines),
    findall(X, ( member(rf(_, _, _, T, _, _, _), Rs), member(X, T) ), T0), sort(T0, Temoins),
    findall(X, ( member(rf(_, _, _, _, C, _, _), Rs), member(X, C) ), C0), sort(C0, Contradictions),
    findall(X, ( member(rf(_, _, _, _, _, P, _), Rs), member(X, P) ), P0), sort(P0, Premisses),
    un_fondement_par_premisse(Premisses),
    findall(X, ( member(rf(_, _, _, _, _, _, S), Rs), member(X, S) ), S0),
    findall(A, member(appui(A), S0), A0), sort(A0, Appuis),
    findall(Q, member(restriction_close(Q), S0), Q0), sort(Q0, Q1), length(Q1, NQ),
    findall(N, member(lectures_contradictoires(N), S0), Ns), sum_list(Ns, NC),
    length(Familles, NF),
    Stats = [familles_de_points-NF, restrictions_sur_un_point_partage_clos-NQ, resolutions_contradictoires-NC].

un_fondement_par_premisse(Premisses) :-
    pairs_keys(Premisses, Ks), sort(Ks, Ku),
    (   same_length(Ks, Ku) -> true
    ;   append(_, [K-F1, K-F2|_], Premisses), domain_error(un_fondement_par_premisse, K-[F1, F2])
    ).

% Ids : les identifications de toutes les unités ; Classe : assoc P -> plus petit point identique
identifications(Unites, Ids, Classe) :-
    findall(M, ( member(u(_, _, Ms, _, _), Unites), member(M, Ms) ), Ids0), sort(Ids0, Ids),
    findall(P, ( member(u(_, Ls, _, _, _), Unites), member(lecture(_, Pts, _, _), Ls), member(pt(P, _, _, _, _), Pts) ), Ps0),
    sort(Ps0, Points),
    pairs_keys_values(Init, Points, Points), list_to_assoc(Init, A0),
    foldl([meme(P, Q, _), Am, An]>>unir(P, Q, Am, An), Ids, A0, A),
    maplist({A}/[P, P-R]>>racine(A, P, R), Points, Paires), list_to_assoc(Paires, Classe).

racine(A, P, R) :- get_assoc(P, A, Q), ( Q == P -> R = P ; racine(A, Q, R) ).
unir(P, Q, A0, A) :-
    racine(A0, P, RP), racine(A0, Q, RQ),
    ( RP == RQ -> A = A0 ; RP @< RQ -> put_assoc(RQ, A0, RP, A) ; put_assoc(RP, A0, RQ, A) ).

% les unités liées par des classes de points ou des emplacements partagés
familles(Unites, Classe, Familles) :-
    findall(Id-Lien,
            ( member(u(Id, Ls, _, _, _), Unites), member(lecture(Pa, Pts, _, _), Ls),
              ( member(pt(P, _, _, _, _), Pts), get_assoc(P, Classe, C), Lien = classe(C)
              ; member(partage(chemin(Cle, _, _)), Pa), Lien = cle(Cle) ) ),
            L0),
    sort(L0, L),
    findall(Id, member(u(Id, _, _, _, _), Unites), Ids),
    pairs_keys_values(Init, Ids, Ids), list_to_assoc(Init, A0),
    transpose_pairs(L, T), group_pairs_by_key(T, G),
    foldl([_-[I|Is], Am, An]>>foldl({I}/[J, B0, B1]>>unir(I, J, B0, B1), Is, Am, An), G, A0, A),
    findall(R-U, ( member(U, Unites), U = u(Id, _, _, _, _), racine(A, Id, R) ), RU0),
    keysort(RU0, RU), group_pairs_by_key(RU, GF), pairs_values(GF, Familles).

% --- la résolution d'une famille ---------------------------------------------------------------------------------------------

resoudre_famille(Disj, Classe, Ids, Unites, rf(DIs, Exclusions, Domaines, Temoins, Contradictions, Premisses, Stats)) :-
    classes_de_la_famille(Unites, Classe, Membres, UnitesDe, Partagees),
    choix_partages(Unites, Sigmas),
    maplist(resoudre_sigma(Disj, Classe, Unites, UnitesDe, Partagees), Sigmas, Par),
    domaines_des_classes(Par, Membres, Finals),
    exclusions_de_la_famille(Classe, Ids, Membres, UnitesDe, Partagees, Par, Finals, Excl, Appuis, PremissesEx),
    contradictions_de_la_famille(Disj, Unites, Classe, Membres, Par, Finals, Contradictions, PremissesC, Composantes),
    temoins_de_la_famille(Disj, Unites, Sigmas, Classe, Membres, Finals, Composantes, Temoins),
    clotures_de_la_famille(Par, PremissesCl),
    fonds_de_la_famille(Par, Fonds),
    findall(K, ( member(K, PremissesEx) ; member(K, PremissesC) ), Cites0), sort(Cites0, Cites),
    findall(K-F, ( member(K, Cites), fondement_cite(Fonds, K, F) ), Citees),
    append(Citees, PremissesCl, Toutes0), sort(Toutes0, Premisses),
    findall(domaine_initial(P, DI, Inv),
            ( member(C-fin(DI, Inv, _, _), Finals), member(C-Ms, Membres), member(P, Ms) ), DIs0),
    sort(DIs0, DIs),
    findall(domaine(P, R, E),
            ( member(C-fin(_, _, R, _), Finals), member(C-Ms, Membres), member(P, Ms),
              ( memberchk(exclusion(P, _, _, _), Excl) -> X = oui ; X = non ), etat(R, X, E) ),
            Ds0),
    sort(Ds0, Domaines),
    Exclusions = Excl,
    findall(restriction_close(S-C-V),
            ( member(sigma(S, _, Restr), Par), member(rs(C, V, _, _), Restr), memberchk(C-fin(_, clos(_), _, _), Finals) ),
            St1),
    findall(x, ( member(sigma(_, Res, _), Par), member(_-Rls, Res), member(Rl, Rls), Rl = r(_, _, _, _, [_|_], _, _) ), Xs),
    length(Xs, NX),
    findall(appui(A), member(A, Appuis), St2),
    append([[lectures_contradictoires(NX)], St1, St2], Stats).

fondement_cite(Fonds, K, F) :- ( get_assoc(K, Fonds, F) -> true ; existence_error(fondement_de_la_premisse, K) ).

% Membres : [C-[P]] ; UnitesDe : assoc C -> [Id] ; Partagees : les classes présentes dans au moins deux unités
classes_de_la_famille(Unites, Classe, Membres, UnitesDe, Partagees) :-
    findall(C-P-Id,
            ( member(u(Id, Ls, _, _, _), Unites), member(lecture(_, Pts, _, _), Ls), member(pt(P, _, _, _, _), Pts),
              get_assoc(P, Classe, C) ),
            L0),
    sort(L0, L),
    findall(C-P, member(C-P-_, L), CP0), sort(CP0, CP), group_pairs_by_key(CP, Membres),
    findall(C-Id, member(C-_-Id, L), CI0), sort(CI0, CI), group_pairs_by_key(CI, CIg), list_to_assoc(CIg, UnitesDe),
    findall(C, member(C-[_, _|_], CIg), Partagees).

% les choix des emplacements partagés de la famille : chaque unité qui a un emplacement y a les mêmes alternatives
choix_partages(Unites, Sigmas) :-
    findall((Cle-Id)-Chemin,
            ( member(u(Id, Ls, _, _, _), Unites), member(lecture(Pa, _, _, _), Ls), member(partage(Chemin), Pa),
              Chemin = chemin(Cle, _, _) ),
            L0),
    sort(L0, L), group_pairs_by_key(L, ParUnite),
    findall(Cle-Cs, member((Cle-_)-Cs, ParUnite), ParCle0), sort(ParCle0, ParCle1), group_pairs_by_key(ParCle1, ParCle),
    maplist([Cle-Css, Cs]>>( Css = [Cs] -> true ; domain_error(memes_alternatives_d_un_emplacement_partage, Cle-Css) ),
            ParCle, Alternatives),
    findall(S, ( maplist([Cs, C]>>member(C, Cs), Alternatives, S0), sort(S0, S) ), Sigmas0), sort(Sigmas0, Sigmas),
    ( Sigmas \== [] -> true ; domain_error(ensemble_non_vide, choix_partages) ).

lectures_de_sigma(Lectures, Sigma, Choisies) :-
    include({Sigma}/[lecture(Pa, _, _, _)]>>forall(member(partage(C), Pa), memberchk(C, Sigma)), Lectures, Choisies),
    ( Choisies \== [] -> true ; domain_error(lecture_pour_le_choix_partage, Sigma) ).

% sigma(Sigma, [Id-[r(Doms, Exc, Fonds, Contras, Appuis, Clos, Points)]], Restrictions)
resoudre_sigma(Disj, Classe, Unites, UnitesDe, Partagees, Sigma, sigma(Sigma, Res, Restr)) :-
    empty_assoc(Vide),
    findall(Id-Ls, ( member(u(Id, Ls0, _, _, _), Unites), lectures_de_sigma(Ls0, Sigma, Ls) ), Choisies),
    findall(Id-Rs, ( member(Id-Ls, Choisies), unite(Unites, Id, U),
                     maplist(resoudre_lecture(Disj, Classe, U, [], Vide), Ls, Rs) ), Res0),
    propager(Disj, Classe, Unites, Choisies, UnitesDe, Partagees, Res0, [], Vide, Res, Restr).

unite(Unites, Id, U) :- member(U, Unites), U = u(Id0, _, _, _, _), Id0 == Id, !.

% Univ0 : assoc C -> les concepts de la classe partagée vus dans la famille (croissant)
propager(Disj, Classe, Unites, Choisies, UnitesDe, Partagees, Res0, Restr0, Univ0, Res, Restr) :-
    list_to_assoc(Res0, ResA),
    foldl(univers_de_la_classe(ResA, UnitesDe), Partagees, Univ0, Univ),
    findall(rs(C, V, Cos, Keys),
            ( member(C, Partagees), get_assoc(C, UnitesDe, Ids),
              % l'univers : les concepts de la classe dans toutes les unités (⊥ d'une lecture couvre ceux des autres)
              get_assoc(C, Univ, U),
              maplist({ResA, C, U}/[Id, Id-Poss]>>( get_assoc(Id, ResA, Rs), possibles_de_l_unite(Rs, C, U, Poss) ), Ids,
                      ParUnite),
              pairs_values(ParUnite, Sets), ord_union(Sets, Union),
              member(V, Union), \+ memberchk(rs(C, V, _, _), Restr0),
              premiere_sans(ParUnite, V, Id1),
              get_assoc(Id1, ResA, Rs1), retraits_de_l_unite(Rs1, C, V, Cos, Keys) ),
            Neufs),
    append(Neufs, Restr0, Restr1),
    % à résoudre de nouveau : les classes qui ont une restriction neuve, et celles privées de ⊥ dont l'univers a grandi
    findall(C, ( member(rs(C, _, _, _), Neufs)
               ; member(rs(C, bot, _, _), Restr0), get_assoc(C, Univ, U1), \+ get_assoc(C, Univ0, U1) ),
            Cs0),
    sort(Cs0, Cs),
    (   Cs == [] -> Res = Res0, Restr = Restr0
    ;   findall(Id-Rs,
                ( member(Id-Rs0, Res0),
                  (   once(( member(C, Cs), get_assoc(C, UnitesDe, Is), memberchk(Id, Is) ))
                  ->  unite(Unites, Id, U), memberchk(Id-Ls, Choisies),
                      maplist(resoudre_lecture(Disj, Classe, U, Restr1, Univ), Ls, Rs)
                  ;   Rs = Rs0 ) ),
                Res1),
        propager(Disj, Classe, Unites, Choisies, UnitesDe, Partagees, Res1, Restr1, Univ, Res, Restr)
    ).

univers_de_la_classe(ResA, UnitesDe, C, A0, A) :-
    get_assoc(C, UnitesDe, Ids),
    findall(X, ( member(Id, Ids), get_assoc(Id, ResA, Rs), univers(Rs, C, U0), member(X, U0) ), L0),
    ( get_assoc(C, A0, Avant) -> true ; Avant = [] ),
    sort(L0, L), ord_union(Avant, L, U),
    put_assoc(C, A0, U, A).

premiere_sans(ParUnite, V, Id) :- member(Id-Set, ParUnite), \+ ord_memberchk(V, Set), !.

% une lecture résolue : r(Reps, Doms, Exc, Fonds, Contradictions, Appuis, Points)
%   Reps assoc Classe -> le plus petit point de la classe dans la lecture (les points identiques ont le même domaine) ;
%   Doms assoc P -> d(Valeurs, Inventaire, Restant) ; Exc assoc (P-V) -> [Contrainte-Cles] ; Fonds : [Cle-Fondement]
% Univ : les univers des classes partagées : ⊥ retiré à une classe, les concepts qu'elle garde sont écrits
resoudre_lecture(Disj, Classe, u(_, _, Ids, Compatibles, Citeur), Restr, Univ, lecture(_, Points, Retenues, _),
                 r(Reps, Doms, Exc, Fonds, Contras, Apps, Points)) :-
    probleme_de_la_lecture(Citeur, Ids, Compatibles, Points, Retenues, Vars, IdsL, Cons),
    findall(restriction(P, V, Co, Prems),
            ( member(rs(C, V, Cos, Keys), Restr), member(pt(P, _, _, _, _), Points), get_assoc(P, Classe, C),
              contrainte_commune(Cos, Co), Keys = Prems ),
            Restrictions0),
    un_point_par_classe(Restrictions0, Classe, Restrictions),
    findall(ecrits(P, Gardes),
            ( member(pt(P, _, _, _, _), Points), get_assoc(P, Classe, C), memberchk(rs(C, bot, _, _), Restr),
              concepts_gardes(Restr, Univ, C, Gardes) ),
            Ecrits),
    append(Restrictions, Ecrits, Hors),
    typage_contraintes:resoudre(typage_lectures:probleme(typage_lectures, [], Vars, IdsL, Cons, Disj, Hors),
                                resultat(Ds, Es, _, Contras, Prems, Apps)),
    findall(P-d(Vs, Inv, Rest),
            ( member(domaine(P, DI, Inv, Rest, _), Ds), exclude(==(bot), DI, Vs) ), Dl),
    list_to_assoc(Dl, Doms),
    findall(C-P, ( member(pt(P, _, _, _, _), Points), get_assoc(P, Classe, C) ), Rl0), sort(Rl0, Rl),
    group_pairs_by_key(Rl, Rg), findall(C-P, member(C-[P|_], Rg), Rp), list_to_assoc(Rp, Reps),
    findall((P-V)-(Co-Keys), member(exclusion(P, V, Co, Keys), Es), El0), keysort(El0, El),
    group_pairs_by_key(El, Eg), list_to_assoc(Eg, Exc),
    findall(K-F, ( member(pt(_, _, _, inventaire(_, _, PrInv), _), Points), member(K-F, PrInv) ), F1),
    findall(K-F, member(K-F, Prems), F2),
    findall(K-F, ( member(restriction(_, _, _, Prs), Restrictions), member(K-F, Prs) ), F3),
    append([F1, F2, F3], F0), sort(F0, Fonds).

% l'univers de la classe moins les concepts que la famille lui retire
concepts_gardes(Restr, Univ, C, Gardes) :-
    get_assoc(C, Univ, U),
    findall(V, member(rs(C, V, _, _), Restr), Vs0), sort(Vs0, Vs),
    ord_subtract(U, Vs, Gardes).

% une restriction par classe et par valeur suffit (sur le plus petit point de la classe dans la lecture)
un_point_par_classe(Rs0, Classe, Rs) :-
    findall((C-V)-R, ( member(R, Rs0), R = restriction(P, V, _, _), get_assoc(P, Classe, C) ), L0),
    sort(L0, L), group_pairs_by_key(L, G), findall(R, member(_-[R|_], G), Rs).

probleme_de_la_lecture(Citeur, Ids, Compatibles, Points, Retenues, Vars, IdsL, Cons) :-
    findall(var(P, L, Cat, Inv), member(pt(P, L, Cat, Inv, _), Points), Vars),
    findall(P, member(pt(P, _, _, _, _), Points), Pts),
    include({Pts}/[meme(P1, P2, _)]>>( ord_memberchk(P1, Pts), ord_memberchk(P2, Pts) ), Ids, IdsL),
    findall(identite(U, V, Prs),
            ( member(U-V, Retenues), memberchk(pt(U, _, _, _, LexU), Points), memberchk(pt(V, _, _, _, LexV), Points),
              call(Citeur, U, V, LexU, LexV, Prs) ),
            Identites),
    include({Pts}/[compatible(Y, Xs, _)]>>( ord_memberchk(Y, Pts), forall(member(X, Xs), ord_memberchk(X, Pts)) ),
            Compatibles, Compat),
    append(Identites, Compat, Cons).

% les valeurs possibles (et bot) d'un point dans les lectures d'une unité, parmi les concepts de U : l'union
possibles_de_l_unite(Rs, C, U, Poss) :-
    findall(V, ( member(R, Rs), point_de_classe(R, C, _, d(Vs, _, Rest)), possibles(U, Vs, Rest, Ps), member(V, Ps) ), L),
    sort(L, Poss).

% la valeur est possible dans une lecture au moins de l'unité
possible_dans_l_unite(Rs, C, V) :-
    member(R, Rs), point_de_classe(R, C, _, d(Vs, _, Rest)),
    ( ord_memberchk(V, Rest) -> true ; V \== bot, ord_memberchk(bot, Rest), \+ ord_memberchk(V, Vs) ), !.

univers(Rs, C, U) :-
    findall(V, ( member(R, Rs), point_de_classe(R, C, _, d(Vs, _, Rest)), ( member(V, Vs) ; member(V, Rest), V \== bot ) ), L),
    sort(L, U).

possibles(U, Vs, Rest, Ps) :-
    (   ord_memberchk(bot, Rest)
    ->  ord_subtract(U, Vs, Hors), ord_union(Rest, Hors, Ps)
    ;   Ps = Rest
    ).

% le point qui représente la classe dans la lecture, avec son domaine
point_de_classe(r(Reps, Doms, _, _, _, _, _), C, P, D) :- get_assoc(C, Reps, P), get_assoc(P, Doms, D).

% les contraintes et les prémisses qui retirent V au point de la classe C, dans toutes les lectures d'une unité (union)
retraits_de_l_unite(Rs, C, V, Cos, Keys) :-
    findall(Co-Ks-Pr, ( member(R, Rs), retrait_de_la_lecture(R, C, V, Co, Ks, Pr) ), L),
    findall(X, ( member(Co-_-_, L), member(X, Co) ), Cos0), sort(Cos0, Cos),
    findall(K, ( member(_-Ks-_, L), member(K, Ks) ), Ks0),
    findall(K, ( member(_-_-Pr, L), member(K, Pr) ), Ks1),
    append(Ks0, Ks1, Ks2), sort(Ks2, Keys0),
    findall(F, ( member(R, Rs), R = r(_, _, _, F, _, _, _) ), Fs0), append(Fs0, Fs1), sort(Fs1, Fonds),
    findall(K-F, ( member(K, Keys0), memberchk(K-F, Fonds) ), Keys),
    ( same_length(Keys, Keys0) -> true ; domain_error(un_fondement_par_premisse, Keys0) ).

% dans une lecture : la valeur est dans l'inventaire (ou ⊥) : ses retraits ; sinon : les faits de l'inventaire et, s'il est
% ouvert, le retrait de ⊥ et, pour une valeur écrite à la place de ⊥, son propre retrait ; la valeur ne doit pas y être possible
retrait_de_la_lecture(R, C, V, Cos, Cles, PrInv) :-
    R = r(_, _, Exc, _, _, _, Points),
    point_de_classe(R, C, P, d(Vs, Inv, Rest)),
    (   V == bot -> Dans = ( Inv == ouvert ) ; Dans = ord_memberchk(V, Vs) ),
    (   call(Dans)
    ->  exclusions_du_point(Exc, P, V, Cos, Cles), PrInv = [],
        ( Cos \== [] -> true ; domain_error(valeur_retiree_dans_chaque_lecture, P-V) )
    ;   memberchk(pt(P, _, _, inventaire(_, _, Prs), _), Points), pairs_keys(Prs, PrInv),
        (   Inv == ouvert
        ->  ( ( ord_memberchk(bot, Rest) ; ord_memberchk(V, Rest) ) -> domain_error(valeur_retiree_dans_chaque_lecture, P-V) ; true ),
            exclusions_du_point(Exc, P, bot, Cos1, Cles1), exclusions_du_point(Exc, P, V, Cos2, Cles2),
            ord_union(Cos1, Cos2, Cos), ord_union(Cles1, Cles2, Cles)
        ;   Cos = [], Cles = []
        )
    ).

exclusions_du_point(Exc, P, V, Cos, Cles) :-
    ( get_assoc(P-V, Exc, L) -> true ; L = [] ),
    findall(Co0, ( member(Co-_, L), membres_de_contrainte(Co, Co0) ), Cos0), sort(Cos0, Cos),
    findall(K, ( member(_-Ks, L), member(K, Ks) ), Ks0), sort(Ks0, Cles).

membres_de_contrainte(lectures(Cs), C) :- !, member(C, Cs).
membres_de_contrainte(C, C).

contrainte_commune([C], C) :- !.
contrainte_commune(Cs, lectures(Cs)) :- Cs \== [].

% --- les domaines ---------------------------------------------------------------------------------------------------------------

% Finals : [C-fin(DomaineInitial, Inventaire, Restant, Valeurs des inventaires)]
domaines_des_classes(Par, Membres, Finals) :-
    maplist(domaine_de_la_classe(Par), Membres, Finals).

domaine_de_la_classe(Par, C-_, C-fin(DI, Inv, Rest, Vinv)) :-
    findall(Vs-I, ( member(sigma(_, Res, _), Par), member(_-Rs, Res), member(R, Rs), point_de_classe(R, C, _, d(Vs, I, _)) ),
            Ds),
    findall(V, ( member(Vs-_, Ds), member(V, Vs) ), V0), sort(V0, Vinv),
    (   memberchk(_-ouvert, Ds) -> Inv = ouvert, append(Vinv, [bot], DI)
    ;   findall(F, member(_-clos(F), Ds), Fs0), sort(Fs0, [F1|_]), Inv = clos(F1), DI = Vinv
    ),
    findall(X, ( member(sigma(_, Res, _), Par), member(_-Rs, Res), univers(Rs, C, U0), member(X, U0) ), U1), sort(U1, U),
    findall(V, ( member(S, Par), possibles_du_choix(S, C, U, Poss), member(V, Poss) ), R0), sort(R0, R1),
    (   ord_memberchk(bot, R1) -> ord_del_element(R1, bot, R2), ord_intersection(R2, Vinv, R3), append(R3, [bot], Rest)
    ;   Rest = R1
    ).

% les valeurs possibles d'une classe sous un choix partagé : l'intersection, sur les unités, de l'union sur leurs lectures,
% moins les valeurs restreintes
possibles_du_choix(sigma(_, Res, Restr), C, U, Poss) :-
    findall(P, ( member(_-Rs, Res), once(( member(R, Rs), point_de_classe(R, C, _, _) )),
                 possibles_de_l_unite(Rs, C, U, P) ), [P1|Ps]),
    foldl([X, A0, A1]>>ord_intersection(A0, X, A1), Ps, P1, P2),
    findall(V, member(rs(C, V, _, _), Restr), Vs0), sort(Vs0, Vs),
    ord_subtract(P2, Vs, Poss).

etat([], _, vide) :- !.
etat([V], _, fixe) :- V \== bot, !.
etat(_, non, inchange) :- !.
etat(_, oui, ouvert).

% --- les exclusions ------------------------------------------------------------------------------------------------------------

exclusions_de_la_famille(_, Ids, Membres, UnitesDe, Partagees, Par, Finals, Exclusions, Appuis, Citees) :-
    findall(P-Pr, ( member(meme(P, _, Prs), Ids), member(Pr, Prs) ), F0), sort(F0, F1),
    group_pairs_by_key(F1, Fg), list_to_assoc(Fg, Fus),
    findall(e(C, V, Cos, Keys),
            ( member(C-fin(DI, _, R, _), Finals), member(V, DI), \+ memberchk(V, R),
              retraits_de_la_classe(Par, UnitesDe, Partagees, C, V, Cos, Keys) ),
            Es),
    findall(exclusion(P, V, Co, Cles)-K,
            ( member(e(C, V, Cos, Keys), Es), contrainte_commune(Cos, Co), memberchk(C-Ms, Membres), member(P, Ms),
              ( get_assoc(P, Fus, Prs) -> true ; Prs = [] ),
              pairs_keys(Prs, Kp), pairs_keys(Keys, Kk), append(Kp, Kk, Ks0), sort(Ks0, Cles),
              ( member(K, Prs) ; member(K, Keys) ) ),
            L0),
    findall(E, member(E-_, L0), E0), sort(E0, Exclusions),
    findall(K, member(_-(K-_), L0), C0), sort(C0, Citees),
    findall(appui(P, V, Co, N),
            ( member(e(C, V, Cos, _), Es), contrainte_commune(Cos, Co), memberchk(C-Ms, Membres), member(P, Ms),
              appui_minimal(Par, P, V, Co, N) ),
            A0),
    sort(A0, Appuis).

appui_minimal(Par, P, V, Co, N) :-
    findall(N0, ( member(sigma(_, Res, _), Par), member(_-Rs, Res), member(r(_, _, _, _, _, A, _), Rs),
                  member(appui(P, V, Co, N0), A) ), Ns),
    min_list(Ns, N).

% sous chaque choix partagé : la restriction consignée d'un point partagé, sinon les retraits de la première unité (ordre
% standard) dont aucune lecture ne garde la valeur possible
retraits_de_la_classe(Par, UnitesDe, Partagees, C, V, Cos, Keys) :-
    get_assoc(C, UnitesDe, Ids),
    findall(Co-Ks,
            ( member(sigma(_, Res, Restr), Par),
              (   memberchk(C, Partagees), member(rs(C, V, Co, Ks), Restr) -> true
              ;   member(Id, Ids), memberchk(Id-Rs, Res), \+ possible_dans_l_unite(Rs, C, V)
              ->  retraits_de_l_unite(Rs, C, V, Co, Ks)
              ;   domain_error(valeur_retiree_sous_chaque_choix, C-V)
              ) ),
            L),
    findall(X, ( member(Co-_, L), member(X, Co) ), Cos0), sort(Cos0, Cos),
    findall(X, ( member(_-Ks, L), member(X, Ks) ), Ks0), sort(Ks0, Keys),
    ( Cos \== [] -> true ; domain_error(exclusion_sans_contrainte, C-V) ).

% --- les clôtures et les fondements --------------------------------------------------------------------------------------------

clotures_de_la_famille(Par, Cl) :-
    findall(exhaustif(S)-F,
            ( member(sigma(_, Res, _), Par), member(_-Rs, Res), member(r(_, _, _, _, _, _, Points), Rs),
              member(pt(_, _, _, inventaire(_, clos(_), Prs), _), Points), member(exhaustif(S)-F, Prs) ),
            Cl0),
    sort(Cl0, Cl).

fonds_de_la_famille(Par, Fonds) :-
    findall(F, ( member(sigma(_, Res, _), Par), member(_-Rs, Res), member(r(_, _, _, F, _, _, _), Rs) ), Fs0),
    append(Fs0, Fs1), sort(Fs1, Fs),
    pairs_keys(Fs, Ks), sort(Ks, Ku),
    ( same_length(Ks, Ku) -> list_to_assoc(Fs, Fonds) ; un_fondement_par_premisse(Fs) ).

% --- les composantes, les contradictions et les témoins --------------------------------------------------------------------

% Composantes : [R-[C]] : les classes liées par une arête retenue ou une contrainte compatible dans au moins une lecture
composantes_de_la_famille(Unites, Classe, Membres, Composantes) :-
    pairs_keys(Membres, Cs),
    findall(A-B,
            ( member(u(_, Ls, _, Compat, _), Unites),
              ( member(lecture(_, _, Ret, _), Ls), member(U-V, Ret), get_assoc(U, Classe, A), get_assoc(V, Classe, B)
              ; member(compatible(Y, Xs, _), Compat), member(X, Xs), get_assoc(Y, Classe, A), get_assoc(X, Classe, B) ) ),
            Es0),
    sort(Es0, Es),
    pairs_keys_values(Init, Cs, Cs), list_to_assoc(Init, A0),
    foldl([A-B, Am, An]>>unir(A, B, Am, An), Es, A0, A1),
    findall(R-C, ( member(C, Cs), racine(A1, C, R) ), L0), sort(L0, L), group_pairs_by_key(L, Composantes).

contradictions_de_la_famille(_, Unites, Classe, Membres, Par, Finals, Contradictions, Citees, Composantes) :-
    composantes_de_la_famille(Unites, Classe, Membres, Composantes),
    findall(Cos-Keys-Fonds-R,
            ( member(R-Cs, Composantes), une_classe_vide(Cs, Finals),
              findall(Co-Ks-F, ( member(sigma(_, Res, _), Par), member(_-Rs, Res), member(r(_, _, _, F, Cds, _, _), Rs),
                                 member(contradiction(comp(Q), Co, Ks), Cds), get_assoc(Q, Classe, CQ), memberchk(CQ, Cs) ), L),
              findall(X, ( member(Co-_-_, L), member(X, Co) ), Cos0), sort(Cos0, Cos),
              findall(X, ( member(_-Ks-_, L), member(X, Ks) ), Ks0), sort(Ks0, Keys),
              findall(F, member(_-_-F, L), Fs), append(Fs, Fonds),
              ( L \== [] -> true ; domain_error(contradiction_d_un_domaine_vide, R) ) ),
            Cd),
    findall(contradiction(comp(R), Cos, Keys), member(Cos-Keys-_-R, Cd), Contradictions0), sort(Contradictions0, Contradictions),
    findall(K, ( member(_-Keys-_-_, Cd), member(K, Keys) ), C0), sort(C0, Citees).

une_classe_vide(Cs, Finals) :- member(C, Cs), memberchk(C-fin(_, _, [], _), Finals), !.

% un témoin par composante sans domaine vide : une lecture jointe (la première, dans l'ordre des choix puis des rangs de
% lecture, où la composante n'est pas contradictoire), résolue d'un bloc
temoins_de_la_famille(Disj, Unites, Sigmas, Classe, Membres, Finals, Composantes, Temoins) :-
    findall(R-Ps,
            ( member(R-Cs, Composantes), \+ une_classe_vide(Cs, Finals),
              findall(P, ( member(C, Cs), memberchk(C-Ms, Membres), member(P, Ms) ), Ps0), sort(Ps0, Ps) ),
            AFaire),
    nombre_de_rangs(Unites, Sigmas, K),
    findall(Sigma-I, ( member(Sigma, Sigmas), between(1, K, I) ), Candidats),
    temoigner(Candidats, Disj, Unites, Classe, Finals, AFaire, Temoins).

nombre_de_rangs(Unites, Sigmas, K) :-
    findall(N, ( member(S, Sigmas), member(u(_, Ls, _, _, _), Unites), lectures_de_sigma(Ls, S, Ch), length(Ch, N) ), Ns),
    max_list(Ns, K).

temoigner(_, _, _, _, _, [], []) :- !.
temoigner([], _, _, _, _, Reste, _) :- pairs_keys(Reste, Rs), domain_error(composante_avec_un_temoin, Rs).
temoigner([Sigma-I|Candidats], Disj, Unites, Classe, Finals, AFaire, Temoins) :-
    findall(V-Id-C-Ct-Cp,
            ( member(u(Id, Ls, Ids, Compat, Citeur), Unites), lectures_de_sigma(Ls, Sigma, Ch), length(Ch, N),
              J is min(I, N), nth1(J, Ch, lecture(_, Points, Retenues, _)),
              probleme_de_la_lecture(Citeur, Ids, Compat, Points, Retenues, V, C, Ct), Cp = Points ),
            Morceaux),
    findall(X, ( member(Vs-_-_-_-_, Morceaux), member(X, Vs) ), V0), sort(V0, Vars),
    findall(X, ( member(_-_-Cs-_-_, Morceaux), member(X, Cs) ), I0), sort(I0, IdsJ),
    findall(X, ( member(_-_-_-Cts-_, Morceaux), member(X, Cts) ), C0), sort(C0, Cons),
    typage_contraintes:resoudre(typage_lectures:probleme(typage_lectures, [], Vars, IdsJ, Cons, Disj),
                                resultat(_, _, Ts, _, _, _)),
    findall(PV, ( member(temoin(_, A), Ts), member(PV, A) ), PVs0), sort(PVs0, PVs),
    list_to_assoc(PVs, Aff),
    partition({Aff}/[_-Ps]>>forall(member(P, Ps), get_assoc(P, Aff, _)), AFaire, Faites, Reste),
    maplist(temoin_de_la_composante(Classe, Finals, Aff), Faites, T1),
    temoigner(Candidats, Disj, Unites, Classe, Finals, Reste, T2),
    append(T1, T2, Temoins).

temoin_de_la_composante(Classe, Finals, Aff, R-Ps, temoin(comp(R), A)) :-
    maplist({Classe, Finals, Aff}/[P, P-V]>>(
                get_assoc(P, Aff, V0), get_assoc(P, Classe, C), memberchk(C-fin(_, _, Rest, Vinv), Finals),
                ( V0 \== bot, ord_memberchk(bot, Rest), \+ ord_memberchk(V0, Vinv) -> V = bot ; V = V0 ),
                ( memberchk(V, Rest) -> true ; domain_error(temoin_dans_le_domaine, P-V-Rest) ) ),
            Ps, A).
