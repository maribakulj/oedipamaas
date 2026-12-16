"""Qualification des couples : restreint les feuilles P2b aux unités dont le jugement P2a final vaut « oui ». À lancer par l'orchestrateur APRÈS gel de P2a.

    python3 -I 05_filtrer_p2b.py OUT_DIR P2A_FINAL.json DEST_DIR

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : script Python d'expérimentation hors moteur ; bibliothèque standard seulement.
P2A_FINAL.json : {id_p2a: {"reponse": "oui|non|indecidable", ...}} pour TOUTES les unités P2a ; une unité manquante est une erreur (pas de repli).
DEST_DIR (nouveau dossier) reçoit p2b_A.{json,md} et p2b_B.{json,md} : mêmes identifiants, mêmes ordres relatifs que les feuilles complètes."""
import sys, json, re, pathlib

OUT, FIN, DEST = pathlib.Path(sys.argv[1]), sys.argv[2], pathlib.Path(sys.argv[3])
DEST.mkdir(parents=True, exist_ok=False)
cle = json.load(open(OUT / 'cle' / 'cle_ids.json', encoding='utf-8'))
fin = json.load(open(FIN, encoding='utf-8'))
manque = [i for i in cle['P2a'] if i not in fin]
if manque:
    raise SystemExit('réponses P2a manquantes : %d (exemple %s)' % (len(manque), manque[:3]))
for i, r in fin.items():
    if i in cle['P2a'] and r.get('reponse') not in ('oui', 'non', 'indecidable'):
        raise SystemExit('réponse P2a invalide pour ' + i)
garde = {i for i, u in cle['P2b'].items() if fin[u['id_p2a']]['reponse'] == 'oui'}
for o in 'AB':
    f = json.load(open(OUT / 'feuilles' / ('p2b_%s.json' % o), encoding='utf-8'))
    f['elements'] = [e for e in f['elements'] if e['id'] in garde]
    json.dump(f, open(DEST / ('p2b_%s.json' % o), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    md = (OUT / 'feuilles' / ('p2b_%s.md' % o)).read_text(encoding='utf-8')
    tete, _, corps = md.partition('## Éléments (')
    blocs = re.split(r'(?m)^### \d+\. ', corps.split('\n', 1)[1])[1:]
    blocs = [b for b in blocs if re.match(r'`([0-9a-f]{8})`', b) and re.match(r'`([0-9a-f]{8})`', b)[1] in garde]
    assert len(blocs) == len(f['elements']), (len(blocs), len(f['elements']))
    sortie = tete + '## Éléments (%d)\n\n' % len(blocs) + ''.join('### %d. %s' % (n, b) for n, b in enumerate(blocs, 1))
    (DEST / ('p2b_%s.md' % o)).write_text(sortie, encoding='utf-8')
print('unités P2b retenues : %d sur %d' % (len(garde), len(cle['P2b'])))
