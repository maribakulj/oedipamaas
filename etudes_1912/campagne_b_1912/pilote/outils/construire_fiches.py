#!/usr/bin/env python3
"""Fiches de relecture VIDES et PRÉ-REMPLIES des deux familles du pilote de la campagne B (étape 1 du § 6 de PROCEDURE_RELECTURE.md).

Usage : python3 -I construire_fiches.py [--sortie DOSSIER] [--base DOSSIER_BASE] [--freq freq_reel.tsv] [--diag DOSSIER_SORTIES_DIAGNOSTIC]
                                         [--procedure PROCEDURE_RELECTURE.md] [--date AAAA-MM-JJ]

Entrées, en lecture seule : requetes_index.pl et iconclass.pl de la base (atomes `nom` et libellés), `freq_reel.tsv` (clés lues dans le corpus et
leurs EFFECTIFS AGRÉGÉS : n_textes, n_institutions ; les colonnes `formes`, `sources`, `strates` ne sont PAS lues), les sorties du diagnostic des noms
(d2_variante_0/6, d2_contexte : indicateurs de clés parasites), la procédure (pour son empreinte).
Sorties : fiches/fiche_<famille>_v1.md, outils/stats_fiches.json, outils/ENTREES.sha256.

Aucun champ de jugement n'est rempli. Aucune sortie du moteur sur des textes, aucun texte du corpus ni du banc n'entre dans une fiche (aveugle du
relecteur, PROCEDURE_RELECTURE.md § 7.3) : seulement des clés, des effectifs agrégés, des notations, leurs libellés Iconclass et leurs listes de noms.
Les clés v2 sont une PROPOSITION NON ADOPTÉE (DIAGNOSTIC.md § 2.4 A1 et § 5.3 N1), calculée par kit/cles.py.
"""
import argparse
import collections
import csv
import hashlib
import json
import os
import re
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
sys.path.insert(0, ICI)
sys.path.insert(0, os.path.join(RACINE, 'kit'))
import lecture_requetes  # noqa: E402
from cles import cle_v1, cle_v2  # noqa: E402

LANGUES = ('fr', 'en')
GENERATEUR = 'construire_fiches.py'

# --- les deux familles : listes de RECHERCHE (le script ne retient une clé que si elle existe dans la base ou dans le corpus lu) --------------------
FAMILLES = [
    dict(
        id='P-1', slug='joseph', titre='Joseph', nature='personnes ; une clé, plusieurs référents',
        choix="choix de l'orchestrateur, 19/12 (pilote limité aux personnes et groupes nommés)",
        recherche=["JOSEPH", "JOSEPH DE NAZARETH", "JOSEPH OF NAZARETH", "JOSEPH OF ARIMATHAEA", "JOSEPH OF ARIMATHEA", "JOSEPH D'ARIMATHIE",
                   "JOSEPH D\u2019ARIMATHIE", "JOSEPH D'ARIMATHEE", "JOSEPH;", "SAINT JOSEPH", "ST JOSEPH", "SAINT-JOSEPH"],
        voisines=r"(^|[^A-Z])(JOSEPH|ARIMATH\w*|NAZARETH)([^A-Z]|$)",
        voisines_base_seulement=True,
        generiques=[],
        groupe=False,
    ),
    dict(
        id='P-2', slug='jupiter', titre='Jupiter (Zeus)', nature="personne mythologique ; un référent probable, plusieurs clés selon la tradition (latine, grecque), homonyme astronomique",
        choix="choix de l'orchestrateur, 19/12, en remplacement des Mages (aucune notation à nom entre parenthèses : une clôture n'y aurait aucun effet sur le codage ; fiche écartée gardée sous ecartees/)",
        recherche=["JUPITER", "JUPPITER", "IUPITER", "JOVE", "JOVIS", "ZEUS", "ZEUS OLYMPIEN", "JUPITER AMMON", "JUPITER CAPITOLIN", "OLYMPIAN ZEUS"],
        voisines=r"(^|[^A-Z])(JUPP?ITER|IUPITER|JOVE|JOVIS|ZEUS)([^A-Z]|$)",
        voisines_base_seulement=True,
        generiques=[],
        groupe=False,
    ),
]

PHASES = ["prise en main (lecture de la consigne et de la fiche)", "ouverture de la famille (notations ancres, candidats Iconclass)",
          "sources : recherche et lecture (C)", "individus (D)", "alias et distinctions (E)", "critères (F)",
          "décision de clôture (G)", "relecture de la fiche et signature (H, I)", "autre (à préciser)"]

CRITERES = [
    ("E1", "Périmètre déclaré : corpus, édition, date, types d'individus, langues", "tuple de portée, en B", "exigé", "exigé", "exigé (énoncé)"),
    ("E2", "Sources nommées : auteur, titre, édition, année, lieu, URL ou cote, licence, date de consultation, état de vérification",
     "tableau C, une ligne par source", "exigé (≥ 1)", "exigé (≥ 3 indépendantes)", "non"),
    ("E3", "Règle d'énumération reproductible : requête, recherche en texte, sommaire parcouru, nombre de résultats",
     "requêtes consignées, extrait conservé si la licence le permet", "exigé", "exigé", "non"),
    ("E4", "Saturation : deux sources supplémentaires consécutives, indépendantes des précédentes, n'ajoutent aucun individu",
     "colonne « nouveaux individus » du tableau C", "non", "exigé", "non"),
    ("E5", "Alias et distinctions : noms par langue, clés produites, élément qui distingue deux individus de même clé, avec sa source",
     "tableaux D et E", "exigé", "exigé", "exigé (par les cas)"),
    ("E6", "Identification des individus : identifiant interne stable et au moins un identifiant externe relevé dans la base elle-même (jamais de mémoire)",
     "colonne identifiants externes, avec URL", "exigé", "exigé", "non"),
    ("E7", "Contrôle de rappel : tirage seedé de n individus dans une source non utilisée pour construire la liste (§ 3.1)",
     "tirage, résultat, graine", "facultatif", "exigé", "non"),
    ("E8", "Signature et version : code relecteur, date, version de la fiche, empreinte ; seconde lecture selon le dispositif", "bloc I",
     "exigé", "exigé", "non"),
    ("E9", "Contre-exemple (postulat seulement) : un cas où le postulat ne doit pas s'appliquer, testé", "cas et test", "non", "non", "exigé"),
]

LIGNE_PORTEE = ("cette clôture vaut pour la portée X ; elle n'affirme rien hors de X ; "
                "sa transposition au domaine du K exige un postulat de portée distinct, affiché")


# --- utilitaires ---------------------------------------------------------------------------------------------------------------------------------
def sha256_fichier(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''):
            h.update(b)
    return h.hexdigest()


def sha256_texte(t):
    return hashlib.sha256(t.encode('utf-8')).hexdigest()


def cel(x):
    """cellule de tableau Markdown"""
    return str(x).replace('|', '\\|').replace('\n', ' ').strip()


def tableau(entetes, lignes):
    out = ['| ' + ' | '.join(entetes) + ' |', '|' + '|'.join('---' for _ in entetes) + '|']
    for l in lignes:
        out.append('| ' + ' | '.join(cel(c) for c in l) + ' |')
    return '\n'.join(out)


def lire_tsv(chemin):
    with open(chemin, encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f, delimiter='\t'))


def base_de(notation):
    """`11H(JOSEPH)0` -> `11H(JOSEPH)` (même règle que candidats_iconclass.py du 17/12) ; sans nom entre parenthèses : None."""
    m = re.match(r"^([0-9A-Z]+\([^)]+\))", notation)
    return m.group(1) if m and '...' not in m.group(1) else None


def nom_de_base(base):
    return re.match(r"^[0-9A-Z]+\(([^)]+)\)", base).group(1)


def unesc(s):
    return s.replace("\\'", "'")


def lire_libelles(chemin_ic, notations):
    """libelle/3 (fr, en) et mot_cle/3 (fr, en) des notations demandées, lus dans iconclass.pl (même motif que libelles_iconclass.py du 17/12)."""
    lib = collections.defaultdict(dict)
    mots = collections.defaultdict(lambda: collections.defaultdict(list))
    pl = re.compile(r"^libelle\('((?:[^'\\]|\\.)*)', '(en|fr)', '((?:[^'\\]|\\.)*)'\)\.$")
    pm = re.compile(r"^mot_cle\('((?:[^'\\]|\\.)*)', '(en|fr)', '((?:[^'\\]|\\.)*)'\)\.$")
    with open(chemin_ic, encoding='utf-8') as f:
        for l in f:
            if l.startswith('libelle('):
                m = pl.match(l.rstrip('\n'))
                if m:
                    n = unesc(m.group(1))
                    if n in notations:
                        lib[n][m.group(2)] = unesc(m.group(3))
            elif l.startswith('mot_cle('):
                m = pm.match(l.rstrip('\n'))
                if m:
                    n = unesc(m.group(1))
                    if n in notations:
                        mots[n][m.group(2)].append(unesc(m.group(3)))
    return lib, mots


def tete_mot_cle(mot):
    """noms_propres:tete_mot_cle/2 : « Pierre (St) » -> « Pierre »"""
    i = mot.find(' (')
    return mot[:i] if i >= 0 else mot


# --- données ---------------------------------------------------------------------------------------------------------------------------------------
class Donnees:
    def __init__(self, a):
        self.lignes, erreurs = lecture_requetes.lire(os.path.join(a.base, 'requetes_index.pl'))
        if erreurs:
            raise SystemExit(f"{erreurs} ligne(s) de requetes_index.pl illisibles : arrêt (aucun repli)")
        # clés de la base : (langue, clé) -> {notation -> {conditions requises}} ; types par notation
        self.cle_notations = collections.defaultdict(lambda: collections.defaultdict(set))
        self.type_de = {}
        self.statut_de = {}
        for l in self.lignes:
            self.type_de[(l['notation'], l['langue'])] = l['type']
            self.statut_de[(l['notation'], l['langue'])] = l['statut']
            for cond, atome, req in l['atomes']:
                for k in atome:
                    d = self.cle_notations[(l['langue'], k)][l['notation']]
                    if req:
                        d.add(cond)
        # corpus : effectifs agrégés SEULS
        self.corpus = {}
        for r in lire_tsv(a.freq):
            self.corpus[(r['langue'], r['cle'])] = (int(r['n_textes']), int(r['n_institutions']))
        # noms des notations d'individu (nom entre parenthèses) : (clé) -> {bases}
        self.noms_de_base = collections.defaultdict(set)
        for l in self.lignes:
            if l['type'] in ('individu', 'recit'):
                b = base_de(l['notation'])
                if b and b == l['notation']:
                    self.noms_de_base[cle_v1(nom_de_base(b))].add(b)
        # diagnostic des noms : listes V0 / V6 et contexte « complement »
        def lire_var(nom):
            d = {}
            for r in lire_tsv(os.path.join(a.diag, nom)):
                d[(r['notation'], r['langue'])] = set(r['cles'].split('|')) if r['cles'] else set()
            return d
        self.v0, self.v6 = lire_var('d2_variante_0.tsv'), lire_var('d2_variante_6.tsv')
        self.complement = set()
        for r in lire_tsv(os.path.join(a.diag, 'd2_contexte.tsv')):
            if r['ctx'] == 'complement' and r['gardee'] == 'oui':
                self.complement.add((r['notation'], r['langue'], r['cle']))

    def existe(self, lk):
        return lk in self.cle_notations or lk in self.corpus

    def effectifs(self, lk):
        nots = self.cle_notations.get(lk, {})
        S = sum(1 for c in nots.values() if 'S' in c)
        N = sum(1 for c in nots.values() if 'N' in c)
        types = collections.Counter(self.type_de[(n, lk[0])] for n in nots)
        nt, ni = self.corpus.get(lk, (0, 0))
        return dict(notations=len(nots), S=S, N=N, individu=types.get('individu', 0) + 0, types=dict(types), n_textes=nt, n_institutions=ni,
                    base=lk in self.cle_notations, corpus=lk in self.corpus)

    def indicateurs(self, notation, langue, cle):
        """indicateurs MÉCANIQUES de clé parasite (DIAGNOSTIC.md § 3) ; ce ne sont pas des jugements"""
        f = []
        a0, a6 = self.v0.get((notation, langue)), self.v6.get((notation, langue))
        if a0 is not None and a6 is not None and cle in a0 and cle not in a6:
            f.append('retirée par la règle V6 du diagnostic')
        if (notation, langue, cle) in self.complement:
            f.append("complément d'un nom de relation (« père de X »)")
        autres = self.noms_de_base.get(cle, set()) - {base_de(notation) or notation}
        if autres:
            f.append('nom de la notation ' + ', '.join(sorted(autres)[:2]))
        return f


def retenir(d, fam):
    """clés retenues : celles de la liste de recherche qui existent (base ou corpus) ; les autres sont rapportées comme absentes"""
    ret, absentes = [], []
    for lg in LANGUES:
        for k in fam['recherche']:
            (ret if d.existe((lg, k)) else absentes).append((lg, k))
    return ret, absentes


def voisines(d, fam, retenues):
    rx = re.compile(fam['voisines'])
    ens = set(d.cle_notations) | (set() if fam['voisines_base_seulement'] else set(d.corpus))
    sel = sorted(k for k in ens if rx.search(k[1]) and k not in set(retenues))
    for k in fam['generiques']:
        if k not in sel and d.existe(k):
            sel.append(k)
    corpus_seul = 0
    if fam['voisines_base_seulement']:
        corpus_seul = sum(1 for k in d.corpus if rx.search(k[1]) and k not in d.cle_notations and k not in set(retenues))
    return sel, corpus_seul


# --- candidats Iconclass ---------------------------------------------------------------------------------------------------------------------------
def candidats(d, retenues):
    """notations dont une condition (S ou N) porte l'une des clés retenues : {notation: {langue: [(cond, atome, requis)]}}"""
    ks = collections.defaultdict(set)
    for lg, k in retenues:
        ks[lg].add(k)
    out = collections.defaultdict(lambda: collections.defaultdict(list))
    for l in d.lignes:
        for cond, atome, req in l['atomes']:
            if ks[l['langue']] & set(atome):
                out[l['notation']][l['langue']].append((cond, atome, req))
    return out, ks


def requis_txt(lst, cles):
    s = {c for (c, a, r) in lst if r and set(a) & cles}
    return ','.join(sorted(s)) if s else 'aucune'


def liste_noms(d, notation_ou_groupe, langue, atomes_par_notation, famille_cles):
    """atomes distincts (avec nombre de notations) d'une langue, clés hors famille marquées par leurs indicateurs"""
    cpt = collections.Counter()
    ind = collections.defaultdict(set)
    for n in notation_ou_groupe:
        vus = set()
        for cond, atome, req in atomes_par_notation[n].get(langue, []):
            if atome in vus:
                continue
            vus.add(atome)
            cpt[atome] += 1
            for k in atome:
                if k not in famille_cles:
                    ind[(atome, k)].update(d.indicateurs(n, langue, k))
    parts = []
    for atome, c in sorted(cpt.items(), key=lambda x: (-x[1], x[0])):
        noms = []
        for k in atome:
            if k in famille_cles:
                noms.append(k)
            else:
                f = sorted(ind[(atome, k)])
                noms.append(k + (' ⚠[' + ' ; '.join(f) + ']' if f else ' (hors famille)'))
        parts.append('[' + ' ; '.join(noms) + ']' + (f' ×{c}' if c > 1 else ''))
    return ' ; '.join(parts), ind


# --- rendu -----------------------------------------------------------------------------------------------------------------------------------------
def rendre(d, fam, lib, mots, ctx):
    ret, absentes = ctx['retenues'][fam['id']]
    vois, corpus_seul = ctx['voisines'][fam['id']]
    cand, ks = ctx['candidats'][fam['id']]
    L = []
    w = L.append
    w(f"# Fiche de relecture : {fam['id']} « {fam['titre']} », version v1")
    w('')
    w("> **Fiche préparée par script (étape 1 du § 6 de la procédure). Elle est vide de tout jugement.** Les champs B, C, D (tableau des individus), E, F, G, H et I sont à "
      "remplir par le relecteur ; une case vide veut dire « non fait ». Aucune sortie du moteur sur des textes, aucun texte du corpus ni du banc n'y figure "
      "(aveugle, § 7.3). Ce qui est pré-rempli vient d'Iconclass (notations, libellés, listes de noms compilées) et de comptes agrégés ; "
      "**rien de cela n'est une attestation** : ni la présence d'une clé ou d'une notation, ni un effectif, ne ferme un ensemble d'individus (§ 2).")
    w('')
    # ---- A
    w('## A. Identification')
    w('')
    w(tableau(['champ', 'valeur'], [
        ['famille', f"{fam['id']} « {fam['titre']} » ({fam['nature']}) ; {fam['choix']}"],
        ['version de la fiche', 'v1 (fichier `fiche_%s_v1.md` ; une correction après signature est une nouvelle version, jamais une modification sur place)' % fam['id']],
        ['code du relecteur', '…'],
        ['date de début / date de fin', '… / …'],
        ['version de la procédure', f"`PROCEDURE_RELECTURE.md` (campagne B, 17/12/2026), SHA-256 `{ctx['sha_procedure']}`"],
        ['avenant du 19/12 appliqué à cette fiche', "le périmètre d'une clôture est un objet explicite : le champ B porte une portée structurée "
         "`portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)` ; chaque décision de clôture du champ G cite l'identifiant de sa portée. "
         "Cet avenant n'est pas encore reporté dans le document de procédure."],
        ['base Iconclass compilée', f"`base_main_1912` : `requetes_index.pl` SHA-256 `{ctx['sha_requetes']}` ; `iconclass.pl` SHA-256 `{ctx['sha_iconclass']}`"],
        ['générateur', f"`{GENERATEUR}` SHA-256 `{ctx['sha_generateur']}` ; préparée le {ctx['date']}"],
    ]))
    w('')
    w('### A.1 Clés (L, Cle) couvertes et effectifs agrégés')
    w('')
    w("Une « clé » est ce que le moteur calcule d'un nom (`normaliser_nom`), non un individu. Les clés ci-dessous sont celles de la famille **relevées** dans les atomes "
      "`nom` de la base compilée ou dans la liste des clés lues dans le corpus réel (4 000 textes ; 2 000 par langue) ; aucune n'est inventée. "
      "Colonnes : `notations` = notations dont une condition porte la clé ; `S`, `N` = notations où la clé est **requise** par la condition suffisante, "
      "nécessaire ; `individu` = notations de type individu ; `textes`, `institutions` = effectifs agrégés du corpus (nombre de textes sur 2 000 où le moteur lit la clé, "
      "nombre d'institutions). **Information de priorité seulement : elle ne sert pas à juger.**")
    w('')
    lignes = []
    for lg, k in ret:
        e = d.effectifs((lg, k))
        prov = '+'.join(x for x, ok in (('base', e['base']), ('corpus', e['corpus'])) if ok)
        lignes.append([lg, f"`{k}`", prov, e['notations'], e['S'], e['N'], e['individu'], e['n_textes'], e['n_institutions'],
                       ', '.join(f"{t} {n}" for t, n in sorted(e['types'].items())) or '—'])
    w(tableau(['langue', 'clé', 'présente dans', 'notations', 'S', 'N', 'individu', 'textes', 'institutions', 'types des notations'], lignes))
    w('')
    if absentes:
        w("Clés cherchées et **absentes** de la base et du corpus lu (aucune n'est créée) : " + ', '.join(f"{lg}:`{k}`" for lg, k in absentes) + '.')
        w('')
    w('### A.2 Durée par phase (min)')
    w('')
    w("À consigner à la minute, séance par séance (séances de 90 minutes au plus). Chaque séance est aussi ajoutée au journal (`journal.py`). Ces durées remplacent "
      "les hypothèses du § 8 ; elles ne servent pas à juger le relecteur.")
    w('')
    w(tableau(['phase', 'séance 1', 'séance 2', 'séance 3', 'séance 4', 'total (min)', 'remarque'], [[p, '', '', '', '', '', ''] for p in PHASES] + [['**total**', '', '', '', '', '', '']]))
    w('')
    # ---- B
    w('## B. Périmètre (E1) : portée de la clôture')
    w('')
    w("Une clôture est toujours **relative à une portée**. La portée est un objet de la fiche, pas un détail : `portee(Id, Corpus, Edition, Date, TypesIndividus, Langues)`. "
      "Elle **n'est pas** le `perimetre(iconographie_fr)` que déclare un K nommé. Une attestation relative à un corpus ne devient jamais, implicitement, une exhaustivité globale.")
    w('')
    if fam['groupe']:
        w("**Plusieurs portées sont possibles** : pour un groupe dont les sources donnent des listes différentes, une portée **par liste de source** ; chaque liste est gardée "
          "séparément, sans fusion (§ 3.2). L'effectif et les noms ne sont pas donnés par la source primaire : ne rien supposer.")
    else:
        w("Une famille peut avoir plusieurs portées (par exemple une par source ou par corpus). Donner un identifiant à chacune.")
    w('')
    w('Gabarit (à remplir ; une ligne par portée) :')
    w('')
    w('```')
    w("portee(<id>, '<corpus>', '<édition>', '<AAAA-MM-JJ>', [<types d'individus>], [<langues>]).")
    w('```')
    w('')
    w('Exemple, **sans valeur** (il montre la forme ; il n\'atteste rien, ne concerne pas cette famille et ne doit pas être recopié) :')
    w('')
    w('```')
    w("portee(p_vulgate_nt, 'Nova Vulgata', 'editio typica altera', '2026-12-19', [personne], [la, fr, en]).   % exemple, sans valeur")
    w('```')
    w('')
    w(tableau(['id de portée', 'corpus', 'édition', 'date', 'types d\'individus', 'langues', 'raisons du choix', 'hors périmètre, et pourquoi'],
              [['', '', '', '', '', '', '', ''] for _ in range(3)]))
    w('')
    w("Ligne `portee(…)` correspondante (une par portée ci-dessus) :")
    w('')
    w('```')
    w('…')
    w('```')
    w('')
    # ---- C
    w('## C. Sources consultées (E2, E3)')
    w('')
    w("Une ligne par source. Les extraits ne sont conservés que si la licence le permet ; sinon : la référence, l'URL, le passage cité en une ligne et l'empreinte de ce qui a été lu. "
      "Un identifiant externe est relevé **dans la base consultée**, avec URL et date : jamais de mémoire.")
    w('')
    w(tableau(['id source', 'référence complète', 'URL ou cote', 'licence', 'date de consultation', 'état (ouverte et lue / index seulement / non ouverte)',
               'requête ou parcours', 'nb de résultats', 'individus nouveaux', 'extrait (droit de conservation ?)', 'empreinte de ce qui a été lu'],
              [['', '', '', '', '', '', '', '', '', '', ''] for _ in range(4)]))
    w('')
    # ---- D
    w('## D. Individus')
    w('')
    w('### D.1 Candidats tirés d\'Iconclass (information de départ, pas une liste d\'individus)')
    w('')
    w("Notations de la base compilée dont une condition (suffisante S ou nécessaire N) porte l'une des clés retenues en A.1, avec leurs libellés fr et en lus dans `iconclass.pl`. "
      "Une notation candidate n'est **pas** un individu de la famille : c'est ce qu'Iconclass associe à la clé. La liste des individus se construit d'après les sources du tableau C, "
      "non d'après cette liste. **Clés hors famille** : les listes de noms compilées contiennent parfois la clé d'un autre individu ou d'un autre objet (« clés parasites », "
      "DIAGNOSTIC.md § 3) ; elles sont signalées **sans être corrigées**. Les indicateurs ⚠ sont mécaniques (règle V6 du diagnostic : suppression d'un complément de nom de relation ou "
      "de noms de membres de groupe ; contexte « complément » ; clé égale au nom d'une autre notation d'individu) ; ils n'établissent rien. "
      "Une clé hors famille sans ⚠ est simplement affichée « (hors famille) ».")
    w('')
    notations = sorted(cand)
    bases = collections.defaultdict(list)
    autres = []
    for n in notations:
        b = base_de(n)
        (bases[b].append(n) if b else autres.append(n))
    cles_de = {lg: ks[lg] for lg in LANGUES}
    flags_total = []
    nb_cand_bases, nb_cand_autres = len(bases), len(autres)
    w(f"**D.1.a Notations à nom entre parenthèses, groupées par notation de base ({nb_cand_bases} base(s))**")
    w('')
    if bases:
        lignes = []
        for b in sorted(bases):
            ns = bases[b]
            types = collections.Counter(t for (_, t) in {(n, d.type_de[(n, lg)]) for n in ns for lg in cand[n]})
            nom = cle_v1(nom_de_base(b))
            ok = 'oui' if any(nom in cles_de[lg] for lg in LANGUES) else 'non'
            row = [f"`{b}`", ok, len(ns), ', '.join(f"{t} {c}" for t, c in sorted(types.items())),
                   lib.get(b, {}).get('fr', '—'), lib.get(b, {}).get('en', '—')]
            for lg in LANGUES:
                keys = sorted({k for n in ns for (_, a, _) in cand[n].get(lg, []) for k in a if k in cles_de[lg]})
                txt, ind = liste_noms(d, ns, lg, cand, cles_de[lg])
                for (atome, k), fl in ind.items():
                    if fl:
                        flags_total.append((b, lg, k, '; '.join(sorted(fl))))
                req = {c for n in ns for (c, a, r) in cand[n].get(lg, []) if r and set(a) & cles_de[lg]}
                row += [', '.join(keys) or '—', ','.join(sorted(req)) or 'aucune', txt or '—']
            lignes.append(row)
        w(tableau(['notation de base', 'son nom est une clé de la famille', 'notations sous la base portant une clé', 'types',
                   'libellé fr', 'libellé en', 'clés de la famille (fr)', 'requise (fr)', 'listes de noms (fr)',
                   'clés de la famille (en)', 'requise (en)', 'listes de noms (en)'], lignes))
    else:
        w('_Aucune notation à nom entre parenthèses ne porte une clé de la famille._')
    w('')
    w(f"**D.1.b Autres notations (sans nom entre parenthèses : classes, scènes…), une ligne par notation ({nb_cand_autres} notation(s))**")
    w('')
    if autres:
        lignes = []
        for n in autres:
            lgs = [lg for lg in LANGUES if lg in cand[n]]
            types = sorted({d.type_de[(n, lg)] for lg in lgs})
            row = [f"`{n}`", ', '.join(types), lib.get(n, {}).get('fr', '—'), lib.get(n, {}).get('en', '—')]
            for lg in LANGUES:
                if lg in cand[n]:
                    keys = sorted({k for (_, a, _) in cand[n][lg] for k in a if k in cles_de[lg]})
                    txt, ind = liste_noms(d, [n], lg, cand, cles_de[lg])
                    for (atome, k), fl in ind.items():
                        if fl:
                            flags_total.append((n, lg, k, '; '.join(sorted(fl))))
                    row += [', '.join(keys), requis_txt(cand[n][lg], cles_de[lg]), txt]
                else:
                    row += ['—', '—', '—']
            lignes.append(row)
        w(tableau(['notation', 'type', 'libellé fr', 'libellé en', 'clés de la famille (fr)', 'requise (fr)', 'listes de noms (fr)',
                   'clés de la famille (en)', 'requise (en)', 'listes de noms (en)'], lignes))
    else:
        w('_Aucune._')
    w('')
    if ctx['generiques'].get(fam['id']):
        gen = ctx['generiques'][fam['id']]
        w(f"**D.1.c Notations voisines portées par une clé générique, NON retenue** (section `{gen['prefixe']}*`, celle des notations retenues). "
          "La compilation donne à ces scènes une clé de nom commun (" + ', '.join(f"{lg}:`{k}`" for lg, k in fam['generiques']) +
          ") et non la clé d'un nom du groupe : elles sont listées pour que le relecteur voie ce qu'Iconclass dit du groupe hors des clés nommées. "
          "Ce ne sont pas des candidats de la famille au même titre que D.1.a et D.1.b.")
        w('')
        lignes = [[f"`{n}`", lg, t, lib.get(n, {}).get('fr', '—') if lg == 'fr' else lib.get(n, {}).get('en', '—'), ', '.join(sorted(cs))]
                  for (n, lg, t, cs) in gen['lignes']]
        w(tableau(['notation', 'langue', 'type', 'libellé (dans la langue de la ligne)', 'clé générique portée'], lignes))
        w('')
    w('**D.1.d Clés hors famille signalées dans les listes ci-dessus (⚠)**')
    w('')
    flags_total = sorted(set(flags_total))
    if flags_total:
        w(tableau(['notation (base ou notation)', 'langue', 'clé hors famille', 'indicateurs'], [[f"`{a}`", b, f"`{c}`", e] for a, b, c, e in flags_total]))
    else:
        w('_Aucune clé hors famille n\'est signalée par les indicateurs mécaniques._')
    w('')
    w('### D.2 Individus (à remplir : une ligne par individu)')
    w('')
    w("Identifiant interne `%s-nn` stable (une correction ne le change pas). Les clés produites sont calculées avec `cles.py` (clé v1 = clé actuelle du moteur ; clé v2 = proposition non adoptée). "
      "Une clé produite par un nom **incertain** est marquée. « Incertitude » n'est jamais vide : « aucune » doit être justifié." % fam['id'])
    w('')
    w(tableau(['id interne', 'nom principal (langue)', 'noms par langue (fr, en, latin, autres) avec statut certain/incertain et source', 'clés du moteur produites (L, Cle)',
               'nature (personne, figure sacrée, divinité, groupe, lieu, autre)', 'éléments de distinction (dates, fonction, rôle narratif, attribut, source)',
               'identifiants externes (notation Iconclass avec libellé lu ; identifiant d\'autorité relevé dans la base, URL)', 'sources du fait (lignes de C)', 'incertitude'],
              [[f"{fam['id']}-{i:02d}", '', '', '', '', '', '', '', ''] for i in range(1, 4)]))
    w('')
    # ---- E
    w('## E. Alias et distinctions (E5)')
    w('')
    w("Une paire d'individus ne peut pas être à la fois alias certain et distincte certaine (INV-K5). Deux graphies qui ne se rejoignent ni en clé v1 ni en clé v2 "
      "(voir l'annexe 1) sont un **alias à déclarer ici**, pas une variante de clé.")
    w('')
    w('**Alias** (entre individus ou entre formes)')
    w('')
    w(tableau(['forme ou individu 1', 'forme ou individu 2', 'langue(s)', 'certain / incertain', 'source (ligne de C)'], [['', '', '', '', ''] for _ in range(3)]))
    w('')
    w('**Distinctions** (couple d\'individus de même clé)')
    w('')
    w(tableau(['individu 1', 'individu 2', 'clé commune (L, Cle)', 'élément qui les distingue', 'source (ligne de C)', 'certain / incertain'], [['', '', '', '', '', ''] for _ in range(3)]))
    w('')
    # ---- F
    w('## F. Critères E1 à E9')
    w('')
    w("Une ligne par critère : **rempli / non rempli / sans objet**, avec la preuve. Un critère non rempli est écrit « non rempli » et la famille reste O (§ 3). "
      "Les colonnes S, R, P rappellent ce que chaque régime exige.")
    w('')
    w(tableau(['id', 'critère', 'preuve sur la fiche', 'S', 'R', 'P', 'état (rempli / non rempli / sans objet)', 'preuve'], [list(c) + ['', ''] for c in CRITERES]))
    w('')
    # ---- G
    w('## G. Décision de clôture, par clé (L, Cle)')
    w('')
    w("Régime : **S** (clôture attestée par source), **R** (attestée par relecteur), **P** (postulée), **C** (par comptage), **O** (non close). "
      "Chaque décision cite l'**identifiant de sa portée** (champ B). Pour un O : « raisons d'un O » ; une clôture S ou R reste vraie **pour sa portée seulement**.")
    w('')
    w("> **Ligne obligatoire** (à recopier telle quelle dans chaque bloc, en remplaçant X par l'identifiant de portée de B ; ne pas la retirer) :")
    w('>')
    w(f"> « {LIGNE_PORTEE} »")
    w('')
    for lg, k in ret:
        w(f"### G.{lg}:{k}")
        w('')
        w(tableau(['champ', 'valeur'], [
            ['clé (L, Cle)', f"({lg}, `{k}`)"],
            ['régime (S / R / P / C / O)', ''],
            ['identifiant de la portée (B)', ''],
            ['énoncé en une phrase', ''],
            ['ce que la clôture n\'affirme pas (obligatoire)', ''],
            ['raisons d\'un O', ''],
            ['points à soumettre à l\'orchestrateur', ''],
            ['ligne obligatoire', f"{LIGNE_PORTEE}  (X = …)"],
        ]))
        w('')
    # ---- H
    w('## H. Remarques')
    w('')
    w("Doutes sur la consigne, sur la source, sur la compilation Iconclass (clés parasites, appariements manqués, notations `11HH`) : consignés, **jamais corrigés d'office**.")
    w('')
    for t in ('consigne', 'sources', 'compilation Iconclass'):
        w(f"- {t} : …")
    w('')
    # ---- I
    w('## I. Traçabilité et signature')
    w('')
    w("Chaque séance et chaque acte s'ajoutent au journal en ajout seul (`journal.py`), avec l'empreinte SHA-256 de cette fiche à cet instant. "
      "Une fiche signée ne change plus (une correction est la version suivante).")
    w('')
    w(tableau(['champ', 'valeur'], [
        ['code du relecteur', ''], ['date de signature', ''], ['version', 'v1'],
        ['empreinte SHA-256 de la fiche à la signature (celle du journal)', ''], ['numéro de la ligne de signature dans le journal', ''],
        ['seconde lecture (code, date, ligne du journal)', ''], ['désaccord (si oui : renvoi à la version suivante)', ''],
    ]))
    w('')
    # ---- Annexe 1 : variantes de clés
    w('## Annexe 1. Variantes de clés : clé actuelle (v1) et clé v2 proposée')
    w('')
    w("**Clé v2 = PROPOSITION NON ADOPTÉE** (DIAGNOSTIC.md § 2.4 option A1 et § 5.3 option N1) : tirets et traits d'union ramenés à l'espace, apostrophe typographique ramenée à `'`, "
      "accents pliés **après** la mise en capitales ; elle n'est lue par aucun composant du moteur. Clé v1 = `normaliser_nom/2` actuel (pli des 18 lettres de sa table **avant** la mise en capitales ; "
      "le trait d'union et l'apostrophe typographique sont conservés). Les deux sont calculées par `cles.py` (essayer un autre nom : `python3 -I cles.py \"…\"`).")
    w('')
    w('**A1.a Les clés retenues elles-mêmes**')
    w('')
    lignes = []
    for lg, k in ret:
        a, b = cle_v1(k), cle_v2(k)
        lignes.append([lg, f"`{k}`", f"`{a}`", f"`{b}`", 'oui' if a == b else '**non**', 'oui' if a == k else '**non**'])
    w(tableau(['langue', 'clé relevée', 'clé v1 de cette clé', 'clé v2', 'v1 = v2', 'v1 = clé relevée'], lignes))
    w('')
    w('**A1.b Formes lues dans les mots clés d\'Iconclass des notations candidates** (mots clés « Nom (St) » ; seules sont gardées celles dont la clé v1 ou v2 est une clé de la famille ou figure dans une liste de noms candidate)')
    w('')
    toutes = {lg: set(cles_de[lg]) for lg in LANGUES}
    for n in cand:
        for lg in cand[n]:
            for (_, a, _) in cand[n][lg]:
                toutes[lg].update(a)
    formes = collections.defaultdict(list)   # (langue, forme) -> notations où la forme est un mot clé
    for n in sorted(cand):
        for lg in LANGUES:
            for mot in mots.get(n, {}).get(lg, []):
                forme = tete_mot_cle(mot)
                a_, b_ = cle_v1(forme), cle_v2(forme)
                if (a_ in toutes[lg] or b_ in toutes[lg] or cle_v2(a_) in toutes[lg]) and n not in formes[(lg, forme)]:
                    formes[(lg, forme)].append(n)
    lignes = []
    for (lg, forme), ns in sorted(formes.items()):
        a_, b_ = cle_v1(forme), cle_v2(forme)
        lignes.append([lg, f"`{forme}`", len(ns), ', '.join(f"`{x}`" for x in ns[:3]) + (' …' if len(ns) > 3 else ''), f"`{a_}`", f"`{b_}`", 'oui' if a_ == b_ else '**non**'])
    w(tableau(['langue', 'forme (mot clé)', 'nb de notations où elle est mot clé', 'notations (3 premières)', 'clé v1', 'clé v2', 'v1 = v2'], lignes) if lignes else '_Aucune forme à signaler._')
    w('')
    w("**A1.c Variantes graphiques dérivées mécaniquement des clés retenues** (essai, **sans valeur d'attestation** : ce ne sont pas des formes relevées dans une source ; "
      "elles montrent seulement ce que chaque clé replie)")
    w('')
    lignes = []
    for lg, k in ret:
        deriv = []
        if ' ' in k:
            deriv.append(('traits d\'union à la place des espaces', k.replace(' ', '-')))
        if "'" in k:
            deriv.append(('apostrophe typographique', k.replace("'", '\u2019')))
        if k != k.lower() and k.isalpha():
            deriv.append(('minuscules sauf initiale', k.capitalize()))
        for lbl, f in deriv:
            a, b = cle_v1(f), cle_v2(f)
            lignes.append([lg, f"`{k}`", lbl, f"`{f}`", f"`{a}`", 'oui' if a == k else '**non**', f"`{b}`", 'oui' if b == cle_v2(k) else '**non**'])
    w(tableau(['langue', 'clé relevée', 'variante essayée', 'forme essayée', 'clé v1', 'v1 rejoint la clé relevée', 'clé v2', 'v2 rejoint la v2 de la clé relevée'], lignes) if lignes else '_Aucune._')
    w('')
    w('**A1.d Clés de la même langue qui se confondent en v2 avec une clé retenue** (base et corpus lu)')
    w('')
    par_v2 = collections.defaultdict(set)
    for (lg, k) in set(d.cle_notations) | set(d.corpus):
        par_v2[(lg, cle_v2(k))].add(k)
    lignes = []
    for lg, k in ret:
        autres_k = sorted(par_v2[(lg, cle_v2(k))] - {k})
        if autres_k:
            lignes.append([lg, f"`{k}`", ', '.join(f"`{x}`" for x in autres_k)])
    w(tableau(['langue', 'clé retenue', 'autres clés de même v2'], lignes) if lignes else "_Aucune : aucune autre clé de la base ni du corpus lu ne se confond avec une clé retenue en v2._")
    w('')
    w("Les orthographes d'un même nom que ni v1 ni v2 ne rapprochent (par exemple deux graphies d'un prénom) ne sont pas des variantes de clé : si le relecteur les tient pour un même individu, "
      "c'est un **alias** du champ E, à déclarer avec sa source.")
    w('')
    # ---- Annexe 2 : voisines
    w('## Annexe 2. Clés voisines, non retenues')
    w('')
    w("Clés contenant un mot de la famille (ou, pour les clés génériques, clés données par la compilation aux scènes de la famille), relevées dans la base"
      + ('' if fam['voisines_base_seulement'] else ' et dans le corpus lu') + ". **Elles ne sont pas retenues** : le relecteur dit en H s'il faut les ajouter. Aucun motif d'exclusion n'est avancé ici.")
    w('')
    lignes = []
    for lk in vois:
        e = d.effectifs(lk)
        ex = sorted({base_de(n) or n for n in d.cle_notations.get(lk, {})})
        lignes.append([lk[0], f"`{lk[1]}`", '+'.join(x for x, ok in (('base', e['base']), ('corpus', e['corpus'])) if ok), e['notations'], e['S'], e['N'], e['individu'],
                       e['n_textes'], e['n_institutions'], ', '.join(f"`{x}`" for x in ex[:3]) + (' …' if len(ex) > 3 else '')])
    w(tableau(['langue', 'clé', 'présente dans', 'notations', 'S', 'N', 'individu', 'textes', 'institutions', 'notations ou bases (3 premières)'], lignes) if lignes else '_Aucune._')
    w('')
    if corpus_seul:
        w(f"En outre, {corpus_seul} clé(s) lue(s) dans le corpus contiennent un mot de la famille sans figurer dans la base (sans notation Iconclass) ; elles ne sont pas listées.")
        w('')
    w('---')
    w(f"_Fin de la fiche {fam['id']} v1 (générée par `{GENERATEUR}`)._")
    w('')
    return '\n'.join(L)


# --- principal -------------------------------------------------------------------------------------------------------------------------------------
def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument('--sortie', default=RACINE)
    ap.add_argument('--base', default='/home/user/donnees/base_main_1912')
    ap.add_argument('--freq', default='/home/user/donnees/campagne_b_1912/priorites_reelles/freq/freq_reel.tsv')
    ap.add_argument('--diag', default='/home/user/donnees/campagne_b_1912/diagnostic_noms/sorties')
    ap.add_argument('--procedure', default='/mnt/project-files/campagnes_1712/PROCEDURE_RELECTURE.md')
    ap.add_argument('--date', default='2026-12-19')
    a = ap.parse_args(argv)
    d = Donnees(a)
    ctx = dict(date=a.date, retenues={}, voisines={}, candidats={}, generiques={},
               sha_procedure=sha256_fichier(a.procedure), sha_requetes=sha256_fichier(os.path.join(a.base, 'requetes_index.pl')),
               sha_iconclass=sha256_fichier(os.path.join(a.base, 'iconclass.pl')), sha_generateur=sha256_fichier(os.path.abspath(__file__)))
    for fam in FAMILLES:
        ret, abs_ = retenir(d, fam)
        ctx['retenues'][fam['id']] = (ret, abs_)
        ctx['voisines'][fam['id']] = voisines(d, fam, ret)
        ctx['candidats'][fam['id']] = candidats(d, ret)
    # notations dont il faut les libellés
    need = set()
    for fam in FAMILLES:
        cand, _ = ctx['candidats'][fam['id']]
        for n in cand:
            need.add(n)
            b = base_de(n)
            if b:
                need.add(b)
        if fam['generiques']:
            ns = sorted(cand)
            pref = os.path.commonprefix([n for n in ns if not base_de(n)]) if ns else ''
            gen_lignes = []
            for l in d.lignes:
                if pref and l['notation'].startswith(pref):
                    for lg, k in fam['generiques']:
                        if l['langue'] == lg and any(k in at for (_, at, _) in l['atomes']):
                            gen_lignes.append((l['notation'], lg, l['type'], {k}))
                            need.add(l['notation'])
            fus = collections.defaultdict(set)
            for n, lg, t, cs in gen_lignes:
                fus[(n, lg, t)] |= cs
            ctx['generiques'][fam['id']] = dict(prefixe=pref, lignes=sorted((n, lg, t, cs) for (n, lg, t), cs in fus.items()))
    lib, mots = lire_libelles(os.path.join(a.base, 'iconclass.pl'), need)
    stats = {}
    os.makedirs(os.path.join(a.sortie, 'fiches'), exist_ok=True)
    for fam in FAMILLES:
        txt = rendre(d, fam, lib, mots, ctx)
        chemin = os.path.join(a.sortie, 'fiches', f"fiche_{fam['id']}_v1.md")
        with open(chemin, 'w', encoding='utf-8', newline='\n') as f:
            f.write(txt)
        ret, abs_ = ctx['retenues'][fam['id']]
        cand, _ = ctx['candidats'][fam['id']]
        vois, cs = ctx['voisines'][fam['id']]
        stats[fam['id']] = dict(
            cles_retenues=[f"{lg}:{k}" for lg, k in ret], cles_absentes=[f"{lg}:{k}" for lg, k in abs_],
            n_notations_candidates=len(cand), n_bases_a_nom=len({base_de(n) for n in cand if base_de(n)}),
            n_autres_notations=len([n for n in cand if not base_de(n)]),
            n_voisines=len(vois), n_voisines_corpus_seul_non_listees=cs,
            effectifs={f"{lg}:{k}": {kk: vv for kk, vv in d.effectifs((lg, k)).items()} for lg, k in ret},
            sha256_fiche=sha256_fichier(chemin))
    os.makedirs(os.path.join(a.sortie, 'outils'), exist_ok=True)
    with open(os.path.join(a.sortie, 'outils', 'stats_fiches.json'), 'w', encoding='utf-8') as f:
        json.dump(stats, f, ensure_ascii=False, indent=1, sort_keys=True)
        f.write('\n')
    ent = [a.procedure, os.path.join(a.base, 'requetes_index.pl'), os.path.join(a.base, 'iconclass.pl'), a.freq] + \
          [os.path.join(a.diag, n) for n in ('d2_variante_0.tsv', 'd2_variante_6.tsv', 'd2_contexte.tsv')]
    with open(os.path.join(a.sortie, 'outils', 'ENTREES.sha256'), 'w', encoding='utf-8') as f:
        for p in ent:
            f.write(f"{sha256_fichier(p)}  {p}\n")
    print(json.dumps({k: {kk: vv for kk, vv in v.items() if kk != 'effectifs'} for k, v in stats.items()}, ensure_ascii=False, indent=1))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
