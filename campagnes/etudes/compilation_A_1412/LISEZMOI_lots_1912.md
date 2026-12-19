# Lots 1 à 3 du chantier A : archive du 19/12

Ce sont les données d'étude des lots de récupération constructive, issues de `/home/user/donnees/etudes/compilation_A_1412/` :
- `lot1_adjudication/` (PR #55) ;
- `lot2_detecteurs/` (PR #56) ;
- `lot3_detecteurs/` et `lot3_mesures/` (PR #58, et mesures de la suite du lot 3).

Les mesures de statut (`compilee`, `partielle`, `non_prise_en_charge`) après chaque lot figurent dans
`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md` du dépôt de code (§ 9.4, 10.4 et 11.4).

## Règles appliquées

Ce sont celles de `campagnes/CONTROLE_LICENCE_1612.md` :
- aucun extrait de K (classe a) ;
- aucun fichier portant des marqueurs de données WordNet, WOLF, DBnary ou AAT (classe b) ;
- aucun texte tiers ;
- aucun lien symbolique.

Règle ajoutée par l'orchestrateur : **rien de la partition scellée du banc de compilation**. Tout fichier qui mentionne
cette partition est retenu hors de la branche jusqu'à une relecture, qu'il s'agisse de données, de scripts ou de prose.
Ces fichiers peuvent nommer des notations scellées ou porter des jugements à leur sujet. Les clés de désaveuglement
(`cle*`) sont retenues de la même façon, car elles peuvent couvrir des lignes scellées.

Chaque fichier écarté figure dans `EXCLUSIONS_lots_1912.tsv`, avec son sha256, sa classe et son motif. Les copies sont
conservées hors branche. Comptes par classe : douteux-scelle 18, retenu-orchestrateur 30, scelle 2, licence 1 (un drapeau par ligne dérivé de DBnary).

Les fichiers publiés sont contrôlés par `SHA256SUMS_lots_1912.txt`. Le `SHA256SUMS.txt` de ce dossier ne couvre que
l'archive antérieure : il est inchangé.

## Statut

Contrôle mécanique, avec la décision de rétention de l'orchestrateur. Cette archive n'est pas validée humainement.
