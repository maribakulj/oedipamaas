# Lot « coordination de classe » : classes d'écarts autorisés (dixième étape, troisième rédaction, avec A18 et A19)

Sources : `docs/preuves/COORDINATION_DE_CLASSE.md` ; spécification v0.2 (R1 à R7) et amendements A1 à A19. La règle retire
ou plafonne, elle n'ajoute aucun code (contre l'arbre d'avant le lot).

Ce fichier remplace les classes de la deuxième rédaction (avec A16).

Ce que la personne qui écrit ces classes avait déjà vu : les deux premières rédactions de cette étape (125 puis 122 codes
retirés). Pour cette rédaction, **la production depuis l'arbre « après » avait déjà été lancée quand ce fichier a été
écrit** (écart à la procédure) : en avaient été lus la reproduction de l'arbre « avant », la taille des sept fichiers
d'« après » et la liste de ceux qui diffèrent de la deuxième rédaction ; aucun contenu. Les classes viennent des textes
ci-dessus, pas de ces sorties.

## Index de la base de la CI
- I1. `libelles_lus.pl` : identique, octet pour octet (la règle ne touche pas la lecture des libellés).
- I2. `requetes_index.pl` : mêmes lignes (notation, langue), même type. Seules changent des lignes de type `classe` ou `genre`.
- I3. Nécessaire identique (R6).
- I4. Raisons : aucune retirée ; les raisons ajoutées, à la fin, sont parmi `renforcee(coordination_de_classe)`,
  `portee_coordination_ambigue`, `coordination_sous_exception`, `coordination_figee`, `coordination_incomplete`,
  `coordination_non_analysee`, `coordination_sous_frequence`, et celles du second passage de C8 et C9.
- I5. Statut : inchangé, ou `compilee` -> `partielle`. Aucun gain de `compilee`.
- I6. Suffisante : inchangée, ou changée avec la note (I4) ; la famille (formes) peut suivre la suffisante.
- I7. `definitions_index.pl` : seules changent des lignes `definition/3` de type `classe` ou `genre` (les groupes exigés) ;
  relues en union (`exigences_en_union/4`), elles sont celles d'avant.

## Sorties
- S1. Aucun code ajouté, aucun document, aucune erreur ajoutée ou retirée.
- S2. Un code retiré ou changé a, dans la langue du document, une ligne de `requetes_index.pl` changée (I2).
- S3. Un code dont la ligne d'index est inchangée est identique, et les codes gardés restent dans le même ordre relatif.
- S4. Code retiré : sa nouvelle suffisante exige tous les termes, ou, sous A16 et A18 (juxtaposition de coordinations),
  tous les termes d'au moins un groupe ; dans chaque alternative, au moins un terme, avec le dépendant distribué (A19),
  n'a aucun témoin dans le document.
- S5. Code gardé à ligne changée : `compilation`, les raisons de non-établissement qui la recopient, la preuve, les
  hypothèses, les référents, l'appui lexical et l'usage qui en découle peuvent changer. Jamais un statut plus fort.
- S6. `versions.base` : la seule empreinte de l'index des requêtes.
- S8. Contre la deuxième rédaction (avec A16) : un code ne peut changer que si sa ligne d'index diffère entre les deux
  règles ; un code qui revient, ou qui est retiré en plus, a une ligne touchée par A18 (retour ou retrait) ou par A19
  (retrait seulement : la suffisante d'A19 implique celle d'avant).

## Manifestes et récapitulatifs
- M1. `versions.base`, et les comptes qui découlent exactement des codes retirés ou changés (recalculés depuis les lignes).
