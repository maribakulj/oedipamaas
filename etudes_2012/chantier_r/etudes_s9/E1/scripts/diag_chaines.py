"""Sensibilité de la règle à la chaîne retenue (LISTES.md § 1 : la chaîne d'une couverture est celle de S0). Variante descriptive :
toutes les chaînes d'une couverture sont examinées. N'altère aucune classe. Usage : python3 -I diag_chaines.py DOSSIER_E1"""
import json, sys, collections, re
sys.dont_write_bytecode = True; sys.path.insert(0, '/home/user/brouillons/e1')
from terme import parse, C
E1 = sys.argv[1]
lm = open(E1 + '/LISTES.md', encoding='utf8').read()
bl = [json.loads(b) for b in re.findall(r"```json\n(.*?)\n```", lm, flags=re.S)]
ACC = {int(k) for k in {**bl[0]['synsets_verbes'], **bl[0]['synsets_noms']}}
res = collections.defaultdict(set)
for l in open(E1 + '/sorties/brut.jsonl', encoding='utf8'):
    d = json.loads(l)
    for c in d.get('codes') or []:
        if c['satisfaction']['statut'] not in ("etabli", "etablissable", "candidat", "conditionnel", "conditionnel_par_derivation"): continue
        for p in c['satisfaction']['preuves']:
            t = parse(p['terme'])
            for j in t.args[4]:
                at, ap = j.args[1], j.args[2]
                if not (isinstance(ap, C) and ap.f == 'appui' and isinstance(at, C) and at.f in ('evenement', 'type')): continue
                lien = ap.args[3]
                chs = [lien.args[1]] if isinstance(lien, C) and lien.f == 'chemin' else (lien.args[2] if isinstance(lien, C) and lien.f == 'couverture' else [])
                s0 = lien.args[1] if isinstance(lien, C) and lien.f == 'couverture' else None
                for ch in chs:
                    if not ch or not isinstance(ch[-1], int) or ch[-1] not in ACC: continue
                    temoin = (s0 is None or ch[0] == s0)
                    if len(ch) >= 2: res[('ii_variante_toutes_chaines', at.f, 'chaine_de_S0' if temoin else 'autre_chaine')].add((d['document'], c['notation']))
                    elif at.f == 'evenement': res[('evt_direct_variante_toutes_chaines', 'chaine_de_S0' if temoin else 'autre_chaine')].add((d['document'], c['notation']))
with open(E1 + '/analyse/sensibilite_chaines.txt', 'w', encoding='utf8') as f:
    f.write("Sensibilité à la chaîne retenue (descriptif ; aucune classe de LISTES.md n'est modifiée).\n")
    for k, v in sorted(res.items()):
        f.write(f"{k} : {len(v)} codes (document, code) : {sorted(v)[:12]}\n")
print(open(E1 + '/analyse/sensibilite_chaines.txt', encoding='utf8').read())
