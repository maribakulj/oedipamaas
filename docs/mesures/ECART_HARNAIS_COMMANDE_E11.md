# L'écart entre le harnais de mesure et la commande dans le rejeu E11 (23/12/2026)

Le rejeu E11 (`docs/mesures/REJEU_E11_2312.md`, § 3) trouvait que le harnais de mesure (rejeu de la phase B de c5) et la
commande publique ne donnaient les mêmes notations que sur 173 des 393 textes P-comp complets. Cette note en donne la
cause. Seule la population P-comp a servi (moitié exploratoire) ; rien de P-réel n'a été lu.

## 1. Résultat

L'écart vient presque entièrement de la **comparaison**, pas du moteur. Sur les 150 textes des lots 00, 01 et 06 de la
passe 1, rejoués par la commande (code `db3cf034`, K et base d'E11, mêmes réglages), et comparés au harnais sur le couple
(notation, statut) avec le même filtre de statuts :

| | textes |
|---|---|
| identiques | 146 |
| différents | 1 (`fr-38-indetermine`, § 3) |
| incomplets (interrompus d'un côté au moins) | 3 |

Parmi les 146 identiques, 88 avaient au moins un code `non_certifie` dans la sortie de la commande.

## 2. Deux défauts de la comparaison (`comparer.py` du rejeu, hors du dépôt)

1. **Les statuts retenus ne sont pas les mêmes.** Le harnais ne garde que les codes `conditionnel`, `etabli`,
   `etablissable` et `candidat` (adaptation A2 de `rejeu_phase_b.pl`). La commande rend tous les codes, `non_certifie`
   compris. Chaque code `non_certifie` comptait donc comme un couple « de plus » de la commande : c'est l'excédent de 1 à
   13 couples relevé sur la plupart des textes divergents.
2. **Le nombre d'hypothèses n'est pas la même grandeur.** Côté harnais, H est le nombre de faits de connaissance
   distincts, plus les lectures de sens supposées, plus les sens inventoriés, de la meilleure preuve (`hyp_preuve`,
   reprise de `construire_conclusions.py`). Côté commande, c'est le nombre d'hypothèses distinctes de la preuve
   (`satisfaction.preuves[].hypotheses`). Les deux diffèrent souvent d'une ou deux unités pour le même code (3 contre 4,
   9 contre 10) : un couple (notation, statut, H) ne peut pas se comparer d'un chemin à l'autre.

Corrigée sur ces deux points (même filtre de statuts, H retiré du couple), la comparaison ne laisse qu'un texte différent
sur 147 complets.

## 3. Le seul écart du moteur : le lecteur de la commande (`fr-38-indetermine`)

Le texte (P-comp, exploratoire) dit qu'une plante est nommée dans la légende de la gravure, mais que la plante dessinée a
été découpée. Harnais : 182 codes ; commande : 101 (aucun code de la commande n'est absent du harnais). Le harnais lit le texte avec le
lecteur historique (`interpretation:interpreter/6`, sans option). La commande lit avec les options du chemin du noyau,
`ancrage(par_construction)` et `recit_rapporte(true)` (`oedipamaas:lire_la_figure/5`). « est nommé dans la légende » est
un marqueur de la liste M : les six entités du texte passent de la portée `represente` à la portée `source`
(énonciateur `cite(recit_non_nomme)`), et les codes qui en dépendaient ne sont plus conclus. Le genre `description`, que
seule l'entrée de la commande porte, ne change rien ici : le même texte, sans genre, donne les mêmes 101 codes.

C'est la différence documentée entre les deux chemins (`docs/mesures/BANC_COMPARATIF_OUTILS_2112.md`, limite 3 : lecteur
historique d'un côté, routage par genre et récit rapporté de l'autre), et sur ce texte la commande est la plus fidèle :
la plante n'est pas montrée.

## 4. Conséquences

- La production passe par la commande. Les mesures de rappel faites par le harnais valent pour la commande, à ces deux
  réserves près : (a) le harnais ignore les codes `non_certifie` ; (b) sur un texte qui contient un marqueur de récit
  rapporté, la commande conclut moins que le harnais.
- Pour qualifier une famille, mesurer par la commande ; ou corriger `comparer.py` (même filtre de statuts ; H comparé
  seulement d'un même chemin) et rejouer le harnais avec les options de lecture de la commande.
- **Confirmé sur les 400 textes P-comp** par le fil des ablations, après correction de sa comparaison (rectificatif de
  `REJEU_E11_2312.md`, § 3, PR #93) : 392 identiques, 7 interrompus dans au moins un chemin, 1 différent (`fr-38`), dans
  les deux passes. Les 150 textes rejoués ici sont une vérification indépendante de ce résultat, par une exécution de la
  commande refaite dans un autre conteneur.

## 5. Données

Rejeu de la commande (150 textes) et script de comparaison : `/mnt/project-files/e11_2312/instruction_ecart/` (hors du
dépôt, SHA256SUMS) ; entrées, K, base et sorties du harnais : `/mnt/project-files/e11_2312/pour_instruction/`.
