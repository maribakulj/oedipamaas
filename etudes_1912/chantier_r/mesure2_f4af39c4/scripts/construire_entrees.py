"""Construit les documents d'entrée du lot D0-b / D-r (mesure A6 / R4 de docs/CHANTIER_R.md, §§ 4.1 et 4.2).
Entrée : banc/cas_v1_1_developpement.jsonl (partie de développement, 32 cas x 2 langues). Sortie : un JSONL par configuration.
Configurations (contrat de délégation) :
  C1  texte = description_figuree, genre = description
  C2  titre = titre[0], texte = description_figuree, genre = description
  C4  texte = sujet_declare, genre = notice
  C8cartel / C8savant / C8inconnu : texte = sujet_declare, genre = cartel / savant / inconnu (non strict)
  C8strict : texte = sujet_declare, genre = inconnu, options.strict = true
  P1notice (proxy hors critère) : texte = description_figuree, genre = notice (description de l'image lue comme notice)
Usage : python3 -I construire_entrees.py BANC.jsonl DOSSIER_SORTIE"""
import json, sys, hashlib
from pathlib import Path

CONFIGS = ["C1", "C2", "C4", "C8cartel", "C8savant", "C8inconnu", "C8strict", "P1notice"]

def doc(l, config):
    i = f"{l['id']}::{config}"
    la = l["langue"]
    if config == "C1":
        return {"id": i, "texte": l["description_figuree"], "genre": "description", "langue": la}
    if config == "C2":
        return {"id": i, "titre": l["titre"][0], "texte": l["description_figuree"], "genre": "description", "langue": la}
    if config == "C4":
        return {"id": i, "texte": l["sujet_declare"], "genre": "notice", "langue": la}
    if config in ("C8cartel", "C8savant", "C8inconnu"):
        return {"id": i, "texte": l["sujet_declare"], "genre": config[2:], "langue": la}
    if config == "C8strict":
        return {"id": i, "texte": l["sujet_declare"], "genre": "inconnu", "langue": la, "options": {"strict": True}}
    if config == "P1notice":
        return {"id": i, "texte": l["description_figuree"], "genre": "notice", "langue": la}
    raise SystemExit(config)

def main(banc, sortie):
    lignes = [json.loads(x) for x in open(banc, encoding="utf-8") if x.strip()]
    ids = [l["id"] for l in lignes]
    assert len(ids) == len(set(ids)) == 64
    out = Path(sortie); out.mkdir(parents=True, exist_ok=True)
    for c in CONFIGS:
        p = out / f"{c}.jsonl"
        with open(p, "w", encoding="utf-8") as f:
            for l in lignes:
                f.write(json.dumps(doc(l, c), ensure_ascii=False) + "\n")
        print(c, p, hashlib.sha256(p.read_bytes()).hexdigest())

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
