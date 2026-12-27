# Ce que le texte figure et ce qu'il ne fait que mentionner (spécification 1.7, 26/12)

**Pour qui.** La propriétaire, l'implémenteur et le testeur du lecteur des textes. **Statut.** Spécification d'un
principe de lecture, rattachée à `docs/PRINCIPES_INTERPRETATION.md` (1.2). Elle ne touche ni le noyau ni le langage
des requêtes, ni la lecture des libellés. **Origine.** 26 des 160 codes faux de l'étape 0 viennent de la lecture du
texte (`docs/mesures/CAUSES_FAUX_ETAPE0_2512.md`, causes T1 et T2) ; la seule cause T2, une mention prise pour une
figuration, pèse environ 11 % des erreurs pondérées. Les cas sont dans `/mnt/project-files/causes_2512/cas_lecture.md`
(usage interne : aucun de leurs textes n'est recopié ici ni dans les tests).

## 1. Le principe

Une description d'œuvre parle de deux choses : **l'œuvre** (son support, sa technique, son état, son cadrage, les
textes qui l'accompagnent) et **la scène** qu'elle représente. Un mot du texte ne peut appuyer un code de contenu que
si le texte **affirme figuré** ce qu'il désigne : le référent appartient à la scène, il est affirmé (ni nié, ni
seulement possible, ni caché), et il l'est pour lui-même, non comme simple qualification d'un autre nom.

Le statut d'un référent est l'un de cinq :

| Statut | Ce que le texte fait | Exemple inventé | Qualificatifs (`docs/ASSERTIONS.md`) |
| --- | --- | --- | --- |
| **figuré** | il pose le référent dans la scène | « a monk holds a lamp » : le moine, la lampe | `portee represente`, `modalite affirme` (inchangé) |
| **œuvre** | il désigne l'œuvre ou une partie de l'œuvre | « a woodcut shows a ship » : la gravure | `portee non_ancre` quand une règle ci-dessous le reconnaît (1.5) ; `portee oeuvre` seulement là où le lecteur de base l'a déjà posée |
| **mentionné** | il rapporte le contenu d'un texte ou d'une parole | « a caption mentions the donor » | `portee source` |
| **nié ou caché** | il dit le référent absent, effacé, caché, hors du champ, ou ne dit pas lequel | « the key is hidden in her sleeve » | `polarite neg` pour une négation grammaticale (inchangé), sinon `modalite non_affirme` |
| **supposé** | il le nomme pour qualifier un autre nom, sans le poser | « the abbot's chair stands empty » : l'abbé | `modalite non_affirme` |

Aucun terme nouveau : les cinq statuts s'écrivent avec les qualificatifs existants. Un référent `non_affirme` ou de
portée `source` n'appuie aucun code établi. La 1.5 ajoutait qu'il « reste disponible pour les candidats »
(`docs/ASSERTIONS.md`, « Prémisse admissible »), comme forme de la règle « dans le doute, proposer sans certifier ». **Ce
n'est pas le cas en sortie** (revue du 26/12) : `qualifie/5` exige `affirme` et une portée `represente` ou `oeuvre`, et
le code disparaît au lieu d'être proposé. Les règles retirent donc la proposition avec la certification. Rendre ces
référents disponibles aux propositions est une **condition de l'activation**, au même titre qu'I-REFUTATION (§ 1).

**Le sens de la prudence (1.5).** Chaque règle ci-dessous retire un appui, elle n'en crée jamais, ni de contenu ni
d'œuvre. Le noyau ne fonde un appui que sur une assertion `modalite affirme` de portée `represente` (atomes de contenu)
ou `oeuvre` (atome `genre`, `oedipamaas/socle/satisfaction.pl`, `appui_core`), positive ou niée. Les règles n'ont donc
droit qu'à trois réécritures : `portee represente` devient `source` ou `non_ancre`, et `modalite affirme` devient
`non_affirme`. Elles n'écrivent jamais `represente` ni `oeuvre`, et ne touchent ni la polarité ni l'énonciateur. Elles ne réécrivent
pas non plus une assertion de `polarite neg` : un appui négatif fonde une réfutation, et le retirer pourrait lever une
contradiction, donc faire apparaître un code (relevé par l'implémenteur, 26/12). Avec ces seules réécritures, l'ensemble
des appuis positifs après une règle est inclus dans celui d'avant, et celui des appuis négatifs aussi : c'est
l'invariant **I-RETRAIT**, vérifié par un test de propriété (§ 4). Un appui négatif peut disparaître sans que son
assertion soit réécrite, quand son porteur perd sa présence (le noyau exige un porteur présent, `satisfaction.pl`,
`present/2` : « a caption mentions that the hound, a dog that barks, does not bark » perd ensemble l'appui positif et l'appui négatif de
l'aboiement). Il en découle qu'aucun code ne gagne un appui positif qu'il n'avait pas.

**Ce que l'inclusion des appuis ne garantit pas (1.6, revue du 26/12).** Un code peut pourtant se renforcer. Certaines
contraintes du noyau sont réfutées par la présence **positive** d'un concurrent (`satisfaction.pl`, contraintes de
nombre et `meme/2`) : retirer ce concurrent, réécriture permise, lève la réfutation sans qu'aucune assertion niée soit
en cause. Exemple exécuté par la revue, avec F4 et l'option de sûreté `nombres` : « Three monks, two illegible monks »
fait passer `nombre(x,3)` de contradictoire à établi, et `nombre(x,2)` à réfuté. Un appui négatif disparu avec son
porteur a le même effet. La phrase de la 1.5, qui ne voyait que ce second chemin, était donc incomplète, et
l'affirmation « jamais gagner un code faux » ne vaut qu'en l'absence de ces contraintes. La garantie complète demande
une seconde propriété, **I-REFUTATION** : toute réfutation de la lecture de base reste une réfutation après les règles
(les réfutations sont calculées sur le graphe d'avant les règles, ou sur la réunion des deux). Les appuis ne font alors
que diminuer et les réfutations que croître. **Cela ne suffit pas encore** (contre-vérification du 26/12) : une hypothèse
de doute, comme `negation_autre_designation(meme)`, naît aussi de la présence positive d'un second nom. Si une règle
retire ce nom (`portee source`), le doute disparaît, et le code passe de `etablie_sous_hypotheses` à `etablie`, donc de
`conditionnel` à `etabli`. La propriété s'étend donc aux **hypothèses de doute** : elles sont calculées aussi sur le
graphe d'avant les règles, et celles d'avant restent. C'est seulement sous cette forme complète
qu'aucun statut ne se renforce. Cette propriété touche le calcul du noyau :
elle n'est pas mise en œuvre, et elle est une **condition de l'activation** de l'option. En attendant, la mesure compte
toute transition qui renforce un code (vers `etabli` ou `conditionnel` depuis un autre statut, ou depuis `refute` ou
`contradictoire`), et chacune est examinée une à une (§ 5). Sur les 1 044 notices de la vérification du 26/12, sans
l'option `nombres`, il n'y en a aucune. Ce qu'une règle reconnaît comme relevant de l'œuvre (F1, F3)
perd seulement `represente` et passe à `non_ancre` (« le texte ne rattache pas l'énoncé à l'image », `docs/ASSERTIONS.md`) ;
la trace garde le motif `oeuvre`. Seul le lecteur de base pose `portee oeuvre`.

Pourquoi (mesure du 26/12, `docs/mesures/FIGURATION_2512.md`) : en 1.4, F3 donnait `portee oeuvre` aux compléments
d'une tête de l'œuvre (« Dessin à l'encre et crayon de couleur sur papier » : la couleur ; l'encre et le papier sont
déjà de l'œuvre par le lecteur de base). L'atome `genre(T)` les acceptait alors comme genres de l'œuvre : 945 codes sont apparus sur 1 043 notices. F1 avait le même effet
(217 codes sur T-c5).

Sous I-RETRAIT et I-REFUTATION, une règle fausse fait donc perdre un code juste (du rappel), jamais gagner un code faux. C'est pourquoi une classe
lexicale qui ne sert qu'à **retirer** un appui peut reposer sur une seule ressource, alors qu'une exclusion de lecture en
demande deux (`docs/PRINCIPES_INTERPRETATION.md`, § 3.3) : l'erreur possible n'est pas du même côté. Le coût en codes
justes perdus est mesuré (§ 5).

## 2. Les cinq règles

Chaque règle dit ce que la grammaire décide (moteur) et ce que la ressource apporte (§ 3). Une règle s'applique à
l'entité et à ses assertions de nom et de propriété ; les événements et les relations dont elle est un argument
gardent leurs propres qualificatifs, sauf mention contraire.

**Ordre et quantificateurs (1.1).** F1 prime sur F2. Une attestation positive l'emporte sur une règle de retrait :
**il suffit d'un sens** de la tête qui atteste une partie, une représentation ou un contenant (F3, F5) pour que le
complément reste figuré, comme une lecture survit dès qu'un sens l'admet (`docs/PRINCIPES_INTERPRETATION.md`, § 3.4).
Les règles de retrait par la classe d'un mot demandent au contraire que la classe vaille pour **tous** les sens du
mot dans sa catégorie, ou pour le sens retenu quand la sélection en a retenu un : c'est déjà la règle des verbes de
communication (F3), et elle vaut aussi pour `non_visible` (F4) et `texte` (« gnaw » a un sens d'usure, « essuyer » un
sens d'effacement, « partir » un sens de disparition : aucun ne retire rien). Une attestation positive d'un seul sens
l'emporte toujours : « the hand of the
saint » garde le saint, car « hand » a un sens de partie du corps, même s'il a aussi un sens d'écriture.

### F1. L'œuvre comme sujet d'une représentation

Le sujet d'un prédicat de représentation (`representer` au § 3 : « show », « depict », « montrer », « représenter »),
quand ce sujet a un sens de la classe `support_ou_representation` et n'est pas une personne nommée, désigne l'œuvre :
statut **œuvre**, écrit `portee non_ancre` (§ 1, 1.5). Les objets du prédicat restent **figurés** (c'est le pont existant). La règle vaut pour un sujet
défini ou indéfini : « A woodcut shows a ship » parle de l'œuvre, non d'une gravure posée dans la scène.

Ce que la grammaire décide : la fonction de sujet. Ce que la ressource apporte : le prédicat de représentation et la
classe du nom. Si le nom a aussi des sens hors de la classe (« view », « coupe »), la règle s'applique quand même : un
sujet de représentation est l'œuvre ou une représentation dans la scène, et dans les deux cas ce n'est pas la chose
qu'il représente qui est figurée par ce mot.

### F2. L'œuvre désignée par un défini sans antécédent

Un groupe nominal défini sans complément de nom qui l'ancre dans la scène (« le bord de l'eau » est ancré par
« l'eau » et n'est pas un pont vers l'œuvre ; « the lower edge of the panel » l'est par un nom de l'œuvre) (déterminant défini, démonstratif, ou possessif de troisième personne qui marque le non-humain, « its » ; les possessifs français « son », « sa », « ses » ne marquent pas l'humain et n'en font pas partie : « sur ses épaules » reste figuré) dont la tête a un sens de la classe
`support_ou_representation` ou `partie_de_l_oeuvre`, et qui n'a pas d'antécédent figuré dans le texte (aucune mention
antérieure de même lemme posée comme figurée), renvoie à l'œuvre par pont référentiel (Clark 1975) : « the frame cuts
off », « outside the picture », « la marge ». Ce n'est pas certain (un tableau peut être figuré dans la scène, puis
repris) : statut **nié ou caché**, c'est-à-dire `modalite non_affirme`, jamais `oeuvre` d'office. Un groupe indéfini
qui n'est pas sujet de représentation reste figuré (« a painting hangs on the wall »).

### F3. Les compléments d'un nom de l'œuvre ou d'un nom de texte

- Les compléments de nom (`nmod`, `nmod:poss`, `compound`, et leurs conjoints) d'une tête de statut **œuvre**, ou de
  statut F2, partagent son statut : « the lower edge of the panel », « une planche d'un manuel ». Le statut **œuvre** s'écrit
  alors `portee non_ancre` (§ 1, 1.5), que la tête le tienne du lecteur de base ou de F1 ; un complément déjà de
  portée autre que `represente` ne change pas.
- Les compléments et modifieurs nominaux (`compound`, `amod` nominalisé, et `nmod` introduit par « of », « about »,
  « de », jamais par une préposition de lieu : « une étiquette sur une bouteille » laisse la bouteille figurée) d'une tête de la classe `texte` (une
  note, une légende, un titre, une étiquette, un manuel) disent son **contenu** : statut **mentionné** (« a weather
  note », « un manuel de chasse » : ni le temps ni la chasse ne sont figurés). Le nom de texte lui-même reste figuré ou
  de l'œuvre selon F1 et F2.
- L'objet direct et la complétive (`obj`, `ccomp`, `obl` introduit par « about », « de » de sujet) d'un verbe dont
  **tous** les sens sont de la classe `communiquer` sont **mentionnés** (« a scroll mentions a battle »), ainsi que les
  événements et relations de la complétive. Un verbe qui a aussi des sens hors de la classe (« write », « name »,
  « hold », « show ») ne change rien (« a man writes a letter » : la lettre est figurée). Le sujet et le destinataire
  ne changent pas (dans une Annonciation, l'ange et Marie sont figurés). Un prédicat de la classe `representer` n'est
  jamais traité comme verbe de communication : ses objets restent figurés.

Exception de la représentation : le complément d'un nom de représentation **figurée ou de l'œuvre** qui en dit le
sujet (« a view of a harbour », « un portrait de femme ») est figuré, car ce que montre une image est ce qu'elle
représente. Cette exception ne s'applique pas aux noms de la classe `texte`.

### F4. La non-visibilité et la question ouverte

- **Prédicats de non-visibilité.** Le thème d'un prédicat de la classe `non_visible` (caché, effacé, perdu, usé,
  arraché : « hidden », « worn away », « lost », « illegible », « illisible », « effacé »), qu'il soit
  sujet d'un attribut ou d'un passif, objet d'un verbe actif (« she hides a coin »), ou nom modifié par le participe,
  est `non_affirme`. Le sujet d'un intransitif fini n'en est pas (« partir », « manquer » ont des sens de disparition
  dans WOLF et ne disent pas l'invisibilité), et « lose » ne compte que par l'adjectif « lost » (« he loses a battle »
  montre la bataille). « Couvert » n'en est pas : « covered with flowers » montre
  les fleurs. Un
  objet caché peut être présent dans l'œuvre, mais le texte ne dit pas qu'on le voit.
- **Question ouverte et relative libre.** Ce qui est dans la portée (entités, événements et relations) d'une interrogative indirecte, d'une relative libre
  ou d'une subordonnée de doute (marquées par les classes fermées « whether », « which », « whatever », « if » de
  question, « si », « lequel », « quel », « quoi que ») est `non_affirme` : « no clue which saint it is ».
- **Ce qui ne change pas.** La négation grammaticale (déterminant, adverbe, « sans », « without ») reste celle du
  lecteur, `polarite neg` ; F4 n'ajoute rien à « invisible », déjà nié. Les adjectifs d'absence aujourd'hui écrits dans le moteur (`negation_adj/1`) sont des mots
  pleins : leur passage dans la ressource est à faire dans une version ultérieure (§ 6).

### F5. Le complément de nom qui qualifie

Un **nom** (catégorie `NOUN` ou `PROPN`, jamais un pronom ni un numéral : « one of the apostles » pose les apôtres) en
position de complément d'un **nom** (`nmod:poss`, génitif « 's », `nmod` introduit par « of » ou « de ») n'est pas posé
par cette position, s'il est encore `represente` et `affirme` (F5 ne s'ajoute pas à un statut déjà posé par F1 à F4) : il est **supposé**, `non_affirme`, sauf si l'une des attestations positives suivantes vaut
pour un sens de la tête (il suffit d'un sens, `docs/PRINCIPES_INTERPRETATION.md`, § 3.4) :

- **partie :** la tête est une partie du complément (méronymie de partie de WordNet, ou nom de partie du corps,
  fichier `noun.body`) : « the lady's face » pose la dame ;
- **représentation :** l'exception de F3 ;
- **événement :** la tête est un nom d'action ou d'événement (fichiers `noun.act` ou `noun.event`, ou lien
  dérivationnel `der/4` vers un verbe) : son complément en est un argument, donc un participant (« the baptism of
  Christ », « l'adoration des bergers » posent le Christ et les bergers ; `docs/PRINCIPES_INTERPRETATION.md`, § 4.1,
  nominalisation) ;
- **contenant, collection, quantité :** la tête a un sens de la classe `contenant_ou_collection` (« a basket of
  apples », « a group of monks », « un bouquet de fleurs ») ;
- **coréférence :** le complément est coréférent (`coref`, ou même nom propre, ou même lemme de tête, titre compris :
  « the chair of saint Jerome … the saint sings ») d'une entité figurée par ailleurs dans le texte.

Sans aucune de ces attestations (« the abbot's chair », « la sœur de X », « une salve d'honneur », « une rage de
dents »), le complément est supposé. Ce n'est pas une exclusion : la dame d'un « face of the lady » non attesté reste
une candidate ; elle n'appuie pas un code établi.

## 3. Ce qui va dans la ressource

Les classes sont des **faits lexicaux**, dans une ressource nouvelle `oedipamaas/k/figuration_lexique.pl`, jamais dans
le moteur. Chaque classe est définie par des **synsets racines de WordNet 3.0**, déclarés un à un avec leur glose et
leur raison, et fermée par hyponymie (`hyp/2`) pour les classes de noms. **Les classes de verbes et d'adjectifs qui retirent
(`non_visible`, `communiquer`) ne sont pas fermées par troponymie** : la troponymie de « disappear » contient « die » et
« go », qui ne disent rien de la visibilité ; seuls les synsets déclarés en font partie, sans les satellites des adjectifs (`sim/2` relie « illegible » à « dirty »
et « invisible » à « infrared », « lost » à « stray ») ; le français
passe par les sens WOLF des mots, comme le reste du lexique. Provenance : `[wordnet, declaration(figuration_1_0)]`.

| Classe | Racines (à vérifier sur la glose par l'implémenteur, et consignées) |
| --- | --- |
| `support_ou_representation` | representation (104076846, « a creation that is a visual or tangible rendering »), graphic art (103453809), la sculpture et la statue, le retable, la feuille de papier (106255777), l'œuvre d'art (« work of art »), la tapisserie, le panneau peint, le cadre de tableau |
| `partie_de_l_oeuvre` | la marge, le bord, le coin, le premier plan et le fond (sens de plan d'une image), le recto et le verso |
| `texte` | written communication (106349220), written record (106502378), la publication (sens du livre et du manuel), le titre, l'étiquette |
| `representer` | les sens de « represent », « depict », « portray », « show » qui ont pour objet ce qui est représenté |
| `communiquer` | les verbes du fichier `verb.communication` |
| `non_visible` | « hide » et « conceal » (verbes), « disappear », « erase » et « efface », « wear away », les adjectifs « invisible », « hidden », « illegible », « lost » (« cut off » n'a pas de synset de ce sens et n'est pas couvert), sans leurs satellites |
| `contenant_ou_collection` | container, collection (« group » de membres), quantity et measure, bunch |

Les racines sont une **déclaration** : elles nomment des sens, non des formes, et la liste est courte et motivée. Toute
racine ajoutée après la mesure (§ 5) demande une nouvelle mesure sur des textes neufs. Le moteur ne lit que les
prédicats de la ressource (`classe_figuration(Classe, Synset)`), jamais un mot.

## 4. Mise en œuvre

- **Option déclarée** `figuration(Regles)`, `Regles` une liste parmi `[f1, f2, f3, f4, f5]`, passée seulement par le
  chemin du noyau (`oedipamaas.pl`, comme `ancrage(_)` et `recit_rapporte(true)`), inscrite dans les versions de la
  sortie. **Désactivée par défaut** : sans l'option, la sortie est identique octet pour octet, et les références de la
  CI ne changent pas. Aucune variable d'environnement.
- **Un module** `oedipamaas/socle/figuration.pl` calcule, sur les jetons et les entités de la lecture, le statut de
  chaque entité, puis réécrit ses qualificatifs (`portee`, `modalite`) après les portées et l'ancrage existants. Une
  portée déjà autre que `represente` (`oeuvre`, `source`, `non_ancre`, `autre_oeuvre`, `histoire`) n'est jamais
  ramenée à `represente`, et une modalité déjà autre qu'`affirme` est conservée.
- **Le chemin historique** (`interpreter/5` et `/6`, compilateurs des libellés) ne change pas.
- **Coût.** La fermeture des classes est calculée une fois par session (table ou mémo), et le temps de lecture d'un
  texte de 1 500 jetons avec l'option reste du même ordre que sans (au plus le double).
- **Diagnostic.** Chaque requalification écrit un fait de trace `figuration(E, Regle, StatutAvant, StatutApres)`,
  hors des assertions, lisible par la commande en mode diagnostic.
- **I-RETRAIT (1.5).** Un test de propriété, sur des lectures produites par le lecteur de base (phrases inventées) et
  sur des graphes engendrés, vérifie pour chaque assertion qu'on passe de (`portee`, `modalite`) avant à après par les
  seules réécritures permises (§ 1), qu'aucune assertion niée n'est réécrite, et que les ensembles d'appuis positifs et
  négatifs que le noyau peut tirer de la lecture (contenu et `genre`) après les règles sont inclus dans ceux d'avant. Un cas de non-régression : « Gravure à
  l'eau-forte et aquarelle sur vélin ; vue d'un port » ne donne, avec l'option, aucun appui de `genre` que la lecture
  sans option ne donne pas.
- **Tests** écrits d'après cette spécification, par un autre agent que l'implémenteur, sur des phrases inventées et des
  analyses faites à la main (comme `tests/plunit/test_surete_lecteur.pl`), chacun avec un contre-exemple qui ne doit
  pas changer (« a painting hangs on the wall », « a basket of apples », « the lady's face », « the angel speaks to
  Mary », « a man writes a letter »).

## 5. La mesure et son critère (fixés avant toute mesure)

**Textes.** Les 400 textes de T-c5 (banc de développement de l'étape 0), **moins** tout document dont un code figure
parmi les 160 fiches de l'analyse des causes : ces documents ont servi au diagnostic. Les jugements sont ceux de la
mesure E11 joints par l'étape 0, avec leurs poids. Aucun texte du jeu de qualification ni du jeu scellé.

**Procédure.** Une exécution de la commande sur `main` à jour sans l'option (référence), puis une avec
`figuration([f1, f2, f3, f4, f5])`, mêmes base, K, délai et parallélisme. Pour mesurer chaque règle seule, on peut
simuler : on relit les textes avec une seule règle et on retire, des codes de la référence, ceux dont aucune preuve ne
garde tous ses appuis admissibles ; la simulation est validée si elle retrouve exactement l'exécution complète à
toutes les règles. Un code « retiré » est un code de la référence qui avait une preuve acceptée et qui, avec l'option,
n'est plus rendu ou n'a plus aucune preuve acceptée (la sortie ne connaît pas de statut « candidat » ; les codes sans
preuve acceptée ne comptent ni dans la référence ni dans `R`). Les poids sont ceux d'E11 partout (C1 et C2) ; les
jugements « indécidable » sont hors de `T`, de `E` et du compte de C3 ; un code hors des quatre cases compte dans `R`
et dans le compte des justes perdus, mais pas dans `E`.

**Critère d'acceptation d'une règle** (et de l'ensemble), sur les codes jugés des textes retenus :

- **C1 (les retraits sont surtout des faux).** Soit `R` les codes jugés retirés, `T` le nombre pondéré de justes dans
  `R`, et `E` le nombre pondéré de justes attendu si ces codes avaient la précision de leur case et de leur langue dans
  la référence (les quatre cases de l'étape 0). Il faut `T ≤ 0,5 × E`.
- **C2 (les pertes sont faibles).** Dans la meilleure case (définition compilée, mot égal), les justes retirés ne
  dépassent pas 5 % des justes jugés de la case, dans chaque langue.
- **C3 (assez de cas).** `R` contient au moins 20 codes jugés. Sinon la règle est déclarée **non concluante** : elle
  reste désactivée, et le seuil n'est pas abaissé.
- **C4 (sûreté).** Sans l'option, les sorties de la CI sont inchangées ; tous les tests passent.
- **C5 (codes ajoutés).** Les codes rendus avec l'option et absents de la référence (appuis d'œuvre, § 1) sont comptés
  et listés. S'il y en a plus de 10 sans jugement, la règle n'est pas qualifiée avant leur jugement.

On publie pour chaque règle : `|R|`, `T`, `E`, les justes perdus avec leur texte en interne, le nombre de codes non
jugés retirés, et le temps de lecture ajouté. Une règle qui passe C1 à C4 est **qualifiée pour activation** ;
l'activer par défaut est une PR distincte, avec la mise à jour des références selon leur procédure. Une règle qui
échoue reste désactivée et son résultat est gardé.

## 6. Ce qui reste hors d'atteinte

- La bonne analyse absente : si l'analyseur rattache mal « of the panel », F3 ne le voit pas.
- Un pont que la classe ne couvre pas (« the composition is cut… » avec un nom hors des racines) : rien ne change, le
  code faux reste.
- Les compléments de nom d'une scène réelle (« the abbot's crozier » sans autre mention de l'abbé) : F5 retire
  l'appui de l'abbé, c'est une perte assumée et mesurée par C2. « St Peter's keys » garde Pierre, car « key » a un sens
  de mesure dans WordNet : l'attestation positive l'emporte (§ 2).
- Les adjectifs d'absence et les verbes de présence du lecteur actuel (`negation_adj/1`, `presence/1`) sont des listes
  de mots pleins dans le moteur ; F4 déplace les premiers dans la ressource. Les seconds relèvent de `representer`,
  mais leur déplacement n'est pas dans cette version.

## Historique

- 1.7 (26/12, contre-vérification de la PR #139, avant la qualification) : I-REFUTATION couvre aussi les hypothèses de
  doute nées d'une présence positive (`negation_autre_designation`). La transition `conditionnel` vers `etabli` est déjà
  comptée par C6.
- 1.6 (26/12, après la revue indépendante de la PR #139, avant la qualification) : la levée d'une réfutation par le
  retrait d'un concurrent positif est reconnue ; propriété I-REFUTATION et disponibilité des référents retirés pour les
  propositions posées comme conditions de l'activation ; la mesure compte toute transition qui renforce un code.
- 1.5 (26/12, après la mesure sur la campagne B) : I-RETRAIT. Les règles n'écrivent plus `portee oeuvre` ;
  le statut œuvre que reconnaissent F1 et F3 s'écrit `portee non_ancre`. Les assertions niées ne sont jamais réécrites ; appuis
  positifs et négatifs inclus dans ceux d'avant ; transitions depuis `contradictoire` comptées.
  Test de propriété. Raison : 945 codes de genre apparus avec F3.
- 1.4 (25/12, avant toute mesure, après la revue du code) : retrait seulement si la classe vaut pour tous les sens ;
  F2 sans les définis ancrés par un complément ; F5 limité aux noms, sans cumul, avec l'attestation d'événement
  (nominalisations) et la coréférence par le titre ; racines de sculpture et de retable ; coût ; définition du retrait
  et des poids dans la mesure.
- 1.3 (25/12, avant toute mesure) : adjectifs de non-visibilité sans leurs satellites. « lost » ne compte que comme
  adjectif analysé tel (« the ring is lost », analysé en passif de « lose », reste figuré : perte de couverture assumée).
- 1.2 (25/12, avant toute mesure) : possessifs français hors de F2 ; F4 sans l'intransitif fini ni le verbe « lose » ;
  « coupé par le cadre » retiré des exemples (non couvert).
- 1.1 (25/12) : ambiguïtés relevées par l'implémenteur et le testeur tranchées avant toute mesure : ordre F1 avant F2 ;
  quantificateurs (§ 2) ; F3 sans effet pour les verbes à sens mêlés et limité aux compléments de contenu ; F4 étendu
  à l'objet actif et à l'intransitif, sans « couvert » ; classes de retrait non fermées par troponymie ; racine graphic
  art ; C5 pour les appuis d'œuvre.

## Références

- Clark, H. H. (1975). Bridging. *Theoretical Issues in Natural Language Processing*.
- `docs/ASSERTIONS.md` (qualificatifs, prémisse admissible) ; `docs/PRINCIPES_INTERPRETATION.md` (couches, § 3.3 et
  3.4) ; `docs/mesures/CAUSES_FAUX_ETAPE0_2512.md` (causes T1 et T2).
