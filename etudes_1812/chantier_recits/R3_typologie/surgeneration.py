#!/usr/bin/env python3
"""Surgénération : d'où viennent les codes C1 M0 complet (statut >= conditionnel), par la trace de la preuve minimale.
Écrit travail/codes_c1_m0_mecanisme.jsonl et imprime les distributions."""
import sys, json, collections, re
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import *
from trace_code import resume_preuve
GE = {'etabli', 'etablissable', 'candidat', 'conditionnel'}

def classe_par_ligne(mode='M0', conf='C1', passage='complet'):
    out = {}
    for d in jl(M + '/comparaison/codes_par_ligne.jsonl'):
        if d['mode'] == mode and d['config'] == conf and d.get('passage', 'complet') == passage:
            for st, L in d['par_statut'].items():
                for c in L: out[(d['ligne'], c['notation'])] = c['classe']
    return out

def mecanisme(co, G, langue):
    prfs = co['satisfaction'].get('preuves', [])
    rs = [resume_preuve(p, G) for p in prfs]
    best = min(rs, key=lambda p: (p['n_hyp'], len(p['justifs'])))
    js = best['justifs']
    at = [j['atome'].split('(')[0] for j in js]
    ap = [j['appui'] for j in js]
    rq = requete(co['notation'], langue)
    suff = srepr(rq['suff'].a[1]) if rq else ''
    raisons = ' '.join(co['compilation']['raisons'])
    disj = suff.startswith('ou(')
    natures = set(best['hyp_natures'])
    if all(a == 'nom' for a in at): m = 'M1_nom_seul'
    elif disj and len(js) < len(re.findall(r'\b(type|evenement|nom|propriete)\(', suff)) and len(js) == 1:
        m = 'M2_disjonction_un_membre'
    elif re.search(r'non_couvert\(', raisons) and len(js) == 1:
        m = 'M3_libelle_tronque'
    elif 'chemin' in ap:
        m = 'M4_chemin_hyperonymie_sens_suppose'
    elif 'connaissance_non_attestee' in natures:
        m = 'M5_sens_non_atteste_wolf'
    else:
        m = 'M6_appui_direct'
    n_types = len([a for a in at if a in ('type', 'evenement')])
    mots = [j['surface'] for j in js if j['atome'].startswith(('type', 'evenement'))]
    return {'mecanisme': m, 'n_justifs': len(js), 'atomes': at, 'appuis': ap, 'natures': sorted(natures),
            'mots': mots, 'type_requete': rq and rq['type'], 'compilation': co['compilation']['statut'],
            'un_seul_atome': len(js) == 1, 'roles_ou_relations': any(a in ('role', 'relation') for a in at)}

if __name__ == '__main__':
    mode = sys.argv[1] if len(sys.argv) > 1 else 'M0'
    cl = classe_par_ligne(mode)
    B = brut('complet', mode, 'C1'); Gs = graphes('complet', mode, 'C1')
    out = open(OUT + '/travail/codes_c1_%s_mecanisme.jsonl' % mode.lower(), 'w')
    for l, d in sorted(B.items()):
        G = Graphe(Gs[l])
        for co in d['codes']:
            if co['satisfaction']['statut'] not in GE: continue
            m = mecanisme(co, G, lang_de(l))
            m.update({'ligne': l, 'notation': co['notation'], 'statut': co['satisfaction']['statut'],
                      'classe_etalon': cl.get((l, co['notation']))})
            out.write(json.dumps(m, ensure_ascii=False) + '\n')
