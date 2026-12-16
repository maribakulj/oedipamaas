"""Tableaux de synthèse (statuts, conclusions injustifiées, omissions), fr / en, depuis mesures.json ; avec comparaison à un dossier ancien.
    python3 -I synthese.py NOUVEAU_DOSSIER ANCIEN_DOSSIER   -> écrit NOUVEAU/synthese_tableaux.md"""
import json, pathlib, sys
N, A = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
mn = json.loads((N / "mesures.json").read_text(encoding="utf-8"))["configurations"]
ma = json.loads((A / "mesures.json").read_text(encoding="utf-8"))["configurations"]
NOM = {"c1": "c1 (historique + d30)", "c2": "c2 (historique)", "c3": "c3 (verticale attestées)", "c4": "c4 (verticale complet)", "c5": "c5 (Iconclass)"}
ST = ["etablie", "etablie_sous_hypotheses", "ecartee", "inconnue"]
INJ = [("etablie_reference_dit_faux (ecartee, ecartee_sous_hypotheses)", "etablie, réf. dit faux"),
       ("etablie_sous_hypotheses_reference_dit_faux (ecartee, ecartee_sous_hypotheses)", "etablie_sous_hyp., réf. dit faux"),
       ("etablie_reference_non_etablie_sans_signe_negatif (inconnue, non_certifiee, etablie_sous_hypotheses, …)", "etablie, réf. non établie sans signe négatif"),
       ("etablie_sous_hypotheses_reference_sans_affirmation (inconnue, non_certifiee)", "etablie_sous_hyp., réf. non affirmée")]
md = ["# Tableaux de synthèse, fr / en (6f09031, avec 3eccd53 entre parenthèses quand il diffère)", ""]
def cell(a, b):
    return str(a) if a == b else f"{a} ({b})"
md += ["## Statuts de la condition suffisante", "", "| config | langue | etablie | etablie_sous_hypotheses | ecartee | inconnue |", "|---|---|---|---|---|---|"]
for c in NOM:
    for l in ("fr", "en"):
        a, b = mn[c]["statuts_par_langue"][l], ma[c]["statuts_par_langue"][l]
        md.append(f"| {NOM[c]} | {l} | " + " | ".join(cell(a.get(s, 0), b.get(s, 0)) for s in ST) + " |")
md += ["", "## Conclusions injustifiées (définitions de 3eccd53)", "", "| config | " + " | ".join(t + " (fr / en)" for _, t in INJ) + " |", "|---|---|---|---|---|"]
def liste(m, c, k):
    return sorted(x["cas"] for x in m[c]["conclusions_injustifiees"][k]["liste"])
for c in NOM:
    row = []
    for k, _ in INJ:
        a, b = mn[c]["conclusions_injustifiees"][k], ma[c]["conclusions_injustifiees"][k]
        s = f"{a['par_langue']['fr']} / {a['par_langue']['en']}"
        sb = f"{b['par_langue']['fr']} / {b['par_langue']['en']}"
        s += "" if liste(mn, c, k) == liste(ma, c, k) else f" (avant {sb})"
        if a["liste"]: s += " [" + ", ".join(sorted(x["cas"] for x in a["liste"]) if len(a["liste"]) <= 12 else ["…"]) + "]"
        row.append(s)
    md.append(f"| {NOM[c]} | " + " | ".join(row) + " |")
md += ["", "## Omissions (réf. etablie, moteur non etablie)", "", "| config | réf. etablie fr / en | ancienne définition fr / en | devenues conditionnelles fr / en | omissions proprement dites fr / en |", "|---|---|---|---|---|"]
for c in NOM:
    def o(m):
        r = m[c]["omissions"]["ref_etablie"]; d = r["devenues_conditionnelles"]["nombre"]
        anc = r["definition_ancienne_(statut != etablie, devenues conditionnelles comprises)"]; pp = r["omissions_sans_les_devenues_conditionnelles"]
        return r["codes_de_la_reference"], anc, d, pp
    a, b = o(mn), o(ma)
    f = lambda x: f"{x['fr']} / {x['en']}"
    md.append(f"| {NOM[c]} | {f(a[0])} | {f(a[1])}{'' if a[1]==b[1] else ' (avant '+f(b[1])+')'} | {f(a[2])}{'' if a[2]==b[2] else ' (avant '+f(b[2])+')'} | {f(a[3])}{'' if a[3]==b[3] else ' (avant '+f(b[3])+')'} |")
md += ["", "## Omissions des codes etablie_sous_hypotheses de la référence (fr / en)", ""]
for c in NOM:
    a = mn[c]["omissions"]["ref_etablie_sous_hypotheses"]["omissions_sans_les_devenues_conditionnelles"]
    b = ma[c]["omissions"]["ref_etablie_sous_hypotheses"]["omissions_sans_les_devenues_conditionnelles"]
    md.append(f"- {NOM[c]} : {a['fr']} / {a['en']}" + ("" if a == b else f" (avant {b['fr']} / {b['en']})"))
md += ["", "## Causes d'omission proprement dites (attribution littérale ; cause unique ou mixte), fr / en", ""]
for c in NOM:
    for l in ("fr", "en"):
        a = mn[c]["omissions"]["ref_etablie"]["attribution_litterale"][l]; b = ma[c]["omissions"]["ref_etablie"]["attribution_litterale"][l]
        md.append(f"- {NOM[c]} {l} : {a['nombre']} {a['cause_unique_ou_mixte']}" + ("" if a == b else f" (avant {b['nombre']} {b['cause_unique_ou_mixte']})"))
(N / "synthese_tableaux.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print("\n".join(md))
