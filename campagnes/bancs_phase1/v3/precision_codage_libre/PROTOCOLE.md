# Précision de l'indexation libre (c5) : protocole (orchestrateur, 14/12)

Ce protocole est fixé avant tout tirage et toute annotation. Il ne se modifie pas d'après les résultats.

## Objet

Le bilan de NOYAU 0.4 évalue une notation visée par paire. Il ne dit rien des quelque 257 codes (fr) et 70 codes (en) que le codage conclut librement par texte. On mesure ici leur **précision** :
- par langue ;
- par strate de présentation : (c) contre le reste ;
- par type de texte : positif, négatif, indéterminé.

## Population

Les codes conclus (`etablie` ou `etablie_sous_hypotheses`) par le codage de la configuration c5 :
- code d'intégration 6f09031, K `iconclass_04` ;
- passe de sélectivité « pas 1 » sur 200 fiches ;
- dossier `../mesure_noyau04_6f09031/selectivite/`.

L'unité est le couple (texte, notation). Les textes interrompus par le délai sont exclus et comptés.

## Strates et tirage (graine 20261214)

Par langue, 100 couples :
- **S1**, 40 couples : la vue (c), où le type de la requête est un mot du texte, sans inclusion (définition de `../etude_selectivite_c5/`, règle b2) ;
- **S2**, 60 couples : tous les autres codes conclus.

Dans chaque strate, la répartition entre textes positifs, négatifs et indéterminés est proportionnelle à leur part dans la strate. Le tirage est uniforme, sans remise.

Le tirage, la graine et la population de chaque strate (effectifs) sont consignés dans `echantillon/`.

## Ce que voit l'annotateur, et seulement cela

Chaque élément de la feuille donne :
- un identifiant opaque ;
- le texte de la description ;
- la notation ;
- son libellé Iconclass dans la langue du texte et en anglais ;
- les libellés de ses ancêtres.

L'ordre des éléments est mélangé, avec une graine fixe. L'annotateur ne voit jamais :
- le statut du moteur, les hypothèses ou les preuves ;
- la strate ;
- le type du texte, ni la notation visée de la fiche ;
- les autres annotateurs ;
- toute mesure.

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

## Annotation et adjudication

1. Deux annotateurs indépendants (`semantic-annotator`) annotent chaque élément. Chacun a son propre dossier de brouillon et ne voit ni l'autre ni le moteur.
2. Les désaccords sont adjugés à l'aveugle par l'auditeur sémantique : il ne voit ni la strate, ni le moteur, ni l'identité des annotateurs.
3. La décision adjugée est la référence de cette mesure. Elle ne se modifie jamais d'après les sorties du moteur.

## Mesures

- **Précision** = `juste` / (`juste` + `fausse`), avec un intervalle de Wilson à 95 %, par langue × strate et par langue × strate × type de texte. Les `indecidable` sont comptés à part.
- Accord entre annotateurs (κ de Cohen), avant adjudication.
- Part des `juste` marqués `trop_generale`.
- **Lecture attendue** : si S2 a une précision très faible, la largeur des hypothèses est confirmée. Si S1 n'est pas nettement meilleure, la vue (c) n'apporte que de la concision.

## Limites déclarées d'avance

- Bancs de développement seulement.
- 100 couples par langue : l'intervalle est d'environ ±10 points par langue, et plus large par strate.
- Les annotateurs sont des agents, non des iconographes. Une qualification humaine reste nécessaire avant toute publication.
