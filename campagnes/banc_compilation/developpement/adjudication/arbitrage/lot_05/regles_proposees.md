# Règles proposées par l'arbitre A5 (lot 05, partition de développement)

Ce journal est propre au lot 05. Il ne remplace pas `journal_regles_dev.md`, qui reste figé à R-1…R-27 (sha256
58e44c51090e8e14b0072938d4240123ee3026d2823b5b72533ce116b76c8f7f). Les règles ci-dessous sont au format du § 5 du
guide d'adjudication v2.1. Le schéma decision-arbitre/2 n'admet que `R-k` dans `regles` (O-13). Une décision qui
applique une règle A5-k la cite donc dans son motif, sous le texte « règle A5-k ».

Ordre d'adjudication du lot : chaque règle s'applique aux unités adjugées après l'unité où elle est née. Aucune
n'a été appliquée à rebours.

---

## A5-1 : « R ~ X » dans le libellé d'une notation à nom

- **Énoncé.** Le libellé d'une notation à nom entre parenthèses peut avoir la forme « R ~ X », où X est le nom, ou
  « R ~ G », où G est le générique qui reprend X (« saint », « personnage », « male saint »…). Ce libellé suit le
  gabarit du 4.9 : un seul theme, de sujets X (avec le générique comme type sur X), et d'aspect les éléments de R. Le
  4.3 littéral ne s'applique pas : il ne fait ni de R le sujet, ni de « ~ G » un second theme.
- **Paragraphes complétés.** 4.3 (règle du « ~ »), 4.9 (gabarits, générique = type sur X), 8.1.
- **Motif.** Le 4.3 donne Φ = theme, de sujets les éléments de X et d'aspect les éléments de Y. Appliqué à la lettre à
  « aspects particuliers ~ Ève » ou à « mort ~ personnage », il prend la rubrique pour sujet, ou le générique pour un
  second objet. Il perd alors ce que dit le 4.9 : le générique qualifie la figure nommée. Les deux paragraphes
  s'opposent sur la même forme de libellé, et le guide ne dit pas lequel prévaut. Pour les notations à nom, la
  rubrique est un aspect de la figure, non une chose représentée à part.
- **Date et unité d'origine.** 15/12/2026, unité 317adccc (11I63(EVE)3, fr).
- **Unités où la règle est appliquée.** 317adccc (11I63(EVE)3, fr), 0b108c2d (11H(JOHN THE BAPTIST)1, fr),
  6a6d8cc9 (98B(SOCRATES)7, fr), 18e8073f (11H(BARLAAM & JOSAPHAT)8, en). Quatre points `l1.phi`, classés
  `erreur_annotation`.
- **État.** `proposee`.

## A5-2 : la chaîne d'appositions de R-15 vaut pour tout individu nommé

- **Énoncé.** R-15 lit une chaîne « Nom, désignation » d'une même figure comme une apposition : ce n'est pas un D1,
  le nom est un nom et la désignation dont la tête est un nom commun est un type (5.3). Cette lecture vaut pour tout
  individu nommé, figure humaine ou non : un astre, un lieu, un objet singulier.
- **Paragraphe complété.** 2.1 (exclusion de l'apposition), à travers R-15.
- **Motif.** R-15 parle d'une « même figure ». Le critère qui la fonde, la désignation d'un seul individu par un nom
  puis par une description, ne dépend pas de ce que l'individu soit une personne. Sans l'extension, « Polaris, Pole
  star » deviendrait une énumération, ou un nom à deux clés. Or un nom ne peut entrer dans une union, et « Pole star »
  n'est pas un nom propre.
- **Date et unité d'origine.** 15/12/2026, unité 52d70331 (24D1(POLARIS), en). Cette unité est venue par O-4 :
  l'accord est rouvert selon O-9 et O-14.
- **Unités où la règle est appliquée.** 52d70331 seulement : deux points, `constructions` et `l1.phi`, classés
  `erreur_des_deux`.
- **État.** `proposee`.
