# Les décisions de l'orchestrateur sur la version 1 du guide et des schémas (15/12)

**Ce document n'est pas pour les annotateurs** : il parle des mesures et des strates. Les annotateurs lisent seulement
`GUIDE_ANNOTATION.md`, `fiche.schema.json` et `exemples/`. Les arbitres lisent en plus `GUIDE_ADJUDICATION.md`,
`decision_arbitre.schema.json` et `exemples_decisions/`.

Les décisions répondent aux points soulevés par l'architecte formel lors de la rédaction. Elles sont prises avant toute
annotation, et intégrées à la version 1.

| # | question | décision | ce qui est appliqué |
|---|---|---|---|
| 1 | Les types de nr-1 sont des concepts, mais l'annotateur ne consulte pas WordNet. | La convention `lex:<lemme>` est acceptée. Le sens reste une hypothèse distincte, et les requêtes portent des lemmes. Le banc n'exige aucune conversion vers `wn30:`. | Guide § 5.2 inchangé. |
| 2 | « Plus forte » et « non représentable » se recouvrent (pour L1 et L2, une scène d'enfant est plus forte et représentable). | La règle est acceptée : « plus forte » seulement sur les mêmes référents ; `theme`, `source_texte`, `sujet_oeuvre`, `exclusion`, `residu`, `position_image` et `symbole` rendent la lecture non représentable. La limite est notée dans les deux classes. | Guide § 7.2 et schéma inchangés. |
| 3 | Le contexte des ancêtres dans Φ. | La métrique principale porte sur Φ du libellé : la définition de TYPOLOGIE est inchangée. Φ ∧ `contexte_ancetres` est calculée comme mesure de sensibilité. L'orchestrateur porte la question au bilan comme question de fondement. | Guide § 5.1 inchangé (le contexte reste hors de Φ et enregistré à part). Le calcul de sensibilité relève des mesures. |
| 4 | « (in general) », « en général ». | La règle v1 (la classe générale ; la lecture résiduelle seulement si une source l'impose) est acceptée, sous réserve des résultats du banc sur la strate S15. | Guide § 4.5 inchangé. |
| 5 | L6. | Gardée telle quelle : dans l'énumération des limites, et le guide demande de ne pas la citer pour un sens marqué. | Rien. |
| 6 | Les clés de nom (`JESUS-CHRIST` contre `CHRIST`). | Une table d'alias au comparateur : un travail à faire, hors de cette tâche. | Guide § 5.3 inchangé. |
| 7 | Les paires lexicalisées passaient par `autre`. | Ajouter maintenant la valeur `paire_lexicalisee`, avec critère et contre-indices, et une fiche fautive au contrôle. | Schéma : la valeur est dans `$defs/fonction`, et une construction `paire_lexicalisee` doit citer au moins un indice. Guide : nouveau § 4.7 (« Autre » devient le § 4.8). Contrôle : deux fiches fautives, rejetées (§ « Validation »). |
| 8 | Le savoir encyclopédique. | La lecture stricte est confirmée : il n'exclut rien ; seules les sept sources excluent. | Guide § 1 et § 8.2 inchangés. |
| 9 | La fuite des exemples vers le scellé. | Les groupes de fratrie entiers des six exemples, et ceux de toutes les notations de `NOTATIONS_CITEES.txt`, sont exclus du tirage scellé ; l'exclusion est journalisée. | `GROUPES_EXCLUS_SCELLE.txt` : les parents de ces groupes (§ « Groupes exclus »). |
| 10 | Le format des décisions de l'arbitre. | Écrire `decision_arbitre.schema.json`, avec un exemple valide et une fiche fautive. Le contrôleur de production sera en Prolog pour `bien_formee/2`. La validation de schéma JSON se fera en Python, justifié comme analyseur externe, plus tard. | `decision_arbitre.schema.json`, `exemples_decisions/11Q73213_en.json` ; `GUIDE_ADJUDICATION.md` § 4.4 aligné. |
| 11 | F-22. | F-22 est dans `docs/BILAN_NOYAU_0_4.md` (branche `claude/n04-docs`) : c'est l'option (b), celle que suit le guide d'adjudication. | En-tête de `GUIDE_ADJUDICATION.md`. |

## Groupes exclus

`GROUPES_EXCLUS_SCELLE.txt` liste, un par ligne, les **parents** des groupes de fratrie exclus du tirage scellé. On les
calcule ainsi : pour chaque notation de `NOTATIONS_CITEES.txt`, on prend chaque parent que donne `enfant/3` dans
`/home/user/donnees/base/iconclass.pl`, par un `grep` ciblé. Le groupe exclu est l'ensemble des enfants de ce parent,
dans les deux langues.
- Une notation à lettres doublées (11DD3279, 11QQ73213) a **deux** parents dans `enfant/3`. Les deux groupes sont
  exclus.
- Aucune notation citée n'est sans parent.
- Il y a 50 parents, et 291 notations dans leurs groupes, chacune dans ses deux langues.
- Les groupes de parents de niveau haut (25, 71, 73) n'excluent que leurs enfants directs.

L'exclusion est à inscrire au manifeste du tirage scellé, avec l'empreinte de ces deux fichiers.

## Validation

`fiche.schema.json` et `decision_arbitre.schema.json` sont vérifiés comme schémas draft 2020-12, avec jsonschema 4.26.0.
Ce contrôle est jetable ; le validateur de production reste à écrire (point 10).
- Les six fiches de `exemples/` et la décision de `exemples_decisions/` passent leur schéma. Les six fiches passent
  aussi les contrôles croisés du § 10 du guide.
- Les contre-épreuves sont toutes rejetées :
  - pour la fiche, onze : neuf antérieures, plus une `paire_lexicalisee` sans indice et une valeur de fonction mal
    écrite ;
  - pour la décision, quatre : une erreur d'annotation qui désigne la fiche retenue, une erreur d'annotation sans
    source, une ambiguïté intrinsèque qui désigne une erreur, et une décision sans empreinte de la lecture première.
