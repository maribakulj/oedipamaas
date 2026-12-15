/*  Compile en requêtes (requetes_iconclass.pl) toutes les notations de la base, dans les deux langues, en parallèle.
        swipl outils/requetes/compiler_tout.pl BASE [LIMITE]
    Écrit BASE/requetes_index.pl : requete_compilee(N, Langue, Type, Suff, Nec, Statut, Raisons, Famille)
    (LIMITE : les LIMITE premières notations seulement, pour mesurer le temps). Comptes par statut sur la sortie
    d'erreur.

    Les corrections conservatrices C1 à C7, C10 et C11 (et R1 à R5, C12, C13) sont dans requetes_iconclass:compiler/3 ; C8 et C9, qui
    comparent plusieurs compilations, sont appliquées ici, sur l'ensemble (fidelite:corriger_voisinage/2). Voir
    docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md. Sans morphologie la commande s'arrête (R5), elle ne produit pas d'index.

    Écrit aussi BASE/requetes_index.code.empreinte : le sha256 de l'index, de chaque fichier source du dépôt que ce programme a chargé
    et de chaque fichier de la base qu'il a lu (source_file/1, à la fin : socle/empreinte_code.pl). La commande refuse un index dont
    cette empreinte n'est pas celle du code qu'elle charge ni celle de ses entrées (libelles_lus.pl, definitions_index.pl…) : après
    toute modification de ces fichiers, reconstruire la chaîne (outils/base/reconstruire_chaine.pl ; docs/INSTALLATION.md).  */
:- initialization(main, main).
:- prolog_load_context(directory, D), atom_concat(D, '/../../oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(oedipamaas)).
:- use_module(socle(empreinte_code)).

main :-
    current_prolog_flag(argv, [Base|Opt]),
    oedipamaas:charger_base(Base),
    forall(member(F, ['/ressources.qlf', '/libelles_lus', '/definitions_index']), ( atom_concat(Base, F, C), load_files(C, []) )),
    use_module(socle(requetes_iconclass)),
    requetes_iconclass:controler_morphologie,                    % R5 : lève l'exception documentée si la morphologie manque
    findall(N-L, ( distinct(N, libelles_lus:partie(N, _, 1, _, _, _, _)), member(L, [en, fr]),
                   libelles_lus:partie(N, L, 1, _, _, _, _) ), Ps0),
    ( Opt = [Lim0|_] -> atom_number(Lim0, Lim), length(Ps, Lim), append(Ps, _, Ps0) ; Ps = Ps0 ),
    length(Ps, Total), format(user_error, "~d compilations~n", [Total]),
    get_time(T0),
    concurrent_maplist(compiler_un, Ps, Cs0),
    % C8 (collision de sœurs) et C9 (divergence des deux langues) : sur l'ensemble des compilations (fidelite.pl)
    fidelite:corriger_voisinage(Cs0, Cs),
    get_time(T1), Dt is T1 - T0, format(user_error, "~1f s~n", [Dt]),
    atom_concat(Base, '/requetes_index.pl', Sortie),
    setup_call_cleanup(open(Sortie, write, S, [encoding(utf8)]),
        ( format(S, ":- module(requetes_index, [requete_compilee/8]).~n:- encoding(utf8).~n", []),
          forall(member(C, Cs), ( C = compilation(A, B, T, Su, Ne, St, Rs, Fa),
                                  format(S, "requete_compilee(~q, ~q, ~q, ~q, ~q, ~q, ~q, ~q).~n", [A, B, T, Su, Ne, St, Rs, Fa]) )) ),
        close(S)),
    % l'empreinte du code qui a compilé et de ses entrées : tout est chargé (le compilateur, ses modules, la commande qui charge la base)
    ( Opt = [Lim1|_] -> Params0 = [limite(Lim1)] ; Params0 = [] ),
    necessaire_separee:paliers_actifs(Paliers),                       % le palier de la nécessaire séparée (empreinte_code.pl) : écrit s'il n'est pas le défaut
    ( Paliers == [p1] -> Params = Params0 ; Params = [paliers(Paliers)|Params0] ),
    ecrire_empreinte_du_programme(Base, requetes_index, [], Params),
    findall(St, member(compilation(_, _, _, _, _, St, _, _), Cs), Sts), msort(Sts, Ss), clumped(Ss, Cl),
    format(user_error, "~w~n", [Cl]).

compiler_un(N-L, C) :-
    (   catch(requetes_iconclass:compiler(N, L, C0), E, ( C0 = compilation(N, L, inconnu, aucune, aucune, invalide, [exception(E)], aucune) ))
    ->  C = C0
    ;   C = compilation(N, L, inconnu, aucune, aucune, invalide, [echec], aucune)
    ).
