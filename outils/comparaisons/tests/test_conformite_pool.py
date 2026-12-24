"""Tests de conformité indépendants de la mise en commun, du tirage et de l'estimateur (banc comparatif, lot 5).

Les valeurs attendues viennent du protocole `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md` (§ 1.2, § 2.1, § 2.7,
§ 3.1 à § 3.4, § 4.1) et de `FORMAT_SORTIE.md`, jamais des sorties de l'outil. Le code n'est appelé que par son
interface (README, « Lot 5 »). Toutes les données sont factices et construites ici ; aucun texte réel.

Propriétés générales : graine fixe 20241220 ; la variable d'environnement `CONFORMITE_GRAINE` donne une graine
variable reproductible (rapportée dans le message d'échec). Les tolérances des fréquences sont de cinq écarts types.
"""
import json
import math
import os
import random
import re
import statistics
import subprocess
import sys
from fractions import Fraction

import pytest

import estimation_pool
import pool

GRAINE = int(os.environ.get("CONFORMITE_GRAINE", "20241220"))
ICI = os.path.dirname(os.path.abspath(__file__))
CODE = os.path.dirname(ICI)
SOURCES = ("O", "L0", "L1a", "L1b")
NOMS_DE_SYSTEMES = re.compile(r"(?<![\w-])(O|O-c|L0|L1a|L1b|H1|H2|H3)(?![\w-])")


# ====================================================================== probabilité attendue (protocole § 3.2)
def p_protocole(rang):
    """Tableau du § 3.2, recopié : 1 à 10 : 1 ; 11 à 50 : 0,2 ; 51 à 200 : 0,05 ; au-delà : 0,01."""
    if rang <= 10:
        return Fraction(1)
    if rang <= 50:
        return Fraction(1, 5)
    if rang <= 200:
        return Fraction(1, 20)
    return Fraction(1, 100)


def union_protocole(probas):
    reste = Fraction(1)
    for p in probas:
        reste *= 1 - p
    return 1 - reste


def nt(i):
    """Notation factice (aucun rapport avec une notation réelle)."""
    return "9Z%05d" % i


def ecart_type(p, n):
    return math.sqrt(p * (1 - p) / n)


def proche(observe, p, n):
    assert abs(observe - p) <= 5 * ecart_type(p, n), (
        "fréquence %.5f, attendue %.5f (n=%d, CONFORMITE_GRAINE=%d)" % (observe, p, n, GRAINE))


# ====================================================================== listes en mémoire
def liste(notations, details=None):
    """Lignes d'un système pour un texte, dans l'ordre des rangs."""
    res = []
    for i, n in enumerate(notations, 1):
        d = (details or {}).get(n, detail_o(False))
        res.append({"notation": n, "score": float(100000 - i), "rang": i, "details": d})
    return res


def detail_o(vue_c, niveau=None, statut="etabli"):
    if niveau is None:
        niveau = 3 if vue_c else 6
    return {"statut": statut, "niveau": niveau, "s1_b2": vue_c,
            "classe_d_usage": "appui_lexical_direct" if vue_c else "autre_classe"}


def tirages(listes, univers_k, texte, graine):
    return {c["notation"]: c for c in pool.pool_du_texte(texte, listes, univers_k, graine)}


def couple_quand_tire(listes, univers_k, notation):
    """Le premier tirage (en changeant de texte) qui retient la notation."""
    for i in range(20000):
        r = tirages(listes, univers_k, ("fr", "u%d" % i, "positif"), GRAINE)
        if notation in r:
            return r[notation]
    raise AssertionError("couple jamais tiré en 20 000 essais")


# ====================================================================== monde factice sur disque
def cle(langue, fiche, type_de_texte="positif"):
    return (langue, fiche, type_de_texte)


def texte_factice(k):
    return "Texte factice %s numéro %s variante %s." % k


class Monde:
    """Entrées complètes d'une exécution de `pool.construire`, écrites sous `racine`.

    `listes` : {système: {texte: [notation, ...]}} (ordre = rang). `details_o` : {(texte, notation): details}.
    `c5` : {(langue, fiche, type, notation): (reponse, specificite)} ; `c5_1412` : même forme (reemplois.json)."""

    def __init__(self, racine, textes, listes, *, univers_k=(), details_o=None, etats=None, c5=None, c5_1412=None,
                 exclus_1412=(), textes_c5_modifies=None, univers=None, scores=None):
        self.racine = str(racine)
        self.textes = list(textes)
        notations = sorted({n for s in listes.values() for l in s.values() for n in l}
                           | set(univers or ()) | {k[3] for k in (c5 or {})} | {k[3] for k in (c5_1412 or {})}
                           | {nt(0)})
        os.makedirs(self.racine, exist_ok=True)
        corpus = {}
        for k in self.textes:
            d = corpus.setdefault((k[0], k[1]), {"k": k[1], "langue": k[0], "notation": nt(0),
                                                  "positif": None, "negatif": None, "indetermine": None})
            d[k[2]] = texte_factice(k)
        self.corpus = self._json("textes.json", list(corpus.values()))
        self.univers = self._texte("univers_tout.txt", "\n".join(univers if univers is not None else notations) + "\n")
        self.univers_k = self._texte("univers_k.txt", "".join(n + "\n" for n in univers_k))
        ic = os.path.join(self.racine, "iconclass")
        blocs = ["N 9Z\nC %s\n%s" % (notations[0], "".join("; %s\n" % n for n in notations[1:]))]
        blocs += ["N %s\n" % n for n in notations]
        self._texte("iconclass/notations.txt", "$\n".join(blocs) + "$\n")
        for lg, mot in (("fr", "libellé factice"), ("en", "dummy label")):
            self._texte("iconclass/txt/%s/txt_%s_1.txt" % (lg, lg),
                        "".join("%s|%s %s\n" % (n, mot, n) for n in ["9Z"] + notations))
        self.iconclass = ic
        self.systemes = {}
        for s in SOURCES:
            lignes, compagnon = [], []
            for k in sorted(self.textes):
                etat = (etats or {}).get(s, {}).get(k, "complet")
                if etat == "absent":
                    continue
                codes = listes.get(s, {}).get(k, []) if etat == "complet" else []
                base = {"systeme": s, "version": "factice", "langue": k[0], "fiche": k[1], "type_de_texte": k[2]}
                compagnon.append(dict(base, etat=etat, temps_cpu=0, temps_mur=0, nombre_couples=len(codes)))
                sc = [(scores or {}).get((s, k, n), float(100000 - i)) for i, n in enumerate(codes, 1)]
                for i, n in enumerate(codes, 1):
                    d = (details_o or {}).get((k, n), detail_o(False)) if s == "O" else {}
                    lignes.append(dict(base, notation=n, score=sc[i - 1], rang=i, details=d))
            self.systemes[s] = self._jsonl("%s.jsonl" % s, lignes)
            self._jsonl("%s.textes.jsonl" % s, compagnon)
        self.c5 = os.path.join(self.racine, "c5")
        reference, cles, feuilles = {}, {}, {"fr": [], "en": []}
        for i, (k, j) in enumerate(sorted((c5 or {}).items())):
            ident = "j%04d" % i
            reference[ident] = {"reponse": j[0], "specificite": j[1]}
            cles[ident] = {"langue": k[0], "fiche": k[1], "type_de_texte": k[2], "notation": k[3]}
            texte = (textes_c5_modifies or {}).get(k[:3], texte_factice(k[:3]))
            feuilles[k[0]].append({"id": ident, "notation": k[3], "texte": texte})
        self._json("c5/reference.json", reference)
        self._json("c5/echantillon/cle.json", cles)
        self._json("c5/echantillon/reemplois.json",
                   [{"langue": k[0], "fiche": k[1], "type_de_texte": k[2], "notation": k[3], "reponse": j[0],
                     "specificite": j[1]} for k, j in sorted((c5_1412 or {}).items())])
        for lg in ("fr", "en"):
            self._json("c5/feuilles/%s.json" % lg, {"elements": feuilles[lg]})
        self._json("c5/etats/E0/textes_exclus_1412.json",
                   [{"langue": k[0], "fiche": k[1], "type_de_texte": k[2]} for k in exclus_1412])

    def _texte(self, rel, contenu):
        chemin = os.path.join(self.racine, rel)
        os.makedirs(os.path.dirname(chemin), exist_ok=True)
        with open(chemin, "w", encoding="utf-8", newline="\n") as f:
            f.write(contenu)
        return chemin

    def _json(self, rel, objet):
        return self._texte(rel, json.dumps(objet, ensure_ascii=False))

    def _jsonl(self, rel, lignes):
        return self._texte(rel, "".join(json.dumps(o, ensure_ascii=False) + "\n" for o in lignes))

    def construire(self, nom="sortie", **options):
        sortie = os.path.join(self.racine, nom)
        rapport = pool.construire(self.systemes, self.corpus, self.univers, self.univers_k, self.c5, self.iconclass,
                                  sortie, **options)
        return Sortie(sortie, rapport)


class Sortie:
    def __init__(self, dossier, rapport):
        self.dossier, self.rapport = dossier, rapport

    def chemin(self, rel):
        return os.path.join(self.dossier, rel)

    def jsonl(self, rel):
        with open(self.chemin(rel), encoding="utf-8") as f:
            return [json.loads(l) for l in f if l.strip()]

    def pool(self):
        return {(c["langue"], c["fiche"], c["type_de_texte"], c["notation"]): c for c in self.jsonl("pool.jsonl")}

    def feuilles(self):
        d = self.chemin("feuilles")
        return [t for f in sorted(os.listdir(d)) if f.endswith(".jsonl") for t in self.jsonl("feuilles/" + f)]

    def fichiers_des_feuilles(self):
        res = {}
        d = self.chemin("feuilles")
        for f in sorted(os.listdir(d)):
            with open(os.path.join(d, f), "rb") as h:
                res[f] = h.read()
        return res

    def retenus(self):
        return [(t["langue"], t["fiche"], t["type_de_texte"]) for t in self.rapport["textes_retenus"]]


def monde_l0(racine, fiches=("a", "b", "c"), langues=("fr", "en"), n=60, prefixe=0, **options):
    """Plusieurs textes, un seul système non vide (L0), n codes par texte : ni hybride ni vue O-c, les probabilités
    attendues se lisent directement dans le tableau du § 3.2."""
    textes = [cle(lg, f) for lg in langues for f in fiches]
    codes = [nt(prefixe * 1000 + i) for i in range(1, n + 1)]
    return Monde(racine, textes, {"L0": {k: codes for k in textes}}, **options)


# ====================================================================== § 3.2 probabilités d'inclusion
@pytest.mark.parametrize("rang,attendu", [
    (1, Fraction(1)), (10, Fraction(1)),
    (11, Fraction(1, 5)), (50, Fraction(1, 5)),
    (51, Fraction(1, 20)), (200, Fraction(1, 20)),
    (201, Fraction(1, 100)), (10 ** 6, Fraction(1, 100)),
])
def test_probabilite_par_bande_de_rangs(rang, attendu):
    assert pool.probabilite_rang(rang) == attendu


@pytest.mark.parametrize("rang", [0, -1])
def test_rang_inferieur_a_un_refuse(rang):
    with pytest.raises(pool.Erreur):
        pool.probabilite_rang(rang)


@pytest.mark.parametrize("rangs,attendu", [
    # 1 - 0,8 x 0,95 = 0,24
    ({"L0": 11, "L1a": 51}, Fraction(6, 25)),
    # 1 - 0,8 x 0,95 x 0,99 = 0,2476
    ({"L0": 11, "L1a": 51, "L1b": 201}, Fraction(619, 2500)),
    # 1 - 0,8^3 = 0,488
    ({"L0": 30, "L1a": 30, "L1b": 30}, Fraction(61, 125)),
    # limite : un rang <= 10 quelque part donne 1
    ({"L0": 10, "L1a": 500}, Fraction(1)),
])
def test_probabilite_d_union_calculee_a_la_main(rangs, attendu):
    """§ 3.2 : un couple proposé par plusieurs systèmes est jugé une fois, probabilité = 1 - prod(1 - p_s). L0, L1a
    et L1b seuls, U-K vide et O vide : aucun hybride, l'union n'est pas ambiguë."""
    commun = nt(1)
    listes = {}
    for s, r in rangs.items():
        codes = [nt(1000 * (ord(s[-1]) + 1) + i) for i in range(r - 1)] + [commun]
        listes[s] = liste(codes)
    couple = couple_quand_tire(listes, set(), commun)
    assert couple["probabilite"] == attendu
    assert couple["rangs"] == rangs
    tous = pool.pool_du_texte(("fr", "x", "positif"), listes, set(), GRAINE)
    assert len([c for c in tous if c["notation"] == commun]) <= 1


def test_rangs_un_a_dix_toujours_inclus_et_onze_non():
    """§ 3.2 positif (rangs 1 à 10) et négatif (rang 11 : ni certain, ni exclu)."""
    listes = {"L0": liste([nt(i) for i in range(1, 12)])}
    presents_11 = 0
    for i in range(400):
        r = tirages(listes, set(), ("en", str(i), "positif"), GRAINE + i)
        assert {nt(j) for j in range(1, 11)} <= set(r)
        presents_11 += nt(11) in r
    assert 0 < presents_11 < 400
    proche(presents_11 / 400, 0.2, 400)


def test_frequence_empirique_par_bande():
    """§ 3.2 : la fréquence d'inclusion observée suit le tableau, sur 600 textes à graine variable."""
    listes = {"L0": liste([nt(i) for i in range(1, 261)])}
    bandes = {"11-50": (11, 50, 0.2), "51-200": (51, 200, 0.05), "201+": (201, 260, 0.01)}
    comptes = dict.fromkeys(bandes, 0)
    n_textes = 600
    for t in range(n_textes):
        r = tirages(listes, set(), ("fr", "f%d" % t, "positif"), GRAINE)
        assert sum(nt(i) in r for i in range(1, 11)) == 10
        for nom, (a, b, _) in bandes.items():
            comptes[nom] += sum(nt(i) in r for i in range(a, b + 1))
    for nom, (a, b, p) in bandes.items():
        proche(comptes[nom] / (n_textes * (b - a + 1)), p, n_textes * (b - a + 1))


def test_tirages_independants_par_systeme():
    """§ 3.2 « les tirages par système étant indépendants » : rang 11 dans L0 et dans L1a, inclusion 0,36 (et non
    0,2 d'un tirage partagé), les deux à la fois 0,04."""
    codes = [nt(i) for i in range(1, 12)]
    listes = {"L0": liste(codes), "L1a": liste(codes)}
    n, inclus, deux = 8000, 0, 0
    for t in range(n):
        r = tirages(listes, set(), ("fr", "i%d" % t, "positif"), GRAINE)
        if nt(11) in r:
            inclus += 1
            assert r[nt(11)]["probabilite"] == Fraction(9, 25)
            deux += sorted(r[nt(11)]["tire_par"]) == ["L0", "L1a"]
    proche(inclus / n, 0.36, n)
    proche(deux / n, 0.04, n)


@pytest.mark.parametrize("a,b", [
    ((("fr", "f%d", "positif"), 11), (("fr", "f%d", "positif"), 12)),     # deux couples d'un même texte
    ((("fr", "f%d", "positif"), 11), (("fr", "f%d", "negatif"), 11)),     # limite : même fiche, autre type
    ((("fr", "f%d", "positif"), 11), (("en", "f%d", "positif"), 11)),     # même fiche, autre langue
])
def test_tirages_independants_entre_couples_et_entre_textes(a, b):
    """§ 3.2 et § 10 : la probabilité d'un couple est la sienne ; l'identité d'un texte est (langue, fiche, type)."""
    listes = {"L0": liste([nt(i) for i in range(1, 13)])}
    n, joint = 8000, 0
    for t in range(n):
        ra = tirages(listes, set(), (a[0][0], a[0][1] % t, a[0][2]), GRAINE)
        rb = tirages(listes, set(), (b[0][0], b[0][1] % t, b[0][2]), GRAINE)
        joint += (nt(a[1]) in ra) and (nt(b[1]) in rb)
    proche(joint / n, 0.04, n)


def test_probabilite_enregistree_egale_a_la_frequence_avec_hybrides():
    """§ 3.2 : la probabilité enregistrée est celle qui pondère l'estimateur ; elle doit être la probabilité réelle
    d'inclusion, quelle que soit la liste des systèmes mis en commun (hybrides compris ou non)."""
    codes = [nt(i) for i in range(1, 121)]
    listes = {"L1b": liste(codes), "O": liste(list(reversed(codes)))}
    listes.update({s: v for s, v in pool.hybrides_du_texte(("fr", "h", "positif"), listes["L1b"], listes["O"],
                                                           set(codes[::2]), {h: "v" for h in ("H1", "H2", "H3")}
                                                           ).items()})
    n = 2000
    compte, proba = dict.fromkeys(codes, 0), {}
    for g in range(n):
        for nom, c in tirages(listes, set(codes[::2]), ("fr", "h", "positif"), GRAINE + g).items():
            compte[nom] += 1
            assert proba.setdefault(nom, c["probabilite"]) == c["probabilite"], "la probabilité dépend de la graine"
    ecarts = [(compte[c] / n - float(proba[c])) for c in proba]
    for c, p in proba.items():
        assert abs(compte[c] / n - float(p)) <= 5 * ecart_type(float(p), n) + 1e-12, (c, compte[c] / n, p, GRAINE)
    assert abs(statistics.mean(ecarts)) < 0.01


def test_graine_publique_par_defaut():
    """§ 1.1 et § 3.2 : graine 20261220 ; une autre graine donne un autre tirage (cas négatif)."""
    listes = {"L0": liste([nt(i) for i in range(1, 301)])}
    k = ("fr", "g", "positif")
    defaut = pool.pool_du_texte(k, listes, set())
    assert defaut == pool.pool_du_texte(k, listes, set(), 20261220)
    assert defaut != pool.pool_du_texte(k, listes, set(), 20261221)
    args = pool.lire_args(["--c5", "c", "--sortie", "s"])
    assert (args.graine, args.plafond, args.textes_par_langue) == (20261220, 4000, 10)


def test_tirage_reproductible_entre_processus():
    """§ 8 : mêmes entrées, même graine, même tirage, dans un autre processus (hachage de Python différent)."""
    script = ("import sys; sys.path.insert(0, sys.argv[1]); import pool\n"
              "l = {'L0': [{'notation': '9Z%05d' % i, 'score': -i, 'rang': i, 'details': {}} for i in range(1, 301)]}\n"
              "print([c['notation'] for c in pool.pool_du_texte(('fr', 'r', 'positif'), l, set(), 20261220)])\n")
    sorties = {subprocess.run([sys.executable, "-c", script, CODE], capture_output=True, text=True, check=True,
                              env=dict(os.environ, PYTHONHASHSEED=h)).stdout for h in ("1", "2")}
    assert len(sorties) == 1


# ====================================================================== § 2.1 et § 3.2 vue O-c
def _listes_o(vue, niveau=None):
    codes = [nt(i) for i in range(1, 301)]
    return {"O": liste(codes, {nt(300): detail_o(vue, niveau)})}


def test_vue_o_c_toujours_incluse():
    """Positif : « toute la vue O-c » avec probabilité 1, même au rang 300."""
    listes = _listes_o(True)
    for t in range(200):
        r = tirages(listes, set(), ("fr", "v%d" % t, "positif"), GRAINE)
        assert nt(300) in r and r[nt(300)]["probabilite"] == 1 and r[nt(300)]["o_c"] is True


def test_hors_vue_o_c_au_rang_300_reste_tire():
    """Négatif : sans appui lexical direct, le rang 300 n'est pas certain."""
    listes = _listes_o(False)
    presents = sum(nt(300) in tirages(listes, set(), ("fr", "v%d" % t, "positif"), GRAINE) for t in range(500))
    assert presents < 100
    c = couple_quand_tire(listes, set(), nt(300))
    assert c["probabilite"] == Fraction(1, 100) and c["o_c"] is False


def test_vue_o_c_code_exploitable_de_niveau_un():
    """Limite (§ 2.1) : un code exploitable (niveau 1) qui a l'appui lexical direct appartient à la vue (c)."""
    listes = _listes_o(True, niveau=1)
    r = tirages(listes, set(), ("fr", "w", "positif"), GRAINE)
    assert r[nt(300)]["probabilite"] == 1


# ====================================================================== § 2.7 hybrides
def _hybrides(l1b, o, univers_k):
    return pool.hybrides_du_texte(("fr", "h", "positif"), l1b, o, univers_k,
                                  {h: "v+000000000000" for h in ("H1", "H2", "H3")})


def _codes(lignes):
    return [x["notation"] for x in lignes]


def test_hybrides_valeurs_a_la_main():
    """§ 2.7 : L1b = a b c d e ; O-tout conclut e c a f ; U-K = {a, b, d, e, f}.
    H1 = L1b ∩ O-tout = a c e ; H3 = L1b ∩ U-K = a b d e ; H2 = les codes de O-tout ordonnés par le score de L1b,
    soit a c e (ordre de L1b), et f qui n'a pas de score L1b."""
    a, b, c, d, e, f = (nt(i) for i in range(1, 7))
    r = _hybrides(liste([a, b, c, d, e]), liste([e, c, a, f]), {a, b, d, e, f})
    assert _codes(r["H1"]) == [a, c, e]
    assert [x["rang"] for x in r["H1"]] == [1, 2, 3]
    assert _codes(r["H3"]) == [a, b, d, e]
    assert set(_codes(r["H2"])) == {a, c, e, f} and len(r["H2"]) == 4
    assert [n for n in _codes(r["H2"]) if n != f] == [a, c, e]


def test_hybrides_negatif_le_noyau_filtre_h1_mais_pas_h3():
    """Négatif : un code non conclu n'entre ni dans H1 ni dans H2 ; hors U-K, pas dans H3 même s'il est conclu."""
    a, b = nt(1), nt(2)
    r = _hybrides(liste([a, b]), liste([b]), {a})
    assert _codes(r["H1"]) == [b] and _codes(r["H2"]) == [b] and _codes(r["H3"]) == [a]


@pytest.mark.parametrize("l1b,o,uk,attendu", [
    ([1, 2], [], [1], {"H1": [], "H2": [], "H3": [1]}),
    ([], [1, 2], [1], {"H1": [], "H2": [1, 2], "H3": []}),
    ([1, 2], [2], [], {"H1": [2], "H2": [2], "H3": []}),
])
def test_hybrides_cas_limites(l1b, o, uk, attendu):
    r = _hybrides(liste([nt(i) for i in l1b]), liste([nt(i) for i in o]), {nt(i) for i in uk})
    for h, codes in attendu.items():
        assert set(_codes(r[h])) == {nt(i) for i in codes} and len(r[h]) == len(codes), h


def test_hybrides_propriete_generale():
    """§ 2.7 et FORMAT_SORTIE (rang par score décroissant, égalités par la notation), sur 300 listes aléatoires avec
    égalités de score."""
    alea = random.Random(GRAINE)
    for essai in range(300):
        univers = [nt(i) for i in range(1, 41)]
        l1b = sorted(((float(alea.randint(1, 6)), n) for n in alea.sample(univers, alea.randint(0, 25))),
                     key=lambda x: (-x[0], x[1]))
        l1b = [{"notation": n, "score": s, "rang": i, "details": {}} for i, (s, n) in enumerate(l1b, 1)]
        o = liste(alea.sample(univers, alea.randint(0, 25)))
        uk = set(alea.sample(univers, alea.randint(0, 40)))
        r = _hybrides(l1b, o, uk)
        ctx = "essai %d, CONFORMITE_GRAINE=%d" % (essai, GRAINE)
        conclus, ordre_l1b = set(_codes(o)), _codes(l1b)
        assert _codes(r["H1"]) == [n for n in ordre_l1b if n in conclus], ctx
        assert _codes(r["H3"]) == [n for n in ordre_l1b if n in uk], ctx
        assert sorted(_codes(r["H2"])) == sorted(conclus), ctx
        assert [n for n in _codes(r["H2"]) if n in set(ordre_l1b)] == [n for n in ordre_l1b if n in conclus], ctx
        score_l1b = {x["notation"]: x["score"] for x in l1b}
        for h in ("H1", "H2", "H3"):
            lignes = r[h]
            assert [x["rang"] for x in lignes] == list(range(1, len(lignes) + 1)), ctx
            for x, y in zip(lignes, lignes[1:]):
                assert x["score"] > y["score"] or (x["score"] == y["score"] and x["notation"] < y["notation"]), ctx
            assert all(x["score"] == score_l1b[x["notation"]] for x in lignes if x["notation"] in score_l1b), ctx


def test_hybrides_ecrits_sur_tout_l_ensemble_commun(tmp_path):
    """§ 1.2 et § 2.7 : les hybrides portent sur l'ensemble commun, au-delà des seuls textes annotés, et sur aucun
    texte exclu. FORMAT_SORTIE : fichier trié par texte puis rang, compagnon avec les comptes."""
    textes = [cle("fr", f) for f in ("a", "b", "c", "d")]
    codes = [nt(1), nt(2), nt(3)]
    listes = {"L1b": {k: codes for k in textes}, "O": {k: [nt(3), nt(1)] for k in textes}}
    s = Monde(tmp_path, textes, listes, univers_k=[nt(1), nt(2)],
              etats={"L0": {textes[3]: "erreur"}}).construire(par_langue=1)
    for h, attendu in (("H1", [nt(1), nt(3)]), ("H2", [nt(1), nt(3)]), ("H3", [nt(1), nt(2)])):
        lignes = s.jsonl("hybrides/%s.jsonl" % h)
        assert [(l["fiche"], l["notation"], l["rang"]) for l in lignes] == [
            (f, n, i) for f in ("a", "b", "c") for i, n in enumerate(attendu, 1)], h
        assert all(l["systeme"] == h for l in lignes)
        comp = s.jsonl("hybrides/%s.textes.jsonl" % h)
        assert [(c["fiche"], c["etat"], c["nombre_couples"]) for c in comp] == [(f, "complet", 2) for f in "abc"]


# ====================================================================== § 1.2 ensemble commun ; univers
@pytest.mark.parametrize("systeme", SOURCES)
@pytest.mark.parametrize("etat", ["interrompu", "erreur", "absent"])
def test_texte_incomplet_dans_un_systeme_exclu_et_compte(tmp_path, systeme, etat):
    textes = [cle("fr", "a"), cle("fr", "b")]
    s = Monde(tmp_path, textes, {"L0": {k: [nt(1)] for k in textes}},
              etats={systeme: {textes[1]: etat}}).construire()
    assert s.retenus() == [textes[0]]
    assert [(e["langue"], e["fiche"], e["type_de_texte"]) for e in s.rapport["textes_exclus"]] == [textes[1]]
    assert {k[:3] for k in s.pool()} == {textes[0]}
    assert [t["texte"] for t in s.feuilles()] == [texte_factice(textes[0])]


def test_tous_complets_aucune_exclusion_et_texte_null_non_compte(tmp_path):
    """Positif et limite : un type de texte null n'est pas un texte (FORMAT_SORTIE), il n'est pas « exclu »."""
    textes = [cle("fr", "a", "positif"), cle("fr", "a", "negatif"), cle("en", "a", "indetermine")]
    s = Monde(tmp_path, textes, {"L0": {k: [nt(1)] for k in textes}}).construire()
    assert sorted(s.retenus()) == sorted(textes) and s.rapport["textes_exclus"] == []


def test_aucun_texte_commun_est_une_erreur_et_non_un_pool_vide_silencieux(tmp_path):
    textes = [cle("fr", "a")]
    m = Monde(tmp_path, textes, {"L0": {textes[0]: [nt(1)]}}, etats={"O": {textes[0]: "erreur"}})
    with pytest.raises(pool.Erreur):
        m.construire()


def test_notation_hors_univers_tout_signalee(tmp_path):
    """§ 2.7 et FORMAT_SORTIE : une notation hors univers émise par un système est une erreur signalée."""
    k = cle("fr", "a")
    m = Monde(tmp_path, [k], {"L0": {k: [nt(1), nt(2)]}}, univers=[nt(1)])
    with pytest.raises(pool.Erreur):
        m.construire()


# ====================================================================== § 3.2 textes annotés et plafond
def test_pilote_dix_textes_par_langue(tmp_path):
    """§ 3.2 : pilote de 10 textes par langue ; moins disponibles (limite) : tous, sans erreur."""
    textes = [cle("fr", "f%02d" % i) for i in range(14)] + [cle("en", "e%02d" % i) for i in range(4)]
    s = Monde(tmp_path, textes, {"L0": {k: [nt(1)] for k in textes}}).construire()
    r = s.retenus()
    assert sum(k[0] == "fr" for k in r) == 10 and sum(k[0] == "en" for k in r) == 4
    assert len(set(r)) == 14


def _nouveaux(sortie):
    return sum(not c["reemploi"] for c in sortie.pool().values())


def test_plafond_retire_des_textes_jamais_des_profondeurs(tmp_path):
    """§ 3.2 : sous un plafond, chaque texte gardé a exactement le même pool que sans plafond. Le plafond porte sur la
    taille attendue (README, lot 5) : 120 codes, 10 + 40 x 0,2 + 70 x 0,05 = 21,5 par texte ; plafond 100 : part 50,
    2 textes par langue (86 attendus) ; plafond 50 : part 25, 1 texte par langue (43 attendus)."""
    m = monde_l0(tmp_path, fiches=("a", "b", "c", "d"), n=120)
    libre = m.construire("libre")
    assert len(libre.retenus()) == 8 and libre.rapport["textes_retires_par_le_plafond"] == []
    assert libre.rapport["taille_attendue"]["total"] == 8 * 21.5
    for plafond, n_textes in ((100, 4), (50, 2)):
        s = m.construire("p%d" % plafond, plafond=plafond)
        gardes = set(s.retenus())
        assert len(gardes) == n_textes and gardes < set(libre.retenus())
        assert s.rapport["taille_attendue"]["total"] == n_textes * 21.5 <= plafond
        assert s.rapport["taille_realisee"]["total"] == _nouveaux(s)
        assert s.pool() == {k: v for k, v in libre.pool().items() if k[:3] in gardes}
        assert len(s.rapport["textes_retires_par_le_plafond"]) == 8 - n_textes


def test_plafond_exactement_atteint_et_un_de_moins(tmp_path):
    """Limite (§ 3.2, plafond sur la taille attendue) : 30 codes, 10 + 20 x 0,2 = 14 attendus par texte, 6 textes,
    84. Plafond 84 (part 42 = 3 x 14) : rien n'est retiré ; 83 (part 41,5) : un texte retiré par langue, 56 attendus."""
    m = monde_l0(tmp_path, n=30)
    exact = m.construire("exact", plafond=84)
    assert len(exact.retenus()) == 6 and exact.rapport["textes_retires_par_le_plafond"] == []
    assert exact.rapport["taille_attendue"] == {"total": 84.0, "par_langue": {"en": 42.0, "fr": 42.0}}
    moins = m.construire("moins", plafond=83)
    assert len(moins.retenus()) == 4 and len(moins.rapport["textes_retires_par_le_plafond"]) == 2
    assert set(moins.retenus()) < set(exact.retenus())
    assert moins.rapport["taille_attendue"]["total"] == 56.0
    for s in (exact, moins):
        assert s.rapport["taille_realisee"]["total"] == _nouveaux(s)


def test_taille_realisee_au_dessus_du_plafond_aucun_retrait_apres_tirage(tmp_path):
    """§ 3.2 (README, lot 5) : le nombre de textes ne dépend que de la taille attendue ; la taille réalisée peut
    dépasser le plafond par le hasard, rien n'est retiré après le tirage. Sur 30 graines, plafond 84 (6 textes de 14
    attendus) : toujours 6 textes, et la réalisée dépasse 84 au moins une fois et reste dessous au moins une fois."""
    m = monde_l0(tmp_path, n=30)
    realisees = []
    for i in range(30):
        s = m.construire("g%d" % i, plafond=84, graine=GRAINE + i)
        ctx = "graine %d, CONFORMITE_GRAINE=%d" % (GRAINE + i, GRAINE)
        assert len(s.retenus()) == 6 and s.rapport["taille_attendue"]["total"] == 84.0, ctx
        assert s.rapport["taille_realisee"]["total"] == _nouveaux(s), ctx
        realisees.append(_nouveaux(s))
    assert min(realisees) <= 84 < max(realisees), (realisees, GRAINE)


def test_plafond_nombre_fixe_sans_regarder_les_textes_tires():
    """§ 3.2 (README, lot 5) : k_L = partie entière de part_L / moyenne des tailles attendues de L, puis les k_L premiers
    de l'ordre tiré, quelle que soit leur taille. Positif : tout tient ; les tirés dépassent le plafond : gardés ;
    limite : part égale à la moyenne (un texte), juste dessous (erreur)."""
    textes = [cle("fr", f) for f in "abcd"]
    ordre, retires = pool.selectionner_textes(textes, lambda k: Fraction(1), plafond=4, graine=GRAINE)
    assert sorted(ordre) == textes and retires == []
    tailles = {ordre[0]: Fraction(100), ordre[1]: Fraction(10), ordre[2]: Fraction(5), ordre[3]: Fraction(5)}  # moy. 30
    retenus, retires = pool.selectionner_textes(textes, tailles.__getitem__, plafond=60, graine=GRAINE)
    assert retenus == ordre[:2] and retires == ordre[2:], GRAINE           # 110 attendus, au-dessus du plafond
    assert pool.selectionner_textes(textes, tailles.__getitem__, plafond=30, graine=GRAINE)[0] == ordre[:1]
    with pytest.raises(pool.Erreur, match="aucun texte"):
        pool.selectionner_textes(textes, tailles.__getitem__, plafond=29, graine=GRAINE)


def test_plafond_ne_compte_que_les_nouveaux_couples(tmp_path):
    """§ 3.2 « 4 000 nouveaux couples » : les réemplois de c5 ne consomment pas le plafond."""
    textes = [cle("fr", "a"), cle("fr", "b")]
    codes = [nt(i) for i in range(1, 6)]
    juges = {k + (n,): ("fausse", None) for k in textes for n in codes[:4]}
    s = Monde(tmp_path, textes, {"L0": {k: codes for k in textes}}, c5=juges).construire(plafond=2)
    assert sorted(s.retenus()) == textes
    assert len(s.pool()) == 10 and _nouveaux(s) == 2


def test_nombre_de_textes_fixe_avant_le_tirage(tmp_path):
    """§ 3.2 : « au-delà, le nombre de textes est réduit AVANT le tirage ». Deux mondes de même structure (mêmes
    textes, mêmes graine, plafond, nombre de codes et rangs), qui ne diffèrent que par les noms des notations, donc
    par l'issue des tirages aux rangs > 10, doivent garder les mêmes textes."""
    retenus = []
    for prefixe in range(8):
        m = monde_l0(tmp_path / str(prefixe), fiches=("a", "b", "c", "d"), langues=("fr",), n=200, prefixe=prefixe)
        # taille attendue d'un pool : 10 + 40 x 0,2 + 150 x 0,05 = 25,5 ; trois textes : 76,5, sous le plafond 77
        retenus.append(tuple(m.construire(plafond=77).retenus()))
        assert len(retenus[-1]) == 3
    assert len(set(retenus)) == 1, "textes gardés selon l'issue du tirage : %s" % sorted({len(r) for r in retenus})


# ====================================================================== stabilité à l'ajout d'un texte
def test_ajout_de_textes_ne_change_pas_le_tirage_des_autres(tmp_path):
    codes = [nt(i) for i in range(1, 201)]
    avant_textes = [cle("fr", "b"), cle("fr", "d"), cle("en", "b")]
    apres_textes = [cle("fr", "a"), cle("fr", "c"), cle("en", "a")] + avant_textes
    avant = Monde(tmp_path / "avant", avant_textes, {"L0": {k: codes for k in avant_textes}}).construire()
    apres = Monde(tmp_path / "apres", apres_textes, {"L0": {k: codes for k in apres_textes}}).construire()
    attendu = avant.pool()
    obtenu = {k: v for k, v in apres.pool().items() if k[:3] in set(avant_textes)}
    assert set(obtenu) == set(attendu)
    assert obtenu == attendu          # probabilités, rangs et identifiants compris
    par_texte = {t["texte"]: t for t in apres.feuilles()}
    for t in avant.feuilles():
        assert par_texte[t["texte"]] == t       # ordre des couples et identifiants inchangés


# ====================================================================== § 3.1 et § 3.2 réemploi de c5
def test_couple_juge_en_c5_reemploye_et_absent_des_feuilles(tmp_path):
    textes = [cle("fr", "a"), cle("en", "a")]
    codes = [nt(1), nt(2), nt(3)]
    s = Monde(tmp_path, textes, {"L0": {k: codes for k in textes}},
              c5={cle("fr", "a") + (nt(1),): ("juste", "trop_generale")},
              c5_1412={cle("en", "a") + (nt(2),): ("indecidable", None)}).construire()
    p = s.pool()
    attendus = {cle("fr", "a") + (nt(1),): ("juste", "trop_generale"),
                cle("en", "a") + (nt(2),): ("indecidable", None)}
    for k, c in p.items():
        assert c["reemploi"] == (k in attendus), k
        if k in attendus:
            assert (c["jugement"]["reponse"], c["jugement"]["specificite"]) == attendus[k]
        else:
            assert c["jugement"] is None
    vus = {(t["texte"], c["notation"]) for t in s.feuilles() for c in t["couples"]}
    assert vus == {(texte_factice(k[:3]), k[3]) for k in p if k not in attendus}
    cles = {(c["langue"], c["fiche"], c["type_de_texte"], c["notation"]) for c in s.jsonl("cle/cle.jsonl")}
    assert cles == set(p) - set(attendus)


def test_reemploi_exige_la_meme_identite(tmp_path):
    """Négatif (§ 3.1, § 10) : autre type de texte, autre langue ou autre fiche : pas de réemploi."""
    textes = [cle("fr", "a", "positif"), cle("fr", "a", "negatif"), cle("en", "a", "positif"), cle("fr", "b")]
    s = Monde(tmp_path, textes, {"L0": {k: [nt(1)] for k in textes}},
              c5={cle("fr", "a", "positif") + (nt(1),): ("juste", "adequate")}).construire()
    assert {k for k, c in s.pool().items() if c["reemploi"]} == {cle("fr", "a", "positif") + (nt(1),)}


def test_jugement_c5_d_un_autre_texte_jamais_reemploye(tmp_path):
    """§ 3.1 « même texte » : si le texte jugé en c5 n'est pas celui du corpus, pas de réemploi silencieux."""
    k = cle("fr", "a")
    m = Monde(tmp_path, [k], {"L0": {k: [nt(1)]}}, c5={k + (nt(1),): ("juste", "adequate")},
              textes_c5_modifies={k: "Un autre texte factice."})
    try:
        s = m.construire()
    except pool.Erreur:
        return
    assert not s.pool()[k + (nt(1),)]["reemploi"]


def test_reemploi_ne_change_ni_le_tirage_ni_les_probabilites(tmp_path):
    """§ 3.2 : un jugement c5 ne force ni n'ajoute aucun couple (la probabilité d'inclusion resterait fausse)."""
    textes = [cle("fr", "a")]
    codes = [nt(i) for i in range(1, 301)]
    juges = {textes[0] + (nt(i),): ("fausse", None) for i in range(1, 301, 3)}
    juges[textes[0] + (nt(900),)] = ("juste", "adequate")          # limite : proposé par aucun système
    sans = Monde(tmp_path / "s", textes, {"L0": {textes[0]: codes}}).construire()
    avec = Monde(tmp_path / "a", textes, {"L0": {textes[0]: codes}}, c5=juges).construire()
    assert {k: c["probabilite_fraction"] for k, c in avec.pool().items()} == \
           {k: c["probabilite_fraction"] for k, c in sans.pool().items()}


def test_texte_entierement_reemploye_absent_des_feuilles(tmp_path):
    """Limite."""
    textes = [cle("fr", "a"), cle("fr", "b")]
    codes = [nt(1), nt(2)]
    s = Monde(tmp_path, textes, {"L0": {k: codes for k in textes}},
              c5={textes[0] + (n,): ("fausse", None) for n in codes}).construire()
    assert [t["texte"] for t in s.feuilles() if t["couples"]] == [texte_factice(textes[1])]
    assert len(s.pool()) == 4


# ====================================================================== § 3.4 feuilles aveugles et clé
CLES_INTERDITES = {"systeme", "systemes", "rang", "rangs", "rangs_u_k", "score", "scores", "probabilite",
                   "probabilite_fraction", "tire_par", "o_c", "niveau", "statut", "version", "details", "reemploi",
                   "jugement", "nombre_systemes"}


def _parcourir(o):
    if isinstance(o, dict):
        for k, v in o.items():
            yield ("cle", k)
            yield from _parcourir(v)
    elif isinstance(o, list):
        for v in o:
            yield from _parcourir(v)
    else:
        yield ("valeur", o)


def _monde_melange(racine):
    """Des couples proposés par un, deux, trois ou quatre systèmes, avec vue O-c, hybrides et rangs profonds."""
    textes = [cle("fr", "a"), cle("fr", "a", "negatif"), cle("en", "b")]
    codes = [nt(i) for i in range(1, 81)]
    listes = {"O": {k: codes[5:70] for k in textes}, "L0": {k: codes[:30] for k in textes},
              "L1a": {k: codes[20:] for k in textes}, "L1b": {k: list(reversed(codes[:60])) for k in textes}}
    details = {(k, nt(40)): detail_o(True) for k in textes}
    return Monde(racine, textes, listes, univers_k=codes[::2], details_o=details)


def test_feuilles_sans_systeme_rang_score_ni_nombre_de_systemes(tmp_path):
    s = _monde_melange(tmp_path).construire()
    feuilles = s.feuilles()
    assert sum(len(t["couples"]) for t in feuilles) > 30
    for genre, v in _parcourir(feuilles):
        if genre == "cle":
            assert v not in CLES_INTERDITES, v
        else:
            assert v is None or isinstance(v, str), "valeur non textuelle dans une feuille : %r" % (v,)
            assert v is None or not NOMS_DE_SYSTEMES.search(v), v
    for nom, octets in s.fichiers_des_feuilles().items():
        assert re.fullmatch(r"feuille_(fr|en)\.jsonl|CONSIGNE\.txt", nom), nom
        if nom.endswith(".jsonl"):
            assert not NOMS_DE_SYSTEMES.search(octets.decode("utf-8"))


def test_feuilles_identiques_quels_que_soient_systemes_rangs_et_scores(tmp_path):
    """§ 3.4, non-interférence : mêmes couples (tous de probabilité 1), proposés par des systèmes, en des rangs, avec
    des scores et en nombre différents : les feuilles sont identiques à l'octet."""
    textes = [cle("fr", "a"), cle("en", "b")]
    codes = [nt(i) for i in range(1, 9)]
    a = Monde(tmp_path / "a", textes, {s: {k: codes for k in textes} for s in SOURCES}, univers_k=codes,
              details_o={(k, n): detail_o(True) for k in textes for n in codes})
    b = Monde(tmp_path / "b", textes,
              {"L0": {k: list(reversed(codes[:5])) for k in textes}, "L1a": {k: codes[5:] for k in textes}},
              scores={("L0", k, n): float(8 - i) * 7 for k in textes for i, n in enumerate(reversed(codes[:5]))})
    fa, fb = a.construire().fichiers_des_feuilles(), b.construire().fichiers_des_feuilles()
    assert fa == fb


def test_feuilles_differentes_quand_les_couples_different(tmp_path):
    """Contrôle négatif du test précédent : il n'est pas vrai par construction."""
    k = cle("fr", "a")
    a = Monde(tmp_path / "a", [k], {"L0": {k: [nt(1), nt(2)]}}).construire()
    b = Monde(tmp_path / "b", [k], {"L0": {k: [nt(1), nt(3)]}}).construire()
    assert a.fichiers_des_feuilles() != b.fichiers_des_feuilles()


def test_identifiants_opaques_et_cle_dans_un_dossier_separe(tmp_path):
    s = _monde_melange(tmp_path).construire()
    feuilles = s.feuilles()
    ids = [c["id"] for t in feuilles for c in t["couples"]]
    assert len(ids) == len(set(ids))
    assert len({t["texte_id"] for t in feuilles}) == len(feuilles) == 3
    for t in feuilles:
        assert re.fullmatch(r"[0-9a-f]{8,}", t["texte_id"])
    for i in ids:
        assert re.fullmatch(r"[0-9a-f]{8,}", i)
    assert len({len(i) for i in ids}) == 1
    cles = s.jsonl("cle/cle.jsonl")
    assert sorted(c["id"] for c in cles) == sorted(ids)
    assert not os.path.exists(s.chemin("feuilles/cle.jsonl"))
    # la clé permet le désaveuglement exact
    par_id = {c["id"]: c for c in cles}
    for t in feuilles:
        for c in t["couples"]:
            k = par_id[c["id"]]
            assert k["notation"] == c["notation"] and k["texte_id"] == t["texte_id"]
            assert texte_factice((k["langue"], k["fiche"], k["type_de_texte"])) == t["texte"]
            assert k["systemes"]


def _ordre_dans_la_feuille(libelles, graine, n):
    k = ("fr", "o", "positif")
    pools = {k: [{"notation": nt(i), "rangs": {"L0": i}, "rangs_u_k": {}, "o_c": False, "tire_par": ["L0"],
                  "probabilite": Fraction(1), "reemploi": False,
                  "id": pool.identifiant_couple(graine, k, nt(i))} for i in range(1, n + 1)]}
    feuilles, _ = pool.feuilles_et_cle([k], pools, {k: texte_factice(k)}, libelles, graine)
    return [c["notation"] for c in feuilles["fr"][0]["couples"]]


def test_ordre_des_couples_aleatoire(tmp_path):
    """§ 3.4 « l'ordre des couples d'un texte est aléatoire » : sur 1 000 graines, le couple de rang 1 occupe chacune
    des cinq places avec la fréquence 1/5 ; l'ordre ne suit ni le rang ni la notation."""
    m = monde_l0(tmp_path, fiches=("o",), langues=("fr",), n=20)
    libelles = pool.Libelles(m.iconclass, {"fr"})
    n = 1000
    places = [0] * 5
    for g in range(n):
        places[_ordre_dans_la_feuille(libelles, GRAINE + g, 5).index(nt(1))] += 1
    for p in places:
        proche(p / n, 0.2, n)
    ordre = _ordre_dans_la_feuille(libelles, GRAINE, 20)
    assert ordre != sorted(ordre) and ordre != sorted(ordre, reverse=True)
    assert ordre == _ordre_dans_la_feuille(libelles, GRAINE, 20)                 # à graine : reproductible
    assert ordre != _ordre_dans_la_feuille(libelles, GRAINE + 1, 20)


def test_identifiants_sans_correlation_avec_le_rang():
    """§ 3.4 : un identifiant ne dit pas le rang (sur 4 000 textes, id(rang 1) < id(rang 11) une fois sur deux)."""
    n = 4000
    inf = sum(pool.identifiant_couple(GRAINE, ("fr", str(t), "positif"), nt(1))
              < pool.identifiant_couple(GRAINE, ("fr", str(t), "positif"), nt(11)) for t in range(n))
    proche(inf / n, 0.5, n)


# ====================================================================== § 3.2 et § 4.1 estimateur
def _couple(i, langue, rangs, pi, reponse, specificite=None, o_c=False, rangs_u_k=None):
    return {"langue": langue, "fiche": "f", "type_de_texte": "positif", "notation": nt(i), "rangs": rangs,
            "rangs_u_k": rangs if rangs_u_k is None else rangs_u_k, "o_c": o_c, "probabilite_fraction": str(pi),
            "reemploi": False, "jugement": None, "id": "i%d" % i}, (reponse, specificite)


def _exemple():
    """Dix couples ; cinq textes annotés (3 fr, 2 en), dont un sans couple dans chaque langue."""
    lignes = [
        _couple(1, "fr", {"L0": 1, "O": 1}, Fraction(1), "juste", "adequate", o_c=True),
        _couple(2, "fr", {"L0": 2}, Fraction(1), "fausse"),
        _couple(3, "fr", {"L0": 11}, Fraction(1, 5), "juste", "trop_generale"),
        _couple(4, "fr", {"L0": 12}, Fraction(1, 5), "fausse"),
        _couple(5, "fr", {"L0": 51}, Fraction(1, 20), "juste", "adequate"),
        _couple(6, "fr", {"L0": 13}, Fraction(1, 5), "indecidable"),
        _couple(7, "en", {"L0": 3}, Fraction(1), "juste", "adequate"),
        _couple(8, "en", {"L0": 201}, Fraction(1, 100), "fausse"),
        # proposés au rang 11 par deux systèmes : probabilité d'union 9/25 dans les deux estimations
        _couple(9, "fr", {"L1a": 11, "L1b": 11}, Fraction(9, 25), "juste", "adequate"),
        _couple(10, "fr", {"L1a": 1}, Fraction(1), "fausse"),
    ]
    couples = [c for c, _ in lignes]
    jugements = {c["id"]: j for c, j in lignes}
    textes = [{"langue": "fr"}] * 3 + [{"langue": "en"}] * 2
    return estimation_pool.joindre(couples, jugements), textes


def _ligne(res, systeme, langue, seuil):
    r = [l for l in res if (l["systeme"], l["langue"], l["seuil"]) == (systeme, langue, seuil)]
    assert len(r) == 1, (systeme, langue, seuil, len(r))
    return r[0]


# (systeme, langue, seuil, couples jugés, indécidables, textes, codes estimés, justes stricts, justes larges, faux)
CAS = [
    ("L0", "globale", 10, 3, 0, 5, 3, 2, 2, 1),
    ("L0", "globale", 50, 6, 1, 5, 18, 2, 7, 6),
    ("L0", "globale", 200, 7, 1, 5, 38, 22, 27, 6),
    ("L0", "globale", 201, 8, 1, 5, 138, 22, 27, 106),
    ("L0", "fr", 200, 6, 1, 3, 37, 21, 26, 6),
    ("L0", "en", 201, 2, 0, 2, 101, 1, 1, 100),
    ("L1a", "globale", 11, 2, 0, 5, Fraction(34, 9), Fraction(25, 9), Fraction(25, 9), 1),
    ("L1b", "globale", 11, 1, 0, 5, Fraction(25, 9), Fraction(25, 9), Fraction(25, 9), 0),
    ("O", "globale", 1, 1, 0, 5, 1, 1, 1, 0),
]


@pytest.mark.parametrize("systeme,langue,seuil,couples,indec,textes,codes,stricts,larges,faux", CAS)
def test_estimateur_horvitz_thompson_a_la_main(systeme, langue, seuil, couples, indec, textes, codes, stricts,
                                               larges, faux):
    """§ 3.2 (pondération d'inclusion, ratio) et § 4.1 (`trop_generale` juste en large, faux en strict ;
    `indecidable` hors du rapport et compté ; grandeurs par 100 textes)."""
    joints, textes_annotes = _exemple()
    res = estimation_pool.estimer(joints, textes_annotes, seuils=[1, 10, 11, 50, 200, 201])
    l = _ligne(res, systeme, langue, seuil)
    assert (l["couples_juges"], l["indecidables"], l["textes"]) == (couples, indec, textes)
    assert l["codes_estimes"] == pytest.approx(float(codes))
    assert l["justes_estimes_stricts"] == pytest.approx(float(stricts))
    assert l["justes_estimes_larges"] == pytest.approx(float(larges))
    assert l["justes_stricts_pour_100_textes"] == pytest.approx(float(100 * stricts) / textes)
    assert l["justes_larges_pour_100_textes"] == pytest.approx(float(100 * larges) / textes)
    denominateur = larges + faux
    assert l["precision_large"] == pytest.approx(float(larges / Fraction(denominateur)))
    assert l["precision_stricte"] == pytest.approx(float(stricts / Fraction(denominateur)))


def test_estimateur_globale_ponderee_a_la_main():
    """Décision du lot 5 (§ 3.2, README) : « globale » pondère chaque texte annoté par textes de l'ensemble commun de
    sa langue / textes annotés de la langue. Exemple : fr 3 annotés sur 6 (poids 2), en 2 sur 8 (poids 4). L0 au rang
    201 : fr justes larges 26, stricts 21, faux 6, indécidable 5, codes 37 ; en 1, 1, 100, 0, 101.
    Globale : larges 2x26 + 4x1 = 56 ; stricts 46 ; faux 2x6 + 4x100 = 412 ; codes 478 ; textes représentés 14."""
    joints, textes = _exemple()
    res = estimation_pool.estimer(joints, textes, seuils=[201], ensemble_commun={"fr": 6, "en": 8})
    g = _ligne(res, "L0", "globale", 201)
    assert (g["textes"], g["textes_representes"], g["couples_juges"]) == (5, 14, 8)
    assert (g["justes_estimes_larges"], g["justes_estimes_stricts"], g["codes_estimes"]) == (56, 46, 478)
    assert g["indecidables_estimes"] == 10
    assert g["precision_large"] == pytest.approx(56 / 468)
    assert g["precision_stricte"] == pytest.approx(46 / 468)
    assert g["justes_larges_pour_100_textes"] == pytest.approx(400)
    # négatif : la somme sans pondération (27 larges, 106 faux) n'est pas la valeur globale, elle est à part ;
    # les lignes par langue ne sont pas pondérées
    b = _ligne(res, "L0", "globale_somme_brute", 201)
    assert (b["justes_estimes_larges"], b["textes_representes"]) == (27, 5)
    assert b["precision_large"] == pytest.approx(27 / 133)
    assert _ligne(res, "L0", "fr", 201)["justes_estimes_larges"] == 26
    assert _ligne(res, "L0", "en", 201)["codes_estimes"] == 101


@pytest.mark.parametrize("ensemble", [None, {"fr": 3, "en": 2}])
def test_estimateur_globale_poids_un(ensemble):
    """Limite : appelé sans `ensemble_commun`, ou tous les textes communs annotés, les poids valent 1."""
    joints, textes = _exemple()
    res = estimation_pool.estimer(joints, textes, seuils=[201], ensemble_commun=ensemble)
    g = _ligne(res, "L0", "globale", 201)
    assert (g["justes_estimes_larges"], g["codes_estimes"], g["textes_representes"]) == (27, 138, 5)
    assert g["precision_large"] == pytest.approx(27 / 133)


def test_estimateur_globale_ponderee_propriete_generale():
    """Décision du lot 5 : sur 200 cas aléatoires (tailles d'ensemble, textes annotés, rangs, probabilités,
    jugements), la précision globale est le ratio pondéré recalculé ici."""
    alea = random.Random(GRAINE)
    for essai in range(200):
        annotes = {lg: alea.randint(1, 5) for lg in ("fr", "en")}
        commun = {lg: n + alea.randint(0, 300) for lg, n in annotes.items()}
        joints, larges, faux = [], Fraction(0), Fraction(0)
        for i in range(alea.randint(1, 30)):
            lg = alea.choice(("fr", "en"))
            pi = alea.choice((Fraction(1), Fraction(1, 5), Fraction(1, 20), Fraction(1, 100), Fraction(9, 25)))
            reponse, sp = alea.choice((("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None),
                                       ("indecidable", None)))
            rangs = {"L0": i + 1}
            joints.append({"langue": lg, "rangs": rangs, "rangs_u_k": rangs, "o_c": False, "pi": pi,
                           "reponse": reponse, "specificite": sp})
            w = Fraction(commun[lg], annotes[lg]) / pi
            larges += w * (reponse == "juste")
            faux += w * (reponse == "fausse")
        textes = [{"langue": lg} for lg, n in annotes.items() for _ in range(n)]
        res = estimation_pool.estimer(joints, textes, seuils=[1000], ensemble_commun=commun)
        g = _ligne(res, "L0", "globale", 1000)
        ctx = "essai %d, CONFORMITE_GRAINE=%d" % (essai, GRAINE)
        assert g["justes_estimes_larges"] == pytest.approx(float(larges)), ctx
        attendu = float(larges / (larges + faux)) if larges + faux else None
        assert g["precision_large"] == (None if attendu is None else pytest.approx(attendu)), ctx


def test_estimateur_vue_o_c_est_un_point():
    joints, textes = _exemple()
    res = estimation_pool.estimer(joints, textes)
    l = _ligne(res, "O-c", "globale", None)
    assert (l["couples_juges"], l["precision_large"], l["justes_estimes_larges"]) == (1, 1.0, 1.0)
    vide = _ligne(res, "O-c", "en", None)
    assert vide["couples_juges"] == 0 and vide["precision_large"] is None and vide["precision_stricte"] is None


def test_estimateur_sans_couple_juste_ni_faux():
    """Limite : rien que des indécidables, ou aucun couple sous le seuil : précision indéfinie, et non 0 ou 1."""
    c, j = _couple(1, "fr", {"L0": 3}, Fraction(1), "indecidable")
    joints = estimation_pool.joindre([c], {c["id"]: j})
    res = estimation_pool.estimer(joints, [{"langue": "fr"}], seuils=[1, 10])
    for seuil, n in ((1, 0), (10, 1)):
        l = _ligne(res, "L0", "globale", seuil)
        assert l["indecidables"] == n and l["precision_large"] is None and l["precision_stricte"] is None
        assert l["justes_estimes_larges"] == 0


def test_estimateur_univers_u_k():
    """§ 2.7 : dans U-K, les couples hors U-K ne comptent pas ; dans U-tout, ils comptent."""
    a, ja = _couple(1, "fr", {"L0": 1}, Fraction(1), "juste", "adequate", rangs_u_k={})
    b, jb = _couple(2, "fr", {"L0": 2}, Fraction(1), "fausse", rangs_u_k={"L0": 1})
    joints = estimation_pool.joindre([a, b], {a["id"]: ja, b["id"]: jb})
    textes = [{"langue": "fr"}]
    tout = _ligne(estimation_pool.estimer(joints, textes, "u_tout", [10]), "L0", "globale", 10)
    uk = _ligne(estimation_pool.estimer(joints, textes, "u_k", [10]), "L0", "globale", 10)
    assert (tout["couples_juges"], tout["precision_large"]) == (2, 0.5)
    assert (uk["couples_juges"], uk["precision_large"]) == (1, 0.0)


def test_estimateur_sans_biais_sur_de_nombreux_tirages():
    """§ 3.2 : sur 250 graines, la moyenne des justes et des faux estimés au rang <= 200 (et au-delà) de chaque
    système vaut le compte exact de la liste complète (deux listes chevauchantes, probabilités d'union)."""
    textes = [("fr", "s%d" % i, "positif") for i in range(6)]
    l0 = [nt(i) for i in range(1, 261)]
    l1a = [nt(i) for i in range(400, 100, -1)]
    listes = {"L0": liste(l0), "L1a": liste(l1a)}

    def verite(n):
        return [("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None), ("indecidable", None)][
            int(n[2:]) % 4]

    exact = {}
    for s, codes in (("L0", l0), ("L1a", l1a)):
        for t in (50, 200, 300):
            v = [verite(n) for n in codes[:t]]
            exact[s, t] = (6 * sum(r == "juste" for r, _ in v), 6 * sum(sp == "adequate" for _, sp in v),
                           6 * sum(r == "fausse" for r, _ in v))
    mesures = {c: [] for c in exact}
    for g in range(250):
        joints = []
        for k in textes:
            for c in pool.pool_du_texte(k, listes, set(), GRAINE + g):
                r, sp = verite(c["notation"])
                joints.append({"langue": k[0], "rangs": c["rangs"], "rangs_u_k": c["rangs_u_k"], "o_c": False,
                               "reponse": r, "specificite": sp, "pi": c["probabilite"]})
        res = estimation_pool.estimer(joints, [{"langue": "fr"}] * 6, seuils=[50, 200, 300])
        for s, t in exact:
            l = _ligne(res, s, "globale", t)
            larges, p = l["justes_estimes_larges"], l["precision_large"]
            mesures[s, t].append((larges, l["justes_estimes_stricts"], larges * (1 - p) / p))
    for c, valeurs in mesures.items():
        for i, attendu in enumerate(exact[c]):
            serie = [v[i] for v in valeurs]
            marge = 5 * statistics.stdev(serie) / math.sqrt(len(serie))
            assert abs(statistics.mean(serie) - attendu) <= marge + 1e-9, (c, i, statistics.mean(serie), attendu,
                                                                           GRAINE)


@pytest.mark.parametrize("jugements", [
    {},                                                                        # couple sans jugement
    {"i1": ("juste", "adequate"), "i2": ("fausse", None)},                     # jugement sans couple
])
def test_estimateur_refuse_les_jointures_incompletes(jugements):
    c, _ = _couple(1, "fr", {"L0": 1}, Fraction(1), "juste", "adequate")
    with pytest.raises(pool.Erreur):
        estimation_pool.joindre([c], jugements)


@pytest.mark.parametrize("objet", [
    [{"id": "a", "reponse": "peut-etre", "specificite": None}],
    [{"id": "a", "reponse": "juste", "specificite": None}],
    [{"id": "a", "reponse": "fausse", "specificite": "adequate"}],
    [{"id": "a", "reponse": "fausse", "specificite": None}] * 2,
])
def test_jugements_mal_formes_refuses(tmp_path, objet):
    """§ 3.1 : `juste`, `fausse`, `indecidable`, avec la spécificité ; aucun repli."""
    f = tmp_path / "j.json"
    f.write_text(json.dumps(objet), encoding="utf-8")
    with pytest.raises(pool.Erreur):
        estimation_pool.lire_jugements([str(f)])


def test_chaine_complete_en_ligne_de_commande(tmp_path):
    """pool.py puis estimation_pool.py : la précision rendue est le ratio de Horvitz-Thompson recalculé ici à partir
    du tableau du § 3.2 (un seul système : L0), réemploi c5 compris ; un texte sans aucun code compte dans les
    grandeurs « pour 100 textes »."""
    textes = [cle("fr", "a"), cle("fr", "vide"), cle("en", "a")]
    codes = [nt(i) for i in range(1, 121)]
    listes = {"L0": {textes[0]: codes, textes[2]: codes}}
    juges = {textes[0] + (nt(1),): ("juste", "trop_generale")}
    m = Monde(tmp_path, textes, listes, c5=juges)
    sortie = str(tmp_path / "cli")
    cmd = [sys.executable, os.path.join(CODE, "pool.py"), "--c5", m.c5, "--sortie", sortie, "--textes", m.corpus,
           "--univers-tout", m.univers, "--univers-k", m.univers_k, "--iconclass", m.iconclass]
    for s in SOURCES:
        cmd += ["--" + s, m.systemes[s]]
    subprocess.run(cmd, check=True, capture_output=True)
    s = Sortie(sortie, None)

    def juger(notation):
        return [("juste", "adequate"), ("juste", "trop_generale"), ("fausse", None)][int(notation[2:]) % 3]

    reponses = [dict(zip(("id", "reponse", "specificite"), (c["id"],) + juger(c["notation"])))
                for t in s.feuilles() for c in t["couples"]]
    fj = tmp_path / "jugements.jsonl"
    fj.write_text("".join(json.dumps(r) + "\n" for r in reponses), encoding="utf-8")
    fr = tmp_path / "res.json"
    subprocess.run([sys.executable, os.path.join(CODE, "estimation_pool.py"), "--dossier", sortie, "--jugements",
                    str(fj), "--sortie", str(fr), "--seuils", "10,50,200"], check=True, capture_output=True)
    res = json.loads(fr.read_text(encoding="utf-8"))["lignes"]
    for t in (10, 50, 200):
        stricts = larges = faux = Fraction(0)
        for k, c in s.pool().items():
            rang = codes.index(k[3]) + 1
            if rang > t:
                continue
            r, sp = (juges[k] if k in juges else juger(k[3]))
            w = 1 / p_protocole(rang)
            larges += w * (r == "juste")
            stricts += w * (sp == "adequate")
            faux += w * (r == "fausse")
        l = _ligne(res, "L0", "globale", t)
        assert l["textes"] == 3
        assert l["precision_large"] == pytest.approx(float(larges / (larges + faux)))
        assert l["precision_stricte"] == pytest.approx(float(stricts / (larges + faux)))
        assert l["justes_larges_pour_100_textes"] == pytest.approx(float(100 * larges / 3))


def test_ligne_de_commande_globale_ponderee(tmp_path):
    """Décision du lot 5 : par la ligne de commande, les poids viennent de l'ensemble commun. fr : 5 textes, en : 2,
    un annoté par langue (poids 5 et 2) ; listes identiques dans une langue, tous les rangs <= 10 (probabilité 1).
    fr : 1 juste, 3 faux ; en : 2 justes (dont un trop général). Globale : larges 5x1 + 2x2 = 9, stricts 5 + 2 = 7,
    faux 15, précisions 9/24 et 7/24 ; 7 textes représentés. Somme brute : 3 larges, 3 faux, 1/2."""
    textes = [cle("fr", f) for f in "abcde"] + [cle("en", f) for f in "ab"]
    codes = {"fr": [nt(1), nt(2), nt(3), nt(4)], "en": [nt(5), nt(6)]}
    m = Monde(tmp_path, textes, {"L0": {k: codes[k[0]] for k in textes}})
    sortie = str(tmp_path / "cli")
    cmd = [sys.executable, os.path.join(CODE, "pool.py"), "--c5", m.c5, "--sortie", sortie, "--textes", m.corpus,
           "--univers-tout", m.univers, "--univers-k", m.univers_k, "--iconclass", m.iconclass,
           "--textes-par-langue", "1"]
    for s in SOURCES:
        cmd += ["--" + s, m.systemes[s]]
    subprocess.run(cmd, check=True, capture_output=True)
    verdicts = {nt(1): ("juste", "adequate"), nt(5): ("juste", "adequate"), nt(6): ("juste", "trop_generale")}
    reponses = [dict(zip(("id", "reponse", "specificite"), (c["id"],) + verdicts.get(c["notation"], ("fausse", None))))
                for t in Sortie(sortie, None).feuilles() for c in t["couples"]]
    assert len(reponses) == 6
    fj = tmp_path / "jugements.jsonl"
    fj.write_text("".join(json.dumps(r) + "\n" for r in reponses), encoding="utf-8")
    fr = tmp_path / "res.json"
    subprocess.run([sys.executable, os.path.join(CODE, "estimation_pool.py"), "--dossier", sortie, "--jugements",
                    str(fj), "--sortie", str(fr), "--seuils", "10"], check=True, capture_output=True)
    res = json.loads(fr.read_text(encoding="utf-8"))["lignes"]
    g = _ligne(res, "L0", "globale", 10)
    assert (g["textes"], g["textes_representes"], g["codes_estimes"]) == (2, 7, 24)
    assert (g["justes_estimes_larges"], g["justes_estimes_stricts"]) == (9, 7)
    assert g["precision_large"] == pytest.approx(9 / 24)
    assert g["precision_stricte"] == pytest.approx(7 / 24)
    assert g["justes_larges_pour_100_textes"] == pytest.approx(900 / 7)
    b = _ligne(res, "L0", "globale_somme_brute", 10)
    assert (b["justes_estimes_larges"], b["codes_estimes"]) == (3, 6) and b["precision_large"] == 0.5
    assert _ligne(res, "L0", "fr", 10)["precision_large"] == 0.25
    assert _ligne(res, "L0", "en", 10)["precision_large"] == 1.0


# ====================================================================== § 3.2 et § 3.5 : les hybrides dans l'union
# H1, H2, H3 sont des systèmes du pool, chacun avec sa strate (§ 3.5) : leurs tirages profonds entrent dans l'union.
HYBRIDES = ("H1", "H2", "H3")


def _rang_de(commun, rang, base):
    """Liste de `rang` codes propres (à partir de `base`) dont le dernier est `commun`."""
    return liste([nt(base + i) for i in range(rang - 1)] + [commun])


@pytest.mark.parametrize("hybride", HYBRIDES)
def test_couple_propose_par_un_seul_hybride_au_rang_30(hybride):
    """§ 3.2, positif : rang 30, probabilité 0,2, tiré par la liste de l'hybride seul, à la fréquence 0,2. Négatif : il
    n'est ni certain ni absent."""
    commun = nt(1)
    listes = {hybride: _rang_de(commun, 30, 100)}
    n, inclus = 1000, 0
    for t in range(n):
        r = tirages(listes, set(), ("fr", "h%d" % t, "positif"), GRAINE)
        if commun in r:
            inclus += 1
            assert r[commun]["probabilite"] == Fraction(1, 5)
            assert r[commun]["rangs"] == {hybride: 30} and r[commun]["tire_par"] == [hybride]
    assert 0 < inclus < n, "CONFORMITE_GRAINE=%d" % GRAINE
    proche(inclus / n, 0.2, n)


@pytest.mark.parametrize("hybride", HYBRIDES)
@pytest.mark.parametrize("rang_hybride,attendu", [
    (12, Fraction(9, 25)),        # 1 - 0,8 x 0,8
    (11, Fraction(9, 25)),        # limite : premier rang du tirage profond
    (10, Fraction(1)),            # limite : rang <= 10 dans l'hybride, couple certain
    (51, Fraction(6, 25)),        # 1 - 0,8 x 0,95
])
def test_union_de_l1b_et_d_un_hybride(hybride, rang_hybride, attendu):
    """§ 3.2 : L1b au rang 30 et l'hybride au rang donné."""
    commun = nt(1)
    listes = {"L1b": _rang_de(commun, 30, 100), hybride: _rang_de(commun, rang_hybride, 1000)}
    c = couple_quand_tire(listes, set(), commun)
    assert c["probabilite"] == attendu and c["rangs"] == {"L1b": 30, hybride: rang_hybride}


@pytest.mark.parametrize("hybride", HYBRIDES)
def test_tirage_de_l_hybride_independant_de_celui_de_l1b(hybride):
    """§ 3.2 : inclusion 0,36 (et non 0,2), tiré par les deux à la fois 0,04."""
    commun = nt(1)
    listes = {"L1b": _rang_de(commun, 30, 100), hybride: _rang_de(commun, 12, 1000)}
    n, inclus, deux = 4000, 0, 0
    for t in range(n):
        r = tirages(listes, set(), ("fr", "j%d" % t, "positif"), GRAINE)
        if commun in r:
            inclus += 1
            deux += sorted(r[commun]["tire_par"]) == sorted(["L1b", hybride])
    proche(inclus / n, 0.36, n)
    proche(deux / n, 0.04, n)


def _construire_jusqu_au_tirage(m, identite):
    """Première graine (à partir de CONFORMITE_GRAINE) dont le tirage retient le couple."""
    for i in range(60):
        s = m.construire("s%d" % i, graine=GRAINE + i)
        if identite in s.pool():
            return s
    raise AssertionError("couple jamais tiré en 60 graines (CONFORMITE_GRAINE=%d)" % GRAINE)


def _verifier_couple(s, identite, rangs, fraction):
    c = s.pool()[identite]
    assert c["rangs"] == rangs and c["probabilite_fraction"] == fraction
    assert c["probabilite"] == pytest.approx(float(Fraction(fraction)))
    cles = [x for x in s.jsonl("cle/cle.jsonl")
            if (x["langue"], x["fiche"], x["type_de_texte"], x["notation"]) == identite]
    assert len(cles) == 1 and cles[0]["rangs"] == rangs and cles[0]["probabilite_fraction"] == fraction


def test_bout_en_bout_l1b_rang_30_et_h3_rang_12(tmp_path):
    """§ 2.7 et § 3.2 : L1b a 30 codes, la cible au rang 30 ; U-K = les codes L1b des rangs 1 à 11 et la cible, donc H3
    a 12 codes, la cible au rang 12 ; O ne conclut rien, H1 et H2 sont vides. Cible : 1 - 0,8 x 0,8 = 9/25.
    Taille attendue : 10 (rangs 1 à 10) + 9/25 (rang 11, L1b et H3) + 18 x 1/5 (rangs 12 à 29) + 9/25 = 358/25."""
    k = cle("fr", "a")
    codes = [nt(i) for i in range(1, 31)]
    s = _construire_jusqu_au_tirage(Monde(tmp_path, [k], {"L1b": {k: codes}}, univers_k=codes[:11] + [codes[29]]),
                                    k + (codes[29],))
    _verifier_couple(s, k + (codes[29],), {"L1b": 30, "H3": 12}, "9/25")
    assert s.rapport["taille_attendue"]["total"] == pytest.approx(358 / 25)


def test_bout_en_bout_cible_dans_cinq_listes(tmp_path):
    """§ 2.7 et § 3.2 : L1b rang 30 ; O-tout conclut les codes L1b des rangs 1 à 11, 18 codes absents de L1b, puis la
    cible (rang O 30) ; U-K = les codes de O. La cible est au rang 12 de H1, H2 et H3. Cinq listes à 0,2 :
    1 - 0,8^5 = 2101/3125 (sans les hybrides : 9/25)."""
    k = cle("fr", "a")
    codes = [nt(i) for i in range(1, 31)]
    o = codes[:11] + [nt(500 + i) for i in range(18)] + [codes[29]]
    s = _construire_jusqu_au_tirage(Monde(tmp_path, [k], {"L1b": {k: codes}, "O": {k: o}}, univers_k=o),
                                    k + (codes[29],))
    _verifier_couple(s, k + (codes[29],), {"L1b": 30, "O": 30, "H1": 12, "H2": 12, "H3": 12}, "2101/3125")


# ====================================================================== FORMAT_SORTIE : rangs, scores et comptes
# « rang : entier >= 1, rang dans le texte, par score décroissant ; égalités départagées par la notation » ; « score :
# nombre » ; une ligne par couple ; le compagnon donne le nombre de couples émis (0 compris).
def _monde_a_corrompre(racine, systeme="L0"):
    """Deux textes, trois codes chacun dans `systeme`, scores 30, 20, 10 (L0 a les mêmes codes quand `systeme` est
    autre : la corruption ne porte que sur `systeme`)."""
    textes = [cle("fr", "a"), cle("fr", "b")]
    codes = [nt(1), nt(2), nt(3)]
    sc = {(systeme, k, n): float(30 - 10 * i) for k in textes for i, n in enumerate(codes)}
    listes = {s: {k: codes for k in textes} for s in {systeme, "L0"}}
    return Monde(racine, textes, listes, univers_k=codes, scores=sc), textes


def _lire(chemin):
    with open(chemin, encoding="utf-8") as f:
        return [json.loads(l) for l in f if l.strip()]


def _reecrire(chemin, lignes):
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("".join(json.dumps(o, ensure_ascii=False) + "\n" for o in lignes))


def _compagnon(m, systeme):
    return m.systemes[systeme][:-len(".jsonl")] + ".textes.jsonl"


def _modifier_couples(m, systeme, texte, champs):
    """Remplace les champs des couples du texte : `champs` = [dict du 1er couple, du 2e, du 3e]."""
    lignes = _lire(m.systemes[systeme])
    siennes = [o for o in lignes if (o["langue"], o["fiche"], o["type_de_texte"]) == texte]
    assert len(siennes) == len(champs)
    for o, c in zip(siennes, champs):
        o.update(c)
    _reecrire(m.systemes[systeme], lignes)


def _refuse(m, nom="refus"):
    """L'entrée est refusée par une erreur de l'outil, sans rien écrire."""
    with pytest.raises(pool.Erreur):
        m.construire(nom)
    sortie = os.path.join(m.racine, nom)
    assert not os.path.exists(sortie) or not os.listdir(sortie)


RANGS_ET_SCORES_INCOHERENTS = {
    "rang_zero": [{"rang": 0}, {"rang": 1}, {"rang": 2}],
    "rangs_a_partir_de_deux": [{"rang": 2}, {"rang": 3}, {"rang": 4}],
    "rang_saute": [{}, {}, {"rang": 4}],
    "rang_en_double": [{}, {"rang": 1}, {"rang": 2}],
    "rang_non_entier": [{}, {"rang": 2.5}, {}],
    "scores_croissants": [{"score": 1}, {"score": 2}, {"score": 3}],
    "une_seule_inversion": [{"score": 5}, {"score": 3}, {"score": 4}],
    "egalite_contre_les_notations": [{"score": 7, "notation": nt(2)}, {"score": 7, "notation": nt(1)}, {"score": 1}],
    "notation_en_double": [{}, {"notation": nt(1)}, {}],
}


@pytest.mark.parametrize("cas", sorted(RANGS_ET_SCORES_INCOHERENTS))
def test_rangs_ou_scores_incoherents_refuses(tmp_path, cas):
    m, textes = _monde_a_corrompre(tmp_path)
    m.construire("temoin")                                   # le même monde, sain, est accepté
    _modifier_couples(m, "L0", textes[1], RANGS_ET_SCORES_INCOHERENTS[cas])
    _refuse(m)


@pytest.mark.parametrize("systeme", SOURCES)
def test_controle_des_rangs_pour_chaque_systeme(tmp_path, systeme):
    m, textes = _monde_a_corrompre(tmp_path, systeme)
    m.construire("temoin")
    _modifier_couples(m, systeme, textes[0], [{"rang": 2}, {"rang": 1}, {}])     # rangs contraires aux scores
    _refuse(m)


@pytest.mark.parametrize("champs", [
    [{"score": 7}, {"score": 7}, {"score": 7}],              # égalités dans l'ordre des notations
    [{"score": -1}, {"score": -2}, {"score": -3}],           # scores négatifs
    [{"score": 0.5}, {"score": 0}, {"score": -0.5}],         # entiers et réels, zéro compris
], ids=["egalites", "negatifs", "mixtes"])
def test_rangs_et_scores_coherents_acceptes(tmp_path, champs):
    m, textes = _monde_a_corrompre(tmp_path)
    _modifier_couples(m, "L0", textes[1], champs)
    s = m.construire()
    assert {k[3]: c["rangs"]["L0"] for k, c in s.pool().items() if k[:3] == textes[1]} == {nt(1): 1, nt(2): 2,
                                                                                          nt(3): 3}


@pytest.mark.parametrize("scores", [("9", "8", "10"), ("c", "b", "a")], ids=["nombres_en_chaines", "texte"])
def test_score_qui_n_est_pas_un_nombre_refuse(tmp_path, scores):
    """FORMAT_SORTIE : « score : nombre ». En chaînes, "9" > "8" > "10" : un ordre faux en nombres passerait."""
    m, textes = _monde_a_corrompre(tmp_path)
    _modifier_couples(m, "L0", textes[1], [{"score": x} for x in scores])
    _refuse(m)


def test_rangs_scores_et_comptes_propriete_generale(tmp_path):
    """Générateur : 150 listes aléatoires cohérentes (égalités de score comprises), acceptées ou corrompues d'une
    faute tirée au hasard parmi les rangs, l'ordre des scores, les égalités et les comptes : toute faute est refusée."""
    alea = random.Random(GRAINE)
    k = cle("fr", "a")
    univers = [nt(i) for i in range(1, 31)]
    m = Monde(tmp_path, [k], {"L0": {k: univers}})
    base = _lire(m.systemes["L0"])[0]
    comp = _lire(_compagnon(m, "L0"))[0]
    for essai in range(150):
        ctx = "essai %d, CONFORMITE_GRAINE=%d" % (essai, GRAINE)
        choisis = sorted(((alea.randint(-3, 3), n) for n in alea.sample(univers, alea.randint(2, 20))),
                         key=lambda x: (-x[0], x[1]))
        lignes = [dict(base, notation=n, score=sc, rang=i) for i, (sc, n) in enumerate(choisis, 1)]
        compte = len(lignes)
        _reecrire(m.systemes["L0"], lignes)
        _reecrire(_compagnon(m, "L0"), [dict(comp, nombre_couples=compte)])
        m.construire("sain%d" % essai)
        faute = alea.choice(("decalage", "trou", "echange", "compte_plus", "compte_moins", "tronque"))
        i = alea.randrange(len(lignes) - 1)
        if faute == "decalage":
            d = alea.choice((-1, 1, 5))
            lignes = [dict(o, rang=o["rang"] + d) for o in lignes]
        elif faute == "trou":
            lignes = lignes[:i] + [dict(o, rang=o["rang"] + 1) for o in lignes[i:]]
        elif faute == "echange":                             # deux voisins échangent leurs rangs
            lignes[i], lignes[i + 1] = dict(lignes[i], rang=i + 2), dict(lignes[i + 1], rang=i + 1)
        elif faute == "compte_plus":
            compte += alea.randint(1, 5)
        elif faute == "compte_moins":
            compte -= alea.randint(1, compte)
        else:
            lignes = lignes[:alea.randrange(len(lignes))]
        _reecrire(m.systemes["L0"], lignes)
        _reecrire(_compagnon(m, "L0"), [dict(comp, nombre_couples=compte)])
        try:
            _refuse(m, "faute%d" % essai)
        except (Exception, pytest.fail.Exception) as e:
            raise AssertionError("faute « %s » acceptée ou mal signalée (%s) : %r" % (faute, ctx, e))


def _annoncer(m, systeme, texte, nombre):
    lignes = _lire(_compagnon(m, systeme))
    for o in lignes:
        if (o["langue"], o["fiche"], o["type_de_texte"]) == texte:
            o["nombre_couples"] = nombre
    _reecrire(_compagnon(m, systeme), lignes)


@pytest.mark.parametrize("systeme", SOURCES)
def test_fichier_tronque_refuse(tmp_path, systeme):
    """Trois couples annoncés, le dernier manque au fichier."""
    m, textes = _monde_a_corrompre(tmp_path, systeme)
    m.construire("temoin")
    lignes = _lire(m.systemes[systeme])
    assert (lignes[-1]["rang"], lignes[-1]["fiche"]) == (3, "b")
    _reecrire(m.systemes[systeme], lignes[:-1])
    _refuse(m)


@pytest.mark.parametrize("annonce", [0, 2, 4, 1000])
def test_nombre_de_couples_annonce_faux_refuse(tmp_path, annonce):
    """Trois couples au fichier ; 2 et 4 sont les limites, 0 annonce un texte vide qui ne l'est pas."""
    m, textes = _monde_a_corrompre(tmp_path)
    m.construire("temoin")
    _annoncer(m, "L0", textes[0], annonce)
    _refuse(m)


def test_texte_annonce_sans_aucune_ligne_refuse(tmp_path):
    m, textes = _monde_a_corrompre(tmp_path)
    m.construire("temoin")
    _reecrire(m.systemes["L0"], [o for o in _lire(m.systemes["L0"]) if o["fiche"] != "b"])
    _refuse(m)


def test_zero_couple_annonce_et_aucune_ligne_accepte(tmp_path):
    """Positif et limite : « un texte sans aucun couple émis y figure avec 0 »."""
    m, textes = _monde_a_corrompre(tmp_path)
    _reecrire(m.systemes["L0"], [o for o in _lire(m.systemes["L0"]) if o["fiche"] != "b"])
    _annoncer(m, "L0", textes[1], 0)
    s = m.construire()
    assert {k[:3] for k in s.pool()} == {textes[0]} and s.rapport["textes_exclus"] == []


@pytest.mark.parametrize("faute", ["couple_hors_compagnon", "texte_en_double_au_compagnon"])
def test_compagnon_et_couples_incoherents_refuses(tmp_path, faute):
    m, textes = _monde_a_corrompre(tmp_path)
    m.construire("temoin")
    lignes = _lire(_compagnon(m, "L0"))
    _reecrire(_compagnon(m, "L0"), lignes[:1] if faute == "couple_hors_compagnon" else lignes + lignes[1:])
    _refuse(m)
