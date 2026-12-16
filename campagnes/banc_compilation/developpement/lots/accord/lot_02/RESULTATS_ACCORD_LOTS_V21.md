# Accord entre annotateurs G et H, lot 02 du banc de compilation, guide v2.1 (PROTOCOLE_BANC.md, § 5)

Mesure seule : aucune adjudication, aucune fiche modifiée. 100 unités (unite.id), mêmes unités pour les deux annotateurs. Script : `scripts/accord_lots_v21.py` (importe `accord_pilote_v2.py` et `accord_pilote.py` sans modification), graine 1412, 2000 tirages bootstrap sur les unités. Aucune exclusion par défaut. La clé `cle_lots.tsv` ne sert qu'aux tableaux par strate, quota et langue. Empreintes des entrées : `resultats_accord_lots_v21.json`.

**Chiffres.** κ de la fonction, avec D8 : 0,907 [0,848 ; 0,959] ; sans D8 : 0,902 [0,840 ; 0,954] (seuil du protocole : κ ≥ 0,70 ; les chiffres sont rapportés tels quels, sans conclusion).

## Seuil du protocole (κ ≥ 0,70 sur la fonction), avec et sans D8 (E5)

| κ de la fonction (ensembles égaux) | éléments | accord brut | κ | IC 95 % (unités) | seuil atteint (estimation) | borne basse ≥ seuil |
|---|---|---|---|---|---|---|
| avec D8 | 130 | 91,5 % | 0,907 | [0,848 ; 0,959] | oui | oui |
| sans D8 | 112 | 91,1 % | 0,902 | [0,840 ; 0,954] | oui | oui |

## 1. Fonction

Alignement par la paire (déclencheur, étendue) (E8) ; une construction sans correspondante compte comme désaccord contre « absente ».

|  | G | H |
|---|---|---|
| constructions | 128 | 123 |
| appariées | 121 | 121 |
| non appariées | 7 | 2 |

Parmi les 121 appariées, 114 ont des étendues identiques à la casse près.

| D8 | variante | éléments | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|---|
| avec D8 | ensembles égaux | 130 | 91,5 % | 0,907 | [0,848 ; 0,959] |
| avec D8 | recouvrement non vide | 130 | 91,5 % | 0,907 | [0,848 ; 0,959] |
| sans D8 | ensembles égaux | 112 | 91,1 % | 0,902 | [0,840 ; 0,954] |
| sans D8 | recouvrement non vide | 112 | 91,1 % | 0,902 | [0,840 ; 0,954] |

Par déclencheur (déclencheur lu sur la fonction) :

| déclencheur | constructions (éléments) | appariées | non appariées G | non appariées H | accords de fonction |
|---|---|---|---|---|---|
| D1 | 36 | 35 | 1 | 0 | 33 |
| D2 | 16 | 14 | 2 | 0 | 14 |
| D3 | 4 | 4 | 0 | 0 | 4 |
| D4 | 14 | 12 | 2 | 0 | 12 |
| D5 | 4 | 4 | 0 | 0 | 4 |
| D6 | 7 | 7 | 0 | 0 | 7 |
| D7 | 3 | 3 | 0 | 0 | 3 |
| D8 | 18 | 17 | 0 | 1 | 17 |
| D9 | 17 | 16 | 0 | 1 | 16 |
| D10 | 2 | 2 | 0 | 0 | 2 |
| D11 | 1 | 1 | 0 | 0 | 1 |
| D12 | 5 | 5 | 0 | 0 | 5 |
| D13 | 3 | 1 | 2 | 0 | 1 |

Matrice de confusion de la fonction, avec D8 (lignes G, colonnes H) ; `+` joint les fonctions d'un `choix` :

| G \ H | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 absente |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  | 1 |  |
| 2 autre |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 3 coordination_entites |  | 1 | 8 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 4 deux_points_aspects |  |  |  | 16 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 5 ellipse | 2 |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| 6 enumeration |  |  |  |  |  | 12 |  |  |  |  |  |  |  |  |  |  |  |  |
| 7 epithetes_coordonnees | 1 |  |  |  |  |  | 10 |  |  |  |  |  |  |  |  |  |  |  |
| 8 exclusion |  |  |  |  |  |  |  | 2 |  |  |  |  |  |  |  |  |  |  |
| 9 genre |  |  |  |  |  |  |  |  | 3 |  |  |  |  |  |  |  |  |  |
| 10 numeral |  |  |  |  |  |  |  |  |  | 5 |  |  |  |  |  |  |  |  |
| 11 possession_parente | 2 |  |  |  |  |  |  |  |  |  | 12 |  |  |  |  |  |  |  |
| 12 reference_texte |  |  |  |  |  |  |  |  |  |  |  | 7 |  |  |  |  |  |  |
| 13 relation_personnage_objet |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |  |  |  |
| 14 relation_personnages | 2 |  |  |  |  |  |  |  |  |  |  |  |  | 14 |  |  |  |  |
| 15 residuel |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 1 |  |  |  |
| 16 role_apparence |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 4 |  |  |
| 17 subdivision |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | 17 |  |
| 18 variante_alternative |  |  |  |  |  | 1 |  |  |  |  |  |  |  |  |  |  |  | 3 |

Sensibilité à l'alignement (κ ensembles égaux, sans IC) :

| alignement | appariées | non app. G | non app. H | κ avec D8 | κ sans D8 |
|---|---|---|---|---|---|
| principal_declencheur_etendue | 121 | 7 | 2 | 0,907 | 0,902 |
| sans_mots_vides | 121 | 7 | 2 | 0,907 | 0,902 |
| seuil_jaccard_0.5 | 121 | 7 | 2 | 0,907 | 0,902 |
| etendue_seule_(alignement_v1) | 122 | 6 | 1 | 0,898 | 0,891 |

Précisions (paires de même fonction dont un côté porte une précision) : 67 paires, accord brut 98,5 %, κ 0,983.

## 2. Représentabilité (trois classes)

| variante | unités | accord brut | κ | IC 95 % (unités) |
|---|---|---|---|---|
| classe de la première lecture | 100 | 99,0 % | 0,968 | [0,888 ; 1,000] |
| multiensemble des classes égal | 100 | 97,0 % | 0,920 | [0,819 ; 1,000] |

| A \ B | non_representable | representable_equivalente | representable_seulement_plus_forte |
|---|---|---|---|
| non_representable | 15 | 1 |  |
| representable_equivalente |  | 81 |  |
| representable_seulement_plus_forte |  |  | 3 |

## 3. Ambiguïté (aucune / intrinsèque)

κ = 0,740 ; accord brut = 98,0 % (100 unités). Matrice (lignes G, colonnes H) :

| A \ B | aucune | intrinseque |
|---|---|---|
| aucune | 95 |  |
| intrinseque | 2 | 3 |

Unités en désaccord : `71C3183|fr` (G intrinseque, 2 lect. ; H aucune, 1 lect.); `71E222|fr` (G intrinseque, 2 lect. ; H aucune, 1 lect.).

## 4. Lecture Φ (indicateur : identité des formes normales, pas inclusion mutuelle)

Comme la v1 (renommage canonique des identifiants/variables par empreintes itérées de type Weisfeiler-Lehman, atomes triés, mots/herite/id ignorés, Φ d'une unité = liste triée des formes normales de toutes ses lectures), plus E7 : (1) un élément `type` (porte_sur, type) est converti en type du référent visé, le type d'un référent étant l'ensemble trié de son type propre et de ceux de ces éléments ; (2) `nom` : une clé, ou une liste de clés = la première clé et l'ensemble trié de ses alias (variante 'ensemble' : l'ensemble trié de toutes les clés). Limite : le raffinement n'est pas un test complet d'isomorphisme de graphes ; types en conjonction non développés en atomes séparés.

| variante | unités identiques | part | non comparables (formes différentes) | part parmi comparables |
|---|---|---|---|---|
| sans marque (principal) | 65 / 100 | 65,0 % | 0 | 65,0 % |
| avec marque difference/non_distinctif | 57 / 100 | 57,0 % | 0 | 57,0 % |
| nom : ensemble trié de toutes les clés | 65 / 100 | 65,0 % | 0 | 65,0 % |
| témoin : sans conversion E7 (normalisation v1) | 65 / 100 | 65,0 % |  | n.d. |

## 5. Confiance (lignes G, colonnes H)

| A \ B | haute | moyenne | basse |
|---|---|---|---|
| haute | 25 | 4 |  |
| moyenne | 4 | 53 | 3 |
| basse |  | 6 | 5 |

Accord brut 83,0 % ; κ 0,679 ; G plus confiant : 7 ; H plus confiant : 10.

## 6. Ventilation par strate de tirage (accord brut ; pas de κ par strate)

| strate | unités | fonction (constructions) | fonction (unités sans désaccord) | représentabilité | ambiguïté | Φ identique | confiance | désaccords f/r/a |
|---|---|---|---|---|---|---|---|---|
| S0 | 6 | 4/4 | 6/6 | 6/6 | 5/6 | 3/6 | 4/6 | 2 |
| S1 | 8 | 11/13 | 7/8 | 7/8 | 8/8 | 6/8 | 4/8 | 3 |
| S2 | 5 | 6/8 | 3/5 | 5/5 | 5/5 | 4/5 | 4/5 | 2 |
| S3 | 5 | 8/10 | 4/5 | 5/5 | 5/5 | 4/5 | 5/5 | 2 |
| S4 | 4 | 9/9 | 4/4 | 4/4 | 4/4 | 2/4 | 4/4 | 0 |
| S5 | 5 | 10/11 | 4/5 | 5/5 | 4/5 | 1/5 | 5/5 | 3 |
| S6 | 5 | 9/9 | 5/5 | 5/5 | 5/5 | 4/5 | 4/5 | 0 |
| S7 | 8 | 5/7 | 6/8 | 8/8 | 8/8 | 4/8 | 6/8 | 2 |
| S8 | 1 | 3/3 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S9 | 2 | 5/5 | 2/2 | 2/2 | 2/2 | 1/2 | 2/2 | 0 |
| S10 | 4 | 7/8 | 3/4 | 4/4 | 4/4 | 3/4 | 2/4 | 1 |
| S11 | 1 | 3/4 | 0/1 | 1/1 | 1/1 | 0/1 | 1/1 | 1 |
| S12 | 4 | 5/5 | 4/4 | 4/4 | 4/4 | 4/4 | 4/4 | 0 |
| S13 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 2/2 | 2/2 | 0 |
| S14 | 10 | 13/13 | 10/10 | 10/10 | 10/10 | 2/10 | 9/10 | 0 |
| S15 | 1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S16 | 2 | 3/3 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S17 | 7 | 1/1 | 7/7 | 7/7 | 7/7 | 7/7 | 7/7 | 0 |
| S18 | 7 | 2/2 | 7/7 | 7/7 | 7/7 | 6/7 | 6/7 | 0 |
| S19 | 2 | 2/2 | 2/2 | 2/2 | 2/2 | 1/2 | 1/2 | 0 |
| S21 | 7 | 4/4 | 7/7 | 7/7 | 7/7 | 7/7 | 6/7 | 0 |
| S22 | 1 | 0/0 | 1/1 | 1/1 | 1/1 | 1/1 | 1/1 | 0 |
| S23 | 3 | 5/5 | 3/3 | 3/3 | 3/3 | 0/3 | 3/3 | 0 |

Désaccords (total 16) par strate : S1 (3), S5 (3), S0 (2), S2 (2), S3 (2), S7 (2), S10 (1), S11 (1).

## 7. Liste des désaccords (fonction, précision, représentabilité, ambiguïté)

Extraits des commentaires (140 signes au plus). `D8` : désaccord sur une construction D8.

### `11H(GERVASE & PROTASE)36|en` (strate S3)

Commentaire G : Clé de notation « GERVASE & PROTASE » : le « & » est refusé par le schéma ; deux référents, clés GERVASE et PROTASE. Le générique « male sai…

Commentaire H : D8 et D1 (« & », coprésence). Doutes : la clé de la notation « GERVASE & PROTASE » (avec « & ») est refusée par le schéma : deux référents,…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D2) | c3 [relation_personnages] « devotion of St. Gervase & Protase » | absente |
| fonction (construction sans correspondante chez H ; D2) | c4 [relation_personnages] « penitence of male saint » | absente |

### `11H(JOSEPH)|en` (strate S2)

Commentaire G : Trois termes coordonnés par des virgules, dont le nom propre au milieu : D1 en épithètes (3.12), avec deux D4 (noms de parenté + figure). Le…

Commentaire H : Deux D4 (noms de parenté + figure). Pas de D1 : les virgules séparent des appositions autour du nom, non des termes coordonnés (2.1). Le pos…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D1) | c1 [epithetes_coordonnees] « the foster-father of Christ, Joseph of Nazareth, husband of… » | absente |

### `11H(SIMEON)4|fr` (strate S1)

Commentaire G : D9 (aspect), D1 (énumération) et D13 (tête seule : « activités » sans son adjectif). « ~ saint » : le générique X (4.9), donc le saint est l…

Commentaire H : D8, D9 (« ~ » : theme, sujets = terme de gauche, règle 4.3 appliquée mécaniquement), D1 (énumération). « saint » reprend X (4.9) : type de p…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D13) | c3 [ellipse] « activités » | absente |
| fonction (construction sans correspondante chez G ; D8) [D8] | absente | c1 [subdivision] « Siméon Christophore (le Juste, le Vieillard); attribut possi… » |

### `11HH(CECILIA)0|fr` (strate S1)

Commentaire G : D8 et D1 (épithètes). « groupe de saintes » : le guide ne dit pas si « groupe » est un mot de rubrique ; je l'écris en theme (L1), « saintes…

Commentaire H : D8 et D1 d'épithètes (3.12). « groupe de saintes » : le générique reprend X (4.9), donc un seul référent pour la sainte ; le groupe est un s…

| dimension | valeur G | valeur H |
|---|---|---|
| representabilite (1re lecture) | non_representable | representable_equivalente |

### `11I62(JESUS SIRACH)5|fr` (strate S11)

Commentaire G : D8, deux D10 (la parenthèse, répétée), D1 (« / » : alternative). « adjonctions … à la vie de personnages … » : mots de rubrique (4.9), theme…

Commentaire H : Deux D10 (mêmes mots, étendues distinguées par le groupe nominal modifié), D8, D1 (« / » énumératif). « adjonctions … à la vie » : mots de r…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (D1) | c3 [variante_alternative] « légendaires/historiques » | c3 [enumeration] « légendaires/historiques » |

### `11Q611|en` (strate S2)

Commentaire G : Deux D1 : la virgule (énumération par le départage de 3.2 : aucune source ne montre des synonymes) et « or » (alternative explicite). Ellips…

Commentaire H : Deux D1 imbriqués : la virgule (terme, définition), le « or ». Union à trois types, « votive » étant distribué sur l'objet (le français le m…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D13) | c3 [ellipse] « object » | absente |

### `71C3146|fr` (strate S3)

Commentaire G : D1 (deux figures nommées, le parent est un épisode : designation_d_episode, même Φ que copresence) et D2 (nom d'action, deux participants).…

Commentaire H : D2 (nom d'action, deux figures) et D1 en coprésence. Réciprocité du mariage notée en élément autre (L5), comme « X and Y embracing » : c'est…

| dimension | valeur G | valeur H |
|---|---|---|
| precision (coordination_entites) | coordination_entites=designation_d_episode | coordination_entites=copresence |

### `71C3183|fr` (strate S5)

Commentaire G : Beaucoup de déclencheurs : D1 (deux), D2 (deux), D4 (quatre). Seule la portée de « pendant que » fait deux lectures : aucune source ne dit s…

Commentaire H : Huit déclencheurs. Doutes : le point-virgule entre propositions comme D1 (fonction « autre ») ; « pendant que » écrit en relation entre évén…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (D1) | c2 [coordination_entites] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » | c6 [autre] « Jacob et ses femmes préparent le départ; Rachel vole les ido… » |
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71E222|fr` (strate S0)

Commentaire G : Aucun déclencheur : une seule figure (Dieu), le feu et les offrandes sont des choses : pas de D2. Le rattachement de « sur l'autel » (aux of…

Commentaire H : Aucun déclencheur : une seule figure (Dieu) ; le feu et les offrandes sont des choses. Doute de rattachement : « sur l'autel » peut se rappo…

| dimension | valeur G | valeur H |
|---|---|---|
| representabilite (multiensemble seulement) | representable_equivalente\|representable_equivalente | representable_equivalente |
| ambiguite | intrinseque | aucune |

### `71G|en` (strate S7)

Commentaire G : « of » + figure après « story » : D4 par la lettre du guide, Φ à la possession. Mais « story » est un mot de rubrique (4.9) et une lecture t…

Commentaire H : Doute de gabarit : « story of » n'est pas entre parenthèses ici, mais joue le rôle du préfixe « (story of) » (4.9), commun à « story of Davi…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D4) | c1 [possession_parente] « story of Saul » | absente |

### `71Q|fr` (strate S7)

Commentaire G : Même doute que pour 71G : « histoire d'Esther » déclenche D4 par la lettre du guide (« de » + figure, tête non action), Φ à la possession ;…

Commentaire H : Même doute que pour 71G : « histoire d' » est sans parenthèses ici mais joue le rôle du préfixe « (histoire de) » (4.9) ; je n'ai relevé ni…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez H ; D4) | c1 [possession_parente] « histoire d'Esther » | absente |

### `73C7423|fr` (strate S10)

Commentaire G : Discours rapporté : l'événement de parole, son agent, le contenu en concept de rôle theme ; ni son événement ni ses participants (5.6). Les…

Commentaire H : D9 : le « : » de discours rapporté ne tient dans aucune des trois valeurs ; j'ai pris contexte_restrictif (le contexte « partage d'héritage…

| dimension | valeur G | valeur H |
|---|---|---|
| fonction (construction sans correspondante chez G ; D9) | absente | c1 [deux_points_aspects] « Jésus-Christ, à propos d'un partage d'héritage, dit : '... g… » |

### Φ non identique (forme normale v2, sans marque)

| unité | strate | G | H | formes différentes |
|---|---|---|---|---|
| 11H(ALOYSIUS GONZAGA)33\|fr | S19 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11H(BONIFACE)\|en | S5 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(BONIFACE)\|fr | S5 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(FIDELIS)\|fr | S7 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 11H(JOSEPH)\|en | S2 | schema_controle ; 1 lecture(s) ; 10 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 11H(LAMBERT)\|fr | S4 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11H(SIMEON)4\|fr | S1 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 11H(WILLIBRORD)\|fr | S7 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |
| 11HH(CECILIA)0\|fr | S1 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 11I62(JESUS SIRACH)5\|fr | S11 | schema_controle ; 1 lecture(s) ; 13 éléments/atomes | schema_controle ; 1 lecture(s) ; 16 éléments/atomes | non |
| 25F29(KANGAROO)\|en | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 25F711(BUTTERFLY)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25F72(SQUID)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25FF24(WINGED HORSE)\|en | S14 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 25G21(GOURD)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G21(ORANGE)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 25G31(BUCKTHORN)\|en | S14 | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | schema_controle ; 1 lecture(s) ; 2 éléments/atomes | non |
| 31A22232\|en | S18 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 42A23\|fr | S9 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | non |
| 43C716\|en | S5 | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 47I15(SCYTHE)\|fr | S14 | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | schema_controle ; 1 lecture(s) ; 3 éléments/atomes | non |
| 48C3535\|en | S23 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | non |
| 71C3146\|fr | S3 | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71C3183\|fr | S5 | schema_controle ; 2 lecture(s) ; 26+27 éléments/atomes | schema_controle ; 1 lecture(s) ; 27 éléments/atomes | non |
| 71E1134\|en | S6 | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | schema_controle ; 1 lecture(s) ; 7 éléments/atomes | non |
| 71E222\|fr | S0 | schema_controle ; 2 lecture(s) ; 11+11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71F21882\|en | S0 | schema_controle ; 1 lecture(s) ; 12 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 71F271\|en | S4 | schema_controle ; 2 lecture(s) ; 18+15 éléments/atomes | schema_controle ; 2 lecture(s) ; 16+13 éléments/atomes | non |
| 71G\|en | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71Q\|fr | S7 | schema_controle ; 1 lecture(s) ; 4 éléments/atomes | schema_controle ; 1 lecture(s) ; 1 éléments/atomes | non |
| 71W64(Job 41)\|fr | S23 | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | schema_controle ; 1 lecture(s) ; 8 éléments/atomes | non |
| 71Z18\|en | S10 | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | schema_controle ; 1 lecture(s) ; 11 éléments/atomes | non |
| 73D82(REED)\|en | S23 | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | schema_controle ; 1 lecture(s) ; 5 éléments/atomes | non |
| 73F25214\|en | S16 | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | schema_controle ; 2 lecture(s) ; 10+9 éléments/atomes | non |
| 83(OVID, Metamorphoses III:253-272)\|en | S0 | schema_controle ; 1 lecture(s) ; 9 éléments/atomes | schema_controle ; 1 lecture(s) ; 6 éléments/atomes | non |


## 8. Confusions de fonction les plus fréquentes (paires non ordonnées ; `absente` : aucune construction correspondante chez l'autre annotateur)

avec D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne G -> colonne H) |
|---|---|---|
| absente / ellipse | 2 | ellipse -> absente : 2 |
| absente / possession_parente | 2 | possession_parente -> absente : 2 |
| absente / relation_personnages | 2 | relation_personnages -> absente : 2 |
| absente / deux_points_aspects | 1 | absente -> deux_points_aspects : 1 |
| absente / epithetes_coordonnees | 1 | epithetes_coordonnees -> absente : 1 |
| absente / subdivision | 1 | absente -> subdivision : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

avec D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne G -> colonne H) |
|---|---|---|
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

sans D8, toutes les paires (10 premières) :

| fonctions confondues | n | détail (ligne G -> colonne H) |
|---|---|---|
| absente / ellipse | 2 | ellipse -> absente : 2 |
| absente / possession_parente | 2 | possession_parente -> absente : 2 |
| absente / relation_personnages | 2 | relation_personnages -> absente : 2 |
| absente / deux_points_aspects | 1 | absente -> deux_points_aspects : 1 |
| absente / epithetes_coordonnees | 1 | epithetes_coordonnees -> absente : 1 |
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

sans D8, paires appariées seulement (10 premières) :

| fonctions confondues | n | détail (ligne G -> colonne H) |
|---|---|---|
| autre / coordination_entites | 1 | coordination_entites -> autre : 1 |
| enumeration / variante_alternative | 1 | variante_alternative -> enumeration : 1 |

## 9. Écart de clé dû au schéma (ERRATA E-3), compté à part

Unité concernée : la clé de sa notation contient « , » ou « & » et n'a pas d'autre caractère refusé par `cle_nom` (ERRATA E-3). Normalisation « modulo la clé » : dans les `nom` de Φ des deux annotateurs, retrait des clés dérivées de la clé de la notation (ses parties séparées par « , » ou « & », et la clé jointe sans cette ponctuation) ; un `nom` vide est supprimé ; rien d'autre n'est changé. Écart de clé dû au schéma : Φ non identique en brut, identique après cette normalisation.

| Φ identique | sans normalisation E-3 (mesure principale) | avec normalisation E-3 | sur |
|---|---|---|---|
| sans marque | 65 | 65 | 100 |
| avec marque | 57 | 57 | 100 |

Unités concernées par la clé de notation : 2. Écart de clé dû au schéma (E-3) : 0 unité(s). Les autres mesures (fonction, représentabilité, ambiguïté) ne lisent pas les `nom` : elles ne changent pas.

Écarts de clé dus au schéma (Φ non identique en brut, identique après normalisation) :

Aucun.

Unités concernées sans écart de clé (Φ déjà identique en brut) :

| unité | clé de notation | Φ identique (brut) | Φ identique (après E-3) | nom écrits dans Φ, par lecture | clés retirées, par lecture |
|---|---|---|---|---|---|
| 11H(GERVASE & PROTASE)36\|en | GERVASE & PROTASE | oui | oui | G : [[["GERVASE"], ["PROTASE"]]] ; H : [[["GERVASE"], ["PROTASE"]]] | G : [["GERVASE", "PROTASE"]] ; H : [["GERVASE", "PROTASE"]] |
| 98B(AQUILIUS, M'.)1\|en | AQUILIUS, M'. | oui | oui | G : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] ; H : [[["AQUILIUS M'.", "MANIUS AQUILIUS"]]] | G : [["AQUILIUS M'."]] ; H : [["AQUILIUS M'."]] |

Unités concernées dont Φ reste non identique après normalisation (l'écart ne tient pas seulement à la clé de notation) :

Aucune.

## 10. Par quota (strate / F11) (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| quota | unités | constr. G / H | appariées | non app. G / H | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| F11 | 5 | 6 / 5 | 5 | 1 / 0 | 0,793 | [0,630 ; 1,000] | 0,793 | [0,630 ; 1,000] | 1,000 | n.d. | 3 / 5 | 3 / 5 |
| strate | 95 | 122 / 118 | 116 | 6 / 2 | 0,912 | [0,852 ; 0,963] | 0,906 | [0,841 ; 0,961] | 0,966 | 0,740 | 62 / 95 | 62 / 95 |

Accord brut de la fonction, avec D8 : F11 : 83,3 % ; strate : 91,9 %.

## 11. Par langue (κ avec IC bootstrap sur les unités du groupe ; graine 1412 ; sur un petit groupe l'IC est large ou indéfini)

| langue | unités | constr. G / H | appariées | non app. G / H | κ fonction avec D8 | IC 95 % | κ fonction sans D8 | IC 95 % | κ représentabilité (1re lecture) | κ ambiguïté | Φ identique (sans E-3) | Φ identique (avec E-3) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| en | 50 | 65 / 60 | 60 | 5 / 0 | 0,915 | [0,828 ; 0,982] | 0,903 | [0,804 ; 0,979] | 1,000 | 1,000 | 30 / 50 | 30 / 50 |
| fr | 50 | 63 / 63 | 61 | 2 / 2 | 0,899 | [0,816 ; 0,972] | 0,898 | [0,820 ; 0,969] | 0,936 | 0,485 | 35 / 50 | 35 / 50 |

Accord brut de la fonction, avec D8 : en : 92,3 % ; fr : 90,8 %.

