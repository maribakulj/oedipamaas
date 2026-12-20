# Canal A⁻ : les sujets déclarés

Spécification du canal des sujets déclarés (chantier R ; registre § XIII : Q-R3, Q-R4, Q-R15, CR-LIENS ; arbitrages du
20/12, § 9, registre § XIV). Elle est fixée **avant** l'implémentation et avant toute mesure. `docs/CHANTIER_R.md`
(§ 2, § 3, § 4.3) en donne le cadre ; l'étude d'origine est `R4_architectures/PROPOSITIONS_V2.md`, § 4.1.

## 1. Objet et limites

Le canal lit ce que le document **déclare** de son sujet (le titre, le champ `sujet`) et dit quel épisode ou quel sujet
Iconclass cette déclaration désigne, avec un statut qui dit sur quoi repose la désignation. Il ne dit rien de ce que
l'image montre.

- **Non-interférence (Q-R0 (b)).** Le canal tourne dans un **processus distinct** de la commande de figure, sur
  l'entrée et, pour les correspondances, sur la sortie de figure déjà sérialisée. La sortie de figure ne lit jamais
  ce canal. Le critère X0 (0 différence de `sortie_fig`, canal présent ou absent) est rejoué.
- **Usage (Q-R4).** Données documentaires, qualifiables pour leur propre usage ; jamais des annotations de figure.
- **Aucun transfert de statut (CR-LIENS).** Une correspondance relie un code de figure et une désignation ; elle ne
  change le statut ni de l'un ni de l'autre.
- **Pas d'accomplissement présumé** (arbitrages du 20/12) : une désignation d'épisode n'est jamais une assertion sur
  l'événement figuré.
- Langage : Prolog (règle du dépôt). Le canal n'a pas besoin de K, de l'analyseur ni du noyau.

## 2. Entrée

Les lignes JSONL de la commande de figure (`docs/INTEGRATION_NOYAU.md`, § 3), dont le canal lit seulement : `id`,
`langue`, et les **déclarations** : le champ `titre` ; le champ `texte` quand le genre effectif est `titre` (F-37) ; le
champ `sujet` (chaîne, facultatif). Tout autre champ est ignoré. Une ligne sans déclaration donne une ligne de sortie
`designations: []`.

## 3. La table des désignations

Fichier de données Prolog **généré**, versionné par empreinte (`table_sujets.pl` + `table_sujets.manifeste.json`), dans
la base (jamais dans le dépôt de code : les données vont sous `/home/user/donnees/`).

- **Sources** :
  - (L1) les libellés Iconclass (CC0, `iconclass-data`, commit déclaré) des notations des divisions narratives et
    historiques : 7 (Bible), 8 (littérature), 9 (mythologie classique), 94 à 98 (histoire et légende classiques),
    11H/11HH (saints) ; forme `libelle(Langue, Chaine, Notation)` ;
  - (L2) un extrait **figé** de Wikidata (CC0) : les éléments munis d'une notation Iconclass (P1257) dans ces
    divisions, avec leurs libellés et alias fr et en ; date et requête écrites dans le manifeste.
- **Liste d'exclusion** des libellés défectueux, tirée du registre des défauts de ressource (`defauts_ressource`) :
  un libellé exclu n'entre pas dans la table ; la liste a une empreinte.
- La table **ne se construit jamais en lisant un banc** ni un texte de mesure.
- Chaque entrée garde sa provenance : source (L1 ou L2), identifiant (notation ; QID), langue, chaîne d'origine.

## 4. Normalisation déclarée

Appliquée à la déclaration et aux libellés de la table, dans cet ordre ; chaque règle a un exemple et un contre-exemple
écrits dans le code :

1. casse (minuscules) ; espaces réduits ; apostrophes U+2019 et U+02BC → U+0027 ;
2. article initial facultatif (`le`, `la`, `les`, `l'`, `the`) ;
3. retrait d'une date finale (« , vers 1603 », « , c. 1603 », « (1603) ») et de la ponctuation finale ;
4. retrait d'une parenthèse de référence finale (« (Gn 22) ») : la référence est gardée à part (§ 5).

Ne sont **pas** normalisés : le complément d'agent (« par Abraham »), le génitif saxon, les sous-chaînes. Une
déclaration qui ne correspond qu'à une partie d'un libellé passe par `designation_partielle(Regle)`, où `Regle` est
l'une des règles nommées ci-dessous, jamais par une recherche de sous-chaîne libre (contre-exemple : 92I7118) :
- `prefixe_de_titre` : la déclaration est le libellé suivi d'un complément d'agent ou de lieu (« Le Sacrifice
  d'Isaac par Abraham ») ;
- `nom_seul` : la déclaration est le seul nom propre d'un personnage de la table (« Saint Jérôme ») : désignation du
  personnage, jamais d'un épisode.

## 5. Statuts (Q-R15 (a)), du plus fort au plus faible

| statut | condition |
|---|---|
| `declare(reference(R))` | la déclaration cite la référence de l'épisode (« Gn 22 », « Genèse 22 », « Ov., Mét. X ») et la référence correspond à la notation par une table de références déclarée |
| `designe_sous_hypothese(usage_conventionnel)` | la forme normalisée égale un libellé de L1 ou de L2 |
| `designe_sous_hypothese(usage_conventionnel, designation_partielle(Regle))` | une règle du § 4 s'applique |
| `ambigu(Liste)` | plusieurs notations également désignées : toutes gardées, aucune choisie |
| `non_resolu` | rien |

Aucun de ces statuts n'est sur l'échelle de la figure ; aucun ne vaut `etabli`. Il n'existe pas de statut `designe`
sans hypothèse (Q-R15 : un usage conventionnel n'est pas une déduction ; un titre peut être métaphorique).

## 6. Sortie

Une ligne JSONL par document, schéma fermé, validée avant écriture (comme la commande de figure) :

```
{"canal": "sujets", "protocole_sujets": "1.0", "document": <id>,
 "designations": [{"id": "<document>/sujet/<n>", "declaration": "titre"|"titre_texte"|"sujet",
                   "chaine": <la déclaration telle quelle>, "forme_normalisee": <chaîne>,
                   "statut": <terme du § 5 sérialisé>, "notations": [<notation>...],
                   "provenance": [{"source": "iconclass"|"wikidata", "id": <notation ou QID>, "langue": ..,
                                   "libelle": <chaîne de la table>}...],
                   "regles": [<règles de normalisation appliquées>]}],
 "versions": {"table": <empreinte>, "exclusions": <empreinte>, "regles": <empreinte du code>}}
```

Plus un manifeste de lot (comptes par statut, empreintes).

## 7. Correspondances (CR-LIENS)

Outil séparé, en aval : il lit une sortie de figure et une sortie de sujets du même lot (même `document`) et écrit
`correspondance(IdFigure, IdSujet, Relation, Calcul)`, où `IdFigure` est `<document>/fig/<n>` (rang du code dans la
sortie de figure), et `Relation` ∈ `meme_code`, `code_plus_general` (le code de figure est un ancêtre de la notation
désignée), `code_plus_specifique`, `sans_rapport_etabli`. Le calcul est la seule hiérarchie d'Iconclass (préfixes de
notation, clés comprises). Une correspondance ne change aucun statut.

## 8. Critères d'acceptation (fixés avant l'implémentation)

- S1. **Processus séparé** : la commande de figure ne charge aucun module du canal (`prolog_xref` sur ses imports) ;
  X0 : `sortie_fig` identique à l'octet, canal lancé ou non, table vide, permutée ou mutée.
- S2. **Statuts** : aucun `declare` sans référence ; aucune désignation sans l'hypothèse `usage_conventionnel` ;
  `nom_seul` ne désigne jamais un épisode ; `ambigu` garde toutes les notations.
- S3. **Normalisation** : chaque règle a un test positif et un contre-exemple ; une sous-chaîne seule ne désigne rien.
- S4. **Sortie** : schéma fermé validé ; identifiants stables (même lot, même sortie à l'octet ; X8) ; provenance non vide
  pour toute désignation.
- S5. **Correspondances** : sur un lot construit à la main, les quatre relations ; aucune modification des fichiers
  d'entrée.
- **X-norm (mesure, après l'implémentation)** : corpus hors banc, figé avant la mesure : un extrait Wikidata (œuvres
  dont le « sujet principal » P921 est un élément muni de P1257 dans les divisions du § 3), n ≥ 200 tirés par une graine
  fixée, plus au moins 20 **témoins métaphoriques** écrits avant (titres qui reprennent un nom d'épisode sans le figurer,
  par exemple « Le Sacrifice d'Isaac » pour une photographie de rue). Critères : 0 `declare` et 0 désignation sans
  hypothèse sur un témoin (S2) ; précision contre P921 (référence bruitée, déclarée ; source commune Wikidata déclarée),
  avec l'intervalle de Wilson ; rappel ; publiés sans seuil (le seuil de rétention de Q-R4 (c) n'est pas fixé).
