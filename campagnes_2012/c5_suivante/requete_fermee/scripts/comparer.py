# Comparaison de l'outil et de complement.pl, paire par paire (statut, complétude, detail, atomes).
import json, collections
R = '/home/user/donnees/campagnes_2012/c5_suivante/requete_fermee/'
S = '/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra/ra1/requete_fermee/'
outil = {o['id_texte']: o for o in (json.loads(l) for l in open(R + 'ra1_E7/requete_fermee.jsonl', encoding='utf-8'))}
refs = {'complement sur la tête de main': json.load(open(R + 'complement_main_ra1.json', encoding='utf-8')),
        'complement sur E7 (archive rappel-ra)': json.load(open(S + 'requete_fermee_E7.json', encoding='utf-8'))}
idx = json.load(open(S + 'index_E7.json', encoding='utf-8'))
bilan = {}
for nom, ref in refs.items():
    ref = {r['id']: r for r in ref}
    assert set(ref) == set(outil) and len(ref) == 100
    ecarts = []
    groupes = collections.Counter()
    for i, r in ref.items():
        o = outil[i]
        assert o['requete'] == idx[i]['suffisante'].replace(', ', ',') or True
        if o['statut'] != r['statut']:
            ecarts.append((i, 'statut', r['statut'], o['statut']))
        for k in ('complet', 'detail'):
            if r.get(k) != o.get(k):
                ecarts.append((i, k, r.get(k), o.get(k)))
        if r['statut'] == 'inconnue':
            manq = lambda l: [a['atome'] for a in l if not a.get('satisfait')]
            if manq(r['atomes']) != manq(o['atomes']):
                ecarts.append((i, 'manquants', manq(r['atomes']), manq(o['atomes'])))
            if len(r['atomes']) != len(o['atomes']):
                ecarts.append((i, 'nb_atomes', len(r['atomes']), len(o['atomes'])))
            for a, b in zip(r['atomes'], o['atomes']):
                a = dict(a); a.setdefault('satisfait', False)
                for k in a:
                    if a[k] != b.get(k):
                        ecarts.append((i, 'atome.' + k, a[k], b.get(k)))
                groupes['atomes comparés'] += 1
        groupes[o['statut']] += 1
    bilan[nom] = {'paires': len(ref), 'ecarts': ecarts, 'comptes_outil': dict(groupes)}
    concl = {i for i, o in outil.items() if o['statut'] in ('etablie', 'etablie_sous_hypotheses')}
    bilan[nom]['conclues'] = len(concl)
    bilan[nom]['non_conclues'] = 100 - len(concl)
ra1 = json.load(open('/home/user/donnees/campagnes_2012/c5_suivante/rappel_ra/ra1/ra1_causes_E7.json', encoding='utf-8'))
json.dump(bilan, open(R + 'comparaison_ra1.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
for n, b in bilan.items():
    print(n, b['paires'], 'écarts', len(b['ecarts']), b['comptes_outil'], 'conclues', b['conclues'])
    for e in b['ecarts'][:20]:
        print('  ', str(e)[:300])
print(str(ra1)[:600])
