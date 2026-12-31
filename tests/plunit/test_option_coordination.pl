:- encoding(utf8).
/*  L'option --coordination-classes (oedipamaas/socle/coordination_classes.pl), désactivée par défaut : sans elle, ni la règle, ni son
    entrée au registre, ni le paramètre d'empreinte. La règle elle-même est testée par test_coord_classes_spec.pl, avec l'option.
    Chaque groupe qui l'active la retire ensuite (retirer/0), pour que l'ordre des groupes ne compte pas.
    Le dernier groupe demande OEDIPAMAAS_BASE (libellés lus) ; sans elle, il est sauté, avec un message.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/coordination_classes', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module('../../oedipamaas/socle/empreinte_code', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- use_module(library(readutil)).

activer :- coordination_classes:activer_coordination_classes.
retirer :-
    set_prolog_flag(oedipamaas_coordination_classes, false),
    retractall(renforcement:regle_de_renforcement(coordination_de_classe, _, _)).

entrees(Es) :- findall(R-P-V, renforcement:regle_de_renforcement(R, P, V), Es).

:- begin_tests(option_desactivee_par_defaut).
test(drapeau_faux) :- assertion(\+ coordination_classes:coordination_classes_active).
test(registre_vide) :- entrees(Es), assertion(Es == []).
test(la_note_est_refusee_sans_l_option,
     [error(renforcement(regle_hors_registre(coordination_de_classe)), _)]) :-
    renforcement:controler_raisons([renforcee(coordination_de_classe)]).
test(parametres_inchanges, [nondet]) :-
    coordination_classes:parametres_de_coordination([sans_registre], Ps), assertion(Ps == [sans_registre]).
:- end_tests(option_desactivee_par_defaut).

:- begin_tests(option_activee, [setup(activer), cleanup(retirer)]).
test(drapeau_et_registre) :-
    assertion(coordination_classes:coordination_classes_active),
    entrees(Es),
    assertion(Es == [coordination_de_classe-'docs/preuves/COORDINATION_DE_CLASSE.md'-'docs/revues/COORDINATION_DE_CLASSE.md']),
    renforcement:controler_registre,
    renforcement:controler_raisons([renforcee(coordination_de_classe)]).
test(activer_deux_fois_ne_double_pas) :- activer, activer, entrees(Es), length(Es, K), assertion(K == 1).
test(parametre_ajoute) :-
    coordination_classes:parametres_de_coordination([sans_registre], Ps),
    assertion(Ps == [coordination_classes, sans_registre]).
:- end_tests(option_activee).

% --- L'empreinte : un produit construit avec l'option est refusé sans elle, et l'inverse -----------------------------

avec_empreinte(Params, But) :-
    tmp_file(option_coord, D), make_directory(D),
    setup_call_cleanup(
        ecrire(D, Params),
        call(But, D),
        delete_directory_and_contents(D)).
ecrire(D, Params) :-
    (   Params == aucune -> true
    ;   directory_file_path(D, 'definitions_index.code.empreinte', F),
        setup_call_cleanup(open(F, write, S, [encoding(utf8)]),
                           format(S, "~q.~n", [code_produit(2, definitions_index, a, b, [], [], Params)]), close(S))
    ).
controler(D) :- empreinte_code:controler_coordination_du_produit(D, definitions_index).
refuse(D) :-
    catch(( controler(D), Verdict = accepte ), error(domain_error(coordination_classes_du_produit(definitions_index), _), _),
          Verdict = refuse),
    assertion(Verdict == refuse).

:- begin_tests(option_empreinte, [cleanup(retirer)]).
test(sans_option_produit_sans_parametre) :- retirer, avec_empreinte([], controler).
test(sans_option_produit_sans_empreinte) :- retirer, avec_empreinte(aucune, controler).
test(sans_option_produit_avec_parametre) :- retirer, avec_empreinte([coordination_classes], refuse).
test(avec_option_produit_avec_parametre) :- activer, avec_empreinte([coordination_classes], controler).
test(avec_option_produit_sans_parametre) :- activer, avec_empreinte([], refuse).
test(avec_option_produit_sans_empreinte) :- activer, avec_empreinte(aucune, refuse).
test(le_texte_du_refus_nomme_l_option) :-
    empreinte_code:texte_du_refus('/b', [requetes_index-parametre(coordination_classes(false))], T),
    assertion(sub_string(T, _, _, _, "--coordination-classes")),
    assertion(\+ sub_string(T, _, _, _, "OEDIPAMAAS_NECESSAIRE_PALIERS")).
test(la_commande_de_reconstruction_porte_l_option_demandee) :-
    retirer,
    empreinte_code:texte_du_refus('/b', [requetes_index-registre_ajoute], T0),
    assertion(sub_string(T0, _, _, _, "reconstruire_chaine.pl /b (")),
    activer,
    empreinte_code:texte_du_refus('/b', [requetes_index-registre_ajoute], T1),
    assertion(sub_string(T1, _, _, _, "reconstruire_chaine.pl /b --coordination-classes (")).
:- end_tests(option_empreinte).

% --- Les options des commandes ---------------------------------------------------------------------------------------

racine(R) :- empreinte_code:racine_du_depot(R).
% un programme de outils/ lancé avec des arguments : son code de sortie et sa sortie d'erreur (les options sont lues avant toute charge)
lancer(Rel, Args, Code, Err) :-
    racine(R), directory_file_path(R, Rel, Prog),
    process_create(path(swipl), [Prog|Args], [stdout(null), stderr(pipe(S)), process(P)]),
    read_string(S, _, Err), close(S), process_wait(P, exit(Code)).

:- begin_tests(option_commandes).
test(la_commande_accepte_l_option) :-
    oedipamaas:analyser_argv(['--base', b, '--texte', t, '--coordination-classes'], O),
    assertion(get_dict('coordination-classes', O, true)).
test(la_commande_sans_l_option) :-
    oedipamaas:analyser_argv(['--base', b, '--texte', t], O), assertion(\+ get_dict('coordination-classes', O, _)).
test(refusee_avec_la_baseline, [throws(usage(_))]) :-
    oedipamaas:analyser_argv(['--base', b, '--texte', t, '--coordination-classes', '--raisonneur', 'historique-t1t2'], _).
test(sans_valeur, [throws(usage(_))]) :-
    oedipamaas:analyser_argv(['--base', b, '--texte', t, '--coordination-classes=oui'], _).
test(compiler_tout_refuse_une_option_inconnue) :-
    lancer('outils/requetes/compiler_tout.pl', ['/inexistant', '--coordination-classe'], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "--coordination-classes")).
test(compiler_definitions_refuse_une_option_inconnue) :-
    lancer('outils/definitions/compiler_definitions.pl', ['/inexistant', '--coordination-classe'], Code, Err),
    assertion(Code \== 0), assertion(sub_string(Err, _, _, _, "usage : compiler_definitions.pl")).
:- end_tests(option_commandes).

% --- Sur la base : la définition et la requête d'une coordination, sans puis avec l'option ---------------------------

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( directory_file_path(B, F, P), exists_file(P) )),
    directory_file_path(B, 'libelles_lus.pl', L), exists_file(L), !.
:- initialization(( base_disponible -> true
                  ; format(user_error, "AVERTISSEMENT test_option_coordination : OEDIPAMAAS_BASE absente ou incomplète ; le groupe sur la base est SAUTÉ.~n", []) )).

charger_la_base :-
    getenv('OEDIPAMAAS_BASE', B),
    oedipamaas:charger_base(B),
    forall(member(F, ['ressources.qlf', libelles_lus]), ( directory_file_path(B, F, P), load_files(P, []) )).

% 41B2 « hearth and stove » : la définition et la suffisante
lire(Exige, F, Statut, Raisons) :-
    abolish_all_tables,
    definitions:definition('41B2', en, def(_, Exige, _, _, _)),
    requetes_iconclass:compiler('41B2', en, compilation(_, _, _, requete(_, F), _, Statut, Raisons, _)).

:- begin_tests(option_sur_la_base, [condition(base_disponible), setup(charger_la_base), cleanup(retirer)]).
test(sans_puis_avec) :-
    retirer,
    lire(E0, F0, St0, Rs0),
    assertion(E0 = [un_de([_, _])]), assertion(F0 = ou([_, _])), assertion(\+ memberchk(renforcee(_), Rs0)),
    activer,
    lire(E1, F1, St1, Rs1),
    assertion(E1 = [un_de([_]), un_de([_])]), assertion(F1 = et([_, _])), assertion(memberchk(renforcee(coordination_de_classe), Rs1)),
    assertion(St1 == St0),
    retirer,
    lire(E2, F2, _, Rs2),
    assertion(E2-F2-Rs2 =@= E0-F0-Rs0).
:- end_tests(option_sur_la_base).
