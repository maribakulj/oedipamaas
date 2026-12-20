% Contre-revue C_E (état commité b27a35e6). Lancer depuis /home/user/wt-qa1/tests/plunit :
%   LC_ALL=C.UTF-8 swipl /home/user/brouillon/revue_ce/contre/ce2.pl
% Réutilise les aides de tests/plunit/test_ce_corrections.pl (faits/2, donnees/3, clos/4) sans lancer ses tests.
:- initialization(main, main).
:- consult('test_ce_corrections.pl').

doc(M, R, Vs, VsM) :-
    donnees(inc6_direct, G, Q0), Q0 = requete(_, F),
    ligne('N1', en, F, aucune, compilee, L), installer_index([L]),
    oedipamaas:remettre_couts, oedipamaas:installer_verdicts,
    setup_call_cleanup(
        ( retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees([f])) ),
        coder(en, G, exhaustif, [k(M), normaliser(non), budget(100000)], R),
        ( oedipamaas:retirer_verdicts, retractall(codage:familles_justifiees(_)) )),
    findall(H-V, oedipamaas:verdict_preuve(H, V), Vs),
    findall(H-V, oedipamaas:verdict_preuve_moins(H, V), VsM).

sortie(M, R, Vs, VsM, J) :-
    sortie_noyau:kctx_de(M, "normal", KC),
    sortie_noyau:codes_vers_json(en, reglage(100000, 30000, [], Vs, VsM), R, KC, sortie(Js, _, _, _)),
    Js = [J].

% CE-1 : un alias étranger sans fondement (INV-K1 violé, hors de la composante de la requête)
ce1 :-
    format("~n== CE-1 : erreur dans alias_refutes/2 (alias étranger sans fondement)~n"),
    faits(inc6_direct, Fs), M = m_ce1, reconstruire_k(M, ce1, complet, Fs),
    assertz(M:alias(e_1, e_2)),                                   % aucun fondement/2 pour ce fait
    satisfaction:oublier_tables,
    donnees(inc6_direct, G, Q),
    satisfaction:oublier_tables,
    catch(( satisfaction:satisfaire(M, G, Q, [langue_requete(en)], resultat(St, _, _)), format("noyau seul : ~w~n", [St]) ),
          E0, format("noyau seul : exception ~q~n", [E0])),
    catch(( doc(M, _, _, VsM), format("document avec la garde : codé, VsM = ~q~n", [VsM]) ),
          E, format("document avec la garde : EXCEPTION ~q~n", [E])).

% CE-2 : un K dont l'interface est importée d'un autre module (prédicats visibles par K:H, imported_from)
ce2 :-
    format("~n== CE-2 : K à interface importée~n"),
    faits(inc6_direct, Fs), reconstruire_k(m_ce2_base, ce2, complet, Fs),
    (   current_module(m_ce2_imp) -> true ; true ),
    forall(member(N/A, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1,
                        cle_de_nom/2, alias/2, distincts_documentes/3, designe/3, distincts/3, retenu/3, lexique_partiel/1]),
           m_ce2_imp:import(m_ce2_base:N/A)),
    ( predicate_property(m_ce2_imp:alias(_, _), imported_from(Mi)) -> format("alias/2 de K importé de ~w~n", [Mi]) ; true ),
    findall(X-Y, m_ce2_imp:alias(X, Y), As), format("K:alias/2 visible : ~q~n", [As]),
    alias_refutes:alias_refutes(m_ce2_base, Rb), length(Rb, NRb), format("alias réfutés du module de base : ~w~n", [NRb]),
    alias_refutes:alias_refutes(m_ce2_imp, Ri), format("alias réfutés de K importé : ~q~n", [Ri]),
    doc(m_ce2_imp, R, Vs, VsM), format("verdicts K : ~q ; verdicts K- : ~q~n", [Vs, VsM]),
    sortie(m_ce2_imp, R, Vs, VsM, J),
    format("K importé : statut ~w, exploitable ~w, raison ~s~n", [J.satisfaction.statut, J.exploitabilite.exploitable, J.exploitabilite.raison]),
    doc(m_ce2_base, R2, Vs2, VsM2), sortie(m_ce2_base, R2, Vs2, VsM2, J2),
    format("même K local : statut ~w, exploitable ~w, raison ~s~n", [J2.satisfaction.statut, J2.exploitabilite.exploitable, J2.exploitabilite.raison]).

% CE-3 : le repli « (liste non restreinte) » sur un code sans rapport avec les alias réfutés (forme 3)
ce3 :-
    format("~n== CE-3 : repli (liste non restreinte) en forme 3, code étranger aux alias réfutés~n"),
    clos(en, 'ABEL', [i_p], A), clos(en, 'CAIN', [i_p], B), clos(en, 'SETH', [i_s], C),
    etrangers(12, Es), append([A, B, C, Es], Fs), reconstruire_k(m_ce3, ce3, complet, Fs),
    donnees(inc6_direct, G, Q), satisfaction:oublier_tables,
    satisfaction:satisfaire(m_ce3, G, Q, [langue_requete(en)], resultat(St, Els, _)),
    format("statut : ~w ; preuves : ~w~n", [St, Els]) -> true ; true.
ce3b :-
    donnees(inc6_direct, G, Q), satisfaction:oublier_tables,
    satisfaction:satisfaire(m_ce3, G, Q, [langue_requete(en)], resultat(St, Els, _)),
    include([P]>>(P = preuve(_, _, _, _, _, [])), Els, Ps), length(Ps, NP),
    format("statut ~w, ~w preuves sans hypothèse~n", [St, NP]),
    alias_refutes:alias_refutes_pertinents(m_ce3, Ps, Rs, Restr), length(Rs, NR),
    format("pertinents : ~w, restreint : ~w~n", [NR, Restr]),
    alias_refutes:qualification_alias_refutes(m_ce3, Ps, [], Qa), Qa = incomplet(Ex, N, T),
    string_length(T, Lg), aggregate_all(count, sub_string(T, _, _, _, " réfuté par "), NT),
    ( sub_string(T, _, _, 0, "(liste non restreinte)") -> Fin = oui ; Fin = non ),
    format("qualification sans verdict K- : incomplet(~w,~w), ~w relations listées, ~w caractères, finit par « (liste non restreinte) » : ~w~n",
           [Ex, N, NT, Lg, Fin]),
    doc(m_ce3, R, Vs, VsM), sortie(m_ce3, R, Vs, VsM, J),
    format("chemin complet (aucune panne) : VsM ~q ; exploitable ~w ; raison ~s~n", [VsM, J.exploitabilite.exploitable, J.exploitabilite.raison]).

% CE-4 : deux K successifs de même nom ; K⁻ suit K (pas de mémo périmé)
ce4 :-
    format("~n== CE-4 : deux K de même nom~n"),
    faits(inc6_direct, Fs1), reconstruire_k(m_ce4, ce4a, complet, Fs1),
    alias_refutes:k_sans_alias_refutes(m_ce4, Km), findall(X-Y, Km:alias(X, Y), A1), findall(X-Y, m_ce4:alias(X, Y), K1),
    format("K1 : alias K ~q, alias K- ~q~n", [K1, A1]),
    % K2 : même nom, alias réfuté différent (i_r, i_q) et un alias proposé non réfuté (i_p, i_z)
    clos(en, 'ABEL', [i_a, i_r], A), clos(en, 'CAIN', [i_a, i_q], B), clos(en, 'SETH', [i_a], C),
    append([A, B, C, [prop(alias(i_r, i_q)), att(distincts(i_r, i_q, src)), prop(alias(i_p, i_z))]], Fs2),
    reconstruire_k(m_ce4, ce4b, complet, Fs2),
    alias_refutes:alias_refutes(m_ce4, Rs2), findall(Al, member(refute(Al, _, _, _), Rs2), Al2),
    alias_refutes:k_sans_alias_refutes(m_ce4, Km2), findall(X-Y, Km2:alias(X, Y), A2), findall(X-Y, m_ce4:alias(X, Y), K2),
    findall(D, Km2:designe(_, _, D), Ds2), findall(D, m_ce4:designe(_, _, D), DsK2),
    m_ce4:version(V2), Km2:version(Vm2),
    ( msort(Ds2, S), msort(DsK2, S) -> EgD = oui ; EgD = non ), ( V2 == Vm2 -> EgV = oui ; EgV = non ),
    format("K2 : réfutés ~q ; alias K ~q ; alias K- ~q ; designe égal ~w ; version égale ~w~n", [Al2, K2, A2, EgD, EgV]),
    % comparaison des prédicats définis (interface)
    findall(N/Ar, ( member(N/Ar, [sens/4, concept/1, sous/2, inclus/2, exhaustif/1, fondement/2, perimetre/1, version/1, cle_de_nom/2,
                                  alias/2, designe/3, distincts/3, retenu/3, lexique_partiel/1, mode/1]),
                    functor(H, N, Ar), ( predicate_property(m_ce4:H, defined) -> DK = o ; DK = n ),
                    ( predicate_property(Km2:H, defined) -> DM = o ; DM = n ), DK \== DM ), Diff),
    format("prédicats d'interface définis différemment K / K- : ~q~n", [Diff]),
    % K3 : même nom, sans aucun alias réfuté : K- n'est plus construit ; l'ancien K- ne sert plus (mémo ?)
    clos(en, 'ABEL', [i_a], A3), append([A3, [prop(alias(i_a, i_b))]], Fs3), reconstruire_k(m_ce4, ce4c, complet, Fs3),
    ( alias_refutes:k_sans_alias_refutes(m_ce4, _) -> format("K3 : K- construit (inattendu)~n") ; format("K3 : aucun K- (attendu)~n") ),
    findall(X-Y, Km2:alias(X, Y), A3m), format("K3 : l'ancien module K- répond encore alias ~q (il délègue à K courant)~n", [A3m]).

main :-
    set_prolog_flag(verbose, normal),
    catch(ce1, E1, format("ce1 : ~q~n", [E1])),
    catch(ce2, E2, format("ce2 : ~q~n", [E2])),
    catch((ce3, ce3b), E3, format("ce3 : ~q~n", [E3])),
    catch(ce4, E4, format("ce4 : ~q~n", [E4])).
