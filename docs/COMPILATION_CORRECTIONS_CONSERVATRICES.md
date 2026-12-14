# Les corrections conservatrices C1 à C9 de la compilation des définitions (chantier A, 14/12)

Rôle : ingénieur Prolog. Applique la décision de la propriétaire du 14/12 : « signaler explicitement comme partielles les
compilations dont une perte sémantique est démontrée ». La liste fermée et les raisons nommées viennent de la révision
proposée des fondements (§ 3 de la proposition de l'architecte formel, hors dépôt). Ce document décrit ce que le code fait ;
il ne modifie pas `FONDEMENTS.md` (la révision du texte est un arbitrage à venir).

## 1. Principe

Chaque correction **retire** des conclusions : une compilation qui serait `compilee` devient `partielle` (`non_prise_en_charge`
pour C7), avec une raison nommée. Aucune requête n'est modifiée, aucune conclusion n'est ajoutée, le sens de `partielle`
(jamais exploitable) est inchangé, aucun statut nouveau n'est créé.

**Invariant, vérifié par construction et par mesure.**
- Les raisons des corrections ne s'ajoutent qu'à une compilation qui serait `compilee` : une compilation déjà `partielle`,
  `non_prise_en_charge` ou `invalide` est inchangée (statut, requêtes, raisons). Dans `compiler/3`, les raisons sont émises
  sous la forme `nouvelle(R)` et ne sont retenues qu'après le calcul de l'ancien statut.
- Une compilation qui reste `compilee` garde la même requête suffisante et la même nécessaire.
- Un détecteur qui lève une exception ou échoue ne se tait pas : il rend la compilation partielle avec
  `detecteur_en_erreur(Nom, Exception)` ou `detecteur_en_echec(Nom)`. (La mesure : zéro.)
- Une perte se démontre par un **critère écrit et déterministe**. Quand un critère demande un jugement (reconnaître une
  énumération), seule la reconnaissance par les critères écrits garde l'union ; sinon la compilation est partielle.

**Ordre imposé** : C4 avant toute correction de P15 (la lecture d'un nom de subdivision comme `nom`). Le code ne touche pas à la
lecture des noms propres : C4 est en place, P15 n'est pas corrigée.

Où : `oedipamaas/socle/fidelite.pl` (critères de C1, C5, C6, C7, C8, C9, avec leur énoncé en tête) ; `requetes_iconclass.pl`
(C2, C3, C4, câblage) ; `outils/requetes/compiler_tout.pl` (C8 et C9 sur l'ensemble). Le noyau (`satisfaction.pl`,
`verificateur.pl`, `raisonnement.pl`) n'est pas touché.

## 2. Les critères, par correction

| # | raison | critère (écrit, déterministe) |
|---|---|---|
| C1 | `coordination_non_resolue(Termes)` | une coordination de classes (au moins deux segments) est une union seulement si **(a)** aucun segment n'a de contre-indice lexical : possessif (trait `Poss=Yes`, his, her, son, sa…), « as », « comme », « tant », verbe ou auxiliaire, numéral (NUM ou nombre en lettres), préposition autre que of, de, du, des, d' ; **(b)** aucun nom propre (PROPN, ou majuscule non initiale), sauf si chaque segment n'est qu'un nom propre, auquel cas **(d1)** est exigé seul ; **(c)** l'autre langue, si elle a un libellé, a le même nombre de segments bruts (coupés aux seuls séparateurs) et aucun contre-indice (a) ; **(d)** un indice positif : (d1) les têtes de tous les segments, deux à deux, ont un hyperonyme commun (ou une classe, pour une instance) à deux niveaux au plus de chacune, à quatre niveaux au moins sous la racine de WordNet ; (d2) chaque segment est un mot clé d'Iconclass de la notation ; (d3) l'autre langue existe et vérifie (c) ; **(e)** pas de paire lexicalisée (« tête1 and tête2 » n'est pas un mot de K). |
| C2 | `non_couvert(Mot)` | tout mot alphabétique du libellé, hors classes fermées (`mot_ferme`), métalangage, titres (St., saint) et segments « e.g. », quelle que soit son étiquette (PROPN, NUM, INTJ, X, ADV, SYM…), doit être couvert par un atome (mêmes règles de couverture qu'avant, plus : le nom normalisé sans accents, les parties d'un mot à trait d'union). Un segment sans condition (écarté de l'union) ne couvre aucun de ses mots. Un titre cité en tête (`'Feiertagschristus', Christ with…`) est un second nom de la notion : métalangage. Une partie de gabarit sans condition dont un mot n'est pas couvert : `aspect_non_lu(Partie)`. |
| C3 | `sujet_du_genre_non_representable` | dans la branche `genre`, seuls les mots de `genre/1` et `genre_mode/1` deviennent `genre(W)` ; toute autre unité (mot plein, nom propre, personne héritée) rend la compilation partielle. |
| C4 | `difference_non_lue` | la branche `gabarit` lit le nom et le gabarit ; si du texte suit la parenthèse fermante du nom (`95A(CADMUS)21`), la différence de la subdivision n'est pas lue : partielle. La branche ne change pas. |
| C5 | `contexte_coupe` | un libellé « contexte : termes » n'abandonne le contexte que si tous les termes définis sont, dans K, des hyponymes (ou instances) de la tête de l'un des segments du contexte ; sinon, ou si K ne connaît pas un terme, le contexte est exigé et non lu. |
| C6 | `exclusion_non_representee`, `residuel_non_represente` | toute partie du libellé (principale ou de gabarit) qui porte la marque `exclusion(_)` ou `residuel` de `pretraiter/3`. |
| C7 | `reference_textuelle` | le libellé tout entier est un livre de la liste fermée (la Bible, en anglais et en français, `fidelite:livres/1`) suivi de numéros, éventuellement entre parenthèses : `non_prise_en_charge`, sans requête (jamais `type(judge)`). |
| C8 | `collision_de_soeurs(N2)` | deux notations de même parent et de même langue, **toutes deux `compilee`**, dont les suffisantes sont identiques à un renommage des variables et à l'ordre des conjoints et disjoints près, et dont les libellés ne sont pas synonymes (les mêmes mots dans un autre ordre le sont) : les deux sont partielles, une raison par sœur. L'identité syntaxique est une condition suffisante de l'équivalence que décide le comparateur du noyau : le critère en est un sous-ensemble. |
| C9 | `divergence_des_langues` | la même notation, **`compilee` dans les deux langues**, dont les suffisantes diffèrent par : une union d'un côté (racine `ou`) et une conjonction de l'autre (racine `et`) ; une relation (`relation`, `role`, `meme`) d'un seul côté ; le nombre de variables. Les deux sont partielles, à adjuger. |

C8 et C9 se décident sur l'état de l'ensemble après C1 à C7, indépendamment l'un de l'autre. Elles comparent plusieurs
compilations : `fidelite:corriger_voisinage/2` (appelée par `compiler_tout.pl`) ; `requetes_iconclass:compiler_avec_voisins/3`
les applique à une seule notation. `compiler/3`, appelé seul, n'applique que C1 à C7.

## 3. Choix de lecture à connaître

- **Aucune compilation déjà non `compilee` n'est modifiée**, donc ses raisons n'incluent pas les raisons nouvelles (par exemple
  24C216 reste `partielle` par `parenthese_non_lue`, sans `coordination_non_resolue`).
- C7 : « tête de libellé » est lu comme « le libellé est la référence » ; « Exode (2ième part.) : la marche d'Israël… » décrit et
  n'est pas une référence.
- C1 : l'identité entre « énumération » et « alternative » est reconnue par le même critère ; il n'y a pas de critère pour la
  coprésence, la possession ou le thème, que la révision laisse à un arbitrage (A1).
- C1 (c) compte les segments bruts : l'étiqueteur français range « religieuses » en adjectif (11P3152) et la jointure des segments
  sans nom les fusionne ; les compter bruts évite de ne pas reconnaître une énumération vraie pour une erreur d'étiquetage.
- Les compilations déjà `partielle` pour une autre raison restent invisibles aux nouveaux détecteurs (décompte des
  corrections : voir `docs` de la mesure du chantier).

## 4. Ce que les corrections ne couvrent pas

Voir le rapport de l'implémentation : les règles « parenthèses non lues hors scène et classe », « possessifs sans relation dans
une scène », « marque alternative ignorée », « facultatif marqué exigé dans la nécessaire » (A7) n'entrent dans aucune raison de
C1 à C9 ; elles restent `compilee`. Elles demandent une décision (arbitrage) ou une raison nouvelle.

## 5. Effet mesuré (index de la base du 07/12, copie ; 81 394 compilations)

Avant : `compilee` 18 253, `partielle` 46 695, `non_prise_en_charge` 16 087, `invalide` 359. Après : `compilee` 13 578, `partielle`
51 356, `non_prise_en_charge` 16 101 (+14, C7), `invalide` 359. L'index avant est celui du code de 3cddcfc, identique octet pour
octet à l'index de la base. Contrôle de l'invariant sur les 81 394 lignes : aucune ligne qui n'était pas `compilee` ne change ;
aucune `compilee` qui le reste ne change ; toute `compilee` qui cesse de l'être garde la même requête et les mêmes raisons, avec
des raisons ajoutées (zéro violation).

Passages `compilee` vers `partielle` ou `non_prise_en_charge`, par langue (unités qui portent la raison ; la somme dépasse le
total quand une unité porte plusieurs raisons) :

| correction | raison | en | fr |
|---|---|---|---|
| C1 | `coordination_non_resolue` | 378 | 547 |
| C2 | `non_couvert`, `aspect_non_lu` | 356 | 295 |
| C3 | `sujet_du_genre_non_representable` | 198 | 198 |
| C4 | `difference_non_lue` | 1 027 | 154 |
| C5 | `contexte_coupe` | 34 | 71 |
| C6 | `exclusion_non_representee`, `residuel_non_represente` | 88 | 94 |
| C7 | `reference_textuelle` (non prise en charge) | 7 | 7 |
| C8 | `collision_de_soeurs` | 28 | 37 |
| C9 | `divergence_des_langues` | 646 | 646 |
| total des passages | | 2 704 (2 697 + 7) | 1 971 (1 964 + 7) |
| `compilee` restantes | | 6 540 (de 9 244) | 7 038 (de 9 009) |

Le détail (attribution marginale, raisons ajoutées) est dans les fichiers de mesure du chantier, hors dépôt. Ces mesures sont
gardées : le rappel baisse, c'est l'effet attendu (« moins de `compilee`, aucun code de plus »).

## 6. Corrections après la revue ciblée (14/12) : spécification de l'orchestrateur

La revue de C1 à C9 confirme la conservativité. Elle trouve sur l'index des pertes démontrées que la liste ne couvre pas
encore, ainsi que deux assouplissements de C2 trop larges. Chaque point ci-dessous **retire** seulement, selon le principe du
§ 1 et l'invariant du § 1 : les raisons ne s'ajoutent qu'à une compilation qui serait `compilee`, aucune requête ne change. Les
points R1 à R5 corrigent C1 et C2. Les points C10 à C13 sont des raisons nouvelles. Elles relèvent de la décision du 14/12, car
chaque perte est démontrée par un contre-exemple exécutable (`etablissable` sur un graphe minimal qui ne satisfait pas la
définition).

| # | raison | critère (écrit, déterministe) | témoins (contre-exemples de la revue) |
|---|---|---|---|
| R1 (C2 a) | `non_couvert(Mot)` | Le titre cité en tête n'est du métalangage que si : (1) il va d'un guillemet ouvrant au guillemet fermant suivant, sans guillemet à l'intérieur ; (2) une virgule le suit ; (3) le premier mot après la virgule n'est ni ADP, ni VERB, ni AUX, ni SCONJ, ni CCONJ. Sinon, ses mots doivent être couverts. | 11P1184 fr, 11L61 en partielles ; 11D3279 reste compilee |
| R2 (C2 b) | `non_couvert(Mot)` | Un mot à trait d'union n'est couvert par ses parties que si un seul et même atome les couvre toutes. | aucune compilation ne change (mesure de la revue) |
| R3 (C1 i) | `coordination_non_resolue(Termes)` | Ellipse. La coordination n'est pas une union si un segment commence par une préposition (« de villages »), ou si un complément introduit par of, de, du, des, d' figure dans certains segments mais pas dans tous (complément partagé élidé). | 49G83 en, 61E fr, 47B211 fr partielles |
| R4 (C1 ii) | `coordination_non_resolue(Termes)` | Le critère (c) vaut aussi pour (e) : si l'autre langue a un contre-indice (a) ou une paire lexicalisée (e), la coordination n'est pas une union dans cette langue. | 34B121 fr, 41C331 fr partielles |
| R5 | exception | Pas de repli silencieux. `compiler/3` lève une exception si la morphologie n'est pas chargée. Pour la lecture de l'autre langue, une erreur n'est pas confondue avec l'absence de libellé : l'erreur rend la compilation partielle par `detecteur_en_erreur`, et seule l'absence avérée vaut « absente ». Le code mort `avec_langue/2` est retiré. | `test_analyse_corrigee_spec` sous `charger_ressources` est à requalifier en conséquence (par le test-engineer) |
| C10 | `possessif_non_lie(Mot)` | Le libellé contient un déterminant possessif (trait `Poss=Yes` ; his, her, its, their, son, sa, ses, leur, leurs), et la suffisante n'a aucun atome `relation`, `role` ou `meme` qui lie la variable du nom possédé à une autre variable. | 42B541 fr « tuer son père » partielle |
| C11 | `groupe_lu_comme_union` | Branches individu et récit : la suffisante est une union de noms (un `ou` de `nom`, ou un `nom` à plusieurs clés), et le libellé désigne le groupe. Le groupe est désigné par un numéral (NUM ou nombre en lettres), par together, ensemble, all, tous, toutes, ou par un nom de subdivision au pluriel (« HOLY HELPERS », « SAGES »). | 11H(FOURTEEN HOLY HELPERS) en/fr, 98B(SEVEN SAGES) en/fr partielles |
| C12 | `non_couvert(Mot)` (C2 étendue) | Les mots restrictifs ne sont pas de classe fermée au sens de C2 et doivent être couverts. Liste fermée : en only, both, alone, sole, solely, single, one, two ; fr seul, seule, seuls, seules, seulement, uniquement, un, une, deux (y compris « les deux », « tous les deux »). Les autres numéraux suivent déjà la règle de C2 (tout NUM doit être couvert). | 31A4191 en, 31A2611 en partielles |
| C13 | `contexte_coupe` (C5 étendue) | Le contexte n'est abandonné que si, en plus de la condition de C5, la tête du segment de contexte n'a aucun modificateur : adjectif autre qu'un nom propre déjà couvert, adverbe (together, ensemble), numéral ou complément prépositionnel. | 92A en partielle |

**Hors de ce lot** (arbitrages de la propriétaire, `docs/BILAN_NOYAU_0_4.md`) :
- le critère (d3) de C1, qui seul retient 208 unions (dont 43C7361 « child and rain »), alors que le témoin 41B2 « hearth and stove » ne passe que par lui ;
- A3 et A6 (11Q73213 « godfather and godmother ») ;
- A7 (CE22, « (or …) », facultatif dans la nécessaire) ;
- « (in general) » ;
- A4 (désignation par le nom seul) ;
- un nom faux dans une liste (98B(SEVEN SAGES) contient GREECE), défaut de données à corriger à la source et non par la compilation.

**L'index d'après n'est pas une base de certification** : le gel des familles (A8) est maintenu.

### 6.1 Précisions de l'orchestrateur après les tests de spécification (14/12)

- **C10, « lier ».** Un possessif renvoie à un possesseur, qui est une autre entité du libellé : l'agent ou le sujet, ou
  l'individu de la notice. Le nom possédé est **lié** seulement si un atome `relation`, `role` ou `meme` relie sa variable à
  la variable de **ce possesseur**. Un `role` qui rattache le possédé à un événement ne le lie pas au possesseur : dans
  42B541 fr, « tuer son père », `role(e, patient, père)` ne dit pas de qui est le père, et la compilation est partielle. Si
  le possesseur n'a pas de variable dans la requête (branches individu et récit, où l'individu est un `nom`), le possédé
  n'est pas lié. 11H(BERNARD)41 fr, « ses moines », est partiel : n'importe quels moines suffisent. C'est voulu (perte
  démontrée), et l'effet est mesuré par branche.
- **C11, alias.** Quand l'union porte sur des clés qui sont des alias d'un même individu, et que le numéral vise une autre
  entité (11I62(JUDAS MACCABEUS)71, « and his five brothers »), C11 peut s'appliquer. La compilation est de toute façon
  partielle, puisque les frères ne sont pas exigés. Ce déclenchement en trop est conservateur : on l'accepte et on le
  déclare, sans affiner.
- **C12, « un » et « une ».** En français, « un » et « une » ne comptent comme restrictifs que si l'étiqueteur les range en
  NUM ; l'article (DET) n'est pas visé. En anglais, « one » compte toujours.
- **R5, forme et portée.** Sans morphologie chargée, `compiler/3` lève
  `error(existence_error(ressource, morphologie), context(compiler/3, _))` **pour toute notation**, qu'elle demande la
  morphologie ou non : on ne laisse aucun cas silencieux.
- **R2, couverture.** « Un atome couvre une partie » signifie que la forme normalisée de la partie est parmi les mots que
  couvre cet atome, selon la même règle que pour un mot entier. Un témoin synthétique est permis : un trait d'union dont
  les parties sont couvertes par deux atomes différents donne `non_couvert`.
- **Tests dérivés.** Les tests dérivés des critères écrits (dv1 à dv4) restent. S'ils échouent après l'implémentation,
  l'orchestrateur tranche entre le critère et le code.
- **`test_analyse_corrigee_spec.pl`** accepte `libelles_lus.pl` comme `test_compilation_fidelite.pl`, au lieu de sauter le
  groupe quand seul le `.qlf` manque.
