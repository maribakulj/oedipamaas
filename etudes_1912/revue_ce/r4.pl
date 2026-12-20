:- use_module('/home/user/wt-qa1/oedipamaas/k/adaptateur_historique', []).
:- use_module('/home/user/wt-qa1/oedipamaas/socle/alias_refutes').
:- use_module('/home/user/wt-qa1/oedipamaas/socle/satisfaction', []).
t :- K = adaptateur_historique, alias_refutes(K, R0), writeln(R0),
   statistics(cputime,T0), forall(between(1,1000,_), alias_refutes(K,_)), statistics(cputime,T1), D is (T1-T0), format("1000 appels: ~3f s~n",[D]).
:- t.
