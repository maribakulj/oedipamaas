"""Prépare les entrées de la requête fermée des codes de la référence R-B (§ 10.3 : « une requête fermée de r sur t est posée à l'état »).

    python3 -B preparer.py

Écrit dans mesure_e7/entrees/ : paires.tsv et entrees.jsonl (outils/mesure/requete_fermee.pl), complement_E7.json (contrôle croisé par
complement.pl avec le code de E7), index_E7.json (statut et requête suffisante de chaque notation dans requetes_index.pl de E7),
absentes_index.tsv (notations sans requête compilée : l'outil les refuse ; elles sont classées à part, jamais ignorées),
notations.txt (entrée de l'arbre des parents : notations de la référence et des fiches).
Justification du langage : voir commun.py."""
import json
import sys
import pathlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import commun as C
from lire_index import lire_requetes


def main():
    out = C.MESURE / 'entrees'
    out.mkdir(exist_ok=True)
    textes = C.textes_pcomp()
    ref = C.reference(textes)
    paires = [(textes[rb]['id'], textes[rb]['langue'], n) for rb in sorted(ref) for n in sorted(ref[rb])]
    idx = lire_requetes(C.E7 / 'base/requetes_index.pl', {(n, l) for _, l, n in paires})
    presentes = [p for p in paires if (p[2], p[1]) in idx]
    absentes = [p for p in paires if (p[2], p[1]) not in idx]
    with open(out / 'paires.tsv', 'w', encoding='utf-8', newline='\n') as f:
        f.write('id_texte\tnotation\n')
        for i, _, n in presentes:
            f.write('%s\t%s\n' % (i, n))
    with open(out / 'absentes_index.tsv', 'w', encoding='utf-8', newline='\n') as f:
        f.write('id_texte\tlangue\tnotation\n')
        for i, l, n in absentes:
            f.write('%s\t%s\t%s\n' % (i, l, n))
    par_id = {t['id']: t for t in textes.values()}
    with open(out / 'entrees.jsonl', 'w', encoding='utf-8', newline='\n') as f:
        for i in sorted(par_id):
            f.write(json.dumps(par_id[i]['ligne'], ensure_ascii=False) + '\n')
    json.dump({'%s|%s' % (n, l): v for (n, l), v in sorted(idx.items())}, open(out / 'index_E7.json', 'w', encoding='utf-8'),
              ensure_ascii=False, indent=1, sort_keys=True)
    comp = [{'id': '%s|%s' % (i, n), 'n': 0, 'langue': l, 'langue_requete': l, 'description': par_id[i]['texte'],
             'suffisante': idx[(n, l)]['suffisante']} for i, l, n in presentes]
    json.dump(comp, open(out / 'complement_E7.json', 'w', encoding='utf-8'), ensure_ascii=False)
    (out / 'notations.txt').write_text(''.join(n + '\n' for n in sorted({n for _, _, n in paires}
                                        | {t['notation_fiche'] for t in textes.values()})), encoding='utf-8')
    print('paires de référence', len(paires), 'avec requête dans l\'index', len(presentes), 'absentes de l\'index', len(absentes))


if __name__ == '__main__':
    main()
