#!/usr/bin/env python3
"""Étape 3 : classement des clés de personnes et de groupes nommés sur le corpus réel ; comparaison avec les 48 clés du 17/12 ; couverture.

Usage : python3 -I classer_cles.py CORPUS_DIR LECTURE_DIR FREQ_DIR TYPOLOGIE.tsv ENTREES_1712_DIR AUDIT_RARES.tsv HYP_DIR|- SORTIE_DIR
Entrées : freq_reel.tsv, faits_nom.tsv ; typologie_provisoire.tsv (JUGEMENT DE L'AGENT, non vérifié) ; ENTREES_1712_DIR = copies de
  cles_prioritaires.tsv, typologie_cles.tsv (17/12, lecture seule) ; audit_rares.tsv (jugement de l'agent sur un échantillon de noms rares) ;
  hyp_par_cle.tsv (hyp_noyau.py) si HYP_DIR est donné.
Critères (CLES_PRIORITAIRES.md, § 2.3 ; sources/outils/selectionner_cles.py), appliqués à la fréquence réelle :
  A : clé de personne ou de groupe nommé lue dans au moins 3 TEXTES (le banc comptait des « cas » : sur un corpus réel, le texte est l'unité) et
      S >= 1 (n_suff_requis : au moins une notation dont la condition suffisante compilée exige la clé) ; rang par (textes, S) décroissants.
  E : sinon, hyp >= 1 (hypothèse designation_supposee du noyau sur la clé), si hyp_noyau.py a été lancé ; rang par (hyp, S).
  B : clé d'un groupe nommé à effectif fixé (liste du 17/12, structure d'Iconclass, hors fréquence) : gardées telles quelles, leur fréquence réelle est donnée.
Typologie : type ∈ {personne, groupe_nomme, personne_ou_lieu} entre dans le classement ; personne_ou_lieu (homonyme à décider, ex. PARIS) est inclus
  MAIS marqué (colonne ambigu) et compté à part (variante stricte).
Rangs « les deux » : les corpus FR et EN ont chacun 2 000 textes ; le tri par nombre de textes est donc comparable ; (langue, clé) reste l'unité.
Sorties : classement_personnes_groupes.tsv, comparaison_48.tsv, comparaison_synthese.tsv, couverture.tsv, parts_textes_personnes.tsv, audit_estimation.tsv.
"""
import sys, os, json, collections, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *

PG = ('personne', 'groupe_nomme', 'personne_ou_lieu')

def main():
    corp, lec, fq, typo, e17, audit, hypd, sortie = sys.argv[1:9]
    os.makedirs(sortie, exist_ok=True)
    T = corpus(corp)
    F = {(r['langue'], r['cle']): r for r in lire_tsv(os.path.join(fq, 'freq_reel.tsv'))}
    ty = {(r['langue'], r['cle']): r for r in lire_tsv(typo)}
    manque = [k for k, r in F.items() if int(r['n_textes']) >= 3 and k not in ty]
    if manque: raise SystemExit(f"{len(manque)} clés à >= 3 textes sans typage (pas de repli) : {manque[:10]}")
    ancien = lire_tsv(os.path.join(e17, 'cles_prioritaires.tsv'))
    ancien_ty = {(r['langue'], r['cle']): r for r in lire_tsv(os.path.join(e17, 'typologie_cles.tsv'))}
    hyp = {}
    if hypd != '-':
        hyp = {(r['langue'], r['cle']): int(r['textes_hyp']) for r in lire_tsv(os.path.join(hypd, 'hyp_par_cle.tsv'))}
        K_hyp = {(r['langue'], r['cle']) for r in lire_tsv(os.path.join(hypd, 'hyp_cles_mesurees.tsv'))}
        for k in K_hyp: hyp.setdefault(k, 0)      # clé mesurée sans aucune hypothèse : 0 ; clé hors de la liste : non mesurée (absente de hyp)
    faits = lire_tsv(os.path.join(lec, 'faits_nom.tsv'))
    for r in faits: r['k'] = unesc(r['cle'])
    poids = {r['id']: float(r['poids']) for r in lire_tsv(os.path.join(os.path.dirname(fq.rstrip('/')), 'poids', 'poids.tsv'))} if os.path.exists(os.path.join(os.path.dirname(fq.rstrip('/')), 'poids', 'poids.tsv')) else None
    if poids is None: raise SystemExit('poids.tsv introuvable (attendu à côté de FREQ_DIR : ../poids/poids.tsv)')
    nb = {lg: sum(1 for i in T if T[i]['langue'] == lg) for lg in ('fr', 'en')}
    # --- typées P/G
    def est_pg(k, large=True):
        t = ty.get(k)
        return t is not None and (t['type'] in PG if large else t['type'] in ('personne', 'groupe_nomme'))
    # clés du 17/12 : si absentes de la typologie provisoire (moins de 3 textes), on reprend la nature du 17/12 (source tracée)
    def source_typage(k):
        if k in ty: return 'agent_19_12'
        if k in ancien_ty: return 'typologie_17_12'
        return ''
    def pg_17(k):
        n = ancien_ty.get(k)
        return n is not None and n['nature'] in ('personne', 'figure_sacree', 'figure_mythologique', 'groupe_denombre', 'personne_et_lieu')
    # --- classement
    lignes = []
    for k, r in F.items():
        if k not in ty or ty[k]['type'] not in PG: continue
        S = int(r['n_suff_requis'])
        lignes.append(dict(langue=k[0], cle=k[1], type=ty[k]['type'], sous_type=ty[k].get('sous_type', ''), ambigu=ty[k].get('ambigu', ''),
                           n_textes=int(r['n_textes']), n_occurrences=int(r['n_occurrences']), part_brute=r['part_brute'], ic95_bas=r['ic95_bas'], ic95_haut=r['ic95_haut'],
                           part_ponderee=r['part_ponderee'], n_institutions=int(r['n_institutions']), n_suff_requis=S, n_nec_requis=int(r['n_nec_requis']), n_notations=int(r['n_notations']),
                           hyp=hyp.get(k, 'non_mesure') if hypd != '-' else 'non_mesure', formes=r['formes']))
    def tri(r): return (-r['n_textes'], -float(r['part_ponderee']), -r['n_suff_requis'], r['langue'], r['cle'])
    for lg in ('fr', 'en'):
        L = sorted([r for r in lignes if r['langue'] == lg], key=tri)
        for i, r in enumerate(L, 1): r['rang_freq_langue'] = i
        for i, r in enumerate(sorted(L, key=lambda r: (-float(r['part_ponderee']), r['cle'])), 1): r['rang_pondere_langue'] = i
    for i, r in enumerate(sorted(lignes, key=tri), 1): r['rang_freq_deux'] = i
    # critère A
    for r in lignes: r['critere'] = ''
    for r in lignes:
        if r['n_textes'] >= 3 and r['n_suff_requis'] >= 1: r['critere'] = 'A'
        elif hypd != '-' and isinstance(r['hyp'], int) and r['hyp'] >= 1: r['critere'] = 'E'
    A = sorted([r for r in lignes if r['critere'] == 'A'], key=lambda r: (-r['n_textes'], -r['n_suff_requis'], r['langue'], r['cle']))
    for i, r in enumerate(A, 1): r['rang_A_deux'] = i
    for lg in ('fr', 'en'):
        for i, r in enumerate([r for r in A if r['langue'] == lg], 1): r['rang_A_langue'] = i
    E = sorted([r for r in lignes if r['critere'] == 'E'], key=lambda r: (-r['hyp'], -r['n_suff_requis'], r['langue'], r['cle']))
    for r in lignes:
        r.setdefault('rang_A_deux', ''); r.setdefault('rang_A_langue', '')
    cols = ['langue', 'cle', 'type', 'sous_type', 'ambigu', 'n_textes', 'n_occurrences', 'part_brute', 'ic95_bas', 'ic95_haut', 'part_ponderee', 'n_institutions',
            'n_suff_requis', 'n_nec_requis', 'n_notations', 'hyp', 'critere', 'rang_A_deux', 'rang_A_langue', 'rang_freq_deux', 'rang_freq_langue', 'rang_pondere_langue', 'formes']
    lignes.sort(key=lambda r: r['rang_freq_deux'])
    ecrire_tsv(os.path.join(sortie, 'classement_personnes_groupes.tsv'), cols, lignes)
    for lg in ('fr', 'en'):
        ecrire_tsv(os.path.join(sortie, f'classement_personnes_groupes_{lg}.tsv'), cols, [r for r in lignes if r['langue'] == lg])
    if hypd != '-':
        ecrire_tsv(os.path.join(sortie, 'classement_E_hyp.tsv'), cols, E)
    # --- comparaison avec les 48 clés du 17/12
    new = {(r['langue'], r['cle']): r for r in lignes}
    top48 = [(r['langue'], r['cle']) for r in A[:48]]
    old48 = [(r['langue'], r['cle']) for r in ancien]
    old_rang = {(r['langue'], r['cle']): int(r['rang']) for r in ancien}
    old_tier = {(r['langue'], r['cle']): r['tier'] for r in ancien}
    cmp = []
    for r in ancien:
        k = (r['langue'], r['cle']); f = F.get(k); n = new.get(k)
        cmp.append(dict(rang_ancien=r['rang'], tier_ancien=r['tier'], famille=r['famille'], langue=r['langue'], cle=r['cle'], cas_dev_ancien=r['cas_dev'], textes_dev_ancien=r['textes_dev'],
                        S_ancien=r['n_suff_requis'], hyp_ancien=r['textes_hyp_designation'], hyp_nouveau=(hyp.get(k, 'non_mesure') if hypd != '-' else 'non_mesure'), n_textes_reel=int(f['n_textes']) if f else 0, n_occurrences_reel=int(f['n_occurrences']) if f else 0,
                        part_ponderee_reelle=f['part_ponderee'] if f else '0', S_nouveau=int(f['n_suff_requis']) if f else '',
                        n_notations_nouveau=int(f['n_notations']) if f else '', type_nouveau=ty[k]['type'] if k in ty else ('(non typé : < 3 textes)' + (' ; ' + ancien_ty[k]['nature'] + ' au 17/12' if k in ancien_ty else '')),
                        rang_A_deux_nouveau=new[k]['rang_A_deux'] if k in new else '', rang_freq_deux_nouveau=new[k]['rang_freq_deux'] if k in new else '',
                        dans_top48_nouveau='oui' if k in top48 else 'non'))
    ecrire_tsv(os.path.join(sortie, 'comparaison_48.tsv'), list(cmp[0].keys()), cmp)
    entrees = [k for k in top48 if k not in old_rang]
    sorties = [k for k in old48 if k not in set(top48)]
    # corrélation de rang : (a) 33 clés A anciennes : rang ancien vs n_textes réel ; (b) 48 : rang ancien vs n_textes réel ; (c) clés anciennes avec >= 3 textes
    def rho(cles, ancien_rangs=old_rang):
        x = [-ancien_rangs[k] for k in cles]; y = [int(F[k]['n_textes']) if k in F else 0 for k in cles]
        return spearman(x, y)
    oldA = [k for k in old48 if old_tier[k] == 'A']
    def rho_bootstrap(cles, B=2000):
        rnd = random.Random("20261219:rho"); vals = []
        for _ in range(B):
            s = [cles[rnd.randrange(len(cles))] for _ in cles]
            v = spearman([-old_rang[k] for k in s], [int(F[k]['n_textes']) if k in F else 0 for k in s])
            if v == v: vals.append(v)
        vals.sort(); return (vals[int(0.025 * len(vals))], vals[int(0.975 * len(vals))]) if vals else (float('nan'), float('nan'))
    syn = []
    def s_(m, v): syn.append(dict(mesure=m, valeur=v))
    s_('clés du 17/12', len(old48)); s_('dont A', len(oldA)); s_('dont E', sum(1 for k in old48 if old_tier[k] == 'E')); s_('dont B', sum(1 for k in old48 if old_tier[k] == 'B'))
    s_('clés de personnes/groupes typées (>= 3 textes), toutes langues', len(lignes)); s_('dont critère A (>= 3 textes et S >= 1)', len(A))
    for lg in ('fr', 'en'):
        c = collections.Counter(r['sous_type'] or r['type'] for r in A if r['langue'] == lg)
        s_(f'critère A, {lg} : clés par sous-type', ' ; '.join(f"{k} {v}" for k, v in c.most_common()))
    s_('critère A : clés dont le type est ambigu (« ? » de la typologie)', sum(1 for r in A if r['ambigu'] == 'oui'))
    s_('top 48 nouveau (critère A, rang par (textes, S)) : entrées par rapport au 17/12', len(entrees)); s_('top 48 nouveau : clés du 17/12 conservées', 48 - len(entrees))
    s_('sorties : clés du 17/12 absentes du nouveau top 48', len(sorties))
    oldA_in = [k for k in oldA if k in set(top48)]
    s_('clés A du 17/12 (33) présentes dans le nouveau top 48', len(oldA_in))
    top33 = [(r['langue'], r['cle']) for r in A[:33]]
    s_('top 33 nouveau (comparable à la tier A du 17/12) : clés communes avec la tier A du 17/12', len(set(top33) & set(oldA)))
    s_('clés A du 17/12 lues dans >= 3 textes réels', sum(1 for k in oldA if k in F and int(F[k]['n_textes']) >= 3))
    s_('clés A du 17/12 avec 0 texte réel', sum(1 for k in oldA if k not in F))
    s_('clés du 17/12 (48) avec 0 texte réel', sum(1 for k in old48 if k not in F))
    s_('clés du 17/12 (48) lues dans >= 3 textes réels', sum(1 for k in old48 if k in F and int(F[k]['n_textes']) >= 3))
    r33 = rho(oldA); lo, hi = rho_bootstrap(oldA)
    s_('rho de Spearman, 33 clés A : rang ancien vs nombre de textes réels (ex æquo moyennés)', f"{r33:.3f} (bootstrap 95 % : {lo:.3f} à {hi:.3f})")
    r48 = rho(old48); lo2, hi2 = rho_bootstrap(old48)
    s_('rho de Spearman, 48 clés : rang ancien (1 à 48) vs nombre de textes réels', f"{r48:.3f} (bootstrap 95 % : {lo2:.3f} à {hi2:.3f})")
    com = [k for k in oldA if k in new and new[k]['rang_A_deux'] != '']
    if len(com) >= 3:
        s_(f'rho de Spearman, clés A du 17/12 présentes dans le classement A nouveau (n={len(com)}) : rang ancien vs rang A nouveau',
           f"{spearman([-old_rang[k] for k in com], [-int(new[k]['rang_A_deux']) for k in com]):.3f}")
    ecrire_tsv(os.path.join(sortie, 'comparaison_synthese.tsv'), ['mesure', 'valeur'], syn)
    ecrire_tsv(os.path.join(sortie, 'top48_nouveau.tsv'), ['rang_nouveau', 'langue', 'cle', 'type', 'n_textes', 'part_ponderee', 'n_suff_requis', 'rang_ancien', 'tier_ancien', 'statut'],
               [dict(rang_nouveau=i, langue=r['langue'], cle=r['cle'], type=r['type'], n_textes=r['n_textes'], part_ponderee=r['part_ponderee'], n_suff_requis=r['n_suff_requis'],
                     rang_ancien=old_rang.get((r['langue'], r['cle']), ''), tier_ancien=old_tier.get((r['langue'], r['cle']), ''),
                     statut='conservée' if (r['langue'], r['cle']) in old_rang else 'ENTRÉE') for i, r in enumerate(A[:48], 1)])
    ecrire_tsv(os.path.join(sortie, 'sorties_vs_17_12.tsv'), ['langue', 'cle', 'rang_ancien', 'tier_ancien', 'n_textes_reel', 'n_suff_requis_nouveau', 'type_nouveau'],
               [dict(langue=k[0], cle=k[1], rang_ancien=old_rang[k], tier_ancien=old_tier[k], n_textes_reel=int(F[k]['n_textes']) if k in F else 0,
                     n_suff_requis_nouveau=F[k]['n_suff_requis'] if k in F else '', type_nouveau=ty[k]['type'] if k in ty else '') for k in sorties])
    # --- couverture : part des occurrences de noms de personnes/groupes couverte par les k premières clés
    # Dénominateur « typé » : occurrences des clés typées personne/groupe (>= 3 textes) = BORNE BASSE du vrai total (les clés lues dans moins de 3 textes ne sont pas typées).
    # Dénominateur « corrigé » : + (occurrences des clés non typées) x (part de personnes/groupes de l'audit, par langue) : estimation, avec l'incertitude de l'audit.
    occ = collections.Counter(); occ_w = collections.Counter()
    for r in faits:
        k = (r['langue'], r['k'])
        occ[k] += 1; occ_w[k] += poids[r['id']]
    non_types = collections.Counter(); non_types_w = collections.Counter()
    for k, v in occ.items():
        if k not in ty: non_types[k[0]] += v; non_types_w[k[0]] += occ_w[k]
    def sel(cles, lgs, large=True):
        return [k for k in cles if k[0] in lgs and est_pg(k, large)]
    def somme(cles, pondere=False): return sum((occ_w if pondere else occ)[k] for k in cles)
    def den_typee(lgs, large=True, pondere=False):
        return somme([k for k in occ if k[0] in lgs and est_pg(k, large)], pondere)
    def den_corrigee(lgs, pondere=False):
        return den_typee(lgs, True, pondere) + sum((non_types_w if pondere else non_types)[l] * 0 for l in lgs) + sum((non_types_w[l] if pondere else non_types[l]) * pa_audit[l] for l in lgs)
    # part de P/G de l'audit
    aud0 = lire_tsv(audit); pa_audit = {}
    for lg in ('fr', 'en'):
        a_ = [r for r in aud0 if r['langue'] == lg]
        pa_audit[lg] = sum(1 for r in a_ if r['jugement'] in ('P', 'G', 'Q')) / max(1, len(a_))
    cou = []
    ordres = {'fr': [(r['langue'], r['cle']) for r in A if r['langue'] == 'fr'], 'en': [(r['langue'], r['cle']) for r in A if r['langue'] == 'en'],
              'deux': [(r['langue'], r['cle']) for r in A]}
    LG = (('fr', ('fr',)), ('en', ('en',)), ('deux', ('fr', 'en')))
    oracle = {lg: [k for k, _ in sorted(((k, v) for k, v in occ.items() if k[0] in lgs and est_pg(k)), key=lambda x: (-x[1], x[0]))] for lg, lgs in LG}
    def ligne(lg, lgs, cles, nom, k_aff, extra_den=0):
        cles = [k for k in cles if k[0] in lgs]
        def part_(pond):
            if lg == 'deux':   # poids de FR et d'EN d'échelles différentes : moyenne des deux parts par langue
                v = []
                for l in ('fr', 'en'):
                    ck = [k for k in cles if k[0] == l]
                    v.append((somme(ck, pond), den_typee((l,), True, pond), den_corrigee((l,), pond)))
                return v
            return [(somme(cles, pond), den_typee(lgs, True, pond), den_corrigee(lgs, pond))]
        brut = part_(False); pond = part_(True)
        pb = sum(n for n, d, c in brut) / sum(d for n, d, c in brut) if lg == 'deux' else brut[0][0] / brut[0][1]
        pc = sum(n for n, d, c in brut) / sum(c for n, d, c in brut) if lg == 'deux' else brut[0][0] / brut[0][2]
        pp = sum(n / d for n, d, c in pond) / len(pond)
        ppc = sum(n / c for n, d, c in pond) / len(pond)
        strict = [k for k in cles if est_pg(k, False)]
        ps = somme(strict) / den_typee(lgs, False)
        tx = set(r['id'] for r in faits if (r['langue'], r['k']) in set(cles)); nt = sum(nb[l] for l in lgs)
        return dict(langues=lg, k=k_aff, ordre=nom, cles_prises=len(cles), occurrences_couvertes=somme(cles), occurrences_P_G_typees=den_typee(lgs),
                    part_occurrences_den_typee=f"{pb:.4f}", part_occurrences_den_corrigee=f"{pc:.4f}", part_ponderee_den_typee=f"{pp:.4f}", part_ponderee_den_corrigee=f"{ppc:.4f}",
                    part_variante_stricte=f"{ps:.4f}", textes_avec_au_moins_une=len(tx), part_textes=f"{len(tx)/nt:.4f}")
    for lg, lgs in LG:
        for kk in (10, 20, 48, 100):
            for nom, ordre in (('ordre_critere_A', ordres[lg]), ('ordre_occurrences_(borne_haute)', oracle[lg])):
                cou.append(ligne(lg, lgs, ordre[:kk], nom, kk))
    # clés du 17/12 : couverture réelle (occurrences des clés du 17/12 jugées personnes/groupes aujourd'hui, ou non typées : < 3 textes, donc rares)
    old_pg = lambda k: (k in ty and ty[k]['type'] in PG) or (k not in ty)
    for nom, cles in (('les_48_du_17_12', old48), ('les_33_A_du_17_12', oldA)):
        for lg, lgs in LG:
            cc = [k for k in cles if k[0] in lgs and old_pg(k)]
            cou.append(ligne(lg, lgs, cc, nom, len(cc)))
    ecrire_tsv(os.path.join(sortie, 'couverture.tsv'), list(cou[0].keys()), cou)
    # --- parts de textes avec au moins un nom de personne / groupe
    par_texte = collections.defaultdict(lambda: dict(pg=0, pg_strict=0, rares=0, autres=0))
    for r in faits:
        k = (r['langue'], r['k']); d = par_texte[r['id']]
        if k in ty:
            if ty[k]['type'] in PG: d['pg'] += 1
            if ty[k]['type'] in ('personne', 'groupe_nomme'): d['pg_strict'] += 1
            if ty[k]['type'] not in PG: d['autres'] += 1
        else: d['rares'] += 1
    # estimation par l'audit des noms rares
    aud = lire_tsv(audit)
    vus_f = {(r['id'], r['k']) for r in faits}
    absents = [r for r in aud if (r['id'], r['cle']) not in vus_f]
    if absents: raise SystemExit(f"audit : {len(absents)} occurrences jugées absentes de faits_nom.tsv (la lecture a changé ?) : {absents[:3]}")
    if any(r['jugement'] not in ('P', 'G', 'Q', 'N') for r in aud): raise SystemExit('audit : jugement hors P G Q N')
    if any(nt_ := (F.get((r['langue'], r['cle'])) or {}).get('n_textes') for r in aud) and any(int(F[(r['langue'], r['cle'])]['n_textes']) >= 3 for r in aud):
        raise SystemExit('audit : une occurrence jugée appartient à une clé typée (>= 3 textes)')
    pa = {}
    for lg in ('fr', 'en'):
        a = [r for r in aud if r['langue'] == lg]; kpg = sum(1 for r in a if r['jugement'] in ('P', 'G', 'Q'))
        lo, hi = wilson(kpg, len(a)); pa[lg] = (kpg / len(a) if a else 0, lo, hi, kpg, len(a))
    ecrire_tsv(os.path.join(sortie, 'audit_estimation.tsv'), ['langue', 'n_juges', 'dont_personne_ou_groupe', 'part', 'ic95_bas', 'ic95_haut'],
               [dict(langue=lg, n_juges=pa[lg][4], dont_personne_ou_groupe=pa[lg][3], part=f"{pa[lg][0]:.3f}", ic95_bas=f"{pa[lg][1]:.3f}", ic95_haut=f"{pa[lg][2]:.3f}") for lg in pa])
    prt = []
    def groupe(nom, ids):
        for lg in ('fr', 'en', 'deux'):
            I = [i for i in ids if lg == 'deux' or T[i]['langue'] == lg]
            if not I: continue
            n = len(I); w = sum(poids[i] for i in I)
            def cnt(f): return sum(1 for i in I if f(par_texte[i]))
            def cw(f): return sum(poids[i] for i in I if f(par_texte[i]))
            lowb = cnt(lambda d: d['pg'] > 0); strict = cnt(lambda d: d['pg_strict'] > 0)
            upper = cnt(lambda d: d['pg'] > 0 or d['rares'] > 0)
            est = 0.0
            for i in I:
                d = par_texte[i]
                if d['pg'] > 0: est += 1
                else:
                    p = pa[T[i]['langue']][0]; est += 1 - (1 - p) ** d['rares']
            lo_, hi_ = wilson(lowb, n)
            def estim(pp):
                e = 0.0
                for i in I:
                    d = par_texte[i]
                    e += 1 if d['pg'] > 0 else 1 - (1 - pp[T[i]['langue']]) ** d['rares']
                return e / n
            est_bas = estim({l: pa[l][1] for l in pa}); est_haut = estim({l: pa[l][2] for l in pa})
            # « deux » : la part pondérée est la moyenne des deux parts pondérées par langue (les poids de FR et d'EN n'ont pas la même échelle)
            if lg == 'deux':
                pw = sum(sum(poids[i] for i in I if T[i]['langue'] == l and par_texte[i]['pg'] > 0) / sum(poids[i] for i in I if T[i]['langue'] == l)
                         for l in ('fr', 'en') if any(T[i]['langue'] == l for i in I)) / sum(1 for l in ('fr', 'en') if any(T[i]['langue'] == l for i in I))
            else:
                pw = cw(lambda d: d['pg'] > 0) / w
            prt.append(dict(ensemble=nom, langues=lg, n_textes=n, avec_P_G_typee=lowb, part_P_G_typee=f"{lowb/n:.4f}", ic95_bas=f"{lo_:.4f}", ic95_haut=f"{hi_:.4f}",
                            part_ponderee_P_G_typee=f"{pw:.4f}", part_variante_stricte=f"{strict/n:.4f}",
                            part_borne_haute_avec_noms_rares=f"{upper/n:.4f}", part_estimee_avec_audit=f"{est/n:.4f}", estimation_ic_bas=f"{est_bas:.4f}", estimation_ic_haut=f"{est_haut:.4f}"))
    groupe('tous', list(T))
    for src in ('joconde', 'cleveland', 'aic'): groupe(src, [i for i in T if T[i]['source'] == src])
    for s in ('longue', 'courte'): groupe('strate_' + s, [i for i in T if T[i]['strate'] == s])
    ecrire_tsv(os.path.join(sortie, 'parts_textes_personnes.tsv'), list(prt[0].keys()), prt)
    print(open(os.path.join(sortie, 'comparaison_synthese.tsv')).read())
    print(open(os.path.join(sortie, 'parts_textes_personnes.tsv')).read())

if __name__ == '__main__':
    main()
