"""Compare selectivite.json (nouveau) à celui d'un ancien dossier. python3 -I comparer_selectivite.py NOUVEAU ANCIEN -> NOUVEAU/selectivite_comparaison.md"""
import json, pathlib, sys
N, A = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
n = json.loads((N / "selectivite.json").read_text(encoding="utf-8")); a = json.loads((A / "selectivite.json").read_text(encoding="utf-8"))
md = ["# Sélectivité : 6f09031 contre 3eccd53 (pas 1, 200 fiches ; entre parenthèses : 3eccd53 quand différent)", "",
      "| config | langue | texte | codes conclus (somme) | moyenne | médiane | p90 | max | visée conclue | interrompus |", "|---|---|---|---|---|---|---|---|---|---|"]
def c(x, y):
    return str(x) if x == y else f"{x} ({y})"
for k in n:
    for l in ("fr", "en"):
        for g in ("positif", "negatif", "indetermine"):
            x, y = n[k]["par_langue"][l][g], a[k]["par_langue"][l][g]
            px, py = x["par_texte"], y["par_texte"]
            md.append(f"| {k} | {l} | {g} | {c(x['codes_conclus_total'], y['codes_conclus_total'])} | {c(px['moyenne'], py['moyenne'])} | {c(px['mediane'], py['mediane'])} | "
                      f"{c(px['p90'], py['p90'])} | {c(px['max'], py['max'])} | {c(x['notation_visee_conclue'], y['notation_visee_conclue'])} | "
                      f"{c(sum(x['interrompus_ou_erreurs'].values()), sum(y['interrompus_ou_erreurs'].values()))} |")
md += ["", "Interrompus (garde-fou de 300 s de mur par texte) : voir `interrompus_ou_erreurs` dans selectivite.json.", ""]
(N / "selectivite_comparaison.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print("\n".join(md))
