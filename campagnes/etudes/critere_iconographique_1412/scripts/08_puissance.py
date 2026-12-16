"""Puissance et effectifs pour la vérification de l'E3 « pur » (sens seul) sur descriptions nouvelles. Calculs exacts (binomiale), Connor (McNemar),
Hanley-McNeil (AUC), simulation (kappa). Les valeurs vraies supposées sont des hypothèses de conception, tirées de X7.1 puis dégradées ; elles ne sont
pas des résultats. Python : calcul hors moteur. usage : python3 -I 08_puissance.py <sortie.json>"""
import json, sys, math, random
from statistics import NormalDist
OUT = sys.argv[1]
Z = NormalDist().inv_cdf
def binom_sf(x, n, p):  # P(X >= x)
    return sum(math.comb(n, j)*p**j*(1-p)**(n-j) for j in range(x, n+1))
def n_exact(p0, p1, power, alpha=0.025, side="ge", nmax=3000):
    """plus petit n tel que le test exact unilatéral (H0 : p = p0) ait la puissance voulue en p1"""
    for n in range(10, nmax):
        if side == "ge":   # H1 : p > p0, on rejette si X >= xc
            xc = next((x for x in range(0, n+2) if binom_sf(x, n, p0) <= alpha), n+1)
            if xc <= n and binom_sf(xc, n, p1) >= power: return n, xc
    return None, None
res = {"hypotheses": "p vrai de conception ; deff = effet de plan (grappes : fiche/texte) ; X7.1 : deff observé ≈ 2 pour la spécificité (bootstrap par fiche contre binomial)"}
# 1. sensibilité : H0 S <= 0.85
res["sensibilite"] = {}
for p1 in (0.98, 0.95, 0.92):
    for pw in (0.8, 0.9):
        n, xc = n_exact(0.85, p1, pw)
        res["sensibilite"][f"S_vraie={p1}|puissance={pw}"] = {"n_sens_corrects": n, "rejette_si_au_moins": xc, "avec_deff_1.3": math.ceil(n*1.3) if n else None, "avec_deff_1.5": math.ceil(n*1.5) if n else None}
# 2. spécificité : H0 Sp <= 0.50, symétrique : sur les appuis erronés, 'E3 pas oui'
res["specificite"] = {}
for p1 in (0.75, 0.65, 0.60):
    for pw in (0.8, 0.9):
        n, xc = n_exact(0.50, p1, pw)
        res["specificite"][f"Sp_vraie={p1}|puissance={pw}"] = {"n_appuis_errones": n, "avec_deff_2": math.ceil(n*2) if n else None}
# 3. éléments à annoter selon la prévalence d'appuis corrects
res["effectifs_totaux"] = {}
for l, prev in (("fr", 0.087), ("en", 0.239), ("fr_population", 0.096), ("en_population", 0.178)):
    for n_ok in (60, 100, 150):
        res["effectifs_totaux"][f"{l}|prevalence={prev}|appuis_corrects_vises={n_ok}"] = {"appuis_a_classer": math.ceil(n_ok/prev), "elements_(≈1,2 appui/élément)": math.ceil(n_ok/prev/1.2),
            "sens_distincts_corrects_(≈0,75/appui)": math.ceil(n_ok*0.75)}
# 4. McNemar : E3 pur contre E3 en contexte sur les mêmes sens
res["mcnemar"] = {}
for n in (252, 400, 600):
    for d in (0.15, 0.25, 0.35):
        lo, hi = 0.0, d
        for _ in range(60):
            m = (lo+hi)/2
            nn = ((Z(0.975)*math.sqrt(d)+Z(0.8)*math.sqrt(d-m*m))/m)**2
            if nn > n: lo = m
            else: hi = m
        res["mcnemar"][f"n_sens={n}|part_discordante={d}"] = {"ecart_detectable_(puissance 0,8, alpha 0,05 bilat.)": round(hi, 3)}
# 5. AUC (Hanley-McNeil) : SE pour AUC=0.75 / 0.80 selon n_pos = n_neg
def hm_se(A, n1, n2):
    Q1 = A/(2-A); Q2 = 2*A*A/(1+A)
    return math.sqrt((A*(1-A)+(n1-1)*(Q1-A*A)+(n2-1)*(Q2-A*A))/(n1*n2))
res["auc_hanley_mcneil"] = {f"AUC={A}|n_pos=n_neg={n}": {"SE": round(hm_se(A, n, n), 3), "borne_inf_IC95": round(A-1.96*hm_se(A, n, n), 3)} for A in (0.75, 0.80) for n in (100, 150, 250, 400)}
# 6. kappa (simulation) : demi-largeur IC95 bootstrap pour n sens, marges oui = 0.40, accord brut visé 0.88
rng = random.Random(20261214)
def sim_kappa(n, po=0.88, pi=0.40, reps=300, B=300):
    hw = []; ks = []
    for _ in range(reps):
        a = []; b = []
        for _ in range(n):
            x = rng.random() < pi; y = x if rng.random() < po else (not x)
            a.append(x); b.append(y)
        def kap(a, b):
            m = len(a); p = sum(u == v for u, v in zip(a, b))/m; pa = sum(a)/m; pb = sum(b)/m; pe = pa*pb+(1-pa)*(1-pb)
            return (p-pe)/(1-pe) if pe < 1 else 1.0
        k0 = kap(a, b); ks.append(k0)
        bs = []
        for _ in range(B):
            idx = [rng.randrange(n) for _ in range(n)]; bs.append(kap([a[i] for i in idx], [b[i] for i in idx]))
        bs.sort(); hw.append((bs[int(.975*B)]-bs[int(.025*B)])/2)
    return round(sum(ks)/len(ks), 3), round(sum(hw)/len(hw), 3)
res["kappa_simulation_accord_brut_0.88_marge_oui_0.40"] = {f"n={n}": dict(zip(("kappa_moyen", "demi_largeur_IC95"), sim_kappa(n))) for n in (150, 250, 400)}
json.dump(res, open(OUT, "w"), ensure_ascii=False, indent=1); print(json.dumps(res, ensure_ascii=False, indent=1))
