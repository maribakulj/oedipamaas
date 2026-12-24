:- encoding(utf8).
/*  L'appariement forcé des deux langues (docs/ETAPE2_SENS_LIBELLES.md, § 4.2) : « (u, v) est apparié si l'arête appartient à
    tout couplage maximum de A_N ». Interface : typage_appariement:aretes_vitales(+Aretes, -Vitales), Aretes = [U-V].

    Attendus : les cas nommés par le § 4.2 (11D353, 11D351) et l'énumération brute, écrite ici, de tous les couplages d'un petit
    graphe. Graine : OEDIPAMAAS_GRAINE_TYPAGE (20261224) ; tirages : OEDIPAMAAS_TYPAGE_CAS (600). */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module('aide_typage').
:- use_module('../../oedipamaas/typage/appariement', []).

vitales(A, V) :- typage_appariement:aretes_vitales(A, V0), sort(V0, V).

% ---- la référence : tous les sous-ensembles d'arêtes qui sont des couplages (sommets de gauche et de droite distincts)

couplage([], []).
couplage([E|Es], [E|M]) :- couplage(Es, M), E = U-V, \+ member(U-_, M), \+ member(_-V, M).
couplage([_|Es], M) :- couplage(Es, M).

brut(Aretes0, Vitales) :-
    sort(Aretes0, Aretes),
    findall(N-M, ( couplage(Aretes, M), length(M, N) ), Tous),
    pairs_keys(Tous, Ns), max_list([0|Ns], Max),
    findall(M, member(Max-M, Tous), Maximums),
    include(dans_tous(Maximums), Aretes, Vitales).

dans_tous(Maximums, E) :- forall(member(M, Maximums), memberchk(E, M)).

:- begin_tests(typage_appariement).

% positif : 11D351 (§ 4.2) : crown ↔ {couronne, tête}, head ↔ {tête} : couplage maximum unique, les deux sont appariés
test(n11d351_les_deux_apparies) :-
    vitales([crown-couronne, crown-tete, head-tete], V),
    assertion(V == [crown-couronne, head-tete]).

% négatif : 11D353 (§ 4.2) : crown et head n'ont qu'un partenaire, tête : deux couplages maximums, rien n'est apparié
test(n11d353_rien_d_apparie) :-
    vitales([crown-tete, head-tete], V),
    assertion(V == []).

% cas limites
test(graphe_vide) :- vitales([], V), assertion(V == []).

test(une_seule_arete) :- vitales([crown-couronne], V), assertion(V == [crown-couronne]).

% les deux côtés sont distincts même quand un terme s'y répète (lion / lion)
test(memes_termes_des_deux_cotes) :- vitales([lion-lion], V), assertion(V == [lion-lion]).

test(deux_paires_independantes) :- vitales([a-x, b-y], V), assertion(V == [a-x, b-y]).

% un carré complet : deux couplages maximums, aucune arête commune
test(carre_complet) :- vitales([a-x, a-y, b-x, b-y], V), assertion(V == []).

% indépendance de l'ordre des arêtes (§ 4.2 : « indépendant de l'ordre des mots »)
test(permutation_des_aretes) :-
    graine(G), set_random(seed(G)),
    A = [a-x, a-y, b-y, c-z, c-x, d-w],
    vitales(A, V0),
    forall(between(1, 50, _), ( permuter(A, P), vitales(P, V), assertion(V == V0) )).

test(egale_la_definition_par_enumeration) :-
    graine(G), set_random(seed(G)), nombre_de_cas(600, N),
    flag(typ_vit, _, 0),
    forall(between(1, N, I),
           ( random_between(1, 4, NU), random_between(1, 4, NV),
             findall(U-V, ( between(1, NU, U0), atom_concat(u, U0, U), between(1, NV, V0), atom_concat(v, V0, V), random(R), R < 0.45 ), A0),
             permuter(A0, A),
             brut(A, Att), vitales(A, Obt),
             ( Att \== [] -> flag(typ_vit, K, K + 1) ; true ),
             (   Att == Obt -> true
             ;   format(user_error, "graine ~w tirage ~w : A = ~w attendu ~w obtenu ~w~n", [G, I, A, Att, Obt]), fail ) )),
    flag(typ_vit, NK, NK), assertion(NK > 0).

:- end_tests(typage_appariement).
