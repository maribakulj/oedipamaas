:- consult(e2e).
e2e_temp(N, Mode) :-
    cas(N, Fs, GF, Q0, _),
    t_harnais:graphe_de(en, GF, G),
    in_temporary_module(M, t_harnais:construire_k(M, N, Mode, Fs), corps_temp(N, G, Q0, M)).
corps_temp(N, G, Q0, M) :-
    ligne('N1', en, Q0, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees([f])),
    catch(coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R), E, (print_message(informational, x), format("EXCEPTION ~q~n", [E]), fail)),
    findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
    findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM),
    oedipamaas:retirer_verdicts,
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    forall(member(J, Js), affiche(N, temp, J, Vs, VsM)).
:- (e2e_temp(inc6_direct, complet) -> true ; writeln(echec)).
