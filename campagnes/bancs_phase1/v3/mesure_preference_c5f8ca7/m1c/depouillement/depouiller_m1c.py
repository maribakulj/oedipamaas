#!/usr/bin/env python3
"""Dépouillement de la mesure M1(c) (docs/POLITIQUE_PREFERENCE.md, § 9, M1 (c)).

Justification du langage : Python, mesure externe sur des fichiers JSON, comme les autres scripts de m1c/
(bibliothèque standard seulement).

Étapes :
  1. constitue le jeu adjugé (décision de l'arbitre si l'id est adjugé, sinon réponse commune de A et B,
     vérifiée identique et sans incertain, échec bruyant sinon) ;
  2. lève l'aveugle avec cle/cle_m1c.json et calcule les proportions par langue et par strate ;
  3. écrit RESULTATS_M1C.md et resultats_m1c.json.

Ce script ne juge aucun élément : il ne fait que compter les réponses déjà données.
Usage : python3 -I depouiller_m1c.py   (écrit dans jeu_adjuge/ et depouillement/ à côté du script)
"""
import hashlib
import json
import math
import os
import random
import statistics
import sys

M = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LANGUES = ("fr", "en")
STRATES = ("H_seul", "R_seul", "commun")
Z = statistics.NormalDist().inv_cdf(0.975)
GRAINE = 20261215
TIRAGES = 10000
VALEURS = ("oui", "incertain", "non")


def lire(chemin):
    with open(os.path.join(M, chemin), encoding="utf-8") as f:
        return json.load(f)


def echec(msg):
    sys.exit("ÉCHEC : " + msg)


# ---------------------------------------------------------------- 1. jeu adjugé
def normaliser(rec, contexte):
    """Réponse -> (e1, e2) ; e2 = None si e1 = non (format de réponse des feuilles)."""
    e1, e2 = rec.get("e1"), rec.get("e2")
    if e1 not in VALEURS:
        echec(f"{contexte} : e1 invalide {e1!r}")
    if e1 == "non":
        if e2 is not None:
            echec(f"{contexte} : e2 présent alors que e1 = non")
        return (e1, None)
    if e2 not in VALEURS:
        echec(f"{contexte} : e2 absent ou invalide ({e2!r}) alors que e1 = {e1}")
    return (e1, e2)


def charger_reponses(langue, annotateur):
    d = lire(f"annotations_initiales/{langue}/{annotateur}/reponses_{langue}_{annotateur}.json")
    out = {}
    for r in d:
        if r["id"] in out:
            echec(f"id dupliqué {r['id']} ({langue} {annotateur})")
        out[r["id"]] = r
    return out


def constituer_jeu(langue, cle):
    A = charger_reponses(langue, "A")
    B = charger_reponses(langue, "B")
    dec = {}
    for r in lire(f"adjudication/arbitre/decision_finale/decision_finale_{langue}.json"):
        if r["id"] in dec:
            echec(f"id dupliqué dans decision_finale_{langue} : {r['id']}")
        dec[r["id"]] = r
    ids_cle = {i for i, v in cle.items() if v["langue"] == langue}
    if set(A) != ids_cle or set(B) != ids_cle:
        echec(f"les ids de A/B ({langue}) ne sont pas ceux de la clé")
    if not set(dec) <= ids_cle:
        echec(f"decision_finale_{langue} contient des ids hors clé")
    # cohérence avec l'accord déjà mesuré
    accord = lire("accord/resultats_accord_m1c.json")
    a_adj = next(x for x in accord["langues"] if x["langue"] == langue)["ids_a_adjuger"]
    if set(a_adj) != set(dec):
        echec(f"les ids à adjuger de l'accord ne sont pas ceux de decision_finale_{langue}")
    jeu = []
    for i in sorted(ids_cle):
        if i in dec:
            e1, e2 = normaliser(dec[i], f"arbitre {i}")
            prov = "arbitre"
        else:
            a = normaliser(A[i], f"A {i}")
            b = normaliser(B[i], f"B {i}")
            if a != b:
                echec(f"{i} ({langue}) : A et B divergent sans adjudication : {a} / {b}")
            if "incertain" in a:
                echec(f"{i} ({langue}) : réponse commune avec incertain sans adjudication : {a}")
            e1, e2 = a
            prov = "accord"
        rec = {"id": i, "e1": e1}
        if e2 is not None:
            rec["e2"] = e2
        rec["provenance"] = prov
        jeu.append(rec)
    return jeu, A, B, dec


def ecrire_json(chemin, obj):
    with open(chemin, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write("\n")


def sha256(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        h.update(f.read())
    return h.hexdigest()


def ecrire_sommes(dossier, fichiers):
    with open(os.path.join(dossier, "SHA256SUMS.txt"), "w", encoding="utf-8") as f:
        for n in sorted(fichiers):
            f.write(f"{sha256(os.path.join(dossier, n))}  {n}\n")


# ---------------------------------------------------------------- 2. statistiques
def wilson(k, n, z=Z):
    if n == 0:
        return (float("nan"), float("nan"))
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))


def newcombe10(k1, n1, k2, n2):
    """Différence p1 - p2, IC de Newcombe (1998), méthode 10 : hybride de Wilson (deux échantillons indépendants)."""
    p1, p2 = k1 / n1, k2 / n2
    l1, u1 = wilson(k1, n1)
    l2, u2 = wilson(k2, n2)
    d = p1 - p2
    return (d, d - math.sqrt((p1 - l1) ** 2 + (u2 - p2) ** 2), d + math.sqrt((u1 - p1) ** 2 + (p2 - l2) ** 2))


def quantiles(valeurs):
    """IC percentile à 95 % : rangs 250 et 9750 (1-indexés) des 10 000 valeurs triées (indices 249 et 9749)."""
    s = sorted(valeurs)
    n = len(s)
    return (s[int(0.025 * n) - 1], s[int(0.975 * n) - 1])


def succes(rec, lecture):
    e2 = rec.get("e2")
    if lecture == "stricte":
        return 1 if (rec["e1"] != "non" and e2 == "oui") else 0
    return 1 if (rec["e1"] != "non" and e2 in ("oui", "incertain")) else 0


def pr(k, n):
    return {"k": k, "n": n, "p": (k / n if n else None), "ic95_wilson": list(wilson(k, n))}


def analyse(valeurs, cle, langue, effectifs, graine=GRAINE):
    """valeurs : id -> {e1, e2?} (éléments de la langue). Retourne un dict de résultats."""
    par = {s: sorted(i for i in valeurs if cle[i]["strate"] == s) for s in STRATES}
    res = {"strates": {}}
    for s in STRATES:
        recs = [valeurs[i] for i in par[s]]
        n = len(recs)
        e1 = {v: sum(1 for r in recs if r["e1"] == v) for v in VALEURS}
        e2 = {v: sum(1 for r in recs if r["e1"] != "non" and r.get("e2") == v) for v in VALEURS}
        e2["sans_objet_e1_non"] = e1["non"]
        res["strates"][s] = {
            "n": n,
            "E1": {v: pr(e1[v], n) for v in VALEURS},
            "E2": {v: pr(e2[v], n) for v in VALEURS} | {"sans_objet_e1_non": pr(e2["sans_objet_e1_non"], n)},
            "justesse": {l: pr(sum(succes(r, l) for r in recs), n) for l in ("stricte", "indulgente")},
        }
    # comparaison H_seul contre R_seul (échantillons indépendants)
    res["comparaison_H_seul_moins_R_seul"] = {}
    for l in ("stricte", "indulgente"):
        h, r = res["strates"]["H_seul"]["justesse"][l], res["strates"]["R_seul"]["justesse"][l]
        d, lo, hi = newcombe10(h["k"], h["n"], r["k"], r["n"])
        res["comparaison_H_seul_moins_R_seul"][l] = {"difference": d, "ic95_newcombe10": [lo, hi]}
    # estimation pondérée par la population et bootstrap stratifié apparié
    NH, NR, NC = effectifs["H_seul"], effectifs["R_seul"], effectifs["commun"]
    vect = {l: {s: [succes(valeurs[i], l) for i in par[s]] for s in STRATES} for l in ("stricte", "indulgente")}

    def estim(p):
        return (
            (NH * p["H_seul"] + NC * p["commun"]) / (NH + NC),
            (NR * p["R_seul"] + NC * p["commun"]) / (NR + NC),
        )

    rng = random.Random(graine)
    tir = {l: {"H": [], "R": [], "diff": []} for l in vect}
    for _ in range(TIRAGES):
        idx = {s: [rng.randrange(len(par[s])) for _ in par[s]] for s in STRATES}  # mêmes tirages pour les deux lectures
        for l in vect:
            p = {s: sum(vect[l][s][j] for j in idx[s]) / len(idx[s]) for s in STRATES}
            h, r = estim(p)
            tir[l]["H"].append(h)
            tir[l]["R"].append(r)
            tir[l]["diff"].append(r - h)
    res["ponderee"] = {}
    for l in vect:
        p = {s: sum(vect[l][s]) / len(vect[l][s]) for s in STRATES}
        h, r = estim(p)
        res["ponderee"][l] = {
            "H": {"estimation": h, "ic95_bootstrap": list(quantiles(tir[l]["H"]))},
            "R": {"estimation": r, "ic95_bootstrap": list(quantiles(tir[l]["R"]))},
            "R_moins_H": {"estimation": r - h, "ic95_bootstrap": list(quantiles(tir[l]["diff"]))},
        }
    res["ponderee"]["parametres"] = {
        "effectifs_population": {"H_seul": NH, "R_seul": NR, "commun": NC},
        "tirages": TIRAGES,
        "graine": graine,
        "ic": "percentiles 2,5 % et 97,5 % (rangs 250 et 9750 des valeurs triées)",
    }
    return res


def main():
    cle = lire("cle/cle_m1c.json")
    manifeste = lire("MANIFESTE.json")
    effectifs = manifeste["effectifs"]
    dj = os.path.join(M, "jeu_adjuge")
    dd = os.path.join(M, "depouillement")
    os.makedirs(dj, exist_ok=True)
    os.makedirs(dd, exist_ok=True)

    # 1. jeu adjugé
    jeux, rep_A, rep_B, decisions = {}, {}, {}, {}
    for l in LANGUES:
        jeux[l], rep_A[l], rep_B[l], decisions[l] = constituer_jeu(l, cle)
        ecrire_json(os.path.join(dj, f"jeu_adjuge_{l}.json"), jeux[l])
    ids_jeu = {r["id"] for l in LANGUES for r in jeux[l]}
    n_jeu = sum(len(jeux[l]) for l in LANGUES)
    if n_jeu != 240 or ids_jeu != set(cle):
        echec("les 240 ids du jeu adjugé ne sont pas exactement ceux de la clé")
    ecrire_sommes(dj, [f"jeu_adjuge_{l}.json" for l in LANGUES])

    # mots outils : ids dont le sens est mot(...) dans feuilles/sens_*.json
    mots_outils = {}
    for l in LANGUES:
        mots_outils[l] = sorted(
            e["id"] for e in lire(f"feuilles/sens_{l}.json")["elements"]
            if e["sens_propose"]["identifiant"].startswith("mot(")
        )

    # accord
    accord = lire("accord/resultats_accord_m1c.json")
    acc = {}
    for l in LANGUES:
        a = next(x for x in accord["langues"] if x["langue"] == l)
        origines = {}
        for r in decisions[l].values():
            origines[r["origine"]] = origines.get(r["origine"], 0) + 1
        acc[l] = {
            "kappa": {k: a[k]["kappa"] for k in (
                "E1_trois_categories", "E1_binarise_oui_contre_non_ou_incertain",
                "E1_binarise_oui_ou_incertain_contre_non", "E2")},
            "accord_brut": {k: a[k]["accord_brut"] for k in (
                "E1_trois_categories", "E1_binarise_oui_contre_non_ou_incertain",
                "E1_binarise_oui_ou_incertain_contre_non", "E2")},
            "elements_adjuges": len(decisions[l]),
            "origines": dict(sorted(origines.items())),
            "elements_revises": origines.get("revisee_apres_avis", 0),
            "provenance_jeu": {p: sum(1 for r in jeux[l] if r["provenance"] == p) for p in ("accord", "arbitre")},
        }

    # 2. mesures
    sorties = {"graine": GRAINE, "tirages": TIRAGES, "langues": {}}
    for l in LANGUES:
        ids_l = {i for i, v in cle.items() if v["langue"] == l}
        adj = {r["id"]: r for r in jeux[l]}
        # les effectifs de la clé doivent être 40 par strate
        for s in STRATES:
            n = sum(1 for i in ids_l if cle[i]["strate"] == s)
            if n != 40:
                echec(f"{l} {s} : n = {n} (attendu 40)")
        mo = set(mots_outils[l])
        sans_mo = {i: r for i, r in adj.items() if i not in mo}
        # A seul et B seul : réponses brutes (e1, e2 absent si e1 = non)
        va = {i: {"e1": r["e1"], "e2": r.get("e2")} for i, r in rep_A[l].items()}
        vb = {i: {"e1": r["e1"], "e2": r.get("e2")} for i, r in rep_B[l].items()}
        for nom, v in (("A", va), ("B", vb)):
            for i, r in v.items():
                normaliser(r, f"{nom} {i}")
        sorties["langues"][l] = {
            "adjuge": analyse(adj, cle, l, effectifs[l]),
            "sensibilite": {
                "avant_adjudication_A_seul": analyse(va, cle, l, effectifs[l]),
                "avant_adjudication_B_seul": analyse(vb, cle, l, effectifs[l]),
                "adjuge_sans_mots_outils": analyse(sans_mo, cle, l, effectifs[l]),
            },
            "mots_outils_exclus": [
                {"id": i, "strate": cle[i]["strate"], "e1": adj[i]["e1"], "e2": adj[i].get("e2")} for i in sorted(mo)
            ],
            "accord": acc[l],
        }
    ecrire_json(os.path.join(dd, "resultats_m1c.json"), sorties)
    with open(os.path.join(dd, "RESULTATS_M1C.md"), "w", encoding="utf-8") as f:
        f.write(rediger(sorties, effectifs))
    ecrire_sommes(dd, ["depouiller_m1c.py", "RESULTATS_M1C.md", "resultats_m1c.json"])
    print("ok")


# ---------------------------------------------------------------- 3. rédaction
def pc(x):
    return f"{100 * x:.1f} %"


def ci(lo_hi):
    return f"[{100 * lo_hi[0]:.1f} ; {100 * lo_hi[1]:.1f}]"


def pp(x):
    return f"{100 * x:+.1f} pt"


def cip(lo_hi):
    return f"[{100 * lo_hi[0]:+.1f} ; {100 * lo_hi[1]:+.1f}]"


def cellule(d):
    return f"{d['k']}/{d['n']} = {pc(d['p'])} {ci(d['ic95_wilson'])}" if d["n"] else "n = 0"


def bloc_mesures(res, titre):
    L = [f"#### {titre}", ""]
    L.append("Effectifs par réponse (n = éléments de la strate ; entre crochets, IC de Wilson à 95 %).")
    L.append("")
    L.append("| Strate | n | E1 oui | E1 incertain | E1 non | E2 oui | E2 incertain | E2 non | E2 sans objet (E1 non) |")
    L.append("|---|---|---|---|---|---|---|---|---|")
    for s in STRATES:
        st = res["strates"][s]
        c = lambda d: f"{d['k']} ({pc(d['p'])})" if d["n"] else "-"
        L.append(
            f"| {s} | {st['n']} | " + " | ".join(c(st["E1"][v]) for v in VALEURS) + " | "
            + " | ".join(c(st["E2"][v]) for v in VALEURS) + f" | {c(st['E2']['sans_objet_e1_non'])} |"
        )
    L.append("")
    L.append("Justesse du sens (E2 = oui sur tous les éléments de la strate ; E1 non compté comme échec).")
    L.append("")
    L.append("| Strate | Stricte (incertain = échec) | Indulgente (incertain = succès) |")
    L.append("|---|---|---|")
    for s in STRATES:
        j = res["strates"][s]["justesse"]
        L.append(f"| {s} | {cellule(j['stricte'])} | {cellule(j['indulgente'])} |")
    L.append("")
    L.append("Différence H_seul − R_seul (échantillons indépendants ; IC de Newcombe, méthode 10).")
    L.append("")
    L.append("| Lecture | Différence | IC 95 % |")
    L.append("|---|---|---|")
    for l, nom in (("stricte", "stricte"), ("indulgente", "indulgente")):
        c = res["comparaison_H_seul_moins_R_seul"][l]
        L.append(f"| {nom} | {pp(c['difference'])} | {cip(c['ic95_newcombe10'])} |")
    L.append("")
    p = res["ponderee"]
    L.append("Justesse des témoins pondérée par la population (bootstrap stratifié, strate commune partagée).")
    L.append("")
    L.append("| Lecture | Politique H | Politique R | R − H |")
    L.append("|---|---|---|---|")
    for l in ("stricte", "indulgente"):
        q = p[l]
        L.append(
            f"| {l} | {pc(q['H']['estimation'])} {ci(q['H']['ic95_bootstrap'])} | "
            f"{pc(q['R']['estimation'])} {ci(q['R']['ic95_bootstrap'])} | "
            f"{pp(q['R_moins_H']['estimation'])} {cip(q['R_moins_H']['ic95_bootstrap'])} |"
        )
    L.append("")
    return L


def rediger(S, effectifs):
    L = ["# M1 (c) : dépouillement (justesse du sens des témoins)", ""]
    L += [
        "Fichier produit par `depouillement/depouiller_m1c.py` (sortie chiffrée : `resultats_m1c.json`). Le script compte les "
        "réponses déjà données ; il ne juge aucun élément.",
        "",
        "## Ce qui est mesuré, et ce qui ne l'est pas",
        "",
        "- **Accord entre annotateurs** : l'accord de A et de B avant adjudication (κ de Cohen), repris de "
        "`accord/resultats_accord_m1c.json`. Il ne dit rien de la justesse.",
        "- **Justesse des annotations** : l'adjudication. Pour les éléments où A et B divergent ou ont exprimé un doute, la valeur "
        "finale est la décision de l'arbitre ; ailleurs, la réponse commune de A et de B (vérifiée identique et sans incertain).",
        "- **Justesse du sens (la mesure)** : la proportion des éléments de la strate dont le sens témoin, dans le jeu adjugé, "
        "est celui dans lequel le mot est employé dans le texte (E2 = oui). Un élément dont E1 vaut non (le sens proposé n'est pas "
        "un sens du mot) compte comme échec. Deux lectures : *stricte* (E2 incertain = échec) et *indulgente* (E2 incertain = succès). "
        "Un élément dont E1 est incertain et E2 est oui compte comme succès dans les deux lectures (définition littérale : E2 = oui).",
        "- **Ce n'est pas la précision des codes** (M4 (ii), docs/POLITIQUE_PREFERENCE.md, § 9) : la justesse du sens d'un "
        "témoin porte sur le sens employé dans une preuve, pas sur la pertinence du code iconographique qui en résulte.",
        "",
        "Définitions des strates (MANIFESTE.json) : H_seul = témoin dans la passe historique et dans aucune preuve de la passe "
        "`rang_traduction_cumule` ; R_seul = l'inverse ; commun = témoin dans les deux passes. Chaque strate compte 40 éléments "
        "par langue, tirés au sort ; les effectifs de population sont : "
        + "; ".join(
            f"{l} : " + ", ".join(f"{s} {effectifs[l][s]}" for s in STRATES) for l in LANGUES
        )
        + ".",
        "",
        "Méthodes : IC de Wilson à 95 % pour chaque proportion ; différence H_seul − R_seul avec l'IC de Newcombe (méthode 10, "
        "hybride de Wilson), les deux échantillons étant indépendants ; estimation par politique = "
        "(N_H_seul·p_H_seul + N_commun·p_commun) / (N_H_seul + N_commun) pour H, de même avec R_seul pour R ; IC par bootstrap "
        f"stratifié ({TIRAGES} tirages avec remise dans chaque strate, graine {GRAINE}, IC par percentiles), la différence R − H étant "
        "calculée sur les mêmes tirages (strate commune partagée). Les mêmes tirages d'indices servent aux deux lectures.",
        "",
    ]
    for l in LANGUES:
        D = S["langues"][l]
        L += [f"## Langue : {l}", ""]
        L += bloc_mesures(D["adjuge"], f"Jeu adjugé ({l}) : mesure principale")
        L += ["### Sensibilité", ""]
        L += bloc_mesures(D["sensibilite"]["avant_adjudication_A_seul"], f"Avant adjudication, annotateur A seul ({l})")
        L += bloc_mesures(D["sensibilite"]["avant_adjudication_B_seul"], f"Avant adjudication, annotateur B seul ({l})")
        mo = D["mots_outils_exclus"]
        L.append(
            f"#### Jeu adjugé sans les sens de mots outils ({l}) : "
            + (f"{len(mo)} élément(s) exclu(s) (" + ", ".join(f"{m['id']} en {m['strate']} : E1 {m['e1']}, E2 {m.get('e2', 'sans objet')}" for m in mo) + ")" if mo else "aucun élément exclu (aucun sens `mot(...)` dans la feuille)")
        )
        L.append("")
        if mo:
            L += bloc_mesures(D["sensibilite"]["adjuge_sans_mots_outils"], f"Sans mots outils ({l})")[1:]
        else:
            L += ["Identique au jeu adjugé.", ""]
        a = D["accord"]
        L += [
            f"### Accord et adjudication ({l})",
            "",
            "| Mesure | κ de Cohen | Accord brut |",
            "|---|---|---|",
        ]
        for k in a["kappa"]:
            L.append(f"| {k} | {a['kappa'][k]:.3f} | {pc(a['accord_brut'][k])} |")
        L += [
            "",
            f"Éléments adjugés : {a['elements_adjuges']} sur 120 ; origines (champ `origine` de decision_finale) : "
            + ", ".join(f"{k} {v}" for k, v in a["origines"].items())
            + f". Éléments révisés après avis : {a['elements_revises']}. Provenance dans le jeu adjugé : "
            + ", ".join(f"{k} {v}" for k, v in a["provenance_jeu"].items()) + ".",
            "",
        ]
    # comparaison synthétique
    L += ["## Synthèse chiffrée (jeu adjugé)", "",
          "| Langue | Lecture | H_seul | R_seul | H_seul − R_seul [Newcombe] | H pondéré | R pondéré | R − H [bootstrap] |",
          "|---|---|---|---|---|---|---|---|"]
    for l in LANGUES:
        r = S["langues"][l]["adjuge"]
        for lec in ("stricte", "indulgente"):
            c = r["comparaison_H_seul_moins_R_seul"][lec]
            q = r["ponderee"][lec]
            L.append(
                f"| {l} | {lec} | {pc(r['strates']['H_seul']['justesse'][lec]['p'])} | {pc(r['strates']['R_seul']['justesse'][lec]['p'])} | "
                f"{pp(c['difference'])} {cip(c['ic95_newcombe10'])} | {pc(q['H']['estimation'])} | {pc(q['R']['estimation'])} | "
                f"{pp(q['R_moins_H']['estimation'])} {cip(q['R_moins_H']['ic95_bootstrap'])} |"
            )
    L += [
        "",
        "## Limites",
        "",
        "- n = 40 par strate et par langue : les IC sont larges ; une différence dont l'IC contient 0 n'est ni confirmée ni infirmée.",
        "- Un seul arbitre adjuge les éléments en désaccord ou en doute ; son jugement n'a pas de second lecteur.",
        "- Les annotateurs (A, B) et l'arbitre sont des modèles, pas des annotateurs humains ; leur indépendance mutuelle n'est "
        "pas établie au-delà de la séparation des feuilles.",
        "- La mesure porte sur des sens témoins tirés dans des appuis lexicaux des preuves de codes conditionnels, sur les textes "
        "mesurés complets dans les deux passes ; elle ne s'étend pas aux textes exclus.",
        "- La justesse du sens d'un témoin n'est pas la précision des codes (M4 (ii)) ; aucune conclusion n'est tirée ici sur la "
        "précision du codage, ni sur la cause des écarts éventuels entre politiques.",
        f"- Éléments adjugés par l'arbitre : fr {S['langues']['fr']['accord']['elements_adjuges']} sur 120, "
        f"en {S['langues']['en']['accord']['elements_adjuges']} sur 120 ; le reste du jeu adjugé est la réponse commune de A et de B.",
        "",
    ]
    return "\n".join(L) + "\n"


if __name__ == "__main__":
    main()
