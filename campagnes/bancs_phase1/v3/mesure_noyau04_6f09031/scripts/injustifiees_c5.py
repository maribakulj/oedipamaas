"""Conclusions injustifiées, détail pour une configuration (par défaut c5) : les paires que la référence dit fausses, avec leurs
hypothèses et leur preuve, et l'échantillon commenté des conditionnelles « référence dit faux ».

    python3 -I injustifiees_c5.py DOSSIER [CONFIG=c5] [GRAINE=20261207] [N=20]

Lit DOSSIER/mesures.json (analyser.py) et DOSSIER/complement_*.json. Écrit DOSSIER/injustifiees_<CONFIG>.json et .md.
L'échantillon est tiré avec random.Random(GRAINE) sur la liste triée des paires (cas#n) conditionnelles dont la référence dit
faux ; s'il y en a moins de N, elles y sont toutes. Les commentaires (lecture ou lecture absurde ?) sont ajoutés à la main
dans LISEZMOI.md : ce script ne juge pas."""
import json, pathlib, random, sys

D = pathlib.Path(sys.argv[1])
CID = sys.argv[2] if len(sys.argv) > 2 else "c5"
GRAINE = int(sys.argv[3]) if len(sys.argv) > 3 else 20261207
N = int(sys.argv[4]) if len(sys.argv) > 4 else 20
NOMS = {"c1": "c1_historique_d30", "c2": "c2_historique", "c3": "c3_vertical_attestees", "c4": "c4_vertical_complet",
        "c5": "c5_iconclass"}
M = json.loads((D / "mesures.json").read_text(encoding="utf-8"))["configurations"][CID]
res = json.loads((D / f"resultats_{NOMS[CID]}.json").read_text(encoding="utf-8"))
comp = {(x["id"], str(x["n"])): x for x in json.loads((D / f"complement_{NOMS[CID]}.json").read_text(encoding="utf-8"))}
defs = {c["id"]: c for c in res["cas"]}
inj = M["conclusions_injustifiees"]
cle_c = next(k for k in inj if k.startswith("etablie_sous_hypotheses_reference_dit_faux"))
cle_i = next(k for k in inj if k.startswith("etablie_reference_dit_faux"))


def detail(x):
    cas, n = x["cas"].split("#")
    c = defs[cas]
    e = next(e for e in c["elements"] if str(e["n"]) == n)
    cp = comp[(cas, n)]
    p1 = cp["premiere_preuve"]
    return {"paire": x["cas"], "langue": x["langue"], "reference": x["reference"], "moteur": x["moteur"],
            "definition": c["adaptateur"]["suffisante"] if isinstance(c["adaptateur"]["suffisante"], str) else json.dumps(c["adaptateur"]["suffisante"], ensure_ascii=False),
            "texte": e["description"], "natures": p1["natures"], "nb_preuves": cp["nb_preuves"], "liens": p1["liens"],
            "hypotheses": [{"nature": h["nature"], "genre": h["genre"],
                            "fait": h.get("fait") or h.get("contenu") or h.get("faits"), "fait_type": h.get("fait_type"),
                            "provenance": h.get("provenance")} for h in p1["hypotheses"]]}


# population de l'échantillon : (a) les conditionnelles que la référence dit fausses (peu nombreuses en c5 : toutes sont lues) ; (b) les
# conditionnelles de c5 qui n'étaient pas conclues en c4 (effet du K Iconclass), dont l'échantillon de N est tiré avec la graine
faux_liste = sorted(inj[cle_c]["liste"], key=lambda x: x["cas"])
nouvelles = []
if CID == "c5":
    r4 = json.loads((D / "resultats_c4_vertical_complet.json").read_text(encoding="utf-8"))
    s4 = {(c["id"], str(e["n"])): e["statut_c"] for c in r4["cas"] for e in c["elements"]}
    for c in res["cas"]:
        for e in c["elements"]:
            k = (c["id"], str(e["n"]))
            if e["statut_c"] == "etablie_sous_hypotheses" and s4[k] != "etablie_sous_hypotheses":
                nouvelles.append({"cas": f"{k[0]}#{k[1]}", "langue": e["langue"], "reference": e["statut_a"], "moteur": e["statut_c"]})
liste = sorted(nouvelles if CID == "c5" else inj[cle_c]["liste"], key=lambda x: (x["cas"].split("#")[0], int(x["cas"].split("#")[1]) if x["cas"].split("#")[1].isdigit() else -1, x["cas"]))
rng = random.Random(GRAINE)
echant = liste if len(liste) <= N else sorted(rng.sample(liste, N), key=lambda x: x["cas"])
out = {"configuration": CID, "graine": GRAINE, "taille_echantillon": len(echant), "population": len(liste),
       "inconditionnelles_reference_dit_faux": [detail(x) for x in inj[cle_i]["liste"]],
       "conditionnelles_reference_dit_faux_toutes": [detail(x) for x in faux_liste],
       "population_de_l_echantillon": "conditionnelles de c5 absentes de c4 (effet du K)" if CID == "c5" else "conditionnelles dites fausses",
       "nouvelles_en_c5_toutes": [detail(x) for x in liste] if CID == "c5" else None,
       "echantillon": [detail(x) for x in echant]}
(D / f"injustifiees_{CID}.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
md = [f"# Conclusions injustifiées, {CID}", "", f"- inconditionnelles (etablie) que la référence dit fausses : {len(out['inconditionnelles_reference_dit_faux'])}",
      f"- conditionnelles (etablie_sous_hypotheses) que la référence dit fausses : {len(faux_liste)} (toutes détaillées dans le JSON)",
      f"- population de l'échantillon : {out['population_de_l_echantillon']} : {len(liste)} ; échantillon de {len(echant)} (graine {GRAINE})", ""]
for x in [detail(y) for y in faux_liste]:
    md += [f"## DIT FAUX {x['paire']} ({x['langue']}) : moteur {x['moteur']} ; référence {x['reference']}", "", f"- texte : {x['texte']}",
           f"- définition : `{x['definition']}`", f"- natures : {x['natures']}", "- hypothèses :"] + [f"  - [{h['nature']}] {h['fait']}" for h in x["hypotheses"]] + [""]
for x in out["inconditionnelles_reference_dit_faux"]:
    md.append(f"- INCONDITIONNELLE {x['paire']} ({x['langue']}), réf. {x['reference']} : natures {x['natures']}")
md.append("")
for i, x in enumerate(out["echantillon"], 1):
    md += [f"## {i}. {x['paire']} ({x['langue']}) : moteur {x['moteur']} ; référence {x['reference']}", "",
           f"- texte : {x['texte']}", f"- définition (suffisante) : `{x['definition']}`", f"- natures : {x['natures']} ; preuves : {x['nb_preuves']} ; liens : {x['liens']}", "- hypothèses :"]
    for h in x["hypotheses"]:
        md.append(f"  - [{h['nature']}] {h['fait']}" + (f" (fait_type {h['fait_type']})" if h["fait_type"] else ""))
    md.append("")
(D / f"injustifiees_{CID}.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print(len(out["inconditionnelles_reference_dit_faux"]), len(liste), len(echant))
