"""Tire le réservoir de textes du jeu SEL (déterministe, graine 20261219), applique la liste d'exclusion et mesure le recouvrement.

    python3 -I tirer_reservoir.py CORPUS_EXTRAIT COLLECTE_BANCS[,COLLECTE_BANCS2,...] SORTIE_DOSSIER_NEUF

Plusieurs dossiers de collecte peuvent être donnés (séparés par des virgules) : l'orchestrateur peut y ajouter une collecte faite par
collecter_bancs.py sur des textes de qualification que cet agent n'ouvre pas (SEL.Q4) ; le tirage est refait à l'identique, les exclus étant remplacés par
les suivants du rang.

Méthode (préinscrite dans PROTOCOLE_SEL.md, § 3) :
  1. doublons exacts de texte normalisé retirés dans chaque source (on garde le premier par rang de graine) ;
  2. rang = SHA-256 de « graine|source|identifiant » ; pool = les POOL_FACTEUR × cible premiers de chaque source (sans plafond) ;
  3. exclusion sur le pool : (a) identifiant cité dans les données de développement ; (a') pour Joconde, la tranche de tirage des données de
     développement reconstituée : sha256(référence)[:8] < PART_JOCONDE_DEV x 2^32 (règle de outils/moisson/joconde.py ; tirage3 = 3 % d'après
     l'étude ; on exclut 5 %, par précaution) ; (b) empreinte exacte du texte normalisé ;
     (c) recouvrement de 5-grammes de jetons : le texte du pool contenu à plus de 50 % dans une chaîne de développement, ou une chaîne de
     développement d'au moins 4 5-grammes contenue à plus de 80 % dans le texte du pool ;
  4. réservoir = parcours du pool dans l'ordre du rang, sans les exclus, avec un plafond par sous-source (musée, département), jusqu'à la cible.
Sorties : reservoir.jsonl (textes tiers : hors branche), reservoir_ids.tsv (identifiants et empreintes : archivable), exclus_du_pool.tsv,
rapport_recouvrement.json, MANIFESTE_RESERVOIR.json.
"""
import collections
import hashlib
import json
import os
import sys
import datetime

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import GRAINE, jetons, shingles, rang_graine, sha256_texte  # noqa: E402

# source -> (cible, plafond par sous-source)
CONFIG = {"aic": (2000, 400), "cleveland": (2000, 400), "joconde": (4000, 60)}
POOL_FACTEUR = 2.5
SEUIL_R_DANS_B = 0.5
SEUIL_B_DANS_R = 0.8
SEUIL_PARTIEL = 0.2
MIN_SHINGLES_B = 4
PART_JOCONDE_DEV = 0.05


def charger(corpus, source):
    out = {}
    with open(os.path.join(corpus, source + ".jsonl"), encoding="utf-8") as f:
        for ligne in f:
            r = json.loads(ligne)
            out[r["id"]] = r
    return out


def main(corpus, collecte, sortie):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    rap = {"graine": GRAINE, "config": CONFIG, "pool_facteur": POOL_FACTEUR,
           "seuils": {"r_dans_b": SEUIL_R_DANS_B, "b_dans_r": SEUIL_B_DANS_R, "partiel": SEUIL_PARTIEL, "min_shingles_b": MIN_SHINGLES_B}}
    # 1-2. rang, doublons exacts, pool
    pool = []
    rap["sources"] = {}
    for src, (cible, plafond) in CONFIG.items():
        recs = charger(corpus, src)
        rang = sorted(recs, key=lambda i: rang_graine(i, sel=src))
        vus, dedup, dups = set(), [], 0
        for i in rang:
            h = recs[i]["empreinte_normalisee"]
            if h in vus:
                dups += 1
                continue
            vus.add(h)
            dedup.append(i)
        n_pool = int(cible * POOL_FACTEUR)
        pool_src = [recs[i] for i in dedup[:n_pool]]
        rap["sources"][src] = {"eligibles": len(recs), "doublons_exacts_retires": dups, "apres_dedoublonnage": len(dedup), "pool": len(pool_src)}
        pool.extend((src, r) for r in pool_src)
    # 3. exclusion
    collectes = collecte.split(",")
    ids_bancs = set()
    hash_bancs = {}
    for c in collectes:
        with open(os.path.join(c, "identifiants_notices.tsv"), encoding="utf-8") as f:
            next(f)
            for ligne in f:
                p, i, _ = ligne.rstrip("\n").split("\t")
                ids_bancs.add((p, i))
        with open(os.path.join(c, "empreintes_bancs.tsv"), encoding="utf-8") as f:
            next(f)
            for ligne in f:
                h, nt, niv, rac, fic, occ = ligne.rstrip("\n").split("\t")
                hash_bancs.setdefault(h, (niv, rac, fic))
    seuil_j = int(PART_JOCONDE_DEV * 2 ** 32)
    raisons = collections.defaultdict(list)  # id -> [(raison, detail)]
    sh_pool, index = [], collections.defaultdict(list)
    for k, (src, r) in enumerate(pool):
        pref, _, ident = r["id"].partition(":")
        if pref == "joconde" and int(hashlib.sha256(ident.encode()).hexdigest()[:8], 16) < seuil_j:
            raisons[r["id"]].append(("tranche_de_tirage_de_developpement_joconde", ""))
        if (pref, ident) in ids_bancs:
            raisons[r["id"]].append(("identifiant_cite_dans_les_bancs", ""))
        if r["empreinte_normalisee"] in hash_bancs:
            raisons[r["id"]].append(("empreinte_exacte", "%s:%s" % hash_bancs[r["empreinte_normalisee"]][1:]))
        s = shingles(jetons(r["texte"]))
        sh_pool.append(s)
        for x in s:
            index[x].append(k)
    n_chaines = 0
    meil_rb, meil_br = {}, {}  # k -> (valeur, hash de la chaîne de développement)
    for c in collectes:
      with open(os.path.join(c, "chaines_normalisees.tsv"), encoding="utf-8") as f:
        for ligne in f:
            h, norm = ligne.rstrip("\n").split("\t", 1)
            n_chaines += 1
            sb = shingles(norm.split())
            hits = collections.Counter()
            for x in sb:
                for k in index.get(x, ()):
                    hits[k] += 1
            for k, c2 in hits.items():
                rb = c2 / len(sh_pool[k])
                br = c2 / len(sb) if len(sb) >= MIN_SHINGLES_B else 0.0
                if rb > meil_rb.get(k, (0.0, ""))[0]:
                    meil_rb[k] = (rb, h)
                if br > meil_br.get(k, (0.0, ""))[0]:
                    meil_br[k] = (br, h)
    meilleur = {k: (meil_rb.get(k, (0.0, ""))[0], meil_br.get(k, (0.0, ""))[0], meil_rb.get(k, (0.0, ""))[1] if meil_rb.get(k, (0.0, ""))[0] >= meil_br.get(k, (0.0, ""))[0] else meil_br[k][1])
                for k in set(meil_rb) | set(meil_br)}
    hist = collections.Counter()
    for k, (rb, br, h) in meilleur.items():
        mx = max(rb, br)
        hist[">=0.2" if mx >= SEUIL_PARTIEL else "<0.2"] += 1
        r = pool[k][1]
        if rb >= SEUIL_R_DANS_B or br >= SEUIL_B_DANS_R:
            raisons[r["id"]].append(("recouvrement_5grammes", "r_dans_b=%.2f b_dans_r=%.2f chaine=%s %s" % (rb, br, h, hash_bancs.get(h, ("?", "?", "?"))[1:])))
    partiels = [(pool[k][1]["id"], round(rb, 2), round(br, 2)) for k, (rb, br, h) in meilleur.items()
                if SEUIL_PARTIEL <= max(rb, br) and pool[k][1]["id"] not in raisons]
    # 4. réservoir
    reservoir, plafonds = [], collections.defaultdict(collections.Counter)
    manque = {}
    for src, (cible, plafond) in CONFIG.items():
        n = 0
        for s2, r in pool:
            if s2 != src or r["id"] in raisons:
                continue
            if plafonds[src][r["sous_source"]] >= plafond:
                continue
            plafonds[src][r["sous_source"]] += 1
            reservoir.append(r)
            n += 1
            if n >= cible:
                break
        manque[src] = cible - n
    with open(os.path.join(sortie, "reservoir.jsonl"), "w", encoding="utf-8") as f:
        for r in reservoir:
            f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
    with open(os.path.join(sortie, "reservoir_ids.tsv"), "w", encoding="utf-8") as f:
        f.write("id\tsource\tlangue\tgenre\tcategorie\tsous_source\tmots\tsha256_texte\tempreinte_normalisee\tlicence_champ_texte\n")
        for r in reservoir:
            f.write("\t".join(str(r[c]).replace("\t", " ") for c in ("id", "source", "langue", "genre", "categorie", "sous_source", "mots",
                                                                     "sha256_texte", "empreinte_normalisee", "licence_champ_texte")) + "\n")
    with open(os.path.join(sortie, "exclus_du_pool.tsv"), "w", encoding="utf-8") as f:
        f.write("id\traison\tdetail\n")
        for i, rs in sorted(raisons.items()):
            for raison, det in rs:
                f.write("%s\t%s\t%s\n" % (i, raison, det))
    rap["chaines_de_developpement_comparees"] = n_chaines
    rap["identifiants_bancs"] = len(ids_bancs)
    rap["empreintes_bancs"] = len(hash_bancs)
    rap["pool_total"] = len(pool)
    rap["exclus_du_pool"] = len(raisons)
    rap["exclus_par_raison"] = dict(collections.Counter(r for rs in raisons.values() for r, _ in rs))
    rap["exclus_par_source"] = dict(collections.Counter(i.split(":")[0] for i in raisons))
    rap["recouvrement_partiel_non_exclus_>=0.2"] = {"nombre": len(partiels), "exemples": partiels[:20]}
    rap["manque_a_la_cible"] = manque
    rap["reservoir"] = {"total": len(reservoir),
                        "par_langue_source": dict(collections.Counter("%s|%s" % (r["langue"], r["source"]) for r in reservoir)),
                        "par_source_et_categorie": {s: dict(collections.Counter(r["categorie"] for r in reservoir if r["source"] == s).most_common(12)) for s in CONFIG},
                        "sous_sources_par_source": {s: len({r["sous_source"] for r in reservoir if r["source"] == s}) for s in CONFIG}}
    with open(os.path.join(sortie, "rapport_recouvrement.json"), "w", encoding="utf-8") as f:
        json.dump(rap, f, ensure_ascii=False, indent=1)
    with open(os.path.join(sortie, "reservoir.jsonl"), "rb") as f:
        sha = hashlib.sha256(f.read()).hexdigest()
    man = {"objet": "réservoir de textes du jeu SEL (textes tiers)", "date": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),
           "graine": GRAINE, "reservoir_jsonl_sha256": sha, "notices": len(reservoir),
           "entrees": {"corpus_extrait": os.path.basename(corpus.rstrip("/")), "collectes_bancs": [os.path.basename(c.rstrip("/")) for c in collectes], "empreinte_collectes": {os.path.basename(c.rstrip("/")): hashlib.sha256(open(os.path.join(c, "empreintes_bancs.tsv"), "rb").read()).hexdigest() for c in collectes}},
           "par_langue_source": rap["reservoir"]["par_langue_source"]}
    with open(os.path.join(sortie, "MANIFESTE_RESERVOIR.json"), "w", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print(json.dumps({k: rap[k] for k in ("pool_total", "exclus_du_pool", "exclus_par_raison", "manque_a_la_cible")}, ensure_ascii=False))


if __name__ == "__main__":
    main(*sys.argv[1:4])
