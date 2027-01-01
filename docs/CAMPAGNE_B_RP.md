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

## 7. Amendement v3 (orchestrateur, 25/12, après la revue indépendante de la PR 132)

La revue a relevé deux défauts, que l'orchestrateur a reproduits de bout en bout avec les moteurs de main et de la PR :

- B1 : la clé gardée « X'S R » n'est lisible par aucun texte, car le lecteur ne joint en un nom que les clés du lexique
  des noms joints. « Noah's sons. » ne trouve plus 11I62(NOAH'S SONS) (76 notations).
- B2 : « Les martyrs du Maroc. » ne trouve plus 11H(MARTYRS OF MAROC), faute de clé française.

L'hypothèse du § 1, « la liste garde une clé qui contient R », supposait cette clé lisible. Elle ne l'était pas. La v3
la rend lisible, sans liste écrite à la main et sans traduction ajoutée.

- **R-P3, formes relationnelles tirées d'Iconclass.** Pour toute notation où R-P s'applique, on prend comme formes
  relationnelles de l'individu le nom entre parenthèses (Kn) et les **mots clés en et fr de la notation** qui ont la forme
  « X'S R », « R OF X », « R DE X » ou « R D'X », ou la contraction « R DU X » / « R DES X ». Ces mots clés doivent porter
  la même relation (tête R, ou sa traduction au sens du § 6) et le même possesseur (X, une forme de X au sens de D-a, ou
  sa variante entre parenthèses au sens du § 6). On applique la convention d'inversion d'Iconclass : un article final
  entre parenthèses, comme « fils de Noé (les) », est l'article initial « les fils de Noé ». L'article ne fait pas partie
  de la clé. Les notations descendantes reçoivent ces formes comme elles reçoivent Kn aujourd'hui.
- **Alternance du génitif anglais.** « X'S R » et « R OF X » sont la même construction de l'anglais. L'une des deux étant
  attestée en anglais, l'autre est ajoutée à la liste anglaise. Ce n'est pas une traduction mais une équivalence de la
  grammaire anglaise. Aucune alternance n'est ajoutée en français, où seule la forme « R de X » existe. Aucune forme d'une
  langue n'est ajoutée à l'autre.
- **Listes.** Chaque forme entre dans la liste de sa langue. Kn reste dans les deux. On n'ajoute jamais une clé faite
  de X seul.
- **Lexique des noms joints.** Ces formes entrent dans `noms_joints_index` comme une source de plus, construite depuis
  Iconclass seul (même empreinte de base). Le lecteur joint une suite de mots du texte qui forme une clé du lexique, y
  compris par le génitif « 's » ou « ' » et quand la tête est un nom commun. La désignation obtenue reste l'hypothèse
  `designation_supposee`, et le code reste `conditionnel`, jamais certifié (D1c § 10).
- **Invariants modifiés.**
  - I-P1' : aucune clé n'est ajoutée sauf les formes de R-P3 ; aucune liste n'est vidée ; Kn est gardé.
  - I-P4' : le noyau n'est pas touché. La lecture ne change que par le lexique et par le génitif comme jonction de
    clés du lexique.
  - I-P5 (nouveau) : toute liste changée par R-P contient au moins une clé que le lecteur peut produire depuis un texte
    qui la cite. Cela se vérifie de bout en bout, en passant par le texte et pas seulement par les listes.
- **Compte demandé avant l'intégration.** Pour chacune des notations changées par R-P, on mesure sur main et sur la tête
  si la notation est trouvée par des sondes produites par une règle, et non écrites à la main : le mot clé en, le mot clé
  fr, l'alternant anglais avec article (« the sons of Noah »), et le mot clé fr avec son article (« la femme de Dion »).
  Ce qui reste perdu est listé, et devient la limite déclarée de la v3.
- **Hors de la v3.** Une désignation relationnelle générale (une entité de tête R, reliée à X par un génitif ou un
  complément, désigne R-de-X même sans forme dans Iconclass) fait l'objet d'une courte spécification séparée
  (`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`), sans implémentation.

### 7.1 Décisions de lecture (orchestrateur, 25/12, après l'implémentation et les tests d'après la v3)

- **Même possesseur.** Le possesseur d'une forme est X, une forme de X au sens de D-a, sa variante entre parenthèses
  (§ 6), ou **le complément de la même relation dans le libellé de l'autre langue de la même notation**, de rang égal
  (D-c, déjà au § 1 : « fils de Filippe » / « Filippo's son »). « Fils de Noé » est donc admis pour NOAH'S SONS. La
  correspondance vient du libellé d'Iconclass de la même notation, sans traduction ajoutée. Conséquence déclarée : une
  traduction fautive d'Iconclass passe telle quelle (« filles de Protée » pour PROETUS' DAUGHTERS). Le code reste
  conditionnel.
- **Formes partagées par les notations du même nom.** Les notations qui portent le même nom entre parenthèses (la
  racine et ses descendantes) désignent le même individu. Une forme attestée par un mot clé de l'une d'elles vaut pour
  toutes. Cela couvre la racine 95B(ORION'S DAUGHTERS), qui n'a pas le mot clé « filles d'Orion » que portent ses
  descendantes.
- **Jonction additive.** Le nom joint s'ajoute à la lecture : le possesseur reste un référent nommé du texte (« Noah's
  sons building the ark » garde Noah). La jonction ne s'applique qu'aux textes, jamais aux libellés.
- **Étendue.** Les formes valent pour toute notation où R-P s'applique, œuvres littéraires comprises. Un nom « Auteur,
  Titre » ne reçoit pas d'alternant.
- **Même relation et titres.** La même relation se juge, comme au § 6, par WordNet/WOLF. « Chastelaine de Vergi » pour
  LADY OF VERGI et « Fiancée d'Abydos » pour BRIDE OF ABYDOS ne sont donc pas ajoutés : c'est un gain manqué, pas un
  recul. L'alternant du génitif vaut aussi pour un titre d'œuvre (« ABYDOS' BRIDE »), comme construction de l'anglais.
- **Limites déclarées.** Une forme non contiguë (« Noah's three sons ») n'est pas jointe. Un titre sans article, si
  l'analyseur ne l'étiquette pas comme nom (« Bride of Abydos »), non plus. Les deux relèvent de la désignation
  relationnelle générale.
- **Tests de la v2.** Les tests de `test_rp_spec.pl` qui exigent « aucune clé ajoutée » datent de la v2. Leur auteur les
  met à jour selon I-P1' : seules les formes de R-P3 sont ajoutées. C'est la spécification qui a changé, pas les sorties
  du moteur.

### 7.2 Le nom joint ne coupe pas un nom plus long (orchestrateur, 26/12, après la contre-revue)

La contre-revue a montré que la jonction du § 7 joint « the son of Filippo » dans « the son of Filippo Lippi », et
« the sons of Noah » dans « the sons of Noah Webster ». Le possesseur du texte (Filippo Lippi) n'est alors pas X (Filippo).
Ce sont des faux que main n'avait pas, même s'ils restent conditionnels.

- **Règle (principe général de la lecture des noms propres).** Un nom propre du texte se lit en entier. La jonction d'une
  forme relationnelle n'a lieu que si le possesseur du texte est un nom propre **complet**, c'est-à-dire si le nom ne se
  poursuit ni après la suite jointe (mot suivant en relation `flat` ou `compound` avec le possesseur, ou nom propre
  contigu), ni avant elle dans le cas « X'S R » (mot précédent en relation `flat` ou `compound` avec X). Pour la forme
  jointe, X compte ici tel qu'il est écrit dans la forme. Aucune liste de noms n'intervient.
- **Invariant I-P6 (nouveau).** Aucune désignation par un nom relationnel quand le nom du possesseur dans le texte est
  plus long que X. Cela se teste de bout en bout : « the son of Filippo Lippi », « the sons of Noah Webster », « la
  femme de Dion Cassius », « the daughters of Orion Smith » ne désignent pas la notation relationnelle.
- **Pertes déclarées, qui relèvent de la désignation relationnelle générale** (elles étaient trouvées sur main par le
  seul X, donc par le mauvais chemin ; en anglais seulement, car main ne lisait pas « Noé ») : le singulier « Ham, son of Noah » ou « Noah's son Ham » pour NOAH'S SONS, la
  forme mixte « les fils de Noah », et la forme non contiguë « Noah's three sons ». La v3 garde aussi une ambiguïté
  déclarée : « les filles de Protée » désigne PROETUS' DAUGHTERS, d'après le libellé fr d'Iconclass (Protée est aussi le
  dieu marin).
- **Hors du lot.** La jonction R-J de D1c (noms à particule) pourrait avoir le même défaut : c'est noté, et ce n'est pas
  traité ici.

### 7.3 Où finit le nom du possesseur (orchestrateur, 26/12, après l'implémentation de la v3.2)

La v3.2 jugeait la fin du nom sur les étiquettes `flat` et `compound` de l'analyseur. Cela refuse « King Dion's wife »,
où le titre est étiqueté `compound`, et « The sons of Noah building the ark », où l'analyseur se trompe. Cela laisse
passer « Filippe de Champaigne », où le nom continue par une particule. La v3.3 juge la fin du nom par les mots, avec
le critère du § 6.

- **Le nom continue** si le mot voisin (après la suite jointe, ou avant X pour « X'S R ») est un **mot de nom propre**
  au sens du § 6 (ni classe fermée, ni titre, ni nom commun de WordNet), contigu ou relié par `flat`/`compound`. Il
  continue aussi s'il est suivi d'une **particule de nom joint suivie d'un mot de nom propre** (« Filippe de
  Champaigne »), comme dans R-J. Un titre ou un nom commun voisin (« King », « building ») ne prolonge pas le nom.
- **Nom propre contigu** : ne compte que du côté de X. Les mots qui suivent R dans « Noah's sons Shem, Ham and
  Japheth » sont une apposition, qui ne prolonge pas X.
- **Limite déclarée** : un nom écrit en minuscules (« noah webster ») ne se reconnaît pas comme nom propre. Les textes de
  catalogue écrivent les noms propres avec une majuscule.

### 7.4 La majuscule prolonge le nom (orchestrateur, 26/12, après l'implémentation de la v3.3)

À la lettre du § 7.3, « The daughters of Orion Smith » désigne la notation, parce que « smith » est un nom commun de
WordNet. Or l'écriture tranche : un mot à majuscule initiale, de classe ouverte, qui n'est pas en tête de phrase, est
employé comme nom propre.

- **Règle.** Du côté de X, un mot voisin à majuscule initiale, de classe ouverte, hors tête de phrase et hors titre (les
  titres du § 6), prolonge le nom même s'il est aussi un nom commun de WordNet (« Orion Smith », « Maroc City »).
- **Limite déclarée.** « The wife of Dion of Syracuse » n'est plus désignée, car l'épithète de lieu prolonge le nom par
  la particule. L'épithète relève de la désignation relationnelle générale
  (`docs/CAMPAGNE_B_DESIGNATION_RELATIONNELLE.md`).

### 7.5 Le nombre de la tête et le partitif (orchestrateur, 1er janvier, après la revue de la reprise de main)

« Fils » a la même graphie aux deux nombres. La jonction donnait donc NOAH'S SONS, sous hypothèse, pour « un fils de Noé »,
« Sem, fils de Noé » et « l'un des fils de Noé », ce que main ne faisait pas. Or une partie ne désigne pas le groupe (D-R5 de la
désignation relationnelle), et la propriétaire l'a confirmé le 31/12 (§ 17.1).

- **Règle (principe général : un nom pluriel dénote un groupe ; ni un membre ni une partie ne portent ce nom).** Quand la forme jointe
  vient d'une notation dont le nom est au **pluriel**, la jonction n'a pas lieu si la tête, dans le texte, est au **singulier** ou
  prise dans un **partitif**. La règle vaut dans les deux langues, sur les deux constructions (« R of X », « X's R »).
- **Nombre de la notation.** C'est celui de la tête de R dans le nom de la notation (Kn), comme en P-5. Le lexique
  (`noms_joints_index.pl`) l'écrit à côté des formes, par un fait de plus ; `nom_relationnel/1` ne change pas. Une forme qui vient à la fois
  d'une notation au singulier et d'une notation au pluriel, ou d'un nom dont le nombre n'est pas décidable, n'est pas soumise à la règle.
  Ces formes sont comptées et déclarées.
- **Nombre de la tête dans le texte**, par le premier indice qui décide :
  1. un déterminant qui porte un nombre (« un », « le », « ce » ; « les », « des », « ces ») ;
  2. sans un tel déterminant, et si la graphie de la tête est la même aux deux nombres : l'apposition à un nom singulier non
     coordonné, propre (« Sem, fils de Noé ») ou commun (« Un jeune homme, fils de Noé », « Le patriarche Sem, fils de Noé »), est
     un singulier ; à des noms propres coordonnés (« Sem et Cham, fils de Noé »), ou à un nom commun pluriel, un pluriel. Le
     nombre d'un nom commun se lit par les indices 1, 3 et 4 ; s'il est indécidable, ou si ce nom commun est coordonné, l'apposition ne décide pas.
     L'apposition ne dit le nombre que si elle identifie deux personnes : un nom commun qui n'est pas un nom de personne au sens de
     P-6 (« Fils de Noé (détail) ») ne décide pas, ni un nom séparé de la tête par un deux-points (« Dessin : fils de Noé »). Pour une graphie
     invariable sans déterminant ni apposition (« Fils de Noé. »), l'analyseur ne fait que deviner, et son trait ne décide pas ;
  3. si la graphie distingue les deux nombres (« son », « sons »), la **forme écrite** : une forme différente d'un mot dont elle est
     le pluriel, selon la morphologie du noyau et sans égard à la casse, est un pluriel (« Orion's Daughters », « THE SONS OF
     NOAH »), même si l'analyseur y lit un nom propre au singulier. Cet indice ne vaut que dans la langue dont le noyau a la
     morphologie, l'anglais : chercher « filles » dans un dictionnaire anglais ne dirait rien du français ;
  4. pour cette même graphie, si l'indice 3 ne décide pas (toujours, en français), le trait `Number` ;
  5. sinon, le nombre est indécidable.
- **Partitif.** Celui de P-5 (`quantification(_, partitif)`) : « l'un des fils de Noé », « one of Noah's sons », « two of the sons of Noah ». Le
  partitif l'emporte sur un pluriel. Un seul code dit ce qu'est un partitif, pour la branche et pour la jonction.
- **Indécidable : rien ne change**, la jonction a lieu sous hypothèse. C'est une limite déclarée.
- **Graphie invariable.** En français, une tête dont la forme est égale au lemme et finit par « s », « x » ou « z », et dont ce lemme est un nom
  connu de WOLF (« fils »). Pour « Martyrs » ou « Poèmes » à majuscule, l'analyseur donne souvent la forme comme lemme : ce n'est pas un
  nom connu, la graphie n'est donc pas invariable. L'anglais n'en a pas
  parmi les noms relationnels. Deux déterminants en désaccord ne donnent aucun indice.
- **La même lecture pour la branche.** `nombre_grammatical` suit la forme écrite (indice 3) quand elle décide, et le trait `Number` sinon.
  Si le déterminant ou l'apposition (indices 1 et 2) contredit cette valeur (« le fils » lu `Plur`), le fait est absent et le nombre est inconnu (P-5). Sans cela, la
  branche pourrait désigner le groupe là où la jonction s'abstient, ou l'inverse.
- **Portée.** La règle ne fait qu'empêcher l'assertion de nom relationnel, et retirer ou corriger le fait `nombre_grammatical`. Aucun
  autre fait ne change, et aucune liste de noms n'intervient. L'identifiant de l'assertion de nom restante peut changer, donc aussi
  l'empreinte du graphe.
- **Invariant I-P7 (nouveau).** Pour une notation relationnelle au pluriel, un texte dont la seule mention est au singulier **selon les
  indices 1 à 4**, ou dans un partitif au sens de P-5, ne la désigne ni par la jonction ni par la branche.
- **Limites déclarées.**
  - La coordination des possesseurs (« les fils de Noé et de Lot ») désigne encore par la jonction. En anglais, main le faisait
    déjà ; en français, c'est un faux de plus que main.
  - Un numéral sans déterminant (« two sons of Noah », « deux fils de Noé ») ne décide pas : il reste un pluriel.
  - Le cas inverse (notation au singulier, tête au pluriel : « les fils de Filippo ») n'est pas traité.
  - Sans déterminant ni apposition, « fils de Noé » reste joint même s'il s'agit d'un seul fils (« Sem est fils de Noé »).
  - Un partitif dont la tête est un nom (« L'aîné des fils de Noé », « The eldest of Noah's sons », « Half of the sons of Noah ») n'est
    pas un partitif de P-5 : le groupe reste proposé.
  - À l'inverse, le tout pris pour une partie (« All of Noah's sons », « Both of Noah's sons ») est un partitif de P-5 : le groupe n'est
    plus proposé, alors que main le proposait.
  - En français, un pluriel que l'analyseur lit au singulier (« FILLES DE X », lemme « fille ») n'est pas joint.
  - En tête de phrase, un nom commun pluriel (« Hommes, fils de Noé ») garde sa forme comme lemme à la lecture : P-6 n'y reconnaît pas une
    personne, et l'apposition ne décide pas. Le groupe reste proposé, comme pour un pluriel ; seul `nombre_grammatical` peut rester celui
    du trait.
  - L'apposition suit l'analyseur : rattachée à un nom de chose (« Statue de Cham, fils de Noé », rattachée à « Statue »), elle ne décide
    pas, et le groupe reste proposé.

*Amendé le 1er janvier, après la contre-revue (J1, J2) : l'indice 3 (la forme écrite), l'apposition à un nom commun, la borne de I-P7 et
les quatre dernières limites. Précisé le même jour, après les 932 sondes : sans la condition sur WOLF ni celle sur
les noms de personne, 27 codes de groupes (« Martyrs de Gorkum (détail) », « Dessin : Martyrs du Maroc », « Poèmes d'Ossian ») n'étaient
plus proposés.*

## 8. Changements de statut après la fusion de l'héritage des noms (orchestrateur, 28/12, I-P3)

Après la fusion de la PR 158, ce sont les deux seuls changements de statut de l'index par rapport à main. Ils ont été relevés par
l'auteur de tests indépendant qui a jugé `test_heritage_noms.pl` :

| Ligne | main | Branche | Justification |
|---|---|---|---|
| 98C(DION'S WIFE)6, fr | compilee | partielle | « Dion » quitte la liste de l'ancêtre (R-P § 1) ; l'héritage ajoute une personne liée à rien, qui double « femme » |
| 98C(HASDRUBAL'S WIFE)6, fr | compilee | partielle | même cause, avec « Hasdrubal » |

Les deux changements sont acceptés. Aucune requête ne s'affaiblit : le passage à `partielle` retire une compilation
complète, il n'ouvre rien. Une autre voie aurait rattaché l'héritage d'un ancêtre relationnel à la variable de la tête
(« femme »). C'est une décision conceptuelle sur l'héritage, qui sort du lot ; elle n'est pas prise ici.

**Recompté le 1er janvier, base entière, libellés lus par Stanza** (branche à 6396c40f contre `base_ref_3112t`, même contenu d'index que
main 90faab63) : 81 394 lignes des deux côtés, 393 lignes différentes, dont 386 à branche relationnelle. Les deux lignes du tableau
sont les seules dont le statut change. Aucun statut ne remonte. Recompté de même à 012abad4 (avec les PR 180
et 184) contre une base construite par main f655d5ac, avec et sans le registre des défauts : mêmes 393 lignes différentes, 386 à branche,
et les deux mêmes changements de statut.
