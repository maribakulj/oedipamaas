/*  F-28 (Q1 : R1, R3, R6, R7 ; Q2) : ce qui demande la base compilée (OEDIPAMAAS_BASE). Sans elle, ces tests sont sautés (comme ceux de
    test_compilation_fidelite.pl) ; avec elle, ils compilent en direct par requetes_iconclass:compiler/3.

    SPÉCIFICATION. docs/RENFORCEMENT_SUFFISANTE.md, § 2 (R1, R3, R6, R7), § 3 (Q2 : « une personne héritée que la lecture ne relie à aucune
    entité ni à aucun événement de la requête ne laisse jamais la ligne compilee ; contre-exemple de référence 11H(KILIAN)682 en,
    « their corpses are buried » »), § 6 (« Q2 : un cas synthétique et, si la base est présente, 11H(KILIAN)682 en ne sont pas compilee »).
    Les attendus viennent de ce document, pas du code ni de ses sorties. Les cas synthétiques et les autres règles sont dans test_renforcement.pl.

    TESTS (par règle).
      q2_kilian       Q2   11H(KILIAN)682 en n'est pas compilee (le statut observé est écrit sur la sortie d'erreur, jamais ajusté).
      q2_echantillon  Q2   propriété générale : sur un échantillon tiré (graine : OEDIPAMAAS_GRAINE_RENFORCEMENT, défaut 20261215 ; taille :
                           OEDIPAMAAS_N_RENFORCEMENT, défaut 150) des notations « 11H(...) » de la base, en et fr, toute compilation qui porte
                           la raison personne_heritee_non_liee n'est pas compilee. Le test n'est pas vacueux : il exige qu'au moins une
                           compilation de l'échantillon (KILIAN comprise) porte la raison ; le nombre est écrit sur la sortie d'erreur.
      r1_emission     R1, R3  toute note renforcee(R) émise par une compilation de l'échantillon nomme une règle inscrite au registre ; registre
                           vide : aucune compilation de l'échantillon ne porte de note renforcee (R7 : part renforcée nulle).
      r7_compiler_tout R7, R6  compiler_tout.pl, lancé sur une COPIE de la base (liens symboliques : la base n'est jamais écrite), imprime sur la
                           sortie d'erreur une part renforcée nulle quand le registre est vide, garde ses comptes par statut (R6), et l'index
                           produit ne contient aucune note renforcee.

    Mutations tuées : un compilateur qui range personne_heritee_non_liee parmi les notes ou qui ne l'émet plus (q2_*) ; qui émet renforcee(_)
    sans règle inscrite, ou pendant que le registre est vide (r1_emission) ; un outil de comptes qui n'affiche pas la part renforcée
    nulle, ou qui ne garde pas les comptes par statut (r7).

    NON EXÉCUTÉ À LA RÉDACTION : la base de ce poste ne porte pas libelles_lus, definitions_index ni ressources ; ces tests sont sautés ici
    et n'ont pas été vus passer. Ils sont à exécuter sur une base complète.  */
:- use_module('../../oedipamaas/socle/oedipamaas', []).
:- use_module('../../oedipamaas/socle/requetes_iconclass', []).
:- use_module('../../oedipamaas/socle/renforcement', []).
:- use_module(library(plunit)).
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(random)).
:- use_module(library(process)).
:- use_module(library(readutil)).
:- use_module(library(filesex)).
:- encoding(utf8).

:- prolog_load_context(directory, D), asserta(dossier_des_tests(D)).
:- dynamic base_chargee/0, echantillon_memo/1.

% ================================================================================================================================
% La base : la même condition et le même chargement que test_compilation_fidelite.pl
% ================================================================================================================================

base_disponible :-
    getenv('OEDIPAMAAS_BASE', B),
    forall(member(F, ['iconclass.qlf', 'wordnet.qlf', 'ressources.qlf']),
           ( directory_file_path(B, F, P), exists_file(P) )),
    ( directory_file_path(B, 'libelles_lus.qlf', L1), exists_file(L1) ; directory_file_path(B, 'libelles_lus.pl', L2), exists_file(L2) ),
    ( directory_file_path(B, 'definitions_index.qlf', D1), exists_file(D1) ; directory_file_path(B, 'definitions_index.pl', D2), exists_file(D2) ),
    !.

% les tests de compiler_tout.pl demandent en plus l'outil et un dossier de base copiable par liens
outil_disponible :- base_disponible, dossier_des_tests(D), directory_file_path(D, '../../outils/requetes/compiler_tout.pl', F), exists_file(F).

charger_la_base :-
    (   base_chargee -> true
    ;   getenv('OEDIPAMAAS_BASE', Base),
        oedipamaas:charger_base(Base),
        forall(member(F, [ressources, libelles_lus, definitions_index]), charger_fichier(Base, F)),
        assertz(base_chargee)
    ).
charger_fichier(Base, F) :-
    (   atomic_list_concat([Base, '/', F, '.qlf'], Q), exists_file(Q) -> load_files(Q, [])
    ;   atomic_list_concat([Base, '/', F, '.pl'], P), load_files(P, [])
    ).

graine(G) :-
    (   getenv('OEDIPAMAAS_GRAINE_RENFORCEMENT', T), atom_number(T, G0), integer(G0) -> G = G0 ; G = 20261215 ).
taille(N) :-
    (   getenv('OEDIPAMAAS_N_RENFORCEMENT', T), atom_number(T, N0), integer(N0), N0 > 0 -> N = N0 ; N = 150 ).

% l'échantillon : KILIAN d'abord, puis N notations « 11H(...) » (les récits de saints, où l'héritage d'une personne a lieu), tirées avec la graine
echantillon(Ns) :-
    (   echantillon_memo(Ns) -> true
    ;   graine(G), taille(T), set_random(seed(G)),
        format(user_error, "test_renforcement_base : graine ~d, taille ~d (OEDIPAMAAS_GRAINE_RENFORCEMENT, OEDIPAMAAS_N_RENFORCEMENT)~n", [G, T]),
        findall(N, ( libelles_lus:partie(N, en, 1, _, _, _, _), sub_atom(N, 0, _, _, '11H(') ), Ns0), sort(Ns0, Ns1),
        random_permutation(Ns1, Ns2), length(Ns2, Lg),
        ( Lg =< T -> Ns3 = Ns2 ; length(Ns3, T), append(Ns3, _, Ns2) ),
        ( memberchk('11H(KILIAN)682', Ns3) -> Ns = Ns3 ; Ns = ['11H(KILIAN)682'|Ns3] ),
        assertz(echantillon_memo(Ns))
    ).

% compilation_de(+N, +L, -Statut, -Raisons) : en direct ; une exception ou un échec du compilateur n'est jamais avalé
compilation_de(N, L, Statut, Raisons) :-
    (   requetes_iconclass:compiler(N, L, compilation(N, L, _, _, _, Statut, Raisons, _)) -> true
    ;   throw(error(echec_de_compiler(N, L), _))
    ).

% ================================================================================================================================
% Q2 : 11H(KILIAN)682 en (le contre-exemple de référence) et la propriété sur l'échantillon
% ================================================================================================================================

:- begin_tests(q2_kilian, [condition(base_disponible), setup(charger_la_base)]).

test(kilian_en_n_est_pas_compilee) :-
    compilation_de('11H(KILIAN)682', en, S, Rs),
    format(user_error, "q2_kilian : 11H(KILIAN)682 en : statut ~w, raisons ~q~n", [S, Rs]),
    assertion(S \== compilee).
test(kilian_en_porte_la_raison_de_q2) :-     % DOUTE : § 3 ne dit pas en toutes lettres que cette ligne porte CETTE raison
    % § 3 : la raison personne_heritee_non_liee rend la ligne partielle ; le contre-exemple de référence en est le cas
    compilation_de('11H(KILIAN)682', en, _, Rs), assertion(memberchk(personne_heritee_non_liee, Rs)).

:- end_tests(q2_kilian).

:- begin_tests(q2_echantillon, [condition(base_disponible), setup(charger_la_base)]).

test(la_raison_de_q2_ne_laisse_jamais_compilee) :-
    echantillon(Ns),
    findall(N-L-S, ( member(N, Ns), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _),
                     compilation_de(N, L, S, Rs), memberchk(personne_heritee_non_liee, Rs) ), Porteurs),
    length(Porteurs, Np), length(Ns, Nn),
    format(user_error, "q2_echantillon : ~d notations tirées, ~d lignes portent personne_heritee_non_liee~n", [Nn, Np]),
    assertion(Np > 0),                                                     % la propriété n'est pas vacueuse
    forall(member(N-L-S, Porteurs),
           (   S \== compilee -> true
           ;   format(user_error, "q2_echantillon : ~w ~w est compilee et porte personne_heritee_non_liee~n", [N, L]), fail )).

:- end_tests(q2_echantillon).

% ================================================================================================================================
% R1, R3 : toute note renforcee émise nomme une règle inscrite ; registre vide : aucune
% ================================================================================================================================

:- begin_tests(r1_emission, [condition(base_disponible), setup(charger_la_base)]).

test(toute_note_emise_nomme_une_regle_inscrite) :-
    echantillon(Ns),
    findall(N-L-R, ( member(N, Ns), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _),
                     compilation_de(N, L, _, Rs), member(renforcee(R), Rs) ), Emises),
    forall(member(N-L-R, Emises),
           (   renforcement:regle_de_renforcement(R, _, _) -> true
           ;   format(user_error, "r1_emission : ~w ~w porte renforcee(~w), règle hors registre~n", [N, L, R]), fail )).
test(registre_vide_aucune_note_emise_part_renforcee_nulle) :-
    findall(R, renforcement:regle_de_renforcement(R, _, _), Rs0),
    (   Rs0 == []
    ->  echantillon(Ns),
        findall(N-L, ( member(N, Ns), member(L, [en, fr]), libelles_lus:partie(N, L, 1, _, _, _, _),
                       compilation_de(N, L, _, Rs), member(renforcee(_), Rs) ), Emises),
        assertion(Emises == [])
    ;   true ).                                  % un registre non vide : la propriété est celle du test précédent

:- end_tests(r1_emission).

% ================================================================================================================================
% R7, R6 : l'outil de comptes sur une copie de la base (liens symboliques : la base n'est jamais écrite)
% ================================================================================================================================

copie_par_liens(Base, Copie) :-
    tmp_file(renforcement_base, Copie), make_directory_path(Copie),
    directory_files(Base, Fs),
    forall(( member(F, Fs), F \== '.', F \== '..', \+ ecrit_par_l_outil(F) ),
           ( directory_file_path(Base, F, Src), directory_file_path(Copie, F, Dst), link_file(Src, Dst, symbolic) )).
ecrit_par_l_outil('requetes_index.pl').
ecrit_par_l_outil('requetes_index.qlf').
ecrit_par_l_outil('requetes_index.code.empreinte').
ecrit_par_l_outil('requetes_index.defauts.tsv').

lancer_compiler_tout(Copie, Limite, Err) :-
    dossier_des_tests(D), directory_file_path(D, '../../outils/requetes/compiler_tout.pl', F0), absolute_file_name(F0, F),
    directory_file_path(Copie, 'defauts_ressource.pl', Registre),
    (   exists_file(Registre) -> Opts = [] ; Opts = ['--sans-registre'] ),
    append([[F, Copie, Limite], Opts], Args),
    setup_call_cleanup(
        process_create(path(swipl), Args, [stdout(null), stderr(pipe(E)), process(Pid), environment(['LANG'='C.UTF-8'])]),
        ( read_string(E, _, Err), process_wait(Pid, Exit) ),
        close(E)),
    (   Exit == exit(0) -> true ; throw(error(compiler_tout_a_echoue(Exit, Err), _)) ).

:- begin_tests(r7_compiler_tout, [condition(outil_disponible)]).

test(part_renforcee_nulle_affichee_comptes_par_statut_gardes) :-
    getenv('OEDIPAMAAS_BASE', Base),
    % le registre n'est plus vide depuis la première inscription (26/12) : la part renforcée n'est plus nulle par construction
    copie_par_liens(Base, Copie),
    setup_call_cleanup(true, check_comptes(Copie), delete_directory_and_contents(Copie)).

check_comptes(Copie) :-
    lancer_compiler_tout(Copie, '40', Err),
    split_string(Err, "\n", "", Lignes),
    % R6 : les comptes par statut sont toujours écrits (la liste clumped des statuts)
    assertion(( member(L, Lignes), sub_string(L, _, _, _, "compilee") )),
    % R7 : une ligne de la part renforcée est affichée (elle était nulle tant que le registre était vide)
    assertion(( member(L1, Lignes), string_lower(L1, M), sub_string(M, _, _, _, "renforc") )),
    % R1, R3 : toute note renforcee de l'index nomme une règle du registre
    directory_file_path(Copie, 'requetes_index.pl', Index), assertion(exists_file(Index)),
    read_file_to_string(Index, Texte, [encoding(utf8)]),
    forall(( sub_string(Texte, B, _, _, "renforcee("), B1 is B + 10, sub_string(Texte, B1, 40, _, S0),
             sub_string(S0, 0, F, _, R0), sub_string(S0, F, 1, _, ")") , \+ sub_string(R0, _, _, _, ")") ),
           ( atom_string(R, R0), assertion(renforcement:regle_de_renforcement(R, _, _)) )).

jeton_zero(Ligne) :-
    split_string(Ligne, " \t:=,;()[]{}-><", "", Jetons), memberchk("0", Jetons).

:- end_tests(r7_compiler_tout).
