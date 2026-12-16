# La fidélité de la compilation des définitions Iconclass : typologie des pertes, fonctions de la coordination, statuts (chantier A, 14/12)

Rôle : architecte formel. Brouillon d'étude, hors dépôt. Aucune modification du code, des données ou des documents.

Sources lues (lecture seule) : worktree `/home/user/oedipamaas-mesure-wt` (545b12c) : `oedipamaas/socle/requetes_iconclass.pl`,
`definitions.pl`, `libelles_iconclass.pl`, `requetes.pl`, `codage.pl` (statuts), `sortie_noyau.pl` ; `docs/FONDEMENTS.md`
§ 3 et 4, `NOYAU.md` § 3, 4 et 8, `LANGAGE_REFERENCE.md` § 1.7 à 1.9, 3.6 et 3.11, `INTERPRETATIONS_ADMISSIBLES.md` § 5,
`FONDEMENTS_SEMANTIQUES.md` (sortes de connaissances), `AUDIT_EXPRESSIVITE.md` § 3.4 et 3.8 ;
`/home/user/oedipamaas-docs-wt/docs/DECISION_Q1_EXHAUSTIVITE.md`. Données : `/home/user/donnees/base/requetes_index.pl`
(index du 07/12), `libelles_lus.pl`, `iconclass-data/txt/{en,fr}`, `iconclass-data/kw/en`. Échantillon ciblé de la
population c5 : `bancs_phase1/v3/precision_codage_libre/echantillon/population.jsonl` (comptage par notation seulement).
Les scripts d'exploration sont dans `outils/` (Python jetable : lecture d'index et de textes, aucune logique du moteur).
L'inventaire de l'agente chercheuse (`researcher_compilation_A/`) n'existait pas encore ; les comptes ci-dessous sont des
ordres de grandeur heuristiques, à confirmer par cet inventaire.

---

## 0. Résultat en dix lignes

1. **La direction exigée pour la sûreté est Q ⊑ Φ** : la requête compilée doit impliquer la lecture fidèle du libellé
   sous toute interprétation admissible (§ 1.3, S1). La direction inverse (Φ ⊑ Q) sert au rappel et à la condition
   nécessaire, jamais à la certification positive.
2. Une perte **structurelle** (relation, rôle, référent, événement, portée) est fausse sous **toute** interprétation :
   ni les hypothèses de sens ni la supervaluation ne la rattrapent (S5). La fidélité de la compilation est une
   condition préalable, orthogonale à la valeur de Belnap, à la robustesse et au statut de certification.
3. Le statut `compilee` ne vérifie aujourd'hui que le niveau 1 (une requête bien formée) et une approximation lexicale
   du niveau 3 (connexité, et couverture des seuls mots étiquetés NOUN, VERB, ADJ). Il ne dit rien des niveaux 2 et 4.
4. **Dix-sept types de perte** (§ 2), dont treize peuvent affaiblir la requête. Six mécanismes du compilateur produisent des
   requêtes `compilee` démontrablement plus faibles que le libellé (§ 7) : l'union de la ligne « classe », la couverture
   aveugle aux noms propres, aux numéraux, aux interjections, aux mots X et aux adverbes, la branche « genre », la
   branche « gabarit » appliquée aux subdivisions, le contexte coupé avant « : », et la portée de « or ».
5. **Escalade de sûreté (§ 7).** Ces requêtes s'établissent déjà sur des textes réels en c5 : 11D3 « Christ as adult »
   = `type(adult)`, 110 codes conditionnels ; 11D3281 « Christ as woman » = `type(woman)`, 58. Seules deux barrières
   empêchent aujourd'hui leur certification : les hypothèses lexicales, et l'absence de famille justifiée. Or la famille
   est une **forme** de requête, pas une construction. Justifier `genre/1/[[genre]]` sur 25H « landscapes »
   certifierait 11D31 « 'portraits' of Christ » pour tout portrait.
6. Les onze fonctions de la coordination et les constructions voisines (§ 3) : six ont une forme fidèle dans le langage
   actuel. Elles demandent pour cela d'être reconnues, et souvent `distincts`, `relation(_, of, _)`, le partage de
   variable ou `nombre`. Cinq ne se représentent pas fidèlement : le rapport thématique, la source textuelle, le lien
   œuvre–sujet du portrait, l'exclusion, la classe résiduelle. Elles sont alors partielles ou non prises en charge.
7. **Statuts proposés (§ 5)** : trois axes, la production (niveau 1), le rapport à la lecture (niveaux 2 à 4 :
   `equivalente`, `renforcee`, `suffisante_par_regle`, `affaiblie`, `deformee`, `ambigue`) et la qualification
   (niveau 5). Une famille se qualifie par construction et par règle, non par forme.
8. **Ambiguïté intrinsèque et perte d'une information explicite (§ 6)** : le critère porte sur le domaine du point
   structurel de Δ une fois appliquées les exclusions de C_Δ (le texte, l'autre langue, le parent, les sœurs, les
   enfants, les mots-clés, les notes). Un seul reste : la perte est une erreur. Plusieurs : on supervalue.
9. Une contradiction entre documents : le principe « sûr d'abord » (`definitions.pl`, décision du 24/11 : « une erreur de
   lecture rend une définition trop forte, jamais trop faible ») contredit la ligne « classe » de FONDEMENTS § 3.2,
   qui lit « and » comme une union, c'est-à-dire la lecture la plus faible. Résolution proposée : le principe l'emporte
   (`REVISION_FONDEMENTS.md`).
10. Il faut d'abord corriger de façon conservatrice, en marquant `partielle` toute perte démontrée. Les règles positives
    de compilation (conjonction avec relation, partage de variable, règle de désignation) relèvent de l'arbitrage
    (`REVISION_FONDEMENTS.md`, A1 à A8).

---

## 1. Cadre formel

### 1.1 Les objets

- **L** : le libellé d'une notation N dans une langue l (une unité : notation × langue).
- **R(L) = {Φ₁, …, Φₖ}** : les **lectures fidèles admissibles** de L. Ce sont des formules du langage de référence
  (`LANGAGE_REFERENCE.md` § 1.8 : ∧, ∨, ¬, ∃, quantifications, `Selon`), une par valeur admissible des **points
  structurels** de Δ (fonction d'une coordination, rattachement, portée, ellipse, forme du libellé :
  `INTERPRETATIONS_ADMISSIBLES.md` § 5.1). On a k = 1 si L n'est pas ambigu. Les points **lexicaux** de Δ (le sens d'un
  mot du libellé) ne sont pas dans R(L) : ils restent des points de l'espace d'interprétation (§ 5.3 du même document).
- **N** (abus de notation) : l'extension de la notation. Ce sont les situations figurées où elle s'applique selon les
  critères de FONDEMENTS § 4 (figuration, désignation, classement).
- **Q = (Q_s, Q_n)** : la requête compilée, suffisante et nécessaire (`LANGAGE_REFERENCE.md` § 1.9).

### 1.2 L'inclusion

**Q ⊑ Φ** : pour tout graphe G et toute interprétation admissible i (de ses points lexicaux, conjointement), si Q est
positivement établie sur G sous i (D⁺), alors Φ l'est aussi. C'est la relation que décide le comparateur `inclusion.pl`
quand Φ est dans le fragment des requêtes (`NOYAU.md` § 8 ; `LANGAGE_REFERENCE.md` § 3.11). Il rend `oui`, `non` avec
le graphe canonique pour contre-exemple, ou `indetermine`. Hors du fragment (Φ avec ¬ ou une quantification), la
relation se juge à la main, sur l'argument de la règle.

Q ≡ Φ : Q ⊑ Φ et Φ ⊑ Q.

### 1.3 Propositions

**S1 (la direction exigée pour la certification positive).** Si Q_s ⊑ Φ pour toute Φ ∈ R(L), et si chaque Φ ⊑ N,
alors toute certification positive de N par Q_s est correcte.
*Preuve.* La certification positive C⁺ de Q_s sous σ et H entraîne D⁺(Q_s) (T6, `LANGAGE_REFERENCE.md` § 3.6). Par
Q_s ⊑ Φ_j, D⁺(Φ_j) vaut pour la lecture j, quelle qu'elle soit, donc pour la lecture vraie. Par Φ_j ⊑ N, N vaut. Les
conditions propres à C⁺ (aucune prémisse niée, F_n sans appui négatif) passent par l'homomorphisme
(proposition de sûreté positive T21, § 3.11). ∎

**S2 (la direction inverse ne suffit pas : contre-modèle canonique).** Si Q_s ⋢ Φ, le comparateur exhibe un graphe G₀
(le graphe canonique d'une sélection de Q_s) où Q_s est établie et Φ ne l'est pas. G₀ ne contient que des assertions
positives de l'auteur, une par atome. Si Φ ≡ N, la certification de N sur G₀ est abusive. La partie de la définition
que Q_s conserve, seule, établit donc la notation.

**S3 (le renforcement est sûr pour le positif, pas pour le négatif).** Si Q_s ⊑ Φ strictement, S1 s'applique : le
renforcement ne coûte que du rappel. Mais la contraposition qui réfute N par la condition nécessaire demande N ⊑ Q_n
(`FONDEMENTS_SEMANTIQUES.md`, « condition nécessaire établie »). Aujourd'hui, Q_n est tirée de Q_s : ce sont les types et
les noms de Q_s (`necessaire/2`). Un renforcement de Q_s passe donc dans Q_n. Exemple : 11F42122 « Madonna (or Mary
alone) on the throne of Solomon, sometimes surrounded by virtues ». Q_s exige `type(virtue)` ; un texte qui nie les
vertus donnerait un appui négatif à Q_n, et la réfutation de N serait fausse. Le risque est **latent** : la sortie ne
rapporte aujourd'hui que des réfutations de la suffisante, de portée « substitution » (`sortie_noyau.pl`).

**S4 (l'ambiguïté intrinsèque : la supervaluation sur les lectures).** Si k ≥ 2 et qu'aucune source n'exclut une
lecture (§ 6), une requête légitime doit vérifier Q_s ⊑ Φ_j pour tout j. Si chaque Φ_j est représentable par une
requête Q_j, la **rencontre** ∧ⱼ Q_j, aux variables renommées à part, est la plus faible des requêtes qui impliquent
toutes les lectures. Elle s'écrit dans le langage actuel (un `et` de sous-requêtes à variables disjointes ; les
variables sont existentielles, de portée la requête entière, `NOYAU.md` § 3). Elle équivaut à « chaque lecture est
établie, chacune par sa propre substitution ».
*Ce n'est pas une règle générale de conjonction.* On conjoint des **lectures**, pas les termes d'une coordination. Pour
« godfather and godmother », les lectures sont {énumération : parrain ∨ marraine ; paire : parrain ∧ marraine ∧
distincts}. La rencontre est la lecture « paire », parce que paire ⊑ énumération. Pour un libellé dont une lecture
n'est pas représentable, la rencontre ne l'est pas non plus : la compilation est partielle.

**S5 (la séparation des trois plans).** Une perte structurelle ne dépend d'aucun point lexical. Si Q_s ⋢ Φ par la
structure (un atome, une relation, un rôle ou une variable manquent), G₀ peut n'employer que les mots mêmes du libellé :
il est un contre-modèle sous toute interprétation admissible. Aucune hypothèse de sens (`sens_suppose`, `lecture(sens)`)
et aucune robustesse sur les classes d'interprétations ne rend alors la conclusion juste. Il faut donc séparer :
- **la fidélité de la compilation**, une propriété du couple (L, Q), établie avant tout texte ;
- **la valeur de Belnap** de Q dans une interprétation, et sa **robustesse** sur les interprétations ;
- **le statut de certification**, avec ses hypothèses.
Une conclusion « sous hypothèses » d'une requête affaiblie est fausse sous ses propres hypothèses : elle n'est pas une
conclusion conditionnelle légitime.

### 1.4 Les conditions suffisantes légitimes non équivalentes

Trois sortes, et elles seules (Q_s ⋢ N n'est jamais légitime) :

| sorte | condition formelle | exemple | ce qu'il faut pour la certifier |
|---|---|---|---|
| **(a) renforcée** | Q_s ⊑ Φ strictement, pour toute Φ ∈ R(L) | « sometimes surrounded by virtues » lu comme exigé ; « Christ and prayer » réduit à la branche « Christ praying » (73C91), qui implique la rubrique | S1 suffit. Q_n ne se tire pas de Q_s (S3) |
| **(b) équivalente modulo K** | Q_s ∧ K ⊑ Φ : la contrainte omise est impliquée par les autres au moyen d'une inclusion **attestée** de K | « the apostle Peter » : `nom(PETER)` (la description est une contrainte de compatibilité, FONDEMENTS § 4.2) | l'inclusion attestée, citée dans la justification de la règle |
| **(c) suffisante par règle déclarée** | Φ ⊑ Φ′ ⊑ N, où Φ′ affaiblit Φ selon une règle décidée par la propriétaire, et Q_s ⊑ Φ′ | la désignation d'un épisode (FONDEMENTS § 4.2) : « Cadmus and Harmonia », sous l'histoire de Cadmus, s'établit si Cadmus est désigné et si Harmonia (la différence) l'est aussi, avec `distincts` | la règle, nommée dans la raison de compilation ; une qualification empirique de la règle (niveau 5), puisque Φ′ ⊑ N est une thèse sur l'usage d'Iconclass, non une déduction |

« La définition complète » n'est donc pas le critère. Le critère est l'implication de la lecture fidèle, ou d'un
affaiblissement de celle-ci que fonde une règle déclarée. La sorte (c) est la seule où la requête est plus faible que
le libellé littéral. Elle n'est légitime que par la règle, jamais par une omission silencieuse du compilateur.

---

## 2. Typologie des pertes

Effet logique : **A** = affaiblissement (Q ⋢ Φ, Φ ⊑ Q : trop permissive, risque de certification abusive) ; **R** =
renforcement (Q ⊑ Φ, Φ ⋢ Q : omission ; sûr pour le positif, dangereux pour Q_n) ; **D** = déformation (ni l'une ni
l'autre : les deux risques). Exemples réels lus dans `requetes_index.pl` (Q_s, statut, raisons).

| # | perte | définition | effet | exemple réel (notation, langue : libellé → Q_s actuelle, statut) |
|---|---|---|---|---|
| P1 | **union indue** | une coordination qui n'est ni une énumération ni une alternative est lue comme `ou` : chaque terme seul suffit | A | 73C9 en « Christ and prayer » → `ou([type(christ), type(prayer)])`, compilee ; 92I75 en « Scylla and Charybdis » → `ou([nom(SCYLLA), nom(CHARYBDIS)])`, compilee ; 41B111 en « flint and steel » (fr « briquet », un seul objet) → `ou([type(flint), type(steel)])`, compilee ; 11D51, 11D52, 73E4 (`ou(..., type(christ))`), compilee |
| P2 | **conjonction indue** | une énumération ou une alternative est lue comme `et` | R | la branche « scène » met tous les segments ensemble (`exigences_propres(scene)`, « tout ensemble ») ; l'effet est le même dans la rencontre S4 quand l'énumération était la seule lecture |
| P3 | **conjonction sans relation** (relation perdue) | les termes sont exigés, mais pas le lien qui les unit (possession, parenté, « with », « of ») ; `distincts` manque | A | 24C216 « Mercury and his children » : une conjonction `et([mercury, child])` serait de cette sorte (la décision de la propriétaire) ; 11H(VINCENT)692 en « … with a millstone tied to it » → `propriete(millstone, tie)`, le lien au corps est perdu, compilee ; 11F21 fr « Marie enfant » → `et([enfant, MARIE])`, partielle (non_lie : correctement signalée) |
| P4 | **référent perdu** | un participant du libellé n'a aucun atome | A | 11D3281 en « Christ as woman » → `type(woman)`, compilee (« Christ » est étiqueté INTJ) ; 95A(CADMUS)21 en « Cadmus and Harmonia » → `et([type(x,cadmus), type(x,hero)])`, compilee (Harmonia perdue) ; 11B1 en « Trinity represented by tripartite symbols » → `ou([genre(represent), genre(symbol), genre(tripartite)])`, compilee |
| P5 | **rôle perdu** | l'événement est gardé, mais un de ses participants n'a pas son rôle (ou pas d'atome du tout) | A | 11B3222 en « Christ showing his wounds » → `et([type(wound), evenement(show), role(show, patient, wound)])`, compilee : saint Roch montrant sa plaie suffit |
| P6 | **événement perdu** | l'action ou l'état du libellé n'est pas représenté | A | 95A(CADMUS)3 en « most important deeds: Cadmus founding the city of Thebes » → `et([type(x,cadmus), type(x,hero)])`, compilee |
| P7 | **modificateur perdu** | un adjectif, un adverbe ou une parenthèse restrictifs manquent. *Si le modificateur est un marqueur de facultatif (« sometimes », « usually », « e.g. »), sa perte est un R* | A (ou R) | 11H(VINCENT)692 en : « overboard » (ADV) perdu, compilee ; 11L22 en « separate representations ~ the ten commandments » : `separate` devient un `genre` en union |
| P8 | **quantification perdue** | un numéral ou un quantificateur du libellé manque. Deux cas : cardinalité figurée (A), ou épithète d'un ensemble canonique (souvent sans effet, mais le numéral désambiguïse parfois un sens : P16) | A / D | 11D3124 en « 'Vera Icon', held up by the four symbols of the evangelists » : `four` perdu, un seul symbole suffit, compilee ; 11B31 en « Trinity as three persons » : `three` perdu ; 11G1 en « the nine choirs of angels » : `nine` perdu, et un chœur d'anges chantant établit la hiérarchie céleste |
| P9 | **portée** | un modificateur, une coordination ou un contexte s'attachent au mauvais constituant | A ou D | 11I426 en « the Tetramorph: human figure with four or six wings » → `ou([et([figure, human]), type(wing)])`, compilee dans les deux langues : « or » coordonnait des numéraux, et toute figure humaine suffit ; 73C71 en « Christ and his twelve apostles: calling, mission and Transfiguration » → `ou([transfiguration, calling, mission])`, compilee : le contexte avant « : » est coupé (`defini/2`) |
| P10 | **apparence ou rôle réduit à un type** (« X as Y » → Y) | le porteur X de l'apparence disparaît ; seul le type de l'apparence reste | A | toute la série 11D32xx en : « Christ as physician / host / angel / pilgrim / woman / adult / youth » → `type(Y)`, compilee (le fr garde `nom(CHRIST)` et `relation(en|comme)`) |
| P11 | **référence textuelle prise pour un type** | un livre, des chapitres ou une source deviennent `type(nom commun)` | D | 71F2 « Judges 6-12 » → `type(judge)` (fr `type(juge)`), compilee ; 73G1 « Revelation 1-3 » → `type(revelation)`, compilee |
| P12 | **ellipse mal résolue** | le matériau élidé n'est pas restitué, ou l'est au mauvais segment | A ou R | 42B741 en « father and child(ren), man and child(ren) » → `ou([father, child, man, child])`, partielle ; le fr « le père avec son (ses) enfant(s) » montre que chaque « and » forme une paire |
| P13 | **figuration changée en classement** (branche « genre ») | tous les mots pleins d'un libellé de genre deviennent des `genre(W)` en union | A massif, D | 11D31 « 'portraits' of Christ » → `genre(portrait)`, compilee ; 11F22 « 'portraits' of Mary » → `genre(portrait)` ; 25H1 « landscapes in the temperate zone » → `ou([genre(landscape), genre(temperate), genre(zone)])` ; 11B12 → `ou([genre(head), genre(person), genre(represent), genre(three)])`. En : 199 requêtes `genre` compilee, dont 192 en `ou` ; même nombre en fr |
| P14 | **différence spécifique perdue** (subdivision d'une notation à nom) | la branche « gabarit » s'applique à N = Racine(NOM)Suffixe, mais ne lit pas le libellé propre de la subdivision : toutes les sœurs ont la même requête | A (masqué par P15) | 95A(CADMUS)2, 95A(CADMUS)21, 95A(CADMUS)3 → tous `et([type(x,cadmus), type(x,hero)])` ; 95B(CASSANDRA)51, 95B(JOCASTA)12… En : 1 009 requêtes `gabarit` compilee à suffixe après la parenthèse |
| P15 | **nom propre lu comme type, ou type lu comme nom** | `type(x, cadmus)` pour un individu ; `nom(ARCHANGELS)` pour un nom commun à majuscule | D (en pratique R : souvent insatisfaisable) | 95A(CADMUS)21 `type(x,cadmus)` ; 11G18 en « the seven Archangels » → `nom(ARCHANGELS)` ; 11N3 en « the Seven Deadly Sins » → `nom(SINS)` |
| P16 | **sens substitué** | le libellé marque explicitement un sens non littéral (guillemets, terme technique entre parenthèses, numéral), et la requête prend le sens littéral | D | 24C216 « Mercury and his children ('Planetenkinder') » : les « enfants » sont les gens nés sous la planète, pas des enfants ; 11G1 « choirs » (ordres angéliques) |
| P17 | **exclusion ou résidu perdus** | « (not in biblical context) », « (other) » : la condition négative ou le défaut en monde fermé est omis en silence | A | 11I11 en « the four major prophets (not in biblical context): Isaiah, Jeremiah, Ezekiel, Daniel » → union des quatre noms, compilee : Daniel dans la fosse aux lions suffit ; 11D318 « (other) 'portraits' of Christ » → `genre(portrait)` |

**Le cas des deux langues.** Une même notation reçoit souvent deux requêtes non équivalentes : 1 572 notations sont
compilee en en et en fr avec des familles différentes. Une divergence de structure (`ou` contre `et`, une relation
présente d'un côté seulement, un nombre de variables différent) prouve qu'**au moins une** des deux requêtes est
infidèle (§ 6).

---

## 3. Les fonctions de la coordination et les constructions voisines

Notations des formes : `x, y, e` des variables ; les types sont des lemmes, ou des identifiants de concept de K (un
entier est un type valide : `requetes.pl`, `type_valide/1`).

### 3.1 Énumération taxonomique
- **Sens.** Chaque terme est une espèce couverte par la notation : « hearth and stove », « monks and nuns », « beasts of
  prey: lion », « prophets: Isaiah, Jeremiah… ».
- **Reconnaissance.**
  - Chaque segment est un groupe nominal nu : ni possessif, ni « as », ni verbe, ni « with », « of » entre les termes.
  - Les têtes sont co-hyponymes, avec un hyperonyme commun proche, ou un hyperonyme commun avec la tête du parent.
  - Les mots-clés `kw` listent les termes séparément.
  - L'autre langue énumère aussi.
  - **Contre-indices** : l'autre langue donne un seul mot (41B111 « briquet ») ; une paire lexicalisée (« cup and
    saucer », « flint and steel ») ; des noms propres de deux individus.
- **Forme fidèle.** `ou([type(x,T1), …, type(x,Tn)])` (le nombre grammatical est neutre). **Statut** : `equivalente`.

### 3.2 Variantes et alternatives
- **Sens.** Plusieurs façons de dire la même chose, ou une alternative explicite : « courtesan, hetaera », « or »,
  « and/or », « (or standing beside) », « alternatively ».
- **Reconnaissance.**
  - Le synset commun de WordNet, ou les mots-clés.
  - « or », « and/or » entre constituants **de même niveau**. La portée de « or » doit être vérifiée : en 11I426,
    « four or six » coordonne des numéraux (P9).
- **Forme fidèle.** `ou([...])` sur la même variable. **Statut** : `equivalente`.

### 3.3 Coordination d'entités (coprésence)
- **Sens.** Deux figures ou plus doivent être présentes, sans autre relation dite : « Scylla and Charybdis »
  (probablement), « Adam and Eve » dans un sens générique.
- **Reconnaissance.**
  - Des noms propres d'individus distincts, ou des groupes nominaux définis.
  - Le parent n'est ni une histoire ni un épisode.
  - Aucun prédicat.
- **Forme fidèle.** `et([nom(x,[A]), nom(y,[B]), distincts(x,y)])`. `distincts` est indispensable : il n'y a pas de
  distinction implicite (`NOYAU.md` § 3). Sans lui, « father and child » serait satisfait par un seul référent, père et
  enfant de quelqu'un. **Statut** : `equivalente` si la lecture est la coprésence.
- **Limite.** Si le couple désigne une **histoire** (« Cadmus and Harmonia », « Vulcan and Venus »), la coprésence est
  plus faible que Φ. Elle n'est légitime que par la règle de désignation (sorte (c), § 1.4) : sous un parent « (story
  of) X », avec la différence désignée. **Statut** : `suffisante_par_regle(designation)`.

### 3.4 Composition de scène
- **Sens.** Plusieurs sous-scènes ou groupes dans une même image, avec des référents partagés : « Christ and his
  apostles on the Mount of Olives ».
- **Reconnaissance.**
  - Une coordination suivie d'un complément commun : le lieu, « with », « in the background ».
  - Les possessifs renvoient au premier terme.
- **Forme fidèle.** Un `et` des sous-graphes, avec des variables partagées, `relation(_, on, m)` pour chaque terme que
  le complément commun gouverne (portée distributive), et `distincts` entre les participants. Exemple pour 73E4 :
  `et([nom(c,[CHRIST]), type(a,apostle), relation(a,of,c), nom(m,['MOUNT OF OLIVES']), relation(c,on,m), relation(a,on,m), distincts(c,a)])`.
- **Limite.** Les repères du plan de l'image (« in the background », « on the left ») ne sont pas des atomes de requête
  (FONDEMENTS § 5 : ce sont des autorisations). Quand ils distinguent la notation de ses sœurs, la compilation est
  partielle.

### 3.5 Relation entre personnages
- **Sens.** Un événement ou une relation explicites entre des figures : « Christ and the woman of Samaria: sitting at
  Jacob's well he asks her for a drink », « dispute between St. Barbara and her father ».
- **Reconnaissance.** Un verbe ou un nom d'action ; « between X and Y » ; des pronoms qui reprennent.
- **Forme fidèle.** `evenement(e,P)`, avec `role(e, agent|patient|destinataire|theme|instrument|lieu, _)` et
  `distincts`.
- **Limites.**
  - Les relations **réciproques ou collectives** (« X and Y embracing », « dispute between ») : les deux sont agents,
    et rien ne dit « l'un l'autre ». La forme `role(e,agent,x), role(e,agent,y)` est plus faible que la réciprocité.
    Elle reste suffisante si l'on admet que la coparticipation à « embrace » vaut l'étreinte mutuelle (thèse lexicale,
    à attester).
  - Les rôles hors des six (expérient, bénéficiaire, comitatif) n'existent pas.

### 3.6 Relation personnage–objet
- **Sens.** « woman with a child », « Christ with craftsman's tools », « St. X holding a book ».
- **Forme fidèle.** `relation(x, with, y)` ; ou `evenement(e, hold)` avec `role(e, agent, x)` et `role(e, patient, y)`.
  Le génitif saxon s'écrit `relation(y, 's, z)` (déjà produit en 11D3279). **Statut** : `equivalente`. Le rappel dépend
  de la table des relations (décision 35), non de la sûreté.

### 3.7 Possession, parenté, appartenance
- **Sens.** Un possessif ou un génitif lie le possédé au possesseur : « Mercury and his children », « Christ and his
  prefigurations », « Christ showing his wounds », « St. Barbara and her father », « daughters of Lot ».
- **Reconnaissance.** Un déterminant possessif (his, her, their ; son, sa, ses) dont l'antécédent est un terme
  précédent ; « of » ; « 's ».
- **Forme fidèle.** `et([nom(x,[M]), type(y,T), relation(y, of, x)])`. La relation n'est **ni** une union **ni** une
  conjonction de deux types indépendants (décision de la propriétaire). Une parenté portée par un nom relationnel
  (« her father ») s'écrit `type(f, father), relation(f, of, b)`.
- **Limites.**
  - Le **sens** du nom relationnel peut sortir de K : « children » (Planetenkinder) n'est pas « enfant ». Si K n'a pas
    le concept, `type(y, child)` est une substitution (P16), et la compilation est partielle. S'il l'a, on écrit
    `type(y, Id)`.
  - Le possessif sans antécédent nommé (« his wounds » seul) suppose la coréférence au sujet de la phrase.
  Exemple : 24C216 est **partiel** dans le langage actuel, faute de sens « Planetenkinder » dans K. 11B3222 est
  **représentable** : `et([nom(c,[CHRIST]), evenement(e,show), role(e,agent,c), type(w,wound), role(e,patient,w), relation(w,of,c)])`.

### 3.8 Coordination personnage–événement (rubrique thématique)
- **Sens.** « X and [nom abstrait, nom d'action] » : « Christ and prayer », « Christ and meals ». C'est un intitulé
  **thématique** (« X considéré sous l'aspect de Y »). Ses enfants en donnent l'extension : 73C91 « Christ praying »,
  73C92 « Christ's conditions for prayer », 73C93 « the Lord's prayer ».
- **Reconnaissance.**
  - Le second terme est un nom de `noun.act`, `noun.cognition` ou `noun.communication`, sans déterminant.
  - La notation a des enfants qui le reprennent.
  - L'autre langue emploie « ~ » (73C726 fr « Jésus-Christ ~ repas »).
- **Forme fidèle.** **Aucune.** Le rapport thématique (« au sujet de ») n'est pas une relation figurée, et le langage n'a
  pas d'atome de sujet.
- **Formes légitimes non équivalentes.**
  - Une branche renforcée (sorte (a)), tirée d'un enfant : `et([nom(c,[CHRIST]), evenement(e,pray), role(e,agent,c)])`.
  - Ou bien le type **rubrique** : aucune condition propre, atteinte par les descendants (FONDEMENTS § 3.2).
  **Statut** sans l'une ni l'autre : `non_prise_en_charge(rapport_thematique)`.
- **Limite d'exécution.** « Atteinte par ses descendants » n'est pas implémentée. `codage.pl` ne clôt pas par les
  ancêtres.

### 3.9 Rôle ou apparence (« X as Y »)
- **Sens.** Une figure X représentée sous l'apparence ou dans le rôle Y : « Christ as gardener / woman / physician »,
  « Mary as child », « Trinity as three persons », « the Soul as bride of Christ ».
- **Reconnaissance.** « as », « en », « comme », « sous la forme de », « represented as » ; X est un nom propre ou un
  nom d'individu.
- **Forme fidèle**, deux cas :
  - **Y est une apparence de la figure X** (accord au singulier) : la **même variable**,
    `et([nom(x,[CHRIST]), type(x, woman)])`. C'est la forme la plus exacte : la figure est Christ, et elle est (figurée
    en) femme.
  - **Y est un groupe ou une autre entité** (Trinity → three persons) :
    `et([type(t,trinity), type(p,person), nombre(p,3), relation(t, as, p)])`. La relation littérale « as » est déjà
    produite pour 11B31 en, et la française pour « en » et « comme ».
  **Statut** : `equivalente`, une fois X reconnu.
- **Limite.** « X as symbol of Y » est une désignation allégorique (type concept) : `non_prise_en_charge`.

### 3.10 Référence textuelle, biblique ou mythologique
- **Sens.** Le libellé **est** une référence : « Judges 6-12 », « Revelation 1-3 ». Son extension est celle des
  épisodes du passage (les enfants). Entre parenthèses, la référence est un simple renvoi : « (Matthew 5-7) ».
- **Reconnaissance.**
  - Une liste fermée de livres (Bible, Ovide…) suivie de numéros (`\d+(-\d+)?`, `\d+:\d+`).
  - Le parent est une rubrique de livre.
- **Forme fidèle.** Aucune. La source textuelle d'une scène n'est pas un prédicat de requête. Le renvoi entre
  parenthèses, lui, reste hors définition (FONDEMENTS § 3.3), et c'est juste.
- **Statut** : `non_prise_en_charge(reference_textuelle)`, ou bien rubrique atteinte par ses descendants. **Jamais**
  `type(judge)`.

### 3.11 Construction elliptique
- **Sens.** Une partie élidée se reprend d'un segment voisin.
  - « miraculous activities and events » : des événements miraculeux.
  - « father and child(ren), man and child(ren) » : deux paires.
  - « Christ and Mary as bridegroom and bride » : un « respectivement ».
- **Reconnaissance.**
  - Un segment réduit à sa tête.
  - Un parallélisme (deux « and » séparés par « , »).
  - « as A and B » après « X and Y ».
- **Forme fidèle.** La lecture reconstruite, selon sa fonction (§ 3.1 à 3.9). Pour 11D3311 :
  `et([nom(c,[CHRIST]), type(c,bridegroom), nom(m,[MARY]), type(m,bride), distincts(c,m)])`.
- **Limite.** Si la reconstruction n'est pas unique, on prend la rencontre des reconstructions (S4) quand chacune est
  représentable ; sinon la compilation est partielle.

### 3.12 Constructions voisines hors de la liste, où la perte est démontrée
- **Genre ou mode** (P13).
  - Seuls les mots de genre deviennent `genre(W)`. Les autres sont des conditions de figuration, exigées.
  - « 'portraits' of Christ » demande le **sujet du portrait**, un lien œuvre–référent qu'aucun atome n'exprime :
    `genre(_)` est d'arité 0 sur l'œuvre. La forme `et([genre(portrait), nom(x,[CHRIST])])` est plus faible (un
    portrait de donateur avec un Christ au fond la satisfait).
  - **Statut** : `partielle(sujet_du_genre_non_representable)`. Le seul cas `equivalente` est le libellé de genre pur
    (25H « landscapes »).
- **Subdivision d'une notation à nom** (P14). Le libellé propre de la subdivision porte la différence (FONDEMENTS
  § 4.2). Il se compile selon sa fonction ; à défaut, la compilation est `partielle(difference_non_lue)`.
- **Contexte avant « : »** (P9). Le « : » introduit soit un hyponyme d'une catégorie (« beasts of prey: lion » : la
  catégorie est impliquée), soit une liste d'aspects d'un contexte restrictif (73C71 : « Christ and his twelve
  apostles: … »).
  - Critère : le terme défini est-il un hyponyme de la tête d'avant « : » dans K ?
  - Si oui, le contexte est impliqué. Sinon, il est exigé ; et s'il est non représenté, la compilation est
    `partielle(contexte_coupe)`.
- **Exclusion et classe résiduelle** (P17). Le langage des requêtes n'a pas de négation (`NOYAU.md` § 3). La
  compilation est `partielle(exclusion_non_representee)`, tant que FONDEMENTS § 4.4 (les défauts) n'est pas
  implémenté comme hypothèse nommée.

---

## 4. Les limites d'expressivité identifiées (langage actuel, noyau actuel)

| limite | constructions touchées | ce qui manque exactement | statut à donner |
|---|---|---|---|
| L1 rapport thématique | « X and prayer », « X ~ meals », rubriques | un atome « au sujet de » ; ou la clôture « atteinte par les descendants » au codage | non_prise_en_charge, ou renforcée par une branche (arbitrage A5) |
| L2 source textuelle | « Judges 6-12 », « Revelation 1-3 » | un prédicat de source narrative ; ou la clôture par les descendants | non_prise_en_charge |
| L3 sujet d'un genre | « 'portraits' of X », « representations of the Trinity », « view of X » | un lien entre l'œuvre et un référent (`genre` est d'arité 0) | partielle |
| L4 négation et défaut | « (not in biblical context) », « (other) », « without » | `non/1` gardé (LANGAGE_REFERENCE § 1.8, non implémenté) ; un défaut nommé (§ 4.4) | partielle (exclusion), non_prise_en_charge (négation : déjà fait) |
| L5 réciprocité, rôles manquants | « X and Y embracing », « dispute between » | « l'un l'autre » ; les rôles comitatif et expérient | partielle si la réciprocité distingue la notation ; sinon `role(agent)` × 2, suffisante par une thèse lexicale à attester |
| L6 sens explicite hors de K | « 'Planetenkinder' », « choirs » d'anges | aucun manque **du langage** (`type(X, Id)` accepte un concept) : c'est **K** qui manque du concept | partielle tant que K ne l'a pas |
| L7 repères du plan de l'image | « in the background », « on the left » dans le libellé | des atomes de position (ce sont des autorisations, FONDEMENTS § 5) | partielle si le repère distingue la notation |
| L8 quantification universelle ou exclusive | « alone », « all », « only » | voulu (AUDIT_EXPRESSIVITE § 3.4 (4)) ; « au moins k » s'écrit par k variables `distincts` ; le nombre dit, par `nombre/2` | partielle pour l'universel ; equivalente pour le nombre dit |
| L9 symbole, allégorie | « X as symbol of Y », personnifications | le pont allégorique (C8, C9) | non_prise_en_charge (déjà) |

**Ce qui est représentable aujourd'hui et que le compilateur ne produit pas** (ni le langage ni le noyau ne sont en
cause) : `relation(y, of, x)` pour les possessifs ; le partage de variable pour « X as Y » ; `distincts` dans les
coordinations d'entités ; `nombre(x, K)` pour les numéraux ; la rencontre des lectures (S4). C'est une affaire de
**reconnaissance** des fonctions, à faire en Prolog dans la grammaire des libellés.

---

## 5. Statuts de compilation proposés (les cinq niveaux)

### 5.1 Les niveaux

| niveau | propriété | qui la décide | comment |
|---|---|---|---|
| 1 réussite syntaxique | Q bien formée (`bien_formee/2`) ; une règle déclarée s'est appliquée | le compilateur | mécanique |
| 2 fidélité | Q_s ≡ Φ (et R(L) a une seule lecture) | la preuve de la règle, et le banc | la règle de la construction C a une preuve « si L est de la construction C, alors Q ≡ Φ » ; la reconnaissance de C se mesure |
| 3 conservation des contraintes | chaque contrainte explicite c de Φ (atome, relation, rôle, modificateur, nombre, exclusion, portée) a son répondant : Q_s ⊑ c | les détecteurs du compilateur, plus le banc | couverture **de tous les mots** (catégories ouvertes, PROPN, NUM, INTJ et X compris), connexité, collision de sœurs, divergence des langues |
| 4 condition suffisante valide | Q_s ⊑ Φ pour toute Φ ∈ R(L) (S1), ou Q_s ⊑ Φ′ par une règle déclarée (sorte (c)) | la règle, plus le banc | 3 ⇒ 4 ; 4 sans 3 seulement par les sortes (b) et (c) |
| 5 qualification empirique | le taux d'affaiblissement de la **construction**, mesuré sur un banc scellé, est sous le seuil | le banc indépendant (`PROTOCOLE_BANC.md`) | par construction × règle × langue |

### 5.2 Les statuts (le statut actuel `compilee` est éclaté)

- **production** : `produite` | `invalide` | `non_prise_en_charge(Raison)`.
- **rapport à la lecture**, donné par la règle et corrigé par les détecteurs :
  - `equivalente` : niveaux 2, 3 et 4 ;
  - `renforcee` : niveaux 3 et 4, pas 2. La Q_n doit alors être compilée à part, et plus faible que Φ ;
  - `suffisante_par_regle(R)` : niveau 4 sans 3, avec R nommée (désignation, redondance par K) ;
  - `affaiblie(Pertes)` : le niveau 4 échoue ; les pertes sont P1 à P17 (c'est la `partielle` actuelle, rendue précise) ;
  - `deformee(Pertes)` : le niveau 4 échoue, et Q_n n'est pas sûre non plus ;
  - `ambigue(Lectures)` : R(L) a plusieurs lectures. Il se combine avec l'un des statuts précédents, évalué par rapport
    à **toutes** les lectures (S4).
- **qualification** : `qualifiee(Construction, Regle, Banc, Borne)` | `non_qualifiee`.

### 5.3 Ce que chaque statut autorise

| statut de compilation | code au mieux (`codage.pl`) | usage |
|---|---|---|
| affaiblie, deformee, invalide, non_prise_en_charge | `candidat` (s'il y a une Q_s) ou rien | exploration, classement des candidates, diagnostic ; jamais une certification ; la nécessaire ne réfute jamais si `deformee` |
| equivalente, renforcee ou suffisante_par_regle, non qualifiée | `etablissable` | exploratoire, comme aujourd'hui sans famille justifiée |
| equivalente, renforcee ou suffisante_par_regle, **qualifiée** (niveau 5) | `etabli` (avec les autres conditions du noyau : certification sans hypothèse, vérificateur) | production |
| ambigue + l'un des trois statuts sûrs, **par rapport à toutes les lectures** | comme la ligne correspondante | sinon, comme `affaiblie` |
| réfutation par Q_n (C⁻) | seulement si N ⊑ Q_n est établi : `equivalente`, ou une Q_n compilée à part et prouvée plus faible | — |

**La « famille justifiée » de l'invariant I3** doit être indexée par **construction et règle** (par exemple
`classe/coordination_possessive/r_possessif`), et non par la forme `Type/NA/Formes`. Avec la forme, une justification
obtenue sur des énumérations vraies (`classe/2/[[type]]` : « hearth and stove ») s'étendrait à « Christ and prayer » et
à « flint and steel », qui ont la même forme.

---

## 6. Ambiguïté intrinsèque ou perte d'une information explicite

**Le critère (opérationnel).** Pour un point structurel p de Δ (la fonction d'une coordination, une portée, une
ellipse, le rôle d'un « : »), on note V(p) son domaine **après** les exclusions de C_Δ. Les sources admises sont :
1. le libellé lui-même : possessifs, prépositions, numéraux, guillemets, parenthèses ;
2. le libellé de l'autre langue ;
3. le parent (24C21 explique « children ») ;
4. les sœurs : un même gabarit de libellé fixe la fonction ;
5. les enfants : 73C9 est thématique ;
6. les mots-clés `kw` ;
7. les notes d'Iconclass.

Chaque exclusion cite sa source (`INTERPRETATIONS_ADMISSIBLES.md` § 5.1). Si |V(p)| = 1, toute requête qui n'implique
pas l'unique lecture **perd une information explicite** : c'est une erreur de compilation, corrigible. Si |V(p)| ≥ 2,
l'ambiguïté est **intrinsèque**, et l'on applique S4 : la rencontre si elle est représentable, sinon le statut partiel.

**Le test au banc.** L'annotateur donne la lecture et, pour chaque lecture qu'il écarte, la source qui l'écarte. Le
désaccord de deux annotateurs ne suffit pas à conclure à l'ambiguïté. L'arbitre décide :
- si une source exclut une lecture, la perte est explicite ;
- si aucune n'exclut, l'ambiguïté est intrinsèque.

**Exemples.**

| libellé | lectures a priori | source qui décide | verdict |
|---|---|---|---|
| 24C216 « Mercury and his children ('Planetenkinder') » | énumération, coprésence, possession | « his » et 'Planetenkinder' (le libellé) ; le parent 24C21 | explicite : possession, avec un sens non littéral |
| 73C9 « Christ and prayer » | énumération, coprésence, « Christ praying », thématique | les enfants 73C91 à 73C93 | explicite : thématique |
| 41B111 « flint and steel » | énumération, objet composite | le fr « briquet » | explicite : objet composite |
| 42B741 « father and child(ren), man and child(ren) » | quatre types en union, deux paires | le parallélisme ; le fr « le père avec son (ses) enfant(s) » | explicite : deux paires, avec parenté pour la première |
| 11Q73213 « godfather and godmother » | énumération, paire (baptême) | aucune décisive (fr « parrain et marraine », pas d'enfant ni de mot-clé) | intrinsèque : rencontre = la paire avec `distincts` (S4) |
| 92I75 « Scylla and Charybdis » | coprésence, énumération | à juger (le parent, les mots-clés) | au banc |

---

## 7. Constat de sûreté : escalade

**Fait démontrable.** Plusieurs formes `compilee` sont strictement plus faibles que leur libellé. Le graphe canonique de
la partie conservée établit la requête (S2).

**Fait observé** (population c5 des codes conditionnels, `precision_codage_libre/echantillon/population.jsonl`,
comptage par notation) :

| notation, langue | requête | codes conditionnels |
|---|---|---|
| 11D3 en | `type(adult)` | 110 |
| 11D3281 en | `type(woman)` | 58 |
| 24C216 en | union | 24 |
| 11B33 fr | `genre(représentation)` | 19 |
| 11C5 fr | `genre(représentation)` | 19 |
| 73C71 fr | union | 17 |
| 11D3283 en | `type(angel)` | 13 |
| 73C9 fr | union | 12 |
| 11D31 fr | `genre(portrait)` | 6 |
| 11F22 fr | `genre(portrait)` | 6 |

**Barrières actuelles.** Ces codes ne sont pas certifiés pour deux raisons seulement :
1. ils portent des hypothèses lexicales ;
2. aucune famille n'est justifiée (`codage:familles_justifiees/1` n'est pas affirmé).

Aucune des deux ne porte sur la fidélité.

**Ce qui lèverait la barrière sans corriger la compilation :**
- l'option (b) ou (c) de Q1 : attester l'exhaustivité ;
- la justification d'une famille par la forme.

Exemples :
- `genre/1/[[genre]]`, justifiée sur 25H, certifierait 11D31 et 11F22 pour tout portrait, et 11B33 et 11C5 pour toute
  « representation » dite de l'œuvre ;
- `classe/1/[[type]]` certifierait 11D3281 pour toute femme et 71F2 pour tout juge ;
- `classe/2/[[type]]` certifierait 73C9 pour toute prière.

**Risque masqué.** P14 (les subdivisions de notations à nom) n'est aujourd'hui inoffensive que par P15 : `type(x,
cadmus)` n'est presque jamais satisfait. Si l'on corrigeait P15 seule (le nom propre lu comme `nom`), plus d'un millier
de subdivisions anglaises deviendraient établies par la seule présence du héros. **Il faut corriger P14 avant P15, ou
en même temps.**

**Demande.**
1. Geler toute justification de famille et toute attestation Q1 jusqu'aux corrections conservatrices C1 à C9
   (`REVISION_FONDEMENTS.md`).
2. Ajouter les cas minimaux (`PROTOCOLE_BANC.md` § 9) aux tests avant toute correction.
