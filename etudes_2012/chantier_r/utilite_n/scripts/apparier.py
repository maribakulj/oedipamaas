#!/usr/bin/env python3
"""Appariement texte -> N (REGLE_APPARIEMENT.md). Outil de mesure hors moteur (Python : protocole § 3).
Usage : python3 -I apparier.py LECTURE_DOCS DOCS_JSONL MOTEUR_JSONL|- SORTIE_DIR"""
import hashlib, importlib.util, json, math, os, random, resource, sys, time, unicodedata

_s = importlib.util.spec_from_file_location('commun', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'commun.py'))
C = importlib.util.module_from_spec(_s)
_s.loader.exec_module(C)

IGNORES = {'be', 'have', 'do', 'être', 'avoir', 'faire', 'nom_propre'}                     # REGLE § 3
VIDES_ATOME = {'of', 'the', 'and', 'in', 'from', 'to', 'a'}                                 # REGLE § 3
SEUIL_DF = 4                                                                                # REGLE § 3 : spécifique si df <= 4
STATUTS_COND = {'etabli', 'etablissable', 'candidat', 'conditionnel', 'conditionnel_par_derivation'}   # REGLE § 4

MARIE = 'mary marie virgin vierge'
CHRIST = 'christ jesus jésus'
# REGLE § 6 : groupes de lemmes (un ensemble = une disjonction ; 'NEG:' = assertion négative ou « sans »)
TYPO = {
    'F018': [CHRIST, 'alone seul'], 'F028': [MARIE, 'read lire'], 'F029': [MARIE, 'pray prier'],
    'F030': [MARIE, 'alone seul'], 'F033': [MARIE, 'read lire'], 'F034': ['woman femme', 'overhear listen écouter entendre'],
    'F042': ['NEG:angel ange'], 'F048': ['NEG:joseph'], 'F049': ['NEG:' + MARIE],
    'F061': ['nicodemus nicodème', 'ladder échelle'], 'F062': ['joseph', 'ladder échelle'],
    'F099': [CHRIST, 'alone seul'], 'F104': ['eve ève', 'alone seul'],
    'F116': ['john jean baptist baptiste', 'lament mourn weep pleurer lamenter'],
    'F122': [CHRIST, 'banner flag bannière étendard'], 'F128': [CHRIST, 'NEG:crown thorn couronne épine'],
    'F129': [CHRIST, 'cross croix'], 'F161': ['cupid amor putto amour cupidon', 'disrobe undress déshabiller dévêtir'],
    'F162': ['grace grâce', 'disrobe undress déshabiller dévêtir'], 'F164': ['apollo sol apollon soleil', 'appear apparaître'],
    'F186': ['andromeda andromède', 'cupid amor amour cupidon'], 'F187': ['andromeda andromède', 'naiad nymph naïade nymphe'],
    'F189': ['medusa gorgon méduse gorgone', 'mirror reflect reflection refléter miroir reflet'],
}


def norm(x):
    return unicodedata.normalize('NFC', str(x)).strip().lower()


def lemmes(xs):
    return {norm(x) for x in xs} - IGNORES - {''}


def lecture_entites(o):
    r = set()
    for e in o['entites']:
        r |= lemmes(e['lemmes'])
    return r


# ---------------------------------------------------------------------------------------------------------------- N

def charger_n():
    faits = [r for r in C.tsv(C.N_DIR + '/faits.tsv') if r['version'] in C.VERSIONS]
    textes = C.jsonl(C.BROUILLON + '/textes_n.jsonl')
    lus = {o['id']: o for o in C.jsonl(C.BROUILLON + '/lecture_n.jsonl')}
    assert set(lus) == {t['id'] for t in textes}, 'lecture de N incomplète'
    echecs = [o['id'] for o in lus.values() if o['etat'] != 'ok']
    cit, atomes = {}, {}
    for t in textes:
        o = lus[t['id']]
        if 'atome' in t:
            l = lecture_entites(o)
            if not l:                                                                       # REGLE § 3 : à défaut, les mots
                l = lemmes(w for w in t['atome'].strip("'").replace('_', ' ').split() if w not in VIDES_ATOME)
            atomes[t['atome']] = l
        else:
            ev = set()
            for x in o['evenements'] + o['relations']:
                ev |= lemmes([x['lemme']])
            cit[(t['langue'], t['texte'])] = (ev, lecture_entites(o))
    return faits, cit, atomes, echecs


def interieur(terme):
    return terme[terme.index('(') + 1:-1]


def construire(langue, faits, cit, atomes):
    """Événements de N et signatures d'épisode pour une langue de document (REGLE § 3)."""
    ev, parts, sig = {}, {}, {}
    for r in faits:
        e, v, s = r['episode'], r['version'], r['sorte']
        lc = cit.get((C.VERSIONS[v], r['citation'])) if C.VERSIONS[v] == langue else None
        t = interieur(r['terme'])
        parts.setdefault(e, {})
        if s == 'evenement':
            k, type_ = [x.strip() for x in t.split(',', 1)]
            n = ev.setdefault((e, v, k), {'ev': set(), 'p': set(), 'ag': set(), 'acc': set(), 'fev': [], 'roles': []})
            n['ev'] |= lemmes([type_.strip("'").split('_')[0]])
            if lc:
                n['ev'] |= lc[0]
            n['fev'].append(r['id'])
        elif s == 'role':
            k, role, atome = [x.strip() for x in t.split(',', 2)]
            n = ev.setdefault((e, v, k), {'ev': set(), 'p': set(), 'ag': set(), 'acc': set(), 'fev': [], 'roles': []})
            l = set(atomes[atome]) | (lc[1] if lc else set())
            n['p'] |= l
            if role == 'agent':
                n['ag'] |= l
            n['roles'].append((r['id'], l))
            parts[e][r['id']] = l
        elif s == 'accomplissement':
            k, val = [x.strip() for x in t.split(',', 1)]
            ev.setdefault((e, v, k), {'ev': set(), 'p': set(), 'ag': set(), 'acc': set(), 'fev': [], 'roles': []})['acc'].add(val)
        elif s in ('participant', 'objet', 'lieu'):
            atome = t if s != 'lieu' else t.split(',', 1)[1].strip()
            parts[e][r['id']] = set(atomes[atome]) | (lc[1] if lc else set())
    for (e, v, k), n in ev.items():
        sig.setdefault(e, set()).update(n['ev'] | n['p'])
    plats = {}
    for e, d in parts.items():
        plats[e] = set().union(*d.values()) if d else set()
        sig.setdefault(e, set()).update(plats[e])
    df = {}
    for e, ls in sig.items():
        for l in ls:
            df[l] = df.get(l, 0) + 1
    return ev, parts, plats, df


# ---------------------------------------------------------------------------------------------------------------- document

def document(o):
    pos, neg = [], []
    for x in o['evenements']:
        if x['portee'] != 'represente':
            continue
        p, ags = set(), []
        for r in x['roles']:
            l = lemmes(r['lemmes'])
            p |= l
            if r['role'] == 'agent':
                ags.append(l)
        d = {'id': x['id'], 'l': norm(x['lemme']), 'p': p, 'ag': ags}
        (neg if x['polarite'] == 'neg' else pos).append(d)
    sans = set()
    for x in o['relations']:
        if x['portee'] != 'represente':
            continue
        p = set()
        for y in x['extremites']:
            p |= lemmes(y['lemmes'])
        d = {'id': x['id'], 'l': norm(x['lemme']), 'p': p, 'ag': []}
        (neg if x['polarite'] == 'neg' else pos).append(d)
        if d['l'] in ('sans', 'without'):
            sans |= p
    ent, props, negs = set(), set(), set(sans)
    for x in o['entites']:
        if x['portee'] == 'represente':
            (negs if x['polarite'] == 'neg' else ent).update(lemmes(x['lemmes']))
    for x in o['proprietes']:
        if x['portee'] == 'represente':
            if x['polarite'] == 'neg':
                negs |= lemmes([x['lemme']]) | lemmes(x['lemmes_entite'])
            else:
                props |= lemmes([x['lemme']])
    for d in neg:
        negs |= {d['l']} | d['p']
    pos = [d for d in pos if d['l'] not in IGNORES]
    tous = ent | props | {d['l'] for d in pos}
    return pos, neg, ent, tous, negs


def paires(d, ev, e):
    """(clef de n, lemmes communs des participants) pour les n de E tels que ld est dans EV(n)."""
    for k, n in ev.items():
        if k[0] == e and d['l'] in n['ev']:
            com = (d['p'] & n['p']) - {d['l']}
            if com:
                yield k, n, com


def apparier(o, ev, parts, plats, df, eps):
    pos, neg, ent, tous, negs = document(o)
    spec = lambda l: df.get(l, 0) <= SEUIL_DF
    res = []
    for e in eps:
        faits, c1 = set(), []
        for d in pos:
            for k, n, com in paires(d, ev, e):
                utiles = {l for l in com if spec(d['l']) or spec(l)}                        # REGLE § 4, C1
                if utiles:
                    c1.append((d['id'], d['l'], k, sorted(utiles)))
                    faits.update(n['fev'])
                    faits.update(i for i, l in n['roles'] if l & utiles)
        evs_e = set().union(*[n['ev'] for k, n in ev.items() if k[0] == e])
        lev = {d['l'] for d in pos if d['l'] in evs_e}
        lent = ent & plats[e]
        c2 = len(lev) >= 2 and len(lent) >= 2 and len({l for l in lev | lent if spec(l)}) >= 2   # REGLE § 4, C2
        if not (c1 or c2):
            continue
        if c2:
            for k, n in ev.items():
                if k[0] == e and n['ev'] & lev:
                    faits.update(n['fev'])
            faits.update(i for i, l in parts[e].items() if l & lent)
        score = sum(math.log(21 / df[l]) for l in sorted(lev | lent))
        res.append({'episode': e, 'c1': bool(c1), 'c2': c2, 'score': round(score, 3), 'paires': c1,
                    'lemmes_ev': sorted(lev), 'lemmes_ent': sorted(lent), 'faits': sorted(faits)})
    return res


def ecarts(o, e, ev, plats, typo_e):
    """U2 (REGLE §§ 5 et 6)."""
    pos, neg, ent, tous, negs = document(o)
    out = []
    for d in pos:
        m = list(paires(d, ev, e))
        if not m:
            continue
        ag_n = set().union(*[n['ag'] for _, n, _ in m])
        acc = set().union(*[n['acc'] for _, n, _ in m])
        fids = sorted({i for _, n, _ in m for i in n['fev'] + [i for i, _ in n['roles']]})
        if ag_n:
            for a in d['ag']:
                if a & plats[e] and not (a & ag_n):
                    out.append({'type': 'agent', 'evenement': d['l'], 'agent': sorted(a), 'faits': fids})
        if 'accompli' not in acc and acc & {'non_accompli', 'tente', 'annonce'}:
            out.append({'type': 'issue', 'evenement': d['l'], 'participants': sorted(d['p']), 'accomplissement_n': sorted(acc), 'faits': fids})
    for d in neg:
        m = list(paires(d, ev, e))
        if not m:
            continue
        acc = set().union(*[n['acc'] for _, n, _ in m])
        if acc == {'accompli'}:
            fids = sorted({i for _, n, _ in m for i in n['fev'] + [i for i, _ in n['roles']]})
            out.append({'type': 'issue_niee', 'evenement': d['l'], 'participants': sorted(d['p']), 'faits': fids})
    for fid, classe, assertion in typo_e:
        ok = True
        for g in TYPO[fid]:
            if g.startswith('NEG:'):
                ok = ok and bool(set(g[4:].split()) & negs)
            else:
                ok = ok and bool(set(g.split()) & tous)
        if ok:
            out.append({'type': classe, 'fait_iconographie': fid, 'assertion': assertion, 'faits': []})
    return out


# ---------------------------------------------------------------------------------------------------------------- principal

def main():
    lecture, docs_f, moteur_f, sortie = sys.argv[1:5]
    par = C.parents()
    EPS = [r['notation'] for r in C.episodes()]
    libelle = {r['notation']: (r['libelle_fr'], r['libelle_en']) for r in C.episodes()}
    t0 = time.perf_counter()
    faits, cit, atomes, echecs = charger_n()
    N = {l: construire(l, faits, cit, atomes) for l in ('fr', 'en')}
    prep_ms = (time.perf_counter() - t0) * 1000
    par_id = {r['id']: r for r in faits}

    icono = {r['id_fait']: r for r in C.tsv(C.ETUDES + '/E3/FAITS_ICONO.tsv')}
    classes = {r['id_fait']: r['classe_finale'] for r in C.tsv(C.ETUDES + '/XIC2/TYPOLOGIE_FINALE.tsv')}
    typ = sorted(i for i, c in classes.items() if c in ('attribut_geste_figure_conventionnels', 'absence_de_composition'))
    assert set(typ) == set(TYPO), set(typ) ^ set(TYPO)
    corr = {r['id_fait']: r for r in C.tsv(C.ETUDES + '/XIC2/CORRESPONDANCES_N.tsv')}

    docs = {d['id']: d for d in C.jsonl(docs_f)}
    lus = {o['id']: o for o in C.jsonl(lecture)}
    assert set(docs) == set(lus)
    moteur = {o['document']: o for o in C.jsonl(moteur_f)} if moteur_f != '-' else {}
    if moteur:
        assert set(docs) == set(moteur), 'sortie du moteur incomplète'

    # codes d'étalon (figure et sujet) par document, pour U3 seulement
    pop, et_codes = {}, {}
    if os.path.exists(C.RACINE + '/POPULATION.tsv'):
        et = {r['cas']: r for r in C.jsonl(C.ETALON)}
        for r in C.tsv(C.RACINE + '/POPULATION.tsv'):
            pop[r['document']] = r
            et_codes[r['document']] = sorted({x['notation'] for c in ('codes_figure', 'codes_sujet') for x in et[r['cas']][c]})

    U1, U2, U3, COUTS, detail = [], [], [], [], []
    for did in sorted(docs):
        o, lang = lus[did], docs[did]['langue']
        ev, parts, plats, df = N[lang]
        t1 = time.perf_counter()
        cands = apparier(o, ev, parts, plats, df, EPS)
        ec, fav = [], []
        for c in cands:
            e = c['episode']
            typo_e = [(i, classes[i], icono[i]['assertion']) for i in typ if icono[i]['episode'] == e]
            for x in ecarts(o, e, ev, plats, typo_e):
                ec.append((e, x))
            # U3 (REGLE § 7)
            pos = document(o)[0]
            matche = set()
            for d in pos:
                for k, n, com in paires(d, ev, e):
                    matche.add('%s:%s' % (k[0], k[2]))
            scores = {}
            for fid, r in icono.items():
                s = r['notation_source']
                if r['episode'] != e or s == e or not C.sous_notation(s, e, par):
                    continue
                scores.setdefault(s, 0)
                refs = corr.get(fid, {}).get('reference_N', '').split()
                if matche & set(refs):
                    scores[s] += 1
            fav.append((e, scores))
        app_ms = (time.perf_counter() - t1) * 1000
        COUTS.append([did, lang, len(docs[did]['texte']), o['temps_analyse_ms'], o['temps_lecture_ms'], round(app_ms, 3)])

        m = moteur.get(did)
        for c in cands:
            e = c['episode']
            sous, bas = [], 0
            if m:
                assert not m.get('erreur'), (did, m.get('erreur'))
                for code in m['codes']:
                    if C.sous_notation(code['notation'], e, par):
                        if code['satisfaction']['statut'] in STATUTS_COND:
                            sous.append('%s=%s' % (code['notation'], code['satisfaction']['statut']))
                        else:
                            bas += 1
            rendu = ('oui' if sous else 'non') if m else 'inconnu'
            U1.append([did, lang, pop.get(did, {}).get('role', '-'), e, '+'.join([x for x, v in (('C1', c['c1']), ('C2', c['c2'])) if v]),
                       c['score'], len(c['paires']), ','.join(c['lemmes_ev']), ','.join(c['lemmes_ent']), rendu,
                       'non' if rendu == 'oui' else ('oui' if rendu == 'non' else 'inconnu'), ' '.join(sorted(sous)) or '-', bas,
                       ' '.join(c['faits'])])
            detail.append({'document': did, **c})
        for e, x in ec:
            U2.append([did, lang, pop.get(did, {}).get('role', '-'), e, x['type'], x.get('fait_iconographie', '-'),
                       json.dumps({k: v for k, v in x.items() if k not in ('faits', 'type')}, ensure_ascii=False), ' '.join(x['faits'])])
        for e, scores in fav:
            maxi = max(scores.values(), default=0)
            tete = [s for s, v in scores.items() if v == maxi]
            if maxi == 0:
                s, motif = '-', 'aucune (zero)'
            elif len(tete) > 1:
                s, motif = '-', 'aucune (egalite)'
            else:
                s, motif = tete[0], 'favorisee'
            codes_e = [c for c in et_codes.get(did, []) if C.sous_notation(c, e, par)]
            if not codes_e:
                comp = 'etalon_muet'
            elif s == '-':
                comp = 'sans_choix'
            elif s in codes_e:
                comp = 'identique'
            elif any(s in C.ancetres(C.base_de(c), par) for c in codes_e):
                comp = 'plus_generale'
            elif any(c in C.ancetres(s, par) for c in codes_e):
                comp = 'plus_specifique'
            else:
                comp = 'differente'
            U3.append([did, lang, pop.get(did, {}).get('role', '-'), e, s, motif,
                       ' '.join('%s=%d' % x for x in sorted(scores.items()) if x[1]) or '-', len(scores), ' '.join(codes_e) or '-', comp])

    os.makedirs(sortie, exist_ok=True)
    C.ecrire_tsv(sortie + '/U1.tsv', ['document', 'langue', 'role', 'episode', 'critere', 'score', 'n_paires_C1', 'lemmes_evenement',
                                      'lemmes_entite', 'deja_rendu_par_moteur', 'ajoute_par_N', 'codes_moteur_sous_E',
                                      'codes_moteur_sous_seuil', 'faits_N'], U1)
    C.ecrire_tsv(sortie + '/U2.tsv', ['document', 'langue', 'role', 'episode', 'type', 'fait_iconographie', 'detail', 'faits_N'], U2)
    C.ecrire_tsv(sortie + '/U3.tsv', ['document', 'langue', 'role', 'episode', 'favorisee', 'motif', 'scores_non_nuls',
                                      'n_sous_notations', 'codes_etalon_sous_E', 'comparaison'], U3)
    C.ecrire_tsv(sortie + '/COUTS.tsv', ['document', 'langue', 'caracteres', 'analyse_udpipe_ms', 'lecture_ms', 'appariement_ms'], COUTS)
    C.ecrire_jsonl(sortie + '/PAIRES.jsonl', detail)
    json.dump({'preparation_N_ms': round(prep_ms, 1), 'ru_maxrss_ko_appariement': resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
               'textes_N_en_echec': echecs}, open(sortie + '/COUT_PREPARATION.json', 'w'))
    print('documents %d ; U1 %d candidats ; U2 %d mentions ; U3 %d lignes' % (len(docs), len(U1), len(U2), len(U3)))


main()
