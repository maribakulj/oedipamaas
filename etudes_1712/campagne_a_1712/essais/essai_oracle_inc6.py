import sys
sys.path.insert(0, "/home/user/oedipamaas/tests/oracle")
import oracle_noyau_04 as Q
att = lambda f: ("att", f); prop = lambda f: ("prop", f)
dsg = lambda L_, c, i: ("designe", L_, c, i); exh = lambda L_, c: ("exhaustif", ("designe", L_, c))
base = [att(dsg("en", "AMNON", "i_a")), att(exh("en", "AMNON")), att(dsg("en", "ABSALOM", "i_b")), att(exh("en", "ABSALOM"))]
ks = {"sans_alias": base, "alias_prop": base + [prop(("alias", "i_a", "i_b"))],
      "conflit": base + [prop(("alias", "i_a", "i_b")), att(("distincts", "i_a", "i_b", "bible"))]}
g = Q.construire_graphe([("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "amnon", "p_2"),
                         ("entite", "e2", "homme", "p_3"), ("nom", "n2", "e2", "absalom", "p_4"), ("distinct", "e1", "e2")])
q = ("et", [("nom", "x", ["AMNON"]), ("nom", "y", ["ABSALOM"]), ("distincts", "x", "y")])
for n, es in ks.items():
    for mode in ("complet", "attestees_seules"):
        k = Q.construire_k(es, mode, "t2")
        print(n, mode, Q.vue(g, k, q, "en", "en", tranche=2).statut,
              "| sans INC-6 :", Q.vue(g, k, q, "en", "en", tranche=2, inc=(1, 2, 3, 4, 5)).statut)
