"""Bootstrap par cas (grappe) sur le classement manuel de développement (60 sens fr), graine fixe.
Entrée : classement_manuel.json (lecture seule). Sortie : IC 95 % de la part d'absurdes, avec rééchantillonnage des 10 cas."""
import json,random,collections,sys
random.seed(20261214)
d=[x for x in json.load(open(sys.argv[1])) if x['cle'][0]=='fr']
byc=collections.defaultdict(list)
for x in d: byc[x['cle'][1]].append(x['classe'])
cases=list(byc)
def share(sample):
    n=sum(len(byc[c]) for c in sample); k=sum(sum(1 for y in byc[c] if y=='absurde') for c in sample)
    return k/n
vals=sorted(share([random.choice(cases) for _ in cases]) for _ in range(5000))
print("part d'absurdes observée : %.3f ; IC95 bootstrap par cas [%.3f ; %.3f] (10 cas)"%(share(cases),vals[125],vals[4874]))
print("cas :",{c:len(v) for c,v in byc.items()})
