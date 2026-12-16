# Contrôle de l'adjudication par un second arbitre (partition de développement, dix lots)

Ce dossier contient l'échantillon, les paquets et l'outil de comparaison du contrôle prévu à l'observation du pilote
(`../arbitrage/DECISIONS_ORCHESTRATEUR.md`, « Observations du pilote » et fin de la vague 2) : au lot 01, la décision
égale la lecture première du premier arbitre sur 81 % des points, alors que celle-ci ne s'accorde avec X ou Y que sur 42 % et
34 % ; au lot 10, 89 %. Les accords rouverts suivent presque tous la lecture première. Un second arbitre re-décide un échantillon de points ; ses décisions sont comparées à celles
du premier, par point.

**Ce fichier est pour l'orchestrateur.** Le second arbitre ne reçoit que `paquets/`, `index_phase1.md`, `index_phase2.md`
et la consigne du § 4. Il n'ouvre ni `prive/`, ni `MANIFESTE.json`, ni `outil/`, ni le reste de `../arbitrage/` (hors les deux textes du § 3, point 1), ni
`../correspondance_xy.tsv`.

## 1. Échantillon

Graine : **20261215** (écrite dans `MANIFESTE.json`). Le tirage ne dépend pas du générateur aléatoire de Python : les
points d'une strate et d'un lot sont classés par `sha256("graine|strate|lot|fichier_decision|indice_point")` croissant et
les k premiers sont pris. L'ordre des unités est `sha256("graine|ordre|lot|id_unite")` croissant ; l'identifiant
anonyme est `u001`, `u002`, … dans cet ordre. Le programme est `outil/construire.py` (`tirer`, puis `manifeste`).

| strate | contenu | effectif |
|---|---|---|
| P1 | tous les points d'accords rouverts (O-9, O-4/O-14) | 56 |
| P2 | tirage de 40 points `erreur_annotation` ou `erreur_des_deux` à `regles` non vide, hors P1 et P3, stratifié par lot (proportionnel au pool, plancher 2 par lot) | 40 |
| P3 | tirage de 40 points parmi tous les points hors P1, toutes classes, stratifié par lot (même allocation, plancher 2) | 40 |

L'ordre de tirage est P1, puis P3, puis P2. P3 est tiré dans tout ce qui n'est pas P1, y compris les points éligibles à
P2, pour rester un échantillon non biaisé de l'ensemble des points adjugés hors accords rouverts. P2 est ensuite tiré
parmi les points éligibles que P3 n'a pas pris. Les trois strates sont disjointes. Les effectifs par lot sont :

| lot | points adjugés | P1 | P2 | P3 | total points | unités tirées |
|---|---|---|---|---|---|---|
| 01 | 86 | 4 | 5 | 4 | 13 | 10 |
| 02 | 100 | 7 | 2 | 4 | 13 | 13 |
| 03 | 88 | 11 | 2 | 4 | 17 | 16 |
| 04 | 72 | 5 | 2 | 3 | 10 | 9 |
| 05 | 85 | 6 | 2 | 4 | 12 | 10 |
| 06 | 94 | 4 | 3 | 4 | 11 | 11 |
| 07 | 88 | 2 | 4 | 4 | 10 | 9 |
| 08 | 96 | 6 | 9 | 4 | 19 | 18 |
| 09 | 97 | 1 | 6 | 5 | 12 | 10 |
| 10 | 87 | 10 | 5 | 4 | 19 | 16 |
| total | 893 | 56 | 40 | 40 | 136 | 122 |

122 unités tirées : 52 portent des points de P1, 37 de P2, 40 de P3 (une unité peut porter des points de plusieurs
strates) ; 109 unités ont un seul point tiré, 12 en ont deux, 1 en a trois. Les paquets sont par unité ; le second
arbitre décide **seulement** les points listés dans `points.md` de chaque unité.

Exclues : les deux unités non tranchées (207485a9, lot 05, O-18 ; 7195d83c, lot 10), qui n'ont pas de décision.
Le programme vérifie que ce sont bien les seules unités des paquets sans décision.

### Repérage des accords rouverts (P1)

Règle mécanique : après normalisation (NFC, espaces réduits), un point est un accord rouvert si (a) `valeur_X ==
valeur_Y` et le classement n'est pas `desaccord_de_forme` (29 points), ou (b) le classement est `erreur_des_deux` et
l'une des deux valeurs commence par une formule d'identité (« même », « mêmes », « le même », « la même », « identique »,
« idem »), car le premier arbitre écrit parfois « même Φ que X » dans `valeur_Y` (7 points). Les points listés par les
dix `BILAN_ARBITRE.md` sont ajoutés (55 points, transcrits à la main dans `prive/entrees_bilans.json`). P1 est l'union
des deux : **56 points** (36 par la règle, 55 par les bilans, 35 communs).

Écarts (détail dans `prive/echantillon.json`, clé `ecarts_reperage`) :

- **20 points sont dans les bilans mais pas dans la règle.** Ce sont des accords dont les deux libellés `valeur_X` et
  `valeur_Y` diffèrent par la rédaction du premier arbitre sans formule d'identité (par exemple 92L16 en, `c1.fonctions` :
  le D1 est le même, la fonction est écrite `variante_alternative` pour X et `enumeration` pour Y) ou 3 points
  `desaccord_de_forme` (0e0d2552, 30a13c77, b118c166). Ils sont dans P1.
- **1 point est dans la règle mais pas dans les bilans** : a0e4fe16 (47C5 en), `l1.representabilite`, X = Y =
  `representable_equivalente`, classé `erreur_des_deux` (lecture nouvelle). Le bilan du lot 03 liste 10 points, la règle
  en trouve 11. Il est dans P1 : un point que X et Y partagent n'est adjugé que s'il a été rouvert.
- **Compte d'unités du lot 10.** Le bilan annonce 10 points « sur 7 unités » ; ses puces en nomment 8
  (2360d434, 3ef17b5c, b118c166, aa52f74b, 8735e83f, 280c787b, e0d0f3be, 068a3c26) pour 10 points. Les 10 points sont tous repérés.
- **Choix de point par l'ingénieur** quand un bilan ne nomme que l'unité (lots 01 et 03, 41B123 en au lot 07) : le champ
  `resolution` de `prive/entrees_bilans.json` le dit. Dans les unités du lot 03 et du lot 08 qui portent plusieurs
  `l1.phi`, le point est celui dont le classement est `erreur_des_deux` et dont le texte correspond à la description du bilan.

## 2. Contenu

- `paquets/<id_anonyme>/` : `feuille.md` (copie de `phase1/<id>.md`), `fiche_X.json`, `fiche_Y.json`, `releve.md` (copies
  de `phase2/<id>/`) et `points.md` (nom du point, valeurs de X et de Y telles que la décision du premier arbitre les
  cite ; ni `valeur_premiere`, ni décision, ni retenue, ni classement, ni motif, ni règles). Aucun nom d'arbitre, aucun
  nom de fichier de décision, aucun numéro de lot.
- `index_phase1.md` : les feuilles seules, dans l'ordre mélangé (premier temps). `index_phase2.md` : le reste (second temps).
- `prive/correspondance.tsv` : id_anonyme, ordre, strate, lot, unité, notation, langue, fichier de décision du premier
  arbitre, sha256 de ce fichier, indice du point dans la décision, nom du point, source du repérage. Lecture seule.
  `prive/echantillon.json` : effectifs, pools par lot, écarts de repérage. `prive/entrees_bilans.json` : la transcription
  des bilans. **Le second arbitre n'ouvre rien sous `prive/`.**
- `outil/construire.py` : reconstruction du tirage (`tirer --force` refait les paquets à l'identique) et du manifeste.
  `outil/comparer.py` : comparaison. `outil/tests/` : tests pytest sur des décisions fabriquées.
- `MANIFESTE.json` : graine, méthode, effectifs par strate et par lot, sha256 de chaque fichier.

### Indices que les paquets laissent passer (limites du masquage)

- **Valeurs de X et de Y.** `points.md` cite les valeurs comme la décision les cite. Pour 38 des 56 points de P1, les deux
  valeurs sont identiques ou l'une dit « même … » : l'arbitre voit que X et Y s'accordent. C'est inévitable (les fiches
  le montrent aussi) ; aucun point de P2 ni de P3 n'est dans ce cas.
- **Relevé.** 13 `releve.md` portent « soumise à l'adjudication pour le seul motif de conformité » (unités venues par O-4).
  Le premier arbitre voyait la même phrase ; elle est laissée.
- **Feuille et fiches** gardent l'identifiant d'origine de l'unité (8 caractères hexadécimaux) dans leur en-tête ; il ne
  dit rien du lot.

## 3. Protocole

1. Le second arbitre suit le même guide d'adjudication v2.1 que le premier
   (`/home/user/donnees/etudes/compilation_A_1412/banc/guide_v2_1/GUIDE_ADJUDICATION.md`, avec le guide d'annotation v2.1 et
   ses errata), et applique le journal des règles **R-1 à R-49** (`../arbitrage/journal_regles_dev.md`) et les décisions
   de l'orchestrateur **O-1 à O-19** (`../arbitrage/DECISIONS_ORCHESTRATEUR.md`), en vigueur à la fin de l'adjudication.
   Ces deux textes, et eux seuls, lui sont donnés parmi les fichiers de `../arbitrage/`. Attention : `DECISIONS_ORCHESTRATEUR.md`
   contient aussi des observations sur les lots (taux d'ancrage, « priorité du contrôle par un second arbitre ») ; l'orchestrateur
   peut n'en extraire que O-1 à O-19.
2. **Premier temps, scellé.** Pour chaque unité de `index_phase1.md`, il lit la feuille seule, écrit sa lecture première
   (guide, § 3) et la scelle (empreinte sha256) avant d'ouvrir quoi que ce soit d'autre de la phase 2.
3. **Second temps.** Il ouvre `fiche_X.json`, `fiche_Y.json`, `releve.md` et `points.md`, et décide chaque point listé.
   Il copie les valeurs de X et de Y **telles quelles** de `points.md` (la comparaison apparie les points par nom et
   valeurs normalisées). Il n'adjuge aucun autre point.
4. Il écrit une décision par unité, `decisions/<id_anonyme>.json`, au format `decision-arbitre/2`, restreinte aux
   points tirés (champs de chaque point : voir le schéma `decision_arbitre.schema.json` du guide v2.1).
5. Il ne tente pas de lever l'anonymat X/Y, ni de retrouver le premier arbitre ou le lot.

## 4. Consigne à transmettre au second arbitre

Tu es second arbitre de l'adjudication du banc de compilation (développement). Pour chaque unité de
`index_phase1.md`, dans l'ordre, lis la feuille et écris puis scelle ta lecture première avant tout autre fichier. Puis,
dans l'ordre de `index_phase2.md`, décide les points listés dans `points.md` avec le guide d'adjudication v2.1, le guide
d'annotation v2.1, le journal R-1 à R-49 et O-1 à O-19. Tu ne décides que les points listés. Recopie leurs valeurs
X et Y. Écris `decisions/<id_anonyme>.json` (decision-arbitre/2). Tu ne lis rien d'autre dans le dépôt de données ; tu ne
cherches ni l'identité des annotateurs, ni celle du premier arbitre, ni le lot. Si le guide et le journal ne tranchent
pas, dis-le dans le motif et classe le point par ton meilleur jugement ; tu ne cherches pas à égaler un autre arbitre.

## 5. Comparaison

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
python3 -I outil/comparer.py --second <dossier des decisions du second arbitre> \
    --echantillon prive/echantillon.json --sortie-md comparaison.md --sortie-json comparaison.json
```

Par strate (P1, P2, P3) et pour l'ensemble non pondéré : accord sur la valeur retenue, accord sur le classement, accord
conjoint, intervalles de Wilson à 95 %, la liste des désaccords (avec la matrice des classements premier -> second).
Pour P3, une estimation ponctuelle pondérée par lot (poids = pool du lot / effectif tiré) est ajoutée. Le code de sortie
est 0 (complet), 1 (erreur d'entrée, empreinte de la décision du premier arbitre changée) ou 2 (point tiré non décidé ou
décidé hors échantillon, signalés).

**Règle de la valeur retenue.** Le champ `retenue` (X, Y, `premiere`, `nouvelle`, `les_deux`) ne désigne pas la même
lecture d'un arbitre à l'autre dès qu'il vaut `premiere` ou `nouvelle` : la comparaison est faite ainsi.

| premier arbitre / second arbitre | résultat |
|---|---|
| X ou Y des deux côtés | accord si le même |
| `les_deux` des deux côtés | accord ; `les_deux` contre autre chose : désaccord |
| X ou Y contre `nouvelle` | désaccord |
| X ou Y contre `premiere` | accord si `valeur_premiere` égale (normalisée) la valeur de X ou de Y, sinon désaccord |
| `premiere` ou `nouvelle` des deux côtés | accord si les textes (`valeur_premiere` ou `decision`) sont égaux, sinon **indéterminé** |

Les points indéterminés (deux lectures libres) sont comptés à part ; les taux sont donnés en **borne basse** (ils
comptent comme désaccords) et en **borne haute** (comme accords). Un jugement humain peut les résoudre : un fichier JSON
`{"<id_anonyme>#<indice_point>": "accord" | "desaccord"}` passé à `--jugements` ; la liste des indéterminés figure dans
la section Désaccords. Cette règle est un choix de l'outil, pas une décision de l'orchestrateur : à confirmer avant de
conclure sur la valeur retenue. L'accord sur le classement est l'égalité des deux champs `classement`.

## 6. Tests

```
cd outil && python3 -m pytest -q -p no:cacheprovider tests
```

21 tests (Wilson, règle de la valeur retenue, appariement, points manquants ou hors échantillon, empreinte du premier
arbitre, pondération de P3, allocation par lot, tirage, repérage). Une exécution de bout en bout a aussi été faite avec des
« décisions du second arbitre » égales à celles du premier : 100 % d'accord attendu, 100 % obtenu sur les 136 points.
