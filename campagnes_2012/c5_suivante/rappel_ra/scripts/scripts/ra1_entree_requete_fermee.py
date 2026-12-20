"""Entrée de la requête fermée de la vraie notation sur le texte (R-A1, attribution des omissions ; PROTOCOLE_C5_SUIVANTE_RAPPEL.md, § 10.3).

Justification du langage (docs/ARCHITECTURE_LANGAGES.md, § 5) : outil de mesure indépendant ; il prépare seulement l'entrée du script
de mesure existant `origine/complement.pl` (outil de la mesure NOYAU 0.4 : il pose la requête suffisante donnée à satisfaction:satisfaire/5
sur le graphe du lecteur et rend, pour un statut « inconnue », les atomes manquants avec les éléments de leur attribution). La requête
est celle de la VRAIE notation de la fiche, telle que l'index de l'état (BASE/requetes_index.pl, produit par le compilateur des libellés
de l'état) la porte pour la langue du texte (fr) ; ce n'est pas l'adaptateur de banc.

    python3 -I ra1_entree_requete_fermee.py TEXTES.json BASE_DE_L_ETAT SORTIE_ENTREE.json SORTIE_INDEX.json
"""
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from lire_index import lire_requetes


def main(textes, base, sortie, sortie_index):
    t = [x for x in json.load(open(textes, encoding='utf-8')) if x['langue'] == 'fr' and x['positif']]
    idx = lire_requetes(pathlib.Path(base) / 'requetes_index.pl', {(x['notation'], 'fr') for x in t})
    ent, meta = [], {}
    for x in t:
        r = idx[(x['notation'], 'fr')]          # une KeyError arrête : aucune requête inventée
        ent.append({'id': 'fiche%d' % x['k'], 'n': 0, 'langue': 'fr', 'langue_requete': 'fr', 'description': x['positif'],
                    'suffisante': r['suffisante']})
        meta['fiche%d' % x['k']] = dict(r, fiche=x['k'], notation=x['notation'])
    json.dump(ent, open(sortie, 'w', encoding='utf-8'), ensure_ascii=False)
    json.dump(meta, open(sortie_index, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(len(ent), 'entrées')


if __name__ == '__main__':
    main(*sys.argv[1:5])
