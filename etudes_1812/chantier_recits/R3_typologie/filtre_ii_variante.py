#!/usr/bin/env python3
"""Révision R3, point 4 : variante du filtre (ii) qui exclut les codes SANS terme de preuve. Lecture seule : importe
comparer_etalon.py (qui importe comparaison.py de l'étalon, sans bytecode) et rejoue ses comptes ; n'écrit que dans le brouillon.
Les mesures publiées ne sont pas modifiées : on calcule une colonne de plus, à côté.

Filtres : (i) statut >= conditionnel (inchangé) ; (ii) tous les codes (inchangé) ; (ii') tous les codes qui portent au moins un
terme de preuve (satisfaction.preuves non vide), quel que soit leur statut.
Sortie : travail/filtre_ii_variante.json et un tableau sur la sortie standard.
"""
import sys, json
from collections import Counter
sys.dont_write_bytecode = True
sys.path.insert(0, '/home/user/donnees/etudes/chantier_recits/R3_mesures/comparaison')
import comparer_etalon as ce

OUT = '/home/user/scratch/formal-architect_recits_typologie/travail/filtre_ii_variante.json'

def main():
    comparaison, ic, construire_etalon = ce.importer_reference()
    etalon = ce.charger_etalon()
    ev = ce.Evaluateur({'complet': etalon}, comparaison, ic, construire_etalon)
    res = {}
    for passage in ce.PASSAGES:
        P = ce.charger_passage(ce.MESURES / passage, etalon)
        meta = P['meta']
        preuves = {}
        for mode in ce.MODES:
            for c in ce.CONFIGS:
                for s in ce.lire_jsonl(ce.MESURES / passage / 'brut' / mode / f'{c}.jsonl'):
                    for co in s.get('codes') or []:
                        preuves[(mode, c, s['document'], co['notation'])] = len((co.get('satisfaction') or {}).get('preuves') or [])
        doc_de = {}
        for r in ce.lire_jsonl(ce.MESURES / passage / 'resultats.jsonl'):
            doc_de[(r['mode'], r['config'], r['ligne_id'])] = r.get('document')
        for mode in ce.MODES:
            for c in ce.CONFIGS:
                tot = {'i': Counter(), 'ii': Counter(), 'ii_prime': Counter()}
                retires = Counter()
                for (m, cf, l), o in P['obs'].items():
                    if (m, cf) != (mode, c): continue
                    cas = meta[l]['cas']; doc = doc_de[(m, cf, l)]
                    codes = o['codes']
                    sel = {'i': ce.filtre_codes(codes, 'conditionnel_ou_plus'), 'ii': ce.filtre_codes(codes, 'tous'),
                           'ii_prime': {n for n in codes if preuves.get((m, cf, doc, n), 0) > 0}}
                    for n, st in codes.items():
                        if preuves.get((m, cf, doc, n), 0) == 0:
                            retires[st] += 1
                            cl, cert = ev.classe('complet', cas, n)
                            if cl.startswith('interdit') and cert != 'basse': retires['interdit_juge'] += 1
                    for k, s in sel.items():
                        S = ev.comptes('complet', cas, s, controle=False, hierarchique=False)
                        S['interdits'] = sum(v for kk, v in S.items() if kk.startswith('c:interdit'))
                        tot[k].update(S)
                d = {}
                for k, S in tot.items():
                    v = ce.valeurs(S)
                    d[k] = {'n_codes': S['n'], 'interdits_juges': S['interdits'], 'P_stricte': v['P_stricte'], 'R': v['R'],
                            'R_theme': v['R_theme'], 'trouv': S['trouv'], 'bases': S['bases'], 'trouv_theme': S['trouv_theme'],
                            'bases_theme': S['bases_theme']}
                d['codes_sans_preuve_par_statut'] = dict(retires)
                res.setdefault(passage, {}).setdefault(mode, {})[c] = d
    json.dump(res, open(OUT, 'w'), ensure_ascii=False, indent=1)
    f = lambda x: '-' if x is None else '%.4f' % x
    print('passage mode conf | (ii) n interd R R_th | (ii\') n interd R R_th | (i) R R_th | sans preuve')
    for p in res:
        for m in res[p]:
            for c in res[p][m]:
                d = res[p][m][c]
                print(p, m, c, '|', d['ii']['n_codes'], d['ii']['interdits_juges'], f(d['ii']['R']), '%d/%d' % (d['ii']['trouv_theme'], d['ii']['bases_theme']),
                      '|', d['ii_prime']['n_codes'], d['ii_prime']['interdits_juges'], f(d['ii_prime']['R']), '%d/%d' % (d['ii_prime']['trouv_theme'], d['ii_prime']['bases_theme']),
                      '|', f(d['i']['R']), '%d/%d' % (d['i']['trouv_theme'], d['i']['bases_theme']), '|', d['codes_sans_preuve_par_statut'])

main()
