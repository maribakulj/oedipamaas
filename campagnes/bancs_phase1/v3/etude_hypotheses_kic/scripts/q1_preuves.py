"""Q1 et Q2 : toutes les preuves de chaque conclusion conditionnelle de c5 (fr 19, en 31 dont 4 inconditionnelles), les sens employés et leurs caractéristiques,
le classement par règle.

    python3 -I q1_preuves.py REJEU_DIR SORTIE_DIR

Lit REJEU_DIR/preuves_paires.json et alternatives.jsonl ; écrit SORTIE_DIR/q1_preuves_par_conclusion.json (+ .md).
"""
import collections, json, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude
from etude import caract, REGLES, statut_reference, lire_alternatives

REJEU, SORTIE = sys.argv[1], sys.argv[2]
paires = json.load(open(REJEU + "/preuves_paires.json", encoding="utf-8"))
alts = lire_alternatives(REJEU + "/alternatives.jsonl")
NOUVELLES_EN = {("co-014", "0"), ("co-016", "1"), ("co-016", "4"), ("co-016", "5"), ("co-016", "base"), ("ee-023", "1"), ("ee-023", "4"), ("ee-023", "base")}


def hyp_resume(h):
    """résumé d'une hypothèse : nature, fait, sources de la relation (K)"""
    d = {"nature": h["nature"]}
    if h["genre"] == "connaissance":
        d["fait"] = h["fait"]
        d["fait_type"] = h["fait_type"]
        rels = etude.R.RE_REL.findall(h["prov"]) if hasattr(etude.R, "RE_REL") else []
        r = etude.res()
        src = collections.Counter()
        for rid in rels:
            x = r.rel.get(rid)
            src[x[0] if x else "autre(" + rid[:12] + ")"] += 1
        d["relations_k"] = dict(src)
        d["prov_brut"] = h["prov"][:300]
    else:
        d["contenu"] = h["contenu"]
    return d


def appui_resume(lt, j):
    lien = j["lien"]
    out = {"atome": j["atome"], "occurrence": j["o"], "mot": j["w"], "type_requete": j["t"], "cat": j["cat"], "genre_lien": lien["k"]}
    if j["cle"] is None or lien["k"] not in ("couverture", "chemin"):
        out["lien"] = lien
        return out
    a = alts[j["cle"]]
    out["cle_alternatives"] = j["cle"]
    out["nb_alternatives"] = len(a["alts"]) if isinstance(a["alts"], list) else None
    if lien["k"] == "chemin":
        s0 = lien["ch"][0]
        out["sens_temoin"] = s0
        out["chemin"] = lien["ch"]
        out["cible_wordnet"] = lien["ch"][-1]
        out["sens_employe"] = caract(lt, j["cat"], j["w"], s0)
        out["classes"] = {n: f(out["sens_employe"]) for n, f in REGLES.items()}
        sn = lien["ch"][-1]
        syn = etude.res().wn.synset(sn)
        out["cible"] = {"noeud": sn, "lemmes": syn["lemmes"][:5] if syn else None, "gloss": syn["gloss"][:100] if syn else None,
                        "rang_lemme_cible": etude.res().wn.rang_lemme(j["t"], sn) if syn else None}
    else:
        s0 = lien["s0"]
        out["sens_temoin"] = s0
        out["sens_couverts"] = [c[0] for c in lien["chs"]]
        out["note"] = "couverture : tous les sens du mot atteignent le type ; le choix du sens n'intervient pas dans la conclusion"
        out["sens_employe"] = caract(lt, j["cat"], j["w"], s0)
        out["classes_temoin"] = {n: f(out["sens_employe"]) for n, f in REGLES.items()}
        out["rangs_des_sens_couverts"] = [caract(lt, j["cat"], j["w"], c[0])["rang_lemme"] for c in lien["chs"]]
    # alternatives : le meilleur rang parmi les sens qui atteignent le type
    rl = []
    for alt in a["alts"] if isinstance(a["alts"], list) else []:
        c = caract(lt, j["cat"], j["w"], alt["s0"])
        rl.append((c["rang_lemme"] if c["rang_lemme"] is not None else 10**6, alt["s0"]))
    out["alternatives_rang_min"] = min(rl)[0] if rl else None
    return out


sortie = []
for p in paires:
    if p["statut"] not in ("etablie", "etablie_sous_hypotheses"):
        continue
    cle = (p["id"], str(p["n"]))
    ref = statut_reference(p["id"], p["n"])
    pr = []
    for k, pj in enumerate(p["preuves"]):
        lt = pj["lt"]
        apps = [appui_resume(lt, j) for j in pj["liens"] if j.get("cle") is not None or "lien" in j]
        pr.append({"rang_dans_le_moteur": k + 1, "regime": pj["regime"],
                   "appuis_lexicaux": [a for a in apps if "sens_temoin" in a],
                   "autres_appuis": [a["atome"] for a in apps if "sens_temoin" not in a],
                   "hypotheses": [hyp_resume(h) for h in pj["hyps"]]})
    sortie.append({"id": p["id"], "n": p["n"], "langue": p["langue"], "statut": p["statut"], "reference": ref, "nouvelle_c4_c5": (p["langue"] == "fr" and p["statut"] == "etablie_sous_hypotheses") or (p["langue"] == "en" and cle in NOUVELLES_EN),
                   "nb_preuves": p["nb_preuves"], "preuves": pr})

json.dump(sortie, open(SORTIE + "/q1_preuves_par_conclusion.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# md : tableau court
md = ["# Q1 : toutes les preuves de chaque conclusion de c5 (détail : `q1_preuves_par_conclusion.json`)", "",
      "| paire | langue | statut | réf. | nouvelle c4→c5 | preuves | appuis lexicaux (1re preuve) : mot→sens (rang, sources, RG3) |", "|---|---|---|---|---|---|---|"]
for c in sortie:
    p0 = c["preuves"][0]
    cell = []
    for a in p0["appuis_lexicaux"]:
        e = a["sens_employe"]
        cell.append(f"{a['mot']}→{e['noeud']} ({a['genre_lien'][:4]}, r{e['rang_lemme']}, {'+'.join(e['sources'] or [])}, {a.get('classes', a.get('classes_temoin'))['RG4_combinee']})")
    md.append(f"| {c['id']}#{c['n']} | {c['langue']} | {c['statut'][:10]} | {c['reference']} | {'oui' if c['nouvelle_c4_c5'] else ''} | {c['nb_preuves']} | " + " ; ".join(cell) + " |")
open(SORTIE + "/q1_preuves_par_conclusion.md", "w", encoding="utf-8").write("\n".join(md) + "\n")
print(len(sortie), "conclusions")
