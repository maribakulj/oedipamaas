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

## 4. Mesure préinscrite du classement, hors des 160 cas (26/12)

On a d'abord fait un accès en lecture seule aux témoins admissibles, sur la branche
`claude/temoins-admissibles-lecture`. Il n'est pas fusionné, car il touche le noyau. Sur 189 des 200 textes, les
sorties sont identiques à celles de main ; sur les 11 autres, l'égalité n'est pas établie.

La mesure suit une préinscription faite par l'orchestrateur. Elle porte sur les codes jugés de l'étape 0 qui ne font
pas partie des 160 cas. La règle est « alt ». Le critère retient le classement si les justes rétrogradés sont au plus
15 % et si l'écart (faux − justes) dépasse 20 points, avec une borne inférieure de son intervalle au-dessus de
10 points.

| langue | faux à `chemin` rétrogradés | justes à `chemin` rétrogradés | écart [IC 95 %] |
|---|---|---|---|
| anglais | 68,2 % (394/578) | **17,9 %** (7/39) | 50,2 [35,8 ; 62,1] |
| français | 66,8 % (627/939) | **25,6 %** (11/43) | 41,2 [26,8 ; 54,9] |

**Verdict : non retenu.** Trop de codes justes sont rétrogradés, dans les deux langues. La règle d'arrêt (« moins de
50 justes ») était ambiguë. Lue sur les seuls justes à `chemin` (39 et 43), elle imposait de s'arrêter avant la
mesure. Le verdict est donc présenté comme **descriptif**. La conclusion ne change dans aucune des deux lectures. À
titre descriptif, la précision des codes en tête double : en anglais, 27,4 % contre 14,7 % ; en français, 14,2 % contre
6,8 %. Elle reste toutefois très loin d'une précision certifiable.

## 5. Pourquoi les gains de Lesk sur le choix des sens n'améliorent pas les classifications

Cette analyse s'appuie sur les données ci-dessus et sur les 55 fiches de sens de la PR #127, sans nouvelle étude.

1. **Une préférence ne décide pas de l'existence d'un code.** Un code est émis dès qu'une lecture admissible le prouve
   (supervaluation, ⊥ gardé). Choisir un sens en premier ne retire aucune lecture, ce qui est voulu (principe 1.1) : le
   code faux reste émis, et seule la preuve affichée change (théorème C ; 605 codes français, 1,9 %). Le gain de +4,6
   points en A@1 sur SEL porte sur le sens rangé premier ; le codage, lui, dépend de l'ensemble des sens admissibles.
   Pour qu'un meilleur choix de sens améliore le codage, il faut qu'il agisse sur la décision. Il le peut par une
   exclusion, interdite sauf par la grammaire ou la logique. Il le peut aussi par un classement des propositions, qui
   est mesuré ici et ne suffit pas.
2. **La moitié des erreurs de sens sont des couvertures, où aucun sens du texte ne se distingue.** Dans une
   `couverture`, le mot du texte et celui du libellé sont égaux, et tous les sens du mot du texte rejoignent le libellé,
   parce que le sens du mot du libellé n'est pas fixé (étape 2, mesure d'arrêt échouée). Sur les 46 faux S1, 9 sont
   des couvertures seules et 6 des cas mixtes. Aucun choix de sens côté texte ne peut les écarter, tant que le sens du
   libellé n'est pas fixé. C'est le cas d'« avocat », de « pièce », d'« opération », de « mistress » et de « nursery ».
   **Le problème est bilatéral** : le désambiguïser d'un seul côté ne sert à rien dans ce cas.
3. **Sur les chemins, Lesk se trompe trop souvent pour classer.** Le classement rétrograde 24 des 31 S1 à `chemin` seul,
   mais aussi 18 à 26 % des codes justes. Avec une précision de départ de 7 à 15 %, rétrograder un quart des justes coûte
   plus cher en rappel que ce que la précision y gagne. La cause tient au taux d'erreur du premier sens. Sous B2, N@1 valait 38 % en français sur les pilotes (X7.1,
   PR #100) ; même avec le gain de Lesk, environ un sens sur trois reste mal choisi.
4. **En anglais, Lesk n'agit jamais.** B2 n'y laisse aucune égalité (0 mot sur 386), et la préférence anglaise est donc
   le rang de traduction, c'est-à-dire le premier sens de WordNet. Or 57 % des erreurs de sens pondérées sont anglaises
   (PR #127). Le seul mécanisme mesuré ne touche pas la langue qui porte le plus d'erreurs.
5. **Une partie des « erreurs de sens » sont des erreurs de lien.** Les 19 erreurs françaises L2 ont un synset qui
   n'est même pas un sens du mot : il vient du pivot de traduction. Aucune sélection parmi les sens ne les corrige, car
   le sens fautif n'est pas parmi eux.

**Ce qui en découle** (pistes, aucune n'est lancée) :
- Fixer conjointement le sens du mot du texte et celui du mot du libellé, comme un même problème de désambiguïsation
  dans les deux contextes (point 2), plutôt que du seul côté du texte.
- Une sélection anglaise qui ne soit pas le premier sens de WordNet (point 4).
- Faire agir la désambiguïsation sur la certification par des preuves qui tiennent pour tous les sens admissibles, et
  non par une préférence. Un code reste `conditionnel` quand ses preuves dépendent du sens. C'est déjà la règle. Le
  gain viendra donc des connaissances qui ferment des sens (clôtures à périmètre explicite, autre fil), non du
  classement.
