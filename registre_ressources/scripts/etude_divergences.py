#!/usr/bin/env python3
"""Essai de détection des divergences fr/en d'une même notation, sans LLM (étude de faisabilité, pas un outil de production).
Usage : python3 -I etude_divergences.py <registre_dir> <sortie_dir> ; écrit etude/*.tsv|json.
Détecteurs : D1 chiffres, D2 types de sous-division (« histoire de… »), D3 noms propres, D4 couverture lexicale (cognats + lexique DBnary fr>en),
D5 mots-clés kw partagés. Sorties déterministes (échantillon par hachage, graine fixe)."""
import sys, os, re, json, hashlib, unicodedata, collections, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib_iconclass import *
from types_histoire import typ

REG, OUT = sys.argv[1], sys.argv[2]
SEED = 'registre_ressources_20261215'
N_ECH = 600
E = load_lang('en'); F = load_lang('fr'); KWE = load_kw('en'); KWF = load_kw('fr')
LEX = '/home/user/donnees/mesure_ressources_lexicales/lexiques/dbnary_trad.tsv'

def fold(s):
    s = unicodedata.normalize('NFKD', s.lower())
    return ''.join(c for c in s if not unicodedata.combining(c))
def toks(s): return re.findall(r"[a-z0-9]+", fold(s))
STOP_EN = set('the of and with in on for to a an as by from at is are his her their its or be it that this these those not no into onto upon over under which who whom whose one other others etc story'.split())
STOP_FR = set('le la les l un une des du de d et avec dans sur pour par au aux en est sont son sa ses leur leurs ou qui que quoi dont ce cet cette ces se s lui elle ils elles non ne pas etc histoire autre autres'.split())
def stem(w):
    for suf in ('aux', 'eaux', 'es', 's', 'x'):
        if w.endswith(suf) and len(w) - len(suf) >= 4: return w[:-len(suf)]
    return w
def tri(w):
    w = '  ' + w + ' '; return {w[i:i + 3] for i in range(len(w) - 2)}
def dice(a, b):
    A, B = tri(a), tri(b); return 2 * len(A & B) / (len(A) + len(B)) if A and B else 0.0
# lexique fr>en (DBnary, entrées d'un seul mot)
FR2EN = collections.defaultdict(set)
with open(LEX, encoding='utf-8') as fh:
    for l in fh:
        if l.startswith('#'): continue
        p = l.rstrip('\n').split('\t')
        if len(p) < 4: continue
        fr, en = fold(p[0]), fold(p[2])
        if ' ' in fr or ' ' in en or not fr.isalpha() or not en.isalpha(): continue
        FR2EN[stem(fr)].add(stem(en))
def aligned(e, f):
    if e == f or stem(e) == stem(f): return True
    se, sf = stem(e), stem(f)
    if len(se) >= 4 and len(sf) >= 4 and (se[:5] == sf[:5] or dice(se, sf) >= 0.62): return True
    return se in FR2EN.get(sf, ())
def cover(tA, tB, A2B):
    """part des mots de contenu de tA ayant un correspondant dans tB"""
    if not tA: return None
    return sum(1 for a in tA if any(A2B(a, b) for b in tB)) / len(tA)
def cont(lbl, lang):
    st = STOP_EN if lang == 'en' else STOP_FR
    return [w for w in toks(lbl) if w not in st and not w.isdigit() and len(w) >= 3]

def d1(le, lf):
    a = set(re.findall(r'\d+', le)); b = set(re.findall(r'\d+', lf))
    if not a and not b: return None
    return a != b
def d2(le, lf):
    a = set(typ(le, 'en')); b = set(typ(lf, 'fr'))
    if not a or not b: return None
    return a.isdisjoint(b)
def names(lbl):
    out = []
    for m in re.finditer(r"(?<![\w])([A-ZÀ-Ý][\w'’-]+)", lbl):
        if m.start() == 0 or lbl[:m.start()].rstrip().endswith(('(', '- ')) and False: pass
        out.append(fold(m.group(1)))
    return [w for w in out if len(w) >= 3]
def d3(le, lf):
    ne, nf = names(le[1:] if le else le), names(lf[1:] if lf else lf)      # première lettre ignorée (majuscule de début)
    if not ne and not nf: return None
    def part(A, B): return None if not A else sum(1 for a in A if any(dice(a, b) >= 0.5 for b in B)) / len(A)
    ps = [x for x in (part(ne, nf), part(nf, ne)) if x is not None]
    return min(ps) < 0.5
def d4(le, lf):
    te, tf = cont(le, 'en'), cont(lf, 'fr')
    if len(te) < 3 or len(tf) < 3: return None
    c1 = cover(te, tf, aligned); c2 = cover(tf, te, lambda f, e: aligned(e, f))
    return min(c1, c2) < 0.34
def d5(n):
    ke = [fold(k) for _, _, k in KWE.get(n, [])]; kf = [fold(k) for _, _, k in KWF.get(n, [])]
    te = [w for k in ke for w in toks(k) if w not in STOP_EN]; tf = [w for k in kf for w in toks(k) if w not in STOP_FR]
    if not te or not tf: return None
    c1 = cover(te, tf, aligned); c2 = cover(tf, te, lambda f, e: aligned(e, f))
    return min(c1, c2) < 0.25
DET = {'D1_chiffres': lambda n, le, lf: d1(le, lf), 'D2_types': lambda n, le, lf: d2(le, lf), 'D3_noms': lambda n, le, lf: d3(le, lf),
       'D4_lexique': lambda n, le, lf: d4(le, lf), 'D5_motscles': lambda n, le, lf: d5(n)}
def run(n):
    le, lf = E[n][0][2], F[n][0][2]
    return {k: f(n, le, lf) for k, f in DET.items()}

reg = [json.loads(l) for l in open(REG + '/registre.jsonl', encoding='utf-8')]
POS_CATS = {'erreur_confirmee', 'erreur_de_traduction', 'divergence_semantique'}
pos = []
for e in reg:
    if e['categorie'] in POS_CATS and e['verification']['statut'] == 'verifiee' and not (e['famille'] or '').startswith(('F-CLE',)):
        n = e['notation']
        if n in E and n in F and len(F[n]) == 1: pos.append((e['id'], n, e['famille'] or 'isole'))
regnot = {e['notation'] for e in reg}
pop = sorted(n for n in E if n in F and len(E[n]) == 1 and len(F[n]) == 1 and not n.startswith('83(') and n not in regnot and E[n][0][2] != F[n][0][2])
sample = sorted(pop, key=lambda n: hashlib.sha256((SEED + '|' + n).encode()).hexdigest())[:N_ECH]

def table(ns, tag):
    rows = []
    for n in ns:
        r = run(n); rows.append((n, r))
    return rows
P = table([n for _, n, _ in pos], 'pos'); S = table(sample, 'ech')
def flag_any(r): return any(v is True for v in r.values())
def wilson(k, n, z=1.96):
    if n == 0: return (0, 0)
    p = k / n; d = 1 + z * z / n; c = (p + z * z / (2 * n)) / d; h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0, c - h), min(1, c + h))
res = {'population_echantillonnable': len(pop), 'taille_echantillon': len(sample), 'positifs_connus': len(pos), 'detecteurs': {}}
def vote(r, k): return sum(1 for v in r.values() if v is True) >= k
COMBOS = {'ET_D3_D5': lambda r: r['D3_noms'] is True and r['D5_motscles'] is True,
          'VOTE2': lambda r: vote(r, 2), 'VOTE3': lambda r: vote(r, 3)}
for d in list(DET) + ['UNION'] + list(COMBOS):
    def fl(r):
        if d == 'UNION': return flag_any(r)
        if d in COMBOS: return COMBOS[d](r)
        return r[d] is True
    def ap(r): return any(v is not None for v in r.values()) if (d == 'UNION' or d in COMBOS) else r[d] is not None
    kp = sum(1 for _, r in P if fl(r)); ap_p = sum(1 for _, r in P if ap(r))
    ks = sum(1 for _, r in S if fl(r)); ap_s = sum(1 for _, r in S if ap(r))
    res['detecteurs'][d] = {'positifs_signales': kp, 'positifs_applicables': ap_p, 'rappel_sur_connus': round(kp / len(P), 3), 'rappel_ic95': [round(x, 3) for x in wilson(kp, len(P))],
                             'echantillon_signales': ks, 'echantillon_applicables': ap_s, 'taux_signalement_echantillon': round(ks / len(S), 3), 'taux_ic95': [round(x, 3) for x in wilson(ks, len(S))]}
fam = collections.defaultdict(lambda: [0, 0])
for (rid, n, f), (_, r) in zip(pos, P):
    key = f.split(':')[0]; fam[key][1] += 1
    if flag_any(r): fam[key][0] += 1
res['rappel_par_famille'] = {k: v for k, v in sorted(fam.items())}
os.makedirs(OUT, exist_ok=True)
json.dump(res, open(OUT + '/resultats_detection.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
with open(OUT + '/positifs_connus.tsv', 'w', encoding='utf-8') as fh:
    fh.write('id\tnotation\tfamille\t' + '\t'.join(DET) + '\n')
    for (rid, n, f), (_, r) in zip(pos, P): fh.write('\t'.join([rid, n, f] + [str(r[d]) for d in DET]) + '\n')
# feuilles de relecture (à l'aveugle pour les non signalés : aucune colonne de détecteur)
sig = [n for n, r in S if flag_any(r)]; nsig = [n for n, r in S if not flag_any(r)]
def pick(lst, k): return sorted(lst, key=lambda n: hashlib.sha256((SEED + '|rev|' + n).encode()).hexdigest())[:k]
rev = [(n, 'signale') for n in pick(sig, 50)] + [(n, 'non_signale') for n in pick(nsig, 80)]
rev.sort(key=lambda x: hashlib.sha256((SEED + '|ordre|' + x[0]).encode()).hexdigest())
with open(OUT + '/feuille_relecture.tsv', 'w', encoding='utf-8') as fh:
    fh.write('notation\ten\tfr\n')
    for n, _ in rev: fh.write('%s\t%s\t%s\n' % (n, E[n][0][2], F[n][0][2]))
with open(OUT + '/cle_relecture.tsv', 'w', encoding='utf-8') as fh:
    fh.write('notation\tstatut_detection\t' + '\t'.join(DET) + '\n')
    rr = dict(S)
    for n, st in rev: fh.write('%s\t%s\t%s\n' % (n, st, '\t'.join(str(rr[n][d]) for d in DET)))
print(json.dumps(res, ensure_ascii=False, indent=1)); print('signalés', len(sig), 'non signalés', len(nsig))
