"""Prépare le lot de variantes de la phase C du rejeu (simulation M2 : un module enveloppe qui masque des faits sens/4 ; K n'est pas modifié).
    python3 -I fabrique_variantes_c.py REJEU_DIR [LOT=1]
Lit REJEU_DIR/preuves_paires.json (mots_texte) ; écrit REJEU_DIR/variantes_LOT.json (écriture atomique). Seuls les sens français des mots des textes français
sont masqués (les nœuds de la requête sont ceux de l'anglais : jamais masqués)."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import etude
rej = sys.argv[1]
lot = sys.argv[2] if len(sys.argv) > 2 else "1"
paires = json.load(open(rej + "/preuves_paires.json", encoding="utf-8"))
mots = set()
for p in paires:
    if p["langue"] == "fr":
        for cat, w in p.get("mots_texte", []):
            mots.add((cat, w))
r = etude.res()
out = []
for nom, permis in etude.variantes():
    deny = []
    for (cat, w) in sorted(mots):
        for nd in r.par_mot.get(("fr", cat, w), []):
            if not permis("fr", cat, w, nd):
                deny.append(["fr", cat, w, nd])
    out.append({"nom": nom, "interdits": deny})
tmp = rej + f"/variantes_{lot}.json.tmp"
json.dump(out, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
os.rename(tmp, rej + f"/variantes_{lot}.json")
print(len(mots), "mots ;", [(v["nom"][:12], len(v["interdits"])) for v in out])
