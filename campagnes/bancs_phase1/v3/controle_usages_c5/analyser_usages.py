"""Mesure de contrôle des usages sur les 200 fiches de c5 (brouillon de l'agent ; outil de mesure, justifié : il lit des sorties JSONL
du moteur et les compare à une mesure Python existante, il ne fait pas partie du moteur).
    python3 -I analyser_usages.py SORTIE_FR.jsonl SORTIE_EN.jsonl REFERENCE_c5.json RESULTAT.json
Rien n'est ajusté : il compte, il compare, il nomme les écarts."""
import collections
import json
import re
import statistics
import sys

sortie_fr, sortie_en, ref_c5, resultat = sys.argv[1:5]
REF = {}
for f in json.load(open(ref_c5, encoding='utf-8')):
    for g in ('positif', 'negatif', 'indetermine'):
        REF[(f['k'], g)] = f[g]

CLASSES = ['certifie', 'appui_lexical_direct', 'exploratoire', 'hors_usage']
RE_LIEN = re.compile(r'\b(chemin|couverture)\(')
RE_LANG = re.compile(r'langues\((\w+),(\w+)\)')

res = {}
for langue, chemin in (('fr', sortie_fr), ('en', sortie_en)):
    lignes = [json.loads(l) for l in open(chemin, encoding='utf-8')]
    r = {'documents': len(lignes), 'usage_par_groupe': {}, 'classe_lexicale_par_groupe': {}, 'ecarts_statuts': [], 'interrompus': [],
         'erreurs': [], 'non_conformes': 0}
    plaus_pos, certif_pos, mot_egal_pos, tous_pos = [], [], [], []
    n_preuves = n_sans_lien = n_lt_ne_lq = 0
    n_incoherences = 0
    par_groupe_usage = collections.defaultdict(collections.Counter)
    par_groupe_lex = collections.defaultdict(collections.Counter)
    statuts_par_usage = collections.defaultdict(collections.Counter)
    for d in lignes:
        k, g = d['document'].split(':')
        k = int(k)
        ref = REF[(k, g)]
        if d.get('erreur'):
            r['erreurs'].append((d['document'], d['erreur']))
            continue
        codes = d['codes']
        interrompu = d['interruption'] is not None
        if interrompu or ref.get('statut') == 'interrompu':
            r['interrompus'].append({'document': d['document'], 'moteur': d['interruption'], 'reference': ref.get('statut'),
                                     'codes_ecrits': len(codes)})
        # les comptes de statut, comparés à ceux de la mesure c5 (sans_suffisante : diagnostic)
        cnt = collections.Counter(c['satisfaction']['statut'] for c in codes)
        ss = (d.get('diagnostic') or {}).get('sans_suffisante')
        if ss is not None:
            cnt['sans_suffisante'] = len(ss)
        cnt = collections.Counter({a: b for a, b in cnt.items() if b})
        if not interrompu and ref.get('statut') != 'interrompu':
            if dict(cnt) != ref['comptes']:
                r['ecarts_statuts'].append({'document': d['document'], 'moteur': dict(cnt), 'reference': ref['comptes']})
        for c in codes:
            u = c['usage']
            par_groupe_usage[g][u['classe']] += 1
            par_groupe_lex[g][u['appui_lexical']] += 1
            statuts_par_usage[u['classe']][c['satisfaction']['statut']] += 1
            # contrôle indépendant des règles (§ 3), relu dans le code écrit
            st, ex, co = c['satisfaction']['statut'], c['exploitabilite']['exploitable'], c['complet']
            acc = [p['appui_lexical'] for p in c['satisfaction']['preuves'] if p['verificateur'] == 'accepte']
            meilleure = next((x for x in ('mot_egal_type', 'direct', 'inclusion') if x in acc), None)
            if u['appui_lexical'] != meilleure:
                n_incoherences += 1
            if ex:
                att = 'certifie'
            elif st in ('etabli', 'conditionnel') and co and meilleure == 'mot_egal_type':
                att = 'appui_lexical_direct'
            elif st in ('etabli', 'conditionnel', 'etablissable', 'candidat') and acc:
                att = 'exploratoire'
            else:
                att = 'hors_usage'
            if att != u['classe']:
                n_incoherences += 1
            for p in c['satisfaction']['preuves']:
                n_preuves += 1
                if not RE_LIEN.search(p['terme']):
                    n_sans_lien += 1
                m = RE_LANG.search(p['terme'])
                if m and m.group(1) != m.group(2):
                    n_lt_ne_lq += 1
        if g == 'positif' and not interrompu and ref.get('statut') != 'interrompu':
            cl = collections.Counter(c['usage']['classe'] for c in codes)
            plaus_pos.append(cl['appui_lexical_direct'])
            certif_pos.append(cl['certifie'])
            tous_pos.append(len(codes))
            mot_egal_pos.append(sum(1 for c in codes if c['usage']['appui_lexical'] == 'mot_egal_type'))
    r['usage_par_groupe'] = {g: dict(v) for g, v in par_groupe_usage.items()}
    r['classe_lexicale_par_groupe'] = {g: {str(a): b for a, b in v.items()} for g, v in par_groupe_lex.items()}
    r['statuts_par_usage'] = {u: dict(v) for u, v in statuts_par_usage.items()}
    r['incoherences_usage_relues'] = n_incoherences
    r['preuves'] = n_preuves
    r['preuves_sans_appui_lexical'] = n_sans_lien
    r['preuves_LT_different_de_LQ'] = n_lt_ne_lq
    n = len(plaus_pos)
    r['positifs_mesures_entiers'] = n
    r['codes_par_texte_positif'] = {'moyenne': round(sum(tous_pos) / n, 2) if n else None}
    r['appui_lexical_direct_par_texte_positif'] = {'moyenne': round(sum(plaus_pos) / n, 2) if n else None,
                                                  'mediane': statistics.median(plaus_pos) if n else None, 'max': max(plaus_pos) if n else None,
                                                  'total': sum(plaus_pos), 'textes_sans_aucun': sum(1 for x in plaus_pos if x == 0)}
    r['certifie_par_texte_positif'] = {'moyenne': round(sum(certif_pos) / n, 2) if n else None, 'total': sum(certif_pos)}
    r['codes_a_appui_mot_egal_type_par_texte_positif'] = {'moyenne': round(sum(mot_egal_pos) / n, 2) if n else None, 'total': sum(mot_egal_pos)}
    res[langue] = r
json.dump(res, open(resultat, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
for l, r in res.items():
    print(l, {k: v for k, v in r.items() if k not in ('ecarts_statuts', 'interrompus', 'erreurs')})
    print('  ecarts de statuts :', len(r['ecarts_statuts']), '; interrompus :', [x['document'] for x in r['interrompus']], '; erreurs :', len(r['erreurs']))
