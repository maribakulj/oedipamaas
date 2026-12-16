"""M1 (c), préparation (docs/POLITIQUE_PREFERENCE.md, § 9) : l'échantillon tiré au sort des éléments (texte, occurrence, sens témoin), à annoter À L'AVEUGLE.

    python3 -I 00_elements.py M1C_DIR CODAGE_H_DIR CODAGE_R_DIR [N_PAR_STRATE]

Cet outil ne porte aucune annotation : il prépare seulement l'échantillon (la mission M1 (c) n'annote pas). Python (stdlib seulement) : outil de mesure hors du moteur, sur les
sorties JSONL des passes de codage en calcul complet (mesure_pref.pl).

Éléments : le triplet (texte = (langue, fiche, genre), nœud o, sens témoin s0) d'un appui lexical (`chemin` ou `couverture`) de TOUTE preuve de TOUT code conditionnel des textes mesurés
complets dans les deux passes (les textes interrompus par la garde de mur dans l'une des deux sont exclus). Trois strates, par langue, définies par l'appartenance aux deux passes :
  H_seul  : l'élément est témoin dans la passe historique et dans aucune preuve de la passe rang_traduction_cumule ;
  R_seul  : l'inverse ;
  commun  : témoin dans les deux.
Tirage : random.Random('<graine>:m1c:echantillon:<langue>:<strate>').sample(éléments triés, n) ; graine 20261214 (la graine du modèle X7.1), n par défaut 40 par strate et par langue
(239 éléments au plus par langue pour 3 strates, bornés par l'effectif de la strate). Sorties : cle/elements_bruts.json (CACHÉ : strate, rangs, passes), intermediaires/entree_jetons.json,
intermediaires/stat_00.json."""
import collections, json, pathlib, random, sys

GRAINE = 20261214
D = pathlib.Path(sys.argv[1])
dH, dR = pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3])
N = int(sys.argv[4]) if len(sys.argv) > 4 else 40


def lire(d):
    ts = {}
    for l in open(d / 'codage.jsonl', encoding='utf-8'):
        l = l.strip()
        if l:
            try:
                x = json.loads(l)
            except json.JSONDecodeError:
                continue
            ts[(x['langue'], x['k'], x['g'])] = x
    alts = {}
    for l in open(d / 'alternatives.jsonl', encoding='utf-8'):
        l = l.strip()
        if l:
            try:
                a = json.loads(l)
            except json.JSONDecodeError:
                continue
            alts[a['id']] = a
    return ts, alts


H, aH = lire(dH)
R, aR = lire(dR)
mesure_ok = lambda x: 'comptes' in x['v']
textes_ok = sorted(k for k in set(H) & set(R) if mesure_ok(H[k]) and mesure_ok(R[k]))


def elements(ts, alts, cles):
    """{(langue, fiche, genre, o, s0) : {'w', 'kinds', 'rangs', 'preuves'}}"""
    out = {}
    for k in cles:
        for code in ts[k]['conditionnels']:
            for ip, p in enumerate(code['ps']):
                for j in p['j']:
                    if j['k'] not in ('chemin', 'couverture'):
                        continue
                    key = k + (j['o'], j['s0'])
                    e = out.setdefault(key, {'w': alts[j['c']]['w'], 'kinds': set(), 'rangs': set(), 'km': set(), 'n_preuves': 0, 'notations': set()})
                    assert e['w'] == alts[j['c']]['w'], ('mots discordants', key)
                    e['kinds'].add(j['k'])
                    e['rangs'].add(j.get('r'))
                    e['km'].add(j.get('km'))
                    e['n_preuves'] += 1
                    e['notations'].add(code['n'])
    return out


EH, ER = elements(H, aH, textes_ok), elements(R, aR, textes_ok)
strates = {}
for key in set(EH) | set(ER):
    strates[key] = 'commun' if key in EH and key in ER else ('H_seul' if key in EH else 'R_seul')
eff = {lg: {s: sorted(k for k, v in strates.items() if k[0] == lg and v == s) for s in ('H_seul', 'R_seul', 'commun')} for lg in ('fr', 'en')}
choisis = []
for lg in ('fr', 'en'):
    for s, ks in eff[lg].items():
        rng = random.Random('%d:m1c:echantillon:%s:%s' % (GRAINE, lg, s))
        choisis += rng.sample(ks, min(N, len(ks)))
els = []
for key in sorted(choisis):
    e_h, e_r = EH.get(key), ER.get(key)
    src = e_h or e_r
    els.append({'langue': key[0], 'fiche': key[1], 'g': key[2], 'o': key[3], 's0': key[4], 'w': src['w'], 'strate': strates[key],
                'passes': {'H': {'kinds': sorted(e_h['kinds']), 'rangs': sorted(str(r) for r in e_h['rangs']), 'km': sorted(str(x) for x in e_h['km']), 'n_preuves': e_h['n_preuves'], 'n_codes': len(e_h['notations'])} if e_h else None,
                           'R': {'kinds': sorted(e_r['kinds']), 'rangs': sorted(str(r) for r in e_r['rangs']), 'km': sorted(str(x) for x in e_r['km']), 'n_preuves': e_r['n_preuves'], 'n_codes': len(e_r['notations'])} if e_r else None}})
json.dump(els, open(D / 'cle' / 'elements_bruts.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
ent = []
for x in json.load(open('/home/user/donnees/vertical/textes.json', encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        ent.append({'langue': x['langue'], 'k': x['k'], 'g': g, 'texte': x[g]})
json.dump(ent, open(D / 'intermediaires' / 'entree_jetons.json', 'w', encoding='utf-8'), ensure_ascii=False)
stat = {'graine': GRAINE, 'n_par_strate_et_par_langue': N, 'textes_dans_les_deux_passes': len(set(H) & set(R)), 'textes_mesures_dans_les_deux': len(textes_ok),
        'textes_exclus_interrompus_dans_une_passe': sorted(list(k) for k in (set(H) | set(R)) if k not in textes_ok),
        'elements_par_strate_et_langue': {lg: {s: len(v) for s, v in eff[lg].items()} for lg in eff},
        'elements_tires': {lg: dict(collections.Counter(e['strate'] for e in els if e['langue'] == lg)) for lg in ('fr', 'en')},
        'elements_tires_par_nature_de_lien': dict(collections.Counter('+'.join(sorted(set((e['passes']['H'] or e['passes']['R'])['kinds']))) for e in els)),
        'commit_H': json.load(open(dH / 'passe.json'))['commit'], 'commit_R': json.load(open(dR / 'passe.json'))['commit']}
json.dump(stat, open(D / 'intermediaires' / 'stat_00.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(stat, ensure_ascii=False))
