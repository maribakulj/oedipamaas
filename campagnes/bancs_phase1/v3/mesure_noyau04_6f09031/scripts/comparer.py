"""Évolution par paire (statut de la condition suffisante), par langue.

    python3 -I comparer.py ANCIEN_DOSSIER(3eccd53) NOUVEAU_DOSSIER(6f09031)

  A. effet du code seul : c1 à c5 de ANCIEN (3eccd53) -> c1 à c5 de NOUVEAU (6f09031) (mêmes K, mêmes cas, mêmes références) ;
  B. effet du K Iconclass : c4 -> c5 de NOUVEAU.
Écrit NOUVEAU/evolution_par_paire.json et .md ; n'écrit que dans le nouveau dossier. Lit les resultats_*.json (et mesures.json)."""
import collections, json, pathlib, sys

A, N = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
NOMS = {"c1": "c1_historique_d30", "c2": "c2_historique", "c3": "c3_vertical_attestees", "c4": "c4_vertical_complet", "c5": "c5_iconclass"}
STAT = ["etablie", "etablie_sous_hypotheses", "non_certifiee", "contradictoire", "ecartee", "inconnue", "incomplet", "erreur"]


def paires(d, c):
    r = json.loads((d / f"resultats_{NOMS[c]}.json").read_text(encoding="utf-8"))
    out = {}
    for cas in r["cas"]:
        for e in cas["elements"]:
            nz = e.get("noyau") or {}
            out[(cas["id"], str(e["n"]))] = {"langue": e["langue"], "statut": e["statut_c"], "ref": e.get("statut_a"),
                                             "natures": nz.get("natures_hypotheses"), "extrait": e["description"][:110]}
    return out


def diff(pa, pn):
    ch = []
    for k in sorted(pa):
        assert k in pn, k
        if pa[k]["statut"] != pn[k]["statut"]:
            ch.append({"paire": f"{k[0]}#{k[1]}", "langue": pn[k]["langue"], "avant": pa[k]["statut"], "apres": pn[k]["statut"],
                       "reference": pn[k]["ref"], "natures_avant": pa[k]["natures"], "natures_apres": pn[k]["natures"],
                       "texte": pn[k]["extrait"]})
    return ch


def comptes(p):
    return {l: dict(collections.Counter(v["statut"] for v in p.values() if v["langue"] == l)) for l in ("fr", "en")}


def matrice(ch):
    m = {l: collections.Counter() for l in ("fr", "en")}
    for x in ch:
        m[x["langue"]][f"{x['avant']} -> {x['apres']}"] += 1
    return {l: dict(v.most_common()) for l, v in m.items()}


def contre_ref(ch):
    """Les changements classés selon la référence : amélioration / dégradation / neutre, sans autre jugement."""
    out = {l: collections.Counter() for l in ("fr", "en")}
    for x in ch:
        ref, a, b = x["reference"], x["avant"], x["apres"]
        out[x["langue"]][f"ref={ref} : {a} -> {b}"] += 1
    return {l: dict(v.most_common()) for l, v in out.items()}


res = {"A_code_seul": {}, "B_k_iconclass": {}}
md = ["# Évolution par paire", ""]
md += ["## A. Effet du code seul : 3eccd53 -> 6f09031, même K, mêmes cas", ""]
for c in ("c1", "c2", "c3", "c4", "c5"):
    pa, pn = paires(A, c), paires(N, c)
    assert pa.keys() == pn.keys()
    ch = diff(pa, pn)
    res["A_code_seul"][c] = {"comptes_avant": comptes(pa), "comptes_apres": comptes(pn), "changements": ch, "matrice": matrice(ch),
                              "selon_la_reference": contre_ref(ch)}
    md += [f"### {c} : {len(ch)} paires changent (fr {sum(1 for x in ch if x['langue'] == 'fr')}, en {sum(1 for x in ch if x['langue'] == 'en')})", ""]
    for l in ("fr", "en"):
        md.append(f"- {l} avant : {comptes(pa)[l]} ; après : {comptes(pn)[l]}")
    md.append("")
    for l in ("fr", "en"):
        if res["A_code_seul"][c]["matrice"][l]:
            md.append(f"  - {l} : {res['A_code_seul'][c]['matrice'][l]}")
    md.append("")
    if ch:
        md += ["| paire | langue | avant | après | référence | natures avant -> après | texte |", "|---|---|---|---|---|---|---|"]
        for x in sorted(ch, key=lambda x: (x["langue"] != "fr", x["paire"])):
            md.append(f"| {x['paire']} | {x['langue']} | {x['avant']} | {x['apres']} | {x['reference']} | {x['natures_avant']} -> {x['natures_apres']} | {x['texte']} |")
        md.append("")
if not (N / "resultats_c5_iconclass.json").exists():
    print("c5 absente : partie B non faite")
    (N / "evolution_par_paire_A_seule.md").write_text("\n".join(md) + "\n", encoding="utf-8")
    sys.exit(0)
md += ["## B. Effet du K Iconclass : c4 -> c5 (6f09031)", ""]
p4, p5 = paires(N, "c4"), paires(N, "c5")
assert p4.keys() == p5.keys()
ch = diff(p4, p5)
res["B_k_iconclass"] = {"comptes_c4": comptes(p4), "comptes_c5": comptes(p5), "changements": ch, "matrice": matrice(ch), "selon_la_reference": contre_ref(ch)}
md += [f"{len(ch)} paires changent (fr {sum(1 for x in ch if x['langue'] == 'fr')}, en {sum(1 for x in ch if x['langue'] == 'en')})", ""]
for l in ("fr", "en"):
    md.append(f"- {l} c4 : {comptes(p4)[l]} ; c5 : {comptes(p5)[l]}")
    md.append(f"  - transitions : {matrice(ch)[l]}")
    md.append(f"  - selon la référence : {contre_ref(ch)[l]}")
md.append("")
md += ["| paire | langue | c4 | c5 | référence | natures c4 -> c5 | texte |", "|---|---|---|---|---|---|---|"]
for x in sorted(ch, key=lambda x: (x["langue"] != "fr", x["paire"])):
    md.append(f"| {x['paire']} | {x['langue']} | {x['avant']} | {x['apres']} | {x['reference']} | {x['natures_avant']} -> {x['natures_apres']} | {x['texte']} |")
(N / "evolution_par_paire.json").write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding="utf-8")
(N / "evolution_par_paire.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print("ok")
