#!/usr/bin/env python3
"""Étape 4 : appariements manqués, défauts D1 à D4 du diagnostic des noms, noms de saintes 11HH (D3), sur les fréquences réelles.

Usage : python3 -I defauts_d1_d4.py CORPUS_DIR LECTURE_DIR FREQ_DIR TYPOLOGIE.tsv BASE_DIR DIAG_SORTIES_DIR SORTIE_DIR
Entrées : faits_nom.tsv, freq_reel.tsv, nom_cles_agreg.tsv (freq_reel.py), typologie_provisoire.tsv (jugement de l'agent),
  base_main_1912/definitions_index.pl (listes de noms des notations), diagnostic_noms/sorties/lignes_requetes.tsv (statut des lignes d'index).
Le diagnostic (diagnostic_noms/DIAGNOSTIC.md, § 2 à § 5) fournit la définition de chaque défaut ; ici on les MESURE sur la prose réelle.
  D1a  trait d'union : la clé du moteur garde le trait d'union (DIAGNOSTIC § 2.2 a ; noms_propres.pl:21) ; manque = la clé n'a aucune notation, sa variante
       à espace en a.
  D1b  lecture en minuscule : un mot du nom lu comme PROPN malgré l'initiale minuscule (interpretation.pl:173, § 2.2 b) ; particules exclues
       (of de du des d' van von der den la le les di da del della dei degli y el al ter ten the et and) ; manque = la clé sans les mots minuscules a des notations, pas la clé lue.
  D1c  compléments « of / de » : (i) nom joint contenant la particule ; (ii) deux noms DISJOINTS séparés par exactement « of » (en) ou « de|du|des|d' » (fr)
       (interpretation.pl:198, § 2.2 b : la jointure exige un titre de saint) ; manque = la clé jointe « A OF B » / « A DE B » existe dans Iconclass (appariement exact).
  D4   pli des accents : la clé garde une lettre non ASCII (le pli de normaliser_nom ne couvre que 18 caractères, noms_propres.pl:21-28, § 5) ;
       manque = la clé pliée complètement (NFD, sans marques) a des notations alors que la clé du moteur n'en a pas.
  D3   notations 11HH non compilées : lignes d'index de statut non_prise_en_charge, raison lettres_doublees, notation 11HH(NOM) (§ 4.1) ; clés = listes de noms
       de definitions_index.pl pour ces notations ; fréquence réelle de ces clés, et part de celles qui n'ont AUCUNE autre notation compilée.
Sorties : defauts_resume.tsv, defauts_cles.tsv (clé par clé), defauts_paires_of.tsv, sans_notation.tsv, saintes_11HH_cles.tsv, sans_notation_top30.tsv.
"""
import sys, os, re, json, collections, unicodedata
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *

TIRETS = '-‐‑–—'
PARTICULES = {'of', 'de', 'du', 'des', "d'", "d’", 'van', 'von', 'der', 'den', 'la', 'le', 'les', 'di', 'da', 'del', 'della', 'dei', 'degli', 'y', 'el', 'al',
              'ter', 'ten', 'the', 'et', 'and', 'e', 'dos', 'das', 'do', 'zu', 'zur', 'het', "l'", "l’", 'bin', 'ibn'}

def plier(s):
    return ''.join(c for c in unicodedata.normalize('NFD', s) if not unicodedata.combining(c))

def est_prive_ascii(s): return all(ord(c) < 128 for c in s)

def mots_minuscules(forme):
    out = []
    for m in forme.replace('\n', ' ').split():
        mm = m.strip('.,;:()[]"«»')
        if not mm or mm.lower() in PARTICULES: continue
        lettre = next((c for c in mm if c.isalpha()), None)
        if lettre is not None and lettre.islower(): out.append(mm)
    return out

def main():
    corp, lec, freqd, typo, base, diag, sortie = sys.argv[1:8]
    os.makedirs(sortie, exist_ok=True)
    T = corpus(corp)
    faits = lire_tsv(os.path.join(lec, 'faits_nom.tsv'))
    for r in faits: r['nom'] = unesc(r['nom_brut']); r['k'] = unesc(r['cle']); r['debut'] = int(r['debut']); r['fin'] = int(r['fin'])
    freq = {(r['langue'], r['cle']): r for r in lire_tsv(os.path.join(freqd, 'freq_reel.tsv'))}
    nots = {(r['langue'], r['cle']): int(r['n_notations']) for r in lire_tsv(os.path.join(freqd, 'nom_cles_agreg.tsv'))}
    ty = {(r['langue'], r['cle']): r for r in lire_tsv(typo)}
    pg = {k for k, r in ty.items() if r['type'] in ('personne', 'groupe_nomme', 'personne_ou_lieu')}
    def a_notation(lg, cle): return nots.get((lg, cle), 0) > 0
    nb = {lg: sum(1 for i in T if T[i]['langue'] == lg) for lg in ('fr', 'en')}
    # ---- sans notation
    sn = collections.defaultdict(lambda: dict(occ=0, textes=set()))
    tot_occ = collections.Counter(); tot_txt = collections.defaultdict(set)
    for r in faits:
        k = (r['langue'], r['k']); tot_occ[r['langue']] += 1; tot_txt[r['langue']].add(r['id'])
        if not a_notation(*k):
            sn[k]['occ'] += 1; sn[k]['textes'].add(r['id'])
    # variantes (uniquement celles des défauts décrits par le diagnostic ; aucune variante « mot en trop » générique) :
    #   trait d'union -> espace (D1a) ; pli complet des accents (D4) ; clé sans les mots lus en minuscule (D1b, calculée sur la forme brute)
    sansmin = collections.defaultdict(lambda: dict(occ=0, textes=set(), k2=None))
    for r in faits:
        mm = mots_minuscules(r['nom'])
        if not mm: continue
        mm_up = {m.upper() for m in mm} | {plier(m).upper() for m in mm}
        k2 = ' '.join(m for m in r['k'].split() if m not in mm_up)
        if k2 and k2 != r['k']:
            d = sansmin[(r['langue'], r['k'])]; d['occ'] += 1; d['textes'].add(r['id']); d['k2'] = k2
    def variante(lg, cle):
        essais = []
        if any(t in cle for t in TIRETS):
            essais.append(('trait_d_union', ' '.join(re.sub('[' + TIRETS + ']', ' ', cle).split())))
        if not est_prive_ascii(cle): essais.append(('pli_accents', plier(cle).upper()))
        d = sansmin.get((lg, cle))
        if d and d['k2']: essais.append(('mot_minuscule_retire', d['k2']))
        for nom, v in essais:
            if v and v != cle and a_notation(lg, v): return nom, v
        return '', ''
    lig = []
    for (lg, cle), d in sn.items():
        f = freq[(lg, cle)]; vn, vc = variante(lg, cle); t = ty.get((lg, cle), {})
        lig.append(dict(langue=lg, cle=cle, n_textes=len(d['textes']), n_occurrences=d['occ'], formes=f['formes'], type=t.get('type', '(non typé : < 3 textes)') if int(f['n_textes']) >= 3 else '(non typé : < 3 textes)',
                        variante_avec_notation=vn, cle_variante=vc, notations_variante=nots.get((lg, vc), '') if vc else ''))
    lig.sort(key=lambda r: (-r['n_textes'], r['langue'], r['cle']))
    cols = ['langue', 'cle', 'n_textes', 'n_occurrences', 'formes', 'type', 'variante_avec_notation', 'cle_variante', 'notations_variante']
    ecrire_tsv(os.path.join(sortie, 'sans_notation.tsv'), cols, lig)
    ecrire_tsv(os.path.join(sortie, 'sans_notation_top30.tsv'), cols, [r for lg in ('fr', 'en') for r in [x for x in lig if x['langue'] == lg][:30]])
    ecrire_tsv(os.path.join(sortie, 'sans_notation_top30_personnes_groupes.tsv'), cols,
               [r for lg in ('fr', 'en') for r in [x for x in lig if x['langue'] == lg and (lg, x['cle']) in pg][:30]])
    # clés typées (>= 3 textes) : part sans notation par type
    pt = []
    for t in ('personne', 'groupe_nomme', 'personne_ou_lieu', 'lieu', 'objet', 'technique', 'autre', 'non_nom'):
        for lg in ('fr', 'en'):
            ks = [k for k, r in ty.items() if r['type'] == t and k[0] == lg]
            sans = [k for k in ks if not a_notation(*k)]
            oc = sum(int(freq[k]['n_occurrences']) for k in ks); ocs = sum(int(freq[k]['n_occurrences']) for k in sans)
            pt.append(dict(type=t, langue=lg, cles=len(ks), cles_sans_notation=len(sans), occurrences=oc, occurrences_sans_notation=ocs,
                           part_occurrences_sans_notation=f"{ocs/oc:.3f}" if oc else ''))
    ecrire_tsv(os.path.join(sortie, 'sans_notation_par_type.tsv'), list(pt[0].keys()), pt)
    res = []   # (defaut, langue, mesure, valeur)
    def ajoute(defaut, lg, mesure, val): res.append(dict(defaut=defaut, langue=lg, mesure=mesure, valeur=val))
    for lg in ('fr', 'en'):
        ks = [r for r in lig if r['langue'] == lg]
        cles_lues = sum(1 for k in freq if k[0] == lg)
        ajoute('SN', lg, 'clés distinctes lues', cles_lues)
        ajoute('SN', lg, 'clés sans aucune notation', len(ks))
        ajoute('SN', lg, 'part des clés distinctes sans notation', f"{len(ks)/cles_lues:.4f}")
        ajoute('SN', lg, 'occurrences de noms', tot_occ[lg])
        ajoute('SN', lg, 'occurrences de clés sans notation', sum(r['n_occurrences'] for r in ks))
        ajoute('SN', lg, 'part des occurrences sans notation', f"{sum(r['n_occurrences'] for r in ks)/tot_occ[lg]:.4f}")
        tsn = set().union(*[sn[(lg, r['cle'])]['textes'] for r in ks]) if ks else set()
        ajoute('SN', lg, 'textes avec au moins un nom sans notation', f"{len(tsn)} sur {nb[lg]} ({len(tsn)/nb[lg]:.4f})")
        kp = [r for r in ks if (lg, r['cle']) in pg]
        pgk = [k for k in pg if k[0] == lg]
        ajoute('SN', lg, 'clés typées personne/groupe (>= 3 textes)', len(pgk))
        ajoute('SN', lg, 'dont sans aucune notation', f"{len(kp)} ({len(kp)/max(1,len(pgk)):.4f})")
        occ_pg = sum(int(freq[k]['n_occurrences']) for k in pgk); occ_pg_sn = sum(r['n_occurrences'] for r in kp)
        ajoute('SN', lg, 'occurrences de ces clés typées personne/groupe', occ_pg)
        ajoute('SN', lg, 'dont sans notation', f"{occ_pg_sn} ({occ_pg_sn/max(1,occ_pg):.4f})")
        ajoute('SN', lg, 'clés sans notation dont une variante corrigée (trait d\'union, pli complet des accents, mots minuscules retirés) a des notations', sum(1 for r in ks if r['variante_avec_notation']))
        ajoute('SN', lg, 'occurrences de ces clés à variante', sum(r['n_occurrences'] for r in ks if r['variante_avec_notation']))
        ajoute('SN', lg, 'clés typées P/G sans notation avec une variante qui en a', sum(1 for r in kp if r['variante_avec_notation']))
    # ---- D1a, D1b, D4 par clé
    par = collections.defaultdict(lambda: collections.defaultdict(lambda: dict(occ=0, textes=set())))
    def note(defaut, r, extra=''):
        d = par[defaut][(r['langue'], r['k'])]; d['occ'] += 1; d['textes'].add(r['id'])
    mins_mots = collections.Counter()
    for r in faits:
        lg, cle = r['langue'], r['k']
        if any(t in cle for t in TIRETS): note('D1a_trait_d_union', r)
        mm = mots_minuscules(r['nom'])
        if mm:
            note('D1b_minuscule', r)
            for m in mm: mins_mots[(lg, m)] += 1
        if not est_prive_ascii(cle): note('D4_accent_non_plie', r)
        if re.search(r'(?:^|\s)(of|de|du|des|d\'|d’)(?:\s|$)', r['nom']) or re.search(r"\b(d'|d’)\w", r['nom']): note('D1c_particule_dans_le_nom_joint', r)
    # ---- D1c : paires disjointes séparées par of / de
    paires = []
    par_id = collections.defaultdict(list)
    for r in faits: par_id[r['id']].append(r)
    gaps_fr = {' de ', ' du ', ' des ', " d'", ' d’'}; gaps_en = {' of '}
    clesIC = collections.defaultdict(set)
    for (lg, cle), n in nots.items():
        if n > 0: clesIC[lg].add(cle)
    for i, rs in par_id.items():
        lg = T[i]['langue']; tx = texte_moteur(T[i])
        rs = sorted(rs, key=lambda r: (r['debut'], r['fin']))
        for a, b in zip(rs, rs[1:]):
            if a['fin'] > b['debut']: continue
            gap = tx[a['fin']:b['debut']]
            if gap in (gaps_en if lg == 'en' else gaps_fr):
                A = tx[a['debut']:a['fin']]; B = tx[b['debut']:b['fin']]
                if not (A[:1].isupper() and B[:1].isupper()): continue
                part = ' OF ' if lg == 'en' else (' DE ' if gap.strip() != "d'" and gap.strip() != 'd’' else ' D')
                join = a['k'] + (' OF ' if lg == 'en' else ' DE ') + b['k']
                join2 = None
                if lg == 'fr' and gap in (" d'", ' d’'): join2 = a['k'] + " D'" + b['k']
                exact = join in clesIC[lg] or (join2 in clesIC[lg] if join2 else False)
                paires.append(dict(id=i, langue=lg, gauche=A, droite=B, separateur=gap.strip() or gap, cle_gauche=a['k'], cle_droite=b['k'], cle_jointe=join,
                                   jointe_dans_iconclass='oui' if exact else 'non', gauche_a_notation='oui' if a_notation(lg, a['k']) else 'non',
                                   droite_a_notation='oui' if a_notation(lg, b['k']) else 'non'))
    ecrire_tsv(os.path.join(sortie, 'defauts_paires_of.tsv'), ['id', 'langue', 'gauche', 'separateur', 'droite', 'cle_gauche', 'cle_droite', 'cle_jointe', 'jointe_dans_iconclass', 'gauche_a_notation', 'droite_a_notation'], paires)
    # ---- manques par défaut (clé sans notation dont la variante corrigée en a)
    def manque(defaut, lg, cle):
        if a_notation(lg, cle): return False
        if defaut == 'D1a_trait_d_union':
            v = ' '.join(re.sub('[' + TIRETS + ']', ' ', cle).split()); return a_notation(lg, v)
        if defaut == 'D4_accent_non_plie': return a_notation(lg, plier(cle).upper())
        if defaut == 'D1b_minuscule': return False   # traité à part (clé sans les mots minuscules), voir ci-dessous
        return False
    paires_manque = collections.defaultdict(lambda: dict(occ=0, textes=set()))
    for p in paires:
        if p['jointe_dans_iconclass'] == 'oui':
            d = paires_manque[(p['langue'], p['cle_jointe'])]; d['occ'] += 1; d['textes'].add(p['id'])
    # ---- tableau par défaut
    defs = ['D1a_trait_d_union', 'D1b_minuscule', 'D1c_particule_dans_le_nom_joint', 'D4_accent_non_plie']
    lcl = []
    for defaut in defs:
        for lg in ('fr', 'en'):
            ks = {k: d for k, d in par[defaut].items() if k[0] == lg}
            occ = sum(d['occ'] for d in ks.values()); txt = set().union(*[d['textes'] for d in ks.values()]) if ks else set()
            ajoute(defaut, lg, 'clés touchées', len(ks)); ajoute(defaut, lg, 'occurrences', f"{occ} ({occ/tot_occ[lg]:.4f} des noms)")
            ajoute(defaut, lg, 'textes touchés', f"{len(txt)} sur {nb[lg]} ({len(txt)/nb[lg]:.4f})")
            kpg = {k: d for k, d in ks.items() if k in pg}
            ajoute(defaut, lg, 'dont clés typées personne/groupe (>= 3 textes) : clés, occurrences', f"{len(kpg)} ; {sum(d['occ'] for d in kpg.values())}")
            sn_ = {k: d for k, d in ks.items() if not a_notation(*k)}
            ajoute(defaut, lg, 'clés touchées sans aucune notation : clés, occurrences', f"{len(sn_)} ; {sum(d['occ'] for d in sn_.values())}")
            if defaut in ('D1a_trait_d_union', 'D4_accent_non_plie'):
                mq = {k: d for k, d in ks.items() if manque(defaut, *k)}
                ajoute(defaut, lg, 'appariement manqué (clé sans notation, variante corrigée avec notation) : clés, occurrences, textes',
                       f"{len(mq)} ; {sum(d['occ'] for d in mq.values())} ; {len(set().union(*[d['textes'] for d in mq.values()])) if mq else 0}")
            if defaut == 'D1b_minuscule':
                mq = {k: d for k, d in sansmin.items() if k[0] == lg and not a_notation(*k) and a_notation(k[0], d['k2'])}
                ajoute(defaut, lg, 'appariement manqué (clé sans notation, clé sans mots minuscules avec notation) : clés, occurrences, textes',
                       f"{len(mq)} ; {sum(d['occ'] for d in mq.values())} ; {len(set().union(*[d['textes'] for d in mq.values()])) if mq else 0}")
                ajoute(defaut, lg, 'mots minuscules les plus fréquents (hors particules)',
                       ' ; '.join(f"{m} ({c})" for (l, m), c in sorted(((k, v) for k, v in mins_mots.items() if k[0] == lg), key=lambda x: -x[1])[:15]))
            for k, d in sorted(ks.items(), key=lambda x: -len(x[1]['textes'])):
                lcl.append(dict(defaut=defaut, langue=k[0], cle=k[1], n_textes=len(d['textes']), n_occurrences=d['occ'], n_notations=nots.get(k, 0),
                                type=ty[k]['type'] if k in ty else '', formes=freq[k]['formes']))
    for lg in ('fr', 'en'):
        ps = [p for p in paires if p['langue'] == lg]; pj = [p for p in ps if p['jointe_dans_iconclass'] == 'oui']
        ajoute('D1c_paires_disjointes_of_de', lg, 'paires « Nom of/de Nom » lues comme deux noms disjoints (deux majuscules)', f"{len(ps)} dans {len(set(p['id'] for p in ps))} textes")
        ajoute('D1c_paires_disjointes_of_de', lg, 'dont la clé jointe existe (même graphie) dans Iconclass : paires, textes', f"{len(pj)} ; {len(set(p['id'] for p in pj))}")
        ajoute('D1c_paires_disjointes_of_de', lg, 'dont la clé gauche a des notations (peut déclencher un autre référent)', sum(1 for p in ps if p['gauche_a_notation'] == 'oui'))
    for k, d in sorted(paires_manque.items(), key=lambda x: -len(x[1]['textes'])):
        lcl.append(dict(defaut='D1c_paire_jointe_dans_iconclass', langue=k[0], cle=k[1], n_textes=len(d['textes']), n_occurrences=d['occ'], n_notations=nots.get(k, 0), type='', formes=''))
    for k, d in sorted(((k, d) for k, d in sansmin.items() if not a_notation(*k) and a_notation(k[0], d['k2'])), key=lambda x: -len(x[1]['textes'])):
        lcl.append(dict(defaut='D1b_manque_cle_sans_minuscules=' + d['k2'], langue=k[0], cle=k[1], n_textes=len(d['textes']), n_occurrences=d['occ'], n_notations=nots.get(k, 0), type=ty[k]['type'] if k in ty else '', formes=freq[k]['formes']))
    ecrire_tsv(os.path.join(sortie, 'defauts_cles.tsv'), ['defaut', 'langue', 'cle', 'n_textes', 'n_occurrences', 'n_notations', 'type', 'formes'], lcl)
    # ---- D3 : saintes 11HH non compilées
    comp = {}
    for r in lire_tsv(os.path.join(diag, 'lignes_requetes.tsv')):
        comp[(r['notation'], r['langue'])] = (r['statut'], r['raisons'])
    pat = re.compile(r"^definition\('(11HH\([^']*(?:\\'[^']*)*\)[^']*)', (en|fr), def\(individu,\[un_de\(\[\[nom\(\[(.*?)\]\)\]\]\)")
    saintes = collections.defaultdict(set); n_lignes_hh = 0; nonc = 0; propres = set()
    for l in open(os.path.join(base, 'definitions_index.pl'), encoding='utf-8'):
        if not l.startswith("definition('11HH("): continue
        m = pat.match(l)
        if not m: continue
        nota = m.group(1).replace("\\'", "'"); lg = m.group(2)
        n_lignes_hh += 1
        st = comp.get((nota, lg))
        if st is None: raise SystemExit(f"ligne d'index absente du diagnostic : {nota} {lg}")
        if st[0] == 'non_prise_en_charge' and 'lettres_doublees' in st[1]:
            nonc += 1
            mn = re.match(r"^11HH\((.*?)\)", nota)
            if mn and '...' not in mn.group(1): propres.add((lg, mn.group(1)))
            for c in re.findall(r"'((?:[^'\\]|\\.)*)'", m.group(3)):
                saintes[(lg, c.replace("\\'", "'"))].add(nota)
    lg_cle = []
    for k, ns in sorted(saintes.items()):
        f = freq.get(k)
        lg_cle.append(dict(langue=k[0], cle=k[1], nom_propre_d_une_notation_11HH='oui' if k in propres else 'non', n_notations_11HH_non_compilees=len(ns), exemple_notation=sorted(ns)[0], n_notations_compilees_avec_cette_cle=nots.get(k, 0),
                           n_textes=int(f['n_textes']) if f else 0, n_occurrences=int(f['n_occurrences']) if f else 0, formes=f['formes'] if f else '', type=ty[k]['type'] if k in ty else ''))
    lg_cle.sort(key=lambda r: (r['langue'], -r['n_textes'], r['cle']))
    ecrire_tsv(os.path.join(sortie, 'saintes_11HH_cles.tsv'), list(lg_cle[0].keys()), lg_cle)
    idx_t = collections.defaultdict(set)
    for r in faits: idx_t[(r['langue'], r['k'])].add(r['id'])
    for lg in ('fr', 'en'):
        cs = [r for r in lg_cle if r['langue'] == lg]
        lues = [r for r in cs if r['n_textes'] > 0]
        sans_autre = [r for r in lues if r['n_notations_compilees_avec_cette_cle'] == 0]
        t_all = set().union(*[idx_t[(lg, r['cle'])] for r in lues]) if lues else set()
        t_sa = set().union(*[idx_t[(lg, r['cle'])] for r in sans_autre]) if sans_autre else set()
        pr = [r for r in cs if r['nom_propre_d_une_notation_11HH'] == 'oui']
        pr_lues = [r for r in pr if r['n_textes'] > 0]
        t_pr = set().union(*[idx_t[(lg, r['cle'])] for r in pr_lues]) if pr_lues else set()
        pr_sa = [r for r in pr_lues if r['n_notations_compilees_avec_cette_cle'] == 0]
        t_pr_sa = set().union(*[idx_t[(lg, r['cle'])] for r in pr_sa]) if pr_sa else set()
        ajoute('D3', lg, 'noms PROPRES des notations 11HH(NOM) non compilées (le nom entre parenthèses) : clés ; lues dans le corpus', f"{len(pr)} ; {len(pr_lues)}")
        ajoute('D3', lg, 'textes contenant un de ces noms propres', f"{len(t_pr)} sur {nb[lg]} ({len(t_pr)/nb[lg]:.4f})")
        ajoute('D3', lg, 'dont les noms propres sans AUCUNE autre notation (compilée ou partielle) contenant la clé : clés lues ; textes', f"{len(pr_sa)} ; {len(t_pr_sa)} sur {nb[lg]} ({len(t_pr_sa)/nb[lg]:.4f})")
        ajoute('D3', lg, 'lignes d\'index 11HH (notation, langue) lues dans definitions_index', n_lignes_hh if lg == 'fr' else '(total FR+EN ci-contre)')
        ajoute('D3', lg, 'clés de TOUTES les listes de noms des notations 11HH non compilées (lettres_doublees), y compris clés parasites des listes (D2)', len(cs))
        ajoute('D3', lg, 'dont clés lues dans le corpus réel (>= 1 texte)', len(lues))
        ajoute('D3', lg, 'textes contenant une de ces clés', f"{len(t_all)} sur {nb[lg]} ({len(t_all)/nb[lg]:.4f})")
        ajoute('D3', lg, 'occurrences de ces clés', sum(r['n_occurrences'] for r in lues))
        ajoute('D3', lg, 'clés sans AUCUNE notation compilée : clés lues, textes', f"{len(sans_autre)} ; {len(t_sa)} sur {nb[lg]} ({len(t_sa)/nb[lg]:.4f})")
        ajoute('D3', lg, 'textes avec clé de sainte non compilée ET typée personne/groupe (>= 3 textes)', len(set().union(*[idx_t[(lg, r['cle'])] for r in lues if (lg, r['cle']) in pg])) if any((lg, r['cle']) in pg for r in lues) else 0)
    ajoute('D3', 'fr+en', 'lignes d\'index 11HH lues ; dont non compilées (lettres_doublees)', f"{n_lignes_hh} ; {nonc}")
    ecrire_tsv(os.path.join(sortie, 'defauts_resume.tsv'), ['defaut', 'langue', 'mesure', 'valeur'], res)
    print('\n'.join(f"{r['defaut']}\t{r['langue']}\t{r['mesure']}\t{r['valeur']}" for r in res))

if __name__ == '__main__':
    main()
