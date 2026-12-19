/*  partition.pl : l'appartenance des lignes au banc de compilation, par la règle de outils/banc_compilation/partition.pl
    (9695af6) : le groupe d'une notation est son groupe de fratrie, identifié par son parent (enfant/3 d'Iconclass) ; avec
    plusieurs parents, la composante connexe des parents, identifiée par le plus petit (ordre standard) ; sans parent,
    racine(N), qui tombe dans la partition de N. La partition est lue dans groupes.tsv (appartenance seulement).
        swipl -q -f none partition.pl -- ENFANTS GROUPES_TSV LIGNES_TSV SORTIE_TSV
    LIGNES_TSV : notation et langue dans les deux premières colonnes (avec en-tête). SORTIE : notation, langue, groupe, partition. */
:- initialization(main, main).
:- encoding(utf8).
:- dynamic enfant/3, groupe/2.
main([E, G, L, S]) :-
    load_files(E, [module(user)]),
    read_file_to_string(G, SG, [encoding(utf8)]), split_string(SG, "\n", "", [_|Gs]),
    forall(( member(X, Gs), split_string(X, "\t", "", [Id, P|_]) ), ( atom_string(IdA, Id), atom_string(PA, P), assertz(groupe(IdA, PA)) )),
    read_file_to_string(L, SL, [encoding(utf8)]), split_string(SL, "\n", "", [_|Ls]),
    open(S, write, O, [encoding(utf8)]), format(O, "notation\tlangue\tgroupe\tpartition~n", []),
    forall(( member(X, Ls), split_string(X, "\t", "", [N, Lg|_]) ),
           ( atom_string(NA, N), ( ancetre_groupe(NA, Gr, Pa) -> true ; Gr = '?', Pa = inconnue ), format(O, "~w\t~w\t~w\t~w~n", [N, Lg, Gr, Pa]) )),
    close(O).
ancetre_groupe(N, G, P) :-
    findall(Pa, enfant(Pa, N, _), Ps0), sort(Ps0, Ps),
    (   Ps == [] -> G = racine(N), groupe(N, P)
    ;   composante(Ps, Ps, C), msort(C, [G|_]), groupe(G, P)
    ).
% la composante connexe des parents : d'un parent à ses enfants, des enfants à leurs autres parents, jusqu'à stabilité
composante([], Vus, Vus).
composante([P|F], Vus, C) :-
    findall(Q, ( enfant(P, E, _), enfant(Q, E, _), \+ memberchk(Q, Vus) ), Qs0), sort(Qs0, Qs),
    append(Vus, Qs, Vus1), append(F, Qs, F1), composante(F1, Vus1, C).
