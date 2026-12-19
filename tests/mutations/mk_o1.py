"""Campagne A, lot A5 : les clauses des mutations de K (SPEC_CAMPAGNE_A.md, § 5.1) que seul l'oracle O1 peut juger (recherche exhaustive d'une combinaison sans hypothèse,
INC-5 par couple) : MK6 (ii) et (iv) et MK4 (aucune incomplétude F-26 sans clôture certaine, F26-P1).

    python3 tests/mutations/mk_o1.py --instances FICHIER.jsonl [--sortie F.jsonl]

`FICHIER.jsonl` : le format d'export d'A2 (ksa1/instances.jsonl ou generes/<famille>_<graine>.jsonl). Les sites sont calculés sur les marques exportées, jamais sur une
sortie d'oracle. Pour chaque instance valide :
  MK6  pour chaque `distincts` certain (U, V) qui n'est pas déjà relié par un alias, K' = K + `alias(U, V)` proposé, s'il est en conflit direct ISOLÉ (§ 2.2) :
       (ii) toute substitution qui a, sous K', une combinaison sans hypothèse (recherche exhaustive) en a une sous K ;
       (iv) INC-5 donne le même verdict de compatibilité pour tout couple d'identifiants de K sous K et sous K' (`alias_quelconque` et `distincts_entre` : B5) ;
  MK4  K sans aucune clôture certaine de la langue du texte (F26-P1) : aucune certification n'est incomplète (incompletudes == 0).
Verdict : conforme | violation (avec la raison)."""
import argparse
import itertools
import json
import os
import sys
from pathlib import Path

_DEPOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import juge_o1 as J  # noqa: E402  (met oracle_noyau / oracle_noyau_04 sur le chemin : ORACLE04_REPERTOIRE ou tests/oracle)

Q = J.Q


def certaine(m):
    return m["marque"] in ("att", "post")


def alias_pairs(faits, cert):
    return [tuple(m["fait"]["args"]) for m in faits
            if m["marque"] in ("att", "post", "prop", "cont") and m["fait"]["type"] == "alias" and (certaine(m) or not cert)]


def classe(faits, i, cert):
    ps = alias_pairs(faits, cert)
    vus, file = {i}, [i]
    while file:
        x = file.pop()
        for a, b in ps:
            for y in ((b,) if a == x else (a,) if b == x else ()):
                if y not in vus:
                    vus.add(y)
                    file.append(y)
    return vus


def distincts_certains(faits):
    return [tuple(m["fait"]["args"][:2]) for m in faits if certaine(m) and m["fait"]["type"] == "distincts"]


def separe(faits, xs, ys):
    return any((a in xs and b in ys) or (b in xs and a in ys) for a, b in distincts_certains(faits))


def conflit_isole(faits_avec, u, v):
    """§ 2.2 : dans K privé de l'arête (u, v), la composante d'alias quelconques de u est sa classe d'alias certains, de même pour v."""
    sans = [m for m in faits_avec if not (m["marque"] == "prop" and m["fait"]["type"] == "alias" and m["ref"] == "r_mk6")]
    return (classe(sans, u, True) == classe(sans, u, False) and classe(sans, v, True) == classe(sans, v, False)
            and separe(sans, classe(sans, u, True), classe(sans, v, True)))


def inst_avec(inst, faits):
    d = dict(inst)
    d["faits"] = faits
    return d


def nouveau_fait(u, v):
    return {"marque": "prop", "fait": {"type": "alias", "args": [u, v]}, "ref": "r_mk6",
            "fondement": {"genre": "hypothese", "nature": "connaissance_non_attestee"}}


def certifs_nulles(analyse):
    """{σ (texte) : une certification de σ a une combinaison nulle}"""
    out = {}
    for c in analyse.get("certifications", []):
        k = json.dumps(c["sigma"], sort_keys=True)
        out[k] = out.get(k, False) or c["combinaison_nulle_existe"]
    return out


def verdict_inc5(k):
    ids = sorted({x for ps in (k.ind_alias, k.ind_distincts) for p in ps for x in p[:2]} | {i for (_, _, i) in k.ind_designe})
    return {(i, j): (k.alias_quelconque(i, j) and not k.distincts_entre(i, j, True)) for i, j in itertools.product(ids, ids)}


def mk6(inst):
    faits = inst["faits"]
    ds = sorted({tuple(sorted(p)) for p in distincts_certains(faits) if p[0] != p[1]})
    res = []
    for u, v in ds:
        if any(set(p) == {u, v} for p in alias_pairs(faits, False)):
            continue
        f2 = faits + [nouveau_fait(u, v)]
        if not conflit_isole(f2, u, v):
            continue
        base = J.construire(inst)
        if base is None:
            continue
        k, g, q = base
        try:
            k2, _, _ = J.construire(inst_avec(inst, f2))
            a, a2 = Q.analyser(g, k, q, inst["LT"], inst["LQ"]), Q.analyser(g, k2, q, inst["LT"], inst["LQ"])
        except Q.KInvalide:
            res.append(("mk6", f"{u}~{v}", "violation", ["K' invalide (un alias proposé ne doit pas violer INV-K5)"]))
            continue
        if "erreur" in a or "erreur" in a2:
            continue
        raisons = []
        n, n2 = certifs_nulles(a), certifs_nulles(a2)
        for s, nul in n2.items():
            if nul and not n.get(s, False):
                raisons.append(f"(ii) sigma={s} : combinaison nulle sous K', aucune sous K")
        v1, v2 = verdict_inc5(k), verdict_inc5(k2)
        raisons += [f"(iv) INC-5 change pour le couple {p}" for p in sorted(v1) if v1[p] != v2[p]]
        res.append(("mk6", f"{u}~{v}", "violation" if raisons else "conforme", raisons))
    return res


def mk4_f26(inst):
    """F26-P1 : sans clôture certaine de la langue du texte, aucune certification n'est incomplète."""
    LT = inst["LT"]
    faits = [m for m in inst["faits"]
             if not (certaine(m) and m["fait"]["type"] == "exhaustif" and m["fait"]["args"][0] == LT)]
    try:
        c = J.construire(inst_avec(inst, faits))
        if c is None:
            return []
        k, g, q = c
        a = Q.analyser(g, k, q, LT, inst["LQ"])
    except Q.KInvalide:
        return []
    if "erreur" in a:
        return []
    return [("mk4_f26p1", "retrait de toutes les clôtures certaines de LT", "violation" if a["incompletudes"] else "conforme",
             [f"incompletudes={a['incompletudes']}"] if a["incompletudes"] else [])]


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--instances", required=True)
    ap.add_argument("--sortie")
    a = ap.parse_args(argv)
    out = []
    for ligne in Path(a.instances).read_text(encoding="utf-8").splitlines():
        if not ligne.strip():
            continue
        inst = json.loads(ligne)
        if inst.get("erreur_prevue") or inst.get("inc") not in (None,) or inst.get("politique") != "historique":
            continue
        if any(m["marque"] in ("sans_fondement", "multi_fondement") for m in inst["faits"]):
            continue
        try:
            for op, site, verdict, raisons in mk6(inst) + mk4_f26(inst):
                out.append({"op": op, "instance": inst["instance"], "site": site, "verdict": verdict, "raisons": raisons})
        except Exception as e:                                   # un cas hors du contrat d'O1 : dit, jamais avalé
            out.append({"op": "mk6", "instance": inst["instance"], "site": "?", "verdict": "violation",
                        "raisons": [f"exception_oracle({type(e).__name__}: {e})"]})
    texte = "\n".join(json.dumps(x, ensure_ascii=False, sort_keys=True) for x in out) + "\n"
    if a.sortie:
        Path(a.sortie).write_text(texte, encoding="utf-8")
    from collections import Counter
    print("mk_o1 :", dict(Counter((x["op"], x["verdict"]) for x in out)), file=sys.stderr)


if __name__ == "__main__":
    main()
