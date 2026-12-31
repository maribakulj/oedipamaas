# Classes d'écarts autorisés : lot FCR (spécification v0.6, sha256 e7e7bea0529d5e24…), écrites AVANT toute production de la v0.6

Arbre de départ : l'arbre « après » de l'étape 0 (`arbre_apres_lot_etape0.json`, 6dd1c4fb89b9957a4611c875e2db11fca60339d6).
Arbre après : le même, augmenté du seul diff du lot FCR (fichiers moteur ; ni docs ni tests). Cette liste remplace celle écrite pour la v0.4, qui
reste dans l'historique avec ses références (commit 066ea046) ; les références comparées « avant » sont toujours celles de l'étape 0.

Tirées de la spécification (FCR-2, FCR-3, I1, I5, D5, v0.2 à v0.6) et des règles de sortie existantes. Aucune n'est tirée d'une sortie de la base de la CI.

- **K1. Empreinte.** La feuille `versions.base` (l'index des requêtes change) : lignes de sortie des lots, mode `--texte`, manifestes.
- **K2. Ligne d'index `compilee` -> `partielle`** (la ligne reçoit `complement_non_represente(Mots)` à la fin de ses raisons ; les notes `recuperee(_)`
  en sont retirées, comme aux lots précédents). Pour un code dont la ligne est dans ce cas :
  - K2a `compilation.statut` `compilee` -> `partielle` ;
  - K2b `compilation.raisons` : la raison ajoutée à la fin ;
  - K2c la raison de non-établissement `compilation_partielle` apparaît, avec le même statut et les mêmes raisons ;
  - K2d conséquences de la règle d'usage 2 existante (étape 0 : une requête non `compilee` ne donne pas `appui_lexical_direct`) :
    `usage.classe` -> `exploratoire`, `usage.raison`, et le compteur `codes_appui_lexical_direct_sans_appui_lexical` du manifeste, recalculable
    depuis les lignes de la sortie.
- **K3. Ligne d'index déjà `partielle`** (information, sans autre effet) : la seule raison `complement_non_represente(Mots)` à la fin de
  `compilation.raisons`, et sa recopie dans le détail de la raison de non-établissement `compilation_partielle`. Statut, usage inchangés.
  `Mots` est le reste du bilan, sans égard aux autres raisons de la ligne.

Interdit (arrêt de la procédure) : tout code ajouté, retiré ou déplacé ; tout changement de statut de code, de preuve, d'hypothèse, de formule
(suffisante, nécessaire), de type, de famille, de qualification, d'erreur ; tout changement des récapitulatifs ; toute raison
`detecteur_en_echec` ou `detecteur_en_erreur` ; toute raison ajoutée à une ligne `non_prise_en_charge` ou `invalide`.

Index (FCR-3) : `requetes_index.pl` ne change que par K2 et K3 ; `definitions_index.pl` ne change que par `compilee` -> `partielle` avec la raison, ou
par la raison ajoutée à une définition déjà `partielle` ; `libelles_lus.pl` identique.

Lignes attendues d'après la spécification : 31A2523 en (`against`, `each`, `other`), 48C812 fr (`derrière`) ; toute autre ligne est listée après
production, avec sa cause (mot, catégorie du bilan et fonction dans l'arbre).
Par rapport aux références v0.4, des mots peuvent entrer dans `Mots` (occurrence d'un terme composé, unité étrangère) ou en sortir (`mark` d'une
complétive coordonnée, `mark` couvert par le lien, nom en plusieurs mots épelé) : chaque écart avec la v0.4 est listé après production.
