"""Qualification des couples : découpe de la feuille P1 de la campagne en lots autonomes pour chaque annotateur, et réassemblage / contrôle des réponses.

    python3 -I 14_lots_campagne.py decouper OUT_DIR                  -> OUT_DIR/campagne/annot/A et B : CONSIGNES_P1.md (extrait v3) + lot_01.md ... (feuille p1_A / p1_B)
    python3 -I 14_lots_campagne.py reassembler OUT_DIR A|B           -> contrôle que l'union des lots égale la feuille md (mêmes blocs, même ordre, mêmes identifiants)
    python3 -I 14_lots_campagne.py reponses OUT_DIR A|B DOSSIER_REPONSES DEST.json
                                                                      -> fusionne reponses_lot_NN.json (une liste par lot), exige exactement une réponse par élément du lot, aucune inconnue, valeurs et motifs valides

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python d'expérimentation hors moteur ; bibliothèque standard seulement.
Un lot contient : le titre, la question, les règles, les motifs, le format de réponse (identiques à ceux de la feuille ; « de la feuille » devient « du lot » dans la description du format), une ligne
« Lot k sur N », puis ses éléments, **recopiés tels quels** (numéro d'ordre de la feuille, identifiant, contenu). Les identifiants et l'ordre ne changent pas. 8 lots : 915 = 3 x 115 + 5 x 114."""
import sys, re, json, pathlib, subprocess

mode, OUT = sys.argv[1], pathlib.Path(sys.argv[2])
NLOTS = 8
ICI = pathlib.Path(__file__).resolve().parent


def lire_feuille(o):
    md = (OUT / 'feuilles' / ('p1_%s.md' % o)).read_text(encoding='utf-8')
    tete, sep, corps = md.partition('## Éléments (')
    assert sep, 'feuille sans section Éléments'
    n = int(re.match(r'(\d+)\)', corps)[1])
    blocs = re.split(r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)', corps.split('\n', 1)[1])
    blocs = [b for b in blocs if b.strip()]
    assert len(blocs) == n, (len(blocs), n)
    return tete, blocs


def tailles(n):
    q, r = divmod(n, NLOTS)
    return [q + 1 if k < r else q for k in range(NLOTS)]


def ident(b):
    return re.match(r'### \d+\. `([0-9a-f]{8})`', b)[1]


if mode == 'decouper':
    cons = OUT / 'CONSIGNES.md'
    for o in 'AB':
        tete, blocs = lire_feuille(o)
        d = OUT / 'campagne' / 'annot' / o
        d.mkdir(parents=True, exist_ok=False)
        subprocess.run([sys.executable, '-I', str(ICI / '10_extraire_consignes.py'), str(cons), 'P1', str(d / 'CONSIGNES_P1.md')], check=True)
        tete2 = tete.replace('un par élément de la feuille', 'un par élément du lot')
        assert tete2 != tete
        k = 0
        for j, t in enumerate(tailles(len(blocs)), 1):
            lot = blocs[k:k + t]; k += t
            nums = [int(re.match(r'### (\d+)\.', b)[1]) for b in lot]
            txt = tete2 + '## Lot %d sur %d\n\nÉléments %d à %d de la feuille (%d dans ce lot). Réponds à tous, dans le fichier `reponses_lot_%02d.json`.\n\n## Éléments (%d)\n\n' % (j, NLOTS, nums[0], nums[-1], len(lot), j, len(lot)) + ''.join(lot)
            (d / ('lot_%02d.md' % j)).write_text(txt, encoding='utf-8')
        assert k == len(blocs)
        print(o, tailles(len(blocs)))
elif mode == 'reassembler':
    o = sys.argv[3]
    tete, blocs = lire_feuille(o)
    d = OUT / 'campagne' / 'annot' / o
    tous = []
    tetes = set()
    for j in range(1, NLOTS + 1):
        t = (d / ('lot_%02d.md' % j)).read_text(encoding='utf-8')
        h, sep, corps = t.partition('## Lot %d sur %d' % (j, NLOTS))
        assert sep, 'lot %d sans ligne de lot' % j
        tetes.add(h)
        c = corps.split('## Éléments (', 1)[1]
        n = int(re.match(r'(\d+)\)', c)[1])
        bl = [b for b in re.split(r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)', c.split('\n', 1)[1]) if b.strip()]
        assert len(bl) == n, ('lot', j, len(bl), n)
        tous += bl
    assert len(tetes) == 1 and next(iter(tetes)) == tete.replace('un par élément de la feuille', 'un par élément du lot'), 'en-têtes des lots différents ou différents de la feuille'
    assert tous == blocs, 'union des lots différente de la feuille'
    assert len({ident(b) for b in tous}) == len(tous) == len(blocs)
    print('OK : %d lots, %d éléments, union égale à la feuille p1_%s.md (mêmes blocs, même ordre)' % (NLOTS, len(tous), o))
elif mode == 'reponses':
    o, dossier, dest = sys.argv[3], pathlib.Path(sys.argv[4]), sys.argv[5]
    d = OUT / 'campagne' / 'annot' / o
    motifs = json.load(open(OUT / 'feuilles' / ('p1_%s.json' % o), encoding='utf-8'))['motifs_si_non']
    fusion = []
    for j in range(1, NLOTS + 1):
        attendus = [ident(b) for b in re.split(r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)', (d / ('lot_%02d.md' % j)).read_text(encoding='utf-8').split('## Éléments (', 1)[1].split('\n', 1)[1]) if b.strip()]
        rep = json.load(open(dossier / ('reponses_lot_%02d.json' % j), encoding='utf-8'))
        ids = [r['id'] for r in rep]
        assert sorted(ids) == sorted(attendus), ('lot %d : identifiants attendus différents des identifiants répondus' % j, set(attendus) ^ set(ids))
        for r in rep:
            assert r.get('reponse') in ('oui', 'non', 'indecidable'), r
            assert (r['reponse'] == 'non') == ('motif' in r) and (r.get('motif') in motifs or r['reponse'] != 'non'), r
            assert r.get('justification', '').strip(), r
        fusion += rep
    json.dump(fusion, open(dest, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('OK : %d réponses fusionnées' % len(fusion))
