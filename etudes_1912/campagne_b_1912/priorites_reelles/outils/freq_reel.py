#!/usr/bin/env python3
"""Étape 2 : fréquences réelles des clés de désignation et agrégation avec les mesures S, N d'Iconclass.

Usage : python3 -I freq_reel.py CORPUS_DIR LECTURE_DIR POIDS_DIR NOM_CLES.tsv SORTIE_DIR
Entrées : faits_nom.tsv et statuts.tsv (lire_corpus.py), poids.tsv (poids_tirage.py), nom_cles.tsv (extraire_nom_cles.py, base main).
Rejoue, sur le corpus réel, outils/frequences_banc.py + agreger_cles.py de la chaîne du 17/12 (sources/outils/) :
  - fréquence = nombre de TEXTES où le moteur lit au moins un nom de cette clé (frequences_banc.py comptait les textes par forme ; ici par clé) ;
    « cas_dev » (nombre de cas du banc) n'existe pas dans un corpus réel : le texte est l'unité, donc textes_reel remplace cas_dev ;
  - n_notations, n_suff_requis (S), n_nec_requis (N), n_individu, homonymes_iconclass : agrégation identique à agreger_cles.py ;
  - ajouts : part pondérée par les poids de tirage (poids_tirage.py), intervalle de Wilson 95 % de la part brute, nombre d'institutions,
    répartition par source et par strate, formes observées.
La mesure « hyp » (designation_supposee) vient de hyp_noyau.py (commande complète) et se joint dans classer_cles.py.
Aucun repli : un texte sans statut ou en échec n'entre pas dans les dénominateurs ; il est listé dans textes_en_echec.tsv.
Sorties : freq_reel.tsv (une ligne par (langue, clé)), nom_cles_agreg.tsv, textes_en_echec.tsv, resume_lecture.json, cles_a_typer.tsv.
"""
import sys, os, json, collections, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *

def main():
    corp, lec, poi, nomcles, sortie = sys.argv[1:6]
    os.makedirs(sortie, exist_ok=True)
    T = corpus(corp)
    st = {r['id']: r for r in lire_tsv(os.path.join(lec, 'statuts.tsv'))}
    echecs = [(i, T[i]['langue'], st.get(i, {}).get('statut', 'sans_statut'), st.get(i, {}).get('message', '')) for i in T
              if st.get(i, {}).get('statut') not in ('ok', 'repli_unitaire')]
    ecrire_tsv(os.path.join(sortie, 'textes_en_echec.tsv'), ['id', 'langue', 'statut', 'message'],
               [dict(id=a, langue=b, statut=c, message=d) for a, b, c, d in echecs])
    ok = {i for i in T if i not in {e[0] for e in echecs}}
    W = {r['id']: (float(r['poids']), float(r['poids_strate_seule'])) for r in lire_tsv(os.path.join(poi, 'poids.tsv'))}
    faits = lire_tsv(os.path.join(lec, 'faits_nom.tsv'))
    par_cle = collections.defaultdict(lambda: dict(textes=set(), occ=0, formes=collections.Counter()))
    for r in faits:
        if r['id'] not in ok: raise SystemExit(f"fait nom pour un texte en échec ou inconnu : {r['id']}")
        cle = unesc(r['cle']); forme = unesc(r['nom_brut'])
        d = par_cle[(r['langue'], cle)]
        d['textes'].add(r['id']); d['occ'] += 1; d['formes'][forme] += 1
    nb = {lg: sum(1 for i in ok if T[i]['langue'] == lg) for lg in ('fr', 'en')}
    sw = {lg: (sum(W[i][0] for i in ok if T[i]['langue'] == lg), sum(W[i][1] for i in ok if T[i]['langue'] == lg)) for lg in ('fr', 'en')}
    sw2 = {lg: sum(W[i][0] ** 2 for i in ok if T[i]['langue'] == lg) for lg in ('fr', 'en')}
    kish = {lg: sw[lg][0] ** 2 / sw2[lg] for lg in sw}
    # agrégation Iconclass (agreger_cles.py)
    ic = collections.defaultdict(lambda: {'N': set(), 'S': set(), 'Nec': set(), 'ind': set(), 'hom': set(), 'dom': collections.Counter()})
    for r in lire_tsv(nomcles):
        d = ic[(r['langue'], r['cle'])]; n = r['notation']
        if n not in d['N']: d['dom'][n[:3]] += 1
        d['N'].add(n)
        if r['condition'] == 'S' and r['requis'] == 'oui': d['S'].add(n)
        if r['condition'] == 'N' and r['requis'] == 'oui': d['Nec'].add(n)
        if r['type'] in ('individu', 'recit'):
            d['ind'].add(n)
            m = re.match(r"^[0-9A-Z]+\(([^)]+)\)", n)
            if m and '...' not in m.group(1): d['hom'].add(m.group(1))
    cles = set(ic) | set(par_cle)
    lignes = []; ag = []
    for k in sorted(cles):
        lg, cle = k
        d = ic.get(k)
        if d is None: d = {'N': set(), 'S': set(), 'Nec': set(), 'ind': set(), 'hom': set(), 'dom': collections.Counter()}
        p = par_cle.get(k)
        ag.append(dict(langue=lg, cle=cle, n_notations=len(d['N']), n_suff_requis=len(d['S']), n_nec_requis=len(d['Nec']), n_individu=len(d['ind']),
                       homonymes_iconclass='|'.join(sorted(d['hom']))[:400], domaines='|'.join(f"{a}:{b}" for a, b in d['dom'].most_common(6))))
        if p is None: continue
        ts = p['textes']; n = len(ts)
        lo, hi = wilson(n, nb[lg])
        src = collections.Counter(T[i]['source'] for i in ts); strt = collections.Counter(T[i]['strate'] for i in ts)
        inst = {T[i]['cle_institution'] for i in ts}
        w = sum(W[i][0] for i in ts); ws = sum(W[i][1] for i in ts)
        lignes.append(dict(langue=lg, cle=cle, n_textes=n, n_occurrences=p['occ'], part_brute=f"{n/nb[lg]:.6f}", ic95_bas=f"{lo:.6f}", ic95_haut=f"{hi:.6f}",
                           part_ponderee=f"{w/sw[lg][0]:.6f}", part_ponderee_strate_seule=f"{ws/sw[lg][1]:.6f}", n_institutions=len(inst),
                           sources='|'.join(f"{a}:{b}" for a, b in sorted(src.items())), strates='|'.join(f"{a}:{b}" for a, b in sorted(strt.items())),
                           formes='|'.join(f"{f} ({c})" for f, c in p['formes'].most_common(5)),
                           n_notations=len(d['N']), n_suff_requis=len(d['S']), n_nec_requis=len(d['Nec']), n_individu=len(d['ind']),
                           homonymes_iconclass='|'.join(sorted(d['hom']))[:200]))
    lignes.sort(key=lambda r: (r['langue'], -r['n_textes'], r['cle']))
    cols = ['langue', 'cle', 'n_textes', 'n_occurrences', 'part_brute', 'ic95_bas', 'ic95_haut', 'part_ponderee', 'part_ponderee_strate_seule', 'n_institutions',
            'sources', 'strates', 'formes', 'n_notations', 'n_suff_requis', 'n_nec_requis', 'n_individu', 'homonymes_iconclass']
    ecrire_tsv(os.path.join(sortie, 'freq_reel.tsv'), cols, lignes)
    ecrire_tsv(os.path.join(sortie, 'nom_cles_agreg.tsv'), ['langue', 'cle', 'n_notations', 'n_suff_requis', 'n_nec_requis', 'n_individu', 'homonymes_iconclass', 'domaines'], ag)
    # clés à typer : au moins 3 textes, avec contexte (premier texte, par ordre d'identifiant)
    ctx = {}
    for r in faits:
        k = (r['langue'], unesc(r['cle']))
        if len(par_cle[k]['textes']) >= 3 and k not in ctx or (k in ctx and r['id'] < ctx[k][0]):
            if len(par_cle[k]['textes']) >= 3: ctx[k] = (r['id'], int(r['debut']), int(r['fin']))
    a_typer = []
    for r in lignes:
        if r['n_textes'] < 3: continue
        k = (r['langue'], r['cle']); i, d, f = ctx[k]
        tx = texte_moteur(T[i])
        a_typer.append(dict(langue=r['langue'], cle=r['cle'], n_textes=r['n_textes'], n_institutions=r['n_institutions'], formes=r['formes'],
                            n_notations=r['n_notations'], contexte=tx[max(0, d - 35):f + 35].replace('\n', ' ')))
    ecrire_tsv(os.path.join(sortie, 'cles_a_typer.tsv'), ['langue', 'cle', 'n_textes', 'n_institutions', 'formes', 'n_notations', 'contexte'], a_typer)
    resume = dict(textes={lg: sum(1 for i in T if T[i]['langue'] == lg) for lg in nb}, textes_lus_ok=nb, textes_en_echec=len(echecs),
                  part_echec=len(echecs) / len(T), repli_unitaire=sum(1 for r in st.values() if r['statut'] == 'repli_unitaire'),
                  faits_nom=len(faits), faits_nom_par_langue={lg: sum(1 for r in faits if r['langue'] == lg) for lg in nb},
                  cles_distinctes={lg: sum(1 for k in par_cle if k[0] == lg) for lg in nb},
                  cles_au_moins_3_textes={lg: sum(1 for a in a_typer if a['langue'] == lg) for lg in nb},
                  somme_poids=sw, taille_effective_kish=kish,
                  textes_sans_aucun_nom={lg: sum(1 for i in ok if T[i]['langue'] == lg and not any(i in p['textes'] for p in [])) for lg in nb})
    # textes sans aucun nom
    avec = set(r['id'] for r in faits)
    resume['textes_sans_aucun_nom'] = {lg: sum(1 for i in ok if T[i]['langue'] == lg and i not in avec) for lg in nb}
    json.dump(resume, open(os.path.join(sortie, 'resume_lecture.json'), 'w'), indent=1, ensure_ascii=False)
    print(json.dumps(resume, indent=1, ensure_ascii=False))

if __name__ == '__main__':
    main()
