# Lecture première, lot 01 (compilation_A_1412, récupération constructive, lot 1) : difficultés et critères adoptés

Arbitre `SA-L1`, premier temps seulement (GUIDE_ADJUDICATION.md § 3). Ces notes ont été écrites d'après les feuilles de
phase 1, le guide d'annotation v2.1, le schéma, les fiches exemplaires et l'errata (`ERRATA_GUIDE_V2_1.md`, E-1 à E-10).
Je n'ai vu ni les fiches X et Y, ni le relevé. Ce ne sont pas des règles : je n'ai rien écrit au journal des règles.

- 9 fiches, dans `premiere/<id>.json`, `annotateur` : `SA-L1-premiere`, dans l'ordre de l'index (L028, L038, L049, L001,
  L002, L036, L044, L045, L026).
- Chaque fiche passe le schéma 2.1 (Draft 2020-12, `python3 -I`) et un sous-ensemble des contrôles croisés du § 10
  (étendues et `mots` dans le libellé, références d'éléments, D8/D9 sur le libellé entier, nombre de précisions D9,
  règle fixe du § 7.2, forme de la `q_ref`, commentaire ≤ 600 signes). Le script et ses contre-épreuves (toutes
  rejetées) sont dans mon brouillon, `/home/user/scratch/semantic-auditor_lot1_arbitre/`.

## 1. Les critères généraux que le guide ne donne pas

| # | critère adopté | unités | paragraphe du guide |
|---|---|---|---|
| K1 | **Un enfant qu'aucune lecture tirée de l'intitulé ne couvre** (un enfant narratif sans la figure du libellé ; un enfant qui met le libellé dans l'aspect d'un « ~ » ; des instruments sous un verbe nu) n'exclut rien : j'applique la pratique de l'errata E-8. L'intitulé suivi d'un renvoi est lu littéralement (3.10), le renvoi hors de Φ. | L001, L026, L028, L049 | 8.2, 3.10, E-8 |
| K2 | **Un D4 à la lettre de la liste fermée.** « 's » et un possessif devant un **nom d'action** (« the Israelites' stay », « their journey ») font un D4 : la liste ne lève le D4 devant un nom d'action que pour « of », « de ». « of » + un **nom propre** après un mot de rubrique (« the story of Balaam ») fait aussi un D4 : 3.7 ne lève le D4 après un mot de rubrique que devant le générique qui reprend X. | L036, L044, L045 | 2.1 (D4), 3.7, 5.6 |
| K3 | **« during X »** (une préposition de temps et un événement de repère) désigne une partie du récit : un `source_texte` (L2), le repère non figuré, comme « avant la traversée du Jourdain ». | L036 | 3.10 |
| K4 | **« the story of X », « histoire de X » sans parenthèses**, dans une notation qui n'est pas une notation à nom, n'est pas le préfixe « (story of) » du 4.9 : « story » est un mot de rubrique, donc un `theme` (L1). | L044, L045 | 4.9, 2.1 |
| K5 | **Une ville complément d'un nom d'action** (« prophéties … contre Tyr ») n'est pas une figure : pas de D2, une relation de l'événement vers elle, pas de `distincts`. | L001 | 2.1 (D2), 5.8 |
| K6 | **« voyage nommé : épisode »** : `contexte_restrictif` (l'épisode est une partie, non une espèce, du voyage). `categorie` (nom de scène suivi d'une description) donnerait le même Φ : un désaccord sur ce point serait de forme. | L028, L049 | 4.3 |
| K7 | **Un complément abstrait en « of », « de »** (« of refuge ») se décompose (5.2) quand ni l'autre langue ni les mots-clés ne font du groupe un seul mot : référent de sorte `concept`, relation `lex:of` / `lex:de`. | L002, L038 | 5.2, 3.7 |

## 2. Les unités en difficulté (une ligne par cas douteux, avec les options)

**À décider (la classe de représentabilité en dépend)**
- **L001, L026, L028, L049 (K1)** : options (a) lecture littérale de l'intitulé, enfant sans effet (retenue, représentable) ; (b) lecture « partie du récit » ou « domaine » (`source_texte` L2, ou `theme` L1), qui couvre les enfants (non représentable). Le guide ne dit pas si l'argument des enfants peut changer la forme d'un intitulé suivi d'un renvoi : dépendance à nommer, « portée de l'argument des enfants pour un intitulé narratif ou un verbe nu ».
- **L036 (K3)** : options (a) `source_texte` pour « during their journey through the desert » (retenue, non représentable, L2) ; (b) relation `lex:during` vers un voyage figuré, avec les Israélites (représentable_equivalente). Le guide ne traite que d'un libellé entier désigné par le temps.
- **L044, L045 (K4)** : options (a) `theme` sur « story / histoire » (retenue, non représentable, L1) ; (b) préfixe de gabarit, ni construction ni élément, Φ = Balaam seul (représentable_equivalente). Le 4.9 écrit le préfixe entre parenthèses ; il ne dit pas si la règle vaut sans elles.

**Sans effet sur la classe, mais sur Φ**
- **L036 (K2)** : D4 à la lettre, relation `lex:'s` du séjour vers les Israélites ; l'option est `role agent` (5.6 par analogie). Les deux sont représentables, mais les Φ diffèrent.
- **L044, L045 (K2)** : D4 à la lettre (relation `lex:of` / `lex:de` dans l'aspect) ; l'option est de ne pas relever de construction (theme seul). Même classe.
- **L001 (K5)** : D2 si Tyr est prise pour une personnification (les enfants la personnifient) : le Φ ne diffère que par un `distincts`.
- **L028, L049 (K6)** : `contexte_restrictif` ou `categorie`, même Φ.

**Peu douteuses**
- **L002, L038** : confiance haute. Seul point d'écriture : la décomposition de « villes de refuge » (K7) et la sorte `concept` du refuge (la sorte n'entre pas dans Q).

## 3. Escalades

- Aucune escalade bloquante : chaque feuille est complète et lisible, et le guide a permis une fiche valide pour chaque unité.
- K1 est une question de principe que la lecture première ne tranche pas : je la remonte comme dépendance nommée, pour la décision (second temps) et pour une éventuelle révision du guide.
- Les feuilles disent toutes « Notes : non disponibles dans la base » : aucune note n'a pu servir de source.
- Aucun défaut de ressource relevé sur ces neuf feuilles (fr et en concordent ; « Nombre25 » dans le libellé fr de 71E332 est une coquille sans effet sur l'unité en).
