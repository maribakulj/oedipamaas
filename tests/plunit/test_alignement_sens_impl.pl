:- encoding(utf8).
/*  Tests d'implémentation de oedipamaas/k/alignement_sens.pl (chantier B : O1, O2-r, O2-e, O3-A, O3-A+), sur de petits faits synthétiques.

    SPÉCIFICATION. SPEC_PROTOTYPES.md (SHA-256 8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8) et ETUDE_O3_copie.md,
    § 3.2 à 3.8 et § 5.A (dossier /home/user/donnees/etudes/chantier_B_prototypes_1612/). Les attendus sont écrits d'après ces définitions, non
    d'après la sortie du code. L'exemple vient de l'étude (§ 1.3, c) : « pierre » → stone ; en WordNet, six synsets de personnes ont le lemme
    « Stone » (majuscule) ; l'unité de poids, {stone}, n'est pas écartée par la casse.

    Les tests sont indépendants des données : aucun fichier n'est lu.  */
:- use_module('../../oedipamaas/k/alignement_sens').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(assoc)).

% --- le monde synthétique ----------------------------------------------------------------------------------------------------------
% synsets nominaux (les identifiants sont ceux de l'étude pour « stone »)
s(roche1, 'wn30:09416076-n').
s(roche2, 'wn30:14696793-n').
s(poids,  'wn30:13720600-n').
s(noyau,  'wn30:11684739-n').
s(gemme,  'wn30:14699752-n').
s(pers1,  'wn30:11319134-n').
s(pers2,  'wn30:11319244-n').
s(dinde,  'wn30:01844404-n').            % turkey, l'oiseau
s(pays,   'wn30:08886000-n').            % Turkey, le pays
s(paris,  'wn30:08000001-n').            % Paris (lemme à majuscule seul)
s(verbe,  'wn30:00000001-v').            % un synset de verbe (R-F2)

lemmes([ lemme('wn30:09416076-n', rock), lemme('wn30:09416076-n', stone),
         lemme('wn30:14696793-n', rock), lemme('wn30:14696793-n', stone),
         lemme('wn30:13720600-n', stone),
         lemme('wn30:11684739-n', stone), lemme('wn30:11684739-n', pit), lemme('wn30:11684739-n', endocarp),
         lemme('wn30:14699752-n', gem), lemme('wn30:14699752-n', gemstone), lemme('wn30:14699752-n', stone),
         lemme('wn30:11319134-n', 'Stone'), lemme('wn30:11319244-n', 'Stone'),
         lemme('wn30:01844404-n', turkey),
         lemme('wn30:08886000-n', 'Turkey'),
         lemme('wn30:08000001-n', 'Paris'),
         lemme('wn30:00000001-v', stone) ]).

wn(Wn) :- lemmes(L), indexer_wordnet(L, Wn).
vers(v('Wiktionnaire fr (synthetique)', '3.0', 'OMW 1.4 (fra)')).

% une entrée : e(Id, Etiquette, Categorie, Sens) ; une traduction : t(Id, Entree, Forme, SensLies)
entree(Id, Etiq, Cat, Sens, entree(Id, Iri, Etiq, Cat, DbCat, Sens)) :-
    atom_concat('iri:', Id, Iri),
    (   Cat == noun -> DbCat = '-nom-' ; Cat == verb -> DbCat = '-verb-' ; DbCat = aucune ).
trad(Id, EntreeId, Forme, Lies, trad(Id, Iri, Forme, Lies)) :- atom_concat('iri:', EntreeId, Iri).

% le monde « pierre » : stone seul
monde_pierre(Es, Ts) :-
    entree(pierre, pierre, noun, [], E1), Es = [E1],
    trad(t1, pierre, stone, [], T1), Ts = [T1].

% le monde « pierre » à deux traductions : rock et stone
monde_pierre2(Es, Ts) :-
    entree(pierre, pierre, noun, [], E1), Es = [E1],
    trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, [], T2), Ts = [T1, T2].

tous_les_synsets(Ss) :- findall(S, s(_, S), Ss0), findall(S, ( member(S, Ss0), sub_atom(S, _, 2, 0, '-n') ), Ss1), sort(Ss1, Ss).

seuils_defaut(S) :- seuils_valides([version(o3a_0_1), seuil(n2_convergence, 2)], S).

contexte(Es, Ts, Wolf, Ctx, Appuis, Wn) :- seuils_defaut(S), contexte(Es, Ts, Wolf, S, Ctx, Appuis, Wn).
contexte(Es, Ts, Wolf, Seuils, Ctx, Appuis, Wn) :-
    wn(Wn), vers(V),
    preparer_contexte(Wn, Es, Ts, Wolf, V, Seuils, Ctx),
    tous_les_synsets(SK),
    appuis_k0(Wn, Es, Ts, SK, Appuis, _).

classe(Var, Ctx, E, T, S, cl(C, R, Cert, Sig)) :- s(S, Id), classe_appui(Var, Ctx, appui(E, T, Id), cl(C, R, Cert, Sig)).

:- begin_tests(alignement_sens_impl).

% --- N1 ----------------------------------------------------------------------------------------------------------------------------
test(n1_trait_de_soulignement_et_blancs) :-
    normaliser_forme('Ice_cream', 'Ice cream'),
    normaliser_forme('ice   cream', 'ice cream'),
    normaliser_forme('Stone', 'Stone').                                    % aucun pliage de casse
test(n1_nfc) :-
    atom_codes(F, [0'e, 0x301]), normaliser_forme(F, N), atom_codes(N, [0xE9]).
test(n1_pas_de_retrait_d_article) :-
    normaliser_forme('the stone', 'the stone'),
    normaliser_forme('to run', 'to run'),
    normaliser_forme('stone (rock)', 'stone (rock)').

% --- l'index : Σ et Σ~ ---------------------------------------------------------------------------------------------------------------
test(sigma_exact_et_replie_de_stone) :-
    wn(Wn),
    synsets_exacts(Wn, n, stone, Sigma), synsets_replies(Wn, n, stone, Tous),
    length(Sigma, 5),                                % rock x2, poids, noyau, gemme : cinq synsets nominaux
    length(Tous, 7),                                 % plus les deux personnes « Stone »
    \+ memberchk('wn30:11319134-n', Sigma), memberchk('wn30:11319134-n', Tous),
    \+ memberchk('wn30:00000001-v', Tous).           % la catégorie : le verbe n'est pas dans Σ(stone, n)
test(sigma_en_majuscule) :-
    wn(Wn), synsets_exacts(Wn, n, 'Stone', Sigma),
    Sigma == ['wn30:11319134-n', 'wn30:11319244-n'].

% --- les appuis de K0 ------------------------------------------------------------------------------------------------------------------
test(appuis_k0_par_la_cle_repliee) :-
    monde_pierre(Es, Ts), contexte(Es, Ts, [], _, Appuis, _),
    length(Appuis, 7).                               % les sept synsets nominaux de la clé « stone » : K ne regarde pas la casse
test(appuis_k0_seulement_les_synsets_de_k) :-
    wn(Wn), monde_pierre(Es, Ts),
    appuis_k0(Wn, Es, Ts, ['wn30:09416076-n', 'wn30:13720600-n'], Appuis, _),
    length(Appuis, 2).
test(appuis_k0_traduction_sans_candidat_comptee_pas_refutee) :-
    wn(Wn), entree(chose, chose, noun, [], E), trad(t, chose, 'an unknown locution', [], T),
    tous_les_synsets(SK), appuis_k0(Wn, [E], [T], SK, Appuis, Sans),
    Appuis == [], Sans == 1.
test(appuis_k0_les_verbes_ne_s_alignent_pas) :-
    wn(Wn), entree(courir, courir, verb, [], E), trad(t, courir, stone, [], T),
    tous_les_synsets(SK), appuis_k0(Wn, [E], [T], SK, Appuis, _), Appuis == [].

% --- R-F1 et N4 : la casse -------------------------------------------------------------------------------------------------------------
test(pierre_stone_les_personnes_sont_ecartees_par_r_f1) :-
    monde_pierre(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    forall(member(S, [pers1, pers2]),
           (   forall(member(V, [a, aplus]),
                      (   classe(V, Ctx, pierre, t1, S, cl(C, R, Cert, _)), C == refute, R == casse,
                          memberchk(o3(r_f1_casse), Cert),
                          memberchk(p(wordnet30, '3.0', _, lemme_wordnet), Cert),
                          memberchk(p(dbnary_fr, _, t1, traduction), Cert) )) )).
test(pierre_stone_l_unite_de_poids_n_est_pas_ecartee) :-
    monde_pierre(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    forall(member(V, [a, aplus]),
           (   classe(V, Ctx, pierre, t1, poids, cl(C, R, _, _)), C == incertain, R == sans_signal )),
    classe(a, Ctx, pierre, t1, noyau, cl(C2, _, _, _)), C2 == incertain.
test(forme_a_majuscule_les_synsets_en_minuscules_sont_refutes) :-
    wn(Wn), entree(roche, roche, noun, [], E), trad(t, roche, 'Stone', [], T),
    contexte([E], [T], [], Ctx, Appuis, Wn),
    Appuis \== [],
    classe(a, Ctx, roche, t, roche1, cl(refute, casse, _, _)),
    classe(a, Ctx, roche, t, pers1, cl(C, _, _, _)), C \== refute.
test(n4_casse_seule_est_incertaine) :-
    wn(Wn), entree(ville, ville, noun, [], E), trad(t, ville, paris, [], T),     % « paris » : aucun lemme exact, « Paris » par le pliage
    contexte([E], [T], [], Ctx, Appuis, Wn),
    Appuis = [appui(ville, t, 'wn30:08000001-n')],
    classe(a, Ctx, ville, t, paris, cl(incertain, casse_seule, Cert, _)),
    memberchk(o3(n4_casse_seule), Cert).
test(dinde_turkey) :-
    wn(Wn), entree(dinde, dinde, noun, [], E), trad(t, dinde, turkey, [], T),
    contexte([E], [T], [], Ctx, _, Wn),
    classe(a, Ctx, dinde, t, pays, cl(refute, casse, _, _)),
    classe(a, Ctx, dinde, t, dinde, cl(C, _, _, sig(S1, _, _, _))), C == incertain, S1 == vrai.

% --- R-F2 : la catégorie ---------------------------------------------------------------------------------------------------------------
test(r_f2_categorie_declaree_differente) :-
    wn(Wn), entree(courir, courir, verb, [], E), trad(t, courir, stone, [], T),
    contexte([E], [T], [], Ctx, _, Wn),
    classe(a, Ctx, courir, t, poids, cl(refute, categorie, Cert, _)),
    memberchk(o3(r_f2_categorie), Cert).
test(r_f2_categorie_non_declaree_ne_refute_pas) :-
    wn(Wn), entree(machin, machin, inconnue, [], E0), E0 = entree(Id, Iri, Et, Cat, _, Sens), E = entree(Id, Iri, Et, Cat, 'prénom', Sens),
    trad(t, machin, stone, [], T),
    contexte([E], [T], [], Ctx, _, Wn),
    classe(a, Ctx, machin, t, poids, cl(C, _, _, _)), C \== refute.
test(categorie_declaree) :-
    categorie_declaree(noun, '-nom-', n), categorie_declaree(properNoun, '-nom-pr-', n), categorie_declaree(verb, x, v),
    categorie_declaree(inconnue, 'nom de famille', inconnue), categorie_declaree(inconnue, '-adj-', a).

% --- S1, S2, S7 : corrobore ----------------------------------------------------------------------------------------------------------
test(corrobore_s2_et_s1) :-
    wn(Wn), entree(joyau, joyau, noun, [], E), trad(t1, joyau, gem, [], T1), trad(t2, joyau, gemstone, [], T2),
    contexte([E], [T1, T2], [], Ctx, _, Wn),
    classe(a, Ctx, joyau, t2, gemme, cl(corrobore, s2_s1, Cert, sig(vrai, 2, entree, faux))),
    memberchk(o3(r_a_deux_familles), Cert),
    memberchk(p(dbnary_fr, _, t1, traduction), Cert), memberchk(p(dbnary_fr, _, t2, traduction), Cert).
test(s2_sans_second_signal_est_incertain) :-
    % gem : trois synsets pour « gem »? non : un seul synset a « gem » ; pour « stone » en revanche deux synsets convergent sans monosémie
    monde_pierre2(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    classe(a, Ctx, pierre, t1, roche1, cl(incertain, ambigu, _, sig(faux, 2, entree, faux))),
    classe(a, Ctx, pierre, t1, roche2, cl(incertain, ambigu, _, sig(faux, 2, entree, faux))).
test(corrobore_s2_et_s7) :-
    monde_pierre2(Es, Ts), wn(_),
    contexte(Es, Ts, [wolf('wn30:09416076-n', pierre)], Ctx, _, _),
    classe(a, Ctx, pierre, t1, roche1, cl(corrobore, s2_s7, Cert, sig(faux, 2, entree, vrai))),
    memberchk(p(wolf, 'OMW 1.4 (fra)', '09416076-n/pierre', lien_wolf), Cert),
    % l'autre synset de la paire n'a plus de second signal, mais il n'est pas refuté
    classe(a, Ctx, pierre, t1, roche2, cl(incertain, sens_source_inconnu, _, _)).
test(s7_seul_n_est_pas_corrobore) :-
    monde_pierre(Es, Ts),
    contexte(Es, Ts, [wolf('wn30:13720600-n', pierre)], Ctx, _, _),
    classe(a, Ctx, pierre, t1, poids, cl(incertain, signal_unique, _, sig(faux, 1, entree, vrai))).     % S7 seul : une seule famille
test(s1_et_s7_sans_s2_n_est_pas_corrobore) :-
    wn(Wn), entree(dinde, dinde, noun, [], E), trad(t, dinde, turkey, [], T),
    contexte([E], [T], [wolf('wn30:01844404-n', dinde)], Ctx, _, Wn),
    classe(a, Ctx, dinde, t, dinde, cl(incertain, deux_signaux_non_independants, _, sig(vrai, 1, entree, vrai))).

% --- O3-A+ : le niveau du sens, R-F3 -----------------------------------------------------------------------------------------------------
% l'entrée « pierre » a deux sens ; « stone » (t1) est lié au sens 1, « rock » (t2) et « stone » (t3) au sens 2
monde_a_plus(Es, Ts) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E), Es = [E],
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1),
    trad(t2, pierre, rock, ['iri:pierre/s2'], T2),
    trad(t3, pierre, stone, ['iri:pierre/s2'], T3),
    Ts = [T1, T2, T3].
test(a_plus_r_f3_sens_source_autre) :-
    monde_a_plus(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    % en O3-A (niveau de l'entrée) : stone et rock convergent, aucun refus
    classe(a, Ctx, pierre, t1, roche1, cl(C1, _, _, sig(_, 2, entree, _))), C1 \== refute,
    % en O3-A+ : t1 (stone, sens 1) ne converge pas au sens 1 ; la convergence est au sens 2 : refus pour t1, pas pour t3
    classe(aplus, Ctx, pierre, t1, roche1, cl(refute, sens_source_autre, Cert, _)),
    memberchk(o3(r_f3_sens_source_autre), Cert),
    memberchk(p(dbnary_fr, _, 'iri:pierre/s1', sens_lie), Cert), memberchk(p(dbnary_fr, _, 'iri:pierre/s2', sens_convergent), Cert),
    classe(aplus, Ctx, pierre, t3, roche1, cl(C3, _, _, sig(_, 2, sens('iri:pierre/s2'), _))), C3 \== refute.
test(a_plus_sans_lien_de_sens_meme_resultat_que_a) :-
    monde_pierre2(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    forall(member(S, [roche1, roche2, poids, noyau, gemme, pers1]),
           (   classe(a, Ctx, pierre, t1, S, cl(C, R, _, Sig)), classe(aplus, Ctx, pierre, t1, S, cl(C2, R2, _, Sig2)),
               C == C2, R == R2, Sig == Sig2 )).
test(a_plus_traduction_sans_lien_ne_refute_pas_par_r_f3) :-
    % une traduction sans lien de sens : L(t) vide, jamais refute(sens_source_autre)
    monde_a_plus(Es, Ts0), Ts0 = [_, T2, T3],
    trad(t1, pierre, stone, [], T1),
    contexte(Es, [T1, T2, T3], [], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, roche1, cl(C, R, _, _)), C \== refute, R \== sens_source_autre.

% --- aucune absence de signal ne produit refute ----------------------------------------------------------------------------------------------
test(un_refus_a_toujours_un_certificat_positif) :-
    monde_pierre2(Es, Ts), contexte(Es, Ts, [], Ctx, Appuis, _),
    forall(( member(appui(E, T, S), Appuis), member(V, [a, aplus]), classe_appui(V, Ctx, appui(E, T, S), cl(refute, R, Cert, _)) ),
           (   memberchk(R, [casse, categorie, sens_source_autre]),
               memberchk(o3(Regle), Cert), memberchk(Regle, [r_f1_casse, r_f2_categorie, r_f3_sens_source_autre]) )).
test(sans_signal_n_est_jamais_refute) :-
    monde_pierre(Es, Ts), contexte(Es, Ts, [], Ctx, Appuis, _),
    forall(( member(appui(E, T, S), Appuis), member(V, [a, aplus]), classe_appui(V, Ctx, appui(E, T, S), cl(C, R, _, _)), R == sans_signal ),
           C == incertain).
test(synset_non_candidat_est_une_erreur) :-
    monde_pierre(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    catch(classe_appui(a, Ctx, appui(pierre, t1, 'wn30:01844404-n'), _), error(domain_error(_, _), _), true).

% --- l'agrégation au couple (§ 3.6) --------------------------------------------------------------------------------------------------------
resultat(Es, Ts, Wolf, Res) :-
    seuils_defaut(S), resultat(Es, Ts, Wolf, S, Res).
resultat(Es, Ts, Wolf, Seuils, Res) :-
    contexte(Es, Ts, Wolf, Seuils, Ctx, Appuis, _),
    tous_les_synsets(SK),
    findall(wolf(S, F), ( member(wolf(S, F), Wolf), memberchk(S, SK) ), WK),
    classer_k0(Ctx, Appuis, WK, [rang(stone, 'wn30:09416076-n', 1), rang(stone, 'wn30:13720600-n', 3), rang(rock, 'wn30:09416076-n', 2)], Res).

variante(Couples, Cle, Syn, V, Retenu, Classe) :-
    member(couple(Cle, _, Syn, _, Vars), Couples), memberchk(V-v(Retenu, Classe), Vars), !.

test(couple_non_soutenu_les_personnes) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A-R1', R1, C), C == couple_non_soutenu, R1 == 1,
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A-R2', R2, _), R2 == 0,
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A-R3', R3, _), R3 == 0,
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A+-R2', R2p, _), R2p == 0.
test(couple_incertain_garde_par_r2_ecarte_par_r3) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    variante(Couples, pierre, 'wn30:13720600-n', 'O3-A-R1', 1, couple_incertain),
    variante(Couples, pierre, 'wn30:13720600-n', 'O3-A-R2', 1, _),
    variante(Couples, pierre, 'wn30:13720600-n', 'O3-A-R3', 0, _).
test(couple_corrobore_gardé_par_les_trois_politiques) :-
    monde_pierre2(Es, Ts), resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], res(_, Couples)),
    forall(member(V, ['O3-A-R1', 'O3-A-R2', 'O3-A-R3']),
           variante(Couples, pierre, 'wn30:09416076-n', V, 1, couple_corrobore)).
test(un_lien_wolf_empeche_non_soutenu) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [wolf('wn30:11319134-n', pierre)], res(_, Couples)),
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A-R1', _, C), C == couple_incertain,
    variante(Couples, pierre, 'wn30:11319134-n', 'O3-A-R2', 1, _).
test(couple_wolf_seul_est_incertain) :-
    entree(autre, autre, noun, [], E), trad(t, autre, 'an unknown locution', [], T),
    resultat([E], [T], [wolf('wn30:13720600-n', chose)], res(Appuis, Couples)),
    Appuis == [],
    variante(Couples, chose, 'wn30:13720600-n', 'O3-A-R1', 1, couple_incertain),
    variante(Couples, chose, 'wn30:13720600-n', 'O3-A-R3', 0, _),
    variante(Couples, chose, 'wn30:13720600-n', 'O2-r', 1, _).

% --- O1 et O2 ------------------------------------------------------------------------------------------------------------------------------
test(o2_r_et_o2_e_ne_retiennent_que_les_pivots_monosemiques) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    % stone : sept synsets en clé repliée, cinq en casse exacte : aucun couple D seul n'est retenu
    forall(member(couple(pierre, _, S, _, _), Couples),
           (   variante(Couples, pierre, S, 'O2-r', 0, _), variante(Couples, pierre, S, 'O2-e', 0, _) )).
test(o2_e_diffère_de_o2_r_sur_turkey) :-
    entree(dinde, dinde, noun, [], E), trad(t, dinde, turkey, [], T),
    resultat([E], [T], [], res(_, Couples)),
    % « turkey » : deux synsets en clé repliée (oiseau, pays), un seul en casse exacte (l'oiseau)
    variante(Couples, dinde, 'wn30:01844404-n', 'O2-r', 0, _),
    variante(Couples, dinde, 'wn30:01844404-n', 'O2-e', 1, _),
    variante(Couples, dinde, 'wn30:08886000-n', 'O2-r', 0, _),
    variante(Couples, dinde, 'wn30:08886000-n', 'O2-e', 0, _).
test(o2_garde_les_couples_wolf) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [wolf('wn30:13720600-n', pierre)], res(_, Couples)),
    variante(Couples, pierre, 'wn30:13720600-n', 'O2-r', 1, _),
    variante(Couples, pierre, 'wn30:13720600-n', 'O2-e', 1, _).
test(k0_garde_tout) :-
    monde_pierre2(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    forall(member(couple(_, _, _, _, Vars), Couples), memberchk('K0'-v(1, _), Vars)).
test(o1_ordre_des_sens_dw_w_d) :-
    % pierre : roche1 (DW : appui + WOLF), poids (W seul), puis les couples D
    monde_pierre2(Es, Ts),
    resultat(Es, Ts, [wolf('wn30:09416076-n', pierre), wolf('wn30:00000002-n', pierre)], res(_, Couples)),
    once(member(couple(pierre, _, 'wn30:09416076-n', o1(Cl, 1, 'DW', _, _, _, _, _, _), _), Couples)), Cl == 'DW',
    findall(R-S, member(couple(pierre, _, S, o1(_, R, _, _, _, _, _, _, _), _), Couples), RS), msort(RS, RS1),
    pairs_values_(RS1, Ordre), nth1(1, Ordre, 'wn30:09416076-n').
pairs_values_(Ps, Vs) :- findall(V, member(_-V, Ps), Vs).
test(o1_rang_total_sans_doublon) :-
    monde_pierre2(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    findall(R, member(couple(pierre, _, _, o1(_, R, _, _, _, _, _, _, _), _), Couples), Rs),
    length(Rs, N), numlist(1, N, Attendu), msort(Rs, Attendu).
test(o1_classe_de_preuve_et_champs) :-
    monde_pierre2(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    % deux appuis : « stone » (7 synsets en clé repliée, 5 en casse exacte) et « rock » (2 et 2) ; le plus petit nombre est donné ; rang WordNet : le plus petit
    once(member(couple(pierre, _, 'wn30:09416076-n', o1(Cl, _, 'D', NR, NE, Rg, Ca, NC, NF), _), Couples)),
    Cl == 'D_autre', NR == 2, NE == 2, Rg == 1, Ca == exacte, NC == 2, NF == 1.
test(o1_casse_repliee_seule) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    once(member(couple(pierre, _, 'wn30:11319134-n', o1(_, _, 'D', _, _, none, repliee_seule, _, _), _), Couples)).

% --- déterminisme, comptes, vocabulaire --------------------------------------------------------------------------------------------------
test(deux_executions_identiques) :-
    monde_pierre2(Es, Ts),
    resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], R1), resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], R2),
    R1 == R2.
test(le_resultat_ne_depend_pas_de_l_ordre_des_faits) :-
    monde_pierre2(Es, Ts), reverse(Ts, Ts1), reverse(Es, Es1),
    resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], R1), resultat(Es1, Ts1, [wolf('wn30:09416076-n', pierre)], R2),
    R1 == R2.
test(le_mot_interdit_n_apparait_nulle_part) :-
    monde_pierre2(Es, Ts), resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], res(Appuis, Couples)),
    format(atom(A), '~q ~q', [Appuis, Couples]),
    \+ sub_atom(A, _, _, _, 'démontr'), \+ sub_atom(A, _, _, _, 'demontr'),
    forall(( member(appui_cl(_, _, _, _, _, _, cl(_, _, C1, _), cl(_, _, C2, _)), Appuis), member(C, [C1, C2]) ),
           ( certificat_texte(C, Tx), \+ sub_atom(Tx, _, _, _, 'démontr'), \+ sub_atom(Tx, _, _, _, '\t'), \+ sub_atom(Tx, _, _, _, '\n') )).
test(chaque_classe_porte_un_certificat) :-
    monde_a_plus(Es, Ts), resultat(Es, Ts, [wolf('wn30:09416076-n', pierre)], res(Appuis, _)),
    Appuis \== [],
    forall(( member(appui_cl(_, _, _, _, _, _, ClA, ClAp), Appuis), member(Cl, [ClA, ClAp]) ),
           (   Cl = cl(_, _, Cert, _), Cert = [_|_], last(Cert, o3(_)), memberchk(p(dbnary_fr, _, _, traduction), Cert) )).
test(les_variantes_sont_dans_l_ordre) :-
    variantes(Vs), Vs == ['K0', 'O2-r', 'O2-e', 'O3-A-R1', 'O3-A-R2', 'O3-A-R3', 'O3-A+-R1', 'O3-A+-R2', 'O3-A+-R3'],
    monde_pierre(Es, Ts), resultat(Es, Ts, [], res(_, Couples)),
    forall(member(couple(_, _, _, _, Vars), Couples), ( pairs_keys(Vars, Ks), Ks == Vs )).
test(version_de_la_regle) :- version_regle(o3a_0_1).
test(couples_couvrent_les_appuis_et_wolf) :-
    monde_pierre(Es, Ts), resultat(Es, Ts, [wolf('wn30:00000001-v', pierre)], res(Appuis, Couples)),   % un synset verbal : hors des synsets nominaux de K
    length(Appuis, 7), length(Couples, 7).

% --- le fichier des seuils -----------------------------------------------------------------------------------------------------------------
test(seuils_valides) :-
    seuils_valides([version(o3a_0_1), seuil(n2_convergence, 2)], S), S == seuils(2).
test(seuils_mal_formes_sont_des_erreurs, [forall(member(T, [ [seuil(n2_convergence, 2)], [version(autre), seuil(n2_convergence, 2)],
                                                            [version(o3a_0_1)], [version(o3a_0_1), seuil(n2_convergence, 0)],
                                                            [version(o3a_0_1), seuil(n2_convergence, 2), seuil(n2_convergence, 3)],
                                                            [version(o3a_0_1), seuil(n2_convergence, 2), seuil(autre, 1)] ])),
                                       error(_, _)]) :-
    seuils_valides(T, _).
test(le_seuil_vient_du_fichier_et_pas_du_code) :-
    % « joyau » : gem et gemstone convergent sur le synset {gem, gemstone, stone} (n2 = 2) et gemstone est monosémique : corrobore au seuil 2, pas au seuil 3
    entree(joyau, joyau, noun, [], E), trad(t1, joyau, gem, [], T1), trad(t2, joyau, gemstone, [], T2),
    contexte([E], [T1, T2], [], seuils(2), Ctx2, _, _), classe(a, Ctx2, joyau, t2, gemme, cl(corrobore, _, _, _)),
    contexte([E], [T1, T2], [], seuils(3), Ctx3, _, _), classe(a, Ctx3, joyau, t2, gemme, cl(incertain, signal_unique, _, sig(vrai, 2, entree, faux))).

% --- O1 : W avant D, DW avant W ----------------------------------------------------------------------------------------------------------------
% joyau : gem, gemstone, stone ; WOLF : « joyau » -> Paris (aucune traduction n'y mène : W seul) et -> roche1 (aussi atteint par stone : DW)
test(o1_w_avant_d_exerce_w) :-
    entree(joyau, joyau, noun, [], E), trad(t1, joyau, gem, [], T1), trad(t2, joyau, gemstone, [], T2), trad(t3, joyau, stone, [], T3),
    resultat([E], [T1, T2, T3], [wolf('wn30:08000001-n', joyau), wolf('wn30:09416076-n', joyau)], res(_, Couples)),
    findall(R-S-Cl, member(couple(joyau, _, S, o1(Cl, R, _, _, _, _, _, _, _), _), Couples), RSC), msort(RSC, Tries),
    Tries = [1-'wn30:09416076-n'-'DW', 2-'wn30:08000001-n'-'W', 3-'wn30:14699752-n'-'D_exact_mono'|Reste],
    forall(member(_-_-C, Reste), C == 'D_autre'),
    Reste \== [],
    % le couple W seul n'a ni pivot ni rang WordNet ni casse
    once(member(couple(joyau, _, 'wn30:08000001-n', o1('W', _, 'W', none, none, none, none, 0, 1), _), Couples)).
test(o1_d_exact_mono_avant_d_autre_a_wolf_absent) :-
    entree(joyau, joyau, noun, [], E), trad(t1, joyau, gem, [], T1), trad(t2, joyau, gemstone, [], T2), trad(t3, joyau, stone, [], T3),
    resultat([E], [T1, T2, T3], [], res(_, Couples)),
    once(member(couple(joyau, _, 'wn30:14699752-n', o1('D_exact_mono', 1, 'D', _, _, _, _, _, _), _), Couples)).

% --- R-F3 : les cas où elle ne s'applique pas ------------------------------------------------------------------------------------------------------
test(r_f3_ne_refute_pas_si_la_convergence_est_aussi_au_sens_lie) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, rock, ['iri:pierre/s1'], T2),
    trad(t3, pierre, stone, ['iri:pierre/s2'], T3), trad(t4, pierre, rock, ['iri:pierre/s2'], T4),
    contexte([E], [T1, T2, T3, T4], [], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, roche1, cl(C, _, _, sig(_, 2, sens('iri:pierre/s1'), _))), C \== refute.
test(r_f3_ne_refute_pas_si_un_des_sens_lies_converge) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1', 'iri:pierre/s2'], T1), trad(t2, pierre, rock, ['iri:pierre/s2'], T2),
    trad(t3, pierre, stone, ['iri:pierre/s2'], T3),
    contexte([E], [T1, T2, T3], [], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, roche1, cl(C, _, _, sig(_, 2, sens('iri:pierre/s2'), _))), C \== refute.
test(r_f3_ne_refute_pas_sans_convergence_ailleurs) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, rock, ['iri:pierre/s2'], T2),
    contexte([E], [T1, T2], [], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, roche1, cl(C, R, _, _)), C \== refute, R \== sens_source_autre.
test(r_f1_passe_avant_r_f3) :-
    monde_a_plus(Es, Ts), contexte(Es, Ts, [], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, pers1, cl(refute, casse, _, _)).

% --- O3-A+ : le niveau du sens ----------------------------------------------------------------------------------------------------------------------------
test(a_plus_niveau_du_sens_corrobore_au_sens_de_la_traduction) :-
    monde_a_plus(Es, Ts), contexte(Es, Ts, [wolf('wn30:09416076-n', pierre)], Ctx, _, _),
    classe(a, Ctx, pierre, t3, roche1, cl(corrobore, s2_s7, _, sig(faux, 2, entree, vrai))),
    classe(aplus, Ctx, pierre, t3, roche1, cl(corrobore, s2_s7, _, sig(faux, 2, sens('iri:pierre/s2'), vrai))).
test(a_plus_le_lien_de_sens_retire_la_corroboration_de_l_entree) :-
    % t1 (stone, sens 1) : en O3-A, stone et rock (sens 2) convergent sur l'entrée, et WOLF accorde : corrobore ; en O3-A+, aucune convergence au sens 1,
    % et aucun autre sens ne converge (R-F3 ne s'applique pas) : incertain, S2 au niveau du sens 1
    entree(pierre, pierre, noun, ['iri:pierre/s1', 'iri:pierre/s2'], E),
    trad(t1, pierre, stone, ['iri:pierre/s1'], T1), trad(t2, pierre, rock, ['iri:pierre/s2'], T2),
    contexte([E], [T1, T2], [wolf('wn30:09416076-n', pierre)], Ctx, _, _),
    classe(a, Ctx, pierre, t1, roche1, cl(corrobore, s2_s7, _, sig(faux, 2, entree, vrai))),
    classe(aplus, Ctx, pierre, t1, roche1, cl(incertain, signal_unique, _, sig(faux, 1, sens('iri:pierre/s1'), vrai))).
test(a_plus_traduction_sans_lien_reste_au_niveau_de_l_entree) :-
    entree(pierre, pierre, noun, ['iri:pierre/s1'], E),
    trad(t1, pierre, stone, [], T1), trad(t2, pierre, rock, ['iri:pierre/s1'], T2),
    contexte([E], [T1, T2], [wolf('wn30:09416076-n', pierre)], Ctx, _, _),
    classe(aplus, Ctx, pierre, t1, roche1, cl(corrobore, s2_s7, _, sig(faux, 2, entree, vrai))).

:- end_tests(alignement_sens_impl).
