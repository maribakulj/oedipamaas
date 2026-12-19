:- encoding(utf8).
/*  Étude B5 / F2-L1 (architecte formel, 19/12) : le critère C_E / C_C sur les instances F8 générées de KSA-2 (mode complet).
    LC_ALL=C.UTF-8 swipl -g main -t halt lot_f8.pl -- ENTREE.jsonl SORTIE.tsv
    Instances : export régénéré par ksa_cli.pl dans ksa_f8/ (SHA-256 identiques au MANIFESTE.json de la mesure du 17/12).
    Pour chaque instance `complet` : statut du noyau sous K ; première preuve ; critère (critere_b5.pl) ; puis, DANS LE MÊME module de K
    (même version), retrait des alias non certains réfutés (K⁻), statut du noyau sous K⁻ et verdict du vérificateur sur la preuve de K.
    Une ligne TSV par instance. Aucun fichier du dépôt n'est modifié (le module de K est temporaire, en mémoire).  */
:- use_module(library(lists)).
:- use_module(library(apply)).
:- use_module(library(yall)).
:- D = '/home/user/wt-pr61',
   atom_concat(D, '/tests/plunit/campagne_a/', P), asserta(user:file_search_path(ksa_a, P)),
   atom_concat(D, '/oedipamaas/socle/', S), asserta(user:file_search_path(socle_a, S)).
:- use_module(ksa_a(ksa_k)).
:- use_module(ksa_a(ksa_instances)).
:- use_module(ksa_a(ksa_harnais)).
:- use_module(ksa_a(ksa_export)).
:- use_module(socle_a(satisfaction), []).
:- use_module(socle_a(verificateur), []).
:- use_module(critere_b5).

main :-
    current_prolog_flag(argv, [Entree, Sortie]),
    ksa_instances:ksa_charger_cas,
    ksa_lire_instances(Entree, Objets),
    setup_call_cleanup(open(Sortie, write, Out, [encoding(utf8)]),
                       forall(( member(O, Objets), ksa_instance_de_json(O, Inst), get_dict(mode, Inst, complet) ),
                              ( traiter(Inst, Ligne), format(Out, "~w~n", [Ligne]) )),
                       close(Out)).

traiter(Inst, Ligne) :-
    get_dict(id, Inst, Id), get_dict(marques, Inst, Marques), get_dict(lt, Inst, LT), get_dict(lq, Inst, LQ),
    get_dict(graphe, Inst, G0), get_dict(requete, Inst, Q),
    ( get_dict(meta, Inst, Meta) -> true ; Meta = [] ),
    ksa_harnais:ksa_graphe_de(LT, G0, G),
    ksa_k:ksa_k_temporaire(Id, complet, Marques, [], corps(G, Q, LT, LQ, R)),
    R = r(St, Stm, VKm, Cr, Rs, NH),
    format(atom(Ligne), "~w\t~q\t~w\t~w\t~w\t~q\t~q\t~w", [Id, Meta, St, Stm, VKm, Cr, Rs, NH]).

premier(K, G, Q, LQ, St, P) :-
    satisfaction:oublier_tables,
    satisfaction:satisfaire(K, G, Q, [langue_requete(LQ)], resultat(St, Els, _)),
    ( member(P, Els), P = preuve(_, _, _, _, _, _) -> true ; P = aucune ).

corps(G, Q, LT, LQ, r(St, Stm, VKm, Cr, Rs, NH), K) :-
    premier(K, G, Q, LQ, St, P),
    critere_b5:aretes_refutees(K, Rs),
    (   P = preuve(_, _, _, _, _, Hs) -> length(Hs, NH), critere_b5:critere_b5(K, P, Cr) ; NH = '-', Cr = '-' ),
    forall(member(A-B, Rs), ( retractall(K:alias(A, B)), retractall(K:fondement(alias(A, B), _)) )),   % K⁻, même version
    premier(K, G, Q, LQ, Stm, _),
    (   P = preuve(_, _, _, _, _, _) -> verificateur:vider_memo_graphes, verificateur:verifier(K, G, Q, LQ, P, V0),
        ( V0 == accepte -> VKm = accepte ; VKm = rejete ) ; VKm = '-' ),
    satisfaction:oublier_tables.
