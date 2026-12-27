/*  P3 v0.3 : l'inclusion des requêtes à compléments et à rôles. Attendus écrits d'après la spécification seule :
    SPEC_P3_v02.md § 3.5 et § 5.5 ; SPEC_P3_v03.md § 3.5, § 5.4 (T3), § 5.5 (proposition I), § 6.1 (CM-R11),
    § 14 (D-R1 (b) : les rôles nouveaux). Un verdict indetermine n'est ni oui ni non (NOYAU § 8).

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3v3_inclusion.pl  */
:- use_module(p3v3_commun).
:- use_module(library(plunit)).
:- use_module(library(lists)).

% q1 de R11 : donner à y, destinataire y, y un roi
base([evenement(v(e), donner), complement(v(e), 'à', v(y)), type(v(y), roi)]).
q(Extra, requete(q, et(As))) :- base(B), append(B, Extra, As).
q1(Q) :- q([role(v(e), destinataire, v(y))], Q).
q2(Q) :- q([], Q).
q3(Q) :- q([role(v(e), lieu, v(y))], Q).

verdict(A, B, V) :- inclus(A, B, R), ( R = non(_) -> V = non ; R = indetermine(_) -> V = indetermine ; V = R ).

:- begin_tests(p3v3_inclusion).

% CM-R11 : un comparateur qui confond le complément et le rôle
test(r11_reflexive, [true(V == oui)]) :- q1(Q), verdict(Q, Q, V).
test(r11_q1_dans_q2, [true(V == oui)]) :- q1(A), q2(B), verdict(A, B, V).
test(r11_q2_pas_dans_q1, [true(V == non)]) :- q2(A), q1(B), verdict(A, B, V).
test(r11_q1_pas_dans_q3, [true(V == non)]) :- q1(A), q3(B), verdict(A, B, V).
test(r11_q3_pas_dans_q1, [true(V == non)]) :- q3(A), q1(B), verdict(A, B, V).

% le rôle seul et le complément seul ne s'impliquent pas, dans aucun sens (la règle du coordinateur)
test(role_n_implique_pas_complement, [true(V == non)]) :-
    verdict(requete(a, et([evenement(v(e), donner), role(v(e), destinataire, v(y))])),
            requete(b, et([evenement(v(e), donner), complement(v(e), 'à', v(y))])), V).
test(complement_n_implique_pas_role, [forall(member(R, [destinataire, lieu, instrument, destination])),
                                      true(V == non)]) :-
    verdict(requete(a, et([evenement(v(e), donner), complement(v(e), 'à', v(y))])),
            requete(b, et([evenement(v(e), donner), role(v(e), R, v(y))])), V).

% v0.2 § 5.5 : q1 ⊆ q3 (autre préposition) non ; type plus général oui, l'inverse non
q_c(L, T, requete(q, et([evenement(v(e), parler), complement(v(e), L, v(y)), type(v(y), T)]))).
test(autre_preposition, [true(V == non)]) :- q_c('à', homme, A), q_c(de, homme, B), verdict(A, B, V).
test(type_plus_general, [true(V == oui)]) :- q_c('à', saint, A), q_c('à', homme, B), verdict(A, B, V).
test(type_plus_precis, [true(V == non)]) :- q_c('à', homme, A), q_c('à', saint, B), verdict(A, B, V).
test(union_avec_complement, [true(V == oui)]) :-
    q_c('à', homme, A), A = requete(_, F),
    q_c(vers, homme, requete(_, G)), verdict(A, requete(u, ou([F, G])), V).

% réflexivité et inclusion vers la forme sans rôle, pour chacun des onze rôles (le graphe canonique porte le rôle)
role_v(R) :- member(R, [agent, patient, theme, instrument, destinataire, lieu,
                        destination, source, accompagnement, beneficiaire, sujet]).
test(reflexive_par_role, [forall(role_v(R)), true(V == oui)]) :- q([role(v(e), R, v(y))], Q), verdict(Q, Q, V).
test(role_dans_complement_par_role, [forall(role_v(R)), true(V-W == oui-non)]) :-
    q([role(v(e), R, v(y))], A), q2(B), verdict(A, B, V), verdict(B, A, W).
% aucun rôle n'en implique un autre
test(roles_non_interchangeables, [forall((role_v(R1), role_v(R2), R1 \== R2,
                                          memberchk(R1-R2, [destination-lieu, lieu-destination,
                                                            source-lieu, destinataire-beneficiaire,
                                                            beneficiaire-destinataire, accompagnement-instrument,
                                                            instrument-accompagnement, sujet-theme,
                                                            destination-destinataire]))),
                                  true(V == non)]) :-
    q([role(v(e), R1, v(y))], A), q([role(v(e), R2, v(y))], B), verdict(A, B, V).

:- end_tests(p3v3_inclusion).
