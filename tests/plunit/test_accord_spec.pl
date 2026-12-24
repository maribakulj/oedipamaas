:- encoding(utf8).
/*  Tests de spécification de l'attestation par accord (oedipamaas/k/accord.pl, outils/k/temoins_iconclass.pl), écrits d'après
    docs/ATTESTATION_ACCORD.md (§ 2 et § 3), non d'après la sortie du code. Aucun fichier de données n'est lu.

    Le monde : « pierre » → stone (la roche, l'unité de poids, des personnes Stone) ; « grenier » → attic, loft (un seul synset
    commun) ; « horloge » → clock (monosémique) ; deux formes qui déterminent deux concepts différents (divergence).  */
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/qualifier', [statut_effectif/7]).
:- use_module('../../outils/k/temoins_iconclass', [terme_unique/2]).
:- use_module(library(plunit)).
:- use_module(library(assoc)).
:- use_module(library(lists)).

inventaire(Inv) :-
    list_to_assoc([ stone-[c_poids, c_roche, c_stone_pers],
                    rock-[c_roche, c_rock_musique],
                    attic-[c_grenier, c_attique],
                    loft-[c_grenier, c_loft_atelier],
                    clock-[c_horloge],
                    pendule-[c_pendule],
                    watch-[c_montre, c_garde] ], Inv).

lignees([ lignee(wolf, [wolf, wiktionnaire, corpus_paralleles], 'lignée de test'),
          lignee(wiktionnaire, [wiktionnaire], 'lignée de test'),
          lignee(aat, [getty_aat], 'lignée de test'),
          lignee(iconclass, [iconclass], 'lignée de test') ]).

:- begin_tests(determination).

% § 2.2 : un mot polysémique seul ne détermine rien : le choix du concept serait un alignement automatique
test(polysemique_seul_indetermine) :-
    inventaire(I), determination([stone], I, R), R == indetermine.
% § 2.2 (a) : un mot monosémique dans le pivot détermine son concept
test(monosemique_determine) :-
    inventaire(I), determination([clock], I, R), R == determine(c_horloge, mono(clock)).
% § 2.2 (b) : deux formes distinctes qui n'ont qu'un concept commun le déterminent
test(convergence_determine) :-
    inventaire(I), determination([loft, attic], I, R), R == determine(c_grenier, convergence(attic, loft)).
% deux formes qui partagent un concept mais le partageraient avec un autre : pas de convergence unique ; ici stone et rock n'ont que la roche
test(convergence_unique_seulement) :-
    inventaire(I), determination([stone, rock], I, R), R == determine(c_roche, convergence(rock, stone)).
% § 2.4 : une même source qui détermine deux concepts est une divergence, jamais un témoin
test(divergence) :-
    inventaire(I), determination([clock, pendule], I, R), R == divergence([c_horloge, c_pendule]).
% une forme absente du pivot ne détermine rien et ne gêne rien
test(forme_absente) :-
    inventaire(I), determination([zzz, clock], I, R), R == determine(c_horloge, mono(clock)).
% l'ordre et les répétitions des formes ne changent rien
test(ordre_indifferent) :-
    inventaire(I), determination([attic, loft, attic], I, R1), determination([loft, attic], I, R2), R1 == R2.

:- end_tests(determination).

:- begin_tests(independance).

% § 2.3 : lignées disjointes
test(disjointes_independantes) :- lignees(L), independants(aat, wiktionnaire, L).
% une source commune, même partielle (WOLF a puisé dans le Wiktionnaire) : dépendants
test(source_commune_dependants, [fail]) :- lignees(L), independants(wolf, wiktionnaire, L).
% un témoin n'est pas indépendant de lui-même
test(soi_meme, [fail]) :- lignees(L), independants(aat, aat, L).
% aucune présomption d'indépendance : un témoin sans lignée déclarée n'est indépendant de rien
test(sans_lignee, [fail]) :- lignees(L), independants(inconnu, aat, L).
% la déclaration des lignées est contrôlée : une lignée vide, ou deux déclarations d'un même témoin, sont refusées
test(lignee_vide, [throws(error(domain_error(lignee_declaree, _), _))]) :- lignees_valides([lignee(x, [], 'j')]).
test(lignee_double, [throws(error(domain_error(lignees_uniques, _), _))]) :-
    lignees_valides([lignee(x, [a], 'j'), lignee(x, [b], 'j')]).

:- end_tests(independance).

:- begin_tests(statut).

tem(L, Nat, temoin(fr, grenier, c_grenier, L, Nat, p)).

% § 2.5 : deux témoins indépendants : validée
test(validee) :-
    lignees(L), tem(aat, derivee, T1), tem(wiktionnaire, derivee, T2),
    statut_assertion([T1, T2], L, S, P), S == validee_independamment, P == aat-wiktionnaire.
% WOLF et le Wiktionnaire s'accordent : dépendants, non validée (l'accord ne compte que pour un témoin)
test(dependants_non_valides) :-
    lignees(L), tem(wolf, automatique, T1), tem(wiktionnaire, derivee, T2),
    statut_assertion([T1, T2], L, S, P), S == temoins_dependants, P == aucune.
% un seul témoin
test(temoin_unique) :-
    lignees(L), tem(wolf, automatique, T1), statut_assertion([T1], L, S, _), S == temoin_unique.
% deux témoins de la même lignée (deux sens source du Wiktionnaire) : un seul témoin
test(meme_lignee_un_temoin) :-
    lignees(L), T1 = temoin(fr, g, c, wiktionnaire, derivee, p1), T2 = temoin(fr, g, c, wiktionnaire, derivee, p2),
    statut_assertion([T1, T2], L, S, _), S == temoin_unique.
% trois témoins dont deux indépendants : validée
test(trois_temoins) :-
    lignees(L), tem(wolf, automatique, T1), tem(wiktionnaire, derivee, T2), tem(iconclass, derivee, T3),
    statut_assertion([T1, T2, T3], L, S, P), S == validee_independamment, P == iconclass-wiktionnaire.
% le regroupement par assertion : deux concepts d'un même mot sont deux assertions
test(regroupement) :-
    lignees(L),
    assertions([temoin(fr, g, c1, aat, derivee, p), temoin(fr, g, c2, wiktionnaire, derivee, p), temoin(fr, g, c1, iconclass, derivee, p)],
               L, As),
    As = [assertion(fr, g, c1, validee_independamment, aat-iconclass, _), assertion(fr, g, c2, temoin_unique, aucune, _)].

:- end_tests(statut).

:- begin_tests(jugement_par_ressource).

% § 4 : un jugement d'accord a pour source une ressource nommée ; il est recevable et donne le statut attestee à la relation
test(jugement_ressource_atteste) :-
    J = jugement('jug:x', rel1, attestee, ressource('aat+wiktionnaire'), accord_independant_0_1, iconographie_fr, accord_0_1,
                 '2026-12-24', 'accord', []),
    statut_effectif(rel1, alignement_automatique(r)-wolf, [wordnet, thesaurus], iconographie_fr, [J], St-Et, _),
    St == attestee, Et == normal.
% sans jugement, la même relation reste proposée (qualifier sans retirer : l'absence d'accord ne rejette rien)
test(sans_jugement_proposee) :-
    statut_effectif(rel1, alignement_automatique(r)-wolf, [wordnet, thesaurus], iconographie_fr, [], St-_, _), St == proposee.

:- end_tests(jugement_par_ressource).

:- begin_tests(couche_iconclass).

% § 3.4 : un libellé à un seul terme ; la tête avant le contexte « ~ »
test(terme_simple) :- terme_unique('Lion', K), K == lion.
test(tete_avant_contexte) :- terme_unique('croix ~ instruments de la Passion', K), K == croix.
% une coordination, une énumération, une parenthèse ne sont pas un terme unique
test(coordination, [fail]) :- terme_unique('le Christ et l\'âme', _).
test(enumeration, [fail]) :- terme_unique('hommes, femmes', _).
test(parenthese, [fail]) :- terme_unique('animal (sauvage)', _).
test(coordination_en, [fail]) :- terme_unique('soldiers and civilians', _).

:- end_tests(couche_iconclass).
