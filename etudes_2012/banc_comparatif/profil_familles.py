#!/usr/bin/env python3
# Profil descriptif par famille Iconclass des codes conclus en E7 (campagne c5, 19/12).
# Lecture seule. Lancer : python3 -I profil_familles.py
# Sorties : profil_familles.json et profil_familles.md dans le dossier de ce script.
import collections
import glob
import json
import math
import os
import re
import sys

BASE = "/home/user/brouillons/c5x/c5_ablations"
LABELS = "/home/user/donnees/iconclass-data/txt"
OUT = os.path.dirname(os.path.abspath(__file__))
Z = 1.959963984540054  # quantile normal 97,5 %
MARQUEURS = {
    "cle_plus": lambda n: "+" in n,
    "texte_parentheses": lambda n: "(" in n,
    "lettre_doublee": lambda n: re.search(r"([A-Za-z])\1", n) is not None,
}
ECHEC = []


def lire_jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def wilson(k, n):
    if n == 0:
        return None
    p = k / n
    d = 1 + Z * Z / n
    c = (p + Z * Z / (2 * n)) / d
    h = Z * math.sqrt(p * (1 - p) / n + Z * Z / (4 * n * n)) / d
    return [round(c - h, 4), round(c + h, 4)]


def familles(notation):
    n = notation
    n1 = n[:1]
    n2 = n[:2]
    n3 = n[:3] if len(n) >= 3 and n[2].isalpha() else n2
    return n1, n2, n3


def libelles(langue):
    d = {}
    for chemin in sorted(glob.glob(os.path.join(LABELS, langue, "*.txt"))):
        with open(chemin, encoding="utf-8", errors="replace") as f:
            for l in f:
                if "|" in l:
                    code, lab = l.rstrip("\n").split("|", 1)
                    d.setdefault(code.strip(), lab.strip())
    return d


def main():
    pop = lire_jsonl(os.path.join(BASE, "echantillon/population.jsonl"))
    e7 = lire_jsonl(os.path.join(BASE, "etats/E7/couples.jsonl"))
    cle = json.load(open(os.path.join(BASE, "echantillon/cle.json"), encoding="utf-8"))
    ref = json.load(open(os.path.join(BASE, "reference.json"), encoding="utf-8"))

    # Contrôle de structure : signature sur 8 caractères.
    longueurs = collections.Counter(len(p["signature"]) for p in pop)
    if set(longueurs) != {8}:
        sys.exit(f"ARRET escalade : longueurs de signature {dict(longueurs)}")

    # Population E7 : dernier caractère de la signature = 1.
    pop_e7 = [p for p in pop if p["signature"][-1] == "1"]
    cles_pop = collections.Counter((p["langue"], p["fiche"], p["notation"], p["type_de_texte"]) for p in pop_e7)
    doublons = [k for k, v in cles_pop.items() if v > 1]
    cles_e7 = collections.Counter((c["langue"], c["fiche"], c["notation"], c["type_de_texte"]) for c in e7)
    doublons_e7 = [k for k, v in cles_e7.items() if v > 1]
    ens_pop = set(cles_pop)
    ens_e7 = set(cles_e7)
    controles = {
        "population_total": len(pop),
        "population_signature_dernier_1": len(pop_e7),
        "etats_E7_couples": len(e7),
        "concordance_comptes": len(pop_e7) == len(e7),
        "doublons_population_E7": len(doublons),
        "doublons_E7": len(doublons_e7),
        "ensembles_identiques": ens_pop == ens_e7,
        "dans_population_pas_E7": len(ens_pop - ens_e7),
        "dans_E7_pas_population": len(ens_e7 - ens_pop),
    }
    if doublons or doublons_e7:
        sys.exit("ARRET escalade : doublons de clés (langue, fiche, notation, type_de_texte)")

    # Index population E7 pour les champs a_c et a_pref_rang.
    idx = {(p["langue"], p["fiche"], p["notation"], p["type_de_texte"]): p for p in pop_e7}

    # Agrégats par langue et par famille.
    agg = {}
    for langue in ("fr", "en"):
        agg[langue] = {"N1": {}, "N2": {}, "N3": {}}
        marq = collections.Counter()
        for c in e7:
            if c["langue"] != langue:
                continue
            p = idx[(c["langue"], c["fiche"], c["notation"], c["type_de_texte"])]
            n = c["notation"]
            fam = familles(n)
            mk = [m for m, f in MARQUEURS.items() if f(n)]
            for m in mk:
                marq[m] += 1
            for niveau, code in zip(("N1", "N2", "N3"), fam):
                a = agg[langue][niveau].setdefault(code, {
                    "couples": 0, "textes": set(), "a_c": 0, "a_pref_rang": 0,
                    "a_pref_rang_null": 0, "avec_marqueur": 0,
                })
                a["couples"] += 1
                a["textes"].add(c["fiche"])
                a["a_c"] += 1 if p["a_c"] is True else 0
                a["a_pref_rang"] += 1 if p["a_pref_rang"] is True else 0
                a["a_pref_rang_null"] += 1 if p["a_pref_rang"] is None else 0
                a["avec_marqueur"] += 1 if mk else 0
        agg[langue]["marqueurs"] = dict(marq)

    # Éléments jugés (cle.json, présents en E7).
    jug = {"fr": {}, "en": {}}
    jug_tot = collections.Counter()
    hors_e7 = collections.Counter()
    incoh_ac = 0
    for id_, el in cle.items():
        langue = el["langue"]
        cle_k = (langue, el["fiche"], el["notation"], el["type_de_texte"])
        if cle_k not in ens_e7:
            hors_e7[langue] += 1
            continue
        p = idx[cle_k]
        if el["a_c"] != p["a_c"]:
            incoh_ac += 1
        r = ref.get(id_)
        if r is None:
            ECHEC.append(f"id {id_} absent de reference.json")
            continue
        rep = r["reponse"]
        n1, n2, n3 = familles(el["notation"])
        spec = r.get("specificite")
        for niveau, code in (("N1", n1), ("N3", n3)):
            d = jug[langue].setdefault((niveau, code), {
                "jugés": 0, "juste": 0, "fausse": 0, "indecidable": 0, "trop_generale": 0,
                "poids_juste": 0.0, "poids_fausse": 0.0,
                "c_juste": 0, "c_fausse": 0, "c_poids_juste": 0.0, "c_poids_fausse": 0.0,
                "c_jugés": 0,
            })
            d["jugés"] += 1
            d[rep] = d.get(rep, 0) + 1
            if spec == "trop_generale":
                d["trop_generale"] += 1
            if rep == "juste":
                d["poids_juste"] += float(el["poids"])
            if rep == "fausse":
                d["poids_fausse"] += float(el["poids"])
            if el["a_c"] is True:
                d["c_jugés"] += 1
                if rep == "juste":
                    d["c_juste"] += 1
                    d["c_poids_juste"] += float(el["poids"])
                if rep == "fausse":
                    d["c_fausse"] += 1
                    d["c_poids_fausse"] += float(el["poids"])
        jug_tot[langue] += 1

    def precision(j, f, pj, pf):
        ret = {"juste_plus_fausse": j + f}
        if j + f == 0:
            ret.update({"precision_HT": "indefini", "wilson_brut": None})
        else:
            ret.update({
                "precision_HT": round(pj / (pj + pf), 4),
                "wilson_brut": wilson(j, j + f),
            })
        return ret

    def bloc_jug(d):
        if d["jugés"] < 5:
            return {"jugés": d["jugés"], "statut": "insuffisant", "juste": d["juste"],
                    "fausse": d["fausse"], "indecidable": d["indecidable"],
                    "trop_generale": d["trop_generale"],
                    "c_jugés": d["c_jugés"]}
        pr = precision(d["juste"], d["fausse"], d["poids_juste"], d["poids_fausse"])
        pc = precision(d["c_juste"], d["c_fausse"], d["c_poids_juste"], d["c_poids_fausse"]) \
            if d["c_jugés"] >= 5 else {"statut": "insuffisant"}
        return {"jugés": d["jugés"], "juste": d["juste"], "fausse": d["fausse"],
                "indecidable": d["indecidable"], "trop_generale": d["trop_generale"],
                "precision_globale": pr, "c_jugés": d["c_jugés"], "precision_vue_c": pc}

    lab = {"fr": libelles("fr"), "en": libelles("en")}
    sortie = {"controles": controles, "controles_jugés": {}, "langues": {}}
    sortie["controles_jugés"] = {
        "elements_cle": len(cle),
        "references": len(ref),
        "jugés_en_E7_fr": jug_tot["fr"],
        "jugés_en_E7_en": jug_tot["en"],
        "jugés_en_E7_total": jug_tot["fr"] + jug_tot["en"],
        "hors_E7_fr": hors_e7["fr"],
        "hors_E7_en": hors_e7["en"],
        "hors_E7_total": hors_e7["fr"] + hors_e7["en"],
        "incoherences_a_c_cle_vs_population": incoh_ac,
        "erreurs": ECHEC,
    }
    for langue in ("fr", "en"):
        L = agg[langue]
        total = sum(v["couples"] for v in L["N1"].values())
        fam_out = {}
        for niveau in ("N1", "N2", "N3"):
            rows = {}
            for code, a in L[niveau].items():
                rows[code] = {
                    "couples": a["couples"],
                    "textes_distincts": len(a["textes"]),
                    "part_vue_c": round(a["a_c"] / a["couples"], 4),
                    "part_a_pref_rang_vrai": round(a["a_pref_rang"] / a["couples"], 4),
                    "a_pref_rang_null": a["a_pref_rang_null"],
                    "avec_marqueur": a["avec_marqueur"],
                    "libelle": lab[langue].get(code, "(absent des libellés)"),
                }
            fam_out[niveau] = rows
        # Totaux de contrôle.
        ctr = {niveau: sum(r["couples"] for r in fam_out[niveau].values()) for niveau in fam_out}
        ctr_ok = all(v == total for v in ctr.values())
        jugs = {}
        for (niveau, code), d in jug[langue].items():
            jugs.setdefault(niveau, {})[code] = bloc_jug(d)
        sortie["langues"][langue] = {
            "couples_E7": total,
            "sommes_par_niveau": ctr,
            "controle_total_familles": ctr_ok,
            "marqueurs_couples": L["marqueurs"],
            "familles": fam_out,
            "precision_par_famille": jugs,
        }
    with open(os.path.join(OUT, "profil_familles.json"), "w", encoding="utf-8") as f:
        json.dump(sortie, f, ensure_ascii=False, indent=2, sort_keys=True)
    ecrire_md(sortie, lab)
    print("OK", json.dumps(controles, ensure_ascii=False))


def ligne_prec(b):
    if b.get("statut") == "insuffisant" and "precision_globale" not in b:
        return "insuffisant", "insuffisant"
    pg = b["precision_globale"]
    pv = b["precision_vue_c"]
    def fmt(p):
        if isinstance(p, str) or p.get("statut") == "insuffisant":
            return "insuffisant" if isinstance(p, dict) else p
        if p["precision_HT"] == "indefini":
            return "indefini"
        w = p["wilson_brut"]
        return f'{p["precision_HT"]} (Wilson brut {w[0]}–{w[1]}, n={p["juste_plus_fausse"]})'
    return fmt(pg), fmt(pv)


def ecrire_md(s, lab):
    c = s["controles"]
    cj = s["controles_jugés"]
    L = []
    L.append("# Profil des familles Iconclass : codes conclus en E7 (c5, 19/12)\n")
    L.append("Script : `profil_familles.py` (lancé avec `python3 -I`). Sortie détaillée : `profil_familles.json`.\n")
    L.append("Lecture seule des fichiers de `/home/user/brouillons/c5x/c5_ablations/`. Aucune référence scellée ni jeu de qualification ouvert.\n")
    L.append("## Définitions\n")
    L.append("- N1 : premier chiffre ; N2 : deux premiers caractères ; N3 : trois premiers caractères si le troisième est une lettre, sinon N2.")
    L.append("- Marqueurs (colonne « avec marqueur ») : « + » (clé), « ( » (texte entre parenthèses), lettre doublée (ex. 11HH, 25FF).")
    L.append("- Population E7 : couples dont le dernier caractère de `signature` vaut 1.")
    L.append("- Précision : somme des poids des justes / somme des poids des justes+fausses (Horvitz-Thompson, poids de `cle.json`). Intervalle de Wilson à 95 % sur les comptes bruts non pondérés, à lire comme tel.")
    L.append("- « insuffisant » quand il y a moins de 5 jugés dans la famille (ou dans la vue (c)) ; pas d'extrapolation.\n")
    L.append("## Contrôles de cohérence\n")
    L.append(f"- Population : {c['population_total']} lignes ; signature sur 8 caractères.")
    L.append(f"- Couples signature finale 1 : {c['population_signature_dernier_1']} ; couples E7 (`couples.jsonl`) : {c['etats_E7_couples']} ; concordance : {c['concordance_comptes']}.")
    L.append(f"- Ensembles (langue, fiche, notation) identiques : {c['ensembles_identiques']} ; écarts population→E7 : {c['dans_population_pas_E7']} ; E7→population : {c['dans_E7_pas_population']} ; doublons : {c['doublons_population_E7']} / {c['doublons_E7']}.")
    L.append(f"- Éléments de `cle.json` : {cj['elements_cle']} ; références : {cj['references']}.")
    L.append(f"- Jugés en E7 : {cj['jugés_en_E7_total']} (fr {cj['jugés_en_E7_fr']}, en {cj['jugés_en_E7_en']}) ; hors E7 : {cj['hors_E7_total']} (fr {cj['hors_E7_fr']}, en {cj['hors_E7_en']}) ; total 333 = {cj['jugés_en_E7_total']} + {cj['hors_E7_total']} : {cj['jugés_en_E7_total'] + cj['hors_E7_total'] == cj['elements_cle']}.")
    L.append(f"- Incohérences a_c entre `cle.json` et population : {cj['incoherences_a_c_cle_vs_population']}.")
    for langue in ("fr", "en"):
        g = s["langues"][langue]
        L.append(f"\n- {langue} : {g['couples_E7']} couples E7 ; sommes par niveau {g['sommes_par_niveau']} ; contrôle total familles : {g['controle_total_familles']}.")
        L.append(f"- Marqueurs {langue} (couples) : {g['marqueurs_couples']}.")
    L.append("\n## Jugés et précision par famille N1 (E7)\n")
    for langue in ("fr", "en"):
        L.append(f"### {langue}\n")
        L.append("| Famille | Libellé | Jugés | Justes | Fausses | Indécidables | Trop générale | Précision (toutes) | Précision (vue c) |")
        L.append("|---|---|---|---|---|---|---|---|---|")
        for code in sorted(s["langues"][langue]["precision_par_famille"].get("N1", {})):
            b = s["langues"][langue]["precision_par_famille"]["N1"][code]
            pg, pv = ligne_prec(b)
            L.append(f"| {code} | {lab[langue].get(code, '')} | {b['jugés']} | {b.get('juste')} | {b.get('fausse')} | {b.get('indecidable')} | {b.get('trop_generale')} | {pg} | {pv} |")
        L.append("")
    L.append("## Familles N1 : couples E7\n")
    for langue in ("fr", "en"):
        L.append(f"### {langue}\n")
        L.append("| Famille | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur |")
        L.append("|---|---|---|---|---|---|")
        for code, r in sorted(s["langues"][langue]["familles"]["N1"].items()):
            L.append(f"| {code} | {r['couples']} | {r['textes_distincts']} | {r['part_vue_c']} | {r['part_a_pref_rang_vrai']} | {r['avec_marqueur']} |")
        L.append("")
    L.append("## Familles N3 : couples, textes, précision (tous les codes jugés)\n")
    for langue in ("fr", "en"):
        L.append(f"### {langue}\n")
        L.append("| Famille | Libellé | Couples | Textes | Part vue (c) | Part a_pref_rang vrai | Avec marqueur | Jugés | Justes | Fausses | Précision (toutes) | Précision (vue c) |")
        L.append("|---|---|---|---|---|---|---|---|---|---|---|---|")
        fam = s["langues"][langue]["familles"]["N3"]
        jug3 = s["langues"][langue]["precision_par_famille"].get("N3", {})
        for code, r in sorted(fam.items(), key=lambda kv: (-kv[1]["couples"], kv[0])):
            b = jug3.get(code)
            if b:
                pg, pv = ligne_prec(b)
                jj = (b["jugés"], b.get("juste"), b.get("fausse"))
            else:
                pg, pv, jj = "non jugé", "non jugé", (0, 0, 0)
            L.append(f"| {code} | {r['libelle']} | {r['couples']} | {r['textes_distincts']} | {r['part_vue_c']} | {r['part_a_pref_rang_vrai']} | {r['avec_marqueur']} | {jj[0]} | {jj[1]} | {jj[2]} | {pg} | {pv} |")
        L.append("")
    L.append("## Quarante familles N3 les plus volumineuses\n")
    for langue in ("fr", "en"):
        L.append(f"### {langue}\n")
        L.append("| Rang | Famille N3 | Couples | Libellé français | Libellé anglais |")
        L.append("|---|---|---|---|---|")
        fam = s["langues"][langue]["familles"]["N3"]
        top = sorted(fam.items(), key=lambda kv: (-kv[1]["couples"], kv[0]))[:40]
        for i, (code, r) in enumerate(top, 1):
            L.append(f"| {i} | {code} | {r['couples']} | {lab['fr'].get(code, '(absent)')} | {lab['en'].get(code, '(absent)')} |")
        L.append("")
    L.append("## Marqueurs par notation (N3 non concerné, détail en JSON)\n")
    L.append("Voir `marqueurs_couples` dans le JSON.\n")
    with open(os.path.join(OUT, "profil_familles.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")


if __name__ == "__main__":
    main()
