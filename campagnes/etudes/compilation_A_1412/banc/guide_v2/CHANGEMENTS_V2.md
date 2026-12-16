# Les changements de la version 2 du guide d'annotation (15/12)

**Ce document n'est pas pour les annotateurs.** Il est pour l'orchestrateur, l'arbitre et la revue. Les annotateurs
lisent `GUIDE_ANNOTATION.md`, `fiche.schema.json` et `exemples/`, et rien d'autre.

**Les entrées de la révision**, toutes de la partition de développement :
- `banc_compilation/developpement/pilote/accord/RESULTATS_ACCORD.md` : κ de la fonction = 0,628, IC 95 % [0,528 ;
  0,724], sous le seuil de 0,70 ;
- `banc_compilation/developpement/pilote/RETOURS_ANNOTATEURS_PILOTE.md` : les difficultés relevées par A et B ;
- au besoin, les fiches du pilote (`annotations_initiales/{A,B}/`), lues pour une seule unité (98B(HYPERIDES)68).

Ni la clé du pilote, ni son manifeste, ni la partition scellée, ni ses résultats n'ont été ouverts. La version 1
(`../guide/`) n'est pas modifiée ; ses empreintes restent dans `../guide/SHA256SUMS.txt`.

---

## 1. Le diagnostic

1. **L'inventaire des constructions** fait l'essentiel du désaccord : 15 constructions de A et 11 de B n'ont pas de
   correspondante. Dans la matrice, les cases hors de la diagonale sont surtout `absente` ou `autre` d'un côté, et
   `autre`, `subdivision`, `possession_parente` ou `relation_personnages` de l'autre. La v1 laissait à chacun le soin
   de décider ce qui est une construction : le tiret, « (story of) », une glose, un « of » + chose, une épithète, un
   cadre de lieu ont été relevés par l'un et pas par l'autre, souvent en `autre`.
2. **Les étendues** : 24 des 94 paires n'ont pas la même étendue, et l'alignement un-à-un apparie mal deux
   constructions de même étendue (45C14(LANCE) : une ellipse et une énumération sur les mêmes mots).
3. **Les règles imprécises** : ce que signalent les retours (le générique qui reprend le nom, « possible attributes »,
   le « ~ », les lettres doublées, la notation à nom sans suffixe, les synonymes, `designation_d_episode`, les clés de
   nom), et une contradiction de la v1 (le § 2 donnait « David beheads Goliath » sans construction ; le 3.5 en fait une
   `relation_personnages`).
4. **L'écriture de Φ** : 6 unités sur 48 ne se comparent pas (une fiche en `nr1`, l'autre en `schema_controle`) ; Φ
   n'est identique que pour 15 unités sur 48. La v1 laissait le choix de la forme, des lemmes, des clés, du nombre de
   référents (un ou deux plus `meme` pour un nom et son générique), et de la sorte.
5. **Le schéma** : pas d'`id` de la feuille ; pas de `choix` entre deux précisions ; une seule précision par
   construction.

---

## 2. Les changements du guide d'annotation, avec leur cause

| changement | où | cause |
|---|---|---|
| **Liste fermée des déclencheurs** D1 à D13 : une construction si et seulement si un déclencheur ; liste de ce qui n'est jamais un déclencheur ; `autre` n'est plus qu'une fonction de D1 | § 2.1, 4.8 | diagnostic 1 (constructions non appariées, `autre` contre `absente`) ; retours « Constructions sans fonction » |
| **Étendue fixée** par déclencheur ; D8 et D9 sur le libellé entier ; un numéral coordonné est un D12 | § 2.2 | diagnostic 2 (24 étendues différentes, 45C14(LANCE)) |
| « tipi », « a woman bathing » pour l'unité sans construction ; « David beheads Goliath » retiré | § 2 | contradiction v1 (§ 2 contre 3.5) |
| Deux fonctions de même Φ ne font pas deux lectures | § 3, § 8.1 | retour « Deux fonctions qui donnent le même Φ » (41A722, 31D172, 47D8(PLANE)) |
| « X and variants » : D1 plus une ellipse D13 | 3.1 | retour (43C7123) |
| Départage **synonymes / énumération** par les sources ; sinon énumération ; un synonyme entre parenthèses n'est pas un déclencheur | 3.2, § 2.1 | matrice : `variante_alternative` contre `enumeration` (98B(CATILINE)69 c3, 41A722, 31D172) |
| `designation_d_episode` seulement sous une histoire, « love-affairs », un recueil de paraboles, ou avec un renvoi | 3.3 | retour (73C881, 95A(LAIUS)22) |
| Un possessif dans une coordination fait son propre D4 | 3.3, 3.7 | matrice : `possession_parente` contre `absente` ou `autre` (71H711 « Joab and his army ») |
| D2 seulement avec deux figures ; « with » régi par le verbe = participant ; le compagnon comitatif est un D3, jamais agent | 3.5, 3.6 | matrice : `relation_personnages` contre `absente` ou `autre` ; retours (71C317, 71C1112, 71F21865) |
| **« of » / « de » : la règle complète** (figure : D4 ; chose ou lieu : relation sans construction ; apposition : un référent ; après un nom d'action : un rôle) | 3.7 | retour « of + chose ou lieu » (11Q7131(DOME), 25GG211, 11H(JEROME)51, 11H(REMIGIUS), 11H(THOMAS BECKET), 11H(MACARIUS)84, 91A21) ; retour « nom d'action + of » (98B(HYPERIDES)68, 98B(CATILINE)69) |
| Complément tronqué (« as patron of ») écrit tel quel | 3.9 | 96A347, 95A(PHAON)6 |
| Précision `titre_d_oeuvre` ; « avant la traversée du Jourdain » ; « (Ripa) » est un renvoi D6 | 3.10 | retours (84(PUSS IN BOOTS), 84(THE BEAUTY AND THE BEAST), 71E337, 41CC520) |
| Étendue de l'ellipse | 3.11 | 45C14(LANCE) |
| **Épithètes coordonnées** (`epithetes_coordonnees`) : un référent, une conjonction | 3.12 | retour (11HH(PETRONILLA)84, 11H(THOMAS BECKET)) |
| Gabarit « représentations auxquelles on peut apposer le NOM » | 4.1 | retour (98C(MESSALINA)3) |
| D8 lu sur la notation ; pas de D8 sans suffixe | 4.2 | matrice : `subdivision` contre `absente` (4 cas) ; retour 25G3(PEAR-TREE) |
| **Un D9 par libellé, une précision par marque** ; la catégorie est un type du même référent ; un nom de scène avant « : » est une catégorie ; **« ~ » toujours `theme`** | 4.3 | retours schéma (47D8(PLANE)) et « ~ » (47D8(PLANE), 12B64, 44B51, 12A5211, 91A21, 71H711) ; 73E74 |
| Exclusion répétée non distinctive ; « non- » n'est pas une exclusion | 4.4 | retour (12B64) |
| « l'autre jambe » n'est pas résiduel | 4.5 | 31AA2623 « l'autre jambe à l'avant » (pilote) |
| **Ambiguïté entre deux précisions** : `precisions_en_alternative` et `choix` avec précision | 4.6 | retour schéma (71F53221, 91B3) |
| Nom composé sans coordination : pas de construction | 4.7 | retour (41C317) |
| **Gabarits des notations à nom** : « (story of) », le tiret, le générique qui reprend X (un seul référent, sans `meme`), « (with NAME) », « possible attributes », « le saint » | 4.9 | retours « Constructions sans fonction » (95A(PHAON)6, 98B(HYPERIDES)68, 98B(CATILINE)69, 11I62(JESUS SIRACH)5, 11HH(PETRONILLA)84, 11H(MACARIUS)84, 96A347, 98C(MESSALINA)3), « Identité non dite », « possible attributes », 25G3(PEAR-TREE) |
| **Lettres doublées et deux parents** | 4.10, § 6 | retour (41CC520, 44GG522, 31AA2623, 25GG211) |
| **Normalisation des lemmes** ; un mot ou plusieurs | 5.2 | diagnostic 4 (Φ identique pour 31 % des unités) ; 41C317 |
| **Clés de nom** : ordre, variantes, surnoms, origine, groupe nommé ; une liste | 5.3 | retour « Clés de nom » (Mithra(s), clé française) ; 11H(MARTYRS OF MAROC) |
| Rôles des noms d'action (patient d'un changement subi ; passif ; résultat ; compagnon ; discours rapporté ; cadre de lieu) | 5.6, § 7 L5 | retours (98B(CYRUS)12, 97I, 71C317, 71C1112, 73F212331, 41CC520) |
| Marqueurs du facultatif étendus | 5.9 | retours (73E74 « may be shown », « possible attributes ») |
| Hérité du parent : non distinctif ; hérité de la notation : différence | 5.11, § 6 | 25G3(PEAR-TREE) |
| **`schema_controle` par défaut** ; `nr1` seulement pour une négation ou une quantification locale | 5.12 | diagnostic 4 (6 unités non comparables) |
| **Écriture comparable** : un référent par figure ; l'**élément `type`** ; la sorte ; pas d'élément pour la ponctuation ; les `mots` | 5.13 | diagnostic 4 ; retour « Identité non dite » (A : `meme` ; B : un référent) |
| **Marquage** : deux parents, une seule sœur, aucune sœur, intersection sans différence | § 6 | retour (44GG522, 25GG211, 11H(HOMOBONUS)411, 71E431, 12A5211) |
| Les règles de gabarit ne font pas de point d'ambiguïté | § 8.1 | retour « Identité non dite » (« est-ce intrinsèque ? ») |
| Fiche et contrôles du § 10 ; table des exemples | § 10 | changements du schéma |
| Point-virgule : un D1 | § 2.1 | retour (48A7) |

---

## 3. Les changements du schéma (`fiche.schema.json`, `fiche-banc-definitions/2`)

- `unite.id` (obligatoire), copié de la feuille.
- `precisions` : pour chaque fonction, une **liste** ; plusieurs valeurs seulement pour `deux_points_aspects` (une par
  marque, dans l'ordre du libellé).
- `precisions_en_alternative` : au moins deux valeurs distinctes d'une même fonction.
- `choix` (des lectures et des lectures écartées) : un objet `{"fonction", "precision"?}` au lieu d'une chaîne.
- La fonction `epithetes_coordonnees` ; la précision `titre_d_oeuvre` de `reference_texte`.
- L'élément **`type`** (`porte_sur`, `type`) : un type de plus sur un référent déjà posé ; il se convertit en
  `type(?x) : T`.
- `nom` : une clé ou une liste ordonnée de clés ; à la conversion vers nr-1, la première est la clé, les suivantes
  des alias.
- `version_guide` vaut `2`.

Le schéma des décisions de l'arbitre ne change pas (`decision-arbitre/1`) ; l'exemple de décision porte
`version_guide` `2`.

## 4. Les fiches exemplaires

- Les six fiches de la v1 passent au schéma 2 (`id` d'exemple `ex-…`, précisions en liste, `choix` en objets).
- 24C216 : deux déclencheurs (D1 coprésence, D4 possession) ; la glose ('Planetenkinder') n'est plus une construction
  `autre` ; Φ en `schema_controle`. L'extrait `nr1` du § 5.12 reste une illustration de syntaxe.
- 11D3281 : Φ en `schema_controle` (un référent nommé et un élément `type`) ; la lecture écartée « coordination »
  (qui n'est pas une fonction d'un D5) est retirée ; la lecture écartée restante porte un `choix` avec précision.
- 11P3152 : sorte `entite` (un pluriel, 5.13).
- 73C9 : la lecture écartée « le Christ priant » passe de `relation_personnages` (fonction d'un D2) à
  `composition_scene` (fonction d'un D1).
- Deux fiches nouvelles, du pilote (partition de développement) : 98B(HYPERIDES)68 fr et 47D8(PLANE) en.

## 5. Le guide de l'adjudication

Version 2 : l'inventaire des constructions se juge par la liste fermée (§ 4.2 bis) ; un désaccord de précision se
juge comme une lecture s'il change Φ, comme une forme sinon ; les désaccords de forme se départagent par le § 5 du
guide. Le reste ne change pas.

## 6. Les listes

- `NOTATIONS_CITEES.txt` : 135 notations (58 en v1, toutes gardées). Elles sont relevées par trois moyens : les
  notations écrites dans les guides, les fiches et ce document ; les citations « … » égales à un libellé anglais ou français de la
  base ; les citations partielles d'un libellé d'une unité du pilote ou de ses voisines. Ce relevé est conservateur :
  il garde des mots isolés égaux à un libellé (« Christ » : 11D ; « creation » : 58) et des préfixes de notation
  (11HH, 25GG, 31AA, 98B).
- `GROUPES_EXCLUS_SCELLE.txt` : recalculé de la même façon qu'en v1 (chaque parent par `enfant/3`). Il compte 127 parents
  au lieu de 50, et 1043 notations dans leurs groupes au lieu de 291. Les parents de la v1 sont tous gardés.
- Les exemples inventés (« a woman bathing », « the dance of Salome », « after the Flood », « turned into a tree »,
  « old men and women », « the three Musketeers ») ne sont égaux à aucun libellé de la base.

---

## 7. Ce qui ne change pas

- Les définitions de la typologie (les onze fonctions, les constructions voisines), Φ comme lecture fidèle du libellé,
  les sept sources qui excluent et elles seules, la lecture stricte du savoir encyclopédique (il n'exclut rien).
- Les trois classes de représentabilité, la règle fixe des éléments hors du langage, les limites L1 à L9.
- Le marquage dans son principe (le parent, toutes les sœurs, l'hérité) : la v2 n'ajoute que les cas limites.
- `contexte_ancetres` et `elements_facultatifs` hors de Φ ; Φ est la métrique principale, et Φ ∧ contexte une mesure
  de sensibilité.
- L'adjudication selon l'option (b) de F-22 ; les classements ; les deux journaux de règles.
- Les décisions de la v1 (`../guide/DECISIONS_V1.md`).

---

## 8. Les points qui demandent une décision

Aucun de ces points ne change un fondement. Ils sont appliqués dans la v2 sous la forme indiquée, sauf si
l'orchestrateur en décide autrement.

- **E1. Le « ~ » commun au parent et aux sœurs.** La v2 écrit tout « ~ » par un `theme` (L1). La typologie classe
  déjà « X ~ meals » en L1. Un « ~ » non distinctif rend donc la lecture `non_representable`, alors que l'élément ne
  distingue pas la notation (47D8(PLANE), 12B64, 44B51…). Faut-il compter les contextes partagés ? C'est une question
  de fondement (la représentabilité d'un élément non distinctif), non tranchée ici. Le marquage garde l'information,
  ce qui permet une mesure de sensibilité.
- **E2. La fonction `epithetes_coordonnees`** est ajoutée à la liste fermée, comme `paire_lexicalisee` en v1. Elle est
  à confirmer. Si elle est refusée, la réécriture en `autre` (avec une description) est mécanique.
- **E3. L'identité du générique (§ 4.9)** repose sur une source : le gabarit commun au parent et aux sœurs. La lecture
  « un autre personnage » est écartée par cette source, et non par le savoir encyclopédique. À confirmer comme usage
  admis de la source `parent` et `soeurs`.
- **E4. Le titre d'œuvre et la relation temporelle.** Un titre d'œuvre est un `source_texte` (L2). « avant X » est
  aussi un `source_texte` (L2). Ces deux choix rendent les lectures non représentables ; ils sont à confirmer.
- **E5. Le D8 se lit sur la notation.** L'accord sur `subdivision` devient presque mécanique et gonfle κ. Je recommande
  de publier κ avec et sans les constructions D8.
- **E6. La liste des mots de rubrique** après un tiret (aspect(s), specific aspects, addition, life-story, story,
  histoire, vie, scenes, scènes, episodes, cycle) est fermée par le guide, sans source extérieure. Elle est à revoir au
  prochain pilote.
- **E7. L'élément `type` et la liste de clés.** Ce sont deux ajouts d'écriture : ils ne changent ni nr-1 ni le
  langage des requêtes. La normalisation de la mesure d'accord doit convertir l'élément `type` en atome `type` du
  référent, et une liste de clés en une clé et ses alias. Sinon, deux écritures équivalentes compteront comme
  différentes.
- **E8. L'alignement des constructions.** Avec la v2, D8 et D9 couvrent le libellé entier, et peuvent donc avoir la
  même étendue que d'autres constructions. L'alignement par la seule étendue risque d'apparier au hasard (le défaut de
  45C14(LANCE)). Je recommande d'aligner par la paire (déclencheur, étendue), où le déclencheur se lit sur la fonction.
- **E9. Les nouvelles citations et la partition scellée.** Je n'ai pas ouvert la partition (`banc_compilation/partition/`).
  Si l'échantillon scellé est déjà tiré, il faut vérifier qu'il ne contient aucune notation de `NOTATIONS_CITEES.txt`
  hors de la v1, ni aucun membre des nouveaux groupes exclus. En cas d'intersection, l'exemple est à remplacer dans le
  guide ; on ne modifie pas l'échantillon.

## 9. Un défaut de la v1, non corrigé dans la v1

Les lignes 4 à 7 de `../guide/GUIDE_ANNOTATION.md` contiennent une phrase mal raccordée : « … consignées dans un
document qui n'est pas pour les annotateurs. Ces deux documents ne sont pas pour les annotateurs : … ». La v1 est
figée, et le défaut y reste. L'en-tête de la v2 est réécrit.

## 10. Les contrôles

- Les 8 fiches exemplaires passent le schéma 2 et les contrôles croisés du § 10 du guide. Ces contrôles couvrent : les
  étendues et les `mots` ; les identifiants ; le `choix` et les précisions en alternative ; D8 et D9 sur le libellé
  entier ; une précision par marque ; l'élément `type` ; les concepts déclarés.
- Il y a 30 contre-épreuves de fiche, toutes rejetées, et 4 contre-épreuves de décision, toutes rejetées. Les 3 témoins
  positifs sont acceptés : une paire lexicalisée avec indice, des précisions en alternative, une alternative avec la
  précision choisie.
- La recherche des termes du compilateur ne trouve rien dans les guides, les schémas et les exemples.
- `SHA256SUMS.txt` couvre tous les fichiers du dossier, sauf lui-même.
