#!/usr/bin/env python3
"""Précision du codage libre de la commande E11 sur P-comp : estimation à partir de l'échantillon stratifié tiré et jugé.

    python3 -I -B estimer_precision_e11.py [--sortie DIR]

Spécification : docs/mesures/PROTOCOLE_C5_SUIVANTE_RAPPEL.md (projet 0.3), § 5 (estimateur et intervalles), § 8 (contrôles bloquants applicables),
§ 9 (langue) ; contrat de délégation pour le coût, la ventilation S1/S2 et la contre-annotation. Aucun jugement n'est fait ni modifié ici.
Les estimateurs et intervalles sont ceux de mesure_v2/scripts/mesurer_v2.py, importés (adaptateur_mesurer_v2.py) : aucun n'est recopié.

Python justifié (docs/ARCHITECTURE_LANGAGES.md § 5 ; protocole § 12, point 1) : outil de mesure indépendant du moteur, demandé par le contrat.
Sorties (déterministes, sans horodatage) : resultats.json, RESULTATS_PRECISION_E11.md, SHA256SUMS. Une donnée incohérente arrête (code 1) ; un
contrôle du § 8 en échec donne le code 2 et "publiable": false. Agrégats seulement : aucun texte, aucun couple, aucun identifiant de tirage.
"""
import argparse
import collections
import glob
import importlib.util
import json
import pathlib
import statistics
import sys

sys.dont_write_bytecode = True
ICI = pathlib.Path(__file__).resolve().parent
MESURE = ICI.parent
PRECISION = MESURE.parent
C5 = PRECISION.parent
MV = C5 / 'mesure_v2' / 'scripts' / 'mesurer_v2.py'
E11 = C5 / 'etats' / 'E11'
GRAINE_BOOTSTRAP = 20261223     # graine du tirage E11, reprise pour le bootstrap par texte
TIRAGES_BOOTSTRAP = 10000
ATTENDU = {'fr': 1450, 'en': 1068}              # critère d'acceptation du contrat
CONTRE_ATTENDU = {'fr': 218, 'en': 160}
TEXTES_ATTENDUS = {'fr': 295, 'en': 100}
MODALITES = ('juste', 'fausse', 'indecidable')
DOMAINES_LANGUE = (('fr', ('fr',)), ('en', ('en',)), ('ensemble', ('fr', 'en')))
PROVENANCE = 'annotation par agents à l\'aveugle, adjugée ; jugement de modèle, sans validation humaine'


def _module(nom):
    spec = importlib.util.spec_from_file_location(nom, ICI / (nom + '.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


AD = _module('adaptateur_mesurer_v2')
mv = AD.charger_mesurer_v2(MV)


def strate_S(strate):
    """Attribut S1/S2 porté par le nom de la strate (strates du 19/12) ; 'hors_S' pour fr|nouveau_E11, qui n'en a pas."""
    p = strate.split('|')
    return p[2] if len(p) > 2 and p[2] in ('S1', 'S2') else 'hors_S'


# ------------------------------------------------------------------ contre-annotation
def kappa_cohen(paires, modalites=MODALITES):
    """Kappa de Cohen sur des paires (référence, contre-annotation) ; None si l'accord attendu vaut 1."""
    n = len(paires)
    m = {a: {b: 0 for b in modalites} for a in modalites}
    for a, b in paires:
        m[a][b] += 1
    po = sum(m[a][a] for a in modalites) / n
    pe = sum(sum(m[a].values()) / n * sum(m[x][a] for x in modalites) / n for a in modalites)
    return {'n': n, 'accords': sum(m[a][a] for a in modalites), 'taux_accord': po, 'accord_attendu_par_hasard': pe,
            'kappa': (po - pe) / (1 - pe) if pe < 1 else None, 'matrice_reference_en_lignes': m}


def precision_sous_echantillon(lignes):
    """Estimateur simple, exploratoire. lignes : (réponse, poids). Rapport pondéré justes / (justes + fausses) et proportion brute."""
    wj = sum(w for r, w in lignes if r == 'juste')
    wf = sum(w for r, w in lignes if r == 'fausse')
    c = collections.Counter(r for r, _ in lignes)
    brut = c['juste'] + c['fausse']
    return {'juste': c['juste'], 'fausse': c['fausse'], 'indecidable': c['indecidable'],
            'proportion_brute_non_ponderee': c['juste'] / brut if brut else None,
            'precision_ponderee_par_le_plan': wj / (wj + wf) if wj + wf else None}


def lire_contre(dossier, D):
    reps = {}
    for f in sorted(glob.glob(str(dossier / 'reponses' / '*.json'))):
        nom = pathlib.Path(f).name
        lot = mv.lire_json(dossier / nom)
        langue = lot['langue_du_texte']
        attendus = [e['id'] for e in lot['elements']]
        lignes = mv.lire_json(f)
        if sorted(x['id'] for x in lignes) != sorted(attendus):
            mv.arret('contre-annotation %s : identifiants des réponses différents de ceux du lot' % nom)
        for x in lignes:
            if x['id'] in reps:
                mv.arret('contre-annotation : élément en double')
            if x['reponse'] not in MODALITES:
                mv.arret('contre-annotation : réponse inconnue %r' % x['reponse'])
            reps[x['id']] = (langue, x['reponse'])
    if len(glob.glob(str(dossier / 'lot_*.json'))) != len(glob.glob(str(dossier / 'reponses' / '*.json'))):
        mv.arret('contre-annotation : lots sans réponses')
    par_id = {e['id']: e for e in D.elements}
    for i, (lg, _) in reps.items():
        if i not in par_id or par_id[i]['langue'] != lg:
            mv.arret('contre-annotation : élément hors de la clé ou langue différente')
    compte = dict(collections.Counter(lg for lg, _ in reps.values()))
    if compte != CONTRE_ATTENDU:
        mv.arret('contre-annotation : effectifs %s, attendus %s' % (compte, CONTRE_ATTENDU))
    return reps


def analyser_contre(reps, D):
    par_id = {e['id']: e for e in D.elements}
    n_tire = collections.Counter(e['langue'] for e in D.elements)
    n_sous = collections.Counter(lg for lg, _ in reps.values())
    out = {}
    for nom, langues in DOMAINES_LANGUE:
        ids = sorted(i for i, (lg, _) in reps.items() if lg in langues)
        paires = [(par_id[i]['reponse'], reps[i][1]) for i in ids]
        # poids en deux phases : (N_h / n_h) x (n tirés de la langue / n sous-échantillon de la langue)
        w = [par_id[i]['poids'] * n_tire[par_id[i]['langue']] / n_sous[par_id[i]['langue']] for i in ids]
        out[nom] = {'accord': kappa_cohen(paires),
                    'exploratoire_reference': precision_sous_echantillon(list(zip((a for a, _ in paires), w))),
                    'exploratoire_contre_annotation': precision_sous_echantillon(list(zip((b for _, b in paires), w)))}
    return out


# ------------------------------------------------------------------ coût
def lire_couts(e11):
    """CPU de la commande par document (passe 1, P-comp). couts_etapes.json n'en donne que des agrégats : les valeurs par texte sont lues dans ses
    sources (sortie.mesures_etapes.jsonl de chaque lot), et leur agrégat sur 400 textes doit redonner couts_etapes.json."""
    docs, fichiers = {}, []
    for f in sorted(glob.glob(str(e11 / 'passe1' / 'commande' / 'P-comp' / 'lot_*' / 'sortie.mesures_etapes.jsonl'))):
        fichiers.append(pathlib.Path(f))
        for m in mv.lire_jsonl(f):
            if m['type'] != 'document':
                continue
            if m['id'] in docs:
                mv.arret('document mesuré deux fois : %s' % m['id'])
            docs[m['id']] = m['cpu_s']
    ref = mv.lire_json(e11 / 'couts_etapes.json')['passes']['passe1']['P-comp']
    t = ref['total_cpu']
    if (len(docs) != t['n'] or round(sum(docs.values()), 2) != t['somme_s']
            or round(statistics.median(docs.values()), 3) != t['mediane_s']):
        mv.arret('les mesures par document ne redonnent pas couts_etapes.json')
    return docs, ref, fichiers


def cout_par_juste(cpu_s, justes, intervalle):
    """CPU par code juste et heures CPU pour 1 000 codes justes ; l'intervalle est celui des justes, inversé (CPU mesuré, tenu fixe).
    Une borne nulle des justes donne une borne haute de coût non finie (None)."""
    def par(j):
        return cpu_s / j if j > 0 else None
    lo, hi = intervalle
    s = [par(hi), par(lo)]
    return {'cpu_s_par_juste': par(justes), 'cpu_s_par_juste_intervalle': s,
            'heures_cpu_pour_1000_justes': None if justes <= 0 else par(justes) * 1000 / 3600,
            'heures_cpu_pour_1000_justes_intervalle': [None if x is None else x * 1000 / 3600 for x in s]}


# ------------------------------------------------------------------ estimation
def estimer(D, textes, couts_docs, retenus):
    """Tous les domaines : langue (et ensemble), puis S1 / S2 / hors S."""
    mot = mv.Moteur(D, 0, TIRAGES_BOOTSTRAP)
    mot.methode_principale = 'clopper_pearson_bonferroni'        # § 5 : « Intervalle principal : Clopper-Pearson simultané par strate »
    mot.statuts = {'clopper_pearson_bonferroni': 'principal, garanti par construction (§ 5)', 'korn_graubard': 'approché, indicatif (§ 5)',
                   'wilson_n_eff': 'non publié', 'beta_jeffreys': 'non calculé'}
    mv.GRAINE = GRAINE_BOOTSTRAP
    mot.preparer_bootstrap()
    strate_pop = D.cellule_recon
    registre, res = {}, {}
    for nom_l, langues in DOMAINES_LANGUE:
        nt = sum(textes[lg] for lg in langues)
        for S in (None, 'S1', 'S2', 'hors_S'):
            masque = mv.np.array([k[0] in langues and (S is None or strate_S(s) == S) for k, s in zip(D.cles, strate_pop)])
            nom = nom_l if S is None else '%s.%s' % (nom_l, S)
            if not masque.any():
                res[nom] = {'vide': True, 'volume_couples': 0}
                continue
            dom = mv.Domaine(nom, None, masque, nt)
            r, h, _ = mot.evaluer(dom, avec_tirages=False)
            Jr, Fr = mot.bootstrap(dom)                           # § 5 : « bootstrap par texte, publié en secondaire »
            boot = mot.resume_bootstrap(dom, Jr, Fr, h['P'])
            registre[nom] = {'Jr': Jr, 'Fr': Fr, 'h': h, 'dom': dom}
            gj = mv.intervalle_garanti_justes(h['J'], h['F'], h['I'], h['Nd'])['intervalle']
            kj = mv.intervalle_composante(h['J'], h['J'] + h['F'] + h['I'], D.cell_n, D.cell_N, dom.volume, 0.05)['intervalle']
            bj = mv.quantiles(Jr)
            g, k = r['intervalle_clopper_pearson_bonferroni'], r['intervalle_korn_graubard']
            P = h['P']
            d = {'vide': False, 'volume_couples': dom.volume, 'textes': nt, 'strates': g['H'], 'strates_recensees': g['strates_recensees'],
                 'echantillon': r['echantillon'],
                 'precision': {'estimation_HT': P, 'justes_HT': h['Jhat'], 'fausses_HT': h['Fhat'], 'indecidables_HT': h['Ihat'],
                               'intervalle_garanti': g['precision'], 'estimation_dans_l_intervalle_garanti': g['estimation_ponctuelle_dans_l_intervalle'],
                               'intervalle_garanti_forme_litterale': g['precision_litterale'],
                               'estimation_dans_la_forme_litterale': g['precision_litterale'][0] <= P <= g['precision_litterale'][1],
                               'intervalle_korn_graubard': k['precision'], 'estimation_dans_korn_graubard': k['estimation_ponctuelle_dans_l_intervalle'],
                               'intervalle_bootstrap_par_texte': boot['precision'], 'bootstrap_degenere': boot['degenere']},
                 'justes': {'total_HT': h['Jhat'], 'intervalle_garanti': gj, 'intervalle_korn_graubard': kj, 'intervalle_bootstrap_par_texte': bj,
                            'estimation_dans_l_intervalle_garanti': gj[0] <= h['Jhat'] <= gj[1]}}
            if S is None:
                par = lambda x, f: None if x is None else [v * f for v in x]
                for cle, f in (('par_texte', 1.0 / nt), ('pour_1000_descriptions', 1000.0 / nt)):
                    d['justes'][cle] = {'estimation': h['Jhat'] * f, 'intervalle_garanti': par(gj, f), 'intervalle_korn_graubard': par(kj, f),
                                        'intervalle_bootstrap_par_texte': par(bj, f)}
                d['cout'] = {}
                v_ret = [c for i, c in couts_docs.items() if i in retenus and i.split('-')[0] in langues]
                v_tous = [c for i, c in couts_docs.items() if i.split('-')[0] in langues]
                for cle, v in (('textes_retenus', v_ret), ('tous_les_textes_mesures', v_tous)):
                    bloc = {'textes': len(v), 'cpu_somme_s': sum(v), 'cpu_mediane_par_texte_s': statistics.median(v)}
                    for m, iv in (('intervalle_garanti', gj), ('intervalle_korn_graubard', kj)):
                        bloc['par_juste_' + m] = cout_par_juste(sum(v), h['Jhat'], iv)
                    d['cout'][cle] = bloc
            res[nom] = d
    return res, registre, mot


def par_strate(D):
    """§ 5 : « Par strate : Clopper-Pearson ; avec 0 juste sur n, borne haute 1 − 0,025^(1/n), publiée. »"""
    out = []
    for c, nom in enumerate(D.noms_cellules):
        n = collections.Counter(e['reponse'] for e in D.elements if e['cellule'] == nom)
        N, nh, j, f = int(D.cell_N[c]), int(D.cell_n[c]), n['juste'], n['fausse']
        cp = [j / (j + f)] * 2 if nh == N else mv.cp_binom_upper_lower(j, j + f)     # strate recensée : exacte (§ 5)
        out.append({'strate': nom, 'N_h': N, 'n_h': nh, 'probabilite_inclusion': '%d/%d' % (nh, N), 'juste': j, 'fausse': f,
                    'indecidable': n['indecidable'], 'precision_brute': j / (j + f), 'clopper_pearson_95': cp, 'recensee': nh == N})
    return out


def calculer():
    population = list(mv.lire_jsonl(PRECISION / 'population_e11.jsonl'))
    cle = mv.lire_json(PRECISION / 'cle_privee.json')
    reference = list(mv.lire_jsonl(PRECISION / 'reference_precision_e11.jsonl'))
    tirage = mv.lire_json(PRECISION / 'tirage.json')
    excl = mv.lire_json(PRECISION / 'exclusions.json')
    D = AD.construire(mv, population, cle, reference)

    juges = dict(collections.Counter(e['langue'] for e in D.elements))
    if juges != ATTENDU or tirage['echantillon_total'] != dict(ATTENDU, total=sum(ATTENDU.values())):
        mv.arret('effectifs jugés %s, attendus %s' % (juges, ATTENDU))
    couts_docs, couts_ref, fichiers_couts = lire_couts(E11)
    exclus = {x['document'] for x in excl['textes_exclus']}
    if not exclus <= set(couts_docs):
        mv.arret('textes exclus absents des mesures de coût')
    retenus = set(couts_docs) - exclus
    textes = dict(collections.Counter(i.split('-')[0] for i in retenus))
    if textes != TEXTES_ATTENDUS or len(retenus) != excl['textes_retenus']:
        mv.arret('textes retenus %s, attendus %s' % (textes, TEXTES_ATTENDUS))
    if not {'%s-%s-%s' % (p['langue'], p['fiche'], p['type_de_texte']) for p in population} <= retenus:
        mv.arret('couples de la population sur un texte non retenu')

    res, registre, mot = estimer(D, textes, couts_docs, retenus)
    controles = {'1_effectifs': {'ok': int(D.cell_N.sum()) == len(population), 'somme_N_h': int(D.cell_N.sum()), 'population': len(population)},
                 '2_un_seul_estimateur': mv.controle_2(D, mot, registre),
                 '4_bootstrap': mv.controle_4(registre),
                 '5_strates': mv.controle_5(D)}
    hors = [n for n, d in res.items() if not d['vide'] and not d['precision']['estimation_dans_l_intervalle_garanti']]
    contre = analyser_contre(lire_contre(PRECISION / 'contre_annotation', D), D)
    couverture_kg = {lg: v['couverture_korn_graubard_minimale'] for lg, v in tirage['controle_echantillon_realise'].items()}
    couverture_g = {lg: v['couverture_garanti_minimale'] for lg, v in tirage['controle_echantillon_realise'].items()}
    etat = mv.lire_json(E11 / 'MANIFESTE_ETAT.json')
    analyseur = mv.lire_json(E11 / 'couts_etapes.json')['passes']['passe1']['P-comp']['analyseur_lot']

    entrees = [PRECISION / n for n in ('population_e11.jsonl', 'cle_privee.json', 'reference_precision_e11.jsonl', 'tirage.json', 'effectifs.json',
                                       'exclusions.json')] + [E11 / 'couts_etapes.json', E11 / 'MANIFESTE_ETAT.json', MV] + fichiers_couts
    entrees += [pathlib.Path(f) for f in sorted(glob.glob(str(PRECISION / 'contre_annotation' / '**' / '*.json'), recursive=True))]
    return {
        'version': 'precision_e11_v1',
        'publiable': all(c['ok'] for c in controles.values()),
        'provenance_des_jugements': PROVENANCE,
        'specification': 'PROTOCOLE_C5_SUIVANTE_RAPPEL.md (projet 0.3), §§ 5, 8, 9',
        'graine_bootstrap': GRAINE_BOOTSTRAP, 'tirages_bootstrap': TIRAGES_BOOTSTRAP,
        'population': {'couples': len(population), 'textes_retenus': textes, 'textes_total': excl['textes_total'],
                       'textes_ecartes': sorted(exclus), 'couples_non_certifie_ecartes': dict(collections.Counter(
                           d.split('-')[0] for d, _ in excl['couples_non_certifies_ecartes']['couples']))},
        'echantillon_juge': juges,
        'domaines': res,
        'estimations_hors_de_l_intervalle_garanti': hors,
        'strates': par_strate(D),
        'couverture_simulee_du_plan_E11': {'korn_graubard_minimale': couverture_kg, 'garanti_minimale': couverture_g},
        'adequation_portee_par_la_reference': any('specificite' in r or 'adequation' in r for r in reference),
        'contre_annotation': contre,
        'cout_couts_etapes_400_textes': {'total_cpu': couts_ref['total_cpu'], 'cpu_processus_total_s': couts_ref['cpu_processus_total_s'],
                                         'analyseur_externe_cpu_total_s': analyseur['cpu_total_s']},
        'etat': {'nom': etat['etat'], 'commit': etat['commit'], 'processeur': etat['machine']['processeur'], 'coeurs': etat['machine']['coeurs'],
                 'processus_paralleles': etat['reglages']['processus_paralleles'], 'delai_s': etat['reglages']['delai_s']},
        'controles': controles,
        'entrees_sha256': {str(p.relative_to(C5)): mv.sha256_fichier(p) for p in entrees},
    }


# ------------------------------------------------------------------ rédaction
def fr(x, d=2):
    if x is None:
        return 'non défini'
    s = format(x, ',.%df' % d)
    return s.replace(',', '\u202f').replace('.', ',')


def pc(x, d=2):
    return 'non défini' if x is None else fr(100 * x, d)


def iv(x, d=2, f=fr):
    return 'non défini' if x is None else '[%s ; %s]' % (f(x[0], d), f(x[1], d))


def table(entetes, lignes):
    return ['| ' + ' | '.join(entetes) + ' |', '|' + '---|' * len(entetes)] + ['| ' + ' | '.join(map(str, l)) + ' |' for l in lignes] + ['']


def rediger(R):
    D = R['domaines']
    noms = [n for n, _ in DOMAINES_LANGUE]
    pop = R['population']
    cov = R['couverture_simulee_du_plan_E11']
    t = ['# Précision du codage libre, commande E11, P-comp', '',
         '**Provenance des jugements : %s.** Toutes les valeurs de précision, de justes et de coût par juste ci-dessous en dépendent.' % R['provenance_des_jugements'], '']
    if not R['publiable']:
        t += ['**NON PUBLIABLE : un contrôle du § 8 a échoué (voir resultats.json).**', '']
    E = R['etat']
    t += ['Portée : les codes au statut `conditionnel` rendus par la commande E11 (commit %s) sur %d textes retenus des %d de P-comp (les textes de la baseline du 14/12 ; retenus : fr %d, en %d), soit %s couples (texte, notation). '
          'Les codes `non_certifie` (fr %d, en %d) sont hors de la population. P-réel n\'est pas couvert. En anglais, P-comp ne contient que la strate « indéterminé ».' % (
              E['commit'][:8], sum(pop['textes_retenus'].values()), pop['textes_total'], pop['textes_retenus']['fr'], pop['textes_retenus']['en'], fr(pop['couples'], 0),
              pop['couples_non_certifie_ecartes'].get('fr', 0), pop['couples_non_certifie_ecartes'].get('en', 0)), '',
          '« Ensemble » est la réunion des deux populations de couples, pondérée par leur volume (fr : %s %% des couples). Ce n\'est pas une moyenne des langues, et le plan '
          'ne lui fixait pas d\'objectif de largeur.' % pc(D['fr']['volume_couples'] / pop['couples'], 1), '',
          '## 1. Précision, en %', '',
          'Précision = justes / (justes + fausses), estimateur de Horvitz-Thompson ; les indécidables sont hors du rapport. Seul l\'intervalle garanti vaut comme intervalle à 95 % ; les autres colonnes sont indicatives.', '']
    t += table(['', 'couples', 'jugés tirés : justes / fausses / indécidables', 'estimation', '**garanti (principal)**', 'garanti, forme littérale', 'Korn-Graubard (indicatif)', 'bootstrap par texte (contrôle)'],
               [[n, fr(D[n]['volume_couples'], 0), '%d / %d / %d' % (D[n]['echantillon']['juste'], D[n]['echantillon']['fausse'], D[n]['echantillon']['indecidable']),
                 pc(D[n]['precision']['estimation_HT']), '**%s**' % iv(D[n]['precision']['intervalle_garanti'], 2, pc),
                 iv(D[n]['precision']['intervalle_garanti_forme_litterale'], 2, pc), iv(D[n]['precision']['intervalle_korn_graubard'], 2, pc),
                 iv(D[n]['precision']['intervalle_bootstrap_par_texte'], 2, pc)] for n in noms])
    t += ['- Garanti : Clopper-Pearson simultané par strate (Bonferroni), étendu aux indécidables ; la forme littérale (Σ W_h L_h, Σ W_h U_h) ne couvre J/(J+F) que si les indécidables se répartissent comme les jugés.',
          '- Korn-Graubard est approché. Couverture simulée minimale sur les effectifs de ce plan (sans indécidables) : fr %s %%, en %s %% ; non simulée pour l\'ensemble, pour S1/S2, ni pour les justes et le coût. Le bootstrap n\'est pas simulé.' % (
              pc(cov['korn_graubard_minimale']['fr']), pc(cov['korn_graubard_minimale']['en'])),
          '- Estimation hors de l\'intervalle garanti : %s.' % (', '.join(R['estimations_hors_de_l_intervalle_garanti']) or 'aucune'), '',
          '## 2. Codes justes', '']
    t += table(['', 'textes', 'justes estimés (population)', 'garanti', 'Korn-Graubard (indicatif)', 'justes par texte [garanti]', 'justes pour 1 000 descriptions [garanti]'],
               [[n, D[n]['textes'], fr(D[n]['justes']['total_HT'], 0), iv(D[n]['justes']['intervalle_garanti'], 0), iv(D[n]['justes']['intervalle_korn_graubard'], 0),
                 '%s %s' % (fr(D[n]['justes']['par_texte']['estimation']), iv(D[n]['justes']['par_texte']['intervalle_garanti'])),
                 '%s %s' % (fr(D[n]['justes']['pour_1000_descriptions']['estimation'], 0), iv(D[n]['justes']['pour_1000_descriptions']['intervalle_garanti'], 0))] for n in noms])
    t += ['Une description est un texte retenu. L\'intervalle des justes compte les indécidables comme non justes. « Ensemble » suit le mélange de P-comp (295 fr, 100 en).', '',
          '## 3. Coût de production', '',
          'Temps processeur de la commande, passe 1, somme des temps mesurés par document. Il exclut le chargement de K et l\'analyse syntaxique externe (%s s pour les 400 textes). '
          'L\'intervalle du coût est celui des justes, inversé ; le temps mesuré est tenu fixe (une passe).' % fr(R['cout_couts_etapes_400_textes']['analyseur_externe_cpu_total_s'], 1), '']
    lignes = []
    for cle, lib in (('textes_retenus', 'textes retenus'), ('tous_les_textes_mesures', 'tous les textes, écartés compris')):
        for n in noms:
            c = D[n]['cout'][cle]
            g, k = c['par_juste_intervalle_garanti'], c['par_juste_intervalle_korn_graubard']
            lignes.append([n, lib, c['textes'], fr(c['cpu_somme_s'], 1), fr(c['cpu_mediane_par_texte_s']),
                           '%s %s' % (fr(g['cpu_s_par_juste']), iv(g['cpu_s_par_juste_intervalle'])),
                           '%s %s' % (fr(g['heures_cpu_pour_1000_justes']), iv(g['heures_cpu_pour_1000_justes_intervalle'])),
                           iv(k['heures_cpu_pour_1000_justes_intervalle'])])
    t += table(['', 'périmètre', 'textes', 'CPU total (s)', 'CPU médian par texte (s)', 'CPU s par code juste [garanti]', 'heures CPU pour 1 000 justes [garanti]', 'idem, Korn-Graubard (indicatif)'], lignes)
    t += ['La seconde moitié du tableau impute aux mêmes justes le temps des %d textes écartés (interrompus au délai de %d s dans au moins une passe), dont les codes ne sont pas dans la population : c\'est la mesure la moins favorable. '
          'Tous processus, chargement compris, les 400 textes ont coûté %s s de CPU (non ventilable par langue). Machine : %s, %d cœurs, %d processus parallèles.' % (
              len(pop['textes_ecartes']), E['delai_s'], fr(R['cout_couts_etapes_400_textes']['cpu_processus_total_s'], 1), E['processeur'], E['coeurs'], E['processus_paralleles']), '',
          '## 4. S1 contre S2', '',
          'S1 et S2 sont les attributs des strates du 19/12, non recalculés sur E11. Chaque intervalle vaut 95 % pour sa ligne seule ; aucun test de la différence n\'est fait.', '']
    lignes = []
    for n in noms:
        for S in ('S1', 'S2', 'hors_S'):
            d = D['%s.%s' % (n, S)]
            if d['vide']:
                continue
            e = d['echantillon']
            lignes.append([n, S.replace('hors_S', 'hors S1/S2'), fr(d['volume_couples'], 0), '%d / %d / %d' % (e['juste'], e['fausse'], e['indecidable']),
                           pc(d['precision']['estimation_HT']), iv(d['precision']['intervalle_garanti'], 2, pc), iv(d['precision']['intervalle_korn_graubard'], 2, pc),
                           '%s %s' % (fr(d['justes']['total_HT'], 0), iv(d['justes']['intervalle_garanti'], 0))])
    t += table(['', 'classe', 'couples', 'tirés : justes / fausses / indécidables', 'précision', 'garanti', 'Korn-Graubard (indicatif)', 'justes estimés [garanti]'], lignes)
    t += ['« Hors S1/S2 » : la strate fr des couples apparus avec E11 (`nouveau_E11`), recensée, donc connue sans erreur d\'échantillonnage. Son Korn-Graubard est sans objet : '
          'à variance nulle, mesurer_v2 prend n_eff = n par convention.', '',
          '## 5. Adéquation', '',
          ('La référence porte un champ d\'adéquation, non exploité ici.' if R['adequation_portee_par_la_reference'] else
           'La référence ne porte pas l\'adéquation (`adequate` contre `trop_generale`) : elle ne garde que la réponse. Aucune précision selon la spécificité n\'est donc publiée.'), '',
          '## 6. Accord de la contre-annotation avec la référence', '',
          'Sous-échantillon aléatoire simple de 15 % des couples tirés de chaque langue, contre-annoté à l\'aveugle par un autre modèle. Ce n\'est pas une validation humaine. '
          'Accord et kappa sont calculés sur le sous-échantillon, sans pondération, sur trois réponses.', '']
    C = R['contre_annotation']
    t += table(['', 'n', 'accords', 'taux d\'accord (%)', 'kappa de Cohen'],
               [[n if n != 'ensemble' else 'les deux (mis en commun)', C[n]['accord']['n'], C[n]['accord']['accords'], pc(C[n]['accord']['taux_accord'], 1), fr(C[n]['accord']['kappa'], 3)] for n in noms])
    lignes = [[n, a] + [C[n]['accord']['matrice_reference_en_lignes'][a][b] for b in MODALITES] for n in ('fr', 'en') for a in MODALITES]
    t += table(['langue', 'référence \\ contre-annotation'] + list(MODALITES), lignes)
    t += ['Les réponses `juste` sont rares dans le sous-échantillon (référence : fr %d, en %d) : le kappa repose sur peu de cas.' % tuple(
        sum(C[n]['accord']['matrice_reference_en_lignes']['juste'].values()) for n in ('fr', 'en')), '']
    t += ['**Exploratoire** (sans intervalle) : précision sur le sous-échantillon avec chacune des deux sources, en % ; pondération par le plan, (N_h/n_h) × (n tirés / n du sous-échantillon) par langue.', '']
    lignes = []
    for n in noms:
        a, b = C[n]['exploratoire_reference'], C[n]['exploratoire_contre_annotation']
        lignes.append([n, '%d / %d / %d' % (a['juste'], a['fausse'], a['indecidable']), pc(a['precision_ponderee_par_le_plan']),
                       '%d / %d / %d' % (b['juste'], b['fausse'], b['indecidable']), pc(b['precision_ponderee_par_le_plan']),
                       '%s / %s' % (pc(a['proportion_brute_non_ponderee']), pc(b['proportion_brute_non_ponderee']))])
    t += table(['', 'référence : J / F / I', 'précision (référence)', 'contre-annotation : J / F / I', 'précision (contre-annotation)', 'proportions brutes, non pondérées (réf. / contre)'], lignes)
    t += ['## 7. Méthode, dépendance entre couples et limites', '',
          '- Dans chaque strate, n_h couples sont tirés au hasard, sans remise, parmi les N_h (probabilité d\'inclusion n_h/N_h). L\'aléa est celui du tirage : la population et les jugements sont tenus fixes. '
          'L\'estimation et l\'intervalle garanti ne supposent donc pas l\'indépendance des couples d\'un même texte. La garantie porte sur cette population de couples, pas sur d\'autres textes.',
          '- Contrôle : bootstrap qui ré-échantillonne avec remise les textes à l\'intérieur de chaque strate (%s réplicats, graine %d), sans correction de population finie. Il est indicatif, jamais cité comme intervalle à 95 %%.' % (
              fr(R['tirages_bootstrap'], 0), R['graine_bootstrap']),
          '- Couverture simulée minimale de l\'intervalle garanti sur les effectifs de ce plan : fr %s %%, en %s %%. La présence de l\'estimation ponctuelle dans l\'intervalle (§ 5) est vérifiée sur les données, non par ces simulations.' % (
              pc(cov['garanti_minimale']['fr'], 1), pc(cov['garanti_minimale']['en'], 1)),
          '- L\'erreur de jugement n\'entre dans aucun intervalle.',
          '- Non couvert ici : ventilations par famille de notations et par nature d\'appui (§ 9), adéquation, P-réel, rappel.',
          '- Contrôles du § 8 applicables (effectifs, estimateur unique, bootstrap, strates) : %s.' % ('tous passés' if R['publiable'] else 'ÉCHEC'), '',
          '## 8. Par strate', '',
          'Clopper-Pearson à 95 % par strate, non simultané, en % (strate recensée : valeur exacte).', '']
    t += table(['strate', 'N_h', 'n_h', 'justes', 'fausses', 'indéc.', 'précision', 'Clopper-Pearson'],
               [[s['strate'].replace('|', ' · '), s['N_h'], s['n_h'], s['juste'], s['fausse'], s['indecidable'], pc(s['precision_brute']), iv(s['clopper_pearson_95'], 2, pc)] for s in R['strates']])
    t += ['## Reproduction', '',
          '    python3 -I -B mesure/scripts/estimer_precision_e11.py      # depuis le dossier precision_e11 ; numpy requis', '',
          'Détail et empreintes des entrées : `resultats.json`. Contrôle : `sha256sum -c SHA256SUMS` (depuis `mesure/`).', '']
    return '\n'.join(t)


def arrondir(o):
    """Arrondi à 9 décimales pour des sorties stables ; convertit les types numpy."""
    if isinstance(o, dict):
        return {k: arrondir(v) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [arrondir(v) for v in o]
    if isinstance(o, (bool, str)) or o is None:
        return o
    if isinstance(o, mv.np.bool_):
        return bool(o)
    if isinstance(o, (int, mv.np.integer)):
        return int(o)
    return round(float(o), 9)


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument('--sortie', default=str(MESURE))
    a = ap.parse_args(argv)
    sortie = pathlib.Path(a.sortie).resolve()
    sortie.mkdir(parents=True, exist_ok=True)
    R = arrondir(calculer())
    (sortie / 'resultats.json').write_text(json.dumps(R, ensure_ascii=False, indent=1, sort_keys=True) + '\n', encoding='utf-8')
    (sortie / 'RESULTATS_PRECISION_E11.md').write_text(rediger(R), encoding='utf-8')
    couverts = ['RESULTATS_PRECISION_E11.md', 'resultats.json']
    couverts += sorted(str(p.relative_to(sortie)) for d in ('scripts', 'tests') for p in (sortie / d).glob('*.py'))
    (sortie / 'SHA256SUMS').write_text(''.join('%s  %s\n' % (mv.sha256_fichier(sortie / s), s) for s in sorted(couverts)), encoding='utf-8')
    for n, _ in DOMAINES_LANGUE:
        d = R['domaines'][n]
        print(n, 'P', d['precision']['estimation_HT'], 'garanti', d['precision']['intervalle_garanti'], 'KG', d['precision']['intervalle_korn_graubard'],
              'J', d['justes']['total_HT'], d['justes']['intervalle_garanti'], 'CPU', d['cout']['textes_retenus']['cpu_somme_s'])
    if not R['publiable']:
        sys.stderr.write('CONTRÔLE ÉCHEC (§ 8) : %s\n' % R['controles'])
        return 2
    return 0


if __name__ == '__main__':
    sys.exit(main())
