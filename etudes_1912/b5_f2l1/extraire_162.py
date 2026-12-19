"""Étude B5 / F2-L1 : la liste des 162 instances « K plus fort que K⁻ » lue dans les sorties brutes d'O1 de la mesure du 17/12
(brut.tar.xz extrait dans un dossier à part). Même règle que outils/agreger.py (RANG : etablie 2, etablie_sous_hypotheses 1, autre 0).
    mkdir -p brut_extrait && tar -xJf /home/user/donnees/arch/mesures_1712/campagne_a/brut.tar.xz -C brut_extrait
    python3 -I extraire_162.py brut_extrait/brut"""
import glob, json, sys
RANG = {"etablie": 2, "etablie_sous_hypotheses": 1}
pf = []
for f in sorted(glob.glob(sys.argv[1] + "/o1/f8_*.jsonl")):
    for l in open(f):
        r = json.loads(l)
        f2 = r.get("f2")
        if r["mode"] != "complet" or not f2 or f2.get("n_refutees", 0) == 0:
            continue
        km = f2["k_moins"]
        if RANG.get(km["statut_k"], 0) > RANG.get(km["statut"], 0):
            pf.append(r["instance"])
json.dump(pf, open("liste_162.json", "w"))
print(len(pf))
