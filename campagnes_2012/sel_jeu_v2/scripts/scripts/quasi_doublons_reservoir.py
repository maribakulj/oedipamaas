"""Mesure les paires de textes du réservoir à fort recouvrement de 5-grammes (quasi-doublons internes).

    python3 -I quasi_doublons_reservoir.py RESERVOIR_JSONL SORTIE.json [SEUIL=0.5]

Une paire est retenue si |A ∩ B| / min(|A|, |B|) >= SEUIL (inclusion du plus court dans l'autre). Le jeu principal retirera un texte par paire (règle du PROTOCOLE_SEL.md, § 3.3).
"""
import collections, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_texte import jetons, shingles
rs = [json.loads(l) for l in open(sys.argv[1], encoding='utf-8')]
seuil = float(sys.argv[3]) if len(sys.argv) > 3 else 0.5
sh = [shingles(jetons(r['texte'])) for r in rs]
idx = collections.defaultdict(list)
for i, s in enumerate(sh):
    for x in s:
        idx[x].append(i)
paires = collections.Counter()
for x, l in idx.items():
    if len(l) > 50:  # n-gramme quasi universel (formule de cartel) : ignoré, déclaré
        continue
    for a in range(len(l)):
        for b in range(a + 1, len(l)):
            paires[(l[a], l[b])] += 1
res = []
for (a, b), c in paires.items():
    m = c / min(len(sh[a]), len(sh[b]))
    if m >= seuil:
        res.append((rs[a]['id'], rs[b]['id'], round(m, 2)))
par_src = collections.Counter(p[0].split(':')[0] + '|' + p[1].split(':')[0] for p in res)
touches = {i for p in res for i in p[:2]}
out = {'seuil': seuil, 'paires': len(res), 'textes_concernes': len(touches), 'par_sources': dict(par_src), 'exemples': res[:15], 'ngrammes_ignores_plus_de_50_textes': sum(1 for l in idx.values() if len(l) > 50)}
json.dump(out, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: out[k] for k in ('seuil', 'paires', 'textes_concernes', 'par_sources')}, ensure_ascii=False))
