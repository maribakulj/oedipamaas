# Tirage du sous-échantillon de contre-annotation (23/12)

- Tirage aléatoire simple de 15 % des éléments de chaque langue, arrondi au plus proche : fr 218 sur 1 450, en 160 sur
  1 068. Les éléments sont pris dans `feuilles/A/{fr,en}.json`.
- Générateur : `random.Random('20261223:contre_annotation')` (Python 3). Pour chaque langue, dans l'ordre fr puis en,
  on appelle `s = r.sample(elements, n)` puis `r.shuffle(s)`, et on découpe en lots de 95 (`lot_<langue>_<k>.json`).
  L'en-tête de la feuille (question, réponses, format) est recopié sans changement.
- Contre-annotateur : un modèle distinct des annotateurs A et B, en contexte séparé et à l'aveugle (il n'a vu ni les
  annotations, ni l'adjudication, ni aucune sortie du moteur). C'est un jugement de modèle, pas une validation humaine.
  Le modèle employé est inscrit au journal des délégations, pas ici.
- Les réponses sont dans `reponses/`. Leurs empreintes sont scellées dans `../adjudication/SCELLE_ADJ_CONTRE.sha256`.
