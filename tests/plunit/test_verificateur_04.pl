/*  Tests du vérificateur de NOYAU 0.4, tranche 1 (oedipamaas/socle/verificateur.pl) : les preuves du moteur de
    référence sont acceptées ; le banc de mutations du § 5 (chaque mutation est rejetée, avec la raison nommée) ; des
    mutations générales (celles de 0.3) sur toutes les preuves des cas ; des graphes altérés, l'empreinte recalculée ;
    l'ancien appel verifier/5 est une erreur explicite. Les mutations de la tranche 2 (m17 à m20) ne sont pas traitées.  */
:- use_module('../../oedipamaas/socle/satisfaction_reference').
:- use_module('../../oedipamaas/socle/verificateur').
:- use_module('donnees_noyau04/verif_harnais').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% la preuve du cas, rendue par la référence
preuve_du_cas(Id, K, G, Q, LQ, P) :-
    cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, _, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps), Ps = [P|_].

ver(K, G, Q, LQ, P, V) :- verifier(K, G, Q, LQ, P, V).
rejetee_par(V, Ctl) :- V = rejete(Rs), memberchk(Ctl, Rs).

% un cas sans preuve (non_certifiee) : un gabarit de preuve (versions du cas), que forger_preuve remplit
preuve_ou_gabarit(Id, K, G, Q, LQ, P) :-
    (   preuve_du_cas(Id, K, G, Q, LQ, P) -> true
    ;   cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, _, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G),
        Q = requete(Qi, _), K:version(Vk), msort(G, Gs), variant_sha1(Gs, H),
        P = preuve(Qi, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], figuration, [], [], [])
    ).

% --- les mutations d'un banc ----------------------------------------------------------------------------------------

muter(retirer_hypothese(N), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, _), Hs, Hs2), !.
muter(changer_nature(N1, N2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N1, C), Hs, Hs1), !, sort([hyp(N2, C)|Hs1], Hs2).
muter(changer_provenance(P1, P2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, connaissance(F, P1, C)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P2, C))|Hs1], Hs2).
muter(changer_conditions(C1, C2), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    select(hyp(N, connaissance(F, P, C1)), Hs, Hs1), !, sort([hyp(N, connaissance(F, P, C2))|Hs1], Hs2).
muter(remplacer_lien(L), preuve(I, V, R, S, [j(C, A, appui(As, E, P, _))|Js], Hs),
      preuve(I, V, R, S, [j(C, A, appui(As, E, P, L))|Js], Hs)).
muter(ajouter_hypothese(H), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :- sort([H|Hs], Hs2).
muter(remplacer_hypothese(hyp(N, Ct)), preuve(I, V, R, S, J, Hs), preuve(I, V, R, S, J, Hs2)) :-
    functor(Ct, F, A), functor(Ct0, F, A), select(hyp(N, Ct0), Hs, Hs1), !, sort([hyp(N, Ct)|Hs1], Hs2).
muter(changer_langues(L1, L2), preuve(I, Vs, R, S, J, Hs), preuve(I, Vs2, R, S, J, Hs)) :-
    select(L1, Vs, Vs1), !, append(Vs1, [L2], Vs2).
muter(et(Ms), P, P2) :- foldl([M, A, B]>>muter(M, A, B), Ms, P, P2).
muter(forger_preuve(Js, Hs), preuve(I, V, R, _, _, _), preuve(I, V, R, Sigma, Js, Hs)) :-
    findall(Va, ( member(j(_, A, _), Js), sous_var(A, Va) ), Vs0), sort(Vs0, Vs),
    findall(Va-X, ( member(Va, Vs), Va = v(N), ( N == x -> X = e1 ; N == y -> X = e2 ) ), Sigma).
sous_var(v(N), v(N)) :- !.
sous_var(T, V) :- compound(T), T =.. [_|As], member(A, As), sous_var(A, V).

% les altérations qui changent le K présenté au vérificateur (la preuve reste celle du cas)
k_altere(verifier_avec_mode(_)).
k_altere(verifier_sans_lexique_partiel).

% le K qu'on présente au vérificateur : celui du cas, ou celui d'un autre mode
k_presente(verifier_avec_mode(M), Id, K) :- !, cas(Id, 1, _, Kn, _, _, _, _, _, _, _), k_nomme(Kn, M, K).
k_presente(verifier_sans_lexique_partiel, Id, K) :- !, cas(Id, 1, _, Kn, Mode, _, _, _, _, _, _), k_sans_lexique_partiel(Kn, Mode, K).

:- begin_tests(verificateur_acceptation).

test(preuves_de_la_reference_acceptees, [forall(( cas(Id, 1, _, _, _, _, _, _, _, attendu(St, _), _), memberchk(St, [etablie, etablie_sous_hypotheses]) ))]) :-
    cas(Id, 1, _, Kn, Mode, LT, LQ, Fs, Q, _, _), k_du_cas(Kn, Mode, K), graphe_du_cas(LT, Fs, G),
    preuves_reference(K, G, Q, [langue_requete(LQ)], Ps), Ps \== [],
    forall(member(P, Ps), ( ver(K, G, Q, LQ, P, V), ( V == accepte -> true ; format(user_error, "~w : ~q~n", [Id, V]), fail ) )).
% le harnais lui-même (point 13) : lexique_partiel/1 est déclaré par les K qui le portent, dans les deux modes, et par eux seuls
test(harnais_declare_lexique_partiel) :-
    k_nomme(k_lp_en, complet, K1), assertion(K1:lexique_partiel(en)), assertion(\+ K1:lexique_partiel(fr)),
    k_nomme(k_lp_en, attestees_seules, K2), assertion(K2:lexique_partiel(en)), assertion(\+ K2:lexique_partiel(fr)),
    k_nomme(k_lp_fr, complet, K3), assertion(K3:lexique_partiel(fr)), assertion(\+ K3:lexique_partiel(en)),
    k_nomme(k_lp, complet, K4), assertion(\+ K4:lexique_partiel(_)),
    k_nomme(k1, complet, K5), assertion(\+ K5:lexique_partiel(_)),
    % l'entrée n'est pas un fait : aucun sens ni fondement de plus
    assertion(\+ K1:sens(en, n, lion, _)), assertion(\+ ( K1:fondement(F, _), F = lexique_partiel(_) )),
    k_sans_lexique_partiel(k_lp_en, complet, K6), assertion(\+ K6:lexique_partiel(_)), assertion(K6:sens(en, n, lioness, c_lionne)),
    K6:version(V6), K1:version(V1), assertion(V6 == V1).
test(ancien_appel_est_une_erreur, [throws(error(verificateur_appel_obsolete(_), _))]) :-
    preuve_du_cas(c01_lionne_exhaustive, K, G, Q, _, P), verifier(K, G, Q, P, _).

:- end_tests(verificateur_acceptation).

:- begin_tests(verificateur_mutations_0_4).

% le banc du § 5, tel qu'écrit dans cas_0_4.pl (tranche 1 : m01 à m16, puis m21 à m32 de l'audit de sûreté ; m17 à m20 sont de tranche 2)
test(mutation, [forall((mutation(Id, Cas0, _, _), cas(Cas0, 1, _, _, _, _, _, _, _, _, _))), nondet]) :-
    mutation(Id, Cas, Alt, Ctl),
    preuve_ou_gabarit(Cas, K0, G, Q, LQ, P),
    (   k_altere(Alt) -> k_presente(Alt, Cas, K), P2 = P
    ;   K = K0, muter(Alt, P, P2) ),
    ver(K, G, Q, LQ, P2, V),
    (   rejetee_par(V, Ctl) -> true
    ;   format(user_error, "~w : verdict ~q, raison attendue ~w~n", [Id, V, Ctl]), fail ).

% la chaîne du cas c19 a son pas non certain au milieu ; ici au début (wyvern) et à la fin (c31, ci-dessus)
extra(Nom, Faits, Req, LQ, Mut, Ctl) :- extra_(Nom, Faits, Req, LQ, Mut, Ctl).
extra_(debut_de_chaine, [entite(e1, wyvern, p_1)], requete(q, type(v(x), monster)), en, retirer_hypothese(connaissance_non_attestee), hypotheses).
extra_(debut_de_chaine_fondements, [entite(e1, wyvern, p_1)], requete(q, type(v(x), monster)), en,
       changer_nature(connaissance_non_attestee, connaissance_contestee), fondements).
extra_(nature_en_lecture_sens, [entite(e1, basilisk, p_1)], requete(q, type(v(x), monster)), en,
       changer_nature(connaissance_non_attestee, lecture_sens), hypotheses).
extra_(sens_suppose_en_trop, [entite(e1, lioness, p_1)], requete(q, type(v(x), feline)), en,
       ajouter_hypothese(hyp(lecture_sens, sens_suppose(e1, lioness, feline))), hypotheses).
extra_(pas_invente, [entite(e1, basilisk, p_1)], requete(q, type(v(x), monster)), en,
       remplacer_lien(couverture(basilisk, c_basilic, [[c_basilic, c_reptile_fabuleux, c_monstre]])), liens).
extra_(couverture_reecrite_sans_hyp, [entite(e1, cat, p_1)], requete(q, type(v(x), feline)), en,
       remplacer_lien(chemin(cat, [c_chat, c_felin])), liens).
extra_(fait_d_une_autre_langue, [entite(e1, lion, p_1)], requete(q, type(v(x), felin)), fr,
       remplacer_hypothese(hyp(connaissance_non_attestee, connaissance(sens(en, n, lion, c_lion), prov(essai), conditions(en, essai)))),
       fondements).
extra_(sens_en_trop_dans_couverture_exhaustive, [entite(e1, lioness, p_1)], requete(q, type(v(x), feline)), en,
       remplacer_lien(couverture(lioness, c_leo, [[c_lionne, c_lion, c_felin]])), liens).
extra_(sens_temoin_etranger, [entite(e1, lion, p_1)], requete(q, type(v(x), felin)), fr,
       remplacer_lien(couverture(lion, c_leo, [[c_lion, c_felin]])), liens).

test(mutation_supplementaire, [forall(extra_(Nom, _, _, _, _, _))]) :-
    extra_(Nom, Fs, Req, LQ, Alt, Ctl),
    k_nomme(k1, complet, K), graphe_du_cas(LQ, Fs, G),
    preuves_reference(K, G, Req, [langue_requete(LQ)], [P|_]),
    muter(Alt, P, P2), P2 \== P,
    ver(K, G, Req, LQ, P2, V),
    (   rejetee_par(V, Ctl) -> true
    ;   format(user_error, "~w : verdict ~q, raison attendue ~w~n", [Nom, V, Ctl]), fail ).

test(l_original_des_supplementaires_est_accepte, [forall(extra_(Nom, _, _, _, _, _))]) :-
    extra_(Nom, Fs, Req, LQ, _, _),
    k_nomme(k1, complet, K), graphe_du_cas(LQ, Fs, G),
    preuves_reference(K, G, Req, [langue_requete(LQ)], Ps), Ps = [_|_],
    forall(member(P, Ps), ver(K, G, Req, LQ, P, accepte)).

% les mutations générales de 0.3, sur chaque preuve des cas
alterer(sigma_changee, preuve(I, V, R, [v(N)-X|S], J, H), preuve(I, V, R, [v(N)-Y|S], J, H), G) :-
    once(( member(entite(Y, _, _), G), Y \== X )).     % once/1 : une coupure nue retirerait les clauses suivantes de alterer/4
alterer(variable_etrangere, preuve(I, V, R, S, J, H), preuve(I, V, R, [v(etrangere)-e1|S], J, H), _).
alterer(regime_change, preuve(I, V, R, S, J, H), preuve(I, V, R2, S, J, H), _) :- ( R == figuration -> R2 = classement ; R2 = figuration ).
alterer(version_du_noyau, preuve(I, [noyau(_)|Vs], R, S, J, H), preuve(I, [noyau('noyau 0.3')|Vs], R, S, J, H), _).
alterer(empreinte, preuve(I, [N, C, graphe(_)|Vs], R, S, J, H), preuve(I, [N, C, graphe(0)|Vs], R, S, J, H), _).
alterer(version_de_k, preuve(I, [N, connaissances(_)|Vs], R, S, J, H), preuve(I, [N, connaissances(autre)|Vs], R, S, J, H), _).
alterer(terme_parasite, preuve(I, V, R, S, J, H), preuve(I, V, R, S, [parasite|J], H), _).
alterer(justification_doublee, preuve(I, V, R, S, [J0|J], H), preuve(I, V, R, S, [J0, J0|J], H), _).
alterer(chemin_deplace, preuve(I, V, R, S, [j(_, A, Ap)|J], H), preuve(I, V, R, S, [j([7], A, Ap)|J], H), _).
alterer(appui_inexistant, preuve(I, V, R, S, [j(C, A, appui(_, E, P, L))|J], H), preuve(I, V, R, S, [j(C, A, appui(inexistant, E, P, L))|J], H), _) :-
    A \= nom(_, _).
alterer(hypothese_ajoutee, preuve(I, V, R, S, J, H), preuve(I, V, R, S, J, H2), _) :-
    sort([hyp(lecture_sens, sens_suppose(zz, zz, zz))|H], H2).
alterer(hypothese_retiree, preuve(I, V, R, S, J, [_|H]), preuve(I, V, R, S, J, H), _).
alterer(langues_changees, preuve(I, [N, C, G0, langues(A, B)], R, S, J, H), preuve(I, [N, C, G0, langues(B, A)], R, S, J, H), _) :- A \== B.
alterer(langues_changees_b, preuve(I, [N, C, G0, langues(A, _)], R, S, J, H), preuve(I, [N, C, G0, langues(A, zz)], R, S, J, H), _).

% les noms des mutations générales, énumérés à la main : le test ci-dessous exécute CHACUNE (une mutation par nom, séparément) ;
% la liste doit être celle des clauses de alterer/4 (contrôle ensuite : une clause hors liste, ou une clause retirée par une coupure, fait échouer)
mutation_generale(sigma_changee).        mutation_generale(variable_etrangere).   mutation_generale(regime_change).
mutation_generale(version_du_noyau).     mutation_generale(empreinte).            mutation_generale(version_de_k).
mutation_generale(terme_parasite).       mutation_generale(justification_doublee). mutation_generale(chemin_deplace).
mutation_generale(appui_inexistant).     mutation_generale(hypothese_ajoutee).    mutation_generale(hypothese_retiree).
mutation_generale(langues_changees).     mutation_generale(langues_changees_b).

% toutes les preuves de référence des cas établis (une par cas), avec leur contexte
cas_etablis(Cs) :-
    findall(c(Id, K, G, Q, LQ, P),
            ( cas(Id, 1, _, _, _, _, _, _, _, attendu(St, _), _), memberchk(St, [etablie, etablie_sous_hypotheses]),
              preuve_du_cas(Id, K, G, Q, LQ, P) ),
            Cs).

% une mutation appliquée à une preuve : applicable = elle réussit et change la preuve
appliquee(Nom, P, G, P2) :- alterer(Nom, P, P2, G), P2 \== P.

test(mutations_generales_les_clauses_sont_toutes_enumerees) :-
    findall(N, clause(alterer(N, _, _, _), _), Ns),
    findall(N, mutation_generale(N), Ms),
    msort(Ns, Ns1), msort(Ms, Ms1),
    ( Ns1 == Ms1 -> true ; format(user_error, "alterer/4 : clauses ~q, liste ~q~n", [Ns1, Ms1]), fail ).

% chaque mutation, séparément : elle doit s'appliquer à au moins une preuve (sinon elle ne teste rien : échec, pas de silence)
% et être rejetée sur chaque preuve où elle s'applique
test(mutations_generales, [forall(mutation_generale(Nom))]) :-
    cas_etablis(Cs), Cs \== [],
    findall(Id-V, ( member(c(Id, K, G, Q, LQ, P), Cs), appliquee(Nom, P, G, P2), ver(K, G, Q, LQ, P2, V) ), Verdicts),
    (   Verdicts == []
    ->  format(user_error, "mutation ~w : applicable a aucune preuve des cas (elle ne teste rien)~n", [Nom]), fail
    ;   findall(Id, member(Id-accepte, Verdicts), Acceptees),
        (   Acceptees == [] -> true
        ;   format(user_error, "mutation ~w acceptee sur ~q~n", [Nom, Acceptees]), fail ) ).

% une mutation rejetée doit l'être par un contrôle nommé (rejete(Raisons)), jamais autrement
test(mutations_generales_verdict_de_rejet, [forall(mutation_generale(Nom))]) :-
    cas_etablis(Cs),
    findall(Id-V, ( member(c(Id, K, G, Q, LQ, P), Cs), appliquee(Nom, P, G, P2), ver(K, G, Q, LQ, P2, V), V \= rejete(_) ), Autres),
    (   Autres == [] -> true ; format(user_error, "mutation ~w : verdict non rejete ~q~n", [Nom, Autres]), fail ).

% le graphe altéré, l'empreinte recalculée pour que ce soit le contrôle visé qui rejette
graphe_altere(assertion_niee, G, E, G2) :- select(polarite(E, pos), G, G1), G2 = [polarite(E, neg)|G1].
graphe_altere(autre_source, G, E, G2) :- select(enonciateur(E, auteur), G, G1), G2 = [enonciateur(E, cite(x))|G1].
graphe_altere(seulement_possible, G, E, G2) :- select(modalite(E, affirme), G, G1), G2 = [modalite(E, possible)|G1].
graphe_altere(hors_de_l_image, G, E, G2) :- select(portee(E, represente), G, G1), G2 = [portee(E, source)|G1].
graphe_altere(dans_une_alternative, G, E, [alternative(g_alt, [E, E])|G]) :- \+ memberchk(alternative(_, _), G).

altere_nom(assertion_niee). altere_nom(autre_source). altere_nom(seulement_possible). altere_nom(hors_de_l_image).
altere_nom(dans_une_alternative).
test(graphes_alteres, [nondet, forall(( cas(Id, 1, _, _, _, _, _, _, _, attendu(etablie, _), _), altere_nom(Nom)))]) :-
    preuve_du_cas(Id, K, G, Q, LQ, P), P = preuve(I, [N, C, graphe(_), L], R, S, [j(_, _, appui(_, E, _, _))|_], H),
    memberchk(entite(E, _, _), G),
    graphe_altere(Nom, G, E, G2), msort(G2, Gs), variant_sha1(Gs, Hh),
    P = preuve(_, _, _, _, Js, _), P3 = preuve(I, [N, C, graphe(Hh), L], R, S, Js, H),
    ver(K, G2, Q, LQ, P3, V), V \== accepte.

:- end_tests(verificateur_mutations_0_4).
