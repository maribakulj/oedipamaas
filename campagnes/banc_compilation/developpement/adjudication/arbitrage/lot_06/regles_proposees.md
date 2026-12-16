# Règles proposées par l'arbitre A6 (lot 06, vague 3)

Propositions au format du § 5 de GUIDE_ADJUDICATION.md. Le journal `journal_regles_dev.md` (R-1 à R-27) est figé pendant
la vague (O-12) : ces règles sont citées dans le motif des décisions sous leur numéro A6-k, et le champ `regles` des
décisions ne porte que des R-n (O-13). Elles s'appliquent aux unités du lot 06 adjugées après leur naissance, dans
l'ordre de l'index du lot. Toutes sont à l'état `proposee`.

## A6-1

- **Énoncé.** Un « 's » ou un déterminant possessif devant un nom d'action (« Abijah's war », « son choix ») est un
  déclencheur D4, relevé à la lettre du 2.1. Dans Φ, il ne donne pas de possession : le possesseur prend le rôle que le
  5.6 donne au complément du nom d'action (agent, patient), sans relation `lex:'s`, `lex:of` ni `lex:de` de l'événement
  vers lui.
- **Paragraphe complété.** GUIDE_ANNOTATION § 2.1 (D4), § 3.7 (après un nom d'action : pas de possession), § 5.6.
- **Motif.** Le 2.1 compte « 's » et les possessifs parmi les D4 sans condition, mais le 3.7 n'exclut la possession après
  un nom d'action que pour « of », « de ». Le génitif et le possessif disent la même chose que « de » (l'autre langue les
  rend ainsi : « guerre d'Abiam ») ; la relation de l'événement vers son agent ajoute une condition sans contenu.
- **Date et unité d'origine.** 15/12/2026 ; 71L122 (en), feuille 98305b41.
- **Unités où elle est appliquée.** 71L122 (en) ; 73A2354 (en), feuille ddcdde56 ; 94L4116 (en), feuille 01697854.
- **État.** `proposee`.

## A6-2

- **Énoncé.** Un lien que le libellé dit entre deux événements figurés, et qui n'est ni un rôle ni un lieu, s'écrit par
  un élément `autre` qui porte sur ces événements, de `mots` le marqueur du libellé, et de description le lien :
  - la succession (« et puis », « puis », « then », « and finally ») ;
  - le but d'une action quand l'action visée est elle-même écrite comme un événement (« il se tue pour montrer … »).

  Le lien n'est pas omis, et il ne s'écrit pas par une `relation` entre variables d'événement. La lecture est
  `non_representable` (limite `autre`, 7.2), puisqu'aucune requête n'implique ce lien. Quand le terme de repère n'est
  pas figuré, ce cas ne s'applique pas : une partie du récit désignée par le temps est un `source_texte` (3.10), et un
  but non figuré est un concept (R-25).
- **Paragraphe complété.** GUIDE_ANNOTATION § 5.1 (tout ce que dit le libellé), § 5.6, § 7.2 et § 7.3 (limite
  `autre`) ; § 2.1 (« et puis » : D1 de fonction `autre`).
- **Motif.**
  - Le guide ne dit pas comment écrire l'ordre ou le but entre deux scènes figurées.
  - Omettre le lien rend Φ plus large que le libellé, contre le 5.1. Le langage des requêtes n'a ni ordre ni but (7.1).
  - Une `relation` entre deux variables d'événement prêterait au langage un sens qu'il n'a pas. Elle rendrait
    représentable un lien que rien dans l'image ne fixe.
- **Date et unité d'origine.** 15/12/2026 ; 98B(JUBELLIUS TAUREA, T.)68 (fr), feuille 95978174.
- **Unités où elle est appliquée.** 98B(JUBELLIUS TAUREA, T.)68 (fr).
- **État.** `proposee`.

## A6-3

- **Énoncé.** Un parent dont le libellé est une liste de noms coordonnés, et que ses enfants reprennent séparément,
  n'implique au sens du § 6 aucun de ces noms en particulier. Deux cas sont visés :
  - la liste des personnages d'un livre ou d'un récit : « Ajax, Ulysses, Polyxena, Hecuba… » ;
  - une coordination dont les enfants reprennent les termes un à un : « Hesperus and Phosphorus ».

  Un tel parent ne rend pas non distinctif le nom qu'une notation enfant reprend. Le nom est `non_distinctif` seulement
  si toutes les sœurs le contiennent ; sinon il est la `difference`.
- **Paragraphe complété.** GUIDE_ANNOTATION § 6 (« le libellé d'un parent l'implique ») et § 3.1 (une énumération
  n'exige qu'un terme).
- **Motif.**
  - Le § 6 ne dit pas ce qu'implique un parent fait d'une liste.
  - Lue comme une énumération (3.1 : « les enfants reprennent les termes un à un »), la liste n'implique que l'union
    de ses termes.
  - Lue comme une coprésence, elle exigerait tous les personnages d'un livre dans chaque image d'un épisode, ce que
    ses enfants démentent.
  - Les fiches divergeaient sur ce point : « Ulysse est dans le parent » d'un côté, « il distingue la notation de ses
    sœurs » de l'autre.
- **Date et unité d'origine.** 15/12/2026 ; 83(OVID, Metamorphoses XIII:123-381) (en), feuille fbf7c1f1.
- **Unités où elle est appliquée.**
  - 83(OVID, Metamorphoses XIII:123-381) (en) ;
  - 92E41 (en), feuille 4c3aa075 ;
  - 83(OVID, Metamorphoses V:385-424) (en), feuille 50fcee28 ;
  - 12L13(ODIN) (fr), feuille 0c678dbf.
- **Note sur la date.** La décision de 83(OVID, Metamorphoses XIII:123-381) a d'abord été écrite en sens contraire,
  puis corrigée avant la remise, quand le cas de 92E41 a montré l'incohérence. Le BILAN le signale.
- **État.** `proposee`.

## A6-4

- **Énoncé.** Le cas visé : un mot de rubrique du 4.9 (aspects spécifiques, specific aspects, allegorical aspects…)
  placé avant un « ~ », suivi de la figure de la notation à nom (« aspects spécifiques ~ St Hommebon ») ou de son
  générique (« specific aspects ~ male saint »).
  - On écrit un seul `theme`. Ses sujets sont la figure, référent conjoint, avec son nom. Son aspect est le mot de
    rubrique, sorte `concept`.
  - Le gabarit inverse donc l'ordre littéral du 4.3, qui donnerait le mot de rubrique pour sujet et la figure pour
    aspect.
  - La lecture littérale est écartée : elle fait d'un concept non figuré le sujet, et ne laisse la figure que dans
    l'aspect.
- **Paragraphe complété.** GUIDE_ANNOTATION § 4.3 (« X ~ Y ») et § 4.9 (mot de rubrique : `theme`, sujets X ;
  générique qui reprend X) ; R-19.
- **Motif.**
  - Le 4.9 écrit un mot de rubrique par un `theme` dont X est le sujet, et le 4.3 écrit « X ~ Y » avec pour sujets ce
    qui précède le « ~ ». Quand le mot de rubrique précède le « ~ », les deux textes se contredisent.
  - Le gabarit est celui du parent et des sœurs (« specific aspects ~ male saint »). Les sœurs et les enfants sont des
    images de la figure elle-même (« St. Homobonus as patron of tailors », « … - male saint ~ confirmation of Order »).
  - R-19 retient déjà la figure pour sujet et le mot de rubrique pour aspect, quand ils sont reliés par « of ».
- **Date et unité d'origine.** 15/12/2026 ; 11H(HOMOBONUS)13 (fr), feuille 8166caf9.
- **Unités où elle est appliquée.** 11H(HOMOBONUS)13 (fr).
- **État.** `proposee`.
