# Campagne B, lot 1 : spécification des corrections D2 et D1b (orchestrateur, 20/12/2026)

Décision de la propriétaire du 20/12 (registre, section XIV) : « poursuivre les corrections D2 et D1b ». Diagnostic :
`/home/user/donnees/campagne_b_1912/diagnostic_noms/DIAGNOSTIC.md` (§ 2.2 et § 2.4 pour D1b ; § 3.2 à § 3.5 pour D2).
Axes : D2 = fidélité de la **compilation** ; D1b = fidélité de la **représentation du texte**. Aucun des deux ne touche
le noyau (`designe/3`, `exhaustif/1`, INV-K5), ni K, ni `normaliser_nom/2` (la clé v2 est un autre lot).

## 1. D2 : clés parasites dans les listes de noms des notations d'individu

Lieu : `oedipamaas/socle/definitions.pl`, `conditions(individu, …)` et `autre_langue/3` (la liste de noms `nom(r, Ks)`
d'une notation d'individu). Principe : **une clé n'est un nom de la personne que si elle l'identifie** ; elle ne doit pas
être le complément d'un nom de relation, ni le nom d'une autre personne citée par les mots clés.

### R-C (complément d'un nom de relation)

1. Dans le premier segment du libellé (celui qu'utilise déjà `conditions(individu, …)`), et de même dans le premier
   segment du libellé de l'autre langue lu par `autre_langue/3`, un nom propre M (avec sa suite de noms propres, comme
   `suite/2` la construit) est un **complément de relation** si le mot qui le précède immédiatement est un lien de
   l'ensemble {of, de, du, des, d', d’, von, van, da, di} (comparé en minuscules) et si le mot qui précède ce lien
   n'est pas un nom propre au sens de `propre/1` (« the father **of Mary** », « the bishop **of Paris** »).
2. La clé K d'un complément de relation est **retirée** de la liste, **sauf** si K est le nom de la notation (Kn) ou
   partage avec lui un mot d'au moins 4 lettres (`meme_personne/2` existant).
3. R-C s'applique **après** le filtre existant `noms_de_la_personne/3` : c'est une **suppression pure**. Elle ne doit
   jamais faire entrer dans la liste une clé qui n'y était pas (l'ordre inverse ajoute 182 clés parasites, mesuré).
4. R-C ne s'applique qu'aux notations qui ont un nom entre parenthèses (Kn non vide).

### R-K (mots clés qui nomment plusieurs personnes)

5. Si les mots clés « Nom (St) » d'une notation, dans une langue, désignent **au moins deux personnes distinctes**
   (deux têtes de mot clé dont les clés ne partagent aucun mot d'au moins 4 lettres), aucun de ces mots clés n'est ajouté
   à la liste de noms de cette notation dans cette langue : ce sont les noms de membres d'un groupe ou de co-participants,
   pas du référent.
6. Exception : une notation dont le nom est une paire « A & B » (par exemple `11H(COSMAS & DAMIAN)`) n'est pas
   concernée par R-K (son traitement est une question ouverte, différée).

### Invariants (D2)

- I-D2-1 : pour toute notation et toute langue, la liste après correction est **incluse** dans la liste avant correction.
- I-D2-2 : la clé du nom de la notation (Kn), quand elle figurait dans la liste avant, y figure après.
- I-D2-3 : aucune liste non vide ne devient vide.
- I-D2-4 : seules les notations de type `individu` (et ce qui hérite de leur liste) sont touchées.

### Exemples attendus (tirés du diagnostic, sur la base `main` du 19/12)

| notation | langue | liste attendue après correction |
|---|---|---|
| `11H(JOSEPH)` | en, fr | `JOSEPH`, `JOSEPH DE NAZARETH` (CHRIST retiré) |
| `11H(JOACHIM)` | en, fr | `JOACHIM` (MARY retiré) |
| `11H(DENIS)` | en | `DENIS`, `DIONYSIUS` (PARIS retiré) |
| `11H(DENIS)` | fr | `DENIS` |
| `11H(FOURTEEN HOLY HELPERS)` | en, fr | `FOURTEEN HOLY HELPERS` seul (noms des membres retirés) |
| `11H(COSMAS & DAMIAN)` | en, fr | inchangée |

Ordre de grandeur mesuré par le diagnostic (variante V6) : 1 038 clés retirées, 0 ajoutée, 514 notations ; à la
recompilation, 13 lignes de requêtes sur 81 394 changent de statut. Ces chiffres sont des **observations** du diagnostic,
pas des critères d'acceptation : un écart est rapporté et expliqué, jamais ajusté.

## 2. D1b : un mot en minuscule n'entre pas dans un nom propre du texte

Lieu : `oedipamaas/socle/interpretation.pl`, `mot_du_nom/2` (vers la ligne 173).

7. Un jeton étiqueté PROPN par l'analyseur n'est un **mot du nom** que si sa forme commence par une lettre capitale.
   C'est la règle que le lecteur des libellés applique déjà (`definitions.pl`, `propre/1` : initiale capitale) : la
   correction rend la lecture du texte symétrique de celle des libellés.
8. Les mots de liaison d'une grappe (« of », « de », « the »… déjà admis par la grappe) gardent leur rôle : la règle 7
   porte sur les mots du nom, non sur les liaisons.
9. La règle `capitale_liee_a_un_titre/2` est inchangée.
10. Un jeton PROPN en minuscule ainsi exclu du nom n'est pas perdu : il est traité comme le lecteur traite un nom commun
    à cette place s'il le fait déjà sans autre modification ; sinon, il est seulement exclu du nom, et l'écart est
    rapporté (escalade, § 4). Aucune nouvelle règle d'interprétation n'est ajoutée dans ce lot.

### Exemples attendus

| texte | langue | nom(s) lus avant | nom(s) lus après |
|---|---|---|---|
| « The angel Raphael and Tobias. » | en | `angel Raphael` (clé ANGEL RAPHAEL), `Tobias` | `Raphael` (clé RAPHAEL), `Tobias` |
| « Saint Jean-Baptiste dans le désert. » | fr | `Jean-Baptiste` | inchangé (D1a relève de la clé v2) |
| « Joseph of Arimathea takes down the body of Christ. » | en | `Joseph`, `Arimathea`, `Christ` | inchangé (D1c relève d'un lot ultérieur) |

### Invariant (D1b)

- I-D1b-1 : l'ensemble des jetons d'un nom après correction est inclus dans celui d'avant (aucun nom n'absorbe un jeton
  de plus) ; un nom dont tous les mots sont en minuscule disparaît.

## 3. Mesure avant et après (tâche distincte de l'implémentation)

Sur la base reconstruite (definitions puis requêtes) et sur un **ensemble commun de textes dont l'exécution est
complète dans les deux états** : l'échantillon réel (4 000 textes) et le banc de développement v3 (1 494 textes). Rendre :
faits `nom` changés, codes déclenchés gagnés et perdus, statuts changés, par langue, par genre de texte et par famille de
notations ; les effets du délai isolés (textes interrompus dans l'un des deux états exclus de la comparaison et comptés).
Les mesures défavorables sont gardées.

## 4. Escalade

Remonter (sans contourner) si : une règle de ce document contredit un test existant ; un invariant du § 1 ou du § 2
ne peut pas tenir ; la règle 10 demande une modification de l'interprétation ; la recompilation change le statut de plus
de 100 lignes de requêtes ; un cas des tableaux d'exemples ne donne pas le résultat attendu.

## 5. Amendement v2 (orchestrateur, 20/12, après implémentation et tests d'après la v1)

Les tests écrits d'après la v1 et l'implémentation ont révélé cinq ambiguïtés et deux défauts. Arbitrages (techniques,
conformes à la décision de la propriétaire ; v1 gardée dans `SPEC_LOT1_v1.md`) :

- **A1. Retrait par source (R-C, règle 2).** R-C retire la clé **apportée par le premier segment** en position de
  complément. Si la même clé est apportée par une autre source indépendante qui n'est pas elle-même un complément (variante
  entre parenthèses de la notation, nom de la notation, mot clé « Nom (St) » admis), elle reste.
- **A2. R-K exige un nom de notation (règle 5).** Comme R-C (règle 4), R-K ne s'applique qu'aux notations dont Kn est non
  vide. Une liste ne peut donc jamais devenir vide par le lot 1 (I-D2-3 doit tenir par construction, pas seulement sur la
  base).
- **A3. Mots clés comptés par R-K (règle 5).** Seuls les mots clés de la forme « Nom (St) » comptent pour décider qu'ils
  désignent au moins deux personnes ; les autres mots clés ne changent pas la décision.
- **A4. Article après le lien (règle 1).** Le lien peut être suivi d'un article (the, le, la, les, l', l’) avant le nom
  propre : « the king **of the Franks** » est un complément de relation (FRANKS retiré). Le mot qui précède le lien reste
  celui qui décide (nom propre ou non).
- **A5. R-K par langue (règle 5)** : lue langue par langue, comme l'implémentation le fait (l'écart GRAAL avec le
  prototype est accepté).
- **D-a. Formes du nom de la personne elle-même (défaut de la v1, règle 2).** L'exception de la règle 2 est étendue : K
  est gardée si son premier mot et celui de Kn ont un **préfixe commun d'au moins 4 lettres couvrant au moins la longueur
  du plus court moins 2** (NERO / NERON, HOMER / HOMERE, AUGUSTUS / AUGUSTE, FULVIA / FULVIE) : c'est une variante
  morphologique ou une traduction du nom de la notation (« l'histoire de Néron »). Cette extension ne peut que garder des
  clés (direction prudente). Les retraits restants dans les récits (CECROPS pour CANACE, ORION pour NIOBE) sont voulus.
- **D-b. Particules dans un nom (défaut de la v1, règles 7 et 8).** L'analyseur étiquette PROPN, en minuscule, des
  particules de nom (« Leonardo da Vinci », « Gérard de Nerval »). Une particule de l'ensemble {of, de, du, des, d', d’,
  von, van, da, di, del, della, der} reste dans le nom quand elle est **entre deux mots du nom** ; elle ne commence ni ne
  termine un nom. Un autre mot PROPN en minuscule (« angel », « president ») reste exclu ; une tête en minuscule
  (« president Manuel Ávila Camacho ») n'est pas traitée dans ce lot.

**Tests existants touchés.** `test_compilation_fidelite.pl` fige l'index d'avant le lot 1 pour `ce33`, `ce34` (FOURTEEN
HOLY HELPERS : `partielle` → `compilee`, effet voulu de R-K, la notation exige maintenant le nom du groupe), `ce35`, `ce36`
(SEVEN SAGES perd GREECE, complément de relation) et `c10_98B_NERO_52…` (NERON, que D-a doit rétablir). Leur attendu ne
change que s'il est contredit par une règle de ce document, avec un commentaire qui cite la règle et garde l'ancien
attendu ; un test que D-a fait repasser n'est pas modifié. Revue ciblée de l'orchestrateur sur ces changements.

## 6. Amendement v3 (orchestrateur, 20/12, après la revue de code et les tests d'après la v2)

v2 gardée dans `SPEC_LOT1_v2.md`. Revue : `REVUE_CODE.md` ; tests : rapport du test-engineer.

- **D-c. Forme du nom dans l'autre langue (perte de rappel de la v2, R-C).** La v2 retire des formes du nom de la
  personne elle-même que l'autre langue écrit autrement (65 couples mesurés : SABA pour SHEBA, BENOIT pour BENEDICT,
  MOISE, ELIE, NICOLAS, MARC, ENEE, CLAIRE, JULES CESAR…), ce qui change parfois le statut (`11H(ALOYSIUS GONZAGA)21`,
  `96C(AENEAS)2`). Règle : pour une notation N et une langue L, si le premier segment du libellé de l'autre langue L2
  contient **le même nombre** de compléments de relation (règle 1) que celui de L, et que le complément de rang i de L2 est
  **protégé** (règle 2 : nom de la notation, mot commun d'au moins 4 lettres, ou D-a), alors le complément de rang i de L
  est protégé aussi (c'est sa traduction : « youth of St Benedict » / « jeunesse de St Benoît »). Si les nombres
  diffèrent, R-C s'applique sans cette protection. La règle ne peut que garder des clés.
- **D-d. D-a vaut aussi pour R-K.** Un mot clé « Nom (St) » dont la clé est une forme de Kn au sens de D-a (SOPHIE pour
  SOPHIA) n'est pas compté comme une autre personne et n'est jamais retiré par R-K.
- **A3 précisé.** Seuls les mots clés dont le rôle entre parenthèses est le titre de saint (« (St) », « (St.) »,
  « (Ste) », « (Sts) » et leurs variantes de ponctuation) comptent pour R-K. « Ivo Luke (order) », « X (King) » ne
  comptent pas, et sont ajoutés ou non comme avant le lot.
- **D-b précisé.** « Entre deux mots du nom » se lit **dans la grappe** : la particule est gardée seulement si, dans la
  grappe du nom (liens `flat`, `compound` et liaisons déjà admises), elle a un mot du nom avant et un mot du nom après ;
  des voisins linéaires d'une autre grappe ne comptent pas. Un nom ne commence ni ne finit par une particule, et un nom
  réduit à une particule n'existe pas.
- **D-b corrigé.** `d'` et `d’` sont **retirés** de l'ensemble D-b : ce sont des élisions, exclues des noms avant le lot
  (`interpretation.pl`, élision) ; « Jeanne d'Arc » en un seul nom serait une règle nouvelle, hors lot.
- **Tests existants.** Les modifications de `ce33` à `ce36` (`test_compilation_fidelite.pl`), avec l'ancien attendu en
  commentaire, sont acceptées (R-K et R-C). Elles seront revues dans la revue ciblée.

## 7. Amendement v4 (orchestrateur, 20/12, après les tests d'après la v3)

v3 gardée dans `SPEC_LOT1_v3.md`.

- **D-b, contiguïté.** Un nom est une suite **d'un seul tenant** dans la grappe : ses mots sont les mots du nom et les
  particules gardées par D-b, sans écart occupé par un autre mot. Une particule ne compte comme « entre deux mots du nom »
  que si ces deux mots sont dans le même nom d'un seul tenant (« Paris des Rome des Nice » mal analysé ne donne jamais un
  nom « des » ; « der de Catherine » ne donne pas « de Catherine »).
- **Mots du nom de la notation (règle 2, D-a, D-c, D-d).** Les mots de Kn sont pris après séparation sur les espaces
  **et la ponctuation** (virgule, point, parenthèse) : `BRUTUS, D.J.` a pour mots BRUTUS, D, J ; « Decimus Junius Brutus »
  partage donc BRUTUS (règle 2). Même lecture pour toute comparaison de mots avec Kn.
- **D-d, lecture retenue** : la lecture à la lettre (une forme de Kn n'est pas comptée comme une autre personne ; les autres
  mots clés suivent la règle d'avant le lot). **D-c** : lecture symétrique retenue. **A3** : « (Saint) », « San »,
  « Santa » et formes voisines du titre de saint comptent (« et leurs variantes »).
- **Limite déclarée** (gardée, mesurée, non corrigée dans ce lot) : quand les deux langues n'ont pas le même nombre de
  compléments, D-c ne protège pas (SABA pour SHEBA, ELIE, NOE, LOUIS DE GONZAGUE) ; `11H(ALOYSIUS GONZAGA)21` passe de
  `compilee` à `partielle` (direction prudente). À revoir avec la relecture humaine, pas par une règle ad hoc.

## 8. Intégration (orchestrateur, 21/12) : D2 seul ; D1b différé

**Revue ciblée** (Opus, `lot1/REVUE_CIBLEE.md` sur la branche de données) : D2 accepté. Suppression pure vérifiée par lecture
du code et sur les 22 278 listes (0 clé ajoutée, 0 liste vidée, 0 clé de notation perdue) ; une requête ne devient jamais
plus faible. Échantillon seedé de 64 clés retirées : 1 erreur (1,6 %, IC 95 % 0,04 % à 8,4 %) ; revue de tous les
contextes distincts : 24 retraits discutables sur 803 (3,0 %), tous en R-C, aucun en A4 ni en R-K. Une absence d'erreur
observée dans une strate ne prouve pas l'absence d'erreur.

**Limite déclarée, corrigée (K3).** D-c ne protège pas quand les deux langues n'ont pas le même nombre de compléments
(707 des 739 retraits R-C et A4 sont dans ce cas). Retraits du nom de la personne qui en résultent : SABA (SHEBA),
LOUIS DE GONZAGUE (UDPipe coupe le libellé anglais après « St. »), ELIE, GUI (VITUS), et des cas limites (sibylles :
CUMES…). NOE, cité au § 7, est un retrait correct (Noé n'est pas ses fils). Effet sur les statuts :
`11H(ALOYSIUS GONZAGA)21` en et fr, `compilee` → `partielle` (prudent, non fidèle) ; à revoir avec la relecture humaine.

**Mesures sur main (777ed064) + D2, sans registre C14** : 803 clés retirées, 745 listes, 415 notations ; 4 lignes de
requêtes changent de statut : `11H(FOURTEEN HOLY HELPERS)` en et fr `partielle` → `compilee` (fidèle : la notation exige
le nom du groupe, et non plus un membre isolé) ; `11H(ALOYSIUS GONZAGA)21` en et fr `compilee` → `partielle`. **Avec le
registre C14** : 4 lignes de plus, `95B(CANACE)`, `95B(NIOBE)`, `95B(OCYROE)`, `95B(PHYLLIS)` en, `partielle` →
`compilee` : la clé retirée (CECROPS, ORION, PANDAREUS, PROTEE) venait du libellé français désaligné de la ressource et
portait un `defaut_de_ressource_importe` ; sans elle, la requête est celle du libellé anglais seul. Hausse de statut
jugée fidèle par l'orchestrateur (la requête n'est pas affaiblie : la liste de noms est réduite).

**Mesure sur 3 767 descriptions réelles complètes dans les trois états** (échantillon du 19/12 ; 233 textes exclus,
dont 213 interrompus par le délai dans les trois états ; le banc de développement v3 n'est plus disponible) : D2 seul
perd 287 codes, dont 218 expliqués par une clé retirée (pour la plupart des parasites : Christ pour Joseph, Paris pour
Denis, England pour Edward ; 16 `11H(FOURTEEN HOLY HELPERS)` déclenchés par un membre isolé), et en gagne 74 sans lien
avec les listes. Aucune référence n'est disponible : ce n'est pas une mesure de justesse. **Bruit d'exécution
constaté**, indépendant du lot : deux exécutions du même état diffèrent sur 12 textes de 600 (2,0 %) par le choix des
sens supposés ; cause établie le 22/12 : la lecture d'UDPipe dépendait du lot, corrigée (`docs/REPRODUCTIBILITE_LECTURE.md`) ;
les 33 textes aux écarts « non attribués » de D2 en relèvent aussi (blocs de composition différente d'un état à l'autre).

**D1b différé.** La revue ciblée a montré que D1b, tel que spécifié aux § 2, § 5 (D-b) et § 7, peut **affaiblir** des
requêtes de libellés (400 requêtes modifiées, dont 11 restent `compilee` avec `nom` devenu `type`) et créer des
déclenchements nouveaux (« View of the Pont de la Concorde in Paris. » → `96A5(CONCORDIA)` ; « Statue of a Roman god. »
→ `11H(EUSTACE)`) ; sa lecture des particules est superlinéaire (1 015 caractères : 9,5 s → 118 s). Il sera
respécifié (ne rogner que les bords d'un nom, sans le scinder ; calcul des particules une fois par phrase) et revu
avant intégration. Son diff et ses tests sont gardés hors du dépôt (branche de données, `lot1/d1b_differe/`).
