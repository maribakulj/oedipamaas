:- encoding(utf8).
/*  Les politiques X7.6 (cohérence), X7.7 (préférences de sélection) et « rôles et structure argumentative », d'après les
    spécifications : docs/ETUDE_SELECTION_CONTEXTUELLE.md, § 2.5, § 2.6, § 5.1 (invariants I1 ensemble inchangé, I2
    déterminisme, I6 abstention dite) ; docs/PRINCIPES_INTERPRETATION.md, § 3.2 (préférer, jamais exclure), § 3.4 (« il
    existe un sens »), § 4.1 (table de diathèse). Valeurs attendues calculées à la main ; données synthétiques, aucune
    ressource extérieure. yall est importé AVANT les modules : leurs lambdas sont alors compilées (une variable libre non
    déclarée d'une lambda compilée serait non liée à l'exécution).  */
:- use_module(library(plunit)).
:- use_module(library(yall)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module('../../oedipamaas/socle/contexte_classement').
:- use_module('../../oedipamaas/socle/contexte_coherence').
:- use_module('../../oedipamaas/socle/contexte_selection').
:- use_module('../../oedipamaas/socle/contexte_roles').

union_des_groupes(Gs, U) :- append(Gs, L), msort(L, U).
paires(Ids, Cles, Ps) :- maplist([I, K, I-K]>>true, Ids, Cles, Ps).

:- begin_tests(coherence).

% trois frères : le premier préfère a ; le deuxième, a et b à égalité ; le troisième, c
tetes([[a], [a, b], [c]]).

test(bonus_exact) :-
    tetes(T),
    bonus_coherence(a, T, A), bonus_coherence(b, T, B), bonus_coherence(c, T, C), bonus_coherence(d, T, D),
    rational(A), rational(B), A =:= 3 rdiv 2, B =:= 1 rdiv 2, C == 1, D == 0.

test(cle_ordonne_par_bonus_decroissant) :-
    tetes(T),
    findall(Id-K, ( member(Id, [d, c, b, a]), cle_coherence(Id, T, K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[a], [c], [b], [d]]).

test(sans_frere_abstention) :-
    findall(Id-K, ( member(Id, [a, b, c]), cle_coherence(Id, [], K) ), Ps),
    classer(Ps, Gs), assertion(abstention(Gs)), assertion(Gs == [[a, b, c]]).

test(aucun_retrait, [forall(between(1, 40, I))]) :-
    set_random(seed(I)),
    Ids = [a, b, c, d],
    findall(T, ( between(1, 5, _), random_permutation(Ids, P), random_between(1, 3, N), length(T0, N), append(T0, _, P), sort(T0, T) ), Ts),
    findall(Id-K, ( member(Id, Ids), cle_coherence(Id, Ts, K) ), Ps),
    classer(Ps, Gs), union_des_groupes(Gs, U), assertion(U == Ids).

test(ordre_des_freres_et_des_candidats_indifferent, [forall(between(1, 30, I))]) :-
    set_random(seed(I)),
    tetes(T), random_permutation(T, T2), Ids = [a, b, c, d], random_permutation(Ids, Ids2),
    findall(Id-K, ( member(Id, Ids), cle_coherence(Id, T, K) ), Ps1),
    findall(Id-K, ( member(Id, Ids2), cle_coherence(Id, T2, K) ), Ps2),
    classer(Ps1, G1), classer(Ps2, G2), assertion(G1 == G2).

test(deterministe, [nondet]) :-
    findall(K, cle_coherence(a, [[a], [b]], K), Ks), assertion(Ks = [_]).

% une première passe sans contexte donne à chaque frère le même classement : la seconde passe ne peut pas la changer
test(sur_une_premiere_passe_sans_contexte_le_resultat_est_la_premiere_passe) :-
    paires([a, b, c, d], [r(0, 2), r(0, 1), r(0, 1), r(1, 0)], B2),
    classer(B2, [Tete|_]),
    Freres = [Tete, Tete, Tete],
    findall(Id-K, ( member(Id-_, B2), cle_coherence(Id, Freres, K) ), Coh),
    composer(Coh, B2, C), classer(C, G), classer(B2, G2), assertion(G == G2).

test(tete_vide_refusee, [throws(error(domain_error(groupe_de_tete_non_vide, []), _))]) :- bonus_coherence(a, [[]], _).
test(doublon_refuse, [throws(error(domain_error(identifiants_distincts, _), _))]) :- bonus_coherence(a, [[a, a]], _).
test(tete_non_close_refusee, [throws(error(instantiation_error, _))]) :- bonus_coherence(a, [[a, _]], _).

:- end_tests(coherence).

% =====================================================================================================================
% X7.7 : la diathèse (§ 4.1), les restrictions (trois valeurs), les clés
% =====================================================================================================================

% « the angel holds a sword » : 2 sujet de 3, 5 objet de 3
actif([mot(1, the, the, 'DET', [], 2, det, 0, 3), mot(2, angel, angel, 'NOUN', [], 3, nsubj, 4, 9),
       mot(3, holds, hold, 'VERB', ['VerbForm'='Fin'], 0, root, 10, 15), mot(4, a, a, 'DET', [], 5, det, 16, 17),
       mot(5, sword, sword, 'NOUN', [], 3, obj, 18, 23)]).
% « the saint is crowned by angels »
passif_ex([mot(1, saint, saint, 'NOUN', [], 3, 'nsubj:pass', 0, 5), mot(2, is, be, 'AUX', [], 3, 'aux:pass', 6, 8),
           mot(3, crowned, crown, 'VERB', ['VerbForm'='Part'], 0, root, 9, 16), mot(4, by, by, 'ADP', [], 5, case, 17, 19),
           mot(5, angels, angel, 'NOUN', [], 3, 'obl:agent', 20, 26)]).
% « a woman crowned by angels » (participe passé épithète) et « an angel holding a sword » (participe présent)
passif_reduit([mot(1, woman, woman, 'NOUN', [], 0, root, 0, 5),
               mot(2, crowned, crown, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 1, acl, 6, 13),
               mot(3, by, by, 'ADP', [], 4, case, 14, 16), mot(4, angels, angel, 'NOUN', [], 2, obl, 17, 23)]).
present_epithete([mot(1, angel, angel, 'NOUN', [], 0, root, 0, 5),
                  mot(2, holding, hold, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 1, acl, 6, 13),
                  mot(3, sword, sword, 'NOUN', [], 2, obj, 14, 19)]).
% « the woman who holds a mirror » : relative
relative_ex([mot(1, woman, woman, 'NOUN', [], 0, root, 0, 5), mot(2, who, who, 'PRON', ['PronType'='Rel'], 3, nsubj, 6, 9),
             mot(3, holds, hold, 'VERB', [], 1, 'acl:relcl', 10, 15), mot(4, mirror, mirror, 'NOUN', [], 3, obj, 16, 22)]).
% « a king and a queen kneel on the ground » : coordination et préposition
coordonnes([mot(1, king, king, 'NOUN', [], 5, nsubj, 0, 4), mot(2, and, and, 'CCONJ', [], 3, cc, 5, 8),
            mot(3, queen, queen, 'NOUN', [], 1, conj, 9, 14), mot(4, down, down, 'ADV', [], 5, advmod, 15, 19),
            mot(5, kneel, kneel, 'VERB', [], 0, root, 20, 25), mot(6, out, out, 'ADP', [], 8, case, 26, 29),
            mot(7, of, of, 'ADP', [], 6, fixed, 30, 32), mot(8, ground, ground, 'NOUN', [], 5, obl, 33, 39)]).

:- begin_tests(diathese).

test(actif_sujet_et_objet) :-
    actif(Ms), fonctions_d_argument(Ms, 2, A), fonctions_d_argument(Ms, 5, B),
    assertion(A == [verbe(3, non)-sujet]), assertion(B == [verbe(3, non)-objet]).

test(passif_sujet_est_objet_et_complement_d_agent_est_sujet) :-
    passif_ex(Ms), fonctions_d_argument(Ms, 1, A), fonctions_d_argument(Ms, 5, B),
    assertion(A == [verbe(3, non)-objet]), assertion(B == [verbe(3, non)-sujet]).

test(passif_reduit_le_nom_modifie_est_resolu_par_la_transitivite) :-
    passif_reduit(Ms), fonctions_d_argument(Ms, 1, A), assertion(A == [verbe(2, oui)-a1_ou_a2]),
    resoudre_fonction(a1_ou_a2, transitifs, F1), resoudre_fonction(a1_ou_a2, intransitifs, F2),
    resoudre_fonction(a1_ou_a2, les_deux, F3), resoudre_fonction(a1_ou_a2, aucun_cadre, F4),
    assertion(F1 == [objet]), assertion(F2 == [sujet]), assertion(F3 == [objet, sujet]), assertion(F4 == []).

% « by » sous un participe passif (obl) : argument a1, ou relation « by » (§ 4.2) : les deux
test(by_sous_passif_a_les_deux_lectures) :-
    passif_reduit(Ms0), Ms0 = [W, V0|R], V0 = mot(2, F, L, C, _, H, Rel, D, Fi),
    Ms = [W, mot(2, F, L, C, ['Voice'='Pass', 'Tense'='Past', 'VerbForm'='Part'], H, Rel, D, Fi)|R],
    fonctions_d_argument(Ms, 4, B), sort([verbe(2, non)-pp(by), verbe(2, non)-sujet], Attendu), assertion(B == Attendu).

test(participe_present_le_nom_est_sujet) :-
    present_epithete(Ms), fonctions_d_argument(Ms, 1, A), fonctions_d_argument(Ms, 3, B),
    assertion(A == [verbe(2, oui)-sujet]), assertion(B == [verbe(2, non)-objet]).

test(relative_l_antecedent_prend_la_fonction_du_pronom) :-
    relative_ex(Ms), fonctions_d_argument(Ms, 1, A), assertion(A == [verbe(3, non)-sujet]).

test(coordonne_prend_la_fonction_du_premier_et_preposition_multiple) :-
    coordonnes(Ms), fonctions_d_argument(Ms, 3, A), fonctions_d_argument(Ms, 8, B),
    assertion(A == [verbe(5, non)-sujet]), assertion(B == [verbe(5, non)-pp('out of')]).

test(nom_non_argument) :-
    actif(Ms), fonctions_d_argument(Ms, 4, A), assertion(A == []).

test(jeton_absent, [throws(error(existence_error(jeton, 99), _))]) :- actif(Ms), fonctions_d_argument(Ms, 99, _).

:- end_tests(diathese).

cadre_give([f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([]))),
            f(pp(preps([to])), role('Recipient', et([])))]).
cadre_prop([f(sujet, role('Agent', et([]))), verbe, f(objet, role('Theme', et([r(+, that_comp)])))]).
roles_give(['Agent'-ou([r(+, animate), r(+, organization)]), 'Theme'-et([r(+, concrete)]), 'Recipient'-et([])]).

% un monde de sens : le type d'un sens (personne, épée, idée, sans synset)
type_de(personne, T, V) :- ( memberchk(T, [animate, human, concrete, int_control]) -> V = vrai ; memberchk(T, [refl, plural]) -> V = inconnu ; V = faux ).
type_de(epee, T, V) :- ( T == concrete -> V = vrai ; V = faux ).
type_de(idee, T, V) :- ( T == abstract -> V = vrai ; V = faux ).
type_de(sans_synset, _, inconnu).

:- begin_tests(selection).

test(restrictions_de_la_position_sans_les_roles_sans_restriction) :-
    cadre_give(C), roles_give(R),
    restrictions_pour(sujet, [C], R, A), restrictions_pour(objet, [C], R, B), restrictions_pour(pp(to), [C], R, T),
    restrictions_pour(pp(from), [C], R, F),
    assertion(A == [ou([r(+, animate), r(+, organization)])]), assertion(B == [et([r(+, concrete)])]),
    assertion(T == []), assertion(F == []).

test(une_position_propositionnelle_n_est_pas_un_nom) :-
    cadre_prop(C), roles_give(R), restrictions_pour(objet, [C], R, A), assertion(A == []).

test(prepositions_de_classe_et_quelconques) :-
    C = [f(pp(classe(et([r(+, loc)]))), role('Recipient', et([]))), f(pp(quelconque), role('Agent', et([])))],
    R = ['Recipient'-et([r(+, concrete)]), 'Agent'-et([r(+, animate)])],
    restrictions_pour(pp(near), [C], R, A), assertion(A == [et([r(+, animate)]), et([r(+, concrete)])]).

test(trois_valeurs) :-
    satisfait(et([r(+, animate), r(-, region)]), type_de(personne), V1),
    satisfait(r(-, animate), type_de(personne), V2),
    satisfait(et([r(+, animate), r(+, plural)]), type_de(personne), V3),
    satisfait(ou([r(+, organization), r(+, plural)]), type_de(personne), V4),
    satisfait(ou([r(+, animate), r(+, plural)]), type_de(personne), V5),
    satisfait(r(+, animate), type_de(sans_synset), V6),
    assertion([V1, V2, V3, V4, V5, V6] == [vrai, faux, inconnu, inconnu, vrai, inconnu]).

% une restriction d'animé préfère la personne, puis l'inconnu, puis le reste, et ne retire rien
test(cle_classe_sans_retirer) :-
    Att = [et([r(+, animate)])],
    findall(S-K, ( member(S, [epee, idee, personne, sans_synset]), cle_selection(Att, type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[personne], [sans_synset], [epee, idee]]),
    union_des_groupes(Gs, U), assertion(U == [epee, idee, personne, sans_synset]).

% une personnification : le seul sens abstrait reste candidat quand aucun sens ne satisfait la restriction
test(personnification_le_sens_abstrait_n_est_pas_exclu) :-
    Att = [et([r(+, animate)])],
    cle_selection(Att, type_de(idee), K), assertion(K == sel(2)),
    classer([idee-K], Gs), assertion(Gs == [[idee]]).

test(sans_attente_abstention) :-
    findall(S-K, ( member(S, [epee, idee, personne]), cle_selection([], type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(abstention(Gs)).

test(invariance_a_l_ordre, [forall(between(1, 20, I))]) :-
    set_random(seed(I)),
    Att0 = [et([r(+, animate)]), et([r(+, concrete)])], random_permutation(Att0, Att),
    random_permutation([epee, idee, personne, sans_synset], Ids),
    findall(S-K, ( member(S, Ids), cle_selection(Att, type_de(S), K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[epee, personne], [sans_synset], [idee]]).

test(deterministe, [nondet]) :-
    findall(K, cle_selection([et([r(+, animate)])], type_de(personne), K), Ks), assertion(Ks == [sel(0)]).

test(correspondance_des_types_bien_formee) :-
    findall(T, types_synsets(T, _), Ts), sort(Ts, S), length(Ts, N), length(S, N),
    forall(types_synsets(_, Ss),
           ( assertion(Ss = [_|_]), forall(member(X, Ss), assertion(re_match("^wn30:[0-9]{8}-n$", X))) )),
    assertion(\+ types_synsets(plural, _)), assertion(\+ types_synsets(refl, _)).

:- end_tests(selection).

% =====================================================================================================================
% rôles et structure argumentative
% =====================================================================================================================

intransitif(cadre(somebody, [])).
transitif(cadre(somebody, [objet(something)])).
chose(cadre(something, [])).
double(cadre(somebody, [objet(somebody), objet(something)])).
a_to(cadre(somebody, [objet(something), pp(to, somebody)])).
avec(cadre(somebody, [objet(somebody), pp(with, something)])).

:- begin_tests(roles).

test(valence) :-
    intransitif(I), transitif(T),
    assertion(cadre_compatible(I, present([somebody]), absent)),
    assertion(\+ cadre_compatible(I, present([somebody]), present([something]))),
    assertion(cadre_compatible(T, present([somebody]), present([something]))),
    assertion(\+ cadre_compatible(T, present([somebody]), absent)),
    assertion(cadre_compatible(T, absent, present([something]))).

test(sorte_du_sujet_par_il_existe) :-
    intransitif(I), chose(C),
    assertion(cadre_compatible(I, present([something, somebody]), absent)),   % « il existe un sens »
    assertion(\+ cadre_compatible(I, present([something]), absent)),
    assertion(cadre_compatible(C, present([something]), absent)),
    assertion(\+ cadre_compatible(C, present([somebody]), absent)).

test(cle_verbe_trois_rangs) :-
    intransitif(I), transitif(T),
    cle_verbe([I, T], present([somebody]), absent, K0), cle_verbe([], present([somebody]), absent, K1),
    cle_verbe([T], present([somebody]), absent, K2),
    assertion([K0, K1, K2] == [rv(0), rv(1), rv(2)]).

test(cle_verbe_ne_retire_rien_et_abstention) :-
    intransitif(I), transitif(T), chose(C),
    Senses = [s1-[I], s2-[T], s3-[], s4-[C]],
    findall(S-K, ( member(S-Cs, Senses), cle_verbe(Cs, present([somebody]), absent, K) ), Ps),
    classer(Ps, Gs), assertion(Gs == [[s1], [s3], [s2, s4]]), union_des_groupes(Gs, U), assertion(U == [s1, s2, s3, s4]),
    random_permutation(Ps, Ps2), classer(Ps2, G2), assertion(G2 == Gs).

test(sortes_attendues_par_position) :-
    double(D), a_to(A), avec(W), transitif(T), chose(C),
    sortes_attendues(agent, [T, C], S1), sortes_attendues(agent, [T], S2), sortes_attendues(patient, [T], S3),
    sortes_attendues(destinataire, [D, A], S4), sortes_attendues(instrument, [W], S5), sortes_attendues(lieu, [W], S6),
    assertion(S1 == [somebody, something]), assertion(S2 == [somebody]), assertion(S3 == [something]),
    assertion(S4 == [somebody]), assertion(S5 == [something]), assertion(S6 == []).

test(cle_nom) :-
    cle_nom([somebody], somebody, A), cle_nom([somebody], inconnu, B), cle_nom([somebody], something, C),
    cle_nom([somebody, something], something, D), cle_nom([], something, E),
    assertion([A, B, C, D, E] == [rn(0), rn(1), rn(2), rn(0), rn(0)]).

test(cadre_mal_forme_refuse, [throws(error(domain_error(sorte_de_cadre, x), _))]) :-
    cadre_compatible(cadre(x, []), present([somebody]), absent).

:- end_tests(roles).
