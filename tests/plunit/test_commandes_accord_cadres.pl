:- encoding(utf8).
/*  Tests des deux commandes (outils/k/attester_accord.pl, outils/k/importer_cadres_verbaux.pl), de leurs gardes
    (outils/k/garde_sortie.pl) et des lignées déclarées (oedipamaas/k/configs/lignees_0_2.pl), écrits d'après
    docs/ATTESTATION_ACCORD.md (§ 2 à § 4, § 7) et docs/CADRES_VERBAUX.md (§ 1 à § 3). Les commandes sont chargées comme
    bibliothèques (sans lancer main) ; aucun fichier de données n'est lu, sauf le fichier des lignées du dépôt.  */
:- set_prolog_flag(attester_accord_bibliotheque, true).
:- set_prolog_flag(importer_cadres_bibliotheque, true).
:- use_module(library(plunit)).
:- use_module(library(assoc)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/lire_k', [lire_termes/3]).
:- use_module('../../outils/k/garde_sortie').
:- ensure_loaded('../../outils/k/attester_accord').
:- cadres_cmd:ensure_loaded('../../outils/k/importer_cadres_verbaux').     % module à part : main/0 et opt_ou/4 existent dans les deux

racine(R) :- source_file(racine(_), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).

lignees_du_depot(Ls) :-
    racine(R), directory_file_path(R, 'oedipamaas/k/configs/lignees_0_2.pl', F),
    lire_termes(F, lignees, Ts), include([T]>>(T = lignee(_, _, _)), Ts, Ls).
% independants/3 porte sur les noms de lignées ; un nom non déclaré ferait passer à tort les tests négatifs : on l'exige déclaré
declaree(Ls, L) :- memberchk(lignee(L, _, _), Ls).

% --- les lignées déclarées : la règle (§ 2.3) appliquée aux ressources -------------------------------------------------------
:- begin_tests(lignees_declarees).

test(valides) :- lignees_du_depot(Ls), lignees_valides(Ls).
% WOLF a été étendu par le graphe du Wiktionnaire : jamais indépendants
test(wolf_wiktionnaire_dependants) :-
    lignees_du_depot(Ls), declaree(Ls, wolf), declaree(Ls, wiktionnaire), \+ independants(wolf, wiktionnaire, Ls).
% Iconclass : dépendance à WOLF et au Wiktionnaire possible, donc comptée
test(iconclass_wolf_dependants) :-
    lignees_du_depot(Ls), declaree(Ls, iconclass), declaree(Ls, wolf), \+ independants(iconclass, wolf, Ls).
test(iconclass_wiktionnaire_dependants) :-
    lignees_du_depot(Ls), declaree(Ls, iconclass), declaree(Ls, wiktionnaire), \+ independants(iconclass, wiktionnaire, Ls).
test(aat_independant_des_trois) :-
    lignees_du_depot(Ls), forall(member(L, [wolf, wiktionnaire, iconclass]), ( declaree(Ls, L), independants(aat, L, Ls) )).
% les restrictions de VerbNet déclarent WordNet par précaution ; la valence de VerbNet non
test(restrictions_verbnet_dependent_de_wordnet) :-
    lignees_du_depot(Ls), declaree(Ls, restrictions_verbnet), declaree(Ls, cadres_wordnet), \+ independants(restrictions_verbnet, cadres_wordnet, Ls).
test(verbnet_independant_des_cadres_wordnet) :-
    lignees_du_depot(Ls), declaree(Ls, verbnet), declaree(Ls, cadres_wordnet), independants(verbnet, cadres_wordnet, Ls).
test(correspondance_depend_de_wordnet) :-
    lignees_du_depot(Ls), declaree(Ls, correspondance_verbnet_wordnet), declaree(Ls, cadres_wordnet), \+ independants(correspondance_verbnet_wordnet, cadres_wordnet, Ls).

:- end_tests(lignees_declarees).

% --- les gardes ------------------------------------------------------------------------------------------------------------------
:- begin_tests(gardes).

test(option_inconnue, [throws(error(domain_error(option_connue, '--ligne'), _))]) :-
    options_connues(['--sortie', '/tmp/x', '--ligne', f], ['--sortie', '--lignees']).
test(options_connues) :- options_connues(['--sortie', '/tmp/x', '--lignees', f], ['--sortie', '--lignees']).
test(argument_isole, [throws(error(domain_error(option_connue, f), _))]) :- options_connues([f], ['--sortie']).
test(sortie_egale_au_k, [throws(error(permission_error(ecrire, sortie_egale_au_k_lu, _), _))]) :-
    tmp_file(gk, D), make_directory(D), garde_sortie(D, [D], '/depot_inexistant').
test(sortie_contenant_un_k, [throws(error(permission_error(ecrire, sortie_contenant_un_k, _), _))]) :-
    tmp_file(gk, D), make_directory(D), directory_file_path(D, 'k.pl', F), open(F, write, S), close(S),
    garde_sortie(D, [], '/depot_inexistant').
test(sortie_dans_le_depot, [throws(error(permission_error(ecrire, sortie_dans_le_depot, _), _))]) :-
    racine(R), directory_file_path(R, 'sortie_de_test', D), garde_sortie(D, [], R).
test(sortie_permise) :- tmp_file(gk, D), garde_sortie(D, ['/ailleurs'], '/depot_inexistant').

:- end_tests(gardes).

% --- l'attestation : témoins, assertions, jugements (§ 2 à § 4) ---------------------------------------------------------------
monde :-
    retractall(user:wolf_(_, _, _)), retractall(user:dbe_(_, _, _)), retractall(user:dbt_(_, _, _, _)),
    retractall(user:dba_(_, _, _)), retractall(user:aat_(_, _, _)),
    % « grenier » : deux traductions d'un même sens du Wiktionnaire (convergence) ; WOLF le donne aussi
    assertz(user:dbe_(iri_grenier, e_grenier, grenier)),
    assertz(user:dbt_(iri_grenier, tr1, attic, [s1])), assertz(user:dbt_(iri_grenier, tr2, loft, [s1])),
    assertz(user:dba_(e_grenier, c_grenier)),
    assertz(user:wolf_(grenier, c_grenier, w_grenier)),
    % « horloge » : l'AAT (clock, monosémique) et WOLF : deux témoins indépendants
    assertz(user:aat_(aat_h, fr, horloge)), assertz(user:aat_(aat_h, en, clock)),
    assertz(user:wolf_(horloge, c_horloge, w_horloge)),
    % « montre » : une traduction sans sens lié est sa propre source ; l'AAT confirme ; aucune relation de K
    assertz(user:dbe_(iri_montre, e_montre, montre)), assertz(user:dbt_(iri_montre, tr3, pendule, [])),
    assertz(user:aat_(aat_p, fr, montre)), assertz(user:aat_(aat_p, en, pendule)),
    % « pierre » : un sens source dont deux traductions monosémiques visent deux concepts : divergence
    assertz(user:dbe_(iri_pierre, e_pierre, pierre)),
    assertz(user:dbt_(iri_pierre, tr4, clock, [s2])), assertz(user:dbt_(iri_pierre, tr5, pendule, [s2])).
inventaire(Inv) :- list_to_assoc([attic-[c_grenier, c_attique], loft-[c_grenier, c_loft], clock-[c_horloge], pendule-[c_pendule]], Inv).

calcul(Ts, Dv, As, Js) :-
    monde, inventaire(Inv), lignees_du_depot(Ls),
    once(user:temoins(Inv, [], Ts, Dv, _)), once(assertions(Ts, Ls, As)), once(user:jugements(As, lignees_test, '2026-12-24', Js)).

:- begin_tests(attestation_commande).

test(convergence_par_sens_source) :-
    calcul(Ts, _, _, _),
    memberchk(temoin(fr, grenier, c_grenier, wiktionnaire, derivee, preuve(wiktionnaire(iri_grenier, sens(s1)), convergence(_, _))), Ts).
test(traduction_sans_sens_source_propre) :-
    calcul(Ts, _, _, _), memberchk(temoin(fr, montre, c_pendule, wiktionnaire, derivee, preuve(wiktionnaire(iri_montre, traduction(tr3)), mono(pendule))), Ts).
test(temoin_aat) :- calcul(Ts, _, _, _), memberchk(temoin(fr, horloge, c_horloge, aat, derivee, preuve(aat(aat_h), mono(clock))), Ts).
test(divergence_sans_temoin) :-
    calcul(Ts, Dv, _, _), memberchk(divergence(wiktionnaire, pierre-wiktionnaire(iri_pierre, sens(s2)), [c_horloge, c_pendule]), Dv),
    \+ memberchk(temoin(fr, pierre, _, _, _, _), Ts).
test(wolf_wiktionnaire_dependants) :- calcul(_, _, As, _), memberchk(assertion(fr, grenier, c_grenier, temoins_dependants, _, _), As).
test(aat_wolf_valide) :- calcul(_, _, As, _), memberchk(assertion(fr, horloge, c_horloge, validee_independamment, aat-wolf, _), As).
% un jugement par relation de K qui porte l'assertion validée, source ressource('T1+T2'), lignées nommées dans la justification
test(jugement_par_relation_de_k) :-
    calcul(_, _, _, Js),
    findall(Sel, member(jugement(_, Sel, _, _, _, _, _, _, _, _), Js), Sels),
    Sels == [lexicalisation(wolf, w_horloge, c_horloge)],
    Js = [jugement(_, _, attestee, ressource('aat+wolf'), accord_independant_0_1, iconographie_fr, accord_0_1, '2026-12-24', J, [])],
    once(sub_atom(J, _, _, _, lignees_test)).
% validée (Wiktionnaire + AAT) sans relation dans K : aucun jugement, aucune connaissance créée
test(aucune_connaissance_creee) :-
    calcul(_, _, As, Js), memberchk(assertion(fr, montre, c_pendule, validee_independamment, _, _), As),
    \+ ( member(jugement(_, lexicalisation(_, _, c_pendule), _, _, _, _, _, _, _, _), Js) ).

:- end_tests(attestation_commande).

% --- l'import des cadres : membres, provenance (docs/CADRES_VERBAUX.md, § 1) -----------------------------------------------
membres(MA, Faits) :-
    retractall(cadres_cmd:fait_(_)),
    list_to_assoc(['admire%2:37:00::'-201777210, 'adore%2:37:00::'-201777210], Idx), list_to_assoc([(201777210-admire)-1], NM),
    cadres_cmd:membre(c, MA, 'c.xml', Idx, NM),
    findall(F, cadres_cmd:fait_(F), Faits).

:- begin_tests(import_cadres).

test(cle_trouvee_correspondance) :-
    membres([name=admire, wn='admire%2:37:00'], Fs),
    msort(Fs, S),
    S == [vn_appartenance(c, admire, prov([verbnet, levin], originale, 'c.xml')),
          vn_membre(c, admire, [sens(201777210, 1)], prov([verbnet, levin, wordnet30], correspondance(certaine), 'c.xml'))].
test(sans_cle) :-
    membres([name=adore, wn=''], Fs), msort(Fs, S),
    S == [vn_appartenance(c, adore, prov([verbnet, levin], originale, 'c.xml')), vn_membre(c, adore, aucune, prov([verbnet, levin], originale, 'c.xml'))].
% aucune clé trouvée : le membre garde son fait, la clé est rapportée
test(cle_introuvable_membre_garde) :-
    membres([name=babysit, wn='babysit%2:41:00'], Fs), msort(Fs, S),
    S == [cle_vn_non_trouvee(c, babysit, 'babysit%2:41:00::'), vn_appartenance(c, babysit, prov([verbnet, levin], originale, 'c.xml')),
          vn_membre(c, babysit, aucune, prov([verbnet, levin], originale, 'c.xml'))].
% une clé dont le lemme n'est pas dans le synset : rapportée, jamais élargie au synset entier
test(lemme_absent_du_synset) :-
    membres([name=adore, wn='adore%2:37:00'], Fs), msort(Fs, S),
    S == [cle_vn_non_trouvee(c, adore, 'adore%2:37:00::'), vn_appartenance(c, adore, prov([verbnet, levin], originale, 'c.xml')),
          vn_membre(c, adore, aucune, prov([verbnet, levin], originale, 'c.xml'))].
test(lignee_role) :-
    cadres_cmd:lignee_role(et([]), [verbnet, levin], [verbnet, levin, wordnet30], L1), L1 == [verbnet, levin],
    cadres_cmd:lignee_role(et([r(+, animate)]), [verbnet, levin], [verbnet, levin, wordnet30], L2), L2 == [verbnet, levin, wordnet30].

% l'appartenance : une seule lignée, celle de VerbNet, même quand le rattachement au sens dépend de WordNet ; clé de lemme commune
test(appartenance_lignee_unique) :-
    membres([name='Engage_in', wn=''], Fs),
    memberchk(vn_appartenance(c, 'engage in', prov(L, originale, 'c.xml')), Fs), L == [verbnet, levin].
:- end_tests(import_cadres).
