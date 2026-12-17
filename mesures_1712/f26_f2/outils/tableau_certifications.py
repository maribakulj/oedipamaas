"""Écrit le tableau (markdown) des certifications à au moins deux atomes nom, pour RESULTATS.md. Usage : python3 -I … SORTIE.md BANC:JSONL…"""
import json, sys
sortie = sys.argv[1]
L = ["| banc | requête | langue du texte | statut rendu | classe de la certification | atomes nom | Hc vide | recherche exhaustive d'une combinaison sans hypothèse | candidats de nom reliés à un individu de K | combinaisons atteignables / admissibles INC-6 |",
     "|---|---|---|---|---|---|---|---|---|---|"]
req = {}
for arg in sys.argv[2:]:
    banc, f = arg.split(":", 1)
    lignes = [json.loads(l) for l in open(f, encoding="utf-8") if l.strip()]
    req = {l["seq"]: l for l in lignes if l["type"] == "requete"}
    for c in lignes:
        if c["type"] != "certification":
            continue
        L.append(f"| {banc} | {c['id']} | {c['langue_texte']} | {req[c['seq']]['statut']} | {c['classe_rendue']} | {c['atomes_nom']} | "
                 f"{'oui' if c['hc_vide'] else 'non'} | {({'oui': 'existe', 'non': 'n existe pas', 'hc': 'impossible (Hc non vide)'}[c['zero_existe']])} | "
                 f"{c['candidats_nom_avec_individus']} | {c['combinaisons_atteignables']} / {c['combinaisons_admissibles_inc6']} |")
open(sortie, "w", encoding="utf-8").write("\n".join(L) + "\n")
print("\n".join(L))
