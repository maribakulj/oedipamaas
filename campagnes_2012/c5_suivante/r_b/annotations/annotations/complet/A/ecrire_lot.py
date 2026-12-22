# Outil du dossier d'annotation A : transforme un lot compact en lignes JSONL.
# Libellés lus par chercher_iconclass.py ; chaque extrait doit figurer dans le texte.
import json, subprocess, sys
R = '/home/user/donnees/campagnes_2012/c5_suivante/r_b'
O = R + '/outils/chercher_iconclass.py'
D = R + '/annotations/complet/A'
T = {}
for l in open(R + '/feuilles/complet/A/textes.jsonl'):
    d = json.loads(l); T[d['id_texte']] = d
cache = {}
def libelle(n):
    if n not in cache:
        out = subprocess.run([sys.executable, '-B', '-I', O, 'notation', n], capture_output=True, text=True).stdout.split('\n')
        assert ': existe' in out[0], (n, out[:2])
        fr = [x for x in out if x.startswith('    fr : ')]
        cache[n] = fr[0][9:]
    return cache[n]
def ecrire(numero, lot):
    lignes = []
    for i, (items, remarque) in lot.items():
        ident = 'rb-%03d' % i
        txt = T[ident]
        if not items:
            lignes.append({"id_texte": ident, "notation": None, "remarque": remarque}); continue
        for it in items:
            n, extrait = it[0], it[1]
            o = it[2] if len(it) > 2 else {}
            src = o.get('s', 'description')
            champ = txt.get('titre', '') if src == 'titre' else txt['description']
            for bout in extrait.split(' ... '):
                assert bout in champ, (ident, n, bout)
            alt = o.get('a')
            if alt:
                assert alt in [x[0] for x in items], (ident, n, alt)
            lignes.append({"id_texte": ident, "notation": n, "libelle": libelle(n), "extrait": extrait,
                "certitude": o.get('c', 'forte'), "rattachement": o.get('r', 'exact'), "source": src,
                "alternative_de": alt, "remarque": o.get('m', '')})
        ns = [x[0] for x in items]
        assert len(ns) == len(set(ns)), (ident, 'doublon')
    with open(D + '/lot_%d.jsonl' % numero, 'w') as f:
        for x in lignes:
            f.write(json.dumps(x, ensure_ascii=False) + '\n')
    print('lot', numero, len(lot), 'textes', sum(1 for x in lignes if x['notation']), 'notations')
