"""Sélectivité du codage (outils/vertical/coder.pl, textes.json du développement : 200 fiches, 100 en et 100 fr, trois textes par fiche :
positif, négatif, indéterminé) : le nombre de codes conclus par texte et ce que la référence en dit.

    python3 -I selectivite.py DOSSIER NOM1=codage_X.json NOM2=codage_Y.json …

« Code conclu » : un code de statut `etabli` ou `conditionnel` (codage.pl, en-tête : les autres statuts, etablissable, candidat,
non_certifie, sans_suffisante, ne sont pas des conclusions). La référence du banc (textes.json) ne dit qu'une chose : la notation visée
de la fiche est correcte pour le texte positif, non correcte pour le négatif, indéterminée pour l'indéterminé. Elle ne juge aucun
autre code : « part des codes que la référence dit corrects » = (codes conclus qui sont la notation visée d'un texte positif) /
(codes conclus) ; le reste est « non jugé ». Écrit DOSSIER/selectivite.json et selectivite.md."""
import collections, json, pathlib, statistics, sys

D = pathlib.Path(sys.argv[1])
CONCLUS = ("etabli", "conditionnel")
GENRES = ("positif", "negatif", "indetermine")


def centile(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(round(p * (len(v) - 1))))] if v else None


res, md = {}, ["# Sélectivité du codage", ""]
for arg in sys.argv[2:]:
    nom, fichier = arg.split("=")
    fiches = json.loads((D / "selectivite" / fichier).read_text(encoding="utf-8"))
    r = {"fiches": len(fiches), "par_langue": {}}
    for l in ("fr", "en"):
        r["par_langue"][l] = {}
        for g in GENRES:
            xs = [(f["k"], f["notation"], f[g]) for f in fiches if f["langue"] == l]
            ok = [(k, n, x) for k, n, x in xs if "comptes" in x]
            conclus = [sum(x["comptes"].get(s, 0) for s in CONCLUS) for _, _, x in ok]
            visee_conclue = sum(1 for _, _, x in ok if x["statut"] in CONCLUS)
            tous = collections.Counter()
            for _, _, x in ok:
                tous.update(x["comptes"])
            r["par_langue"][l][g] = {
                "textes": len(xs), "mesures_completes": len(ok), "interrompus_ou_erreurs": dict(collections.Counter(x["statut"] for _, _, x in xs if "comptes" not in x)),
                "codes_conclus_total": sum(conclus), "par_texte": {"moyenne": round(statistics.mean(conclus), 2) if conclus else None,
                                                                   "mediane": statistics.median(conclus) if conclus else None,
                                                                   "p90": centile(conclus, 0.9), "max": max(conclus) if conclus else None,
                                                                   "textes_sans_aucun_code_conclu": sum(1 for c in conclus if c == 0)},
                "notation_visee_conclue": visee_conclue, "statut_de_la_notation_visee": dict(collections.Counter(x["statut"] for _, _, x in xs).most_common()),
                "tous_les_statuts_de_codes_(somme)": dict(tous.most_common()),
                "plus_gros": sorted(((sum(x["comptes"].get(s, 0) for s in CONCLUS), f"fiche {k} {n}") for k, n, x in ok), reverse=True)[:5],
                "temps_mur_par_texte_s": {"mediane": round(statistics.median([x["temps"] for _, _, x in xs if "temps" in x]), 2),
                                           "max": round(max(x["temps"] for _, _, x in xs if "temps" in x), 1)}}
        # la part jugée correcte par la référence : les notations visées concluses des textes positifs / tous les codes conclus
        tot = sum(r["par_langue"][l][g]["codes_conclus_total"] for g in GENRES)
        pos = r["par_langue"][l]["positif"]["notation_visee_conclue"]
        r["par_langue"][l]["part_jugee_correcte"] = {"codes_conclus_tous_textes": tot, "notations_visees_concluses_des_textes_positifs": pos,
                                                     "part": round(pos / tot, 4) if tot else None,
                                                     "notations_visees_concluses_des_textes_negatifs_ou_indetermines":
                                                         r["par_langue"][l]["negatif"]["notation_visee_conclue"] + r["par_langue"][l]["indetermine"]["notation_visee_conclue"]}
    res[nom] = r
(D / "selectivite.json").write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding="utf-8")
for nom, r in res.items():
    md += [f"## {nom} ({r['fiches']} fiches)", ""]
    for l in ("fr", "en"):
        md += [f"### {l}", "", "| texte | textes | codes conclus (somme) | moyenne | médiane | p90 | max | sans code | visée conclue | statut de la visée |", "|---|---|---|---|---|---|---|---|---|---|"]
        for g in GENRES:
            x = r["par_langue"][l][g]; p = x["par_texte"]
            md.append(f"| {g} | {x['mesures_completes']}/{x['textes']} | {x['codes_conclus_total']} | {p['moyenne']} | {p['mediane']} | {p['p90']} | {p['max']} | "
                      f"{p['textes_sans_aucun_code_conclu']} | {x['notation_visee_conclue']} | {x['statut_de_la_notation_visee']} |")
        pj = r["par_langue"][l]["part_jugee_correcte"]
        md += ["", f"Part jugée correcte : {pj['notations_visees_concluses_des_textes_positifs']} / {pj['codes_conclus_tous_textes']} = {pj['part']} ; "
                   f"notations visées concluses sur des textes négatifs ou indéterminés (que la référence ne dit pas correctes) : "
                   f"{pj['notations_visees_concluses_des_textes_negatifs_ou_indetermines']}.", ""]
        for g in GENRES:
            md.append(f"- plus gros {g} : {r['par_langue'][l][g]['plus_gros']} ; autres statuts (somme) : {r['par_langue'][l][g]['tous_les_statuts_de_codes_(somme)']}")
        md.append("")
(D / "selectivite.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print("ok")
