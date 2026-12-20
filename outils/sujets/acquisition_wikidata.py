#!/usr/bin/env python3
"""Acquisition figée de données Wikidata pour le canal des sujets (docs/CANAL_SUJETS.md, § 3 L2 et § 8 X-norm).

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : ce script n'est pas un composant du moteur. Il
acquiert des données externes (service SPARQL de Wikidata) et les fige sur disque, hors du moteur et hors du dépôt de
données de banc. Python (bibliothèque standard seule) est retenu pour cet usage d'acquisition réseau ; le moteur
lira seulement les fichiers figés produits ici. Aucun lien avec l'interpréteur de référence, l'oracle ni un banc.

Cinq sous-commandes, chacune rejouable depuis un cache local :

  l2      extrait L2, version 2 (20/12, docs/CANAL_SUJETS.md, § 7 bis) : éléments munis de P1257 (notation Iconclass)
          dans les divisions 7, 8, 9 (dont 94 à 98), 11H/11HH, avec libellés et alias fr et en ET le champ `classes`
          (QID P31 de l'élément). Sortie : extrait_v2_2026-12-20.jsonl + MANIFESTE_v2_2026-12-20.json. La version 1
          (extrait.jsonl, MANIFESTE.json, sans `classes`) est gardée intacte à côté ; elle n'est plus réécrite.
  xnorm   corpus X-norm, version 1 (17:26 UTC) : œuvres de 13 classes (P31 direct) dont P921 pointe vers un élément à
          P1257 dans les mêmes divisions. Gardé tel quel (rejeu identique du dossier .../xnorm/).
  xnorm2  corpus X-norm, version 2 (§ 7 bis, élargi) : œuvres d'art visuel de toute classe (P31/P279* de Q4502142)
          dont P921 OU P180 pointe vers un élément à P1257 dans ces divisions. Sortie : dossier .../xnorm_v2/ (corpus,
          entree_sujets.jsonl, cle_SCELLEE_xnorm.jsonl, PROTOCOLE.md, EMPREINTES.tsv, comptes.json).
  classes-oeuvre  liste fermée des classes d'œuvre rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D6) :
          chaque classe P31 distincte de l'extrait est testée (égale ou P279* de Q4502142 ou de l'une des 17 classes de
          la liste fermée du manifeste v2). Sortie : classes_oeuvre_2026-12-20.json + MANIFESTE_classes_oeuvre_2026-12-20.json
          (cache de l'extrait L2, partagé avec la commande l2). Ne lit que l'extrait et Wikidata.
  classes-sujet  liste fermée des classes de sujet rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D14) :
          chaque classe P31 distincte de l'extrait est testée (égale ou P279* de l'une des 6 racines de sujet : Q5, Q4271324,
          Q95074, Q178885, Q1190554, Q1406161). Sortie : classes_sujet_2026-12-20.json + MANIFESTE_classes_sujet_2026-12-20.json
          (même cache). Ne lit que l'extrait, la liste classes_oeuvre déjà figée (pour les comptes combinés) et Wikidata.

Chaque commande accepte --hors-ligne : aucune requête réseau, tout vient du cache (échec explicite si une requête
manque ; aucun repli silencieux). Sans cette option, une requête absente du cache est envoyée (politesse : pause entre
requêtes, reprise avec attente sur 429/5xx), puis mise en cache avec sa date.

Aucune information personnelle dans les requêtes : l'agent utilisateur est générique.
"""
import argparse
import datetime
import hashlib
import json
import os
import random
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request

POINT_ACCES = "https://query.wikidata.org/sparql"
AGENT_UTILISATEUR = "corpus-fige-client/1.0 (acquisition de donnees ouvertes, requetes par tranches)"
PAUSE_S = 2.0

RACINES_L2 = ["7", "8", "9", "11H"]  # 9 contient 94 à 98 ; 11H contient 11HH (préfixes de P1257)
LANGUES = ("fr", "en")
TAILLE_MAX_TRANCHE = 1500  # nombre maximal de valeurs P1257 par tranche d'extraction

DOSSIER_L2 = "/home/user/donnees/ressources/wikidata_iconclass_2012"
DOSSIER_XNORM = "/home/user/donnees/etudes/chantier_r_2012/xnorm"

VERSION_L2 = "v2_2026-12-20"
FICHIER_L2_V1 = "extrait.jsonl"  # version 1 (sans `classes`), gardée intacte
FICHIER_L2 = f"extrait_{VERSION_L2}.jsonl"
MANIFESTE_L2 = f"MANIFESTE_{VERSION_L2}.json"

DOSSIER_XNORM_V2 = "/home/user/donnees/etudes/chantier_r_2012/xnorm_v2"
GRAINE_XNORM = "xnorm_2012_v1"
GRAINE_XNORM_V2 = "xnorm_2012_v2"
N_CIBLE_V2 = 200
RACINE_ART_VISUEL = "Q4502142"  # « œuvre d'art visuel » (visual artwork) ; classes = P31/P279* de cette racine

# Classes d'œuvre de la liste fermée de docs/CANAL_SUJETS.md, § 7 bis (L2 sans titres d'œuvres), en QID Wikidata.
# Règle de choix des QID (écrite avant le décompte) : pour chaque nom de la liste, le QID dont le libellé anglais
# est ce nom et qui porte le plus d'instances (P31 direct) ; plus, pour un nom qui a en français un second élément de
# même sens et d'au moins 50 instances, ce second élément. Pas de sous-classes (P31 direct, comme au § 7 bis).
# Libellés et nombres d'instances vérifiés par requête de contrôle le 2026-12-20 (hors cache, non rejouée).
CLASSES_OEUVRE_L2 = [
    ("peinture", "Q3305213", "painting"),
    ("dessin", "Q93184", "drawing"),
    ("estampe", "Q11060274", "print"),
    ("sculpture", "Q860861", "sculpture"),
    ("fresque", "Q22669139", "fresco"),
    ("vitrail", "Q1473346", "stained glass (vitrail)"),
    ("vitrail", "Q21061279", "stained-glass window (verrière)"),
    ("tapisserie", "Q184296", "tapestry"),
    ("manuscrit enluminé", "Q48498", "illuminated manuscript"),
    ("miniature", "Q282129", "miniature"),
    ("relief", "Q245117", "relief sculpture (relief)"),
    ("relief", "Q14562306", "bas-relief"),
    ("icône", "Q132137", "icon"),
    ("retable", "Q15711026", "altarpiece (retable)"),
    ("retable", "Q3714446", "retable (retable)"),
    ("gravure", "Q11835431", "engraving"),
    ("photographie", "Q125191", "photograph"),
]

N_CIBLE = 300
N_FR_CIBLE = 150

# Classes d'œuvres d'art de X-norm (instance de, P31 direct ; pas de sous-classes : choix écrit AVANT la mesure).
CLASSES_ART = {
    "Q3305213": "painting",
    "Q93184": "drawing",
    "Q11060274": "print",
    "Q860861": "sculpture",
    "Q18218093": "etching print",
    "Q22669139": "fresco",
    "Q132137": "icon",
    "Q133067": "mosaic",
    "Q184296": "tapestry",
    "Q44740228": "wall hanging",
    "Q104438958": "lost painting",
    "Q5299612": "double-sided painting",
    "Q15727816": "painting series",
}


# ---------------------------------------------------------------------------------------------------------------
# Accès SPARQL avec cache

class Cache:
    def __init__(self, dossier, hors_ligne):
        self.dossier = dossier
        self.hors_ligne = hors_ligne
        os.makedirs(dossier, exist_ok=True)
        self.dernier = 0.0
        self.n_reseau = 0

    def chemin(self, requete):
        h = hashlib.sha256(requete.encode("utf-8")).hexdigest()
        return os.path.join(self.dossier, h[:24] + ".json")

    def interroger(self, requete):
        """Retourne (reponse_json, date_utc, sha256_reponse). Le cache est la source de vérité."""
        p = self.chemin(requete)
        if os.path.exists(p):
            with open(p, encoding="utf-8") as f:
                e = json.load(f)
            if e["requete"] != requete:
                raise RuntimeError("collision de cache : " + p)
            return json.loads(e["reponse_texte"]), e["date_utc"], hashlib.sha256(e["reponse_texte"].encode()).hexdigest()
        if self.hors_ligne:
            raise RuntimeError("requête absente du cache en mode hors ligne : " + requete[:200])
        texte = self._reseau(requete)
        date = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        json.loads(texte)  # valide avant d'écrire
        entree = {"requete": requete, "date_utc": date, "reponse_texte": texte}
        tmp = p + ".tmp"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(entree, f, ensure_ascii=False)
        os.replace(tmp, p)
        return json.loads(texte), date, hashlib.sha256(texte.encode()).hexdigest()

    def _reseau(self, requete):
        url = POINT_ACCES + "?" + urllib.parse.urlencode({"query": requete})
        attente = 10.0
        for essai in range(8):
            reste = PAUSE_S - (time.time() - self.dernier)
            if reste > 0:
                time.sleep(reste)
            req = urllib.request.Request(url, headers={
                "Accept": "application/sparql-results+json", "User-Agent": AGENT_UTILISATEUR})
            try:
                with urllib.request.urlopen(req, timeout=150) as r:
                    texte = r.read().decode("utf-8")
                self.dernier = time.time()
                self.n_reseau += 1
                return texte
            except urllib.error.HTTPError as e:
                self.dernier = time.time()
                if e.code in (429, 500, 502, 503, 504):
                    ra = e.headers.get("Retry-After")
                    time.sleep(float(ra) if ra and ra.isdigit() else attente)
                    attente *= 2
                    continue
                raise
            except (urllib.error.URLError, TimeoutError, ConnectionError):
                self.dernier = time.time()
                time.sleep(attente)
                attente *= 2
        raise RuntimeError("échec répété de la requête : " + requete[:200])


def lit(b, k):
    return b[k]["value"] if k in b else None


def qid(uri):
    return uri.rsplit("/", 1)[-1]


def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def sha_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


def ecrire_jsonl(chemin, lignes):
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        for l in lignes:
            f.write(json.dumps(l, ensure_ascii=False, sort_keys=True) + "\n")


# ---------------------------------------------------------------------------------------------------------------
# Tâche 1 : extrait L2

def requete_enfants(prefixe):
    """Répartition des valeurs P1257 de préfixe donné selon le caractère suivant ('' = valeur égale au préfixe)."""
    n = len(prefixe)
    return (
        "SELECT ?k (COUNT(*) AS ?n) WHERE { ?item wdt:P1257 ?c . "
        f'FILTER(STRSTARTS(?c, "{esc(prefixe)}")) '
        f"BIND(SUBSTR(?c, {n + 1}, 1) AS ?k) }} GROUP BY ?k ORDER BY ?k"
    )


def requete_tranche(prefixe, exact):
    filtre = f'FILTER(?c = "{esc(prefixe)}")' if exact else f'FILTER(STRSTARTS(?c, "{esc(prefixe)}"))'
    return (
        "SELECT ?item ?c ?langue ?type ?txt WHERE { ?item wdt:P1257 ?c . " + filtre + " "
        '{ ?item rdfs:label ?txt . BIND("label" AS ?type) } UNION '
        '{ ?item skos:altLabel ?txt . BIND("alias" AS ?type) } '
        'BIND(LANG(?txt) AS ?langue) FILTER(?langue IN ("fr", "en")) }'
    )


def requete_compte_tranche(prefixe, exact):
    filtre = f'FILTER(?c = "{esc(prefixe)}")' if exact else f'FILTER(STRSTARTS(?c, "{esc(prefixe)}"))'
    return ("SELECT (COUNT(*) AS ?n) (COUNT(DISTINCT ?item) AS ?ni) WHERE { ?item wdt:P1257 ?c . " + filtre + " }")


def requete_classes_tranche(prefixe, exact):
    """Classes (P31) des éléments d'une tranche de notations (docs/CANAL_SUJETS.md, § 7 bis)."""
    filtre = f'FILTER(?c = "{esc(prefixe)}")' if exact else f'FILTER(STRSTARTS(?c, "{esc(prefixe)}"))'
    return "SELECT DISTINCT ?item ?k WHERE { ?item wdt:P1257 ?c . " + filtre + " ?item wdt:P31 ?k }"


def decouper(cache, prefixe, tranches, requetes_log):
    """Découpe récursive en tranches de taille bornée. Une tranche = (préfixe, exact)."""
    rep, date, sha = cache.interroger(requete_enfants(prefixe))
    requetes_log.append(requete_enfants(prefixe))
    for b in rep["results"]["bindings"]:
        k = lit(b, "k")
        n = int(lit(b, "n"))
        if k == "":
            tranches.append((prefixe, True))
        elif n <= TAILLE_MAX_TRANCHE:
            tranches.append((prefixe + k, False))
        else:
            decouper(cache, prefixe + k, tranches, requetes_log)


def division(notation):
    if notation.startswith("11HH"):
        return "11HH"
    if notation.startswith("11H"):
        return "11H"
    if notation[:1] == "9" and notation[:2] in ("94", "95", "96", "97", "98"):
        return "94-98"
    if notation[:1] == "9":
        return "9(hors 94-98)"
    return notation[:1]


def tache_l2(hors_ligne):
    """Extrait L2 version 2 : v1 + champ `classes` (QID P31, triés numériquement) ; décompte par classe d'œuvre.

    Règle citée : docs/CANAL_SUJETS.md, § 3 (L2 : libellés et alias fr/en des éléments à P1257 dans les divisions) et
    § 7 bis (L2 sans titres d'œuvres : liste fermée de classes d'œuvre, exclusion et décompte ; le filtre est fait par
    le constructeur de table, pas ici)."""
    cache = Cache(os.path.join(DOSSIER_L2, "cache"), hors_ligne)
    os.makedirs(DOSSIER_L2, exist_ok=True)
    tranches, log = [], []
    for r in RACINES_L2:
        decouper(cache, r, tranches, log)
    tranches = sorted(set(tranches))
    lignes, dates, comptes_attendus = set(), [], []
    n_notations_total = 0
    classes_de = {}  # qid -> {classes P31}
    dates_classes = []
    for (p, exact) in tranches:
        q = requete_tranche(p, exact)
        rep, date, sha = cache.interroger(q)
        log.append(q)
        dates.append(date)
        for b in rep["results"]["bindings"]:
            lignes.add((qid(lit(b, "item")), lit(b, "c"), lit(b, "langue"), lit(b, "txt"), lit(b, "type")))
        qc = requete_compte_tranche(p, exact)
        repc, datec, _ = cache.interroger(qc)
        log.append(qc)
        dates.append(datec)
        bc = repc["results"]["bindings"][0]
        n_notations_total += int(lit(bc, "n"))
        qk = requete_classes_tranche(p, exact)
        repk, datek, _ = cache.interroger(qk)
        log.append(qk)
        dates_classes.append(datek)
        for b in repk["results"]["bindings"]:
            classes_de.setdefault(qid(lit(b, "item")), set()).add(qid(lit(b, "k")))
    cle_num = lambda q: int(q[1:])
    classes_tri = {q: sorted(ks, key=cle_num) for q, ks in classes_de.items()}
    triees = sorted(lignes, key=lambda t: (int(t[0][1:]), t[1], t[2], 0 if t[4] == "label" else 1, t[3]))
    sortie = os.path.join(DOSSIER_L2, FICHIER_L2)
    ecrire_jsonl(sortie, [{"qid": q, "notation": n, "langue": l, "libelle": t, "type": ty,
                           "classes": classes_tri.get(q, [])} for (q, n, l, t, ty) in triees])
    # comptes de la version 1 (inchangés)
    par_div = {}
    couples_div = {}
    for (q, n, l, t, ty) in triees:
        d = division(n)
        par_div.setdefault(d, {}).setdefault(l, {"label": 0, "alias": 0})[ty] += 1
        couples_div.setdefault(d, set()).add((q, n))
    couples = {(q, n) for (q, n, l, t, ty) in triees}
    elements = {q for q, _ in couples}
    # Décompte par classe d'œuvre de la liste fermée (§ 7 bis) : éléments de l'extrait (ceux qui ont une ligne), et
    # tous les éléments à P1257 des divisions vus par les requêtes de classes (y compris sans libellé fr/en).
    tous = set(classes_tri)
    par_qid_classe = {}
    par_nom_classe = {}
    for nom, k, _ in CLASSES_OEUVRE_L2:
        ens = {q for q in elements if k in classes_tri.get(q, [])}
        ens_tous = {q for q in tous if k in classes_tri[q]}
        par_qid_classe[k] = {"nom": nom, "elements_de_l_extrait": len(ens), "elements_toutes_notations_P1257": len(ens_tous)}
    for nom in dict.fromkeys(n for n, _, _ in CLASSES_OEUVRE_L2):
        ks = {k for n, k, _ in CLASSES_OEUVRE_L2 if n == nom}
        par_nom_classe[nom] = {
            "elements_de_l_extrait": len({q for q in elements if ks & set(classes_tri.get(q, []))}),
            "elements_toutes_notations_P1257": len({q for q in tous if ks & set(classes_tri[q])})}
    ks_tous = {k for _, k, _ in CLASSES_OEUVRE_L2}
    exclus = {q for q in elements if ks_tous & set(classes_tri.get(q, []))}
    exclus_tous = {q for q in tous if ks_tous & set(classes_tri[q])}
    comptes_classes = {
        "elements_de_l_extrait": len(elements),
        "elements_exclus_par_classe_d_oeuvre": len(exclus),
        "elements_conserves": len(elements) - len(exclus),
        "elements_de_l_extrait_sans_aucune_P31": len({q for q in elements if not classes_tri.get(q)}),
        "elements_toutes_notations_P1257_vus_par_les_requetes_de_classes": len(tous),
        "elements_exclus_parmi_ces_derniers": len(exclus_tous),
        "par_nom_de_classe": par_nom_classe,
        "par_qid_de_classe": par_qid_classe,
        "note": "un élément de plusieurs classes est compté dans chacune ; « exclus » compte chaque élément une fois",
    }
    comptes = {
        "lignes_total": len(triees),
        "elements_distincts": len(elements),
        "couples_element_notation_avec_libelle": len(couples),
        "couples_element_notation_comptes_par_les_tranches": n_notations_total,
        "couples_element_notation_sans_libelle_fr_en": n_notations_total - len(couples),
        "par_division_et_langue": {d: {l: v for l, v in sorted(par_div[d].items())} for d in sorted(par_div)},
        "couples_par_division": {d: len(couples_div[d]) for d in sorted(couples_div)},
        "par_langue": {l: sum(v[l]["label"] + v[l]["alias"] for v in par_div.values() if l in v) for l in LANGUES},
        "par_type": {ty: sum(1 for t in triees if t[4] == ty) for ty in ("label", "alias")},
        "tranches": len(tranches),
        "classes_d_oeuvre": comptes_classes,
    }
    vu, req_exactes = set(), []
    for q in log:
        if q not in vu:
            vu.add(q)
            req_exactes.append(q)
    manifeste = {
        "version": VERSION_L2,
        "version_precedente": {
            "fichier": FICHIER_L2_V1, "manifeste": "MANIFESTE.json",
            "note": "v1 gardée intacte (sans le champ `classes`) ; la v2 s'en déduit en ajoutant `classes` (vérifié)."},
        "objet": "Extrait L2 : éléments Wikidata munis de P1257 (notation Iconclass) dans les divisions 7, 8, 9 (dont 94 à 98), 11H, 11HH ; libellés et alias fr et en ; champ `classes` = QID des P31 de l'élément (docs/CANAL_SUJETS.md, § 3 L2 et § 7 bis).",
        "source": "Wikidata, service SPARQL " + POINT_ACCES,
        "licence": "CC0 1.0 (données de Wikidata)",
        "date_premiere_requete_utc": min(dates) if dates else None,
        "date_derniere_requete_utc": max(dates + dates_classes) if dates else None,
        "date_requetes_de_classes_utc": [min(dates_classes), max(dates_classes)] if dates_classes else None,
        "propriete": "P1257 (Iconclass notation), valeurs de rang non déprécié (wdt:) ; classes : P31 non déprécié (wdt:)",
        "prefixes_notation": RACINES_L2,
        "langues": list(LANGUES),
        "taille_max_tranche_notations": TAILLE_MAX_TRANCHE,
        "format_ligne": ["qid", "notation", "langue", "libelle", "type(label|alias)", "classes(liste de QID P31, triée par numéro de QID ; [] si aucune)"],
        "tri": "qid (numérique), notation, langue, label avant alias, libellé",
        "classes_d_oeuvre_liste_fermee": {
            "reference": "docs/CANAL_SUJETS.md, § 7 bis (liste fermée : peinture, dessin, estampe, sculpture, fresque, vitrail, tapisserie, manuscrit enluminé, miniature, relief, icône, retable, gravure, photographie)",
            "regle_de_choix_des_qid": "le QID de libellé anglais égal au nom, le plus instancié (P31 direct) ; plus un second élément de même sens en français s'il a au moins 50 instances ; pas de sous-classes (P31 direct)",
            "qid": [{"classe": n, "qid": k, "libelle": lb} for n, k, lb in CLASSES_OEUVRE_L2],
            "filtre": "non appliqué ici : le constructeur de table exclut (et compte) les éléments dont `classes` rencontre cette liste",
        },
        "comptes": comptes,
        "fichier": FICHIER_L2,
        "sha256_extrait": sha_fichier(sortie),
        "nombre_requetes": len(req_exactes),
        "requetes_exactes": req_exactes,
        "rejeu": "python3 -I outils/sujets/acquisition_wikidata.py l2 --hors-ligne (depuis le cache local cache/, sans réseau ; sortie identique à l'octet)",
        "limites": [
            "Seuls les libellés et alias dont l'étiquette de langue est exactement 'fr' ou 'en' sont retenus (pas fr-ca, en-gb...).",
            "Les éléments sans libellé ni alias fr/en n'ont aucune ligne ; ils sont comptés à part.",
            "Un même élément peut porter plusieurs notations P1257 : une ligne par couple (élément, notation) ; `classes` est celui de l'élément (répété sur ses lignes).",
            "Une valeur P1257 à la casse inhabituelle (minuscule) n'est pas retrouvée par le préfixe sensible à la casse.",
            "Données de Wikidata telles qu'à la date des requêtes ; non vérifiées contre Iconclass.",
            "Les classes sont les P31 directs : un élément instance d'une sous-classe de peinture (par exemple) n'est pas dans la classe de la liste ; ce choix est celui du § 7 bis (« instance (P31) d'une classe d'œuvre »).",
            "Les QID de la liste fermée ont été choisis par la règle ci-dessus ; un autre choix de QID pour un même nom (par exemple retirer l'un des seconds éléments) change les décomptes `par_qid_de_classe`, qui sont donnés séparément pour cela.",
            "Constat hors cache de la v1 (requêtes de contrôle du 2026-12-20, non rejouées) : la majorité des éléments portant P1257 dans ces divisions sont des ŒUVRES (24283 éléments instance de peinture Q3305213 sur environ 27400) ; les décomptes de `classes_d_oeuvre` les mesurent désormais depuis le cache.",
        ],
    }
    with open(os.path.join(DOSSIER_L2, MANIFESTE_L2), "w", encoding="utf-8") as f:
        json.dump(manifeste, f, ensure_ascii=False, indent=2, sort_keys=False)
        f.write("\n")
    print(json.dumps(comptes, ensure_ascii=False, indent=1))
    print("requetes réseau cette exécution :", cache.n_reseau)


# ---------------------------------------------------------------------------------------------------------------
# Tâche 2 : corpus X-norm

def valeurs_classes():
    return " ".join("wd:" + c for c in sorted(CLASSES_ART))


def requete_oeuvres():
    """Œuvres (classes de CLASSES_ART, P31 direct) dont un P921 pointe vers un élément à P1257 dans les divisions."""
    return (
        "SELECT DISTINCT ?w ?s ?c ?k WHERE { VALUES ?k { " + valeurs_classes() + " } "
        "?w wdt:P31 ?k . ?w wdt:P921 ?s . ?s wdt:P1257 ?c . "
        'FILTER(REGEX(?c, "^(7|8|9|11H)")) }'
    )


def requete_titres(qids):
    vals = " ".join("wd:" + q for q in qids)
    return (
        "SELECT ?w ?langue ?type ?txt WHERE { VALUES ?w { " + vals + " } "
        "{ ?w wdt:P1476 ?txt . BIND(\"P1476\" AS ?type) } UNION "
        "{ ?w rdfs:label ?txt . BIND(\"label\" AS ?type) } "
        'BIND(LANG(?txt) AS ?langue) FILTER(?langue IN ("fr", "en")) }'
    )


def requete_p921_total(qids):
    vals = " ".join("wd:" + q for q in qids)
    return "SELECT ?w (COUNT(DISTINCT ?t) AS ?n) WHERE { VALUES ?w { " + vals + " } ?w wdt:P921 ?t } GROUP BY ?w"


def norm_titre(t):
    t = unicodedata.normalize("NFC", t)
    t = t.replace("\u2019", "'").replace("\u02bc", "'")
    return re.sub(r"\s+", " ", t).strip().casefold()


def tache_xnorm(hors_ligne):
    cache = Cache(os.path.join(DOSSIER_XNORM, "cache"), hors_ligne)
    os.makedirs(DOSSIER_XNORM, exist_ok=True)
    q1 = requete_oeuvres()
    rep, date1, _ = cache.interroger(q1)
    oeuvres = {}
    for b in rep["results"]["bindings"]:
        w = qid(lit(b, "w"))
        o = oeuvres.setdefault(w, {"classes": set(), "sujets": set()})
        o["classes"].add(qid(lit(b, "k")))
        o["sujets"].add((qid(lit(b, "s")), lit(b, "c")))
    ids = sorted(oeuvres, key=lambda q: int(q[1:]))
    titres = {}  # w -> {langue: [(type, txt)]}
    dates = [date1]
    requetes = [q1]
    for i in range(0, len(ids), 100):
        q = requete_titres(ids[i:i + 100])
        r, d, _ = cache.interroger(q)
        dates.append(d)
        requetes.append(q)
        for b in r["results"]["bindings"]:
            titres.setdefault(qid(lit(b, "w")), {}).setdefault(lit(b, "langue"), []).append((lit(b, "type"), lit(b, "txt")))
    p921_total = {}
    for i in range(0, len(ids), 100):
        q = requete_p921_total(ids[i:i + 100])
        r, d, _ = cache.interroger(q)
        dates.append(d)
        requetes.append(q)
        for b in r["results"]["bindings"]:
            p921_total[qid(lit(b, "w"))] = int(lit(b, "n"))
    # Choix du titre par langue : P1476 prioritaire, sinon libellé ; plusieurs P1476 -> le plus petit (ordre de code).
    candidats = {"fr": [], "en": []}
    for w in ids:
        for l in LANGUES:
            ts = titres.get(w, {}).get(l, [])
            p = sorted(t for ty, t in ts if ty == "P1476")
            lb = sorted(t for ty, t in ts if ty == "label")
            if p:
                candidats[l].append((w, p[0], "P1476"))
            elif lb:
                candidats[l].append((w, lb[0], "label"))
    rng = random.Random(GRAINE_XNORM)  # graine textuelle : random.Random(str) est déterministe (sha512 de la graine)
    pris, titres_vus, corpus = set(), set(), []

    def tirer(langue, maximum):
        pool = list(candidats[langue])
        rng.shuffle(pool)
        n = 0
        for (w, t, src) in pool:
            if n >= maximum:
                break
            if w in pris:
                continue
            nt = norm_titre(t)
            if nt in titres_vus:
                continue
            pris.add(w)
            titres_vus.add(nt)
            corpus.append((w, langue, t, src))
            n += 1
        return n

    n_fr = tirer("fr", N_FR_CIBLE)
    n_en = tirer("en", N_CIBLE - n_fr)
    # Si le quota fr n'est pas atteint, le reste est en (déjà fait : N_CIBLE - n_fr). Si N_CIBLE n'est pas atteint
    # faute d'œuvres, le corpus est le maximum disponible.
    corpus.sort(key=lambda t: (t[1], int(t[0][1:])))
    lignes, entree, cle, emp = [], [], [], []
    for k, (w, l, t, src) in enumerate(corpus, 1):
        did = f"xnorm-{l}-{k:03d}"
        sujets = sorted(oeuvres[w]["sujets"])
        lignes.append({
            "id": did, "qid": w, "langue": l, "titre": t, "source_titre": src,
            "classes": sorted(oeuvres[w]["classes"]),
            "sujets": [{"qid": s, "notation": c} for s, c in sujets],
        })
        entree.append({"id": did, "langue": l, "titre": t})
        cle.append({"id": did, "qid": w, "p921_dans_les_divisions": [{"qid": s, "notation": c} for s, c in sujets],
                    "p921_total": p921_total.get(w)})
        emp.append((did, hashlib.sha256(norm_titre(t).encode("utf-8")).hexdigest()))
    D = DOSSIER_XNORM
    ecrire_jsonl(os.path.join(D, "corpus.jsonl"), lignes)
    ecrire_jsonl(os.path.join(D, "entree_sujets.jsonl"), entree)
    ecrire_jsonl(os.path.join(D, "cle_SCELLEE_xnorm.jsonl"), cle)
    with open(os.path.join(D, "EMPREINTES.tsv"), "w", encoding="utf-8", newline="\n") as f:
        f.write("id\tsha256_texte_normalise\n")
        for i, h in emp:
            f.write(f"{i}\t{h}\n")

    # Circularité mesurée sur l'extrait L2 (source commune) : le titre normalisé égale-t-il un libellé/alias du sujet ?
    circ = circularite(corpus, oeuvres)
    comptes = {
        "oeuvres_eligibles_distinctes": len(ids),
        "oeuvres_avec_titre_fr": len(candidats["fr"]),
        "oeuvres_avec_titre_en": len(candidats["en"]),
        "tires_fr": n_fr, "tires_en": n_en, "tires_total": len(corpus),
        "sujets_distincts_dans_corpus": len({s for w, *_ in corpus for s, _ in oeuvres[w]["sujets"]}),
        "oeuvres_a_plusieurs_sujets_dans_divisions": sum(1 for w, *_ in corpus if len(oeuvres[w]["sujets"]) > 1),
        "oeuvres_avec_p921_hors_divisions": sum(1 for w, *_ in corpus if (p921_total.get(w) or 0) > len({s for s, _ in oeuvres[w]["sujets"]})),
        "par_source_titre": {src: sum(1 for t in corpus if t[3] == src) for src in ("P1476", "label")},
        "par_classe": {c: sum(1 for w, *_ in corpus if c in oeuvres[w]["classes"]) for c in sorted(CLASSES_ART)},
        "par_division_du_sujet": circ.pop("par_division"),
        "circularite_titre_egal_libelle_sujet": circ,
    }
    manif = {"comptes": comptes, "dates_requetes_utc": [min(dates), max(dates)], "requetes": requetes}
    ecrire_protocole(D, comptes, manif, hors_ligne)
    # empreintes de fichiers : ajoutées au protocole
    print(json.dumps(comptes, ensure_ascii=False, indent=1))
    print("requetes réseau cette exécution :", cache.n_reseau)


def circularite(corpus, oeuvres):
    extrait = os.path.join(DOSSIER_L2, "extrait.jsonl")
    par_qid = {}
    if not os.path.exists(extrait):
        return {"extrait_L2_absent": True, "par_division": {}}
    with open(extrait, encoding="utf-8") as f:
        for l in f:
            o = json.loads(l)
            par_qid.setdefault(o["qid"], set()).add(norm_titre(o["libelle"]))
    egal = sans_libelle = 0
    div = {}
    for (w, l, t, src) in corpus:
        nt = norm_titre(t)
        libs = set()
        for s, c in oeuvres[w]["sujets"]:
            libs |= par_qid.get(s, set())
            div[division(c)] = div.get(division(c), 0) + 1
        if not libs:
            sans_libelle += 1
        elif nt in libs:
            egal += 1
    return {"titre_egal_libelle_ou_alias_du_sujet": egal, "oeuvres_dont_le_sujet_na_aucun_libelle_L2": sans_libelle,
            "total": len(corpus), "par_division": dict(sorted(div.items()))}


def ecrire_protocole(D, comptes, manif, hors_ligne):
    # Le texte du protocole est produit à la main dans PROTOCOLE.md ; ici seuls les comptes sont déposés dans
    # comptes.json, relu par le protocole.
    with open(os.path.join(D, "comptes.json"), "w", encoding="utf-8") as f:
        json.dump(manif, f, ensure_ascii=False, indent=2)
        f.write("\n")


# ---------------------------------------------------------------------------------------------------------------
# Tâche 3 : corpus X-norm, version 2 (docs/CANAL_SUJETS.md, § 7 bis, « X-norm »)
#
# Définition fixée AVANT toute mesure (aucun moteur, aucun banc n'a été ouvert) :
#   - œuvres : tout élément dont une classe P31 est P279* de « œuvre d'art visuel » (Q4502142), reflexive incluse ;
#   - sujet : P921 (sujet principal) OU P180 (dépeint) pointe vers un élément muni de P1257 dont la notation commence
#     par 7, 8, 9 (dont 94 à 98) ou 11H (dont 11HH) ; la clé garde P921 et P180 séparés ;
#   - titre : P1476 de la langue s'il existe, sinon libellé de la langue ; langues exactement `fr` et `en` ;
#   - tirage : graine « xnorm_2012_v2 », n cible 200, le français autant que possible (tous les titres fr
#     d'abord, tirés dans l'ordre d'un mélange gardé, puis l'anglais pour compléter) ;
#   - circularité : titre normalisé égal à un libellé ou alias fr/en (L2) d'un sujet de l'œuvre.

def requete_candidats_v2():
    return (
        "SELECT DISTINCT ?w ?p ?s ?c WHERE { VALUES ?p { wdt:P921 wdt:P180 } ?w ?p ?s . ?s wdt:P1257 ?c . "
        'FILTER(REGEX(?c, "^(7|8|9|11H)")) }'
    )


def requete_p31_v2(qids):
    vals = " ".join("wd:" + q for q in qids)
    return "SELECT ?w ?k WHERE { VALUES ?w { " + vals + " } ?w wdt:P31 ?k }"


def requete_sous_classe_v2(qids):
    vals = " ".join("wd:" + q for q in qids)
    return ("SELECT ?k WHERE { VALUES ?k { " + vals + " } ?k wdt:P279* ?t . FILTER(?t = wd:" + RACINE_ART_VISUEL + ") }")


def requete_libelles_classes_v2(qids):
    vals = " ".join("wd:" + q for q in qids)
    return ("SELECT ?k ?langue ?txt WHERE { VALUES ?k { " + vals + " } ?k rdfs:label ?txt . "
            'BIND(LANG(?txt) AS ?langue) FILTER(?langue IN ("fr", "en")) }')


def requete_totaux_v2(qids):
    vals = " ".join("wd:" + q for q in qids)
    return ("SELECT ?w ?p (COUNT(DISTINCT ?t) AS ?n) WHERE { VALUES ?w { " + vals + " } "
            "VALUES ?p { wdt:P921 wdt:P180 } ?w ?p ?t } GROUP BY ?w ?p")


def lots(liste, n):
    for i in range(0, len(liste), n):
        yield liste[i:i + n]


def libelles_l2():
    """Libellés/alias L2 normalisés par élément (v2 : avec classes). Échec explicite si l'extrait manque."""
    chemin = os.path.join(DOSSIER_L2, FICHIER_L2)
    if not os.path.exists(chemin):
        raise RuntimeError("extrait L2 v2 absent (lancer d'abord la commande l2) : " + chemin)
    libelles, classes = {}, {}
    with open(chemin, encoding="utf-8") as f:
        for l in f:
            o = json.loads(l)
            libelles.setdefault(o["qid"], set()).add(norm_titre(o["libelle"]))
            classes[o["qid"]] = set(o["classes"])
    return libelles, classes


def tache_xnorm2(hors_ligne):
    cache = Cache(os.path.join(DOSSIER_XNORM_V2, "cache"), hors_ligne)
    os.makedirs(DOSSIER_XNORM_V2, exist_ok=True)
    dates, requetes = [], []

    def interroger(q):
        r, d, _ = cache.interroger(q)
        dates.append(d)
        if q not in requetes:
            requetes.append(q)
        return r["results"]["bindings"]

    # A. candidats : (œuvre, propriété, sujet, notation), toute classe
    cand = {}  # w -> {"p921": set((s,c)), "p180": set((s,c))}
    for b in interroger(requete_candidats_v2()):
        w, p = qid(lit(b, "w")), qid(lit(b, "p")).lower()
        cand.setdefault(w, {"p921": set(), "p180": set()})[p].add((qid(lit(b, "s")), lit(b, "c")))
    tous = sorted(cand, key=lambda q: int(q[1:]))
    # B. classes P31 directes des candidats
    p31 = {}
    for lot in lots(tous, 100):
        for b in interroger(requete_p31_v2(lot)):
            p31.setdefault(qid(lit(b, "w")), set()).add(qid(lit(b, "k")))
    # C. quelles classes sont P279* de Q4502142 (par petits lots : la fermeture est coûteuse)
    toutes_classes = sorted({k for ks in p31.values() for k in ks}, key=lambda q: int(q[1:]))
    art = set()
    for lot in lots(toutes_classes, 5):
        for b in interroger(requete_sous_classe_v2(lot)):
            art.add(qid(lit(b, "k")))
    oeuvres = {w: cand[w] for w in tous if p31.get(w, set()) & art}
    ids = sorted(oeuvres, key=lambda q: int(q[1:]))
    classes_art_pool = sorted({k for w in ids for k in p31[w] & art}, key=lambda q: int(q[1:]))
    # libellés des classes retenues (lisibilité du protocole)
    lib_classes = {}
    for lot in lots(classes_art_pool, 100):
        for b in interroger(requete_libelles_classes_v2(lot)):
            lib_classes.setdefault(qid(lit(b, "k")), {})[lit(b, "langue")] = lit(b, "txt")
    # D. titres
    titres = {}
    for lot in lots(ids, 100):
        for b in interroger(requete_titres(lot)):
            titres.setdefault(qid(lit(b, "w")), {}).setdefault(lit(b, "langue"), []).append((lit(b, "type"), lit(b, "txt")))
    # E. totaux P921 / P180 (tous les sujets, dans les divisions ou non)
    totaux = {}
    for lot in lots(ids, 100):
        for b in interroger(requete_totaux_v2(lot)):
            totaux[(qid(lit(b, "w")), qid(lit(b, "p")).lower())] = int(lit(b, "n"))

    candidats = {"fr": [], "en": []}
    for w in ids:
        for l in LANGUES:
            ts = titres.get(w, {}).get(l, [])
            p = sorted(t for ty, t in ts if ty == "P1476")
            lb = sorted(t for ty, t in ts if ty == "label")
            if p:
                candidats[l].append((w, p[0], "P1476"))
            elif lb:
                candidats[l].append((w, lb[0], "label"))
    rng = random.Random(GRAINE_XNORM_V2)  # graine textuelle (sha512) : déterministe
    pris, titres_vus, corpus = set(), set(), []

    def tirer(langue, maximum):
        pool = list(candidats[langue])
        rng.shuffle(pool)
        n = 0
        for (w, t, src) in pool:
            if n >= maximum:
                break
            if w in pris:
                continue
            nt = norm_titre(t)
            if nt in titres_vus:
                continue
            pris.add(w)
            titres_vus.add(nt)
            corpus.append((w, langue, t, src))
            n += 1
        return n

    n_fr = tirer("fr", N_CIBLE_V2)           # le français autant que possible, jusqu'à la cible
    n_en = tirer("en", N_CIBLE_V2 - n_fr)    # l'anglais complète
    corpus.sort(key=lambda t: (t[1], int(t[0][1:])))

    libelles, classes_l2 = libelles_l2()
    liste_fermee = {k for _, k, _ in CLASSES_OEUVRE_L2}
    lignes, entree, cle, emp = [], [], [], []
    for k, (w, l, t, src) in enumerate(corpus, 1):
        did = f"xnorm2-{l}-{k:03d}"
        nt = norm_titre(t)
        o = oeuvres[w]
        sujets = {pr: sorted(o[pr]) for pr in ("p921", "p180")}
        circ_via, circ_table_via = [], []
        for pr in ("p921", "p180"):
            for s, c in sujets[pr]:
                if nt in libelles.get(s, set()):
                    circ_via.append(pr)
                    if not (classes_l2.get(s, set()) & liste_fermee):
                        circ_table_via.append(pr)
        circ_via, circ_table_via = sorted(set(circ_via)), sorted(set(circ_table_via))
        fmt = lambda pr: [{"qid": s, "notation": c} for s, c in sujets[pr]]
        lignes.append({
            "id": did, "qid": w, "langue": l, "titre": t, "source_titre": src,
            "classes": sorted(p31[w], key=lambda q: int(q[1:])),
            "classes_art_visuel": sorted(p31[w] & art, key=lambda q: int(q[1:])),
            "p921": fmt("p921"), "p180": fmt("p180"),
            "circulaire_L2": bool(circ_via), "circulaire_table": bool(circ_table_via),
        })
        entree.append({"id": did, "langue": l, "titre": t})
        cle.append({"id": did, "qid": w, "p921_dans_les_divisions": fmt("p921"), "p180_dans_les_divisions": fmt("p180"),
                    "p921_total": totaux.get((w, "p921"), 0), "p180_total": totaux.get((w, "p180"), 0),
                    "circulaire_L2_via": circ_via, "circulaire_table_via": circ_table_via})
        emp.append((did, hashlib.sha256(nt.encode("utf-8")).hexdigest()))
    D = DOSSIER_XNORM_V2
    ecrire_jsonl(os.path.join(D, "corpus.jsonl"), lignes)
    ecrire_jsonl(os.path.join(D, "entree_sujets.jsonl"), entree)
    ecrire_jsonl(os.path.join(D, "cle_SCELLEE_xnorm.jsonl"), cle)
    with open(os.path.join(D, "EMPREINTES.tsv"), "w", encoding="utf-8", newline="\n") as f:
        f.write("id\tsha256_texte_normalise\n")
        for i, h in emp:
            f.write(f"{i}\t{h}\n")

    def par_langue(pred):
        return {l: sum(1 for x in lignes if x["langue"] == l and pred(x)) for l in LANGUES}

    def par_prop(pred):
        a921 = lambda x: bool(x["p921"]) and pred(x)
        a180 = lambda x: bool(x["p180"]) and pred(x)
        seul921 = lambda x: bool(x["p921"]) and not x["p180"] and pred(x)
        seul180 = lambda x: bool(x["p180"]) and not x["p921"] and pred(x)
        deux = lambda x: bool(x["p921"]) and bool(x["p180"]) and pred(x)
        return {"avec_p921": sum(1 for x in lignes if a921(x)), "avec_p180": sum(1 for x in lignes if a180(x)),
                "p921_seul": sum(1 for x in lignes if seul921(x)), "p180_seul": sum(1 for x in lignes if seul180(x)),
                "p921_et_p180": sum(1 for x in lignes if deux(x))}

    cle_par_id = {c["id"]: c for c in cle}
    circ_p = {pr: sum(1 for c in cle if pr in c["circulaire_L2_via"]) for pr in ("p921", "p180")}
    comptes = {
        "candidats_toute_classe_distincts": len(tous),
        "oeuvres_d_art_visuel_eligibles_distinctes": len(ids),
        "classes_p31_distinctes_des_candidats": len(toutes_classes),
        "classes_p31_sous_classes_de_Q4502142": len(art),
        "oeuvres_avec_titre_fr": len(candidats["fr"]),
        "oeuvres_avec_titre_en": len(candidats["en"]),
        "oeuvres_avec_titre_fr_ou_en": len({w for l in LANGUES for w, _, _ in candidats[l]}),
        "tires_fr": n_fr, "tires_en": n_en, "tires_total": len(corpus), "cible": N_CIBLE_V2,
        "cible_atteinte": len(corpus) >= N_CIBLE_V2,
        "par_langue_et_propriete": {l: par_prop(lambda x, l=l: x["langue"] == l) for l in LANGUES},
        "par_propriete_total": par_prop(lambda x: True),
        "circulaires_titre_egal_libelle_ou_alias_L2_du_sujet": {
            "total": sum(1 for x in lignes if x["circulaire_L2"]),
            "par_langue": par_langue(lambda x: x["circulaire_L2"]),
            "par_propriete_de_l_egalite": circ_p,
            "dont_avec_un_sujet_non_exclu_par_la_liste_fermee_des_classes_d_oeuvre": {
                "total": sum(1 for x in lignes if x["circulaire_table"]),
                "par_langue": par_langue(lambda x: x["circulaire_table"])},
        },
        "sujets_distincts_dans_corpus": len({s["qid"] for x in lignes for s in x["p921"] + x["p180"]}),
        "oeuvres_avec_sujet_hors_divisions_ou_sans_p1257": sum(
            1 for x in lignes if (cle_par_id[x["id"]]["p921_total"] > len(x["p921"]) or cle_par_id[x["id"]]["p180_total"] > len(x["p180"]))),
        "par_source_titre": {src: sum(1 for t in corpus if t[3] == src) for src in ("P1476", "label")},
        "par_classe_p31_art_visuel": {
            k: {"nb_oeuvres_tirees": sum(1 for x in lignes if k in x["classes_art_visuel"]),
                "libelle": lib_classes.get(k, {})} for k in classes_art_pool
            if any(k in x["classes_art_visuel"] for x in lignes)},
        "par_division_du_sujet_oeuvre_sujet": {
            d: sum(1 for x in lignes for s in x["p921"] + x["p180"] if division(s["notation"]) == d)
            for d in sorted({division(s["notation"]) for x in lignes for s in x["p921"] + x["p180"]})},
    }
    manif = {"comptes": comptes, "dates_requetes_utc": [min(dates), max(dates)], "requetes": requetes}
    with open(os.path.join(D, "comptes.json"), "w", encoding="utf-8") as f:
        json.dump(manif, f, ensure_ascii=False, indent=2)
        f.write("\n")
    ecrire_protocole_v2(D, comptes, manif)
    print(json.dumps(comptes, ensure_ascii=False, indent=1))
    print("requetes réseau cette exécution :", cache.n_reseau)


def ecrire_protocole_v2(D, c, manif):
    emp = {f: sha_fichier(os.path.join(D, f)) for f in ("corpus.jsonl", "entree_sujets.jsonl", "cle_SCELLEE_xnorm.jsonl", "EMPREINTES.tsv")}
    cf = c["circulaires_titre_egal_libelle_ou_alias_L2_du_sujet"]
    reqs = manif["requetes"]
    exemples = [r for r in reqs if r.startswith("SELECT DISTINCT ?w ?p ?s ?c")]
    modeles = {
        "classes P31 des candidats (lots de 100)": next(r for r in reqs if r.startswith("SELECT ?w ?k WHERE")),
        "sous-classes de Q4502142 (lots de 5 classes)": next(r for r in reqs if r.startswith("SELECT ?k WHERE")),
        "titres (lots de 100)": next(r for r in reqs if r.startswith("SELECT ?w ?langue ?type ?txt")),
        "totaux P921/P180 par œuvre (lots de 100)": next(r for r in reqs if r.startswith("SELECT ?w ?p (COUNT")),
    }
    t = []
    t.append("# Corpus X-norm, version 2 (canal des sujets) : protocole\n")
    t.append(
        "Mesure hors banc du critère X-norm de `docs/CANAL_SUJETS.md` (§ 8, élargi par § 7 bis). Corpus produit par\n"
        "`outils/sujets/acquisition_wikidata.py xnorm2`, figé, rejouable hors ligne depuis `cache/` (rejeu vérifié :\n"
        "fichiers identiques à l'octet). Aucun banc du projet, aucune référence scellée, aucun moteur n'a été ouvert ou\n"
        "lancé. La version 1 (`../xnorm/`, 67 titres, P921 seul, 13 classes P31 directes) est gardée intacte.\n")
    t.append("## 1. Source, date, licence\n")
    t.append(
        f"Wikidata, service SPARQL (`https://query.wikidata.org/sparql`), données CC0. Requêtes du {manif['dates_requetes_utc'][0]} au\n"
        f"{manif['dates_requetes_utc'][1]}. Agent utilisateur générique, pause de 2 s entre requêtes. Les réponses brutes sont\n"
        "dans `cache/` (une entrée par requête, avec sa date).\n")
    t.append("## 2. Définition (écrite avant toute mesure)\n")
    t.append(
        "- **Œuvres** : tout élément dont une classe P31 est égale ou sous-classe (P279*) de « œuvre d'art visuel »\n"
        f"  (`wd:{RACINE_ART_VISUEL}`). La fermeture n'est pas calculée en une requête (elle dépasse le délai du service) :\n"
        "  les candidats sont recueillis sans condition de classe, leurs P31 directs sont lus, puis chaque classe distincte est\n"
        "  testée (`?k wdt:P279* wd:Q4502142`) par lots de 5.\n"
        "- **Sujet** : P921 (sujet principal) OU P180 (dépeint) pointe vers un élément muni de P1257 dont la notation commence\n"
        "  par 7, 8, 9 (dont 94 à 98) ou 11H (dont 11HH). La clé garde P921 et P180 **séparés** (`p921_dans_les_divisions`,\n"
        "  `p180_dans_les_divisions`, plus les totaux `p921_total`, `p180_total` hors divisions compris).\n"
        "- **Titre** : P1476 de la langue s'il existe, sinon libellé (`rdfs:label`) de la langue ; étiquettes exactement `fr` et\n"
        "  `en`. Plusieurs P1476 : le premier dans l'ordre des codes.\n"
        f"- **Tirage** : graine `{GRAINE_XNORM_V2}` (`random.Random(\"{GRAINE_XNORM_V2}\")`), n cible {N_CIBLE_V2}. Le français autant\n"
        "  que possible : candidats fr triés par qid, mélangés, pris dans cet ordre jusqu'à la cible ; l'anglais complète\n"
        "  (même générateur, mélange suivant). Une œuvre n'apparaît qu'une fois ; deux titres identiques (forme normalisée :\n"
        "  NFC, apostrophes U+2019/U+02BC → U+0027, espaces réduits, minuscules) : seul le premier tiré est gardé.\n"
        "  `id` = `xnorm2-<langue>-<rang>` (rang après tri par langue puis qid).\n"
        "- **Circularité** (source commune avec L2) : un titre est marqué `circulaire_L2` quand sa forme normalisée égale celle\n"
        "  d'un libellé ou alias fr/en, dans l'extrait L2 v2, d'un sujet de l'œuvre (P921 ou P180). `circulaire_table` : idem,\n"
        "  mais seulement pour un sujet **non exclu** par la liste fermée de classes d'œuvre de § 7 bis (c'est-à-dire un\n"
        "  libellé qui sera effectivement dans la table). La clé donne la ou les propriétés par lesquelles l'égalité a lieu.\n"
        "  L'égalité est celle de la forme normalisée ci-dessus, plus simple que la normalisation déclarée du canal (§ 4).\n")
    t.append("## 3. Requêtes (modèles ; texte intégral dans `comptes.json`, clé `requetes`)\n")
    t.append("Candidats (une requête, toute classe) :\n\n```\n" + exemples[0] + "\n```\n")
    for k, r in modeles.items():
        t.append(f"{k} :\n\n```\n{r[:600]}{' …' if len(r) > 600 else ''}\n```\n")
    t.append("## 4. Comptes\n")
    t.append("```json\n" + json.dumps({k: v for k, v in c.items() if k not in ("par_classe_p31_art_visuel",)}, ensure_ascii=False, indent=1) + "\n```\n")
    t.append(
        f"Classes P31 des œuvres tirées (QID, libellés fr/en, effectif) : voir `comptes.json`, `par_classe_p31_art_visuel`.\n")
    t.append("## 5. Écarts et limites (à déclarer avec toute mesure)\n")
    t.append(
        f"- **Effectif** : {c['tires_total']} titres tirés pour une cible de {c['cible']} ; "
        + ("cible atteinte." if c["cible_atteinte"] else "cible NON atteinte : le corpus est le maximum disponible avec cette définition.")
        + f" Éligibles : {c['oeuvres_d_art_visuel_eligibles_distinctes']} œuvres ; avec un titre fr ou en : {c['oeuvres_avec_titre_fr_ou_en']} ;"
        f" tirés fr/en : {c['tires_fr']}/{c['tires_en']}.\n"
        "- **P921 et P180 sont bruités** : le premier est un « sujet principal » renseigné par des contributeurs, parfois large ou\n"
        "  multiple ; le second (« dépeint ») est plus large encore : un élément dépeint n'est pas forcément ce que le titre\n"
        "  désigne (un portrait de donateur au pied d'une Crucifixion). La référence est de **compatibilité**, non une vérité ;\n"
        "  une œuvre à plusieurs sujets est un ensemble. Les deux propriétés sont séparées dans la clé : on peut mesurer\n"
        "  chacune, ou seulement P921 (référence la plus proche de l'intention de § 8).\n"
        f"- **Circularité** : {cf['total']} titres sur {c['tires_total']} égalent un libellé ou alias L2 d'un sujet "
        f"(fr {cf['par_langue']['fr']}, en {cf['par_langue']['en']}) ; dont {cf['dont_avec_un_sujet_non_exclu_par_la_liste_fermee_des_classes_d_oeuvre']['total']}"
        " via un libellé qui restera dans la table après exclusion des classes d'œuvre. Ils gonflent la précision\n"
        "  (source commune Wikidata) ; à publier à part.\n"
        "- **Un libellé `fr` peut être une copie du titre original** (non vérifiable ici).\n"
        "- Rang non déprécié seulement (`wdt:`). Étiquettes `fr-ca`, `en-gb` etc. écartées.\n"
        "- Les œuvres qui sont elles-mêmes munies de P1257 (la table v1 de L2) restent éligibles ici : sujet et œuvre peuvent\n"
        "  coïncider dans l'extrait ; le constructeur de table exclut les œuvres de L2 (§ 7 bis), pas ce corpus.\n"
        "- Pas de témoins métaphoriques ici (§ 8 : ≥ 20 à écrire avant, séparément).\n"
        "- La clé `cle_SCELLEE_xnorm.jsonl` ne doit pas être ouverte avant la mesure ; `entree_sujets.jsonl` est l'entrée de la\n"
        "  commande (`{id, langue, titre}`) ; `corpus.jsonl` contient aussi la référence (ne pas le donner au moteur).\n")
    t.append("## 6. Empreintes des fichiers (sha256)\n")
    t.append("```\n" + "\n".join(f"{h}  {f}" for f, h in emp.items()) + "\n```\n")
    t.append(
        "`EMPREINTES.tsv` : `id` et sha256 du titre normalisé (même convention que `etudes/chantier_r_2012/notices`).\n"
        "Rejeu : `python3 -I outils/sujets/acquisition_wikidata.py xnorm2 --hors-ligne`.\n")
    with open(os.path.join(D, "PROTOCOLE.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(t))


# ---------------------------------------------------------------------------------------------------------------
# Tâche 4 : classes d'œuvre rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D6)
#
# D6 : « Un élément est une œuvre si l'une de ses classes P31 est égale ou sous-classe (P279*) d'œuvre d'art visuel
# (Q4502142) ou de l'une des 17 classes de la liste du § 7 bis. La liste des classes d'œuvre effectivement rencontrées
# dans l'extrait est calculée une fois par une requête reproductible, figée dans un fichier avec son empreinte. »
# La liste se fixe d'après l'extrait et Wikidata seulement (D6 : « jamais d'après les résultats d'une mesure »).

DATE_CLASSES_OEUVRE = "2026-12-20"
FICHIER_CLASSES_OEUVRE = f"classes_oeuvre_{DATE_CLASSES_OEUVRE}.json"
MANIFESTE_CLASSES_OEUVRE = f"MANIFESTE_classes_oeuvre_{DATE_CLASSES_OEUVRE}.json"
TAILLE_LOT_CLASSES = 5  # même méthode que xnorm2 (lots de 5 classes)
REGLE_CLASSES_OEUVRE = (
    "docs/CANAL_SUJETS.md, § 7 ter, D6 : une classe P31 de l'extrait L2 v2 est retenue si elle est égale ou sous-classe "
    "(P279*, réflexive) d'une des racines : Q4502142 (œuvre d'art visuel) ou l'une des 17 classes de "
    "classes_d_oeuvre_liste_fermee.qid du MANIFESTE_v2. Test par requête SPARQL (`?k wdt:P279* ?t`, ?k par lots de "
    f"{TAILLE_LOT_CLASSES} classes, ?t parmi les racines). Un élément est une œuvre si l'une de ses classes P31 est retenue. "
    "Aucune classe n'est ajoutée ni retirée à la main."
)


def requete_racines_atteintes(ks, racines):
    """Racines (?t) dont chaque classe ?k de ks est égale ou sous-classe (P279*) ; une ligne par couple atteint."""
    vk = " ".join("wd:" + q for q in ks)
    vt = " ".join("wd:" + q for q in racines)
    return "SELECT DISTINCT ?k ?t WHERE { VALUES ?k { " + vk + " } VALUES ?t { " + vt + " } ?k wdt:P279* ?t }"


def tache_classes_oeuvre(hors_ligne, taille_lot=TAILLE_LOT_CLASSES):
    cache = Cache(os.path.join(DOSSIER_L2, "cache"), hors_ligne)
    cle_num = lambda q: int(q[1:])
    chemin_extrait = os.path.join(DOSSIER_L2, FICHIER_L2)
    chemin_manif_v2 = os.path.join(DOSSIER_L2, MANIFESTE_L2)
    # Entrées : l'extrait L2 v2 et la liste fermée du manifeste v2 (aucun autre fichier).
    classes_de = {}
    with open(chemin_extrait, encoding="utf-8") as f:
        for l in f:
            o = json.loads(l)
            classes_de[o["qid"]] = tuple(o["classes"])
    with open(chemin_manif_v2, encoding="utf-8") as f:
        mv2 = json.load(f)
    liste17 = [e["qid"] for e in mv2["classes_d_oeuvre_liste_fermee"]["qid"]]
    if sorted(liste17) != sorted(k for _, k, _ in CLASSES_OEUVRE_L2) or len(set(liste17)) != 17:
        raise RuntimeError("la liste fermée du manifeste v2 diffère de CLASSES_OEUVRE_L2 ou n'a pas 17 QID distincts")
    racines = [RACINE_ART_VISUEL] + liste17
    racines_ens = set(racines)

    elements = sorted(classes_de, key=cle_num)
    distinctes = sorted({k for ks in classes_de.values() for k in ks}, key=cle_num)

    dates, requetes = [], []

    def interroger(q):
        r, d, _ = cache.interroger(q)
        dates.append(d)
        if q not in requetes:
            requetes.append(q)
        return r["results"]["bindings"]

    # A. test de sous-classe, par lots de classes
    atteintes = {k: set() for k in distinctes}
    for lot in lots(distinctes, taille_lot):
        for b in interroger(requete_racines_atteintes(lot, racines)):
            atteintes[qid(lit(b, "k"))].add(qid(lit(b, "t")))
    # D6 : « égale » : une racine présente dans l'extrait est atteinte par elle-même (écrit ici, vérifié contre la requête)
    reflexif_requete = {k: (k in atteintes[k]) for k in distinctes if k in racines_ens}
    for k in distinctes:
        if k in racines_ens:
            atteintes[k].add(k)
    retenues = sorted((k for k in distinctes if atteintes[k]), key=cle_num)
    retenues_ens = set(retenues)

    # B. libellés fr et en : classes de l'extrait et racines, par lots de 100
    a_etiqueter = sorted(set(distinctes) | racines_ens, key=cle_num)
    libelles = {}
    for lot in lots(a_etiqueter, 100):
        for b in interroger(requete_libelles_classes_v2(lot)):
            libelles.setdefault(qid(lit(b, "k")), {})[lit(b, "langue")] = lit(b, "txt")
    lib = lambda k, l: libelles.get(k, {}).get(l)

    # C. décomptes
    eff = {k: 0 for k in distinctes}  # éléments distincts par classe P31 directe
    for q in elements:
        for k in set(classes_de[q]):
            eff[k] += 1
    exclus_17 = {q for q in elements if set(classes_de[q]) & set(liste17)}
    exclus_new = {q for q in elements if set(classes_de[q]) & retenues_ens}
    gardes_17 = set(elements) - exclus_17
    gardes_new = set(elements) - exclus_new
    eff_gardes = {}
    for q in gardes_new:
        for k in set(classes_de[q]):
            eff_gardes[k] = eff_gardes.get(k, 0) + 1
    classes_gardes = [
        {"qid": k, "libelle_en": lib(k, "en"), "libelle_fr": lib(k, "fr"), "elements_gardes": n}
        for k, n in sorted(eff_gardes.items(), key=lambda kv: (-kv[1], cle_num(kv[0])))]
    sans_p31_gardes = sorted((q for q in gardes_new if not classes_de[q]), key=cle_num)

    sortie_classes = {
        "racines": racines,
        "libelles_racines": {k: {"en": lib(k, "en"), "fr": lib(k, "fr")} for k in racines},
        "regle": REGLE_CLASSES_OEUVRE,
        "date": DATE_CLASSES_OEUVRE,
        "dates_requetes_utc": [min(dates), max(dates)],
        "requetes": requetes,
        "classes": [
            {"qid": k, "libelle_en": lib(k, "en"), "libelle_fr": lib(k, "fr"),
             "racines_atteintes": sorted(atteintes[k], key=cle_num), "elements_dans_extrait": eff[k]}
            for k in retenues],
    }
    chemin_sortie = os.path.join(DOSSIER_L2, FICHIER_CLASSES_OEUVRE)
    with open(chemin_sortie, "w", encoding="utf-8", newline="\n") as f:
        json.dump(sortie_classes, f, ensure_ascii=False, indent=1)
        f.write("\n")

    comptes = {
        "elements_de_l_extrait": len(elements),
        "classes_p31_distinctes_de_l_extrait": len(distinctes),
        "classes_retenues": len(retenues),
        "classes_non_retenues": len(distinctes) - len(retenues),
        "elements_de_l_extrait_sans_aucune_p31": sum(1 for q in elements if not classes_de[q]),
        "liste_a_17_qid_p31_direct": {"elements_exclus": len(exclus_17), "elements_gardes": len(gardes_17)},
        "liste_des_classes_retenues": {"elements_exclus": len(exclus_new), "elements_gardes": len(gardes_new)},
        "parmi_les_gardes_de_la_liste_a_17_qid": {
            "total": len(gardes_17),
            "devenus_exclus": len(gardes_17 & exclus_new),
            "restes_gardes": len(gardes_17 & gardes_new)},
        "exclus_par_17_et_non_exclus_par_la_liste_retenue": len(exclus_17 - exclus_new),
        "gardes_restants_sans_aucune_p31": len(sans_p31_gardes),
        "classes_p31_des_elements_gardes_restants": {"nombre": len(classes_gardes), "liste": classes_gardes},
        "racines_presentes_dans_l_extrait": sorted((k for k in distinctes if k in racines_ens), key=cle_num),
        "racines_reflexives_confirmees_par_la_requete": {k: v for k, v in sorted(reflexif_requete.items(), key=lambda kv: cle_num(kv[0]))},
    }
    manifeste = {
        "objet": "Liste fermée des classes d'œuvre rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D6)",
        "source": "Wikidata, service SPARQL " + POINT_ACCES + " ; extrait L2 v2 (champ `classes`)",
        "licence": "CC0 1.0 (données de Wikidata)",
        "regle": REGLE_CLASSES_OEUVRE,
        "entrees": {
            "extrait": {"fichier": FICHIER_L2, "sha256": sha_fichier(chemin_extrait)},
            "manifeste_v2": {"fichier": MANIFESTE_L2, "sha256": sha_fichier(chemin_manif_v2)},
            "liste_fermee_17_qid": liste17},
        "sortie": {"fichier": FICHIER_CLASSES_OEUVRE, "sha256": sha_fichier(chemin_sortie)},
        "taille_lot_classes": taille_lot,
        "date_premiere_requete_utc": min(dates),
        "date_derniere_requete_utc": max(dates),
        "nombre_requetes": len(requetes),
        "sha256_des_requetes": hashlib.sha256("\n".join(requetes).encode("utf-8")).hexdigest(),
        "comptes": comptes,
        "rejeu": "python3 -I outils/sujets/acquisition_wikidata.py classes-oeuvre --hors-ligne (cache de l'extrait L2, sans réseau ; sorties identiques à l'octet)",
        "limites": [
            "Seules les classes P31 directes présentes dans l'extrait sont testées ; la fermeture P279* est calculée par Wikidata à la date des requêtes.",
            "Une classe retenue peut être une sous-classe très large (la liste est celle de D6, non filtrée à la main) ; `elements_dans_extrait` compte les éléments distincts dont l'un des P31 est la classe.",
            "Libellés : étiquettes exactement `fr` et `en` ; null si absente.",
            "Rang non déprécié seulement (wdt:).",
        ],
    }
    with open(os.path.join(DOSSIER_L2, MANIFESTE_CLASSES_OEUVRE), "w", encoding="utf-8", newline="\n") as f:
        json.dump(manifeste, f, ensure_ascii=False, indent=2)
        f.write("\n")
    resume = {k: v for k, v in comptes.items() if k != "classes_p31_des_elements_gardes_restants"}
    resume["classes_p31_des_elements_gardes_restants"] = comptes["classes_p31_des_elements_gardes_restants"]["nombre"]
    print(json.dumps(resume, ensure_ascii=False, indent=1))
    print("requetes réseau cette exécution :", cache.n_reseau)


# ---------------------------------------------------------------------------------------------------------------
# Tâche 5 : classes de sujet rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D14)
#
# D14 : « L2 ne garde désormais qu'un élément dont une classe P31 est égale ou sous-classe (P279*) d'une racine de sujet :
# être humain (Q5), personnage mythologique (Q4271324), personnage de fiction (Q95074), divinité (Q178885), événement
# (Q1190554), thème artistique (Q1406161). Un élément sans P31 est exclu. L'exclusion par classes d'œuvre (D6)
# s'applique en plus. La liste des classes de sujet rencontrées est calculée d'après l'extrait seul, figée avec son
# empreinte. » Mêmes lots et même cache que classes-oeuvre. La liste se fixe d'après l'extrait et Wikidata seulement.

FICHIER_CLASSES_SUJET = f"classes_sujet_{DATE_CLASSES_OEUVRE}.json"
MANIFESTE_CLASSES_SUJET = f"MANIFESTE_classes_sujet_{DATE_CLASSES_OEUVRE}.json"
RACINES_SUJET = ["Q5", "Q4271324", "Q95074", "Q178885", "Q1190554", "Q1406161"]
SENS_RACINES_SUJET = {  # sens indiqué par D14 ; contrôlé contre les libellés Wikidata (voir limites du manifeste)
    "Q5": "être humain", "Q4271324": "personnage mythologique", "Q95074": "personnage de fiction",
    "Q178885": "divinité", "Q1190554": "événement", "Q1406161": "thème artistique"}
REGLE_CLASSES_SUJET = (
    "docs/CANAL_SUJETS.md, § 7 ter, D14 : une classe P31 de l'extrait L2 v2 est retenue si elle est égale ou sous-classe "
    "(P279*, réflexive) d'une des 6 racines de sujet : Q5 (être humain), Q4271324 (personnage mythologique), Q95074 "
    "(personnage de fiction), Q178885 (divinité), Q1190554 (événement), Q1406161 (thème artistique). Test par requête "
    f"SPARQL (`?k wdt:P279* ?t`, ?k par lots de {TAILLE_LOT_CLASSES} classes, ?t parmi les racines). Un élément a une classe "
    "de sujet si l'une de ses classes P31 est retenue ; un élément sans P31 n'en a pas. Aucune classe n'est ajoutée ni "
    "retirée à la main."
)


def ecrire_puis_renommer(chemin, ecrire):
    """Écrit dans un fichier temporaire du même dossier, puis renomme (le fichier final apparaît d'un bloc)."""
    tmp = chemin + ".tmp"
    with open(tmp, "w", encoding="utf-8", newline="\n") as f:
        ecrire(f)
    os.replace(tmp, chemin)


def tache_classes_sujet(hors_ligne, taille_lot=TAILLE_LOT_CLASSES):
    cache = Cache(os.path.join(DOSSIER_L2, "cache"), hors_ligne)
    cle_num = lambda q: int(q[1:])
    chemin_extrait = os.path.join(DOSSIER_L2, FICHIER_L2)
    chemin_oeuvre = os.path.join(DOSSIER_L2, FICHIER_CLASSES_OEUVRE)
    classes_de, libelle_el = {}, {}
    with open(chemin_extrait, encoding="utf-8") as f:
        for l in f:
            o = json.loads(l)
            classes_de[o["qid"]] = tuple(o["classes"])
            if o.get("langue") == "en" or o["qid"] not in libelle_el:
                libelle_el[o["qid"]] = o["libelle"]
    # Classes d'œuvre déjà figées (D6) : seule entrée hors extrait, pour les comptes combinés.
    with open(chemin_oeuvre, encoding="utf-8") as f:
        oeuvre = json.load(f)
    classes_oeuvre = {c["qid"] for c in oeuvre["classes"]}

    racines = list(RACINES_SUJET)
    racines_ens = set(racines)
    elements = sorted(classes_de, key=cle_num)
    distinctes = sorted({k for ks in classes_de.values() for k in ks}, key=cle_num)

    dates, requetes = [], []

    def interroger(q):
        r, d, _ = cache.interroger(q)
        dates.append(d)
        if q not in requetes:
            requetes.append(q)
        return r["results"]["bindings"]

    # A. test de sous-classe, par lots de classes
    atteintes = {k: set() for k in distinctes}
    for lot in lots(distinctes, taille_lot):
        for b in interroger(requete_racines_atteintes(lot, racines)):
            atteintes[qid(lit(b, "k"))].add(qid(lit(b, "t")))
    reflexif_requete = {k: (k in atteintes[k]) for k in distinctes if k in racines_ens}
    for k in distinctes:
        if k in racines_ens:
            atteintes[k].add(k)  # « égale » : une racine présente dans l'extrait est atteinte par elle-même
    retenues = sorted((k for k in distinctes if atteintes[k]), key=cle_num)
    retenues_ens = set(retenues)

    # B. libellés fr et en : classes de l'extrait et racines, par lots de 100
    a_etiqueter = sorted(set(distinctes) | racines_ens, key=cle_num)
    libelles = {}
    for lot in lots(a_etiqueter, 100):
        for b in interroger(requete_libelles_classes_v2(lot)):
            libelles.setdefault(qid(lit(b, "k")), {})[lit(b, "langue")] = lit(b, "txt")
    lib = lambda k, l: libelles.get(k, {}).get(l)

    # C. décomptes
    eff = {k: 0 for k in distinctes}
    for q in elements:
        for k in set(classes_de[q]):
            eff[k] += 1
    avec_sujet = {q for q in elements if set(classes_de[q]) & retenues_ens}
    avec_oeuvre = {q for q in elements if set(classes_de[q]) & classes_oeuvre}
    sans_p31 = {q for q in elements if not classes_de[q]}
    gardes = avec_sujet - avec_oeuvre  # classe de sujet, aucune classe d'œuvre ; sans P31 : exclu d'office (n'a pas de classe de sujet)
    par_racine = {t: sum(1 for q in elements if any(t in atteintes[k] for k in set(classes_de[q]) if k in atteintes))
                  for t in racines}
    liste_gardes = [{"qid": q, "libelle": libelle_el[q]} for q in sorted(gardes, key=cle_num)]
    classes_retenues_dans_oeuvre = sorted(retenues_ens & classes_oeuvre, key=cle_num)

    sortie_classes = {
        "racines": racines,
        "libelles_racines": {k: {"en": lib(k, "en"), "fr": lib(k, "fr")} for k in racines},
        "regle": REGLE_CLASSES_SUJET,
        "date": DATE_CLASSES_OEUVRE,
        "dates_requetes_utc": [min(dates), max(dates)],
        "requetes": requetes,
        "classes": [
            {"qid": k, "libelle_en": lib(k, "en"), "libelle_fr": lib(k, "fr"),
             "racines_atteintes": sorted(atteintes[k], key=cle_num), "elements_dans_extrait": eff[k]}
            for k in retenues],
    }
    chemin_sortie = os.path.join(DOSSIER_L2, FICHIER_CLASSES_SUJET)
    chemin_manif = os.path.join(DOSSIER_L2, MANIFESTE_CLASSES_SUJET)
    texte_sortie = json.dumps(sortie_classes, ensure_ascii=False, indent=1) + "\n"

    comptes = {
        "elements_de_l_extrait": len(elements),
        "classes_p31_distinctes_de_l_extrait": len(distinctes),
        "classes_retenues": len(retenues),
        "classes_non_retenues": len(distinctes) - len(retenues),
        "elements_de_l_extrait_sans_aucune_p31": len(sans_p31),
        "elements_avec_une_classe_de_sujet": len(avec_sujet),
        "elements_avec_une_classe_de_sujet_par_racine_atteinte": par_racine,
        "classes_d_oeuvre_figees": {"fichier": FICHIER_CLASSES_OEUVRE, "nombre": len(classes_oeuvre),
                                    "elements_avec_une_classe_d_oeuvre": len(avec_oeuvre)},
        "elements_avec_classe_de_sujet_et_classe_d_oeuvre": len(avec_sujet & avec_oeuvre),
        "classes_retenues_aussi_classes_d_oeuvre": classes_retenues_dans_oeuvre,
        "gardes_par_la_regle_d14": {
            "definition": "au moins une classe de sujet, aucune classe d'œuvre (D6), P31 non vide (impliqué)",
            "elements_gardes": len(gardes),
            "elements_exclus": len(elements) - len(gardes),
            "dont_exclus_sans_p31": len(sans_p31),
            "dont_exclus_sans_classe_de_sujet_avec_p31": len(set(elements) - avec_sujet - sans_p31),
            "dont_exclus_par_classe_d_oeuvre_malgre_classe_de_sujet": len((avec_sujet & avec_oeuvre)),
            "liste_si_moins_de_100": liste_gardes if len(gardes) < 100 else None},
        "racines_presentes_dans_l_extrait": sorted((k for k in distinctes if k in racines_ens), key=cle_num),
        "racines_reflexives_confirmees_par_la_requete": {k: v for k, v in sorted(reflexif_requete.items(), key=lambda kv: cle_num(kv[0]))},
    }
    manifeste = {
        "objet": "Liste fermée des classes de sujet rencontrées dans l'extrait L2 v2 (docs/CANAL_SUJETS.md, § 7 ter, D14)",
        "source": "Wikidata, service SPARQL " + POINT_ACCES + " ; extrait L2 v2 (champ `classes`)",
        "licence": "CC0 1.0 (données de Wikidata)",
        "regle": REGLE_CLASSES_SUJET,
        "entrees": {
            "extrait": {"fichier": FICHIER_L2, "sha256": sha_fichier(chemin_extrait)},
            "classes_oeuvre": {"fichier": FICHIER_CLASSES_OEUVRE, "sha256": sha_fichier(chemin_oeuvre),
                               "usage": "comptes combinés seulement ; ne change pas la liste des classes de sujet"},
            "racines_sujet": [{"qid": k, "sens_d14": SENS_RACINES_SUJET[k], "libelle_en": lib(k, "en"),
                               "libelle_fr": lib(k, "fr")} for k in racines]},
        "sortie": {"fichier": FICHIER_CLASSES_SUJET, "sha256": hashlib.sha256(texte_sortie.encode("utf-8")).hexdigest()},
        "taille_lot_classes": taille_lot,
        "date_premiere_requete_utc": min(dates),
        "date_derniere_requete_utc": max(dates),
        "nombre_requetes": len(requetes),
        "sha256_des_requetes": hashlib.sha256("\n".join(requetes).encode("utf-8")).hexdigest(),
        "comptes": comptes,
        "rejeu": "python3 -I outils/sujets/acquisition_wikidata.py classes-sujet --hors-ligne (cache de l'extrait L2, sans réseau ; sorties identiques à l'octet)",
        "limites": [
            "Seules les classes P31 directes présentes dans l'extrait sont testées ; la fermeture P279* est calculée par Wikidata à la date des requêtes.",
            "Une classe retenue peut être une sous-classe très large (la liste est celle de D14, non filtrée à la main) ; `elements_dans_extrait` compte les éléments distincts dont l'un des P31 est la classe.",
            "Q1190554 porte le libellé Wikidata « occurrence » (en et fr) ; il est lu comme « événement » (sens indiqué par D14).",
            "Libellés : étiquettes exactement `fr` et `en` ; null si absente.",
            "Rang non déprécié seulement (wdt:).",
            "Libellé d'élément dans la liste des gardés : étiquette en de l'extrait si présente, sinon la première rencontrée.",
        ],
    }
    # Le fichier attendu par l'autre agent apparaît en dernier ; chacun est écrit à part puis renommé.
    ecrire_puis_renommer(chemin_manif, lambda f: f.write(json.dumps(manifeste, ensure_ascii=False, indent=2) + "\n"))
    ecrire_puis_renommer(chemin_sortie, lambda f: f.write(texte_sortie))
    resume = {k: v for k, v in comptes.items()}
    print(json.dumps(resume, ensure_ascii=False, indent=1))
    print("requetes réseau cette exécution :", cache.n_reseau)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("tache", choices=["l2", "xnorm", "xnorm2", "classes-oeuvre", "classes-sujet"])
    ap.add_argument("--taille-lot", type=int, default=TAILLE_LOT_CLASSES, help="classes-oeuvre et classes-sujet : taille des lots de classes")
    ap.add_argument("--hors-ligne", action="store_true", help="n'utiliser que le cache local")
    a = ap.parse_args()
    if a.tache == "l2":
        tache_l2(a.hors_ligne)
    elif a.tache == "xnorm":
        tache_xnorm(a.hors_ligne)
    elif a.tache == "classes-oeuvre":
        tache_classes_oeuvre(a.hors_ligne, a.taille_lot)
    elif a.tache == "classes-sujet":
        tache_classes_sujet(a.hors_ligne, a.taille_lot)
    else:
        tache_xnorm2(a.hors_ligne)


if __name__ == "__main__":
    sys.exit(main())
