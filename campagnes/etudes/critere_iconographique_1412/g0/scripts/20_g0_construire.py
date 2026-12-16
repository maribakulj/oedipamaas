"""G0 (E3 « sens seul ») : construit les feuilles d'annotation (ordres A et B), la clé cachée et les données du manifeste, à partir des 252 sens témoins distincts de X7.1.
Choix : un synset par ligne (aucun texte, aucun mot d'origine, aucun lemme français, aucun identifiant WordNet, aucune notation) ; identifiants opaques hexadécimaux de 8 caractères,
disjoints de ceux de X7.1 et de l'échantillon de précision ; deux ordres aléatoires indépendants (graine) ; 10 % de doublons cachés (test-retest) sous un autre identifiant.
Le sens « mot(en,of) » (mot outil, aucun synset ni glose) n'est pas jugeable : il est écarté et consigné dans la clé.
Justification Python : outil de préparation de données, hors moteur, déterministe (graine). usage : python3 -I 20_g0_construire.py <x71> <precision> <g0>"""
import json, sys, random, hashlib
D, P, G = sys.argv[1:4]
GRAINE = "20261214:g0"
cle = json.load(open(f"{D}/cle/cle_x71.json"))
feu = {}
for l in ("fr", "en"):
    for e in json.load(open(f"{D}/feuilles/sens_{l}.json"))["elements"]: feu[e["id"]] = (l, e)
# regroupement par sens témoin
par_sens = {}
for i, c in cle.items(): par_sens.setdefault(c["s0"], []).append(i)
def fiche_sens(s0):
    """informations de sens (anglais seulement) ; contrôle de cohérence entre éléments"""
    vues = []
    for i in par_sens[s0]:
        sp = feu[i][1]["sens_propose"]
        vues.append({"lemmes_en": sp.get("lemmes_en"), "glose_en": sp.get("glose_en"),
                     "hyperonymes": [{"lemmes_en": h.get("lemmes_en"), "glose_en": h.get("glose_en")} for h in sp.get("hyperonymes", [])]})
    assert all(v == vues[0] for v in vues), f"incohérence de fiche pour {s0}"
    return vues[0]
ecartes = {s: par_sens[s] for s in par_sens if not s.isdigit()}
sens = sorted(s for s in par_sens if s.isdigit())
interdits = set(cle) | set(json.load(open(f"{P}/echantillon/cle.json")))
rng = random.Random(f"{GRAINE}:ids")
def nouvel_id():
    while True:
        x = f"{rng.getrandbits(32):08x}"
        if x not in interdits: interdits.add(x); return x
rdup = random.Random(f"{GRAINE}:doublons")
doublons = sorted(rdup.sample(sens, round(0.10*len(sens))))
items = []   # (id, s0, doublon_de)
ids_sens = {}
for s in sens:
    i = nouvel_id(); ids_sens[s] = i; items.append({"id": i, "s0": s, "doublon_de": None})
for s in doublons:
    items.append({"id": nouvel_id(), "s0": s, "doublon_de": ids_sens[s]})
def ligne(it):
    f = fiche_sens(it["s0"])
    return {"id": it["id"], "lemmes_en": f["lemmes_en"], "glose_en": f["glose_en"], "hyperonymes": f["hyperonymes"]}
QUESTIONS = {
 "representable": "Une image (peinture, sculpture, estampe, objet d'art décoratif) peut-elle montrer ce que ce sens désigne, ou le montrer sous forme de personnification, d'emblème ou de motif courant ? (oui / non / incertain)",
 "litteral": "Le sens est-il littéral : ni figuré, ni idiomatique, ni argotique, ni métonymique sans référent visible ? (oui / non / incertain)",
 "usuel": "Une description d'œuvre d'art emploierait-elle couramment ce sens, sans que cela paraisse spécialisé ou inhabituel ? (oui / non / incertain)",
 "e3_global": "« Indépendamment de tout texte, ce sens est-il de ceux qu'emploient les descriptions d'œuvres d'art et le vocabulaire iconographique ? » (oui / non / incertain) [consigne d'origine de X7.1, aucun texte n'étant donné]"}
def ecrire(nom, ordre):
    ligs = [ligne(it) for it in ordre]
    doc = {"titre": "Feuille d'annotation G0 : critère E3, sens seul", "ordre": nom, "consignes": "voir CONSIGNES_G0.md", "questions": QUESTIONS,
           "format_de_reponse": "liste JSON, un objet par élément : {id, representable, representable_motif, litteral, litteral_motif, usuel, usuel_motif, e3_global, e3_global_motif} ; "
                                "valeurs oui | non | incertain ; chaque motif est une phrase courte et obligatoire",
           "elements": ligs}
    json.dump(doc, open(f"{G}/feuilles/feuille_{nom}.json", "w"), ensure_ascii=False, indent=1)
    md = [f"# Feuille G0, ordre {nom} : critère E3, sens seul ({len(ligs)} éléments)", "", "Consignes : `CONSIGNES_G0.md`. Questions :", ""]
    for k, q in QUESTIONS.items(): md.append(f"- **{k}** : {q}")
    md += ["", "Réponse : JSON, un objet par élément : `{id, representable, representable_motif, litteral, litteral_motif, usuel, usuel_motif, e3_global, e3_global_motif}`.", "Valeurs : oui | non | incertain. Chaque motif est une phrase courte et obligatoire.", ""]
    for n, l in enumerate(ligs, 1):
        md += [f"### {n}. `{l['id']}`", "", f"- lemmes : {', '.join(l['lemmes_en'])}", f"- glose : {l['glose_en']}"]
        for h in l["hyperonymes"]: md.append(f"- hyperonyme : {', '.join(h['lemmes_en'])} ; glose : {h['glose_en']}")
        md.append("")
    open(f"{G}/feuilles/feuille_{nom}.md", "w", encoding="utf8").write("\n".join(md))
    return [l["id"] for l in ligs]
def melanger(nom):
    """mélange déterministe ; on retire tant qu'un doublon est à moins de 10 lignes de son original (le test-retest ne doit pas être visible)"""
    r = random.Random(f"{GRAINE}:ordre:{nom}")
    for _ in range(1000):
        o = list(items); r.shuffle(o); pos = {it["id"]: k for k, it in enumerate(o)}
        if all(abs(pos[it["id"]]-pos[it["doublon_de"]]) >= 10 for it in o if it["doublon_de"]): return o
    raise SystemExit("aucun ordre satisfaisant")
oa = melanger("A"); ob = melanger("B")
ia = ecrire("A", oa); ib = ecrire("B", ob)
cleg = {"_note": "CLÉ CACHÉE : ne pas donner aux annotateurs", "ecartes_non_jugeables": {s: {"elements_x71": v, "motif": "mot outil : ni synset ni glose"} for s, v in ecartes.items()}, "elements": {}}
for it in items:
    s = it["s0"]
    cleg["elements"][it["id"]] = {"synset": f"wn30:{s[1:]}-{ {'1':'n','2':'v','3':'a','4':'r','5':'s'}[s[0]] }", "s0_x71": s, "doublon_de": it["doublon_de"],
        "elements_x71": par_sens[s], "langues_x71": sorted({cle[i]['langue'] for i in par_sens[s]})}
json.dump(cleg, open(f"{G}/cle/cle_g0.json", "w"), ensure_ascii=False, indent=1)
stat = {"graine": GRAINE, "sens_temoins_distincts_x71": len(par_sens), "ecartes": len(ecartes), "synsets_a_juger": len(sens), "doublons_caches": len(doublons), "lignes_par_feuille": len(items),
        "ordre_A_sha256_ids": hashlib.sha256(",".join(ia).encode()).hexdigest(), "ordre_B_sha256_ids": hashlib.sha256(",".join(ib).encode()).hexdigest(),
        "langues_x71": {l: len({s for s, v in par_sens.items() if s.isdigit() and any(cle[i]['langue'] == l for i in v)}) for l in ("fr", "en")}}
json.dump(stat, open(f"{G}/cle/stat_construction.json", "w"), ensure_ascii=False, indent=1)
print(json.dumps(stat, ensure_ascii=False, indent=1))
