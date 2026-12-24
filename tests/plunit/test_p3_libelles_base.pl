:- encoding(utf8).
/*  P3 (F-33 c) sur des libellés réels d'Iconclass : « la nouvelle suffisante implique l'ancienne ».

    Spécification : /home/user/donnees/etudes/p3_preposition_2412/SPEC_P3.md v0.1, § 1 (exemples 11D3112, 73E375,
    71R111) et § 3 (« Pour un libellé : la nouvelle suffisante implique l'ancienne, vérifié par inclusion.pl (K d30 en
    français, indetermine = échec) sur toute ligne dont la suffisante change »).

    L'ANCIENNE suffisante est compilée par le moteur de main (git archive fe573e06 oedipamaas), la NOUVELLE par le moteur
    courant, chacune dans un processus séparé, sur la même base. Le lot : les trois exemples de la spécification, et, par
    langue et par préposition (en : to, from, into ; fr : à), OEDIPAMAAS_CAS_P3_BASE libellés (défaut 8) de scène ou de
    classe qui ont un « obl » avec cette préposition, tirés avec la graine OEDIPAMAAS_GRAINE_P3 (défaut 20261224).

    La base : OEDIPAMAAS_BASE_P3, défaut /tmp/pr1_impl/base_avant ; absente (ou le commit fe573e06 absent), le groupe est
    sauté avec un avertissement.

    Hypothèses (la spécification ne les fixe pas) : K historique avec la convention d30 en français, sans convention en
    anglais ; inclusion sans normalisation (« aucune »).

    Lancer :  cd tests/plunit && LANG=C.UTF-8 swipl -g run_tests -t halt test_p3_libelles_base.pl  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/inclusion', []).
:- use_module('../../oedipamaas/socle/requetes').
:- use_module('../../oedipamaas/socle/definitions', []).
:- use_module('../../outils/noyau/choix_k').
:- use_module(donnees_p3/p3_analyses, [graine/1]).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(filesex)).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic ligne/5, pret/0, lot/2.

racine(R) :- dossier_des_tests(D), directory_file_path(D, '../..', R0), absolute_file_name(R0, R, [file_type(directory)]).
base(B) :- ( getenv('OEDIPAMAAS_BASE_P3', B) -> true ; B = '/tmp/pr1_impl/base_avant' ).

commit_present :-
    racine(R),
    process_create(path(git), ['-C', R, 'cat-file', '-e', 'fe573e06^{commit}'], [stderr(null), stdout(null), process(P)]),
    process_wait(P, exit(0)).

disponible :-
    base(B),
    (   forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf', 'libelles_lus.pl']),
               ( directory_file_path(B, F, P), exists_file(P) )),
        commit_present
    ->  true
    ;   format(user_error, "~nAVERTISSEMENT : test_p3_libelles_base SAUTÉ (base ~w incomplète ou commit fe573e06 absent).~n", [B]),
        fail ).

% l'avertissement est écrit au chargement : plunit ne montre pas ce qu'écrit une condition de groupe
:- ignore(disponible).

charger(B, F) :-
    (   atomic_list_concat([B, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([B, '/', F, '.pl'], P), load_files(P, []) ).

% --- le lot ----------------------------------------------------------------------------------------------------------

preposition(en, to). preposition(en, from). preposition(en, into).
preposition(fr, 'à').

a_un_oblique(Ph, Prep) :-
    member(phrase(Ms), Ph), member(mot(I, _, _, _, _, _, R, _, _), Ms), sub_atom(R, 0, _, _, obl), R \== 'obl:agent',
    member(mot(_, _, L0, _, _, I, case, _, _), Ms), downcase_atom(L0, Prep), !.

candidats(L, Prep, Ns) :-
    findall(N, ( libelles_lus:partie(N, L, 1, _, _, _, Ph), a_un_oblique(Ph, Prep),
                 definitions:type_libelle(N, T), memberchk(T, [scene, classe]) ), Ns0),
    sort(Ns0, Ns).

exemple_spec('11D3112', en, to).
exemple_spec('73E375', en, to).
exemple_spec('71R111', fr, 'à').

tirer(Lot) :-
    ( getenv('OEDIPAMAAS_CAS_P3_BASE', A), atom_number(A, K) -> true ; K = 8 ),
    graine(G), set_random(seed(G)),
    findall(N-L, exemple_spec(N, L, _), Ex),
    findall(N-L,
            ( preposition(L, Prep), candidats(L, Prep, Ns), random_permutation(Ns, Ms),
              length(Ms, Len), Pris is min(K, Len), length(Tete, Pris), append(Tete, _, Ms), member(N, Tete) ),
            Tires),
    append(Ex, Tires, L0), list_to_set(L0, Lot).

% --- la compilation, dans deux processus -----------------------------------------------------------------------------

compiler_sous(Racine, B, Liste, Sortie) :-
    dossier_des_tests(D), directory_file_path(D, 'donnees_p3/compiler_lot.pl', Script),
    current_prolog_flag(executable, Exe),
    process_create(Exe, ['-q', Script, '--', B, Liste, Sortie],
                   [environment(['RACINE'=Racine, 'LANG'='C.UTF-8', 'LC_ALL'='C.UTF-8']), stdout(null), stderr(pipe(E)), process(P)]),
    read_string(E, _, Msg), close(E), process_wait(P, Statut),
    (   Statut == exit(0) -> true
    ;   format(user_error, "compiler_lot.pl : ~w sous ~w~n~s~n", [Statut, Racine, Msg]), fail ).

resultats(F, Rs) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_flux(S, Rs), close(S)).
lire_flux(S, L) :- read_term(S, T, []), ( T == end_of_file -> L = [] ; L = [T|R], lire_flux(S, R) ).

preparer :-
    (   pret -> true
    ;   base(B), racine(R),
        oedipamaas:charger_base(B),
        forall(member(F, [ressources, libelles_lus]), charger(B, F)),
        tirer(Lot),
        tmp_file(p3_lot, Tmp), make_directory_path(Tmp), directory_file_path(Tmp, main, Main), make_directory_path(Main),
        directory_file_path(Tmp, 'main.tar', Tar),
        process_create(path(git), ['-C', R, archive, '-o', Tar, fe573e06, oedipamaas], [process(P1)]), process_wait(P1, exit(0)),
        process_create(path(tar), ['-xf', Tar, '-C', Main], [process(P2)]), process_wait(P2, exit(0)),
        directory_file_path(Tmp, 'liste.pl', Liste),
        setup_call_cleanup(open(Liste, write, S, [encoding(utf8)]),
            forall(member(N-L, Lot), format(S, "~q.~n", [c(N, L)])), close(S)),
        directory_file_path(Tmp, 'ancien.out', FA), directory_file_path(Tmp, 'nouveau.out', FN),
        compiler_sous(Main, B, Liste, FA), compiler_sous(R, B, Liste, FN),
        resultats(FA, As), resultats(FN, Ns),
        forall(member(res(N, L, SA, StA, _), As),
               ( memberchk(res(N, L, SN, StN, RsN), Ns), assertz(ligne(N, L, anc(SA, StA), nouv(SN, StN), RsN)) )),
        length(Lot, NL), aggregate_all(count, ligne(_, _, _, _, _), NR), assertz(lot(NL, NR)),
        delete_directory_and_contents(Tmp),
        assertz(pret)
    ).

change(N, L, SA, SN) :- ligne(N, L, anc(SA, _), nouv(SN, _), _), \+ SA =@= SN.

% --- l'inclusion -----------------------------------------------------------------------------------------------------

arguments_k(fr, ['--k', historique, '--k-convention', d30]).
arguments_k(en, ['--k', historique]).

k_de(L, K) :-
    arguments_k(L, A), options_k(A, Opts, []), valider_et_choisir_k(Opts, Info), k_module(Info, K).

% ancienne = aucune : rien à impliquer ; nouvelle = aucune : n'établit rien, donc implique tout (la perte est signalée)
defaut_d_inclusion(_, _, aucune, _) :- !, fail.
defaut_d_inclusion(_, _, _, aucune) :- !, fail.
defaut_d_inclusion(K, L, SA, SN) :-
    (   catch(inclusion:inclusion(K, aucune, SN, SA, [langue_requete(L)], R), E, R = erreur(E)) -> true ; R = echec ),
    R \== oui, !.

inclusion_resultat(K, L, SA, SN, R) :-
    (   catch(inclusion:inclusion(K, aucune, SN, SA, [langue_requete(L)], R0), E, R0 = erreur(E)) -> R = R0 ; R = echec ).

:- begin_tests(p3_libelles_base, [condition(disponible), setup(preparer)]).

test(le_lot_est_compile_des_deux_cotes) :-
    lot(N, M), assertion(N > 3), assertion(N == M),
    findall(Nt-L-V, ( ligne(Nt, L, anc(S1, St1), nouv(S2, St2), _), member(V-S-St, [ancien-S1-St1, nouveau-S2-St2]),
                      ( St == erreur ; S = erreur(_) ) ), Es),
    assertion(Es == []).

% non-vacuité (§ 2 : « les deux graphes portent l'atome ») : sans elle, le test d'inclusion passerait sur rien
test(des_suffisantes_changent) :-
    findall(N-L, change(N, L, _, _), Cs), length(Cs, K), lot(T, _),
    format(user_error, "~np3 : ~d suffisantes changées sur ~d libellés~n", [K, T]),
    assertion(K > 0).

test(exemples_de_la_specification_portent_la_relation, [forall(exemple_spec(N, L, Prep)), true(Rels \== [])]) :-
    ligne(N, L, _, nouv(S, _), _),
    findall(R, ( S = requete(_, F), sub_term(A, F), nonvar(A), A = relation(_, R, _), R == Prep ), Rels).

test(exemples_de_la_specification_bien_formes, [forall(exemple_spec(N, L, _)), true(Es == [])]) :-
    ligne(N, L, _, nouv(S, _), _),
    requetes:bien_formee(S, Es).

% § 1 : la requête de ces libellés n'est plus non connexe (73E375 reste non connexe : « bread » est coordonné à
% l'objet et n'a pas de rôle)
non_connexe_a_lever('11D3112', en).
non_connexe_a_lever('71R111', fr).

test(exemples_de_la_specification_connexes, [forall(non_connexe_a_lever(N, L)), true(NL == [])]) :-
    ligne(N, L, _, _, Rs), findall(X, member(non_lie(X), Rs), NL).

test(toute_suffisante_changee_implique_l_ancienne, [forall(member(L, [en, fr]))]) :-
    k_de(L, K),
    findall(N-R-SA-SN, ( change(N, L, SA, SN), defaut_d_inclusion(K, L, SA, SN), inclusion_resultat(K, L, SA, SN, R) ), Ds),
    findall(N, change(N, L, _, aucune), Perdues),
    ( Perdues == [] -> true ; format(user_error, "~np3 : suffisante devenue « aucune » (~w) : ~w~n", [L, Perdues]) ),
    (   Ds == [] -> true
    ;   length(Ds, Nd), Ds = [P|_],
        format(user_error, "~np3 : ~w : ~d suffisantes changées n'impliquent pas l'ancienne ; premier : ~q~n", [L, Nd, P])
    ),
    findall(N-R, member(N-R-_-_, Ds), Fautifs),
    assertion(Fautifs == []).

:- end_tests(p3_libelles_base).
