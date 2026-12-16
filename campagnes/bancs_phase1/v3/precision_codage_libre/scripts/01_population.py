"""Population des codes conclus par le codage c5 (protocole PROTOCOLE.md, § Population et § Strates).

    python3 -I 01_population.py SORTIE_DIR

Provenance des listes de codes. Le fichier de la mesure (mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json) ne garde que des
COMPTES par texte. Les listes de codes conclus viennent d'un REJEU du codage c5 sur le moteur fusionné (worktree /home/user/oedipamaas-mesure-wt,
commit 6c9eadb ; K /home/user/donnees/k/iconclass_04, k.pl SHA-256 34d8056a... ; base /home/user/donnees/base ; OEDIPAMAAS_DELAI=300 ; mêmes textes, pas 1),
fait par rejeu_phase_b.pl (adaptation de etude_hypotheses_kic/scripts/rejeu_preuves_v1_lancee.pl, phase B) : codage_preuves.jsonl et alternatives.jsonl.
Contrôle (00_controle_comptes.py) : les comptes par texte égalent ceux de la mesure 6f09031. Règle ici : un texte interrompu par le délai dans la
mesure 6f09031 ou dans le rejeu est exclu et nommé ; tout autre écart de compte arrête le script (aucune liste n'est ajustée).

Strate (protocole § Strates, règle b2 de etude_selectivite_c5) : S1 si le code est « mot du texte = type de la requête, sans inclusion »,
c'est-à-dire, mot pour mot comme etude_selectivite_c5/scripts/analyser.py (fonction info, ligne `d['mot_type'] = ...`) :
    mot_type = any(all(a['n_incl'] == 0 and a['w'] == a['t'] for a in p['apps']) for p in ps)
avec les appuis construits comme dans construire_conclusions.py. S2 = tous les autres codes conclus.
Nombre d'hypothèses = H minimal des preuves émises, reconstruit comme dans construire_conclusions.py (hyp_preuve)."""
import json, sys, collections, pathlib

BASE = '/home/user/donnees/bancs_phase1/v3/'
REJEU = '/home/user/donnees/bancs_phase1/v3/precision_codage_libre/rejeu_6c9eadb/'
STOCK = BASE + 'mesure_noyau04_6f09031/selectivite/codage_c5_iconclass_pas1.json'
TEXTES = '/home/user/donnees/vertical/textes.json'
GENRES = ('positif', 'negatif', 'indetermine')

sortie = pathlib.Path(sys.argv[1])
sortie.mkdir(parents=True, exist_ok=True)

# --- alternatives (copie de construire_conclusions.py)
alt, cle_info = {}, {}
for l in open(REJEU + 'alternatives.jsonl', encoding='utf-8'):
    d = json.loads(l)
    assert isinstance(d['alts'], list), 'alternatives en erreur : %s' % d['id']
    cle_info[d['id']] = d
    for a in d['alts']:
        alt[(d['id'], a['s0'])] = a


def hyp_preuve(appuis):
    """(copie de construire_conclusions.py) H = faits de connaissance distincts + lectures de sens + sens inventoriés"""
    facts, lec, inv = set(), set(), set()
    for (o, c, s0) in appuis:
        a = alt[(c, s0)]
        facts |= set(a['hf'])
        if a['extra'] == 'suppose':
            lec.add((o, c))
        elif a['extra'] == 'inventorie':
            inv.add((o, c))
        else:
            raise ValueError('extra inconnu %r' % a['extra'])
    return len(facts) + len(lec) + len(inv)


# --- comptes de la mesure 6f09031
stock = {}
for x in json.load(open(STOCK, encoding='utf-8')):
    for g in GENRES:
        v = x[g]
        stock[(x['langue'], g, x['k'])] = (v['statut'], v.get('comptes', {}).get('conditionnel', 0) if 'comptes' in v else None)

textes = {}
for x in json.load(open(TEXTES, encoding='utf-8')):
    for g in GENRES:
        textes[(x['langue'], g, x['k'])] = x[g]

pop = []
exclus = []
aucun_appui = collections.Counter()
for l in open(REJEU + 'codage_preuves.jsonl', encoding='utf-8'):
    d = json.loads(l)
    cle = (d['langue'], d['g'], d['k'])
    st_stock, n_stock = stock[cle]
    n_rejeu = len(d['conditionnels'])
    rejeu_interrompu = d['v']['statut'] in ('interrompu', 'erreur')
    if st_stock == 'interrompu' or rejeu_interrompu:
        exclus.append({'langue': cle[0], 'texte': cle[1], 'fiche': cle[2],
                       'motif': ('interrompu par le delai dans la mesure 6f09031 et dans le rejeu' if st_stock == 'interrompu' and rejeu_interrompu else
                                 'interrompu par le delai (garde-fou de mur de 300 s, dependant de la charge) dans la mesure 6f09031 seulement ; le rejeu l a mene a bout' if st_stock == 'interrompu' else 'interrompu par le delai dans le rejeu seulement')})
        continue
    if n_stock != n_rejeu:
        raise SystemExit('compte discordant, arret : %s rejeu %d, mesure 6f09031 %s' % (cle, n_rejeu, n_stock))
    for k in d['conditionnels']:
        Hs, mot_type, aucun = [], False, False
        for p in k['ps']:
            ap = [(j['o'], j['c'], j['s0']) for j in p['j']]
            Hs.append(hyp_preuve(ap))
            apps = []
            for j in p['j']:
                a = alt[(j['c'], j['s0'])]
                ci = cle_info[j['c']]
                apps.append({'w': ci['w'], 't': ci['t'], 'n_incl': len(a['ch']) - 1})
            if len(apps) == 0:
                aucun = True
            if all(a['n_incl'] == 0 and a['w'] == a['t'] for a in apps):
                mot_type = True        # = any(all(...) for p in ps) (analyser.py, info)
        if aucun:
            aucun_appui[cle[0]] += 1
        pop.append({'langue': cle[0], 'texte': cle[1], 'fiche': cle[2], 'notation': k['n'], 'strate': 'S1' if mot_type else 'S2',
                    'statut_moteur': 'conditionnel', 'nb_hypotheses': min(Hs), 'nb_preuves': len(k['ps']), 'aucun_appui_lexical': aucun})

pop.sort(key=lambda r: (r['langue'], r['texte'], r['fiche'], r['notation']))
with open(sortie / 'population.jsonl', 'w', encoding='utf-8') as f:
    for r in pop:
        f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + '\n')

eff = collections.defaultdict(int)
for r in pop:
    eff['%s|%s|%s' % (r['langue'], r['strate'], r['texte'])] += 1
tot_l = collections.Counter((r['langue'], r['strate']) for r in pop)
res = {
    'description': 'effectifs de la population (couples texte x notation) par langue x strate x type de texte',
    'effectifs': {k: eff[k] for k in sorted(eff)},
    'effectifs_par_langue_strate': {'%s|%s' % k: v for k, v in sorted(tot_l.items())},
    'effectifs_par_langue': dict(collections.Counter(r['langue'] for r in pop)),
    'codes_sans_appui_lexical_classes_S1_par_la_regle_b2': dict(aucun_appui),
    'textes_exclus': exclus,
    'textes_exclus_effectifs': dict(collections.Counter((e['langue'] + '|' + e['motif']) for e in exclus)),
}
retenus = collections.Counter(l + '|' + g for (l, g, k) in {(p['langue'], p['texte'], p['fiche']) for p in pop})
res['textes_retenus_par_langue_texte'] = dict(sorted(retenus.items()))
json.dump(res, open(sortie / 'population_effectifs.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: res[k] for k in ('effectifs', 'effectifs_par_langue_strate', 'textes_exclus_effectifs', 'codes_sans_appui_lexical_classes_S1_par_la_regle_b2')}, ensure_ascii=False, indent=1))
