/*  R-ANT : l'événement antérieur dans le lecteur (decision de l'orchestrateur du 07/12 ; docs/ASSERTIONS.md,
    « L'antériorité »). Écrits par l'ingénieur qui a implémenté la règle, sur des analyses en dépendances faites à la
    main (aucun analyseur) : un test par marqueur, par non-marqueur, par effet (E2 à E6), par genre, et le défaut annexe
    de mondes.pl (chaque événement requalifié selon sa propre entrée). Le noyau n'est pas chargé : sa part (un événement
    qui n'est pas `affirme` n'est pas un appui) est celle de assertions:admissible/2, qui en est la définition.  */
:- use_module('../../oedipamaas/socle/interpretation').
:- use_module('../../oedipamaas/socle/assertions').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% --- l'analyse : chaque mot w(Forme, Lemme, Catégorie, Traits, Tête, Relation) ; le texte est les formes jointes ------------
texte_de(Ws, Texte) :- findall(Fo, member(w(Fo, _, _, _, _, _), Ws), Fos), atomic_list_concat(Fos, ' ', A), atom_string(A, Texte).
phrase_de(Texte, Ws, phrase(Ms)) :- mots(Ws, Texte, 1, 0, Ms).
mots([], _, _, _, []).
mots([w(Fo, Le, C, Tr, H, R)|Ws], Texte, I, P0, [mot(I, Fo, Le, C, Tr, H, R, D, F)|Ms]) :-
    sub_atom(Texte, D, L, _, Fo), D >= P0, !, F is D + L, I1 is I + 1, mots(Ws, Texte, I1, F, Ms).

% lire(+Langue, +Genre, +Refonte, +Ws, -Fs) ; Refonte : oui (OEDIPAMAAS_REFONTE=1) ou non
lire(Langue, Genre, Refonte, Ws, Fs) :-
    texte_de(Ws, Texte), phrase_de(Texte, Ws, P),
    (   Refonte == oui -> setenv('OEDIPAMAAS_REFONTE', '1') ; unsetenv('OEDIPAMAAS_REFONTE') ),
    call_cleanup(once(interpretation:interpreter(Texte, Langue, Genre, [P], Fs)), unsetenv('OEDIPAMAAS_REFONTE')).
lire(Langue, Ws, Fs) :- lire(Langue, description, non, Ws, Fs).

modalite(Fs, A, M) :- memberchk(modalite(A, M0), Fs), !, M = M0.
polarite(Fs, A, P) :- memberchk(polarite(A, P0), Fs), !, P = P0.
% l'événement dont le lemme est L (un seul par phrase dans ces textes)
evt(Fs, L, V) :- memberchk(evenement(V, L, _), Fs), !.

% --- les phrases ----------------------------------------------------------------------------------------------------
fin_pres(['Tense'='Pres', 'VerbForm'='Fin']).
part(['Tense'='Past', 'VerbForm'='Part']).

% « Salome , <aux> danced before Herod , receives the head . » (danced : v_1_4, receives : v_1_8)
en_parfait(Aux, Ws) :-
    part(Pp), fin_pres(Pr),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct), Aux,
           w(danced, dance, 'VERB', Pp, 0, root), w(before, before, 'ADP', [], 6, case),
           w('Herod', 'Herod', 'PROPN', [], 4, obl), w(',', ',', 'PUNCT', [], 8, punct),
           w(receives, receive, 'VERB', Pr, 4, conj), w(the, the, 'DET', [], 10, det), w(head, head, 'NOUN', [], 8, obj),
           w('.', '.', 'PUNCT', [], 4, punct) ].
aux_en(having, w(having, have, 'AUX', ['VerbForm'='Ger'], 4, aux)).
aux_en(had, w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 4, aux)).
aux_en(has, w(has, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).
aux_en(have, w(have, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).
aux_en(will, w(will, will, 'AUX', ['VerbForm'='Fin'], 4, aux)).

% « After Nicodemus <V> the nail , Joseph lowers the body . » : V = has drawn (v_1_4), draws (v_1_3), drew (v_1_3)
en_after(has_drawn, Ws) :- part(Pp), fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 4, mark), w('Nicodemus', 'Nicodemus', 'PROPN', [], 4, nsubj),
           w(has, have, 'AUX', Pr, 4, aux), w(drawn, draw, 'VERB', Pp, 9, advcl), w(the, the, 'DET', [], 6, det),
           w(nail, nail, 'NOUN', [], 4, obj), w(',', ',', 'PUNCT', [], 9, punct), w('Joseph', 'Joseph', 'PROPN', [], 9, nsubj),
           w(lowers, lower, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 11, det), w(body, body, 'NOUN', [], 9, obj) ].
en_after(draws, Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 3, mark), w('Nicodemus', 'Nicodemus', 'PROPN', [], 3, nsubj),
           w(draws, draw, 'VERB', Pr, 8, advcl), w(the, the, 'DET', [], 5, det), w(nail, nail, 'NOUN', [], 3, obj),
           w(',', ',', 'PUNCT', [], 8, punct), w('Joseph', 'Joseph', 'PROPN', [], 8, nsubj),
           w(lowers, lower, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 10, det), w(body, body, 'NOUN', [], 8, obj) ].
en_after(drew, Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 3, mark), w('Nicodemus', 'Nicodemus', 'PROPN', [], 3, nsubj),
           w(drew, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Fin'], 8, advcl), w(the, the, 'DET', [], 5, det),
           w(nail, nail, 'NOUN', [], 3, obj), w(',', ',', 'PUNCT', [], 8, punct), w('Joseph', 'Joseph', 'PROPN', [], 8, nsubj),
           w(lowers, lower, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 10, det), w(body, body, 'NOUN', [], 8, obj) ].
en_after(drawing, Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 2, mark), w(drawing, draw, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 7, advcl),
           w(the, the, 'DET', [], 4, det), w(nail, nail, 'NOUN', [], 2, obj), w(',', ',', 'PUNCT', [], 7, punct),
           w('Nicodemus', 'Nicodemus', 'PROPN', [], 7, nsubj), w(hands, hand, 'VERB', Pr, 0, root),
           w(the, the, 'DET', [], 9, det), w(body, body, 'NOUN', [], 7, obj) ].

% « Salome , <aux> danced before Herod , receives the head . » en français
fr_parfait(Aux, Ws) :-
    part(Pp), fin_pres(Pr),
    Ws = [ w('Salomé', 'Salomé', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct), Aux,
           w(dansé, danser, 'VERB', Pp, 0, root), w(devant, devant, 'ADP', [], 6, case),
           w('Hérode', 'Hérode', 'PROPN', [], 4, obl), w(',', ',', 'PUNCT', [], 8, punct),
           w(reçoit, recevoir, 'VERB', Pr, 4, conj), w(la, le, 'DET', [], 10, det), w(tête, tête, 'NOUN', [], 8, obj),
           w('.', '.', 'PUNCT', [], 4, punct) ].
aux_fr(ayant, w(ayant, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Part'], 4, aux)).
aux_fr(avait, w(avait, avoir, 'AUX', ['Tense'='Imp', 'VerbForm'='Fin'], 4, aux)).
aux_fr(avaient, w(avaient, avoir, 'AUX', ['Tense'='Imp', 'VerbForm'='Fin'], 4, aux)).
aux_fr(eut, w(eut, avoir, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 4, aux)).
aux_fr(a, w(a, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).
aux_fr(ont, w(ont, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).
aux_fr(aura, w(aura, avoir, 'AUX', ['Tense'='Fut', 'VerbForm'='Fin'], 4, aux)).
aux_fr(est, w(est, être, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).

% « Après avoir dansé devant Hérode , Salomé reçoit la tête . » (dansé : v_1_3)
fr_apres_avoir(Ws) :- part(Pp), fin_pres(Pr),
    Ws = [ w('Après', après, 'ADP', [], 3, mark), w(avoir, avoir, 'AUX', ['VerbForm'='Inf'], 3, 'aux:tense'),
           w(dansé, danser, 'VERB', Pp, 8, advcl), w(devant, devant, 'ADP', [], 5, case), w('Hérode', 'Hérode', 'PROPN', [], 3, obl),
           w(',', ',', 'PUNCT', [], 8, punct), w('Salomé', 'Salomé', 'PROPN', [], 8, nsubj),
           w(reçoit, recevoir, 'VERB', Pr, 0, root), w(la, le, 'DET', [], 10, det), w(tête, tête, 'NOUN', [], 8, obj) ].
% « Après que Salomé a dansé devant Hérode , Hérode regarde ailleurs . » (dansé : v_1_5) ; ou « Après que Salomé danse » (danse : v_1_5)
fr_apres_que(a_danse, Ws) :- part(Pp), fin_pres(Pr),
    Ws = [ w('Après', après, 'ADP', [], 5, mark), w(que, que, 'SCONJ', [], 1, fixed), w('Salomé', 'Salomé', 'PROPN', [], 5, nsubj),
           w(a, avoir, 'AUX', Pr, 5, aux), w(dansé, danser, 'VERB', Pp, 10, advcl), w(devant, devant, 'ADP', [], 7, case),
           w('Hérode', 'Hérode', 'PROPN', [], 5, obl), w(',', ',', 'PUNCT', [], 10, punct),
           w('Hérode', 'Hérode', 'PROPN', [], 10, nsubj), w(regarde, regarder, 'VERB', Pr, 0, root),
           w(ailleurs, ailleurs, 'ADV', [], 10, advmod) ].
fr_apres_que(danse, Ws) :- fin_pres(Pr),
    Ws = [ w('Après', après, 'ADP', [], 4, mark), w(que, que, 'SCONJ', [], 1, fixed), w('Salomé', 'Salomé', 'PROPN', [], 4, nsubj),
           w(danse, danser, 'VERB', Pr, 7, advcl), w(',', ',', 'PUNCT', [], 7, punct),
           w('Hérode', 'Hérode', 'PROPN', [], 7, nsubj), w(regarde, regarder, 'VERB', Pr, 0, root),
           w(ailleurs, ailleurs, 'ADV', [], 7, advmod) ].
% « Hérode est assis à table . » : être + participe, avec un complément (assis : v_1_3)
fr_est_assis(Ws) :- fin_pres(Pr),
    Ws = [ w('Hérode', 'Hérode', 'PROPN', [], 3, nsubj), w(est, être, 'AUX', Pr, 3, aux),
           w(assis, asseoir, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root), w(à, à, 'ADP', [], 5, case),
           w(table, table, 'NOUN', [], 3, obl) ].
% « Salomé , ayant été tuée par Hérode , … » (passif parfait ; tuée : v_1_5)
fr_passif_parfait(Ws) :-
    Ws = [ w('Salomé', 'Salomé', 'PROPN', [], 5, 'nsubj:pass'), w(',', ',', 'PUNCT', [], 5, punct),
           w(ayant, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Part'], 5, aux), w(été, être, 'AUX', ['VerbForm'='Part'], 5, 'aux:pass'),
           w(tuée, tuer, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root), w(par, par, 'ADP', [], 7, case),
           w('Hérode', 'Hérode', 'PROPN', [], 5, 'obl:agent') ].
% « The man <aux> been beaten by Herod . » (passif parfait ; beaten : v_1_5)
en_passif_parfait(Aux, Ws) :-
    Ws = [ w('The', the, 'DET', [], 2, det), w(man, man, 'NOUN', [], 5, 'nsubj:pass'), Aux, w(been, be, 'AUX', ['VerbForm'='Part'], 5, 'aux:pass'),
           w(beaten, beat, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 0, root), w(by, by, 'ADP', [], 7, case),
           w('Herod', 'Herod', 'PROPN', [], 5, 'obl:agent') ].
aux_pp(has, w(has, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 5, aux)).
aux_pp(had, w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 5, aux)).
aux_pp(having, w(having, have, 'AUX', ['VerbForm'='Ger'], 5, aux)).

% « Salome dancing before Herod . » : participe présent (dancing : v_1_2) ; « Salome dances before Herod . »
en_dancing(Ws) :- Ws = [ w('Salome', 'Salome', 'PROPN', [], 0, root), w(dancing, dance, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 1, acl),
                         w(before, before, 'ADP', [], 4, case), w('Herod', 'Herod', 'PROPN', [], 2, obl) ].
en_dances(Ws) :- fin_pres(Pr), Ws = [ w('Salome', 'Salome', 'PROPN', [], 2, nsubj), w(dances, dance, 'VERB', Pr, 0, root),
                                      w(before, before, 'ADP', [], 4, case), w('Herod', 'Herod', 'PROPN', [], 2, obl) ].

:- begin_tests(anteriorite).

% --- Le vocabulaire fermé (D3-b) ----------------------------------------------------------------------------------------
test(valeur_dans_le_vocabulaire, [true(Es == [])]) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs), assertions:valider(Fs, Es).
test(valeur_refusee_si_inconnue, [true(Es \== [])]) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs0),
    once(select(modalite(v_1_4, anterieur), Fs0, modalite(v_1_4, hier), Fs)), assertions:valider(Fs, Es), !.

% --- Les marqueurs (D1 a) : l'événement est `anterieur`, positif, sans assertion négative -----------------------------
test(marqueur_en, [forall(member(A, [having, had])), true(M-P == anterieur-pos)]) :-
    aux_en(A, W), en_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(marqueur_fr, [forall(member(A, [ayant, avait, avaient, eut])), true(M-P == anterieur-pos)]) :-
    aux_fr(A, W), fr_parfait(W, Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(marqueur_apres_avoir, [true(M-P == anterieur-pos)]) :-
    fr_apres_avoir(Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(marqueur_apres_que, [true(M == anterieur)]) :-
    fr_apres_que(a_danse, Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M).
test(marqueur_after, [forall(member(S, [has_drawn, drew, drawing])), true(M-P == anterieur-pos)]) :-
    en_after(S, Ws), lire(en, Ws, Fs), evt(Fs, draw, V), modalite(Fs, V, M), polarite(Fs, V, P).
% la principale de la subordonnée after / après n'est pas marquée
test(principale_de_after, [forall(member(S, [has_drawn, drew, draws]))]) :-
    en_after(S, Ws), lire(en, Ws, Fs), evt(Fs, lower, V), modalite(Fs, V, affirme).
test(principale_de_apres, [true(M == affirme)]) :-
    fr_apres_avoir(Ws), lire(fr, Ws, Fs), evt(Fs, recevoir, V), modalite(Fs, V, M).

% --- Les non-marqueurs : rien ne change (qualificatifs par défaut) -----------------------------------------------------
test(non_marqueur_parfait_present_en, [forall(member(A, [has, have])), true(M == affirme)]) :-
    aux_en(A, W), en_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
test(non_marqueur_parfait_present_fr, [forall(member(A, [a, ont])), true(M == affirme)]) :-
    aux_fr(A, W), fr_parfait(W, Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M).
test(non_marqueur_futur, [true(M == affirme)]) :-
    aux_fr(aura, W), fr_parfait(W, Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M).
test(non_marqueur_etre_participe, [true(M == affirme)]) :-
    fr_est_assis(Ws), lire(fr, Ws, Fs), evt(Fs, asseoir, V), modalite(Fs, V, M).
test(non_marqueur_participe_present_et_present, [forall(member(S, [dancing, dances])), true(M == affirme)]) :-
    (   S == dancing -> en_dancing(Ws) ; en_dances(Ws) ), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
% D6 : after / après + présent fini n'est pas marqué (narration continue)
test(after_present_fini, [true(M == affirme)]) :-
    en_after(draws, Ws), lire(en, Ws, Fs), evt(Fs, draw, V), modalite(Fs, V, M).
test(apres_que_present_fini, [true(M == affirme)]) :-
    fr_apres_que(danse, Ws), lire(fr, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M).
% le passif parfait n'est pas marqué (D1)
test(passif_parfait_en, [forall(member(A, [has, had, having])), true(M == affirme)]) :-
    aux_pp(A, W), en_passif_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, beat, V), modalite(Fs, V, M).
test(passif_parfait_fr, [true(M == affirme)]) :-
    fr_passif_parfait(Ws), lire(fr, Ws, Fs), evt(Fs, tuer, V), modalite(Fs, V, M).

% --- E2 : jamais de négation ; E5 : les entités et les noms gardent leurs qualificatifs ------------------------------
test(e2_aucune_assertion_negative, [forall(member(A, [having, had]))]) :-
    aux_en(A, W), en_parfait(W, Ws), lire(en, Ws, Fs),
    \+ member(polarite(_, neg), Fs), \+ ( member(F, Fs), F =.. [N|_], sub_atom(N, 0, _, _, neg) ).
test(e2_pas_un_appui_ni_une_contradiction, [true(Adm-Co == []-[])]) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, dance, V),
    findall(V, assertions:admissible(Fs, V), Adm), findall(V, assertions:contredit(Fs, V), Co).
test(e2_l_autre_evenement_reste_un_appui) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, receive, V), once(assertions:admissible(Fs, V)).
test(e5_entites_et_noms_inchanges) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs),
    forall(( member(F, Fs), ( F = entite(A, _, _) ; F = nom(A, _, _, _) ) ),
           ( modalite(Fs, A, affirme), polarite(Fs, A, pos), memberchk(portee(A, represente), Fs) )).
% la règle n'ajoute et n'enlève que la modalité du verbe : toutes les autres assertions sont celles du parfait présent
test(seul_le_verbe_change) :-
    aux_en(having, W1), en_parfait(W1, Ws1), lire(en, Ws1, Fs1),
    aux_en(has, W2), en_parfait(W2, Ws2), lire(en, Ws2, Fs2),
    findall(F, ( member(F, Fs1), F \= texte(_), F \= passage(_, _, _), F \= nom(_, _, _, _), F \= incompris(_, _) ), S1),
    findall(F, ( member(F, Fs2), F \= texte(_), F \= passage(_, _, _), F \= nom(_, _, _, _), F \= incompris(_, _) ), S2),
    subtract(S1, S2, D1), subtract(S2, S1, D2),
    D1 == [modalite(v_1_4, anterieur)], D2 == [modalite(v_1_4, affirme)].

% --- E3 : aucun héritage ----------------------------------------------------------------------------------------------
% « Salome , having danced while Herod watches . » : watches (advcl de danced) reste présent ; l'objet de « broken » aussi
test(e3_pas_d_heritage_advcl, [true(M == affirme)]) :- fin_pres(Pr), part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct),
           w(having, have, 'AUX', ['VerbForm'='Ger'], 4, aux), w(danced, dance, 'VERB', Pp, 0, root),
           w(before, before, 'ADP', [], 6, case), w('Herod', 'Herod', 'PROPN', [], 4, obl),
           w(while, while, 'SCONJ', [], 9, mark), w('Herod', 'Herod', 'PROPN', [], 9, nsubj),
           w(watches, watch, 'VERB', Pr, 4, advcl) ],
    lire(en, Ws, Fs), evt(Fs, dance, V0), modalite(Fs, V0, anterieur), evt(Fs, watch, V), modalite(Fs, V, M).
test(e3_pas_d_heritage_objet_ni_oblique) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct),
           w(having, have, 'AUX', ['VerbForm'='Ger'], 4, aux), w(broken, break, 'VERB', Pp, 0, root),
           w(the, the, 'DET', [], 6, det), w(jar, jar, 'NOUN', [], 4, obj), w(on, on, 'ADP', [], 8, case),
           w(floor, floor, 'NOUN', [], 4, obl) ],
    lire(en, Ws, Fs), evt(Fs, break, V0), modalite(Fs, V0, anterieur),
    findall(E, member(entite(E, _, _), Fs), Es), Es \== [], forall(member(E, Es), modalite(Fs, E, affirme)).
% « Salome , having danced , receives » : receives (conj de danced) n'hérite pas non plus (E6 : autre événement)
test(e3_e6_conjoint_reste_present, [true(M == affirme)]) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, receive, V), modalite(Fs, V, M).
% E6 : un second événement de même lemme, non marqué, reste présent
test(e6_meme_lemme_non_marque, [true(Ms == [affirme, anterieur])]) :- part(Pp), fin_pres(Pr),
    Ws = [ w('Salomé', 'Salomé', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct),
           w(ayant, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Part'], 4, aux), w(dansé, danser, 'VERB', Pp, 0, root),
           w(devant, devant, 'ADP', [], 6, case), w('Hérode', 'Hérode', 'PROPN', [], 4, obl),
           w(',', ',', 'PUNCT', [], 4, punct), w(la, le, 'DET', [], 10, det), w(même, même, 'ADJ', [], 10, amod),
           w('Salomé', 'Salomé', 'PROPN', [], 11, nsubj), w(danse, danser, 'VERB', Pr, 4, conj) ],
    lire(fr, Ws, Fs), findall(V-M, ( member(evenement(V, danser, _), Fs), modalite(Fs, V, M) ), VMs),
    findall(M, member(_-M, VMs), Ms0), msort(Ms0, Ms).

% --- E4 : priorité aux modalités déjà non `affirme` ---------------------------------------------------------------------
test(e4_possible_conserve, [true(M == possible)]) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 5, nsubj), w(',', ',', 'PUNCT', [], 5, punct),
           w(having, have, 'AUX', ['VerbForm'='Ger'], 5, aux), w(possibly, possibly, 'ADV', [], 5, advmod),
           w(danced, dance, 'VERB', Pp, 0, root), w(before, before, 'ADP', [], 7, case), w('Herod', 'Herod', 'PROPN', [], 5, obl) ],
    lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
test(e4_ancien_conserve, [true(M == ancien)]) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 5, nsubj), w(',', ',', 'PUNCT', [], 5, punct),
           w(having, have, 'AUX', ['VerbForm'='Ger'], 5, aux), w(formerly, formerly, 'ADV', [], 5, advmod),
           w(danced, dance, 'VERB', Pp, 0, root), w(before, before, 'ADP', [], 7, case), w('Herod', 'Herod', 'PROPN', [], 5, obl) ],
    lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
test(e4_modal_conserve, [true(M == possible)]) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(may, may, 'AUX', ['VerbForm'='Fin'], 4, aux),
           w(have, have, 'AUX', ['VerbForm'='Inf'], 4, aux), w(danced, dance, 'VERB', Pp, 0, root),
           w(before, before, 'ADP', [], 6, case), w('Herod', 'Herod', 'PROPN', [], 4, obl) ],
    lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
% un verbe nié et antérieur : la polarité est celle du texte (neg) ; la règle ne l'écrit pas, et n'est pas un appui négatif
test(verbe_nie_et_anterieur, [true(P-M == neg-anterieur)]) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 5, nsubj), w(',', ',', 'PUNCT', [], 5, punct), w(not, not, 'PART', [], 5, advmod),
           w(having, have, 'AUX', ['VerbForm'='Ger'], 5, aux), w(danced, dance, 'VERB', Pp, 0, root),
           w(before, before, 'ADP', [], 7, case), w('Herod', 'Herod', 'PROPN', [], 5, obl) ],
    lire(en, Ws, Fs), evt(Fs, dance, V), polarite(Fs, V, P), modalite(Fs, V, M).

% --- R2 : sous after / après, le passif parfait est marqué ; tout présent fini ne l'est pas ----------------------------
% « After the nail <aux> been drawn by Nicodemus , Joseph lowers the body . » (drawn : v_1_6, lowers : v_1_11)
en_after_passif_parfait(Aux, Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 6, mark), w(the, the, 'DET', [], 3, det), w(nail, nail, 'NOUN', [], 6, 'nsubj:pass'),
           Aux, w(been, be, 'AUX', ['VerbForm'='Part'], 6, 'aux:pass'),
           w(drawn, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 11, advcl),
           w(by, by, 'ADP', [], 8, case), w('Nicodemus', 'Nicodemus', 'PROPN', [], 6, 'obl:agent'), w(',', ',', 'PUNCT', [], 11, punct),
           w('Joseph', 'Joseph', 'PROPN', [], 11, nsubj), w(lowers, lower, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 13, det),
           w(body, body, 'NOUN', [], 11, obj) ].
aux_apres_pp(has, w(has, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 6, aux)).
aux_apres_pp(had, w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 6, aux)).
aux_apres_pp(having, w(having, have, 'AUX', ['VerbForm'='Ger'], 6, aux)).
% « After the nail is drawn by Nicodemus , Joseph lowers the body . » : passif présent fini (drawn : v_1_5)
en_after_passif_present(Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 5, mark), w(the, the, 'DET', [], 3, det), w(nail, nail, 'NOUN', [], 5, 'nsubj:pass'),
           w(is, be, 'AUX', Pr, 5, 'aux:pass'),
           w(drawn, draw, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 10, advcl),
           w(by, by, 'ADP', [], 7, case), w('Nicodemus', 'Nicodemus', 'PROPN', [], 5, 'obl:agent'), w(',', ',', 'PUNCT', [], 10, punct),
           w('Joseph', 'Joseph', 'PROPN', [], 10, nsubj), w(lowers, lower, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 12, det),
           w(body, body, 'NOUN', [], 10, obj) ].
% « After Salome is dancing before Herod , Joseph weeps . » : progressif présent fini (dancing : v_1_4)
en_after_progressif(Ws) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 4, mark), w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(is, be, 'AUX', Pr, 4, aux),
           w(dancing, dance, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 9, advcl), w(before, before, 'ADP', [], 6, case),
           w('Herod', 'Herod', 'PROPN', [], 4, obl), w(',', ',', 'PUNCT', [], 9, punct), w('Joseph', 'Joseph', 'PROPN', [], 9, nsubj),
           w(weeps, weep, 'VERB', Pr, 0, root) ].
% « Après que le clou <aux> été retiré par Nicodème , Joseph descend le corps . » (retiré : v_1_7, descend : v_1_12)
fr_apres_passif(Aux, Ws) :- fin_pres(Pr),
    Ws = [ w('Après', après, 'ADP', [], 7, mark), w(que, que, 'SCONJ', [], 1, fixed), w(le, le, 'DET', [], 4, det),
           w(clou, clou, 'NOUN', [], 7, 'nsubj:pass'), Aux, w(été, être, 'AUX', ['VerbForm'='Part'], 7, 'aux:pass'),
           w(retiré, retirer, 'VERB', ['Tense'='Past', 'VerbForm'='Part', 'Voice'='Pass'], 12, advcl),
           w(par, par, 'ADP', [], 9, case), w('Nicodème', 'Nicodème', 'PROPN', [], 7, 'obl:agent'), w(',', ',', 'PUNCT', [], 12, punct),
           w('Joseph', 'Joseph', 'PROPN', [], 12, nsubj), w(descend, descendre, 'VERB', Pr, 0, root), w(le, le, 'DET', [], 14, det),
           w(corps, corps, 'NOUN', [], 12, obj) ].
aux_apres_fr(avait, w(avait, avoir, 'AUX', ['Tense'='Imp', 'VerbForm'='Fin'], 7, aux)).
aux_apres_fr(a, w(a, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 7, aux)).
% « Après que le clou est retiré par Nicodème , Joseph descend le corps . » : passif présent fini
fr_apres_passif_present(Ws) :- fr_apres_passif(w(est, être, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 7, 'aux:pass'), Ws0),
    once(select(w(été, _, _, _, _, _), Ws0, Ws1)), maplist(baisser, Ws1, Ws).
% sans « été » (jeton 6) : les têtes strictement supérieures à 6 baissent d'un rang
baisser(w(Fo, Le, C, Tr, H, R), w(Fo, Le, C, Tr, H1, R)) :- ( H > 6 -> H1 is H - 1 ; H1 = H ).

test(r2_passif_parfait_sous_after, [forall(member(A, [has, had, having])), true(M-P == anterieur-pos)]) :-
    aux_apres_pp(A, W), en_after_passif_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, draw, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(r2_passif_parfait_sous_apres, [forall(member(A, [avait, a])), true(M-P == anterieur-pos)]) :-
    aux_apres_fr(A, W), fr_apres_passif(W, Ws), lire(fr, Ws, Fs), evt(Fs, retirer, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(r2_principale_du_passif_parfait_sous_after, [true(M == affirme)]) :-
    aux_apres_pp(has, W), en_after_passif_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, lower, V), modalite(Fs, V, M).
% hors de after / après, le passif parfait reste non marqué (D1) : voir passif_parfait_en et passif_parfait_fr
test(r2_progressif_present_fini_sous_after, [true(M == affirme)]) :-
    en_after_progressif(Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
test(r2_passif_present_fini_sous_after, [true(M == affirme)]) :-
    en_after_passif_present(Ws), lire(en, Ws, Fs), evt(Fs, draw, V), modalite(Fs, V, M).
test(r2_passif_present_fini_sous_apres, [true(M == affirme)]) :-
    fr_apres_passif_present(Ws), lire(fr, Ws, Fs), evt(Fs, retirer, V), modalite(Fs, V, M).

% --- R3 : le plus-que-parfait progressif (« had been dancing ») est marqué par « had » ; « been » n'y est pas un passif ---
% « Salome <aux> been dancing before Herod . » (dancing : v_1_4)
en_progressif_parfait(Aux, Ws) :-
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), Aux, w(been, be, 'AUX', ['VerbForm'='Part'], 4, aux),
           w(dancing, dance, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 0, root), w(before, before, 'ADP', [], 6, case),
           w('Herod', 'Herod', 'PROPN', [], 4, obl) ].
aux_prog(had, w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 4, aux)).
aux_prog(has, w(has, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 4, aux)).
test(r3_had_been_dancing_marque, [true(M-P == anterieur-pos)]) :-
    aux_prog(had, W), en_progressif_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M), polarite(Fs, V, P).
test(r3_has_been_dancing_non_marque, [true(M == affirme)]) :-
    aux_prog(has, W), en_progressif_parfait(W, Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
% « After Salome had been dancing before Herod , Joseph weeps . » : marqué par « had », et par la subordonnée
test(r3_had_been_dancing_sous_after, [true(M == anterieur)]) :- fin_pres(Pr),
    Ws = [ w('After', after, 'SCONJ', [], 5, mark), w('Salome', 'Salome', 'PROPN', [], 5, nsubj),
           w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 5, aux), w(been, be, 'AUX', ['VerbForm'='Part'], 5, aux),
           w(dancing, dance, 'VERB', ['Tense'='Pres', 'VerbForm'='Part'], 10, advcl), w(before, before, 'ADP', [], 7, case),
           w('Herod', 'Herod', 'PROPN', [], 5, obl), w(',', ',', 'PUNCT', [], 10, punct), w('Joseph', 'Joseph', 'PROPN', [], 10, nsubj),
           w(weeps, weep, 'VERB', Pr, 0, root) ],
    lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).

% --- R4 : un conjoint sans auxiliaire ni sujet propre partage la marque de sa tête --------------------------------------
% « Salome , having danced and sung before Herod , receives the head . » (danced : v_1_4, sung : v_1_6, receives : v_1_10)
en_conj_having(Ws) :- fin_pres(Pr), part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct), w(having, have, 'AUX', ['VerbForm'='Ger'], 4, aux),
           w(danced, dance, 'VERB', Pp, 0, root), w(and, and, 'CCONJ', [], 6, cc), w(sung, sing, 'VERB', Pp, 4, conj),
           w(before, before, 'ADP', [], 8, case), w('Herod', 'Herod', 'PROPN', [], 4, obl), w(',', ',', 'PUNCT', [], 10, punct),
           w(receives, receive, 'VERB', Pr, 4, conj), w(the, the, 'DET', [], 12, det), w(head, head, 'NOUN', [], 10, obj) ].
test(r4_conjoint_sous_having, [true(M1-M2-M3 == anterieur-anterieur-affirme)]) :-
    en_conj_having(Ws), lire(en, Ws, Fs),
    evt(Fs, dance, V1), evt(Fs, sing, V2), evt(Fs, receive, V3), modalite(Fs, V1, M1), modalite(Fs, V2, M2), modalite(Fs, V3, M3).
% un conjoint qui a son propre auxiliaire est lu pour lui-même : « Salome , having danced before Herod and will sing »
test(r4_conjoint_avec_auxiliaire_propre, [true(M1-M2 == anterieur-affirme)]) :- part(Pp),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct), w(having, have, 'AUX', ['VerbForm'='Ger'], 4, aux),
           w(danced, dance, 'VERB', Pp, 0, root), w(before, before, 'ADP', [], 6, case), w('Herod', 'Herod', 'PROPN', [], 4, obl),
           w(and, and, 'CCONJ', [], 9, cc), w(will, will, 'AUX', ['VerbForm'='Fin'], 9, aux),
           w(sing, sing, 'VERB', ['VerbForm'='Inf'], 4, conj) ],
    lire(en, Ws, Fs), evt(Fs, dance, V1), evt(Fs, sing, V2), modalite(Fs, V1, M1), modalite(Fs, V2, M2).
% « After Nicodemus drew the nail and lowered the body , Joseph weeps . » (drew : v_1_3, lowered : v_1_7)
en_conj_after(Ws) :- fin_pres(Pr), pas(Pa),
    Ws = [ w('After', after, 'SCONJ', [], 3, mark), w('Nicodemus', 'Nicodemus', 'PROPN', [], 3, nsubj), w(drew, draw, 'VERB', Pa, 12, advcl),
           w(the, the, 'DET', [], 5, det), w(nail, nail, 'NOUN', [], 3, obj), w(and, and, 'CCONJ', [], 7, cc),
           w(lowered, lower, 'VERB', Pa, 3, conj), w(the, the, 'DET', [], 9, det), w(body, body, 'NOUN', [], 7, obj),
           w(',', ',', 'PUNCT', [], 12, punct), w('Joseph', 'Joseph', 'PROPN', [], 12, nsubj), w(weeps, weep, 'VERB', Pr, 0, root) ].
pas(['Tense'='Past', 'VerbForm'='Fin']).
test(r4_conjoint_sous_after, [true(M1-M2-M3 == anterieur-anterieur-affirme)]) :-
    en_conj_after(Ws), lire(en, Ws, Fs),
    evt(Fs, draw, V1), evt(Fs, lower, V2), evt(Fs, weep, V3), modalite(Fs, V1, M1), modalite(Fs, V2, M2), modalite(Fs, V3, M3).
% un conjoint qui a son propre sujet est lu pour lui-même : « After Nicodemus drew the nail and Joseph lowered the body »
test(r4_conjoint_avec_sujet_propre, [true(M1-M2 == anterieur-affirme)]) :- pas(Pa),
    Ws = [ w('After', after, 'SCONJ', [], 3, mark), w('Nicodemus', 'Nicodemus', 'PROPN', [], 3, nsubj), w(drew, draw, 'VERB', Pa, 0, root),
           w(the, the, 'DET', [], 5, det), w(nail, nail, 'NOUN', [], 3, obj), w(and, and, 'CCONJ', [], 8, cc),
           w('Joseph', 'Joseph', 'PROPN', [], 8, nsubj), w(lowered, lower, 'VERB', Pa, 3, conj), w(the, the, 'DET', [], 10, det),
           w(body, body, 'NOUN', [], 8, obj) ],
    lire(en, Ws, Fs), evt(Fs, draw, V1), evt(Fs, lower, V2), modalite(Fs, V1, M1), modalite(Fs, V2, M2).
% le français : « Après avoir dansé et chanté devant Hérode , Salomé reçoit la tête . » (dansé : v_1_3, chanté : v_1_5)
test(r4_conjoint_apres_avoir, [true(M1-M2-M3 == anterieur-anterieur-affirme)]) :- part(Pp), fin_pres(Pr),
    Ws = [ w('Après', après, 'ADP', [], 3, mark), w(avoir, avoir, 'AUX', ['VerbForm'='Inf'], 3, 'aux:tense'), w(dansé, danser, 'VERB', Pp, 10, advcl),
           w(et, et, 'CCONJ', [], 5, cc), w(chanté, chanter, 'VERB', Pp, 3, conj), w(devant, devant, 'ADP', [], 7, case),
           w('Hérode', 'Hérode', 'PROPN', [], 3, obl), w(',', ',', 'PUNCT', [], 10, punct), w('Salomé', 'Salomé', 'PROPN', [], 10, nsubj),
           w(reçoit, recevoir, 'VERB', Pr, 0, root), w(la, le, 'DET', [], 12, det), w(tête, tête, 'NOUN', [], 10, obj) ],
    lire(fr, Ws, Fs), evt(Fs, danser, V1), evt(Fs, chanter, V2), evt(Fs, recevoir, V3),
    modalite(Fs, V1, M1), modalite(Fs, V2, M2), modalite(Fs, V3, M3).
% « Salomé , ayant dansé et chanté devant Hérode » (dansé : v_1_4, chanté : v_1_6)
test(r4_conjoint_ayant, [true(M1-M2 == anterieur-anterieur)]) :- part(Pp),
    Ws = [ w('Salomé', 'Salomé', 'PROPN', [], 4, nsubj), w(',', ',', 'PUNCT', [], 4, punct),
           w(ayant, avoir, 'AUX', ['Tense'='Pres', 'VerbForm'='Part'], 4, aux), w(dansé, danser, 'VERB', Pp, 0, root),
           w(et, et, 'CCONJ', [], 6, cc), w(chanté, chanter, 'VERB', Pp, 4, conj), w(devant, devant, 'ADP', [], 8, case),
           w('Hérode', 'Hérode', 'PROPN', [], 4, obl) ],
    lire(fr, Ws, Fs), evt(Fs, danser, V1), evt(Fs, chanter, V2), modalite(Fs, V1, M1), modalite(Fs, V2, M2).
% sans marque en tête, le conjoint n'est pas marqué non plus : « Salome danced and sang » (passé simple)
test(r4_pas_de_marque_pas_de_partage, [true(M1-M2 == affirme-affirme)]) :- pas(Pa),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 2, nsubj), w(danced, dance, 'VERB', Pa, 0, root), w(and, and, 'CCONJ', [], 4, cc),
           w(sang, sing, 'VERB', Pa, 2, conj) ],
    lire(en, Ws, Fs), evt(Fs, dance, V1), evt(Fs, sing, V2), modalite(Fs, V1, M1), modalite(Fs, V2, M2).

% --- Tous genres, avec et sans OEDIPAMAAS_REFONTE ------------------------------------------------------------------------
test(tous_genres, [forall(( member(G, [description, cartel, notice, savant]), member(R, [non, oui] ))), true(M == anterieur)]) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, G, R, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).
test(tous_genres_fr, [forall(( member(G, [description, cartel, notice, savant]), member(R, [non, oui] ))), true(M == anterieur)]) :-
    fr_apres_avoir(Ws), lire(fr, G, R, Ws, Fs), evt(Fs, danser, V), modalite(Fs, V, M).
test(tous_genres_non_marqueur, [forall(( member(G, [description, cartel, notice, savant]), member(R, [non, oui] ))), true(M == affirme)]) :-
    aux_en(has, W), en_parfait(W, Ws), lire(en, G, R, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M).

% --- Déterminisme et idempotence ----------------------------------------------------------------------------------------
test(determinisme) :-
    aux_en(having, W), en_parfait(W, Ws), lire(en, Ws, Fs1), lire(en, Ws, Fs2), Fs1 == Fs2,
    findall(V, ( member(modalite(V, anterieur), Fs1) ), Vs), Vs == [v_1_4].
test(une_seule_modalite_par_assertion) :-
    en_after(has_drawn, Ws), lire(en, Ws, Fs),
    forall(( member(modalite(A, _), Fs) ), ( findall(M, member(modalite(A, M), Fs), [_]) )).

% --- Propriété : sur une grille (auxiliaire × adverbe inséré × complément), marqué <=> having / had ------------------
adverbe(aucun, []).
adverbe(just, [w(just, just, 'ADV', [], 3, advmod)]).
adverbe(already, [w(already, already, 'ADV', [], 3, advmod)]).
% le participe est le jeton 3 + (nombre d'adverbes) ; les adverbes visent le participe, les compléments aussi
grille(Aux, Adv, Comp, Ws) :-
    aux_en_3(Aux, W), adverbe(Adv, As0), length(As0, NA), IP is 3 + NA,
    maplist(vers(IP), As0, As),
    C1 is IP + 1, C2 is IP + 2,
    (   Comp == obl -> Cs = [w(before, before, 'ADP', [], C2, case), w('Herod', 'Herod', 'PROPN', [], IP, obl)]
    ;   Cs = [w(a, a, 'DET', [], C2, det), w(jig, jig, 'NOUN', [], IP, obj)]
    ),
    C1 > 0,
    vers(IP, W, W1),
    append([[w('Salome', 'Salome', 'PROPN', [], IP, nsubj), W1], As,
            [w(danced, dance, 'VERB', ['Tense'='Past', 'VerbForm'='Part'], 0, root)], Cs], Ws).
vers(IP, w(Fo, Le, C, Tr, _, R), w(Fo, Le, C, Tr, IP, R)).
aux_en_3(having, w(having, have, 'AUX', ['VerbForm'='Ger'], 3, aux)).
aux_en_3(had, w(had, have, 'AUX', ['Tense'='Past', 'VerbForm'='Fin'], 3, aux)).
aux_en_3(has, w(has, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 3, aux)).
aux_en_3(have, w(have, have, 'AUX', ['Tense'='Pres', 'VerbForm'='Fin'], 3, aux)).
aux_en_3(will, w(will, will, 'AUX', ['VerbForm'='Fin'], 3, aux)).
test(propriete_marque_ssi_having_had, [forall(( member(A, [having, had, has, have, will]), member(Adv, [aucun, just, already]),
                                                 member(C, [obl, obj]) ))]) :-
    grille(A, Adv, C, Ws), lire(en, Ws, Fs), evt(Fs, dance, V), modalite(Fs, V, M),
    (   memberchk(A, [having, had]) -> M == anterieur ; M == affirme ).

% --- Le défaut annexe de mondes.pl : chaque événement est requalifié selon sa propre entrée ------------------------------
% « Salome dances and Herod paints the study . » en cartel avec la refonte : dances (v_1_2, premier événement) est figuré,
% paints (v_1_5 : un verbe de création) est de l'œuvre ; avant la correction, seul le premier événement était requalifié
test(mondes_chaque_evenement_est_requalifie, [true(P1-P2 == represente-oeuvre)]) :- fin_pres(Pr),
    Ws = [ w('Salome', 'Salome', 'PROPN', [], 2, nsubj), w(dances, dance, 'VERB', Pr, 0, root), w(and, and, 'CCONJ', [], 5, cc),
           w('Herod', 'Herod', 'PROPN', [], 5, nsubj), w(paints, paint, 'VERB', Pr, 2, conj), w(the, the, 'DET', [], 7, det),
           w(study, study, 'NOUN', [], 5, obj) ],
    lire(en, cartel, oui, Ws, Fs),
    evt(Fs, dance, V1), evt(Fs, paint, V2), memberchk(portee(V1, P1), Fs), memberchk(portee(V2, P2), Fs).
% dans l'ordre inverse (le verbe de création d'abord), les deux sont aussi requalifiés selon leur propre entrée
test(mondes_ordre_inverse, [true(P1-P2 == oeuvre-represente)]) :- fin_pres(Pr),
    Ws = [ w('Herod', 'Herod', 'PROPN', [], 2, nsubj), w(paints, paint, 'VERB', Pr, 0, root), w(the, the, 'DET', [], 4, det),
           w(study, study, 'NOUN', [], 2, obj), w(and, and, 'CCONJ', [], 7, cc), w('Salome', 'Salome', 'PROPN', [], 7, nsubj),
           w(dances, dance, 'VERB', Pr, 2, conj) ],
    lire(en, cartel, oui, Ws, Fs),
    evt(Fs, paint, V1), evt(Fs, dance, V2), memberchk(portee(V1, P1), Fs), memberchk(portee(V2, P2), Fs).

:- end_tests(anteriorite).
