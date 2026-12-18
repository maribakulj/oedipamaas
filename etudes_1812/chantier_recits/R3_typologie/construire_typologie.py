#!/usr/bin/env python3
"""Construit typologie.jsonl (un enregistrement par écart classé) et ECHANTILLON_VERIFICATION.jsonl (30 écarts, graine
20261222) à partir des traces (brut, graphes, index des requêtes, sonde de satisfaction). Lecture seule hors du brouillon.

Types d'écart :
  transfert                 code en classe interdit (passage complet, C1/C3/C4, M0 et M1)
  attribution_sans_figuration  code >= conditionnel en C3/C4 qui n'est pas un interdit (T2 ; M0)
  omission                  base de l'étalon (haute+moyenne) non retrouvée, C1 M0 complet
  surgeneration_hors_etalon code C1 M0 complet >= conditionnel, classe hors_etalon (non jugé ici)
  contraint                 écart propre au passage contraint (M0 C1) : base perdue par interruption, ou code incomplet
                            sans preuve compté comme interdit dans le filtre (ii)
"""
import sys, json, random, collections
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import *
from trace_code import trace
from classer import classer, preuve_minimale
from omissions import omissions, codes_ligne
from omissions_classees import classe_omission

GE = {'etabli', 'etablissable', 'candidat', 'conditionnel'}
out = []

def preuve_compacte(t):
    if not t or not t.get('preuves'): return None
    p = preuve_minimale(t)
    return {'justifications': [{'atome': j['atome'], 'appui': j['appui'], 'mot': j['surface'],
                                'modalite': j['qual'][0] if j['qual'] else None, 'portee': j['qual'][1] if j['qual'] else None}
                               for j in p['justifs']],
            'hypotheses': p['hyp_natures'], 'verificateur': p['verificateur']}

# 1. transferts
for l in open(OUT + '/travail/transferts_traces.jsonl'):
    t = json.loads(l)
    r = classer(t)
    out.append({'type_ecart': 'transfert', 'passage': 'complet', 'mode': t['mode'], 'config': t['config'],
                'ligne': t['ligne'], 'notation': t['notation'], 'libelle_en': t['libelle'], 'statut': t['statut'],
                'type_interdit_etalon': t['etalon_type'], 'certitude_etalon': t['certitude_etalon'],
                'classe': r['classe'], 'forme': r['forme'], 'composant': r['composant'], 'secondaires': r['secondaires'],
                'polysemie_K': r['polysemie'], 'requete': {'type': t['requete_type'], 'suff': t['suff'],
                'compilation': t['compilation']}, 'preuve_minimale': preuve_compacte(t), 'texte': t['texte']})

# 2. attributions sans figuration (C3/C4, M0) hors transferts
trans = {(d['ligne'], d['notation'], d['config']) for d in jl(M + '/comparaison/transferts_detail.jsonl')
         if d['passage'] == 'complet' and d['mode'] == 'M0'}
cpl = collections.defaultdict(dict)
for d in jl(M + '/comparaison/codes_par_ligne.jsonl'):
    if d['passage'] == 'complet':
        for st, L in d['par_statut'].items():
            for c in L: cpl[(d['mode'], d['config'], d['ligne'])][c['notation']] = c['classe']
for conf in ('C3', 'C4'):
    B = brut('complet', 'M0', conf)
    for lg, d in sorted(B.items()):
        for co in d['codes']:
            if co['satisfaction']['statut'] not in GE or (lg, co['notation'], conf) in trans: continue
            t = trace('complet', 'M0', conf, lg, co['notation']); t['config'] = conf
            r = classer(t)
            out.append({'type_ecart': 'attribution_sans_figuration', 'passage': 'complet', 'mode': 'M0', 'config': conf,
                        'ligne': lg, 'notation': co['notation'], 'libelle_en': t['libelle'], 'statut': t['statut'],
                        'classe_etalon': cpl[('M0', conf, lg)].get(co['notation']),
                        'classe': r['classe'], 'forme': r['forme'], 'composant': r['composant'],
                        'secondaires': r['secondaires'], 'polysemie_K': r['polysemie'],
                        'requete': {'type': t['requete_type'], 'suff': t['suff'], 'compilation': t['compilation']},
                        'preuve_minimale': preuve_compacte(t), 'texte': t['texte']})

# 3. omissions
S = {json.loads(l)['id']: json.loads(l) for l in open(OUT + '/travail/sonde_omissions_fusion.jsonl')}
Gs = graphes('complet', 'M0', 'C1')
tot, ret, th, thr, om = omissions()
for o in om:
    lg = o['ligne']; b = o['base']; x = S['om|%s|%s' % (lg, b['notation'])]
    cl, sm, comp, sec, motif = classe_omission(lg, b['notation'])
    out.append({'type_ecart': 'omission', 'passage': 'complet', 'mode': 'M0', 'config': 'C1', 'ligne': lg,
                'notation': b['notation'], 'libelle_en': lib(b['notation']), 'rang': b['rang'], 'certitude_etalon': b['certitude'],
                'justification_etalon': b['justification'], 'classe': cl, 'sous_mecanisme': sm, 'composant': comp,
                'secondaires': sec, 'motif': motif,
                'sonde': {'compilation': x.get('compilation'), 'suff': x.get('suff'), 'entier': x.get('entier'),
                          'atomes': x.get('atomes'), 'raisons': x.get('raisons')},
                'texte': Graphe(Gs[lg]).texte})

# 4. surgénération
for l in open(OUT + '/travail/codes_c1_m0_mecanisme.jsonl'):
    r = json.loads(l)
    if r['classe_etalon'] != 'hors_etalon': continue
    out.append({'type_ecart': 'surgeneration_hors_etalon', 'passage': 'complet', 'mode': 'M0', 'config': 'C1',
                'ligne': r['ligne'], 'notation': r['notation'], 'statut': r['statut'], 'classe': r['mecanisme'],
                'appui_chemin_sens_suppose': 'chemin' in r['appuis'], 'wolf_non_atteste': 'connaissance_non_attestee' in r['natures'],
                'un_seul_atome': r['un_seul_atome'], 'mots': r['mots'], 'type_requete': r['type_requete'],
                'composant': 'compilation_libelles' if r['mecanisme'] in ('M2_disjonction_un_membre', 'M3_libelle_tronque') else ('K' if r['mecanisme'] in ('M4_chemin_hyperonymie_sens_suppose', 'M5_sens_non_atteste_wolf') else 'satisfaction'),
                'jugement': "non jugé ici (échantillon à l'aveugle à part)"})

# 5. passage contraint (M0 C1)
Bc = brut('contraint', 'M0', 'C1'); Bf = brut('complet', 'M0', 'C1')
for lg in sorted(Bc):
    if Bc[lg]['complet']: continue
    sc = {c['notation']: c['satisfaction'] for c in Bc[lg]['codes']}
    sf = {c['notation']: c['satisfaction']['statut'] for c in Bf[lg]['codes']}
    for n, sat in sc.items():
        cl_c = cpl[('M0', 'C1', lg)].get(n)
        if sat['statut'] == 'incomplet' and sf.get(n) in GE and cl_c in ('exact', 'generalisation', 'surspecification'):
            out.append({'type_ecart': 'contraint', 'passage': 'contraint', 'mode': 'M0', 'config': 'C1', 'ligne': lg,
                        'notation': n, 'libelle_en': lib(n), 'statut_complet': sf[n], 'statut_contraint': 'incomplet',
                        'classe_etalon': cl_c, 'classe': 'omission_interruption_delai', 'composant': 'codage_delai',
                        'interruption': Bc[lg]['interruption'],
                        'motif': "document interrompu (délai 5000 ms, phase de vérification) : la preuve trouvée au passage complet n'est pas rendue ; statut incomplet"})
for d in jl(M + '/comparaison/transferts_detail.jsonl'):
    if d['passage'] == 'contraint' and d['mode'] == 'M0' and d['config'] == 'C1' and not d['statut_ge_conditionnel']:
        co = [c for c in Bc[d['ligne']]['codes'] if c['notation'] == d['notation']][0]
        out.append({'type_ecart': 'contraint', 'passage': 'contraint', 'mode': 'M0', 'config': 'C1', 'ligne': d['ligne'],
                    'notation': d['notation'], 'libelle_en': lib(d['notation']), 'statut_complet': None,
                    'statut_contraint': d['statut'], 'type_interdit_etalon': d['type'], 'certitude_etalon': d['certitude_etalon'],
                    'n_preuves': len(co['satisfaction'].get('preuves', [])), 'classe': 'artefact_incomplet_sans_preuve',
                    'composant': 'mesure', 'motif': "code incomplet sans aucune preuve (raison budget_interrompu) : absent au passage complet ; compté comme interdit par le seul filtre (ii)"})

with open(OUT + '/typologie.jsonl', 'w') as f:
    for r in out: f.write(json.dumps(r, ensure_ascii=False, default=srepr) + '\n')
c = collections.Counter((r['type_ecart'], r.get('mode'), r.get('config')) for r in out)
for k, v in sorted(c.items(), key=str): print(k, v)

# 6. échantillon de vérification (30 écarts, graine fixée) : 10 transferts M0, 12 omissions, 4 attributions sans
#    figuration, 2 surgénérations, 2 contraint
rng = random.Random(20261222)
def tirer(pred, k):
    pool = [r for r in out if pred(r)]
    return rng.sample(pool, k)
ech = (tirer(lambda r: r['type_ecart'] == 'transfert' and r['mode'] == 'M0', 10)
       + tirer(lambda r: r['type_ecart'] == 'omission', 12)
       + tirer(lambda r: r['type_ecart'] == 'attribution_sans_figuration', 4)
       + tirer(lambda r: r['type_ecart'] == 'surgeneration_hors_etalon', 2)
       + tirer(lambda r: r['type_ecart'] == 'contraint', 2))
with open(OUT + '/ECHANTILLON_VERIFICATION.jsonl', 'w') as f:
    for i, r in enumerate(ech, 1):
        r = dict(r); r['item'] = i
        r['question'] = ("La classe et le composant fautif sont-ils établis par la trace jointe (requête compilée, preuve "
                         "minimale ou sonde atome par atome, texte) ? Répondre : confirme / conteste (+ motif).")
        if r['type_ecart'] == 'surgeneration_hors_etalon':
            t = trace('complet', 'M0', 'C1', r['ligne'], r['notation'])
            r['preuve_minimale'] = preuve_compacte(t); r['requete'] = {'suff': t['suff'], 'type': t['requete_type']}
            r['libelle_en'] = t['libelle']; r['texte'] = t['texte']
        f.write(json.dumps(r, ensure_ascii=False, default=srepr) + '\n')
print('échantillon', len(ech))
