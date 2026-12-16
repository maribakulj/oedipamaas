"""Qualification des couples : adjudication aveugle de la campagne P2a : préparation de la feuille et production de p2a_final.json.

    python3 -I 21_adjudication_p2a.py preparer OUT_DIR
        -> OUT_DIR/campagne_p2a/adjudication/auditeur/{CONSIGNES_ADJUDICATION_P2A.md, feuille_adjudication_p2a.md, feuille_adjudication_p2a.json}   (seuls fichiers remis à l'adjudicateur)
           OUT_DIR/campagne_p2a/adjudication/cle/cle_adjudication_p2a.json   (clé : identifiant d'adjudication -> {id_p2a, avis_1 (A|B), nature (reponses|motifs)} ; NE JAMAIS MONTRER)
    python3 -I 21_adjudication_p2a.py finaliser OUT_DIR REPONSES_ADJUDICATION.json JOURNAL_REGLES.json DEST_DIR
        -> DEST_DIR/p2a_final.json (concordants + adjudiqués, 687 éléments, aucun manquant ; champ origine = concordant|adjudique), DEST_DIR/adjudication_regles.json (décomptes, journal, règles par élément)

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python d'expérimentation hors moteur ; bibliothèque standard seulement. Même méthode que 16_adjudication.py (P1), dont il ne dépend pas.

Éléments adjudiqués : tout élément où les deux annotateurs diffèrent par la réponse (y compris oui contre indécidable, non contre indécidable), ou, étant tous deux « non », par le motif (PLAN_QUALIFICATION.md § 4, points 2 et 3 :
« Désaccord (y compris oui contre indécidable) : adjudication ... » ; « P2a : annotateurs A et B, adjudication, gel » ; § 3 bis : adjudication aveugle, la clé n'est jamais montrée). Les autres sont concordants et gardent leur réponse.
Aveugle : l'adjudicateur voit un identifiant opaque neuf, l'élément (mot français, catégorie, mot anglais, indication jointe, exactement comme sur la feuille P2a), la nature du désaccord (réponses différentes / motifs différents)
et deux avis « avis 1 » et « avis 2 » dans un ordre tiré au hasard par élément (graine 20261214:adjudication_p2a) ; ni A ni B, ni strate, ni source, ni synset, ni réponse de P1, ni identifiant d'élément d'origine.
L'ordre des éléments est tiré au hasard.
Réponse de l'adjudicateur : liste d'objets {id, reponse, motif (si non), justification, type, regle} + un journal {type: règle} où chaque type employé (hors « aucune ») a sa règle générale (même format que P1).
Types : liste fermée ci-dessous (TYPES), reprise dans la consigne d'adjudication ; « autre » pour tout cas hors liste (règle à décrire au journal)."""
import sys, re, json, random, pathlib, subprocess, collections

mode, OUT = sys.argv[1], pathlib.Path(sys.argv[2])
GRAINE = '20261214:adjudication_p2a'
ICI = pathlib.Path(__file__).resolve().parent
P2A = OUT / 'campagne_p2a'
ADJ = P2A / 'adjudication'
NOM_FEUILLE = 'feuille_adjudication_p2a'
TYPES = collections.OrderedDict([
    ('aucune', "pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance"),
    ('casse_fr_en', "la casse du mot français et celle du mot anglais diffèrent, ou la majuscule change le mot (« Un sigle ou une forme en majuscules est jugé tel qu'il est écrit »)"),
    ('emprunt', "le mot anglais est un emprunt (au français ou à une autre langue) ou un mot étranger conservé tel quel"),
    ('genre', "le mot français désigne un genre ou un sexe (masculin, féminin) que le mot anglais ne porte pas, ou l'inverse (hero / heroine)"),
    ('sigle_ou_mot_rare', "sigle, abréviation ou mot rare ou technique, que l'on peut ne pas connaître : la frontière entre hésitation et ignorance"),
    ('faux_ami', "mot anglais de forme proche d'un mot français mais de sens différent ou seulement apparenté"),
    ('equivalent_moins_courant', "l'équivalent anglais est possible ou donné par certains dictionnaires, mais n'est pas l'équivalent le plus courant"),
    ('autre', "autre type : à décrire dans la règle")])
VALIDES_REP = ('oui', 'non', 'indecidable')
SPLIT = r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)'


def lire(f):
    return {x['id']: x for x in json.load(open(f, encoding='utf-8'))}


def blocs_feuille(o):
    md = (OUT / 'feuilles' / ('p2a_%s.md' % o)).read_text(encoding='utf-8')
    corps = md.split('## Éléments (', 1)[1].split('\n', 1)[1]
    res = {}
    for b in re.split(SPLIT, corps):
        if not b.strip():
            continue
        m = re.match(r'### \d+\. `([0-9a-f]{8})`\n', b)
        lignes = b[m.end():].strip('\n').split('\n')
        res[m[1]] = [l for l in lignes if l.strip()]
    return res


def desaccords():
    A = lire(P2A / 'reponses' / 'p2a_A.json'); B = lire(P2A / 'reponses' / 'p2a_B.json')
    assert set(A) == set(B) and len(A) == 687, 'les deux fichiers doivent couvrir les mêmes 687 éléments'
    adj = {}
    for i in sorted(A):
        a, b = A[i], B[i]
        if a['reponse'] != b['reponse']:
            adj[i] = 'reponses'
        elif a['reponse'] == 'non' and a['motif'] != b['motif']:
            adj[i] = 'motifs'
    return A, B, adj


if mode == 'preparer':
    A, B, adj = desaccords()
    feuille = json.load(open(OUT / 'feuilles' / 'p2a_A.json', encoding='utf-8'))
    elem = {e['id']: e for e in feuille['elements']}
    assert set(elem) == set(A), 'la feuille P2a et les réponses doivent couvrir les mêmes éléments'
    bl_A, bl_B = blocs_feuille('A'), blocs_feuille('B')
    assert bl_A == bl_B and set(bl_A) == set(A), 'les feuilles P2a A et B doivent donner les mêmes éléments'
    # identifiants neufs, disjoints de tous ceux déjà produits (campagne, pilotes, adjudication P1)
    interdits = set(A)
    for f in (OUT / 'cle' / 'cle_ids.json', OUT / 'pilote' / 'cle' / 'cle_ids.json', OUT / 'pilote2' / 'cle' / 'cle_ids.json'):
        d = json.load(open(f, encoding='utf-8'))
        for p in ('P1', 'P2a', 'P2b'):
            interdits |= set(d[p])
    f_p1 = OUT / 'campagne' / 'adjudication' / 'cle' / 'cle_adjudication.json'
    if f_p1.exists():
        interdits |= set(json.load(open(f_p1, encoding='utf-8')))
    rid = random.Random(GRAINE + ':ids')
    ids = []
    while len(ids) < len(adj):
        i = '%08x' % rid.getrandbits(32)
        if i not in interdits and i not in ids:
            ids.append(i)
    rid.shuffle(ids)
    ordre = sorted(adj); random.Random(GRAINE + ':ordre').shuffle(ordre)
    cote = random.Random(GRAINE + ':cote')
    cle, blocs, elements = {}, [], []
    for n, (i, aid) in enumerate(zip(ordre, ids), 1):
        a_premier = cote.random() < 0.5
        avis = [A[i], B[i]] if a_premier else [B[i], A[i]]
        cle[aid] = {'id_p2a': i, 'avis_1': 'A' if a_premier else 'B', 'nature': adj[i]}
        nature = 'les deux avis donnent des réponses différentes' if adj[i] == 'reponses' else 'les deux avis répondent « non » avec des motifs différents'
        L = ['### %d. `%s`' % (n, aid), ''] + bl_A[i] + ['- nature du désaccord : ' + nature]
        el = dict(elem[i]); el['id'] = aid; el['nature_du_desaccord'] = nature
        for k, x in enumerate(avis, 1):
            assert '\n' not in x['justification'], i
            L.append('- avis %d : réponse **%s**%s ; justification : %s' % (k, x['reponse'], (' (motif `%s`)' % x['motif']) if x['reponse'] == 'non' else '', x['justification']))
            el['avis_%d' % k] = dict({'reponse': x['reponse']}, **({'motif': x['motif']} if x['reponse'] == 'non' else {}), justification=x['justification'])
        blocs.append('\n'.join(L) + '\n'); elements.append(el)
    (ADJ / 'auditeur').mkdir(parents=True, exist_ok=False); (ADJ / 'cle').mkdir(parents=True, exist_ok=False)
    json.dump(cle, open(ADJ / 'cle' / 'cle_adjudication_p2a.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    # consigne : extrait P2a (partie commune + jugement 2a) + partie adjudication
    ext = subprocess.run([sys.executable, '-I', str(ICI / '10_extraire_consignes.py'), str(OUT / 'CONSIGNES.md'), 'P2a', '/dev/stdout'], capture_output=True, text=True, check=True).stdout
    T = [ext.rstrip('\n'), '', '## Adjudication', '',
         "Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède (partie commune et jugement 2a), et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément : `oui`, `non` (avec un motif de la liste du jugement 2a) ou `indecidable`, avec une justification courte (une ligne, 30 mots au plus). "
         "Sur cette feuille il n'y a ni glose, ni lemmes anglais, ni hyperonymes : le jugement 2a décide.", '',
         "**Comment trancher.** Tu appliques la **consigne** au mot français, au mot anglais et à l'indication jointe, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. "
         "Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. "
         "Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.", '',
         "**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (définition de chaque motif du jugement 2a).", '',
         "**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). "
         "Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. "
         "Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Quand la consigne ne tranche pas un cas, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.", '',
         "**Types** :", ''] + ['- `%s` : %s' % kv for kv in TYPES.items()] + ['',
         "**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). "
         "Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.", '',
         "**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.", '']
    (ADJ / 'auditeur' / 'CONSIGNES_ADJUDICATION_P2A.md').write_text('\n'.join(T), encoding='utf-8')
    tete = ["# Feuille d'adjudication", '', 'Éléments : %d. Réponds selon `CONSIGNES_ADJUDICATION_P2A.md`.' % len(blocs), '', '## Éléments (%d)' % len(blocs), '']
    (ADJ / 'auditeur' / (NOM_FEUILLE + '.md')).write_text('\n'.join(tete) + '\n' + '\n'.join(blocs), encoding='utf-8')
    json.dump({'titre': "Feuille d'adjudication", 'question': feuille['question'], 'motifs_si_non': feuille['motifs_si_non'], 'elements': elements},
              open(ADJ / 'auditeur' / (NOM_FEUILLE + '.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('adjudication P2a : %d éléments (%d réponses différentes, %d motifs différents)' % (len(adj), sum(v == 'reponses' for v in adj.values()), sum(v == 'motifs' for v in adj.values())))
elif mode == 'finaliser':
    rep_f, jour_f, dest = sys.argv[3], sys.argv[4], pathlib.Path(sys.argv[5])
    A, B, adj = desaccords()
    cle = json.load(open(ADJ / 'cle' / 'cle_adjudication_p2a.json', encoding='utf-8'))
    assert {v['id_p2a'] for v in cle.values()} == set(adj) and len(cle) == len(adj), 'la clé ne correspond pas aux désaccords'
    assert all(cle[a]['nature'] == adj[cle[a]['id_p2a']] for a in cle), 'nature de désaccord de la clé différente de celle des réponses'
    rep = json.load(open(rep_f, encoding='utf-8')); journal = json.load(open(jour_f, encoding='utf-8'))
    assert isinstance(rep, list) and isinstance(journal, dict), 'réponses : liste ; journal : objet'
    ids = [r['id'] for r in rep]
    assert len(ids) == len(set(ids)), 'élément répété'
    assert set(ids) == set(cle), ('éléments adjudiqués manquants ou inconnus', sorted(set(cle) ^ set(ids))[:5])
    motifs = json.load(open(OUT / 'feuilles' / 'p2a_A.json', encoding='utf-8'))['motifs_si_non']
    for r in rep:
        assert r.get('reponse') in VALIDES_REP, r
        assert (r['reponse'] == 'non') == ('motif' in r), r
        assert r['reponse'] != 'non' or r['motif'] in motifs, r
        assert r.get('justification', '').strip() and r.get('regle', '').strip(), r
        assert r.get('type') in TYPES, r
        assert r['type'] == 'aucune' or journal.get(r['type'], '').strip(), ('type sans règle au journal', r['type'])
    assert set(journal) <= set(TYPES), 'type inconnu au journal'
    final = collections.OrderedDict()
    par_id = {cle[r['id']]['id_p2a']: r for r in rep}
    for i in sorted(A):
        if i in par_id:
            r = par_id[i]
            final[i] = dict({'reponse': r['reponse']}, **({'motif': r['motif']} if r['reponse'] == 'non' else {}), origine='adjudique', nature_du_desaccord=adj[i], type=r['type'])
        else:
            a = A[i]
            assert a['reponse'] == B[i]['reponse'] and a.get('motif') == B[i].get('motif'), i
            final[i] = dict({'reponse': a['reponse']}, **({'motif': a['motif']} if a['reponse'] == 'non' else {}), origine='concordant')
    assert len(final) == 687 and set(final) == set(A)
    dest.mkdir(parents=True, exist_ok=True)
    json.dump(final, open(dest / 'p2a_final.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'decomptes': {'elements': 687, 'concordants': 687 - len(rep), 'adjudiques': len(rep), 'par_nature': collections.Counter(adj.values()),
                             'reponses_finales': collections.Counter(v['reponse'] for v in final.values())},
               'journal': journal, 'decomptes_par_type': collections.Counter(r['type'] for r in rep),
               'regles_par_element': {cle[r['id']]['id_p2a']: {'type': r['type'], 'regle': r['regle']} for r in rep}},
              open(dest / 'adjudication_regles.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('p2a_final.json : 687 éléments (%d concordants, %d adjudiqués)' % (687 - len(rep), len(rep)))
else:
    sys.exit('mode inconnu : preparer | finaliser')
