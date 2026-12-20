"""Tire le réservoir v2 du jeu SEL : cartels et notices (reprise du tirage du 19/12, avec quasi-doublons retirés et remplacés) + descriptions visuelles du 20/12.

    python3 -I tirer_reservoir_v2.py CORPUS_V1 CORPUS_2012 COLLECTE_BANCS[,COLLECTE2,...] PILOTE_IDS_TSV SORTIE_DOSSIER_NEUF

Méthode (préinscrite : PROTOCOLE_SEL.md, §§ 2.4 et 3.6 ; règle de quasi-doublons : regle_quasi_doublons.py) :
  1. par source : doublons exacts de texte normalisé retirés (premier par rang SHA-256 de « graine|source|identifiant ») ; pool = les POOL_FACTEUR × cible premiers ;
  2. exclusion sur le pool, comme le 19/12 : tranche de tirage Joconde (5 %), empreinte exacte, recouvrement de 5-grammes avec les chaînes de développement ;
  3. acceptation gloutonne dans l'ordre fixe : textes du pilote, puis les sources dans l'ordre SOURCES_ORDRE, chaque pool dans l'ordre du rang : un candidat est refusé
     s'il est exclu, si son objet est déjà représenté (un texte par objet), si le plafond de sa strate (établissement × clé de strate) est atteint, ou s'il est quasi-doublon d'un texte retenu ;
  4. arrêt d'une source à la cible ; le manque éventuel est rapporté, jamais comblé en silence.
Sorties : reservoir_v2.jsonl (textes tiers : hors branche), reservoir_v2_ids.tsv (archivable), refus_v2.tsv, rapport_tirage_v2.json, MANIFESTE_RESERVOIR_V2.json.
"""
import collections
import datetime
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import GRAINE, jetons, shingles, rang_graine  # noqa: E402
from regle_quasi_doublons import SEUIL_INCLUSION, SOURCES_ORDRE, IndexRetenus  # noqa: E402

# source -> (cible, plafond par strate, clé de strate, groupe de corpus)
CONFIG = {
    "aic": (2000, 400, "sous_source", "v1"), "cleveland": (2000, 400, "sous_source", "v1"), "joconde": (4000, 60, "sous_source", "v1"),
    "aic_alt": (400, 60, "sous_source", "2012"), "cooperhewitt": (370, 80, "categorie", "2012"), "nmaahc": (200, 60, "categorie", "2012"),
    "nmafa": (50, 50, "categorie", "2012"), "hac": (50, 50, "categorie", "2012"),
    "palissy": (1000, 50, "sous_source", "2012"),
}
# Palissy : établissements retenus (détenteurs de plus de 100 notices éligibles), avec leur borne ; la clé est cherchée comme sous-chaîne de l'établissement ;
# les autres détenteurs (moins de 100 notices, ou non indiqués) ne sont pas retenus. Triplet : (clé, borne de l'établissement, plafond de strate région) ;
# chaque détenteur tiers n'a qu'une région : son plafond de strate égale sa borne.
PLAFOND_ETABLISSEMENT = {"palissy": [("Monuments historiques (ministère de la Culture)", 500, 50), ("Seine-et-Marne", 170, 170), ("Champagne-Ardenne", 170, 170), ("AGIR-Pic", 170, 170)]}
POOL_FACTEUR = 4.0
SEUIL_R_DANS_B, SEUIL_B_DANS_R, SEUIL_PARTIEL, MIN_SHINGLES_B = 0.5, 0.8, 0.2, 4
PART_JOCONDE_DEV = 0.05


def charger(dossier, source):
    out = {}
    with open(os.path.join(dossier, source + ".jsonl"), encoding="utf-8") as f:
        for ligne in f:
            r = json.loads(ligne)
            r.setdefault("objet", r["id"])
            r.setdefault("etablissement", {"aic": "Art Institute of Chicago", "cleveland": "Cleveland Museum of Art"}.get(source, r.get("sous_source")))
            if source in ("aic", "cleveland"):
                r["statut_archivage"] = "public_licence_source"
                r["motif_statut"] = {"aic": "champ description : CC BY 4.0 (attribution obligatoire)",
                                     "cleveland": "CC0 au niveau de la notice (share_license_status) ; licence du champ non distinguée"}[source]
            elif source == "joconde":
                r["statut_archivage"] = "prive_seulement"
                r["motif_statut"] = "Licence Ouverte v2.0 au niveau du jeu, mais réserve de POP sur le droit d'auteur des descriptions : à confirmer"
            r["genre_groupe"] = "description_visuelle" if r["genre"] == "description_visuelle" else "cartel_notice"
            out[r["id"]] = r
    return out


def main(c_v1, c_2012, collecte, pilote_tsv, sortie):
    if os.path.exists(sortie) and os.listdir(sortie):
        raise SystemExit("le dossier de sortie doit être neuf")
    os.makedirs(sortie, exist_ok=True)
    rap = {"graine": GRAINE, "config": {k: list(v) for k, v in CONFIG.items()}, "pool_facteur": POOL_FACTEUR, "seuil_quasi_doublon_inclusion": SEUIL_INCLUSION,
           "ordre": SOURCES_ORDRE}
    # 1. rang, doublons exacts (par source puis global), pool
    pool, vus_global = [], {}
    rap["sources"] = {}
    for src in SOURCES_ORDRE:
        cible, plafond, cle, groupe = CONFIG[src]
        recs = charger(c_v1 if groupe == "v1" else c_2012, src)
        rang = sorted(recs, key=lambda i: rang_graine(i, sel=src))
        dedup, dups, dups_croises = [], 0, 0
        vus = set()
        for i in rang:
            h = recs[i]["empreinte_normalisee"]
            if h in vus:
                dups += 1
                continue
            vus.add(h)
            if h in vus_global:
                dups_croises += 1
                continue
            dedup.append(i)
        for i in dedup:
            vus_global[recs[i]["empreinte_normalisee"]] = i
        n_pool = int(cible * POOL_FACTEUR) if groupe == "v1" else len(dedup)  # sources de 2012 : pool = tout l'éligible (strates rares)
        pool_src = [recs[i] for i in dedup[:n_pool]]
        rap["sources"][src] = {"eligibles": len(recs), "doublons_exacts_retires": dups, "doublons_exacts_avec_une_autre_source": dups_croises,
                               "apres_dedoublonnage": len(dedup), "pool": len(pool_src)}
        pool.extend((src, r) for r in pool_src)
    # 2. exclusion
    collectes = collecte.split(",")
    hash_bancs = {}
    for c in collectes:
        with open(os.path.join(c, "empreintes_bancs.tsv"), encoding="utf-8") as f:
            next(f)
            for ligne in f:
                h, nt, niv, rac, fic, occ = ligne.rstrip("\n").split("\t")
                hash_bancs.setdefault(h, (niv, rac, fic))
    seuil_j = int(PART_JOCONDE_DEV * 2 ** 32)
    raisons = collections.defaultdict(list)
    sh_pool, index = [], collections.defaultdict(list)
    for k, (src, r) in enumerate(pool):
        pref, _, ident = r["id"].partition(":")
        if pref == "joconde" and int(hashlib.sha256(ident.encode()).hexdigest()[:8], 16) < seuil_j:
            raisons[r["id"]].append(("tranche_de_tirage_de_developpement_joconde", ""))
        if r["empreinte_normalisee"] in hash_bancs:
            raisons[r["id"]].append(("empreinte_exacte", "%s:%s" % hash_bancs[r["empreinte_normalisee"]][1:]))
        s = shingles(jetons(r["texte"]))
        sh_pool.append(s)
        for x in s:
            index[x].append(k)
    n_chaines = 0
    meil_rb, meil_br = {}, {}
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
    partiels = 0
    for k in set(meil_rb) | set(meil_br):
        rb, br = meil_rb.get(k, (0.0, ""))[0], meil_br.get(k, (0.0, ""))[0]
        r = pool[k][1]
        if rb >= SEUIL_R_DANS_B or br >= SEUIL_B_DANS_R:
            raisons[r["id"]].append(("recouvrement_5grammes", "r_dans_b=%.2f b_dans_r=%.2f" % (rb, br)))
        elif max(rb, br) >= SEUIL_PARTIEL:
            partiels += 1
    # 3. acceptation gloutonne
    pilote = set()
    with open(pilote_tsv, encoding="utf-8") as f:
        next(f)
        for ligne in f:
            pilote.add(ligne.split("\t")[0])
    par_id = {r["id"]: (k, r) for k, (s, r) in enumerate(pool)}
    ordre = [i for i in sorted(pilote) if i in par_id]
    ordre_src = {i: "pilote" for i in ordre}
    for src in SOURCES_ORDRE:
        for s2, r in pool:
            if s2 == src and r["id"] not in ordre_src:
                ordre.append(r["id"])
                ordre_src[r["id"]] = src
    ret = IndexRetenus()
    retenus, objets = [], {}
    plaf = collections.defaultdict(collections.Counter)
    plaf_etab = collections.defaultdict(collections.Counter)
    n_src = collections.Counter()
    refus = []
    refus_c = collections.Counter()
    for i in ordre:
        k, r = par_id[i]
        src = r["source"]
        cible, plafond, cle, _ = CONFIG[src]
        est_pilote = ordre_src[i] == "pilote"
        if not est_pilote and n_src[src] >= cible:
            continue
        motif = None
        if i in raisons:
            motif = "exclu_du_pool:" + raisons[i][0][0]
        elif r["objet"] in objets:
            motif = "objet_deja_represente"
        elif not est_pilote and plaf[src][(r["etablissement"], r[cle])] >= (next((p3 for kk, b3, p3 in PLAFOND_ETABLISSEMENT.get(src, []) if kk in r["etablissement"]), plafond)):
            motif = "plafond_de_strate"
        elif not est_pilote and src in PLAFOND_ETABLISSEMENT:
            lim = next((b3 for kk, b3, p3 in PLAFOND_ETABLISSEMENT[src] if kk in r["etablissement"]), 0)
            if lim == 0:
                motif = "etablissement_non_retenu"
            elif plaf_etab[src][r["etablissement"]] >= lim:
                motif = "plafond_etablissement"
        if motif is None:
            m, qui = ret.meilleur(sh_pool[k])
            if m >= SEUIL_INCLUSION:
                motif = "quasi_doublon"
                refus.append((i, src, motif, qui, round(m, 3)))
                refus_c[(src, motif)] += 1
                continue
        if motif is not None:
            if motif != "exclu_du_pool:" + (raisons[i][0][0] if i in raisons else ""):
                refus.append((i, src, motif, "", ""))
            refus_c[(src, motif.split(":")[0])] += 1
            continue
        ret.ajouter(i, sh_pool[k])
        objets[r["objet"]] = i
        plaf[src][(r["etablissement"], r[cle])] += 1
        plaf_etab[src][r["etablissement"]] += 1
        n_src[src] += 1
        r2 = dict(r)
        r2["pilote"] = est_pilote
        retenus.append(r2)
    # 4. sorties
    with open(os.path.join(sortie, "reservoir_v2.jsonl"), "w", encoding="utf-8") as f:
        for r in retenus:
            f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + "\n")
    cols = ("id", "objet", "source", "langue", "genre", "genre_groupe", "categorie", "etablissement", "sous_source", "mots", "sha256_texte", "empreinte_normalisee",
            "licence_champ_texte", "statut_archivage", "motif_statut", "pilote")
    with open(os.path.join(sortie, "reservoir_v2_ids.tsv"), "w", encoding="utf-8") as f:
        f.write("\t".join(cols) + "\n")
        for r in retenus:
            f.write("\t".join(str(r[c]).replace("\t", " ").replace("\n", " ") for c in cols) + "\n")
    with open(os.path.join(sortie, "refus_v2.tsv"), "w", encoding="utf-8") as f:
        f.write("id\tsource\tmotif\tquasi_doublon_de\tinclusion\n")
        for x in refus:
            f.write("\t".join(str(y) for y in x) + "\n")
    with open(os.path.join(sortie, "exclus_du_pool_v2.tsv"), "w", encoding="utf-8") as f:
        f.write("id\traison\tdetail\n")
        for i, rs in sorted(raisons.items()):
            for raison, det in rs:
                f.write("%s\t%s\t%s\n" % (i, raison, det))
    rap["chaines_de_developpement_comparees"] = n_chaines
    rap["pool_total"] = len(pool)
    rap["exclus_du_pool"] = len(raisons)
    rap["exclus_par_raison"] = dict(collections.Counter(r for rs in raisons.values() for r, _ in rs))
    rap["exclus_par_source"] = dict(collections.Counter(par_id[i][1]["source"] for i in raisons))
    rap["recouvrement_partiel_non_exclus_>=0.2"] = partiels
    rap["refus_par_source_et_motif"] = {"%s|%s" % k: v for k, v in sorted(refus_c.items())}
    rap["retenus_par_source"] = dict(n_src)
    rap["manque_a_la_cible"] = {s: CONFIG[s][0] - n_src[s] for s in SOURCES_ORDRE}
    rap["pilote_retenus"] = sum(1 for r in retenus if r["pilote"])
    rap["total"] = len(retenus)
    with open(os.path.join(sortie, "rapport_tirage_v2.json"), "w", encoding="utf-8") as f:
        json.dump(rap, f, ensure_ascii=False, indent=1)
    with open(os.path.join(sortie, "reservoir_v2.jsonl"), "rb") as f:
        sha = hashlib.sha256(f.read()).hexdigest()
    man = {"objet": "réservoir v2 du jeu SEL (textes tiers)", "date": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"), "graine": GRAINE,
           "reservoir_v2_jsonl_sha256": sha, "notices": len(retenus),
           "entrees": {"corpus_v1": os.path.basename(c_v1.rstrip("/")), "corpus_2012": os.path.basename(c_2012.rstrip("/")),
                       "collectes_bancs": [os.path.basename(c.rstrip("/")) for c in collectes],
                       "empreinte_collectes": {os.path.basename(c.rstrip("/")): hashlib.sha256(open(os.path.join(c, "empreintes_bancs.tsv"), "rb").read()).hexdigest() for c in collectes},
                       "pilote_ids_sha256": hashlib.sha256(open(pilote_tsv, "rb").read()).hexdigest()},
           "par_source": dict(n_src)}
    with open(os.path.join(sortie, "MANIFESTE_RESERVOIR_V2.json"), "w", encoding="utf-8") as f:
        json.dump(man, f, ensure_ascii=False, indent=1)
    print(json.dumps({k: rap[k] for k in ("pool_total", "exclus_du_pool", "exclus_par_raison", "retenus_par_source", "manque_a_la_cible", "total")}, ensure_ascii=False))


if __name__ == "__main__":
    main(*sys.argv[1:6])
