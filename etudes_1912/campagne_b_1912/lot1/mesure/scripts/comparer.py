#!/usr/bin/env python3
"""Mesure lot 1 (campagne B) : comparaison des trois états sur l'ensemble commun des textes complets dans les trois états.
États : avant (code main ec1dec2b, base_main_1912) ; d2seul (base_lot1_d2seul, interpretation.pl de main) ; apres (D2 + D1b, wt-lot1, base_lot1).
Usage : python3 -I comparer.py RES_DIR CORPUS_DIR SORTIE_DIR [--ids-texte FICHIER_RES_SUPPLEMENTAIRE]
Entrées : RES_DIR/{avant,d2seul,apres}/compact.jsonl (lancer_commande.py) ; corpus (lecture seule).
Sorties (SORTIE_DIR) : completude.tsv, textes_statuts.tsv, codes_diff_<comparaison>.tsv, tableaux_<comparaison>.tsv, attribution.tsv, effectifs.tsv.
Définitions : code déclenché = élément de `codes` de la sortie de la commande ; gagné/perdu = présent dans un seul des deux états ;
statut changé = (statut de compilation, raisons, statut de satisfaction, exploitabilité) différent ; hyp = mêmes statuts mais hypothèses
ou listes de noms de la preuve différentes ; nature de l'appui = « nom » si une preuve du code s'appuie sur une liste de noms
(nom(v(_),[…]) dans le terme de preuve) ou une hypothèse de désignation, sinon « autre » (état où le code existe ; pour un statut changé : avant)."""
import sys, os, json, re, collections, argparse

ETATS = ('avant', 'd2seul', 'apres')
COMP = {'total': ('avant', 'apres'), 'D2': ('avant', 'd2seul'), 'D1b': ('d2seul', 'apres')}

def lire_compact(p):
    d = {}
    for l in open(p, encoding='utf-8'):
        r = json.loads(l); d[r['id']] = r
    return d

def corpus(rep):
    t = collections.OrderedDict()
    for lg in ('fr', 'en'):
        for l in open(os.path.join(rep, f'textes_{lg}.jsonl'), encoding='utf-8'):
            d = json.loads(l); t[d['id']] = d
    return t

def genre(d):
    if d['langue'] == 'fr': return 'joconde:' + (d.get('domaine_filtrage') or '?')
    return d['institution']

RE_VAR = re.compile(r"\b(?:pn_|n_|v_)?e_\d+(?:_\d+)*\b|\bv_\d+(?:_\d+)*\b|\bpn_\d+(?:_\d+)*\b|\bn_\d+(?:_\d+)*\b")
def nh(c):
    """hypothèses du code, noms des entités du lecteur (e_4_21…) effacés : ils dépendent de la preuve retenue, non du sens de l'hypothèse"""
    return sorted(RE_VAR.sub('X', h) for h in c['h'])

def nature(c):
    return 'nom' if (c.get('noms') or c.get('hd')) else 'autre'

def cle(c):
    """statut d'un code : statut de compilation, statut de satisfaction, exploitabilité"""
    return (c['c'], c['s'], c['x'], c['xr'])

def raisons(c):
    return tuple(c['cr'])

def tsv(chemin, cols, lignes):
    with open(chemin, 'w', encoding='utf-8') as g:
        g.write('\t'.join(cols) + '\n')
        for r in lignes:
            g.write('\t'.join(str(r.get(c, '')).replace('\t', ' ').replace('\n', ' ') for c in cols) + '\n')

def diff(A, B, ids, T):
    out = []
    for i in ids:
        ca = {c['n']: c for c in A[i]['codes']}; cb = {c['n']: c for c in B[i]['codes']}
        def rec(kind, n, x, y):
            c = x or y
            return dict(type=kind, id=i, langue=T[i]['langue'], genre=genre(T[i]), notation=n, div1=n[0], div2=n[:2], nature=nature(c),
                        avant=('' if x is None else f"{x['c']}/{x['s']}/{'expl' if x['x'] else x['xr']}"),
                        apres=('' if y is None else f"{y['c']}/{y['s']}/{'expl' if y['x'] else y['xr']}"),
                        cr_avant=('' if x is None else '|'.join(x['cr'])), cr_apres=('' if y is None else '|'.join(y['cr'])),
                        noms_avant=('' if x is None else ' ; '.join(x['noms'])), noms_apres=('' if y is None else ' ; '.join(y['noms'])),
                        hyp_avant=('' if x is None else ' ; '.join(x['h'])), hyp_apres=('' if y is None else ' ; '.join(y['h'])))
        for n in sorted(set(cb) - set(ca)): out.append(rec('gagne', n, None, cb[n]))
        for n in sorted(set(ca) - set(cb)): out.append(rec('perdu', n, ca[n], None))
        for n in sorted(set(ca) & set(cb)):
            if cle(ca[n]) != cle(cb[n]): out.append(rec('statut', n, ca[n], cb[n]))
            elif raisons(ca[n]) != raisons(cb[n]): out.append(rec('raisons', n, ca[n], cb[n]))
            elif sorted(ca[n]['noms']) != sorted(cb[n]['noms']): out.append(rec('noms', n, ca[n], cb[n]))
            elif nh(ca[n]) != nh(cb[n]): out.append(rec('hyp', n, ca[n], cb[n]))
    return out

COLS = ['type', 'id', 'langue', 'genre', 'notation', 'div1', 'div2', 'nature', 'avant', 'apres', 'cr_avant', 'cr_apres', 'noms_avant', 'noms_apres', 'hyp_avant', 'hyp_apres']

def tableaux(D, ids, T, R, etat_ref, chemin):
    """décomptes : par dimension, nombre de codes gagnés/perdus/statut/hyp, de textes touchés, et nombre de codes de l'état de référence"""
    dims = {'langue': lambda i, n, nat: T[i]['langue'], 'genre': lambda i, n, nat: genre(T[i]), 'div1': lambda i, n, nat: n[0],
            'div2': lambda i, n, nat: n[:2], 'nature': lambda i, n, nat: nat, 'tout': lambda i, n, nat: 'tout'}
    base = collections.defaultdict(lambda: [0, 0])   # (dim, val) -> [textes, codes de référence]
    for i in ids:
        for dn, f in dims.items():
            if dn in ('langue', 'genre', 'tout'):
                base[(dn, f(i, '', ''))][0] += 1
        for c in R[etat_ref][i]['codes']:
            for dn, f in dims.items():
                base[(dn, f(i, c['n'], nature(c)))][1] += 1
    cnt = collections.defaultdict(lambda: collections.Counter()); tx = collections.defaultdict(set); nt = collections.defaultdict(set)
    for d in D:
        for dn, f in dims.items():
            k = (dn, f(d['id'], d['notation'], d['nature']))
            cnt[k][d['type']] += 1; tx[k].add(d['id']); nt[k].add(d['notation'])
    lignes = []
    for k in sorted(set(cnt) | set(base)):
        c = cnt.get(k, collections.Counter())
        lignes.append(dict(dimension=k[0], valeur=k[1], textes=base[k][0] if k[0] in ('langue', 'genre', 'tout') else '', codes_ref=base[k][1],
                           gagnes=c['gagne'], perdus=c['perdu'], statuts_changes=c['statut'], raisons_changees=c['raisons'], noms_changes=c['noms'], hyp_changees=c['hyp'], textes_touches=len(tx.get(k, ())), notations_distinctes=len(nt.get(k, ()))))
    tsv(chemin, ['dimension', 'valeur', 'textes', 'codes_ref', 'gagnes', 'perdus', 'statuts_changes', 'raisons_changees', 'noms_changes', 'hyp_changees', 'textes_touches', 'notations_distinctes'], lignes)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('res'); ap.add_argument('corpus'); ap.add_argument('sortie')
    a = ap.parse_args()
    os.makedirs(a.sortie, exist_ok=True)
    R = {e: lire_compact(os.path.join(a.res, e, 'compact.jsonl')) for e in ETATS}
    T = corpus(a.corpus); ids = [i for i in T if all(i in R[e] for e in ETATS)]   # textes traités dans les trois états
    print('textes traités dans les trois états :', len(ids), 'sur', len(T))
    comm = [i for i in ids if all(R[e][i]['st'] == 'ok' for e in ETATS)]; cs = set(comm)
    lignes = []
    for lg in ('fr', 'en', 'tous'):
        sel = [i for i in ids if lg == 'tous' or T[i]['langue'] == lg]
        for e in ETATS:
            c = collections.Counter(R[e][i]['st'] for i in sel)
            lignes.append(dict(langue=lg, etat=e, textes=len(sel), **{k: c.get(k, 0) for k in ('ok', 'interrompu', 'incomplet', 'erreur', 'sans_sortie')}))
        lignes.append(dict(langue=lg, etat='commun_3_etats', textes=len(sel), ok=sum(1 for i in sel if i in cs)))
        lignes.append(dict(langue=lg, etat='exclus_du_commun', textes=len(sel), ok=sum(1 for i in sel if i not in cs)))
    tsv(os.path.join(a.sortie, 'completude.tsv'), ['langue', 'etat', 'textes', 'ok', 'interrompu', 'incomplet', 'erreur', 'sans_sortie'], lignes)
    tsv(os.path.join(a.sortie, 'textes_statuts.tsv'), ['id', 'langue', 'genre', 'avant', 'd2seul', 'apres', 'commun'],
        [dict(id=i, langue=T[i]['langue'], genre=genre(T[i]), commun=int(i in cs), **{e: R[e][i]['st'] for e in ETATS}) for i in ids])
    json.dump(comm, open(os.path.join(a.sortie, 'commun_ids.json'), 'w'))
    # différences, sur l'ensemble commun
    Ds = {}
    for nom, (x, y) in COMP.items():
        Ds[nom] = diff(R[x], R[y], comm, T)
        tsv(os.path.join(a.sortie, f'codes_diff_{nom}.tsv'), COLS, Ds[nom])
        tableaux(Ds[nom], comm, T, R, x, os.path.join(a.sortie, f'tableaux_{nom}.tsv'))
    # attribution : motif de présence (avant, d2seul, apres) pour chaque couple (texte, code) dont l'un des états diffère
    att = collections.Counter(); ex = collections.defaultdict(list)
    for i in comm:
        cs3 = [{c['n']: c for c in R[e][i]['codes']} for e in ETATS]
        for n in set().union(*cs3):
            pres = tuple(int(n in c) for c in cs3)
            sig = [(cle(c[n]), raisons(c[n])) if n in c else None for c in cs3]
            hp = [(nh(c[n]), sorted(c[n]['noms'])) if n in c else None for c in cs3]
            if len(set(pres)) == 1 and len(set(sig)) == 1 and all(repr(h) == repr(hp[0]) for h in hp): continue
            motif = ''.join(map(str, pres))
            if all(pres):
                def ch(x, y):
                    if sig[x][0] != sig[y][0]: return 'S'
                    if sig[x][1] != sig[y][1]: return 'R'
                    if hp[x][1] != hp[y][1]: return 'N'
                    return 'H' if hp[x][0] != hp[y][0] else '='
                a_ = ch(0, 1); b_ = ch(1, 2)
                motif += f' D2:{a_} D1b:{b_}'
            att[(T[i]['langue'], motif)] += 1; ex[motif].append((i, n))
    tsv(os.path.join(a.sortie, 'attribution.tsv'), ['langue', 'motif_avant_d2seul_apres', 'effectif'],
        [dict(langue=k[0], motif_avant_d2seul_apres=k[1], effectif=v) for k, v in sorted(att.items())])
    # effectifs globaux sur l'ensemble commun
    ef = []
    for e in ETATS:
        for lg in ('fr', 'en'):
            sel = [i for i in comm if T[i]['langue'] == lg]
            ef.append(dict(etat=e, langue=lg, textes=len(sel), codes=sum(len(R[e][i]['codes']) for i in sel),
                           textes_avec_code=sum(1 for i in sel if R[e][i]['codes'])))
    tsv(os.path.join(a.sortie, 'effectifs.tsv'), ['etat', 'langue', 'textes', 'codes', 'textes_avec_code'], ef)
    print('commun', len(comm), 'de', len(ids), {k: collections.Counter(d['type'] for d in v) for k, v in Ds.items()})

if __name__ == '__main__': main()
