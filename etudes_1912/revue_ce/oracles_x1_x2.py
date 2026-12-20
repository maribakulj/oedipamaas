"""Revue sémantique C_E : X1 (INC-6 levée par un chemin réfuté sans arête réfutée) et X2 (F2-L1 + chemin parallèle) sous O1 et O2.
Exécution : python3 -I /home/user/brouillon/revue_ce/oracles_x1_x2.py"""
import sys
sys.path.insert(0, "/home/user/wt-qa1/tests/oracle")
sys.path.insert(0, "/home/user/wt-qa1/tests")
import oracle_noyau_04 as Q
import oracle_monde_t2 as W
import importlib.util
spec = importlib.util.spec_from_file_location("t", "/home/user/wt-qa1/tests/test_oracle_ksa4_cibles.py")
T = importlib.util.module_from_spec(spec)
spec.loader.exec_module(T)

CAS = {
    "x1_inc6_chemin_sans_arete": (T.B6 + [T.ali("i_p", "i_m"), T.ali("i_m", "i_q"), T.dis("i_p", "i_q")], T.G6, T.Q6, T.SIG6),
    "x2_f2l1_plus_chemin": (T.B1 + [T.ali("i_x", "i_i"), T.ali("i_j", "i_y"), T.dis("i_i", "i_j"), T.ali("i_i", "i_j"),
                                    T.ali("i_x", "i_m"), T.ali("i_m", "i_n"), T.ali("i_n", "i_y"), T.dis("i_x", "i_n")], T.G1, T.Q1, T.SIG1),
    "x4_non_monotone": (T.clos("ABEL", ["i_a", "i_p"]) + T.clos("CAIN", ["i_a", "i_q"]) + T.clos("SETH", ["i_b"]) +
                        [T.ali("i_p", "i_q"), T.dis("i_p", "i_q"), T.ali("i_a", "i_b"), T.dis("i_a", "i_b")], T.G6, T.Q6, T.SIG6),
}
for nom, (es, gs, q, sigma) in CAS.items():
    a = Q.analyser(Q.construire_graphe(gs), Q.construire_k(es, "complet", "ksa4"), q, "en", "en")
    cas = T._o2_cas(nom, es, gs, q)
    bornes = dict(W.BORNES_DEFAUT, atomes_requete=4)
    try:
        r = W.evaluer_instance(cas, sigma, "tous", bornes=bornes)
        o2 = (r["nb_mondes"], r["verdict"], r["vide"])
    except Exception as e:  # hors du fragment
        o2 = ("exception", repr(e))
    print(nom, "| O1 K:", a["statut"], "| O1 K-:", a["k_moins"]["statut"], "| aretes refutees:", a["aretes_refutees"], "| O2 (mondes, verdict, vide):", o2)
