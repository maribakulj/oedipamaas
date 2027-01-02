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

### 6.2 C8 et C9 monotones (orchestrateur, 14/12, après la mesure du § 7)

La mesure du § 7 montre 19 lignes `partielle` (par `divergence_des_langues` seule) devenues `compilee` : leur langue jumelle
est devenue `partielle` pour une raison nouvelle, et C9 ne compare que deux `compilee`. C'est contraire au principe du § 1
(rien ne devient `compilee`). Une divergence entre les deux langues montre qu'au moins un côté est infidèle ; savoir que
l'autre côté l'est pour une autre raison ne prouve rien du premier. Décision :

- **C9 :** la comparaison des suffisantes se fait dès que les deux langues ont une suffisante, quel que soit le statut de la
  jumelle (`compilee` ou `partielle`) ; la raison `divergence_des_langues` est donnée **à chaque côté** qui a une suffisante
  (une `compilee` devient `partielle` ; une `partielle` reçoit la raison en plus). Les trois cas de divergence sont
  inchangés.
- **C8 :** même extension : deux sœurs (même parent, même langue) qui ont chacune une suffisante, quel que soit leur
  statut, aux suffisantes identiques au sens du § 2 et aux libellés non synonymes, reçoivent toutes deux
  `collision_de_soeurs(N2)`.
- Une ligne `non_prise_en_charge` ou `invalide` n'a pas de suffisante : elle n'entre pas dans la comparaison.
- Ainsi C8 et C9 ne font que croître avec les raisons des corrections qui précèdent : aucune correction ne peut plus rendre
  une ligne `compilee` par leur jeu. Pas de double compilation.
- Effet attendu : les 19 lignes redeviennent `partielle` ; les 27 lignes retrouvent `divergence_des_langues` ; des
  `compilee` dont la jumelle était déjà `partielle` avec une suffisante divergente deviennent `partielle`. Cet effet est
  mesuré et rapporté au § 7, séparément de celui de R1 à C13.
- Critère d'acceptation, sur l'index : aucune transition vers `compilee` ; les lignes `compilee` restées `compilee` ont une
  requête inchangée.

Point laissé ouvert, non couvert par C11 : le pluriel d'un nom de subdivision (« HOLY INNOCENTS », « DANAIDS ») ; la règle
morphologique de WordNet donnerait des faux positifs (« PIETAS », « VIRTUS »).

### 6.3 Après la revue ciblée de R1 à C13 et du § 6.2 (orchestrateur, 14/12)

La revue confirme la conservativité (aucune transition vers `compilee`, aucune requête modifiée, aucune raison perdue)
et relève les points suivants. Décisions :

- **C10, conformité au § 6.1.** Le code acceptait un lien du possédé vers n'importe quelle entité non événementielle ;
  le § 6.1 exige un lien au **possesseur**. Contre-exemple : 94B231 « Alcmaeon kills Eriphyle, his mother », où le seul
  lien est `meme(mother, Eriphyle)`. Désormais :
  - le possesseur est l'agent ou le sujet de la proposition du possessif ; à défaut, la tête nominale de la racine du
    libellé ; s'il ne se détermine pas, le possessif est non lié ;
  - le possessif n'est lié que par un atome `relation` ou `role` qui relie la variable du possédé à celle du
    possesseur ; un `meme` (apposition) ne lie pas ;
  - effet attendu : de l'ordre de 50 à 70 `compilee` deviennent `partielle` (estimation de la revue, à mesurer).
- **R3, ellipse sur segments joints.** La préposition en tête d'un segment se cherche sur les segments **bruts**, avant
  toute jointure par « / » ou « et/ou » (45B54 fr « réunion de soldats et/ou d'officiers »).
- **C11, groupes coordonnés.** Le déclencheur s'étend aux clés de subdivision qui nomment un groupe par une coordination
  de noms (« & », « AND », « ET ») : 11H(JOHN & PAUL), 11H(CRISPIN & CRISPINIAN). Si la compilation lit ces noms comme une
  union, elle est `partielle` (`groupe_lu_comme_union`). Le pluriel d'un nom de subdivision reste non couvert (§ 6.2).
- **R5, portée.** Aucun `catch(morphologie:…, _, fail)` ne reste dans le chemin de compilation, y compris
  `definitions.pl` (l. 93, 205, 208, 316) et `sujets.pl` (l. 211, 269, 280) : l'absence de morphologie lève l'exception du
  § 6.1 partout où elle est atteinte ; une autre erreur se propage. `compiler_avec_voisins/3` applique la même garde que
  `compiler/3` et ne fait jamais échouer en silence une notation sans libellé (même statut que `compiler/3`).
- **Raisons propres et raisons de voisinage (présentation).** Les raisons `divergence_des_langues` (C9) et
  `collision_de_soeurs` (C8) sont des raisons de **voisinage** : elles disent un symptôme de paire, non une perte
  localisée dans la ligne. Les outils de mesure et le plan de récupération distinguent les raisons propres des raisons de
  voisinage ; la raison primaire d'une ligne est sa première raison propre. Le format de l'index ne change pas. Les bornes
  « raison seule » du plan de récupération se recalculent sur les raisons propres.
- **Condition de la monotonie du § 6.2.** Elle suppose qu'aucune correction ne retire la suffisante d'un seul côté
  d'une paire (comme le fait C7 pour une ligne `non_prise_en_charge`). Une correction future qui le ferait doit le
  déclarer et mesurer les lignes qui sortent ainsi de la comparaison.
- **À déclarer au § 7 :** C12 se déclenche 17 fois sur le générique « one's » ; C13 se déclenche sur 71L13 par le « : »
  d'une référence biblique (hors critère, conservateur).
- **§ 6.2, coût.** Sur un échantillon de 40 des 1 834 lignes déclassées par le seul § 6.2 (un juge, non adjugé), le côté
  `compilee` est fidèle dans 33/40 cas [0,68 ; 0,91], infidèle dans 7/40 [0,09 ; 0,32]. Le § 6.2 est maintenu comme état
  conservateur ; le choix entre le maintenir, le restreindre aux divergences que la raison de la jumelle n'explique pas,
  ou l'adjuger, est un arbitrage du bilan numéroté.

## 7. Effet mesuré après R1 à R5 et C10 à C13 (même index, copie de la base ; 81 394 compilations)

Procédure : celle du § 5 (`outils/requetes/compiler_tout.pl`, `charger_base`, copie de la base ; la base n'est pas modifiée). Avant : le code
de e9a6d73 (C1 à C9), qui redonne les comptes du § 5 (`compilee` 13 578, `partielle` 51 356, `non_prise_en_charge` 16 101, `invalide` 359 ; fichier `index_avant_C1_C9.pl`, dont le nom
est trompeur : c'est l'index APRÈS C1 à C9, et il n'est pas renommé).
Après : `compilee` 13 203, `partielle` 51 731, `non_prise_en_charge` 16 101, `invalide` 359. Aucun détecteur en erreur ou en échec (zéro
`detecteur_en_erreur`, zéro `detecteur_en_echec`). Résultats détaillés, hors dépôt :
`/home/user/donnees/etudes/compilation_A_1412/resultats/r1_c13/` (avec `SHA256SUMS`).

Passages `compilee` vers `partielle` (394 lignes : en 187, fr 207), par langue, en unités qui portent la raison :

| point | raison | en | fr | remarque |
|---|---|---|---|---|
| R1 | `non_couvert` (mots d'un titre cité) | 2 | 2 | 11L61 en, 11P1184 fr, 11P118 fr, 12A2333 en (« slaughtering » est étiqueté VERB) |
| R2 | `non_couvert` (trait d'union) | 0 | 0 | aucune compilation ne change, comme à la revue |
| R3 | `coordination_non_resolue` | 39 | 65 | 14 fr par préposition en tête (« de villages »), 90 par complément partagé élidé |
| R4 | `coordination_non_resolue` | 0 | 3 | 34B121, 41C331 (« cat and mouse », « cup and saucer ») |
| C10 | `possessif_non_lie` | 97 | 121 | par branche, ci-dessous |
| C11 | `groupe_lu_comme_union` | 15 | 15 | individu 13 en, 11 fr ; récit 2 en, 4 fr |
| C12 | `non_couvert` (only, both, one ; un, une NUM) | 36 | 2 | seul « un » étiqueté NUM compte en français |
| C13 | `contexte_coupe` | 3 | 4 | 92A en, 41A772, 41A776, 41A778, 46C144, 71L13, 11P311 |
| R5 | exception | | | aucun effet sur l'index |

C10 par branche (compilations qui passent de `compilee` à `partielle`) : scène en 58, fr 101 ; gabarit en 37, fr 12 ; classe fr 4 ;
individu en 1, fr 3 ; récit en 1, fr 1. C10 s'ajoute en outre à 308 lignes déjà non `compilee` (voir plus bas).

**Invariant.**
- `compilee` qui reste `compilee` : 13 184, toutes inchangées (zéro modifiée). `compilee` qui cesse de l'être : 394, toutes avec la même
  requête suffisante, la même nécessaire, le même type et la même famille, et des raisons prolongées (les raisons d'avant sont un préfixe).
  Rien ne passe en `non_prise_en_charge` ; `invalide` inchangé (359).
- Lignes non `compilee` avant (67 817) : 67 471 inchangées. Les autres sont des effets de l'ordre des corrections, pas de la forme
  `nouvelle(R)`, et se répartissent ainsi :
  - 299 lignes restent `partielle`, requête inchangée, et gagnent des raisons : elles étaient `partielle` par `collision_de_soeurs` ou
    `divergence_des_langues` (C8, C9 se décident après `compiler/3`, donc sur des compilations qui « seraient `compilee` »), ou par une raison
    nouvelle de C1 à C7 (calculée en même temps que les nouvelles : les raisons d'une même passe s'additionnent) ;
  - 27 lignes restent `partielle` mais perdent `divergence_des_langues` : la langue jumelle est maintenant `partielle` pour une raison nouvelle, donc C9 ne la décide plus ;
  - **19 lignes passent de `partielle` à `compilee`** (`devenues_compilee.tsv`) : c'étaient des lignes `partielle` par `divergence_des_langues` seule dont
    la langue jumelle est maintenant `partielle` (R3/R4 pour 10, R1/C12 pour 4, C10 pour 5). C9 s'applique à deux `compilee` ; elle ne les voit plus.
  C'est une violation de « rien ne devient `compilee` » mesurée sur l'index, qui vient du jeu de C8 et C9 avec les corrections qui précèdent ;
  elle n'est pas résolue par le code (voir le rapport d'implémentation : C8 et C9 sur l'état d'avant, ou accepter).

**Témoins du § 6** (`temoins.tsv`). `partielle` attendues et obtenues : 11P1184 fr, 11L61 en, 49G83 en, 61E fr, 47B211 fr, 34B121 fr, 41C331 fr,
42B541 fr (`possessif_non_lie(son)`), 11H(FOURTEEN HOLY HELPERS) en et fr, 98B(SEVEN SAGES) en et fr, 31A4191 en, 31A2611 en, 92A en.
`compilee` attendues et obtenues : 11D3279 en ; 41B2 en et fr ; les mots à trait d'union couverts par un seul atome 26C4 en (« weather-vane »),
41C745 en, 11F46 en (« Christ-child »), 11E fr (« Saint-Esprit »).

**Effets à connaître (mesurés, non corrigés).**
- C11 se déclenche sur des individus qui portent un nombre ordinal (« Henry II », « Sixtus II », « Antiochus I », « Callistus I ») : clés alias d'un
  même individu, numéral qui n'est pas un groupe (§ 6.1 : accepté et déclaré). Le « nom de subdivision au pluriel » (« HOLY INNOCENTS », « DANAIDS »)
  n'est pas reconnu : le pluriel d'un nom propre n'est pas déterminable avec les données (une règle morphologique de WordNet donnerait aussi
  « PIETAS », « VIRTUS », « STYLITES »). Les groupes reconnus par un numéral ou « together » le sont.
- R3, second critère (complément « of/de » dans certains segments seulement) : il retient aussi des synonymes à composé lexicalisé (« chemin de fer,
  train », « maison de jeu, tripot ») ; effet voulu par le critère écrit (conservateur).
- C13 compte tout complément prépositionnel, « of » compris : « container of stone: stone vase » (41A772) cesse d'être `compilee`.
Ces mesures sont gardées. L'index d'après n'est pas une base de certification (A8).

### 7.1 Effet du § 6.2 (C8 et C9 monotones), mesuré séparément

Même procédure et même copie de la base. Code : `fidelite:corriger_voisinage/2` compare toute compilation qui a une suffisante (`compilee` ou
`partielle` ; ni `non_prise_en_charge` ni `invalide`) ; la raison va à chaque côté (une `compilee` devient `partielle`, une `partielle` la reçoit en
plus). Résultats : `/home/user/donnees/etudes/compilation_A_1412/resultats/r1_c13_62/` (`SHA256SUMS`).

Index après § 6.2 : `compilee` 11 358, `partielle` 53 576, `non_prise_en_charge` 16 101, `invalide` 359.

**Critères d'acceptation, sur l'index après C1 à C9** (le fichier `index_avant_C1_C9.pl`, dont le nom est trompeur : c'est l'index APRÈS C1 à C9, d'où ses comptes du § 5 ; il n'est pas renommé). Aucune transition vers `compilee` (les 19 lignes du § 7 redeviennent `partielle`). Les 11 358
`compilee` restées `compilee` ont toutes la même requête et les mêmes raisons (zéro modifiée). Les 2 220 `compilee` devenues `partielle` gardent leur
requête, leur type et leur famille, avec des raisons prolongées. Aucune ligne de cet index ne perd une raison `divergence_des_langues` ou `collision_de_soeurs` (zéro), ce qui rend C8 et C9 monotones.

**Effet du seul § 6.2** (par rapport à l'index du § 7) : 1 845 `compilee` deviennent `partielle` (en 605, fr 1 240) : 1 836 par `divergence_des_langues`
(en 602, fr 1 234 : la jumelle est `partielle` avec une suffisante divergente) et 9 par `collision_de_soeurs` seule (en 3, fr 6). Au total, avec R1 à C13,
2 220 `compilee` deviennent `partielle` (en 784, fr 1 436). C8 touche 11 lignes `compilee` (en 5, fr 6, dont deux ont aussi la divergence).

**À signaler : l'extension ajoute des raisons à des lignes déjà `partielle`**, sans changer leur statut : `divergence_des_langues` figure sur 22 111
lignes (1 254 sur l'index après C1 à C9) et `collision_de_soeurs` sur 6 708 (65 avant). La plupart des `partielle` ont une suffisante, et une suffisante qui
diffère de celle de la jumelle (union contre conjonction, relation d'un seul côté, nombre de variables) est fréquente. Ce volume de raisons ajoutées (hors
statuts) dépasse mille lignes ; il est conforme au § 6.2 (« une `partielle` reçoit la raison en plus »).

**Témoin hors ligne : 11D3279 en** (« 'Feiertagschristus', Christ with craftsman's tools ») était `compilee` ; il est maintenant `partielle` par
`divergence_des_langues` : sa suffisante en est une conjonction, celle du français (`partielle` par `non_lie`) une union. C'est l'effet voulu du § 6.2 ; le
témoin de R1 (le titre cité n'est pas exigé) reste vrai, et `non_couvert` n'y figure pas. Tous les autres témoins du § 7 sont conformes.

### 7.2 Effet du § 6.3 (C10 au possesseur, R3 sur segments bruts, C11 coordonné), mesuré séparément

Même procédure et même copie de la base. Résultats : `/home/user/donnees/etudes/compilation_A_1412/resultats/r1_c13_63/` (`SHA256SUMS`),
comparés d'une part à l'index du § 7.1 (`index_apres_62.pl` : effet du seul § 6.3), d'autre part à l'index après C1 à C9 (`index_avant_C1_C9.pl` :
effet cumulé, § 7, § 7.1 et § 7.2). Aucun détecteur en erreur ou en échec.

Index après § 6.3 : `compilee` 11 249 (en 5 700, fr 5 549), `partielle` 53 685, `non_prise_en_charge` 16 101, `invalide` 359.

**Interprétations retenues** (le § 6.3 est muet sur ces points ; ils sont écrits ici et dans l'en-tête de `fidelite.pl`) :
- **C10, possesseur.** La proposition du possessif est celle du verbe (VERB) le plus proche au-dessus du nom possédé dans l'arbre de dépendances.
  Les possesseurs sont ses mots `nsubj`, `nsubj:pass` ou `csubj` (autres que le possédé) et l'argument `agent` de l'événement que porte ce verbe,
  chacun par sa variable (atomes qui portent son nom, lemme, forme, singulier, accents ôtés pour les noms propres). Si aucun possesseur n'a de variable autre
  que celles du possédé (pas de verbe, pas de sujet, sujet pronominal sans atome, l'agent étant le possédé lui-même), le possesseur est le mot
  racine du libellé s'il est un nom ou un nom propre (autre que le possédé) ; sinon le possessif n'est pas lié. Aucune fermeture par `meme`.
  Un atome `relation` ou `role` entre la variable du possédé et celle du possesseur (dans un sens ou l'autre) lie ; rien d'autre.
- **R3.** Seul le premier critère (préposition en tête de segment) passe aux segments bruts ; le second (complément of/de dans certains segments) reste
  sur les segments joints, comme au § 7.
- **C11.** Le déclencheur est la clé de subdivision de la notation (entre parenthèses) qui contient `&`, `AND` ou `ET` comme mot entier (ANDREW, AMAND
  ne sont pas des coordinations), pour les branches individu et récit, quand la suffisante est une union de noms (nom à plusieurs clés ou `ou` de noms) ;
  sans union, rien ne change.

**Effet du seul § 6.3** (par rapport à l'index du § 7.1) : 109 `compilee` deviennent `partielle` (en 56, fr 53), toutes avec la même requête, le même
type et la même famille, et des raisons prolongées. Par raison propre (ici la raison primaire, la première raison propre, est la seule raison nouvelle de la ligne) :

| point | raison | en | fr | remarque |
|---|---|---|---|---|
| C10 | `possessif_non_lie` | 38 | 35 | scène 32 en / 33 fr, classe 6 en / 2 fr |
| R3 | `coordination_non_resolue` | 0 | 1 | 45B54 fr (le jumeau anglais l'était déjà) |
| C11 | `groupe_lu_comme_union` | 18 | 17 | récit 12 en / 12 fr, individu 6 en / 5 fr |
| R5 | exception | | | aucun effet sur l'index (la morphologie est chargée) |

L'estimation de la revue pour C10 (50 à 70) est dépassée de peu (73). Aucune de ces 109 lignes ne reçoit de raison de voisinage (C8, C9) en plus, ni n'en perd.

**Invariant.** Aucune transition vers `compilee` (zéro). `compilee` restée `compilee` : 11 249, toutes inchangées (zéro modifiée). `partielle`, `non_prise_en_charge`,
`invalide` : aucun changement de statut. 63 lignes `partielle` voient leurs raisons modifiées, requête inchangée : 18 gagnent `possessif_non_lie`
ou `groupe_lu_comme_union` à la suite d'une raison de correction qu'elles portaient ; 45 gagnent une raison propre insérée avant celles qui existaient (les raisons de
l'index sont triées : l'ensemble d'avant est contenu dans celui d'après, sans être un préfixe), dont 32 qui étaient `partielle` par `divergence_des_langues` ou
`collision_de_soeurs` seule (C8, C9 se décident sur des compilations qui « seraient `compilee` », § 7) et 13 qui portaient déjà une raison propre. Aucune raison n'est perdue.
Les raisons propres ajoutées à des lignes déjà non `compilee` : `possessif_non_lie` 56, `groupe_lu_comme_union` 9.

**Effet cumulé** (par rapport à l'index après C1 à C9) : `compilee` 13 578 vers 11 249 ; 2 329 `compilee` deviennent `partielle` (en 840, fr 1 489) et aucune ne devient `compilee`.
Par raison propre portée (lignes uniques, en / fr) : `possessif_non_lie` 142 / 171, `coordination_non_resolue` 39 / 69, `groupe_lu_comme_union` 33 / 35,
`non_couvert` 34 / 2, `contexte_coupe` 3 / 4 ; par raison de voisinage portée : `divergence_des_langues` 617 / 1 289, `collision_de_soeurs` 5 / 6. En raison primaire
(première raison propre ; sans raison propre : « voisinage seul ») : `possessif_non_lie` 140 / 169, `coordination_non_resolue` 39 / 69, `groupe_lu_comme_union` 33 / 35,
`non_couvert` 34 / 2, `contexte_coupe` 3 / 4, voisinage seul 591 / 1 210 (`divergence_des_langues` 586 / 1 204 et `collision_de_soeurs` 5 / 6) ; les tableaux complets
(par statut, raison propre, raison de voisinage, raison primaire, raison propre seule) sont dans `raisons_propres_voisinage.tsv` de chaque sous-dossier.
Les raisons de voisinage ne sont pas une perte localisée dans la ligne (§ 6.3) : les bornes « raison seule » se lisent sur les raisons propres.

**Témoins** (`temoins.tsv`). `partielle` obtenues : 94B231 en et fr, 71C1113 en et fr, 12C13(OSIRIS)681 en, 98B(NERO)52 en, 73F27221 en,
11H(CHRISTOPHER)52 en, 45B54 fr, 11H(JOHN & PAUL) en et fr, 11H(CRISPIN & CRISPINIAN) en et fr, 11H(COSMAS & DAMIAN) en, 11H(CYRICUS & JULITTA) en,
11H(GERVASE & PROTASE) fr. `compilee` conservées : 42B en et fr (possesseur lié), 11H(ANDREW) en et fr, 11H(AMAND) fr, 82A(ORLANDO) fr.
Les autres témoins du § 7 et du § 7.1 sont inchangés (écart connu : 11D3279 en, `partielle` par `divergence_des_langues`, § 7.1).

**À déclarer (mesuré, non corrigé).**
- C12 se déclenche 17 fois sur le générique « one's » : sur les 29 `compilee` qui deviennent `partielle` par `non_couvert(one)` en anglais, 17 ont « one's » dans le
  libellé (« killing one's father », « one's own… ») ; le « one » n'y est pas un numéral. Conservateur, accepté.
- C13 se déclenche sur 71L13 par le « : » d'une référence biblique, qui est pris pour le « : » d'un contexte coupé ; hors critère, conservateur.
- R3, second critère et C13 (complément « of ») : voir le § 7. Le pluriel d'un nom de subdivision n'est toujours pas reconnu (§ 6.2).
- **R5, réalisé après décision de l'orchestrateur.** Les `catch(morphologie:..., _, fail)` de `definitions.pl` (l. 93, 205, 208, 316) et `sujets.pl` (l. 211, 269, 280) sont retirés :
  un `catch(_, fail)` avale aussi toute autre erreur, morphologie chargée ou non, ce qui est un repli silencieux. Sans morphologie chargée et indexée, ces lectures lèvent l'exception
  du § 6.1 par la garde `sujets:morphologie_exigee/0` (aussi appelée par `libelles_iconclass:verbe/1`, `gabarit_de_personnes/1`, `fidelite:possessifs_non_lies/4`,
  `compiler/3` et `compiler_avec_voisins/3`, qui compile toujours la notation demandée, jamais d'échec silencieux) ; toute autre erreur se propage. Les 17 tests de spécification qui
  lisaient sans morphologie (`test_compilateur` : 1 ; `test_analyse_corrigee_spec` : 16) chargent une morphologie minimale dans leur préparation, assertions inchangées. Aucun appelant hors
  des tests ne dépendait de l'échec silencieux (`outils/` : `construire.pl` et `lire_libelles.pl` chargent la morphologie après WordNet, `compiler_definitions.pl`, `sites_c3.pl`,
  `mesurer_moteur.pl` passent par `charger_base` ; `mesure.pl` ne lit que l'index). L'index n'est pas recompilé : sur 200 notations (une ligne sur 406 de l'index),
  `compiler/3` avant et après le retrait rend des sorties identiques (`scripts/echantillon200.pl`, `ech_avant.txt`, `ech_apres.txt`).

## 8. C14 : défaut de la ressource (`defaut_de_ressource(Id)`, 15/12)

Rôle : ingénieur Prolog. Numéro : C14, parce que C10 à C13 sont déjà pris par les raisons du § 6 (`possessif_non_lie`, etc.) ;
la raison, elle, est nommée `defaut_de_ressource(Id)`. Application de la décision de la propriétaire : « signaler explicitement
comme partielles les compilations dont une perte sémantique est démontrée » ; « ne supprime pas arbitrairement une ressource
entière si le défaut peut être localisé » ; les données originales restent inchangées, aucune correction de libellé n'est appliquée.

**Critère (écrit, déterministe).** Le registre des défauts de la ressource Iconclass (`/home/user/donnees/registre_ressources/`,
`registre.jsonl`, version 1.1.0 depuis le 26/12, CC0 1.0 comme Iconclass) donne des lignes (notation, langue) dont le libellé est un défaut établi :
libellé d'une autre notation (décalage de deux rangs des 49 racines `95B(NOM)` et de quelques blocs), libellé écrit dans une autre
langue, traduction fautive, clé écrite deux fois. Une compilation qui serait `compilee` pour une ligne (notation, langue) qui a un
`defaut_ressource/4` devient `partielle`, avec une raison `defaut_de_ressource(Id)` par entrée du registre (`Id` : RES-0001…). Seules
des `compilee` changent ; une compilation déjà `partielle`, non prise en charge ou invalide est inchangée (statut, requêtes, raisons) ;
la requête, le type et la famille de la compilation changée ne bougent pas ; aucune requête n'est modifiée.

**Entrée.** `outils/requetes/defauts_ressource.pl REGISTRE.jsonl BASE [--version=V]` (Prolog, `library(json)`, aucune dépendance
nouvelle) écrit `BASE/defauts_ressource.pl` (module `defauts_ressource`) : `version_registre(Version, Sha256DuJsonl)`,
`defaut_ressource(Notation, Langue, Id, Categorie)`, `defaut_ecarte(Id, Notation, Langue, Motif)`, `bilan_registre/1`. La version vient
de l'option ou du fichier `VERSION` à côté du registre (sinon erreur). Sont retenues :
- les catégories `erreur_confirmee`, `erreur_de_langue`, `erreur_de_traduction` ; les `anomalie_suspectee`, `ambiguite_du_referentiel`
  et `divergence_semantique` ne sont pas des défauts établis : exclues et comptées (version 1.1.0 : 17 + 3 + 1 sur 157 entrées ; 1.0.1 : sur 139) ;
- les langues de `langues` (code de l'énumération du schéma, en minuscules, sinon erreur) dont le texte original défectueux (textes_originaux
  de rôle `concerne`, de la langue et de la notation de l'entrée) est le libellé (dossier `txt/`), pas un mot clé (`kw/`) ; si une entrée a
  des textes `txt/` et `kw/` dans la même langue, seuls les `txt/` comptent. Sinon l'entrée n'est pas devinée : elle est écartée et listée avec
  un motif (`doublon_identique`, `mot_cle_seulement`, `texte_absent`, `fichier_inconnu`) ;
- **les clés écrites deux fois avec deux textes différents sont retenues** (RES-0119 25G3(ORANGE-TREE) fr, RES-0120 48A7211 fr, RES-0125
  83(SHAKESPEARE, Othello, Act 4, scene 1) en) : le chargeur fusionne les deux libellés dans `libelles_lus.pl` (25G3(ORANGE-TREE) fr :
  l. 100721 à 100724 ; 48A7211 fr : l. 112957 à 112960, dont la suffisante contient `spectacle`, `air`, `plein`). Le libellé lu est contaminé :
  écarter ces entrées supposait le chargeur correct (décision de l'orchestrateur, option conservatrice). Seuls les doublons de texte identique
  (RES-0121 49G359 fr, RES-0122 49G359(...) fr) restent écartés : le libellé n'est pas fautif ;
- résultat (version 1.1.0) : 135 `defaut_ressource` (fr 133, de 1, en 1), 2 écartés. Version 1.0.1 : 117 (fr 115, de 1, en 1) ;
  la 1.1.0 ajoute les 18 entrées `erreur_de_traduction` de la famille F-PROETUS-PROTEE-FR (« Protée » pour Proetus). Les mesures
  ci-dessous datées avec la 1.0.1 restent celles de la 1.0.1. La langue `de` n'est pas compilée : sans effet sur l'index.
Le fichier produit déclare `defaut_ressource/4` et `defaut_ecarte/4` dynamiques (un prédicat exporté sans clause se charge sans message). Un registre sans aucun défaut établi, une ligne JSON illisible ou suivie d'octets après l'objet, un champ manquant, une langue hors du
schéma, un identifiant en double sont des erreurs. Le registre n'est pas copié dans le dépôt ; le fichier produit est déterministe
(trié, sans date).

**Point d'application.** `fidelite:corriger_defauts/2`, appelé APRÈS `fidelite:corriger_voisinage/2` : dans `compiler_tout.pl` sur
l'ensemble, dans `compiler_avec_voisins/3` sur les compilations qu'il calcule. Jamais dans `compiler/3`, ni avant C8 et C9. Pourquoi :
la décision de C14 ne dépend que de la ligne et du registre (une recherche par (notation, langue)) ; elle s'applique ligne par ligne,
après que C8 (sœurs) et C9 (autre langue) ont décidé sur l'état d'avant C14, donc C14 ne change aucune ligne par C8 ou C9 : ni la jumelle de
l'autre langue (C9), ni une sœur (C8). La seule extension à une ligne non désignée est S1 (ci-dessous), qui ne passe pas par C8 ni C9. Appliquée avant, la ligne défectueuse serait déjà `partielle` pour C8 et C9 (qui comparent
`compilee` et `partielle`, § 6.2, et attribuent leur raison à chaque côté) : le résultat serait le même aujourd'hui, mais il dépendrait de
la monotonie du § 6.2 ; après, il n'en dépend pas. Une ligne déjà `partielle` pour C8 ou C9 seulement (« voisinage ») qui a un défaut
n'est pas changée : C14, comme C1 à C13, ne s'ajoute qu'à une compilation qui serait `compilee` (statut et raisons inchangés). Sur l'index
mesuré, 4 des lignes désignées déjà `partielle` ne portent que des raisons de voisinage (`divergence_des_langues`, `collision_de_soeurs`) :
92L7213 fr, 92L7214 fr, 92L7224 fr, 96A1913 fr. Elles n'ont pas la raison `defaut_de_ressource` ; leur statut est de toute façon
`partielle`. Y ajouter la raison (sans changer le statut) est une variante, qui change les raisons de lignes non `compilee` : à décider.

**Sans registre : aucun repli silencieux.**
- `compiler_tout.pl` : si `BASE/defauts_ressource.pl` manque, la commande s'arrête avant toute charge (`existence_error(file, …)`, aucun index
  écrit). L'absence se déclare par l'option `--sans-registre` (aussi `reconstruire_chaine.pl --sans-registre`) : l'index est compilé sans C14 et
  le paramètre `sans_registre` est inscrit dans les paramètres de `requetes_index.code.empreinte` (liste d'information, comme `limite(N)` : elle
  n'entre pas dans l'empreinte globale). **`--sans-registre` est refusé si `BASE/defauts_ressource.pl` existe** (`permission_error`) : une base
  ne dit pas à la fois « registre » et « sans registre ». `reconstruire_chaine.pl` fait les mêmes vérifications avant de lancer la
  reconstruction, quand `requetes_index` est à refaire (les maillons amont durent des heures).
- Le fichier de défauts est une entrée de l'index : `entree('defauts_ressource.pl', Sha256)` de `requetes_index.code.empreinte`. Un registre
  modifié rend l'index périmé (`differences(['base:defauts_ressource.pl'-modifie])`), un fichier supprimé aussi (`absent`). Un index qui n'a
  pas lu le registre devient périmé si la base en a un : `controler_produit/4` rend `perime(registre_ajoute)` quand `BASE/defauts_ressource.pl`
  existe et n'est pas parmi les entrées de l'index (`empreinte_code.pl`). Le test ne dépend pas du paramètre `sans_registre` (qui n'entre pas dans
  l'empreinte globale) : il couvre l'index compilé sans registre, un paramètre retiré à la main, et un index d'avant C14.
- **Chargement du registre.** Une seule fonction, `fidelite:charger_registre_fichier/1`, pour `compiler_tout.pl` et pour
  `charger_registre_de_la_base/1` : elle décharge l'état précédent (registre d'une autre base ou de la même base avant modification,
  `registre_absent_declare`), charge le fichier sous surveillance, et lève `error(registre_corrompu(…), _)` si la charge a émis la moindre erreur
  ou le moindre avertissement (une clause sans point final, par exemple), ou si le nombre de clauses `defaut_ressource/4` et `defaut_ecarte/4`
  chargées diffère de `bilan_registre/1`. Un registre partiellement lu n'est donc jamais appliqué ni empreint.
- `compiler_avec_voisins/3` (l'API d'une notation) décide d'après la base, non d'après ce qui est chargé par hasard :
  `fidelite:charger_registre_de_la_base(Base)` (à appeler après `oedipamaas:charger_base/1`) charge `BASE/defauts_ressource.pl` s'il existe ;
  sinon exige `sans_registre` dans les paramètres de `BASE/requetes_index.code.empreinte` et pose `fidelite:registre_absent_declare` ; sinon
  erreur (`existence_error(file, …)`). Sans l'un ni l'autre, `compiler_avec_voisins/3` lève `existence_error(ressource, registre_des_defauts)`.
- La CI (`outils/ci/construire_base_ci.sh`) : le registre est CC0, mais son extrait restreint aux notations des extraits d'Iconclass de
  `tests/donnees_ci/` est vide (aucune des 139 entrées n'y figure ; une CI avec registre non vide demanderait des défauts inventés). La CI
  déclare donc `--sans-registre`, vérifie que l'empreinte le dit et qu'aucun `defauts_ressource.pl` n'est dans sa base. Le chemin avec
  registre est couvert par des tests sur un registre synthétique.
- Relevé : `compiler_tout.pl` écrit `BASE/requetes_index.defauts.tsv`, une ligne par ligne d'index : les lignes désignées avec leur statut avant
  et après C14 (changées ou non ; 25G3(ORANGE-TREE) fr y figure deux fois, comme dans l'index), les lignes passées à `partielle` par S1
  (`importe`), et les défauts en/fr qui ne désignent aucune ligne de l'index (`absent_de_l_index`, hors option LIMITE).

**Clés importées (S1, décision de l'orchestrateur, 15/12).** Le critère ci-dessus localise le défaut à la ligne désignée ; il ne suffit pas
quand la compilation d'une autre ligne LIT le libellé défectueux. Pour les types `individu` et `recit`, `definitions.pl` (`conditions/7`)
fait la liste des noms d'une notation avec, en plus des siens (nom de la notation, premier segment du libellé, variantes, mots clés de
sa langue), ceux de l'AUTRE langue (`autre_langue/3` : libellé de la jumelle ; mots clés de l'autre langue). Le libellé fautif d'une
ligne désignée (95B(HELEN) fr : « Hypsipylé ») entre ainsi dans la suffisante de sa jumelle : 95B(HELEN) en est `nom(v(p), ['HELEN',
'HYPSIPYLE'])`, établie par toute description d'Hypsipyle.
- **Règle.** Une compilation `compilee`, de type `individu` ou `recit`, d'une ligne L' NON désignée (toute langue) dont la suffisante a un
  atome `nom/2` avec au moins une clé importée du libellé d'une ligne désignée de la même notation (l'autre langue) devient `partielle`,
  avec une raison `defaut_de_ressource_importe(Id)` par entrée du registre de cette ligne. Requête, type et famille inchangés, aucune clé
  supprimée (C14 ne fait que retirer une conclusion) ; une compilation non `compilee` est inchangée. Les clés de la ligne désignée
  comptent quel que soit son propre statut (`compilee`, `partielle`… : dès qu'elle a une suffisante), puisque c'est son libellé, et non
  son statut, qui est fautif (précision du 15/12, après les tests indépendants).
- **Clé importée.** Une clé est importée si elle est dans la suffisante de la ligne désignée et n'est pas une clé PROPRE de L' : celles que
  `conditions/7` tire de la langue de L' seule (`fidelite:cles_propres/3` reproduit cette lecture sans `autre_langue/3` ni les mots clés
  de l'autre langue : nom de la notation, noms du premier segment du libellé, variantes, mots clés de la langue). Une clé que les deux
  libellés partagent (le nom propre de la notation) n'est donc pas importée : en cas de doute, la règle est prudente (la ligne reste `compilee`).
  *Lot 1, D2.* `conditions/7` retire de ses listes les compléments de nom de relation (R-C) et les mots clés d'un groupe (R-K) ;
  `cles_propres/3` appelle les mêmes prédicats de `definitions.pl` (`sans_complements_de_relation/7`, `mots_cles_de_la_langue/4`) : ses clés propres restent celles que `conditions/7` tire de la langue seule.
- **Mesure.** 39 lignes en passent de `compilee` à `partielle` : les 39 `95B(NOM)` en de type `recit` dont la jumelle fr est désignée et
  `compilee` avant C14 : AEDON (deux), ALCESTIS, AMAZONS, ANDROMACHE, ANTIOPE, ARIADNE, ATALANTE, BYBLIS, CANACE, CASSANDRA, CECROPS'
  DAUGHTERS, CHIONE, COMAETHO, DANAE, DANAIDS, ERIGONE, HECUBA, HELEN, HYPSIPYLE, INO, IPHIGENIA, IPHIS, LAODAMIA, LEUCOTHEA, MARPESSA,
  MEROPE, MINYAN WOMEN, MYRRHA, NIOBE, OCYROE, ORION'S DAUGHTERS, PANDAREUS' DAUGHTERS, PASIPHAE, PHAEDRA, PHYLLIS, PROETUS' DAUGHTERS,
  SCYLLA, SEMELE ; chacune a la raison `defaut_de_ressource_importe` de la ligne fr (RES-0004, 0011 à 0013, 0015, 0016, 0018 à 0025, 0027 à
  0035, 0037, 0038, 0040, 0042 à 0049, 0051, 0053 à 0056). Sur les 115 lignes de l'index jumelles d'une ligne désignée (notation
  de la ligne désignée, autre langue, non désignée elle-même), 14 restent `compilee`, toutes en : 9 de type `gabarit` (25F72(SQUID),
  25G3(ORANGE-TREE) et 7 `95B(NOM)` : ANTICLEA, CIRCE, JOCASTA, MANTO, MEDEA, PENELOPE, POLYXENA), 4 de type `individu` (98B(AUGUSTUS)9,
  98B(CAESAR)9, 98B(VESPASIAN)9, 98C(LIVIA)9 : leur suffisante, `nom(v(p), [NOM])`, n'importe aucune clé du libellé fr désigné) et 1 `scene`
  (73E162 en : la ligne fr est `invalide`, sans suffisante). Le type `gabarit` n'est pas dans le périmètre de S1 (hors `individu` et `recit`).
- **Descendants.** Une notation qui prolonge celle d'une racine désignée (par préfixe) ne porte aucun nom étranger de sa racine : le contrôle
  CE6 (descendants `compilee` d'une des 42 racines 95B désignées, avec un nom étranger de leur racine) en trouve 0. Les noms de l'ancêtre
  (`heritage/4`) ne sont pas ceux du libellé de la racine fautive.
- **Ce que S1 ne couvre pas :** les noms hérités d'un ancêtre dont le libellé est désigné ; les mots clés seuls (`kw`) d'une ligne désignée
  quand la ligne jumelle les lit : ils ne sont pas dans la suffisante de la ligne désignée ; les types autres qu'`individu` et `recit`
  (`scene`, `classe`, `gabarit`, `genre` : leur suffisante ne lit pas la langue jumelle) ; une clé propre mal reconstituée par
  `cles_propres/3` (la copie de la lecture de `conditions/7` peut diverger si ce code change : le test de développement sur 95B(HELEN) en et
  la mesure ci-dessus sont les gardes).

**Effet mesuré** (base du 07/12 en copie, registre 1.0.1, `compiler_tout.pl` avec C14 contre `--sans-registre`, même code ; 81 394 lignes ;
sans C14 : `compilee` 11 249, `partielle` 53 685, `non_prise_en_charge` 16 101, `invalide` 359, les comptes de la fin du § 7.2 ; avec :
`compilee` 11 168, `partielle` 53 766, autres inchangés : 81 lignes passent de `compilee` à `partielle`, 42 désignées et 39 importées).
Durée : 309 s sans (`compiler_tout.pl --sans-registre`), 447 s pour `requetes_index` avec dans la reconstruction de la chaîne (mesures non comparables à celles de la première version : 328 s et 242 s ; la mesure de S1 n'a pas isolé le coût de `cles_propres/3`, qui relit le libellé de chaque ligne `individu` ou `recit` non désignée dont la jumelle est désignée).

Passages `compilee` vers `partielle`, lignes désignées : **42 lignes de l'index (41 notations : la clé 25G3(ORANGE-TREE) fr est deux fois dans
l'index), toutes fr, toutes `erreur_confirmee`, une raison chacune** : 39 racines `95B(NOM)`, `25F72(SQUID)` et `25G3(ORANGE-TREE)`. Aucune
ligne désignée en. Les 117 défauts (clés (notation, langue)) : 41 changent, 45 sont déjà `partielle` (46 lignes), 27 `non_prise_en_charge`,
2 `invalide`, 2 hors index (la langue `de` de 25F72(SQUID) ; 83(SHAKESPEARE…) en, sans ligne dans l'index).

| catégorie | défauts (clés) | `compilee` → `partielle` | déjà `partielle` | `non_prise_en_charge` | `invalide` | hors index |
|---|---|---|---|---|---|---|
| `erreur_confirmee` | 84 fr + 1 de + 1 en | 41 | 35 | 8 | 0 | 2 (de, en) |
| `erreur_de_langue` | 13 fr | 0 | 9 | 2 | 2 | 0 |
| `erreur_de_traduction` | 18 fr | 0 | 1 | 17 | 0 | 0 |

**Invariant, contrôlé ligne à ligne sur les 81 394 lignes** (index avec contre index sans C14) : 81 238 lignes hors des lignes désignées et
hors des lignes importées, toutes identiques (statut, requêtes, raisons) ; 42 `compilee` désignées devenues `partielle` et 39 `compilee`
importées devenues `partielle`, avec la même requête suffisante, la même nécessaire, le même type et la même famille, et la seule raison
ajoutée `defaut_de_ressource(Id)` (désignées) ou `defaut_de_ressource_importe(Id)` (importées) ; les 75 autres lignes désignées (non
`compilee`) identiques ; zéro violation, zéro changement de requête, zéro transition vers `compilee`. Une ligne ne change donc que si elle est
désignée, ou si sa compilation lit un libellé désigné (S1). Aucune sœur ni jumelle d'une ligne désignée ne change par C8 ou C9.

**Accord avec la mesure indépendante** (« 42 `compilee` + 45 `partielle` parmi les lignes touchées ») : 42 lignes `compilee` et 45 clés
`partielle` désignées, avec les clés à doublon contradictoire retenues ; les 39 lignes de S1 s'y ajoutent (décision de l'orchestrateur,
après la contre-revue). Avant la décision D1, la première version de C14 écartait ces clés (40 et 44).

**Ce que C14 ne couvre pas.** Les anomalies suspectées (dont deux lignes en `compilee` : 95B(THEONOE) en et 95B(TYRO) en), les divergences et
les ambiguïtés ne sont pas des défauts établis ; les défauts hors des langues en et fr ; les libellés d'enfants qui s'appuieraient sur
le libellé fautif d'un parent (aucune propagation ; S1 ne couvre que la jumelle d'une ligne désignée) ; les défauts non inventoriés par le registre (il n'est pas exhaustif). Les mots clés
(`kw/fr`) fautifs ne sont pas lus par la compilation des libellés.

## 9. Lot 1 de récupération constructive (16/12) : L11s

Rôle : ingénieur Prolog. Spécification : `SPEC_LOT1.md` et ses précisions (`SPEC_LOT1_PRECISIONS_1612.md`), hors dépôt. Le lot **lève
une garde** (L11s ; F1-a n'est pas retenue : voir § 9.1) sur un sous-ensemble fermé, sans toucher à la requête suffisante Q_s ni à la nécessaire Q_n (F-5 (a) et C14 intacts, la
condition nécessaire séparée reste identique ligne à ligne). Aucune levée n'ajoute de requête : la ligne levée a la même suffisante, la
même nécessaire, le même type et la même famille que la ligne gardée ; `fidelite:remplacer_levee/3` lève l'exception
`lot1_incoherence` si l'un d'eux diffère.

### 9.1 F1-a retenu (en réserve)

F1-a (lever `parenthese_non_lue(C)` pour un renvoi biblique « Livre numéro(s) » sans verset) a été écrite et mesurée dans ce lot, puis
**gardée en réserve, hors de la PR** : le juge de comparaison trouve que F1-a n'est pas sûre. Sur 24 lignes F1 de développement jugées, 5 sont déformées
ou affaiblies (L021, L046, L047, L048, L036) et 4 lignes sont renforcées sans note. Lever la parenthèse fait passer la ligne par tous les
détecteurs, et elle démasque des défauts de compilation que les autres détecteurs ne voient pas : « de » lu comme une apposition `meme`,
« avant » / « before » perdu, rattachement de « against ». Les 28 lignes L11s jugées sont toutes équivalentes. Le comportement F1 est donc
exactement celui d'avant le lot : une ligne qui porte un renvoi `(Livre N)` reste `partielle`, avec `parenthese_non_lue(C)`.

L'état complet (F1-a et L11s) est sur la branche `claude/a-lot1-recuperation`, commit `4c9bce2`, pour un lot ultérieur (il faudra d'abord
corriger les défauts démasqués). Le jugement est dans
`/home/user/donnees/etudes/compilation_A_1412/lot1_adjudication/fidelite/JUGEMENT.md`.

### 9.2 L11s : le verbe seul (global, B4 sur l'ensemble)

La garde `evenement_sans_participant(V)` n'est pas émise pour une ligne dont l'événement `evenement(v(V), Lemme)` vérifie B1 à B3 :
- **B1** : (N, L) a exactement une partie lue, sans marque, d'une seule phrase d'un seul mot, qui est la racine, de nature `VERB`, écrit
  avec une minuscule initiale, sans trait `Voice` ; en anglais `VerbForm=Part`, `Tense=Pres` et une forme en `ing` ; en français
  `VerbForm=Inf` (`fidelite:verbe_seul/3`) ;
- **B2 et B3** : la ligne est `partielle`, porte la garde `evenement_sans_participant(V)`, et sa suffisante est exactement
  `requete(N, evenement(v(V), Lemme))`, où Lemme est le lemme littéral lu du mot (un lemme corrigé par la ressource, comme « Ate » pour
  92G6, n'est jamais levé) ;
- **B4** : aucune autre ligne de la même langue, d'une autre notation, ne porte une suffisante `evenement(v(_), Lemme)` identique,
  qu'elle soit `compilee` ou `partielle` (comptée avant la levée). Une collision laisse la garde en place, pour toutes les lignes en
  cause.

La levée s'applique aux lignes de type `scene` et de type `classe` (13 des 73 lignes levées sont des `classe`).

**Où B4 est décidée (précision A1).** `compiler/3` seul ne lève **jamais** L11s (il ne voit pas l'ensemble). La levée se fait :
- dans `outils/requetes/compiler_tout.pl`, sur l'index complet en construction (univers : toutes les lignes `compilee` ou `partielle`
  de la langue, avant la levée), par `fidelite:corriger_voisinage/3` ;
- dans `compiler_avec_voisins/3`, l'univers étant l'index chargé de la base (`requetes_index:requete_compilee/8`), global.

`fidelite:corriger_voisinage/2` ne lève jamais L11s (univers inconnu). Avec une `LIMITE` donnée à `compiler_tout.pl`, l'index est partiel :
pas de levée L11s, et un message sur `user_error` (« LIMITE donnée : index partiel… »). **Univers indisponible (index non chargé,
index partiel) : la garde reste et le cas est journalisé sur `user_error`, jamais silencieux.** Dans `compiler_avec_voisins/3`,
l'index chargé est contrôlé par les contrôles de fraîcheur existants (`empreinte_code:controler_produit/4` sur `requetes_index`, et le
paramètre `limite(_)` de l'empreinte du produit) : s'il est périmé ou partiel, le message le dit sur `user_error`. **Limite déclarée :**
un index chargé par des clauses assertées, sans fichier, n'est pas contrôlable ; le message le signale, la levée se fait sur l'univers
tel qu'il est chargé.

Une fois la garde retirée, la ligne est recompilée par `requetes_iconclass:compiler_sans_garde_l11s/3` (interne) et repasse par tous les
détecteurs ; C8 et C9, décidés ensuite sur l'ensemble, peuvent la rendre `partielle` (10 lignes sont dans ce cas, § 9.5).

### 9.3 C-1 et C-2

- **C-1.** Une ligne levée passe par tous les détecteurs (C1 à C13, R1 à R5, C8, C9, C14) : la levée ne les contourne pas. Une ligne
  qui reste `partielle` gagne donc les raisons que le détecteur lui trouve ; ce sont des raisons ajoutées à une ligne déjà `partielle`.
- **C-2.** Une ligne levée qui devient `compilee` porte la note `recuperee(l11_verbe_seul)` (déclarée dans
  `analyse_corrigee:note/1`). Une note ne change pas le statut ; aucun autre code ne la lit. **Précision A4** : aucune note `recuperee` sur
  une ligne qui reste `partielle` (y compris quand C8, C9 ou C14 la rendent `partielle` : `fidelite:sans_recuperation/2` retire la note).

### 9.4 Mesure sur l'index complet (81 394 compilations, copie de la base, registre 1.0.1, palier p1)

Avant : `origin/claude/a-f5a-necessaire` ; après : ce code (L11s seul).

| | avant | après |
|---|---|---|
| `compilee` | 11 168 | 11 231 (+63) |
| `partielle` | 53 766 | 53 703 (-63) |

63 = **L11s** : 22 en et 41 fr, exactement les 63 candidats de la liste ; aucune ligne hors de la liste. Seules 73 lignes changent (les 73
lignes B1 à B4 : 63 deviennent `compilee`, 10 restent `partielle` par voisinage, sans raison ajoutée) ; aucune ligne F1 ne change (les 311
lignes qui portent une `parenthese_non_lue` de forme « Livre N » la gardent). Les 73 lignes ont la même suffisante, la même nécessaire, le
même type et la même famille qu'avant la levée. Zéro erreur ni échec de détecteur. Les autres lignes sont identiques (statut, requêtes,
raisons). Détail : `/home/user/scratch/prolog-engineer_lot1_l11s/RAPPORT.md`.

### 9.5 Limites déclarées

- **L11s : 87 lignes B1 à B3, 14 en collision B4, 73 hors collision**, dont 63 deviennent `compilee` et 10 `partielle` par C8, C9 ou C14 (voisinage).
- **`adaptateur_scene.pl` garde sa propre copie** du critère `parenthese_non_lue` et des raisons `scene_` : les adaptateurs de banc ne
  reflètent pas le lot 1. Il n'est pas modifié.
- **B3 sur lemme littéral** : un lemme corrigé n'est jamais levé, même sans collision.
- **Univers de `compiler_avec_voisins/3`** : voir § 9.2 (index assertés non contrôlables ; index chargé périmé signalé, non refusé).

## 10. Lot 2 : les détecteurs C15 à C19 (16/12)

Rôle : ingénieur Prolog. Spécification : `SPEC_LOT2_DETECTEURS.md`, hors dépôt (empreinte actuelle : sha256 53199f94…, avec les précisions P-1 à P-10 ; les en-têtes des tests citent encore 1a233bd6…, empreinte de la première version), qui s'appuie sur le diagnostic des
motifs masqués du lot 1 (§ 3 et § 6) et sur le résultat du second échantillon de C16 (§ 6 de la spécification : 15 pertes sur 15, C16 est activée
telle que spécifiée). Autorité : la décision de la propriétaire du 14/12 (« signaler explicitement comme partielles les compilations dont une perte
sémantique est démontrée »). Le lot **ajoute des raisons** : il ne modifie ni Q_s ni Q_n, n'emploie pas K, et ne fait passer aucune ligne de
`partielle` à `compilee`.

Les précisions de l'orchestrateur (§ 7 de la spécification) sont appliquées : **P-1** (C18 : une préposition est représentée si une
`relation` a pour nom sa forme de surface ou son lemme, casse et accents non comptés : « jusqu'à », `relation(_, jusque, _)`, 73B95 fr et 73D7 fr, n'est pas retenu) ;
**P-5** (C18, liste française : « jusqu' » est lu par sa forme ou par son lemme, jusqu', jusque) ; **P-6** (le test `index_avant:i1_i3_i7_sur_tout_l_index` du lot 1 porte sur la transition du lot 1 et se lance avec l'index d'après du lot 1, non avec celui du lot 2 : il n'est pas modifié) ;
**P-2** (C18 ne retient que ADP et SCONJ ; l'écart avec l'oracle sur ADV est déclaré, non ajusté) ; **P-3** (C16 : X et Y pris dans l'ordre du libellé, quel que soit
l'ordre des arguments de `meme` ; atomes de Q_s au sens large, alternatives d'un `ou` comprises) ; **P-4** (le test ancien `c9_jumelle_non_prise_en_charge_11H_MARK_51_fr` est adapté par le testeur : la ligne est retenue à bon droit par C16) ;
**P-7** (les détecteurs passent aussi sur les lignes `non_prise_en_charge` qui ont une requête : elles reçoivent les raisons, leur statut ne change pas, jamais de `non_prise_en_charge` vers `partielle`) ;
**P-8** (les détecteurs lisent la lecture corrigée, `requetes_iconclass:lecture_corrigee/3`, celle du compilateur : lemmes verbaux et gérondifs corrigés) ;
**P-9** (les variables d'aspect ne sont pas couvertes : § 10.6) ; **P-10** (P-3 vaut aussi pour C17 : X et Y pris dans l'ordre du libellé).

Lectures déclarées, acceptées par l'orchestrateur : C19, « aucune `relation` ni aucun `role` ne relie H (ou E) à Y » est lu de H vers Y (tout `relation` ou `role` de H à Y), et « H (ou E) précède X » par existence d'une tête H (ou E) qui précède ; C17, le dépendant est lu par son lemme (l'oracle lit sa forme). Le réordonnancement de `meme(X, Y)` d'abord non fait pour C17 est levé par **P-10** : `meme` est symétrique et X, Y se prennent dans l'ordre du libellé pour C16 et pour C17 (Y est celui qui suit la virgule), quel que soit l'ordre des arguments. Effet de la lecture par le lemme : § 10.5.

### 10.1 Où et comment

`fidelite:corriger_lot2/2` s'applique **après C14**, ligne par ligne, à toute ligne `compilee`, `partielle` ou `non_prise_en_charge` qui a une suffisante (C-1 et P-7 : tous les
détecteurs passent sur toutes les lignes qui ont une requête ; une ligne déjà `partielle` ou `non_prise_en_charge` reçoit aussi la raison, sans changer de statut). Il est appelé au même endroit
que C14 : par `outils/requetes/compiler_tout.pl` (avec ou sans registre) et par `requetes_iconclass:compiler_avec_voisins/3` ; `compiler/3` seul ne
l'applique pas. Une `compilee` qui reçoit une raison devient `partielle` (la note `recuperee(_)` est alors retirée : `sans_recuperation/2`).
Une ligne sans suffisante (`non_prise_en_charge` sans requête, `invalide`) est rendue telle quelle ; une `non_prise_en_charge` qui a une requête reçoit les raisons mais garde son statut. Un détecteur qui échoue ou lève une exception
ne se tait pas : `detecteur_en_echec(c15..c19)` ou `detecteur_en_erreur(c15..c19, E)`, et la ligne est `partielle`. Chaque détecteur rend la liste triée,
sans doublon, de ses raisons ; chacun existe en deux formes (`C/4` lit la lecture de la ligne, corrigée (P-8) ; `C_sur/3` lit une lecture déjà tirée, `repere_temporel_perdu_sur/5` avec en plus la langue et le
vrai/faux « avant » français : les tests l'exercent sur des lectures écrites à la main). Les détecteurs lisent la lecture corrigée, comme le compilateur : sur les 379 lignes
où la lecture corrigée diffère de la lecture brute, aucune raison ne change (§ 10.4).

### 10.2 Les détecteurs

| code | raison | condition (lecture du libellé et atomes de Q_s) |
|---|---|---|
| C15 | `negation_de_modificateur(Mot)` | « non » (ADV) ou « not » (PART) dont la tête a pour lemme `Mot`, exigé positivement par un atome `type(_, Mot)` ou `propriete(_, Mot)` de Q_s. Le langage n'a pas de négation : le sens est inversé (« activités non agressives » donne `propriete(agressif)`). |
| C16 | `genitif_lu_comme_identite(X, Y)` | un `meme(X, Y)` où X et Y, pris dans l'ordre du libellé (P-3 : l'identité est symétrique), sont dans la même phrase, sans ponctuation entre eux, le premier mot avant Y (déterminants autres que du et des, adjectifs, numéraux sautés) étant « de », « d' », « du », « des » ou « of », sans `relation` ni `role` entre X et Y (dans un sens ou dans l'autre), et dont le mot de X (lemme ou forme) n'est pas dans la liste appositive fermée {ville, cité, île, mont, montagne, royaume, pays, terre, fleuve, rivière, nom, ordre, mois, city, island, mount, kingdom, land, river, name, order, month}. |
| C17 | `absolue_lue_comme_apposition(X, Y)` | un `meme(X, Y)` où Y suit une virgule (déterminants sautés) et a un dépendant nominal introduit par « à », « au », « aux » ou « in » dont le lemme est dans {main, cou, tête, bras, épaule, pied, dos, hand, neck, head, arm, shoulder, foot, back}. |
| C18 | `repere_temporel_perdu(Mot)` | une préposition (ADP ou SCONJ) du libellé, fr {après, avant, pendant, durant, lors, depuis, jusqu'}, en {after, during, while, since, until}, sans forme de surface ni lemme (casse et accents non comptés, P-1) parmi les `R` des `relation(_, R, _)` de Q_s ; en anglais « before » seulement si le libellé français de la même notation contient « avant » ou « après » étiqueté ADP. |
| C19 | `adversaire_mal_rattache(X, Y)` | un `relation(X, against\|contre, Y)` où X n'a ni `type` ni `evenement`, est l'objet d'un `relation(H, of\|de\|du\|des\|'s, X)` ou d'un `role(E, _, X)` dont la tête H (ou E) précède X dans le libellé, sans `relation` ni `role` de H (ou E) à Y. |

`Mot` de C15 est le lemme de la tête niée ; `Mot` de C18 est la forme (minuscule) de la préposition ; X et Y sont les noms de variable de Q_s (`e_1_2`).

### 10.3 Dépendance aux noms de variables (déclarée, gardée par test)

Q_s ne dit pas à quel mot du libellé une variable répond : le seul lien est le **nom** de la variable, `e_P_I` (entité) ou `v_P_I` (événement), où P est
la phrase et I le rang du mot de la lecture (`interpretation.pl` ; `necessaire_separee.pl` lit déjà ces noms). C16 et C17 (positions de X et de Y) et
C19 (« H précède X ») en dépendent, par `fidelite:position_de_variable/3`. Une variable d'un autre nom (`a1_e_1_2` d'un aspect, `p`, `x…`) n'a pas de
position : la condition n'est pas établie et ne retient pas. C15 (par le lemme de la tête) et C18 (par la forme de la préposition et les noms des
relations) n'en dépendent pas. Le test `test_lot2_detecteurs_impl.pl` (groupe `positions`) garde la dépendance : sur la base, toute variable `e_P_I` ou
`v_P_I` de toute ligne à suffisante est un mot de la lecture corrigée de la ligne (celle que lit le compilateur, P-8), sur les atomes `type(v(e_P_I), T)` à un mot le mot est T (forme ou lemme) pour au moins 99,5 % d'entre eux, sur les `evenement(v(v_P_I), Lemme)` le mot est le verbe de ce lemme pour au moins 99 %, et sur des lignes citées elle est le mot attendu. Les écarts mesurés (titres posés sur un nom propre, pluriels, composés) sont décrits dans le test ; si le compilateur changeait la convention des noms, ces taux tomberaient.

### 10.4 Mesure sur l'index complet (81 394 compilations, base de la mesure L11s, registre 1.0.1, palier p1)

Avant : l'index de § 9.4 (L11s seul) ; après : ce code.

| | avant | après |
|---|---|---|
| `compilee` | 11 231 | 11 048 (-183) |
| `partielle` | 53 703 | 53 886 (+183) |
| `non_prise_en_charge` | 16 101 | 16 101 |
| `invalide` | 359 | 359 |

Aucune Q_s, aucune Q_n, aucun type, aucune famille ne change. Aucune ligne ne passe de `partielle` à `compilee` ; la seule transition est `compilee`
vers `partielle` (183 lignes) ; aucune `non_prise_en_charge` ne change de statut. Les raisons d'avant restent intactes et en tête (hors la note `recuperee(_)`). Zéro erreur ni échec de détecteur.

Lecture corrigée (P-8) : sur les 379 lignes où la lecture corrigée diffère de la lecture brute, comme sur toutes les lignes `compilee`, `partielle` et `non_prise_en_charge`
à requête, aucune raison n'est changée, perdue ni ajoutée par le passage à la lecture corrigée (mesure : les raisons de la lecture brute sont toutes retrouvées, zéro de plus).

Compteurs sur la sortie d'erreur de `compiler_tout.pl` (« lot 2 : … lignes portent … », une ligne par détecteur ; lignes `compilee`, `partielle` et `non_prise_en_charge` confondues) : C15 158, C16 575, C17 8, C18 759, C19 13.

Lignes `compilee` d'avant retenues, par détecteur et par langue (lignes distinctes) :

| détecteur | fr | en | total | attendu (spécification) |
|---|---|---|---|---|
| C15 | 90 | 0 | 90 | 90 |
| C16 | 76 | 0 | 76 | 76 |
| C17 | 2 | 0 | 2 | 2 |
| C18 | 5 | 5 | 10 | 10 (5 fr, 5 en) |
| C19 | 1 | 4 | 5 | 5 |
| union | 174 | 9 | 183 | environ 180 |

Aucune ligne `compilee` ne porte deux détecteurs. S'y ajoutent 1 129 lignes déjà `partielle` qui reçoivent une raison (C-1) sans changer de statut,
dont 15 portent plusieurs détecteurs, et **179 lignes `non_prise_en_charge` qui ont une requête** (P-7) et reçoivent 195 raisons, sans changer de statut (C15 11 lignes, C16 37, C17 1, C18 135, C19 0 ;
aucune `invalide` ne reçoit de raison). Au total 1 491 lignes changent (183 + 1 129 + 179). Les 183 lignes sont les seules à perdre le statut `compilee` ; 141 sont dans des groupes `scelle` du banc de
compilation (comptées, non jugées ; appartenance approchée par le plus proche ancêtre identifiant de groupe) et 42 en développement. Le détail est dans
`/home/user/scratch/prolog-engineer_lot2/` (`RAPPORT.md`, `changees.tsv`, `differentiel_oracle.tsv`).

### 10.5 Oracle indépendant et écarts

L'oracle (`lot2_detecteurs/oracle/detecteurs_final.py`, sha256 b524a006…, non modifié) est exécuté tel quel sur l'index produit ; il ne porte pas C15 (N) :
C15 est comparé à un second calcul écrit à part (`oracle_N.py`, d'après l'énoncé du diagnostic) et à la liste des 90 lignes du diagnostic (identique).
Le comparateur lit les lignes à suffisante `compilee`, `partielle` et `non_prise_en_charge` (P-7 : 66 214 lignes) ; l'oracle lit la lecture brute (ses propres jetons), le moteur la lecture corrigée.
L'ensemble (notation, langue, détecteur) du moteur égale celui de l'oracle pour C15 (158 lignes communes), C16 (575) et C17 (7 communes) et C19 (13 communes), et pour C18 sur toutes les lignes
`compilee`. Il reste 54 lignes C18 que l'oracle retient et pas le moteur, aucune `compilee` (aucun changement de statut ni de compte sur les `compilee`) :
- 52 lignes (50 `partielle`, 2 `non_prise_en_charge` : 73F29211 fr, 98B(LAENAS, C.P.)51 fr) : une forme étiquetée ADV (« avant », « lors », « après ») ; **P-2** : C18 ne retient que ADP et SCONJ, l'oracle retient aussi ADV (écart déclaré, non ajusté) ;
- 2 lignes (73B95 fr, 73D7 fr) : « jusqu'à », `relation(_, jusque, _)` ; **P-1** : la préposition est représentée par son lemme, l'oracle ne compare que la forme de surface.

Deux écarts de plus, tous deux sur une ligne `non_prise_en_charge` (que P-7 ajoute) :
- 94L3312 fr, C17, **moteur seul** (deux paires) : le dépendant, « têtes » (lemme « tête »), est lu par son lemme, l'oracle le lit par sa forme (« têtes » n'est pas dans sa liste) : lecture déclarée de C17 ;
- 94B171 fr, C19, **oracle seul** : l'atome `relation(a1_e_1_5, contre, a1_e_1_7)` ne porte que des variables d'aspect : le moteur ne lit pas leur position (**P-9**, § 10.6), l'oracle les lit par le suffixe `e_P_I`.
La ligne 98B(JASON)61 fr (« jusque », ADP) est retenue par le moteur et l'oracle (**P-5**).

### 10.6 Limites déclarées

- C16 repose sur une liste d'exclusion écrite à la main (second échantillon : 15 pertes sur 15 ; la liste n'est pas revue). Elle bloque à tort un génitif appositif
  absent de la liste (« la fête de Pâques »), et laisse passer les appositions mal rattachées (virgule), les génitifs séparés par une ponctuation et le génitif
  anglais en « 's » (la tête y suit son complément ; l'alternative « 's » de C19 est conservée par fidélité à la spécification mais « H précède X » l'écarte toujours : sans effet sur les données).
- C17 est étroite (liste du corps) : « la corde des pénitents au cou » n'est pas retenue.
- C18 laisse passer un « before » temporel sans libellé français ou dont le français dit autre chose, et bloque à tort un « avant » spatial étiqueté ADP.
- **P-9 : les variables d'aspect (`a1_…`, `a2_…`, `a3_…`) ne sont pas couvertes** par C16, C17 ni C19. Le libellé d'un aspect n'est pas lu : une variable d'aspect n'a pas de position
  (`position_de_variable/3` ne lit que `e_P_I` et `v_P_I`). Sur l'index complet (lignes `compilee`, `partielle`, `non_prise_en_charge` à requête), les atomes qui en portent
  sont, par genre et par préfixe de la première variable sans position (sortie d'erreur de `compiler_tout.pl`) : `meme` 3 030 (`a1` 2 703, `a2` 274, `a3` 53) et `relation(_, contre|against, _)` 22 (`a1`).
  Une perte de ces atomes ne serait pas signalée. Ce sont des comptes d'atomes, non de pertes.
- C19 ne retient pas les variantes à `type` (34C4, 94B162, deux pertes probables) : la clause « X n'a ni type ni evenement » écarte aussi, à raison, 71F215.
- Hors lot 2 (spécification, § 5) : la convention `role lieu`, le nom d'action en `type`, les renforcements par identité (M1b), le lemmatiseur, « non-X » anglais.

## 11. Lot 3 : les détecteurs C20 et C21, la relation généralisée en rôle (16/12)

Rôle : ingénieur Prolog. Spécification : `SPEC_LOT3_DETECTEURS.md`, hors dépôt (sha256 309954d0…). Autorité : la décision F-33 de la propriétaire du 16/12 (la réduction d'une préposition
spatiale au rôle `lieu` est une perte de précision nommée, mesurée à part, avec un détecteur ; le masquage dans `remplace/2` est supprimé ; garder la préposition est la direction, hors de ce lot),
la décision du 14/12 (« signaler explicitement comme partielles les compilations dont une perte sémantique est démontrée ») et F-31 (c) (aucune équivalence entre un rôle et une préposition en
attendant le pont). Comme aux lots précédents, le lot **ajoute des raisons** : il ne modifie ni Q_s ni Q_n (sauf pour les deux lignes du § 11.3, effet de `remplace/2`), n'emploie pas K, et ne fait
passer aucune ligne de `partielle` à `compilee`.

### 11.1 Le principe

Le lecteur (`interpretation.pl`) range quatorze prépositions sous le rôle `lieu` (`lieu_case/1`) et deux sous `instrument` (`instrument_case/1`) sans garder la préposition :
« derrière Sichem » satisfait la Q_s de « devant Sichem ». τ n'est pas injective sur ce que Φ distingue : la réécriture n'est pas une traduction admise, Q_s ⊑ Φ n'est pas établie, la ligne ne peut
pas être `compilee`.

### 11.2 Les détecteurs

`fidelite:corriger_lot3/2` s'applique **après `corriger_lot2/2`**, au même endroit (`compiler_tout.pl` ; `requetes_iconclass:compiler_avec_voisins/3`), par la même règle de ligne que le lot 2
(`ligne_a_raisons/3`, que `corriger_lot2/2` partage maintenant : C-1, P-7, une `compilee` qui reçoit une raison devient `partielle` et perd la note `recuperee(_)`, une `partielle` ou une
`non_prise_en_charge` à requête reçoit la raison sans changer de statut, une ligne sans suffisante est rendue telle quelle). Les détecteurs lisent Q_s et la lecture corrigée de la ligne
(`lecture_de_la_ligne/3`, P-8) ; l'échec ou l'exception d'un détecteur est une raison (`detecteur_en_echec(c20)`, `detecteur_en_erreur(c20, E)`), jamais un repli. Choix : `corriger_lot3/2` est
un prédicat à côté de `corriger_lot2/2` (le lot 3 a sa liste de détecteurs, `detecteur_lot3/3`, son interrupteur et ses comptes ; un C22, F-32, s'y ajoute par une clause sans toucher à C20 ni à C21).

| code | raison | condition |
|---|---|---|
| C20 | `relation_generalisee(Prep, lieu)` | pour chaque atome `role(E, lieu, X)` de Q_s : la préposition source `P` est le jeton `case` de lemme dans `lieu_case/1`, trouvé comme `role_syntaxique/6` (`interpretation.pl`, l. 412–418) le trouve : sur le mot de X (direct) ; sinon sur un ancêtre de X avant l'événement ; sinon sur un coordonné ; sinon, pour un pronom relatif, sur le `case` du pronom, enfant `obl` de la relative (`acl`) dont X est la tête (ou l'un des ancêtres). La raison est émise **sauf** si Q_s contient un `relation(_, R, X)` qui vise **X lui-même** avec `R` égal à `P` (forme ou lemme, casse non comptée). `Prep` est le lemme de `P`. |
| C21 | `relation_generalisee(Prep, instrument)` | la même définition pour `role(E, instrument, X)` et `instrument_case/1` (« avec », « with »). |

« Gardée ailleurs » ne garde pas le complément : dans « preaching in the synagogue in Ephesus », « in Ephesus » est gardé (relation), « in the synagogue » est perdu, la raison est émise.
La lecture de la préposition source suit la mesure `lot3_mesures/prepositions_lieu` ; les détecteurs sont écrits à nouveau, proprement, dans `fidelite.pl` et testés (`test_lot3_detecteurs_impl.pl`).
Chaque détecteur existe en deux formes, comme au lot 2 : `relation_generalisee_lieu/4` (N, L, F) lit la lecture de la ligne, `relation_generalisee_lieu_sur/3` (Ts, As) lit une lecture déjà tirée
(les tests l'exercent sur des lectures écrites à la main) ; de même pour `_instrument`. La dépendance aux noms de variables est celle du lot 2 (`position_de_variable/3`, § 10.3) : X et l'événement E
se lient à leur mot par `e_P_I` et `v_P_I`.

**Préposition introuvable.** Si aucune préposition source n'est trouvée pour un atome (variable d'aspect `a1_e_…`, dont le libellé n'est pas lu ; construction non prévue ; ligne sans lecture),
aucune raison n'est émise pour cet atome ; il est compté à part (`fidelite:atomes_sans_preposition/2`, sur la sortie d'erreur de `compiler_tout.pl` : `statut-rôle-cause-nombre`, cause
`introuvable` ou `sans_lecture`). Un test garde que le compte est nul sur les lignes `compilee`.

**L'interrupteur de C21.** La spécification subordonne l'activation de C21 à la revue sémantique (« avec », « with » réduits à `instrument` ne vérifient pas Q_s ⊑ Φ : lecture comitative,
« covenant with Moses », « child playing with animals »). C21 est écrit et branché derrière un **fait**, `fidelite:interrupteur_detecteur(c21, actif)`, **activé par défaut** (une
revue décidera s'il le reste). Inactif (`interrupteur_detecteur(c21, inactif)`), C21 n'est ni évalué ni compté ; un état hors de `{actif, inactif}` est une erreur (`must_be`). L'état est un
fait de `fidelite.pl` : il est donc couvert par l'empreinte du code de `requetes_index.pl` (changer l'interrupteur, c'est changer le code, et l'index devient périmé). L'état est inscrit dans les comptes
(`lot 3 : interrupteurs des detecteurs (nom-etat) : [c20-actif,c21-actif]`) et lisible par `fidelite:detecteurs_lot3/1`.

### 11.3 `remplace/2`

`requetes_iconclass.pl`, `remplace/2` (le contrôle de perte de contribution de la réécriture des gérondifs, `pertes_de_contribution/3`) tenait pour couverte une préposition dont le complément est lu
comme un rôle, y compris `lieu` et `instrument`. **Il ne la tient plus pour couverte** quand la préposition est dans `lieu_case/1` ou `instrument_case/1` (`role_qui_efface_la_preposition/1`) : une perte
que C20 et C21 nomment n'est pas « couverte » ailleurs. `agent_case/1` (« par », « by ») garde son comportement. Le masquage ne concernait que la réécriture des gérondifs (6 lectures sur 81 394) et ne
cachait aucune ligne `compilee` : l'effet est limité à deux lignes déjà `partielle` (73C72216 en, « in Sychar » ; 43C734 en, « with animals »), qui perdent la réécriture du gérondif
(trait `gerondif_non_reecrit(perte(...))`) ; leur nouvelle Q_s et leur statut sont rapportés au § 11.4. Le comportement ne dépend pas de l'interrupteur de C21 : si C21 est inactif, « avec »/« with »
perdus par un gérondif ne sont pas couverts non plus (le côté conservateur : la compilation d'avant la réécriture).

### 11.4 Mesure sur l'index complet (81 394 compilations)

Avant : l'index du lot 2 (§ 10.4) ; après : ce code, C21 actif (reconstruction `reconstruire_chaine.pl --depuis=requetes_index`, même base, registre 1.0.1, palier p1).

| | avant | après |
|---|---|---|
| `compilee` | 11 048 | 10 725 (-323) |
| `partielle` | 53 886 | 54 209 (+323) |
| `non_prise_en_charge` | 16 101 | 16 101 |
| `invalide` | 359 | 359 |

La seule transition de statut est `compilee` vers `partielle` (323 lignes) ; aucune ligne ne passe de `partielle` à `compilee` ; aucune `non_prise_en_charge` ne change de statut ; aucun
`detecteur_en_erreur` ni `detecteur_en_echec`. Aucune Q_s, aucune Q_n, aucun type, aucune famille ne change, **sauf les deux lignes du § 11.3**.

Lignes `compilee` d'avant retenues, par détecteur et par langue (lignes distinctes (notation, langue)) :

| détecteur | en | fr | total | attendu (spécification) |
|---|---|---|---|---|
| C20 `lieu` | 152 | 106 | 258 | 258 (152 en, 106 fr) |
| C21 `instrument` | 41 | 30 | 71 | 71 (41 en, 30 fr) |
| union | 189 | 134 | 323 | 323 (les deux : 6, soit 4 en et 2 fr) |

Test différentiel : l'ensemble (notation, langue, détecteur) des lignes `compilee` d'avant qui reçoivent C20 ou C21 (329) **égale** la liste de la mesure
(`lot3_mesures/prepositions_lieu/lignes_compilee_lieu_instrument.tsv`, 329 couples) : zéro manquant, zéro en plus. Les raisons d'avant restent intactes et en tête (hors la note `recuperee(_)`).
S'y ajoutent les lignes déjà `partielle` ou `non_prise_en_charge` à requête qui reçoivent la raison sans changer de statut (C-1, P-7). Au total 3 704 lignes changent (323 `compilee` -> `partielle`,
3 164 `partielle` qui reçoivent une raison, 217 `non_prise_en_charge` qui en reçoivent une). Compteurs de la sortie d'erreur de `compiler_tout.pl` (« lot 3 : … ») : l'état des interrupteurs
(`[c20-actif,c21-actif]`) ; 2 899 lignes portent `relation_generalisee(_, lieu)` et 998 `relation_generalisee(_, instrument)`, tous statuts ; les 323 lignes `compilee` qui passent à `partielle`, par
rôle et langue ; et **les atomes sans préposition source** (aucune raison) : `partielle` 558 `lieu` et 181 `instrument`, `non_prise_en_charge` 4 `lieu` et 1 `instrument`, **zéro** sur les lignes
`compilee` (variables d'aspect, dont le libellé n'est pas lu : les 744 atomes de la mesure).

Rapport, sans effet sur la détection (lignes `compilee` d'avant retenues ; une ligne compte pour chaque classe qu'elle porte) : par préposition, `lieu` en : in 76, on 42, at 24, before 11, near 1 ;
fr : dans 58, sur 33, devant 12, sous 3, derrière 1 ; `instrument` en : with 41 ; fr : avec 30. Par classe (proposition de la mesure, non décision) : générique (dans, in, at) 158 lignes (dont 156 n'ont que
des prépositions génériques), topologique (sur, on) 75, position relative (devant, derrière, sous, près, before, behind, under, near, beside) 28. Les lignes dont le complément est temporel ou
circonstanciel (« at night », « in a dream », « sur ordre ») sont celles de la colonne `complements_non_spatiaux_main` de la liste de la mesure (liste manuelle, approximative) : elles sont retenues comme
les autres ; le détecteur ne les distingue pas.

**Les deux lignes du § 11.3** (les deux sont `partielle` avant et après ; leur type ne change pas ; leur Q_s, leur Q_n et leur famille changent avec la lecture du gérondif) :
- 73C72216 en (« Christ preaching in Sychar ») : la réécriture du gérondif est abandonnée, `gerondif_non_reecrit(perte([in]))`, qui remplace `gerondif_reecrit(preaching,preach)`. Q_s avant :
  `et([nom(e_1_4,['SYCHAR']), type(e_1_1,christ), evenement(v_1_2,preach), role(v_1_2,agent,e_1_1), role(v_1_2,lieu,e_1_4)])` ; après :
  `et([type(e_1_2,preaching), nom(e_1_4,['SYCHAR']), type(e_1_1,christ), relation(e_1_2,in,e_1_4)])` : la préposition « in » est gardée, le gérondif devient un `type`. Statut : `partielle`.
- 43C734 en (« child playing with animals ») : `gerondif_non_reecrit(perte([with]))`. Q_s avant : `et([type(e_1_1,child), type(e_1_4,animal), evenement(v_1_2,play), role(v_1_2,agent,e_1_1), role(v_1_2,instrument,e_1_4)])` ;
  après : `et([type(e_1_1,child), type(e_1_2,playing), type(e_1_4,animal), relation(e_1_2,with,e_1_4)])`. Statut : `partielle`.
Aucune de ces deux Q_s ne porte plus de `role(_, lieu|instrument, _)` : C20 et C21 n'ont rien à y nommer.

Détail : `/home/user/scratch/prolog-engineer_lot3/` (`RAPPORT.md`, `comparaison.txt`, `lignes_lot3.tsv`).

### 11.5 Limites déclarées

- La classe de prépositions lues est celle du lecteur : `lieu_case/1` (14 prépositions) et `instrument_case/1` (« avec », « with ») ; le français « à » n'est pas touché (`à Rome` reste une `relation`) : asymétrie
  de langue avec « at » (en), signalée par la mesure.
- Les atomes d'aspect (`a1_e_…`) ne sont pas couverts : leur préposition est introuvable (compte à part).
- Les prépositions complexes (« in front of », « on top of ») sont lues `in` + un nom : `Prep` est `in` (le nom relationnel n'entre pas dans la raison).
- Le détecteur nomme la perte par préposition et par rôle ; il ne dit rien du type sémantique du complément (temps, circonstance : « at night », « in a dream »), ni de la classe de la préposition (générique, topologique, position
  relative) : ces classes servent à une future règle qualifiée (F-33 (a)), qui n'est pas ouverte ici.
- La classe « relation généralisée » est proposée pour la prochaine révision de TYPOLOGIE.md (P7 par analogie, avec P18 « identité indue »).

## 12. C24 : la parenthèse non classée d'une ligne `gabarit` (chantier A)

Rôle : ingénieur Prolog. Spécification : celle de l'orchestrateur, approuvée, qui répond à l'écart signalé par l'étude du lot 4 (`SPEC_LOT4.md`, § 4 « Écart hors du lot » et § 9, E-3 ; copie
de référence sous `/home/user/donnees/etudes/lot4_f4_2012/`). Comme aux lots précédents, la correction **ajoute une raison** : elle ne modifie ni Q_s, ni Q_n, ni le type, ni la famille, et
n'emploie pas K.

### 12.1 Le constat

La garde `requetes_iconclass:parentheses_non_lues/3` (§ 4 : « parenthèses non lues ») ne s'appliquait qu'aux branches `scene` et `classe`. Sur l'index de la base construite sur main `b4c6dae`
(81 394 lignes), des lignes `compilee` portent une parenthèse non classée (`facultatif(C)` dans la partie 1 lue du libellé) dont les mots ne sont lus par aucune branche, parce que la
grammaire des libellés l'exige (`definitions:mots_de_parenthese/3` donne au moins un mot) :

| type | en | fr |
|---|---|---|
| `gabarit` | 14 | 17 |
| `individu` | 22 | 30 |
| `recit` | 8 | 27 |

Exemple : 92N18(FORK) fr, « attributs de Pluton : fourche (à deux pointes) » : Q_s = `fourche` ET `attribut`, sans « à deux pointes ». La liste de ces lignes, figée avant l'implémentation
(`/home/user/donnees/etudes/c24_2012/C24_candidats.tsv`, 120 lignes), est celle que la base redonne.

### 12.2 La règle

C24 est évaluée dans `fidelite:corriger_lot3/2`, après C20 et C21, sur les seules lignes de type `gabarit` (`ligne_c24/2`), avec la règle de ligne commune aux lots 2 et 3
(`ligne_a_raisons/3` : une `compilee` qui reçoit la raison devient `partielle` et perd la note `recuperee(_)` ; une `partielle` ou une `non_prise_en_charge` à requête la reçoit sans changer
de statut ; une ligne sans suffisante est rendue telle quelle). Pour chaque `facultatif(C)` de la partie 1 lue de (notation, langue) dont `definitions:mots_de_parenthese(Langue, C, Mots)` donne
au moins un mot, la raison `parenthese_non_lue(C)` est ajoutée : la même forme que dans `scene` et `classe`. Sans partie 1 lue, une parenthèse sans mot, une parenthèse d'une autre partie
(la garde ne lit que la partie 1) ou de l'autre langue : aucune raison. L'exception ou l'échec du détecteur est une raison (`detecteur_en_erreur(c24, E)`, `detecteur_en_echec(c24)`), comme aux lots 2 et 3.

Choix de câblage : C24 est dans `corriger_lot3/2` (donc au même endroit que C20 et C21 : `compiler_avec_voisins/3` et `compiler_tout.pl`) et non dans la branche `gabarit` de `compiler_/7`. Le
détecteur lit la ligne (type, statut) et sa partie lue, ce que fait le lot 3 ; la garde de `scene` et `classe` reste dans `compiler_/7`. Elle n'est pas dans `detecteur_lot3/3` (ni dans
`detecteurs_lot3/1`) parce que ces détecteurs ne reçoivent pas le type de la ligne ; elle n'a pas d'interrupteur.

### 12.3 `individu` et `recit` : non touchés, à examiner

Les types `individu` et `recit` ne sont pas corrigés : la description n'y est qu'une compatibilité (`FONDEMENTS.md`, § 3.2) et l'omission d'une parenthèse y est peut-être légitime. Leurs 22 en,
30 fr et 8 en, 27 fr lignes (§ 12.1) restent `compilee` ; le point est à examiner (décision de l'orchestrateur ou de la propriétaire). Les tests gardent l'absence de régression : une ligne
`individu` ou `recit` n'est pas modifiée.

### 12.4 Tests et limites

`tests/plunit/test_c24_parenthese_gabarit_spec.pl` (écrit avant l'implémentation, d'après la spécification) : des lignes écrites à la main, des générateurs à graine, la liste figée, l'index
complet et le chemin `compiler_avec_voisins/3` (les groupes qui demandent la base sont sautés sans `OEDIPAMAAS_BASE`). Limite : la garde est celle de scene et classe, la partie 1 seule ; les mots
de la parenthèse ne sont pas lus, la raison dit seulement qu'ils ne le sont pas.

### 12.5 Interaction avec C14 (adjudication de l'orchestrateur, 20/12)

C24 s'applique après C14. Une ligne `gabarit` que C14 seule faisait passer de `compilee` à `partielle` peut désormais être
`partielle` sans registre, par C24 : c'est le cas, et le seul, de `25F72(SQUID)` fr (« + apothéose, déification »). Elle
n'est plus comptée comme un passage dû à C14 (40 passages au lieu de 41 ; 39 au lieu de 40 sur l'ancien ensemble) ; avec
le registre, elle garde la raison de C24 et reçoit en plus celle de C14. `tests/plunit/test_defauts_ressource.pl` le
vérifie ligne à ligne, avec l'ancien et le nouveau compte. La règle « une compilation déjà partielle est inchangée,
raisons comprises » des lots 2 et 3 vaut pour le statut : les raisons d'un détecteur postérieur s'ajoutent.

## 13. FCR : un mot du libellé non représenté interdit `compilee` (30/12, v0.9 du 01/01)

Spécification : `SPEC_COMPLEMENT_NON_REPRESENTE.md`, v0.6 (v0.7 et v0.7.1 pour D5 ; v0.8 et v0.8.1 pour M1, M2, M5 et les limites ; v0.9 pour le degré, DEG). Code : `oedipamaas/socle/bilan_mots.pl` (le bilan), `fidelite:corriger_complements/2` (la raison).

### 13.1 Règle

Chaque mot de la lecture de la partie 1 est d'une seule catégorie : **dispensé**, **représenté** par la suffisante finale, ou dans le **reste**.
Un reste non vide donne la raison `complement_non_represente(Mots)`, où `Mots` est la liste des formes du texte, dans l'ordre. Une ligne `compilee` devient
`partielle` ; une ligne déjà `partielle` reçoit la raison à la fin, pour information ; les autres lignes (`non_prise_en_charge`, `invalide`) ne changent
pas. Le détecteur ne change ni suffisante, ni nécessaire, ni type, ni famille. Il s'applique après le lot 3, dans `compiler_tout.pl` et
`compiler_avec_voisins/3`. Avec l'option de la coordination des classes (désactivée par défaut), il s'applique après elle, qui peut changer la
suffisante : coordination, puis FCR, puis le contrôle R3. Les comptes de FCR se font contre la liste qui le précède.

La raison FCR ne retire aucune raison. Elle ne retire une note `recuperee(_)` que lorsqu'elle retire le statut `compilee` (lot 1 : la note n'est portée
que par une ligne `compilee`) ; un tel retrait se liste à chaque mesure.

**Comparaison I1 entre deux versions du détecteur** (v0.8.1). FCR écrit une seule raison par ligne, qui porte tout le reste. Pour un même détecteur,
l'ancienne liste de `Mots` doit être une sous-suite de la nouvelle : des mots ajoutés à une raison existante ne sont pas un écart, un mot retiré en est
un. Un outil qui exige que les anciennes raisons soient un préfixe des nouvelles compte à tort ces lignes comme des écarts.

Le bilan ne dépend pas des autres raisons de la ligne. Un mot du reste qu'une autre raison nomme aussi (`non_couvert`, `metalangage`) est dans `Mots`
comme les autres ; un mot dispensé ou représenté n'y est pas, même si une autre raison le nomme.

`definitions_index` reçoit la raison selon son propre bilan, à la compilation de la définition (`fidelite:corriger_statut_de_definition/7`) : définition
`compilee` (qui devient `partielle`) ou déjà `partielle`, quand la requête de `compiler/3` est `compilee` et que le détecteur retient des mots sur sa
suffisante. Quand `compiler/3` ne rend pas la requête `compilee`, la définition n'est pas examinée (§ 13.2). Les corrections d'ensemble (C14, lots 2 et 3,
voisinage) ne sont pas connues à cette étape : une définition peut recevoir la raison alors que sa ligne de requête, rendue partielle par l'une d'elles,
porte un autre reste.

Quand `compiler/3` lève une exception E ou échoue, l'examen est impossible et la définition n'est pas tenue pour vérifiée (v0.7 ; retrait pur) : une
définition `compilee` devient `partielle` avec la raison `detecteur_en_erreur(fcr, E)` (échec : `detecteur_en_echec(fcr)`), ses notes `recuperee(_)`
retirées ; une définition `partielle` reçoit la raison à la fin. `Examen = requete_en_erreur(E)` (échec : `requete_en_echec`) ;
`compiler_definitions.pl` compte ces définitions à part et les imprime une à une. Laisser la définition inchangée garderait un `compilee` que FCR n'a
pas pu vérifier. Une note `renforcee(R)` hors registre n'est pas dans ce cas : elle est relancée (`renforcement:relancer_si_hors_registre/1`, R3 bis) et
arrête la commande, comme dans `compiler_tout.pl`. Quand `compiler/3` rend la requête `invalide` avec la raison `exception(E)` ou `echec` (exception ou
échec absorbés dans `compiler_/7` ; v0.8, M5), l'examen est impossible de la même manière : une définition `compilee` devient `partielle` avec
`detecteur_en_erreur(fcr, E)` (resp. `detecteur_en_echec(fcr)`), une `partielle` reçoit la raison. Les autres requêtes non compilées restent
`requete_non_compilee(Statut)`, sans raison. Cas connu : avec l'option de la coordination des classes, `compiler/3` lève `coordination_mal_formee` sur
`43C7123` fr (défaut de la règle, non corrigé : `docs/mesures/COORDINATION_DE_CLASSE_2612.md`).

Précisions de la v0.7.1 :
- `error(resource_error(_), _)` (mémoire, pile) levée par `compiler/3` est toujours relancée dans D5, comme abort et halt : c'est l'environnement, pas la
  ligne.
- Sans l'option de la coordination des classes, aucun examen impossible « inconnu » n'est attendu : `compiler/3` qui lève ou échoue, ou, depuis la
  v0.8.1, une requête `invalide` avec `exception(E)` (exception absorbée dans `compiler_/7`, traitée comme une exception levée). S'il en survient au
  moins un, `compiler_definitions.pl` imprime les lignes concernées et s'arrête en erreur, sans écrire `definitions_index.pl` ni son empreinte. Avec
  l'option, ils sont comptés et imprimés, et l'index est écrit. Une requête `invalide` avec `echec` est le seul examen impossible connu (M5) : il est
  compté et imprimé, et n'arrête jamais la commande. `fidelite:corriger_statut_de_definition/8` rend l'origine de chaque examen impossible.
- Déterminisme : les raisons sont écrites dans `definitions_index.pl` et `requetes_index.pl` après `copy_term` et
  `numbervars(…, 0, _, [singletons(true)])` (`compiler_definitions.pl`, `compiler_tout.pl`). La variable libre du contexte d'une exception s'écrit `_` ;
  une ligne sans variable ne change pas d'un octet.

Un mot n'est dispensé que par sa fonction dans l'arbre. La liste est fermée :

| Dispense | Critère |
|---|---|
| ponctuation | PUNCT ou relation `punct` |
| article | DET avec `PronType=Art`, **en fonction `det` seulement** ; jamais avec `Poss=Yes`. « au » en `case` suit la règle de `case` |
| coordination, auxiliaire, copule, explétif | relations `cc`, `aux`, `cop`, `expl` |
| subordonnant d'une complétive | `mark` sous `ccomp`, `csubj` ou `xcomp`, ou sous un conjoint d'un tel prédicat (la fonction se lit par `conj`) |
| relatif | PRON ou DET avec `PronType=Rel` |
| contexte avant « : » | type `classe` seulement |
| exemple | en position : un segment que le compilateur écarte (`definitions:segment_exemple/1`) **et** dont la marque est suivie de sa ponctuation (« e.g. », « eg. », « ex. », « p. ex. », « exemple : », « example : ») ; « ex » sans point (« ex-voto ») n'introduit rien |
| métalangage | en tête de ce qui est lu (D4) |
| fréquence (D1) | `advmod` déclaré par `necessaire_separee:frequence/2` |

Tout autre mot non représenté est nommé, sans égard à sa forme : possessifs, « à » + infinitif, mots étrangers, titre cité, « all », réfléchi hors `expl`,
« etc. » final, numéro d'une référence coupée. Une négation (`Polarity=Neg`) n'est d'aucune classe dispensée.

Un mot est représenté s'il porte la variable d'une entité ou d'un événement, ou si un atome **de son occurrence** le porte (la couverture de C2), y compris
dans une référence coupée. Le nom d'une relation ou d'un rôle ne porte aucun mot.

**Le degré (v0.9, DEG).** Une occurrence `ADJ` ou `ADV` avec `Degree=Cmp` ou `Degree=Sup`, dont la forme en minuscules diffère du lemme
(« later » de `late`, « lower » de `low`), dit une relation à un autre terme ou à un ensemble. Le positif ne l'implique pas et n'en est pas une lecture
(« later » n'implique pas « late »). Elle n'est représentée que si un atome de son occurrence porte sa **forme** : un nom, ou un terme dont les mots
contiennent, à la suite, ceux de la forme (composé du lexique « lower berth », ou la forme elle-même). La variable, le lemme, une relation ou un lien ne
suffisent pas : l'occurrence est alors dans le reste, donc nommée par `complement_non_represente`. La condition s'ajoute aux voies de représentation,
elle n'en crée aucune : la règle ne fait que retirer. Elle vaut aussi pour un membre d'une unité représentée par sa tête. Les dispenses par la fonction
et par la position ne changent pas. Une forme égale au lemme (« further », « most ») n'est pas concernée. Aucune liste de mots.

**L'occurrence.** Un atome vient de l'occurrence d'un mot quand une de ses variables est dans la phrase du mot et que ce mot est l'occurrence de l'un de ses
termes (type, nom, propriété, événement) :

- **terme composé** (plusieurs morceaux, « two-wheeled », « coup de pied », un nom en plusieurs mots ; ou deux mots voisins écrits soudés) que la phrase
  épelle par une suite de mots (formes, lemmes ou singuliers ; la ponctuation et les déterminants intercalés sont passés) : il ne couvre que les mots de
  cette suite, jamais un mot libre de même forme ailleurs ;
- **terme simple**, ou composé que la phrase n'épelle pas : parmi les occurrences du même mot (même forme ou même lemme, apostrophes et guillemets ôtés,
  un mot à trait d'union restant entier ; non dispensées par leur position), ce mot est le premier : par la distance dans l'arbre à la variable, puis un
  descendant du mot de la variable avant un autre, puis l'ordre du texte. Pour `propriete(x, p)`, le mot de `x` passe après les autres.

Un atome sans position dans la partie 1 (le nom hérité d'un ancêtre `nom(v(personne), …)`, un aspect `a1_…`) ne vient d'aucune occurrence ; `genre(W)`,
sans variable, vaut pour la première occurrence. Chaque occurrence est jugée seule : un titre cité ou une unité étrangère répétés sont nommés en entier
quand aucun atome ne vient d'eux, mots déjà `non_couvert` compris.

Une **adposition** n'est représentée que par une relation ou par un composé :

- en `case` seulement, par la relation qu'elle introduit : une relation de même préposition vers la variable de son complément (un génitif porté par
  `relation(_, '\'', _)` en est une), un rôle de ce complément, ou une identité. Un « de » `det` ou un « à » `advmod` n'est pas couvert par le rôle de
  son gouverneur ;
- **le complément à SON gouverneur** (v0.8, M2 ; resserrement de la revue v0.3, § 4.3) : l'atome doit relier le complément à son gouverneur dans
  l'arbre. Un rôle doit partir du référent du gouverneur vers le complément, une relation de même préposition doit partir de ce référent vers la
  variable du complément, une identité doit lier les deux (dans un sens ou l'autre). Le gouverneur d'un conjoint est celui du premier conjoint ; un
  complément racine n'a pas de gouverneur. Un rôle d'un autre événement, ou une relation depuis un autre mot, ne couvrent pas. **Le référent du
  gouverneur** est la variable du mot gouverneur. Quand ce mot n'en a pas en propre (v0.8.1), c'est la variable de l'atome qui représente cette
  occurrence (un `nom`, ou un type composé ; « John of God » : le référent de « God » est celui du nom), à condition que cet atome soit unique ; sinon
  la lecture stricte s'applique, et l'adposition est nommée ;
- par un terme de l'occurrence du complément qui porte à la fois l'adposition et son complément ; quand la phrase épelle ce terme, les deux mots sont
  dans la même suite (le « d' » de « d'un coup de pied » n'est pas le « de » de `coup de pied`) ; cette voie ne change pas avec M2.

Un **`mark`** non dispensé dont le prédicat est sous `advcl` ou `acl` (un conjoint prend la fonction du premier), et toute locution en `mark` non
dispensée, ne sont représentés que si un atome relie le prédicat subordonné à son gouverneur : une relation ou un rôle entre leurs deux variables, ou une
`propriete` du gouverneur qui porte le mot du prédicat (« corne à boire »). Jamais par une identité, un rôle sans ce lien, un composé ou un nom.
Un `mark` rattaché à un autre mot (`nmod`, `obj`, `obl`…) est représenté par le même lien entre ce mot et son gouverneur, ou, comme tout mot, par son
propre atome.

Une **unité** (`fixed`, `flat`, `goeswith`) prend la catégorie de sa tête : elle est représentée si sa tête l'est, et tous ses mots sont nommés si elle est
dans le reste. **Exception (v0.8, M1 ; v0.8.1)** : quand la tête est dispensée, par sa fonction ou comme adverbe de fréquence (D1), un membre n'hérite
de la dispense que s'il est d'une classe que le principe dispense déjà, et s'il ne porte pas `Polarity=Neg` :

| Membre qui hérite | Critère |
|---|---|
| article, relatif | PRON ou DET avec `PronType=Art` (sans `Poss=Yes`) ou `PronType=Rel` |
| ponctuation | PUNCT ; SYM « / » entre deux coordonnants (les deux mots voisins sont `CCONJ` : « et/ou ») |
| adposition, conjonction | ADP, CCONJ, SCONJ |
| auxiliaire, particule | AUX ; PART non négative |

Tout autre membre (`NOUN`, `PROPN`, `VERB`, `ADJ`, `NUM`, `ADV`, un PRON ou un DET d'une autre sorte, `X`, `INTJ`, un autre `SYM`, un membre nié) est
jugé seul : dispensé par sa propre fonction, représenté par sa propre occurrence, ou nommé (« as well as » : `well` ; « aussi bien que » : `bien`). La
règle vaut aussi pour les membres `goeswith`. Un `compound` (ou un mot composé) n'est pas une unité de ce paragraphe : chacun de ses mots est déjà jugé
par sa propre fonction. Une **locution** (unité `fixed` ou `flat` dont la tête est en `case` ou `mark`) n'est représentée que par la relation qu'elle
introduit (`case`) ou par le lien (`mark`).

### 13.2 Limites

- La partie 1 seulement : les parties de gabarit, de « ~ » et les parties de rang supérieur à 1 ne sont pas dans le bilan.
- Hors champ : `gabarit` (D2) ; `individu` et `recit` (biographie facultative, `FONDEMENTS.md`, § 3).
- **Définitions non examinées (D5)** : une définition `compilee` dont la requête de `compiler/3` n'est pas `compilee` n'est pas examinée : 49 718
  sous Stanza et 47 950 sous UDPipe (détail au § 13.3). `projection.pl` les lit. Un bilan propre à la définition, sur les termes de `def/5`, est un travail à
  reprendre : c'est une décision de conception (la notion de « représenté » n'y est pas définie).
- **Erreur de ressource absorbée** : `compiler_brute_/4` absorbe aussi une `resource_error` levée dans `compiler_/7`. La requête est `invalide` avec
  `exception(E)` : sans l'option de la coordination des classes, la commande des définitions s'arrête (v0.8.1) ; avec l'option, D5 rend
  `detecteur_en_erreur(fcr, E)` sans la relancer. Aucune ligne `exception(` dans les bases de référence. Hors de ce lot (v0.8.1) : `fidelite:
  detecter_lot2/6` et `necessaire_separee` absorbent aussi une `resource_error` (en `detecteur_en_erreur` pour le premier, en anomalie puis échec pour
  le second) ; la relance de la v0.7.1 ne les couvre pas, et le contenu d'un index peut alors dépendre de la machine.
- **`case` d'un complément racine** (v0.8, M2) : sans gouverneur, il n'est couvert que par un composé, même quand la suffisante le relie à un dépendant
  du complément (« man [est] on horse », le complément étant le prédicat).
- **Gouverneur et identités** (v0.8, M2) : seul le référent du gouverneur compte ; une variable que `meme` lie à la sienne n'est pas la sienne. Quand
  plusieurs atomes représentent un gouverneur sans variable, la lecture reste stricte.
- **Partitif lu comme `case`** (v0.8.1) : quand l'analyseur rattache le « de » partitif de « des » ou de « de la » en `case` d'une racine (73C74221 et
  71T35 fr, UDPipe), il est nommé à tort. L'erreur est sûre (retrait).
- **Relation portée par le sujet** (v0.8.1) : quand le gouverneur est un verbe et que la suffisante met la relation sur son sujet (« man sitting on
  horse », `relation(man, on, horse)`), « on » est nommé.
- **`projection.pl` et les ancêtres** (v0.8, M3) : `projeter/3` ne donne comme `etabli` que la notation établie la plus précise d'une branche. Quand une
  définition descendante perd `compilee`, un ancêtre déjà impliqué peut donc apparaître `etabli` en propre. Ce n'est pas une affirmation nouvelle, et ce
  comportement est commun à tous les détecteurs qui touchent `definitions_index.pl` ; il n'est pas corrigé.
- **Mot représenté par sa seule variable** : la variable d'une entité ou d'un événement suffit, même quand aucun atome ne porte la forme ni le lemme du
  mot (mots étrangers d'un nom ; « St. » lu par UDPipe, que l'atome `st` porte sans son point ; un « l' » pris pour un nom propre). Ces mots sont comptés
  représentés.
- L'occurrence d'un atome se déduit des positions de ses variables, de l'arbre et du texte : le compilateur n'écrit pas la provenance de ses atomes. Un
  atome d'un composé formé à travers un trait d'union (« snake-bites » : `snakebite`) ne couvre pas ses parties (la couverture de C2 ne le fait pas).
- **Composé non épelé** : un terme composé dont la phrase ne porte pas la suite (composé discontinu, « young or adult man » : `young man` ; « card and
  dice games » : `card game` ; « du » non découpé) couvre par ses morceaux, au premier rang : il peut alors couvrir un mot libre de même forme. Sous le
  code de la v0.6, 37 mots (Stanza) et 39 (UDPipe) des lignes de l'index avec registre ne sont représentés que par cette voie ; les retirer nommerait
  des composés discontinus légitimes.
- **Deux occurrences, un atome** (49L17 « lettre initiale, initiales » ; 11F4411) : la seconde occurrence est nommée (retrait sûr).
- **Le lien couvre le `mark`, pas le sens du mot** : un mot plein pris pour un `mark` est couvert dès qu'une relation relie les deux bouts. Exemple
  (UDPipe) : 96B547 fr, « le Rameau d'or' à l'entrée » ; « or' », lu comme un `mark`, est tenu pour représenté par la relation entre « Rameau » et
  « entrée », alors que l'or n'est dans aucun atome. La définition reste `compilee`, comme sur `main`.
- Le langage des requêtes n'a pas de lien entre deux événements : le `mark` d'une circonstancielle rattachée à un verbe est donc presque toujours
  nommé.
- Le lien d'un `mark` se lit sur l'arbre : une relation ou un rôle entre la tête du `mark` et sa tête syntaxique le couvre, même quand l'analyse est
  fautive (relative prise pour une circonstancielle, complément nominal pris pour un prédicat) et que l'atome vient d'une autre construction.
  Exemple : 11H(LAMBERT)68 fr (UDPipe), « alors qu'il est généralement à genoux » est couvert par la relation `à` entre « Lambert » et « genoux ».
- Le partitif « de la » que l'analyseur rattache en `det` a pour tête « de », ADP sans `PronType` : l'unité est nommée, bien que « la » porte
  `PronType=Art`.
- La dispense d'un segment d'exemple vaut par phrase de la lecture : quand l'analyseur coupe après « p.ex. », les mots de l'exemple sont nommés.
- `definitions:segment_exemple/1`, que le compilateur et C2 emploient, prend encore « ex » ou « example » sans ponctuation pour une marque d'exemple : le
  corriger changerait des suffisantes, hors de FCR. Il ne reconnaît pas « e.g » suivi d'un point séparé, ni « p.ex » d'un seul jeton (découpages
  d'UDPipe) : ces marques et leurs exemples restent nommés.

- **Degré (v0.9).** La règle lit le trait `Degree` et le lemme de l'analyseur : un comparatif analytique (« more open », « plus bas »), lu en deux mots,
  et un comparatif que l'analyseur rend sans trait ou avec un lemme égal à la forme ne sont pas concernés. Aucune occurrence en français dans
  `base_ref_3112t` (Stanza). Les atomes gardent le positif (`propriete(life, late)`) : la suffisante d'une ligne devenue `partielle` n'est pas corrigée.
  Les types `individu`, `recit` et `gabarit` restent hors champ. Mesure : `docs/mesures/FCR_DEGRE_0101.md`.

### 13.3 Mesures (v0.6, index entiers ; « avant » = `main` b7818347 sans FCR)

Les mesures de la v0.8 et de la v0.8.1 (M1, M2, M5 ; « avant » = `main` avec FCR v0.7.1) sont dans `docs/mesures/FCR_SUITE_3112.md`. Les tableaux ci-dessous restent ceux
de la v0.6.

Bases : `base_ref_3012s` (Stanza), `base_ref_2712b` (UDPipe). Comparaison ligne à ligne : aucun écart à I1 (seul `compilee` → `partielle` ; type,
formules, famille et autres raisons inchangés), aucune note `recuperee` retirée, aucun détecteur en échec.

Lignes `compilee`, avant → après :

| | Stanza | UDPipe |
|---|---|---|
| requêtes, avec registre | 10 699 → 10 555 (−144) | 9 825 → 9 703 (−122) |
| requêtes, sans registre | 10 776 → 10 632 (−144) | 9 901 → 9 779 (−122) |
| définitions | 63 460 → 63 058 (−402) | 60 714 → 60 323 (−391) |

Lignes déjà `partielle` qui reçoivent la raison : requêtes 14 046 (Stanza) et 16 813 (UDPipe), avec ou sans registre ; définitions 29 et 21.

Définitions `compilee` avant FCR, par examen (D5) :

| | Stanza | UDPipe |
|---|---|---|
| examinées | 10 459 | 9 658 |
| hors champ (biographie, D2) | 1 838 + 1 445 | 1 831 + 1 275 |
| non examinées, requête `partielle` | 37 982 | 36 298 |
| non examinées, requête `non_prise_en_charge` | 11 432 | 11 067 |
| non examinées, requête `invalide` | 304 | 585 |

Précision sur les verdicts manuels du diagnostic (un seul juge, non revus), R/(R+N) parmi les lignes perdues : 48/52 (Stanza), 37/39 (UDPipe), comme en
v0.3. Les lignes perdues sans verdict n'ont pas été jugées.

## 14. Les mots de genre : seuls ils sont des prédicats sur l'œuvre (31/12)

La règle C3 (§ 2) disait déjà que seuls les mots de `genre/1` et `genre_mode/1` deviennent `genre(W)` ; le compilateur n'en appliquait que la
raison, et écrivait chaque mot plein en `genre(W)`, en disjonction (une huile sur toile appuyait « symbolic representations of painting »).
`genre(W)` dit ce qu'**est** l'œuvre ; le sujet du genre (« portraits of musicians ») dit ce qu'elle **montre**, et une requête de genre n'a pas
d'atome pour cela : le mot du sujet est perdu, et la requête le dit (C3, FCR). Le noyau ne change pas.

- **G1.** Une unité de la définition donne `genre(W)` à la suffisante si elle est `genre(W)`, ou `mot(W)` avec W dans `genre/1` ou `genre_mode/1`, ou
  un composé dont la tête est dans `genre/1` : le dernier mot en anglais, coupé aux blancs et au trait d'union (« symbolic representation »,
  « self-portrait ») ; le premier en français, coupé aux blancs seuls (« vue panoramique » ; la tête d'un mot à trait d'union n'y est pas d'un côté
  fixe). Une tête de deux mots (« nature morte fleurie ») n'est pas reconnue : abstention.
- **G2.** Aucun mot de genre : suffisante et nécessaire `aucune`, `non_prise_en_charge`, raison `genre_sans_mot_de_genre`. Ni `invalide` ni un échec.
- **G3.** La nécessaire reste l'ancienne disjonction de tous les mots, plus faible, quand une suffisante existe : la restreindre pourrait créer des
  réfutations.
- **G4.** La raison C3 garde son critère (sans les composés) : aucune ligne ne gagne `compilee`.
- **G5** (option `--coordination-classes`). Une alternative d'un terme exigé n'est dicible que si **tous** ses mots sont de genre (sans quoi la
  conjonction des seuls mots de genre n'impliquerait plus l'ancienne ; les noms propres ne sont pas des mots). Un terme sans alternative dicible,
  ou sans lecture, rend sa conjonction indicible : sans juxtaposition, G2 ; dans une juxtaposition, la conjonction disparaît de la disjonction (raison
  `coordination_incomplete`), et G2 s'il ne reste rien. Les segments juxtaposés hors des coordinations suivent la même règle. Un terme exigé n'est
  jamais abandonné seul.

Limites :
- le sujet du genre n'est pas représenté ;
- `genre(represent)` ou `genre(representation)` seuls sont très généraux ;
- **`25H` (en et fr) passe de `compilee` à `partielle` : c'est une perte réelle.** Son libellé (« landscapes ») est fidèle, mais `25K` (« landscapes in
  non-temperate zone »), dont le sujet est perdu, a désormais la même suffisante, et C8 marque les deux sœurs (`collision_de_soeurs`). Le critère C-3
  de la spécification n'est pas tenu pour cette notation ; C8 n'est pas du lot. Accepté parce que le changement ne fait que retirer ;
- avec l'option, quand le mot de genre est distribué depuis le contexte (« representation of the Trinity: hand, cross and dove »), aucune alternative
  n'est dicible et la ligne n'est pas prise en charge (`11B22`, `11B23`, `73C74`, `73C75` en) ;
- avec l'option, une ligne dont l'autre langue n'a plus de suffisante ne porte plus `divergence_des_langues` (C9 compare deux suffisantes) : son
  statut reste `partielle`.

Mesure : `docs/mesures/GENRE_OEUVRE_3112.md`.

## 15. Deux noms dits identiques ne sont pas dits distincts (DIS, 01/01)

`distinctions/2` posait `distincts(X, Y)` entre tout couple de noms propres différents d'une alternative (C2.3). Quand la construction du libellé dit
les deux noms d'un même individu (« God the Father », « John the Baptist », apposition), la même alternative porte aussi `meme(X, Y)` : la
conjonction était insatisfiable, et aucun texte ne pouvait donner le code. La distinction de deux noms est une **présomption** ; l'identité dite par
le libellé est un **fait** du libellé, qui la lève et n'est jamais levé par elle.

Ce qui suit est la **v0.1**, dont la lecture à l'aveugle (D-3) a échoué ; la règle en vigueur est la v0.2, à la fin de la section.

- **Règle DIS (v0.1).** `distincts(X, Y)` n'est pas posé quand X et Y sont dans la même classe de la fermeture réflexive, symétrique et transitive des
  `meme` de la même alternative. Tous les autres `distincts` restent, y compris entre un nom hors de la classe et chacun de ses membres. `meme` ne
  change pas.
- **Où.** À la pose (`distinctions/2`, sur les conditions d'une lecture, qui portent déjà ses `meme`), et là où la distribution d'un dépendant réunit
  les atomes de deux lectures (`sans_distinctions_dites/2`, avec l'option de la coordination des classes). L'héritage des noms ne pose ni `meme` ni
  `distincts` ; le renommage des variables d'un terme les renomme ensemble.
- **Effet.** La suffisante perd un conjoint et devient plus faible : des codes peuvent être gagnés sur ces seules lignes. Le statut, les raisons et
  la nécessaire ne changent pas. Aucun consommateur de `distincts` (vérificateur, satisfaction, inclusion, signature) ne change.

Limite : l'analyseur peut lire une énumération (« Peter, Paul ») comme une apposition ; la requête exige alors que deux individus différents soient le
même. Elle reste presque insatisfiable par les textes : l'erreur d'identité n'est pas aggravée, elle se mesure (D-3 de la spécification).

Mesure : `docs/mesures/DISTINCTION_0101.md`.

### 15.1 v0.1 : D-3 non tenu

La v0.1 tenait tout `meme` pour un fait du libellé. La lecture à l'aveugle de 73 cas a donné 11 `compilee` vraies sur 13 (fausses : `71X2` en,
`11D3371` fr) et, sur 60 `partielle`, 27 vraies, 27 fausses, 6 indécidables. Une apposition de l'analyseur est souvent un mauvais rattachement, un
titre ou une énumération. La v0.1 n'est pas intégrée.

### 15.2 v0.2 : l'identité dite par la forme

La présomption `distincts` n'est levée que si l'identité est **dite par la forme**, lue sur les mots et l'arbre de la lecture, sans liste de mots
(`identites_dites/3`). Un `meme` entre deux noms N1 puis N2 est **établi** si :

- **(a) épithète** : N1 et N2 contigus, avec au plus un déterminant défini de N2 entre eux (« John the Baptist », « Dieu le Père ») ;
- **(b) apposition à virgule** : N1, virgule (guillemets ignorés), déterminant défini de N2, des modifieurs de N2 admis, N2 ; N1 n'est le complément
  d'aucun nom ou verbe placé avant lui par une préposition (trait `case` d'un `ADP`, le premier conjoint comptant pour une coordination).

Un « déterminant défini » est un `DET` au trait `Definite=Def`. La fermeture (`lever_etablies/4`) ne se fait que sur les `meme` établis : la
forme sans `meme` ne lève rien, et un `meme` qui passe par un référent sans nom n'établit rien. Tout autre `meme` entre deux noms propres garde `distincts` et donne la raison `identite_non_etablie(N1, N2)`
(les noms, dans l'ordre du texte ; après l'héritage, la variante écrite dans le libellé), posée en **dernier**, après toutes les corrections
d'ensemble (`corriger_identites/2` ; `compiler/3`) : une compilation qui serait `compilee` devient `partielle`, une autre reçoit la raison en plus.
Aucune raison antérieure n'est perdue. La définition d'une notation n'est pas touchée (`compiler_sans_identites/3`). L'état du texte est celui de
la lecture qui pose `distincts` (les aspects sont lus sur leur propre texte) ; sans analyse, rien n'est établi.

**Amalgames** (`amalgame/2`, décision du 02/01). « du », « des », « au », « aux » sont les amalgames de la préposition et de l'article : une classe
fermée de la grammaire française, non une liste de cas. Un `DET` de ces formes vaut une préposition suivie d'un article : (1) il compte comme `case`
pour le nom qu'il détermine (la condition de (b) sur le complément voit « le devant du Tabernacle, le Hékal ») ; (2) il n'est jamais un déterminant
défini, ni pour (a) ni pour (b) (« le voeu de Jephté au Seigneur » n'établit rien). L'analyseur ne le dit pas toujours (Stanza étiquette « du » en
`DET`, sans préposition). En anglais, rien. La langue est celle de la lecture en cours ; non posée, la règle lève une erreur.

Identités vraies laissées non établies : `94L3291` fr (« d'Hippolyte, l'Amazone » : le premier nom est complément), les synonymes entre
guillemets.

Mesure : `docs/mesures/DISTINCTION_0101.md`.
