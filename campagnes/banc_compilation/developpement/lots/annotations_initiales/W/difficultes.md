# Difficultés (annotateur W, guide 2.1)

Format : id — notation (langue) — point où le guide ne m'a pas permis de trancher — ce que j'ai fait.

## Clés de nom refusées par le motif `cle_nom` (virgule, « & »)
- 05eb695f — 98B(BRUTUS, L.J.)68 (fr) — la clé de la notation « BRUTUS, L.J. » a une virgule, refusée. J'ai écrit `["BRUTUS L.J.", "BRUTUS"]` (virgule supprimée, puis le nom du libellé).
- f4872298 — 11I62(GOG & MAGOG)5 (en) — la clé « GOG & MAGOG » (« & ») est refusée. J'ai lu deux individus, clés `GOG` et `MAGOG`, sans la clé de la notation. Doute : le § 5.3 (groupe nommé par la notation) pourrait imposer un seul référent `entite` de clé « GOG & MAGOG » ; le motif l'interdit.
- 98C(DION'S WIFE)6, 8960070d : l'apostrophe passe le motif (pas de difficulté de motif).

## Constructions et fonctions
- 3fef24e5 — 11H(ALL SAINTS)69 — « Tous Saints, tous les saints … au ciel » : nom puis glose, lu comme une apposition (pas de D1, par analogie avec « Hypéride, l'orateur ») ; « etc. » relevé en D13 `autre` (le guide ne cite que « and others »). « du saint » reprend le groupe nommé : le guide ne dit pas comment lire le générique singulier quand X est un groupe.
- 4e45f1f3 (71L3234) et 0eba78b9 (83(OVID, Metamorphoses III:402-436)) — « amenés …, torturés et mis à mort » ; « sees himself and falls in love » : un D1 de verbes coordonnés dont tous les événements sont exigés : aucune fonction de la liste ne convient ; j'ai écrit `autre` avec description. À signaler pour une révision.
- aaddae0a, 52108caf — « ; » entre une proposition et un groupe nominal : pas « de même nature » (D1), donc aucune construction ; j'ai conjoint les deux dans Φ.
- 20045593 — 33C3211 — D1 sur trois termes séparés par « ; » : synonymes par le mot-clé « andouille » seul, alors que le mot-clé « pantalon » (qui n'est pas un terme) fait hésiter sur « aucun autre » (3.2). D2 douteux pour « rivalité entre femmes pour l'amour d'un homme » (l'homme n'est que l'objet de l'amour). Chaque terme est un type d'une union (5.2) : la structure interne n'est pas décomposée.
- ad8004af — 11B3231 — « Dieu le Père tenant le crucifix, 'Gnadenstuhl', Siège de Grâce » : énumération par défaut (deux mots-clés, quatre termes en anglais) ; comme le premier terme est une structure, j'ai écrit le Φ par disjonction. Les trois termes sont peut-être des synonymes (aucune source du 3.2).
- 7bd7616d — 83(OVID, Metamorphoses V:107-148) — « The fight: … and others » : D13 `autre` sur « others » ; le référent « others » est un type `lex:other`.
- 4b45c0ac, fdcfbaa4 — épithètes à complément (« duc de Bohème et martyr », « évêque de Maastricht et de Liège ») : D1 épithètes coordonnées ; « Maastricht et de Liège » lu en coprésence (aucune source ne tranche contre une énumération).
- 7a403d0c — 11H(RAYMUND) — « of the Mercedarians » : un ordre n'est ni une chose ni un lieu ni clairement une figure : relation `lex:of`, sans D4.
- f4d68a8d et 1873bcf8 — 73C864 (en, fr) — « parable of the prodigal son » : titre d'un récit (source_texte, L2) ou référent « parabole » relié à un fils ? Les enfants ne départagent pas ; j'ai retenu le titre.
- 3deb3ca3 — 46C14923 — « two-wheeled » : adjectif composé non relevé en D12 (pas de référent pour les roues).
- 999aa721 — 31A32 — « (one of the five senses) » : D12 `epithete_d_un_ensemble` (cardinalité figurée exclue par les enfants) ; le guide ne dit pas comment écrire « one of » (relation `lex:one_of` depuis un événement).
- 50737c2e — 73F2921 — « story of … » sans parenthèses lu comme le préfixe de gabarit (4.9) ; le guide ne dit pas s'il fait un mot de rubrique.

## Portées et rattachements (ambiguïtés gardées)
- 50737c2e — 73F2921 (en) — « in Andrapolis » : rattaché au mariage ou à la fille du roi ; deux lectures, aucune source n'exclut.
- 67a93ab6 — 23R31 (en) — « 12 hours » : cardinalité figurée ou ensemble connu ; l'enfant 23R310 (douze heures nommées) soutient l'une, le parent (24 heures) l'autre ; deux lectures.
- df168233 — 11H(MARTIAL)59 (fr) — portée de « miraculeux » dans « activités et événements miraculeux » : deux lectures, aucune source. Les cas voisins d31ad6b9 (92L7213) et ef9bb669 (46B51) ont une source qui tranche (la sœur 92L7212 ; l'autre langue « dealing in money ») : une lecture, avec D13 `tete_seule`.
- bde52d5d — 12H13(RAMA)61 — « in exile in the forest » : le lieu peut porter sur l'exil ; une seule lecture, les deux compléments attachés à Rama (même image).
- e8eafe27 — 73F2721 — « preaching (and baptizing) » : énumération, facultatif ou conjonction ; aucune source n'exclut les deux autres ; confiance basse, une lecture (énumération), sans garantie.

## Marquage, rôles, écriture de Φ
- 9429dea5 (98C(SULPICIA)2), 9610e15d (98B(VESPASIAN)7), b03045eb (98C(CORNELIA)9), 942a5a34 (98B(ANACREON)9) — le générique « personnage de l'antiquité classique » est `difference` parce qu'au moins une sœur (« activités non agressives de X », « portrait of X ») ne l'a pas, contrairement à la fiche exemplaire 98B(HYPERIDES)68 où il est non distinctif. Je suis la règle des sœurs à la lettre.
- 9429dea5 — « les amours » : absent de la liste des mots de rubrique ; événement dont le sujet est agent (rôle non réglé).
- 9610e15d — « événements posthumes ~ personnage de l'antiquité classique » : événement ou mot de rubrique ? Quel côté du « ~ » est sujet quand Y est le générique qui reprend X ? J'ai mis Vespasien et les événements en sujets, le générique en aspect. Confiance basse. Même problème pour ff1dcede (11H(JOHN)1), 4dd133b5 (11H(SIMEON STYLITES)13), df168233 : un « ~ » après un mot de rubrique ou un tiret, avec des éléments à la fois dans l'aspect et dans la partie conjointe.
- 063bf447, 05eb695f, 73443919, aaddae0a — rôles : « voir » (expérient absent du langage : agent), « réconciliation » / « fight between » / « se tuent mutuellement » (réciprocité : agents + élément `autre`, Q plus forte avec agent et patient pour chacun) ; « devant » (73C1222, 73A111, 71C1222) écrit comme relation de la figure vers l'autre figure, non comme rôle.
- 48877fa4 — 94L4114 — « le héros » = Hercule (autre langue « him ») ; « avaient voulu immoler » écrit comme locution `lex:vouloir_immoler` (la tentative n'a pas d'écriture).
- 69719534, 1e32f244 (31E23331, 31E23334) — « causée par » : relation entre un événement et un événement ou un référent ; je suppose que le langage accepte une variable d'événement dans `relation`. Idem 999aa721 (« one_of »).
- f136f47f — 47C2 — « (processus industriel) » : glose marquant un sens, concept déclaré ; je pose la propriété sur un événement sans participants.
- 9b318650 — 71S412 — un événement (« corruption ») comme `theme` d'un autre événement (« condamnant ») : je suppose qu'un rôle peut prendre un événement.
- 26c7a46d — 31AA3332 — un seul parent donné ; la qualification « figure féminine » est rattachée aux porteurs, ce que le parent ne fixe pas.
- 4e45f1f3 — « toutes les personnes haut placées » : L8 ; un seul type pour « personnes haut placées » (« officials »).
- 94I84 : le D2 de « réconciliation » ; pas de `designation_d_episode` (le parent n'est pas une histoire, le libellé n'a pas de renvoi). Pour 83(OVID, Metamorphoses II:531-565) j'ai retenu `designation_d_episode` (parent = recueil d'épisodes).
- f4872298 / a5b6e791 / 274c2f80 — « legendary/historical » lu et/ou (disjonction), non épithètes conjointes ; aucun exclu par une source (seulement le sens de « / »).

## Lacunes du guide (à signaler)
- Aucun exemple de « ~ » suivi d'un tiret ; aucun exemple de rôle pour « devant », « about », « for » ; aucun traitement de la tentative (« avaient voulu »).
- « adjectif postposé à deux noms coordonnés » (activités et relations / événements miraculeux / transaction, opération monétaire) : le 3.11 en fait un point de portée, mais le schéma n'a pas de précision pour l'ambiguïté d'une ellipse ; je l'ai écrit en deux lectures sans construction D13 là où aucune source ne tranche.
- Les unités 73C864 (fr) et 73C864 (en) sont deux unités de la même notation, annotées séparément.
