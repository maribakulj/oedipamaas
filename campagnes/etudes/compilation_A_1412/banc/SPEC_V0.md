# Vague 0 du plan de récupération : strates, partition et tirage de développement du banc de compilation (orchestrateur, 15/12)

Références : `fondements/PROTOCOLE_BANC.md` (§ 2, 3, 6), `recuperation/PLAN_RECUPERATION.md` (§ 4.1, 5.2), `fondements/TYPOLOGIE.md` (§ 3).
Cette spécification fixe la vague 0 : ce qui se construit **avant** toute règle de récupération et avant toute annotation.
Elle ne crée aucune référence. Le tirage de la partition scellée n'est pas fait ici : ses tailles sont une décision de
la propriétaire (bilan, F-24).

## 1. Livrables

- **Code** (Prolog, branche `claude/banc-compilation-v0`, dossier `outils/banc_compilation/`) :
  1. `strates.pl` : le détecteur de strates S1 à S23 ;
  2. `partition.pl` : l'affectation des groupes de fratrie au développement ou au scellé ;
  3. `tirage_dev.pl` : le tirage de l'échantillon de développement.
- **Données** (`/home/user/donnees/banc_compilation/`, jamais dans une branche de code) :
  - `strates/strates.tsv` : une ligne par unité, toutes les strates ;
  - `partition/groupes.tsv` : groupe → partition ;
  - `developpement/echantillon.tsv` et `developpement/MANIFESTE.json` ;
  - `SHA256SUMS.txt`.

## 2. Unité et population

- **Unité** : (notation, langue), avec la langue en `en` ou `fr`.
- **Population** : les notations qui ont un libellé dans la langue. On les lit dans `iconclass:libelle/3` de
  `/home/user/donnees/base/iconclass.pl`, après avoir vérifié l'ordre des arguments.
- **Exclusions** :
  - les gabarits « (...) » ;
  - les clés « (+…) ».
- Les lettres doublées sont gardées, dans S22.
- Le compte de la population par langue est publié, ainsi que le nombre d'unités exclues par motif.

## 3. Le détecteur de strates (`strates.pl`)

### Ce que le détecteur peut lire

- `iconclass.pl` : le libellé brut, le parent par `enfant/3`, les mots-clés ;
- `libelles_lus.pl` : la lecture `partie/7`, avec les étiquettes UPOS et les dépendances.

### Ce que le détecteur ne lit jamais

- `requetes_index.pl` ;
- `definitions_index.pl` ;
- `sujets_index.pl` ;
- un statut ou une raison de compilation ;
- le module `requetes_iconclass`.

Un test le vérifie : le fichier ne charge pas ces modules et n'y fait pas référence.

### Sortie

Pour chaque unité :
- la liste ordonnée de toutes ses strates ;
- sa **strate de tirage**, la première de la liste dans l'ordre S1 < S2 < … < S23 ;
- si aucune strate ne s'applique, `S0` (résiduel), compté et publié.

### Strate de famille iconographique

Elle est calculée aussi, sur la notation seule :
- la division, de 0 à 9 ;
- la section 11 à part ;
- dans les divisions 7 et 9, les sous-divisions 71, 73 et 92 à 98 à part.

### Critères des strates

Chaque critère est déterministe et documenté dans le code par un commentaire qui cite cette table. Les critères sont des
**heuristiques d'échantillonnage** : une erreur de strate change l'efficacité du tirage, pas la validité du banc, car
toutes les strates de chaque unité sont enregistrées. Ils sont **gelés avant le tirage**, et l'empreinte du fichier
figure au manifeste.

| strate | critère (sur le libellé de l'unité, dans sa langue) | exemples |
|---|---|---|
| S1 énumération | au moins deux groupes nominaux nus coordonnés (« , », and/et, & dans le texte) ; ni possessif, ni as/comme/en, ni verbe, ni with/avec, ni of/de entre les termes ; têtes non PROPN | « hearth and stove », « monks and nuns » |
| S2 variante | « or », « ou », « and/or », « et/ou », « alternatively », ou une parenthèse « (or …) » | « courtesan, hetaera » n'est pas détectable sans WordNet : laissé à S1 |
| S3 coordination d'entités | au moins deux noms propres (PROPN ou majuscules initiales hors début de libellé) coordonnés, sans verbe | « Scylla and Charybdis » |
| S4 composition de scène | une coordination suivie d'un complément commun (préposition de lieu, with/avec, in the background, à l'arrière-plan) | « Christ and his apostles on the Mount of Olives » |
| S5 relation entre personnages | un VERB (hors participe adjectival) ou « between », « entre », avec au moins deux participants nominaux | « dispute between St. Barbara and her father » |
| S6 personnage–objet | with/avec, holding/tenant, ou un verbe de tenue, entre un nom de personne et un nom | « woman with a child » |
| S7 possession, parenté | un déterminant possessif (his, her, their, its ; son, sa, ses, leur, leurs), « 's », ou of/de suivi d'un nom propre | « daughters of Lot », « Mercury and his children » |
| S8 personnage et notion | un nom propre coordonné à un nom d'action ou de notion (NOUN dérivé en -tion, -ment, -ance, -ité, -ion, ou nom sans déterminant) | « Christ and prayer » |
| S9 « X as Y » | « as », « en » ou « comme » suivi d'un nom, hors locutions figées (« such as », « as well as ») | « Christ as adult » |
| S10 référence textuelle | un nom de livre biblique ou une référence numérique (chiffres avec « : » ou « , ») | « Genesis 3:1 » |
| S11 ellipse | « respectively » ou « respectivement », un segment réduit à sa tête après une coordination de syntagmes prépositionnels, ou « / » entre segments | « réunion de soldats et/ou d'officiers » |
| S12 genre ou mode | un mot de la représentation : landscape(s), portrait, view of, representation(s), still life, paysage, nature morte, vue de, représentation | « landscapes » |
| S13 subdivision à nom | la notation contient « ( » + nom en majuscules + « ) » suivie d'un suffixe | 11H(PETER)5 |
| S14 « : » | un deux-points dans le libellé, hors référence numérique (S10) | « beasts of prey: lion » |
| S15 exclusion, « other » | « other », « autres », « except », « excepté », « sauf », « (in general) », « en général » | « other birds » |
| S16 numéral | un NUM ou un nombre écrit (two … twelve ; deux … douze) | « four or six » |
| S17 témoin classe simple | un seul groupe nominal, sans coordination, ni construction des strates S1 à S16 | « lion » |
| S18 témoin scène simple | un seul VERB avec ses arguments, sans coordination | « David beheads Goliath » |
| S19 aspect de gabarit de personne | la notation est une subdivision d'un gabarit de personne (11H(…), 11HH(…), 61B2(…)) dont le suffixe porte un aspect | 11H(JEROME)3 |
| S20 personne héritée | la notation descend d'une notation à nom (S13) sans répéter le nom dans son libellé | |
| S21 parenthèse | une parenthèse facultative ou qualificative dans le libellé (hors S2 et S15) | « (symbolic) » |
| S22 lettres doublées | la notation contient des lettres doublées (11HH, 25FF…) | |
| S23 « ~ » de contexte | « ~ » ou « contexte : », « context: » | |

Les critères sont tranchés dans le code là où la table laisse un choix d'implémentation : liste de mots, traitement de la
casse. Le choix est écrit dans le commentaire. Une ambiguïté de fond remonte à l'orchestrateur.

## 4. La partition (`partition.pl`)

- **Groupe de fratrie** : l'ensemble des enfants d'un même parent (`enfant/3`). Une notation sans parent forme son
  propre groupe.
- Les deux langues d'une notation sont toujours dans le même groupe. Toutes les unités d'un groupe vont dans la même
  partition.
- **Affectation** : `développement` si `h(graine, parent) mod 100 < 25`, sinon `scelle`.
  - h est une empreinte stable entre exécutions : `crypto_data_hash` en sha256 sur l'atome `graine-parent`, puis les
    8 premiers chiffres hexadécimaux lus comme un entier.
  - Graine : `20261215`, publiée dans le manifeste.
- La part effective des unités en développement est publiée, par strate et par langue.
- La partition est calculée **une fois**. Une seconde exécution doit redonner un fichier identique, octet pour octet.

## 5. Le tirage de développement (`tirage_dev.pl`)

C'est le seul composant qui lit le statut de compilation, comme **strate secondaire**.

**L'index.** C'est celui du code de main (c6745e4), donné en paramètre. Son empreinte figure au manifeste. Ni le statut
ni la raison ne sont copiés dans les fichiers destinés aux annotateurs. `echantillon.tsv` est réservé à l'orchestrateur
et aux mesures. Une feuille d'annotation, plus tard, ne contiendra que la notation et la langue.

**Les quotas, par strate de tirage × langue, dans la partition de développement :**
- 20 unités `compilee` ;
- 10 unités non `compilee`, réparties au prorata de la **raison propre primaire**, c'est-à-dire la première raison qui
  n'est ni `divergence_des_langues` ni `collision_de_soeurs` (§ 6.3 de `docs/COMPILATION_CORRECTIONS_CONSERVATRICES.md`) ;
- s'il y a moins d'unités que le quota, on les prend toutes, et le manque est publié.

**Le quota croisé F-11.** On tire en plus, dans la partition de développement, **30 unités par langue** parmi les
lignes `partielle` dont toutes les raisons sont des raisons de voisinage (`voisinage seul`), toutes strates confondues.
Une unité déjà tirée compte pour les deux quotas.

**La méthode.** Tri par `h(graine_tirage, notation-langue)` dans chaque cellule, puis prise des k premiers.
- La graine du tirage est `20261216`, distincte de celle de la partition.
- Le tirage est déterministe et rejouable.

**La sortie.** `echantillon.tsv`, avec les colonnes :
- notation, langue ;
- strate de tirage, toutes les strates ;
- famille ;
- partition ;
- statut, raison propre primaire, raisons de voisinage ;
- quota (`strate` ou `F11`).

## 6. Le manifeste

Il donne :
- la commande, la version de SWI-Prolog et le commit du code ;
- les empreintes de `iconclass.pl`, de `libelles_lus.pl`, de l'index et des trois fichiers de code ;
- les graines ;
- les effectifs : population, par strate × langue, partition, quotas atteints et manques.

## 7. Invariants et interdits

- Prolog seulement. Aucune dépendance nouvelle.
- Le détecteur ne lit aucune sortie du compilateur (§ 3).
- Rien de ce que produit la vague 0 ne modifie le compilateur, l'index, la base ou les bancs existants.
- Les références scellées existantes ne sont jamais ouvertes (`docs/ORGANISATION_AGENTS.md`, § 3), ni le jeu
  indépendant.
- La partition scellée n'est **pas tirée** : seule l'affectation des groupes est calculée.
- Pas de repli silencieux : un fichier absent ou un prédicat inattendu provoque un échec avec un message explicite.

## 8. Critères d'acceptation

- Les tests écrits d'après cette spécification passent, depuis `tests/plunit`.
  - Ils sont écrits par un autre agent que l'implémenteur.
  - Ils portent sur des faits synthétiques : des libellés et une hiérarchie jouets, sans la base.
- Deux exécutions donnent des fichiers identiques, empreintes comprises.
- Aucun groupe de fratrie n'est réparti sur deux partitions, et les deux langues d'une notation ont la même partition
  (contrôle sur les vraies données, au manifeste).

## 9. Amendement du 15/12 (orchestrateur, après la première exécution, avant toute annotation)

La première exécution montre deux défauts de **plan de sondage**. Ils ne tiennent à aucune sortie du compilateur : ils
viennent de l'imbrication des strates. Aucune unité n'a encore été vue par un annotateur. Les règles qui suivent
remplacent le § 3 là où elles le contredisent. La première exécution est conservée.

**Les strates imbriquées passent avant leur strate mère.** S19 et S20 sont des sous-ensembles de S13 : avec l'ordre
S1 < … < S23, S19 n'est jamais strate de tirage. L'ordre de tirage devient :

> S1, …, S12, **S19, S20**, S13, S14, …, S18, S21, S22, S23

La liste de toutes les strates d'une unité est inchangée.

**Les témoins sont vraiment simples.** S17 et S18 exigent en plus l'absence de S19 à S23. Les libellés simples qui
portent une parenthèse, des lettres doublées ou un « ~ » vont donc à leur strate propre.

**Lecture retenue des points laissés ouverts :**
- **S5.** Avec un verbe, il faut au moins deux participants coordonnés. Ainsi « David beheads Goliath » reste dans S18,
  conformément à l'exemple de la table.
- **Plusieurs parents.** Le groupe de fratrie est la composante connexe des parents qui partagent un enfant ; il est
  identifié par son plus petit parent. Aucune fratrie ne se trouve ainsi répartie entre deux partitions.
- **Notation sans parent.** Elle a pour groupe `racine(N)` et va dans la partition du groupe de ses enfants.
- **Unités sans lecture.** Elles sont exclues avec le motif `sans_lecture`, et ce motif est publié.
- **S0.** C'est une cellule de tirage comme les autres.
