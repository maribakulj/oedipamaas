"""R-A2 : attribution des omissions du banc de développement (requête fermée) par les règles 0 à 4 du § 10.3, et comparaison de deux états paire par paire.

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant du moteur (lecture de résultats JSON de
mesurer_moteur.py et de complement.pl ; applique les règles du protocole via causes.py). Équivalent, avec la règle 0 en plus et les trois
lectures du § 10.3, de etude_compilation_ceae221/causes.py de la mesure NOYAU 0.4.

    python3 -I ra2_causes.py NOM RESULTATS.json COMPLEMENT.json SORTIE.json
    python3 -I ra2_causes.py --comparer NOM_A CAUSES_A.json NOM_B CAUSES_B.json RESULTATS_A.json RESULTATS_B.json SORTIE.json

Omission (bilan NOYAU 0.4, § 2, point 3) : la référence de développement dit « etablie » et le moteur ne dit ni « etablie » ni
« etablie_sous_hypotheses » (les paires devenues conditionnelles sont comptées à part).
"""
import collections
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import causes as C


def charger(res, comp):
    res = json.load(open(res, encoding='utf-8'))
    comp = {(x['id'], str(x['n'])): x for x in json.load(open(comp, encoding='utf-8'))}
    paires = {}
    for c in res['cas']:
        a = c['adaptateur']
        for e in c['elements']:
            k = (c['id'], str(e['n']))
            paires[k] = dict(k=k, a=a, e=e, langue=e['langue'], ref=e['statut_a'], st=e['statut_c'], cp=comp.get(k), comp=a['statut_compilation'])
    return res, paires


def analyser(nom, res, comp, sortie):
    res, P = charger(res, comp)
    out = {'etat': nom, 'paires': len(P), 'controle': {}, 'paires_omises': {}}
    # contrôle : le statut recalculé par complement.pl est celui de mesurer_moteur.py
    out['controle']['statut_complement_different_de_la_mesure'] = sum(1 for p in P.values() if p['cp'] is None or p['cp'].get('statut') != p['st'])
    cond = collections.Counter()
    for k, p in sorted(P.items()):
        if p['ref'] != 'etablie' or p['st'] == 'etablie':
            continue
        if p['st'] == 'etablie_sous_hypotheses':
            cond[p['langue']] += 1
            continue
        a = p['a']
        atomes = p['cp'].get('atomes', []) if p['cp'] else []
        stat = p['cp']['statut'] if p['cp'] else 'sans_complement'
        ligne = {'langue': p['langue'], 'statut_moteur': p['st'], 'statut_compilation': p['comp'], 'raisons_compilation': a['raisons'],
                 'atomes_manquants': [x['atome'] for x in atomes if not x.get('satisfait')], 'suffisante': a['suffisante']}
        for lec in ('litterale', 'stricte'):
            prem, ens = C.attribuer(p['comp'], a['suffisante'], p['st'] if p['st'] != 'inconnue' else stat, atomes, lec)
            ligne[lec] = {'premiere': prem, 'ensemble': sorted(ens)}
        out['paires_omises'][json.dumps(k)] = ligne
    out['devenues_conditionnelles'] = dict(cond)
    out['omissions_par_langue'] = dict(collections.Counter(l['langue'] for l in out['paires_omises'].values()))
    out['comptes'] = {}
    for lec in ('litterale', 'stricte'):
        for l in ('fr', 'en'):
            out['comptes'].setdefault(lec, {})[l] = C.comptes([(x[lec]['premiere'], set(x[lec]['ensemble'])) for x in out['paires_omises'].values() if x['langue'] == l])
    out['statut_compilation_des_definitions'] = dict(collections.Counter(c['adaptateur']['statut_compilation'] for c in res['cas']))
    json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    print(nom, 'omissions', out['omissions_par_langue'], 'conditionnelles', out['devenues_conditionnelles'], 'controle', out['controle'])
    for lec in ('litterale', 'stricte'):
        for l in ('fr', 'en'):
            print(lec, l, json.dumps(out['comptes'][lec][l]['premiere_cause'], ensure_ascii=False))


def comparer(na, ca, nb, cb, ra, rb, sortie):
    A, B = (json.load(open(x, encoding='utf-8')) for x in (ca, cb))
    _, PA = charger(ra, ra.replace('resultats_', 'complement_'))
    _, PB = charger(rb, rb.replace('resultats_', 'complement_'))
    clefs = sorted(set(A['paires_omises']) | set(B['paires_omises']))
    out = {'a': na, 'b': nb, 'omissions': {na: len(A['paires_omises']), nb: len(B['paires_omises'])}, 'paires': {}}
    chg = collections.Counter()
    for k in clefs:
        kt = tuple(json.loads(k))
        la, lb = A['paires_omises'].get(k), B['paires_omises'].get(k)
        pa, pb = PA[kt], PB[kt]
        if la is None or lb is None:
            motif = 'omise dans %s seulement' % (na if lb is None else nb)
            out['paires'][k] = {'langue': (la or lb)['langue'], 'statut_' + na: pa['st'], 'statut_' + nb: pb['st'], 'motif': motif}
            chg[motif] += 1
            continue
        d = {'langue': la['langue']}
        for lec in ('litterale', 'stricte'):
            d[lec] = {na: la[lec]['premiere'], nb: lb[lec]['premiere']}
        if la['litterale']['premiere'] == lb['litterale']['premiere'] and la['stricte']['premiere'] == lb['stricte']['premiere'] \
                and la['litterale']['ensemble'] == lb['litterale']['ensemble']:
            chg['cause inchangée'] += 1
            continue
        # le pourquoi, mécaniquement : ce qui a changé entre les deux états, dans l'ordre de la chaîne
        porte = []
        if pa['a']['suffisante'] != pb['a']['suffisante'] or pa['comp'] != pb['comp']:
            porte.append('requête compilée ou statut de compilation changé (%s -> %s)' % (pa['comp'], pb['comp']))
        if pa['e']['faits'] != pb['e']['faits']:
            porte.append('graphe du lecteur changé')
        if la['atomes_manquants'] != lb['atomes_manquants']:
            porte.append('atomes manquants changés')
        ca_, cb_ = (pa['cp'] or {}).get('atomes', []), (pb['cp'] or {}).get('atomes', [])
        tr = lambda L: sorted((x['atome'], x.get('candidats'), x.get('sans_sens'), x.get('atteignant')) for x in L if not x.get('satisfait'))
        if tr(ca_) != tr(cb_):
            porte.append('éléments d\'attribution des atomes changés (candidats, mots sans sens, mots atteignant le type)')
        d['pourquoi'] = porte or ['aucune différence relevée dans la requête, le graphe ni les atomes (noyau ou K ?)']
        d['ensemble'] = {na: la['litterale']['ensemble'], nb: lb['litterale']['ensemble']}
        out['paires'][k] = d
        chg['cause changée'] += 1
    out['resume'] = dict(chg)
    out['pourquoi_comptes'] = dict(collections.Counter(x for v in out['paires'].values() for x in v.get('pourquoi', [])))
    json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    print(json.dumps(out['resume']), json.dumps(out['pourquoi_comptes'], ensure_ascii=False))


if __name__ == '__main__':
    if sys.argv[1] == '--comparer':
        comparer(*sys.argv[2:9])
    else:
        analyser(*sys.argv[1:5])
