"""Contrôles de l'étude (aucun rejeu) :
 1. les comptes de codes conclus par texte reconstruits (codage_preuves.jsonl) contre la mesure stockée (selectivite/codage_c5_iconclass_pas1.json) ;
 2. la formule de H (nombre d'hypothèses) contre les 64 preuves exactes de preuves_paires.json : les différences sont-elles toutes des preuves à hypothèse d'identité ?
 3. aucun code `etabli`, aucune preuve sans hypothèse ;
 4. les codes sont tous de statut de requête compilee ou partielle.
    python3 -I controles.py CONCL.pkl SORTIE.json REQUETES.pkl"""
import json, pickle, sys, pathlib, collections
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from outils_communs import *

S = pickle.load(open(sys.argv[1], 'rb'))
stock = json.load(open(SELECT + 'codage_c5_iconclass_pas1.json', encoding='utf-8'))
st = {}
for f in stock:
    for g in ('positif', 'negatif', 'indetermine'):
        x = f[g]
        st[(f['langue'], f['k'], g)] = (sum(x['comptes'].get(s, 0) for s in ('etabli', 'conditionnel')) if 'comptes' in x else None, x['statut'])
eg = diff = absent = 0
diffs = []
for t in S['textes']:
    a = st.get((t['langue'], t['fiche'], t['genre']))
    if a is None or a[0] is None:
        absent += 1
        diffs.append((t['langue'], t['genre'], t['fiche'], len(t['codes']), 'interrompu dans la mesure stockée'))
    elif a[0] == len(t['codes']):
        eg += 1
    else:
        diff += 1
        diffs.append((t['langue'], t['genre'], t['fiche'], len(t['codes']), a[0]))
natures = collections.Counter()
for t in S['textes']:
    for k in t['codes']:
        for p in k['preuves']:
            natures[tuple(p['nat'])] += 1
sans_hyp = sum(1 for t in S['textes'] for k in t['codes'] for p in k['preuves'] if p['H'] == 0)
etablis = sum(len(t['etablis']) for t in S['textes'])
statuts = collections.Counter(S['req'][k['rq']]['statut'] for t in S['textes'] for k in t['codes'])
# contrôle de H : quelles preuves exactes diffèrent ?
alt = {}
for l in open(REJEU + 'alternatives.jsonl', encoding='utf-8'):
    d = json.loads(l)
    for a in d['alts']:
        alt[(d['id'], a['s0'])] = a
paires = json.load(open(REJEU + 'preuves_paires.json', encoding='utf-8'))
cH = collections.Counter()
for p in paires:
    for pr in p.get('preuves', []):
        facts, lec, inv = set(), set(), set()
        for l in pr['liens']:
            if l.get('cle') is None:
                continue
            lk = l['lien']
            s0 = lk['s0'] if lk['k'] == 'couverture' else lk['ch'][0]
            a = alt[(l['cle'], s0)]
            facts |= set(a['hf'])
            (lec if a['extra'] == 'suppose' else inv).add((l['o'], l['cle']))
        H = len(facts) + len(lec) + len(inv)
        n_id = sum(1 for h in pr['hyps'] if h['nature'] == 'identite')
        cH[('identite' if n_id else 'sans identite', 'egal' if H == len(pr['hyps']) else 'different', 'ecart = nb identite' if len(pr['hyps']) - H == n_id else 'ecart autre')] += 1
# 5. appuis par couverture dont les sens du mot n'ont pas tous la même longueur de chaîne (classés d'après le sens témoin) ; 6. preuves dont le nombre de conditions diffère de la taille d'une clause
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
cle = {}
for l in open(REJEU + 'alternatives.jsonl', encoding='utf-8'):
    d = json.loads(l)
    cle[d['id']] = d
couv = collections.Counter()
for t in S['textes']:
    for k in t['codes']:
        for p in k['preuves']:
            for a in p['apps']:
                if a['k'] == 'c':
                    mixte = len({len(x['ch']) for x in cle[a['c']]['alts']}) > 1
                    couv['mixte' if mixte else 'uniforme'] += 1
                    if mixte and a['n_incl'] == 0:
                        couv['mixte_et_temoin_direct'] += 1
import pickle as _pk
RQ = _pk.load(open(sys.argv[3], 'rb'))
ecart = collections.Counter()
for t in S['textes']:
    for k in t['codes']:
        cl = clauses(RQ[k['rq']][0][1][2])
        tailles = {len(c) for c in cl}
        tailles_sans_meme = {len([a for a in c if a[0] != 'meme']) for c in cl}
        for p in k['preuves']:
            n = len(p['apps']) + p['x']
            ecart['egal_a_une_taille_de_clause' if n in tailles else 'egal_a_une_taille_hors_meme' if n in tailles_sans_meme else 'inexpliquee'] += 1
out = {'appuis_par_couverture': dict(couv), 'conditions_de_la_preuve_contre_taille_de_clause': dict(ecart), 'textes_reconstruits': len(S['textes']), 'comptes_egaux_a_la_mesure_stockee': eg, 'comptes_differents': diff, 'absents_ou_interrompus_dans_la_mesure_stockee': absent,
       'details_ecarts': diffs, 'codes_etablis_total': etablis, 'preuves_sans_aucune_hypothese': sans_hyp,
       'statuts_de_requete_des_codes_conclus': dict(statuts), 'natures_des_preuves': {'+'.join(k): v for k, v in natures.items()},
       'controle_formule_H_sur_64_preuves_exactes': {' / '.join(k): v for k, v in cH.items()}, 'textes_interrompus_exclus': S['interrompus']}
json.dump(out, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps(out, ensure_ascii=False, indent=1))
