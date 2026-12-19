/*  Produit a1_noyau.attendu_e0935dc.pl et a2_historique.attendu_e0935dc.pl : les empreintes, champ par champ, de la sortie du protocole 1.4
    (base e0935dc : avant D0-b et D-r) sur a1.entree.jsonl, par le chemin du noyau (critère A1) et par le chemin historique
    (--raisonneur historique-t1t2, critère A2). Exécutable seulement sur e0935dc ; les fichiers produits sont figés : ils ne se régénèrent pas
    d'après un lot. Ils dépendent de la base compilée (OEDIPAMAAS_BASE) : la base employée est dite dans leur en-tête (versions.base).

    OEDIPAMAAS_BASE, OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES posés (et OEDIPAMAAS_INDEX_PERIME=accepter si la chaîne de la base n'est pas celle du code) :
      swipl tests/plunit/donnees_d0b/figer_references.pl noyau       > tests/plunit/donnees_d0b/a1_noyau.attendu_e0935dc.pl
      swipl tests/plunit/donnees_d0b/figer_references.pl historique  > tests/plunit/donnees_d0b/a2_historique.attendu_e0935dc.pl
      swipl tests/plunit/donnees_d0b/figer_references.pl noyau tests/plunit/donnees_d_r/r3.entree.jsonl > tests/plunit/donnees_d_r/r3.attendu_e0935dc.pl   (critère R3)

    Champs exclus de la comparaison (spécification, § 4.1 A1/A2) : `protocole`, `couts_ms` (durées), `versions.regles`, et `versions.reglages.index_perime`
    (l'expérience d'un index accepté périmé), plus `lecture` (champ ajouté par D0-b, absent d'e0935dc). Le reste est empreinte, en forme canonique.  */
:- encoding(utf8).
:- use_module('../aide_r').
:- use_module(library(json)).
:- prolog_load_context(directory, D), asserta(ici(D)).
:- initialization(main, main).

main :-
    current_prolog_flag(argv, [Mode|Reste]),
    ici(D), ( Reste = [F|_] -> true ; directory_file_path(D, 'a1.entree.jsonl', F) ),
    read_file_to_string(F, T, [encoding(utf8)]), split_string(T, "\n", "\r", Ls0), exclude(==(""), Ls0, Ls),
    maplist([L, Doc]>>atom_json_dict(L, Doc, []), Ls, Docs),
    (   Mode == noyau -> Args = [] ; Mode == historique -> Args = ['--raisonneur', 'historique-t1t2'] ),
    aide_r:lot_fichier_exit(Docs, Args, [], Exit, Sorties, _, _, _),
    set_stream(user_output, encoding(utf8)),
    format("% empreintes de la sortie 1.4 (e0935dc), mode ~w, commande : code de sortie ~w. Ne pas modifier.~n:- encoding(utf8).~n", [Mode, Exit]),
    ( Sorties = [S0|_], get_dict(versions, S0, V), get_dict(base, V, B) -> format("% versions.base : ~w~n", [B]) ; true ),
    forall(member(S, Sorties), ecrire(S)).

ecrire(S) :-
    get_dict(document, S, Id),
    format("ligne(~q).~n", [Id]),
    forall(( get_dict(K, S, V), \+ memberchk(K, [protocole, couts_ms, lecture, document]) ), ecrire_champ(Id, K, V)).

ecrire_champ(Id, versions, V) :- !,
    forall(( get_dict(K, V, X), K \== regles ),
           (   ( K == reglages -> sans_index_perime(X, X1) ; X1 = X ),
               aide_r:canon_sha(X1, H), format("champ(~q, 'versions/~w', ~q).~n", [Id, K, H]) )).
% historique.versions.regles : l'empreinte du code, exclue comme versions.regles (arbitrage du 19/12, docs/CHANTIER_R.md, § 4.1, A2)
ecrire_champ(Id, historique, V) :- !, aide_r:sans_regles_historiques(historique, V, V1), aide_r:canon_sha(V1, H), format("champ(~q, ~q, ~q).~n", [Id, historique, H]).
ecrire_champ(Id, K, V) :- aide_r:canon_sha(V, H), format("champ(~q, ~q, ~q).~n", [Id, K, H]).

sans_index_perime(X, X1) :- ( is_dict(X), del_dict(index_perime, X, _, X0) -> X1 = X0 ; X1 = X ).
