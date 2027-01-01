# Contenu représenté, œuvre elle-même, simple mention : conventions et critère des règles de filtrage (1.1, 1/1)

**Origine.** Arbitrages de la propriétaire du 31/12, § 6 (deux périmètres, preuves et évaluations séparées, conventions
fixées avant les prochaines mesures) et § 9 (critère des règles de filtrage : seuils, tailles et non-régression fixés
d'avance). **Portée.** Ce texte vaut pour toute mesure préinscrite à partir d'aujourd'hui. Il ne change aucun verdict
passé : les échecs publiés (`docs/mesures/FIGURATION_2512.md`, `docs/mesures/PORTEE_2712.md`) restent des échecs, et
aucune option ne devient activable par relecture d'anciens jugements. Il ne change pas non plus le moteur.

## 1. Les trois catégories

| Catégorie | Ce qui en relève | Un code peut-il être juste ? |
| --- | --- | --- |
| **Contenu** | ce que l'œuvre montre : figures, objets, actions, sujet, et le genre de la représentation (paysage, portrait, nature morte) | oui, dans le périmètre du contenu |
| **Œuvre** | ce que l'œuvre est : type matériel (tableau, tapisserie, estampe), support, technique, cadrage, état | oui, dans le périmètre de l'œuvre seulement |
| **Mention** | ce que le texte nomme sans le dire figuré : auteur, commanditaire, propriétaire, lieu de fabrication ou de conservation, événement rapporté, titre d'une autre œuvre, inscription | non, dans aucun des deux périmètres ; l'annotation garde la marque |

Règles de frontière :

- **Implication.** Un code de contenu est juste si le texte dit que l'œuvre montre ce contenu, ou si cela suit du sens
  des mots (un moine est un homme). Ce qui est seulement probable, ou une partie non dite (une femme n'établit pas «
  tête »), ne suffit pas.
- **Œuvre dans l'œuvre.** Un tableau peint dans le tableau est du contenu. « Le tableau représente un lion » ne donne «
  tableau » que dans le périmètre de l'œuvre.
- **Titre.** Un titre n'est pas une preuve de figuration (F-37, Q-R1). Un code que seul le titre de l'œuvre décrite
  justifie est faux pour le contenu, avec la marque `titre` : il relève du canal des sujets déclarés
  (`docs/CANAL_SUJETS.md`). Le titre d'une autre œuvre est une mention.
  *Précision du 1/1, avant toute nouvelle mesure :* est un titre ce qui est donné comme tel (le champ titre, des guillemets, « titre factice »,
  une ligne identique au champ titre, même si elle décrit : le champ l'emporte, comme le veut F-37). Une première ligne qui décrit et qu'aucun champ
  ni aucun signe ne donne comme titre est du contenu, même si la suite n'est faite que de mots-clés. Dans le doute, marque `titre`. La variante qui
  compte comme contenu une ligne de titre qui décrit est publiée à côté.
- **Cadrage.** « En buste » est une caractéristique de l'œuvre. Il ne justifie pas 31A222 (« chest, bust ») comme
  contenu. C'est un choix de l'orchestrateur, modifiable par la propriétaire ; l'autre variante est toujours publiée à
  côté. « En pied » et « à mi-corps » suivent la même règle (précision du 1/1), sous la même clé `buste`.
- **Mention figurée.** Un commanditaire ou un lieu que le texte dit figuré est du contenu.
- **Nié, absent, effacé, supposé.** Aucun code juste, dans aucun périmètre. « Probablement saint Pierre » ne donne pas
  saint Pierre ; « la chaise de l'abbé » ne donne pas l'abbé.
- **Les deux à la fois.** Un code peut être juste dans les deux périmètres ; chacun se juge à part.

## 2. Jugement et preuves

**Feuille d'annotation.** Pour chaque couple texte et code : `contenu` (`juste`, `fausse`, `indecidable`), `oeuvre`
(`oui`, `non`, `indecidable`), et, si le contenu est faux, la marque `titre`, `mention` ou `autre` (`oeuvre: oui` suffit
à dire le reste). La clé `buste` reste. Les annotations faites par un modèle le disent, et l'accord entre modèles n'est
pas présenté comme une validation indépendante.

**Évaluation.** Chaque périmètre a sa précision, son rappel et ses volumes. On ne les additionne jamais. Les jalons de
la V1 se comptent sur le contenu. Un code juste seulement pour l'œuvre est faux pour le contenu.

**Preuves.** Une preuve de contenu s'appuie sur des assertions de portée `represente`, plus l'atome `genre`, seul à
accepter la portée `oeuvre`, et seulement pour un genre de représentation (liste `genre/1` et `genre_mode/1` de
`libelles_iconclass.pl` : paysage, portrait, vue, nature morte…). **Le moteur ne respecte pas encore cette règle.**
Quand la tête d'un libellé est un genre, `requetes_iconclass.pl` fait un `genre(W)` de chaque mot du libellé, en
disjonction : la requête de 48C510 contient `genre(painting)`, celle de 71O921 `genre(tile)`. C'est le cas de 384 des
494 requêtes de type `genre` de la base de mesure (une par notation et par langue).
Le type matériel de l'œuvre peut donc appuyer un code de contenu. Une preuve qui passe par un `genre(W)`
hors de la liste se range dans le périmètre de l'œuvre à l'évaluation, et le défaut est à corriger dans la compilation.
Une preuve de l'œuvre s'appuierait sur des assertions de portée `oeuvre` seulement, et ne se combinerait pas à une
preuve de contenu. Aujourd'hui, le moteur n'a **pas** de sortie pour le périmètre de l'œuvre. En ajouter une demande une
spécification à part, sous option désactivée. Une règle de retrait qui enlève au contenu un code juste pour l'œuvre a
raison dans son périmètre, mais ce code est alors perdu pour l'indexation. L'activation d'une telle règle suppose donc
que ces codes restent accessibles, marqués comme relevant de l'œuvre.

## 3. Le critère d'une règle de filtrage

**Pourquoi un nouveau critère.** P4 (PR 162) comparait la part de codes justes parmi les retraits à la précision du
premier rang, qui est de 0 à 5 %. La borne d'un petit échantillon ne passe presque jamais dessous : un seul code juste
sur 149 retraits donne déjà 3,7 %. P4 traitait aussi les codes d'un même texte comme indépendants, alors que les 339
retraits d'`oeuvre_sujet` viennent de quelques dizaines de textes. Le nouveau critère demande deux choses distinctes :
que la règle **choisisse** ce qu'elle retire, et qu'elle **perde peu** de codes justes.

**Deux cases**, d'après le bras sans option. `A` : définition compilée et appui par mot égal. `B` : tout le reste du
premier rang.

**Textes.** On lit un nombre de notices neuves fixé par la préinscription, dans l'ordre d'une permutation tirée
d'avance. Un texte est **exposé** si sa lecture (ses assertions) diffère entre les deux bras. Les autres ont la même
lecture, donc les mêmes codes : un contrôle le vérifie sur 300 textes non exposés par langue, et une seule différence
arrête la mesure. Les deux bras complets ne tournent que sur les textes exposés. Un texte incomplet dans un bras est
écarté et compté.

**Ce qu'on juge**, à l'aveugle, retraits et témoins mêlés :
- tous les codes de `A`, retirés ou gardés, des textes où la règle retire au moins un code de `A` (textes **touchés**) ;
- 200 codes tirés au hasard parmi les codes de `A` des autres textes exposés ;
- des retraits de `B`, et autant de codes de `B` du bras sans option, tirés au hasard dans les textes exposés. Leur
  nombre, au moins 300 de chaque, est fixé par la préinscription d'après un calcul de puissance : avec 300, F4 échoue à
  coup sûr si la règle retire plus de 5 % environ de `B`, sa précision étant de 2 %.

Si une population est plus petite que le nombre prévu, on la juge toute.

**F2, la sélectivité.** On tire un retrait au hasard dans chaque texte touché. `j` est le nombre de justes parmi eux.
`E` est le nombre attendu si la règle retirait au hasard dans ces mêmes textes : la somme, sur les textes touchés, de la
part de codes justes parmi tous leurs codes de `A` avant retrait. Comparer à l'intérieur des mêmes textes évite de
créditer la règle d'agir dans des textes plus difficiles que les autres.

**F3 et F4, la perte.** Elles portent sur l'ensemble fini des notices lues, non sur toutes les notices possibles : un
tirage au hasard de codes y est donc valide, même si les codes sont groupés par texte. `L_A` est le nombre de codes
justes retirés de `A` (tous jugés). `L_B` est la borne supérieure des justes retirés de `B`, `J_A` et `J_B` les bornes
inférieures des justes du bras sans option dans les textes exposés.

| | Critère | Seuil |
| --- | --- | --- |
| **F1** | elle ne fait que retirer | 0 code ajouté, 0 statut renforcé. Un ajout la sort de ce critère : elle relève d'un critère d'ajout, à préinscrire |
| **F2** | elle est sélective : au moins deux fois moins de justes qu'un retrait au hasard dans les mêmes textes | borne supérieure de Poisson de `j` ≤ `E` / 2 |
| **F3** | elle perd peu là où les codes sont les plus sûrs | `L_A` ≤ 5 % de `J_A` |
| **F4** | elle perd peu en tout | `L_A` + `L_B` ≤ 10 % de `J_A` + `J_B` |
| **F5** | pas de régression sur la série visible de cas opposés, ni sur les tests | 0 paire perdue, 0 échec nouveau |

**Bornes.** F2 : unilatérale à 95 %. F3 et F4 : Clopper-Pearson, chaque borne à un risque de 5 % divisé par le nombre de
bornes du critère. Si la préinscription met plusieurs règles à l'essai, tous ces risques sont encore divisés par leur
nombre. Une version d'une règle n'a qu'un essai ; une version corrigée se mesure sur d'autres notices. Les `indecidable`
comptent contre la règle : justes dans `j`, `L_A` et `L_B`, faux dans `E`, `J_A` et `J_B`.

**Quand la mesure ne peut pas conclure.** F2 demande que `E` vaille au moins deux fois la borne à zéro juste, soit 6,0
pour une seule règle (7,4 pour deux). En dessous, la règle est **non évaluable**, donc non qualifiée. F4 peut échouer
par manque de codes jugés : c'est un échec, dit comme tel. On ne prolonge pas le tirage après avoir vu un jugement.

**Verdict.** Il se prend sur le contenu, langue par langue, et une règle n'est activable que si elle est qualifiée dans
les deux. On publie toujours, à côté : les codes faux retirés pour 1 000 notices lues, la précision de `A` avant et
après, les codes justes pour l'œuvre retirés, les variantes `buste` et `titre`. Une règle qualifiée qui ne retire
presque rien est dite sans effet utile.

**Dimensionnement**, sur les 1 940 notices déjà vues, qui servent à prévoir et jamais à qualifier. `oeuvre_sujet` y
touche 3 textes français sur 1 280 et 6 textes anglais sur 660. Sur notices, la précision de `A` était de 47 % en
français et 23 % en anglais (`docs/mesures/FIGURATION_2512.md`). Atteindre `E` = 6 demande donc environ 13 textes
français et 26 textes anglais, soit au moins 5 500 et 2 900 notices lues ; `E` = 13, qui laisse passer deux codes
justes, en demande un peu plus du double. En simulation, à cette seconde taille, une règle à la limite du seuil F2 passe
dans moins de 2 % des cas, et une règle dix fois plus sélective que le hasard dans 78 %. Ces notices viennent du vivier
du 27/12 (270 204 en français, 12 277 en anglais ; `/mnt/project-files/lot_dev_2712/LISEZMOI.md`), avec l'accord du fil
du banc. `identites` ne retire qu'un code de `A` sur les 1 940 notices : elle restera sans doute non évaluable ainsi.

**Ce qui est connu d'avance.** Ces seuils ont été choisis après la publication de la PR 170 : seules des notices neuves
peuvent donc qualifier une règle.
