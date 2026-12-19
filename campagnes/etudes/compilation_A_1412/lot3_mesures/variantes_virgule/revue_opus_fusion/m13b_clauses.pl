/* m13b_clauses.pl : pour chaque paire « dans » de D_M1 v3 du développement seul (partition_toutes.tsv : groupes.tsv
   et enfant/3), la clause de m13 (b) qui l admet, et si I a un dépendant conj après J. Comptes seulement.
   swipl -q -f none m13b_clauses.pl -- INDEX LIBELLES PARTITION */
:- encoding(utf8).
:- consult('domaine_m1_v3_sans_init.pl').
:- initialization(principal, main).
clause_m13b(Ts, I, J, Forme, C) :-
    findall(K7, sous_arbre_tous(Ts, J, K7), SJ), max_list(SJ, E), W is E + 1,
    (   \+ memberchk(t(W, _, _, _, _), Ts) -> C = fin
    ;   memberchk(t(W, _, 'PUNCT', _, _), Ts) -> C = w_ponct
    ;   E > J, memberchk(t(E, _, 'PUNCT', _, _), Ts) -> C = e_ponct
    ;   sous_arbre(Ts, I, W) -> C = w_sous_I
    ;   Forme == contigue -> C = w_sous_hI
    ;   C = aucune ).
dev(N, L) :- dev_(N, L), !.
principal :- current_prolog_flag(argv, [Idx, Lib, Part]),
    read_file_to_string(Part, SP, []), split_string(SP, "\n", "", Ls),
    forall(( member(Lg, Ls), split_string(Lg, "\t", "", [N0, L0, _, "developpement"]) ),
           ( atom_string(N, N0), atom_string(L, L0), assertz(dev_(N, L)) )),
    load_files(Lib, [module(libelles_lus), if(not_loaded)]),
    read_file_to_terms(Idx, Ts0, [encoding(utf8)]),
    findall(Forme-C-Conj, ( member(requete_compilee(N, L, _, requete(_, Qs), _, _, Rs, _), Ts0), dev(N, L),
        sub_term(meme(v(A), v(B)), Qs), \+ commune(Qs, A, B),
        libelles_lus:partie(N, L, 1, _, _, _, Ph),
        conditions(Qs, Rs, L, Ph, A, B, _, _, []),
        pos(A, P, Ia), pos(B, P, Ib), I is min(Ia, Ib), J is max(Ia, Ib),
        nth1(P, Ph, phrase(Ms)), findall(t(K, F, U, H, D), member(mot(K, F, _, U, _, H, D, _, _), Ms), Ts),
        ( member(t(K5, _, 'PUNCT', _, _), Ts), K5 > I, K5 < J -> Forme = ponctuee ; Forme = contigue ),
        clause_m13b(Ts, I, J, Forme, C),
        ( member(t(Kc, _, _, I, Dc), Ts), Kc > J, sub_atom(Dc, 0, _, _, conj) -> Conj = conj_I_apres_J ; Conj = sans_conj ) ), Xs),
    msort(Xs, S), clumped(S, Cs), forall(member(K-V, Cs), format("~w\t~w~n", [V, K])).
