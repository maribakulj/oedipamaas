"""Évaluateur indépendant des variantes de classement des alignements nominaux français de K (chantier B, O1 / O2 / O3-A / O3-A+).

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : Python, bibliothèque standard seulement, parce que l'évaluation
doit être indépendante du classement. Le classement est écrit en Prolog par un autre agent ; ce fichier ne lit ni son code ni ses
règles, il ne connaît que le format de ses sorties (SPEC_PROTOTYPES.md, § 5 : « le code qui classe et celui qui mesure sont écrits par
deux agents différents, sans partage de code »).

SPÉCIFICATION. Fait foi : /home/user/donnees/etudes/chantier_B_prototypes_1612/SPEC_PROTOTYPES.md (SHA-256 8915130a...d9c8), § 2 à § 4,
et ETUDE_O3_copie.md, § 3.5 à 3.7 (classes et politiques R1 à R3) et § 4.2 à 4.5 (métriques M1 à M4, grappes, Wilson, McNemar).
Chaque règle est citée dans le code par « [SPEC § x] » (SPEC_PROTOTYPES) ou « [O3 § x] » (ETUDE_O3).

USAGE
    python3 evaluer_alignements.py baseline [--sortie DOSSIER]
        recalcule les chiffres publiés du bilan pour K0 (P1) ; code de retour 1 si l'un d'eux n'est pas retrouvé.
    python3 evaluer_alignements.py evaluer --sorties DOSSIER_DES_SORTIES [--sortie DOSSIER] [--graine N]
        lit appuis.tsv, couples.tsv, MANIFESTE.json et écrit RESULTATS.md et resultats.json (evaluation d'abord, puis calibrage).

FORMAT DES SORTIES DU CLASSEMENT (celui que l'orchestrateur a annoncé ; les en-têtes sont normalisés : minuscules, sans accent,
tout caractère non alphanumérique -> « _ », « + » -> « plus » ; la première ligne est l'en-tête, obligatoire ; séparateur : tabulation) :
  appuis.tsv : lemme_fr, cle, entree_dbnary, forme_anglaise, synset, source, classe_o3_a, raison_o3_a, classe_o3_a_plus,
               raison_o3_a_plus, certificat  (classe in {corrobore, refute, incertain}).
  couples.tsv : lemme_fr, synset, classe_preuve_o1, rang_o1, puis pour chaque variante une colonne « retenu » (0/1) et une colonne
               « classe » (couple_corrobore, couple_non_soutenu, couple_incertain), dont l'en-tête contient l'identifiant normalisé
               de la variante (k0, o1, o2_r, o2_e, o3_a_r1..r3, o3_a_plus_r1..r3 ; la classe d'O3-A peut être unique pour R1 à R3).
Toute ambiguïté de format est une erreur explicite (ErreurFormat) : jamais de repli silencieux.

VARIANTES STRUCTURELLES O3-S (extension ; spécification : SPEC_VARIANTES_STRUCTURELLES.md, noté [V § x], qui prolonge SPEC_PROTOTYPES.md). Si
couples.tsv porte des colonnes `o3s_<nom>`, l'évaluateur ajoute une section O3-S à chaque moitié (evaluation d'abord, calibrage à part) : M1, M2, M3 par
variante et par type d'erreur (strates N du pivot) ; M1b (précision de refute(R), borne basse de Wilson, critère ≥ 95 %) ; taux de faux de
incertain(pivot_polyseme(N)) contre les autres couples ; classement (précision du premier sens et des deux premiers par lemme, différence appariée par
lemme contre l'ordre actuel et contre O1, bootstrap par lemme à graine fixe) ; rappel lexical ; ablation F-17 avec et sans. Le format attendu est décrit
au-dessus de `lire_o3s_couples` (colonnes type_erreur, classe_o3s_X, retenu_o3s_X, rang_o3s_X). Les références P1, P2a, P2b sont lues, jamais modifiées.

DÉCOUPAGE [SPEC § 3 point 2] : `calibrage` si le premier octet du SHA-256 (UTF-8) de cle_recherche(lemme fr) est pair, sinon
`evaluation`. cle_recherche reproduit oedipamaas/k/cles.pl (cle_recherche/2, version 0.1 : NFC, pliage de casse complet, NFC, suites
de blancs White_Space réduites à une espace U+0020, sans retrait de diacritique).
"""
import argparse
import collections
import functools
import hashlib
import itertools
import json
import math
import os
import pathlib
import random
import re
import sys
import unicodedata

Z = 1.959963984540054
GRAINE_DEFAUT = 20261216
SPEC_SHA256 = "8915130a372f9df4e80cb51dcc1f89d7acb73ce4149eae5d519901341110d9c8"

DONNEES = pathlib.Path(os.environ.get("OEDIPAMAAS_DONNEES", "/home/user/donnees"))
CHANTIER = DONNEES / "etudes" / "chantier_B_prototypes_1612"
LEX = DONNEES / "etudes" / "lexicalisation_fr_1412"
QC = LEX / "qualification_couples"
X71 = DONNEES / "bancs_phase1" / "v3" / "diagnostic_x71_dev"

# Références finales retenues (accord ou adjudication ; voir RESULTATS.md, « Références prises »).
FICHIERS_REFERENCE = {
    "cle_ids": QC / "cle" / "cle_ids.json",
    "p1": QC / "campagne" / "p1_gel" / "p1_final.json",
    "p2b": QC / "campagne_p2b" / "p2b_gel" / "p2b_final.json",
    "elements": LEX / "resultats" / "elements_fr_x71_avec_traits_K.json",
    "x71_cle": X71 / "cle" / "cle_x71.json",
    "x71_fr_A": X71 / "annotations" / "fr_A.json",
    "x71_fr_B": X71 / "annotations" / "fr_B.json",
    "x71_decisions": X71 / "adjudication" / "decisions_x71.json",
}

VARIANTES = ["K0", "O1", "O2-r", "O2-e", "O3-A-R1", "O3-A-R2", "O3-A-R3", "O3-A+-R1", "O3-A+-R2", "O3-A+-R3"]
POLITIQUES = ("R1", "R2", "R3")
CLASSES_COUPLE = ("couple_corrobore", "couple_incertain", "couple_non_soutenu")
ORDRE_CLASSE = {"couple_corrobore": 0, "couple_incertain": 1, "couple_non_soutenu": 2}
CLASSES_APPUI = ("corrobore", "refute", "incertain")


class ErreurFormat(Exception):
    """Format des sorties ou des bancs non conforme : on s'arrête, on ne devine pas."""


# ---------------------------------------------------------------------------------------------------------------------------
# Clés, découpage, normalisation
# ---------------------------------------------------------------------------------------------------------------------------
_BLANCS = {0x85, 0xA0, 0x1680, 0x2028, 0x2029, 0x202F, 0x205F, 0x3000} | set(range(0x9, 0xE)) | {0x20} | set(range(0x2000, 0x200B))


def cle_recherche(forme):
    """oedipamaas/k/cles.pl, cle_recherche/2 (version 0.1) : NFC, pliage de casse complet, NFC, blancs réduits."""
    s = unicodedata.normalize("NFC", forme).casefold()
    s = unicodedata.normalize("NFC", s)
    sortie, precedent = [], False
    for c in s:
        if ord(c) in _BLANCS:
            if not precedent:
                sortie.append(" ")
            precedent = True
        else:
            sortie.append(c)
            precedent = False
    return "".join(sortie)


@functools.lru_cache(maxsize=None)
def moitie(lemme):
    """[SPEC § 3 point 2] premier octet du SHA-256 (UTF-8) de la clé de recherche : pair -> calibrage, impair -> evaluation."""
    return "calibrage" if hashlib.sha256(cle_recherche(lemme).encode("utf-8")).digest()[0] % 2 == 0 else "evaluation"


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 20), b""):
            h.update(bloc)
    return h.hexdigest()


_RE_SYNSET = [re.compile(r"^(?:wn30:)?(\d{8})-([nvarsANVARS])$"), re.compile(r"^([nvar])(\d{8})$")]


def normaliser_synset(s):
    """'00714477-n' (forme des bancs) ; accepte 'wn30:00714477-n' et 'n00714477'. Une autre forme est une ErreurFormat."""
    s = s.strip()
    m = _RE_SYNSET[0].match(s)
    if m:
        return "%s-%s" % (m.group(1), m.group(2).lower().replace("s", "a"))
    m = _RE_SYNSET[1].match(s)
    if m:
        return "%s-%s" % (m.group(2), m.group(1))
    raise ErreurFormat("identifiant de synset non reconnu : %r" % s)


def normaliser_forme(f):
    """Forme anglaise comparable : NFC, « _ » lu comme espace, blancs réduits ; la casse est conservée [O3 § 3.3, N1]."""
    f = unicodedata.normalize("NFC", f).replace("_", " ")
    return " ".join(f.split())


def normaliser_entete(h):
    h = unicodedata.normalize("NFD", h.strip().lstrip("#").strip())
    h = "".join(c for c in h if not unicodedata.combining(c)).lower().replace("+", "_plus_")
    return re.sub(r"_+", "_", re.sub(r"[^a-z0-9]", "_", h)).strip("_")


# ---------------------------------------------------------------------------------------------------------------------------
# Statistiques
# ---------------------------------------------------------------------------------------------------------------------------
def wilson(p, n, z=Z):
    """Intervalle de Wilson [O3 § 4.5], identique à celui du bilan (04_estimateur.py)."""
    if n <= 0:
        return (0.0, 1.0)
    den = 1 + z * z / n
    c = (p + z * z / (2 * n)) / den
    h = z * math.sqrt(max(p * (1 - p), 0) / n + z * z / (4 * n * n)) / den
    return (max(0.0, c - h), min(1.0, c + h))


def wilson_comptes(k, n):
    if n == 0:
        return {"k": 0, "n": 0, "p": None, "bas": None, "haut": None}
    b, h = wilson(k / n, n)
    return {"k": k, "n": n, "p": k / n, "bas": b, "haut": h}


def mcnemar_exact(b, c):
    """Test de McNemar exact (binomial bilatéral, p = 1/2) sur les discordances b (K0 juste, variante fausse) et c (inverse)
    [O3 § 4.5]. Retourne la valeur p ; 1.0 s'il n'y a aucune discordance."""
    n = b + c
    if n == 0:
        return 1.0
    m = min(b, c)
    queue = sum(math.comb(n, i) for i in range(m + 1)) / 2 ** n
    return min(1.0, 2 * queue)


def _variance_total(items, z, grappe):
    """Variance de l'estimateur Σ w_i z_i du total, linéarisée, avec grappes [O3 § 4.5 ; D-7 : grappes sur le lemme].
    z(item) est le résidu non pondéré ; il est centré par strate, pondéré par w = N_h/n_h, corrigé de la population finie
    (1 - n_h/N_h), puis sommé par grappe ; la variance est la somme des carrés des totaux de grappe. Si chaque grappe est un
    seul élément, on retrouve exactement la variance de 04_estimateur.py (strates indépendantes, tirage simple dans la strate).
    Les strates en recensement ont une variance nulle."""
    par_strate = collections.defaultdict(list)
    for it in items:
        par_strate[it["strate"]].append(it)
    totaux = collections.defaultdict(float)
    for L in par_strate.values():
        N, n = L[0]["N_h"], len(L)
        if n < 2 or n >= N:
            continue
        zs = [z(it) for it in L]
        m = sum(zs) / n
        f = n / N
        echelle = (N / n) * math.sqrt((1 - f) * n / (n - 1))
        for it, zi in zip(L, zs):
            totaux[grappe(it)] += echelle * (zi - m)
    return sum(t * t for t in totaux.values())


def rapport(items, y, x, grappe=None):
    """Estimateur de rapport R = Σ w x y / Σ w x par strate [bilan, 04_estimateur.py], avec intervalle de Wilson sur taille efficace.
    grappe=None : variance du bilan (tirage simple par strate, sans grappe) ; sinon grappe(item) -> identifiant (le lemme) :
    variance par grappes. Si la variance est nulle (ou R vaut 0 ou 1) et que les strates ne sont pas en recensement, la taille
    efficace est l'effectif non pondéré du domaine (n_eff_repli = True, signalé)."""
    par = collections.defaultdict(list)
    for it in items:
        par[it["strate"]].append(it)
    num = den = 0.0
    for L in par.values():
        N, n = L[0]["N_h"], len(L)
        assert n == L[0]["n_h"], ("effectif d'échantillon incohérent", L[0]["strate"], n, L[0]["n_h"])
        num += N * sum(1 for it in L if x(it) and y(it)) / n
        den += N * sum(1 for it in L if x(it)) / n
    nd = sum(1 for it in items if x(it))
    if den == 0:
        return {"estimation": None, "bas": None, "haut": None, "n_domaine": 0, "N_domaine_estime": 0.0, "n_eff": None, "n_eff_repli": False}
    R = num / den

    def z(it):
        return (1.0 if x(it) and y(it) else 0.0) - R * (1.0 if x(it) else 0.0)

    if grappe is None:
        v = 0.0
        for L in par.values():
            N, n = L[0]["N_h"], len(L)
            f = n / N
            if n < 2 or f >= 1:
                continue
            zs = [z(it) for it in L]
            m = sum(zs) / n
            s2 = sum((a - m) ** 2 for a in zs) / (n - 1)
            v += N * N * (1 - f) * s2 / n
        v /= den * den
    else:
        v = _variance_total(items, z, grappe) / (den * den)
    recensement = all(len(L) == L[0]["N_h"] for L in par.values())
    if v > 0 and 0 < R < 1:
        neff, repli = R * (1 - R) / v, False
    elif v == 0 and recensement:
        return {"estimation": R, "bas": R, "haut": R, "n_domaine": nd, "N_domaine_estime": den, "n_eff": None, "n_eff_repli": False, "recensement": True}
    else:
        neff, repli = float(nd), True
    lo, hi = wilson(R, neff)
    return {"estimation": R, "bas": lo, "haut": hi, "n_domaine": nd, "N_domaine_estime": den, "n_eff": neff, "n_eff_repli": repli}


def difference_rapports(items, y1, x1, y2, x2, grappe):
    """R1 - R2 pour deux rapports calculés sur les mêmes couples (comparaison appariée pondérée) ; variance linéarisée par grappes
    du lemme, intervalle normal à 95 %. Retourne estimation, bas, haut, e.s."""
    def tot(y, x):
        s = d = 0.0
        par = collections.defaultdict(list)
        for it in items:
            par[it["strate"]].append(it)
        for L in par.values():
            N, n = L[0]["N_h"], len(L)
            s += N * sum(1 for it in L if x(it) and y(it)) / n
            d += N * sum(1 for it in L if x(it)) / n
        return s, d

    s1, d1 = tot(y1, x1)
    s2, d2 = tot(y2, x2)
    if d1 == 0 or d2 == 0:
        return {"estimation": None, "bas": None, "haut": None, "es": None}
    R1, R2 = s1 / d1, s2 / d2

    def z(it):
        a = ((1.0 if x1(it) and y1(it) else 0.0) - R1 * (1.0 if x1(it) else 0.0)) / d1
        b = ((1.0 if x2(it) and y2(it) else 0.0) - R2 * (1.0 if x2(it) else 0.0)) / d2
        return a - b

    es = math.sqrt(_variance_total(items, z, grappe))
    d = R1 - R2
    return {"estimation": d, "bas": d - Z * es, "haut": d + Z * es, "es": es}


# ---------------------------------------------------------------------------------------------------------------------------
# Bancs de développement (lecture seule)
# ---------------------------------------------------------------------------------------------------------------------------
def _json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)


def charger_p1(cle_ids=None, p1=None):
    """P1 : 915 couples, référence finale = p1_final.json (823 concordants + 92 adjudiqués à l'aveugle ; bilan, campagne/RESULTATS_P1.md),
    strates et poids de cle/cle_ids.json."""
    cle_ids = cle_ids or _json(FICHIERS_REFERENCE["cle_ids"])
    p1 = p1 or _json(FICHIERS_REFERENCE["p1"])
    items = []
    for i, c in cle_ids["P1"].items():
        r = p1[i]
        items.append({"id": i, "fkey": c["fkey"], "synset": c["synset"], "strate": c["strate"], "N_h": c["N_h"], "n_h": c["n_h"],
                      "poids": c["poids"], "source": c["source"], "categorie": c["categorie"], "nsyn_min": c["nsyn_min"],
                      "casse_repliee": c["casse_repliee"], "label": r["reponse"], "motif": r.get("motif"),
                      "moitie": moitie(c["fkey"]), "nominal": c["synset"].endswith("-n")})
    return items


def charger_p2b(cle_ids=None, p2b=None):
    """P2b : unités (couple, mot anglais) ; référence finale = p2b_final.json (613 unités posées ; les 88 autres ont P2a != oui)."""
    cle_ids = cle_ids or _json(FICHIERS_REFERENCE["cle_ids"])
    p2b = p2b or _json(FICHIERS_REFERENCE["p2b"])
    unites = []
    for i, u in cle_ids["P2b"].items():
        r = p2b.get(i)
        unites.append({"id": i, "id_p1": u["id_p1"], "fkey": u["fkey"], "synset": u["synset"], "w": u["w"], "nsyn": u["nsyn"], "casse": u["casse"],
                       "label": r["reponse"] if r else None, "motif": r.get("motif") if r else None, "moitie": moitie(u["fkey"])})
    return unites


_POS = {"1": "n", "2": "v", "3": "a", "4": "r", "5": "s"}


def _syn_x71(s):
    """'109847010' (position puis 8 chiffres, forme de cle_x71.json) -> '09847010-n'."""
    return "%s-%s" % (s[1:], _POS[s[0]])


def _wn(s):
    return "wn30:%s-%s" % (s[1:], _POS[s[0]])


def charger_elements():
    """152 éléments français (X7.1 dev) : E1 final = `e1` de elements_fr_x71_avec_traits_K.json (réponses concordantes, sinon décision
    adjugée) ; recoupé avec la règle de scripts/11_analyse.py (annotations A, B et adjudication) ; appuis = cle_x71.json ;
    défaut de l'appui : E1, puis E2, puis K, sinon `ok` (lecture prudente : incertain = défaut)."""
    els = _json(FICHIERS_REFERENCE["elements"])
    cle = _json(FICHIERS_REFERENCE["x71_cle"])
    A = {r["id"]: r for r in _json(FICHIERS_REFERENCE["x71_fr_A"])}
    B = {r["id"]: r for r in _json(FICHIERS_REFERENCE["x71_fr_B"])}
    adj = {d["id"]: d for d in _json(FICHIERS_REFERENCE["x71_decisions"])}
    ref = {}
    for i in A:
        same = all(A[i].get(q) == B[i].get(q) for q in ("e1", "e2", "e3")) and (A[i].get("k") or {}) == (B[i].get("k") or {})
        ref[i] = A[i] if same else adj[i]
    incoherents = [e["id"] for e in els if ref[e["id"]]["e1"] != e["e1"]]
    mauvais = {"non", "incertain"}
    sortie = []
    for e in els:
        r = ref[e["id"]]
        appuis, detail = [], []
        for ap in cle[e["id"]]["appuis"]:
            if r["e1"] in mauvais:
                d = "E1"
            elif r.get("e2") in mauvais:
                d = "E2"
            elif ap["k"] == "p" and ap.get("sn") != cle[e["id"]]["s0"] and (r.get("k") or {})[_wn(ap["sn"])] in mauvais:
                d = "K"
            else:
                d = "ok"
            appuis.append(d)
            # synset propre de l'appui : sn (appui « chemin » vers un autre sens) ; sans sn (appui « couverture ») ou sn = s0 : le sens témoin s0
            detail.append({"defaut": d, "synset": _syn_x71(ap["sn"]) if ap.get("sn") else e["s0"]})
        sortie.append({"id": e["id"], "lemme": e["lemme"], "synset": e["s0"], "e1": e["e1"], "appuis": appuis, "appuis_detail": detail, "moitie": moitie(e["lemme"]),
                       "nominal": e["s0"].endswith("-n")})
    return sortie, incoherents


# ---------------------------------------------------------------------------------------------------------------------------
# Lecture des sorties du classement
# ---------------------------------------------------------------------------------------------------------------------------
def _lire_tsv(chemin):
    with open(chemin, encoding="utf-8", newline="") as f:
        lignes = [l.rstrip("\n").rstrip("\r") for l in f]
    lignes = [l for l in lignes if l.strip() != ""]
    if not lignes:
        raise ErreurFormat("%s est vide" % chemin)
    entete, vus = [], collections.Counter()
    for h in lignes[0].split("\t"):
        n = normaliser_entete(h)
        vus[n] += 1
        entete.append(n if vus[n] == 1 else "%s__%d" % (n, vus[n]))  # doublons admis (« raison » deux fois) : rang ajouté, position conservée
    lignes_ = []
    for k, l in enumerate(lignes[1:], 2):
        cols = l.split("\t")
        if len(cols) != len(entete):
            raise ErreurFormat("%s ligne %d : %d colonnes pour %d en-têtes" % (chemin, k, len(cols), len(entete)))
        lignes_.append(dict(zip(entete, cols)))
    return entete, lignes_


def _col(entete, *alias):
    for a in alias:
        if a in entete:
            return a
    raise ErreurFormat("colonne absente (alias essayés : %s) ; en-têtes : %s" % (", ".join(alias), ", ".join(entete)))


def _classe_appui(valeur, raison):
    """'corrobore', 'refute', 'incertain' (raison dans une colonne à part) ; accepte aussi 'incertain(sans_signal)'."""
    v = valeur.strip()
    m = re.match(r"^(corrobore|refute|incertain)\s*(?:\(\s*([^)]*)\s*\))?$", v)
    if not m:
        raise ErreurFormat("classe d'appui inconnue : %r" % valeur)
    return m.group(1), (m.group(2) or raison or "").strip()


def _raison_de(entete, c_classe, *alias):
    """Colonne de raison d'une classe d'appui : par son nom si elle en a un propre, sinon (en-tête annoncé : « raison » deux fois) celle qui
    suit immédiatement la colonne de classe."""
    for a in alias:
        if a in entete:
            return a
    return _raison_apres(entete, c_classe)


def _vrai_faux(v):
    t = v.strip().lower()
    if t in ("vrai", "true", "1"):
        return True
    if t in ("faux", "false", "0"):
        return False
    raise ErreurFormat("valeur booléenne inconnue : %r (attendu vrai/faux)" % v)


def _raison_apres(entete, c_classe):
    """La raison d'une classe d'appui est la colonne « raison... » qui suit immédiatement la colonne de classe (l'en-tête annoncé
    porte « raison » deux fois : après la classe d'O3-A, après celle d'O3-A+) ; sinon ErreurFormat."""
    i = entete.index(c_classe)
    if i + 1 < len(entete) and entete[i + 1].startswith("raison"):
        return entete[i + 1]
    raise ErreurFormat("colonne « raison » attendue juste après %s ; en-têtes : %s" % (c_classe, ", ".join(entete)))


def lire_appuis(chemin):
    """appuis.tsv -> liste de dicts {cle, lemme, entree, forme, synset, source, A: (classe, raison), Aplus: (classe, raison)}."""
    entete, lignes = _lire_tsv(chemin)
    c_lemme = _col(entete, "lemme_fr", "lemme")
    c_cle = _col(entete, "cle", "cle_recherche")
    c_ent = _col(entete, "entree_dbnary", "entree")
    c_forme = _col(entete, "forme_anglaise", "forme_en", "forme")
    c_syn = _col(entete, "synset")
    c_src = _col(entete, "source")
    c_a = _col(entete, "classe_o3_a", "classe_a", "classe_o3a")
    c_ar = _raison_de(entete, c_a, "raison_o3_a", "raison_a", "raison_o3a")
    c_p = _col(entete, "classe_o3_a_plus", "classe_a_plus", "classe_o3aplus")
    c_pr = _raison_de(entete, c_p, "raison_o3_a_plus", "raison_a_plus", "raison_o3aplus")
    c_n2, c_s1, c_s7 = ("n2" if "n2" in entete else None), ("s1" if "s1" in entete else None), ("s7" if "s7" in entete else None)
    o3s = {n: d["cols"] for n, d in colonnes_o3s(entete).items() if "classe" in d["cols"]}  # [V § 3] classes O3-S par appui, facultatives
    sortie = []
    for l in lignes:
        row = {"lemme": l[c_lemme], "cle": cle_recherche(l[c_lemme]), "cle_fichier": l[c_cle], "entree": l[c_ent],
               "forme": normaliser_forme(l[c_forme]), "synset": normaliser_synset(l[c_syn]), "source": _source(l[c_src]),
               "A": _classe_appui(l[c_a], l[c_ar]), "Aplus": _classe_appui(l[c_p], l[c_pr]),
               "n2_fichier": int(l[c_n2]) if c_n2 else None, "s1_fichier": _vrai_faux(l[c_s1]) if c_s1 else None,
               "s7_fichier": _vrai_faux(l[c_s7]) if c_s7 else None}
        for nom, c in o3s.items():
            row[nom] = parse_classe_o3s(l[c["classe"]], l[c["raison"]] if "raison" in c else "")
        sortie.append(row)
    return sortie


def _source(s):
    t = s.strip().lower()
    if t in ("d", "dbnary") or t.startswith("dbnary"):
        return "D"
    if t in ("w", "wolf") or t.startswith("wolf"):
        return "W"
    raise ErreurFormat("source d'appui inconnue : %r (attendu dbnary/D ou wolf/W)" % s)


_VARIANTES_ENTETE = [
    ("O3-A+", r"(^|_)o3_a_plus(_|$)"), ("O3-A", r"(^|_)o3_a(_|$)"), ("O2-r", r"(^|_)o2_r(_|$)"), ("O2-e", r"(^|_)o2_e(_|$)"),
    ("O1", r"(^|_)o1(_|$)"), ("K0", r"(^|_)k0(_|$)")]


def _famille_et_politique(h):
    """Entête normalisé d'une colonne par variante -> (famille, politique|None) ; None si ce n'en est pas une."""
    for fam, motif in _VARIANTES_ENTETE:
        if re.search(motif, h):
            m = re.search(r"(^|_)(r[123])(_|$)", h)
            return fam, (m.group(2).upper() if m else None)
    return None


def _classe_couple(v):
    v = v.strip()
    if v in CLASSES_COUPLE:
        return v
    raise ErreurFormat("classe de couple inconnue : %r (attendu %s)" % (v, ", ".join(CLASSES_COUPLE)))


def lire_couples(chemin):
    """couples.tsv -> dict clé (cle_recherche(lemme), synset) -> {lemme, preuve, rang, ordre_fichier, retenu_fichier{variante: bool},
    classe{famille: classe}}. Les colonnes par variante sont reconnues par leur en-tête (voir l'en-tête du module)."""
    entete, lignes = _lire_tsv(chemin)
    c_lemme = _col(entete, "lemme_fr", "lemme")
    c_syn = _col(entete, "synset")
    c_prv = _col(entete, "classe_preuve_o1", "classe_de_preuve_o1", "preuve_o1")
    c_rang = _col(entete, "rang_o1", "rang_o1_dans_le_lemme", "rang")
    c_cle = "cle" if "cle" in entete else None
    c_src = "source" if "source" in entete else None
    speciales = {c_lemme, c_syn, c_prv, c_rang, c_cle, c_src}
    colonnes_retenu, colonnes_classe = {}, {}
    for h in entete:
        if h in speciales:
            continue
        fp = _famille_et_politique(h)
        if fp is None:
            continue
        fam, pol = fp
        toks = h.split("_")
        if "retenu" in toks:
            colonnes_retenu[(fam, pol)] = h
        elif "classe" in toks:
            colonnes_classe[(fam, pol)] = h
        else:
            raise ErreurFormat("colonne par variante ni « retenu » ni « classe » : %s" % h)
    # chaque variante doit avoir une colonne « retenu » ; les classes sont requises pour O3-A et O3-A+
    for fam in ("O3-A", "O3-A+"):
        if not any(c[0] == fam for c in colonnes_classe):
            raise ErreurFormat("aucune colonne de classe pour %s ; en-têtes : %s" % (fam, ", ".join(entete)))
    o3s_var, o3s_det = lire_o3s_couples(entete, lignes, c_lemme, c_syn, c_prv, c_rang)  # variantes O3-S [V § 1 à § 3] ; vide si aucune colonne O3-S
    couples, vus = {}, collections.Counter()
    for k, l in enumerate(lignes):
        cle = (cle_recherche(l[c_lemme]), normaliser_synset(l[c_syn]))
        if cle in couples:
            raise ErreurFormat("couple dupliqué dans couples.tsv : %r" % (cle,))
        try:
            rang = int(l[c_rang])
        except ValueError:
            raise ErreurFormat("rang O1 non entier : %r (couple %r)" % (l[c_rang], cle))
        rec = {"lemme": l[c_lemme], "preuve": l[c_prv], "rang": rang, "ordre_fichier": vus[cle[0]], "retenu_fichier": {}, "classe": {},
               "source": l[c_src] if c_src else None, "cle_fichier": l[c_cle] if c_cle else None}
        vus[cle[0]] += 1
        if o3s_det[k] is not None:
            rec["o3s_type"], rec["o3s"] = o3s_det[k]
        for (fam, pol), h in colonnes_retenu.items():
            if l[h].strip() not in ("0", "1"):
                raise ErreurFormat("colonne %s : 0 ou 1 attendu, trouvé %r" % (h, l[h]))
            rec["retenu_fichier"][(fam, pol)] = l[h].strip() == "1"
        for (fam, pol), h in colonnes_classe.items():
            if l[h].strip() in ("", "-"):
                continue
            rec["classe"][(fam, pol)] = _classe_couple(l[h])
        couples[cle] = rec
    return couples, {"entete": entete, "retenu": {"%s%s" % (f, ("-" + p) if p else ""): h for (f, p), h in colonnes_retenu.items()},
                     "classe": {"%s%s" % (f, ("-" + p) if p else ""): h for (f, p), h in colonnes_classe.items()},
                     "o3s": {n: d["cols"] for n, d in o3s_var.items()}, "o3s_variantes": o3s_var}


def nom_variante(famille, politique):
    return famille + ("-" + politique if politique else "")


def vue_variante(rec, variante):
    """(retenu, classe) d'un couple pour une variante. O2-r, O2-e : la colonne « retenu » du fichier ; K0 et O1 : tout est retenu [SPEC § 2]. O3-A / O3-A+ : classe du couple, et rétention déduite de la politique [O3 § 3.7] — R1 garde tout, R2 retire
    couple_non_soutenu, R3 ne garde que couple_corrobore ; la colonne du fichier, si elle existe, est recoupée à part."""
    if variante in ("K0", "O1"):
        return True, None  # [SPEC § 2] K0 : tous les couples ; O1 : ordre seul, aucun retrait ; les colonnes du fichier, si elles existent, sont recoupées
    if variante in ("O2-r", "O2-e"):
        r = rec["retenu_fichier"].get((variante, None))
        if r is None:
            raise ErreurFormat("colonne « retenu » absente pour %s" % variante)
        return r, None
    fam, pol = variante.rsplit("-", 1)
    classe = rec["classe"].get((fam, pol)) or rec["classe"].get((fam, None))
    if classe is None:
        raise ErreurFormat("classe absente pour %s (couple %s)" % (variante, rec["lemme"]))
    if pol == "R1":
        r = True
    elif pol == "R2":
        r = classe != "couple_non_soutenu"
    else:
        r = classe == "couple_corrobore"
    return r, classe


def divergences_retenu(couples):
    """Recoupe la colonne « retenu » du fichier avec la rétention de la spécification (K0, O1 : tout ; O3-A, O3-A+ : déduite de la classe
    [O3 § 3.7]) ; liste les écarts [jamais en silence]."""
    ecarts = collections.Counter()
    exemples = collections.defaultdict(list)
    for cle, rec in couples.items():
        cibles = [(v, None) for v in ("K0", "O1")] + [(f, p) for f in ("O3-A", "O3-A+") for p in POLITIQUES]
        for fam, pol in cibles:
            col = rec["retenu_fichier"].get((fam, pol))
            if col is None:
                continue
            v = nom_variante(fam, pol)
            if vue_variante(rec, v)[0] != col:
                ecarts[v] += 1
                if len(exemples[v]) < 5:
                    exemples[v].append(cle)
    return dict(ecarts), {k: v for k, v in exemples.items()}


def _ordre_fichier_egal_o1(couples):
    """Vrai si, pour chaque lemme, l'ordre d'apparition dans couples.tsv est l'ordre de rang_o1 (alors il n'est pas un ordre K0 indépendant)."""
    return all(rec["ordre_fichier"] + 1 == rec["rang"] for rec in couples.values())


def construire_vues(couples):
    """Pour chaque variante : retenu, classe et ordre (rang dans le lemme parmi les retenus) de chaque couple.
    Ordres [SPEC § 2, O1 ; O3 § 3.7, R1] : O1 = rang O1 ; K0-fichier = ordre d'apparition dans couples.tsv ; K0-offset = offset croissant ;
    O3 R1/R2/R3 = classe (corrobore < incertain < non_soutenu) puis rang O1 (lecture de « la classe sert de rang dans la préférence,
    cas O1 amélioré »). Les couples non retenus n'ont pas de rang."""
    par_lemme = collections.defaultdict(list)
    for cle in couples:
        par_lemme[cle[0]].append(cle)
    vues = {}
    for v in VARIANTES + ["K0@offset", "O1@cut"]:
        vues[v] = {}
    for lemme, cles in par_lemme.items():
        for v in VARIANTES:
            ret = {c: vue_variante(couples[c], v) for c in cles}
            gardes = [c for c in cles if ret[c][0]]
            if v.startswith("O3"):
                gardes.sort(key=lambda c: (ORDRE_CLASSE[ret[c][1]], couples[c]["rang"], c[1]))
            elif v == "O1":
                gardes.sort(key=lambda c: (couples[c]["rang"], c[1]))
            else:
                gardes.sort(key=lambda c: (couples[c]["ordre_fichier"], c[1]))
            rangs = {c: i + 1 for i, c in enumerate(gardes)}
            for c in cles:
                vues[v][c] = {"retenu": ret[c][0], "classe": ret[c][1], "rang": rangs.get(c), "m": len(cles)}
        tous = sorted(cles, key=lambda c: c[1])
        for i, c in enumerate(tous):
            vues["K0@offset"][c] = {"retenu": True, "classe": None, "rang": i + 1, "m": len(cles)}
    del vues["O1@cut"]
    return vues


# ---------------------------------------------------------------------------------------------------------------------------
# Mesures
# ---------------------------------------------------------------------------------------------------------------------------
def _it_grappe(it):
    return it["fkey"]


def _jugeable(it):
    return it["label"] in ("oui", "non")


def preparer_p1(items_p1, couples, vues):
    """Rattache chaque couple P1 nominal aux sorties. Hors périmètre nominal ou absent des sorties : compté à part, jamais en silence."""
    absents, hors = [], []
    for it in items_p1:
        it["vues"] = None
        if not it["nominal"]:
            hors.append(it)
            continue
        cle = (cle_recherche(it["fkey"]), it["synset"])
        if cle not in couples:
            absents.append(it)
            continue
        it["cle_couple"] = cle
        it["vues"] = {v: vues[v][cle] for v in vues}
    return absents, hors


def m1_variante(items, v, moitie_):
    """M1 [SPEC § 4, O3 § 4.2] : part pondérée de couples faux (P1 = non) parmi les couples retenus par la variante, avec intervalle par
    grappes sur le lemme ; couverture = part pondérée des couples de K0 retenus."""
    dom = lambda it: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it)
    ret = lambda it: dom(it) and it["vues"][v]["retenu"]
    faux = lambda it: it["label"] == "non"
    out = {"faux": rapport(items, faux, ret, _it_grappe)}
    out["couverture"] = rapport(items, lambda it: it["vues"][v]["retenu"], dom, _it_grappe)
    return out


def groupes_p1(items, moitie_, v):
    """M1 par strate source (D, DW, W), par strate (polysémie du pivot) pour la variante v [O3 § 4.2]."""
    sortie = {"source": {}, "strate": {}}
    base = lambda it: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it)
    for s in ("D", "DW", "W"):
        ret = lambda it, s=s: base(it) and it["source"] == s and it["vues"][v]["retenu"]
        sortie["source"][s] = rapport(items, lambda it: it["label"] == "non", ret, _it_grappe)
    for st in sorted({it["strate"] for it in items if it["vues"] is not None}):
        ret = lambda it, st=st: base(it) and it["strate"] == st and it["vues"][v]["retenu"]
        sortie["strate"][st] = rapport(items, lambda it: it["label"] == "non", ret, _it_grappe)
    return sortie


def m3_p1(items, v, moitie_):
    """M3 [SPEC § 4] : part pondérée des couples vrais (P1 = oui) non retenus."""
    dom = lambda it: it["moitie"] == moitie_ and it["vues"] is not None and it["label"] == "oui"
    return rapport(items, lambda it: not it["vues"][v]["retenu"], dom, _it_grappe)


def mcnemar_variante(items, v, moitie_):
    """Comparaison appariée K0 vs variante [O3 § 4.5, McNemar]. Unité : couple P1 jugeable de la moitié. Décision de K0 : retenir tout, juste
    si P1 = oui ; décision de la variante : juste si (retenu et oui) ou (non retenu et non). b = K0 juste, variante fausse (vrais perdus) ;
    c = K0 faux, variante juste (faux écartés). p : binomial exact bilatéral. Version pondérée en plus (poids de strate)."""
    b = c = 0
    bw = cw = 0.0
    for it in items:
        if it["moitie"] != moitie_ or it["vues"] is None or not _jugeable(it):
            continue
        oui = it["label"] == "oui"
        r = it["vues"][v]["retenu"]
        k0_juste, v_juste = oui, (r and oui) or (not r and not oui)
        if k0_juste and not v_juste:
            b += 1
            bw += it["poids"]
        elif v_juste and not k0_juste:
            c += 1
            cw += it["poids"]
    return {"b_vrais_perdus": b, "c_faux_ecartes": c, "p": mcnemar_exact(b, c), "b_pondere": bw, "c_pondere": cw}


def delta_precision(items, v, moitie_):
    """Différence de part de faux (variante - K0) sur les mêmes couples, intervalle par grappes (comparaison appariée pondérée)."""
    dom = lambda it: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it)
    ret = lambda it: dom(it) and it["vues"][v]["retenu"]
    return difference_rapports(items, lambda it: it["label"] == "non", ret, lambda it: it["label"] == "non", dom, _it_grappe)


def m2_lemmes(couples, vues, v, moitie_, lemmes=None):
    """M2 [SPEC § 4] : lemmes sans aucun sens retenu (types). `lemmes` : sous-ensemble (clés) ; sinon tous les lemmes de couples.tsv."""
    tous = collections.defaultdict(bool)
    for (lem, syn), vue in vues[v].items():
        if moitie(lem) == moitie_:
            tous[lem] = tous[lem] or vue["retenu"]
    if lemmes is not None:
        tous = {l: r for l, r in tous.items() if l in lemmes}
    n = len(tous)
    sans = sum(1 for r in tous.values() if not r)
    return wilson_comptes(sans, n)


def comptes_couples(couples, vues, v, moitie_):
    n = r = 0
    for (lem, syn), vue in vues[v].items():
        if moitie(lem) == moitie_:
            n += 1
            r += vue["retenu"]
    return {"retenus": r, "total": n}


def precision_rang(items, vue_nom, moitie_, r_max):
    """O1 [SPEC § 4] : précision du sens de rang <= r_max par lemme, pour l'ordre `vue_nom` (rang parmi les couples retenus du lemme).
    Estimateur pondéré : parmi les couples P1 jugeables de rang <= r_max, part de oui ; c'est la précision du premier sens (r_max = 1) ou des
    deux premiers (r_max = 2) du lemme, estimée sur l'échantillon P1 (un lemme n'a généralement qu'un couple étiqueté)."""
    dom = lambda it: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it) and (it["vues"][vue_nom]["rang"] or 10 ** 9) <= r_max
    return rapport(items, lambda it: it["label"] == "oui", dom, _it_grappe)


def precision_rang_aleatoire(items, moitie_, r_max):
    """Ordre K0 pris au hasard (espérance analytique) : un couple d'un lemme à m sens est parmi les r_max premiers avec la probabilité
    min(r_max, m)/m ; estimateur du rapport avec poids w * min(r_max, m)/m. (Lecture « ordre aléatoire » de l'ordre K0, qui n'est pas défini
    par la spécification : voir RESULTATS.md.)"""
    par = collections.defaultdict(list)
    for it in items:
        par[it["strate"]].append(it)
    num = den = 0.0
    for L in par.values():
        N, n = L[0]["N_h"], len(L)
        for it in L:
            if it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it):
                m = it["vues"]["K0"]["m"]
                p = min(r_max, m) / m
                den += N / n * p
                num += N / n * p * (it["label"] == "oui")
    return {"estimation": (num / den) if den else None, "N_domaine_estime": den}


def courbe_points(items, couples, vues, moitie_):
    """Courbe précision/couverture de toutes les variantes [O3 § 4.2 : M1, M2, M3 ensemble]. Chaque point : variante, couverture (couples
    de K0 retenus, comptes exacts ; part pondérée P1 avec intervalle), précision = 1 - faux (pondérée, intervalle par grappes), M2 (lemmes
    sans sens), M3 (vrais perdus pondérés). Points additionnels pour les ordres : sens de rang <= r (O1, O3 R1 classe+rang)."""
    pts = []
    for v in VARIANTES:
        m1 = m1_variante(items, v, moitie_)
        pts.append({"variante": v, "exact": comptes_couples(couples, vues, v, moitie_), "faux": m1["faux"], "couverture": m1["couverture"],
                    "m2": m2_lemmes(couples, vues, v, moitie_), "m3": m3_p1(items, v, moitie_)})
    for ordre in ("O1", "O3-A-R1", "O3-A+-R1"):
        for r in (1, 2, 3):
            dom = lambda it, r=r, ordre=ordre: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it)
            ret = lambda it, r=r, ordre=ordre: dom(it) and (it["vues"][ordre]["rang"] or 10 ** 9) <= r
            n = sum(1 for (lem, syn), vue in vues[ordre].items() if moitie(lem) == moitie_ and (vue["rang"] or 10 ** 9) <= r)
            tot = sum(1 for (lem, syn) in vues[ordre] if moitie(lem) == moitie_)
            pts.append({"variante": "%s[rang<=%d]" % (ordre, r), "exact": {"retenus": n, "total": tot},
                        "faux": rapport(items, lambda it: it["label"] == "non", ret, _it_grappe),
                        "couverture": rapport(items, lambda it, r=r, ordre=ordre: (it["vues"][ordre]["rang"] or 10 ** 9) <= r, dom, _it_grappe),
                        "m2": None, "m3": rapport(items, lambda it, r=r, ordre=ordre: (it["vues"][ordre]["rang"] or 10 ** 9) > r,
                                                  lambda it: it["moitie"] == moitie_ and it["vues"] is not None and it["label"] == "oui", _it_grappe)})
    return pts


# --- M3 / M4 sur les 152 éléments et les appuis X7.1 -----------------------------------------------------------------------
def vue_element(el, couples, vues, v):
    cle = (cle_recherche(el["lemme"]), el["synset"])
    if cle not in couples:
        return None
    return vues[v][cle]


def _statut(vue, v):
    """(écarté, rétrogradé, en tête) d'un couple pour la variante v. « Rétrogradé » n'a pas le même sens d'une variante à l'autre : O3 = classe
    autre que couple_corrobore ; O1 = rang > 1 ; K0 et O2 : jamais. Les colonnes qui l'utilisent ne se comparent donc pas entre familles."""
    ecarte = not vue["retenu"]
    if v.startswith("O3S"):  # variantes O3-S : en tête = rang 1 dans l'ordre de la variante (qualifier sans retirer : pas de couple_corrobore)
        tete = vue["retenu"] and vue["rang"] == 1
        retrograde = vue["retenu"] and not tete
    elif v.startswith("O3"):
        tete = vue["classe"] == "couple_corrobore"
        retrograde = vue["retenu"] and not tete
    elif v == "O1":
        tete = vue["retenu"] and vue["rang"] == 1
        retrograde = vue["retenu"] and not tete
    else:
        tete, retrograde = vue["retenu"], False
    return ecarte, retrograde, tete


def m3_m4_elements(elements, couples, vues, moitie_, variantes=None):
    """M3 (E1 = oui perdus sur les 152 éléments) et M4 (E1 != oui écartés ou rétrogradés ; corrects gardés en tête) [SPEC § 4].
    ÉLÉMENTS : couple (lemme, s0). Élément « non nominal » (5 sur 152) : hors portée, compté à part (le bilan les compte comme conservés) ;
    élément nominal absent de couples.tsv : compté à part. « Écarté » = non retenu par la variante. « Rétrogradé » = retenu mais pas en tête :
    pour O3-A / O3-A+, classe du couple autre que couple_corrobore ; pour O1, rang > 1 dans le lemme (définitions différentes : non comparable
    entre familles de variantes). « Gardé en tête » = couple_corrobore (O3) ou rang 1 (O1). Lecture prudente (bilan) : E1 != oui = non ou incertain.
    APPUIS X7.1 (183) : chaque appui est apparié à son propre couple (lemme, sn) ; un appui sans sn (couverture) ou sur s0 prend le couple (lemme, s0).
    Le jugement E1 d'un appui est celui de son propre couple, lu parmi les 152 éléments ; un appui dont le couple n'a pas de jugement est hors
    dénominateur des colonnes E1 (compté dans `appuis_sans_jugement`), un appui dont le couple n'est pas nominal ou pas dans K0 est compté à part
    (`appuis_hors_perimetre_nominal`, `appuis_hors_k0`). Les appuis `ok` (aucun défaut E1, E2, K) sont mesurés sur leur propre couple."""
    sel = [e for e in elements if e["moitie"] == moitie_]
    out = {"n_elements": len(sel), "non_nominaux": sum(1 for e in sel if not e["nominal"]),
           "absents": [e["id"] for e in sel if e["nominal"] and vue_element(e, couples, vues, "K0") is None], "variantes": {}}
    variantes = VARIANTES if variantes is None else variantes
    e1_par_couple = {(cle_recherche(e["lemme"]), e["synset"]): e["e1"] for e in elements}
    for v in variantes:
        c = collections.Counter()
        for e in sel:
            if e["nominal"]:
                vue = vue_element(e, couples, vues, v)
                if vue is not None:
                    grp = "E1!=oui" if e["e1"] != "oui" else "E1=oui"
                    ecarte, retrograde, tete = _statut(vue, v)
                    c[(grp, "elements", "total")] += 1
                    c[(grp, "elements", "ecartes")] += ecarte
                    c[(grp, "elements", "retrogrades")] += retrograde
                    c[(grp, "elements", "ecartes_ou_retrogrades")] += (ecarte or retrograde)
                    c[(grp, "elements", "en_tete")] += tete
                    c[(grp, "elements", "retenus")] += (not ecarte)
            for ap in e["appuis_detail"]:
                c[("appuis_tous", "appuis", "total")] += 1
                if not ap["synset"].endswith("-n"):
                    c[("appuis_hors_perimetre_nominal", "appuis", "total")] += 1
                    continue
                cle = (cle_recherche(e["lemme"]), ap["synset"])
                vue = vues[v].get(cle)
                if vue is None:
                    c[("appuis_hors_k0", "appuis", "total")] += 1
                    continue
                ecarte, retrograde, tete = _statut(vue, v)
                if ap["defaut"] == "ok":
                    c[("appuis_ok", "appuis", "total")] += 1
                    c[("appuis_ok", "appuis", "ecartes")] += ecarte
                    c[("appuis_ok", "appuis", "en_tete")] += tete
                    c[("appuis_ok", "appuis", "retenus")] += (not ecarte)
                e1 = e1_par_couple.get(cle)
                if e1 is None:
                    c[("appuis_sans_jugement", "appuis", "total")] += 1
                    continue
                grp = "E1!=oui" if e1 != "oui" else "E1=oui"
                c[(grp, "appuis", "total")] += 1
                c[(grp, "appuis", "ecartes")] += ecarte
                c[(grp, "appuis", "retrogrades")] += retrograde
                c[(grp, "appuis", "ecartes_ou_retrogrades")] += (ecarte or retrograde)
                c[(grp, "appuis", "en_tete")] += tete
                c[(grp, "appuis", "retenus")] += (not ecarte)
        out["variantes"][v] = {"|".join(k): n for k, n in sorted(c.items())}
    # M2 sur le vocabulaire des éléments : lemmes (types) et occurrences (éléments, appuis) sans aucun sens retenu [SPEC § 4]
    lem_els = collections.defaultdict(list)
    for e in sel:
        if e["nominal"] and vue_element(e, couples, vues, "K0") is not None:
            lem_els[cle_recherche(e["lemme"])].append(e)
    out["m2_elements"] = {}
    for v in variantes:
        gardes = {c[0] for c, vue in vues[v].items() if vue["retenu"]}
        sans = [l for l in lem_els if l not in gardes]
        out["m2_elements"][v] = {"types": wilson_comptes(len(sans), len(lem_els)),
                                 "elements": wilson_comptes(sum(len(lem_els[l]) for l in sans), sum(len(x) for x in lem_els.values())),
                                 "appuis": wilson_comptes(sum(len(e["appuis"]) for l in sans for e in lem_els[l]),
                                                          sum(len(e["appuis"]) for x in lem_els.values() for e in x))}
    return out


# --- M1b : classes × étiquettes ---------------------------------------------------------------------------------------------
def classe_etiquette_couples(items, moitie_, v):
    """Table classe de couple × étiquette P1 (comptes bruts et part pondérée de oui avec intervalle par grappes)."""
    out = {}
    for cl in CLASSES_COUPLE:
        sel = [it for it in items if it["moitie"] == moitie_ and it["vues"] is not None and it["vues"][v]["classe"] == cl]
        cnt = collections.Counter(it["label"] for it in sel)
        dom = lambda it, cl=cl: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it) and it["vues"][v]["classe"] == cl
        out[cl] = {"oui": cnt["oui"], "non": cnt["non"], "indecidable": cnt["indecidable"],
                   "part_oui_ponderee": rapport(items, lambda it: it["label"] == "oui", dom, _it_grappe)}
    return out


def indexer_appuis(appuis):
    idx = collections.defaultdict(list)
    for a in appuis:
        idx[(a["cle"], a["synset"])].append(a)
    return idx


def n2_entree(appuis):
    """Recomptage indépendant de S2 au niveau de l'entrée [O3 § 3.4] : pour (entrée e, synset σ), nombre de formes anglaises distinctes
    parmi les appuis de e qui atteignent σ (une forme qui atteint σ est un lemme de σ à la casse près)."""
    formes = collections.defaultdict(set)
    for a in appuis:
        if a["source"] == "D":
            formes[(a["cle"], a["entree"], a["synset"])].add(a["forme"])
    return {k: len(v) for k, v in formes.items()}


def classe_unite(rows, fam):
    """Classe d'une unité P2b d'après les appuis correspondants : unique, sinon « mixte »."""
    cls = {(a[fam][0], a[fam][1] if a[fam][0] != "corrobore" else "") for a in rows}
    if len(cls) == 1:
        c, r = next(iter(cls))
        return c + ("(%s)" % r if r else "")
    return "mixte"


def apparier_unites(unites, idx):
    """Rattache chaque unité P2b (couple, mot anglais) aux lignes d'appuis.tsv (même lemme, même synset, même forme anglaise : NFC, « _ » en
    espace, casse exacte ; à défaut, casse repliée, compté à part). Unités sans ligne : comptées à part."""
    res, absentes, repliees = [], [], 0
    for u in unites:
        rows = [a for a in idx.get((cle_recherche(u["fkey"]), u["synset"]), []) if a["source"] == "D"]
        w = normaliser_forme(u["w"])
        exact = [a for a in rows if a["forme"] == w]
        if not exact:
            exact = [a for a in rows if a["forme"].casefold() == w.casefold()]
            if exact:
                repliees += 1
        if not exact:
            absentes.append(u["id"])
            continue
        res.append((u, exact))
    return res, absentes, repliees


def m1b_p2b(appariees, moitie_, fam):
    """M1b [SPEC § 4, O3 § 4.2] : classe d'appui × étiquette P2b. Pour chaque classe (et raison) : n, oui, non (dont motifs), part de oui
    pour `corrobore`, part de non (= précision de `refute`) pour `refute`, avec bornes de Wilson (comptes non pondérés)."""
    tab = collections.defaultdict(lambda: collections.Counter())
    for u, rows in appariees:
        if u["moitie"] != moitie_ or u["label"] is None:
            continue
        c = classe_unite(rows, fam)
        tab[c][u["label"]] += 1
        if u["label"] == "non":
            tab[c]["motif:" + u["motif"]] += 1
    out = {}
    for c, cnt in sorted(tab.items()):
        n = cnt["oui"] + cnt["non"]
        out[c] = {"n": n, "oui": wilson_comptes(cnt["oui"], n), "non": wilson_comptes(cnt["non"], n),
                  "non_hors_sens_voisin": wilson_comptes(cnt["non"] - cnt["motif:sens_voisin"], n),
                  "motifs": {k[6:]: v for k, v in cnt.items() if k.startswith("motif:")}}
    return out


def independance_T_W(appariees, appuis, p1_index_source, moitie_, graine, replicas=2000):
    """Indépendance des familles T (S2) et W (S7) sur les unités P2b du `moitie_` [SPEC § 2, ETUDE § 3.4 et MESURE_RESSOURCES_LEXICALES § 7.1] :
    rapport « part des erreurs de A reprises par B / part des corrects de A repris par B ». Unité : (couple, mot anglais) ; erreur = P2b non,
    correct = P2b oui. Seuil : un rapport > 0,5 marque « familles non indépendantes » [SPEC § 2]. Intervalle : bootstrap par grappes du lemme,
    percentiles 2,5 et 97,5, graine fixée.
    T (convergence, n2 >= 2, au niveau de l'entrée) est lu de deux façons, toutes deux rapportées : « T_moteur » (colonne n2 du classement, casse exacte,
    seulement si la colonne existe) et « T_recompte » (recomptage de l'évaluateur : formes anglaises distinctes atteignant le synset dans l'entrée, casse
    pliée ; plus large). W (lien WOLF) est lu des bancs (P1 : source DW) : « W_bancs », primaire, indépendant du classement ; « W_moteur » (colonne s7)
    en recoupement. Séries rapportées : T_moteur -> W_bancs (principale si la colonne n2 existe), T_recompte -> W_bancs, T_moteur -> W_moteur."""
    n2 = n2_entree(appuis)
    unites = []
    for u, rows in appariees:
        if u["moitie"] != moitie_ or u["label"] is None:
            continue
        T_rec = any(n2.get((a["cle"], a["entree"], a["synset"]), 0) >= 2 for a in rows)
        T_mot = any(a["n2_fichier"] >= 2 for a in rows) if all(a["n2_fichier"] is not None for a in rows) else None
        W_mot = any(a["s7_fichier"] for a in rows) if all(a["s7_fichier"] is not None for a in rows) else None
        W_banc = p1_index_source.get(u["id_p1"]) in ("DW", "W")
        unites.append({"fkey": u["fkey"], "T_recompte": T_rec, "T_moteur": T_mot, "W_bancs": W_banc, "W_moteur": W_mot, "err": u["label"] == "non"})

    def calcul(us, A, B):
        er = [u for u in us if u["err"] and u[A]]
        ok = [u for u in us if not u["err"] and u[A]]
        pe = sum(1 for u in er if u[B]) / len(er) if er else None
        po = sum(1 for u in ok if u[B]) / len(ok) if ok else None
        rap = (pe / po) if (pe is not None and po) else None
        return {"erreurs_A": len(er), "erreurs_A_reprises_B": sum(1 for u in er if u[B]), "corrects_A": len(ok),
                "corrects_A_repris_B": sum(1 for u in ok if u[B]), "part_erreurs": pe, "part_corrects": po, "rapport": rap}

    par_lemme = collections.defaultdict(list)
    for u in unites:
        par_lemme[u["fkey"]].append(u)
    lemmes = sorted(par_lemme)
    series = [("T_recompte -> W_bancs", "T_recompte", "W_bancs")]
    if unites and unites[0]["T_moteur"] is not None:
        series = [("T_moteur -> W_bancs", "T_moteur", "W_bancs")] + series + ([("T_moteur -> W_moteur", "T_moteur", "W_moteur")] if unites[0]["W_moteur"] is not None else [])
    out = {"unites": len(unites), "series": []}
    for nom, A, B in series:
        for sens, (a_, b_) in (("A->B", (A, B)), ("B->A", (B, A))):
            rng = random.Random(graine)
            r = calcul(unites, a_, b_)
            r["part_erreurs_wilson"] = wilson_comptes(r["erreurs_A_reprises_B"], r["erreurs_A"])
            r["part_corrects_wilson"] = wilson_comptes(r["corrects_A_repris_B"], r["corrects_A"])
            vals = []
            if lemmes:
                for _ in range(replicas):
                    tir = list(itertools.chain.from_iterable(par_lemme[lemmes[rng.randrange(len(lemmes))]] for _ in lemmes))
                    rr = calcul(tir, a_, b_)["rapport"]
                    if rr is not None:
                        vals.append(rr)
            vals.sort()
            r["rapport_ic95"] = (vals[int(0.025 * len(vals))], vals[min(len(vals) - 1, int(0.975 * len(vals)))]) if len(vals) >= 50 else None
            r["replicas_valides"] = len(vals)
            r["non_independantes"] = (r["rapport"] is not None and r["rapport"] > 0.5)
            r["serie"] = nom
            r["lecture"] = ("%s -> %s" % (a_, b_))
            out["series"].append(r)
    return out


def coherence_corrobore(appuis):
    """Contrôle de cohérence (oracle contre moteur) : tout appui `corrobore` d'O3-A suppose S2 (n2 >= 2) [SPEC § 2, O3-A]. Écarts listés
    (jamais corrigés) : un appui corrobore dont le recomptage de n2 au niveau de l'entrée est < 2. WOLF-only (source W) : sans entrée, non testé."""
    n2 = n2_entree(appuis)
    corro = [a for a in appuis if a["source"] == "D" and a["A"][0] == "corrobore"]
    ecarts = [a for a in corro if n2.get((a["cle"], a["entree"], a["synset"]), 0) < 2]
    ecarts_mot = [a for a in corro if a["n2_fichier"] is not None and a["n2_fichier"] < 2]
    # recoupement n2 du classement (casse exacte) contre le recomptage (casse pliée) : le recomptage ne peut pas être inférieur
    plus_bas = [a for a in appuis if a["n2_fichier"] is not None and a["n2_fichier"] > n2.get((a["cle"], a["entree"], a["synset"]), 0)]
    plus_haut = sum(1 for a in appuis if a["n2_fichier"] is not None and a["n2_fichier"] < n2.get((a["cle"], a["entree"], a["synset"]), 0))
    franchit = sum(1 for a in appuis if a["n2_fichier"] is not None and a["n2_fichier"] < 2 <= n2.get((a["cle"], a["entree"], a["synset"]), 0))
    return {"appuis_corrobore_D": len(corro), "sans_n2_2": len(ecarts), "sans_n2_2_moteur": len(ecarts_mot),
            "n2_moteur_superieur_au_recompte": len(plus_bas), "n2_moteur_inferieur_au_recompte": plus_haut, "n2_moteur_lt2_recompte_ge2": franchit,
            "exemples": [(a["lemme"], a["entree"], a["synset"], a["forme"]) for a in (ecarts_mot or ecarts)[:5]]}


# ---------------------------------------------------------------------------------------------------------------------------
# Recalcul des chiffres publiés (étape préalable)
# ---------------------------------------------------------------------------------------------------------------------------
PUBLIES_BILAN = [  # (nom, domaine, publié en %, borne basse, borne haute) ; source : campagne/RESULTATS_P1.md, § 1 et § 2
    ("K entier", lambda it: True, 56.6, 53.5, 59.7),
    ("D seul", lambda it: it["source"] == "D", 81.6, 76.6, 85.8),
    ("W seul", lambda it: it["source"] == "W", 49.5, 43.5, 55.6),
    ("DW", lambda it: it["source"] == "DW", 28.3, 23.6, 33.6),
    ("pivot à un synset (D|n1)", lambda it: it["strate"] == "D|n1", 36.6, 27.6, 46.5),
]


def reproduire_bilan(items):
    """Recalcule les chiffres publiés du bilan pour K0 sur P1 [mandat : à retrouver avant toute autre mesure]. Estimateur du bilan (sans grappes)."""
    lignes, ok = [], True
    for nom, dom, pub, lo, hi in PUBLIES_BILAN:
        r = rapport(items, lambda it: it["label"] == "non", lambda it, dom=dom: dom(it) and _jugeable(it))
        est = 100 * r["estimation"]
        bas, haut = 100 * r["bas"], 100 * r["haut"]
        egal = round(est, 1) == pub and round(bas, 1) == lo and round(haut, 1) == hi
        ok = ok and egal
        lignes.append({"ensemble": nom, "calcule": round(est, 1), "bas": round(bas, 1), "haut": round(haut, 1), "publie": pub, "publie_bas": lo,
                       "publie_haut": hi, "identique": egal, "n_jugeables": r["n_domaine"]})
    return lignes, ok


# ---------------------------------------------------------------------------------------------------------------------------
# Variantes structurelles O3-S : format des sorties, vues, mesures [V = SPEC_VARIANTES_STRUCTURELLES.md]
# ---------------------------------------------------------------------------------------------------------------------------
# FORMAT ATTENDU DES SORTIES O3-S (choix de l'évaluateur, à confirmer avec le classement ; toute autre forme est une ErreurFormat) :
#   couples.tsv, en plus des colonnes de SPEC_PROTOTYPES :
#     type_erreur (alias : type_erreur_presume, type_d_erreur, type_d_erreur_presume) : une seule colonne par couple [V § 1, S3], valeurs
#         pivot_polyseme(N) (N >= 2), casse_repliee, sens_source_disperse(K) (K >= 2), refute_certifie(R), aucun ;
#     pour chaque variante X de {casse, pivot, sens_source, faux, rang, tout} (identifiant o3s_X ; l'ablation F-17 de X porte le suffixe
#         _sans_f17, p. ex. o3s_sens_source_sans_f17) : classe_o3s_X (corrobore | refute(R) | incertain(R) ; les alias couple_corrobore
#         et couple_incertain sont acceptés ; couple_non_soutenu est REFUSÉ : un refute exige un certificat typé [V § 1, S2]), éventuellement
#         raison_o3s_X ; retenu_o3s_X (0/1 ; obligatoire pour faux et tout, les vues avec retrait [V § 3] ; absent = tout retenu [V § 1, S1]) ;
#         rang_o3s_X ou ordre_o3s_X (entier, permutation de 1..m par lemme ; obligatoire pour rang et tout [V § 2]).
#   appuis.tsv (facultatif) : classe_o3s_X avec la même grammaire, appui par appui ; sert à la précision de refute(R) selon P2b.
O3S_IDS = ("casse", "pivot", "sens_source", "faux", "rang", "tout")
O3S_AVEC_CLASSE = ("casse", "pivot", "sens_source", "faux", "tout")
O3S_AVEC_RETRAIT = ("faux", "tout")  # [V § 2, § 3] : « vue avec retrait »
O3S_AVEC_ORDRE = ("rang", "tout")  # [V § 2] : ordre o3s_rang
O3S_F17 = ("sens_source", "tout")  # [V § 1, S4 ; § 2] : utilisent les liens de sens ou les gloses de DBnary : ablation obligatoire
SEUIL_REFUTE = 0.95  # [V § 3] : borne basse de Wilson 95 % de la précision de refute(R)
ALIAS_TYPE_ERREUR = ("type_erreur", "type_erreur_presume", "type_d_erreur", "type_d_erreur_presume", "type_erreur_structurelle")
_RE_O3S = re.compile(r"(?:^|_)o3_?s_(casse|pivot|sens_source|faux|rang|tout)(_sans_f17|_avec_f17)?(?:_|$)")
_NATURES_O3S = {"classe": "classe", "raison": "raison", "retenu": "retenu", "rang": "ordre", "ordre": "ordre"}


def nom_o3s(ident, ablation=False):
    return "O3S-%s%s" % (ident, "/sans-F17" if ablation else "")


def colonnes_o3s(entete):
    """En-têtes normalisés -> {nom de variante: {"id", "ablation", "cols": {nature: en-tête}}}. Une colonne O3-S de nature inconnue ou en double
    est une ErreurFormat (jamais de lecture approximative)."""
    out = {}
    for h in entete:
        m = _RE_O3S.search(h)
        if not m:
            continue
        ident, abl = m.group(1), m.group(2) == "_sans_f17"
        nature = next((_NATURES_O3S[t] for t in h[:m.start()].split("_") if t in _NATURES_O3S), None)
        if nature is None:
            raise ErreurFormat("colonne O3-S de nature inconnue (attendu classe, raison, retenu, rang ou ordre) : %s" % h)
        nom = nom_o3s(ident, abl)
        d = out.setdefault(nom, {"id": ident, "ablation": abl, "cols": {}})
        if nature in d["cols"]:
            raise ErreurFormat("colonne O3-S en double (%s, %s) : %s et %s" % (nom, nature, d["cols"][nature], h))
        d["cols"][nature] = h
    return out


def parse_classe_o3s(valeur, raison=""):
    """Classe d'une variante O3-S -> (base, raison). Grammaire : corrobore | refute(R) | incertain(R) ; couple_corrobore, couple_incertain en
    alias. `refute` sans raison (certificat typé) est une ErreurFormat [V § 1, S2] ; couple_non_soutenu aussi : il ne dit pas quel certificat."""
    v = valeur.strip()
    m = re.match(r"^(corrobore|refute|incertain|couple_corrobore|couple_incertain|couple_non_soutenu)\s*(?:\((.*)\))?$", v)
    if not m:
        raise ErreurFormat("classe O3-S inconnue : %r" % valeur)
    base = {"couple_corrobore": "corrobore", "couple_incertain": "incertain"}.get(m.group(1), m.group(1))
    if base == "couple_non_soutenu":
        raise ErreurFormat("couple_non_soutenu refusé pour une variante O3-S : écrire refute(R) avec son certificat [V § 1, S2] : %r" % valeur)
    r = (m.group(2) or raison or "").strip()
    if base == "refute" and not r:
        raise ErreurFormat("refute sans raison typée (certificat) [V § 1, S2] : %r" % valeur)
    return base, r


def parse_type_erreur(valeur):
    """Type d'erreur présumé [V § 1, S3] -> (famille, paramètre) ; paramètre : N, K (entiers >= 2), R (texte) ou None."""
    v = valeur.strip()
    if v in ("aucun", "casse_repliee"):
        return v, None
    m = re.match(r"^(pivot_polyseme|sens_source_disperse|refute_certifie)\((.+)\)$", v)
    if not m:
        raise ErreurFormat("type d'erreur inconnu : %r (attendu pivot_polyseme(N), casse_repliee, sens_source_disperse(K), refute_certifie(R), aucun)" % valeur)
    fam, p = m.group(1), m.group(2).strip()
    if fam == "refute_certifie":
        return fam, p
    if not re.match(r"^\d+$", p) or int(p) < 2:
        raise ErreurFormat("%s : entier >= 2 attendu, trouvé %r" % (fam, p))
    return fam, int(p)


def strate_pivot(n):
    """Strates de N du pivot [V § 2, o3s_pivot] : 2, 3-4, >= 5 (N < 2 : pas un pivot polysémique)."""
    if n < 2:
        raise ErreurFormat("strate de pivot : N >= 2 attendu, trouvé %r" % n)
    return "2" if n == 2 else ("3-4" if n <= 4 else ">=5")


def _n_de_raison_pivot(raison):
    m = re.match(r"^pivot_polyseme\((\d+)\)$", raison or "")
    return int(m.group(1)) if m else None


def lire_o3s_couples(entete, lignes, c_lemme, c_syn, c_prv, c_rang):
    """Lit les colonnes O3-S de couples.tsv. Retourne (variantes, details par ligne : liste de (type, {nom: {classe, retenu, ordre}}))."""
    var = colonnes_o3s(entete)
    if not var:
        return {}, [None] * len(lignes)
    c_type = next((a for a in ALIAS_TYPE_ERREUR if a in entete), None)
    if c_type is None:
        raise ErreurFormat("colonnes O3-S présentes mais colonne du type d'erreur absente [V § 1, S3] (alias : %s) ; en-têtes : %s" % (", ".join(ALIAS_TYPE_ERREUR), ", ".join(entete)))
    for nom, d in var.items():
        c, i = d["cols"], d["id"]
        if i in O3S_AVEC_CLASSE and "classe" not in c:
            raise ErreurFormat("%s : colonne de classe absente" % nom)
        if i in O3S_AVEC_RETRAIT and "retenu" not in c:
            raise ErreurFormat("%s : colonne « retenu » absente (vue avec retrait) [V § 2, § 3]" % nom)
        if i in O3S_AVEC_ORDRE and "ordre" not in c:
            raise ErreurFormat("%s : colonne d'ordre (rang_%s ou ordre_%s) absente [V § 2]" % (nom, nom.lower().replace("-", "_"), nom.lower().replace("-", "_")))
        if "raison" in c and "classe" not in c:
            raise ErreurFormat("%s : raison sans classe" % nom)
    details = []
    for l in lignes:
        t = parse_type_erreur(l[c_type])
        par = {}
        for nom, d in var.items():
            c = d["cols"]
            e = {"classe": None, "retenu": None, "ordre": None}
            if "classe" in c:
                e["classe"] = parse_classe_o3s(l[c["classe"]], l[c["raison"]] if "raison" in c else "")
            if "retenu" in c:
                if l[c["retenu"]].strip() not in ("0", "1"):
                    raise ErreurFormat("colonne %s : 0 ou 1 attendu, trouvé %r" % (c["retenu"], l[c["retenu"]]))
                e["retenu"] = l[c["retenu"]].strip() == "1"
            if "ordre" in c:
                try:
                    e["ordre"] = int(l[c["ordre"]])
                except ValueError:
                    raise ErreurFormat("colonne %s : entier attendu, trouvé %r" % (c["ordre"], l[c["ordre"]]))
            par[nom] = e
        details.append((t, par))
    # chaque ordre est une permutation de 1..m par lemme : un ordre « total déterministe » [V § 2]
    for nom, d in var.items():
        if "ordre" not in d["cols"]:
            continue
        par_lemme = collections.defaultdict(list)
        for l, (t, par) in zip(lignes, details):
            par_lemme[cle_recherche(l[c_lemme])].append(par[nom]["ordre"])
        mauvais = [k for k, v in par_lemme.items() if sorted(v) != list(range(1, len(v) + 1))]
        if mauvais:
            raise ErreurFormat("%s : l'ordre n'est pas une permutation de 1..m pour %d lemme(s), p. ex. %r" % (nom, len(mauvais), mauvais[:3]))
    return var, details


def construire_vues_o3s(couples, variantes):
    """Vue de chaque variante O3-S : retenu, classe, raison, type, rang (parmi les retenus), m. Retenu = colonne du fichier (obligatoire pour les
    vues avec retrait), sinon tout [V § 1, S1]. Rang : colonne d'ordre de la variante si elle en a, sinon rang O1 [V § 2 : seul o3s_rang
    et o3s_tout changent l'ordre] ; ordre total, ex æquo départagés par l'identifiant du synset."""
    par_lemme = collections.defaultdict(list)
    for cle in couples:
        par_lemme[cle[0]].append(cle)
    vues = {nom: {} for nom in variantes}
    for lemme, cles in par_lemme.items():
        for nom in variantes:
            def get(c, k):
                return couples[c]["o3s"][nom][k]
            ret = {c: (get(c, "retenu") if get(c, "retenu") is not None else True) for c in cles}
            garde = [c for c in cles if ret[c]]
            if "ordre" in variantes[nom]["cols"]:
                garde.sort(key=lambda c: (get(c, "ordre"), c[1]))
            else:
                garde.sort(key=lambda c: (couples[c]["rang"], c[1]))
            rangs = {c: i + 1 for i, c in enumerate(garde)}
            for c in cles:
                cl = get(c, "classe")
                vues[nom][c] = {"retenu": ret[c], "classe": cl[0] if cl else None, "raison": cl[1] if cl else "", "type": couples[c]["o3s_type"],
                                "rang": rangs.get(c), "m": len(cles)}
    return vues


def divergences_o3s(couples, variantes):
    """Contrôles de cohérence, listés et jamais corrigés : (a) retenu du fichier contre « sans refute » pour les vues avec retrait ;
    (b) classe refute(R) contre type refute_certifie(R) ; (c) classe incertain(pivot_polyseme(N)) contre type pivot_polyseme(N)."""
    out = {"retenu_contre_refute": collections.Counter(), "refute_sans_type": collections.Counter(), "type_sans_refute": collections.Counter(),
           "pivot_classe_contre_type": collections.Counter()}
    for cle, rec in couples.items():
        t = rec["o3s_type"]
        for nom, d in variantes.items():
            e = rec["o3s"][nom]
            cl = e["classe"]
            if d["id"] in O3S_AVEC_RETRAIT and cl is not None and e["retenu"] != (cl[0] != "refute"):
                out["retenu_contre_refute"][nom] += 1
            if cl is not None and cl[0] == "refute" and t != ("refute_certifie", cl[1]):
                out["refute_sans_type"][nom] += 1
            if cl is not None and cl[0] != "refute" and t[0] == "refute_certifie" and d["id"] in ("faux", "tout") and not d["ablation"]:
                out["type_sans_refute"][nom] += 1
            n = _n_de_raison_pivot(cl[1]) if cl else None
            if n is not None and t != ("pivot_polyseme", n):
                out["pivot_classe_contre_type"][nom] += 1
    return {k: dict(v) for k, v in out.items()}


def ablations_manquantes(variantes):
    """Variantes qui utilisent F-17 sans leur ablation `_sans_f17` dans les sorties [V § 1, S4 : « toujours rapporté avec et sans »]."""
    return sorted(n for n, d in variantes.items() if d["id"] in O3S_F17 and not d["ablation"] and nom_o3s(d["id"], True) not in variantes)


# --- groupes par type d'erreur ---------------------------------------------------------------------------------------------
GROUPES_FIXES = ["pivot_polyseme N=2", "pivot_polyseme N=3-4", "pivot_polyseme N>=5", "pivot_polyseme (tous N)", "casse_repliee",
                 "sens_source_disperse (tous K)", "refute_certifie (toutes R)", "aucun"]


def groupes_du_type(t):
    """Groupes (lignes de tableau) auxquels appartient un couple de type t [V § 3 : strates N du pivot]."""
    fam, p = t
    if fam == "pivot_polyseme":
        st = strate_pivot(p)
        return ["pivot_polyseme N" + ("=" if st[0].isdigit() else "") + st, "pivot_polyseme (tous N)"]
    if fam == "sens_source_disperse":
        return ["sens_source_disperse (tous K)"]
    if fam == "refute_certifie":
        return ["refute_certifie (toutes R)", "refute_certifie(%s)" % p]
    return [fam]


def rattacher_types(items, couples):
    """it["groupes"] : groupes de type du couple P1 (liste vide si le couple n'est pas dans les sorties)."""
    for it in items:
        it["groupes"] = groupes_du_type(couples[it["cle_couple"]]["o3s_type"]) if it.get("vues") is not None else []


def liste_groupes(couples):
    dyn = sorted({g for r in couples.values() for g in groupes_du_type(r["o3s_type"])} - set(GROUPES_FIXES))
    return GROUPES_FIXES[:-1] + dyn + GROUPES_FIXES[-1:]


# --- mesures ---------------------------------------------------------------------------------------------------------------
def a_retrait(vues, v):
    return any(not x["retenu"] for x in vues[v].values())


def _dom(moitie_):
    return lambda it: it["moitie"] == moitie_ and it["vues"] is not None and _jugeable(it)


def m_par_groupe(items, couples, vues, moitie_, v, groupe):
    """M1, M2, M3 de la variante v sur les couples d'un type d'erreur (groupe) [V § 4]. Groupe sans couple P1 jugé : rapporté vide (estimation None),
    jamais 0 %."""
    dom = lambda it: _dom(moitie_)(it) and groupe in it["groupes"]
    cles = {c for c, r in couples.items() if moitie(c[0]) == moitie_ and groupe in groupes_du_type(r["o3s_type"])}
    lemmes = {c[0] for c in cles}
    return {"m1": rapport(items, lambda it: it["label"] == "non", lambda it: dom(it) and it["vues"][v]["retenu"], _it_grappe),
            "m2": m2_lemmes(couples, vues, v, moitie_, lemmes),
            "m3": rapport(items, lambda it: not it["vues"][v]["retenu"], lambda it: dom(it) and it["label"] == "oui", _it_grappe),
            "n_couples": len(cles), "n_p1_jugeables": sum(1 for it in items if dom(it)), "n_p1_oui": sum(1 for it in items if dom(it) and it["label"] == "oui")}


def verdict_refute(w):
    """Critère fixé [V § 3] : utile si la borne basse de Wilson 95 % de la précision (part de faux) est >= 95 % ; sinon non qualifiée ;
    aucun couple refuté jugé : non évaluable (jamais « 0 % » ni « utile »)."""
    if w is None or w["n"] == 0:
        return "non évaluable (aucun couple refuté jugé)"
    return "utile (borne basse >= %d %%)" % round(100 * SEUIL_REFUTE) if w["bas"] >= SEUIL_REFUTE else "non qualifiée"


def classes_p1(items, v, moitie_):
    """Table classe(raison) × étiquette P1 d'une variante, plus la ligne agrégée « refute (toutes R) » [V § 3]. Précision d'une classe = part de
    `non` parmi les couples jugés (Wilson sur comptes bruts) ; la part pondérée par grappes est donnée à côté."""
    cnt = collections.defaultdict(collections.Counter)
    for it in items:
        if it["moitie"] == moitie_ and it["vues"] is not None and it["vues"][v]["classe"] is not None:
            vue = it["vues"][v]
            cl = vue["classe"] + ("(%s)" % vue["raison"] if vue["raison"] else "")
            cnt[cl][it["label"]] += 1
            if vue["classe"] == "refute":
                cnt["refute (toutes R)"][it["label"]] += 1
    out = {}
    for cl, c in sorted(cnt.items()):
        sel = (lambda it, cl=cl: it["vues"] is not None and it["vues"][v]["classe"] is not None and
               (it["vues"][v]["classe"] == "refute" if cl == "refute (toutes R)" else
                it["vues"][v]["classe"] + ("(%s)" % it["vues"][v]["raison"] if it["vues"][v]["raison"] else "") == cl))
        out[cl] = {"oui": c["oui"], "non": c["non"], "indecidable": c["indecidable"], "faux": wilson_comptes(c["non"], c["oui"] + c["non"]),
                   "faux_pondere": rapport(items, lambda it: it["label"] == "non", lambda it: _dom(moitie_)(it) and sel(it), _it_grappe)}
        if cl.startswith("refute"):
            out[cl]["verdict"] = verdict_refute(out[cl]["faux"])
    return out


def refute_p2b(appariees, moitie_, v):
    """Précision de refute(R) selon P2b : table classe d'appui × étiquette P2b (m1b_p2b, la clé de l'appui est le nom de la variante), restreinte
    aux classes refute ; la ligne « mixte » (appuis d'une unité de classes différentes) est rapportée telle quelle."""
    tab = m1b_p2b(appariees, moitie_, v)
    out = {c: dict(x, verdict=verdict_refute(x["non"])) for c, x in tab.items() if c.startswith("refute(")}
    n = sum(x["n"] for x in out.values())
    k = sum(x["non"]["k"] for x in out.values())
    if out:
        out["refute (toutes R)"] = {"n": n, "non": wilson_comptes(k, n), "verdict": verdict_refute(wilson_comptes(k, n))}
    return {"refute": out, "autres_classes": {c: x["n"] for c, x in tab.items() if not c.startswith("refute(")}}


def taux_faux_pivot(items, vues, v, moitie_):
    """Taux de faux de incertain(pivot_polyseme(N)) contre les autres couples de la variante v [V § 3] : par strate de N et pour tous N ;
    intervalles par grappes (pondérés, principal) et de Wilson sur comptes bruts (rappel). Utile comme diagnostic si le taux du groupe est supérieur
    à celui des autres et si les intervalles sont disjoints (borne basse du groupe > borne haute des autres) ; vérifié pour les deux séries."""
    def n_pivot(it):
        vue = it["vues"][v]
        return _n_de_raison_pivot(vue["raison"]) if vue["classe"] == "incertain" else None
    base = _dom(moitie_)
    out = {}
    faux = lambda it: it["label"] == "non"
    for g in ("2", "3-4", ">=5", "tous N"):
        dans = lambda it, g=g: base(it) and n_pivot(it) is not None and (g == "tous N" or strate_pivot(n_pivot(it)) == g)
        hors = lambda it: base(it) and n_pivot(it) is None
        a = rapport(items, faux, dans, _it_grappe)
        b = rapport(items, faux, hors, _it_grappe)
        na = sum(1 for it in items if dans(it))
        ka = sum(1 for it in items if dans(it) and faux(it))
        nb = sum(1 for it in items if hors(it))
        kb = sum(1 for it in items if hors(it) and faux(it))
        wa, wb = wilson_comptes(ka, na), wilson_comptes(kb, nb)
        if a["estimation"] is None:
            verd = "vide (aucun couple jugé dans la strate)"
        elif b["estimation"] is None:
            verd = "non évaluable (aucun autre couple jugé)"
        else:
            ok_p = a["estimation"] > b["estimation"] and a["bas"] > b["haut"]
            ok_b = wa["p"] > wb["p"] and wa["bas"] > wb["haut"]
            verd = ("utile comme diagnostic" if ok_p else "non établi (intervalles pondérés non disjoints ou taux non supérieur)") + \
                   ("" if ok_p == ok_b else " ; comptes bruts : " + ("disjoints" if ok_b else "non disjoints"))
        out[g] = {"groupe": a, "autres": b, "groupe_brut": wa, "autres_brut": wb, "verdict": verd}
    return out


def diff_rang_bootstrap(items, vA, vB, r, moitie_, graine, replicas=2000):
    """Différence appariée par lemme des précisions du rang <= r : R_A - R_B, chacune étant l'estimateur de rapport pondéré (w = N_h/n_h) des couples
    P1 jugeables de rang <= r dans l'ordre de la variante [V § 3, § 4]. Intervalle : bootstrap par lemme (les grappes sont les lemmes, tirés avec remise ;
    les poids de strate restent ceux du plan) à graine fixée, percentiles 2,5 et 97,5, 2000 réplicats ; les réplicats où un dénominateur est nul sont
    écartés et comptés. Justification : l'estimateur est un rapport de totaux pondérés de deux ensembles non emboîtés ; son loi n'est pas normale pour
    quelques centaines de lemmes ; le bootstrap par lemme respecte la corrélation intra-lemme et l'appariement. Un intervalle linéarisé par grappes
    (difference_rapports) est calculé à côté en recoupement."""
    dom = _dom(moitie_)
    par = collections.defaultdict(lambda: [0.0, 0.0, 0.0, 0.0])
    for it in items:
        if not dom(it):
            continue
        w = it["N_h"] / it["n_h"]
        ra, rb = it["vues"][vA]["rang"], it["vues"][vB]["rang"]
        oui = it["label"] == "oui"
        s = par[it["fkey"]]
        if ra is not None and ra <= r:
            s[1] += w
            s[0] += w * oui
        if rb is not None and rb <= r:
            s[3] += w
            s[2] += w * oui
    lemmes = sorted(par)
    na = sum(par[l][0] for l in lemmes); da = sum(par[l][1] for l in lemmes)
    nb = sum(par[l][2] for l in lemmes); db = sum(par[l][3] for l in lemmes)
    res = {"A": (na / da) if da else None, "B": (nb / db) if db else None, "n_lemmes": len(lemmes), "diff": None, "bas": None, "haut": None,
           "replicas_valides": 0, "replicas": replicas}
    if not da or not db:
        return res
    res["diff"] = na / da - nb / db
    rng = random.Random("%d|%s|%s|%d|%s" % (graine, vA, vB, r, moitie_))
    vals = []
    for _ in range(replicas):
        a = b = c = d = 0.0
        for l in rng.choices(lemmes, k=len(lemmes)):
            s = par[l]
            a += s[0]; b += s[1]; c += s[2]; d += s[3]
        if b > 0 and d > 0:
            vals.append(a / b - c / d)
    vals.sort()
    res["replicas_valides"] = len(vals)
    if len(vals) >= 50:
        res["bas"], res["haut"] = vals[int(0.025 * len(vals))], vals[min(len(vals) - 1, int(0.975 * len(vals)))]
    ra = lambda it, v: it["vues"][v]["rang"] is not None and it["vues"][v]["rang"] <= r
    lin = difference_rapports(items, lambda it: it["label"] == "oui", lambda it: dom(it) and ra(it, vA),
                              lambda it: it["label"] == "oui", lambda it: dom(it) and ra(it, vB), _it_grappe)
    res["lineaire"] = lin
    if res["bas"] is None:
        res["conclusion"] = "intervalle non calculable"
    elif res["bas"] > 0:
        res["conclusion"] = "gain utile (intervalle de la différence au-dessus de 0)"
    elif res["haut"] < 0:
        res["conclusion"] = "perte (intervalle de la différence en dessous de 0)"
    else:
        res["conclusion"] = "non établi (l'intervalle contient 0)"
    return res


def tete_perdue(items, v, ref, moitie_):
    """Rappel lexical, part des lemmes dont le bon sens n'est plus en tête [V § 4]. Lemmes : ceux qui ont au moins un couple P1 jugé `oui`
    (dénominateur « bons sens connus »). Le bon sens est « en tête » dans un ordre si le couple P1 jugé, retenu, de meilleur rang est `oui`. Parmi
    les lemmes dont le bon sens est en tête dans l'ordre de référence `ref` (sans retrait), on compte ceux où il ne l'est plus dans la variante v
    (retiré, ou dépassé par un couple jugé `non`). P1 n'étiquette qu'une partie des couples d'un lemme : lecture sur les couples étiquetés."""
    par = collections.defaultdict(list)
    dom = _dom(moitie_)
    for it in items:
        if dom(it):
            par[it["fkey"]].append(it)

    def tete(L, nom):
        ret = [it for it in L if it["vues"][nom]["retenu"] and it["vues"][nom]["rang"] is not None]
        return min(ret, key=lambda it: it["vues"][nom]["rang"]) if ret else None
    n_bons = n_ref = k = k_retire = 0
    for L in par.values():
        if not any(it["label"] == "oui" for it in L):
            continue
        n_bons += 1
        t0 = tete(L, ref)
        if t0 is None or t0["label"] != "oui":
            continue
        n_ref += 1
        t1 = tete(L, v)
        if t1 is None or t1["label"] != "oui":
            k += 1
            if all(not it["vues"][v]["retenu"] for it in L if it["label"] == "oui"):
                k_retire += 1
    return {"lemmes_bon_sens_connu": n_bons, "lemmes_bon_sens_en_tete_reference": n_ref, "perdus": wilson_comptes(k, n_ref), "dont_bon_sens_retire": k_retire}


def mesurer_o3s(moitie_, items, couples, vues, elements, appariees, appuis_o3s, variantes, ordre_egal_o1, graine):
    """Toutes les mesures O3-S d'une moitié [V § 3, § 4] ; appelée une fois pour `evaluation`, une fois pour `calibrage`."""
    noms = list(variantes)
    refs = [("ordre actuel (K0, offset croissant)", "K0@offset")] + ([] if ordre_egal_o1 else [("K0 (ordre du fichier)", "K0")]) + [("O1", "O1")]
    out = {"variantes": {}, "par_type": {}, "refute": {}, "pivot": {}, "classement": [], "rappel": {}, "elements": None, "f17": [], "groupes": liste_groupes(couples)}
    for v in ["K0"] + noms:
        m1 = m1_variante(items, v, moitie_)
        out["variantes"][v] = {"m1": m1, "m2": dict(m2_lemmes(couples, vues, v, moitie_), couples=comptes_couples(couples, vues, v, moitie_)),
                               "m3": m3_p1(items, v, moitie_), "retrait": a_retrait(vues, v), "mcnemar": mcnemar_variante(items, v, moitie_),
                               "delta": delta_precision(items, v, moitie_), "groupes_source": groupes_p1(items, moitie_, v)}
    for g in out["groupes"]:
        out["par_type"][g] = {v: m_par_groupe(items, couples, vues, moitie_, v, g) for v in ["K0"] + noms}
    for v in noms:
        if variantes[v]["id"] in O3S_AVEC_CLASSE:
            out["refute"][v] = {"p1": classes_p1(items, v, moitie_), "p2b": refute_p2b(appariees, moitie_, v) if (appariees is not None and v in appuis_o3s) else None}
            if any(x["classe"] == "incertain" and _n_de_raison_pivot(x["raison"]) is not None for x in vues[v].values()):
                out["pivot"][v] = taux_faux_pivot(items, vues, v, moitie_)
    for v in noms:
        if "ordre" in variantes[v]["cols"]:
            for nom_ref, ref in refs:
                for r in (1, 2):
                    out["classement"].append({"variante": v, "reference": nom_ref, "r": r, "bootstrap": diff_rang_bootstrap(items, v, ref, r, moitie_, graine),
                                              "precision_variante": precision_rang(items, v, moitie_, r), "precision_reference": precision_rang(items, ref, moitie_, r)})
    for v in noms:
        if out["variantes"][v]["retrait"] or "ordre" in variantes[v]["cols"]:
            out["rappel"][v] = {"vrais_perdus": out["variantes"][v]["m3"], "mcnemar": out["variantes"][v]["mcnemar"],
                                "tete": {nom_ref: tete_perdue(items, v, ref, moitie_) for nom_ref, ref in refs}}
    if elements is not None:
        out["elements"] = m3_m4_elements(elements, couples, vues, moitie_, ["K0"] + noms)
    for v in noms:
        if variantes[v]["id"] in O3S_F17 and not variantes[v]["ablation"]:
            s = nom_o3s(variantes[v]["id"], True)
            if s in variantes:
                dif = sum(1 for c, x in vues[v].items() if (x["classe"], x["raison"], x["retenu"]) != (vues[s][c]["classe"], vues[s][c]["raison"], vues[s][c]["retenu"])
                          and moitie(c[0]) == moitie_)
                out["f17"].append({"avec": v, "sans": s, "couples_differents": dif,
                                   "retenus": {v: out["variantes"][v]["m2"]["couples"]["retenus"], s: out["variantes"][s]["m2"]["couples"]["retenus"]},
                                   "m1": {v: out["variantes"][v]["m1"]["faux"], s: out["variantes"][s]["m1"]["faux"]},
                                   "m3": {v: out["variantes"][v]["m3"], s: out["variantes"][s]["m3"]}})
    return out


# --- rapport O3-S ----------------------------------------------------------------------------------------------------------
def icv(r, d=1):
    """Comme `ic`, mais un domaine vide est écrit « vide » (jamais 0 %) [V § 3, strates]."""
    if r is None or r.get("estimation") is None:
        return "vide"
    return ic(r, d)


def icwv(w, d=1):
    if w is None or w.get("p") is None:
        return "vide (0)"
    return icw(w, d)


def _diff(x, d=1):
    return "—" if x is None else ("%+.*f pt" % (d, 100 * x)).replace(".", ",")


def rendre_o3s(r, variantes, ctx):
    """Section O3-S d'une moitié (r = résultat de mesurer_o3s)."""
    L = []
    a = L.append
    noms = [v for v in r["variantes"] if v != "K0"]
    cols_retrait = ["K0"] + [v for v in noms if r["variantes"][v]["retrait"]]
    a("### O3-S : variantes structurelles [V § 3, § 4]")
    a("")
    a("Variantes présentes : %s. Les variantes sans retrait ne changent pas l'ensemble retenu (qualifier, pas retirer [V § 1, S1]) : leurs M1, M2, M3 sont ceux de K0 et "
      "ne sont donnés qu'une fois. « Vide » : aucun couple P1 jugé dans le domaine (ce n'est pas 0 %%)." % ", ".join(noms))
    a("")
    a("**M1, M2, M3 par variante** (couverture = part pondérée de K0 retenue ; M2 = lemmes sans aucun sens retenu ; M3 = couples P1 = oui perdus, pondéré) :")
    a("")
    lignes = []
    for v in cols_retrait:
        x = r["variantes"][v]
        mc, d = x["mcnemar"], x["delta"]
        lignes.append([v, "%d / %d" % (x["m2"]["couples"]["retenus"], x["m2"]["couples"]["total"]), icv(x["m1"]["couverture"]), icv(x["m1"]["faux"]), icwv(x["m2"]), icv(x["m3"]),
                       "%d / %d" % (mc["c_faux_ecartes"], mc["b_vrais_perdus"]), "—" if d["estimation"] is None else "%s [%s ; %s]" % (_diff(d["estimation"]), _diff(d["bas"]), _diff(d["haut"]))])
    a(tableau(["vue", "couples retenus", "couverture", "M1 : faux parmi retenus", "M2 : lemmes sans sens", "M3 : vrais perdus", "c faux écartés / b vrais perdus", "Δ faux − K0"], lignes))
    a("")
    a("**M1, M2, M3 par type d'erreur présumé** (S3 : le type stratifie la mesure, il ne vaut pas jugement ; strates N du pivot : 2, 3-4, ≥ 5). Colonnes : K0 et les vues avec retrait ; "
      "première colonne : couples de K0 dans le groupe, couples P1 jugés (dont oui).")
    a("")
    for cle, titre in (("m1", "M1 : faux parmi les retenus du groupe"), ("m2", "M2 : lemmes du groupe sans aucun sens retenu"), ("m3", "M3 : vrais (P1 = oui) du groupe perdus")):
        a("*%s*" % titre)
        a("")
        lignes = []
        for g in r["groupes"]:
            t = r["par_type"][g]["K0"]
            ligne = [g, "%d ; %d (%d oui)" % (t["n_couples"], t["n_p1_jugeables"], t["n_p1_oui"])]
            ligne += [icwv(r["par_type"][g][v][cle]) if cle == "m2" else icv(r["par_type"][g][v][cle]) for v in cols_retrait]
            lignes.append(ligne)
        a(tableau(["type", "couples K0 ; P1 jugés"] + cols_retrait, lignes))
        a("")
    a("**M1b : classe × étiquette P1, et précision de `refute(R)`** (précision = part de `non` parmi les couples jugés, Wilson sur comptes bruts ; critère fixé : borne basse ≥ %d %% [V § 3] ; "
      "`non` = P1 = non, dont sens_voisin ; indécidables hors dénominateur) :" % round(100 * SEUIL_REFUTE))
    a("")
    for v, t in r["refute"].items():
        a("*%s*" % v)
        a("")
        lignes = [[c, x["oui"], x["non"], x["indecidable"], icwv(x["faux"]), icv(x["faux_pondere"]), x.get("verdict", "")] for c, x in t["p1"].items()]
        a(tableau(["classe(raison)", "oui", "non", "indécidable", "précision (non), Wilson brut", "part de non pondérée, grappes", "critère refute"], lignes) if lignes else "aucun couple classé.")
        a("")
        if t["p2b"] is not None:
            lignes = [[c, x["n"], icwv(x["non"]), x["verdict"]] for c, x in t["p2b"]["refute"].items()]
            a("Selon P2b (unités posées, appuis `refute`) ; autres classes d'appui (n) : %s :" % t["p2b"]["autres_classes"])
            a("")
            a(tableau(["classe d'appui", "n", "précision (non), Wilson", "critère refute"], lignes) if lignes else "aucun appui `refute` apparié.")
            a("")
    if r["pivot"]:
        a("**`incertain(pivot_polyseme(N))` contre les autres couples** : taux de faux (P1 = non parmi les jugés), par strate de N ; intervalle pondéré par grappes (principal) et Wilson brut. "
          "Utile comme diagnostic si le taux est supérieur et les intervalles disjoints [V § 3].")
        a("")
        for v, t in r["pivot"].items():
            a("*%s*" % v)
            a("")
            a(tableau(["strate de N", "faux du groupe (pondéré)", "faux des autres (pondéré)", "groupe (brut)", "autres (brut)", "diagnostic"],
                      [[g, icv(x["groupe"]), icv(x["autres"]), icwv(x["groupe_brut"]), icwv(x["autres_brut"]), x["verdict"]] for g, x in t.items()]))
            a("")
    if r["classement"]:
        a("**Classement : précision du premier sens et des deux premiers par lemme** (part de `oui` parmi les couples P1 jugés de rang ≤ r, pondérée ; différence appariée par lemme "
          "= variante − référence ; intervalle : bootstrap par lemme à graine fixe, 2000 réplicats ; recoupement : intervalle linéarisé par grappes, normal). Gain utile si l'intervalle exclut 0 [V § 3]. "
          "**L'ordre « actuel » de K n'est pas défini** par les spécifications : deux lectures (offset croissant ; ordre du fichier si distinct de O1).")
        a("")
        lignes = []
        for x in r["classement"]:
            b = x["bootstrap"]
            lin = b.get("lineaire")
            lignes.append([x["variante"], x["reference"], "rang ≤ %d" % x["r"], pc(b["A"]) if b["A"] is not None else "vide", pc(b["B"]) if b["B"] is not None else "vide",
                           "—" if b["diff"] is None else "%s [%s ; %s]" % (_diff(b["diff"]), _diff(b["bas"]), _diff(b["haut"])),
                           "—" if not lin or lin["estimation"] is None else "[%s ; %s]" % (_diff(lin["bas"]), _diff(lin["haut"])),
                           "%d (%d valides)" % (b["n_lemmes"], b["replicas_valides"]), b.get("conclusion", "vide : un des ordres n'a aucun couple jugé de ce rang")])
        a(tableau(["ordre", "référence", "rang", "précision de l'ordre", "précision de la référence", "différence, bootstrap", "linéarisé", "lemmes (réplicats)", "conclusion"], lignes))
        a("")
    if r["rappel"]:
        a("**Rappel lexical** [V § 4] : couples P1 = oui perdus par chaque vue avec retrait (M3, ci-dessus : pondéré ; brut ici), et part des lemmes dont le bon sens n'est plus en tête "
          "(définition : voir `tete_perdue` ; lemmes dont le couple jugé `oui` de meilleur rang retenu était en tête dans l'ordre de référence).")
        a("")
        refs = list(next(iter(r["rappel"].values()))["tete"])
        lignes = []
        for v, x in r["rappel"].items():
            mc = x["mcnemar"]
            lignes.append([v, icv(x["vrais_perdus"]), mc["b_vrais_perdus"]] + ["%s (dont %d retirés)" % (icwv(x["tete"][ref]["perdus"]), x["tete"][ref]["dont_bon_sens_retire"]) for ref in refs])
        a(tableau(["vue", "M3 vrais perdus (pondéré)", "vrais perdus (brut)"] + ["lemmes sans bon sens en tête, réf. %s" % ref for ref in refs], lignes))
        a("")
    if r["elements"] is not None:
        e = r["elements"]
        a("**M3 sur les 152 éléments (E1)** : éléments nominaux de la moitié ; non nominaux comptés à part : %d." % e["non_nominaux"])
        a("")
        lignes = []
        for v in ["K0"] + noms:
            c = e["variantes"][v]
            g = lambda k: c.get(k, 0)
            lignes.append([v, "%d / %d" % (g("E1=oui|elements|ecartes"), g("E1=oui|elements|total")), "%d / %d" % (g("E1!=oui|elements|ecartes"), g("E1!=oui|elements|total")),
                           "%d / %d" % (g("E1=oui|elements|en_tete"), g("E1=oui|elements|total"))])
        a(tableau(["vue", "E1 = oui perdus", "E1 ≠ oui écartés", "E1 = oui en tête (rang 1 dans l'ordre de la variante)"], lignes))
        a("")
    a("**Ablation F-17** (liens de sens et gloses de DBnary : signal expérimental, toujours rapporté avec et sans [V § 1, S4]) : les colonnes `…/sans-F17` sont les ablations ; chaque "
      "variante qui l'utilise (%s) est lue à côté de la sienne dans tous les tableaux ci-dessus." % ", ".join(nom_o3s(i) for i in O3S_F17))
    a("")
    if r["f17"]:
        a(tableau(["avec F-17", "sans F-17", "couples dont (classe, raison, retenu) diffère", "retenus avec / sans", "M1 avec", "M1 sans", "M3 avec", "M3 sans"],
                  [[x["avec"], x["sans"], x["couples_differents"], "%d / %d" % (x["retenus"][x["avec"]], x["retenus"][x["sans"]]), icv(x["m1"][x["avec"]]), icv(x["m1"][x["sans"]]),
                    icv(x["m3"][x["avec"]]), icv(x["m3"][x["sans"]])] for x in r["f17"]]))
    else:
        a("Aucune paire avec / sans F-17 dans les sorties.")
    a("")
    return L


# ---------------------------------------------------------------------------------------------------------------------------
# Rapport
# ---------------------------------------------------------------------------------------------------------------------------
def pc(x, d=1):
    return "—" if x is None else ("%.*f %%" % (d, 100 * x)).replace(".", ",")


def ic(r, d=1):
    """« 56,6 % [53,5 ; 59,7] »"""
    if r is None or r.get("estimation") is None:
        return "—"
    return "%s [%s ; %s]%s" % (pc(r["estimation"], d), pc(r["bas"], d).replace(" %", ""), pc(r["haut"], d).replace(" %", ""),
                               "†" if r.get("n_eff_repli") else "")


def icw(w, d=1):
    if w is None or w.get("p") is None:
        return "—"
    return "%s [%s ; %s] (%d/%d)" % (pc(w["p"], d), pc(w["bas"], d).replace(" %", ""), pc(w["haut"], d).replace(" %", ""), w["k"], w["n"])


def tableau(entete, lignes):
    s = ["| " + " | ".join(entete) + " |", "|" + "|".join("---" for _ in entete) + "|"]
    for l in lignes:
        s.append("| " + " | ".join(str(c) for c in l) + " |")
    return "\n".join(s)


def mesurer_moitie(moitie_, items, couples, vues, elements, appariees, appuis, source_p1, graine):
    res = {"p1": {}, "m2": {}, "courbe": None, "o1_ordre": {}, "mcnemar": {}, "elements": None, "m1b": {}, "independance": None}
    res["courbe"] = courbe_points(items, couples, vues, moitie_)
    for v in VARIANTES:
        res["p1"][v] = {"m1": m1_variante(items, v, moitie_), "groupes": groupes_p1(items, moitie_, v), "m3": m3_p1(items, v, moitie_),
                        "delta": delta_precision(items, v, moitie_), "table_couples": None}
        res["mcnemar"][v] = mcnemar_variante(items, v, moitie_)
        res["m2"][v] = m2_lemmes(couples, vues, v, moitie_)
        res["m2"][v]["couples"] = comptes_couples(couples, vues, v, moitie_)
    for fam in ("O3-A", "O3-A+"):
        res["m1b"]["couples_" + fam] = {pol: classe_etiquette_couples(items, moitie_, "%s-%s" % (fam, pol)) for pol in ("R1",)}
    ordres = {"K0 (ordre du fichier)": "K0", "K0 (offset croissant)": "K0@offset", "O1": "O1", "O3-A (classe puis rang O1)": "O3-A-R1",
              "O3-A+ (classe puis rang O1)": "O3-A+-R1"}
    for nom, vn in ordres.items():
        res["o1_ordre"][nom] = {r: precision_rang(items, vn, moitie_, r) for r in (1, 2)}
    res["o1_ordre"]["K0 (ordre aléatoire, espérance)"] = {r: precision_rang_aleatoire(items, moitie_, r) for r in (1, 2)}
    if elements is not None:
        res["elements"] = m3_m4_elements(elements, couples, vues, moitie_)
    if appariees is not None:
        res["m1b"]["appuis_O3-A"] = m1b_p2b(appariees, moitie_, "A")
        res["m1b"]["appuis_O3-A+"] = m1b_p2b(appariees, moitie_, "Aplus")
    return res


def rendre(res, ctx):
    L = []
    a = L.append
    a("# Évaluation des variantes de classement des alignements nominaux (chantier B : K0, O1, O2, O3-A, O3-A+)")
    a("")
    a("Évaluateur : `outils/mesure/evaluer_alignements.py` (Python, indépendant du classement Prolog ; SHA-256 de l'évaluateur : `%s`). "
      "Spécification : `SPEC_PROTOTYPES.md` (SHA-256 `%s`, vérifié) et `ETUDE_O3_copie.md`, § 4.2 à 4.5. Lecture : « faux » = P1 = non ; "
      "intervalles de la forme `[bas ; haut]` : Wilson sur taille efficace, variance linéarisée **par grappes sur le lemme** ; `†` : repli sur "
      "l'effectif non pondéré du domaine (variance nulle). Les moitiés sont séparées par le lemme [SPEC § 3 point 2]." % (ctx["sha_evaluateur"], SPEC_SHA256))
    a("")
    a("## 0. Entrées, références prises, unités à part")
    a("")
    for k, v in ctx["entrees"].items():
        a("- %s : %s" % (k, v))
    a("")
    a("**Unités à part (jamais en silence).**")
    a("")
    for k, v in ctx["a_part"].items():
        a("- %s : %s" % (k, v))
    a("")
    for moitie_ in ("evaluation", "calibrage"):
        r = res[moitie_]
        a("## %s — moitié `%s`" % ("1" if moitie_ == "evaluation" else "2", moitie_))
        a("")
        a("### M1 + M2 + M3 ensemble : courbe précision/couverture [O3 § 4.2, lecture obligatoire]")
        a("")
        lignes = []
        for p in sorted(r["courbe"], key=lambda p: -(p["exact"]["retenus"] / p["exact"]["total"] if p["exact"]["total"] else 0)):
            ex = p["exact"]
            cov = ex["retenus"] / ex["total"] if ex["total"] else None
            lignes.append([p["variante"], "%d / %d (%s)" % (ex["retenus"], ex["total"], pc(cov)), ic(p["couverture"]), ic(p["faux"]),
                           icw(p["m2"]) if p["m2"] else "(≥ 1 sens par lemme)", ic(p["m3"])])
        a(tableau(["variante", "couples retenus (K0 nominal, exact)", "couverture P1 pondérée", "M1 : faux parmi retenus", "M2 : lemmes sans sens retenu",
                   "M3 : vrais perdus (pondéré)"], lignes))
        a("")
        a("### M1 par strate et par source, par variante (faux, pondéré, grappes)")
        a("")
        strates = sorted({s for v in VARIANTES for s in r["p1"][v]["groupes"]["strate"]})
        a(tableau(["variante", "D", "DW", "W"], [[v] + [ic(r["p1"][v]["groupes"]["source"][s]) for s in ("D", "DW", "W")] for v in VARIANTES]))
        a("")
        a(tableau(["variante"] + strates, [[v] + [ic(r["p1"][v]["groupes"]["strate"][s]) for s in strates] for v in VARIANTES]))
        a("")
        a("### Comparaisons appariées K0 contre chaque variante [O3 § 4.5]")
        a("")
        lignes = []
        for v in VARIANTES:
            m = r["mcnemar"][v]
            d = r["p1"][v]["delta"]
            dd = "—" if d["estimation"] is None else "%+.1f pt [%+.1f ; %+.1f]" % (100 * d["estimation"], 100 * d["bas"], 100 * d["haut"])
            lignes.append([v, m["c_faux_ecartes"], m["b_vrais_perdus"], ("%.4f" % m["p"]) if m["p"] >= 0.0001 else "%.1e" % m["p"], "%.0f / %.0f" % (m["c_pondere"], m["b_pondere"]), dd])
        a(tableau(["variante", "c : faux écartés", "b : vrais perdus", "McNemar exact (p)", "c / b pondérés", "Δ part de faux (variante − K0), grappes"], lignes))
        a("")
        a("McNemar : unités = couples P1 jugeables de la moitié, non pondérés, sans correction de grappe (un lemme porte plusieurs couples : p optimiste) ; "
          "K0 « juste » si P1 = oui, variante « juste » si (retenu et oui) ou (non retenu et non). b = K0 juste et variante fausse ; c = inverse.")
        a("")
        a("### O1 : précision du premier sens et des deux premiers sens par lemme (part de oui, P1, pondérée)")
        a("")
        a(tableau(["ordre", "premier sens", "deux premiers sens"],
                  [[n, ic(o[1]) if "estimation" in o[1] and "bas" in o[1] else pc(o[1]["estimation"]),
                    ic(o[2]) if "bas" in o[2] else pc(o[2]["estimation"])] for n, o in r["o1_ordre"].items()
                   if not (ctx["ordre_fichier_egal_o1"] and n.startswith("K0 (ordre du fichier)"))]))
        if ctx["ordre_fichier_egal_o1"]:
            a("")
            a("L'ordre d'apparition des couples dans couples.tsv est identique à l'ordre O1 pour tous les lemmes : il n'est donc pas un ordre K0 indépendant et sa ligne est omise.")
        a("")
        a("Lecture : P1 étiquette les couples tirés, non les sens d'un lemme ; la précision du rang ≤ r est la part de oui parmi les couples P1 jugeables dont le rang "
          "dans leur lemme est ≤ r (estimateur pondéré). **L'ordre K0 n'est pas défini par la spécification** : trois lectures sont données (ordre du fichier couples.tsv, "
          "offset croissant, ordre aléatoire en espérance) ; à trancher.")
        a("")
        a("### M2 : lemmes sans sens retenu (types ; tous les lemmes nominaux de couples.tsv de la moitié)")
        a("")
        a(tableau(["variante", "lemmes sans sens", "couples retenus"], [[v, icw(r["m2"][v]), "%d / %d" % (r["m2"][v]["couples"]["retenus"], r["m2"][v]["couples"]["total"])] for v in VARIANTES]))
        a("")
        if r["elements"] is not None:
            e = r["elements"]
            a("### M3 et M4 : les 152 éléments (E1) et les appuis X7.1")
            a("")
            a("Éléments de la moitié : %d ; non nominaux (hors portée, comptés à part) : %d ; nominaux absents de couples.tsv : %d %s." % (
                e["n_elements"], e["non_nominaux"], len(e["absents"]), e["absents"][:5] or ""))
            a("")
            lignes = []
            for v in VARIANTES:
                c = e["variantes"][v]
                g = lambda k: c.get(k, 0)
                lignes.append([v, "%d / %d" % (g("E1!=oui|elements|ecartes"), g("E1!=oui|elements|total")),
                               "%d / %d" % (g("E1!=oui|elements|ecartes_ou_retrogrades"), g("E1!=oui|elements|total")),
                               "%d / %d" % (g("E1=oui|elements|ecartes"), g("E1=oui|elements|total")),
                               "%d / %d" % (g("E1=oui|elements|en_tete"), g("E1=oui|elements|total")),
                               "%d / %d" % (g("E1!=oui|appuis|ecartes"), g("E1!=oui|appuis|total")),
                               "%d / %d" % (g("E1!=oui|appuis|ecartes_ou_retrogrades"), g("E1!=oui|appuis|total")),
                               "%d / %d" % (g("E1=oui|appuis|ecartes"), g("E1=oui|appuis|total")),
                               "%d / %d" % (g("appuis_ok|appuis|en_tete"), g("appuis_ok|appuis|total"))])
            a(tableau(["variante", "E1≠oui écartés (éléments)", "E1≠oui écartés ou rétrogradés", "**M3** E1=oui perdus", "E1=oui en tête", "appuis E1≠oui écartés",
                       "appuis E1≠oui écartés ou rétrogradés", "appuis E1=oui perdus", "appuis `ok` en tête"], lignes))
            a("")
            k0 = e["variantes"]["K0"]
            a("Appuis X7.1 de la moitié : %d au total ; chacun est apparié à son propre couple (lemme, sn) ; **hors dénominateur** et comptés à part : %d sans jugement E1 "
              "(couple (lemme, sn) absent des 152 éléments), %d hors périmètre nominal, %d hors K0 (absents de couples.tsv) ; les appuis `ok` sont mesurés sur leur propre "
              "couple (%d)." % (k0.get("appuis_tous|appuis|total", 0), k0.get("appuis_sans_jugement|appuis|total", 0), k0.get("appuis_hors_perimetre_nominal|appuis|total", 0),
                                k0.get("appuis_hors_k0|appuis|total", 0), k0.get("appuis_ok|appuis|total", 0)))
            a("")
            a("M2 sur le vocabulaire des éléments (lemmes nominaux sans aucun sens retenu ; occurrences = éléments, appuis) :")
            a("")
            a(tableau(["variante", "types", "éléments", "appuis"], [[v, icw(e["m2_elements"][v]["types"]), icw(e["m2_elements"][v]["elements"]), icw(e["m2_elements"][v]["appuis"])] for v in VARIANTES]))
            a("")
            a("« En tête » : couple_corrobore (O3) ou rang 1 dans le lemme (O1) ; K0, O2 : retenu. « Rétrogradé » : retenu mais pas en tête, **défini autrement selon la famille** "
              "(O3 : classe autre que couple_corrobore ; O1 : rang > 1 ; K0, O2 : jamais) : les colonnes « écartés ou rétrogradés » ne se comparent pas entre familles de variantes, "
              "seules les colonnes « écartés » et « perdus » le font. Éléments non nominaux exclus des comptes.")
            a("")
        a("### M1b : classes × étiquettes")
        a("")
        for fam in ("O3-A", "O3-A+"):
            t = r["m1b"]["couples_" + fam]["R1"]
            a("Classe de couple %s × P1 (nominal, jugé) :" % fam)
            a("")
            a(tableau(["classe de couple", "oui", "non", "indécidable", "part de oui pondérée"], [[c, t[c]["oui"], t[c]["non"], t[c]["indecidable"], ic(t[c]["part_oui_ponderee"])] for c in CLASSES_COUPLE]))
            a("")
        for fam in ("O3-A", "O3-A+"):
            t = r["m1b"].get("appuis_" + fam)
            if t is None:
                continue
            a("Classe d'appui %s × P2b (unités posées de la moitié ; Wilson non pondéré ; `non` = P2b non, dont sens_voisin ; précision de `refute` = part de non) :" % fam)
            a("")
            a(tableau(["classe(raison)", "n", "P2b oui", "P2b non (précision de refute)", "non hors sens_voisin", "motifs des non"],
                      [[c, v["n"], icw(v["oui"]), icw(v["non"]), icw(v["non_hors_sens_voisin"]), v["motifs"]] for c, v in t.items()]))
            a("")
        if r.get("o3s") is not None:
            for l in rendre_o3s(r["o3s"], ctx["o3s_variantes"], ctx):
                a(l)
        ind = r["independance"] if "independance" in r else None
        if ind is not None:
            a("### Indépendance des familles T (S2) et W (S7), unités P2b de la moitié `calibrage` [SPEC § 2]")
            a("")
            a("Unités P2b posées de la moitié rattachées aux appuis : %d. Rapport = (part des erreurs de A reprises par B) / (part des corrects de A repris par B) ; "
              "au-dessus de 0,5 : familles non indépendantes [SPEC § 2]." % ind["unites"])
            a("")
            lignes = []
            for x in ind["series"]:
                lignes.append([x["serie"], x["lecture"], "%d / %d" % (x["erreurs_A_reprises_B"], x["erreurs_A"]), "%d / %d" % (x["corrects_A_repris_B"], x["corrects_A"]),
                               "—" if x["rapport"] is None else "%.2f" % x["rapport"], "—" if not x["rapport_ic95"] else "[%.2f ; %.2f]" % x["rapport_ic95"],
                               "oui (> 0,5)" if x["non_independantes"] else ("non" if x["rapport"] is not None else "non calculable")])
            a(tableau(["série", "A → B", "erreurs de A reprises par B", "corrects de A repris par B", "rapport", "IC 95 % (bootstrap par lemme)", "familles non indépendantes ?"], lignes))
            a("")
    a("## 3. Divergences, contrôles de cohérence, limites")
    a("")
    for k, v in ctx["controles"].items():
        a("- %s : %s" % (k, v))
    a("")
    for l in ctx["limites"]:
        a("- " + l)
    a("")
    return "\n".join(L)


# ---------------------------------------------------------------------------------------------------------------------------
# Programme principal
# ---------------------------------------------------------------------------------------------------------------------------
def _empreintes_code(manifeste):
    """[M-1] SHA-256 du code du classement (fichiers listés par le manifeste, hachés tels qu'ils sont sur disque, sans être lus par l'évaluateur) et de
    l'évaluateur, avec l'heure UTC du calcul ; écart avec les empreintes que le manifeste déclare signalé."""
    import datetime
    racine = pathlib.Path(__file__).resolve().parents[2]
    morceaux = ["calcul : %s UTC" % datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S"), "évaluateur `%s`" % sha256_fichier(__file__)]
    for f in (manifeste.get("code", []) if isinstance(manifeste, dict) else []):
        chemin = racine / f["chemin"]
        h = sha256_fichier(chemin) if chemin.exists() else None
        morceaux.append("`%s` `%s`%s" % (f["chemin"], h, "" if h == f.get("sha256") else " (**différent de l'empreinte du manifeste** %s)" % f.get("sha256")))
    return " ; ".join(morceaux)


def verifier_spec():
    p = CHANTIER / "SPEC_PROTOTYPES.md"
    return p.exists() and sha256_fichier(p) == SPEC_SHA256


def cmd_baseline(args):
    items = charger_p1()
    lignes, ok = reproduire_bilan(items)
    dossier = pathlib.Path(args.sortie)
    dossier.mkdir(parents=True, exist_ok=True)
    (dossier / "reproduction_bilan_K0.json").write_text(json.dumps({"ok": ok, "lignes": lignes}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(tableau(["ensemble", "calculé", "publié", "identique"], [[l["ensemble"], "%.1f [%.1f ; %.1f]" % (l["calcule"], l["bas"], l["haut"]),
                                                                "%.1f [%.1f ; %.1f]" % (l["publie"], l["publie_bas"], l["publie_haut"]), l["identique"]] for l in lignes]))
    print("BILAN RETROUVÉ" if ok else "BILAN NON RETROUVÉ : arrêt, escalade")
    return 0 if ok else 1


def cmd_evaluer(args):
    sorties = pathlib.Path(args.sorties)
    dest = pathlib.Path(args.sortie)
    dest.mkdir(parents=True, exist_ok=True)
    if not verifier_spec():
        raise SystemExit("SPEC_PROTOTYPES.md absent ou SHA-256 différent : arrêt")
    for f in ("appuis.tsv", "couples.tsv", "MANIFESTE.json"):
        if not (sorties / f).exists():
            raise SystemExit("sortie absente : %s" % (sorties / f))
    items_p1 = charger_p1()
    lignes_bilan, ok = reproduire_bilan(items_p1)
    if not ok:
        raise SystemExit("chiffres du bilan non retrouvés : arrêt avant toute autre mesure (escalade)")
    appuis = lire_appuis(sorties / "appuis.tsv")
    couples, info_cols = lire_couples(sorties / "couples.tsv")
    manifeste = _json(sorties / "MANIFESTE.json")
    vues = construire_vues(couples)
    o3s_var = info_cols["o3s_variantes"]
    if o3s_var:
        vues.update(construire_vues_o3s(couples, o3s_var))  # [V § 2] variantes structurelles : seulement si les sorties les contiennent
    absents, hors = preparer_p1(items_p1, couples, vues)
    if o3s_var:
        rattacher_types(items_p1, couples)
    elements, incoherents = charger_elements()
    unites = charger_p2b()
    idx = indexer_appuis(appuis)
    appariees, absentes_u, repliees = apparier_unites(unites, idx)
    cle_ids = _json(FICHIERS_REFERENCE["cle_ids"])
    src_p1 = {i: c["source"] for i, c in cle_ids["P1"].items()}
    res = {}
    for m in ("evaluation", "calibrage"):
        res[m] = mesurer_moitie(m, items_p1, couples, vues, elements, appariees, appuis, src_p1, args.graine)
        res[m]["independance"] = independance_T_W(appariees, appuis, src_p1, m, args.graine) if m == "calibrage" else None
        res[m]["o3s"] = None
        if o3s_var:
            appuis_o3s = {n for n in o3s_var if appuis and all(n in x for x in appuis)}
            res[m]["o3s"] = mesurer_o3s(m, items_p1, couples, vues, elements, appariees, appuis_o3s, o3s_var, _ordre_fichier_egal_o1(couples), args.graine)
    ecarts_ret, ex_ret = divergences_retenu(couples)
    coh = coherence_corrobore(appuis)
    par_lemme = collections.defaultdict(list)
    for (lem, syn), rec in couples.items():
        par_lemme[lem].append(rec["rang"])
    rang_mauvais = [l for l, v in par_lemme.items() if sorted(v) != list(range(1, len(v) + 1))]
    src_div = [(it["id"], it["source"], couples[it["cle_couple"]]["source"]) for it in items_p1 if it["vues"] is not None and couples[it["cle_couple"]]["source"] is not None
               and couples[it["cle_couple"]]["source"] != it["source"]]
    cle_couples_diff = sum(1 for r in couples.values() if r["cle_fichier"] is not None and r["cle_fichier"] != cle_recherche(r["lemme"]))
    comptes_mesures = {v: sum(1 for x in vues[v].values() if x["retenu"]) for v in VARIANTES}
    comptes_mani = {c["nom"]: c["couples_retenus"] for c in manifeste.get("comptes_par_variante", [])} if isinstance(manifeste, dict) else {}
    ecart_mani = {v: (comptes_mesures[v], comptes_mani[v]) for v in comptes_mani if v in comptes_mesures and comptes_mesures[v] != comptes_mani[v]}
    cles_diff = sum(1 for a in appuis if a["cle_fichier"] != a["cle"])
    ordre_egal = _ordre_fichier_egal_o1(couples)
    spec_v = DONNEES / "etudes" / "o3s_2012" / "SPEC_VARIANTES_STRUCTURELLES.md"
    ctx = {
        "o3s_variantes": o3s_var,
        "ordre_fichier_egal_o1": ordre_egal,
        "sha_evaluateur": sha256_fichier(__file__),
        "entrees": collections.OrderedDict([
            ("sorties du classement", "`%s` ; SHA-256 appuis.tsv `%s`, couples.tsv `%s`, MANIFESTE.json `%s`" % (
                sorties, sha256_fichier(sorties / "appuis.tsv"), sha256_fichier(sorties / "couples.tsv"), sha256_fichier(sorties / "MANIFESTE.json"))),
            ("MANIFESTE.json (clés)", ", ".join(sorted(manifeste)) if isinstance(manifeste, dict) else "non objet"),
            ("références prises", "P1 : `campagne/p1_gel/p1_final.json` (915 couples : accord de A et B, sinon adjudication à l'aveugle) ; P2b : `campagne_p2b/p2b_gel/p2b_final.json` (613 unités posées) ; "
             "strates et poids : `cle/cle_ids.json` ; 152 éléments : `resultats/elements_fr_x71_avec_traits_K.json` (champ e1 = accord ou décision adjugée) recoupé avec les annotations A, B et `decisions_x71.json` ; appuis : `diagnostic_x71_dev/cle/cle_x71.json`"),
            ("empreintes au moment du calcul", _empreintes_code(manifeste)),
            ("bilan K0 retrouvé", "oui : " + " ; ".join("%s %.1f %%" % (l["ensemble"], l["calcule"]) for l in lignes_bilan)),
        ]),
        "a_part": collections.OrderedDict([
            ("couples P1 hors périmètre nominal (verbes, adjectifs WOLF)", "%d (strates W|v, W|a)" % len(hors)),
            ("couples P1 nominaux absents de couples.tsv (hors K0 des sorties)", "%d %s" % (len(absents), [it["id"] for it in absents][:10])),
            ("couples P1 indécidables", "%d (hors dénominateur des parts de faux)" % sum(1 for it in items_p1 if it["label"] == "indecidable")),
            ("unités P2b absentes de appuis.tsv", "%d %s" % (len(absentes_u), absentes_u[:10])),
            ("unités P2b rattachées à casse repliée seulement", "%d" % repliees),
            ("unités P2b non posées (P2a != oui)", "%d" % sum(1 for u in unites if u["label"] is None)),
            ("éléments dont E1 diffère entre le fichier de traits et la règle de 11_analyse", "%d %s" % (len(incoherents), incoherents[:5])),
        ]),
        "controles": collections.OrderedDict([
            ("colonnes reconnues", json.dumps(info_cols, ensure_ascii=False)),
            ("divergences colonne « retenu » du fichier contre rétention déduite de la classe [O3 § 3.7]", "%s %s" % (ecarts_ret or "aucune", ex_ret if ecarts_ret else "")),
            ("appuis O3-A `corrobore` (source D) sans n2 >= 2 : au recomptage ; selon la colonne n2 du classement", "%d ; %d sur %d" % (coh["sans_n2_2"], coh["sans_n2_2_moteur"], coh["appuis_corrobore_D"])),
            ("lignes de appuis.tsv dont la clé du fichier diffère de cle_recherche(lemme)", "%d" % cles_diff),
            ("lignes de couples.tsv dont la clé du fichier diffère de cle_recherche(lemme)", "%d" % cle_couples_diff),
            ("lemmes dont rang_o1 n'est pas une permutation de 1..m", "%d %s" % (len(rang_mauvais), rang_mauvais[:5])),
            ("couples P1 dont la source (D, W, DW) de couples.tsv diffère de celle des bancs", "%d %s" % (len(src_div), src_div[:5])),
            ("couples retenus par variante : recompte de l'évaluateur contre MANIFESTE.json", "%s" % (ecart_mani or "identiques (%s)" % ", ".join("%s %d" % (v, n) for v, n in comptes_mesures.items()))),
            ("O1 : colonne « retenu »", "absente de couples.tsv si non listée ci-dessus (colonnes reconnues) ; O1 retient tout [SPEC § 2, ordre seul]"),
            ("recoupement n2 du classement (casse exacte) et recomptage (casse pliée)", json.dumps(coh, ensure_ascii=False)),
        ]),
        "limites": [
            "M5 (codage libre c5) : seconde étape, non faite [SPEC § 4]. M2 par catégorie et par lot de familles A/B, couverture du sens utile, occurrences : non disponibles (pas de vocabulaire de mesure avec fréquences dans ce périmètre).",
            "P1 est un échantillon de 915 couples, 729 nominaux ; les demi-échantillons ont une soixantaine à une centaine de couples par strate au plus : intervalles larges. Un écart inférieur à la largeur des intervalles ne conclut pas.",
            "Les références sont des jugements d'agents du même modèle (bilan D-6) : la précision mesurée n'est pas la justesse. `sens_voisin` est rangé en « non » (P1, P2b).",
            "Aucune référence n'est modifiée d'après ces sorties ; les mesures défavorables sont conservées.",
        ],
    }
    if o3s_var:
        ctx["controles"]["O3-S : SPEC_VARIANTES_STRUCTURELLES.md (SHA-256)"] = sha256_fichier(spec_v) if spec_v.exists() else "absente de cet environnement (non vérifiée)"
        ctx["controles"]["O3-S : variantes lues"] = ", ".join(o3s_var)
        ctx["controles"]["O3-S : incohérences internes des sorties (listées, non corrigées)"] = json.dumps(divergences_o3s(couples, o3s_var), ensure_ascii=False)
        manque = ablations_manquantes(o3s_var)
        ctx["controles"]["O3-S : ablation F-17"] = ("**ABLATION ABSENTE** pour %s : ces variantes utilisent F-17 et ne sont pas rapportées sans [V § 1, S4]" % ", ".join(manque)) if manque \
            else "complète (chaque variante F-17 présente a son ablation `_sans_f17`)"
        ctx["limites"] = list(ctx["limites"]) + [
            "O3-S : les mesures par type d'erreur reposent sur des strates de P1 parfois vides ou à quelques couples : « vide » n'est pas 0 %, et un intervalle large ne conclut pas. "
            "Le critère de refute(R) (borne basse de Wilson ≥ 95 %) se lit sur comptes bruts non pondérés ; la part pondérée par grappes est donnée à côté.",
            "O3-S : « ordre actuel » (K0) n'est pas défini par les spécifications ; deux lectures sont données. Le rappel lexical (lemmes dont le bon sens n'est plus en tête) ne lit que les couples étiquetés par P1.",
            "O3-S : M4 (appuis X7.1) et M5 (codage libre c5) ne sont pas calculés pour les variantes structurelles ; seul M3 sur les 152 éléments l'est.",
        ]
    texte = rendre(res, ctx)
    (dest / "RESULTATS.md").write_text(texte, encoding="utf-8")
    (dest / "resultats.json").write_text(json.dumps({"res": res, "ctx": {k: v for k, v in ctx.items() if k != "limites"}}, ensure_ascii=False, indent=1, default=str), encoding="utf-8")
    print("écrit :", dest / "RESULTATS.md")
    return 0


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sp = p.add_subparsers(dest="cmd", required=True)
    b = sp.add_parser("baseline")
    b.add_argument("--sortie", default=str(CHANTIER / "evaluation"))
    e = sp.add_parser("evaluer")
    e.add_argument("--sorties", default=str(CHANTIER / "sorties"))
    e.add_argument("--sortie", default=str(CHANTIER / "evaluation"))
    e.add_argument("--graine", type=int, default=GRAINE_DEFAUT)
    args = p.parse_args(argv)
    return {"baseline": cmd_baseline, "evaluer": cmd_evaluer}[args.cmd](args)


if __name__ == "__main__":
    sys.exit(main())
