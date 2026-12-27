:- encoding(utf8).
/*  Conformité des optimisations P1, P3 et P6 (docs/mesures/OPTIMISATION_PISTES_2212.md, § 2.2 et § 4). Tests écrits par un autre
    que l'implémenteur, d'après la spécification ; les références (énumération des clés, refus attendus, modèle du contrôle de la
    chaîne) sont écrites ici, pas tirées du code testé.

      P1  l'index des clés de codage rend les mêmes solutions, dans le même ordre, que l'énumération d'origine : une clé par clause
          de la forme normale disjonctive de chaque requête, requête par requête (la suffisante avant la nécessaire) ; la clé est
          le nom (chaque nom du premier atome nom), sinon le mot du premier atome type, puis genre, évènement, propriété,
          relation, sinon « toujours » (en-tête de codage.pl, PLAN_V1 C5.3) ; pour toute clé et toute langue, absentes comprises,
          après reindexer ou un second indexer ;
      P3  après connaissances_k:charger/1 les termes de valider_db sont rendus (l'index hyper_ab reste) ; chaque refus du contrôle
          des termes lus (INV-C3 et ce dont il dépend : INV-K1, K3 à K6, INV-C3, X1, X2) est levé comme avant ; un second
          chargement ne garde rien du premier ;
      P6  le contrôle de la chaîne hache chaque fichier distinct une seule fois par contrôle, sans cache d'un contrôle à l'autre ;
          un fichier modifié entre deux contrôles est vu ; les refus index_perime sont inchangés.

    GÉNÉRATIF : graine fixe 20261223, ou OEDIPAMAAS_GRAINE_OPTIM ; un échec écrit la graine sur la sortie d'erreur.
    Les unités « sur la base réelle » demandent OEDIPAMAAS_BASE (une base compilée) : sans elle elles ne sont pas jouées, et le
    message le dit ; les autres ne lisent rien hors du dépôt (K construit depuis configs/ci.pl et tests/donnees_ci/).

    Lancement : cd tests/plunit && swipl -g run_tests -t halt test_optim_conformite.pl  */
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(pairs)).
:- use_module(library(random)).
:- use_module(library(assoc)).
:- use_module(library(ordsets)).
:- use_module(library(aggregate)).
:- use_module(library(filesex)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(crypto)).
:- use_module(library(prolog_wrap)).
:- use_module('../../oedipamaas/socle/codage').
:- use_module('../../oedipamaas/socle/empreinte_code').
:- use_module('../../oedipamaas/socle/oedipamaas', [controler_index_requetes/1]).
:- use_module('../../oedipamaas/k/connaissances_k', []).
:- use_module('../../oedipamaas/k/valider', []).
:- use_module('../../oedipamaas/k/format_k').
:- use_module('../../oedipamaas/k/lire_k').

:- dynamic requetes_index:requete_compilee/8.

graine(S) :- ( getenv('OEDIPAMAAS_GRAINE_OPTIM', A), atom_number(A, S0) -> S = S0 ; S = 20261223 ).

% =====================================================================================================================
% P1 : la référence
% =====================================================================================================================

% la forme normale disjonctive : liste de clauses, le premier conjoint varie le plus lentement
ref_dnf(et(Fs), Cs) :- !, ref_prod(Fs, Cs).
ref_dnf(ou(Fs), Cs) :- !, maplist(ref_dnf, Fs, Css), append(Css, Cs).
% la désignation relationnelle (docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md, § 8, Q-5) : la branche est une conjonction
ref_dnf(relationnelle(_, _, _, Fs), Cs) :- !, ref_prod(Fs, Cs).
ref_dnf(A, [[A]]).
ref_prod([], [[]]).
ref_prod([F|Fs], Cs) :-
    ref_dnf(F, A), ref_prod(Fs, B),
    findall(C, ( member(X, A), member(Y, B), append(X, Y, C) ), Cs).

% les clés d'une clause (liste d'atomes), dans l'ordre
ref_cles(Clause, Cles) :- memberchk_premier(nom(_, Ks), Clause), !, findall(nom(K), member(K, Ks), Cles).
ref_cles(Clause, [mot(T)]) :- mot_de_la_clause(Clause, T), !.
ref_cles(_, [toujours]).
memberchk_premier(M, L) :- member(M, L), !.
mot_de_la_clause(C, T) :- memberchk_premier(type(_, T), C), !.
mot_de_la_clause(C, T) :- memberchk_premier(genre(T), C), !.
mot_de_la_clause(C, T) :- memberchk_premier(evenement(_, T), C), !.
mot_de_la_clause(C, T) :- memberchk_premier(propriete(_, T), C), !.
mot_de_la_clause(C, T) :- memberchk_premier(relation(_, T, _), C), !.

% l'index attendu, depuis les clauses de requete_compilee/8 dans leur ordre
ref_index(Refs) :-
    findall(c(C, L, N),
            ( requetes_index:requete_compilee(N, L, _, Su, Ne, St, _, _), memberchk(St, [compilee, partielle]),
              member(requete(_, F), [Su, Ne]), ref_dnf(F, Cs), member(Cl, Cs), ref_cles(Cl, Ks), member(C, Ks) ),
            Refs).

vider_requetes :- retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)), codage:reindexer.
poser_entrees(Es) :-
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    forall(member(e(N, L, Su, Ne, St), Es),
           assertz(requetes_index:requete_compilee(N, L, classe, Su, Ne, St, [], f))),
    codage:reindexer.

% différentiel : la recherche Motif rend les mêmes solutions, dans le même ordre, que le filtrage de la référence
meme_recherche(Refs, c(C, L, N)) :-
    copy_term(c(C, L, N), M), findall(M, member(M, Refs), Attendu),
    findall(c(C, L, N), codage:cle(C, L, N), Obtenu),
    (   Attendu == Obtenu -> true
    ;   format(user_error, "motif ~q~n attendu ~q~n obtenu  ~q~n", [c(C, L, N), Attendu, Obtenu]), fail ).

motifs_possibles(Refs, Motifs) :-
    findall(K, member(c(K, _, _), Refs), Ks0), sort(Ks0, Presentes),
    Absentes = [mot(absent), nom(absent), mot(toujours), nom(toujours), toujours, mot(1000), mot('1000'), nom('PIERRE'),
                mot('PIERRE'), mot(''), nom(''), mot(lion), nom(lion), mot('Lion'), mot(f(x)), nom(_), mot(_), _],
    append(Presentes, Absentes, Cles),
    findall(c(C, L, _), ( member(C, Cles), member(L, [fr, en, de, xx, _]) ), Ms1),
    findall(c(C, _, 'N1'), member(C, Cles), Ms2),
    append([Ms1, Ms2, [c(_, _, _), c(_, fr, _)]], Motifs).

tout_motif_conforme(Refs) :- motifs_possibles(Refs, Ms), maplist(meme_recherche(Refs), Ms).

% --- le générateur ----------------------------------------------------------------------------------------------------
mot_au_hasard(W) :- random_member(W, [lion, tigre, toujours, nom, mot, 'chrétien', 'PIERRE', 1000, 117, '1000', 'Lion']).
nom_au_hasard(K) :- random_member(K, ['PIERRE', 'GOD', lion, toujours, 'Lion', '']).

atome_au_hasard(A) :-
    random_between(1, 8, I), mot_au_hasard(W),
    atome_(I, W, A).
atome_(1, W, type(v(x), W)).
atome_(2, W, genre(W)).
atome_(3, W, evenement(v(e), W)).
atome_(4, W, propriete(v(x), W)).
atome_(5, W, relation(v(x), W, v(y))).
atome_(6, _, nom(v(x), Ks)) :- random_between(1, 3, N), length(Ks, N), maplist(nom_au_hasard, Ks).
atome_(7, W, non(type(v(x), W))).
atome_(8, W, type(v(x), W)).

formule_au_hasard(Prof, F) :-
    random_between(1, 4, I),
    (   ( Prof =:= 0 ; I =< 2 ) -> atome_au_hasard(F)
    ;   random_between(1, 3, N), length(Fs, N), P1 is Prof - 1, maplist(formule_au_hasard(P1), Fs),
        ( I =:= 3 -> F = et(Fs) ; F = ou(Fs) )
    ).

condition_au_hasard(N, C) :- ( maybe(0.3) -> C = aucune ; formule_au_hasard(2, F), C = requete(N, F) ).
entree_au_hasard(e(N, L, Su, Ne, St)) :-
    random_member(N, ['N0', 'N1', 'N2', 'N3', 'N4']), random_member(L, [fr, en, de]),
    random_member(St, [compilee, compilee, partielle, refusee, non_prise_en_charge]),
    condition_au_hasard(N, Su), condition_au_hasard(N, Ne).
entrees_au_hasard(Es) :- random_between(1, 14, N), length(Es, N), maplist(entree_au_hasard, Es).

:- begin_tests(p1_index_des_cles, [cleanup(vider_requetes)]).

test(cas_dirige_positif_ordre_requete_suffisante_puis_necessaire) :-
    poser_entrees([ e('N2', fr, requete('N2', et([ou([type(v(x), lion), nom(v(y), ['B', 'A'])]), genre(tigre)])),
                      requete('N2', type(v(x), lion)), compilee),
                    e('N1', fr, requete('N1', type(v(x), lion)), aucune, partielle),
                    e('N0', en, aucune, requete('N0', ou([relation(v(x), sur, v(y)), propriete(v(x), rouge)])), compilee),
                    e('N9', fr, requete('N9', type(v(x), lion)), aucune, refusee) ]),
    ref_index(Refs),
    % écrit à la main depuis la spécification : la référence elle-même est contrôlée
    assertion(Refs == [c(mot(lion), fr, 'N2'), c(nom('B'), fr, 'N2'), c(nom('A'), fr, 'N2'), c(mot(lion), fr, 'N2'),
                       c(mot(lion), fr, 'N1'), c(mot(sur), en, 'N0'), c(mot(rouge), en, 'N0')]),
    findall(c(C, L, N), codage:cle(C, L, N), Obtenu), assertion(Obtenu == Refs),
    assertion(tout_motif_conforme(Refs)).

% une clé présente dans plusieurs langues : l'ordre entre langues est celui de l'index, non groupé par langue
test(cle_partagee_entre_langues_ordre_entrelace) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), lion)), aucune, compilee),
                    e('N1', en, requete('N1', type(v(x), lion)), aucune, compilee),
                    e('N2', fr, requete('N2', type(v(x), lion)), aucune, compilee) ]),
    findall(L-N, codage:cle(mot(lion), L, N), S), assertion(S == [fr-'N1', en-'N1', fr-'N2']),
    findall(N, codage:cle(mot(lion), fr, N), F), assertion(F == ['N1', 'N2']).

test(un_nom_et_un_mot_toujours_ne_sont_pas_la_cle_toujours) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), toujours)), aucune, compilee),
                    e('N2', fr, requete('N2', nom(v(x), [toujours])), aucune, compilee),
                    e('N3', fr, requete('N3', role(v(e), agent, v(x))), aucune, compilee) ]),
    findall(N, codage:cle(toujours, fr, N), T), assertion(T == ['N3']),
    findall(N, codage:cle(mot(toujours), fr, N), M), assertion(M == ['N1']),
    findall(N, codage:cle(nom(toujours), fr, N), No), assertion(No == ['N2']).

test(un_identifiant_entier_n_est_pas_un_atome_de_meme_texte) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), 1000)), aucune, compilee),
                    e('N2', fr, requete('N2', type(v(x), '1000')), aucune, compilee) ]),
    findall(N, codage:cle(mot(1000), fr, N), A), assertion(A == ['N1']),
    findall(N, codage:cle(mot('1000'), fr, N), B), assertion(B == ['N2']).

test(negatif_cles_et_langues_absentes_ou_mal_formees) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), lion)), aucune, compilee) ]),
    assertion(\+ codage:cle(mot(tigre), fr, _)), assertion(\+ codage:cle(mot(lion), de, _)),
    assertion(\+ codage:cle(nom(lion), fr, _)), assertion(\+ codage:cle(lion, fr, _)),
    assertion(\+ codage:cle(toujours, fr, _)), assertion(\+ codage:cle(mot(lion), fr, 'N2')),
    assertion(\+ codage:cle(mot(lion, tigre), fr, _)).

test(limite_index_vide_et_index_vide_apres_un_index_plein) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), lion)), aucune, compilee) ]),
    assertion(codage:cle(mot(lion), fr, 'N1')),
    poser_entrees([]),
    assertion(\+ codage:cle(_, _, _)),
    codage:indexer, assertion(\+ codage:cle(_, _, _)),
    codage:reindexer, assertion(\+ codage:cle(_, _, _)).

% un second indexer ne change rien (ni doublon, ni relecture des requêtes) ; reindexer relit
test(second_indexer_puis_reindexer) :-
    poser_entrees([ e('N1', fr, requete('N1', type(v(x), lion)), aucune, compilee) ]),
    codage:indexer, codage:indexer,
    findall(c(C, L, N), codage:cle(C, L, N), A), assertion(A == [c(mot(lion), fr, 'N1')]),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    assertz(requetes_index:requete_compilee('N2', fr, classe, requete('N2', type(v(x), tigre)), aucune, compilee, [], f)),
    codage:indexer,
    findall(c(C, L, N), codage:cle(C, L, N), B), assertion(B == A),
    codage:reindexer,
    findall(c(C, L, N), codage:cle(C, L, N), D), assertion(D == [c(mot(tigre), fr, 'N2')]),
    codage:reindexer,
    findall(c(C, L, N), codage:cle(C, L, N), E), assertion(E == D).

test(generatif_toute_cle_toute_langue) :-
    graine(S), set_random(seed(S)),
    forall(between(1, 150, I),
           (   entrees_au_hasard(Es), poser_entrees(Es), ref_index(Refs),
               findall(c(C, L, N), codage:cle(C, L, N), Tout),
               (   Tout == Refs, tout_motif_conforme(Refs) -> true
               ;   format(user_error, "graine ~w, itération ~w, entrées ~q~n attendu ~q~n obtenu ~q~n", [S, I, Es, Refs, Tout]), fail ),
               (   I mod 10 =:= 0
               ->  codage:reindexer, codage:indexer, findall(c(C, L, N), codage:cle(C, L, N), T2), assertion(T2 == Refs)
               ;   true )
           )).

:- end_tests(p1_index_des_cles).

% --- sur l'index réel -------------------------------------------------------------------------------------------------
base_reelle(Base, F) :-
    getenv('OEDIPAMAAS_BASE', Base0), Base0 \== '', Base = Base0,
    directory_file_path(Base, 'requetes_index.pl', F), exists_file(F).
base_disponible :-
    (   base_reelle(_, _) -> true
    ;   format(user_error, "test_optim_conformite : OEDIPAMAAS_BASE absente, unités sur la base réelle non jouées~n", []), fail ).

charger_index_reel :-
    base_reelle(_, F),
    retractall(requetes_index:requete_compilee(_, _, _, _, _, _, _, _)),
    setup_call_cleanup(open(F, read, St, [encoding(utf8)]), lire_requetes(St), close(St)),
    codage:reindexer.
lire_requetes(S) :-
    read_term(S, T, []),
    (   T == end_of_file -> true
    ;   ( T = requete_compilee(_, _, _, _, _, _, _, _) -> assertz(requetes_index:T) ; true ),
        lire_requetes(S) ).

meme_liste_par_cle(Groupes, C-L) :-
    get_assoc(C, Groupes, Cs),
    findall(N, member(c(C, L, N), Cs), Attendu),
    findall(N, codage:cle(C, L, N), Obtenu),
    (   Attendu == Obtenu -> true
    ;   format(user_error, "clé ~q ~w : attendu ~q obtenu ~q~n", [C, L, Attendu, Obtenu]), fail ).

:- begin_tests(p1_index_reel, [condition(base_disponible), setup(charger_index_reel), cleanup(vider_requetes)]).

test(tout_l_index_reel_dans_le_meme_ordre_et_echantillon_de_cles) :-
    ref_index(Refs),
    findall(c(C, L, N), codage:cle(C, L, N), Tout),
    length(Refs, NR), assertion(NR > 1000),
    assertion(Tout == Refs),
    findall(K-c(K, L, N), member(c(K, L, N), Refs), Ps), keysort(Ps, Ps1), group_pairs_by_key(Ps1, Gs),
    list_to_assoc(Gs, Groupes),
    findall(C-L, member(c(C, L, _), Refs), CLs0), sort(CLs0, CLs),
    graine(S), set_random(seed(S)), random_permutation(CLs, Melange),
    length(Ech, 400), ( append(Ech, _, Melange) -> true ; Ech = Melange ),
    (   maplist(meme_liste_par_cle(Groupes), Ech) -> true ; format(user_error, "graine ~w~n", [S]), fail ),
    % clés présentes dans les deux langues : l'ordre entre langues (motif sans langue)
    findall(C, ( member(C-fr, CLs), memberchk(C-en, CLs) ), Partagees0),
    length(Partagees0, NP), assertion(NP > 0),
    random_permutation(Partagees0, Partagees), length(EchP, 50), ( append(EchP, _, Partagees) -> true ; EchP = Partagees ),
    forall(member(C, EchP),
           (   get_assoc(C, Groupes, Cs), findall(L-N, member(c(C, L, N), Cs), A),
               findall(L-N, codage:cle(C, L, N), B), assertion(A == B) )),
    assertion(\+ codage:cle(mot('clé_absente_du_test'), _, _)),
    assertion(\+ codage:cle(nom('clé_absente_du_test'), fr, _)).

:- end_tests(p1_index_reel).

% =====================================================================================================================
% P3 : le chargement de K
% =====================================================================================================================

racine_depot(R) :- racine_du_depot(R).

:- dynamic k_ci_/1.
k_ci(K) :-
    (   k_ci_(K) -> true
    ;   tmp_file(k_optim, Tmp), make_directory_path(Tmp), directory_file_path(Tmp, k, K),
        racine_depot(R), directory_file_path(R, 'oedipamaas/k/construire.pl', P),
        process_create(path(swipl), [P, '--config', 'oedipamaas/k/configs/ci.pl', '--sortie', K],
                       [cwd(R), environment(['LC_ALL'='C.UTF-8']), stdout(pipe(O)), stderr(pipe(E)), process(Pid)]),
        read_string(O, _, _), read_string(E, _, Err), close(O), close(E), process_wait(Pid, St),
        ( St == exit(0) -> true ; throw(error(construction_de_k(St, Err), _)) ),
        assertz(k_ci_(K)),
        at_halt(catch(delete_directory_and_contents(Tmp), _, true))
    ).

termes_de(K, Ts) :- directory_file_path(K, 'k.pl', F), once(lire_termes(F, k, Ts)).

ecrire_tous(F, Ts) :-
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), forall(member(T, Ts), ecrire_terme(S, T)), close(S)).

sha_fichier(F, H) :- crypto_file_hash(F, H, [algorithm(sha256), encoding(octet)]).

% une copie du K avec d'autres termes, empreintes recalculées (l'altération est cohérente : seuls les invariants la refusent)
k_altere(Ts, Dossier) :- once(k_altere_(Ts, Dossier)).
k_altere_(Ts, Dossier) :-
    k_ci(K),
    tmp_file(k_alt, Dossier), make_directory_path(Dossier),
    at_halt(catch(delete_directory_and_contents(Dossier), _, true)),
    directory_file_path(Dossier, 'k.pl', FK), ecrire_tous(FK, Ts),
    sha_fichier(FK, Sha), size_file(FK, Oct),
    directory_file_path(K, 'manifeste.pl', FM0), lire_termes(FM0, manifeste, M0),
    append(Avant0, [empreinte_k(_)], M0),
    maplist(sortie_k(Sha, Oct), Avant0, Avant),
    empreinte_terme(Avant, H), append(Avant, [empreinte_k(H)], M),
    directory_file_path(Dossier, 'manifeste.pl', FM), ecrire_tous(FM, M),
    directory_file_path(K, 'violations.pl', V0), directory_file_path(Dossier, 'violations.pl', V), copy_file(V0, V).
sortie_k(Sha, Oct, T0, T) :- ( T0 = sortie('k.pl', _, _) -> T = sortie('k.pl', Sha, Oct) ; T = T0 ).

% le résultat du chargement : charge, ou le terme de l'erreur
charge(Dossier, R) :-
    catch(( connaissances_k:charger(Dossier) -> R = charge ; R = echec ), error(E, _), R = E).

% les clauses restantes de la base de contrôle, hors l'index hyper_ab
restes(Rs) :-
    findall(F/A-N,
            ( current_predicate(valider_db:F/A), F/A \== hyper_ab/3, functor(H, F, A),
              predicate_property(valider_db:H, number_of_clauses(N)), N > 0 ),
            Rs).
hyper(H) :- ( current_predicate(valider_db:hyper_ab/3) -> findall(A-B-R, valider_db:hyper_ab(A, B, R), H) ; H = [] ).
hyper_attendu(Ts, H) :- findall(A-B-R, member(relation(R, hyperonymie, [A, B], lecture, ressource_externe, _), Ts), H).

% la vue chargée par le module de K (ses tables), pour comparer deux chargements
vue_chargee(V) :-
    findall(P-Cs,
            ( member(P/A, [n_sens/4, n_concept/1, n_inclus/4, n_designe/3, n_exhd/2, n_alias/2, n_distincts/3, n_sans_appui/6,
                           n_qualif/3, n_hdoc/2, n_dist_ind/5, n_ambigue/3, n_retenu/5, n_exh/3, n_fond/2, n_lexique_partiel/1,
                           k_version/1, k_mode/1, k_usage/1, k_perimetre/1]),
              functor(H, P, A), findall(H, connaissances_k:H, Cs) ),
            V).

% --- les mutations : (nom, mutateur de termes, violation attendue) ; la violation attendue vient des règles INV (NOYAU_0_4 § 1.3,
% SPECIFICATION_K § 6) ------------------------------------------------------------------------------------------------
mutation(c3_appui_sur_une_relation_rejetee).
mutation(c3_appui_sans_qualification).
mutation(c3_jugement_effectif_absent).
mutation(c3_inclusion_sans_relation_d_hyperonymie).
mutation(c3_regle_de_passage_rejetee).
mutation(c3_postulat_nom_incoherent).
mutation(c3_mode_different_du_k_nomme).
mutation(c3_designation_d_un_individu_inconnu).
mutation(k1_fondement_absent).
mutation(k1_fondement_sans_fait).
mutation(k1_inclusion_incoherente_avec_les_statuts).
mutation(k3_noeud_et_mot_a_sens).
mutation(k4_mot_retenu_et_exhaustif).
mutation(k5_alias_et_distincts_certains).
mutation(k6_lexique_partiel_absent).
mutation(x1_exhaustivite_attestee_sur_un_membre_non_atteste).
mutation(x2_liste_declaree_differente).

prov_essai(prov('f:essai', rien, x)).
attestee_fo(attestee(prov_k([], []))).

remplacer(Ts0, T0, T, Ts) :- once(select(T0, Ts0, T, Ts)).

une_lexicalisation(Ts, C, Rel) :- member(lexicalisation_k(C, _, _, _, _, Rel, _), Ts), !.
une_inclusion_de_wordnet(Ts, A, B, Rel) :-
    member(inclusion_k(A, B, Regle, Rel, _), Ts), \+ sub_atom(Regle, 0, _, _, 'postulat:'), !.
mot_retenu_avec_non_atteste(Ts, L, Cat, Cle, Ids) :-
    member(mot_retenu_k(L, Cat, Cle, Att, Non), Ts), Non \== [],
    \+ member(lexicalisation_k(_, Cat, Cle, _, L, _, _), Ts), \+ member(ouvert_k(L, Cat, Cle, _, _, _), Ts), !,
    append(Att, Non, Tous), sort(Tous, Ids).

muter(c3_appui_sur_une_relation_rejetee, Ts0, Ts, violation('INV-C3', primaire, fait(lexicalisation_k, Rel), statut_effectif(rejetee, normal))) :-
    une_lexicalisation(Ts0, _, Rel),
    remplacer(Ts0, qualification(Rel, _, _, E, X), qualification(Rel, rejetee, normal, E, X), Ts).
muter(c3_appui_sans_qualification, Ts0, Ts, violation('INV-C3', primaire, fait(lexicalisation_k, Rel), sans_qualification)) :-
    une_lexicalisation(Ts0, _, Rel), selectchk(qualification(Rel, _, _, _, _), Ts0, Ts).
muter(c3_jugement_effectif_absent, Ts0, Ts, violation('INV-C3', primaire, fait(lexicalisation_k, Rel), jugement_effectif_inconnu(Id))) :-
    member(lexicalisation_k(_, _, _, _, _, Rel, _), Ts0), member(qualification(Rel, attestee, normal, [Id|_], _), Ts0),
    member(jugement(Id, _, _, _, _, _, _, _, _, _), Ts0), !,
    selectchk(jugement(Id, _, _, _, _, _, _, _, _, _), Ts0, Ts).
muter(c3_inclusion_sans_relation_d_hyperonymie, Ts0, Ts,
      violation('INV-C3', primaire, fait(inclusion_k, Rel), relation_de_l_espece_hyperonymie_attendue)) :-
    une_inclusion_de_wordnet(Ts0, _, _, Rel), selectchk(relation(Rel, hyperonymie, _, _, _, _), Ts0, Ts).
muter(c3_regle_de_passage_rejetee, Ts0, Ts, violation('INV-C3', primaire, fait(inclusion_k, _), regle_de_passage_non_attestee(Regle))) :-
    member(inclusion_k(_, _, Regle, _, _), Ts0), \+ sub_atom(Regle, 0, _, _, 'postulat:'), !,
    remplacer(Ts0, qualification(Regle, _, _, E, X), qualification(Regle, rejetee, normal, E, X), Ts).
muter(c3_postulat_nom_incoherent, Ts0, Ts, violation('INV-C3', primaire, fait(inclusion_k, Rel), nom_de_postulat_incoherent)) :-
    member(inclusion_k(A, B, P, Rel, Prov), Ts0), sub_atom(P, 0, _, _, 'postulat:'), !,
    Ts = [inclusion_k(A, B, 'postulat:fantome', Rel, Prov)|Ts0].
muter(c3_mode_different_du_k_nomme, Ts0, Ts, violation('INV-C3', primaire, mode(M), mode_different_du_k_nomme(M, complet))) :-
    memberchk(mode_k(M), Ts0),
    remplacer(Ts0, k_nomme(A, B, C, D, E, _), k_nomme(A, B, C, D, E, complet), Ts).
muter(c3_designation_d_un_individu_inconnu, Ts0, [designe_k(fr, 'Machin', 'ind:x', redaction),
                                                 fondement_k(designe(fr, 'Machin', 'ind:x'), F)|Ts0],
      violation('INV-C3', primaire, fait(designe_k, designe(fr, 'Machin', 'ind:x')), individu_non_declare)) :- attestee_fo(F).
muter(k1_fondement_absent, Ts0, Ts, violation('INV-K1', primaire, inclus(A, B), fondement_absent)) :-
    une_inclusion_de_wordnet(Ts0, A, B, _), selectchk(fondement_k(inclus(A, B), _), Ts0, Ts).
muter(k1_fondement_sans_fait, Ts0, [fondement_k(sens(fr, n, fantome_essai, c_essai), F)|Ts0],
      violation('INV-K1', primaire, sens(fr, n, fantome_essai, c_essai), fondement_sans_fait_visible)) :- attestee_fo(F).
% une seconde hyperonymie entre les mêmes concepts, rejetée : seule la lecture de l'index hyper_ab la voit (I5)
muter(k1_inclusion_incoherente_avec_les_statuts, Ts0,
      [relation('rel:essai_k1', hyperonymie, [A, B], lecture, ressource_externe, Pr),
       qualification('rel:essai_k1', rejetee, normal, [], [])|Ts0],
      violation('INV-K1', primaire, inclus(A, B), fondement_d_inclusion_incoherent_avec_les_statuts(_, _))) :-
    une_inclusion_de_wordnet(Ts0, A, B, _), prov_essai(Pr).
muter(k3_noeud_et_mot_a_sens, Ts0, [ouvert_k(fr, n, A, 'ouv:essai', x, Pr), fondement_k(sens(fr, n, A, ouvert('ouv:essai')), F)|Ts0],
      violation('INV-K3', primaire, A, noeud_et_mot_a_des_sens(fr, n))) :-
    une_inclusion_de_wordnet(Ts0, A, _, _), prov_essai(Pr), attestee_fo(F).
muter(k4_mot_retenu_et_exhaustif, Ts0, [exhaustif_k(L, Cat, Cle, relation('rel:essai_k4')),
                                        fondement_k(exhaustif(sens(L, Cat, Cle)), F)|Ts0],
      violation('INV-K4', primaire, Cle, mot_retenu_et(exhaustif_visible, L, Cat))) :-
    mot_retenu_avec_non_atteste(Ts0, L, Cat, Cle, _), attestee_fo(F).
muter(k5_alias_et_distincts_certains, Ts0, Plus, violation('INV-K5', primaire, distincts('ind:a', 'ind:b', redaction), _)) :-
    prov_essai(Pr), attestee_fo(F),
    Plus = [ relation('rel:essai_a', alias, ['ind:a', 'ind:b'], redaction, postulat_reference, Pr),
             relation('rel:essai_d', distinction, ['ind:a', 'ind:b'], redaction, postulat_reference, Pr),
             qualification('rel:essai_a', attestee, normal, [], []), qualification('rel:essai_d', attestee, normal, [], []),
             alias_k('ind:a', 'ind:b', redaction, 'rel:essai_a', Pr), distincts_k('ind:a', 'ind:b', redaction, 'rel:essai_d', Pr),
             fondement_k(alias('ind:a', 'ind:b'), F), fondement_k(distincts('ind:a', 'ind:b', redaction), F) | Ts0 ].
muter(k6_lexique_partiel_absent, Ts0, Ts, violation('INV-K6', primaire, lexique_partiel(fr), perimetre_restreint_sans_lexique_partiel)) :-
    selectchk(lexique_partiel_k(fr), Ts0, Ts).
muter(x1_exhaustivite_attestee_sur_un_membre_non_atteste, Ts0,
      [relation('rel:essai_x', exhaustivite, [L, Cat, Cle, Ids], redaction, postulat_reference, Pr),
       qualification('rel:essai_x', attestee, normal, [], [])|Ts0],
      violation('INV-X1', primaire, relation('rel:essai_x'), exhaustivite_attestee_sur_un_membre_non_atteste(L, Cat, Cle, _))) :-
    mot_retenu_avec_non_atteste(Ts0, L, Cat, Cle, Ids), prov_essai(Pr).
muter(x2_liste_declaree_differente, Ts0,
      [relation('rel:essai_y', exhaustivite, [L, Cat, Cle, ['wn30:00001740-n']], redaction, postulat_reference, Pr),
       qualification('rel:essai_y', proposee, normal, [], [])|Ts0],
      violation('INV-X2', primaire, relation('rel:essai_y'), liste_declaree_differente(L, Cat, Cle, _, _))) :-
    mot_retenu_avec_non_atteste(Ts0, L, Cat, Cle, _), prov_essai(Pr).

% le refus du chargeur est la première violation (ordre standard) du contrôle sur les termes, et la violation attendue en est
refus_attendu(Ts, Attendue, k_lecture(Regle, chargement(Obj), appui_refuse(Det))) :-
    valider:verifier_c3(Ts, Vs),
    assertion(subsumes_chk_un(Attendue, Vs)),
    Vs = [violation(Regle, _, Obj, Det)|_].
subsumes_chk_un(M, L) :- member(E, L), subsumes_term(M, E), !.

etat_propre(Ts) :-
    restes(Rs), assertion(Rs == []),
    hyper(H), hyper_attendu(Ts, He), assertion(H == He).

:- begin_tests(p3_chargement_de_k).

test(positif_apres_le_chargement_les_termes_sont_rendus_et_hyper_ab_reste) :-
    k_ci(K), termes_de(K, Ts),
    % avant, le même contrôle remplit la base (le test porte sur des clauses présentes)
    valider:charger_db(Ts), restes(Avant), assertion(Avant \== []), valider:liberer_db,
    assertion(charge(K, charge)),
    etat_propre(Ts), hyper(H), assertion(H \== []).

test(limite_valider_complet_rend_aussi_l_index) :-
    k_ci(K), termes_de(K, Ts),
    valider:valider(Ts, [], _),
    restes(R), assertion(R == []), hyper(H), assertion(H == []).

test(chaque_refus_est_leve_comme_avant, [forall(mutation(M))]) :-
    k_ci(K), termes_de(K, Ts0),
    assertion(muter(M, Ts0, _, _)),
    once(muter(M, Ts0, Ts, Attendue)),
    refus_attendu(Ts, Attendue, Attendu),
    k_altere(Ts, D),
    charge(D, R),
    assertion(R =@= Attendu).

% un refus après un chargement réussi laisse la base de contrôle propre pour le suivant ; le chargement sain qui suit un refus
% passe et ne garde rien du K refusé
test(un_refus_puis_un_chargement_sain_ne_gardent_rien) :-
    k_ci(K), termes_de(K, Ts0),
    assertion(charge(K, charge)), vue_chargee(V0),
    once(muter(k1_inclusion_incoherente_avec_les_statuts, Ts0, Ts, _)), k_altere(Ts, D),
    charge(D, R), assertion(R = k_lecture('INV-K1', _, _)),
    vue_chargee(V1), assertion(V1 == V0),                 % le K précédent reste en place après un refus
    assertion(charge(K, charge)), etat_propre(Ts0),
    vue_chargee(V2), assertion(V2 == V0).

% un second chargement d'un autre K (une relation d'hyperonymie de plus, d'une ressource non éditoriale : proposée, sans appui)
% ne garde rien du premier, puis retour au premier
test(un_second_chargement_ne_garde_rien_du_premier) :-
    k_ci(K), termes_de(K, Ts0),
    assertion(charge(K, charge)), vue_chargee(V0), hyper(H0),
    once(une_inclusion_de_wordnet(Ts0, A, B, _)), Pr = prov('f:wolf:wn-data-fra.tab', ligne(1), essai),
    X = relation('rel:essai_second', hyperonymie, [B, A], lecture, ressource_externe, Pr),
    Ts1 = [X, qualification('rel:essai_second', proposee, normal, [], []),
           sans_appui_k('rel:essai_second', hyperonymie, [B, A], proposee, normal, connaissance_non_attestee)|Ts0],
    k_altere(Ts1, D),
    charge(D, R1),
    (   R1 == charge
    ->  etat_propre(Ts1), hyper(H1), assertion(memberchk(B-A-'rel:essai_second', H1))
    ;   assertion(R1 == charge) ),
    assertion(charge(K, charge)), etat_propre(Ts0), hyper(H2), assertion(H2 == H0),
    vue_chargee(V2), assertion(V2 == V0).

% deux chargements de suite du même K : mêmes tables, pas de doublon
test(le_meme_k_deux_fois_de_suite_donne_les_memes_tables) :-
    k_ci(K), assertion(charge(K, charge)), vue_chargee(V1),
    assertion(charge(K, charge)), vue_chargee(V2), assertion(V1 == V2),
    termes_de(K, Ts), etat_propre(Ts).

% la vue reste recalculée après le contrôle : une vue amputée est refusée par le recalcul (pas par le contrôle des termes)
test(negatif_une_vue_amputee_est_toujours_refusee_par_le_recalcul) :-
    k_ci(K), termes_de(K, Ts0),
    once(( member(lexicalisation_k(C, Cat, Cle, _, L, _, _), Ts0) )),
    selectchk(lexicalisation_k(C, Cat, Cle, _, L, _, _), Ts0, Ts1),
    (   selectchk(fondement_k(sens(L, Cat, Cle, C), _), Ts1, Ts) -> true ; Ts = Ts1 ),
    k_altere(Ts, D), charge(D, R),
    assertion(R = k_lecture('INV-C3', chargement(vue_recalculee), _)).

test(generatif_combinaisons_de_mutations) :-
    k_ci(K), termes_de(K, Ts0),
    graine(S), set_random(seed(S)),
    findall(M, mutation(M), Ms),
    forall(between(1, 12, I),
           (   random_between(1, 3, N), random_permutation(Ms, P), length(Choix, N), append(Choix, _, P),
               foldl(appliquer_mutation, Choix, Ts0, Ts),
               valider:verifier_c3(Ts, [violation(Regle, _, Obj, Det)|_]),
               k_altere(Ts, D), charge(D, R),
               (   R =@= k_lecture(Regle, chargement(Obj), appui_refuse(Det)) -> true
               ;   format(user_error, "graine ~w, itération ~w, mutations ~w : ~q~n", [S, I, Choix, R]), fail ),
               assertion(charge(K, charge)), etat_propre(Ts0)
           )).
% une mutation qui ne s'applique plus après une autre est passée
appliquer_mutation(M, Ts0, Ts) :- ( once(muter(M, Ts0, Ts1, _)) -> Ts = Ts1 ; Ts = Ts0 ).

:- end_tests(p3_chargement_de_k).

% =====================================================================================================================
% P6 : le contrôle de la chaîne de la base
% =====================================================================================================================

:- dynamic hache/1.
:- meta_predicate hachages(0, -).
% hachages(Goal, Fichiers) : chaque fichier haché par crypto_file_hash/3 pendant Goal (le niveau le plus bas du hachage de
% fichier ; un hachage fait par un autre chemin que sha256_fichier/2 est compté aussi)
hachages(Goal, Fs) :-
    retractall(hache(_)),
    setup_call_cleanup(
        wrap_predicate(crypto:crypto_file_hash(F, _, _), compter_optim, W, (assertz(user:hache(F)), W)),
        once(Goal),
        unwrap_predicate(crypto:crypto_file_hash/3, compter_optim)),
    findall(F, retract(hache(F)), Fs).

% les fichiers d'une chaîne synthétique : r(Rel) sous la racine du code, b(Nom) dans la base. Deux fichiers de code de même nom
% dans des dossiers différents et un troisième de même nom dans la base : des fichiers distincts.
code_de(libelles_lus, ['commun.pl', 'x/commun.pl', 'a.pl']).
code_de(definitions_index, ['commun.pl', 'b.pl']).
code_de(requetes_index, ['commun.pl', 'x/commun.pl', 'c.pl']).
entrees_de(libelles_lus, ['commun.pl', 'iconclass.pl', 'wordnet.qlf']).
entrees_de(definitions_index, ['libelles_lus.pl', 'iconclass.pl', 'wordnet.qlf']).
entrees_de(requetes_index, ['definitions_index.pl', 'libelles_lus.pl', 'iconclass.pl', 'wordnet.qlf']).
fichiers_de_la_chaine([r('commun.pl'), r('x/commun.pl'), r('a.pl'), r('b.pl'), r('c.pl'), b('commun.pl'), b('iconclass.pl'),
                       b('wordnet.qlf'), b('libelles_lus.pl'), b('definitions_index.pl'), b('requetes_index.pl')]).

chemin_de(ch(B, _), b(N), F) :- directory_file_path(B, N, F).
chemin_de(ch(_, R), r(N), F) :- directory_file_path(R, N, F).

ecrire_texte(F, Texte) :-
    file_directory_name(F, D), make_directory_path(D),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), format(S, "~w", [Texte]), close(S)).
texte_initial(Id, T) :- term_to_atom(Id, A), atom_concat('% contenu de ', A, T).

nouvelle_chaine(ch(B, R)) :-
    tmp_file(opt_base, B), make_directory_path(B), tmp_file(opt_code, R), make_directory_path(R),
    at_halt(( catch(delete_directory_and_contents(B), _, true), catch(delete_directory_and_contents(R), _, true) )),
    fichiers_de_la_chaine(Fs), forall(member(Id, Fs), restaurer(ch(B, R), Id)),
    forall(member(P, [libelles_lus, definitions_index, requetes_index]), empreinte_de(ch(B, R), P)).
restaurer(Ch, Id) :- chemin_de(Ch, Id, F), texte_initial(Id, T), ecrire_texte(F, T).
modifier(Ch, Id) :- chemin_de(Ch, Id, F), texte_initial(Id, T0), atom_concat(T0, ' modifie', T), ecrire_texte(F, T).
supprimer(Ch, Id) :- chemin_de(Ch, Id, F), ( exists_file(F) -> delete_file(F) ; true ).

empreinte_de(ch(B, R), P) :-
    code_de(P, Rels), paires(ch(B, R), r, Rels, Fs),
    entrees_de(P, Ns), paires(ch(B, R), b, Ns, Es),
    ecrire_empreinte_produit(B, P, R, Fs, Es, []).
paires(Ch, G, Noms, Ps) :-
    findall(N-H, ( member(N, Noms), Id =.. [G, N], chemin_de(Ch, Id, F), sha_fichier(F, H) ), Ps0), msort(Ps0, Ps).

fichier_empreinte(ch(B, _), P, F) :- atom_concat(P, '.code.empreinte', N), directory_file_path(B, N, F).

% le modèle : etats(Fichier) parmi intact | modifie | absent, et des empreintes parmi presente | absente | illisible
etat(Etats, Id, E) :- ( memberchk(Id-E0, Etats) -> E = E0 ; E = intact ).

modele_maillon(Etats, Emp, P, Raisons) :-
    atom_concat(P, '.pl', Fp),
    (   etat(Etats, b(Fp), absent) -> Raisons = []
    ;   memberchk(P-absente, Emp) -> Raisons = [P-sans_empreinte_de_code]
    ;   memberchk(P-illisible, Emp) -> Raisons = [P-empreinte_illisible]
    ;   etat(Etats, b(Fp), modifie) -> Raisons = [P-produit_remplace]
    ;   code_de(P, Rels), entrees_de(P, Ns),
        findall(Rel-Et, ( member(Rel, Rels), etat(Etats, r(Rel), Et0), Et0 \== intact, Et = Et0 ), D1),
        findall(K-Et, ( member(N, Ns), etat(Etats, b(N), Et0), Et0 \== intact, Et = Et0, atom_concat('base:', N, K) ), D2),
        append(D1, D2, D0), sort(D0, D),
        ( D == [] -> Raisons = [] ; Raisons = [P-differences(D)] )
    ).
modele(Etats, Emp, M) :-
    maplist(modele_maillon(Etats, Emp), [libelles_lus, definitions_index, requetes_index], Ls), append(Ls, M).

appliquer_etats(_, []).
appliquer_etats(Ch, [Id-E|Es]) :- ( E == modifie -> modifier(Ch, Id) ; E == absent -> supprimer(Ch, Id) ; true ), appliquer_etats(Ch, Es).
appliquer_empreintes(_, []).
appliquer_empreintes(Ch, [P-E|Es]) :-
    fichier_empreinte(Ch, P, F),
    ( E == absente -> delete_file(F) ; ecrire_texte(F, 'ceci n\'est pas un terme.\n') ),
    appliquer_empreintes(Ch, Es).

fichiers_existants(Ch, Fs) :-
    fichiers_de_la_chaine(Ids), findall(F, ( member(Id, Ids), chemin_de(Ch, Id, F), exists_file(F) ), Fs).

% chaque fichier est haché au plus une fois ; tout fichier haché est un fichier de la chaîne
hachages_uniques(Ch, Fs) :-
    msort(Fs, Tries), sort(Fs, Distincts), assertion(Tries == Distincts),
    fichiers_existants(Ch, Existants0), sort(Existants0, Existants),
    assertion(ord_subset(Distincts, Existants)).

:- begin_tests(p6_controle_de_la_chaine).

test(positif_chaque_fichier_distinct_haché_une_seule_fois) :-
    nouvelle_chaine(Ch), Ch = ch(B, R),
    hachages(controler_chaine(B, R, M), Fs), assertion(M == []),
    fichiers_existants(Ch, E0), sort(E0, E), length(E, NE), assertion(NE == 11),
    msort(Fs, T), assertion(T == E).

% aucun cache : un second contrôle rehache tout
test(positif_aucun_hachage_retenu_d_un_controle_a_l_autre) :-
    nouvelle_chaine(ch(B, R)),
    hachages(controler_chaine(B, R, _), F1), hachages(controler_chaine(B, R, _), F2),
    hachages(controler_produit(B, R, libelles_lus, V), F3),
    length(F1, N1), length(F2, N2), length(F3, N3), assertion(N1 == 11), assertion(N2 == 11),
    assertion(V == ok), assertion(N3 == 7).

% un fichier modifié, puis restauré, puis supprimé, entre deux contrôles, est vu à chaque fois, pour chaque sorte de fichier :
% code commun, code de même nom dans un sous-dossier, entrée commune, entrée .qlf seule, produit de tête, produit médian
test(un_fichier_modifie_entre_deux_controles_est_vu,
     [forall(member(Id, [r('commun.pl'), r('x/commun.pl'), r('a.pl'), b('commun.pl'), b('iconclass.pl'), b('wordnet.qlf'),
                         b('libelles_lus.pl'), b('definitions_index.pl'), b('requetes_index.pl')]))]) :-
    nouvelle_chaine(Ch), Ch = ch(B, R),
    controler_chaine(B, R, M0), assertion(M0 == []),
    modifier(Ch, Id), controler_chaine(B, R, M1), modele([Id-modifie], [], A1), assertion(M1 == A1), assertion(M1 \== []),
    restaurer(Ch, Id), controler_chaine(B, R, M2), assertion(M2 == []),
    supprimer(Ch, Id), controler_chaine(B, R, M3), modele([Id-absent], [], A3), assertion(M3 == A3),
    restaurer(Ch, Id), controler_chaine(B, R, M4), assertion(M4 == []).

test(un_controle_isole_puis_la_chaine_voient_la_modification) :-
    nouvelle_chaine(Ch), Ch = ch(B, R),
    controler_produit(B, R, requetes_index, V0), assertion(V0 == ok),
    modifier(Ch, r('x/commun.pl')),
    controler_produit(B, R, requetes_index, V1), assertion(V1 == perime(differences(['x/commun.pl'-modifie]))),
    controler_chaine(B, R, M),
    assertion(M == [libelles_lus-differences(['x/commun.pl'-modifie]), requetes_index-differences(['x/commun.pl'-modifie])]).

% un fichier commun haché une seule fois est tout de même comparé à l'empreinte de CHAQUE maillon : après une reconstruction
% partielle (un seul maillon réempreint), seuls les autres sont périmés
test(chaque_maillon_juge_le_fichier_commun_sur_sa_propre_empreinte,
     [forall(member(Refait-Id, [libelles_lus-r('commun.pl'), definitions_index-r('commun.pl'), requetes_index-r('commun.pl'),
                                definitions_index-b('iconclass.pl'), requetes_index-b('wordnet.qlf')]))]) :-
    nouvelle_chaine(Ch), Ch = ch(B, R), modifier(Ch, Id), empreinte_de(Ch, Refait),
    ( Id = r(N) -> K = N ; Id = b(N), atom_concat('base:', N, K) ),
    findall(P-differences([K-modifie]),
            ( member(P, [libelles_lus, definitions_index, requetes_index]), P \== Refait ),
            Attendu),
    hachages(controler_chaine(B, R, M), Fs),
    % le produit d'un maillon réempreint n'a pas changé : les refus sont ceux des autres seuls
    assertion(M == Attendu), hachages_uniques(Ch, Fs).

% négatif : un refus reste un refus et le verdict ne dépend pas d'un contrôle antérieur ; limite : base vide
test(limite_base_sans_produit_et_refus_stables) :-
    nouvelle_chaine(Ch), Ch = ch(B, R),
    modifier(Ch, b('iconclass.pl')),
    controler_chaine(B, R, M1), controler_chaine(B, R, M2), assertion(M1 == M2), assertion(M1 \== []),
    forall(member(N, ['libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl']), supprimer(Ch, b(N))),
    hachages(controler_chaine(B, R, M3), Fs), assertion(M3 == []), assertion(Fs == []).

test(generatif_etats_aleatoires_modele_et_hachages) :-
    graine(S), set_random(seed(S)),
    forall(between(1, 80, I),
           (   nouvelle_chaine(Ch), Ch = ch(B, R),
               etats_au_hasard(Etats), empreintes_au_hasard(Emp),
               appliquer_etats(Ch, Etats), appliquer_empreintes(Ch, Emp),
               modele(Etats, Emp, Attendu),
               hachages(controler_chaine(B, R, M), Fs),
               (   M == Attendu -> true
               ;   format(user_error, "graine ~w, itération ~w, états ~q ~q~n attendu ~q~n obtenu ~q~n", [S, I, Etats, Emp, Attendu, M]),
                   fail ),
               hachages_uniques(Ch, Fs),
               % maillon par maillon (controler_produit/4, sans rien partager) : mêmes verdicts
               findall(P-Rs, ( member(P, [libelles_lus, definitions_index, requetes_index]),
                               atom_concat(P, '.pl', N), directory_file_path(B, N, F), exists_file(F),
                               controler_produit(B, R, P, perime(Rs)) ), Seuls),
               assertion(Seuls == M)
           )).
etats_au_hasard(Etats) :-
    fichiers_de_la_chaine(Ids),
    findall(Id-E, ( member(Id, Ids), random_between(1, 12, K), ( K =:= 1 -> E = modifie ; K =:= 2 -> E = absent ; fail ) ), Etats).
empreintes_au_hasard(Emp) :-
    findall(P-E, ( member(P, [libelles_lus, definitions_index, requetes_index]), random_between(1, 10, K),
                   ( K =:= 1 -> E = absente ; K =:= 2 -> E = illisible ; fail ) ), Emp).

:- end_tests(p6_controle_de_la_chaine).

% --- les refus index_perime par le point d'entrée de la commande -----------------------------------------------------
% la racine est celle du dépôt : le code empreint est réel (lu, jamais modifié) ; seuls la base et les empreintes sont écrites
base_synthetique(B, Sha) :-
    tmp_file(opt_perime, B), make_directory_path(B),
    at_halt(catch(delete_directory_and_contents(B), _, true)),
    racine_du_depot(R),
    forall(member(N, ['iconclass.pl', 'libelles_lus.pl', 'definitions_index.pl', 'requetes_index.pl']),
           ( directory_file_path(B, N, F), ecrire_texte(F, N) )),
    Code = ['oedipamaas/socle/codage.pl', 'oedipamaas/socle/empreinte_code.pl'],
    findall(Rel-H, ( member(Rel, Code), directory_file_path(R, Rel, F), sha_fichier(F, H) ), Fs0), msort(Fs0, Fs),
    forall(member(P-Es, [libelles_lus-['iconclass.pl'], definitions_index-['iconclass.pl', 'libelles_lus.pl'],
                         requetes_index-['definitions_index.pl', 'iconclass.pl', 'libelles_lus.pl']]),
           ( findall(N-H, ( member(N, Es), directory_file_path(B, N, F), sha_fichier(F, H) ), Es1),
             ( Sha == code_faux, P == requetes_index
             -> Fs1 = ['oedipamaas/socle/codage.pl'-'0000000000000000000000000000000000000000000000000000000000000000'|T],
                selectchk('oedipamaas/socle/codage.pl'-_, Fs, T)
             ;  Fs1 = Fs ),
             ecrire_empreinte_produit(B, P, R, Fs1, Es1, []) )).

sans_derogation(Goal) :-
    ( getenv('OEDIPAMAAS_INDEX_PERIME', V0) -> true ; V0 = '' ),
    setup_call_cleanup(setenv('OEDIPAMAAS_INDEX_PERIME', ''), Goal, setenv('OEDIPAMAAS_INDEX_PERIME', V0)).
avec_derogation(Goal) :-
    ( getenv('OEDIPAMAAS_INDEX_PERIME', V0) -> true ; V0 = '' ),
    setup_call_cleanup(setenv('OEDIPAMAAS_INDEX_PERIME', accepter), Goal, setenv('OEDIPAMAAS_INDEX_PERIME', V0)).

:- begin_tests(p6_refus_index_perime).

test(positif_une_base_a_jour_est_servie, [nondet]) :-
    base_synthetique(B, ok), sans_derogation(controler_index_requetes(B)),
    nb_getval(index_perime, M), assertion(M == aucun).

test(negatif_une_entree_modifiee_est_refusee_avec_les_maillons_nommes) :-
    base_synthetique(B, ok), sans_derogation(controler_index_requetes(B)),
    directory_file_path(B, 'iconclass.pl', F), ecrire_texte(F, 'autre'),
    sans_derogation(catch(( controler_index_requetes(B), E = servie ), error(E, _), true)),
    assertion(E = index_perime([libelles_lus-differences(['base:iconclass.pl'-modifie]),
                                definitions_index-differences(['base:iconclass.pl'-modifie]),
                                requetes_index-differences(['base:iconclass.pl'-modifie])], _)),
    E = index_perime(_, Texte), assertion(sub_atom(Texte, _, _, _, 'base:iconclass.pl')),
    % restauré : de nouveau servie (rien n'est gardé du refus)
    ecrire_texte(F, 'iconclass.pl'), sans_derogation(controler_index_requetes(B)).

test(negatif_un_fichier_de_code_different_est_refuse) :-
    base_synthetique(B, code_faux),
    sans_derogation(catch(( controler_index_requetes(B), E = servie ), error(E, _), true)),
    assertion(E = index_perime([requetes_index-differences(['oedipamaas/socle/codage.pl'-modifie])], _)).

test(limite_la_derogation_sert_et_marque) :-
    base_synthetique(B, code_faux),
    avec_derogation(controler_index_requetes(B)),
    nb_getval(index_perime, M), assertion(M \== aucun),
    assertion(sub_string(M, _, _, _, "codage.pl")),
    sans_derogation(catch(( controler_index_requetes(B), E = servie ), error(E, _), true)),
    assertion(E = index_perime(_, _)).

:- end_tests(p6_refus_index_perime).

% --- sur la base réelle ------------------------------------------------------------------------------------------------
% les fichiers que la chaîne de cette base doit hacher, d'après les empreintes (produits, code sous la racine, entrées)
% docs/CAMPAGNE_B_D1C.md, § 2 : le lexique des noms joints (noms_joints_index.pl) a son empreinte et « entre dans
% l'empreinte de la base (péremption, comme les autres index) » : il est contrôlé avant les trois maillons.
% Ancien attendu (avant D1c), gardé pour mémoire : [libelles_lus, definitions_index, requetes_index]
produits_controles([noms_joints_index, libelles_lus, definitions_index, requetes_index]).
fichiers_attendus(B, R, Fs) :-
    produits_controles(Ps),
    findall(F,
            ( member(P, Ps),
              atom_concat(P, '.pl', NP), directory_file_path(B, NP, Src), exists_file(Src),
              atom_concat(P, '.code.empreinte', NE), directory_file_path(B, NE, E), exists_file(E),
              read_term_from_file_(E, code_produit(2, _, _, _, Cs, Es, _)),
              (   F = Src
              ;   member(fichier(Rel, _), Cs), directory_file_path(R, Rel, F)
              ;   member(entree(N, _), Es), directory_file_path(B, N, F0),
                  ( exists_file(F0) -> F = F0 ; file_name_extension(Z, pl, F0), file_name_extension(Z, qlf, F) ) ),
              exists_file(F) ),
            Fs0),
    sort(Fs0, Fs).
read_term_from_file_(F, T) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), read_term(S, T, []), close(S)).

:- begin_tests(p6_base_reelle, [condition(base_disponible)]).

test(un_hachage_par_fichier_distinct_et_memes_verdicts) :-
    base_reelle(B, _), racine_du_depot(R),
    fichiers_attendus(B, R, Attendus),
    hachages(controler_chaine(B, R, M), Fs),
    msort(Fs, Tries), assertion(Tries == Attendus),
    % ancien attendu (avant D1c) : member(P, [libelles_lus, definitions_index, requetes_index]) (docs/CAMPAGNE_B_D1C.md, § 2)
    produits_controles(Ps),
    findall(P-Rs, ( member(P, Ps),
                    atom_concat(P, '.pl', N), directory_file_path(B, N, F), exists_file(F),
                    controler_produit(B, R, P, perime(Rs)) ), Seuls),
    assertion(Seuls == M),
    length(Attendus, NA), format(user_error, "base réelle : ~d fichiers distincts ; maillons périmés ~q~n", [NA, M]).

:- end_tests(p6_base_reelle).
