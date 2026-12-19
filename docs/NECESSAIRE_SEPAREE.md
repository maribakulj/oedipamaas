# La condition nécessaire compilée séparée (F-5 (a), palier P1)

Ce document décrit ce que fait `oedipamaas/socle/necessaire_separee.pl`, pourquoi, comment l'exploiter et ce qui reste ouvert. Il est
écrit pour un mainteneur qui n'a pas lu les études qui ont précédé. La spécification et son avenant (`SPEC_F5A.md`,
`AVENANT_F5A_P1.md`) sont des documents d'étude, hors du dépôt, sous `/home/user/donnees/etudes/compilation_A_1412/triage_1512/` ; ce
document en résume la règle et ne les remplace pas pour l'historique des décisions.

## 1. Objet et fondement

**Objet.** La condition nécessaire compilée Q_n (le cinquième argument, `Nec`, de `requete_compilee/8`) était construite à partir de
tous les mots de la description, y compris ceux que le libellé marque comme facultatifs, fréquents ou alternatifs. Exemple (CE22,
11F42122 en) : « Madonna on the throne of Solomon, sometimes surrounded by virtues » : Q_n exigeait `type(virtue)`, que le libellé ne
donne que sous « sometimes ». La compilation séparée remplace, sur les lignes concernées, Q_n par une condition plus faible, qui ne
retient que ce que le libellé exige.

**Décision de la propriétaire (15/12, F-5 (b) puis (a)).** Pour (a), la consigne est : « Ne procède pas par simple suppression
mécanique des mots marqués facultatifs : il faut identifier leur portée syntaxique et sémantique. » D'où une règle à portées (régions)
et à notes, non un filtre de mots.

**INV-NEC.** La condition nécessaire compilée ne fonde jamais une réfutation : sa non-satisfaction ne permet pas de conclure à
l'exclusion d'une notation. L'invariant est écrit dans `docs/FONDEMENTS_SEMANTIQUES.md` § 2.8 et son contrat dans
`docs/INTEGRATION_NOYAU.md` § 8. La compilation séparée ne le touche pas : elle ne change que Q_n, et Q_n n'entre dans aucun statut.

**Ce que la règle garantit** (contrôlé sur les 81 394 lignes de l'index, § 5) :
- **Seule Q_n change**, et des notes `limite_necessaire(R)` s'ajoutent à la liste des raisons. Clé, type, Q_s, statut, famille et raisons
  propres restent égaux ligne à ligne. Aucune ligne ne devient `invalide`.
- **N0 ⇒ N** (jamais de renforcement) : un garde propositionnel, dans le code, contrôle chaque ligne modifiée (§ 2.6).
- **Idempotence** : appliquer la règle à son résultat ne le change pas (point fixe, § 2.6).
- **« Pas de note = portée sûre »** : toute ligne dont la portée est incertaine porte une note ; l'outil de mesure le contrôle sur tout
  l'index avec un détecteur indépendant de la règle.
- Aucun atome n'est retiré s'il a un mot hors région ; la règle n'ajoute jamais d'atome.

## 2. La règle

### 2.1 Entrées et lignes visées
Types `scene`, `classe`, `gabarit`, `genre`, avec `Nec` non vide, dont la partie 1 (partie propre) contient un marqueur actif. Les types
`individu`, `recit`, `concept`, `rubrique`, `attribut` et les parties 2 et suivantes (« ~ », « - ») ne sont pas lus. Entrées : la lecture
de base `libelles_lus:partie(N, L, 1, _, Net, Ms, Ph)` ; les positions de coupe des parenthèses (calculées à part, sans changer Net ni Ms) ;
N0 (la nécessaire actuelle) ; la provenance de chaque atome de N0 (le ou les mots de la partie 1 dont il vient, par la variable
`v(e_P_T)` ; les atomes de provenance externe (héritage, gabarit, aspect) ne sont jamais retirés ; une provenance incertaine qui touche une
région donne la note `provenance_incertaine`).

### 2.2 Propositions, régions, retrait
Une proposition va d'une frontière (début, fin, « ; » ou « : ») à la suivante ; une région ne la franchit pas. Chaque marqueur définit une
région (des mots). Un atome dont toute la provenance est dans l'union des régions devient ⊤ ; puis simplification : `et` ôte ses ⊤, un
`ou` qui contient ⊤ devient ⊤ (supprimer un disjoint sans cela renforcerait la disjonction). Racine ⊤ : `Nec = aucune`, note
`necessaire_vide`, statut inchangé (la sortie écrit `necessaire: null`). Une note n'est écrite que si un atome de sa région est
effectivement passé à ⊤ (ou en `ou`).

### 2.3 Famille F : fréquence
Marqueurs en : sometimes, occasionally, usually, often, generally, mostly, frequently ; fr : parfois, occasionnellement, généralement,
habituellement, souvent, éventuellement. Région : en tête de proposition (R-a), la proposition ; après une virgule, une conjonction, un
relatif ou un auxiliaire sans virgule ensuite (R-b), de m à la fin ; sinon (R-d) toute la proposition avec la note
`portee_modale_incertaine(m)` ; une négation dans la région donne la proposition entière et `modalite_et_negation(m)`.
- 94N322 en « the wild boar is killed, usually by Meleager » (R-b). N0 = `et([type('wild boar'), nom(['MELEAGER','MELEAGRE'])])`,
  N = `type('wild boar')`.
- 73D631 en « the centurion confessing his belief in Christ; sometimes the soldiers do the same » (R-a sur la 2e proposition).
  N0 = `et([type(soldier), type(centurion), type(belief), nom(['CHRIST'])])`, N = `et([type(centurion), type(belief), nom(['CHRIST'])])`.
- 73A52 en « the Annunciation: Mary, usually reading, is visited by the angel » (R-d). N0 = `et([type(angel), type(annunciation),
  nom(['MARY'])])`, N = `type(annunciation)`, note `portee_modale_incertaine(usually)`.

### 2.4 Famille O : option
« with or without X », « avec ou sans X » : région = X (jusqu'à la prochaine virgule ou la fin) ; « or not », « ou non », « not
necessarily » : le mot voisin. Ces mots ne sont jamais lus comme une alternative. 73D722 en « Christ, either with or without crown of
thorns, mourned by Mary » : N0 = `et([type(crown), type(thorn), nom(['CHRIST']), nom(['MARY'])])`, N = `et([nom(['CHRIST']), nom(['MARY'])])`.

### 2.5 Famille A : alternatives
**Parenthésée** (marque `alternative(C)`, « (or Mary alone) »). Si le contenu ne porte que des déterminants, numéraux ou quantifieurs :
aucun effet. Sinon, si le mot qui précède est un nom précédé du début, d'un déterminant, d'une préposition ou d'une virgule : région = ce mot,
sans note. Sinon : la proposition jusqu'à la parenthèse, note `alternative_de_portee_incertaine`.
- 42B54 en « parricide, killing a parent (or another close relative) » : N0 = `et([type(parricide), type(parent)])`, N = `type(parricide)`.
- 11F42122 en (CE22), deux marqueurs : N0 = `et([type(virtue), type(throne), nom(['MADONNA']), nom(['SOLOMON'])])`,
  N = `et([type(throne), nom(['SOLOMON'])])`. Le test `ce22_necessaire` de `test_compilation_fidelite.pl` le vérifie.

**Libre** (`or`, `ou`, `either … or`, `and/or`, `et/ou`, `soit … soit`). Dans cet ordre de priorité :
1. **Alternance de nombre ou de déterminant** (« la, ou les, croix », « two or three angels ») : aucun effet, le nom reste exigé.
2. **Listes** « A, B or C », « A, B and/or other C », « A, B or others » (a termine une énumération précédée d'une virgule) : région = toute
   la liste ; note `alternative_de_liste`. « other(s) N » avec un nom (hyperonyme) garde b ; « others » sans nom passe aussi à ⊤.
   92B181 en « the eagle of Jupiter is given a drink by Ganymede, Hebe or others » : N0 = `et([type(other), type(eagle), type(drink),
   nom(['GANYMEDE']), nom(['HEBE']), nom(['JUPITER','ZEUS'])])`, N = `et([type(eagle), type(drink), nom(['JUPITER','ZEUS'])])`.
3. **« or other(s) »** hors liste : l'atome de a passe à ⊤, sans note. 46C1695 en « accident with motor-cycles or other two-wheeled
   motor-vehicles » : N0 = `et([type(accident), type('motor-cycle'), type('motor-vehicle')])`, N = `et([type(accident), type('motor-vehicle')])`.
4. **Conjoints d'un mot** : a et b sont deux mots de même catégorie (noms ; ou adjectifs, verbes, adverbes, prépositions de même UPOS) :
   dans le même `et`, `ou([Aa, Ab])` ; si un seul a un atome, il passe à ⊤. Pas de note. 11B114 en « three animals, geometrically
   arranged within a circle or triangle » : N0 = `et([type(triangle), type(animal), type(circle)])`, N = `et([ou([type(circle),
   type(triangle)]), type(animal)])`.
5. **Groupe prépositionnel après b** (« a or b ADP x ») : `ou([Aa, et([Ab, Ax])])`, affaiblissement sûr quel que soit le rattachement. Avec
   « of/de » : aucune note. 11D1221 en « cross with head or bust of Christ » : N0 = `et([type(cross), type(head), type(bust),
   nom(['CHRIST'])])`, N = `et([type(cross), ou([type(head), et([type(bust), nom(['CHRIST'])])])])`. Avec une autre préposition (near, on,
   from, près de…) : même forme et note `rattachement_incertain` (x se rattache à b seul ou aux deux). 73F3131 en « James receives the
   communion or a meal from Christ » : N = `et([ou([type(communion), et([type(meal), nom(['CHRIST'])])]), nom(['JAMES'])])`, note
   `rattachement_incertain`. Si b n'a pas d'atome : `ou([Aa, Ax])` ; si x n'en a pas : `ou([Aa, Ab])`, avec la même note.
6. **« of/de » en amont de a** (45K31 en « defence of fortification or city ») : la lecture étroite est gardée (N exigé, `ou([a, b])`), mais « N of a »
   ou « b » seul n'est pas exclu : note `rattachement_incertain` dès qu'un atome de a, b ou x change. N0 = `et([type(defence),
   type(fortification), type(city)])`, N = `et([type(defence), ou([type(fortification), type(city)])])`, note `rattachement_incertain`.
7. **Sinon (groupe)** : région = la proposition, note `alternative_de_portee_incertaine`. Catégories mélangées (nom et verbe, nom et
   préposition) tombent ici. 11H(HIPPOLYTUS)62 fr « St Hippolyte est lié à la queue de chevaux sauvages et est soit traîné jusqu'à sa
   mort, soit écartelé » : N = `aucune`, notes `alternative_de_portee_incertaine`, `necessaire_vide`.

Exception commune : si N0 est déjà une union dont les deux côtés sont dans deux disjoints différents, aucun effet.

**« soit … soit ».** Deux « soit » conjonctifs (UPOS CCONJ ; celui du subjonctif est AUX) dans la même proposition forment une alternative
corrélative, avec ou sans virgule avant le premier ; le second est la conjonction. Un « soit » isolé reste sans effet. Le traitement est
ensuite celui de l'alternative libre (11H(HIPPOLYTUS)62 fr ci-dessus).

### 2.6 Famille E, garde et idempotence
**E (« etc. »)** : tout atome `'etc.'` ou `etc` passe à ⊤, note `liste_ouverte(etc)`. 11D334 en « adult Christ together with apostles,
evangelists, saints, etc. » : dans le troisième disjoint, `et([type('etc.'), type(saint)])` devient `type(saint)` (le `ou` reste un `ou`).

**Garde d'affaiblissement.** `affiner_compilation/2` ne retient le résultat que si N0 ⇒ N, contrôlé sur la forme normale disjonctive de
N0, atomes pris comme des propositions (`type/2`, `nom/2`, `genre/1`, `evenement/2`). Échec, négation, ou DNF de plus de 4096 clauses :
N0 est gardée, la note `garde_echoue` est ajoutée, l'anomalie est écrite sur la sortie d'erreur, et la mesure la compte. Un `et` ou un `ou`
à un seul élément est accepté tel quel (46A21 en) ; N0 n'est jamais réécrite.

**Idempotence.** La règle est reprise jusqu'au point fixe (au plus 8 passes, sinon l'erreur `regle_non_stable`) ; les notes s'additionnent.

## 3. La liste fermée des notes `limite_necessaire(R)`

Elles se rangent dans la liste des raisons (7e argument), déclarées par `analyse_corrigee:note/1` ; une note ne change jamais le statut.
- `portee_modale_incertaine(M)` : le marqueur de fréquence M n'a pas une portée certaine (R-d) ; la proposition entière est retirée.
- `modalite_et_negation(M)` : une négation dans la région de M ; la proposition entière est retirée.
- `alternative_de_portee_incertaine` : une alternative dont la portée n'est pas un mot ; la proposition (ou le groupe) est retirée.
- `alternative_de_liste` : une alternative termine une énumération ; toute la liste est retirée.
- `rattachement_incertain` : un groupe prépositionnel (hors of/de), ou un « of/de » avant a, peut se rattacher de deux façons ; la forme
  `ou` choisie est sûre dans les deux.
- `provenance_incertaine` : un atome dont les mots ne se lisent pas touche une région ; il passe à ⊤.
- `liste_ouverte(etc)` : un atome « etc. » est passé à ⊤.
- `necessaire_vide` : Q_n est devenue `aucune`.
- `garde_echoue` : le garde N0 ⇒ N a échoué ou a été refusé ; Q_n n'a pas été changée (seule note sur une ligne dont Q_n est restée N0).
Les notes de palier P2 (`modal_de_capacite_ou_possibilite(M)`) sont réservées et non implémentées.

## 4. Exploitation

**Le palier.** `OEDIPAMAAS_NECESSAIRE_PALIERS` : absente ou `p1` = règle active ; vide = règle désactivée (index « avant ») ; toute autre
valeur (`P1`, `p2`, `p1;p2`, `xyz`) lève `domain_error(necessaire_paliers, V)`, imprimée au chargement de `necessaire_separee.pl` et relevée
à chaque appel de `paliers_actifs/1` : la règle n'est jamais coupée en silence. Le drapeau Prolog `necessaire_paliers` (liste, défaut
`[p1]`) prime sur l'environnement ; les tests le positionnent.

**Empreinte et péremption.** `outils/requetes/compiler_tout.pl` écrit `paliers(Ps)` dans les paramètres de
`requetes_index.code.empreinte` quand le palier n'est pas `[p1]` ; un paramètre absent vaut `[p1]`. `empreinte_code:controler_produit/4`
compare ce palier à celui du code chargé : un index produit avec un autre palier est périmé (`perime(parametre(paliers(...)))`). Effet à
connaître : `empreinte_code.pl` figure dans les fichiers de tous les produits de la chaîne, donc toute modification de ce fichier la
périme tout entière. Reconstruction : `swipl outils/base/reconstruire_chaine.pl BASE --tout --analyses=…/libelles_lus.pl` ; si seuls
`necessaire_separee.pl`, `requetes_iconclass.pl` ou `compiler_tout.pl` changent, `--depuis=requetes_index` suffit (environ 6 à 10 minutes).

**Mesure.** `outils/requetes/mesurer_necessaire.pl` compare deux index compilés par le même code, l'un sans la règle, l'autre avec :

    swipl outils/requetes/mesurer_necessaire.pl -- INDEX_AVANT INDEX_APRES BASE SORTIE [GRAINE [ETUDE_CE22_TSV [ANCIEN_LIGNES_MODIFIEES_TSV]]]

Le `--` est nécessaire (sinon swipl charge les arguments). BASE est une base chargeable ; GRAINE celle de l'échantillon (20261215). Il
lève une erreur à la moindre violation : écart hors Q_n, renforcement (contrôle propositionnel indépendant puis `inclusion.pl`),
non-idempotence, garde échoué, « pas de note = portée sûre ». Il écrit dans SORTIE : `controle.txt`, `tableaux.txt`,
`lignes_modifiees.tsv`, `compilee_modifiees.tsv`, `effets_indirects.txt`, `videes_causes.tsv`, `videes_tableau.txt`, `gardes_echoues.txt`,
`portee_sure.txt`, `comparaison_ancien.txt` et l'échantillon de 60 lignes pour l'adjudication (`echantillon_60.tsv`, `echantillon_60_cles.tsv`).

**Tests.** `tests/plunit/test_necessaire_separee.pl` (tests écrits d'après la spécification : cas de référence, métamorphiques TM1 à TM8,
propriétés sur l'index) ; `tests/plunit/test_necessaire_separee_dev.pl` (minimum de l'implémenteur) ; `test_compilation_fidelite.pl`
(`ce22_necessaire`) ; `test_index_fraicheur.pl` (empreinte, péremption).

## 5. Mesures P1 finales (index recompilé, base des 81 394 lignes)

| | en | fr | total |
|---|---|---|---|
| lignes à Q_n modifiée | 750 | 613 | **1 363** |
| dont `compilee` | 12 | 7 | 19 |
| lignes portant au moins une note | 528 | 409 | **937** |
| atomes passés à ⊤ ; `ou` introduits | 1 912 ; 88 | 1 958 ; 65 | |
| nécessaires vidées (Q_n = `aucune`) | 244 | 268 | 512 |
| dont lignes `compilee` ou `partielle` (sortent du diagnostic `sans_suffisante`) | 238 | 264 | 502 |

Notes par ligne, en / fr : `alternative_de_liste` 22 / 33 ; `alternative_de_portee_incertaine` 289 / 276 ; `liste_ouverte` 164 / 0 ;
`modalite_et_negation` 2 / 2 ; `necessaire_vide` 244 / 268 ; `portee_modale_incertaine` 37 / 74 ; `provenance_incertaine` 3 / 10 ;
`rattachement_incertain` 12 / 15 ; `garde_echoue` 0 / 0.

**Ventilation des vidées** (cause principale ; tableau complet dans `videes_tableau.txt`, lignes dans `videes_causes.tsv`). En : famille A
seule 201, F seule 29, E seule 2, familles mêlées 12 ; fr : A seule 210, F seule 50, mêlées 8. Par cause, les plus fréquentes : en,
groupe libre NOUN-NOUN 56, NOUN-VERB 22, alternative parenthésée de groupe 22, `frequence(r_d)` 17, NOUN-ADP 14 ; fr, NOUN-ADP 48,
`frequence(r_d)` 39, NOUN-NOUN 25, liste 19. Les conjoints d'un mot de même catégorie ne vident plus que 8 lignes (fr).

**Contrôles, tous à 0** (`controle.txt`, `portee_sure.txt`, `gardes_echoues.txt`) : 81 394 lignes comparées, 0 écart hors Q_n (clé, type,
suffisante, statut, famille, raisons propres) ; 0 nécessaire renforcée (N0 ⇒ N) ; 0 non-idempotence ; 0 garde échoué ; 0 violation de « pas
de note = portée sûre » ; 0 `invalide` nouveau. `inclusion.pl` ne rend aucun `non` ; il répond surtout `indetermine(cas_non_etabli)`
parce que K ne couvre pas les termes : le garde propositionnel est la preuve, `inclusion.pl` un contrôle supplémentaire.
Tests : 230/230 (tous groupes de `test_necessaire_separee.pl`), 314/314 (`test_compilation_fidelite.pl`).

**Les 19 lignes `compilee` modifiées** correspondent à la liste de l'étude, sauf deux non modifiées : 31E228 en (relève de P2) et
49E3952(SEPARATION) fr (gabarit externe).

**Adjudications aveugles** de 60 lignes (30 en, 30 fr, moitié à note, graine 20261215 ; un juge différent à chaque tour, qui ignore quelle
règle a produit N0 et N, jugements scellés). Une condition est « non sûre » quand une lecture raisonnable du libellé décrit une image qui
ne la satisfait pas.

| tour | N0 non sûres | N non sûres | N trop faibles | N correctes | douteuses |
|---|---|---|---|---|---|
| 1 (avant les avenants) | 52 / 60 | 12 | 27 | 17 | 4 |
| 2 (règle finale, échantillon régénéré) | 55 / 60 | 12 | 24 | 20 | 4 |

Les N non sûres restantes viennent de défauts antérieurs à la règle et hors de son périmètre : rôles, causes et négations lus comme des objets,
« e.g. », noms importés. Archives : `/home/user/donnees/banc_compilation/developpement/adjudication/f5a_p1/`.

## 6. Limites connues et suite

- **« etc. » et « e.g. » / « p. ex. »** exemplifiants : « etc. » est traité (E) ; « e.g. » et « p. ex. » ne le sont pas. Les éléments d'une liste
  close par « etc. » restent exigés (P2).
- **Alternatives parenthésées dont b n'a pas d'atome** (cas S05, S06, S37 de l'adjudication) : la règle n'ajoute jamais d'atome ; a est
  retiré sans que b puisse le remplacer, d'où une Q_n parfois trop faible.
- **Catégories mélangées** : NOUN-NOUN (« X ou d'Y ») et NOUN-VERB (« painting » nom, « drawing » verbe), NOUN-ADP en français, vident
  encore des nécessaires en entier (groupe libre). Amélioration possible : lire les conjoints de catégories voisines.
- **Parties 2 et suivantes** (aspects, « ~ », « - ») : non lues, leurs atomes sont gardés.
- **P2 non implémenté** : possibilité (peut-être, may), capacité, saillance (notamment, including), éléments de liste avant « etc. ».
- **Question de la propriétaire, non tranchée : le couplage de Q_n avec la complétude.** Dans le code actuel, un calcul de Q_n
  interrompu rend le code `incomplet` (`codage.pl`, `code/7`), la complétude du document est celle de tous ses codes
  (`sortie_noyau.pl`, `codes_vers_json/5`), et l'exploitabilité d'un code exige celle du document. Une Q_n vidée (`aucune`) n'est pas
  calculée, donc jamais interrompue : la règle ne peut que rendre des documents complets plus souvent, jamais moins. Options soumises à
  la propriétaire : (1) garder ce couplage et le mesurer ; (2) découpler la complétude du document de Q_n ; (3) garder N0 pour le seul
  calcul de la complétude. S'y ajoute l'ambiguïté de `necessaire: null`, qui désigne à la fois `aucune` et un calcul interrompu. Une
  mesure avant/après sur le corpus de développement est en cours ; la règle n'est pas fusionnée si un code change d'exploitabilité
  avant la décision.
- **Usage réfutatoire de Q_n** : toute utilisation future de Q_n pour réfuter relève d'un arbitrage scientifique distinct et d'une
  qualification spécifique (décision de la propriétaire, `docs/INTEGRATION_NOYAU.md` § 8). La compilation séparée ne la prépare pas et ne la
  permet pas : Q_n reste, au mieux, une relation inconnue (`docs/FONDEMENTS_SEMANTIQUES.md` § 2.7).
