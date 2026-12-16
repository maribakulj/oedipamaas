# Les modalités et options des libellés Iconclass, et la compilation séparée de la condition nécessaire (étude préalable à F-5 option (a))

Rôle : chercheur. Date : 15/12/2026. Étude seulement : aucune implémentation, aucune modification du dépôt ni de la base.
Décision visée : F-5 option (a) de la propriétaire (15/12) : « préserver la distinction entre les caractéristiques obligatoires,
facultatives et alternatives… signaler explicitement la limite de compilation… corriger CE22 par une règle générale, et mesurer
son effet ».

Tout se rejoue par `./rejouer.sh` (≈ 2 min ; sortie identique octet pour octet à la première exécution, vérifiée par `cmp`).

## 0. Résumé (chiffres clés)

Convention : « ligne » = un libellé (notation, langue) ; l'index compte 81 394 lignes (81 390 clés : 4 doublons fr).

1. **Inventaire** (corpus des 5 fichiers `txt` ; 40 712 lignes en, 40 693 fr). Marqueurs de **fréquence ou typicité** : 326 lignes en,
   297 fr ; de **possibilité, vraisemblance, modal** : 188 en, 279 fr ; d'**option explicite** (`with or without`, `or not`, `ou non`…) : 8 en,
   6 fr ; **union des trois** : 511 lignes en (330 hors parenthèse, 193 entre parenthèses, 12 les deux), 558 fr. Les **alternatives** (`or`, `ou`,
   `and/or`, `either`, `soit`…) touchent 3 098 lignes en et 2 511 fr. La liste « possible attributes » touche 5 101 lignes en, 5 099 fr (toutes de la
   division 1). Aucune occurrence de `rarely`, `seldom`, `normally`, `typically`, `commonly`, `quelquefois`, `rarement`, `normalement`…
2. **Portée.** Aucune règle de surface ne détermine la portée dans tous les cas. Elle est déterminable par les seuls délimiteurs de la
   grammaire des libellés pour 412 occurrences en / 441 fr (F, H, O ; dont 202 / 231 entre parenthèses), indéterminée pour 133 en / 231 fr
   (virgule suivante, ou sujet à gauche). Alternatives libres d'une scène : conjoints d'un seul mot (déterminable) dans 211 cas sur 550 en (38 %), 204 sur 491 fr.
3. **État actuel.** Les mots de fréquence (`sometimes`, `usually`, `often`, `parfois`, `souvent`, `généralement`, `éventuellement`) ne sont reconnus par
   aucune règle du moteur : leur contenu entre dans la suffisante **et** dans la nécessaire. Seuls `possibly`, `perhaps`, `maybe`, `peut-être`, `may`,
   `pouvoir` sont détectés (par dépendances) et rendent la ligne `non_prise_en_charge` ; la détection manque de 13 % (`maybe`) à 58 % (`possibly`) des
   lignes hors parenthèse. Les alternatives `(or X)` et `A or B` ne sont jamais des disjonctions dans la nécessaire d'une scène.
4. **Règle proposée** (§ 5) : la nécessaire retire (ou rend disjonctif) ce qui n'est donné que sous un marqueur, par région de portée ;
   la suffisante n'est pas touchée ; toute portée non déterminée par les délimiteurs reçoit la région **haute** et une limite nommée.
   **Effet estimé** (bornes basse–haute, § 5.3) : nécessaire modifiée pour **574–836 lignes en et 587–818 lignes fr** ; **suffisante modifiée : 0**
   (par construction) ; **limites déclarées : 604 en, 594 fr** ; nécessaire vidée par un marqueur de fréquence ou de possibilité : 3–40 en, 5–43 fr.
   Sur les seules lignes `compilee` : 13 en (bornes 13–13) et 6–8 fr.
5. **CE22 corrigé** par cette règle (§ 5.4), sans limite déclarée : la nécessaire de 11F42122 devient `type(throne) ∧ nom(SOLOMON)` en anglais
   (plus de `type(virtue)`, plus de `nom(MADONNA)`) ; deux défauts distincts : « sometimes surrounded by virtues » et « (or Mary alone) ».
6. **Cas indéterminables** (§ 6) : portée entre deux virgules (`Mary, usually reading, is visited…`), alternative de syntagmes, modal de capacité
   (`could not be moved`), modalité sous négation (`not usually`), 13+14 lignes à parenthèse modale seule, `etc.` devenu atome (164 lignes en).

## 1. Méthode, sources, limites

**Sources lues** (lecture seule) : `/home/user/donnees/ressources/iconclass/` (CC0 1.0, commit `0595358b…` du dépôt `iconclass/data`, 28/11/2026 ;
`txt/{en,fr}/*`, y compris `keys` et `shakespeare` comptés à part ; ni `kw` ni `notations.txt` n'ont servi) ; l'index
`/home/user/donnees/base/requetes_index.pl` (SHA-256 `622db5f7c448d03749d0cf7ffb0e30c95537a38e6e90ad901de2a919d86e3c2b`, 81 394 lignes, K non chargée) ;
`oedipamaas/socle/{requetes_iconclass,libelles_iconclass,libelles,interpretation,definitions}.pl` ; `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`
(branche `claude/compilation-fidelite`) ; `fondements/{TYPOLOGIE,REVISION_FONDEMENTS,PROTOCOLE_BANC}.md` du dossier d'études (CE22, A7, S3).
Aucun banc interdit n'a été ouvert.

**Ce que dit la source / ce que j'en conclus / ce qui reste incertain.** Le champ `Nec` de l'index (5e argument) est la condition nécessaire actuelle :
`necessaire/2` (`requetes_iconclass.pl` l. 242) garde les seuls atomes `type`, `nom`, `genre` (à défaut `evenement`) de la suffisante. Conclusion :
tout ce que la suffisante exige en types et noms est exigé aussi par la nécessaire. L'aide en ligne d'Iconclass (<https://iconclass.org/help/basics>,
ouverte le 15/12) explique les parenthèses des **notations** (noms, clés) et dit expressément ne pas expliquer celles des **définitions** : le statut des parenthèses
des libellés est donc **non documenté** par la source (voir A-9).

**Méthode de mesure** (`scripts/`) :
1. `01_inventaire.py` : expressions régulières par langue (`marqueurs.py`, table unique), profondeur de parenthèses, séparateur « ` - ` » (parties), comptes par division (premier chiffre).
2. `02_portee.py`, `04_typologie.py`, `05_alternatives.py` : configuration de chaque occurrence par délimiteurs de la grammaire des libellés (parenthèses, « ; », « : », « ~ », « , »), mot précédent et suivant (listes fermées). **Aucun étiqueteur morpho-syntaxique.**
3. `03_etat_effet.py` + `estimateur.py` : reconstitue le texte lu (parenthèses classées comme `libelles_iconclass:classer/3`), puis rapproche les **racines** des mots des atomes de la nécessaire de celles du texte lu. Un atome est « retiré » si tous ses mots (une variante de nom suffit) sont dans la région facultative et aucun dans le reste du texte lu. **Bornes** : *basse* = portée la plus étroite plausible (jusqu'à la prochaine virgule) ; *haute* = toute la proposition, étendue à gauche jusqu'au début de la proposition pour un verbe modal ou un adverbe placé après un sujet.
4. `06_synthese.py`, `07_marqueur_devenu_atome.py` : synthèses.

**Limites** (à lire avant d'utiliser les chiffres) :
- L'estimateur n'est **pas** le compilateur : il n'a pas la provenance variable→jeton. Un atome dont le mot figure à la fois sous marqueur et hors marqueur est gardé (borne basse) alors que le moteur pourrait le retirer pour l'occurrence facultative.
- La borne haute n'est pas une vraie borne haute pour les **listes** (`Ganymede, Hebe or others` : seuls `Hebe` et `others` sont rattachés, 92B181) ni pour les **coordinations de propositions** (`alights from his chariot or lifts Ariadne`, 92L12111 : `Ariadne` reste exigée).
- Les types de ligne `individu`, `recit`, `concept`, `rubrique`, `attribut` sont exclus de l'effet (leur nécessaire vient de la clé de notation, non du texte).
- Audit manuel de la borne basse (je suis l'auteur de l'estimateur, donc un audit non indépendant) : 30 lignes en tirées au hasard (graine 20261215) et 22 fr (graine 20261216) ; aucun faux positif d'attribution dans le premier échantillon, un cas fr juste pour une autre raison (94H32 : modal de capacité nié, § 3.3). Sous-estimations vues : 92B181, 92L12111, 92B1219 (sujet `Juno`). Pas de mesure de rappel de l'estimateur.
- Le **moteur d'analyse en dépendances** (UDPipe) n'a pas été interrogé (hors des sources autorisées) ; la règle du § 5 le met en option (A-1) mais son effet n'est pas mesuré ici.
- Une référence extérieure : l'aide Iconclass ci-dessus (ouverte). Les autres sources citées sont locales.

## 2. Inventaire des marqueurs

Familles (définies dans `scripts/marqueurs.py`) : **F** fréquence ou typicité ; **H** possibilité, vraisemblance, modal ; **O** option explicite ;
**A** alternative ; **X** exemplification ou saillance ; **D** degré ; **P** « possible attributes » ; **N** voisins non retenus (comptés, jamais traités comme facultatifs).
Fichiers : `resultats/inventaire/inventaire_marqueurs.tsv` (par marqueur, avec colonnes `div0` à `div9`, lignes hors parenthèse / entre parenthèses / partie propre), `inventaire_familles.tsv`.
Les chiffres sont des **lignes** (un libellé compté une fois). Les divisions : seules 1, 2, 3, 4, 5, 6, 7, 9 portent des marqueurs de F, H, O (aucun en 0 et 8).

| langue | marqueur | lignes | hors parenthèse | en parenthèse | par division (1 / 2 / 3 / 4 / 7 / 9) |
|---|---|---|---|---|---|
| en | sometimes | 150 | 66 | 85 | 93 / 8 / 0 / 0 / 40 / 9 |
| en | usually | 147 | 119 | 28 | 51 / 2 / 1 / 3 / 65 / 25 |
| en | often | 35 | 9 | 26 | 28 / 0 / 0 / 1 / 5 / 1 |
| en | generally, occasionally, mostly, frequently | 2, 2, 1, 1 | 2, 1, 0, 1 | 0, 1, 1, 0 | div. 3, 4, 7, 9 |
| en | possibly | 85 | 66 | 19 | 32 / 0 / 2 / 0 / 9 / 42 |
| en | may / might / could (hors « may be attached », hors le mois May) | 60 + 11 | 42 + 10 | 18 + 1 | 9 / 0 / 0 / 0 / 43 / 19 |
| en | perhaps, maybe | 23, 10 | 16, 8 | 7, 2 | 21 / 0 / 0 / 1 / 11 / 0 |
| en | with or without, at will, or not, not necessarily | 1, 1, 4, 2 | 1, 1, 0, 0 | 0, 0, 4, 2 | div. 7, 9, 3, 1 |
| fr | généralement | 146 | 116 | 30 | 51 / 2 / 2 / 1 / 63 / 27 |
| fr | parfois | 118 | 42 | 77 | 76 / 8 / 0 / 0 / 26 / 8 |
| fr | souvent | 40 | 13 | 27 | 28 / 2 / 0 / 3 / 6 / 1 |
| fr | habituellement, occasionnellement | 1, 1 | 1, 0 | 0, 1 | div. 1, 9 |
| fr | éventuellement | 78 | 54 | 24 | 46 / 0 / 0 / 1 / 7 / 24 |
| fr | peut-être | 12 | 6 | 6 | 3 / 0 / 2 / 0 / 4 / 3 |
| fr | il se peut | 103 | 76 | 27 | 29 / 0 / 0 / 0 / 46 / 28 |
| fr | peut / peuvent / pouvant (hors « on peut apposer ») | 161 | 130 | 31 | 30 / 2 / 0 / 2 / 65 / 59 |
| fr | supposé, présumé | 26 | 25 | 1 | 24 / 0 / 0 / 2 / 0 / 0 |
| fr | avec ou sans, ou non | 1, 5 | 1, 1 | 0, 4 | div. 7 / 3, 4 |

Union par famille et langue (lignes ; sans doublon entre marqueurs d'une même famille) : F en 326 / fr 297 ; H en 188 / fr 279 ; O 8 / 6 ; D 16 / 13 ; A 3 098 / 2 511 ;
X 1 477 / 1 452 ; P 5 101 / 5 099. **F ∪ H ∪ O : 511 en, 558 fr** (division 1 : 230 / 245 ; 7 : 157 / 157 ; 9 : 97 / 120 ; 2, 3, 4 : 8 à 14 chacune ; 5 et 6 : 1 à 2). Les fichiers `keys` et `shakespeare` (6 498 lignes, hors index) ont 528 lignes à marqueur de toute famille (hors N).
Les marqueurs de la famille N (non retenus, avec raison) : `also`, `aussi`, `également` (additif non modal : 128 en, 65 fr) ; `instead of` (substitution : 19 en) ; `so-called`, `dit` (métalinguistique) ; `even`, `même` (focalisation) ; `regularly` (« regularly curved line ») ; `accidentellement` (manière : 27 fr) ; `may be attached`, `on peut apposer` (gabarit de nom, 232 en / 229 fr). « other than » / « autres que » (9 en / 25 fr) est une **exclusion**, non traitée ici.

**Constats lexicaux.** (i) Les équivalents ne se correspondent pas un à un : la même notation a `usually` en anglais et `généralement` en français (11C2…), mais aussi `sometimes` ↔ `éventuellement` (11F232). `éventuellement` recouvre une possibilité et une fréquence. (ii) `soit` n'est une alternative que précédé d'une virgule ou d'une parenthèse (`soit … soit …`, 66 lignes) ; ailleurs c'est le subjonctif (94 lignes classées N). (iii) Marqueur en position de **prémodificateur** (`generally despised professions`, 46A154 ; `frequently used ornamental compositions`, 48A987) : ils déterminent un mot, non un syntagme.

## 3. Typologie de la portée

Principe commun : la grammaire des libellés fixe des **unités** (`libelles.pl` l. 1-12) : parties (« ` - ` »), propositions (« ` ; ` »), titre (« ` : ` »), contexte (« ` ~ ` »), parenthèse. Un marqueur ne passe jamais ces frontières. Dans une unité, trois
fonctions se distinguent (c'est la séparation que demande F-5) : **fréquence** (`sometimes`) et **option** (`with or without`) ne retirent rien à la définition (ni exigé ni exclu : facultatif) ; **alternative** (`or`) exige *l'un des* termes (obligatoire disjonctif).

Dans le compilateur actuel les parenthèses sont ôtées du texte lu **avant** l'analyse (`libelles_iconclass:pretraiter/3`). Un marqueur entre parenthèses n'entre donc ni dans la suffisante ni dans la nécessaire (la ligne est `partielle` par `parenthese_non_lue`). Seuls les marqueurs **hors parenthèse** produisent le défaut CE22.

### 3.1 Fréquence (F) et possibilité (H), options (O) : configurations (`resultats/typologie/typologie_FHO.tsv`)

« Déterminable » = la portée est donnée par les délimiteurs, sans analyse syntaxique : elle va du marqueur à la fin de la proposition (ou de la parenthèse).
Occurrences par configuration, partie propre (en / fr ; F, H et O réunies) :

| config. | forme | exemples réels (notation, libellé exact) | ce que deviennent obligatoire / facultatif / alternatif | déterminable |
|---|---|---|---|---|
| **P-INI** | parenthèse ouverte par le marqueur | 11F236 « 'Aehrenkleidmaria' (sometimes with Christ-child) » ; fr 11H(HUGH) « Hugues, évêque de Grenoble (souvent en habit de Chartreux) » | tout le contenu de la parenthèse est facultatif ; déjà hors du texte lu | oui : 165 / 169 |
| **P-INT** | marqueur à l'intérieur d'une parenthèse | 11D351 « Christ suffering (with crown of thorns, head usually turned sidewards) » ; 11F42 « (Mary sometimes represented half-length) » | seule la suite du marqueur est facultative ; le reste de la parenthèse est « non lu » | oui : 37 / 62 |
| **L-DEB** | marqueur en tête de proposition (après « ; », « : » ou début) | 73D631 « the centurion confessing his belief in Christ; sometimes the soldiers do the same » ; 11H(ADRIAN)62 « …; usually his wife Natalia present » ; 73D324 | toute la proposition est facultative (c'est un « indice visuel » : `libelles:indice_visuel/2`) | oui : 78 / 29 |
| **L-VIRG-fin** | après une virgule, aucune autre virgule jusqu'à la fin de proposition | 11F42122 « …Solomon, sometimes surrounded by virtues » ; fr 73A14 « naissance de Jean Baptiste, parfois en présence de Marie » ; 11H(AUGUSTINE)32 « St. Augustine baptized by St. Ambrose of Milan; usually his mother Monica present » | le syntagme qui suit est facultatif ; ce qui précède reste exigé | oui : 93 / 68 |
| **L-VIRG-virg** | après une virgule, une autre virgule suit | 73A52 « the Annunciation: Mary, usually reading, is visited by the angel » ; 96A3431 « Mithra(s), usually standing in a cave, stabs a bull with a dagger » ; 11C231 « …enthroned, usually with crown or tiara, and with sceptre and/or globe » | **deux lectures** : incise entre virgules (`usually reading` seul facultatif ; `is visited by the angel` exigé) ou queue de liste (tout le reste facultatif) | **non** : 39 / 53 |
| **L-COP, L-REL** | après un auxiliaire ou un relatif | 71C11911 « Sarah brings Hagar to Abraham, who is usually shown lying in bed » ; 73D423 « Christ meets Mary, who sometimes swoons » | le prédicat est facultatif, le sujet exigé | oui sans virgule suivante : 27 / 30 ; non sinon : 2 / 4 |
| **L-COORD** | après `and`, `or`, `et`, `ou` | 11H(AMBROSE)12 « …with book, pen and sometimes a dove (divine inspiration) » ; 11U1 « often surrounded by elders and sometimes accompanied by Mary and John the Baptist » | l'élément ajouté est facultatif, non les précédents | oui sans virgule suivante : 12 / 7 ; non sinon (liste) : 26 / 4 |
| **L-SUJ** | adverbe ou verbe modal après un mot de la proposition (sujet) | 71A81 « Abel offers a lamb, Cain usually a sheaf of corn » ; 92B1213 « …approaches the sleeping Antiope; the eagle may be standing nearby » ; 11HH(FELICITY)68 « Felicity may be shown comforting them » | le **sujet** est-il dans la portée ? Pour `may be` (une proposition entière), oui : il n'est introduit que là (`Juno` en 92B1219). Pour un adverbe (`Ruth usually bowing down`) le sujet est repris de la proposition précédente. | **non** (côté gauche) : 66 / 168 |
| **L-IMPERS** | `il se peut que …` | fr 73A35 « il se peut qu'elle soit accompagnée des 'filles des Hébreux' » ; équivalent en 73A35 « …she may be accompanied by the 'daughters of the Hebrews' » (classé L-SUJ) | toute la subordonnée, sujet compris | oui : 76 fr |
| **O** | `with or without X`, `at will`, `or not` | 73D722 « Christ, either with or without crown of thorns, mourned by Mary » ; fr « avec ou sans couronne d'épines » ; 97M « metamorphoses into various forms at will » ; 31A42 « human beings (legendary or not) of abnormal proportions » | X est ni exigé ni exclu ; la tête (Christ) reste exigée | oui pour X (un seul syntagme) |

Total des occurrences de la partie propre (F, H, O) : déterminables par délimiteurs 412 en / 441 fr (dont parenthèses 202 / 231) ; indéterminées 133 en / 231 fr.

**Fréquence contre possibilité contre option.** Pour la **nécessaire**, `sometimes`, `usually`, `often`, `possibly`, `perhaps`, `may be`, `éventuellement`, `il se peut que` ont le même effet : le contenu de la région n'est pas exigé. Ils diffèrent pour le sens (typicité contre conjecture ;
`11C21` « (perhaps resembling Christ) » est une conjecture sur une identification) et pour le moteur actuel (§ 4.2). `with or without` est la seule option explicite en construction libre (1 en, 1 fr).

### 3.2 Alternative (A) (`resultats/typologie/typologie_alternatives.tsv`)

| forme | exemples réels | obligatoire / facultatif / alternatif | déterminable |
|---|---|---|---|
| `(or X)`, `(ou X)` à antécédent d'un mot | 11F42122 « Madonna (or Mary alone) on the throne… » ; 73C4231 « the servant (or son) of the centurion of Capernaum is healed » ; 42B54 « parricide, killing a parent (or another close relative) » | l'antécédent est **remplacé** : disjonction ; le reste exigé | oui : 74 scènes en (+ 3 `alternatively`, 3 `and/or`), 118 fr ; toutes formes et tous types : 542 lignes en, 556 fr |
| `(or X)` à antécédent groupe | 11F42 « …the Christ-child in her lap (or in front of her bosom) » ; 11F63 « Madonna (or Mary without Christ-child) as patroness » | quel est le groupe remplacé (`in her lap` ou `the Christ-child in her lap`) ? | non : 37 scènes en, 44 fr |
| alternance de **déterminant** ou de nombre | fr 11F267 « Marie sauvant une (ou des) âme(s) » ; fr 73D714 « la, ou les, croix vide(s) » | aucune disjonction sur le nom : `âme`, `croix` restent exigés | oui (règle § 5, M4-d) |
| `A or B`, conjoints d'un mot | 44F59 « unsuccessful revolution or revolt » ; 92L522 « …allured by Pan with a fleece or a bundle of wool » ; 11I3 « usually with books or scrolls » | disjonction ; aujourd'hui la nécessaire d'une scène exige **les deux** | oui : 211 scènes en / 204 fr (+ 99 / 82 classes, déjà en union) |
| `A or B`, conjoints groupes ou propositions | 71E1125 « Moses is either presented to Pharaoh's daughter or surrounded by women fondling him » ; 92L12111 « Bacchus alights from his chariot or lifts Ariadne up on to it » | disjonction dont on ne connaît pas l'étendue | non : 339 scènes en, 287 fr |
| `either…or`, `soit…soit` | 95A(TELEPHUS)121 « he is suckled either by a hind or by a lioness » ; fr « soit par une biche, soit par une lionne » | disjonction exclusive marquée | oui seulement pour des conjoints d'un mot |
| `and/or` | 11C23 « with crown or tiara or sceptre and/or globe » | disjonction **inclusive** (un au moins) | comme `or` |
| `alternatively` entre parenthèses | 94B21 « Amphilochus (alternatively Polydorus or Euryalus) » | remplacement de l'antécédent | comme `(or X)` |
| `or sometimes`, `(or occasionally …)` | 73B6412 « perhaps an angel (or sometimes Charon) as ferryman » ; 92B2123 « …or by the nymphs (or occasionally by monkeys) » | alternative **et** fréquence : l'alternative est elle-même facultative | oui : l'antécédent est libre, la région est facultative |
| `or other`, `ou autre` | fr 43C422 « tir au revolver, au pistolet ou autre arme à feu légère » | généralisation : le conjoint nommé n'est pas exigé seul | un mot |

Dans une **classe** (`type = classe`, nécessaire de racine `ou`), les alternatives par segment sont déjà des disjonctions ; l'étude ne les compte pas comme changements (colonne `racine_nec` de `effet_par_ligne.tsv`).

### 3.3 Voisins qui ne sont pas des marqueurs de portée

- **Capacité, permission** (`could not be moved`, 11H(BENEDICT)561 ; `your fasting may not be seen by men`, 73C7411 ; fr 94H32 « qui ne peuvent pas être placées… » ; fr 92L32 « nymphes qui peuvent être identifiées ») : `may`, `can`, `peut` n'ont pas tous le sens de « possible » ; les listes du moteur (`modal_verbe(pouvoir/may/can, possible)`) ne les distinguent pas. Le sens n'est pas décidable lexicalement.
- **Degré** : `(almost) naked`, `(partially) naked`, `partially clothed`, `partly visible` (16 en, 13 fr) : la parenthèse élargit le mot qui suit (nu ou presque nu) ; sans parenthèse le degré restreint. Aucun effet sur les types ni noms.
- **Exemplification et saillance** (`e.g.`, `such as`, `including`, `especially`, `in particular`, `en particulier`, `notamment`, `principalement`) : les parenthèses `(e.g. …)` sont classées `exemple` et déjà ôtées ; libres, `especially` et `en particulier` introduisent un cas privilégié, non exigé (11HH(ELISABETH OF HUNGARY)411 « tending the sick, especially those with leprosy… », 31E228 « death caused by effects of natural surroundings, especially natural catastrophes »). Effet identique à F sur la nécessaire.
- **`etc.`** (814 lignes en, 810 fr) : liste ouverte. Dans 164 lignes en la **nécessaire exige `type(etc)`** (toutes `partielle`) : le marqueur est devenu un atome (`resultats/synthese/marqueur_devenu_atome.tsv`). De même `en particulier` devient `type(particulier)` (84 atomes de suffisantes, 5 de nécessaires fr, ex. 46A61) et `other` / `autre` dans 28 nécessaires en.
- **Négation** : `not usually propelled by manpower` (46C128), `do not fast often` (73C72142), `usually not visible` (13A2), `(not necessarily liturgical)` (11Q7148). 7 lignes en et 26 fr ont un négateur dans la proposition d'un marqueur (`resultats/synthese/negation_et_modalite.tsv`, incluant les capacités niées). Le langage des requêtes n'a pas de négation ; le moteur déclare déjà `construction_negative` (329 lignes) → `non_prise_en_charge`.

## 4. État actuel de la compilation

### 4.1 Ce que fait l'index (81 390 clés : `compilee` 11 247, `partielle` 53 684, `non_prise_en_charge` 16 100, `invalide` 359)

Nombre de lignes dont la partie propre porte un marqueur dans le **texte lu** (hors parenthèse) et dont la nécessaire est de type scène, classe, gabarit ou genre : voir `resultats/effet/effet_par_ligne.tsv` (12 887 lignes à marqueur de toute famille dans le texte lu, dont 8 447 ne portent que « possible attributes »).

- **Parenthèse ouverte par un marqueur** : ôtée du texte ; la ligne reçoit `parenthese_non_lue(...)` donc `partielle`. 13 lignes en et 14 lignes fr ne sont `partielle` **que** par des parenthèses de cette sorte (`resultats/synthese/partielle_par_parenthese_modale_seule.tsv`).
- **Marqueur libre de fréquence** (`sometimes`, `usually`, `often`, `parfois`, `souvent`, `généralement`, `éventuellement`…) : **aucun traitement**. Son contenu est lu comme n'importe quel contenu : la suffisante l'exige (**renforcée**, légitime au sens de TYPOLOGIE § 1.4 (a) : coût en rappel), **et la nécessaire l'exige aussi** (défaut CE22, S3 de TYPOLOGIE).
- **Marqueur libre de possibilité** (`possibly`, `perhaps`, `maybe`, `peut-être`, `may`, `might`, `could`, `pouvoir`) : `interpretation:modal_adv/2` et `modal_verbe/2` (l. 62-72) mettent une `modalite(A, possible)` sur l'assertion, que `raison/5` convertit en `construction_modale(possible)` ; la ligne devient `non_prise_en_charge` (316 en, 330 fr). La détection suit les dépendances (adverbe dépendant d'un jeton, auxiliaire modal, propagation aux compléments d'un verbe modalisé). Elle manque beaucoup d'occurrences hors parenthèse (`detection_actuelle_par_marqueur.tsv`) :

| marqueur | lignes hors parenthèse | dont `construction_modale` | | marqueur | lignes | dont `construction_modale` |
|---|---|---|---|---|---|---|
| possibly | 66 | 28 | | il se peut | 76 | 44 |
| may | 47 | 31 | | peuvent | 19 | 18 |
| perhaps | 16 | 11 | | peut | 17 | 14 |
| maybe | 8 | 7 | | peut-être | 6 | 4 |
| usually | 119 | 2 | | généralement | 116 | 0 |
| sometimes | 66 | 1 | | parfois | 42 | 2 |
| often | 9 | 0 | | souvent / éventuellement | 13 / 43 | 0 / 0 |

  Les autres valeurs de `construction_modale` (`anterieur`, `traditionnel`, `non_affirme`, `ancien`) ne relèvent pas de cette étude.
- **Alternative** : `(or X)` est classé `alternative` et ôté ; seul le premier terme est lu ; il n'y a **aucune raison** de perte. `A or B` dans une scène : les deux termes sont lus dans la même conjonction (`71E1125` : `type(woman)` et `type(daughter)` sont exigés ensemble). Dans une classe, les segments sont une union (`ou`).
- **`with or without X`** (73D722) : `type(couronne)` et `type(épine)` sont exigés dans la suffisante et la nécessaire.
- **Statut `compilee` des lignes concernées** : 176 lignes en et 181 fr `compilee` portent un marqueur de l'une des familles ; la nécessaire de 13 en et de 6 à 8 fr devrait changer (liste ci-dessous).

### 4.2 Cas du type CE22 (la nécessaire exige ce que le libellé ne donne que sous un marqueur)

Fichier complet : `resultats/synthese/cas_type_CE22.tsv` (1 654 lignes : 836 en, 818 fr, toutes causes, borne haute ; colonnes : statut, cause F/L/Q, borne `certaine` / `possible`, atomes retirés à la borne basse et haute, nécessaire, libellé). Cause **F** = fréquence, possibilité, option (CE22 au sens strict) ; **L** = alternative libre ; **Q** = alternative `(or X)`.

| statut | langue | lignes à nécessaire modifiable (borne basse – haute) | dont F | dont L | dont Q |
|---|---|---|---|---|---|
| `compilee` | en | 13 – 13 | 5 | 0 | 9 |
| `compilee` | fr | 6 – 8 | 1–2 | 0–1 | 5 |
| `partielle` | en | 482 – 726 | 140–154 | 299–508 | 88–110 |
| `partielle` | fr | 502 – 719 | 165–172 | 284–467 | 94–122 |
| `non_prise_en_charge` | en | 79 – 97 | 70–82 | 11–18 | 6 |
| `non_prise_en_charge` | fr | 79 – 91 | 68–76 | 18–22 | 9–10 |
| **toutes** | en | **574 – 836** | 215–241 | 310–526 | 103–125 |
| **toutes** | fr | **587 – 818** | 234–250 | 302–490 | 108–137 |

**Les 21 lignes `compilee`** (liste complète, atomes retirés à la borne haute ; « C » = certaine) :
- en F : 11F42122 « Madonna (or Mary alone) on the throne of Solomon, sometimes surrounded by virtues » (`type(virtue)`, `nom(MADONNA)` ; C) ; 11I62(DAVID)33 « …usually playing the harp » (`type(harp)` ; C) ; 31E228 « …especially natural catastrophes » (`type(catastrophe)` ; C) ; 94N322 « the wild boar is killed, usually by Meleager » (`nom(MELEAGER)` ; C) ; 96A3431 « Mithra(s), usually standing in a cave, stabs a bull with a dagger » (`type(cave)` ; C ; borne haute : + `bull`, `dagger`, **limite**).
- en Q : 11F4232 « Madonna surrounded by a garland of flowers (or fruits) » (`type(flower)`) ; 11P110 « triumph of the Church (or Religion) » (`nom(CHURCH)`) ; 11Q7112 « …model of church (or chapel) » (`type(church)`) ; 42B54 « …killing a parent (or another close relative) » (`type(parent)`) ; 43A4321 « apotheosis (or ascension) of individuals » (`type(apotheosis)`) ; 46C1319 « accident with horse (or kindred animal) » (`type(horse)`) ; 73C4231 « the servant (or son)… is healed » (`type(servant)`) ; 94P311 « Minerva gives Perseus the shield (or mirror) » (`type(shield)`).
- fr : 73A14 « naissance de Jean Baptiste, parfois en présence de Marie » (`type(présence)`, `nom(MARIE)` ; F, C) ; 11P110, 11Q7112, 43A4321, 46C1319, 73C4231 (Q, mêmes constructions) ; 48A987 « compositions ornementales souvent utilisées » (F, **possible** seulement) ; 49E3952(SEPARATION) (L, possible).

**Constats.** (i) Sur `compilee`, la fréquence ne concerne que 5 lignes en et 2 fr ; l'essentiel est l'alternative parenthésée `(or X)` (9 en, 5 fr). (ii) La liste des `partielle` est de 40 à 90 fois plus longue : tant que la nécessaire reste tirée de la suffisante, la séparation de F-5 corrige aussi des lignes non exploitables aujourd'hui. (iii) 11F42122 est `compilee` en anglais et `partielle` (`non_lie`) en français ; le même défaut existe dans les deux langues (fr : `type(compagnie)`, `nom(VERTUS)` et `nom(MADONE)` exigés).

## 5. Règle proposée : compilation séparée de la nécessaire (spécification)

### 5.1 Énoncé

Entrées : la partie propre du libellé (avant « ` - ` ») ; son texte lu (parenthèses classées ôtées, comme `pretraiter/3`) ; la nécessaire actuelle N₀ avec la **provenance** de chaque atome (jetons du texte lu qui l'ont produit) ; une **table fermée** de marqueurs par langue (§ 3, familles F, H, O, A, plus X en option). Sortie : la nécessaire N, et des **limites** nommées attachées à N.

- **M1 (région).** Pour un marqueur de F, H ou O hors parenthèse, la **région** est : (a) en tête de proposition ou après `:` : la proposition entière ; (b) après virgule, copule, relatif ou coordination, **sans** autre virgule jusqu'à la fin de la proposition : du marqueur à la fin de la proposition ; (c) `il se peut que` : la proposition après le marqueur ; (d) sinon (autre virgule suivante, ou adverbe/verbe modal après un sujet) : portée **incertaine** : région **haute** = toute la proposition, étendue à gauche jusqu'au début de la proposition pour un verbe modal ou un adverbe après un sujet ; limite `portee_modale_incertaine(Marqueur)`. Les frontières `;`, ` ~ `, ` : `, ` - ` ne sont jamais franchies.
- **M2 (retrait).** Sont retirés de N₀ les atomes `type`, `nom`, `genre` (et `evenement` si N₀ n'en a pas d'autre) dont **toute** la provenance est dans une région facultative. Un atome qui a aussi une provenance obligatoire reste. Si N devient vide : `necessaire_vide`.
- **M3 (option).** `with or without X`, `avec ou sans X`, `at will`, `or not`, `ou non` : les atomes de X sont retirés ; X n'est jamais exclu.
- **M4 (alternative).** (a) conjoints d'un mot (`A or B`, `either A or B`, `soit A soit B`, `A and/or B`, `(or B)` à antécédent d'un mot) : remplacer l'atome de A (et celui de B s'il est lu) par `ou([atome A, atome B])`, ou retirer l'atome de A si B n'est pas lu ; (b) conjoints groupes ou propositions : retirer les atomes des deux côtés sur la région haute, limite `alternative_de_portee_incertaine` ; (c) `or other`, `ou autre` : retirer l'atome du conjoint ; (d) alternance de déterminants ou de nombre (`un, ou des, ange(s)`, `one or more`) : **aucun effet** sur le nom.
- **M5 (négation, capacité).** Si la région contient un négateur (`not`, `no`, `without`, `never`, `sans`, `ne…pas`, `jamais`, `ni`), ou si le modal est ambigu entre possibilité et capacité (`may`, `can`, `peut`) : retirer la région haute et déclarer `modalite_et_negation(M)` ou `modal_de_capacite_ou_possibilite(M)`. Pas d'autre inférence.
- **M6 (suffisante).** La règle ne lit ni n'écrit la suffisante : **suffisante avant = suffisante après, ligne par ligne**. Un contenu facultatif y reste exigé (renforcement légitime).
- **M7 (limites).** Les raisons de limite s'attachent à la **nécessaire** (champ propre, à décider : A-2), pas au statut de la suffisante.

Propriétés vérifiables : (1) N est un sous-ensemble (ou une disjonction plus faible) de N₀ ; (2) idempotence ; (3) aucun atome n'est retiré s'il a une provenance hors région ; (4) la suffisante est inchangée (test d'égalité sur les 81 394 lignes).

### 5.2 Pourquoi la région haute en cas d'incertitude

La nécessaire sert à réfuter (A7 ; `FONDEMENTS_SEMANTIQUES`, « condition nécessaire établie ») : elle doit être **plus faible** que la définition. Retirer trop d'atomes affaiblit N (perte de pouvoir de réfutation) ; en retirer trop peu la rend **fausse** (CE22). L'asymétrie fixe la direction : à portée incertaine, on retire davantage et on le dit.
L'incise entre virgules (73A52 « Mary, usually reading, is visited by the angel ») en est le contre-exemple de la région haute : on retire `angel`, que le libellé exige.

### 5.3 Effet attendu, chiffré (`resultats/synthese/effet_synthese.tsv`)

Mesure sur l'index du 15/12 (copie en lecture), texte lu de la partie propre, bornes basse – haute, **lignes** de l'index.

| | en | fr |
|---|---|---|
| lignes à marqueur dans le texte lu (toutes familles, types scène, classe, gabarit, genre ou autre, y compris « possible attributes ») | 6 435 | 6 452 |
| **nécessaire modifiée**, toutes causes | **574 – 836** | **587 – 818** |
| — par F, H, O seuls | 215 – 241 | 234 – 250 |
| — par alternative libre (L) | 310 – 526 | 302 – 490 |
| — par `(or X)` (Q) | 103 – 125 | 108 – 137 |
| — dont `compilee` | 13 – 13 | 6 – 8 |
| **suffisante modifiée** | **0** | **0** |
| **limites déclarées** (nécessaire dont les deux bornes diffèrent) | 604 | 594 |
| — dont F, H, O seuls | 109 | 121 |
| nécessaire **vidée** par F, H, O (`necessaire_vide`) | 3 – 40 | 5 – 43 |

**Lecture.** La borne basse correspond à une portée étroite ; elle peut être *trop forte* (donc fausse) pour 92B1219 par exemple. La borne haute est plus sûre mais affaiblit la nécessaire jusqu'à la vider dans 40 lignes en et 43 fr (surtout dans des libellés d'une proposition courte : `Juno may be watching the lovers`). Sur 836 lignes, 604 portent une limite : l'incertitude de portée n'est pas marginale, elle est majoritaire dans les alternatives (439 des 526 lignes L en). Pour F, H, O seuls elle touche 109 des 241 lignes en (45 %).
**Aucune ligne dont la suffisante change** : le critère « la suffisante ne doit pas s'affaiblir » est satisfait par la structure de la règle, non par mesure sur le moteur. Je n'ai pas exécuté une implémentation.

### 5.4 CE22 (11F42122) corrigé par M1-M4

Libellé en : « Madonna (or Mary alone) on the throne of Solomon, sometimes surrounded by virtues ». N₀ = `type(virtue) ∧ type(throne) ∧ nom(MADONNA) ∧ nom(SOLOMON)`. Suffisante = N₀ + `evenement(surround)`, `role(…)`, `relation(on, of)`, `distincts` (inchangée).
1. `sometimes` : libre, après virgule, aucune virgule ensuite : configuration L-VIRG-fin, région = « surrounded by virtues » (déterminable) ; `type(virtue)` a pour seule provenance ce mot → retiré.
2. `(or Mary alone)` : parenthèse alternative, antécédent d'un mot (`Madonna`, précédé de début de proposition) : M4-a → `nom(MADONNA)` retiré (ou `ou([nom(MADONNA), nom(MARY)])` si l'alternative est lue).
3. N = `type(throne) ∧ nom(SOLOMON)`. Aucune limite. La propriété inverse de CE22 (une assertion niée « pas de vertus » ne produit aucune réfutation de N) tient, et la réfutation « la Madone est absente » ne tient plus non plus.

Libellé fr : « Madone (ou Marie seule) sur le trône de Salomon, parfois en compagnie des Vertus » : `type(compagnie)`, `nom(VERTUS)` (région de `parfois`) et `nom(MADONE)` (`(ou Marie seule)`) retirés ; N = `type(trône) ∧ nom(SALOMON)`.
Remarque : N est faible (2 atomes). C'est le prix d'une nécessaire sûre, non un défaut de la règle.

## 6. Cas indéterminables et limites de compilation à signaler

Classés par raison nommée. Chiffres : lignes de la partie propre, en / fr (`resultats/synthese/*`).

| raison de limite | cas | exemple | lignes |
|---|---|---|---|
| `portee_modale_incertaine` | incise entre virgules ou queue de liste | 73A52 ; 96A3431 ; 11C231 | F, H, O : 109 en, 121 fr |
| `portee_modale_incertaine` (gauche) | verbe modal ou adverbe après le sujet | 92B1219 « Juno may be watching the lovers » ; 71F643 | 66 en, 168 fr (occurrences L-SUJ) |
| `alternative_de_portee_incertaine` | conjoints syntagmes ou propositions ; liste `A, B or C` | 71E1125 ; 92L12111 ; 92B181 | 439 en, 395 fr (L) ; 92 en, 103 fr (Q) |
| `modalite_et_negation` | `not usually`, `usually not`, `do not fast often` | 46C128 ; 13A2 ; 73C72142 | 7 en, 26 fr |
| `modal_de_capacite_ou_possibilite` | `could not be moved`, `peuvent être identifiés`, `ne peuvent pas être placées` | 11H(BENEDICT)561 ; 92L32 ; 94H32 | à compter (non mesuré séparément) |
| `necessaire_vide` | tout le contenu de N₀ est sous marqueur | 92B1219 (borne haute) | 3–40 en, 5–43 fr |
| `marqueur_devenu_atome` | `etc.`, `en particulier`, `other` lus comme noms | 46A61 fr ; lignes de `etc.` | 164 en (nécessaire) ; fr `particulier` 5 |
| `parenthese_modale_non_lue` | parenthèse ouverte par un marqueur seule cause de `partielle` | 11N361 « Garden of Delights (sometimes called 'Hortus Deliciarum') » ; 11Q14 | 13 en, 14 fr (A-8) |
| (hors périmètre) `exclusion` | `other than`, `autres que` | 23H | 9 en, 25 fr |

## 7. Points d'arbitrage scientifique (propriétaire)

Formulés avec options ; je ne tranche pas.

- **A-1. Comment fixer la portée quand elle n'est pas déterminée par les délimiteurs ?** (a) Région haute + limite (proposée : sûre, affaiblit N, 604 limites en) ; (b) région basse + limite (N parfois fausse, contre l'esprit de A7) ; (c) `Nec = aucune` pour ces lignes ; (d) utiliser l'arbre de dépendances que le moteur possède déjà (`modalise/5`, `interpretation.pl` l. 520-570 propage la modalité aux compléments par les relations `obj`, `xcomp`, `ccomp`, `obl`, `advcl`) : plus précis, mais dépend de l'étiqueteur pour des fragments télégraphiques (la détection actuelle de `possibly` n'atteint que 42 % des lignes) ; **à mesurer** avant décision (non fait).
- **A-2. Où attacher les limites ?** (a) au statut de la ligne (une `compilee` à limite devient `partielle`, contraire à la non-régression du 14/12 pour les lignes déjà `partielle` mais cohérent) ; (b) à un champ propre à la nécessaire (compatible avec F-5 (a)) ; (c) aux deux. La séparation de F-5 le suggère sans le décider.
- **A-3. Alternatives non lues `(or X)` : retirer ou lire ?** (a) retirer l'atome de l'antécédent (sûr, sans lecture de X, perd la disjonction) ; (b) lire X comme un graphe et produire `ou` (plus fort, demande la lecture de X, expose à C1 pour les listes et à des conjoints dont l'étendue est indéterminée) ; (c) (a) en attendant (b).
- **A-4. Que faire des `construction_modale(possible)` actuelles (`non_prise_en_charge`, 316 en, 330 fr) ?** (a) statu quo : abstention totale ; (b) compiler la suffisante renforcée et une nécessaire sans la région (récupère des lignes, la suffisante n'est pas affaiblie, mais « rien ne devient `compilee` » du 14/12 n'est plus vrai) ; (c) fusionner `possible` et la fréquence en une même catégorie « facultatif » et traiter toutes les lignes par M1-M5. Le choix touche les fondements (« compiler une nécessaire distincte » est l'A7 que F-5 (a) a tranché pour la nécessaire, non pour le statut `non_prise_en_charge`).
- **A-5. Fréquence et possibilité : une catégorie ou deux ?** Pour N elles se confondent. Pour la suffisante, `possibly X` dit une conjecture, `usually X` une typicité ; l'une peut s'exiger en renforcement, l'autre jamais lue comme un fait. À décider si la suffisante les distingue.
- **A-6. Modaux de capacité et de permission** (`could not be moved`, `may not be seen`, `peuvent être identifiés`) : (a) toujours facultatif (sûr pour N) ; (b) indécidable lexicalement, ligne signalée ; (c) liste de formes écrite (`may not` = interdiction…). Je recommande (b).
- **A-7. Modalité sous négation** (`not usually`, `usually not`, `do not fast often`) : (a) limite explicite + région haute ; (b) `non_prise_en_charge` (comme `construction_negative`) ; (c) ignorer le marqueur. Interaction non évidente : `not usually propelled by manpower` (46C128) définit une classe, non une option.
- **A-8. Parenthèse ouverte par un marqueur de fréquence** : la raison `parenthese_non_lue` rend la ligne `partielle` alors que le contenu est facultatif (13 en, 14 fr seulement par ce motif). (a) statu quo ; (b) lever la raison pour F et H : récupère 27 lignes, mais une `partielle` devient `compilee`, ce que le principe du 14/12 interdit ; (c) la lever sous une raison douce. Faible gain, décision de principe.
- **A-9. Statut des parenthèses non classées** (`(high)`, `(with cross)`, `(kneeling)`, 4 663 raisons `parenthese_non_lue`). `pretraiter` les nomme `facultatif(Texte)` alors que `definitions.pl` les **exige** (« sûr d'abord »). Ce n'est pas la même catégorie que le facultatif modal de cette étude. L'aide d'Iconclass n'explique pas ces parenthèses. Si F-5 vise « facultatif au sens d'Iconclass », il faut une source ; sinon l'étiquette `facultatif` du code prête à confusion. Hors de ma mesure.
- **A-10. Saillance et exemplification** (`especially`, `en particulier`, `notamment`, `etc.`) : traiter comme F (le cas nommé n'est pas exigé) ? `etc.` doit au moins cesser d'être un atome (164 nécessaires en le contiennent).

## 8. Fichiers

Dossier : `/home/user/donnees/etudes/compilation_A_1412/modalites_facultatives/`
- `ETUDE_MODALITES.md` (ce fichier) ; `rejouer.sh` ; `SHA256SUMS.txt` ; `MANIFESTE.md`.
- `scripts/` : `00_export_index.pl`, `00b_pickle.py`, `01_inventaire.py`, `02_portee.py`, `03_etat_effet.py`, `04_typologie.py`, `05_alternatives.py`, `06_synthese.py`, `07_marqueur_devenu_atome.py`, modules `lib.py`, `marqueurs.py`, `occ.py`, `portee.py`, `net.py`, `estimateur.py`.
- `resultats/inventaire/` : `inventaire_marqueurs.tsv`, `inventaire_familles.tsv`, `occurrences_brutes.tsv`, `occurrences_classees.tsv`.
- `resultats/typologie/` : `typologie_FHO.tsv`, `typologie_alternatives.tsv`.
- `resultats/effet/effet_par_ligne.tsv` : une ligne par (notation, langue) à marqueur : statut, raisons, nécessaire, atomes retirés par cause aux deux bornes.
- `resultats/synthese/` : `effet_synthese.tsv`, `cas_type_CE22.tsv`, `negation_et_modalite.tsv`, `detection_actuelle_par_marqueur.tsv`, `marqueur_devenu_atome.tsv`, `partielle_par_parenthese_modale_seule.tsv`.
