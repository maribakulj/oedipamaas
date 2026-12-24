/*  Tests unitaires de lectures_compilation.pl (spécification de l'étape 1, §§ 3, 11 (A1, A3, A5) et 13 (E6)). Aucune donnée requise.
    Les atomes sont abstraits.  */
:- use_module('../../oedipamaas/socle/lectures_compilation').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

s(site(1, 1, 2)).
alternative(S, [ choix(S, coordination, [union, copresence]), fait_en([S=union], ou([et([a]), et([b])])),
                 fait_en([S=copresence], a), fait_en([S=copresence], b) ]).

:- begin_tests(lectures_compilation).

test(rien, C == compilation(aucune, aucune, compilee, [])) :- compiler_lectures([], C).

% la suffisante est la conjonction des options, la nécessaire leur disjonction
test(desaccord, C == compilation(et([a, b, ou([a, b])]), ou([a, b, et([a, b])]), partielle, [lectures_en_desaccord(S)])) :-
    s(S), alternative(S, Fs), compiler_lectures(Fs, C).
test(option_unique, C == compilation(et([a, b]), et([a, b]), compilee, [])) :-
    s(S), alternative(S, Fs),
    compiler_lectures([exclu([S=union], justif(convention, essai, declaree))|Fs], C).
test(commun_seul, C == compilation(k, k, compilee, [])) :- compiler_lectures([fait_en([], k)], C).

% E6 : treize « ou » de deux branches, 8 192 clauses : aucune formule rendue, la raison dite
test(borne, C == compilation(aucune, aucune, partielle, [trop_de_lectures(8192)])) :-
    findall(F, ( between(1, 13, I), S = site(1, 1, I),
                 ( F = choix(S, coordination, [union]) ; F = fait_en([S=union], ou([a(I), b(I)])) ) ), Fs),
    compiler_lectures(Fs, C).

test(ordre_des_faits, [forall(between(1, 20, G)), A == B]) :-
    s(S), alternative(S, Fs), compiler_lectures(Fs, A),
    set_random(seed(G)), random_permutation(Fs, Ps), compiler_lectures(Ps, B).

:- end_tests(lectures_compilation).

:- begin_tests(lectures_compilation_formules).

test(projection, F == et([t, ou([t, u])])) :- projeter_formule([t, u], et([p, t, ou([t, et([u, p])])]), F).
test(projection_vide, F == aucune) :- projeter_formule([t], et([p, ou([t, p])]), F).
test(projection_de_aucune, F == aucune) :- projeter_formule([t], aucune, F).
test(retrait, F == b) :- retirer_atomes([a], et([a, b]), F).
test(retrait_d_une_branche, F == aucune) :- retirer_atomes([a], ou([a, b]), F).
test(conjonction, F == et([a, b, c])) :- conjonction_canonique([et([c, b]), a, b], F).
test(implication, true) :- implique_formule(et([a, b]), ou([b, c])).
test(non_implication, fail) :- implique_formule(ou([a, b]), a).

:- end_tests(lectures_compilation_formules).
