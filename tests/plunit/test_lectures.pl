/*  Tests unitaires du module lectures.pl (faits contextualisés ; spécification de l'étape 1, §§ 2, 11, 13 et 14). Aucune donnée requise.
    Les atomes sont abstraits : le module ne connaît ni langue ni requête. Les contre-modèles CM3, CM3 bis et CM4 sont ceux de la
    revue formelle de l'étape 1.  */
% yall est chargée AVANT le module : ses lambdas seraient alors expansées à la compilation (régression)
:- use_module(library(yall)).
:- use_module('../../oedipamaas/socle/lectures').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(time)).
:- encoding(utf8).

s1(site(1, 1, 1)).  s2(site(1, 1, 2)).  s3(site(1, 1, 3)).
j(justif(identite_dite, essai, entree)).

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
    findall(exclu([site(1, 1, 39)=X, site(1, 1, 40)=Y], justif(identite_dite, essai, e)), ( member(X, [a, b]), member(Y, [a, b]) ), Es),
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

% --- § 14 (adjudications v0.5) ------------------------------------------------------------------------------------------------

% CE1 à CE3 : les contre-exemples de la revue ciblée
locale(K, V) :- s1(S), variable_locale(S, K, V).

:- begin_tests(lectures_localite).

% CE1 : les variables locales d'un site, réemployées d'une option à l'autre : identiques après renommage, et pourtant jamais un accord
test(ce1_variables_croisees, R == [lectures_en_desaccord(S)]) :-
    s1(S), locale(1, L1), locale(2, L2),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], lion(L1)), fait_en([S=a], tigre(L2)),
                       fait_en([S=b], lion(L2)), fait_en([S=b], tigre(L1))], analyse(_, _, _, R)).
% CE2 : une variable nommée d'après le site, mais présente dans le noyau : le nom ne suffit pas
test(ce2_variable_du_noyau, R == [lectures_en_desaccord(S)]) :-
    s1(S), locale(1, L1), locale(2, L2),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([], avec(v(e_1_1), L1)), fait_en([S=a], lion(L1)),
                       fait_en([S=b], lion(L2))], analyse(_, _, _, R)).
% la même variable « locale » dans les deux options, à faits identiques : elle n'est pas locale, le contrôle échoue
test(variable_commune_aux_options, R == [lectures_en_desaccord(S)]) :-
    s1(S), locale(1, L1),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], lion(L1)), fait_en([S=b], lion(L1))], analyse(_, _, _, R)).
% l'occurrence dans une option écartée n'est d'aucune lecture admissible : elle ne compte pas
test(occurrence_d_une_option_ecartee, R == []) :-
    s1(S), j(J), locale(1, L1), locale(2, L2),
    analyser_lectures([choix(S, coordination, [a, b, c]), fait_en([S=a], lion(L1)), fait_en([S=b], lion(L2)),
                       fait_en([S=c], lion(L1)), exclu([S=c], J)], analyse(_, _, _, R)).
% un fait à contexte joint est sous l'option du site : la variable reste locale (seul le contexte joint met en désaccord)
test(variable_sous_un_contexte_joint, R == [lectures_en_desaccord(S), lectures_en_desaccord(S2)]) :-
    s1(S), s2(S2), locale(1, L1),
    analyser_lectures([choix(S, coordination, [a, b]), choix(S2, coordination, [c, d]), fait_en([S=a], lion(L1)),
                       fait_en([S=a, S2=c], grand(L1))], analyse(_, _, _, R)).
% les variables locales des sites imbriqués sont renommées dans la comparaison du parent comme dans la leur
test(variable_du_site_imbrique, [R0, R1, R2] == [[], [lectures_en_desaccord(S1)], []]) :-
    s1(S1), s2(S2), S3 = site(1, 1, 4), variable_locale(S2, 1, X), variable_locale(S2, 2, Y), variable_locale(S3, 1, Z),
    analyser_lectures([choix(S1, coordination, [a, b]), fait_en([S1=a], choix(S2, coordination, [c])),
                       fait_en([S1=b], choix(S3, coordination, [e])),
                       fait_en([S1=a, S2=c], lion(X)), fait_en([S1=b, S3=e], lion(Z))], analyse(_, _, _, R0)),
    % S2 : X et Y sont locales, ses branches sont identiques ; S1 : la branche a porte une variable locale, la branche b un mot
    analyser_lectures([choix(S1, coordination, [a, b]), fait_en([S1=a], choix(S2, coordination, [c, d])),
                       fait_en([S1=a, S2=c], lion(X)), fait_en([S1=a, S2=d], lion(Y)),
                       fait_en([S1=b], lion(v(e_1_9)))], analyse(_, _, _, R1)),
    analyser_lectures([choix(S1, coordination, [a]), fait_en([S1=a], choix(S2, coordination, [c, d])),
                       fait_en([S1=a, S2=c], lion(X)), fait_en([S1=a, S2=d], lion(Y))], analyse(_, _, _, R2)).
% la variable d'un site imbriqué partagée entre ses options : désaccord sur ce site
test(variable_partagee_par_les_options_imbriquees, R == [lectures_en_desaccord(S2)]) :-
    s1(S1), s2(S2), variable_locale(S2, 1, X),
    analyser_lectures([choix(S1, coordination, [a]), fait_en([S1=a], choix(S2, coordination, [c, d])),
                       fait_en([S1=a, S2=c], lion(X)), fait_en([S1=a, S2=d], lion(X))], analyse(_, _, _, R)).

:- end_tests(lectures_localite).

:- begin_tests(lectures_branche_vide).

% une branche vide vaut « vrai » et absorbe son « ou » : seul le site imbriqué est nommé
test(absorption_imbriquee, R == [lectures_en_desaccord(S2)]) :-
    s1(S1), s2(S2),
    analyser_lectures([choix(S1, coordination, [a, b]), fait_en([S1=b], choix(S2, coordination, [c, d])),
                       fait_en([S1=a], chat), fait_en([S1=b], chat), fait_en([S1=b, S2=d], vache)], analyse(_, _, _, R)).
% de même pour le « ou » d'un fait, et un « et » vide dans un fait
test(absorption_dans_un_fait, R == []) :-
    s1(S),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], ou([et([]), p])), fait_en([S=b], et([et([])]))],
                      analyse(_, _, _, R)).

:- end_tests(lectures_branche_vide).

:- begin_tests(lectures_principes).

test(noms_admis, forall(member(P, [categorie, accord, cadre, arbre, autre_langue, identite_dite, convention]))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a, b]), exclu([S=a], justif(P, essai, e)),
                                 prefere([S=b], justif(P, essai, e))], [[S=b]]).
test(exclusion_de_nom_inconnu, [forall(member(P, [p2, semblables, diathese, selection])),
                                error(domain_error(principe_des_lectures, P))]) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), exclu([S=a], justif(P, essai, e))], _).
test(preference_de_nom_inconnu, error(domain_error(principe_des_lectures, gout))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), prefere([S=a], justif(gout, essai, e))], _).
test(indice_de_nom_inconnu, error(domain_error(principe_des_lectures, p2))) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), exclusion_non_attestee([S=a], justif(p2, essai, e))], _).
% l'indice P2 (§§ 11 A4 et 12), jamais appliqué
test(indice_semblables, Ls == [[S=a]]) :-
    s1(S), lectures_admissibles([choix(S, coordination, [a]), exclusion_non_attestee([S=a], justif(semblables, essai, e))], Ls).

:- end_tests(lectures_principes).

:- begin_tests(lectures_exclusion_vide).

% exclu([], J) : aucune exception ; la raison racine, et le calcul sur les lectures grammaticales
test(sans_site, A == analyse(aucun, noeud([k], []), [k], [aucune_lecture_admissible(racine)])) :-
    j(J), analyser_lectures([fait_en([], k), exclu([], J)], A).
test(avec_un_site, A == analyse(aucun, noeud([], [ouvert(S, coordination, [a-noeud([fa], []), b-noeud([fb], [])])]), [fa, fb],
                                [aucune_lecture_admissible(racine), lectures_en_desaccord(S)])) :-
    s1(S), j(J),
    analyser_lectures([choix(S, coordination, [a, b]), fait_en([S=a], fa), fait_en([S=b], fb), exclu([], J)], A).
test(pas_de_temoin, fail) :- j(J), temoin_admissible([exclu([], J)], _).

:- end_tests(lectures_exclusion_vide).

:- begin_tests(lectures_contexte_joint).

% un fait joint qu'aucune lecture admissible ne porte est ignoré : ni restant, ni désaccord
test(non_porte, A == analyse(temoin([S1=a, S2=c]),
                             noeud([], [ouvert(S1, coordination, [a-noeud([fa], []), b-noeud([fa], [])]),
                                        ouvert(S2, coordination, [c-noeud([], [])])]),
                             [fa], [])) :-
    s1(S1), s2(S2), j(J),
    analyser_lectures([choix(S1, coordination, [a, b]), choix(S2, coordination, [c, d]), fait_en([S1=a], fa), fait_en([S1=b], fa),
                       fait_en([S1=b, S2=d], g), exclu([S2=d], J)], A).

:- end_tests(lectures_contexte_joint).

% --- Le coût des sites imbriqués (CE3) ----------------------------------------------------------------------------------------

% s1 {a, b} ; N sites {c, d} ouverts sous s1=a ; le dernier est vidé sous s1=a : R_adm = {s1=b}
ce3(N, Liens, Faits) :-
    S1 = site(1, 1, 2), j(J),
    findall(F, ( between(1, N, I), R is 2 * I + 2, S = site(1, 1, R),
                 ( F = fait_en([S1=a], choix(S, coordination, [c, d]))
                 ; atom_concat(y, I, Y), sort([S1=a, S=c], C1), F = fait_en(C1, lion(v(Y)))
                 ; atom_concat(y, I, Y), sort([S1=a, S=d], C2), F = fait_en(C2, tigre(v(Y))) ) ), Fs),
    Rd is 2 * N + 2, Sd = site(1, 1, Rd),
    sort([S1=a, Sd=c], X1), sort([S1=a, Sd=d], X2),
    ce3_liens(Liens, N, S1, J, Es),
    append([[choix(S1, coordination, [a, b]), fait_en([], k), fait_en([S1=b], saint), exclu(X1, J), exclu(X2, J)], Es, Fs], Faits).

% des exclusions qui croisent des sites frères (un seul grand groupe lié)
ce3_liens(sans, _, _, _, []).
ce3_liens(en_chaine, N, S1, J, Es) :-
    N1 is N - 1,
    findall(exclu(C, J), ( between(1, N1, I), R is 2 * I + 2, R2 is R + 2,
                           sort([S1=a, site(1, 1, R)=c, site(1, 1, R2)=c], C) ), Es).

:- begin_tests(lectures_cout).

test(ce3, [forall(member(N-Liens, [18-sans, 120-sans, 18-en_chaine, 120-en_chaine])), true(R-T == []-[site(1, 1, 2)=b])]) :-
    ce3(N, Liens, Fs),
    call_with_time_limit(20, analyser_lectures(Fs, analyse(temoin(T), _, _, R))).
% le site vidé deux niveaux plus bas
test(vidage_a_deux_niveaux, T == [S1=b]) :-
    S1 = site(1, 1, 2), j(J), S3 = site(1, 1, 90),
    findall(F, ( between(1, 30, I), R is 2 * I + 2, S = site(1, 1, R), F = fait_en([S1=a], choix(S, coordination, [c, d])) ), Fs),
    sort([S1=a, site(1, 1, 62)=c], Ouverture),
    sort([S3=e|Ouverture], X1), sort([S3=f|Ouverture], X2), sort([S1=a, site(1, 1, 62)=d], X3),
    append([[choix(S1, coordination, [a, b]), fait_en(Ouverture, choix(S3, coordination, [e, f])), exclu(X1, J), exclu(X2, J),
             exclu(X3, J)], Fs], Tout),
    call_with_time_limit(20, temoin_admissible(Tout, T)).

% le site vidé est sous le dernier de 40 frères liés deux à deux : sans la propagation des sites vidés, la recherche parcourrait
% les affectations des 39 autres avant de le constater
test(vidage_profond_dans_un_groupe_lie, T-R == [site(1, 1, 2)=b]-[]) :-
    S1 = site(1, 1, 2), j(J), N = 40, S3 = site(1, 1, 900), Rn is 2 * N + 2, Sn = site(1, 1, Rn),
    findall(F, ( between(1, N, I), R is 2 * I + 2, S = site(1, 1, R), F = fait_en([S1=a], choix(S, coordination, [c, d])) ), Fs),
    ce3_liens(en_chaine, N, S1, J, Es),
    sort([S1=a, Sn=c], Ouverture), sort([S3=e|Ouverture], X1), sort([S3=f|Ouverture], X2), sort([S1=a, Sn=d], X3),
    append([[choix(S1, coordination, [a, b]), fait_en(Ouverture, choix(S3, coordination, [e, f])), exclu(X1, J), exclu(X2, J),
             exclu(X3, J)], Es, Fs], Tout),
    call_with_time_limit(20, analyser_lectures(Tout, analyse(temoin(T), _, _, R))).

:- end_tests(lectures_cout).

% --- Le solveur contre l'énumération ------------------------------------------------------------------------------------------

% des formes tirées à graine fixe : jusqu'à six sites imbriqués, des exclusions sur des sites quelconques. L'oracle est
% l'énumération des lectures (lectures_admissibles/2 et faits_de_la_lecture/3), qui n'emploie pas le solveur
forme_tiree(Graine, Faits) :-
    set_random(seed(Graine)),
    random_between(2, 6, N),
    tirer_sites(1, N, [], Sites),
    findall(F, ( member(s(S, Vs, C), Sites), ( C == [] -> F = choix(S, coordination, Vs) ; F = fait_en(C, choix(S, coordination, Vs)) ) ),
            Choix),
    random_between(1, 8, NE),
    length(Es, NE), maplist(tirer_exclusion(Sites), Es),
    findall(fait_en(C, f(S, V)), ( member(s(S, Vs, C0), Sites), member(V, Vs), sort([S=V|C0], C) ), Fs),
    append([Choix, Es, Fs], Faits).

tirer_sites(I, N, Sites, Sites) :- I > N, !.
tirer_sites(I, N, Sites0, Sites) :-
    random_member(Vs, [[a], [a, b], [a, b, c]]),
    (   Sites0 \== [], maybe(0.6)
    ->  random_member(s(P, Pvs, Pc), Sites0), random_member(V, Pvs), sort([P=V|Pc], C)
    ;   C = []
    ),
    I1 is I + 1,
    tirer_sites(I1, N, [s(site(1, 1, I), Vs, C)|Sites0], Sites).

% une exclusion : un à trois littéraux de sites distincts ; une clôture contradictoire est retirée au tirage suivant
tirer_exclusion(Sites, exclu(C, justif(identite_dite, essai, e))) :-
    random_between(1, 3, K),
    findall(S=V, ( member(s(S, Vs, _), Sites), member(V, Vs) ), Lits),
    length(Tirs, K), maplist(tirer_dans(Lits), Tirs),
    sort(Tirs, C0),
    (   satisfiable(Sites, C0) -> C = C0 ; tirer_exclusion(Sites, exclu(C, _)) ).

tirer_dans(Liste, X) :- random_member(X, Liste).

satisfiable(Sites, C) :-
    findall(X, ( member(S=V, C), ( X = (S=V) ; member(s(S, _, Ctx), Sites), member(X, Ctx) ) ), Xs0), sort(Xs0, Xs),
    findall(S, member(S=_, Xs), Ss), sort(Ss, Us), length(Ss, N), length(Us, N).

:- begin_tests(lectures_solveur).

test(contre_l_enumeration, Comptes == formes(400, vides(true), habitees(true))) :-
    numlist(1, 400, Graines),
    maplist(comparer_au_solveur, Graines, Genres),
    include(==(vide), Genres, V), include(==(habitee), Genres, H), length(Genres, N),
    length(V, NV), length(H, NH),
    ( NV > 20 -> Bv = true ; Bv = false ), ( NH > 100 -> Bh = true ; Bh = false ),
    Comptes = formes(N, vides(Bv), habitees(Bh)).

:- end_tests(lectures_solveur).

comparer_au_solveur(G, Genre) :-
    forme_tiree(G, Faits),
    lectures_admissibles(Faits, Ls),
    analyser_lectures(Faits, analyse(Temoin, _, Restants, _)),
    (   Ls == []
    ->  Genre = vide,
        ( Temoin == aucun -> true ; throw(temoin_a_tort(G)) )
    ;   Genre = habitee,
        % le témoin est la première lecture admissible dans l'ordre des sites (profondeur, site) et des valeurs
        premiere_lecture(Faits, Ls, P),
        ( Temoin == temoin(P) -> true ; throw(temoin_different(G, Temoin, P)) ),
        maplist(faits_de_la_lecture(Faits), Ls, Fss), append(Fss, Fs0), sort(Fs0, Fs),
        ( Restants == Fs -> true ; throw(restants_differents(G, Restants, Fs)) )
    ).

% l'ordre du solveur : les sites par profondeur d'ouverture puis identifiant ; à chaque site la plus petite valeur
premiere_lecture(Faits, Ls, P) :-
    findall(D-S, ( member(F, Faits), ( F = choix(S, _, _), D = 0 ; F = fait_en(C, choix(S, _, _)), length(C, D) ) ), Ds0),
    sort(Ds0, Ds), pairs_values(Ds, Ordre),
    map_list_to_pairs(cle_de_lecture(Ordre), Ls, Ps), keysort(Ps, [_-P|_]).
cle_de_lecture(Ordre, L, Cle) :- maplist(valeur_du_site(L), Ordre, Cle).
valeur_du_site(L, S, V) :- ( memberchk(S=V0, L) -> V = v(0, V0) ; V = v(1, '') ).
