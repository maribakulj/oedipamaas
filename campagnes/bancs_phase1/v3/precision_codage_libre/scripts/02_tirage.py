"""Tirage de l'échantillon (protocole PROTOCOLE.md, § Strates et tirage ; graine 20261214).

    python3 -I 02_tirage.py POPULATION.jsonl SORTIE_DIR

Protocole : par langue 100 couples, S1 = 40, S2 = 60 ; dans chaque strate, répartition entre textes positifs / négatifs / indéterminés proportionnelle
à leur part dans la strate ; tirage uniforme sans remise.
Choix d'exécution (le protocole est muet sur l'arrondi, ce choix est déclaré dans le manifeste) : quotas par la méthode du plus fort reste
(parties entières, puis les restes décroissants ; égalité de reste départagée par l'ordre positif, négatif, indéterminé).
Tirage : une seule instance random.Random(20261214) ; cellules parcourues dans l'ordre fr puis en, S1 puis S2, positif, négatif, indéterminé ;
chaque cellule est la liste des couples triée par (fiche, notation) ; random.Random.sample(cellule, quota). Écrit tirage.json et quotas."""
import json, sys, random, pathlib, fractions, collections

GRAINE = 20261214
GENRES = ('positif', 'negatif', 'indetermine')
CIBLE = {'S1': 40, 'S2': 60}

pop = [json.loads(l) for l in open(sys.argv[1], encoding='utf-8')]
sortie = pathlib.Path(sys.argv[2])
cellules = collections.defaultdict(list)
for r in pop:
    cellules[(r['langue'], r['strate'], r['texte'])].append(r)
for c in cellules.values():
    c.sort(key=lambda r: (r['fiche'], r['notation']))


def quotas(effectifs, total):
    n = sum(effectifs.values())
    exact = {g: fractions.Fraction(effectifs[g] * total, n) for g in GENRES}
    q = {g: int(exact[g]) for g in GENRES}
    reste = total - sum(q.values())
    ordre = sorted(GENRES, key=lambda g: (-(exact[g] - q[g]), GENRES.index(g)))
    for g in ordre[:reste]:
        q[g] += 1
    assert sum(q.values()) == total
    return q, {g: float(exact[g]) for g in GENRES}


rng = random.Random(GRAINE)
tirage, detail = [], {}
for langue in ('fr', 'en'):
    for strate in ('S1', 'S2'):
        eff = {g: len(cellules[(langue, strate, g)]) for g in GENRES}
        q, exact = quotas(eff, CIBLE[strate])
        for g in GENRES:
            if q[g] > eff[g]:
                raise SystemExit('effectif insuffisant : %s %s %s : quota %d > population %d' % (langue, strate, g, q[g], eff[g]))
        detail['%s|%s' % (langue, strate)] = {'population': eff, 'quota_exact': exact, 'quota': q}
        for g in GENRES:
            tirage += rng.sample(cellules[(langue, strate, g)], q[g])

json.dump({'graine': GRAINE, 'python': sys.version.split()[0], 'quotas': detail, 'tirage': tirage},
          open(sortie / 'tirage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
open(sortie / 'notations_tirees.txt', 'w', encoding='utf-8').write('\n'.join(sorted({r['notation'] for r in tirage})) + '\n')
print(json.dumps(detail, indent=1), len(tirage), len({(r['langue'], r['texte'], r['fiche'], r['notation']) for r in tirage}))
