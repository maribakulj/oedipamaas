"""Recoupement, sur l'oracle 0.4 de tranche 2, de quelques attendus du § 2.5 écrits d'après le contrat (CA-01, CA-04, CA-06, CH-01, CI-01, CI-02)."""
import sys
sys.path.insert(0, "/home/user/oedipamaas/tests/oracle")
import oracle_noyau_04 as Q
att = lambda f: ("att", f); prop = lambda f: ("prop", f); post = lambda i, f: ("post", i, f)
dsg = lambda L_, c, i: ("designe", L_, c, i); exh = lambda L_, c: ("exhaustif", ("designe", L_, c))
gD = Q.construire_graphe([("entite","e1","homme","p_1"), ("nom","n1","e1","david","p_2")]); qD = ("nom","x",["DAVID"])
gP = Q.construire_graphe([("entite","e1","homme","p_1"), ("nom","n1","e1","paris","p_2")]); qP = ("nom","x",["PARIS"])
gPi = Q.construire_graphe([("entite","e1","homme","p_1"), ("nom","n1","e1","pierre","p_2")]); qPe = ("nom","x",["PETER"])
def montre(n, es, g, q, LT="en", LQ="en", mode="complet"):
    try:
        v = Q.vue(g, Q.construire_k(es, mode, "t2"), q, LT, LQ, tranche=2)
        hs = min((h for _, _, h in v.certifiables), key=len) if v.certifiables else None
        print(n, mode, v.statut, hs)
    except Exception as e:
        print(n, mode, "ERREUR", type(e).__name__, e)
montre("CA-01", [att(dsg("en","DAVID","i_d"))], gD, qD)
montre("CA-04", [att(dsg("en","DAVID","i_d")), prop(exh("en","DAVID"))], gD, qD)
ca06 = [att(dsg("en","DAVID","i_d")), prop(dsg("en","DAVID","i_e")), post("p", exh("en","DAVID"))]
montre("CA-06", ca06, gD, qD); montre("CA-06", ca06, gD, qD, mode="attestees_seules")
montre("CA-07", [att(dsg("en","DAVID","i_d")), prop(dsg("en","DAVID","i_e")), att(exh("en","DAVID"))], gD, qD)
montre("CH-01", [att(dsg("en","PARIS","i_ville")), att(dsg("en","PARIS","i_berger")), att(exh("en","PARIS"))], gP, qP)
montre("CI-01", [att(dsg("fr","PIERRE","i_p")), att(exh("fr","PIERRE")), att(dsg("en","PETER","i_p"))], gPi, qPe, "fr", "en")
montre("CI-02", [att(dsg("fr","PARIS","i_ville")), att(dsg("en","PARIS","i_berger")), att(exh("en","PARIS"))], gP, qP, "fr", "en")
montre("CI-02-sans-clotures", [att(dsg("fr","PARIS","i_ville")), att(dsg("en","PARIS","i_berger"))], gP, qP, "fr", "en")
