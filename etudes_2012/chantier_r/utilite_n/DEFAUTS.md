# Défauts et limites constatés (documentés, non corrigés : la règle est figée)

1. **Population : les 240 notices réelles sont absentes.** Elles n'ont aucun étalon de développement (leur protocole dit
   « aucune annotation de code » ; il n'existe que des jugements de codes tirés au sort, dont la clé est scellée). Le § 2 du
   protocole ne s'y applique donc pas : ni positifs ni témoins n'en sont tirés. À trancher par l'orchestrateur.
2. **Prépositions comptées comme événements.** Le lecteur produit des relations dont le lemme est une préposition
   (`de`, `of`, `à`, `sur`, `en`, `on`…), dans les documents comme dans les citations de N ; la règle (§ 3) les compte
   comme événements. 14 candidats sur 31, dont 12 ajouts sur 26, n'ont aucun autre lemme d'événement apparié
   (liste de prépositions : de, à, en, sur, of, on, to, in, at, with, par, pour, dans, avec).
3. **Atomes composés.** Chaque mot d'un atome vaut le participant (`wise men` donne `man`, `mother of jesus` donne
   `mother`) : des participants génériques s'apparient.
4. **Lemmes du lecteur fautifs** repris tels quels (par exemple `assir`).
5. **Signal « déjà rendu » faible.** La sortie du moteur porte 5 271 codes `conditionnel` sur 26 documents ; des
   sous-notations de 73D6 y sont pour 24 documents, témoins compris.
6. **Base du moteur à index périmé** (`OEDIPAMAAS_INDEX_PERIME=accepter`, base `r-tests`) : les codes servant à « déjà
   rendu » viennent d'une chaîne non reconstruite pour le code courant (message dans `sorties/moteur.stderr`).
7. **Non couvert** : les écarts d'ordre (U2) ; les versions Perseus ; l'anglais d'Ovide ne passe que par les atomes.
8. **Exposition** : l'auteur de la règle avait lu les textes des six positifs avant de l'écrire (déclaré dans la règle).
9. **Coût de lecture** : une analyse UDPipe par document, processus et chargement du modèle compris ; c'est un majorant
   de ce que coûterait une lecture faite au sein du moteur.
