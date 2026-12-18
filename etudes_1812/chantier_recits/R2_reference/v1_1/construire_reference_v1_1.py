# -*- coding: utf-8 -*-
"""Construit reference_v1_1.jsonl et fiches_reference_v1_1.jsonl (banc R, v1.1).

Entrées : la référence v1.0 (R2_reference), le banc v1.1, les annotations A et B du delta, decisions_v1_1.py.
Règle : référence v1.0 - 4 assertions retirées - 30 assertions réannotées (description ou extrait modifiés) + 402 assertions
adjugées du delta. Déterministe ; ne lit aucune sortie du moteur.
Usage : python3 construire_reference_v1_1.py
"""
import json, os, sys, collections, copy

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import decisions_v1_1 as D  # noqa: E402

RACINE = "/home/user/donnees/etudes/chantier_recits"
BANC = os.path.join(RACINE, "banc")
REF0 = os.path.join(RACINE, "R2_reference")
ANN_A = "/home/user/scratch/semantic-annotator_recits_A/v1_1"
ANN_B = "/home/user/scratch/semantic-annotator_recits_B/v1_1"
ORDRE_FONDEMENT = ["titre", "recit", "attribut"]


def jl(p):
    with open(p, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def cas_de(idl):
    return idl.rsplit(".", 1)[0]


def norm_var(v):
    return sorted((x["valeur"] for x in v)) if v else None


def main():
    cas = jl(os.path.join(BANC, "cas_v1_1.jsonl"))
    ref0 = {(r["id_ligne"], r["id_assertion"]): r for r in jl(os.path.join(REF0, "reference.jsonl"))}
    fic0 = {f["id"]: f for f in jl(os.path.join(REF0, "fiches_reference.jsonl"))}
    A = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_A, "annotations.jsonl"))}
    B = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_B, "annotations.jsonl"))}
    FA = {d["id"]: d for d in jl(os.path.join(ANN_A, "fiches.jsonl"))}
    FB = {d["id"]: d for d in jl(os.path.join(ANN_B, "fiches.jsonl"))}
    desac = {(d["id_ligne"], d["id_assertion"]) for d in jl(os.path.join(RACINE, "R2_accord", "desaccords_v1_1.jsonl"))}
    a_annoter = set()
    with open(os.path.join(BANC, "A_ANNOTER_V1_1.tsv"), encoding="utf-8") as f:
        for l in f.read().split("\n")[1:]:
            if l:
                c = l.split("\t")
                for a in c[1].split(","):
                    a_annoter.add((c[0], a.strip()))
    assert set(A) == set(B) == a_annoter

    vus = collections.Counter()
    lignes = []
    for c in cas:
        idl, kcas = c["id"], c["cas"]
        for asr in c["assertions"]:
            aid = asr["id"]
            k, kc = (idl, aid), (kcas, aid)
            if asr.get("retiree"):
                continue
            if k not in a_annoter:
                # ligne v1.0 reprise telle quelle (seule métadonnée : version_reference ; statut de D1)
                r = copy.deepcopy(ref0[k])
                if r["dependance"] and r["dependance"]["nom"] == "D1-portee-P2":
                    r["dependance"]["statut"] = "close : guide 7e453e97, P2 rédaction (b), qui est l'option retenue en v1.0"
                r["version_reference"] = "1.0"
                lignes.append(r)
                vus["v1.0"] += 1
                continue
            a, b = A[k], B[k]
            accord = a["niveau"] == b["niveau"] and a["valeur"] == b["valeur"]
            assert (not accord) == (k in desac), k
            remarque, dep, prec = [], None, set()
            ident = None
            if k in D.ADJUDICATIONS:
                assert not accord, k
                d = D.ADJUDICATIONS[k]
                niveau, valeur, piege = d["niveau"], d["valeur"], d["piege"]
                origine = "adjudication"
                source = d["source"]
                remarque.append(f"Adjugé (A : {a['niveau']}/{a['valeur']}, B : {b['niveau']}/{b['valeur']} ; {d['retenu']} retenu) ; règle : {d['regle']}. {d['remarque']}")
                dep = d.get("dependance")
                ident = d.get("ident")
                vus["adjudication"] += 1
            else:
                assert accord, k
                niveau, valeur = a["niveau"], a["valeur"]
                if kc in D.ACCORDS_MODIFIES:
                    piege = None  # fixé ci-dessous
                    if a["piege"] != b["piege"]:
                        remarque.append(f"Piège adjugé (A : {a['piege']}, B : {b['piege']}).")
                        vus["piege_adjuge"] += 1
                elif kc in D.PIEGES:
                    piege = D.PIEGES[kc]
                    if a["piege"] != b["piege"]:
                        remarque.append(f"Piège adjugé (A : {a['piege']}, B : {b['piege']}).")
                        vus["piege_adjuge"] += 1
                    elif piege != a["piege"]:
                        raise AssertionError(("piège d'accord changé", k))
                else:
                    assert a["piege"] == b["piege"], ("piège non adjugé", k)
                    piege = a["piege"]
                source = a["source"] if a["source"] == b["source"] else "A : " + a["source"] + " ‖ B : " + b["source"]
                origine = "accord"
                if kc in D.ACCORDS_MODIFIES:
                    m = D.ACCORDS_MODIFIES[kc]
                    remarque.append(f"Accord A=B ({niveau}/{valeur}) changé ; règle : {m['regle']}. {m['remarque']}")
                    niveau, valeur, piege = m["niveau"], m["valeur"], m["piege"]
                    source = m["source"] + " (Annotateurs : " + source + ")"
                    dep = m.get("dependance")
                    origine = "accord_modifie"
                    vus["accord_modifie"] += 1
                else:
                    vus["accord"] += 1
                if kc in D.DEPENDANCES_ACCORDS:
                    assert dep is None, k
                    dep = D.DEPENDANCES_ACCORDS[kc]
                if kc in D.REMARQUES_ACCORDS:
                    remarque.append(D.REMARQUES_ACCORDS[kc])
            # dépendance posée par cas pour une ligne adjugée dans l'autre langue seulement
            if dep is None and kc in D.DEPENDANCES_ACCORDS:
                dep = D.DEPENDANCES_ACCORDS[kc]
            # variantes
            variantes = None
            if valeur == "selon_variante":
                assert niveau == "recit", k
                if kc in D.VARIANTES:
                    variantes, note = D.VARIANTES[kc]
                    va, vb = a.get("variantes"), b.get("variantes")
                    if norm_var(va) != norm_var(variantes) or norm_var(vb) != norm_var(variantes) or len(va or []) != len(variantes) or len(vb or []) != len(variantes):
                        remarque.append("Variantes adjugées (A : " + json.dumps(va, ensure_ascii=False) + " ; B : " + json.dumps(vb, ensure_ascii=False) + ").")
                        vus["variantes_adjugees"] += 1
                    else:
                        remarque.append("Variantes : libellés harmonisés entre FR et EN.")
                    if note:
                        remarque.append(note)
                else:
                    raise AssertionError(("variantes non fixées", k))
            # identification conditionnelle
            if niveau == "designation_individu" and valeur == "indetermine":
                if ident is None:
                    ia, ib = a["identification_conditionnelle"], b["identification_conditionnelle"]
                    assert ia or ib, k
                    fond = set((ia or {}).get("fondement", [])) | set((ib or {}).get("fondement", []))
                    ident = {"individu": (ia or ib)["individu"], "fondement": [f for f in ORDRE_FONDEMENT if f in fond]}
                if "attribut" in ident["fondement"]:
                    prec.add("P3")
            else:
                ident = None
            # précisions
            texte = asr["texte"]
            if niveau in ("compositionnel", "designation_recit") and (texte.startswith("Le titre") or texte.startswith("The title")):
                prec.add("P5")
            for p in D.PRECISIONS.get(kc, []):
                prec.add(p)
            lignes.append({
                "id_ligne": idl, "id_assertion": aid, "niveau": niveau, "valeur": valeur, "variantes": variantes,
                "identification_conditionnelle": ident, "piege": piege, "source": source, "origine": origine,
                "remarque": " ".join(remarque), "dependance": dep, "precisions_appliquees": sorted(prec),
                "version_reference": "1.1",
            })
    # toutes les décisions ont servi
    assert all(k in A for k in D.ADJUDICATIONS)
    with open(os.path.join(ICI, "reference_v1_1.jsonl"), "w", encoding="utf-8") as f:
        for r in lignes:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    # ---- fiches
    delta_lignes = {k[0] for k in a_annoter}
    fiches = []
    for c in cas:
        idl, kcas = c["id"], c["cas"]
        if idl not in FA or kcas in D.FICHES_V1_0_CONSERVEES:
            assert idl in fic0, idl
            f = copy.deepcopy(fic0[idl])
            f["version_reference"] = "1.0"
            if kcas in D.FICHES_V1_0_CONSERVEES:
                f["remarque"] += (" v1.1 : fiche v1.0 conservée (extrait corrigé seulement ; B n'a pas refait de fiche, celle de A "
                                  "ne diffère que par des libellés et par la forme de l'événement, que la règle v1.0 met à null).")
            fiches.append(f)
            continue
        a = FA[kcas + ".fr"]  # libellés de A en français pour les deux lignes
        bfr = FB[kcas + ".fr"]
        o = D.FICHES.get(kcas, {})
        adj = []
        des = dict(a["designation"])
        ev = dict(a["evenement_nomme"])
        for cle, oc in (("type", "type"), ("certitude", "certitude")):
            if oc in o:
                if o[oc] != a["designation"][cle] or a["designation"][cle] != bfr["designation"][cle]:
                    adj.append("designation." + cle)
                des[cle] = o[oc]
            else:
                assert a["designation"][cle] == bfr["designation"][cle], (kcas, cle)
        if "recit" in o:
            des["recit"] = o["recit"]; adj.append("designation.recit")
        for cle, oc in (("accompli_dans_le_recit", "rec"), ("accompli_dans_la_figure", "fig")):
            if oc in o:
                if o[oc] != a["evenement_nomme"][cle] or a["evenement_nomme"][cle] != bfr["evenement_nomme"][cle]:
                    adj.append("evenement_nomme." + cle)
                ev[cle] = o[oc]
            else:
                assert a["evenement_nomme"][cle] == bfr["evenement_nomme"][cle], (kcas, cle)
        if "forme" in o:
            ev["forme"] = o["forme"]; adj.append("evenement_nomme.forme")
        if "ecart" in o:
            if o["ecart"] != a["ecart_sujet_figure"] or a["ecart_sujet_figure"] != bfr["ecart_sujet_figure"]:
                adj.append("ecart_sujet_figure")
            ecart = o["ecart"]
        else:
            assert a["ecart_sujet_figure"] == bfr["ecart_sujet_figure"], kcas
            ecart = a["ecart_sujet_figure"]
        if "participants" in o:
            pi = o["participants"]; adj.append("participants_implicites")
        else:
            pa = sorted(p["decrit_dans_la_figure"] for p in a["participants_implicites"])
            pb = sorted(p["decrit_dans_la_figure"] for p in bfr["participants_implicites"])
            assert pa == pb, kcas
            pi = a["participants_implicites"]
        rem = ("Champs adjugés : " + ", ".join(adj) + ". " if adj else "") + (o.get("note", "") + " " if o.get("note") else "") \
            + "Libellés designation.recit et evenement_nomme.forme : texte de A (FR) pour les deux lignes, sauf champ adjugé."
        for lg in ("fr", "en"):
            if c["id"].endswith("." + lg):
                fiches.append({"id": idl, "designation": des, "evenement_nomme": ev, "participants_implicites": pi,
                               "ecart_sujet_figure": ecart, "origine": "adjudication" if adj else "accord",
                               "champs_adjuges": adj, "remarque": rem, "version_reference": "1.1"})
                if "dependance" in o:
                    fiches[-1]["dependance"] = o["dependance"]
    with open(os.path.join(ICI, "fiches_reference_v1_1.jsonl"), "w", encoding="utf-8") as f:
        for r in fiches:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    print("reference_v1_1.jsonl :", len(lignes), "lignes ;", dict(sorted(vus.items())))
    print("fiches_reference_v1_1.jsonl :", len(fiches), "fiches ;",
          dict(collections.Counter((r["version_reference"], r["origine"]) for r in fiches)))


if __name__ == "__main__":
    main()
