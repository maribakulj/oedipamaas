"""Reconstruit, octet pour octet, les entrées C2-perm et C2-langue de X0-titre à partir de l'entrée commune de R3 et des
correspondances publiées. Vérifié : sha256 égaux à ceux d'EXCLUSIONS.tsv.
Usage : python3 -I reconstruire_entrees.py ENTREE_DEVELOPPEMENT.jsonl CORRESPONDANCE.tsv SORTIE.jsonl"""
import json, sys
src, tsv, dst = sys.argv[1:4]
orig = [json.loads(l) for l in open(src, encoding="utf-8") if l.strip()]
par_id = {o["id"]: o for o in orig}
m = dict(l.rstrip("\n").split("\t") for l in open(tsv, encoding="utf-8").readlines()[1:])
with open(dst, "w", encoding="utf-8") as out:
    for o in orig:
        d = dict(o); d["titre"] = par_id[m[o["id"]]]["titre"]; d["notes_x0"] = "titre de " + m[o["id"]]
        out.write(json.dumps(d, ensure_ascii=False) + "\n")
