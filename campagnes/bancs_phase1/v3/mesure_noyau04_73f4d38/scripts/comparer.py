"""Compare la mesure c0db07c (ancienne, lecture seule) à la mesure 73f4d38 (nouvelle), par configuration et par langue.

    python3 -I comparer.py ANCIEN_DOSSIER NOUVEAU_DOSSIER

Écrit NOUVEAU_DOSSIER/comparaison_c0db07c_73f4d38.json et .md. Lit les mesures.json et les resultats_*.json des deux dossiers ; n'écrit
que dans le nouveau."""
import collections, json, pathlib, sys

A, N = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
CONFIGS = [("c1", "c1_historique_d30"), ("c2", "c2_historique"), ("c3", "c3_vertical_attestees"), ("c4", "c4_vertical_complet")]
STAT = ["etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "ecartee", "inconnue", "incomplet", "erreur", "sans_requete"]


def paires(d, nom):
    r = json.loads((d / f"resultats_{nom}.json").read_text(encoding="utf-8"))
    out = {}
    for c in r["cas"]:
        for e in c["elements"]:
            out[(c["id"], str(e["n"]))] = {"langue": e["langue"], "statut": e["statut_c"], "ref": e.get("statut_a"),
                                           "noyau": e.get("noyau"), "extrait": e["description"][:90]}
    return out


ma, mn = (json.loads((d / "mesures.json").read_text(encoding="utf-8")) for d in (A, N))
res = {"changements": {}, "comptes": {}, "injustifiees": {}, "omissions": {}}
md = ["# Comparaison c0db07c → 73f4d38", ""]
for c, nom in CONFIGS:
    pa, pn = paires(A, nom), paires(N, nom)
    assert pa.keys() == pn.keys(), (c, len(pa), len(pn))
    ch = []
    for k in sorted(pa):
        if pa[k]["statut"] != pn[k]["statut"]:
            ch.append({"cas": f"{k[0]}#{k[1]}", "langue": pa[k]["langue"], "avant": pa[k]["statut"], "apres": pn[k]["statut"],
                       "reference": pn[k]["ref"], "extrait": pn[k]["extrait"]})
    res["changements"][c] = ch
    for l in ("fr", "en"):
        sa, sn = ma["configurations"][c]["statuts_par_langue"][l], mn["configurations"][c]["statuts_par_langue"][l]
        res["comptes"][f"{c}_{l}"] = {"avant": sa, "apres": sn}
        # injustifiées : mêmes clés que mesures.json
        ia, in_ = ma["configurations"][c]["conclusions_injustifiees"], mn["configurations"][c]["conclusions_injustifiees"]
        res["injustifiees"][f"{c}_{l}"] = {k: {"avant": sum(1 for x in ia[k]["liste"] if x["langue"] == l),
                                              "apres": sum(1 for x in in_[k]["liste"] if x["langue"] == l)} for k in ia}
    for ref in ("ref_etablie", "ref_etablie_sous_hypotheses"):
        res["omissions"][f"{c}_{ref}"] = {"avant": ma["configurations"][c]["omissions"][ref], "apres": mn["configurations"][c]["omissions"][ref]}
json.dump(res, open(N / "comparaison_c0db07c_73f4d38.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

md.append("## 1. Statuts de la condition suffisante, avant → après")
for l in ("fr", "en"):
    md += ["", f"### {l}", "", "| config | " + " | ".join(STAT[:6]) + " | total |", "|---|" + "---|" * 7]
    for c, _ in CONFIGS:
        v = res["comptes"][f"{c}_{l}"]
        md.append(f"| {c} | " + " | ".join(f"{v['avant'].get(s, 0)} → {v['apres'].get(s, 0)}" for s in STAT[:6])
                  + f" | {sum(v['avant'].values())} → {sum(v['apres'].values())} |")
md += ["", "## 2. Conclusions injustifiées (par langue, nombre avant → après)", ""]
cles = list(res["injustifiees"]["c1_en"])
for k in cles:
    md += [f"### {k}", "", "| config | fr | en |", "|---|---|---|"]
    for c, _ in CONFIGS:
        md.append(f"| {c} | " + " | ".join(f"{res['injustifiees'][f'{c}_{l}'][k]['avant']} → {res['injustifiees'][f'{c}_{l}'][k]['apres']}" for l in ("fr", "en")) + " |")
    md.append("")
md += ["## 3. Paires qui changent de statut", ""]
for c, _ in CONFIGS:
    md += [f"### {c} : {len(res['changements'][c])} paires", ""]
    if res["changements"][c]:
        md += ["| paire | langue | avant | après | référence | texte |", "|---|---|---|---|---|---|"]
        for x in res["changements"][c]:
            md.append(f"| {x['cas']} | {x['langue']} | {x['avant']} | {x['apres']} | {x['reference']} | {x['extrait']} |")
    md.append("")
(N / "comparaison_c0db07c_73f4d38.md").write_text("\n".join(md), encoding="utf-8")
print("ok")
