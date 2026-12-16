"""Écrit tableaux.md à partir des resultats_*.json (aucun calcul nouveau).
    python3 -I tableaux.py DOSSIER"""
import json, pathlib, sys

D = pathlib.Path(sys.argv[1])
q1 = json.load(open(D / 'resultats_q1.json', encoding='utf-8'))
q2 = json.load(open(D / 'resultats_q2.json', encoding='utf-8'))
q3 = json.load(open(D / 'resultats_q3.json', encoding='utf-8'))
q3c = json.load(open(D / 'resultats_q3_comptes_c4_c5.json', encoding='utf-8'))
q4 = json.load(open(D / 'resultats_q4.json', encoding='utf-8'))
q5 = json.load(open(D / 'resultats_q5.json', encoding='utf-8'))
M = []


def cell(r):
    return '%s (%s ; %s %%)' % (r['codes'], str(r['par_texte']).replace('.', ','), str(r['part_pct']).replace('.', ','))


def table_deux_langues(titre, champ, genre='positif', lignes=None):
    fr, en = q1['fr_' + genre][champ], q1['en_' + genre][champ]
    ks = []
    for r in fr + en:
        if r['valeur'] not in ks:
            ks.append(r['valeur'])
    if lignes:
        ks = [k for k in ks if k in lignes]
    f = {r['valeur']: r for r in fr}
    e = {r['valeur']: r for r in en}
    M.extend(['### ' + titre, '', '| valeur | fr : codes (par texte ; part) | en : codes (par texte ; part) |', '|---|---|---|'])
    for k in ks:
        M.append('| %s | %s | %s |' % (k, cell(f[k]) if k in f else '0', cell(e[k]) if k in e else '0'))
    M.append('')


M += ['# Tableaux (générés par tableaux.py à partir des resultats_*.json)', '',
      'Unité : codes conclus par c5 (statut conditionnel) sur les textes POSITIFS mesurés en entier (fr 99, en 100). Cellule : nombre de codes (somme) ; (moyenne par texte ; part des codes). '
      'Les textes négatifs et indéterminés sont dans les resultats_q*.json.', '']
M += ['## Q1. Décomposition des codes conclus', '']
for champ, titre in (('statut_requete', 'Statut de la requête'), ('nombre_atomes_requete', 'Nombre d\'atomes de la requête (suffisante)'),
                     ('requete_avec_disjonction', 'Disjonction dans la requête'), ('forme_requete', 'Forme de la requête'), ('sans_evenement', 'Événement dans la requête'),
                     ('atomes_presents', 'Atomes présents dans la requête (les 12 premiers par langue)'),
                     ('croisement_forme_x_statut', 'Forme × statut'), ('profondeur_notation_arbre', 'Profondeur de la notation (nombre d\'ancêtres dans l\'arbre d\'Iconclass)'),
                     ('conditions_appuyees_meilleure_preuve', 'Conditions appuyées dans la meilleure preuve (appuis lexicaux + autres)'),
                     ('categories_des_appuis_meilleure_preuve', 'Catégories des appuis lexicaux de la meilleure preuve (n nom, v verbe, a adjectif, r relation)'),
                     ('natures_meilleure_preuve', 'Natures d\'hypothèses de la meilleure preuve (H minimal)'),
                     ('hypotheses_par_conclusion_H_min_des_preuves_emises', 'Nombre d\'hypothèses par conclusion (H minimal parmi les preuves émises ; reconstruit)'),
                     ('preuves_par_code', 'Nombre de preuves émises par code')):
    table_deux_langues(titre, champ)
M += ['### Codes ayant au moins une preuve portant une hypothèse de la nature', '', '| nature | fr | en |', '|---|---|---|']
for k in sorted(set(q1['fr_positif']['codes_avec_au_moins_une_preuve_de_nature']) | set(q1['en_positif']['codes_avec_au_moins_une_preuve_de_nature'])):
    f, e = q1['fr_positif']['codes_avec_au_moins_une_preuve_de_nature'][k], q1['en_positif']['codes_avec_au_moins_une_preuve_de_nature'][k]
    M.append('| %s | %s | %s |' % (k, cell(f), cell(e)))
M += ['', '### H (hypothèses) sur les codes : statistiques', '', '| | fr | en |', '|---|---|---|']
for nom, ch in (('H min des preuves émises', 'H_min_stats_sur_les_codes'), ('H min, variante optimiste (meilleur sens par appui)', 'H_opt_stats_sur_les_codes')):
    M.append('| %s | %s | %s |' % (nom, q1['fr_positif'][ch], q1['en_positif'][ch]))
M.append('')

M += ['## Q2. Mot du texte ou inclusion hypothétique ; concepts les plus fréquents', '']
M += ['### Classe de chaque code (une preuve la meilleure : mot = type > sens direct > inclusion)', '', '| classe | fr positifs | en positifs | fr négatifs | fr indét. |', '|---|---|---|---|---|']
for i, r in enumerate(q2['fr_positif']['classe_du_code']):
    M.append('| %s | %s | %s | %s | %s |' % (r['valeur'], cell(r), cell(q2['en_positif']['classe_du_code'][i]), cell(q2['fr_negatif']['classe_du_code'][i]), cell(q2['fr_indetermine']['classe_du_code'][i])))
M += ['', '### Codes à inclusion hypothétique : nombre minimal de pas (inclusions) dans la chaîne la plus longue d\'une preuve, la preuve la plus courte', '',
      '| pas | fr | en |', '|---|---|---|']
for i, r in enumerate(q2['fr_positif']['inclusion_hypothetique_nb_pas_min_sur_les_preuves']):
    M.append('| %s | %s | %s |' % (r['valeur'], cell(r), cell(q2['en_positif']['inclusion_hypothetique_nb_pas_min_sur_les_preuves'][i])))
M += ['', '### La multiplication par texte positif (moyenne ; médiane)', '', '| étape | fr | en |', '|---|---|---|']
mf, me = q2['multiplication_fr_positif'], q2['multiplication_en_positif']
for k in ('mots', 'sens_par_mot', 'couples_mot_sens', 'noeuds_cibles_par_couple_mot_sens', 'triplets_mot_sens_noeud_cible', 'noeuds_cibles', 'types', 'codes_par_type', 'codes'):
    M.append('| %s | %s ; %s | %s ; %s |' % (k, mf[k]['moy'], mf[k]['med'], me[k]['moy'], me[k]['med']))
M.append('| part des codes dont une preuve emploie un type présent dans au moins N requêtes de l\'index (N = 500 / 100 / 20) | %s | %s |' % (
    mf['part_des_codes_dont_une_preuve_emploie_un_type_present_dans_au_moins_N_requetes_de_l_index'], me['part_des_codes_dont_une_preuve_emploie_un_type_present_dans_au_moins_N_requetes_de_l_index']))
for l in ('fr', 'en'):
    f = q2['fan_out_%s_positif' % l]
    M.append('| %s : part des codes touchant les 10 / 20 / 50 couples (mot, type) les plus productifs du texte | %s | |' % (l, f['part_des_codes_touchant_les_n_couples_mot_type_les_plus_productifs_moyenne']))
M.append('')
for l in ('fr', 'en'):
    for nom, titre in (('type_de_la_requete_T', 'types T de la requête'), ('mot_du_texte_W', 'mots W du texte'), ('couple_mot_type', 'couples mot → type'),
                       ('sens_temoin_s0', 'sens témoins s0 (nœud WordNet)'), ('noeuds_de_chaine_hors_sens_de_depart', 'nœuds des chaînes d\'inclusion hypothétique, hors sens de départ'),
                       ('noeuds_intermediaires_de_chaine', 'nœuds intermédiaires des chaînes (ni départ ni arrivée)')):
        M += ['### Top 30 %s : %s, textes positifs' % (titre, l), '', '| rang | concept | codes (somme) | par texte | part des codes %s |' % ('| requêtes de l\'index contenant T' if nom == 'type_de_la_requete_T' else ''),
              '|---|---|---|---|---|' + ('---|' if nom == 'type_de_la_requete_T' else '')]
        for i, r in enumerate(q2['top30_%s' % l][nom], 1):
            M.append('| %d | %s | %s | %s | %s %% |%s' % (i, r['concept'], r['codes'], r['par_texte'], r['part_des_codes_pct'],
                                                        (' %s |' % r['requetes_de_l_index_contenant_T']) if nom == 'type_de_la_requete_T' else ''))
        M.append('')
M += ['### L\'index', '', json.dumps(q2['index'], ensure_ascii=False), '']

M += ['## Q3. Branches, lignées, feuilles', '']
for l in ('fr', 'en'):
    r = q3['%s_positif' % l]
    M += ['### Premier chiffre (%s, positifs) : part des codes c5 contre part des requêtes compilées de l\'index (enrichissement = rapport)' % l, '', '| chiffre | codes par texte | part des codes | part de l\'index | enrichissement |', '|---|---|---|---|---|']
    for x in r['premier_chiffre']:
        M.append('| %s | %s | %s %% | %s %% | %s |' % (x['valeur'], x['par_texte'], x['part_pct'], x['part_index_pct'], x['enrichissement']))
    M += ['', '### Deux premiers caractères (%s, positifs, les 15 premiers)' % l, '', '| préfixe | codes par texte | part des codes | part de l\'index | enrichissement |', '|---|---|---|---|---|']
    for x in r['deux_premiers_caracteres_top15']:
        M.append('| %s | %s | %s %% | %s %% | %s |' % (x['valeur'], x['par_texte'], x['part_pct'], x['part_index_pct'], x['enrichissement']))
    M += ['', 'Concentration : %s' % r['concentration_deux_premiers_caracteres'], '']
M += ['### Lignées et feuilles (positifs)', '', '| | fr | en |', '|---|---|---|']
for nom, f in (('codes feuilles (aucun descendant conclu dans le texte)', lambda r: '%s (%s %%) ; par texte %s' % (r['feuilles']['codes_feuilles'], r['feuilles']['part_pct'], r['feuilles']['feuilles_par_texte'])),
               ('codes ayant un ancêtre conclu dans le texte', lambda r: '%s (%s %%)' % (r['codes_avec_un_ancetre_conclu_dans_le_meme_texte']['codes'], r['codes_avec_un_ancetre_conclu_dans_le_meme_texte']['part_pct'])),
               ('racines (sans ancêtre conclu) par texte', lambda r: r['racines_par_texte']), ('codes par racine', lambda r: r['codes_par_racine_moyenne']),
               ('plus longue lignée conclue par texte (nombre de codes)', lambda r: r['plus_longue_lignee_conclue_par_texte'])):
    M.append('| %s | %s | %s |' % (nom, f(q3['fr_positif']), f(q3['en_positif'])))
M += ['', '### Sous-ensembles liés à c4 (positifs)', '', '| sous-ensemble | fr | en |', '|---|---|---|']
for s in ('hors_vocabulaire_K4', 'avec_inclusion_obligatoire'):
    f, e = q3['fr_positif']['sous_ensemble_' + s], q3['en_positif']['sous_ensemble_' + s]
    M.append('| %s | %s (par texte %s ; %s %%) | %s (par texte %s ; %s %%) |' % (s, f['codes'], f['par_texte'], f['part_pct'], e['codes'], e['par_texte'], e['part_pct']))
M += ['', '### Faits de K : K de c4 (vertical) contre K de c5 (Iconclass)', '', json.dumps(q3['K_faits'], ensure_ascii=False), '',
      '### Comptes c4 / c5 par texte appariés', '', '| groupe | textes | c5 moy | c4 moy | rapport | c5 − c4 (moy / méd / max) | textes c5 < c4 | c5 dans le vocabulaire K4 (moy) | textes où c4 dépasse cette borne |', '|---|---|---|---|---|---|---|---|---|']
for k, v in q3c.items():
    M.append('| %s | %s | %s | %s | %s | %s / %s / %s | %s | %s | %s |' % (k, v['textes_appaires'], v['c5_moyenne'], v['c4_moyenne'], v['rapport_c5_sur_c4_moyen'], v['c5_moins_c4_stats']['moy'],
                                                                      v['c5_moins_c4_stats']['med'], v['c5_moins_c4_stats']['max'], v['textes_ou_c5_inferieur_a_c4'],
                                                                      v['codes_c5_dans_le_vocabulaire_K4_moyenne'], v['textes_ou_c4_depasse_cette_borne']))
M.append('')

M += ['## Q4. Textes négatifs et indéterminés', '']
for l in ('fr', 'en'):
    r = q4[l]
    M += ['### %s' % l, '', json.dumps({k: v for k, v in r.items()}, ensure_ascii=False, indent=1), '']

M += ['## Q5. Simulations de présentation (aucune n\'est choisie)', '', 'Codes par texte : moy / méd / p90 / max ; entre crochets le nombre de textes sans aucun code ; « visée » : notation visée conclue / sans filtre. '
      'Les règles : ' + ' ; '.join('%s = %s' % (k, v) for k, v in q5['regles'].items()), '']
for g in ('positif', 'negatif', 'indetermine'):
    M += ['### Textes %ss' % g, '', '| règle | fr codes par texte | fr visée | en codes par texte | en visée |', '|---|---|---|---|---|']
    for code in q5['regles']:
        f, e = q5['resultats']['fr_%s_%s' % (g, code)], q5['resultats']['en_%s_%s' % (g, code)]
        sf, se = f['codes_par_texte'], e['codes_par_texte']
        M.append('| %s | %s / %s / %s / %s [%s/%s] | %s/%s | %s / %s / %s / %s [%s/%s] | %s/%s |' % (
            code, sf['moy'], sf['med'], sf['p90'], sf['max'], f['textes_sans_aucun_code'], f['textes'], f['visee_conclue'], f['visee_conclue_sans_filtre'],
            se['moy'], se['med'], se['p90'], se['max'], e['textes_sans_aucun_code'], e['textes'], e['visee_conclue'], e['visee_conclue_sans_filtre']))
    M.append('')
M += ['### Recoupement de la notation visée conclue (positifs) avec les fiches conclues par c4', '', json.dumps(q5['recoupement_visee_positifs_avec_c4'], ensure_ascii=False), '']
(D / 'tableaux.md').write_text('\n'.join(M) + '\n', encoding='utf-8')
print('ok')
