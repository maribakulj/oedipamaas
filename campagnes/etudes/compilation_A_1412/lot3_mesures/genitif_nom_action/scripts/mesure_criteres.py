#!/usr/bin/env python3
# EXPERIMENTATION (Python, justifie : mesure ponctuelle hors moteur ; aucun composant du moteur).
# Mesure : combien de lignes `compilee` a genitif ont pour tete un nom d'action, selon plusieurs criteres.
# Lancer : python3 -I mesure_criteres.py DOSSIER_SORTIE   (entrees : genitifs_brut.tsv issu de extraire_genitifs.pl)
# Ressources lues (lecture seule) : WordNet 3.0 (dict/), morphosemantic-links.xls, NomBank 1.0 (NOMLEX-plus-clean),
# OMW 1.4 fra (WOLF), dbnary_trad.tsv (fr>en).
import csv, sys, re, json, collections, os
import xlrd

WN = '/home/user/donnees/WordNet-3.0/dict/'
XLS = '/home/user/donnees/ressources/morphosemantic-links.xls'
NOMLEX = '/home/user/donnees/ressources/x/nombank.1.0/NOMLEX-plus-clean.1.0'
FRA = '/home/user/donnees/ressources/omw/omw-1.4/fra/wn-data-fra.tab'
DBN = '/home/user/donnees/mesure_ressources_lexicales/lexiques/dbnary_trad.tsv'
BRUT = '/home/user/scratch/researcher_lot3/genitifs_brut.tsv'
SORTIE = sys.argv[1]

LEX_ACTION = {'noun.act', 'noun.event', 'noun.communication', 'noun.process'}
LEX_ACTB = {'noun.act', 'noun.event', 'noun.process'}   # sans noun.communication

# ---------- WordNet ----------
lexnames = {}
for l in open(WN + 'lexnames', encoding='utf8'):
    t = l.split()
    if len(t) >= 2:
        lexnames[int(t[0])] = t[1]

noun_syn = {}   # offset -> dict(lex, words, der_verb(set of word idx 1-based), glose)
for l in open(WN + 'data.noun', encoding='utf8'):
    if l.startswith('  '):
        continue
    main, _, gloss = l.partition('|')
    t = main.split()
    off, lexid, wcnt = t[0], int(t[1]), int(t[3], 16)
    words = [t[4 + 2 * i].lower() for i in range(wcnt)]
    i = 4 + 2 * wcnt
    pcnt = int(t[i]); i += 1
    der = set(); derverbs = []
    for _ in range(pcnt):
        sym, poff, pos, st = t[i:i + 4]; i += 4
        if sym == '+' and pos == 'v':
            s, d = int(st[:2], 16), int(st[2:], 16)
            derverbs.append((s, poff))
    noun_syn[off] = dict(lex=lexnames[lexid], words=words, der=derverbs, gloss=gloss.strip())

noun_index = {}  # lemme -> [offsets] (ordre de frequence)
for l in open(WN + 'index.noun', encoding='utf8'):
    if l.startswith('  '):
        continue
    t = l.split()
    lemma, scnt, pcnt = t[0], int(t[2]), int(t[3])
    offs = t[6 + pcnt:]
    assert len(offs) == scnt, l[:80]
    noun_index[lemma] = offs

noun_exc = {}
for l in open(WN + 'noun.exc', encoding='utf8'):
    t = l.split()
    if len(t) >= 2:
        noun_exc.setdefault(t[0], []).append(t[1])

verb_index = set()
for l in open(WN + 'index.verb', encoding='utf8'):
    if not l.startswith('  '):
        verb_index.add(l.split()[0])
# ---------- liens morphosemantiques ----------
msl_noun = collections.defaultdict(set)   # offset nom -> {relations}
wb = xlrd.open_workbook(XLS)
sh = wb.sheet_by_index(0)
rels = collections.Counter(); n_msl = 0
for r in range(1, sh.nrows):
    v = sh.row_values(r)
    k1, o1, rel, k2, o2 = v[0], int(v[1]), v[2], v[3], int(v[4])
    # arg1 = verbe (%2), arg2 = nom (%1) : verifie ci-dessous
    assert '%2:' in k1 and '%1:' in k2, (k1, k2)
    o2 = '%08d' % (o2 - 100000000)
    msl_noun[o2].add(rel)
    rels[rel] += 1; n_msl += 1

# ---------- NOMLEX ----------
def tokenize(s):
    i, n = 0, len(s)
    while i < n:
        c = s[i]
        if c in ' \t\r\n':
            i += 1
        elif c == ';':
            while i < n and s[i] != '\n': i += 1
        elif c in '()':
            yield c; i += 1
        elif c == '"':
            j = i + 1
            while j < n and s[j] != '"':
                j += 2 if s[j] == '\\' else 1
            yield ('S', s[i + 1:j]); i = j + 1
        else:
            j = i
            while j < n and s[j] not in ' \t\r\n()"': j += 1
            yield ('A', s[i:j]); i = j

def parse(tokens):
    stack = [[]]
    for t in tokens:
        if t == '(':
            stack.append([])
        elif t == ')':
            x = stack.pop(); stack[-1].append(x)
        else:
            stack[-1].append(t)
    return stack[0]

nomlex = {}   # orth -> dict(types, verb, of_subj, of_obj, semi)
txt = open(NOMLEX, encoding='latin-1').read()
entries = parse(tokenize(txt))

def walk(x, key, acc):
    if isinstance(x, list):
        if x and x[0] == ('A', 'PP'):
            # (PP :PVAL ("of" ...))
            for j, y in enumerate(x):
                if y == ('A', ':PVAL') and j + 1 < len(x) and isinstance(x[j + 1], list):
                    if ('S', 'of') in x[j + 1]:
                        acc.add(key)
        k = key
        for y in x:
            if isinstance(y, tuple) and y[0] == 'A' and y[1].startswith(':'):
                k = y[1]
            else:
                walk(y, k, acc)

for e in entries:
    if not (isinstance(e, list) and e and e[0][0] == 'A' and e[0][1] in ('NOM', 'NOMLIKE', 'NOMING', 'ABLE-NOM')):
        continue
    kind = e[0][1]
    d = {}
    k = None; orth = None
    for i, y in enumerate(e):
        if y == ('A', ':ORTH'): orth = e[i + 1][1].lower()
    types = set(); verb = None; semi = False
    for i, y in enumerate(e):
        if y == ('A', ':NOM-TYPE'):
            for z in e[i + 1]:
                if isinstance(z, list) and z: types.add(z[0][1])
        if y == ('A', ':VERB'): verb = e[i + 1][1]
        if y == ('A', ':SEMI-AUTOMATIC'): semi = True
    acc = set()
    walk(e, None, acc)
    of_subj = bool(acc & {':VERB-SUBJ', ':SUBJECT'})
    of_obj = bool(acc & {':OBJECT'})
    rec = nomlex.setdefault(orth, dict(types=set(), verb=set(), of_subj=False, of_obj=False, semi=True, kinds=set(), nomtypes=set()))
    rec['kinds'].add(kind)
    if 'VERB-NOM' in types: rec['nomtypes'].add(kind)
    rec['types'] |= types
    if verb: rec['verb'].add(verb)
    rec['of_subj'] |= of_subj; rec['of_obj'] |= of_obj
    rec['semi'] = rec['semi'] and semi

# ---------- OMW fra (WOLF) ----------
fra = collections.defaultdict(set)
for l in open(FRA, encoding='utf8'):
    if l.startswith('#'): continue
    t = l.rstrip('\n').split('\t')
    if len(t) == 3 and t[0].endswith('-n'):
        fra[t[2].lower()].add(t[0][:8])

# ---------- DBnary fr>en ----------
dbn = collections.defaultdict(set)
for l in open(DBN, encoding='utf8'):
    if l.startswith('#'): continue
    t = l.rstrip('\n').split('\t')
    if len(t) >= 4 and t[1] == 'n' and 'fr>en' in t[3]:
        dbn[t[0].lower()].add(t[2].lower())

# ---------- criteres au niveau du synset ----------
def syn_feat(off):
    s = noun_syn.get(off)
    if not s: return None
    rel = msl_noun.get(off, set())
    return dict(lex=s['lex'], act=s['lex'] in LEX_ACTION, actb=s['lex'] in LEX_ACTB, event_link='event' in rel,
                msl_any=bool(rel), der=bool(s['der']), rels=rel)

def feats_from_offsets(offs):
    fs = [f for f in (syn_feat(o) for o in offs) if f]
    if not fs:
        return None
    r = {}
    r['n_sens'] = len(fs)
    r['C1a'] = any(f['act'] for f in fs)                 # au moins un sens act/event/communication/process
    r['C1p'] = fs[0]['act']                              # premier sens (EN : ordre de frequence)
    r['C1t'] = all(f['act'] for f in fs)                 # tous les sens
    r['C2e'] = any(f['event_link'] for f in fs)          # lien morphosemantique `event` depuis un verbe
    r['C2x'] = any(f['msl_any'] or f['der'] for f in fs) # tout lien morphosemantique ou derivationnel WN vers un verbe
    r['C2m'] = any(f['msl_any'] for f in fs)
    r['C2d'] = any(f['der'] for f in fs)
    r['C4'] = any(f['act'] and (f['msl_any'] or f['der']) for f in fs)    # meme sens : action ET lien verbal
    r['C4e'] = any(f['act'] and f['event_link'] for f in fs)              # meme sens : action ET lien `event`
    r['C1b'] = any(f['actb'] for f in fs)
    r['C1bp'] = fs[0]['actb']
    r['C4b'] = any(f['actb'] and (f['msl_any'] or f['der']) for f in fs)
    r['C4be'] = any(f['actb'] and f['event_link'] for f in fs)
    r['C4ce'] = any((f['actb'] or f['lex'] == 'noun.communication') and f['event_link'] for f in fs)
    r['lexs'] = sorted({f['lex'] for f in fs})
    r['lexs_act'] = sorted({f['lex'] for f in fs if f['act']})
    return r

def en_offsets(lemma):
    l = lemma.lower().replace(' ', '_')
    if l in noun_index: return noun_index[l], l
    for b in noun_exc.get(l, []):
        if b in noun_index: return noun_index[b], b
    return None, l

def extract_types(h):
    out = []
    for m in re.finditer(r"(?<![a-z])t\((?:'((?:[^'\\]|\\.)*)'|([^,()']*))\)", h):
        out.append((m.group(1) if m.group(1) is not None else m.group(2)))
    return out

SUFFIXES_FR = ('ation', 'ition', 'ution', 'sion', 'tion', 'ement', 'ment', 'age', 'ure', 'ance', 'ence', 'aison', 'ade', 'ée')

def classify(lang, lemmas):
    """retourne un dict de drapeaux pour une tete (ensemble de lemmes de type)."""
    res = dict(C1a=False, C1p=False, C1t=False, C2e=False, C2x=False, C2m=False, C2d=False, C3=False, C3o=False, C3s=False,
               C4=False, C4e=False, C4n=False, C1b=False, C1bp=False, C4b=False, C4be=False, C4ce=False, C6en=False, alt_C1b=False, C5fr=False, couvert=False, lexs=set(), alt_C1a=False, alt_C2e=False,
               alt_C4=False, alt_couvert=False, nl_types=set())
    for lem in lemmas:
        L = lem.lower()
        if lang == 'en':
            offs, _ = en_offsets(L)
            if offs:
                f = feats_from_offsets(offs)
                if f:
                    res['couvert'] = True
                    for k in ('C1a', 'C1p', 'C1t', 'C2e', 'C2x', 'C2m', 'C2d', 'C4', 'C4e', 'C1b', 'C1bp', 'C4b', 'C4be', 'C4ce'):
                        res[k] = res[k] or f[k]
                    res['lexs'] |= set(f['lexs'])
            # gerondif nominalise : lemme en -ing dont le radical est un verbe WordNet
            if L.endswith('ing') and len(L) > 5:
                for cand in (L[:-3], L[:-3] + 'e', L[:-4] if L[-4] == L[-5] else None):
                    if cand and cand in verb_index:
                        res['C6en'] = True
            key = L if L in nomlex else None
            if key is None:
                _, base = en_offsets(L)
                key = base if base in nomlex else None
            if key:
                r = nomlex[key]
                res['nl_types'] |= r['types']
                if 'NOM' in r['nomtypes']:
                    res['C3s'] = True
                if 'VERB-NOM' in r['types']:
                    res['C3'] = True
                    if r['of_subj'] or r['of_obj']: res['C3o'] = True
        else:
            offs = sorted(fra.get(L, []))
            if offs:
                f = feats_from_offsets(offs)
                if f:
                    res['couvert'] = True
                    for k in ('C1a', 'C1p', 'C1t', 'C2e', 'C2x', 'C2m', 'C2d', 'C4', 'C4e', 'C1b', 'C1bp', 'C4b', 'C4be', 'C4ce'):
                        res[k] = res[k] or f[k]
                    res['lexs'] |= set(f['lexs'])
            # alignement secondaire : traduction DBnary fr>en, puis criteres anglais (tous sens des traductions)
            for tr in dbn.get(L, []):
                offs2, _ = en_offsets(tr)
                if offs2:
                    f2 = feats_from_offsets(offs2)
                    if f2:
                        res['alt_couvert'] = True
                        res['alt_C1a'] = res['alt_C1a'] or f2['C1a']
                        res['alt_C1b'] = res['alt_C1b'] or f2['C1b']
                        res['alt_C2e'] = res['alt_C2e'] or f2['C2e']
                        res['alt_C4'] = res['alt_C4'] or f2['C4']
            if L.endswith(SUFFIXES_FR) and len(L) > 5:
                res['C5fr'] = True
    return res

# ---------- lecture des genitifs ----------
rows = list(csv.DictReader(open(BRUT, encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
CRIT = ['C1a', 'C1p', 'C1t', 'C2e', 'C2x', 'C2m', 'C2d', 'C4', 'C4e', 'C3', 'C3o', 'C3s', 'C1b', 'C1bp', 'C4b', 'C4be', 'C4ce', 'C6en']
out_rows = []
for r in rows:
    lem = extract_types(r['tete_types'])
    c = classify(r['langue'], lem)
    r2 = dict(r)
    r2['tete_lemmes'] = '|'.join(lem)
    r2['tete_sans_type'] = '1' if not lem else '0'
    r2['couvert'] = int(c['couvert'])
    r2['lexnames'] = ','.join(sorted(c['lexs']))
    for k in CRIT + ['C5fr', 'alt_C1a', 'alt_C1b', 'alt_C2e', 'alt_C4', 'alt_couvert']:
        r2[k] = int(c[k])
    r2['nomlex_types'] = ','.join(sorted(c['nl_types']))
    out_rows.append(r2)

# comptes
def lignes(rs):
    d = collections.defaultdict(list)
    for r in rs:
        d[(r['code'], r['langue'])].append(r)
    return d

stats = {}
for lang in ('fr', 'en'):
    rs = [r for r in out_rows if r['langue'] == lang]
    ls = lignes(rs)
    st = {'lignes_genitif_total': len(ls), 'relations_total': len(rs),
          'lignes_de_of': len({(r['code']) for r in rs if r['prep'] in ('de', 'of')}),
          'relations_sans_type_en_tete': sum(int(r['tete_sans_type']) for r in rs),
          'lignes_toutes_tetes_sans_type': sum(1 for k, v in ls.items() if all(r['tete_sans_type'] == '1' for r in v)),
          'relations_couvertes_ressource': sum(r['couvert'] for r in rs),
          'lignes_couvertes_ressource': sum(1 for k, v in ls.items() if any(r['couvert'] for r in v)),
          'lignes_alt_couvertes': sum(1 for k, v in ls.items() if any(r['alt_couvert'] for r in v))}
    for k in CRIT + ['C5fr', 'alt_C1a', 'alt_C1b', 'alt_C2e', 'alt_C4']:
        if lang == 'fr' and k in ('C3', 'C3o', 'C3s', 'C1p', 'C1bp', 'C6en'): continue
        if lang == 'en' and k.startswith('alt_'): continue
        st['relations_' + k] = sum(r[k] for r in rs)
        st['lignes_' + k] = sum(1 for kk, v in ls.items() if any(r[k] for r in v))
    stats[lang] = st

json.dump(stats, open(os.path.join(SORTIE, 'comptes.json'), 'w'), ensure_ascii=False, indent=1, sort_keys=True)
cols = list(out_rows[0].keys())
with open(os.path.join(SORTIE, 'genitifs_annotes.tsv'), 'w', encoding='utf8', newline='') as f:
    w = csv.DictWriter(f, fieldnames=cols, delimiter='\t', quoting=csv.QUOTE_NONE, quotechar=None, escapechar=None)
    w.writeheader()
    for r in out_rows: w.writerow(r)

meta = dict(n_msl=n_msl, rels_msl=dict(rels), n_nomlex_entries=len(nomlex),
            n_nomlex_verbnom=sum(1 for v in nomlex.values() if 'VERB-NOM' in v['types']),
            n_fra_noms=len(fra), n_dbn=len(dbn), n_noun_syn=len(noun_syn), n_noun_index=len(noun_index),
            nomlex_types=collections.Counter(t for v in nomlex.values() for t in v['types']))
json.dump(meta, open(os.path.join(SORTIE, 'ressources_meta.json'), 'w'), ensure_ascii=False, indent=1, default=list)
print(json.dumps(stats, indent=1))
print(json.dumps(meta, indent=1, default=list))
