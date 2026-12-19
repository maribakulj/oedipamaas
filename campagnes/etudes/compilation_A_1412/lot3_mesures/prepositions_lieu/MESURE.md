# Mesure : prépositions spatiales réduites à `lieu` (et « avec/with » réduit à `instrument`) dans l'index après lot 2 (16/12)

Rôle : ingénieur Prolog (mesure seule). Aucune modification du dépôt, des worktrees ni de l'index. Aucun K Iconclass chargé (`iconclass.qlf` absent ; seuls WordNet, `ressources.qlf`, `libelles_lus.pl` et la morphologie, que la lecture corrigée exige).
Objet : préparer la spécification d'un détecteur `relation_generalisee(Prep, Role)` (décision F-33) et d'une correction de `remplace/2`.

## 1. Méthode

- **Index** : `/home/user/scratch/prolog-engineer_lot2/base_apres/requetes_index.pl` (81 394 lignes `requete_compilee/8`, 66 214 avec requête : 11 048 `compilee`, 53 886 `partielle`, 1 280 `non_prise_en_charge`).
- **Code** : worktree `/home/user/oedipamaas-lot2-wt` (lots 1 L11s + 2), lu seulement.
- **La préposition source** : les détecteurs du lot 2 lisent la lecture par `fidelite:lecture_de_la_ligne/3`, c'est-à-dire `requetes_iconclass:lecture_corrigee/3` (partie 1 de `libelles_lus`, corrigée par `analyse_corrigee`). Je réutilise ce chemin et le lien par nom de variable (`position_de_variable/3` : `v_P_I`, `e_P_I` = phrase P, mot I). Pour chaque `role(v(V), lieu|instrument, v(X))` de Q_s (`suffisante`), je cherche le jeton `case` du mot X dont le lemme est dans `lieu_case/1` (ou `instrument_case/1`) : méthode `direct` ; sinon l'un des ancêtres de X avant l'événement (`ancetre`) ; sinon un coordonné (`coordonne`) ; sinon, pour un pronom relatif (« sur laquelle », « in which »), le jeton `case` du pronom, enfant de la relative dont la tête est X (`relatif`). C'est le même chemin que `role_syntaxique/6` (`interpretation.pl`, l. 412–418).
- **« Gardée ailleurs »** : un atome `relation(_, R, _)` de la même Q_s dont R est la préposition (lemme ou forme, casse ignorée). Deux définitions, toutes deux mesurées :
  - *stricte* (`gardee_ailleurs`) : la préposition figure comme relation n'importe où dans Q_s ;
  - *même complément* (`gardee_meme_complement`) : la relation vise le complément X lui-même. C'est la définition fidèle (« Paul preaching in the synagogue in Ephesus » garde « in Ephesus » mais perd « in the synagogue »).
- **Masquage de `remplace/2`** : `requetes_iconclass.pl` n'appelle `pertes_de_contribution/3` (donc `remplace/2`) que dans `analyse_corrigee/4` (l. 327–336), le contrôle de la réécriture des gérondifs. J'ai rejoué ce contrôle sur les 81 394 parties 1, avec `remplace/2` complet et avec les variantes sans `lieu_case`, sans `instrument_case` (`gerondif.pl`).
- **Scripts** : `scripts/` (`run.sh` rejoue tout, environ 1 minute ; `extraire.pl`, `gerondif.pl`, `synthese.pl`, `soeurs_texte.pl`, `charge.pl`, `voir.pl` pour afficher une lecture). Brouillons : `/home/user/scratch/prolog-engineer_lot3_lieu/`.

## 2. Comptes (fichiers : `comptes.txt`, `comptes_par_preposition.tsv`, `atomes.tsv`, `lignes_compilee_lieu_instrument.tsv`)

Lignes distinctes (notation, langue) ; un atome par complément.

| statut | role | lignes | atomes | préposition retrouvée | non retrouvée |
|---|---|---|---|---|---|
| compilee | lieu | **258** (en 152, fr 106) | 263 | 263 (262 direct, 1 relatif) | 0 |
| compilee | instrument | **71** (en 41, fr 30) | 71 | 71 | 0 |
| partielle | lieu | 3 028 | 3 286 | 2 728 (2 685 direct, 2 ancêtre, 41 relatif) | 558 |
| partielle | instrument | 1 044 | 1 058 | 877 | 181 |
| non_prise_en_charge | lieu | 172 | 196 | 192 | 4 |
| non_prise_en_charge | instrument | 63 | 66 | 65 | 1 |

- **Toutes les prépositions des lignes `compilee` sont récupérées** (aucune escalade). Les 744 atomes non retrouvés (partielle, non_prise_en_charge) portent une variable d'aspect (`a1_e_…`, `a2_…`) : le libellé d'un aspect n'est pas dans la partie 1 de la lecture corrigée (même limite que `atomes_sans_position/2`). Aucune ligne `compilee` n'en a.
- **6 lignes `compilee` ont à la fois `lieu` et `instrument`** : 258 + 71 − 6 = 323 lignes `compilee` concernées (2,9 % des 11 048).
- **Écart avec le repère de la commande (267)** : je compte 258 lignes `compilee` dont Q_s a `role(_, lieu, _)` (258 aussi par recherche textuelle de `,lieu,` sur toute la ligne, Q_n comprise). Je n'explique pas l'écart de 9 ; il vient peut-être d'un autre état de l'index. À rapprocher du chiffre d'origine.
- **Par préposition** (`comptes_par_preposition.tsv`, par langue et par statut ; lignes `compilee`) :
  - lieu : en `in` 76, `on` 42, `at` 24, `before` 11, `near` 1 ; fr `dans` 58, `sur` 33, `devant` 12, `sous` 3, `derrière` 1. `près` n'apparaît dans aucun statut ; `behind`, `beside`, `under` n'apparaissent pas en compilee (présents en partielle et non_prise_en_charge).
  - instrument : en `with` 41 ; fr `avec` 30.
  - Sur les 14 prépositions de `lieu_case`, 10 apparaissent dans des lignes `compilee`.
- **Gardée ?** Sur les 263 atomes `lieu` des lignes `compilee`, 0 est gardé sur le même complément ; 2 le sont ailleurs (de façon stricte) : 71O7831 « persist in idolatry » (un autre « in ») et 73F223421 « preaching in the synagogue in Ephesus ». Pour `instrument` : 0 sur le même complément, 1 ailleurs (71E133 « covenant with Moses … with a sacrifice »).
- **Le français « à » n'est pas touché** : `lieu_case` ne contient ni « à », ni « au », ni « en » ; « à Rome » reste une `relation` (`à` 818 occurrences dans Q_s ; `en` 1 316). Le cas « at » (en) est par contre dans `lieu_case`, d'où une asymétrie de langue : « at » est effacé, « à » ne l'est pas.

## 3. Lignes où le masquage de `remplace/2` est la seule raison du silence (`v2_lignes_masquees.tsv`, `gerondif.tsv`)

Résultat net : **deux lignes, toutes deux déjà `partielle`**.

- `73C72216` en, « Christ preaching in Sychar » : avec `remplace/2` actuel, la perte de « in » est couverte (`r(in, Sychar)` devient `ro(lieu, Sychar)`) et le gérondif est réécrit. Sans `lieu_case`, pertes = `[in]`.
- `43C734` en, « child playing with animals » (instrument, à part) : pertes = `[with]` sans `instrument_case`.

Constat plus important pour la spécification : `remplace/2` ne s'applique qu'à la réécriture des gérondifs, **6 lectures sur 81 394** en ont une. Il ne masque donc **pas** la perte des 258 lignes `compilee` : celles-ci sont silencieuses parce qu'**aucun détecteur n'existe** pour une préposition effacée par `role_syntaxique/6`, non parce que `remplace/2` la couvre. Corriger `remplace/2` seul ne rend visible aucune ligne `compilee`.

## 4. Simulation (`comptes.txt`)

Aucun statut n'est modifié dans l'index ; les nombres sont ceux qu'un détecteur ferait. Base : 11 048 `compilee`.

- **V1 : `relation_generalisee(Prep, Role)`, la ligne passe en `partielle`** (raison ajoutée, comme les détecteurs du lot 2 ; pas d'effet sur `partielle` ni `non_prise_en_charge`, dont la raison s'ajoute seulement).

  | définition de « gardée » | lieu seul | instrument seul | les deux | compilee restantes |
  |---|---|---|---|---|
  | stricte (ailleurs dans Q_s) | −256 | −70 | **−320** | 10 728 |
  | même complément | −258 | −71 | **−323** | 10 725 |

  Les 3 lignes qui diffèrent (71O7831, 73F223421, 71E133) perdent bien la préposition de *leur* complément : la définition « même complément » est la fidèle.
- **V2 : `remplace/2` sans couverture de `lieu_case`** : −**0** `compilee` (la seule ligne touchée, 73C72216, est déjà `partielle`). Effet réel : la réécriture du gérondif est abandonnée pour ce libellé (trait `gerondif_non_reecrit(perte([in]))`, « la compilation est celle d'avant la règle ») ; la Q_s de cette ligne changerait, mais **son nouveau statut n'est pas simulé** : il faudrait recompiler (K Iconclass), que la consigne interdit de charger sans escalade. Rien n'indique qu'elle devienne `compilee` (une note ne change pas le statut, mais la Q_s d'avant la règle n'est pas mesurée ici).
- **V1 et V2 ne coïncident pas** : −320/−323 contre 0. V2 est un sous-ensemble minuscule de l'effet de V1 (1 ligne `lieu`, déjà `partielle`). Une spécification qui ne prendrait que V2 n'obtiendrait rien sur l'index ; V1 est le détecteur, V2 le nettoyage de cohérence (le contrôle de perte ne devrait pas tenir pour couverte une perte que le détecteur nomme).

## 5. Sous-cas utiles à la spécification

**5.1 Générique ou spécifique** (classement *proposé* par moi, à trancher par la propriétaire ; colonne `classe` des TSV). Lignes `compilee`, une ligne compte dans chaque classe qu'elle contient :

| classe | prépositions | lignes `compilee` (lieu) |
|---|---|---|
| générique | dans, in, at | 158 (dont **156** n'ont que des lieux génériques) |
| topologique | sur, on | 75 |
| spécifique (position relative) | devant, derrière, sous, before, near (+ behind, beside, under, près, absents en compilee) | 28 |

- Si le détecteur ne retenait que les prépositions spécifiques : −28 ; spécifiques + topologiques : −102 ; toutes : −258.
- « Générique » n'est pas « sans perte » : `in`/`at`/`dans` sont écartés de `relation(…, in, …)` mais l'événement perd quand même le lien avec la préposition (ANALYSE § 5.2 : rattachement à l'événement, non à la figure).

**5.2 Ce que `lieu` recouvre n'est pas toujours spatial** (colonne `complements` des lignes `compilee` ; liste *manuelle et approximative* `complements_non_spatiaux_main`) : 42 lignes `compilee` ont au moins un complément de lieu qui n'est pas un lieu : temps (« at night », « in winter », « on the day »), circonstance et manière (« in a dream », « in the presence of », « on advice », « on pretence of », « in guise of », « sur ordre », « sous l'autorité », « sous l'aspect de »), etc. S'y ajoutent, non comptés dans les 42, la plupart des 23 lignes `before`/`devant` (« before David/Solomon/Judith », « devant le roi ») : la préposition marque la présence devant une personne, non une position. Pour ces lignes, la préposition porte un type sémantique (temps, présence, cause) que `lieu` écrase aussi. Le détecteur devra décider s'il nomme la perte par préposition seule (`Prep`, `Role`) ou aussi par classe de complément.

**5.3 Prépositions complexes et noms relationnels** : l'anglais « in front of her », « on top of », « on the side of » sont lus comme `in`/`on` + un nom (« front », « top », « side »), complément de lieu : la préposition effacée est `in`, non « in front of » (19 atomes `in … front`, aucun en `compilee` ; en `compilee` : « at the foot/side/hand », « on the back » ×3, « in the middle »). Le détecteur, en nommant `Prep`, recevra `in` pour une position « devant » : il faut décider si le nom relationnel entre dans la raison. Le français « devant » est une préposition simple.

**5.4 Sœurs d'Iconclass qui ne diffèrent que par la préposition** (`soeurs_memes_Qs.tsv`, `soeurs_texte.tsv`, `soeurs_meme_parent_lieu.tsv`) :
- *Q_s identique à renommage de variables près et prépositions différentes* : **0 groupe**. L'effacement ne fait donc pas collider deux notations de l'index dans l'état actuel.
- *Libellés identiques hors prépositions (jetons `case`), prépositions différentes* : 2 groupes seulement, tous deux sans lien spatial et sans `lieu` : 47H461/47H462 « weaving pattern » (« without »/« with ») et 45B413/45B414 « saluer le drapeau » (« avec »/aucune). 47H462 et 45B413 sont `compilee` avec `instrument`.
- *Sœurs probables (même langue, notation sans son dernier caractère, prépositions de lieu différentes, le reste du libellé pouvant différer)* : 261 groupes, 42 contenant une ligne `compilee`, 2 dont toutes les lignes sont `compilee` ; exemples : 31B11 « dormir dans un lit » / 31B12 « dormir sur une chaise » ; 11F46 « Christ-child sitting on Mary's shoulder » (compilee) / 11F45 « Mary kneeling, the Christ-child in front of her » (partielle). Dans ces cas la préposition est effacée mais d'autres mots (complément) distinguent les lignes : le coût visible est la perte d'une précision, non une collision de requêtes.

## 6. Limites

- La préposition source est lue sur la lecture corrigée (partie 1) ; **les atomes d'aspect (a1_, a2_)** ne sont pas lisibles (744 atomes, statut partielle ou non_prise_en_charge, aucun en compilee).
- « Gardée » est testée sur le nom de la préposition (lemme ou forme) dans `relation(_, R, _)` ; une préposition conservée sous une autre forme (« au » pour « à le ») n'est pas comparée à `lieu_case` (qui ne les contient pas).
- Le classement générique/topologique/spécifique et la liste des compléments non spatiaux sont de ma main : ce sont des hypothèses de travail, non des décisions.
- V2 : le nouveau statut de 73C72216 après abandon de la réécriture n'est pas mesuré (recompilation avec K nécessaire). V1 est une simulation sur la structure de Q_s ; aucune requête n'est rejouée.
- Écart non expliqué : 258 contre le repère 267.
- Les « sœurs » reposent sur une heuristique de parent (notation tronquée d'un caractère), pas sur l'arbre d'Iconclass (K non chargé).
