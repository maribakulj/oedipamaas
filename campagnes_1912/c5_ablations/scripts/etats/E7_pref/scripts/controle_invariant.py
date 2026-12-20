"""Contrôle de l'invariant de A-pref (docs/POLITIQUE_PREFERENCE.md, § 6 ; CAMPAGNE_C5_1912.md § 3) : même ensemble de couples, mêmes statuts que E7.
Un écart est un CONSTAT, consigné, non corrigé. Compare les couples.jsonl de deux dossiers (sortie de normaliser_couples.py), et rattache les écarts aux textes exclus.
    python3 -I controle_invariant.py REF_DIR AUTRE_DIR SORTIE.json
"""
import json, sys, os, collections
ref, autre, sortie = sys.argv[1:4]
def lire(d, nom): return [json.loads(l) for l in open(os.path.join(d, nom), encoding='utf-8')]
K = lambda r: (r['langue'], r['fiche'], r['type_de_texte'], r['notation'])
A = {K(r): r for r in lire(ref, 'couples.jsonl')}; B = {K(r): r for r in lire(autre, 'couples.jsonl')}
exA = {(e['langue'], e['fiche'], e['type_de_texte']) for e in json.load(open(os.path.join(ref, 'textes_exclus.json'), encoding='utf-8'))}
exB = {(e['langue'], e['fiche'], e['type_de_texte']) for e in json.load(open(os.path.join(autre, 'textes_exclus.json'), encoding='utf-8'))}
seulement_ref = sorted(set(A) - set(B)); seulement_autre = sorted(set(B) - set(A)); communs = sorted(set(A) & set(B))
def texte(k): return (k[0], k[1], k[2])
statut_diff = [k for k in communs if A[k]['statut'] != B[k]['statut']]
champs = ['nombre_preuves', 'nombre_hypotheses', 's1_b2', 'exploitable', 'classe_d_usage', 'certifie', 'aucun_appui_lexical', 'note_renforcee']
diff_champs = {c: sum(1 for k in communs if A[k].get(c) != B[k].get(c)) for c in champs}
par_texte = collections.Counter()
for k in seulement_ref: par_texte[('seulement_ref',) + texte(k)] += 1
for k in seulement_autre: par_texte[('seulement_autre',) + texte(k)] += 1
res = {'ref': ref, 'autre': autre,
       'couples_ref': len(A), 'couples_autre': len(B), 'communs': len(communs),
       'seulement_dans_ref': len(seulement_ref), 'seulement_dans_autre': len(seulement_autre),
       'statuts_differents_sur_les_communs': len(statut_diff),
       'part_des_ecarts_d_ensemble_sur_ref_pct': round(100.0 * (len(seulement_ref) + len(seulement_autre)) / len(A), 3),
       'textes_exclus_ref_seulement': sorted(exA - exB), 'textes_exclus_autre_seulement': sorted(exB - exA),
       'ecarts_d_ensemble_hors_textes_exclus_differents': sum(1 for k in seulement_ref + seulement_autre if texte(k) not in (exA ^ exB)),
       'champs_differents_sur_les_communs': diff_champs,
       'ecarts_par_texte': [{'sens': s, 'langue': l, 'fiche': f, 'type_de_texte': g, 'couples': n} for (s, l, f, g), n in sorted(par_texte.items())]}
json.dump(res, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(json.dumps({k: v for k, v in res.items() if k != 'ecarts_par_texte'}, ensure_ascii=False, indent=1))
