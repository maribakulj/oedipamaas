"""Estimateurs, intervalles et règles de décision du protocole d'analyse (PROTOCOLE_ANALYSE.md), fixés AVANT tout retour.

Spécification : docs/CONTRE_ANNOTATION_HUMAINE.md § 3.2, § 3.3, § 4.1 à § 4.5, annexe C ; décisions du 20/12 : CAH.Q10 (critère),
CAH.Q13 (troisième lecteur, résultats du premier lecteur), CAH.Q14 (variance en grappes). Bibliothèque standard seule.

Unité d'analyse : un dict {id, w, e, grappes: {nom: clé}, ...} où w = 1/π_i (clé de tirage), e = 1 si l'étiquette finale des agents
diffère de la référence, 0 sinon. Les doublons du test-retest ne sont jamais des unités (la première présentation fait foi).
"""
import math

Z95 = 1.959963984540054          # quantile 0,975 de la loi normale (annexe C : z = 1,96)
Z95_UNILATERAL = 1.6448536269514722   # quantile 0,95 : borne unilatérale à 95 % (lecture de CAH.Q10 rapportée à côté, jamais décisive)
NS = "ne_sait_pas"               # sentinelle : lecteur ayant coché ne_sait_pas (§ 3.3)


# ---------------------------------------------------------------------------------------------------------------------
# loi bêta (pour Clopper–Pearson avec des tailles effectives non entières)
# ---------------------------------------------------------------------------------------------------------------------
def _betacf(a, b, x):
    """Fraction continue de la bêta incomplète (algorithme de Lentz)."""
    tiny = 1e-300
    qab, qap, qam = a + b, a + 1.0, a - 1.0
    c, d = 1.0, 1.0 - qab * x / qap
    d = 1.0 / (d if abs(d) > tiny else tiny)
    h = d
    for m in range(1, 500):
        m2 = 2 * m
        aa = m * (b - m) * x / ((qam + m2) * (a + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > tiny else tiny)
        c = 1.0 + aa / c
        c = c if abs(c) > tiny else tiny
        h *= d * c
        aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2))
        d = 1.0 + aa * d
        d = 1.0 / (d if abs(d) > tiny else tiny)
        c = 1.0 + aa / c
        c = c if abs(c) > tiny else tiny
        delta = d * c
        h *= delta
        if abs(delta - 1.0) < 1e-15:
            break
    return h


def betainc(a, b, x):
    """Fonction bêta incomplète régularisée I_x(a, b)."""
    if x <= 0.0:
        return 0.0
    if x >= 1.0:
        return 1.0
    ln_bt = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log1p(-x)
    bt = math.exp(ln_bt)
    if x < (a + 1.0) / (a + b + 2.0):
        return bt * _betacf(a, b, x) / a
    return 1.0 - bt * _betacf(b, a, 1.0 - x) / b


def quantile_beta(q, a, b):
    """x tel que I_x(a, b) = q (dichotomie ; 200 itérations, précision de la machine)."""
    lo, hi = 0.0, 1.0
    for _ in range(200):
        mid = (lo + hi) / 2
        if betainc(a, b, mid) < q:
            lo = mid
        else:
            hi = mid
    return (lo + hi) / 2


# ---------------------------------------------------------------------------------------------------------------------
# intervalles (annexe C et § 4.3)
# ---------------------------------------------------------------------------------------------------------------------
def wilson(p, n, z=Z95):
    """Wilson : centre (p + z²/2n)/(1 + z²/n) ; demi-largeur z·√(p(1−p)/n + z²/4n²)/(1 + z²/n), n = taille effective."""
    if n <= 0:
        return (0.0, 1.0)
    d = 1.0 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))


def clopper_pearson(k, n, alpha=0.05):
    """Clopper–Pearson bilatéral exact (k, n réels admis : taille effective). k = 0 : borne haute 1 − (α/2)^(1/n) (annexe C)."""
    if n <= 0:
        return (0.0, 1.0)
    a2 = alpha / 2
    if k <= 0:
        return (0.0, 1.0 - a2 ** (1.0 / n))
    if k >= n:
        return (a2 ** (1.0 / n), 1.0)
    return (quantile_beta(a2, k, n - k + 1), quantile_beta(1 - a2, k + 1, n - k))


def intervalle_95(k_eff, n_eff, k_brut=None, n_brut=None, z=Z95, alpha=0.05):
    """Règle fixée d'avance (§ 4.3) : Clopper–Pearson quand k = 0, k = n ou k < 5 ; Wilson sinon ; toujours à la taille effective.
    `k_brut`, `n_brut` : comptes non pondérés (k = n ou k = 0 se lisent sur eux). `z`, `alpha` : par défaut l'intervalle bilatéral à 95 %
    (annexe C) ; (Z95_UNILATERAL, 0,10) donne la borne unilatérale à 95 %, seulement rapportée (JOURNAL.md, entrée 7, point 2).
    Retourne (bas, haut, méthode)."""
    kb = k_eff if k_brut is None else k_brut
    nb = n_eff if n_brut is None else n_brut
    if kb == 0 or kb == nb or k_eff < 5:
        lo, hi = clopper_pearson(k_eff, n_eff, alpha)
        return lo, hi, "Clopper-Pearson"
    lo, hi = wilson(k_eff / n_eff, n_eff, z)
    return lo, hi, "Wilson"


# ---------------------------------------------------------------------------------------------------------------------
# estimateur pondéré et variance en grappes (CAH.Q14)
# ---------------------------------------------------------------------------------------------------------------------
def proportion_ponderee(unites):
    """p̂ = Σ w e / Σ w (estimateur par les poids, § 4.2) ; None si le domaine est vide."""
    W = sum(u["w"] for u in unites)
    if W <= 0:
        return None
    return sum(u["w"] * u["e"] for u in unites) / W


def _totaux_par_grappe(unites, p, W, cle):
    """Totaux des scores linéarisés u_i = w_i (e_i − p̂) / Σw par grappe (la linéarisation du rapport p̂ = Σwe/Σw)."""
    t = {}
    for u in unites:
        g = cle(u)
        t[g] = t.get(g, 0.0) + u["w"] * (u["e"] - p) / W
    return t


def variance_une_voie(unites, cle):
    """Variance d'un rapport avec corrélation arbitraire à l'intérieur de chaque grappe (estimateur « sandwich » de Liang–Zeger,
    avec les poids) : V = G/(G−1) Σ_g T_g², T_g = total des scores de la grappe g. Domaine : les grappes du domaine
    seulement (G = nombre de grappes contenant au moins un élément du domaine) ; sans correction de population finie
    (prudent). Retourne (V, G) ; V = None si G < 2."""
    p = proportion_ponderee(unites)
    if p is None:
        return None, 0
    W = sum(u["w"] for u in unites)
    t = _totaux_par_grappe(unites, p, W, cle)
    G = len(t)
    if G < 2:
        return None, G
    return G / (G - 1) * sum(x * x for x in t.values()), G


def variance_deux_voies(unites, cle1, cle2):
    """Grappes croisées (texte × famille de notations ; Cameron, Gelbach et Miller 2011) : V = V1 + V2 − V12, V12 étant la
    variance par la grappe d'intersection. Peut être négative en petit échantillon : alors non retenue (None)."""
    v1, _ = variance_une_voie(unites, cle1)
    v2, _ = variance_une_voie(unites, cle2)
    v12, _ = variance_une_voie(unites, lambda u: (cle1(u), cle2(u)))
    if v1 is None or v2 is None or v12 is None:
        return None
    v = v1 + v2 - v12
    return v if v > 0 else None


def variances_candidates(unites, noms_grappes, croiser=True):
    """Toutes les variances du protocole : élément seul (singletons), chaque grappe, et, pour deux grappes, leur croisement
    (`croiser` ; PROTOCOLE_ANALYSE.md § 7 : c5 seulement). Retourne {nom: (V, G)}."""
    res = {"element": variance_une_voie(unites, lambda u: u["id"])}
    for nom in noms_grappes:
        res[nom] = variance_une_voie(unites, lambda u, nom=nom: u["grappes"][nom])
    if croiser and len(noms_grappes) == 2:
        a, b = noms_grappes
        v = variance_deux_voies(unites, lambda u: u["grappes"][a], lambda u: u["grappes"][b])
        res[a + "x" + b] = (v, None)
    return res


def effectif_structurel(unites, nom_grappe, rho):
    """n_eff sans issue observée (quand p̂ = 0 ou 1, où la variance linéarisée est nulle) : n / (deff poids × deff grappes),
    deff poids = 1 + CV²(w) = n Σw² / (Σw)² (Kish), deff grappes = 1 + (m̄ − 1) ρ (§ 4.5) avec ρ de sensibilité."""
    n = len(unites)
    W = sum(u["w"] for u in unites)
    kish = n * sum(u["w"] ** 2 for u in unites) / (W * W)
    G = len({u["grappes"][nom_grappe] for u in unites})
    mbar = n / G
    return n / (kish * (1 + (mbar - 1) * rho))


def estimer(unites, noms_grappes, rho_sans_issue=0.25, croiser=True):
    """Estimation d'un taux d'erreur sur un domaine : p̂, variance retenue (la PLUS GRANDE des variances candidates : prudence
    fixée d'avance), taille effective, intervalle à 95 %. Retourne un dict (toutes les variances candidates y sont)."""
    n = len(unites)
    if n == 0:
        return {"n": 0, "p": None, "ic_bas": None, "ic_haut": None, "methode": "domaine vide"}
    p = proportion_ponderee(unites)
    k_brut = sum(1 for u in unites if u["e"] == 1)
    cands = variances_candidates(unites, noms_grappes, croiser)
    valides = {nom: v[0] for nom, v in cands.items() if v[0] is not None}
    res = {"n": n, "k_brut": k_brut, "p": p, "variances": {nom: v[0] for nom, v in cands.items()},
           "grappes": {nom: v[1] for nom, v in cands.items() if v[1] is not None}}
    if 0 < p < 1 and valides and max(valides.values()) > 0:
        nom_max = max(valides, key=lambda nm: (valides[nm], nm))
        v = valides[nom_max]
        n_eff = min(float(n), p * (1 - p) / v)       # plafonné à n : jamais plus d'information que d'éléments
        res.update({"variance_retenue": v, "grappe_retenue": nom_max, "n_eff": n_eff, "origine_n_eff": "issue observée"})
    else:
        # p̂ = 0 ou 1 (ou variance indéfinie) : taille effective de structure, ρ de sensibilité (§ 4.5)
        nom = noms_grappes[0]
        n_eff = min(float(n), effectif_structurel(unites, nom, rho_sans_issue))
        res.update({"variance_retenue": None, "grappe_retenue": None, "n_eff": n_eff, "origine_n_eff": "structure, rho=%.2f" % rho_sans_issue})
    k_eff = p * res["n_eff"]
    lo, hi, meth = intervalle_95(k_eff, res["n_eff"], k_brut, n)
    lo_u, _, _ = intervalle_95(k_eff, res["n_eff"], k_brut, n, Z95_UNILATERAL, 0.10)
    res.update({"deff": n / res["n_eff"], "ic_bas": lo, "ic_haut": hi, "methode": meth, "ic_bas_unilateral": lo_u})
    return res


# ---------------------------------------------------------------------------------------------------------------------
# CAH.Q10
# ---------------------------------------------------------------------------------------------------------------------
def critere_q10(estimation_accords, seuil=0.05):
    """CAH.Q10 (décision du 20/12) : si la borne basse de l'intervalle bilatéral à 95 % du taux d'erreur sur les ACCORDS entre
    agents dépasse 5 % (strictement), réviser la consigne et réannoter. Les intervalles sont publiés dans tous les cas.
    Lecture retenue (orchestrateur, 20/12 ; JOURNAL.md entrée 7, point 2) : la borne basse de l'intervalle BILATÉRAL ; la borne unilatérale
    à 95 % est rapportée à côté (`borne_basse_unilaterale`, `declencherait_en_unilateral`), sans jamais déclencher.
    Retourne {declenche, borne_basse, seuil, ...}. Un domaine vide ne déclenche rien et est signalé."""
    if estimation_accords.get("p") is None:
        return {"declenche": False, "borne_basse": None, "seuil": seuil, "note": "domaine vide : critère non évaluable"}
    uni = estimation_accords.get("ic_bas_unilateral")
    return {"declenche": estimation_accords["ic_bas"] > seuil, "borne_basse": estimation_accords["ic_bas"], "seuil": seuil,
            "borne_basse_unilaterale": uni, "declencherait_en_unilateral": (uni > seuil) if uni is not None else None}


def pouvoir_q10(n_eff, p_vrai, seuil=0.05):
    """Probabilité exacte (loi binomiale, n_eff arrondi à l'entier) que la borne basse dépasse le seuil quand le taux vrai vaut
    p_vrai ; mêmes règles d'intervalle que `intervalle_95` (échelle sans poids : approximation du pouvoir réel)."""
    n = int(round(n_eff))
    tot = 0.0
    for k in range(n + 1):
        pmf = math.comb(n, k) * p_vrai ** k * (1 - p_vrai) ** (n - k)
        lo, _, _ = intervalle_95(k, n)
        if lo > seuil:
            tot += pmf
    return tot


def pouvoir_q10_plan(unites, p_vrai, noms_grappes, n_sim=600, croiser=True, seuil=0.05, graine=None):
    """Pouvoir du critère Q10 SUR LE PLAN RÉEL : probabilité, estimée par simulation (Monte-Carlo, n_sim tirages, erreur-type ≤ 0,5/√n_sim),
    que la borne basse bilatérale dépasse `seuil` quand chaque accord de l'échantillon se trompe indépendamment avec la probabilité
    `p_vrai` (taux d'erreur vrai uniforme, ρ = 0 : optimiste si les erreurs sont corrélées dans une grappe), avec les poids, les grappes et
    l'estimateur du protocole (`estimer`). Contrairement à `pouvoir_q10` (binomiale à n_eff donné), tient compte de la variance des poids.
    `unites` : unités {id, w, grappes} (e ignoré). Retourne (pouvoir, deff moyen)."""
    import random
    rng = random.Random("%s|pouvoir|%s|%d" % (graine or GRAINE_BOOTSTRAP, repr(p_vrai), len(unites)))
    decl, deffs = 0, []
    for _ in range(n_sim):
        u = [dict(x, e=int(rng.random() < p_vrai)) for x in unites]
        est = estimer(u, noms_grappes, croiser=croiser)
        if est.get("p") is None:
            continue
        deffs.append(est["deff"])
        if critere_q10(est, seuil)["declenche"]:
            decl += 1
    return decl / n_sim, (sum(deffs) / len(deffs) if deffs else None)


# ---------------------------------------------------------------------------------------------------------------------
# référence humaine finale (§ 3.2 dispositif A, § 3.3, CAH.Q13)
# ---------------------------------------------------------------------------------------------------------------------
def reference_finale(a, h1, h2=None, h3=None, h4=None):
    """Référence humaine d'un élément et façon dont elle est obtenue.

    a : étiquette finale des agents. h1 : lecture de H1 (étiquette, NS, jamais None : H1 lit tout l'échantillon). h2 : None si H2
    n'a pas lu l'élément, NS ou étiquette. h3 : lecteur indépendant à l'aveugle (None = n'a pas lu). h4 : arbitre de dernier recours.
    Règles :
      H1 = agents, H2 n'a pas lu ou H2 = agents            -> agents (H1 et agents d'accord)
      H1 ≠ agents, H2 = agents                              -> agents (H2 confirme les agents contre H1)         § 3.2
      H1 ≠ agents, H2 = H1                                  -> H1 (H2 confirme H1)                                § 3.2
      H1 NS, H2 = agents                                    -> agents (H2 tient lieu de premier lecteur humain)   § 3.3
      tout autre cas où H2 a lu (H1 = agents ≠ H2 ; trois lectures différentes ; NS non résolu) -> H3 à l'aveugle, sa
        PREMIÈRE lecture est la référence (CAH.Q13 ; § 3.2 « cas non couvert »)
      H3 absent ou NS -> H4 s'il existe ; sinon « non tranché » : référence = agents (jamais H2 d'office, § 3.2), l'élément reste
        distinct ; si tous les lecteurs ont répondu NS (H3 compris), l'élément sort de l'estimateur principal (§ 3.3).
    Retourne (référence ou None, statut)."""
    def fin(motif):
        if h3 not in (None, NS):
            return h3, "h3:" + motif
        if h4 not in (None, NS):
            return h4, "h4:" + motif
        if h3 == NS and h1 == NS and h2 in (None, NS):
            return None, "hors_estimateur"
        return a, "non_tranche:" + motif

    if h1 == NS:
        if h2 == a:
            return a, "h2_confirme_agents"
        return fin("h1_ns")
    if h1 == a:
        if h2 is None or h2 == NS or h2 == a:
            return a, "h1_agents"
        return fin("h1_agents_h2_autre")
    # h1 est une étiquette différente des agents
    if h2 == a:
        return a, "h2_confirme_agents"
    if h2 == h1:
        return h1, "h2_confirme_h1"
    return fin("trois_lectures" if h2 not in (None, NS) else "h2_absent_ou_ns")


# ---------------------------------------------------------------------------------------------------------------------
# accord (κ de Cohen pondéré, § 4.4)
# ---------------------------------------------------------------------------------------------------------------------
def kappa_cohen(paires, poids=None):
    """κ = (p_o − p_e)/(1 − p_e), avec p_o et p_e pondérés (annexe C). `paires` : liste de (x, y) ; None si p_e = 1."""
    if poids is None:
        poids = [1.0] * len(paires)
    W = sum(poids)
    po = sum(w for (x, y), w in zip(paires, poids) if x == y) / W
    cats = {x for x, _ in paires} | {y for _, y in paires}
    pe = sum((sum(w for (x, _), w in zip(paires, poids) if x == c) / W) * (sum(w for (_, y), w in zip(paires, poids) if y == c) / W)
             for c in cats)
    if pe >= 1.0:
        return None
    return (po - pe) / (1 - pe)


def kappa_table(table):
    """κ de Cohen depuis un tableau croisé {(x, y): poids} (poids = effectifs ou poids de population, annexe C). Retourne
    (κ ou None si p_e = 1 ou tableau vide, accord observé p_o ou None)."""
    tot = sum(table.values())
    if tot <= 0:
        return None, None
    po = sum(v for (x, y), v in table.items() if x == y) / tot
    cats = {x for x, _ in table} | {y for _, y in table}
    pe = sum((sum(v for (x, _), v in table.items() if x == c) / tot) * (sum(v for (_, y), v in table.items() if y == c) / tot) for c in cats)
    if pe >= 1.0:
        return None, po
    return (po - pe) / (1 - pe), po


def krippendorff_alpha_nominal(paires):
    """α de Krippendorff (nominal) pour deux lecteurs sans valeur manquante (§ 4.4, entre humains) : α = 1 − (n − 1) Σ_{c≠k} o_ck / Σ_{c≠k} n_c n_k,
    o = matrice de coïncidence (chaque paire compte deux fois), n_c = marges, n = 2 × nombre de paires. None si le dénominateur est nul."""
    if not paires:
        return None
    n = 2 * len(paires)
    marges, o_hors_diag = {}, 0
    for x, y in paires:
        marges[x] = marges.get(x, 0) + 1
        marges[y] = marges.get(y, 0) + 1
        if x != y:
            o_hors_diag += 2
    den = sum(marges[c] * marges[k] for c in marges for k in marges if c != k)
    if den == 0:
        return None
    return 1.0 - (n - 1) * o_hors_diag / den


def sensibilite_specificite(unites_xy, classe):
    """Les agents (x) évalués contre la référence humaine (y) pour une classe : sensibilité = P(x = c | y = c), spécificité =
    P(x ≠ c | y ≠ c), pondérées (§ 4.4). `unites_xy` : liste de (x, y, w). None si le dénominateur est nul."""
    pos = sum(w for x, y, w in unites_xy if y == classe)
    neg = sum(w for x, y, w in unites_xy if y != classe)
    se = sum(w for x, y, w in unites_xy if y == classe and x == classe) / pos if pos > 0 else None
    sp = sum(w for x, y, w in unites_xy if y != classe and x != classe) / neg if neg > 0 else None
    return se, sp


# ---------------------------------------------------------------------------------------------------------------------
# bootstrap par grappes (§ 4.3 : contrôle de sensibilité, 10 000 rééchantillonnages, graine fixée)
# ---------------------------------------------------------------------------------------------------------------------
GRAINE_BOOTSTRAP = "cah-2012-analyse"      # PROTOCOLE_ANALYSE.md § 3 et § 5
N_BOOTSTRAP = 10000


def _percentile(valeurs, q):
    """Quantile par rang le plus proche (valeurs triées) : q dans [0, 1]."""
    v = sorted(valeurs)
    return v[min(len(v) - 1, max(0, int(math.floor(q * len(v)))))]


def bootstrap_taux_stratifie(unites, cle_strate, cle_grappe, B=N_BOOTSTRAP, graine=GRAINE_BOOTSTRAP):
    """Bootstrap stratifié par grappes du taux pondéré p̂ = Σ w e / Σ w : dans chaque strate (cellule du plan), on tire avec remise autant de
    grappes (ici : les éléments de la strate partageant la grappe principale) que la strate en contient ; les poids sont conservés
    (estimateur en rapport). La corrélation entre grappes de strates différentes (un même texte dans deux cellules) n'est pas reproduite :
    l'intervalle est un contrôle, optimiste dans ce cas (PROTOCOLE_ANALYSE.md § 5, point 5). Retourne (bas, haut, n_replicats) au niveau 95 %
    bilatéral (percentiles 2,5 et 97,5), ou None si le domaine est vide."""
    import random
    if not unites:
        return None
    strates = {}
    for u in unites:
        g = strates.setdefault(cle_strate(u), {}).setdefault(cle_grappe(u), [0.0, 0.0])
        g[0] += u["w"] * u["e"]
        g[1] += u["w"]
    strates = [[tuple(v) for _, v in sorted(s.items())] for _, s in sorted(strates.items())]
    rng = random.Random("%s|taux|%d" % (graine, len(unites)))
    est = []
    for _ in range(B):
        num = den = 0.0
        for groupes in strates:
            m = len(groupes)
            for _j in range(m):
                a, b = groupes[rng.randrange(m)]
                num += a
                den += b
        est.append(num / den)
    return _percentile(est, 0.025), _percentile(est, 0.975), len(est)


def bootstrap_kappa(unites_xy, cle_grappe, B=N_BOOTSTRAP, graine=GRAINE_BOOTSTRAP):
    """Bootstrap par grappes (grappe principale, tirage avec remise de toutes les grappes du domaine) du κ pondéré et du κ non pondéré.
    `unites_xy` : liste de (x, y, w, grappe). Retourne {"pondere": (bas, haut), "non_pondere": (bas, haut), "replicats_valides": n} ou None."""
    import random
    if not unites_xy:
        return None
    par_g = {}
    for x, y, w, g in unites_xy:
        t = par_g.setdefault(g, {})
        t[(x, y)] = t.get((x, y), 0.0) + w
    groupes = [par_g[g] for g in sorted(par_g)]
    nb = {}
    for x, y, w, g in unites_xy:
        d = nb.setdefault(g, {})
        d[(x, y)] = d.get((x, y), 0) + 1
    comptes = [nb[g] for g in sorted(par_g)]
    rng = random.Random("%s|kappa|%d" % (graine, len(unites_xy)))
    m = len(groupes)
    kp, kn = [], []
    for _ in range(B):
        tp, tn = {}, {}
        for _j in range(m):
            i = rng.randrange(m)
            for k, v in groupes[i].items():
                tp[k] = tp.get(k, 0.0) + v
            for k, v in comptes[i].items():
                tn[k] = tn.get(k, 0) + v
        a, _ = kappa_table(tp)
        b, _ = kappa_table(tn)
        if a is not None:
            kp.append(a)
        if b is not None:
            kn.append(b)
    out = {"replicats_valides": (len(kp), len(kn))}
    for nom, v in (("pondere", kp), ("non_pondere", kn)):
        out[nom] = (_percentile(v, 0.025), _percentile(v, 0.975)) if v else None
    return out
