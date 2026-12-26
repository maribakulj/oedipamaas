/*  Lot 1 de la campagne B, correction D2, niveau « chaîne CI sur extraits » : I-D2-1 à I-D2-4 et le tableau d'exemples sur les notations des EXTRAITS
    REDISTRIBUABLES de tests/donnees_ci/ (la base de la CI, outils/ci/construire_base_ci.sh : ses libellés lus par UDPipe).

    SPÉCIFICATION. docs/CAMPAGNE_B_LOT1.md (v4), § 1 (I-D2-1 à I-D2-4, tableau d'exemples), § 5 (A2 : une notation sans nom entre parenthèses garde sa liste ; vérifié par
    verifier_definition/5 ; D-a) et § 6 (D-d : une forme de Kn au sens de D-a n'est jamais retirée : vérifié par verifier_definition/5, violation `D-a_D-d`) et § 7 (les mots de Kn sont séparés sur la ponctuation : `98B(BRUTUS, D.J.)4`
    garde DECIMUS JUNIUS BRUTUS ; v3 : ce test n'existait pas ; il est SAUTÉ, avec le message de plunit, si l'extrait ne contient pas la notation). D-c et les retraits expliqués exigent
    les libellés et les mots clés de la base : ils sont dans outils/base/controle_listes_d2.pl, pas ici). Les attendus viennent de ce texte :
    ni du code testé, ni de ses sorties. L'état « avant » est celui de `main` (ec1dec2b), figé dans tests/plunit/references/definitions_avant_lot1.pl.
    Les vérifications sont celles de outils/base/controle_listes_d2.pl (le même vérificateur, vérifier_definition/5), appliquées ici à toutes les définitions
    que les deux états calculent en direct (definitions:definition/3) sur la base de la CI ; hors CI, outils/base/controle_listes_d2.pl compare deux index
    complets (avant / après), ce qui couvre toute la base.

    VUE EN UNION (26/12, coordination de classe). Depuis la règle « un « et » d'un libellé de classe exige ses termes » (docs/preuves/COORDINATION_DE_CLASSE.md,
    § 1, R1 ; spécification v0.2, R1 et R7), une définition de classe ou de genre coordonnée par « et » a un groupe exigé par terme, et non plus un seul groupe
    d'alternatives. Ce changement de forme est voulu et n'est pas celui du lot D2 : les invariants I-D2-1 à I-D2-4, qui comparent au squelette d'avant le lot (une
    union), se vérifient sur la définition d'après RELUE EN UNION par l'accesseur que la spécification fixe (definitions:exigences_en_union/4, R7 : les têtes en
    union, comme avant le renforcement ; une incohérence y est une erreur). Il ne change que les classes et les genres coordonnés ; la forme conjonctive elle-même
    est l'objet de tests/plunit/test_coord_classes_spec.pl. L'état figé « avant » n'est pas modifié.

    PRÉREQUIS (comme tests/plunit/test_inv_nec_chaine_ci.pl). OEDIPAMAAS_CI_CHAINE=1 : la chaîne est voulue ; un prérequis absent est alors un ÉCHEC
    (OEDIPAMAAS_CI_BASE : la base de la CI). Sans OEDIPAMAAS_CI_CHAINE=1, le niveau est SAUTÉ, avec un message sur la sortie d'erreur (jamais en silence). Le nom
    de ce fichier contient « chaine_ci » : le job « chaîne complète sur extraits » de .github/workflows/tests.yml le lance.
    OEDIPAMAAS_LOT1_PREFIXE (facultatif, usage local) : ne contrôler que les notations dont le code commence par ce préfixe (par exemple 11H), pour
    essayer ce fichier sur une base intégrale sans attendre les 22 000 définitions.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('references/definitions_avant_lot1', []).
:- use_module('../../outils/base/controle_listes_d2', [verifier_definition/5]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- encoding(utf8).

:- set_test_options([output(always)]).
:- dynamic base_chargee/0, paire_def/4.

chaine_voulue :-
    (   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_lot1_noms_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)~n", []), fail
    ).

exists_file_in(Dir, F) :- directory_file_path(Dir, F, P), exists_file(P).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

preparer :-
    (   base_chargee -> true
    ;   (   getenv('OEDIPAMAAS_CI_BASE', Base), Base \== '', exists_file_in(Base, 'libelles_lus.pl') -> true
        ;   throw(error(existence_error(variable_d_environnement, 'OEDIPAMAAS_CI_BASE (la base de la CI, outils/ci/construire_base_ci.sh) : OEDIPAMAAS_CI_CHAINE=1 la rend obligatoire'), _))
        ),
        forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( exists_file_in(Base, F) -> true ; throw(error(existence_error(fichier_de_la_base, F), _)) )),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus]), charger_fichier(Base, F)),
        calculer_les_deux_etats,
        assertz(base_chargee)
    ).

prefixe_ok(N) :- ( getenv('OEDIPAMAAS_LOT1_PREFIXE', P), P \== '' -> sub_atom(N, 0, _, _, P) ; true ).

% les définitions de chaque notation des extraits, dans les deux états ; l'état d'après est aussi déclaré au vérificateur (héritage de la personne)
calculer_les_deux_etats :-
    retractall(paire_def(_, _, _, _)),
    findall(N, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), prefixe_ok(N) ), Ns),
    forall(( member(N, Ns), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _) ),
           (   resultat(definitions_avant_lot1, N, L, A), resultat(definitions, N, L, P),
               assertz(paire_def(N, L, A, P)),
               (   P = def(D) -> assertz(controle_listes_d2:ap_def(N, L, D)) ; true ) )).
resultat(Mod, N, L, R) :-
    (   catch(Mod:definition(N, L, D), E, ( R = erreur(E) )) -> ( var(R) -> R = def(D) ; true ) ; R = aucune ).

:- begin_tests(chaine_ci, [condition(chaine_voulue), setup(preparer)]).

% au moins une définition d'individu dans les extraits, sans quoi les tests suivants ne prouveraient rien
test(extraits_non_vides) :-
    findall(N-L, ( paire_def(N, L, def(def(individu, _, _, _, _)), _) ), Is), assertion(Is \== []),
    length(Is, K), format(user_error, "test_lot1_noms_chaine_ci : ~d définitions d'individu dans les extraits~n", [K]).

% l'état d'après ne lève aucune exception que l'état d'avant ne levait pas, et ne perd aucune définition
test(aucune_exception_nouvelle_aucune_perte) :-
    findall(N-L-R, ( paire_def(N, L, A, P), \+ A = erreur(_), P = erreur(R) ), Es), assertion(Es == []),
    findall(N-L, ( paire_def(N, L, def(_), P), P == aucune ), Ps), assertion(Ps == []).
test(pas_de_definition_nouvelle) :- findall(N-L, ( paire_def(N, L, aucune, def(_)) ), Ns), assertion(Ns == []).

% I-D2-1 à I-D2-4 sur toutes les définitions des extraits (vérificateur de outils/base/controle_listes_d2.pl), la définition d'après relue en union (voir l'en-tête)
test(invariants_i_d2_sur_les_extraits) :-
    findall(V, ( paire_def(N, L, def(D1), def(D2)), vue_en_union(N, L, D2, U2), controle_listes_d2:verifier_definition(N, L, D1, U2, Vs), member(V, Vs) ), Vios),
    aggregate_all(count, paire_def(_, _, def(_), def(_)), Compte), length(Vios, NV),
    format(user_error, "test_lot1_noms_chaine_ci : ~d définitions comparées, ~d violation(s)~n", [Compte, NV]),
    (   Vios == [] -> true ; forall(member(V, Vios), format(user_error, "violation : ~q~n", [V])), fail ).

% la relecture en union ne doit pas être vide de sens : les extraits contiennent des classes coordonnées par « et » (leur forme diffère de leur vue en union),
% et seules des classes et des genres sont dans ce cas
test(relecture_en_union_non_vide_et_bornee_aux_classes_et_genres) :-
    findall(T-N-L, ( paire_def(N, L, _, def(D)), D = def(T, _, _, _, _), vue_en_union(N, L, D, U), U \== D ), Rs),
    assertion(Rs \== []),
    findall(T, ( member(T-_-_, Rs), \+ memberchk(T, [classe, genre]) ), Autres), assertion(Autres == []),
    length(Rs, K), format(user_error, "test_lot1_noms_chaine_ci : ~d définitions coordonnées relues en union~n", [K]).

% le tableau d'exemples, sur les extraits (les lignes que les extraits contiennent) : FOURTEEN HOLY HELPERS, en et fr
test(quatorze_saints_auxiliaires_une_seule_cle) :-
    N = '11H(FOURTEEN HOLY HELPERS)',
    forall(member(L, [en, fr]),
           (   paire_def(N, L, def(def(_, Ex1, _, _, _)), def(def(_, Ex2, _, _, _))) ->
               listes(Ex1, [Av|_]), listes(Ex2, [Ap|_]), length(Av, NAv),
               assertion(Ap == ['FOURTEEN HOLY HELPERS']),
               assertion(Av \== Ap),                                    % précondition : la liste d'avant avait les noms des membres
               format(user_error, "~w ~w : ~d clés avant, après ~q~n", [N, L, NAv, Ap])
           ;   format(user_error, "~w ~w : absent des extraits (non contrôlé)~n", [N, L]), fail )).
listes(Ex, Ls) :- findall(Ks, sous_nom(Ex, Ks), Ls).
sous_nom(T, Ks) :- compound(T), T = nom(Ks), is_list(Ks).
sous_nom(T, Ks) :- compound(T), \+ T = nom(_), T =.. [_|As], member(A, As), sous_nom(A, Ks).
vue_en_union(N, L, def(T, Exige, C, Ct, Ms), def(T, Union, C, Ct, Ms)) :- definitions:exigences_en_union(N, L, def(T, Exige, C, Ct, Ms), Union).

:- end_tests(chaine_ci).

% v4 (§ 7) : le nom de notation « NOM, initiales » : « Decimus Junius Brutus » partage BRUTUS avec Kn (mots séparés sur la ponctuation, règle 2) : la clé reste, dans les deux langues,
% quand elle était dans la liste d'avant. Test conditionnel : SAUTÉ (plunit le compte comme sauté) quand les extraits ne contiennent pas la notation.
brutus_present :- preparer, paire_def('98B(BRUTUS, D.J.)4', _, def(_), def(_)), !.
:- begin_tests(chaine_ci_v4, [condition(chaine_voulue), setup(preparer)]).
test(brutus_decimus_junius_brutus_garde, [condition(brutus_present)]) :-
    N = '98B(BRUTUS, D.J.)4',
    findall(L, ( member(L, [en, fr]), paire_def(N, L, def(def(_, Ex1, _, _, _)), def(def(_, Ex2, _, _, _))),
                 listes(Ex1, [Av|_]), listes(Ex2, [Ap|_]),
                 assertion(memberchk('DECIMUS JUNIUS BRUTUS', Av)),         % précondition : la clé était dans la liste d'avant
                 assertion(memberchk('DECIMUS JUNIUS BRUTUS', Ap)), assertion(memberchk('BRUTUS, D.J.', Ap)),
                 format(user_error, "~w ~w : avant ~q, après ~q~n", [N, L, Av, Ap]) ), Ls),
    assertion(Ls == [en, fr]).                                              % les deux langues ont été contrôlées (pas de passage à vide)
listes(Ex, Ls) :- findall(Ks, sous_nom(Ex, Ks), Ls).
sous_nom(T, Ks) :- compound(T), T = nom(Ks), is_list(Ks).
sous_nom(T, Ks) :- compound(T), \+ T = nom(_), T =.. [_|As], member(A, As), sous_nom(A, Ks).
:- end_tests(chaine_ci_v4).
