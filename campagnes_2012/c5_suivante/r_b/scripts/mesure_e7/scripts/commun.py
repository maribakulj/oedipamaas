"""Chemins et lecture des entrées de la mesure du rappel R-B de E7 (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, §§ 10.2 et 10.3).

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure hors moteur (§ 12 du protocole : « Python, outil de mesure
indépendant du moteur ») ; il ne construit ni ne transforme aucune connaissance ; il lit des sorties et des fichiers de données.
Aucune écriture hors du dossier de la mesure. Aucun repli : toute entrée inattendue arrête le programme.
"""
import collections
import glob
import hashlib
import json
import pathlib

D = pathlib.Path('/home/user/donnees')
RB = D / 'campagnes_2012/c5_suivante/r_b'
MESURE = RB / 'mesure_e7'
ETATS = D / 'campagnes_1912/c5_ablations/etats'
E7 = ETATS / 'E7'
ENTREES_PCOMP = D / 'campagnes_1912/sources_1412/bancs_phase1/v3/mesure_preference_c5f8ca7/brut/commande_production/entrees'


def lire_jsonl(p):
    with open(p, encoding='utf-8') as f:
        return [json.loads(l) for l in f if l.strip()]


def sha256(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for bloc in iter(lambda: f.read(1 << 20), b''):
            h.update(bloc)
    return h.hexdigest()


def textes_pcomp():
    """Les textes P-comp de l'échantillon R-B (§ 10.2 : 40 fr, 20 en). {rb-NNN: {id, langue, fiche, type, texte, ligne, notation_fiche}}.

    Contrôle bloquant : le texte de la feuille d'annotation, celui des entrées de la mesure du 14/12 et celui que E7 a codé
    (etats/textes/textes.json) sont identiques."""
    cle = json.load(open(RB / 'tirage/cle_ids.json', encoding='utf-8'))
    feuille = {d['id_texte']: d for d in lire_jsonl(RB / 'feuilles/complet/A/textes.jsonl')}
    entrees = {}
    for f in sorted(glob.glob(str(ENTREES_PCOMP / '*.jsonl'))):
        for d in lire_jsonl(f):
            if d['id'] in entrees and entrees[d['id']] != d:
                raise SystemExit('entrées divergentes pour %s' % d['id'])
            entrees[d['id']] = d
    fiches = {(t['langue'], t['k']): t for t in json.load(open(ETATS / 'textes/textes.json', encoding='utf-8'))}
    out = {}
    for rb, v in sorted(cle.items()):
        if v['corpus'] != 'P-comp':
            continue
        lg, k, typ = v['id'].split('-')
        e = entrees[v['id']]
        t = fiches[(lg, int(k))]
        if not (feuille[rb]['description'] == e['texte'] == t[typ] and e['langue'] == lg == feuille[rb]['langue']):
            raise SystemExit('texte différent entre feuille, entrées et E7 : %s %s' % (rb, v['id']))
        out[rb] = {'id': v['id'], 'langue': lg, 'fiche': int(k), 'type': typ, 'strate': v['strate'], 'texte': e['texte'],
                   'ligne': e, 'notation_fiche': t['notation']}
    c = collections.Counter(x['langue'] for x in out.values())
    if c != {'fr': 40, 'en': 20}:
        raise SystemExit('effectif P-comp inattendu : %r' % c)
    return out


def reference(textes):
    """La référence R-B phase 1 (§ 10.2), restreinte aux textes P-comp : {rb: {notation: ligne}}. Un texte sans ligne est vide."""
    ref = {rb: {} for rb in textes}
    for l in lire_jsonl(RB / 'reference_phase1.jsonl'):
        if l['id_texte'] not in ref:
            continue
        if not l.get('notation') or l['notation'] in ref[l['id_texte']]:
            raise SystemExit('ligne de référence inattendue : %r' % l)
        ref[l['id_texte']][l['notation']] = l
    return ref
