/*  Tests unitaires du module lectures.pl (faits contextualisés ; spécification de l'étape 1, §§ 2 et 11). Aucune donnée requise.
    Les atomes sont abstraits : le module ne connaît ni langue ni requête. Les contre-modèles CM3, CM3 bis et CM4 sont ceux de la
    revue formelle de l'étape 1.  */
% yall est chargée AVANT le module : ses lambdas seraient alors expansées à la compilation (régression)
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/lectures').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

s1(site(1, 1, 1)).  s2(site(1, 1, 2)).  s3(site(1, 1, 3)).
j(justif(p2, essai, entree)).

% s2 n'est ouvert que sous s1 = a
dependants(Fs) :-
    s1(S1), s2(S2),
    Fs = [ fait_en([], k), choix(S1, coordination, [a, b]), fait_en([S1=a], choix(S2, coordination, [c, d])),
           fait_en([S1=a], fa), fait_en([S1=b], fb), fait_en([S1=a, S2=c], fc), fait_en([S1=a, S2=d], fd) ].

:- begin_tests(lectures_formes).

test(admissibles_dependants, Ls == [[S1=a, S2=c], [S1=a, S2=d], [S1=b]]) :-
    s1(S1), s2(S2), dependants(Fs), lectures_admissibles(Fs, Ls).
test(faits_d_une_lecture, L == [fa, fc, k]) :-
    s1(S1), s2(S2), dependants(Fs), faits_de_la_lecture(Fs, [S1=a, S2=c], L).
test(affectation_incomplete_refusee, error(domain_error(lecture_grammaticale, _))) :-
    s1(S1), dependants(Fs), faits_de_la_lecture(Fs, [S1=a], _).
test(valeur_etrangere_refusee, error(domain_error(lecture_grammaticale, _))) :-
    s1(S1), s2(S2), dependants(Fs), faits_de_la_lecture(Fs, [S1=b, S2=c], _).
test(site_vide_refuse, error(domain_error(domaine_non_vide, []))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [])], _).
test(domaine_double_refuse, error(domain_error(domaine_sans_doublon, _))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a, a])], _).
test(site_declare_deux_fois, error(domain_error(site_declare_une_fois, _))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), choix(S, coordination, [b])], _).
test(deux_dimensions_valeurs_disjointes, Ls == [[S=a, S=c]]) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), choix(S, antecedent, [c])], Ls).
test(deux_dimensions_valeurs_communes, error(domain_error(valeurs_disjointes_entre_dimensions, _))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a, b]), choix(S, antecedent, [a])], _).
test(contexte_non_trie, error(domain_error(contexte_trie, _))) :-
    s1(S1), s2(S2), lectures_admissibles([choix(S1, coordination, [a]), choix(S2, coordination, [c]), fait_en([S2=c, S1=a], f)], _).
test(contexte_sur_choix_inconnu, error(existence_error(choix, _))) :-
    s1(S), lectures_admissibles([fait_en([S=a], f)], _).
test(contexte_insatisfiable, error(domain_error(contexte_satisfiable, _))) :-
    s1(S1), s2(S2), dependants(Fs), lectures_admissibles([fait_en([S1=b, S2=c], f)|Fs], _).
test(ouverture_hors_arbre, error(domain_error(contexte_d_ouverture_en_arbre, _))) :-
    s1(S1), s2(S2), s3(S3),
    lectures_admissibles([choix(S1, coordination, [a]), choix(S2, coordination, [c]),
                          fait_en([S1=a, S2=c], choix(S3, coordination, [e]))], _).
test(dimension_inconnue, error(type_error(oneof(_), autre))) :-
    s1(S), lectures_admissibles([choix(S, autre, [a])], _).
test(terme_inconnu, error(domain_error(fait_des_lectures, truc(_)))) :- lectures_admissibles([truc(1)], _).
test(justification_mal_formee, error(type_error(justification, _))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), exclu([S=a], parce_que)], _).

:- end_tests(lectures_formes).

:- begin_tests(lectures_admissibilite).

% CM3 : exclusions conjointes ; une seule valeur reste à chaque site, et pourtant aucune lecture admissible
cm3([ fait_en([], k), choix(S1, coordination, [a, a2]), choix(S2, coordination, [c, c2]), fait_en([S1=a], fa), fait_en([S2=c], fc),
      exclu([S1=a2], J), exclu([S2=c2], J), exclu([S1=a, S2=c], J) ]) :- s1(S1), s2(S2), j(J).
test(cm3_aucune, Ls == []) :- cm3(Fs), lectures_admissibles(Fs, Ls).
test(cm3_pas_de_temoin, fail) :- cm3(Fs), temoin_admissible(Fs, _).
test(cm3_analyse, [R, T] == [[aucune_lecture_admissible(S1), aucune_lecture_admissible(S2), lectures_en_desaccord(S1),
                              lectures_en_desaccord(S2)], aucun]) :-
    s1(S1), s2(S2), cm3(Fs), analyser_lectures(Fs, analyse(T, _, _, R)).

% CM4 : un site vidé. La contrainte est inopérante et dite ; les branches sont celles de la grammaire, jamais vides
test(site_vide_grammaire, A == analyse(aucun, noeud([k], [ouvert(S, coordination, [a-noeud([fa], []), b-noeud([fb], [])])]),
                                        [fa, fb, k], [aucune_lecture_admissible(S), lectures_en_desaccord(S)])) :-
    s1(S), j(J),
    analyser_lectures([fait_en([], k), choix(S, coordination, [a, b]), fait_en([S=a], fa), fait_en([S=b], fb),
                       exclu([S=a], J), exclu([S=b], J)], A).

test(exclusion_non_attestee_n_ecarte_rien, Ls == [[S=a], [S=b]]) :-
    s1(S), j(J), lectures_admissibles([choix(S, coordination, [a, b]), exclusion_non_attestee([S=a], J)], Ls).
test(exclusion_retire_la_valeur, A == analyse(temoin([S=b]), noeud([], [ouvert(S, coordination, [b-noeud([fb], [])])]), [fb], [])) :-
    s1(S), j(J),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], fa), fait_en([S=b], fb), exclu([S=a], J)], A).

% une contradiction entre les deux derniers de 40 sites : les composantes se résolvent à part (pas de parcours du produit)
test(composantes_independantes, [true(T < 2.0), nondet]) :-
    numlist(1, 40, Ns),
    findall(choix(site(1, 1, I), coordination, [a, b]), member(I, Ns), Cs),
    findall(exclu([site(1, 1, 39)=X, site(1, 1, 40)=Y], justif(p2, essai, e)), ( member(X, [a, b]), member(Y, [a, b]) ), Es),
    append(Cs, Es, Fs),
    statistics(cputime, T0), \+ temoin_admissible(Fs, _), statistics(cputime, T1), T is T1 - T0.

:- end_tests(lectures_admissibilite).

:- begin_tests(lectures_necessaire).

% A1 (B1) : contextes imbriqués
test(arbre_imbrique,
     A == noeud([k], [ouvert(S1, coordination,
                             [a-noeud([fa], [ouvert(S2, coordination, [c-noeud([fc], []), d-noeud([fd], [])])]),
                              b-noeud([fb], [])])])) :-
    s1(S1), s2(S2), dependants(Fs), analyser_lectures(Fs, analyse(_, A, _, _)).

% un fait dont le contexte joint deux sites indépendants n'est à aucun nœud : hors de l'arbre, gardé parmi les restants
test(fait_sans_noeud, [A-R == noeud([], [ouvert(S1, coordination, [a-noeud([], [])]),
                                          ouvert(S2, coordination, [c-noeud([], [])])])-[f]]) :-
    s1(S1), s2(S2),
    analyser_lectures([choix(S1, coordination, [a]), choix(S2, coordination, [c]), fait_en([S1=a, S2=c], f)],
                      analyse(_, A, R, _)).

test(site_ferme_hors_des_restants, R == [fb, k]) :-
    s1(S1), j(J), dependants(Fs), analyser_lectures([exclu([S1=a], J)|Fs], analyse(_, _, R, _)).

:- end_tests(lectures_necessaire).

:- begin_tests(lectures_identite).

% A3 : options identiques : aucun désaccord
test(options_identiques, R == []) :-
    s1(S), analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], f), fait_en([S=b], f)], analyse(_, _, _, R)).
test(options_differentes, R == [lectures_en_desaccord(S)]) :-
    s1(S), analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], f), fait_en([S=b], g)], analyse(_, _, _, R)).
% CM3 bis : options de même contenu, mais un site ouvert sous l'une seulement
test(cm3_bis, R == [lectures_en_desaccord(S1)]) :-
    s1(S1), s2(S2),
    analyser_lectures([choix(S1, coordination, [a, b]), fait_en([S1=a], choix(S2, coordination, [c, d])), fait_en([S1=a], fa),
                       fait_en([S1=b], fa), fait_en([S1=a, S2=c], fc), fait_en([S1=a, S2=d], fc)], analyse(_, _, _, R)).
% ordre, doublons et « et » / « ou » emboîtés : sans effet
test(forme_canonique, R == []) :-
    s1(S),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], et([g, et([f, f])])), fait_en([S=b], f),
                       fait_en([S=b], ou([g, g]))], analyse(_, _, _, R)).
% les variables locales au site se renomment ; les variables partagées non
test(variables_locales_renommees, R == []) :-
    s1(S), variable_locale(S, 1, X), variable_locale(S, 2, Y),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], p(v(e_1_1), X)), fait_en([S=a], q(X)),
                       fait_en([S=b], p(v(e_1_1), Y)), fait_en([S=b], q(Y))], analyse(_, _, _, R)).
test(variables_partagees_non_renommees, R == [lectures_en_desaccord(S)]) :-
    s1(S),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], r(v(e_1_1), v(e_1_2))),
                       fait_en([S=b], r(v(e_1_2), v(e_1_1)))], analyse(_, _, _, R)).
% la variable locale d'un autre site n'est pas propre à la branche : elle ne se renomme pas
test(variable_locale_d_un_autre_site, R == [lectures_en_desaccord(S)]) :-
    s1(S), s2(S2), variable_locale(S2, 1, X), variable_locale(S2, 2, Y),
    analyser_lectures([choix(S, coordination, [a, b]), choix(S2, coordination, [c]), fait_en([S=a], q(X)), fait_en([S=b], q(Y))],
                      analyse(_, _, _, R)).

% déterminisme : l'analyse ne dépend pas de l'ordre des faits (A6)
test(ordre_des_faits, [forall(between(1, 30, G)), A == B]) :-
    dependants(Fs), analyser_lectures(Fs, A),
    set_random(seed(G)), random_permutation(Fs, Ps), analyser_lectures(Ps, B).

:- end_tests(lectures_identite).

:- begin_tests(lectures_borne).

test(borne, B == 4096) :- borne_des_lectures(B).
test(produit, P == 12) :-
    produit_des_arites([et([ou([a, b]), c, ou([d, et([ou([e, f, g]), h])])]), x], P).
test(produit_de_rien, P == 1) :- produit_des_arites([], P).
test(formule_libre_refusee, error(instantiation_error)) :- produit_des_arites([_], _).

:- end_tests(lectures_borne).

:- begin_tests(lectures_paragraphe_13).

% une préférence n'écarte rien et n'entre ni dans le témoin, ni dans l'arbre, ni dans les raisons
test(preference_hors_du_calcul) :-
    s1(S), j(J),
    Fs = [choix(S, coordination, [a, b]), fait_en([S=a], fa), fait_en([S=b], fb)],
    analyser_lectures(Fs, A), analyser_lectures([prefere([S=b], J)|Fs], B), A == B,
    lectures_admissibles([prefere([S=b], J)|Fs], Ls), Ls == [[S=a], [S=b]].
test(preference_mal_formee, error(type_error(justification, _))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), prefere([S=a], parce_que)], _).

% un fait dont le contexte joint deux sites indépendants n'est sur aucun chemin : désaccord sur les deux
test(contexte_joignant_deux_sites, R == [lectures_en_desaccord(S1), lectures_en_desaccord(S2)]) :-
    s1(S1), s2(S2),
    analyser_lectures([choix(S1, coordination, [a, b]), choix(S2, coordination, [c, d]), fait_en([S1=a, S2=c], f)],
                      analyse(_, _, _, R)).
% sauf si chacun n'a qu'une option restante
test(contexte_joint_a_option_unique, R == []) :-
    s1(S1), s2(S2),
    analyser_lectures([choix(S1, coordination, [a]), choix(S2, coordination, [c]), fait_en([S1=a, S2=c], f)],
                      analyse(_, _, _, R)).

% un site imbriqué vidé, R_adm non vide : son contexte est écarté, sans aucune_lecture_admissible
test(site_imbrique_vide, A == analyse(temoin([S1=b]), noeud([], [ouvert(S1, coordination, [b-noeud([fb], [])])]), [fb], [])) :-
    s1(S1), s2(S2), j(J),
    analyser_lectures([choix(S1, coordination, [a, b]), fait_en([S1=a], choix(S2, coordination, [c])),
                       fait_en([S1=a], fa), fait_en([S1=b], fb), exclu([S1=a, S2=c], J)], A).

:- end_tests(lectures_paragraphe_13).
