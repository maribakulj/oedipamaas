"""Analyse des passes de la COMMANDE PUBLIQUE aux réglages de production (budget 300 000, délai 30 000 ms) : M1 (a)(b), M2, M3, M4, M5, M6.
Historique contre rang_traduction_cumule, sur les 600 documents de docs_production.jsonl. Python, stdlib seulement.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de MESURE hors du moteur, qui lit les sorties JSONL de la commande publique comme des fichiers
(aucune règle du noyau n'est refaite) ; les règles RG1 à RG4 sont celles de l'étude etude_hypotheses_kic (lib_mesure.py).

    python3 -I analyse_commande.py H(.jsonl[.gz] | DOSSIER_DE_LOTS) R(.jsonl[.gz] | DOSSIER_DE_LOTS) INDEX/rangs_sens.pl FICHES.json SORTIE.json

La commande ne rend pas les rangs : le rang d'un sens témoin est relu ici dans l'index (rangs_sens.pl), sous la clé (langue, catégorie, clé de K, nœud) ; la clé de K est
approchée par le pliage de casse de la fonction cles_du_lemme/2 (Python : casefold ; `_` et `-` lus comme des espaces) : une approximation, déclarée (champ « rang_non_resolu »).
Les preuves sont lues dans le terme Prolog `preuve(...)` (analyseur de termes ci-dessous) : Sigma (4e argument) identifie la solution, les justifications donnent
l'occurrence, le mot et le sens témoin S0 (premier élément du chemin, ou S0 de la couverture).
Unité de comparaison : (document, notation, Sigma). Un document `delai_depasse` (erreur sans codes), incomplet, ou à vérification sautée est classé par cause ; son statut de code
n'est jamais compté comme un changement de statut « à calcul complet » : sous délai, rien n'est garanti (docs/POLITIQUE_PREFERENCE.md, § 13)."""
import collections, json, os, re, sys, unicodedata

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_mesure as L

fH, fR, indexpl, fiches, sortie = sys.argv[1:6]
LANGUES = ("fr", "en")
GENRES = ("positif", "negatif", "indetermine")
CONCLUS = ("etabli", "conditionnel")


# ---- un analyseur de termes Prolog minimal ----------------------------------------------------------------------------------------------
TOK = re.compile(r"\s*(?:('(?:[^'\\]|\\.|'')*')|(\"(?:[^\"\\]|\\.)*\")|(-?\d+(?:\.\d+)?)|([^\W\d]\w*)|(\(|\)|\[|\]|,|\||-))")


def tokens(s):
    i, out = 0, []
    while i < len(s):
        m = TOK.match(s, i)
        if not m:
            if s[i:].strip() == "":
                break
            raise ValueError("terme illisible en %d : %r" % (i, s[i:i + 40]))
        q, ch, num, at, p = m.groups()
        if q is not None:
            out.append(("a", q[1:-1].replace("\\'", "'").replace("''", "'")))
        elif ch is not None:
            out.append(("a", ch[1:-1]))
        elif num is not None:
            out.append(("n", num))
        elif at is not None:
            out.append(("a", at))
        else:
            out.append(("p", p))
        i = m.end()
    return out


class Parseur:
    def __init__(self, s):
        self.t, self.i = tokens(s), 0

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else (None, None)

    def eat(self, v=None):
        x = self.t[self.i]
        self.i += 1
        if v is not None and x[1] != v:
            raise ValueError("attendu %r, lu %r" % (v, x))
        return x

    def terme(self):
        g = self.primaire()
        while self.peek() == ("p", "-"):
            self.eat()
            g = ("-", g, self.primaire())
        return g

    def primaire(self):
        k, v = self.eat()
        if k == "p" and v == "[":
            xs = []
            if self.peek() == ("p", "]"):
                self.eat()
                return xs
            while True:
                xs.append(self.terme())
                if self.peek() == ("p", ","):
                    self.eat()
                elif self.peek() == ("p", "|"):
                    self.eat()
                    self.terme()
                    self.eat("]")
                    return xs
                else:
                    self.eat("]")
                    return xs
        if k in ("a", "n"):
            if self.peek() == ("p", "("):
                self.eat()
                args = [self.terme()]
                while self.peek() == ("p", ","):
                    self.eat()
                    args.append(self.terme())
                self.eat(")")
                return (v, *args)
            return v
        raise ValueError("terme mal formé : %r" % ((k, v),))


def parse(s):
    return Parseur(s).terme()


def txt(t):
    """un terme parsé -> texte canonique (clé de comparaison)."""
    if isinstance(t, list):
        return "[" + ",".join(txt(x) for x in t) + "]"
    if isinstance(t, tuple):
        if t[0] == "-" and len(t) == 3:
            return txt(t[1]) + "-" + txt(t[2])
        return t[0] + "(" + ",".join(txt(x) for x in t[1:]) + ")"
    return str(t)


CAT = {"type": "n", "genre": "n", "evenement": "v", "propriete": "a", "relation": "r"}


def lire_preuve(p):
    """{sigma, liens[{o, w, s0, cat, k, a}], nh, natures} d'une preuve de la commande."""
    t = parse(p["terme"])
    assert t[0] == "preuve" and len(t) == 7, "preuve/6 attendue"
    sigma = txt(t[4])
    liens = []
    for j in t[5]:
        _, c, atome, appui = j
        if not (isinstance(appui, tuple) and appui[0] == "appui"):
            continue
        _, o, e, x, lien = appui
        if not isinstance(lien, tuple) or lien[0] not in ("chemin", "couverture") or not isinstance(atome, tuple) or atome[0] not in CAT:
            continue
        w = lien[1]
        if lien[0] == "chemin":
            s0 = lien[2][0] if lien[2] else None
        else:
            s0 = lien[2]
        liens.append({"o": txt(o), "w": txt(w), "s0": txt(s0), "cat": CAT[atome[0]], "k": lien[0], "a": txt(atome)})
    nat = collections.Counter(h.get("nature") for h in p.get("hypotheses", []))
    return {"sigma": sigma, "liens": liens, "nh": len(p.get("hypotheses", [])), "natures": dict(nat)}


# ---- l'index des rangs (relu du fichier) ------------------------------------------------------------------------------------------------
RE_RANG = re.compile(r"^rang_sens\((fr|en), (n|v|a|r), (.+), (\d+), (\d+), (lemme|trad\(.*\))\)\.$")
RANG = {}
with open(indexpl, encoding="utf-8") as f:
    for l in f:
        m = RE_RANG.match(l.rstrip("\n"))
        if m:
            la, cat, mot, nd, r, _ = m.groups()
            if mot.startswith("'") and mot.endswith("'"):
                mot = mot[1:-1].replace("\\'", "'").replace("''", "'")
            RANG[(la, cat, mot, nd)] = int(r)


def cles_du_lemme(w):
    def plie(x):
        return " ".join(unicodedata.normalize("NFC", unicodedata.normalize("NFC", x).casefold()).split())
    return sorted({plie(w), plie(w.replace("_", " ")), plie(w.replace("-", " "))})


def rang_et_cle(la, cat, w, s0):
    """(rang, clé) : le plus petit rang parmi les clés du lemme qui en portent un (None, première clé) sinon."""
    cs = cles_du_lemme(w)
    rs = [(RANG[(la, cat, c, s0)], c) for c in cs if (la, cat, c, s0) in RANG]
    return min(rs) if rs else (None, cs[0])


classeur = L.Classeur()


def classes_lien(la, j):
    r, km = rang_et_cle(la, j["cat"], j["w"], j["s0"])
    return r, classeur.classes(la, j["cat"], km, j["w"], j["s0"])


# ---- les documents ----------------------------------------------------------------------------------------------------------------------
def etat(d):
    """la cause qui rend un document « non complet » : delai_depasse (erreur, aucun code) ; non_verifie (verification sautee) ; incomplet (raisonnement interrompu) ; complet."""
    if d.get("erreur"):
        return "delai_depasse" if "delai" in json.dumps(d["erreur"]).lower() else "erreur"
    i = d.get("interruption")
    if i:
        return "non_verifie" if i.get("phase") == "verification" else "incomplet"
    return "complet" if d.get("complet", True) else "incomplet"


def charger(f):
    """f : un fichier JSONL de la commande, ou un DOSSIER de lots lot_K.jsonl (+ lot_K.manifeste.json) : les documents de tous les lots, les manifestes en liste."""
    fichiers = sorted((os.path.join(f, x) for x in os.listdir(f) if re.fullmatch(r"lot_\d+\.jsonl(\.gz)?", x)), key=lambda x: int(re.search(r"lot_(\d+)", x)[1])) if os.path.isdir(f) else [f]
    docs, mans = {}, []
    for fi in fichiers:
        for d in L.lire_jsonl(fi):
            assert d["document"] not in docs, ("document en double", d["document"])
            docs[d["document"]] = d
        man = fi.replace(".jsonl.gz", "").replace(".jsonl", "") + ".manifeste.json"
        mans.append(json.load(open(man, encoding="utf-8")) if os.path.exists(man) else None)
    return docs, mans


H, manH = charger(fH)
R, manR = charger(fR)
assert set(H) == set(R), "les deux passes n'ont pas les mêmes documents"


def langue(id_):
    return id_.split("-")[0]


def genre(id_):
    return id_.split("-")[2]


def kfiche(id_):
    return int(id_.split("-")[1])


fiche_notation = {int(f["k"]): f["notation"] for f in json.load(open(fiches, encoding="utf-8"))}


def statuts(d):
    return {c["notation"]: c["satisfaction"]["statut"] for c in d.get("codes", [])}


def resume_man(mans):
    ms = [m for m in mans if m]
    return {"lots": len(mans), "manifestes_lus": len(ms), "documents": sum(m["documents"] for m in ms), "erreurs": sum(m["erreurs"] for m in ms), "incomplets": sum(m["incomplets"] for m in ms),
            "duree_s_par_lot": [round(m["duree_s"], 1) for m in ms], "duree_s_somme": round(sum(m["duree_s"] for m in ms), 1),
            "chargement_ms_par_lot": [m["couts_ms"]["chargement"] for m in ms],
            "preference": sorted({json.dumps(m["versions"].get("preference", {}).get("politique")) for m in ms}), "reglages": [m["versions"].get("reglages") for m in ms][:1],
            "sha256_sortie": [m["sha256_sortie"] for m in ms]}


out = {"passes": {"H": {"fichier": fH, "manifestes": resume_man(manH)}, "R": {"fichier": fR, "manifestes": resume_man(manR)}}, "documents": len(H)}

# ------------------------------------------------------------------------------------------------------------------------ M2
m2 = {}
for lg in LANGUES:
    ids = sorted(i for i in H if langue(i) == lg)
    etats = collections.Counter((etat(H[i]), etat(R[i])) for i in ids)
    chg = {"complet_dans_les_deux": [], "cause_non_complet": collections.defaultdict(list)}
    n_cmp = 0
    for i in ids:
        sh, sr = statuts(H[i]), statuts(R[i])
        diff = {n: [sh.get(n, "absent"), sr.get(n, "absent")] for n in set(sh) | set(sr) if sh.get(n) != sr.get(n)}
        eh, er = etat(H[i]), etat(R[i])
        if eh == "complet" and er == "complet":
            n_cmp += len(sh)
            if diff:
                chg["complet_dans_les_deux"].append({"document": i, "codes": diff})
        elif diff or eh != er:
            cause = "H:%s/R:%s" % (eh, er)
            chg["cause_non_complet"][cause].append({"document": i, "codes_en_difference": diff})
    m2[lg] = {"documents": len(ids), "etats_H_R": {"%s/%s" % k: v for k, v in sorted(etats.items())},
              "codes_compares_documents_complets_dans_les_deux": n_cmp,
              "changements_de_statut_documents_complets_dans_les_deux": chg["complet_dans_les_deux"],
              "nb_changements_de_statut_documents_complets_dans_les_deux": sum(len(x["codes"]) for x in chg["complet_dans_les_deux"]),
              "documents_non_complets_dans_au_moins_une_passe_par_cause": {k: {"documents": len(v), "nb_codes_en_difference": sum(len(x["codes_en_difference"]) for x in v),
                                                                                  "liste": v} for k, v in sorted(chg["cause_non_complet"].items())},
              "documents_incomplets_ou_en_erreur_H": [i for i in ids if etat(H[i]) != "complet"],
              "documents_incomplets_ou_en_erreur_R": [i for i in ids if etat(R[i]) != "complet"]}
out["M2"] = m2


# ------------------------------------------------------------------------------------------------------------------------ M4
def m4(docs, lg):
    res = {}
    for g in GENRES:
        ids = [i for i in docs if langue(i) == lg and genre(i) == g and etat(docs[i]) == "complet"]
        concl = [sum(1 for c in docs[i]["codes"] if c["satisfaction"]["statut"] in CONCLUS) for i in ids]
        vis = [fiche_notation[kfiche(i)] for i in ids]
        stv = [statuts(docs[i]).get(n, "absent") for i, n in zip(ids, vis)]
        res[g] = {"documents_complets": len(ids), "codes_conclus": L.stats_liste(concl), "notation_visee_conclue": sum(1 for s in stv if s in CONCLUS),
                  "statut_de_la_visee": dict(collections.Counter(stv)),
                  "codes_par_statut": dict(collections.Counter(c["satisfaction"]["statut"] for i in ids for c in docs[i]["codes"]))}
    res["codes_conclus_tous_documents"] = sum(res[g]["codes_conclus"].get("somme") or 0 for g in GENRES)
    return res


out["M4"] = {lg: {"H": m4(H, lg), "R": m4(R, lg)} for lg in LANGUES}
vis = {}
for lg in LANGUES:
    ids = [i for i in H if langue(i) == lg and genre(i) == "positif" and etat(H[i]) == "complet" and etat(R[i]) == "complet"]
    h = [i for i in ids if statuts(H[i]).get(fiche_notation[kfiche(i)]) in CONCLUS]
    vis[lg] = {"positifs_complets_dans_les_deux": len(ids), "visee_conclue_H": len(h),
               "dont_conclue_aussi_dans_R": sum(1 for i in h if statuts(R[i]).get(fiche_notation[kfiche(i)]) in CONCLUS)}
out["M4_visees_conservees"] = vis
out["M4_note"] = ("(i) la qualité des preuves sélectionnées (M1, M3) est ce que la politique vise ; (ii) la pertinence des codes est ce qu'elle ne change pas par construction "
                  "(proposition 3). Un écart de (ii) sous délai vient d'un effet opérationnel (M2, M5) et est expliqué par cause ; il n'est jamais présenté comme un effet de la politique.")

# ------------------------------------------------------------------------------------------------------------------------ M1, M3
# solutions : (doc, notation) -> {sigma -> [preuve lue]} ; les documents complets dans les deux passes SEULEMENT (sinon la comparaison dépend du temps)
erreurs_lecture = []


def solutions(d):
    res = {}
    for c in d["codes"]:
        for p in c["satisfaction"].get("preuves", []):
            try:
                pl = lire_preuve(p)
            except Exception as e:  # une preuve illisible est un ECART déclaré, jamais ignoré en silence
                erreurs_lecture.append({"document": d["document"], "notation": c["notation"], "erreur": str(e)[:200]})
                continue
            res.setdefault(c["notation"], []).append(pl)
    return res


def m1_m3(lg, kinds=("chemin",)):
    ids = [i for i in sorted(H) if langue(i) == lg and etat(H[i]) == "complet" and etat(R[i]) == "complet"]
    cpt = {w: {r: collections.Counter() for r in L.REGLES} for w in "HR"}
    m3 = collections.Counter()
    dnh, ch_sens = collections.Counter(), collections.Counter()
    nat = collections.Counter()
    non_app = []
    sans_rang = {"H": 0, "R": 0}
    rang_non_resolu = 0
    n_liens_chemin = {"H": 0, "R": 0}
    exemples = []
    for i in ids:
        sH, sR = solutions(H[i]), solutions(R[i])
        for n in sorted(set(sH) | set(sR)):
            ph, pr = sH.get(n, []), sR.get(n, [])
            dh, dr = collections.defaultdict(list), collections.defaultdict(list)
            for p in ph:
                dh[p["sigma"]].append(p)
            for p in pr:
                dr[p["sigma"]].append(p)
            if sorted(dh) != sorted(dr) or any(len(dh[s]) != len(dr[s]) for s in dh):
                non_app.append({"document": i, "notation": n, "solutions_H": len(ph), "solutions_R": len(pr)})
            for w, dd in (("H", dh), ("R", dr)):
                for s, ps in dd.items():
                    for pi, p in enumerate(ps):
                        # M1 sur les sens `chemin`, un par (occurrence, S0)
                        vus, cl = set(), []
                        for j in p["liens"]:
                            if j["k"] not in kinds or (j["o"], j["s0"]) in vus:
                                continue
                            vus.add((j["o"], j["s0"]))
                            r, c = classes_lien(lg, j)
                            n_liens_chemin[w] += 1
                            sans_rang[w] += r is None
                            cl.append(c)
                        for rg in L.REGLES:
                            c = cpt[w][rg]
                            vide = not cl
                            c["preuves"] += 1
                            if not vide:
                                c["avec_sens_chemin"] += 1
                                c["tous_plausibles"] += all(x[rg] == "plausible" for x in cl)
                                c["aucun_absurde"] += all(x[rg] != "absurde" for x in cl)
            for s in set(dh) & set(dr):
                for a, b in zip(dh[s], dr[s]):
                    m3["solutions_appariees"] += 1
                    d = b["nh"] - a["nh"]
                    dnh["identiques" if d == 0 else ("hausses" if d > 0 else "baisses")] += 1
                    if a["natures"] != b["natures"]:
                        m3["solutions_a_natures_differentes"] += 1
                        for k in set(a["natures"]) | set(b["natures"]):
                            nat[k] += b["natures"].get(k, 0) - a["natures"].get(k, 0)
                    ta = {(j["o"], j["a"]): j for j in a["liens"] if j["k"] in kinds}
                    tb = {(j["o"], j["a"]): j for j in b["liens"] if j["k"] in kinds}
                    chg = 0
                    for k in set(ta) & set(tb):
                        if ta[k]["s0"] != tb[k]["s0"]:
                            chg += 1
                            ra, _ = rang_et_cle(lg, ta[k]["cat"], ta[k]["w"], ta[k]["s0"])
                            rb, _ = rang_et_cle(lg, tb[k]["cat"], tb[k]["w"], tb[k]["s0"])
                            if ra is None and rb is not None:
                                ch_sens["R_a_un_rang_H_n_en_a_pas"] += 1
                            elif ra is not None and rb is None:
                                ch_sens["H_a_un_rang_R_n_en_a_pas"] += 1
                            elif ra is None:
                                ch_sens["aucun_rang"] += 1
                            else:
                                ch_sens["meilleur_rang" if rb < ra else ("rang_moins_bon" if rb > ra else "meme_rang")] += 1
                    m3["changements_de_temoin_par_lien_chemin"] += chg
                    m3["solutions_avec_au_moins_un_changement_de_temoin"] += chg > 0
    resM1 = {"liens_chemin_H": n_liens_chemin["H"], "liens_chemin_R": n_liens_chemin["R"], "temoins_chemin_sans_rang_H": sans_rang["H"],
             "temoins_chemin_sans_rang_R": sans_rang["R"], "par_regle": {}}
    for w in "HR":
        resM1[w] = {}
        for rg in L.REGLES:
            c = cpt[w][rg]
            resM1[w][rg] = dict(c, part_tous_plausibles_parmi_les_preuves_a_sens_chemin=L.part(c["tous_plausibles"], c["avec_sens_chemin"]),
                                part_aucun_absurde_parmi_les_preuves_a_sens_chemin=L.part(c["aucun_absurde"], c["avec_sens_chemin"]))
    return {"documents_complets_dans_les_deux": len(ids), "M1_a_b": resM1,
            "M3": {**dict(m3), "delta_nh": dict(dnh), "changements_de_temoin_par_sens_du_rang": dict(ch_sens), "delta_natures_somme": dict(nat),
                   "solutions_non_appariees_ou_en_nombre_different": non_app[:50], "nb_non_appariees": len(non_app)}}


out["M1_M3"] = {lg: m1_m3(lg) for lg in LANGUES}
# COMPLÉMENT (hors définition de l'étude) : tous les sens témoins lexicaux, `chemin` ET `couverture` (« avec_sens_chemin » y désigne : avec au moins un sens lexical)
out["M1_M3_tous_liens_lexicaux"] = {lg: m1_m3(lg, ("chemin", "couverture")) for lg in LANGUES}
out["lecture_des_termes_en_erreur"] = erreurs_lecture[:50]
out["nb_termes_en_erreur"] = len(erreurs_lecture)
out["M1_note"] = ("RG3 est CIRCULAIRE (le rang que la politique minimise). RG1, RG2 et RG4 sont les autres règles de l'étude. Les rangs sont relus de l'index sous une clé de K approchée "
                  "(cles_du_lemme en Python). Ce n'est pas une mesure de la qualité des preuves (cela exige M1 (c)).")


# ------------------------------------------------------------------------------------------------------------------------ M5
def m5(docs, lg):
    ids = [i for i in docs if langue(i) == lg]
    ph = {}
    for k in ("lecture", "compilation", "indexation", "raisonnement", "verification"):
        ph[k] = L.stats_liste([docs[i]["couts_ms"][k] for i in ids if docs[i].get("couts_ms") and k in docs[i]["couts_ms"]])
    tot = [sum(v for v in docs[i]["couts_ms"].values() if isinstance(v, (int, float))) for i in ids if docs[i].get("couts_ms")]
    ph["total_document"] = L.stats_liste(tot)
    return {"documents": len(ids), "phases_ms": ph, "etats": dict(collections.Counter(etat(docs[i]) for i in ids)),
            "documents_delai_depasse": [i for i in ids if etat(docs[i]) == "delai_depasse"],
            "documents_verification_sautee": [i for i in ids if etat(docs[i]) == "non_verifie"],
            "documents_incomplets": [i for i in ids if etat(docs[i]) == "incomplet"]}


out["M5"] = {lg: {"H": m5(H, lg), "R": m5(R, lg)} for lg in LANGUES}
out["M5_note"] = ("Le nombre d'appels à compatibles/5 n'est PAS disponible dans la commande publique (aucune enveloppe de mesure) : il vient des passes de l'outil (mesure_pref.pl). "
                  "Les temps sont ceux de la commande, sur une machine partagée (charge notée dans brut/*.out).")
json.dump(out, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1, default=list)
for lg in LANGUES:
    a = out["M2"][lg]
    print(lg, "états H/R :", a["etats_H_R"], "| changements de statut (documents complets dans les deux) :", a["nb_changements_de_statut_documents_complets_dans_les_deux"])
print("termes illisibles :", len(erreurs_lecture))
