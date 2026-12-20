#!/usr/bin/env python3
"""Corpus de mesure de vraies notices (fr, en) pour le lot D0-b du chantier R.

Ce n'est pas un banc de référence : aucune annotation de code. Le script récupère, classe en strates et tire des
textes d'œuvres figuratives, puis écrit corpus.jsonl, les entrées du moteur et les empreintes. Il ne lance pas le
moteur.

Langage : Python, par justification écrite (docs/ARCHITECTURE_LANGAGES.md § 5 : extraction de données externes ;
ce n'est pas un composant du moteur et il n'est pas distribué avec lui).

Usage : python3 -I recuperer.py SORTIE [CACHE]
  SORTIE : dossier de sortie (création si absent)
  CACHE  : dossier des réponses brutes (par défaut SORTIE/cache). Les réponses déjà en cache ne sont pas
           redemandées : le tirage se rejoue alors hors ligne, à l'identique.

=== RÈGLES FIGÉES AVANT LE TIRAGE (voir PROTOCOLE.md) ===============================================================
Graine : SEED ci-dessous ; un générateur par langue : random.Random(f"{SEED}/{langue}").

Œuvres figuratives, par type de l'œuvre :
  en : type Cleveland dans {Painting, Drawing, Print, Sculpture}, share_license_status == "CC0".
  fr : Joconde, facette ed_domaine dans {peinture, dessin, estampe, sculpture}, REPR (sujet représenté) non vide
       et sans « abstrai » (le champ REPR n'est utilisé que pour ce filtre, jamais comme texte).

Texte brut (R-TEXTE) :
  en : wall_description (cartel) ou description (notice) ; balises HTML retirées, entités décodées.
  fr : DESC ; si HIST (historique) est non vide, texte = DESC + " " + HIST (champ_source "DESC+HIST").
  Dans les deux langues : espaces réduits, césures conditionnelles (U+00AD) supprimées, caractères de contrôle C1
  (artefacts cp1252) décodés en cp1252. Aucune autre retouche.

Exclusions (R-EXCL) : texte vide ; longueur < LONG_MIN ou > LONG_MAX ; texte qui cite une source bibliographique
  (marqueurs « p. n », « pp. », « in : », « ibid », « op. cit ») : risque de contenu de tiers ; texte déjà tiré
  (même empreinte).

Strates (R-STRATE), dans cet ordre de précédence ; M = verbe ou marqueur de monstration (RE_M), H = marqueur d'histoire,
de récit ou d'artiste (RE_H) :
  en : cartel = texte venant de wall_description ;
       sinon, texte venant de description : mixte si M et H, notice sinon.
  fr : cartel (PROXY, voir ci-dessous) = HIST vide, longueur <= CARTEL_FR_MAX et M(DESC) ;
       sinon mixte si M(DESC) et (H(texte) ou HIST non vide) ; notice sinon.
  Le genre proposé au moteur : cartel -> cartel ; notice -> notice ; mixte -> notice.
  PROXY : Joconde n'a aucun champ de cartel. La strate « cartel » française est un substitut, déclaré comme tel
  (champ proxy_cartel = true) : de courtes descriptions d'image, non de vrais cartels.

CONSTAT À L'EXÉCUTION : l'API Cleveland ne fournit plus wall_description depuis la version 3.1.1 (2023-10-13 ;
  remplacé par description, voir https://openaccess-api.clevelandart.org/ historique des versions). La strate
  « en/cartel » est donc vide : le code de ce champ est conservé tel que figé, il ne produit rien. Voir PROTOCOLE.md.

AJOUT DATÉ 2026-12-20 (décision de l'orchestrateur ; le tirage initial ne change pas) : strate « en/cartel » par
  substitut, comme en français. Candidats = textes de description (Cleveland CC0) de LONG_MIN à CARTEL_EN_MAX caractères
  (300 ou moins), non exclus par R-EXCL, avec un marqueur de monstration M (RE_M["en"]). Tirage : 40 textes, quota par
  type, générateur random.Random(f"{SEED}/en/cartel_proxy") (même graine, flux distinct : les flux en/notice et en/mixte,
  donc leurs tirages, restent inchangés), après les tirages notice et mixte ; un texte déjà tiré en notice ou mixte est
  écarté (même empreinte). proxy_cartel = true, genre « cartel ».

Quotas : QUOTA_STRATE textes par strate et par langue, répartis par type d'œuvre (QUOTA_TYPE par type) ; quand un
  type n'a pas assez de textes, le reste est tiré sans contrainte de type.
===================================================================================================================
"""
import hashlib
import html
import json
import os
import random
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

SEED = "chantier_r_2012_notices_v1"
QUOTA_STRATE = 40
QUOTA_TYPE = 10
LONG_MIN = 80
LONG_MAX = 1200
CARTEL_FR_MAX = 300
CARTEL_EN_MAX = 300         # ajout daté 2026-12-20 : substitut du cartel anglais (PROTOCOLE.md § 6)
MAX_REQUETES_FR = 6000
BASCULE_PHASE2_FR = 3000   # après ce nombre de requêtes, le quota par type est levé
UA = "corpus-mesure/1.0"
DATE = "2026-12-20"   # date d'extraction figée (le rejeu hors ligne doit être identique un autre jour)

CMA_API = "https://openaccess-api.clevelandart.org/api/artworks/"
CMA_TYPES = ["Painting", "Drawing", "Print", "Sculpture"]
POP_API = "https://api.pop.culture.gouv.fr/search/simple"
POP_DOMAINES = ["peinture", "dessin", "estampe", "sculpture"]
POP_REGIONS = ["Auvergne-Rhône-Alpes", "Bourgogne-Franche-Comté", "Bretagne", "Centre-Val de Loire", "Corse",
               "Grand Est", "Hauts-de-France", "Ile-de-France", "Île-de-France", "Normandie", "Nouvelle-Aquitaine",
               "Occitanie", "Pays-de-la-Loire", "Pays de la Loire", "Provence-Alpes-Côte d'Azur",
               "Provence-Alpes-Côte-d'Azur", "Guadeloupe", "Guyane", "Martinique", "La Réunion", "Mayotte"]
FENETRE_MAX = 10000        # from + size <= 10000 (limite de la fenêtre de résultats de l'API de recherche)

LICENCE_EN = "CC0 1.0 (Cleveland Museum of Art Open Access ; https://www.clevelandart.org/open-access)"
LICENCE_FR = ("Licence Ouverte 2.0 / Etalab-2.0 (POP, ministère de la Culture ; "
              "https://pop.culture.gouv.fr/donnees-ouvertes)")

# --- R-EXCL, R-STRATE : marqueurs (écrits avant le tirage) -----------------------------------------------------
RE_BIBLIO = re.compile(r"\bpp?\.\s*\d|\bin\s*:|\bibid\b|\bop\.\s*cit", re.I)

RE_M = {
    "fr": re.compile(
        r"\b(repr[ée]sent\w*|figur(?:e|ent|é|ée|és|ées|ant)|montr(?:e|ent|é|ée|és|ées|ant)|on (?:voit|distingue|"
        r"aper[çc]oit|devine)|appara[iî]t\w*|se tien(?:t|nent)|tien(?:t|nent|s)|assis\w*|debout|couch[ée]\w*|"
        r"v[êe]tu\w*|habill[ée]\w*|coiff[ée]\w*|au (?:premier|second|deuxième|dernier) plan|"
        r"[àa] l['’]arri[èe]re-plan|au centre|[àa] gauche|[àa] droite|au fond|entour[ée]\w*|port(?:e|ent|ant))\b",
        re.I),
    "en": re.compile(
        r"\b(shows?|showing|depicts?|depicted|depicting|portrays?|portrayed|represents?|represented|seen|stands?|"
        r"standing|seated|sits?|sitting|holds?|holding|wears?|wearing|dressed|reclin\w+|appears?|foreground|"
        r"background|center|centre|at the left|at the right|on the left|on the right|above|below|beside|behind|"
        r"surrounded)\b", re.I),
}
RE_H = {
    "fr": re.compile(
        r"(\b(?:1[0-9]{3}|20[0-2][0-9])\b|\bsi[èe]cles?\b|\bcommand[ée]\w*|\boffert\w*|\bl[ée]gu[ée]\w*|"
        r"\bacqui[st]\w*|\bcollection\b|\bprovenance\b|\bl[ée]gende\b|\bselon\b|\bd['’]apr[èe]s\b|\b[ée]vangile\w*|"
        r"\bbible\b|\bmythe\b|\bmythologi\w+|\b[ée]pisode\b|\br[ée]cit\b|\bhistoire\b|\bpeintre\b|\bsculpteur\b|"
        r"\bgraveur\b|\bdessinateur\b|\bartiste\b|\batelier\b|\b[ée]l[èe]ve\b|\bexpos[ée]\w*|\bsalon\b|"
        r"\battribu[ée]\w*|\br[ée]plique\b|\bcopie\b|\bversion\b)", re.I),
    "en": re.compile(
        r"(\b(?:1[0-9]{3}|20[0-2][0-9])\b|\bcentury\b|\bcommission\w*|\bgift\b|\bbequest\w*|\bacquired\b|"
        r"\bcollection\b|\bprovenance\b|\blegend\b|\baccording\b|\bstory\b|\bmyth\w*|\bgospel\w*|\bbible\b|"
        r"\bepisode\b|\btale\b|\bnarrative\b|\bhistory\b|\bpainter\b|\bsculptor\b|\bprintmaker\b|\bdraftsman\b|"
        r"\bartist\b|\bworkshop\b|\bstudio\b|\bpupil\b|\bexhibit\w*|\bsalon\b|\battributed\b|\breplica\b|"
        r"\bcopy\b|\bversion\b|\bborn\b|\bcareer\b|\bpatron\b)", re.I),
}


def nettoyer(brut):
    """R-TEXTE : réduction des espaces, retrait des balises HTML et des césures conditionnelles, C1 -> cp1252."""
    if brut is None:
        return ""
    if isinstance(brut, list):
        brut = " ".join(str(x) for x in brut)
    t = str(brut)
    t = re.sub(r"<[^>]+>", " ", t)
    t = html.unescape(t)
    t = t.replace("\u00ad", "")
    t = "".join(ch.encode("latin-1").decode("cp1252", "replace") if "\x80" <= ch <= "\x9f" else ch for ch in t)
    return " ".join(t.split())


def empreinte(texte):
    """EMPREINTES.tsv : sha256 du texte en minuscules, espaces réduits."""
    return hashlib.sha256(" ".join(texte.lower().split()).encode("utf-8")).hexdigest()


def http_json(url, essais=4):
    derniere = None
    for k in range(essais):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=90) as r:
                return json.load(r)
        except (urllib.error.URLError, json.JSONDecodeError, TimeoutError, ConnectionError) as e:
            derniere = e
            time.sleep(1.5 * (k + 1))
    raise RuntimeError(f"échec de la requête {url} : {derniere}")


# --- anglais : Cleveland -----------------------------------------------------------------------------------------
def pool_en(cache):
    """Toutes les œuvres CC0 des quatre types, avec leurs deux champs ; cache sur disque."""
    chemin = os.path.join(cache, "cleveland_pool.jsonl")
    if os.path.exists(chemin):
        with open(chemin, encoding="utf-8") as f:
            return [json.loads(l) for l in f]
    sortie, vus = [], set()
    for typ in CMA_TYPES:
        skip = 0
        partiel = os.path.join(cache, f"cleveland_{typ}.jsonl")
        if os.path.exists(partiel):
            with open(partiel, encoding="utf-8") as f:
                for l in f:
                    o = json.loads(l)
                    vus.add(o["id"])
                    sortie.append(o)
            continue
        debut = len(sortie)
        while True:
            u = CMA_API + "?" + urllib.parse.urlencode({
                "cc0": 1, "type": typ, "limit": 100, "skip": skip,
                "fields": "id,accession_number,url,type,share_license_status,wall_description,description"})
            d = http_json(u)["data"]
            if not d:
                break
            for o in d:
                if o.get("share_license_status") != "CC0" or o["id"] in vus or o.get("type") != typ:
                    continue
                vus.add(o["id"])
                sortie.append({"id": o["id"], "acc": o.get("accession_number"), "url": o.get("url"), "type": typ,
                               "wall": o.get("wall_description"), "desc": o.get("description")})
            skip += len(d)
            time.sleep(0.15)
        with open(partiel, "w", encoding="utf-8") as f:
            for o in sortie[debut:]:
                f.write(json.dumps(o, ensure_ascii=False) + "\n")
    with open(chemin, "w", encoding="utf-8") as f:
        for o in sortie:
            f.write(json.dumps(o, ensure_ascii=False) + "\n")
    return sortie


def candidats_en(pool):
    """Une ligne par (œuvre, champ) non exclu ; la strate suit R-STRATE."""
    out, stats = [], {"pool_oeuvres": len(pool), "wall_non_vide": 0, "desc_non_vide": 0,
                      "exclus_longueur": 0, "exclus_biblio": 0}
    for o in pool:
        for champ in ("wall", "desc"):
            t = nettoyer(o.get(champ))
            if not t:
                continue
            stats["wall_non_vide" if champ == "wall" else "desc_non_vide"] += 1
            if not (LONG_MIN <= len(t) <= LONG_MAX):
                stats["exclus_longueur"] += 1
                continue
            if RE_BIBLIO.search(t):
                stats["exclus_biblio"] += 1
                continue
            if champ == "wall":
                strate = "cartel"
            else:
                strate = "mixte" if (RE_M["en"].search(t) and RE_H["en"].search(t)) else "notice"
            out.append({"langue": "en", "strate": strate, "texte": t, "source": "Cleveland Museum of Art Open Access",
                        "id_oeuvre": o["acc"], "url": o["url"] or f"https://clevelandart.org/art/{o['acc']}",
                        "licence": LICENCE_EN, "champ_source": "wall_description" if champ == "wall" else "description",
                        "type_oeuvre": o["type"], "proxy_cartel": False})
    return out, stats


def _tirer_pool(pool, rng, vus):
    """Un pool de candidats : tri, mélange par rng, QUOTA_TYPE par type, puis complément sans contrainte de type."""
    pool.sort(key=lambda c: (c["id_oeuvre"] or "", c["champ_source"]))
    rng.shuffle(pool)
    pris = []
    par_type = {t: 0 for t in CMA_TYPES}
    for c in pool:      # phase 1 : quota par type
        h = empreinte(c["texte"])
        if len(pris) >= QUOTA_STRATE:
            break
        if par_type[c["type_oeuvre"]] < QUOTA_TYPE and h not in vus:
            par_type[c["type_oeuvre"]] += 1
            vus.add(h)
            pris.append(c)
    for c in pool:      # phase 2 : complément sans contrainte de type
        h = empreinte(c["texte"])
        if len(pris) >= QUOTA_STRATE:
            break
        if c not in pris and h not in vus:
            vus.add(h)
            pris.append(c)
    return pris


def tirer_en(cands, rng):
    """Par strate : QUOTA_TYPE par type, puis le reste sans contrainte de type ; ordre de tirage par rng.
    Renvoie (choisis, vus) ; vus = empreintes des textes tirés."""
    choisis, vus = [], set()
    for strate in ("cartel", "notice", "mixte"):
        pool = [c for c in cands if c["strate"] == strate]
        choisis.extend(_tirer_pool(pool, rng, vus))
    return choisis, vus


def candidats_cartel_proxy_en(cands):
    """Ajout daté 2026-12-20 : substitut du cartel anglais. Textes de description de LONG_MIN à CARTEL_EN_MAX caractères,
    avec un marqueur de monstration M ; la strate devient « cartel », proxy_cartel = true."""
    out = []
    for c in cands:
        if c["champ_source"] == "description" and len(c["texte"]) <= CARTEL_EN_MAX and RE_M["en"].search(c["texte"]):
            d = dict(c)
            d["strate"] = "cartel"
            d["proxy_cartel"] = True
            out.append(d)
    return out


def tirer_en_cartel_proxy(cands, vus):
    """Tirage des 40 textes du substitut ; générateur distinct de celui de tirer_en (même graine) ; les textes déjà tirés
    en notice ou mixte (empreintes de vus) sont écartés."""
    pool = candidats_cartel_proxy_en(cands)
    return _tirer_pool(pool, random.Random(f"{SEED}/en/cartel_proxy"), vus), len(pool)


# --- français : POP / Joconde ------------------------------------------------------------------------------------
class PopCache:
    def __init__(self, cache):
        self.chemin = os.path.join(cache, "pop_joconde_requetes.jsonl")
        self.d = {}
        if os.path.exists(self.chemin):
            with open(self.chemin, encoding="utf-8") as f:
                for l in f:
                    r = json.loads(l)
                    self.d[r["cle"]] = r["val"]
        self.reseau = 0

    def requete(self, domaine, region, frm, size):
        cle = f"{domaine}|{region}|{frm}|{size}"
        if cle in self.d:
            return self.d[cle]
        p = [("bases[]", "joconde"), ("size", size), ("from", frm), ("facets[ed_domaine][]", domaine)]
        if region:
            p.append(("facets[ed_region][]", region))
        j = http_json(POP_API + "?" + urllib.parse.urlencode(p))
        self.reseau += 1
        val = {"total": j.get("total", 0), "hits": []}
        for h in j.get("hits", []):
            s = h["_source"]
            val["hits"].append({k: s.get(k) for k in ("REF", "DESC", "HIST", "REPR", "DOMN")})
        self.d[cle] = val
        with open(self.chemin, "a", encoding="utf-8") as f:
            f.write(json.dumps({"cle": cle, "val": val}, ensure_ascii=False) + "\n")
        time.sleep(0.2)
        return val


def classer_fr(s, domaine):
    """R-TEXTE, R-EXCL, R-STRATE pour une notice Joconde ; renvoie un candidat ou la raison d'exclusion."""
    repr_ = s.get("REPR") or []
    repr_txt = " ".join(repr_) if isinstance(repr_, list) else str(repr_)
    if not repr_txt.strip() or "abstrai" in repr_txt.lower():
        return "non_figuratif"
    desc, hist = nettoyer(s.get("DESC")), nettoyer(s.get("HIST"))
    if not desc:
        return "desc_vide"
    texte = desc + (" " + hist if hist else "")
    if not (LONG_MIN <= len(texte) <= LONG_MAX):
        return "longueur"
    if RE_BIBLIO.search(texte):
        return "biblio"
    m = bool(RE_M["fr"].search(desc))
    if not hist and len(texte) <= CARTEL_FR_MAX and m:
        strate = "cartel"
    elif m and (RE_H["fr"].search(texte) or hist):
        strate = "mixte"
    else:
        strate = "notice"
    return {"langue": "fr", "strate": strate, "texte": texte, "source": "POP, base Joconde (ministère de la Culture)",
            "id_oeuvre": s["REF"], "url": f"https://pop.culture.gouv.fr/notice/joconde/{s['REF']}",
            "licence": LICENCE_FR, "champ_source": "DESC+HIST" if hist else "DESC", "type_oeuvre": domaine,
            "proxy_cartel": strate == "cartel"}


def tirer_fr(cache, rng):
    pc = PopCache(cache)
    cellules, couverture = {}, {}
    for d in POP_DOMAINES:
        tot = pc.requete(d, None, 0, 0)["total"]
        cells, somme = [], 0
        for r in POP_REGIONS:
            n = pc.requete(d, r, 0, 0)["total"]
            if n:
                cells.append((r, n))
                somme += n
        cellules[d] = cells
        couverture[d] = {"total_domaine": tot, "somme_cellules_region": somme,
                         "atteignable": sum(min(n, FENETRE_MAX) for _, n in cells)}
    pris = {s: [] for s in ("cartel", "notice", "mixte")}
    par_type = {s: {d: 0 for d in POP_DOMAINES} for s in pris}
    vus_ref, vus_h = set(), set()
    rejets, requetes = {}, 0

    def plein():
        return all(len(v) >= QUOTA_STRATE for v in pris.values())

    while not plein() and requetes < MAX_REQUETES_FR:
        requetes += 1
        d = rng.choice(POP_DOMAINES)
        poids = [min(n, FENETRE_MAX) for _, n in cellules[d]]
        region = rng.choices([r for r, _ in cellules[d]], weights=poids)[0]
        n = dict(cellules[d])[region]
        frm = rng.randrange(0, min(n, FENETRE_MAX))
        for s in pc.requete(d, region, frm, 1)["hits"]:
            c = classer_fr(s, d)
            if isinstance(c, str):
                rejets[c] = rejets.get(c, 0) + 1
                continue
            h = empreinte(c["texte"])
            if s["REF"] in vus_ref or h in vus_h:
                rejets["doublon"] = rejets.get("doublon", 0) + 1
                continue
            st = c["strate"]
            if len(pris[st]) >= QUOTA_STRATE:
                rejets["strate_pleine"] = rejets.get("strate_pleine", 0) + 1
                continue
            if requetes <= BASCULE_PHASE2_FR and par_type[st][d] >= QUOTA_TYPE:
                rejets["type_plein"] = rejets.get("type_plein", 0) + 1
                continue
            par_type[st][d] += 1
            vus_ref.add(s["REF"])
            vus_h.add(h)
            pris[st].append(c)
    info = {"requetes_de_tirage": requetes, "requetes_pop_distinctes": len(pc.d), "rejets": rejets,
            "couverture_cellules": couverture}
    return [c for st in ("cartel", "notice", "mixte") for c in pris[st]], info


# --- sortie ------------------------------------------------------------------------------------------------------
def ecrire(sortie, corpus):
    for c in corpus:
        c["genre"] = "cartel" if c["strate"] == "cartel" else "notice"
        c["date_extraction"] = DATE
    compteurs = {}
    for c in corpus:
        k = (c["langue"], c["strate"])
        compteurs[k] = compteurs.get(k, 0) + 1
        c["id"] = f"{c['langue']}-{c['strate']}-{compteurs[k]:03d}"
    ordre = ["id", "langue", "strate", "genre", "texte", "source", "id_oeuvre", "url", "licence", "date_extraction",
             "champ_source", "type_oeuvre", "proxy_cartel"]
    with open(os.path.join(sortie, "corpus.jsonl"), "w", encoding="utf-8") as f:
        for c in corpus:
            f.write(json.dumps({k: c[k] for k in ordre}, ensure_ascii=False) + "\n")
    for langue in ("en", "fr"):
        for genre in ("cartel", "notice"):
            with open(os.path.join(sortie, f"entree_moteur_{langue}_{genre}.jsonl"), "w", encoding="utf-8") as f:
                for c in corpus:
                    if c["langue"] == langue and c["genre"] == genre:
                        f.write(json.dumps({"id": c["id"], "texte": c["texte"], "langue": langue, "genre": genre},
                                           ensure_ascii=False) + "\n")
    with open(os.path.join(sortie, "EMPREINTES.tsv"), "w", encoding="utf-8") as f:
        f.write("id\tsha256_texte_normalise\n")
        for c in corpus:
            f.write(f"{c['id']}\t{empreinte(c['texte'])}\n")
    return {f"{l}/{s}": n for (l, s), n in sorted(compteurs.items())}


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sortie = sys.argv[1]
    cache = sys.argv[2] if len(sys.argv) > 2 else os.path.join(sortie, "cache")
    os.makedirs(cache, exist_ok=True)
    os.makedirs(sortie, exist_ok=True)
    cands_en, stats_en = candidats_en(pool_en(cache))
    en, vus_en = tirer_en(cands_en, random.Random(f"{SEED}/en"))
    en_cartel, n_cartel_proxy = tirer_en_cartel_proxy(cands_en, vus_en)
    en = en + en_cartel
    stats_en["candidats_par_strate"] = {s: sum(1 for c in cands_en if c["strate"] == s)
                                        for s in ("cartel", "notice", "mixte")}
    stats_en["candidats_cartel_proxy_description"] = n_cartel_proxy
    fr, info_fr = tirer_fr(cache, random.Random(f"{SEED}/fr"))
    comptes = ecrire(sortie, en + fr)
    types = {}
    for c in en + fr:
        k = f"{c['langue']}/{c['strate']}/{c['type_oeuvre']}"
        types[k] = types.get(k, 0) + 1
    with open(os.path.join(sortie, "comptes.json"), "w", encoding="utf-8") as f:
        json.dump({"graine": SEED, "date_extraction": DATE, "comptes": comptes, "par_type": dict(sorted(types.items())),
                   "en": stats_en, "fr": info_fr}, f, ensure_ascii=False, indent=1)
    print(json.dumps(comptes, ensure_ascii=False))


if __name__ == "__main__":
    main()
