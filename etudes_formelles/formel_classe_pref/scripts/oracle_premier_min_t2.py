"""Mesure, sur l'oracle 0.4 (tranche 2, INC-5 étendue et INC-6), de l'écart entre le choix « premier » (le parcours de main)
et le choix « min » (la combinaison compatible de moins d'hypothèses) : statuts et classes. Lecture seule de l'oracle.
Usage : python3 oracle_premier_min_t2.py RACINE N GRAINE SORTIE"""
import sys, json
racine, n, graine, sortie = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
sys.path.insert(0, racine + "/tests/oracle")
import oracle_noyau_04 as O4
r = {"cas": 0, "k_invalide": 0, "mal_formee": 0, "statut_change": 0, "classe_change": 0, "exemples": []}
for i, cas in enumerate(O4.cas_aleatoires_t2(graine, n)):
    try:
        a = O4.vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2)
        b = O4.vue(cas.g, cas.K, cas.f, cas.LT, cas.LQ, tranche=2, choix="min")
    except O4.KInvalide:
        r["k_invalide"] += 1; continue
    except Exception as e:
        if type(e).__name__ == "MalFormee":
            r["mal_formee"] += 1; continue
        raise
    r["cas"] += 1
    ca = sorted((str(s), str(sel), bool(h)) for sel, s, h in a.certifiables)
    cb = sorted((str(s), str(sel), bool(h)) for sel, s, h in b.certifiables)
    if a.statut != b.statut:
        r["statut_change"] += 1
        if len(r["exemples"]) < 5:
            r["exemples"].append({"i": i, "premier": a.statut, "min": b.statut, "requete": str(cas.f)})
    if ca != cb:
        r["classe_change"] += 1
json.dump(r, open(sortie, "w"), indent=1, ensure_ascii=False)
print(json.dumps({k: v for k, v in r.items() if k != "exemples"}))
