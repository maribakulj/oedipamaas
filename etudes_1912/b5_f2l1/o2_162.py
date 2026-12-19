"""Étude B5 / F2-L1 : O2 (worktree, lecture seule) sur les 162 instances « K plus fort que K⁻ », sous Π_tous et Π_∅, K et K⁻.
python3 -I o2_162.py"""
import sys, json, glob, collections
sys.path.insert(0, "/home/user/wt-pr61/tests/oracle")
import oracle_monde_t2 as W
cibles = set(json.load(open("liste_162.json")))
c = collections.Counter(); ex = None
for f in sorted(glob.glob("ksa_f8/generes/f8_*.jsonl")):
    for l in open(f):
        o = json.loads(l)
        if o["instance"] not in cibles: continue
        s = {"x": "e1"}
        r = W.evaluer_instance(o, s, "tous"); rv = W.evaluer_instance(o, s, "vide"); rm = W.evaluer_instance(W.k_moins(o), s, "tous")
        tc = "post" if any(d["fondement"]["genre"] == "postulat" for d in o["vue"]) else "att"
        ta = sorted({d["fondement"].get("nature") for d in o["vue"] if d["type"] == "alias"})
        c[(r["verdict"], rv["verdict"], rm["verdict"], r["nb_mondes"] == rm["nb_mondes"], tc, tuple(ta))] += 1
        ex = ex or (o["instance"], r)
print(sum(c.values()), "instances")
for k, v in sorted(c.items()): print(v, "verdict Pi_tous, Pi_vide, K- Pi_tous, mêmes mondes K/K-, clôtures, alias :", k)
print("exemple :", ex)
