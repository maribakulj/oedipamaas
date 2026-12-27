# Fixer un sens par la structure de WordNet : trois échecs et leur leçon (26/12/2026)

Statut : **documentaire**. Rien n'est branché. Les jugements sont faits **par modèle**. C-trad et le sens par l'arbre
ont été jugés en double et à l'aveugle. « hierarchie » l'a été par un **seul juge, non aveugle**, l'auteur de la
spécification (`docs/ETAPE2_SENS_LIBELLES.md`, § 1.4 et annexe A) : sa réfutation n'a pas la même force que les deux
autres.

| règle | idée | mesure | erreurs strictes (limite 4 sur 200) |
|---|---|---|---|
| C-trad (`docs/ETAPE2_SENS_LIBELLES.md`, définition au § 4.2, mesure au § 8.1) | le mot et sa traduction appariée ont le même synset | 200 atomes neufs, 24/12 | 32 sur 200 |
| « hierarchie » (sonde S4) | un sens est gardé s'il est sous un sens quelconque d'un mot quelconque d'un ancêtre (`docs/ETAPE2_SENS_LIBELLES.md`, § 1.4) | 25 cas, jugement unique, non aveugle | 18 fausses sur 25 (ce critère ne s'appliquait pas) |
| sens par l'arbre (`docs/SENS_LIBELLE_PAR_L_ARBRE.md`, conditions F1 à F4) | le bon sens est le seul relié par voisinage aux ascendants, à l'en-tête et aux sœurs | 200 fiches neuves, 26/12 | **112 sur 200** (les deux annotateurs d'accord) |

**Mesure L1 du 26/12.**
- 200 fiches (177 en, 23 fr), tirées après un amendement daté et écrit avant toute annotation
  (`AMENDEMENT_L1_2612.md`) : le premier tirage, non informatif, a été abandonné sans annotation.
- **La population mesurée est celle de l'amendement (D2), non celle de la note.** Elle remplace les couples de
  `F1_SENS_A_FIXER.tsv` par les points fixés qui ont **au moins deux sens** dans le K de production, sur toutes les
  notations : 3 728 des 9 495 points fixés (39 %). Un point à un seul sens ne peut pas donner d'erreur stricte. Les
  112 sur 200 ne sont donc pas le taux d'erreur de tous les points fixés, ni celui de la famille F1 ; la réfutation de
  la règle n'en dépend pas.
- **Le français est descriptif.** Il ne compte que 23 classes, moins des 59 qu'exige une qualification : 5 erreurs
  selon les deux annotateurs, 1 selon un seul, 17 justes. Le taux anglais ne s'étend pas au français.
- Le sens fixé est hors des sens admissibles dans 86 cas selon l'annotateur 1, 83 selon l'annotateur 2, 81 selon les
  deux.
- Les 6 désaccords entre annotateurs ne changent pas le verdict.
- En français, 93,6 % des points (128 999 sur 137 853) ont au moins un sens que le voisinage ne peut relier (entrées
  DBnary sans concept, nœuds AAT), et 89 % (122 726) si l'on ne compte pas les points absorbés par un composé. La règle refuse alors de
  fixer : 144 points français fixés seulement, sur toutes les notations.
- **Limites** (`RESULTAT_L1.md`) : les fiches françaises portent des gloses anglaises (celles de WordNet) ; pour les
  verbes face à des sens nominaux (une dizaine de fiches), les annotateurs ont dû choisir seuls une convention, sans
  effet sur le verdict.

**Leçon commune.** Un lien de WordNet entre deux sens dit qu'ils sont voisins dans une hiérarchie. Il ne dit pas
lequel le texte ou le libellé vise. Ajouter des conditions sur ces mêmes liens ne change pas leur nature. Aucune
quatrième règle fondée sur ces relations n'est proposée. La suite demande une source d'une autre sorte : le texte
lui-même, une identité attestée, ou une décision de principe sur un modèle statistique hors ligne. Une page est en
préparation pour la propriétaire.

**Conséquences**
- Le côté texte de la note (§ 7), qui reposait sur la même machine, n'est pas implémenté.
- L'option `sens_restreints` du noyau n'est pas faite.
- La décision D-1 n'a plus d'objet pour l'instant.
- Le code de la ressource et ses tests restent sur la branche `claude/sens-libelle-arbre` (tête 11abf30b), non
  fusionnée et absente de main.

**Données** : `/mnt/project-files/sens_arbre_2612/`, qui contient la ressource, l'amendement (sha256 c8ab396b…), les
fiches, la clé, les annotations et `RESULTAT_L1.md`, inscrits au registre.
