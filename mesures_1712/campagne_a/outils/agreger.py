"""Campagne A, lot A7 : agrège les sorties brutes (obs noyau, O1, O2, crochet F-26, outil F-2) en tableaux (Wilson 95 %, par famille, ciblé / généré, par mode).
Rien n'est écrit à la main : les nombres du rapport viennent de `agregats.json` et de `tableaux.md`.

    python3 -I agreger.py [--brut /home/user/donnees/mesures/campagne_a_1712/brut]
"""
import argparse
import json
import math
import re
from collections import Counter, defaultdict
from pathlib import Path

FAMILLES = [f"f{i}" for i in range(1, 11)]
# force de certification : etablie > etablie_sous_hypotheses > tout statut non certifiant (non_certifiee, inconnue, ecartee, contradictoire : non comparés entre eux)
RANG = {"etablie_sous_hypotheses": 1, "etablie": 2}


def wilson(k, n, z=1.96):
    if n == 0:
        return (0.0, 1.0)
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))


def fmt(k, n):
    if n == 0:
        return "—"
    lo, hi = wilson(k, n)
    return f"{k}/{n} = {100 * k / n:.1f} % [{100 * lo:.1f} ; {100 * hi:.1f}]"


def lire(p):
    with open(p, encoding="utf-8") as f:
        for l in f:
            if l.strip():
                yield json.loads(l)


def charger(brut: Path):
    noms = sorted(p.stem for p in (brut / "obs").glob("*.jsonl"))
    for nom in noms:
        obs = {o["instance"]: o for o in lire(brut / "obs" / f"{nom}.jsonl")}
        o1 = {o["instance"]: o for o in lire(brut / "o1" / f"{nom}.jsonl")}
        o2 = {o["instance"]: o for o in lire(brut / "o2" / f"{nom}.jsonl")}
        f2 = {o["instance"]: o for o in lire(brut / "f2" / f"{nom}.jsonl")} if (brut / "f2" / f"{nom}.jsonl").exists() else {}
        hook = defaultdict(list)
        cur = None
        hp = brut / "hook" / f"{nom}.jsonl"
        if hp.exists():
            for h in lire(hp):
                if h["type"] == "instance":
                    cur = h["instance"]
                    hook.setdefault(cur, [])
                elif cur is not None:
                    hook[cur].append(h)
        for i, ob in obs.items():
            yield {"nom": nom, "instance": i, "obs": ob, "o1": o1.get(i), "o2": o2.get(i), "f2": f2.get(i), "hook": hook.get(i)}


def groupe(r):
    return "cible" if r["obs"]["graine"] is None else "genere"


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--brut", default="/home/user/donnees/mesures/campagne_a_1712/brut")
    a = ap.parse_args(argv)
    brut = Path(a.brut)
    rows = list(charger(brut))
    A = {"n_instances": len(rows)}
    T = []
    # clé de regroupement : (groupe, famille, mode)
    G = defaultdict(list)
    for r in rows:
        G[(groupe(r), r["obs"]["famille"], r["obs"]["mode"])].append(r)

    def clés(groupe_=None, mode=None):
        ks = [k for k in G if (groupe_ is None or k[0] == groupe_) and (mode is None or k[2] == mode)]
        return sorted(ks, key=lambda k: (k[0], int(k[1][1:]), k[2]))

    # ------------------------------------------------------------------------------------------------ 0. effectifs
    T.append("## Effectifs (instances = cas x mode)\n")
    T.append("| groupe | famille | mode | instances | exécutées par le noyau | erreur (K invalide) | sautées (interrupteur / politique) |")
    T.append("|---|---|---|---|---|---|---|")
    for k in clés():
        rs = G[k]
        ex = sum(1 for r in rs if r["obs"].get("statut") is not None)
        er = sum(1 for r in rs if r["obs"].get("erreur") not in (None, "saute_ou_echec"))
        sa = sum(1 for r in rs if str(r["obs"].get("bilan", "")).startswith("saute"))
        T.append(f"| {k[0]} | {k[1]} | {k[2]} | {len(rs)} | {ex} | {er} | {sa} |")
    T.append("")

    # ------------------------------------------------------------------------------------------------ 1. différentiel noyau / O1 / référence / vérificateur
    T.append("## Différentiel noyau / référence / vérificateur / O1 (écarts par instance)\n")
    T.append("| groupe | famille | instances comparées | avec écart | types d'écart |")
    T.append("|---|---|---|---|---|")
    ecarts_detail = []
    diff_tot = Counter()
    nb_comp_tot = 0
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for k in clés(g) if k[1] == fam for r in G[k]]
            comp = [r for r in rs if r["o1"] is not None and ("o1" in r["o1"])]
            ec = [r for r in comp if r["o1"]["diff"]]
            ty = Counter(d.split("(")[0].split(":")[0] for r in ec for d in r["o1"]["diff"])
            nb_comp_tot += len(comp)
            diff_tot.update(ty)
            T.append(f"| {g} | {fam} | {len(comp)} | {len(ec)} | {dict(ty) if ty else '—'} |")
            for r in ec[:5]:
                ecarts_detail.append({"instance": r["instance"], "diff": [d[:500] for d in r["o1"]["diff"][:4]]})
    A["diff"] = {"comparees": nb_comp_tot, "types": dict(diff_tot), "exemples": ecarts_detail[:40]}
    non_cal = Counter((r["o1"] or {}).get("non_calcule", "o1_erreur" if (r["o1"] or {}).get("o1_erreur") else None) for r in rows)
    A["o1_non_calcule"] = {str(k): v for k, v in non_cal.items()}
    T.append(f"\nInstances non comparées à O1 : {dict(non_cal)}\n")

    # ------------------------------------------------------------------------------------------------ 2. O2
    T.append("## O2 (S-1, S-2, AFF-2 exigés ; S-3, S-4, AFF-3 mesurés)\n")
    T.append("| groupe | famille | instances | évaluées | hors_fragment | sans résultat noyau | exception O2 | S-1 (viol./cert. vraies) | AFF-2 code (viol.) | AFF-2 sigma (viol.) | S-2 (viol./réf.) | S-3 vides | S-4 sous-hyp. | S-4 S-vraies |")
    T.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    O2 = {}
    hf_raisons = Counter()
    viol = []
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for k in clés(g) if k[1] == fam for r in G[k]]
            c = Counter()
            for r in rs:
                o2 = r["o2"]
                if o2 is None:
                    c["sans_o2"] += 1
                    continue
                c[o2["etat"]] += 1
                if o2["etat"] == "hors_fragment":
                    hf_raisons.update(re.sub(r"=\d+>\d+", "", x) for x in o2.get("raisons", []))
                for v in o2.get("verifications", []):
                    var = v["variante"]
                    if "S-1" in v:
                        c["s1_n"] += 1
                        if not v["S-1"]["ok"]:
                            c["s1_viol"] += 1
                            viol.append(("S-1", r["instance"], v["sigma"]))
                    if "AFF-2" in v:
                        c[f"aff2_{var}_n"] += 1
                        if not v["AFF-2"]["ok"]:
                            c[f"aff2_{var}_viol"] += 1
                            viol.append((f"AFF-2/{var}", r["instance"], v["sigma"]))
                    if "S-2" in v and var == "noyau":
                        c["s2_n"] += 1
                        if not v["S-2"]["ok"]:
                            c["s2_viol"] += 1
                            viol.append(("S-2", r["instance"], v["sigma"]))
                    if "S-3" in v and var == "code" and v["S-3"]["vide"]:
                        c["s3_vides"] += 1
                    if "S-4" in v:
                        c["s4_n"] += 1
                        if v["S-4"]["prudence"]:
                            c["s4_prudence"] += 1
                            for cause in v["S-4"]["causes"]:
                                c["cause:" + cause] += 1
                            if len(v["S-4"]["causes"]) > 1:
                                c["s4_multicauses"] += 1
                        if v["S-4"].get("vide"):
                            c["s4_vide"] += 1
                    if "AFF-3" in v:
                        if v["AFF-3"]["applicable"]:
                            c[f"aff3_{var}_applicable"] += 1
                            if v["AFF-3"]["identifie"]:
                                c[f"aff3_{var}_identifie"] += 1
                            if r["obs"]["statut"] == "ecartee":
                                c[f"aff3_ecartee_{var}_applicable"] += 1
                                if v["AFF-3"]["identifie"]:
                                    c[f"aff3_ecartee_{var}_identifie"] += 1
                        else:
                            c[f"aff3_{var}_non_applicable"] += 1
                for w in o2.get("f3p2", []):
                    c["f3p2_n"] += 1
                    if w.get("confirme"):
                        c["f3p2_confirme"] += 1
                    if w.get("vide"):
                        c["f3p2_vide"] += 1
                    if w.get("s_vraie") is False:
                        c["f3p2_non_s_vraie"] += 1
            O2[(g, fam)] = c
            T.append(f"| {g} | {fam} | {len(rs)} | {c['evalue']} | {c['hors_fragment']} | {c['sans_resultat_noyau']} | {c['exception_o2']} | "
                     f"{c['s1_viol']}/{c['s1_n']} | {c['aff2_code_viol']}/{c['aff2_code_n']} | {c['aff2_sigma_viol']}/{c['aff2_sigma_n']} | {c['s2_viol']}/{c['s2_n']} | "
                     f"{c['s3_vides']} | {c['s4_n']} | {c['s4_prudence']} |")
    A["o2"] = {f"{g}/{fam}": dict(c) for (g, fam), c in O2.items()}
    A["o2_hors_fragment_raisons"] = dict(hf_raisons)
    A["o2_violations"] = viol[:50]
    A["o2_n_violations"] = len(viol)
    T.append(f"\nHors fragment, par raison : {dict(hf_raisons)} ; violations exigées (S-1, S-2, AFF-2) : {len(viol)} {viol[:10]}\n")
    # S-3, S-4, AFF-3 (totaux par groupe)
    for g in ("cible", "genere"):
        tot = Counter()
        for fam in FAMILLES:
            tot.update(O2[(g, fam)])
        A.setdefault("o2_totaux", {})[g] = dict(tot)
        T.append(f"### O2, totaux {g}\n")
        T.append(f"- certifications `vraie` évaluées (S-1) : {tot['s1_n']} ; vérité vide (S-3) : {fmt(tot['s3_vides'], tot['s1_n'] // 2 if False else tot['aff2_code_n'])} (certifications vraies, variante code)")
        T.append(f"- S-4 : {tot['s4_n']} certifications seulement sous hypothèses ; S-vraies (prudence du noyau) : {fmt(tot['s4_prudence'], tot['s4_n'])} ; mondes vides parmi elles : {tot['s4_vide']}")
        causes = {k[6:]: v for k, v in tot.items() if k.startswith("cause:")}
        T.append(f"  - par cause (une certification peut en avoir plusieurs ; {tot['s4_multicauses']} en ont plusieurs) : {dict(sorted(causes.items()))}")
        T.append(f"- AFF-3 (réfutations vue-noyau, variante `noyau` = postulats identifiés par la sortie : aucun) : applicables (non S-fausses sous Pi_vide) {tot['aff3_noyau_applicable']}, dont postulat identifié {tot['aff3_noyau_identifie']} ; "
                 f"restreint aux instances de statut `ecartee` : {tot['aff3_ecartee_noyau_applicable']} / identifiés {tot['aff3_ecartee_noyau_identifie']}")
        T.append(f"  - potentiel (postulats qu'O1 calcule pour la réfutation, s'ils étaient affichés) : applicables {tot['aff3_potentiel_o1_applicable']}, dont suffisants (S-fausse sous ces postulats) {tot['aff3_potentiel_o1_identifie']}")
        T.append(f"- F3-P2 (O2 confirme que la perte par excès de prudence est S-vraie et que l'identité bloquante est fausse partout) : {fmt(tot['f3p2_confirme'], tot['f3p2_n'])} ; dont vérité vide {tot['f3p2_vide']}, non S-vraie {tot['f3p2_non_s_vraie']}\n")

    # ------------------------------------------------------------------------------------------------ 3. F2-M
    T.append("## F2-M : conflits alias non certain / distincts certain (mode complet)\n")
    T.append("Un conflit = une arête d'alias non certaine réfutée (§ 2.0). `direct isolé` / `sur chemin` : définition du § 2.2. `paires sans arête` : paires de classes d'alias certains en conflit (même composante d'alias quelconques, séparées par un distincts certain) qu'aucune arête réfutée ne relie (conflit « sur chemin » pur).\n")
    T.append("| groupe | famille | instances (complet) | avec ≥ 1 conflit | arêtes réfutées | direct isolé | sur chemin | paires sans arête | instances avec paire sans arête | `conflit_declare` (ciblés) : égalité déclarés = O1 | outil f2 = O1 (arêtes) | outil f2 : concordant moteur | outil f2 : paires de classes | couples d'individus | couples de clés | composantes touchées |")
    T.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    F2 = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for r in G.get((g, fam, "complet"), []) if r["o1"] and "f2" in r["o1"]]
            c = Counter()
            for r in rs:
                f = r["o1"]["f2"]
                c["n"] += 1
                c["aretes"] += f["n_refutees"]
                c["isole"] += f["n_isole"]
                c["chemin"] += f["n_chemin"]
                c["paires_sans_arete"] += f["paires_sans_arete_refutee"]
                c["declares"] += f["n_declares"]
                if f["n_refutees"] > 0:
                    c["avec_conflit"] += 1
                if f["paires_sans_arete_refutee"] > 0:
                    c["avec_paire_sans_arete"] += 1
                if not f["ecart_declare_refute"] and not f["ecart_type"]:
                    c["declares_egal_o1"] += 1
                ft = r["f2"]
                if ft and ft.get("etat") == "ok":
                    c["outil_n"] += 1
                    if ft["aretes_refutees_outil"] == f["n_refutees"]:
                        c["outil_egal"] += 1
                    if ft["concordant_moteur"] is True:
                        c["outil_concordant"] += 1
                    c["outil_paires"] += ft["paires_de_classes_outil"]
                    c["outil_couples_ind"] += ft["couples_individus_outil"]
                    c["outil_couples_cles"] += ft["couples_de_cles_outil"]
                    c["outil_composantes"] += ft["composantes_touchees_outil"]
            F2[(g, fam)] = c
            decl = f"{c['declares_egal_o1']}/{c['n']}" if g == "cible" else "n/a (générateur sans `conflit_declare`)"
            T.append(f"| {g} | {fam} | {c['n']} | {fmt(c['avec_conflit'], c['n'])} | {c['aretes']} | {c['isole']} | {c['chemin']} | {c['paires_sans_arete']} | {c['avec_paire_sans_arete']} | {decl} | {c['outil_egal']}/{c['outil_n']} | {c['outil_concordant']}/{c['outil_n']} | {c['outil_paires']} | {c['outil_couples_ind']} | {c['outil_couples_cles']} | {c['outil_composantes']} |")
    A["f2"] = {f"{g}/{fam}": dict(c) for (g, fam), c in F2.items()}
    # attestees_seules : 0 conflit visible
    c0 = Counter()
    for r in rows:
        if r["obs"]["mode"] == "attestees_seules" and r["o1"] and "f2" in r["o1"]:
            c0["n"] += 1
            c0["conflit"] += 1 if r["o1"]["f2"]["n_refutees"] else 0
            if r["f2"] and r["f2"].get("etat") == "ok":
                c0["outil_conflit"] += 1 if r["f2"]["aretes_refutees_outil"] else 0
    A["f2_attestees_seules"] = dict(c0)
    T.append(f"\nMode `attestees_seules` : {c0['n']} instances, conflits visibles (O1) : {c0['conflit']}, (outil f2) : {c0['outil_conflit']} (attendu : 0, les faits non certains sont invisibles).\n")
    # variante déclarée par le générateur (meta) contre la classification de O1 (f8)
    T.append("\n### F8 généré : variante du générateur (`variante(v(Type, Motif))`, seul substitut de `conflit_declare`) contre la classification d'O1 (mode complet)\n")
    T.append("| type déclaré | instances | avec arête réfutée | sans arête réfutée | arêtes direct isolé | arêtes sur chemin | instances avec paire sans arête |")
    T.append("|---|---|---|---|---|---|---|")
    ct = defaultdict(Counter)
    for r in G.get(("genere", "f8", "complet"), []):
        if not (r["o1"] and "f2" in r["o1"]):
            continue
        m = re.search(r"variante\(v\((\w+),", " ".join(r["o1"].get("meta") or []))
        t = m.group(1) if m else "?"
        f = r["o1"]["f2"]
        c = ct[t]
        c["n"] += 1
        c["avec"] += 1 if f["n_refutees"] else 0
        c["sans"] += 0 if f["n_refutees"] else 1
        c["iso"] += f["n_isole"]
        c["chem"] += f["n_chemin"]
        c["paire"] += 1 if f["paires_sans_arete_refutee"] else 0
    for t, c in sorted(ct.items()):
        T.append(f"| {t} | {c['n']} | {c['avec']} | {c['sans']} | {c['iso']} | {c['chem']} | {c['paire']} |")
    A["f8_variante_vs_o1"] = {t: dict(c) for t, c in ct.items()}
    # F2-P2
    T.append("### F2-P2 : K contre K⁻ (mêmes mondes admissibles), instances à ≥ 1 arête réfutée, mode complet\n")
    T.append("| groupe | famille | instances à conflit | K moins fort que K⁻ (prudence) | dont INC-6 en cause | K plus fort que K⁻ (limite B5) | même force, statut non certifiant différent | identique |")
    T.append("|---|---|---|---|---|---|---|---|")
    P2 = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for r in G.get((g, fam, "complet"), []) if r["o1"] and "f2" in r["o1"] and r["o1"]["f2"]["n_refutees"] > 0]
            c = Counter()
            for r in rs:
                km = r["o1"]["f2"]["k_moins"]
                c["n"] += 1
                rk, rm = RANG.get(km["statut_k"], 0), RANG.get(km["statut"], 0)
                if rk < rm:
                    c["moins_fort"] += 1
                    f3 = r["o1"]["f3"]
                    if RANG.get(f3["statut_sans_inc6"], 0) > RANG.get(km["statut_k"], 0):
                        c["moins_fort_inc6"] += 1
                    c[f"mf:{km['statut_k']}->{km['statut']}"] += 1
                elif rk > rm:
                    c["plus_fort"] += 1
                    c[f"pf:{km['statut_k']}->{km['statut']}"] += 1
                elif km["statut_k"] != km["statut"]:
                    c["meme_force_statut_different"] += 1
                    c[f"nc:{km['statut_k']}->{km['statut']}"] += 1
                else:
                    c["egal"] += 1
            P2[(g, fam)] = c
            T.append(f"| {g} | {fam} | {c['n']} | {c['moins_fort']} | {c['moins_fort_inc6']} | {c['plus_fort']} | {c['meme_force_statut_different']} | {c['egal']} |")
    A["f2p2"] = {f"{g}/{fam}": dict(c) for (g, fam), c in P2.items()}
    T.append("")

    # ------------------------------------------------------------------------------------------------ 4. F3-M
    T.append("## F3-M : INC-6, INC-6^arête (instrument de diagnostic, Q-A5), sans INC-6 (mode complet)\n")
    T.append("L_tot = certifications (σ) certifiables sans INC-6 et non certifiables avec ; L_arête = parmi elles, celles que INC-6^arête conserve (perte par excès de prudence, F3-P2). Statut : changement du statut de l'instance, de `etablie` (sans INC-6) vers un statut moindre sous INC-6.\n")
    T.append("| groupe | famille | instances (complet) | avec L_tot > 0 | L_tot | dont `vraie` | avec L_arête > 0 | L_arête | dont `vraie` | statut etablie → non_certifiee | etablie → etablie_sous_hyp. | etablie → autre | P1 (inclusion) violations | statut INC-6^arête ≠ sans INC-6 |")
    T.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    F3 = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for r in G.get((g, fam, "complet"), []) if r["o1"] and "f3" in r["o1"]]
            c = Counter()
            for r in rs:
                f = r["o1"]["f3"]
                c["n"] += 1
                lt = len(f["retirees_inc6"])
                la = len(f["perdues_exces"])
                c["l_tot"] += lt
                c["l_arete"] += la
                c["inst_l_tot"] += 1 if lt else 0
                c["inst_l_arete"] += 1 if la else 0
                c["l_tot_vraie"] += f["perdues_vraie_sans_inc6"]
                c["l_arete_vraie"] += f["perdues_vraie_exces"]
                if not f["p1_inclusion"]:
                    c["p1_viol"] += 1
                if f["statut_sans_inc6"] == "etablie" and f["statut"] != "etablie":
                    c["statut_perdu"] += 1
                    c["perdu_vers:" + f["statut"]] += 1
                if f["statut_inc6_arete"] != f["statut_sans_inc6"]:
                    c["arete_diff_sans"] += 1
                # perte hors INC-6 (D26, distinction supposée, ...) : K moins fort que K⁻ sans que INC-6 y soit pour quelque chose
                km = r["o1"]["f2"]["k_moins"]
                if RANG.get(km["statut_k"], 0) < RANG.get(km["statut"], 0) and RANG.get(f["statut_sans_inc6"], 0) <= RANG.get(km["statut_k"], 0):
                    c["perte_hors_inc6"] += 1
                    c[f"hors_inc6:{km['statut_k']}->{km['statut']}"] += 1
            F3[(g, fam)] = c
            autre = c["statut_perdu"] - c["perdu_vers:non_certifiee"] - c["perdu_vers:etablie_sous_hypotheses"]
            T.append(f"| {g} | {fam} | {c['n']} | {fmt(c['inst_l_tot'], c['n'])} | {c['l_tot']} | {c['l_tot_vraie']} | {fmt(c['inst_l_arete'], c['n'])} | {c['l_arete']} | {c['l_arete_vraie']} | "
                     f"{c['perdu_vers:non_certifiee']} | {c['perdu_vers:etablie_sous_hypotheses']} | {autre} | {c['p1_viol']} | {c['arete_diff_sans']} |")
    A["f3"] = {f"{g}/{fam}": dict(c) for (g, fam), c in F3.items()}
    T.append("\nPertes dues aux alias réfutés HORS INC-6 (D26, distinction supposée, négation possible : K moins fort que K⁻ alors que INC-6 n'en est pas la cause) : voir `agregats.json` (`perte_hors_inc6`).\n")
    T.append("| groupe | famille | instances à conflit | perte hors INC-6 | détail |")
    T.append("|---|---|---|---|---|")
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            c = F3[(g, fam)]
            nconf = F2[(g, fam)]["avec_conflit"]
            det = {k[10:]: v for k, v in c.items() if k.startswith("hors_inc6:")}
            T.append(f"| {g} | {fam} | {nconf} | {c['perte_hors_inc6']} | {det or '—'} |")
    T.append("")

    # ------------------------------------------------------------------------------------------------ 5. F26-M
    T.append("## F26-M : l'incomplétude de la première combinaison, à au moins deux noms, sous G1 (mode complet)\n")
    T.append("Deux calculs indépendants : le crochet `hook_f26.pl` sur le noyau, et la recherche exhaustive d'O1. `certifs 2 noms` = certifications ayant ≥ 2 atomes `nom` ; `critère A` = instances dont le statut passerait de `etablie_sous_hypotheses` à `etablie` (simulé dans O1 seulement).\n")
    T.append("| groupe | famille | instances (complet) | certifs ≥ 2 noms (O1) | incomplètes (O1) | certifs ≥ 2 noms (crochet) | incomplètes (crochet) | accord par instance | alertes du crochet | critère A change le statut | combinaison nulle sur postulat | F26-P1 (sans clôture certaine) : violations / instances | P2 : violations |")
    T.append("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    F26 = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for r in G.get((g, fam, "complet"), []) if r["o1"] and "f26" in r["o1"]]
            c = Counter()
            for r in rs:
                f = r["o1"]["f26"]
                c["n"] += 1
                c["o1_2"] += f["certifs_2_noms"]
                c["o1_inc"] += f["incompletes"]
                c["crit_a"] += 1 if f["critere_a_change"] else 0
                c["inc_postulat"] += f["incompletes_sur_postulat"]
                c["inst_avec_inc"] += 1 if f["incompletes"] else 0
                if f["incompletudes_total_o1"] != f["incompletes"]:
                    c["p2_viol"] += 1
                hk = r["hook"]
                if hk is not None:
                    certs = [h for h in hk if h["type"] == "certification"]
                    alertes = [h for h in hk if h["type"] == "alerte"]
                    errs = [h for h in hk if h["type"] == "erreur"]
                    c["hook_n"] += 1
                    c["hook_2"] += len(certs)
                    c["hook_inc"] += sum(1 for h in certs if h["incomplet"])
                    c["alertes"] += len(alertes)
                    c["hook_erreurs"] += len(errs)
                    if len(certs) == f["certifs_2_noms"] and sum(1 for h in certs if h["incomplet"]) == f["incompletes"]:
                        c["accord"] += 1
                    else:
                        c["desaccord"] += 1
                # F26-P1 : aucune clôture certaine d'une clé dans LT => aucune incomplétude (O1 et crochet)
                if f.get("sans_cloture_certaine_LT"):
                    c["p1_inst"] += 1
                    if f["incompletes"] > 0 or (hk is not None and any(h["type"] == "certification" and h["incomplet"] for h in hk)):
                        c["p1_viol"] += 1
            F26[(g, fam)] = c
            T.append(f"| {g} | {fam} | {c['n']} | {c['o1_2']} | {c['o1_inc']} | {c['hook_2']} | {c['hook_inc']} | {c['accord']}/{c['hook_n']} | {c['alertes']} | {c['crit_a']} | {c['inc_postulat']} | {c['p1_viol']}/{c['p1_inst']} | {c['p2_viol']} |")
    A["f26"] = {f"{g}/{fam}": dict(c) for (g, fam), c in F26.items()}
    T.append("")
    T.append("Part des instances ayant ≥ 1 incomplétude, et part des certifications à ≥ 2 noms qui sont incomplètes (Wilson 95 %) :\n")
    T.append("| groupe | famille | instances avec ≥ 1 incomplétude | certifications ≥ 2 noms incomplètes |")
    T.append("|---|---|---|---|")
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            c = F26[(g, fam)]
            T.append(f"| {g} | {fam} | {fmt(c['inst_avec_inc'], c['n'])} | {fmt(c['o1_inc'], c['o1_2'])} |")
    T.append("")

    # ------------------------------------------------------------------------------------------------ 5 ter. mode attestees_seules (F-3, F-26)
    T.append("## Mode `attestees_seules` (seuls les faits certains sont visibles) : F-3 et F-26, pour comparaison\n")
    T.append("| groupe | famille | instances | L_tot > 0 (INC-6) | L_arête > 0 | ≥ 1 incomplétude | certifs ≥ 2 noms | incomplètes |")
    T.append("|---|---|---|---|---|---|---|---|")
    AS = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            rs = [r for r in G.get((g, fam, "attestees_seules"), []) if r["o1"] and "f3" in r["o1"]]
            c = Counter()
            for r in rs:
                c["n"] += 1
                c["lt"] += 1 if r["o1"]["f3"]["retirees_inc6"] else 0
                c["la"] += 1 if r["o1"]["f3"]["perdues_exces"] else 0
                c["inc"] += 1 if r["o1"]["f26"]["incompletes"] else 0
                c["c2"] += r["o1"]["f26"]["certifs_2_noms"]
                c["ci"] += r["o1"]["f26"]["incompletes"]
            AS[(g, fam)] = c
            T.append(f"| {g} | {fam} | {c['n']} | {c['lt']} | {c['la']} | {c['inc']} | {c['c2']} | {c['ci']} |")
    A["attestees_seules"] = {f"{g}/{fam}": dict(c) for (g, fam), c in AS.items()}
    T.append("")

    # ------------------------------------------------------------------------------------------------ 5 bis. stabilité par graine
    T.append("## Stabilité par graine (instances générées, mode complet)\n")
    T.append("| famille | graine | instances | ≥ 1 conflit F-2 | L_tot > 0 (F-3) | L_arête > 0 (F-3) | ≥ 1 incomplétude (F-26) |")
    T.append("|---|---|---|---|---|---|---|")
    for fam, mes in (("f5", "L_tot"), ("f8", "tous"), ("f9", "F26")):
        for gr in (17120001, 17120002, 17120003):
            rs = [r for r in G.get(("genere", fam, "complet"), []) if r["obs"]["graine"] == gr and r["o1"] and "f3" in r["o1"]]
            n_ = len(rs)
            a1 = sum(1 for r in rs if r["o1"]["f2"]["n_refutees"] > 0)
            a2 = sum(1 for r in rs if r["o1"]["f3"]["retirees_inc6"])
            a3 = sum(1 for r in rs if r["o1"]["f3"]["perdues_exces"])
            a4 = sum(1 for r in rs if r["o1"]["f26"]["incompletes"] > 0)
            T.append(f"| {fam} | {gr} | {n_} | {fmt(a1, n_)} | {fmt(a2, n_)} | {fmt(a3, n_)} | {fmt(a4, n_)} |")
    T.append("")

    # ------------------------------------------------------------------------------------------------ 6. G-6
    T.append("## G-6 : exploitabilité d'un code `etabli` appuyé sur un postulat, usage « normal » forcé (mesure seulement ; aucun K livré n'a de clôture)\n")
    T.append("Un code est classé « clôture » si au moins un des postulats de sa `qualification.postulats` est un postulat de type `exhaustif` (option (a) de Q-A4), sinon « autre » (alias, distincts : options (b) seulement).\n")
    T.append("| groupe | famille | instances | codes à postulat (usage tests) | dont à postulat de clôture | exploitables sous usage normal forcé | `etabli` exploitables à postulat de clôture (G-6) | `etabli` exploitables à postulat autre seulement |")
    T.append("|---|---|---|---|---|---|---|---|")
    G6 = {}
    for g in ("cible", "genere"):
        for fam in FAMILLES:
            c = Counter()
            for k in clés(g):
                if k[1] != fam:
                    continue
                for r in G[k]:
                    c["n"] += 1
                    g6 = r["obs"].get("g6")
                    so = r["obs"].get("sortie") or {}
                    pt = (r["o1"] or {}).get("post_types", {})
                    for cd in so.get("codes", []):
                        if cd["postulats"]:
                            c["codes_postulat"] += 1
                            if any(pt.get(p) == "exhaustif" for p in cd["postulats"]):
                                c["codes_cloture"] += 1
                    if g6 and g6.get("applicable") and g6.get("codes"):
                        for cd in g6["codes"]:
                            if cd["postulats"] and cd["exploitable"]:
                                c["normal_exploitable"] += 1
                                if cd["statut"] == "etabli":
                                    if any(pt.get(p) == "exhaustif" for p in cd["postulats"]):
                                        c["etabli_cloture"] += 1
                                    else:
                                        c["etabli_autre"] += 1
            G6[(g, fam)] = c
            T.append(f"| {g} | {fam} | {c['n']} | {c['codes_postulat']} | {c['codes_cloture']} | {c['normal_exploitable']} | {c['etabli_cloture']} | {c['etabli_autre']} |")
    A["g6"] = {f"{g}/{fam}": dict(c) for (g, fam), c in G6.items()}
    T.append("")

    # ------------------------------------------------------------------------------------------------ 7. Q-A3 / Q-A4
    T.append("## Attendus `attend Q-A3 / Q-A4` (mesurés à part, jamais activés)\n")
    qa = {}
    for r in rows:
        if groupe(r) == "cible" and r["obs"]["mode"] == "complet" and r["instance"] == r["obs"]["id"] + "@complet" and r["obs"]["id"] in ("ca_03", "f2_04", "f4_03", "f7_01", "cp_01", "cp_02"):
            qa[r["obs"]["id"]] = {"statut": r["obs"].get("statut"), "g6": r["obs"].get("g6"), "ecartes": (r["obs"].get("sortie") or {}).get("ecartes"),
                                  "refutations_o1": (r["o1"] or {}).get("refutations_o1")}
    A["qa"] = qa
    for k, v in sorted(qa.items()):
        T.append(f"- `{k}` : statut {v['statut']} ; g6 {json.dumps(v['g6'], ensure_ascii=False)[:300]} ; ecartes {v['ecartes']} ; réfutations O1 {json.dumps(v['refutations_o1'], ensure_ascii=False)[:300]}")
    T.append("")

    (brut.parent / "tableaux.md").write_text("\n".join(T) + "\n", encoding="utf-8")
    (brut.parent / "agregats.json").write_text(json.dumps(A, ensure_ascii=False, indent=1, default=str) + "\n", encoding="utf-8")
    print("écrit :", brut.parent / "tableaux.md")


if __name__ == "__main__":
    main()
