"""Qualification des couples : adjudication aveugle de la campagne P2b : préparation de la feuille et production de p2b_final.json.

    python3 -I 26_adjudication_p2b.py preparer OUT_DIR
        -> OUT_DIR/campagne_p2b/adjudication/auditeur/{CONSIGNES_ADJUDICATION_P2B.md, feuille_adjudication_p2b.md, feuille_adjudication_p2b.json}   (seuls fichiers remis à l'adjudicateur)
           OUT_DIR/campagne_p2b/adjudication/cle/cle_adjudication_p2b.json   (clé : identifiant d'adjudication -> {id_p2b, avis_1 (A|B), nature (reponses|motifs)} ; NE JAMAIS MONTRER)
    python3 -I 26_adjudication_p2b.py finaliser OUT_DIR REPONSES_ADJUDICATION.json JOURNAL_REGLES.json DEST_DIR
        -> DEST_DIR/p2b_final.json (concordants + adjudiqués, 613 éléments, aucun manquant ; champ origine = concordant|adjudique), DEST_DIR/adjudication_regles.json (décomptes, journal, règles par élément)
        `finaliser` valide tout avant d'écrire quoi que ce soit : une entrée invalide donne une sortie non nulle et aucun fichier dans DEST_DIR.

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python d'expérimentation hors moteur (préparation et dépouillement d'une étude d'annotation) ; bibliothèque standard seulement. Même méthode que 21_adjudication_p2a.py (P2a)
et 16_adjudication.py (P1), dont il ne dépend pas.

Éléments adjudiqués : tout élément où les deux annotateurs diffèrent par la réponse (y compris oui contre indécidable, non contre indécidable), ou, étant tous deux « non », par le motif (PLAN_QUALIFICATION.md § 4, points 2 et 3 :
« Désaccord (y compris oui contre indécidable) : adjudication ... » ; § 3 bis : adjudication aveugle, la clé n'est jamais montrée). Les autres sont concordants et gardent leur réponse. Attendu : 36 réponses différentes + 27 motifs différents = 63.
Aveugle : l'adjudicateur voit un identifiant opaque neuf, l'élément (mot français, catégorie, mot anglais, indication jointe, sens visé, exactement comme sur la feuille P2b), la nature du désaccord (réponses différentes / motifs différents)
et deux avis « avis 1 » et « avis 2 » dans un ordre tiré au hasard par élément (graine 20261214:adjudication_p2b) ; ni A ni B, ni strate, ni source, ni réponse de P1 ou de P2a, ni identifiant d'élément d'origine. L'ordre des éléments est tiré au hasard.
Réponse de l'adjudicateur : liste d'objets {id, reponse, motif (si non), justification, type, regle} + un journal {type: règle} où chaque type employé (hors « aucune ») a sa règle générale (même format que P1 et P2a).
Types : liste fermée ci-dessous (TYPES), reprise dans la consigne d'adjudication ; « autre » pour tout cas hors liste (règle à décrire au journal). Les étiquettes décrivent la nature du cas ; elles n'ont aucune portée sémantique.
Format de p2b_final.json : {identifiant de la feuille P2b: {reponse, motif (si non), origine, nature_du_desaccord et type (si adjudiqué)}}, comme p2a_final.json : c'est la partie « P2b » de ANNOTATIONS_FINALES.json attendue par
04_estimateur.py (construire : ann['P2b'][identifiant de cle_ids.json] -> {reponse, motif}) ; finaliser vérifie que les 613 identifiants sont exactement ceux de cle/cle_ids.json dont l'unité P2a gelée vaut « oui » (03_regle_attribution.py : p2b présent si et seulement si p2a vaut oui)."""
import sys, re, json, random, pathlib, subprocess, collections

sys.dont_write_bytecode = True
mode, OUT = sys.argv[1], pathlib.Path(sys.argv[2])
GRAINE = '20261214:adjudication_p2b'
ICI = pathlib.Path(__file__).resolve().parent
P2B = OUT / 'campagne_p2b'
ADJ = P2B / 'adjudication'
NOM_FEUILLE = 'feuille_adjudication_p2b'
NB = 613
TYPES = collections.OrderedDict([
    ('aucune', "pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance"),
    ('casse_fr_en', "la casse du mot français, celle du mot anglais et celle des lemmes du synset visé ne coïncident pas : par exemple un mot anglais à majuscule dont le synset est en minuscules (casse inverse), un synset à majuscule dont le mot anglais est en minuscules, ou une majuscule de convention"),
    ('indication_contre_synset', "l'indication jointe à la traduction vise un autre sens du mot français que celui du synset visé"),
    ('sens_voisin_contre_autre_sens', "frontière entre les motifs `sens_voisin` et `autre_sens_du_mot_anglais` : le test de la relation (précision 1 du jugement 2b) ne départage pas les deux avis"),
    ('propre_figure', "le synset visé et le sens traduit diffèrent par le propre et le figuré (ou le sens étendu)"),
    ('action_agent_cause_effet', "le synset visé et le sens traduit sont reliés par une action, un agent, un résultat, une cause ou un effet"),
    ('plus_general_plus_precis', "le synset visé est plus général ou plus précis que le sens traduit (cas particulier, cas général)"),
    ('autre', "autre type : à décrire dans la règle")])
VALIDES_REP = ('oui', 'non', 'indecidable')
CLES_REP = {'id', 'reponse', 'motif', 'justification', 'type', 'regle'}
SPLIT = r'(?m)^(?=### \d+\. `[0-9a-f]{8}`)'


def refuser(msg):
    sys.exit('REFUS : ' + msg)


def lire(f):
    return {x['id']: x for x in json.load(open(f, encoding='utf-8'))}


def blocs_feuille(o):
    md = (P2B / 'feuilles' / ('p2b_%s.md' % o)).read_text(encoding='utf-8')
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
    """-> (A, B, adj) ; adj : identifiant P2b -> 'reponses' | 'motifs' (PLAN_QUALIFICATION.md § 4, points 2 et 3)."""
    A = lire(P2B / 'reponses' / 'p2b_A.json'); B = lire(P2B / 'reponses' / 'p2b_B.json')
    assert set(A) == set(B) and len(A) == NB, 'les deux fichiers doivent couvrir les mêmes %d éléments' % NB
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
    feuille = json.load(open(P2B / 'feuilles' / 'p2b_A.json', encoding='utf-8'))
    elem = {e['id']: e for e in feuille['elements']}
    assert set(elem) == set(A), 'la feuille P2b et les réponses doivent couvrir les mêmes éléments'
    bl_A, bl_B = blocs_feuille('A'), blocs_feuille('B')
    assert bl_A == bl_B and set(bl_A) == set(A), 'les feuilles P2b A et B doivent donner les mêmes éléments'
    # identifiants neufs, disjoints de tous ceux déjà produits (campagne, pilotes, adjudications P1 et P2a)
    interdits = set(A)
    for f in (OUT / 'cle' / 'cle_ids.json', OUT / 'pilote' / 'cle' / 'cle_ids.json', OUT / 'pilote2' / 'cle' / 'cle_ids.json'):
        d = json.load(open(f, encoding='utf-8'))
        for p in ('P1', 'P2a', 'P2b'):
            interdits |= set(d[p])
    for f in (OUT / 'campagne' / 'adjudication' / 'cle' / 'cle_adjudication.json', OUT / 'campagne_p2a' / 'adjudication' / 'cle' / 'cle_adjudication_p2a.json'):
        if f.exists():
            interdits |= set(json.load(open(f, encoding='utf-8')))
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
        cle[aid] = {'id_p2b': i, 'avis_1': 'A' if a_premier else 'B', 'nature': adj[i]}
        nature = 'les deux avis donnent des réponses différentes' if adj[i] == 'reponses' else 'les deux avis répondent « non » avec des motifs différents'
        L = ['### %d. `%s`' % (n, aid), ''] + bl_A[i] + ['- nature du désaccord : ' + nature]
        el = dict(elem[i]); el['id'] = aid; el['nature_du_desaccord'] = nature
        for k, x in enumerate(avis, 1):
            assert '\n' not in x['justification'], i
            L.append('- avis %d : réponse **%s**%s ; justification : %s' % (k, x['reponse'], (' (motif `%s`)' % x['motif']) if x['reponse'] == 'non' else '', x['justification']))
            el['avis_%d' % k] = dict({'reponse': x['reponse']}, **({'motif': x['motif']} if x['reponse'] == 'non' else {}), justification=x['justification'])
        blocs.append('\n'.join(L) + '\n'); elements.append(el)
    (ADJ / 'auditeur').mkdir(parents=True, exist_ok=False); (ADJ / 'cle').mkdir(parents=True, exist_ok=False)
    json.dump(cle, open(ADJ / 'cle' / 'cle_adjudication_p2b.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    # consigne : extrait P2b (partie commune + jugement 2b) + partie adjudication
    ext = subprocess.run([sys.executable, '-I', str(ICI / '10_extraire_consignes.py'), str(OUT / 'CONSIGNES.md'), 'P2b', '/dev/stdout'], capture_output=True, text=True, check=True).stdout
    T = [ext.rstrip('\n'), '', '## Adjudication', '',
         "Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède (partie commune et jugement 2b), et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément : `oui`, `non` (avec un motif de la liste du jugement 2b) ou `indecidable`, avec une justification courte (une ligne, 30 mots au plus). "
         "Chaque élément porte, comme sur la feuille d'annotation, le mot français, le mot anglais, l'indication jointe à la traduction et le sens visé (lemmes anglais, glose, hyperonymes) : le jugement 2b décide.", '',
         "**Comment trancher.** Tu appliques la **consigne** au mot français, au mot anglais, à l'indication jointe et au sens visé, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. "
         "Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. "
         "Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.", '',
         "**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (définition de chaque motif du jugement 2b et précision 1).", '',
         "**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). "
         "Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. "
         "Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Quand la consigne ne tranche pas un cas, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.", '',
         "**Types.** La liste est fermée. Les types sont de simples étiquettes pour ranger tes règles : ils ne disent pas quelle réponse donner et n'ont aucune portée sémantique ; le contenu d'un type est la règle que tu écris au journal. Un cas qui n'entre dans aucun autre type est `autre`.", ''] + ['- `%s` : %s' % kv for kv in TYPES.items()] + ['',
         "**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). "
         "Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.", '',
         "**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.", '']
    (ADJ / 'auditeur' / 'CONSIGNES_ADJUDICATION_P2B.md').write_text('\n'.join(T), encoding='utf-8')
    tete = ["# Feuille d'adjudication", '', 'Éléments : %d. Réponds selon `CONSIGNES_ADJUDICATION_P2B.md`.' % len(blocs), '', '## Éléments (%d)' % len(blocs), '']
    (ADJ / 'auditeur' / (NOM_FEUILLE + '.md')).write_text('\n'.join(tete) + '\n' + '\n'.join(blocs), encoding='utf-8')
    json.dump({'titre': "Feuille d'adjudication", 'question': feuille['question'], 'motifs_si_non': feuille['motifs_si_non'], 'elements': elements},
              open(ADJ / 'auditeur' / (NOM_FEUILLE + '.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('adjudication P2b : %d éléments (%d réponses différentes, %d motifs différents)' % (len(adj), sum(v == 'reponses' for v in adj.values()), sum(v == 'motifs' for v in adj.values())))
elif mode == 'finaliser':
    rep_f, jour_f, dest = sys.argv[3], sys.argv[4], pathlib.Path(sys.argv[5])
    A, B, adj = desaccords()
    cle = json.load(open(ADJ / 'cle' / 'cle_adjudication_p2b.json', encoding='utf-8'))
    if not ({v['id_p2b'] for v in cle.values()} == set(adj) and len(cle) == len(adj)):
        refuser('la clé ne correspond pas aux désaccords')
    if not all(cle[a]['nature'] == adj[cle[a]['id_p2b']] for a in cle):
        refuser('nature de désaccord de la clé différente de celle des réponses')
    # cohérence avec l'estimateur : les 613 identifiants sont ceux de cle_ids.json dont l'unité P2a gelée vaut « oui » (03_regle_attribution.py, etat_unite)
    cle_ids = json.load(open(OUT / 'cle' / 'cle_ids.json', encoding='utf-8'))['P2b']
    p2a = json.load(open(OUT / 'campagne_p2a' / 'p2a_gel' / 'p2a_final.json', encoding='utf-8'))
    attendus = {i for i, u in cle_ids.items() if p2a[u['id_p2a']]['reponse'] == 'oui'}
    if attendus != set(A):
        refuser('les identifiants P2b des réponses ne sont pas ceux des unités de cle_ids.json dont la P2a gelée vaut oui')
    try:
        rep = json.load(open(rep_f, encoding='utf-8')); journal = json.load(open(jour_f, encoding='utf-8'))
    except (OSError, ValueError) as e:
        refuser('fichier de réponses ou de journal illisible : %s' % e)
    if not (isinstance(rep, list) and isinstance(journal, dict)):
        refuser('réponses : liste ; journal : objet')
    if not all(isinstance(r, dict) and isinstance(r.get('id'), str) for r in rep):
        refuser('chaque réponse est un objet avec un id (chaîne)')
    ids = [r['id'] for r in rep]
    if len(ids) != len(set(ids)):
        refuser('élément répété')
    if set(ids) != set(cle):
        refuser('éléments adjudiqués manquants ou inconnus : %s' % sorted(set(cle) ^ set(ids))[:5])
    motifs = json.load(open(P2B / 'feuilles' / 'p2b_A.json', encoding='utf-8'))['motifs_si_non']
    for r in rep:
        if not set(r) <= CLES_REP:
            refuser('clés inconnues : %s' % sorted(set(r) - CLES_REP))
        if r.get('reponse') not in VALIDES_REP:
            refuser('réponse invalide : %r' % r)
        if (r['reponse'] == 'non') != ('motif' in r):
            refuser('motif si et seulement si non : %r' % r)
        if r['reponse'] == 'non' and r['motif'] not in motifs:
            refuser('motif hors liste : %r' % r)
        for k in ('justification', 'regle'):
            if not (isinstance(r.get(k), str) and r[k].strip()):
                refuser('%s vide ou absente : %r' % (k, r))
        if r.get('type') not in TYPES:
            refuser('type hors liste : %r' % r)
        if r['type'] != 'aucune' and not (isinstance(journal.get(r['type']), str) and journal[r['type']].strip()):
            refuser('type sans règle au journal : %s' % r['type'])
    if not set(journal) <= set(TYPES):
        refuser('type inconnu au journal : %s' % sorted(set(journal) - set(TYPES)))
    if not all(isinstance(v, str) for v in journal.values()):
        refuser('le journal associe une règle (chaîne) à chaque type')
    final = collections.OrderedDict()
    par_id = {cle[r['id']]['id_p2b']: r for r in rep}
    for i in sorted(A):
        if i in par_id:
            r = par_id[i]
            final[i] = dict({'reponse': r['reponse']}, **({'motif': r['motif']} if r['reponse'] == 'non' else {}), origine='adjudique', nature_du_desaccord=adj[i], type=r['type'])
        else:
            a = A[i]
            if not (a['reponse'] == B[i]['reponse'] and a.get('motif') == B[i].get('motif')):
                refuser('élément non adjudiqué avec des avis différents : %s' % i)
            final[i] = dict({'reponse': a['reponse']}, **({'motif': a['motif']} if a['reponse'] == 'non' else {}), origine='concordant')
    if not (len(final) == NB and set(final) == set(A)):
        refuser('p2b_final doit couvrir exactement les %d éléments' % NB)
    dest.mkdir(parents=True, exist_ok=True)
    json.dump(final, open(dest / 'p2b_final.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'decomptes': {'elements': NB, 'concordants': NB - len(rep), 'adjudiques': len(rep), 'par_nature': collections.Counter(adj.values()),
                             'reponses_finales': collections.Counter(v['reponse'] for v in final.values())},
               'journal': journal, 'decomptes_par_type': collections.Counter(r['type'] for r in rep),
               'regles_par_element': {cle[r['id']]['id_p2b']: {'type': r['type'], 'regle': r['regle']} for r in rep}},
              open(dest / 'adjudication_regles.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('p2b_final.json : %d éléments (%d concordants, %d adjudiqués)' % (NB, NB - len(rep), len(rep)))
else:
    sys.exit('mode inconnu : preparer | finaliser')
