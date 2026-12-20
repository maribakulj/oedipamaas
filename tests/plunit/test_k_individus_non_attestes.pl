:- encoding(utf8).
/*  Q-A1 (a), décision du 19/12 : le constructeur émet, en mode `complet`, les alias et les distinctions d'individus PROPOSÉS ou CONTESTÉS, avec leur
    fondement `hypothese(…)` ; rien ne change en `attestees_seules` ; une relation rejetée n'est jamais compilée.
    Spécification : /home/user/donnees/etudes/arbitrages_ca_1912/SPEC_QA1.md, § 1 (règles Q1-1 à Q1-5) et § 2 ; NOYAU_0_4.md § 1.4 ; SPECIFICATION_K.md § 7.2.

    Configuration d'essai minimale (celle de la CI + 14 individus, usage `tests`, jugements `fixture_qa1`), un couple d'individus par cas :
      a (ia1, ia2) : alias PROPOSÉ (aucun jugement)
      b (ib1, ib2) : alias CONTESTÉ (un jugement attestee, un jugement rejetee)
      c (ic1, ic2) : distinction PROPOSÉE
      d (id1, id2) : alias REJETÉ (un jugement rejetee seul)
      e (ie1, ie2) : alias PROPOSÉ ET distinction ATTESTÉE sur le même couple (conflit F-2 : admis, Q1-4)
      f (if1, if2) : distinction REJETÉE
      g (ig1, ig2) : alias ATTESTÉ (témoin : comportement inchangé)
    Valeurs attendues, tirées de la spécification (jamais d'une sortie) :
      complet          : alias_k a, b, e (hypothèses), g (attestee) = 4 dont 3 non certains ; distincts_k c (hypothèse), e (attestee) = 2 dont 1 non certain ;
                         compiler_relations_d_individus_non_attestees = 6 (a, b, c, d, e-alias, f : les relations non attestées rencontrées, dont les rejetées).
      attestees_seules : alias_k g seul (1) ; distincts_k e seul (1) ; 0 non certain ; même compteur de relations non attestées (6).
      partout          : rien pour d ni pour f.
    Une variante `k5` porte un alias ATTESTÉ et une distinction ATTESTÉE sur le même couple : INV-K5 reste contrôlé (violation primaire, K non chargeable).

    NOTE (adjudication de l'orchestrateur, Q1-3) : lorsqu'une relation attestée et une relation rejetée portent le MÊME fait d'individu (deux relations
    distinctes pour un même couple), le fondement reste celui des relations visibles, donc `attestee` : comportement d'avant conservé, `attestees_seules`
    inchangé. Cela diffère des inclusions (où la contestation l'emporte) ; ce n'est pas une règle nouvelle et elle n'est pas testée ici.
    Les K construits vont dans des dossiers temporaires, jamais dans le dépôt. */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/k/lire_k').
:- use_module('../../oedipamaas/k/connaissances_k', []).

:- dynamic ici_/1, dossier_/2, cache_/2.
:- prolog_load_context(directory, D), assertz(ici_(D)).
:- at_halt(forall(retract(dossier_(_, D)), catch(delete_directory_and_contents(D), _, true))).

racine(R) :- ici_(D), file_directory_name(D, D1), file_directory_name(D1, R).
construire_pl(P) :- racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P).

individus_qa1(T) :-
    Ns = [ia1-'Aurelien', ia2-'Aurelio', ib1-'Basile', ib2-'Basilio', ic1-'Clovis', ic2-'Clovin', id1-'Dorian', id2-'Doriel',
           ie1-'Eliot', ie2-'Eliel', if1-'Fabrice', if2-'Fabrel', ig1-'Gaspard', ig2-'Gaspar', ih1-'Hector', ih2-'Hectar'],
    findall(L, ( member(I-N, Ns), format(string(L), "individu(~w, 'redaction:qa1', ['~w']).~n", [I, N]) ), Ls),
    atomic_list_concat(Ls, T).
relations_qa1(complet, "relation_individus(r_a, alias, ia1, ia2, 'redaction:qa1').\nrelation_individus(r_b, alias, ib1, ib2, 'redaction:qa1').\nrelation_individus(r_c, distinction, ic1, ic2, essai).\nrelation_individus(r_d, alias, id1, id2, 'redaction:qa1').\nrelation_individus(r_e_alias, alias, ie1, ie2, 'redaction:qa1').\nrelation_individus(r_e_dist, distinction, ie1, ie2, essai).\nrelation_individus(r_f, distinction, if1, if2, essai).\nrelation_individus(r_g, alias, ig1, ig2, 'redaction:qa1').\n").
relations_qa1(k5, "relation_individus(r_h_alias, alias, ih1, ih2, 'redaction:qa1').\nrelation_individus(r_h_dist, distinction, ih1, ih2, essai).\n").
jugements_qa1(complet, [j(j_b_att, alias(ib1, ib2), attestee), j(j_b_rej, alias(ib1, ib2), rejetee), j(j_d_rej, alias(id1, id2), rejetee),
                        j(j_e_dist, distinction(ie1, ie2), attestee), j(j_f_rej, distinction(if1, if2), rejetee), j(j_g_att, alias(ig1, ig2), attestee)]).
jugements_qa1(k5, [j(j_h_alias, alias(ih1, ih2), attestee), j(j_h_dist, distinction(ih1, ih2), attestee)]).
jug_ligne(j(Etiq, Sel, Statut), L) :-
    format(string(L), "jugement(~q, ~q, ~q, personne(fixture_qa1), relecture_de_test, iconographie_fr, qa1_1, '2026-12-19', 'essai Q-A1', []).~n", [Etiq, Sel, Statut]).

% variante : complet | attestees_seules (mêmes données, mode du K nommé différent) | k5
config_qa1(Variante, Config, Jugements) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/configs/ci.pl', F), read_file_to_string(F, T0, [encoding(utf8)]),
    sub_string(T0, B, _, A, "'jugements_ci.pl'"), !,
    sub_string(T0, 0, B, _, Av), sub_string(T0, _, A, 0, Ap),
    atomic_list_concat([Av, "'jugements_qa1.pl'", Ap], T1),
    sub_atom(T1, Bm, _, Am, 'attestees_seules)'), !, sub_atom(T1, 0, Bm, _, Av2), sub_atom(T1, _, Am, 0, Ap2),
    individus_qa1(Is),
    (   Variante == attestees_seules -> Mode = 'attestees_seules)', Donnees = complet ; Mode = 'complet)', ( Variante == k5 -> Donnees = k5 ; Donnees = complet ) ),
    relations_qa1(Donnees, Rels), jugements_qa1(Donnees, Js), maplist(jug_ligne, Js, JLs), atomic_list_concat(JLs, Jugements),
    atomic_list_concat([Av2, Mode, Ap2, "\n", Is, Rels], Config).

construire(Variante, Dossier, Code) :-
    (   dossier_(Variante, D0) -> Dossier = D0, cache_(Variante, Code)
    ;   tmp_file(qa1_ind, D1), make_directory_path(D1), Dossier = D1,
        directory_file_path(D1, 'cfg', Cfg), make_directory_path(Cfg),
        config_qa1(Variante, C, J),
        directory_file_path(Cfg, 'ci.pl', FC), directory_file_path(Cfg, 'jugements_qa1.pl', FJ),
        setup_call_cleanup(open(FC, write, S1, [encoding(utf8)]), write(S1, C), close(S1)),
        setup_call_cleanup(open(FJ, write, S2, [encoding(utf8)]), write(S2, J), close(S2)),
        directory_file_path(D1, 'sortie', Sortie), make_directory_path(Sortie),
        racine(R), construire_pl(P),
        process_create(path(swipl), [P, '--config', FC, '--sortie', Sortie],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut), ( Statut = exit(Code) -> true ; Code = Statut ),
        ( ( Err == "" ; Variante == k5 ) -> true ; format(user_error, "~s~n", [Err]) ),
        assertz(dossier_(Variante, D1)), assertz(cache_(Variante, Code))
    ).

sortie(V, S) :- construire(V, D, _), directory_file_path(D, 'sortie', S).
termes_k(V, Ts) :- sortie(V, S), directory_file_path(S, 'k.pl', F), lire_termes(F, k, Ts).
violations(V, Vs) :- sortie(V, S), directory_file_path(S, 'violations.pl', F), lire_termes(F, violations, Vs).
manifeste(V, M) :- sortie(V, S), directory_file_path(S, 'manifeste.pl', F), lire_termes(F, manifeste, M).
compte(V, Nom, N) :- manifeste(V, M), memberchk(comptes(Nom, N), M).

% l'identifiant de la relation d'individus d'étiquette Etiq (la relation qui porte ce bloc de configuration)
rel_id(Ts, Etiq, Esp, I1, I2, Rel) :-
    member(relation(Rel, Esp, [I1, I2], _, _, prov(_, bloc(Etiq), _)), Ts), !.

perimetre(iconographie_fr).
nature_hyp(non_attestee, connaissance_non_attestee).
nature_hyp(contestee, connaissance_contestee).

alias_faits(Ts, L) :- findall(I1-I2, member(alias_k(I1, I2, _, _, _), Ts), L0), sort(L0, L).
distincts_faits(Ts, L) :- findall(I1-I2-S, member(distincts_k(I1, I2, S, _, _), Ts), L0), sort(L0, L).
fond_alias(Ts, I1, I2, F) :- findall(X, member(fondement_k(alias(I1, I2), X), Ts), [F]).           % INV-K1 : exactement un
fond_dist(Ts, I1, I2, S, F) :- findall(X, member(fondement_k(distincts(I1, I2, S), X), Ts), [F]).

:- begin_tests(k_individus_non_attestes).

% === complet : les faits et leurs fondements (Q1-1) ===========================================================================================
test(complet_construction_code_0) :- construire(complet, _, 0).

test(complet_les_alias_emis_sont_proposes_contestes_et_attestes_pas_le_rejete) :-
    termes_k(complet, Ts), alias_faits(Ts, As),
    As == [ia1-ia2, ib1-ib2, ie1-ie2, ig1-ig2].
test(complet_les_distinctions_emises_sont_proposee_et_attestee_pas_la_rejetee) :-
    termes_k(complet, Ts), distincts_faits(Ts, Ds),
    Ds == [ic1-ic2-essai, ie1-ie2-essai],
    findall(I1-I2-S, member(distinction_individus_k(I1, I2, S, _, _), Ts), DIs0), sort(DIs0, DIs), DIs == Ds.

test(complet_alias_propose_hypothese_connaissance_non_attestee) :-
    termes_k(complet, Ts), rel_id(Ts, r_a, alias, ia1, ia2, R), perimetre(P),
    fond_alias(Ts, ia1, ia2, F),
    F == hypothese(connaissance_non_attestee, prov_k([rel(R)], []), conditions(toutes, P)).
test(complet_alias_conteste_hypothese_connaissance_contestee_avec_les_deux_jugements) :-
    termes_k(complet, Ts), rel_id(Ts, r_b, alias, ib1, ib2, R), perimetre(P),
    fond_alias(Ts, ib1, ib2, F),
    F = hypothese(connaissance_contestee, prov_k(Items, Jugs), Cond),
    Items == [rel(R)], Cond == conditions(toutes, P),
    findall(St, member(jugement(_, R, St, _, _, _, _, _, _, _), Ts), Sts0), msort(Sts0, Sts), Sts == [attestee, rejetee],
    findall(J, member(jugement(J, R, _, _, _, _, _, _, _, _), Ts), Js0), msort(Js0, JsS), msort(Jugs, JugsS), JsS == JugsS.
test(complet_distinction_proposee_hypothese_connaissance_non_attestee) :-
    termes_k(complet, Ts), rel_id(Ts, r_c, distinction, ic1, ic2, R), perimetre(P),
    fond_dist(Ts, ic1, ic2, essai, F),
    F == hypothese(connaissance_non_attestee, prov_k([rel(R)], []), conditions(toutes, P)).
test(complet_alias_et_distinction_attestes_gardent_leur_fondement_attestee) :-
    termes_k(complet, Ts),
    fond_alias(Ts, ig1, ig2, FA), FA = attestee(prov_k([rel(_)], [_])),
    fond_dist(Ts, ie1, ie2, essai, FD), FD = attestee(prov_k([rel(_)], [_])).
test(complet_le_conflit_f2_est_dans_k_alias_propose_contre_distinction_attestee) :-
    termes_k(complet, Ts), rel_id(Ts, r_e_alias, alias, ie1, ie2, R),
    fond_alias(Ts, ie1, ie2, hypothese(connaissance_non_attestee, prov_k([rel(R)], []), _)),
    fond_dist(Ts, ie1, ie2, essai, attestee(_)).
test(complet_chaque_fait_a_exactement_un_fondement_inv_k1) :-
    termes_k(complet, Ts),
    forall(member(alias_k(I1, I2, _, _, _), Ts), fond_alias(Ts, I1, I2, _)),
    forall(member(distincts_k(I1, I2, S, _, _), Ts), fond_dist(Ts, I1, I2, S, _)).

% === le rejeté : absent partout (Q1-3) =========================================================================================================
test(rejete_aucun_fait_ni_fondement_ni_citation, [forall(member(V, [complet, attestees_seules]))]) :-
    termes_k(V, Ts),
    rel_id(Ts, r_d, alias, id1, id2, Rd), rel_id(Ts, r_f, distinction, if1, if2, Rf),
    \+ member(alias_k(id1, id2, _, _, _), Ts), \+ member(alias_k(id2, id1, _, _, _), Ts),
    \+ member(distincts_k(if1, if2, _, _, _), Ts), \+ member(distincts_k(if2, if1, _, _, _), Ts),
    \+ member(distinction_individus_k(if1, if2, _, _, _), Ts),
    \+ member(fondement_k(alias(id1, id2), _), Ts), \+ member(fondement_k(distincts(if1, if2, _), _), Ts),
    forall(member(fondement_k(_, F), Ts),
           (   F = hypothese(_, prov_k(Its, _), _) -> \+ ( member(rel(Rd), Its) ; member(rel(Rf), Its) )
           ;   F = attestee(prov_k(Its, _)) -> \+ ( member(rel(Rd), Its) ; member(rel(Rf), Its) )
           ;   true )).

% === attestees_seules : rien ne change (Q1-2) ==================================================================================================
test(attestees_seules_construction_code_0) :- construire(attestees_seules, _, 0).
test(attestees_seules_seuls_les_faits_attestes_sont_emis) :-
    termes_k(attestees_seules, Ts),
    alias_faits(Ts, As), As == [ig1-ig2],
    distincts_faits(Ts, Ds), Ds == [ie1-ie2-essai],
    forall(member(fondement_k(alias(_, _), F), Ts), F = attestee(_)),
    forall(member(fondement_k(distincts(_, _, _), F), Ts), F = attestee(_)),
    \+ ( member(distincts_k(ic1, ic2, _, _, _), Ts) ), \+ member(alias_k(ia1, ia2, _, _, _), Ts), \+ member(alias_k(ib1, ib2, _, _, _), Ts),
    \+ member(alias_k(ie1, ie2, _, _, _), Ts).
test(attestees_seules_est_la_restriction_de_complet_aux_faits_attestes) :-
    termes_k(complet, Tc), termes_k(attestees_seules, Ta),
    findall(I1-I2, ( member(alias_k(I1, I2, _, _, _), Tc), member(fondement_k(alias(I1, I2), attestee(_)), Tc) ), AC0), sort(AC0, AC),
    alias_faits(Ta, AA), AC == AA,
    findall(I1-I2-S, ( member(distincts_k(I1, I2, S, _, _), Tc), member(fondement_k(distincts(I1, I2, S), attestee(_)), Tc) ), DC0), sort(DC0, DC),
    distincts_faits(Ta, DA), DC == DA.

% === les compteurs (Q1-5) ======================================================================================================================
test(compteurs_complet) :-
    compte(complet, compiler_alias, 4), compte(complet, compiler_distincts, 2),
    compte(complet, compiler_alias_non_certains, 3), compte(complet, compiler_distincts_non_certains, 1),
    compte(complet, compiler_relations_d_individus_non_attestees, 6).
test(compteurs_attestees_seules) :-
    compte(attestees_seules, compiler_alias, 1), compte(attestees_seules, compiler_distincts, 1),
    compte(attestees_seules, compiler_alias_non_certains, 0), compte(attestees_seules, compiler_distincts_non_certains, 0),
    compte(attestees_seules, compiler_relations_d_individus_non_attestees, 6).
test(les_compteurs_comptent_les_faits_du_k_lui_meme, [forall(member(V, [complet, attestees_seules]))]) :-
    termes_k(V, Ts),
    findall(x, member(alias_k(_, _, _, _, _), Ts), As), length(As, NA), compte(V, compiler_alias, NA),
    findall(x, member(distincts_k(_, _, _, _, _), Ts), Ds), length(Ds, ND), compte(V, compiler_distincts, ND),
    findall(x, ( member(alias_k(I1, I2, _, _, _), Ts), member(fondement_k(alias(I1, I2), hypothese(_, _, _)), Ts) ), NCA), length(NCA, NNCA),
    compte(V, compiler_alias_non_certains, NNCA),
    findall(x, ( member(distincts_k(I1, I2, S, _, _), Ts), member(fondement_k(distincts(I1, I2, S), hypothese(_, _, _)), Ts) ), NCD), length(NCD, NNCD),
    compte(V, compiler_distincts_non_certains, NNCD).
test(les_designations_ne_changent_pas_et_restent_attestees, [forall(member(V, [complet, attestees_seules]))]) :-
    termes_k(V, Ts),
    forall(member(designe_k(L, C, I, _), Ts), member(fondement_k(designe(L, C, I), attestee(_)), Ts)),
    findall(I, member(designe_k(_, _, I, _), Ts), Is0), sort(Is0, Is), length(Is, 16).

% === le K se charge dans le noyau : pas de violation INV-K5 (Q1-4) ============================================================================
test(complet_aucune_violation_primaire_et_pas_d_inv_k5, [forall(member(V, [complet, attestees_seules]))]) :-
    violations(V, Vs),
    \+ member(violation(_, primaire, _, _), Vs), \+ member(violation('INV-K5', _, _, _), Vs).
test(complet_le_chargeur_du_noyau_accepte_le_k_avec_le_conflit_f2, [forall(member(V, [complet, attestees_seules]))]) :-
    sortie(V, S), connaissances_k:charger(S).
test(complet_le_noyau_voit_l_alias_non_certain_avec_son_fondement_d_hypothese) :-
    sortie(complet, S), connaissances_k:charger(S),
    connaissances_k:fondement(alias(ie1, ie2), hypothese(connaissance_non_attestee, _, _)),
    connaissances_k:fondement(alias(ib1, ib2), hypothese(connaissance_contestee, _, _)).

% === INV-K5 reste contrôlé pour les alias CERTAINS (Q1-4) ======================================================================================
test(k5_un_alias_certain_entre_deux_individus_certainement_distincts_reste_une_violation_primaire) :-
    construire(k5, _, 1),
    violations(k5, Vs),
    findall(V, ( member(V, Vs), V = violation('INV-K5', primaire, distincts(ih1, ih2, _), extremites_reliees_par_des_alias_certains) ), [_]).
test(k5_le_k_n_est_pas_chargeable) :-
    sortie(k5, S), \+ catch(connaissances_k:charger(S), _, fail).

:- end_tests(k_individus_non_attestes).
