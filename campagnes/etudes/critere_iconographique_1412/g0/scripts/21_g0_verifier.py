"""G0 : vérification de non-fuite et de cohérence des feuilles d'annotation. Aucune notation Iconclass, aucun texte ni mot d'origine, aucune langue d'origine,
aucun identifiant WordNet dans les feuilles ; identifiants opaques, disjoints de ceux de X7.1 et de la précision, non dérivables par hachage des identifiants de sens ;
mêmes lignes dans A et B, ordres distincts et sans lien avec l'identifiant de sens ; 25 doublons cachés. Python : contrôle mécanique hors moteur, lecture seule.
usage : python3 -I 21_g0_verifier.py <x71> <precision> <g0> <sortie.json>"""
import json, sys, re, hashlib, itertools
D, P, G, OUT = sys.argv[1:5]
cle71 = json.load(open(f"{D}/cle/cle_x71.json")); precis = json.load(open(f"{P}/echantillon/cle.json")); kg = json.load(open(f"{G}/cle/cle_g0.json"))
R = {}
def chk(nom, ok, detail=None): R[nom] = {"ok": bool(ok), "detail": detail}
fa = json.load(open(f"{G}/feuilles/feuille_A.json")); fb = json.load(open(f"{G}/feuilles/feuille_B.json"))
ea, eb = fa["elements"], fb["elements"]
ia, ib = [e["id"] for e in ea], [e["id"] for e in eb]
brut = {f"{n}.{x}": open(f"{G}/feuilles/feuille_{n}.{x}", encoding="utf8").read() for n in "AB" for x in ("json", "md")}
chk("effectif_276_par_feuille", len(ea) == len(eb) == 276, [len(ea), len(eb)])
chk("memes_identifiants_A_B", set(ia) == set(ib) and len(set(ia)) == 276)
chk("ordres_distincts", ia != ib)
chk("identifiants_hex8", all(re.fullmatch(r"[0-9a-f]{8}", i) for i in ia))
chk("ids_disjoints_x71", not (set(ia) & set(cle71)), sorted(set(ia) & set(cle71)))
chk("ids_disjoints_precision", not (set(ia) & set(precis)), sorted(set(ia) & set(precis)))
chk("ids_egaux_a_la_cle", set(ia) == set(kg["elements"]))
# non-dérivabilité : aucun identifiant n'est le préfixe d'un haché d'un identifiant de sens ou d'élément connu
formes = set()
for i, e in kg["elements"].items():
    s = e["s0_x71"]; formes |= {s, s[1:], e["synset"], e["synset"][5:], e["synset"].split(":")[1], s[1:].lstrip("0")}
formes |= set(cle71)
derives = []
for f in formes:
    for h in (hashlib.md5, hashlib.sha1, hashlib.sha256, hashlib.sha512):
        d = h(f.encode()).hexdigest()
        for i in ia:
            if d.startswith(i) or d.endswith(i): derives.append((i, f, h.__name__))
chk("ids_non_derives_par_hachage_md5_sha1_sha256_sha512_des_ids_de_sens_ou_d_elements", not derives, derives[:5])
# ordre sans lien avec l'identifiant de sens (corrélation de rang)
def rang(xs):  # rangs moyens (ex æquo)
    o = sorted(range(len(xs)), key=lambda k: xs[k]); r = [0.0]*len(xs); k = 0
    while k < len(o):
        j = k
        while j+1 < len(o) and xs[o[j+1]] == xs[o[k]]: j += 1
        for t in range(k, j+1): r[o[t]] = (k+j)/2
        k = j+1
    return r
def spearman(x, y):
    a, b = rang(x), rang(y); n = len(a); ma, mb = sum(a)/n, sum(b)/n
    c = sum((u-ma)*(v-mb) for u, v in zip(a, b)); return c/(sum((u-ma)**2 for u in a)*sum((v-mb)**2 for v in b))**.5
for nom, ids in (("A", ia), ("B", ib)):
    s0 = [kg["elements"][i]["s0_x71"] for i in ids]; pos = list(range(len(ids)))
    rho = spearman(pos, s0); rho_id = spearman(pos, ids)
    lang = [1 if kg["elements"][i]["langues_x71"] == ["fr"] else 0 for i in ids]
    rho_l = spearman(pos, lang)
    chk(f"ordre_{nom}_sans_lien_avec_synset_ni_identifiant_ni_langue_(|rho|<0,15)", abs(rho) < .15 and abs(rho_id) < .15 and abs(rho_l) < .15, {"rho_synset": round(rho, 3), "rho_id": round(rho_id, 3), "rho_langue": round(rho_l, 3)})
chk("ordres_A_B_peu_correles_(|rho|<0,15)", abs(spearman([ia.index(i) for i in ia], [ib.index(i) for i in ia])) < .15, round(spearman([ia.index(i) for i in ia], [ib.index(i) for i in ia]), 3))
# champs autorisés
CH = {"id", "lemmes_en", "glose_en", "hyperonymes"}
chk("champs_des_elements_autorises", all(set(e) == CH for e in ea + eb), sorted({tuple(sorted(e)) for e in ea + eb}))
chk("champs_des_hyperonymes_autorises", all(set(h) == {"lemmes_en", "glose_en"} for e in ea + eb for h in e["hyperonymes"]))
chk("cles_de_tete_attendues", set(fa) == {"titre", "ordre", "consignes", "questions", "format_de_reponse", "elements"} == set(fb))
# fuites par chaîne
tout = "\n".join(brut.values())
chk("aucun_identifiant_wordnet", "wn30" not in tout and not re.search(r"\b[0-9]{8,9}-[nvasr]\b", tout))
chk("aucune_cle_langue_ni_lemme_francais", not re.search(r'"(langue|lemmes_fr|mot|texte|phrase|notation|fiche|sens_cibles)"', brut["A.json"] + brut["B.json"]))
notations = {ap["notation"] for c in cle71.values() for ap in c["appuis"]} | {v["notation"] for v in precis.values()}
trouvees = sorted(n for n in notations if len(n) >= 3 and re.search(r"(?<![A-Za-z0-9])" + re.escape(n) + r"(?![A-Za-z0-9])", tout))
chk("aucune_notation_iconclass_des_echantillons", not trouvees, trouvees[:10])
# aucun texte d'origine : 6-grammes de mots de chaque phrase de X7.1
def grams(t, n=6):
    w = re.findall(r"\w+", t.lower()); return {" ".join(w[k:k+n]) for k in range(len(w)-n+1)}
G_feuilles = set()
for e in ea: G_feuilles |= grams(e["glose_en"]); [G_feuilles.update(grams(h["glose_en"])) for h in e["hyperonymes"]]
textes = set()
for l in ("fr", "en"):
    for e in json.load(open(f"{D}/feuilles/sens_{l}.json"))["elements"]: textes |= grams(e["texte"])
com = sorted(G_feuilles & textes)
chk("aucun_6_gramme_commun_avec_les_textes_d_origine", not com, com[:5])
fr_mots = len(re.findall(r"\b(le|la|les|des|une|est|dans|pour|avec|qui)\b", "\n".join(e["glose_en"] for e in ea)))
chk("aucun_mot_vide_francais_dans_les_gloses", fr_mots == 0, fr_mots)
chk("md_et_json_memes_ids_meme_ordre", all(re.findall(r"### \d+\. `([0-9a-f]{8})`", brut[f"{n}.md"]) == (ia if n == "A" else ib) for n in "AB"))
chk("le_nom_de_dossier_cle_absent_des_feuilles", "cle_g0" not in tout)
# doublons
dup = {i: e["doublon_de"] for i, e in kg["elements"].items() if e["doublon_de"]}
chk("25_doublons_caches", len(dup) == 25, len(dup))
contenu = {e["id"]: (tuple(e["lemmes_en"]), e["glose_en"], json.dumps(e["hyperonymes"], sort_keys=True)) for e in ea}
chk("doublons_de_contenu_identique", all(contenu[i] == contenu[o] for i, o in dup.items()))
dist = {n: min(abs(ids.index(i) - ids.index(o)) for i, o in dup.items()) for n, ids in (("A", ia), ("B", ib))}
chk("doublons_non_adjacents_(distance_min_>=10)", all(v >= 10 for v in dist.values()), dist)
chk("251_synsets_distincts_dans_la_cle", len({e["s0_x71"] for e in kg["elements"].values()}) == 251)
chk("sens_ecarte_consigne", list(kg["ecartes_non_jugeables"]) == ["mot(en,of)"])
chk("effectifs_x71", len({c["s0"] for c in cle71.values()}) == 252)
ok = all(v["ok"] for v in R.values())
json.dump({"tout_ok": ok, "controles": R}, open(OUT, "w"), ensure_ascii=False, indent=1)
print(json.dumps({"tout_ok": ok, "controles": {k: v["ok"] for k, v in R.items()}}, ensure_ascii=False, indent=1))
for k, v in R.items():
    if not v["ok"]: print("ECHEC", k, v["detail"])
sys.exit(0 if ok else 1)
