# -*- coding: utf-8 -*-
"""Construit reference.jsonl et fiches_reference.jsonl (banc R, phase R2) à partir des annotations A et B
et des décisions de decisions.py. Déterministe ; ne lit aucune sortie du moteur.
Usage : python3 construire_reference.py
"""
import json, os, sys, collections

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import decisions as D  # noqa: E402

BANC = "/home/user/donnees/etudes/chantier_recits/banc"
ANN_A = "/home/user/scratch/semantic-annotator_recits_A"
ANN_B = "/home/user/scratch/semantic-annotator_recits_B"
ORDRE_FONDEMENT = ["titre", "recit", "attribut"]


def jl(p):
    with open(p, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def main():
    vue = jl(os.path.join(BANC, "vue_annotateurs.jsonl"))
    A = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_A, "annotations.jsonl"))}
    B = {(d["id_ligne"], d["id_assertion"]): d for d in jl(os.path.join(ANN_B, "annotations.jsonl"))}
    FA = {d["id"]: d for d in jl(os.path.join(ANN_A, "fiches.jsonl"))}
    FB = {d["id"]: d for d in jl(os.path.join(ANN_B, "fiches.jsonl"))}
    desac = {(d["id_ligne"], d["id_assertion"]) for d in jl(os.path.join(BANC, "..", "R2_accord", "desaccords.jsonl"))}

    vus_adj, vus_chg, vus_piege = set(), set(), set()
    lignes = []
    for v in vue:
        cas, idl = v["cas"], v["id"]
        for asr in v["assertions"]:
            aid = asr["id"]
            k, kc = (idl, aid), (cas, aid)
            a, b = A[k], B[k]
            assert a["variantes"] is None and b["variantes"] is None
            accord = a["niveau"] == b["niveau"] and a["valeur"] == b["valeur"]
            assert (not accord) == (k in desac), k
            remarque, dep, prec = [], None, []
            if kc in D.ADJUDICATIONS:
                assert not accord, kc
                d = D.ADJUDICATIONS[kc]
                niveau, valeur, piege = d["niveau"], d["valeur"], d["piege"]
                origine = "adjudication"
                source = d["source"]
                remarque.append("Adjugé (" + d["retenu"] + " retenu) ; règle : " + d["regle"] + ". " + d["remarque"])
                dep = d.get("dependance")
                vus_adj.add(kc)
            else:
                assert accord, kc
                niveau, valeur = a["niveau"], a["valeur"]
                if a["piege"] == b["piege"]:
                    piege = a["piege"]
                else:
                    piege = D.PIEGES[kc]
                    vus_piege.add(kc)
                    remarque.append(f"Piège adjugé (A : {a['piege']}, B : {b['piege']}).")
                source = a["source"] if a["source"] == b["source"] else "A : " + a["source"] + " ‖ B : " + b["source"]
                origine = "accord"
                if kc in D.CHANGEMENTS:
                    regle, n2, v2, obs, src, nom = D.CHANGEMENTS[kc]
                    assert (n2, v2) != (niveau, valeur), kc
                    remarque.append(f"Accord A=B ({niveau}/{valeur}) changé par {regle} du guide (§ 8).")
                    if regle == "P2":
                        remarque.append(f"P2 : le nom « {nom} » ne vient que du titre ou du récit ; "
                                        f"partie observable si l'on admettait l'identification : {obs}.")
                        dep = {"nom": "D1-portee-P2", "valeur_alternative": obs,
                               "motif": "valeur de la partie observable (convention A/B et exemple de P4)"}
                    if regle == "P1":
                        remarque.append("Forme « Dans <passage>, <fait> » : fait du récit, non contenu du texte ; "
                                        "absence de mention, rien n'établit le contraire.")
                        dep = {"nom": "D2-frontiere-P1", "valeur_alternative": "faux",
                               "motif": "si l'on lit l'assertion comme portant sur le contenu du passage"}
                    if regle == "P5" and niveau == "figure":
                        remarque.append("Même forme que [groupe scellé].a4 (« le titre implique que… ») : l'implication par le titre "
                                        "relève de sa composition, non de la description ; valeur inchangée.")
                        dep = {"nom": "D3-niveau-titre-implique", "niveau_alternatif": "figure", "valeur_alternative": "indetermine",
                               "motif": "si l'on évalue le contenu enchâssé « l'image montre l'acte » (P4)"}
                    niveau, valeur = n2, v2
                    source = src + " (Annotateurs : " + source + ")"
                    origine = "precision_" + regle
                    prec.append(regle)
                    vus_chg.add(kc)
            if kc in D.P2_OBSERVABLE:
                remarque.append("P2 : partie observable si l'on admettait l'identification : " + D.P2_OBSERVABLE[kc] + ".")
                prec.append("P2")
            if kc in D.NOMS_INERTES:
                remarque.append("Nom inerte : " + D.NOMS_INERTES[kc] + ". Accord conservé ; P2 lu à la lettre donnerait indetermine (escalade).")
                dep = {"nom": "D1-portee-P2", "valeur_alternative": "indetermine", "motif": "P2 appliqué à la lettre"}
                prec.append("P2")
            if kc in D.P6_METATEXTE:
                assert niveau == "recit", kc
                remarque.append("metatexte (P6 : " + D.P6_METATEXTE[kc] + ").")
                prec.append("P6")
            if kc in D.FRONTIERE_P1:
                remarque.append("Frontière de P1 : valeur alternative " + D.FRONTIERE_P1[kc] + " si l'on déplace la frontière fait du récit / contenu du texte.")
                dep = {"nom": "D2-frontiere-P1", "valeur_alternative": D.FRONTIERE_P1[kc],
                       "motif": "forme « Dans T, X » / « Selon T, X »"}
                prec.append("P1")
            if niveau == "designation_individu":
                ia, ib = a["identification_conditionnelle"], b["identification_conditionnelle"]
                assert ia and ib, k
                fond = set(ia["fondement"]) | set(ib["fondement"])
                ident = {"individu": ia["individu"], "fondement": [f for f in ORDRE_FONDEMENT if f in fond]}
                if "attribut" in fond:
                    prec.append("P3")
            else:
                ident = None
            lignes.append({
                "id_ligne": idl, "id_assertion": aid, "niveau": niveau, "valeur": valeur, "variantes": None,
                "identification_conditionnelle": ident, "piege": piege, "source": source, "origine": origine,
                "remarque": " ".join(remarque), "dependance": dep, "precisions_appliquees": sorted(set(prec)),
            })
    assert vus_adj == set(D.ADJUDICATIONS), set(D.ADJUDICATIONS) - vus_adj
    assert vus_chg == set(D.CHANGEMENTS), set(D.CHANGEMENTS) - vus_chg
    assert vus_piege == set(D.PIEGES) - set(D.ADJUDICATIONS), (set(D.PIEGES) - set(D.ADJUDICATIONS)) ^ vus_piege

    with open(os.path.join(ICI, "reference.jsonl"), "w", encoding="utf-8") as f:
        for r in lignes:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    # ---- fiches
    fiches = []
    for v in vue:
        cas, idl = v["cas"], v["id"]
        a, b = FA[idl], FB[idl]
        o = D.FICHES.get(cas, {})
        adj = []
        des = dict(a["designation"])
        ev = dict(a["evenement_nomme"])
        for champ, cle, sous in (("type", "type", des), ("certitude", "certitude", des)):
            if a["designation"][cle] != b["designation"][cle]:
                assert champ in o, (cas, champ)
                sous[cle] = o[champ]; adj.append("designation." + cle)
            else:
                assert champ not in o, (cas, champ)
        for champ, cle in (("rec", "accompli_dans_le_recit"), ("fig", "accompli_dans_la_figure")):
            if a["evenement_nomme"][cle] != b["evenement_nomme"][cle]:
                assert champ in o, (cas, cle)
                ev[cle] = o[champ]; adj.append("evenement_nomme." + cle)
            else:
                assert champ not in o, (cas, cle)
        if "forme" in o:
            ev["forme"] = o["forme"]; adj.append("evenement_nomme.forme")
        if a["ecart_sujet_figure"] != b["ecart_sujet_figure"]:
            assert "ecart" in o, cas
            ecart = o["ecart"]; adj.append("ecart_sujet_figure")
        else:
            assert "ecart" not in o, cas
            ecart = a["ecart_sujet_figure"]
        if cas in D.PARTICIPANTS:
            pi = D.PARTICIPANTS[cas]; adj.append("participants_implicites")
        else:
            pa = sorted(p["decrit_dans_la_figure"] for p in a["participants_implicites"])
            pb = sorted(p["decrit_dans_la_figure"] for p in b["participants_implicites"])
            assert pa == pb, cas
            pi = a["participants_implicites"]
        fiches.append({"id": idl, "designation": des, "evenement_nomme": ev, "participants_implicites": pi,
                       "ecart_sujet_figure": ecart,
                       "origine": "adjudication" if adj else "accord", "champs_adjuges": adj,
                       "remarque": ("Champs adjugés : " + ", ".join(adj) + ". " if adj else "")
                                   + "Libellés designation.recit et evenement_nomme.forme : texte de A, sauf champ adjugé."})
    with open(os.path.join(ICI, "fiches_reference.jsonl"), "w", encoding="utf-8") as f:
        for r in fiches:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    c = collections.Counter(r["origine"] for r in lignes)
    print("reference.jsonl :", len(lignes), "lignes ;", dict(sorted(c.items())))
    print("fiches_reference.jsonl :", len(fiches), "lignes ;",
          dict(collections.Counter(r["origine"] for r in fiches)))


if __name__ == "__main__":
    main()
