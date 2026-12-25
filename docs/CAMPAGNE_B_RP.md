# Campagne B : R-P, le possesseur d'un nom relationnel ne nomme pas l'individu (spécification v1, orchestrateur, 25/12)

## 0. Motif

Analyse des 160 faux de l'étape 0 (PR 127, cause « désignation », 3 cas) : « L'apôtre Philippe… » donne
`82A(FILIPPO'S SON)`, dont la liste de noms est `['FILIPPE','FILIPPO','FILIPPO''S SON','PHILIPPE']`. Le nom de la
notation est **relationnel** : l'individu est le fils de Filippo, pas Filippo. Même défaut : `98C(DION'S WIFE)`
`['DION','DION''S WIFE']`, `98C(HASDRUBAL'S WIFE)`, `11I62(NOAH'S SONS)`, `95B(ORION'S DAUGHTERS)`
`['ORION','ORION''S DAUGHTERS','PASIPHAE']`.

Cause : D2 (#78, `docs/CAMPAGNE_B_LOT1.md`) retire le complément d'un nom de relation **du libellé** (R-C), mais ses
protections (règle 2 « mot du nom de la notation », D-a « forme du nom », D-c, D-d) prennent les mots du nom de la
notation Kn comme mots de l'individu. Quand Kn est lui-même relationnel, le possesseur X est un mot de Kn qui ne nomme
pas l'individu : les protections le gardent à tort.

## 1. Règle R-P (principe général, sans liste de notations)

Pour une notation N de type `individu` ou `recit`, de nom Kn (nom entre parenthèses, clé v1) :
- **Kn est relationnel** s'il a la forme « X'S R » (génitif saxon, `'S` ou `S'`) ou « R OF X » / « R DE X » / « R D'X »
  (dans le nom entre parenthèses), où X est une suite de mots de nom propre (au moins un mot) et R une suite non vide de
  mots dont la **tête est un nom commun** (lemme nom de WordNet, en minuscules, qui n'est pas lui-même la clé d'un
  individu de la base : SON, SONS, WIFE, DAUGHTERS, MOTHER, FATHER, BROTHER, SISTER, WIDOW, CHILDREN, HEAD…). Aucune
  liste de noms de relation n'est écrite : le critère est « tête nom commun ».
- Alors **X est le possesseur** et n'est pas un mot de Kn pour les protections de D2 (règle 2, D-a, D-c ; D-d est inchangé, § 6) ni pour
  `meme_personne/2` et `noms_de_la_personne/3`.
- **Retrait** : toute clé K de la liste (les deux langues) qui est X, une forme de X au sens de D-a (préfixe commun), ou
  le complément de relation de rang égal dans l'autre langue (D-c : « fils de Filippe » / « Filippo's son »), est retirée,
  **si et seulement si** la liste garde au moins une clé qui contient R ou sa traduction (en pratique Kn). Retrait pur :
  aucune clé n'est ajoutée.
- Une clé qui nomme une **autre personne** que X (PASIPHAE pour ORION'S DAUGHTERS) n'est pas touchée par R-P (elle
  relève de R-C/R-K comme avant).

## 2. Noms propres qui contiennent vraiment un possessif

R-P ne s'applique pas quand la tête de R n'est pas un nom commun (« X'S » suivi d'un nom propre) ni quand Kn n'est pas
de type individu/récit. L'implémenteur produit l'**inventaire complet** des notations dont Kn contient `'S`, `S'`,
` OF `, ` DE `, ` D'` (deux langues, tous types), avec la décision R-P (appliquée ou non, et pourquoi) ; l'orchestrateur
le relit avant intégration. Toute notation où R-P retirerait la seule clé propre d'un individu légitime est une escalade.

## 3. Invariants

- I-P1 : retrait pur (aucune clé ajoutée, aucune liste vidée, Kn toujours gardé).
- I-P2 : seules les listes des notations à Kn relationnel changent.
- I-P3 : aucune requête ne s'affaiblit (critères de D2) ; tout changement de statut est listé et justifié.
- I-P4 : reconnaître un nom n'identifie pas l'individu (D1c § 10) : R-P ne touche ni la lecture des textes ni le noyau.

## 4. Exemples (tests d'après la spécification)

| notation | liste avant | liste attendue |
|---|---|---|
| 82A(FILIPPO'S SON) | FILIPPE, FILIPPO, FILIPPO'S SON, PHILIPPE | FILIPPO'S SON (et toute clé qui contient « SON »/« FILS ») |
| 98C(DION'S WIFE) | DION, DION'S WIFE | DION'S WIFE |
| 11I62(NOAH'S SONS) | NOAH, NOAH'S SONS | NOAH'S SONS |
| 95B(ORION'S DAUGHTERS) | ORION, ORION'S DAUGHTERS, PASIPHAE | ORION'S DAUGHTERS, PASIPHAE (PASIPHAE hors R-P) |
| notation fictive « 11H(JOHN OF GOD) » | JOHN OF GOD, … | inchangée (GOD n'est pas un nom commun tête de R ; « R OF X » exige R nom commun en tête : JOHN est un nom propre) |

## 5. Mesure

Index avant/après sur la base de référence de main ; la mesure de l'effet sur des textes de développement qui n'ont pas
servi au diagnostic est faite par le fil du banc comparatif avant intégration.

## 6. Amendement v2 (orchestrateur, 25/12, après l'implémentation f7dbee71 et les tests d'après la v1)

- **X, mots de nom propre** : ni mot d'une classe fermée (article, préposition, titre « ST. »), ni nom commun de WordNet
  (lecture de l'implémentation, retenue). Un article ou un titre n'entre pas dans X. Une notation « Auteur, Titre »
  (virgule) : la relation se lit dans le segment qui la porte (`AEDON, WIFE OF ZETHUS` : segment « WIFE OF ZETHUS »).
- **Complément retiré du libellé : même relation seulement.** Dans un libellé (deux langues), seul le complément d'un nom
  de relation dont la tête est R **ou sa traduction** (même synset WordNet/WOLF : SON ↔ FILS, WIFE ↔ FEMME/ÉPOUSE) est
  traité comme X (ou sa traduction). Le complément d'une autre relation (« the friend of Andrea ») n'est pas X : il
  relève de R-C comme avant, avec ses protections. Le rang (D-c) ne sert qu'entre compléments de la même relation ; le
  génitif « Filippo's son » et « le fils de Filippe » sont de même rang.
- **Variante entre parenthèses** : par la convention typographique d'Iconclass, une variante entre parenthèses est la
  variante du mot qui la précède : « fils de Filippe (Philippe) » → PHILIPPE est une variante de X, retirée ;
  « la femme de Dion (Arete) » → ARETE serait lue comme variante de Dion (aucun cas dans la base : limite déclarée,
  contrôlée sur la base à chaque reconstruction).
- **Clé qui contient R** : une clé qui contient R ou sa traduction (« FILIPPO FILS ») est un nom relationnel et n'est
  jamais retirée par R-P.
- **D-d et X : retiré (25/12).** Ce point contredisait I-P1 (retrait pur) : en gardant une autre personne que R-K
  retirait avant, il ajoutait une clé. R-K s'applique comme avant le lot ; aucun cas dans la base.
- **Limite déclarée : rappel.** Une notation relationnelle n'a plus que le nom « X'S R » : un texte qui dit « la femme de
  Dion » ne la désigne plus par « Dion ». La représentation fidèle est relationnelle (individu p tel que wife(p) et p
  relié à un individu nommé Dion) ; elle relève de la compilation des rôles et sera proposée au fil qui les attribue.
  R-P choisit la précision : un nom qui désigne le parent ne désigne pas l'enfant.
