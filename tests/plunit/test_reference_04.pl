/*  Tests du moteur de référence de NOYAU 0.4, tranche 1 (oedipamaas/socle/satisfaction_reference.pl) : chaque cas de
    tests/plunit/donnees_noyau04/cas_0_4.pl de la tranche 1 (le statut et les hypothèses attendus sont écrits dans le
    fichier de cas, d'après le contrat ; ils ne sont jamais ajustés ici), le contre-exemple E3 (k_atomes_e3.pl, K adapté
    à sens/4 et concept/1), l'obligation de l'option langue_requete, les erreurs de fondement, le mode attestees_seules
    (jamais d'hypothèse de connaissance), le déterminisme. Les cas de la tranche 2 ne sont pas traités ici.  */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('donnees_noyau04/verif_harnais').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

natures_de_connaissance([connaissance_non_attestee, connaissance_contestee]).
hyp_de_connaissance(hyp(N, connaissance(_, _, _))) :- natures_de_connaissance(Ns), memberchk(N, Ns).
hyp_de_connaissance(hyp(N, negation_non_etablie(_, _, _))) :- natures_de_connaissance(Ns), memberchk(N, Ns).

resoudre(Id, K, G, Q, LQ, Attendu) :-
    cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, Attendu, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G).

:- begin_tests(reference_cas_0_4).

test(statut_et_hypotheses_des_cas, [forall(cas(Id, 1, _, _, _, _, _, _, _, _, _))]) :-
    resoudre(Id, K, G, Q, LQ, attendu(St0, Hs0)),
    satisfaire_reference(K, G, Q, [langue_requete(LQ)], resultat(St, Ps, _)),
    (   St == St0 -> true
    ;   format(user_error, "~w : statut attendu ~w, obtenu ~w~n", [Id, St0, St]), fail ),
    (   memberchk(St0, [etablie, etablie_sous_hypotheses])
    ->  (   Ps = [preuve(_, _, _, _, _, Hs)]
        ->  (   Hs == Hs0 -> true
            ;   format(user_error, "~w : hypotheses attendues ~q, obtenues ~q~n", [Id, Hs0, Hs]), fail )
        ;   format(user_error, "~w : une preuve attendue, obtenu ~q~n", [Id, Ps]), fail )
    ;   Hs0 == sans_objet, Ps == []
    ).

% la vue est déterministe : deux appels rendent le même terme
test(determinisme, [forall(cas(Id, 1, _, _, _, _, _, _, _, _, _))]) :-
    resoudre(Id, K, G, Q, LQ, _),
    vue_reference(K, G, Q, [langue_requete(LQ)], V1), vue_reference(K, G, Q, [langue_requete(LQ)], V2), V1 == V2.

% les hypothèses de la vue sont celles de la preuve
test(vue_et_preuves_concordent, [forall(cas(Id, 1, _, _, _, _, _, _, _, _, _))]) :-
    resoudre(Id, K, G, Q, LQ, _),
    vue_reference(K, G, Q, [langue_requete(LQ)], vue(Cert, _, _, _)),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps),
    findall(Hs, member(cert(sous_hypotheses(Hs), _, _), Cert), L1),
    findall(Hs, ( member(preuve(_, _, _, _, _, Hs), Ps), Hs \== [] ), L2),
    msort(L1, M1), msort(L2, M2), M1 == M2,
    findall(x, member(cert(vraie, _, _), Cert), V1), findall(x, member(preuve(_, _, _, _, _, []), Ps), V2), V1 == V2.

% (iv) attestees_seules : aucune hypothèse de connaissance, pour chaque cas de la tranche 1 rejoué dans ce mode
test(attestees_seules_sans_connaissance, [forall(cas(Id, 1, _, _, _, _, _, _, _, _, _))]) :-
    cas(Id, 1, _, Kn, _, LT, LQ, Fs, Q, _, _), k_nomme(Kn, attestees_seules, K), graphe_du_cas(LT, Fs, G),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps),
    \+ ( member(preuve(_, _, _, _, _, Hs), Ps), member(H, Hs), hyp_de_connaissance(H) ).

% la preuve porte les versions et les langues du contrat (§ 4)
test(forme_de_la_preuve) :-
    resoudre(c05_lion_francais_complet, K, G, Q, LQ, _),
    preuves_reference(K, G, Q, [langue_requete(LQ)], [preuve(q, Vs, figuration, [v(x)-e1], Js, _)]),
    Vs = [noyau('noyau 0.4'), connaissances(essai_0_4(k1, complet)), graphe(H), langues(fr, fr)], atom(H),
    Js = [j([], type(v(x), felin), appui(e1, e1, p_1, couverture(lion, c_lion, [[c_lion, c_felin]])))].

test(chemin_canonique_c28) :-                      % R1 à deux sens : un chemin par sens, le sens témoin le plus petit
    resoudre(c28_chat_couverture, K, G, Q, LQ, _),
    preuves_reference(K, G, Q, [langue_requete(LQ)], [preuve(_, _, _, _, [j(_, _, appui(_, _, _, L))], _)]),
    L == couverture(cat, c_chat, [[c_chat, c_felin], [c_felin]]).

:- end_tests(reference_cas_0_4).

:- begin_tests(reference_options).

test(langue_requete_obligatoire, [throws(error(options_invalides(_), _))]) :-
    resoudre(c01_lionne_exhaustive, K, G, Q, _, _), vue_reference(K, G, Q, [], _).
test(ancien_appel_sans_options, [throws(error(options_invalides(_), _))]) :-
    resoudre(c01_lionne_exhaustive, K, G, Q, _, _), vue_reference(K, G, Q, _).
test(ancien_statut_sans_options, [throws(error(options_invalides(_), _))]) :-
    resoudre(c01_lionne_exhaustive, K, G, Q, _, _), statut_reference(K, G, Q, _).
test(option_inconnue, [throws(error(options_invalides(_), _))]) :-
    resoudre(c01_lionne_exhaustive, K, G, Q, LQ, _), vue_reference(K, G, Q, [langue_requete(LQ), budget(1)], _).
test(graphe_sans_doc, [throws(error(options_invalides(_), _))]) :-
    resoudre(c01_lionne_exhaustive, K, G, Q, LQ, _), exclude([X]>>( X = doc(_, _) ), G, G1),
    vue_reference(K, G1, Q, [langue_requete(LQ)], _).

:- end_tests(reference_options).

% --- Les fondements : jamais de repli ---------------------------------------------------------------------------------

:- begin_tests(reference_fondements).

test(fondement_absent, [throws(error(fondement_absent(_), _))]) :-
    k_de_faits(sans_fondement, complet, [att(sens(en, n, w, c_w)), att(exhaustif(sens(en, n, w)))], K),
    retractall(K:fondement(sens(en, n, w, c_w), _)),
    G = [texte("x"), doc(en, inconnu), entite(e1, w, p_1), polarite(e1, pos), modalite(e1, affirme),
         portee(e1, represente), enonciateur(e1, auteur), passage(p_1, 0, 1)],
    satisfaire_reference(K, G, requete(q, type(v(x), c_w)), [langue_requete(en)], _).
test(fondement_multiple, [throws(error(fondement_multiple(_), _))]) :-
    k_de_faits(deux_fondements, complet, [att(sens(en, n, w, c_w)), att(exhaustif(sens(en, n, w)))], K),
    assertz(K:fondement(sens(en, n, w, c_w), postulat(p, prov(essai)))),
    G = [texte("x"), doc(en, inconnu), entite(e1, w, p_1), polarite(e1, pos), modalite(e1, affirme),
         portee(e1, represente), enonciateur(e1, auteur), passage(p_1, 0, 1)],
    satisfaire_reference(K, G, requete(q, type(v(x), c_w)), [langue_requete(en)], _).

:- end_tests(reference_fondements).

% --- E3 : un K dont les concepts sont des atomes (k_atomes_e3.pl, adapté : sens/4, concept/1, la lexicalisation hors de sous/2)

:- begin_tests(reference_e3).

k_e3(K) :-
    k_de_faits(e3, complet,
               [att(sens(en, n, w, 1)), att(sens(en, n, w, 'aat:9')), att(inclus(1, t)), att(inclus('aat:9', autre))], K).
k_e3_exhaustif(K) :-
    k_de_faits(e3x, complet,
               [att(sens(en, n, w, 1)), att(sens(en, n, w, 'aat:9')), att(exhaustif(sens(en, n, w))),
                att(inclus(1, t)), att(inclus('aat:9', autre))], K).
g_un_w(G) :-
    G = [texte("x"), doc(en, inconnu), entite(e1, w, p_1), polarite(e1, pos), modalite(e1, affirme),
         portee(e1, represente), enonciateur(e1, auteur), passage(p_1, 0, 1)].
e3(Q, K, R) :- g_un_w(G), satisfaire_reference(K, G, Q, [langue_requete(en)], R).

% 0.3 : « un w » donnait etablie pour type(x, t) (D30 demande sens_suppose) et inconnue pour type(x, autre)
test(w_vers_t_sens_suppose) :-
    k_e3(K), e3(requete(q, type(v(x), t)), K, resultat(etablie_sous_hypotheses, [preuve(_, _, _, _, _, Hs)], _)),
    Hs == [hyp(lecture_sens, sens_suppose(e1, w, t))].
test(w_vers_autre_par_un_concept_atome) :-
    k_e3(K), e3(requete(q, type(v(x), autre)), K, resultat(etablie_sous_hypotheses, [preuve(_, _, _, _, _, Hs)], _)),
    Hs == [hyp(lecture_sens, sens_suppose(e1, w, autre))].
test(deux_lectures_incompatibles) :-
    k_e3(K), e3(requete(q, et([type(v(x), t), type(v(x), autre)])), K, resultat(non_certifiee, _, _)).
test(w_vers_w_couverture_sans_exhaustivite) :-
    k_e3(K), e3(requete(q, type(v(x), w)), K, resultat(etablie_sous_hypotheses, [preuve(_, _, _, _, _, Hs)], _)),
    Hs == [hyp(inventaire_non_exhaustif, sens_inventorie(e1, w))].
test(w_vers_w_couverture_exhaustive) :-
    k_e3_exhaustif(K), e3(requete(q, type(v(x), w)), K, resultat(etablie, [preuve(_, _, _, _, _, [])], _)).
% un atome (concept) n'est jamais pris pour un mot : « t » est un nœud, jamais le sens d'un mot
test(un_noeud_n_est_pas_un_mot) :-
    k_e3(K), g_un_w(G0), exclude([X]>>( X = entite(e1, _, _) ), G0, G1), G = [entite(e1, t, p_1)|G1],
    satisfaire_reference(K, G, requete(q, type(v(x), autre)), [langue_requete(en)], resultat(inconnue, _, _)).

:- end_tests(reference_e3).
