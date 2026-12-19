:- encoding(utf8).
/*  G-8 : les relations d'espèce `exhaustivite_designation` déclarées par config(relation_exhaustivite_designation, rd(Etiquette, Langue, Cle, Individus))
    sont émises par le qualifier, compilées et chargeables (NOYAU_0_4.md, § 1.3 et § 6, P5 ; SPECIFICATION_K.md, § 6 ; INV-X1, INV-X2).

    Le défaut : qualifier/3 jugeait ces relations sans les mettre dans son résultat ; le compilateur ne les voyait donc jamais et le chargeur du noyau
    refusait un K dont un jugement portait sur elles (qualifications_recalculees_differentes).

    Ce que la spécification dit, et que ces tests vérifient sur de petites configurations écrites à la main (les ressources de tests/donnees_ci, trois
    individus d'essai, trois relations rd) :
      - une relation conforme (la liste égale Dom(L, Cle) compilé, non vide) jugée `attestee` donne exhaustif_designe_k/3 de fondement `attestee` ;
      - une relation conforme sans jugement est `proposee` : en mode complet, un fait exhaustif d'hypothèse `connaissance_non_attestee` ;
      - une relation non conforme (INV-X2) n'est pas compilée en fait exhaustif ; la violation primaire est rapportée, le code est 1 et le K n'est pas
        chargeable (§ 6.3 : un K qui a une violation primaire n'est pas chargeable) ;
      - la relation (conforme ou non) et sa qualification sont dans k.pl : le chargeur recalcule les mêmes qualifications ;
      - le compte compiler_exhaustifs_designation est celui des faits compilés, compiler_exhaustivites_designation_non_conformes celui des non conformes.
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

% --- les deux configurations : celle de la CI (mode complet), plus trois individus et des relations rd ------------------------------------------------
% Individus : g8_a (« Aldo »), g8_b1 et g8_b2 (deux « Bero »), g8_c (« Cyrille »).
%   rd_aldo   : [g8_a] pour ALDO : conforme, jugée attestee par une relectrice d'essai
%   rd_bero   : [g8_b1, g8_b2] pour BERO : conforme, sans jugement (proposee)
%   rd_cyrille: [g8_c, g8_a] pour CYRILLE : NON conforme (Dom(fr, CYRILLE) = [g8_c]), jugée attestee
individus_g8("individu(g8_a, 'redaction:g8', ['Aldo']).\nindividu(g8_b1, 'redaction:g8', ['Bero']).\nindividu(g8_b2, 'redaction:g8', ['Bero']).\nindividu(g8_c, 'redaction:g8', ['Cyrille']).\n").
rd_conformes("config(relation_exhaustivite_designation, rd(rd_aldo, fr, 'ALDO', [g8_a])).\nconfig(relation_exhaustivite_designation, rd(rd_bero, fr, 'BERO', [g8_b1, g8_b2])).\n").
rd_non_conforme("config(relation_exhaustivite_designation, rd(rd_cyrille, fr, 'CYRILLE', [g8_c, g8_a])).\n").
jug_ligne(Etiq, Sel, Statut, L) :-
    format(string(L), "jugement(~q, ~q, ~q, personne(fixture_g8), relecture_de_test, iconographie_fr, g8_1, '2026-12-17', 'attestation d essai', []).~n", [Etiq, Sel, Statut]).

config_g8(Variante, Config, Jugements) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/configs/ci.pl', F), read_file_to_string(F, T0, [encoding(utf8)]),
    sub_string(T0, B, _, A, "'jugements_ci.pl'"), !,
    sub_string(T0, 0, B, _, Av), sub_string(T0, _, A, 0, Ap),
    atomic_list_concat([Av, "'jugements_g8.pl'", Ap], T1),
    sub_atom(T1, Bm, _, Am, 'attestees_seules)'), !, sub_atom(T1, 0, Bm, _, Av2), sub_atom(T1, _, Am, 0, Ap2),
    individus_g8(Is), rd_conformes(Rc), rd_non_conforme(Rn),
    (   Variante == conforme -> atomic_list_concat([Av2, 'complet)', Ap2, "\n", Is, Rc], Config)
    ;   atomic_list_concat([Av2, 'complet)', Ap2, "\n", Is, Rc, Rn], Config) ),
    jug_ligne(j_aldo, exhaustivite_designation(fr, 'ALDO'), attestee, J1),
    jug_ligne(j_cyrille, exhaustivite_designation(fr, 'CYRILLE'), attestee, J2),
    (   Variante == conforme -> atomic_list_concat([J1], Jugements) ; atomic_list_concat([J1, J2], Jugements) ).

% construire(+Variante, -Dossier, -Code) : une construction par commande, dans un dossier temporaire neuf (mémorisée)
construire(Variante, Dossier, Code) :-
    (   dossier_(Variante, D0) -> Dossier = D0, cache_(Variante, Code)
    ;   tmp_file(g8_exhd, D1), make_directory_path(D1), Dossier = D1,
        directory_file_path(D1, 'cfg', Cfg), make_directory_path(Cfg),
        config_g8(Variante, C, J),
        directory_file_path(Cfg, 'ci.pl', FC), directory_file_path(Cfg, 'jugements_g8.pl', FJ),
        setup_call_cleanup(open(FC, write, S1, [encoding(utf8)]), write(S1, C), close(S1)),
        setup_call_cleanup(open(FJ, write, S2, [encoding(utf8)]), write(S2, J), close(S2)),
        directory_file_path(D1, 'sortie', Sortie), make_directory_path(Sortie),
        racine(R), construire_pl(P),
        process_create(path(swipl), [P, '--config', FC, '--sortie', Sortie],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
        process_wait(Pid, Statut), ( Statut = exit(Code) -> true ; Code = Statut ),
        ( Err == "" -> true ; format(user_error, "~s~n", [Err]) ),
        assertz(dossier_(Variante, D1)), assertz(cache_(Variante, Code))
    ),
    true.

sortie(Variante, S) :- construire(Variante, D, _), directory_file_path(D, 'sortie', S).
termes_k(Variante, Ts) :- sortie(Variante, S), directory_file_path(S, 'k.pl', F), lire_termes(F, k, Ts).
violations(Variante, Vs) :- sortie(Variante, S), directory_file_path(S, 'violations.pl', F), lire_termes(F, violations, Vs).
manifeste(Variante, M) :- sortie(Variante, S), directory_file_path(S, 'manifeste.pl', F), lire_termes(F, manifeste, M).
compte(Variante, Nom, N) :- manifeste(Variante, M), memberchk(comptes(Nom, N), M).
rel_de(Ts, Etiq, Rel) :- member(relation(Rel, exhaustivite_designation, [fr, Etiq, _], _, _, _), Ts), !.

:- begin_tests(k_exhaustivite_designation).

% --- K conforme : deux relations rd conformes ----------------------------------------------------------------------------------------------------
test(conforme_construction_code_0) :- construire(conforme, _, 0).
test(conforme_les_relations_rd_sont_emises_dans_k_pl) :-
    termes_k(conforme, Ts),
    rel_de(Ts, 'ALDO', R1), rel_de(Ts, 'BERO', R2), R1 \== R2,
    findall(R, member(relation(R, exhaustivite_designation, _, _, _, _), Ts), Rs), length(Rs, 2),
    % chacune a sa qualification (statut effectif) : attestee si jugée, proposee sinon
    memberchk(qualification(R1, attestee, normal, [_], []), Ts),
    memberchk(qualification(R2, proposee, normal, [], []), Ts).
test(conforme_le_jugement_porte_sur_la_relation_emise) :-
    termes_k(conforme, Ts), rel_de(Ts, 'ALDO', R1),
    findall(J, member(jugement(J, R1, attestee, personne(fixture_g8), _, _, _, _, _, _), Ts), [_]).
test(conforme_exhaustif_attestee_pour_la_relation_jugee) :-
    termes_k(conforme, Ts), rel_de(Ts, 'ALDO', R1),
    findall(Src, member(exhaustif_designe_k(fr, 'ALDO', Src), Ts), [relation(R1)]),
    findall(F, member(fondement_k(exhaustif(designe(fr, 'ALDO')), F), Ts), [attestee(_)]).
test(conforme_exhaustif_hypothese_pour_la_relation_proposee_en_mode_complet) :-
    termes_k(conforme, Ts), rel_de(Ts, 'BERO', R2),
    findall(Src, member(exhaustif_designe_k(fr, 'BERO', Src), Ts), [relation(R2)]),
    findall(F, member(fondement_k(exhaustif(designe(fr, 'BERO')), F), Ts), [hypothese(connaissance_non_attestee, _, conditions(fr, iconographie_fr))]).
test(conforme_les_comptes_sont_ceux_des_faits_compiles) :-
    termes_k(conforme, Ts), findall(x, member(exhaustif_designe_k(_, _, _), Ts), Xs), length(Xs, N),
    N =:= 2, compte(conforme, compiler_exhaustifs_designation, 2), compte(conforme, compiler_exhaustivites_designation_non_conformes, 0).
test(conforme_aucune_violation_primaire) :-
    violations(conforme, Vs), \+ member(violation(_, primaire, _, _), Vs).
test(conforme_le_chargeur_du_noyau_accepte_le_k) :-
    sortie(conforme, S), connaissances_k:charger(S),
    connaissances_k:exhaustif(designe(fr, 'ALDO')),
    connaissances_k:fondement(exhaustif(designe(fr, 'ALDO')), attestee(_)),
    connaissances_k:exhaustif(designe(fr, 'BERO')).

% --- K avec une relation non conforme (INV-X2) ----------------------------------------------------------------------------------------------------
test(non_conforme_code_1_et_violation_primaire_inv_x2_sur_la_relation) :-
    construire(non_conforme, _, 1), termes_k(non_conforme, Ts), rel_de(Ts, 'CYRILLE', Rc),
    violations(non_conforme, Vs),
    findall(V, ( member(V, Vs), V = violation('INV-X2', primaire, relation(Rc), liste_declaree_differente_designation(fr, 'CYRILLE', declares(_), compiles(_))) ), [_]),
    findall(V, member(violation('INV-X2', _, _, _), Vs), [_]).
test(non_conforme_la_relation_est_emise_mais_aucun_exhaustif_n_est_compile) :-
    termes_k(non_conforme, Ts), rel_de(Ts, 'CYRILLE', Rc),
    memberchk(qualification(Rc, attestee, normal, [_], []), Ts),
    \+ member(exhaustif_designe_k(fr, 'CYRILLE', _), Ts),
    \+ member(fondement_k(exhaustif(designe(fr, 'CYRILLE')), _), Ts).
test(non_conforme_les_relations_conformes_restent_compilees_et_les_comptes_disent_une_non_conforme) :-
    termes_k(non_conforme, Ts),
    findall(C, member(exhaustif_designe_k(fr, C, _), Ts), Cs0), sort(Cs0, ['ALDO', 'BERO']),
    compte(non_conforme, compiler_exhaustifs_designation, 2),
    compte(non_conforme, compiler_exhaustivites_designation_non_conformes, 1).
test(non_conforme_le_k_n_est_pas_chargeable_selon_6_3) :-
    sortie(non_conforme, S), \+ catch(connaissances_k:charger(S), _, fail).

:- end_tests(k_exhaustivite_designation).
