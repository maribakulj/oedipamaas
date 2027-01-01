:- encoding(utf8).
/*  Tests des deux commandes (outils/k/attester_accord.pl, outils/k/importer_cadres_verbaux.pl), de leurs gardes
    (outils/k/garde_sortie.pl) et des lignées déclarées (oedipamaas/k/configs/lignees_0_2.pl), écrits d'après
    docs/ATTESTATION_ACCORD.md (§ 2 à § 4, § 7) et docs/CADRES_VERBAUX.md (§ 1 à § 3). Les commandes sont chargées comme
    bibliothèques (sans lancer main) ; aucun fichier de données n'est lu, sauf le fichier des lignées du dépôt. La commande
    d'attestation entière est aussi lancée sur un petit K, un petit inventaire et de petits libellés écrits dans un dossier
    temporaire ; les deux lecteurs de sa provenance (oedipamaas/typage/) la relisent.  */
:- set_prolog_flag(attester_accord_bibliotheque, true).
:- set_prolog_flag(importer_cadres_bibliotheque, true).
:- use_module(library(plunit)).
:- use_module(library(assoc)).
:- use_module(library(lists)).
:- use_module(library(filesex)).
:- use_module('../../oedipamaas/k/accord').
:- use_module('../../oedipamaas/k/lire_k', [lire_termes/3]).
:- use_module('../../outils/k/garde_sortie').
:- use_module('../../outils/k/temoins_iconclass', [terme_unique/2]).
:- use_module(library(readutil)).
:- use_module('../../oedipamaas/k/flux', [empreinte_fichier/2]).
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
% un lien symbolique vers le dépôt est résolu : la sortie est refusée
test(lien_vers_le_depot, [throws(error(permission_error(ecrire, sortie_dans_le_depot, _), _)), cleanup(delete_file(L))]) :-
    racine(R), directory_file_path(R, docs, Docs), tmp_file(lien, L), link_file(Docs, L, symbolic),
    directory_file_path(L, zz, S), garde_sortie(S, [], '/depot_inexistant').
% un lien symbolique vers le K lu est résolu
test(lien_vers_le_k, [throws(error(permission_error(ecrire, sortie_egale_au_k_lu, _), _)), cleanup(delete_file(L))]) :-
    tmp_file(gk, D), make_directory(D), tmp_file(lien, L), link_file(D, L, symbolic), garde_sortie(L, [D], '/depot_inexistant').
% les deux commandes appellent les gardes, et les lignées par défaut de l'attestation sont lignees_0_2
test(attester_option_inconnue, [throws(error(domain_error(option_connue, '--ligne'), _))]) :-
    user:options(['--sortie', '/tmp/sortie_test_accord', '--ligne', f], _).
test(attester_sortie_dans_le_depot, [throws(error(permission_error(ecrire, sortie_dans_le_depot, _), _))]) :-
    racine(R), directory_file_path(R, zz_sortie, S), user:options(['--sortie', S], _).
test(attester_lignees_par_defaut) :-
    user:options(['--sortie', '/tmp/sortie_test_accord'], o(_, _, _, _, Lig, _)), sub_atom(Lig, _, _, 0, 'configs/lignees_0_2.pl').
test(importer_option_inconnue, [throws(error(domain_error(option_connue, '--verb'), _))]) :-
    cadres_cmd:options(['--sortie', '/tmp/sortie_test_cadres', '--verb', d], _, _, _, _, _, _).
test(importer_sortie_dans_le_depot, [throws(error(permission_error(ecrire, sortie_dans_le_depot, _), _))]) :-
    racine(R), directory_file_path(R, zz_sortie, S), cadres_cmd:options(['--sortie', S], _, _, _, _, _, _).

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

% la couche Iconclass : coordination et suffixe de rubrique écartés (docs/ATTESTATION_ACCORD.md, § 3)
test(iconclass_coordination_ecartee) :-
    forall(member(L, ['homme & femme', 'homme/femme', 'père et/ou mère', 'lion - tigre', 'brise-lames - HH - paysage idéal']),
           \+ terme_unique(L, _)).
test(iconclass_trait_d_union_garde) :- terme_unique('brise-lames', K), K \== ''.
% un écart entre versions est rapporté, jamais tranché ni compté comme contradiction (docs/ATTESTATION_ACCORD.md, § 2.6)
test(ecart_entre_versions) :-
    monde, inventaire(Inv), lignees_du_depot(Ls),
    once(user:temoins(Inv, [libelle_bilingue(n1, horloge, pendule)], Ts, _, _)), once(assertions(Ts, Ls, As)),
    user:ecarts_de_versions(As, Es), Es == [ecart_versions(fr, horloge, iconclass(n1), c_pendule, [c_horloge])].
test(pas_d_ecart_si_concept_valide) :-
    monde, inventaire(Inv), lignees_du_depot(Ls),
    once(user:temoins(Inv, [libelle_bilingue(n2, horloge, clock)], Ts, _, _)), once(assertions(Ts, Ls, As)),
    user:ecarts_de_versions(As, Es), Es == [].
:- end_tests(attestation_commande).

% --- la commande entière : sorties, écarts entre versions (docs/ATTESTATION_ACCORD.md, § 2.6, « Examen du 25/12 »), lecteurs ---
% Le petit monde de monde/0, écrit comme des fichiers (K, data.noun, libellés d'Iconclass), complété par les faits de chaque test.
synset(1, [attic, loft]).   % c_grenier
synset(2, [attic]).
synset(3, [loft]).
synset(4, [clock]).         % c_horloge
synset(5, [pendule]).       % c_pendule
synset(6, [dial]).
synset(7, [sundial]).
synset(8, [clepsydra]).
concept(N, C) :- format(atom(C), 'wn30:~|~`0t~d~8+-n', [N]).

% wolf(Mot, N) ; nom(E, Mot, N) : entrée française de DBnary alignée sur le synset N (0 : aucune) ;
% trad(E, Sens, Anglais) : une traduction (Sens = aucun : sans sens lié) ; aat(Id, TermeFr, TermeEn)
monde_de_base([ nom(e_grenier, grenier, 1), trad(e_grenier, s1, attic), trad(e_grenier, s1, loft), wolf(grenier, 1),
                aat(h, horloge, clock), wolf(horloge, 4),
                nom(e_montre, montre, 0), trad(e_montre, aucun, pendule), aat(p, montre, pendule),
                nom(e_pierre, pierre, 0), trad(e_pierre, s2, clock), trad(e_pierre, s2, pendule) ]).

prov_(Id, prov('f:essai', ligne(1), Id)).
terme_k(wolf(Mot, N), entree(wolf, v, Id, Mot, P, [categorie-n, concept-C])) :-
    concept(N, C), format(atom(Id), '~w/~w', [N, Mot]), prov_(Id, P).
terme_k(nom(E, Mot, _), entree(dbnary_fr, v, E, Mot, prov('f:essai', bloc(E), E), [categorie-noun, langue-fr])).
terme_k(nom(E, _, N), alignement(Id, dbnary_fr, v, E, wordnet30, '3.0', C, alignement_automatique(pivot_traduction_anglaise_0_1), proposee, [])) :-
    N > 0, concept(N, C), atom_concat('aln:', E, Id).
terme_k(trad(E, Sens, En), entree(dbnary_fr, v, Id, En, prov('f:essai', bloc(Id), Id), [langue-en, traduction_de-E|S])) :-
    format(atom(Id), '~w/~w/~w', [E, Sens, En]), ( Sens == aucun -> S = [] ; S = [sens-[Sens]] ).
terme_k(aat(Ca, Fr, En), entree(aat, v, Id, F, P, [langue-L, concepts-[Concept]])) :-
    atom_concat('aat:', Ca, Concept), member(L-F, [fr-Fr, en-En]), atomic_list_concat([Ca, F, L], '-', Id), prov_(Id, P).

ecrire_fichier(F, But) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), call(But, S), close(S)).
ecrire_k(Faits, S) :-
    forall(( member(Fait, Faits), terme_k(Fait, T) ), ( write_term(S, T, [quoted(true), ignore_ops(true)]), write(S, '.\n') )).
ecrire_data(S) :-
    forall(synset(N, Ls),
           ( length(Ls, NL), format(S, '~|~`0t~d~8+ 06 n ~|~`0t~16r~2+', [N, NL]),
             forall(member(L, Ls), format(S, ' ~w 0', [L])), format(S, ' 000 | essai~n', []) )).
ecrire_libelles(Libelles, L, S) :-
    forall(member(ic(N, Fr, En), Libelles), ( ( L == fr -> T = Fr ; T = En ), format(S, '~w|~w~n', [N, T]) )).

% lance la commande (options puis traitement) sur monde de base + Ajouts + Libelles ; Sortie : le dossier produit
lancer(Ajouts, Libelles, Sortie) :-
    tmp_file(accord_cmd, D),
    forall(member(Sd, [k, dict, 'ic/fr', 'ic/en']), ( directory_file_path(D, Sd, P), make_directory_path(P) )),
    monde_de_base(Base), append(Base, Ajouts, Faits),
    directory_file_path(D, 'k/k.pl', FK), ecrire_fichier(FK, ecrire_k(Faits)),
    directory_file_path(D, 'dict/data.noun', FD), ecrire_fichier(FD, ecrire_data),
    forall(member(L, [fr, en]),
           ( format(atom(Rel), 'ic/~w/txt_~w_0.txt', [L, L]), directory_file_path(D, Rel, FL),
             ecrire_fichier(FL, ecrire_libelles(Libelles, L)) )),
    maplist(directory_file_path(D), [k, dict, ic, sortie], [DK, DW, DI, Sortie]),
    user:options(['--sortie', Sortie, '--k', DK, '--wordnet', DW, '--iconclass', DI, '--date', '2026-12-25'], Opts),
    once(user:attester(Opts)).

termes_de(Dossier, Nom, Ts) :-
    directory_file_path(Dossier, Nom, F),
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_tout(S, Ts), close(S)).
lire_tout(S, Ts) :- read_term(S, T, []), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire_tout(S, R) ).

% les écarts de ecarts_versions.pl, concepts désignés par le numéro du synset
ecart(Mot, Notation, N, Ns, ecart_versions(fr, Mot, iconclass(Notation), C, Cs)) :- concept(N, C), maplist(concept, Ns, Cs).
compte_au_rapport(Sortie, N) :-
    directory_file_path(Sortie, 'rapport.txt', F), read_file_to_string(F, T, [encoding(utf8)]),
    format(string(L), '~nEcarts entre versions d une notation (rapportes, non des contradictions) : ~d~n', [N]),
    once(sub_string(T, _, _, _, L)).
% les écarts attendus : dans ecarts_versions.pl, comptés au rapport
ecarts_produits(Sortie, Attendus) :-
    termes_de(Sortie, 'ecarts_versions.pl', Es), assertion(Es == Attendus),
    length(Attendus, N), assertion(compte_au_rapport(Sortie, N)).

validees_attendues([ fr-horloge-C4, fr-montre-C5 ]) :- concept(4, C4), concept(5, C5).

% les deux lecteurs de la provenance, chargés à l'exécution : ils chargent library(yall), qui, présente à la compilation de ce
% fichier, compilerait les lambdas des tests voisins
charger_lecteurs :-
    racine(R),
    forall(member(M, [adaptateur_iconclass, verificateur_typage]),
           ( format(atom(Rel), 'oedipamaas/typage/~w', [M]), directory_file_path(R, Rel, F), use_module(F, []) )).

:- begin_tests(attestation_sorties).

% le libellé anglais détermine un concept absent des concepts validés du mot : un écart, et lui seul ; un libellé anglais qui
% donne le concept validé n'en fait pas
test(ecart_ecrit_et_compte) :-
    lancer([], [ic(n1, horloge, pendule), ic(n2, horloge, clock)], S),
    ecart(horloge, n1, 5, [4], E), ecarts_produits(S, [E]).

% sans écart : le fichier existe, sans fait, et le rapport dit 0
test(aucun_ecart_fichier_vide) :-
    lancer([], [ic(n2, horloge, clock)], S), ecarts_produits(S, []).

% le mot n'a aucun concept validé (grenier : témoins dépendants ; pierre : divergence) : aucun écart. Des concepts validés pour
% d'autres mots (montre) ne comptent pas
test(pas_d_ecart_sans_concept_valide) :-
    lancer([], [ic(n3, grenier, dial), ic(n4, pierre, dial)], S), ecarts_produits(S, []).

% seul le libellé anglais d'Iconclass fait un écart : un témoin de WOLF, du Wiktionnaire ou de l'AAT sur un concept non validé
% n'en fait aucun
test(seul_le_temoin_iconclass_fait_un_ecart) :-
    lancer([ wolf(horloge, 6),                                              % WOLF seul
             nom(e_horloge, horloge, 0), trad(e_horloge, s3, sundial),      % Wiktionnaire seul
             aat(h2, horloge, clepsydra) ],                                 % AAT seul
           [], S),
    % les trois témoins existent bien, et aucun de leurs concepts n'est validé
    termes_de(S, 'provenance_lexicale.pl', Ts),
    forall(member(N-L, [6-wolf, 7-wiktionnaire, 8-aat]),
           ( concept(N, C),
             assertion(memberchk(assertion(fr, horloge, C, temoin_unique, aucune, [temoin(_, _, _, L, _, _)]), Ts)) )),
    ecarts_produits(S, []).

% seuls les concepts VALIDÉS comptent : le concept du libellé, porté aussi par un témoin non validant (WOLF), reste un écart, et
% la liste citée ne contient que les concepts validés
test(seuls_les_concepts_valides_comptent) :-
    lancer([wolf(horloge, 6)], [ic(n5, horloge, dial)], S),
    ecart(horloge, n5, 6, [4], E), ecarts_produits(S, [E]).

% deux concepts validés pour le mot : le libellé qui en donne un n'est pas un écart ; celui qui en donne un troisième cite les deux
test(deux_concepts_valides) :-
    lancer([aat(p2, montre, sundial), wolf(montre, 7)], [ic(n6, montre, dial), ic(n7, montre, sundial)], S),
    ecart(montre, n6, 6, [5, 7], E), ecarts_produits(S, [E]).

% l'écart est celui d'une notation : deux notations, deux écarts
test(un_ecart_par_notation) :-
    lancer([], [ic(n1, horloge, pendule), ic(n8, horloge, pendule)], S),
    ecart(horloge, n1, 5, [4], E1), ecart(horloge, n8, 5, [4], E2), ecarts_produits(S, [E1, E2]).

% les écarts n'ont aucun effet sur les jugements ni sur les divergences : mêmes octets de jugements et mêmes divergences avec et
% sans les libellés qui les font
test(sans_effet_sur_jugements_et_divergences) :-
    Ajouts = [aat(p2, montre, sundial), wolf(montre, 7)],
    lancer(Ajouts, [], S0), lancer(Ajouts, [ic(n1, horloge, pendule), ic(n6, montre, dial)], S1),
    ecarts_produits(S0, []), termes_de(S1, 'ecarts_versions.pl', Es), assertion(length(Es, 2)),
    maplist([S, T]>>( directory_file_path(S, 'jugements_accord.pl', F), read_file_to_string(F, T, [encoding(utf8)]) ), [S0, S1], [J0, J1]),
    assertion(J0 == J1),
    maplist([S, Ds]>>( termes_de(S, 'provenance_lexicale.pl', Ts), findall(D, ( member(D, Ts), D = divergence(_, _, _) ), Ds) ), [S0, S1], [D0, D1]),
    assertion(D0 == D1), assertion(D0 = [divergence(wiktionnaire, pierre-_, _)]),
    % les jugements attendus : les relations des concepts validés, attestées ; aucune pour le concept d'un écart
    termes_de(S1, 'jugements_accord.pl', Js),
    findall(Sel-St, member(jugement(_, Sel, St, _, _, _, _, _, _, _), Js), Obtenus0), msort(Obtenus0, Obtenus),
    concept(4, C4), concept(7, C7), format(atom(Id4), '~w/~w', [4, horloge]), format(atom(Id7), '~w/~w', [7, montre]),
    msort([lexicalisation(wolf, Id4, C4)-attestee, lexicalisation(wolf, Id7, C7)-attestee], Attendus),
    assertion(Obtenus == Attendus).

% aller et retour : la provenance écrite par la commande est lue par ses deux lecteurs (étape 4), même quand il y a des écarts
test(provenance_lue_par_les_deux_lecteurs) :-
    lancer([], [ic(n1, horloge, pendule)], S),
    ecart(horloge, n1, 5, [4], E), ecarts_produits(S, [E]),
    directory_file_path(S, 'provenance_lexicale.pl', F),
    validees_attendues(Cles), charger_lecteurs,
    typage_adaptateur_iconclass:lire_attestation(F, att(Regle, Assoc)),
    assertion(Regle == accord_0_1), assoc_to_keys(Assoc, Ka), assertion(Ka == Cles),
    setup_call_cleanup(
        verificateur_typage:lire_attestation(F),
        ( findall(Kv, verificateur_typage:attestee_par(Kv, _), Kvs0), msort(Kvs0, Kvs),
          findall(R, verificateur_typage:regle_attestation(R), Rs) ),
        verificateur_typage:lire_attestation(aucune)),
    assertion(Kvs == Cles), assertion(Rs == [accord_0_1]).

% le fichier des écarts est inscrit au manifeste avec son empreinte
test(ecarts_au_manifeste) :-
    lancer([], [ic(n1, horloge, pendule)], S),
    termes_de(S, 'MANIFESTE.pl', Ts), memberchk(sorties(Fs), Ts),
    directory_file_path(S, 'ecarts_versions.pl', F), empreinte_fichier(F, H),
    assertion(memberchk(f(F, H), Fs)).

:- end_tests(attestation_sorties).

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
% classe/6 : un rôle restreint porte la lignée des restrictions, un rôle libre celle de VerbNet ; l'héritage aussi
test(roles_dans_classe) :-
    retractall(cadres_cmd:fait_(_)), list_to_assoc([], Vide),
    Restr = element('SELRESTRS', [], [element('SELRESTR', ['Value'='+', type=animate], [])]),
    cadres_cmd:classe(element('VNCLASS', ['ID'=c1], [element('THEMROLES', [], [element('THEMROLE', [type='Agent'], [Restr]),
                                                                            element('THEMROLE', [type='Theme'], [])]),
                                                   element('SUBCLASSES', [], [element('VNSUBCLASS', ['ID'='c1-1'], [])])]),
                      aucune, [], 'c1.xml', Vide, Vide),
    findall(C-R-L-N, cadres_cmd:fait_(vn_role(C, R, _, prov(L, N, _))), Rs0), msort(Rs0, Rs),
    Rs == [c1-'Agent'-[verbnet, levin, wordnet30]-originale, c1-'Theme'-[verbnet, levin]-originale,
           'c1-1'-'Agent'-[verbnet, levin, wordnet30]-derivee(heritage(c1)), 'c1-1'-'Theme'-[verbnet, levin]-derivee(heritage(c1))].
% l'import recopie en entier les deux licences en tête du fichier produit (R3), sur un monde miniature
test(licences_recopiees) :-
    tmp_file(mini, D), make_directory(D),
    maplist({D}/[Sd]>>(directory_file_path(D, Sd, P), make_directory(P)), [dict, prolog, vn, sortie]),
    ecrire(D, 'dict/verb.Framestext', "1 Something ----s\n"),
    ecrire(D, 'dict/index.sense', "admire%2:37:00:: 01777210 1 0\n"),
    ecrire(D, 'LICENSE', "WordNet Release 3.0\nTHIS SOFTWARE AND DATABASE IS PROVIDED \"AS IS\" AND PRINCETON\n"),
    ecrire(D, 'licence_vn.txt', "VerbNet 3.0 License\nTHIS SOFTWARE AND DATABASE IS PROVIDED \"AS IS\" AND THE UNIVERSITY\n"),
    ecrire(D, 'prolog/wn_fr.pl', "fr(201777210,0,1).\n"),
    ecrire(D, 'prolog/wn_s.pl', "s(201777210,1,'admire',v,1,0).\n"),
    ecrire(D, 'vn/a-1.xml', "<VNCLASS ID=\"a-1\"><MEMBERS><MEMBER name=\"admire\" wn=\"admire%2:37:00\"/></MEMBERS></VNCLASS>\n"),
    directory_file_path(D, dict, DW), directory_file_path(D, prolog, DP), directory_file_path(D, vn, DV),
    directory_file_path(D, 'licence_vn.txt', LV), directory_file_path(D, sortie, S),
    cadres_cmd:importer(S, DW, DP, DV, LV, '2026-12-24'),
    directory_file_path(S, 'cadres_verbaux.pl', F), read_file_to_string(F, T, [encoding(utf8)]),
    sub_string(T, _, _, _, "%   THIS SOFTWARE AND DATABASE IS PROVIDED \"AS IS\" AND THE UNIVERSITY"),
    sub_string(T, _, _, _, "%   THIS SOFTWARE AND DATABASE IS PROVIDED \"AS IS\" AND PRINCETON"),
    sub_string(T, _, _, _, "vn_appartenance('a-1',admire,"), !.
ecrire(D, Rel, Txt) :- directory_file_path(D, Rel, F), setup_call_cleanup(open(F, write, O, [encoding(utf8)]), write(O, Txt), close(O)).

test(lignee_role) :-
    cadres_cmd:lignee_role(et([]), [verbnet, levin], [verbnet, levin, wordnet30], L1), L1 == [verbnet, levin],
    cadres_cmd:lignee_role(et([r(+, animate)]), [verbnet, levin], [verbnet, levin, wordnet30], L2), L2 == [verbnet, levin, wordnet30].

% l'appartenance : une seule lignée, celle de VerbNet, même quand le rattachement au sens dépend de WordNet ; clé de lemme commune
test(appartenance_lignee_unique) :-
    membres([name='Engage_in', wn=''], Fs),
    memberchk(vn_appartenance(c, 'engage in', prov(L, originale, 'c.xml')), Fs), L == [verbnet, levin].
:- end_tests(import_cadres).
