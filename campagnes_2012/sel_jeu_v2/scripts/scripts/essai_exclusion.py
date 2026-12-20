"""Essai de la chaîne d'exclusion par injection : fabrique une fausse collecte (un extrait d'un texte AIC, un texte CMA entier), relance tirer_reservoir.py avec les deux
collectes et vérifie que les deux textes sont exclus et remplacés (le réservoir garde 8 000 textes).

    python3 -I essai_exclusion.py DOSSIER_SEL_JEU DOSSIER_TEMP_NEUF
"""
import json, os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here)
from commun_texte import jetons, sha256_texte
sel, tmp = sys.argv[1:3]
if os.path.exists(tmp) and os.listdir(tmp): raise SystemExit("dossier temporaire non neuf")
d = os.path.join(tmp, "collecte_fausse"); os.makedirs(d, exist_ok=True)
rs = [json.loads(l) for l in open(os.path.join(sel, "reservoir/reservoir.jsonl"), encoding="utf-8")]
a = [r for r in rs if r["source"] == "aic"][0]; b = [r for r in rs if r["source"] == "cleveland"][0]
ts = [" ".join(jetons(a["texte"])[3:18]), " ".join(jetons(b["texte"]))]
open(os.path.join(d, "chaines_normalisees.tsv"), "w", encoding="utf-8").write("".join("%s\t%s\n" % (sha256_texte(t), t) for t in ts))
open(os.path.join(d, "empreintes_bancs.tsv"), "w", encoding="utf-8").write("sha256_normalise\tjetons\tniveau\tracine\tpremier_fichier\toccurrences\n" + "".join("%s\t%d\tT1\ttest\tf\t1\n" % (sha256_texte(t), len(t.split())) for t in ts))
open(os.path.join(d, "identifiants_notices.tsv"), "w", encoding="utf-8").write("prefixe\tidentifiant\toccurrences\n")
sortie = os.path.join(tmp, "res")
subprocess.run([sys.executable, "-I", os.path.join(here, "tirer_reservoir.py"), os.path.join(sel, "corpus_extrait"),
                os.path.join(sel, "exclusion/collecte_20261219") + "," + d, sortie], check=True, capture_output=True)
exclus = {l.split("\t")[0] for l in open(os.path.join(sortie, "exclus_du_pool.tsv"), encoding="utf-8").readlines()[1:]}
ids = [json.loads(l)["id"] for l in open(os.path.join(sortie, "reservoir.jsonl"), encoding="utf-8")]
ok = a["id"] in exclus and b["id"] in exclus and a["id"] not in ids and b["id"] not in ids and len(ids) == 8000
print("ESSAI", "REUSSI" if ok else "ECHEC", a["id"], b["id"], len(ids))
sys.exit(0 if ok else 1)
