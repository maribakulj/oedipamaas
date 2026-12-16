"""Tableau de synthèse des variantes (M1 ; M2 confirme le français) pour LISEZMOI.md.   python3 -I synthese_variantes.py SORTIE_DIR"""
import collections, json, sys
S = sys.argv[1]
c = json.load(open(S + "/q4_variantes_conclusions.json", encoding="utf-8"))["conclusions"]
s = json.load(open(S + "/q4_variantes_selectivite.json", encoding="utf-8"))
def ref(ls):
    p = [x for x in ls if not x["garde"]]
    k = collections.Counter(x["reference"] for x in p)
    return f"{len(p)} (réf. établie {k.get('etablie', 0)})"
def st(x):
    return f"{x['moyenne']}/{x['mediane']}/{x['p90']}/{x['max']}"
md = ["| variante | fr gardées /19 ; perdues (dont réf. `etablie`) | en gardées /31 ; perdues (dont réf. `etablie`) | codes par texte fr positif moy/méd/p90/max | fr négatif | fr indéterminé | codes par texte en positif moy/méd/p90/max | visée conclue fr pos (base 12) | visée conclue en pos (base 12) |", "|---|---|---|---|---|---|---|---|---|"]
for nom in c:
    fr = [x for x in c[nom] if x["langue"] == "fr"]; en = [x for x in c[nom] if x["langue"] == "en"]
    f, e = s[nom]["fr"], s[nom]["en"]
    md.append(f"| {nom} | {sum(x['garde'] for x in fr)} ; {ref(fr)} | {sum(x['garde'] for x in en)} ; {ref(en)} | {st(f['positif']['codes_conclus'])} | {st(f['negatif']['codes_conclus'])} | {st(f['indetermine']['codes_conclus'])} | {st(e['positif']['codes_conclus'])} | {f['positif']['visee_conclue']} | {e['positif']['visee_conclue']} |")
open(S + "/synthese_variantes.md", "w", encoding="utf-8").write("\n".join(md) + "\n")
print("\n".join(md))
