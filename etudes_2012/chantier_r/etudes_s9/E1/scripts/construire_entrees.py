"""E1 : construit les entrées du moteur (outil de mesure hors moteur ; justification : LISTES.md, en tête).
Usage : python3 -I construire_entrees.py DOSSIER_E1
Écrit entrees/docs.jsonl (une ligne par document distinct) et entrees/index.json (document -> sources)."""
import json, sys, hashlib
from pathlib import Path
E1 = Path(sys.argv[1])
B = Path("/home/user/wt-donnees/etudes_1812/chantier_recits")
sources = [("cas_developpement", B / "banc/cas_developpement.jsonl"),
           ("cas_v1_1_developpement", B / "banc/cas_v1_1_developpement.jsonl")]
docs = {}      # (langue, texte) -> doc id
index = {}
out = []
for nom, p in sources:
    for l in open(p, encoding="utf-8"):
        if not l.strip(): continue
        r = json.loads(l)
        cle = (r["langue"], r["description_figuree"])
        if cle not in docs:
            did = f"B{len(docs)+1:03d}"
            docs[cle] = did
            out.append({"id": did, "texte": r["description_figuree"], "genre": "description", "langue": r["langue"]})
            index[did] = {"type": "banc", "langue": r["langue"], "texte": r["description_figuree"], "sources": []}
        index[docs[cle]]["sources"].append({"fichier": nom, "id": r["id"], "cas": r["cas"], "famille": r["famille_principale"]})
for l in open(B / "R1A_audit/sondes_developpement.jsonl", encoding="utf-8"):
    if not l.strip(): continue
    r = json.loads(l)
    d = dict(r); d["id"] = "sonde_" + r["id"]
    d.setdefault("genre", "description")
    out.append(d)
    index[d["id"]] = {"type": "sonde", "langue": r["langue"], "texte": r.get("texte") or r.get("description"), "titre": r.get("titre"),
                      "genre": d["genre"], "sources": [{"fichier": "sondes_developpement", "id": r["id"]}]}
(E1 / "entrees").mkdir(exist_ok=True)
with open(E1 / "entrees/docs.jsonl", "w", encoding="utf-8") as f:
    for d in out: f.write(json.dumps(d, ensure_ascii=False) + "\n")
json.dump(index, open(E1 / "entrees/index.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(len(out), "documents,", sum(1 for d in index.values() if d["type"] == "banc"), "du banc,",
      sum(len(d["sources"]) for d in index.values() if d["type"] == "banc"), "lignes de banc")
print(hashlib.sha256((E1 / "entrees/docs.jsonl").read_bytes()).hexdigest())
