# Consigne remise à l'annotateur : contre-annotation c5 (précision du codage libre : couple texte × notation Iconclass)

> Préparation du 20/12 (version 2). **Aucun élément n'a été annoté par un humain à ce jour.** Ce document accompagne les feuilles
> `C5_*.tsv`. La justesse des étiquettes des agents reste **non mesurée** tant que cette contre-annotation n'est pas faite.

## Ce que vous faites

Pour chaque ligne de la feuille, vous répondez à la question : **« La description justifie-t-elle d'attribuer cette notation à
l'œuvre décrite ? »** d'après le **texte seul** : ce que le texte met dans l'image, et non ce que vous savez de l'œuvre. Les
réponses sont `juste`, `fausse` ou `indecidable` (définitions dans le texte gelé ci-dessous). Sur chaque ligne figurent le
texte entier de la description (dans sa langue d'origine, français ou anglais), la notation Iconclass, son libellé (en français
puis en anglais pour un texte français ; en anglais pour un texte anglais) et les libellés de ses ancêtres, de la racine au
parent.

## Règles communes (§ 5.0 de la spécification de contre-annotation)

1. Vous jugez chaque élément **seul(e)**, sans moteur, sans autre annotateur, sans chercher ce que d'autres ont jugé.
2. Vous répondez à la question posée avec l'une des trois étiquettes de la consigne (`juste`, `fausse`, `indecidable`).
3. `indecidable` : la consigne ne permet pas de trancher (ambigu, deux lectures, trop vague). La case `ne_sait_pas` (0 ou 1)
   signifie autre chose : vous n'avez pas pu juger vous-même (mot inconnu, notation obscure, texte mal lu). Ne mettez pas
   `indecidable` pour un défaut de connaissance. Si vous cochez `ne_sait_pas` (valeur 1), la colonne `reponse` peut rester vide
   ou recevoir votre meilleure lecture.
4. Pas d'outil de traduction automatique ni de modèle de langue pour juger.
5. Vous ne corrigez pas la consigne : si elle vous gêne, répondez au mieux et écrivez la gêne dans `remarque`.
6. Séances de 90 minutes au plus, avec pause. Notez l'heure de début et de fin de chaque lot (`debut`, `fin`).
7. Vous ne connaissez pas les résultats de la campagne ; ne les cherchez pas.
8. Le lot « pilote » (10 éléments) sert à vous familiariser avec la feuille et la consigne ; ses réponses ne sont pas gardées pour
   la mesure.
9. Un même élément peut vous être présenté plus d'une fois, dans des lots différents. Jugez-le chaque fois comme s'il était
   nouveau, sans chercher à retrouver votre réponse précédente.

## Ressources

Vous jugez d'après ce qui figure sur la ligne (texte, notation, libellé, libellés des ancêtres), comme les annotateurs du protocole
gelé, qui ne voyaient rien d'autre.

## La feuille TSV

Colonnes fournies (ne pas modifier) : `id_feuille`, `langue` (langue du texte), `texte`, `notation`, `libelle`,
`libelles_ancetres` (de la racine au parent, séparés par « > »).

Colonnes à remplir :
- `reponse` : `juste`, `fausse` ou `indecidable` ;
- `specificite` : **seulement si `reponse` vaut `juste`** (obligatoire alors), la marque de spécificité demandée par le texte gelé :
  `adequate`, ou `trop_generale` si le code est juste mais qu'un code plus précis serait attendu ; vide pour toute autre réponse ;
- `ne_sait_pas`, `remarque`, `annotateur`, `debut`, `fin`.

- Remplissez uniquement les colonnes de réponse ; ne modifiez aucune autre colonne ni l'ordre des lignes.
- `ne_sait_pas` : 0 ou 1 (vide = 0). `annotateur` : votre code d'annotateur (donné avec la feuille), jamais votre nom.
- `debut`, `fin` : date et heure au format AAAA-MM-JJThh:mm (facultatif si l'outil les enregistre).
- `remarque` : texte libre, sans tabulation ni saut de ligne. La consigne gelée demande une justification d'une ligne : ici elle
  s'écrit dans `remarque`. Elle est **obligatoire** pour `indecidable` (dire ce qui manque), pour tout doute (écrire « doute » et la
  raison, comme le demande la consigne gelée) et pour toute gêne causée par la consigne ; elle est facultative autrement.
- La justification d'une ligne que le texte gelé demande pour toute réponse s'écrit dans `remarque`, comme indiqué ci-dessus ; la marque de
  spécificité a sa propre colonne (`specificite`).

## Consigne gelée des agents (reproduction littérale)

Le texte ci-dessous est le bloc « Question et réponses » du protocole c5 du 14/12 (`PROTOCOLE.md`), repris mot pour mot en tête des feuilles
de la campagne du 19/12 (empreinte SHA-256 du fichier entier
`78b9a5f9164a2e4405101f60827eaeb7ee2f8f7500dd1fb5f0ec5fbd21c83557`, du bloc reproduit `e9967a6c17fcb04754a786fc6ebb5b104777fdadcad98d03f7d044b2cdbbbd79`), que reproduisaient aussi les en-têtes des feuilles des agents. Les réponses « accompagnées d'une
justification d'une ligne » et « d'une marque de spécificité » se remplissent dans les colonnes `remarque` et `specificite`, comme indiqué plus haut.

<!-- DEBUT DE LA CONSIGNE GELEE -->
## Question et réponses

« La description justifie-t-elle d'attribuer cette notation à l'œuvre décrite ? »

| réponse | sens |
|---|---|
| `juste` | La description dit, ou implique nécessairement, que l'image montre le contenu de la notation. |
| `fausse` | La description ne permet pas d'attribuer ce contenu, ou elle l'exclut. Cela comprend un sens du mot étranger au texte (« ange » lu comme une chute d'eau) et un événement seulement évoqué (antérieur, rapporté, nié). |
| `indecidable` | La description est trop vague pour trancher, dans un sens comme dans l'autre. |

Chaque réponse est accompagnée :
- d'une justification d'une ligne ;
- pour une réponse `juste` seulement, d'une marque de spécificité : `adequate`, ou `trop_generale` si le code est juste mais qu'un code plus précis serait attendu.
<!-- FIN DE LA CONSIGNE GELEE -->
