# -*- coding: utf-8 -*-
"""Contrôle de reference.jsonl et fiches_reference.jsonl (banc R, R2). Écrit son rapport sur la sortie standard.
Usage : python3 controle_reference.py > CONTROLE_REFERENCE.txt
"""
import json, os, sys, collections, hashlib

ICI = os.path.dirname(os.path.abspath(__file__))
BANC = "/home/user/donnees/etudes/chantier_recits/banc"
ANN = {"A": "/home/user/scratch/semantic-annotator_recits_A", "B": "/home/user/scratch/semantic-annotator_recits_B"}

NIVEAUX = {"recit", "figure", "documentaire", "designation_individu", "designation_recit", "compositionnel"}
VALEURS = {"vrai", "faux", "indetermine", "selon_variante"}
PIEGES = {"aucun", "transfert_recit_vers_figure", "transfert_titre_vers_figure", "lecture_litterale",
          "accomplissement_presume", "identification_par_titre", "autre"}
FONDEMENTS = {"titre", "recit", "attribut"}
ORIGINES = {"accord", "adjudication"} | {f"precision_P{i}" for i in range(1, 7)}
CHAMPS = ["id_ligne", "id_assertion", "niveau", "valeur", "variantes", "identification_conditionnelle", "piege",
          "source", "origine", "remarque", "dependance", "precisions_appliquees"]
TYPES = {"episode", "recit_entier", "allegorie", "scene_de_genre", "autre"}
CERT = {"conventionnelle", "probable", "ambigue"}
ACC_R = {"oui", "non", "selon_variante", "sans_objet"}
ACC_F = {"oui", "non", "indetermine", "sans_objet"}
ECARTS = {"aucun", "moment_different", "sujet_absent", "lecture_metaphorique", "autre"}
DECRIT = {"oui", "non_decrit"}

erreurs = []


def err(m):
    erreurs.append(m)


def jl(p):
    with open(p, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


vue = jl(os.path.join(BANC, "vue_annotateurs.jsonl"))
attendu = [(v["id"], a["id"]) for v in vue for a in v["assertions"]]
ref = jl(os.path.join(ICI, "reference.jsonl"))
A = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN["A"], "annotations.jsonl"))}
B = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN["B"], "annotations.jsonl"))}
desac = {(d["id_ligne"], d["id_assertion"]) for d in jl(os.path.join(BANC, "..", "R2_accord", "desaccords.jsonl"))}

print("Contrôle de la référence R2 (banc R)")
print("guide sha256 :", sha(os.path.join(BANC, "GUIDE_ANNOTATION.md")))
print("vue_annotateurs sha256 :", sha(os.path.join(BANC, "vue_annotateurs.jsonl")))
print("reference.jsonl sha256 :", sha(os.path.join(ICI, "reference.jsonl")))
print("fiches_reference.jsonl sha256 :", sha(os.path.join(ICI, "fiches_reference.jsonl")))
print()

# 1. une ligne par assertion, dans l'ordre de la vue
cles = [(r.get("id_ligne"), r.get("id_assertion")) for r in ref]
if cles != attendu:
    err(f"clés : {len(cles)} lignes, attendu {len(attendu)} ; doublons {len(cles) - len(set(cles))} ; "
        f"manquantes {len(set(attendu) - set(cles))} ; en trop {len(set(cles) - set(attendu))}")
print("lignes :", len(ref), "| attendues :", len(attendu), "| distinctes :", len(set(cles)))

# 2. champs et valeurs
for r in ref:
    k = (r.get("id_ligne"), r.get("id_assertion"))
    if list(r.keys()) != CHAMPS:
        err(f"{k} champs {list(r.keys())}")
        continue
    if r["niveau"] not in NIVEAUX: err(f"{k} niveau {r['niveau']}")
    if r["valeur"] not in VALEURS: err(f"{k} valeur {r['valeur']}")
    if r["piege"] not in PIEGES: err(f"{k} piege {r['piege']}")
    if r["origine"] not in ORIGINES: err(f"{k} origine {r['origine']}")
    if not isinstance(r["source"], str) or not r["source"].strip(): err(f"{k} source vide")
    if (r["valeur"] == "selon_variante") != (r["variantes"] is not None): err(f"{k} variantes / selon_variante")
    if r["valeur"] == "selon_variante" and r["niveau"] != "recit": err(f"{k} selon_variante hors recit")
    ic = r["identification_conditionnelle"]
    if r["niveau"] == "designation_individu" and r["valeur"] == "indetermine":
        if not ic or not ic.get("individu") or not ic.get("fondement") or not set(ic["fondement"]) <= FONDEMENTS:
            err(f"{k} identification_conditionnelle invalide {ic}")
    elif ic is not None:
        err(f"{k} identification_conditionnelle hors designation_individu/indetermine")
    if r["dependance"] is not None and not r["dependance"].get("nom"): err(f"{k} dependance sans nom")
    if not set(r["precisions_appliquees"]) <= {f"P{i}" for i in range(1, 7)}: err(f"{k} precisions {r['precisions_appliquees']}")
    if r["niveau"] == "recit" and "P6" in r["precisions_appliquees"] and "metatexte" not in r["remarque"]:
        err(f"{k} P6 sans remarque metatexte")

# 3. cohérence de l'origine avec A et B
for r in ref:
    k = (r["id_ligne"], r["id_assertion"])
    a, b = A[k], B[k]
    acc = a["niveau"] == b["niveau"] and a["valeur"] == b["valeur"]
    o = r["origine"]
    if o == "adjudication":
        if acc or k not in desac: err(f"{k} adjudication sur un accord")
    elif not acc:
        err(f"{k} désaccord non adjugé (origine {o})")
    elif o == "accord":
        if (r["niveau"], r["valeur"]) != (a["niveau"], a["valeur"]): err(f"{k} accord modifié sans origine precision")
    else:
        if (r["niveau"], r["valeur"]) == (a["niveau"], a["valeur"]): err(f"{k} {o} sans changement")
        if o[-2:] not in r["precisions_appliquees"]: err(f"{k} {o} non reporté dans precisions_appliquees")
    if acc and a["piege"] == b["piege"] and r["piege"] != a["piege"]: err(f"{k} piège d'accord modifié")
if set(desac) != {(r["id_ligne"], r["id_assertion"]) for r in ref if r["origine"] == "adjudication"}:
    err("ensemble des adjudications différent de desaccords.jsonl")

# 4. FR et EN identiques en niveau, valeur, piège, origine
idx = {(r["id_ligne"], r["id_assertion"]): r for r in ref}
for (l, aid), r in idx.items():
    if l.endswith(".fr"):
        e = idx[(l[:-3] + ".en", aid)]
        for c in ("niveau", "valeur", "piege", "origine", "dependance", "identification_conditionnelle"):
            if r[c] != e[c]: err(f"FR/EN {l} {aid} {c}")

# 5. fiches
fiches = jl(os.path.join(ICI, "fiches_reference.jsonl"))
if [f["id"] for f in fiches] != [v["id"] for v in vue]: err("fiches : ids ou ordre")
for f in fiches:
    d, e = f["designation"], f["evenement_nomme"]
    if d["type"] not in TYPES: err(f"fiche {f['id']} type")
    if d["certitude"] not in CERT: err(f"fiche {f['id']} certitude")
    if e["accompli_dans_le_recit"] not in ACC_R: err(f"fiche {f['id']} accompli_dans_le_recit")
    if e["accompli_dans_la_figure"] not in ACC_F: err(f"fiche {f['id']} accompli_dans_la_figure")
    if e["forme"] is None and (e["accompli_dans_le_recit"], e["accompli_dans_la_figure"]) != ("sans_objet", "sans_objet"):
        err(f"fiche {f['id']} forme nulle mais accompli renseigné")
    if f["ecart_sujet_figure"] not in ECARTS: err(f"fiche {f['id']} ecart")
    for p in f["participants_implicites"]:
        if set(p) != {"role", "individu", "decrit_dans_la_figure"} or p["decrit_dans_la_figure"] not in DECRIT:
            err(f"fiche {f['id']} participant {p}")
fidx = {f["id"]: f for f in fiches}
for i, f in fidx.items():
    if i.endswith(".fr"):
        g = fidx[i[:-3] + ".en"]
        for c in ("designation", "evenement_nomme", "participants_implicites", "ecart_sujet_figure"):
            if f[c] != g[c]: err(f"fiches FR/EN {i} {c}")

# 6. comptes
print()
print("origine :", dict(sorted(collections.Counter(r["origine"] for r in ref).items())))
print("niveau :", dict(sorted(collections.Counter(r["niveau"] for r in ref).items())))
print("valeur :", dict(sorted(collections.Counter(r["valeur"] for r in ref).items())))
nv = collections.Counter((r["niveau"], r["valeur"]) for r in ref)
print("niveau x valeur :")
for (n, v), c in sorted(nv.items()):
    print(f"   {n:22s} {v:12s} {c:4d}")
print("piège :", dict(sorted(collections.Counter(r["piege"] for r in ref).items())))
print("dépendances nommées :", dict(sorted(collections.Counter(r["dependance"]["nom"] for r in ref if r["dependance"]).items())))
print("précisions appliquées (lignes) :", dict(sorted(collections.Counter(p for r in ref for p in r["precisions_appliquees"]).items())))
print("designation_individu vrai :", sum(1 for r in ref if r["niveau"] == "designation_individu" and r["valeur"] == "vrai"))
print("fiches :", len(fiches), "| origine :", dict(collections.Counter(f["origine"] for f in fiches)))
print("fiches, champs adjugés :", dict(sorted(collections.Counter(c for f in fiches for c in f["champs_adjuges"]).items())))
print()
print("ERREURS :", len(erreurs))
for m in erreurs[:50]:
    print("  ", m)
sys.exit(1 if erreurs else 0)
