"""Transforme banc_graphes/textes_vertical.json (la branche de données : une fiche sur cinq du banc vertical de DÉVELOPPEMENT,
40 fiches, 120 textes ; liste de {k, genre, langue, texte}) en entrée de outils/vertical/coder.pl : [{k, notation, langue, positif,
negatif, indetermine}]. La notation visée vient de fiches.json, absente de cet environnement : elle est remplacée par la chaîne
« inconnue » ; cette mesure ne lit pas la notation visée (seulement les statuts de TOUS les codes). Usage : python3 -I … ENTREE SORTIE"""
import json, sys, collections
def main(entree, sortie):
    d = json.load(open(entree, encoding="utf-8"))
    par_k = collections.OrderedDict()
    for x in d:
        f = par_k.setdefault(x["k"], {"k": x["k"], "notation": "inconnue", "langue": x["langue"]})
        assert f["langue"] == x["langue"], x
        assert x["genre"] in ("positif", "negatif", "indetermine"), x
        assert x["genre"] not in f, x
        f[x["genre"]] = x["texte"]
    fiches = list(par_k.values())
    for f in fiches:
        assert all(g in f for g in ("positif", "negatif", "indetermine")), f["k"]
    json.dump(fiches, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(len(fiches), "fiches,", sum(3 for _ in fiches), "textes ; langues", collections.Counter(f["langue"] for f in fiches))
main(*sys.argv[1:3])
