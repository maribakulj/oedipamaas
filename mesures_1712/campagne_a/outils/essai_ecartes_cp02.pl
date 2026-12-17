:- use_module('/tmp/wt-ca/tests/plunit/campagne_a/ksa_instances').
:- use_module('/tmp/wt-ca/tests/plunit/campagne_a/ksa_harnais').
:- use_module('/tmp/wt-ca/tests/plunit/campagne_a/ksa_k').
:- use_module('/tmp/wt-ca/oedipamaas/socle/sortie_noyau', []).
:- use_module('/tmp/wt-ca/oedipamaas/socle/codage', []).
:- use_module(library(json)).
t :- ksa_instances_du_cas(cp_02, Is), member(I, Is), get_dict(mode, I, complet), !,
   get_dict(id, I, Id), get_dict(mode, I, Mode), get_dict(marques, I, Ms), get_dict(lt, I, LT), get_dict(lq, I, LQ), get_dict(graphe, I, G0), get_dict(requete, I, Q),
   Q = requete(_, F), get_dict(cas, I, Cas),
   ksa_k:ksa_k_temporaire(Id, Mode, Ms, [prov(ksa_cas:ksa_prov), prov_conteste(ksa_cas:ksa_prov_conteste)], user:s(Cas, LT, LQ, G0, F)).
s(Cas, LT, LQ, G0, F, K) :-
   ksa_harnais:ksa_graphe_de(LT, G0, G),
   ksa_harnais:installer_index(Cas, LQ, F, Sauve),
   codage:coder(LQ, G, exhaustif, [k(K), normaliser(non)], R),
   sortie_noyau:kctx_de(K, "tests", KC),
   sortie_noyau:codes_vers_json(LQ, reglage(300000, 30000, [], []), R, KC, sortie(Js, Ecartes, _, _)),
   ksa_harnais:retablir_index(Sauve),
   forall(member(E, Ecartes), ( json_write_dict(current_output, E, [width(0)]), nl )),
   forall(member(J, Js), ( dict_pairs(J, _, Ps), pairs_keys(Ps, Ks), print(Ks), nl )).
:- initialization((t, halt)).
