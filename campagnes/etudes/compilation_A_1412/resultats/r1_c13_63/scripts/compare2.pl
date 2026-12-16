% classification des changements et témoins : swipl compare2.pl -- AVANT APRES SORTIE_DIR
:- initialization(main, main).
:- use_module(library(lists)).
:- dynamic av/9, ap/9.
lire(F, Pred) :- setup_call_cleanup(open(F, read, S, [encoding(utf8)]), lire_(S, Pred, 1), close(S)).
lire_(S, Pred, I) :- read_term(S, T, []),
    (   T == end_of_file -> true
    ;   T = requete_compilee(N, L, Ty, Su, Ne, St, Rs, Fa) -> G =.. [Pred, I, N, L, Ty, Su, Ne, St, Rs, Fa], assertz(G), I1 is I + 1, lire_(S, Pred, I1)
    ;   lire_(S, Pred, I) ).
nom(R, N) :- compound(R), !, functor(R, N, _).
nom(R, R).
corr(N) :- memberchk(N, [non_couvert, aspect_non_lu, coordination_non_resolue, contexte_coupe, exclusion_non_representee, residuel_non_represente,
                          sujet_du_genre_non_representable, difference_non_lue, reference_textuelle, possessif_non_lie, groupe_lu_comme_union]).
voisin(N) :- memberchk(N, [collision_de_soeurs, divergence_des_langues]).

main :-
    current_prolog_flag(argv, [A, B, Dir]), lire(A, av), lire(B, ap),
    directory_file_path(Dir, 'classification_changements.txt', F1), open(F1, write, O, [encoding(utf8)]),
    % lignes non compilee avant, classées
    findall(Cl, ( av(I,N,L,T,S,Ne,St0,Rs0,Fa), St0 \== compilee, ap(I,N,L,T2,S2,Ne2,St1,Rs1,Fa2),
                  ( (T-S-Ne-St0-Rs0-Fa) == (T2-S2-Ne2-St1-Rs1-Fa2) -> Cl = inchangee
                  ; St1 == compilee -> Cl = devient_compilee
                  ; ( T-S-Ne-St0-Fa) \== (T2-S2-Ne2-St1-Fa2) -> Cl = statut_type_requete_ou_famille_change
                  ; \+ append(Rs0, _, Rs1) -> Cl = raisons_non_prolongees
                  ; findall(X, ( member(R, Rs0), nom(R, X) ), Xs0), sort(Xs0, Xs), forall(member(X, Xs), voisin(X)) -> Cl = partielle_C8_C9_seule_plus_raisons
                  ; findall(X, ( member(R, Rs0), nom(R, X) ), Xs1), sort(Xs1, Xs2), ( member(X, Xs2), corr(X) -> Cl = partielle_par_raison_de_correction_plus_raisons ; Cl = partielle_par_autre_raison_modifiee ) ) ), Cls),
    msort(Cls, Cs), clumped(Cs, Cc),
    format(O, "Lignes non compilee avant (par classe de changement) :~n", []),
    forall(member(C-K, Cc), format(O, "  ~w\t~w~n", [C, K])),
    % compilee avant
    findall(Cl, ( av(I,N,L,T,S,Ne,compilee,Rs0,Fa), ap(I,N,L,T2,S2,Ne2,St1,Rs1,Fa2),
                  ( St1 == compilee -> ( (T-S-Ne-Rs0-Fa) == (T2-S2-Ne2-Rs1-Fa2) -> Cl = compilee_inchangee ; Cl = compilee_modifiee )
                  ; ( T-S-Ne-Fa) \== (T2-S2-Ne2-Fa2) -> Cl = partielle_requete_changee
                  ; \+ append(Rs0, _, Rs1) -> Cl = partielle_raisons_non_prolongees
                  ; St1 == partielle -> Cl = partielle_requete_inchangee_raisons_prolongees
                  ; Cl = autre_statut(St1) ) ), Cls2),
    msort(Cls2, Cs2), clumped(Cs2, Cc2),
    format(O, "Lignes compilee avant :~n", []),
    forall(member(C-K, Cc2), format(O, "  ~w\t~w~n", [C, K])),
    % raisons des lignes de C8/C9 seules changees : nouvelle raison par nom
    findall(X, ( av(I,N,L,_,_,_,St0,Rs0,_), St0 \== compilee, ap(I,N,L,_,_,_,St1,Rs1,_), St1 \== compilee, Rs0 \== Rs1, member(R, Rs1), \+ memberchk(R, Rs0), nom(R, X) ), Xs3),
    msort(Xs3, Xs4), clumped(Xs4, Xc),
    format(O, "Raisons ajoutees a des lignes deja non compilee avant (par nom) :~n", []),
    forall(member(X-K, Xc), format(O, "  ~w\t~w~n", [X, K])),
    % exclusifs : raison unique ajoutee
    findall(L-X, ( av(I,_,L,_,_,_,compilee,Rs0,_), ap(I,_,_,_,_,_,partielle,Rs1,_), findall(Y, ( member(R, Rs1), \+ memberchk(R, Rs0), nom(R, Y) ), Ys0), sort(Ys0, [X]) ), Ex),
    msort(Ex, Ex1), clumped(Ex1, Exc),
    format(O, "Lignes compilee -> partielle dont UNE SEULE raison (par nom) a ete ajoutee (L-raison) :~n", []),
    forall(member(X-K, Exc), format(O, "  ~w\t~w~n", [X, K])),
    close(O),
    % temoins
    directory_file_path(Dir, 'temoins.tsv', F2), open(F2, write, O2, [encoding(utf8)]),
    format(O2, "notation\tlangue\tattendu\tavant\tapres\traisons_apres~n", []),
    forall(temoin(N, L, Att),
           ( ( av(_,N,L,_,_,_,S0,_,_) -> true ; S0 = absent ), ( ap(_,N,L,_,_,_,S1,R1,_) -> true ; S1 = absent, R1 = [] ),
             ( Att == S1 -> Ok = ok ; Ok = 'ECART' ),
             format(O2, "~w\t~w\t~w\t~w\t~w\t~w\t~q~n", [N, L, Att, S0, S1, Ok, R1]) )),
    close(O2).

% (notation, langue, statut attendu)
temoin('11P1184', fr, partielle). temoin('11L61', en, partielle). temoin('11D3279', en, compilee).
temoin('49G83', en, partielle). temoin('61E', fr, partielle). temoin('47B211', fr, partielle).
temoin('34B121', fr, partielle). temoin('41C331', fr, partielle). temoin('42B541', fr, partielle).
temoin('11H(FOURTEEN HOLY HELPERS)', en, partielle). temoin('11H(FOURTEEN HOLY HELPERS)', fr, partielle).
temoin('98B(SEVEN SAGES)', en, partielle). temoin('98B(SEVEN SAGES)', fr, partielle).
temoin('31A4191', en, partielle). temoin('31A2611', en, partielle). temoin('92A', en, partielle).
temoin('26C4', en, compilee). temoin('41C745', en, compilee). temoin('11F46', en, compilee). temoin('11E', fr, compilee).  % un mot à trait d'union couvert par un seul atome
temoin('41B2', en, compilee). temoin('41B2', fr, compilee).
% § 6.3 : contre-exemples de la revue (partielle attendue), témoins négatifs C10 (compilee), R3, C11
temoin('94B231', en, partielle). temoin('94B231', fr, partielle). temoin('71C1113', en, partielle). temoin('71C1113', fr, partielle).
temoin('12C13(OSIRIS)681', en, partielle). temoin('98B(NERO)52', en, partielle). temoin('73F27221', en, partielle).
temoin('11H(CHRISTOPHER)52', en, partielle).
temoin('42B', en, compilee). temoin('42B', fr, compilee).
temoin('45B54', fr, partielle). temoin('45B54', en, partielle).
temoin('11H(JOHN & PAUL)', en, partielle). temoin('11H(JOHN & PAUL)', fr, partielle).
temoin('11H(CRISPIN & CRISPINIAN)', en, partielle). temoin('11H(CRISPIN & CRISPINIAN)', fr, partielle).
temoin('11H(COSMAS & DAMIAN)', en, partielle). temoin('11H(CYRICUS & JULITTA)', en, partielle). temoin('11H(GERVASE & PROTASE)', fr, partielle).
temoin('11H(ANDREW)', en, compilee). temoin('11H(ANDREW)', fr, compilee). temoin('11H(AMAND)', fr, compilee). temoin('82A(ORLANDO)', fr, compilee).
