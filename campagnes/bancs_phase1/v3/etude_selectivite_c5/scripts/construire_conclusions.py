"""Construit, pour chaque texte mesuré en entier, la liste de ses codes conclus (conditionnels) de c5 avec, pour chaque code :
la requête (statut, nombre d'atomes, formes), et pour chaque preuve émise : les appuis lexicaux (mot du texte, type de la requête, sens témoin,
longueur de la chaîne d'inclusion, nature de l'appui), les natures d'hypothèses et une estimation du nombre d'hypothèses.

    python3 -I construire_conclusions.py REQUETES.pkl PARENTS.tsv SORTIE.pkl

Entrées : rejeu/codage_preuves.jsonl et rejeu/alternatives.jsonl de l'étude précédente (rien n'est relancé), requetes_index.pl (REQUETES.pkl, fait par
requetes_lecture.py), l'arbre (arbre_parents.pl).

Nombre d'hypothèses d'une preuve (H) : les fichiers ne le gardent pas ; il est reconstruit (§ « limites » du LISEZMOI) comme
  H = |faits de connaissance distincts (sens/4, inclus/2) des appuis| + |(occurrence, clé) distincts à sens supposé (lecture_sens)|
      + |(occurrence, clé) distincts à sens inventorié (inventaire_non_exhaustif)| ;
la formule est vérifiée contre les 64 preuves exactes de preuves_paires.json (contrôle écrit dans controle_H.json)."""
import json, pickle, sys, collections, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from outils_communs import *

req_pkl, parents_tsv, sortie = sys.argv[1:4]
R = pickle.load(open(req_pkl, 'rb'))
P = lire_parents(parents_tsv)

# --- alternatives : (clé, sens témoin) -> alternative ; clé -> info
alt, cle_info = {}, {}
for l in open(REJEU + 'alternatives.jsonl', encoding='utf-8'):
    d = json.loads(l)
    assert isinstance(d['alts'], list), 'alternatives en erreur : %s' % d['id']
    cle_info[d['id']] = d
    for a in d['alts']:
        alt[(d['id'], a['s0'])] = a
hmin_cle = {}
for i, d in cle_info.items():
    hmin_cle[i] = min((len(set(a['hf'])) + 1 for a in d['alts']), default=None)   # + 1 : lecture_sens ou inventaire (une par appui)


def hyp_preuve(appuis):
    """appuis : [(o, cle, s0)] -> (H, nb faits connaissance, nb lecture_sens, nb inventaire, ensemble des faits sens)"""
    facts, lec, inv = set(), set(), set()
    for (o, c, s0) in appuis:
        a = alt[(c, s0)]
        facts |= set(a['hf'])
        if a['extra'] == 'suppose':
            lec.add((o, c))
        elif a['extra'] == 'inventorie':
            inv.add((o, c))
        else:
            raise ValueError('extra inconnu %r' % a['extra'])
    return len(facts) + len(lec) + len(inv), len(facts), len(lec), len(inv), {f for f in facts if f.startswith('sens(')}


# --- contrôle de la formule de H sur les preuves exactes (50 paires)
paires = json.load(open(REJEU + 'preuves_paires.json', encoding='utf-8'))
ok = ko = 0
for p in paires:
    for pr in p.get('preuves', []):
        ap = []
        for l in pr['liens']:
            if l.get('cle') is None:
                continue
            lk = l['lien']
            s0 = lk['s0'] if lk['k'] == 'couverture' else lk['ch'][0]
            ap.append((l['o'], l['cle'], s0))
        H = hyp_preuve(ap)[0]
        if H == len(pr['hyps']):
            ok += 1
        else:
            ko += 1
json.dump({'preuves_exactes_controlees': ok + ko, 'H_reconstruit_egal_au_nombre_exact': ok, 'differents': ko}, open(str(pathlib.Path(sortie).with_name('controle_H.json')), 'w'), indent=1)
print('controle H :', ok, 'egales,', ko, 'differentes')

# --- les textes
textes = []
req_cache = {}
interrompus = []
n_sk_diff = 0
for l in open(REJEU + 'codage_preuves.jsonl', encoding='utf-8'):
    d = json.loads(l)
    if d['v']['statut'] in ('interrompu', 'erreur'):
        interrompus.append((d['langue'], d['g'], d['k'], d['v']['statut']))
        continue
    t = {'langue': d['langue'], 'genre': d['g'], 'fiche': d['k'], 'visee': d['notation'], 'statut_visee': d['v']['statut'],
         'comptes': d['v']['comptes'], 'etablis': d['etablis'], 'codes': []}
    for k in d['conditionnels']:
        cle = (k['n'], d['langue'])
        if cle not in req_cache:
            r = R[cle][0]
            c = caracteres_requete(r)
            c['profondeur_arbre'] = len(ancetres(P, k['n']))
            req_cache[cle] = c
        rq = req_cache[cle]
        preuves = []
        for p in k['ps']:
            ap = [(j['o'], j['c'], j['s0']) for j in p['j']]
            H, nconn, nlec, ninv, sens = hyp_preuve(ap)
            if sens != set(p['sk']):
                n_sk_diff += 1
            Hopt = 0
            vus = set()
            for (o, c, s0) in ap:
                if (o, c) in vus:
                    continue
                vus.add((o, c))
                Hopt += hmin_cle[c]
            apps = []
            for j in p['j']:
                a = alt[(j['c'], j['s0'])]
                ci = cle_info[j['c']]
                nch = len(a['ch'])
                apps.append({'cat': ci['cat'], 'w': ci['w'], 't': ci['t'], 'k': j['k'], 's0': j['s0'], 'sn': j.get('sn') or a['ch'][-1],
                             'ch': a['ch'], 'n_incl': nch - 1, 'direct': nch == 1, 'extra': a['extra'], 'o': j['o'], 'c': j['c']})
            preuves.append({'apps': apps, 'x': p['x'], 'nat': p['n'], 'H': H, 'H_conn': nconn, 'H_lec': nlec, 'H_inv': ninv, 'H_opt': Hopt})
        t['codes'].append({'n': k['n'], 'rq': cle, 'preuves': preuves})
    textes.append(t)
pickle.dump({'textes': textes, 'req': req_cache, 'interrompus': interrompus}, open(sortie, 'wb'))
print(len(textes), 'textes ;', sum(len(t['codes']) for t in textes), 'codes ;', 'interrompus :', interrompus, '; sk differents de la reconstruction :', n_sk_diff)
