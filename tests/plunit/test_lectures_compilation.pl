/*  Tests unitaires de lectures_compilation.pl (spécification de l'étape 1, §§ 3, 11 (A1, A3, A5, A6), 13 (E6) et 14). Aucune donnée requise.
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
test(desaccord, C == compilation(et([a, b, ou([a, b])]), ou([et([a, b]), a, b]), partielle, [lectures_en_desaccord(S)])) :-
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

% --- A6 (§ 14) : l'ordre canonique ---------------------------------------------------------------------------------------------

:- begin_tests(lectures_compilation_ordre).

% les options par site puis par valeur, et non dans l'ordre standard des atomes ; le noyau ensuite ; de même les branches du « ou »
test(options_par_site_puis_valeur,
     Suff-Nec == et([type(v(y), chien), type(v(y), cheval), type(v(e_1_1), homme)])
                 - et([ou([type(v(y), chien), type(v(y), cheval)]), type(v(e_1_1), homme)])) :-
    s(S),
    compiler_lectures([fait_en([], type(v(e_1_1), homme)), choix(S, coordination, [a, b]), fait_en([S=b], type(v(y), cheval)),
                       fait_en([S=a], type(v(y), chien))], compilation(Suff, Nec, _, _)).
% l'identifiant du site d'abord, puis la valeur ; les identifiants sont comparés en nombres (rang 2 avant rang 10)
test(identifiant_du_site, Suff == et([q, r, p, s])) :-
    S2 = site(1, 1, 2), S10 = site(1, 1, 10),
    compiler_lectures([choix(S10, coordination, [a, b]), choix(S2, coordination, [a, b]),
                       fait_en([S10=a], p), fait_en([S10=b], s), fait_en([S2=a], q), fait_en([S2=b], r)],
                      compilation(Suff, _, _, _)).
% le noyau dans l'ordre des identifiants de mot (phrase, puis rang en nombres), les atomes sans mot ensuite
test(noyau_par_identifiants_de_mot,
     F == et([evenement(v(v_1_2), voir), type(v(e_1_10), chien), type(v(e_2_1), chat), z])) :-
    compiler_lectures([fait_en([], z), fait_en([], type(v(e_2_1), chat)), fait_en([], type(v(e_1_10), chien)),
                       fait_en([], evenement(v(v_1_2), voir))], compilation(F, F, compilee, [])).
% un atome commun à deux options prend la place de sa première option, et n'est écrit qu'une fois
test(atome_commun, Suff == et([c, m, b, k])) :-
    s(S),
    compiler_lectures([fait_en([], k), choix(S, coordination, [a, b]), fait_en([S=a], m), fait_en([S=a], c),
                       fait_en([S=b], b), fait_en([S=b], m)], compilation(Suff, _, _, _)).
% sites imbriqués : l'atome est à l'option la plus profonde de son contexte ; les sites avant le noyau dans la nécessaire
test(imbrique, Suff-Nec == et([x, z, y, k]) - et([ou([et([x, ou([y, w])]), z]), k])) :-
    S1 = site(1, 1, 2), S2 = site(1, 1, 4),
    compiler_lectures([fait_en([], k), choix(S1, coordination, [a, b]), fait_en([S1=a], x), fait_en([S1=b], z),
                       fait_en([S1=a], choix(S2, coordination, [c, d])), fait_en([S1=a, S2=c], y), fait_en([S1=a, S2=d], w),
                       exclu([S1=a, S2=d], justif(convention, essai, declaree))], compilation(_, _, _, _)),
    compiler_lectures([fait_en([], k), choix(S1, coordination, [a, b]), fait_en([S1=a], x), fait_en([S1=b], z),
                       fait_en([S1=a], choix(S2, coordination, [c, d])), fait_en([S1=a, S2=c], y), fait_en([S1=a, S2=d], w)],
                      compilation(Suff0, Nec, _, _)),
    Suff0 == et([x, z, y, w, k]),
    compiler_lectures([fait_en([], k), choix(S1, coordination, [a, b]), fait_en([S1=a], x), fait_en([S1=b], z),
                       fait_en([S1=a], choix(S2, coordination, [c, d])), fait_en([S1=a, S2=c], y), fait_en([S1=a, S2=d], w),
                       exclu([S1=a, S2=d], justif(convention, essai, declaree))], compilation(Suff, _, _, _)).

% déterminisme : ni l'ordre des faits ni celui des valeurs déclarées ne comptent
test(ordre_des_entrees, [forall(between(1, 20, G)), A == B]) :-
    S1 = site(1, 1, 2), S2 = site(1, 1, 4),
    Fs = [fait_en([], k), choix(S1, coordination, [a, b]), choix(S2, coordination, [c, d]), fait_en([S1=a], et([p, q])),
          fait_en([S1=b], ou([q, r])), fait_en([S2=c], t), fait_en([S2=d], p)],
    compiler_lectures(Fs, A),
    set_random(seed(G)), random_permutation(Fs, Ps0),
    selectchk(choix(S1, coordination, [a, b]), Ps0, choix(S1, coordination, [b, a]), Ps),
    compiler_lectures(Ps, B).

:- end_tests(lectures_compilation_ordre).
