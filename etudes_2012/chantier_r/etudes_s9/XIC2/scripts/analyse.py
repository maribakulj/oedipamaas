#!/usr/bin/env python3
"""X-ic bis : croisements, correspondances avec N, divergences, preuves hors passage, empreintes.
Usage : python3 -I analyse.py DOSSIER_SORTIE
Les classes et appariements sont des jugements manuels (classement_manuel.tsv, appariement_manuel.tsv) ;
le script les contrôle et les croise, il n'en produit aucun. Lecture seule des entrées."""
import sys, os, csv, json, re, hashlib, collections, glob
OUT = sys.argv[1]
S = os.path.dirname(os.path.abspath(__file__))
E = '/home/user/donnees/etudes/chantier_r_2012/etudes_s9'
R = '/home/user/donnees/ressources'
N = R + '/n_prototype'
sys.path.insert(0, E + '/E3/scripts')            # scripts du projet, pas du dossier téléchargé
from bible import passage
from latin import lines_latin

def tsv(p):
    return list(csv.DictReader(open(p, encoding='utf-8'), delimiter='\t', quoting=csv.QUOTE_NONE))
def ecrire(nom, entete, lignes):
    with open(f'{OUT}/{nom}', 'w', encoding='utf-8') as f:
        f.write('\t'.join(entete) + '\n')
        for l in lignes:
            f.write('\t'.join(str(x) for x in l) + '\n')
def wilson(k, n, z=1.959964):
    if n == 0: return (0, 0)
    p = k / n; d = 1 + z*z/n
    c = (p + z*z/(2*n)) / d; h = z*((p*(1-p)/n + z*z/(4*n*n))**.5) / d
    return (c-h, c+h)
def taux(k, n):
    a, b = wilson(k, n)
    f = lambda x: f'{100*x:.1f}'.replace('.', ',')
    return f'{k}/{n} = {f(k/n)} % [{f(a)} ; {f(b)}]'

final = json.load(open(E + '/adjudication/XIC_FINAL.json'))
adj = {r['id_fait']: r['motif'] for r in tsv(E + '/adjudication/XIC_ADJUDICATION.tsv')}
faits = tsv(E + '/E3/FAITS_ICONO.tsv')
par_id = {f['id_fait']: f for f in faits}
corpus = {r['notation']: r['groupe'] for r in tsv(E + '/E3/EPISODES.tsv')}
non_app = [f['id_fait'] for f in faits if final.get(f['id_fait'], 'appuye') != 'appuye']
assert len(final) == 190 and len(non_app) == 59

# ---- typologie
CLASSES = {'ATT': 'attribut_geste_figure_conventionnels', 'TRA': 'tradition_ou_autre_source',
           'ABS': 'absence_de_composition', 'SRC': 'appui_hors_passage_retenu', 'REP': 'enonce_sur_la_representation',
           'INT': 'interpretation_theologique_ou_devotionnelle', 'PHASE': 'phase_ou_etat_non_narre',
           'AGT': 'role_complete_par_inference', 'LIEU': 'ajout_de_lieu', 'LIB': 'imprecision_du_libelle'}
man = {}
for l in open(S + '/classement_manuel.tsv', encoding='utf-8'):
    i, c, j, ref = l.rstrip('\n').split('\t'); assert i not in man and c in CLASSES; man[i] = (c, j, ref)
assert set(man) == set(non_app), set(man) ^ set(non_app)
ecrire('TYPOLOGIE.tsv', ['id_fait', 'classe', 'justification', 'reference_passage', 'episode', 'corpus', 'categorie', 'jugement_xic', 'motif_adjudication', 'assertion'],
       [[i, CLASSES[man[i][0]], man[i][1], man[i][2], par_id[i]['episode'], corpus[par_id[i]['episode']], par_id[i]['categorie'],
         final[i], adj.get(i, ''), par_id[i]['assertion']] for i in non_app])

# ---- croisements
out = []
def table(titre, cle, cles=None):
    c = collections.Counter((man[i][0], cle(i)) for i in non_app)
    cols = cles or sorted({k for _, k in c})
    out.append(f'## {titre}\n\n| classe | ' + ' | '.join(cols) + ' | total |\n|' + '---|'*(len(cols)+2))
    for cl in sorted(CLASSES, key=lambda x: -sum(v for (a, _), v in c.items() if a == x)):
        out.append(f'| {CLASSES[cl]} | ' + ' | '.join(str(c[cl, k]) for k in cols) + f' | {sum(c[cl, k] for k in cols)} |')
    out.append('| total | ' + ' | '.join(str(sum(c[cl, k] for cl in CLASSES)) for k in cols) + f' | {len(non_app)} |\n')
table('Classe × catégorie', lambda i: par_id[i]['categorie'])
table('Classe × corpus', lambda i: corpus[par_id[i]['episode']])
table('Classe × jugement X-ic', lambda i: final[i])
table('Classe × épisode', lambda i: par_id[i]['episode'])
out.append('## Part de chaque classe parmi les 59\n')
for cl, k in collections.Counter(man[i][0] for i in non_app).most_common():
    out.append(f'- {CLASSES[cl]} : {taux(k, 59)}')
for titre, cle in (('corpus', lambda f: corpus[f['episode']]), ('catégorie', lambda f: f['categorie']), ('épisode', lambda f: f['episode'])):
    out.append(f'\n## Taux de faits sans appui par {titre}\n')
    tot = collections.Counter(cle(f) for f in faits if f['id_fait'] in final)
    ns = collections.Counter(cle(par_id[i]) for i in non_app)
    for k in tot:
        out.append(f'- {k} : {taux(ns[k], tot[k])}')
rep = {f['id_fait'] for f in faits if f['categorie'] == 'representation'}
fort = {'F076', 'F081', 'F097', 'F127', 'F151'}
src = {i for i in non_app if man[i][0] == 'SRC'}
assert fort <= src
sc = [('publié (X-ic)', 59, 190),
      ('sans les énoncés de catégorie representation', 59-len(rep), 190-len(rep)),
      ('publié, appuis forts hors passage comptés comme appuyés', 59-len(fort), 190),
      ('sans representation, appuis forts hors passage comptés comme appuyés', 59-len(rep)-len(fort), 190-len(rep)),
      ('sans representation, tous les appuis hors passage (forts et partiels) comptés comme appuyés', 59-len(rep)-len(src), 190-len(rep))]
out.append('\n## Sensibilité (lecture d\'un seul lecteur, ne remplace pas X-ic)\n')
out += [f'- {t} : {taux(k, n)}' for t, k, n in sc]

# ---- notation de l'épisode contre sous-notations
racine = [f for f in faits if f['id_fait'] in final and f['notation_source'] == f['episode']]
sous = collections.defaultdict(list)
for f in faits:
    if f['id_fait'] in final and f['notation_source'] != f['episode']: sous[f['notation_source']].append(f['id_fait'])
ns = sum(i in man for v in sous.values() for i in v); nt = sum(map(len, sous.values()))
out.append('\n## Notation de l\'épisode et sous-notations directes\n')
out.append('- faits sans appui, notation de l\'épisode : ' + taux(sum(f['id_fait'] in man for f in racine), len(racine)))
out.append('- faits sans appui, sous-notations : ' + taux(ns, nt))
out.append('- sous-notations ayant au moins un fait sans appui : ' + taux(sum(any(i in man for i in v) for v in sous.values()), len(sous)))
out.append('- sous-notations dont tous les faits sont sans appui : ' + taux(sum(all(i in man for i in v) for v in sous.values()), len(sous)))

# ---- correspondances avec N
nf = tsv(N + '/faits.tsv')
def arg(t): return [a.strip().strip("'") for a in re.split(r',(?![^()]*\))', t[t.index('(')+1:t.rindex(')')])]
ev, acc, part = collections.defaultdict(dict), {}, collections.defaultdict(list)
for r in nf:
    a = arg(r['terme']); k = (r['episode'], r['version'])
    if r['sorte'] == 'evenement': ev[k][a[0]] = (a[1], r['id'])
    elif r['sorte'] == 'accomplissement': acc[k + (a[0],)] = (a[1], r['id'])
    elif r['sorte'] == 'participant': part[k + (a[0],)].append(r['id'])
versions = collections.defaultdict(list)
for r in nf:
    if r['version'] not in versions[r['episode']]: versions[r['episode']].append(r['version'])
def pivot(ep): return 'lsg1910' if corpus[ep] == 'bible' else 'ovide_fr_nisard1850'
lignes, types = [], {}
for l in open(S + '/appariement_manuel.tsv', encoding='utf-8'):
    i, t, refs, note = (l.rstrip('\n').split('\t') + [''])[:4]
    if i == 'F019': continue
    ep = par_id[i]['episode']; types[i] = t
    assert (t == 'aucun') == (refs == ''), (i, t, refs)
    ids, st, ecarts = [], [], []
    for x in filter(None, refs.split(',')):
        if x.startswith('p:'):
            trouve = [y for v in versions[ep] for y in part.get((ep, v, x[2:]), [])]
            assert trouve, (i, x); ids += trouve
            manq = [v for v in versions[ep] if not part.get((ep, v, x[2:]))]
            if manq: ecarts.append(f'{x[2:]} absent de ' + '+'.join(manq))
            continue
        e, _, v0 = x.partition('@'); v0 = v0 or pivot(ep)
        ty = ev[ep, v0][e][0]
        for v in versions[ep]:
            if e not in ev.get((ep, v), {}): ecarts.append(f'{e}:{ty} absent de {v}'); continue
            tv, ident = ev[ep, v][e]
            if tv != ty: ecarts.append(f'{e} vaut {tv} dans {v}')
            a, aid = acc[ep, v, e]
            ids += [ident, aid]; st.append(f'{e}:{v.split("_")[1] if v.startswith("ovide") else v}={a}')
    lignes.append([i, ep, final[i], par_id[i]['categorie'], par_id[i]['assertion'], t,
                   ' '.join(f'{ep}:{x}' for x in refs.split(',') if x), ' '.join(ids), ' '.join(st), ' ; '.join(ecarts), note])
assert set(types) == set(final)
ecrire('CORRESPONDANCES_N.tsv', ['id_fait', 'episode', 'jugement_xic', 'categorie', 'assertion', 'type', 'reference_N', 'ids_N', 'accomplissement_N', 'ecarts_entre_versions', 'note'], lignes)
ORDRE = ['exact', 'partiel', 'composite', 'statut_different', 'voisin', 'aucun']
out.append('\n## Correspondance avec N\n\n| jugement X-ic | ' + ' | '.join(ORDRE) + ' | total |\n|' + '---|'*(len(ORDRE)+2))
c = collections.Counter(('appuyé' if final[i] == 'appuye' else 'sans appui', t) for i, t in types.items())
for g in ('appuyé', 'sans appui'):
    out.append(f'| {g} | ' + ' | '.join(str(c[g, t]) for t in ORDRE) + f' | {sum(c[g, t] for t in ORDRE)} |')
ap = [i for i in final if final[i] == 'appuye']
out.append('')
out.append('- appuyés avec correspondant N (exact, partiel ou composite) : ' + taux(sum(types[i] in ORDRE[:3] for i in ap), len(ap)))
out.append('- appuyés avec correspondant exact : ' + taux(sum(types[i] == 'exact' for i in ap), len(ap)))
out.append('- appuyés sans aucun correspondant (aucun ou voisin) : ' + taux(sum(types[i] in ('aucun', 'voisin') for i in ap), len(ap)))
out.append('- appuyés à statut différent (N : annoncé, tenté, indéterminé) : ' + ', '.join(i for i in ap if types[i] == 'statut_different'))
out.append('- appuyés sans correspondant : ' + ', '.join(i for i in ap if types[i] in ('aucun', 'voisin')))

# ---- divergences entre versions
TOUCHE = {1: ('support', 'F094'), 4: ('designation', 'F003 F004'), 5: ('designation', 'F067'), 6: ('designation', 'F050 F055 F058'),
          7: ('designation', 'F098'), 11: ('designation', 'F136 F140'), 19: ('designation', 'F135'), 22: ('support', 'F150 F151'),
          24: ('support', 'F144'), 28: ('designation', 'F165 F166'), 29: ('designation', 'F164'), 31: ('designation', 'F173'),
          33: ('support', 'F174'), 34: ('designation', 'F173'), 39: ('designation', 'F178 F188 F189')}
div = tsv(N + '/DIVERGENCES.tsv'); assert len(div) == 43
ecrire('DIVERGENCES_FAITS.tsv', ['rang', 'episode', 'divergence', 'effet', 'faits_iconclass'],
       [[n, d['episode'], d['fait'], *TOUCHE.get(n, ('aucun', ''))] for n, d in enumerate(div, 1)])
cd = collections.Counter(TOUCHE.get(n, ('aucun',))[0] for n in range(1, 44))
out.append(f'\n## Divergences entre versions (43)\n\n- {dict(cd)}')

# ---- preuves hors passage
L = lines_latin(R + '/e3_ovide_perseus_lat/metamorphoses_lat.xml')
BIBLE = {'F043': 'MAT 1:18-1:19', 'F051': 'MAT 27:27-27:27 ; MRK 15:16-15:16', 'F067': 'JHN 19:31-19:32',
         'F076': 'MAT 26:31-26:31 ; MAT 26:34-26:34 ; JHN 13:30-13:30', 'F081': 'MAT 26:57-26:57 ; MRK 14:53-14:53 ; LUK 22:54-22:54 ; JHN 18:13-18:13',
         'F097': 'JHN 17:9-17:9', 'F127': 'LUK 24:39-24:40 ; JHN 20:20-20:20 ; JHN 20:27-20:27'}
LATIN = {'F151': (1, 713, 716), 'F153': (1, 724, 727)}
hors = []
for i, spec in BIBLE.items():
    ep = par_id[i]['episode']
    texte = open(glob.glob(f'{E}/E3/SOURCES/ep??_{ep}_lsg1910.txt')[0], encoding='utf-8').read()
    for ref, t in passage(R + '/e3_bible_fraLSG', spec):
        hors.append([i, ep, ref, 'non' if (ref + '\t') not in texte else 'oui', t])
for i, (b, a, z) in LATIN.items():
    ep = par_id[i]['episode']
    texte = open(glob.glob(f'{E}/E3/SOURCES/ep??_{ep}_lat_*.txt')[0], encoding='utf-8').read()
    for v in range(a, z+1):
        hors.append([i, ep, f'Met. {b}, {v}', 'oui' if L[b, v] in texte else 'non', L[b, v]])
assert all(h[3] == 'non' for h in hors), [h[:4] for h in hors if h[3] != 'non']
ecrire('HORS_PASSAGE.tsv', ['id_fait', 'episode', 'reference', 'dans_le_passage', 'texte'], hors)
open(f'{OUT}/CROISEMENTS.md', 'w', encoding='utf-8').write('\n'.join(out) + '\n')

# ---- contrôle des passages et empreintes
def sha(p): return hashlib.sha256(open(p, 'rb').read()).hexdigest()
src_tsv = tsv(E + '/E3/SOURCES.tsv')
ko = [r['fichier'] for r in src_tsv if sha(f"{E}/E3/{r['fichier']}") != r['sha256_passage']]
print('passages dont le sha256 diffère de SOURCES.tsv :', ko)
entrees = [f'{E}/PROTOCOLES.md', f'{E}/CONSIGNE_JUGEMENT_S9.md', f'{E}/adjudication/XIC_ADJUDICATION.tsv', f'{E}/adjudication/XIC_FINAL.json']
entrees += [f'{E}/E3/{x}' for x in ('FAITS_ICONO.tsv', 'EPISODES.tsv', 'SOURCES.tsv', 'METHODE_EPISODES.md', 'REGLE_DECOUPAGE.md', 'ECARTES.tsv', 'CONTROLE_MOTS_AJOUTES.tsv', 'scripts/bible.py', 'scripts/latin.py')]
entrees += sorted(glob.glob(f'{E}/E3/SOURCES/*.txt'))
entrees += [f'{N}/{x}' for x in ('faits.tsv', 'SCHEMA.md', 'DIVERGENCES.tsv', 'NOTES.md')]
entrees += sorted(glob.glob(f'{R}/e3_bible_fraLSG/x/*.usfm'))
entrees += [f'{R}/e3_bible_eng-kjv/eng-kjv_usfm.zip', f'{R}/e3_ovide_perseus_lat/metamorphoses_lat.xml', f'{R}/e3_ovide_perseus_eng/metamorphoses_eng.xml', f'{R}/e3_ovide_wikisource_nisard/livre_1.html', '/home/user/oedipamaas/docs/CHANTIER_R.md']
sorties = [f'{OUT}/{x}' for x in ('RAPPORT.md', 'TYPOLOGIE.tsv', 'CORRESPONDANCES_N.tsv', 'DIVERGENCES_FAITS.tsv', 'HORS_PASSAGE.tsv', 'CROISEMENTS.md', 'scripts/analyse.py', 'scripts/classement_manuel.tsv', 'scripts/appariement_manuel.tsv')]
ecrire('EMPREINTES.tsv', ['role', 'sha256', 'chemin'], [['entree', sha(p), p] for p in entrees] + [['sortie', sha(p), p] for p in sorties if os.path.exists(p)])
