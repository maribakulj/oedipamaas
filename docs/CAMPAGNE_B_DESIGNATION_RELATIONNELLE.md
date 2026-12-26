# Campagne B : désignation relationnelle générale (spécification courte, orchestrateur, 26/12, sans implémentation)

## 0. Motif

R-P (`docs/CAMPAGNE_B_RP.md`) empêche qu'un possesseur nomme l'individu : « Noah » ne désigne plus 11I62(NOAH'S SONS).
La v3 rend lisibles les formes relationnelles attestées par Iconclass, par le lexique des noms joints. Ce mécanisme ne
lit que des suites contiguës et attestées. Il laisse donc perdus, ou sans solution propre :

- le nombre ou la forme : « Ham, son of Noah », « Noah's son Ham », « les fils de Noah » ;
- l'insertion : « Noah's three sons », « les cinq martyrs franciscains du Maroc » ;
- une autre relation que celle d'Iconclass : « the two orphans of Pandareus » ;
- l'épithète : « the wife of Dion of Syracuse » ;
- les titres hors tête de phrase : « King Dion's wife ».

Les 932 sondes de la v3.4 comptent 32 codes perdus contre main. Tous passaient par X seul, donc par le chemin que R-P
écarte. Une partie est juste (« Maroc. », « Orion. »), une partie est une vraie perte (les cas ci-dessus).

## 1. Principe

Une notation dont le nom est relationnel (« X'S R », « R OF X », « R DE X », au sens du § 1 de R-P) désigne **l'individu
p tel que R(p) et p est relié à un individu nommé X**. Le texte désigne la notation quand sa lecture contient une entité
e qui remplit trois conditions :

- sa tête est R, ou un lemme de même synset WordNet/WOLF, sans considération de nombre ;
- elle a un complément génitif, ou introduit par of/de/du/des/d', dont l'entité x porte un nom de la personne X (D-a) ;
- x est un nom complet (§§ 7.2 à 7.4 de R-P).

La désignation est une hypothèse (`designation_supposee`), jamais une certification. La relation lue n'est que celle
du texte, et la sorte de R reste une préférence (règle du 24/12), jamais une exclusion.

## 2. Représentation

- **Côté requête.** Pour une notation R-P, la compilation ajoute à `nom(v(p), Formes)` une disjonction relationnelle,
  `et([type(v(p), R), relation(v(p), gen, v(x)), nom(v(x), [X…])])`. `gen` est une relation entre individus, et non le
  rôle d'un événement. Le noyau 0.4 représente déjà `type/2`, `relation/3` entre entités et `nom/2` : les libellés
  compilés en contiennent (`relation(v(e_1_3),'\'s',v(e_1_1))` pour 11I62(NOAH'S SONS)1).
- **Côté lecture.** Le lecteur produit déjà les relations génitives et les compléments de nom. Il faut normaliser
  `'s`, `of`, `de`, `du`, `des` et `d'` en une seule relation génitive, quand le complément est une entité, et non un
  événement ni un lieu de l'action.
- **Côté vérificateur.** Un nouveau lien, `designation_relationnelle(R, X)`, est valide si le graphe contient l'entité de
  tête R reliée par la relation génitive à une entité désignée par X. C'est une modification critique : revue ciblée Opus,
  tests indépendants, contre-modèles.

## 3. Dépendance à l'extension du noyau (arbitrage de Marcel du 26/12, point 1)

- **Question distincte.** Il s'agit d'une relation entre individus, la parenté ou l'appartenance, et non d'un rôle
  d'événement. Le noyau 0.4 l'exprime déjà (§ 2). Elle peut donc être engagée sans attendre l'extension.
- **Appui utile.** L'extension validée le 26/12 (fil « Attribuer les rôles sémantiques des libellés ») doit distinguer
  les rôles d'un événement sans les réduire à des relations interchangeables. La désignation relationnelle doit
  respecter la même discipline : la relation génitive entre entités ne doit pas se confondre avec un complément
  d'événement (« the sons of Noah building the ark » : « of Noah » complète « sons », et non « building »). Si
  l'extension introduit un inventaire typé des relations, `gen` y entre comme relation entre entités, avec ses
  sous-espèces éventuelles (parenté, appartenance, origine), et cette spécification s'y aligne.
- **Garanties.** Elle n'ajoute aucune règle de déduction au noyau, seulement un lien de désignation au vérificateur.
  Les représentations existantes restent valides, puisque la disjonction est ajoutée et que rien n'est retiré.

## 4. Mesure et critères

- Sondes par règle du § 7 de R-P, plus les cas du § 0. Attendu : ces pertes sont reprises, et les faux du banc
  (« Campement de caïds (Maroc) », « Philippe de Béthune », « Noah's Arcs ») ne reviennent pas.
- Mesure du banc sur des notices réelles neuves (protocole de la PR 140, § 7.7).
- Une fois cette désignation en place, la jonction lexicale de la v3 pourrait devenir redondante. Il faudra mesurer
  s'il vaut mieux la garder ou la retirer, plutôt que de les additionner sans contrôle.
