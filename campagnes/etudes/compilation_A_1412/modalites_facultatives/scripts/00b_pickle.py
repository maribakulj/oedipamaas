"""Analyse le TSV exporté de l'index et le met en cache (pickle). Usage : python3 -I 00b_pickle.py INDEX.tsv INDEX.pkl"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib
sys.setrecursionlimit(100000)
ix = lib.charger_index(sys.argv[1])
import pickle
pickle.dump(ix, open(sys.argv[2], "wb"))
print(len(ix), "clés (notation, langue) ;", sum(len(v) for v in ix.values()), "lignes")
