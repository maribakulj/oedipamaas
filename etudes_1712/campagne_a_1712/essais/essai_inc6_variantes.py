"""Simulation (brouillon de l'architecte) de deux lectures de F-3 (b) : B5 appliquée à INC-6.
   b_couple : INC-6 violée ssi Comp(A), Comp(B) non vides et tout couple de Comp(A) u Comp(B) est relié au sens de B5 (relies_inc5).
   b_arete  : INC-6 calculée sur les composantes du graphe d'alias privé des arêtes réfutées (une arête (U,V) dont les classes
              d'alias certains de U et V sont séparées par un distincts certain).
   L'oracle n'est pas modifié : on remplace, en mémoire et dans ce script seulement, K.comp_alias(i, False) ou la méthode INC-6."""
import sys, itertools
sys.path.insert(0, "/home/user/oedipamaas/tests/oracle")
import oracle_noyau_04 as Q
att = lambda f: ("att", f); prop = lambda f: ("prop", f)
dsg = lambda L_, c, i: ("designe", L_, c, i); exh = lambda L_, c: ("exhaustif", ("designe", L_, c))

def comp_sans_refutees(K, i):
    aretes = [(a, b) for (a, b) in K.ind_alias if not K.distincts_entre(a, b, True)]
    comp = {}
    for (a, b) in aretes:
        u = comp.get(a, {a}) | comp.get(b, {b})
        for x in u: comp[x] = u
    return frozenset(comp.get(i, {i}))

orig = Q.Ctx2.inc_tranche_2
def variante(nom):
    def inc(self, combi, tenues):
        K = self.K
        r = orig(self, combi, tenues)
        if r is None or r[0] != "INC-6":
            return r
        appuis = [c.desig for c in combi if c.desig is not None]
        if nom == "b_arete":
            comp = lambda ret: frozenset(comp_sans_refutees(K, i) for i in ret)
            eff = {}
            for (h, rr, ret) in appuis:
                if ret: eff[rr] = comp(ret) if rr not in eff else eff[rr] & comp(ret)
            for (r1, r2) in tenues:
                if r1 in eff and r2 in eff and len(eff[r1]) == 1 and eff[r1] == eff[r2]:
                    return ("INC-6", r1, r2)
            return None
        if nom == "b_couple":
            comp = lambda ret: frozenset(K.comp_alias(i, False) for i in ret)
            eff = {}
            for (h, rr, ret) in appuis:
                if ret: eff[rr] = comp(ret) if rr not in eff else eff[rr] & comp(ret)
            for (r1, r2) in tenues:
                if r1 in eff and r2 in eff and len(eff[r1]) == 1 and eff[r1] == eff[r2]:
                    u = set().union(*eff[r1])
                    if all(x == y or self.relies_inc5(x, y) for x in u for y in u):
                        return ("INC-6", r1, r2)
            return None
    return inc

cas = {
 "amnon_conflit": ([att(dsg("en","AMNON","i_a")), att(exh("en","AMNON")), att(dsg("en","ABSALOM","i_b")), att(exh("en","ABSALOM")),
                    prop(("alias","i_a","i_b")), att(("distincts","i_a","i_b","bible"))],
                   [("entite","e1","homme","p_1"), ("nom","n1","e1","amnon","p_2"), ("entite","e2","homme","p_3"), ("nom","n2","e2","absalom","p_4"), ("distinct","e1","e2")],
                   ("et", [("nom","x",["AMNON"]), ("nom","y",["ABSALOM"]), ("distincts","x","y")])),
 "saul_clos_alias_refute": ([att(dsg("en","SAUL","i_s")), att(exh("en","SAUL")), att(("distincts","i_s","i_x","src")), prop(("alias","i_s","i_x"))],
                   [("entite","e1","homme","p_1"), ("nom","n1","e1","saul","p_2"), ("entite","e2","homme","p_3"), ("nom","n2","e2","saul","p_4"), ("distinct","e1","e2")],
                   ("et", [("nom","x",["SAUL"]), ("nom","y",["SAUL"]), ("distincts","x","y")])),
}
for n, (es, gf, q) in cas.items():
    k = Q.construire_k(es, "complet", "t2"); g = Q.construire_graphe(gf)
    res = {"contrat": Q.vue(g, k, q, "en", "en", tranche=2).statut, "sans_inc6": Q.vue(g, k, q, "en", "en", tranche=2, inc=(1,2,3,4,5)).statut}
    for v in ("b_couple", "b_arete"):
        Q.Ctx2.inc_tranche_2 = variante(v)
        try:
            k = Q.construire_k(es, "complet", "t2")
            res[v] = Q.vue(g, k, q, "en", "en", tranche=2).statut
        finally:
            Q.Ctx2.inc_tranche_2 = orig
    print(n, res)
