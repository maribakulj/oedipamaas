"""E2 : entrées X1 (textes non descriptifs du banc R) : sujet_declare du banc v1.1 de développement lu comme notice (C4), comme inconnu non strict (C8inconnu :
ancrage par construction, l'option s'applique) et comme inconnu strict (C8strict : ancrage requis, l'option est ignorée). Même construction que
chantier_r_1912/scripts/construire_entrees.py (configurations C4, C8inconnu, C8strict ; ids `<id>::<config>`). Outil de mesure hors moteur.
Usage : python3 -I construire_x1.py DOSSIER_E2"""
import json, sys, hashlib
from pathlib import Path
E2 = Path(sys.argv[1])
BANC = Path("/home/user/wt-donnees/etudes_1812/chantier_recits/banc/cas_v1_1_developpement.jsonl")
def doc(l, c):
    i = f"{l['id']}::{c}"
    if c == "C4": return {"id": i, "texte": l["sujet_declare"], "genre": "notice", "langue": l["langue"]}
    if c == "C8inconnu": return {"id": i, "texte": l["sujet_declare"], "genre": "inconnu", "langue": l["langue"]}
    if c == "C8strict": return {"id": i, "texte": l["sujet_declare"], "genre": "inconnu", "langue": l["langue"], "options": {"strict": True}}
lignes = [json.loads(x) for x in open(BANC, encoding="utf-8") if x.strip()]
(E2 / "entrees").mkdir(exist_ok=True)
for c in ("C4", "C8inconnu", "C8strict"):
    p = E2 / "entrees" / f"x1_{c}.jsonl"
    with open(p, "w", encoding="utf-8") as f:
        for l in lignes: f.write(json.dumps(doc(l, c), ensure_ascii=False) + "\n")
    print(c, len(lignes), hashlib.sha256(p.read_bytes()).hexdigest())
