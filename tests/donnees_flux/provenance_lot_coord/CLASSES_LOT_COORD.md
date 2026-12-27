# Lot « coordination de classe » : classes d'écarts autorisés (dixième étape, sixième rédaction, correctif d'A22 C2)

Sources : `docs/preuves/COORDINATION_DE_CLASSE.md` ; spécification v0.2 (R1 à R7) et amendements A1 à A23. La règle retire
ou plafonne, elle n'ajoute aucun code (contre l'arbre d'avant le lot).

Ce fichier remplace les classes de la cinquième rédaction (avec A22). Il est gelé avant toute production de la sixième.

Ce que la personne qui écrit ces classes avait déjà vu : les cinq premières rédactions de cette étape ; les échecs des
tests d'acceptation d'A22 sur des montages synthétiques ; sur la base intégrale, cinq lignes dont la suffisante change
contre la v0.9 (`11Q624` en, `31E113` en et fr, `33C89` en, `73C7454` fr : une condition posée ou déplacée dans une
alternative), aucun statut ni aucune raison. Aucune base de la CI construite ni aucune sortie produite avec le correctif.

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
- S9. Contre la cinquième rédaction (avec A22) : un code ne diffère que si sa ligne d'index diffère entre les deux codes.
  Seule la suffisante d'un terme à plusieurs alternatives peut différer (une condition y est ajoutée, ou y passe sur le
  référent de l'alternative) : raisons, statut, nécessaire et définitions sont identiques. Aucun code ne revient ; un code
  n'est retiré en plus que sur une de ces lignes.

## Manifestes et récapitulatifs
- M1. `versions.base`, et les comptes qui découlent exactement des codes retirés ou changés (recalculés depuis les lignes).
