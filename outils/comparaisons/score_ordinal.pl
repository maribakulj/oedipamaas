:- encoding(utf8).
/*  Score ordinal du moteur (O) du banc comparatif du codage libre.
    Spécification : docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.1 (« Score ordinal du moteur ») ; format : FORMAT_SORTIE.md.

    JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5 ; protocole du banc, § 9.1) : le score ordinal du moteur est en Prolog ; il lit
    les traces du moteur et relève des interfaces natives du moteur. Ce module n'appelle ni le noyau ni K : il classe des couples déjà conclus.

    Niveaux, du plus sûr au moins sûr :
        1  exploitable                                 (champ `exploitable` du couple)
        2  vue (c) ET première preuve de rang 1        (`s1_b2` ET `a_pref_rang`)
        3  vue (c)                                     (`s1_b2` : appui lexical direct, règle b2 de c5)
        4  première preuve de rang 1                   (`a_pref_rang`)
        5  établie sans hypothèse                      (statut `etabli`)
        6  le reste
    Dans un niveau : moins d'hypothèses d'abord (`nombre_hypotheses`), puis plus de preuves (`nombre_preuves`), puis la notation (ordre
    lexicographique des points de code, départage déterministe). Ce score n'est pas une politique : il décrit la courbe du moteur.

    `a_pref_rang` est facultatif : « première preuve de rang 1 sous rang_traduction_cumule » demande une seconde exécution du moteur sous
    cette politique. S'il est absent de TOUS les couples d'un texte, les niveaux 2 et 4 ne sont pas attribués (un couple n'est alors jamais de
    niveau 2 ou 4 : il tombe au niveau 3, 5 ou 6) ; la disponibilité est un paramètre explicite (`pref_disponible/true|false`), jamais devinée :
    avec `pref_disponible(true)`, un couple sans `a_pref_rang` est une erreur.

    Le score numérique rend l'ordre : plus grand = plus sûr. score = (7 - niveau)·10^8 + (9999 - H)·10^4 + P, entier exact (H = nombre d'hypothèses,
    P = nombre de preuves, chacun entre 0 et 9999 ; au-delà : type_error(between(0, 9999), Valeur), l'erreur que lève must_be/2, jamais de troncature). Deux couples d'un même texte de même score ne
    diffèrent que par la notation : le rang les départage dans l'ordre lexicographique de la notation.

    Un couple est un dict : notation, statut, exploitable, s1_b2, nombre_hypotheses, nombre_preuves [, a_pref_rang]. Un champ requis absent ou mal typé
    est une erreur (must_be/2), jamais un repli.

        niveau_ordinal(+Couple, +Options, -Niveau)     score_du_couple(+Couple, +Options, -Score)
        classer_texte(+Couples, +Options, -Classes)    Classes = [Rang-Couple_avec_score_et_niveau] trié, rang à partir de 1
        details_ordinal(+CoupleClasse, +Options, -Details)    le champ `details` de la ligne O.jsonl
*/
:- module(score_ordinal, [ niveau_ordinal/3, score_du_couple/3, classer_texte/3, details_ordinal/3, niveaux/1 ]).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(error)).
:- use_module(library(option)).
:- use_module(library(pairs)).

niveaux([1, 2, 3, 4, 5, 6]).

% pref_disponible(Bool) : défaut false (la seconde exécution n'a pas eu lieu) ; true : a_pref_rang est lu et exigé
pref_disponible(Opts) :- option(pref_disponible(B), Opts, false), must_be(boolean, B), B == true.

champ(C, K, V) :-
    (   get_dict(K, C, V0) -> V = V0 ; existence_error(champ_du_couple, K) ).

booleen(C, K, V) :- champ(C, K, V), must_be(boolean, V).

% le niveau d'un couple (§ 2.1)
niveau_ordinal(C, Opts, N) :-
    must_be(dict, C),
    booleen(C, exploitable, Ex), booleen(C, s1_b2, VueC), champ(C, statut, St0), statut_atome(St0, St),
    (   pref_disponible(Opts) -> a_pref(C, Rg0), ( Rg0 == true -> Rg = true ; Rg = false ) ; Rg = false ),
    niveau_(Ex, VueC, Rg, St, N).

% le statut vient d'un JSON (chaine) ou d'un terme (atome)
statut_atome(S0, S) :- ( atom(S0) -> S = S0 ; string(S0) -> atom_string(S, S0) ; type_error(statut, S0) ).

niveau_(true,  _,    _,    _,     1) :- !.
niveau_(false, true, true, _,     2) :- !.
niveau_(false, true, _,    _,     3) :- !.
niveau_(false, _,    true, _,     4) :- !.
niveau_(false, _,    _,    etabli, 5) :- !.
niveau_(false, _,    _,    _,     6).

% le score : entier, plus grand = plus sûr (voir l'en-tête)
score_du_couple(C, Opts, S) :-
    niveau_ordinal(C, Opts, N),
    champ(C, nombre_hypotheses, H), must_be(between(0, 9999), H),
    champ(C, nombre_preuves, P), must_be(between(0, 9999), P),
    S is (7 - N) * 100000000 + (9999 - H) * 10000 + P.

% classer_texte(+Couples, +Options, -Classes) : les couples d'UN texte, triés par score décroissant puis notation croissante ;
% chaque élément : Rang-Couple.put(_{score:S, niveau:N}). Une notation en double est une erreur.
classer_texte(Cs, Opts, Classes) :-
    must_be(list(dict), Cs),
    maplist(avec_score(Opts), Cs, Ss),
    maplist(cle_de_tri, Ss, KCs),
    msort(KCs, Tries),
    findall(Co, member(k(_, Co)-_, Tries), Cos),
    (   sort(Cos, Cos1), length(Cos, L), length(Cos1, L) -> true
    ;   domain_error(notations_distinctes_dans_un_texte, Cs) ),
    pairs_values(Tries, Cs1),
    numlist_(Cs1, 1, Classes).

cle_de_tri(C, k(NS, Co)-C) :-
    get_dict(score, C, S), NS is -S,
    get_dict(notation, C, N), notation_codes(N, Co).

avec_score(Opts, C, C1) :-
    niveau_ordinal(C, Opts, N), score_du_couple(C, Opts, S),
    C1 = C.put(_{score: S, niveau: N}).

notation_codes(N, Co) :- ( atom(N) -> atom_codes(N, Co) ; string(N) -> string_codes(N, Co) ; type_error(notation, N) ).

numlist_([], _, []).
numlist_([C|Cs], R, [R-C|Rs]) :- R1 is R + 1, numlist_(Cs, R1, Rs).

% le champ `details` d'une ligne O : statut, classe d'usage, exploitable, certifie, niveau, nombre d'hypothèses, de preuves, s1_b2, [a_pref_rang]
details_ordinal(C, Opts, D) :-
    champ(C, niveau, Nv), champ(C, statut, St), champ(C, classe_d_usage, Cl), booleen(C, certifie, Ce), booleen(C, exploitable, Ex),
    champ(C, nombre_hypotheses, H), champ(C, nombre_preuves, P), booleen(C, s1_b2, S1),
    D0 = _{statut: St, classe_d_usage: Cl, exploitable: Ex, certifie: Ce, niveau: Nv, nombre_hypotheses: H, nombre_preuves: P, s1_b2: S1},
    (   pref_disponible(Opts) -> a_pref(C, Rg), D = D0.put(a_pref_rang, Rg) ; D = D0 ).

% a_pref_rang : true, false, ou null (première preuve sans appui lexical : vacuité non tranchée ; compté « pas de rang 1 »)
a_pref(C, V) :- champ(C, a_pref_rang, V), must_be(oneof([true, false, null]), V).
