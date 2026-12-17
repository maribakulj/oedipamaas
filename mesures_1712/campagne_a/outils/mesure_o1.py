"""Campagne A, lot A7 : le calcul d'O1 (oracle du contrat) sur les instances exportées, comparé aux observations du noyau (obs_noyau.pl), et les
mesures qui reposent sur O1 : F2-M (classification des conflits), F3-M (INC-6 / INC-6^arête / sans INC-6), F26-M (incomplétudes, critère A simulé),
causes de prudence (S-4), K⁻ (F2-P2). Outil de mesure hors du dépôt : n'écrit rien dans le dépôt, ne modifie ni l'oracle ni aucun attendu.

    python3 -I mesure_o1.py --instances INSTANCES.jsonl --obs OBS_NOYAU.jsonl --sortie SORTIE.jsonl [--depot /tmp/wt-ca]

Une ligne par instance : { instance, id, famille, mode, genre, o1: {...}, diff: [écarts noyau/O1], f2: {...}, f3: {...}, f26: {...}, causes: {...} }.
Les écarts sont rapportés tels quels (jamais corrigés) ; une exception d'O1 est consignée (`o1_erreur`), jamais avalée."""
import argparse
import json
import re
import sys
import traceback
from pathlib import Path


def charger(depot: Path):
    sys.path.insert(0, str(depot / "tests/mutations"))
    sys.path.insert(0, str(depot / "tests/oracle"))
    import juge_o1 as J
    import oracle_noyau as O
    import oracle_noyau_04 as Q
    return J, O, Q


def sans_espace(t):
    return re.sub(r"\s+", "", t)


def sigma_cle(s):
    return tuple(sorted(s.items()))


def hyp_nature(h):
    return h.split("-", 1)[0]


def noyau_erreur_temoin(texte):
    """k_invalide(...) équilibré, sans espace, extrait du texte de l'exception du noyau."""
    t = sans_espace(texte)
    i = t.find("k_invalide(")
    if i < 0:
        return None
    n, j = 0, i + len("k_invalide")
    while j < len(t):
        if t[j] == "(":
            n += 1
        elif t[j] == ")":
            n -= 1
            if n == 0:
                return t[i:j + 1]
        j += 1
    return None


class Mesure:
    def __init__(self, depot: Path):
        self.J, self.O, self.Q = charger(depot)

    # ---- les vues d'O1 -----------------------------------------------------------------------------------------------------------
    def resume(self, v):
        return sorted(((sigma_cle(self.Q._sigma_dict(sg)), self.Q._classe(h), tuple(sorted({self._hyp(x) for x in h})))
                       for _, sg, h in v.certifiables), key=repr)

    def _hyp(self, h):
        nature, contenu = h[1], h[2]
        if isinstance(contenu, tuple) and contenu and contenu[0] == "connaissance":
            contenu = contenu[1]
        return sans_espace(f"{nature}-{self.Q.pl(contenu)}")

    def sigmas(self, lst):
        return sorted(sigma_cle(self.Q._sigma_dict(sg)) for sg in lst)

    def vue(self, g, k, q, LT, LQ, **kw):
        return self.Q.vue(g, k, q, LT, LQ, tranche=2, **kw)

    # ---- une instance ------------------------------------------------------------------------------------------------------------
    def instance(self, inst: dict, obs: dict) -> dict:
        out = {"instance": inst["instance"], "id": inst["id"], "famille": inst["famille"], "mode": inst["mode"],
               "genre": inst["source"]["genre"], "diff": [], "inc": inst["inc"], "politique": inst["politique"], "meta": inst.get("meta"),
               "post_types": {m["id"]: m["fait"]["type"] for m in inst["faits"] if m["marque"] == "post"}}
        if inst["inc"] is not None or inst["politique"] != "historique":
            out["non_calcule"] = "interrupteur_ou_politique"
            return out
        try:
            c = self.J.construire(inst)
        except Exception as e:                                               # hors du contrat d'O1 : dit
            out["o1_erreur"] = f"construction({type(e).__name__}: {e})"
            return out
        if c is None:
            out["non_calcule"] = "fondement_absent_ou_multiple"
            # le noyau doit lever une erreur nommée
            if obs.get("erreur") is None:
                out["diff"].append("noyau_sans_erreur_sur_K_invalide")
            return out
        k, g, q = c
        LT, LQ = inst["LT"], inst["LQ"]
        try:
            v0 = self.vue(g, k, q, LT, LQ)
        except self.Q.KInvalide:
            t = self.Q.temoin_k_invalide(k)
            temoin = sans_espace(f"k_invalide({self.Q.pl(t[1])})")
            out["o1"] = {"erreur": temoin}
            ne = obs.get("erreur")
            if ne is None:
                out["diff"].append(f"o1_erreur_noyau_sans_erreur({temoin})")
            elif noyau_erreur_temoin(ne) != temoin:
                out["diff"].append(f"erreur_differente(noyau={noyau_erreur_temoin(ne) or ne[:80]},o1={temoin})")
            return out
        except Exception as e:
            out["o1_erreur"] = f"vue({type(e).__name__}: {e})"
            return out
        if obs.get("erreur") is not None:
            out["diff"].append(f"noyau_erreur_o1_non({obs['erreur'][:100]})")
            return out
        try:
            a = self.Q.analyser(g, k, q, LT, LQ)
        except Exception as e:
            out["o1_erreur"] = f"analyser({type(e).__name__}: {e})"
            return out
        self.differentiel(out, obs, a, v0)
        try:
            self.mesures(out, inst, obs, a, v0, k, g, q)
        except Exception:
            out["o1_erreur"] = "mesures: " + traceback.format_exc()[-600:]
        return out

    # ---- le différentiel noyau / O1 (statut, σ certifiables, classes, hypothèses, postulats) ------------------------------------------
    def differentiel(self, out, obs, a, v0):
        d = out["diff"]
        out["o1"] = {"statut": a["statut"], "incompletudes": a["incompletudes"], "nb_certifications": len(a["certifications"])}
        if obs.get("statut") != a["statut"]:
            d.append(f"statut(noyau={obs.get('statut')},o1={a['statut']})")
        cn = sorted(((sigma_cle(c["sigma"]), c["classe"], tuple(sorted(c["hypotheses"]))) for c in obs["certifications"]), key=repr)
        c1 = self.resume(v0)
        if cn != c1:
            d.append(f"certifications(noyau={cn},o1={c1})")
        # postulats par σ : seulement là où le noyau a une preuve
        p1 = {}
        for c in a["certifications"]:
            p1.setdefault((sigma_cle(c["sigma"]), c["classe"]), set()).update(c["postulats"])
        for c in obs["certifications"]:
            if c["preuves"] > 0:
                kk = (sigma_cle(c["sigma"]), c["classe"])
                if set(c["postulats"]) != p1.get(kk, set()):
                    d.append(f"postulats_de_preuve({kk[0]}: noyau={sorted(c['postulats'])},o1={sorted(p1.get(kk, []))})")
        # union des postulats : qualification.postulats de la sortie (AFF-1) contre le calcul d'O1
        so = obs.get("sortie") or {}
        un = sorted({p for cd in so.get("codes", []) for p in cd["postulats"]})
        if "codes" in so and un != sorted(a["postulats"]):
            d.append(f"aff1_postulats_du_code(noyau={un},o1={sorted(a['postulats'])})")
        # réfutations, contradictoires, non certifiées
        for nom, noy, o1 in (("fausses", obs["fausses"], v0.fausses), ("contradictoires", obs["contradictoires"], v0.contradictoires),
                             ("non_certifiees", obs["non_certifiees"], v0.non_certifiees)):
            sn = sorted(sigma_cle(s) for s in noy)
            s1 = self.sigmas(o1)
            if sn != s1:
                d.append(f"{nom}(noyau={sn},o1={s1})")
        # constats du harnais (référence, vérificateur) : rapportés
        for x in obs.get("anomalies", []):
            d.append("harnais:" + x)
        if obs.get("bilan") != "ok":
            d.append("bilan_harnais:" + str(obs.get("bilan"))[:150])

    # ---- les mesures qui reposent sur O1 ---------------------------------------------------------------------------------------------------
    def mesures(self, out, inst, obs, a, v0, k, g, q):
        LT, LQ = inst["LT"], inst["LQ"]
        Q = self.Q
        refutees = [sorted(p) for p in k.aretes_refutees()]
        # --- F2 : classification des conflits (§ 2.2) ---
        out["f2"] = self.f2(inst, k, refutees)
        # --- F3 : INC-6 / INC-6^arête / sans INC-6 ---
        v_s = self.vue(g, k, q, LT, LQ, inc=(1, 2, 3, 4, 5))
        v_a = self.vue(g, k, q, LT, LQ, inc6="arete")
        S0, Sa, Ss = (set(self.sigmas([sg for _, sg, _ in v.certifiables])) for v in (v0, v_a, v_s))
        out["f3"] = {"statut": v0.statut, "statut_sans_inc6": v_s.statut, "statut_inc6_arete": v_a.statut,
                     "n_defaut": len(S0), "n_arete": len(Sa), "n_sans_inc6": len(Ss),
                     "p1_inclusion": bool(S0 <= Sa <= Ss),
                     "retirees_inc6": sorted(map(list, Ss - S0)), "perdues_exces": sorted(map(list, Sa - S0)),
                     "retirees_par_les_deux": sorted(map(list, (Ss - S0) & (Ss - Sa))),
                     "aretes_refutees": refutees}
        # certifications 'vraie' retirées par INC-6 (L_tot), hors σ simplement reclassés
        cl_s = {sigma_cle(Q._sigma_dict(sg)): Q._classe(h) for _, sg, h in v_s.certifiables}
        cl_0 = {sigma_cle(Q._sigma_dict(sg)): Q._classe(h) for _, sg, h in v0.certifiables}
        cl_a = {sigma_cle(Q._sigma_dict(sg)): Q._classe(h) for _, sg, h in v_a.certifiables}
        out["f3"]["classes_defaut"] = {json.dumps(list(s)): c for s, c in cl_0.items()}
        out["f3"]["classes_sans_inc6"] = {json.dumps(list(s)): c for s, c in cl_s.items()}
        out["f3"]["classes_arete"] = {json.dumps(list(s)): c for s, c in cl_a.items()}
        out["f3"]["perdues_vraie_sans_inc6"] = sum(1 for s, c in cl_s.items() if c == "vraie" and cl_0.get(s) != "vraie")
        out["f3"]["perdues_vraie_exces"] = sum(1 for s, c in cl_a.items() if c == "vraie" and cl_0.get(s) != "vraie")
        # --- K⁻ (F2-P2) ---
        km = a["k_moins"]
        out["f2"]["k_moins"] = {"statut": km["statut"], "statut_k": a["statut"], "rang_k": RANG.get(a["statut"]), "rang_k_moins": RANG.get(km["statut"])}
        # --- F26 ---
        out["f26"] = self.f26(inst, a, v0, k, g, q)
        # --- causes de prudence (S-4) ---
        out["causes"] = self.causes(inst, a, v0, k, g, q, cl_s)
        out["refutations_o1"] = [{"sigma": r["sigma"], "postulats": r["postulats"],
                                  "raisons": [(x["nature"], x.get("source")) for x in r["raisons"]]} for r in a["refutations"]]

    def f2(self, inst, k, refutees):
        decl = {}
        for m in inst["faits"]:
            if m["marque"] == "conflit_declare":
                decl[frozenset((m["u"], m["v"]))] = m["type"]
        classes = {}
        for p in refutees:
            classes[frozenset(p)] = self.classe_conflit(k, p)
        # paires de classes d'alias certains en conflit (même composante d'alias quelconques, séparées par un distincts certain), avec ou sans arête réfutée
        ids = sorted({x for e in k.ind_alias for x in e} | {x for (a_, b_, _) in k.ind_distincts for x in (a_, b_)})
        paires = set()
        for i in ids:
            for j in ids:
                if i < j and j in k.comp_alias(i, False) and k.comp_alias(i, True) != k.comp_alias(j, True) and k.distincts_entre(i, j, True):
                    paires.add(frozenset((k.comp_alias(i, True), k.comp_alias(j, True))))
        couvertes = {frozenset((k.comp_alias(u, True), k.comp_alias(v, True))) for (u, v) in refutees}
        return {"paires_de_classes_en_conflit": len(paires), "paires_sans_arete_refutee": len(paires - couvertes),
                "declares": {",".join(sorted(p)): t for p, t in decl.items()},
                "refutees": {",".join(sorted(p)): t for p, t in classes.items()},
                "n_declares": len(decl), "n_refutees": len(classes),
                "ecart_declare_refute": sorted(map(sorted, set(decl) ^ set(classes))),
                "ecart_type": sorted(",".join(sorted(p)) for p in set(decl) & set(classes) if decl[p] != classes[p]),
                "n_isole": sum(1 for t in classes.values() if t == "direct"), "n_chemin": sum(1 for t in classes.values() if t == "chemin")}

    def classe_conflit(self, k, p):
        """§ 2.2 : direct isolé si, dans K privé de cette arête, la composante d'alias quelconques de U est la classe d'alias certains de U, et de même pour V."""
        u, v = p
        a_ret = frozenset((u, v))
        arcs = [(x, y) for (x, y) in k.ind_alias if frozenset((x, y)) != a_ret or not k.alias_non_certain_paire(x, y)]
        # les arêtes quelconques privées de (U, V) (si (U,V) est aussi portée certaine, elle n'est pas réfutée : jamais ici)
        arcs = [(x, y) for (x, y) in k.ind_alias if frozenset((x, y)) != a_ret]

        def comp(s, arcs_):
            c = {s}
            ch = True
            while ch:
                ch = False
                for (x, y) in arcs_:
                    if (x in c) != (y in c):
                        c |= {x, y}
                        ch = True
            return c
        certs = [(x, y) for (x, y) in arcs if not k.alias_non_certain_paire(x, y)]
        for s in (u, v):
            if comp(s, arcs) != comp(s, certs):
                return "chemin"
        return "direct"

    def f26(self, inst, a, v0, k, g, q):
        Q = self.Q
        cs = a["certifications"]

        def nb_noms(c):
            return sum(1 for _, t in c["selection"] if t.startswith("nom("))
        deux = [c for c in cs if nb_noms(c) >= 2]
        inc = [c for c in deux if c["incomplete"]]
        sans_cloture = not any(e["type"] == "exhaustif" and e["args"][0] == inst["LT"] and e["fondement"]["genre"] in ("attestee", "postulat") for e in inst["vue"])
        res = {"sans_cloture_certaine_LT": sans_cloture, "certifs": len(cs), "certifs_a_nom": sum(1 for c in cs if nb_noms(c) >= 1), "certifs_2_noms": len(deux), "incompletes": len(inc),
               "vraies_2_noms": sum(1 for c in deux if c["classe"] == "vraie"),
               "incompletudes_total_o1": a["incompletudes"],
               "statut": a["statut"], "statut_critere_a": a["statut_critere_a"],
               "critere_a_change": a["statut"] == "etablie_sous_hypotheses" and a["statut_critere_a"] == "etablie",
               "detail_deux_noms": [{"sigma": c["sigma"], "classe": c["classe"], "nulle": c["combinaison_nulle_existe"], "incomplete": c["incomplete"]} for c in deux],
               "incompletes_sur_postulat": 0, "postulats_nulle": []}
        # la combinaison nulle repose-t-elle sur une clôture postulée ? : les postulats de la preuve que choisit le critère A (simulé dans O1)
        if inc:
            vA = self.vue(g, k, q, inst["LT"], inst["LQ"], choix="deux_phases")
            ctxA = vA.ctx
            pA = {}
            for ((sel, sg, hyps), combi) in zip(vA.certifiables, vA.details):
                if not hyps:
                    sigma = dict(sg)
                    pA[sigma_cle(Q._sigma_dict(sg))] = sorted(Q.postulats_de_solution(ctxA, sel, sigma, combi), key=Q.ko)
            for c in inc:
                ps = pA.get(sigma_cle(c["sigma"]))
                res["postulats_nulle"].append({"sigma": c["sigma"], "postulats": ps})
                if ps:
                    res["incompletes_sur_postulat"] += 1
        return res

    def causes(self, inst, a, v0, k, g, q, cl_s):
        """S-4 : pour chaque certification `sous_hypotheses`, les causes de prudence : la nature de chaque hypothèse de la preuve rendue, et les INC dont le
        retrait la rend sans hypothèse (INC-6, INC-5, INC-4 dont B4)."""
        LT, LQ = inst["LT"], inst["LQ"]
        Q = self.Q
        res = {}
        sous = [c for c in a["certifications"] if c["classe"] == "sous_hypotheses"]
        if not sous:
            return res
        variantes = {}
        for nom, incs in (("INC-5", (1, 2, 3, 4, 6)), ("INC-4(B4)", (1, 2, 3, 5, 6))):
            v = self.vue(g, k, q, LT, LQ, inc=incs)
            variantes[nom] = {sigma_cle(Q._sigma_dict(sg)): Q._classe(h) for _, sg, h in v.certifiables}
        variantes["INC-6"] = cl_s
        for c in sous:
            sk = sigma_cle(c["sigma"])
            causes = set()
            for h in c["hypotheses"]:
                m = re.match(r"hyp\(([a-z_0-9]+)", h)
                causes.add("hyp:" + (m.group(1) if m else "?"))
            for nom, cl in variantes.items():
                if cl.get(sk) == "vraie":
                    causes.add(nom)
            res[json.dumps(list(sk))] = sorted(causes) or ["non_attribuee"]
        return res


RANG = {"inconnue": 0, "incomplet": 0, "ecartee": 1, "contradictoire": 1, "non_certifiee": 1, "etablie_sous_hypotheses": 2, "etablie": 3}


def lire_jsonl(p):
    with open(p, encoding="utf-8") as f:
        for ligne in f:
            if ligne.strip():
                yield json.loads(ligne)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--instances", required=True)
    ap.add_argument("--obs", required=True)
    ap.add_argument("--sortie", required=True)
    ap.add_argument("--depot", default="/tmp/wt-ca")
    a = ap.parse_args(argv)
    M = Mesure(Path(a.depot))
    obs = {o["instance"]: o for o in lire_jsonl(a.obs)}
    n = 0
    with open(a.sortie, "w", encoding="utf-8") as f:
        for inst in lire_jsonl(a.instances):
            r = M.instance(inst, obs[inst["instance"]])
            f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
            n += 1
    print(f"{a.instances} : {n} instances", file=sys.stderr)


if __name__ == "__main__":
    main()
