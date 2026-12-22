:- encoding(utf8).
/*  Tests d'implémentation de outils/k/alignement_sens_s.pl (variantes O3-S : casse, pivot, sens_source avec et sans F-17, faux, rang, tout),
    sur de petits faits synthétiques écrits à la main.

    SPÉCIFICATION. SPEC_VARIANTES_STRUCTURELLES.md (SHA-256 1c366da31cf6a039ebb57716b5769a114e1dec6cb24d770796c9d82f8c55d058), § 1 à § 3, qui
    prolonge SPEC_PROTOTYPES.md (SHA-256 8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8) et ETUDE_O3, § 3 et § 5.A. Les attendus sont
    écrits d'après ces définitions, non d'après la sortie du code. Le monde est celui des tests de alignement_sens.pl (« pierre » → stone ; six
    synsets de personnes ont le lemme « Stone » ; l'unité de poids, {stone}, n'est pas écartée par la casse), complété par des lemmes polysémiques
    (plant : 3 synsets ; bank : 2 ; bat : 5).

    Les seuils sont ceux des fichiers versionnés de outils/k (seuils_o3s_*_0_1.pl) ; aucune autre donnée n'est lue.  */
:- use_module('../../outils/k/alignement_sens').
:- use_module('../../outils/k/alignement_sens_s').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).
:- use_module(library(pairs)).
:- use_module(library(filesex)).

:- dynamic dossier_seuils/1.
:- prolog_load_context(directory, D), directory_file_path(D, '../../outils/k', P), asserta(dossier_seuils(P)).

% --- le monde synthétique ----------------------------------------------------------------------------------------------------------
s(roche1, 'wn30:09416076-n').
s(roche2, 'wn30:14696793-n').
s(poids,  'wn30:13720600-n').
s(noyau,  'wn30:11684739-n').
s(gemme,  'wn30:14699752-n').
s(pers1,  'wn30:11319134-n').
s(pers2,  'wn30:11319244-n').
s(pl1,    'wn30:00000011-n').            % plant : la flore
s(pl2,    'wn30:00000012-n').            % plant : l'usine {plant, works, factory}
s(pl3,    'wn30:00000013-n').            % plant : un troisième sens
s(bk1,    'wn30:00000021-n').
s(bk2,    'wn30:00000022-n').
s(bat1,   'wn30:00000031-n').
s(bat2,   'wn30:00000032-n').
s(bat3,   'wn30:00000033-n').
s(bat4,   'wn30:00000034-n').
s(bat5,   'wn30:00000035-n').
s(paris,  'wn30:08000001-n').
s(verbe,  'wn30:00000001-v').

lemmes([ lemme('wn30:09416076-n', rock), lemme('wn30:09416076-n', stone),
         lemme('wn30:14696793-n', rock), lemme('wn30:14696793-n', stone),
         lemme('wn30:13720600-n', stone),
         lemme('wn30:11684739-n', stone), lemme('wn30:11684739-n', pit), lemme('wn30:11684739-n', endocarp),
         lemme('wn30:14699752-n', gem), lemme('wn30:14699752-n', gemstone), lemme('wn30:14699752-n', stone),
         lemme('wn30:11319134-n', 'Stone'), lemme('wn30:11319244-n', 'Stone'),
         lemme('wn30:00000011-n', plant), lemme('wn30:00000011-n', flora),
         lemme('wn30:00000012-n', plant), lemme('wn30:00000012-n', works), lemme('wn30:00000012-n', factory),
         lemme('wn30:00000013-n', plant),
         lemme('wn30:00000021-n', bank), lemme('wn30:00000021-n', depository), lemme('wn30:00000022-n', bank), lemme('wn30:00000022-n', riverside),
         lemme('wn30:00000031-n', bat), lemme('wn30:00000032-n', bat), lemme('wn30:00000033-n', bat), lemme('wn30:00000034-n', bat),
         lemme('wn30:00000035-n', bat),
         lemme('wn30:08000001-n', 'Paris'),
         lemme('wn30:00000001-v', stone) ]).

wn(Wn) :- lemmes(L), indexer_wordnet(L, Wn).
vers(v('Wiktionnaire fr (synthetique)', '3.0', 'OMW 1.4 (fra)')).

entree(Id, Etiq, Cat, Sens, entree(Id, Iri, Etiq, Cat, DbCat, Sens)) :-
    atom_concat('iri:', Id, Iri),
    (   Cat == noun -> DbCat = '-nom-' ; Cat == verb -> DbCat = '-verb-' ; DbCat = aucune ).
trad(Id, EntreeId, Forme, Lies, trad(Id, Iri, Forme, Lies)) :- atom_concat('iri:', EntreeId, Iri).

tous_les_synsets(Ss) :- findall(S, ( s(_, S), sub_atom(S, _, 2, 0, '-n') ), Ss0), sort(Ss0, Ss).

% les seuils : les fichiers versionnés
lire_termes(F, Ts) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lt(S, Ts), close(S)).
lt(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lt(S, R) ).
seuils_s(L) :-
    dossier_seuils(D), noms_variantes_s(Ns),
    findall(N-S, ( member(N, Ns), id_variante_s(N, Id), format(atom(F), '~w/seuils_~w.pl', [D, Id]), lire_termes(F, Ts), seuils_s_valides(N, Ts, S) ), L).

% un monde : entrées, traductions, liens WOLF -> contexte, appuis de K0, contexte S
monde(Es, Ts, Wolf, CtxS, Appuis) :-
    wn(Wn), vers(V),
    seuils_valides([version(o3a_0_1), seuil(n2_convergence, 2)], Seuils),
    preparer_contexte(Wn, Es, Ts, Wolf, V, Seuils, Ctx),
    tous_les_synsets(SK),
    appuis_k0(Wn, Es, Ts, SK, Appuis, _),
    seuils_s(SL),
    preparer_contexte_s(Ctx, Es, Appuis, SL, CtxS).

% les certificats sont clos : chaque p(Source, Version, Ident, Role) a une version atomique et aucune variable libre. Le contrôle est posé sur
% les deux seuls chemins par lesquels les tests obtiennent des certificats (cs/6 et tout_classer/6) : il porte sur tous ceux qu'ils produisent.
p4_du_certificat(Cert, P) :- sub_term(P, Cert), nonvar(P), P = p(_, _, _, _).
certificats_clos(Classes) :-
    forall(( member(Nom-cs(_, _, _, _, Cert), Classes), p4_du_certificat(Cert, P) ),
           (   P = p(_, V, _, _), atom(V), ground(P) -> true ; throw(error(domain_error(certificat_clos, Nom-P), _)) )).

% la classe d'un appui sous une variante : cs(Classe, Raison, Type, Strate, Certificat)
cs(CtxS, E, T, Cle, Nom, Cs) :-
    s(Cle, Id), CtxS = ctxs(Ctx, _, _, _),
    classe_appui(a, Ctx, appui(E, T, Id), ClA),
    classes_appui_s(CtxS, appui(E, T, Id), ClA, Classes), certificats_clos(Classes), memberchk(Nom-Cs, Classes).

% toutes les classes d'un monde : [ap(Cle, Synset, E, T, Classes)] et les couples de classer_k0/5
tout_classer(Es, Ts, Wolf, CtxS, AppuisS, CouplesS) :-
    monde(Es, Ts, Wolf, CtxS, Appuis),
    CtxS = ctxs(Ctx, _, _, _),
    findall(wolf(S, F), member(wolf(S, F), Wolf), WolfK),
    classer_k0(Ctx, Appuis, WolfK, [], res(AppuisCl, Couples)),
    findall(ap(Cle, S, E, T, Classes),
            ( member(appui_cl(E, Cle, _, T, _, S, ClA, _), AppuisCl), classes_appui_s(CtxS, appui(E, T, S), ClA, Classes) ),
            AppuisS),
    forall(member(ap(_, _, _, _, Classes1), AppuisS), certificats_clos(Classes1)),
    classer_couples_s(CtxS, AppuisS, Couples, CouplesS).

% le couple (clé, synset) d'un monde : la valeur de la variante
couple_v(CouplesS, Cle, Cat, Nom, V) :- s(Cat, S), memberchk(couple_s(Cle, S, Vars, _, _), CouplesS), memberchk(Nom-V, Vars).
couple_rang(CouplesS, Cle, Cat, R, P) :- s(Cat, S), memberchk(couple_s(Cle, S, _, R, P), CouplesS).

monde_pierre(Es, Ts) :-
    entree(pierre, pierre, noun, [], E1), Es = [E1],
    trad(t1, pierre, stone, [], T1), Ts = [T1].

% pierre : deux sens DBnary ; stone au sens 1, rock au sens 2 (ou au sens 1)
monde_pierre_sans_liens([E], [T1, T2]) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, [], T2).

monde_pierre_sens(S2, Es, Ts) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E), Es = [E],
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, rock, [S2], T2), Ts = [T1, T2].

:- begin_tests(alignement_sens_s_impl).

% --- les identifiants et les seuils ---------------------------------------------------------------------------------------------------
test(identifiants_versionnes) :-
    id_variante_s(pivot, o3s_pivot_0_1), id_variante_s(sens_source_sans_f17, o3s_sens_source_sans_f17_0_1),
    id_variante_s(tout, o3s_tout_0_1),
    noms_variantes_s(Ns), length(Ns, 8), sort(Ns, Ns1), length(Ns1, 8),
    catch(id_variante_s(inconnue, _), error(type_error(_, _), _), true).
test(seuils_des_fichiers_valides) :-
    seuils_s(L), length(L, 8),
    memberchk(pivot-ss(o3s_pivot_0_1, S, _, _), L),
    memberchk(n2_corroboration-2, S), memberchk(strate_haute_des-5, S).
test(seuils_version_autre_est_une_erreur, [throws(error(domain_error(version_des_seuils(o3s_pivot_0_1), _), _))]) :-
    seuils_s_valides(pivot, [version(o3s_pivot_0_2), seuil(n_polyseme_min, 2), seuil(n2_corroboration, 2), seuil(strate_moyenne_des, 3),
                             seuil(strate_haute_des, 5)], _).
test(seuils_cle_absente_est_une_erreur, [throws(error(domain_error(cles_de_seuil(_), _), _))]) :-
    seuils_s_valides(pivot, [version(o3s_pivot_0_1), seuil(n_polyseme_min, 2), seuil(n2_corroboration, 2), seuil(strate_moyenne_des, 3)], _).
test(seuils_terme_inconnu_est_une_erreur, [throws(error(domain_error(terme_de_seuils, _), _))]) :-
    seuils_s_valides(casse, [version(o3s_casse_0_1), sans_seuil_numerique, autre(1)], _).
test(seuils_composants_faux_attendus, [throws(error(domain_error(composants(_), _), _))]) :-
    seuils_s_valides(faux, [version(o3s_faux_0_1), composant(o3a_0_1), composant(o3s_casse_0_1)], _).
test(seuils_incoherents_strates, [throws(error(domain_error(n_polyseme_min_lt_strate_moyenne_lt_strate_haute, _), _))]) :-
    seuils_s_valides(pivot, [version(o3s_pivot_0_1), seuil(n_polyseme_min, 2), seuil(n2_corroboration, 2), seuil(strate_moyenne_des, 5),
                             seuil(strate_haute_des, 5)], _).
test(contexte_exige_les_seuils_de_toutes_les_variantes, [throws(error(domain_error(seuils_de_toutes_les_variantes(_), _), _))]) :-
    monde_pierre(Es, Ts), wn(Wn), vers(V), seuils_valides([version(o3a_0_1), seuil(n2_convergence, 2)], Se),
    preparer_contexte(Wn, Es, Ts, [], V, Se, Ctx),
    seuils_s(L), L = [_|L1],
    preparer_contexte_s(Ctx, Es, [], L1, _).

% --- casse : un certificat de casse donne refute(casse) --------------------------------------------------------------------------------------
test(casse_certificat_donne_refute_casse) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    forall(member(P, [pers1, pers2]),
           (   cs(CtxS, pierre, t1, P, casse, cs(C, R, Ty, St, Cert)),
               C == refute, R == casse, Ty == casse_repliee, St == repliee_exacte_existe,
               memberchk(o3s(r_casse), Cert), memberchk(p(wordnet30, '3.0', _, lemme_wordnet), Cert), memberchk(p(dbnary_fr, _, t1, traduction), Cert) )).
test(casse_forme_exacte_n_est_pas_refutee) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    forall(member(P, [roche1, roche2, poids, noyau, gemme]),
           cs(CtxS, pierre, t1, P, casse, cs(incertain, casse_exacte, aucun, exacte, _))).
test(casse_repliee_seule_est_incertaine) :-
    entree(ville, ville, noun, [], E), trad(t, ville, paris, [], T), monde([E], [T], [], CtxS, Appuis),
    Appuis = [appui(ville, t, 'wn30:08000001-n')],
    cs(CtxS, ville, t, paris, casse, cs(incertain, casse_seule, casse_repliee, repliee_seule, _)).
test(casse_forme_a_majuscule_les_minuscules_sont_refutees) :-
    entree(roche, roche, noun, [], E), trad(t, roche, 'Stone', [], T), monde([E], [T], [], CtxS, _),
    cs(CtxS, roche, t, roche1, casse, cs(refute, casse, casse_repliee, _, _)),
    cs(CtxS, roche, t, pers1, casse, cs(incertain, casse_exacte, aucun, _, _)).

% --- pivot : N synsets en casse exacte, sauf corroboration ------------------------------------------------------------------------------------
test(pivot_a_trois_synsets_sans_corroboration_est_incertain) :-
    entree(plante, plante, noun, [], E), trad(t, plante, plant, [], T), monde([E], [T], [], CtxS, Appuis),
    length(Appuis, 3),
    forall(member(P, [pl1, pl2, pl3]),
           cs(CtxS, plante, t, P, pivot, cs(incertain, pivot_polyseme(3), pivot_polyseme(3), '3-4', _))).
test(pivot_corrobore_par_wolf) :-
    entree(plante, plante, noun, [], E), trad(t, plante, plant, [], T),
    monde([E], [T], [wolf('wn30:00000012-n', plante)], CtxS, _),
    cs(CtxS, plante, t, pl2, pivot, cs(corrobore, pivot_wolf, aucun, '3-4', _)),
    cs(CtxS, plante, t, pl1, pivot, cs(incertain, pivot_polyseme(3), pivot_polyseme(3), '3-4', _)).
test(pivot_corrobore_par_deux_traductions_convergentes) :-
    entree(plante, plante, noun, [], E), trad(t1, plante, plant, [], T1), trad(t2, plante, works, [], T2),
    monde([E], [T1, T2], [], CtxS, _),
    cs(CtxS, plante, t1, pl2, pivot, cs(corrobore, pivot_convergence, aucun, '3-4', _)),      % plant et works sont deux lemmes de pl2
    cs(CtxS, plante, t1, pl1, pivot, cs(incertain, pivot_polyseme(3), pivot_polyseme(3), '3-4', _)).
test(pivot_corrobore_par_les_deux_familles) :-
    entree(plante, plante, noun, [], E), trad(t1, plante, plant, [], T1), trad(t2, plante, works, [], T2),
    monde([E], [T1, T2], [wolf('wn30:00000012-n', plante)], CtxS, _),
    cs(CtxS, plante, t1, pl2, pivot, cs(corrobore, pivot_convergence_wolf, aucun, _, _)).
test(pivot_une_forme_repetee_ne_converge_pas) :-
    entree(plante, plante, noun, [], E), trad(t1, plante, plant, [], T1), trad(t2, plante, plant, [], T2),
    monde([E], [T1, T2], [], CtxS, _),
    cs(CtxS, plante, t1, pl2, pivot, cs(incertain, pivot_polyseme(3), _, _, _)).
test(pivot_strates_deux_et_cinq_et_plus) :-
    entree(banque, banque, noun, [], E1), trad(tb, banque, bank, [], T1),
    entree(chauve, chauve, noun, [], E2), trad(tc, chauve, bat, [], T2),
    monde([E1, E2], [T1, T2], [], CtxS, _),
    cs(CtxS, banque, tb, bk1, pivot, cs(incertain, pivot_polyseme(2), pivot_polyseme(2), '2', _)),
    cs(CtxS, chauve, tc, bat3, pivot, cs(incertain, pivot_polyseme(5), pivot_polyseme(5), '>=5', _)).
test(strate_pivot_aux_bornes) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    findall(N-St, ( member(N, [1, 2, 3, 4, 5, 6, 30]), strate_pivot(CtxS, N, St) ), L),
    L == [1-'1', 2-'2', 3-'3-4', 4-'3-4', 5-'>=5', 6-'>=5', 30-'>=5'].
test(pivot_monosemique_n_est_pas_un_pivot_polyseme) :-
    entree(usine, usine, noun, [], E), trad(t, usine, works, [], T), monde([E], [T], [], CtxS, Appuis),
    Appuis = [appui(usine, t, 'wn30:00000012-n')],
    cs(CtxS, usine, t, pl2, pivot, cs(incertain, pivot_monoseme, aucun, '1', _)).
test(pivot_la_casse_n_est_pas_son_affaire) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, pers1, pivot, cs(incertain, pivot_hors_casse_exacte, aucun, hors_exact, _)).

% --- sens_source : le sens source contre le synset cible (avec F-17) ----------------------------------------------------------------------
test(sens_source_deux_traductions_d_un_meme_sens_corroborent) :-
    monde_pierre_sens('iri:pierre/s1', Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(corrobore, sens_source_convergent, aucun, convergent, Cert)),
    memberchk(p(dbnary_fr, _, 'iri:pierre/s1', sens_lie), Cert),
    memberchk(p(dbnary_fr, _, t1, traduction), Cert), memberchk(p(dbnary_fr, _, t2, traduction), Cert).
test(sens_source_convergent_le_certificat_porte_la_version_dbnary) :-
    monde_pierre_sens('iri:pierre/s1', Es, Ts), monde(Es, Ts, [], CtxS, _), vers(v(VD, VW, _)),
    s(roche1, Id), CtxS = ctxs(Ctx, _, _, _),
    classe_appui(a, Ctx, appui(pierre, t1, Id), ClA),
    classes_appui_s(CtxS, appui(pierre, t1, Id), ClA, Classes),
    memberchk(sens_source-cs(corrobore, sens_source_convergent, _, _, Cert), Classes),
    % les traductions citées restent en identifiants décroissants (t2 puis t1) : l'ordre des certificats déjà produits, inchangé
    Cert == [p(dbnary_fr, VD, 'iri:pierre/s1', sens_lie), p(dbnary_fr, VD, t2, traduction), p(dbnary_fr, VD, t1, traduction),
             o3s(r_sens_source_convergent)],
    memberchk(tout-cs(corrobore, _, _, _, CertTout), Classes),
    findall(S-V, p4_du_certificat(CertTout, p(S, V, _, _)), SVs),
    length(SVs, 5),                                   % pivot : traduction et lemme ; sens_source : sens et deux traductions
    forall(member(S-V, SVs), ( S == dbnary_fr -> V == VD ; S == wordnet30, V == VW )).
test(sens_source_deux_sens_differents_sont_disperses) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source,
       cs(incertain, sens_source_disperse(2), sens_source_disperse(2), 'k=2', _)).
test(sens_source_trois_sens_differents_sont_disperses) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2', 'iri:pierre/s3'], E),
    trad(t1, pierre, gem, ['iri:pierre/s1'], T1), trad(t2, pierre, gemstone, ['iri:pierre/s2'], T2), trad(t3, pierre, stone, ['iri:pierre/s3'], T3),
    monde([E], [T1, T2, T3], [], CtxS, _),
    cs(CtxS, pierre, t1, gemme, sens_source, cs(incertain, sens_source_disperse(3), sens_source_disperse(3), 'k>=3', _)).
test(sens_source_lien_absent_est_incertain_jamais_refute) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, ['iri:pierre/s1'], T2),
    monde([E], [T1, T2], [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(incertain, sens_source_inconnu, aucun, sans_lien, _)).
test(sens_source_entree_a_un_seul_sens) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, rock, ['iri:pierre/s1'], T2),
    monde([E], [T1, T2], [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(incertain, entree_a_un_sens, aucun, entree_monosens, _)).
test(sens_source_une_seule_traduction_est_unique) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E), trad(t1, pierre, stone, ['iri:pierre/s1'], T1),
    monde([E], [T1], [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(incertain, sens_source_unique, aucun, 'k=1', _)).
test(sens_source_une_forme_sous_deux_sens_n_est_pas_dispersee) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, stone, ['iri:pierre/s2'], T2),
    monde([E], [T1, T2], [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(incertain, sens_source_unique, aucun, _, _)).

% --- sens_source_sans_f17 : l'ablation ----------------------------------------------------------------------------------------------------
test(sans_f17_la_convergence_se_compte_a_l_entree) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, sens_source_sans_f17, cs(corrobore, convergence_entree, aucun, convergent_entree, _)),
    cs(CtxS, pierre, t1, poids, sens_source_sans_f17, cs(incertain, sens_source_non_lu, aucun, non_converge, _)).
test(sans_f17_ne_depend_pas_des_liens_de_sens) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), monde(Es, Ts, [], CtxS, _),
    monde_pierre_sans_liens(Es2, Ts2), monde(Es2, Ts2, [], CtxS2, _),
    forall(member(P, [roche1, roche2, poids, noyau, gemme, pers1]),
           (   cs(CtxS, pierre, t1, P, sens_source_sans_f17, cs(C, R, Ty, St, _)),
               cs(CtxS2, pierre, t1, P, sens_source_sans_f17, cs(C, R, Ty, St, _)) )).
test(avec_f17_depend_des_liens_de_sens) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), monde(Es, Ts, [], CtxS, _),
    monde_pierre_sans_liens(Es2, Ts2), monde(Es2, Ts2, [], CtxS2, _),
    cs(CtxS, pierre, t1, roche1, sens_source, cs(_, R1, _, _, _)),
    cs(CtxS2, pierre, t1, roche1, sens_source, cs(_, R2, _, _, _)),
    R1 == sens_source_disperse(2), R2 == sens_source_inconnu.

% --- faux : seuls les certificats de refus ------------------------------------------------------------------------------------------------
test(faux_reprend_la_casse_avec_son_type) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, pers1, faux, cs(refute, casse, refute_certifie(casse), casse, Cert)),
    memberchk(o3(r_f1_casse), Cert).
test(faux_reprend_la_categorie_de_o3a) :-
    entree(courir, courir, verb, [], E), trad(t, courir, stone, [], T), monde([E], [T], [], CtxS, _),
    cs(CtxS, courir, t, poids, faux, cs(refute, categorie, refute_certifie(categorie), categorie, Cert)),
    memberchk(o3(r_f2_categorie), Cert).
test(faux_aucun_appui_n_entre_par_absence_de_preuve) :-
    % ni un pivot polysémique, ni un sens source dispersé, ni une casse exacte ne sont des certificats de refus
    entree(plante, plante, noun, ['iri:plante/s1', 'iri:plante/s2'], E), trad(t1, plante, plant, ['iri:plante/s1'], T1),
    trad(t2, plante, works, ['iri:plante/s2'], T2),
    monde([E], [T1, T2], [], CtxS, _),
    forall(member(P, [pl1, pl2, pl3]),
           cs(CtxS, plante, t1, P, faux, cs(incertain, sans_certificat, aucun, '-', _))),
    cs(CtxS, plante, t1, pl1, pivot, cs(incertain, pivot_polyseme(3), _, _, _)),
    cs(CtxS, plante, t1, pl2, sens_source, cs(incertain, sens_source_disperse(2), _, _, _)).
test(refute_n_existe_que_par_casse_ou_categorie) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), tout_classer(Es, Ts, [], _, AppuisS, _),
    AppuisS \== [],
    forall(( member(ap(_, _, _, _, Classes), AppuisS), member(Nom-cs(refute, R, _, _, _), Classes) ),
           (   memberchk(R, [casse, categorie]), memberchk(Nom, [casse, faux, tout, tout_sans_f17]) )),
    forall(( member(ap(_, _, _, _, Classes), AppuisS), member(Nom-cs(C, _, _, _, _), Classes), memberchk(Nom, [pivot, sens_source, sens_source_sans_f17]) ),
           C \== refute).

% --- tout : la combinaison ---------------------------------------------------------------------------------------------------------------
test(tout_refute_domine) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, pers1, tout, cs(refute, casse, refute_certifie(casse), _, _)),
    cs(CtxS, pierre, t1, pers1, tout_sans_f17, cs(refute, casse, refute_certifie(casse), _, _)).
test(tout_l_avertissement_structurel_domine_la_corroboration) :-
    % roche1 {rock, stone} : le pivot est corroboré (deux formes), mais stone (sens 1) et rock (sens 2) sont deux sens sources
    monde_pierre_sens('iri:pierre/s2', Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, pivot, cs(corrobore, pivot_convergence, _, _, _)),
    cs(CtxS, pierre, t1, roche1, tout, cs(incertain, sens_source_disperse(2), sens_source_disperse(2), _, _)),
    cs(CtxS, pierre, t1, roche1, tout_sans_f17, cs(corrobore, R, aucun, _, _)),
    R == 'pivot_convergence+convergence_entree'.
test(tout_pivot_polyseme_est_un_avertissement) :-
    monde_pierre(Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, poids, tout, cs(incertain, pivot_polyseme(5), pivot_polyseme(5), '>=5', _)).
test(tout_sans_signal_structurel) :-
    entree(usine, usine, noun, [], E), trad(t, usine, works, [], T), monde([E], [T], [], CtxS, _),
    cs(CtxS, usine, t, pl2, tout, cs(incertain, aucun_signal_structurel, aucun, '-', _)).
test(tout_corrobore_quand_pivot_et_sens_source_corroborent) :-
    monde_pierre_sens('iri:pierre/s1', Es, Ts), monde(Es, Ts, [], CtxS, _),
    cs(CtxS, pierre, t1, roche1, tout, cs(corrobore, R, aucun, _, _)), R == 'pivot_convergence+sens_source_convergent'.

% --- les couples ---------------------------------------------------------------------------------------------------------------------------
test(couple_classes_selon_le_paragraphe_3_6) :-
    classe_de_couple_s([corrobore, incertain], faux, couple_corrobore),
    classe_de_couple_s([refute, refute], faux, couple_non_soutenu),
    classe_de_couple_s([refute, refute], vrai, couple_incertain),         % un lien WOLF : jamais non soutenu
    classe_de_couple_s([refute, incertain], faux, couple_incertain),
    classe_de_couple_s([refute, corrobore], faux, couple_corrobore).
test(un_appui_absent_ne_donne_jamais_refute) :-
    classe_de_couple_s([], faux, couple_incertain),
    classe_de_couple_s([], vrai, couple_incertain).
test(couple_wolf_seul_toutes_variantes_incertain_sans_type) :-
    % un couple de WOLF sans appui DBnary : aucune variante ne le refute ni ne lui donne de type
    monde_pierre(Es, Ts), W = [wolf('wn30:00000012-n', usine)],
    tout_classer(Es, Ts, W, _, _, CouplesS),
    noms_appui_s(Noms), Cle = usine,
    forall(member(Nom, Noms),
           (   couple_v(CouplesS, Cle, pl2, Nom, v(Ret, Cl, Rais, Ty, St)),
               Cl == couple_incertain, Rais == appui_dbnary_absent, Ty == aucun, St == '-', Ret == 1 )),
    couple_rang(CouplesS, usine, pl2, 1, autres).
test(couple_non_soutenu_seulement_si_tous_les_appuis_sont_refutes) :-
    monde_pierre(Es, Ts), tout_classer(Es, Ts, [], _, _, CouplesS),
    forall(member(P, [pers1, pers2]),
           (   couple_v(CouplesS, pierre, P, faux, v(0, couple_non_soutenu, casse, refute_certifie(casse), casse)),
               couple_v(CouplesS, pierre, P, casse, v(1, couple_non_soutenu, casse, casse_repliee, repliee_exacte_existe)),
               couple_v(CouplesS, pierre, P, tout, v(0, couple_non_soutenu, _, _, _)) )),
    forall(member(P, [roche1, roche2, poids, noyau, gemme]),
           (   couple_v(CouplesS, pierre, P, faux, v(1, couple_incertain, sans_certificat, aucun, _)),
               couple_v(CouplesS, pierre, P, casse, v(1, couple_incertain, casse_exacte, aucun, exacte)) )).
test(couple_avec_wolf_et_appui_refute_reste_incertain_et_retenu) :-
    monde_pierre(Es, Ts), W = [wolf('wn30:11319134-n', pierre)], tout_classer(Es, Ts, W, _, _, CouplesS),
    couple_v(CouplesS, pierre, pers1, faux, v(1, couple_incertain, casse, refute_certifie(casse), casse)).
test(couple_type_est_celui_de_l_appui_le_plus_favorable) :-
    % deux entrées homographes « plante » : plant (N = 3) et works (monosémique) atteignent toutes deux pl2 ; le type du couple est celui de works
    entree(plante1, plante, noun, [], E1), trad(t1, plante1, plant, [], T1),
    entree(plante2, plante, noun, [], E2), trad(t2, plante2, works, [], T2),
    tout_classer([E1, E2], [T1, T2], [], _, _, CouplesS),
    couple_v(CouplesS, plante, pl2, pivot, v(1, couple_incertain, pivot_monoseme, aucun, '1')),
    couple_v(CouplesS, plante, pl1, pivot, v(1, couple_incertain, pivot_polyseme(3), pivot_polyseme(3), '3-4')).

% --- rang : l'ordre total par lemme ------------------------------------------------------------------------------------------------------------
test(rang_les_types_structurels_passent_derriere_puis_ordre_o1) :-
    % pierre : stone et rock. roche1 et roche2 {rock, stone} : pivot corroboré (palier autres) ; poids, noyau, gemme : pivot_polyseme(5) ;
    % pers1, pers2 : refute(casse). Ordre O1 (une famille T d'abord, puis l'identifiant de synset) : roche1, roche2, pers1, pers2, noyau, poids, gemme.
    entree(pierre, pierre, noun, [], E), trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, [], T2),
    tout_classer([E], [T1, T2], [], _, _, CouplesS),
    findall(R-C, ( member(C, [roche1, roche2, poids, noyau, gemme, pers1, pers2]), couple_rang(CouplesS, pierre, C, R, _) ), Rs0),
    keysort(Rs0, Rs), pairs_values(Rs, Ordre),
    Ordre == [roche1, roche2, noyau, poids, gemme, pers1, pers2],
    couple_rang(CouplesS, pierre, noyau, _, pivot_polyseme),
    couple_rang(CouplesS, pierre, pers2, _, refute),
    couple_rang(CouplesS, pierre, roche1, _, autres).
test(rang_ordre_total_1_a_n_par_lemme) :-
    entree(pierre, pierre, noun, [], E), trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, [], T2),
    entree(plante, plante, noun, [], E2), trad(t3, plante, plant, [], T3),
    tout_classer([E, E2], [T1, T2, T3], [], _, _, CouplesS),
    forall(member(Cle, [pierre, plante]),
           (   findall(R, member(couple_s(Cle, _, _, R, _), CouplesS), Rs0), msort(Rs0, Rs), length(Rs, N), numlist(1, N, Rs) )).
test(rang_ne_retire_aucun_couple) :-
    monde_pierre(Es, Ts), tout_classer(Es, Ts, [], _, _, CouplesS),
    length(CouplesS, 7),
    forall(member(couple_s(_, _, Vars, _, _), CouplesS), ( memberchk(casse-v(1, _, _, _, _), Vars), memberchk(pivot-v(1, _, _, _, _), Vars) )).
test(rang_le_wolf_ne_change_pas_la_regle_des_paliers) :-
    % poids avec un lien WOLF : le pivot est corroboré, le couple passe au palier autres
    monde_pierre(Es, Ts), tout_classer(Es, Ts, [wolf('wn30:13720600-n', pierre)], _, _, CouplesS),
    couple_rang(CouplesS, pierre, poids, _, autres).

% --- déterminisme et vocabulaire ----------------------------------------------------------------------------------------------------------------
test(deux_executions_donnent_le_meme_resultat) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), W = [wolf('wn30:14696793-n', pierre)],
    tout_classer(Es, Ts, W, _, A1, C1), tout_classer(Es, Ts, W, _, A2, C2),
    A1 == A2, C1 == C2.
test(aucune_sortie_n_emploie_le_mot_reserve) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), tout_classer(Es, Ts, [wolf('wn30:14696793-n', pierre)], _, A, C),
    format(atom(Texte), '~q ~q', [A, C]), downcase_atom(Texte, Min),
    \+ sub_atom(Min, _, _, _, 'démontr'), \+ sub_atom(Min, _, _, _, 'demontr').
test(les_types_sont_ceux_de_la_specification) :-
    monde_pierre_sens('iri:pierre/s2', Es, Ts), tout_classer(Es, Ts, [], _, AppuisS, CouplesS),
    forall(( member(ap(_, _, _, _, Cl), AppuisS), member(_-cs(_, _, Ty, _, _), Cl) ),
           (   Ty = pivot_polyseme(_) ; Ty = sens_source_disperse(_) ; Ty = refute_certifie(_) ; Ty == casse_repliee ; Ty == aucun )),
    forall(( member(couple_s(_, _, Vars, _, _), CouplesS), member(_-v(_, _, _, Ty, _), Vars) ),
           (   Ty = pivot_polyseme(_) ; Ty = sens_source_disperse(_) ; Ty = refute_certifie(_) ; Ty == casse_repliee ; Ty == aucun )).
test(gravite_des_types) :-
    findall(T, member(T, [refute_certifie(casse), casse_repliee, pivot_polyseme(5), pivot_polyseme(2), sens_source_disperse(3), aucun]), Ts),
    findall(K-T, ( member(T, Ts), severite_type(T, K) ), P0), keysort(P0, P1), pairs_values(P1, Ordre),
    Ordre == [aucun, sens_source_disperse(3), pivot_polyseme(2), pivot_polyseme(5), casse_repliee, refute_certifie(casse)].

:- end_tests(alignement_sens_s_impl).
