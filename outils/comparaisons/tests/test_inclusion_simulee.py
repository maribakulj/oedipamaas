"""Vérification par simulation des probabilités d'inclusion du pool (lot 5), d'après
docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md, § 2.1 (vue O-c), § 2.7 (hybrides) et § 3.2 (tirage, union
1 - produit (1 - p_s), textes annotés, plafond, Horvitz-Thompson par ratio), et outils/comparaisons/README.md, « Lot 5 ».

Ce que la sortie déclare : `probabilite` (pool.jsonl) est la probabilité d'inclusion d'un couple SACHANT son texte
annoté (§ 3.2 : « Pour chaque texte, le pool est ... »). Le tirage des textes est à part : la sortie le déclare par la
fraction de tirage de chaque langue (textes annotés / ensemble commun, poids de la ligne `globale`). On vérifie donc
pi_total(texte, notation) = P(texte annoté) x pi déclaré.

Les attentes (pi) sont recalculées ici d'après la spécification, sans appeler les fonctions de probabilité de pool.py.
Données factices seulement. Le tirage de chaque répétition passe par les fonctions publiques, dans l'ordre de
`construire` (hybrides_du_texte, taille_attendue, selectionner_textes, pool_du_texte) ; un test de bout en bout vérifie
que `construire` donne la même chose.

Critères d'inclusion, fixés avant mesure : alpha = 0,01 par famille de tests, correction de Bonferroni, écart
standardisé |f - pi| / racine(pi (1 - pi) / R) ; R = 4 000 répétitions (1 000 pour l'estimateur).

Critères de biais (décision d'orchestration du 24/12 ; l'estimateur par ratio du § 3.2 n'est qu'approximativement sans
biais, d'ordre 1/n) : (a) les totaux de Horvitz-Thompson sont sans biais ; (b) sur une même population répliquée
(6/12, 10/24, 60/120 textes annotés par langue), la moyenne et le maximum sur les cellules de |biais| décroissent
strictement, et le maximum est <= 0,01 à 60/120 ; (c) la valeur au pilote (10/24) est rapportée, pas jugée. Cellule
vide (précision None) dans une répétition : exclue de la moyenne et comptée ; échec si plus de 1 % des répétitions d'une
cellule sont vides. Quand tous les textes sont annotés (cas limite), |biais| <= 0,01.

Le balayage (b) et le cas « tous les textes annotés » tirent les couples avec la probabilité de l'union calculée ici
(le plan que les tests d'inclusion vérifient pour pool.py) et calculent le ratio ici ; `estimer` est comparé à ce calcul,
cellule par cellule, sur des tirages de pool.py de chaque taille.

Graine fixe 20261224 ; la variable d'environnement CONFORMITE_GRAINE ajoute une graine (entrées synthétiques et graines
de tirage en dépendent).
"""
import json
import math
import multiprocessing
import os
import random
import warnings
from collections import Counter
from fractions import Fraction
from itertools import combinations
from statistics import NormalDist

import pytest

import estimation_pool
import pool

GRAINE_FIXE = 20261224
GRAINES = sorted({GRAINE_FIXE, int(os.environ.get("CONFORMITE_GRAINE", str(GRAINE_FIXE)))})
R = 4000                       # répétitions du tirage (>= 2 000)
R_EST = 1000                   # répétitions passées à l'estimateur (coût d'`estimer`)
ALPHA = 0.01
BIAIS_MAX = 0.01
PAR_LANGUE = 6                 # textes annotés par langue, sur 12 dans l'ensemble commun
SANS_PLAFOND = 10 ** 9
# plafond qui mord : environ les trois quarts de la taille attendue des 12 textes annotés sans plafond
PART_DU_PLAFOND = 0.75
# (classe de taille, textes par langue, longueurs des listes L0, L1a, L1b, O)
CLASSES = (("petit", 4, (8, 6, 7, 3)), ("moyen", 4, (40, 25, 35, 12)), ("grand", 3, (110, 60, 90, 25)),
           ("enorme", 1, (260, 120, 200, 40)))
SEUILS = (10, 50, 200, 1000)
# balayage du biais selon n : l'ensemble commun est celui de 12 textes par langue répliqué `copies` fois, donc la
# précision vraie est la même aux trois tailles
SEUILS_BALAYAGE = SEUILS
TAILLES_BALAYAGE = ((6, 1), (10, 2), (60, 10))      # (textes annotés par langue, copies) : 6/12, 10/24, 60/120
PILOTE = 10
VIDES_MAX = 0.01                                    # part de répétitions vides admise par cellule
UNIVERS = ["N%04d" % i for i in range(600)]


def seuil_z(m):
    """Seuil bilatéral de Bonferroni pour m écarts standardisés."""
    return NormalDist().inv_cdf(1 - ALPHA / (2 * max(m, 1)))


def z(succes, essais, p):
    return (succes / essais - p) / math.sqrt(p * (1 - p) / essais)


# ------------------------------------------------------------------ entrées synthétiques
def _ligne(systeme, texte, notation, rang, longueur, details):
    return {"systeme": systeme, "version": "v", "langue": texte[0], "fiche": texte[1], "type_de_texte": texte[2],
            "notation": notation, "score": float(longueur - rang + 1), "rang": rang, "details": details}


def entrees_synthetiques(graine, classes_de_taille=CLASSES):
    """{texte: {système: lignes}}, {texte: classe}, U-K. Les listes d'un texte puisent dans les mêmes notations : les
    rangs se recouvrent et un code est dans plusieurs systèmes."""
    alea = random.Random("entrees-%d" % graine)
    listes, classes, fiche = {}, {}, 0
    for langue in ("en", "fr"):
        for classe, combien, longueurs in classes_de_taille:
            for _ in range(combien):
                fiche += 1
                texte = (langue, fiche, "positif")
                classes[texte] = classe
                candidats = alea.sample(UNIVERS, max(longueurs) + 10)
                par_systeme = {}
                for systeme, n in zip(("L0", "L1a", "L1b", "O"), longueurs):
                    notations = alea.sample(candidats, n)
                    lignes = []
                    for rang, x in enumerate(notations, 1):
                        details = {}
                        if systeme == "O":
                            details = {"statut": "conditionnel", "niveau": 6, "classe_d_usage": "autre",
                                       "s1_b2": rang % 9 == 0 or rang == 14}     # vue O-c, parfois au-delà de 10
                        lignes.append(_ligne(systeme, texte, x, rang, n, details))
                    par_systeme[systeme] = lignes
                listes[texte] = par_systeme
    univers_k = set(alea.sample(UNIVERS, 300))
    return listes, classes, univers_k


# ------------------------------------------------------------------ attentes, d'après la spécification
def p_bande(rang):
    """§ 3.2, tableau."""
    if rang <= 10:
        return Fraction(1)
    if rang <= 50:
        return Fraction(1, 5)
    if rang <= 200:
        return Fraction(1, 20)
    return Fraction(1, 100)


def listes_notations_spec(par_systeme, univers_k):
    """Les sept listes de notations (quatre systèmes et trois hybrides, § 2.7 ; § 3.5 : chaque hybride a sa strate)."""
    res = {s: [x["notation"] for x in par_systeme[s]] for s in ("O", "L0", "L1a", "L1b")}
    conclus, l1b = set(res["O"]), set(res["L1b"])
    res["H1"] = [n for n in res["L1b"] if n in conclus]
    res["H3"] = [n for n in res["L1b"] if n in univers_k]
    # H2 : codes de O dans l'ordre de L1b ; les absents de L1b après, dans l'ordre de O (README)
    res["H2"] = [n for n in res["L1b"] if n in conclus] + [n for n in res["O"] if n not in l1b]
    return res


def probas_spec(par_systeme, univers_k):
    """notation -> {système: p_s} (§ 3.2 ; toute la vue O-c à probabilité 1)."""
    vue_o_c = {x["notation"] for x in par_systeme["O"] if x["details"]["s1_b2"]}
    res = {}
    for s, notations in listes_notations_spec(par_systeme, univers_k).items():
        for rang, n in enumerate(notations, 1):
            res.setdefault(n, {})[s] = Fraction(1) if s == "O" and n in vue_o_c else p_bande(rang)
    return res


def union(probas):
    return 1 - math.prod((1 - p for p in probas), start=Fraction(1))


# ------------------------------------------------------------------ simulation
PROCESSUS = min(4, os.cpu_count() or 1)
_TRAVAIL = None                # (fonction, contexte) héritée par les processus forkés


def _lot(indices):
    fonction, contexte = _TRAVAIL
    return fonction(contexte, indices)


def en_parallele(fonction, contexte, n):
    """[fonction(contexte, indices)] sur des tranches contiguës de range(n), dans l'ordre. Chaque répétition ne dépend
    que de sa graine : le découpage ne change pas le résultat."""
    global _TRAVAIL
    _TRAVAIL = (fonction, contexte)
    taille = -(-n // (4 * PROCESSUS))
    tranches = [range(i, min(i + taille, n)) for i in range(0, n, taille)]
    with multiprocessing.get_context("fork").Pool(PROCESSUS) as processus:
        return processus.map(_lot, tranches, chunksize=1)


def _tirages(sim, indices):
    """Les répétitions `indices` : textes, puis couples, par les fonctions publiques."""
    r = {"texte_annote": Counter(), "annotes_par_langue": Counter(), "inclus": Counter(), "joint": Counter(),
         "par_systeme": Counter(), "ecarts_pi": [], "hors_candidats": [], "echantillons": []}
    for i in indices:
        g = sim.graines[i]
        retenus, _ = pool.selectionner_textes(sim.textes, sim.attendus.__getitem__, sim.par_langue, sim.plafond, g)
        echantillon = []
        for k in retenus:
            r["texte_annote"][k] += 1
            r["annotes_par_langue"][k[0]] += 1
            for c in pool.pool_du_texte(k, sim.listes[k], sim.univers_k, g):
                cle = k + (c["notation"],)
                if cle not in sim.pi:
                    r["hors_candidats"].append(cle)
                    continue
                if c["probabilite"] != sim.pi[cle]:
                    r["ecarts_pi"].append((cle, c["probabilite"], sim.pi[cle]))
                r["inclus"][cle] += 1
                for s in c["tire_par"]:
                    r["par_systeme"][cle, s] += 1
                for s1, s2 in combinations(sorted(c["tire_par"]), 2):
                    r["joint"][cle, s1, s2] += 1
                echantillon.append(cle)
        if i < R_EST:
            r["echantillons"].append((retenus, echantillon))
    return r


class Population:
    """Ensemble commun synthétique et ses grandeurs d'après la spécification. `copies` : chaque texte de base est répété
    sous un autre numéro de fiche (mêmes listes, mêmes jugements : seul son tirage diffère)."""

    def __init__(self, graine, classes_de_taille=CLASSES, copies=1):
        self.graine = graine
        base, classes, self.univers_k = entrees_synthetiques(graine, classes_de_taille)
        listes, self.classes, self.origine = {}, {}, {}
        for copie in range(copies):
            for k, par_systeme in base.items():
                nouveau = (k[0], k[1] + 1000 * copie, k[2])
                listes[nouveau] = {s: [dict(x, fiche=nouveau[1]) for x in l] for s, l in par_systeme.items()}
                self.classes[nouveau], self.origine[nouveau] = classes[k], k
        self.textes = sorted(listes)
        self.probas = {k: probas_spec(listes[k], self.univers_k) for k in self.textes}
        self.pi = {k + (n,): union(p.values()) for k in self.textes for n, p in self.probas[k].items()}
        versions = dict.fromkeys(pool.HYBRIDES, "v")
        self.listes = {}
        for k in self.textes:
            self.listes[k] = dict(listes[k])
            self.listes[k].update(pool.hybrides_du_texte(k, listes[k]["L1b"], listes[k]["O"], self.univers_k, versions))
        self.attendus = {k: pool.taille_attendue(k, self.listes[k], self.univers_k, {}) for k in self.textes}
        self.ensemble = Counter(k[0] for k in self.textes)


def quotas_spec(pop, par_langue, plafond):
    """README, « Lot 5 » : k_L = min(textes par langue, N_L, partie entière de (plafond / nombre de langues) / m_L), m_L
    moyenne des tailles attendues (somme des pi, sans jugement réemployé ici) de tous les textes de la langue."""
    res = {}
    for lg, n in pop.ensemble.items():
        moyenne = sum((p for cle, p in pop.pi.items() if cle[0] == lg), Fraction(0)) / n
        res[lg] = min(par_langue, n, Fraction(plafond, len(pop.ensemble)) // moyenne)
    return res


class Simulation(Population):
    """Tirages complets (textes puis couples) avec des graines différentes."""

    def __init__(self, graine, plafond, par_langue=PAR_LANGUE, repetitions=R):
        super().__init__(graine)
        self.par_langue = par_langue
        if plafond is None:                             # plafond qui mord, d'après les tailles attendues (spec)
            moyenne = sum(self.pi.values()) / len(self.textes)
            plafond = int(PART_DU_PLAFOND * moyenne * 2 * par_langue)
        self.plafond = plafond
        self.graines = [graine * 100000 + i for i in range(repetitions)]

        self.texte_annote = Counter()                   # texte -> répétitions où il est annoté
        self.annotes_par_langue = Counter()             # langue -> somme sur les répétitions des textes annotés
        self.inclus = Counter()                         # (texte, notation) -> répétitions où le couple est tiré
        self.joint = Counter()                          # (texte, notation, s1, s2) -> tiré par s1 ET par s2
        self.par_systeme = Counter()                    # ((texte, notation), s) -> tiré par s
        self.ecarts_pi, self.hors_candidats = [], []
        self.echantillons = []                          # R_EST premières répétitions : (textes, couples tirés)
        for r in en_parallele(_tirages, self, repetitions):
            for nom in ("texte_annote", "annotes_par_langue", "inclus", "joint", "par_systeme"):
                getattr(self, nom).update(r[nom])
            for nom in ("ecarts_pi", "hors_candidats", "echantillons"):
                getattr(self, nom).extend(r[nom])
        # les processus ne renvoient que les identités tirées (la fiche d'un couple ne change pas d'un tirage à l'autre ;
        # son pi a été comparé à celui de la spécification à chaque tirage)
        fiches = {k + (n,): dict(c, probabilite=pool.probabilite_union(c["probas"].values()))
                  for k in self.textes for n, c in pool.candidats_du_texte(self.listes[k], self.univers_k).items()}
        self.echantillons = [(retenus, [(cle, fiches[cle]) for cle in cles]) for retenus, cles in self.echantillons]


_SIMULATIONS = {}


def simulation(graine, plafond):
    if (graine, plafond) not in _SIMULATIONS:
        _SIMULATIONS[graine, plafond] = Simulation(graine, plafond)
    return _SIMULATIONS[graine, plafond]


@pytest.fixture(params=GRAINES)
def graine(request):
    return request.param


@pytest.fixture
def libre(graine):
    """Plafond jamais atteint : exactement PAR_LANGUE textes par langue."""
    return simulation(graine, SANS_PLAFOND)


@pytest.fixture
def plafonnee(graine):
    """Plafond atteint : le nombre de textes dépend de leurs tailles attendues."""
    return simulation(graine, None)


def pires(ecarts, n=5):
    return "\n".join("  %r : pi = %s (%.5f), fréquence = %.5f, z = %+.2f" % (cle, p, float(p), f, ecart)
                     for ecart, cle, p, f in sorted(ecarts, key=lambda x: -abs(x[0]))[:n])


# ------------------------------------------------------------------ 1. pi déclaré (exact) et couverture des cas
def test_pi_declare_egal_a_l_union_de_la_specification(libre):
    assert libre.hors_candidats == [] and libre.ecarts_pi == []
    # les entrées couvrent les quatre bandes, des unions de plusieurs systèmes, la vue O-c au-delà du rang 10
    seules = {p for probas in libre.probas.values() for n, ps in probas.items() for p in ps.values()}
    assert seules == {1, Fraction(1, 5), Fraction(1, 20), Fraction(1, 100)}
    assert any(sum(p < 1 for p in ps.values()) >= 3 for probas in libre.probas.values() for ps in probas.values())
    # la taille attendue (celle que borne le plafond) est la somme des pi de la spécification
    for k in libre.textes:
        assert libre.attendus[k] == sum(p for cle, p in libre.pi.items() if cle[:3] == k)


@pytest.mark.parametrize("rang,attendu", [(1, 1), (10, 1), (11, Fraction(1, 5)), (50, Fraction(1, 5)),
                                          (51, Fraction(1, 20)), (200, Fraction(1, 20)), (201, Fraction(1, 100))])
def test_bornes_des_bandes_frequence(rang, attendu):
    """Cas limite : de part et d'autre de chaque borne du tableau, pi et fréquence sur 20 000 graines (un seul système)."""
    k = ("fr", 1, "positif")
    listes = {"L0": [_ligne("L0", k, "N%04d" % i, i, rang, {}) for i in range(1, rang + 1)]}
    cible = "N%04d" % rang
    c = pool.candidats_du_texte(listes, set())[cible]
    assert pool.probabilite_union(c["probas"].values()) == attendu
    n = 20000
    tires = sum(pool.tire(c["probas"]["L0"], g, "L0", k, cible) for g in range(GRAINES[-1], GRAINES[-1] + n))
    if attendu == 1:
        assert tires == n
    else:
        assert abs(z(tires, n, float(attendu))) <= seuil_z(6)


# ------------------------------------------------------------------ 2. pi_total = P(texte annoté) x pi déclaré
def ecarts_totaux(sim, p_texte, pi):
    """Écarts standardisés de tous les couples ; les couples sûrs (pi_total = 1) sont contrôlés exactement."""
    res, surs_faux = [], []
    for cle, p in pi.items():
        total = p_texte[cle[0]] * p
        if total == 1:
            if sim.inclus[cle] != R:
                surs_faux.append(cle)
            continue
        res.append((z(sim.inclus[cle], R, float(total)), cle, total, sim.inclus[cle] / R))
    return res, surs_faux


def test_frequence_totale_sans_plafond(libre):
    """Positif : textes tirés par langue (6 sur 12, donc P = 1/2), puis couples."""
    assert libre.ensemble == {"en": 12, "fr": 12}
    p_texte = {lg: Fraction(PAR_LANGUE, libre.ensemble[lg]) for lg in libre.ensemble}
    ecarts, surs = ecarts_totaux(libre, p_texte, libre.pi)
    assert surs == []
    limite = seuil_z(len(ecarts))
    assert min(float(p) for _, _, p, _ in ecarts) * R >= 15      # approximation normale tenable
    hors = [e for e in ecarts if abs(e[0]) > limite]
    assert not hors, "%d couple(s) sur %d au-delà de %.2f :\n%s" % (len(hors), len(ecarts), limite, pires(hors))


def test_frequence_totale_rejette_un_pi_faux(libre):
    """Négatif (puissance du test) : le même critère rejette (a) pi sans le tirage des textes, (b) la probabilité du
    meilleur rang au lieu de l'union."""
    un = dict.fromkeys(libre.ensemble, 1)
    sans_textes, _ = ecarts_totaux(libre, un, {c: p for c, p in libre.pi.items() if p < 1})
    assert all(abs(e[0]) > seuil_z(len(sans_textes)) for e in sans_textes if e[2] >= Fraction(1, 20))
    demi = dict.fromkeys(libre.ensemble, Fraction(1, 2))
    meilleur = {k + (n,): max(ps.values()) for k in libre.textes for n, ps in libre.probas[k].items()}
    sans_union, surs = ecarts_totaux(libre, demi, meilleur)
    assert surs == []
    assert sum(abs(e[0]) > seuil_z(len(sans_union)) for e in sans_union) >= 20


# ------------------------------------------------------------------ 3. conditionnellement au texte annoté
@pytest.mark.parametrize("cas", ["libre", "plafonnee"])
def test_frequence_conditionnelle_par_couple(request, graine, cas):
    """Le pi déclaré (conditionnel au texte) est la fréquence parmi les répétitions où le texte est annoté."""
    sim = request.getfixturevalue(cas)
    ecarts = []
    for cle, p in sim.pi.items():
        essais = sim.texte_annote[cle[:3]]
        assert essais >= R // 20
        if p == 1:
            assert sim.inclus[cle] == essais, cle
        else:
            ecarts.append((z(sim.inclus[cle], essais, float(p)), cle, p, sim.inclus[cle] / essais))
    limite = seuil_z(len(ecarts))
    hors = [e for e in ecarts if abs(e[0]) > limite]
    assert not hors, "%d couple(s) sur %d au-delà de %.2f :\n%s" % (len(hors), len(ecarts), limite, pires(hors))


def test_frequence_conditionnelle_par_valeur_de_pi(libre):
    """Même propriété, agrégée par valeur déclarée de pi (puissance bien plus grande : des millions d'essais)."""
    essais, succes = Counter(), Counter()
    for cle, p in libre.pi.items():
        if p < 1:
            essais[p] += libre.texte_annote[cle[:3]]
            succes[p] += libre.inclus[cle]
    ecarts = [(z(succes[p], essais[p], float(p)), ("valeur",), p, succes[p] / essais[p]) for p in essais]
    assert len(ecarts) >= 10
    hors = [e for e in ecarts if abs(e[0]) > seuil_z(len(ecarts))]
    assert not hors, pires(hors)


# ------------------------------------------------------------------ 4. indépendance entre systèmes
def paires_de_systemes(sim):
    """Par paire de systèmes et de probabilités : essais, tirés par les deux, sur les codes communs aux deux listes."""
    essais, succes = Counter(), Counter()
    for k in sim.textes:
        for n, ps in sim.probas[k].items():
            for s1, s2 in combinations(sorted(ps), 2):
                if ps[s1] < 1 and ps[s2] < 1:
                    cle = (s1, s2, ps[s1], ps[s2])
                    essais[cle] += sim.texte_annote[k]
                    succes[cle] += sim.joint[k + (n,), s1, s2]
    return essais, succes


def test_independance_des_systemes(libre):
    """Positif : P(tiré par s1 et par s2) = p1 p2, et P(tiré par s) = p_s, pour un code commun (§ 3.2 : « les tirages
    par système étant indépendants »)."""
    essais, succes = paires_de_systemes(libre)
    ecarts = []
    for cle, n in essais.items():
        p = float(cle[2] * cle[3])
        if n * p >= 20:
            ecarts.append((z(succes[cle], n, p), cle, cle[2] * cle[3], succes[cle] / n))
    assert len(ecarts) >= 30 and len({e[1][:2] for e in ecarts}) == 21       # les 21 paires des 7 listes
    hors = [e for e in ecarts if abs(e[0]) > seuil_z(len(ecarts))]
    assert not hors, pires(hors)
    marges = []
    for k in libre.textes:
        for n, ps in libre.probas[k].items():
            for s, p in ps.items():
                essais_s = libre.texte_annote[k]
                if p < 1:
                    marges.append((z(libre.par_systeme[k + (n,), s], essais_s, float(p)), k + (n, s), p,
                                   libre.par_systeme[k + (n,), s] / essais_s))
                else:
                    assert libre.par_systeme[k + (n,), s] == essais_s
    hors = [e for e in marges if abs(e[0]) > seuil_z(len(marges))]
    assert not hors, pires(hors)


def test_independance_rejette_des_tirages_lies(libre):
    """Négatif : des tirages liés (même aléa pour les deux systèmes, P = min(p1, p2)) sont rejetés par le même critère."""
    essais, succes = paires_de_systemes(libre)
    cles = [c for c, n in essais.items() if n * float(c[2] * c[3]) >= 20]
    assert all(abs(z(succes[c], essais[c], float(min(c[2], c[3])))) > seuil_z(len(cles)) for c in cles)


def test_code_dans_deux_systemes_exemple():
    """Cas limite, exemple minimal : un code au rang 11 de L0 et au rang 51 de L1a : union 1 - (4/5)(19/20) = 6/25,
    conjoint 1/100 ; 40 000 graines."""
    k = ("fr", 1, "positif")
    listes = {s: [_ligne(s, k, ("X" if i == r else "%s%03d" % (s, i)), i, r, {}) for i in range(1, r + 1)]
              for s, r in (("L0", 11), ("L1a", 51))}
    n, tirages = 40000, Counter()
    for g in range(GRAINES[-1], GRAINES[-1] + n):
        c = pool.candidats_du_texte(listes, set())["X"]
        par = tuple(s for s in ("L0", "L1a") if pool.tire(c["probas"][s], g, s, k, "X"))
        tirages[par] += 1
    assert pool.probabilite_union(c["probas"].values()) == Fraction(6, 25)
    for par, p in ((("L0", "L1a"), 0.01), (("L0",), 0.19), (("L1a",), 0.04), ((), 0.76)):
        assert abs(z(tirages[par], n, p)) <= seuil_z(4), (par, tirages[par] / n, p)


# ------------------------------------------------------------------ 5. plafond atteint : P(texte annoté)
def test_plafond_mord(plafonnee):
    """README : k_L fixé avant le tirage ; chaque répétition annote exactement k_L textes de chaque langue."""
    k_l = quotas_spec(plafonnee, PAR_LANGUE, plafonnee.plafond)
    assert all(0 < k < PAR_LANGUE for k in k_l.values()), k_l
    assert all(plafonnee.annotes_par_langue[lg] == R * k for lg, k in k_l.items())
    assert all(Counter(k[0] for k in retenus) == k_l for retenus, _ in plafonnee.echantillons)
    assert all(plafonnee.texte_annote[k] > 0 for k in plafonnee.textes)


def ecarts_des_textes(sim, annote, fraction):
    """Écart standardisé de la fréquence d'annotation de chaque texte à la fraction de tirage de sa langue."""
    return [(z(annote[k], R, float(fraction[k[0]])), k + (sim.classes[k], "%d couples attendus"
             % round(sim.attendus[k])), Fraction(fraction[k[0]]).limit_denominator(10000), annote[k] / R)
            for k in sim.textes]


def test_frequence_totale_avec_plafond(plafonnee):
    """§ 3.2 (« le nombre de textes est réduit avant le tirage » ; « pondération d'inclusion ») : la sortie ne déclare,
    pour les textes, qu'une fraction de tirage par langue (k_L / N_L) ; pi_total = fraction x pi, textes et couples."""
    sim = plafonnee
    fraction = {lg: Fraction(k, sim.ensemble[lg]) for lg, k in quotas_spec(sim, PAR_LANGUE, sim.plafond).items()}
    ecarts = ecarts_des_textes(sim, sim.texte_annote, fraction)
    hors = [e for e in ecarts if abs(e[0]) > seuil_z(len(ecarts))]
    assert not hors, "plafond %d : %d texte(s) sur %d dont la fréquence d'annotation n'est pas la fraction déclarée\n%s" % (
        sim.plafond, len(hors), len(ecarts), pires(hors, 8))
    couples, surs = ecarts_totaux(sim, fraction, sim.pi)
    assert surs == []
    hors = [e for e in couples if abs(e[0]) > seuil_z(len(couples))]
    assert not hors, "%d couple(s) sur %d :\n%s" % (len(hors), len(couples), pires(hors))


def test_frequence_avec_plafond_rejette_l_ancienne_regle(plafonnee):
    """Négatif et non-régression : la règle antérieure (entrelacement arrêté avant que la taille attendue cumulée dépasse
    le plafond ; README, « Règle antérieure, abandonnée ») est rejetée par le même critère, même avec la fraction mesurée."""
    sim = plafonnee
    annote = Counter()
    for g in sim.graines:
        ordres = [pool.ordre_textes([k for k in sim.textes if k[0] == lg], g)[:PAR_LANGUE] for lg in ("en", "fr")]
        total = 0
        for k in (k for paire in zip(*ordres) for k in paire):
            total += sim.attendus[k]
            if total > sim.plafond:
                break
            annote[k] += 1
    fraction = {lg: Fraction(sum(annote[k] for k in sim.textes if k[0] == lg), R * sim.ensemble[lg])
                for lg in sim.ensemble}
    ecarts = ecarts_des_textes(sim, annote, fraction)
    assert any(abs(e[0]) > seuil_z(len(ecarts)) for e in ecarts), pires(ecarts)


# ------------------------------------------------------------------ 6. estimateur sur une population entièrement jugée
def verites(sim, mode="selon_rang"):
    """(réponse, spécificité) de TOUS les couples candidats. « selon_rang » : la justesse baisse avec le meilleur rang
    et avec la taille du texte. Une copie d'un texte a les jugements de l'original."""
    alea = random.Random("verite-%d" % sim.graine)
    base = {"petit": 0.85, "moyen": 0.65, "grand": 0.45, "enorme": 0.30}
    res = {}
    for k in sim.textes:
        if sim.origine[k] != k:
            continue
        listes = listes_notations_spec(sim.listes[k], sim.univers_k).values()
        for n in sorted(sim.probas[k]):
            if mode != "selon_rang":
                res[k + (n,)] = (mode, "adequate" if mode == "juste" else None)
                continue
            meilleur = min(liste.index(n) + 1 for liste in listes if n in liste)
            p = base[sim.classes[k]] * (1.0 if meilleur <= 10 else 0.6 if meilleur <= 50 else 0.3)
            if alea.random() < p:
                res[k + (n,)] = ("juste", "adequate" if alea.random() < 0.8 else "trop_generale")
            else:
                res[k + (n,)] = ("fausse", None)
    for k in sim.textes:
        for n in sim.probas[k]:
            res[k + (n,)] = res[sim.origine[k] + (n,)]
    return res


def vraies_valeurs(sim, verite, seuils=SEUILS):
    """{(système, seuil, langue): (précision stricte, précision large, justes larges)} sur tout l'ensemble commun."""
    res = {}
    listes = {k: listes_notations_spec(sim.listes[k], sim.univers_k) for k in sim.textes}
    o_c = {k: {x["notation"] for x in sim.listes[k]["O"] if x["details"]["s1_b2"]} for k in sim.textes}
    for s in ("O", "L0", "L1a", "L1b", "H1", "H2", "H3", "O-c"):
        for t in (None,) if s == "O-c" else seuils:
            for lg in ("en", "fr", "globale"):
                juges = [verite[k + (n,)] for k in sim.textes if lg in (k[0], "globale")
                         for n in (o_c[k] if s == "O-c" else listes[k][s][:t])]
                larges = sum(r == "juste" for r, _ in juges)
                stricts = sum(x == ("juste", "adequate") for x in juges)
                res[s, t, lg] = (stricts / len(juges), larges / len(juges), larges)
    return res


def couples_joints(sim, echantillon, verite):
    lignes, jugements = [], {}
    for i, (cle, c) in enumerate(echantillon):
        lignes.append({"langue": cle[0], "fiche": cle[1], "type_de_texte": cle[2], "notation": cle[3],
                       "rangs": c["rangs"], "rangs_u_k": c["rangs_u_k"], "o_c": c["o_c"], "reemploi": False,
                       "id": str(i), "probabilite_fraction": str(c["probabilite"])})
        jugements[str(i)] = verite[cle]
    return estimation_pool.joindre(lignes, jugements)


def _estimations_du_lot(contexte, indices):
    sim, verite = contexte
    res = []
    for i in indices:
        retenus, echantillon = sim.echantillons[i]
        textes = [{"langue": k[0]} for k in retenus]
        res.append(estimation_pool.estimer(couples_joints(sim, echantillon, verite), textes, seuils=list(SEUILS),
                                           ensemble_commun=dict(sim.ensemble)))
    return res


def moyennes_estimees(sim, verite, repetitions):
    """{(système, seuil, langue): [(précision stricte, large, justes larges) par répétition]}."""
    res = {}
    for lot in en_parallele(_estimations_du_lot, (sim, verite), repetitions):
        for lignes in lot:
            for x in lignes:
                if x["langue"] != "globale_somme_brute":
                    res.setdefault((x["systeme"], x["seuil"], x["langue"]), []).append(
                        (x["precision_stricte"], x["precision_large"], x["justes_estimes_larges"]))
    return res


_ESTIMATIONS = {}


def estimations(sim):
    cle = (sim.graine, sim.plafond)
    if cle not in _ESTIMATIONS:
        verite = verites(sim)
        _ESTIMATIONS[cle] = (vraies_valeurs(sim, verite), moyennes_estimees(sim, verite, len(sim.echantillons)))
    return _ESTIMATIONS[cle]


def biais(vraies, estimees, contexte=""):
    """[(biais, cellule, mesure, vraie, moyenne)] pour les deux précisions. Une répétition où la cellule est vide
    (précision None) est exclue de la moyenne et comptée : échec au-delà de VIDES_MAX, avertissement sinon."""
    assert set(estimees) == set(vraies)
    res, vides = [], {}
    for cellule, valeurs in estimees.items():
        for i, mesure in ((0, "stricte"), (1, "large")):
            definies = [v[i] for v in valeurs if v[i] is not None]
            if len(definies) < len(valeurs):
                vides[cellule, mesure] = len(valeurs) - len(definies)
            assert len(valeurs) - len(definies) <= VIDES_MAX * len(valeurs), (
                "%s cellule %r %s : %d répétitions vides sur %d" % (contexte, cellule, mesure,
                                                                    len(valeurs) - len(definies), len(valeurs)))
            m = math.fsum(definies) / len(definies)
            res.append((m - vraies[cellule][i], cellule, mesure, vraies[cellule][i], m))
    if vides:
        warnings.warn("%s cellules vides, exclues de la moyenne de biais (répétitions) : %s"
                      % (contexte, {"%s/%s/%s/%s" % (c + (m,)): n for (c, m), n in sorted(vides.items(), key=repr)}))
    return res


def resume_biais(res, n=6):
    return "\n".join("  %r %s : vraie %.4f, moyenne %.4f, biais %+.4f" % (c, m, v, e, b)
                     for b, c, m, v, e in sorted(res, key=lambda x: -abs(x[0]))[:n])


def estimation_directe(table, ensemble, retenus, tires):
    """Horvitz-Thompson par ratio (§ 3.2, § 7.3) écrit sans estimation_pool : poids 1/pi (pi de la spécification), fois
    N_L / k_L en « globale ». `table` : voir table_de. Renvoie
    {(système, seuil, langue): (précision stricte, large, justes larges)}."""
    colonnes, couples, seuils_par_systeme = table["colonnes"], table["couples"], table["seuils_par_systeme"]
    nombre = Counter(k[0] for k in retenus)
    sommes = {lg: ([0.0] * len(colonnes), [0.0] * len(colonnes), [0.0] * len(colonnes)) for lg in sorted(ensemble)}
    for cle in tires:
        w, stricte, large, _, premieres = couples[cle]
        a, b, c = sommes[cle[0]]
        for j in premieres:                     # la première colonne (seuil) de chaque système qui contient le couple
            a[j] += stricte
            b[j] += large
            c[j] += w
    for triple in sommes.values():              # cumul le long des seuils de chaque système
        for x in triple:
            for debut, combien in seuils_par_systeme:
                for j in range(debut + 1, debut + combien):
                    x[j] += x[j - 1]
    sommes["globale"] = tuple([sum(sommes[lg][i][j] * ensemble[lg] / nombre[lg] for lg in sorted(ensemble))
                               for j in range(len(colonnes))] for i in range(3))
    return {(s, t, lg): (a / n, b / n, b) if n else (None, None, b)
            for lg, triple in sommes.items() for (s, t), a, b, n in zip(colonnes, *triple)}


def table_de(pop, verite, seuils):
    """Pour le calcul direct : colonnes (système, seuil) ; par couple : (1/pi, 1/pi si juste et adéquat, 1/pi si juste,
    proposé par L0, colonnes) ; par texte : (couple, pi)."""
    systemes = ("O", "L0", "L1a", "L1b", "H1", "H2", "H3")
    colonnes = [(s, t) for s in systemes for t in seuils] + [("O-c", None)]
    couples, par_texte = {}, {}
    for k in pop.textes:
        listes = listes_notations_spec(pop.listes[k], pop.univers_k)
        rangs = {s: {n: r for r, n in enumerate(l, 1)} for s, l in listes.items()}
        o_c = {x["notation"] for x in pop.listes[k]["O"] if x["details"]["s1_b2"]}
        par_texte[k] = []
        for n in sorted(pop.probas[k]):
            premieres = []
            for i, s in enumerate(systemes):
                if n in rangs[s]:
                    premieres += [i * len(seuils) + j for j, t in enumerate(seuils) if rangs[s][n] <= t][:1]
            if n in o_c:
                premieres.append(len(colonnes) - 1)
            cle, p = k + (n,), pop.pi[k + (n,)]
            w, v = float(1 / p), verite[cle]
            couples[cle] = (w, w * (v == ("juste", "adequate")), w * (v[0] == "juste"), n in rangs["L0"], premieres)
            par_texte[k].append((cle, float(p)))
    seuils_par_systeme = [(i * len(seuils), len(seuils)) for i in range(len(systemes))]
    return {"colonnes": colonnes, "couples": couples, "par_texte": par_texte, "seuils_par_systeme": seuils_par_systeme}


def _tirages_de_reference(contexte, indices):
    """Textes tirés par `pool.selectionner_textes`, puis chaque couple avec la probabilité de l'union (spécification),
    indépendamment : le plan que les tests d'inclusion vérifient pour `pool`. Rend les estimations et la précision brute
    large de L0 (moyenne des couples tirés, sans poids)."""
    pop, table, par_langue = contexte
    res = []
    for i in indices:
        g = pop.graine * 100000 + i
        retenus, _ = pool.selectionner_textes(pop.textes, pop.attendus.__getitem__, par_langue, SANS_PLAFOND, g)
        assert Counter(k[0] for k in retenus) == {"en": par_langue, "fr": par_langue}
        alea = random.Random("couples-%d" % g).random
        tires = [cle for k in retenus for cle, p in table["par_texte"][k] if p >= 1 or alea() < p]
        juges = [table["couples"][cle][2] > 0 for cle in tires if table["couples"][cle][3]]
        res.append((estimation_directe(table, pop.ensemble, retenus, tires), sum(juges) / len(juges)))
    return res


def repetitions_de_reference(pop, table, par_langue):
    """({cellule: [valeurs par répétition]}, moyenne de la précision brute) sur R_EST répétitions."""
    estimees, brutes = {}, []
    for lot in en_parallele(_tirages_de_reference, (pop, table, par_langue), R_EST):
        for valeurs, brute in lot:
            brutes.append(brute)
            for cellule, v in valeurs.items():
                estimees.setdefault(cellule, []).append(v)
    return estimees, math.fsum(brutes) / len(brutes)


def tirage_de_pool(pop, par_langue, graine_de_tirage):
    """Un tirage complet par les fonctions publiques de pool.py."""
    retenus, _ = pool.selectionner_textes(pop.textes, pop.attendus.__getitem__, par_langue, SANS_PLAFOND,
                                          graine_de_tirage)
    echantillon = [(k + (c["notation"],), c) for k in retenus
                   for c in pool.pool_du_texte(k, pop.listes[k], pop.univers_k, graine_de_tirage)]
    assert all(c["probabilite"] == pop.pi[cle] for cle, c in echantillon)
    return retenus, echantillon


def comparer_a_estimer(pop, verite, seuils, table, retenus, echantillon):
    """`estimer` et `estimation_directe` donnent les mêmes précisions et les mêmes totaux sur un tirage, toutes cellules."""
    attendu = estimation_directe(table, pop.ensemble, retenus, [cle for cle, _ in echantillon])
    lignes = estimation_pool.estimer(couples_joints(pop, echantillon, verite), [{"langue": k[0]} for k in retenus],
                                     seuils=list(seuils), ensemble_commun=dict(pop.ensemble))
    obtenu = {(x["systeme"], x["seuil"], x["langue"]): (x["precision_stricte"], x["precision_large"],
                                                       x["justes_estimes_larges"])
              for x in lignes if x["langue"] != "globale_somme_brute"}
    assert set(obtenu) == set(attendu)
    for cellule, valeurs in attendu.items():
        for a, b in zip(valeurs, obtenu[cellule]):
            assert (a is None and b is None) or b == pytest.approx(a, abs=1e-9), (cellule, valeurs, obtenu[cellule])


def test_estimateur_tous_textes_annotes(graine):
    """Cas limite : tous les textes de l'ensemble commun sont annotés, seul reste le tirage des couples (Horvitz-Thompson
    du § 3.2) ; |biais| <= 0,01. `estimer` est comparé au calcul direct sur trois tirages de pool."""
    pop = Population(graine)
    verite = verites(pop)
    table = table_de(pop, verite, SEUILS)
    for i in range(3):
        retenus, echantillon = tirage_de_pool(pop, 12, graine * 100000 + i)
        assert len(retenus) == len(pop.textes)
        comparer_a_estimer(pop, verite, SEUILS, table, retenus, echantillon)
    estimees, _ = repetitions_de_reference(pop, table, 12)
    res = biais(vraies_valeurs(pop, verite), estimees, "tous les textes annotés :")
    print("biais max, tous les textes annotés :\n" + resume_biais(res))
    hors = [x for x in res if abs(x[0]) > BIAIS_MAX]
    assert not hors, "%d cellule(s) sur %d au-delà de %s :\n%s" % (len(hors), len(res), BIAIS_MAX, resume_biais(hors))


@pytest.mark.parametrize("cas", ["libre", "plafonnee"])
def test_estimateur_cellules_vides_et_biais_a_petit_nombre_de_textes(request, graine, cas):
    """`estimer` sur les tirages (6 textes par langue, ou moins au plafond) : au plus 1 % de répétitions vides par cellule.
    Le biais est rapporté, pas jugé à cette taille (critère (b) : voir le balayage)."""
    sim = request.getfixturevalue(cas)
    vraies, estimees = estimations(sim)
    res = biais(vraies, estimees, "%s, graine %d :" % (cas, graine))
    print("biais %s, k_L = %s : moyenne |b| %.4f, max %.4f\n%s" % (
        cas, quotas_spec(sim, PAR_LANGUE, sim.plafond), *moyenne_et_max(res), resume_biais(res)))


def moyenne_et_max(res):
    absolus = [abs(x[0]) for x in res]
    return math.fsum(absolus) / len(absolus), max(absolus)


# ------------------------------------------------------------------ 6 bis. biais du ratio selon le nombre de textes
_BALAYAGES = {}


def balayage(graine):
    """{textes annotés par langue: biais, écart de la précision brute (L0, globale, large), population...}."""
    if graine not in _BALAYAGES:
        res = {}
        for par_langue, copies in TAILLES_BALAYAGE:
            pop = Population(graine, copies=copies)
            assert pop.ensemble == {"en": 12 * copies, "fr": 12 * copies}
            verite = verites(pop)
            table = table_de(pop, verite, SEUILS_BALAYAGE)
            estimees, brute = repetitions_de_reference(pop, table, par_langue)
            vraies = vraies_valeurs(pop, verite, SEUILS_BALAYAGE)
            res[par_langue] = {
                "biais": biais(vraies, estimees, "balayage %d textes, graine %d :" % (par_langue, graine)),
                "brut": brute - vraies["L0", SEUILS_BALAYAGE[-1], "globale"][1],
                "vraies": vraies, "pop": pop, "verite": verite, "table": table}
        _BALAYAGES[graine] = res
    return _BALAYAGES[graine]


def rapport_balayage(res):
    return "\n".join("  %d/%d textes par langue%s : moyenne |biais| %.4f, max %.4f, %d cellules sur %d au-delà de 0,01" % (
        n, res[n]["pop"].ensemble["fr"], " (pilote, non jugé)" if n == PILOTE else "",
        *moyenne_et_max(res[n]["biais"]), sum(abs(x[0]) > BIAIS_MAX for x in res[n]["biais"]), len(res[n]["biais"]))
        for n, _ in TAILLES_BALAYAGE)


def test_biais_du_ratio_decroit_avec_le_nombre_de_textes(graine):
    """(b) Positif, et (c) : 6/12, 10/24, 60/120 sur la même population répliquée (même précision vraie)."""
    res = balayage(graine)
    assert res[6]["vraies"].keys() == res[60]["vraies"].keys()
    for cellule, v in res[6]["vraies"].items():
        assert res[60]["vraies"][cellule][:2] == pytest.approx(v[:2], abs=1e-12)
    print("balayage, graine %d :\n%s\npilote, pires cellules :\n%s"
          % (graine, rapport_balayage(res), resume_biais(res[PILOTE]["biais"])))
    moyennes, maxima = zip(*(moyenne_et_max(res[n]["biais"]) for n, _ in TAILLES_BALAYAGE))
    assert moyennes[0] > moyennes[1] > moyennes[2], rapport_balayage(res)
    assert maxima[0] > maxima[1] > maxima[2], rapport_balayage(res)


def test_biais_du_ratio_a_soixante_textes(graine):
    """(b) Cas limite de la campagne principale (§ 3.2 : 60 textes par langue) : |biais| <= 0,01 dans toute cellule."""
    res = balayage(graine)[60]["biais"]
    hors = [x for x in res if abs(x[0]) > BIAIS_MAX]
    assert not hors, "%d cellule(s) sur %d au-delà de %s :\n%s" % (len(hors), len(res), BIAIS_MAX, resume_biais(hors))


def test_biais_sans_poids_ne_disparait_pas(graine):
    """Négatif : sans les poids 1/pi, l'écart de la précision brute reste au-delà de 0,01 même à 60 textes."""
    res = balayage(graine)
    assert all(abs(res[n]["brut"]) > BIAIS_MAX for n, _ in TAILLES_BALAYAGE), {n: res[n]["brut"] for n in res}


def test_estimer_egal_au_calcul_direct(graine):
    """Lie le balayage à `estimer` : sur un tirage de pool de chaque taille (jusqu'à 120 textes annotés), `estimer` et le
    calcul du test donnent les mêmes valeurs dans toutes les cellules."""
    for n, r in balayage(graine).items():
        retenus, echantillon = tirage_de_pool(r["pop"], n, graine * 100000)
        assert len(retenus) == 2 * n
        comparer_a_estimer(r["pop"], r["verite"], SEUILS_BALAYAGE, r["table"], retenus, echantillon)


def moyennes_de_reference(sim, verite, repetitions):
    """Échantillonneur de référence, écrit d'après le § 3.2 sans code de pool.py : PAR_LANGUE textes au hasard par
    langue, chaque couple tiré avec la probabilité de l'union, ratio de Horvitz-Thompson (liste entière). Renvoie
    {(système, langue, 0 stricte ou 1 large): [précision par répétition]}."""
    alea = random.Random("reference-%d" % sim.graine)
    membres = {k: {} for k in sim.textes}
    for k in sim.textes:
        for s, notations in listes_notations_spec(sim.listes[k], sim.univers_k).items():
            for n in notations:
                membres[k].setdefault(n, []).append(s)
    couples = {k: [(float(sim.pi[k + (n,)]), verite[k + (n,)], membres[k][n]) for n in sorted(membres[k])]
               for k in sim.textes}
    fraction = {lg: sim.ensemble[lg] / PAR_LANGUE for lg in sim.ensemble}
    res = {}
    for _ in range(repetitions):
        sommes = {}
        for lg in sorted(sim.ensemble):
            for k in alea.sample([t for t in sim.textes if t[0] == lg], PAR_LANGUE):
                for p, (reponse, specificite), systemes in couples[k]:
                    if p < 1 and alea.random() >= p:
                        continue
                    for s in systemes:
                        for vue, w in ((lg, 1 / p), ("globale", fraction[lg] / p)):
                            x = sommes.setdefault((s, vue), [0.0, 0.0, 0.0])
                            x[0] += w * (specificite == "adequate")
                            x[1] += w * (reponse == "juste")
                            x[2] += w
        for (s, vue), (stricts, larges, total) in sommes.items():
            res.setdefault((s, vue, 0), []).append(stricts / total)
            res.setdefault((s, vue, 1), []).append(larges / total)
    return res


def test_estimateur_moyenne_egale_a_celle_de_reference(libre):
    """La moyenne d'`estimer` sur les tirages du code égale celle de l'échantillonneur de référence : le biais observé
    avec peu de textes est celui du ratio sur ce plan, s'il n'y a pas d'écart ici."""
    verite = verites(libre)
    _, estimees = estimations(libre)
    reference = moyennes_de_reference(libre, verite, 4 * R_EST)
    ecarts = []
    for (s, lg, i), valeurs in reference.items():
        obtenues = [v[i] for v in estimees[s, SEUILS[-1], lg]]      # liste entière : jamais vide
        m1, m2 = math.fsum(obtenues) / len(obtenues), math.fsum(valeurs) / len(valeurs)
        var = (math.fsum((v - m1) ** 2 for v in obtenues) / (len(obtenues) - 1) / len(obtenues)
               + math.fsum((v - m2) ** 2 for v in valeurs) / (len(valeurs) - 1) / len(valeurs))
        ecarts.append(((m1 - m2) / math.sqrt(var), (s, lg, i), m2, m1))
    assert len(ecarts) == 7 * 3 * 2
    hors = [e for e in ecarts if abs(e[0]) > seuil_z(len(ecarts))]
    assert not hors, sorted(hors, key=lambda e: -abs(e[0]))[:5]


@pytest.mark.parametrize("cas", ["libre", "plafonnee"])
def test_estimateur_totaux_sans_biais(request, graine, cas):
    """(a) Le total de Horvitz-Thompson (justes estimés), sans ratio, est sans biais : écart à la vérité en erreurs types.
    Une cellule vide compte pour 0 (elle n'est pas exclue d'un total)."""
    sim = request.getfixturevalue(cas)
    k_l = quotas_spec(sim, PAR_LANGUE, sim.plafond)
    vraies, estimees = estimations(sim)
    ecarts = []
    for cellule, valeurs in estimees.items():
        # par langue, `estimer` porte sur les textes annotés (fraction k_L / N_L) ; `globale` sur l'ensemble commun
        attendu = vraies[cellule][2] * (1 if cellule[2] == "globale" else k_l[cellule[2]] / sim.ensemble[cellule[2]])
        n = len(valeurs)
        m = math.fsum(v[2] for v in valeurs) / n
        erreur_type = math.sqrt(math.fsum((v[2] - m) ** 2 for v in valeurs) / (n - 1) / n)
        ecarts.append(((m - attendu) / erreur_type, cellule, attendu, m))
    hors = [e for e in ecarts if abs(e[0]) > seuil_z(len(ecarts))]
    assert not hors, sorted(hors, key=lambda e: -abs(e[0]))[:5]


def test_estimateur_sans_poids_est_biaise(libre):
    """Négatif : sans les poids 1/pi (précision brute des couples tirés), le critère de biais est dépassé."""
    vraies, _ = estimations(libre)
    verite = verites(libre)
    somme, n = 0.0, len(libre.echantillons)
    for _, echantillon in libre.echantillons:
        juges = [verite[cle][0] == "juste" for cle, c in echantillon if "L0" in c["rangs"]]
        somme += sum(juges) / len(juges)
    assert abs(somme / n - vraies["L0", 1000, "globale"][1]) > 5 * BIAIS_MAX


@pytest.mark.parametrize("mode,valeur", [("juste", 1.0), ("fausse", 0.0)])
def test_estimateur_cas_limite_tout_juste_ou_tout_faux(libre, mode, valeur):
    estimees = moyennes_estimees(libre, verites(libre, mode), 20)
    assert all(v[0] == valeur and v[1] == valeur for valeurs in estimees.values() for v in valeurs)


def test_intervalles_meme_estimation_qu_estimer(libre):
    """`intervalles` : l'estimation de chaque cellule est celle d'`estimer` (mêmes poids, § 7.3)."""
    verite = verites(libre)
    comparees = 0
    for retenus, echantillon in libre.echantillons[:5]:
        couples = couples_joints(libre, echantillon, verite)
        textes = [{"langue": k[0], "fiche": k[1], "type_de_texte": k[2]} for k in retenus]
        commun = dict(libre.ensemble)
        lignes = {(x["systeme"], x["seuil"], x["langue"]): x for x in estimation_pool.estimer(
            couples, textes, seuils=[10, 1000], ensemble_commun=commun)}
        for c in estimation_pool.intervalles(couples, textes, seuils=[10, 1000], ensemble_commun=commun,
                                             familles=["N"], repliques=2)["lignes"]:
            seuil = 1000 if c["seuil"] is None and c["systeme"] != "O-c" else c["seuil"]
            x = lignes[c["systeme"], seuil, c["langue"]]
            for mesure in ("stricte", "large"):
                assert c[mesure]["estimation"] == pytest.approx(x["precision_" + mesure], abs=1e-12)
                comparees += 1
    assert comparees >= 500


# ------------------------------------------------------------------ 8. § 7.3 : un texte puis un code n'est pas équiprobable
def _texte_puis_code(graine, codes_par_texte, n, repetitions):
    """Le plan écarté : n textes au hasard sans remise, puis un code uniforme dans chacun. Renvoie (tirages par code,
    nombre de codes tirés par valeur de m_t)."""
    alea = random.Random("texte-puis-code-%d" % graine)
    tires, par_m = Counter(), Counter()
    for _ in range(repetitions):
        for t in alea.sample(range(len(codes_par_texte)), n):
            tires[t, alea.randrange(codes_par_texte[t])] += 1
            par_m[codes_par_texte[t]] += 1
    return tires, par_m


def test_texte_puis_code_probabilites_du_protocole(graine):
    """§ 7.3 (rectificatif) : pi = (n/N) x 1/m_t, soit 0,40, 0,133 et 0,040 pour m_t = 1, 3 et 10 quand n/N = 0,4 (N
    textes) ; les textes à un code font 33 % de l'échantillon pour 7 % des codes. Négatif : l'hypothèse des
    probabilités égales est rejetée."""
    codes = [1] * 10 + [3] * 10 + [10] * 10
    repetitions, n = 20000, 12
    tires, par_m = _texte_puis_code(graine, codes, n, repetitions)
    ecarts = [z(tires[t, c], repetitions, 0.4 / m) for t, m in enumerate(codes) for c in range(m)]
    assert max(map(abs, ecarts)) <= seuil_z(len(ecarts))
    assert par_m[1] / (n * repetitions) == pytest.approx(1 / 3, abs=0.005) and sum(codes[:10]) / sum(codes) < 0.072
    egale = n / sum(codes)                              # même pi pour les 140 codes : faux
    assert all(abs(z(tires[t, c], repetitions, egale)) > seuil_z(len(ecarts))
               for t, m in enumerate(codes) if m != 3 for c in range(m))


def test_texte_puis_code_egal_a_codes_constants(graine):
    """Cas limite : quand tous les textes portent le même nombre de codes, ce plan est équiprobable (n x 1 / (N m))."""
    codes = [3] * 30
    tires, _ = _texte_puis_code(graine, codes, 12, 20000)
    ecarts = [z(tires[t, c], 20000, 12 / 90) for t in range(30) for c in range(3)]
    assert max(map(abs, ecarts)) <= seuil_z(len(ecarts))


# ------------------------------------------------------------------ 7. bout en bout : `construire`
def _monter(dossier, graine):
    listes, _, univers_k = entrees_synthetiques(graine)
    textes = sorted(listes)
    ic = dossier / "iconclass"
    for lg in ("fr", "en"):
        (ic / "txt" / lg).mkdir(parents=True)
        (ic / "txt" / lg / ("txt_%s_1.txt" % lg)).write_text(
            "".join("%s|libellé %s %s\n" % (n, lg, n) for n in UNIVERS), encoding="utf-8")
    (ic / "notations.txt").write_text("".join("N %s\n$\n" % n for n in UNIVERS), encoding="utf-8")
    (dossier / "textes.json").write_text(json.dumps(
        [{"k": k[1], "langue": k[0], "positif": "texte factice %d" % k[1], "negatif": None, "indetermine": None}
         for k in textes]), encoding="utf-8")
    systemes = {}
    for s in pool.SOURCES:
        with open(dossier / (s + ".jsonl"), "w", encoding="utf-8") as f, \
                open(dossier / (s + ".textes.jsonl"), "w", encoding="utf-8") as g:
            for k in textes:
                f.writelines(json.dumps(x) + "\n" for x in listes[k][s])
                g.write(json.dumps({"systeme": s, "langue": k[0], "fiche": k[1], "type_de_texte": k[2],
                                    "etat": "complet", "nombre_couples": len(listes[k][s])}) + "\n")
        systemes[s] = str(dossier / (s + ".jsonl"))
    (dossier / "u_tout.txt").write_text("\n".join(UNIVERS) + "\n", encoding="utf-8")
    (dossier / "u_k.txt").write_text("\n".join(sorted(univers_k)) + "\n", encoding="utf-8")
    c5 = dossier / "c5"
    for d in ("echantillon", "feuilles", "etats/E0"):
        (c5 / d).mkdir(parents=True)
    for nom, contenu in (("reference.json", {}), ("echantillon/cle.json", {}), ("echantillon/reemplois.json", []),
                         ("feuilles/fr.json", {"elements": []}), ("feuilles/en.json", {"elements": []}),
                         ("etats/E0/textes_exclus_1412.json", [])):
        (c5 / nom).write_text(json.dumps(contenu), encoding="utf-8")
    return systemes


@pytest.mark.parametrize("plafond", [SANS_PLAFOND, None])
def test_construire_donne_le_meme_tirage(tmp_path, plafond):
    """`construire` (entrées en fichiers) : mêmes textes, mêmes couples que la composition des fonctions publiques, et
    `probabilite_fraction` égale au pi de la spécification."""
    sim = simulation(GRAINE_FIXE, plafond)
    systemes = _monter(tmp_path, GRAINE_FIXE)
    for i in range(3):
        sortie = tmp_path / ("sortie%d" % i)
        rapport = pool.construire(systemes, str(tmp_path / "textes.json"), str(tmp_path / "u_tout.txt"),
                                  str(tmp_path / "u_k.txt"), str(tmp_path / "c5"), str(tmp_path / "iconclass"),
                                  str(sortie), par_langue=PAR_LANGUE, plafond=sim.plafond, graine=sim.graines[i],
                                  sel=bytes(32))
        lignes = [json.loads(l) for l in (sortie / "pool.jsonl").read_text(encoding="utf-8").splitlines()]
        obtenu = {(o["langue"], o["fiche"], o["type_de_texte"], o["notation"]): Fraction(o["probabilite_fraction"])
                  for o in lignes}
        retenus, echantillon = sim.echantillons[i]
        assert set(obtenu) == {cle for cle, _ in echantillon}
        assert all(obtenu[cle] == sim.pi[cle] for cle in obtenu)
        assert sorted((t["langue"], t["fiche"], t["type_de_texte"]) for t in rapport["textes_retenus"]) == sorted(retenus)
