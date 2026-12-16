# Avenant à SPEC_F5A, palier P1 (après la revue Opus et les tests indépendants)

Ce fichier amende SPEC_F5A § 3.3, § 3.5 et § 4. Il se lit seul : chaque point donne la règle, la portée, la note et des cas témoins
dont la valeur attendue est dérivée à la main (chaque témoin est ensuite rejoué sur le code : ils concordent tous, y compris
l'idempotence). Tout avenant ne fait qu'affaiblir Q_n ou la préserver : N₀ ⇒ N reste vraie sur toute ligne modifiée.

**Conventions des témoins.** Une lecture est la suite des mots d'une proposition, numérotés à partir de 1, avec leur UPOS ; la variable
d'un atome est `v(e_1_T)` (mot T de la phrase 1). Les atomes de N₀ sont donnés dans l'ordre de N₀ ; N garde cet ordre. Retrait : un
atome passe à ⊤ si TOUTE sa provenance est dans la région ; `et` ôte ses ⊤ (vide : ⊤ ; un seul élément : cet élément) ; `ou` qui contient
⊤ devient ⊤ ; racine ⊤ : `aucune` + note `necessaire_vide`. Un « ou » introduit par une alternative se place à la position du premier
atome concerné de N₀.

**Résumé des changements de comportement par rapport à SPEC_F5A.** (1) Les listes « A, B or C » et « A, B and/or other C » ont pour
région toute la liste (note `alternative_de_liste`) ; (2) deux mots de même catégorie non nominale sont des conjoints d'un mot ;
(3) l'alternance de nombre ou de déterminant d'une alternative libre est sans effet ; (4) le groupe prépositionnel après b est lu
(`ou([a, et([b, x])])`) ; (5) la règle est reprise jusqu'à stabilité ; (6) le garde d'affaiblissement est dans le code ; (7) le
palier est validé et entre dans l'empreinte de l'index.

## D2. Le palier : valeur validée, empreinte

- `OEDIPAMAAS_NECESSAIRE_PALIERS` : absente = `p1` ; vide = règle désactivée ; `p1`. Toute autre valeur (`P1`, `p2`, `p1;p2`, `xyz`) :
  erreur `domain_error(necessaire_paliers, Valeur)` (`empreinte_code:paliers_de_l_environnement/1`), imprimée au chargement de
  `necessaire_separee.pl` et relevée à chaque appel de `paliers_actifs/1` : jamais une règle coupée en silence. Les valeurs admises
  seront élargies à `p2` quand P2 existera.
- `compiler_tout.pl` écrit `paliers(Ps)` dans les paramètres de `requetes_index.code.empreinte` quand le palier n'est pas le défaut `[p1]` (un
  paramètre absent vaut `[p1]` : `test_index_fraicheur` exige `Ps == [limite('30')]` pour l'index par défaut, et on ne modifie pas ce test).
  `controler_produit/4` compare le paramètre (ou le défaut) au palier du code chargé (drapeau `necessaire_paliers`, sinon l'environnement) : un
  index produit avec un autre palier, dans un sens ou dans l'autre, est `perime(parametre(paliers(Attendus)))`, avec une raison en texte
  (« produit avec un autre réglage que celui du code chargé »).
- Effet de bord à connaître : `empreinte_code.pl` figure dans la liste de fichiers de tous les produits de la chaîne (`libelles_lus`,
  `definitions_index`, `requetes_index`) : la chaîne entière se reconstruit après cette modification (`reconstruire_chaine.pl --tout
  --analyses=…`). Pour la fusion avec la branche C14 (registre) : mes ajouts à `empreinte_code.pl` sont l'export
  `paliers_de_l_environnement/1`, le point `Ds == []` de `controler_produit/4`, une clause de `raison_en_texte/3` et un bloc en fin de fichier.
- Témoins : `paliers_de_l_environnement` rend `[p1]` (absente ou `p1`), `[]` (vide) ; `xyz` lève l'erreur. Un index compilé avec la valeur
  vide (paramètre `paliers([])` écrit), contrôlé avec le défaut, est `perime(parametre(paliers([p1])))` ; contrôlé avec la valeur vide, il est accepté ;
  un index par défaut (sans paramètre), contrôlé avec la valeur vide, est `perime(parametre(paliers([])))`.

## D4. Le garde d'affaiblissement est dans le code (remplace l'appel à `inclusion.pl`)

- Règle. `affiner_compilation/2` ne retient le résultat de la règle que si `garde(N₀, N)` réussit : contrôle propositionnel N₀ ⇒ N sur la
  forme normale disjonctive de N₀, les atomes (`type/2`, `nom/2`, `genre/1`, `evenement/2`) pris comme des propositions (sans variables
  libres : ce sont des termes clos). `N = aucune` (⊤) est toujours impliquée. Chaque clause de la DNF de N₀ doit satisfaire N
  (`et` : tous ; `ou` : un). Le contrôle est exact sur ce fragment (N₀ et N sont monotones).
- Refus : N₀ ou N non propositionnelle (négation, atome d'un autre genre), ou DNF de N₀ de plus de 4096 clauses.
- Échec ou refus : N₀ est gardée, la raison `limite_necessaire(garde_echoue)` est ajoutée à la ligne, un message est écrit sur la sortie
  d'erreur ; la ligne compte dans la mesure (`gardes_echoues.txt`). Jamais de repli silencieux.
- Une N₀ mal formée (`bien_formee/2` échoue) est signalée (`nec_mal_formee`) et la ligne reste telle quelle. Une exception de la règle est
  signalée de même.
- Témoins (à la main). `garde(et([A,B]), A)` réussit ; `garde(et([A,B]), ou([A,C]))` réussit (A ⇒ A∨C) ; `garde(A, aucune)` réussit ;
  `garde(A, et([A,B]))` échoue (A n'implique pas B) ; `garde(et([not(A)]), aucune)` est refusée (négation).
- Sur l'index entier : 0 échec de garde, 0 renforcement (contrôle propositionnel indépendant dans l'outil de mesure).

## Idempotence par construction (précise § 3.5)

- Règle. `affiner_formule` reprend la formule obtenue jusqu'à ce qu'elle ne change plus (au plus 8 passes ; au-delà l'erreur
  `regle_non_stable` est levée et la ligne reste telle quelle). Les limites des passes s'ajoutent (union triée), les causes de même.
- Raison. Deux alternatives peuvent toucher le même atome : la première en recopie un dans un « ou », la seconde le retire de la région
  d'origine mais pas de la copie ; la passe suivante le retire aussi.
- Témoin (le cas du générateur, graine 20261215). fr, lecture : 1 un/DET 2 reine/NOUN 3 avec/ADP 4 agneau/NOUN 5 ou/CCONJ 6 le/DET
  7 arbre/NOUN 8 près/ADP 9 le/DET 10 épée/NOUN 11 le/DET 12 trône/NOUN 13 ou/CCONJ 14 le/DET 15 chien/NOUN.
  N₀ = et([reine(2), agneau(4), arbre(7), épée(10), trône(12)]) (type, `v(e_1_T)`).
  Passe 1 : « agneau ou arbre près [le épée le trône] » : conjoints d'un mot avec groupe prépositionnel x = {9..12}, préposition « près »
  (rattachement incertain) : ou([agneau, et([arbre, épée, trône])]) ; « trône ou chien » : conjoints d'un mot, chien sans atome : l'atome
  de trône passe à ⊤ (mais sa copie dans le « ou » reste). Passe 2 : la copie de trône passe à ⊤.
  N = et([reine(2), ou([agneau(4), et([arbre(7), épée(10)])])]) ; limites [rattachement_incertain]. Stable à la passe 3.

## D5. Les listes « A, B or C »

**Règle.** Une conjonction « or / ou / and/or / et/ou » est une fin de liste si le conjoint de gauche a (le mot avant la conjonction)
appartient à un segment précédé d'une virgule. Segment = suite maximale de mots finissant en a, de la catégorie de a :
- a nominal (NOUN, PROPN) : mots DET, ADJ, NOUN, PROPN, NUM, « and/et/& » (CCONJ), et ADP de forme of, de, du, des, d, d' ;
- a non nominal (ADJ, VERB, ADV, ADP…) : mots de même UPOS que a ; et la liste doit avoir au moins deux éléments avant « or ».
Les éléments de gauche sont les segments chaînés vers la gauche par des virgules (le segment suivant la virgule précédente, etc.). La
droite : le segment (même catégorie) qui suit la conjonction ; mais « other(s) / autre(s) » après la conjonction :
- suivi d'un NOUN, PROPN ou ADJ (hyperonyme nommé : « other two-wheeled motor-vehicles ») : rien n'est ajouté à la région (b est gardé) ;
- sinon (« others » sans nom) : ce mot lui-même est dans la région.
**Portée.** Région = tous les mots des éléments de gauche, de a, et de la droite (les virgules et les mots hors segment ne sont pas dans la
région : « by », « with » restent). **Note** `alternative_de_liste` (écrite seulement si un atome de la région passe à ⊤). Exception inchangée :
si N₀ est déjà disjonctive (toutes les paires de feuilles des éléments de gauche × droite séparées par un « ou » dans N₀), aucun effet.
Cette règle précède « or other(s) » et « conjoints d'un mot » ; « others » sans nom passe aussi à ⊤ hors liste (« Saint Peter or others »).
**Témoins.**
1. 92B181 en : 1 the/DET 2 eagle/NOUN 3 of/ADP 4 Jupiter/PROPN 5 is/AUX 6 given/VERB 7 a/DET 8 drink/NOUN 9 by/ADP 10 Ganymede/PROPN
   11 ,/PUNCT 12 Hebe/PROPN 13 or/CCONJ 14 others/NOUN. N₀ = et([type(14,other), type(2,eagle), type(8,drink), nom(10,GANYMEDE),
   nom(12,HEBE), nom(4,[JUPITER,ZEUS])]). a = Hebe, segment [12], virgule en 11, segment précédent [10], « by » (ADP, pas of) arrête ;
   droite : « others » sans nom suivant : {14}. Région {10,12,14}. N = et([type(2,eagle), type(8,drink), nom(4,[JUPITER,ZEUS])]) ;
   limites [alternative_de_liste].
2. « Minerva, Mercury and/or other gods » (94P31 simplifié) : 1 Minerva/PROPN 2 ,/PUNCT 3 Mercury/PROPN 4 and/CCONJ 5 //SYM 6 or/CCONJ
   7 other/ADJ 8 gods/NOUN. N₀ = et([type(8,god), nom(1,[MINERVA]), nom(3,[MERCURY])]). Région {1,3} (« other gods » : hyperonyme nommé gardé).
   N = type(8,god) ; limites [alternative_de_liste].
3. 71A82 simplifié : 1 Cain/PROPN 2 slays/VERB 3 with/ADP 4 a/DET 5 stone/NOUN 6 ,/PUNCT 7 a/DET 8 club/NOUN 9 or/CCONJ 10 a/DET
   11 jaw-bone/NOUN. N₀ = et([nom(1,[CAIN]), type(5,stone), type(8,club), type(11,jaw-bone)]). Segments [7,8], [4,5], droite [10,11] ; « with »
   arrête. Région {4,5,7,8,10,11}. N = nom(1,[CAIN]) ; limites [alternative_de_liste].
4. « Saint Peter or others pray » : 1 Saint/PROPN 2 Peter/PROPN 3 or/CCONJ 4 others/NOUN 5 pray/VERB. Le segment de a (Peter) est [1,2],
   sans virgule avant : pas une liste. « others » n'est pas suivi d'un nom : « or others » : région {2,4}. N₀ = et([type(4,other),
   nom(2,[PETER])]) ; N = aucune ; limites [necessaire_vide].
**Invariant « pas de note = portée sûre ».** Contrôlé sur tout l'index par l'outil de mesure (`portee_sure.txt`) : aucune ligne dont Q_n a
changé sans note ne contient dans son libellé une alternative en forme de liste, ni « of/de a or b » (une violation lève une erreur ; décision « of/de » : la note `rattachement_incertain` est écrite).

## D7. Conjoints d'un mot de même catégorie, non nominaux compris

**Règle.** Hors liste, hors alternance de déterminants, hors « or other(s) » : a (mot avant la conjonction, en sautant « either », « soit »)
et b (premier mot après, en sautant un DET pour un nominal) sont des conjoints d'un mot si :
- nominaux (NOUN/PROPN tous deux) : conditions de SPEC_F5A (a en tête de proposition, ou précédé d'un DET, d'un ADP, d'« either/soit » ; b en fin
  de proposition, ou suivi d'une ponctuation ou d'un ADP) ;
- non nominaux : a et b ont le MÊME UPOS parmi ADJ, VERB, ADV, ADP, et se touchent la conjonction (aucune autre condition : le mot ou le
  complément qui suit reste exigé).
Effet (inchangé) : dans le « et » qui porte leurs atomes, `ou([Aa, Ab])` ; si un seul des deux a un atome, cet atome passe à ⊤ (le « ou » avec un côté
sans atome est ⊤) ; aucun, aucun effet. **Note** : aucune, hors le cas « of/de » en amont de a (voir « Précisions finales », 2). Deux mots d'UPOS différents (« painting » NOUN, « drawing » VERB) ne sont PAS des conjoints
d'un mot : groupe (π, note `alternative_de_portee_incertaine`).
**Témoins.** 1. 1 Luke/PROPN 2 painting/VERB 3 or/CCONJ 4 drawing/VERB 5 the/DET 6 Madonna/PROPN ; N₀ = et([nom(1,[LUKE]), type(2,paint),
type(4,draw), nom(6,[MADONNA])]) ; N = et([nom(1,[LUKE]), ou([type(2,paint), type(4,draw)]), nom(6,[MADONNA])]) ; limites [].
2. 1 Christ/PROPN 2 standing/VERB 3 on/ADP 4 or/CCONJ 5 near/ADP 6 the/DET 7 tomb/NOUN ; N₀ = et([nom(1,[CHRIST]), type(7,tomb)]) ; deux ADP sans
atome : aucun effet ; N = N₀ ; limites [].

## Avis (a). Alternance de nombre ou de déterminant d'une alternative libre

**Règle.** De part et d'autre de la conjonction (une virgule comprise : « la, ou les »), un DET, un NUM ou un quantifieur : aucun effet, aucune note ;
le nom reste exigé. Quantifieurs : a, an, the, some, any, more, most, several, many, few, fewer, both, all, each, one, two…douze, un, une, le, la, les,
l, des, du, de, d, plusieurs, quelques, certains, certaines, plus, deux…douze, tous, toutes, chaque.
**Témoins.** « la , ou les croix » (1 la/DET 2 ,/PUNCT 3 ou/CCONJ 4 les/DET 5 croix/NOUN), N₀ = type(5,croix) : N = N₀ ; « un ou des chanteurs » :
N = N₀ ; « two or three angels » (NUM) : N = N₀. Lignes : 48C7542, 73D67141, 73D714 fr.

## Avis (b) et précision. Le groupe prépositionnel après b

**Règle.** Dans « a or b ADP x » (a, b nominaux conjoints d'un mot, b suivi d'une préposition), x est la suite maximale de mots (DET, ADJ, NOUN, PROPN,
NUM, « and/et », « of/de ») qui suit la préposition, si elle contient un nom. Alors, dans le « et » des atomes : `ou([Aa, et([Ab, Ax])])`
(Ax : les atomes de x). C'est un affaiblissement de et(Aa, Ab, Ax) même si x se rattache aux deux conjoints. Si b n'a pas d'atome : `ou([Aa, Ax])`.
Si a n'a pas d'atome : tout passe à ⊤ (a ∨ (b ∧ x) sans a testable). Sans nom lisible dans x : x (toute la fin de la proposition) passe à ⊤, note
`alternative_de_portee_incertaine`.
**Note.** Préposition `of/de/du/des/d'` (complément du nom) : rattachement sûr à b, aucune note. Toute autre préposition (near, on, près…) : même forme,
note `rattachement_incertain` (écrite si un atome de x est touché).
**Témoins.** 1. 1 a/DET 2 twig/NOUN 3 or/CCONJ 4 a/DET 5 flask/NOUN 6 of/ADP 7 oil/NOUN ; N₀ = et([type(2,twig), type(5,flask), type(7,oil)]) ;
N = ou([type(2,twig), et([type(5,flask), type(7,oil)])]) ; limites [].
2. 1 the/DET 2 lion/NOUN 3 or/CCONJ 4 the/DET 5 lamb/NOUN 6 near/ADP 7 the/DET 8 throne/NOUN ; N₀ = et([type(2,lion), type(5,lamb), type(8,throne)]) ;
N = ou([type(2,lion), et([type(5,lamb), type(8,throne)])]) ; limites [rattachement_incertain].
3. « a lion or an eagle near the throne » (eagle sans atome) : N₀ = et([type(2,lion), type(8,throne)]) ; N = ou([type(2,lion), type(8,throne)]) ;
limites [rattachement_incertain].
4. 11D1221 en « cross with head or bust of Christ » : 1 cross/NOUN 2 with/ADP 3 head/NOUN 4 or/CCONJ 5 bust/NOUN 6 of/ADP 7 Christ/PROPN ; N₀ = et([type(1,cross), type(3,head), type(5,bust), nom(7,[CHRIST])]) ; N = et([type(1,cross), ou([type(3,head), et([type(5,bust), nom(7,[CHRIST])])])]) ; limites [].

## Décision « of/de » en amont de a : « N of a or b »

**Règle.** Quand a (conjoint d'un mot nominal) est directement précédé d'une préposition `of/de/du/des/d'` (« a jug of wine or water »), la lecture étroite
est gardée : N reste exigé et `ou([Aa, Ab])` (ou, avec un groupe prépositionnel après b, `ou([Aa, et([Ab, Ax])])`) ; la règle ne change rien d'autre (ni la
forme de N, ni les autres lignes). Par contre l'autre lecture (« N of a » ou « b » seul, N n'étant pas lié à b) n'est pas exclue : la note
`limite_necessaire(rattachement_incertain)` est écrite si un atome de a, de b ou de x est effectivement touché (passé en `ou` ou à ⊤). Un a précédé d'un
déterminant ou d'une autre préposition (« with wine or water ») n'est pas concerné (aucune note).
**Témoins.** 1. 1 a/DET 2 jug/NOUN 3 of/ADP 4 wine/NOUN 5 or/CCONJ 6 water/NOUN ; N₀ = et([type(2,jug), type(4,wine), type(6,water)]) ;
N = et([type(2,jug), ou([type(4,wine), type(6,water)])]) ; limites [rattachement_incertain].
2. Avec « with » au lieu de « of » : même N ; limites [] (aucune note : a n'est pas précédé de « of/de »).
3. Index : les cinq lignes annoncées (11H(GALL)51 en, 45K31 en, 46E65 fr, 49G912 fr, 71D12411 en) reçoivent la note, N inchangée. La règle vaut aussi pour « of a and/or b » (« still lifes of flowers and/or fruits », 23G en, 23M en : `and/or` est une conjonction de la même famille) : sept lignes en tout (930 lignes à note au lieu de 923).

## (c). Acceptés sans changement

- « soit … soit » conjonctif : lu comme une alternative (le second « soit » est la conjonction ; une virgule avant a est sautée) ; un « soit » seul est sans effet.
- Atome de provenance incertaine qui touche un mot d'une alternative de conjoints : passe à ⊤, note `provenance_incertaine`.
- Une note n'est écrite que si au moins un atome de sa région est effectivement passé à ⊤ (limite effective).

## § 4 : liste fermée des limites, amendée

`portee_modale_incertaine(M)`, `alternative_de_portee_incertaine`, `modalite_et_negation(M)`, `modal_de_capacite_ou_possibilite(M)` (P2),
`provenance_incertaine`, `liste_ouverte(etc)`, `necessaire_vide`, et les trois nouvelles :
- `alternative_de_liste` : une alternative libre termine une énumération « A, B or C » ; la région est toute la liste (D5).
- `rattachement_incertain` : (i) un groupe prépositionnel (autre que `of/de`) lu après b dans « a or b ADP x » peut se rattacher à b seul ou aux deux
  conjoints ; la forme `ou([a, et([b, x])])` est sûre dans les deux cas (avis (b)) ; (ii) a directement précédé de `of/de` (« N of a or b ») : la
  lecture étroite (N, ou([a, b])) est gardée mais « N of a » ou « b » seul n'est pas exclu (section « of/de en amont de a »). Écrite seulement si un
  atome de a, de b ou de x est effectivement touché.
- `garde_echoue` : le garde N₀ ⇒ N a échoué ou a été refusé ; Q_n n'a pas été affaiblie (N₀ gardée) (D4). Seule note portée sur une ligne dont Q_n n'a pas changé.
Toutes sont des raisons `limite_necessaire(R)` déclarées dans `analyse_corrigee:note/1`.

## D3. Mesures corrigées

- Le compte « sans_suffisante » : les lignes compilee ou partielle dont Q_n devient `aucune` (elles sortent pour toujours du diagnostic), et non les lignes sans suffisante.
- Les nécessaires vidées sont ventilées une à une (`videes_causes.tsv`, `videes_tableau.txt`) : cause principale ; pour un groupe libre, la paire des catégories
  UPOS des deux conjoints.
- La voie 4 (codes rendus incomplets) n'est pas mesurée ici (elle demande un K).
- L'invariant « pas de note = portée sûre » et les gardes échoués sont contrôlés sur tout l'index.

## Précisions finales (décisions de la coordination, avant le commit)

**1. « soit … soit » corrélatif sans virgule avant le premier « soit ».** Le § 2 de la spécification (« soit après début, virgule ou parenthèse ») laissait
hors lecture « représentée soit par un objet, soit par un animal ». Compte fait sur libelles_lus (fr) : **37 notations** (sur 48 qui ont deux « soit »
conjonctifs, UPOS CCONJ, dans une phrase) ont au moins un « soit » qui n'est ni en tête de phrase, ni après une virgule ou une parenthèse. Le compte étant
non nul, la règle est la suivante. Deux « soit » conjonctifs (UPOS CCONJ ; le « soit » du subjonctif est AUX, « il se peut que Jésus soit son apprenti »)
dans la même proposition forment une alternative corrélative : chacun est un marqueur, même sans virgule avant lui. Le second est la conjonction, a est
le mot avant (une virgule est sautée), le traitement est ensuite celui de « , soit A , soit B » (conjoints d'un mot : `ou([a, b])` sans note ; sinon régions
de plusieurs mots : toute la proposition à ⊤, note `alternative_de_portee_incertaine`). Un « soit » conjonctif isolé (« c'est-à-dire ») ou en AUX : aucun effet.
Effet sur l'index : 7 lignes de plus à nécessaire modifiée (1356 → 1363) : 11B2 fr, 11H(ANTONY ABBOT)351 fr, 11H(HIPPOLYTUS)62 fr, 42B76 fr,
92L12112 fr, 92L1712 fr, 96C(ROMULUS)323 fr ; cinq d'entre elles deviennent vides (fr : 263 → 268 nécessaires vidées).
**Témoins.** (i) 1 il/PRON 2 voit/VERB 3 soit/CCONJ 4 un/DET 5 chat/NOUN 6 ,/PUNCT 7 soit/CCONJ 8 un/DET 9 chien/NOUN ; N₀ = et([type(5,chat), type(9,chien)]) ;
conjoints d'un mot ; N = ou([type(5,chat), type(9,chien)]) ; limites [].
(ii) 1 la/DET 2 trinité/NOUN 3 est/AUX 4 représentée/VERB 5 soit/CCONJ 6 par/ADP 7 un/DET 8 objet/NOUN 9 ,/PUNCT 10 soit/CCONJ 11 par/ADP 12 un/DET 13 animal/NOUN ;
N₀ = et([type(2,trinité), type(8,objet), type(13,animal)]) ; régions de plusieurs mots : toute la proposition à ⊤ ; N = aucune ; limites
[alternative_de_portee_incertaine, necessaire_vide].
(iii) « que Jésus soit apprenti et que ce soit lui » (deux soit AUX) : aucun effet. (iv) « elle tient soit un livre » (un seul soit CCONJ) : aucun effet.

**2. La note sous « of/de » en amont de a.** `rattachement_incertain` est écrite dès qu'un atome de a, de b ou de x change (passé en `ou` ou à ⊤). Le « Note :
aucune » de D7 ne vaut que hors du cas « of/de » en amont de a. Le moteur s'y conforme (vérifié) : 1 a/DET 2 flask/NOUN 3 of/ADP 4 oil/NOUN 5 or/CCONJ 6 water/NOUN ;
N₀ = et([type(2,flask), type(6,water)]) (oil sans atome) ; N = type(2,flask) (water passe à ⊤) ; limites [rattachement_incertain]. Sans atome en a, b, x : N₀ = type(2,flask),
aucun effet, limites [].

**3. (b), x sans atome.** « a or b ADP x » avec une préposition autre que of/de et x sans atome : N = `ou([a, b])`, avec la note `rattachement_incertain`, puisque a et b sont
touchés. Le moteur ne s'y conformait PAS (la note n'était écrite que si un atome de x était touché) : le code est corrigé, le texte n'a pas changé. Témoin :
1 a/DET 2 lion/NOUN 3 or/CCONJ 4 a/DET 5 lamb/NOUN 6 near/ADP 7 the/DET 8 sky/NOUN ; N₀ = et([type(2,lion), type(5,lamb)]) ; N = ou([type(2,lion), type(5,lamb)]) ;
limites [rattachement_incertain]. Avec « of » au lieu de « near » : même N, limites []. Aucune ligne de l'index ne change du fait de ce point (7 lignes avec note en plus au point 1 seulement).

**4. 46A21 en.** N₀ = `ou([type(1,contrast)])`, un `ou` à un seul élément, était signalée `nec_mal_formee` à chaque compilation. Un `et` ou un `ou` unaire est bien formé : le garde
l'accepte comme tel (le contrôle de forme est jugé sur une copie sans l'élément unaire), sans réécrire N₀ ; une forme réellement mal formée (`et([])`, `ou([])`) reste refusée.
Remarque : `requetes:bien_formee/2` signale toujours `ou_a_une_branche` sur N₀ ; la décision de la coordination l'emporte dans ce module seulement (voir le rapport).
Témoin : `affiner_compilation` sur 46A21 en laisse la compilation inchangée, sans anomalie signalée (0 anomalie à la recompilation de l'index).
