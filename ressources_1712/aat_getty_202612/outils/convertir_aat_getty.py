#!/usr/bin/env python3
"""Convertit les réponses brutes de l'extraction (brut/*.json) au format de oedipamaas/k/importer_aat.pl (déterministe).

Usage (avec -I) :  python3 -I convertir_aat_getty.py <dossier_ressource>
Écrit : tables/{concepts,aretes,termes}.tsv, nt/AATOut_{HierarchicalRels,1Subjects,2Terms}.nt, explicit_getty202612.zip,
        rapport_conversion.json.   Les cibles ne doivent pas exister.

Ce que lit importer_aat.pl, et donc ce qu'on écrit (aucun autre triplet n'est écrit) :
  AATOut_HierarchicalRels.nt : tout prédicat gvp:broader* (ici seulement gvp:broaderGeneric, voir DECLARATIONS) : <enfant> P <parent> .
  AATOut_1Subjects.nt        : <concept> rdf:type gvp:Concept|gvp:Facet|gvp:GuideTerm|gvp:Hierarchy ; <concept> dc:identifier "id"
  AATOut_2Terms.nt           : <concept> skosxl:prefLabel|skosxl:altLabel <terme> ;  <terme> skosxl:literalForm "forme"@fr|@en|@en-us|@en-gb|@fr-ca|@fr-fr
DECLARATIONS (écarts de forme avec l'export de 2019, tous volontaires) :
  - broaderGeneric pour toute arête : le point SPARQL ne distingue ni générique/partitive ni parent préféré (skos:broader seul).
  - types : tout concept est gvp:Concept ; en plus gvp:GuideTerm (P2_has_type 300386700), gvp:Facet (300386699), gvp:Hierarchy (300458867),
    comme dans l'export de 2019 ; importer_aat.pl garde le PREMIER type lu (ordre trié : gvp:Concept) : le K voit donc `Concept` partout.
  - prefLabel = terme porteur de l'attribution `.../term/<id concept>#preferred-term-assignment` (statut « preferred term », AAT 300404670) ;
    altLabel = tout autre terme fr/en du concept (descripteur alternatif 300417477, « used for » 300417478, pluriel/singulier non préféré).
  - gvp:prefLabelGVP n'est pas écrit (non demandé) ; les termes sans langue (type 300404670, doublons du terme -en) sont écartés et comptés.
"""
import collections, datetime, hashlib, json, os, re, sys, zipfile

AAT = 'http://vocab.getty.edu/aat/'
GVP = 'http://vocab.getty.edu/ontology#'
RDF_TYPE = 'http://www.w3.org/1999/02/22-rdf-syntax-ns#type'
DC_ID = 'http://purl.org/dc/elements/1.1/identifier'
SKOSXL = 'http://www.w3.org/2008/05/skos-xl#'
TYPES_SPEC = {AAT + '300386700': 'GuideTerm', AAT + '300386699': 'Facet', AAT + '300458867': 'Hierarchy'}
MEMBRES = ['AATOut_1Subjects.nt', 'AATOut_2Terms.nt', 'AATOut_HierarchicalRels.nt']
LANG_LABEL = {AAT + '300388306': 'fr', AAT + '300419445': 'fr-ca', AAT + '300419444': 'fr-fr', AAT + '300388277': 'en', AAT + '300387822': 'en-us', AAT + '300388027': 'en-gb'}
CONCEPT_RE = re.compile(r'^http://vocab\.getty\.edu/aat/([0-9]{9})$')
TERME_RE = re.compile(r'^http://vocab\.getty\.edu/aat/term/([0-9]+)-([a-z-]+)$')


def sha256(chemin):
    h = hashlib.sha256()
    with open(chemin, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''):
            h.update(b)
    return h.hexdigest()


def echapper(s):
    sortie = []
    for ch in s:
        o = ord(ch)
        if ch == '\\': sortie.append('\\\\')
        elif ch == '"': sortie.append('\\"')
        elif ch == '\n': sortie.append('\\n')
        elif ch == '\r': sortie.append('\\r')
        elif ch == '\t': sortie.append('\\t')
        elif o < 0x20 or o == 0x7f: sortie.append('\\u%04X' % o)
        elif 0xD800 <= o <= 0xDFFF: raise ValueError('substitut isolé')
        else: sortie.append(ch)
    return ''.join(sortie)


def lignes_brut(dossier, prefixe):
    noms = sorted(n for n in os.listdir(os.path.join(dossier, 'brut')) if n.startswith(prefixe + '_') and n.endswith('.json'))
    for n in noms:
        with open(os.path.join(dossier, 'brut', n), encoding='utf-8') as f:
            for b in json.load(f)['results']['bindings']:
                yield n, b


def val(b, k):
    return b[k]['value'] if k in b else None


def main():
    dossier = sys.argv[1]
    manifeste = json.load(open(os.path.join(dossier, 'manifeste_extraction.json'), encoding='utf-8'))
    date_fixe = tuple(int(x) for x in manifeste['debut_utc'][:10].split('-')) + (0, 0, 0)
    for cible in ('tables', 'nt', 'explicit_getty202612.zip', 'rapport_conversion.json'):
        if os.path.exists(os.path.join(dossier, cible)):
            sys.exit('refus : la cible existe déjà : ' + cible)
    rap = collections.OrderedDict()

    # --- concepts
    types_bruts = collections.defaultdict(set)
    ident = {}
    anomalies = collections.Counter()
    for n, b in lignes_brut(dossier, 'concepts'):
        m = CONCEPT_RE.match(val(b, 'c'))
        if not m:
            anomalies['concept_iri_inattendue'] += 1; continue
        cid = m.group(1)
        if val(b, 'id') != cid:
            anomalies['identifiant_different_de_iri'] += 1
        ident[cid] = True
        if 'tc' in b:
            types_bruts[cid].add(val(b, 'tc'))
        else:
            types_bruts[cid]
    concepts = sorted(ident)
    typ = {c: sorted(TYPES_SPEC[t] for t in types_bruts[c] if t in TYPES_SPEC) for c in concepts}
    rap['concepts'] = len(concepts)
    rap['concepts_par_type_specifique'] = dict(collections.Counter(t for c in concepts for t in typ[c]))
    rap['concepts_sans_type_specifique_(Concept seul)'] = sum(1 for c in concepts if not typ[c])
    rap['concepts_types_p2_bruts'] = dict(collections.Counter(t.rsplit('/', 1)[1] for c in concepts for t in types_bruts[c]))
    cset = set(concepts)

    # --- arêtes
    aretes = set(); hors = 0
    for n, b in lignes_brut(dossier, 'aretes'):
        mc, mb = CONCEPT_RE.match(val(b, 'c')), CONCEPT_RE.match(val(b, 'b'))
        if not (mc and mb): anomalies['arete_iri_inattendue'] += 1; continue
        if mc.group(1) not in cset or mb.group(1) not in cset:
            hors += 1; continue
        aretes.add((mc.group(1), mb.group(1)))
    rap['aretes'] = len(aretes); rap['aretes_ecartees_extremite_hors_concepts'] = hors
    rap['concepts_avec_parent'] = len({c for c, _ in aretes})

    # --- termes
    termes = {}            # (c, t) -> dict
    lignes_termes = 0
    for n, b in lignes_brut(dossier, 'termes'):
        lignes_termes += 1
        mc, mt = CONCEPT_RE.match(val(b, 'c')), TERME_RE.match(val(b, 't'))
        if not (mc and mt): anomalies['terme_ou_concept_iri_inattendue'] += 1; continue
        cid = mc.group(1)
        if cid not in cset: anomalies['terme_de_concept_inconnu'] += 1; continue
        etiquette = LANG_LABEL[val(b, 'lang')]
        if mt.group(2) != etiquette:
            anomalies['suffixe_iri_different_de_P72'] += 1
        d = termes.setdefault((cid, val(b, 't')), {'formes': set(), 'langue': etiquette, 'types': set(), 'attrib': set()})
        d['formes'].add(val(b, 'form'))
        if 'tt' in b: d['types'].add(val(b, 'tt').rsplit('/', 1)[1])
        if 'a' in b: d['attrib'].add(val(b, 'a'))
    rap['lignes_brutes_termes'] = lignes_termes
    rap['liens_concept_terme_fr_en'] = len(termes)
    liens = []   # (c, statut, t)
    formes_par_terme = {}
    for (c, t), d in sorted(termes.items()):
        pref_attendu = AAT + 'term/' + c + '#preferred-term-assignment'
        autres = [a for a in d['attrib'] if a != pref_attendu]
        if autres: anomalies['attribution_autre_que_preferred_term_assignment_du_concept'] += 1
        statut = 'prefLabel' if pref_attendu in d['attrib'] else 'altLabel'
        liens.append((c, statut, t))
        if len(d['formes']) > 1: anomalies['terme_a_plusieurs_formes'] += 1
        formes_par_terme.setdefault(t, set()).update((f, d['langue']) for f in d['formes'])
    for t, fl in formes_par_terme.items():
        if len({l for _, l in fl}) > 1: anomalies['terme_a_plusieurs_langues'] += 1
    rap['liens_prefLabel'] = sum(1 for l in liens if l[1] == 'prefLabel')
    rap['liens_altLabel'] = sum(1 for l in liens if l[1] == 'altLabel')
    rap['termes_distincts'] = len(formes_par_terme)
    par_langue = collections.Counter(); concepts_langue = collections.defaultdict(set); pref_par_concept_langue = collections.Counter()
    for c, s, t in liens:
        l = termes[(c, t)]['langue']; lg = 'fr' if l.startswith('fr') else 'en'
        par_langue[(lg, s)] += 1; concepts_langue[lg].add(c)
        if s == 'prefLabel': pref_par_concept_langue[(c, l)] += 1
    rap['liens_par_langue_et_statut'] = {'%s_%s' % k: v for k, v in sorted(par_langue.items())}
    rap['concepts_avec_terme_fr'] = len(concepts_langue['fr']); rap['concepts_avec_terme_en'] = len(concepts_langue['en'])
    rap['concepts_avec_terme_fr_et_en'] = len(concepts_langue['fr'] & concepts_langue['en'])
    rap['concepts_avec_prefLabel_fr'] = len({c for (c, l) in pref_par_concept_langue if l.startswith('fr')})
    rap['concepts_avec_prefLabel_en'] = len({c for (c, l) in pref_par_concept_langue if l == 'en'})
    rap['concepts_avec_plusieurs_prefLabel_meme_langue'] = sum(1 for v in pref_par_concept_langue.values() if v > 1)
    rap['anomalies'] = dict(anomalies)
    if any(k in anomalies for k in ('concept_iri_inattendue', 'identifiant_different_de_iri', 'arete_iri_inattendue', 'terme_ou_concept_iri_inattendue', 'suffixe_iri_different_de_P72')):
        print(json.dumps(rap, ensure_ascii=False, indent=1)); sys.exit('refus : anomalie bloquante (voir ci-dessus)')

    # --- tables
    os.makedirs(os.path.join(dossier, 'tables'))
    def tsv(nom, lignes):
        with open(os.path.join(dossier, 'tables', nom), 'w', encoding='utf-8', newline='\n') as f:
            for l in lignes: f.write('\t'.join(l) + '\n')
    tsv('concepts.tsv', ([c, ','.join(['Concept'] + typ[c]), ','.join(sorted(t.rsplit('/', 1)[1] for t in types_bruts[c]))] for c in concepts))
    tsv('aretes.tsv', ([c, p] for c, p in sorted(aretes)))
    tsv('termes.tsv', ([c, t.rsplit('/', 1)[1], termes[(c, t)]['langue'], s, '|'.join(sorted(termes[(c, t)]['formes'])), ','.join(sorted(termes[(c, t)]['types']))] for c, s, t in liens))

    # --- membres N-Triples (lignes triées : déterminisme)
    os.makedirs(os.path.join(dossier, 'nt'))
    def ecrire(nom, lignes):
        lignes = sorted(set(lignes))
        with open(os.path.join(dossier, 'nt', nom), 'w', encoding='utf-8', newline='\n') as f:
            for l in lignes: f.write(l + '\n')
        return len(lignes)
    iri = lambda s: '<%s>' % s
    comptes = {}
    comptes['AATOut_HierarchicalRels.nt'] = ecrire('AATOut_HierarchicalRels.nt', ('%s %s %s .' % (iri(AAT + c), iri(GVP + 'broaderGeneric'), iri(AAT + p)) for c, p in aretes))
    sujets = []
    for c in concepts:
        sujets.append('%s %s %s .' % (iri(AAT + c), iri(RDF_TYPE), iri(GVP + 'Concept')))
        for t in typ[c]: sujets.append('%s %s %s .' % (iri(AAT + c), iri(RDF_TYPE), iri(GVP + t)))
        sujets.append('%s %s "%s" .' % (iri(AAT + c), iri(DC_ID), c))
    comptes['AATOut_1Subjects.nt'] = ecrire('AATOut_1Subjects.nt', sujets)
    tl = ['%s %s %s .' % (iri(AAT + c), iri(SKOSXL + s), iri(t)) for c, s, t in liens]
    for t, fl in formes_par_terme.items():
        for f, l in fl: tl.append('%s %s "%s"@%s .' % (iri(t), iri(SKOSXL + 'literalForm'), echapper(f), l))
    comptes['AATOut_2Terms.nt'] = ecrire('AATOut_2Terms.nt', tl)

    chemins = {m: os.path.join(dossier, 'nt', m) for m in MEMBRES}
    zpath = os.path.join(dossier, 'explicit_getty202612.zip')
    with zipfile.ZipFile(zpath, 'x', compression=zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for m in sorted(MEMBRES):
            zi = zipfile.ZipInfo(m, date_time=date_fixe); zi.compress_type = zipfile.ZIP_DEFLATED; zi.external_attr = 0o644 << 16; zi.create_system = 3
            with open(chemins[m], 'rb') as src, z.open(zi, 'w', force_zip64=True) as dst:
                for b in iter(lambda: src.read(1 << 20), b''): dst.write(b)
    rap['compte_par_membre'] = comptes
    rap['empreintes_membres_nt'] = {m: sha256(chemins[m]) for m in MEMBRES}
    rap['zip'] = {'chemin': zpath, 'sha256': sha256(zpath), 'taille': os.path.getsize(zpath), 'date_membres': list(date_fixe)}
    rap['entrees'] = {'manifeste_extraction.json': sha256(os.path.join(dossier, 'manifeste_extraction.json'))}
    with open(os.path.join(dossier, 'rapport_conversion.json'), 'x', encoding='utf-8') as f:
        json.dump(rap, f, ensure_ascii=False, indent=1, sort_keys=True); f.write('\n')
    print(json.dumps(rap, ensure_ascii=False, indent=1, sort_keys=True))


if __name__ == '__main__':
    main()
