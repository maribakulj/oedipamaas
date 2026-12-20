:- use_module(library(sha)).
:- use_module(library(lists)).
run(Dir) :-
    atom_concat(Dir, '/ksa_gen', F), use_module(F),
    forall(( member(Fa,[f1,f2,f3,f4,f5,f6,f7,f8,f9,f10]), member(G,[17120001,17120002,17120003]) ),
      ( ksa_gen:ksa_effectif(Fa,N), N1 is N-1,
        findall(H,(between(0,N1,I), ksa_gen:ksa_gen_cas(Fa,G,I,C), ksa_gen:ksa_empreinte_cas(C,H)),Hs),
        atomic_list_concat(Hs, ',', T), sha_hash(T, Hash, [algorithm(sha256)]), hash_atom(Hash, E),
        format("~w ~w ~w~n",[Fa,G,E]) )).
