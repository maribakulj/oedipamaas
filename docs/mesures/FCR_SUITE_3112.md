# FCR : suite de la PR 172, spécification v0.8 (mesure du 31/12)

Spécification : `SPEC_COMPLEMENT_NON_REPRESENTE.md`, sections v0.7, v0.7.1 et v0.8 (sha256 `1ab9f75943dce711…`). Code : main `d0c569ab` + M1, M2, M4,
M5, M6 ; M3 est une limite écrite (`docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`, § 13.2).

Les sections qui suivent, jusqu'à « v0.8.1 », sont la mesure de la **v0.8** et ne sont pas modifiées. La version livrée est la v0.8.1, mesurée en fin de document.

## Résultat (v0.8)

- I1 (retrait pur contre main) : **0 écart** dans les deux lectures (Stanza, UDPipe), pour l'index des requêtes (avec et sans registre) et pour celui des
  définitions. Aucune ligne ne gagne `compilee`.
- Aucun examen impossible « inconnu » sans `--coordination-classes` : toutes les constructions ont abouti.
- M5 est l'effet principal sur les définitions, et il est plus grand avec UDPipe qu'avec Stanza : 303 définitions `compilee` perdues avec Stanza (la
  spécification en attendait environ 303), **583** avec UDPipe.
- M2 change beaucoup de lignes (575 et 593 lignes de requêtes), presque toutes déjà `partielle` ; 2 lignes `compilee` perdues dans chaque lecture.
- M1 ne change aucune ligne avec Stanza et 3 avec UDPipe (toutes déjà `partielle`).

## Méthode

- Base « avant », Stanza : les index de `/mnt/project-files/base_ref_3112s/` (le code qui les a produits donne les mêmes index que `d0c569ab`).
- Base « avant », UDPipe : chaîne reconstruite sur `d0c569ab` (`outils/base/reconstruire_chaine.pl --tout --udpipe --base-ci`) depuis une copie de
  `base_ref_2712b`. Les références ne sont lues que pour être copiées.
- Base « après » : même chaîne avec le code du lot. Toutes les chaînes passent `--controle`.
- Comparaison I1 : ligne à ligne, dans le même ordre (4 clés notation-langue sont en double dans l'index, avant ce lot). Permis : ligne identique ;
  `compilee` -> `partielle` ; champs identiques ; raisons de main conservées ; raison FCR ajoutée, ou mots ajoutés à la raison
  `complement_non_represente` existante. Tout le reste est un écart.
- `retrait_pur.pl` (outil de la revue de la PR 142) donne 0 écart sur les définitions Stanza. Sur les requêtes il annonce **413 « écarts »** : il est écrit
  pour comparer avec FCR neutralisé, et ces 413 lignes sont celles dont la raison `complement_non_represente` existante gagne des mots. La comparaison
  ordonnée ci-dessus les classe `mots_ajoutes` et vérifie que la liste d'avant est une sous-suite de la nouvelle.
- Attribution des causes aux requêtes : le détecteur est rejoué en variantes (main, M1 seul, M2 seul, v0.8) sur chaque ligne ; le résultat de main et
  celui de v0.8 coïncident avec les index construits (0 désaccord).

## Comptes `compilee`

| Variante | Avant | Après | en (avant → après) | fr (avant → après) |
|---|---|---|---|---|
| Stanza, requêtes | 10555 | 10553 | 5406 → 5404 | 5149 → 5149 |
| Stanza, requêtes sans registre | 10632 | 10630 | 5441 → 5439 | 5191 → 5191 |
| Stanza, définitions | 63058 | 62753 | 31668 → 31462 | 31390 → 31291 |
| UDPipe, requêtes | 9703 | 9701 | 5060 → 5059 | 4643 → 4642 |
| UDPipe, requêtes sans registre | 9779 | 9777 | 5095 → 5094 | 4684 → 4683 |
| UDPipe, définitions | 60323 | 59737 | 29794 → 29498 | 30529 → 30239 |

Définitions `partielle` : Stanza 17025 → 17330 ; UDPipe 19470 → 20056.

## Lignes changées, par cause

Les requêtes avec et sans registre changent sur les mêmes lignes, avec le même contenu. M5 ne concerne que les définitions.

| Variante | Total | M1 | M2 | M5 | dont `compilee` → `partielle` |
|---|---|---|---|---|---|
| Stanza, requêtes (les deux) | 575 | 0 | 575 | sans objet | 2 (M2) |
| Stanza, définitions | 323 | 0 | 2 | 321 | 2 (M2) + 303 (M5) |
| UDPipe, requêtes (les deux) | 593 | 3 | 590 | sans objet | 2 (M2) |
| UDPipe, définitions | 632 | 0 | 4 | 628 | 3 (M2) + 583 (M5) |

Stanza, requêtes : 2 `compilee` → `partielle`, 160 lignes `partielle` qui reçoivent la raison, 413 dont la liste de mots s'allonge. UDPipe : 2, 147 et 444.
M1 et M2 peuvent toucher la même ligne ; aucune ligne n'est ici changée par les deux.

M6 : l'avertissement `Clauses of requetes_iconclass:raison/5 are not together`, présent sur main, a disparu.

## M1 sur UDPipe (non mesuré par la contre-vérification)

Trois lignes, toutes déjà `partielle`, qui gagnent un mot : `11H(FRANCIS)342` fr (« bien »), `12B18` fr (« au-delà »), `71Q7421` fr (« bien »). Aucune
`compilee` perdue. Recensement des membres d'unités à tête dispensée dans les libellés : Stanza 100 membres (`fixed` ADP 6, ADV 1, CCONJ 8, SCONJ 37,
SYM 46 ; `flat` PROPN 2) ; UDPipe 51 (ADP 3, ADV 6, NOUN 3, SCONJ 37, PROPN 2). Aucun `goeswith`.

## M2 : de quoi sont faites les 575 lignes (Stanza, 593 mots)

Surtout l'identité d'un complément avec une apposition (un `meme` qui ne passe pas par le gouverneur, par exemple « avec l'enfant Jésus ») et le rôle d'un
autre événement ; 27 mots dont le complément est une racine (sans gouverneur) ; 11 membres de locutions. Dans **23 lignes**, la relation part de la variable
d'un autre mot que le gouverneur : environ 19 de la famille « JOHN OF GOD » (le gouverneur « God » est dans un nom composé dont la variable est portée par
« John » ; la ligne `compilee` `11H(JOHN OF GOD)` en en fait partie), plus `11H(PAUL THE HERMIT)33`, `11H(THOMAS OF VILLANUEVA)21`, `71E33123`, `94M68`.
C'est un coût de la lecture stricte du « référent du gouverneur » (voir « Points à trancher »).

## Les vingt premières lignes changées

Colonnes : notation, langue, statut, ce qui est ajouté. `mots(...)` = mots ajoutés à la raison existante. Ordre de l'index. Listes complètes dans l'archive
`fidelite_complements_3012/implementation_v8/`.

### M2, requêtes Stanza (575 lignes, mêmes sans registre)

```
11C4	fr	partielle -> partielle	mots([de])
11C41	fr	partielle -> partielle	mots([de])
11D311	fr	partielle -> partielle	mots([pour])
11D3341	en	partielle -> partielle	mots([with])
11D41161	en	partielle -> partielle	mots([into,by])
11D6	fr	partielle -> partielle	raisons([complement_non_represente([de])])
11F41311	fr	partielle -> partielle	mots([avec])
11F42	fr	partielle -> partielle	mots([avec])
11F422	fr	partielle -> partielle	mots([avec])
11F4221	fr	partielle -> partielle	mots([avec])
11F43	fr	partielle -> partielle	mots([avec])
11F431	fr	partielle -> partielle	mots([avec])
11F432	fr	partielle -> partielle	mots([avec])
11F4321	fr	partielle -> partielle	mots([avec])
11F4322	fr	partielle -> partielle	mots([avec])
11F4323	fr	partielle -> partielle	mots([avec])
11F4324	fr	partielle -> partielle	mots([avec])
11F45	fr	partielle -> partielle	mots([avec])
11F451	fr	partielle -> partielle	mots([avec])
11F452	fr	partielle -> partielle	mots([avec])
```

### M5 (et M2), définitions Stanza (323 lignes)

```
11F236	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F25	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F41121	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F41221	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F41222	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F41223	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F41231	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F42121	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F612	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F612	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F621	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F622	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11H(JOHN OF GOD)	en	compilee -> partielle	raisons([complement_non_represente([of])])
11L14	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L14	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L141	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L141	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L142	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L142	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L143	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
```

### M2 (et M1), requêtes UDPipe (593 lignes, mêmes sans registre)

```
11B13	en	partielle -> partielle	mots([by])
11C211	fr	partielle -> partielle	mots([sur])
11C221	fr	partielle -> partielle	mots([sur])
11D6	fr	partielle -> partielle	raisons([complement_non_represente([de])])
11F4135	en	partielle -> partielle	raisons([complement_non_represente([in])])
11F45	fr	partielle -> partielle	mots([avec])
11F451	fr	partielle -> partielle	mots([avec])
11G18341	en	partielle -> partielle	raisons([complement_non_represente([to])])
11G1841	fr	partielle -> partielle	mots([à])
11H(ANSELM)12	fr	partielle -> partielle	mots([sur])
11H(ANTONY ABBOT)414	fr	partielle -> partielle	mots([de])
11H(ANTONY ABBOT)415	en	partielle -> partielle	mots([with])
11H(ANTONY OF PADUA)342	fr	partielle -> partielle	raisons([complement_non_represente([à])])
11H(ATHANASIUS)12	en	partielle -> partielle	raisons([complement_non_represente([of])])
11H(AUGUSTINE)342	en	partielle -> partielle	mots([upon,in])
11H(BARLAAM & JOSAPHAT)311	en	partielle -> partielle	mots([to])
11H(BARLAAM & JOSAPHAT)311	fr	partielle -> partielle	mots([à])
11H(BASIL THE GREAT)12	en	partielle -> partielle	mots([of])
11H(BENEDICT)35	fr	partielle -> partielle	mots([à])
11H(BENEDICT)41	fr	partielle -> partielle	mots([à])
```

### M5 (et M2), définitions UDPipe (632 lignes)

```
11C13	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11D113	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11D43	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11F612	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11H	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11I16	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11I36	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L142	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L228	fr	partielle -> partielle	raisons([detecteur_en_echec(fcr)])
11L31118	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L521	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L53	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L53	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11L541414	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11N45	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11P113	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11P1642	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11P3112	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11P31513	en	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
11P3152	fr	compilee -> partielle	raisons([detecteur_en_echec(fcr)])
```

### M2 sur les lignes `compilee` (toutes)

```
# stanza_A
11H(JOHN OF GOD)	en	compilee -> partielle	raisons([complement_non_represente([of])])
42E45	en	compilee -> partielle	raisons([complement_non_represente(['In'])])
# udpipe_A
71A1	en	compilee -> partielle	raisons([complement_non_represente(['In'])])
73C74221	fr	compilee -> partielle	raisons([complement_non_represente([de])])
# stanza_definitions
11H(JOHN OF GOD)	en	compilee -> partielle	raisons([complement_non_represente([of])])
42E45	en	compilee -> partielle	raisons([complement_non_represente(['In'])])
# udpipe_definitions
41B4	en	compilee -> partielle	raisons([complement_non_represente([on])])
71T35	fr	compilee -> partielle	raisons([complement_non_represente([de])])
73C74221	fr	compilee -> partielle	raisons([complement_non_represente([de])])
```

## Références du flux

Refaites selon la procédure de `tests/donnees_flux/LISEZMOI.md` (onzième étape, arbre `978c1c7d…`), classes gelées avant toute production. Sur la base de
la CI : une ligne de `requetes_index.pl` change (`47C` fr, déjà `partielle`), 22 définitions passent de `compilee` à `partielle` (M5) ; dans les sorties,
seule l'empreinte de l'index (`versions.base`) change ; 0 feuille hors classe.

## Tests

| Ce qui a été joué | Résultat |
|---|---|
| Tests indépendants v0.8 du testeur (`test_fcr_v08`, commit `62fc2837`, graine 4242, base Stanza du lot), joués sur une copie de la branche, non modifiés | 37 réussis (+108 sous-tests), 0 échec |
| Job `chaine-complete-sur-extraits` (pytest de la chaîne, base de la CI et K construits depuis le code du lot) | 88 réussis, 0 échec |
| Job `tests` (`python -m pytest -q`, avant le commit) | 2326 réussis, 217 sautés, 2 échecs (ci-dessous) |
| `test_sujets_impl`, unité `separation`, après le commit | 7/7 (l'échec du job venait du diff non commité dans `oedipamaas/socle`) |
| `test_defauts_ressource` | 162 réussis, 1 échec, le même sur main : le registre du conteneur a 139 entrées, le test en attend 157 |
| `test_fcr_spec` (graine 20261231), Stanza | 921 réussis, **1 échec** |
| `test_fcr_spec`, UDPipe | 920 réussis, **2 échecs** |
| `test_lot3_detecteurs_spec`, `test_c24_parenthese_gabarit_spec` | 19 et 4 échecs, les mêmes tests échouent avec le code de main |
| `test_compilation_fidelite`, `test_compilateur`, `test_codage_index`, `test_lot1_recuperation_spec`, `test_lot2_detecteurs_spec`, `test_ordre_coordination_fcr`, `test_option_coordination`, `test_renforcement_*` | tous réussis |

Les échecs de `test_fcr_spec` viennent de la v0.8, les tests n'ont pas été modifiés :

- `fcr_index_definitions:i1_i5_diff_des_definitions` (les deux lectures) : le test, écrit avant la v0.7, n'admet que la raison
  `complement_non_represente` ; il refuse les `detecteur_en_echec` de M5 (321 différences avec Stanza, 628 avec UDPipe).
- `fcr_index:forme_de_mots_de_l_index` (UDPipe, 3 lignes) : le test impose la règle de la v0.3 (les mots d'une unité `fixed` ou `flat` sont tous nommés
  ou aucun) ; M1 nomme un membre plein seul.

## Points à trancher (lecture retenue, à confirmer)

1. **M1, membres non pleins d'une unité à tête dispensée** (ADP, SCONJ, CCONJ, SYM, PRON, DET, AUX, PART, INTJ, X). « Dispensables par leur propre
   fonction ou catégorie » admet deux lectures. Retenue : seuls les membres pleins et les négations sont jugés seuls (commun aux deux lectures), les
   autres héritent comme sur main. L'autre lecture ajouterait 76 lignes `partielle` (Stanza) et 28 (UDPipe), aucune `compilee` perdue.
2. **M2, « référent du gouverneur »** quand le gouverneur est dans un nom composé dont la variable est portée par un autre mot : lecture stricte retenue
   (variable du mot gouverneur). Environ 23 lignes avec Stanza, dont une `compilee`.
3. **M1 et `goeswith`** : la règle générale est appliquée ; aucun cas dans les bases.
4. **M5 et `resource_error`** : absorbée par `compiler_/7`, elle donne `detecteur_en_erreur` au lieu d'être relancée ; aucune raison `exception(` dans
   les bases mesurées. M5 s'applique aussi aux types hors champ de FCR (texte littéral de la spécification).
5. **M2 porte aussi sur la relation**, au-delà de la proposition de la revue v0.3 § 4.3 (la spécification le demande) : 23 lignes et 1 `compilee` de
   plus avec Stanza qu'un resserrement limité aux rôles et identités.

## v0.8.1 (après la revue ciblée) : mesure de la version livrée

Spécification : section v0.8.1 (sha256 `13a6cffe93b64182…`), qui tranche les points ci-dessus. Revue ciblée de la v0.8 :
`/mnt/project-files/revues_3112/fcr_v08/REVUE_FCR_v08.md`, aucun bloquant. Code : `c9d996f4`.

- **M1 (option c)** : sous une tête dispensée (fonction ou fréquence), seuls les membres d'une classe que le principe dispense héritent. **Aucune
  ligne ne change** : dans les bases, les seuls membres non pleins hors des classes fermées sont les 46 « / » de « et/ou » (Stanza), tous entre deux
  `CCONJ`, et aucune tête de fréquence n'a de membre.
- **M2 (option b)** : un gouverneur sans variable a pour référent l'atome unique (`nom` ou type composé) qui le représente.
- **M5 (option c)** : sans `--coordination-classes`, une exception absorbée arrête `compiler_definitions.pl` ; un `echec` absorbé ne l'arrête pas.
  Aucune ligne `exception(` dans les bases : aucun effet sur les index.

Bases : Stanza, copie de `base_ref_3112t` (« avant » : ses index) ; UDPipe, chaîne entière refaite depuis `base_ref_2712b` (« avant » : les index
`index_avant/udpipe/` de l'archive v8, construits sur `d0c569ab`). Toutes les chaînes passent `--controle`.

### I1 contre main

**0 écart** dans les six index, avec le comparateur de l'implémenteur (`i1_suite.pl`) et avec celui de l'auditeur (`i1_audit.pl`, qui ne dépend pas de
l'ordre des lignes). Aucune ligne ne gagne `compilee`.

| Index | Lignes changées | `compilee` → `partielle` (raison) | mots ajoutés à la raison existante | raison ajoutée à une `partielle` |
|---|---|---|---|---|
| Stanza, requêtes (avec et sans registre) | 552 | 1 (M2) | 410 | 141 |
| Stanza, définitions | 322 | 1 (M2) + 303 (M5) | 0 | 18 (M5) |
| UDPipe, requêtes (avec et sans registre) | 568 | 2 (M2) | 433 | 133 |
| UDPipe, définitions | 632 | 3 (M2) + 583 (M5) | 0 | 1 (M2) + 45 (M5) |

### Comptes `compilee`

| Variante | main | v0.8 | v0.8.1 | en, v0.8.1 | fr, v0.8.1 |
|---|---|---|---|---|---|
| Stanza, requêtes | 10555 | 10553 | 10554 | 5405 | 5149 |
| Stanza, requêtes sans registre | 10632 | 10630 | 10631 | 5440 | 5191 |
| Stanza, définitions | 63058 | 62753 | 62754 | 31463 | 31291 |
| UDPipe, requêtes | 9703 | 9701 | 9701 | 5059 | 4642 |
| UDPipe, requêtes sans registre | 9779 | 9777 | 9777 | 5094 | 4683 |
| UDPipe, définitions | 60323 | 59737 | 59737 | 29498 | 30239 |

### Ce qui change par rapport à la v0.8

Seuls des mots sont retirés des raisons, tous par M2 (option b) ; aucun n'est ajouté.

| Index | Lignes | Mots retirés |
|---|---|---|
| Stanza, requêtes (avec et sans registre) | 23 | « of » 21, « in » 1, « as » 1 |
| Stanza, définitions | 1 | « of » (`11H(JOHN OF GOD)` en) |
| UDPipe, requêtes (avec et sans registre) | 26 | « de » 8, « of » 8, « en tant que » 4, « en » 2, « comme », « devant », « with », « à » 1 chacun |
| UDPipe, définitions | 0 | |

**`11H(JOHN OF GOD)` en** : `compilee` avec Stanza, dans les requêtes (avec et sans registre) et les définitions, comme sur main. Avec UDPipe, la
définition est `compilee` et la requête est `partielle` pour `divergence_des_langues`, une autre raison, inchangée.

### Références du flux

Inchangées : l'index des requêtes de la base de la CI est le même à l'octet que sous la v0.8 (`a1a78dba…`) ; les définitions gardent 22 raisons de M5.

### Tests

| Ce qui a été joué | Résultat |
|---|---|
| Tests indépendants v0.8.1 (`test_fcr_v08`, commit `0287130f`, graine 20261231, base Stanza), sur une copie de la branche, non modifiés | 51 (+140) réussis |
| `test_fcr_spec` (version `6e082019` du testeur, graine 20261231), Stanza et UDPipe, sur les mêmes copies | 200 (+722) réussis dans chaque lecture |
| Job `chaine-complete-sur-extraits` | 88 réussis, 0 échec |
| Job `tests` (`python -m pytest -q`) | 2327 réussis, 217 sautés, 1 échec : `test_defauts_ressource`, le même que sur main (registre du conteneur à 139 entrées, 157 attendues) |

Les tests de la branche de code (`tests/plunit/test_fcr_spec.pl`) sont encore ceux de main : les versions à jour sont sur la branche du testeur et
doivent être intégrées avec le code.

### Limites de la v0.8.1

Écrites au § 13.2 de `COMPILATION_CORRECTIONS_CONSERVATRICES.md` : le « de » partitif lu comme `case` est nommé à tort (73C74221 et 71T35 fr,
UDPipe) ; une relation que la suffisante met sur le sujet du verbe gouverneur laisse la préposition nommée ; une `resource_error` absorbée par
`detecter_lot2/6` ou `necessaire_separee` reste hors de ce lot. Avec `--coordination-classes`, une `resource_error` absorbée dans `compiler_/7` donne
`detecteur_en_erreur` sans être relancée.
