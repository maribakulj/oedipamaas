"""R-A1 : attribution des omissions de E7 par la requête fermée de la vraie notation (PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3).

Justification du langage : voir causes.py (outil de mesure indépendant ; lecture de sorties).

    python3 -I ra1_causes.py RA1.json INDEX_E7.json REQUETE_FERMEE_E7.json SORTIE.json
Entrées : ra1.json (ra1_depouillement.py), l'index des requêtes de la fiche (ra1_entree_requete_fermee.py), la sortie de complement.pl.
Une omission = un code attendu non produit exactement par E7 : « omis » et « retrouvé en amont » (le code exact manque dans les deux cas).
"""
import collections
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import causes as C


def main(ra1, index, rf, sortie):
    ra1 = json.load(open(ra1, encoding='utf-8'))
    index = json.load(open(index, encoding='utf-8'))
    rf = {x['id']: x for x in json.load(open(rf, encoding='utf-8'))}
    e7 = ra1['par_fiche']['E7']
    lignes = {}
    controle = collections.Counter()
    for k, v in sorted(e7.items(), key=lambda kv: int(kv[0])):
        fid = 'fiche%s' % k
        ix, q = index[fid], rf[fid]
        concl = q['statut'] in ('etablie', 'etablie_sous_hypotheses')
        if v['classe'] == 'retrouve':
            controle['retrouve_et_requete_fermee_conclut' if concl else 'retrouve_MAIS_requete_fermee_ne_conclut_pas'] += 1
            continue
        controle['omission_et_requete_fermee_conclut' if concl else 'omission_requete_fermee_ne_conclut_pas'] += 1
        ligne = {'notation': v['notation'], 'classe_R_A1': v['classe'], 'statut_compilation': ix['statut'], 'type': ix['type'],
                 'raisons_compilation': ix['raisons'], 'statut_requete_fermee': q['statut'],
                 'atomes_manquants': [a['atome'] for a in q.get('atomes', []) if not a.get('satisfait')]}
        for lec in ('litterale', 'stricte'):
            prem, ens = C.attribuer(ix['statut'], ix['suffisante'], q['statut'], q.get('atomes', []), lec)
            ligne[lec] = {'premiere': prem, 'ensemble': sorted(ens)}
        lignes[k] = ligne
    out = {'etat': 'E7', 'controle_accord_requete_fermee_et_codage_libre': dict(controle), 'omissions': lignes}
    for lec in ('litterale', 'stricte'):
        for nom, flt in (('toutes', lambda l: True), ('omis', lambda l: l['classe_R_A1'] == 'omis'), ('en_amont', lambda l: l['classe_R_A1'] == 'en_amont')):
            out.setdefault('comptes', {}).setdefault(lec, {})[nom] = C.comptes([(l[lec]['premiere'], set(l[lec]['ensemble'])) for l in lignes.values() if flt(l)])
    # ventilation par raison de non-portée / de compilation partielle
    out['hors_portee_par_raison'] = dict(collections.Counter(l['raisons_compilation'] for l in lignes.values() if l[ 'litterale']['premiere'] == 'hors_portee'))
    out['statut_requete_fermee_des_omissions'] = dict(collections.Counter(l['statut_requete_fermee'] for l in lignes.values()))
    out['statut_compilation_des_omissions'] = dict(collections.Counter(l['statut_compilation'] for l in lignes.values()))
    json.dump(out, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False, indent=1, sort_keys=True)
    print(json.dumps(out['controle_accord_requete_fermee_et_codage_libre']))
    for lec in ('litterale', 'stricte'):
        print(lec, json.dumps(out['comptes'][lec]['toutes'], ensure_ascii=False))
    print(out['hors_portee_par_raison'], out['statut_requete_fermee_des_omissions'], out['statut_compilation_des_omissions'])


if __name__ == '__main__':
    main(*sys.argv[1:5])
