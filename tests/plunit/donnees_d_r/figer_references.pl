/*  Produit ref_pre_lot.pl : les assertions du lecteur AVANT les lots D0-b et D-r, pour les phrases sans marqueur de M de x_desc.pl (les 10
    phrases non marquées et les contre-exemples sans marqueur de M ; critère R3 : « même sortie qu'avant le lot »), genre `description`.
    Il n'est exécutable que sur la base e0935dc (protocole 1.4, avant D0-b et D-r) : il appelle le lecteur par ses prédicats d'avant
    (udpipe:analyser_lot/3, interpretation:interpreter/6). Le fichier produit est figé : il ne se régénère pas d'après le lot.

    swipl tests/plunit/donnees_d_r/figer_references.pl > tests/plunit/donnees_d_r/ref_pre_lot.pl     (OEDIPAMAAS_UDPIPE, OEDIPAMAAS_MODELES posés)  */
:- encoding(utf8).
:- use_module('../../../oedipamaas/socle/udpipe').
:- use_module('../../../oedipamaas/socle/interpretation').
:- prolog_load_context(directory, D), asserta(ici(D)).
:- initialization(main, main).

main :-
    ici(D), directory_file_path(D, 'x_desc.pl', F), consult(F),
    set_stream(user_output, encoding(utf8)),
    format("% references pre-lot (e0935dc) : assertions du lecteur, genre description. Ne pas modifier.~n:- encoding(utf8).~n"),
    forall(( phrase(Id, L, T, C, _), C \== marquee, Id \== cx6 ), figer(Id, L, T)).

figer(Id, L, T) :-
    udpipe:analyser_lot([T], L, [Phrases]),
    interpretation:interpreter(T, L, description, 0, Phrases, Fs),
    format("ref(~q, ~q).~n", [Id, Fs]).
