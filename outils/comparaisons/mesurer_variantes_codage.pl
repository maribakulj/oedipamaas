/*  Mesure du codage seul sous une variante, pour les effets de l'indexation et des caches (§ 4.8 du protocole du banc comparatif,
    ligne « indexation et cache ») : le lecteur est exécuté comme la commande le fait, puis codage:coder/5 est appelé une fois par
    document sous la variante demandée, et son coût (temps processeur, inférences, temps de mur) est écrit.

        swipl outils/comparaisons/mesurer_variantes_codage.pl --base BASE --k DOSSIER_K --entree E.jsonl --sortie S.jsonl
              [--mode indexe|exhaustif] [--memo oui|non] [--max N] [--delai-s S]

      --mode  indexe (défaut : ce que fait la commande) : seules les requêtes que l'index des clés (codage:indexer/0) désigne sont
              essayées ; exhaustif : toutes les requêtes de requetes_index (le contrôle de la complétude de l'index, docs/PLAN_V1.md, C5.3)
      --memo  oui (défaut) : les mémos et tables du noyau actifs ; non : memo(non) de satisfaction.pl, un diagnostic (aucun mémo des
              appuis, aucune table de K : nb_setval(noyau_memo, non)), dont les résultats sont les mêmes
      --max   les N premiers documents seulement ; --delai-s : une limite de temps de mur par document (défaut : aucune) ; un document
              interrompu est écrit avec statut « delai » et jamais compté dans une médiane.
    Une ligne JSON par document : id, langue, statut (ok | delai | erreur), cpu_s, inferences, mur_s, nb_codes, empreinte (sha1 des
    codes : deux variantes qui donnent les mêmes codes donnent la même empreinte). Aucun fichier du moteur n'est modifié ; l'analyse
    et le lecteur ne sont pas mesurés ici (la mesure par étape de la commande le fait : docs/MESURE_ETAPES.md).
    Prolog : un outil de mesure qui appelle les prédicats internes du moteur (oedipamaas:preparer/5, lire_la_figure/4,
    codage:coder/5) ; il les lit, il ne les change pas.  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(library(json)).
:- use_module(library(time)).
:- use_module(library(sha)).
:- use_module(library(assoc)).
:- use_module(library(apply)).
:- use_module(library(lists)).
:- use_module(library(error)).
:- use_module(library(main)).
:- encoding(utf8).

main(Argv) :-
    argv_options(Argv, [], Opts0),
    ( is_list(Opts0) -> Opts = Opts0 ; Opts = [] ),
    option_requise(base, Opts, Base), option_requise(k, Opts, K), option_requise(entree, Opts, Entree), option_requise(sortie, Opts, Sortie),
    ( memberchk(mode(M0), Opts) -> true ; M0 = indexe ), must_be(oneof([indexe, exhaustif]), M0),
    ( memberchk(memo(Me0), Opts) -> true ; Me0 = oui ), must_be(oneof([oui, non]), Me0),
    ( memberchk(max(Mx), Opts) -> must_be(positive_integer, Mx) ; Mx = inf ),
    ( memberchk('delai-s'(Dl), Opts) -> must_be(positive_integer, Dl) ; Dl = inf ),
    ( exists_file(Sortie) -> throw(error(permission_error(create, file, Sortie), context(main/1, 'la sortie existe : jamais ecrasee'))) ; true ),
    oedipamaas:analyser_argv(['--base', Base, '--k', K], KOpts),
    oedipamaas:choisir_k(KOpts, KInfo),
    satisfaction:budget(Budget),
    oedipamaas:preparer_la_preference(noyau, historique, Base, PrefDesc),
    Ctx = ctx{base: Base, raisonneur: noyau, genre: inconnu, budget: Budget, delai: 60000, diagnostic: false, strict: false, k: KInfo,
              preference: historique, preference_desc: PrefDesc},
    oedipamaas:lire_entree_jsonl(Entree, Ctx, Items0, _),
    ( Mx == inf -> Items = Items0 ; length(Items0, N0), N is min(N0, Mx), length(Items, N), append(Items, _, Items0) ),
    oedipamaas:preparer(Ctx, Items, _, _, noyau(Analyses)),
    ( Me0 == non -> nb_setval(noyau_memo, non) ; true ),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(member(item(Id, R), Items), un_document(Ctx, Analyses, M0, Dl, Out, Id, R)),
                       close(Out)).

option_requise(Nom, Opts, V) :-
    Opt =.. [Nom, V],
    (   memberchk(Opt, Opts) -> true ; throw(error(existence_error(option, Nom), _)) ).

un_document(_, _, _, _, _, _, erreur(_, _, _, _)) :- !.
un_document(Ctx, Analyses, Mode, Delai, Out, N, ok(Doc)) :-
    get_dict(id, Doc, Id), get_dict(langue, Doc, L),
    get_assoc(N, Analyses, A),
    (   A = analyse(Phrases, _)
    ->  oedipamaas:lire_la_figure(Ctx, Doc, Phrases, Fs),
        K = Ctx.k,
        Opts = [budget(Ctx.budget), k(K.module)],
        statistics(cputime, C0), statistics(inferences, I0), get_time(M0),
        (   Delai == inf -> Appel = codage:coder(L, Fs, Mode, Opts, Codes)
        ;   Appel = call_with_time_limit(Delai, codage:coder(L, Fs, Mode, Opts, Codes))
        ),
        catch(( Appel -> St = ok ; St = erreur ), E, ( E == time_limit_exceeded -> St = delai ; throw(E) )),
        statistics(cputime, C1), statistics(inferences, I1), get_time(M1),
        Cs is C1 - C0, Is is I1 - I0, Ms is M1 - M0,
        (   St == ok -> length(Codes, Nc), term_to_atom(Codes, T), sha_hash(T, H, [algorithm(sha1)]), hash_atom(H, Hex)
        ;   Nc = null, Hex = null
        ),
        json_write_dict(Out, _{id: Id, langue: L, statut: St, cpu_s: Cs, inferences: Is, mur_s: Ms, nb_codes: Nc, empreinte: Hex}, [width(0)]),
        nl(Out), flush_output(Out)
    ;   json_write_dict(Out, _{id: Id, langue: L, statut: sans_description, cpu_s: 0, inferences: 0, mur_s: 0, nb_codes: 0, empreinte: null},
                        [width(0)]),
        nl(Out)
    ).
