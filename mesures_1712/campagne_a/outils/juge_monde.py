"""Campagne A, lot A7 : O2 contre les valeurs sémantiques figées d'A1 (`ksa_monde/3`, écrites à la main avant toute exécution).

    python3 -I juge_monde.py --instances KSA-2/ksa1/instances.jsonl --monde ksa_monde.jsonl --sortie SORTIE.json [--depot /tmp/wt-ca]

Pour chaque `ksa_monde(Id, Pi, Valeur)`, O2 évalue l'instance de base `Id@complet` pour TOUTES les substitutions σ (entités^variables), sous Π_tous (`pi_tous`) ou Π_∅
(`pi_vide`) ; valeur d'une σ : `vide` (Adm vide), `vrai` (S-vraie), `faux` (S-fausse), `contingent` (ni l'un ni l'autre). L'attendu d'A1 ne dit pas quelle σ il vise quand
la requête en a plusieurs : verdict `accord` si l'attendu est la valeur de TOUTES les σ ; `compatible` si c'est la valeur d'au moins une (ambigu : rapporté) ; `desaccord` sinon.
Aucun attendu n'est modifié ; un désaccord est rapporté tel quel."""
import argparse
import json
import sys
from pathlib import Path


def valeur(r):
    if r["vide"]:
        return "vide"
    if r["s_vraie"]:
        return "vrai"
    if r["s_fausse"]:
        return "faux"
    return "contingent"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--instances", required=True)
    ap.add_argument("--monde", required=True)
    ap.add_argument("--sortie", required=True)
    ap.add_argument("--depot", default="/tmp/wt-ca")
    a = ap.parse_args()
    sys.path.insert(0, str(Path(a.depot) / "tests/oracle"))
    import oracle_monde_t2 as O2
    insts = {}
    for l in open(a.instances, encoding="utf-8"):
        o = json.loads(l)
        insts[o["instance"]] = o
    out = []
    for l in open(a.monde, encoding="utf-8"):
        m = json.loads(l)
        inst = insts.get(f"{m['id']}@complet")
        if inst is None:
            out.append({**m, "verdict": "instance_absente"})
            continue
        cas = dict(inst)
        cas["id"] = inst["instance"]
        e = O2.evaluer_cas(cas)
        if e["statut"] == "hors_fragment":
            out.append({**m, "verdict": "hors_fragment", "raisons": e["raisons"]})
            continue
        cle = "pi_tous" if m["pi"] == "pi_tous" else "pi_vide"
        vals = [valeur(i[cle]) for i in e["instances"]]
        v = m["valeur"]
        verdict = "accord" if all(x == v for x in vals) else "compatible" if v in vals else "desaccord"
        out.append({**m, "verdict": verdict, "valeurs_par_sigma": [{"sigma": i["sigma"], "valeur": valeur(i[cle])} for i in e["instances"]]})
    Path(a.sortie).write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    from collections import Counter
    print(Counter(x["verdict"] for x in out))
    for x in out:
        if x["verdict"] in ("desaccord", "hors_fragment", "compatible"):
            print(x["id"], x["pi"], x["valeur"], x["verdict"], [(tuple(v["sigma"].items()), v["valeur"]) for v in x.get("valeurs_par_sigma", [])][:6], x.get("raisons", ""))


main()
