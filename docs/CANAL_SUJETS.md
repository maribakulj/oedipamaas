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
  - (L1v, facultative ; § 7 ter, D18) la ressource déclarée des variantes de nom attestées par Iconclass ; sans elle, la
    table ne change pas ;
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
                   "provenance": [{"source": "iconclass"|"wikidata"|"iconclass_variante",
                                  "id": <notation, QID ou ligne de L1v>, "langue": ..,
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

## 7 bis. Précisions du 20/12 (orchestrateur), avant la réconciliation des tests

- **L2 sans titres d'œuvres.** L'extrait Wikidata des éléments munis de P1257 est dominé par des œuvres (environ
  24 000 peintures), dont le libellé est un titre, non un nom de sujet. La table ne garde de L2 que les éléments qui ne
  sont pas des œuvres : un élément instance (P31) d'une classe d'œuvre (liste fermée écrite dans le manifeste :
  peinture, dessin, estampe, sculpture, fresque, vitrail, tapisserie, manuscrit enluminé, miniature, relief, icône,
  retable, gravure, photographie) est exclu et compté.
- **Hiérarchie des correspondances.** X est ancêtre de Y si Y commence par X, sauf si X finit par une lettre et que Y
  continue par la même lettre (lettre doublée : `11H` et `11HH` sont frères) ; une clé entre parenthèses (« 11H(JEROME) »)
  ne préfixe pas une autre clé (« 11H(JEROME OF PRAGUE) »).
- **Options de `construire_table.pl`.** `--defauts`, `--date-extrait`, `--requete-extrait` sont facultatives ; leur
  absence est écrite explicitement dans le manifeste (`null`, « aucune liste d'exclusion »), jamais remplacée par une
  valeur. `--table` reste obligatoire pour la commande du canal.
- **Statut sérialisé** : une chaîne, le terme Prolog écrit en forme canonique (`designe_sous_hypothese(usage_conventionnel,
  designation_partielle(prefixe_de_titre))`).
- **Correspondances** : JSONL `{id_figure, id_sujet, relation, calcul}` ; rang de figure compté à partir de 1 ; une
  désignation `ambigu` donne une ligne par notation ; `non_resolu` donne une ligne `sans_rapport_etabli`.
- **X0** : identité de `sortie_fig` hors `couts_ms` (durées).
- **X-norm** : le réservoir P921 de la spécification ne compte que 67 titres. Il est élargi, avant toute mesure, aux
  œuvres d'art visuel de toute classe dont P921 **ou** P180 (« dépeint ») pointe vers un élément des divisions du § 3 ;
  la référence reste l'ensemble de ces sujets (P921 et P180 séparés dans la clé) ; n cible 200, sinon le maximum, dit.
  Les titres égaux à un libellé de L2 sont comptés à part (circularité).

## 7 ter. Décisions du 20/12 (orchestrateur) après la revue ciblée de A⁻

Arbitrages de l'orchestrateur sur les constats de la revue (B1 à B3, C1 à C5, lectures b, g, h). Ils précisent le § 4,
le § 5 et le § 7 bis dans le sens prudent et l'emportent sur le § 9 là où ils diffèrent. La mesure X-norm faite sur la
table v2 est gardée telle quelle.

- **D1 (B1, lecture b). Un nom de personnage ne désigne jamais un épisode.** Si la forme normalisée égale un nom de
  personnage de la table (clé Iconclass d'une notation `11H(NOM)` ou `11HH(NOM)`, ou libellé L1 ou L2 d'une telle
  notation, la notation de personnage elle-même et non une notation qui la prolonge), seules des notations de
  personnage sont retenues : `designation_partielle(nom_seul)` s'il y en a une, `ambigu` entre personnages s'il y en a
  plusieurs. Toute autre notation qui porterait le même libellé (un épisode, une scène, `83(...)`) est écartée pour
  cette déclaration. La règle s'applique avant l'égalité de libellé.
- **D2 (lecture b, portée de « seul nom propre »).** Pour la seule comparaison avec les noms de personnage : un préfixe
  initial `saint`, `sainte`, `st`, `st.`, `ste` est retiré, et les accents sont ôtés des deux côtés (« Saint Jérôme »,
  « Saint Jerome » → `jerome`, égale la clé `JEROME`). La provenance d'une égalité avec la clé porte la langue de la
  déclaration (fr ou en ; le schéma du § 6 n'admet pas d'autre valeur), la source `iconclass` et la clé comme libellé.
- **D3 (B3). Référence nue.** Une déclaration entière lue comme référence (« Daniel 6 ») ne vaut `declare` que pour la
  déclaration `sujet`. Dans `titre` et `titre_texte`, seule une parenthèse de référence finale (règle 4 du § 4) compte ;
  une référence nue y est traitée comme une chaîne ordinaire.
- **D4 (C1). Conflit entre référence et libellé.** Si la forme restante, après retrait de la parenthèse de référence,
  désigne des notations dont aucune n'est égale, ancêtre ou descendante d'une notation de la référence, il n'y a pas de
  `declare` : le statut est `ambigu` sur l'union des notations. `declare` exige une forme restante vide, non
  désignante, ou compatible.
- **D5 (C2, lecture g). L2 ne garde que des notations de L1.** Une ligne L2 dont la notation est absente de L1 (modèle
  `(+…)`, casse non canonique, notation inconnue) est exclue et comptée par motif au manifeste.
- **D6 (B2, lecture h). Classes d'œuvre fermées par sous-classes.** Un élément est une œuvre si l'une de ses classes P31
  est égale ou sous-classe (P279*) d'« œuvre d'art visuel » (Q4502142) ou de l'une des 17 classes de la liste du
  § 7 bis. La liste des classes d'œuvre effectivement rencontrées dans l'extrait est calculée une fois par une requête
  reproductible, figée dans un fichier avec son empreinte, et passée à `construire_table.pl` par
  `--classes-oeuvre FICHIER` ; le manifeste de table écrit le fichier, son empreinte et les comptes par classe. Sans
  l'option, la liste intégrée de 17 QID s'applique et le manifeste l'écrit (« liste intégrée, P31 direct »). La liste
  se fixe d'après l'extrait seul, jamais d'après les résultats d'une mesure.
- **D7 (C3). Correspondances.** Deux lots sans document commun : erreur, code 2, rien n'est écrit. Les figures en
  erreur ou sans code sont comptées au manifeste.
- **D8 (C4). Entrées protégées.** Chaque commande refuse (code 2) une sortie, ou un manifeste de sortie, dont le chemin
  réel est celui d'une de ses entrées. L'empreinte d'entrée du manifeste est calculée avant toute écriture.
- **D9 (R1). `ambigu` garde son fondement** : les règles appliquées (`regles`) et la référence lue, s'il y en a une,
  restent dans la sortie.
- **D10 (R2). Hiérarchie** : une notation suivie d'une seconde clé (`25F23(LION)(+12)`) descend de `25F23(LION)`.
- **D11 (R5 à R7).** `--requete-extrait` désigne le fichier de requête de l'extrait ; le manifeste de table en porte le chemin et le sha256 ; un test vérifie la
  liste intégrée contre le manifeste v2 de l'extrait ; les documents dont un texte est ignoré faute de genre sont
  comptés au manifeste de lot.
- **D12 (contre-revue, N1). Personnage et référence en conflit.** L'`ambigu` de D4 dont le fondement contient
  `nom_seul` et une référence est valide : la contrainte « notations de personnage seulement » du validateur ne vaut
  que pour un fondement réduit à `nom_seul`.
- **D13 (contre-revue, N2).** Un segment que l'étape « personnage » (D1, D2) reconnaît n'est jamais candidat à
  `prefixe_de_titre` : « Helena by Rossetti », « Saint Luc par Rubens » ne désignent que le personnage, par `nom_seul`
  avec la règle `prefixe_de_titre` notée, ou rien.
- **D14 (contre-revue, P1). L2 par règle positive.** La fermeture par classes d'œuvre (D6) laisse surtout des œuvres
  (éléments sans P31, séries, cycles, autels). L2 ne garde désormais qu'un élément dont une classe P31 est égale ou
  sous-classe (P279*) d'une racine de sujet : être humain (Q5), personnage mythologique (Q4271324), personnage de
  fiction (Q95074), divinité (Q178885), événement (Q1190554), thème artistique (Q1406161). Un élément sans P31 est
  exclu. L'exclusion par classes d'œuvre (D6) s'applique en plus. La liste des classes de sujet rencontrées est
  calculée d'après l'extrait seul, figée avec son empreinte et passée par `--classes-sujet FICHIER` (même format que
  `--classes-oeuvre`) ; le manifeste écrit le fichier, l'empreinte et les comptes. Sans l'option, aucune règle positive
  ne s'applique et le manifeste le dit.
- **D15 (contre-revue, P2).** L'abréviation `act` est retirée de la table déclarée des références (« Othello (Act 2) ») ;
  `acts`, `ac` et les formes françaises restent.
- **D16 (contre-revue, R-c, R-e).** Le manifeste de table compte les éléments gardés sans P31 ; un échec ne laisse
  aucun fichier `.partiel`.
- **D17 (orchestrateur, 22/12, application de l'option la plus prudente de la revue 3). Segment-personnage et référence.**
  Dans la confrontation de D4, un **segment-personnage** compte comme un segment désignant autre chose. C'est un segment
  suivi d'un complément d'agent ou de lieu au sens du § 4 (la découpe de `prefixe_de_titre`) que l'étape « personnage »
  (D1, D2) reconnaît, même si D13 n'en tire aucune désignation d'épisode ; sa désignation est celle que cette étape donne
  au segment. « Helena by Rossetti (Gn 22) » a ainsi le statut, les notations et la provenance de « Helena (Gn 22) ».
  Hors de la confrontation, D13 est inchangé. La règle ne peut que faire descendre un statut.
- **D18 (orchestrateur, 22/12 ; spécification SPEC_CORRECTION_L1V v0.5, amendements de la revue, précisions du
  § 3 ter et adjudications du § 3 quater). Variantes de nom attestées par Iconclass (L1v).**
  - **Défaut corrigé.** Les variantes qu'un libellé Iconclass donne entre parenthèses (« Vaast ou Vedastus (Vedast, Waast,
    Gast) ») ne désignaient rien seules.
  - **Source.** Une ressource versionnée, figée et revue (`variantes_iconclass_v0_1.tsv`, hors dépôt), jamais une règle
    d'extraction des parenthèses. Colonnes : `notation`, `langue`, `forme`, `libelle_source`, `classe` (V seulement),
    `fondement`, `version_iconclass` (`iconclass/data@<commit>`). Elle entre dans la construction par
    `--variantes-l1v FICHIER` ; le manifeste de table publie son chemin, son sha256, sa version et les comptes. Fichier
    absent, mal formé (en-tête, champ vide, langue hors fr/en, classe autre que V, forme vide après normalisation, deux lignes
    de même notation, langue et forme normalisée quel que soit le libellé source, aucune ligne) ou d'une autre version que L1 (commit inconnu compris) : erreur, rien n'est écrit. Une notation
    absente de L1, ou un couple notation × langue du registre des défauts : la ligne est comptée, listée au manifeste et
    ignorée. Sans l'option, la table, son manifeste et les désignations sont ceux d'avant.
  - **Règle.** À l'étape de l'égalité (§ 9, « Ordre de décision »), la forme normalisée de la déclaration (§ 4) égale la
    forme normalisée d'une variante de la langue du document : la notation est candidate, au même titre qu'un libellé de L1
    ou de L2.
  - **Plafond.** Une désignation qui repose sur L1v vaut au plus `designe_sous_hypothese(usage_conventionnel)` : jamais
    `declare`, jamais un statut plus fort qu'un alias L2.
  - **Union.** Les notations candidates d'une forme sont l'union de celles de L1, L2 et L1v, provenances distinctes ;
    plusieurs : `ambigu`. Une variante égale au libellé L1 entier d'une autre notation donne `ambigu` sur les deux.
  - **Pas de montée par L1v (§ 3 ter).** La désignation des étapes 2 à 4 (`prefixe_de_titre` compris) est établie sans
    L1v ; L1v s'y ajoute ensuite. Si elle apporte une notation nouvelle : `ambigu` sur l'union, fondements réunis (par
    exemple `nom_seul` et `usage_conventionnel`, valide par D12 ; ou `prefixe_de_titre` et `usage_conventionnel`). Si
    elle ne vise que des notations déjà désignées, elle n'ajoute que sa provenance : statut et notations sont inchangés,
    et une désignation partielle ne devient jamais `usage_conventionnel`. L1v ne désigne seule qu'une forme que les
    étapes 2 à 4 ne désignent pas.
  - **Personnages.** L1v n'est jamais une clé de personnage : elle ne déclenche ni D1, ni D2, ni `nom_seul`. Quand
    l'étape « personnage » désigne la notation de la variante parce que la forme égale sa clé, la désignation est
    inchangée, provenance comprise. Quand elle la désigne par un libellé ou un alias (`usage_conventionnel`), la
    provenance L1v s'ajoute, comme à l'étape de l'égalité. Quand la variante apporte une autre notation : union.
  - **Étape 4.** L1v n'est pas un libellé de `prefixe_de_titre` : une variante suivie d'un complément ne désigne rien hors
    de la confrontation avec une référence.
  - **Provenance.** `e(iconclass_variante, Ligne, Langue, Forme, Notation)` ; `Ligne` est le numéro de ligne du fichier
    L1v (l'en-tête est la ligne 1), `Forme` la variante telle qu'écrite. Dans la sortie : `source` `iconclass_variante`,
    `id` le numéro de ligne, `libelle` la forme.
  - **Confrontation D4 et D17.** La désignation par L1v est confrontée à la référence, à part des autres désignations, et
    seulement pour conduire à `ambigu`. Une notation incompatible ne compte que si L1v l'APPORTE, c'est-à-dire si elle est
    absente des désignations confrontées sans L1v (§ 3 quater) : une seule suffit, même si d'autres notations de l'union
    sont compatibles. Le résultat est alors `ambigu` sur l'union de la référence, des désignations confrontées et des
    désignations L1v ; le fondement réunit les leurs : `usage_conventionnel` et `reference(R)`, et aussi, selon les
    désignations confrontées, `designation_partielle(prefixe_de_titre)` ou `designation_partielle(nom_seul)`. Une variante
    qui ne vise que des notations déjà présentes sans L1v ne change pas le statut : le statut ne dépend que des notations,
    jamais de la seule présence d'une provenance L1v. Quand la référence l'emporte et que L1v n'apporte aucune notation
    incompatible, la sortie est inchangée, provenance comprise ; quand il y a déjà conflit, la règle « pas de montée »
    s'applique (notation nouvelle : union ; sinon provenance seule). L1v ne rachète jamais une désignation incompatible. Un
    segment égal à une variante, suivi d'un complément, compte comme un segment-personnage : « Waast by Rubens (Gn 22) » a
    le statut de « Waast (Gn 22) ».
  - **Chargement refusé.** Après l'échec du chargement d'une table, aucune variante de cette table, ni d'une table
    antérieure, ne reste active. La règle ne porte que sur les variantes : après une erreur détectée avant la lecture de la
    table (fichier, manifeste, empreinte), les autres faits d'une table antérieure restent chargés, sans ses variantes.
  - **Limite de la sortie.** Une entrée de provenance `iconclass_variante` ne porte pas la notation visée (`id` est le
    numéro de ligne ; le schéma n'est pas changé). Dans un `ambigu`, on ne rattache la variante à sa notation qu'avec la
    ressource L1v, dont le manifeste de table publie le sha256. Les entrées `wikidata` ont la même limite.
- **Reste noté, non corrigé (R3).** `prefixe_de_titre` lit toute majuscule d'un titre anglais comme un nom propre
  (« … by Night »). La désignation reste sous hypothèse ; le point sera mesuré avant d'être changé.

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

## 9. Mise en œuvre

Code : `oedipamaas/sujets/` (Prolog ; un processus distinct de la commande de figure, qui ne charge aucun de ces fichiers : S1). Tests :
`tests/plunit/test_sujets_impl.pl` (tests du développeur, sur données synthétiques ; ils ne remplacent pas les tests de spécification). Le
§ 7 ter l'emporte sur ce paragraphe là où ils diffèrent : ce paragraphe en suit la lettre.

| fichier | rôle |
|---|---|
| `commande_sujets.pl` | `swipl oedipamaas/sujets/commande_sujets.pl --entree E.jsonl --sortie S --table DOSSIER` : écrit `S` et `S.manifeste.json` (le chemin donné plus `.manifeste.json`) ; code 2 si l'entrée est fautive, la table absente ou incohérente, une ligne non conforme (rien n'est alors écrit à la place de `S`), ou si `S`, `S.manifeste.json` (ou leurs fichiers `.partiel`) est le fichier d'une entrée, la table comprise (D8) |
| `construire_table.pl` | `--sortie DOSSIER --extrait-l2 F.jsonl [--iconclass DOSSIER] [--commit-iconclass SHA] [--date-extrait D] [--requete-extrait F] [--classes-oeuvre F.json] [--classes-sujet F.json] [--defauts defauts_ressource.pl] [--variantes-l1v F.tsv]` (`--wikidata` est un synonyme de `--extrait-l2`) : l'extrait porte `qid`, `notation`, `langue`, `libelle`, `type` et, facultativement, `classes` (QID P31) ; écrit `table_sujets.pl` et `table_sujets.manifeste.json` (DOSSIER sous `/home/user/donnees/`, refusé s'il est dans le dépôt ; code 2 si une sortie est un des fichiers d'entrée, D8 ; `--classes-sujet` : D14, voir « L2 » ; `--variantes-l1v` : D18) |
| `correspondances.pl` | `--figure F.jsonl --sujets S.jsonl --sortie C` : § 7 ; écrit `C` (une ligne par correspondance : `id_figure`, `id_sujet`, `relation`, `calcul`) et `C.manifeste.json` ; un document d'un seul côté ne donne rien et est listé au manifeste ; deux lots sans aucun document commun, ou une sortie qui est une entrée : code 2, rien n'est écrit (D7, D8) |
| `normalisation_declaree.pl`, `references.pl`, `references_declarees.pl` | § 4 (chaque règle : exemple et contre-exemple en commentaire et en test) ; la lecture des références et la table déclarée des abréviations (livres bibliques fr/en, Ovide, Métamorphoses) ; le repli des accents et le préfixe de saint, pour la seule comparaison avec les noms de personnage (D2) |
| `designation.pl`, `table_sujets_lecture.pl`, `entree_sujets.pl`, `schema_sujets.pl`, `canal_sujets.pl` | statuts du § 5, chargement de la table, lecture des déclarations, validateur du schéma fermé (D12 : la contrainte « notations de personnage seulement » ne vaut que pour un fondement réduit à `nom_seul`), lot |
| `calcul_correspondances.pl`, `construction_table.pl`, `commun.pl` | calcul des relations, construction de la table, JSON à clés ordonnées, empreintes, protection des entrées |

Lectures retenues là où le texte des § 1 à 8 et du § 7 ter laisse un choix (toutes les plus prudentes) :

- **Ordre de décision** (premier qui désigne) : référence ; nom de personnage (D1, D2) ; égalité de forme normalisée avec un libellé L1 ou L2
  (§ 5) ou une variante L1v (D18) ; `prefixe_de_titre` ; `non_resolu`. La référence est confrontée à la forme restante (D4) : voir « Table des références ».
- **Personnage** (D1, D2) : une notation `11H(NOM)` ou `11HH(NOM)`. Un nom de personnage est la clé Iconclass (comparée pliée : minuscules,
  accents ôtés des deux côtés, et, du côté de la déclaration, un préfixe initial `saint`, `sainte`, `st`, `st.`, `ste` retiré) ou un libellé
  L1 ou L2 de cette notation elle-même (jamais d'une notation qui la prolonge). Quand la forme est un nom de personnage, seules des notations
  de personnage sont retenues : une égalité avec une clé donne `designation_partielle(nom_seul)` (`ambigu` entre personnages s'il y en a
  plusieurs) ; une égalité avec un libellé seulement (un alias complet : « Jérôme de Stridon ») donne `usage_conventionnel` sur les personnages
  seuls (le test d'acceptation `le_nom_complet_de_l_alias_wikidata_designe_le_personnage` l'exige). La provenance d'une égalité avec une
  clé porte la langue de la déclaration, la source `iconclass`, la clé comme libellé ; sans langue de document, une entrée par langue (fr, en).
  Aucune provenance ne porte plus « mul » (le validateur le refuse). Les personnages bibliques (71H…) n'en sont pas.
- **L2** (§ 7 bis, D5, D6). Les lignes de L2 sont gardées si la langue est fr ou en, la notation est dans les divisions, l'élément n'est pas une
  œuvre et la notation est une notation de L1 (avant exclusion par défaut ; un modèle `(+…)`, une casse non canonique, une notation inconnue
  sont donc exclus). **D14, `--classes-sujet FICHIER`** (même format que `--classes-oeuvre` : JSON, clé `classes`, liste d'objets dont la clé
  `qid` est lue ; le fichier clôt déjà les sous-classes, le constructeur ne calcule pas P279*) : un élément n'est gardé que si une de ses classes
  P31 (l'union des `classes` de ses lignes) est dans le fichier ; un élément sans P31 (`classes` absent ou liste vide sur toutes ses lignes) est
  exclu ; l'exclusion des œuvres (D6) s'applique en plus (un élément qui a une classe de sujet et une classe d'œuvre est exclu). Ordre des
  rejets d'une ligne : langue, divisions, œuvre, classe de sujet, notation absente de L1 (D5) : une ligne rejetée par la règle de sujet n'est donc
  pas comptée dans `notation_absente_de_l1`. Sans l'option : aucune règle positive, écrit au manifeste. Un fichier absent, illisible, sans clé
  `classes`, vide, ou dont un objet n'a pas de `qid` : erreur, code 2, rien n'est écrit ; le fichier ne peut pas être une sortie (D8). Un élément est une œuvre si une de ses lignes porte `classes` rencontrant la liste des classes d'œuvre : la liste intégrée
  de 17 QID (P31 direct) sans l'option `--classes-oeuvre` ; la liste du fichier avec elle (le fichier clôt déjà les sous-classes : le
  constructeur ne calcule pas P279*). Les lignes d'un élément-œuvre sont toutes exclues. Les comptes sont écrits au manifeste, par motif
  (`l2_rejetees` : langue, divisions, œuvre, notation absente de L1) et par classe, avec l'origine de la liste (« liste intégrée, P31 direct »
  ou le fichier), son chemin, son sha256 et son nombre de classes (`sources.wikidata.classes_oeuvre`). Règle de sujet (D14) : `sources.wikidata.classes_sujet`
  (`origine`, `fichier`, `sha256`, `nombre` ; sans l'option, `origine` vaut « aucune règle positive… » et les trois autres `null`) et, dans `comptes`,
  `l2_rejetees.element_sans_classe_de_sujet` (lignes), `l2_elements_exclus_faute_de_classe_de_sujet` (éléments qui ont une P31, aucune de sujet),
  `l2_elements_exclus_sans_p31` (disjoint du précédent), `l2_elements_sujet_et_oeuvre_exclus` (informatif : une classe de chaque sorte, exclus par D6)
  et `l2_elements_gardes_par_classe_de_sujet` (un élément à plusieurs classes de sujet compte dans chacune) ; ces quatre comptes valent `null` sans
  l'option (sans objet). Les éléments considérés sont ceux qui ont au moins une ligne autrement retenue (fr ou en, dans les divisions). D16 :
  `comptes.l2_elements_gardes_sans_p31` compte, avec ou sans l'option, les éléments gardés sans aucune P31 (toujours 0 avec l'option). Un extrait sans `classes` est accepté,
  le manifeste le dit (`sources.wikidata.classes_extrait`). Un ensemble vide (aucun libellé L1, aucune ligne L2) n'est pas une erreur (la table
  vide sert à X0) mais est écrit au manifeste (`avertissements`). Sans `--commit-iconclass`, le commit est celui du dépôt git du dossier
  Iconclass s'il en est la racine, sinon `null`. `--requete-extrait` désigne le FICHIER de la requête de l'extrait (D11) : le manifeste écrit son chemin absolu et son
  sha256 hexadécimal (`sources.wikidata.requete` : `{chemin, sha256}`, `null` sans l'option) ; un fichier absent est une erreur (code 2). L'ancienne
  option `--fichier-requete` est supprimée (option inconnue, code 2). La construction est en O(n log n) (arbres d'appartenance).
- **Table des références.** Les abréviations sont déclarées à la main (`references_declarees.pl`) ; D15 : `act` (singulier) n'est plus une abréviation des Actes des Apôtres
  (« Othello (Act 2) » est un numéro d'acte de théâtre) ; il reste `ac`, `actes` et `acts` (« Ac 2 », « Actes 9:3-5 », « Acts 12 ») ; l'association référence → notation est
  calculée à la construction : une notation n'est associée à « Gn 22 » que si son libellé Iconclass cite la même référence (même livre,
  même chapitre ; mêmes versets si la déclaration en cite). Une référence qui désigne une seule notation donne `declare(reference(R))`
  (R : forme canonique, « genesis 22 ») ; plusieurs notations donnent `ambigu(Liste, [reference(R)])` ; aucune : la déclaration retombe sur
  les autres statuts. Une déclaration entière lue comme référence (« Genèse 22 ») ne vaut que pour la déclaration `sujet` (D3) ; dans `titre`
  et `titre_texte`, seule la parenthèse finale compte. Quand une forme reste après le retrait de la parenthèse et qu'elle désigne quelque chose
  (personnage, égalité, `prefixe_de_titre`), la référence l'emporte si une des notations désignées est égale, ancêtre ou descendante d'une
  notation de la référence ; sinon le statut est `ambigu` sur l'union des notations (D4). Une forme vide ou non désignante laisse le `declare`.
  D17 : quand ni le nom de personnage ni l'égalité de libellé ne désignent la forme entière, les segments-personnages sont confrontés avec la
  désignation de `prefixe_de_titre`, s'il y en a une ; une seule désignation incompatible suffit, et l'union garde alors les notations de la
  référence et de toutes les désignations confrontées. Une forme entière désignée (« Paul à Rome », libellé) n'est pas découpée (ordre de
  décision ci-dessus).
- **Statut `ambigu`** (D9) : `ambigu(Liste, Fondement)` ; `Fondement` est la liste triée, sans doublon, de ce qui fonde la désignation :
  `usage_conventionnel` (égalité de libellé), `designation_partielle(Regle)` (`prefixe_de_titre`, `nom_seul`), `reference(R)` (la référence
  lue). Plusieurs éléments quand une référence et un libellé se contredisent (D4). Les règles de normalisation appliquées restent dans le champ
  `regles`. Le validateur lit encore la forme sans fondement, `ambigu(Liste)`, d'un fichier de sujets plus ancien, mais la commande ne l'écrit plus.
  D12 : un `ambigu` dont le fondement contient `nom_seul` ET autre chose (la référence en conflit de D4 : « Saint Paul (Acts 9) » donne le
  personnage plus les épisodes de la référence) est valide, les notations n'étant pas toutes des personnages ; la contrainte « personnages seulement »
  ne vaut que pour un fondement réduit à `[designation_partielle(nom_seul)]`.
- **`prefixe_de_titre`** : libellé entier (jamais un personnage) suivi d'un connecteur (par, by, à, au, aux, at, in, dans) et d'un nom propre (mots à majuscule).
  D13 : un segment que l'étape « personnage » reconnaît (clé, préfixe de saint et accents compris, ou libellé d'une notation de personnage) n'est
  jamais candidat : « Helena by Rossetti », « Saint Lazarus by Rubens » ne désignent rien (`non_resolu`) : ni le personnage, ni une scène, ni une
  notation qui prolonge le personnage. **Forme retenue : rien, non `nom_seul` avec la règle `prefixe_de_titre` notée.** Raisons : (1) c'est le
  comportement déjà testé de « Saint Jérôme par Rubens » (`non_resolu`) ; (2) `nom_seul` suppose que la déclaration EST le nom ; un
  complément d'agent est un reste que la forme n'explique pas, et le § 5 n'a pas de statut pour « nom plus complément » ; (3) cela évite un
  statut à deux règles, que le schéma fermé ne prévoit pas ; (4) une abstention coûte du rappel, jamais un faux positif. Le point reste
  ouvert à l'orchestrateur : il se changerait en ajoutant une branche dans `par_prefixe` qui rendrait le personnage.
- **Langue** : avec un champ `langue`, seuls les libellés de cette langue sont comparés ; sans lui, les deux. Les clés de personnages n'ont pas de langue.
- **Déclarations** : `titre` (champ `titre`), `titre_texte` (champ `texte` de genre `titre`, omis s'il est identique au titre) et `sujet` ;
  comme la commande de figure les rend (chaînes sans espaces de bord) ; le genre effectif est le champ `genre` (le réglage
  `--genre` de la commande de figure n'existe pas ici). Un document dont le champ `texte` (non vide) n'est pas lu faute de champ `genre`
  est compté au manifeste de lot (`documents_texte_ignore_sans_genre` : D11). Une ligne d'entrée fautive arrête le lot sans rien écrire (le
  schéma fermé de sortie n'a pas de ligne d'erreur).
- **Correspondances** : hiérarchie du § 7 bis (lettre doublée, clés ; une notation suivie d'une seconde clé descend de la première :
  `25F23(LION)(+12)` descend de `25F23(LION)`, D10) ; une ligne par couple (code de figure, désignation) et par notation reliée ;
  `sans_rapport_etabli` si aucune ne l'est (y compris `non_resolu`). Les figures en erreur (champ `erreur` non nul) et les figures sans code
  sont comptées au manifeste (`figures_en_erreur`, `figures_sans_code`) ; deux lots sans document commun sont une erreur (D7).
- **Fichiers `.partiel`** (D16) : chaque fichier est écrit sous `<fichier>.partiel`, renommé à la fin normale (`ecrire_fichier_atomique/2`, `commun.pl`) ;
  sur échec ou erreur, quelle qu'en soit la cause (ligne non conforme, renommage impossible, erreur d'écriture), le `.partiel` est supprimé avant que
  l'échec ou l'erreur ne soit rendu : aucune des trois commandes (`commande_sujets.pl`, `correspondances.pl`, `construire_table.pl`) n'en laisse. Un fichier
  déjà écrit auparavant n'est pas touché.
- **Entrées protégées** (D8) : le chemin réel (`same_file/2` : chemins absolus, liens symboliques et physiques) de chaque sortie, de son
  manifeste et de leurs fichiers `.partiel` est comparé à ceux des entrées avant toute écriture ; l'empreinte d'entrée du manifeste est
  calculée avant l'écriture.
- **Divisions de la table** : préfixes `7`, `8`, `9` (qui contient 94 à 98), `11H` (qui contient `11HH`) ; les modèles `(...)`, les fichiers de clés et les libellés vides sont ignorés et comptés au manifeste.

## 10. État au 20/12 : mesures et limites

**Revues.** Trois revues ciblées (auditeur sémantique) : la première (3 bloquants : B1 à B3) et la contre-revue
(N1, N2) ont conduit aux décisions D1 à D16 (§ 7 ter) ; la troisième conclut « intégrable », sans point bloquant.
Tests : acceptation 257 (+9 sous-tests, écrits d'après la spécification, sans lecture du code), développeur 239.

**Tables** (`/home/user/donnees/sujets/`, hors dépôt) : v1 (L2 entier, 20 341 éléments), v2 (17 classes d'œuvre en
P31 direct, 952), v3 (classes d'œuvre fermées par P279*, 144), v4 (règle positive D14, 10 éléments L2 ; table de
référence). Listes de classes figées : `classes_oeuvre_2026-12-20.json` (70 classes), `classes_sujet_2026-12-20.json`
(17 classes), produites par `outils/sujets/acquisition_wikidata.py` (Python : acquisition réseau de données externes,
hors moteur ; rejeu hors ligne identique à l'octet).

**X-norm** (180 titres d'œuvres Wikidata, référence P921 ou P180 dans les divisions du § 3, graine `xnorm_2012_v2` ;
cible 200 non atteinte ; protocole figé avant la mesure ; détail et sorties archivés). Ligne principale : 164 titres
non circulaires ; IC de Wilson à 95 %.

| table, canal | désignés | précision stricte | rappel strict |
|---|---|---|---|
| v1, e702ecb7 | 12 | 7/12 = 58,3 % [31,9 ; 80,7] | 4,3 % [2,1 ; 8,6] |
| v2, e702ecb7 | 6 | 4/6 = 66,7 % [30,0 ; 90,3] | 2,4 % [0,9 ; 6,1] |
| v3, 7d59f3bf | 5 | 3/5 = 60,0 % [23,1 ; 88,2] | 1,8 % [0,6 ; 5,2] |
| v4, 7d59f3bf | 3 | 2/3 = 66,7 % [20,8 ; 93,8] | 1,2 % [0,3 ; 4,3] |

Témoins métaphoriques (28) : S2 tenu dans toutes les configurations (aucun `declare`, aucune désignation sans
hypothèse) ; 13 sont désignés sous hypothèse avec v4, ce que le § 5 admet (un titre peut être métaphorique).

Lecture : le canal est très prudent (161 titres sur 164 `non_resolu` avec v4) ; un titre d'œuvre égale rarement un
libellé d'Iconclass. L'apport de L2 après exclusion des œuvres est presque nul. Aucun seuil de rétention n'est fixé
(Q-R4 (c)) ; ces chiffres ne qualifient pas le canal pour l'entraînement.

**Limites connues (non bloquantes, revue 3).**
- Résidu de la règle positive : 5 des 10 éléments L2 gardés sont des œuvres atteintes par des classes que Wikidata
  range sous « occurrence » (fresque, peinture religieuse) ; « Last Supper » désigne ainsi 73D244 (Institution de
  l'Eucharistie) plutôt que 73D24 ; « Flood and Waters Subsiding » donne un `ambigu` dont deux candidats sont faux.
- Monotonie du statut avec un complément d'agent (**corrigée le 22/12 par D17 pour un complément unique reconnu**).
  Avant : « Helena by Rossetti (Gn 22) » donnait `declare(reference)` alors que « Helena (Gn 22) » donne `ambigu`.
  Mesure (avant / après D17, mêmes tables) :
  - entrées réelles (X-norm v1 et v2, lot de mesure, 28 témoins, entrées des études E1, E2 et C2 ; tables v1 à v4) :
    **0 ligne changée**. Aucune ne réunit une référence et un complément après un personnage : ces données ne mesurent
    pas la règle ;
  - 7 776 titres construits à partir de la table v4 (243 personnages, références tirées de la table, graine 20261222) :
    3 400 lignes changées (1 071 de `declare` à `ambigu`, 2 329 `ambigu` à l'union élargie), **0 montée**, aucune notation
    retirée ; 0 montée sur les paires avec et sans « par Rubens », « by Dante Gabriel Rossetti », « à Rome »,
    « at Emmaus ».
- **Monotonie, ce qui reste (non corrigé, à décider).** La propriété « un ajout non désignant ne fait pas monter le
  statut » n'est pas tenue hors du complément unique du § 4 ; ces cas donnent `declare`, avant comme après D17, là où le
  titre sans l'ajout donne `ambigu` (table v4, 153 montées sur 485 paires pour chacune des trois formes mesurées) :
  - compléments empilés (« Helena at Rome by Rossetti (Gn 22) » ; de même sans personnage : « The Tower of Babel at Rome
    by Doré (Gn 22) ») ;
  - complément non reconnu (nom propre en minuscules : « by rubens ») ;
  - ajout qui n'est pas un complément (« Helena, study (Gn 22) », « Helena, 1860 (Gn 22) »). D4 le dit pour toute forme :
    `declare` admet une forme restante « non désignante ».
  Revue ciblée de D17 (22/12, non bloquante) : règle strictement soustractive (charge de 23 848 déclarations : 1 124
  `declare` → `ambigu`, 0 montée, rien de retiré). Elle crée de faux conflits, dans le sens prudent (la bonne notation
  reste dans l'union) : un lieu qui fait partie de l'épisode (« Saint Paul à Rome (Ac 27-28) », « Saint Paul in Prison
  (Ac 21) ») ; une casse de titre ou la particule « de » qui font lire le reste comme un complément (« Paul In Rome By
  Rubens (Ac 27-28) », « Paul In Rome de Rubens »). Options écartées pour l'instant : O1 (suite de compléments après un
  personnage) seulement après mesure sur des titres réels ; O2, O3 (récursion sur toutes les désignations, tout préfixe
  reconnu) touchent D4 et seraient une décision ; O4, à formuler, sans urgence : le plus long segment désignant
  compatible l'emporte sur le segment-personnage.
- Le validateur relâché par D12 accepte un fondement mixte avec `nom_seul` sans personnage (la commande ne produit pas
  de telles lignes) ; l'ordre des rejets de D14 masque le compte de D5 (la somme reste exacte) ; une erreur d'écriture
  du manifeste après le renommage laisse la sortie sans manifeste (code 2) ; D15 coûte du rappel (« Macbeth (Act 1) »).
- R3 : `prefixe_de_titre` lit toute majuscule d'un titre anglais comme un nom propre.
- X0 : vérifié localement avec une base de travail. Les fichiers `test_sujets_impl`, `test_sujets_acceptation` et
  `test_separation_couches` sont lancés par le job bloquant `tests` (`tests/test_plunit.py` prend tous les
  `tests/plunit/test_*.pl`) ; les tests X0, qui demandent la base et UDPipe, y sont sautés.
- Séparation des couches (22/12) : `tests/plunit/test_separation_couches.pl` garde la figure, le canal et le prototype
  narratif N (aucun code ne lit N ; aucun chargement croisé, y compris `ensure_loaded`, `consult` ou `initialization` ;
  le canal refuse les statuts de la figure et ignore ses champs). Les gardes de `test_sujets_impl` (groupe
  `separation`) ne voyaient que les prédicats importés (`xref_uses_file/3` appelé avec les arguments dans le mauvais
  ordre) : corrigé. Le groupe `s1` de l'acceptation garde un angle mort (un `ensure_loaded` d'un fichier sans module
  n'y est pas vu) ; il n'est pas modifié, la nouvelle garde le couvre.


### 10 bis. L1v (D18), mesures et limites au 22/12

- **Différentiel.** Sur X-norm v2 (180 titres) et les 28 témoins, la table construite sans l'option est identique à l'octet à la table v4. Avec la ressource réelle (50 variantes), les 208 déclarations sont inchangées : aucune n'est touchée par la ressource. Sur 250 déclarations construites à partir des 50 formes, on compte 98 `non_resolu` → désigné ou `ambigu`, 98 `declare` → `ambigu` (conflit avec la référence) et 54 inchangées, sans aucun changement non admis. Ces déclarations construites ne disent rien de la précision sur des titres réels. Avant toute conclusion sur le gain, il faut un lot ciblé tiré de Wikidata, avec un étalon et un seuil figés avant la mesure.
- **Asymétrie voulue avec D4.** Sans L1v, D4 teste la compatibilité de la désignation L1/L2 entière : `ambigu` seulement si aucune de ses notations n'est compatible avec la référence. Avec L1v, une seule notation incompatible apportée par une variante suffit pour donner `ambigu`. Cette règle est plus prudente et elle est voulue. Ne pas l'« harmoniser » avec D4 dans le sens qui rendrait `declare` plus facile à obtenir.
- **Pas d'étape 4 pour L1v.** Une variante suivie d'un complément (« Waast by Rubens ») reste `non_resolu` sans référence, comme un nom de personnage seul (D13). Elle ne compte comme segment que dans la confrontation D17. C'est une perte de rappel acceptée.
- **Provenance JSON.** Une provenance `iconclass_variante` ne porte pas la notation visée ; il faut la ressource L1v pour la rattacher (comme les entrées Wikidata).
- Revues : fil R (non bloquante) et revue Opus ciblée de la règle de statut (non bloquante ; un point tranché, option b ; deux points mineurs corrigés).
