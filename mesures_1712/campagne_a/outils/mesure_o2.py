"""Campagne A, lot A7 : l'oracle sémantique O2 (tests/oracle/oracle_monde_t2.py) appliqué aux résultats du noyau (obs_noyau.pl) sur les instances exportées.
Outil de mesure hors du dépôt : n'écrit rien dans le dépôt, ne modifie pas O2.

    python3 -I mesure_o2.py --instances INSTANCES.jsonl --obs OBS_NOYAU.jsonl [--o1 O1.jsonl] --sortie SORTIE.jsonl [--depot /tmp/wt-ca]

Entrée de O2 : l'instance exportée par A2 (vue, cles, graphe, requete, LT, LQ) + `resultats_noyau` construit d'après les observations du noyau :
  - chaque certification `vraie`  -> {genre: certification, statut: etablie, postulats: qualification.postulats du code (union, AFF-1/AFF-2 à la lettre du § 2.1)} ;
    une seconde vérification AFF-2 est faite avec les postulats de la seule preuve de σ (plus exigeante) ;
  - chaque certification `sous_hypotheses` -> {statut: etablie_sous_hypotheses, causes : celles qu'O1 attribue (hypothèses, INC retirées)} ;
  - chaque substitution fausse (vue du noyau) -> {genre: refutation, statut: ecartee, postulats: []} (la sortie du noyau n'identifie aucun postulat dans une réfutation : G-5),
    plus, pour AFF-3 « potentiel », les postulats qu'O1 calcule pour cette réfutation.
Une ligne par instance ; `hors_fragment` est compté (jamais ignoré). Aucun repli : une exception de O2 est consignée."""
import argparse
import json
import sys
import traceback
from pathlib import Path


def lire_jsonl(p):
    with open(p, encoding="utf-8") as f:
        for ligne in f:
            if ligne.strip():
                yield json.loads(ligne)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--instances", required=True)
    ap.add_argument("--obs", required=True)
    ap.add_argument("--o1")
    ap.add_argument("--sortie", required=True)
    ap.add_argument("--depot", default="/tmp/wt-ca")
    a = ap.parse_args(argv)
    sys.path.insert(0, str(Path(a.depot) / "tests/oracle"))
    import oracle_monde_t2 as O2
    obs = {o["instance"]: o for o in lire_jsonl(a.obs)}
    o1 = {o["instance"]: o for o in lire_jsonl(a.o1)} if a.o1 else {}
    n = 0
    with open(a.sortie, "w", encoding="utf-8") as f:
        for inst in lire_jsonl(a.instances):
            ob = obs[inst["instance"]]
            r = {"instance": inst["instance"], "id": inst["id"], "famille": inst["famille"], "mode": inst["mode"], "genre": inst["source"]["genre"]}
            if ob.get("erreur") is not None or ob.get("statut") is None:
                r["etat"] = "sans_resultat_noyau"
                f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
                n += 1
                continue
            sortie = ob.get("sortie") or {}
            union = sorted({p for c in sortie.get("codes", []) for p in c["postulats"]})
            causes = (o1.get(inst["instance"]) or {}).get("causes", {})
            refs_o1 = {json.dumps(sorted(x["sigma"].items())): x for x in (o1.get(inst["instance"]) or {}).get("refutations_o1", [])}
            res = []
            for c in ob["certifications"]:
                kc = json.dumps([[k, v] for k, v in sorted(c["sigma"].items())])
                if c["classe"] == "vraie":
                    res.append({"sigma": c["sigma"], "genre": "certification", "statut": "etablie", "postulats": union, "variante": "code"})
                    res.append({"sigma": c["sigma"], "genre": "certification", "statut": "etablie", "postulats": c["postulats"], "variante": "sigma"})
                else:
                    res.append({"sigma": c["sigma"], "genre": "certification", "statut": "etablie_sous_hypotheses", "postulats": [], "variante": "code",
                                "causes": causes.get(kc) or ["non_renseignee"]})
            for s in ob["fausses"]:
                res.append({"sigma": s, "genre": "refutation", "statut": "ecartee", "postulats": [], "variante": "noyau"})
                x = refs_o1.get(json.dumps(sorted(s.items())))
                if x is not None:
                    res.append({"sigma": s, "genre": "refutation", "statut": "ecartee", "postulats": x["postulats"], "variante": "potentiel_o1"})
            cas = dict(inst)
            cas["id"] = inst["instance"]
            cas["resultats_noyau"] = res
            r["statut_noyau"] = ob["statut"]
            try:
                hf = O2.hors_fragment(cas)
                if hf:
                    r["etat"] = "hors_fragment"
                    r["raisons"] = sorted(hf)
                    r["n_resultats"] = len(res)
                else:
                    r["etat"] = "evalue"
                    vs = []
                    for x in res:
                        v = O2.verifier_resultat(cas, x)
                        v2 = {"sigma": x["sigma"], "genre": x["genre"], "variante": x["variante"], "statut_noyau": x["statut"]}
                        for k in ("S-1", "S-2", "S-3", "S-4", "AFF-2", "AFF-3"):
                            if k in v:
                                v2[k] = v[k]
                        vs.append(v2)
                    r["verifications"] = vs
                    f3 = (o1.get(inst["instance"]) or {}).get("f3")
                    if f3 and f3.get("perdues_exces"):
                        r["f3p2"] = []
                        for sg in f3["perdues_exces"]:
                            sigma = {k: v for k, v in sg}
                            w = O2.verifier_f3_p2(cas, sigma)
                            r["f3p2"].append({"sigma": sigma, "statut": w.get("statut"), "confirme": w.get("confirme"), "s_vraie": w.get("s_vraie"),
                                              "vide": w.get("vide"), "identites": w.get("identites")})
            except Exception:
                r["etat"] = "exception_o2"
                r["exception"] = traceback.format_exc()[-800:]
            f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
            n += 1
    print(f"{a.instances} : {n} instances", file=sys.stderr)


if __name__ == "__main__":
    main()
