# Préparation de l'adjudication des lots de développement (guide v2.1)

`preparer_adjudication.py` calcule le relevé des désaccords (`GUIDE_ADJUDICATION.md`, § 2), fabrique les paquets de l'arbitre
(§ 1, § 3.1, § 4) et la correspondance cachée X/Y (§ 6). **Il ne juge aucune fiche et n'en modifie aucune.**

Langage : Python, bibliothèque standard seulement. Justification : mesure externe sur des fiches JSON, construite comme
`lots/accord/scripts/accord_lots_v21.py`, dont elle réutilise les fonctions sans les modifier (alignement par
(déclencheur, étendue), normalisation de Φ, écart de clé E-3, lanceur du contrôle de conformité).

## Usage

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
python3 -I preparer_adjudication.py preparer  [--lots-dir LOTS] [--sortie DOSSIER] [--lots 01-06]
python3 -I preparer_adjudication.py controles [--lots-dir LOTS] [--sortie DOSSIER] [--lots 01-06]
python3 -m pytest -q -p no:cacheprovider tests/
```

`--lots` restreint le traitement aux lots donnés (« 01-06 », « 01,02 »). Les autres lots sont listés comme ignorés (« hors de la sélection demandée »). Le
calcul avec le comparateur a d'abord été fait et vérifié sur les lots 01 à 06 (`--lots 01-06`, copie des sorties dans `../sauvegarde_01_06_avec_inclusion/`), puis relancé sur les
dix lots (sans `--lots`). `avant_inclusion/` ne contient que les lots 01 à 06 (l'outil d'avant n'avait pas traité les lots 07 à 10).

Les lots dont les deux fichiers de fiches (ou la feuille) manquent sont ignorés, et le disent (`RELEVE.md`, `MANIFESTE.json`).
Un lot dont les fichiers existent mais dont les unités diffèrent arrête l'outil (aucun repli silencieux).
L'outil relance `controle_conformite.py` sur chaque fichier de fiches des lots traités.

## La décision de l'orchestrateur sur le § 2 (`ERRATA_GUIDE_V2_1.md`, E-5)

Le § 2 n'envoie à l'arbitre que les unités en désaccord. **Une unité sans désaccord, mais dont l'une des deux fiches est
`non_conforme` ou `indetermine` au contrôle R-F1, va aussi à l'arbitre, avec le motif « conformité ».** Raison : un accord ne
prouve pas la justesse (E-1 : deux fiches peuvent écrire le même Φ, et ce Φ peut être faux). Le relevé marque ce motif à part
(`motif_conformite`, `motif_conformite_seul`), et `RELEVE.md` le compte séparément (« conformité seule »). L'arbitre de phase 1 ne
voit aucun motif (§ 3.1) ; le relevé de phase 2 donne les verdicts R-F1 de X et de Y.

## Les désaccords relevés (§ 2)

Les noms `X` et `Y` sont ceux du tirage (§ 1). L'appariement des constructions se calcule avec la fiche 1 du lot comme fiche A, comme
dans les scripts d'accord.

1. **Constructions.** Appariement un-à-un par (déclencheur, étendue) (`accord_pilote_v2.aligner_v2` : même ensemble de
   déclencheurs, au moins un mot d'étendue commun, maximum de mots communs). Désaccord : une construction sans correspondante
   (`non_appariees`), ou deux constructions correspondantes dont les ensembles de `fonctions` diffèrent (`fonctions_differentes`).
2. **Ambiguïté.** `aucune` contre `intrinseque`.
3. **Lectures.** Deux temps (`GUIDE_ADJUDICATION.md` § 2, point 3).
   1. Deux lectures dont le Φ normalisé (sans marque) est identique sont équivalentes (`accord_pilote_v2.forme_normale_v2`), appariées un-à-un dans l'ordre des lectures.
   2. Pour les lectures restantes, le **comparateur d'inclusion** décide chaque paire (lecture restante de X, lecture restante de Y) quand elle est éligible (section
      suivante). Les paires équivalentes par inclusion mutuelle sont appariées un-à-un dans l'ordre des lectures, comme celles de Φ identique. Il y a désaccord s'il reste
      des lectures sans lecture équivalente. Toute paire restante (lecture restante de X, lecture restante de Y) est listée avec son verdict : **différente** (non-inclusion
      démontrée, avec le sens de l'inclusion s'il y en a un) ou **à juger** (avec la raison). Si l'un des côtés n'a plus de lecture restante, ses lectures sont listées en
      `sans_candidate` (pas de paire à former ; l'arbitre décide).
4. **Représentabilité.** Les trois classes, comparées pour deux lectures **correspondantes** : de Φ identique, ou équivalentes par inclusion (décision de
   l'orchestrateur : la comparaison reste sur les seules lectures correspondantes). Une paire éligible au comparateur a deux lectures `representable_equivalente` : aucune
   différence de classe pour les paires équivalentes par inclusion. Pour une paire qui reste (différente ou à juger), la différence de classe est notée à titre
   d'information (`representabilite_differe`), pas comme motif : la correspondance n'est pas établie.
5. **Marquage.** Désaccord mineur, compté à part. Sur deux lectures **de Φ identique**, la forme normale **avec marque** diffère. Deux lectures équivalentes par
   inclusion mais de Φ différent n'ont pas d'élément correspondant : leur marquage n'est pas comparé (le motif ne change pas : il reste calculé sur les lectures de Φ
   identique).
   Écart avec `accord_pilote_v2` : celui-ci perd la marque d'un élément `type` quand il le convertit en type du référent ; l'outil
   la rejoint au type avant la conversion (guide d'annotation § 5.13 : « avec sa propre marque »). Le champ `vu_par_accord_pilote_v2`
   dit si le script d'accord aurait vu le désaccord ; `RELEVE.md` compte à part ceux qu'il ne verrait pas.

La confiance, le commentaire et les **précisions** ne font pas de désaccord (le § 2 ne les liste pas ; § 4.2 bis : une précision se
juge par son effet sur Φ). Les précisions différentes de deux constructions de mêmes fonctions sont notées en `information`
(décision de l'orchestrateur : elles restent pour information).

### Écart de clé de nom dû au schéma (ERRATA E-3)

Même définition que `accord_lots_v21.py` (`cles_derivees_e3`, `normaliser_e3`) : la clé de la notation contient « , » ou « & »,
le Φ n'est pas identique en brut, et il l'est après retrait des clés dérivées de la notation. L'unité est marquée
(`ecart_cle_E3`), **le désaccord de lecture n'est pas retiré par l'identité de Φ** : l'arbitre en décide. Le relevé de phase 2 le signale. Si le comparateur d'inclusion démontre
l'équivalence des deux `q_ref`, la paire est équivalente par inclusion ; `sorties_par_inclusion_avec_ecart_cle_E3` compte ces unités (0 sur les lots 01 à 06). Un contrôle
croise la liste avec `accord_lots_v21.mesurer_e3` (l'outil s'arrête en cas de différence).

## Les décisions de l'orchestrateur sur les points ouverts du rapport précédent

1. **Représentabilité.** On garde la comparaison sur les seules lectures correspondantes. Pour une paire, « correspondante » veut maintenant dire : équivalente par
   inclusion, ou de Φ identique.
2. **Précisions.** Elles restent pour information (`information.precisions_differentes`), sans motif.
3. **Marque de l'élément `type`.** La définition large est retenue (`GUIDE_ANNOTATION.md` § 5.13 : l'élément `type` a « sa propre marque ») : la marque de l'élément `type`
   est jointe au type avant la conversion de `accord_pilote_v2` (fonction `cle_marque`). Le champ `vu_par_accord_pilote_v2` garde la trace de l'écart.
4. **Fiches I et N.** Les fiches `annotateur_I` et `annotateur_N` sont acceptées telles quelles.

## Le comparateur d'inclusion (`comparateur_inclusion.py`)

**Quel comparateur.** L'interpréteur de référence indépendant, `semantique_reference/inclusion.py` (langage de référence nr-1, docs/LANGAGE_REFERENCE.md § 3.11), lu en
lecture seule dans le worktree `/home/user/oedipamaas-banc-wt` (branche `claude/banc-compilation-v0` ; le commit et les empreintes des modules sont dans
`MANIFESTE.json`, `comparateur_inclusion`). **Jamais** `oedipamaas/socle/inclusion.pl` : l'arbitre ne dépend d'aucune sortie du moteur (`GUIDE_ADJUDICATION.md` § 1) ; un test
vérifie qu'aucun module `oedipamaas` n'est chargé.

**Ce que garantit l'interpréteur** (méthode de Chandra et Merlin, sur la sémantique du langage). Q1 ⊆ Q2 : toute description où Q1 est établie établit Q2. Pour chaque sélection
(un cas d'un `ou`) de Q1, un homomorphisme d'une sélection de Q2 dans elle, qui respecte les types, les valeurs, les identités (`meme`) et les distinctions. Trois réponses :
`oui` (avec l'homomorphisme de chaque sélection : correct), `non` (avec un contre-exemple : une description où Q1 est établie et Q2 ne l'est pas), `indetermine` (une
construction hors de la méthode, un cas insatisfiable, ou Q2 établie sans homomorphisme par une règle de K). Il est **correct dans les deux sens** (`oui` et `non` sont
prouvés) et **incomplet** : `indetermine` n'est pas une réponse. L'outil ne l'étend pas.

**Quelles paires.** Une paire de lectures de Φ non identique passe au comparateur si et seulement si :
- les deux lectures ont la classe `representable_equivalente` : leur `q_ref` dit alors exactement Φ (`GUIDE_ANNOTATION.md` § 7.2). Pour les autres classes, l'inclusion des
  `q_ref` ne dit rien de Φ : la paire reste « à juger » (code `classe`) ;
- les deux `q_ref` se traduisent sans perte (code `traduction:…` sinon, avec la raison).

**Verdicts.**
- inclusion mutuelle démontrée : **équivalente par inclusion** ; le désaccord de lecture tombe pour cette paire ;
- non-inclusion démontrée dans un sens (au moins un `non`) : **différente**, avec le sens (`X_strictement_dans_Y`, `Y_strictement_dans_X`, `incomparables`, ou `X_non_inclus_dans_Y` /
  `Y_non_inclus_dans_X` quand l'autre sens est « inconnu ») ; le désaccord reste ;
- « inconnu » (`indetermine`), échec ou budget dépassé : **à juger**, avec la raison ;
- une unité ne sort de l'adjudication (`sortie_par_inclusion`) que si **tous** ses motifs tombent ; les motifs « constructions », « ambiguïté », « conformité » et « marquage »
  ne changent pas, et deux motifs s'ajoutent sur les paires appariées par inclusion : « sorte » et « écart q_ref/Φ » (ci-dessous).

**La traduction du `q_ref` (`GUIDE_ANNOTATION.md` § 7.1) vers l'entrée de l'interpréteur.** Elle est **fidèle** : un élément sans équivalent exact la refuse.

| `q_ref` | entrée de l'interpréteur |
|---|---|
| `et([…])`, `ou([…])` | `Et`, `Ou` (un `ou` a au moins deux branches, un `et` au moins un conjoint) |
| `type(X, T)` | `type(?X) : T`, avec T = `lex:<lemme>` (un lemme n'est pas un concept : LANGAGE § 1.4) ou `oc:…` tel quel |
| `propriete(X, P)` | `propriete(?X) : P` |
| `relation(X, R, Y)` | `relation(?X, ?Y) : R` |
| `evenement(E, P)` | `type(?E) : evt:P`, E de sorte `processus` (NOTATION § 2 et § 3). Le préfixe `evt:` garde distincts les prédicats `evenement` et `type` (sans lui, `evenement(e, run)` serait entraîné par `type(x, run)`) ; le verdict ne dépend pas de la sorte choisie (processus, état, changement : testé) |
| `role(E, R, X)` | `role(?E, ?X) = R` (R dans la liste fermée de § 7.1) |
| `nom(X, [k])` | `nom(?X) = k` ; `nom(X, [k1, …, kn])` : `ou(nom(?X) = k1, …, nom(?X) = kn)` (une liste de noms est une disjonction : NOYAU § 3, § 8) |
| `meme(X, Y)`, `distincts(X, Y)`, `nombre(X, K)` | `meme`, `distinct`, `nombre(?X) = K` |
| `genre(T)` | **non traduisible** : un prédicat de l'œuvre, sans variable ; le langage de référence n'a pas d'atome sans argument (RF7) |

Refusés avec leur raison (la paire reste « à juger ») : un `q_ref` illisible comme terme Prolog ; un prédicat hors de § 7.1 (une négation, par exemple) ; un rôle hors de la liste
fermée ; `et([])`, un `ou` à une branche ; `distincts(X, X)` ; une contrainte (`meme`, `distincts`, `nombre`) sur une variable d'événement ou dont une variable n'est dans aucun atome
de la même branche (§ 7.1 : « une contrainte ne lie aucune variable ») ; un préfixe de concept autre que `lex:` et `oc:` ; plus de `MAX_SELECTIONS` = 64 sélections, `MAX_ATOMES` = 60
atomes par sélection ou `MAX_VARIABLES` = 30 variables (budget **déterministe**, fixé par la taille : aucun délai en secondes) ; une requête que les règles de formation de
l'interpréteur refusent (RF21 à RF23) ; **une variable employée à la fois comme événement et comme référent** (NOYAU § 3 : « la sorte de chaque variable est unique »), c'est-à-dire
`propriete(E, P)`, `relation(E, R, Y)` ou `role(E', R, E)` sur une variable d'événement.

**Ce dernier refus est une ambiguïté de la spécification, non un choix.** Le guide d'annotation § 7.1 écrit `propriete(X, P)`, `relation(X, R, Y)` sans dire la sorte de X ; NOYAU § 3
(qu'il reproduit) exige une sorte unique. Les annotateurs écrivent souvent `propriete(v(ev), P)`. Par défaut, l'outil refuse (`SORTES_MIXTES_ADMISES = False`) : la paire reste « à juger ».
Décision de l'orchestrateur : on garde `SORTES_MIXTES_ADMISES = False` (la paire reste « à juger »), à reprendre pour la version 2.2 du guide. L'option n'est pas activée ; sa mesure, à titre
d'information, est dans `CONTROLES.md` (section 11).

**Le lexique.** K est vide : deux lemmes (ou deux clés de nom) différents sont incomparables. Un `oui` vaut donc pour tout lexique (l'inclusion ne fait que croître avec K). Un `non` vaut
**relativement à ce K vide** : un lexique qui lierait deux mots pourrait le renverser. Pour chaque paire différente, le champ `difference` le dit : `structurelle` (la non-inclusion
subsiste même avec le lexique le plus généreux, où deux mots quelconques sont liés : elle vaut pour tout lexique), `lexicale_seule` (elle disparaît alors : elle ne tient qu'aux mots) ou
`non_decidee`. Le relevé de phase 2 le dit à l'arbitre.

**Deux motifs de plus, levés sur les paires appariées par inclusion** (décisions de l'orchestrateur, qui complètent le § 2, point 3 : le comparateur ne voit que les `q_ref`).
- **Motif « sorte » (`sorte`).** La sorte d'un référent (individu, entité, collection, concept, état, processus) change la sémantique de compilation, et n'est dans aucun `q_ref`. Pour chaque paire
  appariée par inclusion, l'outil établit la correspondance des référents : Φ est lu comme un graphe (référents et événements ; les éléments `type`, `propriete`, `nombre` deviennent des attributs
  de leur référent, de sorte qu'un type conjoint écrit en un ou en plusieurs éléments est le même graphe ; les relations, rôles, distinctions et identités sont des arêtes), puis une
  bijection qui conserve attributs et arêtes est cherchée (`isomorphismes`). Si une bijection conserve aussi les sortes : aucun désaccord de sorte. Si une bijection existe seulement hors sorte :
  le motif est levé, et le relevé de phase 2 montre, pour chaque référent apparié, sa sorte de X et de Y (sans lettre d'annotateur ; « plusieurs correspondances possibles » est dit quand
  la bijection n'est pas unique). Si aucune bijection n'est établie (forme de Φ non prise en charge, Φ non isomorphes : par exemple un référent de plus d'un côté, un concept déclaré d'un côté
  et un lemme de l'autre ; budget dépassé) : **le motif est levé avec la mention « correspondance non établie »** (aucun repli silencieux). Deux lectures de Φ identique n'ont pas ce motif (leurs sortes
  sont identiques).
- **Motif « écart q_ref/Φ » (`ecart_q_ref`).** Un `oui` d'inclusion ne vaut que si le `q_ref` dit Φ. Pour chaque lecture d'une paire appariée par inclusion, les mots de Φ (types, propriétés,
  événements, relations, clés de nom) et ceux de son `q_ref` sont comparés ; un écart d'un côté ou de l'autre (ou une comparaison impossible) lève le motif. Le relevé de phase 2 donne les mots en écart.
Une unité sort (`sortie_par_inclusion`) si elle était à adjuger avant le comparateur et que tous ses motifs, y compris ces deux-là, tombent ; la conformité la retient comme avant.

**Informations jointes à chaque paire équivalente par inclusion** :
- `phi_identique_hors_sorte` : les deux Φ ne diffèrent que par la `sorte` des référents (individu, entité, collection, concept). **La sorte n'a pas d'expression dans les `q_ref` : le
  comparateur ne la voit pas** ; le motif « sorte » la compte maintenant.
- `ecart_vocabulaire_X`, `ecart_vocabulaire_Y` : les mots de Φ absents du `q_ref` de la lecture, et inversement (un `q_ref` `representable_equivalente` dit exactement Φ ; un écart
  signale un `q_ref` qui ne dit pas tout Φ, par exemple un concept déclaré `oc:…` écrit comme lemme) ; il lève le motif « écart q_ref/Φ ».

**Les sorties.** `inclusion/paires_evaluees.json` : toutes les paires évaluées (lot, unité, lectures X et Y, classes, `q_ref`, traductions en écriture lisible et en JSON nr-1, sortes,
les deux sens d'inclusion avec leur raison, le verdict, `appariee`). `inclusion/unites_sorties.json` : les unités qui sortent de l'adjudication, avec la preuve de chaque paire (les
deux `q_ref` traduites et le verdict). Ces deux fichiers sont réservés à l'orchestrateur (ils ne sont pas dans `paquets/`). Le relevé de phase 2 dit à l'arbitre le verdict de chaque
paire restante, sans lettre d'annotateur ni traduction.

## Résultat sur les dix lots (table de `CONTROLES.md`, section 10)

| lot | unités | à adjuger avant le comparateur | à adjuger après | sorties | dont à adjuger par le seul motif sorte | dont par le seul motif écart `q_ref`/Φ | dont par les deux seuls | à adjuger sans ces deux motifs (état précédent) |
|---|---|---|---|---|---|---|---|---|
| 01 | 100 | 49 | 49 | 0 | 7 | 0 | 0 | 42 |
| 02 | 100 | 48 | 47 | 1 | 7 | 0 | 1 | 39 |
| 03 | 100 | 49 | 49 | 0 | 3 | 0 | 0 | 46 |
| 04 | 100 | 42 | 42 | 0 | 3 | 0 | 0 | 39 |
| 05 | 100 | 42 | 42 | 0 | 0 | 0 | 0 | 42 |
| 06 | 100 | 52 | 52 | 0 | 5 | 0 | 0 | 47 |
| 07 | 100 | 50 | 50 | 0 | 8 | 0 | 0 | 42 |
| 08 | 100 | 47 | 47 | 0 | 3 | 0 | 0 | 44 |
| 09 | 100 | 47 | 47 | 0 | 2 | 0 | 0 | 45 |
| 10 | 93 | 47 | 47 | 0 | 4 | 0 | 0 | 43 |
| total | 993 | 473 | 472 | 1 | 42 | 0 | 1 | 429 |

« À adjuger après » = unités à adjuger avec les motifs « sorte » et « écart q_ref/Φ » ; « sans ces deux motifs » = l'état précédent (comparateur seul). Une seule unité sort (lot 02, `995a74ff`).
Les lots 01 à 06 seuls : 282 unités à adjuger avant le comparateur, 281 après (sortie : `995a74ff`). Les sorties précédentes sont dans `../sauvegarde_dix_lots_avant_sorte/`.

## Les sorties

| chemin | contenu |
|---|---|
| `releve/releve_lot_NN.json` | toutes les unités du lot : motifs, détail de chaque désaccord, conformité, tirage, comptes ; `avant_inclusion.motifs` (les motifs que l'identité de Φ seule donnerait), `sortie_par_inclusion`, `lectures.paires_evaluees` |
| `inclusion/paires_evaluees.json`, `inclusion/unites_sorties.json` | les preuves du comparateur (réservées à l'orchestrateur) |
| `RELEVE.md` | comptes par lot et par motif, lots ignorés, comptes du comparateur |
| `paquets/lot_NN/phase1/<id>.md` | la feuille de l'unité seule, copie de la section de `feuille_1.md`, sans motif |
| `paquets/lot_NN/index_phase1.md` | les ids des unités à adjuger (les unités sorties par inclusion n'ont plus de paquet), dans l'ordre de `sha256("adj-phase1-" + id)` croissant |
| `paquets/lot_NN/phase2/<id>/` | `fiche_X.json`, `fiche_Y.json` (champ `annotateur` : `X` ou `Y`, le reste inchangé), `releve.md` |
| `correspondance_xy.tsv` | **réservée à l'orchestrateur** : id, lot, X, Y (lettres des annotateurs) ; les unités à adjuger seulement |
| `MANIFESTE.json` | commandes, empreintes des entrées, des scripts et du règlement, graine, effectifs |
| `SHA256SUMS.txt` | empreintes de `releve/`, `paquets/`, `inclusion/`, `RELEVE.md`, `correspondance_xy.tsv`, `MANIFESTE.json` |
| `CONTROLES.md` | écrit par la commande `controles` |
| `avant_inclusion/` | copie des sorties d'avant le comparateur (lots 01 à 06), avec l'ancienne version de l'outil (`outil_avant/`), gardée pour la comparaison ; non recalculée |

**Tirage X/Y (§ 1).** Si le premier octet de `sha256("xy-" + id)` est pair, la fiche 1 du lot (E, G, I, K, N, P, R, U, W, Y) est
X ; sinon c'est la fiche 2. La graine (les deux préfixes `xy-` et `adj-phase1-`) est dans `MANIFESTE.json`.

Le relevé de phase 2 ne cite jamais une lettre d'annotateur ; pour une unité sans désaccord, il dit que le seul motif d'envoi est la
conformité.

## Les contrôles (`controles`)

1. déterminisme : deux exécutions (PYTHONHASHSEED différents), comparées entre elles et aux sorties publiées ;
2. sommes de `SHA256SUMS.txt` ;
3. anonymat : champ `annotateur` des fiches, mentions « annotateur <lettre> » et « fiche <lettre> », jetons d'une seule majuscule
   dans les relevés et les index ;
4. mots `strate`, `quota`, `F11`, `compilee`, `partielle` dans `paquets/`, avec leur origine : `feuille` (libellé Iconclass), `fiche`
   (texte d'un annotateur, conservé) ou `outil` (anomalie) ;
5. sommes de `annotations_initiales/SHA256SUMS.txt` ;
6. fiches X et Y, feuilles et tirage X/Y ;
7. traductions : les formules nr-1 écrites en JSON sont relues par `json_concret.lire_formule` et recomparées : mêmes verdicts ;
8. cohérence avec `avant_inclusion/` : les motifs d'avant, recalculés sans le comparateur, sont ceux du relevé d'avant ; constructions, ambiguïté, marquage, conformité et tirage X/Y
   inchangés ; les unités sorties n'ont plus de paquet ;
9. **contrôle de sûreté** : 20 paires équivalentes par inclusion, tirées au sort (tri par `sha256("controle-inclusion-v1|" + lot|unité|lecture X|lecture Y)`, graine fixe), écrites en clair
   (Φ de X et de Y, `q_ref`, traductions, verdict) pour une relecture humaine.

## Limites

- Les fiches sont supposées déjà validées par le schéma et les contrôles croisés (§ 2, § 10 du guide d'annotation). L'outil ne valide
  que ce que `accord_lots_v21.indexer` valide (schéma `2.1`, énumération `ellipse`, identifiants uniques) et la cohérence avec la
  clé des lots et les feuilles.
- Le comparateur ne décide que les paires de deux lectures `representable_equivalente` dont les `q_ref` se traduisent. Toute autre paire reste « à juger » : il n'y a pas de
  comparaison d'une lecture `representable_seulement_plus_forte` ou `non_representable`.
- Un `oui` repose sur l'exactitude du `q_ref` (§ 7.2 : « Q dit exactement Φ »), que l'outil ne vérifie que par le vocabulaire (motif « écart q_ref/Φ »), non par la structure. La sorte des
  référents (motif « sorte »), le marquage et l'identité des éléments de Φ ne sont pas dans le `q_ref` : le comparateur ne les voit pas.
- La correspondance des référents est celle d'un isomorphisme de graphes avec budget (`BUDGET_ISOMORPHISME`) ; quand elle manque, le motif « sorte » reste (correspondance non établie).
- Un `non` vaut relativement à un lexique vide (champ `difference`). L'interpréteur est incomplet : « inconnu » laisse la paire à juger.
- L'identité de Φ normalisé (premier temps) reste un test d'identité, non d'isomorphisme complet : le raffinement de couleurs n'est pas un test complet d'isomorphisme de graphes
  (limite de `accord_pilote_v2`).
- Des lectures de Φ identique répétées dans une même fiche sont appariées dans l'ordre des lectures.
