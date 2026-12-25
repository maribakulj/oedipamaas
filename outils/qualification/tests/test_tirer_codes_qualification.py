"""Tests de outils/qualification/tirer_codes_qualification.py, écrits d'après la seule spécification
(docs/SPEC_TIRAGE_CODES_QUALIFICATION.md, 25/12/2026) et docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 7.3, plan (P1).
Données fictives seulement, dans des dossiers temporaires. L'outil est appelé en sous-processus
(`python3 -I OUTIL --codes ... --n ... --graine ... --sortie ...`) ; chemin : variable OUTIL_TIRAGE.

Critère statistique, fixé avant toute mesure : alpha = 0,01 par famille de tests (un test pytest), correction de
Bonferroni, test binomial EXACT bilatéral de la fréquence d'inclusion sur R = 4 000 graines contre pi. Un code de pi = 1
doit être tiré R fois exactement. Agrégats par M_t : écart standardisé avec la variance hypergéométrique exacte.

Graine fixe 20261225 ; la variable d'environnement CONFORMITE_GRAINE ajoute une graine (populations aléatoires et
graines de tirage en dépendent).
"""
import ast
import csv
import datetime
import hashlib
import json
import math
import os
import random
import shutil
import subprocess
import sys
import tempfile
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction
from itertools import combinations
from statistics import NormalDist

import pytest

OUTIL = os.environ.get("OUTIL_TIRAGE", os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                                                     "tirer_codes_qualification.py"))
GRAINE_FIXE = 20261225
GRAINES = sorted({GRAINE_FIXE, int(os.environ.get("CONFORMITE_GRAINE", str(GRAINE_FIXE)))})
R = 4000
ALPHA = 0.01
FILS = os.cpu_count() or 1

OBLIGATOIRES = ["id_code", "id_texte", "vue", "famille", "langue"]
COL_TIRAGE = OBLIGATOIRES + ["N_cellule", "n_cellule", "pi", "pi_fraction", "rang"]
COL_CELLULES = ["vue", "famille", "langue", "N_cellule", "T_cellule", "n_cellule", "pi", "max_M_t"]
TOL_PI = Fraction(5, 10 ** 13)          # « décimal à 12 chiffres »


@pytest.fixture(autouse=True, scope="module")
def outil_present():
    assert os.path.isfile(OUTIL), "outil absent : %s" % OUTIL


# ------------------------------------------------------------------ populations fictives
# (vue, famille, langue, [M_t par texte]) ; textes à 1, 3 et 10 codes ; un même id_texte sert dans plusieurs cellules
CELLULES = [
    ("O-c", "1", "fr", [1] * 4 + [3] * 2 + [10]),             # N = 20
    ("O-c", "1", "en", [1] * 10 + [3] * 10 + [10] * 10),      # N = 140, T = 30
    ("O-c", "7", "fr", [1, 3, 10]),                           # N = 14 = K
    ("O-d", "1", "fr", [1, 3]),                               # N = 4 < K
    ("O-c", "7", "en", [1] * 4 + [3] * 10 + [10]),            # N = 44
    ("O-d", "7", "en", [1, 1, 3, 10]),                        # N = 15 = K + 1
    ("O-c", "9", "fr", [1]),                                  # N = 1
]


def population(cellules=CELLULES):
    lignes, k = [], 0
    for vue, famille, langue, tailles in cellules:
        for t, m in enumerate(tailles):
            for _ in range(m):
                k += 1
                lignes.append({"id_code": "code-%05d" % k, "id_texte": "txt-%s-%03d" % (langue, t),
                               "vue": vue, "famille": famille, "langue": langue})
    return lignes


def par_cellule(lignes):
    res = defaultdict(list)
    for l in lignes:
        res[l["vue"], l["famille"], l["langue"]].append(l)
    return dict(res)


def ecrire_tsv(chemin, lignes, colonnes=OBLIGATOIRES, fin="\n", finale=True):
    texte = fin.join(["\t".join(colonnes)] + ["\t".join(l[c] for c in colonnes) for l in lignes])
    with open(chemin, "wb") as f:
        f.write((texte + (fin if finale else "")).encode("utf-8"))
    return str(chemin)


def sha_fichier(chemin):
    with open(chemin, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


# ------------------------------------------------------------------ attendu, d'après la spécification
def rang_spec(graine, id_code):
    """« rang(code) = sha256(G + ":" + id_code) en hexadécimal » (UTF-8 supposé)."""
    return hashlib.sha256((graine + ":" + id_code).encode("utf-8")).hexdigest()


def attendu(lignes, K, graine):
    """(lignes attendues de tirage.tsv dans l'ordre, lignes attendues de cellules.tsv par cellule)."""
    tirage, cellules = [], {}
    for cle, codes in sorted(par_cellule(lignes).items()):
        N = len(codes)
        n = min(K, N)
        M = Counter(l["id_texte"] for l in codes)
        cellules[cle] = {"N_cellule": N, "T_cellule": len(M), "n_cellule": n, "pi": Fraction(n, N),
                         "max_M_t": max(M.values())}
        for rang, l in sorted((rang_spec(graine, l["id_code"]), l) for l in codes)[:n]:
            tirage.append(dict({c: l[c] for c in OBLIGATOIRES}, N_cellule=N, n_cellule=n,
                               pi=Fraction(n, N), rang=rang))
    return tirage, cellules


def lire_tsv(chemin):
    with open(chemin, encoding="utf-8", newline="") as f:
        lignes = f.read().split("\n")
    assert lignes[-1] == "", "dernière ligne sans fin de ligne : " + chemin
    entete = lignes[0].rstrip("\r").split("\t")
    return entete, [dict(zip(entete, l.rstrip("\r").split("\t"))) for l in lignes[1:-1]]


def ecarts_de_sortie(lignes, K, graine, dossier):
    """Liste des écarts entre les TSV produits et la spécification (vide = conforme)."""
    ecarts = []
    tirage_att, cellules_att = attendu(lignes, K, graine)
    entete, tirage = lire_tsv(os.path.join(dossier, "tirage.tsv"))
    if entete != COL_TIRAGE:
        ecarts.append("en-tête de tirage.tsv : %r" % entete)
    if len(tirage) != len(tirage_att):
        ecarts.append("tirage.tsv : %d lignes, attendu %d" % (len(tirage), len(tirage_att)))
    for i, (o, a) in enumerate(zip(tirage, tirage_att)):
        for c in OBLIGATOIRES + ["rang"]:
            if o.get(c) != a[c]:
                ecarts.append("tirage.tsv ligne %d, %s : %r, attendu %r" % (i + 1, c, o.get(c), a[c]))
        for c in ("N_cellule", "n_cellule"):
            if o.get(c) != str(a[c]):
                ecarts.append("tirage.tsv ligne %d, %s : %r, attendu %r" % (i + 1, c, o.get(c), a[c]))
        ecarts += ecart_pi("tirage.tsv ligne %d" % (i + 1), o.get("pi"), a["pi"])
        frac = "%d/%d" % (a["n_cellule"], a["N_cellule"])
        if o.get("pi_fraction") != frac:
            ecarts.append("tirage.tsv ligne %d, pi_fraction : %r, attendu %r" % (i + 1, o.get("pi_fraction"), frac))
    entete, cellules = lire_tsv(os.path.join(dossier, "cellules.tsv"))
    if entete != COL_CELLULES:
        ecarts.append("en-tête de cellules.tsv : %r" % entete)
    vues = {(c.get("vue"), c.get("famille"), c.get("langue")): c for c in cellules}
    if len(cellules) != len(cellules_att) or set(vues) != set(cellules_att):
        ecarts.append("cellules.tsv : cellules %r" % sorted(vues))
    for cle, a in cellules_att.items():
        o = vues.get(cle, {})
        for c in ("N_cellule", "T_cellule", "n_cellule", "max_M_t"):
            if o.get(c) != str(a[c]):
                ecarts.append("cellules.tsv %r, %s : %r, attendu %r" % (cle, c, o.get(c), a[c]))
        ecarts += ecart_pi("cellules.tsv %r" % (cle,), o.get("pi"), a["pi"])
    return ecarts


def ecart_pi(ou, ecrit, vrai):
    try:
        valeur = Fraction(ecrit)
    except (TypeError, ValueError):
        return ["%s, pi illisible : %r" % (ou, ecrit)]
    if vrai == 1:
        return [] if valeur == 1 else ["%s, pi : %r, attendu exactement 1" % (ou, ecrit)]
    return [] if abs(valeur - vrai) <= TOL_PI else ["%s, pi : %r, attendu %s" % (ou, ecrit, vrai)]


# ------------------------------------------------------------------ appel de l'outil
def lancer(codes, K, graine, sortie, commit=None, python="python3", options=("-I",), env=None, cwd=None):
    cmd = [python, *options, OUTIL, "--codes", str(codes), "--n", str(K), "--graine", graine,
           "--sortie", str(sortie)]
    if commit is not None:
        cmd += ["--commit", commit]
    return subprocess.run(cmd, capture_output=True, text=True, timeout=120, env=env, cwd=cwd)


def reussir(codes, K, graine, sortie, **kw):
    p = lancer(codes, K, graine, sortie, **kw)
    assert p.returncode == 0, "code %d\n%s%s" % (p.returncode, p.stdout, p.stderr)
    return str(sortie)


def octets(dossier):
    res = {}
    for nom in ("tirage.tsv", "cellules.tsv"):
        with open(os.path.join(str(dossier), nom), "rb") as f:
            res[nom] = f.read()
    return res


def ids_tires(dossier):
    return [l["id_code"] for l in lire_tsv(os.path.join(str(dossier), "tirage.tsv"))[1]]


@pytest.fixture
def entree(tmp_path):
    return ecrire_tsv(tmp_path / "codes.tsv", population())


@pytest.fixture(params=GRAINES, ids=lambda g: "graine%d" % g)
def graine(request):
    return request.param


# ====================================================================== 1. Monte-Carlo
_SIMULATIONS = {}


def simulation(base, K):
    """R tirages de l'outil (sous-processus), graines « mc-<base>-<i> » : liste des ensembles d'identifiants tirés."""
    if (base, K) not in _SIMULATIONS:
        racine = tempfile.mkdtemp(prefix="mc_tirage_")
        try:
            codes = ecrire_tsv(os.path.join(racine, "codes.tsv"), population())

            def un(i):
                sortie = os.path.join(racine, "s%d" % i)
                reussir(codes, K, "mc-%d-%d" % (base, i), sortie)
                ids = ids_tires(sortie)
                shutil.rmtree(sortie)
                return ids

            with ThreadPoolExecutor(FILS) as fils:
                tirages = list(fils.map(un, range(R)))
        finally:
            shutil.rmtree(racine, ignore_errors=True)
        assert all(len(t) == len(set(t)) for t in tirages), "un code tiré deux fois (sans remise)"
        _SIMULATIONS[base, K] = [frozenset(t) for t in tirages]
    return _SIMULATIONS[base, K]


def pi_spec(lignes, K):
    return {l["id_code"]: Fraction(min(K, len(codes)), len(codes))
            for codes in par_cellule(lignes).values() for l in codes}


def p_binomial(k, n, p):
    """p-valeur bilatérale exacte : 2 min(P(X <= k), P(X >= k))."""
    lp, lq, lf = math.log(p), math.log1p(-p), math.lgamma(n + 1)

    def pmf(i):
        return math.exp(lf - math.lgamma(i + 1) - math.lgamma(n - i + 1) + i * lp + (n - i) * lq)

    bas = math.fsum(pmf(i) for i in range(0, k + 1))
    haut = math.fsum(pmf(i) for i in range(k, n + 1))
    return min(1.0, 2 * min(bas, haut))


def rejets(comptes, probas, essais):
    """Critère : liste (p-valeur, clé, pi, fréquence) des écarts significatifs après Bonferroni ; pi = 1 exact."""
    incertains = [c for c, p in probas.items() if p != 1]
    seuil = ALPHA / max(len(incertains), 1)
    hors = [(0.0, c, p, comptes[c] / essais) for c, p in probas.items() if p == 1 and comptes[c] != essais]
    for c in incertains:
        pv = p_binomial(comptes[c], essais, float(probas[c]))
        if pv < seuil:
            hors.append((pv, c, probas[c], comptes[c] / essais))
    return sorted(hors, key=lambda x: x[0])


def texte_rejets(hors, n=8):
    return "%d écart(s) :\n" % len(hors) + "\n".join(
        "  %r : pi = %s (%.5f), fréquence = %.5f, p = %.2g" % (c, p, float(p), f, pv) for pv, c, p, f in hors[:n])


def comptes_de(tirages):
    res = Counter()
    for t in tirages:
        res.update(t)
    return res


@pytest.mark.parametrize("K", [14, 1])
def test_mc_frequence_par_code_egale_pi(graine, K):
    """Plan P1 : fréquence d'inclusion de chaque code = n_c/N_c (cellules K < N, K = N, K > N, K = N - 1, N = 1)."""
    lignes = population()
    probas = pi_spec(lignes, K)
    if K == 14:
        assert Fraction(1) in probas.values() and Fraction(1, 10) in probas.values()
    assert min(float(p) for p in probas.values()) * R >= 20
    hors = rejets(comptes_de(simulation(graine, K)), probas, R)
    assert not hors, "CONFORMITE_GRAINE=%d K=%d : %s" % (graine, K, texte_rejets(hors))


@pytest.mark.parametrize("K", [14, 1])
def test_mc_aucune_troncature_chaque_code_sort(graine, K):
    """§ « Aucune troncature » : chaque code a une fréquence > 0 (au pire (1-1/140)^4000 = 4e-13 d'échec à tort)."""
    comptes = comptes_de(simulation(graine, K))
    jamais = [l["id_code"] for l in population() if comptes[l["id_code"]] == 0]
    assert not jamais, "jamais tirés (K=%d) : %r" % (K, jamais[:10])


@pytest.mark.parametrize("K", [14, 1])
def test_mc_effectif_exact_par_cellule(graine, K):
    """Cas limite : à chaque tirage, exactement min(K, N_c) codes dans chaque cellule."""
    lignes = population()
    cellule_de = {l["id_code"]: (l["vue"], l["famille"], l["langue"]) for l in lignes}
    voulu = {c: min(K, len(v)) for c, v in par_cellule(lignes).items()}
    for t in simulation(graine, K):
        assert Counter(cellule_de[i] for i in t) == voulu


def classes_M_t(lignes):
    """(cellule, M_t) -> identifiants."""
    res = defaultdict(list)
    for cle, codes in par_cellule(lignes).items():
        M = Counter(l["id_texte"] for l in codes)
        for l in codes:
            res[cle, M[l["id_texte"]]].append(l["id_code"])
    return res


def rejets_par_M_t(tirages, lignes, K):
    """Agrégat par cellule et M_t : total d'inclusions contre R n K_cl / N, variance hypergéométrique."""
    comptes = comptes_de(tirages)
    cellules = par_cellule(lignes)
    tests = []
    for (cle, m), ids in classes_M_t(lignes).items():
        N, n = len(cellules[cle]), min(K, len(cellules[cle]))
        total = sum(comptes[i] for i in ids)
        esperance = len(tirages) * n * len(ids) / N
        if n == N or len(ids) == N:
            assert total == round(esperance), (cle, m, total)
            continue
        variance = len(tirages) * n * (len(ids) / N) * (1 - len(ids) / N) * (N - n) / (N - 1)
        tests.append(((total - esperance) / math.sqrt(variance), cle, m, total / (len(tirages) * len(ids)), n / N))
    limite = NormalDist().inv_cdf(1 - ALPHA / (2 * len(tests)))
    return [t for t in tests if abs(t[0]) > limite], len(tests)


def test_mc_pi_ne_depend_pas_de_M_t(graine):
    """§ 7.3 : sous P1, pi ne dépend pas de M_t (agrégat bien plus puissant que code par code)."""
    hors, m = rejets_par_M_t(simulation(graine, 14), population(), 14)
    assert m >= 8
    assert not hors, "CONFORMITE_GRAINE=%d : %r" % (graine, hors)


def paires_testees(lignes):
    """Toutes les paires de la cellule de 20 codes, les paires d'un même texte de celle de 140 codes, et les paires de
    la cellule de 15 codes."""
    cellules = par_cellule(lignes)
    res = []
    for cle, filtre in ((("O-c", "1", "fr"), False), (("O-c", "1", "en"), True), (("O-d", "7", "en"), False)):
        codes = cellules[cle]
        for a, b in combinations(codes, 2):
            if not filtre or a["id_texte"] == b["id_texte"]:
                res.append((cle, a["id_code"], b["id_code"]))
    return res


def rejets_de_paires(tirages, lignes, K):
    cellules = par_cellule(lignes)
    probas, comptes = {}, Counter()
    for cle, a, b in paires_testees(lignes):
        N = len(cellules[cle])
        n = min(K, N)
        probas[a, b] = Fraction(n * (n - 1), N * (N - 1))
        comptes[a, b] = sum(1 for t in tirages if a in t and b in t)
    return rejets(comptes, probas, len(tirages)), len(probas)


def test_mc_paires_tirage_aleatoire_simple_sans_remise(graine):
    """« Tirage aléatoire simple sans remise » : pi_ij = n (n-1) / (N (N-1)), y compris pour les codes d'un même texte."""
    hors, m = rejets_de_paires(simulation(graine, 14), population(), 14)
    assert m >= 700
    assert not hors, "CONFORMITE_GRAINE=%d : %s" % (graine, texte_rejets(hors))


# ------------------------------------------------------------------ négatifs du critère (plans non P1, simulés ici)
def tirages_texte_puis_code(lignes, K, base):
    """Plan fautif : n_c textes uniformes sans remise, puis un code uniforme par texte (quand T_c >= n_c < N_c)."""
    alea = random.Random("texte-puis-code-%d" % base)
    blocs = []
    for codes in par_cellule(lignes).values():
        textes = defaultdict(list)
        for l in codes:
            textes[l["id_texte"]].append(l["id_code"])
        n = min(K, len(codes))
        blocs.append((n, len(codes), list(textes.values()), [l["id_code"] for l in codes]))
    res = []
    for _ in range(R):
        t = []
        for n, N, textes, tous in blocs:
            if n == N:
                t += tous
            elif len(textes) >= n:
                t += [alea.choice(codes) for codes in alea.sample(textes, n)]
            else:
                t += alea.sample(tous, n)
        res.append(frozenset(t))
    return res


def test_critere_rejette_un_texte_puis_un_code(graine):
    """Test négatif du critère (§ 7.3, rectificatif) : « un texte puis un code » est rejeté par les mêmes critères,
    alors que ses effectifs par cellule sont identiques à ceux de P1 quand il y a assez de textes."""
    lignes, K = population(), 14
    tirages = tirages_texte_puis_code(lignes, K, graine)
    probas = pi_spec(lignes, K)
    comptes = comptes_de(tirages)
    # la cellule de 140 codes (30 textes) : pi fautif = (14/30) / M_t, soit 0,467, 0,156 et 0,047 au lieu de 0,1
    cellule = par_cellule(lignes)[("O-c", "1", "en")]
    M = Counter(l["id_texte"] for l in cellule)
    for m in (1, 3, 10):
        ids = [l["id_code"] for l in cellule if M[l["id_texte"]] == m]
        f = sum(comptes[i] for i in ids) / (R * len(ids))
        assert abs(f - (14 / 30) / m) < 0.01, (m, f)
    assert all(sum(1 for i in t if i in {l["id_code"] for l in cellule}) == 14 for t in tirages[:50])
    hors = rejets(comptes, probas, R)
    assert {c for _, c, _, _ in hors} >= {l["id_code"] for l in cellule if M[l["id_texte"]] in (1, 10)}
    hors_M, _ = rejets_par_M_t(tirages, lignes, K)
    assert any(cle == ("O-c", "1", "en") and m == 1 for _, cle, m, _, _ in hors_M)


def test_critere_de_paires_rejette_un_tirage_systematique(graine):
    """Négatif : un tirage systématique (bon pi au premier ordre, pas un tirage aléatoire simple) est rejeté par le
    critère des paires."""
    lignes, K = population(), 14
    alea = random.Random("systematique-%d" % graine)
    tirages = []
    for _ in range(R):
        t = []
        for codes in par_cellule(lignes).values():
            N, n = len(codes), min(K, len(codes))
            u = alea.randrange(N)
            t += [codes[((u + i * N) // n) % N]["id_code"] for i in range(n)]
        tirages.append(frozenset(t))
    hors, _ = rejets_de_paires(tirages, lignes, K)
    assert len(hors) > 50


# ====================================================================== 2. pi, n_c, cellules.tsv, sélection exacte
@pytest.mark.parametrize("K", [1, 2, 3, 4, 13, 14, 15, 44, 139, 140, 141, 10 ** 12])
def test_sorties_conformes_pi_n_cellules_et_selection(tmp_path, entree, K):
    """n_c = min(K, N_c), pi = n_c/N_c (1 si K >= N_c), pi_fraction « n/N », cellules.tsv (N, T, n, pi, max_M_t),
    sélection = n_c premiers rangs sha256(G:id_code), tri (vue, famille, langue, rang). Limites autour des N_c."""
    sortie = reussir(entree, K, "graine publiée 1", tmp_path / "s")
    ecarts = ecarts_de_sortie(population(), K, "graine publiée 1", sortie)
    assert not ecarts, "\n".join(ecarts[:15])


def test_verificateur_de_sortie_detecte_les_falsifications(tmp_path, entree):
    """Négatif de ecarts_de_sortie : pi = (n/T)/M_t, max_M_t faux, ligne perdue, ligne permutée sont vus."""
    sortie = reussir(entree, 14, "g", tmp_path / "s")
    originaux = octets(sortie)

    def falsifier(nom, transformation):
        lignes = originaux[nom].decode().split("\n")
        lignes = transformation(lignes)
        with open(os.path.join(sortie, nom), "wb") as f:
            f.write("\n".join(lignes).encode())
        res = ecarts_de_sortie(population(), 14, "g", sortie)
        with open(os.path.join(sortie, nom), "wb") as f:
            f.write(originaux[nom])
        return res

    def champ(i, colonne, valeur, colonnes):
        def t(lignes):
            c = lignes[i].split("\t")
            c[colonnes.index(colonne)] = valeur
            lignes[i] = "\t".join(c)
            return lignes
        return t

    assert falsifier("tirage.tsv", champ(1, "pi", "0.033333333333", COL_TIRAGE))
    assert falsifier("cellules.tsv", champ(1, "max_M_t", "999", COL_CELLULES))
    assert falsifier("tirage.tsv", lambda l: l[:3] + l[4:])
    assert falsifier("tirage.tsv", lambda l: [l[0], l[2], l[1]] + l[3:])


def population_aleatoire(alea):
    cellules = {}
    for _ in range(alea.randint(1, 8)):
        cle = (alea.choice(["O-c", "O-d", "vue é"]), alea.choice(["1", "11", "7", "48C"]), alea.choice(["fr", "en"]))
        cellules[cle] = [alea.choice([1, 1, 3, 10, alea.randint(1, 25)]) for _ in range(alea.randint(1, 12))]
    lignes = []
    for (vue, famille, langue), tailles in cellules.items():
        for t, m in enumerate(tailles):
            for _ in range(m):
                lignes.append({"id_texte": "n %d é" % t, "vue": vue, "famille": famille, "langue": langue})
    numeros = alea.sample(range(10 ** 6), len(lignes))
    for l, num in zip(lignes, numeros):
        l["id_code"] = alea.choice(["c", "31A:", "é-", "code "]) + str(num)
    alea.shuffle(lignes)
    return lignes


@pytest.mark.parametrize("cas", range(25))
def test_populations_aleatoires_conformes(tmp_path, graine, cas):
    """Générateur : cellules, M_t, identifiants, K et graine de tirage aléatoires (graine fixe et CONFORMITE_GRAINE)."""
    alea = random.Random("alea-%d-%d" % (graine, cas))
    lignes = population_aleatoire(alea)
    N = alea.choice([len(v) for v in par_cellule(lignes).values()])
    K = alea.choice([1, max(1, N - 1), N, N + 1, alea.randint(1, 60), 10 ** 6])
    g = alea.choice(["g", "Gr ine é ", "2026-12-25:", "x" * 500]) + str(alea.randrange(10 ** 9))
    colonnes = OBLIGATOIRES[:]
    alea.shuffle(colonnes)
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes, colonnes)
    sortie = reussir(codes, K, g, tmp_path / "s")
    ecarts = ecarts_de_sortie(lignes, K, g, sortie)
    assert not ecarts, "CONFORMITE_GRAINE=%d cas=%d K=%d G=%r\n%s" % (graine, cas, K, g, "\n".join(ecarts[:10]))


def test_grande_cellule_sans_troncature(tmp_path):
    """Limite : 30 000 codes dans une cellule ; K = 500, puis K = N (tous tirés, pi = 1)."""
    lignes = population([("O-c", "1", "fr", [10] * 3000)])
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes)
    for K in (500, 30000):
        sortie = reussir(codes, K, "grande", tmp_path / ("s%d" % K))
        ecarts = ecarts_de_sortie(lignes, K, "grande", sortie)
        assert not ecarts, "\n".join(ecarts[:10])


def test_colonnes_en_plus_ignorees_et_non_recopiees(tmp_path):
    """« autres colonnes ignorées mais recopiées non » ; une colonne ignorée vide ne fait pas refuser (lecture : « aucune
    valeur vide » porte sur les colonnes obligatoires)."""
    lignes = [dict(l, note="", pi="0.5", rang="0") for l in population()]
    colonnes = ["note", "langue", "id_code", "pi", "famille", "rang", "id_texte", "vue"]
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes, colonnes)
    sortie = reussir(codes, 14, "g", tmp_path / "s")
    ecarts = ecarts_de_sortie(population(), 14, "g", sortie)
    assert not ecarts, "\n".join(ecarts[:10])


@pytest.mark.parametrize("fin,finale", [("\r\n", True), ("\n", False), ("\r\n", False)],
                         ids=["crlf", "sans-fin-de-ligne", "crlf-sans-fin"])
def test_limite_fins_de_ligne(tmp_path, fin, finale):
    """Limite : CRLF ou dernière ligne sans fin de ligne ; aucun code perdu, aucun caractère parasite."""
    codes = ecrire_tsv(tmp_path / "codes.tsv", population(), fin=fin, finale=finale)
    sortie = reussir(codes, 140, "g", tmp_path / "s")
    ecarts = ecarts_de_sortie(population(), 140, "g", sortie)
    assert not ecarts, "\n".join(ecarts[:10])


@pytest.mark.parametrize("identifiant", ['31A"x', '"31A', '31A 1(+2)', "31A,1;2"],
                         ids=["guillemet-interne", "guillemet-initial", "iconclass", "virgule"])
def test_limite_identifiants_recopies_tels_quels(tmp_path, identifiant):
    """Limite (TSV, sans guillemets d'échappement) : la valeur est recopiée telle quelle, le rang porte sur elle, et
    aucune ligne n'est absorbée."""
    lignes = [{"id_code": i, "id_texte": "t%d" % k, "vue": "v", "famille": "f", "langue": "fr"}
              for k, i in enumerate([identifiant, "b", "c"])]
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes)
    sortie = reussir(codes, 3, "g", tmp_path / "s")
    ecarts = ecarts_de_sortie(lignes, 3, "g", sortie)
    assert not ecarts, "\n".join(ecarts[:10])


# ====================================================================== 3. résumé
def a_plat(x, chemin=""):
    if isinstance(x, dict):
        for k, v in x.items():
            yield from a_plat(v, chemin + "/" + str(k))
    elif isinstance(x, list):
        for i, v in enumerate(x):
            yield from a_plat(v, chemin + "/%d" % i)
    else:
        yield chemin, x


def resume(sortie):
    with open(os.path.join(str(sortie), "resume.json"), encoding="utf-8") as f:
        return dict(a_plat(json.load(f)))


def chemins_de(plat, valeur):
    return [c.lower() for c, v in plat.items() if v == valeur and type(v) is type(valeur)]


def test_resume_champs_et_empreintes(tmp_path, entree):
    """resume.json : plan P1, graine, K, sha256 entrée/tirage/cellules (chacun à sa place), lignes, commit, version de
    Python, date UTC, nombre de cellules (7), total tiré (75)."""
    avant = datetime.datetime.now(datetime.timezone.utc).date()
    sortie = reussir(entree, 14, "graine é 2", tmp_path / "s", commit="0123abcd-fictif")
    apres = datetime.datetime.now(datetime.timezone.utc).date()
    plat = resume(sortie)
    for valeur in ("P1", "graine é 2", 14, "0123abcd-fictif", 7, 75, 238):
        assert chemins_de(plat, valeur), "valeur %r absente de resume.json : %r" % (valeur, plat)
    for fichier, mots in ((entree, ("entr", "codes", "input")),
                          (os.path.join(sortie, "tirage.tsv"), ("tirage",)),
                          (os.path.join(sortie, "cellules.tsv"), ("cellules",))):
        ou = chemins_de(plat, sha_fichier(fichier))
        assert len(ou) == 1 and any(m in ou[0] for m in mots), "sha256 de %s : %r ; %r" % (fichier, ou, plat)
    version = subprocess.run(["python3", "-I", "-c", "import platform;print(platform.python_version())"],
                             capture_output=True, text=True, check=True).stdout.strip()
    assert any(isinstance(v, str) and version in v for v in plat.values()), (version, plat)
    assert any(isinstance(v, str) and v.startswith((avant.isoformat(), apres.isoformat()))
               for c, v in plat.items() if "date" in c.lower()), plat


def test_resume_empreinte_negative(tmp_path, entree):
    """Négatif : un octet changé dans l'entrée change l'empreinte déclarée (l'empreinte est bien celle du fichier)."""
    s1 = reussir(entree, 14, "g", tmp_path / "s1")
    h1 = sha_fichier(entree)
    with open(entree, "ab") as f:
        f.write(b"code-zzz\ttxt\tO-c\t1\tfr\n")
    s2 = reussir(entree, 14, "g", tmp_path / "s2")
    assert chemins_de(resume(s1), h1) and not chemins_de(resume(s2), h1)
    assert chemins_de(resume(s2), sha_fichier(entree))
    assert chemins_de(resume(s2), 239)


def test_resume_sans_commit(tmp_path, entree):
    """Limite : --commit est facultatif."""
    plat = resume(reussir(entree, 14, "g", tmp_path / "s"))
    assert chemins_de(plat, "P1")


def test_sorties_seules_sans_fichier_temporaire(tmp_path, entree):
    """Écriture atomique : après succès, trois fichiers dans DOSSIER, aucun temporaire ni dedans ni à côté."""
    travail = tmp_path / "travail"
    travail.mkdir()
    reussir(entree, 14, "g", travail / "s", cwd=str(travail))
    assert sorted(os.listdir(travail)) == ["s"]
    assert sorted(os.listdir(travail / "s")) == ["cellules.tsv", "resume.json", "tirage.tsv"]


# ====================================================================== 4. invariance et reproductibilité
def test_reproductible_a_graine_egale(tmp_path, entree):
    a = reussir(entree, 14, "g", tmp_path / "a")
    b = reussir(entree, 14, "g", tmp_path / "b")
    assert octets(a) == octets(b)


def test_graine_differente_tirage_different(tmp_path, entree):
    """Négatif, et limite : graines qui ne diffèrent que d'un caractère ou d'une espace finale."""
    vus = set()
    for i, g in enumerate(["g", "G", "g ", "h"]):
        vus.add(octets(reussir(entree, 14, g, tmp_path / str(i)))["tirage.tsv"])
    assert len(vus) == 4


@pytest.mark.parametrize("ordre", ["inverse", "melange", "melange2"])
def test_invariance_a_l_ordre_des_lignes(tmp_path, entree, graine, ordre):
    lignes = population()
    if ordre == "inverse":
        lignes.reverse()
    else:
        random.Random("%s-%d" % (ordre, graine)).shuffle(lignes)
    autre = ecrire_tsv(tmp_path / "autre.tsv", lignes)
    a = reussir(entree, 14, "g", tmp_path / "a")
    b = reussir(autre, 14, "g", tmp_path / "b")
    assert octets(a) == octets(b)


def test_invariance_a_PYTHONHASHSEED(tmp_path, entree):
    """-I ignore PYTHONHASHSEED : appel avec -s -P -B pour que la variable agisse."""
    vus = []
    for hs in ("0", "1", "2", "12345", "4294967295"):
        env = dict(os.environ, PYTHONHASHSEED=hs)
        temoin = subprocess.run(["python3", "-s", "-P", "-B", "-c", "print(hash('abc'))"], env=env,
                                capture_output=True, text=True, check=True).stdout
        s = reussir(entree, 14, "g", tmp_path / hs, options=("-s", "-P", "-B"), env=env)
        vus.append((temoin, octets(s)))
    assert len({t for t, _ in vus}) > 1
    assert all(o == vus[0][1] for _, o in vus)


def _autres_interpretes():
    """Interprètes python3.X présents sur la machine, d'une autre version que celui des tests (liste éventuellement vide :
    les chemins varient d'une machine à l'autre, la CI n'a pas de python3.11)."""
    vus = {}
    for m in range(8, 16):
        chemin = shutil.which("python3.%d" % m)
        if chemin and (3, m) != sys.version_info[:2]:
            vus[(3, m)] = chemin
    return [vus[v] for v in sorted(vus)]


def test_invariance_a_la_version_de_python(tmp_path, entree):
    """Même tirage avec chaque autre version de Python présente ; dans tous les cas, l'ensemble tiré par cellule est
    celui que la spécification calcule (sha256(G + ":" + id_code), K premiers rangs), ce qui ne dépend d'aucune version."""
    a = reussir(entree, 14, "g é", tmp_path / "a")
    for i, python in enumerate(_autres_interpretes()):
        b = reussir(entree, 14, "g é", tmp_path / ("b%d" % i), python=python)
        assert octets(a) == octets(b), python
    with open(entree, encoding="utf-8") as f:
        lignes = list(csv.DictReader(f, delimiter="\t"))
    cellules = defaultdict(list)
    for l in lignes:
        cellules[(l["vue"], l["famille"], l["langue"])].append(l["id_code"])
    attendu = set()
    for ids in cellules.values():
        rangs = sorted(ids, key=lambda i: hashlib.sha256(("g é:" + i).encode("utf-8")).hexdigest())
        attendu.update(rangs[:14])
    with open(os.path.join(a, "tirage.tsv"), encoding="utf-8") as f:
        tires = {l["id_code"] for l in csv.DictReader(f, delimiter="\t")}
    assert tires == attendu


# ====================================================================== 5. refus
FRANCAIS = ("refus", "vide", "colonne", "en-tête", "entête", "double", "existe", "doit", "graine", "dossier",
            "fichier", "aucun", "manqu", "erreur", "obligatoire")


def verifier_refus(tmp_path, codes, K, g, sortie=None, francais=True):
    sortie = tmp_path / "s" if sortie is None else sortie
    avant = sorted(os.listdir(tmp_path))
    p = lancer(codes, K, g, sortie, cwd=str(tmp_path))
    message = p.stderr + p.stdout
    assert p.returncode == 2, "code %d au lieu de 2 : %s" % (p.returncode, message)
    assert "Traceback" not in message
    assert not os.path.lexists(sortie), "dossier de sortie créé"
    assert sorted(os.listdir(tmp_path)) == avant, "quelque chose a été écrit"
    if francais:
        assert any(m in message.lower() for m in FRANCAIS), "message pas en français : %r" % message
    return message


def test_temoin_des_refus_accepte(tmp_path):
    """Positif : la même petite entrée, sans défaut, est acceptée (K = 1, limite inférieure)."""
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    reussir(codes, 1, "g", tmp_path / "s")


def trois_lignes():
    return [{"id_code": "c%d" % i, "id_texte": "t%d" % i, "vue": "v", "famille": "f", "langue": "fr"}
            for i in range(3)]


@pytest.mark.parametrize("colonne", OBLIGATOIRES)
def test_refus_en_tete_incomplet(tmp_path, colonne):
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes(), [c for c in OBLIGATOIRES if c != colonne])
    verifier_refus(tmp_path, codes, 1, "g")


def test_refus_en_tete_mal_orthographie(tmp_path):
    """Limite : « Id_code » n'est pas « id_code » ; fichier sans ligne d'en-tête."""
    a = tmp_path / "a.tsv"
    a.write_text("Id_code\tid_texte\tvue\tfamille\tlangue\nc\tt\tv\tf\tfr\n", encoding="utf-8")
    verifier_refus(tmp_path, a, 1, "g")
    b = tmp_path / "b.tsv"
    b.write_text("c\tt\tv\tf\tfr\nd\tt\tv\tf\tfr\n", encoding="utf-8")
    verifier_refus(tmp_path, b, 1, "g")


@pytest.mark.parametrize("colonne", OBLIGATOIRES)
@pytest.mark.parametrize("ou", [0, 2], ids=["premiere", "derniere"])
def test_refus_valeur_vide(tmp_path, colonne, ou):
    lignes = trois_lignes()
    lignes[ou][colonne] = ""
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes)
    verifier_refus(tmp_path, codes, 1, "g")


def test_refus_ligne_tronquee(tmp_path):
    """Limite : ligne à quatre champs (dernière valeur absente)."""
    a = tmp_path / "codes.tsv"
    a.write_text("\t".join(OBLIGATOIRES) + "\nc1\tt\tv\tf\tfr\nc2\tt\tv\tf\n", encoding="utf-8")
    verifier_refus(tmp_path, a, 1, "g")


@pytest.mark.parametrize("cas", ["adjacent", "eloigne", "autre-cellule", "ligne-identique"])
def test_refus_id_code_en_double(tmp_path, cas):
    lignes = population()
    double = dict(lignes[0])
    if cas == "adjacent":
        double["id_texte"] = "autre"
        lignes.insert(1, double)
    elif cas == "eloigne":
        double["id_texte"] = "autre"
        lignes.append(double)
    elif cas == "autre-cellule":
        double.update(vue="autre", famille="x", langue="en")
        lignes.append(double)
    else:
        lignes.append(double)
    codes = ecrire_tsv(tmp_path / "codes.tsv", lignes)
    verifier_refus(tmp_path, codes, 14, "g")


@pytest.mark.parametrize("K", ["0", "-1", "-1000000"])
def test_refus_K_inferieur_a_1(tmp_path, K):
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    verifier_refus(tmp_path, codes, K, "g")


@pytest.mark.parametrize("K", ["1.5", "abc", ""])
def test_refus_K_non_entier(tmp_path, K):
    """Limite : « K entier >= 1 » ; message non jugé (peut venir de l'analyseur d'arguments)."""
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    verifier_refus(tmp_path, codes, K, "g", francais=False)


def test_refus_graine_vide(tmp_path):
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    verifier_refus(tmp_path, codes, 1, "")


@pytest.mark.parametrize("manquant", ["--codes", "--n", "--graine", "--sortie"])
def test_refus_argument_obligatoire_absent(tmp_path, manquant):
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    args = {"--codes": codes, "--n": "1", "--graine": "g", "--sortie": str(tmp_path / "s")}
    del args[manquant]
    p = subprocess.run(["python3", "-I", OUTIL] + [x for kv in args.items() for x in kv],
                       capture_output=True, text=True, timeout=60, cwd=str(tmp_path))
    assert p.returncode == 2 and not (tmp_path / "s").exists(), (p.returncode, p.stderr)


@pytest.mark.parametrize("etat", ["dossier-vide", "dossier-plein", "fichier"])
def test_refus_sortie_existante(tmp_path, etat):
    """« dossier à créer (refus s'il existe déjà) » : rien n'est écrit ni modifié."""
    codes = ecrire_tsv(tmp_path / "codes.tsv", trois_lignes())
    s = tmp_path / "s"
    if etat == "fichier":
        s.write_text("avant")
    else:
        s.mkdir()
        if etat == "dossier-plein":
            (s / "tirage.tsv").write_text("avant")

    def etat_de():
        if s.is_file():
            return s.read_text()
        return {n: (s / n).read_text() for n in os.listdir(s)}

    avant, parent = etat_de(), sorted(os.listdir(tmp_path))
    p = lancer(codes, 1, "g", s, cwd=str(tmp_path))
    assert p.returncode == 2, (p.returncode, p.stderr)
    assert "Traceback" not in p.stderr
    assert any(m in (p.stderr + p.stdout).lower() for m in FRANCAIS), p.stderr
    assert etat_de() == avant and sorted(os.listdir(tmp_path)) == parent


@pytest.mark.parametrize("contenu", [b"", ("\t".join(OBLIGATOIRES) + "\n").encode(),
                                     "\t".join(OBLIGATOIRES).encode(), b"\n"],
                         ids=["zero-octet", "en-tete-seul", "en-tete-sans-fin", "ligne-vide"])
def test_refus_fichier_sans_code(tmp_path, contenu):
    a = tmp_path / "codes.tsv"
    a.write_bytes(contenu)
    verifier_refus(tmp_path, a, 1, "g")


# ====================================================================== 6. interdits
GUETTEUR = """
import json, os, runpy, sys
journal, outil = sys.argv[1], sys.argv[2]
sys.argv = sys.argv[2:]
vus = []
def crochet(ev, args):
    if ev == "open" and isinstance(args[0], (str, bytes)) and isinstance(args[2], int):
        if args[2] & os.O_ACCMODE != os.O_WRONLY:
            vus.append(os.path.abspath(os.fsdecode(args[0])))
sys.addaudithook(crochet)
code = 0
try:
    runpy.run_path(outil, run_name="__main__")
except SystemExit as e:
    code = e.code or 0
copie = list(vus)
with open(journal, "w") as f:
    json.dump(copie, f)
sys.exit(code)
"""


def test_ne_lit_aucun_fichier_hors_de_codes(tmp_path):
    """« Ne lit aucun fichier hors de --codes » (hors bibliothèque standard, outil et ses propres sorties) ; des leurres
    voisins ne sont pas ouverts."""
    donnees, travail = tmp_path / "donnees", tmp_path / "travail"
    donnees.mkdir()
    travail.mkdir()
    codes = ecrire_tsv(donnees / "codes.tsv", population())
    for nom in ("reference.json", "jeu.json", "autre.tsv"):
        (donnees / nom).write_text("leurre")
        (travail / nom).write_text("leurre")
    (tmp_path / "guetteur.py").write_text(GUETTEUR)
    journal = tmp_path / "journal.json"
    p = subprocess.run(["python3", "-I", str(tmp_path / "guetteur.py"), str(journal), OUTIL, "--codes", codes,
                        "--n", "14", "--graine", "g", "--sortie", str(travail / "s")],
                       capture_output=True, text=True, timeout=60, cwd=str(travail))
    assert p.returncode == 0, p.stderr
    prefixes = tuple(os.path.realpath(x) + os.sep for x in {sys.base_prefix, sys.prefix, "/usr/lib", "/usr/local/lib"})
    hors = [c for c in json.loads(journal.read_text())
            if not os.path.realpath(c).startswith(prefixes) and c not in (OUTIL, codes, str(journal))
            and not c.startswith(str(travail / "s")) and not os.path.isdir(c)
            # fichiers temporaires propres à l'écriture atomique, à côté du dossier de sortie
            and not (os.path.dirname(c) == str(travail) and os.path.basename(c) not in
                     ("reference.json", "jeu.json", "autre.tsv"))]
    assert not hors, hors
    assert codes in json.loads(journal.read_text())


def test_n_importe_que_la_bibliotheque_standard():
    """« Bibliothèque standard seulement », « N'importe rien du moteur » : contrôle statique des imports."""
    with open(OUTIL, encoding="utf-8") as f:
        arbre = ast.parse(f.read())
    modules = set()
    for n in ast.walk(arbre):
        if isinstance(n, ast.Import):
            modules |= {a.name.split(".")[0] for a in n.names}
        elif isinstance(n, ast.ImportFrom):
            assert n.level == 0, "import relatif"
            modules.add(n.module.split(".")[0])
    assert modules <= set(sys.stdlib_module_names), modules - set(sys.stdlib_module_names)
