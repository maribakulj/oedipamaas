# Étude : la « compilation des définitions » comme cause d'omission (banc v3, mesure NOYAU 0.4, 73f4d38)

Rôle : prolog-engineer, mode étude (lecture et mesure ; aucune modification du dépôt ni de `/home/user/donnees/`).
Code lu : worktree `/home/user/oedipamaas-n04-wt` (ceae221). Mesure lue : `/home/user/donnees/bancs_phase1/v3/mesure_noyau04_73f4d38/`.
Brouillon : ce dossier (scripts, tableaux, liste complète paire -> types : `liste_paires_types.tsv`).

## 0. Résultat en six lignes

1. **Le décompte « compilation » est une étiquette de priorité, pas une cause mesurée.** `docs/NOYAU_0_4.md` § 9 : « première règle qui
   s'applique : 1. compilation non `compilee` -> compilation des définitions ». Le statut du noyau ne lit pas le statut de compilation
   (`satisfaction:satisfaire(K, G, Su, …)` ne reçoit que la requête ; `codage:statut/10` ne s'en sert que pour qualifier un code déjà
   établi). 168 omissions françaises (165 définitions `partielle`, 3 `non_prise_en_charge`) et 155 anglaises (149 + 5 + 1) portent l'étiquette
   parce que 127 définitions sur 216 ne sont pas `compilee`, non parce que la compilation les bloque.
2. **Preuve (contrefactuel moteur, 1494 paires x 3 configurations, 0 désaccord avec la mesure) :** en c3 et c4 aucune des 751 paires
   françaises n'est conclue, **même avec la condition nécessaire** (types et noms seuls, le plus faible que toute compilation contienne) :
   0/751. Les 168 omissions « compilation » portent toutes (168/168) une cause de lexicalisation une fois la règle 1 écartée.
   **Plafond du levier compilation seul sur le français : 0 conclusion** en c3 et c4.
3. **Typologie fermée** des constructions qui ne se compilent pas : 7 familles, 26 types fins (§ 2). La famille « complément prépositionnel
   non relié » pèse 61 définitions sur 127 (91 fr / 79 en au moins ; 64 fr / 53 en comme seul type bloquant).
4. **Ce qu'une compilation plus complète fait aux conclusions : elle en retire** (simulation, § 5) : liens ajoutés côté définition seulement ->
   0 gagnée, 8 perdues en c3/c4 (dont 5 que la référence dit `etablie`, 1 `ecartee`), 21 perdues en c2 (14 `etablie`). Le gain d'une
   compilation complète est l'**honnêteté de la suffisante** et l'**exploitabilité**, pas le rappel.
5. **Deux autres portes ferment la production de codes justifiés, quelle que soit la compilation** : aucune famille n'est justifiée
   (`codage:familles_justifiees/1` non affirmé : `docs/INTEGRATION_NOYAU.md` § 1, point 5 ; le meilleur statut est `etablissable`) et les K
   verticaux sont d'essai (`usage(tests)`). Les K verticaux ne donnent de sens qu'aux noms (fr : 584 occurrences sur 8271 de noms ; 0 verbe,
   0 adjectif, 0 préposition) ; 140 mots de requête sur 3641 ont un nœud.
6. **Priorité pour le français : la lexicalisation (K), pas la compilation.** Si les deux étaient parfaites, au plus **91 des 168** omissions
   « compilation » (136 des 261 avec les 45 `compilee`) n'auraient plus que la lexicalisation comme cause attribuée (§ 6).

## 1. Ce qui est mesuré, et comment

- Paire = un texte (fr ou en) contre la suffisante compilée de la définition de son cas. 216 cas, 1494 paires (751 fr, 743 en). Chaque cas a
  des textes dans les deux langues ; **la définition est toujours anglaise** (`langue_requete: en`), compilée par
  `outils/bancs/adaptateur_scene.pl`, qui appelle les prédicats du compilateur des libellés (`requetes_iconclass:graphe_requete/5`,
  `composes/2`, `mots_non_couverts/4`) sur la définition lue par le lecteur des descriptions (`interpretation:interpreter/5`).
- Statuts de compilation (c3 = c4 = c2, identiques) : 89 `compilee`, 126 `partielle`, 1 `non_prise_en_charge` (mn-016).
  Raisons des 127 définitions non compilées : `non_lie` 124 (le graphe de la requête a plusieurs composantes), `non_couvert` 11,
  `evenement_sans_participant` 7, `parenthese_non_lue` 1, `construction_negative` 1.
- Omission = la référence de développement dit `etablie` et le moteur ne dit pas `etablie` : fr 261, en 254 (sur 257 `etablie`). Étiquette
  « compilation » : fr 168, en 155. **c3 et c4 sont identiques paire par paire** (statuts, omissions, étiquettes) ; c1/c2 : fr 168, en
  151 / 155.
- Outils d'étude (hors dépôt, ce dossier) : Python pour lire les JSON de mesure et typer les constructions (comme `analyser.py` : analyse
  jetable de sorties, justifiée par l'indépendance vis-à-vis du moteur) ; un harnais Prolog (`contrefactuel.pl`, dérivé de `complement.pl`)
  qui rejoue le noyau sur des **variantes de la requête compilée**, avec le même K, les mêmes limites, le même lecteur. Contrôle : la
  variante « suffisante telle que compilée » redonne **le statut de la mesure sur les 1494 paires, en c2, c3 et c4 (0 désaccord)**.
  Le noyau lu est celui de ceae221 (code identique à 73f4d38 pour `socle/`).

## 2. Typologie fermée (127 définitions non compilées, c4)

Méthode : pour chaque composante non principale du graphe de la requête (raison `non_lie`), on lit dans l'analyse CoNLL-U de la définition
la dépendance du jeton sommet (`obl`, `nmod`, `conj`, `advcl`, `compound`…), sa préposition (`case`), sa marque (`mark`) et la tête qu'il
manque de joindre ; puis une règle déterministe (`typologie.py`) donne le type. Les raisons `non_couvert`, `evenement_sans_participant`,
`parenthese_non_lue`, `construction_negative` donnent les types K, L, M, N. Une définition peut avoir plusieurs types (94 en ont une seule
famille, 30 deux, 3 trois). **Une paire = une omission attribuée « compilation »**, comptée dans sa définition (fr, en). « Au moins » :
la définition porte ce type. « Seul » : c'est son unique famille.

### 2.1 Familles (définitions ; paires fr ; paires en)

| famille | au moins : défs / fr / en | seul : défs / fr / en | catégorie du déblocage (§ 3) |
|---|---|---|---|
| F1 analyse d'un gérondif étiqueté nom (« hermit reading… ») | 14 / 16 / 8 | 11 / 15 / 6 | (a) prétraitement ; ou (c) |
| F2 composé nominal non lexicalisé (« mountain landscape ») | 16 / 15 / 18 | 10 / 10 / 10 | (d) puis (a) |
| F3 complément prépositionnel non relié (« to soldiers », « from heaven », « above the head ») | 61 / 91 / 79 | 41 / 64 / 53 | (d) convention, puis (a) ; (c) pour le français |
| F4 coordination nominale (« a comb and a mirror », « hermit, monk or nun ») | 20 / 15 / 29 | 10 / 10 / 23 | (a) ; (d) pour le collectif |
| F5 lien entre événements (while, before, in order to, participiale, relative) | 40 / 58 / 53 | 18 / 28 / 19 | (b) en partie ; (a) ; (d) |
| F6 mot plein sans atome (« asleep », « aged ») ou parenthèse non lue | 11 / 11 / 12 | 3 / 2 / 3 | (a) |
| F7 négation (« without a halo ») | 1 / 3 / 1 | 1 / 3 / 1 | (b) |
| **Total** | **127 / 168 / 155** | | |

### 2.2 Types fins (défs ; fr ; en), « au moins » puis « seul type fin »

| type | au moins | seul |
|---|---|---|
| A1 gérondif étiqueté nom (défaut d'analyse du style titre sans déterminant) | 14 / 16 / 8 | 11 / 15 / 6 |
| A2 composé nominal non lexicalisé | 16 / 15 / 18 | 10 / 10 / 10 |
| B1 `obl` en « to » (destinataire ou terme du mouvement) | 20 / 30 / 18 | 15 / 26 / 13 |
| B2 `obl` de trajectoire (from, out of, into, towards, across) | 17 / 25 / 24 | 8 / 10 / 7 |
| B3 `obl` de position hors `lieu_case` (above, over, between) | 7 / 17 / 6 | 5 / 13 / 5 |
| B4 `obl` en « as » (personnification, identité) | 8 / 8 / 8 | 6 / 7 / 8 |
| B5 `by` non passif (« by the hand ») | 2 / 2 / 7 | 1 / 1 / 4 |
| B6 autres prépositions sur un nom (at, beside, in, on, with) | 8 / 12 / 13 | 3 / 2 / 8 |
| B7 `nmod` « of » non relié (« one of three goddesses », « ladder of ») | 3 / 5 / 8 | 1 / 1 / 4 |
| D1 coordination nominale | 19 / 14 / 25 | 9 / 9 / 19 |
| D2 alternative « or » compilée en conjonction | 1 / 1 / 4 | 1 / 1 / 4 |
| E1 proposition temporelle ou absolue (while, before, with) | 11 / 23 / 13 | 3 / 6 / 3 |
| E2 but (« in order to ») | 3 / 2 / 6 | 2 / 1 / 4 |
| E3 coordination de verbes (même sujet) | 2 / 7 / 2 | 1 / 4 / 1 |
| E4 relative | 3 / 5 / 8 | 0 / 0 / 0 |
| E6 participiale ou juxtaposée sans marque (« standing, holding a book ») | 21 / 24 / 24 | 8 / 11 / 6 |
| G `obl:unmarked`, `advmod` (« side by side », « Lot given wine ») | 2 / 4 / 4 | 0 / 0 / 0 |
| H sujet passif d'un autre événement | 2 / 1 / 4 | 0 / 0 / 0 |
| K mot plein sans atome | 10 / 10 / 12 | 2 / 1 / 3 |
| L événement sans participant | 6 / 10 / 8 | 0 / 0 / 0 |
| M parenthèse non lue | 1 / 1 / 0 | 1 / 1 / 0 |
| N négation (`construction_negative`) | 1 / 3 / 1 | 1 / 3 / 1 |

(B6 est la somme des 5 prépositions du détail dans `typologie_definitions.json`. Les comptes fins se recouvrent ; seuls ceux d'une même
ligne « total » de la famille ne le font pas.) La liste complète paire -> famille -> types fins -> cause hors compilation -> atomes
manquants à forme défectueuse est dans `liste_paires_types.tsv` (323 lignes = 168 + 155). Les constructions par définition sont dans
`typologie_definitions.json`.

### 2.3 Trois remarques sur les types

- **A1 est un défaut de requête, non une lacune** : « hermit reading in the wilderness » est lu avec `reading` nom (`compound`), d'où
  `type(v(e_1_2),reading)` à la place d'un événement `read` (dc-007, dc-008, mn-001, mn-018, pi-018…), `type(st)` pour « St », et des `meme/2`
  fautifs (rq-018, pi-024 : une personne identifiée à une action). La requête est fausse, pas seulement faible.
- **F5 mêle deux choses.** Les relations entre événements (« while », « before », « in order to ») ne s'écrivent pas : F2 de
  `docs/AUDIT_EXPRESSIVITE.md` (« aucune relation ne relie deux événements ») et § 3.5 (4). Les participiales à sujet partagé
  (« standing, holding a book », E6, E3) et les relatives (E4) sont, elles, des règles de lecture manquantes.
- **Les défauts de forme existent aussi dans les définitions `compilee`** (§ 4) ; ils ne passent pas par l'étiquette.

## 3. Catégorie de déblocage et gain par famille

Catégories : (a) compilateur ou lecteur, règle manquante sur une construction que le langage exprime ; (b) langage ; (c) lexicalisation ;
(d) décision sémantique. **Gain en paires (étiquette)** = paires dont l'étiquette « compilation » disparaîtrait si la famille était levée
seule (colonne « seul » de § 2.1). **Gain en conclusions** = mesuré par le contrefactuel (§ 5) ; il est borné par les omissions que le
noyau conclut déjà.

| famille | catégorie | gain étiquette seul (fr / en) | gain en conclusions fr, c3/c4 | gain en conclusions c2 (K historique) |
|---|---|---|---|---|
| F3 compléments prépositionnels | (d) la convention, puis (a) ; (c) prépositions françaises (aucune `sens/4` pour une préposition) | 64 / 53 | 0 | 0 gagnée, **21 perdues** si liens ajoutés d'un seul côté |
| F5 liens entre événements | (b) E1, E2, H ; (a) E3, E4, E6 sujet partagé ; (d) E6 absolu | 28 / 19 | 0 | n.d. (simulation non faite) |
| F4 coordination | (a) distribution du rôle d'un objet ; (d) collectif/distributif d'un sujet ; (a) « or » -> `ou` | 10 / 23 | 0 | 2 perdues (distribution) |
| F1 gérondif | (a) prétraitement ou analyse ; ou (c) réécrire la définition (hors périmètre : bancs) | 15 / 6 | 0 | 0 (aucune conclusion dans ces défs) |
| F2 composés | (d) relation implicite, puis (a) | 10 / 10 | 0 | 0 |
| F6 mots sans atome | (a) lecteur des prédicats adjectivaux | 2 / 3 | 0 | 0 |
| F7 négation | (b) `non/1` (audit § 3.6 (4)) | 3 / 1 | 0 | 0 |

Types combinés les plus rentables (en étiquette ; défs, fr, en rendus `compilee` si tous levés) : **F3 + F5 : 71 / 112 / 92** ; F3 seule
41 / 64 / 53 ; F3 + F4 : 54 / 75 / 76 ; F1 + F3 : 52 / 79 / 59 ; F2 + F3 : 52 / 74 / 64. Glouton cumulé : F3 (64 / 53) ; + F5 (112 / 92) ;
+ F4 (127 / 118) ; + F2 (139 / 134) ; + F1 (154 / 142) ; + F6 (165 / 154) ; + F7 (168 / 155). Mais **F5 et F7 relèvent en partie du langage (b)** : lever
F1, F2, F3, F4 et F6, sans toucher aux liens entre événements ni à la négation, rend `compilee` 86 définitions sur 127 (107 fr / 101 en sur
168 / 155) ; le reste (41 définitions, 61 fr / 54 en) porte F5 ou F7.

## 4. Défauts de forme de la requête (à part des familles ; touchent aussi les définitions `compilee`)

Ils ne rendent pas la compilation partielle ; ils rendent des atomes inatteignables. Comptes (définitions ; omissions fr / en dans
toutes les définitions ; dont dans les non compilées).

| défaut | défs | omissions fr / en | dans les non compilées |
|---|---|---|---|
| S1 type composé lexicalisé par WordNet (`old woman`, `young man`, `sailing vessel`, `imaginary creature`…) | 24 | 27 / 27 | 13 / 9 |
| S2 lemme d'événement erroné (`spinn`, `worshipp`, `flogge`, `enthron`, `slain`, `cloth`, `drying`, `dreaming`) | 12 | 12 / 16 | 8 / 12 |
| S3 `type(st)` : « St » traité comme un nom (25 occurrences) au lieu de `saint` | 25 | 31 / 22 | 19 / 16 |
| S5 propriété qui est un lemme verbal (`wither`, `sever`, `frighten`, `personify`…) | 12 | 17 / 15 | 10 / 8 |

S1 contredit une décision d'annotation : « les composés que le dictionnaire donne comme une unité restent une unité (« jeune fille »,
« vieil homme » non : `homme` + `vieux`) » (`docs/BANC_GRAPHES.md`, décisions du 27/11), alors que `requetes_iconclass:composes/2` fait de
« old man » un seul type. Parmi les atomes manquants des 168 paires françaises : 62 paires (37 %) en ont au moins un de forme défectueuse (S1 12,
S2 8, S3 19, S4 = A1 16, S5 10) ; **une seule** n'en a que de tels (le reste manque d'atomes ordinaires : 474 types, 214 événements, 90
noms, 89 propriétés). Réparer la forme (composés scindés en tête + propriété, lemmes, « st » -> `saint` ; contrefactuel `suff_forme`) :
c4 : fr 0 -> 0 ; en +2 / -2 conclusions (dc-021#1 et #5 gagnent, mn-023#1 et #2 perdent) ; c2 : +6 / -4, dont **4 conclusions françaises nouvelles
(rq-022 : 3 que la référence dit `inconnue`, 1 `etablie_sous_hypotheses`, aucune `etablie`)** (st -> saint).

## 5. Contrefactuel : ce que la compilation change au statut du noyau

`contrefactuel.pl` ; sorties `sortie_cf3_c2.json`, `sortie_cf3_c3.json`, `sortie_cf3_c4.json` (`sortie_cf_c4.json`, `sortie_cf2_c4.json` :
premières passes). Variantes : `suff` (témoin, 0 désaccord) ; `nec` (types et noms seuls) ; `suff_forme` (S1, S2, S3) ; `liens_*`
(atomes de liaison ajoutés par une règle simulée : un complément prépositionnel d'un verbe devient `role(V, lieu|destinataire, E)` — « to » ->
`destinataire`, les autres prépositions -> `lieu`, comme la décision provisoire du 27/11 « la direction : le rôle `lieu` » — un complément
d'un nom devient `relation(E1, prep, E2)`, une coordination nominale distribue les rôles de sa tête). Les liens ne sont posés que côté
définition ; le lecteur des textes n'est pas modifié.

| mesure | c3 / c4 | c2 (K historique) |
|---|---|---|
| paires fr conclues par la suffisante | 0 / 751 | 21 / 751 |
| paires fr conclues par la **nécessaire** | **0 / 751** | 186 / 751 |
| paires en conclues par la suffisante / la nécessaire | 22 / 197 | 30 / 234 |
| fr, référence `etablie` : conclues par suffisante / nécessaire | 0 / 0 (sur 261) | 13 / 77 (sur 261) |
| liens ajoutés : conclusions gagnées / perdues | 0 / 8 (5 réf. `etablie`, 1 `ecartee`, 1 `inconnue`, 1 `non_certifiee`) | 0 / 21 (14 `etablie`, 1 `ecartee`, 2 `inconnue`, 2 `non_certifiee`, 1 `par_contexte`, 1 `etablie_sous_hypotheses`) |

Lecture : (i) aucun levier qui **ajoute** des atomes ne peut produire une conclusion de plus (la requête n'est que durcie) ; (ii) en c3/c4
le français est borné par K à zéro même avec la requête la plus faible ; (iii) les liens simulés **retirent** des conclusions
vraies car le lecteur des textes ne produit pas le même lien (« 0 juste sur 861 » pour les participants indirects, `AUDIT_EXPRESSIVITE.md`
§ 3.3) : une règle de compilation et une règle de lecture doivent être posées ensemble, avec les prépositions françaises (`lieu_case` ne
compte que dans, sur, devant, derrière, sous, près en français).

## 6. Plafond du levier

Sur le français (261 omissions, c3/c4) :

| hypothèse | omissions françaises qui deviendraient une conclusion |
|---|---|
| compilation parfaite seule (suffisante au moins aussi dure que la nécessaire) | **0** (nécessaire 0/751) |
| compilation parfaite + réparation de forme (S1 à S3) | **0** (suff_forme 0/751) |
| compilation + lexicalisation parfaites, causes sans règle 1, lecture littérale du § 9 | **<= 91** des 168 (lexicalisation seule) ; <= 136 des 261 avec les 45 `compilee` |
| même question en lecture stricte (lexicalisation et connaissances seules) | 91 des 168 aussi (47 + 43 + 1) |

Ventilation des 168 sans la règle 1 (littérale) : lexicalisation seule 91 ; lexicalisation + non attribuée 38 ; lecteur + lexicalisation +
non attribuée 24 ; lecteur + lexicalisation 15. **Les 168 portent tous la lexicalisation.** Ventilation des 155 anglaises : lexicalisation
seule 87 ; lecteur + lexicalisation 31 ; lexicalisation + non attribuée 16 ; 5 déjà conditionnelles ; 2 représentation ; autres 14.

Avec le K historique (c2, où les mots de requête ont des nœuds) : sur les 168 françaises, 8 sont déjà des conclusions conditionnelles (la
compilation partielle n'y change que l'exploitabilité) ; 33 de plus le seraient avec la seule nécessaire (le reste de la suffisante manque :
événements, rôles, relations, propriétés) ; 127 ne le seraient pas. Plafond de la compilation seule : **8** ; de la nécessaire : 41.

**Même à plafond atteint, aucun code exploitable** : il faut `etabli` (donc une famille justifiée, aucune ne l'est), une compilation
`compilee`, aucune hypothèse, et un K qui ne soit pas d'essai (`codage:statut/10`, `sortie_noyau:exploitabilite/7`). Sur c3/c4 anglais,
les 22 conclusions sont `conditionnel` (18) ou `etablissable` (4, dc-017).

## 7. Sûreté : risque de chaque levier et vérification

Constat de départ : une compilation partielle n'est pas une suffisante honnête (elle perd des liens, donc ses conclusions peuvent être
trop larges) mais le noyau ne l'utilise pas : l'exploitabilité l'exclut (`une compilation partielle n'est pas exploitable`). Les 8
conclusions c4 sur définitions `partielle` ont pour référence : 5 `etablie`, 1 `ecartee` (sa-015#2), 1 `inconnue`, 1 `non_certifiee` ; sur
définitions `compilee` : 7, 1 (dc-017#2), 4 + 2. **Rien n'indique qu'une définition partielle conclut plus faux** (n petit).

| levier | risque de conclusion injustifiée | comment le vérifier |
|---|---|---|
| F3 liens `lieu` / `destinataire` | **`lieu` confond position, source et but** : « falling from heaven » serait satisfait par « towards heaven ». Le durcissement par liens réduit la suffisante (sûr) ; l'élargissement par une règle de lecture symétrique (même rôle sur les textes) peut créer des faux positifs | mesure sur le banc de développement : conclusions « dit faux / non établi » avant -> après (`comparer.py`, tables « conclusions injustifiées ») ; échantillon de famille du C3.3 (Wilson <= 5 %) ; mutants du compilateur ; l'oracle ne juge pas le compilateur |
| F4 distribution des rôles | collectif contre distributif : « Adam and Eve wearing garments » en un événement ou deux ; une disjonction (« hermit, monk or nun ») écrite en conjonction est trop dure (sûre, perd du rappel), écrite en `ou` elle est correcte | idem ; cas à relire à la main (co-018, dc-001, ep-012) |
| F5 co-présence (statut `compilee` pour des composantes disjointes) | **trop large** : « Christ rising while the soldiers sleep » conclu sur un texte où les soldats dorment après | ne pas le faire sans décision (§ 8, Q1) ; sinon relation entre événements (extension du langage, preuves et oracle à étendre) |
| F1 prétraitement du gérondif | faible : les requêtes actuelles sont fausses (`type(reading)`, `meme` fautif) ; le risque est une mauvaise réparation | relecture des 14 requêtes + rejeu de la mesure ; compte des paires dont le statut change, avec leur référence |
| F2 composés | selon la relation implicite choisie (partie, matière, lieu, ressemblance) ; mauvais choix = conclusion fausse sur « crown of thorns » / « thorn crown » | décision, puis jugement par échantillon |
| S1 scinder « old woman » | l'intersectif (« old », « young ») est sûr ; le **non intersectif** (« imaginary creature ») ne l'est pas (`AUDIT_EXPRESSIVITE.md` § 3.2 (4)) ; scinder « dead body » ou « writing desk » est un autre cas | contrefactuel de forme : c2 + 6 / - 4, dont 4 conclusions fr (rq-022) sans `etablie` de la référence ; ne scinder que les intersectifs |
| S3 « St » -> `saint` | normaliser d'un seul côté casse l'appariement exact (mn-023, 2 pertes) ; il faut la même forme canonique des deux côtés (`EXPERIENCE_CROISEE.md` § 6) | idem |

Aucun levier ici ne touche aux règles du noyau ni à l'oracle (`tests/oracle/` : sémantique du noyau, pas du compilateur).

## 8. Questions que je ne tranche pas

- **Q1 (d) Que veut dire « compilee » pour des composantes juxtaposées ?** « Moses striking the rock, water gushing out », « a goddess
  standing behind him seizing his hair », « while the soldiers sleep » : la définition dit des événements co-présents ; la requête les écrit en
  conjonction sans lien (`non_lie`). Options : (1) garder `partielle` (aujourd'hui) ; (2) un statut nouveau « conjonction de composantes »
  (la co-présence est tout ce qu'on exige) ; (3) étendre le langage avec des relations entre événements
  (`AUDIT_EXPRESSIVITE.md` § 3.5 (4)). Concerne E1, E2, E6 absolu, H : 23 + 2 + 24 fr.
- **Q2 (d) Convention des compléments prépositionnels.** `lieu` pour toute direction, source et position (décision provisoire du 27/11, à valider
  par la propriétaire) ; « to » : `destinataire` ou `lieu` ; « as » (personnification : le langage n'a pas de référent conceptuel,
  `AUDIT_EXPRESSIVITE.md` § 3.7 (4)) ; « by » non passif ; « of » partitif. Options : un rôle par classe ; `lieu` partout ; une `relation(E1, prep, E2)`
  nommée par la préposition (le langage l'exprime ; K n'en donne pas le sens, § 3.5 (3)).
- **Q3 (d) Composés.** Garder l'unité lexicalisée (compilateur actuel) ou scinder (convention du banc pour « old/young + man/woman ») ;
  quelle relation pour un composé nominal non lexicalisé.
- **Q4 (b) Extensions du langage** : relations entre événements, référent conceptuel, `non/1` : décision de la propriétaire (audit § 4).
  Elles concernent F5 (E1, E2, H), B4, F7.
- **Q5 La règle 1 du § 9.** Elle masque les causes sous-jacentes. Options : (i) la garder et ajouter la cause sous-jacente à côté (ce que fait
  cette étude) ; (ii) la placer en dernier ; (iii) séparer « compilation partielle » (porte d'exploitabilité) des causes d'omission.
- **Q6 Où normaliser « St »** : compilateur, lecteur des deux côtés, ou définitions du banc (les bancs ne se modifient pas d'après les sorties).

## 9. Classement des leviers (gain / risque / coût)

Pour la priorité de la propriétaire (codes justifiés sur des descriptions françaises) :

1. **Lexicalisation du français dans K** (verbes, adjectifs, prépositions ; aujourd'hui 0 `sens/4`) : hors périmètre de cette étude, mais c'est la
   porte du plafond (168/168 des « compilation » la portent). Sans elle, la compilation ne peut rien conclure en français.
2. **F1 (14 défs ; corrige des requêtes fausses ; risque faible ; gain étiquette 15 fr / 6 en)** et **S1 à S3 (forme, 24 / 12 / 25 / 12 défs ;
   gain conclusions ± quelques paires)** : peu cher, à faire avant tout, vérifiable par rejeu.
3. **F3 + F4 (distribution, `ou`)** : le plus gros gain d'étiquette (64 + 10 fr ; 53 + 23 en) et la seule voie vers une suffisante honnête ;
   **coût et risque élevés** (convention Q2 ; règle symétrique dans le lecteur, en français) ; **réduit d'abord le rappel** (mesuré).
4. **F5, F7, B4** : demandent Q1 / Q4, hors du compilateur.

## 10. Limites de l'étude

- La typologie est déterministe sur l'analyse Stanza de la définition (la même que la mesure) : une erreur d'analyse du jeton sommet donne
  un type faux ; la « composante principale » est celle de la racine, ou la plus grande (heuristique) ; 3 définitions n'ont pas de rupture
  (dc-012, rq-004, sa-016 : types K, M seuls).
- Les simulations de liens sont une règle unique et naïve (§ 5) ; elles montrent le sens de l'effet, non le gain d'une règle bien posée.
- Les contrefactuels de c2 utilisent le K historique sans convention d30 ; c1 non rejoué.
- La simulation de A1 (re-analyse des 14 définitions avec déterminant) n'est pas faite ; F5 non simulé en c2.
- c3 et c4 identiques sur toutes les variantes jouées ; `nec_forme` n'a été jouée qu'en c4 (`sortie_cf2_c4.json`) : 0 / 751 en français.

## Fichiers (brouillon)

`ETUDE.md` ; `typologie_definitions.json` (127 définitions : types, familles, comptes) ; `liste_paires_types.tsv` (323 paires) ;
`chiffres_plafond.json` ; scripts : `charge.py`, `terme.py`, `defs.py`, `ruptures.py`, `typologie.py`, `typologie2.py`, `causes.py`, `atomes.py`,
`variantes.py`, `liens.py`, `final_tables.py`, `bilan_cf.py`, `liste.py`, `wn.py` ; harnais `contrefactuel.pl` ; entrées `entree_cf*.json` ;
sorties `sortie_cf*_c*.json`.
