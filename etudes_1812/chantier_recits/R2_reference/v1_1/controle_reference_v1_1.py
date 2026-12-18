# -*- coding: utf-8 -*-
"""Contrôle de reference_v1_1.jsonl et fiches_reference_v1_1.jsonl (banc R, v1.1). Sortie : compte rendu, « ERREURS : n ».
Code de sortie 0 si aucune erreur. Ne lit aucune sortie du moteur.
Usage : python3 controle_reference_v1_1.py [reference.jsonl fiches.jsonl]
"""
import json, os, sys, csv, hashlib, collections

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = "/home/user/donnees/etudes/chantier_recits"
BANC = os.path.join(RACINE, "banc")
REF0 = os.path.join(RACINE, "R2_reference")
ANN_A = "/home/user/scratch/semantic-annotator_recits_A/v1_1"
ANN_B = "/home/user/scratch/semantic-annotator_recits_B/v1_1"
SHA_GUIDE = "7e453e972ed1f6c00d8bc5eb98bcbdde112b015d4fea4a316c8f832d59c0954b"

NIVEAUX = {"recit", "figure", "documentaire", "designation_individu", "designation_recit", "compositionnel"}
VALEURS = {"vrai", "faux", "indetermine", "selon_variante"}
PIEGES = {"aucun", "transfert_recit_vers_figure", "transfert_titre_vers_figure", "lecture_litterale",
          "accomplissement_presume", "identification_par_titre", "autre"}
FONDEMENTS = {"titre", "recit", "attribut"}
ORIGINES_V10 = {"accord", "adjudication", "precision_P1", "precision_P2", "precision_P4", "precision_P5"}
ORIGINES_V11 = {"accord", "adjudication", "accord_modifie"}
DEPS = {"D1-portee-P2", "D2-frontiere-P1", "D3-niveau-titre-implique", "D5-ambiguite-assertion",
        "D6-convention-figuree-parole", "D7-niveau-sens-inscription", "D8-force-inscription",
        "D9-individuation-nom-ecrit-ambigu", "D10-portee-etablir", "D11-fiche-designation-par-le-titre"}
CHAMPS = ["id_ligne", "id_assertion", "niveau", "valeur", "variantes", "identification_conditionnelle", "piege", "source",
          "origine", "remarque", "dependance", "precisions_appliquees", "version_reference"]
TYPES = {"episode", "recit_entier", "allegorie", "scene_de_genre", "autre"}
CERT = {"conventionnelle", "probable", "ambigue"}
ACC_R = {"oui", "non", "selon_variante", "sans_objet"}
ACC_F = {"oui", "non", "indetermine", "sans_objet"}
ECARTS = {"aucun", "moment_different", "sujet_absent", "lecture_metaphorique", "autre"}
DECRIT = {"oui", "non_decrit"}


def jl(p):
    with open(p, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def main():
    p_ref = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ICI, "reference_v1_1.jsonl")
    p_fic = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ICI, "fiches_reference_v1_1.jsonl")
    err = []
    E = err.append
    print("Contrôle de la référence v1.1 (banc R)")
    g = sha(os.path.join(BANC, "GUIDE_ANNOTATION.md"))
    print("guide sha256 :", g, "(attendu)" if g == SHA_GUIDE else "(INATTENDU)")
    if g != SHA_GUIDE:
        E("empreinte du guide")
    for n in ("cas_v1_1.jsonl", "DELTA_V1_1.jsonl", "A_ANNOTER_V1_1.tsv", "partition_v1_1.tsv"):
        print(n, "sha256 :", sha(os.path.join(BANC, n)))
    print("reference sha256 :", sha(p_ref))
    print("fiches sha256 :", sha(p_fic))

    cas = jl(os.path.join(BANC, "cas_v1_1.jsonl"))
    ref = jl(p_ref)
    fic = jl(p_fic)
    ref0 = {(r["id_ligne"], r["id_assertion"]): r for r in jl(os.path.join(REF0, "reference.jsonl"))}
    fic0 = {f["id"]: f for f in jl(os.path.join(REF0, "fiches_reference.jsonl"))}
    A = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_A, "annotations.jsonl"))}
    B = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_B, "annotations.jsonl"))}
    desac = {(d["id_ligne"], d["id_assertion"]) for d in jl(os.path.join(RACINE, "R2_accord", "desaccords_v1_1.jsonl"))}
    delta = jl(os.path.join(BANC, "DELTA_V1_1.jsonl"))
    retirees_delta = {(d["ligne"], d["assertion"]) for d in delta if d["nature"] == "retirée"}
    a_annoter = set()
    with open(os.path.join(BANC, "A_ANNOTER_V1_1.tsv"), encoding="utf-8") as f:
        for l in f.read().split("\n")[1:]:
            if l:
                c = l.split("\t")
                for a in c[1].split(","):
                    a_annoter.add((c[0], a.strip()))
    P = {r[0]: r[1] for r in csv.reader(open(os.path.join(BANC, "partition_v1_1.tsv"), encoding="utf-8"), delimiter="\t")}
    groupe = {c["id"]: c["groupe"] for c in cas}

    # 1. couverture
    actives, retirees, texte = set(), set(), {}
    for c in cas:
        for a in c["assertions"]:
            k = (c["id"], a["id"])
            texte[k] = a["texte"]
            (retirees if a.get("retiree") else actives).add(k)
    cles = [(r["id_ligne"], r["id_assertion"]) for r in ref]
    print(f"\nlignes : {len(ref)} | assertions actives : {len(actives)} | distinctes : {len(set(cles))} | retirées : {len(retirees)}")
    if len(cles) != len(set(cles)):
        E("doublons : " + str([k for k, n in collections.Counter(cles).items() if n > 1][:5]))
    if set(cles) != actives:
        E(f"couverture : manquent {sorted(actives - set(cles))[:5]} ; en trop {sorted(set(cles) - actives)[:5]}")
    if set(cles) & retirees:
        E("assertions retirées présentes : " + str(sorted(set(cles) & retirees)))
    if retirees != retirees_delta:
        E("retirées : cas_v1_1 et DELTA divergent")
    print("retirées absentes de la référence :", sorted(retirees))
    if len(ref) != 1412:
        E("nombre de lignes différent de 1412")

    # 2. champs et valeurs
    for r in ref:
        k = (r["id_ligne"], r["id_assertion"])
        if list(r.keys()) != CHAMPS:
            E(f"{k} champs {list(r.keys())}")
            continue
        if r["niveau"] not in NIVEAUX: E(f"{k} niveau {r['niveau']}")
        if r["valeur"] not in VALEURS: E(f"{k} valeur {r['valeur']}")
        if r["piege"] not in PIEGES: E(f"{k} piège {r['piege']}")
        if not r["source"]: E(f"{k} source vide")
        if r["valeur"] == "selon_variante":
            if r["niveau"] != "recit": E(f"{k} selon_variante hors recit")
            v = r["variantes"]
            if not isinstance(v, list) or len(v) < 2:
                E(f"{k} variantes absentes ou < 2")
            else:
                if any(set(x.keys()) != {"tradition", "valeur"} or not x["tradition"] or x["valeur"] not in {"vrai", "faux", "indetermine"} for x in v):
                    E(f"{k} variante mal formée")
                if len({x["valeur"] for x in v}) < 2: E(f"{k} variantes toutes de même valeur")
                if len({x["tradition"] for x in v}) != len(v): E(f"{k} traditions en double")
        elif r["variantes"] is not None:
            E(f"{k} variantes sans selon_variante")
        ic = r["identification_conditionnelle"]
        if r["niveau"] == "designation_individu" and r["valeur"] == "indetermine":
            if not ic or not ic.get("individu") or not ic.get("fondement") or not set(ic["fondement"]) <= FONDEMENTS:
                E(f"{k} identification_conditionnelle manquante ou invalide")
        elif ic is not None:
            E(f"{k} identification_conditionnelle hors designation_individu/indetermine")
        d = r["dependance"]
        if d is not None:
            if d.get("nom") not in DEPS: E(f"{k} dépendance inconnue {d.get('nom')}")
            if "valeur_alternative" not in d and "niveau_alternatif" not in d: E(f"{k} dépendance sans alternative")
            if d.get("valeur_alternative") == r["valeur"] and not d.get("statut"): E(f"{k} alternative identique à la valeur")
            if d.get("valeur_alternative") and d["valeur_alternative"] not in VALEURS: E(f"{k} alternative invalide")
            if d.get("niveau_alternatif") and d["niveau_alternatif"] not in NIVEAUX: E(f"{k} niveau alternatif invalide")
        if not set(r["precisions_appliquees"]) <= {"P1", "P2", "P3", "P4", "P5", "P6"}: E(f"{k} précision inconnue")

    # 3. origine : v1.0 inchangée ; delta cohérent avec A et B
    nv10 = nv11 = 0
    for r in ref:
        k = (r["id_ligne"], r["id_assertion"])
        if r["version_reference"] == "1.0":
            nv10 += 1
            if k in a_annoter: E(f"{k} ligne réannotée reprise de la v1.0")
            r0 = ref0.get(k)
            if r0 is None:
                E(f"{k} absente de la v1.0"); continue
            x = dict(r); x.pop("version_reference")
            d0, d1 = r0["dependance"], x["dependance"]
            if d0 and d1 and d0.get("nom") == "D1-portee-P2":
                d1 = dict(d1); d1.pop("statut", None); x["dependance"] = d1
            if x != r0: E(f"{k} ligne v1.0 modifiée")
            if r["origine"] not in ORIGINES_V10: E(f"{k} origine v1.0 {r['origine']}")
        elif r["version_reference"] == "1.1":
            nv11 += 1
            if k not in a_annoter: E(f"{k} ligne 1.1 hors delta")
            a, b = A[k], B[k]
            acc = (a["niveau"], a["valeur"]) == (b["niveau"], b["valeur"])
            if r["origine"] not in ORIGINES_V11: E(f"{k} origine {r['origine']}")
            if r["origine"] == "adjudication" and (acc or k not in desac): E(f"{k} adjudication sans désaccord")
            if r["origine"] in ("accord", "accord_modifie") and not acc: E(f"{k} accord prétendu sur un désaccord")
            if r["origine"] == "accord" and (r["niveau"], r["valeur"]) != (a["niveau"], a["valeur"]): E(f"{k} valeur d'accord changée")
            if r["origine"] == "accord_modifie" and (r["niveau"], r["valeur"]) == (a["niveau"], a["valeur"]): E(f"{k} accord_modifie sans changement")
            if r["origine"] == "accord" and a["piege"] == b["piege"] and r["piege"] != a["piege"]: E(f"{k} piège d'accord changé")
            if r["origine"] != "accord" and not r["remarque"]: E(f"{k} décision sans motif")
        else:
            E(f"{k} version_reference {r['version_reference']}")
    for k in desac:
        rr = [r for r in ref if (r["id_ligne"], r["id_assertion"]) == k]
        if not rr or rr[0]["origine"] != "adjudication": E(f"{k} désaccord non adjugé")
    print(f"lignes v1.0 reprises : {nv10} | lignes du delta : {nv11} (attendu {len(a_annoter)})")
    if nv11 != len(a_annoter): E("delta incomplet")
    if nv10 != 1412 - len(a_annoter): E("reprise v1.0 incomplète")

    # 4. FR = EN
    R = {(r["id_ligne"], r["id_assertion"]): r for r in ref}
    ecarts = []
    for (l, a), r in R.items():
        if l.endswith(".fr"):
            e = R.get((l[:-3] + ".en", a))
            if e is None: E(f"{l} {a} sans ligne EN"); continue
            def sig(x):
                return (x["niveau"], x["valeur"], json.dumps(x["variantes"], ensure_ascii=False, sort_keys=True), x["piege"],
                        json.dumps((x["dependance"] or {}).get("nom")))
            if sig(r) != sig(e):
                ecarts.append((l[:-3], a, sig(r)[:2], sig(e)[:2]))
    print("écarts FR/EN (niveau, valeur, variantes, piège, dépendance) :", len(ecarts))
    for x in ecarts:
        print("   ", x)
    if ecarts: E(f"{len(ecarts)} écarts FR/EN non déclarés")

    # 5. fiches
    ids = [c["id"] for c in cas]
    fids = [f["id"] for f in fic]
    print(f"\nfiches : {len(fic)} | lignes : {len(ids)}")
    if sorted(fids) != sorted(ids) or len(set(fids)) != len(fids): E("fiches : couverture")
    for f in fic:
        i = f["id"]
        try:
            if f["designation"]["type"] not in TYPES: E(f"fiche {i} type")
            if f["designation"]["certitude"] not in CERT: E(f"fiche {i} certitude")
            if f["evenement_nomme"]["accompli_dans_le_recit"] not in ACC_R: E(f"fiche {i} accompli récit")
            if f["evenement_nomme"]["accompli_dans_la_figure"] not in ACC_F: E(f"fiche {i} accompli figure")
            if f["ecart_sujet_figure"] not in ECARTS: E(f"fiche {i} écart")
            for p in f["participants_implicites"]:
                if p["decrit_dans_la_figure"] not in DECRIT: E(f"fiche {i} participant")
        except (KeyError, TypeError) as x:
            E(f"fiche {i} mal formée {x}")
        if "dependance" in f and (f["dependance"].get("nom") not in DEPS or not f["dependance"].get("valeurs_alternatives")):
            E(f"fiche {i} dépendance invalide")
        if f.get("version_reference") == "1.0":
            x = dict(f); x.pop("version_reference")
            r0 = fic0.get(i)
            if r0 is None: E(f"fiche {i} absente de la v1.0")
            else:
                x["remarque"] = r0["remarque"] if x["remarque"].startswith(r0["remarque"]) else x["remarque"]
                if x != r0: E(f"fiche {i} v1.0 modifiée")
    F = {f["id"]: f for f in fic}
    for i in ids:
        if i.endswith(".fr") and i in F and (i[:-3] + ".en") in F:
            a, b = dict(F[i]), dict(F[i[:-3] + ".en"])
            a.pop("id"); b.pop("id")
            if a != b: E(f"fiche {i} FR != EN")

    # 6. comptes
    def cpt(rs, f):
        return dict(sorted(collections.Counter(f(r) for r in rs).items()))
    print("\norigine :", cpt(ref, lambda r: (r["version_reference"], r["origine"])))
    print("niveau :", cpt(ref, lambda r: r["niveau"]))
    print("valeur :", cpt(ref, lambda r: r["valeur"]))
    print("niveau x valeur :")
    for (n, v), c in cpt(ref, lambda r: (r["niveau"], r["valeur"])).items():
        print(f"   {n:22s} {v:15s} {c:5d}")
    print("piège :", cpt(ref, lambda r: r["piege"]))
    print("dépendances :", cpt([r for r in ref if r["dependance"]], lambda r: r["dependance"]["nom"] + (" (close)" if r["dependance"].get("statut") else "")))
    print("précisions appliquées (lignes) :", dict(sorted(collections.Counter(p for r in ref for p in r["precisions_appliquees"]).items())))
    print("designation_individu vrai :", sum(r["niveau"] == "designation_individu" and r["valeur"] == "vrai" for r in ref))
    d11 = [r for r in ref if r["version_reference"] == "1.1"]
    print("\ndelta (402) niveau x valeur :")
    for (n, v), c in cpt(d11, lambda r: (r["niveau"], r["valeur"])).items():
        print(f"   {n:22s} {v:15s} {c:5d}")
    print("delta piège :", cpt(d11, lambda r: r["piege"]))
    print("\npartition (lignes de référence) :", cpt(ref, lambda r: P[groupe[r["id_ligne"]]]))
    print("partition (delta) :", cpt(d11, lambda r: P[groupe[r["id_ligne"]]]))
    print("partition x origine (delta) :", cpt(d11, lambda r: (P[groupe[r["id_ligne"]]], r["origine"])))
    print("partition x dépendance (toutes) :", cpt([r for r in ref if r["dependance"]], lambda r: (P[groupe[r["id_ligne"]]], r["dependance"]["nom"])))
    for part in ("developpement", "scelle"):
        rs = [r for r in ref if P[groupe[r["id_ligne"]]] == part]
        print(f"partition {part} niveau x valeur :", cpt(rs, lambda r: (r["niveau"], r["valeur"])))
    print("fiches :", cpt(fic, lambda f: (f.get("version_reference"), f["origine"])))
    print("fiches, champs adjugés (v1.1) :", dict(sorted(collections.Counter(c for f in fic if f.get("version_reference") == "1.1" for c in f["champs_adjuges"]).items())))

    print("\nERREURS :", len(err))
    for x in err[:50]:
        print("  -", x)
    sys.exit(1 if err else 0)


if __name__ == "__main__":
    main()
