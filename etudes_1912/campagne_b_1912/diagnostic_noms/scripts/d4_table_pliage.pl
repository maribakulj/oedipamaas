/*  D4 : ce que normaliser_nom/2 plie et ne plie pas : pour chaque lettre latine accentuée de U+00C0 à U+017F (et les ligatures œ/æ), la clé obtenue pour la forme
    minuscule et pour la forme capitale ; liste les cas où la clé contient encore une lettre non ASCII, et l'asymétrie minuscule/capitale.
    swipl d4_table_pliage.pl SORTIE.tsv  */
:- initialization(main, main).
:- ( getenv('OEDIPAMAAS_DEPOT', R) -> true ; R = '/home/user/oedipamaas' ),
   atom_concat(R, '/oedipamaas/socle', S), asserta(user:file_search_path(socle, S)).
:- use_module(socle(noms_propres)).
:- use_module(library(main)).
main([Sortie]) :-
    open(Sortie, write, S), format(S, "point_de_code\tlettre\tcle_de_la_forme_minuscule\tcle_de_la_forme_capitale\tnon_pliee\n", []),
    forall(( between(0xC0, 0x17F, C), C \== 0xD7, C \== 0xF7, char_code(Ch, C), code_type(C, lower), upcase_atom(Ch, Up), Up \== Ch ),
           ( atom_concat('a', Ch, M1), atom_concat('a', Up, M2),
             noms_propres:normaliser_nom(M1, K1), noms_propres:normaliser_nom(M2, K2),
             ( ( sub_atom(K1, _, 1, _, X), char_code(X, XC), XC > 127 ; sub_atom(K2, _, 1, _, Y), char_code(Y, YC), YC > 127 ) -> NP = oui ; NP = non ),
             format(S, "U+~|~`0t~16r~4+\t~w\t~w\t~w\t~w\n", [C, Ch, K1, K2, NP]) )),
    close(S).
