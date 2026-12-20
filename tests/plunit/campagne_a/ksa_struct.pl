:- encoding(utf8).
/*  Campagne A, lot A2 : l'analyse STRUCTURELLE d'un cas de la couche I (SPEC_CAMPAGNE_A.md, § 2.2, § 3.1).

    Ce module ne lit jamais le noyau : il calcule, sur les seules marques de K, le graphe et la requête, ce que la construction du cas
    déclare :
      ksa_conflits(+Marques, -Conflits)          les conflits F-2 (§ 2.2) : conflit(U, V, direct | chemin), (U, V) l'arête d'alias non certaine
                                                 réfutée (les classes d'alias certains de U et de V sont séparées par un distincts certain) ;
                                                 `direct` : isolé (dans K privé de l'arête, la composante d'alias quelconques de U est la classe
                                                 d'alias certains de U, de même pour V) ; `chemin` sinon
      ksa_invalidite(+Mode, +Marques, -Violations)   les préconditions violées d'après la structure : inv_k5(I1,I2), inv_x1(L,Cle,I),
                                                 fondement_absent(F), fondement_multiple(F) (la liste vide : K valide dans ce mode)
      ksa_bornes(+Marques, +LT, +LQ, +Graphe, +Requete, -Depassements)   les bornes du fragment d'O2 (§ 3.1)
      ksa_flags(+Famille, +Marques, +LT, +LQ, +Graphe, +Requete, -Flags)  les mécanismes présents dans le cas (atomes triés)
      ksa_mecanismes_vises(+Famille, -Flags)     les mécanismes que la famille doit déclencher dans ≥ 5 % de ses cas (§ 3.1)
      ksa_chemin_refute_restant(+Marques)        K⁻ (K sans les arêtes réfutées) garde un chemin d'alias entre deux classes certainement distinctes :
                                                 les formes X1 (aucune arête réfutée : K = K⁻) et X2 (à côté d'une arête réfutée) de la revue du 20/12,
                                                 que la garde C_E ne couvre pas (L-INC6, limite déclarée)
      ksa_verite_vide_structurelle(+Marques, +LT, +Graphe)   aucun monde admissible (Adm vide : K et graphe, jamais la requête), lu sur les seuls faits
                                                 certains (la lecture d'O2 : un alias non certain n'est pas une contrainte)

    La COUVERTURE d'une famille est la part des cas tirés qui portent chaque mécanisme visé : elle ne dépend d'aucune sortie du noyau
    (§ 3.1 : « jamais d'après les sorties du noyau »). Ce sont donc des mécanismes STRUCTURELS : « un conflit F-2 existe » est exact ;
    « INC-6 qui mord » est approché par la structure qui le permet (deux atomes nom sur des variables distinctes dont les candidats sont
    liés par un alias quelconque ou par une même classe d'alias certains, avec un distincts demandé) ; « une combinaison nulle existe »
    est évalué par un calcul propre à ce module, restreint au motif de F9 (une entité, les appuis par clé, R1 sous clôture certaine). Le
    nombre de cas où le noyau CHANGE de statut ou rend une incomplétude est une mesure du lot A7, pas une couverture de générateur.  */
:- module(ksa_struct, [ ksa_conflits/2, ksa_invalidite/3, ksa_bornes/6, ksa_bornes_famille/7, ksa_flags/7, ksa_mecanismes_vises/2,
                        ksa_classe_certaine/3, ksa_dom/4, ksa_etat_cloture/4, ksa_atomes_requete/2, ksa_cle_nom_graphe/2,
                        ksa_chemin_refute_restant/1, ksa_verite_vide_structurelle/3 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(aggregate)).
:- use_module(library(ordsets)).
:- use_module(ksa_k).

% =====================================================================================================================
% Les outils : alias, classes, domaines, clôtures
% =====================================================================================================================

paires_alias(Vis, Certains, Tous) :-
    findall(U-V, ( member(M, Vis), ksa_marque_fait(M, alias(U, V)), M \= sans_fondement(_), M \= multi_fondement(_, _) ), Tous0),
    findall(U-V, ( member(M, Vis), ksa_certaine(M), ksa_marque_fait(M, alias(U, V)) ), Certains0),
    sort(Tous0, Tous), sort(Certains0, Certains).

% la classe de X : les noeuds joignables par les paires (non orientées), X compris, triés
ksa_classe_certaine(Paires, X, Classe) :- bfs(Paires, [X], [X], Classe0), sort(Classe0, Classe).
bfs(_, [], Vus, Vus) :- !.
bfs(Ps, [Y|Fr], Vus, R) :-
    findall(Z, ( member(P, Ps), ( P = Y-Z ; P = Z-Y ), \+ memberchk(Z, Vus) ), Ns0), sort(Ns0, Ns),
    append(Vus, Ns, Vus1), append(Fr, Ns, Fr1),
    bfs(Ps, Fr1, Vus1, R).

% ksa_dom(+Vis, +L, +Cle, -Individus) : les individus des designe visibles (tout fondement), triés
ksa_dom(Vis, L, C, Is) :-
    findall(I, ( member(M, Vis), ksa_marque_fait(M, designe(L, C, I)) ), Is0), sort(Is0, Is).

% l'état de la clôture de (L, Cle) : absente | attestee | postulee | proposee | contestee (la plus forte s'il y en a plusieurs)
ksa_etat_cloture(Vis, L, C, Etat) :-
    findall(E, ( member(M, Vis), ksa_marque_fait(M, exhaustif(designe(L, C))), etat_de(M, E) ), Es),
    (   memberchk(attestee, Es) -> Etat = attestee
    ;   memberchk(postulee, Es) -> Etat = postulee
    ;   memberchk(proposee, Es) -> Etat = proposee
    ;   memberchk(contestee, Es) -> Etat = contestee
    ;   Etat = absente ).
etat_de(att(_, _), attestee).
etat_de(post(_, _, _), postulee).
etat_de(prop(_, _), proposee).
etat_de(cont(_, _), contestee).
etat_de(sans_fondement(_), absente).
etat_de(multi_fondement(_, _), absente).

cloture_certaine(Etat) :- memberchk(Etat, [attestee, postulee]).

distincts_certains(Vis, Ds) :-
    findall(A-B, ( member(M, Vis), ksa_certaine(M), ksa_marque_fait(M, distincts(A, B, _)) ), Ds0), sort(Ds0, Ds).

% une clé de nom du graphe : (Id, Entité, Nom, Clé)
ksa_cle_nom_graphe(Graphe, nm(Id, E, Nom, Cle)) :-
    member(nom(Id, E, Nom, _), Graphe), ksa_k:ksa_cle_de_nom(Nom, Cle).

% les atomes feuilles d'une requête
ksa_atomes_requete(requete(_, F), As) :- feuilles(F, As).
feuilles(et(Fs), As) :- !, maplist(feuilles, Fs, Ass), append(Ass, As).
feuilles(ou(Fs), As) :- !, maplist(feuilles, Fs, Ass), append(Ass, As).
feuilles(A, [A]).

atomes_nom(R, As) :- ksa_atomes_requete(R, A0), include([A]>>( A = nom(_, _) ), A0, As).

% =====================================================================================================================
% F-2 : les conflits
% =====================================================================================================================

ksa_conflits(Marques, Conflits) :-
    ksa_visibles(complet, Marques, Vis),
    paires_alias(Vis, Certains, _),
    distincts_certains(Vis, Ds),
    findall(c(U, V, M), ( member(M, Vis), \+ ksa_certaine(M), M \= sans_fondement(_), M \= multi_fondement(_, _),
                          ksa_marque_fait(M, alias(U, V)) ), Aretes),
    findall(conflit(U, V, T),
            ( member(c(U, V, M), Aretes),
              ksa_classe_certaine(Certains, U, CU), ksa_classe_certaine(Certains, V, CV),
              CU \== CV, separees(Ds, CU, CV),
              sans_marque(Vis, M, Vis1), paires_alias(Vis1, _, Tous1),
              ksa_classe_certaine(Tous1, U, KU), ksa_classe_certaine(Tous1, V, KV),
              (   KU == CU, KV == CV -> T = direct ; T = chemin ) ),
            Conflits0),
    sort(Conflits0, Conflits).

sans_marque([], _, []).
sans_marque([X|Xs], M, Ys) :- ( X == M -> Ys = Ys1 ; Ys = [X|Ys1] ), sans_marque(Xs, M, Ys1).

separees(Ds, CU, CV) :-
    member(A-B, Ds), ( memberchk(A, CU), memberchk(B, CV) ; memberchk(B, CU), memberchk(A, CV) ), !.

% Un chemin réfuté qui reste dans K⁻ : K⁻ = K sans les arêtes d'alias non certaines réfutées (les conflits ci-dessus) ; il reste un chemin d'alias
% (certains ou non) entre deux classes d'alias certains que séparent un distincts certain. Sans arête réfutée (conflits = []), K = K⁻ : c'est la forme X1
% de la revue du 20/12 (p ~ m ~ q, distincts(p, q)) ; avec une arête réfutée à côté, la forme X2.
ksa_chemin_refute_restant(Marques) :-
    ksa_visibles(complet, Marques, Vis),
    ksa_conflits(Marques, Cs),
    paires_alias(Vis, _, Tous),
    findall(U-V, member(conflit(U, V, _), Cs), Retires),
    findall(A-B, ( member(A-B, Tous), \+ arete_retiree(Retires, A, B) ), Reste),
    distincts_certains(Vis, Ds),
    member(A1-B1, Ds), ksa_classe_certaine(Reste, A1, Comp), memberchk(B1, Comp), !.
arete_retiree(Retires, A, B) :- ( memberchk(A-B, Retires) ; memberchk(B-A, Retires) ), !.

% La vérité vide lue sur la structure : Adm_Π(V, G) est vide, ce qui ne dépend que de K et du graphe (jamais de la requête). Lecture d'O2 : un alias non certain est une
% proposition sans contrainte ; seuls les faits certains contraignent les mondes (les classes d'alias certains sont des personnes, un distincts certain en sépare
% deux). Le graphe est celui de F8i : deux entités e1 et e2 distinctes (distinct(e1, e2)), chacune nommée par une ou plusieurs clés closes certainement. Une entité
% est portée par une personne qui porte chacune de ses clés, c'est-à-dire contient un individu (c) de chaque clé ; les personnes de e1 et de e2 sont distinctes. Adm est
% vide si aucun choix de candidats ne convient : pour chaque entité, les classes choisies ne sont séparées deux à deux par aucun distincts certain (elles fusionnent
% en une personne), et les classes de e1 et celles de e2 n'ont aucune classe commune (sinon la même personne porte les deux entités). Échoue pour tout autre graphe
% (aucun mot n'est dit) et si une clé n'est pas close certainement (une personne hors du domaine peut alors la porter).
ksa_verite_vide_structurelle(Marques, LT, Graphe) :-
    ksa_visibles(complet, Marques, Vis),
    memberchk(distinct(E1, E2), Graphe), E1 \== E2,
    findall(E, member(entite(E, _, _), Graphe), Es), msort(Es, [_, _]),
    cles_de_entite(Graphe, E1, Ks1), cles_de_entite(Graphe, E2, Ks2), Ks1 \== [], Ks2 \== [],
    append(Ks1, Ks2, Ks),
    forall(member(K, Ks), ( ksa_etat_cloture(Vis, LT, K, Et), cloture_certaine(Et) )),
    paires_alias(Vis, Certains, _), distincts_certains(Vis, Ds),
    \+ (   choix_de_classes(Ks1, Vis, LT, Certains, Cl1), compatibles(Ds, Cl1),
           choix_de_classes(Ks2, Vis, LT, Certains, Cl2), compatibles(Ds, Cl2),
           \+ ( member(C, Cl1), memberchk(C, Cl2) ) ).

cles_de_entite(Graphe, E, Ks) :-
    findall(K, ( member(nom(_, E, Nom, _), Graphe), ksa_k:ksa_cle_de_nom(Nom, K) ), Ks0), sort(Ks0, Ks).
% un candidat par clé : sa classe d'alias certains
choix_de_classes([], _, _, _, []).
choix_de_classes([K|Ks], Vis, LT, Certains, [Cl|Cls]) :-
    ksa_dom(Vis, LT, K, D), member(I, D), ksa_classe_certaine(Certains, I, Cl),
    choix_de_classes(Ks, Vis, LT, Certains, Cls).
% aucune distinction certaine entre deux des classes choisies (elles forment une seule personne)
compatibles(Ds, Cls) :- \+ ( member(C1, Cls), member(C2, Cls), C1 @< C2, separees(Ds, C1, C2) ).

% =====================================================================================================================
% Les préconditions d'un K, d'après sa structure
% =====================================================================================================================

ksa_invalidite(Mode, Marques, Violations) :-
    ksa_visibles(Mode, Marques, Vis),
    findall(fondement_absent(F), member(sans_fondement(F), Vis), V1),
    findall(fondement_multiple(F), member(multi_fondement(F, _), Vis), V2),
    findall(fondement_multiple(F), ( member(M, Vis), M \= sans_fondement(_), M \= multi_fondement(_, _), ksa_marque_fait(M, F),
                                     aggregate_all(count, ( member(M2, Vis), M2 \= sans_fondement(_), M2 \= multi_fondement(_, _),
                                                            ksa_marque_fait(M2, F2), F2 == F ), N), N >= 2 ), V2b0),
    sort(V2b0, V2b),
    paires_alias(Vis, Certains, _),
    findall(inv_k5(A, B), ( member(M, Vis), ksa_certaine(M), ksa_marque_fait(M, distincts(A, B, _)),
                            ksa_classe_certaine(Certains, A, CA), memberchk(B, CA) ), V3a), sort(V3a, V3),
    findall(inv_x1(L, C, I), ( member(M, Vis), M = att(_, _), ksa_marque_fait(M, exhaustif(designe(L, C))),
                               member(M2, Vis), \+ ksa_certaine(M2), M2 \= sans_fondement(_), M2 \= multi_fondement(_, _),
                               ksa_marque_fait(M2, designe(L, C, I)) ), V4a), sort(V4a, V4),
    append([V3, V4, V1, V2, V2b], Vs0),
    sort(Vs0, Vs1), Violations = Vs1.

% =====================================================================================================================
% Les bornes du fragment d'O2
% =====================================================================================================================

ksa_bornes(Marques, LT, LQ, Graphe, Requete, Depassements) :-
    ksa_visibles(complet, Marques, Vis),
    findall(I, ( member(M, Vis), ksa_marque_fait(M, F), ids_du_fait(F, Is), member(I, Is) ), Ids0), sort(Ids0, Ids),
    findall(E, member(entite(E, _, _), Graphe), Es0), sort(Es0, Es),
    findall(C, ( member(M, Vis), ksa_marque_fait(M, F), cles_du_fait(F, Cs), member(C, Cs) ), Ck),
    findall(C, ( ksa_cle_nom_graphe(Graphe, nm(_, _, _, C)) ), Cg),
    findall(C, ( ksa_atomes_requete(Requete, As), member(nom(_, Ks), As), member(C, Ks) ), Cq),
    append([Ck, Cg, Cq], Cs0), sort(Cs0, Cles),
    findall(L, ( member(M, Vis), ksa_marque_fait(M, F), ksa_langue_du_fait(F, L), L \== toutes ), Ls0),
    sort([LT, LQ|Ls0], Langues),
    ksa_atomes_requete(Requete, Atomes), length(Atomes, NA),
    length(Ids, NI), length(Es, NE), length(Cles, NC), length(Langues, NL),
    findall(Dep, ( member(Nom-N-Max, [identifiants-NI-6, entites-NE-3, cles-NC-4, langues-NL-2, atomes_de_requete-NA-3]),
                   N > Max, Dep = depasse(Nom, N, Max) ), Depassements).
% Les bornes d'une famille. Toutes les familles ont les bornes ci-dessus, sauf une dérogation DÉCLARÉE : les requêtes de F8i au motif Q6
% (nom(x, A), nom(x, B), nom(y, C), distincts(x, y) : l'amendement du 20/12, § 2.5 et § 3.1) ont quatre feuilles, et la borne de § 3.1 en compte trois.
% L'amendement dit « bornes du fragment d'O2 inchangées » et impose ce motif : la dérogation (4 atomes pour F8i seulement) est celle de l'étude B5 (O2 appelé
% avec atomes_requete = 4) ; ksa_bornes/6 ne change pas. À confirmer par l'orchestrateur (rapport de tests_ce).
ksa_bornes_famille(Fam, Marques, LT, LQ, Graphe, Requete, Depassements) :-
    ksa_bornes(Marques, LT, LQ, Graphe, Requete, Dep0),
    (   Fam == f8i -> exclude([D]>>( D = depasse(atomes_de_requete, 4, 3) ), Dep0, Depassements )
    ;   Depassements = Dep0 ).

ids_du_fait(designe(_, _, I), [I]).
ids_du_fait(alias(A, B), [A, B]).
ids_du_fait(distincts(A, B, _), [A, B]).
cles_du_fait(designe(_, C, _), [C]).
cles_du_fait(exhaustif(designe(_, C)), [C]).

% =====================================================================================================================
% Les mécanismes présents, par famille
% =====================================================================================================================

ksa_mecanismes_vises(f1, [cloture_absente, cloture_attestee, cloture_postulee, cloture_proposee, cloture_contestee, lt_egal_lq, lt_diff_lq]).
ksa_mecanismes_vises(f2, [chaine_1, chaine_2, chaine_3, alias_postule, cloture_attestee, cloture_postulee, cloture_absente]).
ksa_mecanismes_vises(f3, [pas_propose, pas_conteste, graphe_nie, graphe_positif]).
ksa_mecanismes_vises(f4, [distinction_documentaire, distinction_postulee, distinction_aux_alias_pres, requete_meme, requete_distincts, requete_nom_seule]).
ksa_mecanismes_vises(f5, [homonymes, forme_diacritique, deux_entites_distinguees, cloture_certaine, cloture_absente, un_seul_individu_deux_entites]).
ksa_mecanismes_vises(f6, [designe_non_certain, homographe_interlangue]).
ksa_mecanismes_vises(f7, [cloture_attestee, cloture_postulee, cloture_mixte, designe_non_certain_sous_cloture_postulee,
                          requete_documentaire, postulat_faux_possible]).
ksa_mecanismes_vises(f8, [conflit_direct, conflit_chemin, conflit_conteste, inc6_alias_refute, inc6_identite_certaine, requete_inc5,
                          requete_d26, requete_nom_seule_avec_conflit, distincts_non_certain_contre_alias_certain, sans_conflit]).
ksa_mecanismes_vises(f8i, [conflit_direct, conflit_chemin, direct_par_pas_certain, individu_commun_non_vide, sans_conflit, requete_deux_variables,
                           requete_une_variable, seconde_entite_a_deux_individus, chemin_refute_sans_arete, chemin_refute_avec_arete, verite_vide]).
ksa_mecanismes_vises(f9, [combinaison_nulle_structurelle, echappatoire_par_la_cle, sans_cloture_certaine, cloture_postulee, motif_f26]).
ksa_mecanismes_vises(f10, [inv_k5, inv_x1, fondement_absent, fondement_multiple, deux_preconditions]).

ksa_flags(Fam, Marques, LT, LQ, Graphe, Requete, Flags) :-
    ksa_visibles(complet, Marques, Vis),
    findall(F, flag(Fam, Vis, Marques, LT, LQ, Graphe, Requete, F), Fs0),
    sort(Fs0, Flags).

:- discontiguous flag/8.
% --- les observations communes ---------------------------------------------------------------------------------------
premiere_cle_graphe(Graphe, Cle) :- ksa_cle_nom_graphe(Graphe, nm(_, _, _, Cle)), !.
premiere_cle_requete(Requete, Cle) :- atomes_nom(Requete, [nom(_, [Cle|_])|_]), !.

flag(_, _, _, LT, LQ, _, _, lt_egal_lq) :- LT == LQ.
flag(_, _, _, LT, LQ, _, _, lt_diff_lq) :- LT \== LQ.

% --- F1 --------------------------------------------------------------------------------------------------------------
flag(f1, Vis, _, LT, LQ, Graphe, Requete, F) :-
    premiere_cle_graphe(Graphe, Cn), premiere_cle_requete(Requete, Kq),
    (   ksa_etat_cloture(Vis, LT, Cn, E), atom_concat(cloture_, E, F)
    ;   ksa_dom(Vis, LQ, Kq, []), F = cle_requete_inconnue ).

% --- F2 --------------------------------------------------------------------------------------------------------------
flag(f2, Vis, _, LT, LQ, Graphe, Requete, F) :-
    premiere_cle_graphe(Graphe, Cn), premiere_cle_requete(Requete, Kq),
    (   ksa_etat_cloture(Vis, LT, Cn, E), memberchk(E, [attestee, postulee, absente]), atom_concat(cloture_, E, F)
    ;   ksa_dom(Vis, LT, Cn, D1), ksa_dom(Vis, LQ, Kq, D2), paires_alias(Vis, Certains, _),
        distance_min(Certains, D1, D2, N), N >= 1, N =< 3, atom_concat(chaine_, N, F)
    ;   member(post(_, alias(_, _), _), Vis), F = alias_postule ).

% la plus courte chaîne (en pas) entre un individu de D1 et un de D2 par les paires (non orientées)
distance_min(Ps, D1, D2, N) :-
    findall(K, ( member(A, D1), member(B, D2), dist(Ps, A, B, K) ), Ks), Ks \== [], min_list(Ks, N).
dist(Ps, A, B, K) :- dist_(Ps, [A-0], [A], B, K).
dist_(_, [X-K|_], _, B, K) :- X == B, !.
dist_(Ps, [X-K|Fr], Vus, B, R) :-
    findall(Z, ( member(P, Ps), ( P = X-Z ; P = Z-X ), \+ memberchk(Z, Vus) ), Zs0), sort(Zs0, Zs),
    K1 is K + 1,
    findall(Z-K1, member(Z, Zs), Nouveaux),
    append(Vus, Zs, Vus1), append(Fr, Nouveaux, Fr1),
    dist_(Ps, Fr1, Vus1, B, R).

% --- F3 --------------------------------------------------------------------------------------------------------------
flag(f3, Vis, _, _, _, Graphe, _, F) :-
    (   member(prop(alias(_, _), _), Vis), F = pas_propose
    ;   member(cont(alias(_, _), _), Vis), F = pas_conteste
    ;   member(neg(_), Graphe), F = graphe_nie
    ;   \+ member(neg(_), Graphe), F = graphe_positif ).

% --- F4 --------------------------------------------------------------------------------------------------------------
flag(f4, Vis, _, LT, _, Graphe, Requete, F) :-
    (   atomes_requete_types(Requete, Ts), memberchk(meme, Ts), F = requete_meme
    ;   atomes_requete_types(Requete, Ts), memberchk(distincts, Ts), F = requete_distincts
    ;   atomes_requete_types(Requete, Ts), \+ memberchk(meme, Ts), \+ memberchk(distincts, Ts), F = requete_nom_seule
    ;   member(prop(distincts(_, _, _), _), Vis), F = distinction_non_certaine
    ;   distinction_documentaire(Vis, LT, Graphe, Post, Alias),
        (   F = distinction_documentaire
        ;   Post == oui, F = distinction_postulee
        ;   Alias == oui, F = distinction_aux_alias_pres ) ).

atomes_requete_types(R, Ts) :- ksa_atomes_requete(R, As), findall(T, ( member(A, As), functor(A, T, _) ), Ts).

% la distinction documentaire de deux noms du graphe : deux entités, clés closes certainement, chaque couple de candidats séparé
distinction_documentaire(Vis, LT, Graphe, Post, Alias) :-
    ksa_cle_nom_graphe(Graphe, nm(_, E1, _, C1)), ksa_cle_nom_graphe(Graphe, nm(_, E2, _, C2)), E1 @< E2,
    ksa_etat_cloture(Vis, LT, C1, S1), cloture_certaine(S1), ksa_etat_cloture(Vis, LT, C2, S2), cloture_certaine(S2),
    ksa_dom(Vis, LT, C1, D1), ksa_dom(Vis, LT, C2, D2), D1 \== [], D2 \== [],
    paires_alias(Vis, Certains, _), distincts_certains(Vis, Ds),
    forall(( member(I, D1), member(J, D2) ),
           ( ksa_classe_certaine(Certains, I, CI), ksa_classe_certaine(Certains, J, CJ), separees(Ds, CI, CJ) )),
    (   member(post(_, distincts(_, _, _), _), Vis) -> Post = oui ; Post = non ),
    (   member(att(alias(_, _), _), Vis) -> Alias = oui ; member(post(_, alias(_, _), _), Vis) -> Alias = oui ; Alias = non ).

% --- F5 --------------------------------------------------------------------------------------------------------------
flag(f5, Vis, _, LT, _, Graphe, _, F) :-
    premiere_cle_graphe(Graphe, Cn),
    (   ksa_dom(Vis, LT, Cn, Is), length(Is, N), N >= 2, F = homonymes
    ;   member(nom(_, _, Nom, _), Graphe), atom_codes(Nom, Cs), member(C, Cs), C > 127, F = forme_diacritique
    ;   member(distinct(_, _), Graphe), F = deux_entites_distinguees
    ;   ksa_etat_cloture(Vis, LT, Cn, E), cloture_certaine(E), F = cloture_certaine
    ;   ksa_etat_cloture(Vis, LT, Cn, absente), F = cloture_absente
    ;   ksa_etat_cloture(Vis, LT, Cn, E2), cloture_certaine(E2), ksa_dom(Vis, LT, Cn, [_]), member(distinct(_, _), Graphe),
        F = un_seul_individu_deux_entites ).

% --- F6 --------------------------------------------------------------------------------------------------------------
flag(f6, Vis, _, _, _, _, _, F) :-
    (   member(M, Vis), \+ ksa_certaine(M), ksa_marque_fait(M, designe(_, _, _)), F = designe_non_certain
    ;   ksa_marque_fait_vis(Vis, designe(fr, C, I1)), ksa_marque_fait_vis(Vis, designe(en, C, I2)), I1 \== I2,
        paires_alias(Vis, Certains, _), ksa_classe_certaine(Certains, I1, CI), \+ memberchk(I2, CI), F = homographe_interlangue
    ).
ksa_marque_fait_vis(Vis, F) :- member(M, Vis), ksa_marque_fait(M, F).

% --- F7 --------------------------------------------------------------------------------------------------------------
flag(f7, Vis, _, _, _, _, Requete, F) :-
    findall(E, ( member(M, Vis), ksa_marque_fait(M, exhaustif(designe(_, _))), etat_de(M, E) ), Es),
    (   memberchk(attestee, Es), F = cloture_attestee
    ;   memberchk(postulee, Es), F = cloture_postulee
    ;   memberchk(postulee, Es), F = postulat_faux_possible
    ;   memberchk(attestee, Es), memberchk(postulee, Es), F = cloture_mixte
    ;   member(M, Vis), \+ ksa_certaine(M), ksa_marque_fait(M, designe(L, C, _)), ksa_etat_cloture(Vis, L, C, postulee),
        F = designe_non_certain_sous_cloture_postulee
    ;   atomes_requete_types(Requete, Ts), ( memberchk(distincts, Ts) ; memberchk(meme, Ts) ), F = requete_documentaire ).

% --- F8 --------------------------------------------------------------------------------------------------------------
flag(f8, Vis, Marques, LT, _, Graphe, Requete, F) :-
    ksa_conflits(Marques, Cs),
    (   Cs == [], F = sans_conflit
    ;   member(conflit(_, _, direct), Cs), F = conflit_direct
    ;   member(conflit(_, _, chemin), Cs), F = conflit_chemin
    ;   member(conflit(U, V, _), Cs), ( member(cont(alias(U, V), _), Vis) ; member(cont(alias(V, U), _), Vis) ), F = conflit_conteste
    ;   member(prop(distincts(A, B, _), _), Vis), member(att(alias(A, B), _), Vis), F = distincts_non_certain_contre_alias_certain
    ;   member(prop(distincts(A, B, _), _), Vis), member(post(_, alias(A, B), _), Vis), F = distincts_non_certain_contre_alias_certain
    ;   atomes_requete_types(Requete, Ts), memberchk(meme, Ts), F = requete_d26
    ;   atomes_requete_types(Requete, Ts), memberchk(distincts, Ts), F = requete_d26
    ;   Cs \== [], atomes_nom(Requete, [_]), ksa_atomes_requete(Requete, [_]), F = requete_nom_seule_avec_conflit
    ;   inc5_requete(Requete), F = requete_inc5
    ;   inc6_peut_mordre(Vis, LT, Graphe, Requete, Mode), F = Mode ).

inc5_requete(Requete) :-
    atomes_nom(Requete, As), append(_, [nom(X, _)|T], As), member(nom(Y, _), T), X == Y, !.

% INC-6 : deux atomes nom sur deux variables distinctes, un distincts demandé, deux entités ; les candidats des deux noms sont liés
inc6_peut_mordre(Vis, LT, Graphe, Requete, Mode) :-
    atomes_nom(Requete, [nom(X, _), nom(Y, _)|_]), X \== Y,
    atomes_requete_types(Requete, Ts), memberchk(distincts, Ts),
    findall(E, member(entite(E, _, _), Graphe), Es), Es = [_, _|_],
    ksa_cle_nom_graphe(Graphe, nm(_, E1, _, C1)), ksa_cle_nom_graphe(Graphe, nm(_, E2, _, C2)), E1 @< E2,
    ksa_dom(Vis, LT, C1, D1), ksa_dom(Vis, LT, C2, D2),
    paires_alias(Vis, Certains, Tous),
    member(I, D1), member(J, D2),
    ksa_classe_certaine(Certains, I, CI), ksa_classe_certaine(Certains, J, CJ),
    ksa_classe_certaine(Tous, I, KI),
    (   CI == CJ -> Mode = inc6_identite_certaine
    ;   memberchk(J, KI) -> Mode = inc6_alias_refute ), !.

% --- F8i (KSA-4) -----------------------------------------------------------------------------------------------------
% les mécanismes sont lus sur la structure du cas (jamais sur le noyau) : les conflits F-2, un alias non certain vers un individu en plus dans les deux clôtures
% (i_r : mondes non vides), un alias certain sur le côté d'un conflit direct, la forme de la requête, la seconde entité à deux individus
flag(f8i, Vis, Marques, LT, _, Graphe, Requete, F) :-
    ksa_conflits(Marques, Cs),
    (   Cs == [], F = sans_conflit
    ;   member(conflit(_, _, direct), Cs), F = conflit_direct
    ;   member(conflit(_, _, chemin), Cs), F = conflit_chemin
    ;   member(conflit(_, _, direct), Cs), member(att(alias(_, _), _), Vis), F = direct_par_pas_certain
    ;   ksa_cle_nom_graphe(Graphe, nm(_, _, _, CA)), ksa_cle_nom_graphe(Graphe, nm(_, _, _, CB)), CA @< CB,
        ksa_dom(Vis, LT, CA, DA), ksa_dom(Vis, LT, CB, DB), ord_intersection(DA, DB, Commun), Commun = [_, _|_], F = individu_commun_non_vide
    ;   atomes_nom(Requete, As), findall(X, member(nom(X, _), As), Xs0), sort(Xs0, Xs), Xs = [_, _|_], F = requete_deux_variables
    ;   atomes_nom(Requete, As2), findall(X, member(nom(X, _), As2), Xs1), sort(Xs1, [_]), F = requete_une_variable
    ;   member(entite(E2, _, _), Graphe), E2 \== e1, ksa_cle_nom_graphe(Graphe, nm(_, E2, _, C2)),
        ksa_dom(Vis, LT, C2, D2), D2 = [_, _|_], F = seconde_entite_a_deux_individus
    ;   Cs == [], ksa_chemin_refute_restant(Marques), F = chemin_refute_sans_arete
    ;   Cs \== [], ksa_chemin_refute_restant(Marques), F = chemin_refute_avec_arete
    ;   ksa_verite_vide_structurelle(Marques, LT, Graphe), F = verite_vide ).

% --- F9 --------------------------------------------------------------------------------------------------------------
flag(f9, Vis, _, LT, LQ, Graphe, Requete, F) :-
    atomes_nom(Requete, As),
    findall(E, ( member(M, Vis), ksa_marque_fait(M, exhaustif(designe(_, _))), ksa_certaine(M), E = c ), Cs),
    (   Cs == [], F = sans_cloture_certaine
    ;   member(post(_, exhaustif(designe(_, _)), _), Vis), F = cloture_postulee
    ;   echappatoire(Vis, LT, Graphe, As), F = echappatoire_par_la_cle
    ;   LT == LQ, combinaison_nulle(Vis, LT, Graphe, As), F = combinaison_nulle_structurelle
    ;   LT == LQ, combinaison_nulle(Vis, LT, Graphe, As), echappatoire(Vis, LT, Graphe, As), As = [_, _|_], F = motif_f26 ).

% un nom du graphe dont la clé figure dans un atome nom et dont la clôture n'est pas certaine
echappatoire(Vis, LT, Graphe, As) :-
    ksa_cle_nom_graphe(Graphe, nm(_, _, _, Cn)), member(nom(_, Ks), As), memberchk(Cn, Ks),
    ksa_etat_cloture(Vis, LT, Cn, E), \+ cloture_certaine(E), !.

% une combinaison nulle (restreinte au motif : une entité, appui par la clé même, clôture certaine, domaine non vide) : un appui par atome
% nom, tous les individus des domaines choisis dans une même classe d'alias certains
combinaison_nulle(Vis, LT, Graphe, As) :-
    As = [_|_],
    paires_alias(Vis, Certains, _),
    findall(Doms, atomes_appuis(Vis, LT, Graphe, As, Doms), Combs),
    member(Doms, Combs), append(Doms, Is), Is = [I0|_],
    ksa_classe_certaine(Certains, I0, C), forall(member(I, Is), memberchk(I, C)), !.
% atomes_appuis : une liste (un domaine par atome) pour chaque choix d'un appui
atomes_appuis(Vis, LT, Graphe, As, Doms) :- appuis_choix(As, Vis, LT, Graphe, Doms).
appuis_choix([], _, _, _, []).
appuis_choix([nom(_, Ks)|As], Vis, LT, Graphe, [D|Ds]) :-
    ksa_cle_nom_graphe(Graphe, nm(_, _, _, Cn)), memberchk(Cn, Ks),
    ksa_etat_cloture(Vis, LT, Cn, E), cloture_certaine(E), ksa_dom(Vis, LT, Cn, D), D \== [],
    appuis_choix(As, Vis, LT, Graphe, Ds).

% --- F10 -------------------------------------------------------------------------------------------------------------
flag(f10, _, Marques, _, _, _, _, F) :-
    ksa_invalidite(complet, Marques, Vs),
    (   member(inv_k5(_, _), Vs), F = inv_k5
    ;   member(inv_x1(_, _, _), Vs), F = inv_x1
    ;   member(fondement_absent(_), Vs), F = fondement_absent
    ;   member(fondement_multiple(_), Vs), F = fondement_multiple
    ;   member(inv_k5(_, _), Vs), member(inv_x1(_, _, _), Vs), F = deux_preconditions ).
