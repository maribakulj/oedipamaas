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

## 1. Principe : un individu désigné par sa relation à un autre

Le principe est général : il ne s'appuie sur rien de propre à Iconclass. Une **description relationnelle** désigne un
individu p par une relation R à un individu x nommé X : p est tel que R(p, x) et nom(x, X). Une notation Iconclass dont
le nom est relationnel n'est qu'un cas d'application. Sa requête porte cette description (§ 2), et non une liste de
chaînes.

Le texte désigne p quand sa lecture contient une entité e dont **la structure** (les dépendances, pas la suite des mots)
porte la même description. Quatre points se règlent par principe, et non au cas par cas.

- **(P1) Structure, pas contiguïté.** On lit la tête nominale de e et son complément relationnel : un génitif (« X's »),
  ou un complément de nom introduit par of, de, du, des ou d'. Les modifieurs de la tête (numéral, adjectif, déterminant,
  apposition) n'interviennent pas. « Noah's three sons » et « les cinq martyrs franciscains du Maroc » portent la même
  relation que « Noah's sons » et « les martyrs du Maroc ».
- **(P2) Nombre.** Le lemme de la tête compte, pas son nombre. Le pluriel de la requête (SONS) désigne un groupe. Une
  entité du texte au singulier (« Ham, son of Noah », « Noah's son Ham ») désigne un membre de ce groupe. Le lien est
  alors `membre_de` : une hypothèse plus faible que l'identité, rangée après elle, et jamais une certification. Au
  pluriel, le texte désigne le groupe, ou une partie du groupe s'il porte un numéral inférieur ou une énumération : c'est
  aussi une hypothèse.
- **(P3) Autre relation.** La relation du texte, de tête R', se compare à R par WordNet/WOLF (§ 6 de R-P). Il y a trois
  cas :
  - même synset : même relation ;
  - R' plus spécifique que R (hyponyme) : même relation, hypothèse ;
  - R' plus général que R, ou sans lien : **pas de désignation** de R-de-X. « The two orphans of Pandareus » ne désigne
    pas 95B(PANDAREUS' DAUGHTERS) par la relation. Que ces orphelines soient les filles est un savoir sur le récit, que
    le texte n'affirme pas. La sorte reste une préférence (règle du 24/12), mais l'identité de relation est une condition
    de la désignation, pas une préférence : elle vient du texte.
- **(P4) Titre et apposition.** Le nom de x se lit en entier (§§ 7.2 à 7.4 de R-P). Un nom commun de WordNet placé avant
  X et relié à lui (`compound`, `flat`, `appos`), quelle que soit sa majuscule (« King Dion », « le roi Dion », « Prophet
  Noah »), est une apposition et non une partie du nom : x reste désigné par X. Après X, la règle du § 7.4 vaut (la
  majuscule prolonge le nom). L'asymétrie vient de la grammaire des deux langues : le titre précède le nom.
- **Hors périmètre déclaré : l'épithète d'origine.** « Dion of Syracuse » n'est pas un possesseur. C'est une épithète
  qui fait partie de la désignation de Dion. Sa lecture (une particule suivie d'un toponyme) relève de la lecture des
  noms propres, en dehors de ce lot. Ce cas reste une perte déclarée.

La désignation est toujours une hypothèse (`designation_supposee`), jamais une certification. Une négation, une
hypothèse ou une simple mention du texte s'appliquent à e comme à toute entité, par les règles existantes : la
désignation relationnelle ne les contourne pas.

## 2. Représentation

- **Côté requête.** Pour une notation dont le nom est relationnel, la compilation ajoute à `nom(v(p), Formes)` une
  disjonction : `et([type(v(p), R), relation(v(p), gen, v(x)), nom(v(x), [X…])])`. `gen` est une relation entre
  individus, et non le rôle d'un événement. Le noyau 0.4 représente déjà `type/2`, `relation/3` entre entités et
  `nom/2` : les libellés compilés en contiennent (`relation(v(e_1_3),'\'s',v(e_1_1))` pour 11I62(NOAH'S SONS)1).
- **Côté lecture.** Le lecteur produit déjà les génitifs et les compléments de nom. Il faut les normaliser en une seule
  relation `gen`, et seulement quand la tête du complément est une entité. Le complément d'un événement n'en relève pas
  (« the sons of Noah building the ark » : « of Noah » dépend de « sons »).
- **Côté vérificateur.** Deux liens nouveaux sont valides contre le graphe :
  - `designation_relationnelle(R, X)` : le graphe contient e de tête R, ou d'un hyponyme de R, reliée par `gen` à une
    entité désignée par X ;
  - `membre_relationnel(R, X)` : de même, quand le nombre diffère (P2).
  Les deux sont des liens d'hypothèse : ils ne peuvent pas soutenir un statut certifié. C'est une modification critique
  du vérificateur : revue ciblée Opus, tests indépendants, contre-modèles (§ 4).

## 3. Garanties, compatibilité et dépendance

- **Garanties conservées.** Aucune règle de déduction n'est ajoutée au noyau. Les seuls ajouts sont une disjonction dans
  les requêtes et deux liens d'hypothèse au vérificateur. Toute conclusion certifiée aujourd'hui reste certifiée par les
  mêmes preuves, puisque la disjonction ajoutée ne retire aucun chemin. Aucune conclusion ne devient certifiée par les
  nouveaux liens.
- **Compatibilité.** Les représentations existantes (listes `nom/2`, formes jointes de R-P v3) restent valides et lues.
  Les preuves anciennes se vérifient à l'identique, ce qu'on teste en rejouant les preuves de main. Une fois la
  désignation en place, il faut mesurer si la jonction lexicale de R-P v3 devient redondante, plutôt que d'additionner les
  deux sans contrôle.
- **Dépendance à l'extension du noyau** (arbitrage de Marcel du 26/12, point 1). C'est une question distincte : une
  relation entre individus (parenté, appartenance), et non un rôle d'événement, que le noyau 0.4 exprime déjà. Elle peut
  donc être engagée sans attendre. Elle s'aligne pourtant sur l'extension (fil « Attribuer les rôles sémantiques des
  libellés ») : `gen` doit y entrer comme relation entre entités, distincte des rôles d'événement, et ne doit jamais être
  confondue avec eux. Si l'extension introduit un inventaire typé des relations, `gen` et ses sous-espèces éventuelles
  (parenté, appartenance, origine) y prennent place.

## 4. Contre-modèles et tests indépendants

Les tests s'écrivent d'après cette spécification, par un autre auteur que l'implémenteur. Chaque cas a un jumeau
positif.

- **Portée de la relation** : « the wife of Noah's son » désigne l'épouse du fils, et non NOAH'S SONS par « son ». La
  tête désignée est « wife », dont le complément est « Noah's son ». La relation ne monte pas d'un niveau.
- **Coordination** : « the sons of Noah and Lot » désigne les fils de chacun, deux hypothèses, sans fusion des deux. Le
  « et » n'est jamais lu comme un « ou » (cause 3 des 160 erreurs).
- **Négation, hypothèse, mention** : « not the sons of Noah », « perhaps the sons of Noah », « a book about the sons of
  Noah » suivent les règles existantes de polarité, de modalité et de figuration.
- **Événement** : « the sons of Noah building the ark » : « of Noah » ne s'attache pas à « building ».
- **Autre relation** : « the orphans of Pandareus », « the friends of Noah » : aucune désignation par la relation.
- **Nom plus long** : « the sons of Noah Webster » : aucune désignation (I-P6).
- **Faux connus** : « Campement de caïds (Maroc) », « aux armes de Philippe de Béthune », « Noah's Arcs » : aucune
  désignation.
- **Garantie** : sur un jeu de documents dont les conclusions certifiées sont connues sur main, les mêmes conclusions
  restent certifiées, et aucune nouvelle n'est certifiée par un lien relationnel.

## 5. Mesure

- Les 932 sondes de R-P servent de non-régression, et non de preuve de gain : elles ont servi au diagnostic. Leurs 32
  pertes sont reclassées en justes, résolues ou restantes.
- Une seule mesure du banc, sur des notices réelles neuves (protocole de la PR 140, § 7.7), sur la version qui porte
  cette désignation.
