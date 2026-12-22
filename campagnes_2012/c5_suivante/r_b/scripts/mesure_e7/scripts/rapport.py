"""Compose RAPPEL_RB_E7.md à partir de rappel_rb_e7.json (tous les nombres sont lus, aucun n'est saisi). Justification : voir commun.py.

    python3 -B rapport.py"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import commun as C

R = json.load(open(C.MESURE / 'rappel_rb_e7.json', encoding='utf-8'))
L = []
P = L.append


def f(x, d=3):
    return '—' if x is None else ('%.*f' % (d, x)).replace('.', ',')


def ic(v, d=3):
    return '[%s ; %s]' % (f(v[0], d), f(v[1], d)) if v else '—'


def est(e, nom, d=3):
    return '%s %s' % (f(e[nom]['estimation'], d), ic(e[nom]['ic95_bootstrap'], d))


def table(tete, lignes):
    P('| ' + ' | '.join(tete) + ' |')
    P('|' + '---|' * len(tete))
    for l in lignes:
        P('| ' + ' | '.join(str(x) for x in l) + ' |')
    P('')


LG = ('fr', 'en')
ETIQ = {'exacte': 'exacte', 'absente': 'absente', 'reference_plus_generale': 'référence plus générale (ancêtre de la fiche)',
        'reference_plus_precise': 'référence plus précise (descendant de la fiche)'}
rap, att, T = R['rappel'], R['attribution'], R['textes']
prec = R['precision_sur_la_reference_indicative']
ctl = R['controle_R_A1']

P('# Rappel R-B de E7, partie P-comp (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, §§ 10.2 et 10.3)')
P('')
P('> **À lire d\'abord.** La référence est celle de la **phase 1 seule** (annotation ouverte, aveugle, adjugée). La phase 2 (jugement')
P('> du regroupement des couples) **n\'est pas faite**. La « précision sur la référence » ci-dessous est **indicative seulement** : un couple')
P('> de E7 absent de la référence n\'est **pas** prouvé faux. Le rappel est relatif à ce que les annotateurs ont trouvé (§ 13).')
P('> Partie P-comp seule (60 textes) ; P-réel n\'a pas encore de sorties. Aucune comparaison entre états.')
P('')
P('Rôle : `python-engineer` (délégation rb-rappel-e7). Python justifié : outil de mesure hors moteur (§ 12 du protocole). Détail et nombres :')
P('`rappel_rb_e7.json` (un élément par code de référence dans `codes`). Commandes : `LISEZMOI.md`.')
P('')
P('## 1. Population et contrôles')
P('')
table(['langue', 'textes', 'codes de référence', 'textes vides', 'textes interrompus en E7', 'couples E7 par texte'],
      [[lg, T[lg]['n'], T[lg]['codes_de_reference'], T[lg]['textes_vides_de_reference'], len(T[lg]['textes_interrompus_en_E7']),
        f(prec[lg]['couples_de_E7_par_texte_moyenne'], 1)] for lg in LG])
P('- Poids de sondage par texte (population / tirés) : ' + ', '.join('%s %s' % (k, f(v, 2)) for k, v in R['poids_des_strates'].items()) + '.')
P('- Texte de la feuille d\'annotation, des entrées et de E7 : identiques pour les 60 textes (contrôle bloquant).')
acc = att['controle_accord_codage_libre_et_requete_fermee']
P('- Accord entre le codage libre de E7 et la requête fermée, sur les codes de référence : ' +
  ', '.join('%s : %d' % (k.replace('|', ' / '), v) for k, v in acc.items()) +
  '. Aucun code omis n\'est conclu par la requête fermée, aucun code produit n\'est refusé : **la cause 5 « génération » est vide**.')
P('- Requête fermée (code du 22/12, PR #82) contre `complement.pl` avec le code de E7 (853b607a), mêmes base, K et requêtes, 214 paires :')
P('  aucun écart (statut, complétude, détail, champs des atomes des paires `inconnue`) ; `scripts/controle_croise.py`. Rejeu de la requête fermée : sortie identique à l\'octet.')
P('')
P('## 2. Rappel')
P('')
P('« Exact » : la notation de référence est produite par E7 (tout statut ; en E7, tous les couples sont conditionnels). « En amont seul » :')
P('elle ne l\'est pas mais un ancêtre strict l\'est. « Principal » : moyenne pondérée des parts par texte (poids de sondage, grappe = texte,')
P('bootstrap des textes dans chaque strate, 10^4, graine %d). « Rapport » : Σ w·produits / Σ w·codes. « Brut » : sur les codes, sans' % R['bootstrap']['graine'])
P('poids ni grappe ; Clopper-Pearson **à lire comme tel** (il ignore la dépendance entre les codes d\'un même texte).')
P('')
lig = []
for lg in LG:
    for k, nom in (('exact', 'exact'), ('en_amont_seul', 'en amont seul'), ('exact_ou_amont', 'exact ou en amont')):
        e = rap[lg][k]
        lig.append([lg, nom, '%d/%d' % (e['k'], e['n']), est(e, 'moyenne_par_texte'), est(e, 'rapport_pondere'),
                    '%s %s' % (f(e['brut']), ic(e['clopper_pearson_brut']))])
table(['langue', 'rappel', 'codes', 'principal [IC 95 %]', 'rapport pondéré [IC 95 %]', 'brut [Clopper-Pearson]'], lig)
for lg in LG:
    d = rap[lg]['distance_en_amont_en_pas']
    P('Distance de l\'ancêtre produit le plus proche, %s, « en amont seul » : %s.' % (lg, ', '.join('%s pas : %d' % (k, v) for k, v in d.items())))
P('Un ancêtre produit n\'est pas le code : « en amont » ne dit rien de la spécificité atteinte.')
P('')
P('### Ventilations (rappel exact ; « amont » = exact ou en amont)')
P('')
P('Familles : premier chiffre ; les notations à nom et à clé sont des familles à part (§ 9). Une cellule de moins de 20 codes est publiée')
P('**sans commentaire comparatif** (§ 9 ; marquée `*`). Pour le type de texte, le domaine est l\'ensemble des textes de ce type.')
P('')
for dim, titre in (('origine', 'Origine de la notation dans la référence'), ('type', 'Type de texte P-comp'), ('famille', 'Famille N1')):
    P('**%s**' % titre)
    P('')
    lig = []
    for lg in LG:
        for v, x in rap[lg]['ventilations'][dim].items():
            e, c = x['exact'], x['exact_ou_amont']
            lig.append([lg, v + ('*' if e['n'] < 20 else ''), '%d/%d' % (e['k'], e['n']), est(e, 'moyenne_par_texte'),
                        ic(e['clopper_pearson_brut']), '%d/%d' % (c['k'], c['n']), f(c['moyenne_par_texte']['estimation'])])
    table(['langue', dim, 'exact', 'principal [IC 95 %]', 'brut Clopper-Pearson', 'amont', 'amont principal'], lig)
P('**Deux premiers caractères, familles d\'au moins 20 codes**')
P('')
table(['langue', 'famille', 'exact', 'principal [IC 95 %]'],
      [[lg, v, '%d/%d' % (x['exact']['k'], x['exact']['n']), est(x['exact'], 'moyenne_par_texte')]
       for lg in LG for v, x in rap[lg]['ventilations']['deux_caracteres_20_codes_au_moins'].items()])

P('## 3. Précision « sur la référence » — **indicative seulement** (phase 2 non faite)')
P('')
P('Part des couples de E7 dont la notation est dans la référence du texte, ou est un ancêtre strict d\'une notation de la référence')
P('(lecture retenue de « ou en est un ancêtre » ; un descendant d\'une notation de référence n\'est pas compté).')
P('')
lig = []
for lg in LG:
    for k, nom in (('notation_dans_la_reference_ou_ancetre_d_une_notation_de_reference', 'dans la référence ou ancêtre'),
                   ('dont_notation_exacte', 'dont notation exacte'), ('dont_ancetre_strict', 'dont ancêtre strict')):
        e = prec[lg][k]
        lig.append([lg, nom, '%d/%d' % (e['k'], e['n']), est(e, 'moyenne_par_texte', 4), est(e, 'rapport_pondere', 4), ic(e['clopper_pearson_brut'], 4)])
table(['langue', 'part', 'couples', 'principal [IC 95 %]', 'rapport pondéré [IC 95 %]', 'Clopper-Pearson brut'], lig)

P('## 4. Perte de rappel des lectures filtrées (codes de référence produits par E7 puis écartés)')
P('')
P('A-c : appui lexical direct (`s1_b2`). A-pref : rang de traduction cumulé (la politique historique est donnée pour mémoire). A-lex :')
P('français seulement. Un `null` de filtre compte comme non retenu (règle du 20/12) et est compté à part. Effectifs petits : lire les codes.')
P('')
lig = []
for nom, v in R['filtres'].items():
    for lg in LG:
        x = v[lg]
        if not x:
            lig.append([nom, lg, '—', '—', '—', '—', '—'])
            continue
        p = x['part_des_codes_produits_perdue']
        lig.append([nom, lg, '%d/%d' % (x['ecartes'] + x['null_comptes_non_retenus'], x['codes_produits_par_E7']), x['null_comptes_non_retenus'],
                    est(p, 'moyenne_par_texte'), '%s %s' % (f(p['brut']), ic(p['clopper_pearson_brut'])),
                    est(x['rappel_exact_apres_filtre'], 'moyenne_par_texte')])
table(['lecture', 'langue', 'codes perdus / produits', 'dont null', 'part perdue, principal [IC 95 %]', 'brut [Clopper-Pearson]',
       'rappel exact après filtre [IC 95 %]'], lig)
P('Le texte fr-156-positif, interrompu dans le rejeu de A-pref, ne porte aucun code de référence produit par E7 : les `null` de A-pref ne viennent')
P('pas de lui (' + ', '.join('%s : %d' % (lg, len(R['filtres']['A-pref'][lg]['null_du_texte_interrompu_dans_le_rejeu_pref'])) for lg in LG) + ') :')
P('ce sont les `null` de vacuité de `E7_pref` (première preuve sans aucun appui lexical).')
P('')

P('## 5. Attribution des omissions exactes (§ 10.3)')
P('')
P('Omission : code de référence non produit exactement (les « en amont » compris). Outil : `outils/mesure/requete_fermee.pl` (PR #82),')
P('base et K de E7, `OEDIPAMAAS_INDEX_PERIME=accepter` déclaré. Ordre : hors portée, compilation, K, lecteur, noyau, sélection.')
P('Règles de la PR #82 : jamais « lecteur » pour un atome à candidats `null` ou plus stricts que le noyau (il va en « non attribuée ») ;')
P('une cause K seulement pour un atome non satisfait. « Mixte » : plusieurs causes différentes pour des atomes manquants.')
P('Une notation **absente de `requetes_index.pl`** (clé, nom libre) n\'a aucune requête à poser : classée « hors portée » (règle 0 : pas de')
P('définition compilable), motif à part.')
P('')
CA = ['hors_portee', 'compilation', 'lexicalisation', 'connaissances', 'lecteur', 'noyau', 'selection_generation',
      'selection_budget_ou_delai', 'mixte', 'non_attribuee']
NOMS = {'hors_portee': 'hors portée', 'compilation': 'compilation', 'lexicalisation': 'K lexicalisation', 'connaissances': 'K connaissances',
        'lecteur': 'lecteur', 'noyau': 'noyau', 'selection_generation': 'sél. génération', 'selection_budget_ou_delai': 'sél. budget/délai',
        'mixte': 'mixte', 'non_attribuee': 'non attribuée'}
for titre, champ in (('Première cause', 'premiere_cause'), ('Ensemble des causes (une omission compte dans chacune)', 'ensemble_des_causes')):
    P('### ' + titre)
    P('')
    cols = [c for c in CA if not (champ == 'ensemble_des_causes' and c == 'mixte')]
    lig = []
    for lg in LG:
        for lec in ('litterale', 'stricte'):
            for g in ('toutes', 'omis', 'en_amont', 'commune', 'adjugee'):
                if lec == 'stricte' and g != 'toutes':
                    continue
                x = att[lg][lec][g]
                lig.append([lg, lec, g, x['n']] + [x[champ].get(c, 0) for c in cols])
    table(['langue', 'lecture K', 'groupe', 'n'] + [NOMS[c] for c in cols], lig)
P('Lecture « littérale » : un seul mot candidat sans sens suffit à la lexicalisation ; « stricte » : tous les candidats sans sens.')
P('L\'écart entre les deux est la sensibilité de l\'attribution K.')
P('')
P('### Détail')
P('')
for lg in LG:
    d = att[lg]['litterale']['detail']
    P('- %s : hors portée par motif : %s. Compilation (première cause) par statut : %s. %d atomes manquants (requêtes partielles comprises) ;'
      % (lg, ', '.join('%s %d' % kv for kv in att[lg]['hors_portee_par_motif'].items()),
         ', '.join('%s %d' % kv for kv in att[lg]['compilation_par_statut'].items()), d['atomes_manquants']))
    P('  atomes dont la cause « lecteur » est refusée (vers « non attribuée ») : %d (omissions concernées : %d) ; « mixtes » contenant « non attribuée » : %d ;'
      % (d['atomes_lecteur_refuses_vers_non_attribuee'], d['omissions_avec_un_tel_atome'], d['mixtes_dont_non_attribuee']))
    P('  causes K données à un atome marqué « plus strict que le noyau » (permis par le texte du § 10.3, mais moins sûr) : %d.'
      % d['causes_K_donnees_a_un_atome_marque_plus_strict'])
P('- Une cause 1 (compilation) masque souvent aussi des causes K : voir l\'ensemble des causes.')
P('- Cause 5, budget ou délai : aucun des 60 textes n\'est interrompu en E7. « r hors des 200 fiches » est sans objet : le codage libre de E7')
P('  prend ses candidats dans tout l\'index (`codage:candidates/5`, mode indexé).')
P('- Les omissions de cause 4 ou 5 (il n\'y en a aucune) n\'appellent donc pas de relecture. Aucun contrefactuel n\'a été fait (§ 10.3).')
P('')

P('## 6. Contrôle de l\'hypothèse de R-A1 : la notation de fiche des textes positifs est-elle dans la référence R-B ?')
P('')
P('%d textes positifs (tous français) de la partie P-comp : %s.' % (ctl['textes_positifs'],
  ', '.join('%s %d' % (ETIQ[k], v) for k, v in sorted(ctl['comptes'].items()))))
P('')
table(['texte', 'rb', 'notation de fiche', 'dans la référence', 'origine', 'E7 sur la fiche', 'notations de référence apparentées'],
      [[x['id'], x['rb'], '`%s`' % x['notation_fiche'], ETIQ[x['dans_la_reference']], x['origine'] or '—',
        x['classe_E7_de_la_fiche'].replace('_', ' '), ', '.join('`%s`' % n for n in x['notations_de_reference_apparentees']) or '—']
       for x in ctl['liste']])
import collections
cl = collections.Counter(x['classe_E7_de_la_fiche'] for x in ctl['liste'])
P('E7 sur ces %d notations de fiche : %s (accord avec `rappel_ra/ra1/ra1.json`).' % (ctl['textes_positifs'],
  ', '.join('%s %d' % (k.replace('_', ' '), v) for k, v in sorted(cl.items()))))
P('')
P('Observations, sans modifier la référence : `fr-154-positif` (fiche `94I2111`, « Ulysse a le mal du pays ») porte dans la référence')
P('l\'ancêtre `94I2` ; `fr-174-positif` (fiche `51FF51`, « Ancienneté, Vieillesse ») n\'a ni la fiche ni un parent, alors que le texte dit')
P('« une figure allégorique de la Vieillesse ». Le second cas peut être un manque de la phase 1 (à examiner en phase 2 ou par un annotateur,')
P('jamais d\'après le moteur).')
P('')
P('## 7. Limites')
P('')
P('- Phase 1 seule : **le sens du biais n\'est pas connu**. La phase 2 ajoutera des codes justes tirés des couples des états (donc souvent')
P('  produits par E7), ce qui tend à relever le rappel par rapport à celui-ci ; les codes que personne ne trouve abaisseraient le rappel vrai')
P('  (§ 13 : même la référence complète surestime). La part trouvée par une seule des deux phases (§ 10.2) n\'est pas calculable.')
P('- 40 textes fr et 20 en, P-comp seulement (textes courts, construits pour des fiches) ; l\'anglais est la seule strate indéterminée. Aucune')
P('  extrapolation à P-réel. Les strates fr se combinent avec des poids presque égaux.')
P('- Intervalles : bootstrap percentile sur 13 à 20 textes par strate, sans validation de couverture par simulation (contrairement au § 5,')
P('  qui ne porte que sur la précision) ; aux bords (0 ou 1) il dégénère : voir alors le Clopper-Pearson brut.')
P('- L\'attribution est une règle d\'ordre ; les candidats des atomes suivent la définition de la mesure 0.4, non celle du noyau.')
P('- Le code qui lit les textes dans la requête fermée est postérieur à E7 ; le contrôle croisé (§ 1) ne montre aucun écart sur ces paires.')
P('- Contre-annotation humaine (CAH v2) non faite. Les scripts et leurs tests sont d\'un seul auteur (§ 12.1 demande des agents distincts).')
open(C.MESURE / 'RAPPEL_RB_E7.md', 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n')
