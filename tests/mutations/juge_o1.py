"""Campagne A, lot A5 : le JUGE de l'oracle O1 (et de ses mutants MO1 à MO5) sur les instances de KSA-2 (SPEC_CAMPAGNE_A.md, § 5.4, § 7 ligne A5).

    python3 tests/mutations/juge_o1.py --instances INSTANCES.jsonl --attendus ATTENDUS.jsonl [--sortie SORTIE.jsonl]
    ORACLE04_REPERTOIRE=<dossier contenant oracle_noyau.py et oracle_noyau_04.py, éventuellement muté> python3 ... (comme tests/test_oracle_campagne_a3.py)

Entrées : le fichier d'export des instances d'A2 (`ksa1/instances.jsonl`, format `KSA-export-1`, tests/plunit/donnees_campagne_a/FORMAT_EXPORT.md) et les
ATTENDUS d'A1 mis en texte par `tests/plunit/campagne_a/ksa_juge.pl --attendus`. Ce module n'écrit ni ne modifie aucun attendu : il compare ce que
l'oracle calcule à ce que le contrat a fixé. Le résultat de l'oracle ne devient jamais un attendu.

Pour chaque instance qui a un attendu, l'oracle O1 est exécuté sur le K de la couche I (marques -> `construire_k`, avec la table des clés exportée), le
graphe et la requête exportés, puis comparé à l'attendu : statut (ou erreur de K), hypothèses (une certification qui les porte exactement, ou `non_vides`),
postulats, et les détails que le noyau ne calcule pas (`incompletude`, `combinaison_nulle`, `existence_certification`) ; la source d'une réfutation
documentaire. Interrupteurs : `inc(sans_inc6)` -> `inc=(1,…,5)` ; `inc(inc6_arete)` -> `inc6="arete"`. Non jugés (dits, jamais silencieux) : `inc(inc6_couple)`
(INC-6^couple n'existe pas dans O1), une politique autre que `historique` (O1 n'a pas de politique de préférence ; G1 : elle ne change pas les atomes `nom`),
un K à fondement absent ou multiple (O1 ne représente pas ces fautes de K).

Verdict d'une instance : `ok` | `ko` (avec les écarts) | `non_juge` (avec la raison)."""
import argparse
import json
import os
import re
import sys
from pathlib import Path

_DEPOT = Path(__file__).resolve().parents[2]
_REP = os.environ.get("ORACLE04_REPERTOIRE") or str(_DEPOT / "tests" / "oracle")
sys.path.insert(0, _REP)
import oracle_noyau as O  # noqa: E402
import oracle_noyau_04 as Q  # noqa: E402


def _sans_espace(t: str) -> str:
    return re.sub(r"\s+", "", t)


# ------------------------------------------------------------------------------------------------------------------
# L'adaptateur : instance exportée -> (K04, graphe, requête)
# ------------------------------------------------------------------------------------------------------------------

def fait_vers_o1(f: dict):
    t, a = f["type"], f["args"]
    if t in ("designe", "alias", "distincts", "sens", "sous", "inclus"):
        return (t, *a)
    if t == "exhaustif":
        return ("exhaustif", ("designe", *a))
    if t == "exhaustif_sens":
        return ("exhaustif", ("sens", *a))
    raise ValueError(f"fait exporté inconnu : {f}")


def entrees_de(inst: dict):
    out = []
    for m in inst["faits"]:
        marque = m["marque"]
        if marque == "conflit_declare":
            continue
        if marque in ("sans_fondement", "multi_fondement"):
            return None
        fait = fait_vers_o1(m["fait"])
        out.append(("post", m["id"], fait) if marque == "post" else (marque, fait))
    return out


def graphe_de(inst: dict):
    faits = []
    for e in inst["graphe"]:
        t = e["t"]
        if t == "entite":
            faits.append(("entite", e["id"], e["type"], e["porteur"]))
        elif t == "nom":
            faits.append(("nom", e["id"], e["entite"], e["nom"], e["porteur"]))
        elif t == "neg":
            faits.append(("neg", e["cible"]))
        elif t == "distinct":
            faits.append(("distinct", e["a"], e["b"]))
        elif t in ("mod", "por", "enon"):
            faits.append((t, e["cible"], e["valeur"]))
        else:
            raise ValueError(f"élément de graphe inconnu : {e}")
    return Q.construire_graphe(faits)


def requete_de(r: dict):
    op = r["op"]
    if op in ("et", "ou"):
        return (op, [requete_de(x) for x in r["args"]])
    if op == "nom":
        return ("nom", r["x"], list(r["cles"]))
    if op in ("distincts", "meme"):
        return (op, r["x"], r["y"])
    if op == "type":
        return ("type", r["x"], r["type"])
    raise ValueError(f"requête inconnue : {r}")


def construire(inst: dict):
    entrees = entrees_de(inst)
    if entrees is None:
        return None
    k = Q.construire_k(entrees, inst["mode"], inst["instance"], cles=dict(inst.get("cles") or {}))
    return k, graphe_de(inst), requete_de(inst["requete"])


# ------------------------------------------------------------------------------------------------------------------
# Les observations d'O1
# ------------------------------------------------------------------------------------------------------------------

def hyp_texte(h) -> str:
    nature, contenu = h[1], h[2]
    if isinstance(contenu, tuple) and contenu and contenu[0] == "connaissance":
        contenu = contenu[1]                        # la provenance n'est pas comparée (comme dans le juge du noyau)
    return _sans_espace(f"{nature}-{Q.pl(contenu)}")


def observer(inst: dict, k, g, q) -> dict:
    """{'statut', 'certifs': [(hyps_normalisees, ...)], 'analyse'?} ; 'erreur' si K invalide."""
    LT, LQ, inc = inst["LT"], inst["LQ"], inst["inc"]
    try:
        if inc is None:
            a = Q.analyser(g, k, q, LT, LQ)
            if "erreur" in a:
                return {"erreur": a}
            v = Q.vue(g, k, q, LT, LQ, tranche=2)
            return {"statut": v.statut, "certifs": [sorted({hyp_texte(h) for h in hy}) for _, _, hy in v.certifiables], "analyse": a}
        kw = {"inc": (1, 2, 3, 4, 5)} if inc == "sans_inc6" else {"inc6": "arete"}
        v = Q.vue(g, k, q, LT, LQ, tranche=2, **kw)
        return {"statut": v.statut, "certifs": [sorted({hyp_texte(h) for h in hy}) for _, _, hy in v.certifiables]}
    except Q.KInvalide:
        t = Q.temoin_k_invalide(k)
        return {"erreur": {"erreur": "k_invalide", "temoin": Q.pl(t[1])}}


def ecarts(att: dict, obs: dict) -> list:
    ecs = []
    st = att["statut"]
    if isinstance(st, dict):                                     # erreur attendue
        e = obs.get("erreur")
        if e is None:
            return [f"aucune_erreur(attendue={st['erreur']})"]
        obtenu = _sans_espace(f"k_invalide({e['temoin']})") if e.get("erreur") == "k_invalide" else e.get("erreur")
        if obtenu != _sans_espace(st["erreur"]):
            ecs.append(f"erreur(attendue={st['erreur']},obtenue={obtenu})")
        return ecs
    if "erreur" in obs:
        return [f"erreur_non_prevue({obs['erreur']})"]
    if obs["statut"] != st:
        ecs.append(f"statut(attendu={st},obtenu={obs['statut']})")
        return ecs
    hy = att["hypotheses"]
    if hy == "non_vides":
        if not any(c for c in obs["certifs"]):
            ecs.append("hypotheses(attendues=non_vides,obtenues=aucune)")
    elif hy != "sans_objet":
        attendu = sorted({_sans_espace(x) for x in hy})
        if attendu not in obs["certifs"]:
            ecs.append(f"hypotheses(attendues={attendu},obtenues={obs['certifs']})")
    a = obs.get("analyse")
    po = att["postulats"]
    if po != "sans_objet" and a is not None and sorted(po) != sorted(a["postulats"]):
        ecs.append(f"postulats(attendus={sorted(po)},obtenus={a['postulats']})")
    for d in att["details"]:
        e = detail(d, a)
        if e:
            ecs.append(e)
    return ecs


def detail(d: str, a):
    """Un détail de l'attendu, jugé sur l'analyse d'O1 (instances sans interrupteur seulement)."""
    if a is None:
        return f"detail_non_calculable({d})"
    certifs = a.get("certifications", [])
    m = re.fullmatch(r"incompletude\((\d+)\)", d)
    if m:
        return None if a["incompletudes"] == int(m.group(1)) else f"{d}(obtenu={a['incompletudes']})"
    if d == "combinaison_nulle(existe)":
        return None if any(c["combinaison_nulle_existe"] for c in certifs) else f"{d}(obtenu=absente)"
    if d == "combinaison_nulle(absente)":
        return None if certifs and not any(c["combinaison_nulle_existe"] for c in certifs) else f"{d}(obtenu={'existe' if certifs else 'aucune_certification'})"
    m = re.fullmatch(r"combinaison_nulle\(existe,postulats_non_vides_inclus_dans\(\[(.*)\]\)\)", d)
    if m:
        lim = set(m.group(1).split(","))
        ok = any(c["combinaison_nulle_existe"] and c["postulats"] and set(c["postulats"]) <= lim for c in certifs)
        return None if ok else f"{d}(obtenu={[c['postulats'] for c in certifs]})"
    if d == "existence_certification(oui)":
        return None if certifs else f"{d}(obtenu=aucune)"
    m = re.fullmatch(r"refutation\(documentaire\((.*)\)\)", d)
    if m:
        src = m.group(1)
        srcs = {r.get("source") for rf in a.get("refutations", []) for r in rf["raisons"] if r["nature"] == "documentaire"}
        return None if src in srcs else f"{d}(obtenu={sorted(s for s in srcs if s)})"
    return f"detail_inconnu({d})"


def juger(inst: dict, att: dict) -> dict:
    base = {"instance": inst["instance"], "cas": inst["id"], "mode": inst["mode"]}
    if not att.get("attendu"):
        return dict(base, verdict="non_juge", raisons=[att.get("raison", "aucun_attendu")])
    if inst["inc"] == "inc6_couple":
        return dict(base, verdict="non_juge", raisons=["inc6_couple_absent_d_O1"])
    if inst["politique"] != "historique":
        return dict(base, verdict="non_juge", raisons=[f"politique_absente_d_O1({inst['politique']})"])
    try:
        c = construire(inst)
    except Exception as e:                                       # un cas hors du contrat d'O1 : dit, jamais avalé
        return dict(base, verdict="ko", raisons=[f"construction_impossible({type(e).__name__}: {e})"])
    if c is None:
        return dict(base, verdict="non_juge", raisons=["k_invalide_hors_oracle(fondement_absent_ou_multiple)"])
    try:
        obs = observer(inst, *c)
        ecs = ecarts(att, obs)
    except Exception as e:
        return dict(base, verdict="ko", raisons=[f"exception_oracle({type(e).__name__}: {e})"])
    return dict(base, verdict="ko" if ecs else "ok", raisons=ecs)


def lire_jsonl(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(ligne) for ligne in f if ligne.strip()]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--instances", required=True)
    ap.add_argument("--attendus", required=True)
    ap.add_argument("--sortie")
    a = ap.parse_args(argv)
    insts = lire_jsonl(a.instances)
    atts = {x["instance"]: x for x in lire_jsonl(a.attendus)}
    res = [juger(i, atts[i["instance"]]) for i in insts]
    out = "\n".join(json.dumps(r, ensure_ascii=False, sort_keys=True) for r in res) + "\n"
    if a.sortie:
        Path(a.sortie).write_text(out, encoding="utf-8")
    else:
        sys.stdout.write(out)
    from collections import Counter
    c = Counter(r["verdict"] for r in res)
    print("juge_o1 :", dict(c), file=sys.stderr)


if __name__ == "__main__":
    main()
