"""Puissance statistique pour le jeu indépendant de sélection contextuelle des sens.
Sans scipy : quantiles normaux par la bibliothèque statistics (Python standard). Graine fixe pour la simulation.
Sorties : tableaux texte. Aucune donnée du projet n'est lue."""
import math, random, statistics
from statistics import NormalDist
N=NormalDist()
def wilson(k,n,z=1.959964):
    p=k/n; d=1+z*z/n
    c=(p+z*z/(2*n))/d; h=z*math.sqrt(p*(1-p)/n+z*z/(4*n*n))/d
    return c-h,c+h
print("== Intervalles de Wilson à 95 % sur le jeu manuel de développement (60 sens fr)")
for lab,k in (("absurdes",28),("douteux",11),("plausibles",21)):
    lo,hi=wilson(k,60); print(f"{lab}: {k}/60 = {k/60:.1%}  [{lo:.1%} ; {hi:.1%}]")
print("accord règle RG3 / manuel : 38/60 = %.1f%%  [%.1f ; %.1f]"%((38/60*100,)+tuple(100*x for x in wilson(38,60))))
print("RG3 repère 23/28 absurdes : %.1f%%  [%.1f ; %.1f]"%((23/28*100,)+tuple(100*x for x in wilson(23,28))))
print()
def n_mcnemar(delta,d,alpha=0.05,power=0.8):
    # approximation de Connor (1987) : d = part de paires discordantes, delta = p_A - p_B
    za=N.inv_cdf(1-alpha/2); zb=N.inv_cdf(power)
    return ((za*math.sqrt(d)+zb*math.sqrt(d-delta**2))/delta)**2
print("== Nombre d'occurrences appariées (test de McNemar, bilatéral) pour détecter un écart delta, d = part de paires discordantes")
print("alpha, puissance, effet de plan (deff) appliqué ensuite : deff = 1+(m-1)*rho, m occurrences par texte, rho corrélation intra-texte")
for alpha,power in ((0.05,0.8),(0.01,0.9)):
    print(f"-- alpha={alpha}, puissance={power}")
    print("delta \\ d      0.20     0.30     0.40")
    for delta in (0.05,0.08,0.10,0.15):
        row=[]
        for d in (0.2,0.3,0.4):
            if d<=delta**2: row.append("   -   "); continue
            row.append("%7d"%math.ceil(n_mcnemar(delta,d,alpha,power)))
        print(f"{delta:5.2f}        "+"  ".join(row))
print()
print("deff pour m=5, rho=0.10 ->",1+4*0.10," ; m=5, rho=0.25 ->",1+4*0.25)
# Ecart minimal détectable pour n donné (alpha=0.05, puissance 0.8) ; recherche par dichotomie
def mde(n,d,alpha=0.05,power=0.8):
    lo,hi=0.001,math.sqrt(d)-1e-6
    for _ in range(60):
        mid=(lo+hi)/2
        if n_mcnemar(mid,d,alpha,power)>n: lo=mid
        else: hi=mid
    return hi
print("== Ecart minimal détectable (alpha=0.05, puissance 0.8), n occurrences effectives = n/deff")
for n in (60,200,400,600,900,1000,1200,2000):
    print(f"n={n:5d}  deff1.0: d0.3 -> {mde(n,0.3):.3f} ; deff1.4: -> {mde(n/1.4,0.3):.3f} ; deff2.0 -> {mde(n/2.0,0.3):.3f}")
# Simulation d'un accord entre annotateurs : alpha de Krippendorff nominal attendu vs taille (erreur standard approchée par bootstrap)
random.seed(20261214)
def kalpha_nominal(pairs):
    # deux annotateurs, labels nominaux ; alpha = 1 - Do/De
    n=len(pairs); Do=sum(1 for a,b in pairs if a!=b)/n
    labs=[x for p in pairs for x in p]; m=len(labs)
    from collections import Counter
    c=Counter(labs); De=1-sum(v*(v-1) for v in c.values())/(m*(m-1))
    return 1-Do/De if De>0 else float('nan')
def simulate(nitems,agree=0.85,k=3):
    pairs=[]
    for _ in range(nitems):
        a=random.choices(range(k),weights=[.5,.3,.2])[0]
        b=a if random.random()<agree else random.choice([x for x in range(k) if x!=a])
        pairs.append((a,b))
    return pairs
print()
print("== Précision de l'alpha de Krippendorff (2 annotateurs, 3 classes 50/30/20, accord brut 85 %), 400 simulations")
for n in (100,300,600,1500):
    vals=sorted(kalpha_nominal(simulate(n)) for _ in range(400))
    print(f"items={n:5d}  alpha moyen {statistics.mean(vals):.3f}  intervalle empirique 95 % [{vals[10]:.3f} ; {vals[389]:.3f}]")

print()
print("== Effet sur la précision du codage : 300 couples (QUALIFICATION_HUMAINE § 1), part de paires discordantes faible (le classement ne change que quelles preuves sont mises en avant)")
for d in (0.05,0.10,0.20):
    print(f"d={d:.2f}: ecart minimal détectable n=300 deff1.0 -> {mde(300,d):.3f} ; deff2.0 (couples groupés par texte) -> {mde(150,d):.3f}")
