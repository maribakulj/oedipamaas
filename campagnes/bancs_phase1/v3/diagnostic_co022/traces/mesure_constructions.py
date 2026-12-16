# Script de mesure jetable (hors moteur, non livré) : Python parce qu'il relit seulement des JSON de mesure déjà produits
# (resultats_c*.json, complement_c*.json) et fait des comptes ; aucun composant du moteur. Lit des fichiers de données, n'écrit
# que sous le brouillon et le dossier du rapport. Lancer avec python3 -I.
import json, re, sys, collections
D = '/home/user/donnees/bancs_phase1/v3/mesure_noyau04_3eccd53/'
OUT = sys.argv[1]
CONFIGS = ['c1_historique_d30', 'c2_historique', 'c3_vertical_attestees', 'c4_vertical_complet', 'c5_iconclass']

def feats(s):
    s = s.strip('[]')
    return dict(x.split('=', 1) for x in s.split(',') if '=' in x)

def charger(nom):
    return json.load(open(D + 'resultats_%s.json' % nom, encoding='utf-8'))

def jetons(phrases):
    """{(S,I): dict} ; S, I à partir de 1"""
    J = {}
    for s, ph in enumerate(phrases, 1):
        for t in ph:
            i, form, lem, upos, fe, head, rel, d, f = t
            J[(s, i)] = dict(s=s, i=i, form=form, lem=lem.lower(), upos=upos, f=feats(fe), head=head, rel=rel, d=d, fin=f)
    return J

def enfants(J, s, i):
    return [t for (ss, ii), t in J.items() if ss == s and t['head'] == i]

def constructions(J, s, i, langue):
    """Les constructions d'antériorité dont le verbe (s, i) est la tête ; sous-types distingués (l'ambiguïté d'« être »
    + participe : passé composé ou état/passif présent, n'est pas tranchée par ce script, elle est comptée à part)."""
    V = J[(s, i)]
    cs = set()
    ch = enfants(J, s, i)
    base = lambda r: r.split(':')[0]
    ete = any(c['lem'] in ('be', 'être') and c['form'].lower() in ('been', 'été') for c in ch)
    if langue == 'en':
        for c in ch:
            if base(c['rel']) == 'aux' and c['lem'] == 'have' and c['rel'] != 'aux:pass':
                if c['f'].get('VerbForm') == 'Ger' or c['form'].lower() == 'having':
                    cs.add('en_having_VBN')
                elif c['f'].get('VerbForm') == 'Fin' and V['f'].get('VerbForm') == 'Part':
                    t = 'had' if c['f'].get('Tense') == 'Past' else 'has'
                    cs.add('en_%s_been_VBN' % t if ete else 'en_%s_VBN' % t)
            if base(c['rel']) in ('mark', 'case') and c['lem'] == 'after' and V['upos'] == 'VERB':
                cs.add('en_after_V')
    else:
        for c in ch:
            lc = c['lem']
            if base(c['rel']) == 'aux' and lc in ('avoir', 'être') and c['rel'] != 'aux:pass':
                vf, tn = c['f'].get('VerbForm'), c['f'].get('Tense')
                k = 'avoir' if lc == 'avoir' else 'etre'
                if vf == 'Part' and tn == 'Pres':
                    cs.add('fr_ayant_etant_PP_%s' % k)
                elif vf == 'Fin' and V['f'].get('VerbForm') == 'Part':
                    typ = {'Pres': 'pc', 'Imp': 'pqp'}.get(tn, 'ant')
                    cs.add('fr_%s_%s%s' % (typ, k, '_a_ete' if ete else ''))
            if base(c['rel']) in ('mark', 'case') and c['lem'] == 'après':
                if any(base(x['rel']) == 'fixed' and x['lem'] == 'que' for x in enfants(J, s, c['i'])) or any(x['lem'] == 'que' and base(x['rel']) == 'mark' for x in ch):
                    cs.add('fr_apres_que')
                else:
                    cs.add('fr_apres_V')
    return cs

def evenements(e):
    ev = {}
    for f in e['faits']:
        if f[0] == 'evenement':
            ev[f[1]] = f[2]
    return ev

def nature(c):
    if c.startswith('en_'): return c
    return c

def main():
    R = {n: charger(n) for n in CONFIGS}
    ref = R['c4_vertical_complet']
    # texte par texte
    textes = {}   # (id,n) -> infos
    for c in ref['cas']:
        a = c['adaptateur']
        for e in c['elements']:
            J = jetons(e['phrases']); ev = evenements(e); lg = e['langue']
            cons_texte = collections.Counter(); par_event = {}
            # présence au niveau des jetons (toute tête verbale), puis au niveau des événements
            for (s, i), t in J.items():
                if t['upos'] in ('VERB', 'AUX'):
                    if t['upos'] == 'VERB':
                        cs = constructions(J, s, i, lg)
                        for k in cs: cons_texte[k] += 1
            for v, lem in ev.items():
                m = re.match(r'v_(\d+)_(\d+)', v)
                s, i = int(m.group(1)), int(m.group(2))
                if (s, i) in J:
                    cs = constructions(J, s, i, lg)
                    if cs: par_event[v] = (lem, sorted(cs))
            textes[(c['id'], e['n'])] = dict(langue=lg, desc=e['description'], cons=cons_texte, ev=ev, par_event=par_event,
                                              evdef=re.findall(r'evenement\(v\([a-z0-9_]+\),\s*([^)]+)\)', a['suffisante']), id=c['id'], n=e['n'])
    # --- comptes par texte
    out = {}
    for lg in ('fr', 'en'):
        T = [t for t in textes.values() if t['langue'] == lg]
        tot = len(T)
        avec_cons = [t for t in T if t['cons']]
        avec_ev = [t for t in T if t['par_event']]
        par_type = collections.Counter(); par_type_ev = collections.Counter()
        for t in T:
            for k in t['cons']: par_type[k] += 1
            for k in set(k for v, (lem, cs) in t['par_event'].items() for k in cs): par_type_ev[k] += 1
        out[lg] = dict(textes=tot, avec_construction=len(avec_cons), avec_evenement_issu=len(avec_ev),
                       par_type_texte=dict(par_type), par_type_texte_avec_evenement=dict(par_type_ev),
                       evenements_total=sum(len(t['ev']) for t in T), evenements_issus=sum(len(t['par_event']) for t in T))
    # --- paires conclues
    concl = {}
    for n in CONFIGS:
        comp = json.load(open(D + 'complement_%s.json' % n, encoding='utf-8'))
        cmap = {(x['id'], x['n']): x for x in comp}
        cas_n = {c['id']: c for c in R[n]['cas']}
        lst = []
        for c in R[n]['cas']:
            for e in c['elements']:
                st = (e.get('noyau') or {}).get('statut'); stb = e.get('statut_b')
                if st in ('etablie', 'etablie_sous_hypotheses'):
                    key = (c['id'], e['n']); t = textes[key]
                    comp_x = cmap.get(key, {})
                    hyps = (comp_x.get('premiere_preuve') or {}).get('hypotheses', [])
                    hyp_ev = sorted(set(mm for h in hyps for fld in ('contenu', 'fait') for mm in re.findall(r'\((v_\d+_\d+)', str(h.get(fld, '')))))
                    sens_ev = []
                    for h in hyps:
                        m = re.match(r'sens_inventorie\((v_\d+_\d+),', h.get('contenu') or '')
                        if m: sens_ev.append(m.group(1))
                    evdef = [x.strip().strip("'") for x in t['evdef']]
                    # événements du texte de même lemme que ceux de la définition
                    memes = {v: lem for v, lem in t['ev'].items() if lem in evdef}
                    flagged_same = {v: t['par_event'][v] for v in memes if v in t['par_event']}
                    # un événement-lemme est 'critique' si TOUS les événements de ce lemme sont issus d'une construction
                    critique = bool(memes) and all(v in t['par_event'] for v in memes)
                    # sens_inventorie : événements identifiés par l'hypothèse
                    sens_flag = [v for v in sens_ev if v in t['par_event']]
                    lst.append(dict(id=c['id'], n=e['n'], langue=t['langue'], statut=st, ev_def=evdef, ev_texte_meme_lemme=memes,
                                    issus=flagged_same, sens_inventorie=sens_ev, sens_inventorie_issus=sens_flag,
                                    tous_issus=critique, hyp_evenements=hyp_ev, evenements_issus_du_texte=t['par_event'], hyp_issus=[v for v in hyp_ev if v in t['par_event']], reference_b=stb, reference_c=e.get('statut_c'), texte=t['desc']))
        concl[n] = lst
    json.dump(dict(par_langue=out, conclues={n: v for n, v in concl.items()}), open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    # résumé console
    for lg in out: print(lg, json.dumps({k: v for k, v in out[lg].items()}, ensure_ascii=False))
    for n in CONFIGS:
        for lg in ('fr', 'en'):
            L = [x for x in concl[n] if x['langue'] == lg]
            print(n, lg, 'conclues', len(L), 'avec evenement def', sum(1 for x in L if x['ev_def']), 'evenement de meme lemme issu (au moins un)', sum(1 for x in L if x['issus']),
                  'tous issus', sum(1 for x in L if x['tous_issus']), 'sens_inventorie issu', sum(1 for x in L if x['sens_inventorie_issus']))
main()
