"""Contrôle croisé : requete_fermee.pl (PR #82) contre complement.pl exécuté avec le code de E7, sur les mêmes paires. Bloquant.

    python3 -B controle_croise.py"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import commun as C


def main():
    outil = {'%s|%s' % (x['id_texte'], x['notation']): x for x in C.lire_jsonl(C.MESURE / 'requete_fermee/requete_fermee.jsonl')}
    ref = {x['id']: x for x in json.load(open(C.MESURE / 'complement_E7/complement_E7_sortie.json', encoding='utf-8'))}
    ecarts = [] if set(outil) == set(ref) else ['paires différentes']
    for i in set(outil) & set(ref):
        a, b = ref[i], outil[i]
        ecarts += ['%s %s' % (i, k) for k in ('statut', 'complet', 'detail') if a.get(k) != b.get(k)]
        if a['statut'] == 'inconnue':
            if len(a['atomes']) != len(b['atomes']):
                ecarts.append('%s nombre d\'atomes' % i)
            for u, v in zip(a['atomes'], b['atomes']):
                u = dict(u)
                u.setdefault('satisfait', False)
                ecarts += ['%s %s %s' % (i, u['atome'], k) for k in u if u[k] != v.get(k)]
    res = {'paires': len(ref), 'ecarts': ecarts}
    json.dump(res, open(C.MESURE / 'complement_E7/comparaison.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(res['paires'], 'paires,', len(ecarts), 'écarts')
    if ecarts:
        raise SystemExit(1)


if __name__ == '__main__':
    main()
