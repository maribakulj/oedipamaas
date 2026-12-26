# Coordination « et » des libellés de classe : mesures (26/12)

Cause D1 des 160 codes faux de l'étape 0 (29 fiches sur 160, environ 10 % des erreurs pondérées, `CAUSES_FAUX_ETAPE0_2512.md`) :
un « and/et » d'un libellé de classe était compilé en disjonction (`un_de`), selon la convention « une classe est l'union de
ses têtes », qui n'est qu'une hypothèse depuis la décision Q-A (option C) du 25/12. Spécification et amendements :
`/mnt/project-files/coord_classes_2512/` (SPEC v0.2, AMENDEMENTS A1 à A21) ; preuve `docs/preuves/COORDINATION_DE_CLASSE.md` ;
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

- Un libellé qui porte à la fois un comitatif (« with », « avec ») et une coordination est tenu pour ambigu (A21, qui
  remplace A18) : abstention `coordination_portee_comitative`, union, ligne `partielle`.
- Un dépendant placé hors de l'étendue d'une coordination et rattaché à un seul terme (A19) est distribué à chaque terme :
  « roses et lys dans un vase » exige le vase des roses et des lys (classes seulement), sauf à un terme qui a déjà un
  dépendant de même étiquette UD (A20 b).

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

## Effet sur les codes
Mesuré par le banc comparatif sur des notices réelles de la campagne B (26/12, avant A16 ;
`/mnt/project-files/coord_classes_2512/mesure_banc_2612/MESURE_D1_2612.md`) : codes faux évités et codes justes perdus
par langue et par case de preuve ; le critère 1 du § 5 de la spécification n'y était pas tenu (libellés à alternatives
séparées par une virgule), ce qui a donné A16. La mesure de la v0.6 (après A16 ;
`mesure_banc_v06_2612/MESURE_D1_V06_2612.md`) a donné A18 et A19. **Elle n'a été rejouée ni après A18 et A19, ni après A20 et A21.**
Repère des tests : « Le Sacrifice d'Isaac » perd trois codes conditionnels (11I6111, 71C25, 71C25212), jugés faux en revue.

## Limites
- A16 ne distingue pas une coordination emboîtée d'une juxtaposition de coordinations (ci-dessus).
- A21 ne regarde pas où est le comitatif ; A20 b) juge le parallélisme sur la seule étiquette UD (ci-dessus).
- Un dépendant lui-même coordonné n'est distribué que par son premier membre : « positions et gestes des bras et des
  mains » lie les bras aux positions, pas les mains.
- La juxtaposition sans coordinateur (1 800 lignes en, 1 684 fr ; 116 et 91 `compilee`) reste lue en union : la
  conjonction n'implique pas la lecture en identité d'une apposition. C'est encore la convention d'Iconclass, une hypothèse.
- Une expression figée absente des ressources (« flint and steel ») est lue en conjonction ; la garde C1 en couvre une part.
- `11L61` fr : défaut de lecture antérieur (suffisante contradictoire), test gardé rouge.
- La règle ne fait que renforcer ou retirer : elle n'ajoute aucun code certifié ; son gain attendu est en précision.

## Écarts connus au critère (1) du § 5 (26/12, revue v0.6)
- Six codes 34F « man and animal » (en) sont perdus : le texte atteste un ermite, saint Jérôme, saint Georges ou un berger
  avec un animal, mais « man » est lu comme homme adulte (premier sens de WordNet) et ne couvre pas ces noms. Ce n'est pas
  un défaut de la règle (essais de la revue) : c'est une limite des connaissances, inscrite comme écart au critère, sans
  assouplissement ; lot ouvert sur la lecture de « man » (être humain).
- Listes emboîtées (A17) : lecture à plat retenue (sûre, plus faible que la v0.5 sur 43C8, 43A425 fr, 48A en,
  95A(AMPHION & ZETHUS)4 fr ; toujours plus forte que l'union ou égale à elle).
