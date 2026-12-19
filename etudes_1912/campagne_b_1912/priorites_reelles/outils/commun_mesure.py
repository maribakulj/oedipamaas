"""Fonctions communes des scripts de mesure (campagne B, priorités réelles, 19/12/2026). Python : instrument de mesure externe au moteur."""
import csv, json, math, os, hashlib, collections

def unesc(s):
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == '\\' and i + 1 < len(s):
            n = s[i + 1]
            out.append({'n': '\n', 't': '\t', 'r': '\r', '\\': '\\'}.get(n, '\\' + n)); i += 2
        else:
            out.append(c); i += 1
    return ''.join(out)

def lire_tsv(chemin, entete=True):
    with open(chemin, encoding='utf-8', newline='') as f:
        lignes = f.read().split('\n')
    if lignes and lignes[-1] == '': lignes.pop()
    cols = lignes[0].split('\t')
    return [dict(zip(cols, l.split('\t'))) for l in lignes[1:] if l and not l.startswith('#')]

def ecrire_tsv(chemin, cols, lignes):
    with open(chemin, 'w', encoding='utf-8') as g:
        g.write('\t'.join(cols) + '\n')
        for r in lignes:
            g.write('\t'.join(str(r[c]).replace('\t', ' ').replace('\n', ' ') for c in cols) + '\n')

def sha256(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''): h.update(b)
    return h.hexdigest()

def wilson(k, n, z=1.96):
    if n == 0: return (0.0, 0.0)
    p = k / n; d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d; h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return (max(0.0, c - h), min(1.0, c + h))

def corpus(rep):
    """texte : id -> dict(langue, source, institution, cle_institution, strate, titre, description, precisions)"""
    t = collections.OrderedDict()
    for lg in ('fr', 'en'):
        for l in open(os.path.join(rep, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l)
            t[d['id']] = {k: d.get(k) for k in ('langue', 'source', 'institution', 'cle_institution', 'strate', 'titre', 'description', 'precisions', 'texte')}
    return t

def texte_moteur(d):
    """le texte envoyé au moteur (voir lire_corpus.py)"""
    titre = (d['titre'] or '').strip()
    corps = [x.strip() for x in (d.get('description') or '', d.get('precisions') or '') if x and x.strip()]
    return (titre + '. ' + '. '.join(corps)) if corps else titre

def rangs_moyens(valeurs):
    """rangs (1 = plus grand) avec moyenne des ex æquo"""
    idx = sorted(range(len(valeurs)), key=lambda i: -valeurs[i]); r = [0.0] * len(valeurs); i = 0
    while i < len(idx):
        j = i
        while j + 1 < len(idx) and valeurs[idx[j + 1]] == valeurs[idx[i]]: j += 1
        for k in range(i, j + 1): r[idx[k]] = (i + j) / 2 + 1
        i = j + 1
    return r

def spearman(x, y):
    n = len(x)
    if n < 3: return float('nan')
    rx, ry = rangs_moyens([-v for v in x]), rangs_moyens([-v for v in y])   # rangs croissants des valeurs
    mx, my = sum(rx) / n, sum(ry) / n
    sxy = sum((a - mx) * (b - my) for a, b in zip(rx, ry)); sxx = sum((a - mx) ** 2 for a in rx); syy = sum((b - my) ** 2 for b in ry)
    return sxy / math.sqrt(sxx * syy) if sxx > 0 and syy > 0 else float('nan')
