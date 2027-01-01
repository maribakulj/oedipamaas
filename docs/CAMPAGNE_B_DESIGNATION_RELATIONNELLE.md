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

## 6. Décisions après la relecture indépendante (orchestrateur, 26/12)

La relecture (auditeur sémantique, rapport privé `REVUE_SPEC_DESIGNATION_RELATIONNELLE.md`, contre-modèles c1 à c10
exécutés, moteur et oracle d'accord) a jugé la v1 de cette spécification **à amender**. Les décisions suivantes
remplacent ce qui les contredit aux §§ 1 à 5.

- **D-R1, représentation (B1) : atomes ordinaires, avec une hypothèse obligatoire.** La branche relationnelle est une
  disjonction d'atomes ordinaires : `type(v(p), R)`, une relation d'argument, `nom(v(x), [X…])`. La négation, la modalité
  et la figuration s'y appliquent atome par atome, par les règles existantes. La branche est reconnaissable par un
  constructeur déclaré, `relationnelle(P, R, X, Atomes)`. Toute preuve dont la sélection passe par elle doit porter
  l'hypothèse `designation_relationnelle_supposee(Oe, R, Ox, Ks)` : Oe l'assertion de la tête, Ox l'assertion de nom du
  possesseur, Ks les clés de la notation, nature `designation`. Le vérificateur l'exige (V5), et `forme_contenu/1` reçoit
  cette forme. C'est une modification critique : revue ciblée Opus après l'implémentation.
- **D-R2, garantie (B2).** Une preuve qui passe par la branche n'est **jamais** certifiée, quel que soit K. C'est
  l'hypothèse obligatoire de D-R1 qui le garantit, et non l'absence d'exhaustivité dans K. Il faut aussi un **contrôle des
  noms portés par p** : si l'entité tête porte elle-même un nom dont les candidats sont certainement distincts de ceux de
  Ks (c4 : « Ham, son of Noah »), la branche ne vaut pas. Test obligatoire sous K clos : c1 donne
  `etablie_sous_hypotheses` avec cette hypothèse.
- **D-R3, statuts (B3).** La garantie du § 3 se réécrit ainsi : en calcul complet, l'ensemble des substitutions
  certifiables ne décroît pas, et aucune n'est certifiée par la branche. Les autres statuts peuvent changer dans des
  sens qui sont des conséquences de Belnap, et non des défauts. On les déclare et on les mesure :
  - une réfutation de la seule branche A devient `inconnue` (c3) ;
  - `inconnue` devient `non_certifiee` ou `contradictoire` (c6) ;
  - sous échéance, un code certifié peut devenir `incomplet`, ce qui se mesure par le coût.
  La mesure compare les statuts avant et après sur les 932 sondes, et un code obtenu par la seule branche B porte
  `necessaire: false`.
- **D-R4, relation d'argument et compatibilité (B4).** Le lecteur n'est pas modifié. La relation d'argument d'un nom
  relationnel est un **concept de relation de K**, atteint par `sens/4` depuis « 's », of, de, du, des et d' dans les
  deux langues, comme le prévoit la décision 35 (préposition polysémique : plusieurs lectures, sous l'hypothèse de sens,
  donc une préférence). Ce concept n'est pas une relation interchangeable : c'est la place d'argument de R, et la relation
  sémantique est R elle-même. La compatibilité se teste par **monotonie** : pour tout certifiable de main, il existe un
  certifiable nouveau de même σ restreinte et de mêmes hypothèses. On vérifie aussi que les preuves de main restent
  acceptées contre les requêtes de main (c8).
- **D-R5, nombre et partie (B5) : pas de désignation au singulier dans ce lot.** Le singulier « Ham, son of Noah »
  dénote un membre, une partie au sens de la sémantique des pluriels (Link). Ce n'est pas une désignation plus faible du
  groupe. Le lier à `nom/2` affirmerait une identité fausse, même sous hypothèse. La branche exige donc le **pluriel
  défini** de la tête quand la notation est au pluriel, et le singulier quand elle est au singulier. Le lecteur doit
  exposer le nombre de la tête : c'est un ajout au contrat des assertions, listé et testé. La relation de partie demande
  une extension de l'expressivité du noyau, que Marcel a validée en principe le 26/12 avec ses conditions. Elle est
  renvoyée à cette extension. Savoir si l'image d'un seul fils relève de la notation du groupe est une **question de
  politique de codage**, posée à la propriétaire, qui ne se tranche pas dans le moteur. D'ici là, « Ham, son of Noah »
  reste une perte déclarée. (P2) est retiré.
- **D-R6, même relation (B6).** Elle se juge par le **même synset**, ou sa traduction WOLF, comme au § 6 de R-P. Un
  hyponyme ne donne pas de désignation (« mother-in-law » n'est pas « mother »). Le cas « hyponyme, hypothèse » de (P3)
  est retiré. Les **modifieurs non subsectifs** de la tête annulent la branche : adoptif, spirituel, putatif, prétendu,
  ancien, ex-, faux, et leurs équivalents. Ils forment une classe fermée de la grammaire des deux langues, tenue dans
  les ressources linguistiques et non dans le moteur, au même titre que les titres du § 6. Les autres modifieurs
  (numéral, adjectif subsectif) n'interviennent pas, comme dit (P1). Les noms déverbaux ou agentifs (founder, murderer,
  teacher : un sens de WordNet dérivé d'un verbe) sont exclus du lot, car ils portent un rôle d'événement et relèvent de
  l'extension (N2).
- **D-R7, mot à majuscule avant X (B7), option (b).** Avant X, un mot à majuscule de classe ouverte prolonge le nom,
  comme le prénom le fait (« Rose Noah », « Pierre Noé »), sauf s'il est un **titre de personne au sens de WordNet** :
  l'un de ses sens nominaux descend d'un concept de rang ou de fonction de personne (souverain, aristocrate, dignitaire,
  chef religieux, prophète). Dans le doute, le nom continue. Cela tient I-P6. Tests : « the sons of Rose Noah », « les
  fils de Pierre Noé », « the wife of Grace Dion » ne désignent pas ; « the wife of King Dion » et « le roi Dion » désignent.
  (P4) est remplacé par cette règle.
- **D-R8, présence des relata (B8).** La branche exige que la tête e soit figurée (c'est elle qui est codée) et que x soit
  **nommé**, pas qu'il soit présent : x peut n'être que mentionné. Pour la portée (c9, « the wife of Noah's son »), la
  branche ne vaut que pour une tête e qui n'est pas elle-même le complément d'un autre nom relationnel figuré : dans
  « the wife of Noah's son », « son » est le relatum de « wife », et non la figure codée. Le statut existentiel des
  participants non figurés est le même problème que pour les événements de l'extension : la règle s'alignera sur la sienne
  quand elle sera écrite.
- **N1.** (P3) et D-R6 ne produisent jamais d'appui négatif, de réfutation ni de statut de rejet : une absence de
  désignation n'est pas une exclusion.
- **N6, les deux chemins.** Sur « Noah's sons », la clé jointe (R-P v3) et la branche donnent le même p. Le statut retient
  la preuve la plus forte par l'ordre existant des statuts. On mesure si la jonction de la v3 devient redondante (§ 3).
- **Contre-modèles.** Ce sont ceux du § 4, ceux de l'annexe et de la liste « à ajouter » du rapport de relecture, chacun
  avec un jumeau positif, sous un K ouvert et sous un K clos.

## 7. Précisions après la seconde relecture (orchestrateur, 26/12)

La seconde relecture lève B1 à B8 sur le fond, chacun sous condition. Les précisions suivantes remplissent ces
conditions, et elles l'emportent sur les §§ 1 à 6 en cas de contradiction.

- **P-1, composants (D-R1).** Les composants qui doivent connaître le constructeur `relationnelle(P, R, X, Atomes)` sont :
  - la grammaire des requêtes (`requetes.pl` : `atomes_`, `sous_formule`, `forme_connue`, donc les chemins et la
    sélection) ;
  - la compilation des requêtes (définitions R-P) ;
  - le moteur (`satisfaction.pl`) ;
  - l'**oracle** (`satisfaction_reference.pl`), écrit par un autre auteur que le moteur ;
  - le vérificateur (`niveau(3)` : un collecteur d'hypothèses requises par constructeur ; `forme_contenu/1` ; V5) ;
  - l'index (`codage.pl`, `cle_de_clause`) ;
  - `outils/mesure/requete_fermee.pl`.
  Les variables de la branche sont fraîches (N4).
- **P-2, relation d'argument : D-R4 est remplacé.** La relation ne passe pas par `sens/4`, que le compilateur ne range
  pas (catégorie `r`), et qui, sans exhaustivité, affaiblirait des atomes existants (contre-exemple PN-2). La branche
  emploie les **mots du texte** : une disjonction `relation(v(p), M, v(x))` sur les marques du génitif et du complément de
  nom de la langue de la requête (en : 's, ', of ; fr : de, d', du, des). Ces marques forment une classe grammaticale
  fermée, tenue dans les ressources linguistiques. Les atomes `relation` existants des libellés ne changent pas, aucune
  table de sens n'est ajoutée, et il n'y a donc aucun affaiblissement hors de la branche. **Limite déclarée** : la
  branche n'agit que si la langue du texte est celle de la requête (le mot se compare par `mot(L, W)`). Entre langues,
  elle est inerte, ce qui est sûr. La polysémie des prépositions (décision 35) reste couverte par l'hypothèse obligatoire
  de D-R1 : la lecture comme argument est toujours supposée.
- **P-3, déverbaux (D-R6).** N'est déverbal qu'un nom formé par un **suffixe agentif** (en : -er, -or, -ant, -ent ; fr :
  -eur, -euse, -teur, -trice, -ant) et lié dans WordNet à un verbe dont il est l'agent (lien dérivationnel vers un sens
  verbal). martyr, father, mother, orphan, widow, son, wife, daughter ne sont pas déverbaux. Les suffixes sont une classe
  grammaticale fermée, tenue dans les ressources.
- **P-4, titres (D-R7).** On monte par les **seules hyperonymies**, sans les instances. Les racines sont des synsets
  WordNet 3.0 fixés par identifiant dans les ressources : souverain, aristocrate, dignitaire, chef religieux, prophète,
  et la classe `saint` du § 6 de R-P, que WordNet ne classe pas. Résidu déclaré : Earl, Duke, Prince et leurs semblables
  sont aussi des prénoms. Ils sont lus comme titres : le nom ne continue pas, et cela peut créer un faux, toujours
  conditionnel.
- **P-5, nombre et définitude (D-R5).** Le lecteur est modifié **de façon additive** : il expose le trait `Number` de
  l'analyseur sur l'assertion de la tête. Ce changement du contrat des assertions est listé et testé. Cela lève la
  contradiction avec « le lecteur n'est pas modifié », qui ne vaut que pour la relation (P-2). La tête est un **pluriel
  défini** quand trois conditions sont réunies :
  - le trait est `Plur` ;
  - un déterminant défini ou un génitif possesseur est présent (« the sons of Noah », « Noah's sons », « les fils de
    Noé ») ;
  - aucun numéral ni partitif n'est présent.
  Un trait absent (« fils » invariable sans déterminant) laisse le nombre inconnu, et la branche ne vaut pas. Le nombre de
  la notation est celui de la tête de R dans Kn (lemme et forme de WordNet : SONS est un pluriel). Au singulier, la
  notation demande une tête au singulier avec un déterminant défini ou un génitif. (P1) est amendé : le déterminant et le
  numéral comptent pour le nombre, les adjectifs subsectifs n'interviennent pas.
- **P-6, présence et portée (D-R8).** L'exception « x nommé, pas présent » s'écrit à l'identique dans le moteur, l'oracle
  et le vérificateur : dans la branche, l'atome `nom(v(x), …)` admet un porteur seulement mentionné, et aucun autre atome
  ne reçoit cette exception. La tête e doit être un porteur présent. **Nom relationnel** au sens de la règle de portée :
  une entité qui a une relation par une marque de P-2 vers une autre entité. La branche ne vaut pas pour une tête e qui
  est elle-même le complément, par une marque de P-2, d'une autre entité (« the wife of Noah's son » : « son » n'est pas
  la figure codée).
- **P-7, somme de groupes et partitif** (confirmé le 31/12 pour le membre seul : § 17). Décision du coordinateur : un membre seul ne
  désigne pas le groupe (D-R5), et une coordination de possesseurs (« the sons of Noah and Lot », « the sons of Noah and
  of Lot ») ou un partitif (« two of Noah's sons ») ne désigne pas non plus la notation. Ces cas restent des pertes
  déclarées, présentées comme une politique de codage en attente de la décision de la propriétaire, et non comme des
  pertes résolues. Le § 4 est corrigé en ce sens. La relation de partie (option (b)) n'est pas engagée avant sa réponse.
- **N5.** Les têtes coordonnées (« the wife and sons of Noah ») sont une limite déclarée.

## 8. Décisions après la première implémentation (orchestrateur, 26/12)

- **Q-1, le numéral défini (P-5 amendé).** La définitude décide, pas le numéral. Une tête définie (déterminant défini ou
  génitif possesseur) avec un numéral dénote la somme maximale, dont elle donne le cardinal : « Noah's three sons »,
  « les cinq martyrs franciscains du Maroc » désignent le groupe. Seul le **partitif** (« two of Noah's sons ») dénote
  une partie, et il ne désigne pas (P-7). Un cardinal que K contredirait reste une préférence, jamais une exclusion.
- **Q-2, relatum mentionné (P-6 amendé).** L'exception « x nommé, pas présent » vaut pour les deux atomes de la branche qui
  portent x : `nom(v(x), …)` et la relation `relation(v(p), M, v(x))`. Pour la relation, seule la tête e doit être
  présente. Aucun autre atome ne reçoit cette exception.
- **Q-3, la jonction de R-P v3 est remplacée par la branche.** La jonction lexicale des formes relationnelles (§ 7 de
  R-P) désigne encore la coordination, le partitif et « adoptive son ». Ce sont deux mécanismes pour une même
  description. On garde le plus général : la jonction des formes de R-P3 dans le lecteur est **retirée**, et la branche
  relationnelle porte seule la désignation relationnelle, avec ses règles (pluriel défini, partitif, coordination,
  modifieurs, titres, portée). Les formes de R-P3 restent dans les listes de noms (lecture des libellés, compatibilité),
  et le lexique des noms joints de D1c (R-J) est inchangé. I-P5 de R-P devient : toute notation changée par R-P reste
  atteignable depuis un texte, par la branche. Les tests de bout en bout de `test_rp_v3_spec.pl` qui attendent
  `designation_supposee` sur X attendent désormais l'hypothèse relationnelle. Leur auteur les met à jour d'après cette
  décision.
- **Q-4, les traits ajoutés (P-5) et les graphes figés.** Les faits nouveaux du lecteur (`determination/2`,
  `quantification/2`, `modifieur_non_subsectif/1`, `coordonne/1`, `nom_sans_titre/2`, `nom_incomplet/1`) sont un ajout
  listé au contrat des assertions. Les graphes figés de tests qui comparent le graphe entier (`d_r_recit`, R3) sont mis à
  jour par leur auteur, avec chaque fait ajouté justifié par ce § 8. Aucune assertion existante n'est changée ni retirée.
- **Q-5, les références d'optimisation.** La référence de `optim_conformite` doit connaître le constructeur. Elle est mise
  à jour par l'auteur de l'oracle, et non par celui du moteur.

## 9. Décisions après le second tour (orchestrateur, 26/12)

**Mesure défavorable, gardée.** Avec Q-3 (jonction de R-P v3 retirée), les 932 sondes perdent 800 codes contre la v3.4
et en gagnent 7 (`dr_moteur/tour2/`). Les causes sont l'analyse des étiquettes et des titres, le pluriel nu, et la
portée P-6 sur les légendes (« A painting of the daughters of Orion »). Les décisions suivantes en tirent les
conséquences.

- **Q-3 est retiré : la jonction de R-P v3 est rétablie, et la branche s'y ajoute.** La branche relationnelle est un
  chemin de plus, et non un remplacement. La jonction garde ses limites déclarées : elle désigne encore, comme
  hypothèse, la coordination et « adoptive son ». En anglais, main le faisait déjà par X ; en français, non (« les fils de Noé
  et de Lot » n'avait aucun code sur main) : c'est alors un faux que la jonction ajoute. *(Rectifié le 1er janvier : ce passage
  disait « comme main le faisait déjà » pour les deux langues. Le singulier et le partitif, qu'il ne distinguait pas, sont
  retirés de la jonction par le § 7.5 de R-P.)* Les deux chemins se mesurent séparément
  (N6). I-P5 de R-P reprend sa forme du § 7 (lisibilité par la jonction). `test_rp_v3_spec.pl` revient à ses attentes
  d'avant le tour 2, et `test_rp_impl.pl` reprend les siennes.
- **P-6 amendé, la portée.** Une tête e est écartée seulement si elle est le complément, par une marque de P-2, d'une
  entité dont la tête est un **nom de personne** (un sens WordNet sous person.n.01 : « the wife of Noah's son »). Une
  œuvre, un objet ou un lieu (« a painting of the daughters of Orion ») n'écarte pas. Cette exclusion vaut quelle que
  soit la polarité de la relation (B) et quelle que soit la présence de l'entité qui gouverne (I) : dans le doute, pas de
  désignation, et ce n'est jamais une exclusion.
- **Divergences entre le moteur et l'oracle, tranchées.**
  - A : les règles ordinaires des sens s'appliquent à la marque. Si K inventorie un sens de la marque sans exhaustivité,
    l'hypothèse `sens_inventorie` est requise. Le moteur doit l'émettre.
  - C et F : le contrôle des noms et la même forme d'origine portent sur la forme sans titre.
  - D : l'énonciateur du porteur suit la règle ordinaire.
  - E : la classe fermée des modifieurs se lit aussi sur les coréférents de la tête.
  - G : deux relations de la tête par une marque de P-2 vers deux entités de classes différentes valent une
    coordination, quelle que soit leur polarité. Pas de désignation. Une requête qui aurait deux branches au même X est
    mal formée.
  - H : x seulement mentionné veut dire **toute portée** (represente, source, autre_oeuvre, histoire, non_ancre). La
    branche exige que x soit nommé, pas sa portée (D-R8). Le moteur et l'oracle s'alignent sur cette lecture.
- **Apostrophe typographique.** ’ et ’s sont des variantes typographiques des marques de P-2. Le test qui les accepte
  est conforme.
- **Hors lot, déclarés.** Les formes sans article (« fils de Noé », « wife of Dion »), et une tête à majuscule lue comme
  nom propre par l'analyseur, restent atteignables par la jonction, mais pas par la branche.

## 10. Derniers alignements (orchestrateur, 26/12)

- **Nom de personne (P-6).** Une tête gouvernante n'écarte e que si **tous** ses sens nominaux de WordNet descendent de
  person.n.01 (wife, son, daughter). Un nom qui a aussi un sens d'œuvre, d'objet ou de partie (study, figure, head,
  image, model, subject) n'écarte pas : « A study of the daughters of Orion » est désigné par la branche, comme
  hypothèse. La tête gouvernante se lit aussi sur ses coréférents (E). Le moteur s'aligne sur l'oracle pour l'écart
  restant du différentiel.
- **Portée de x (H).** Toute portée, y compris `oeuvre`.
- **Tests de R-P v3 (escalade 1 du tour 3), option (a).** Une preuve par la branche cite la désignation du possesseur
  (`designation_supposee` sur X) en plus de l'hypothèse relationnelle. C'est exact : x est identifié par son nom, sous
  hypothèse. Les tests de `test_rp_v3_spec.pl` qui exigent l'absence de toute désignation du possesseur portent sur le
  chemin de la jonction seule. Leur auteur les restreint à ce chemin. Les trois limites déclarées que la branche lève
  (« Noah's three sons », « les fils de Noah ») deviennent des tests positifs.
- **Graphes figés (Q-4).** Leur auteur met à jour les deux références de `test_d_r_recit`, R3, d'après la liste des
  termes ajoutés.

## 11. Nom de personne : le sens dominant (orchestrateur, 26/12)

La règle du § 10 (« tous les sens ») se révèle fausse à l'exécution. « Mother », « femme », « fils », « père » et
« mère » ont aussi un sens hors de la personne : elles n'écartent plus, et « La femme du fils de Filippo » désigne alors
FILIPPO'S SON. La règle juste est celle du **sens dominant**. Une tête gouvernante est un nom de personne si son
**premier sens nominal dans WordNet 3.0** (l'ordre de fréquence de WordNet) descend de person.n.01. En français, on prend
le premier rang WordNet parmi les synsets que WOLF associe au mot.

Avec cette règle, wife, son, daughter, mother, femme, fils et mère écartent. Study, figure, head, image, model et subject
n'écartent pas, car leur premier sens est une activité, un dessin, une partie du corps ou une représentation. Un mot
sans aucun sens connu n'est pas un nom de personne : choix validé, puisque dans ce cas la branche reste possible comme
hypothèse. Cela ne produit jamais d'exclusion, seulement l'absence ou la présence d'une désignation supposée.

## 12. Le sens dominant en français, et un défaut du lecteur (orchestrateur, 26/12)

- **Synsets nominaux seulement.** Le test « nom de personne » ne lit que les synsets **nominaux** que WOLF associe au mot.
  Le lecteur lisait aussi les synsets verbaux et adjectivaux : c'est un défaut à corriger. Il cause aussi le débordement
  de pile sur « La porte de la maison de Noé. », présent depuis 13334b76. Ce défaut est **bloquant**, et un test de non-
  régression le couvre.
- **Rang en français.** Le rang d'un synset WOLF est son rang WordNet pour le mot de tête anglais du synset. Le premier
  rang du mot français est le rang minimal parmi ses synsets nominaux. **Ex aequo** (549 mots, dont enfant, roi, maître,
  modèle, sujet) : le mot est un nom de personne si **au moins un** des synsets de premier rang descend de person.n.01.
  C'est la règle prudente du § 9 : dans le doute, pas de désignation par la branche (la jonction reste). Conséquence
  déclarée : « modèle » et « sujet » écartent en français, alors que leurs équivalents anglais n'écartent pas.
- **Instances.** On monte par les seules hyperonymies, comme au P-4 : une personne atteinte seulement par une instance ne
  compte pas.
- **Limite déclarée.** Queen et reine n'écartent pas si leur premier sens n'est pas une personne dans WordNet 3.0. On le
  constate, et on ne le corrige pas par une liste.
- Le vérificateur indépendant du terme (`tete_personne_reference.pl`, écrit par l'auteur de l'oracle) suit la même règle.

### 12.1 Ressources closes (orchestrateur, 28/12)

Un synset nominal de WOLF sans mot de tête dans WordNet est une **erreur de la ressource**, pas un synset à ignorer :
le moteur (`interpretation:rang_du_synset/2`) et la référence (`tete_personne_reference.pl`) la lèvent tous deux, sans
repli. La base intégrale n'en a aucun (0 sur 42 908). Les extraits de la base de la CI en avaient 564 sur 1 223, ce qui
faisait sortir 4 documents de `test_d0b_dr_impl` en `erreur_interne`. On garde l'erreur, et c'est l'extraction de la CI
qui doit être **close** : tout synset de WOLF qu'elle garde doit garder aussi son entrée WordNet (le mot 1 de
`wn_s.pl`). La construction de la base de la CI le contrôle et échoue si ce n'est pas le cas.

Précision (28/12). La clôture est **hyperonymique** : un synset ajouté apporte aussi toute sa chaîne d'hyperonymes
(`wn_hyp.pl`) jusqu'aux racines, ainsi que l'entrée WordNet du mot de tête de chaque synset de cette chaîne. Sans
cette chaîne, une personne n'est plus reconnue comme telle (50 cas dans la CI), et cela sans aucune erreur. Le contrôle de la
construction porte aussi sur cette chaîne. Un code de la CI qui change à cause de la clôture est une propriété de
l'extrait, et non une mesure du moteur. La référence du flux se régénère selon le LISEZMOI, avec chaque ligne expliquée.

## 13. Casse de WOLF (orchestrateur, 27/12)

La tête d'un nom relationnel est un nom commun : on la cherche dans WOLF **en minuscules, sans confondre les casses**.
Une entrée WOLF à majuscule (Jonas, Goliath, Américain) est un nom propre ou un gentilé, et n'est pas la tête. C'est le
comportement actuel du lecteur. La référence indépendante (`tete_personne_reference.pl`) s'y aligne. Les 364 écarts
mesurés s'expliquent tous par la casse, et n'ont aucun effet sur les sondes.

## 14. Décisions après la revue ciblée (orchestrateur, 27/12)

La revue ciblée (rapport privé `REVUE_CIBLEE_DR.md`) confirme D-R2 : aucune preuve passant par la branche n'est
certifiée, quel que soit K. Elle confirme aussi la monotonie dans le noyau. Elle relève deux points bloquants et une
décision.

- **B-1, § 9 E.** Le moteur est conforme. L'oracle et le vérificateur doivent lire `modifieur_non_subsectif` sur toute
  la classe de la tête, comme ils le font déjà pour la propriété, et le vérificateur doit refuser une preuve qui l'ignore.
- **B-2, casse et préfixe.** Le mot d'une propriété est comparé en minuscules. Le préfixe « ex- » d'une propriété ou
  d'un nom (« ex-wife », « ex-épouse ») annule la branche, comme « former ». Le test est un **prédicat commun**, défini
  dans les ressources linguistiques (`ressources_designation.pl`) et appelé par les trois composants, pour que le moteur
  ne produise plus une preuve que le vérificateur refuse. Les trois classes grammaticales que la revue a trouvées écrites
  dans le code vont dans les ressources.
- **D-1, nom de la notation nié sur la tête : option (a).** L'hypothèse relationnelle se traite comme la prémisse de
  `nom(v(p), Ks)` :
  - une négation certaine de Ks sur la classe de p exclut la branche, et la réfutation de main tient, ou devient
    `inconnue` comme c3 ;
  - une négation possible ajoute `negation_autre_designation`, comme sur main.
  La branche se plie ainsi aux règles de main sur les noms niés.
- **Mineurs.** Une assertion de nom porte au plus un `nom_sans_titre` (contrat de `docs/ASSERTIONS.md`). L'outil
  `inclusion:comparer` apprend le constructeur `relationnelle/4`. Les trois échecs de tests qui tiennent à l'analyseur
  (« fils bien-aimés de Noé » sans relation, « building » lu comme entité, analyse de « Pierre Noé ») sont **hors lot**,
  comme limites déclarées de l'analyseur. Leurs tests restent en échec et sont marqués comme tels, sans être désactivés.
- **Référence des titres.** Le critère des titres (P-4) n'a pas de référence indépendante. C'est une limite déclarée.

## 15. Derniers points (orchestrateur, 27/12)

- **Hypothèse de négation de la branche.** La branche a pour prémisse `nom(v(p), Ks)` entière. Son hypothèse de
  négation porte donc la liste entière (`negation_autre_designation(nom(R, Ks))`), alors que sur main elle porte une clé.
  Cette forme est propre à la branche. Le moteur, l'oracle et le vérificateur s'y accordent : elle est retenue.
- **Transition déclarée (D-R3).** Sous K clos, quand le nom de la notation est affirmé et nié sur la tête, main donne
  `contradictoire` et la branche `non_certifiee`. C'est une conséquence de la disjonction de Belnap, et non de D-1. Sous
  K ouvert, `non_certifiee` devient `etablie_sous_hypotheses`, comme pour une autre forme affirmée sur main.
- **Une forme de Ks sans désignation connue de K** n'est pas touchée par la négation d'une autre forme. C'est la règle des
  listes de noms de main, gardée.
- **Limites déclarées.** « foster » et « step- » détaché restent hors de la classe fermée. Le préfixe n'est lu qu'avec le
  trait d'union ASCII. Le cas INC-4 propre à la branche n'a pas de test. Aucun test de non-régression au codage ne couvre
  le fait qu'une preuve de branche refusée retire le code entier : c'est un risque structurel relevé par la revue.
- **Tests hors lot.** Les trois tests qui échouent par l'analyseur (§ 14) sont marqués `fixme`, avec leur raison. Ils
  s'exécutent et restent signalés, sans être désactivés.

## 16. Signature des familles (orchestrateur, 27/12, après la fusion de main)

`signature_famille.pl`, venu de main (protocole 1.9), lève une erreur sur `relationnelle/4`. Option (a) retenue : la
signature garde le constructeur et ses atomes, avec des mots abstraits comme pour les autres atomes. Une approbation
ne vaut alors que pour son schéma, branche comprise (I-4). La branche ne certifiant jamais (D-R2), cette approbation ne
peut pas ouvrir de certification par elle. L'option (b), qui rendrait non approuvable toute requête à branche, bloquerait
à tort le chemin par les clés de 386 requêtes.

### 16.1 Branche et partition des mots (C6), décision de l'orchestrateur du 27/12, après la fusion de la PR 157

La partition C6 des mots porte sur **tous** les emplacements de mot d'une requête, branche comprise. Cela vaut pour les
atomes de `relationnelle/4` et pour les mots de son en-tête `r(Nombre, Tete, Tetes, Ks)` : `Tete`, les éléments de
`Tetes` et ceux de `Ks`. Deux emplacements qui portent le même mot reçoivent le même mot abstrait, que l'un soit dans la
branche et l'autre au dehors, comme `Ks` partagé avec l'atome `nom` du disjoint. Les listes `Tetes` et `Ks` se comparent
comme des ensembles. Les marques du génitif et le mot de relation restent écrits, comme les autres mots fonctionnels
de C6. C'est l'écriture B du rapport de fusion. L'écriture A, avec un en-tête abstrait hors partition, et l'écriture C,
avec toute la branche hors partition, sont écartées : elles cassent la règle commune de C6 pour une seule construction.

Le renommage d'un contrôle d'invariance, qui remplace les mots en gardant la partition, doit donc descendre dans
`relationnelle/4`. Un renommage qui s'arrête à la branche rompt le partage de `Ks` avec l'en-tête, et un tel contrôle
ne prouve rien sur une requête à branche.

**Limite ouverte (27/12 ; tranchée le 31/12 : § 17.3).** L'écriture commitée ne fait pas partager aux éléments de `Tetes` le mot abstrait d'un
même mot hors de la branche : le code lit `Tetes` comme un seul ensemble, comme les clés d'un `nom/2`. Avec `Tete = fils`
et `Tetes = [son]`, `type(p,son)` et `type(p,homme)` au dehors donnent ainsi la même signature. Avec `Tete = son`, elles
diffèrent, car le mot du dehors partage alors le mot abstrait de la tête. En sens inverse, `Tetes` partage le mot abstrait
d'un ensemble de clés de même contenu (`Tetes = ['A']` et `nom(_, ['A'])`), ce qui est plus fin, donc sûr. La lettre du premier alinéa demande ce partage, mais l'auteur des tests du témoin y lit aussi une seconde
lecture possible. La différence est sans effet tant qu'aucune famille à branche n'est approuvée. Elle doit être
tranchée, et l'implémentation alignée, **avant** toute approbation d'une telle famille. Rapports :
`lot_rp/final/fusion_652be28/TEMOIN_RELATIONNELLE.md` (données) et la revue
`/mnt/project-files/revues_2612/pr132_suite/REVUE_OPUS.md`, § 2, qui donne les options : (a) mot à mot, (b) ensemble.

### 16.2 Garde mécanique (orchestrateur, 27/12, demandée par le fil d'intégration)

Tant que la limite du § 16.1 n'est pas tranchée, **aucune famille à branche n'est approuvable**. `codage:controler_entree/1`
refuse toute entrée `famille_justifiee(Sig, LQ)` dont la chaîne `Sig` contient la sous-chaîne `relationnelle(`. Le refus
est l'erreur `domain_error(famille_sans_branche, E)`, où `E` est l'entrée entière. Il est levé après le contrôle de
forme et avant celui de `signature_valide/1`. Comme toute erreur de la politique, il n'est jamais ignoré : la politique
entière est refusée, et rien ne se certifie par elle. Une politique sans aucune entrée à branche se comporte exactement
comme avant. Cette garde se lève par décision, en même temps que le choix entre (a) et (b) (remplacé par le § 17.4 : la garde reste). Depuis le
1er janvier, `versions_libelle:controler_entree/1` applique la même garde aux attestations de version (PR 176), et la
garde vaut pour les entrées à régime d'identité du protocole 1.10 (`famille_justifiee(Sig, LQ, Regime)`) et pour les strates
(`domain_error(strate_sans_branche, E)`, PR 187).

## 17. Décisions de la propriétaire du 31/12 et leurs suites

**17.1 Membre seul.** La mention d'un individu n'établit pas la présence de son groupe : nommer Noé n'établit pas ses
fils. La présence d'un seul fils ne l'établit pas non plus. Le choix du § 9 (P-7) n'est donc plus provisoire pour le membre
seul et le partitif. L'appartenance partielle pourra alimenter des propositions **distinctes et conditionnelles** : c'est un
lot séparé, hors de cette PR.

**17.2 Somme de groupes.** La décision ne parle pas de « the sons of Noah and Lot ». L'exclusion de la coordination
reste donc une abstention technique de l'orchestrateur (rattachement ambigu du second nom), et une perte déclarée.

**17.3 `Tetes` mot à mot (option (a) du § 16.1, décidée).** Cette section remplace la « limite ouverte » du § 16.1.
Dans l'en-tête `r(Nombre, Tete, Tetes, Ks)` :

- **chaque élément** de `Tetes` est un emplacement de mot, au même titre que `Tete`, que le mot de `type/2`, de
  `propriete/2`, de `evenement/2` et de `genre/1`. Le même mot reçoit le même mot abstrait partout, dans la branche et au
  dehors ;
- `Tetes` reste un ensemble : ni l'ordre ni les répétitions de ses éléments ne changent la signature. Son nombre
  d'éléments distincts, lui, la change ;
- `Tetes` s'écrit comme la **liste** de ses mots abstraits (`[w1]`, `[w1,w3]`), dans l'ordre de la forme canonique ;
- `Ks` reste un seul emplacement, comparé comme ensemble, comme les variantes de `nom/2`. Il n'est égal qu'à un autre
  emplacement de nom de mêmes variantes, jamais à un élément de `Tetes`, même de graphie identique. La seconde facette du
  § 16.1 disparaît donc ;
- une forme écrite où `Tetes` n'est pas une liste, ou n'est pas dans l'ordre canonique, n'est pas une signature valide.

Exemples. Avec `Tete = fils` et `Tetes = [son]`, `type(p,son)` et `type(p,homme)` au dehors donnent deux signatures
différentes. Une requête où `Tete` est dans `Tetes` et une requête où elle n'y est pas ont des signatures différentes.

**17.4 La garde du § 16.2 reste.** La propriétaire demande aussi (CE7 et CE8) que la distinction ou la coréférence des
entités soit représentée dans les signatures **avant toute approbation concernée**. Une requête à branche porte
plusieurs entités (la personne figurée et le possesseur) : elle est concernée. La garde n'est donc pas levée par le § 17.3. Elle se
lèvera quand les signatures porteront cette distinction.

**17.5 Place dans la chaîne, après FCR et la coordination des classes.** `corriger_designation_relationnelle` reste la
dernière étape d'ensemble : après le lot 3, la coordination, puis FCR. FCR juge ainsi la suffisante sans la branche,
comme sur main : la branche ne peut ni représenter un mot, ni rendre une ligne `compilee`. Le contrôle des raisons
(R3) porte sur la liste finale. L'ordre est le même dans `compiler_tout.pl` et dans `compiler_avec_voisins/3`.
