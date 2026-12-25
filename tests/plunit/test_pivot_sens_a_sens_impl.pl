/*  Tests de l'implémentation de la règle `pivot_sens_a_sens_0_2` (docs/PIVOT_SENS_A_SENS.md) : le choix de la règle, les
    rangs, les termes de la liste Via, les identités d'une entrée à plusieurs étiquettes, le format de k.pl, et la chaîne
    complète sur les extraits de tests/donnees_ci (aucun prérequis hors du dépôt).

    Les autres lecteurs de alignement/10 (outils/sel/ressources_contexte.pl, outils/k/attester_accord.pl) sont contrôlés à la fin.

    La chaîne complète construit K avec la configuration de la CI, copiée dans un dossier temporaire avec l'option et SANS le
    jugement j_db_lion1_lion : ce jugement vise la lexicalisation DBnary de « lion » (wn30:02129165-n), qui est au rang 2 sous
    la règle 0.2 (« lion » anglais a plusieurs synsets). Avec lui, c'est une erreur de configuration (précision 0.3.2, § 3 bis),
    en `cache` comme en `visible_marque` : code 2, aucun k.pl. Des tests le constatent. */
:- use_module('../../oedipamaas/k/transformer').
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/connaissances_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- set_prolog_flag(attester_accord_bibliotheque, true).
:- attester:ensure_loaded('../../outils/k/attester_accord').     % module à part : ses main/0 et auxiliaires ne croisent pas les tests
:- use_module('../../outils/sel/ressources_contexte', []).
:- encoding(utf8).

% --- un jeu de DBnary inventé -----------------------------------------------------------------------------------------------
% WordNet : « bat » (deux synsets), « club » (deux, dont un commun avec « bat »), « mole » (un seul).
wn(Id, Lemme, C, Cat, entree(wordnet30, '3.0', Id, Lemme, prov(f, ligne(1), Id), [concept-C, categorie-Cat, langue-en, lex_id-0])).
fr(E, Iri, Forme, Sens, entree(dbnary_fr, v1, E, Forme, prov(f, bloc(Iri), E), [categorie-noun, langue-fr, sens-Sens])).
en(Tr, Forme, Iri, Sens, entree(dbnary_fr, v1, Tr, Forme, prov(f, bloc(Tr), Tr), [langue-en, traduction_de-Iri, sens-Sens])).

jeu(Es) :-
    wn(w1, bat, 'wn30:1-n', n, W1), wn(w2, bat, 'wn30:2-n', n, W2), wn(w3, club, 'wn30:2-n', n, W3), wn(w4, club, 'wn30:3-n', n, W4),
    wn(w5, mole, 'wn30:4-n', n, W5), wn(w6, mole, 'wn30:9-v', v, W6),
    % a : sens 1 convergence bat/club (wn30:2-n) ; sens 2 monosémique (mole) ; une traduction sans sens
    fr('db:a', 'db:a', a, ['db:a1', 'db:a2'], A),
    en('db:t1', bat, 'db:a', ['db:a1'], T1), en('db:t2', club, 'db:a', ['db:a1'], T2),
    en('db:t3', mole, 'db:a', ['db:a2'], T3), en('db:t4', mole, 'db:a', [], T4),
    % b : bat et club attachés à des sens différents : aucune convergence ; mole sans sens : aucun rang 1
    fr('db:b', 'db:b', b, ['db:b1', 'db:b2'], B),
    en('db:t5', bat, 'db:b', ['db:b1'], T5), en('db:t6', club, 'db:b', ['db:b2'], T6), en('db:t7', mole, 'db:b', [], T7),
    % c : un même sens détermine deux concepts (convergence et mono) : divergence, aucun rang 1
    fr('db:c', 'db:c', c, ['db:c1'], Cc),
    en('db:t8', bat, 'db:c', ['db:c1'], T8), en('db:t9', club, 'db:c', ['db:c1'], T9), en('db:t10', mole, 'db:c', ['db:c1'], T10),
    % d : une entrée à deux étiquettes : l'identité est IRI/forme, les traductions citent l'IRI
    fr('db:d/10o', 'db:d', '10o', ['db:d1'], D1), fr('db:d/10º', 'db:d', '10º', ['db:d1'], D2),
    en('db:t11', mole, 'db:d', ['db:d1'], T11),
    % e : la traduction est attachée à un sens que l'entrée ne déclare pas : ce n'est pas un sens de l'entrée
    fr('db:e', 'db:e', e, ['db:e1'], E),
    en('db:t12', mole, 'db:e', ['db:autre'], T12),
    Es = [W1, W2, W3, W4, W5, W6, A, T1, T2, T3, T4, B, T5, T6, T7, Cc, T8, T9, T10, D1, D2, T11, E, T12].

als(Regle, Als) :- jeu(Es), alignements_dbnary(Regle, Es, wordnet30, '3.0', Als).
couple(alignement(_, _, _, E, _, _, C, _, _, _), E-C).
couples_de_rang(Als, Statut, Ps) :-
    findall(E-C, member(alignement(_, _, _, E, _, _, C, _, Statut, _), Als), Ps0), sort(Ps0, Ps).

:- begin_tests(pivot_impl_choix).

test(absente_la_regle_par_defaut) :- regle_pivot_config([config(pivot, wordnet30)], 'pivot_traduction_anglaise_0_1').
test(les_deux_regles) :-
    regle_pivot_config([config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)], pivot_traduction_anglaise_0_1),
    regle_pivot_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2)], pivot_sens_a_sens_0_2).
test(valeur_inconnue, [throws(error(k_lecture('INV-E1', configuration(regle_pivot_dbnary), valeur_mal_typee(_, autre)), _))]) :-
    regle_pivot_config([config(regle_pivot_dbnary, autre)], _).
test(valeur_non_atomique, [throws(error(k_lecture('INV-E1', configuration(regle_pivot_dbnary), _), _))]) :-
    regle_pivot_config([config(regle_pivot_dbnary, f(x))], _).
test(declaree_deux_fois, [throws(error(k_lecture('INV-E1', configuration(regle_pivot_dbnary), cle_declaree_plusieurs_fois(_)), _))]) :-
    regle_pivot_config([config(regle_pivot_dbnary, pivot_sens_a_sens_0_2), config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)], _).

:- end_tests(pivot_impl_choix).

% transformer/3 sur le jeu inventé
cfg(Regle, [config(pivot, wordnet30), config(regle_pivot_dbnary, Regle)]).
termes(Cfg, R) :-
    jeu(Es),
    transformer(Cfg, [ressource(dbnary_fr, v1, l, dbnary, s, d), ressource(wordnet30, '3.0', l, wordnet, s, d)|Es], R).

:- begin_tests(pivot_impl_rangs).

test(partition_de_la_regle_0_1) :-
    als(pivot_traduction_anglaise_0_1, A01), als(pivot_sens_a_sens_0_2, A02),
    maplist(couple, A01, P01), maplist(couple, A02, P02), P01 == P02,
    couples_de_rang(A02, proposee, R1), couples_de_rang(A02, rang_inferieur, R2),
    ord_intersection(R1, R2, []), sort(P01, P), ord_union(R1, R2, P),
    % à la main : a 4 (wn30 1 à 4), b 4, c 4, d 2 (une par étiquette), e 1
    length(P, 15), length(R1, 4), length(R2, 11).

test(les_couples_de_rang_1) :-
    als(pivot_sens_a_sens_0_2, A), couples_de_rang(A, proposee, R1),
    R1 == ['db:a'-'wn30:2-n', 'db:a'-'wn30:4-n', 'db:d/10o'-'wn30:4-n', 'db:d/10º'-'wn30:4-n'].

test(via_et_methodes) :-
    als(pivot_sens_a_sens_0_2, A),
    memberchk(alignement(_, _, _, 'db:a', _, _, 'wn30:2-n', alignement_automatique(pivot_sens_a_sens_0_2), proposee, V2), A),
    V2 == ['db:t1', 'db:t2', determination('db:a1', convergence(bat, club))],
    memberchk(alignement(_, _, _, 'db:a', _, _, 'wn30:4-n', _, proposee, V4), A),
    % db:t4 (sans sens attaché) est dans la Via de la règle 0.1, pas dans celle du rang 1
    V4 == ['db:t3', determination('db:a2', mono(mole))],
    memberchk(alignement(_, _, _, 'db:e', _, _, 'wn30:4-n', alignement_automatique(pivot_forme_seule_0_2), rang_inferieur, ['db:t12']), A).

% précision 0.2.1 : la Via du rang 1 ne cite que les traductions attachées à un sens qui détermine le concept
jeu_via(Es) :-
    wn(w1, bat, 'wn30:1-n', n, W1), wn(w2, bat, 'wn30:2-n', n, W2), wn(w3, club, 'wn30:2-n', n, W3), wn(w4, club, 'wn30:3-n', n, W4),
    wn(w5, mole, 'wn30:4-n', n, W5),
    % f : le sens f1 détermine wn30:4-n ; le sens f2 diverge (mole et bat+club) et ne détermine rien
    fr('db:f', 'db:f', f, ['db:f1', 'db:f2'], F),
    en('db:t1', mole, 'db:f', ['db:f1'], T1),
    en('db:t2', mole, 'db:f', ['db:f2'], T2), en('db:t3', bat, 'db:f', ['db:f2'], T3), en('db:t4', club, 'db:f', ['db:f2'], T4),
    % g : une même traduction est attachée à un sens qui détermine (g1) et à un sens qui diverge (g2) : elle est attachée à un
    % sens qui détermine, donc citée (le compilateur tient alors g2 pour couvert : limite remontée à l'orchestrateur)
    fr('db:g', 'db:g', g, ['db:g1', 'db:g2'], G),
    en('db:t5', mole, 'db:g', ['db:g1', 'db:g2'], T5), en('db:t6', bat, 'db:g', ['db:g2'], T6), en('db:t7', club, 'db:g', ['db:g2'], T7),
    Es = [W1, W2, W3, W4, W5, F, T1, T2, T3, T4, G, T5, T6, T7].

test(via_sans_les_traductions_des_sens_qui_ne_determinent_pas) :-
    jeu_via(Es),
    alignements_dbnary(pivot_traduction_anglaise_0_1, Es, wordnet30, '3.0', A01),
    memberchk(alignement(_, _, _, 'db:f', _, _, 'wn30:4-n', _, _, ['db:t1', 'db:t2']), A01),
    alignements_dbnary(pivot_sens_a_sens_0_2, Es, wordnet30, '3.0', A),
    memberchk(alignement(_, _, _, 'db:f', _, _, 'wn30:4-n', _, proposee, Vf), A),
    Vf == ['db:t1', determination('db:f1', mono(mole))],
    memberchk(alignement(_, _, _, 'db:g', _, _, 'wn30:4-n', _, proposee, Vg), A),
    Vg == ['db:t5', determination('db:g1', mono(mole))],
    % au rang 2, la Via de la règle 0.1 est gardée entière
    memberchk(alignement(_, _, _, 'db:f', _, _, 'wn30:2-n', _, rang_inferieur, ['db:t3', 'db:t4']), A).

% I3 : chaque couple de rang 1 est retrouvé par accord:determination/3 sur les clés des traductions citées, attachées au sens cité
test(i3_determination_sur_les_traductions_citees) :-
    jeu(Es), als(pivot_sens_a_sens_0_2, A),
    list_to_assoc([bat-['wn30:1-n', 'wn30:2-n'], club-['wn30:2-n', 'wn30:3-n'], mole-['wn30:4-n']], Inv),
    forall(member(alignement(_, _, _, _, _, _, C, _, proposee, Via), A),
           forall(member(determination(S, J), Via),
                  ( findall(F, ( member(T, Via), atom(T), member(entree(dbnary_fr, _, T, F, _, At), Es),
                                 memberchk(sens-Ss, At), memberchk(S, Ss) ), Ks),
                    determination(Ks, Inv, determine(C, J)) ))),
    aggregate_all(count, ( member(alignement(_, _, _, _, _, _, _, _, proposee, V), A), memberchk(determination(_, _), V) ), 4).

test(la_regle_0_1_ne_change_pas) :-
    jeu(Es), alignements_dbnary(Es, wordnet30, '3.0', A0), als(pivot_traduction_anglaise_0_1, A1), A0 == A1,
    forall(member(alignement(_, _, _, _, _, _, _, M, S, Via), A0),
           ( M == alignement_automatique(pivot_traduction_anglaise_0_1), S == proposee, maplist(atom, Via) )).

% --- transformer/3 : relations et votes au rang 1 seulement ---

test(sans_option_ou_regle_0_1_sortie_identique) :-
    termes([config(pivot, wordnet30)], R0), cfg(pivot_traduction_anglaise_0_1, C), termes(C, R1), R0 == R1.

test(relations_et_votes_au_rang_1_seulement) :-
    cfg(pivot_sens_a_sens_0_2, C), termes(C, R),
    findall(E-Cc, member(relation(_, lexicalisation, [e(dbnary_fr, _, E), Cc], alignement_automatique(pivot_sens_a_sens_0_2),
                                  ressource_externe, _), R), P0),
    sort(P0, P), P == ['db:a'-'wn30:2-n', 'db:a'-'wn30:4-n', 'db:d/10o'-'wn30:4-n', 'db:d/10º'-'wn30:4-n'],
    aggregate_all(count, member(relation(_, _, _, _, _, _), R), 4),
    findall(K-Cc, member(vote(_, K, Cc, _, _, proposee), R), V0), sort(V0, V),
    V == ['10o'-'wn30:4-n', '10º'-'wn30:4-n', a-'wn30:2-n', a-'wn30:4-n'].

test(determinisme) :- cfg(pivot_sens_a_sens_0_2, C), termes(C, R1), termes(C, R2), R1 == R2.

:- end_tests(pivot_impl_rangs).

% --- précision 0.3.2 : un jugement sur un couple de rang 2 est une erreur de configuration ------------------------------------
jug(Etiq, Sel, Statut, Perimetre,
    jugement(Etiq, Sel, Statut, personne(x), relecture_de_test, Perimetre, g, '2026-12-25', j, [])).
jug(Etiq, Sel, J) :- jug(Etiq, Sel, attestee, iconographie_fr, J).
lex(E, C, lexicalisation(dbnary_fr, E, C)).
% l'identifiant que la relation d'un couple de rang 2 a en `visible_marque`
id_rang_2(E, C, Id) :-
    k_commun:id_relation(lexicalisation, [e(dbnary_fr, v1, E), C], alignement_automatique(pivot_forme_seule_0_2), ressource_externe, Id).
mode_rang2([]).
mode_rang2([config(pivot_rang_2, cache)]).
mode_rang2([config(pivot_rang_2, visible_marque)]).

erreur_de(Cfg, Detail) :-
    catch(( termes(Cfg, _), Detail = aucune ),
          error(k_lecture('INV-E1', configuration(jugements), Detail), _), true).

:- begin_tests(pivot_impl_jugements_de_rang_2).

test(selecteur_de_lexicalisation,
     [forall(mode_rang2(M)), true(D == jugement_sur_un_couple_de_rang_2(j1, 'db:a', 'wn30:1-n'))]) :-
    lex('db:a', 'wn30:1-n', S), jug(j1, S, J), cfg(pivot_sens_a_sens_0_2, C), append(C, [J|M], Cfg), erreur_de(Cfg, D).

test(selecteur_par_identifiant_de_relation,
     [forall(mode_rang2(M)), true(D == jugement_sur_un_couple_de_rang_2(j1, 'db:a', 'wn30:1-n'))]) :-
    id_rang_2('db:a', 'wn30:1-n', Id), jug(j1, rel(Id), J), cfg(pivot_sens_a_sens_0_2, C), append(C, [J|M], Cfg),
    erreur_de(Cfg, D).

% l'identifiant calculé ci-dessus est bien celui de la relation construite (sans quoi le test précédent ne prouverait rien)
test(identifiant_de_la_relation_de_rang_2) :-
    cfg(pivot_sens_a_sens_0_2, C), append(C, [config(pivot_rang_2, visible_marque)], Cfg), termes(Cfg, R),
    id_rang_2('db:a', 'wn30:1-n', Id),
    aggregate_all(count, member(relation(Id, lexicalisation, [e(dbnary_fr, v1, 'db:a'), 'wn30:1-n'], _, _, _), R), 1).

% quel que soit son statut ou son périmètre
test(rejet_et_autre_perimetre,
     [forall(member(St-P, [rejetee-iconographie_fr, proposee-iconographie_fr, attestee-autre])),
      true(D == jugement_sur_un_couple_de_rang_2(j1, 'db:a', 'wn30:1-n'))]) :-
    lex('db:a', 'wn30:1-n', S), jug(j1, S, St, P, J), cfg(pivot_sens_a_sens_0_2, C), append(C, [J], Cfg), erreur_de(Cfg, D).

% le premier jugement fautif, dans l'ordre de la configuration ; les jugements sur un couple de rang 1 ne le sont pas
test(premier_jugement_fautif, [true(D == jugement_sur_un_couple_de_rang_2(j2, 'db:e', 'wn30:4-n'))]) :-
    lex('db:a', 'wn30:2-n', S1), lex('db:e', 'wn30:4-n', S2), lex('db:a', 'wn30:1-n', S3),
    jug(j1, S1, J1), jug(j2, S2, J2), jug(j3, S3, J3),
    cfg(pivot_sens_a_sens_0_2, C), append(C, [J1, J2, J3], Cfg), erreur_de(Cfg, D).

test(couple_de_rang_1_accepte, [forall(mode_rang2(M)), true(D == aucune)]) :-
    lex('db:a', 'wn30:2-n', S), jug(j1, S, J), cfg(pivot_sens_a_sens_0_2, C), append(C, [J|M], Cfg), erreur_de(Cfg, D).

% un jugement qui ne désigne aucun couple de DBnary ne relève pas de ce contrôle
test(hors_du_controle,
     [forall(member(S, [lexicalisation(wolf, 'db:a', 'wn30:1-n'), lexicalisation(dbnary_fr, 'db:absente', 'wn30:1-n'),
                        rel('rel:absente'), regle(r), alias(a, b)])), true(D == aucune)]) :-
    jug(j1, S, J), cfg(pivot_sens_a_sens_0_2, C), append(C, [J], Cfg), erreur_de(Cfg, D).

test(regle_0_1_inchangee,
     [forall(member(Options, [[], [config(regle_pivot_dbnary, pivot_traduction_anglaise_0_1)]]))]) :-
    lex('db:a', 'wn30:1-n', S), jug(j1, S, J),
    termes([config(pivot, wordnet30), J|Options], R1), termes([config(pivot, wordnet30)|Options], R2), R1 == R2.

:- end_tests(pivot_impl_jugements_de_rang_2).

% --- le format de k.pl -------------------------------------------------------------------------------------------------------
al_format(Statut, Via, alignement(i, dbnary_fr, v, e, wordnet30, '3.0', c, alignement_automatique(r), Statut, Via)).

:- begin_tests(pivot_impl_format).

test(rang_inferieur_et_determinations_admis) :-
    al_format(rang_inferieur, [t], A1), terme_valide(k, A1, []),
    al_format(proposee, [t, determination(s, mono(w)), determination(s2, convergence(a, b))], A2), terme_valide(k, A2, []).
test(justification_inconnue_refusee, [fail]) :- al_format(proposee, [determination(s, autre(w))], A), terme_valide(k, A, []).
test(autre_terme_compose_refuse, [fail]) :- al_format(proposee, [f(x)], A), terme_valide(k, A, []).
test(statut_inconnu_refuse, [fail]) :- al_format(rang_moyen, [t], A), terme_valide(k, A, []).
% le statut rang_inferieur est propre aux alignements : un vote ou un jugement ne le prend pas
test(pas_de_vote_de_rang_inferieur, [fail]) :- terme_valide(k, vote(i, k, c, [], [], rang_inferieur), []).

:- end_tests(pivot_impl_format).

% --- la chaîne complète sur les extraits -------------------------------------------------------------------------------------
racine(R) :- source_file(connaissances_k:charger(_), F), file_directory_name(F, D1), file_directory_name(D1, D2),
    file_directory_name(D2, R).

% la configuration de la CI, copiée avec l'option ; SansLion : sans le jugement qui vise le couple de rang 2
config_ci_02(SansLion, Dossier, Config) :-
    racine(R), tmp_file(pivot_cfg, Dossier), make_directory_path(Dossier),
    directory_file_path(R, 'oedipamaas/k/configs', Src),
    directory_file_path(Src, 'ci.pl', C0), directory_file_path(Dossier, 'ci.pl', Config),
    read_file_to_string(C0, S0, [encoding(utf8)]),
    directory_file_path(Src, 'jugements_ci.pl', J0), directory_file_path(Dossier, 'jugements_ci.pl', J),
    read_file_to_string(J0, SJ0, [encoding(utf8)]),
    ( SansLion == true -> sans_jugement_lion(SJ0, SJ) ; SJ = SJ0 ),
    ecrire(J, SJ),
    string_concat(S0, "config(regle_pivot_dbnary, pivot_sens_a_sens_0_2).\n", S), ecrire(Config, S).
sans_jugement_lion(S0, S) :-
    sub_string(S0, Av, _, _, "jugement(j_db_lion1_lion,"), !,
    sub_string(S0, 0, Av, _, Debut), sub_string(S0, Av, _, 0, Reste),
    sub_string(Reste, B, L, _, "[])."), !, F is B + L, sub_string(Reste, F, _, 0, Fin),
    string_concat(Debut, Fin, S).
ecrire(F, S) :- setup_call_cleanup(open(F, write, W, [encoding(utf8)]), format(W, "~s", [S]), close(W)).

construire(Config, Sortie, Code) :- construire(Config, Sortie, Code, _).
construire(Config, Sortie, Code, Err) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
    process_create(path(swipl), [P, '--config', Config, '--sortie', Sortie],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    set_stream(E, encoding(utf8)),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, exit(Code)).

:- begin_tests(pivot_impl_chaine).

test(k_construit_charge_et_deterministe, [setup((config_ci_02(true, DC, Cfg), tmp_file(pivot_k1, D1), tmp_file(pivot_k2, D2))),
                                          cleanup(maplist(delete_directory_and_contents, [DC, D1, D2]))]) :-
    construire(Cfg, D1, C1), C1 == 0, construire(Cfg, D2, C2), C2 == 0,
    directory_file_path(D1, 'k.pl', K1), directory_file_path(D2, 'k.pl', K2),
    read_file_to_string(K1, S1, [encoding(utf8)]), read_file_to_string(K2, S2, [encoding(utf8)]), S1 == S2,
    lire_termes(K1, k, Ts),
    directory_file_path(D1, 'manifeste.pl', FM), lire_termes(FM, manifeste, M),
    memberchk(regle_pivot_dbnary(pivot_sens_a_sens_0_2), M),
    aggregate_all(count, member(alignement(_, dbnary_fr, _, _, _, _, _, _, rang_inferieur, _), Ts), N2), N2 > 0,
    aggregate_all(count, member(alignement(_, dbnary_fr, _, _, _, _, _, _, proposee, _), Ts), N1), N1 > 0,
    % aucune relation de lexicalisation pour un couple de rang 2
    forall(member(alignement(_, dbnary_fr, V, E, _, _, C, _, rang_inferieur, _), Ts),
           \+ member(relation(_, lexicalisation, [e(dbnary_fr, V, E), C], _, _, _), Ts)),
    connaissances_k:charger(D1).

% précision 0.3.2 : le jugement j_db_lion1_lion vise un couple de rang 2 : erreur de configuration (code 2), qui nomme le
% jugement et le couple, et aucune sortie de K n'est écrite
test(le_jugement_sur_un_couple_de_rang_2_est_une_erreur_de_configuration,
     [setup((config_ci_02(false, DC, Cfg), tmp_file(pivot_k3, D))),
      cleanup(( delete_directory_and_contents(DC), delete_directory_and_contents(D) ))]) :-
    construire(Cfg, D, Code, Err), Code == 2,
    forall(member(Mot, ["jugement_sur_un_couple_de_rang_2", "j_db_lion1_lion", "lion__nom__1", "wn30:02129165-n"]),
           once(sub_string(Err, _, _, _, Mot))),
    forall(member(F, ['k.pl', 'manifeste.pl', 'violations.pl', 'jugements.pl', 'rapport.txt']),
           ( directory_file_path(D, F, P), \+ exists_file(P) )).

:- end_tests(pivot_impl_chaine).

% --- les autres lecteurs de alignement/10 (précision 0.2.1) : ils ignorent le rang 2 et ne prennent dans Via que les traductions --
ligne_alignement(Statut, Via, E, C, L) :-
    format(atom(L), "~q.", [alignement(al, dbnary_fr, v, E, wordnet30, '3.0', C, alignement_automatique(r), Statut, Via)]).

k_court(Fichier) :-
    tmp_file_stream(text, Fichier, S), set_stream(S, encoding(utf8)),
    forall(member(E-C-St-Via, ['db:a'-'wn30:2-n'-proposee-['db:t1', determination('db:a1', mono(bat))],
                               'db:a'-'wn30:3-n'-rang_inferieur-['db:t2']]),
           ( ligne_alignement(St, Via, E, C, L), format(S, "~w~n", [L]) )),
    format(S, "~q.~n", [entree(dbnary_fr, v, 'db:a', a, prov(f, ligne(1), 'db:a'), [langue-fr, categorie-noun])]),
    close(S).

:- begin_tests(pivot_impl_lecteurs).

test(ressources_contexte_ignore_le_rang_2_et_les_determinations, [setup(k_court(F)), cleanup(delete_file(F))]) :-
    ressources_contexte:lire_alignements_k(F),
    findall(E-C-V, ressources_contexte:k_alignement(E, C, V), L),
    L == ['db:a'-'wn30:2-n'-['db:t1']].

test(attester_accord_ignore_le_rang_2) :-
    retractall(attester:dba_(_, _)),
    forall(member(St-C, [proposee-'wn30:2-n', rang_inferieur-'wn30:3-n']),
           attester:noter(alignement(al, dbnary_fr, v, 'db:a', wordnet30, '3.0', C, alignement_automatique(r), St, ['db:t1']))),
    findall(E-C1, attester:dba_(E, C1), L), retractall(attester:dba_(_, _)),
    L == ['db:a'-'wn30:2-n'].

:- end_tests(pivot_impl_lecteurs).
