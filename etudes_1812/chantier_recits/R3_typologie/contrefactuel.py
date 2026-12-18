#!/usr/bin/env python3
"""Révision R3 : fautes suffisantes (contrefactuel) pour chaque écart produit (transferts M0/M1, attributions sans
figuration C3/C4, surgénération C1). Lecture seule hors du brouillon.

Trois tests, chacun établi par la sonde (sonde_contrefactuelle.pl) ou par la trace :
  portee       (C3/C4) graphe réécrit : toute portée « represente » devient « non_ancre » (le texte ne décrit pas l'image) ;
               la portée est une faute suffisante si le code n'est plus satisfait.                     -> sonde
  compilation  requête STRICTE, plus faible ou égale à une compilation correcte du libellé (voir strict()) ; la compilation
               est une faute suffisante si la requête compilée est satisfaite et la stricte ne l'est pas.  -> sonde
  K            toutes les preuves de la trace contiennent un appui « chemin » sous hyp(lecture_sens) qui part d'un sens
               NON DOMINANT du mot du graphe (EN : numéro de sens WordNet > 1 ; FR : synset WOLF dont le total des
               tag_count anglais n'est pas le plus élevé parmi les synsets du mot, même catégorie).      -> trace (présumé)

Usage : contrefactuel.py entree   (écrit travail/cf_entree.jsonl)
        contrefactuel.py lire     (lit travail/cf_sortie.jsonl, écrit travail/cf_resultats.jsonl)
"""
import sys, re, json, collections, functools
sys.path.insert(0, '/home/user/scratch/formal-architect_recits_typologie')
from lib_trace import *

# ------------------------------------------------------------------ écriture Prolog
def pl_atom(s):
    s = str(s)
    if re.fullmatch(r'[a-z][a-zA-Z0-9_]*', s): return s
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'") + "'"

def pl(x):
    if isinstance(x, list): return '[' + ','.join(pl(y) for y in x) + ']'
    if isinstance(x, (int, float)): return str(x)
    if isinstance(x, T):
        return pl_atom(x.f) + ('(' + ','.join(pl(a) for a in x.a) + ')' if x.a else '')
    return pl_atom(x)

def atomes(f):
    if isinstance(f, T) and f.f in ('et', 'ou'):
        return [a for g in f.a[0] for a in atomes(g)]
    if isinstance(f, T) and f.f == 'non': return []
    return [f]

def cle(a):  # clé d'un atome nom/2 (en texte : deux instances de T ne sont jamais égales)
    return tuple(srepr(k) for k in a.a[1]) if isinstance(a.a[1], list) else (srepr(a.a[1]),)

# ------------------------------------------------------------------ requête stricte
EXCLUS = {'dire', 'general', 'général', 'ères', 'dessus', 'dessous', 'spécifique', 'specific', 'particular', 'particulier', 'other', 'autre', 'autres', 'various', 'divers',
          'etc', 'etc.', 'e.g.', 'p.ex.', 'some', 'certain', 'certains'}
STOP_EN = set('a an the of and or in on with by to for from at as his her their its s st st. saint most some'.split())
STOP_FR = set("le la les l de du des d et ou en sur avec par à au aux pour son sa ses leur leurs un une saint sainte st".split())
_n = [0]
def var():
    _n[0] += 1; return T('v', ['z_cf_%d' % _n[0]])

def exige_mot(w):
    w = w.lower()
    alts = {w}
    for suf in ('ing', 'ed', 's'):
        if w.endswith(suf) and len(w) > len(suf) + 3: alts.add(w[:-len(suf)])
    out = []  # une variable propre à chaque alternative (une entité ne peut pas être un événement : deux_sortes)
    for m in sorted(alts):
        out += [T('type', [var(), m]), T('evenement', [var(), m]), T('propriete', [var(), m])]
    out.append(T('nom', [var(), [w.upper()]]))
    if w == 'christ': out.append(T('nom', [var(), ['JESUS-CHRIST']]))
    return T('ou', [out])

def mots_non_couverts(raisons):
    out = []
    for r in raisons:
        m = re.match(r"non_couvert\((.*)\)$", r)
        if not m: continue
        w = m.group(1).strip("'")
        if w.startswith('non-') or w.lower() in EXCLUS or ' ' in w or '[' in w: continue
        out.append(w)
    return out

def strict(rq, notation, lang):
    """Requête stricte (T) ou None si aucune n'est constructible. Elle est plus faible ou égale à toute compilation correcte :
    (i bis) disjonction partielle issue d'une coordination « X and/et Y » non résolue, dont chaque membre porte un nom propre,
        sans « or/ou », sans liste « , ; » dans le libellé : la conjonction des membres ;
    Gardes communes (après revue d'un échantillon, graine 20261224 : 6 requêtes strictes sur 12 étaient trop fortes) : aucune
    règle (i), (i bis), (ii) si le libellé contient une alternative (or/ou, e.g., p.ex.) ou une liste (« , » ou « ; » hors
    parenthèses) ; un mot cité entre apostrophes n'est pas exigé.
    (i) autre disjonction partielle : le disjoint le plus riche est la lecture complète du compilateur ; un fragment fait des seuls
        noms de cette lecture est retiré (il y est contenu) ; un autre fragment doit en plus porter ces noms (sans lien) ;
    (ii) mot non couvert du libellé (hors négations « non-… » et métamots) : exigé quelque part dans le graphe (sans lien) ;
    (iii) affaiblissement non déclaré (requête d'individu « compilee » réduite à nom/2 alors que le libellé, hors parenthèses
        et hors « ; … », a d'autres mots pleins) : ces mots exigés (sans lien)."""
    suff = rq['suff'].a[1]; st = rq['statut']; rs = rq['raisons']
    nouveau = suff; change = False; motif = []
    lab_l = lib(notation, lang)
    alternatif = bool(re.search(r"\b(or|ou)\b|e\.g\.|p\.ex\.", lab_l))  # garde : le libellé contient une alternative
    hp = re.sub(r"\(.*?\)", " ", lab_l)
    liste = bool(re.search(r"[,;]", hp))       # garde : une liste « A, B ; C » est une alternative ou une union (classe)
    # (i bis) seulement si chaque membre porte un nom propre (« Abraham et Agar ») : une coordination de catégories
    # (« plantes et animaux ») est une union, pas une conjonction
    membres_nommes = (isinstance(suff, T) and suff.f == 'ou' and
                      all(any(isinstance(a, T) and a.f == 'nom' for a in atomes(d)) for d in suff.a[0]))
    coord_et = (not alternatif and not liste and membres_nommes and bool(re.search(r"\b(and|et)\b", hp))
                and any(r.startswith(('coordination_non_resolue', 'personne_heritee_non_liee')) for r in rs))
    if st == 'partielle' and isinstance(suff, T) and suff.f == 'ou' and coord_et:
        # (i bis) coordination « X et Y » non résolue : chaque membre est exigé (sans lien)
        nouveau = T('et', [list(suff.a[0])]); change = True; motif.append('coordination_et_conjointe')
    elif st == 'partielle' and isinstance(suff, T) and suff.f == 'ou':
        ds = suff.a[0]
        riche = max(ds, key=lambda d: len(atomes(d)))
        noms = [a for a in atomes(riche) if isinstance(a, T) and a.f == 'nom']
        cles = {cle(a) for a in noms}
        nds = [riche]
        for d in ds:
            if d is riche: continue
            ad = atomes(d)
            if ad and all(isinstance(a, T) and a.f == 'nom' and cle(a) in cles for a in ad):
                change = True; motif.append('fragment_de_nom_retire'); continue
            if noms and not alternatif and not liste and not any(isinstance(a, T) and a.f == 'nom' for a in ad):
                nds.append(T('et', [[d] + noms])); change = True; motif.append('fragment_porte_les_noms')
            else:
                nds.append(d)
        nouveau = nds[0] if len(nds) == 1 else T('ou', [nds])
    extra = []
    hors_par = re.sub(r"\(.*?\)", " ", lab_l).lower()
    if st == 'partielle' and not alternatif and not liste:
        sans_citation = re.sub(r"'[^']*'|‘[^’]*’|\"[^\"]*\"", " ", hors_par)   # un terme cité (« 'Anna selbdritt' ») n'est pas exigé
        for w in mots_non_couverts(rs):
            if not re.search(r"\b%s\b" % re.escape(w.lower()), sans_citation): continue
            extra.append(exige_mot(w)); motif.append('non_couvert:' + w)
    if (st == 'compilee' and rq['type'] == 'individu' and isinstance(suff, T) and suff.f == 'nom'
            and re.search(r"\)\d+$", notation)):
        lab = lib(notation, lang)
        lab = re.sub(r"\(.*?\)", " ", lab).split(';')[0]
        keys = {k.lower() for k in cle(suff)}
        keytoks = {t for k in keys for t in re.findall(r"\w+", k)}
        stop = STOP_EN if lang == 'en' else STOP_FR
        ws = [w for w in re.findall(r"[^\W\d_][\w'-]*", lab)
              if w.lower() not in stop and w.lower() not in keytoks and not w[0].isupper() and w.lower() not in ('portrait',)]
        ws = [w.split("'")[-1] for w in ws if len(w.split("'")[-1]) > 2]
        for w in ws:
            extra.append(exige_mot(w)); motif.append('affaiblissement_non_declare:' + w)
    if extra:
        nouveau = T('et', [[nouveau] + extra]); change = True
    return (nouveau, motif) if change else (None, motif)

# ------------------------------------------------------------------ dominance des sens
@functools.lru_cache(maxsize=1)
def wn():
    sens = collections.defaultdict(list)   # (mot, pos) -> [(synset, numéro de sens)]
    tags = collections.Counter()           # synset -> total tag_count
    rx = re.compile(r"^s\((\d+),\d+,'((?:[^'\\]|\\.|'')*)',(\w),(\d+),(\d+)\)\.")
    for l in open('/home/user/donnees/base_mesure_r3/wordnet.pl', encoding='utf8'):
        m = rx.match(l)
        if m:
            s, w, p, n, tc = m.groups(); s = int(s)
            w = w.replace("\\'", "'").replace("''", "'")
            sens[(w.lower(), str(s)[0])].append((s, int(n))); tags[s] += int(tc)
    wolf = collections.defaultdict(list)
    rx2 = re.compile(r"^wolf\((\d+), '((?:[^'\\]|\\.|'')*)'\)\.")
    for l in open('/home/user/donnees/base_mesure_r3/ressources.pl', encoding='utf8'):
        m = rx2.match(l)
        if m:
            s, w = m.groups(); s = int(s); w = w.replace("\\'", "'").replace("''", "'")
            wolf[(w.lower(), str(s)[0])].append(s)
    return sens, tags, wolf

def dominance(mot, synset, lang):
    """'dominant', 'non_dominant' ou 'indetermine' pour le sens `synset` du mot du graphe."""
    sens, tags, wolf = wn()
    pos = str(synset)[0]
    mot = str(mot).lower().replace('_', ' ')
    if lang == 'en':
        L = sens.get((mot, pos))
        if not L: return 'indetermine'
        if len(L) == 1: return 'dominant'
        n = dict(L).get(synset)
        if n is None: return 'indetermine'
        return 'dominant' if n == 1 else 'non_dominant'
    L = sorted(set(wolf.get((mot, pos), [])))
    if not L: return 'indetermine'
    if len(L) == 1: return 'dominant'
    if synset not in L: return 'indetermine'
    best = max(tags[s] for s in L)
    if best == 0: return 'indetermine'
    tops = [s for s in L if tags[s] == best]
    if synset in tops: return 'dominant' if len(tops) == 1 else 'indetermine'
    return 'non_dominant'

def chemins(terme):
    """[(mot, synset de départ)] des appuis chemin d'un terme de preuve."""
    js, hyps, t = justifs(terme)
    out = []
    for j in js:
        if j['genre_appui'] == 'chemin' and j['genre_args']:
            w = j['genre_args'][0]; ch = j['genre_args'][1] if len(j['genre_args']) > 1 else []
            if isinstance(ch, list) and ch: out.append((atom(w) if not isinstance(w, str) else w, ch[0]))
    return out

def verdict_K(preuves, lang):
    """K suffisant (présumé) si CHAQUE preuve a au moins un appui chemin parti d'un sens non dominant."""
    if not preuves: return 'sans_preuve', []
    det = []; toutes = True; indet = False
    for p in preuves:
        cs = chemins(p['terme'])
        vs = [(w, s, dominance(w, s, lang)) for w, s in cs]
        det.append(vs)
        if any(v == 'non_dominant' for _, _, v in vs): continue
        toutes = False
        if any(v == 'indetermine' for _, _, v in vs): indet = True
    if toutes: return 'oui', det
    return ('indetermine' if indet else 'non'), det

# ------------------------------------------------------------------ écarts
def ecarts():
    for l in open(OUT + '/typologie.jsonl'):
        r = json.loads(l)
        if r['type_ecart'] in ('transfert', 'attribution_sans_figuration', 'surgeneration_hors_etalon'):
            yield r

def neutraliser(g):
    return [{'f': x['f'], 'a': [x['a'][0], 'non_ancre']} if x['f'] == 'portee' and x['a'][1] == 'represente' else x
            for x in g]

def entree():
    G = {}
    groupes = collections.defaultdict(list)
    meta = {}
    for r in ecarts():
        k = (r['mode'], r['config'], r['ligne'])
        lang = lang_de(r['ligne']); n = r['notation']
        rq = requete(n, lang)
        eid = '%s|%s|%s|%s|%s' % (r['type_ecart'], r['mode'], r['config'], r['ligne'], n)
        if rq is None or rq['suff'] == 'aucune':
            meta[eid] = {'strict': None, 'motif': ['sans_requete']}; continue
        s, motif = strict(rq, n, lang)
        meta[eid] = {'strict': pl(s) if s is not None else None, 'motif': motif}
        if s is not None:
            groupes[k + ('orig',)].append({'tid': eid + '|strict', 'notation': n, 'requete': pl(s)})
        if r['type_ecart'] == 'transfert' or s is not None:   # témoin de fidélité : la requête de l'index, graphe intact
            groupes[k + ('orig',)].append({'tid': eid + '|orig', 'notation': n})
        if r['config'] in ('C3', 'C4'):
            groupes[k + ('portee_neutre',)].append({'tid': eid + '|portee', 'notation': n})
    with open(OUT + '/travail/cf_entree.jsonl', 'w') as f:
        for (mode, conf, ligne, var), tests in sorted(groupes.items()):
            if (mode, conf) not in G: G[(mode, conf)] = graphes('complet', mode, conf)
            g = G[(mode, conf)][ligne]['graphe']
            if var == 'portee_neutre': g = neutraliser(g)
            f.write(json.dumps({'id': '%s|%s|%s|%s' % (mode, conf, ligne, var), 'langue': lang_de(ligne), 'graphe': g,
                                'tests': tests}, ensure_ascii=False) + '\n')
    json.dump(meta, open(OUT + '/travail/cf_meta.json', 'w'), ensure_ascii=False)
    print('groupes', len(groupes), 'tests', sum(len(v) for v in groupes.values()))

if __name__ == '__main__':
    if sys.argv[1] == 'entree': entree()

# ------------------------------------------------------------------ lecture des résultats
ORDRE = ['lecteur', 'portee', 'compilation', 'K', 'satisfaction', 'designation']
NARRATIF = re.compile(r"^(7[1-3]|9[1-8])|^1[12][A-Z]+\d*\([^)]+\)\d")
HOMONYMIE = {('92I7118',): "Méduse (le navire) désigné comme la Gorgone : la désignation retient le mauvais référent"}

def lire():
    meta = json.load(open(OUT + '/travail/cf_meta.json'))
    S = {}
    for l in open(OUT + '/travail/cf_sortie.jsonl'):
        x = json.loads(l); S[x['tid']] = x['statut']
    sat = lambda st: st is not None and st.startswith('etabli')
    B = {}
    out = open(OUT + '/travail/cf_resultats.jsonl', 'w')
    for r in ecarts():
        mode, conf, lg, n = r['mode'], r['config'], r['ligne'], r['notation']
        eid = '%s|%s|%s|%s|%s' % (r['type_ecart'], mode, conf, lg, n)
        if (mode, conf) not in B: B[(mode, conf)] = brut('complet', mode, conf)
        co = [c for c in B[(mode, conf)][lg]['codes'] if c['notation'] == n][0]
        prfs = co['satisfaction'].get('preuves') or []
        kv, det = verdict_K(prfs, lang_de(lg))
        k_present = kv == 'oui' or any(v == 'non_dominant' for d in det[:1] for _, _, v in d)
        m = meta.get(eid, {'strict': None, 'motif': []})
        so, ss, sp = S.get(eid + '|orig'), S.get(eid + '|strict'), S.get(eid + '|portee')
        if m['strict'] is None:
            rqi = requete(n, lang_de(lg))
            comp = 'indetermine' if (rqi and rqi['statut'] == 'partielle') else 'non'
        else:
            comp = 'oui' if (sat(so) and not sat(ss)) else ('non' if sat(ss) else 'anomalie_temoin')
        por = ('oui' if not sat(sp) else 'non') if conf in ('C3', 'C4') else 'sans_objet'
        des = 'oui' if any(n in k for k in HOMONYMIE) else 'non'
        suff = sorted([c for c, v in (('portee', por), ('compilation', comp), ('K', kv), ('designation', des)) if v == 'oui'],
                      key=ORDRE.index)
        comp_present = comp == 'oui' or 'compilation_libelles' in ([r.get('composant')] + (r.get('secondaires') or [])) \
            or r.get('classe') in ('M2_disjonction_un_membre', 'M3_libelle_tronque')
        presentes = [c for c, p in (('portee', conf in ('C3', 'C4')), ('compilation', comp_present), ('K', k_present),
                                    ('designation', des == 'oui')) if p]
        premiere = presentes[0] if presentes else 'satisfaction'
        out.write(json.dumps({'eid': eid, 'premiere_faute': premiere, 'fautes_presentes': presentes,
                              'fautes_suffisantes': suff,
                              'tests': {'portee': por, 'compilation': comp, 'K': kv, 'designation': des},
                              'etablissement': {'portee': 'sonde (portée represente -> non_ancre)',
                                                'compilation': 'sonde (requête stricte)' if m['strict'] else 'aucune requête stricte constructible',
                                                'K': 'trace (toutes les preuves ; sens dominant présumé)'},
                              'requete_stricte': m['strict'], 'motif_stricte': m['motif'],
                              'sondes': {'orig': so, 'strict': ss, 'portee': sp},
                              'chemins': [[(w, s, v) for w, s, v in d] for d in det][:5]}, ensure_ascii=False) + '\n')
    print('écrit')

if __name__ == '__main__' and sys.argv[1] == 'lire': lire()
