#!/usr/bin/env python3
# EXPERIMENTATION (Python) : estimation par recensement + sondage de la reste, Wilson, rappel (Monte Carlo, Jeffreys).
# Lancer : python3 -I analyse2.py DOSSIER   (genitifs_annotes.tsv, feuille_annotation.tsv, tirage_appartenances.tsv, jugements.tsv)
#
# Plan d'echantillonnage (cf. MESURE.md) :
#  - Tour 1 : 263 relations (J1) tirees dans C1a, C2x, C3 (en), C4 et dans l'ensemble « aucun critere » (NON), 30 chacun, graine fixee.
#  - Tour 2 : 95 relations (J2) tirees au hasard dans chaque strate, privee de J1 (reste) : A (C1a), B1 (C2x hors C1a), N (aucun critere) ;
#    B2 (C3 hors C1a, C2x) tout juge.
#  - Estimateur d'un critere X : somme, sur les strates, de (nombre de O dans J1 inter X inter strate, exact : recensement)
#    + (taille de X inter reste de la strate) x (taux de O dans J2 inter X inter strate). Incertitude : loi Beta(k+1/2, n-k+1/2) sur le taux du reste.
import csv, sys, math, random, json, collections, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from detecteurs import EN_R, FR_R1, FR_R2
D = sys.argv[1]
def wilson(k, n, z=1.96):
    if n == 0: return (0.0, 1.0)
    p = k / n; d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0, c - h), min(1, c + h))
def fmt(k, n):
    if n == 0: return 'n=0'
    lo, hi = wilson(k, n)
    return '%d/%d = %.0f %% [%.0f ; %.0f]' % (k, n, 100 * k / n, 100 * lo, 100 * hi)

rows = list(csv.DictReader(open(D + '/genitifs_annotes.tsv', encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
for r in rows:
    r['id'] = '%s|%s|%s|%s|%s' % (r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl'])
byid = {r['id']: r for r in rows}
feuille = list(csv.DictReader(open(D + '/feuille_annotation.tsv', encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
num2id = {int(f['num']): f['id'] for f in feuille}
jug = {}
for l in open(D + '/jugements.tsv', encoding='utf8'):
    if l.startswith('num'): continue
    t = l.rstrip('\n').split('\t')
    jug[num2id[int(t[0])]] = (t[1], t[2], t[3] if len(t) > 3 else '')
J1 = {num2id[n] for n in range(1, 264)}
J2 = {num2id[n] for n in range(264, 359)}
ROLES = {'agent', 'patient', 'theme'}
tir = {}
for l in open(D + '/tirage_appartenances.tsv', encoding='utf8'):
    if l.startswith('langue'): continue
    lang, c, N, n, ids = l.rstrip('\n').split('\t')
    tir[(lang, c)] = (int(N), ids.split(' ;; '))
for r in rows:
    r['lab'] = jug.get(r['id'], (None,))[0]
    r['role'] = jug.get(r['id'], (None, None))[1]
    r['isJ1'] = r['id'] in J1; r['isJ2'] = r['id'] in J2

out = []
def P(s=''): out.append(s)
def B(r, k): return r[k] == '1'

def stratum(r):
    if r['tete_sans_type'] == '1': return 'T'
    if B(r, 'C1a'): return 'A'
    if B(r, 'C2x'): return 'B1'
    if B(r, 'C3'): return 'B2'
    if B(r, 'C4'): return 'A'
    return 'N'
for r in rows: r['st'] = stratum(r)

# ============ 1. precision (Wilson) par critere principal, echantillons de 30 ============
P('### T1. Echantillons de 30 par critere principal (Wilson 95 %)')
P('')
P('| langue | critere | population (relations) | tete = nom d\'action (O) | O ou douteux (O+D) | O et genitif = role (agent, patient, theme) |')
P('|---|---|---|---|---|---|')
for (lang, c), (N, ids) in sorted(tir.items()):
    if c == 'NON': continue
    n = len(ids)
    kO = sum(1 for i in ids if jug[i][0] == 'O'); kD = sum(1 for i in ids if jug[i][0] in ('O', 'D'))
    kR = sum(1 for i in ids if jug[i][0] == 'O' and jug[i][1] in ROLES)
    P('| %s | %s | %d | %s | %s | %s |' % (lang, c, N, fmt(kO, n), fmt(kD, n), fmt(kR, n)))
P('')
P('Echantillon « aucun critere » (C1a, C2x, C3, C4 tous faux ; relations a tete typee) :')
for lang in ('fr', 'en'):
    N, ids = tir[(lang, 'NON')]
    kO = sum(1 for i in ids if jug[i][0] == 'O'); kD = sum(1 for i in ids if jug[i][0] in ('O', 'D'))
    P('- %s : population %d ; tetes d\'action O %s ; O+D %s' % (lang, N, fmt(kO, len(ids)), fmt(kD, len(ids))))

# ============ 2. estimateur recensement + reste ============
rng = random.Random(20261218)
def build_samples():
    S = {}
    for lang in ('fr', 'en'):
        S[(lang, 'A')] = set(tir[(lang, 'C1a')][1]) | {i for i in J2 if byid[i]['langue'] == lang and byid[i]['st'] == 'A'}
        S[(lang, 'B1')] = {i for i in tir[(lang, 'C2x')][1] if byid[i]['st'] == 'B1'} | {i for i in J2 if byid[i]['langue'] == lang and byid[i]['st'] == 'B1'}
        S[(lang, 'B2')] = {i for i in jug if byid[i]['langue'] == lang and byid[i]['st'] == 'B2'}
        S[(lang, 'N')] = set(tir[(lang, 'NON')][1]) | {i for i in J2 if byid[i]['langue'] == lang and byid[i]['st'] == 'N'}
    return S
SAMP = build_samples()
def components(lang, f, which):
    """pour le critere f : liste (taille de X dans la strate, k, n, strate) ; echantillon de strate restreint a X"""
    parts = []
    for s in ('A', 'B1', 'B2', 'N'):
        Nx = sum(1 for r in rows if r['langue'] == lang and r['st'] == s and f(r))
        n = 0; k = 0
        for i in SAMP[(lang, s)]:
            r = byid[i]
            if f(r):
                n += 1; k += 1 if (r['lab'] == 'O' or (which == 'OD' and r['lab'] == 'D')) else 0
        parts.append((Nx, k, n, s))
    return 0, parts
NSIM = 20000
def mc_est(lang, fX, which):
    cX, pX = components(lang, fX, which)
    cN, pN = components(lang, lambda r: r['st'] != 'T' and not fX(r), which)
    nX = sum(1 for r in rows if r['langue'] == lang and fX(r))
    def draw(parts):
        t = 0.0
        for (Nr, k, n, s) in parts:
            if Nr == 0: continue
            if n >= Nr: t += k; continue
            p = rng.betavariate(k + .5, n - k + .5) if n > 0 else rng.betavariate(.5, .5)
            t += Nr * p
        return t
    tps = []; tots = []; rec = []; prec = []
    for _ in range(NSIM):
        tpx = draw(pX); fn = draw(pN)
        tt = tpx + fn
        tps.append(tpx); tots.append(tt); rec.append(tpx / tt if tt > 0 else 0); prec.append(tpx / nX if nX else 0)
    q = lambda L, a: sorted(L)[int(a * (len(L) - 1))]
    return dict(n=nX, tp=(q(tps, .5), q(tps, .025), q(tps, .975)), tot=(q(tots, .5), q(tots, .025), q(tots, .975)),
                rec=(q(rec, .5), q(rec, .025), q(rec, .975)), prec=(q(prec, .5), q(prec, .025), q(prec, .975)))

# ============ 3. catalogue de criteres ============
def F(*names):  # union de drapeaux
    return lambda r: any(r[n] == '1' for n in names)
def Fand(*names):
    return lambda r: all(r[n] == '1' for n in names)
EXCL_EN = {'symbol', 'book', 'part', 'riddle', 'reel', 'piece', 'shadow', 'letter', 'bird', 'garland', 'house', 'rule', 'arm', 'principle', 'beatitude', 'land', 'doctrine', 'plan', 'hand', 'contract', 'badge', 'head', 'story', 'history', 'epistle', 'attribute', 'group', 'temple'}
cat = {
 'en': [
  ('C1a : un sens act/event/communication/process', F('C1a')),
  ('C1b : un sens act/event/process (sans communication)', F('C1b')),
  ('C1bp : premier sens act/event/process', F('C1bp')),
  ('C1p : premier sens dans les quatre', F('C1p')),
  ('C1t : tous les sens dans les quatre', F('C1t')),
  ('C2x : un sens avec lien derivationnel ou morphosemantique vers un verbe', F('C2x')),
  ('C2m : un sens avec lien morphosemantique type', F('C2m')),
  ('C2e : un sens avec lien morphosemantique `event`', F('C2e')),
  ('C3 : NOMLEX-PLUS VERB-NOM (NOM, NOMLIKE, NOMING)', F('C3')),
  ('C3s : NOMLEX-PLUS VERB-NOM, entrees NOM seules', F('C3s')),
  ('C4 : meme sens dans les quatre ET lien verbal', F('C4')),
  ('C4e : meme sens dans les quatre ET lien `event`', F('C4e')),
  ('C4b : meme sens act/event/process ET lien verbal', F('C4b')),
  ('C4be : meme sens act/event/process ET lien `event`', F('C4be')),
  ('C4ce : meme sens act/event/process/communication ET lien `event`', F('C4ce')),
  ('C6en : gerondif (lemme en -ing, radical verbal)', F('C6en')),
  ('C1a ET C3', Fand('C1a', 'C3')),
  ('C4e ET C3', Fand('C4e', 'C3')),
  ('U1 = C1a OU C2x', F('C1a', 'C2x')),
  ('U2 = C1a OU C2x OU C3 OU C6en', F('C1a', 'C2x', 'C3', 'C6en')),
  ('U3 = C1b OU C4ce OU C3 OU C6en', F('C1b', 'C4ce', 'C3', 'C6en')),
  ('U4 = C4ce OU C3 OU C6en', F('C4ce', 'C3', 'C6en')),
  ('U5 = C1b OU C3s OU C6en', F('C1b', 'C3s', 'C6en')),
  ('R_en = C1b OU (C1a ET C2e) OU C3 OU C6en  [detecteur final propose]', EN_R),
  ('R_en_sans_C3 = C1b OU (C1a ET C2e) OU C6en  [variante sans NOMLEX/NomBank, evaluee dans l\'echantillon seulement]', lambda r: r['C1b'] == '1' or (r['C1a'] == '1' and r['C2e'] == '1') or r['C6en'] == '1'),
  ('C3 seul, hors R_en_sans_C3 (apport de NOMLEX)', lambda r: r['C3'] == '1' and not (r['C1b'] == '1' or (r['C1a'] == '1' and r['C2e'] == '1') or r['C6en'] == '1')),
  ('U2 sauf liste d\'exclusion de lemmes (SUR-AJUSTEE a l\'echantillon, indicatif)', lambda r: (r['C1a'] == '1' or r['C2x'] == '1' or r['C3'] == '1' or r['C6en'] == '1') and r['tete_lemmes'] not in EXCL_EN),
 ],
 'fr': [
  ('C1a : un sens WOLF act/event/communication/process', F('C1a')),
  ('C1b : un sens WOLF act/event/process', F('C1b')),
  ('C1t : tous les sens WOLF dans les quatre', F('C1t')),
  ('C2x : un synset WOLF avec lien derivationnel ou morphosemantique vers un verbe', F('C2x')),
  ('C2m : un synset WOLF avec lien morphosemantique type', F('C2m')),
  ('C2e : un synset WOLF avec lien `event`', F('C2e')),
  ('C4 : meme synset dans les quatre ET lien verbal', F('C4')),
  ('C4e : meme synset dans les quatre ET lien `event`', F('C4e')),
  ('C4b : meme synset act/event/process ET lien verbal', F('C4b')),
  ('C4be : meme synset act/event/process ET lien `event`', F('C4be')),
  ('C4ce : meme synset act/event/process/communication ET lien `event`', F('C4ce')),
  ('alt_C1a : DBnary fr>en, un sens des traductions dans les quatre', F('alt_C1a')),
  ('alt_C1b : DBnary fr>en, un sens des traductions act/event/process', F('alt_C1b')),
  ('alt_C2e : DBnary fr>en, lien `event`', F('alt_C2e')),
  ('alt_C4 : DBnary fr>en, meme sens dans les quatre ET lien verbal', F('alt_C4')),
  ('C5fr : suffixe nominal d\'action (-tion, -sion, -ment, -age, -ure, -ance, -ence, -ade, -aison, -ée)', F('C5fr')),
  ('U1 = C1a OU C2x', F('C1a', 'C2x')),
  ('U2 = C1a OU alt_C1a', F('C1a', 'alt_C1a')),
  ('U3 = C1a OU C2x OU alt_C1a OU alt_C2e', F('C1a', 'C2x', 'alt_C1a', 'alt_C2e')),
  ('U4 = C1a OU C2x OU alt_C1a OU C5fr', F('C1a', 'C2x', 'alt_C1a', 'C5fr')),
  ('U5 = C1b OU C4ce OU alt_C1b OU C5fr', F('C1b', 'C4ce', 'alt_C1b', 'C5fr')),
  ('U6 = C4ce OU alt_C4 OU C5fr', F('C4ce', 'alt_C4', 'C5fr')),
  ('U7 = C1b OU C4ce OU C5fr (WOLF et suffixes seuls, sans DBnary)', F('C1b', 'C4ce', 'C5fr')),
  ('U8 = C1b OU C4ce (WOLF seul)', F('C1b', 'C4ce')),
  ('U9 = C1a OU C2x OU C5fr (WOLF et suffixes, large)', F('C1a', 'C2x', 'C5fr')),
  ('R1_fr = C1b OU (C1a ET C2e) OU C5fr  [detecteur final propose, sans DBnary]', FR_R1),
  ('R2_fr = R1_fr OU alt_C1b OU (alt_C1a ET alt_C2e)  [avec DBnary]', FR_R2),
 ]}
results = {}
for which in ('O', 'OD'):
    P('')
    P('### T2%s. Criteres : relations marquees, lignes marquees, precision et rappel estimes (lecture %s)' % ('a' if which == 'O' else 'b', 'stricte (O)' if which == 'O' else 'large (O+D)'))
    P('')
    P('Precision = tetes d\'action parmi les relations marquees ; rappel = part des tetes d\'action de toutes les relations a genitif qui sont marquees. Intervalles : 95 %, Beta de Jeffreys sur les taux du reste de chaque strate.')
    for lang in ('en', 'fr'):
        P('')
        P('**%s**' % lang)
        P('')
        P('| critere | relations | lignes | tetes d\'action marquees (estim.) | precision | rappel | oubliees (tetes d\'action non marquees) |')
        P('|---|---|---|---|---|---|---|')
        for name, f in cat[lang]:
            e = mc_est(lang, f, which)
            lines = len({r['code'] for r in rows if r['langue'] == lang and f(r)})
            results[(which, lang, name)] = dict(rel=e['n'], lignes=lines, **{k: v for k, v in e.items() if k != 'n'})
            oubl = (e['tot'][0] - e['tp'][0])
            P('| %s | %d | %d | %.0f [%.0f ; %.0f] | %.0f %% [%.0f ; %.0f] | %.0f %% [%.0f ; %.0f] | %.0f |' % (
                name, e['n'], lines, e['tp'][0], e['tp'][1], e['tp'][2],
                100 * e['prec'][0], 100 * e['prec'][1], 100 * e['prec'][2], 100 * e['rec'][0], 100 * e['rec'][1], 100 * e['rec'][2], oubl))
        e = mc_est(lang, lambda r: r['st'] != 'T', which)
        P('')
        P('Total estime de relations a tete d\'action (%s) : %.0f [%.0f ; %.0f] sur %d relations (%d sans type en tete, comptees non-action).' % (
            which, e['tp'][0], e['tp'][1], e['tp'][2], sum(1 for r in rows if r['langue'] == lang), sum(1 for r in rows if r['langue'] == lang and r['st'] == 'T')))

# ============ 3b. validation fraiche : complement des detecteurs recommandes ============
P('')
P('### T6. Validation fraiche : taux de tetes d\'action parmi les relations NON marquees par le detecteur (tirage uniforme dans le complement)')
vt = {}
for l in open(D + '/tirage3_appartenances.tsv', encoding='utf8'):
    if l.startswith('langue'): continue
    lang, nm, N, n, ids = l.rstrip('\n').split('\t'); vt[lang] = (nm, int(N), ids.split(' ;; '))
for lang, (nm, N, ids) in vt.items():
    for which in ('O', 'OD'):
        k = sum(1 for i in ids if jug[i][0] == 'O' or (which == 'OD' and jug[i][0] == 'D'))
        P('- %s, complement de %s (population %d relations a tete typee) : %s ; lecture %s ; oubliees estimees : %.0f' % (lang, nm, N, fmt(k, len(ids)), which, N * k / len(ids)))
    P('  - lemmes oublies : ' + ', '.join('%s (%s)' % (byid[i]['tete_lemmes'], jug[i][0]) for i in ids if jug[i][0] in ('O', 'D')))
    if lang == 'fr':
        f5 = F('C1b', 'C4ce', 'alt_C1b', 'C5fr')
        sub = [i for i in ids if f5(byid[i]) is False]
        k = sum(1 for i in sub if jug[i][0] == 'O')
        P('- fr, restriction au complement de U5 (WOLF + DBnary + suffixes) : %s (O)' % fmt(k, len(sub)))
        P('  - lemmes oublies : ' + ', '.join('%s' % byid[i]['tete_lemmes'] for i in sub if jug[i][0] in ('O', 'D')))

# ============ 3c. validation 4 : detecteurs finaux, tirage frais dans le complement prive des relations deja jugees ============
P('')
P('### T7. Validation 4 (detecteurs finaux fixes avant tirage) : oubliees = recensement des relations deja jugees du complement + tirage frais dans le reste')
v4 = {}
for l in open(D + '/tirage4_appartenances.tsv', encoding='utf8'):
    if l.startswith('langue'): continue
    lang, nm, nc, nr, n, ids = l.rstrip('\n').split('\t'); v4[lang] = (nm, int(nc), int(nr), ids.split(' ;; '))
detf = {'en': {'EN_R': EN_R}, 'fr': {'FR_R1': FR_R1, 'FR_R2': FR_R2}}
for lang, (nm, nc, nr, ids) in v4.items():
    f = detf[lang][nm]
    comp = [r for r in rows if r['langue'] == lang and r['tete_sans_type'] == '0' and not f(r)]
    cens = [r for r in comp if r['id'] in jug]
    cens_k = {w: sum(1 for r in cens if jug[r['id']][0] == 'O' or (w == 'OD' and jug[r['id']][0] == 'D')) for w in ('O', 'OD')}
    rem = [r for r in comp if r['id'] not in jug or r['id'] in set(ids)]
    # reste = complement prive des relations jugees AVANT le tirage 4 : taille nr
    for w in ('O', 'OD'):
        k = sum(1 for i in ids if jug[i][0] == 'O' or (w == 'OD' and jug[i][0] == 'D'))
        # recensement = relations jugees avant le tirage 4 (hors les ids du tirage 4)
        pre = [r for r in comp if r['id'] in jug and r['id'] not in set(ids)]
        ck = sum(1 for r in pre if jug[r['id']][0] == 'O' or (w == 'OD' and jug[r['id']][0] == 'D'))
        lo, hi = wilson(k, len(ids))
        fn = ck + nr * k / len(ids); fnlo = ck + nr * lo; fnhi = ck + nr * hi
        cp, pp = components(lang, f, w)
        sims = []
        for _ in range(NSIM):
            tp = 0.0
            for (Nr, kk, n, s_) in pp:
                if Nr == 0: continue
                tp += kk if n >= Nr else Nr * rng.betavariate(kk + .5, n - kk + .5)
            fnn = ck + nr * rng.betavariate(k + .5, len(ids) - k + .5)
            sims.append(tp / (tp + fnn))
        sims.sort()
        P('- %s, detecteur %s, lecture %s : complement %d relations (dont %d jugees avant le tirage 4 : %d tetes d\'action ; reste %d, tirage frais %s) ; oubliees estimees %.0f [%.0f ; %.0f] ; rappel estime %.0f %% [%.0f ; %.0f]' % (
            lang, nm, w, nc, len(pre), ck, nr, fmt(k, len(ids)), fn, fnlo, fnhi, 100 * sims[len(sims) // 2], 100 * sims[int(.025 * len(sims))], 100 * sims[int(.975 * len(sims))]))
    P('  - tetes d\'action oubliees dans le tirage frais : ' + ', '.join('%s (%s)' % (byid[i]['tete_lemmes'], jug[i][0]) for i in ids if jug[i][0] in ('O', 'D')))
    if lang == 'fr':
        f2 = FR_R2
        sub = [i for i in ids if not f2(byid[i])]
        k = sum(1 for i in sub if jug[i][0] == 'O')
        P('  - restriction du tirage frais au complement de FR_R2 (avec DBnary) : %s' % fmt(k, len(sub)))

# ============ 4. role du genitif parmi les tetes d'action ============
P('')
P('### T3. Parmi les tetes d\'action jugees (O), role du genitif (toutes relations jugees, ordre non pondere)')
for lang in ('en', 'fr'):
    c = collections.Counter(jug[i][1] for i in jug if byid[i]['langue'] == lang and jug[i][0] == 'O')
    P('- %s : %s' % (lang, dict(c)))
# ============ 5. faux positifs (relations jugees N dans un critere) ============
P('')
P('### T4. Faux positifs : lemmes les plus frequents parmi les relations jugees N (tous echantillons confondus)')
for lang in ('en', 'fr'):
    cnt = collections.Counter(byid[i]['tete_lemmes'] for i in jug if byid[i]['langue'] == lang and jug[i][0] == 'N' and (byid[i]['C1a'] == '1' or byid[i]['C2x'] == '1'))
    P('- %s : %s' % (lang, ', '.join('%s (%d)' % kv for kv in cnt.most_common(25))))
# ============ 6. faux negatifs ============
P('')
P('### T5. Faux negatifs (relations O ou D sans C1a, C2x, C3, C4) : lemmes et motif d\'absence')
for lang in ('en', 'fr'):
    L = []
    for i in jug:
        r = byid[i]
        if r['langue'] != lang or r['st'] != 'N' or jug[i][0] not in ('O', 'D'): continue
        mot = 'hors ressource' if r['couvert'] == '0' else 'dans la ressource, sens non action : ' + r['lexnames']
        L.append((r['tete_lemmes'], mot, 'C5fr' if r['C5fr'] == '1' else '', 'alt' if r['alt_C1a'] == '1' else ''))
    c = collections.Counter(L)
    P('- %s : %d relations jugees ; %s' % (lang, len(L), '; '.join('%s [%s%s%s] x%d' % (a, b, ' ; suffixe' if cc else '', ' ; alt DBnary' if d else '', n) for (a, b, cc, d), n in sorted(c.items()))))
open(D + '/resultats.md', 'w', encoding='utf8').write('\n'.join(out) + '\n')
json.dump({'|'.join(k): v for k, v in results.items()}, open(D + '/resultats.json', 'w'), indent=1, ensure_ascii=False)
print('\n'.join(out))
