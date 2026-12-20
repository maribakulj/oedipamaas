"""Écrit MANIFESTE.json (racine de sel_jeu) : sources, licences lues, dates, empreintes et comptes par langue et source du réservoir.

    python3 -I ecrire_manifeste_global.py DOSSIER_SEL_JEU
"""
import hashlib, json, os, sys, collections
r = sys.argv[1]
def j(p): return json.load(open(os.path.join(r, p), encoding='utf-8'))
def agg(m): return hashlib.sha256("".join(p["sha256"] for p in m["pages"]).encode()).hexdigest()
a, c, jo = j('brut/aic_20261219/MANIFESTE.json'), j('brut/cleveland_20261219/MANIFESTE.json'), j('brut/joconde_20261219/MANIFESTE.json')
res = j('reservoir/MANIFESTE_RESERVOIR.json'); rap = j('reservoir/rapport_recouvrement.json'); ext = j('corpus_extrait/rapport_extraction.json')
cnt = collections.Counter()
for l in open(os.path.join(r, 'reservoir/reservoir_ids.tsv'), encoding='utf-8').readlines()[1:]:
    t = l.split('\t'); cnt[(t[2], t[1])] += 1
m = {"objet": "réservoir de textes du jeu indépendant de sélection contextuelle des sens (SEL) : textes tiers, hors de toute branche",
     "date_telechargement": "2026-12-19", "graine": 20261219,
     "sources": [
        {"nom": "Art Institute of Chicago", "langue": "en", "url": "https://api.artic.edu/api/v1/artworks/search (balayage par identifiants croissants, notices à description)",
         "licence_lue": {"description": "CC BY 4.0", "autres_champs": "CC0 1.0", "texte_verbatim": a["licence_lue_dans_les_reponses"]},
         "champ_texte": "description", "notices_lues": a["notices_lues"], "empreinte_pages": agg(a), "dossier": "brut/aic_20261219", "eligibles": ext["aic"]["eligibles"]},
        {"nom": "Cleveland Museum of Art", "langue": "en", "url": "https://openaccess-api.clevelandart.org/api/artworks/?cc0=1", "licence_lue": c["licence_lue"],
         "champ_texte": "description", "notices_lues": c["notices_lues"], "empreinte_pages": agg(c), "dossier": "brut/cleveland_20261219", "eligibles": ext["cleveland"]["eligibles"]},
        {"nom": "Joconde (POP, musées de France)", "langue": "fr", "url": jo["url"], "licence_lue": jo["jeu_de_donnees"]["licence_lue"], "reserve_licence": jo["reserve_licence"],
         "champ_texte": "Description", "sha256_fichier": jo["sha256"], "taille": jo["taille_octets"], "last_modified": jo["last_modified"], "notices_lues": rap and ext["joconde"]["lues"],
         "dossier": "brut/joconde_20261219", "eligibles": ext["joconde"]["eligibles"]}],
     "critere_eligibilite": "texte descriptif d'au moins 15 mots ; langue vérifiée par mots-outils ; doublons exacts retirés",
     "reservoir": {"notices": res["notices"], "sha256_reservoir_jsonl": res["reservoir_jsonl_sha256"], "par_langue_et_source": {"%s|%s" % k: v for k, v in sorted(cnt.items())},
                   "par_langue": {l: sum(v for (la, _), v in cnt.items() if la == l) for l in ("fr", "en")}},
     "exclusion": {"collecte": "exclusion/collecte_20261219", "empreintes_bancs_sha256": res["entrees"]["empreinte_collectes"], "exclus_du_pool": rap["exclus_du_pool"], "par_raison": rap["exclus_par_raison"],
                   "limite": "bancs de qualification et jeu indépendant de qualification non ouverts : disjonction non vérifiable (PROTOCOLE_SEL.md § 3.4, SEL.Q4)"}}
json.dump(m, open(os.path.join(r, 'MANIFESTE.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(m["reservoir"], ensure_ascii=False))
