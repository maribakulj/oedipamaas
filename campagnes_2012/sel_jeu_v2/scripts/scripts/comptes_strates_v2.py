"""Comptes du réservoir v2 par strate (langue × groupe de genre × genre × établissement × statut d'archivage) et contrôles de cohérence.

    python3 -I comptes_strates_v2.py RESERVOIR_V2_IDS_TSV SORTIE.json
"""
import collections
import csv
import json
import sys

rows = list(csv.DictReader(open(sys.argv[1], encoding="utf-8"), delimiter="\t"))
def cnt(keys):
    c = collections.Counter(tuple(r[k] for k in keys) for r in rows)
    return {" | ".join(k): v for k, v in sorted(c.items())}
out = {"total": len(rows),
       "langue": cnt(["langue"]),
       "langue_x_groupe_de_genre": cnt(["langue", "genre_groupe"]),
       "langue_x_genre": cnt(["langue", "genre"]),
       "langue_x_genre_x_source": cnt(["langue", "genre", "source"]),
       "langue_x_groupe_x_etablissement": cnt(["langue", "genre_groupe", "etablissement"]) if len({r['etablissement'] for r in rows}) < 400 else "trop nombreux : voir le détail par source",
       "langue_x_groupe_x_statut_archivage": cnt(["langue", "genre_groupe", "statut_archivage"]),
       "nombre_etablissements_par_langue_et_groupe": {"%s | %s" % k: len({r['etablissement'] for r in rows if (r['langue'], r['genre_groupe']) == k}) for k in sorted({(r['langue'], r['genre_groupe']) for r in rows})},
       "pilote": sum(1 for r in rows if r["pilote"] == "True"),
       "mots_mediane_par_groupe": {},
       }
import statistics
for k in sorted({(r['langue'], r['genre_groupe'], r['source']) for r in rows}):
    m = [int(r['mots']) for r in rows if (r['langue'], r['genre_groupe'], r['source']) == k]
    out["mots_mediane_par_groupe"]["%s | %s | %s" % k] = {"n": len(m), "mediane": statistics.median(m), "min": min(m), "max": max(m)}
json.dump(out, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps({k: out[k] for k in ("total", "langue", "langue_x_groupe_de_genre", "langue_x_genre_x_source", "langue_x_groupe_x_statut_archivage", "nombre_etablissements_par_langue_et_groupe", "pilote")}, ensure_ascii=False, indent=1))
