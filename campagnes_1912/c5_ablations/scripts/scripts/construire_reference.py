"""Construit reference.json (référence adjugée) à partir des annotations des deux annotateurs et des décisions de l'adjudicateur.

    python3 -I construire_reference.py ECHANTILLON_DIR ANNOTATIONS_DIR SORTIE.json

ANNOTATIONS_DIR : {fr,en}_{A,B}.json (liste d'objets id, reponse, specificite) et decisions.json (liste d'objets id, reponse, specificite) pour les éléments en
désaccord. Règle du 14/12 (mesurer_precision.py, repris par CAMPAGNE_C5_1912.md § 4.5) : la référence est l'accord des deux annotateurs (même réponse et même
spécificité), sinon la décision de l'adjudicateur ; un désaccord sans décision arrête le script. Les réemplois du 14/12 n'y figurent pas (reemplois.json)."""
import json, sys, pathlib

ech, ann, sortie = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3]
cle = json.load(open(ech / 'cle.json', encoding='utf-8'))
dec = {}
if (ann / 'decisions.json').exists():
    dec = {d['id']: d for d in json.load(open(ann / 'decisions.json', encoding='utf-8'))}
ref = {}
for lg in ('fr', 'en'):
    A = {r['id']: r for r in json.load(open(ann / ('%s_A.json' % lg), encoding='utf-8'))}
    B = {r['id']: r for r in json.load(open(ann / ('%s_B.json' % lg), encoding='utf-8'))}
    ids = sorted(i for i, c in cle.items() if c['langue'] == lg)
    if set(A) != set(ids) or set(B) != set(ids):
        raise SystemExit('les annotations %s ne couvrent pas exactement la feuille' % lg)
    for i in ids:
        a, b = A[i], B[i]
        if a['reponse'] == b['reponse'] and a.get('specificite') == b.get('specificite'):
            ref[i] = {'reponse': a['reponse'], 'specificite': a.get('specificite'), 'origine': 'accord'}
        elif i in dec:
            ref[i] = {'reponse': dec[i]['reponse'], 'specificite': dec[i].get('specificite'), 'origine': 'adjudication'}
        else:
            raise SystemExit('désaccord sans décision adjugée : %s' % i)
json.dump(dict(sorted(ref.items())), open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
