#!/usr/bin/env python3
"""Estimation de la charge de relecture (heures) : familles.tsv x hypotheses_charge.tsv. Déterministe ; aucune mesure réelle.
Usage : python3 -I charge.py FAMILLES.tsv HYPOTHESES.tsv CLES_PRIORITAIRES.tsv SORTIE.tsv
Modèle (par famille f, scénario s = bas|central|haut ; les trois bornes sont prises ensemble : un scénario « bas » est optimiste partout) :
  T_f = ( t_ouverture + n_src_f * t_source + n_cand_f * t_candidat(nature) + n_cles_f * t_fiche + t_cloture ) * (1 + majoration)
Dispositifs :
  R1  un relecteur seul             : sum T_f + cout_fixe
  R2  relecteur + second lecteur    : R1 + part_R2 * sum T_f * rapport + cout_fixe_second
  R3  deux relecteurs indépendants  : 2 * sum T_f + 2 * cout_fixe(1 par relecteur) + discussion
Lots : les n premières familles par ordre de priorité (rang minimal de leurs clés dans CLES_PRIORITAIRES.tsv).
"""
import csv, sys
fam = list(csv.DictReader(open(sys.argv[1], encoding='utf-8'), delimiter='\t'))
rang = {}
for r in csv.DictReader(open(sys.argv[3], encoding='utf-8'), delimiter='\t'):
    rang[r['famille']] = min(rang.get(r['famille'], 10**9), int(r['rang']))
fam.sort(key=lambda f: rang[f['famille']])
hp = {r['parametre']: {s: float(r[s]) for s in ('bas', 'central', 'haut')} for r in csv.DictReader(open(sys.argv[2], encoding='utf-8'), delimiter='\t')}
def T(f, s):
    nc = {'bas': 'n_cand_bas', 'central': 'n_cand_central', 'haut': 'n_cand_haut'}[s]
    ns = {'bas': 'n_src_bas', 'central': 'n_src_central', 'haut': 'n_src_haut'}[s]
    tc = hp['t_candidat_groupe' if f['nature'] == 'groupe' else 't_candidat_personne'][s]
    ncl = len(f['cles'].replace(' fr:', '|fr:').replace(' en:', '|en:').split('|'))
    mn = hp['t_ouverture_famille'][s] + int(f[ns]) * hp['t_source'][s] + int(f[nc]) * tc + ncl * hp['t_fiche_par_cle'][s] + hp['t_cloture_famille'][s]
    return mn * (1 + hp['majoration'][s]) / 60.0
def totaux(fs, s):
    t = sum(T(f, s) for f in fs); n = len(fs)
    r1 = t + hp['cout_fixe_relecteur'][s]
    r2 = r1 + hp['part_second_lecteur_R2'][s] * t * hp['rapport_temps_second_lecteur'][s] + hp['cout_fixe_second_lecteur'][s]
    disc = n * hp['discussion_par_famille_R3'][s] * 2 / 60.0 * (1 + hp['majoration'][s])
    r3 = 2 * t + 2 * hp['cout_fixe_relecteur'][s] + disc
    return t, r1, r2, r3
with open(sys.argv[4], 'w', encoding='utf-8') as g:
    g.write("# ordre : " + ' '.join(f['famille'] for f in fam) + "\n")
    g.write("lot\tfamilles\tcles\tn_cand_central\tscenario\tconstruction_h\tR1_h\tR2_h\tR3_h\n")
    for nom, fs in (('lot1_8_familles', fam[:8]), ('lot2_20_familles', fam[:20]), ('complet_29_familles', fam)):
        ncles = sum(len(f['cles'].replace(' fr:', '|fr:').replace(' en:', '|en:').split('|')) for f in fs)
        ncand = sum(int(f['n_cand_central']) for f in fs)
        for s in ('bas', 'central', 'haut'):
            t, r1, r2, r3 = totaux(fs, s)
            g.write(f"{nom}\t{len(fs)}\t{ncles}\t{ncand}\t{s}\t{t:.1f}\t{r1:.1f}\t{r2:.1f}\t{r3:.1f}\n")
print(open(sys.argv[4], encoding='utf-8').read())
