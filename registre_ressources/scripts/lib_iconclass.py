"""Lecture des textes Iconclass (lecture seule). Aucun repli silencieux : une ligne mal formée lève une erreur.
Les chemins 'fichier' sont donnés relativement à /home/user/donnees/."""
import os, re, glob
D = '/home/user/donnees'
R = D + '/ressources/iconclass'
ALL = D + '/iconclass-data'          # même commit (0595358b), 13 langues ; sert à la comparaison inter-langues
LANGS = ['cz', 'de', 'en', 'es', 'fi', 'fr', 'hu', 'it', 'jp', 'nl', 'pl', 'pt', 'zh']

def _files(lang, root):
    fs = sorted(glob.glob('%s/txt/%s/*.txt' % (root, lang)))
    return [f for f in fs if not f.endswith('_keys.txt')]

SANS_BARRE = {}

def load_lang(lang, root=None):
    """Retourne {notation: [(fichier_relatif, ligne, texte), ...]} (liste : les clés dupliquées sont conservées)."""
    root = root or (R if lang in ('en', 'fr') else ALL)
    d = {}
    for f in _files(lang, root):
        rel = os.path.relpath(f, D)
        with open(f, encoding='utf-8') as fh:
            for i, l in enumerate(fh, 1):
                l = l.rstrip('\n')
                if l == '':
                    continue
                if '|' not in l:
                    if lang in ('en', 'fr'):
                        raise ValueError('ligne sans | : %s:%d' % (rel, i))
                    SANS_BARRE.setdefault(lang, []).append((rel, i))   # autres langues : comptées, non lues, signalées par l'appelant
                    continue
                n, t = l.split('|', 1)
                d.setdefault(n, []).append((rel, i, t))
    return d

def load_notations():
    """children, parents, ligne de 'N ' dans notations.txt"""
    ch = {}; info = {}; cur = None; fld = None
    with open(R + '/notations.txt', encoding='utf-8') as fh:
        for i, l in enumerate(fh, 1):
            l = l.rstrip('\n')
            if l == '$':
                cur = None; continue
            if l.startswith('N '):
                cur = l[2:]; ch[cur] = []; info[cur] = i; fld = None
            elif l.startswith('; '):
                if fld == 'C':
                    ch[cur].append(l[2:])
            else:
                fld = l.split(' ', 1)[0]
                if fld == 'C':
                    ch[cur].append(l[2:])
    par = {}
    for p, cs in ch.items():
        for c in cs:
            par.setdefault(c, []).append(p)
    return ch, par, info


def load_kw(lang):
    """Mots-clés : {notation: [(fichier_relatif, ligne, mot_clé), ...]}. fr : ressources/iconclass/kw/fr ; autres : iconclass-data/kw/<lang>."""
    root = R if lang == 'fr' else ALL
    d = {}
    for f in sorted(glob.glob('%s/kw/%s/kw_%s_*.txt' % (root, lang, lang))):
        if f.endswith('_keys.txt') or f.endswith('_refs.txt'):
            continue
        rel = os.path.relpath(f, D)
        with open(f, encoding='utf-8') as fh:
            for i, l in enumerate(fh, 1):
                l = l.rstrip('\n')
                if l == '' or '|' not in l:
                    continue
                n, k = l.split('|', 1)
                d.setdefault(n, []).append((rel, i, k))
    return d
