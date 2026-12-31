# Coordination « et » des libellés de classe : mesures (26/12)

## Verdict (27/12) : critères non tenus, option désactivée, aucune activation

La remesure sur le banc a échoué : **le critère 1 et le critère 2 bis ne sont pas tenus**. La règle n'est activée nulle part.
Elle reste dans le code sous l'option `--coordination-classes`, désactivée par défaut (§ « L'option » ci-dessous). Aucun
critère n'est amendé et aucun nouveau tirage n'est fait.

Passe partagée avec la PR 158, plan figé avant toute passe ; 348 notices neuves (148 fr, 200 en, graine 20270101),
consommées ; bras de référence : main `652be28d` et `base_ref_2712b` ; bras de la règle : `c70ecf44` (index
`33ca5102…`) ; K de production, mode opérationnel. Lecteurs et adjudicateur sont des modèles, jamais des humains. Détail :
`/mnt/project-files/coord_classes_2512/mesure_banc_2712/` (`RESULTAT_MESURE_142_158_2712.md`).

**Critère 2 bis (fidélité ; 100 lignes touchées par langue, graine 20270102 ; seuil : au plus 2 sur 100 par langue).**
Non tenu.

| lignes plus permissives à cause de la règle, sur 100 | fr | en |
|---|---|---|
| cause principale | **26** | **30** |
| cas douteux et mixtes compris | 39 | 43 |
| sur les seuls accords des deux lecteurs | 18 | 21 |

Lignes fidèles : 35 fr (dont 8 plus strictes), 29 en (dont 8). Plus permissives, toutes causes : 65 fr, 71 en. Lignes
`compilee` contre la règle : 0. Accord des lecteurs sur la réponse : 253 sur 271.

**Critère 1 (justes perdus).** Non tenu : **8 justes perdus sur les notices et 23 sur T-c5 E11, tous par des rubriques
« X et Y »** nommant un domaine et lues en conjonction. Sur les notices : 47B « métiers et industries » (fr, 1), et en
anglais 49E « science and technology », 41A422 « hangings and drapery », 25G4 « plants and herbs », 11P3152 « monks and
nuns », 23R « day and night » (propositions directes), plus un exploratoire par langue (48A fr, 61A en). Sur T-c5 : 7 137
codes retirés, 0 gagné, 23 justes perdus (fr 4, dont la proposition directe 45M2 « soldats et civils » ; en 19), tous sur
des lignes `renforcee(coordination_de_classe)` : 31A25, 31A251 et 31A255 (gestes des bras et des mains) en font 10 ; puis
71K2, 73A, 42B741, 42E3, 41A7, 41C65, 42F32, 11P31, 45C, 43A425, 48C81.

**Codes sur les notices neuves** (jugés à l'aveugle du bras) : **9 162 codes retirés (fr 2 559, en 6 603), 0 gagné**, 170
changés.

| propositions directes perdues ou déclassées | fausses écartées | justes perdues | indécidables |
|---|---|---|---|
| fr (7) | **6** | **1** | 0 |
| en (60) | **54** | **5** | 1 |

Exploratoires retirés (60 tirés par langue) : 59 fausses et 1 juste dans chaque langue.

**Non mesuré ou non vérifié par cette passe :** le bras combiné avec la PR 158 (fusion en conflit) ; l'inclusion dans
l'ancienne définition sur toutes les lignes ; 17 à 19 documents sur 348 par passe en erreur ou incomplets sous délai, non
comptés.

**Suite.** La lecture « domaine » des rubriques « X et Y » (une convention d'union), ajout séparé qui n'est pas fait,
pourra s'ajouter à ce code. Toute activation demandera une nouvelle mesure et une décision.

## L'option (`--coordination-classes`, désactivée par défaut)

- Code : `oedipamaas/socle/coordination_classes.pl`. L'option active ensemble le drapeau lu par les définitions, les
  requêtes et le typage (A1 à A24) et l'entrée `coordination_de_classe` du registre de renforcement.
- Elle se donne à `outils/base/reconstruire_chaine.pl` (qui la passe à `compiler_definitions.pl` et `compiler_tout.pl`),
  à `outils/typage/calculer_typage.pl` et à la commande. Aucune variable d'environnement ne l'active.
- Un index construit avec elle porte le paramètre `coordination_classes` dans son empreinte : la commande le refuse sans
  l'option (`index_perime`), et refuse avec l'option un index construit sans elle.
- **Sans l'option**, les définitions, les requêtes, le typage et les références du flux sont ceux de main, et le registre
  de renforcement est vide : une note `renforcee(coordination_de_classe)` y est une erreur.
- La sortie de la commande n'a pas de champ pour dire l'option (le protocole n'est pas changé) : seule `versions.base`
  distingue les deux bases.

**Les sections suivantes mesurent la règle, donc avec l'option.** Elles décrivent l'état d'avant la décision du 27/12.

Cause D1 des 160 codes faux de l'étape 0 (29 fiches sur 160, environ 10 % des erreurs pondérées, `CAUSES_FAUX_ETAPE0_2512.md`) :
un « and/et » d'un libellé de classe était compilé en disjonction (`un_de`), selon la convention « une classe est l'union de
ses têtes », qui n'est qu'une hypothèse depuis la décision Q-A (option C) du 25/12. Spécification et amendements :
`/mnt/project-files/coord_classes_2512/` (SPEC v0.2, AMENDEMENTS A1 à A24 ; A24 retire A23 (1)) ; preuve `docs/preuves/COORDINATION_DE_CLASSE.md` ;
revues `docs/revues/COORDINATION_DE_CLASSE.md`.

## Règle
- « X and Y », « X, Y et Z » (chaîne UD `conj`, coordinateur `and`, `et`, `&`) : tous les termes sont exigés ; la suffisante
  porte `renforcee(coordination_de_classe)`, plafond `etablissable` au codage (F-28).
- « or », « ou », « and/or » : inchangés (disjonction).
- « A and B, C and D » (A16, plusieurs coordinateurs, ou un coordinateur qui n'est pas devant le dernier terme) :
  juxtaposition de coordinations, `(A ∧ B) ∨ (C ∧ D)`, ligne `partielle` (`coordination_incomplete`).
- Abstention (`partielle`, raison nommée, retrait seulement) : portée mêlée, coordination sous exception, expression figée
  de la ressource, coordination incomplète (juxtaposition ou terme hors de la chaîne), « et » sans analyse, « et parfois ».
- Hors domaine, inchangés : juxtaposition par virgule seule (apposition), genres à gabarit, régions de fréquence.

- Un libellé qui porte à la fois un comitatif (« with », « avec ») et une coordination, et où une virgule ou un
  point-virgule **non suivi d'un coordinateur** ouvre un autre segment après le comitatif, est tenu pour ambigu (A21,
  restreint par A22 D1 ; la condition se lit sur le texte) : abstention `coordination_portee_comitative`, union, ligne
  `partielle`. Sinon la règle s'applique (« père avec son fils et sa fille » exige les trois).
- Un dépendant placé hors de l'étendue d'une coordination et rattaché à un seul terme (A19) est distribué à chaque terme :
  « roses et lys dans un vase » exige le vase des roses et des lys (classes seulement), sauf à un terme qui a déjà un
  dépendant de même étiquette UD (A20 b) : le partage ainsi bloqué est dit (`partage_non_distribue`, A22 D2). Ce que le
  dépendant apporte est seul ajouté au terme tel qu'il est compilé (A22 C1) et, pour un terme à plusieurs alternatives
  qui le reçoit, dans chaque alternative (C2).

## Effet sur les définitions (base de référence de main 7148226b, 81 394 lignes)

| | en | fr |
|---|---|---|
| Lignes changées | 836 | 819 |
| `compilee` restées `compilee`, désormais renforcées | 32 | 28 |
| `compilee` devenues `partielle` | 1 (`11P31521`) | 1 (`11P31521`) |
| `partielle` restées `partielle` (suffisante renforcée ou raison ajoutée) | 803 | 790 |
| Lignes gagnant `compilee` | 0 | 0 |

Par règle (une ligne peut relever de plusieurs) : R1 793 en, 786 fr ; coordination incomplète 114 en, 115 fr ; « et » non
analysé 9 en, 8 fr ; « et parfois » 2 en, 5 fr ; portée mêlée 1 et 1 ; sous exception 1 en, 5 fr ; figée 7 en.

Invariants vérifiés : toute suffisante changée implique l'ancienne (`inclusion.pl`, K `d30` en français, avant A16 : 1 578 « oui »,
0 « non », 2 « indetermine » sur `12I213` et `12I6` en, dont les suffisantes étaient déjà insatisfaisables ; 1 577 « oui »
et les mêmes 2 « indetermine » après A16) ; nécessaire
inchangée ; typage K identique à l'octet ; aucune raison retirée. 182 suffisantes renforcées (5 `compilee`) contiennent un
type absent des ressources : sûres, mais pratiquement insatisfaisables.

## Ce qu'A16 change (contre l'état d'avant A16)

46 lignes de classe (22 en, 24 fr) sur 81 394 : 41 suffisantes, 5 lignes où seules les raisons changent. Aucun statut ne
change, nécessaire inchangée, typage de K identique à l'octet hors empreintes. Raisons ajoutées :
`coordination_incomplete` 29, `divergence_des_langues` 10 ; une raison disparaît, la note de `94A61` fr, dont la
suffisante redevient l'union. 41 lignes en tout sont des juxtapositions de coordinations (18 en, 23 fr). Définitions :
46 changées, statuts inchangés.

- Les cas qui l'ont motivée : `42B741` en donne `(father ∧ child) ∨ (man ∧ child)` et `42B742` (en, fr)
  `(mère ∧ enfant) ∨ (femme ∧ enfant)`.
- `11B22`, `11B23` (en, fr) et `42B741` fr, cités par l'amendement, n'ont qu'un coordinateur, devant le dernier terme :
  inchangés.
- **Défavorable.** La règle lit le texte : `43C8` (en, fr), `43A425` fr, `94L4` fr et `94A61` fr sont lus comme des
  juxtapositions alors que la virgule est à l'intérieur d'un complément, d'une suite d'adjectifs ou d'une phrase. La
  suffisante y exige moins qu'avant A16 (elle implique toujours l'union ; lignes `partielle`).

## Ce qu'A18 et A19 changent (contre l'état avec A16)

Même base que les mesures précédentes. 544 lignes de classe sur 81 394 (268 en, 276 fr) : 527 suffisantes, 17 lignes où
seules les raisons changent. Aucun statut ne change, aucun gain de `compilee`, nécessaire inchangée, typage de K identique
hors la ligne de version. Aucune ligne `compilee` ne change de suffisante.

| Règle | en | fr | Effet |
|---|---|---|---|
| A18 | 2 (`71F512`, `71M63`) | 1 (`42B741`) | la conjonction devient une disjonction de groupes ; `coordination_incomplete` ajoutée |
| A19 | 258 | 266 | des conditions ajoutées à des termes |

Raisons : `divergence_des_langues` ajoutée 66 fois et retirée 4 fois (`12B91`, `31A254`), `collision_de_soeurs` ajoutée 4
fois (`71L1`, `71L2`, `71L3` fr), second passage de C8 et C9. Par rapport à l'union d'avant la règle, aucune raison n'est
retirée. Définitions : 5 changées (A18 seule : `42B741` fr, `71F512` en, `71M63` en, et `73A36` en, `95A(PHRIXUS)31` en,
dont la requête ne change pas), statuts inchangés. A19 ne change pas les définitions ni les genres (les 4 genres concernés
exigent déjà les mots de genre du dépendant).

Inclusion (`inclusion.pl`, K `d30`) :
- contre l'état avec A16, 527 suffisantes : 521 « oui », 2 « non » (`71F512`, `71M63` en, A18), 3 « indetermine » (`42B741`
  fr, A18 ; `12I213`, `12I6` en, antérieurs) et `31A254` fr hors délai (60 s, puis 3 000 s) ;
- contre l'union, 1 579 suffisantes : 1 576 « oui », 0 « non », 2 « indetermine » (`12I213`, `12I6` en, antérieurs) et
  `31A254` fr hors délai (60 s).

Contrôle complémentaire, syntaxique (un renommage des variables envoie une condition d'avant dans chaque disjoint d'après ;
sans K, correct mais incomplet) : contre l'union, 1 579 sur 1 579, `31A254` compris ; contre l'état avec A16, 524 sur 527,
les trois non établies étant celles d'A18.

`joindre.pl` : 60 `compilee` notées, aucune hors du domaine prouvé. A1 : 232 lignes (229 avec A16). A8 (1 579 et 182) et
A11 : inchangés.

**Défavorable.**
- A18 exige moins qu'avant sur les comitatifs eux-mêmes coordonnés : « with his concubine, his servant, and two saddled
  asses » (`71F512` en) et « with his father, mother and friends » (`71M63` en) sont lus `(tête avec le premier) ∨ (les
  suivants)`, lecture fausse. La suffisante d'avant implique la nouvelle, pas l'inverse ; elle implique toujours l'union.
- A19 distribue selon la position : 69 lignes (en et fr) où le terme qui reçoit le dépendant en a déjà un de même relation.
  Ce compte mêle des portées réellement partagées et des parallélismes : « les vierges sages et les vierges folles »
  (`73C841` fr) exige des vierges sages qu'elles soient folles ; « the pope on horseback, and Christ on an ass » (`11P911`)
  met le pape sur l'âne. Retrait seulement (code manqué), jamais un code de plus.

## Ce qu'A20 b) et A21 changent (contre l'état avec A18 et A19)

Base reconstruite avec la règle, même base de référence. 107 lignes sur 81 394 (46 en, 61 fr) : 99 suffisantes, 8 lignes où
seules les raisons changent. Aucun statut ne change, aucun gain de `compilee`, nécessaire inchangée, typage de K identique
hors la ligne de version (empreintes de `definitions_index` et du code). Aucune ligne `compilee` ne change.

| Règle | en | fr | Effet |
|---|---|---|---|
| A21 | 32 | 23 | retour à l'union, `coordination_portee_comitative` ; la note `renforcee` et les raisons d'incomplétude disparaissent |
| A20 b) | 10 | 34 | une condition distribuée retirée à un terme |
| raisons seules (C8, C9) | 4 | 4 | |

Définitions : 64 changées (38 en, 26 fr), toutes à comitatif (A21), statuts inchangés.

**Lignes `coordination_portee_comitative`** (55, toutes de classe et `partielle`, comme sur main) :

- en : `11I4262`, `11U4`, `12A431`, `23A1`, `25F952`, `42B113`, `42B123`, `71C1311`, `71D178`, `71D182`, `71F512`, `71M63`, `71P5113`, `71S225`, `71S226`, `71T11`, `71T52`, `71U42731`, `73A22231`, `73B831`, `73B8311`, `73B8321`, `73B83211`, `73D73311`, `73G221`, `73G531`, `92B251`, `92B554`, `92D192141`, `92K1151`, `94A61`, `94I325` ;
- fr : `12A431`, `23A1`, `31A254`, `31D71`, `42B113`, `42B123`, `42B741`, `71C1311`, `71D178`, `71D182`, `71S225`, `71S226`, `71T11`, `71T52`, `71U42731`, `73A22231`, `73B8211`, `73B831`, `73B83111`, `73D73311`, `92B251`, `92D192141`, `92K1151`.

La condition est remplie sans que la raison soit posée par 5 lignes `non_prise_en_charge` (A6 : `11P117`, `25FF952`,
`73A36`, `92BB321` en, `31AA254` fr), 2 genres hors domaine (A11 : `11S11` en, fr) et les requêtes de
`83(OVID, Metamorphoses XIV:772-804)` et `95A(PHRIXUS)31` (en, fr), compilées comme noms à gabarit, hors de la règle.

## État avec A21, contre l'union d'avant la règle (main)

1 655 lignes changées (836 en, 819 fr) ; 60 restent `compilee` avec la note (32 en, 28 fr) ; `11P31521` (en, fr) passe de
`compilee` à `partielle` ; aucun gain ; aucune raison retirée ; nécessaire inchangée.

| Raison ou note ajoutée (lignes) | en | fr |
|---|---|---|
| `renforcee(coordination_de_classe)` | 761 | 763 |
| `coordination_incomplete` | 104 | 108 |
| `coordination_portee_comitative` | 32 | 23 |
| `coordination_non_analysee` | 9 | 8 |
| `coordination_sous_frequence` | 2 | 5 |
| `coordination_sous_exception` | 1 | 5 |
| `coordination_figee` | 7 | 0 |
| `portee_coordination_ambigue` | 1 | 1 |

Inclusion des suffisantes changées dans celles de main : `inclusion.pl` (K `d30`), 1 524 suffisantes : 1 522 « oui », 0 « non »,
2 « indetermine » (`12I213`, `12I6` en, antérieurs), aucun dépassement de délai (`31A254` fr, qui dépassait, revient à
l'union). Contrôle syntaxique : 1 524 sur 1 524. `joindre.pl` : 60 `compilee` notées, aucune hors du domaine prouvé ; aucune
raison de coordination sur une ligne `compilee`. A1 : 212 lignes (232 avec A18). A8 : 1 524 suffisantes renforcées, dont 171
(5 `compilee`) contiennent un type absent des ressources. A11 : inchangé.

Flux (extraits de la CI), contre l'état avec A18 et A19 : **six codes reviennent** (`42B741` fr, A21), rien d'autre hors
`versions.base` ; contre l'arbre d'avant le lot, 116 codes retirés, 19 changés, aucun ajouté.

**Défavorable.**
- **A21 est large** : sur les 55 lignes, 24 n'ont aucun comitatif sur la tête d'un
  terme (« fabulous animal with four different heads and four different legs ») ; « père avec son fils et sa fille »
  (`42B113`) revient à l'union, qui accepte « fils » seul. Ces lignes sont `partielle`, mais plus permissives que leur
  libellé pour la coordination par « et ».
- **Les six codes qui reviennent n'ont aucun témoin d'enfant** : `42B741` fr se prouve par « homme », alternative de l'union.
  La rédaction précédente jugeait leur retrait conforme.
- **A20 b) retire aussi des partages que le libellé dit** : « activités et relations agressives, hostiles de X » (16 lignes
  fr) n'exige plus « hostile » des relations ni « agressif » des activités ; « military clothing and other equipment »
  (`45C2` en) n'exige plus « military » de l'équipement. Toutes `partielle`. Cette relecture des 44 lignes n'est pas
  exhaustive.

## Ce qu'A22 change (contre l'état avec A20 b) et A21)

Base reconstruite avec la règle, même base de référence. 151 lignes sur 81 394 (78 en, 73 fr) : 95 suffisantes, 56 lignes
où seules les raisons changent. Aucun statut ne change, aucun gain de `compilee`, nécessaire inchangée, typage de K
identique hors la ligne de version. Une ligne relevant de plusieurs points est comptée une fois, sous leur combinaison.

| Point | en | fr | Effet |
|---|---|---|---|
| D1 seul | 23 | 19 | l'abstention comitative est levée, la règle s'applique (suffisante renforcée) |
| D1 et D2 | 3 | 2 | levée, avec un partage bloqué |
| D2 seul | 28 | 27 | raison `partage_non_distribue` ajoutée, suffisante inchangée |
| D2 et C1 | 0 | 12 | raison ajoutée, condition distribuée reprise sans relecture des noms |
| C1 seul | 23 | 9 | condition distribuée : le terme compilé garde ses listes de noms |
| C2 | 1 | 3 | condition posée dans chaque alternative, sur son référent (`33C89` fr, `73A221` en, `91C2` fr, `92L714` fr) |
| raisons seules (autre langue) | 0 | 1 | `73G221` fr : `divergence_des_langues` disparaît, la ligne en n'étant plus abstenue |

Définitions : 53 changées (30 en, 23 fr), toutes par D1, statuts inchangés. Aucune suffisante parmi les 1 655 lignes
touchées ne porte deux noms d'une même variable dont l'un restreint l'autre (44 lignes en v0.8, revue) ; les 4 lignes où
une condition reçue restait à côté d'une alternative ne l'ont plus.

**Lignes `coordination_portee_comitative`** (8, toutes `partielle`) :

- en : `11U4`, `71C1311`, `71D178`, `71F512`, `71M63`, `73B83211` ;
- fr : `42B741`, `71C1311`.

**Lignes `partage_non_distribue`** (72, toutes `partielle` ; sous-compte publié de la remesure, D2) :

- en (31) : `11I4262`, `11P911`, `12B7`, `12D`, `12E7`, `12F7`, `12H7`, `12R7`, `12S7`, `31E113`, `32B382`, `45C2`, `71A`,
  `71D182`, `71K21351`, `71P12`, `71Q7`, `71R11`, `71S226`, `71U431`, `73C72311`, `73C819`, `73C827`, `73C835`, `73C847`,
  `73C865`, `73C879`, `73C88`, `73G57`, `94F54`, `94H2453` ;
- fr (41) : `11I4262`, `12A6`, `13A37`, `31A254`, `44E5`, `46A23`, `46A6`, `47K1`, `71A`, `71A3212`, `71B4221`, `71E1212`,
  `71G1161`, `71H871`, `71Q7`, `71S226`, `73B83211`, `73C72116`, `73C841`, `73C8411`, `73D6716`, `73G57`, `91B1114`,
  `92B1224`, `92B14`, `92B24`, `92B323`, `92B34`, `92B44`, `92B54`, `92C44`, `92D14`, `92D414`, `92G44`, `92H14`, `92L14`,
  `92L54`, `94M4`, `94P4`, `94R4`, `96A4`.

## État avec A22, contre l'union d'avant la règle (main)

1 655 lignes changées (836 en, 819 fr) ; 60 restent `compilee` avec la note (32 en, 28 fr) ; `11P31521` (en, fr) passe de
`compilee` à `partielle` ; aucun gain ; aucune raison retirée ; nécessaire inchangée. Statuts après (en / fr) : `compilee`
5 117 / 4 706, `partielle` 27 260 / 27 584, `invalide` 338 / 335, `non_prise_en_charge` 7 996 / 8 058.

| Raison ou note ajoutée (lignes) | en | fr |
|---|---|---|
| `renforcee(coordination_de_classe)` | 787 | 784 |
| `coordination_incomplete` | 110 | 114 |
| `partage_non_distribue` | 31 | 41 |
| `coordination_non_analysee` | 9 | 8 |
| `coordination_portee_comitative` | 6 | 2 |
| `coordination_figee` | 7 | 0 |
| `coordination_sous_frequence` | 2 | 5 |
| `coordination_sous_exception` | 1 | 5 |
| `portee_coordination_ambigue` | 1 | 1 |

Inclusion des suffisantes changées dans celles de main : `inclusion.pl` (K `d30`), 1 571 suffisantes : 1 569 « oui », 0
« non », 2 « indetermine » (`12I213`, `12I6` en, antérieurs). Contrôle syntaxique : 1 571 sur 1 571. `joindre.pl` : 60
`compilee` notées, aucune hors du domaine prouvé ; aucune raison de coordination sur une ligne `compilee`. A1 : 224 lignes
(212 avec A21). A8 : 1 571 suffisantes renforcées, dont 178 (5 `compilee`) contiennent un type absent des ressources.
A11 : index et définitions hors domaine inchangés.

Flux (extraits de la CI), contre la rédaction avec A20 b) et A21 : **aucun code ne change** (seul `versions.base`
diffère) ; neuf lignes d'index des extraits diffèrent (`31A254` fr par D1 et D2, huit autres par la seule raison
`partage_non_distribue`) ; contre l'arbre d'avant le lot, 116 codes retirés, 19 changés, aucun ajouté.

**Défavorable.**
- **D1 lit la seule ponctuation** : 47 lignes à comitatif quittent l'abstention ; 35 exigent tous leurs termes. Les 12
  autres, lignes à `coordination_incomplete` (A1 : segment juxtaposé ou terme à plusieurs segments), ne les exigent pas
  tous : `12A431` (en, fr), `23A1` en, `25F952` en, `31D71` fr, `71D178` fr, `71S225` (en, fr), `71S226` fr, `73B8311` en,
  `73B83111` fr, `94I325` en (contrôle de la revue de la v0.10). Les 47 sont `partielle`. `11U4` en et `73B83211` en
  gardent l'abstention parce qu'un autre segment suit la virgule.
- **Cinq lignes hors de la règle retrouvent des définitions renforcées** (`25FF952`, `92BB321` en, `31AA254` fr, lettres
  doublées, `non_prise_en_charge` ; `83(OVID, Metamorphoses XIV:772-804)` en et fr, compilée par gabarit) : leurs requêtes
  ne changent pas, et c'était l'état d'avant A21.
- **D2 marque aussi des libellés où aucun partage n'était attendu** (`46A6` fr, « conseils d'administration et comité de
  direction »). Sur la base intégrale les 72 lignes étaient déjà `partielle` ; une compilation d'une seule langue, sans
  `divergence_des_langues`, passe `46A6` fr de `compilee` à `partielle`.
- **Sept lignes gardent à côté d'une disjonction** ce que la compilation ne lit pas du dépendant du porteur (`11P31`,
  `43A425`, `71F61`, `71U431`, `73F`, `94L3112` en, `94L3112` fr ; `partielle`) : la condition y est plus faible que posée
  dans l'alternative (preuve § 3 (5)).
- **A20 b) retire toujours les partages que le libellé dit** (ci-dessous) ; `partage_non_distribue` les nomme.
- **Les six codes de `42B741` fr restent sans témoin d'enfant** (abstention maintenue).

## Ce que le correctif d'A22 C2 change (27/12, contre l'état avec A22)

Les tests d'acceptation d'A22 ont montré qu'une alternative d'un terme disjonctif pouvait recevoir la condition distribuée
sur la variable d'une autre alternative, ou ne pas la recevoir (montages sur `43C743` fr). Causes : un mot du dépendant
recopié dans le segment par la reprise du contexte partagé faisait tenir l'alternative pour le dépendant lui-même ; le
dépendant que le terme porte lui-même n'était posé nulle part ailleurs ; et les dépendants étaient jugés ensemble, si
bien qu'une alternative qui en est un retenait les autres.

Base reconstruite, même base de référence : **5 lignes sur 81 394 (3 en, 2 fr), toutes `partielle`, seule la suffisante
change** ; aucune raison, aucun statut, aucune définition, nécessaire inchangée, typage de K identique. Contre main, les
comptes du tableau ci-dessus sont inchangés ; inclusion : 1 569 « oui », 0 « non », 2 « indetermine » (les mêmes). Flux :
les trois index des extraits et les sept références sont identiques, octet pour octet.

| Ligne | Ce que l'alternative reçoit |
|---|---|
| `11Q624` en | « staff » : le « pilgrim's » du terme « dress » |
| `31E113` en | « nuncupate » : le type composé « last word », que la compilation lit de « last » |
| `31E113` fr | « nuncupation » : « dernier », sur son référent |
| `33C89` en | « scatological representations » : « sexual » |
| `73C7454` fr | « porte » : « spacieux », sur son référent |

**Défavorable.** `31E113` en : le dépendant « last » est fondu dans le nom composé « last word » ; la condition posée sur
« nuncupate » est ce type, plus forte que « last ». Les 7 lignes où ce que la compilation ne lit pas du dépendant du
porteur reste à côté d'une disjonction (A23, 6) et `92L714` fr, où une alternative est le dépendant lui-même, gardent une
variable libre dans une alternative : inchangées. Sur 19 lignes (1 en, 18 fr, toutes `partielle`), une alternative du
terme porteur est le dépendant, le contient ou en fait partie, et n'en reçoit rien, comme avant (preuve § 3 (5) (iii)) :

- en (1) : `73A622` ;
- fr (18) : `73C7454`, `91B1114`, `92B14`, `92B24`, `92B34`, `92B44`, `92B54`, `92C44`, `92D14`, `92D414`, `92G44`,
  `92H14`, `92L14`, `92L251`, `92L54`, `94M4`, `94P4`, `94R4`.

## Effet sur les codes
Mesuré par le banc comparatif sur des notices réelles de la campagne B (26/12, avant A16 ;
`/mnt/project-files/coord_classes_2512/mesure_banc_2612/MESURE_D1_2612.md`) : codes faux évités et codes justes perdus
par langue et par case de preuve ; le critère 1 du § 5 de la spécification n'y était pas tenu (libellés à alternatives
séparées par une virgule), ce qui a donné A16. La mesure de la v0.6 (après A16 ;
`mesure_banc_v06_2612/MESURE_D1_V06_2612.md`) a donné A18 et A19. **Elle n'a été rejouée ni après A18 et A19, ni après A20 à A22.**
Repère des tests : « Le Sacrifice d'Isaac » perd trois codes conditionnels (11I6111, 71C25, 71C25212), jugés faux en revue.

## Limites
- A16 ne distingue pas une coordination emboîtée d'une juxtaposition de coordinations (ci-dessus).
- A21, restreint par A22, ne lit que la virgule ou le point-virgule libres après le comitatif ; A20 b) juge le
  parallélisme sur la seule étiquette UD (ci-dessus).
- Un dépendant lui-même coordonné n'est distribué que par son premier membre : « positions et gestes des bras et des
  mains » lie les bras aux positions, pas les mains.
- Sur 19 lignes (1 en, 18 fr, `partielle`), une alternative du terme porteur, qui est le dépendant, le contient ou en
  fait partie, n'en reçoit rien (A24 ; liste ci-dessus).
- `31E113` en : « last » est fondu dans « last word » ; la condition posée sur « nuncupate » est plus forte que le mot
  (A24 ; ci-dessus).
- La juxtaposition sans coordinateur (1 800 lignes en, 1 684 fr ; 116 et 91 `compilee`) reste lue en union : la
  conjonction n'implique pas la lecture en identité d'une apposition. C'est encore la convention d'Iconclass, une hypothèse.
- Une expression figée absente des ressources (« flint and steel ») est lue en conjonction ; la garde C1 en couvre une part.
- `11L61` fr : défaut de lecture antérieur (suffisante contradictoire), test gardé rouge.
- `42B113` en (A23, 5) : la définition de « father with son and daughter » ne nomme pas « son » (la suffisante et la
  nécessaire de la requête le nomment) ; défaut antérieur de `main`, hors de la règle.
- La règle ne fait que renforcer ou retirer : elle n'ajoute aucun code certifié ; son gain attendu est en précision.

## Écarts connus au critère (1) du § 5 (26/12, revue v0.6)
- Six codes 34F « man and animal » (en) sont perdus : le texte atteste un ermite, saint Jérôme, saint Georges ou un berger
  avec un animal, mais « man » est lu comme homme adulte (premier sens de WordNet) et ne couvre pas ces noms. Ce n'est pas
  un défaut de la règle (essais de la revue) : c'est une limite des connaissances, inscrite comme écart au critère, sans
  assouplissement ; lot ouvert sur la lecture de « man » (être humain).
- Listes emboîtées (A17) : lecture à plat retenue (sûre, plus faible que la v0.5 sur 43C8, 43A425 fr, 48A en,
  95A(AMPHION & ZETHUS)4 fr ; toujours plus forte que l'union ou égale à elle).

## Reprise de `main` (28/12) : nouvelle référence avec l'option

`main` (`56fab339`) apporte l'héritage des noms (E-H, `HERITAGE_NOMS_2612.md`), la portée 0.9 à 0.13 et l'analyseur des
libellés inscrit dans le produit (D18 bis : `--udpipe` demande `--base-ci`). Dans `coordination_de_classe/10`, les
alternatives ont désormais la forme `(Cs-Ct)-Ra-S` : la suffisante de la règle se tire de `Cs`, les conditions émises,
comme l'union qu'elle remplace.

**Reconstruction** de copies de `base_ref_2712b` (`--tout --udpipe --base-ci`) :

| produit (sha256) | `main` `56fab339` | branche sans l'option | branche avec l'option | avec l'option avant la reprise |
|---|---|---|---|---|
| `noms_joints_index.pl` | `db475f1f…` | `db475f1f…` | `db475f1f…` | `db475f1f…` |
| `libelles_lus.pl` | `f35e9b00…` | `f35e9b00…` | `f35e9b00…` | `7806fae4…` |
| `definitions_index.pl` | `59aed6c9…` | `59aed6c9…` | `518e048f…` | `518e048f…` |
| `requetes_index.pl` | `0b4de02a…` | `0b4de02a…` | `762c100a…` | `33ca5102…` |
| `requetes_index.defauts.tsv` | `cb697e69…` | `cb697e69…` | `cb697e69…` | `216a6968…` |

- **Sans l'option, la branche est `main` à l'octet.** La référence avec l'option est désormais `762c100a…` (requêtes) et
  `518e048f…` (définitions).
- `libelles_lus.pl` ne change que par l'en-tête qui nomme l'analyseur. Le relevé des défauts avec l'option ne diffère de
  celui d'avant la reprise que par les 18 entrées RES-0140 à RES-0157 du registre 1.1.0.
- **Requêtes avec l'option, contre l'état d'avant la reprise : 974 lignes (516 en, 458 fr), toutes par E-H.** Ce sont les
  lignes que `main` change aussi sans l'option : 958 hors de la règle, identiques à `main` ; 16 touchées par la règle, avec
  les mêmes listes de noms réduites que sur `main` (`71A824`, `71A841`, `71K2914`, `71T61` en et fr ; `71F656` fr ;
  `71F2186`, `71L244`, `73A231`, `92D19219`, `94A41`, `96B25`, `96B322` en). Aucun statut ni aucune nécessaire ne change.
  Les raisons changent sur 5 lignes, comme sur `main`.
- **Contre-épreuve :** avec E-H neutralisé (`variantes_declarees/4` rend la liste entière, copie de brouillon), les index
  des requêtes redeviennent à l'octet `c036cf1f…` sans l'option et `33ca5102…` avec elle.
- **Contre `main`, avec l'option :** 1 655 lignes changées, les mêmes et avec les mêmes raisons ajoutées qu'avant la
  reprise. Inclusion : 1 569 « oui », **0 « non »**, 2 « indetermine » (`12I213`, `12I6` en, les mêmes).
- **Tests.** Tests de la règle avec l'option : 691 passent, 1 échoue (`11L61`, rouge voulu), comme avant la reprise. CI
  `chaine-complete-sur-extraits` en local : 85 passent. Suite plunit, un fichier par processus, deux à la fois : 180
  fichiers, 18 en échec (les tests de la règle et 17 qui échouent aussi sur `main` `56fab339`). Sur ces 17, seul écart de
  comptes : un tirage à graine variable de `test_c24_parenthese_gabarit_spec` ; les 87 lignes dans lesquelles il tire sont
  compilées à l'identique par les deux codes, et 7 d'entre elles ne satisfont pas son attendu sur l'un comme sur l'autre.
- La mesure sur le banc n'est pas rejouée : le verdict du 27/12 reste.

## Reprise de `main` (30/12, `92e0ec24` puis `2b7eefe0`) et première mesure avec les libellés lus par Stanza

Deux commits de fusion. `92e0ec24` (PR 161, 164, 167) : un conflit dans `oedipamaas.pl` (deux `use_module` au même endroit).
`2b7eefe0` (PR 165, Stanza 1.10.1 exigé) : un conflit dans `outils/base/reconstruire_chaine.pl` (les options des deux côtés).

**Sans l'option, la branche est `main` `2b7eefe0` à l'octet**, sur la base de référence la plus récente
(`base_ref_2712s`, libellés lus par Stanza, `--tout --analyses=` avec ses analyses), et les produits sont ceux de cette base :

| produit (sha256) | base `2712s` = `main` = branche sans l'option | branche avec l'option |
|---|---|---|
| `noms_joints_index.pl` | `db475f1f…` | `db475f1f…` |
| `libelles_lus.pl` | `a05ce6f6…` | `a05ce6f6…` |
| `definitions_index.pl` | `2256946d…` | `27b1412d…` |
| `requetes_index.pl` | `c7ce1343…` | `da782177…` |
| `requetes_index.defauts.tsv` | `ccbd3135…` | |

**Avec l'option, sur la base des mesures précédentes** (`base_ref_2712b`, UDPipe, `--udpipe --base-ci`) : requêtes `762c100a…`
et définitions `518e048f…`, comme le 28/12. Contre `main` : mêmes 1 655 lignes, inclusion 1 569 « oui », 0 « non »,
2 « indetermine ».

**Avec l'option, sur les libellés lus par Stanza (jamais mesuré jusqu'ici)**, contre `main` : 1 599 lignes changées ;
69 `compilee` renforcées (37 en, 32 fr) ; 9 `compilee` deviennent `partielle` (`11P31521` en et fr, `31A4` en et fr, `41A2415`
fr, `46B5` fr, `48A` en et fr, `48C5101` fr). Inclusion des 1 517 suffisantes changées : 1 512 « oui », **0 « non »**,
5 « indetermine » (`12I213`, `12I6`, `73A1`, `73B831`, `73F2131` en). `31A253` fr dépasse la borne de 60 s du contrôle et
est « oui » avec une borne de 1 500 s.

**Défaut de la règle, non corrigé : `43C7123` fr passe de `partielle` à `invalide`** (`coordination_mal_formee`, la seule
exception des deux index). Le libellé se termine par « … : jeu, et variantes de ce jeu, où l'on saute … ». Le dépendant
« de ce jeu » est distribué (A19, A22 C2) à une alternative dont le mot de tête est un verbe : « sur le référent de ce
segment, `C` étant remplacé par la variable de son mot de tête » y donne `relation(v(v_1_18), de, v(e_1_13))`, où
`v_1_18` est déjà un événement (`deux_sortes`). La ligne invalide a aussi pour effet de retirer `divergence_des_langues`
de la ligne anglaise. Le défaut est le même avec le code de la v0.13 (`29a52204`) sur cette base : il ne vient pas des
fusions. La preuve ne dit pas quoi poser quand le mot de tête est un événement : c'est une décision à prendre avant toute
activation (option désactivée par défaut, `main` n'est pas touché).

**Tests.** Sur la première fusion (`e58857f0`) : règle avec l'option, 691 passent et 1 échoue (`11L61`, rouge voulu) ;
`test_option_coordination.pl`, 22 passent ; suite plunit, un fichier par processus, deux à la fois : 187 fichiers, 18 en
échec, les tests de la règle et 17 qui échouent aussi sur `main` `92e0ec24` avec les mêmes noms et les mêmes comptes ;
`test_heritage_noms.pl` relancé avec ses deux index : 103 passent des deux côtés ; aucun autochargement sous délai avec
l'option (témoin et vérifications de `test_autochargement_chaine_ci.pl`, option ajoutée aux arguments). Sur la seconde
fusion (`bf208c17`) : CI `chaine-complete-sur-extraits` en local, 88 passent ; les fichiers que la PR 165 touche ou fait
travailler (`test_analyseur_libelles.pl` 41, `test_index_fraicheur.pl` 49, `test_option_coordination.pl` 22) passent ; la
suite entière n'a pas été rejouée. La mesure sur le banc n'est pas rejouée : le verdict du 27/12 reste.

**Troisième fusion (`a0a2f695`, `main` `c045284a`, PR 166, 168, 169), sans conflit.** Base de référence de ce `main` :
`base_ref_3012s`. Sans l'option, la chaîne reconstruite par la branche lui est identique à l'octet (les cinq produits, le
registre et le manifeste des libellés) ; avec l'option, mêmes sommes que ci-dessus (`27b1412d…`, `da782177…`), donc mêmes
comptes et même défaut `43C7123` fr. CI `chaine-complete-sur-extraits` en local : 88 passent. Aucun autochargement sous
délai avec l'option. `test_ramassage_ligne.pl` 31, `test_analyseur_libelles.pl` 41, `test_index_fraicheur.pl` 49,
`test_option_coordination.pl` 22 passent. `test_d0b_genres.pl` (82 passent, 1 échoue) et `test_d0b_dr_impl.pl` avec la
chaîne de la CI (115 passent, 1 échoue) donnent les mêmes résultats sur `main` `c045284a`.
