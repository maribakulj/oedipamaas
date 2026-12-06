/*  L'adaptateur du K historique (docs/NOYAU_0_4.md, § 1.4 ; oedipamaas/k/adaptateur_historique.pl), sur une base d'essai écrite à la main :
    WordNet (wordnet:s/6, hyp/2, ins/2) et WOLF (ressources:wolf/2) sont remplacés par quelques faits. Les fichiers figés socle/connaissances_*.pl ne sont pas touchés.
    Vérifie : l'interface 0.4 (sens/4 par langue, jamais le mot lui-même ; concept/1 ; sous = inclus ; exhaustif absent) ; les fondements ; les deux options
    `exhaustivite(convention_d30)` et `wolf(convention_d30)`, affichées dans version/1 ; INV-K1, K2, K3 contrôlés par commun_k:controler_interface/3.  */
:- use_module('../../oedipamaas/k/adaptateur_historique').
:- use_module('../../oedipamaas/k/commun_k').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module('../../oedipamaas/socle/connaissances_commun', []).
:- encoding(utf8).

:- dynamic wordnet:s/6, wordnet:hyp/2, wordnet:ins/2, ressources:wolf/2.

base_d_essai :-
    retractall(wordnet:s(_, _, _, _, _, _)), retractall(wordnet:hyp(_, _)), retractall(wordnet:ins(_, _)), retractall(ressources:wolf(_, _)),
    % WordNet : lion (deux sens : l'animal et le signe), félin ; Paris est une instance
    assertz(wordnet:s(102129165, 1, lion, n, 1, 5)), assertz(wordnet:s(109000001, 1, lion, n, 2, 1)),
    assertz(wordnet:s(102127808, 1, big_cat, n, 1, 1)), assertz(wordnet:s(102127808, 2, 'big cat', n, 1, 1)),
    assertz(wordnet:s(108000000, 1, 'Paris', n, 1, 1)), assertz(wordnet:s(108000001, 1, ville, n, 1, 1)),
    assertz(wordnet:hyp(102129165, 102127808)), assertz(wordnet:ins(108000000, 108000001)),
    % WOLF : lion (fr)
    assertz(ressources:wolf(102129165, lion)), assertz(ressources:wolf(109000001, lion)).

:- begin_tests(k_adaptateur, [setup(base_d_essai)]).

test(les_sens_sont_par_langue_et_jamais_le_mot) :-
    definir_options([]),
    findall(S, adaptateur_historique:sens(en, n, lion, S), En), msort(En, [102129165, 109000001]),
    findall(S, adaptateur_historique:sens(fr, n, lion, S), Fr), msort(Fr, [102129165, 109000001]),
    \+ adaptateur_historique:sens(_, _, lion, lion),
    % la graphie : trait d'union et espace
    findall(S, adaptateur_historique:sens(en, n, 'big-cat', S), Bc), Bc == [102127808],
    adaptateur_historique:sens(en, n, big_cat, 102127808).
test(les_fondements_par_langue_et_par_pas) :-
    definir_options([]),
    adaptateur_historique:fondement(sens(en, n, lion, 102129165), attestee(prov(wordnet30, synset))),
    adaptateur_historique:fondement(sens(fr, n, lion, 102129165), hypothese(connaissance_non_attestee, prov(wolf, omw_1_4), conditions(fr, historique))),
    adaptateur_historique:fondement(inclus(102129165, 102127808), attestee(prov(wordnet30, hyp))),
    adaptateur_historique:fondement(inclus(108000000, 108000001), postulat('historique:instance_vaut_inclusion', _)),
    adaptateur_historique:inclus(108000000, 108000001),
    adaptateur_historique:sous(108000000, 108000001),
    \+ adaptateur_historique:exhaustif(_).
test(concept_est_un_entier_et_sous_n_est_jamais_une_lexicalisation) :-
    adaptateur_historique:concept(102129165), \+ adaptateur_historique:concept(lion),
    \+ ( adaptateur_historique:sous(_, W), atom(W) ).
test(l_option_exhaustivite_declare_les_inventaires_non_vides_exhaustifs) :-
    definir_options([exhaustivite(convention_d30)]),
    adaptateur_historique:exhaustif(sens(en, n, lion)), adaptateur_historique:exhaustif(sens(fr, n, lion)),
    \+ adaptateur_historique:exhaustif(sens(en, n, inconnu)),
    adaptateur_historique:fondement(exhaustif(sens(en, n, lion)), postulat('convention:d30_inventaire_clos', _)),
    adaptateur_historique:version(V), sub_atom(V, _, _, _, 'exhaustivite(convention_d30)'), !.
test(l_option_wolf_fonde_les_sens_de_wolf_par_un_postulat) :-
    definir_options([wolf(convention_d30)]),
    adaptateur_historique:fondement(sens(fr, n, lion, 102129165), postulat('convention:d30_wolf', _)),
    adaptateur_historique:fondement(sens(en, n, lion, 102129165), attestee(_)),
    adaptateur_historique:version(V), sub_atom(V, _, _, _, 'wolf(convention_d30)'), \+ sub_atom(V, _, _, _, 'exhaustivite'), !.
test(une_option_inconnue_est_refusee) :-
    catch(definir_options([n_importe_quoi]), error(domain_error(option_de_l_adaptateur, _), _), true).
test(les_invariants_k1_k2_k3_tiennent_avec_et_sans_options) :-
    forall(member(Os, [[], [exhaustivite(convention_d30), wolf(convention_d30)]]),
           (   definir_options(Os),
               controler_interface(adaptateur_historique, [en-n-lion, fr-n-lion, en-n-'big cat', en-n-'Paris'], Vs),
               Vs == [] )).

% la régression avec 0.3 : avec les deux options et une seule langue, l'adaptateur rend les sens et les pas du K historique (sans le mot lui-même ni les lemmes)
test(avec_les_deux_options_l_adaptateur_rend_la_vue_du_k_historique) :-
    definir_options([exhaustivite(convention_d30), wolf(convention_d30)]),
    forall(( member(L, [en, fr]), member(W, [lion, 'big-cat', 'big cat', 'Paris', ville, inconnu]) ),
           (   findall(S, ( connaissances_commun:sens(L, n, W, S), integer(S) ), H0), sort(H0, H),
               findall(S, adaptateur_historique:sens(L, n, W, S), A0), sort(A0, A),
               H == A,
               (   H == [] -> true ; adaptateur_historique:exhaustif(sens(L, n, W)) ) )),
    forall(member(S, [102129165, 108000000, 102127808]),
           (   findall(P, ( connaissances_commun:sous(en, S, P), integer(P) ), H1), sort(H1, Hs),
               findall(P, adaptateur_historique:sous(S, P), A1), sort(A1, As), Hs == As )).

:- end_tests(k_adaptateur).
