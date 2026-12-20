"""Population d'union U des couples conclus des états E0 à E7 (campagne c5 du 19/12 ; CAMPAGNE_C5_1912.md §§ 4.2, 4.3, 4.4).

    python3 -I 00_population.py ETATS_DIR SORTIE_DIR

Entrées : ETATS_DIR/E0..E7/couples.jsonl, ETATS_DIR/Ei/textes_exclus.json, ETATS_DIR/E0/textes_exclus_1412.json, ETATS_DIR/textes/textes.json.
Sorties (SORTIE_DIR) : population.jsonl (un couple de U par ligne, avec signature, classe, strate, filtres de E7), population_effectifs.json
(effectifs par langue x classe x strate x signature), volumes.json (effectifs de couples par groupe de signature et textes codés par état :
sert à mesurer.py), controle_signatures.json (faits annoncés recontrôlés). Sortie non nulle si un fait annoncé n'est pas retrouvé.

Règles citées :
- § 4.2 : unité = couple (texte, notation) conclu ; U = union des couples conclus dans au moins un des états E0 à E7 ; signature = vecteur des
  présences dans E0..E7 (chaîne de 8 caractères 0/1), et appartenance aux filtres A-c, A-cert, A-renf de E7 (§ 3).
- § 4.3 : classe de signature : commun (E0 et E7), perdu (E0, pas E7), gagne (pas E0, E7), transitoire (ni E0 ni E7, un état intermédiaire) ;
  S1/S2 = s1_b2 dans le premier état où le couple apparaît.
- § 3 : A-c = s1_b2 de E7 ; A-cert = certifie de E7 ; A-renf = sans note renforcee dans E7 ; A-pref = a_pref_historique / a_pref_rang de
  ETATS_DIR/E7_pref/filtre_a_pref.jsonl ; A-lex = a_lex de ETATS_DIR/E7_lex/filtre_a_lex.jsonl (fr seulement). Ces trois champs gardent leur valeur
  ternaire (true, false, null) dans population.jsonl ; un couple hors de E7 les a à false ; en : a_lex est false (filtre défini pour fr seulement).
  Dans volumes.json, un null compte comme non retenu (false) et le nombre de null est rapporté (champ nulls) : CAMPAGNE_C5_1912.md ne dit pas comment
  traiter un null ; règle de l'orchestrateur du 20/12 (écart de mise en œuvre consigné par 02_tirage.py et 04_feuilles.py).
- § 4.4 : un texte interrompu dans un état est exclu de cet état (textes_exclus.json de l'état) ; le périmètre comparable à la baseline retire les
  8 textes exclus au 14/12 (E0/textes_exclus_1412.json) ; l'anglais se limite aux textes indéterminés (§ 1).
"""
import json, sys, pathlib, collections

ETATS = pathlib.Path(sys.argv[1])
SORTIE = pathlib.Path(sys.argv[2])
NOMS = ['E%d' % i for i in range(8)]
TYPES = ('positif', 'negatif', 'indetermine')

# Faits annoncés par l'orchestrateur (à recontrôler).
ATTENDU = {'union': 76110,
           'en|11111111': 5341, 'en|01111111': 72, 'fr|11111111': 69992, 'fr|01111111': 161, 'fr|11000000': 12,
           'fr|11111100': 153, 'fr|00000011': 379}


def cle_couple(r):
    return (r['langue'], r['fiche'], r['type_de_texte'], r['notation'])


etats = []
for nom in NOMS:
    d = {}
    for l in open(ETATS / nom / 'couples.jsonl', encoding='utf-8'):
        r = json.loads(l)
        k = cle_couple(r)
        if k in d:
            raise SystemExit('couple en double dans %s : %s' % (nom, k))
        d[k] = r
    etats.append(d)

# --- filtres A-pref et A-lex de E7 (§ 3) : couverture exacte exigée, aucun repli
def lire_filtre(chemin, champs):
    out = {}
    for l in open(chemin, encoding='utf-8'):
        r = json.loads(l)
        k = cle_couple(r)
        if k in out:
            raise SystemExit('couple en double dans %s : %s' % (chemin, k))
        out[k] = {c: r[c] for c in champs}
    return out


F_PREF = lire_filtre(ETATS / 'E7_pref' / 'filtre_a_pref.jsonl', ('a_pref_historique', 'a_pref_rang'))
F_LEX = lire_filtre(ETATS / 'E7_lex' / 'filtre_a_lex.jsonl', ('a_lex',))
if set(F_PREF) != set(etats[7]):
    raise SystemExit('filtre_a_pref.jsonl ne couvre pas exactement les couples de E7')
if set(F_LEX) != {k for k in etats[7] if k[0] == 'fr'}:
    raise SystemExit('filtre_a_lex.jsonl ne couvre pas exactement les couples fr de E7')
for v in list(F_PREF.values()) + list(F_LEX.values()):
    if any(x not in (True, False, None) for x in v.values()):
        raise SystemExit('valeur de filtre hors true/false/null')

# --- textes, exclusions
textes = set()
for x in json.load(open(ETATS / 'textes' / 'textes.json', encoding='utf-8')):
    for t in TYPES:
        if x[t] is not None:
            textes.add((x['langue'], t, x['k']))
exclus_etat = []
for nom in NOMS:
    exclus_etat.append({(x['langue'], x['type_de_texte'], x['fiche']) for x in json.load(open(ETATS / nom / 'textes_exclus.json', encoding='utf-8'))
                        if x['statut'] == 'interrompu'})
exclus_1412 = {(x['langue'], x['type_de_texte'], x['fiche']) for x in json.load(open(ETATS / 'E0' / 'textes_exclus_1412.json', encoding='utf-8'))}
assert exclus_1412 <= textes and all(e <= textes for e in exclus_etat)


def comparable_texte(langue, t, fiche):
    """§ 1 et § 4.4 : périmètre comparable = fr hors textes exclus au 14/12 ; en : tous (indéterminés seulement)."""
    return (langue, t, fiche) not in exclus_1412


# --- union, signatures, classes, strates
U = sorted(set().union(*[set(d) for d in etats]), key=lambda k: (k[0], k[2], k[1], k[3]))
population = []
effectifs = collections.Counter()
sigs = collections.Counter()
incoherences = collections.Counter()
groupes = collections.Counter()
nulls = collections.Counter()      # couples de E7 dont un filtre vaut null (compté comme non retenu) : langue|strate|champ
for k in U:
    sig = ''.join('1' if k in d else '0' for d in etats)
    premier = sig.index('1')
    r0 = etats[premier][k]
    strate = 'S1' if r0['s1_b2'] else 'S2'
    if sig[0] == '1' and sig[7] == '1':
        classe = 'commun'
    elif sig[0] == '1':
        classe = 'perdu'
    elif sig[7] == '1':
        classe = 'gagne'
    else:
        classe = 'transitoire'
    r7 = etats[7].get(k)
    a_c = bool(r7['s1_b2']) if r7 else False
    a_cert = bool(r7['certifie']) if r7 else False
    a_renf = (not r7['note_renforcee']) if r7 else False
    if r7 and a_c != (r7['classe_d_usage'] == 'appui_lexical_direct'):
        incoherences['A-c : s1_b2 de E7 different de la classe appui_lexical_direct'] += 1
    pref = F_PREF.get(k, {'a_pref_historique': False, 'a_pref_rang': False})
    lex = F_LEX.get(k, {'a_lex': False})
    comp = comparable_texte(k[0], k[2], k[1])
    population.append({'langue': k[0], 'fiche': k[1], 'type_de_texte': k[2], 'notation': k[3], 'signature': sig, 'classe': classe, 'strate': strate,
                       'premier_etat': NOMS[premier], 's1_b2_premier_etat': bool(r0['s1_b2']), 'a_c': a_c, 'a_cert': a_cert, 'a_renf': a_renf,
                       'comparable': comp, 'statut_moteur': r0['statut'], 'nombre_hypotheses': r0['nombre_hypotheses'],
                       'nombre_preuves': r0['nombre_preuves'],
                       'a_pref_historique': pref['a_pref_historique'], 'a_pref_rang': pref['a_pref_rang'], 'a_lex': lex['a_lex']})
    if r7:
        for ch, v in (('a_pref_historique', pref['a_pref_historique']), ('a_pref_rang', pref['a_pref_rang']), ('a_lex', lex['a_lex'] if k[0] == 'fr' else False)):
            if v is None:
                nulls['%s|%s|%s' % (k[0], strate, ch)] += 1
    effectifs['%s|%s|%s|%s' % (k[0], classe, strate, sig)] += 1
    sigs['%s|%s' % (k[0], sig)] += 1
    groupes[(k[0], k[2], comp, sig, a_c, a_cert, a_renf, strate, bool(pref['a_pref_historique']), bool(pref['a_pref_rang']), bool(lex['a_lex']))] += 1

# --- contrôle des faits annoncés
controle = {'union': {'attendu': ATTENDU['union'], 'obtenu': len(U)}}
for s, n in ATTENDU.items():
    if s != 'union':
        controle[s] = {'attendu': n, 'obtenu': sigs.get(s, 0)}
controle['classes_transitoires'] = {'attendu': 0, 'obtenu': sum(1 for p in population if p['classe'] == 'transitoire')}
controle['autres_signatures_presentes'] = {k: v for k, v in sorted(sigs.items()) if k not in ATTENDU}
controle['incoherences'] = dict(incoherences)
controle['ok'] = all(v['obtenu'] == v['attendu'] for k, v in controle.items() if isinstance(v, dict) and 'attendu' in v) and not controle['autres_signatures_presentes']
json.dump(controle, open(SORTIE / 'controle_signatures.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
if not controle['ok']:
    print('ESCALADE : faits annoncés non retrouvés', json.dumps(controle, ensure_ascii=False, indent=1))
    sys.exit(3)

# --- volumes et textes codés par état (mesurer.py)
textes_codes = {}
for i, nom in enumerate(NOMS):
    textes_codes[nom] = {}
    for langue in ('fr', 'en'):
        textes_codes[nom][langue] = {}
        for t in TYPES:
            codes = [x for x in textes if x[0] == langue and x[1] == t and x not in exclus_etat[i]]
            if codes:
                textes_codes[nom][langue][t] = {'complet': len(codes), 'comparable': sum(1 for x in codes if comparable_texte(*x))}
volumes = {'etats': NOMS,
           'groupes': [{'langue': g[0], 'type_de_texte': g[1], 'comparable': g[2], 'signature': g[3], 'a_c': g[4], 'a_cert': g[5], 'a_renf': g[6], 'strate': g[7], 'a_pref_historique': g[8],
                        'a_pref_rang': g[9], 'a_lex': g[10], 'n': n}
                       for g, n in sorted(groupes.items())],
           'textes_codes': textes_codes,
           'nulls': {'description': "couples de E7 dont le filtre vaut null (comptés comme non retenus) ; clé langue|strate|champ ; strate = S1/S2 du premier état",
                     'comptes': dict(sorted(nulls.items()))},
           'textes_exclus_par_etat': {nom: sorted(list(x) for x in exclus_etat[i]) for i, nom in enumerate(NOMS)},
           'textes_exclus_1412': sorted(list(x) for x in exclus_1412)}
json.dump(volumes, open(SORTIE / 'volumes.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

with open(SORTIE / 'population.jsonl', 'w', encoding='utf-8') as f:
    for p in population:
        f.write(json.dumps(p, ensure_ascii=False, sort_keys=True) + '\n')

# concentration des strates par texte (information pour l'analyse : un gain qui tient à un ou deux textes)
conc = collections.defaultdict(collections.Counter)
for p in population:
    conc['%s|%s|%s|%s' % (p['langue'], p['classe'], p['strate'], p['signature'])][(p['type_de_texte'], p['fiche'])] += 1
concentration = {k: {'textes': len(v), 'plus_gros': [['%s/%s' % t, n] for t, n in v.most_common(3)]} for k, v in sorted(conc.items())}
json.dump({'description': "couples conclus par langue|classe|strate|signature ; U = union E0..E7 ; strate = s1_b2 du premier état",
           'union': len(U), 'effectifs': dict(sorted(effectifs.items())), 'effectifs_par_langue_signature': dict(sorted(sigs.items())),
           'concentration_par_texte': concentration,
           'textes_exclus_1412': sorted(list(x) for x in exclus_1412),
           'couples_de_textes_exclus_1412_dans_U': sum(1 for p in population if not p['comparable'])},
          open(SORTIE / 'population_effectifs.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({'union': len(U), 'controle_ok': controle['ok']}))
