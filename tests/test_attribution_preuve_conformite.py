"""Conformité indépendante de outils/mesure/attribution_preuve.py.

Source des valeurs attendues : spécification de l'étape 0 de la V1 (§§ A1, B1 à B6) et
outils/mesure/ATTRIBUTION_PREUVE.md. Seule la ligne de commande est employée ; les comptes et les précisions
pondérées sont recalculés ici en Fraction, jamais lus dans le code testé.

Les documents sont synthétiques (aucun texte de notice). Graine du générateur : fixée à 20261224 ; une graine
variable reproductible se donne par OEDIPAMAAS_GRAINE_ATTRIBUTION.
"""

import hashlib
import json
import math
import os
import random
import re
import shutil
import subprocess
import sys
from fractions import Fraction
from pathlib import Path

import pytest

RACINE = Path(__file__).resolve().parents[1]
OUTIL = RACINE / "outils" / "mesure" / "attribution_preuve.py"

REEL_R2 = Path("/home/user/donnees/etape0/attribution/r2.json")
REEL_SORTIE = Path("/home/user/donnees/etape0/commande/s.jsonl")

GRAINE_FIXE = 20261224
GRAINE_VARIABLE = int(os.environ.get("OEDIPAMAAS_GRAINE_ATTRIBUTION", "7"))

STATUTS = ("compilee", "partielle", "non_prise_en_charge")
COLONNES_PREUVE = ("mot_egal_type", "inclusion_entre_sens", "direct", "inclusion", "aucune")
USAGES = ("certifie", "appui_lexical_direct", "exploratoire", "hors_usage")
CASES = tuple(f"{s} x {p}" for s in ("compilee", "partielle") for p in ("mot_egal_type", "inclusion_entre_sens"))
FAMILLE_DE_NATURE = {
    "connaissance_non_attestee": "alignement_lexical",
    "designation": "interpretation_syntaxique_et_semantique",
    "identite": "interpretation_syntaxique_et_semantique",
    "lecture_sens": "selection_des_sens",
    "inventaire_non_exhaustif": "selection_des_sens",
}


# --------------------------------------------------------------------------- construction des entrées

def code(notation, statut="compilee", appui="mot_egal_type", usage=None, natures=(), raisons=None,
         verdicts=("accepte",)):
    """Un code au format de la commande ; les champs de texte portent des marqueurs, pour détecter une fuite."""
    if usage is None:
        usage = "appui_lexical_direct" if (statut == "compilee" and appui == "mot_egal_type") else "exploratoire"
    if raisons is None:
        raisons = [] if statut == "compilee" else ["non_couvert(marqueurargument)"]
    hyps = [{"nature": n, "contenu": "MARQUEURCONTENU", "provenance": "MARQUEURPROVENANCE"} for n in natures]
    exploitable = usage == "certifie"
    return {
        "notation": notation,
        "compilation": {"statut": statut, "raisons": list(raisons)},
        "complet": True,
        "complet_diagnostic": True,
        "exploitabilite": {"exploitable": exploitable, "raison": "MARQUEURRAISON" if not exploitable else None},
        "hypotheses": hyps,
        "qualification": {"k": "MARQUEURQUALIF", "famille_justifiee": False, "postulats": [],
                          "connaissances_contestees": [], "connaissances_non_attestees": []},
        "raisons_non_etablissement": [],
        "satisfaction": {
            "statut": "conditionnel", "necessaire": True, "necessaire_etat": "calculee",
            "preuves": [{"referents": {}, "belnap": "V", "derivation": {"positive": True, "negative": False},
                         "certification": {"positive": False, "negative": False}, "verificateur": v,
                         "hypotheses": list(hyps), "terme": "MARQUEURTERME", "appui_lexical": appui}
                        for v in verdicts],
        },
        "usage": {"classe": usage, "appui_lexical": appui, "raison": "MARQUEURUSAGE", "nature": "presentation"},
    }


def document(nom, codes, langue="fr", requete=None, protocole="1.6", usages_filtres=None):
    d = {
        "protocole": protocole, "document": nom, "raisonneur": "noyau-0.4", "qualification": "MARQUEURDOC",
        "versions": {"moteur": "x", "langues": {"texte": langue, "requete": requete or langue}},
        "codes": codes, "ecartes": [], "complet": True, "complet_diagnostic": True, "diagnostic": None,
        "interruption": None, "interruption_diagnostique": None, "erreur": None, "couts_ms": {"lecture": 1.0},
        "lecture": {"genre": "description", "ancrage": "par_construction", "strict": False,
                    "marqueurs_sans_portee": 0},
    }
    if usages_filtres is not None:
        d["usages_filtres"] = usages_filtres
    return d


def document_en_erreur(nom, protocole="1.6"):
    return {"protocole": protocole, "document": nom,
            "erreur": {"code": "delai_depasse", "champ": None, "message": "MARQUEURMESSAGE"}, "codes": None}


def jugement(doc, notation, reponse, poids=None):
    j = {"document": doc, "notation": notation, "reponse": reponse}
    if poids is not None:
        j["poids"] = poids
    return j


def ecrire(chemin, objets):
    chemin.write_text("".join(json.dumps(o, ensure_ascii=False) + "\n" for o in objets), encoding="utf-8")
    return chemin


def lancer(dossier, documents=None, jugements=None, extra=(), entrees=None, outil=OUTIL):
    """Une seule commande. Rend (processus, résultat JSON ou None)."""
    dossier.mkdir(parents=True, exist_ok=True)
    if entrees is None:
        entrees = [ecrire(dossier / "s.jsonl", documents)]
    cmd = [sys.executable, "-I", str(outil), *map(str, entrees),
           "--json", str(dossier / "r.json"), "--md", str(dossier / "r.md"), *map(str, extra)]
    if jugements is not None:
        cmd += ["--jugements", str(ecrire(dossier / "j.jsonl", jugements))]
    p = subprocess.run(cmd, capture_output=True, text=True, cwd=dossier, timeout=300)
    r = None
    if (dossier / "r.json").exists():
        r = json.loads((dossier / "r.json").read_text(encoding="utf-8"))
    return p, r


def reussi(dossier, documents=None, jugements=None, **kw):
    p, r = lancer(dossier, documents, jugements, **kw)
    assert p.returncode == 0, p.stderr
    assert r is not None
    assert (dossier / "r.md").exists()
    return r


def refuse(dossier, documents, jugements=None, extra=()):
    """B4 : refus sans repli (code 2, rien n'est écrit). Rend le message."""
    p, _ = lancer(dossier, documents, jugements, extra=extra)
    assert p.returncode == 2, f"code {p.returncode}, stderr : {p.stderr[-2000:]}"
    for nom in ("r.json", "r.md", "faux_a_classer.jsonl"):
        assert not (dossier / nom).exists(), f"{nom} écrit malgré le refus"
    assert "Traceback" not in p.stderr
    return p.stderr + p.stdout


def proche(obtenu, attendu, quoi=""):
    if attendu is None:
        assert obtenu is None, f"{quoi} : {obtenu!r} au lieu de null"
    else:
        assert obtenu is not None and math.isclose(obtenu, float(attendu), rel_tol=1e-9, abs_tol=1e-12), \
            f"{quoi} : {obtenu!r} au lieu de {attendu} ({float(attendu)})"


# --------------------------------------------------------------------------- modèle de référence (spécification)

def poids_de(j):
    return Fraction(str(j.get("poids", 1)))


def lignes_de_codes(documents, jugements):
    """[(langue, document, code, jugement ou None)] pour les documents sans erreur."""
    juges = {(j["document"], j["notation"]): j for j in jugements}
    return [(d["versions"]["langues"]["texte"], d["document"], c, juges.get((d["document"], c["notation"])))
            for d in documents if d.get("erreur") is None for c in d["codes"]]


def colonnes(selection, tous, poids_donnes):
    """Colonnes d'une ligne de tableau, `tous` étant les codes de la langue."""
    juges = [j for _, _, _, j in selection if j]
    justes = [j for j in juges if j["reponse"] == "juste"]
    faux = [j for j in juges if j["reponse"] in ("fausse", "trop_generale")]
    pj, pf = sum(map(poids_de, justes), Fraction(0)), sum(map(poids_de, faux), Fraction(0))
    tous_juges = [j for _, _, _, j in tous if j]
    total_poids = sum(map(poids_de, tous_juges), Fraction(0))
    total_justes = sum((poids_de(j) for j in tous_juges if j["reponse"] == "juste"), Fraction(0))
    return {
        "codes": len(selection),
        "part_du_volume": Fraction(len(selection), len(tous)) if tous else None,
        "part_du_volume_ponderee": (sum(map(poids_de, juges), Fraction(0)) / total_poids
                                    if poids_donnes and total_poids else None),
        "preuves_acceptees": sum(1 for _, _, c, _ in selection
                                 for p in c["satisfaction"]["preuves"] if p["verificateur"] == "accepte"),
        "justes": len(justes), "faux": len(faux),
        "dont_trop_generales": sum(j["reponse"] == "trop_generale" for j in juges),
        "indecidables": sum(j["reponse"] == "indecidable" for j in juges),
        "precision_ponderee": pj / (pj + pf) if pj + pf else None,
        "part_des_justes": pj / total_justes if total_justes else "libre",
    }


def verifier_ligne(obtenu, attendu, avec_jugements, quoi):
    assert obtenu["codes"] == attendu["codes"], f"{quoi}.codes : {obtenu['codes']} au lieu de {attendu['codes']}"
    proche(obtenu["part_du_volume"], attendu["part_du_volume"], quoi + ".part_du_volume")
    assert obtenu["preuves_acceptees"] == attendu["preuves_acceptees"], quoi + ".preuves_acceptees"
    if not avec_jugements:
        return
    for cle in ("justes", "faux", "dont_trop_generales", "indecidables"):
        assert obtenu[cle] == attendu[cle], f"{quoi}.{cle} : {obtenu[cle]} au lieu de {attendu[cle]}"
    proche(obtenu["precision_ponderee"], attendu["precision_ponderee"], quoi + ".precision_ponderee")
    proche(obtenu["part_du_volume_ponderee"], attendu["part_du_volume_ponderee"], quoi + ".part_ponderee")
    if attendu["part_des_justes"] != "libre":  # aucun juste dans la langue : la spécification ne fixe rien
        proche(obtenu["part_des_justes"], attendu["part_des_justes"], quoi + ".part_des_justes")


def cellule(c):
    appui = c["usage"]["appui_lexical"]
    groupes = {"aucune"} if appui is None else {appui}
    if appui in ("direct", "inclusion"):
        groupes.add("inclusion_entre_sens")
    return c["compilation"]["statut"], groupes


def indicateurs(c):
    """B6 : {famille: {indicateurs}} d'un code (natures non classées : famille `non_classee`, nom libre)."""
    f = {}
    statut = c["compilation"]["statut"]
    if statut != "compilee":
        s = f.setdefault("compilation_des_definitions", set())
        s.add(f"compilation_{statut}")
        s.update("raison:" + r.split("(")[0] for r in c["compilation"]["raisons"])
    for h in c["hypotheses"]:
        fam = FAMILLE_DE_NATURE.get(h["nature"], "non_classee")
        f.setdefault(fam, set()).add("hypothese:" + h["nature"])
    if c["usage"]["appui_lexical"] in ("direct", "inclusion"):
        f.setdefault("selection_des_sens", set()).add("appui:" + c["usage"]["appui_lexical"])
    return f


def ensemble(cle):
    return frozenset() if cle == "aucune" else frozenset(cle.split(" + "))


def verifier_tout(r, documents, jugements):
    """Compare tout le résultat au modèle de référence."""
    avec = jugements is not None
    jugements = jugements or []
    poids_donnes = any("poids" in j for j in jugements)
    lignes = lignes_de_codes(documents, jugements)
    langues = {d["versions"]["langues"]["texte"] for d in documents if d.get("erreur") is None}
    assert set(r["langues"]) >= langues
    assert r["documents"]["total"] == len(documents)
    assert r["documents"]["en_erreur"] == sum(d.get("erreur") is not None for d in documents)

    for lg in sorted(langues):
        tous = [l for l in lignes if l[0] == lg]
        res = r["langues"][lg]
        assert res["total"]["codes"] == len(tous)
        for statut in STATUTS:
            for colonne in COLONNES_PREUVE:
                sel = [l for l in tous if cellule(l[2])[0] == statut and colonne in cellule(l[2])[1]]
                verifier_ligne(res["tableau"][statut][colonne], colonnes(sel, tous, poids_donnes), avec,
                               f"{lg}.tableau.{statut}.{colonne}")
        cert = [l for l in tous if l[2]["usage"]["classe"] == "certifie"]
        verifier_ligne(res["certifies"], colonnes(cert, tous, poids_donnes), avec, f"{lg}.certifies")
        for u in USAGES:
            sel = [l for l in tous if l[2]["usage"]["classe"] == u]
            if sel:
                verifier_ligne(res["par_usage"][u], colonnes(sel, tous, poids_donnes), avec, f"{lg}.usage.{u}")
            else:
                assert res["par_usage"].get(u, {}).get("codes", 0) == 0

        natures = {}
        for l in tous:
            natures.setdefault(frozenset(h["nature"] for h in l[2]["hypotheses"]), []).append(l)
        obtenu = {ensemble(k): v for k, v in res["par_natures_hypotheses"].items() if v["codes"]}
        assert set(obtenu) == set(natures), f"{lg} : combinaisons de natures"
        for k, sel in natures.items():
            verifier_ligne(obtenu[k], colonnes(sel, tous, poids_donnes), avec, f"{lg}.natures.{sorted(k)}")

        if avec:
            retrouves = sum(1 for l in tous if l[3])
            assert res["jointure"]["codes_juges_retrouves"] == retrouves
            assert res["jointure"]["codes_sans_jugement"] == len(tous) - retrouves
        verifier_familles(res["familles"], tous, jugements, poids_donnes, avec, lg)


def verifier_familles(fam, tous, jugements, poids_donnes, avec, lg):
    ind = [(l, indicateurs(l[2])) for l in tous]
    est_faux = lambda l: l[3] is not None and l[3]["reponse"] in ("fausse", "trop_generale")
    tous_faux = [l for l in tous if est_faux(l)]
    poids_faux = sum((poids_de(l[3]) for l in tous_faux), Fraction(0))

    def verifier(obtenu, sel, quoi):
        verifier_ligne(obtenu, colonnes(sel, tous, poids_donnes), avec, quoi)
        if avec and tous_faux:
            f = [l for l in sel if est_faux(l)]
            proche(obtenu["part_des_faux"], Fraction(len(f), len(tous_faux)), quoi + ".part_des_faux")
            proche(obtenu["part_des_faux_ponderee"],
                   sum((poids_de(l[3]) for l in f), Fraction(0)) / poids_faux if poids_donnes else None,
                   quoi + ".part_des_faux_ponderee")

    familles = {f for _, i in ind for f in i}
    assert {k for k, v in fam["par_famille"].items() if v["codes"]} == familles, f"{lg} : familles présentes"
    assert "raisonnement_formel" not in fam["par_famille"]
    for f in familles:
        verifier(fam["par_famille"][f], [l for l, i in ind if f in i], f"{lg}.famille.{f}")
        if f == "non_classee":
            continue  # le nom des indicateurs des natures non classées n'est pas fixé
        noms = {n for _, i in ind for n in i.get(f, ())}
        assert {k for k, v in fam["par_indicateur"][f].items() if v["codes"]} == noms, f"{lg}.{f} : indicateurs"
        for n in noms:
            verifier(fam["par_indicateur"][f][n], [l for l, i in ind if n in i.get(f, ())], f"{lg}.indicateur.{n}")

    combis = {}
    for l, i in ind:
        combis.setdefault(frozenset(i), []).append(l)
    obtenu = {ensemble(k): v for k, v in fam["par_combinaison"].items() if v["codes"]}
    assert set(obtenu) == set(combis), f"{lg} : combinaisons de familles {sorted(map(sorted, obtenu))}"
    for k, sel in combis.items():
        verifier(obtenu[k], sel, f"{lg}.combinaison.{sorted(k)}")

    inconnues = {h["nature"] for l in tous for h in l[2]["hypotheses"] if h["nature"] not in FAMILLE_DE_NATURE}
    assert set(fam["natures_non_classees"]) == inconnues

    verdicts = [(p["verificateur"], l) for l in tous for p in l[2]["satisfaction"]["preuves"]]
    rf = fam["raisonnement_formel"]
    assert rf["preuves_rejetees"] == sum(v == "rejete" for v, _ in verdicts)
    assert rf["preuves_non_verifiees"] == sum(v == "non_verifie" for v, _ in verdicts)
    assert rf["codes_hors_usage"] == sum(l[2]["usage"]["classe"] == "hors_usage" for l in tous)


# --------------------------------------------------------------------------- cas calculés à la main

def corpus_quatre_cases():
    docs = [
        document("d1", [
            code("A1"),                                                   # compilee x mot_egal_type
            code("A2"),
            code("B1", appui="direct"),                                   # compilee x inclusion entre sens
            code("B2", appui="inclusion", verdicts=("accepte", "accepte", "rejete")),
            code("C1", statut="partielle"),                               # partielle x mot_egal_type
            code("D1", statut="partielle", appui="inclusion"),            # partielle x inclusion entre sens
        ]),
        document("d2", [
            code("A1"),                                                   # même notation, autre document
            code("E1", statut="non_prise_en_charge", appui=None, usage="hors_usage", verdicts=("non_verifie",)),
            code("A3"),                                                   # sans jugement
        ]),
    ]
    jug = [
        jugement("d1", "A1", "juste", "3/4"),
        jugement("d1", "A2", "fausse", "1/4"),
        jugement("d2", "A1", "indecidable", 5),
        jugement("d1", "B1", "trop_generale", 2),
        jugement("d1", "B2", "juste", "1/3"),
        jugement("d1", "C1", "juste", 4),
        jugement("d1", "D1", "fausse", "7"),
        jugement("d2", "E1", "fausse", 1),
    ]
    return docs, jug


def test_quatre_cases_calculees_a_la_main(tmp_path):
    docs, jug = corpus_quatre_cases()
    r = reussi(tmp_path, docs, jug)
    t = r["langues"]["fr"]["tableau"]
    # poids jugés : 3/4 + 1/4 + 5 + 2 + 1/3 + 4 + 7 + 1 = 61/3 ; justes : 3/4 + 1/3 + 4 = 61/12
    total, justes = Fraction(61, 3), Fraction(61, 12)
    attendu = {
        # case: (codes, part, justes, faux, indecidables, précision, part pondérée, part des justes)
        ("compilee", "mot_egal_type"): (4, Fraction(4, 9), 1, 1, 1, Fraction(3, 4), 6 / total,
                                        Fraction(3, 4) / justes),
        ("compilee", "inclusion_entre_sens"): (2, Fraction(2, 9), 1, 1, 0, Fraction(1, 7), Fraction(7, 3) / total,
                                               Fraction(1, 3) / justes),
        ("partielle", "mot_egal_type"): (1, Fraction(1, 9), 1, 0, 0, Fraction(1), 4 / total, 4 / justes),
        ("partielle", "inclusion_entre_sens"): (1, Fraction(1, 9), 0, 1, 0, Fraction(0), 7 / total, Fraction(0)),
        ("non_prise_en_charge", "aucune"): (1, Fraction(1, 9), 0, 1, 0, Fraction(0), 1 / total, Fraction(0)),
    }
    for (statut, preuve), (n, part, j, f, i, prec, pp, pdj) in attendu.items():
        c = t[statut][preuve]
        quoi = f"{statut}.{preuve}"
        assert (c["codes"], c["justes"], c["faux"], c["indecidables"]) == (n, j, f, i), quoi
        proche(c["part_du_volume"], part, quoi)
        proche(c["precision_ponderee"], prec, quoi)
        proche(c["part_du_volume_ponderee"], pp, quoi)
        proche(c["part_des_justes"], pdj, quoi)
    # B2 : direct et inclusion rapportés aussi séparément ; trop_generale compté faux
    assert t["compilee"]["direct"]["codes"] == 1 and t["compilee"]["inclusion"]["codes"] == 1
    assert t["compilee"]["direct"]["faux"] == 1 and t["compilee"]["direct"]["dont_trop_generales"] == 1
    assert t["compilee"]["inclusion_entre_sens"]["preuves_acceptees"] == 3  # la preuve rejetée ne compte pas
    verifier_tout(r, docs, jug)


def test_indecidable_hors_du_denominateur_et_trop_generale_fausse(tmp_path):
    docs = [document("d", [code("A1"), code("A2"), code("A3")])]
    base = [jugement("d", "A1", "juste", 1), jugement("d", "A2", "trop_generale", 1),
            jugement("d", "A3", "indecidable", 100)]
    r = reussi(tmp_path, docs, base)
    c = r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]
    assert (c["justes"], c["faux"], c["dont_trop_generales"], c["indecidables"]) == (1, 1, 1, 1)
    proche(c["precision_ponderee"], Fraction(1, 2))


@pytest.mark.parametrize("reponse", ["indecidable", None])
def test_precision_nulle_sans_juste_ni_faux(tmp_path, reponse):
    docs = [document("d", [code("A1")])]
    jug = [] if reponse is None else [jugement("d", "A1", reponse, 1)]
    r = reussi(tmp_path, docs, jug)
    assert r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]["precision_ponderee"] is None
    assert r["langues"]["fr"]["certifies"]["precision_ponderee"] is None


def test_sans_poids_le_defaut_vaut_un_et_les_parts_ponderees_sont_nulles(tmp_path):
    docs = [document("d", [code("A1"), code("A2"), code("A3")])]
    jug = [jugement("d", "A1", "juste"), jugement("d", "A2", "fausse"), jugement("d", "A3", "fausse")]
    r = reussi(tmp_path, docs, jug)
    c = r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]
    proche(c["precision_ponderee"], Fraction(1, 3))
    assert c["part_du_volume_ponderee"] is None
    for v in r["langues"]["fr"]["familles"]["par_famille"].values():
        assert v["part_des_faux_ponderee"] is None
    verifier_tout(r, docs, jug)


def test_un_seul_poids_donne_suffit_les_autres_valent_un(tmp_path):
    docs = [document("d", [code("A1"), code("B1", appui="direct")])]
    jug = [jugement("d", "A1", "juste", "3"), jugement("d", "B1", "fausse")]
    r = reussi(tmp_path, docs, jug)
    t = r["langues"]["fr"]["tableau"]["compilee"]
    proche(t["mot_egal_type"]["part_du_volume_ponderee"], Fraction(3, 4))
    proche(t["inclusion_entre_sens"]["part_du_volume_ponderee"], Fraction(1, 4))


def test_markdown_les_quatre_cases_par_langue(tmp_path):
    docs, jug = corpus_quatre_cases()
    reussi(tmp_path, docs + [document("e1", [code("A1"), code("B1", appui="direct")], langue="en")], jug)
    md = (tmp_path / "r.md").read_text(encoding="utf-8")
    sections = {s[:2]: s for s in md.split("## Langue : ")[1:]}
    assert set(sections) == {"fr", "en"}
    attendu = {"fr": (4, 2, 1, 1), "en": (1, 1, 0, 0)}
    for lg, comptes in attendu.items():
        for case, n in zip(CASES, comptes):
            statut, preuve = case.split(" x ")
            assert re.search(rf"\|\s*{statut}\s*\|\s*{preuve}\s*\|\s*{n}\s*\|", sections[lg]), (lg, case, n)


# --------------------------------------------------------------------------- A1, usages : sortie certifiée

def test_sortie_certifiee_et_sa_precision(tmp_path):
    docs = [document("d", [code("A1", usage="certifie"), code("A2", usage="certifie", appui="inclusion"),
                           code("A3"), code("A4", usage="hors_usage")])]
    jug = [jugement("d", "A1", "juste", "2/3"), jugement("d", "A2", "fausse", "1/3"),
           jugement("d", "A3", "fausse", 10)]
    r = reussi(tmp_path, docs, jug)
    c = r["langues"]["fr"]["certifies"]
    assert (c["codes"], c["justes"], c["faux"]) == (2, 1, 1)
    proche(c["part_du_volume"], Fraction(1, 2))
    proche(c["precision_ponderee"], Fraction(2, 3))
    u = r["langues"]["fr"]["par_usage"]
    assert (u["certifie"]["codes"], u["appui_lexical_direct"]["codes"], u["hors_usage"]["codes"]) == (2, 1, 1)
    verifier_tout(r, docs, jug)


def test_sortie_certifiee_vide_est_un_resultat(tmp_path):
    r = reussi(tmp_path, [document("d", [code("A1"), code("A2", statut="partielle")])])
    assert r["langues"]["fr"]["certifies"]["codes"] == 0
    proche(r["langues"]["fr"]["certifies"]["part_du_volume"], Fraction(0))


def test_document_sans_code(tmp_path):
    r = reussi(tmp_path, [document("vide", [])], [jugement("vide", "A1", "juste", 1)])
    assert r["documents"]["total"] == 1 and r["documents"]["en_erreur"] == 0
    assert r["jointure"]["jugements_sans_code"] == 1
    for lg in r["langues"].values():
        assert lg["total"]["codes"] == 0 and lg["certifies"]["codes"] == 0


def test_langue_du_texte_et_non_de_la_requete(tmp_path):
    docs = [document("a", [code("A1"), code("A2")], langue="fr", requete="en"),
            document("b", [code("A1")], langue="en", requete="en")]
    r = reussi(tmp_path, docs)
    assert r["langues"]["fr"]["total"]["codes"] == 2 and r["langues"]["en"]["total"]["codes"] == 1
    assert r["langues"]["fr"]["documents"] == 1 and r["langues"]["en"]["documents"] == 1


def test_codes_omis_par_l_option_usages_comptes(tmp_path):
    filtre = {"retenus": ["certifie"], "omis": {"exploratoire": 3, "appui_lexical_direct": 2}}
    docs = [document("a", [], usages_filtres=filtre),
            document("b", [code("A1", usage="certifie")],
                     usages_filtres={"retenus": ["certifie"], "omis": {"exploratoire": 4}})]
    r = reussi(tmp_path, docs)
    assert r["langues"]["fr"]["codes_omis_par_usage"] == {"exploratoire": 7, "appui_lexical_direct": 2}
    assert r["langues"]["fr"]["total"]["codes"] == 1
    r2 = reussi(tmp_path / "sans", [document("a", [code("A1")])])
    assert r2["langues"]["fr"]["codes_omis_par_usage"] == {}


# --------------------------------------------------------------------------- hypothèses et familles (B2, B6)

def test_natures_et_familles_multi_etiquettes(tmp_path):
    docs = [document("d", [
        code("A1"),                                                                       # aucune famille
        code("A2", natures=("connaissance_non_attestee", "connaissance_non_attestee")),   # répétée : un code
        code("A3", natures=("designation", "identite", "lecture_sens")),
        code("A4", statut="partielle", appui="inclusion", natures=("inventaire_non_exhaustif",),
             raisons=("non_couvert(marqueurargument)", "non_couvert(autre)", "divergence_des_langues")),
        code("A5", statut="non_prise_en_charge", appui=None, usage="hors_usage", raisons=("metalangage(x)",),
             verdicts=("rejete", "non_verifie")),
        code("A6", appui="direct"),
    ])]
    jug = [jugement("d", "A2", "fausse", 2), jugement("d", "A3", "juste", 1),
           jugement("d", "A4", "trop_generale", 3), jugement("d", "A5", "fausse", 5)]
    r = reussi(tmp_path, docs, jug)
    lg = r["langues"]["fr"]
    f = lg["familles"]
    assert f["par_famille"]["selection_des_sens"]["codes"] == 3  # A3, A4, A6
    proche(f["par_famille"]["selection_des_sens"]["part_des_faux"], Fraction(1, 3))
    proche(f["par_famille"]["selection_des_sens"]["part_des_faux_ponderee"], Fraction(3, 10))
    assert f["par_indicateur"]["compilation_des_definitions"]["raison:non_couvert"]["codes"] == 1
    assert lg["raisons_de_compilation"]["partielle"] == {"non_couvert": 1, "divergence_des_langues": 1}
    assert lg["raisons_de_compilation"]["non_prise_en_charge"] == {"metalangage": 1}
    assert f["raisonnement_formel"]["preuves_rejetees"] == 1
    assert f["raisonnement_formel"]["preuves_non_verifiees"] == 1
    assert f["raisonnement_formel"]["codes_hors_usage"] == 1
    assert f["raisonnement_formel"]["codes_hors_usage_faux"] == 1
    assert f["raisonnement_formel"]["preuves_rejetees_de_codes_faux"] == 1
    assert f["natures_non_classees"] in ({}, [])
    # B6 : l'outil dit ce qu'il ne détecte pas et qu'un indicateur n'est pas une cause
    tout = json.dumps(r["familles"], ensure_ascii=False).lower()
    assert "non détectables" in tout and "cause" in tout
    verifier_tout(r, docs, jug)


@pytest.mark.parametrize("nature", ["connaissance_contestee", "nature_inventee"])
def test_nature_hors_specification_non_classee_et_listee(tmp_path, nature):
    docs = [document("d", [code("A1", natures=(nature, "lecture_sens")), code("A2", natures=(nature,))])]
    r = reussi(tmp_path, docs)
    f = r["langues"]["fr"]["familles"]
    assert nature in f["natures_non_classees"]
    assert f["par_famille"]["non_classee"]["codes"] == 2
    assert f["par_famille"]["selection_des_sens"]["codes"] == 1


# --------------------------------------------------------------------------- jointure (B3)

def test_jointure_listee_et_comptee(tmp_path):
    docs = [document("d1", [code("A1"), code("A2"), code("A3")]), document("d2", [code("A1")]),
            document_en_erreur("d3")]
    jug = [jugement("d1", "A1", "juste", 1),
           jugement("d1", "Z9", "juste", 1),    # notation non rendue
           jugement("d9", "A2", "fausse", 1),   # document absent
           jugement("d3", "A1", "fausse", 1),   # document en erreur
           jugement("d2", "A2", "fausse", 1)]   # notation d'un autre document
    r = reussi(tmp_path, docs, jug)
    j = r["jointure"]
    assert (j["jugements"], j["codes_juges_retrouves"], j["jugements_sans_code"], j["codes_sans_jugement"]) \
        == (5, 1, 4, 3)
    assert sorted((x["document"], x["notation"]) for x in j["liste_jugements_sans_code"]) == \
        [("d1", "Z9"), ("d2", "A2"), ("d3", "A1"), ("d9", "A2")]
    md = (tmp_path / "r.md").read_text(encoding="utf-8")
    assert "Z9" in md and "d9" in md
    # les jugements sans code n'entrent dans aucun poids
    proche(r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]["precision_ponderee"], Fraction(1))
    proche(r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]["part_du_volume_ponderee"], Fraction(1))


def test_jointure_complete(tmp_path):
    docs = [document("d", [code("A1")])]
    r = reussi(tmp_path, docs, [jugement("d", "A1", "juste", 1)])
    assert r["jointure"]["jugements_sans_code"] == 0 and r["jointure"]["codes_sans_jugement"] == 0
    assert r["jointure"]["liste_jugements_sans_code"] == []


# --------------------------------------------------------------------------- B4 : refus sans repli

def test_document_en_erreur_compte_et_liste_sans_message(tmp_path):
    docs = [document("ok", [code("A1")]), document_en_erreur("casse")]
    r = reussi(tmp_path, docs)
    assert r["documents"]["total"] == 2 and r["documents"]["en_erreur"] == 1
    assert "casse" in json.dumps(r["documents"]["liste_en_erreur"])
    assert r["langues"]["fr"]["total"]["codes"] == 1
    md = (tmp_path / "r.md").read_text(encoding="utf-8")
    assert "casse" in md
    assert "MARQUEURMESSAGE" not in md + (tmp_path / "r.json").read_text(encoding="utf-8")


def test_lot_entierement_en_erreur(tmp_path):
    r = reussi(tmp_path, [document_en_erreur("x"), document_en_erreur("y")])
    assert r["documents"]["total"] == 2 and r["documents"]["en_erreur"] == 2
    assert all(lg["total"]["codes"] == 0 for lg in r["langues"].values())


def _retirer(d, chemin):
    for k in chemin[:-1]:
        d = d[k]
    del d[chemin[-1]]


CHAMPS = [
    (("document",), "document"),
    (("versions", "langues", "texte"), "versions.langues.texte"),
    (("codes",), "codes"),
    (("codes", 0, "notation"), "notation"),
    (("codes", 0, "compilation", "statut"), "compilation.statut"),
    (("codes", 0, "compilation", "raisons"), "compilation.raisons"),
    (("codes", 0, "usage"), "usage"),
    (("codes", 0, "usage", "classe"), "usage.classe"),
    (("codes", 0, "usage", "appui_lexical"), "usage.appui_lexical"),
    (("codes", 0, "exploitabilite", "exploitable"), "exploitabilite.exploitable"),
    (("codes", 0, "hypotheses"), "hypotheses"),
    (("codes", 0, "hypotheses", 0, "nature"), "nature"),
    (("codes", 0, "satisfaction", "preuves"), "satisfaction.preuves"),
    (("codes", 0, "satisfaction", "preuves", 0, "verificateur"), "verificateur"),
]


@pytest.mark.parametrize("chemin, attendu", CHAMPS, ids=[a for _, a in CHAMPS])
def test_champ_absent_refus_avec_chemin(tmp_path, chemin, attendu):
    d = document("d", [code("A1", natures=("lecture_sens",))])
    _retirer(d, chemin)
    message = refuse(tmp_path, [document("ok", [code("B1")]), d])
    assert attendu in message, message


def test_appui_lexical_null_est_present_et_admis(tmp_path):
    r = reussi(tmp_path, [document("d", [code("A1", appui=None, usage="exploratoire")])])
    assert r["langues"]["fr"]["tableau"]["compilee"]["aucune"]["codes"] == 1


def _poser(d, chemin, valeur):
    for k in chemin[:-1]:
        d = d[k]
    d[chemin[-1]] = valeur


@pytest.mark.parametrize("chemin", [
    ("codes", 0, "compilation", "statut"),
    ("codes", 0, "usage", "classe"),
    ("codes", 0, "usage", "appui_lexical"),
    ("codes", 0, "satisfaction", "preuves", 0, "verificateur"),
], ids=["statut", "classe", "appui", "verdict"])
def test_valeur_inconnue_refusee(tmp_path, chemin):
    d = document("d", [code("A1")])
    _poser(d, chemin, "valeur_inconnue")
    refuse(tmp_path, [d])


@pytest.mark.parametrize("classe, exploitable", [("certifie", False), ("exploratoire", True),
                                                 ("appui_lexical_direct", True), ("hors_usage", True)])
def test_certifie_equivaut_a_exploitable(tmp_path, classe, exploitable):
    d = document("d", [code("A1")])
    d["codes"][0]["usage"]["classe"] = classe
    d["codes"][0]["exploitabilite"]["exploitable"] = exploitable
    refuse(tmp_path, [d])


@pytest.mark.parametrize("second", ["juste", "fausse"])
def test_jugement_en_double_refuse(tmp_path, second):
    docs = [document("d", [code("A1")])]
    refuse(tmp_path, docs, [jugement("d", "A1", "juste", 1), jugement("d", "A1", second, 1)])


def test_jugement_en_double_sans_code_refuse(tmp_path):
    docs = [document("d", [code("A1")])]
    refuse(tmp_path, docs, [jugement("z", "Z1", "juste", 1), jugement("z", "Z1", "juste", 1)])


@pytest.mark.parametrize("reponse", ["vraie", "Juste", "", None, "trop_précise"])
def test_reponse_inconnue_refusee(tmp_path, reponse):
    docs = [document("d", [code("A1")])]
    refuse(tmp_path, docs, [{"document": "d", "notation": "A1", "reponse": reponse, "poids": 1}])


@pytest.mark.parametrize("poids", [0, -1, 0.0, "0", "0/3", "-1/2", "1/0", "beaucoup", True],
                         ids=repr)
def test_poids_non_positif_ou_illisible_refuse(tmp_path, poids):
    docs = [document("d", [code("A1")])]
    refuse(tmp_path, docs, [{"document": "d", "notation": "A1", "reponse": "juste", "poids": poids}])


@pytest.mark.parametrize("poids", ["1/1000000000000", 1e-9, 10 ** 12, "22/7"], ids=repr)
def test_poids_positif_extreme_admis(tmp_path, poids):
    docs = [document("d", [code("A1"), code("A2")])]
    r = reussi(tmp_path, docs, [jugement("d", "A1", "juste", poids), jugement("d", "A2", "fausse", 1)])
    p = Fraction(str(poids))
    proche(r["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]["precision_ponderee"], p / (p + 1))


@pytest.mark.parametrize("manque", ["document", "notation", "reponse"])
def test_jugement_champ_absent_refuse(tmp_path, manque):
    j = jugement("d", "A1", "juste", 1)
    del j[manque]
    assert manque in refuse(tmp_path, [document("d", [code("A1")])], [j])


def test_doubles_de_document_et_de_notation_refuses(tmp_path):
    refuse(tmp_path / "doc", [document("d", [code("A1")]), document("d", [code("A2")])])
    refuse(tmp_path / "not", [document("d", [code("A1"), code("A1")])])


# --------------------------------------------------------------------------- B1, B3 : plusieurs entrées, empreintes

def test_plusieurs_entrees_empreintes_et_protocoles(tmp_path):
    a = ecrire(tmp_path / "a.jsonl", [document("a", [code("A1")], protocole="1.5")])
    b = ecrire(tmp_path / "b.jsonl", [document("b", [code("A1")], protocole="1.6"),
                                      document("c", [code("A2")], protocole="1.6", langue="en")])
    jug = [jugement("a", "A1", "juste", 1)]
    r = reussi(tmp_path, None, jug, entrees=[a, b])
    sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
    assert [e["sha256"] for e in r["entrees"]["sorties"]] == [sha(a), sha(b)]
    assert r["entrees"]["jugements"]["sha256"] == sha(tmp_path / "j.jsonl")
    assert r["protocoles_lus"] == {"1.5": 1, "1.6": 2}
    assert r["documents"]["total"] == 3
    assert r["langues"]["fr"]["total"]["codes"] == 2 and r["langues"]["en"]["total"]["codes"] == 1
    md = (tmp_path / "r.md").read_text(encoding="utf-8")
    assert sha(a) in md and sha(b) in md and sha(tmp_path / "j.jsonl") in md


# --------------------------------------------------------------------------- échantillon de faux (B6)

def corpus_faux():
    """fr et en ; dans chaque langue 6 faux par case (dont des trop_generale), des justes et des faux hors cases."""
    docs, jug = [], []
    formes = {"compilee x mot_egal_type": ("compilee", "mot_egal_type"),
              "compilee x inclusion_entre_sens": ("compilee", "direct"),
              "partielle x mot_egal_type": ("partielle", "mot_egal_type"),
              "partielle x inclusion_entre_sens": ("partielle", "inclusion")}
    for lg in ("fr", "en"):
        for k, (case, (statut, appui)) in enumerate(formes.items()):
            codes = []
            for i in range(10):
                n = f"N{k}{i}"
                codes.append(code(n, statut=statut, appui=appui, natures=("lecture_sens",) if i % 2 else ()))
                rep = "fausse" if i < 4 else "trop_generale" if i < 6 else "juste" if i < 8 else \
                    "indecidable" if i == 8 else None
                if rep:
                    jug.append(jugement(f"{lg}{k}", n, rep, i + 1))
            docs.append(document(f"{lg}{k}", codes, langue=lg))
        docs.append(document(f"{lg}h", [code("H1", statut="non_prise_en_charge", appui="direct"),
                                        code("H2", appui=None, usage="exploratoire")], langue=lg))
        jug += [jugement(f"{lg}h", "H1", "fausse", 1), jugement(f"{lg}h", "H2", "trop_generale", 1)]
    return docs, jug


def tirer(dossier, docs, jug, n, graine, **kw):
    r = reussi(dossier, docs, jug, extra=("--echantillon-faux", n, "--graine", graine,
                                          "--faux-a-classer", dossier / "faux.jsonl"), **kw)
    brut = (dossier / "faux.jsonl").read_text(encoding="utf-8")
    return r, brut, [json.loads(x) for x in brut.splitlines()]


def paires(lignes):
    return {(x["document"], x["notation"]) for x in lignes}


@pytest.mark.parametrize("n", [1, 3, 6, 50])
def test_echantillon_taille_contenu_et_aucun_texte(tmp_path, n):
    docs, jug = corpus_faux()
    r, brut, lignes = tirer(tmp_path, docs, jug, n, "publique-1")
    codes = {(d["document"], c["notation"]): (d["versions"]["langues"]["texte"], c)
             for d in docs for c in d["codes"]}
    faux = {(j["document"], j["notation"]) for j in jug if j["reponse"] in ("fausse", "trop_generale")}
    assert len(paires(lignes)) == len(lignes)
    assert paires(lignes) <= faux
    par_case = {}
    for x in lignes:
        assert set(x) == {"document", "notation", "langue", "case", "indicateurs"}
        lg, c = codes[x["document"], x["notation"]]
        statut, groupes = cellule(c)
        col = "mot_egal_type" if "mot_egal_type" in groupes else "inclusion_entre_sens"
        assert x["langue"] == lg and x["case"] == f"{statut} x {col}"
        assert {f: set(v) for f, v in x["indicateurs"].items()} == indicateurs(c)
        par_case[lg, x["case"]] = par_case.get((lg, x["case"]), 0) + 1
    assert par_case == {(lg, c): min(n, 6) for lg in ("fr", "en") for c in CASES}
    for lg in ("fr", "en"):
        cases = r["echantillon_faux"]["cases"][lg]
        for c in CASES:
            assert cases[c] == {"faux": 6, "tires": min(n, 6)}
        assert cases["hors_des_quatre_cases"]["faux"] == 2
    assert "MARQUEUR" not in brut.upper().replace("MARQUEURS_SANS_PORTEE", "")


def test_echantillon_reproductible_independant_de_l_ordre_et_emboite(tmp_path):
    docs, jug = corpus_faux()
    _, a, la = tirer(tmp_path / "a", docs, jug, 2, "g1")
    _, b, _ = tirer(tmp_path / "b", docs, jug, 2, "g1")
    assert a == b
    rnd = random.Random(GRAINE_FIXE)
    docs2 = [dict(d, codes=rnd.sample(d["codes"], len(d["codes"]))) for d in rnd.sample(docs, len(docs))]
    jug2 = rnd.sample(jug, len(jug))
    _, _, lc = tirer(tmp_path / "c", docs2, jug2, 2, "g1")
    assert paires(lc) == paires(la)
    _, _, ld = tirer(tmp_path / "d", docs, jug, 4, "g1")
    assert paires(la) <= paires(ld)
    # tirage sans les poids
    jug3 = [dict(j, poids=1000 - int(Fraction(str(j["poids"])))) for j in jug]
    _, _, le = tirer(tmp_path / "e", docs, jug3, 2, "g1")
    assert paires(le) == paires(la)
    tirages = {frozenset(paires(tirer(tmp_path / f"g{i}", docs, jug, 2, f"autre-{i}")[2])) for i in range(5)}
    assert len(tirages) > 1


def test_echantillon_fichier_par_defaut_a_cote_du_json(tmp_path):
    docs, jug = corpus_faux()
    reussi(tmp_path, docs, jug, extra=("--echantillon-faux", 1, "--graine", "g"))
    assert len((tmp_path / "faux_a_classer.jsonl").read_text(encoding="utf-8").splitlines()) == 8


def test_echantillon_sans_aucun_faux(tmp_path):
    docs = [document("d", [code("A1")])]
    _, brut, lignes = tirer(tmp_path, docs, [jugement("d", "A1", "juste", 1)], 3, "g")
    assert lignes == []


@pytest.mark.parametrize("options, avec_jugements", [
    (("--echantillon-faux", 3, "--graine", "g"), False),
    (("--echantillon-faux", 3), True),
    (("--echantillon-faux", 0, "--graine", "g"), True),
    (("--echantillon-faux", -2, "--graine", "g"), True),
], ids=["sans_jugements", "sans_graine", "n_nul", "n_negatif"])
def test_echantillon_refus(tmp_path, options, avec_jugements):
    docs, jug = corpus_faux()
    refuse(tmp_path, docs, jug if avec_jugements else None, extra=options)


# --------------------------------------------------------------------------- B5 : une commande sur un lot neuf

def test_lot_neuf_une_commande_sans_jugements(tmp_path):
    docs, _ = corpus_quatre_cases()
    r = reussi(tmp_path / "a", docs)
    t = r["langues"]["fr"]["tableau"]
    assert [t["compilee"]["mot_egal_type"]["codes"], t["compilee"]["inclusion_entre_sens"]["codes"],
            t["partielle"]["mot_egal_type"]["codes"], t["partielle"]["inclusion_entre_sens"]["codes"]] == [4, 2, 1, 1]
    for statut in STATUTS:
        for col in COLONNES_PREUVE:
            assert t[statut][col].get("precision_ponderee") is None
            assert t[statut][col].get("part_du_volume_ponderee") is None
    verifier_tout(r, docs, None)
    assert not (tmp_path / "a" / "faux_a_classer.jsonl").exists()


def test_lot_neuf_outil_seul_et_resultat_deterministe(tmp_path):
    """B1 : l'outil ne dépend pas du moteur ; B5 : il recalcule seul, à l'identique."""
    isole = tmp_path / "isole"
    isole.mkdir()
    outil = Path(shutil.copy(OUTIL, isole / "attribution_preuve.py"))
    docs, jug = corpus_quatre_cases()
    d = tmp_path / "lot"
    reussi(d, docs, jug, outil=outil)
    premier = (d / "r.json").read_bytes(), (d / "r.md").read_bytes()
    reussi(d, docs, jug, outil=outil)
    assert ((d / "r.json").read_bytes(), (d / "r.md").read_bytes()) == premier


# --------------------------------------------------------------------------- propriété générale (générateur)

def generer(graine):
    rnd = random.Random(graine)
    natures = list(FAMILLE_DE_NATURE) + ["connaissance_contestee"]
    tetes = ["non_couvert", "non_lie", "metalangage", "divergence_des_langues", "coupe"]
    docs, jug = [], []
    avec_poids = rnd.random() < 0.8
    for i in range(rnd.randint(1, 12)):
        nom = f"doc{i}"
        if rnd.random() < 0.1:
            docs.append(document_en_erreur(nom))
            continue
        codes = []
        for k in range(rnd.randint(0, 15)):
            statut = rnd.choice(STATUTS)
            appui = rnd.choice(["mot_egal_type", "direct", "inclusion", None])
            if rnd.random() < 0.15:
                usage = "certifie"
            elif statut == "compilee" and appui == "mot_egal_type":
                usage = rnd.choice(["appui_lexical_direct", "hors_usage"])
            else:
                usage = rnd.choice(["exploratoire", "hors_usage"])
            raisons = [] if statut == "compilee" else [
                t if t == "divergence_des_langues" else f"{t}(x{rnd.randint(0, 3)})"
                for t in rnd.sample(tetes, rnd.randint(1, 3))]
            codes.append(code(f"N{k}", statut=statut, appui=appui, usage=usage, raisons=raisons,
                              natures=rnd.sample(natures, rnd.choice([0, 0, 1, 2, 3])),
                              verdicts=[rnd.choice(["accepte", "accepte", "rejete", "non_verifie"])
                                        for _ in range(rnd.randint(0, 3))]))
            if rnd.random() < 0.7:
                poids = None
                if avec_poids:
                    poids = rnd.choice([f"{rnd.randint(1, 50)}/{rnd.randint(1, 50)}", rnd.randint(1, 9), 0.5, 2.25])
                jug.append(jugement(nom, f"N{k}",
                                    rnd.choice(["juste", "fausse", "trop_generale", "indecidable"]), poids))
        docs.append(document(nom, codes, langue=rnd.choice(["fr", "en"]), protocole=rnd.choice(["1.5", "1.6"])))
    for i in range(rnd.randint(0, 3)):
        jug.append(jugement("absent", f"Z{i}", "juste", "1/2" if avec_poids else None))
    rnd.shuffle(jug)
    return docs, jug


@pytest.mark.parametrize("graine", [GRAINE_FIXE + i for i in range(8)]
                         + [GRAINE_VARIABLE * 1000 + i for i in range(4)])
def test_propriete_comptes_et_precisions(tmp_path, graine):
    docs, jug = generer(graine)
    avec = random.Random(graine + 1).random() < 0.85
    r = reussi(tmp_path, docs, jug if avec else None)
    try:
        verifier_tout(r, docs, jug if avec else None)
        if avec:
            rendus = {(d["document"], c["notation"]) for d in docs if d.get("erreur") is None for c in d["codes"]}
            sans = sorted((j["document"], j["notation"]) for j in jug
                          if (j["document"], j["notation"]) not in rendus)
            assert sorted((x["document"], x["notation"])
                          for x in r["jointure"]["liste_jugements_sans_code"]) == sans
    except (AssertionError, KeyError) as e:
        raise AssertionError(f"graine {graine} : {e!r}") from e


# --------------------------------------------------------------------------- sortie réelle déjà calculée

@pytest.mark.skipif(not (REEL_R2.exists() and REEL_SORTIE.exists()),
                    reason="données réelles de l'étape 0 absentes (/home/user/donnees/etape0, hors dépôt)")
def test_sortie_reelle_somme_des_cases_egale_nombre_de_codes():
    r = json.loads(REEL_R2.read_text(encoding="utf-8"))
    codes, empreinte = {}, hashlib.sha256()
    with REEL_SORTIE.open("rb") as f:
        for ligne in f:
            empreinte.update(ligne)
            d = json.loads(ligne)
            if d.get("erreur") is None:
                lg = d["versions"]["langues"]["texte"]
                codes[lg] = codes.get(lg, 0) + len(d["codes"])
    assert [e["sha256"] for e in r["entrees"]["sorties"]] == [empreinte.hexdigest()]
    assert set(r["langues"]) == set(codes)
    for lg, attendu in codes.items():
        res = r["langues"][lg]
        t = res["tableau"]
        assert sum(t[s][p]["codes"] for s in STATUTS
                   for p in ("mot_egal_type", "inclusion_entre_sens", "aucune")) == attendu
        assert res["total"]["codes"] == attendu
        for s in STATUTS:
            assert t[s]["direct"]["codes"] + t[s]["inclusion"]["codes"] == t[s]["inclusion_entre_sens"]["codes"]
        assert sum(v["codes"] for v in res["par_usage"].values()) == attendu
        assert sum(v["codes"] for v in res["par_natures_hypotheses"].values()) == attendu
        assert sum(v["codes"] for v in res["familles"]["par_combinaison"].values()) == attendu
        j = res["jointure"]
        assert j["codes_juges_retrouves"] + j["codes_sans_jugement"] == attendu
    jt = r["jointure"]
    assert jt["codes_juges_retrouves"] + jt["jugements_sans_code"] == jt["jugements"]


# --------------------------------------------------------------------------- jugements sans poids (« Entrées »)
# ATTRIBUTION_PREUVE.md : `sans_poids` compte toutes les lignes sans champ `poids`, jointes ou non ;
# `melange_pondere` est vrai s'il y en a et s'il y a aussi des lignes pondérées ; une ligne d'avertissement est alors
# écrite dans le .md (section « Jointure ») et sur stderr ; aucun refus, aucune estimation changée (poids 1).
# Le texte de l'avertissement n'est pas fixé : on exige seulement qu'il parle des poids.

PARLE_DES_POIDS = re.compile(r"poids|pondér", re.IGNORECASE)


def lancer_poids(dossier, docs, jug, **kw):
    """Commande réussie (aucun refus). Rend (résultat, lignes de stderr sur les poids, section « Jointure »)."""
    p, r = lancer(dossier, docs, jug, **kw)
    assert p.returncode == 0, p.stderr
    assert r is not None
    md = (dossier / "r.md").read_text(encoding="utf-8")
    sections = [s for s in re.split(r"(?m)^#{1,6}[ \t]+", md) if s.startswith("Jointure")]
    assert sections, "pas de section « Jointure » dans le .md"
    # les nombres sont neutralisés pour comparer deux sections de même gabarit
    jointure = [re.sub(r"\d+", "N", x.strip()) for s in sections for x in s.splitlines()[1:] if x.strip()]
    return r, [x for x in p.stderr.splitlines() if PARLE_DES_POIDS.search(x)], jointure


def champs_poids(r):
    j = r["entrees"]["jugements"]
    assert type(j["sans_poids"]) is int and type(j["melange_pondere"]) is bool, j
    return j["sans_poids"], j["melange_pondere"]


def sans_avertissement(stderr, jointure):
    assert stderr == [], stderr
    fautives = [x for x in jointure if PARLE_DES_POIDS.search(x) and re.search(r"(?i)avertissement|attention", x)]
    assert fautives == [], fautives


def completer(jug, un=1):
    return [j if "poids" in j else dict(j, poids=un) for j in jug]


def depouiller(jug, garder=()):
    """Retire `poids` de toutes les lignes, sauf celles dont le rang est dans `garder`."""
    return [j if i in garder else {k: v for k, v in j.items() if k != "poids"} for i, j in enumerate(jug)]


def test_aucun_poids_toutes_les_lignes_comptees_sans_avertissement(tmp_path):
    docs, base = corpus_quatre_cases()
    jug = depouiller(base + [jugement("absent", "Z1", "juste"), jugement("d1", "Z2", "fausse")])
    r, stderr, jointure = lancer_poids(tmp_path, docs, jug)
    assert champs_poids(r) == (len(base) + 2, False)
    sans_avertissement(stderr, jointure)
    verifier_tout(r, docs, jug)


def test_tous_ponderes_dont_des_poids_un_explicites(tmp_path):
    docs, base = corpus_quatre_cases()
    jug = base + [jugement("absent", "Z1", "juste", 1), jugement("d1", "Z2", "fausse", "1")]
    r, stderr, jointure = lancer_poids(tmp_path, docs, jug)
    assert champs_poids(r) == (0, False)
    sans_avertissement(stderr, jointure)


def test_fichier_de_jugements_vide(tmp_path):
    r, stderr, jointure = lancer_poids(tmp_path, [document("d", [code("A1")])], [])
    assert champs_poids(r) == (0, False)
    sans_avertissement(stderr, jointure)


def test_melange_compte_exact_lignes_non_jointes_comprises_et_avertissement(tmp_path):
    docs, base = corpus_quatre_cases()
    docs = docs + [document_en_erreur("casse")]
    jug = depouiller(base, garder=range(3, len(base))) + [   # 3 lignes jointes sans poids
        jugement("absent", "Z1", "juste"),                   # document absent
        jugement("d1", "Z2", "fausse"),                      # notation non rendue
        jugement("casse", "A1", "indecidable"),              # document en erreur
        jugement("absent", "Z3", "juste", 9),                # non jointe et pondérée : non comptée
    ]
    r, stderr, jointure = lancer_poids(tmp_path / "mel", docs, jug)
    assert champs_poids(r) == (6, True)
    assert len(stderr) == 1, stderr
    _, _, pondere = lancer_poids(tmp_path / "pond", docs, completer(jug))
    _, _, nu = lancer_poids(tmp_path / "nu", docs, depouiller(jug))
    avertissement = [x for x in jointure if x not in pondere and x not in nu]
    assert any(PARLE_DES_POIDS.search(x) for x in avertissement), (jointure, pondere, nu)
    verifier_tout(r, docs, jug)                              # les lignes sans poids valent 1


@pytest.mark.parametrize("ligne_nue", [jugement("d1", "A1", "juste"), jugement("absent", "Z9", "fausse")],
                         ids=["jointe", "non_jointe"])
def test_melange_une_seule_ligne_sans_poids(tmp_path, ligne_nue):
    docs, base = corpus_quatre_cases()
    cle = (ligne_nue["document"], ligne_nue["notation"])
    jug = [j for j in base if (j["document"], j["notation"]) != cle] + [ligne_nue]
    r, stderr, _ = lancer_poids(tmp_path, docs, jug)
    assert champs_poids(r) == (1, True)
    assert len(stderr) == 1, stderr
    verifier_tout(r, docs, jug)


@pytest.mark.parametrize("ponderee", [jugement("d1", "A1", "juste", 1), jugement("absent", "Z9", "juste", "5/2")],
                         ids=["jointe_poids_un", "non_jointe"])
def test_melange_une_seule_ligne_ponderee(tmp_path, ponderee):
    docs, base = corpus_quatre_cases()
    cle = (ponderee["document"], ponderee["notation"])
    jug = depouiller([j for j in base if (j["document"], j["notation"]) != cle]) + [ponderee]
    r, stderr, _ = lancer_poids(tmp_path, docs, jug)
    assert champs_poids(r) == (len(jug) - 1, True)
    assert len(stderr) == 1, stderr


def generer_melange(graine):
    """Corpus de `generer`, poids tirés ligne à ligne ; au moins une ligne jointe pondérée et une ligne nue."""
    docs, jug = generer(graine)
    rnd = random.Random(graine + 2)
    docs.append(document("temoin", [code("T1"), code("T2")]))
    jug = [dict(j) for j in jug]
    for j in jug:
        if rnd.random() < 0.5:
            j.pop("poids", None)
        else:
            j.setdefault("poids", rnd.choice(["3/7", 4, 0.5]))
    jug += [jugement("temoin", "T1", "juste", "2/3"), jugement("temoin", "T2", "fausse")]
    rnd.shuffle(jug)
    return docs, jug


@pytest.mark.parametrize("un", [1, "1"], ids=repr)
@pytest.mark.parametrize("graine", [GRAINE_FIXE + i for i in range(6)]
                         + [GRAINE_VARIABLE * 1000 + i for i in range(3)])
def test_metamorphique_poids_un_explicite_ne_change_aucune_estimation(tmp_path, graine, un):
    docs, jug = generer_melange(graine)
    nues = sum("poids" not in j for j in jug)
    try:
        commune = [ecrire(tmp_path / "s.jsonl", docs)]  # même fichier : `documents` porte son chemin
        a, stderr_a, _ = lancer_poids(tmp_path / "a", None, jug, entrees=commune)
        b, stderr_b, jointure_b = lancer_poids(tmp_path / "b", None, completer(jug, un), entrees=commune)
        assert champs_poids(a) == (nues, True)
        assert champs_poids(b) == (0, False)
        assert len(stderr_a) == 1, stderr_a
        sans_avertissement(stderr_b, jointure_b)
        for cle in ("langues", "jointure", "documents"):
            assert a[cle] == b[cle], cle
        verifier_tout(a, docs, jug)
    except (AssertionError, KeyError) as e:
        raise AssertionError(f"graine {graine} : {e!r}") from e


def test_sans_aucun_poids_poser_un_ne_change_que_les_parts_ponderees(tmp_path):
    """Cas limite de la propriété précédente : « null si aucun jugement ne donne de `poids` » (« Sorties »)."""
    docs, base = corpus_quatre_cases()
    jug = depouiller(base)
    a, _, _ = lancer_poids(tmp_path / "a", docs, jug)
    b, _, _ = lancer_poids(tmp_path / "b", docs, completer(jug))
    ca = a["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]
    cb = b["langues"]["fr"]["tableau"]["compilee"]["mot_egal_type"]
    assert ca["part_du_volume_ponderee"] is None and cb["part_du_volume_ponderee"] is not None
    for cle in ("codes", "justes", "faux", "indecidables", "precision_ponderee", "part_du_volume", "part_des_justes"):
        assert ca[cle] == cb[cle], cle
