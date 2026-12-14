/*  L'adaptation des tests de 0.3 au noyau 0.4 (docs/NOYAU_0_4.md, § 8 : « les K de test (adaptés : sens/4 = les sens
    conceptuels de 0.3, tout attesté et exhaustif) »).

    Les tests écrits pour 0.3 appellent satisfaire/4, satisfaire/5 (sans langue), solutions_classees/4, vue_reference/4,
    statut_reference/4, verifier/5, inclusion/5, comparer/5, canonique/2 avec un K au format 0.3 (K:sens/3). Le noyau 0.4
    n'a plus ces appels : une langue de requête est obligatoire, K est au format 0.4 (sens/4, concept/1, exhaustif/1,
    fondement/2). Ce module est la réécriture MÉCANIQUE de ces appels, rien d'autre :
      - K (au format 0.3) devient le K 0.4 que construit adaptateur_historique:adapter/3 avec convention_d30 (chaque
        inventaire non vide est exhaustif, par postulat ; les faits de K sont certains) : c'est la forme 0.4 de « tout
        attesté et exhaustif » ; la langue du K de test est le français (les graphes de test sont des documents « fr ») ;
      - tranche 2 (NOYAU_0_4.md, § 8) : l'adaptateur n'a aucun individu ; pour rejouer les tests de 0.3, qui concluent par nom (« une égalité de clés est
        une identité »), l'option individus(convention_cle) donne un individu cle(C) par clé, désigné exhaustivement par postulat, et relève les alias et
        distinctions de K03 sur ces individus : c'est la forme 0.4 de la convention de 0.3, pour la comparaison SEULEMENT (P6 la refuse sans elle) ;
      - l'option langue_requete(fr) est ajoutée : la langue de la requête est celle du texte (un seul système de langue).
    Aucun attendu d'un test n'est changé par ce module : un test qui passait avec 0.3 passe avec 0.4 ou la différence est
    écrite dans le test qui la porte (INC-3, E2/E3 : voir SYNTHESE).  */
:- module(adaptation_04, [ k04/2, k04/3, satisfaire/4, satisfaire/5, satisfaire_lot/4, satisfaire_lot/5, solutions_classees/4, vue_reference/4,
                           statut_reference/4, verifier/5, inclusion/5, comparer/5, canonique/2, cas_de/2,
                           budget/1, empreinte/2, version_noyau/1, oublier_tables/0 ]).
:- encoding(utf8).
:- use_module('../../oedipamaas/socle/satisfaction', []).
:- use_module('../../oedipamaas/socle/satisfaction_reference', []).
:- use_module('../../oedipamaas/socle/verificateur', []).
:- use_module('../../oedipamaas/socle/inclusion', []).

%! k04(+K03, -K04)  le K 0.4 d'un K de test au format 0.3 (une fois par module : adapter/3 est idempotent)
%! k04(+K03, +Langues, -K04)  de même, pour une liste de langues de K03 : les mêmes sens dans chacune (test_codage : les requêtes
%  compilées y sont dans une langue de test, « essai » ou « gen », sans ressource linguistique, sur des graphes de langue « fr » :
%  LT = fr, LQ = essai ; K03, sans langue, sert les deux)
k04(K03, K04) :- k04(K03, [fr], K04).
k04(K03, Langues, K04) :-
    must_be(atom, K03), must_be(list, Langues), findall(langue(L), member(L, Langues), Ls), Ls \== [],
    (   current_predicate(K03:sens/4) -> K04 = K03           % déjà au format 0.4 (K⁺ de inclusion.pl, K adapté)
    ;   % chargé à la demande : un module de K ne fait pas partie du noyau (test_noyau : l'indépendance du noyau)
        use_module('../../oedipamaas/k/adaptateur_historique', []),
        append(Ls, [exhaustivite(convention_d30), wolf(convention_d30), individus(convention_cle)], Os),
        adaptateur_historique:adapter(K03, Os, K04)
    ).

lq([langue_requete(fr)]).
avec_langue(Opts, [langue_requete(fr)|Opts]).

satisfaire(K, G, Q, R) :- k04(K, K4), lq(O), satisfaction:satisfaire(K4, G, Q, O, R).
satisfaire(K, G, Q, Opts, R) :- k04(K, K4), avec_langue(Opts, O), satisfaction:satisfaire(K4, G, Q, O, R).
satisfaire_lot(K, G, Qs, R) :- k04(K, K4), lq(O), satisfaction:satisfaire_lot(K4, G, Qs, O, R).
satisfaire_lot(K, G, Qs, Opts, R) :- k04(K, K4), avec_langue(Opts, O), satisfaction:satisfaire_lot(K4, G, Qs, O, R).
solutions_classees(K, G, Q, V) :- k04(K, K4), lq(O), satisfaction:solutions_classees(K4, G, Q, O, V).
vue_reference(K, G, Q, V) :- k04(K, K4), lq(O), satisfaction_reference:vue_reference(K4, G, Q, O, V).
statut_reference(K, G, Q, S) :- k04(K, K4), lq(O), satisfaction_reference:statut_reference(K4, G, Q, O, S).
verifier(K, G, Q, P, V) :- k04(K, K4), verificateur:verifier(K4, G, Q, fr, P, V).
inclusion(K, N, Q1, Q2, R) :- k04(K, K4), lq(O), inclusion:inclusion(K4, N, Q1, Q2, O, R).
comparer(K, N, Q1, Q2, V) :- k04(K, K4), lq(O), inclusion:comparer(K4, N, Q1, Q2, O, V).
canonique(As, G) :- inclusion:canonique(As, fr, G).
cas_de(F, As) :- inclusion:cas_de(F, As).

budget(B) :- satisfaction:budget(B).
empreinte(G, H) :- satisfaction:empreinte(G, H).
version_noyau(V) :- satisfaction:version_noyau(V).
oublier_tables :- satisfaction:oublier_tables.
