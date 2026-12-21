"""E2, mesure complémentaire : changements de statut des codes présents des deux côtés (sans / avec --experience passe_narratif).
Usage : python3 -I montees.py DOSSIER_E2        Lecture seule des sorties ; écrit analyse/montees.tsv (les montées) et la clé « montees_de_statut » de analyse/analyse.json.

ORDRE RETENU DES STATUTS (le protocole ne donne pas d'échelle explicite : on retient l'ordre de déclaration du vocabulaire
`statuts_noyau/1`, oedipamaas/socle/protocole.pl l.107-108, du plus fort au plus faible ; `statuts_avec_preuves/1` l.140 suit le même ordre
pour ses cinq premiers) :
  rang 0 etabli > 1 etablissable > 2 candidat > 3 conditionnel > 4 conditionnel_par_derivation > 5 contradictoire > 6 non_certifie >
  7 suffisante_ecartee > 8 incomplet > 9 rejete_par_le_verificateur > 10 sans_suffisante > 11 suffisante_mal_formee.
Montée = le rang numérique diminue ; descente = il augmente. Les rangs 5 et suivants ne sont pas une échelle de force démontrée : la matrice complète des
transitions est donc aussi écrite, pour qu'on puisse reclasser. (Définition 11 de INTERPRETATIONS_ADMISSIBLES.md porte sur les statuts de la
sémantique de référence, pas sur ceux du protocole : non utilisée.)
Jugement de développement : classe du code selon R3_etalon/comparaison.py (même chargement que analyser.py), « sans_jugement » si le cas n'a pas d'étalon."""
import json, sys, types, importlib.util
from pathlib import Path
from collections import Counter
sys.dont_write_bytecode = True
E2 = Path(sys.argv[1]); SORT = E2 / "sorties"; OUT = E2 / "analyse"
ORDRE = ["etabli","etablissable","candidat","conditionnel","conditionnel_par_derivation","contradictoire","non_certifie",
         "suffisante_ecartee","incomplet","rejete_par_le_verificateur","sans_suffisante","suffisante_mal_formee"]
RANG = {s: i for i, s in enumerate(ORDRE)}
R3 = Path("/home/user/donnees/etudes/chantier_r_1912/entrees/R3_etalon")
def notations(chemin):
    par = {}; cur = None; mode = None
    for l in open(chemin, encoding="utf8"):
        l = l.rstrip("\n")
        if l.startswith("N "): cur = l[2:].strip(); mode = None
        elif l[:2] in ("C ", "K ", "R "): mode = l[0]; v = l[2:].strip()
        elif l.startswith("; "): v = l[2:].strip()
        else: mode = None if l == "$" else mode; continue
        if mode == "C": par[v] = cur
    return par
PAR = notations("/home/user/donnees/iconclass-data/notations.txt")
def anc(c):
    r = []
    while c in PAR: c = PAR[c]; r.append(c)
    return r
ic = types.ModuleType("ic"); ic.anc = anc
ce = types.ModuleType("construire_etalon"); ce.fermeture = lambda b: (_ for _ in ()).throw(RuntimeError("non utilisée"))
sys.modules["ic"] = ic; sys.modules["construire_etalon"] = ce
sp = importlib.util.spec_from_file_location("comparaison", R3 / "comparaison.py")
comparaison = importlib.util.module_from_spec(sp); sys.modules["comparaison"] = comparaison; sp.loader.exec_module(comparaison)
ETALON = {}
for l in open(R3 / "etalon_gele_developpement.jsonl", encoding="utf-8"):
    r = json.loads(l); ETALON[r["cas"]] = r
INDEX = json.load(open(E2 / "entrees" / "index.json"))
def cas_de(doc):
    return INDEX[doc]["sources"][0].get("cas")   # comme analyser.py
def lire(p):
    return {s["document"]: s for s in (json.loads(l) for l in open(p, encoding="utf-8") if l.strip())}
SANS = lire(SORT / "sans.jsonl"); AVEC = lire(SORT / "avec.jsonl")
def stat(d): return {c["notation"]: c["satisfaction"]["statut"] for c in d["codes"]}
mont = []; desc = []; inch = 0; apparus = []; disparus = 0; matrice = Counter(); docs_ignores = []
for i in sorted(SANS):
    s, a = SANS[i], AVEC.get(i)
    if a is None or s.get("erreur") or a.get("erreur"): docs_ignores.append(i); continue
    ss, sa = stat(s), stat(a)
    for n in sorted(set(sa) - set(ss)): apparus.append({"doc": i, "code": n, "statut_avec": sa[n]})
    disparus += len(set(ss) - set(sa))
    cas = cas_de(i); rec = ETALON.get(cas) if cas else None
    for n in sorted(set(ss) & set(sa)):
        x, y = ss[n], sa[n]; matrice[(x, y)] += 1
        if x == y: inch += 1; continue
        enr = {"doc": i, "cas": cas, "code": n, "statut_sans": x, "statut_avec": y}
        if rec is None: enr["jugement"] = "sans_jugement"
        else:
            cl, cert = comparaison.classe(n, rec); enr["jugement"] = cl; enr["certitude"] = cert
        (mont if RANG[y] < RANG[x] else desc).append(enr)
res = {"ordre_retenu": ORDRE, "source_ordre": "protocole.pl statuts_noyau/1 (ordre de déclaration, du plus fort au plus faible)",
       "documents_comparés": len(SANS) - len(docs_ignores), "documents_ignorés": docs_ignores,
       "codes_communs": inch + len(mont) + len(desc), "inchanges": inch, "montees": len(mont), "descentes": len(desc),
       "codes_apparus": len(apparus), "codes_apparus_liste": apparus, "codes_disparus": disparus,
       "matrice_transitions": {f"{x} -> {y}": n for (x, y), n in sorted(matrice.items()) if x != y},
       "liste_montees": mont, "liste_descentes_par_transition": dict(Counter(f"{d['statut_sans']} -> {d['statut_avec']}" for d in desc)),
       "liste_descentes": desc, "descentes_par_jugement": dict(Counter(d["jugement"] for d in desc))}
with open(OUT / "montees.tsv", "w", encoding="utf-8") as f:
    f.write("doc\tcas\tcode\tstatut_sans\tstatut_avec\tjugement\tcertitude\n")
    for m in mont: f.write("\t".join(str(m.get(k, "")) for k in ("doc","cas","code","statut_sans","statut_avec","jugement","certitude")) + "\n")
J = OUT / "analyse.json"; d = json.load(open(J, encoding="utf-8")); d["montees_de_statut"] = res
json.dump(d, open(J, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps({k: v for k, v in res.items() if k not in ("liste_montees", "codes_apparus_liste", "matrice_transitions")}, ensure_ascii=False, indent=1))
for m in mont: print(m)
