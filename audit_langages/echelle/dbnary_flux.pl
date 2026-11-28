:- encoding(utf8).
% dbnary_flux.pl -- traitement par flux de DBnary fr (Turtle .bz2) avec extraction ciblée.
%
% Usage : swipl -q dbnary_flux.pl -- --sortie=FICHIER [--mode=extraire|parse] [--dir=DOSSIER]
%   mode=extraire (défaut) : écrit les enregistrements retenus dans FICHIER
%   mode=parse             : parse seulement (compte les triplets), référence de coût
% Les .bz2 sont lus en flux par `bzcat` (rien n'est décompressé sur disque).
% La parse est celle de library(semweb/turtle) : rdf_process_turtle/3, une liste de
% triplets par énoncé Turtle.

:- initialization(main, main).

:- use_module(library(semweb/turtle)).
:- use_module(library(main)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(commun).
:- use_module(dbnary_def).

:- dynamic trad_en/1.
:- dynamic deja/1.

main(Argv) :-
    argv_options(Argv, _, Opts),
    ( memberchk(sortie(Sortie), Opts) -> true ; throw(error(existence_error(option, sortie), _)) ),
    ( memberchk(mode(Mode), Opts) -> true ; Mode = extraire ),
    ( memberchk(dir(Dir), Opts) -> true ; Dir = '/home/user/donnees/ressources/dbnary' ),
    must_be(oneof([extraire, parse]), Mode),
    must_be(atom, Sortie), must_be(atom, Dir),
    ( Mode == extraire -> ouvrir_sortie(Sortie) ; true ),
    chrono_debut(T0),
    ( memberchk(fichiers(FL), Opts) -> atomic_list_concat(Fs, ',', FL) ; fichiers_fr(Fs) ),
    must_be(list(atom), Fs),
    forall(member(F, Fs), lire_fichier(Dir, F, Mode)),
    ( Mode == extraire -> fermer_sortie ; true ),
    chrono_fin(T0, t(Wall, Cpu)),
    memoire_ko(Pic, Cour),
    res(mode, Mode),
    res(temps_reel_s, Wall), res(temps_cpu_s, Cpu),
    res(pic_rss_ko, Pic), res(rss_final_ko, Cour),
    valeur(lus, Lus), res(triplets_lus, Lus),
    valeur(retenus, Ret), res(enregistrements_retenus, Ret),
    forall(member(K, [entree, sens, trad_en, trad_en_sens, version]),
           ( valeur(retenus_kind(K), N), res(retenus_kind(K), N) )),
    valeur(erreurs_parse, EP), res(erreurs_parse_total, EP),
    valeur(entrees_anonymes, EA), res(entrees_anonymes_non_retenues, EA),
    valeur(sens_anonymes, SA), res(sens_anonymes_non_retenus, SA),
    valeur(def_forme_inattendue, DF), res(definitions_forme_inattendue, DF),
    aggregate_all(count, trad_en(_), NTE), res(traductions_en_vues, NTE),
    rapporter_messages,
    (   Mode == extraire
    ->  exiger_non_vide(entree, Ret),
        valeur(retenus_kind(entree), NE), exiger_non_vide(entree, NE),
        valeur(retenus_kind(sens), NS), exiger_non_vide(sens, NS),
        valeur(retenus_kind(trad_en), NT), exiger_non_vide(trad_en, NT),
        valeur(retenus_kind(trad_en_sens), NTS), exiger_non_vide(trad_en_sens, NTS),
        valeur(retenus_kind(version), NV), exiger_non_vide(version, NV)
    ;   true
    ).

lire_fichier(Dir, F, Mode) :-
    atomic_list_concat([Dir, '/', F], Path),
    chrono_debut(T0),
    ouvrir_source(bz2(Path), In, Ferm),
    valeur(lus, L0),
    atom_concat('http://kaiko.getalp.org/dbnary/fra/', '', Base),
    rdf_process_turtle(In, traiter(Mode, F), [base_uri(Base), error_count(Ec)]),
    fermer_source(Ferm),
    valeur(lus, L1), Lf is L1-L0,
    chrono_fin(T0, t(W, C)),
    res(fichier(F), triplets(Lf)-erreurs_parse(Ec)-reel(W)-cpu(C)),
    incr(erreurs_parse, Ec).


% --- rappel de l'énoncé : [] pour @prefix ; sinon la liste des triplets de l'énoncé.
traiter(_, _, [], _) :- !.
traiter(Mode, F, Ts, _) :-
    length(Ts, N), incr(lus, N),
    (   Mode == extraire -> extraire(F, Ts) ; true ).

extraire(F, Ts) :-
    iri(rdf_type, Type), iri(lexical_entry, LE), iri(lexical_sense, LS),
    forall(( member(rdf(node(_), Type, X), Ts), ( X == LE -> K = entrees_anonymes ; X == LS -> K = sens_anonymes ) ),
           incr(K)),
    findall(S, ( member(rdf(S, _, _), Ts), atom(S) ), L0),
    sort(L0, Sujets),
    forall(member(S, Sujets), sujet(F, S, Ts)).

sujet(F, S, Ts) :-
    iri(rdf_type, Type),
    findall(T, member(rdf(S, Type, T), Ts), Types),
    (   F == 'fr_dbnary_ontolex.ttl.bz2'
    ->  ontolex(S, Types, Ts)
    ;   F == 'fr_dbnary_lime.ttl.bz2'
    ->  lime(S, Types, Ts)
    ;   F == 'fr_dbnary_enhancement.ttl.bz2'
    ->  enhancement(S, Ts)
    ;   true
    ).

ontolex(S, Types, Ts) :-
    iri(lexical_entry, LE), iri(lexical_sense, LS),
    iri(translation, Tr), iri(target_language, TL), iri(eng, Eng),
    iri(rdf_type, Type),
    (   memberchk(LE, Types)
    ->  emet(entree, S, Type, LE),
        preds_entree(Ps), props(entree, S, Ps, Ts)
    ;   true ),
    (   memberchk(LS, Types)
    ->  emet(sens, S, Type, LS),
        preds_sens_simples(Qs), props(sens, S, Qs, Ts),
        definitions(S, Ts)
    ;   true ),
    (   memberchk(Tr, Types), memberchk(rdf(S, TL, Eng), Ts)
    ->  emet(trad_en, S, Type, Tr),
        preds_trad(Rs), props(trad_en, S, Rs, Ts),
        ( trad_en(S) -> true ; assertz(trad_en(S)) )
    ;   true ).

props(Kind, S, Ps, Ts) :-
    forall(( member(PN, Ps), iri(PN, P), member(rdf(S, P, O), Ts) ),
           emet(Kind, S, P, O)).

definitions(S, Ts) :-
    iri(skos_definition, D), iri(rdf_value, V),
    forall(member(rdf(S, D, B), Ts),
           (   B = node(_)
           ->  forall(member(rdf(B, V, Val), Ts), emet(sens, S, D, Val))
           ;   B = literal(_)
           ->  emet(sens, S, D, B)
           ;   incr(def_forme_inattendue)
           )).

lime(S, Types, Ts) :-
    iri(lexicon, Lex),
    (   memberchk(Lex, Types)
    ->  preds_version(Ps), props(version, S, Ps, Ts)
    ;   true ).

enhancement(S, Ts) :-
    (   trad_en(S)
    ->  iri(is_translation_of, I),
        forall(member(rdf(S, I, X), Ts), emet(trad_en_sens, S, I, X))
    ;   true ).
