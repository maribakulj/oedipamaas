"""Estimateurs du rappel (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.2 : « par texte puis en moyenne pondérée (grappe = texte ; bootstrap
par texte) »). Justification du langage : voir commun.py ; bibliothèque standard.

Unité : le texte. Poids de sondage w = N_strate / n_strate (tirage par strate, tirage/MANIFESTE.json).
  - principal : moyenne pondérée des parts par texte, sur les textes qui ont au moins un code au dénominateur ;
  - secondaire : rapport pondéré des codes (Σ w k / Σ w n) ;
  - brut : k/n sur les codes, sans poids, avec Clopper-Pearson (ignore la grappe et le poids : à lire comme tel).
Intervalle : bootstrap des textes, 10^4 répliques, tiré DANS chaque strate, percentiles 2,5 et 97,5 (sans correction de population
finie)."""
import math
import random

GRAINE = 20261222
REPLIQUES = 10000


def beta_inc_reg(a, b, x):
    """Bêta incomplète régularisée (fraction continue de Lentz)."""
    if x <= 0:
        return 0.0
    if x >= 1:
        return 1.0
    ln = math.lgamma(a + b) - math.lgamma(a) - math.lgamma(b) + a * math.log(x) + b * math.log1p(-x)
    if x > (a + 1) / (a + b + 2):
        return 1.0 - beta_inc_reg(b, a, 1 - x)
    tiny = 1e-300
    c, d = 1.0, 1.0 - (a + b) * x / (a + 1)
    d = 1.0 / (d if abs(d) > tiny else tiny)
    h = d
    for m in range(1, 500):
        for num in (m * (b - m) * x / ((a + 2 * m - 1) * (a + 2 * m)),
                    -(a + m) * (a + b + m) * x / ((a + 2 * m) * (a + 2 * m + 1))):
            d = 1.0 + num * d
            d = 1.0 / (d if abs(d) > tiny else tiny)
            c = 1.0 + num / c
            if abs(c) < tiny:
                c = tiny
            h *= d * c
        if abs(d * c - 1.0) < 1e-14:
            break
    return math.exp(ln) * h / a


def clopper_pearson(k, n, alpha=0.05):
    if n == 0:
        return None
    if not 0 <= k <= n:
        raise ValueError((k, n))

    def quantile(p, a, b):
        lo, hi = 0.0, 1.0
        for _ in range(100):
            m = (lo + hi) / 2
            if beta_inc_reg(a, b, m) < p:
                lo = m
            else:
                hi = m
        return (lo + hi) / 2
    bas = 0.0 if k == 0 else quantile(alpha / 2, k, n - k + 1)
    haut = 1.0 if k == n else quantile(1 - alpha / 2, k + 1, n - k)
    return [bas, haut]


def repliques(strates, graine=GRAINE, n=REPLIQUES):
    """strates : {strate: [textes]} -> liste de répliques, chacune une liste de textes (tirage avec remise dans chaque strate)."""
    r = random.Random(graine)
    cles = sorted(strates)
    return [[t for s in cles for t in r.choices(strates[s], k=len(strates[s]))] for _ in range(n)]


def moyenne(textes, kn, w):
    num = den = 0.0
    for t in textes:
        k, m = kn[t]
        if m:
            num += w[t] * k / m
            den += w[t]
    return num / den if den else None


def rapport(textes, kn, w):
    num = sum(w[t] * kn[t][0] for t in textes)
    den = sum(w[t] * kn[t][1] for t in textes)
    return num / den if den else None


def percentiles(vals):
    v = sorted(x for x in vals if x is not None)
    if not v:
        return None

    def q(p):
        h = (len(v) - 1) * p
        i = int(h)
        return v[i] if i + 1 >= len(v) else v[i] + (h - i) * (v[i + 1] - v[i])
    return [q(0.025), q(0.975)]


def estimer(textes, kn, w, reps):
    """kn : {texte: (k, n)} ; textes : la liste des textes du domaine."""
    k = sum(kn[t][0] for t in textes)
    n = sum(kn[t][1] for t in textes)
    avec = sum(1 for t in textes if kn[t][1])
    out = {'k': k, 'n': n, 'textes_avec_denominateur': avec, 'brut': k / n if n else None, 'clopper_pearson_brut': clopper_pearson(k, n)}
    for nom, f in (('moyenne_par_texte', moyenne), ('rapport_pondere', rapport)):
        pt = f(textes, kn, w)
        vals = [f(rp, kn, w) for rp in reps]
        def_ = [x for x in vals if x is not None]
        ic = percentiles(vals)
        m = sum(def_) / len(def_) if def_ else None
        out[nom] = {'estimation': pt, 'ic95_bootstrap': ic, 'moyenne_des_repliques': m, 'repliques_vides': len(vals) - len(def_)}
        # § 8.4 : moyenne des répliques à moins d'une demi-largeur d'intervalle de l'estimation
        if pt is not None and abs(m - pt) > max((ic[1] - ic[0]) / 2, 1e-12):
            raise SystemExit('contrôle § 8.4 en échec : %s %r %r' % (nom, pt, ic))
    return out
