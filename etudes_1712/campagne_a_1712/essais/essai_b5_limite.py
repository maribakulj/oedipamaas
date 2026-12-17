import sys
sys.path.insert(0, "/home/user/oedipamaas/tests/oracle")
import oracle_noyau_04 as Q
att = lambda f: ("att", f); prop = lambda f: ("prop", f)
dsg = lambda L_, c, i: ("designe", L_, c, i); exh = lambda L_, c: ("exhaustif", ("designe", L_, c))
base = [att(dsg("en","DAVID","i_x")), att(exh("en","DAVID")), att(dsg("en","GOLIATH","i_y")), att(exh("en","GOLIATH")),
        prop(("alias","i_x","i_i")), prop(("alias","i_j","i_y")), att(("distincts","i_i","i_j","src"))]
g = Q.construire_graphe([("entite","e1","homme","p_1"), ("nom","n1","e1","david","p_2"), ("nom","n2","e1","goliath","p_3")])
q = ("et", [("nom","x",["DAVID"]), ("nom","x",["GOLIATH"])])
for n, es in {"sans_arete_refutee": base, "avec_arete_refutee": base + [prop(("alias","i_i","i_j"))],
              "conflit_direct_isole": [att(dsg("en","DAVID","i_x")), att(exh("en","DAVID")), att(dsg("en","GOLIATH","i_y")), att(exh("en","GOLIATH")),
                                        att(("distincts","i_x","i_y","src")), prop(("alias","i_x","i_y"))],
              "temoin_sans_alias": [att(dsg("en","DAVID","i_x")), att(exh("en","DAVID")), att(dsg("en","GOLIATH","i_y")), att(exh("en","GOLIATH"))]}.items():
    k = Q.construire_k(es, "complet", "t2")
    v = Q.vue(g, k, q, "en", "en", tranche=2)
    Q.Ctx2.B5 = False
    try: v0 = Q.vue(g, Q.construire_k(es, "complet", "t2"), q, "en", "en", tranche=2)
    finally: Q.Ctx2.B5 = True
    print(n, v.statut, "| sans B5 :", v0.statut)
