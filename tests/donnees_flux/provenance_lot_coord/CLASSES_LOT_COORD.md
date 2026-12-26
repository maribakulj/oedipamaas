# Lot « coordination de classe » : classes d'écarts autorisés (dixième étape, cinquième rédaction, avec A22)

Sources : `docs/preuves/COORDINATION_DE_CLASSE.md` ; spécification v0.2 (R1 à R7) et amendements A1 à A22. La règle retire
ou plafonne, elle n'ajoute aucun code (contre l'arbre d'avant le lot).

Ce fichier remplace les classes de la quatrième rédaction (avec A20 et A21). Il est gelé avant toute production de la
cinquième.

Ce que la personne qui écrit ces classes avait déjà vu : les quatre premières rédactions de cette étape ; la revue ciblée de
la v0.8 ; sur la base intégrale, une sonde de la règle nouvelle sur les 1 655 lignes touchées en v0.8 (95 suffisantes
changées contre la v0.8 : 47 par la levée de l'abstention comitative, 48 par la condition distribuée). Aucune base de la CI
construite ni aucune sortie produite avec la règle nouvelle. Les classes viennent des textes ci-dessus.

## Index de la base de la CI
- I1. `libelles_lus.pl` : identique, octet pour octet (la règle ne touche pas la lecture des libellés).
- I2. `requetes_index.pl` : mêmes lignes (notation, langue), même type. Seules changent des lignes de type `classe` ou `genre`.
- I3. Nécessaire identique (R6).
- I4. Raisons : aucune retirée ; les raisons ajoutées, à la fin, sont parmi `renforcee(coordination_de_classe)`,
  `portee_coordination_ambigue`, `coordination_sous_exception`, `coordination_figee`, `coordination_incomplete`,
  `coordination_non_analysee`, `coordination_sous_frequence`, `coordination_portee_comitative`, `partage_non_distribue`, et
  celles du second passage de C8 et C9.
- I5. Statut : inchangé, ou `compilee` -> `partielle`. Aucun gain de `compilee`.
- I6. Suffisante : inchangée, ou changée avec la note (I4) ; la famille (formes) peut suivre la suffisante.
- I7. `definitions_index.pl` : seules changent des lignes `definition/3` de type `classe` ou `genre` (les groupes exigés) ;
  relues en union (`exigences_en_union/4`), elles sont celles d'avant.

## Sorties
- S1. Aucun code ajouté, aucun document, aucune erreur ajoutée ou retirée.
- S2. Un code retiré ou changé a, dans la langue du document, une ligne de `requetes_index.pl` changée (I2).
- S3. Un code dont la ligne d'index est inchangée est identique, et les codes gardés restent dans le même ordre relatif.
- S4. Code retiré : sa nouvelle suffisante exige tous les termes, ou, sous A16 (juxtaposition de coordinations), tous les
  termes d'au moins un groupe ; dans chaque alternative, au moins un terme, avec le dépendant distribué (A19, A20 b), n'a
  aucun témoin dans le document. Aucun code n'est retiré sur une ligne `coordination_portee_comitative` (A21, A22).
- S5. Code gardé à ligne changée : `compilation`, les raisons de non-établissement qui la recopient, la preuve, les
  hypothèses, les référents, l'appui lexical et l'usage qui en découle peuvent changer. Jamais un statut plus fort.
- S6. `versions.base` : la seule empreinte de l'index des requêtes.
- S8. Contre la quatrième rédaction (avec A20 et A21) : un code ne diffère que si sa ligne d'index diffère entre les deux
  règles. Un code n'est retiré en plus que sur une ligne qui perd `coordination_portee_comitative` (A22, D1 : R1 et A19 s'y
  appliquent) ou qui reçoit une condition dans une alternative (C2). Un code ne revient que sur une ligne qui perd un nom
  qui en restreignait un autre (C1). `partage_non_distribue` (D2) ne change que les raisons.

## Manifestes et récapitulatifs
- M1. `versions.base`, et les comptes qui découlent exactement des codes retirés ou changés (recalculés depuis les lignes).
