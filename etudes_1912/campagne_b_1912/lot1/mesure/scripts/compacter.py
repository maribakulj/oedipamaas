#!/usr/bin/env python3
"""Reconstruit RES/ETAT/compact.jsonl à partir des sorties brutes déjà écrites (brut/s*.jsonl.gz, .jsonl, .partiel) : sert à mesurer sur ce qui est
déjà traité sans attendre la fin de lancer_commande.py. Usage : python3 -I compacter.py RES_DIR/ETAT [SORTIE.jsonl]"""
import sys, os, glob, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lancer_commande import lire
d = sys.argv[1]; res = {}
for p in sorted(glob.glob(os.path.join(d, 'brut', 's*.jsonl.gz')) + glob.glob(os.path.join(d, 'brut', 's*.jsonl')) + glob.glob(os.path.join(d, 'brut', 's*.jsonl.partiel'))):
    try: res.update(lire(p))
    except FileNotFoundError: pass   # renommé ou compressé entre le glob et la lecture : relu au prochain passage
out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(d, 'compact_partiel.jsonl')
with open(out, 'w', encoding='utf-8') as g:
    for i, r in res.items(): g.write(json.dumps(r, ensure_ascii=False) + '\n')
print(out, len(res))
