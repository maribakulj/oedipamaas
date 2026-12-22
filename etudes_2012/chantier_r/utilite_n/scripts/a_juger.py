#!/usr/bin/env python3
"""Fichiers de jugement à l'aveugle (PROTOCOLE § 3) : ajouts U1 et mentions U2, sans score ni règle, mélangés. Usage : python3 -I a_juger.py"""
import hashlib, importlib.util, json, os, random

_s = importlib.util.spec_from_file_location('commun', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'commun.py'))
C = importlib.util.module_from_spec(_s)
_s.loader.exec_module(C)

R = C.RACINE
textes = {d['id']: d for d in C.jsonl(C.BROUILLON + '/population.jsonl')}
faits = {r['id']: r for r in C.tsv(C.N_DIR + '/faits.tsv') if r['version'] in C.VERSIONS}
lib = {r['notation']: r for r in C.episodes()}
assert all(v in C.VERSIONS for v in {r['version'] for r in faits.values()})


def oid(*cle):
    return hashlib.sha256('/'.join((C.GRAINE,) + cle).encode()).hexdigest()[:8]


def bloc_faits(ids):
    groupes = {}
    for i in ids:
        f = faits[i]
        groupes.setdefault((f['version'], f['reference'], f['citation']), []).append(f['terme'])
    return ['- %s, %s : « %s » ; faits : %s' % (v, ref, cit, ' ; '.join('`%s`' % t for t in dict.fromkeys(ts)))
            for (v, ref, cit), ts in sorted(groupes.items())]


def item(i, did, e, corps):
    return ['## %s' % i, '', '**Document** (%s) : %s' % (textes[did]['langue'], textes[did]['texte']), '',
            '**Épisode** : %s, %s / %s' % (e, lib[e]['libelle_fr'], lib[e]['libelle_en']), ''] + corps + ['']


def fichier(nom, tete, items):
    random.Random(C.GRAINE + '/melange/' + nom).shuffle(items)
    with open('%s/A_JUGER/%s.md' % (R, nom), 'w', encoding='utf-8') as f:
        f.write('\n'.join(tete + [l for _, bloc in items for l in bloc]) + '\n')
    C.ecrire_tsv('%s/A_JUGER/%s_reponses.tsv' % (R, nom), ['id', 'verdict', 'motif'], [[i, '', ''] for i, _ in items])


cle = []
u1 = []
for r in C.tsv(R + '/sorties/U1.tsv'):
    if r['ajoute_par_N'] != 'oui':
        continue
    i = oid('U1', r['document'], r['episode'])
    corps = ['**Passages de référence** (récit) :', ''] + bloc_faits(r['faits_N'].split())
    u1.append((i, item(i, r['document'], r['episode'], corps)))
    cle.append([i, 'U1', r['document'], r['episode'], r['role'], '-'])
fichier('U1_episodes', [
    '# Jugement à l\'aveugle : l\'épisode proposé est-il le bon ?', '',
    'Pour chaque élément : la description représente-t-elle cet épisode ? Juger d\'après la description et les passages donnés.',
    'Verdict : `juste` / `faux` / `indetermine`, avec un motif court. Répondre dans `U1_episodes_reponses.tsv`.', ''], u1)

u2 = []
for n, r in enumerate(C.tsv(R + '/sorties/U2.tsv')):
    d = json.loads(r['detail'])
    i = oid('U2', r['document'], r['episode'], r['type'], str(n))
    if 'assertion' in d:
        dit = 'La description affirmerait de cet épisode : « %s »' % d['assertion']
    elif 'agent' in d:
        dit = 'La description donnerait « %s » comme agent de « %s ».' % (', '.join(d['agent']), d['evenement'])
    else:
        dit = 'La description affirmerait ou nierait l\'issue de « %s » (%s).' % (d['evenement'], ', '.join(d.get('participants', [])))
    corps = ['**Élément signalé** : ' + dit, '']
    corps += (['**Passages de référence** (récit) :', ''] + bloc_faits(r['faits_N'].split())) if r['faits_N'] else []
    u2.append((i, item(i, r['document'], r['episode'], corps)))
    cle.append([i, 'U2', r['document'], r['episode'], r['role'], r['type'] + ('/' + r['fait_iconographie'] if r['fait_iconographie'] != '-' else '')])
fichier('U2_mentions', [
    '# Jugement à l\'aveugle : la mention « non narratif » est-elle pertinente ?', '',
    'Pour chaque élément : la description affirme-t-elle bien, de cet épisode, un fait que le récit donne autrement (agent, issue,',
    'ordre) ou que le récit ne donne pas ? La mention est une information, jamais un retrait.',
    'Verdict : `pertinente` / `non_pertinente` / `indetermine`, avec un motif court. Répondre dans `U2_mentions_reponses.tsv`.', ''], u2)

assert len({c[0] for c in cle}) == len(cle)
C.ecrire_tsv(R + '/CLE_A_JUGER.tsv', ['id', 'usage', 'document', 'episode', 'role_document', 'type_mention'], sorted(cle))
print('U1 a juger %d ; U2 a juger %d' % (len(u1), len(u2)))
