/*  Tests de développement de la distribution des alternatives des classes (oedipamaas/socle/distribution_classe.pl, PR-2a v0.2),
    écrits par l'implémenteur : ils ne remplacent pas les tests de spécification (test_ou_distribue_spec*.pl). Sans base : analyses
    synthétiques, segments et branches donnés à la main. mots([Forme-Cat-Tete-Relation, …]) ; le lemme est la forme, sauf
    Forme/Lemme ; « pl » en tête de la relation marque un nom pluriel.  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/socle/distribution_classe').
:- encoding(utf8).

mots(Specs, Ms) :- foldl(mot_, Specs, Ms, 1, _).
mot_(F0-C-H-D0, mot(I, F, L, C, Tr, H, D, I, I), I, I1) :-
    ( F0 = F/L -> true ; F = F0, L = F0 ), ( D0 = pl(D) -> Tr = ['Number'='Plur'] ; D = D0, Tr = [] ), I1 is I + 1.

% les segments : listes de rangs ; les branches : Cs-[]-Segment
ref(Lg, Specs, Rangs, Branches, Ref) :-
    mots(Specs, Ms), maplist(segment(Ms), Rangs, Ss), maplist([Cs, S, Cs-[]-S]>>true, Branches, Ss, Alts),
    alternatives(Lg, Ms, Ss, Ss, Alts, Ref).
segment(Ms, Is, S) :- maplist(rang(Ms), Is, S).
rang(Ms, I, M) :- nth1(I, Ms, M).

peinture(fr, [peinture-'NOUN'-0-root, du-'DET'-3-det, corps-'NOUN'-1-nmod, ou-'CCONJ'-6-cc, D-'DET'-6-det, visage-'NOUN'-1-conj], D).
branches([[type(v(e_1_1), peinture), relation(v(e_1_1), de, v(e_1_3)), type(v(e_1_3), corps)], [type(v(e_1_6), visage)]]).

:- begin_tests(distribution_classe).

test(e1_meme_marqueur) :-
    peinture(fr, S, du), branches(Bs), ref(fr, S, [[1, 2, 3], [5, 6]], Bs, reformulation([_, B2], [])),
    B2 == [type(v(e_1_1), peinture), relation(v(e_1_1), de, v(e_1_6)), type(v(e_1_6), visage)].
test(e1_des_exclu) :-
    peinture(fr, S, des), branches(Bs), ref(fr, S, [[1, 2, 3], [5, 6]], Bs, reformulation(Bs2, [coordination_non_resolue(_)])),
    Bs2 == Bs.
test(tete_distribuee_au_conj_du_complement) :-
    ref(en, [painting-'NOUN'-0-root, of-'ADP'-3-case, body-'NOUN'-1-nmod, or-'CCONJ'-5-cc, face-'NOUN'-3-conj], [[1, 2, 3], [5]],
        [[type(v(e_1_1), painting), type(v(e_1_3), body), relation(v(e_1_1), of, v(e_1_3))], [type(v(e_1_5), face)]],
        reformulation([_, B2], [])),
    B2 == [type(v(e_1_1), painting), relation(v(e_1_1), of, v(e_1_5)), type(v(e_1_5), face)].
test(relation_non_lue_jamais_le_type_seul) :-
    ref(en, [painting-'NOUN'-0-root, of-'ADP'-3-case, body-'NOUN'-1-nmod, or-'CCONJ'-5-cc, face-'NOUN'-3-conj], [[1, 2, 3], [5]],
        [[type(v(e_1_1), painting), type(v(e_1_3), body)], [type(v(e_1_5), face)]], reformulation(Bs, [coordination_non_resolue(_)])),
    Bs == [[type(v(e_1_1), painting), type(v(e_1_3), body)], [type(v(e_1_5), face)]].
test(complement_partage) :-
    ref(en, [banquets-'NOUN'-0-root, (',')-'PUNCT'-3-punct, feasts-'NOUN'-1-conj, of-'ADP'-5-case, gods-'NOUN'-3-nmod],
        [[1], [3, 4, 5]], [[type(v(e_1_1), banquet)], [type(v(e_1_3), feast)]], reformulation(_, [coordination_non_resolue(_)])).
test(gouverneur_conjoint) :-
    ref(en, [a-'NOUN'-0-root, and-'CCONJ'-3-cc, angel-'NOUN'-1-conj, with-'ADP'-5-case, sceptre-'NOUN'-3-nmod, or-'CCONJ'-7-cc,
             globe-'NOUN'-5-conj], [[1], [3, 4, 5], [7]],
        [[type(v(e_1_1), a)], [type(v(e_1_3), angel), relation(v(e_1_3), with, v(e_1_5))], [type(v(e_1_7), globe)]],
        reformulation(_, [coordination_non_resolue(_)])).
test(tetes_autonomes_inchangees, Ref == aucune) :-
    ref(en, [birth-'NOUN'-0-root, (',')-'PUNCT'-3-punct, infancy-'NOUN'-1-conj], [[1], [3]],
        [[type(v(e_1_1), birth)], [type(v(e_1_3), infancy)]], Ref).
test(lemme_douteux_retire, Bs == [[type(v(e_1_1), vigile)]]) :-
    ref(fr, [vigiles/vigile-'NOUN'-0-pl(root), ou-'CCONJ'-3-cc, matines/matin-'NOUN'-1-pl(conj)], [[1], [3]],
        [[type(v(e_1_1), vigile)], [type(v(e_1_3), matin)]], reformulation(Bs, [alternative_lemme_douteux(matines)])).
test(lemme_egal_a_la_forme_garde, Ref == aucune) :-
    ref(fr, [fiançailles-'NOUN'-0-pl(root), et-'CCONJ'-3-cc, mariage-'NOUN'-1-conj], [[1], [3]],
        [[type(v(e_1_1), fiançailles)], [type(v(e_1_3), mariage)]], Ref).

union(requete('X', ou([type(v(a), b), type(v(c), d)]))).
test(statut_jamais_releve, [St1, St2] == [compilee, partielle]) :-
    union(S), Ref = reformulation([[type(v(a), x)], [type(v(c), y)]], []),
    reformuler(Ref, compilee, [], S, n, St1, _, _, n), reformuler(Ref, partielle, [non_lie([])], S, n, St2, _, _, n).
test(raison_rend_partielle, St-Rs-F == partielle-[coordination_non_resolue([t])]-type(v(a), x)) :-
    union(S), reformuler(reformulation([[type(v(a), x)]], [coordination_non_resolue([t])]), compilee, [], S, n,
                         St, Rs, requete(_, F), _).
test(plus_de_branche, St-S1-N == non_prise_en_charge-aucune-aucune) :-
    union(S), reformuler(reformulation([], [alternative_lemme_douteux(matines)]), compilee, [], S, S, St, _, S1, N).

:- end_tests(distribution_classe).
