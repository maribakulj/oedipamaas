:- encoding(utf8).
/*  Le sens d'un mot de libellé fixé par l'arbre (docs/SENS_LIBELLE_PAR_L_ARBRE.md, § 2 ; voisinage N :
    docs/ETAPE2_SENS_LIBELLES.md, § 4.9.2), sur de petits K écrits à la main d'après la note. Aucun attendu n'est tiré d'une
    sortie du calcul.

    Le WordNet jouet (module jouet) :
      1 entity (noun.Tops, racine) ; 2 object (noun.Tops) sous 1 ; 9 racine sans noun.Tops
      10 animal sous 2 ; 11 bird sous 10 ; 12 crane (oiseau) sous 11 ; 13 stork sous 11 ; 60 sous 12 ; 61 sous 60
      50 wader sous 10 ; 51 heron sous 50 ; 52 purple heron sous 51 ; 53 sous 52
      20 artefact sous 2 ; 21 device sous 20 ; 22 crane (machine) sous 21 ; 31 flock, membre : bird (mm)
      40 person sous 1 ; 41 crane (personne) sous 40 ; 201 un verbe ; 301 à 303 des adjectifs  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- use_module(library(random)).
:- use_module(library(pairs)).
:- use_module('aide_typage_base', []).
:- use_module('../../oedipamaas/typage/voisinage').
:- use_module('../../oedipamaas/typage/sens_arbre').
:- use_module('../../oedipamaas/typage/sens_arbre_iconclass', []).
:- use_module('../../outils/typage/tirage_classes').

s(N, S) :- S is 100000000 + N.
l(Ns, Ss) :- maplist(s, Ns, Ss).
v(N, S) :- S is 200000000 + N.
a(N, S) :- S is 300000000 + N.

monde :-
    forall(member(P/A, [hyp/2, ins/2, mm/2, mp/2, ms/2, sim/2, lexfile/2]), ( dynamic(jouet:P/A), functor(T, P, A), retractall(jouet:T) )),
    forall(member(X-Y, [2-1, 10-2, 11-10, 12-11, 13-11, 60-12, 61-60, 50-10, 51-50, 52-51, 53-52, 20-2, 21-20, 22-21, 31-1,
                        40-1, 41-40]),
           ( s(X, Sx), s(Y, Sy), assertz(jouet:hyp(Sx, Sy)) )),
    forall(member(N, [1, 2]), ( s(N, S), assertz(jouet:lexfile(S, 'noun.Tops')) )),
    s(31, F), s(11, B), assertz(jouet:mm(F, B)),
    a(1, A1), a(2, A2), a(3, A3), assertz(jouet:sim(A1, A2)), assertz(jouet:sim(A1, A3)),
    typage_voisinage:indexer(jouet).

voisinage(v(typage_voisinage:soutenus, typage_voisinage:voisin, typage_voisinage:sommet)).

% un point du contexte à une lecture
c(Sorte, Source, Ns, c(Sorte, Source, [Ss])) :- l(Ns, Ss).

fixe(PointNs, Contexte, R) :-
    maplist([Ns, Ss]>>( Ns == absente -> Ss = absente ; l(Ns, Ss) ), PointNs, Lectures),
    voisinage(V), fixer(V, n, Lectures, Contexte, R).

n(S, T) :- s(S, Ss), s(T, Ts), voisin(Ss, Ts), voisin(Ts, Ss).
pas_n(S, T) :- s(S, Ss), s(T, Ts), \+ voisin(Ss, Ts), \+ voisin(Ts, Ss).

:- begin_tests(voisinage, [setup(monde)]).

test(reflexive) :- n(12, 12), n(1, 1).
test(n1_hyperonymie_transitive) :- n(61, 11), n(12, 1).
test(n2_soeurs) :- n(12, 13).
test(n3_membre) :- n(31, 11).
test(cousins_germains_voisins) :- n(12, 51).
test(cousins_issus_non_voisins) :- pas_n(61, 53).
test(sommet_jamais_pivot) :- pas_n(10, 20).            % animal et artefact : sœurs sous un synset de noun.Tops
test(sommets, [nondet]) :-
    s(1, E), sommet(E), s(2, O), sommet(O), s(9, R), sommet(R), s(10, A), \+ sommet(A).
test(categories_distinctes) :- s(12, N), v(1, V), \+ voisin(N, V).
test(adjectifs_meme_grappe, [nondet]) :- a(1, H), a(2, X), a(3, Y), voisin(H, X), voisin(X, H), voisin(X, Y).
test(ensemble_egale_paires) :-
    l([1, 2, 10, 11, 12, 13, 20, 21, 22, 31, 40, 41, 50, 51, 52, 53, 60, 61], Tous),
    set_random(seed(20261229)),
    forall(between(1, 200, _),
           ( random_member(S, Tous), random_subset_seeded(Tous, Ts),
             soutenus([S], Ts, R), ( ( member(T, Ts), voisin(S, T) ) -> R == [S] ; R == [] ) )).

:- end_tests(voisinage).

random_subset_seeded(Xs, Ys) :- include([_]>>( random(R), R < 0.2 ), Xs, Ys).

:- begin_tests(sens_arbre, [setup(monde)]).

test(fixe_et_temoins, [R == fixe(S12, [temoin(entete, bird, S11)], c(entete, bird))]) :-
    c(entete, bird, [11], C), s(12, S12), s(11, S11),
    fixe([[12, 22, 41]], [C], R).

% F1 : unicité
test(f1_aucun_soutien, [R == echec([f1], aucun_soutien)]) :- c(entete, x, [31], C), fixe([[22, 41]], [C], R).
test(f1_deux_sens, [R = echec([f1], plusieurs_sens(Ss))]) :-
    c(entete, x, [11], C1), c(soeur(m), y, [21], C2), l([12, 22], Ss), fixe([[12, 22, 41]], [C1, C2], R).
test(f1_aucun_score, [R = echec([f1], plusieurs_sens(_))]) :-
    % cinq supports pour un sens, un seul pour l'autre : aucune majorité ne décide
    findall(C, ( between(1, 5, I), c(soeur(I), i(I), [11], C) ), Cs), c(soeur(6), y, [21], C2),
    fixe([[12, 22]], [C2|Cs], R).
test(f1_une_lecture_du_contexte_soutient_un_autre_sens, [R = echec([f1], plusieurs_sens(_))]) :-
    c(entete, x, [11], C1), l([31], L1), l([21], L2), fixe([[12, 22]], [C1, c(soeur(m), y, [L1, L2])], R).
test(f1_soutien_dans_une_lecture_seulement, [R == echec([f1], soutien_dans_une_lecture_seulement)]) :-
    l([11], L1), l([9], L2),          % 9, racine isolée : la seconde lecture ne soutient aucun sens
    fixe([[12, 41]], [c(entete, x, [L1, L2])], R).
test(f1_chaque_lecture_soutenue, [R = fixe(_, _, _)]) :-
    l([11], L1), l([13], L2), fixe([[12, 41]], [c(entete, x, [L1, L2])], R).
test(f1_sens_absent_d_une_lecture_du_point, [R == echec([f1], sens_absent_d_une_lecture)]) :-
    c(entete, x, [11], C), fixe([[12, 41], [41]], [C], R).
test(f1_point_absorbe, [R == echec([f1], point_absorbe_par_un_compose)]) :-
    c(entete, x, [11], C), fixe([[12, 41], absente], [C], R).
test(f1_lecture_vide_du_point, [R == echec([f1], sens_absent_d_une_lecture)]) :-
    c(entete, x, [11], C), fixe([[12, 41], []], [C], R).
test(f1_lecture_vide_du_contexte, [R == echec([f1], soutien_dans_une_lecture_seulement)]) :-
    l([11], L1), fixe([[12, 41]], [c(entete, x, [L1, []])], R).

% F2 : un autre sens inventorié voisin de s* interdit la fixation (heron, cousin germain de la grue)
test(f2_voisin_du_sens, [R = echec([f2], voisins_du_sens(S12, [S51]))]) :-
    c(entete, x, [60], C), s(12, S12), s(51, S51), fixe([[12, 51]], [C], R).

% F3 : un témoin dans noun.Tops ne fixe pas à lui seul
test(f3_temoin_dans_h, [R = echec([f3], _)]) :-
    c(ascendant(a), x, [2], C), fixe([[12, 41]], [C], R).
test(f3_un_temoin_hors_h_suffit) :-
    c(ascendant(a), x, [2], C1), c(entete, y, [11], C2), s(12, S12), s(2, S2), s(11, S11),
    fixe([[12, 41]], [C1, C2], R),
    R = fixe(S12, T, c(entete, y)), sort(T, Ts),
    Ts == [temoin(entete, y, S11), temoin(ascendant(a), x, S2)].
% F1 peut pourtant être bloqué par un synset de H
test(un_sommet_bloque_par_f1, [R = echec([f1], plusieurs_sens(_))]) :-
    c(ascendant(a), x, [1], C1), c(entete, y, [11], C2), fixe([[12, 41]], [C1, C2], R).

% F4 : la catégorie de l'atome
test(f4_aucun_sens_de_la_categorie, [R == echec([f4], aucun_sens_de_la_categorie)]) :-
    voisinage(V), v(1, V1), c(entete, x, [11], C), fixer(V, n, [[V1]], [C], R).
test(f4_sens_d_une_autre_categorie_ecartes, [R == echec([f1], aucun_soutien)]) :-
    voisinage(V), v(1, V1), s(12, S12), s(41, S41),
    fixer(V, n, [[S12, S41, V1]], [c(entete, x, [[V1]])], R).
test(sans_inventaire, [R == echec([f1], sans_inventaire)]) :-
    c(entete, x, [11], C), fixe([[]], [C], R).

% F5 : ⊥ toujours gardé
test(bot_garde, [D == [S, bot]]) :- s(12, S), hypothese_de_branche(S, D).
test(bot_jamais_retire) :-
    c(entete, x, [11], C), fixe([[12, 22, 41]], [C], fixe(S, _, _)),
    hypothese_de_branche(S, D), memberchk(bot, D), length(D, 2).

% le résultat ne dépend ni de l'ordre du contexte ni de celui des sens
test(ordre_indifferent) :-
    c(entete, x, [11], C1), c(soeur(m), y, [13], C2), c(ascendant(a), z, [10], C3),
    s(12, S12), s(41, S41), voisinage(V),
    findall(R, ( permutation([C1, C2, C3], Cs), permutation([S12, S41], Ss), fixer(V, n, [Ss], Cs, R0),
                 ( R0 = fixe(S, T, _) -> R = fixe(S, T) ; R = R0 ) ),
            Rs),
    length(Rs, 12), sort(Rs, [_]).

test(contexte_vide, [R == echec([f1], aucun_soutien)]) :- fixe([[12, 41]], [], R).
test(lectures_requises, [throws(error(domain_error(lectures_non_vides, _), _))]) :-
    voisinage(V), fixer(V, n, [], [], _).
test(sorte_inconnue, [throws(error(domain_error(sorte_de_temoin, voisin), _))]) :-
    voisinage(V), s(12, S12), fixer(V, n, [[S12]], [c(voisin, x, [[S12]])], _).

:- end_tests(sens_arbre).

% ---- l'adaptateur : contexte dans l'arbre, en-tête recopié, identité (la base synthétique de l'étape 2) --------------------

% La famille 91 : ancêtre « nature » (91, sous 9 « nature »), en-tête « birds » (91A), gabarit 91A(...), clé 91A(CRANE)
% « birds: crane ». crane : animal (110000010), plante, artefact, nourriture, personne ; bird : 110000001.
base_jouet(Hyps) :- base_jouet_avec([], Hyps).

base_jouet_avec(Opts, Hyps) :-
    aide_typage_base:installer_base([sans_francais|Opts]),
    forall(member(S-P, Hyps), assertz(wordnet:hyp(S, P))),
    typage_sens_arbre_iconclass:indexer_sens_arbre,
    typage_sens_arbre_iconclass:preparer_parentheses(['9', '91', '91A', '91A(...)', '91A(CRANE)']).

:- begin_tests(sens_arbre_iconclass).

test(entete_recopie_identifie, [setup(base_jouet([])), C == [meme_point(p('91A(CRANE)', en, p_1_1), p('91A', en, p_1_1))]]) :-
    typage_sens_arbre_iconclass:copies_de('91A(CRANE)', en, C).

test(points_de_la_cle, [setup(base_jouet([])), Ps == [p('91A(CRANE)', en, p_1_3)]]) :-
    typage_sens_arbre_iconclass:points_de('91A(CRANE)', en, Ps).

test(fixe_par_l_entete, [setup(base_jouet([110000010-110000001])), E == fixe(110000010), nondet]) :-
    typage_sens_arbre_iconclass:calculer_point(p('91A(CRANE)', en, p_1_3), point_arbre(_, crane, Inv, E, H)),
    Inv == [110000010, 110000011, 110000012, 110000013, 110000014],
    H = hyp(connaissance_non_attestee, connaissance(sens_par_arbre(_, 110000010, temoins(_, determinant(entete, _)), '91', _),
                                                     prov(arbre, Prem), conditions(en, branche('91')))),
    memberchk(sens(en, n, crane, 110000010)-_, Prem),
    memberchk(sens(en, n, bird, 110000001)-_, Prem).

test(sans_relation_rien, [setup(base_jouet([])), E == echec([f1], aucun_soutien)]) :-
    typage_sens_arbre_iconclass:calculer_point(p('91A(CRANE)', en, p_1_3), point_arbre(_, _, _, E, aucune)).

% l'en-tête ne se soutient pas lui-même, et les descendants ne sont pas un contexte
test(point_de_l_entete_sans_contexte_propre, [setup(base_jouet([110000010-110000001])), E == echec([f1], aucun_soutien)]) :-
    typage_sens_arbre_iconclass:calculer_point(p('91A', en, p_1_1), point_arbre(_, bird, _, E, _)).

% un libellé à deux parties (« ~ ») : le premier mot de la seconde n'est pas confondu avec celui de la première
test(parties_aux_ancres_distinctes,
     [ setup(base_jouet_avec([partie_sup('91A(CRANE)', en, 2, derrick, [w(derrick, derrick, 'NOUN', root)])], [])),
       Ps == [p('91A(CRANE)', en, p_1_3), p('91A(CRANE)', en, r2_1_1)] ]) :-
    typage_sens_arbre_iconclass:points_de('91A(CRANE)', en, Ps).

test(couple_introuvable, [setup(base_jouet([])), C == [echec([introuvable], aucune_occurrence)]]) :-
    typage_sens_arbre_iconclass:cibles('91A(CRANE)', en, zebra, C).

test(couple_de_la_cle, [setup(base_jouet([])), C == [point(p('91A(CRANE)', en, p_1_3), origine)]]) :-
    typage_sens_arbre_iconclass:cibles('91A(CRANE)', en, crane, C).

test(mot_compose_jamais_un_point, [setup(base_jouet([])), C == [echec([f1], point_compose)]]) :-
    typage_sens_arbre_iconclass:cibles('91A(CRANE)', en, 'birds of paradise', C).

:- end_tests(sens_arbre_iconclass).

% ---- la sélection du tirage L1 (§ 4) ------------------------------------------------------------------------------------------

% N fixations par langue ; la classe groupe les fixations deux à deux quand Pas = 2 ; divisions 11 (les trois quarts) et 25
population(NEn, NFr, Pas, Fs) :-
    findall(fix(L, p(L, I), k(L, C), D),
            ( member(L-N, [en-NEn, fr-NFr]), between(1, N, I), C is (I - 1) // Pas,
              ( C mod 4 =:= 3 -> D = '25' ; D = '11' ) ),
            Fs).

:- begin_tests(tirage_classes).

test(une_classe_par_groupe, [NC-Effectifs == 20-[2]]) :-
    population(20, 20, 2, Fs), classes(20261229, Fs, Cs), length(Cs, NC),
    findall(N, member(cl(_, _, _, N), Cs), Ns), sort(Ns, Effectifs).

test(deterministe_et_sans_ordre, [R1 == R2]) :-
    population(300, 300, 1, Fs), reverse(Fs, Gs),
    classes(20261229, Fs, C1), tirer(20261229, 100, C1, R1, _),
    classes(20261229, Gs, C2), tirer(20261229, 100, C2, R2, _).

test(graine_change_le_tirage, [true(R1 \== R2)]) :-
    population(300, 300, 1, Fs),
    classes(1, Fs, C1), tirer(1, 100, C1, R1, _), classes(2, Fs, C2), tirer(2, 100, C2, R2, _).

test(cent_par_langue_stratifiees, [Comptes == [en-'11'-75, en-'25'-25, fr-'11'-75, fr-'25'-25]]) :-
    population(400, 400, 1, Fs), classes(20261229, Fs, Cs), tirer(20261229, 100, Cs, Ts, quotas(100-100, _)),
    length(Ts, 200), sort(Ts, Us), length(Us, 200),
    findall((L-D)-x, member(cl(L, _, _-D, _), Ts), P0), msort(P0, P), group_pairs_by_key(P, G),
    findall(L-D-N, ( member((L-D)-Xs, G), length(Xs, N) ), Comptes).

test(strate_courte_completee_par_l_autre, [Q == 60-140]) :-
    population(60, 400, 1, Fs), classes(20261229, Fs, Cs), tirer(20261229, 100, Cs, Ts, quotas(Q, _)), length(Ts, 200).

test(deux_strates_courtes_recensement, [Q-N == (60-70)-130]) :-
    population(60, 70, 1, Fs), classes(20261229, Fs, Cs), tirer(20261229, 100, Cs, Ts, quotas(Q, _)), length(Ts, N).

test(plus_forts_restes, [Q == ['11'-3, '22'-2, '25'-2]]) :-
    quotas_par_division(['11'-4, '22'-3, '25'-3], 7, Q).

test(total_trop_grand, [throws(error(domain_error(total_au_plus_la_somme, 3), _))]) :-
    quotas_par_division(['11'-2], 3, _).

test(population_vide, [throws(error(domain_error(ensemble_non_vide, fixations), _))]) :- classes(20261229, [], _).

:- end_tests(tirage_classes).
