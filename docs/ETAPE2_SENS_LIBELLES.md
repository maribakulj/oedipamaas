# Étape 2 du chemin vers la V1 : le sens des mots des libellés (spécification 1.0, 24/12)

> **État au 24/12 au soir : mesure d'arrêt échouée, retraits de C-trad réfutés.** La mesure du § 8 donne 32 faux sur
> 200 en lecture stricte (critère : au plus 4) ; voir le § 8.1. La ressource `typage_libelles` et le code de cette
> spécification restent des instruments d'étude : aucun composant de production ne lit la ressource, et elle ne doit
> être branchée sur aucun calcul de codes tant qu'une règle révisée n'a pas passé un tirage neuf. La règle révisée est au
> § 4.9 (C-trad au voisinage, ⊥ français gardé) : elle n'est encore ni implémentée ni requalifiée, et sur la ressource
> actuelle sa requalification ne peut pas atteindre le critère (§ 4.9.8, question Q-G).
>
> **État au 25/12 : questions Q-A à Q-G tranchées par la propriétaire** (`docs/REGISTRE_DECISIONS.md`, E2-25 et
> MUL-25), reportées au § 10.1. En bref : aucune contrainte de sortes n'exclut, de façon définitive (Q-B) ; la
> correspondance entre traductions n'est pas une identité (Q-A) ; aucun inventaire n'est clos sans justification dans
> un périmètre explicite, **l'anglais compris** (Q-C), si bien que les monosémies anglaises ne sont plus fixées que sous
> l'hypothèse K1 ; la requalification de C-trad est différée (Q-G). La langue de requête (Q-F) est traitée par une
> architecture multilingue symétrique, proposée dans `docs/ARCHITECTURE_MULTILINGUE.md`. La lecture de Q-F qui y est
> retenue est celle de l'orchestrateur et attend la confirmation de la propriétaire (§ 10.1). Un résultat de cette
> révision corrige le § 4.9.5 : **sans clôture d'un inventaire français, aucun code n'est `etabli` pour une description
> française**, quelle que soit la version du libellé employée (§ 4.9.5, point 4 révisé ; théorème T4 de l'architecture
> multilingue).
>
> **État au 26/12 : Q-H tranchée par la propriétaire** (VER-26, § 10.1) : option (A) à titre conservatoire, option (C)
> comme orientation de fond. La fidélité binaire d'une version est remplacée par une relation typée entre la version et
> le concept de la notation (`docs/ARCHITECTURE_MULTILINGUE.md`, § 3). **Les clôtures sont arbitrées** (CLO-26,
> § 10.1) : une clôture déclarée dans un périmètre explicite et évalué indépendamment est recevable dans toute langue ;
> la question Q-C' est tranchée par elle, selon une lecture du registre à confirmer par la propriétaire (§ 10.2).
>
> **Révision du 26/12, après la revue indépendante de la PR #138** (architecture 0.3) : les libellés n'écartent aucun
> code (F∨ seul, côté positif) ; une réfutation du noyau est locale et ne fonde aucun statut de code ; le point O2 est
> retiré ; un atome ⊥ ne retire que les sélections qui le contiennent (§ 5.2) ; le chiffre de la PR #126 est rectifié
> (§ 10.1, Q-C).

Écrite par l'architecte formel, relue par l'orchestrateur. Base des relevés : `main` à 0a6b919e ; base E11
(`/home/user/donnees/campagnes_2012/c5_suivante/etats/E11/base`). Les sondes sont en lecture seule. Elles sont des
données : elles ne sont pas dans le dépôt, mais sous `campagnes_2412/etape2/sondes/` (branche `donnees/banc-graphes`
et dossier partagé `etape2_2412/`), avec leurs sorties (annexe A). Les jugements « juste / faux » sur des sens, dans ce
document, sont **les miens, des jugements de modèle**, sans contre-annotation ; ils servent à trouver des contre-exemples,
pas à mesurer.

Cette spécification ne modifie ni le noyau, ni le vérificateur, ni l'oracle, ni l'interpréteur de référence. Elle décrit
une ressource de K calculée hors ligne, son vérificateur, et l'expansion des requêtes par cas dans la couche Iconclass.

## 0. Résumé des décisions de conception

1. **Le mot d'un libellé est un point de Δ** (INTERPRETATIONS § 5.1 et § 5.3 ; décision 3 de la propriétaire). Son
   domaine est l'inventaire de K, plus ⊥ quand l'inventaire n'est pas déclaré complet (§ 3.2). Une valeur n'en sort que
   par une contrainte dure citée (§ 3.3, § 4.1-4.2). On ne classe jamais les sens.
2. **Le noyau ne change pas.** Une requête qui va au noyau ne porte plus le lemme d'un libellé dans un chemin de
   certification. Elle porte un nœud de concept, `type(X, S)`, que le noyau accepte déjà (`noeuds_type/6` :
   `Noeuds = {T}` si `K:concept(T)` ; NOYAU_0_4 § 3.1). Un point ouvert donne une requête par valeur : ce sont les cas
   de la supervaluation (§ 3.5, définition 10 ; § 5.5).
3. **Trois contraintes d'élimination, et une condition préalable :** la catégorie (C-cat) ; le classement « X : Y »
   par des sortes disjointes (C-cls, qui réalise « les ancêtres ») ; l'en-tête partagé des sœurs (C-sœurs) ; l'appariement
   des deux langues (C-trad). Le § 4 donne, pour chacune, la condition exacte, la preuve, les contre-exemples et les cas où
   elle ne s'applique pas.
4. **Ce qui n'est pas une élimination :** la règle « unique » (une seule lexfile), la règle « hierarchie » actuelle (sous
   un sens d'un mot quelconque d'un ancêtre), l'intersection « bilingue » actuelle (un sens partagé avec un mot
   quelconque de l'autre libellé), l'homogénéité des sœurs, la non-redondance des sœurs (§ 3).
5. **Un résultat formel limite « l'autre langue » :** une contrainte d'identité entre deux points n'élimine aucune
   valeur du côté dont le partenaire a un inventaire ouvert (théorème T1, § 4.2). Aujourd'hui aucun inventaire n'est
   déclaré complet. Donc l'autre langue **transfère** le domaine anglais au point français, mais n'élimine aucun sens
   anglais tant que l'étape 3 n'a pas fait déclarer des inventaires français complets.
6. **La ressource** `BASE/typage_libelles.pl` (§ 6) donne, pour chaque point, son domaine initial, ses exclusions avec
   leurs prémisses, son domaine restant (fixé, ouvert, vide), et un témoin par composante. Un vérificateur indépendant
   refait chaque exclusion. La certification d'un code demande que ses cas soient certifiés par le noyau et que les
   prémisses de ses exclusions soient certaines (§ 5).

*Révision du 25/12.* Les points 3 et 5 sont révisés par les arbitrages du § 10.1. C-cls et C-sœurs n'excluent rien,
de façon définitive (Q-B) : il reste C-cat et C-trad au voisinage (§ 4.9), dont les retraits sont différés (Q-G). La
clôture « K1 » des noms anglais n'est plus une proposition tenue : elle doit être justifiée dans un périmètre explicite
(Q-C). Le libellé anglais n'est plus « la référence » (§ 4.2) : chaque version est une source (MUL-25).

## 1. L'état actuel, vérifié (question 1)

### 1.1 Les relevés de la commande, confirmés ou corrigés

| relevé | verdict | source |
|---|---|---|
| `sens_de_mot/5` choisit par bilingue, hierarchie, unique, aucun | **confirmé**, avec deux précisions : le choix se fait **par lemme et par partie du discours**, non par occurrence ; une occurrence n'a ni ancre, ni catégorie lue dans l'analyse du libellé | `oedipamaas/socle/compilation.pl`, l. 80-103 |
| écrit dans `definitions_index.pl` comme `sens(N, L, Mot, Synsets, Origines)` | **confirmé** : 236 769 faits dans E11 (115 193 en, 121 576 fr) | `outils/definitions/compiler_definitions.pl`, l. 39-45 ; sonde S1 |
| lus seulement par `projection.pl` | **confirmé**, avec un second lecteur, sans effet sur le sens : `outils/k/graines_iconclass.pl` (le périmètre de K, qui retient tous les sens d'un lemme graine). `projection.pl` n'est appelé que par `outils/vertical/projeter.pl`, hors du codage libre | grep ; S1 |
| les requêtes du codage libre portent `type(X, W)`, W le lemme | **confirmé** : `requetes_iconclass.pl` (`condition/4`, l. 446-449 ; composés, l. 474-478 ; D4, l. 781), indexées par `compiler_tout.pl` dans `requetes_index.pl` | `sondes/s0_requetes_exemples.txt` |
| un atome `type(X, W)` est satisfait par l'un quelconque des sens de W | **confirmé, et précisé** (§ 1.2) | `satisfaction.pl`, l. 398-405, 692-711, 458-465 |
| le noyau accepte `noeud(S)` | **confirmé**, et il accepte aussi un concept nu : `noeuds_calcul/6` rend `{T}` si `K:concept(T)` (pour l'adaptateur historique, `concept(N) :- integer(N)`). La forme `noeud(S)` sert aux lectures au sens (`au_sens/3`). La requête compilée peut donc porter `type(X, 102441942)` sans toucher le noyau | `satisfaction.pl`, l. 398-403 ; `oedipamaas/k/adaptateur_historique.pl`, l. 80 |

### 1.2 Où le sens du mot de libellé entre dans la satisfaction et la certification

- **La satisfaction.** Pour `type(X, W)` dans la langue LQ, `Noeuds(LQ, Cat, W) = Sens(LQ, Cat, W)`, tous les sens de K
  (`noeuds_type/6`, `sens_calcul/6`). Le lien positif R1 demande que **chaque** sens du mot du texte atteigne **un**
  nœud de cet ensemble (`liens_pos_calcul/7`). C'est la règle D30 actuelle : « pour tout s_D, il existe s ∈ sens(W) »,
  le mot du libellé étant lu comme l'union des sens de son lemme (INTERPRETATIONS § 5.3, tableau).
- **Les hypothèses.** Le fait `sens(LQ, Cat, W, Sn)` du bout du chemin coûte 1 s'il n'est pas certain (`cout_fin/11`) et
  donne alors `hyp(connaissance_non_attestee, connaissance(sens(LQ, Cat, W, Sn), …))` (`faits_chemin/10`,
  `hyps_faits/3`). En anglais, le fondement de WordNet est `attestee` : le fait est certain, et **rien** n'est cité. En
  français, WOLF est `hypothese` : l'hypothèse citée dit « W peut vouloir dire Sn », un fait lexical. Elle ne dit pas « le
  libellé veut dire Sn ». **Aucune hypothèse de lecture n'est jamais émise côté Δ.** L'union est silencieuse.
- **La négation** ne change pas : `classe_neg_/8` exige déjà, pour être certaine, l'exhaustivité de l'inventaire de W et
  l'inclusion de chaque couple (∀∀). C'est la ligne « négation » du tableau du § 5.3.
- **La certification d'un code** (`codage.pl`, en-tête) : `etabli` demande le statut `etablie` du noyau, une compilation
  `compilee`, une famille justifiée et l'accord du vérificateur. Rien n'y contrôle la lecture du libellé.

### 1.3 Un contre-modèle minimal de l'état actuel

- **Données réelles.** 41D262 a pour libellés « fan » (en) et « éventail » (fr). Sa requête anglaise est
  `requete('41D262', type(v(e_1_1), fan))`, statut `compilee`. WordNet donne trois sens nominaux à *fan* : 103320046
  (l'appareil, noun.artifact), 110077593 et 110639925 (l'admirateur, noun.person). *Groupie* a un seul sens, 110148991,
  dont l'hyperonyme est 110077593 (sonde S10).
- **Le texte.** « A groupie waits at the stage door. »
- **Le calcul.** R1 : l'unique sens de *groupie* atteint 110077593, nœud de `Noeuds(en, n, fan)`. Les faits du chemin sont
  certains (WordNet). Si l'inventaire de *groupie* est déclaré complet (la proposition K1 du § 3.2, ou l'option
  `exhaustivite(convention_d30)`), le lien est certain. Le statut est `etablie`, sans hypothèse. Le code 41D262 (l'éventail)
  peut sortir `etabli`, si sa famille est justifiée.
- **Ce que dit la référence.** Le libellé veut dire l'éventail. La lecture « admirateur » n'est pas admissible en (a).
  C'est une violation de la proposition de sûreté positive (§ 2.6) que le seul défaut d'attestation masque aujourd'hui.
- **Après l'étape 2.** Le point « fan » de 41D262 a pour domaine {103320046, 110077593, 110639925} (aucune contrainte de
  la place ne s'applique : le libellé est nu). Le cas 110077593 est satisfait, les deux autres non. Le statut est au mieux
  `etablie_sous_hypotheses`, couverture h = `choix(p, {110077593})`, de nature `lecture(sens)`. Le code est `conditionnel`.

### 1.4 Les règles actuelles, mesurées (S1 à S4, S9)

| langue | faits sens/5 | aucun sens gardé | un seul gardé (dont monosémique / réduit de ≥ 2) | plusieurs gardés | plusieurs gardés sans rien éliminer |
|---|---|---|---|---|---|
| en | 115 193 | 22 138 | 23 641 (13 610 / 10 031) | 69 414 | 41 694 |
| fr | 121 576 | 31 332 | 21 164 (9 238 / 11 926) | 69 080 | 22 957 |

- **« bilingue »** (71 561 faits en, 72 136 fr) : dans 44 900 faits anglais sur 71 561, les sens gardés sont dans
  plusieurs lexfiles. La règle ne désambiguïse donc pas la plupart du temps. Quand elle tranche, elle peut retirer le bon
  sens. Sous 25F et 25G, en anglais (S2) : 25F23(WEASEL) garde le seul 110771990 (la personne sournoise) ; 25F37(CRANE)
  garde la machine et un verbe ; 25F38(QUAIL) garde la viande et un verbe ; 25G41(ROSE) garde la couleur et la nourriture.
  Chaque fois, le sens animal ou végétal est éliminé, parce qu'il manque au mot français dans WOLF (*belette* : le genre
  *Mustela* et la personne ; *caille* : la seule viande ; S10b). Le relevé 11D353 montre le second défaut : « crown » y est
  fixé à 105539595 (*pate*, le sommet du crâne), par le partage d'un sens avec « tête » (« avec la tête couronnée »). Ce
  n'est pas la traduction de « crown ».
- **« hierarchie »** (12 859 faits en où elle décide seule, dont 1 486 réductions à un sens) : sur un échantillon de 25
  réductions à un sens (graine 11, S4), j'en juge 7 justes et 18 fausses. Exemples : *prick* → l'insulte (31EE234),
  *sister* → *baby* (97BB5), *rear* → les fesses (46C13185, « rearing »), *raise* → *calculate* (31A2511). Deux causes :
  la règle admet un sens sous **un sens quelconque d'un mot quelconque** d'un ancêtre (*act*, *event*, *person*, *state*) ;
  et elle ignore la catégorie de l'occurrence (« gathered » reçoit un nom).

## 2. Le cadre : points, domaines, contraintes, exclusions

Les définitions ci-dessous précisent INTERPRETATIONS § 3.1-3.4 pour Δ. Elles n'en changent rien.

- **D1 (point d'un libellé).** p = (N, L, a) : une notation, une langue, l'ancre a d'une occurrence dans le graphe du
  libellé (pour 11D353 en, `p_1_2`, le mot 2 de la phrase 1 ; pour un composé lexicalisé, la liste de ses ancres ; pour
  la clé d'un gabarit, `cle(K)`). Sa catégorie c(p) est celle de l'atome qui l'emploie (`type` : n ; `evenement` : v ;
  `propriete` : a). Son mot w(p) est le lemme de l'atome. **Deux occurrences d'un même lemme sont deux points.** « Même
  lemme, même sens » est une préférence (§ 4.3), jamais une identification.
- **D2 (domaine).** V_K(p) = { s : K:sens(L, c(p), w(p), s) }. L'inventaire est **clos** si
  `exhaustif(sens(L, c(p), w(p)))` est un fait de K (de fondement quelconque) ; il est **ouvert** sinon. Le domaine est
  V(p) = V_K(p) s'il est clos, V_K(p) ∪ {⊥} s'il est ouvert. ⊥ désigne un concept hors de V_K(p) (§ 3.2). La clôture
  par un fait non certain est une prémisse non certaine, citée (§ 5.3).
- **D3 (contrainte dure).** c = (pts(c), Interdits(c), source(c), sorte(c)) (§ 3.3). Une valeur ⊥ n'est interdite par
  aucune contrainte de compatibilité : on ne sait rien d'elle. Elle ne l'est que par une identité avec un point clos (§ 4.2).
- **D4 (exclusion).** v ∈ V(p) est exclue si aucune affectation admissible de la composante de p (§ 3.6 : les points
  reliés par des contraintes, de proche en proche) ne donne v à p. Une exclusion **calculée** l'est par un filtrage qui
  ne retire que des valeurs sans support (consistance d'arc). Ce filtrage est sûr pour les exclusions (§ 3.6) : une valeur
  sans support n'a pas d'extension.
- **D5 (témoin).** Le filtrage surestime I. Un domaine restant non vide n'est affirmé qu'avec un **témoin** : une
  affectation complète de la composante qui satisfait toutes ses contraintes (§ 3.7 (e)). Sans témoin, le domaine est
  traité comme vide (§ 5.4).
- **D6 (états d'un point).** `fixe` : un seul concept restant, sans ⊥ ; `ouvert` : au moins deux valeurs restantes, ou ⊥
  parmi elles ; `vide` : aucune ; `inchange` : rien d'exclu. **Atome neuf** : un point dont au moins une valeur de V(p) est
  exclue par une contrainte de l'étape 2 (§ 8).
- **D7 (indépendance).** Aucune contrainte de l'étape 2 ne relie un point de Δ à un point de D (§ 3.4). La ressource se
  calcule sans aucune description. Elle sert la même requête à toutes les descriptions.

## 3. Ce qui n'est pas une élimination

| règle | pourquoi | contre-exemple |
|---|---|---|
| **« unique »** (tous les sens dans une même lexfile) | elle ne retire rien : elle passe de [] à **tous** les sens. Un point de plusieurs sens d'une même lexfile reste ouvert. Une **monosémie** (un seul sens, inventaire clos) est fixée sans aucune exclusion. Ce n'est pas un atome neuf | *crown* : trois sens noun.artifact (103138669, 103138981, 103139089) qu'aucune contrainte ne sépare |
| **« hierarchie »** actuelle | « sous un sens d'un mot d'un ancêtre » n'est pas une contradiction. C'est un existentiel sur tous les mots et tous les sens des ancêtres. Elle ne cite aucune prémisse qui ferait du terme un hyponyme de l'ancêtre. Et « non sous » n'est pas « incompatible » : WordNet ne range pas *rose* sous *flower* (la requête 25G41(ROSE) est `partielle`, `genre_du_gabarit_incompatible`). Le rejet d'une inclusion n'est pas une disjonction (SPECIFICATION_K § 3.1) | S4 : 18 réductions fausses sur 25 |
| **« bilingue »** actuelle | l'intersection avec les sens de WOLF suppose l'inventaire français complet et juste ; il n'est ni l'un ni l'autre (T1, § 4.2). Le partenaire est « un mot quelconque » de l'autre libellé, non la traduction | WEASEL, CRANE, QUAIL, ROSE ; 11D353 « crown » ↔ « tête » ; *éventail* reçoit de WOLF deux sens de personne et quatre verbes (S10b) |
| **homogénéité des sœurs** (« les sœurs sont des animaux, donc celle-ci aussi ») | une induction : la cohérence du domaine est une préférence (§ 4.3) | « other mammals: … », sœurs hétérogènes |
| **non-redondance des sœurs** (deux sœurs, deux concepts distincts) | la prémisse est fausse en général : Iconclass peut nommer un concept et un sous-concept comme sœurs, ou deux synonymes. Elle fixerait alors la seconde à son mauvais sens | hypothétique : deux sœurs « puma » et « cougar », un même synset ; la seconde garderait le sens « femme mûre » (à rechercher dans le banc) |
| **« même lemme, même sens »** entre le texte et le libellé | préférence (§ 4.3) | *horseman* : l'écuyer et l'éleveur (§ 1.1 d'INTERPRETATIONS) |

## 4. Les contraintes d'élimination (question 2)

Pour chaque contrainte : sa forme (§ 3.3), la condition exacte, ce qui la rend démontrée, ses contre-exemples, et ses
cas de non-application. Toutes sont générales : seules leurs **prémisses d'instance** viennent d'Iconclass, par
l'adaptateur.

### 4.1 C-cat, la catégorie (condition préalable)

- **Forme.** pts = {p} ; Interdits = les sens d'une autre catégorie que c(p). Source : l'analyse du libellé (un fait
  d'analyse, prémisse du graphe, NOYAU § 6 ; § 3.3, « contraintes du lecteur »).
- **Ce qu'elle corrige.** `sens_de_mot/5` travaille par lemme, toutes catégories confondues, puis réunit : « gathered »
  (73E74) y reçoit un nom. Dans la requête, la catégorie est déjà celle de l'atome ; C-cat ne fait que l'exiger aussi de
  la ressource.
- **Non-application.** Aucune. Une analyse fausse est une prémisse fausse : le vérificateur ne certifie pas l'analyse.

### 4.2 C-trad, l'autre langue

*(25/12 : P_trad est réfutée par le § 8.1, remplacée par P_trad~ au § 4.9.1, et écartée comme identité par Q-A ; la
phrase « le libellé anglais est la référence » est retirée par MUL-25, § 10.1. Le texte ci-dessous est gardé pour
l'histoire.)*

**La prémisse (P_trad).** Iconclass donne pour N deux libellés qui décrivent un même sujet. Le libellé anglais est la
référence. Quand deux occurrences u (en) et v (fr) **expriment la même composante** du sujet, elles contribuent le même
concept : i(p_u) = i(p_v). Pour le codage, la valeur d'un point français est le concept que l'occurrence apporte à la
notation. Une traduction libre ne rompt donc pas la prémisse, tant que l'appariement relie des composantes
correspondantes.

**L'appariement forcé (condition exacte).** Pour N, le graphe biparti A_N a pour sommets les occurrences pleines des
deux libellés. Il relie u et v si c(u) = c(v) et si u et v ont au moins un sens commun dans K (WordNet pour u ; WOLF ou
DBnary pour v). Ce sens commun **sert seulement d'indice** d'appariement. **(u, v) est apparié si l'arête appartient à
tout couplage maximum de A_N.** C'est l'ensemble des arêtes « vitales » de la décomposition de Dulmage-Mendelsohn : un
calcul déterministe, indépendant de l'ordre des mots.
- 11D353 : *crown* et *head* n'ont qu'un partenaire, *tête*. Les couplages maximums {crown–tête} et {head–tête} sont
  deux : rien n'est apparié. C'est juste, la traduction est libre.
- 11D351 : *crown* ↔ {couronne, tête}, *head* ↔ {tête}. Le couplage maximum est unique, {crown–couronne, head–tête} : les
  deux sont appariés. L'unicité simple du partenaire (S9) le manquait.
- Ordre de grandeur (S9, critère plus simple, à remplacer par celui-ci) : 65 307 des 71 561 couples (notation, mot
  anglais) qui ont un partenaire en ont un seul, réciproque.

**La contrainte.** pts = {p_u, p_v} ; Interdits = les couples de concepts différents. Avec ⊥ : (s, ⊥_v) est admis si
s ∉ V_K(p_v) ; (⊥_u, t) si t ∉ V_K(p_u) ; (⊥_u, ⊥_v) est admis.

**Théorème T1 (asymétrie).** Si l'inventaire de p_v est ouvert, C-trad n'exclut aucune valeur de p_u.
*Preuve.* Pour s ∈ V_K(p_u) : si s ∈ V_K(p_v), le couple (s, s) est admis ; sinon (s, ⊥_v) l'est. ⊥_u a le support
(⊥_u, ⊥_v). □ Symétriquement, si p_u est ouvert, rien n'est exclu de p_v.

**Théorème T2 (transfert).** Si p_u est clos et p_v ouvert, le domaine de p_v devient, en concepts, celui de p_u :
les valeurs de V_K(p_v) hors de V_K(p_u) sont exclues ; les valeurs de V_K(p_u) absentes de WOLF sont admises (elles sont
l'instance de ⊥_v) ; ⊥_v n'a plus d'instance. Si les deux sont clos, les deux domaines deviennent V_K(p_u) ∩ V_K(p_v).
*Preuve.* L'identité impose i(p_v) = i(p_u) ∈ V(p_u) = V_K(p_u). □

**Conséquences.**
- Pour le français, C-trad **remplace** l'inventaire de WOLF du mot du libellé par le domaine anglais apparié, après les
  exclusions anglaises. Les erreurs de WOLF côté Δ disparaissent : *belette* reçoit {102441942, 110771990}, non le genre
  *Mustela* ; *éventail* perd ses quatre verbes et deux sens étrangers à *fan*.
- Pour l'anglais, C-trad **n'élimine rien** tant qu'aucun inventaire français n'est déclaré clos. Aujourd'hui, aucun ne
  l'est (`oedipamaas/k/README.md` : aucune exhaustivité attestée dans les configurations livrées). C'est l'objet de la
  question Q-C.
- Les exclusions par transfert citent l'appariement et la clôture de p_u.

**Contre-exemples connus, et ce que fait la règle.**
- Traduction libre (11D353) : pas d'appariement, pas de contrainte.
- Omission (11C231 : le français omet « with crown or tiara ») : *crown* n'a pas de partenaire.
- Homonymie partagée entre les langues (*cosmos* : l'univers et la fleur, des deux côtés ; *serpent* : l'animal et
  l'instrument, 11F232) : l'appariement est juste, mais l'identité n'élimine rien. L'ambiguïté passe d'une langue à
  l'autre. C'est juste.
- Lacune ou erreur de WOLF (*belette*, *caille*, *éventail*) : l'appariement tient, puisque seule l'arête compte, et
  T2 corrige le domaine français.
- Changement de catégorie (« with crown » / « couronnée ») : pas d'arête, c(u) ≠ c(v).

**Non-application.** Un libellé absent dans l'une des langues ; une occurrence non appariée ; une lecture de l'étape 1
qui ne donne pas les occurrences des deux côtés.

### 4.3 C-cls, le classement par l'en-tête (« les ancêtres »)

**La prémisse (P_cls).** Dans un libellé de type `classe` de la forme « X : Y₁, …, Yₖ », chaque Yᵢ est un hyponyme de
X : la tête y de Yᵢ a un sens sous le sens de la tête x de X. C'est la convention d'écriture d'Iconclass, déjà écrite par
FONDEMENTS § 3.2 (« « : » après une catégorie dont le terme est l'hyponyme », « other birds: dove »). Elle couvre les
gabarits « X (with NAME) », dont la clé remplit NAME, et les libellés de sœurs « <libellé du parent> : clé ». C'est ainsi
que « la place de la notation » (§ 4.2, point 4) impose un sens. L'ancêtre n'agit qu'à travers un en-tête dont le
libellé fait un classifieur. Hors de cette forme, la place n'est pas un classement attesté (§ 3, « hierarchie »).

**La table des sortes (une ressource de K, partagée avec l'étape 4).** Une sorte est un concept σ de K. Une **paire
disjointe** (σ, τ) est déclarée dans un module versionné de K (INTERPRETATIONS § 9.3, « module de contraintes »), avec
son fondement (question Q-B). Deux invariants, vérifiés au chargement, sans exception admise :
- **INV-S1 :** aucun concept de K n'est sous σ et sous τ (⊑ = clôture de `inclus`). Sur WordNet, parmi 15 sortes
  candidates (personne, animal, plante, artefact, nourriture, partie du corps, lieu, substance, objet naturel, sentiment,
  acte, événement, attribut, communication, groupe), 74 paires sur 105 passent (S5, S6). *Personne/animal*, *animal/plante*,
  *animal/nourriture*, *plante/nourriture* passent. *Entité physique/abstraction* ne passe pas (3 971 synsets sous les
  deux). *Artefact/groupe* non plus : *crown*, *crown of thorns*, *bouquet* sont sous les deux.
- **INV-S2 (cohérence d'une sorte) :** un concept s n'est réputé sous σ, pour une exclusion, que si les deux sources de
  WordNet s'accordent : la sorte que donne sa lexfile, quand elle en a une, est parmi les sortes que lui donne
  l'hyperonymie. Sinon, l'appartenance est **contestée** et n'exclut rien (SPECIFICATION_K § 3.3, 3 : « ne sert jamais à
  éliminer une interprétation »). Pourquoi cet invariant : 25G31(JUNIPER), « shrubs: juniper ». WordNet range
  *juniper* 111636566 (noun.plant) sous *cypress* 111630890, qui est le **bois** de cyprès, puis sous *wood*, *material*,
  *substance* (S7c). Sans INV-S2, la paire plante/substance exclut le genévrier, et le point est fixé à *retem*
  (112567490), un faux sens (S7). Avec INV-S2, le point reste ouvert. Parmi les 68 416 synsets nominaux dont la lexfile
  correspond à une sorte, 13 303 sont incohérents (S8). Beaucoup sont des taxons rangés dans noun.animal ou noun.plant. On y perd des exclusions, jamais la sûreté.

**La contrainte.** pts = {p_y, p_x} ; Interdits = { (s, t) : Disj(s, t) }, où Disj(s, t) vaut s'il existe une paire
déclarée (σ, τ) avec s sous σ et t sous τ, par des appartenances cohérentes (INV-S2).

**Condition exacte d'exclusion.** Une valeur s de p_y est exclue par C-cls si l'inventaire de p_x est clos et si, pour
tout t ∈ V(p_x), Disj(s, t). Si p_x est ouvert, ⊥_x supporte tout, et rien n'est exclu. Si X a plusieurs têtes reliées par
« , » ou « or » et que l'étape 1 ne les lit pas comme une apposition, la contrainte prend leur disjonction, plus faible :
s est exclue si elle est disjointe de **tous** les sens de **toutes** les têtes.

**Pourquoi c'est une exclusion démontrée.** P_cls donne i(p_y) ⊑ i(p_x). Si s est sous σ, t sous τ, et σ ⊓ τ = ⊥ (la
paire déclarée), alors s ⊑ t entraînerait s ⊑ σ ⊓ τ, donc s vide. Les concepts de K ne sont pas vides (postulat de K,
à déclarer avec la table). Donc (s, t) contredit P_cls. □ La preuve cite P_cls (l'instance : N, le libellé, son
empreinte), la paire (σ, τ) et son fondement, les chemins de s vers σ et de t vers τ, leurs faits `inclus`, la lexfile de
chacun, et la clôture de p_x.

**Contre-exemples connus, et ce que fait la règle.**
- **Polysémie régulière** : *apple* (fruit et nourriture), sous « fruits ». *edible fruit* est à la fois nourriture et
  partie de plante : aucune paire déclarée ne les sépare (INV-S1). Rien n'est exclu, le point reste ouvert. *quail* sous
  « birds » : *bird* a un sens de nourriture (la volaille), donc la viande n'est pas exclue (S6, S7). C'est juste.
- **Classifieur ambigu** : 25F23(WEASEL), « beasts of prey, predatory animals: weasel ». *beast* a un sens de personne
  (la brute) : le sens « personne sournoise » reste admis. Il ne tombe que si l'étape 1 lit les deux têtes comme une
  apposition (*predatory animal* est monosémique), ou par C-sœurs (§ 4.4).
- **Libellé figuré, allégorique, relationnel** : « symbols: lion », « attributes of X: Y », « parts of …: Y ». Le
  deux-points n'y est pas un classement. Disj(animal, communication) exclurait le sens animal de *lion*. P_cls ne
  s'applique donc qu'aux libellés que l'étape 1 type `classe`, jamais `attribut`, `concept` ou `genre` (FONDEMENTS § 3.2).
- **Classifieur modifié non subsectif** : « fabulous animals: … », « toy animals ». Un animal fabuleux n'est pas un animal
  (Kamp et Partee 1995 [non vérifiée]). P_cls ne s'applique qu'à un classifieur nu, ou à un groupe nominal qui est un
  concept de K. Un modificateur n'est admis que s'il est attesté subsectif (question Q-D).
- **Erreur de la ressource** : *juniper*, traité par INV-S2. Une erreur que les deux sources partagent passe. Le banc de
  contre-exemples (§ 7.3) la cherche.
- **Listes d'exemples** (« e.g. lute, viol ») : les exemples sont des hyponymes, P_cls tient.
- **« other X: Y »** : « other » est un mot grammatical. Le classifieur est X.

**Simulation (S6, en lecture).** Sur les 226 clés anglaises de gabarits qui ont au moins deux sens nominaux, avec la
table de 74 paires et INV-S2 : 18 fixées, 20 réduites mais ouvertes, 188 inchangées, 0 vide. Sans INV-S2 : 45 fixées ;
le même calcul fixe JUNIPER à *retem* (S7). L'échantillon des fixées (graine 5) me paraît juste : *rat*, *cricket*, *beetle*,
*bat*, *shark*, *mouse*, *seal* reçoivent l'animal, *willow* et *laurel* l'arbre.

**Non-application.** Tout libellé qui n'a pas la forme « X : Y » lue par l'étape 1 ; un X relationnel, figuré ou
modifié non subsectif ; un inventaire de x ouvert ; un s dont l'appartenance à la sorte est contestée.

### 4.4 C-sœurs, l'en-tête partagé

**La prémisse (P_pref).** Si le libellé de la sœur N est « <libellé de P> : clé », et que son préfixe est identique,
caractère pour caractère, au libellé de son parent P, les occurrences de l'en-tête dans N et dans P sont **la même
occurrence** : `meme_point(p_x^N, p_x^P, prefixe_herite(P))`. Ce n'est pas « même lemme, même sens ». C'est un même
texte, que la construction des libellés d'Iconclass recopie.

**La contrainte.** Elle n'a rien de nouveau : c'est C-cls pour chaque sœur, sur le point d'en-tête **partagé**. La
composante est une étoile : l'en-tête au centre, les clés des sœurs autour. Le filtrage d'arc propage :
1. une clé c n'a pour sens possibles que ceux qui sont compatibles avec un sens restant de l'en-tête ;
2. un sens t de l'en-tête n'est gardé que si chaque sœur a un sens compatible avec t. C'est ainsi que « les sœurs »
   agissent : elles restreignent l'en-tête, qui restreint chaque sœur.

**Condition exacte.** Les mêmes que C-cls. De plus, une sœur ne restreint l'en-tête que si l'inventaire de sa clé est
clos : une clé ouverte (⊥) supporte tout sens de l'en-tête. Un domaine restant n'est affirmé qu'avec un témoin (D5).

**Pourquoi c'est démontré.** Le filtrage d'arc ne retire que des valeurs sans support. Chaque retrait se justifie par
la liste des contraintes (une par sœur) qui le rendent sans support, avec leurs prémisses. Le vérificateur refait le
point fixe.

**Contre-exemples et risques.**
- **Sœurs hétérogènes, ou clé à inventaire faux.** Une seule sœur à inventaire clos mais faux (le bon sens manque à
  WordNet, un mauvais sens est présent) peut retirer le bon sens de l'en-tête. Le retrait se propage alors à toutes les
  sœurs : des faux sens en série, ou un domaine vide (une contradiction signalée, § 5.4). La prémisse fautive est la
  clôture de cet inventaire. Elle est citée, et la mesure (§ 8) la cherche. Chaque exclusion de l'en-tête rapporte, pour
  information et hors de toute preuve, le nombre de sœurs qui la fondent.
- **Clés hors de WordNet.** Sans ⊥, la première simulation a vidé toutes les familles où une clé n'a aucun sens
  (139 clés « sans témoin »). Avec ⊥ (D2), il n'y a plus aucune contradiction (S7). C'est la condition d'inventaire du
  § 3.2, appliquée à Δ.
- **Apposition lue comme une alternative** (« beasts of prey, predatory animals ») : la disjonction des têtes laisse
  « brute » soutenu par « predatory animal ». 25F23(WEASEL) reste ouvert. La lecture de l'apposition relève de l'étape 1.

**Simulation (S7).** 89 familles de gabarits à en-tête hérité, 580 sœurs, 208 clés à au moins deux sens nominaux. Avec
⊥ et INV-S2 : 20 fixées, 21 réduites, 167 inchangées, 0 famille sans témoin. Sans INV-S2 : 54 fixées, dont JUNIPER faux.

### 4.5 Ce qui reste hors des contraintes

- Les relations (prépositions) ont leurs points dans la table de la décision 35, hors de cette étape.
- Les verbes et les adjectifs suivent les mêmes définitions. P_cls ne vaut que pour des noms. C-trad vaut pour toute
  catégorie.
- Les noms propres sont des points d'identité (§ 5.2), non de sens.

### 4.6 Rectificatif du 24/12 : disjonction déclarée, clôture des inventaires, points muets

Ce rectificatif l'emporte sur les §§ 4.3 à 4.5 là où ils diffèrent.

- **Une paire disjointe n'exclut que si elle est un axiome de disjonction déclaré.** La liste commune avec le fil des
  principes (D22, `docs/PRINCIPES_INTERPRETATION.md` § 3.2, hypothèse H-SORTES) compte trois paires : personne/animal,
  personne/plante, animal/plante. INV-S1 et INV-S2 restent exigés pour elles. Les 71 autres paires qui passent INV-S1
  sont des **indices** : elles restent dans la table, avec le statut `indice`, et n'entraînent aucune exclusion. La
  raison : INV-S1 montre que les sens sont disjoints, pas qu'un même référent figuré ne peut être nommé par deux sortes.
  La représentation (une statue de Vénus), la matière (une couronne de laurier) et la personnification (la Mort) le
  démentent pour la plupart des paires.
- **Suspension par changement d'état.** Un axiome est suspendu pour un point dont le libellé, ou un libellé ancêtre,
  porte un verbe dont un sens est classé `verb.change` dans WordNet (métamorphoses : Daphné changée en laurier). La
  suspension est consignée dans la ressource, pas silencieuse.
- **La disjonction ne suffit pas : il faut un inventaire clos.** Une valeur n'est exclue par C-cls ou C-sœurs que si
  l'inventaire du mot qui la contredit est déclaré clos. K ne déclare aucune clôture. La clôture « noms anglais non
  vides » (K1) est une hypothèse de configuration, `hypothese(inventaire_non_atteste, …)`. Elle devient une prémisse
  certaine seulement par l'étape 3, quand deux ressources indépendantes s'accordent sur l'inventaire. Le premier calcul
  montre le risque : HELIOTROPE, au seul sens minéral dans WordNet, retire à tort le sens végétal de « flower » dans
  la famille 25G41.
- **Une contradiction ferme la composante.** Quand le filtrage vide un domaine, les valeurs restantes de la composante,
  `bot` compris, sont retirées au titre `ac(comp(C), [sans_temoin])`. Ce n'est pas une exclusion de compatibilité :
  INV-Δ4 ne la vise pas. La composante porte une `contradiction/3` et tous ses points sont `vide`.
- **Points muets, tranchés.** Une coordination (« and », « et ») dans le libellé entraîne l'abstention de C-cls et de
  C-sœurs pour ce libellé. `noun.object` n'est rattaché à aucune sorte. Les statuts négatifs suivent la définition 10.
  La borne de cas vaut B = 64. Les états sont ordonnés vide, fixe, inchangé, ouvert. Les têtes disjonctives s'écrivent
  `cls([X1,X2,…])`. Un retrait qui dépend de retraits antérieurs s'écrit `ac(comp(C),[Contrainte])`.

### 4.7 Rectificatif du 24/12 après-midi : principes 1.1, citation des liens, forme stricte

Ce rectificatif l'emporte sur les §§ 4.2 à 4.6 là où ils diffèrent. Il suit la fusion des principes 1.1
(`docs/PRINCIPES_INTERPRETATION.md`, PR #113) et la relecture contradictoire de l'analyse de Q-A.

- **Aucune paire de sortes n'exclut.** Les sortes ne font que préférer : la liste d'axiomes du § 4.6 est vide, toutes
  les paires de la table sont des `indice`. C-cls et C-sœurs ne produisent donc aucune exclusion. Ce qu'elles auraient
  retiré reste visible dans le rapport, compté comme indice. INV-S1 et INV-S2 restent contrôlés, parce que la table sert
  encore la préférence.
- **Une exclusion par C-trad cite les liens dont elle dépend.** Pour chaque arête de l'appariement utilisée, l'exclusion
  cite les faits `sens(fr, Mot, Synset)` (et leurs analogues anglais) qui créent l'arête. Chaque fait porte le statut que
  lui donne l'attestation (étape 3, règle d'accord en vigueur) : `atteste(Regle, Temoins)` ou
  `hypothese(lien_non_atteste, Source, [])`. Une exclusion n'est certaine que si tous ses liens cités sont attestés, en
  plus des autres prémisses. Le défaut, sans fichier d'attestation, est l'hypothèse.
- **Le graphe d'appariement contient tous les mots pleins du libellé,** dans toutes ses parties (« ~ », « - XX - »,
  parenthèses comprises). Une arête n'est vitale que dans ce graphe complet.
- **P_pref ne s'applique qu'à la forme stricte :** le libellé enfant est le libellé du parent, recopié caractère par
  caractère, suivi de « : » et d'une clé, sans autre ajout. Toute autre recopie donne des points distincts.
- **INV-Δ7 (pas de fusion dans une requête).** `meme_point/3` ne réunit jamais deux occurrences d'une même notation dans
  une même langue. Le chargeur refuse une ressource qui le fait.
- **Suspension par référent.** Une suspension (§ 4.6) vaut pour le point et pour tout point qui lui est identifié par
  C-trad, dans l'autre langue. Sans exclusion par les sortes, la règle n'a pas d'effet aujourd'hui ; elle reste écrite pour
  le jour où une autre contrainte de compatibilité serait admise.
- **Précisions de l'orchestrateur, après implémentation.** Un lien anglais `sens(en, Mot, Synset)` vient de la liste des
  mots du synset dans WordNet, qui définit ce sens : il garde le fondement `attestee` de K. Ce qui reste une hypothèse
  côté anglais est la complétude de l'inventaire (K1). La vitalité d'une arête dépend aussi de l'absence d'autres liens :
  cette absence est couverte par P_trad et par les clôtures citées, pas par les liens cités.
- **Arbitrages de l'orchestrateur, deuxième série (choix les plus prudents).**
  - *Mots pleins* : catégories NOUN, PROPN, VERB, ADJ, NUM, hors « other » / « autre ».
  - *Clé sans sens dans K* (« Andrew's cross ») : ses mots pleins sont des sommets du graphe d'appariement, comme les
    autres. Une arête n'est vitale que dans ce graphe. Ce choix retire des exclusions ; il n'en ajoute aucune.
  - *Clé à plusieurs parties* (« crane ~ derrick », parenthèse sur la clé) : la notation n'est pas lue (abstention de
    population, § 4.2, non-application). Aucun point, aucune exclusion.
  - *Plusieurs libellés dans une langue* (25G3(ORANGE-TREE) en français) : tous sont lus ; P_pref ne s'applique que si
    chacun a la forme stricte ; une arête n'est vitale que si elle l'est pour chacun.
  - *Fichier d'attestation sans assertion validée* : il est lu ; tous les liens restent en hypothèse. Ce n'est pas une
    erreur.
  - *Sommet sans point* : un mot plein qu'aucun atome n'emploie (mot d'une clé sans sens dans K, NUM, mot d'un second
    libellé) est un sommet du graphe d'appariement, pas un point. Il peut seulement rendre une arête non vitale ; il ne
    reçoit ni n'entraîne aucune exclusion. Une arête n'est vitale que si elle l'est dans le graphe complet et dans le
    graphe des seuls points.
  - *Plusieurs libellés dont les clés diffèrent* : abstention pour le point de clé de cette langue (aucun point, aucune
    exclusion), afin que le résultat ne dépende pas de l'ordre des libellés.
  - *Fichier d'attestation vide* (aucune assertion) : lu par le calcul et par le vérificateur ; tous les liens restent en
    hypothèse.
  - *Analyses des parenthèses* (`typage_parentheses.pl`) : elles entrent dans l'empreinte de la ressource.
- **Arbitrage de l'orchestrateur après la revue ciblée (choix le plus prudent).** Le mot d'un point ne masque jamais un
  jeton du graphe d'appariement. Chaque sommet porte l'union des sens de sa forme, de son lemme et du mot retenu pour le
  point. Un composé ne couvre ses jetons que s'il a au moins un sens dans K ; sinon ses jetons restent des sommets.
  Le vérificateur reconstruit les sommets depuis l'analyse du libellé, sans se fier au mot écrit dans la ressource.
  Les analyses des parenthèses (`typage_parentheses.pl`) sont une entrée, comme `libelles_lus.pl` : le vérificateur ne
  les refait pas (§ 3.3), et c'est une limite déclarée de son indépendance.
- **Arête de graphie.** Une arête qui n'existe que par la forme ou le lemme d'un jeton, et non par le mot retenu des
  deux points, concurrence les autres arêtes mais n'apparie pas (abstention ; 78 arêtes au 24/12). L'union des sens
  n'est pas monotone : une clé qui a un sens sous sa forme écrite couvre ses jetons et peut rendre une arête vitale
  (11D123(LORRAINE CROSS), 3 exclusions).
- **Arbitrages après la contre-vérification (choix les plus prudents).**
  - *Composé contigu* : un composé ne couvre que des jetons contigus du libellé. Un composé non contigu est refusé.
  - *Mot retenu d'un point* : c'est une fonction fixe de l'analyse, que le vérificateur recalcule : la forme ou le lemme
    du jeton, et pour l'anglais les formes de base de WordNet (morphologie de WordNet). Tout autre mot rend le point
    non conforme.
  - *Casse* : l'inventaire d'un mot est clos sans tenir compte de la casse. Les synsets d'un lemme à majuscule
    (*Cross*, *Litany*) appartiennent à l'inventaire du mot en minuscules, et réciproquement.
- **Fondements de Q-A, en configuration.** P_pref, P_cls et P_trad ont chacun leur fondement, `hypothese` par défaut,
  en attendant la décision de la propriétaire. Une recommandation lui est faite : P_pref et P_trad ensemble, sous les
  conditions ci-dessus, avec la clôture de l'inventaire anglais attestée et une mesure d'au moins 368 arêtes forcées
  sans faute avant toute activation. *Caduc le 25/12 pour P_trad* (Q-A, § 10.1) : la correspondance entre traductions
  n'est pas une identité, et P_trad ne peut devenir un postulat. P_pref seul devient un postulat, dans sa forme stricte.

### 4.8 Principe de robustesse : un retrait tient pour tous les choix admissibles de la ressource

Ce paragraphe l'emporte sur les arbitrages ponctuels du § 4.7 qui portent sur les sommets (arête de graphie, mot
retenu, casse, composés) ; il les remplace par une seule règle.

**Constat.** Chaque arbitrage ponctuel a ouvert une variante du même défaut. Unir des sens, ignorer la casse ou admettre
plusieurs mots pour un point ne sont pas des opérations monotones : un sens de plus peut absorber un concurrent et
rendre une arête vitale (25F23(BADGER) par le sens *Badger* ; 25G3(ACER) par le genre *Acer* ; « glasses » / « verre »
selon le mot retenu). La cause est commune : la ressource fait un choix que rien n'impose, et le retrait dépend de ce
choix.

**Règle.** Une lecture de la ressource est un choix, pour chaque jeton et chaque point, parmi les variantes admissibles :
- le mot retenu : la forme, le lemme ou, en anglais, une forme de base de WordNet ;
- l'inventaire : à casse exacte ou sans casse ;
- le découpage : un composé contigu qui a un sens dans K, ou ses jetons séparés.

Un retrait n'est admis que s'il est obtenu dans **chaque** lecture : le point fixe de la composante, calculé lecture
par lecture, retire la valeur dans toutes. Le domaine restant d'un point est l'**union** de ses domaines restants sur
les lectures. C'est la supervaluation appliquée aux choix de la ressource elle-même : ce qui n'est vrai que dans
certaines lectures n'est pas établi.

**Variantes admissibles, précisées (24/12 soir).**
- *Variante sans entrée.* Une variante (mot × casse) qui n'a aucun sens dans K n'est pas une lecture lexicale : c'est un
  échec de recherche, pas un sens possible. Elle ne compte pas dès qu'une autre variante du même jeton a un sens. Si
  aucune n'en a, le jeton garde une seule lecture, d'inventaire ouvert (⊥). La règle vaut pour la casse comme pour le
  mot.
- *Composé.* Toute suite contiguë de jetons dont la jonction (avec espace, trait d'union ou sans séparateur, sur les
  lemmes) est un lemme de K, de n'importe quelle catégorie (« strike a blow » compris), donne une variante de découpage.
  Ajouter une variante n'ajoute jamais de retrait : la définition large est la plus prudente.
- Une forme de base omise par le calcul (« kitchen-utensils » → « kitchen-utensil ») est un défaut du calcul.
- Conséquence acceptée : un point composé ne reçoit jamais de retrait, puisque la lecture en jetons séparés reste
  admissible.

**Précisions après la revue finale (24/12 soir).**
- *Formes de base anglaises* : l'union de toutes les règles de détachement de WordNet et de toutes ses listes
  d'exceptions (`*.exc`, adverbes compris), pour chaque catégorie cherchée. Une forme qui n'en donne qu'une dans la
  morphologie de WordNet en C peut en donner plusieurs ici : l'union est la définition prudente.
- *Exceptions au séparateur près (24/12, réserve de la PR 116).* Une forme et une entrée d'une liste d'exceptions se
  correspondent si elles sont égales une fois le trait d'union, l'espace et le trait de soulignement ramenés à un même
  séparateur, dans les deux sens (« men-of-war » trouve `men_of_war` ; « aides de camp » trouve `aide-de-camp`). Le calcul
  et le vérificateur appliquent la même comparaison.
- *Suffixe « -ful » (morphy).* Si la forme finit par « ful », on ôte « ful », on ramène le tronc à sa base par les
  exceptions ou par les règles, puis on remet « ful » (« teethful » → « toothful »).
- *Français* : outre la forme et le lemme de l'analyse, le singulier régulier (retrait d'un « s » ou d'un « x » final)
  est une variante admissible. Il se prend **de la forme et du lemme, chacun tel qu'écrit et en minuscules**
  (« Bandelettes » donne « Bandelette » et « bandelette »). Le calcul ne le prend aujourd'hui que de la forme : il doit
  être aligné (le vérificateur, plus large, est du côté sûr). Le lemme de l'analyse reste une entrée déclarée, comme
  l'analyse elle-même (§ 3.3). Un singulier reconstruit ne supprime pas la lecture sans entrée (§ 4.9.6).
- *Points identifiés* : des points réunis par `meme_point/3` font un seul choix de lecture.
- *Composition entre notations sœurs* : elle doit sur-approcher la lecture jointe. Retirer ⊥ d'un point partagé ne
  retire pas les concepts que ⊥ couvrait dans une sœur.

**Conséquences.**
- Le résultat ne dépend plus d'aucun choix de la ressource, et le vérificateur n'a plus à contrôler un choix : il
  énumère les lectures lui-même, depuis l'analyse du libellé, et refait le point fixe dans chacune.
- La règle est antitone : ajouter une variante admissible ne crée jamais de retrait.
- Le nombre de lectures est borné par notation ; au-delà de la borne B du § 5.2, la notation n'est pas lue.
- Les retraits contestés (BADGER, ACER, « glasses ») tombent si une lecture les évite. LORRAINE CROSS tombe aussi si la
  lecture à casse exacte ne l'obtient pas : c'est le prix de la prudence, accepté.

### 4.9 Rectificatif du 24/12 au soir : C-trad au voisinage, ⊥ français gardé, réserves de la PR 116

Ce rectificatif l'emporte sur les §§ 4.2, 4.7 et 4.8, sur INV-Δ4 et sur le § 5.3 (le transfert français) là où ils
diffèrent. Il répond au résultat négatif du § 8.1. Il est écrit par principe. Aucun cas de la mesure d'arrêt n'a été
lu pour l'écrire. La règle ne contient aucune exception par mot et n'emploie aucune sorte.

**Effet des arbitrages du 25/12 sur ce paragraphe** (détail au § 10.1) :
- **P_trad~ reste une hypothèse** (Q-A, option C) : c'est une convention sémantique sur les traductions, non une
  identité structurelle. Toute exclusion de C-trad la cite, de fondement `hypothese`. Elle ne devient jamais un postulat
  par la seule mesure de l'appariement.
- **La clôture du partenaire anglais n'est plus tenue** (Q-C) : T2~ ne filtre un point français que si p_u est clos.
  Hors d'un périmètre où la clôture anglaise est justifiée, p_u est ouvert, et par T1 C-trad n'exclut rien, dans aucun
  sens. Dans la ressource d'étude, la clôture K1 reste calculable comme une **hypothèse citée**
  (`hypothese(inventaire_non_atteste, …)`) ; elle ne rend aucune exclusion certaine.
- **⊥ français : confirmé** (Q-C, option A pour le français) : la règle 2 du § 4.9.5 tient.
- **La requalification est différée** (Q-G, option A, § 4.9.8) ; le recensement reste une mesure de réfutation.
- **La certification en V1** (§ 4.9.5, points 2 et 4) est corrigée : voir ci-dessous.

#### 4.9.1 La prémisse corrigée

P_trad supposait i(p_u) = i(p_v) : deux occurrences appariées désignent le même synset. Le § 8.1 la réfute. Un mot et sa
traduction désignent souvent deux synsets voisins : un niveau plus haut ou plus bas, un concept voisin du même champ, la
collection pour le membre. **P_trad~ :** quand u (en) et v (fr) expriment la même composante du sujet, le concept de v est
**voisin** de celui de u : i(p_v) ∈ N(i(p_u)), où N est la relation du § 4.9.2. Ce n'est plus une identité. C'est une
contrainte de **compatibilité**. C'est aussi la forme du principe `autre_langue` (P6) des principes 1.1 : une lecture sans
correspondant dans l'autre libellé, où le correspondant est voisin et non plus identique.

#### 4.9.2 Le voisinage N

**Notations** (WordNet 3.0 de la base, entre synsets d'une même catégorie, § 4.1) :
- x ⊏ y : y est un hyperonyme direct de x, ou la classe dont x est une instance (`hyp`, `ins`) ; ⊑ est la clôture
  réflexive et transitive de ⊏ ;
- M(x, y) : y est un membre, une partie ou une substance de x (`mm`, `mp`, `ms`) ; Mˢ = M ∪ M⁻¹ ;
- **H, les sommets exclus :** les synsets du fichier lexicographique `noun.Tops` (51 dans WordNet 3.0) et les racines,
  c'est-à-dire les synsets nominaux ou verbaux sans hyperonyme. H est défini par la structure déclarée de WordNet, sans
  liste ;
- Λ_k(x) : les synsets atteints depuis x par au plus k pas de ⊏ dans un seul sens, vers le haut ou vers le bas (x compris) ;
- Lat(x, y) : x ∉ H, y ∉ H, et soit Mˢ(x, y), soit ∃ a ∉ H tel que x ⊏ a et y ⊏ a (sœurs). Pour les adjectifs, qui n'ont
  pas d'hyperonymie : sim(x, y), sim(y, x), ou ∃ h tel que sim(h, x) et sim(h, y) (la même grappe).

**Définition.** t ∈ N(s) si et seulement si :
- **(N1, recouvrement)** ∃ z tel que z ⊑ s et z ⊑ t ; ou
- **(N2-N3, latéral relevé)** ∃ x ∈ Λ_k(s), ∃ y ∈ Λ_k(t) tels que Lat(x, y), avec **k = 1**.

| relation | principe de traduction | borne |
|---|---|---|
| N1 : hyperonymie et hyponymie transitives, descendant commun | Une traduction peut nommer le référent à un autre degré de généralité, par une lacune lexicale ou un grain différent des deux langues (*pinson* et *finch*). Un hyperonyme reste vrai du référent, un hyponyme le précise. Un descendant commun (l'héritage multiple) dit que les deux concepts peuvent avoir le même référent. | aucune : N1 passe par un descendant commun, jamais par un ancêtre commun |
| N2 : sœurs | Deux langues découpent un même champ lexical de deux façons. Un mot peut couvrir deux concepts voisins de l'autre langue, et la ressource le range sous l'un des deux (*crypt*, *vault*). | un parent direct commun, hors de H |
| N3 : membre, partie, substance | Une métonymie régulière, que les langues et les ressources ne lexicalisent pas du même côté : la collection et le membre (le taxon et l'organisme : *Crustacea*, *crustacean*), le tout et la partie, la matière et l'objet. | un pas, entre deux synsets hors de H |
| relèvement par Λ_1 | Les deux dérives se composent : une traduction peut être à la fois latérale et à un niveau voisin (le genre *Mustela* pour *weasel* ; le taxon d'une espèce pour le nom de la famille). | un niveau de chaque côté |

**Pourquoi N1 n'est pas borné.** Sans borne, N1 ne fait pas tout voisin. Pour un synset à héritage simple,
N1(s) = {t : t ⊑ s ou s ⊑ t} : ses ancêtres et ses descendants, pas ses cousins. Borner N1 retirerait les traductions
lointaines mais vraies (« objet » pour « vase »), et ce serait moins sûr.

**Pourquoi N2-N3 sont bornés (le risque d'effondrement).** Si l'on relève sans borne vers le haut, soit a un ancêtre
commun de s et de t. Prenons x, l'enfant de a au-dessus de s, et y, l'enfant de a au-dessus de t : ce sont deux sœurs
sous a, et N(s, t) vaut. Tout couple de synsets qui ont un ancêtre commun hors de H devient alors voisin. Avec H vide,
c'est tout couple de noms, par *entity*. La borne k = 1 et l'exclusion de H coupent ce chemin : un pas latéral, au plus
un niveau de relèvement de chaque côté, jamais par un sommet. Avec k = 1, les cousins germains (un grand-parent commun
hors de H) sont voisins ; les cousins issus de germains ne le sont pas.

**Pourquoi H.** Un sommet de `noun.Tops` ou une racine n'est pas un champ lexical : c'est une catégorie de l'ontologie
(« entité », « objet », « acte »). Pris pour pivot, il rendrait voisins des concepts sans rapport de traduction. H borne
seulement le voisinage. Il n'exclut rien par lui-même : aucune exclusion ne dit qu'un sens est d'une sorte disjointe d'une
autre (principes 1.1, § 3.2). Un synset de H reste voisin par N1.

**Pas de classes de voisinage.** N est réflexive et symétrique. Elle n'est pas transitive. Sa clôture transitive relie
tous les noms, puisque par N1 tout synset est sous *entity*. Des classes d'équivalence n'en feraient qu'une. On ne
quotiente donc rien : N se teste paire par paire.

**Paramètres.** La version de la ressource porte `voisinage(k(1), hauts(noun_tops, racines))`. Les relations `hyp`, `ins`,
`mm`, `mp`, `ms`, `sim` et `lexfile` de la base entrent dans l'empreinte `wordnet-H`. Ces paramètres sont fixés avant le
tirage du § 4.9.8. Ils ne se règlent jamais sur une mesure. Agrandir N (k plus grand, H plus petit) ne crée aucun retrait
à appariement fixé : c'est le sens sûr (§ 4.9.3).

#### 4.9.3 La contrainte, l'exclusion, la sûreté

- **Forme.** pts = {p_u, p_v} ; Interdits = {(s, t) : s et t des concepts, t ∉ N(s)}. Aucun couple qui contient ⊥ n'est
  interdit : c'est une contrainte de compatibilité (D3).
- **Condition exacte.** Une valeur t ∈ V_K(p_v) est exclue si p_u est clos et si t ∉ N(s) pour tout s ∈ R(p_u), dans
  chaque lecture (§ 4.8). Le symétrique vaut pour p_u si p_v est clos, ce qui n'arrive pas tant qu'aucune clôture
  française n'est déclarée selon CLO-26 (§ 4.9.5).
- **T1 reste vrai.** Si p_v est ouvert, (s, ⊥_v) est admis pour tout s : rien n'est exclu de p_u.
- **T2 est remplacé par T2~ (filtrage).** Si p_u est clos et p_v ouvert, au point fixe :
  R(p_v) = (V_K(p_v) ∩ N(R(p_u))) ∪ {⊥}, et R(p_u) ne change pas.
  *Preuve.* Une valeur t ∈ V_K(p_v) a un support si et seulement s'il existe s ∈ R(p_u) avec t ∈ N(s). ⊥_v a pour support
  (s, ⊥_v), qu'aucun couple interdit ne contient. Toute valeur s de p_u a ce même support. □
  Le domaine français n'est plus remplacé par l'anglais. Les sens anglais absents de WOLF ne deviennent pas des valeurs du
  point français : ils restent compris dans ⊥.
- **Jamais vide.** L'arête utilisée a un sens commun s₀ (§ 4.9.4). Comme s₀ ∈ N(s₀), s₀ garde un support, et ⊥ aussi.
  C-trad ne produit aucune contradiction.
- **Théorème T3 (sûreté sous P_trad~).** Supposons l'appariement juste, la clôture anglaise juste, et le concept voulu
  c_v de v voisin du concept voulu c_u de u. Alors c_v n'est pas exclu.
  *Preuve.* c_u ∈ V_K(p_u) = R(p_u), car rien n'est exclu côté anglais (T1, § 4.7). Si c_v ∈ V_K(p_v), le couple
  (c_u, c_v) est admis, et c_v a un support. Sinon, c_v est une instance de ⊥, qui n'est jamais exclu (§ 4.9.5). □
  C'est l'argument du principe : une traduction qui tombe à un autre niveau, ou à côté dans le champ, reste possible.
- **Antitonie en N.** À appariement fixé, agrandir N ne fait qu'ajouter des supports. Un retrait n'en naît jamais.
- **Ce qui reste hors de la garantie.** Une traduction hors de N : parmi les exemples nommés par la commande, *bitumen* et
  *asphalt* n'ont aucune relation de N ; on ne l'ajoute pas, ce serait régler la règle sur les cas. Un appariement faux.
  Une clôture anglaise fausse (K1).
- **Citation.** Elle ne change pas (§ 4.7, § 6.2), mais ajoute `voisinage(Version)`. L'absence de voisinage (t ∉ N(s)
  pour tout s) n'est pas une prémisse citée : le vérificateur la recalcule depuis les relations de WordNet de la base,
  comme il refait le point fixe.

#### 4.9.4 Le couplage biparti et les arêtes vitales

- **Le couplage porte toujours sur des occurrences.** Seule l'arête change. Pour chaque lecture, deux graphes ont les
  mêmes sommets (le graphe complet et le graphe des points, § 4.7) :
  - A⁼ : u et v sont reliés si c(u) = c(v) et s'ils ont un sens commun (§ 4.2) ;
  - A~ : u et v sont reliés si c(u) = c(v) et s'il existe s ∈ V(u) et t ∈ V(v) avec t ∈ N(s).

  A⁼ ⊆ A~, puisque N est réflexive.
- **Règle.** (u, v) est apparié si (u, v) ∈ A⁼ et si l'arête est vitale dans A⁼ **et** dans A~, chacun pris en graphe
  complet et en graphe des points, dans chaque lecture.
- **Pourquoi A~.** Sous P_trad~, deux occurrences de sens voisins peuvent se correspondre. Un concurrent voisin que A⁼
  ignore peut être la vraie traduction. La vitalité dans A⁼ seule n'établit donc plus l'appariement. Exemple de forme :
  dans « birds: finch » / « oiseaux : pinson », *finch* est voisin d'*oiseau* par N1, puisqu'une clé est l'hyponyme de
  son en-tête.
- **Pourquoi les deux graphes.** La vitalité n'est pas monotone en les arêtes. A⁼ = {u₁v₁, u₁v₂} n'a aucune arête
  vitale. Si l'on ajoute u₂v₂, le couplage maximum devient unique, et u₁v₁ devient vitale. Une arête vitale dans A~
  seulement ne serait appariée que par un concurrent inféré. Exiger les deux graphes, c'est la supervaluation du § 4.8
  sur deux lectures de « correspondance possible » : le lien attesté seul, ou le voisinage. Les retraits ne peuvent que
  diminuer par rapport à A⁼ seul. L'arête utilisée est une arête de A⁼ : ses liens cités restent ceux du § 4.7.
- **Effet, et le risque d'effondrement.** Sur la ressource actuelle (§ 4.9.7), 352 des 1 270 appariements restent vitaux
  dans A~. Avec N1 seul, 478 le restent : la perte vient surtout de N1. Sous la seule comparabilité, les arêtes
  concurrentes neuves passent par des ancêtres de profondeur 5 à 12 (1 634 des 1 779 arêtes incidentes ; profondeur 4 ou
  moins : 145 ; `regle_49/diagnostic_profondeur.pl`). Elles ne passent pas par les sommets : ce n'est pas un effondrement
  par le haut. C'est la structure des libellés : l'en-tête et la clé sont
  hyperonyme et hyponyme, et chacun est voisin de l'autre dans l'autre langue. Pour réparer cette perte, il faudrait
  aligner les libellés par leur structure (en-tête avec en-tête, clé avec clé). Ce serait une prémisse de forme, celle de
  l'étape 1 (§ 9), avec son propre statut (Q-A). Elle n'est pas spécifiée ici.

#### 4.9.5 ⊥ français (règle 2), et la certification en V1

- **Règle.** ⊥ n'est retiré d'aucun point. Il manque seulement à un domaine dont l'inventaire est clos (D2). Pour un point
  ouvert, C-trad ne fait que réduire les valeurs de K. Sous P_trad~, la règle découle de D3, puisque la contrainte est de
  compatibilité et qu'aucune n'interdit ⊥. **INV-Δ4 devient : aucune exclusion ne porte sur `bot`.**
- **L'attestation de complétude.** Un inventaire `sens(fr, c, w)` serait attesté complet si K portait
  `exhaustif(sens(fr, c, w))` avec un fondement certain. Il faudrait une source qui affirme, pour ce mot et cette
  catégorie, qu'il n'a aucun autre sens dans l'usage des libellés, avec sa provenance, ou une relecture humaine par mot.
  **Cette attestation n'existe pas.**
  - K n'en déclare aucune (`oedipamaas/k/README.md`).
  - L'attestation de l'étape 3 (`docs/ATTESTATION_ACCORD.md`) atteste des liens, « w peut vouloir dire s », jamais une
    absence.
  - L'accord exact de WOLF et de DBnary (option (B) de Q-C) ne l'atteste pas non plus : deux sources peuvent partager un
    manque. Le § 8.1 trouve quatre manques de WOLF sur 200 classes.

  Seule l'option (C) de Q-C, une relecture humaine, donnerait une attestation. Q-C reste à la propriétaire. En V1, le
  français garde donc ⊥ partout.
  *(25/12)* Q-C est tranchée : option (A) pour le français. ⊥ est gardé partout en V1 (lecture stricte ; question Q-C'
  du § 10.2).
  *(26/12)* CLO-26 tranche Q-C', selon une lecture du registre à confirmer par la propriétaire (§ 10.1, § 10.2) :
  une clôture française déclarée dans un périmètre explicite, justifiée, évaluée indépendamment et révisable est
  recevable. Aucune n'est déclarée : ⊥ reste dans tout point français tant qu'aucune ne l'est, et les points 1 à 5
  ci-dessous valent dans cette mesure.
- **Ce que cela implique pour la certification en V1.**
  1. Aucun point français n'est fixé. Tout point français a un cas ⊥, sans appui positif (§ 5.2). Une requête française
     n'a donc jamais tous ses cas `etablie`. Aucun code n'est `etabli` par un atome d'un libellé français. Au mieux, il
     est `conditionnel`, de couverture h = `choix(p, R(p) \ {⊥})` et de nature `lecture(sens)`.
  2. L'anglais ne change pas, par T1, et parce qu'aucune contrainte de sortes n'exclut (§ 4.7). Ses certificats dépendent
     de K1, une hypothèse (§ 5.5) : rien n'est `etabli` par un libellé anglais tant que K1 n'est pas attestée.
  3. Les retraits de C-trad n'entrent donc dans aucun code `etabli` en V1. Ils réduisent le nombre de cas français et la
     couverture h. Leurs prémisses (P_trad~, K1, les liens WOLF) sont des hypothèses.
  4. Une description française ne pourrait aller jusqu'à `etabli` que par une requête dont les atomes sont des nœuds
     anglais. La chaîne du noyau distingue déjà la langue du texte de celle de la requête (NOYAU 0.4, § 6). C'est la
     question Q-F (§ 10).
     *Corrigé le 25/12.* Ce point est **incomplet, et sa conclusion est fausse** : il ne regarde que le côté Δ. Côté D,
     le lien positif R1 du noyau (NOYAU_0_4 § 3.2) porte l'hypothèse `sens_inventorie(O, W)` tant que
     `exhaustif(sens(fr, Cat, W))` n'est pas certain pour le mot W de la description. En termes de supervaluation, le
     point du mot français de D garde ⊥, et sous ⊥ aucun lien n'existe. Une requête faite de nœuds anglais ne lève donc
     pas l'obstacle : elle ne fait que le déplacer du libellé vers la description. **Sans clôture d'un inventaire
     français, aucun code n'est `etabli` pour une description française**, quelle que soit la version du libellé
     employée. C'est le théorème T4 de `docs/ARCHITECTURE_MULTILINGUE.md` (§ 5), qui examine aussi les contre-exemples
     possibles.
  5. *(25/12)* Le point 2 vaut aussi, désormais, sans attendre l'étape 3 : par Q-C, K1 n'est pas une prémisse
     certaine tant qu'aucun périmètre de clôture anglaise n'est justifié. Rien n'est `etabli` par un libellé anglais,
     ni pour une description anglaise (côté D, la même hypothèse `sens_inventorie` vaut en anglais), avant une telle
     justification.

#### 4.9.6 Les trois réserves de la contre-revue de la PR 116

1. **Un singulier reconstruit ne remplace pas ⊥.**
   - *Règle.* Prenons une variante obtenue par une règle de détachement, sans contrôle de la flexion : le singulier
     régulier français, ou une règle de détachement de morphy en anglais. Elle ne supprime pas la lecture sans entrée. Si
     les seules variantes d'un jeton qui ont un sens dans K sont de cette espèce, le jeton garde aussi la lecture
     d'inventaire ouvert, sans aucun sens.
   - *Ce qui supprime encore la lecture sans entrée.* Les listes d'exceptions de WordNet, qui sont des faits lexicaux, et
     le lemme de l'analyse, une entrée déclarée (§ 3.3), comme aujourd'hui.
   - *Principe.* Une règle de détachement fait une hypothèse sur la forme : ôter « -s » peut donner un autre mot. Selon
     le § 4.8, une hypothèse ajoute une lecture, elle n'en retire aucune.
   - *Effet.* Sous la règle 2, l'effet sur le point lui-même est nul, puisque ⊥ est gardé. Il compte pour le graphe
     d'appariement, où un sommet doté de sens peut rendre une arête vitale.
   - C'est l'option (a) de la contre-revue, étendue à l'anglais par le même principe.
2. **Les exceptions de morphy se comparent au séparateur près.** C'est écrit au § 4.8, avec le suffixe « -ful » et le
   singulier français dans chaque casse.
3. **Un test de F1 côté calcul (exigence de test).** Un test plunit de la composition des notations sœurs du calcul
   (`resoudre_familles/4`, et les écrits de `contraintes.pl`), écrit d'après le § 6.2 par un autre agent que
   l'implémenteur, doit contrôler les points suivants.
   - *Propriété.* Toute exclusion produite pour une famille est une exclusion dans chaque lecture jointe, énumérée
     exhaustivement. Le test porte sur des familles tirées au hasard, avec des graines fixes écrites dans le test et au
     moins 1 000 essais : 2 ou 3 notations, des en-têtes partagés, des inventaires ouverts et clos, des points
     identifiés, une ou deux lectures par notation.
   - *Non-régression.* Il rejoue, en cas déterministe, le contre-exemple de composition de la revue finale.
   - *Sensibilité.* Il échoue sur 8983d90f. Ce contrôle est documenté une fois, il n'entre pas dans la CI.
   - Aucun attendu n'est tiré d'une sortie du calcul.

#### 4.9.7 Effet estimé sur la ressource actuelle

Estimation sur `campagnes_2412/etape2/base_typage/typage_libelles.pl` (ressource du 24/12, 3 589 exclusions, toutes
C-trad et françaises : 1 063 de ⊥, 2 526 de concepts), avec WordNet en Prolog (`/home/user/donnees/prolog/`). Le script est
hors du dépôt : `campagnes_2412/etape2/regle_49/estimer_49.pl` ; ses résultats sont dans `resultats_49.txt`. C'est une
**estimation, pas le calcul**, sur trois points :
- le domaine du partenaire est l'union de ses lectures ; comme N distribue sur l'union, le test de voisinage est exact
  pour un partenaire unique ;
- la vitalité dans A~ est recalculée sur le graphe des seuls points, avec les domaines initiaux, sans les sommets sans
  point ni les lectures séparées ; à l'identité, ce graphe redonne 1 267 des 1 270 appariements de la ressource ;
- une exclusion qui cite l'inventaire français d'une lecture (la valeur hors de l'inventaire, avec un retrait de ⊥) tombe
  par la règle 2.

| ce qui tombe, ou survit (règle : k = 1, H exclu) | exclusions |
|---|---|
| ⊥ retiré, gardé par la règle 2 | 1 063 |
| concept dont le retrait dépendait d'un retrait de ⊥ dans une lecture (règle 2) | 54 |
| concept voisin d'un sens anglais gardé (règle 1) | 953 |
| concept dont l'appariement n'est plus vital dans A~ (§ 4.9.4) | 1 369 |
| **survivent** | **150 sur 3 589** |

Sans le changement d'appariement (A⁼ seul), 1 519 exclusions survivraient. Avec la seule règle 2, 2 472 survivraient.

**Sensibilité (fixée avant le tirage, publiée pour information) :**

| variante | survivent | appariements vitaux dans A~ |
|---|---|---|
| N1 sans héritage multiple (comparabilité seule) | 332 | 488 |
| N1 | 325 | 478 |
| N1 + sœurs, k = 0 | 220 | 429 |
| N1 + sœurs + membre, partie, substance, k = 0 | 214 | 417 |
| **règle : k = 1, H exclu** | **150** | **352** |
| k = 2, H exclu | 86 | 257 |
| k = 1, H non exclu | 134 | 343 |

Les paires nommées par la commande sont dans N, sauf *bitumen* et *asphalt* : *finch* et *chaffinch* ; *crustacean* et
*Crustacea* ; *crypt* et *vault* ; *rope* et *cord* ; *weasel* et le genre *Mustela* (`controle_exemples.pl`).

**Domaines après les règles 1 et 2** (points de la ressource) :

| langue | fixés | ouverts et réduits (atomes neufs) | inchangés | vides |
|---|---|---|---|---|
| en | 591 (monosémies closes) | 0 | 1 675 | 0 |
| fr | 0 (avant : 273) | 59 (avant : 790 ouverts) | 2 135, ⊥ compris (avant : 1 131) | 0 |

Les 59 points réduits gardent de 1 à 16 valeurs de K, plus ⊥ (1 : 8 ; 2 : 17 ; 3 : 10 ; 4 à 10 : 13 ; 13 : 2 ; 16 : 9).
Ils forment environ 38 classes de décision. À 29 d'entre eux, la règle 1 garde au moins un voisin que l'identité aurait
retiré.

*(25/12, Q-C.)* Les 591 points anglais « fixés » ne le sont que sous l'hypothèse K1. Sans périmètre de clôture
justifié, chacun a pour domaine {s, ⊥} : il est ouvert, et ses cas comptent un cas ⊥ sans appui positif.

#### 4.9.8 La mesure de requalification

- **Ressource.** Elle est recalculée selon les §§ 4.9.2 à 4.9.6, puis vérifiée. La graine est écrite avant ce calcul.
- **Population, unité, jugement, erreur, critère.** Ce sont ceux du § 8, sans changement : les atomes neufs, la classe
  de décision, deux annotateurs à l'aveugle et un arbitre, J ⊄ R, au plus 4 faux sur 200. La lecture indulgente est
  publiée à côté.
- **Exclusions du tirage**, déclarées avant lui. Une classe est exclue si l'une de ses notations l'est.
  - Les notations des 200 cas déjà vus : la colonne `notation` de `mesure_arret/cle/cle.tsv`, lue seule, par `cut`
    (189 notations distinctes, copiées dans `regle_49/notations_vues_mesure_arret.txt`).
  - Les exclusions du § 8 : les sondes, leurs échantillons, le BCE-Δ.
  - Les notations vues pendant l'écriture de ce paragraphe : 33, dans `regle_49/notations_vues_conception_49.txt`.
- **Strates**, déclarées avant le tirage. La strate des fixés du § 8 est vide, puisque aucun point français n'est fixé
  (§ 4.9.5) ; la règle du § 8 la fait compléter par les ouverts. Les ouverts se divisent en deux strates de 100 :
  - **« voisins gardés »** : une classe dont un point garde, par la règle 1, une valeur que l'identité aurait retirée ;
  - **« autres »** : le reste.

  Une strate de moins de 100 classes est prise en entier, et l'autre complète. La strate « voisins gardés » éprouve la
  règle là où l'ancienne a échoué : les valeurs qui y restent exclues sont celles que la règle juge sans voisin. On publie
  aussi, sans que cela décide, la part des classes de cette strate dont J contient un voisin gardé.
- **Ce que donne l'estimation, et pourquoi elle bloque.** Après les exclusions, il resterait environ **35 points en
  22 classes**, dont 13 « voisins gardés ». La population compte moins de 200 classes : c'est un recensement, au niveau A.
  Or, avec n classes et zéro faute, la borne inférieure unilatérale de Clopper-Pearson à 95 % vaut 0,05^(1/n). Elle
  n'atteint 0,95 qu'à partir de n = 59 (à partir de 72 en bilatéral). Avec 22 classes, elle vaut au plus 0,873. **Sur
  cette ressource, la requalification ne peut pas atteindre le critère, même sans aucune faute.** Le critère ne se
  modifie pas. C'est la question Q-G (§ 10).
- **Décision du 25/12 (Q-G, option A).** La qualification est différée jusqu'à une population suffisante (au moins
  59 classes, au niveau A, en unilatéral). Le critère ne s'abaisse pas. Le recensement des 22 classes peut être fait
  comme mesure de réfutation : une faute réfute la règle, zéro faute ne la qualifie pas. Les deux sources d'une
  population suffisante restent celles de l'option (A) : la ressource de toutes les notations après l'étape 1, ou
  l'alignement par la structure (§ 4.9.4). Par Q-C, un retrait n'existe en outre que si la clôture du partenaire anglais
  est déclarée, même comme hypothèse citée (§ 4.9, effet des arbitrages).

#### 4.9.9 Ressource, vérificateur, tests

- **Ressource**, en version 4 :
  - `appariement(N, Pen, Pfr, vitale(AretesEgal, AretesVoisinage))` ;
  - la contrainte d'une exclusion reste `trad(P2)`, et ses prémisses ajoutent `voisinage(Version)` ;
  - aucune exclusion ne porte sur `bot`, et le chargeur refuse une ressource qui en a une.
- **Vérificateur.** Il est indépendant (§ 6.3). Il recalcule H, Λ_1 et N depuis les relations de la base, et les deux
  graphes avec leur vitalité, lecture par lecture. Il refuse une exclusion dont la valeur a un voisin dans le domaine
  restant du partenaire.
- **Propriétés**, sur des K construits d'après la spécification :
  - N est réflexive et symétrique ;
  - T2~ est exact ;
  - T3 : une valeur voisine n'est jamais exclue. Le test couvre un voisin de chaque espèce : un hyponyme à trois
    niveaux, un hyperonyme, un descendant commun, une sœur, un holonyme de membre, une partie, une substance, un holonyme
    d'un hyponyme (k = 1), un cousin germain ;
  - une valeur sans voisin est exclue : un cousin issu de germain, ou une sœur sous un sommet de H ;
  - l'antitonie en N, à appariement fixé ;
  - la vitalité exigée dans les deux graphes, avec le contre-exemple u₁v₁ du § 4.9.4 ;
  - l'échange des langues (M1).
- **Mutants** que le vérificateur doit refuser :
  - un retrait de ⊥ français ;
  - l'exclusion d'une sœur, d'un holonyme de membre, d'un cousin germain ;
  - un appariement vital dans A⁼ seulement ;
  - une arête vitale dans A~ seulement, présentée comme appariée ;
  - une lecture sans entrée supprimée par un singulier reconstruit.

## 5. Ce que vaut l'atome après élimination (question 3)

### 5.1 Trois choses séparées

| | ce que c'est | où on le lit |
|---|---|---|
| **valeur de Belnap** | dans un cas (une valeur par point de Δ) et une interprétation de D, la valeur de la requête par substitution | le noyau, cas par cas, inchangé |
| **robustesse** | le profil sur I_Δ × I_D : les cas de Δ et, dans chacun, les classes du noyau | la couche Iconclass, par la table du § 5.2 |
| **certification** | chaque cas certifié par le noyau et son vérificateur, **et** chaque exclusion qui a réduit les domaines refaite par le vérificateur de typage, avec des prémisses certaines | § 5.3 |

**La validité d'une dérivation positive** dans un cas (une substitution de valeur V) ne dépend pas des prémisses des
exclusions. **Sa certification**, si. Un appui négatif n'intervient jamais dans une exclusion de Δ (D7). Il compte dans
la valeur de Belnap de chaque cas, comme aujourd'hui.

### 5.2 Les cas, et le statut d'un code

Soit Q_N la suffisante, a₁, …, a_m ses atomes lexicaux, p_j le point de a_j. Les valeurs restantes donnent les cas :
une affectation ν ∈ ∏ R(p_j), avec ν(p) = ν(p') si `meme_point(p, p')`. Q_ν remplace `type(X, w(p_j))` par
`type(X, ν(p_j))` (un nœud de concept ; de même pour `evenement` et `propriete`). Sous ⊥, l'atome n'a ni lien ni
négation (§ 3.2 : « sous ⊥, aucun lien et aucune négation »). *Corrigé le 26/12* : la version précédente en tirait un
cas « sans appui positif ni négatif », sans appel au noyau. C'est faux de deux façons. Dans une requête à `ou`, un autre
disjoint reste prouvable : on retire seulement les sélections qui contiennent l'atome ⊥, et le cas n'a aucun appui
positif, sans appel, que si toutes le contiennent (`docs/ARCHITECTURE_MULTILINGUE.md`, § 4). Dans une conjonction, un
autre atome peut être nié : la partie négative du cas n'est pas nulle en général ; elle n'est pas calculée, puisqu'elle
ne sert à aucun statut (même document, § 3.3 et § 4).

*Révisé le 26/12.* Le statut d'un code est celui de `docs/ARCHITECTURE_MULTILINGUE.md`, § 4, dont le tableau ci-dessous
est le cas d'une seule version. Un cas « négatif » y est une réfutation **locale** du noyau, pour des référents (NOYAU
§ 4.4) ; il ne fonde ni `divergent` ni un statut négatif du code (D1 de `docs/LANGAGE_REFERENCE.md`, § 3.13), et il est
rapporté. Un code n'a donc jamais de statut négatif, divergent ni contradictoire par ses libellés ; le tableau est
réécrit en ce sens (contre-vérification de la PR #138, N1).

| état des points de Q_N | requête au noyau | statut du code (couche Iconclass) |
|---|---|---|
| tous fixés | un seul cas | celui que donne la part positive du noyau sur ce cas (`docs/ARCHITECTURE_MULTILINGUE.md`, § 4), sous réserve du § 5.3 ; une réfutation du noyau est rapportée et ne donne jamais `ecartee` (sous (A), un cas réfuté sans part positive donne `inconnue`) ; un `contradictoire` du noyau est projeté en `non_certifiee`, avec la contradiction citée comme telle (même document, § 8) |
| au moins un ouvert | un appel par cas, dans l'ordre standard des affectations (aucun classement) | `etabli` ssi tous les cas sont `etablie` ; `conditionnel` (couverture totale) ssi tous sont `etablie` ou `etablie_sous_hypotheses`, avec les hypothèses de chaque cas, par nature ; `conditionnel` (couverture h) si au moins un cas est positif, quelles que soient les réfutations des autres cas, avec h = `choix(p, W)`, de nature `lecture(sens)` ; `incomplet` si un cas l'est ; sinon, selon la définition 10 appliquée aux seules parts positives (`inconnue`, `non_certifie`, `sans_suffisante`). Jamais `divergent`, `contradictoire` ni un statut négatif : les réfutations des cas sont rapportées |
| un point vide | aucun | `aucune_interpretation` (ligne 1) : ni certifié ni réfuté ; la sortie cite les contraintes qui vident la composante |
| un point absent de la ressource | le lemme, pour diagnostic seulement | au plus `conditionnel`, raison `point_non_ferme(p)` : la décision 3 retire l'union du lemme ; elle ne peut plus certifier |
| plus de B cas | aucun | `incomplet`, raison `borne_des_cas(B)` ; B est déclaré dans la version de la ressource ; jamais un choix |

- **Exactitude.** Les cas réalisent la supervaluation sur Δ (∀ν ∃σ, une preuve par cas, § 5.5). La conjonction des
  lectures (« la rencontre », FONDEMENTS § 3.2, A3) en est une approximation sûre pour la certification positive
  (∃σ ∀ν). Elle est fausse pour la réfutation : elle rendrait `ecartee` un profil `divergent`. Elle n'est donc pas
  employée.
- **L'index** (§ 3.6) retient N si l'une des valeurs restantes peut l'établir.
- **La politique de préférence** n'est pas appelée. L'ordre des cas est l'ordre standard des termes. POLITIQUE_PREFERENCE
  § 4.2 reste vrai : un seul point d'appel, dans le noyau ; le rang n'est lu que par `preference.pl`.

### 5.3 Un sens restant : terme, fondement, hypothèse, certification

- **Le terme de requête** est `type(X, s)`, s un nœud de K.
- **Le fondement** est le certificat du point : son domaine initial (les faits `sens/4` du mot et la clôture de
  l'inventaire), ses exclusions (contrainte, prémisses) et le témoin de sa composante.
- **Les hypothèses citées.** Chaque prémisse non certaine du certificat devient, au niveau du code,
  `hyp(Nature, connaissance(Premisse, Prov, Cond))`, de la nature de son fondement (`connaissance_non_attestee` ou
  `connaissance_contestee`, NOYAU_0_4 § 2). La nature est fixée à la naissance (règle de conservation, § 3.5).
- **La certification change ainsi.** Le fait `sens(LQ, Cat, w, s)` disparaît du chemin du noyau, puisque le nœud est
  donné. Son contenu passe dans le certificat. Pour le français, l'hypothèse WOLF sur le mot du libellé est remplacée par
  les prémisses du transfert : l'appariement, la clôture et les faits du point anglais. Un code est `etabli` seulement si
  le noyau certifie le cas et si toutes les prémisses du certificat sont certaines.
- **Une monosémie** est un sens restant sans exclusion. Son certificat ne contient que la clôture de l'inventaire.

### 5.4 Zéro sens restant

- Le domaine vide (ou une composante sans témoin) est une **contradiction entre des prémisses** : I_Δ = ∅ sur la
  composante. Ce n'est pas une valeur B : B est un excès d'information dans une interprétation ; ici, aucune
  interprétation n'existe.
- On n'y revient jamais à l'union du lemme, ni au domaine initial. Le code n'est ni certifié, ni réfuté
  (`aucune_interpretation`). La composante entre dans un registre des contradictions (`contradiction(Composante,
  Contraintes, Premisses)`).
- **Diagnostic.** Une prémisse est fausse : une clôture d'inventaire, une instance de P_cls, une paire de sortes, un
  appariement. Corriger une prémisse se fait par principe (le domaine d'un postulat, SPECIFICATION_K § 2.5), jamais d'après
  une mesure du moteur, et se requalifie sur un tirage neuf.

### 5.5 Ce qui est attesté, ce qui est une hypothèse de compilation, et ce que l'étape 2 attend de l'étape 3

| prémisse | aujourd'hui | ce que l'étape 3 doit dire | après les arbitrages du 25/12 (§ 10.1) |
|---|---|---|---|
| `sens/4` anglais (WordNet) | `attestee` | rien | inchangé : WordNet atteste qu'un mot **peut** désigner un synset (ATT-25), rien sur le sens en contexte |
| `exhaustif(sens(en, n, w))` | absent | la proposition K1 (INTERPRETATIONS § 3.2) : WordNet, noms communs | **Q-C** : K1 n'est plus une proposition tenue. Une clôture n'est certaine que justifiée dans un périmètre explicite (langue, catégorie, lemmes, usage). Hors périmètre : `hypothese(inventaire_non_atteste, …)`, citée. Aucun périmètre n'est justifié au 25/12 ; la mesure de la PR #126 la réfute sur le sien (§ 10.1, Q-C) |
| `exhaustif(sens(fr, …))` | absent | quand un inventaire français est clos (Q-C) ; sans cela, C-trad n'élimine aucun sens anglais (T1) | **Q-C, option A, et CLO-26** : aucune clôture n'est déclarée au 26/12 ; une clôture déclarée dans un périmètre explicite et évalué indépendamment est recevable (CLO-26, qui tranche Q-C' selon une lecture du registre à confirmer par la propriétaire, § 10.2). L'accord de WOLF et de DBnary ne fonde pas une clôture certaine ; il peut fonder une hypothèse de clôture citée, qui ne certifie rien, comme K1 pour l'anglais |
| hyperonymie WordNet (`inclus`) | `attestee` (hiérarchie interne) | rien ; INV-S2 traite les désaccords internes | inchangé |
| paires de sortes disjointes | à déclarer | Q-B | **Q-B, option C** : aucune table d'exclusion. La table reste une ressource de **préférence** (`indice`), contrôlée par INV-S1 et INV-S2 |
| P_pref (instances) | hypothèse de compilation | Q-A | **postulat de référence** (SPECIFICATION_K § 2.5, INV-P1), limité à la forme stricte du § 4.7 |
| P_cls (instances) | hypothèse de compilation | Q-A | **hypothèse** (convention sémantique d'Iconclass) ; ne sert qu'aux préférences, puisque aucune sorte n'exclut |
| P_trad (identité) | hypothèse de compilation | Q-A | **écartée** : réfutée (§ 8.1), et la correspondance entre traductions n'est pas une identité |
| P_trad~ (voisinage, § 4.9.1) | — | — | **hypothèse**, citée par toute exclusion de C-trad ; retraits différés (Q-G) |
| les arêtes d'appariement (WOLF, DBnary) | `hypothese` | ce qui atteste un lien lexical français | inchangé ; un lien attesté par accord (PR #126) est une équivalence de traduction entre mots, jamais un rattachement au concept (§ 10.1, Q-C) |
| fidélité d'une version du libellé | implicite (l'anglais) | — | **nouvelle prémisse explicite**, par version et par cas : une relation typée au concept (équivalente, incomplète, plus générale, plus spécifique, erronée, absente), hypothèse par défaut, attestée sinon (`docs/ARCHITECTURE_MULTILINGUE.md`, § 3 ; Q-H tranchée le 26/12, § 10.1) |

L'étape 2 ne préjuge d'aucune de ces réponses. Elle calcule les domaines et cite les prémisses avec le fondement que K
leur donne. Le jour où une prémisse devient certaine, les certificats le deviennent, sans recalcul des exclusions.

## 6. La représentation (question 4)

### 6.1 Les couches

| couche | contenu | langage |
|---|---|---|
| K (générique) | la table des sortes (`sorte/2`, `paire_disjointe/3` avec fondement), INV-S1, INV-S2, le postulat de non-vacuité des concepts | Prolog, dans la configuration de K |
| moteur générique, hors du noyau | les points, les domaines avec ⊥, les contraintes (identité, compatibilité de sortes), le filtrage d'arc, le témoin, l'appariement par couplage maximum, l'expansion en cas et l'agrégation du § 5.2 | Prolog, un module sans aucun mot d'Iconclass |
| adaptateur Iconclass | les instances des prémisses : les points d'un libellé (ancres de l'étape 1), P_cls (forme « X : Y » du type `classe`), P_pref (préfixe hérité), les deux libellés d'une notation | Prolog, dans l'adaptateur de l'étape 1 |
| noyau, vérificateur | inchangés | — |

### 6.2 La ressource `BASE/typage_libelles.pl`

Produite une fois, hors ligne, par `swipl outils/typage/calculer_typage.pl BASE` (nom provisoire, à fixer avec l'étape 1 ;
K est celui de la base et de la table des sortes ; `--config=F` change la configuration). Lue
par chargement contrôlé, comme `definitions_index.pl`. Faits (termes clos, écrits avec quotation, triés) :

```prolog
:- module(typage_libelles, [version_typage/1, point/6, domaine_initial/3, exclusion/4, domaine/3,
                            meme_point/3, appariement/4, temoin/2, premisse/2, contradiction/3, suspension/3]).
version_typage(v(Version, empreintes(Entrees), borne_cas(B))).
    % Entrees : [iconclass-H, wordnet-H, k-H, sortes-H, definitions_index-H, code-H, parentheses-H]
point(P, N, L, Ancre, Cat, Mot).          % P = p(N, L, Ancre), canonique ; formes d'ancre ci-dessous (§ 4.7)
domaine_initial(P, Valeurs, Inventaire).  % Valeurs triées ; bot si ouvert ; Inventaire = clos(Fondement) | ouvert
exclusion(P, V, Contrainte, Premisses).   % Contrainte = cat | trad(P2) | cls(P2) | ac(Comp, Supports)
                                          % | lectures([C1, C2, …]) : selon les lectures (§ 4.8)
domaine(P, Restant, Etat).                % Etat = fixe | ouvert | vide | inchange
meme_point(P1, P2, prefixe_herite(Parent)).
appariement(N, Pen, Pfr, vitale(Aretes)). % l'arête est dans tout couplage maximum ; Aretes : le graphe A_N
temoin(Comp, Affectation).                % une affectation complète admissible
premisse(Pr, Fondement).                  % attestee(Prov) | atteste(Regle, Temoins) | postulat(Id, Prov)
                                          % | hypothese(Nature, Prov, Cond)
contradiction(Comp, Contraintes, Premisses).
suspension(P, cls(Q), Verbes).            % axiome suspendu (§ 4.6) pour la contrainte entre P et Q (cls([Q1,Q2,…]) si têtes
                                          % disjonctives) ; Verbes = [verbe_de_changement(Notation, Langue, Mot, Synset)],
                                          % Notation : celle du point ou un ancêtre, dont le libellé porte le verbe
```

- **Table des sortes et statuts (§§ 4.6 et 4.7).** Le fichier de la table déclare chaque paire par
  `paire_declaree(A, B, axiome|indice)` ; la liste d'axiomes est vide : le chargement refuse tout axiome. La table est en
  version `wordnet30-1.1`. `k_sortes` exporte `paire_disjointe/3` (les axiomes : les seules paires qui excluent), `paire_indice/3`, `disjoints/3` (axiomes) et
  `disjoints_avec_indices/3` (diagnostic seulement).
- **Suspensions.** Une contrainte suspendue n'est pas posée au filtrage ; elle est consignée par `suspension/3`, un fait
  par point de la contrainte. Le verbe est un mot étiqueté `VERB` par l'analyse, dans le libellé de la langue du point ou
  dans ses parenthèses (§ 4.7). Une suspension par référent (§ 4.7) est consignée avec les verbes de l'autre langue : la
  `Langue` d'un `verbe_de_changement/4` peut donc différer de celle du point. Quand la langue du partenaire ne pose pas la
  contrainte (en-tête français non hérité), la suspension y est consignée avec la contrainte vue par les partenaires. Sans
  axiome, les contraintes `cls` ne sont pas posées ; les suspensions restent consignées.
- **Écriture.** `ecrire_ressource/2` reçoit `ressource/11`, la liste des suspensions en dernier. La version de la
  ressource est 3.
- **Ancres (§ 4.7).** `p_S_I` : phrase `S`, mot `I` de la partie 1 ; `rR_S_I` : de la partie `R`, `R ≥ 2` ;
  `mR_K_S_I` : de la `K`-ième marque de la partie `R` (texte entre parenthèses).
- **Parenthèses.** La commande écrit aussi `BASE/typage_parentheses.pl` (module `typage_parentheses`), faits
  `parenthese(N, L, R, K, Texte, Phrases)` : les analyses, par UDPipe 1 sans syntaxe (catégories et lemmes), des textes
  des marques `facultatif`, `exclusion`, `exemple`, `alternative`, `qualificatif`, `type`, `variante` et `nom`, que
  `libelles_lus` n'analyse pas. Les marques sans texte sont comptées au rapport. La commande exige donc UDPipe ; son
  binaire et ses modèles entrent dans l'empreinte. Le fichier `typage_parentheses.pl` lui-même y entre aussi (§ 4.7) :
  `parentheses-H` dans `version_typage`, et parmi les entrées de `typage_libelles.code.empreinte` ; modifié, il périme la
  ressource.
- **Liens cités par C-trad (§ 4.7).** Une exclusion `trad` cite `appariement(N, U, V)` et, pour chaque arête utilisée,
  les faits `sens(Langue, Mot, Synset)` des deux côtés, pour **tous** les synsets communs aux deux mots. Ce terme à trois
  arguments est distinct de `sens/4` (le synset porte sa catégorie). Son fondement, dans `premisse/2`, est : celui de K
  s'il est `attestee(Prov)` (l'anglais de WordNet, § 5.5) ; sinon `atteste(Regle, Temoins)` si le fichier d'attestation
  donne l'assertion `validee_independamment` (`Temoins` : la liste des témoins de l'assertion) ; sinon
  `hypothese(lien_non_atteste, Source, [])`.
- **Attestation.** `--attestation=F` : `F` est le `provenance_lexicale.pl` de `outils/k/attester_accord.pl`
  (`docs/ATTESTATION_ACCORD.md`) ; il est lu, jamais consulté, et entre dans l'empreinte. Sans l'option (le défaut),
  aucun lien français n'est attesté.
- **Les variantes d'une lecture (§ 4.8), précisément.** Le vérificateur les recalcule de la même façon, depuis l'analyse.
  - *Mot d'un jeton* : la forme et le lemme de l'analyse, tels qu'écrits et en minuscules, le mot retenu par les définitions
    et, en anglais, les formes de base WordNet de la forme. Une base est un lemme de WordNet au trait d'union et à l'espace
    près, comme K la lit (« kitchen-utensils » a pour base « kitchen-utensil »).
  - *Composé contigu* : toute suite d'au moins deux jetons qui se suivent (même partie ou parenthèse, même phrase, numéros
    consécutifs, ponctuation comprise) dont la jonction d'une variante par jeton est un lemme de K, avec espace, avec trait
    d'union ou sans séparateur, sous toute catégorie (n, v, a, r ; `typage/composes.pl` compare à la casse, aux espaces et aux
    traits d'union près). Ses mots sont ces jonctions ; un composé de l'en-tête (occurrence du classifieur) et une clé de
    plusieurs jetons sont les mêmes composés, avec aussi le texte écrit (tel quel et en minuscules). Une suite d'un en-tête hérité
    vaut pour toutes les notations qui le recopient, avec les mots de toutes. Une clé d'un seul jeton est ce jeton : ses
    variantes et le texte écrit.
  - *Variante sans entrée* : une variante (mot × casse) qui n'a aucun sens dans K, sous aucune des catégories où le point ou le
    mot est cherché, ne compte pas dès qu'une autre en a ; si aucune n'en a, il reste une lecture, d'inventaire ouvert. La
    règle porte sur les points, les mots qui ne sont pas des points et les composés. Une variante qui a un sens sous une autre
    catégorie que celle du point compte : le domaine du point est alors ouvert dans cette lecture.
  - *Point* : un seul choix, sur les mots de toutes ses occurrences. Un point d'en-tête hérité et le point qui lui est
    identique (et les jetons d'un composé hérité, séparés) ont le même choix : les mots du libellé de P et de toutes les
    notations qui le recopient.
  - *Inventaire* : à casse exacte (`adaptateur_historique`) ou sans casse (`k_sans_casse`), sous la catégorie du point ; pour
    le sommet d'un graphe complet, aussi sous les catégories de ses jetons.
  - *Découpage* : le composé est un sommet seulement sous un choix où il a un sens ; au choix (et toujours), ses jetons sont des
    sommets et le point composé n'en est pas un. Une suite qui n'est ni un point ni une clé composés est, au choix, un sommet de
    plus des graphes complets de son libellé (ses sens sous toute catégorie), qui remplace les sommets de ses jetons dans tous les
    graphes de ces libellés et dans le graphe des points : un point ainsi couvert n'est pas un sommet dans cette lecture. Une
    lecture prend des suites disjointes ; une suite qui chevauche un composé réuni par son point ou sa clé n'est pas prise.
  - Les choix de même effet (les mêmes ensembles de sens) sont une seule lecture. Le nombre de lectures d'une notation est le
    produit de ces choix ; au-delà de B (`borne_cas`), la notation n'est pas lue (aucun point, aucune exclusion).
- **La composition des notations.** Des sœurs partagent le point d'en-tête : les lectures jointes d'une famille sont le
  produit des lectures des notations et ne sont pas énumérées. Pour chaque choix des mots partagés, chaque notation est lue
  seule ; un point partagé garde l'intersection, sur les notations, de l'union, sur leurs lectures, des valeurs possibles ;
  une valeur ainsi retirée est retirée de toute la famille, et l'on recommence jusqu'au point fixe. Une valeur n'est retirée
  que si elle l'est dans chaque lecture jointe ; le résultat est exact quand aucun retrait ne se propage d'un point partagé
  à un autre, et sinon retire moins, jamais plus.
- **Une valeur possible.** Une valeur v est possible dans une lecture si elle reste dans le domaine, ou si ⊥ y reste et que
  v n'est pas dans l'inventaire de cette lecture (⊥ désigne un concept hors de l'inventaire, D2). `domaine_initial/3` est
  l'union des inventaires des lectures (ouvert si l'une l'est) ; `domaine/3` est l'union des valeurs possibles, les
  concepts hors de tous les inventaires restant compris dans ⊥.
- **Citation d'une exclusion (§ 4.8).** La forme de `exclusion/4` ne change pas. Ses prémisses sont l'**union** des
  prémisses de chaque lecture de la notation qui retire la valeur (en famille : la première, dans l'ordre standard, dont
  aucune lecture ne la garde possible, sous chaque choix des mots partagés) : les prémisses du retrait dans la lecture ;
  quand la valeur n'est pas dans l'inventaire de la lecture, les faits de cet inventaire (`sens/4`, `exhaustif/1`) et, s'il
  est ouvert, les prémisses du retrait de ⊥. L'union suffit à la certification : l'exclusion dépend de toutes ces
  prémisses à la fois. La contrainte est celle des lectures si elles ont la même ; sinon `lectures([C1, C2, …])`, triée.
  Le vérificateur n'a pas à relire ce découpage : il énumère les lectures et refait le point fixe.
- **Appariements et témoins.** Un `appariement/4` est écrit pour chaque arête retenue dans au moins une lecture ; ses arêtes
  sont l'union de celles du graphe des points. Le témoin d'une composante (les points liés dans au moins une lecture) est
  l'affectation d'une lecture jointe.
- **INV-Δ7.** Le chargeur refuse une ressource dont la fermeture des `meme_point/3` réunit deux occurrences d'une même
  notation dans une même langue.
- **Rapport.** Il compte les exclusions évitées par le statut `indice` et par les suspensions (calculs de diagnostic,
  sans effet sur la ressource), les exclusions `trad` dont tous les liens cités sont attestés, les liens par langue et
  statut, les retraits de ⊥ côté français, les suspensions par référent et les parenthèses analysées.

- **Provenance.** Chaque exclusion nomme ses prémisses par des termes de `premisse/2` : faits de K
  (`sens/4`, `sens/3` pour les liens cités par C-trad, `inclus/2`, `exhaustif/1`, `lexfile/2`), entrée de la table (`paire_disjointe(σ, τ)`), instance de prémisse
  d'adaptateur (`classement(N, Py, Px, libelle(L, Texte))`, `prefixe_herite(N, P)`, `appariement(…)`).
- **Empreinte.** `BASE/typage_libelles.code.empreinte` (le code et les entrées), par `empreinte_code.pl`, comme les trois
  maillons existants. La chaîne devient `libelles_lus → definitions_index → typage_libelles → requetes_index`. Une
  ressource périmée est refusée (`index_perime`), sans repli.
- **Lecture par le compilateur et l'expansion.** Le compilateur de requêtes ne change pas de forme. L'étape 1 lui fait
  exposer, pour chaque atome lexical, son ancre : `atome_point(N, L, Chemin, Ancre)` (Chemin : la position de l'atome
  dans la formule). L'expansion du § 5.2, dans la couche Iconclass de `codage.pl`, lit `domaine/3`, `meme_point/3` et
  `exclusion/4`, et rend des cas `cas(Affectation, Requete)`, ou une abstention avec sa raison.
- **`sens/5` de `definitions_index.pl`** n'est plus une source de certification. Il reste lu par `projection.pl`
  (`outils/vertical`) tant que l'étape 1 ne le retire pas. Son en-tête (« « lion » et « lion » ont en commun le seul sens
  animal » ; « aucun : sûr d'abord ») est à corriger : la première phrase est fausse en général, la seconde ne vaut pas
  pour le codage libre, qui ne lit pas ces faits.

### 6.3 Le vérificateur de typage

Un module indépendant, écrit d'après cette spécification par un autre agent que l'implémenteur. Pour chaque exclusion,
il vérifie que les prémisses citées existent dans les versions nommées, avec le fondement écrit. Il vérifie que la
contrainte les rend applicables : la forme du libellé, la paire et les deux appartenances cohérentes, l'arête vitale. Il
vérifie que la valeur n'a pas de support (refait le point fixe de la composante) et que le témoin satisfait toutes les
contraintes. Il ne vérifie pas l'analyse du libellé (§ 3.3, deuxième précision).

## 7. Invariants, propriétés, tests (question 5)

### 7.1 Invariants

- **INV-Δ1 (sûreté).** Un code `etabli` après l'étape 2 cite, pour chaque atome lexical de sa suffisante, un point
  fixé, ou ouvert et couvert par cas, dont chaque exclusion est acceptée par le vérificateur de typage et chaque prémisse
  certaine. Aucun code ne devient `etabli` par un lemme.
- **INV-Δ2 (exclusion citée).** Toute valeur absente de `domaine/3` et présente dans `domaine_initial/3` a au moins un
  `exclusion/4`. Toute valeur exclue est absente du domaine restant.
- **INV-Δ3 (témoin).** Un domaine `fixe` ou `ouvert` a un témoin de sa composante. Un domaine `vide` a une
  `contradiction/3`.
- **INV-Δ4 (⊥), révisé au § 4.9.5.** Aucune exclusion ne porte sur `bot`. `bot` manque seulement au domaine d'un
  inventaire clos.
- **INV-Δ5 (indépendance).** La ressource ne dépend d'aucune description : même empreinte quel que soit le corpus.
- **INV-S1, INV-S2** (§ 4.3), au chargement de la table.
- **INV-Δ6 (préférence).** Aucun module de l'étape 2 n'appelle la politique de préférence ni ne lit `rangs_sens.pl`.
  `tests/plunit/test_preference_spec.pl` passe inchangé.

### 7.2 Propriétés à tester (sur des K et des notations de test construits d'après la spécification)

- **Déterminisme.** Deux calculs donnent les mêmes octets. Permuter l'ordre des faits de K, des sœurs, des mots d'un
  libellé, des notations : même ressource.
- **Antitonie.** Ajouter une contrainte, une paire disjointe ou une clôture d'inventaire ne fait jamais grandir un
  domaine restant. Retirer une clôture (rendre un inventaire ouvert) n'ajoute jamais d'exclusion (M6).
- **Échange des langues (M1).** Échanger les étiquettes en et fr, avec les clôtures, échange les résultats. La règle est
  symétrique ; seules les données sont asymétriques.
- **T1 et T2**, en tests exacts : inventaire français ouvert ⇒ aucune exclusion anglaise par C-trad ; deux clos ⇒
  intersection.
- **Renommage.** Renommer les notations de manière cohérente donne une ressource isomorphe.
- **Exactitude des cas.** Sur des requêtes de test à un ou deux points ouverts, le statut du § 5.2 égale celui de
  l'énumération exhaustive par l'oracle (I_Δ × I_D) sur l'axe positif. Il ne dit jamais `ecartee`,
  `ecartee_sous_hypotheses`, `divergent` ni `contradictoire`, quoi que dise l'oracle sur l'axe négatif (y compris
  `ecartee`) : les réfutations sont rapportées (`docs/ARCHITECTURE_MULTILINGUE.md`, § 4).
- **Contre-modèle 41D262** (§ 1.3) : le code n'est plus `etabli`.

### 7.3 Le banc de contre-exemples (BCE-Δ)

Annoté à l'aveugle avant toute implémentation : notation, occurrence, sens admissibles. Propriété : **aucune exclusion
ne retire un sens admissible du banc.** Le banc initial, tiré des sondes :
25F23(WEASEL), 25FF23(WEASEL), 25F37(CRANE), 25F38(QUAIL), 25G41(ROSE), 25G31(JUNIPER), 11D353 (crown), 11D351 (crown),
11C231 (omission), 11F232 (serpent), 10 (cosmos), 41D262 (fan), 41B1321 (fan / ventilateur), 25G21(APPLE) (polysémie
régulière), un libellé « symbols: … », un « attributes of X: Y », un « fabulous animals: … », une famille « other X: … »,
une liste « e.g. … », une paire de sœurs synonymes s'il en existe (à chercher). Le banc s'enrichit. Il ne sert jamais à
régler une règle sur la mesure (§ 8).

### 7.4 Non-régression

- Les suites du noyau, du vérificateur et de l'oracle passent sans modification. Le diff de `satisfaction.pl`,
  `verificateur.pl` et de l'interpréteur de référence est vide.
- Pour une requête dont tous les lemmes sont monosémiques et clos, l'expansion donne le même statut qu'avant sur l'axe
  positif, aux hypothèses près (le fait `sens/4` du libellé quitte le chemin et passe dans le certificat).
- Sur les 400 textes P-comp : la liste des codes dont ℓ⁺ augmente. Chacun doit citer des exclusions vérifiées. On attend
  0 (aucun code certifié aujourd'hui). La liste des codes dont ℓ⁺ baisse est publiée : c'est le prix de la décision 3.

## 8. La mesure d'arrêt (question 6)

**Population.** Les atomes neufs (D6) : un point dont une valeur est exclue. L'unité est la **classe de décision** :
(langue, lemme, domaine restant, prémisse déterminante). 25F23(WEASEL) et 25FF23(WEASEL), ou les trente « cross »
identiques, comptent une fois. On exclut du tirage toute notation vue dans la conception : les sondes, leurs
échantillons imprimés, le BCE-Δ.

**Tirage.** 200 classes, par un script Prolog déterministe, avec une graine écrite avant le calcul de la ressource. Le
tirage est stratifié en deux strates, déclarées avant le tirage : les points fixés (100) et les points réduits ou
transférés restés ouverts (100). Si une strate a moins de 100 classes, on la prend en entier, et l'autre complète.

**Jugement.** Deux agents annotateurs, à l'aveugle, puis un arbitre sur les désaccords. Ce sont des **jugements de
modèle**, étiquetés comme tels à chaque chiffre. Chaque annotateur voit les deux libellés, le chemin des ancêtres,
l'occurrence marquée et **tout** l'inventaire de K, gloses comprises, dans un ordre aléatoire. Il ne voit jamais le
domaine restant. Il rend l'ensemble J des sens admissibles, avec « aucun » (⊥) si aucun ne convient.

**Erreur.** Un « sens faux » est une classe où J ⊄ R (R le domaine restant) : un sens admissible a été exclu, ou aucun
sens de K ne convient et le point a été fixé. Le calcul est mécanique. La lecture plus indulgente (le sens fixé n'est
pas admissible) est publiée à côté. Question Q-E. *Tranchée le 25/12 (option A)* : l'élimination d'un sens admissible
est une erreur ; J ⊄ R est la seule référence principale. La lecture indulgente peut être publiée en complément ; elle
ne décide de rien et ne sert pas de référence principale (E2-25, Q-E).

**Critère.** Au plus 4 faux sur 200 (niveau A de QC-1b). Si la population a moins de 200 classes : un recensement,
avec le même niveau A (borne inférieure de Clopper-Pearson à 95 % ≥ 0,95). En cas d'échec : arrêt. Une règle se
corrige par principe, et la correction se requalifie sur un tirage neuf, qui exclut le premier. On ne règle rien sur
l'échantillon.

**Publié à côté.** Par langue, par type de libellé, par contrainte : les parts de points fixés, ouverts (avec la taille
des domaines), vides et inchangés ; le nombre d'exclusions ; la part des certificats dont toutes les prémisses sont
certaines (0 aujourd'hui) ; les contradictions. Puis, quand l'étape 4 le permettra, l'effet sur la précision et le
rappel du codage libre : codes certifiés, propositions, abstentions.

### 8.1 Résultat de la mesure (24/12) : critère non atteint

Tirage déterministe (graine 20261226, écrite après le calcul de la ressource mais avant tout tirage), 100 classes
fixées et 100 restées ouvertes, toutes françaises et toutes issues de C-trad ; les notations vues pendant la conception
et les revues sont exclues. Deux annotateurs à l'aveugle, jugements de modèle, accord sur 196 cas ; 4 désaccords
arbitrés sans la clé (union des réponses). Ressource lue au commit producteur de16372f.

| lecture | faux sur 200 | borne inférieure unilatérale à 95 % |
|---|---|---|
| stricte, J ⊄ R (critère) | **32** (fixés 18, ouverts 14) | 0,791 |
| indulgente, sens fixé hors de J (publiée en complément, ne décide pas : Q-E, 25/12) | 4 | 0,955 |

**Causes.** (1) Dans 4 cas, l'inventaire français de K ne contient pas le sens juste (héliotrope, conque, tympan,
barbeau) : ⊥ a été retiré à tort, de la même façon que pour ACER. (2) Dans les 28 autres, le sens retiré est voisin,
dans la hiérarchie de WordNet, d'un sens gardé : hyponyme dans 17 cas (« pinson » apparié à *finch* : *chaffinch*
retiré), hyperonyme dans 5 cas, taxon collectif dans 3 cas, sœur dans 2 cas, autre dans 1 cas. Un mot et sa traduction
ne désignent pas le même synset : ils se traduisent à un niveau voisin. C-trad suppose l'identité des synsets entre les
deux mots appariés, et c'est cette prémisse qui est fausse.

**Conséquences.** Les retraits de C-trad ne sont pas admis. Aucun correctif ponctuel n'est fait. La règle doit être
respécifiée par principe, puis requalifiée sur un tirage neuf qui exclut ces 200 cas. Deux pistes sont à spécifier :
(a) un sens n'est retiré que s'il n'est relié à aucun sens gardé du partenaire (hyperonymie, hyponymie, appartenance,
sœurs) ; (b) ⊥ n'est retiré pour le français que si l'inventaire est attesté complet. Données, clé et jugements :
`campagnes_2412/etape2/mesure_arret/`, archivés dans `etape2_mesure_2412/` avec restauration testée. La règle est
respécifiée au § 4.9.


## 9. Les dépendances avec l'étape 1 (question 7)

**Faisable maintenant, sans conflit :**
1. la table des sortes et ses invariants INV-S1 et INV-S2, dans K (WordNet seul), réutilisable par l'étape 4 ;
2. le module générique : points, ⊥, contraintes, filtrage d'arc, témoin, appariement par couplage maximum, cas et
   agrégation (§ 5.2) ; testé sur des K de test ;
3. le format de la ressource, son lecteur et son vérificateur (§ 6) ;
4. le BCE-Δ, annoté à l'aveugle ;
5. une première ressource sur les **gabarits** : la clé est ancrée par la notation, et l'en-tête par le préfixe hérité.
   Elle lit Iconclass, WordNet et les têtes de classifieur des définitions actuelles, sans écrire dans les fichiers de
   l'étape 1. Elle permet une première mesure sur une population étroite.

**Après l'étape 1, ou avec elle :**
- `atome_point/4` (l'ancre de chaque atome lexical), exposé par le compilateur des requêtes ;
- le type `classe` et la forme « X : Y » lus par la grammaire des libellés, et la lecture de l'apposition ;
- **l'appariement des deux langues.** L'étape 1 aligne aussi les deux libellés, pour leur structure. Il faut **un seul**
  module d'appariement, employé par les deux étapes. C'est un point de coordination pour l'orchestrateur ;
- le retrait de `sens_de_mot/5` et de `sens/5` (dans `compilation.pl` et `compiler_definitions.pl`, qui sont dans le
  périmètre de l'étape 1) ;
- l'expansion dans `codage.pl` et la raison `point_non_ferme`, après la règle de sortie de l'étape 0.

## 10. Questions pour la propriétaire (question 8)

*Les questions Q-A à Q-G ci-dessous ont été tranchées par la propriétaire le 25/12 (§ 10.1). Leur texte du 24/12 est
gardé pour l'histoire. Les questions qui restent ouvertes sont au § 10.2.*

**Ce qui est tranché pour avancer, et ce qui est demandé (24/12, orchestrateur).** Q-A et Q-B engagent une garantie :
elles sont posées à la propriétaire. En attendant, l'implémentation prend le choix **le plus prudent**, qui ne certifie
rien de plus : les prémisses de l'adaptateur et les paires de sortes sont enregistrées comme **hypothèses**
(`hypothese(connaissance_non_attestee, …)`). Leur fondement est un paramètre de la ressource : une décision ultérieure
change les certificats sans recalculer les exclusions (§ 5.5). Q-C relève de l'étape 3 (attestation) : jusqu'à sa
décision, aucun inventaire français n'est clos, et C-trad ne fait que transférer (option A). Q-D et Q-E sont tranchées
dans le sens le plus exigeant, recommandé ici : (A) strict pour les classifieurs modifiés, (A) strict pour le critère
de « sens faux », avec la lecture indulgente publiée à côté. Les transferts de C-trad comptent parmi les atomes neufs,
dans la strate des ouverts.

**Une contradiction à lever pour Q-B.** `docs/FONDEMENTS.md` (version 2, § 2) pose que deux fichiers lexicographiques
différents de WordNet sont disjoints. Son en-tête dit que la version 3 (NOYAU) **retire** cette disjonction. Le fil des
principes (PR #109, `docs/PRINCIPES_INTERPRETATION.md` § 3.2) la tient pour « une prémisse du moteur, déjà admise ». La
table de sortes de cette spécification est plus étroite que la disjonction des fichiers lexicographiques : seulement les
paires qui passent INV-S1 et INV-S2. Le choix revient à la propriétaire.

- **Q-A. Le statut des prémisses de l'adaptateur** (P_cls : « X : Y » fait de Y un hyponyme de X ; P_pref : l'en-tête
  hérité est la même occurrence ; P_trad : deux occurrences appariées apportent le même concept).
  - (A) Des postulats de référence (SPECIFICATION_K § 2.5), avec leur énoncé, leurs contre-exemples testés (§ 7.3) et leur
    domaine ; ils deviennent certifiables quand le reste l'est.
  - (B) Des hypothèses de connaissance, jusqu'à une relecture humaine par famille.
  - (C) (A) pour P_pref, qui est une identité de texte, et (B) pour P_cls et P_trad.
- **Q-B. La table des sortes disjointes**, partagée avec l'étape 4. WordNet n'énonce aucune disjonction. L'absence
  d'hyponyme commun ne l'atteste pas (SPECIFICATION_K § 3.1).
  - (A) Un postulat sur les paires qui passent INV-S1 et INV-S2, avec contre-exemples.
  - (B) Une relecture humaine de chaque paire.
  - (C) Pas de table. L'étape 2 se réduit alors aux transferts et aux monosémies, et C-cls n'exclut rien.
- **Q-C. La clôture des inventaires.** Elle conditionne toute fixation certifiable.
  - Pour l'anglais : la proposition K1 du § 3.2, à trancher à l'étape 3.
  - Pour le français, elle décide si l'autre langue peut éliminer un sens anglais (T1). (A) Jamais en V1 ; C-trad ne fait
    que transférer. (B) Clos quand WOLF et DBnary s'accordent exactement sur un inventaire. (C) Clos après relecture
    humaine.
- **Q-D. Les classifieurs modifiés** (« swimming mammals », « fabulous animals »).
  - (A) Strict : seuls un classifieur nu ou un groupe lexicalisé dans K imposent une sorte. Plus sûr ; perd des clés.
  - (B) La subsectivité par défaut, avec une liste déclarée de modificateurs non subsectifs : c'est une liste fermée, et
    un oubli est une exclusion fausse.
  - Je recommande (A). (B) fait d'une norme souvent vraie une contrainte (§ 4.3).
- **Q-E. Le critère « sens faux » de la mesure.**
  - (A) Strict : un sens admissible exclu est une faute. Je le recommande, parce qu'un choix arbitraire en est une.
  - (B) Indulgent : faute seulement si le sens fixé n'est pas admissible.
  - Et : les transferts de C-trad comptent-ils parmi les atomes neufs ? Je propose oui, dans la strate des ouverts.

**Questions ouvertes par le § 4.9 (24/12 au soir).**

- **Q-F. La langue de la requête pour une description française.** Sous la règle 2 (§ 4.9.5), tout point français garde
  ⊥, et aucun code n'est `etabli` par un libellé français en V1.
  - (A) Une description n'est confrontée qu'aux requêtes de sa langue. En V1, aucun code n'est `etabli` pour une
    description française. Rien n'est à ajouter.
  - (B) Une description française est aussi confrontée à la requête anglaise de la notation, dont les atomes sont des
    nœuds de concept après l'étape 2. Le chemin passe alors par les sens WOLF des mots du texte (des hypothèses jusqu'à
    l'étape 3), et le libellé français ne sert plus qu'au diagnostic. Il faut une spécification à part, et une revue du
    noyau sur la langue de requête.
  - Je ne tranche pas. (A) ne coûte rien en sûreté et perd la certification française. (B) la rend possible, au prix
    d'une dépendance aux liens WOLF du texte.
- **Q-G. La requalification de C-trad ne peut pas atteindre le critère sur la ressource actuelle** (§ 4.9.8). Il resterait
  environ 22 classes, et le niveau A en demande au moins 59, même sans aucune faute.
  - (A) Différer. Les retraits de C-trad restent non admis jusqu'à une population d'au moins 59 classes : la ressource
    de toutes les notations après l'étape 1, ou l'alignement par la structure (§ 4.9.4). Le recensement se fait quand
    même, comme mesure de réfutation : une faute réfute la règle, zéro faute ne la qualifie pas.
  - (B) Renoncer aux retraits de C-trad en V1. L'appariement reste un diagnostic. La certification en V1 ne perd rien
    (§ 4.9.5, point 3).
  - (C) Un critère propre aux petites populations. Cette option va contre la règle permanente : un critère ne se modifie
    pas d'après les sorties du moteur, et la taille de la population en est une. Elle relève de la seule propriétaire.
  - Je recommande (A).
- **Q-C, précision.** L'option (B) de Q-C (accord exact de WOLF et de DBnary) n'atteste pas la complétude (§ 4.9.5). Si
  elle est retenue, je recommande de l'enregistrer comme une hypothèse, non comme une attestation.

### 10.1 Les arbitrages de la propriétaire du 25/12, appliqués

Source : `docs/REGISTRE_DECISIONS.md`, E2-25 et MUL-25 (les réserves de Q-F), pour le 25/12 ; VER-26 (Q-H) et CLO-26
(les clôtures), pour le 26/12. Les citations ci-dessous sont celles du registre, qui ne se donne pas pour verbatim.
Chaque décision est datée du 25/12, sauf Q-H et les clôtures, tranchées le 26/12. Pour chacune : ce qu'elle dit, ce
qu'elle change ici, ce qui devient caduc.

| question | décision (25/12) | effet principal |
|---|---|---|
| Q-A | option C, limitée aux identités structurelles effectivement garanties | P_pref postulat (forme stricte) ; P_cls et P_trad~ hypothèses ; P_trad (identité) écartée |
| Q-B | option C | aucune exclusion par une sorte ; la table ne sert qu'à préférer |
| Q-C | option A pour le français ; toute clôture, anglaise comprise, justifiée dans un périmètre explicite | ⊥ français gardé ; K1 n'est plus tenue ; `mono(W)` ne détermine plus sans périmètre |
| Q-D | option A | seuls un classifieur nu ou un groupe lexicalisé de K donnent une sorte, désormais une préférence |
| Q-E | option A | J ⊄ R est la référence principale ; l'indulgente en complément |
| Q-F | option B, avec les réserves de MUL-25 | architecture multilingue symétrique (`docs/ARCHITECTURE_MULTILINGUE.md`) ; **lecture de l'orchestrateur, à confirmer** |
| Q-G | option A | qualification de C-trad différée ; critère inchangé |
| Q-H (26/12, VER-26) | option A à titre conservatoire, option C comme orientation | relation typée d'une version au concept ; l'absence n'est pas une réfutation ; les libellés n'écartent aucun code (F∨ seul) (`docs/ARCHITECTURE_MULTILINGUE.md`, § 3, § 9) |
| clôtures (26/12, CLO-26) | option A dans des périmètres explicitement définis et indépendamment évalués ; option B quand les garanties formelles le permettent | une clôture qualifiée est recevable dans toute langue (Q-C' tranchée, lecture à confirmer par la propriétaire) ; un lien lexical peut entrer dans une preuve qui tolère une inclusion (`docs/ARCHITECTURE_MULTILINGUE.md`, § 5.1, § 7) |

**Q-A. Le statut des prémisses de l'adaptateur.**
- *Décision.* « Option C, en limitant les postulats aux identités structurelles effectivement garanties. Les conventions
  sémantiques d'Iconclass restent des hypothèses tant que leur validité n'est pas établie. La correspondance entre
  traductions ne constitue pas une identité conceptuelle. »
- *Conséquences.*
  - **P_pref devient un postulat de référence** (SPECIFICATION_K § 2.5), dans la seule forme stricte du § 4.7 : le
    libellé enfant recopie le libellé du parent caractère par caractère, suivi de « : » et d'une clé, sans autre ajout.
    C'est une identité de texte, garantie par la recopie elle-même. Le postulat doit être complet (INV-P1) : énoncé,
    justification, version, cas, et au moins un contre-exemple de son extension refusée (une recopie suivie d'un ajout,
    qui donne des points distincts). Son effet est aujourd'hui une identification de points (`meme_point/3`) : un seul
    choix de lecture et moins de cas. Il n'exclut rien, puisque C-sœurs n'exclut plus rien (Q-B).
  - **P_cls reste une hypothèse.** « X : Y fait de Y un hyponyme de X » est une convention sémantique d'Iconclass. Elle
    ne nourrit que des préférences (Q-B).
  - **P_trad, l'identité, est écartée** comme prémisse, même à titre d'hypothèse d'identité. Elle était déjà réfutée
    par le § 8.1. **P_trad~** (le voisinage, § 4.9.1) est une convention sur les traductions : elle reste une hypothèse,
    citée par toute exclusion de C-trad.
  - La phrase « le libellé anglais est la référence » (§ 4.2) est retirée (MUL-25).
- *Caduc.* Les options (A) et (B) ; la recommandation du § 4.7 sur l'activation de P_trad ; la « suspension par
  référent » du § 4.7 pour des points identifiés par C-trad (aucun point n'est plus identifié par C-trad).
- *Doute déclaré.* La forme stricte est la lecture la plus étroite de « identité structurelle effectivement garantie ».
  Si la propriétaire entend seulement les recopies que la construction d'Iconclass produit elle-même (les clés des
  gabarits), le domaine du postulat se restreint encore. Le choix le plus étroit s'applique en attendant.

**Q-B. La table des sortes disjointes.**
- *Décision.* « Option C. Les catégories sémantiques et les restrictions de sélection doivent constituer des
  préférences, et non des contraintes d'exclusion absolues. »
- *Conséquences.*
  - **C-cls et C-sœurs n'excluent rien, de façon définitive.** Le § 4.7 l'avait fait à titre provisoire. La table des
    sortes reste une ressource de **préférence** (statut `indice`), partagée avec l'étape 4. INV-S1 et INV-S2 restent
    contrôlés, parce que la préférence s'en sert.
  - Ce que C-cls et C-sœurs auraient retiré reste visible dans le rapport, compté comme indice, jamais comme exclusion.
  - Les restrictions de sélection suivent la même règle : INTERPRETATIONS § 3.3 doit être aligné (§ 11, point 7).
  - **C-cat n'est pas touchée.** Elle porte sur la catégorie grammaticale de l'occurrence, non sur une catégorie
    sémantique. C'est ma lecture. ORI-25 demande en outre que l'incomplétude des ressources grammaticales n'élimine
    pas de construction légitime : une analyse fausse reste une prémisse fausse, citée (§ 4.1).
- *Caduc.* Les options (A) et (B) ; la liste d'axiomes du § 4.6 (déjà vide au § 4.7) ; la suspension par changement
  d'état (§ 4.6), qui n'a plus d'objet ; la contradiction « à lever pour Q-B » ci-dessus, résolue : la disjonction des
  fichiers lexicographiques (FONDEMENTS v2 § 2) n'est pas une prémisse d'exclusion, et PRINCIPES 1.2 (§ 3.2) est déjà
  aligné.

**Q-C. La clôture des inventaires.**
- *Décision.* « Option A pour le français. L'accord entre WOLF et DBnary ne démontre ni l'indépendance des ressources ni
  l'exhaustivité de leurs inventaires. La clôture d'un inventaire, y compris anglais, doit être justifiée dans un
  périmètre explicite. »
- *Conséquences pour le français.* ⊥ est gardé dans tout point français tant qu'aucune clôture française n'est
  déclarée (§ 4.9.5, règle 2). *Révisé le 26/12* : la version précédente appliquait la lecture stricte (« aucun
  inventaire français n'est clos en V1, même justifié ») ; CLO-26 la retire (ci-dessous, et § 10.2). L'accord de WOLF et
  de DBnary ne fonde pas une clôture certaine : il ne démontre ni l'indépendance des ressources ni l'exhaustivité de
  leurs inventaires. E2-25 n'interdit pas pour autant de le citer comme **hypothèse** de clôture, qui ne certifie rien,
  comme K1 pour l'anglais (§ 4.9, effet des arbitrages) ; une exploration sous cette hypothèse, sur WOLF et DBnary, est
  donc recevable. *Correction* : la version précédente écrivait « ni clôture ni hypothèse de clôture recevable », un
  durcissement que le registre ne porte pas. Sa place dans une règle de clôture qualifiée relève de CLO-26 (périmètre,
  méthode, évaluation indépendante), non de Q-C.
- *Conséquences pour l'anglais : ce qui change.*
  - **La proposition K1 n'est plus tenue.** INTERPRETATIONS § 3.2 la donnait pour « tenue pour WordNet sur les noms
    communs anglais, comme une partie de (K1) ». Ce n'est plus le cas. Une clôture `exhaustif(sens(en, c, w))` n'est
    certaine que si elle est **justifiée dans un périmètre explicite** : une langue, une catégorie, un ensemble de
    lemmes ou un critère qui les donne, un usage (les libellés d'une branche d'Iconclass, ou les descriptions d'un
    corpus), une justification (relecture humaine par mot, source qui affirme la complétude pour cet usage, ou règle de
    clôture qualifiée sur un tirage du périmètre, avec un critère fixé avant) et sa mesure. Hors de son périmètre, une
    clôture est une `hypothese(inventaire_non_atteste, …)`, citée, jamais certaine. Aucun périmètre n'est justifié au
    25/12.
  - **Les monosémies anglaises ne sont plus fixées.** Sans périmètre, un point anglais monosémique a pour domaine
    {s, ⊥} (§ 4.9.7). Sous K1 prise comme hypothèse citée, il est fixé, mais le certificat cite l'hypothèse. Par T1,
    C-trad n'exclut rien sans la clôture du partenaire anglais.
  - **La certification anglaise attend un périmètre**, côté Δ (le point du libellé) comme côté D (le lien R1 du noyau
    porte `sens_inventorie` sans `exhaustif` certain ; § 4.9.5, point 5). Il en va de même des négations : une négation
    n'est certaine que si l'inventaire du mot de la description est certainement clos (NOYAU_0_4 § 3.3).
  - **`mono(W)` ne détermine plus un concept sans périmètre** (`docs/ATTESTATION_ACCORD.md`, § 2.2 (a) et § 2.3). La
    détermination `mono(W)` suppose l'inventaire de W clos. Hors d'un périmètre justifié, elle dit seulement deux
    choses : « W peut désigner c » (un fait de WordNet) et « c est le seul sens que WordNet donne à W » (un fait sur la
    ressource). Elle ne dit pas « le mot français désigne c ». La mesure de la PR #126 (`docs/mesures/
    MESURE_ACCORD_2512.md`) porte sur le périmètre « noms français à deux témoins indépendants, détermination `mono` »
    (199 des 200 assertions de la strate A). Elle compte **175 équivalences sûres sur 200** : 25 assertions ne sont
    **pas des équivalences sûres**, pour un seuil de 4. Ces 25 sont 10 équivalences douteuses, 13 inclusions
    (4 généralisations, sûres ; 9 spécialisations, dont 3 sûres et 6 douteuses) et 2 compatibilités (douteuses).
    Les **non-équivalences sûres** sont donc 7 (G 4, S 3), et 15 avec celles qui sont cotées douteuses (6 inclusions,
    2 compatibilités). **0 faux.** Sur ce périmètre, la clôture de l'inventaire anglais, prise comme ce qui fait d'une
    traduction une équivalence, est donc réfutée. *Rectification (26/12, après la revue de la PR #138)* : la version
    précédente écrivait « 25 non-équivalences sûres », trois fois trop ; elle rectifiait la commande (« 25 inclusions »)
    en introduisant cette erreur. La cause « pas du pivot » est une lecture des 25 cas, et non une classification
    selon le protocole : la PR #126 déclare cet écart elle-même.
  - **Les assertions `mono(W)` deviennent des liens typés proposés** entre un mot français et un mot anglais, ou entre
    un mot et un concept : équivalence de traduction, généralisation, spécialisation, compatibilité. Elles ne sont
    jamais des identités de concept, et n'entrent pas dans la production certifiée (`docs/ARCHITECTURE_MULTILINGUE.md`,
    § 7).
- *Les clôtures, arbitrées le 26/12 (CLO-26).* Le registre consigne : option A validée « dans des périmètres
  explicitement définis et indépendamment évalués », option B « lorsque les garanties formelles permettent de
  l'appliquer » ; refus de toute déclaration de clôture arbitraire visant à débloquer la certification ; périmètre,
  justification, méthode de qualification et limites explicites ; clôtures révisables. CLO-26 ne nomme aucune langue,
  et ne tranche pas CLO-1. Son effet ici : une clôture française qualifiée est recevable, côté Δ comme côté D ; la
  lecture stricte de Q-C' est retirée (§ 10.2), selon une lecture du registre à confirmer par la propriétaire ; la forme d'une clôture et l'option B sont spécifiées dans
  `docs/ARCHITECTURE_MULTILINGUE.md`, § 5.1 et § 7. Aucune clôture n'est déclarée au 26/12.
- *Caduc.* Les options (B) et (C) pour le français, et la « précision » sur (B) ci-dessus. La proposition K1 de
  INTERPRETATIONS § 3.2 comme proposition générale : le § 11, point 5, devient une contradiction à corriger. L'attente
  du § 5.5 « l'étape 3 dira K1 » : l'étape 3 atteste des liens, jamais une absence (§ 4.9.5) ; une clôture se justifie
  à part, dans son périmètre.

**Q-D. Les classifieurs modifiés.**
- *Décision.* « Option A, interprétation stricte des classifieurs modifiés. »
- *Conséquence.* Seuls un classifieur nu ou un groupe nominal lexicalisé dans K donnent une sorte à la clé. Par Q-B,
  cette sorte n'est plus qu'une préférence. Q-D fixe donc le domaine de la préférence de classement : un classifieur
  modifié (« fabulous animals », « toy animals ») n'en donne aucune.
- *Caduc.* L'option (B), avec sa liste déclarée de modificateurs non subsectifs.

**Q-E. Le critère « sens faux ».**
- *Décision.* « Option A. L'élimination d'un sens admissible constitue une erreur. La mesure indulgente peut être
  publiée en complément, mais ne doit pas servir de référence principale. »
- *Conséquence.* Le § 8 et le § 4.9.8 gardent J ⊄ R comme seule référence principale. La lecture indulgente est publiée
  en complément, sans décider.
- *Non tranché par la décision.* La sous-question « les transferts de C-trad comptent-ils parmi les atomes neufs ? »
  reste un choix réversible de l'orchestrateur (oui, dans la strate des ouverts). Sous T2~, il n'y a d'ailleurs plus de
  transfert : il y a des réductions, qui sont des atomes neufs par D6.
- *Caduc.* L'option (B) comme référence.

**Q-F. La langue de la requête pour une description française.**
- *Décision.* « Option B, avec les réserves » de MUL-25 : le moteur raisonne sur des concepts ; une description
  française peut aussi être confrontée à la formalisation conceptuelle d'un libellé anglais ; l'anglais n'est pas une
  langue de référence implicitement supérieure ; les versions linguistiques sont des sources complémentaires, avec une
  provenance explicite ; une divergence entre versions reste représentable ; une traduction ne garantit pas une
  équivalence exacte.
- *Lecture retenue, celle de l'orchestrateur, en attente de confirmation par la propriétaire.* La lettre de (B) et
  les réserves divergent sur un point. (B) disait : « le libellé français ne sert plus qu'au diagnostic ». Les réserves
  refusent que l'anglais soit la référence. La lecture retenue est donc **(B) sans cette phrase**, remplacée par
  l'architecture multilingue symétrique de `docs/ARCHITECTURE_MULTILINGUE.md`. Chaque version est une source. Une
  description de langue L est confrontée à chaque version. Le statut d'un code suit une règle invariante par
  permutation des langues (théorème T6 de `docs/ARCHITECTURE_MULTILINGUE.md`).
- *Conséquences.*
  - **La certification française n'est pas rendue possible par la confrontation.** Le texte de (B) disait qu'elle la
    « rend possible ». C'est faux : côté D, le noyau exige la clôture de l'inventaire français du mot de la
    description (T4). La confrontation aux autres versions apporte des cas couverts, des preuves sous hypothèses et des
    divergences représentées ; elle n'apporte aucun `etabli` français sans une clôture française qualifiée (CLO-26),
    et aucune n'est déclarée au 26/12.
  - La revue du noyau sur la langue de requête est spécifiée au § 8 de l'architecture : le noyau ne change pas.
  - Une nouvelle question naît : la fidélité de chaque version (Q-H, tranchée le 26/12, ci-dessous).
- *Caduc.* L'option (A) ; la phrase « le libellé français ne sert plus qu'au diagnostic » ; le point 4 du § 4.9.5 dans
  sa forme du 24/12.

**Q-G. La requalification de C-trad.**
- *Décision.* « Option A. Différer la qualification des contraintes de traduction jusqu'à l'obtention d'une population
  suffisante. Ne pas abaisser les exigences statistiques en fonction des résultats observés. »
- *Conséquence.* Les retraits de C-trad restent non admis. Ils ne réduisent aucun domaine dans un calcul de codes tant
  qu'une population d'au moins 59 classes n'a pas passé le critère du § 8 sans changement (§ 4.9.8). Le recensement
  reste permis comme mesure de réfutation.
- *Caduc.* Les options (B) et (C). En particulier, aucun critère propre aux petites populations.

**Q-H. La fidélité des versions d'un libellé (arbitrage du 26/12, VER-26).**
- *Décision, dans les termes du registre* (VER-26, à la troisième personne ; ce n'est pas une citation). Option A comme
  solution conservatoire (toutes les versions doivent établir le code), puis option C comme orientation de fond
  (fidélité déclarée version par version selon une provenance vérifiable). L'anglais ne doit pas devenir implicitement
  la langue de référence au seul motif que les ressources lexicales anglaises sont plus riches. Les versions sont des
  sources de connaissances, dont la fidélité, la provenance et les divergences sont représentables. Une version peut
  être incomplète, plus générale, plus spécifique ou erronée, et ces cas se distinguent. L'objectif est de formaliser le
  concept associé à la notation, non de choisir une traduction qui ferait autorité. Une divergence véritable se
  distingue d'une absence d'information, et l'absence d'une information ne constitue pas sa réfutation. *Correction* :
  la version précédente donnait pour « verbatim » un texte à la première personne qui n'est pas au registre ; il est
  retiré.
- *Effet.* `docs/ARCHITECTURE_MULTILINGUE.md`, 0.3. La fidélité binaire est remplacée par une relation typée entre une
  version (dans un cas) et le concept de la notation : équivalente, incomplète, plus générale, plus spécifique, erronée,
  absente (§ 3.1). Le type dit si la version peut établir le code. **Les libellés n'écartent aucun code** : seule la
  part positive des versions est jointe (F∨ seul, § 3.2), et une réfutation du noyau est locale (§ 3.3). L'absence
  d'information contribue N et ne produit jamais de F (§ 3.4). (A) s'applique dès maintenant : aucun type n'est attesté,
  et un code n'est `etabli` que si chaque version présente l'établit, versions non formalisées comprises, qui ne
  l'établissent jamais (§ 2, § 4). (C) demande, pour s'appliquer, une provenance vérifiable par notation ou par
  branche, et révisable (§ 9).
- *Retiré.* Le postulat F± et le point O2 : F± est une proposition déclarée, non appliquée, avec ses conséquences
  (`docs/ARCHITECTURE_MULTILINGUE.md`, § 3.5) ; elle n'est pas posée comme question.
- *Renvoi.* Les clôtures sont arbitrées par CLO-26 (ci-dessus, Q-C).
- *Caduc.* L'option (B) ; les ensembles Fid_N et Infid_N et la fidélité binaire de la 0.1.

### 10.2 Questions ouvertes après le 26/12

- **Confirmation de Q-F.** Le registre (§ 1 de son état des questions) donne Q-F pour tranchée par E2-25. La lecture
  « (B) sans la phrase sur le diagnostic, remplacée par l'architecture multilingue symétrique » est celle de
  l'orchestrateur, déclarée comme lecture. Si elle doit être confirmée par la propriétaire, elle est à inscrire au § 4
  du registre (« questions ouvertes ») ; ce document ne l'y inscrit pas. En attendant, elle s'applique, parce qu'elle ne
  certifie rien de plus que l'option (A) de Q-F (T4 ; sous l'option (A) de Q-H, la version française doit établir le
  code, comme sous (A) de Q-F), et qu'elle n'écarte aucun code (F∨ seul).
- **Q-C' est tranchée par CLO-26** (26/12), **lecture à confirmer par la propriétaire**. Rappel de la question : la
  lettre de l'option (A) de Q-C (« jamais en V1 »
  pour le français) et le commentaire de la décision (toute clôture, « y compris anglaise », justifiée dans un périmètre
  explicite) ne disaient pas la même chose ; la lecture stricte (a) refusait toute clôture française en V1, « même
  justifiée » ; la lecture (b) n'excluait que la clôture tirée de l'accord de WOLF et de DBnary. CLO-26 valide la
  clôture « dans des périmètres explicitement définis et indépendamment évalués », sans exception de langue. C'est la
  lecture (b), avec en plus l'évaluation indépendante. Deux raisons portent cette lecture : CLO-26 est
  postérieure et générale ; le commentaire de Q-C pose déjà la règle du périmètre pour toute langue. Une troisième est
  plus fragile : une règle qui fermerait le français seul nommerait une langue, ce que MUL-25 et VER-26 refusent, alors
  qu'E2-25 dit lui-même « option A pour le français ». Ce que (A) de Q-C exclut toujours : une clôture
  tirée du seul accord des deux ressources, ou d'aucune justification. *Lecture du registre, déclarée* ; elle ne crée
  aucun `etabli` aujourd'hui, puisque aucune clôture n'est déclarée. Comme elle assouplit la lettre d'une option que la
  propriétaire a choisie (Q-C, option A, « jamais en V1 »), elle est **à confirmer par la propriétaire** ; comme pour
  Q-F, elle serait alors à inscrire au § 4 du registre, et ce document ne l'y inscrit pas.
- **O2 est retiré** (Q-H ci-dessus). Il ne serait reformulé qu'avec une réfutation globale et un lemme R⁻ démontré pour
  elle, si la question se pose encore.
- **Reste ouverte, au registre :** CLO-1 (raisonner relativement au périmètre d'une clôture), que CLO-26 ne tranche pas.

## 11. Contradictions entre documents, et leur résolution

1. **NOYAU § 2 (D30 : le type d'un mot est l'union de ses sens) et INTERPRETATIONS § 5.3 avec la décision 3 (l'union
   est retirée).**
   - Résolution proposée : les deux tiennent si l'on sépare le mot du point. Pour le noyau, un type-mot reste « ce que W
     peut désigner » : c'est juste pour ce qu'il calcule. Le défaut est en amont : le compilateur donne un mot là où la
     définition a un point. Le noyau ne change pas. NOYAU § 2 gagne une phrase : un atome de définition ne porte un
     type-mot que hors certification.
   - Autre option : des types-points dans le noyau. Elle est écartée, parce que le noyau ne change pas.
2. **`compilation.pl` (en-tête) et les données.** « Lion et lion ont en commun le seul sens animal » est faux en général
   (*cosmos*, *serpent*, *crown* ↔ *tête*). « Aucun : sûr d'abord » ne vaut que pour `projection.pl`. À corriger avec
   l'étape 1.
3. **INTERPRETATIONS § 4.2 (4) (« quand K atteste le sens qu'elle impose ») et SPECIFICATION_K § 3.1.** La place
   n'impose un sens que par une disjonction de sortes, que WordNet n'atteste pas. La lecture proposée est « K atteste ou
   postule », avec le postulat déclaré : question Q-B.
4. **L'audit (« fixés par les ancêtres, les sœurs et l'autre langue ; moitié de la cause 2 ») et les résultats.**
   - L'autre langue n'élimine aucun sens anglais sans inventaire français clos (T1).
   - Les ancêtres n'agissent que par un en-tête classifieur. Les sœurs n'agissent que par cet en-tête partagé.
   - Les simulations fixent environ un dixième des clés ambiguës des gabarits, et en réduisent un autre dixième.
   - L'attente « moitié de la cause 2 » n'est pas soutenue par ces mesures. Elle est à réviser après la première
     ressource (§ 9, point 5).
5. **INTERPRETATIONS § 3.2 (la clôture de WordNet « tenue », comme une partie de (K1)) et K 0.4 (aucune exhaustivité
   attestée).** Ce n'est pas une contradiction : c'est une proposition non réalisée. Elle conditionne l'étape 2 (§ 5.5).
   *Révisé le 25/12 : c'est désormais une contradiction.* Q-C demande que toute clôture, anglaise comprise, soit
   justifiée dans un périmètre explicite. La proposition générale d'INTERPRETATIONS § 3.2 ne l'est pas.
   - Résolution proposée : INTERPRETATIONS § 3.2 dit que la complétude n'est tenue que dans un périmètre où elle est
     justifiée (`docs/ARCHITECTURE_MULTILINGUE.md`, § 5.1), et que le domaine reçoit ⊥ hors de ce périmètre, dans toute
     langue.
   - Le changement d'un document de base revient à l'orchestrateur. Au passage, le nom « K1 » de cette spécification
     (la clôture des noms anglais) se confond avec la condition (K1) d'INTERPRETATIONS § 2.6 (« K est correct ») : je
     propose de l'appeler « clôture anglaise » dans les textes à venir.
6. **Le § 4.2 de cette spécification (« le libellé anglais est la référence ») et MUL-25 (25/12).** La phrase est
   retirée. Chaque version est une source (`docs/ARCHITECTURE_MULTILINGUE.md`, § 2 et § 3).
7. **INTERPRETATIONS § 3.3 (la restriction de sélection, contrainte dure quand une incompatibilité est attestée) et Q-B
   (25/12), avec PRINCIPES 1.2 § 3.2.** Q-B fait des catégories sémantiques et des restrictions de sélection des
   préférences. PRINCIPES 1.2 est aligné ; INTERPRETATIONS § 3.3 et § 4.5 ne le sont pas.
   - Résolution proposée : la ligne « restriction de sélection » passe des contraintes dures aux préférences.
   - Changement d'un document de base, à faire par l'orchestrateur.
8. **Le § 4.9.5, point 4, du 24/12 et NOYAU_0_4 § 3.2 (R1).** Le point 4 promettait un `etabli` français par une
   requête à nœuds anglais. Il ignorait l'hypothèse `sens_inventorie` que R1 porte côté description. Le point est
   corrigé, et le théorème T4 de `docs/ARCHITECTURE_MULTILINGUE.md` en donne la preuve.
9. **`docs/ATTESTATION_ACCORD.md` § 2.2 (a) (`mono(W)` détermine le concept) et Q-C.** Le § 2.3 de ce document
   enregistre déjà la conséquence : `mono(W)` suppose la clôture de W, que la mesure de la PR #126 ne justifie pas.
   - Rien à résoudre ici, sinon la cohérence : un lien `mono(W)` est un lien typé proposé, non une détermination
     (`docs/ARCHITECTURE_MULTILINGUE.md`, § 7).
10. **Le § 5.2 (« une valeur ⊥ donne un cas sans appui positif ni négatif ») et `docs/ARCHITECTURE_MULTILINGUE.md`,
    § 4 (la partie négative d'un cas ⊥ n'est pas nulle en général).** *Relevée le 26/12 par la revue de la PR #138.*
    Les deux étaient faux ou incomplets : un `ou` garde l'appui positif d'un autre disjoint, une conjonction peut avoir
    un autre atome nié. Résolution : le § 5.2 est corrigé ; un atome ⊥ retire les sélections qui le contiennent, et la
    partie négative n'est pas calculée, puisqu'elle ne sert à aucun statut (architecture 0.3, § 4).
11. **Le tableau du § 5.2 (des cas « négatifs » qui donnent `divergent`) et NOYAU § 4.4, avec D1 de
    `docs/LANGAGE_REFERENCE.md` § 3.13.** Un cas négatif est une réfutation du noyau pour des référents, et une
    réfutation locale n'est jamais globale. Résolution : le statut d'un code suit l'architecture 0.3, § 4 ; un cas
    négatif est rapporté et ne fonde aucun statut. Le noyau ne change pas (NOYAU_0_4, N2).
12. **La clôture française « jamais en V1 » (Q-C, option A, lecture stricte) et CLO-26 (26/12).** Résolution : CLO-26
    tranche Q-C' selon une lecture du registre, à confirmer par la propriétaire (§ 10.2) ; une clôture française
    qualifiée est recevable.

## 12. Risques

- **Le rappel.** La plupart des atomes restent ouverts. Leurs codes ne se certifient que si le texte satisfait tous les
  sens restants, ce qui est rare. La précision est protégée ; la couverture se négocie (audit, « Ce qui ferait réviser le
  plan »).
- **Les erreurs partagées par les deux sources de WordNet** passent INV-S2. Le BCE-Δ et la mesure les cherchent.
- **La propagation par les sœurs** multiplie l'effet d'une clôture fausse (§ 4.4).
- **Le nombre de cas.** Le produit des domaines peut croître. La borne B est déclarée, et l'abstention vient au-delà.
- **Les jugements de modèle** de la mesure. Le plancher de 40 contre-annotations humaines par famille (QC-1b) reste la
  seule validation indépendante.

## Annexe A. Les sondes (lecture seule ; `sondes/`)

| fichier | ce qu'il montre | chiffre clé |
|---|---|---|
| `charger.pl` | chargeur commun (Iconclass, WordNet, WOLF, `definitions_index` d'E11) | — |
| `s0_requetes_exemples.txt` | requêtes compilées de 11D353, 25F23(WEASEL), 25G41(ROSE) | `type(v(x), weasel)` et le genre en conjonction |
| `s1_repartition.pl/.txt` | répartition des `sens/5` par origine | § 1.4, tableau |
| `s2_bilingue.pl/.txt` | partenaires de « bilingue », sens animal ou végétal éliminé | WEASEL, CRANE, QUAIL, ROSE |
| `s3_exemples_mots.txt`, `s3_regard.pl/.txt` | « crown », « cross », « serpent » ; synsets et WOLF | 11D353 → *pate* |
| `s4_hierarchie.pl/.txt` | « hierarchie » : licences, échantillon de 25 (graine 11) | 7 justes, 18 fausses (mon jugement) |
| `s5_sortes.pl/.txt` | intersections des sortes candidates dans WordNet | 75 paires disjointes sur 136 (avec l'entité physique et l'abstraction) |
| `sortes_communes.pl` | la table candidate et INV-S2 des sondes S6 à S8 | 74 paires |
| `s6_classement.pl`, `s6_classement.txt` (sans INV-S2), `s6_classement_coherent.txt` | C-cls sur 226 clés | 45, puis 18 fixées |
| `s7_soeurs.pl`, `s7_soeurs_sans_bot.pl/.txt` (sans ⊥ ni INV-S2), `s7_soeurs.txt` (⊥, sans INV-S2), `s7_soeurs_coherent.txt` | C-sœurs sur 89 familles | sans ⊥ : 139 clés sans témoin ; avec ⊥ : 54 fixées (dont JUNIPER faux), puis 20 avec INV-S2 ; 0 vide |
| `s7b_juniper.pl/.txt`, `s7c_chaine.pl/.txt` | l'erreur d'hyperonymie de *juniper* | *juniper* → *cypress* (le bois) → *substance* |
| `s8_coherence.pl/.txt` | synsets dont la lexfile contredit l'hyperonymie | 13 303 sur 68 416 |
| `s9_alignement.pl/.txt` | partenaires uniques et réciproques entre les deux libellés | 65 307 sur 71 561 |
| `s10_fan.pl/.txt`, `s10b_eventail.pl/.txt` | contre-modèle 41D262 ; inventaires WOLF | *groupie* ⊑ *fan* (personne) ; *éventail* : neuf sens dans WOLF |

Nota. S2 donne aussi des « éliminations » françaises sous 25F et 25G qui sont des artefacts de la sonde : *animal* et
*plante* ont leurs sens dans noun.Tops. Seules les lignes anglaises de S2 sont citées comme contre-exemples.
