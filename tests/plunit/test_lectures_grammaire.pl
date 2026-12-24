/*  Tests unitaires de lectures_grammaire.pl (G1, G3, P5) et de l'adaptateur lectures_iconclass.pl (conventions, P5), sur des
    arbres écrits à la main. Aucune donnée requise : les conjoints sont des adjectifs, pour que P2 ne consulte aucune ressource.  */
:- use_module('../../oedipamaas/socle/lectures_grammaire').
:- use_module('../../oedipamaas/socle/lectures_iconclass').
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

% « red or blue », « red and blue »
deux(CC, [phrase([ mot(1, red, red, 'ADJ', [], 0, root, 0, 3), mot(2, CC, CC, 'CCONJ', [], 3, cc, 4, 6),
                   mot(3, blue, blue, 'ADJ', [], 1, conj, 7, 11) ])]).

% la lecture d'un arbre : un atome par mot plein
lire([phrase(Ms)], lu(As, [])) :-
    findall(type(v(V), L), ( member(mot(I, _, L, C, _, _, _, _, _), Ms), C \== 'CCONJ', format(atom(V), "e_1_~w", [I]) ), As).
jamais(_, _, _, _) :- fail.
rien(_, []).

pronom(T, mot(3, his, he, 'PRON', T, 1, nmod, 0, 0)).
possessif(['PronType'='Prs', 'Poss'='Yes', 'Person'='3']).
pronom_sujet(R, mot(1, il, il, 'PRON', ['PronType'='Prs', 'Person'='3'], 0, R, 0, 2)).

:- begin_tests(lectures_grammaire).

test(groupe, Gs == [g(1, [3])]) :- deux(or, [phrase(Ms)]), groupes_coordonnes(Ms, Gs).

test(ou_est_une_union) :-
    deux(or, Ph),
    faits_des_coordinations(en, Ph, lire, jamais, rien, coord(Fs, Rs, Sites, Deps, Copies)),
    S = site(1, 1, 3),
    Rs == [], Deps == [], Copies == [], Sites = [s(S, [1], mot_cc(or), [1-oui], [], oui)],
    memberchk(choix(S, coordination, [union]), Fs),
    memberchk(fait_en([S=union], ou([et([type(v(e_1_1), red)]), et([type(v(e_1_3), blue)])])), Fs).

test(et_laisse_deux_valeurs) :-
    deux(and, Ph),
    faits_des_coordinations(en, Ph, lire, jamais, rien, coord(Fs, _, _, _, _)),
    memberchk(choix(site(1, 1, 3), coordination, [union, copresence]), Fs),
    \+ memberchk(exclu(_, _), Fs).

test(sans_coordination, R == coord([], [], [], [], [])) :-
    faits_des_coordinations(en, [phrase([mot(1, red, red, 'ADJ', [], 0, root, 0, 3)])], lire, jamais, rien, R).

test(pronom_sans_antecedent, Ps == [1-3]) :-
    possessif(T), pronom(T, M), pronoms_sans_antecedent(en, [phrase([mot(1, a, a, 'DET', [], 0, root, 0, 0), M])], [], Ps).
test(antecedent_nomme, Ps == []) :-
    possessif(T), pronom(T, M),
    pronoms_sans_antecedent(en, [phrase([mot(1, 'John', 'John', 'PROPN', [], 0, root, 0, 0), M])], [nom(v(e_1_1), ['JOHN'])], Ps).
test(premiere_personne, Ps == []) :-
    pronom(['PronType'='Prs', 'Person'='1'], M), pronoms_sans_antecedent(en, [phrase([M])], [], Ps).
% § 14 : un pronom explétif (relation expl et ses sous-types) n'entre pas dans P5 ; le même trait sous une autre relation, si
test(expletif, [forall(member(R, [expl, 'expl:subj', 'expl:pv', 'expl:comp'])), true(Ps == [])]) :-
    pronom_sujet(R, M), pronoms_sans_antecedent(fr, [phrase([M])], [], Ps).
test(sujet_de_troisieme_personne, Ps == [1-1]) :-
    pronom_sujet(nsubj, M), pronoms_sans_antecedent(fr, [phrase([M])], [], Ps).

:- end_tests(lectures_grammaire).

:- begin_tests(lectures_iconclass_adaptateur).

% E2 : « and » d'une scène au plus haut niveau se lit en coprésence ; dans une classe, en union ; « or » reste une union
test(convention_de_scene) :-
    deux(and, Ph),
    lectures_de_la_ligne('1A', en, scene, Ph, [], [], lire, rien, lus(Fs, [], _, oui, _, _)),
    memberchk(exclu([site(1, 1, 3)=union], justif(convention, adaptateur_iconclass, declaree)), Fs).
test(convention_de_classe) :-
    deux(and, Ph),
    lectures_de_la_ligne('1A', en, classe, Ph, [], [], lire, rien, lus(Fs, [], _, Active, _, _)),
    Active == non,
    memberchk(exclu([site(1, 1, 3)=copresence], justif(convention, adaptateur_iconclass, declaree)), Fs).

% E3 : un site par pronom ; la personne de l'ancêtre le plus proche, les autres options écartées par la convention
test(p5) :-
    possessif(T), pronom(T, M), Ph = [phrase([M])],
    lectures_de_la_ligne('1A2', en, scene, Ph, [], [ancetre('1A')-['X'], ancetre('1')-['Y']], lire, rien, lus([], Fs, [], non, [], [])),
    S = site(1, 1, 3), J = justif(convention, adaptateur_iconclass, declaree),
    Fs == [ choix(S, antecedent, [ancetre('1A'), ancetre('1'), nouveau]),
            fait_en([S=ancetre('1A')], nom(v(e_1_3), ['X'])), fait_en([S=ancetre('1')], nom(v(e_1_3), ['Y'])),
            exclu([S=ancetre('1')], J), exclu([S=nouveau], J) ].
test(p5_sans_personne) :-
    possessif(T), pronom(T, M),
    lectures_de_la_ligne('1A2', en, scene, [phrase([M])], [], [], lire, rien, lus([], [], [], non, [], [])).

:- end_tests(lectures_iconclass_adaptateur).

:- begin_tests(lectures_grammaire_copies).

% la préposition recopiée par une variante est le même mot : la variable est celle du mot d'origine (A6)
lire_avec_cas([phrase(Ms)], lu(As, [])) :-
    findall(A, ( member(mot(I, _, L, C, _, _, R, _, _), Ms), C \== 'CCONJ', format(atom(V), "e_1_~w", [I]),
                 ( R == case -> format(atom(W), "v_1_~w", [I]), A = evenement(v(W), L) ; A = type(v(V), L) ) ), As).

test(cas_recopie, Vs == [v(v_1_1)]) :-
    Ph = [phrase([ mot(1, including, include, 'VERB', [], 2, case, 0, 0), mot(2, red, red, 'ADJ', [], 0, root, 0, 0),
                   mot(3, or, or, 'CCONJ', [], 4, cc, 0, 0), mot(4, blue, blue, 'ADJ', [], 2, conj, 0, 0) ])],
    faits_des_coordinations(en, Ph, lire_avec_cas, jamais, rien, coord(Fs, _, _, _, _)),
    findall(V, ( member(fait_en(_, F), Fs), sous_terme(evenement(V, include), F) ), Vs0), sort(Vs0, Vs).

sous_terme(X, T) :- \+ X \= T, !, X = T.
sous_terme(X, T) :- compound(T), ( is_list(T) -> member(A, T) ; T =.. [_|As], member(A, As) ), sous_terme(X, A).

:- end_tests(lectures_grammaire_copies).

:- begin_tests(lectures_grammaire_raisons_des_copies).

lire_avec_raison([phrase(Ms)], lu(As, Rs)) :-
    findall(type(v(V), L), ( member(mot(I, _, L, C, _, _, _, _, _), Ms), C \== 'CCONJ', format(atom(V), "e_1_~w", [I]) ), As),
    findall(sans(W, [v(W)]), ( member(mot(I, _, _, _, _, _, case, _, _), Ms), format(atom(W), "v_1_~w", [I]) ), Rs).

test(raisons_des_copies, Rs == [sans(v_1_1, [v(v_1_1)])]) :-
    Ph = [phrase([ mot(1, including, include, 'VERB', [], 2, case, 0, 0), mot(2, red, red, 'ADJ', [], 0, root, 0, 0),
                   mot(3, or, or, 'CCONJ', [], 4, cc, 0, 0), mot(4, blue, blue, 'ADJ', [], 2, conj, 0, 0) ])],
    faits_des_coordinations(en, Ph, lire_avec_raison, jamais, rien, coord(_, Rs, _, _, _)).

:- end_tests(lectures_grammaire_raisons_des_copies).
