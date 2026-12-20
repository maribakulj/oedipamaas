"""Normalise la sortie du rejeu de la phase B d'un état : couples.jsonl, candidats.jsonl, textes_exclus.json, resume.json.

    python3 -I normaliser_couples.py DOSSIER_ETAT

Entrées (dans DOSSIER_ETAT) : codage_preuves.jsonl, alternatives.jsonl (rejeu_phase_b.pl adapté).
Sorties :
  couples.jsonl     une ligne par couple (texte, notation) CONCLU : statut du codage `conditionnel` (etablie_sous_hypotheses) ou `etabli` (etablie)
                    {langue, fiche, type_de_texte, notation, statut, nombre_preuves, nombre_hypotheses, s1_b2 [, note_renforcee]}
  candidats.jsonl   les codes dont la suffisante est établie mais que le noyau ne donne pas comme codes : `etablissable`, `candidat` (mêmes champs)
  textes_exclus.json  les textes interrompus par le délai ou en erreur (exclus de l'état, comptés)
  resume.json       comptes par langue x type de texte

Règles (docs : CAMPAGNE_C5_1912.md § 4.2, § 4.4 ; la définition de s1_b2 et de H est celle de 01_population.py, baseline du 14/12) :
  s1_b2             règle b2, mot pour mot comme 01_population.py (qui la prend de etude_selectivite_c5/scripts/analyser.py, fonction info) :
                        mot_type = any(all(a['n_incl'] == 0 and a['w'] == a['t'] for a in p['apps']) for p in ps)
                    avec apps = [{'w': mot du texte, 't': type de la requête, 'n_incl': len(alt['ch']) - 1} pour chaque appui lexical de la preuve]
  nombre_hypotheses H minimal des preuves émises (hyp_preuve de 01_population.py : faits de connaissance distincts + lectures de sens + sens inventoriés)
"""
import json, sys, os, collections

def charger_alternatives(chemin):
    alt, cle_info = {}, {}
    for l in open(chemin, encoding='utf-8'):
        d = json.loads(l)
        assert isinstance(d['alts'], list), 'alternatives en erreur : %s' % d['id']
        cle_info[d['id']] = d
        for a in d['alts']:
            alt[(d['id'], a['s0'])] = a
    return alt, cle_info

def hyp_preuve(alt, appuis):
    """(copie de 01_population.py / construire_conclusions.py) H = faits de connaissance distincts + lectures de sens + sens inventoriés"""
    facts, lec, inv = set(), set(), set()
    for (o, c, s0) in appuis:
        a = alt[(c, s0)]
        facts |= set(a['hf'])
        if a['extra'] == 'suppose':
            lec.add((o, c))
        elif a['extra'] == 'inventorie':
            inv.add((o, c))
        else:
            raise ValueError('extra inconnu %r' % a['extra'])
    return len(facts) + len(lec) + len(inv)

def s1_b2_et_h(alt, cle_info, code):
    """(s1_b2, nombre_hypotheses, aucun_appui) d'un code compact {n, ps:[{j:[{o,c,k,s0,...}], ...}]}"""
    Hs, mot_type, aucun = [], False, False
    for p in code['ps']:
        ap = [(j['o'], j['c'], j['s0']) for j in p['j']]
        Hs.append(hyp_preuve(alt, ap))
        apps = []
        for j in p['j']:
            a = alt[(j['c'], j['s0'])]
            ci = cle_info[j['c']]
            apps.append({'w': ci['w'], 't': ci['t'], 'n_incl': len(a['ch']) - 1})
        if len(apps) == 0:
            aucun = True
        if all(a['n_incl'] == 0 and a['w'] == a['t'] for a in apps):
            mot_type = True
    return mot_type, (min(Hs) if Hs else None), aucun

def ligne(d, code, statut, alt, cle_info):
    s1, h, aucun = s1_b2_et_h(alt, cle_info, code)
    r = {'langue': d['langue'], 'fiche': d['k'], 'type_de_texte': d['g'], 'notation': code['n'], 'statut': statut,
         'nombre_preuves': len(code['ps']), 'nombre_hypotheses': h, 's1_b2': s1, 'aucun_appui_lexical': aucun}
    if 'renf' in code:
        r['note_renforcee'] = code['renf']
    # classe d'usage et exploitabilité : champs `usage` du code compact (adaptation A5 : sortie_noyau:codes_vers_json/5 de l'état). La classe n'existe qu'à
    # partir de E1 (protocole 1.2) : absente (null), la clé classe_d_usage n'est pas écrite. certifie <=> classe == "certifie" (USAGES_SORTIE, protocole 1.2).
    u = code.get('usage')
    if u is not None:
        r['exploitable'] = u['exploitable']
        if u.get('classe') is not None:
            r['classe_d_usage'] = u['classe']
            r['certifie'] = (u['classe'] == 'certifie')
    return r

def normaliser(dossier):
    alt, cle_info = charger_alternatives(os.path.join(dossier, 'alternatives.jsonl'))
    couples, candidats, exclus = [], [], []
    textes = collections.Counter(); par = collections.Counter()
    for l in open(os.path.join(dossier, 'codage_preuves.jsonl'), encoding='utf-8'):
        d = json.loads(l)
        cle = (d['langue'], d['g'])
        textes[('vus',) + cle] += 1
        if d['v']['statut'] in ('interrompu', 'erreur'):
            exclus.append({'langue': d['langue'], 'fiche': d['k'], 'type_de_texte': d['g'], 'statut': d['v']['statut'],
                           'interruption': d['v'].get('interruption'), 'phase': d['v'].get('phase'), 'temps': d['v'].get('temps')})
            continue
        textes[('codes',) + cle] += 1
        for code in d['conditionnels']:
            couples.append(ligne(d, code, 'conditionnel', alt, cle_info))
        for code in d.get('autres', []):
            st = code['st']
            (couples if st == 'etabli' else candidats).append(ligne(d, code, st, alt, cle_info))
    key = lambda r: (r['langue'], r['type_de_texte'], r['fiche'], r['notation'])
    couples.sort(key=key); candidats.sort(key=key); exclus.sort(key=lambda r: (r['langue'], r['type_de_texte'], r['fiche']))
    for nom, lst in (('couples.jsonl', couples), ('candidats.jsonl', candidats)):
        with open(os.path.join(dossier, nom), 'w', encoding='utf-8') as f:
            for r in lst:
                f.write(json.dumps(r, ensure_ascii=False, sort_keys=True) + '\n')
    json.dump(exclus, open(os.path.join(dossier, 'textes_exclus.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    resume = {}
    for (lang, g) in sorted({(k[1], k[2]) for k in textes}):
        cs = [r for r in couples if r['langue'] == lang and r['type_de_texte'] == g]
        resume['%s|%s' % (lang, g)] = {
            'textes_lus': textes[('vus', lang, g)], 'textes_codes': textes[('codes', lang, g)],
            'textes_exclus': sum(1 for e in exclus if e['langue'] == lang and e['type_de_texte'] == g),
            'couples_conclus': len(cs), 'couples_s1': sum(1 for r in cs if r['s1_b2']),
            'candidats': sum(1 for r in candidats if r['langue'] == lang and r['type_de_texte'] == g),
            'couples_par_statut': dict(collections.Counter(r['statut'] for r in cs))}
    json.dump(resume, open(os.path.join(dossier, 'resume.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    return couples, candidats, exclus, resume

if __name__ == '__main__':
    c, k, e, r = normaliser(sys.argv[1])
    print(json.dumps(r, ensure_ascii=False, indent=1))
