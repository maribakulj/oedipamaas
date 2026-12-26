/*  Les suites contiguës de jetons qui s'écrivent comme un lemme de K (docs/ETAPE2_SENS_LIBELLES.md, § 4.8, « Composé »).
    Module générique : des jetons et leurs variantes en entrée, les suites en sortie.

    La comparaison se fait à la casse, aux espaces, aux traits d'union et aux tirets bas près : elle couvre la jonction avec
    espace, avec trait d'union et sans séparateur, de n'importe quelle catégorie. Elle ne fait que proposer les suites ; les sens
    sont lus ensuite dans K, sous chaque écriture.

    indexer                     (re)construit l'index des lemmes sur le WordNet et le WOLF chargés ; à appeler après tout
                                (re)chargement ; sans index, suites_composees/3 lève une erreur
    indexer_avec(+En, +Fr)      le même index, avec en plus les lemmes donnés (les clés d'un autre K)
    suites_composees(+L, +Jetons, -Suites)
        Jetons : [j(Lieu, Rang, Ref, Variantes)] : deux jetons se suivent quand ils ont le même Lieu et des Rang consécutifs ;
        Suites : les listes de Ref (au moins deux) dont la jonction d'une variante par jeton est un lemme, triées  */
:- module(typage_composes, [ indexer/0, indexer_avec/2, suites_composees/3 ]).
:- encoding(utf8).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(error)).

indexer :- indexer_avec([], []).

indexer_avec(PlusEn, PlusFr) :-
    must_be(list(atom), PlusEn), must_be(list(atom), PlusFr),
    findall(M, wordnet:s(_, _, M, _, _, _), En0), append(En0, PlusEn, En), indexer_langue(en, En),
    findall(M, ressources:wolf(_, M), Fr0), append(Fr0, PlusFr, Fr), indexer_langue(fr, Fr).

% l'index d'une langue : les clés des lemmes, triées, en arguments d'un terme (recherche dichotomique des préfixes)
indexer_langue(L, Mots) :-
    ( Mots \== [] -> true ; domain_error(ensemble_non_vide, lemmes(L)) ),
    maplist(cle, Mots, Cles0), sort(Cles0, Cles),
    compound_name_arguments(Table, cles, Cles),
    variable_de_l_index(L, V), nb_setval(V, Table).

variable_de_l_index(en, typage_composes_en).
variable_de_l_index(fr, typage_composes_fr).

table(L, Table) :-
    variable_de_l_index(L, V),
    ( nb_current(V, Table) -> true ; existence_error(index_des_composes, L) ).

cle(Mot, Cle) :-
    downcase_atom(Mot, M),
    split_string(M, " -_", "", Parties),
    atomic_list_concat(Parties, Cle).

suites_composees(L, Jetons, Suites) :-
    table(L, Table),
    findall((Lieu-Rang)-x(Ref, Cles),
            ( member(j(Lieu, Rang, Ref, Variantes), Jetons), maplist(cle, Variantes, Cs0), sort(Cs0, Cles) ),
            L0),
    sort(L0, Ordonnes),
    findall(Refs, ( append(_, Fin, Ordonnes), suite(Table, Fin, Refs) ), S0),
    sort(S0, Suites).

% la suite qui commence au premier jeton de la liste : on l'étend tant qu'une jonction reste le préfixe d'un lemme
suite(Table, [(Lieu-Rang)-x(Ref, Cles)|Suivants], Refs) :-
    include(prefixe(Table), Cles, Jonctions), Jonctions \== [],
    etendre(Table, Suivants, Lieu, Rang, Jonctions, [Ref], Refs).

etendre(Table, [(Lieu-Rang1)-x(Ref, Cles)|Suivants], Lieu, Rang, Jonctions0, Inverse, Refs) :-
    Rang1 =:= Rang + 1,
    findall(J, ( member(A, Jonctions0), member(B, Cles), atom_concat(A, B, J), prefixe(Table, J) ), J0),
    sort(J0, Jonctions), Jonctions \== [],
    (   once(( member(J, Jonctions), lemme(Table, J) )), reverse([Ref|Inverse], Refs)
    ;   etendre(Table, Suivants, Lieu, Rang1, Jonctions, [Ref|Inverse], Refs)
    ).

% le premier indice dont la clé n'est pas avant P, dans l'ordre standard
borne(Table, P, I) :- functor(Table, _, N), borne(Table, P, 1, N, I).
borne(_, _, Bas, Haut, Bas) :- Bas > Haut, !.
borne(Table, P, Bas, Haut, I) :-
    Milieu is (Bas + Haut) >> 1, arg(Milieu, Table, K),
    (   K @< P -> B1 is Milieu + 1, borne(Table, P, B1, Haut, I) ; H1 is Milieu - 1, borne(Table, P, Bas, H1, I) ).

prefixe(Table, P) :- borne(Table, P, I), arg(I, Table, K), sub_atom(K, 0, _, _, P), !.
lemme(Table, P) :- borne(Table, P, I), arg(I, Table, K), K == P.
