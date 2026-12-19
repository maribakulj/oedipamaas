#!/usr/bin/env python3
# EXPERIMENTATION (Python) : tirage des fiches aveugles apres le gel de C*. Graine notee ci-dessous.
# Lancer : python3 -I tirage_fiches.py DOSSIER_CRITERE   (ecrit fiches_aveugles/fiches.tsv, cle/cle.tsv, tirage_effectifs.tsv)
import csv, random, re, sys, os, collections
GRAINE = 'F32-cstar-fiches-2026-12-16'
D = sys.argv[1]
R0 = os.path.join(D, '..', 'genitif_nom_action')
rel = list(csv.DictReader(open(os.path.join(R0, 'relations_genitives_annotees.tsv'), encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
mq = list(csv.DictReader(open(os.path.join(D, 'cstar_marques.tsv'), encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
jug = list(csv.DictReader(open(os.path.join(R0, 'echantillon_jugements.tsv'), encoding='utf8'), delimiter='\t', quoting=csv.QUOTE_NONE))
dejà = {(j['code'], j['langue']) for j in jug}          # lignes ayant une relation deja jugee : exclues
def lisible(c):
    parts = []
    for m in re.finditer(r"\b[ntp]\((\[[^\]]*\]|[^)]*)\)", c):
        v = re.sub(r"[\[\]']", "", m.group(1)).replace(',', ' / ')
        parts.append(v.strip())
    return ' ; '.join(parts)
lignes = collections.defaultdict(list)
for i, (r, m) in enumerate(zip(rel, mq)):
    assert (r['code'], r['langue']) == (m['code'], m['langue'])
    lignes[(r['langue'], r['code'])].append((i, int(m['marque_cstar'])))
rng = random.Random(GRAINE)
choix = []; eff = collections.Counter()
for lang in ('fr', 'en'):
    M = sorted(k for k, v in lignes.items() if k[0] == lang and any(x[1] for x in v) and (k[1], lang) not in dejà)
    U = sorted(k for k, v in lignes.items() if k[0] == lang and not any(x[1] for x in v) and (k[1], lang) not in dejà
               and any(rel[x[0]]['tete_lemmes'] for x in v))
    eff[(lang, 'pool_marquees')] = len(M); eff[(lang, 'pool_non_marquees')] = len(U)
    for k in rng.sample(M, 50):
        i = rng.choice([x[0] for x in lignes[k] if x[1]]); choix.append((i, 'marquee'))
    for k in rng.sample(U, 40):
        i = rng.choice([x[0] for x in lignes[k] if rel[x[0]]['tete_lemmes']]); choix.append((i, 'non_marquee'))
rng.shuffle(choix)
os.makedirs(os.path.join(D, 'fiches_aveugles'), exist_ok=True); os.makedirs(os.path.join(D, 'cle'), exist_ok=True)
with open(os.path.join(D, 'fiches_aveugles', 'fiches.tsv'), 'w', encoding='utf8') as f, open(os.path.join(D, 'cle', 'cle.tsv'), 'w', encoding='utf8') as k:
    f.write('fiche\tnotation\tlangue\tlibelle\ttete_N\tcomplement_X\ttete_est_nom_d_action_O_D_N\trole_du_genitif\tnote\n')
    k.write('fiche\tid_relation\tstrate_cstar\tC1b\tC4ce\tC6en\tC5fr\n')
    for n, (i, s) in enumerate(choix, 1):
        r = rel[i]; fid = 'F%03d' % n
        f.write('%s\t%s\t%s\t%s\t%s\t%s\t\t\t\n' % (fid, r['code'], r['langue'], r['libelle'], r['tete_lemmes'], lisible(r['compl'])))
        k.write('%s\t%s\t%s\t%s\t%s\t%s\t%s\n' % (fid, '|'.join([r['code'], r['langue'], r['prep'], r['tete_lemmes'], r['compl']]), s, r['C1b'], r['C4ce'], r['C6en'], r['C5fr']))
with open(os.path.join(D, 'tirage_effectifs.tsv'), 'w', encoding='utf8') as o:
    o.write('# graine %s\nlangue\tmesure\tvaleur\n' % GRAINE)
    for (l, m), v in sorted(eff.items()): o.write('%s\t%s\t%d\n' % (l, m, v))
    o.write('# lignes exclues car deja jugees au premier tour : %d\n' % len(dejà))
print(open(os.path.join(D, 'tirage_effectifs.tsv'), encoding='utf8').read())
