# Lot 02 : règles proposées par l'arbitre A2 (vague 2)

Ces règles sont nées au second temps du lot 02. Elles suivent le format du § 5 de GUIDE_ADJUDICATION.md et attendent la
fusion au journal par l'orchestrateur (O-12). Le journal `journal_regles_dev.md` (R-1 à R-18) n'a pas été modifié.

Le schéma decision-arbitre/2 refuse `A2-n` dans `regles` (O-13). Les décisions citent donc ces règles dans leur motif
(« (règle A2-1, proposée) »), et `regles` ne porte que des R-n. Le bilan compte ces points parmi les décisions
« avec règle » (O-11).

## A2-1

- **Énoncé.**
  - Le cas visé : un mot de rubrique du 4.9 (story, histoire, life-story, vie, scenes, scènes…) suivi de « of » ou « de » et d'une figure, hors du préfixe de gabarit entre parenthèses. Exemples : « story of Saul », « histoire d'Esther ».
  - La construction : le D4 se relève, selon la lettre du 2.1.
  - Φ s'écrit comme le mot de rubrique d'un tiret (4.9) : un `theme` dont la figure est le sujet, et dont le mot de rubrique et la relation `lex:of` ou `lex:de` forment l'aspect (L1).
  - Deux écritures sont écartées :
    - la possession littérale, c'est-à-dire un référent « histoire » figuré, distinct de la figure ;
    - la seule figure, sans le mot de rubrique.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.9 (mot de rubrique), § 3.7 (D4 et générique), § 2.1 (préfixe « (story of) »).
- **Motif.**
  - La lecture littérale est trop étroite, par le § 8.2 (source `enfants`) :
    - pour 71G, les enfants 71G1 « Saul chosen as king (1 Samuel 9-12) » et 71G4 « further achievements of Saul » relèvent de la notation sans montrer d'objet « histoire » ;
    - pour 71Q, ce sont les enfants 71Q2 « Esther devient reine (Esther 1 - 2:20) » et 71Q6 « Esther devant Assuérus (Esther 5:1-4) ».
  - La lecture `theme` couvre ces enfants.
  - La seule figure retire un mot que le libellé dit (5.1). Le 2.1 n'exempte que le préfixe entre parenthèses.
  - Un enfant qui ne nomme pas la figure (71Q4 « le complot d'Aman contre les Juifs ») n'est couvert par aucune des lectures, puisque le sujet d'un `theme` est conjoint. Il n'exclut donc rien, conformément à la consigne de l'orchestrateur sur le § 8.2.
- **Date et unité d'origine.** 15/12/2026 ; 71G (en), feuille d532922d.
- **Unités où elle est appliquée.** 71G (en) ; 71Q (fr), feuille 3a18804c.
- **État.** `proposee`.

## A2-2

- **Énoncé.**
  - Le cas visé : le complément prépositionnel d'un verbe ou d'une locution verbale, quand l'autre langue le rend par un objet direct. Exemples : « renonce au monde » / « renounces the world » ; « makes accusations about Judas Maccabeus » / « accuse Judas Maccabée ».
  - Ce complément tient le rôle `patient`, comme l'objet direct (R-7). Le rôle `theme` reste au contenu d'une parole (5.6).
  - Un désaccord patient/theme sur un tel complément est un désaccord de forme : les deux fiches lisent la même scène.
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.6 (rôles) ; R-7 ; GUIDE_ADJUDICATION § 4.2.
- **Motif.**
  - Le guide ne dit pas le rôle d'un complément prépositionnel d'objet.
  - Le rôle n'est pas un point de lecture (8.1), et l'autre langue montre la fonction d'objet.
  - Sans critère, ce choix resterait arbitraire d'une fiche à l'autre.
- **Date et unité d'origine.** 15/12/2026 ; 11H(ALOYSIUS GONZAGA)33 (fr), feuille c25f6902.
- **Unités où elle est appliquée.** 11H(ALOYSIUS GONZAGA)33 (fr) ; 71Z18 (en), feuille be5937cd.
- **État.** `proposee`.

## A2-3

- **Énoncé.**
  - Le cas visé : un point-virgule entre deux désignations d'une même figure, par exemple son nom avec ses appositions et le nom qu'un auteur cité lui donne : « Borée (Aquilo), le vent du nord; 'Boreo overo Aquilone' (Ripa) ».
  - Ce point-virgule sépare des appositions, comme la virgule de R-15 : pas de D1. Chaque nom est une clé (5.3).
  - Qu'il s'agit d'une même figure se montre par une source de la feuille : des enfants qui ne traitent que d'elle, ou des mots-clés qui donnent les deux noms.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D1, apposition), § 5.3 (clés) ; R-15.
- **Motif.**
  - R-15 ne vise que la virgule. Sans cette extension, le D1 demanderait une union, que des clés de nom ne peuvent porter.
  - L'unité 92E51 (fr) est venue par O-4, pour cette non-conformité R-F1 des deux fiches.
  - Elle a été décidée avec les règles en vigueur (O-14).
- **Date et unité d'origine.** 15/12/2026 ; 92E51 (fr), feuille 90315b94.
- **Unités où elle est appliquée.** 92E51 (fr).
- **État.** `proposee`.

## Critères de la lecture première qui ne deviennent pas des règles

- **C1 (enfant d'épisode voisin → `theme`) n'est appliqué à aucune décision.**
  - Unités concernées : 7fe66b24 (94I32), 2c1c4d09 (71C3146), 6575b95b (73F25214) et cd163eb0 (71E1134).
  - Dans chacune, X et Y s'accordent sur la lecture de scène. Ces unités ne sont pas venues par O-4, et l'accord ne contredit aucun texte explicite du guide. Il n'est donc pas rouvert (O-9).
  - Le doute est écrit dans le commentaire des fiches adjugées.
  - L'articulation avec le § 3.3 (Φ littéral d'une désignation d'épisode) reste à trancher. C'est une dépendance pour la v2.2.
- **C2** est devenu A2-1.
- **C5** est devenu A2-3.
- **C3, C4, C6 et C8 ne sont pas appliqués.** Les accords de X et Y n'ont pas été rouverts, ou aucune source n'excluait la lecture des fiches (C6, 83(OVID, Metamorphoses III:253-272)).
- **C7 ne sert pas** : X et Y s'accordaient déjà sur l'absence de D4.
