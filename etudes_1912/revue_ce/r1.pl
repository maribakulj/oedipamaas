:- consult(e2e).
:- forall(member(N,[inc6_direct,inc6_chemin,inc6_direct_non_vide,f2_l1,l1_trois,direct_isole,temoin_neutre,temoin_amnon,chemin_sans_arete]), ( e2e(N, complet) -> true ; format("ECHEC ~w~n",[N]))).
