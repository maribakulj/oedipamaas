#!/usr/bin/env python3
"""Tirage de l'échantillon de précision à +/- 5 points sur les sorties de la COMMANDE PUBLIQUE de l'état intégré E11 (population P-comp).

    python3 -I -B scripts/tirer_precision_e11.py [--sortie DIR] [--processus 4]

Python justifié (docs/ARCHITECTURE_LANGAGES.md, § 5 ; PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 12) : outil de mesure indépendant du moteur, comme mesure_v2.
La remontée des ancêtres reste en Prolog : scripts/03_arbre_parents.pl du 19/12, appelé sans modification.
Ce programme ne juge aucun couple. Des jugements du 19/12 il ne retient que le NOMBRE de couples tirés ici qui avaient été jugés alors (les couples du tirage
echantillon/tirage.json du 19/12, réemplois du 14/12 compris) ; reference.json, annotations et adjudications ne sont pas ouverts, et aucun fichier produit ne dit
lesquels. Rien n'est tiré de P-réel.

Règles appliquées (contrat de délégation « precision_e11 », révision « sans réemploi », et PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 5 et § 12) :
- population : couples (langue, fiche, notation, type_de_texte) de statut conclu (`conditionnel` ou `etabli`, pas `non_certifie`), sur les textes complets et
  identiques dans les deux passes de la commande (comparaison/resultats.json, `commande|P-comp`, classe `identique`) ; tout texte écarté est listé avec sa raison ;
- strates : celles du 19/12 (§ 5 : « strates appartenance × S1/S2 × cellules de pondération »), reprises de echantillon/population.jsonl (même couple, même
  cellule) ; un couple E11 absent du 19/12 va dans la strate `<langue>|nouveau_E11`, recensée si elle compte au plus 60 couples ; strates sans couple E11 : vides ;
- allocation : mesure_v2/scripts/allouer_echantillon.py, non modifié, objectif de demi-largeur 0,05 sur l'intervalle garanti (§ 12, objectif du 22/12),
  critères (a), (b), (c) du § 5 ; n_h = échantillon total de cette allocation ;
- AUCUN RÉEMPLOI des jugements du 19/12 (décision de l'orchestration, qui s'écarte de la phrase du § 5 « les couples déjà jugés le 19/12 comptent dans
  l'échantillon de leur strate » : il n'est pas vérifiable que le développement n'a pas été orienté par ces jugements) : tous les couples tirés sont à juger ;
- tirage : aléatoire simple sans remise de n_h couples parmi les N_h de chaque strate, graine publiée 20261223 (§ 5 : « graine publiée ») ; probabilité
  d'inclusion n_h / N_h, sans condition ;
- feuilles : format de campagnes_1912/c5_ablations/scripts/04_feuilles.py (non importable : il s'exécute à l'import ; sa mise en forme est reproduite ici), en-tête
  recopié des feuilles du 19/12, une feuille par langue, en deux exemplaires A et B d'ordres différents, identifiants opaques communs.

Libellé Iconclass absent (écart au format du 19/12 ; décision de l'orchestration, option (b) du contrat « precision_e11 ») : le format du 19/12 exige le
libellé de la notation et de chaque ancêtre dans la langue du texte et en anglais, sans dire quoi écrire s'il manque (04_feuilles.py s'arrête). Règle : quand un
libellé manque dans la langue du champ, on y écrit la mention explicite « (pas de libellé français dans Iconclass) » (français) ou « (no English label in
Iconclass) » (anglais). Les clés et les types ne changent pas ; on ne recopie jamais une autre langue ; aucun couple n'est écarté. Les éléments touchés sont
comptés dans controle_format.json, le LISEZMOI et le MANIFESTE.
"""
import argparse
import collections
import concurrent.futures
import fractions
import glob
import hashlib
import json
import pathlib
import platform
import random
import re
import subprocess
import sys

sys.dont_write_bytecode = True      # aucun __pycache__ dans mesure_v2 (hors périmètre)

GRAINE = 20261223
GRAINE_IDS = '%d:ids' % GRAINE
GRAINE_ORDRE = '%d:ordre:%%s:%%s' % GRAINE      # exemplaire (A, B), langue
EXEMPLAIRES = ('A', 'B')
OBJECTIF = 0.05                     # PROTOCOLE § 12 : objectif retenu le 22/12, +/- 5 points
CONCLUS = ('conditionnel', 'etabli')
NON_CONCLUS = ('non_certifie',)
SEUIL_HORS_POPULATION = 0.05        # contrat : escalade au-delà de 5 % de couples E11 hors du 19/12
CENSUS_NOUVEAU_MAX = 60             # contrat : strate `nouveau_E11` recensée entièrement si <= 60
LANGUES = ('en', 'fr')
CHAMPS_FEUILLE = ('id', 'texte', 'notation', 'libelle_langue_du_texte', 'libelle_en', 'ancetres')      # 04_feuilles.py du 19/12
CHAMPS_ANCETRE = ('notation', 'libelle_langue_du_texte', 'libelle_en')
# Libellé absent d'Iconclass : mention écrite à sa place, dans la langue du libellé manquant (docstring, « Libellé Iconclass absent » ; option (b) du contrat)
MENTIONS_ABSENCE = {'fr': '(pas de libellé français dans Iconclass)', 'en': '(no English label in Iconclass)'}
REGLE_ABSENCE = ("libellé absent d'Iconclass dans la langue d'un champ : le champ porte la mention de cette langue (%s) ; clés et types inchangés, "
                 "aucune autre langue recopiée, aucun couple écarté" % ' ; '.join('« %s »' % MENTIONS_ABSENCE[lg] for lg in ('fr', 'en')))
CHAMPS_ENTETE = ('titre', 'langue_du_texte', 'question', 'table_des_reponses', 'accompagnement_des_reponses', 'format_de_reponse')

C512 = pathlib.Path('/home/user/donnees/campagnes_1912/c5_ablations')
SUIV = pathlib.Path('/home/user/donnees/campagnes_2012/c5_suivante')
E11 = SUIV / 'etats' / 'E11'
MESURE = SUIV / 'mesure_v2'
ALLOUER = MESURE / 'scripts' / 'allouer_echantillon.py'
RESULTATS_V2 = MESURE / 'resultats_v2.json'
ARBRE_PARENTS = C512 / 'scripts' / '03_arbre_parents.pl'
SOCLE = pathlib.Path('/home/user/wt/E11/oedipamaas/socle')      # socle du commit de E11 (arbre.pl, notation.pl)
RACINE = pathlib.Path(__file__).resolve().parent.parent
ARCHIVE = 'tirage_v1_avec_reemploi'

VAR = re.compile(r'(?<![A-Za-z0-9_])_G?[0-9]+(?![A-Za-z0-9_])')      # comme comparer.py
LIBELLE = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(fr|en)', '((?:[^'\\]|\\.)*)'\)\.$")


class Escalade(SystemExit):
    """Arrêt : condition d'escalade ou cas imprévu (aucun repli)."""

    def __init__(self, message):
        super().__init__('ESCALADE : ' + message)


def canon(x):
    return json.dumps(x, ensure_ascii=False, sort_keys=True, separators=(',', ':'))


def empreinte(x):
    return hashlib.sha256(VAR.sub('_', canon(x)).encode()).hexdigest()


def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for bloc in iter(lambda: f.read(1 << 20), b''):
            h.update(bloc)
    return h.hexdigest()


def ecrire_json(chemin, obj):
    chemin.write_text(json.dumps(obj, ensure_ascii=False, indent=1, sort_keys=True) + '\n', encoding='utf-8')


def ecrire_jsonl(chemin, lignes, trier_les_cles=True):
    with open(chemin, 'w', encoding='utf-8') as f:
        for x in lignes:
            f.write(json.dumps(x, ensure_ascii=False, sort_keys=trier_les_cles) + '\n')


# ------------------------------------------------------------------ clés
def cle_couple(r):
    return (r['langue'], r['fiche'], r['notation'], r['type_de_texte'])


def ordre_canonique(k):
    """(langue, fiche, type_de_texte, notation), comme le tirage du 19/12."""
    return (k[0], k[1], k[3], k[2])


def id_texte(langue, fiche, type_de_texte):
    return '%s-%d-%s' % (langue, fiche, type_de_texte)


def decomposer_id(i):
    """`fr-K-type` ou `en-K-indetermine` -> (langue, K, type)."""
    m = re.fullmatch(r'(fr)-([0-9]+)-(positif|negatif|indetermine)|(en)-([0-9]+)-(indetermine)', i)
    if not m:
        raise Escalade('identifiant de document imprévu : %r' % i)
    g = [x for x in m.groups() if x is not None]
    return g[0], int(g[1]), g[2]


def cle_strate(p):
    """Cellule de tirage et de pondération du 19/12 (02_tirage.py) reconstruite depuis une ligne de population.jsonl : langue|classe|S|signature, et pour la
    classe « commun » le motif des filtres en plus (fr : a_pref_rang et a_lex ; en : a_pref_rang ; null compte comme faux)."""
    nom = '|'.join((p['langue'], p['classe'], p['strate'], p['signature']))
    if p['classe'] == 'commun':
        motif = 'pr%d' % (1 if p['a_pref_rang'] else 0)
        if p['langue'] == 'fr':
            motif += 'lx%d' % (1 if p['a_lex'] else 0)
        nom += '|' + motif
    return nom


def strate_nouveau(langue):
    return langue + '|nouveau_E11'


def est_nouveau(nom):
    return nom.endswith('|nouveau_E11')


# ------------------------------------------------------------------ lecture des sorties de la commande (voir comparer.py, fonction `commande`)
def lire_document(x):
    """Une ligne de sortie.jsonl -> {issue, couples [(notation, statut)], emp_couples, ...}. Interruptions et erreurs comme comparer.py."""
    err, itr = x.get('erreur'), x.get('interruption')
    codes = x.get('codes') or []
    r = {'codes': [(c['notation'], c['satisfaction']['statut']) for c in codes]}
    if err is not None:
        code = err.get('code') if isinstance(err, dict) else str(err)
        if code == 'delai_depasse':
            r.update(issue='interrompu', interruption='garde_dure', phase=None)
        else:
            r.update(issue='echec', erreur=code)
    elif itr is not None and itr.get('cause') == 'delai':
        r.update(issue='interrompu', interruption='delai', phase=itr.get('phase'))
    else:
        couples, preuves = [], []
        for c in codes:
            s = c['satisfaction']
            pv = s.get('preuves') or []
            h = min((len({canon(y) for y in p.get('hypotheses', [])}) for p in pv), default=None)
            couples.append([c['notation'], s['statut'], h])
            preuves.append([c['notation'], s['statut'], sorted(canon(p) for p in pv)])
        couples.sort(key=canon)
        preuves.sort(key=canon)
        r.update(issue='complet', incomplet_budget=not x.get('complet'), emp_couples=empreinte(couples), emp_preuves=empreinte(preuves))
    return r


def lire_passe(passe, empreintes_attendues, entrees_sha):
    """{id: document} d'une passe, en flux ; chaque fichier lu est contrôlé contre E11/SHA256SUMS."""
    res = {}
    dossiers = sorted(glob.glob(str(E11 / passe / 'commande' / 'P-comp' / 'lot_*')))
    if not dossiers:
        raise Escalade('aucun lot pour ' + passe)
    for d in map(pathlib.Path, dossiers):
        sj = d / 'sortie.jsonl'
        if not sj.exists() or not (d / 'FINI').exists():
            raise Escalade('lot sans sortie publiée ou non terminé (cas imprévu sur P-comp) : %s' % d)
        h = hashlib.sha256()
        with open(sj, 'rb') as f:
            for ligne in f:
                h.update(ligne)
                if not ligne.strip():
                    continue
                x = json.loads(ligne)
                i = x['document']
                if i in res:
                    raise Escalade('document rendu deux fois : %s %s' % (passe, i))
                res[i] = lire_document(x)
        rel = './' + str(sj.relative_to(E11))
        if empreintes_attendues.get(rel) != h.hexdigest():
            raise Escalade('empreinte différente de E11/SHA256SUMS : ' + rel)
        entrees_sha[str(sj)] = h.hexdigest()
    return res


def classer(a, b):
    """Classe d'un texte sur deux passes (comparer.py, `classer`)."""
    if a['issue'] == 'echec' or b['issue'] == 'echec':
        return 'echec'
    if a['issue'] == 'interrompu' and b['issue'] == 'interrompu':
        return 'interrompu_deux_fois'
    if a['issue'] != b['issue']:
        return 'effet_delai'
    if (a['emp_couples'], a['emp_preuves']) == (b['emp_couples'], b['emp_preuves']):
        return 'identique'
    return 'defaut_determinisme'


def population_conclue(passe1, passe2, classes_attendues):
    """Population des couples conclus des textes identiques. Retourne (lignes, textes_exclus, non_conclus)."""
    if set(passe1) != set(passe2):
        raise Escalade('les deux passes ne rendent pas les mêmes documents')
    lignes, exclus, non_conclus = [], [], []
    vus = collections.Counter()
    for i in sorted(passe1):
        a, b = passe1[i], passe2[i]
        classe = classer(a, b)
        vus[classe] += 1
        if (classe != 'identique') != (i in classes_attendues) or (i in classes_attendues and classes_attendues[i] != classe):
            raise Escalade('classe du texte %s différente de comparaison/resultats.json (%s)' % (i, classe))
        langue, fiche, type_de_texte = decomposer_id(i)
        if classe != 'identique':
            exclus.append({'document': i, 'langue': langue, 'fiche': fiche, 'type_de_texte': type_de_texte, 'raison': classe,
                           **{'passe%d' % n: {'issue': r['issue'], 'interruption': r.get('interruption'), 'phase': r.get('phase'), 'erreur': r.get('erreur'),
                                              'codes_par_statut': dict(collections.Counter(s for _, s in r['codes']))} for n, r in ((1, a), (2, b))}})
            continue
        if a['incomplet_budget'] or b['incomplet_budget']:
            raise Escalade('texte identique mais incomplet pour budget (cas non prévu) : ' + i)
        notations = [n for n, _ in a['codes']]
        if len(set(notations)) != len(notations):
            raise Escalade('notation rendue deux fois pour un même texte : ' + i)
        if sorted(a['codes']) != sorted(b['codes']):
            raise Escalade('couples différents entre passes pour un texte identique : ' + i)
        for notation, statut in sorted(a['codes']):
            r = {'langue': langue, 'fiche': fiche, 'type_de_texte': type_de_texte, 'notation': notation, 'statut': statut}
            if statut in CONCLUS:
                lignes.append(r)
            elif statut in NON_CONCLUS:
                non_conclus.append(r)
            else:
                raise Escalade('statut imprévu %r pour %s %s' % (statut, i, notation))
    return lignes, exclus, non_conclus


# ------------------------------------------------------------------ strates et tirage
def affecter_strates(lignes, pop1912):
    """Ajoute `strate` à chaque couple E11 (strate du même couple au 19/12, sinon `nouveau_E11`). Retourne le nombre de couples hors du 19/12."""
    hors = 0
    for r in lignes:
        p = pop1912.get(cle_couple(r))
        r['present_1912'] = p is not None
        if p is None:
            hors += 1
            r['strate'] = strate_nouveau(r['langue'])
        else:
            r['strate'] = cle_strate(p)
    return hors


def taille_echantillon(nom, N, n_alloc):
    """n_h = échantillon total de l'allocation ; `nouveau_E11` d'au plus 60 couples : recensée (n_h = N_h). Aucune règle liée aux couples déjà jugés."""
    if est_nouveau(nom) and N <= CENSUS_NOUVEAU_MAX:
        return N
    if not 0 < n_alloc <= N:
        raise Escalade('allocation hors de ]0, N_h] pour %s : %d sur %d' % (nom, n_alloc, N))
    return n_alloc


def tirer(membres, n_alloc, graine=GRAINE):
    """membres : {strate: [clés de couple]} ; n_alloc : {strate: n_h de l'allocation}. Aléatoire simple sans remise de n_h couples parmi les N_h de la strate (une
    seule instance random.Random(graine), strates en ordre trié, couples en ordre canonique) ; probabilité d'inclusion n_h/N_h (§ 5). Ne reçoit aucune information
    sur les jugements antérieurs. Retourne {strate: {N, n, tires}}."""
    rng = random.Random(graine)
    out = {}
    for nom in sorted(membres):
        couples = sorted(membres[nom], key=ordre_canonique)
        if not couples:
            continue
        if len(set(couples)) != len(couples):
            raise Escalade('couple en double dans la strate ' + nom)
        N = len(couples)
        n = taille_echantillon(nom, N, n_alloc[nom])
        out[nom] = {'N': N, 'n': n, 'tires': sorted(rng.sample(couples, n), key=ordre_canonique)}
    return out


def compter_juges(detail, juges):
    """{strate: nombre de couples tirés qui avaient été jugés le 19/12}. Seuls des nombres sortent de cette fonction."""
    return {s: sum(1 for k in d['tires'] if k in juges) for s, d in detail.items()}


# ------------------------------------------------------------------ feuilles (format de 04_feuilles.py du 19/12)
def identifiants(n, interdits=frozenset(), graine=GRAINE_IDS):
    """n identifiants opaques : 8 caractères hexadécimaux, distincts de `interdits`, comme 04_feuilles.py."""
    rid = random.Random(graine)
    ids = set()
    while len(ids) < n:
        i = '%08x' % rid.getrandbits(32)
        if i not in interdits:
            ids.add(i)
    ids = sorted(ids)
    rid.shuffle(ids)
    return ids


def chaine_ancetres(parents, n):
    """Ancêtres de n, de la racine au parent (04_feuilles.py, `ancetres`)."""
    out = []
    while parents[n] is not None:
        n = parents[n]
        out.append(n)
    return out[::-1]


def libelle_ou_mention(lib, cle, absents):
    """Libellé de (notation, langue), ou mention d'absence si la paire est constatée absente (option (b) du contrat). Une paire ni présente ni déclarée absente
    arrête tout (KeyError) : aucun repli."""
    return MENTIONS_ABSENCE[cle[1]] if cle in absents else lib[cle]


def element_feuille(i, texte, notation, langue, lib, parents, absents=frozenset()):
    """Un élément : les champs de 04_feuilles.py, dans le même ordre, et rien d'autre. `absents` : {(notation, langue)} sans libellé Iconclass."""
    def champs(n):
        return {'libelle_langue_du_texte': libelle_ou_mention(lib, (n, langue), absents), 'libelle_en': libelle_ou_mention(lib, (n, 'en'), absents)}
    return {'id': i,
            'texte': texte,
            'notation': notation,
            **champs(notation),
            'ancetres': [{'notation': a, **champs(a)} for a in chaine_ancetres(parents, notation)]}


def elements_des_couples(tires, textes, lib, parents, ids_interdits=frozenset(), absents=frozenset()):
    """{id: (élément, clé de couple)} pour tous les couples tirés ; l'attribution des identifiants est aléatoire (graine dérivée), commune à A et B, et porte sur
    tous les couples tirés : elle ne dépend pas des libellés."""
    ordre = sorted(tires, key=ordre_canonique)
    out = {}
    for i, k in zip(identifiants(len(ordre), ids_interdits), ordre):
        langue, fiche, notation, type_de_texte = k
        out[i] = (element_feuille(i, textes[id_texte(langue, fiche, type_de_texte)], notation, langue, lib, parents, absents), k)
    return out


def compter_mentions(cles, absents, parents):
    """Éléments et champs portant une mention d'absence, pour des couples donnés (compte pris des libellés absents, non du texte des feuilles)."""
    elements, champs = 0, collections.Counter({lg: 0 for lg in MENTIONS_ABSENCE})
    for langue, _, notation, _ in cles:
        touches = [lg for n in [notation] + chaine_ancetres(parents, notation) for lg in (langue, 'en') if (n, lg) in absents]
        elements += bool(touches)
        champs.update(touches)
    return {'elements_portant_une_mention': elements, 'champs_portant_la_mention': dict(champs)}


def ordonner(elements, exemplaire, langue):
    """Éléments d'une langue, dans l'ordre de l'exemplaire : mélange par random.Random('20261223:ordre:<exemplaire>:<langue>')."""
    els = [e for i, (e, k) in sorted(elements.items()) if k[0] == langue]
    random.Random(GRAINE_ORDRE % (exemplaire, langue)).shuffle(els)
    return els


def rendu_json(feuille):
    return json.dumps(feuille, ensure_ascii=False, indent=1)


def rendu_md(feuille):
    """Mise en forme Markdown de 04_feuilles.py, reproduite à l'identique."""
    FORMAT = feuille['format_de_reponse']
    els = feuille['elements']
    md = ["# " + feuille['titre'], '', '## Question', '', feuille['question'], '', '## Réponses', ''] + feuille['table_des_reponses'] + ['', ''] \
        + feuille['accompagnement_des_reponses'] + ['', '## Format de réponse', '', FORMAT['description'], '']
    md += ['- `%s` : %s' % (k, v) for k, v in FORMAT['cles'].items()]
    md += ['', '```json', json.dumps(FORMAT['exemple'], ensure_ascii=False, indent=1), '```', '', '## Éléments (%d)' % len(els), '']
    for n, e in enumerate(els, 1):
        md += ['### %d. `%s`' % (n, e['id']), '', 'Texte : %s' % e['texte'], '',
               'Notation : `%s` — %s (en : %s)' % (e['notation'], e['libelle_langue_du_texte'], e['libelle_en']), '', 'Ancêtres (de la racine au parent) :', '']
        md += ['- `%s` — %s (en : %s)' % (a['notation'], a['libelle_langue_du_texte'], a['libelle_en']) for a in e['ancetres']]
        md += ['']
    return '\n'.join(md)


def controler_format(feuille, reference):
    """Compare une feuille produite à la feuille du 19/12 de même langue : clés (ordre compris) de la feuille, des éléments et des ancêtres, textes fixes."""
    ecarts = []
    if list(feuille) != list(reference) or list(feuille) != list(CHAMPS_ENTETE) + ['elements']:
        ecarts.append('clés de la feuille')
    ecarts += ['texte fixe : ' + c for c in CHAMPS_ENTETE if feuille.get(c) != reference.get(c)]
    for f in (reference, feuille):
        if any(tuple(e) != CHAMPS_FEUILLE for e in f['elements']):
            ecarts.append('clés d\'un élément')
        if any(tuple(a) != CHAMPS_ANCETRE for e in f['elements'] for a in e['ancetres']):
            ecarts.append('clés d\'un ancêtre')
    if ecarts:
        raise Escalade('feuille non conforme au format du 19/12 : %s' % sorted(set(ecarts)))
    return {'cles_de_la_feuille': list(feuille), 'cles_d_un_element': list(CHAMPS_FEUILLE), 'cles_d_un_ancetre': list(CHAMPS_ANCETRE),
            'textes_fixes_identiques': list(CHAMPS_ENTETE), 'elements': len(feuille['elements']), 'conforme': True}


def lire_parents(chemin, notations):
    """parents.tsv de 03_arbre_parents.pl. Une notation sans parent qui n'est pas une racine (un seul caractère) arrête tout (pas d'ancêtres vides en silence)."""
    parents = {}
    for l in chemin.read_text(encoding='utf-8').splitlines():
        n, p = l.split('\t')
        parents[n] = None if p == '-' else p
    orphelines = sorted(n for n, p in parents.items() if p is None and len(n) != 1)
    absentes = sorted(set(notations) - set(parents))
    if orphelines or absentes:
        raise Escalade('arbre : notations sans parent hors racines %s, absentes %s' % (orphelines[:10], absentes[:10]))
    return parents


def calculer_parents(sortie, notations):
    """Ancêtres par scripts/03_arbre_parents.pl du 19/12 (arbre:parent/2), sur la base Iconclass de E11 et le socle du commit de E11."""
    entree, tsv = sortie / 'notations_tirees.txt', sortie / 'parents.tsv'
    entree.write_text(''.join(n + '\n' for n in sorted(notations)), encoding='utf-8')
    r = subprocess.run(['swipl', '-q', '--stack-limit=3g', str(ARBRE_PARENTS), str(E11 / 'base'), str(entree), str(tsv), str(SOCLE)],
                       capture_output=True, text=True, env={'LANG': 'C.UTF-8', 'LC_ALL': 'C.UTF-8', 'PATH': '/usr/local/bin:/usr/bin:/bin'})
    if r.returncode != 0 or r.stderr.strip():
        raise Escalade('03_arbre_parents.pl : code %d, %s' % (r.returncode, r.stderr[:500]))
    return lire_parents(tsv, notations)


def libelles_presents(chemin, besoin):
    """{(notation, langue): libellé} pour celles des paires demandées que porte la base Iconclass de E11 ; un libellé double arrête tout."""
    sans_echappement = lambda s: s.replace("\\'", "'")      # décodage de 04_feuilles.py du 19/12 : \' -> '
    lib = {}
    with open(chemin, encoding='utf-8') as f:
        for ligne in f:
            if not ligne.startswith('libelle('):
                continue
            m = LIBELLE.match(ligne.rstrip('\n'))
            if not m:
                continue
            k = (sans_echappement(m.group(1)), m.group(2))
            if k in besoin:
                if k in lib:
                    raise Escalade('libellé en double : %s %s' % k)
                if '\\' in sans_echappement(m.group(3)):
                    raise Escalade('libellé avec un échappement non traité par le format du 19/12 : %s %s' % k)
                lib[k] = sans_echappement(m.group(3))
    return lib


def lire_libelles(chemin, besoin):
    """Comme libelles_presents, mais un libellé absent arrête tout (aucun repli)."""
    lib = libelles_presents(chemin, besoin)
    manquants = sorted(besoin - set(lib))
    if manquants:
        raise Escalade('libellés Iconclass absents : %s' % manquants[:10])
    return lib


# ------------------------------------------------------------------ allocation
def lancer_allocation(sortie, processus):
    """allouer_echantillon.py, non modifié, avec les effectifs E11 et l'objectif 0,05 (PROTOCOLE § 5 et § 12)."""
    argv = [sys.executable, '-I', '-B', str(ALLOUER), '--effectifs', str(sortie / 'effectifs.json'), '--resultats', str(RESULTATS_V2),
            '--sortie', str(sortie / 'allocation.json'), '--table', str(sortie / 'allocation.md'),
            '--objectif-fr', str(OBJECTIF), '--objectif-en', str(OBJECTIF), '--processus', str(processus)]
    r = subprocess.run(argv, stdout=subprocess.DEVNULL)
    if r.returncode != 0:
        raise Escalade('allouer_echantillon.py termine en code %d (critère non atteint ou erreur)' % r.returncode)
    a = json.loads((sortie / 'allocation.json').read_text(encoding='utf-8'))
    if not a['atteint']:
        raise Escalade("l'allocation à 0,05 n'atteint pas ses critères")
    return a, argv


def controler_realise(allocation, detail, processus):
    """Revérifie (a), (b), (c) du § 5 sur les tailles RÉALISÉES (recensement de `nouveau_E11` compris), avec les fonctions non modifiées de allouer_echantillon.py."""
    sys.path.insert(0, str(ALLOUER.parent))
    import allouer_echantillon as A      # noqa: E402 (import tardif : numpy et mesurer_v2 ne sont requis que pour ce contrôle)
    observes = A.taux_observes(str(RESULTATS_V2))
    out = {}
    with concurrent.futures.ProcessPoolExecutor(max_workers=processus) as ex:
        for lg in sorted(allocation['langues']):
            noms = [s['strate'] for s in allocation['langues'][lg]['strates']]
            strates = [{'nom': s, 'N': detail[s]['N']} for s in noms]
            n = [detail[s]['n'] for s in noms]
            total = sum(s['N'] for s in strates)
            res, b, c = A.evaluer(ex, strates, A.hypotheses(strates, observes), n, allocation['parametres']['repetitions_finales'], allocation['graine'], OBJECTIF,
                                  allocation['parametres']['critere_couverture_kg'])
            a = all(A.p_zero_juste(s['N'], int(round(0.02 * s['N'])), n[i]) <= 0.05 for i, s in enumerate(strates) if s['N'] / total > 0.05)
            out[lg] = {'a_atteint': a, 'b_atteint': b, 'c_atteint': c, 'echantillon_total': sum(n),
                       'couverture_korn_graubard_minimale': min(x['couverture_korn_graubard'] for x in res),
                       'couverture_garanti_minimale': min(x['couverture_garanti'] for x in res),
                       'demi_largeur_garanti_maximale': max(x['demi_largeur_moyenne_garanti'] for x in res if not x['scenario'].endswith('|0'))}
    return out


# ------------------------------------------------------------------ programme
def main(argv=None):
    ap = argparse.ArgumentParser(description="Tirage de l'échantillon de précision à +/- 5 points (E11, commande publique, P-comp)")
    ap.add_argument('--sortie', type=pathlib.Path, default=RACINE)
    ap.add_argument('--processus', type=int, default=4)
    a = ap.parse_args(argv)
    sortie = a.sortie.resolve()
    sortie.mkdir(parents=True, exist_ok=True)
    entrees_sha = {}

    def lue(chemin):
        entrees_sha[str(chemin)] = sha256_fichier(chemin)
        return chemin

    def json_de(chemin):
        return json.loads(lue(chemin).read_text(encoding='utf-8'))

    # --- sorties E11
    attendues = dict(reversed(l.split('  ', 1)) for l in lue(E11 / 'SHA256SUMS').read_text(encoding='utf-8').splitlines() if l)
    comparaison = json_de(E11 / 'comparaison' / 'resultats.json')['resultats']['commande|P-comp']
    classes_attendues = {i: classe for classe in comparaison['classes'] if classe != 'identique' for i in comparaison['listes'][classe]}
    passes = {p: lire_passe(p, attendues, entrees_sha) for p in ('passe1', 'passe2')}
    for p, docs in passes.items():
        for l in lue(E11 / 'comparaison' / ('textes_%s_commande.jsonl' % p)).read_text(encoding='utf-8').splitlines():
            r = json.loads(l)
            if r['population'] != 'P-comp':
                continue
            d = docs.get(r['id'])
            if d is None or d['issue'] != r['issue'] or d.get('emp_couples') != r.get('emp_couples') or d.get('emp_preuves') != r.get('emp_preuves'):
                raise Escalade('sortie relue différente de la comparaison E11 : %s %s' % (p, r['id']))
    lignes, textes_exclus, non_conclus = population_conclue(passes['passe1'], passes['passe2'], classes_attendues)
    n_identiques = len(passes['passe1']) - len(textes_exclus)
    if len(passes['passe1']) != comparaison['textes'] or n_identiques != comparaison['classes']['identique'] \
            or len(lignes) + len(non_conclus) != comparaison['couples_complets_des_deux_cotes']:
        raise Escalade('effectifs différents de comparaison/resultats.json')

    # --- textes
    textes = {}
    for l in lue(E11 / 'entrees' / 'commande_P-comp.jsonl').read_text(encoding='utf-8').splitlines():
        x = json.loads(l)
        textes[x['id']] = x['texte']
    textes_1912 = {}
    for x in json_de(C512 / 'etats' / 'textes' / 'textes.json'):
        for g in ('positif', 'negatif', 'indetermine'):
            if x[g] is not None:
                textes_1912[id_texte(x['langue'], x['k'], g)] = x[g]
    if textes != textes_1912 or set(textes) != set(passes['passe1']):
        raise Escalade('les textes P-comp de E11 ne sont pas ceux du 19/12 (même identifiant, même texte attendus)')

    # --- strates du 19/12
    pop1912 = {}
    with open(lue(C512 / 'echantillon' / 'population.jsonl'), encoding='utf-8') as f:
        for l in f:
            p = json.loads(l)
            if cle_couple(p) in pop1912:
                raise Escalade('couple en double dans population.jsonl')
            pop1912[cle_couple(p)] = p
    tirage_1912 = json_de(C512 / 'echantillon' / 'tirage.json')
    cellules_1912 = collections.Counter(cle_strate(p) for p in pop1912.values())
    if cellules_1912 != {k: v['population'] for k, v in tirage_1912['cellules'].items()}:
        raise Escalade('clé de strate du 19/12 non reconstructible (effectifs différents de tirage.json)')
    for t in tirage_1912['tirage']:
        if cle_strate(pop1912[cle_couple(t)]) != t['cellule']:
            raise Escalade('clé de strate du 19/12 non reconstructible (couple tiré : %s)' % (cle_couple(t),))
    hors = affecter_strates(lignes, pop1912)
    if hors > SEUIL_HORS_POPULATION * len(lignes):
        raise Escalade('%d couples E11 sur %d hors de population.jsonl (> 5 %%)' % (hors, len(lignes)))

    # --- couples déjà jugés le 19/12 : ceux de son tirage, pour le seul COMPTAGE (ni reference.json ni annotations ne sont ouverts)
    juges = {cle_couple(t) for t in tirage_1912['tirage']}
    if len(juges) != len(tirage_1912['tirage']):
        raise Escalade('couple en double dans le tirage du 19/12')

    # --- population et effectifs
    membres = collections.defaultdict(list)
    for r in lignes:
        membres[r['strate']].append(cle_couple(r))
    if sum(map(len, membres.values())) != len({k for v in membres.values() for k in v}):
        raise Escalade('couple en double dans la population E11')
    declarees = sorted(set(tirage_1912['cellules']) | {strate_nouveau(lg) for lg in LANGUES})
    N = {s: len(membres.get(s, [])) for s in declarees}
    if set(membres) - set(declarees) or sum(N.values()) != len(lignes):
        raise Escalade('somme des effectifs de strates différente de la population')
    effectifs = {'effectifs': {lg: {s: N[s] for s in declarees if s.split('|')[0] == lg and N[s]} for lg in LANGUES},
                 'strates_vides': [s for s in declarees if not N[s]],
                 'effectifs_19_12': {s: tirage_1912['cellules'].get(s, {}).get('population', 0) for s in declarees},
                 'totaux': {lg: sum(1 for r in lignes if r['langue'] == lg) for lg in LANGUES},
                 'total': len(lignes), 'couples_hors_population_19_12': hors}
    ecrire_json(sortie / 'effectifs.json', effectifs)
    ordonnees = sorted(lignes, key=lambda r: ordre_canonique(cle_couple(r)))
    ecrire_jsonl(sortie / 'population_e11.jsonl', ordonnees)

    # --- exclusions
    exclus_ids = {t['document']: t['raison'] for t in textes_exclus}
    present = {cle_couple(r) for r in lignes}
    non_cert = {cle_couple(r) for r in non_conclus}

    def raison_absence(k):
        i = id_texte(k[0], k[1], k[3])
        if i in exclus_ids:
            return 'texte exclu : ' + exclus_ids[i]
        if k in non_cert:
            return 'statut non_certifie dans E11'
        return 'notation absente de la sortie E11 pour ce texte'

    absents_1912 = collections.defaultdict(collections.Counter)
    for k, p in pop1912.items():
        if k not in present:
            absents_1912[cle_strate(p)][raison_absence(k)] += 1
    exclusions = {'textes_exclus': textes_exclus, 'textes_retenus': n_identiques, 'textes_total': len(passes['passe1']),
                  'couples_non_certifies_ecartes': {'par_langue': dict(collections.Counter(r['langue'] for r in non_conclus)),
                                                    'couples': [[id_texte(r['langue'], r['fiche'], r['type_de_texte']), r['notation']] for r in non_conclus]},
                  'couples_juges_19_12_hors_population_e11_nombre': len(juges - present),
                  'couples_19_12_absents_de_la_population_e11_par_strate': {s: dict(c) for s, c in absents_1912.items()}}
    ecrire_json(sortie / 'exclusions.json', exclusions)

    # --- allocation et tirage
    allocation, argv_alloc = lancer_allocation(sortie, a.processus)
    n_alloc = {s['strate']: s['n_h'] for d in allocation['langues'].values() for s in d['strates']}
    if set(n_alloc) != {s for s in declarees if N[s]}:
        raise Escalade("l'allocation ne porte pas exactement sur les strates non vides")
    detail = tirer(membres, n_alloc)
    realise = controler_realise(allocation, detail, a.processus)
    if not all(v['a_atteint'] and v['b_atteint'] and v['c_atteint'] for v in realise.values()):
        raise Escalade("l'échantillon réalisé ne tient pas les critères : %s" % realise)
    juges_tires = compter_juges(detail, juges)

    # --- feuilles et clé privée
    tires_tous = [k for d in detail.values() for k in d['tires']]
    parents = calculer_parents(sortie, {k[2] for k in tires_tous})
    besoin = set()
    for n in {k[2] for k in tires_tous}:
        besoin.update([n] + chaine_ancetres(parents, n))
    iconclass = lue(E11 / 'base' / 'iconclass.pl')
    libelles = libelles_presents(iconclass, {(n, lg) for n in besoin for lg in ('fr', 'en')})
    # libellés constatés absents : demandés à la base et non portés par elle (option (b) du contrat ; mention écrite, aucun couple écarté)
    absents = frozenset((n, lg) for n in besoin for lg in ('fr', 'en')) - frozenset(libelles)
    mentions = {lg: compter_mentions([k for k in tires_tous if k[0] == lg], absents, parents) for lg in LANGUES}
    references = {lg: json_de(C512 / 'feuilles' / ('%s.json' % lg)) for lg in LANGUES}
    for f in (C512 / 'feuilles' / ('%s.%s' % (lg, ext)) for lg in LANGUES for ext in ('json', 'md')):
        lue(f)
    attendues_1912 = dict(reversed(l.split('  ', 1)) for l in lue(C512 / 'echantillon' / 'SHA256SUMS').read_text(encoding='utf-8').splitlines() if l)
    for nom in ['feuilles/%s.%s' % (lg, ext) for lg in LANGUES for ext in ('json', 'md')] + ['scripts/03_arbre_parents.pl', 'scripts/04_feuilles.py',
                                                                                           'echantillon/tirage.json', 'echantillon/population.jsonl']:
        if attendues_1912.get(nom) != sha256_fichier(lue(C512 / nom)):
            raise Escalade('fichier du 19/12 différent de echantillon/SHA256SUMS : ' + nom)
    for f in (SOCLE / 'arbre.pl', SOCLE / 'notation.pl'):
        lue(f)
    ids_1912 = frozenset(e['id'] for f in references.values() for e in f['elements'])
    elements = elements_des_couples(tires_tous, textes, libelles, parents, ids_1912, absents)
    feuilles_produites, controles = [], {}
    for ex in EXEMPLAIRES:
        d = sortie / 'feuilles' / ex
        d.mkdir(parents=True, exist_ok=True)
        for lg in LANGUES:
            feuille = {c: references[lg][c] for c in CHAMPS_ENTETE}
            feuille['elements'] = ordonner(elements, ex, lg)
            controles['%s/%s' % (ex, lg)] = dict(controler_format(feuille, references[lg]), libelles_absents=mentions[lg])
            (d / ('%s.json' % lg)).write_text(rendu_json(feuille), encoding='utf-8')
            (d / ('%s.md' % lg)).write_text(rendu_md(feuille), encoding='utf-8')
            feuilles_produites += ['feuilles/%s/%s.json' % (ex, lg), 'feuilles/%s/%s.md' % (ex, lg)]
    for lg in LANGUES:
        if [e['id'] for e in ordonner(elements, 'A', lg)] == [e['id'] for e in ordonner(elements, 'B', lg)]:
            raise Escalade('exemplaires A et B dans le même ordre : ' + lg)
    ecrire_json(sortie / 'controle_format.json', controles)
    (sortie / 'blocage.json').unlink(missing_ok=True)        # fichier d'une version antérieure : un libellé absent ne bloque plus

    strate_de = {k: s for s, d in detail.items() for k in d['tires']}

    def inclusion(s):
        d = detail[s]
        return {'strate': s, 'N_h': d['N'], 'n_h': d['n'], 'probabilite_inclusion': '%d/%d' % (d['n'], d['N']), 'poids_fraction': str(fractions.Fraction(d['N'], d['n']))}

    cle_privee = {i: dict(langue=k[0], fiche=k[1], notation=k[2], type_de_texte=k[3], **inclusion(strate_de[k])) for i, (_, k) in elements.items()}
    ecrire_json(sortie / 'cle_privee.json', cle_privee)
    id_feuille = {k: i for i, (_, k) in elements.items()}

    cellules = {}
    for s in declarees:
        if not N[s]:
            cellules[s] = {'vide': True, 'population': 0, 'echantillon': 0, 'juges_19_12_parmi_les_tires': 0}
            continue
        d = detail[s]
        cellules[s] = {'vide': False, 'population': d['N'], 'echantillon': d['n'], 'n_allocation': n_alloc[s], 'juges_19_12_parmi_les_tires': juges_tires[s],
                       'recensement': d['n'] == d['N'], 'probabilite_inclusion': '%d/%d' % (d['n'], d['N']), 'poids_inclusion': str(fractions.Fraction(d['N'], d['n']))}
    tires = [dict(langue=k[0], fiche=k[1], notation=k[2], type_de_texte=k[3], id_feuille=id_feuille[k], **inclusion(strate_de[k]))
             for k in sorted(strate_de, key=ordre_canonique)]
    echantillon = {lg: sum(c['echantillon'] for s, c in cellules.items() if s.split('|')[0] == lg) for lg in LANGUES}
    juges_par_langue = {lg: sum(c['juges_19_12_parmi_les_tires'] for s, c in cellules.items() if s.split('|')[0] == lg) for lg in LANGUES}
    ecrire_json(sortie / 'tirage.json', {
        'graine': GRAINE, 'graine_identifiants': GRAINE_IDS, 'graines_ordre_des_feuilles': {'%s/%s' % (ex, lg): GRAINE_ORDRE % (ex, lg) for ex in EXEMPLAIRES for lg in LANGUES},
        'objectif_demi_largeur': OBJECTIF,
        'regle': "dans chaque strate, aléatoire simple sans remise de n_h couples parmi les N_h ; n_h = échantillon total de l'allocation à 0,05 "
                 "(nouveau_E11 <= 60 : n_h = N_h) ; aucun jugement antérieur réutilisé, tous les couples tirés sont à juger ; probabilité d'inclusion n_h/N_h",
        'cellules': cellules, 'tirage': tires, 'echantillon_total': dict(echantillon, total=sum(echantillon.values())),
        'charge': dict(echantillon, total=sum(echantillon.values())),
        'juges_19_12_parmi_les_tires': dict(juges_par_langue, total=sum(juges_par_langue.values())),
        'controle_echantillon_realise': realise})

    ecrire_lisezmoi(sortie, effectifs, cellules, echantillon, juges_par_langue, exclusions, allocation, realise, mentions)

    # --- manifeste et empreintes
    for chemin in (ALLOUER, MESURE / 'scripts' / 'mesurer_v2.py', RESULTATS_V2):
        lue(chemin)
    sorties = ['population_e11.jsonl', 'effectifs.json', 'allocation.json', 'allocation.md', 'tirage.json', 'notations_tirees.txt', 'parents.tsv',
               'controle_format.json', 'cle_privee.json', 'exclusions.json', 'LISEZMOI.md'] + feuilles_produites
    script = pathlib.Path(__file__).resolve()
    ecrire_json(sortie / 'MANIFESTE.json', {
        'graine': GRAINE, 'graine_identifiants': GRAINE_IDS, 'graines_ordre_des_feuilles': {'%s/%s' % (ex, lg): GRAINE_ORDRE % (ex, lg) for ex in EXEMPLAIRES for lg in LANGUES},
        'graine_des_simulations_d_allocation': allocation['graine'],
        'ecarts_au_format_du_19_12': {'libelle_iconclass_absent': {'regle': REGLE_ABSENCE, 'par_langue': mentions}},
        'commande': 'python3 -I -B %s%s' % (script, '' if sortie == RACINE else ' --sortie %s' % sortie),
        'commande_allocation': ' '.join(['python3'] + argv_alloc[1:]), 'python': platform.python_version(),
        'swipl': subprocess.run(['swipl', '--version'], capture_output=True, text=True).stdout.strip(),
        'entrees_sha256': entrees_sha, 'script_sha256': sha256_fichier(script), 'sorties_sha256': {s: sha256_fichier(sortie / s) for s in sorties}})
    archive = [ARCHIVE + '/SHA256SUMS'] if (sortie / ARCHIVE / 'SHA256SUMS').exists() else []
    couverts = sorties + ['MANIFESTE.json'] + archive + sorted(str(p.relative_to(sortie)) for d in ('scripts', 'tests') for p in (sortie / d).glob('*.py'))
    (sortie / 'SHA256SUMS').write_text(''.join('%s  %s\n' % (sha256_fichier(sortie / s), s) for s in sorted(couverts)), encoding='utf-8')
    print(json.dumps({'population': effectifs['totaux'], 'echantillon': echantillon, 'juges_19_12_parmi_les_tires': juges_par_langue}))


def ecrire_lisezmoi(sortie, effectifs, cellules, echantillon, juges_par_langue, exclusions, allocation, realise, mentions):
    t = ['# Tirage de précision à +/- 5 points : E11, commande publique, P-comp (sans réemploi)', '',
         'Conservation privée (textes). Outil de mesure indépendant du moteur ; aucun couple jugé, aucun jugement du 19/12 réutilisé ni recopié. Rien de P-réel.', '',
         '## Commande', '', '    python3 -I -B scripts/tirer_precision_e11.py', '',
         'Graine principale %d. Graine des identifiants : `%s`. Graines des ordres des feuilles : %s.' % (
             GRAINE, GRAINE_IDS, ', '.join('`%s`' % (GRAINE_ORDRE % (ex, lg)) for ex in EXEMPLAIRES for lg in LANGUES)),
         'La commande exacte et les empreintes sont dans `MANIFESTE.json` ; contrôle : `sha256sum -c SHA256SUMS` ; tests (chemin `tests` seul, pour ne pas collecter',
         "ceux de l'archive) : `PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider tests`.", '',
         '## Ancien tirage (remplacé)', '',
         "`%s/` : le premier tirage, qui réutilisait les jugements du 19/12, déplacé intact (son `SHA256SUMS` se vérifie depuis ce dossier). Il n'est pas" % ARCHIVE,
         'à annoter. Ses fichiers privés disent quels couples avaient été jugés le 19/12 : ne pas les remettre aux annotateurs. Les chemins de son MANIFESTE sont ceux',
         "d'avant le déplacement ; ne pas relancer son script sur place (il récrirait l'archive).", '',
         '## Fichiers', '',
         '- `feuilles/{A,B}/{fr,en}.{json,md}` : seuls fichiers à remettre aux annotateurs, au format des feuilles du 19/12 (question, table des réponses,',
         '  accompagnement, format de réponse, ancêtres et libellés). A et B : mêmes éléments, mêmes identifiants, ordres différents. `controle_format.json` :',
         '  comparaison automatique des clés et des textes fixes avec les feuilles du 19/12.',
         "- `cle_privee.json` (PRIVÉ) : identifiant opaque, couple, strate, probabilité d'inclusion. `tirage.json` (PRIVÉ) : strates, couples tirés, probabilités,",
         '  critères sur les tailles réalisées. Aucun des deux ne dit quels couples avaient été jugés le 19/12.',
         '- `population_e11.jsonl` (PRIVÉ, porte statut et strate), `effectifs.json`, `allocation.json`/`.md` (sortie de `allouer_echantillon.py`, non modifié),',
         '  `notations_tirees.txt` et `parents.tsv` (ancêtres, `03_arbre_parents.pl` du 19/12), `exclusions.json` (tout ce qui est écarté, avec la raison).', '',
         '## Effectifs', '',
         "`n_h alloc.` est l'échantillon total de `allocation.md` ; `n_h` est la taille réalisée (seule différence : `nouveau_E11`, recensée). Tous les couples",
         "tirés sont à juger : la charge est n_h. La colonne « dont jugés au 19/12 » est un nombre donné à titre d'information. Dans `allocation.md`, la colonne",
         '« déjà jugés » vaut 0 parce que l\'allocation est lancée sans réemploi (les n_h n\'en dépendent pas) et sa « charge » ignore le recensement.', '',
         '| strate | N_h (19/12) | N_h (E11) | n_h alloc. | n_h (à juger) | dont jugés au 19/12 |', '|---|---|---|---|---|---|']
    for s, c in sorted(cellules.items()):
        nom = s.replace('|', '\\|')
        if c['vide']:
            t.append('| %s | %d | 0 (vide) | | 0 | 0 |' % (nom, effectifs['effectifs_19_12'][s]))
        else:
            t.append('| %s | %d | %d | %d | %d | %d |' % (nom, effectifs['effectifs_19_12'][s], c['population'], c['n_allocation'], c['echantillon'],
                                                         c['juges_19_12_parmi_les_tires']))
    for lg in LANGUES:
        t.append('| **total %s** | %d | %d | %d | **%d** | %d |' % (lg, sum(effectifs['effectifs_19_12'][s] for s in cellules if s.split('|')[0] == lg),
                                                              effectifs['totaux'][lg], allocation['echantillon_total'][lg], echantillon[lg], juges_par_langue[lg]))
    t += ['', 'Charge (couples à juger) : en %d, fr %d, total %d ; dont jugés au 19/12 : en %d, fr %d, total %d (couples de l\'échantillon du 19/12, réemplois du 14/12 compris).'
          % (echantillon['en'], echantillon['fr'], echantillon['en'] + echantillon['fr'], juges_par_langue['en'], juges_par_langue['fr'],
             juges_par_langue['en'] + juges_par_langue['fr']), '',
          '## Erratum au protocole (§ 12)', '',
          'Les « 1 256 fr et 883 en » du § 12 de PROTOCOLE_C5_SUIVANTE_RAPPEL.md correspondent à l\'étape 1 (analytique) seule de l\'allocation',
          '(`mesure_v2/RESULTATS_V2.md`, « Sensibilité à l\'objectif »). La procédure complète (étape 2, mise à l\'échelle par simulation) donne environ 1 433 fr et',
          "1 070 en sur les effectifs du 19/12 (même document, « Charge nette selon l'objectif »). Sur E11 : étape 1 fr %d, en %d ; procédure complète fr %d, en %d."
          % (allocation['langues']['fr']['etape_1']['echantillon_total'], allocation['langues']['en']['etape_1']['echantillon_total'],
             allocation['echantillon_total']['fr'], allocation['echantillon_total']['en']),
          "Le protocole n'est pas modifié ici (correction au dépôt par l'orchestration).", '',
          '## Écarts au format du 19/12', '',
          "Libellé Iconclass absent (décision de l'orchestration, option (b)) : %s." % REGLE_ABSENCE,
          'Éléments portant la mention : %s (compte par feuille, identique en A et B ; détail des champs dans `controle_format.json` et `MANIFESTE.json`).'
          % ', '.join('%s %d' % (lg, mentions[lg]['elements_portant_une_mention']) for lg in LANGUES),
          "Hors ces mentions, les feuilles suivent le format du 19/12 (clés et textes fixes vérifiés).", '',
          '## Exclusions', '',
          'Textes retenus : %d sur %d. Écartés : %s.' % (exclusions['textes_retenus'], exclusions['textes_total'],
                                                      ', '.join('%s (%s)' % (x['document'], x['raison']) for x in exclusions['textes_exclus'])),
          'Couples `non_certifie` écartés des textes retenus : %s. Couples jugés le 19/12 hors de la population E11 : %d.'
          % (', '.join('%s %d' % kv for kv in sorted(exclusions['couples_non_certifies_ecartes']['par_langue'].items())),
             exclusions['couples_juges_19_12_hors_population_e11_nombre']), '',
          '## Critères sur les tailles réalisées', '',
          '| langue | (a) | (b) | (c) | couverture KG minimale | demi-largeur garantie maximale (espérance simulée) |', '|---|---|---|---|---|---|']
    for lg, v in sorted(realise.items()):
        t.append('| %s | %s | %s | %s | %.4f | %.4f |' % (lg, v['a_atteint'], v['b_atteint'], v['c_atteint'], v['couverture_korn_graubard_minimale'],
                                                        v['demi_largeur_garanti_maximale']))
    t += ['', "## Probabilités d'inclusion et limites", '',
          "- Dans chaque strate : tirage aléatoire simple sans remise de n_h couples parmi les N_h ; probabilité d'inclusion n_h/N_h, sans condition.",
          '- Écart avec le § 5 du protocole (« les couples déjà jugés le 19/12 comptent dans l\'échantillon de leur strate ») : décision de l\'orchestration, les',
          '  jugements du 19/12 ne sont pas réutilisés. Le § 5 est à corriger au dépôt.',
          "- Un annotateur qui a jugé au 19/12 peut reconnaître un couple : à prendre en compte pour le choix des annotateurs.",
          "- L'allocation (inchangée) garde parmi ses hypothèses de taux les taux observés au 19/12 par strate (agrégats) : cela peut peser sur les tailles, non sur le",
          '  choix des couples dans une strate.',
          '- Strates et attributs (S1/S2, filtres) : ceux du 19/12, non ceux de E11.',
          "- L'objectif de 5 points vaut pour la langue entière ; `nouveau_E11` est recensée, son taux supposé n'a pas d'effet.", '']
    (sortie / 'LISEZMOI.md').write_text('\n'.join(t), encoding='utf-8')


if __name__ == '__main__':
    main()
