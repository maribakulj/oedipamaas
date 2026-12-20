:- consult(e2e).
t :- N = inc6_direct, cas(N, Fs, GF, Q0, _),
    t_harnais:graphe_de(en, GF, G), t_harnais:reconstruire_k(m_r3, N, complet, Fs),
    ligne('N1', en, Q0, aucune, compilee, L), installer_index([L]),
    retractall(codage:familles_justifiees(_)), assertz(codage:familles_justifiees([f])),
    coder(en, G, exhaustif, [k(m_r3), normaliser(non), budget(100000)], R),
    R = [code(_,_,[P|_],_)], print_message(silent, x), portray_clause(P).
:- t.
