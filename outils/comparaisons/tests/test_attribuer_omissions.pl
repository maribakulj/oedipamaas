/*  Les tests de l'attribution des omissions (outils/comparaisons/attribuer_omissions.pl ; docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md,
    § 0, § 2.7 et § 4.7). Les valeurs attendues viennent de ce texte (l'ordre des étapes et la règle « non attribué » sont normatifs),
    jamais des sorties de l'outil.

        swipl -g run_tests -t halt outils/comparaisons/tests/test_attribuer_omissions.pl

    Aucune base, aucune donnée du moteur : le K de test de tests/plunit (connaissances_essai : chaque mot désigne le type de même nom,
    une petite hiérarchie ; lion < félin < animal, homme < personne, « pomme » polysémique), un index de requêtes compilées écrit ici,
    des graphes écrits à la main, une analyse et une lecture du texte écrites ici (l'analyse d'un texte est un mot par jeton). Le moteur
    (noyau, codage) est le vrai : ce que les tests contrôlent est l'attribution, pas une règle du noyau.

    Les cas : au moins un par étape (compilation : 4 cas ; K ; lecteur ; noyau : 3 cas ; sélection : vue et délai), et les cas
    « non attribué » (texte introuvable, vue sans fichier, couple dans la vue, rejeu qui conclut, sous-requête incomplète, exception),
    plus l'ordre des étapes, le déterminisme (deux exécutions, même sortie, même ordre que l'entrée) et les chargeurs de fichiers.  */
:- use_module('../attribuer_omissions').
:- use_module('../../../tests/plunit/inv_nec_relations', [graphe_cas/2, ligne/6, installer_index/1, sauver_index/0, retablir_index/0,
                                                            k_de_test_fixe/1]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(json)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).
:- encoding(utf8).

:- set_test_options([output(on_failure)]).
:- dynamic requetes_index:requete_compilee/8.
:- dynamic graphe_du_texte/2.       % graphe_du_texte(Texte, Items) : ce que le « lecteur » d'essai rend

% ---------------------------------------------------------------------------------------------------------------------
% L'analyse et la lecture d'essai
% ---------------------------------------------------------------------------------------------------------------------

analyse_essai(Texte, _Langue, [phrase(Ms)]) :-
    split_string(Texte, " ", ".,", Ws0), exclude(==(""), Ws0, Ws),
    findall(mot(I, F, F, 'NOUN', [], 0, dep, 0, 0), ( nth1(I, Ws, W), atom_string(F, W) ), Ms).
lecteur_essai(Texte, _Langue, _Phrases, Fs) :-
    (   graphe_du_texte(Texte, Items) -> graphe_cas(Items, Fs)
    ;   throw(error(lecteur_d_essai_sans_graphe(Texte), _))
    ).
lecteur_en_erreur(_, _, _, _) :- throw(error(lecteur_en_panne, _)).

% ---------------------------------------------------------------------------------------------------------------------
% L'index de requêtes, le K et le contexte (une fois par suite)
% ---------------------------------------------------------------------------------------------------------------------

lion(type(v(x), lion)).
index_d_essai([
    % 'Y1' : un lion
    LY1, LY1n,
    % 'Y2' : deux hommes distincts
    LY2,
    % 'Y3' : un fruit (« pomme » est polysémique : une lecture supposée donne un code conditionnel)
    LY3,
    % 'Y4' : un tigre, un lion et un homme, ensemble : un seul des deux mots est dans le texte (étape K)
    LY4,
    % 'Y5' : un lion dont la compilation est partielle ; 'Y6' : refusée (non_prise_en_charge) ; 'Y7' : invalide
    LY5, LY6, LY7,
    % 'Y8' : une requête qui n'existe qu'en anglais
    LY8,
    % 'Y9' : un lion ou un homme (deux clauses) : la seconde est appuyée par K
    LY9,
    % 'Z1' : une requête mal formée pour le noyau (une variable en l'air : la sous-requête de l'unité lève une erreur)
    LZ1
  ]) :-
    lion(Li),
    ligne('Y1', fr, Li, Li, compilee, LY1), ligne('Y1', en, Li, Li, compilee, LY1n),
    ligne('Y2', fr, et([type(v(x), homme), type(v(y), homme), distincts(v(x), v(y))]), aucune, compilee, LY2),
    ligne('Y3', fr, type(v(x), fruit), aucune, compilee, LY3),
    ligne('Y4', fr, et([type(v(x), tigre), type(v(y), homme)]), aucune, compilee, LY4),
    ligne('Y5', fr, Li, aucune, partielle, LY5),
    ligne('Y6', fr, aucune, aucune, non_prise_en_charge, LY6),
    ligne('Y7', fr, aucune, aucune, invalide, LY7),
    ligne('Y8', en, Li, aucune, compilee, LY8),
    ligne('Y9', fr, ou([type(v(x), lion), type(v(x), homme)]), aucune, compilee, LY9),
    ligne('Z1', fr, et([type(v(x), lion), nombre(v(x), 2)]), aucune, compilee, LZ1).

% les textes du corpus d'essai (remplace tout texte déjà chargé)
installer_textes_apres_effacement :-
    retractall(attribuer_omissions:texte_source(_, _, _, _)),
    asserter_texte(fr, 1, positif, "un lion dort"),
    asserter_texte(fr, 2, positif, "un lion dort ici"),
    asserter_texte(fr, 3, positif, "un homme dort"),
    asserter_texte(fr, 4, positif, "une pomme"),
    asserter_texte(fr, 5, positif, "un lion et un homme"),
    asserter_texte(fr, 6, indetermine, "un lion dort"),
    asserter_texte(fr, 7, indetermine, "un homme dort"),
    asserter_texte(fr, 8, positif, "un lion dort").

:- dynamic fixture_prete/0.
% propre : retire ce que les tests précédents ont chargé des sorties du moteur (les textes et l'index restent)
propre :-
    retractall(attribuer_omissions:couple_sortie(_, _, _, _, _, _, _, _)), retractall(attribuer_omissions:texte_exclu(_, _, _, _, _, _)),
    retractall(attribuer_omissions:trace_visee(_, _, _, _, _, _)), retractall(attribuer_omissions:trace_autre(_, _, _, _, _)),
    retractall(attribuer_omissions:vue_fichier(_, _, _, _, _)), retractall(attribuer_omissions:appui_alt(_, _, _, _)),
    retractall(attribuer_omissions:cache_mots(_, _)), retractall(attribuer_omissions:cache_rejeu(_, _)),
    retractall(attribuer_omissions:memo_atteints(_, _, _, _)),
    installer_textes_apres_effacement.         % les textes aussi : aucun test ne dépend de ce qu'un autre a chargé

% k04/3 (tests/plunit/adaptation_04.pl) charge l'adaptateur par un chemin relatif à tests/plunit, résolu depuis le dossier courant : le test s'y place
:- prolog_load_context(directory, D), atom_concat(D, '/../../../tests/plunit', P), absolute_file_name(P, Abs), assertz(dossier_plunit(Abs)).
:- dynamic dossier_plunit/1, ancien_dossier/1.

installer :-
    working_directory(Ancien, Ancien), dossier_plunit(Dp), assertz(ancien_dossier(Ancien)), working_directory(_, Dp),
    sauver_index, index_d_essai(Ls), installer_index(Ls),
    retractall(graphe_du_texte(_, _)),
    assertz(graphe_du_texte("un lion dort", [entite(e0, lion, p_0)])),
    assertz(graphe_du_texte("un lion dort ici", [entite(e1, homme, p_1)])),          % le lecteur a lu « homme » pour « lion »
    assertz(graphe_du_texte("un homme dort", [entite(e1, homme, p_1)])),
    assertz(graphe_du_texte("une pomme", [entite(e6, pomme, p_6)])),
    assertz(graphe_du_texte("un lion et un homme", [entite(e0, lion, p_0), entite(e1, homme, p_1)])),
    attribuer_omissions:effacer_sorties,
    installer_textes_apres_effacement.
desinstaller :-
    retablir_index, attribuer_omissions:effacer_sorties,
    (   retract(ancien_dossier(D)) -> working_directory(_, D) ; true ).

contexte_d_essai(Ctx) :-
    k_de_test_fixe(K),
    contexte(K, [analyseur(analyse_essai), lecteur(lecteur_essai), enrichir(false), codage([k(K), normaliser(non)]), delai(120)], Ctx).

omission(F, T, N, Vue, _{langue: fr, fiche: F, type_de_texte: T, notation: N, vue: Vue}).

attribue(F, T, N, Vue, R) :-
    contexte_d_essai(Ctx), omission(F, T, N, Vue, Li), attribuer(Ctx, Li, R).

% ---------------------------------------------------------------------------------------------------------------------

:- begin_tests(attribuer_omissions, [setup(installer), cleanup(desinstaller)]).

% --- l'ordre normatif --------------------------------------------------------------------------------------------------

test(ordre_des_etapes_du_protocole, [setup(propre)]) :-
    etapes(Es), assertion(Es == [compilation, 'K', lecteur, noyau, selection]).

% --- 1. compilation -----------------------------------------------------------------------------------------------------

test(compilation_hors_u_k, [setup(propre)]) :-
    attribue(1, positif, 'X9', tout, R),
    assertion(R.etape == compilation), assertion(R.diagnostic.compilation.requete_trouvee == false),
    assertion(sub_string(R.motif, _, _, _, "hors U-K")).
test(compilation_requete_partielle, [setup(propre)]) :-
    attribue(1, positif, 'Y5', tout, R),
    assertion(R.etape == compilation),
    assertion(R.diagnostic.compilation.statut_compilation == partielle),
    assertion(R.diagnostic.compilation.requete_trouvee == true).
test(compilation_requete_refusee, [setup(propre)]) :-
    attribue(1, positif, 'Y6', tout, R),
    assertion(R.etape == compilation), assertion(R.diagnostic.compilation.statut_compilation == non_prise_en_charge).
test(compilation_requete_invalide, [setup(propre)]) :-
    attribue(1, positif, 'Y7', tout, R),
    assertion(R.etape == compilation), assertion(R.diagnostic.compilation.statut_compilation == invalide).
test(compilation_requete_absente_dans_la_langue_du_texte, [setup(propre)]) :-
    attribue(1, positif, 'Y8', tout, R),
    assertion(R.etape == compilation), assertion(R.diagnostic.compilation.requete_trouvee == false),
    assertion(R.diagnostic.compilation.langues_de_la_notation == [en]).

% --- hors U-tout : une catégorie à part, avant la compilation ---------------------------------------------------------------------

test(hors_univers_plus, [setup(propre)]) :-
    attribue(1, positif, 'Y1+Z', tout, R),
    assertion(R.etape == hors_univers), assertion(R.diagnostic.hors_univers == true), assertion(R.diagnostic.caractere == "+"),
    assertion(sub_string(R.motif, _, _, _, "hors U-tout")),
    assertion(\+ get_dict(compilation, R.diagnostic, _)).
test(hors_univers_parenthese, [setup(propre)]) :-
    attribue(1, positif, 'X9(ICHNEUMON-FLY)', tout, R),
    assertion(R.etape == hors_univers), assertion(R.diagnostic.caractere == "(").
test(hors_univers_avant_la_compilation_meme_avec_requete_et_couple_emis, [setup(propre)]) :-
    % une requête existe pour la notation, un couple est émis : la notation reste hors de l'univers de Q6 (§ 2.7)
    assertz(requetes_index:requete_compilee('Y1(+1)', fr, classe, et([type(v(x), lion)]), aucune, compilee, [], r)),
    asserter_couple(c(fr, 1, positif), 'Y1(+1)', conditionnel, exploratoire, false, 1),
    attribue(1, positif, 'Y1(+1)', tout, R),
    retractall(requetes_index:requete_compilee('Y1(+1)', _, _, _, _, _, _, _)),
    assertion(R.etape == hors_univers).
test(hors_univers_n_est_pas_comptee_en_compilation, [setup(propre)]) :-
    contexte_d_essai(Ctx),
    findall(Li, ( member(N, ['X9', 'X9+1', 'X9(1)']), omission(1, positif, N, tout, Li) ), Lis),
    attribuer_liste(Ctx, Lis, Rs),
    findall(E, ( member(R, Rs), E = R.etape ), Es),
    assertion(Es == [compilation, hors_univers, hors_univers]),
    comptes_d_attribution(Rs, C),
    assertion(C.repartition.compilation == 1), assertion(C.repartition.hors_univers == 2),
    assertion(C.hors_univers == 2), assertion(C.interrogees == 1), assertion(C.exceptions == 0).
test(categories_dans_l_ordre, [setup(propre)]) :-
    categories(Cs), assertion(Cs == [hors_univers, compilation, 'K', lecteur, noyau, selection, non_attribue]).

% un code CONCLU par le moteur malgré une requête « partielle » (codage:statut/10 le rend conditionnel) n'est pas une omission de
% compilation : le code n'est pas omis de O-tout, c'est la vue qui le retire (§ 4.7, point 5). Sans couple émis, la même omission
% est une omission de compilation. Les deux sont fixés ici (choix de lecture, à consigner).
test(couple_conclu_et_requete_partielle_est_une_selection, [setup(propre)]) :-
    asserter_couple(c(fr, 1, positif), 'Y5', conditionnel, exploratoire, false, 1),
    attribue(1, positif, 'Y5', c, R),
    assertion(R.etape == selection), assertion(R.diagnostic.compilation.statut_compilation == partielle),
    assertion(sub_string(R.motif, _, _, _, "retire par la vue c")).
test(requete_partielle_sans_couple_emis_est_une_compilation, [setup(propre)]) :-
    attribue(1, positif, 'Y5', c, R),
    assertion(R.etape == compilation), assertion(R.diagnostic.compilation.statut_compilation == partielle).

% --- 2. K ----------------------------------------------------------------------------------------------------------------

test(k_aucun_mot_du_texte_n_a_de_sens_aligne_sur_le_concept_requis, [setup(propre)]) :-
    % « un homme dort » : aucun mot ne mène à « lion »
    attribue(3, positif, 'Y1', tout, R),
    assertion(R.etape == 'K'), assertion(R.diagnostic.k.clauses_appuyees_par_k == 0),
    assertion(R.diagnostic.k.concepts_sans_appui =@= [_{categorie: n, type: lion}]).
test(k_une_conjonction_demande_tous_ses_atomes, [setup(propre)]) :-
    % « un lion et un homme » : « homme » appuie le type de Y4 ; « tigre » n'est dans aucun mot : la clause n'est pas appuyée par K
    attribue(5, positif, 'Y4', tout, R),
    assertion(R.etape == 'K'),
    assertion(R.diagnostic.k.appuis_lexicaux =@= [_{categorie: n, type: homme, mots: [homme]}]).
test(k_un_mot_plus_specifique_appuie_le_concept_par_la_hierarchie, [setup(propre)]) :-
    % « lion » est sous « felin » et « animal » (K:sous/2) : le texte appuie une requête sur « animal »
    contexte_d_essai(Ctx),
    attribuer_omissions:appuis_lexicaux(Ctx, fr, [lion, dort], n, animal, Ws),
    assertion(Ws == [lion]),
    attribuer_omissions:appuis_lexicaux(Ctx, fr, [lion, dort], n, tigre, Ws2),
    assertion(Ws2 == []).
test(k_la_premiere_etape_gagne_sur_les_suivantes, [setup(propre)]) :-
    % le texte 6 (indéterminé) est dans les exclus ; Y1 sur « un homme dort » reste une omission de K : K précède la sélection
    asserter_exclu(fr, 7, indetermine),
    attribue(7, indetermine, 'Y1', tout, R),
    assertion(R.etape == 'K').

% --- 3. lecteur ----------------------------------------------------------------------------------------------------------

test(lecteur_l_appui_existe_mais_la_representation_ne_porte_pas_l_entite, [setup(propre)]) :-
    % « un lion dort ici » : le mot « lion » est là, le lecteur a rendu « homme » : l'unité type(x, lion) n'est pas portée
    attribue(2, positif, 'Y1', tout, R),
    assertion(R.etape == lecteur),
    assertion(R.diagnostic.k.clauses_appuyees_par_k == 1),
    assertion(sub_string(R.motif, _, _, _, "lion")).
test(lecteur_seule_la_clause_appuyee_par_k_compte, [setup(propre)]) :-
    % Y9 = lion ou homme ; « un lion dort ici » : seule la clause « lion » est appuyée par K, et le lecteur n'a pas rendu de lion
    attribue(2, positif, 'Y9', tout, R),
    assertion(R.etape == lecteur), assertion(R.diagnostic.k.clauses == 2), assertion(R.diagnostic.k.clauses_appuyees_par_k == 1).
test(noyau_la_clause_appuyee_et_portee_suffit, [setup(propre)]) :-
    % « un homme dort » : la clause « homme » est appuyée et portée ; Y9 n'est pas conclue (etablissable) : noyau
    attribue(3, positif, 'Y9', tout, R),
    assertion(R.etape == noyau), assertion(R.diagnostic.k.clauses_appuyees_par_k == 1).
test(verdict_d_une_unite_jamais_au_jug, [setup(propre)]) :-
    attribuer_omissions:verdict_statut(inconnue, complet, V1), assertion(V1 == non_portee),
    attribuer_omissions:verdict_statut(inconnue, incomplet, V2), assertion(V2 = indecidable(_)),
    attribuer_omissions:verdict_statut(incomplet, incomplet, V3), assertion(V3 = indecidable(_)),
    attribuer_omissions:verdict_statut(ecartee, complet, V4), assertion(V4 == portee),
    attribuer_omissions:verdict_statut(etablie_sous_hypotheses, incomplet, V5), assertion(V5 == portee).

% --- 4. noyau ------------------------------------------------------------------------------------------------------------

test(noyau_representation_portee_mais_requete_non_concluante, [setup(propre)]) :-
    % deux hommes distincts, un seul homme dans le graphe : chaque unité est portée, la clause ne conclut pas
    attribue(3, positif, 'Y2', tout, R),
    assertion(R.etape == noyau),
    assertion(R.diagnostic.statut_codage_vise_rejeu.statut \== conditionnel),
    assertion(sub_string(R.motif, _, _, _, "aucune conclusion")).
test(noyau_statut_non_conclu_etablissable, [setup(propre)]) :-
    % un lion, sans hypothèse : la suffisante est établie, mais aucune famille n'est justifiée : etablissable, qui n'est pas conclu
    attribue(1, positif, 'Y1', tout, R),
    assertion(R.etape == noyau), assertion(R.diagnostic.statut_codage_vise_rejeu.statut == etablissable),
    assertion(sub_string(R.motif, _, _, _, "etablissable")).
test(noyau_le_statut_de_la_sortie_du_moteur_prime_sur_le_rejeu, [setup(propre)]) :-
    asserter_trace_visee(fr, 8, positif, 'Y1', sans_suffisante),
    attribue(8, positif, 'Y1', tout, R),
    assertion(R.etape == noyau),
    assertion(R.diagnostic.statut_codage_vise_sortie.visee.statut == sans_suffisante),
    assertion(sub_string(R.motif, _, _, _, "sans_suffisante")),
    assertion(sub_string(R.motif, _, _, _, "sortie_du_moteur")).

% --- 5. sélection --------------------------------------------------------------------------------------------------------

test(selection_conclu_mais_retire_par_la_vue, [setup(propre)]) :-
    asserter_couple(c(fr, 1, positif), 'Y1', conditionnel, exploratoire, false, 1),
    attribue(1, positif, 'Y1', c, R),
    assertion(R.etape == selection), assertion(sub_string(R.motif, _, _, _, "retire par la vue c")),
    assertion(R.diagnostic.couple_emis.classe_d_usage == exploratoire).
test(selection_la_vue_exploitable, [setup(propre)]) :-
    asserter_couple(c(fr, 1, positif), 'Y1', conditionnel, appui_lexical_direct, false, 1),
    attribue(1, positif, 'Y1', exploitable, R), assertion(R.etape == selection),
    attribue(1, positif, 'Y1', c, R2), assertion(R2.etape == non_attribue).
test(selection_une_vue_donnee_par_un_fichier, [setup(propre)]) :-
    asserter_couple(c(fr, 1, positif), 'Y1', conditionnel, appui_lexical_direct, false, 1),
    tmp_jsonl([_{langue: "fr", fiche: 9, type_de_texte: "positif", notation: "Y1"}], F),
    charger_vue(rang, F),
    attribue(1, positif, 'Y1', rang, R), assertion(R.etape == selection),
    delete_file(F).
test(selection_texte_interrompu_par_le_delai, [setup(propre)]) :-
    asserter_exclu(fr, 6, indetermine),
    attribue(6, indetermine, 'Y1', tout, R),
    assertion(R.etape == selection), assertion(sub_string(R.motif, _, _, _, "interrompu par le delai")),
    assertion(R.diagnostic.texte_exclu.statut == interrompu).
test(selection_delai_apres_compilation, [setup(propre)]) :-
    asserter_exclu(fr, 6, indetermine),
    attribue(6, indetermine, 'Y5', tout, R), assertion(R.etape == compilation).

% --- non attribué --------------------------------------------------------------------------------------------------------

test(non_attribue_texte_introuvable, [setup(propre)]) :-
    attribue(99, positif, 'Y1', tout, R),
    assertion(R.etape == non_attribue), assertion(sub_string(R.motif, _, _, _, "texte introuvable")).
test(non_attribue_vue_rang_sans_fichier, [setup(propre)]) :-
    attribuer_omissions:retractall(vue_fichier(rang, _, _, _, _)),
    asserter_couple(c(fr, 1, positif), 'Y1', conditionnel, exploratoire, false, 1),
    attribue(1, positif, 'Y1', rang, R),
    assertion(R.etape == non_attribue), assertion(sub_string(R.motif, _, _, _, "ne se calcule pas")).
test(non_attribue_couple_emis_dans_la_vue, [setup(propre)]) :-
    asserter_couple(c(fr, 1, positif), 'Y1', conditionnel, appui_lexical_direct, true, 1),
    attribue(1, positif, 'Y1', tout, R),
    assertion(R.etape == non_attribue), assertion(sub_string(R.motif, _, _, _, "couple_emis_dans_la_vue")).
test(non_attribue_le_rejeu_conclut_alors_que_la_sortie_ne_contient_pas_le_couple, [setup(propre)]) :-
    attribue(4, positif, 'Y3', tout, R),
    assertion(R.etape == non_attribue), assertion(sub_string(R.motif, _, _, _, "rejeu_conclut")),
    assertion(R.diagnostic.statut_codage_vise_rejeu.statut == conditionnel).
test(non_attribue_le_lecteur_est_en_panne_motif_explicite, [setup(propre)]) :-
    k_de_test_fixe(K),
    contexte(K, [analyseur(analyse_essai), lecteur(lecteur_en_erreur), enrichir(false), codage([k(K), normaliser(non)])], Ctx),
    omission(1, positif, 'Y1', tout, Li), attribuer(Ctx, Li, R),
    assertion(R.etape == non_attribue), assertion(sub_string(R.motif, _, _, _, "lecteur_en_panne")).
test(lecteur_la_relation_requise_n_est_pas_portee_nombre, [setup(propre)]) :-
    % Z1 : un lion et un nombre 2 : le graphe porte le lion, mais aucun nombre(x, 2) : l'unité du nombre n'est pas portée
    attribue(1, positif, 'Z1', tout, R),
    assertion(R.etape == lecteur), assertion(sub_string(R.motif, _, _, _, "nombre")).
test(une_ligne_mal_formee_est_une_erreur, [setup(propre)]) :-
    contexte_d_essai(Ctx),
    assertion(catch(attribuer(Ctx, _{langue: fr, fiche: 1, type_de_texte: positif, notation: 'Y1'}, _), error(existence_error(champ, vue), _), true)),
    assertion(catch(attribuer(Ctx, _{langue: de, fiche: 1, type_de_texte: positif, notation: 'Y1', vue: tout}, _), error(type_error(_, _), _), true)),
    assertion(catch(attribuer(Ctx, _{langue: fr, fiche: 1, type_de_texte: positif, notation: 'Y1', vue: inconnue}, _), error(domain_error(vue, inconnue), _), true)).
test(une_liste_vide_est_une_erreur, [setup(propre)]) :-
    contexte_d_essai(Ctx),
    assertion(catch(attribuer_liste(Ctx, [], _), error(domain_error(omissions_non_vides, []), _), true)).

% --- les exceptions : rangées avec leur motif, mais comptées, et une panne systémique n'est pas un résultat --------------------------------

resultat_exception(R) :-
    k_de_test_fixe(K),
    contexte(K, [analyseur(analyse_essai), lecteur(lecteur_en_erreur), enrichir(false), codage([k(K), normaliser(non)])], Ctx),
    omission(1, positif, 'Y1', tout, Li), attribuer(Ctx, Li, R).
resultat_ordinaire(R) :- attribue(3, positif, 'Y1', tout, R).             % K
resultat_hors_univers(R) :- attribue(1, positif, 'Y1+2', tout, R).

test(exception_comptee_avec_son_motif, [setup(propre)]) :-
    resultat_exception(Rx), resultat_ordinaire(Ro),
    assertion(Rx.etape == non_attribue),
    comptes_d_attribution([Rx, Ro], C),
    assertion(C.exceptions == 1), assertion(C.non_attribue == 1), assertion(C.interrogees == 2),
    assertion(C.motifs_d_exception.lecteur_en_panne == 1),
    verifier_exceptions(C).                                                 % la moitié exactement : pas une panne
test(un_non_attribue_ordinaire_n_est_pas_une_exception, [setup(propre)]) :-
    attribue(99, positif, 'Y1', tout, R), assertion(R.etape == non_attribue),
    comptes_d_attribution([R], C), assertion(C.exceptions == 0), verifier_exceptions(C).
test(toutes_les_omissions_en_exception_est_une_panne, [setup(propre)]) :-
    resultat_exception(R1), resultat_exception(R2),
    comptes_d_attribution([R1, R2], C),
    assertion(C.exceptions == 2),
    assertion(catch(verifier_exceptions(C), error(attribution_en_panne(2, 2, _), _), true)).
test(plus_de_la_moitie_en_exception_est_une_panne, [setup(propre)]) :-
    resultat_exception(R1), resultat_exception(R2), resultat_ordinaire(R3),
    comptes_d_attribution([R1, R2, R3], C),
    assertion(catch(verifier_exceptions(C), error(attribution_en_panne(2, 3, _), _), true)).
test(les_hors_univers_ne_comptent_pas_dans_le_denominateur, [setup(propre)]) :-
    resultat_exception(R1), resultat_hors_univers(R2), resultat_hors_univers(R3),
    comptes_d_attribution([R1, R2, R3], C),
    assertion(C.interrogees == 1),
    assertion(catch(verifier_exceptions(C), error(attribution_en_panne(1, 1, _), _), true)).
test(aucune_omission_interrogee_n_est_pas_une_panne, [setup(propre)]) :-
    resultat_hors_univers(R), comptes_d_attribution([R], C), assertion(C.interrogees == 0), verifier_exceptions(C).
test(le_message_de_panne_est_explicite, [setup(propre)]) :-
    once(phrase(prolog:message(error(attribution_en_panne(2, 2, c{lecteur_en_panne: 2}), _)), Lignes)),
    format(string(S), "~w", [Lignes]), assertion(sub_string(S, _, _, _, "attribution en panne")).

% --- le déterminisme et l'ordre ------------------------------------------------------------------------------------------

lignes_de_la_suite(Lis) :-
    findall(Li, ( member(F-T-N-V, [3-positif-'Y2'-tout, 1-positif-'X9'-tout, 2-positif-'Y1'-tout, 1-positif-'Y1'-tout, 3-positif-'Y1'-tout,
                                   99-positif-'Y1'-tout, 3-positif-'Y2'-c, 4-positif-'Y3'-tout]),
                  omission(F, T, N, V, Li) ), Lis).
test(deux_executions_donnent_la_meme_sortie_dans_l_ordre_de_l_entree, [setup(propre)]) :-
    contexte_d_essai(Ctx), lignes_de_la_suite(Lis),
    attribuer_liste(Ctx, Lis, R1), attribuer_liste(Ctx, Lis, R2),
    assertion(R1 =@= R2),
    findall(F-N, ( member(R, R1), F = R.fiche, N = R.notation ), Ordre),
    assertion(Ordre == [3-'Y2', 1-'X9', 2-'Y1', 1-'Y1', 3-'Y1', 99-'Y1', 3-'Y2', 4-'Y3']),
    findall(E, ( member(R, R1), E = R.etape ), Es),
    assertion(Es == [noyau, compilation, lecteur, noyau, 'K', non_attribue, noyau, non_attribue]).
test(la_sortie_json_est_deterministe_et_ecrivable, [setup(propre)]) :-
    contexte_d_essai(Ctx), lignes_de_la_suite(Lis),
    attribuer_liste(Ctx, Lis, R1), attribuer_liste(Ctx, Lis, R2),
    with_output_to(string(S1), forall(member(R, R1), ( json_write_dict(current_output, R, [width(0)]), nl ))),
    with_output_to(string(S2), forall(member(R, R2), ( json_write_dict(current_output, R, [width(0)]), nl ))),
    assertion(S1 == S2), assertion(sub_string(S1, _, _, _, "\"etape\":\"noyau\"")).

% --- les chargeurs --------------------------------------------------------------------------------------------------------

tmp_jsonl(Ds, F) :-
    tmp_file(attribuer_omissions, F0), atom_concat(F0, '.jsonl', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       forall(member(D, Ds), ( json_write_dict(S, D, [width(0)]), nl(S) )), close(S)).
asserter_exclu(L, F, T) :- attribuer_omissions:assertz(texte_exclu(L, F, T, interrompu, mur, codage)).
asserter_trace_visee(L, F, T, N, St) :- attribuer_omissions:assertz(trace_visee(L, F, T, N, St, null)).

test(chargeurs_couples_et_codage_preuves_et_exclus, [setup(propre)]) :-
    tmp_jsonl([_{langue: "fr", fiche: 5, type_de_texte: "positif", notation: "A1", statut: "conditionnel", classe_d_usage: "exploratoire",
                 exploitable: false, nombre_hypotheses: 2}], Fc),
    charger_couples(Fc),
    assertion(attribuer_omissions:couple_sortie(fr, 5, positif, 'A1', conditionnel, exploratoire, false, 2)),
    tmp_jsonl([_{langue: "fr", k: 5, g: "positif", notation: "A1", usage_erreur: null, v: _{statut: "absent", necessaire: null},
                 autres: [_{n: "B2", st: "etablissable"}], conditionnels: [], etablis: []}], Fp),
    charger_codage_preuves(Fp),
    assertion(attribuer_omissions:trace_visee(fr, 5, positif, 'A1', absent, null)),
    assertion(attribuer_omissions:trace_autre(fr, 5, positif, 'B2', etablissable)),
    tmp_file(exclus, Fx0), atom_concat(Fx0, '.json', Fx),
    setup_call_cleanup(open(Fx, write, S, [encoding(utf8)]),
                       json_write_dict(S, [_{langue: "fr", fiche: 42, type_de_texte: "indetermine", statut: "interrompu", interruption: "mur", phase: "codage"}], []),
                       close(S)),
    charger_exclus(Fx),
    assertion(attribuer_omissions:texte_exclu(fr, 42, indetermine, interrompu, mur, codage)),
    tmp_jsonl([_{langue: "fr", lt: "fr", cat: "n", w: "lion", t: "felin", alts: []}], Fa),
    charger_alternatives(Fa),
    assertion(attribuer_omissions:appui_alt(fr, n, lion, felin)),
    maplist(delete_file, [Fc, Fp, Fx, Fa]),
    % les sorties chargées par ce test ne servent pas aux autres
    retractall(attribuer_omissions:couple_sortie(fr, 5, _, _, _, _, _, _)),
    retractall(attribuer_omissions:trace_visee(fr, 5, _, _, _, _)), retractall(attribuer_omissions:trace_autre(fr, 5, _, _, _)),
    retractall(attribuer_omissions:texte_exclu(fr, 42, _, _, _, _)), retractall(attribuer_omissions:appui_alt(_, _, _, _)).
test(un_fichier_vide_ou_absent_est_une_erreur, [setup(propre)]) :-
    tmp_file(vide, F0), atom_concat(F0, '.jsonl', F), setup_call_cleanup(open(F, write, S), true, close(S)),
    assertion(catch(charger_couples(F), error(domain_error(fichier_non_vide, _), _), true)),
    delete_file(F),
    assertion(catch(charger_couples('/inexistant/couples.jsonl'), error(existence_error(file, _), _), true)),
    attribuer_omissions:effacer_sorties, installer_textes_apres_effacement.
test(un_champ_manquant_dans_un_couple_est_une_erreur_explicite, [setup(propre)]) :-
    tmp_jsonl([_{langue: "fr", fiche: 5}], F),
    assertion(catch(charger_couples(F), _, true)),
    delete_file(F).
test(charger_textes_ignore_un_texte_null, [setup(propre)]) :-
    tmp_file(textes, F0), atom_concat(F0, '.json', F),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                       json_write_dict(S, [_{k: 1, langue: "fr", notation: "A1", positif: "Un lion.", negatif: null, indetermine: null}], []),
                       close(S)),
    attribuer_omissions:effacer_sorties, charger_textes(F),
    assertion(attribuer_omissions:texte_source(fr, 1, positif, "Un lion.")),
    assertion(\+ attribuer_omissions:texte_source(fr, 1, negatif, _)),
    delete_file(F),
    installer_textes_apres_effacement.

:- end_tests(attribuer_omissions).
