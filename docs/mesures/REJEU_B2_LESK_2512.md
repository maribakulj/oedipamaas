# Rejeu en mémoire de (B2, Lesk) et classement des propositions : résultat négatif documenté (25/12/2026)

Statut : **documentaire**. Rien n'est branché. Le noyau n'est pas modifié. Ces résultats viennent de jugements et de
contrôles faits **par modèle**, et non de références validées humainement.

## 1. Rejeu préinscrit

- Spécification : `docs/SPEC_CONTEXTE_PREFERENCE.md` (PR #123), option (B) du § 8.
- Préinscription : `PREINSCRIPTION_REJEU.md` (sha256 96dcc542…), écrite avant toute exécution.
- Les seuils n'ont pas changé après coup.

| condition | verdict |
|---|---|
| C1, fréquence des égalités de B2 (seuil 2 %) | remplie : 11,5 % des appels français ont un groupe à égalité ; 0,06 % en anglais |
| C2, équivalence des conclusions (T-C1) | aucun écart sur 198 des 200 textes de c5_suivante ; 158 906 preuves par bras, toutes acceptées par le vérificateur. Deux documents français n'ont pas pu être menés en calcul complet (plus d'une heure, 7 à 10 Go) |
| C3, fidélité à la mesure SEL (T-C5) | **non remplie**. R3 : la couverture française du tirage 2 est de 89,95 % (331 sur 368), sous le seuil de 90 %. R1, R2, R4 et R5 passent ; les écarts de préordre sont de 0,83 % et 0,30 % en français |
| C4, effet sur la première preuve (X7.10) | non mesurée, car C3 a échoué avant |
| C5, exploitabilité | vide : aucun code `etabli` dans les 200 textes (48 835 `conditionnel`, 227 `non_certifie`, identiques sous les deux bras) |
| C6, coût | remplie : +1,9 % au temps médian français, aucune erreur de clé, aucun nouveau `delai_depasse` |

**Conclusion préinscrite.** Le critère n'est pas atteint. Le noyau n'est pas modifié et la politique n'est pas branchée.

**Constat de fond.** Le théorème C de la spécification le prévoyait : une préférence ne change aucun code en calcul
complet. Le départage par Lesk ne peut donc corriger aucun code faux. Il ne change que la preuve présentée : 605 codes
français, soit 1,9 %, changent de première preuve.

**Points de spécification relevés.** Ils sont à corriger avant toute reprise, sans rouvrir cette mesure :
- R1 exige un idf pour tout lemme de la mesure, alors que le § 5.2 ne donne d'idf qu'aux lemmes des signatures ;
- « Les conclusions de c5 » est ambigu dans X7.10.

La principale cause de non-couverture est un défaut du lecteur : il range des participes parmi les propriétés.

## 2. Classement des propositions : comptage exploratoire

La question : une préférence peut-elle **classer** les codes non certifiés, sans en retirer aucun ? Un code est
rétrogradé si aucune de ses preuves n'emploie seulement des sens de la classe de tête de (B2, Lesk). Le comptage porte
sur les 160 faux de l'étape 0 et les 195 codes justes du même lot. Ces cas ont servi au diagnostic (PR #127) : le
comptage est **exploratoire** et n'établit aucun gain. La règle a été écrite avant le calcul.

| population | rétrogradés, témoin affiché | rétrogradés, témoins admissibles (alt) |
|---|---|---|
| faux de sens du texte, S1 (46) | 43 | 26 |
| faux de sens du libellé, S2 (9) | 7 | 5 |
| autres faux (105) | 69 | 27 |
| **justes (195)** | **99** | **18** |

- **Le témoin affiché ne convient pas.** Dans une `couverture`, tous les sens mènent au concept, et le témoin est le
  plus petit identifiant dans 481 liens sur 496. La règle de base ne mesure donc qu'un artefact. Avec les témoins
  admissibles, aucune `couverture` n'est rétrogradable, et le classement n'agit que sur les `chemin`. Sur les `chemin`
  seuls, il rétrograde 14 justes sur 40 et 56 faux sur 78.
- **En anglais, Lesk n'agit jamais.** B2 n'y laisse aucune égalité, si bien que la préférence anglaise se ramène au
  rang de traduction. En français, Lesk réduit la classe de tête pour 507 mots sur 947.
- **Faisabilité.** La règle de base se calcule en sortie, sans toucher au noyau, mais elle demande la vue du texte et
  les index du rejeu. La règle « alt » demande l'accès aux témoins admissibles (`satisfaction:liens_pos`, interne) :
  c'est une modification du noyau.
- **Limites.** Les comptes ne sont pas pondérés. Les faux ont été tirés par case et par langue, alors que les justes
  sont pris en totalité : il faut comparer par type de preuve, pas en total. Le K de l'étape 0 n'est pas archivé ;
  celui du rejeu reproduit à l'identique ses 3 273 liens lexicaux.

## 3. Archives

- `/mnt/project-files/contexte_rejeu_2512/` contient la préinscription, le code du rejeu, A0/T-C1, C6, T-C5, l'index et
  `RESULTAT_REJEU.md`.
- `/mnt/project-files/classement_propositions_2512/` contient la règle, les comptes et les scripts (privé : textes de
  notices).
- Les deux sont inscrits au registre de conservation.
