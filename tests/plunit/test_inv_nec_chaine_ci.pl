/*  INV-NEC, niveau B (chaîne CI sur extraits) : l'invariant « la condition nécessaire compilée Q_n ne fonde ni réfutation ni exclusion d'une notation »
    sur les lignes à mot de fréquence des EXTRAITS REDISTRIBUABLES de tests/donnees_ci/ (docs/FONDEMENTS_SEMANTIQUES.md, § 2.8 ; docs/INTEGRATION_NOYAU.md, § 8).

    SPÉCIFICATION. B-1 : pour chacune des douze lignes (notation, langue) 11I3, 11I4, 11I51, 11P11, 23K (« usually » / « généralement ») et 31A5111
    (« possibly » / « peut-être »), en et fr, compiler en direct (requetes_iconclass:compiler/3). Si Qn = aucune, la ligne est comptée « vacue » et
    rapportée (pas d'échec). Sinon, construire les graphes génériques du § 4 (G⁺(C), G⁻_k, G⁰_k : inv_nec_relations.pl, graphes_generiques/4) et appliquer
    R-NI (contre Qn := aucune), R-SRC, R-VOC et R-JSON (aussi R-SS et R-IDX) sur les codes obtenus ; l'index est réduit à la ligne ; K est celui de la CI,
    d'usage `tests` (oedipamaas/k/configs/ci.pl). Au moins une ligne doit être non vacue ; sinon le test échoue (il ne prouverait rien). Aucune valeur attendue
    ne vient du moteur : seules les relations d'INV-NEC sont des oracles (on n'asserte rien sur le statut de Qs dans ces graphes).

    PRÉREQUIS (comme tests/test_chaine_ci.py). OEDIPAMAAS_CI_CHAINE=1 : la chaîne est voulue ; un prérequis absent est alors un ÉCHEC (OEDIPAMAAS_CI_BASE : la base de
    la CI, construite par outils/ci/construire_base_ci.sh ; le K de la CI est construit par le test, comme tests/plunit/test_k_ci.pl). Sans OEDIPAMAAS_CI_CHAINE=1,
    le niveau est SAUTÉ, avec un message sur la sortie d'erreur (jamais en silence). Le nom de ce fichier contient « chaine_ci » : le job « chaîne complète sur
    extraits » de .github/workflows/tests.yml (-k "donnees_ci or chaine_ci or test_k_ci") le lance déjà.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module(inv_nec_relations).
:- use_module(adaptation_04, [k04/3]).
:- use_module(connaissances_essai, []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(process)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- set_test_options([output(always)]).        % les comptes et les lignes vacues sont écrits sur la sortie d'erreur, même si les tests réussissent

:- dynamic requetes_index:requete_compilee/8.
:- dynamic base_chargee/0, k_charge/1.

% les douze lignes de la spécification (B-1)
ligne_b(N, L) :- member(N, ['11I3', '11I4', '11I51', '11P11', '23K', '31A5111']), member(L, [en, fr]).

% la chaîne est-elle voulue ? Sans OEDIPAMAAS_CI_CHAINE=1, le niveau est sauté, avec un message (jamais en silence)
chaine_voulue :-
    (   getenv('OEDIPAMAAS_CI_CHAINE', '1') -> true
    ;   format(user_error, "test_inv_nec_chaine_ci : SAUTÉ (OEDIPAMAAS_CI_CHAINE=1 absente : la chaîne complète sur extraits n'est pas voulue)~n", []), fail
    ).

racine(R) :- source_file(inv_nec:ligne(_, _, _, _, _, _), F), file_directory_name(F, D1), file_directory_name(D1, D2), file_directory_name(D2, R).
% F = <racine>/tests/plunit/inv_nec_relations.pl

% les prérequis : OEDIPAMAAS_CI_CHAINE=1 les rend obligatoires (une erreur, donc un échec du test, s'ils manquent)
preparer :-
    (   base_chargee -> true
    ;   (   getenv('OEDIPAMAAS_CI_BASE', Base), Base \== '', exists_file_in(Base, 'requetes_index.pl') -> true
        ;   throw(error(existence_error(variable_d_environnement, 'OEDIPAMAAS_CI_BASE (la base de la CI, outils/ci/construire_base_ci.sh) : OEDIPAMAAS_CI_CHAINE=1 la rend obligatoire'), _))
        ),
        forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']), ( exists_file_in(Base, F) -> true ; throw(error(existence_error(fichier_de_la_base, F), _)) )),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        use_module('../../oedipamaas/socle/requetes_iconclass'),
        charger_k_ci,
        assertz(base_chargee)
    ).
exists_file_in(Dir, F) :- directory_file_path(Dir, F, P), exists_file(P).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

% le K de la CI (extraits, usage `tests`) : construit comme dans test_k_ci.pl, depuis la racine du dépôt
charger_k_ci :-
    racine(R), directory_file_path(R, 'oedipamaas/k/construire.pl', Construire),
    tmp_file(inv_nec_k_ci, Dossier), make_directory_path(Dossier),
    process_create(path(swipl), [Construire, '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', Dossier],
                   [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
    read_string(O, _, _), read_string(E, _, Err), close(O), close(E),
    process_wait(Pid, Statut),
    (   Statut == exit(0) -> true ; throw(error(construction_de_k_ci_en_echec(Statut, Err), _)) ),
    connaissances_k:charger(Dossier),
    (   connaissances_k:usage(tests) -> true ; throw(error(k_de_la_ci_sans_usage_tests, _)) ),
    assertz(k_charge(connaissances_k)).

compilation_de(N, L, C) :- requetes_iconclass:compiler(N, L, C).

:- begin_tests(chaine_ci, [condition(chaine_voulue), setup(( preparer, sauver_index )), cleanup(retablir_index)]).

% B-1 : les douze lignes ; l'invariant sur les graphes génériques ; au moins une ligne non vacue
test(b1_les_douze_lignes_des_extraits_k_de_la_ci) :-
    k_charge(K), les_douze_lignes('B-1 (K de la CI, usage tests)', K).

% B-1 bis (en plus de la spécification) : les mêmes lignes compilées, le K de test des tests du noyau (chaque mot est son propre type), pour
% que Qn soit effectivement non satisfaite sur les graphes G⁻ (le K de la CI, aux mots polysémiques, laisse souvent Qn inconnue) : la puissance de B-1
test(b1_bis_les_douze_lignes_k_de_test) :-
    k_de_test_fixe_en_fr(K), les_douze_lignes('B-1 bis (K de test : mot = type)', K).

k_de_test_fixe_en_fr(K) :- k04(connaissances_essai, [en, fr], K).

les_douze_lignes(Titre, K) :-
    reinitialiser_annexes,
    findall(Resume-Vs,
            ( ligne_b(N, L), compilation_de(N, L, Comp), verifier_ligne(Comp, K, Resume, Vs) ),
            Rs),
    length(Rs, NbLignes), assertion(NbLignes == 12),
    foldl(ajouter, Rs, r(0, 0, 0, 0, 0, 0, 0), Total),
    ecrire_resume(Titre, Total),
    forall(member(resume(N, L, Etat, NbG, NbS, s(NC, NQ, NS, NR))-_, Rs),
           format(user_error, "  ~w ~w : ~w, ~d graphes (~d clauses sautées : genre/1), ~d codes, ~d à Qn non satisfaite, ~d dans le diagnostic, ~d suffisante_ecartee~n",
                  [N, L, Etat, NbG, NbS, NC, NQ, NS, NR])),
    % une ligne vacue est comptée et rapportée, jamais masquée ; au moins une ligne non vacue, sinon le test ne prouverait rien
    Total = r(_, Vacues, _, Graphes, _, _, _),
    ( Vacues < 12 -> true ; format(user_error, "~w : toutes les lignes sont vacues (Qn = aucune) : le test ne prouve rien~n", [Titre]), fail ),
    ( Graphes > 0 -> true ; format(user_error, "~w : aucun graphe générique n'a pu être construit : le test ne prouve rien~n", [Titre]), fail ),
    findall(V, ( member(_-Vs, Rs), member(V, Vs) ), Violations),
    sans_violation(Titre, Violations).
ajouter(R-_, A0, A) :- ajouter_resume(R, A0, A).

:- end_tests(chaine_ci).
