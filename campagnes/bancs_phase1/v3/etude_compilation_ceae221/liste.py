import sys, json; sys.path.insert(0,'.')
from typologie2 import *
from causes import causes_sans_regle1
from atomes import forme
res, P = charger('c4')
D = {}
for c in res["cas"]:
    if c["adaptateur"]["statut_compilation"] != "compilee":
        ts, rts = types_de_definition(c)
        D[c["id"]] = (sorted(ts), sorted({famille(t) for t in ts}))
with open("liste_paires_types.tsv", "w", encoding="utf-8") as f:
    f.write("cas\tn\tlangue\tref\tstatut_c4\tcompilation\tdefinition\tfamilles\ttypes_fins\tcauses_hors_compilation_litterale\tatomes_manquants_forme_defectueuse\n")
    for p in sorted(omissions(P), key=lambda p: (p['langue'], p['k'])):
        if p['comp'] == 'compilee': continue
        ts, fs = D[p['k'][0]]
        cs = sorted(causes_sans_regle1(p, "litterale"))
        at = [x['atome'] for x in (p['cp'] or {}).get('atomes', []) if not x.get('satisfait')]
        fd = sorted({re.sub(r" \(.*", "", forme(a, p['k'][0])) for a in at} - {x for x in {forme(a, p['k'][0]).split(' (')[0] for a in at} if x.startswith(("ordinaire", "role_", "relation_"))})
        f.write("\t".join([p['k'][0], p['k'][1], p['langue'], p['ref'], p['st'], p['comp'], p['a']['net'], " | ".join(fs), " | ".join(ts), ",".join(cs), ",".join(fd)]) + "\n")
print(sum(1 for _ in open("liste_paires_types.tsv")) - 1, "lignes")
