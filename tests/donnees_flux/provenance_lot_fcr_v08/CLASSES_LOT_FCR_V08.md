# Classes d'écarts autorisés : lot FCR v0.8 (M1, M2, M5, M6), écrites AVANT toute production de références

Arbre de départ : l'arbre « après » du lot FCR (`arbre_apres_lot_fcr.json`, de1891f85dcd08da8335397f74bb76c9e65ff499).
Arbre après : le même, augmenté du seul diff du lot (fichiers moteur ; ni docs ni tests).

Les classes sont tirées de la spécification (`SPEC_COMPLEMENT_NON_REPRESENTE.md` v0.8, sha256 1ab9f75943dce711… ; FCR-2, FCR-3, I1) et des règles de
sortie existantes. Ce qui avait déjà été observé quand elles ont été écrites, et qu'il faut donc dire : la comparaison des deux INDEX de la base de la CI
(code de `main` contre code du lot) avait été faite pour savoir si les références devaient être refaites (une ligne de `requetes_index.pl` et 22
définitions de `definitions_index.pl` changent). Aucune sortie de la commande n'avait été produite ni comparée.

- **K1. Empreinte.** La feuille `versions.base` (l'index des requêtes change) : lignes de sortie des lots, mode `--texte`, manifestes.
- **K2. Ligne d'index `compilee` -> `partielle`** (M1, M2 : la ligne reçoit `complement_non_represente(Mots)` à la fin de ses raisons). Pour un code dont
  la ligne est dans ce cas : K2a `compilation.statut` ; K2b `compilation.raisons` ; K2c la raison de non-établissement `compilation_partielle` ; K2d les
  conséquences de la règle d'usage 2 existante (`usage.classe`, `usage.raison`, compteur `codes_appui_lexical_direct_sans_appui_lexical`).
- **K3. Ligne d'index déjà `partielle`** (information, sans autre effet) : la raison `complement_non_represente(Mots)` ajoutée à la fin de
  `compilation.raisons`, OU la liste `Mots` de cette raison, déjà présente, qui gagne des mots (M2) sans en perdre aucun ; et leur recopie dans le détail de
  la raison de non-établissement `compilation_partielle`. Statut et usage inchangés.

Interdit (arrêt de la procédure) : tout code ajouté, retiré ou déplacé ; tout changement de statut de code, de preuve, d'hypothèse, de formule, de type, de
famille, de qualification, d'erreur ; tout changement des récapitulatifs ; tout mot retiré d'une raison `complement_non_represente` ; toute raison
`detecteur_en_echec` ou `detecteur_en_erreur` dans `requetes_index.pl` ou dans une sortie ; toute raison ajoutée à une ligne `non_prise_en_charge` ou
`invalide`.

Index : `requetes_index.pl` ne change que par K2 et K3 ; `definitions_index.pl` ne change que par `compilee` -> `partielle` avec la raison (M2, ou M5 :
`detecteur_en_echec(fcr)` / `detecteur_en_erreur(fcr, E)`), ou par la raison ajoutée à une définition déjà `partielle` ; la commande ne lit pas le statut
de `definitions_index.pl` pour ses sorties. `libelles_lus.pl` identique.
