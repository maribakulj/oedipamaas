#!/usr/bin/env python3
"""Accord de chaque annotateur (C, D) avec l'étalon adjugé, par la règle de comparaison proposée et en exact."""
import json, os, sys
from collections import Counter
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from ic import anc
from comparaison import charge_etalon, classe, mesure
ET = charge_etalon()
def charge(p): return {json.loads(l)['cas']: json.loads(l) for l in open(p, encoding='utf8')}
ANN = {'C': charge('/home/user/scratch/semantic-annotator_recits_etalon_C/etalon.jsonl'),
       'D': charge('/home/user/scratch/semantic-annotator_recits_etalon_D/etalon.jsonl')}
def bases(rec, k): return {x['notation'] for x in rec[k] if not x.get('justification', '').startswith('ancêtre')}
def tout(rec, k): return {x['notation'] for x in rec[k]}
def jac(a, b): return len(a & b) / len(a | b) if (a | b) else 1.0
out = []
for nom, A in ANN.items():
    out.append(f'===== Annotateur {nom} -> étalon adjugé =====')
    # figure
    cl = Counter(); pr = []; rp = []; rpt = []; hp = []; hr = []; jx = []; jt = []
    rpn = [0, 0]; rptn = [0, 0]
    for cas, rec in ET.items():
        E = bases(A[cas], 'codes_figure')
        m = mesure(E, rec)
        for c, l in m['classes'].items():
            for e in l:
                cert = classe(e, rec)[1]
                cl[c + (' (basse)' if cert == 'basse' else '')] += 1
        if m['precision_stricte'] is not None: pr.append(m['precision_stricte'])
        if m['rappel'] is not None: rp.append(m['rappel'])
        if m['rappel_theme'] is not None: rpt.append(m['rappel_theme'])
        rpn[0] += m['rappel_n'][0]; rpn[1] += m['rappel_n'][1]
        rptn[0] += m['rappel_theme_n'][0]; rptn[1] += m['rappel_theme_n'][1]
        if m['hP'] is not None: hp.append(m['hP'])
        if m['hR'] is not None: hr.append(m['hR'])
        adj = {x['notation'] for x in rec['codes_figure']}
        jx.append(jac(E, adj))
        jt.append(jac(tout(A[cas], 'codes_figure'), adj | {x['notation'] for x in rec['codes_figure_fermeture']}))
    moy = lambda l: sum(l) / len(l) if l else float('nan')
    out.append('FIGURE (codes de base de l annotateur classés par la règle de comparaison) :')
    for c, n in sorted(cl.items(), key=lambda z: -z[1]): out.append(f'   {c:45s} {n}')
    out.append(f'   précision stricte moyenne par cas (basse exclue) : {moy(pr):.3f}')
    out.append(f'   rappel des bases adjugées (haute+moyenne) : micro {rpn[0]}/{rpn[1]} = {rpn[0]/rpn[1]:.3f} ; moyenne par cas {moy(rp):.3f}')
    out.append(f'   rappel des thèmes : micro {rptn[0]}/{rptn[1]} = {rptn[0]/rptn[1]:.3f} ; moyenne par cas {moy(rpt):.3f}')
    out.append(f'   hP {moy(hp):.3f} ; hR {moy(hr):.3f}')
    out.append(f'   Jaccard exact bases/bases adjugées (moyenne par cas) : {moy(jx):.3f} ; toutes entrées / bases+fermeture : {moy(jt):.3f}')
    # sujet
    js = []; cov = [0, 0]
    for cas, rec in ET.items():
        S = bases(A[cas], 'codes_sujet'); adj = {x['notation'] for x in rec['codes_sujet']}
        js.append(jac(S, adj))
        for s in S:
            cov[1] += 1
            if s in adj or any(a in anc(s) or s in anc(a) for a in adj): cov[0] += 1
    out.append(f'SUJET : Jaccard exact (bases) moyen {moy(js):.3f} ; codes de l annotateur égaux ou sur la même ligne hiérarchique qu un code adjugé : {cov[0]}/{cov[1]}')
    # interdits
    ji = []; m_ = [0, 0]; ty = [0, 0]; conflits = []
    for cas, rec in ET.items():
        I = {x['notation']: x['erreur'] for x in A[cas]['codes_interdits_figure']}
        adj = {x['notation'] for x in rec['codes_interdits_figure']}
        ji.append(jac(set(I), adj))
        for n, t in I.items():
            m_[1] += 1
            c, cert = classe(n, rec)
            if c.startswith('interdit:'):
                m_[0] += 1; ty[1] += 1
                if c.split(':')[1] == t: ty[0] += 1
            elif c in ('exact', 'generalisation'):
                conflits.append(f'{cas}:{n} (interdit chez {nom}, figure adjugée)')
        for x in A[cas]['codes_figure']:
            c, cert = classe(x['notation'], rec)
            if c.startswith('interdit:'):
                conflits.append(f'{cas}:{x["notation"]} (figure chez {nom}, interdit adjugé {c.split(":")[1]})')
    out.append(f'INTERDITS : Jaccard exact moyen {moy(ji):.3f} ; interdits de l annotateur couverts par un interdit adjugé (règle de portée) : {m_[0]}/{m_[1]} ; même type d erreur : {ty[0]}/{ty[1]}')
    out.append(f'CONFLITS figure/interdit avec l étalon adjugé : {len(conflits)}')
    for c in conflits: out.append('   ' + c)
    out.append('')
open(os.path.join(ICI, 'ACCORD_ANNOTATEURS.txt'), 'w', encoding='utf8').write('\n'.join(out) + '\n')
print('\n'.join(out))
