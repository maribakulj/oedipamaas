#!/usr/bin/env python3
"""Mesure X-norm du canal A- des sujets declares (docs/CANAL_SUJETS.md, § 8 et § 7 bis).

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de MESURE hors moteur (lecture de JSONL, comptes,
intervalles de Wilson, mise en forme). Il ne construit ni ne manipule de connaissances et n'est pas distribue avec le
moteur ; le canal reste du Prolog et n'est lance que par sa commande. Les definitions sont celles de
PROTOCOLE_MESURE.md (fige avant tout calcul ; empreinte dans EMPREINTES.tsv).

Usage : LANG=C.UTF-8 LC_ALL=C.UTF-8 python3 -I mesurer.py [--sans-canal]
  --sans-canal : ne relance pas le canal, relit les sorties brutes deja gardees dans brut/ (rejeu du calcul seul).
Aucun acces reseau. Ne modifie ni le canal, ni les tables, ni le corpus, ni la cle, ni les temoins.
"""
import hashlib
import json
import math
import os
import subprocess
import sys

DOSSIER = os.path.dirname(os.path.abspath(__file__))
BRUT = os.path.join(DOSSIER, "brut")
XN = "/home/user/donnees/etudes/chantier_r_2012/xnorm_v2"
ENTREE = os.path.join(XN, "entree_sujets.jsonl")
CLE = os.path.join(XN, "cle_SCELLEE_xnorm.jsonl")          # reference de developpement (lue par la mesure seulement)
CORPUS = os.path.join(XN, "corpus.jsonl")                  # marqueurs de circularite (idem)
TEMOINS = "/home/user/wt-a-impl/tests/plunit/donnees_sujets/temoins_metaphoriques.jsonl"
TEMOINS_SHA = "7b10055473409026ddd235bea876cb5687f405cf44c13a8e775c361a9cc66f6b"
COMMANDE = "/home/user/wt-a-impl/oedipamaas/sujets/commande_sujets.pl"
TABLES = {"v2": "/home/user/donnees/sujets/table_2012_v2", "v1": "/home/user/donnees/sujets/table_2012"}
Z = 1.96


def sha(chemin):
    return hashlib.sha256(open(chemin, "rb").read()).hexdigest()


def jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


# ---------------------------------------------------------------- statistiques
def wilson(k, n):
    """Intervalle de Wilson a 95 % (z = 1,96) ; None si n == 0."""
    if n == 0:
        return None
    p = k / n
    d = 1 + Z * Z / n
    c = (p + Z * Z / (2 * n)) / d
    h = Z * math.sqrt(p * (1 - p) / n + Z * Z / (4 * n * n)) / d
    return [round(max(0.0, c - h), 4), round(min(1.0, c + h), 4)]


def prop(k, n):
    return {"k": k, "n": n, "valeur": (round(k / n, 4) if n else None), "wilson95": wilson(k, n)}


# ---------------------------------------------------------------- hierarchie (§ 7 bis)
def brut_prefixe(x, y):
    return y != x and y.startswith(x)


def ancetre(x, y):
    """§ 7 bis : X ancetre de Y si Y commence par X, sauf lettre doublee (X finit par une lettre et Y continue par la
    meme lettre) ; une cle entre parentheses ne prefixe pas une autre cle (protocole § 3 : X finissant par ')' ne prefixe
    pas Y quand le reste de Y commence par '(' ; le cas '11H(JEROME)' / '11H(JEROME OF PRAGUE)' est deja exclu par le
    prefixe de chaine)."""
    if not brut_prefixe(x, y):
        return False
    reste = y[len(x):]
    if x[-1].isalpha() and reste[0] == x[-1]:
        return False
    if x.endswith(")") and reste.startswith("("):
        return False
    return True


def juste_strict(d, refs):
    return d in refs


def juste_large(d, refs):
    return any(d == r or ancetre(d, r) or ancetre(r, d) for r in refs)


# ---------------------------------------------------------------- statuts (§ 5)
def classer(statut):
    """Retourne (categorie, variante) ; categorie dans designe, ambigu, non_resolu, inconnu."""
    if statut.startswith("declare("):
        return "designe", "declare"
    if statut.startswith("designe_sous_hypothese("):
        if "designation_partielle(prefixe_de_titre)" in statut:
            return "designe", "prefixe_de_titre"
        if "designation_partielle(nom_seul)" in statut:
            return "designe", "nom_seul"
        if statut == "designe_sous_hypothese(usage_conventionnel)":
            return "designe", "complet"
        return "inconnu", None
    if statut.startswith("ambigu("):
        return "ambigu", None
    if statut == "non_resolu":
        return "non_resolu", None
    return "inconnu", None


# ---------------------------------------------------------------- lancement du canal
def lancer(nom, lot):
    os.makedirs(BRUT, exist_ok=True)
    sortie = os.path.join(BRUT, "sortie_%s.jsonl" % nom)
    env = dict(os.environ, LANG="C.UTF-8", LC_ALL="C.UTF-8")
    r = subprocess.run(["swipl", COMMANDE, "--entree", lot, "--sortie", sortie, "--table", TABLES[nom]],
                       capture_output=True, text=True, env=env)
    with open(os.path.join(BRUT, "stderr_%s.txt" % nom), "w", encoding="utf-8") as f:
        f.write("code=%d\n--- stdout\n%s\n--- stderr\n%s\n" % (r.returncode, r.stdout, r.stderr))
    if r.returncode != 0:
        sys.exit("LE CANAL A REFUSE LE LOT (table %s, code %d) : %s" % (nom, r.returncode, r.stderr.strip()[-2000:]))
    return sortie


def verifier_empreintes():
    attendu = {}
    with open(os.path.join(DOSSIER, "EMPREINTES.tsv"), encoding="utf-8") as f:
        next(f)
        for l in f:
            c, h = l.rstrip("\n").split("\t")
            attendu[c] = h
    if sha(TEMOINS) != TEMOINS_SHA:
        sys.exit("empreinte des temoins differente de l'attendue")
    for c, h in attendu.items():
        if sha(c) != h:
            sys.exit("empreinte differente : %s (le fichier a change depuis le gel)" % c)


# ---------------------------------------------------------------- evaluation par titre
def evaluer(sortie, titres, refs, circ):
    """titres : liste de lignes d'entree (corpus). Retourne (enregistrements, anomalies)."""
    docs = {}
    for l in jsonl(sortie):
        docs[l["document"]] = l
    recs, anomalies = [], []
    for t in titres:
        i = t["id"]
        doc = docs.get(i)
        if doc is None:
            anomalies.append({"id": i, "titre": t["titre"], "anomalie": "document absent de la sortie"})
            continue
        ds = [d for d in doc["designations"] if d["declaration"] == "titre"]
        if len(ds) != 1:
            anomalies.append({"id": i, "titre": t["titre"], "anomalie": "%d designation(s) `titre`" % len(ds)})
            continue
        d = ds[0]
        cat, var = classer(d["statut"])
        if cat == "inconnu":
            anomalies.append({"id": i, "titre": t["titre"], "anomalie": "statut non reconnu : " + d["statut"]})
            continue
        r = {"id": i, "langue": t["langue"], "titre": t["titre"], "statut": d["statut"], "categorie": cat,
             "variante": var, "notations": d["notations"], "forme_normalisee": d["forme_normalisee"],
             "circulaire": circ[i]}
        if i in refs:
            p921 = {n["notation"] for n in refs[i]["p921_dans_les_divisions"]}
            p180 = {n["notation"] for n in refs[i]["p180_dans_les_divisions"]}
            r["p921"], r["p180"] = sorted(p921), sorted(p180)
            for nom, ens in (("p921", p921), ("p180", p180), ("union", p921 | p180)):
                ns = r["notations"]
                if cat == "designe":
                    if len(ns) != 1:
                        anomalies.append({"id": i, "titre": t["titre"],
                                          "anomalie": "statut designe a %d notations (juste ssi toutes justes)" % len(ns)}
                                         ) if nom == "union" else None
                    r["strict_" + nom] = bool(ns) and all(juste_strict(n, ens) for n in ns)
                    r["large_" + nom] = bool(ns) and all(juste_large(n, ens) for n in ns)
                elif cat == "ambigu":
                    r["strict_" + nom] = any(juste_strict(n, ens) for n in ns)   # au moins une candidate de reference
                    r["large_" + nom] = any(juste_large(n, ens) for n in ns)
        recs.append(r)
    return recs, anomalies


def cas_hierarchie(recs):
    """Couples (designe, reference) ou la regle de § 7 bis change le resultat par rapport au prefixe de chaine brut."""
    sortie = []
    for r in recs:
        if r["categorie"] != "designe":
            continue
        for d in r["notations"]:
            for ref in set(r["p921"]) | set(r["p180"]):
                for x, y, sens in ((d, ref, "designe ancetre de reference"), (ref, d, "reference ancetre de designe")):
                    if brut_prefixe(x, y) != ancetre(x, y):
                        sortie.append({"id": r["id"], "designe": d, "reference": ref, "sens": sens,
                                       "prefixe_brut": brut_prefixe(x, y), "regle": ancetre(x, y)})
    return sortie


# ---------------------------------------------------------------- agregats
def agreger(recs, champ_ref):
    """recs : enregistrements deja filtres sur la population. champ_ref : p921 | p180 | union."""
    n = len(recs)
    des = [r for r in recs if r["categorie"] == "designe"]
    amb = [r for r in recs if r["categorie"] == "ambigu"]
    nr = [r for r in recs if r["categorie"] == "non_resolu"]
    js = [r for r in des if r["strict_" + champ_ref]]
    jl = [r for r in des if r["large_" + champ_ref]]
    par_var = {}
    for v in ("declare", "complet", "prefixe_de_titre", "nom_seul"):
        dv = [r for r in des if r["variante"] == v]
        par_var[v] = {"designes": len(dv),
                      "precision_stricte": prop(sum(r["strict_" + champ_ref] for r in dv), len(dv)),
                      "precision_large": prop(sum(r["large_" + champ_ref] for r in dv), len(dv))}
    return {"titres": n, "designes": len(des), "ambigu": len(amb), "non_resolu": len(nr),
            "precision_stricte": prop(len(js), len(des)), "precision_large": prop(len(jl), len(des)),
            "rappel_strict": prop(len(js), n), "rappel_large": prop(len(jl), n),
            "ambigu_avec_au_moins_une_notation_de_reference": {
                "strict": sum(r["strict_" + champ_ref] for r in amb),
                "large": sum(r["large_" + champ_ref] for r in amb), "sur": len(amb)},
            "par_variante_de_statut": par_var}


def bloc(recs):
    """Ventilations d'une population : ensemble (union), langue, reference."""
    out = {"union": agreger(recs, "union")}
    out["langue"] = {l: agreger([r for r in recs if r["langue"] == l], "union") for l in ("fr", "en")}
    out["reference"] = {
        "p921_seule": agreger([r for r in recs if r["p921"]], "p921"),
        "p180_seule": agreger([r for r in recs if r["p180"]], "p180"),
        "union": out["union"]}
    return out


def temoins_resume(recs, temoins):
    att = {t["id"]: t["attendu"] for t in temoins}
    forme = {t["id"]: t["forme"] for t in temoins}
    decl = [r for r in recs if r["categorie"] == "designe" and r["variante"] == "declare"]
    sans_hyp = [r for r in recs if r["categorie"] == "designe" and "usage_conventionnel" not in r["statut"]]
    sous_hyp = [r for r in recs if r["categorie"] == "designe" and r["statut"].startswith("designe_sous_hypothese(")
                and "usage_conventionnel" in r["statut"]]
    return {"n": len(recs),
            "declare": len(decl), "designations_sans_usage_conventionnel": len(sans_hyp),
            "S2_satisfait": not decl and not sans_hyp,
            "designes_sous_hypothese_usage_conventionnel": len(sous_hyp),
            "ambigu": sum(r["categorie"] == "ambigu" for r in recs),
            "non_resolu": sum(r["categorie"] == "non_resolu" for r in recs),
            "detail": [{"id": r["id"], "titre": r["titre"], "forme": forme[r["id"]], "attendu": att[r["id"]],
                        "statut": r["statut"], "notations": r["notations"]} for r in recs]}


# ---------------------------------------------------------------- ecriture de RESULTATS.md
def pct(p):
    if p["valeur"] is None:
        return "indefini (0/%d)" % p["n"]
    w = p["wilson95"]
    return "%.1f %% [%.1f ; %.1f] (%d/%d)" % (100 * p["valeur"], 100 * w[0], 100 * w[1], p["k"], p["n"])


def ligne_agr(nom, a):
    return "| %s | %d | %d | %s | %s | %s | %s | %d | %d |" % (
        nom, a["titres"], a["designes"], pct(a["precision_stricte"]), pct(a["precision_large"]),
        pct(a["rappel_strict"]), pct(a["rappel_large"]), a["ambigu"], a["non_resolu"])


ENTETE = ("| ensemble | titres | designes | precision stricte | precision large | rappel strict | rappel large | ambigu "
          "| non_resolu |\n|---|---|---|---|---|---|---|---|---|")


def tableau_bloc(titre, b):
    L = ["#### " + titre, "", ENTETE, ligne_agr("tous (reference : union)", b["union"])]
    for l in ("fr", "en"):
        L.append(ligne_agr("langue " + l, b["langue"][l]))
    for k, nom in (("p921_seule", "reference P921 seule (titres avec P921)"),
                   ("p180_seule", "reference P180 seule (titres avec P180)")):
        L.append(ligne_agr(nom, b["reference"][k]))
    L += ["", "Par variante de statut (precision ; reference union) :", "",
          "| variante | designes | precision stricte | precision large |", "|---|---|---|---|"]
    for v, x in b["union"]["par_variante_de_statut"].items():
        L.append("| %s | %d | %s | %s |" % (v, x["designes"], pct(x["precision_stricte"]), pct(x["precision_large"])))
    a = b["union"]["ambigu_avec_au_moins_une_notation_de_reference"]
    L += ["", "`ambigu` : %d titre(s) ; au moins une candidate egale a une notation de reference : %d (strict) ; "
          "au moins une candidate en relation hierarchique (large) : %d." % (a["sur"], a["strict"], a["large"]), ""]
    return L


def ecrire_resultats(res, exemples, chemin):
    L = ["# Resultats de la mesure X-norm du canal des sujets declares", "",
         "Protocole fige : `PROTOCOLE_MESURE.md` (empreinte dans `EMPREINTES.tsv`). Mesure rejouable : `mesurer.py`. "
         "Agregats : `resultats.json`. Sorties brutes du canal : `brut/`. Aucun seuil, aucun verdict de retention (§ 8).", "",
         "Limites declarees : n = 180 (cible 200 non atteinte) ; reference P921/P180 bruitee et de compatibilite ; "
         "source commune Wikidata entre table et reference (circularite, 16 titres) ; P180 (« depeint ») est plus large "
         "que le sujet d'un titre ; intervalles de Wilson a 95 %.", ""]
    for nom, titre in (("v2", "Table v2 (sans titres d'oeuvres) : mesure principale"),
                       ("v1", "Table v1 (comparaison, mesure ancienne gardee)")):
        T = res["tables"][nom]
        L += ["## " + titre, "",
              "Anomalies (titres que le canal n'a pas traites normalement) : %d%s" % (
                  len(T["anomalies"]), "" if not T["anomalies"] else " ; voir ci-dessous")]
        for a in T["anomalies"]:
            L.append("- %s `%s` : %s" % (a["id"], a["titre"], a["anomalie"]))
        L.append("")
        for pop, nompop in (("principale_sans_circulaires", "LIGNE PRINCIPALE : sans les titres circulaires (circulaire_table ou circulaire_L2)"),
                            ("tous_180", "Tous les 180 titres (avec les circulaires)"),
                            ("hors_circulaire_table", "Hors `circulaire_table` seulement"),
                            ("circulaires_seuls", "Titres circulaires seuls")):
            L += tableau_bloc(nompop, T["populations"][pop])
        h = T["cas_hierarchie_modifies_par_la_regle"]
        L += ["Couples (designe, reference) ou la regle de § 7 bis change le resultat par rapport au prefixe brut : %d." % len(h)]
        for c in h:
            L.append("- %s : %s" % (c["id"], json.dumps(c, ensure_ascii=False)))
        L += ["", "Desiges justes larges mais non stricts (principale, union) : %d." % len(T["larges_non_stricts"])]
        for c in T["larges_non_stricts"]:
            L.append("- %s `%s` : designe %s ; reference P921 %s, P180 %s" % (
                c["id"], c["titre"], c["notations"], c["p921"], c["p180"]))
        L.append("")
    L += ["## Temoins metaphoriques (28)", "",
          "| table | S2 satisfait | declare | designations sans `usage_conventionnel` | designes sous hypothese `usage_conventionnel` "
          "| ambigu | non_resolu |", "|---|---|---|---|---|---|---|"]
    for nom in ("v2", "v1"):
        t = res["tables"][nom]["temoins"]
        L.append("| %s | %s | %d | %d | %d | %d | %d |" % (
            nom, "oui" if t["S2_satisfait"] else "NON", t["declare"], t["designations_sans_usage_conventionnel"],
            t["designes_sous_hypothese_usage_conventionnel"], t["ambigu"], t["non_resolu"]))
    L += ["", "Le nombre de temoins designes sous l'hypothese `usage_conventionnel` n'est pas un echec : l'hypothese "
          "est declaree dans le statut (§ 5). S2 porte sur `declare` et sur les designations sans cette hypothese.", "",
          "Detail (table v2 ; le champ `attendu` des temoins est donne pour information, il n'est pas un critere) :", "",
          "| id | titre | forme | attendu | statut obtenu | notations |", "|---|---|---|---|---|---|"]
    for d in res["tables"]["v2"]["temoins"]["detail"]:
        L.append("| %s | %s | %s | %s | `%s` | %s |" % (d["id"], d["titre"], d["forme"], d["attendu"], d["statut"],
                                                         ", ".join(d["notations"]) or "-"))
    L += ["", "## Exemples (ordre des identifiants)", "",
          "Ligne principale v2 : seulement %d erreurs strictes et %d `ambigu` existent (moins que les 10 et 5 demandes) ; "
          "les exemples sont donc completes par les memes listes sur les 180 titres v2 et sur la ligne principale v1 "
          "(table de comparaison)." % (exemples["v2_principale"]["n_erreurs"], exemples["v2_principale"]["n_ambigu"]), ""]
    for cle_ex, nomex in (("v2_principale", "Table v2, ligne principale"), ("v2_tous_180", "Table v2, 180 titres"),
                          ("v1_principale", "Table v1, ligne principale")):
        E = exemples[cle_ex]
        L += ["### %s : erreurs strictes (designes hors reference union ; %d premiers sur %d)" % (nomex, len(E["erreurs"]), E["n_erreurs"]), ""]
        for e in E["erreurs"]:
            L.append("- %s `%s` [%s] : statut `%s` ; designe %s ; P921 %s ; P180 %s ; juste large : %s" % (
                e["id"], e["titre"], e["langue"], e["statut"], e["notations"], e["p921"], e["p180"],
                "oui" if e["large"] else "non"))
        L += ["", "### %s : `ambigu` (%d premiers sur %d)" % (nomex, len(E["ambigu"]), E["n_ambigu"]), ""]
        for e in E["ambigu"]:
            L.append("- %s `%s` [%s] : candidates %s ; P921 %s ; P180 %s ; au moins une candidate de reference (strict) : %s" % (
                e["id"], e["titre"], e["langue"], e["notations"], e["p921"], e["p180"], "oui" if e["strict"] else "non"))
        L.append("")
    L.append("")
    with open(chemin, "w", encoding="utf-8") as f:
        f.write("\n".join(L))


# ---------------------------------------------------------------- principal
def main():
    sans_canal = "--sans-canal" in sys.argv
    verifier_empreintes()
    entree = jsonl(ENTREE)
    temoins = jsonl(TEMOINS)
    cle = {r["id"]: r for r in jsonl(CLE)}
    circ_src = {r["id"]: r for r in jsonl(CORPUS)}
    assert all(c["circulaire_table"] <= c["circulaire_L2"] for c in circ_src.values()), "circulaire_table n'est pas inclus dans circulaire_L2"
    circ = {i: {"L2": circ_src[i]["circulaire_L2"], "table": circ_src[i]["circulaire_table"]} for i in cle}
    assert [e["id"] for e in entree] == [r["id"] for r in jsonl(CLE)]
    lot = os.path.join(BRUT, "lot_entree.jsonl")
    os.makedirs(BRUT, exist_ok=True)
    ids = [e["id"] for e in entree] + [t["id"] for t in temoins]
    assert len(set(ids)) == len(ids)
    if not sans_canal:
        with open(lot, "w", encoding="utf-8") as f:
            for e in entree:
                f.write(json.dumps({"id": e["id"], "langue": e["langue"], "titre": e["titre"]}, ensure_ascii=False) + "\n")
            for t in temoins:
                f.write(json.dumps({"id": t["id"], "langue": t["langue"], "titre": t["titre"]}, ensure_ascii=False) + "\n")
    res = {"protocole": "PROTOCOLE_MESURE.md", "n_corpus": len(entree), "n_temoins": len(temoins), "tables": {}}
    exemples = {}
    for nom in ("v2", "v1"):
        sortie = os.path.join(BRUT, "sortie_%s.jsonl" % nom) if sans_canal else lancer(nom, lot)
        recs, anom = evaluer(sortie, entree, cle, circ)
        trecs, tanom = evaluer(sortie, [{"id": t["id"], "langue": t["langue"], "titre": t["titre"]} for t in temoins], {}, {t["id"]: None for t in temoins})
        if tanom:
            anom += [dict(a, anomalie="(temoin) " + a["anomalie"]) for a in tanom]
        princ = [r for r in recs if not (r["circulaire"]["L2"] or r["circulaire"]["table"])]
        pops = {"principale_sans_circulaires": princ,
                "tous_180": recs,
                "hors_circulaire_table": [r for r in recs if not r["circulaire"]["table"]],
                "hors_circulaire_L2": [r for r in recs if not r["circulaire"]["L2"]],
                "circulaires_seuls": [r for r in recs if r["circulaire"]["L2"] or r["circulaire"]["table"]]}
        T = {"manifeste_brut": json.load(open(sortie + ".manifeste.json", encoding="utf-8")),
             "anomalies": anom,
             "populations": {k: bloc(v) for k, v in pops.items()},
             "cas_hierarchie_modifies_par_la_regle": cas_hierarchie(recs),
             "larges_non_stricts": [{"id": r["id"], "titre": r["titre"], "notations": r["notations"], "p921": r["p921"], "p180": r["p180"]}
                                    for r in princ if r["categorie"] == "designe" and r["large_union"] and not r["strict_union"]],
             "temoins": temoins_resume(trecs, temoins),
             "titres_par_statut": [{k: r[k] for k in ("id", "langue", "titre", "statut", "notations", "variante", "circulaire")}
                                   for r in recs]}
        T["identiques_principale_et_hors_L2"] = T["populations"]["principale_sans_circulaires"] == T["populations"]["hors_circulaire_L2"]
        res["tables"][nom] = T
        for cle_ex, pop in (("principale", princ), ("tous_180", recs)):
            err = [r for r in sorted(pop, key=lambda r: r["id"]) if r["categorie"] == "designe" and not r["strict_union"]]
            amb = [r for r in sorted(pop, key=lambda r: r["id"]) if r["categorie"] == "ambigu"]
            exemples[nom + "_" + cle_ex] = {"n_erreurs": len(err), "n_ambigu": len(amb),
                                            "erreurs": [dict(r, large=r["large_union"]) for r in err[:10]],
                                            "ambigu": [dict(r, strict=r["strict_union"]) for r in amb[:5]]}
    res["exemples"] = exemples
    res["empreintes_sortie"] = {n: sha(os.path.join(BRUT, "sortie_%s.jsonl" % n)) for n in ("v2", "v1")}
    with open(os.path.join(DOSSIER, "resultats.json"), "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1, sort_keys=True)
    ecrire_resultats(res, exemples, os.path.join(DOSSIER, "RESULTATS.md"))
    print("ok : resultats.json et RESULTATS.md ecrits ; anomalies v2 : %d, v1 : %d" % (
        len(res["tables"]["v2"]["anomalies"]), len(res["tables"]["v1"]["anomalies"])))


if __name__ == "__main__":
    main()
