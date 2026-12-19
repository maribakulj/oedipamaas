#!/usr/bin/env python3
"""Fragments Markdown des tableaux de RESULTATS.md, générés depuis les TSV (aucun chiffre recopié à la main).
Usage : python3 -I generer_tableaux.py SORTIE_DIR   (SORTIE_DIR contient lecture/, freq/, classement/, defauts/, hyp/ ; écrit tableaux/*.md)"""
import sys, os, json, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from commun_mesure import *

def md(cols, rows, titres=None):
    t = titres or cols
    out = ['| ' + ' | '.join(t) + ' |', '|' + '|'.join('---' for _ in cols) + '|']
    for r in rows: out.append('| ' + ' | '.join(str(r[c]).replace('|', '\\|') for c in cols) + ' |')
    return '\n'.join(out) + '\n'

def pc(x, n=1): return f"{100*float(x):.{n}f} %" if x not in ('', None) else ''

def main():
    S = sys.argv[1]; T = os.path.join(S, 'tableaux'); os.makedirs(T, exist_ok=True)
    def ecrire(nom, txt): open(os.path.join(T, nom + '.md'), 'w', encoding='utf-8').write(txt)
    R = json.load(open(os.path.join(S, 'freq', 'resume_lecture.json'), encoding='utf-8'))
    lig = [dict(m='textes lus (fr / en)', v=f"{R['textes_lus_ok']['fr']} / {R['textes_lus_ok']['en']} sur {R['textes']['fr']} / {R['textes']['en']}"),
           dict(m='textes en échec (compte, part)', v=f"{R['textes_en_echec']} ({100*R['part_echec']:.2f} %)"),
           dict(m='lectures reprises texte par texte après échec d\'un lot (repli visible)', v=R['repli_unitaire']),
           dict(m='faits nom (fr / en)', v=f"{R['faits_nom_par_langue']['fr']} / {R['faits_nom_par_langue']['en']}"),
           dict(m='clés distinctes (fr / en)', v=f"{R['cles_distinctes']['fr']} / {R['cles_distinctes']['en']}"),
           dict(m='clés lues dans au moins 3 textes, à typer (fr / en)', v=f"{R['cles_au_moins_3_textes']['fr']} / {R['cles_au_moins_3_textes']['en']}"),
           dict(m='textes sans aucun nom lu (fr / en)', v=f"{R['textes_sans_aucun_nom']['fr']} / {R['textes_sans_aucun_nom']['en']}"),
           dict(m='taille effective de Kish des poids (fr / en), sur 2 000 chacun', v=f"{R['taille_effective_kish']['fr']:.0f} / {R['taille_effective_kish']['en']:.0f}")]
    ecrire('lecture', md(['m', 'v'], lig, ['mesure', 'valeur']))
    # classements
    C = lire_tsv(os.path.join(S, 'classement', 'classement_personnes_groupes.tsv'))
    def ligne_cl(r, rang):
        return dict(rang=rang, langue=r['langue'], cle=r['cle'] + (' (?)' if r['ambigu'] == 'oui' else ''), type=r['type'] + ('/' + r['sous_type'] if r['sous_type'] else ''), n=r['n_textes'],
                    brute=pc(r['part_brute']), ic=f"{pc(r['ic95_bas'])} – {pc(r['ic95_haut'])}", pond=pc(r['part_ponderee']), inst=r['n_institutions'], S=r['n_suff_requis'], hyp=r['hyp'], crit=r['critere'])
    cols = ['rang', 'langue', 'cle', 'type', 'n', 'brute', 'ic', 'pond', 'inst', 'S', 'hyp', 'crit']
    tit = ['rang', 'langue', 'clé', 'type', 'textes', 'part brute', 'IC 95 % (Wilson)', 'part pondérée', 'institutions', 'S', 'hyp', 'critère']
    for nom, lg, k in (('classement_deux', None, 48), ('classement_fr', 'fr', 30), ('classement_en', 'en', 30)):
        A = [r for r in C if r['critere'] == 'A' and (lg is None or r['langue'] == lg)]
        A.sort(key=lambda r: int(r['rang_A_deux'] if lg is None else r['rang_A_langue']))
        ecrire(nom, md(cols, [ligne_cl(r, i) for i, r in enumerate(A[:k], 1)], tit))
    # comparaison
    P = lire_tsv(os.path.join(S, 'classement', 'comparaison_48.tsv'))
    ecrire('comparaison_48', md(['rang_ancien', 'tier_ancien', 'langue', 'cle', 'cas_dev_ancien', 'n_textes_reel', 'rang_A_deux_nouveau', 'rang_freq_deux_nouveau', 'S_ancien', 'S_nouveau', 'hyp_ancien', 'hyp_nouveau', 'type_nouveau'], P,
                                ['rang 17/12', 'critère', 'langue', 'clé', 'cas /216', 'textes réels /2 000', 'rang A nouveau', 'rang fréquence nouveau', 'S 17/12', 'S nouveau', 'hyp 17/12', 'hyp nouveau', 'type (agent)']))
    ecrire('comparaison_synthese', md(['mesure', 'valeur'], lire_tsv(os.path.join(S, 'classement', 'comparaison_synthese.tsv'))))
    ecrire('entrees', md(['rang_nouveau', 'langue', 'cle', 'type', 'n_textes', 'n_suff_requis'], [r for r in lire_tsv(os.path.join(S, 'classement', 'top48_nouveau.tsv')) if r['statut'] == 'ENTRÉE'],
                         ['rang nouveau', 'langue', 'clé', 'type', 'textes', 'S']))
    ecrire('sorties', md(['langue', 'cle', 'rang_ancien', 'tier_ancien', 'n_textes_reel', 'n_suff_requis_nouveau', 'type_nouveau'], lire_tsv(os.path.join(S, 'classement', 'sorties_vs_17_12.tsv')),
                         ['langue', 'clé', 'rang 17/12', 'critère', 'textes réels', 'S nouveau', 'type nouveau']))
    ecrire('parts_textes', md(['ensemble', 'langues', 'n_textes', 'part_P_G_typee', 'ic95_bas', 'ic95_haut', 'part_ponderee_P_G_typee', 'part_variante_stricte', 'part_borne_haute_avec_noms_rares', 'part_estimee_avec_audit', 'estimation_ic_bas', 'estimation_ic_haut'],
                              [dict(r, **{k: pc(r[k]) for k in r if k.startswith(('part', 'ic95', 'estim'))}) for r in lire_tsv(os.path.join(S, 'classement', 'parts_textes_personnes.tsv'))],
                              ['ensemble', 'langues', 'textes', 'borne basse (clés typées)', 'IC bas', 'IC haut', 'pondérée', 'stricte (sans personne_ou_lieu)', 'borne haute (noms rares inclus)', 'estimation avec audit', 'estim. bas', 'estim. haut']))
    ecrire('audit', md(['langue', 'n_juges', 'dont_personne_ou_groupe', 'part', 'ic95_bas', 'ic95_haut'], lire_tsv(os.path.join(S, 'classement', 'audit_estimation.tsv'))))
    CV = lire_tsv(os.path.join(S, 'classement', 'couverture.tsv'))
    ecrire('couverture', md(['langues', 'k', 'ordre', 'cles_prises', 'occurrences_couvertes', 'occurrences_P_G_typees', 'part_occurrences_den_typee', 'part_occurrences_den_corrigee', 'part_ponderee_den_typee', 'part_textes'],
                            [dict(r, **{k: pc(r[k]) for k in ('part_occurrences_den_typee', 'part_occurrences_den_corrigee', 'part_ponderee_den_typee', 'part_textes')}) for r in CV],
                            ['langues', 'k', 'ordre des clés', 'clés prises', 'occurrences couvertes', 'occurrences P/G typées (dénominateur)', 'part (dénominateur typé)', 'part (dénominateur corrigé par l\'audit)', 'part pondérée (dén. typé)', 'part des textes touchés']))
    # défauts
    D = lire_tsv(os.path.join(S, 'defauts', 'defauts_resume.tsv'))
    for d in ('SN', 'D1a_trait_d_union', 'D1b_minuscule', 'D1c_particule_dans_le_nom_joint', 'D1c_paires_disjointes_of_de', 'D4_accent_non_plie', 'D3'):
        ecrire('defaut_' + d, md(['langue', 'mesure', 'valeur'], [r for r in D if r['defaut'] == d]))
    for nom, f in (('sans_notation_top30', 'sans_notation_top30.tsv'), ('sans_notation_top30_pg', 'sans_notation_top30_personnes_groupes.tsv')):
        X = lire_tsv(os.path.join(S, 'defauts', f))
        ecrire(nom, md(['langue', 'cle', 'n_textes', 'formes', 'type', 'variante_avec_notation'], X, ['langue', 'clé', 'textes', 'forme(s) lue(s)', 'type (agent)', 'variante avec notation']))
    ecrire('sans_notation_par_type', md(['type', 'langue', 'cles', 'cles_sans_notation', 'occurrences', 'occurrences_sans_notation', 'part_occurrences_sans_notation'], lire_tsv(os.path.join(S, 'defauts', 'sans_notation_par_type.tsv'))))
    for d in ('D1a_trait_d_union', 'D1b_minuscule', 'D4_accent_non_plie'):
        X = [r for r in lire_tsv(os.path.join(S, 'defauts', 'defauts_cles.tsv')) if r['defaut'] == d]
        ecrire('cles_' + d, md(['langue', 'cle', 'n_textes', 'n_notations', 'type', 'formes'], X[:15] if d != 'D1b_minuscule' else sorted(X, key=lambda r: -int(r['n_textes']))[:15]))
    X = [r for r in lire_tsv(os.path.join(S, 'defauts', 'defauts_cles.tsv')) if r['defaut'].startswith('D1b_manque') or r['defaut'] == 'D1c_paire_jointe_dans_iconclass']
    ecrire('manques_D1b_D1c', md(['defaut', 'langue', 'cle', 'n_textes', 'n_notations'], X[:20]))
    H = [r for r in lire_tsv(os.path.join(S, 'defauts', 'saintes_11HH_cles.tsv')) if int(r['n_textes']) > 0 and r['nom_propre_d_une_notation_11HH'] == 'oui']
    ecrire('saintes_11HH', md(['langue', 'cle', 'nom_propre_d_une_notation_11HH', 'n_textes', 'n_occurrences', 'n_notations_11HH_non_compilees', 'n_notations_compilees_avec_cette_cle', 'exemple_notation', 'type'], sorted(H, key=lambda r: (-int(r['n_textes']), r['langue']))[:25]))
    P2 = [r for r in lire_tsv(os.path.join(S, 'defauts', 'defauts_paires_of.tsv'))]
    ecrire('paires_of_exemples', md(['langue', 'gauche', 'separateur', 'droite', 'jointe_dans_iconclass', 'gauche_a_notation'], P2[:12]))
    print('tableaux écrits dans', T)

if __name__ == '__main__':
    main()
