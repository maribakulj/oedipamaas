/* Sonde d'audit (hors dépôt) : ce que le K par défaut de la commande (adaptateur_historique) dit de « sacrifice »,
   « sacrifier » vers « kill », « tuer », « killing ». Aucune phrase : une lecture de K. */
:- initialization(main, main).
main :-
    current_prolog_flag(argv, [Src, Base]),
    forall(member(F, ['wordnet.qlf', 'ressources.qlf']), ( directory_file_path(Base, F, P), load_files(P, [redefine_module(true)]) )),
    atom_concat(Src, '/oedipamaas/k/adaptateur_historique.pl', A), use_module(A),
    K = adaptateur_historique,
    forall(member(L-C-W-Cible, [en-v-sacrifice-kill, fr-v-sacrifier-tuer, en-n-sacrifice-killing, fr-n-sacrifice-meurtre]),
       ( findall(N, K:sens(L, C, W, N), Ns), findall(T, K:sens(L, C, Cible, T), Ts),
         format("~w ~w ~w : sens ~w ; ~w (~w) : ~w~n", [L, C, W, Ns, Cible, L, Ts]),
         forall(( member(N, Ns), member(T, Ts), chemin(K, N, T, Ch) ),
                ( findall(Fd, ( member(X-Y, Ch), K:fondement(inclus(X, Y), Fd) ), Fds),
                  format("   ~w ~~> ~w par ~w ; fondements ~q~n", [N, T, Ch, Fds]) )),
         forall(member(N, Ns), ( K:fondement(sens(L, C, W, N), F0) -> format("   fondement de sens(~w,~w,~w,~w) : ~q~n", [L,C,W,N,F0]) ; true )) )).
chemin(K, A, B, Ch) :- chemin_(K, A, B, [A], Ch0), !, Ch = Ch0.
chemin_(_, A, A, _, []).
chemin_(K, A, B, Vus, [A-X|R]) :- K:inclus(A, X), \+ memberchk(X, Vus), length(Vus, Lg), Lg < 12, chemin_(K, X, B, [X|Vus], R).
