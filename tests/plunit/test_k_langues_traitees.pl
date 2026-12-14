:- encoding(utf8).
/*  Point 13 de NOYAU_0_4.md, décision de l'orchestrateur : un K à périmètre restreint déclare lexique_partiel(L) pour CHAQUE langue que le noyau traite
    (protocole:langues/1), qu'elle ait ou non des faits dans K. Sinon le repli D20 de tous les mots d'une langue absente du K resterait exhaustif.
    Les attendus viennent du contrat, pas du code testé.

      - le compilateur, sur des ressources françaises seulement : lexique_partiel_k(en) et (fr) si le périmètre est restreint, aucun sinon ;
        un champ absent est une erreur (aucune valeur par défaut) ;
      - INV-K6 (valider:valider/3) : un K restreint à qui manque une langue traitée, un K non restreint qui en déclare une, une langue non traitée ;
      - de bout en bout, avec le moteur de référence et le vérificateur : un K dont les faits sont ceux de la compilation française, et dont
        lexique_partiel/1 est celle de la compilation ; un mot anglais sans sens/4 prend sens_inventorie (au lieu d'etablie).

    Lancement : cd tests/plunit && swipl -g run_tests -t halt test_k_langues_traitees.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module('../../oedipamaas/k/compiler', [compiler/3]).
:- use_module('../../oedipamaas/k/valider', [valider/3]).
:- use_module('../../oedipamaas/socle/protocole', [langues/1]).
:- use_module('../../oedipamaas/socle/satisfaction_reference', [satisfaire_reference/5]).
:- use_module('../../oedipamaas/socle/verificateur', [verifier/6]).
:- use_module(donnees_noyau04/verif_harnais, [k_de_faits/4, graphe_du_cas/3]).

cfg(Restreint, [config(pivot, wordnet30), config(perimetre_restreint, Restreint),
                k_nomme(k_essai, [wolf], [attestee], [], p, attestees_seules)]).
cfg_sans_champ([config(pivot, wordnet30), k_nomme(k_essai, [wolf], [attestee], [], p, attestees_seules)]).

% des ressources qui n'ont que du français : un lion (fr), attesté par une relectrice nommée
termes_francais([E, R, Q, J]) :-
    E = entree(wolf, v, 's1/lion', lion, prov(f, ligne(2), 's1/lion'), [langue-fr]),
    R = relation(r1, lexicalisation, [e(wolf, v, 's1/lion'), 'wn30:1-n'], lecture, ressource_externe, prov(f, ligne(2), 's1/lion')),
    Q = qualification(r1, attestee, normal, [j1], []),
    J = jugement(j1, r1, attestee, personne(relectrice_a), relecture_de_test, p, v, '2026-12-06', 'essai', []).

lexique_partiel_de(Compile, Ls) :- findall(L, member(lexique_partiel_k(L), Compile), Ls0), sort(Ls0, Ls).

:- begin_tests(k_langues_traitees_compilateur).

test(restreint_declare_toutes_les_langues_traitees_meme_sans_fait) :-
    cfg(true, C), termes_francais(Ts), compiler(C, Ts, K),
    langues(Traitees), msort(Traitees, T), lexique_partiel_de(K, Ls),
    Ls == T, memberchk(en, Ls), memberchk(fr, Ls),
    \+ ( member(lexicalisation_k(_, _, _, _, en, _, _), K) ).         % le K n'a bien aucun fait en anglais
test(non_restreint_ne_declare_aucune_langue) :-
    cfg(false, C), termes_francais(Ts), compiler(C, Ts, K), lexique_partiel_de(K, []).
test(le_champ_est_obligatoire, [throws(error(k_lecture('INV-E1', configuration(perimetre_restreint), _), _))]) :-
    cfg_sans_champ(C), termes_francais(Ts), compiler(C, Ts, _).
test(le_champ_est_type, [throws(error(k_lecture('INV-E1', configuration(perimetre_restreint), _), _))]) :-
    termes_francais(Ts), compiler([config(pivot, wordnet30), config(perimetre_restreint, peut_etre),
                                   k_nomme(k_essai, [wolf], [attestee], [], p, attestees_seules)], Ts, _).

:- end_tests(k_langues_traitees_compilateur).

% INV-K6 sur les termes compilés
inv_k6(Termes, Detail) :-
    termes_francais(Ts), append(Ts, Termes, Tous), valider(Tous, [], Vs),
    member(violation('INV-K6', primaire, _, Detail), Vs).

:- begin_tests(k_langues_traitees_inv_k6).

test(restreint_sans_la_langue_traitee_sans_fait, [nondet]) :-
    inv_k6([perimetre_restreint_k(true), lexique_partiel_k(fr)], perimetre_restreint_sans_lexique_partiel).
test(restreint_complet_sans_violation) :-
    termes_francais(Ts), append(Ts, [perimetre_restreint_k(true), lexique_partiel_k(fr), lexique_partiel_k(en)], Tous),
    valider(Tous, [], Vs), \+ member(violation('INV-K6', _, _, _), Vs).
test(non_restreint_qui_declare, [nondet]) :-
    inv_k6([perimetre_restreint_k(false), lexique_partiel_k(en)], lexique_partiel_sans_perimetre_restreint).
test(langue_non_traitee, [nondet]) :-
    inv_k6([lexique_partiel_k(de)], langue_non_traitee).

:- end_tests(k_langues_traitees_inv_k6).

% --- de bout en bout, avec la référence et le vérificateur ----------------------------------------------------------------------------------
% le K : celui de la compilation française (le sens attesté de « lion » en fr), lexique_partiel/1 telle que la compilation la déclare
k_francais(Restreint, K) :-
    cfg(Restreint, C), termes_francais(Ts), compiler(C, Ts, Compile),
    findall(att(sens(L, n, Cle, Co)), member(lexicalisation_k(Co, n, Cle, _, L, _, _), Compile), Faits),
    k_de_faits(k_langues_traitees, attestees_seules, Faits, K),
    dynamic(K:lexique_partiel/1), retractall(K:lexique_partiel(_)),
    lexique_partiel_de(Compile, Ls), forall(member(L, Ls), assertz(K:lexique_partiel(L))).

statut_et_hyps(K, Mot, LT, St, Hs) :-
    graphe_du_cas(LT, [entite(e1, Mot, p_1)], G), Q = requete(q, type(v(x), Mot)),
    satisfaire_reference(K, G, Q, [langue_requete(LT)], resultat(St, Ps, _)),
    (   Ps = [P|_] -> P = preuve(_, _, _, _, _, Hs), verifier(K, G, Q, LT, P, accepte) ; Hs = [] ).

:- begin_tests(k_langues_traitees_de_bout_en_bout).

test(un_mot_anglais_absent_d_un_k_restreint_prend_sens_inventorie) :-
    k_francais(true, K), statut_et_hyps(K, cart, en, St, Hs),
    St == etablie_sous_hypotheses, Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, cart))].
test(temoin_k_non_restreint_le_repli_d20_reste_exhaustif) :-
    k_francais(false, K), statut_et_hyps(K, cart, en, St, Hs), St == etablie, Hs == [].
test(un_mot_francais_absent_d_un_k_restreint_prend_aussi_sens_inventorie) :-
    k_francais(true, K), statut_et_hyps(K, piano, fr, St, Hs),
    St == etablie_sous_hypotheses, Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, piano))].

:- end_tests(k_langues_traitees_de_bout_en_bout).
