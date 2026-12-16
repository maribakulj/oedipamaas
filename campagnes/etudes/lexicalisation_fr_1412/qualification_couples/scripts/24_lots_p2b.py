"""Qualification des couples : campagne P2b. Découpe de la feuille P2b restreinte (unités dont le jugement P2a gelé vaut « oui ») en lots autonomes pour chaque annotateur, réassemblage et fusion des réponses.

    python3 -I 24_lots_p2b.py decouper OUT_DIR                  -> OUT_DIR/campagne_p2b/annot/A et B : CONSIGNES_P2B.md (extrait P2b de CONSIGNES.md par 10_extraire_consignes.py) + lot_01.md ... lot_05.md (feuille campagne_p2b/feuilles/p2b_A|B)
    python3 -I 24_lots_p2b.py reassembler OUT_DIR A|B           -> l'union des lots égale la feuille md (mêmes blocs, même ordre, mêmes identifiants)
    python3 -I 24_lots_p2b.py reponses OUT_DIR A|B DOSSIER_REPONSES DEST.json
                                                                 -> fusionne reponses_lot_NN.json, exige une réponse par élément du lot, aucune inconnue, valeurs et motifs valides (motifs_si_non de la feuille P2b), justification non vide

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python d'expérimentation hors moteur ; bibliothèque standard seulement. Même méthode que 19_lots_p2a.py (P2a), dont il ne dépend pas.
Sélection des unités (PLAN_QUALIFICATION.md § 3 et § 4, point 3) : la feuille de départ est campagne_p2b/feuilles/p2b_{A,B}.{json,md}, produite par 05_filtrer_p2b.py d'après P2a gelée (613 unités sur 701 ; mêmes identifiants et
mêmes ordres relatifs que les feuilles complètes). Les lots reprennent cette feuille telle quelle, sans autre sélection. Taille : 613 unités en 5 lots de 122 ou 123 éléments (613 = 3 x 123 + 2 x 122), la taille entière
la plus voisine de 115 (6 lots donneraient 102 ou 103). La consigne (jugement 2b, v3) dit déjà que les traductions sont jugées correctes ; l'annotateur ne voit ni synset hors de la feuille, ni couple, ni réponse de P1 ou de P2a."""
import sys, re, json, pathlib, subprocess

mode, OUT = sys.argv[1], pathlib.Path(sys.argv[2])
NLOTS = 5
ICI = pathlib.Path(__file__).resolve().parent
BASE = OUT / 'campagne_p2b' / 'annot'
FEUILLES = OUT / 'campagne_p2b' / 'feuilles'
SPLIT = r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)'


def lire_feuille(o):
    md = (FEUILLES / ('p2b_%s.md' % o)).read_text(encoding='utf-8')
    tete, sep, corps = md.partition('## Éléments (')
    assert sep, 'feuille sans section Éléments'
    n = int(re.match(r'(\d+)\)', corps)[1])
    blocs = [b for b in re.split(SPLIT, corps.split('\n', 1)[1]) if b.strip()]
    assert len(blocs) == n, (len(blocs), n)
    return tete, blocs


def tailles(n):
    q, r = divmod(n, NLOTS)
    return [q + 1 if k < r else q for k in range(NLOTS)]


def ident(b):
    return re.match(r'### \d+\. `([0-9a-f]{8})`', b)[1]


def blocs_du_lot(texte):
    return [b for b in re.split(SPLIT, texte.split('## Éléments (', 1)[1].split('\n', 1)[1]) if b.strip()]


if mode == 'decouper':
    for o in 'AB':
        tete, blocs = lire_feuille(o)
        d = BASE / o
        d.mkdir(parents=True, exist_ok=False)
        subprocess.run([sys.executable, '-I', str(ICI / '10_extraire_consignes.py'), str(OUT / 'CONSIGNES.md'), 'P2b', str(d / 'CONSIGNES_P2B.md')], check=True)
        tete2 = tete.replace('un par élément de la feuille', 'un par élément du lot')
        assert tete2 != tete
        k = 0
        for j, t in enumerate(tailles(len(blocs)), 1):
            lot = blocs[k:k + t]; k += t
            nums = [int(re.match(r'### (\d+)\.', b)[1]) for b in lot]
            txt = tete2 + '## Lot %d sur %d\n\nÉléments %d à %d de la feuille (%d dans ce lot). Réponds à tous, dans le fichier `reponses_lot_%02d.json`, écrit dans le même dossier que ce lot (JSON : une liste d’objets, un par élément ; recopie les identifiants).\n\n## Éléments (%d)\n\n' % (j, NLOTS, nums[0], nums[-1], len(lot), j, len(lot)) + ''.join(lot)
            (d / ('lot_%02d.md' % j)).write_text(txt, encoding='utf-8')
        assert k == len(blocs)
        print(o, tailles(len(blocs)))
elif mode == 'reassembler':
    o = sys.argv[3]
    tete, blocs = lire_feuille(o)
    d = BASE / o
    tous, tetes = [], set()
    for j in range(1, NLOTS + 1):
        t = (d / ('lot_%02d.md' % j)).read_text(encoding='utf-8')
        h, sep, corps = t.partition('## Lot %d sur %d' % (j, NLOTS))
        assert sep, 'lot %d sans ligne de lot' % j
        tetes.add(h)
        n = int(re.match(r'(\d+)\)', corps.split('## Éléments (', 1)[1])[1])
        bl = blocs_du_lot(t)
        assert len(bl) == n, ('lot', j, len(bl), n)
        tous += bl
    assert len(tetes) == 1 and next(iter(tetes)) == tete.replace('un par élément de la feuille', 'un par élément du lot'), 'en-têtes des lots différents ou différents de la feuille'
    assert tous == blocs, 'union des lots différente de la feuille'
    assert len({ident(b) for b in tous}) == len(tous) == len(blocs)
    print('OK : %d lots, %d éléments, union égale à la feuille campagne_p2b/feuilles/p2b_%s.md (mêmes blocs, même ordre)' % (NLOTS, len(tous), o))
elif mode == 'reponses':
    o, dossier, dest = sys.argv[3], pathlib.Path(sys.argv[4]), sys.argv[5]
    d = BASE / o
    motifs = json.load(open(FEUILLES / ('p2b_%s.json' % o), encoding='utf-8'))['motifs_si_non']
    motifs = [m['code'] if isinstance(m, dict) else m for m in motifs]  # dict {code: texte} : les clés ; liste : les codes
    fusion = []
    for j in range(1, NLOTS + 1):
        attendus = [ident(b) for b in blocs_du_lot((d / ('lot_%02d.md' % j)).read_text(encoding='utf-8'))]
        rep = json.load(open(dossier / ('reponses_lot_%02d.json' % j), encoding='utf-8'))
        ids = [r['id'] for r in rep]
        assert sorted(ids) == sorted(attendus), ('lot %d : identifiants attendus différents des identifiants répondus' % j, set(attendus) ^ set(ids))
        for r in rep:
            assert r.get('reponse') in ('oui', 'non', 'indecidable'), r
            assert (r['reponse'] == 'non') == ('motif' in r) and (r['reponse'] != 'non' or r['motif'] in motifs), r
            assert r.get('justification', '').strip(), r
        fusion += rep
    assert len({r['id'] for r in fusion}) == len(fusion)
    json.dump(fusion, open(dest, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('OK : %d réponses fusionnées' % len(fusion))
