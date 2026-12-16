"""Qualification des couples : adjudication aveugle de la campagne P1 : préparation de la feuille et production de p1_final.json.

    python3 -I 16_adjudication.py preparer OUT_DIR
        -> OUT_DIR/campagne/adjudication/auditeur/{CONSIGNES_ADJUDICATION.md, feuille_adjudication.md}   (seuls fichiers remis à l'adjudicateur)
           OUT_DIR/campagne/adjudication/cle/cle_adjudication.json                                         (clé : identifiant d'adjudication -> couple, côtés ; NE JAMAIS MONTRER)
    python3 -I 16_adjudication.py finaliser OUT_DIR REPONSES_ADJUDICATION.json JOURNAL_REGLES.json DEST_DIR
        -> DEST_DIR/p1_final.json (concordants + adjudiqués, 915 éléments, aucun manquant), DEST_DIR/adjudication_regles.json (types, règles, décomptes)

JUSTIFICATION DU LANGAGE (docs/ARCHITECTURE_LANGAGES.md, § 5) : utilitaire Python d'expérimentation hors moteur ; bibliothèque standard seulement.

Éléments adjudiqués : tout élément où les deux annotateurs diffèrent par la réponse, ou, étant tous deux « non », par le motif. Les autres sont concordants et gardent leur réponse.
Aveugle : l'adjudicateur voit un identifiant opaque neuf, l'élément (mot, catégorie, sens, exactement comme sur la feuille P1), la nature du désaccord (réponses différentes / motifs différents) et deux avis
« Avis 1 » et « Avis 2 » dans un ordre tiré au hasard par élément (graine 20261214:adjudication) ; ni côté, ni strate, ni source, ni numéro de lot. L'ordre des éléments est tiré au hasard.
Réponse de l'adjudicateur : liste d'objets {id, reponse, motif (si non), justification, type, regle} + un journal {type: règle} où chaque type employé a sa règle générale."""
import sys, re, json, random, pathlib, subprocess, collections

mode, OUT = sys.argv[1], pathlib.Path(sys.argv[2])
GRAINE = '20261214:adjudication'
ICI = pathlib.Path(__file__).resolve().parent
ADJ = OUT / 'campagne' / 'adjudication'
TYPES = collections.OrderedDict([
    ('aucune', "pas d'ambiguïté de la consigne : l'un des deux avis applique mal la consigne ou manque une connaissance"),
    ('forme_non_lemmatisee', "pluriel, féminin ou forme conjuguée qui n'est pas une forme d'entrée (précision 4)"),
    ('double_casse', "plusieurs formes affichées « a / b », ou formes qui ne diffèrent que par la casse"),
    ('sens_pluriel_ou_pronominal', "sens qui n'existe qu'au pluriel ou à la forme pronominale"),
    ('locution_ou_mot_seul', "le sens est porté par une locution ou une expression, pas par le mot seul (précision 1)"),
    ('plus_precis_plus_general', "sens plus précis ou plus général qu'un sens du mot (précision 2)"),
    ('usage_elargi', "usage élargi d'un mot de sens précis (une espèce pour la famille, une marque pour la catégorie) : la consigne v3 ne tranche pas"),
    ('forme_ecrite_avant_casse', "la forme telle qu'écrite pourrait avoir le sens, même rarement, avant le test de casse : la consigne v3 ne tranche pas"),
    ('propre_ou_figure', "sens propre ou figuré (précision 3)"),
    ('technique_ou_etranger', "sens technique ou sens étranger, charge de la preuve (précision 5)"),
    ('test_de_la_casse', "autre casse, nom propre, sigle (précision 6)"),
    ('categorie', "catégorie grammaticale indiquée"),
    ('hesitation_ou_ignorance', "oui, non ou indécidable : la frontière hésitation / ignorance"),
    ('autre', "autre type : à décrire dans la règle")])
VALIDES_REP = ('oui', 'non', 'indecidable')


def lire(f):
    return {x['id']: x for x in json.load(open(f, encoding='utf-8'))}


def ident(b):
    return re.match(r'### \d+\. `([0-9a-f]{8})`', b)[1]


def desaccords():
    A = lire(OUT / 'campagne' / 'reponses' / 'p1_A.json'); B = lire(OUT / 'campagne' / 'reponses' / 'p1_B.json')
    assert set(A) == set(B) and len(A) == 915, 'les deux fichiers doivent couvrir les mêmes 915 éléments'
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
    feuille = json.load(open(OUT / 'feuilles' / 'p1_A.json', encoding='utf-8'))
    elem = {e['id']: e for e in feuille['elements']}
    motifs = feuille['motifs_si_non']
    # identifiants neufs, disjoints de tous ceux déjà produits
    interdits = set()
    for f in (OUT / 'cle' / 'cle_ids.json', OUT / 'pilote' / 'cle' / 'cle_ids.json', OUT / 'pilote2' / 'cle' / 'cle_ids.json'):
        d = json.load(open(f, encoding='utf-8'))
        for p in ('P1', 'P2a', 'P2b'):
            interdits |= set(d[p])
    rid = random.Random(GRAINE + ':ids')
    ids = []
    while len(ids) < len(adj):
        i = '%08x' % rid.getrandbits(32)
        if i not in interdits and i not in ids:
            ids.append(i)
    rid.shuffle(ids)
    ordre = sorted(adj); random.Random(GRAINE + ':ordre').shuffle(ordre)
    cote = random.Random(GRAINE + ':cote')
    cle, blocs = {}, []
    for n, (i, aid) in enumerate(zip(ordre, ids), 1):
        a_premier = cote.random() < 0.5
        avis = [A[i], B[i]] if a_premier else [B[i], A[i]]
        cle[aid] = {'id_p1': i, 'avis_1': 'A' if a_premier else 'B', 'nature': adj[i]}
        e = elem[i]; s = e['sens']
        L = ['### %d. `%s`' % (n, aid), '', '- mot français : « %s » (%s)' % (e['mot'], e['categorie']), '- sens proposé :', '  - lemmes anglais : %s' % ', '.join(s['lemmes_en']), '  - glose : %s' % s['glose_en']]
        for h in s['hyperonymes']:
            L.append('  - %s : %s ; glose : %s' % (h['relation'], ', '.join(h['lemmes_en']), h['glose_en']))
        if not s['hyperonymes']:
            L.append('  - hyperonyme : (aucun)')
        L.append('- nature du désaccord : ' + ('les deux avis donnent des réponses différentes' if adj[i] == 'reponses' else 'les deux avis répondent « non » avec des motifs différents'))
        for k, x in enumerate(avis, 1):
            L.append('- avis %d : réponse **%s**%s ; justification : %s' % (k, x['reponse'], (' (motif `%s`)' % x['motif']) if x['reponse'] == 'non' else '', x['justification']))
        blocs.append('\n'.join(L) + '\n')
    (ADJ / 'auditeur').mkdir(parents=True, exist_ok=False); (ADJ / 'cle').mkdir(parents=True, exist_ok=False)
    json.dump(cle, open(ADJ / 'cle' / 'cle_adjudication.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    # consigne : extrait P1 v3 + partie adjudication
    ext = subprocess.run([sys.executable, '-I', str(ICI / '10_extraire_consignes.py'), str(OUT / 'CONSIGNES.md'), 'P1', '/dev/stdout'], capture_output=True, text=True, check=True).stdout
    T = [ext.rstrip('\n'), '', '## Adjudication', '',
         "Tu es l'adjudicateur. Deux annotateurs ont jugé les éléments ci-dessous avec la consigne qui précède, et leurs avis diffèrent. Tu rends **le jugement final** de chaque élément.", '',
         "**Comment trancher.** Tu appliques la **consigne** au mot et au sens, pas aux avis. Les avis sont anonymes, rangés au hasard, et n'ont ni poids ni ordre : ni le nombre de mots, ni l'assurance, ni la place ne comptent. "
         "Un avis peut contenir une raison que tu n'avais pas vue : vérifie-la avec la consigne et retiens-la seulement si la consigne la soutient. Tu peux répondre autre chose que les deux avis (par exemple `indecidable`) si la consigne l'impose. "
         "Si une justification ne correspond pas à la réponse donnée, dis-le dans ta justification.", '',
         "**Quand les avis ont la même réponse `non` et des motifs différents**, ta réponse est `non` ; choisis le motif d'après la consigne (ordre des motifs, tests de la relation et de la casse).", '',
         "**Règle et type pour chaque élément.** Pour chaque élément, tu notes : `type` (un code de la liste ci-dessous) et `regle` (une ligne : la règle de la consigne que tu appliques, ou, si la consigne ne tranche pas, la règle que tu retiens). "
         "Tu tiens aussi un **journal des règles** : pour chaque type que tu emploies (sauf `aucune`), une seule règle générale, la même pour tous les éléments de ce type. "
         "Si tu rencontres deux fois un cas du même type, tu appliques la même règle. Deux cas ne sont pas tranchés par la consigne : l'**usage élargi** d'un mot de sens précis (une espèce pour la famille) et la **forme telle qu'écrite** qui aurait le sens même rarement avant que le test de casse ne s'applique (le chiffre romain en minuscules). "
         "Pour ces deux types, choisis une règle, écris-la au journal, applique-la partout, et dis dans `regle` que la consigne ne tranche pas.", '',
         "**Types** :", ''] + ['- `%s` : %s' % kv for kv in TYPES.items()] + ['',
         "**Format de réponse.** Un fichier JSON : une liste d'objets `{id, reponse, motif, justification, type, regle}`, un par élément, avec l'`id` de la feuille (`motif` seulement si `reponse` vaut `non`). "
         "Un second fichier JSON, le journal : un objet `{type: règle générale}`. Aucun élément ne manque ni n'est répété. Ce format remplace celui de la partie commune.", '',
         "**Limites.** Tu ne consultes aucune ressource extérieure. Tu ne cherches pas à reconstituer qui a donné quel avis ni pourquoi les éléments figurent sur la feuille.", '']
    (ADJ / 'auditeur' / 'CONSIGNES_ADJUDICATION.md').write_text('\n'.join(T), encoding='utf-8')
    tete = ['# Feuille d\'adjudication', '', 'Éléments : %d. Réponds selon `CONSIGNES_ADJUDICATION.md`.' % len(blocs), '', '## Éléments (%d)' % len(blocs), '']
    (ADJ / 'auditeur' / 'feuille_adjudication.md').write_text('\n'.join(tete) + '\n' + '\n'.join(blocs), encoding='utf-8')
    print('adjudication : %d éléments (%d réponses différentes, %d motifs différents)' % (len(adj), sum(v == 'reponses' for v in adj.values()), sum(v == 'motifs' for v in adj.values())))
elif mode == 'finaliser':
    rep_f, jour_f, dest = sys.argv[3], sys.argv[4], pathlib.Path(sys.argv[5])
    A, B, adj = desaccords()
    cle = json.load(open(ADJ / 'cle' / 'cle_adjudication.json', encoding='utf-8'))
    assert {v['id_p1'] for v in cle.values()} == set(adj) and len(cle) == len(adj), 'la clé ne correspond pas aux désaccords'
    rep = json.load(open(rep_f, encoding='utf-8')); journal = json.load(open(jour_f, encoding='utf-8'))
    ids = [r['id'] for r in rep]
    assert len(ids) == len(set(ids)), 'élément répété'
    assert set(ids) == set(cle), ('éléments adjudiqués manquants ou inconnus', sorted(set(cle) ^ set(ids))[:5])
    motifs = json.load(open(OUT / 'feuilles' / 'p1_A.json', encoding='utf-8'))['motifs_si_non']
    for r in rep:
        assert r.get('reponse') in VALIDES_REP, r
        assert (r['reponse'] == 'non') == ('motif' in r), r
        assert r['reponse'] != 'non' or r['motif'] in motifs, r
        assert r.get('justification', '').strip() and r.get('regle', '').strip(), r
        assert r.get('type') in TYPES, r
        assert r['type'] == 'aucune' or journal.get(r['type'], '').strip(), ('type sans règle au journal', r['type'])
    assert set(journal) <= set(TYPES), 'type inconnu au journal'
    final = collections.OrderedDict()
    par_id = {cle[r['id']]['id_p1']: r for r in rep}
    for i in sorted(A):
        if i in par_id:
            r = par_id[i]
            final[i] = dict({'reponse': r['reponse']}, **({'motif': r['motif']} if r['reponse'] == 'non' else {}), origine='adjudique', nature_du_desaccord=adj[i], type=r['type'])
        else:
            a = A[i]
            assert a['reponse'] == B[i]['reponse'] and a.get('motif') == B[i].get('motif'), i
            final[i] = dict({'reponse': a['reponse']}, **({'motif': a['motif']} if a['reponse'] == 'non' else {}), origine='concordant')
    assert len(final) == 915 and set(final) == set(A)
    dest.mkdir(parents=True, exist_ok=True)
    json.dump(final, open(dest / 'p1_final.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump({'journal': journal, 'decomptes_par_type': collections.Counter(r['type'] for r in rep), 'regles_par_element': {cle[r['id']]['id_p1']: {'type': r['type'], 'regle': r['regle']} for r in rep}},
              open(dest / 'adjudication_regles.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('p1_final.json : 915 éléments (%d concordants, %d adjudiqués)' % (915 - len(rep), len(rep)))
