# Causes effectives des codes faux de l'étape 0 (25/12)

Demande de la propriétaire du 25/12, § 8, point 1 : analyser les 160 classifications erronées préparées à l'étape 0
(`ETAPE0_REGLE_DE_SORTIE_2412.md`) et en identifier les **causes effectives**, pas seulement les indicateurs présents
dans les preuves. Ce document en donne le décompte, la méthode et la première correction proposée. Les fiches (qui
contiennent des textes de notices) ne sont pas dans le dépôt.

## 1. Résultat

On a pondéré chaque case par son nombre de faux jugés. Le sens et les liens lexicaux causent **70 %** des erreurs.
**38 % des erreurs françaises** viennent d'un seul mécanisme de construction des connaissances : un mot français reçoit
tous les sens de sa traduction anglaise (§ 3). Dans la meilleure case (définition compilée, mot égal), celle qui
approche la certification, les erreurs viennent de la **définition**, de la **lecture du texte** et des
**désignations**, et non du sens.

| cause | fiches (sur 160) | part pondérée, fr | part pondérée, en | ensemble |
|---|---|---|---|---|
| S1 sens du mot du texte mal choisi | 46 | 32,4 % | 41,9 % | 36,4 % |
| L2 lien mot-concept faux dans la ressource | 19 (toutes fr) | 38,0 % | 0 | 22,0 % |
| T2 mention indirecte prise pour une figuration (note, cadrage, support, complément de nom) | 21 | 5,8 % | 18,4 % | 11,1 % |
| D1 coordination du libellé compilée en disjonction | 29 | 9,4 % | 10,8 % | 10,0 % |
| S2 sens du mot du libellé mal choisi | 9 | 4,3 % | 15,4 % | 9,0 % |
| D4 autre infidélité de la définition (qualificatif, complément, tête) | 8 | 8,3 % | 1,7 % | 5,5 % |
| L1 inclusion trop large | 4 | 0 | 5,8 % | 2,4 % |
| T1 négation ou absence non vue | 5 | 0 | 3,3 % | 1,4 % |
| N1 désignation ou nom propre mal rattachés | 9 | 0,9 % | 1,4 % | 1,1 % |
| D3 rôle ou relation exigés absents | 3 | 0,6 % | 0,9 % | 0,7 % |
| D2 contexte de l'arbre non hérité | 7 | 0,4 % | 0,4 % | 0,4 % |
| R1 raisonnement formel ; J1 jugement discutable | 0 | 0 | 0 | 0 |

Par famille, dans l'ensemble : sens 45 %, liens lexicaux 25 %, définition 17 %, lecture du texte 13 %, désignations 1 %.
Aucune erreur n'est imputable au raisonnement formel : chaque preuve acceptée suit de ses prémisses, et ce sont les
prémisses qui sont fausses.

**Par case** (20 fiches par case et par langue) :

- **Compilée × mot égal (la meilleure case).** Les causes se répartissent entre D1, D2, T2, N1 et S1, sans cause
  dominante : D1 5, D2 4, S1 4, N1 3, T2 3 en français ; T2 4, N1 4, S1 4, D1 3, D2 3 en anglais.
- **Partielle × mot égal.** D1 l'emporte : 10 sur 20 en français, 9 sur 20 en anglais. Un seul terme d'une coordination
  suffit à satisfaire la définition.
- **Inclusions.** Ces cases portent la masse des erreurs. Les causes sont S1, et L2 en français : 19 sur 40.

**Causes secondaires.** Certaines causes, rarement principales, sont présentes dans beaucoup de fiches. D2, le
contexte de l'arbre non hérité, figure dans 83 fiches et D4 dans 51. Corriger seulement la cause principale ne
suffira donc pas toujours : la définition doit aussi hériter du sens de ses ascendants.

## 2. Méthode

- **Fiches.** Elles sont tirées des 160 faux de l'étape 0 : 20 par case et par langue, graine publique. Chaque fiche
  donne le texte, le libellé dans les deux langues, les ascendants, la définition compilée, la preuve avec la chaîne
  d'hyperonymes traduite en lemmes, et les hypothèses. Le script est `fiches.py`.
- **Guide.** Une liste fermée de 14 causes, une cause principale par fiche : la plus en amont dont la correction, à
  elle seule, aurait empêché le code. Toute correction proposée est un principe général, jamais une exception.
- **Classements.** Deux classeurs indépendants ont classé les 160 fiches, sans voir le travail l'un de l'autre. Ils
  sont d'accord sur 117 fiches (κ = 0,68), et sur 128 si l'on compte par famille.
- **Adjudication.** Les 43 désaccords ont été adjugés selon quatre règles explicites, avec 11 décisions motivées :
  - **L2 contre S1 (17 cas).** On retient L2 quand le synset n'est pas un sens du mot français dans WOLF. C'est vérifié
    sur K : la relation vient de `pivot_traduction_anglaise`.
  - **S2 contre S1 (8 cas).** On retient la cause la plus en amont, celle du texte.
  - **D2 contre S1 (4 cas).** On retient S1 : la chaîne d'hyperonymes passe par un autre sens du mot du texte.
  - **T2 contre S1 (4 cas).** On retient T2 : le mot parle de l'image, pas de ce qu'elle figure.
- **Pondération.** On pondère chaque fiche par le nombre de faux jugés de sa case, divisé par 20. Les poids
  d'inclusion des jugements E11 ne sont pas appliqués, ni les 37 faux français hors des quatre cases, si bien que les
  parts sont indicatives. Les décomptes bruts sont donnés à côté.

## 3. Le mécanisme du pivot anglais (L2)

- **Ce qu'on observe.** Le K de production donne au français 73 676 sens de noms. **50,2 %** d'entre eux ne sont pas des
  sens WOLF du mot. Ils touchent 6 318 mots sur 18 363.
- **D'où ils viennent.** K compte 61 174 relations `alignement_automatique(pivot_traduction_anglaise_0_1)`. Une telle
  relation part d'une traduction anglaise du Wiktionnaire (DBnary) et donne au mot français **tous** les sens WordNet du
  mot anglais.
  - Exemple tiré du libellé public « glandes » (31A2232) : un mot français courant y reçoit, par une traduction
    anglaise polysémique, le synset du testicule.
  - De là, la chaîne d'hyperonymes conduit au libellé.
- **Ce que la règle de sortie en fait.** Ces sens portent l'hypothèse `connaissance_non_attestee`. Ils ne certifient
  donc rien, mais ils remplissent les propositions.
- **La faute est dans la construction des connaissances.** Elle n'est ni dans le raisonnement ni dans la sortie, et elle
  contredit directement l'orientation du 25/12, § 3 : « une traduction ne garantit pas une équivalence sémantique
  exacte ».

## 4. Première correction proposée

**Corriger le pivot anglais dans la construction de K.** Un lien de traduction relie un sens à un sens. Il ne relie
pas un mot à tous les sens d'un autre mot.

- **Ce qu'on garde.** Un mot français ne reçoit un synset par traduction que si la traduction est attachée à un sens
  du mot. Dans DBnary, une traduction peut porter sur un sens (`ws_`) avec une glose, et le synset doit être choisi
  pour ce sens.
- **Côté anglais.** Une traduction anglaise polysémique donne encore tous ses synsets. Il faut donc en plus une
  détermination sans choix : le mot anglais n'a qu'un sens, ou deux traductions convergent sur un seul synset.
  `determination/3` de `oedipamaas/k/accord.pl` le fait déjà.
- **Ce qu'on ne fait plus.** Sans attache au sens ni détermination, la traduction ne fonde plus aucun sens utilisable
  dans une preuve certifiable. Selon la consigne du 17/12, « qualifier sans retirer », les relations restent dans K,
  qualifiées comme non attestées, ce qui permet aussi de mesurer le rappel. Le fil « Attester les connaissances par deux
  ressources » conduit cette correction.
- **Ce qui reste représentable.** Les lectures restent multiples quand plusieurs sens sont attestés. Une divergence entre
  les versions linguistiques reste représentable, puisqu'on n'efface pas la traduction : on cesse seulement d'en
  déduire une identité de concepts.

Pourquoi en premier :

- **C'est la cause unique la plus lourde** en français (38 % des erreurs).
- **C'est un principe général de lexicologie** : une traduction lie des sens, pas des formes. Il ne contient rien de
  propre à Iconclass.
- **La correction se fait à la source, dans les ressources**, comme le demande l'orientation du 24/12 : ce n'est pas un
  filtre de sortie.
- **Elle est mesurable tout de suite** avec les outils existants. On rejoue la commande sur la base de référence, on
  joint les jugements E11, puis l'outil d'attribution donne les quatre cases.
- **Elle prépare l'attestation par deux ressources** (étape 3) : un lien obtenu par pivot n'est pas une seconde
  ressource indépendante, puisqu'il réemploie WordNet.

**Ensuite, par ordre de poids :**

1. **S1 et S2, le choix des sens** (45 %). C'est le chantier de la sélection contextuelle, avec B2-Lesk. Il doit être
   mesuré sur les preuves produites.
2. **D1, la coordination du libellé.** « X et Y » ne doit plus être compilé en disjonction. C'est la première cause de
   la case « partielle × mot égal », et elle relève de la grammaire des libellés (étape 1).
3. **T2 et T1, la lecture du texte.** Une mention n'est pas une figuration : le cadrage, une note imprimée ou un support
   ne figurent rien. La négation et l'absence doivent aussi être lues.
4. **N1 et D2.** Les désignations, et l'héritage du contexte de l'arbre.

## 5. Limites

- **Les classeurs sont des modèles.** Ce ne sont ni des humains ni une référence validée. L'accord κ = 0,68 est
  substantiel, sans plus. Les adjudications sont celles de l'orchestrateur, avec des règles écrites.
- **L'échantillon est stratifié par case.** Les parts pondérées dépendent des décomptes de faux jugés, et ces décomptes
  ne sont pas pondérés par les probabilités d'inclusion de E11.
- **La mesure porte sur des sorties antérieures** à la règle 1.6 et à la PR 107 (état et base du 23/12).
- **Les classeurs ont relevé des lemmes faux dans des requêtes de libellés.** Par exemple, « Osée » devient `oser` et
  « adulte » devient `adulter`. Ils ne sont cause d'aucun des 160 codes, mais ils sont transmis à l'étape 1.
- **La part des sens obtenus par pivot qui seraient justes n'est pas mesurée.** WOLF est incomplet. Le retrait doit
  donc être mesuré sur le rappel aussi, et pas seulement sur la précision.

## 6. Données

Les données sont hors du dépôt, parce qu'elles contiennent des textes de notices :

- copie de travail : `/home/user/donnees/etape0/causes/` ;
- copie du projet : `causes_2512/` et l'archive `causes_2512.tar.xz` (restauration testée, inscrite au registre des archives), qui contient le guide, les fiches, le script, les deux classements, les désaccords,
  le fichier adjugé et les cas par chantier.
