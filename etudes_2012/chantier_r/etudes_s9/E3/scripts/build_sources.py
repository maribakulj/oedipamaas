#!/usr/bin/env python3
"""Étude E3 : construit E3/SOURCES/ et E3/SOURCES.tsv. Usage : python3 -I build_sources.py SCRIPTS_DIR RESSOURCES_DIR E3_DIR
(outil d'étude hors moteur ; les ressources téléchargées sont lues en lecture seule)."""
import sys, os, re, csv, hashlib, glob
sd, R, E3 = sys.argv[1:4]
sys.path.insert(0, sd)
import bible, latin, english, nisard
def sha(p): return hashlib.sha256(open(p,'rb').read()).hexdigest()
DATE = '2026-12-20'
eps = list(csv.DictReader(open(f'{E3}/EPISODES.tsv', encoding='utf-8'), delimiter='\t'))
prevu = {}
for l in open(f'{sd}/SOURCES_PREVUES.tsv', encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    p = l.rstrip('\n').split('\t'); prevu[p[0]] = p
def kv(f):
    d = {}
    for l in open(f'{sd}/{f}', encoding='utf-8'):
        if l.startswith('#') or not l.strip(): continue
        p = l.rstrip('\n').split('\t'); d[p[0]] = p[1:]
    return d
frspec, enspec = kv('fr_nisard_spec.tsv'), kv('en_more_spec.tsv')
os.makedirs(f'{E3}/SOURCES', exist_ok=True)
VERS = {
 'lsg1910': dict(nom='Louis Segond 1910 (fr), texte eBible.org mis à jour le 2026-12-07', url='https://ebible.org/Scriptures/fraLSG_usfm.zip', lic='Domaine public (déclaré par eBible.org)', licurl='https://ebible.org/fraLSG/copyright.htm', brut=f'{R}/e3_bible_fraLSG/fraLSG_usfm.zip'),
 'kjv1769': dict(nom='King James Version, texte standard de 1769 (en), eBible.org mis à jour le 2026-11-15 (eng-kjv, avec Apocryphes)', url='https://ebible.org/Scriptures/eng-kjv_usfm.zip', lic="Domaine public (déclaré par eBible.org) ; lettres patentes de la Couronne au Royaume-Uni : droit d'imprimer réservé à Cambridge UP, Oxford UP et Collins, sans effet hors du Royaume-Uni", licurl='https://ebible.org/eng-kjv/copyright.htm', brut=f'{R}/e3_bible_eng-kjv/eng-kjv_usfm.zip'),
 'lat_magnus1892': dict(nom="Ovide, Métamorphoses, texte latin, éd. Hugo Magnus (Gotha, Perthes, 1892), encodage Perseus Digital Library (1999.02.0029)", url='https://www.perseus.tufts.edu/hopper/dltext?doc=Perseus:text:1999.02.0029:book=1', lic="Texte de 1892 (domaine public) ; encodage Perseus : CC BY-SA 3.0 US selon la page https://www.perseus.tufts.edu/hopper/text?doc=Perseus:text:1999.02.0029 ; l'en-tête TEI du fichier porte une autre mention (libre distribution, usage non commercial, citation de Perseus) : DOUTE signalé", licurl='https://www.perseus.tufts.edu/hopper/text?doc=Perseus:text:1999.02.0029', brut=f'{R}/e3_ovide_perseus_lat/metamorphoses_lat.xml'),
 'en_more1922': dict(nom="Ovid, Metamorphoses, traduction anglaise de Brookes More (Boston, Cornhill Publishing Co., 1922), encodage Perseus Digital Library (1999.02.0028)", url='https://www.perseus.tufts.edu/hopper/dltext?doc=Perseus:text:1999.02.0028:book=1', lic="Traduction de 1922 ; encodage Perseus : CC BY-SA 3.0 US selon la page https://www.perseus.tufts.edu/hopper/text?doc=Perseus:text:1999.02.0028 ; l'en-tête TEI du fichier porte une autre mention (libre distribution, usage non commercial) : DOUTE signalé", licurl='https://www.perseus.tufts.edu/hopper/text?doc=Perseus:text:1999.02.0028', brut=f'{R}/e3_ovide_perseus_eng/metamorphoses_eng.xml'),
 'fr_nisard1850': dict(nom="Ovide, Les Métamorphoses, traduction de MM. Louis Puget, Th. Guiard, Chevriau et Fouquier, dans Ovide, Œuvres complètes, texte établi par Désiré Nisard (Paris, Firmin-Didot, 1850), transcription Wikisource", url='https://fr.wikisource.org/wiki/Les_M%C3%A9tamorphoses_(Ovide,_Nisard)', lic="Traduction de 1850 (domaine public ; dates de décès des traducteurs non vérifiées) ; transcription Wikisource : CC BY-SA 4.0 (rightsinfo de fr.wikisource.org)", licurl='https://creativecommons.org/licenses/by-sa/4.0/deed.fr', brut=None),
}
rows = []
def ecrire(rg, nota, vid, ref, corps, extra=''):
    v = VERS[vid]
    fn = f"ep{rg:02d}_{re.sub(r'[^A-Za-z0-9]', '', nota)}_{vid}.txt"
    head = ['# E3, passage source', f'# episode : rang {rg}, notation Iconclass {nota}', f'# version : {v["nom"]}', f'# passage : {ref}',
            f'# source : {v["url"]}', f'# licence : {v["lic"]}', f'# page de licence : {v["licurl"]}', f'# date de recuperation : {DATE}']
    if extra: head += [f'# {x}' for x in extra.split('\n')]
    head.append('# ---')
    open(f'{E3}/SOURCES/{fn}', 'w', encoding='utf-8').write('\n'.join(head) + '\n' + corps.rstrip('\n') + '\n')
    if vid == 'fr_nisard1850':
        brut = sorted(glob.glob(f'{R}/e3_ovide_wikisource_nisard/livre_*.html')); bh = ';'.join(os.path.basename(b) + ':' + sha(b) for b in brut); bf = 'e3_ovide_wikisource_nisard/livre_*.html'
    else:
        bh = sha(v['brut']); bf = os.path.relpath(v['brut'], R)
    rows.append([nota, vid, ref, v['url'], v['lic'], DATE, hashlib.sha256(open(f'{E3}/SOURCES/{fn}', 'rb').read()).hexdigest(), 'SOURCES/' + fn, bf, bh])
for e in eps:
    rg, nota, grp = int(e['rang']), e['notation'], e['groupe']
    p = prevu[nota]
    if grp == 'bible':
        for vid, root, col in (('lsg1910', f'{R}/e3_bible_fraLSG', 1), ('kjv1769', f'{R}/e3_bible_eng-kjv', 2)):
            ps = bible.passage(root, p[3])
            corps = '\n'.join(f'{r}\t{t}' for r, t in ps)
            ecrire(rg, nota, vid, p[col], corps, 'modifications : balises USFM, notes, numéros de Strong et signes de paragraphe retirés ; texte inchangé')
    else:
        ref_lat = p[2]
        L = latin.lines_latin(f'{R}/e3_ovide_perseus_lat/metamorphoses_lat.xml')
        out = []
        for seg in p[3].split(';'):
            b, rg_ = seg.strip().split(':'); s, e_ = map(int, rg_.split('-'))
            out += [f'{b}.{v}\t{L[(int(b), v)]}' for v in range(s, e_ + 1)]
        ecrire(rg, nota, 'lat_magnus1892', ref_lat, '\n'.join(out), 'modifications : extraction des vers ; numérotation des vers calculée en comptant les éléments <l> à partir des attributs n explicites du fichier (Perseus) ; texte inchangé\nattribution : Text provided by Perseus Digital Library, with funding from The National Endowment for the Humanities. Original version available for viewing and download at http://www.perseus.tufts.edu/hopper/ ; CC BY-SA : redistribution sous la même licence')
        ev = english.events(f'{R}/e3_ovide_perseus_eng/metamorphoses_eng.xml')
        bk = int(enspec[nota][0]); out = []; refs = []
        for seg in enspec[nota][1].split(';'):
            a, b = [x.strip() for x in seg.split('>')]
            out += english.segment(ev, bk, a, b) + ['']
            refs.append(f'livre {bk} : de {a} à {b}')
        ecrire(rg, nota, 'en_more1922', 'Ovid, Metamorphoses (trad. B. More), ' + ' ; '.join(refs), '\n'.join(out),
               "modifications : extraction du passage entre marqueurs (cartes et contes) du fichier Perseus ; la traduction n'est pas alignée vers à vers : le passage anglais est un ensemble de lignes contiguës qui encadre le passage latin (peut le déborder de quelques dizaines de vers) ; texte inchangé\nattribution : Text provided by Perseus Digital Library, with funding from The National Endowment for the Humanities. Original version available for viewing and download at http://www.perseus.tufts.edu/hopper/ ; CC BY-SA : redistribution sous la même licence")
        bk = int(frspec[nota][0]); P = nisard.texte(f'{R}/e3_ovide_wikisource_nisard/livre_{bk}.html'); out = []; refs = []
        for seg in frspec[nota][1].split(';'):
            a, b = [x.strip() for x in seg.split('-')]
            pa, sa = map(int, a.split('.'))
            if b.endswith('.END'): pb, sb = int(b.split('.')[0]), None
            else: pb, sb = map(int, b.split('.'))
            first = last = None
            for pi in range(pa, pb + 1):
                S = re.split(r'(?<=[.!?»:;])\s+(?=[«A-ZÀ-Ý—])', P[pi])
                lo = sa if pi == pa else 0
                hi = (len(S) - 1) if (pi == pb and sb is None) or pi != pb else sb
                for si in range(lo, hi + 1):
                    if re.fullmatch(r'[IVXL]+\.', S[si]): continue
                    out.append(f'[{pi}.{si}] {S[si]}')
            refs.append(f'livre {bk}, phrases {a} à {b}')
            out.append('')
        ecrire(rg, nota, 'fr_nisard1850', 'Ovide, Métamorphoses (trad. Nisard 1850), ' + ' ; '.join(refs), '\n'.join(out),
               "modifications : texte pris dans le rendu HTML de Wikisource ; appels de note et notes de fin retirés ; découpage en phrases par règle automatique (indices [paragraphe.phrase]) ; prose sans numérotation des vers : le passage est cadré d'après le contenu du passage latin (peut le déborder d'une phrase)\nattribution : transcription Wikisource (contributeurs de fr.wikisource.org), CC BY-SA 4.0 ; redistribution sous la même licence")
with open(f'{E3}/SOURCES.tsv', 'w', encoding='utf-8') as f:
    w = csv.writer(f, delimiter='\t', lineterminator='\n')
    w.writerow(['episode', 'version', 'passage', 'url', 'licence', 'date_recuperation', 'sha256_passage', 'fichier', 'ressource_brute', 'sha256_ressource_brute'])
    w.writerows(rows)
print(len(rows), 'fichiers de passage')
