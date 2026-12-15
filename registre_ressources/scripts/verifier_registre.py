#!/usr/bin/env python3
"""Contrôle indépendant du registre : relit chaque (fichier, ligne) cité et compare à la copie ; valide les schémas ;
vérifie l'absence de correction dans registre.jsonl, l'unicité des id, les liens corrections -> registre,
et qu'aucune correction ne vise une divergence_semantique ou une ambiguite_du_referentiel.
Usage : python3 -I verifier_registre.py <dossier_registre>. Code de sortie 0 si tout est conforme."""
import sys, json, os, collections
D = '/home/user/donnees'
root = sys.argv[1]
import jsonschema
S = json.load(open(root + '/schema.json', encoding='utf-8')); SC = json.load(open(root + '/schema_corrections.json', encoding='utf-8'))
reg = [json.loads(l) for l in open(root + '/registre.jsonl', encoding='utf-8')]
cor = [json.loads(l) for l in open(root + '/corrections_proposees.jsonl', encoding='utf-8')]
err = []
cache = {}
def lignes(rel):
    if rel not in cache:
        with open(os.path.join(D, rel), encoding='utf-8') as fh: cache[rel] = fh.read().split('\n')
    return cache[rel]
ids = set()
for e in reg:
    for m in jsonschema.Draft202012Validator(S).iter_errors(e): err.append((e['id'], 'schema', m.message[:120]))
    if e['id'] in ids: err.append((e['id'], 'id dupliqué', ''))
    ids.add(e['id'])
    for t in e['textes_originaux']:
        l = lignes(t['fichier'])[t['ligne'] - 1]
        att = t['notation'] + '|' + t['texte']
        if l != att: err.append((e['id'], 'texte != fichier', '%s:%d' % (t['fichier'], t['ligne'])))
    for lg, t in e.get('autres_langues', {}).items():
        l = lignes(t['fichier'])[t['ligne'] - 1]
        if l != e['notation'] + '|' + t['texte']: err.append((e['id'], 'autres_langues != fichier', lg))
    for lg, lst in e.get('mots_cles', {}).items():
        for t in lst:
            if lignes(t['fichier'])[t['ligne'] - 1] != e['notation'] + '|' + t['valeur']: err.append((e['id'], 'mot-clé != fichier', lg))
    if any(k in e for k in ('correction', 'valeur_proposee', 'proposition')): err.append((e['id'], 'correction dans le registre', ''))
    if e['categorie'] in ('divergence_semantique', 'ambiguite_du_referentiel') and e['correction_proposable'] != 'non': err.append((e['id'], 'correction proposable pour une divergence/ambiguïté', ''))
    if not any(t['role'] == 'concerne' for t in e['textes_originaux']) and e['categorie'] != 'anomalie_suspectee':
        # les entrées « absence » ont un texte de référence seulement ; seules les anomalies suspectées sont admises sans texte « concerne »
        err.append((e['id'], 'aucun texte « concerne »', ''))
byid = {e['id']: e for e in reg}
cids = set()
for c in cor:
    for m in jsonschema.Draft202012Validator(SC).iter_errors(c): err.append((c['id'], 'schema', m.message[:120]))
    if c['id'] in cids: err.append((c['id'], 'id dupliqué', ''))
    cids.add(c['id'])
    e = byid.get(c['id_registre'])
    if not e: err.append((c['id'], 'id_registre inconnu', c['id_registre'])); continue
    if e['categorie'] in ('divergence_semantique', 'ambiguite_du_referentiel'): err.append((c['id'], 'correction pour une divergence / ambiguïté', e['id']))
    vo = c['valeur_originale']; l = lignes(vo['fichier'])[vo['ligne'] - 1]
    if not l.endswith('|' + vo['texte']) or l.split('|', 1)[1] != vo['texte']: err.append((c['id'], 'valeur_originale != fichier', '%s:%d' % (vo['fichier'], vo['ligne'])))
    if c['notation'] != l.split('|', 1)[0]: err.append((c['id'], 'notation != clé de la ligne', c['notation']))
    if isinstance(c['valeur_proposee'], str) and c['valeur_proposee'] == vo['texte']: err.append((c['id'], 'correction identique à l\'original', ''))
avec = collections.Counter(c['id_registre'] for c in cor)
for e in reg:
    if (e['correction_proposable'] == 'oui') != (avec[e['id']] > 0):
        err.append((e['id'], 'correction_proposable incohérent avec corrections_proposees.jsonl', e['correction_proposable']))
cnt = collections.Counter(e['categorie'] for e in reg)
vc = collections.Counter(e['verification']['statut'] for e in reg)
print('entrées', len(reg), dict(cnt), 'verification', dict(vc), 'corrections', len(cor))
for x in err[:40]: print('ERREUR', x)
print('ERREURS:', len(err))
sys.exit(1 if err else 0)
