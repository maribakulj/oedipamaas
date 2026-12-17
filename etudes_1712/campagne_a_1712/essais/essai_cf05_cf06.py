"""Attendus du contrat (lecture de l'oracle 0.4 de tranche 2) pour deux cas ciblés de F-2 : un alias proposé que K réfute,
   face à une réfutation documentaire de `meme` (CF-05) et à une distinction documentaire (CF-06)."""
import sys
sys.path.insert(0, "/home/user/oedipamaas/tests/oracle")
import oracle_noyau_04 as Q
att = lambda f: ("att", f); prop = lambda f: ("prop", f)
dsg = lambda L_, c, i: ("designe", L_, c, i); exh = lambda L_, c: ("exhaustif", ("designe", L_, c))
base = [att(dsg("en","DAVID","i_d")), att(exh("en","DAVID")), att(dsg("en","GOLIATH","i_g")), att(exh("en","GOLIATH")),
        att(("distincts","i_d","i_g","bible"))]
g = Q.construire_graphe([("entite","e1","homme","p_1"), ("nom","n1","e1","david","p_2"), ("entite","e2","homme","p_3"), ("nom","n2","e2","goliath","p_4")])
for qn, q in {"CF-05 meme": ("et", [("nom","x",["DAVID"]), ("nom","y",["GOLIATH"]), ("meme","x","y")]),
              "CF-06 distincts": ("et", [("nom","x",["DAVID"]), ("nom","y",["GOLIATH"]), ("distincts","x","y")])}.items():
    for n, es in {"sans_alias": base, "alias_propose": base + [prop(("alias","i_d","i_g"))]}.items():
        v = Q.vue(g, Q.construire_k(es, "complet", "t2"), q, "en", "en", tranche=2)
        hs = sorted({str(h) for _, _, h in v.certifiables}) if v.certifiables else []
        print(qn, n, v.statut, hs[:1])
