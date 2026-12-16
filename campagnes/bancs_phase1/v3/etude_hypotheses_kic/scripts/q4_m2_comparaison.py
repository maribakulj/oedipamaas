"""Q4 (M2) : variantes simulées par REJEU des 50 paires sous un K enveloppe qui masque des faits sens/4 français (phase C du rejeu), comparées à la simulation M1 (post-traitement).

    python3 -I q4_m2_comparaison.py REJEU_DIR SORTIE_DIR

Lit REJEU_DIR/variantes_1_resultats.json et SORTIE_DIR/q4_variantes_conclusions.json ; écrit SORTIE_DIR/q4_m2_conclusions_fr.json et .md.
M2 ne concerne que le français (les sens masqués sont ceux des mots des textes français) ; les paires anglaises y servent de contrôle (aucune ne doit changer).
Un statut M2 autre que etablie_sous_hypotheses/etablie (inconnue, incomplet, erreur...) est compté comme conclusion perdue, et nommé ; un statut « incomplet » ou « erreur » serait signalé à part.
"""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from etude import statut_reference

REJEU, SORTIE = sys.argv[1], sys.argv[2]
m2 = json.load(open(REJEU + "/variantes_1_resultats.json", encoding="utf-8"))
m1 = json.load(open(SORTIE + "/q4_variantes_conclusions.json", encoding="utf-8"))["conclusions"]
CONCL = ("etablie", "etablie_sous_hypotheses")
out, md = [], ["# Q4 : M2 (rejeu sous K masqué, français) contre M1 (post-traitement)", "",
               "| variante | fr M2 gardées | fr M1 gardées | paires fr où M1 et M2 diffèrent | en M2 (contrôle : conclusions en inchangées) | statuts M2 hors conclusion (fr) | incomplets/erreurs |", "|---|---|---|---|---|---|---|"]
base = {(p["id"], str(p["n"])): p["statut"] for p in m2[0]["paires"]}
for v in m2:
    nom = v["nom"]
    fr_m2 = {(p["id"], str(p["n"])): p for p in v["paires"] if p["langue"] == "fr"}
    fr_m1 = {(x["id"], str(x["n"])): x for x in m1[nom] if x["langue"] == "fr"}
    en_ctrl = sum(1 for p in v["paires"] if p["langue"] == "en" and p["statut"] != base[(p["id"], str(p["n"]))])
    diff, gardees2, lignes, hors, inc = [], 0, [], collections.Counter(), []
    for k, x in fr_m1.items():
        p = fr_m2[k]
        g2 = p["statut"] in CONCL
        gardees2 += g2
        if g2 != x["garde"]:
            diff.append(f"{k[0]}#{k[1]} (M1 {'garde' if x['garde'] else 'perd'}, M2 {p['statut']})")
        if not g2:
            hors[p["statut"]] += 1
        if p["statut"] in ("incomplet", "erreur") or p.get("complet") is False:
            inc.append(f"{k[0]}#{k[1]}:{p['statut']}/{p.get('complet')}")
        lignes.append({"id": k[0], "n": k[1], "reference": x["reference"], "m1_garde": x["garde"], "m2_statut": p["statut"], "m2_nb_preuves": p.get("nb_preuves")})
    out.append({"variante": nom, "fr_m2_gardees": gardees2, "fr_m1_gardees": sum(x["garde"] for x in fr_m1.values()), "divergences": diff, "en_changees_controle": en_ctrl,
                "m2_hors_conclusion": dict(hors), "incomplets": inc, "paires": lignes})
    md.append(f"| {nom} | {gardees2} | {sum(x['garde'] for x in fr_m1.values())} | {len(diff)} : {'; '.join(diff) or '-'} | {en_ctrl} | {dict(hors)} | {inc or '-'} |")
json.dump(out, open(SORTIE + "/q4_m2_conclusions_fr.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
open(SORTIE + "/q4_m2_comparaison.md", "w", encoding="utf-8").write("\n".join(md) + "\n")
print("\n".join(md))
