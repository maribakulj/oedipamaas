# Coordination « et » des libellés de classe : mesures (26/12)

Cause D1 des 160 codes faux de l'étape 0 (29 fiches sur 160, environ 10 % des erreurs pondérées, `CAUSES_FAUX_ETAPE0_2512.md`) :
un « and/et » d'un libellé de classe était compilé en disjonction (`un_de`), selon la convention « une classe est l'union de
ses têtes », qui n'est qu'une hypothèse depuis la décision Q-A (option C) du 25/12. Spécification et amendements :
`/mnt/project-files/coord_classes_2512/` (SPEC v0.2, AMENDEMENTS A1 à A19) ; preuve `docs/preuves/COORDINATION_DE_CLASSE.md` ;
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

- Un terme à complément comitatif (A18 : « with », « avec ») ferme un groupe comme un coordinateur :
  `(père avec enfant) ∨ (homme ∧ enfant)`.
- Un dépendant placé hors de l'étendue d'une coordination et rattaché à un seul terme (A19) est distribué à chaque terme :
  « roses et lys dans un vase » exige le vase des roses et des lys (classes seulement).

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

## Effet sur les codes
Mesuré par le banc comparatif sur des notices réelles de la campagne B (26/12, avant A16 ;
`/mnt/project-files/coord_classes_2512/mesure_banc_2612/MESURE_D1_2612.md`) : codes faux évités et codes justes perdus
par langue et par case de preuve ; le critère 1 du § 5 de la spécification n'y était pas tenu (libellés à alternatives
séparées par une virgule), ce qui a donné A16. La mesure de la v0.6 (après A16 ;
`mesure_banc_v06_2612/MESURE_D1_V06_2612.md`) a donné A18 et A19. **Elle n'a pas été rejouée après A18 et A19.**
Repère des tests : « Le Sacrifice d'Isaac » perd trois codes conditionnels (11I6111, 71C25, 71C25212), jugés faux en revue.

## Limites
- A16 ne distingue pas une coordination emboîtée d'une juxtaposition de coordinations (ci-dessus), ni A18 un comitatif
  coordonné d'une liste dont un terme porte un comitatif.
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
