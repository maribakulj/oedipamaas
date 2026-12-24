/*  Vérifie BASE/typage_libelles.pl (docs/ETAPE2_SENS_LIBELLES.md, § 6.3) par le module indépendant
    oedipamaas/typage/verificateur_typage.pl.

        swipl outils/typage/verifier_typage.pl BASE [--config=F] [--attestation=F] [--morphologie=D] [--rapport=F] [--attendus=F]

    BASE        la base (iconclass.pl, wordnet.pl, ressources.pl, libelles_lus.pl, typage_parentheses.pl, typage_libelles.pl
                et son empreinte)
    --config    la configuration du calcul (défaut : oedipamaas/typage/config_defaut.pl)
    --attestation  le provenance_lexicale.pl du calcul (§ 4.7) ; sans lui, un lien français présenté comme attesté est refusé
    --morphologie  le dossier dict/ de WordNet (noun.exc, verb.exc, adj.exc, adv.exc) ; défaut : la variable WORDNET_DICT
    --rapport   le rapport complet (défaut : BASE/typage_libelles.verification.txt)
    --attendus  des refus attendus, un terme par ligne : refus(Point, Valeur, FoncteurDeLaRaison). ou violation(Foncteur).

    Sortie : 0 si toutes les exclusions sont acceptées et aucune violation n'est relevée (hors des attendus) ; 1 au moins un
    refus ou une violation non attendus ; 2 erreur d'emploi ou de lecture. Une ressource périmée est une violation. */
:- encoding(utf8).
:- use_module('../../oedipamaas/typage/verificateur_typage').
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(option)).
:- use_module(library(main)).
:- use_module(library(filesex)).

:- initialization(principal, main).

principal :-
    current_prolog_flag(argv, Argv),
    (   catch(executer(Argv, Code0), E, ( print_message(error, E), Code0 = 2 )) -> Code = Code0
    ;   format(user_error, "vérification interrompue sans conclusion~n", []), Code = 2
    ),
    halt(Code).

executer(Argv, Code) :-
    argv_options(Argv, Args, Opts),
    ( Args = [Base] -> true ; format(user_error, "usage : swipl outils/typage/verifier_typage.pl BASE [--config=F] [--attestation=F] [--morphologie=D] [--rapport=F] [--attendus=F]~n", []), throw(error(domain_error(usage, verifier_typage), _)) ),
    forall(member(O, Opts), ( O =.. [K, _], memberchk(K, [config, attestation, morphologie, rapport, attendus]) -> true ; throw(error(domain_error(option, O), _)) )),
    absolute_file_name(Base, B, [file_type(directory), access(read)]),
    ( option(config(C), Opts) -> OptsC = [config(C)] ; OptsC = [] ),
    ( option(attestation(A0), Opts) -> absolute_file_name(A0, A, [access(read)]), OptsV = [attestation(A)|OptsC]
    ; OptsV = OptsC ),
    ( option(morphologie(M0), Opts) -> absolute_file_name(M0, M, [file_type(directory), access(read)]), OptsM = [morphologie(M)|OptsV]
    ; OptsM = OptsV ),
    verifier_base(B, OptsM, Rapport),
    directory_file_path(B, 'typage_libelles.verification.txt', Defaut),
    option(rapport(F), Opts, Defaut),
    setup_call_cleanup(open(F, write, S, [encoding(utf8)]), ecrire_rapport(S, Rapport), close(S)),
    ( option(attendus(FA), Opts) -> lire_attendus(FA, Attendus) ; Attendus = [] ),
    resumer(Rapport, Attendus, F, Code).

lire_attendus(F, Ts) :-
    setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire(S, Ts), close(S)).
lire(S, Ts) :- read_term(S, T, [syntax_errors(error)]), ( T == end_of_file -> Ts = [] ; Ts = [T|R], lire(S, R) ).

resumer(rapport(Verdicts, Violations, _, Comptes), Attendus, Fichier, Code) :-
    forall(member(K-V, Comptes), format("~w : ~w~n", [K, V])),
    include(non_attendu(Attendus), Verdicts, Refus),
    include(violation_non_attendue(Attendus), Violations, Vio),
    length(Refus, NR), length(Vio, NV),
    format("refus non attendus : ~d ; violations non attendues : ~d~n", [NR, NV]),
    ( Refus = [R1|_] -> format("premier refus : ~q~n", [R1]) ; true ),
    ( Vio = [V1|_] -> format("première violation : ~q~n", [V1]) ; true ),
    format("rapport : ~w~n", [Fichier]),
    ( NR =:= 0, NV =:= 0 -> format("statut : acceptee~n"), Code = 0 ; format("statut : refusee~n"), Code = 1 ).

non_attendu(Attendus, verdict(P, V, _, refusee(R))) :- functor(R, F, _), \+ memberchk(refus(P, V, F), Attendus).
violation_non_attendue(Attendus, V) :- functor(V, F, _), \+ memberchk(violation(F), Attendus).
