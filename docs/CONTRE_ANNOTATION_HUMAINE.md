# Contre-annotation humaine stratifiée : protocole, consignes, feuilles et charge (préparation, 15/12)

> **LA CONTRE-ANNOTATION HUMAINE N'EST PAS RÉALISÉE.** Aucun échantillon n'est tiré, aucune feuille n'est remise à un
> humain, aucun humain n'a annoté quoi que ce soit, aucun taux d'erreur n'est mesuré. Ce document prépare la mesure
> décidée par la propriétaire (F-21 (b), 15/12) ; il ne la remplace pas. Tant qu'elle n'est pas faite, la justesse des
> annotations reste **non mesurée** (`docs/BILAN_NOYAU_0_4.md`, D-6) et aucun texte du dépôt ne doit dire le contraire.

**Décision préparée.** F-21 (b) : « contre-annotation humaine stratifiée de 10 à 15 % par campagne, incluant des
éléments sur lesquels les agents étaient d'accord » ; préparer les feuilles, les consignes, le protocole et une
estimation de la charge humaine (`docs/REGISTRE_DECISIONS.md`, F-21). **Liées :** F-18.D6 (b) (15 % d'humains pour le
critère E3) ; F-24 (décision (a) en deux phases (c), 60 `compilee` et 20 non `compilee` par strate × langue ; réserve : qualification
renforcée jusqu'à 300 cas pour les familles destinées aux données d'entraînement ; le « au moins 10 % par strate de
phase 1 » est la **recommandation du bilan** pour F-24, sur le scellé, non la décision) ; F-22 (b) (adjudication à lecture première) ; F-30 (guide
v2.2) ; SEL.Q1 (question ouverte, § 9).

**Sources lues :** `docs/REGISTRE_DECISIONS.md` ; `docs/BILAN_NOYAU_0_4.md` (D-4, D-5, D-6, D-ter, D-10, F-11, F-21,
F-22, F-24, F-30) ; `docs/QUALIFICATION_HUMAINE.md` (protocole du 25/11) ; `docs/ANNOTATION_REFERENCE.md` ;
`docs/ETUDE_SELECTION_CONTEXTUELLE.md` § 4 et § 7. Aucune référence scellée ni le jeu indépendant n'ont été ouverts.

## 0. Résumé

- **Ce qui sera mesuré (rien ne l'est encore) :** le taux d'erreur des **étiquettes finales des agents** (après adjudication) contre une
  référence humaine, avec un intervalle, séparément sur les éléments où les agents s'accordaient et sur ceux où ils se
  désaccordaient, puis ramené à la population de la campagne ; le κ humain–agents ; l'effet de plan.
- **Ce que ça ne mesure pas :** le rappel (les éléments que les agents n'ont pas jugés), la qualité de K, la fidélité de
  la compilation (D-6 distingue cinq mesures ; celle-ci n'en touche qu'une, la justesse des annotations).
- **Charge estimée (hypothèses explicites, § 7) :** pour sept campagnes, 370 éléments à 10 % et 553 à 15 %. Avec un
  humain principal et un second lecteur ciblé : environ 36 h (10 %) et 46 h (15 %) de travail humain, fourchette 29 à
  71 h. Avec deux humains indépendants et une adjudication : environ 56 h et 74 h, fourchette 41 à 126 h.
- **Ce qui manque :** les fichiers des campagnes sont perdus dans l'environnement actuel (constat de conservation,
  D-10). Les effectifs ci-dessous sont ceux du bilan ; les ventilations par strate sont « à recalculer ». Sans
  retrouver ces fichiers, les campagnes passées ne peuvent pas être contre-annotées telles quelles (§ 1.2).
  *(Corrigé le 16/12 : les fichiers ne sont pas perdus. Ils sont retrouvés sous `/home/user/donnees/`, avec leurs
  sommes de contrôle : `docs/CONSERVATION_CAMPAGNES_1412.md` (PR #49). Les campagnes passées peuvent être contre-annotées sur leurs populations d'origine ; les
  effectifs se recalculent sur ces fichiers. Le texte ci-dessus est conservé.)*
- **À décider par la propriétaire (§ 8) :** qui annote, combien d'humains, rémunération, outil, fraction (10 ou 15 %,
  plancher, couverture totale des petites campagnes), forme de la vérification du banc de compilation.

## 1. Périmètre et effectifs

### 1.1 Les campagnes et leurs effectifs (tirés du bilan, rien d'inventé)

| campagne | unité jugée | effectif N | accord complet | adjudiqués | langues | source |
|---|---|---|---|---|---|---|
| P1 | couple (lemme français, synset) : « le mot a-t-il ce sens dans cette catégorie ? » | 915 (11 strates) | 823 | 92 | fr | D-5 |
| P2a | unité (couple, mot anglais w) : « w traduit-il un sens du mot français ? » | 687 | 643 | 44 | fr (mots anglais) | D-5 |
| P2b | unité dont P2a final = oui : « ce synset est-il le sens traduit par w ? » | 613 (sur 701 possibles) | 550 | 63 (« en cours » au bilan) | fr (mots anglais) | D-5 |
| G0 (E3) | sens seul, sans texte, 4 étiquettes (global, représentable, littéral, usuel) | 251 sens | 210 (déduit : 251 − 41) | 41 | fr, en | D-4 |
| précision c5 (codage libre) | couple (texte, code) : « le code convient-il ? » | 200 (100 par langue) | à recalculer | 6 (par langue ou au total : à recalculer) | fr, en | § 2, point 1 du bilan |
| X7.1 (sens témoins) | appui d'une preuve : E1, E2 (puis E3) | à recalculer ; ordre de grandeur **341**, déduit de 53 + 288 appuis cités en D-4 (borne basse : D-4 cite 53 corrects sur 54 pour X7.1, soit au moins 54 + 288 = 342) | à recalculer | 82 | fr, en | § 2 point 1, D-4 |
| banc de compilation, vague 0 | ligne Iconclass (notation, langue) : lecture Φ du libellé | 30 par strate × langue (20 `compilee`, 10 non `compilee`) ; **600** sur les 10 strates de phase 1, plus 30 lignes « voisinage seul » par langue (F-11), soit **660** | à recalculer | à recalculer | fr, en | F-24 |

Notes sur la lecture du tableau.
- **P1, P2a, P2b :** « accord complet » = accord sur la réponse et, pour un « non », sur le motif (823 pour P1 ; 643 pour
  P2a ; 550 pour P2b). Les adjudiqués comprennent les « non » à motifs différents (D-5).
- **c5 :** les strates S1 (appui lexical direct) et S2 (le reste) se déduisent des pourcentages du bilan (17/40 et 2/60
  en français ; 17/40 et 4/60 en anglais). Ce sont des **reconstitutions**, pas des effectifs publiés : à recalculer.
  Les poids de population de S1 et S2 sont absents : à recalculer.
- **G0 :** le bilan annonce « ≈ 600 jugements » à l'ouverture et 251 sens jugés au résultat ; on prend 251 sens
  (chacun porte 4 étiquettes, dépendantes entre elles).
- **X7.1 :** 341 est une borne de travail déduite, non un effectif publié ; elle est un peu basse (≥ 342 d'après les 54
  corrects cités en D-4). Les tableaux gardent 341 : l'écart ne change aucun arrondi décisif. Le nombre d'appuis, de codes (200) et de textes
  est à recalculer.
- **Banc :** la vague 0 compte 23 strates (S1 à S23) ; le tirage de développement est de 20 + 10 par strate × langue
  (soit 23 × 2 × 30 = 1 380 lignes, plus 60 lignes de « voisinage seul », soit 1 440). La phase 1 (S3, S7, S8, S9, S10, S12, S13, S14, S16, S17) donne 600 lignes. Le
  scellé n'est **pas tiré** : on n'y touche pas (F-24 : « ne pas tirer ni ouvrir le jeu scellé avant la fixation
  définitive du protocole »).
- **Population du banc : écart avec F-21 (à soumettre à la propriétaire, CAH.Q12).** F-21 (b) demande 10 à 15 % **par
  campagne**. La campagne de développement compte 1 440 lignes ; ce plan n'en contre-annote que 660 (phase 1 et
  voisinage), soit 66 lignes à 10 % et 99 à 15 %, c'est-à-dire **4,6 % et 6,9 % de la campagne** (66/1 440 ; 99/1 440).
  La restriction à la phase 1 peut se défendre (c'est la phase qui précède le scellé), mais c'est un choix de mise en
  œuvre, non une décision : le banc n'est contre-annoté qu'à 4,6 %, pas à 10 %. Prendre N = 1 440 donnerait 144 et 216
  éléments, soit environ 6 à 9 h de plus pour un lecteur (mode V, central).

### 1.2 Fichiers perdus et conséquences

> **Correction du 16/12.** Le constat ci-dessous est faux : les fichiers de P1, P2a, P2b, X7.1, c5, G0 et du banc de
> compilation (vague 0 et partition de développement) sont retrouvés dans le conteneur de la session d'orchestration,
> avec leurs sommes de contrôle (`docs/CONSERVATION_CAMPAGNES_1412.md` (PR #49), § 1 ; ils n'avaient pas été versés sur la branche de données). Le cas 1
> s'applique donc à toutes ces campagnes ; le cas 2 ne s'applique à aucune. Le texte du 15/12 est conservé.

Les fichiers des campagnes P1, P2a, P2b, X7.1, c5 et du banc de compilation (vague 0) ne sont pas dans
l'environnement (D-10, « constat de conservation »). Ceux de G0 (`critere_iconographique_1412/`) n'y sont pas non plus,
mais G0 ne figure pas dans la liste de D-10 : absent, vérifié le 15/12. Conséquences :

1. Le tirage exige la **liste de population** de chaque campagne (identifiants, étiquettes finales, statut accord ou
   désaccord, strates). Si elle est retrouvée (avec ses sommes de contrôle), on contre-annote la campagne telle quelle.
2. Si elle ne l'est pas, **rejouer la campagne ne rétablit pas la même population** : la contre-annotation porterait sur
   une autre mesure. Dans ce cas, la contre-annotation s'applique à la **prochaine campagne comparable** (la campagne de
   précision du codage libre décrite en VIII du registre ; P3 et G1 sous F-22 (b)), prévue dès sa conception.
3. Aucun effectif de ce document n'est à citer comme mesuré : ce sont des tailles de plan.

### 1.3 Ce qui est hors du total de la charge (§ 7.4)

Banc scellé de phase 1 (non tiré), qualification renforcée de familles (300 cas), G1 (≈ 3 000 jugements), jeu indépendant
de sélection (SEL.Q1, ouverte), M1 (c) (36 décisions d'arbitre, non citée dans le contrat). Les formules du § 7 s'y
appliquent ; leurs effectifs sont donnés à part.

## 2. Protocole de tirage

### 2.1 Principes

1. **Une campagne, un tirage.** Chaque campagne a sa population, sa graine, son échantillon. On ne mélange pas les
   campagnes dans un tirage, parce que leurs étiquettes et leurs consignes diffèrent.
2. **Les accords sont inclus.** Les éléments où les agents s'accordaient avant adjudication sont la majorité (P1 : 823
   sur 915). Seuls eux révèlent un biais partagé (D-6, F-21 : l'option (c), adjudication humaine des seuls désaccords, ne
   mesure pas la justesse sur les accords).
3. **Le tirage est déterministe et reproductible** (§ 2.4) : même population, même graine, même programme, même
   échantillon, octet pour octet.
4. **Le tirage ne dépend ni du moteur, ni de ses sorties.** Les strates sont celles de la campagne (§ 2.2), non des
   résultats d'une mesure du moteur.
5. **L'humain est aveugle** (§ 3.1) à tout ce qui révélerait l'avis des agents ou la classe d'attribution.
6. **Les étiquettes des agents ne sont jamais modifiées.** La référence humaine s'ajoute comme une couche
   (`contre_annotation`) ; les résultats antérieurs, y compris défavorables, restent (règle permanente, F-15, F-30 (b)).

### 2.2 Les strates

Pour chaque campagne, on distingue des strates **dures** (cellules du tirage, avec quota) et des variables
**d'équilibrage** (vérifiées après tirage).

Strates dures, communes :
- **accord / désaccord des agents :** « accord complet » (même réponse et même motif avant adjudication) contre
  « adjudiqué » (réponses différentes, ou deux « non » à motifs différents) ;
- **étiquette finale des agents** (la « classe » au sens de ce protocole) : oui / non / indécidable ; pour le critère E3 :
  la valeur de l'étiquette globale. Elle sert à estimer l'erreur **par classe** (un « oui » faux et un « non » faux n'ont
  pas le même sens) ;
- **langue** (fr, en) quand la campagne couvre les deux.

Variables d'équilibrage (**catégorie** : nom, verbe, adjectif ; **strate d'origine** de la campagne ; **source** pour P1 et
P2 ; **genre du texte** pour c5 ; **strate S1 à S23** et `compilee` / non `compilee` pour le banc) : on les garde dans la
clé de tirage (§ 2.4) et elles ne figurent jamais sur la feuille. La classe d'attribution de P2b (ressource,
transformation, combinaison ; `REGLE_ATTRIBUTION.md`) est aussi une variable d'équilibrage **cachée**.

| campagne | strates dures | équilibrage (clé seulement) |
|---|---|---|
| P1 | accord/désaccord × étiquette finale | 11 strates P1 (à recalculer), source (DBnary seul, WOLF seul, deux), polysémie du pivot, catégorie |
| P2a | accord/désaccord × étiquette finale | couple D ou DW, rang de la traduction, catégorie |
| P2b | accord/désaccord × étiquette finale | classe d'attribution, mécanisme (pivot, casse), catégorie |
| G0 | accord/désaccord × valeur globale × langue | sous-critères, rang de sens |
| c5 | accord/désaccord × S1/S2 × langue × étiquette finale | genre du texte, catégorie du code |
| X7.1 | accord/désaccord × langue × répartition E1/E2/correct | code, texte (grappe), rang de sens |
| banc | accord/désaccord × `compilee`/non × langue × strate | groupe de fratrie (grappe) |

### 2.3 Allocation

**Fraction f.** Chaque campagne reçoit n(f) = ⌈f × N⌉ éléments, avec f = 10 % (cœur) à 15 % (extension). Les tirages sont
**emboîtés** (§ 2.5) : l'échantillon à 10 % est un préfixe de celui à 15 %, ce qui permet de décider de f après coup sans
biais (la décision ne dépend que du budget, jamais des résultats).

**Quota des désaccords.** Les désaccords sont rares (P1 : 10 %) et vraisemblablement plus souvent faux, mais on ne
connaît pas ces taux (c'est ce qu'on mesure). On pose donc une règle simple et déclarée d'avance : **au moins 25 % de
l'échantillon vient des adjudiqués** (arrondi au supérieur), plafonné au nombre d'adjudiqués disponibles. Les 75 % restants
viennent des accords complets. Le poids de population restitue ensuite les proportions réelles (§ 4.2). La règle est
une hypothèse de plan, modifiable **avant** le tirage seulement, jamais d'après un résultat.

Le reste (accords) se répartit entre cellules dures **proportionnellement à leur effectif**, avec au moins 3 éléments par
cellule non vide quand l'effectif le permet. Une cellule de moins de 6 éléments est fusionnée avec sa plus proche (règle
écrite dans le journal).

**Exemple indicatif** (effectifs du § 1.1 ; le script recalcule) :

| campagne | N | n à 10 % (dont adjudiqués) | n à 15 % (dont adjudiqués) | poids d'un accord à 10 % | poids d'un adjudiqué à 10 % |
|---|---|---|---|---|---|
| P1 | 915 | 92 (23) | 138 (35) | 823/69 ≈ 11,9 | 92/23 = 4,0 |
| P2a | 687 | 69 (18) | 104 (26) | 643/51 ≈ 12,6 | 44/18 ≈ 2,4 |
| P2b | 613 | 62 (16) | 92 (23) | 550/46 ≈ 12,0 | 63/16 ≈ 3,9 |
| G0 | 251 | 26 (7) | 38 (10) | 210/19 ≈ 11,1 | 41/7 ≈ 5,9 |
| c5 | 200 | 20 (5) | 30 (6, plafond) | à recalculer | à recalculer |
| X7.1 | ≈ 341 | 35 (9) | 52 (13) | à recalculer | à recalculer |
| banc, phase 1 | 660 | 66 (17) | 99 (25) | à recalculer | à recalculer |
| **total** | **3 667** | **370** | **553** | | |

(Pour P2a à 15 %, ⌈0,15 × 687⌉ = 104.) Les 15 % de c5 sont plafonnés par les 6 adjudiqués connus (par langue ou au
total : à recalculer).

**Cellules très petites.** À 10 %, le banc donne 3 lignes par strate × langue (30 × 10 %). Le bilan recommandait pour F-24 « au moins 10 %
par strate de phase 1 » (sur le scellé ; la décision F-24 retient 60 + 20 par strate × langue et ne reprend pas ce
pourcentage) : 3 lignes par cellule dans la vague 0 et 8 dans le scellé (80 par cellule). On ne peut rien
conclure par cellule : l'inférence se fait sur la phase 1 entière, et la cellule n'est qu'un contrôle de couverture. Le
protocole le dit pour que personne ne lise un intervalle par strate.

### 2.4 Déterminisme : graine, empreinte, clé

1. **Population gelée.** Un fichier canonique par campagne : une ligne `id \t statut(accord|adjudique) \t étiquette
   finale \t strates \t grappe`, trié par `id`, UTF-8 NFC, fins de ligne LF. **Empreinte de population** = SHA-256 de ce
   fichier.
2. **Graine publique.** Une chaîne fixée par l'orchestrateur et écrite au journal **avant** le calcul du tirage et sans
   lien avec un résultat. Un seul tirage par campagne et par version de population ; tout retirage est journalisé avec
   sa raison.
3. **Graine effective** = SHA-256(« contre-annotation-v1 » ‖ campagne ‖ graine publique ‖ empreinte de population).
4. **Clé d'un élément** = SHA-256(graine effective ‖ id de l'élément). Dans chaque cellule dure, les éléments sont
   rangés par clé croissante ; l'échantillon de la cellule est le préfixe de longueur n_h(f).
5. **Clé de tirage** (fichier à part, jamais remis à un annotateur) : pour chaque élément retenu, id d'origine, id de
   feuille opaque, cellule, strates, poids, probabilité d'inclusion, rang de clé.
6. **Contrôle d'équilibrage** après tirage : pour chaque variable d'équilibrage, tableau population / échantillon. Si une
   modalité de plus de 30 éléments dans la population n'a aucun représentant, on ajoute son premier élément par clé
   (« complément de couverture », journalisé, poids recalculé). On n'ajuste rien d'autre.
7. **Pilote hors échantillon.** Après le tirage principal, un pilote de 10 éléments par consigne est tiré dans le
   **complément** par la même méthode (graine « pilote »). Il sert à la prise en main et à la calibration des
   annotateurs ; jamais sur l'échantillon (règle de `QUALIFICATION_HUMAINE.md` § 3).

### 2.5 Emboîtement et grappes

- **Emboîtement 10 % ⊂ 15 %.** Comme l'échantillon d'une cellule est un préfixe du rang de clé, n_h(10 %) ≤ n_h(15 %)
  donne un échantillon emboîté. On remet d'abord le préfixe à 10 % ; l'extension à 15 % est remise en un second lot,
  mêlé et ordonné de nouveau au hasard.
- **Éléments dépendants.** Des éléments partagent : le lemme français (P1, P2), le couple (P2a vers P2b), le synset ou le
  mot (G0), le texte ou le code (c5, X7.1), le groupe de fratrie (banc ; l'affectation « 25 % au développement, 75 % au
  scellé » se fait par groupe). On définit pour chaque campagne une **grappe** (colonne `grappe` de la population).
  Pour limiter l'effet de plan, le tirage est **à deux degrés** quand les grappes sont grandes : les grappes sont rangées
  par clé, et on garde au plus k = 3 éléments par grappe (sous-échantillon par clé). La probabilité d'inclusion exacte
  π_i = (g_h/G_h) × (min(k, m_g)/m_g) est calculée et écrite dans la clé de tirage (g_h grappes retenues sur G_h ; m_g
  taille de la grappe). Poids = 1/π_i.
- **Cohérence du tirage à deux degrés et des cellules (revue de la PR #46, 15/12).** Le texte ci-dessus décrit deux
  plans qui ne coïncident pas : le § 2.4 (4) prend, dans chaque cellule, le préfixe de longueur n_h(f) des **éléments**
  rangés par clé ; le présent § 2.5 range des **grappes** et en garde k éléments au plus. De plus, une grappe (un lemme,
  un texte) peut couvrir plusieurs cellules (accord et désaccord, classes). **Unité primaire retenue pour la mise en
  œuvre : la « grappe ∩ cellule »** : G_h est le nombre de ces unités dans la cellule h, et m_g la taille de la grappe
  restreinte à la cellule. Dans chaque cellule, les unités sont rangées par clé de grappe (SHA-256 de la graine effective,
  de la cellule et de l'id de grappe), on en garde un préfixe g_h(f), et dans chaque unité les k éléments de plus petite
  clé d'élément (ordre intérieur fixe, indépendant de f). **Emboîtement :** g_h(10 %) ≤ g_h(15 %) et l'ordre intérieur
  est le même ; l'échantillon à 10 % est donc inclus dans celui à 15 %. **Point ouvert, non démontré ici :** si g_h(f) est
  choisi pour atteindre l'effectif n_h(f) (arrêt dépendant des tailles m_g), l'effectif réalisé est aléatoire et la
  probabilité π_i = (g_h/G_h) × min(k, m_g)/m_g n'est exacte que si g_h est fixé d'avance ; sinon elle est approchée. À
  établir (calcul ou simulation, contrôlé contre un tirage exact) avant le tirage ; CAH.Q14.
- **Un seul tirage par grappe-élément :** un élément est présent une seule fois dans l'échantillon d'une campagne.

### 2.6 Contrôles mécaniques avant la remise des feuilles

À écrire comme un script de contrôle (hors du dossier de données), avec ses tests :
1. l'empreinte de population recalculée égale celle du journal ;
2. le tirage rejoué donne la même liste ; le préfixe à 10 % est inclus dans celui à 15 % ;
3. les colonnes de chaque feuille sont dans la **liste blanche** de l'annexe A (aucune autre colonne) ;
4. aucune cellule de feuille ne contient une étiquette d'agent, un motif d'agent, une justification d'agent, un code de
   strate, le mot « accord » ou « adjudication », un nom de source (DBnary, WOLF) ni un nom de règle ;
5. les identifiants de feuille sont opaques (aucun lien reconstructible avec l'identifiant d'origine sans la clé) ;
6. l'ordre de présentation est une permutation seedée, indépendante du statut accord/désaccord et de l'étiquette ;
7. la clé de tirage n'est ni dans le dossier remis à l'annotateur, ni référencée par lui ;
8. les sommes de contrôle des feuilles remises sont écrites au journal.

## 3. Annotation par les humains

### 3.1 Aveugle : ce que l'humain ne voit pas

Reprise de `docs/ORGANISATION_AGENTS.md`, § 4, étendue aux humains. L'humain ne voit :
- ni le moteur, ni ses sorties, ni ses statuts, ni ses preuves ;
- **ni l'avis des agents** : réponses initiales, motifs, justifications, adjudications, lectures premières de l'arbitre,
  étiquettes finales ;
- **ni la classe d'attribution** (ressource, transformation, combinaison) ni la strate ni la source de la campagne ;
- ni les résultats de la campagne (taux, κ) ;
- ni le travail de l'autre humain.

Pour c5, le bilan note que S1 était perceptible dans les feuilles des agents (limites, § 2, point 1) : **les feuilles humaines
ne doivent pas reproduire cette fuite** (contrôle 4 du § 2.6). Quand il est impossible de ne pas montrer un élément du
moteur parce qu'il est l'objet jugé (banc de compilation), le § 5.7 en traite.

### 3.2 Dispositifs d'annotation (choix à la propriétaire, § 8)

| dispositif | principe | charge relative |
|---|---|---|
| **A, un humain et un second lecteur ciblé** | H1 annote tout l'échantillon. H2 annote en aveugle (de H1 aussi) deux groupes mêlés : les éléments où H1 ≠ étiquette finale des agents, et 20 % tirés au hasard parmi les autres, pour qu'il ne sache pas lesquels sont contestés. | H1 + environ 32 % de H2 |
| **B, deux humains indépendants** | H1 et H2 annotent tout l'échantillon séparément ; leurs désaccords sont tranchés par discussion (`QUALIFICATION_HUMAINE.md` § 3) ou par un troisième lecteur. Les deux lectures et l'accord avant arbitrage sont gardés. | H1 + H2 + adjudication |
| **C, un seul humain** (minimal) | H1 annote tout ; sa lecture est la référence. Aucune mesure de sa propre fiabilité. À réserver à un premier passage. | H1 |

Quel que soit le dispositif :
- **Test-retest** : 10 % de l'échantillon est présenté deux fois à H1, à au moins 7 jours d'intervalle, parmi d'autres
  éléments. Il estime la stabilité de l'humain (le test-retest de G0 chez les agents était de 100 %, D-6).
- **Règle d'adjudication humaine (A)** : si H2 confirme l'étiquette des agents contre H1, la référence est cette
  étiquette ; si H2 confirme H1, c'est celle de H1 ; si les trois diffèrent (rare à trois classes), l'élément passe
  à un troisième lecteur humain (ou à la propriétaire, § 8) qui juge **d'abord seul** (aveugle total), puis voit les
  avis, et **les deux lectures sont gardées** (F-22 (b)).
- **Cas non couvert, et règle (revue de la PR #46, 15/12).** La règle précédente ne dit rien du cas « H1 = étiquette
  des agents ≠ H2 », qui survient dans les 20 % de contrôles relus par H2. **Règle proposée, à confirmer (CAH.Q13) :**
  l'élément passe à un **troisième lecteur humain, à l'aveugle** (de H1, de H2 et des agents), qui juge d'abord seul puis
  voit les avis, les deux lectures étant gardées (F-22 (b)) ; la référence est sa lecture première. Faute de troisième
  lecteur, la référence reste l'étiquette des agents et l'élément est marqué « non tranché » (jamais attribué à H2
  d'office).
- **Biais du dispositif A, déclaré.** La référence finale dépend de l'étiquette des agents : l'erreur mesurée s'écarte de
  l'erreur réelle, le plus souvent vers le bas (une seule des six valeurs du tableau ci-dessous la dépasse). Calcul exact (étiquettes binaires, erreurs des lecteurs indépendantes, probabilité h d'erreur par humain,
  e = erreur réelle des agents, 20 % de contrôles ; revue de la PR #46, recalculé à l'identique pour la règle du
  troisième lecteur) :

  | e (réel) | h | mesuré, cas non couvert aux agents | mesuré, cas non couvert à H2 | mesuré, cas non couvert à H3 (règle ci-dessus) |
  |---|---|---|---|---|
  | 0,30 | 0,10 | 0,250 | 0,268 | 0,256 |
  | 0,10 | 0,15 | 0,0925 | 0,118 | 0,098 |

  L'erreur mesurée vaut e(1−h)² + (1−e)h², plus la part du cas non couvert. Le troisième lecteur réduit l'écart sans le
  supprimer : dans les deux exemples, la valeur reste en dessous de l'erreur réelle, du côté des agents. **On publie donc aussi l'erreur selon H1 seul** (taux de désaccord H1–agents sur
  tout l'échantillon, avec l'erreur de H1 estimée par le test-retest), à côté de l'erreur selon la référence finale. Le
  dispositif B n'a pas ce biais de dépendance aux agents.
- **Humain contre accord des agents :** un désaccord humain–agents sur un accord complet **n'est pas** une réouverture du
  jugement des agents. Il est consigné comme une erreur mesurée. Si la propriétaire voulait corriger une référence
  d'après lui, F-30 s'applique : (a) et (c), second arbitre, versions précédentes conservées ; (b) pour les seuls cas qui
  touchent la référence de développement.

### 3.3 Référence humaine finale et « ne sait pas »

Chaque humain répond avec les **mêmes étiquettes que les agents** (pour comparer) : `oui`, `non`, `indecidable`, plus, si
« non », un motif de la liste fermée de la campagne. Il dispose en plus d'un drapeau **`ne_sait_pas`**, qui n'est pas une
quatrième étiquette :
- `indecidable` : l'élément est réellement indécidable **au sens de la consigne** (texte ambigu, sens obscur, double
  lecture). C'est une réponse ; elle se compare à celle des agents.
- `ne_sait_pas` : l'**annotateur** manque de moyen de juger (mot inconnu, notation Iconclass incompréhensible, texte
  illisible). L'élément passe à l'autre humain ou à l'arbitre ; s'il reste sans réponse, il sort de l'estimateur
  principal.

Le taux d'éléments `ne_sait_pas` est publié. L'estimateur principal les exclut ; deux **bornes de sensibilité** les
comptent tous comme erreurs, puis tous comme accords.

### 3.4 Journal

Un journal par campagne, ajouté seulement (jamais réécrit), versionné dans le dossier de données :
- empreinte de population, graine publique, graine effective, version du script de tirage (empreinte du fichier),
  effectifs N_h et n_h par cellule, décisions de fusion de cellules, compléments de couverture ;
- version et empreinte de la consigne remise, de l'outil, des feuilles ;
- pour chaque lot : date de remise, de retour, annotateur (**code H1, H2, H3, sans nom**), nombre d'éléments, durée
  consignée ;
- chaque écart au protocole (élément retiré, retirage, correction de feuille) avec sa raison ;
- les mesures calculées et le programme qui les a calculées (empreinte).

### 3.5 Ce qu'on ne fait pas

- On ne corrige pas la consigne d'après les erreurs trouvées (« un κ bas est un résultat », D-5). Les humains reçoivent
  la **consigne gelée** de la campagne, avec ses défauts connus (§ 5). Ils signalent leurs doutes dans `remarque`.
- On ne modifie ni l'échantillon, ni les critères d'analyse, ni les étiquettes des agents d'après les sorties du moteur.
- Un tirage ne se refait pas parce que le résultat déplaît.
- On ne décrit pas cette mesure comme réalisée tant qu'elle ne l'est pas, ni dans un bilan, ni dans un message.

## 4. Ce qui est mesuré

### 4.1 Taux d'erreur des étiquettes finales

- **Erreur** (principale) : l'étiquette finale des agents (après adjudication) diffère de la référence humaine, sur
  `oui / non / indecidable`. Une mesure **secondaire** porte sur le motif quand les deux disent « non ».
- Elle est donnée **séparément** pour (i) les accords complets, (ii) les adjudiqués, (iii) la population entière
  (§ 4.2), et **par classe d'étiquette finale** (précision d'un « oui », d'un « non »).
- **Le chiffre à regarder en premier** est l'erreur sur les accords : c'est le biais partagé que le κ entre agents du même
  modèle ne peut pas voir (D-5, D-6).
- On donne aussi la **matrice de confusion** agents × humain (3 × 3), non pondérée et pondérée.

### 4.2 Repondération à la population

Estimateur par strates : p̂ = Σ_h N_h p̂_h / N. Avec le poids w_i = 1/π_i de la clé de tirage, p̂ = Σ w_i e_i / Σ w_i
(ratio ; e_i = 1 si erreur). L'estimation reste valable avec le quota de 25 % de désaccords : c'est le poids qui
rétablit la population. On rapporte aussi, côte à côte, les taux **non pondérés** (ce qu'a vu l'humain).

### 4.3 Intervalles

- **Par cellule et par groupe (accords, désaccords)** : intervalle de **Wilson** à 95 % sur n_eff (§ 4.5). **Clopper–Pearson**
  quand k = 0, k = n, ou k < 5 : Wilson couvre mal près de 0.
- **Population** : Wilson appliqué à p̂ pondéré avec n_eff = n / deff, deff incluant l'effet des poids (Kish, 1 + CV²(w))
  et celui des grappes. Contrôle de sensibilité : bootstrap stratifié **par grappes**, 10 000 rééchantillonnages, graine
  fixée. Une estimation par linéarisation, comme en D-7 (estimateur par grappes ; couverture simulée 94,1 % pour 95 %),
  est acceptable si ce code est retrouvé ou réécrit et revu.
- **Résultats défavorables gardés** : toute cellule de moins de 5 éléments est rapportée telle quelle, sans fusion
  décidée après coup.

**Ce que valent les intervalles à ces tailles** (Wilson, avant effet de plan ; calcul du 15/12, script jetable hors
dépôt ; à rejouer par le script de la tâche) :

| n | taux observé 5 % | 10 % | 20 % | borne haute à 0 erreur (CP, 95 %) |
|---|---|---|---|---|
| 20 | [0,9 ; 23,6] % | [2,8 ; 30,1] % | [8,1 ; 41,6] % | 16,8 % |
| 35 | [1,6 ; 18,6] % | [4,5 ; 26,0] % | [10,0 ; 35,9] % | 10,0 % |
| 62 | [1,7 ; 13,3] % | [4,5 ; 19,5] % | [11,4 ; 30,9] % | 5,8 % |
| 92 | [2,3 ; 12,1] % | [5,2 ; 17,6] % | [12,7 ; 28,8] % | 3,9 % |
| 138 | [2,5 ; 10,1] % | [6,1 ; 16,3] % | [14,4 ; 27,8] % | 2,6 % |

(Les colonnes 5, 10, 20 % sont des taux observés supposés ; le nombre d'erreurs est l'entier le plus proche. Avec un effet
de plan de 2, n_eff = n/2 : le bord haut à 0 erreur de n = 92 passe de 3,9 % à environ 7,7 %.)

Lecture : à 10 %, G0 (26) et c5 (20) ne donnent qu'un ordre de grandeur ; P1 (92), P2a (69) et P2b (62) permettent de
distinguer 5 % de 15 % d'erreur, pas 5 % de 8 %.

### 4.4 κ humain–agents

- **Cohen** sur la réponse à trois étiquettes, entre la **référence humaine** et l'**étiquette finale des agents**, avec
  poids de population (κ pondéré de plein effet) et intervalle bootstrap par grappes. Le κ non pondéré est donné aussi.
- Avec la **même fonction** que D-5 (`kappa` de `scripts/04_estimateur.py`, perdue ; à retrouver ou réécrire et tester *(retrouvée le 16/12 :
  `/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples/scripts/04_estimateur.py` ; le test reste à faire)*
  contre les valeurs du bilan : P1 0,884 ; P2a 0,764 ; P2b 0,879 ; G0 0,83 à 0,86).
- **Comparaison** κ humain–agents contre κ agent–agent de D-5. Un écart marqué (humain–agents nettement plus bas) dit que
  le consensus des agents a un biais partagé. Un accord semblable ne prouve pas la justesse : l'humain peut partager
  les mêmes lectures de la consigne.
- **Prévalence** (c5 : ~4,5 % de justes dans la population, alors que l'échantillon en compte 19 à 21 % ; P1 : 56,6 % de faux) : le κ est instable quand une classe domine. On rapporte
  toujours l'**accord observé**, la sensibilité et la spécificité par classe, et le κ.
- **Entre humains** (dispositifs A et B) : κ de Cohen et α de Krippendorff (nominal) ; seuil 0,67 de
  `QUALIFICATION_HUMAINE.md` (il y est fixé pour l'α de Krippendorff ; l'appliquer aussi au κ est un choix de ce document). En dessous, la campagne n'est pas « qualifiée par humain » et on ne tire pas de conclusion de
  justesse ; on revoit la consigne **sur d'autres éléments**, jamais sur ceux-ci.
- **Fiabilité de l'humain** : accord test-retest de H1.

### 4.5 Dépendances : effet de plan et taille effective

- **Effet de plan** deff = 1 + (m̄ − 1) ρ, avec m̄ le nombre moyen d'éléments par grappe dans l'échantillon et ρ la
  corrélation intra-grappe de l'indicateur d'erreur ; **taille effective** n_eff = n / deff (avec la correction de poids
  de Kish, § 4.3).
- **ρ est inconnu** pour ces campagnes (D-ter : « l'effet de grappe n'est pas modélisé »). On l'estime sur l'échantillon
  (ANOVA ou rapport de variances de grappe), et, vu la petitesse, on rapporte **deux valeurs d'essai** de l'étude de
  sélection (0,10 et 0,25) comme fourchette de sensibilité.
- **Exemple** (n = 92) : m̄ = 2, ρ = 0,10 → deff 1,1, n_eff 84 ; m̄ = 3, ρ = 0,25 → deff 1,5, n_eff 61 ; m̄ = 5, ρ = 0,25 →
  deff 2,0, n_eff 46.
- **Grappes par campagne :** lemme français (P1, P2) ; couple (P2b, relié à P2a) ; synset ou mot (G0) ; texte et code
  (c5, X7.1 ; ici deux grappes croisées : on retient la plus prudente) ; groupe de fratrie (banc, F-24).
- **F-24 :** pour la qualification renforcée (jusqu'à 300 cas) d'une famille, la **taille effective** donne le nombre de
  cas nécessaires : pour un objectif de précision donné, n = n_eff × deff. Le protocole de qualification renforcée
  (taille effective sous dépendance, objectifs par famille) reste à écrire avant tout tirage du scellé ; ce document
  fournit la méthode d'estimation de deff, pas les objectifs.

### 4.6 Effet sur les chiffres publiés

Pour chaque campagne, on recalcule le **chiffre principal** avec la référence humaine, sur l'échantillon et pondéré, et on
le compare au chiffre des agents, **côte à côte** :

| campagne | chiffre des agents | recalcul humain |
|---|---|---|
| P1 | 56,6 % de couples faux [53,5 ; 59,7] (K entier) | part de « non » humains, pondérée |
| P2a, P2b | réponses finales (P2a : 599 oui, 84 non, 4 indecidable) | idem |
| G0 | E3 global « oui » 37,6 % ; 48/53 sur les appuis corrects | idem |
| c5 | précision 4,5 % (fr), 10,3 % (en) ; S1 42,5 % ; S2 3,3 % et 6,7 % | précision selon l'humain par strate, pondérée |
| X7.1 | E1/E2/corrects fr : 70 (58) / 20 (30) / 9 % ; en : 3 / 69 / 24 % | idem |
| banc | proportion de lignes `compilee` fidèles | idem |

Aucun chiffre du bilan n'est remplacé : les chiffres humains sont des **ajouts** (règle « on garde les mesures
anciennes »).

### 4.7 Limites

- Un humain n'est pas la vérité : il est un second juge **indépendant** et d'une autre nature. Un accord humain–agents
  rassure sans prouver ; un désaccord est un signal, pas un verdict.
- Les humains appliquent la **même consigne gelée** : ses défauts (§ 5) produisent des désaccords qui ne sont pas des
  erreurs d'agent. On les sépare à l'analyse par les remarques, sans changer la mesure principale.
- Précision seulement : les omissions et le rappel ne sont pas couverts (P1 : « seule la précision est mesurée, pas le
  rappel »).
- Petits effectifs (G0, c5, cellules du banc) : intervalles larges (§ 4.3).
- Les populations de campagne étaient des sous-échantillons ciblés (X7.1, `compilee` selon strates) ; la population de la
  contre-annotation est celle de la campagne, pas celle de K ni du moteur.
- Compétence : bilingue fr/en, lexicale (P1, P2, G0, X7.1), historique de l'art et Iconclass (c5, banc).

## 5. Consignes pour l'annotateur humain

**Rappel :** les textes ci-dessous sont des **cahiers des charges de consigne** établis d'après les questions du bilan. Les
consignes gelées des campagnes (P1 v3, P2a, P2b, G0, X7.1, c5, guide du banc v1 du 15/12) ne sont pas disponibles ici :
**chaque consigne remise doit reprendre mot pour mot la consigne gelée** et ses exemples, après vérification de son
empreinte. Là où une liste fermée (motifs) est incomplète ici, elle est à recopier de la consigne gelée.

### 5.0 Règles communes (en tête de chaque lot)

1. Vous jugez chaque élément **seul**, sans moteur, sans autre annotateur, sans chercher ce que d'autres ont jugé.
2. Vous répondez à la question posée, avec les trois étiquettes `oui`, `non`, `indecidable` ; pour un `non`, un motif de
   la liste fermée.
3. `indecidable` = la consigne ne permet pas de trancher (ambigu, deux lectures). `ne_sait_pas` (case à cocher) = vous
   n'avez pas pu juger vous-même (mot inconnu, notation obscure). Ne mettez pas `indecidable` pour un défaut de
   connaissance.
4. Pas d'outil de traduction automatique ni de modèle de langue pour juger. Les dictionnaires et la base Iconclass fournie
   sont permis **seulement** si la campagne l'autorise (§ 5.x).
5. Vous ne corrigez pas la consigne : si elle vous gêne, répondez au mieux et écrivez la gêne en `remarque`.
6. Séances de 90 minutes au plus, avec pause. Notez l'heure de début et de fin de lot.
7. Vous ne connaissez pas les résultats de la campagne ; ne les cherchez pas.
8. Le pilote (10 éléments par consigne) sert à se familiariser ; ses réponses ne sont pas gardées pour la mesure.

### 5.1 P1 : couple (lemme français, synset)

- **On montre :** le lemme français, sa catégorie, le synset (identifiant, glose, lemmes anglais et français du synset).
- **Question :** le mot français a-t-il ce sens dans cette catégorie ?
- **Réponses :** `oui`, `non`, `indecidable`. **Motifs d'un non** (liste fermée de la consigne gelée P1 v3) : au moins « un
  autre sens du mot », « un sens voisin », « catégorie fausse » (liste complète à recopier).
- **Interdits :** dictionnaires du projet, ressources lexicales (DBnary, WOLF), source du couple, strate.
- **Ne sait pas :** mot rare ou régional inconnu ; synset dont la glose est incompréhensible.

### 5.2 P2a : unité (couple, mot anglais w)

- **On montre :** le lemme français, sa catégorie, le mot anglais w (casse comprise).
- **Question :** w traduit-il un sens du mot français ? (ce qui est montré et la phrase exacte de la question : à recopier
  de la consigne gelée P2a.)
- **Réponses :** `oui`, `non`, `indecidable`. **Motifs d'un non :** `sens_voisin`, `sans_rapport`, `autre`, `forme_fautive` (liste
  de D-5, à recopier).
- **Défauts connus de la consigne gelée** (D-5) : « la même chose dans la même phrase » face à `sens_voisin` (12 éléments
  concernés) ; la casse d'une langue à l'autre ; la double lecture (la consigne commune dit `indecidable`, celle de
  l'adjudication dit de choisir une règle) ; l'existence du mot français n'est pas jugée. **Appliquez la consigne telle quelle,
  signalez ces cas en `remarque`** avec la mention `doute_consigne`.
- **Ne sait pas :** mot anglais ou français inconnu.

### 5.3 P2b : unité dont P2a final vaut « oui »

- **On montre :** le lemme français, la catégorie, le mot anglais w, le synset (glose, lemmes).
- **Question :** ce synset est-il le sens traduit par w ?
- **Réponses :** `oui`, `non`, `indecidable`. **Motifs d'un non :** `autre_sens_du_mot_anglais`, `sens_voisin`, `autre_casse`
  (D-5 ; liste complète à recopier).
- **Défauts connus** (D-5) : casse inverse (w à majuscule, synset en minuscules) ; frontière entre l'indication de sens
  et le synset (l'indication vise un autre sens du mot français). Même règle qu'en 5.2.
- **Ne sait pas :** idem.
- **Dépendance :** les éléments de P2b dérivent de P2a ; la feuille humaine de P2b ne montre pas la réponse P2a.

### 5.4 G0 : critère iconographique E3, sens seul

- **On montre :** un sens (identifiant, glose, lemmes anglais et français), **sans texte, sans code, sans œuvre**.
- **Questions (quatre, séparées)** : jugement **global** ; sous-critères **représentable**, **littéral**, **usuel**
  (définitions de la consigne gelée de G0, à recopier mot pour mot).
- **Réponses :** `oui`, `non`, `indecidable` pour chacune, avec le drapeau `ne_sait_pas` pour l'élément entier.
- **Défauts connus** (D-4) : portée de « sans référent visible » pour `litteral` ; lecture de « et » dans la question
  d'origine (l'un ou l'autre, ou les deux). Même règle qu'en 5.2.
- **Remarque de portée :** F-18.D6 (b) fixe 15 % d'humains ; I8 reste vrai : E3 ne sert jamais d'exclusion.
- **Un élément = un sens, quatre étiquettes dépendantes** : l'erreur se calcule par étiquette (le global d'abord), et le
  sens est la grappe.

### 5.5 Précision c5 : couple (texte, code)

- **On montre :** le texte entier de la description (langue d'origine), le code Iconclass (notation, libellé, libellés des
  ancêtres), un outil de recherche dans Iconclass (comme `QUALIFICATION_HUMAINE.md` § 2). **Rien du moteur** : ni la preuve,
  ni les sens, ni la strate S1/S2.
- **Question :** le code convient-il à l'œuvre décrite, d'après le texte seul ? (ce que le texte met dans l'image, pas ce que
  l'annotateur sait de l'œuvre ; un titre n'est pas une preuve, D15 ; une notation et ses ancêtres documentaires ne sont
  pas la même réponse.)
- **Réponses :** `juste` (≈ `oui`), `fausse` (≈ `non`), `indecidable`. Précision = juste / (juste + fausse) comme en D-6.
- **Points de protocole relevés** par l'adjudicateur (limites, § 2, point 1 du bilan) : frontière fausse / indécidable, parties du
  corps, codes résiduels. **Les appliquer comme dans la consigne gelée** (à recopier).
- **Ne sait pas :** libellé Iconclass obscur ; texte en langue mal lue.

### 5.6 X7.1 : sens témoins, appuis des preuves

- **On montre :** le texte avec le mot marqué, le sens (glose, lemmes) employé par l'appui. **Ni la preuve, ni le code, ni le
  fait que le code soit juste.**
- **Questions :** **E1** le mot a-t-il ce sens ? (sinon : « sens que le mot n'a pas ») ; **E2** le sens est-il celui du
  contexte ? (sinon : « sens réel hors contexte ») ; un appui qui passe E1 et E2 est « correct ».
- **E3 :** nous proposons de **ne pas** le contre-annoter ici : la consigne d'X7.1 pour E3 n'était pas un E3 indépendant
  (D-4) ; G0 le mesure mieux (§ 8, Q8).
- **Réponses :** `oui`, `non`, `indecidable` pour E1 et E2.
- **Ne sait pas :** idem.

### 5.7 Banc de compilation (vague 0, phase 1) : lecture Φ d'un libellé

**Cette consigne est la moins fixée**, parce que le guide du banc v1 (gelé le 15/12) est introuvable ici et que
l'étiquette finale des agents est une **lecture Φ** (formelle), non une réponse oui/non. Deux modes, à choisir (§ 8, Q6) :

- **Mode V, vérification avec contrôles (recommandé).** L'humain voit le **libellé Iconclass** (avec `contexte_ancetres`
  séparé, F-25) et **une lecture Φ rendue en langue naturelle**, et répond : cette lecture est-elle une lecture
  correcte, complète et sans ajout du libellé ? (`oui`, `non`, `indecidable`, motif : ajout, perte, autre sens.) Pour que
  l'humain ne dise pas « oui » par défaut, **30 % des lectures montrées sont des contrôles** : une lecture volontairement
  altérée (un élément perdu ou ajouté), construite de façon déterministe. L'humain ne sait pas lesquelles. Le taux de
  détection des contrôles est rapporté avec le taux d'erreur. **Limite :** l'humain voit le contenu de la lecture des
  agents ; il est aveugle à leur accord, à leurs justifications et à l'adjudication, pas à la lecture elle-même.
  **Prérequis :** un rendu de Φ en langue naturelle, à construire et à tester (composant nouveau ; langage à justifier,
  § 9).
- **Mode E, écriture indépendante.** L'humain liste, dans une grille, les conditions que le libellé impose (personnages,
  actions, relations, quantités), sans rien voir d'un agent ; on compare ensuite sa grille à la lecture des agents. Plus
  proche du protocole des agents, mais plus lent (§ 7 : multiplier le temps du banc par 2 environ) et plus difficile
  à comparer.
- **Dans les deux modes :** le libellé est jugé sans dictionnaire ni lecture du moteur ; la **fidélité de la requête compilée**
  n'est pas jugée par l'humain dans cette tâche (elle se déduit de Φ par les outils de la compilation).
- **Strates `compilee` et non `compilee`** : les lignes sont mêlées ; l'humain ne voit pas le statut.

## 6. Format des feuilles

- **Un fichier TSV par campagne, par lot et par annotateur** (UTF-8, tabulations, LF, une ligne d'en-tête), ou son
  équivalent tableur (un classeur par lot, une feuille par campagne ; première ligne figée ; colonnes de réponse
  déverrouillées, les autres protégées). Le TSV est le format de référence (diffable, hachable).
- **Identifiants :** `id_feuille` opaque (préfixe de campagne + numéro de rang, ex. `HP1-0042`), **non lié** à l'identifiant
  d'origine ni au statut accord/désaccord ; la table de correspondance est dans la clé de tirage.
- **Colonnes interdites** (jamais sur une feuille) : étiquettes, motifs ou justifications d'agents, statut accord ou
  désaccord, classe d'attribution, strate, source (DBnary, WOLF), rang, score, preuve, statut de compilation,
  identifiant d'origine, poids, noms de règles.
- **Colonnes de réponse :** `reponse`, `motif`, `ne_sait_pas` (0/1), `remarque`, `annotateur` (code), `debut`,
  `fin` (horodatages ; facultatifs si l'outil les enregistre).
- **Ordre :** permutation seedée (§ 2.6, 6) ; les doublons du test-retest sont dispersés.
- **Réception :** on vérifie la forme (colonnes, valeurs permises, éléments tous présents) par un script de contrôle ;
  les feuilles remplies sont hachées au journal avant tout rapprochement avec la clé.
- **Lots :** de 60 éléments au plus (P1 et P2 : 0,75 à 1 min chacun, soit environ 1 h) ; de 25 pour c5, X7.1 et le banc.
- **Gabarits vides :** annexe A.

## 7. Estimation de la charge humaine

### 7.1 Hypothèses (explicites ; aucune n'est mesurée)

Le temps unitaire est le temps de lecture, de recherche éventuelle et de saisie d'un élément. Il est **posé par hypothèse**,
faute de mesure ; le pilote (10 éléments par consigne) le remplacera avant la campagne.

| campagne | bas (min) | **central (min)** | haut (min) | raison |
|---|---|---|---|---|
| P1 | 0,5 | **0,75** | 1,5 | lecture courte, un lemme et une glose |
| P2a | 0,75 | **1,0** | 2,0 | lemme et mot anglais, sens fins parfois |
| P2b | 0,75 | **1,0** | 2,0 | idem, avec la glose du synset |
| G0 | 1,0 | **1,5** | 3,0 | quatre étiquettes par sens |
| c5 | 2,0 | **3,0** | 5,0 | texte, libellé et ancêtres, recherche Iconclass |
| X7.1 | 1,5 | **2,5** | 4,0 | texte, mot, sens, deux questions |
| banc (mode V) | 2,0 | **4,0** | 8,0 | libellé, lecture rendue, ancêtres ; mode E : environ le double |

- **Majoration de 20 %** pour pauses, navigation et interruptions (hypothèse).
- **Coûts fixes** par annotateur : 9 h (2 h de prise en main de l'outil, de la base Iconclass et des principes ; 1 h par
  consigne × 7 : lecture de la consigne gelée et pilote hors échantillon).
- **Désaccords humain–agents** (dispositif A) : le second lecteur lit 32 % de l'échantillon (15 % supposés contestés + 20 % de
  témoins parmi les 85 % restants) ; 10 % de ce qu'il lit va à l'arbitrage (3 × le temps unitaire).
- **Dispositif B :** 15 % supposés de désaccords entre les deux humains, tranchés en discussion à deux (3 × le temps
  unitaire × 2 personnes).
- **Heures = heures-annotateur** ; on ne les convertit pas en jours-calendrier ni en coût.

### 7.2 Éléments par campagne et temps du premier lecteur (central)

| campagne | N | n à 10 % | h (10 %, central) | n à 15 % | h (15 %, central) | h (10 %, bas–haut) | h (15 %, bas–haut) |
|---|---|---|---|---|---|---|---|
| P1 | 915 | 92 | 1,4 | 138 | 2,1 | 0,9–2,8 | 1,4–4,1 |
| P2a | 687 | 69 | 1,4 | 104 | 2,1 | 1,0–2,8 | 1,6–4,2 |
| P2b | 613 | 62 | 1,2 | 92 | 1,8 | 0,9–2,5 | 1,4–3,7 |
| G0 | 251 | 26 | 0,8 | 38 | 1,1 | 0,5–1,6 | 0,8–2,3 |
| c5 | 200 | 20 | 1,2 | 30 | 1,8 | 0,8–2,0 | 1,2–3,0 |
| X7.1 | ≈ 341 | 35 | 1,8 | 52 | 2,6 | 1,1–2,8 | 1,6–4,2 |
| banc (phase 1, mode V) | 660 | 66 | 5,3 | 99 | 7,9 | 2,6–10,6 | 4,0–15,8 |
| **total** | **3 667** | **370** | **13,0** | **553** | **19,4** | **7,9–24,9** | **11,8–37,3** |

### 7.3 Totaux selon le dispositif (coûts fixes compris)

| dispositif | 10 % : central | 10 % : bas–haut | 15 % : central | 15 % : bas–haut |
|---|---|---|---|---|
| **C**, un humain seul | 13,0 + 9 = **22,0 h** | 16,9–33,9 h | 19,4 + 9 = **28,4 h** | 20,8–46,3 h |
| **A**, humain + second lecteur ciblé | 18,4 + 18 = **36,4 h** | 29,2–53,3 h | 27,5 + 18 = **45,5 h** | 34,7–70,8 h |
| **B**, deux humains + discussion | 37,7 + 18 = **55,7 h** | 40,9–90,3 h | 56,4 + 18 = **74,4 h** | 52,2–126,1 h |

(C : bas 7,9 + 9 ; haut 24,9 + 9, etc.) Le banc pèse 40 % du temps du premier lecteur sous l'hypothèse du mode V.

**Avec un plancher de 40 éléments pour G0, c5 et X7.1** (§ 8, Q3) : 409 éléments à 10 % et 565 à 15 % ; dispositif A :
39,1 h (10 %) et 46,5 h (15 %) ; dispositif B : 61,2 h et 76,3 h (central).

**Couverture totale des deux petites campagnes** (option de Q3) : c5 (200 éléments) coûte 12,0 h et G0 (251) 7,5 h, pour un seul
lecteur (central, avec majoration), soit environ 19,5 h au total contre 2 à 3 h pour ces deux campagnes à 10–15 %. Elle sort de la décision F-21 (10 à
15 %) : c'est à la propriétaire de la décider.

### 7.4 Charges hors total (même méthode)

| poste | effectif | n à 10 % | n à 15 % | h central, 1 lecteur (10 % ; 15 %) |
|---|---|---|---|---|
| banc scellé phase 1 (10 strates × 2 langues × 80) : **non tiré, ne pas tirer** | 1 600 | 160 | 240 | 12,8 ; 19,2 |
| banc de développement, toutes strates (23 × 2 × 30 + 60 = 1 440) | 1 440 | 144 | 216 | 11,5 ; 17,3 |
| une famille en qualification renforcée (300 cas) | 300 | 30 | 45 | 2,4 ; 3,6 par famille |
| G1 (D4 (b), ≈ 3 000 jugements) | 3 000 | 300 | 450 | à calculer d'après le temps par jugement du pilote de G1 |
| jeu indépendant de sélection (SEL.Q1, ≈ 11 000 jugements par annotateur) | 11 000 | 1 100 | 1 650 | non chiffré ; SEL.Q1 propose 25 % (≈ 2 750) |

Le nombre de familles destinées aux données d'entraînement est **à fixer** (le plan de récupération en compte 19 ; ce n'est pas
la même population) : charge = nombre de familles × 2,4 à 3,6 h (central, banc mode V), plus 9 h de coûts fixes déjà comptés.

### 7.5 Ce que ces chiffres ne disent pas

Le temps réel dépendra de l'annotateur, de l'outil, du pilote et de la forme finale du banc. Les fourchettes sont larges
(facteur 2 à 3) à dessein. Une fois le pilote fait, **on remplace les hypothèses par les durées mesurées** et on réécrit
le tableau (sans effacer celui-ci).

## 8. Ce qui reste à décider par la propriétaire

Aucune de ces décisions n'est prise ici.

**Q1. Qui annote ?**
- (a) La propriétaire elle-même. *Pour :* aucune dépense, compétence ; *contre :* elle connaît le projet et les chiffres
  attendus, donc l'aveugle est incomplet, et elle est aussi celle qui décide de l'usage des résultats.
- (b) Un ou deux annotateurs externes compétents (bilingue fr/en, histoire de l'art, Iconclass), choisis hors du projet.
  *Pour :* indépendance ; *contre :* recrutement, rémunération, licence des textes (§ Q4).
- (c) Un mélange : un externe en H1, la propriétaire en arbitre de dernier recours (lecture première puis lecture finale,
  F-22 (b)).
- (d) Un humain par famille de compétence : lexicale (P1, P2, G0, X7.1) et iconographique (c5, banc).

**Q2. Combien d'humains ?** (§ 3.2) A (un humain, second lecteur ciblé), B (deux humains indépendants, protocole du 25/11),
C (un humain seul, premier passage). *A est le meilleur rapport coût/information* ; B donne l'accord entre humains, utile si
le κ humain–agents est bas ; C ne dit rien sur la fiabilité de l'humain.

**Q3. Fraction et plancher.** 10 %, 15 %, ou un plancher de 40 éléments pour G0, c5 et X7.1 ; ou la couverture totale de c5
et de G0 (coût : environ 19,5 h pour un lecteur, § 7.3). *La recommandation du bilan est au moins P1 et c5, avant toute publication.*

**Q4. Rémunération et conditions.** Bénévolat de la propriétaire ; forfait horaire (les heures du § 7 sont les bases de calcul,
sans taux proposé) ; convention avec un laboratoire ou un enseignant. À régler aussi : la **licence des textes** donnés à un
tiers (notices et cartels : à vérifier par campagne avant la remise), la confidentialité, le statut des feuilles
(donnée du projet, sous `/home/user/donnees/`), la mention des annotateurs (codes, jamais de noms dans le dépôt).

**Q5. Outil.** (a) Feuilles TSV et tableur : simple, aucune dépendance, pas d'horodatage automatique. (b) Un petit formulaire
local à écrire (langage à justifier, § 9) : horodatage, validations, aucun accès au reste. (c) Un outil d'annotation
existant (exemples non vérifiés ici : Label Studio, INCEpTION ; hébergement, licence et gestion de l'aveugle à vérifier). *On
peut commencer par (a) pour le pilote.*

**Q6. Banc de compilation : forme de la contre-annotation.** Mode V (vérification avec contrôles, nécessite un rendu de Φ) ou
mode E (écriture indépendante, plus coûteuse) ; ou ne contre-annoter le banc qu'à la remise du scellé. À arbitrer avec la
décision sur le protocole de qualification renforcée (F-24).

**Q7. Ordre.** P1 et c5 d'abord (recommandation du bilan), puis P2a, P2b, G0, X7.1, banc ? Ou le banc d'abord, parce qu'il
conditionne le niveau 5 (qualification empirique) ?

**Q8. X7.1 : E3.** Ne pas le contre-annoter (G0 le couvre) ou le contre-annoter aussi (coût : environ + 30 % sur X7.1, hypothèse).

**Q9. Campagnes dont les fichiers sont perdus.** Les retrouver (constat de conservation), ou contre-annoter à la place les
prochaines campagnes comparables (c5 nouvelle, P3, G1) ? (§ 1.2) *(Sans objet depuis le 16/12 : les fichiers sont
retrouvés ; `docs/BILAN_QUESTIONS_OUVERTES_1612.md`, C12.)*

**Q10. Que faire d'un taux d'erreur élevé ?** Cette mesure ne décide rien d'elle-même. La propriétaire pourrait vouloir fixer
**avant** de voir les chiffres un seuil qui déclenche une réannotation ou une révision de la consigne (par exemple sur la
borne haute de l'erreur sur les accords). À formuler avec elle ; ce document n'en propose pas la valeur.

**Q11 (SEL.Q1, ouverte, `docs/REGISTRE_DECISIONS.md`).** Qui annote le jeu indépendant de sélection ? F-21 (b) et F-18.D6 (b) en
posent le plancher (10 à 15 % d'humains) ; la proposition de l'étude (un quart du jeu relu par un humain) est au-dessus de ce
plancher. Les deux questions partagent probablement annotateurs et outil.

**Q12 (CAH.Q12). Population du banc de compilation.** Le plan contre-annote 660 lignes (phase 1 et voisinage), soit 66 à
10 % : **4,6 % de la campagne de développement** (1 440 lignes), non 10 à 15 % comme F-21 (b) le demande par campagne.
(a) Garder 660 et le déclarer (la phase 1 précède le scellé) ; (b) prendre N = 1 440 (144 et 216 éléments ; environ 6 à
9 h de plus pour un lecteur) ; (c) contre-annoter le banc seulement à la remise du scellé (Q6).

**Q13 (CAH.Q13). Dispositif A : le cas « H1 = agents ≠ H2 » et le biais.** (a) Troisième lecteur à l'aveugle (règle du
§ 3.2) ; (b) référence = étiquette des agents (biais de 0,250 contre 0,300 réel dans l'exemple du § 3.2) ; (c) référence =
H2 (0,268). Dans tous les cas, publier l'erreur selon H1 seul ; ou choisir le dispositif B, sans ce biais.

**Q14 (CAH.Q14). Unité du tirage à deux degrés.** Retenir la « grappe ∩ cellule » comme unité primaire (§ 2.5), et faire
établir, avant le tirage, la probabilité d'inclusion quand l'arrêt du préfixe dépend des tailles de grappe.

## 9. Composants à écrire et limites de ce document

**Composants (non écrits ; langage à justifier avant l'implémentation, `docs/ARCHITECTURE_LANGAGES.md` § 5) :**
- script de **tirage** (hachage, rangs, allocation, clé) ;
- script de **contrôle** des feuilles (§ 2.6) ;
- script d'**analyse** (pondération, Wilson, Clopper–Pearson, bootstrap par grappes, κ, deff) ;
- **rendu de Φ** en langue naturelle (mode V, § 5.7).

Les trois premiers sont des analyses externes au moteur ; ils ont une raison d'être indépendants du moteur et d'être
rejoués, ce qui justifie Python **si** l'orchestrateur la juge suffisante (à écrire avant la mise en œuvre) ; sinon Prolog
par défaut. Le dernier est une transformation symbolique du moteur : Prolog par défaut. Les scripts Python lisant des
fichiers de données s'exécutent avec `python3 -I`, hors du dossier des données. Les tests s'écrivent d'après ce document
(reproductibilité du tirage, emboîtement, aucune colonne interdite, intervalles vérifiés contre un calcul indépendant).

**Limites.**
- Les effectifs sont ceux du bilan ; les ventilations manquent (§ 1.1) ; X7.1 et le banc sont partiellement déduits ou à
  fixer.
- Le banc n'est contre-annoté qu'à 4,6 % de sa campagne de développement (66 lignes sur 1 440) : écart avec F-21 (b), CAH.Q12.
- Le dispositif A est biaisé vers les agents (§ 3.2) ; le tirage à deux degrés n'a pas d'unité primaire établie (§ 2.5).
- Aucun temps unitaire n'est mesuré (§ 7.1).
- La décision sur la contre-annotation du banc dépend d'un guide (v1) introuvable ici et d'un composant à construire.
- Les consignes gelées doivent être retrouvées pour que les consignes humaines reprennent leur texte.
- Les intervalles du § 4.3 sont calculés avant effet de plan ; ρ est inconnu.
- Aucune vérification externe (littérature) n'a été faite pour ce document ; les méthodes citées (Wilson,
  Clopper–Pearson, Kish, Cohen, Krippendorff) sont des méthodes standard dont les références n'ont pas été revérifiées ici : à
  vérifier avant publication.

## Annexe A. Gabarits de feuilles vides (TSV ; une ligne d'en-tête ; colonnes de réponse vides)

Convention : `[ ]` = à remplir par l'annotateur ; les autres colonnes sont remplies à la génération. Aucune colonne n'est
ajoutée. `ne_sait_pas` vaut 0 ou 1 (vide = 0).

**A.1 P1**
```
id_feuille	lemme_fr	categorie	synset_id	synset_glose	synset_lemmes	reponse[ ]	motif[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HP1-0001	…	nom|verbe|adjectif	…	…	…
```
`reponse` ∈ {oui, non, indecidable} ; `motif` : seulement si `non`, liste fermée de la consigne gelée.

**A.2 P2a**
```
id_feuille	lemme_fr	categorie	mot_anglais	reponse[ ]	motif[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HP2A-0001	…	…	…
```
`motif` ∈ {sens_voisin, sans_rapport, autre, forme_fautive} (à confirmer avec la consigne gelée).

**A.3 P2b**
```
id_feuille	lemme_fr	categorie	mot_anglais	synset_id	synset_glose	synset_lemmes	reponse[ ]	motif[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HP2B-0001	…
```
`motif` ∈ {autre_sens_du_mot_anglais, sens_voisin, autre_casse, …}.

**A.4 G0 (E3, sens seul)**
```
id_feuille	langue	synset_id	synset_glose	synset_lemmes_en	synset_lemmes_fr	global[ ]	representable[ ]	litteral[ ]	usuel[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HG0-0001	fr|en	…
```
Chaque étiquette ∈ {oui, non, indecidable}.

**A.5 c5 (précision du codage libre)**
```
id_feuille	langue	texte	notation	libelle	libelles_ancetres	reponse[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HC5-0001	fr|en	…	…	…	…
```
`reponse` ∈ {juste, fausse, indecidable}. Les textes longs : une colonne de renvoi vers un fichier de texte nommé par `id_feuille`
(pas de nom d'origine).

**A.6 X7.1 (appuis)**
```
id_feuille	langue	texte_balise	mot	synset_glose	synset_lemmes	e1[ ]	e2[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HX71-0001	fr|en	…	…
```
`e1`, `e2` ∈ {oui, non, indecidable}. (`e3` absent, § 5.6, sauf décision Q8.)

**A.7 Banc de compilation (mode V)**
```
id_feuille	langue	notation	libelle	contexte_ancetres	lecture_rendue	reponse[ ]	motif[ ]	ne_sait_pas[ ]	remarque[ ]	annotateur[ ]	debut[ ]	fin[ ]
HB-0001	fr|en	…	…	…	…
```
`reponse` ∈ {oui, non, indecidable} (la lecture est-elle une lecture correcte du libellé ?) ; `motif` ∈ {ajout, perte, autre_sens}. Les
lectures de contrôle (30 %) sont **indiscernables** par leur forme.

**A.8 Test-retest et pilote**
Mêmes en-têtes ; `id_feuille` différent pour le doublon ; la table de correspondance est dans la clé.

## Annexe B. Journal et clé de tirage

**B.1 Journal** (JSON lignes, ajout seulement), un enregistrement par événement :
```
{"date": "…", "campagne": "…", "evenement": "tirage|remise|retour|ecart|analyse",
 "empreinte_population": "sha256:…", "graine_publique": "…", "graine_effective": "sha256:…",
 "version_script": "sha256:…", "version_consigne": "sha256:…", "fraction": 0.10,
 "cellules": [{"cellule": "…", "N_h": 0, "n_h": 0, "fusion": null}],
 "lot": "…", "annotateur": "H1", "n_elements": 0, "duree_min": 0,
 "ecart": null, "somme_controle": "sha256:…"}
```
**B.2 Clé de tirage** (fichier à part, jamais remis ; colonnes) : `id_feuille`, `id_origine`, `cellule`, `statut`
(accord|adjudique), `etiquette_finale`, `strates`, `grappe`, `rang_cle`, `pi`, `poids`, `temoin` (0/1 pour les contrôles et
doublons), `lot`.

**B.3 Résultats** (par campagne) : `N_h`, `n_h`, `k_h`, `p_h`, `ic_bas`, `ic_haut`, méthode d'intervalle, `n_eff`, `deff`, `kappa`,
`accord_observe`, matrice de confusion, taux de `ne_sait_pas`, accord test-retest, accord entre humains (A et B).

## Annexe C. Formules

- Wilson (z = 1,96) : centre (p̂ + z²/2n)/(1 + z²/n) ; demi-largeur z·√(p̂(1−p̂)/n + z²/4n²)/(1 + z²/n), avec n remplacé par n_eff.
- Clopper–Pearson, 0 erreur : borne haute bilatérale à 95 % = 1 − (0,025)^(1/n).
- Kish : n_eff(poids) = (Σ w_i)² / Σ w_i² ; deff(poids) = 1 + CV²(w).
- Effet de plan de grappe : deff = 1 + (m̄ − 1) ρ.
- Estimateur stratifié : p̂ = Σ_h N_h p̂_h / N ; équivalent par les poids : Σ w_i e_i / Σ w_i.
- Cohen : κ = (p_o − p_e)/(1 − p_e), avec p_o et p_e pondérés quand les poids sont utilisés.
- Charge (heures) = n × t(min) × 1,2 / 60 ; dispositif A : + n × 0,32 × t × 1,2 / 60 × (1 + 0,10 × 3) ; dispositif B : + n × t × 1,2 /
  60 + n × 0,15 × 3 × t × 2 × 1,2 / 60 ; plus 9 h de coûts fixes par annotateur.
