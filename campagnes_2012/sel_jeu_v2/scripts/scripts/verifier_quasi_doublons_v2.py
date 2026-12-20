"""Contrôle indépendant du tirage : mesure TOUTES les paires du réservoir v2 (inclusion de 5-grammes de mots, sans plafond de fréquence) et compare à la liste du 19/12.

    python3 -I verifier_quasi_doublons_v2.py RESERVOIR_V2_JSONL RESERVOIR_V1_JSONL SORTIE.json

Rapporte : paires à inclusion >= 0,5 (attendu : 0), paires entre 0,3 et 0,5 (sensibilité), Jaccard maximal ; textes du réservoir v1 absents de v2 (retirés) par source.
Même fonction de n-grammes que le tirage (commun_texte.shingles) mais aucune réutilisation de la classe du tirage (calcul réécrit).
"""
import collections
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import jetons, shingles  # noqa: E402


def paires(rs, seuils=(0.5, 0.3)):
    sh = [shingles(jetons(r["texte"])) for r in rs]
    idx = collections.defaultdict(list)
    out = {s: [] for s in seuils}
    jmax = 0.0
    for i, s in enumerate(sh):
        hits = collections.Counter()
        for x in s:
            for j in idx.get(x, ()):
                hits[j] += 1
        for j, c in hits.items():
            m = c / min(len(s), len(sh[j]))
            for t in seuils:
                if m >= t:
                    out[t].append((rs[j]["id"], rs[i]["id"], round(m, 3)))
            jmax = max(jmax, c / (len(s) + len(sh[j]) - c))
        for x in s:
            idx[x].append(i)
    return out, jmax


def main(v2, v1, sortie):
    r2 = [json.loads(l) for l in open(v2, encoding="utf-8")]
    r1 = [json.loads(l) for l in open(v1, encoding="utf-8")]
    out, jmax = paires(r2)
    ids2 = {r["id"] for r in r2}
    retires = [r for r in r1 if r["id"] not in ids2]
    res = {"textes_v2": len(r2), "paires_inclusion_ge_0.5": len(out[0.5]), "exemples_ge_0.5": out[0.5][:10], "paires_inclusion_ge_0.3": len(out[0.3]),
           "jaccard_maximal": round(jmax, 3), "textes_v1": len(r1), "textes_v1_retires_de_v2": len(retires),
           "textes_v1_retires_par_source": dict(collections.Counter(r["source"] for r in retires)),
           "textes_v1_conserves": len(r1) - len(retires)}
    # nombre d'objets représentés plus d'une fois
    objets = collections.Counter(r.get("objet", r["id"]) for r in r2)
    res["objets_en_double"] = sum(1 for v in objets.values() if v > 1)
    json.dump(res, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(json.dumps(res, ensure_ascii=False))
    with open(os.path.splitext(sortie)[0] + "_retires_v1.tsv", "w", encoding="utf-8") as f:
        f.write("id\n")
        for r in retires:
            f.write(r["id"] + "\n")


if __name__ == "__main__":
    main(*sys.argv[1:4])
