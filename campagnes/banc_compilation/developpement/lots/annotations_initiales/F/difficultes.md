# Difficultés de l'annotateur F (guide 2.1)

Une ligne par point où le guide ne m'a pas permis de trancher : id de l'unité (notation), puis ce que j'ai fait.

## Départage et fonction d'une coordination (D1)
- 2b8695e9 / 31A262321 (en) et bd616288 / 31A2363 (fr) : « bent and drawn up », « couché sur un flanc, étendu » : deux états coordonnés d'une figure (ou d'une jambe), pas des noms. Fonction prise : `epithetes_coordonnees` (3.12 parle de noms de qualité) ; Φ en deux éléments `propriete`, non en une conjonction, pour marquer séparément la part du parent. Alternative écartée sans source : `autre`.
- 9609632f / 73F26121, 39721c31 / 83(OVID III:165-205), 13bd446c / 73F2911, 8fd83050 / 11H(JOHN)7, d75019c5 / 73F2148 : coordination de groupes verbaux de même sujet : aucune des fonctions listées ne convient ; `autre` avec description. Lue comme conjonction des événements (le « et » ne donne aucune source d'alternative).
- Sur ces mêmes unités : un seul D2 pour toute la phrase (deux verbes, un sujet) plutôt qu'un D2 par verbe (le 2.2 donne « du premier participant au dernier, verbe compris » ; le second verbe ne nomme pas son sujet).
- d072781f / 92L16 et a7057432 / 92L211 : « Bacchus (Dionysus), Liber », « Cybèle, Rhéa Cybèle, Grande Déesse, Mère des Dieux (Berecyntia) » : une liste de noms d'une même figure. La règle de départage (3.2) ne couvre pas les noms propres et, appliquée telle quelle, donnerait `enumeration` ; j'ai pris `synonymes` (sens du 3.2 : plusieurs noms d'une même chose ; sœurs et parent à un seul sujet). « Grande Déesse », « Mère des Dieux » : surnoms (5.3), sans clé ni élément ; pas de D4 sur « Mère des Dieux ».
- 16cf738b / 42AA511 : « learning to walk, the first steps » : deux termes qui se glosent ; la règle donne `enumeration` (aucune source de synonymie). Φ identique.
- e26fa5fe / 11Q7441, 12H13(VAMANA)11 : « ou » (liste « offices nocturnes, vigiles ou matines », « god or goddess ») : `alternative_explicite` choisi (le « ou » du libellé) alors que la règle 3 du départage dit « synonymes » quand le libellé relie par « ou » ; Φ identique.
- 31b99c28 / 12F2123(SUOVETAURILIA) : « a boar, a ram and a bull » : énumération ou coprésence, aucune source ne tranche (comme 11Q73213) : deux lectures. Les articles répétés n'excluent pas l'union ; le fait que « Taurobolia » (un taureau) ait sa propre notation est un indice de coprésence, non une exclusion.
- 92L71 : « centaures (en général) » : lecture générale (4.5) et lecture résiduelle suggérée par la sœur 92L72 « centaures qui peuvent être identifiés » : aucune source n'exclut la générale ; deux lectures, `precisions_en_alternative`.
- 28dfa2c2 / 33C9 : « 'Frau Minne' et autres allégories » : le 3.1 demande énumération + ellipse ; « autres » n'est pas lu comme D11 (il ne s'oppose pas aux sœurs). Un nom propre ne peut s'ajouter en type au référent de la catégorie : j'ai dû employer `meme` dans une disjonction (déconseillé par 5.13).

## Portées et rattachements non réglés
- 15137589 / 11HH(JUSTINA & CYPRIAN)81 et c464c93d / 11HH(JUSTA & RUFINA)84 : « of Nicomedia », « de Séville » portent sur les deux saints ou sur le dernier : aucune source (même forme dans l'autre langue) : deux lectures. Le « female saint » / « la sainte » du gabarit reprend X (4.9), mais la notation nomme deux saints : j'ai pris Justina seule (en 11HH...81, le seul nom féminin par sa forme : hypothèse) ; les deux sœurs en 11HH...84 (deux noms féminins).
- 12H13(VAMANA)11 : portée de « non-Christian » sur « god or goddess » : tranchée par l'autre langue (« une divinité non-chrétienne »).
- 3e88ceea / 71I232 : « ordonne d'abattre Joab » ressemble au discours rapporté (5.6) ; le parent « Salomon et Joab » montre Joab figuré : écrit comme événements (ordonner, abattre) avec l'événement d'abattre en `theme` de l'ordre ; non prévu par le guide.
- f8571981 / 94I421 : « sur les conseils de Minerve » : nom d'action et un participant ; la relation `lex:sur` entre deux événements n'est pas prévue ; « quitter Sparte » : Sparte en `patient`.
- 98B(POMPEY)9, 98B(JASON)1, 98B(AQUILIUS)4 : le générique du gabarit est une différence quand une sœur ne le reprend pas (le guide ne dit pas comment marquer ce cas).

## Déclencheurs : lecture littérale ou non
- 13bd446c / 73F2911 (« en mission », « en Inde »), 141abca0 / 25KK18, 69f27e80 / 25KK13, 25082dfd / 48CC7523 (« en plein air ») : « en » listé en D5 par le guide ; ici c'est un lieu ou un but, X n'est pas une apparence : pas de D5 (cadre de lieu sans verbe, 2.1).
- 9fb3bfed / 92N63 : « prenant la forme d' » n'est pas dans la liste du D5 ; rattaché à `role_apparence` (`autre_entite`, car Y pluriel).
- 7f077dd1 / 73G3261 (troupe de cavaliers), 080c0b53 / 73G325 (« the fifth of the seven angels »), 974bec6f / 11H(BENEDICT) (ordre des Bénédictins), 422f0595 / 11H(VINCENT DE PAUL) (Congregation of Mission Priests) : « of / de » suivi d'une figure après un nom qui n'est pas un nom d'action : D4 à la lettre, bien que ce soit un collectif, un partitif ou un nom d'ordre. Relevés, non distincts de la possession dans Φ (relation `lex:of` / `lex:de` ; pas de `distincts` pour le partitif).
- 09cdde0a / 94L5122 : « Hercules' fight » : le « 's » est dans la liste du D4, mais sur un nom d'action je l'ai lu comme agent (5.6, par analogie avec « of »), sans D4.
- 12H13(VAMANA)11 : « 5th incarnation of Vishnu » traité comme D4 (nom relationnel), non comme nom d'action.
- 12b8e4bf / 11H(CHRISTOPHER)2, a5a40281 / 98B(TULLUS HOSTILIUS)1, 725bc7f2 / 98B(JASON)1 : « early life of X » : « life » = mot de rubrique (« vie » est dans la liste) donc `theme` et pas de D4. Pour une liste mixte (« early life, infancy, upbringing ») le guide ne dit pas si c'est une rubrique ou des événements.
- 685d0db9 / 71E127 : « come to war against » : relation `lex:against`, faute de rôle d'adversaire.

## Φ : écriture
- 2f3282c9 / 23G2, 7f077dd1 / 73G3261, 080c0b53 / 73G325 (aussi 23G2 : « two seasons ») : numéraux lus comme `epithete_d_un_ensemble` d'après les enfants ou le parent (un seul semestre, un seul ange suffisent) ; donc pas d'élément `nombre`, et dans 23G2 tout est non distinctif. Point discutable.
- 141abca0 / 25KK18, 69f27e80 / 25KK13 : « paysage idéal » écrit comme un genre composé `lex:paysage_idéal` avec `sujet_oeuvre` ; non réglé par le guide.
- 2b8695e9 / 31A262321 : le sujet de « standing » n'est dit ni dans le libellé ni dans le parent : pas de référent inventé ; événement `lex:stand` avec la jambe en rôle `lieu`.
- 9bfa3014 / 31G361 : l'âme tenue pour une figure (le parent la fait « aller ») : D2.
- 53acb21d / 45B621 : « gay company » : les mots-clés (« merry company ») suggèrent un sens marqué, le libellé ne le marque pas : `lex:` ouvert.
- fcef9c32 / 42B122 : « (mother-love) » : glose qui reprend le parent ; écrite comme un référent `concept` sans relation.
- b2c0a054 / 44G5111 : « murder » sous « murderer » : élément non distinctif (le parent implique l'acte) ; le guide ne dit pas comment marquer un acte quand le parent est la personne.
- bfe56341 / 11HH(LUCY)34 : « vision(s), mystic marriage of female saint » : rôle `patient` (elle subit) ; `agent` possible.
- 7a665b9a / 98B(AQUILIUS, M'.)4 : la clé de la notation « AQUILIUS, M'. » contient une virgule, refusée par le schéma (`cle_nom`) : seule la clé du libellé est écrite.
- 1412059f / 57AA61 : « Dishonesty, Falsety » : sorte `individu` par défaut, personnification possible mais non dite. bace1f9b / 92N4 : « Ker(es) » : sorte `entite` (forme plurielle) : choix non réglé.
- c130082c / 71W64(Job 40:15-24) : la citation « 'Behold Behemoth' » écrite comme contenu (concept) ; le mot-clé « Behemoth » suggère une figure, non écrite.
- 7fdb0d3e / 45L4 : « destruction de ville » : mot-clé entier, mais décomposé en événement + patient (« conquise » qualifie la ville).
- 61e1918e / 95B(HERO & LEANDER)3, c52968b2 / ...7, 9f0a500b / ...79 : le libellé fr du parent (« Ino ») est incohérent avec le libellé en (« Hero and Leander ») ; j'ai suivi l'en pour `designation_d_episode`. Léandre : clés LEANDER (notation) puis LEANDRE.
- 78a656ec / 61BB11 : « représentation d'un personnage historique anonyme » : D7 relevé (aucune source contraire, le parent a le même libellé) ; confiance moyenne. Les deux parents (lettres doublées) donnent tout : aucune différence.
- 04e9d076 / 42D1421 : « a portrait of the bridegroom » : « portrait » est un objet présenté (source : le libellé), non un D7 ; pas de D2 (le fiancé n'est lié que par « of »), D4 relevé.
- 0398a6db / 11HH(PETRONILLA)13 : rien de bloquant, « comme fondatrice d'un ordre » en D5 `meme_figure`.
