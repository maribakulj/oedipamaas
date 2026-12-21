#!/usr/bin/env python3
"""Mesure lot 1 : prépare l'examen des codes perdus (avant -> apres, ensemble commun).
Usage : python3 -I preparer_examen.py OUT_DIR(comparer.py) CORPUS_DIR LISTES_AVANT.json LISTES_D2SEUL.json LISTES_APRES.json LIBELLES_LUS.pl RES_DIR SORTIE.tsv [--n 50] [--graine 20261220]
Si les codes perdus sont moins de N, tous ; sinon un échantillon seedé de N (random.Random(graine).sample sur la liste triée).
Colonnes : texte, langue, notation, clé désignée (hypothèse designation_supposee de l'état avant), listes de clés avant/après, clés retirées, étape où le code disparaît
(D2 : absent de d2seul ; D1b : présent en d2seul, absent en apres), libellés de la première partie « propre » de la notation (en, fr), contexte de la clé dans le texte,
faits nom changés du texte (si COMPARER_NOMS fourni)."""
import sys, os, re, json, csv, random, argparse, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
RE_HYP = re.compile(r"designation_supposee\([^,]*,'((?:[^'\\]|\\.)*)'")
def main():
    ap = argparse.ArgumentParser()
    for x in ('out', 'corpus', 'la', 'ld', 'lp', 'libelles', 'res', 'sortie'): ap.add_argument(x)
    ap.add_argument('--n', type=int, default=50); ap.add_argument('--graine', type=int, default=20261220); ap.add_argument('--noms-diff', default=None)
    a = ap.parse_args()
    T = {}
    for lg in ('fr', 'en'):
        for l in open(os.path.join(a.corpus, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l); T[d['id']] = d
    LA, LD, LP = (json.load(open(p)) for p in (a.la, a.ld, a.lp))
    rows = list(csv.DictReader(open(os.path.join(a.out, 'codes_diff_total.tsv'), encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
    perdus = sorted([r for r in rows if r['type'] == 'perdu'], key=lambda r: (r['id'], r['notation']))
    echant = perdus if len(perdus) <= a.n else sorted(random.Random(a.graine).sample(perdus, a.n), key=lambda r: (r['id'], r['notation']))
    need = {r['notation'] for r in echant}
    lib = collections.defaultdict(dict)
    rl = re.compile(r"^partie\('((?:[^'\\]|\\.|'')*)', (fr|en), \d+, propre, '((?:[^'\\]|\\.|'')*)'")
    for l in open(a.libelles, encoding='utf-8'):
        m = rl.match(l)
        if m:
            n = m.group(1).replace("\\'", "'")
            if n in need and m.group(2) not in lib[n]: lib[n][m.group(2)] = m.group(3).replace("\\'", "'")
    R = {e: {} for e in ('avant', 'd2seul', 'apres')}
    ids = {r['id'] for r in echant}
    for e in R:
        for l in open(os.path.join(a.res, e, 'compact.jsonl'), encoding='utf-8'):
            d = json.loads(l)
            if d['id'] in ids: R[e][d['id']] = {c['n']: c for c in d['codes']}
    nd = collections.defaultdict(list)
    if a.noms_diff:
        for r in csv.DictReader(open(a.noms_diff, encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE):
            nd[r['id']].append(f"{r['type']}:{r['nom_a']}->{r['nom_b']}")
    out = []
    for r in echant:
        i, n, lg = r['id'], r['notation'], r['langue']; c = R['avant'][i][n]
        cles = sorted({m.replace("\\'", "'") for h in c['h'] for m in RE_HYP.findall(h)})
        ka = sorted({k for l in LA.get(f'{n}|{lg}', {'listes': []})['listes'] for k in l}); kp = sorted({k for l in LP.get(f'{n}|{lg}', {'listes': []})['listes'] for k in l})
        ret = sorted(set(ka) - set(kp))
        etape = 'D2' if n not in R['d2seul'][i] else 'D1b'
        t = (T[i]['titre'] or '') + ' || ' + (T[i]['description'] or '') + ' || ' + (T[i]['precisions'] or '')
        ctx = []
        for k in cles:
            for w in [w for w in re.split(r"[\s,.()']+", k) if len(w) > 2][:2]:
                m = re.search(re.escape(w), t, re.I)
                if m: ctx.append(t[max(0, m.start() - 70): m.end() + 70].replace('\n', ' ')); break
        out.append(dict(id=i, langue=lg, notation=n, etape=etape, cles_designees=' | '.join(cles), designee_retiree='|'.join(k for k in cles if k in ret), liste_avant=' | '.join(ka),
                        liste_apres=' | '.join(kp), retirees=' | '.join(ret), libelle_en=lib[n].get('en', ''), libelle_fr=lib[n].get('fr', ''), contexte=' ## '.join(ctx),
                        titre=(T[i]['titre'] or '')[:100], faits_nom_changes=' ; '.join(nd.get(i, []))))
    cols = list(out[0]) if out else []
    with open(a.sortie, 'w', encoding='utf-8') as g:
        g.write('\t'.join(cols) + '\n')
        for r in out: g.write('\t'.join(str(r[c]).replace('\t', ' ') for c in cols) + '\n')
    print(f'perdus : {len(perdus)} ; examinés : {len(out)}', 'échantillon seedé' if len(perdus) > a.n else 'tous')
if __name__ == '__main__': main()
