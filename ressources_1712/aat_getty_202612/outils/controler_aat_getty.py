#!/usr/bin/env python3
"""Contrôles de l'AAT extraite (décembre 2026) : dénombrements, anti-troncature, comparaison à l'instantané 2019, vérification de
5 concepts tirés au hasard contre https://vocab.getty.edu/aat/<id>.json.

Usage (avec -I) :  python3 -I controler_aat_getty.py <dossier_ressource> <dossier_nt_2019> [graine]
Écrit rapport_controles.json dans <dossier_ressource> (cible inexistante).
"""
import collections, json, os, random, sys, time, urllib.request, urllib.error

AAT = 'http://vocab.getty.edu/aat/'
LANGS = {AAT + '300388306': 'fr', AAT + '300419445': 'fr-ca', AAT + '300419444': 'fr-fr', AAT + '300388277': 'en', AAT + '300387822': 'en-us', AAT + '300388027': 'en-gb'}
UA = 'acquisition-donnees-ouvertes/1.0 (controle de coherence, usage de recherche)'


def lire_tsv(p):
    with open(p, encoding='utf-8') as f:
        return [l.rstrip('\n').split('\t') for l in f]


def brut(dossier, prefixe):
    for n in sorted(os.listdir(os.path.join(dossier, 'brut'))):
        if n.startswith(prefixe + '_') and n.endswith('.json'):
            yield n, json.load(open(os.path.join(dossier, 'brut', n), encoding='utf-8'))['results']['bindings']


def anti_troncature(dossier):
    res = {'tranches_aretes_ecart': [], 'tranches_termes_ecart': []}
    cnt = {n.split('_', 2)[2][:-5]: int(b[0]['n']['value']) for n, b in brut(dossier, 'c_aretes')}
    for n, b in brut(dossier, 'aretes'):
        k = n.split('_', 1)[1][:-5]
        if len({(x['c']['value'], x['b']['value']) for x in b}) != cnt[k]: res['tranches_aretes_ecart'].append(k)
    cnt = {n.split('_', 2)[2][:-5]: int(b[0]['n']['value']) for n, b in brut(dossier, 'c_termes')}
    for n, b in brut(dossier, 'termes'):
        k = n.split('_', 1)[1][:-5]
        if len({(x['c']['value'], x['t']['value'], x['form']['value'], x['lang']['value']) for x in b}) != cnt[k]: res['tranches_termes_ecart'].append(k)
    res['tranches_controlees'] = len(cnt)
    res['total_aretes_dedoublonnees_comptees'] = sum(int(b[0]['n']['value']) for _, b in brut(dossier, 'c_aretes'))
    return res


def instantane_2019(nt):
    """concepts, arêtes broaderGeneric, termes fr/en (concept -> {(terme, statut, forme, tag)})."""
    concepts = set(); aretes = set(); liens = collections.defaultdict(set); formes = {}
    with open(os.path.join(nt, 'AATOut_1Subjects.nt'), encoding='utf-8') as f:
        for l in f:
            if ' <http://www.w3.org/1999/02/22-rdf-syntax-ns#type> <http://vocab.getty.edu/ontology#Concept> .' in l:
                concepts.add(l.split('>', 1)[0][len('<' + AAT):])
    with open(os.path.join(nt, 'AATOut_HierarchicalRels.nt'), encoding='utf-8') as f:
        for l in f:
            if '#broaderGeneric>' in l:
                p = l.split()
                aretes.add((p[0][len('<' + AAT):-1], p[2][len('<' + AAT):-1]))
    with open(os.path.join(nt, 'AATOut_2Terms.nt'), encoding='utf-8') as f:
        for l in f:
            if '#prefLabel>' in l or '#altLabel>' in l:
                p = l.split()
                t = p[2][1:-1]
                suf = t.rsplit('-', 1)[-1] if '-' in t.rsplit('/', 1)[1] else ''
                if suf in ('fr', 'en') or t.endswith(('-en-us', '-en-gb', '-fr-ca', '-fr-fr')):
                    liens[p[0][len('<' + AAT):-1]].add((t, 'prefLabel' if '#prefLabel>' in l else 'altLabel'))
            elif '#literalForm>' in l:
                s, _, rest = l.partition(' <http://www.w3.org/2008/05/skos-xl#literalForm> ')
                s = s[1:-1]; suf = s.rsplit('/', 1)[1]
                if suf.endswith(('-fr', '-en', '-en-us', '-en-gb', '-fr-ca', '-fr-fr')):
                    forme, _, tag = rest.rstrip(' .\n').rpartition('"@')
                    formes[s] = (forme[1:], tag)
    return concepts, aretes, liens, formes


def comparaison(dossier, nt2019):
    c = lire_tsv(os.path.join(dossier, 'tables', 'concepts.tsv')); cn = {x[0] for x in c}
    an = {tuple(x) for x in lire_tsv(os.path.join(dossier, 'tables', 'aretes.tsv'))}
    tn = collections.defaultdict(dict)
    for x in lire_tsv(os.path.join(dossier, 'tables', 'termes.tsv')):
        tn[x[0]][x[1]] = (x[2], x[3], x[4])
    c19, a19, l19, f19 = instantane_2019(nt2019)
    res = {'concepts_2019': len(c19), 'concepts_2026': len(cn), 'communs': len(c19 & cn), 'seulement_2019': len(c19 - cn), 'seulement_2026': len(cn - c19),
           'aretes_generiques_2019': len(a19), 'aretes_2026': len(an), 'aretes_communes': len(a19 & an),
           'aretes_2019_entre_concepts_communs': len({e for e in a19 if e[0] in cn and e[1] in cn}),
           'aretes_2026_entre_concepts_communs': len({e for e in an if e[0] in c19 and e[1] in c19})}
    def langue(tag): return 'fr' if tag.startswith('fr') else 'en'
    for lg in ('fr', 'en'):
        a = {c for c, s in l19.items() if any(langue(f19[t][1]) == lg for t, _ in s if t in f19)}
        b = {c for c, d in tn.items() if any(langue(v[0]) == lg for v in d.values())}
        res['concepts_avec_terme_%s_2019' % lg] = len(a); res['concepts_avec_terme_%s_2026' % lg] = len(b)
        res['concepts_avec_terme_%s_communs_aux_deux' % lg] = len(a & b)
    # formes communes : pour les concepts communs, comparaison des couples (forme, statut) fr
    for lg in ('fr', 'en'):
        d19 = {(c, f19[t][0], s) for c, ss in l19.items() if c in cn for t, s in ss if t in f19 and langue(f19[t][1]) == lg}
        d26 = {(c, v[2], v[1]) for c, d in tn.items() if c in c19 for v in d.values() if langue(v[0]) == lg}
        p19 = {x for x in d19 if x[2] == 'prefLabel'}; p26 = {x for x in d26 if x[2] == 'prefLabel'}
        res['couples_concept_forme_%s' % lg] = {'2019': len({x[:2] for x in d19}), '2026': len({x[:2] for x in d26}), 'communs': len({x[:2] for x in d19} & {x[:2] for x in d26})}
        res['prefLabel_%s' % lg] = {'2019': len(p19), '2026': len(p26), 'communs': len(p19 & p26)}
    return res


def get_json(cid):
    req = urllib.request.Request('https://vocab.getty.edu/aat/%s.json' % cid, headers={'Accept': 'application/json', 'User-Agent': UA})
    for essai in range(3):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                return json.load(r)
        except (urllib.error.URLError, OSError, ValueError):
            time.sleep(5 * (essai + 1))
    raise SystemExit('lecture impossible de %s' % cid)


def verification_aleatoire(dossier, graine, n=5):
    c = [x[0] for x in lire_tsv(os.path.join(dossier, 'tables', 'concepts.tsv'))]
    tirage = sorted(random.Random(graine).sample(c, n))
    tn = collections.defaultdict(dict)
    for x in lire_tsv(os.path.join(dossier, 'tables', 'termes.tsv')):
        tn[x[0]][x[1]] = (x[2], x[3], x[4])
    par = collections.defaultdict(set)
    for x in lire_tsv(os.path.join(dossier, 'tables', 'aretes.tsv')): par[x[0]].add(x[1])
    sortie = []
    for cid in tirage:
        j = get_json(cid); time.sleep(1.0)
        # termes du JSON, fr/en seulement ; préféré = attributed_by présent
        jt = {}
        for i in j.get('identified_by', []):
            if i.get('type') != 'Name' or not i.get('language'): continue
            lg = LANGS.get(i['language'][0]['id'])
            if lg is None: continue
            jt[i['id'].rsplit('/', 1)[1]] = (lg, 'prefLabel' if i.get('attributed_by') else 'altLabel', i['content'])
        mt = {t: (v[0], v[1], v[2]) for t, v in tn.get(cid, {}).items()}
        jp = {b['id'].rsplit('/', 1)[1] for b in j.get('broader', [])}
        sortie.append({'concept': cid, 'label_json': j.get('_label'), 'termes_json': len(jt), 'termes_k': len(mt), 'termes_identiques': jt == mt,
                       'differences_termes': {'json_seulement': sorted(set(jt) - set(mt)), 'extraction_seulement': sorted(set(mt) - set(jt)),
                                              'statut_ou_forme_different': sorted(t for t in set(jt) & set(mt) if jt[t] != mt[t])},
                       'parents_json': sorted(jp), 'parents_extraction': sorted(par.get(cid, [])), 'parents_identiques': jp == par.get(cid, set()),
                       'termes_fr': sorted(v[2] for v in mt.values() if v[0].startswith('fr')), 'termes_en_preferes': sorted(v[2] for v in mt.values() if v[0] == 'en' and v[1] == 'prefLabel')})
    return {'graine': graine, 'tirage': tirage, 'detail': sortie}


def main():
    dossier, nt2019 = sys.argv[1], sys.argv[2]
    graine = int(sys.argv[3]) if len(sys.argv) > 3 else 20261217
    rap = json.load(open(os.path.join(dossier, 'rapport_conversion.json'), encoding='utf-8'))
    man = json.load(open(os.path.join(dossier, 'manifeste_extraction.json'), encoding='utf-8'))
    comp = {}
    for k in sorted(man['reponses']):
        if k.startswith('complement_'):
            comp[k] = man['reponses'][k]['lignes']
    ids_stub = set()
    for n, b in brut(dossier, 'complement'):
        for x in b:
            if 'id' not in x or not x['id']['value'].isdigit(): ids_stub.add(x['c']['value'].rsplit('/', 1)[1])
    cn = {x[0] for x in lire_tsv(os.path.join(dossier, 'tables', 'concepts.tsv'))}
    out = {
        'refs': {'concepts_reference': 59412, 'concepts_fr_reference': 18426, 'concepts_2019': 46228},
        'perimetre': {'total_e55_type_aat': man['resume_controles']['total_e55_aat'], 'concepts_extraits': rap['concepts'],
                      'noeuds_e55_sans_p190_entier': len(ids_stub), 'dont_deja_dans_concepts': len(ids_stub & cn),
                      'ecart_total_moins_concepts': man['resume_controles']['total_e55_aat'] - rap['concepts'],
                      'hors_plage_haut': man['resume_controles']['hors_plage_haut'], 'hors_plage_bas': man['resume_controles']['hors_plage_bas']},
        'anti_troncature': anti_troncature(dossier),
        'comptes': {k: rap[k] for k in ('concepts', 'aretes', 'concepts_avec_parent', 'concepts_avec_terme_fr', 'concepts_avec_terme_en', 'concepts_avec_terme_fr_et_en',
                                       'liens_par_langue_et_statut', 'concepts_avec_prefLabel_fr', 'concepts_avec_prefLabel_en', 'concepts_avec_plusieurs_prefLabel_meme_langue')},
        'comparaison_2019': comparaison(dossier, nt2019),
        'verification_vocab_getty_json': verification_aleatoire(dossier, graine),
    }
    with open(os.path.join(dossier, 'rapport_controles.json'), 'x', encoding='utf-8') as f:
        json.dump(out, f, ensure_ascii=False, indent=1, sort_keys=True); f.write('\n')
    print(json.dumps(out, ensure_ascii=False, indent=1, sort_keys=True))


if __name__ == '__main__':
    main()
