"""Classe par cause les liens « sens de meilleur rang à coût égal non retenu » de la passe codage_R_complet (470 liens fr, 97 liens en), d'après le rejeu de diag_rang.pl.

    python3 -I analyse_diag_rang.py CODAGE_R_DIR SORTIE.json DIAG_JSONL [DIAG_JSONL_DE_REPRISE ...]

Un fichier de reprise remplace, texte par texte, les enregistrements des fichiers précédents (rejeu avec l'analyse du lot complet de la langue, voir diag_rang.pl).

Python (stdlib seulement) : outil de mesure hors du moteur ; il apparie les liens de la passe (lib_mesure.py, même critère que analyse_codage.py : tie_info) aux instances rejouées
(texte, occurrence, catégorie, mot, type, sens témoin) et compte. Un lien est « classé » quand son instance a été rejouée ; sinon `non_rejoue` (écart déclaré)."""
import collections, json, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_mesure as L

dR, sortie, *fdiags = sys.argv[1:]
alts = L.lire_alternatives(os.path.join(dR, "alternatives.jsonl"))


def cle(r):
    return (1, 0) if r is None else (0, r)


# les liens de la passe (analyse_codage.py, tie_info) : un lien = (code, preuve, appui)
liens = []
for x in L.lire_jsonl(os.path.join(dR, "codage.jsonl")):
    if "comptes" not in x["v"]:
        continue
    for code in x["conditionnels"]:
        for ip, p in enumerate(code["ps"]):
            for j in p["j"]:
                a = alts.get(j["c"])
                if not a or not isinstance(a["alts"], list):
                    continue
                me = [y for y in a["alts"] if y["s0"] == j["s0"]]
                if me and any(y["nh"] == me[0]["nh"] and cle(y["r"]) < cle(me[0]["r"]) for y in a["alts"]):
                    liens.append({"texte": [x["langue"], x["k"], x["g"]], "code": code["n"], "preuve": ip, "o": j["o"], "cat": a["cat"], "w": a["w"], "t": a["t"], "s0": j["s0"],
                                  "kind": j["k"], "r": j.get("r")})

par_texte = {}
for fd in fdiags:
    nouveaux = collections.defaultdict(list)
    for l in L.lire_jsonl(fd):
        nouveaux[tuple(l["texte"])].append(l)
    par_texte.update(nouveaux)          # un fichier de reprise remplace les textes qu'il rejoue
diag = collections.defaultdict(list)
for t, ls in par_texte.items():
    for l in ls:
        diag[(t, l["o"], l["cat"], l["w"], l["t"], str(l["s0"]))].append(l)


def famille(c):
    return re.sub(r"\(.*", "", c)


def detail(c):
    m = re.match(r"b_incompatibilite\((\w+)\)", c)
    if m:
        return "b_incompatibilite : " + m[1]
    m = re.match(r"a_non_extensible\(bloque\(atome_suivant\((\d+)\),(\w+),\[(.*)\]\)\)", c)
    if m:
        return "a_non_extensible : bloqué par l'atome suivant (%s) avec %s" % (m[2], m[3])
    if c.startswith("a_non_extensible"):
        return "a_non_extensible : " + c[len("a_non_extensible("):-1]
    return c


par = collections.defaultdict(collections.Counter)
par_detail = collections.defaultdict(collections.Counter)
exemples = collections.defaultdict(list)
non_rejoues = collections.defaultdict(list)
multi = collections.Counter()
for l in liens:
    lg = l["texte"][0]
    rs = diag.get((tuple(l["texte"]), l["o"], l["cat"], l["w"], l["t"], str(l["s0"])))
    if not rs:
        par[lg]["non_rejoue"] += 1
        non_rejoues[lg].append(l)
        continue
    causes = sorted({famille(r["cause"]) for r in rs})
    if len(causes) > 1:
        multi[lg] += 1
    # cause du lien : l'une des causes rejouées, la plus « grave » d'abord (e > d > c > a > b), les autres sont gardées dans `toutes_les_causes`
    ordre = ["e_defaut", "indetermine", "d_cle_mesure", "c_cout_different", "c_non_candidat", "a_non_extensible", "b_incompatibilite"]
    c = min(causes, key=lambda z: ordre.index(z) if z in ordre else -1)
    r = next(r for r in rs if famille(r["cause"]) == c)
    par[lg][c] += 1
    par_detail[lg][detail(r["cause"])] += 1
    if len(exemples[(lg, c)]) < 6:
        exemples[(lg, c)].append({"lien": l, "rejeu": {k: r[k] for k in ("atome", "atomes", "position", "rang", "nh", "l_choisi", "meilleur_s0", "meilleur_rang", "cause", "toutes")},
                                  "toutes_les_causes_de_l_instance": causes})
out = {"passe": dR, "liens_par_langue": {lg: sum(1 for l in liens if l["texte"][0] == lg) for lg in ("fr", "en")},
       "causes": {lg: dict(par[lg]) for lg in ("fr", "en")}, "causes_detaillees": {lg: dict(par_detail[lg]) for lg in ("fr", "en")},
       "liens_dont_l_instance_a_plusieurs_causes_selon_l_appel": dict(multi),
       "instances_rejouees_distinctes": len(diag), "enregistrements_de_rejeu": sum(len(v) for v in diag.values()),
       "exemples": {"%s/%s" % k: v for k, v in sorted(exemples.items())},
       "non_rejoues": {lg: v[:10] for lg, v in non_rejoues.items()}}
json.dump(out, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps({k: out[k] for k in ("liens_par_langue", "causes", "causes_detaillees", "liens_dont_l_instance_a_plusieurs_causes_selon_l_appel")}, ensure_ascii=False, indent=1))
