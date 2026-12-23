# Pilote du jeu SEL (sélection contextuelle des sens), 23/12 : exploratoire, non figé

> **Statut.** Ce pilote est exploratoire et n'est pas figé. On n'a pas vérifié que ses textes ne recoupent pas ceux de la
> qualification : les empreintes côté qualification n'ont pas été calculées, et leurs textes d'entrée ne sont pas encore
> localisés. Le jeu scellé n'a pas été ouvert. Les jugements sont des jugements de modèle (deux agents annotateurs et un
> arbitre), sans validation humaine. Le protocole suivi est `sel_jeu/PROTOCOLE_SEL.md` 0.2 (§ 5, § 6, § 9).

## 1. Ce qui a été fait

- **Candidats.** Ils sont recalculés avec le K de l'état intégré E11 (`outils/sel/candidats_k.pl`). Sur les textes du
  pilote, la sortie est identique octet pour octet à celle du K d'E7 : les 30 graines retirées depuis E7 ne touchent aucun
  mot de ces textes.
- **Tirage.** Avec 30 textes par langue, le quota français n'est pas atteint (36 occurrences sur 40). Le protocole interdit
  de relâcher un quota : il prescrit d'élargir les textes. Le préfixe reste stable, et le quota est atteint à 50 textes par
  langue. Le tirage donne 40 occurrences en fr et 40 en en (catégories n 28, v 8, a 4 ; classes 2-3 : 14, 4-9 : 13,
  10-30 : 13).
  - Aucun de ces textes n'appartient à P-réel. Le contrôle porte sur l'identifiant, l'identifiant natif et l'empreinte
    normalisée.
- **Guide d'annotation 0.1.** Ses exemples viennent tous des textes de développement. Ses règles ont été ratifiées pour le
  pilote seulement.
- **Annotation.** Deux agents ont annoté à l'aveugle, dans des dossiers distincts. Un arbitre a ensuite tranché les
  27 désaccords en deux temps : d'abord seul, puis en voyant les deux lectures. Il a changé 5 étiquettes entre les deux
  phases, et les deux phases sont conservées.
- **Guide 0.2.** Il intègre les révisions issues des désaccords : « autre aspect », sens de domaine, définition
  d'« englober », interdiction de mettre N par défaut. La version 0.1 est gardée. La 0.2 n'a pas encore été éprouvée.

## 2. Résultats

| | fr | en |
|---|---|---|
| sens jugés (40 occurrences) | 361 | 288 |
| α de Krippendorff ordinal (A > P > N ; I manquant) | 0,96 | 0,94 |
| sens en désaccord | 13 | 14 |
| occurrences ayant au moins un sens A | 38 | 38 |
| « aucun sens ne convient » (M = oui) | 0 | 1 |
| X (lemme ou catégorie mal analysés) | 1 | 0 |
| sens sans aucune glose (jugés I) | 8 | 7 |
| sens ouverts issus du Wiktionnaire, sans glose WordNet | 73 (20 %) | 0 |
| occurrences ambiguës (au moins 2 sens) au-delà de 30 candidats | 28 % | 2 % |
| … au-delà de 60 | 5,3 % | 0 % |

- **Accord.** L'α dépasse largement le seuil de 0,67. Il est sans doute surestimé : les deux annotateurs sont des agents du
  même type et suivent le même guide. Le jeu principal mesurera l'accord entre agents et humains sur un sous-échantillon,
  comme le prévoit le protocole.
- **Temps.** Il faut environ 2 minutes de calcul par feuille de 40 occurrences. Ce temps n'est pas comparable à un temps
  humain.
- **Plafond de candidats (L1).** C'est le principal enseignement. Avec le plafond de 30, le jeu exclurait 28 % des
  occurrences ambiguës françaises, c'est-à-dire la plus forte ambiguïté. Le maximum observé est de 146 candidats. **Choix
  provisoire de l'orchestration pour la suite du pilote : plafond de 60, présenté en deux pages, et la part exclue au-delà
  reste rapportée.** Ce choix pourra être revu.

## 3. Limites et suite

- Le pilote ne mesure pas l'exactitude d'une politique de sélection (§ 8 du protocole : 40 occurrences ne suffisent pas).
- Corrections à apporter à la feuille (`pilote_tirer.py`) avant le jeu principal :
  - la mention « K » apparaît dans la ligne AAT ;
  - la consigne M ne mentionne pas X.
- La règle M n'est pas tranchée quand il ne reste que des P alors que le texte n'hésite pas (guide 0.2, § 6).
- Prochaine étape : éprouver le guide 0.2 et le plafond de 60 sur un sous-ensemble neuf du pilote élargi, puis figer le
  protocole. Le jeu principal reste suspendu au calcul des empreintes côté qualification (SEL.Q4).
- Données, hors du dépôt : `campagnes_1912/sel_jeu/pilote/` (`etape1_textes_50/`, `etape2_candidats_E11_50/`,
  `etape3_tirage_E11_50/`, `annotations_E11_50/`, `arbitrage_E11_50/`, `LISEZMOI_E11_2312.md`) et `sel_jeu/guide/`.
