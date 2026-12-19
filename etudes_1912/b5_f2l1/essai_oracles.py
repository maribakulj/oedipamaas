"""Étude B5 / F2-L1 (architecte formel, 19/12) : les témoins minimaux d'essai_limites.pl rejoués sur O1 (oracle du contrat,
statut sous K et sous K⁻) et sur O2 (oracle sémantique : S-vraie, vide, nombre de mondes, sous Π_tous).
    python3 -I essai_oracles.py
Aucun fichier du dépôt n'est modifié ; les oracles du worktree sont importés en lecture."""
import sys
sys.path.insert(0, "/home/user/wt-pr61/tests/oracle")
import oracle_noyau_04 as Q          # O1
import oracle_monde_t2 as W          # O2

att = lambda f: ("att", f)
prop = lambda f: ("prop", f)
dsg = lambda c, i: ("designe", "en", c, i)
exh = lambda c: ("exhaustif", ("designe", "en", c))


def clos(c, iz):
    return [att(dsg(c, i)) for i in iz] + [att(exh(c))]


DG = [("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "david", "p_2"), ("nom", "n2", "e1", "goliath", "p_3")]
QDG = ("et", [("nom", "x", ["DAVID"]), ("nom", "x", ["GOLIATH"])])
G6 = [("entite", "e1", "homme", "p_1"), ("nom", "n1", "e1", "abel", "p_2"), ("nom", "n2", "e1", "cain", "p_3"),
      ("entite", "e2", "homme", "p_4"), ("nom", "n3", "e2", "seth", "p_5"), ("distinct", "e1", "e2")]
Q6 = ("et", [("nom", "x", ["ABEL"]), ("nom", "x", ["CAIN"]), ("nom", "y", ["SETH"]), ("distincts", "x", "y")])
B6 = clos("ABEL", ["i_a", "i_p"]) + clos("CAIN", ["i_a", "i_q"]) + clos("SETH", ["i_a"])
BDG = clos("DAVID", ["i_x"]) + clos("GOLIATH", ["i_y"])

CAS = {
    "f2_l1": (BDG + [prop(("alias", "i_x", "i_i")), prop(("alias", "i_j", "i_y")), att(("distincts", "i_i", "i_j", "src")),
                     prop(("alias", "i_i", "i_j"))], DG, QDG, {"x": "e1"}),
    "l1_trois": (BDG + [prop(("alias", "i_x", "i_m")), prop(("alias", "i_m", "i_y")), att(("distincts", "i_x", "i_m", "src"))],
                 DG, QDG, {"x": "e1"}),
    "chemin_sans_arete": (BDG + [prop(("alias", "i_x", "i_m")), prop(("alias", "i_m", "i_n")), prop(("alias", "i_n", "i_y")),
                                 att(("distincts", "i_x", "i_n", "src"))], DG, QDG, {"x": "e1"}),
    "inc6_direct": (B6 + [prop(("alias", "i_p", "i_q")), att(("distincts", "i_p", "i_q", "src"))], G6, Q6, {"x": "e1", "y": "e2"}),
    "inc6_chemin": (B6 + [prop(("alias", "i_p", "i_m")), prop(("alias", "i_m", "i_n")), prop(("alias", "i_n", "i_q")),
                          att(("distincts", "i_m", "i_n", "src"))], G6, Q6, {"x": "e1", "y": "e2"}),
    "inc6_direct_non_vide": (clos("ABEL", ["i_a", "i_p", "i_r"]) + clos("CAIN", ["i_a", "i_q", "i_r"]) + clos("SETH", ["i_a"])
                             + [prop(("alias", "i_a", "i_r")), prop(("alias", "i_p", "i_q")), att(("distincts", "i_p", "i_q", "src"))],
                             G6, Q6, {"x": "e1", "y": "e2"}),
    "cc_sur_approx": (BDG + [prop(("alias", "i_x", "i_y")), prop(("alias", "i_y", "i_m")), att(("distincts", "i_x", "i_m", "src"))],
                      DG, QDG, {"x": "e1"}),
}


def vue_o2(es):
    out = []
    for m, f in es:
        fo = {"genre": "attestee"} if m == "att" else {"genre": "hypothese"}
        if f[0] == "exhaustif":
            out.append({"type": "exhaustif", "args": [f[1][1], f[1][2]], "fondement": fo})
        else:
            out.append({"type": f[0], "args": list(f[1:]), "fondement": fo})
    return out


def graphe_o2(gs):
    out = []
    for g in gs:
        if g[0] == "entite":
            out.append({"t": "entite", "id": g[1]})
        elif g[0] == "nom":
            out.append({"t": "nom", "id": g[1], "entite": g[2], "nom": g[3], "porteur": g[4], "enonciateur": None, "conteste": False})
        elif g[0] == "distinct":
            out.append({"t": "distinct", "a": g[1], "b": g[2]})
    return out


def req_o2(q):
    if q[0] == "nom":
        return {"op": "nom", "x": q[1], "cles": q[2]}
    if q[0] in ("distincts", "meme"):
        return {"op": q[0], "x": q[1], "y": q[2]}
    return {"op": q[0], "args": [req_o2(a) for a in q[1]]}


for nom, (es, gs, q, sigma) in CAS.items():
    g = Q.construire_graphe(gs)
    v = Q.vue(g, Q.construire_k(es, "complet", "t2"), q, "en", "en", tranche=2)
    cas = {"id": nom, "LT": "en", "LQ": "en", "vue": vue_o2(es),
           "cles": {x[3]: x[3].upper() for x in gs if x[0] == "nom"}, "graphe": graphe_o2(gs), "requete": req_o2(q)}
    refs = W.aretes_refutees(cas)
    km = W.k_moins(cas)
    es_m = [e for e in es if not (e[0] == "prop" and e[1][0] == "alias" and (tuple(e[1][1:]) in refs or tuple(e[1][1:][::-1]) in refs))]
    vm = Q.vue(g, Q.construire_k(es_m, "complet", "t2"), q, "en", "en", tranche=2)
    B = dict(W.BORNES_DEFAUT, atomes_requete=4)   # borne des cas GÉNÉRÉS (§ 3.1) élargie pour l'essai : la sémantique du § 2.0 n'a pas de borne
    r = W.evaluer_instance(cas, sigma, "tous", bornes=B)
    rm = W.evaluer_instance(km, sigma, "tous", bornes=B)
    print(f"{nom}: O1 K {v.statut} | O1 K- {vm.statut} | O2 refutees {refs} | O2 Pi_tous: "
          f"{ {k: r[k] for k in r if k in ('vide', 's_vraie', 's_fausse', 'nb_mondes', 'verdict')} } | K- : "
          f"{ {k: rm[k] for k in rm if k in ('vide', 's_vraie', 'nb_mondes', 'verdict')} }")
