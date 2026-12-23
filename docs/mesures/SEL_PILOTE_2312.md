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

## 4. Épreuve du guide 0.2 et gel (23/12, en soirée)

- **Feuilles v2** (`sel_jeu/scripts/pilote_tirer_v2.py`) :
  - la mention de K est retirée ;
  - la consigne de la ligne M porte « oui, non ou X » ;
  - le plafond se règle (`--max-candidats`) ;
  - les identifiants commencent par `PIL2-`.

  Réglé à 30, le script redonne exactement le tirage du premier pilote.
- **Sous-ensemble neuf.** Il réunit les textes de rang 51 à 80 de chaque langue, sans aucun texte déjà annoté. Un texte
  de P-réel (rang 71, fr) a été remplacé par le suivant du rang. **Règle retenue : aucun texte de P-réel n'entre dans un
  pilote ni dans un jeu SEL.** Le tirage est fait au plafond de 60 :
  - en anglais, 40 occurrences sur 40 ;
  - en français, 34 sur 40. Le quota n'est pas atteint ; il est déclaré tel quel, sans être relâché.

  Les feuilles comptent en médiane 6 sens par occurrence, au plus 49. 28 occurrences dépassent 60 candidats, toutes en
  français.
- **Double annotation à l'aveugle avec le guide 0.2** : α ordinal de 0,99 en fr et 0,98 en en, avec 14 sens en
  désaccord.
  - Un arbitre a tranché ces désaccords en deux phases : d'abord seul, puis avec les deux lectures. Il a fait
    3 changements entre les deux phases.
  - Il a aussi formulé six règles pour les points restés ouverts : M quand il ne reste que des P, « englober », les sens
    exclusifs, X pour les participes et les composés, les motifs figurés, la consigne de la ligne M.
  - L'accord est sans doute surestimé : ce sont des agents du même type.
- **Gel**, décision de l'orchestration avec l'accord de la coordination :
  - le guide passe en version **1.0** (`sel_jeu/guide/GUIDE_ANNOTATION_SEL_v1.0.md`), et ses six règles sont ratifiées ;
  - le **plafond de candidats est fixé à 60**. Au-delà, l'occurrence est comptée et rapportée, mais pas tirée.

  Tout changement ultérieur donnera une version 1.1 justifiée. Le protocole 0.2 n'est pas modifié : l'addendum
  `sel_jeu/ADDENDUM_PROTOCOLE_2312.md` consigne ces choix.
- **Limites.**
  - Les six règles du gel viennent de cette épreuve ; elles n'ont pas été éprouvées sur un sous-ensemble neuf.
  - Les quasi-doublons de P-réel ne sont pas encore contrôlés.
  - Le jeu principal attend toujours les empreintes côté qualification (SEL.Q4), et le sous-échantillon humain n'est pas
    disponible.
