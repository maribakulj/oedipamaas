# E3 : règle de découpage des libellés Iconclass en faits d'iconographie

Écrite avant le découpage (FAITS_ICONO.tsv). Étude E3, protocole du § 9 (PROTOCOLES.md, X-ic). Version 1, 20/12/2026.

## 1. Unités découpées

- Pour chacun des 20 épisodes (EPISODES.tsv) : le libellé anglais de la notation de l'épisode, puis le libellé anglais de
  chacune de ses sous-notations directes.
- Libellés : `iconclass-data`, commit 0595358b, fichiers `txt/en/*.txt`.
- Sous-notations directes : les éléments du champ `C` de la notation dans `notations.txt` (même commit). Les
  sous-notations produites par les clés (`K`) ou par les noms entre parenthèses `(...)` ne sont pas incluses.
- Chaque libellé est découpé seul. On ne complète jamais le libellé d'une sous-notation par celui de sa notation mère.

## 2. Ce qu'est un fait

Un fait est une assertion atomique en anglais : un prédicat avec ses arguments et les circonstances qui s'y attachent
directement. Une ligne de FAITS_ICONO.tsv porte un seul fait, avec son id (F001, F002, ...), l'épisode, la notation
source (celle du libellé découpé), le libellé d'origine intact et l'assertion.

Catégories (colonne `categorie`) :

- `participant` : une personne, un être ou un groupe nommé comme présent ou identifié (apposition, « X est Y ») ;
- `action` : une action, un événement, un état ou une relation (y compris « sont amants », « sont mariés ») ;
- `objet` : un objet ou un attribut matériel dont le libellé dit la présence, l'état ou la possession ;
- `circonstance` : lieu, moment, manière, moyen, but, motif, punition, présence ou absence d'autres personnes ;
- `episode` : le libellé ne fait que nommer un épisode sans le décrire (« the Annunciation », « the Calydonian hunt ») ;
  l'assertion est alors « le nom de l'épisode a lieu » ;
- `representation` : une assertion sur la façon de représenter (« half-length figures », « no particular event is
  emphasized », « symbolic representations »), et non sur ce qui est représenté ;
- `non_assertif` : le libellé n'affirme rien sur un contenu (indication d'indexation seule) ; la ligne existe pour que le
  compte soit complet, l'assertion est vide et le fait n'est pas confronté.

## 3. Règles de découpage

1. **Un prédicat, une assertion.** Une phrase à plusieurs prédicats donne autant d'assertions que de prédicats
   (« Judas goes out ..., betrays Christ and receives the reward » : trois).
2. **Subordonnées de but, de motif, de moyen, de punition :** une assertion de catégorie `circonstance` qui désigne
   l'action principale sans la répéter (« The change is made to avoid detection by Juno. »). L'action principale a sa
   propre assertion.
3. **Reprise.** Quand le libellé énonce deux fois la même proposition (titre puis explication), une seule assertion.
4. **Coordination.** Une coordination est éclatée, une assertion par conjoint, quand elle porte sur le sujet ou l'agent
   d'un prédicat distributif (chacun satisfait le prédicat seul : chasser, regarder, être présent, s'enfuir) et que les
   conjoints ont le même rôle. Elle est conservée quand le prédicat est collectif ou réciproque (amants, mariés, ensemble)
   et quand elle porte sur le patient ou le complément (« reproaches Herod and Herodias » reste une assertion). Dans le
   doute, on ne divise pas. Un libellé réduit à une liste de noms propres (« Perseus and Andromeda ») donne une
   assertion `participant` par nom. Une paire d'événements nommés (« Temptation and Fall ») donne une assertion par
   événement.
5. **Participants non répétés :** un participant n'a sa propre assertion que s'il n'est pas déjà argument d'une autre
   assertion du même libellé, sauf apposition qui l'identifie (« her parents Cepheus and Cassiopea »).
6. **Modalités conservées :** « usually », « sometimes », « often », « may be », « possibly », « or », « alternatively »,
   « e.g. » restent dans l'assertion, aux mêmes mots.
7. **Sujet explicite et anaphore.** On met le sujet en toutes lettres et on résout un pronom (« he », « her », « them »,
   « his own ») par le référent nommé dans le même libellé, quand il n'y en a qu'un.
8. **Nominalisations.** Un nom d'action avec ses participants se met sous forme de proposition avec les mêmes mots
   racines (« adoration of the Christ-child by the shepherds » : « The shepherds adore the Christ-child. »). Un participe
   passé ou présent sans verbe conjugué devient un verbe conjugué (« Mars and Venus making love » : « Mars and Venus
   make love. »). La négation et « sans » deviennent « n'est pas » (« without Joseph and Mary » : « Joseph is not
   present. », « Mary is not present. »).
9. **Fidélité.** Interdit : ajouter un participant, un lieu, un moment, une cause, un rôle ou un objet absent du libellé ;
   préciser un nom propre non donné ; corriger ou compléter d'après un texte, une tradition ou la notation mère. Ce
   découpage ne dit pas si le libellé est vrai ; il le reformule sans rien y mettre.

## 4. Ce qui n'est pas découpé (reste dans le libellé d'origine)

- les références scripturaires ou textuelles entre parenthèses (« Luke 1:26-38 », « Ovid, Metamorphoses I 611 ») :
  ce sont des renvois, non des faits ;
- les noms vernaculaires, latins ou allemands entre guillemets simples (« 'Oelberg' », « 'Ecce Homo' », « 'Ostentatio
  Christi' ») : noms de la scène, non faits ;
- ce qui suit le signe `~` (renvoi à une autre notation) ;
- les codes de clé (« - EE - ») ;
- les consignes d'indexation (« to be used as additional notation only », « (in general) ») ; un libellé qui n'est que
  cela reçoit une ligne `non_assertif`.

## 5. Contrôle

Un contrôle mécanique liste, pour chaque assertion, les mots pleins (en minuscules, sans les mots-outils) absents du
libellé d'origine, aux flexions simples près. Ce contrôle ne remplace pas la relecture : il signale d'éventuels ajouts,
qui sont corrigés ou justifiés dans le rapport. Le découpage lui-même est fait à la main par le chercheur (Sonnet) ; il
n'a pas été relu par un second lecteur à ce stade.
