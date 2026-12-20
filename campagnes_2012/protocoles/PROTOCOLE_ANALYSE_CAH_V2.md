# Protocole d'analyse de la contre-annotation humaine P1 et c5 (version 2, fixé le 20/12 avant tout retour)

> **LA CONTRE-ANNOTATION HUMAINE N'EST PAS RÉALISÉE.** Aucun humain n'a annoté ; aucun taux d'erreur n'est mesuré ; la justesse des
> annotations des agents reste **non mesurée** (D-6). Ce protocole fixe **d'avance** les estimateurs, les intervalles, le critère de la décision
> CAH.Q10 et le traitement des dépendances. Il ne se modifie pas d'après un retour : tout changement est un écart, ajouté au `JOURNAL.md` avec sa
> raison, sans effacer cette version. Mise à jour du 20/12 (JOURNAL.md, entrée 7), toujours avant tout retour : lecture du critère Q10 fixée, programme d'analyse écrit (§ 9), minimum de 6 accords par cellule en c5. Spécification : `docs/CONTRE_ANNOTATION_HUMAINE.md` (§ 3.2, § 3.3, § 4, annexe C). Les fonctions qui
> appliquent ce protocole sont dans `scripts/cah_analyse.py` ; leurs tests (cas synthétiques calculés à la main) dans `scripts/test_cah_v2.py`.

## 1. Population, plan de tirage et poids

- **Unité** : le couple de la campagne. P1 : (lemme français, synset), N = 915 (823 accords, 92 adjudiqués). c5 du 19/12 : (texte, notation) de
  l'échantillon annoté, N = 334 (319 accords, 15 adjudiqués), dont 1 réemploi du 14/12 qui garde sa référence du 14/12 (accord, `juste`,
  `adequate`). **Accord** = même réponse et même motif (P1) ou même spécificité (c5) avant adjudication ; **adjudiqué** : le contraire. Pour c5, 8 des
  15 adjudiqués ont la même réponse et une spécificité différente.
- **Plan (décision CAH.Q14 du 20/12)** : tirage **stratifié simple** dans des cellules dures (statut × étiquette finale pour P1 ; statut × langue × S1/S2 ×
  étiquette finale pour c5, cellules de moins de 6 éléments fusionnées : § 2.3, `tirage/*_effectifs.tsv`). L'effectif n_h(f) de chaque cellule est fixé
  d'avance ; dans chaque cellule les éléments sont rangés par la clé SHA-256(graine effective ‖ id) et l'échantillon de fraction f est le préfixe de
  longueur n_h(f). **π_i = n_h(f) / N_h exactement** ; π_ij = n_h (n_h − 1) / (N_h (N_h − 1)) dans une cellule. 10 % ⊂ 15 % exactement.
  Aucune grappe n'intervient dans le tirage. Justification et ce qui est perdu : `JOURNAL.md`, entrée 2.
- **Poids** : w_i = 1/π_i, lu dans `cle/*_cle_tirage.tsv` (`poids_15` si cœur et extension sont lus, `poids_10` si seul le cœur l'est ; la décision de
  s'arrêter à 10 % ne dépend que du budget, jamais d'un résultat : § 2.3). Par construction Σ w_i sur les éléments d'une cellule vaut N_h (testé).
- **Unités d'analyse** : la **première présentation** de chaque élément (les doublons du test-retest, `temoin = 1`, ne sont jamais des unités).
  Un élément de P1 tiré sans texte disponible (aucun texte n'est inventé, `cle/p1_attente_texte.tsv`) est **hors de l'estimateur principal** ; il
  entre dans les bornes de sensibilité du § 3.
- **Estimande principale** : la population gelée de la campagne (915 pour P1 ; les 334 couples annotés pour c5). **Estimande secondaire (c5)** :
  la population du codage libre du 19/12 (76 110 couples conclus), en prenant w_i × `poids_c5` (poids d'inclusion de la campagne du 19/12, clé de
  tirage) ; sa variance est **conditionnelle à l'échantillon annoté du 19/12** (la variabilité de cette première phase n'y est pas) : elle est
  donnée comme descriptive, jamais comme critère.

## 2. Référence humaine finale (dispositif A, § 3.2 ; CAH.Q1, Q2, Q13)

H1 (annotateur externe) lit tout l'échantillon. H2 (second lecteur ciblé, autre personne, à l'aveugle de H1) lit les éléments où H1 ≠ agents ou
`ne_sait_pas`, plus 20 % de témoins tirés parmi les autres. H3 (troisième lecteur indépendant) lit, à l'aveugle de H1, H2 et des agents, les éléments
« à départager ». H4 (arbitre de dernier recours, la propriétaire si elle le décide) n'intervient que si H3 ne peut pas trancher. Règle (fonction
`reference_finale`, testée sur toutes les combinaisons) :

| situation | référence | statut |
|---|---|---|
| H1 = agents ; H2 n'a pas lu ou ne sait pas ou confirme | agents | `h1_agents` |
| H1 ≠ agents ; H2 = agents | agents | `h2_confirme_agents` |
| H1 ≠ agents ; H2 = H1 | H1 | `h2_confirme_h1` |
| H1 ne sait pas ; H2 = agents | agents (H2 tient lieu de premier lecteur humain) | `h2_confirme_agents` |
| H1 = agents ≠ H2 (**CAH.Q13**) ; trois lectures différentes ; `ne_sait_pas` non résolu | **première lecture de H3** (aveugle) | `h3:…` |
| idem, H3 absent ou `ne_sait_pas` | H4 s'il existe | `h4:…` |
| idem, sans H3 ni H4 | agents, marqué **non tranché** (jamais H2 d'office, § 3.2) | `non_tranche:…` |
| tous les lecteurs, H3 compris, ont répondu `ne_sait_pas` | aucune : l'élément sort de l'estimateur principal (§ 3.3) | `hors_estimateur` |

Les deux lectures de H3 (avant et après avoir vu les avis, F-22 (b)) sont gardées ; la référence est la **première**. La seconde lecture n'est pas
construite par les scripts de cette version.

## 3. Ce qui est publié (tout, y compris les résultats défavorables)

Pour **chaque campagne séparément** (P1 et c5 ne sont jamais regroupées : consignes et étiquettes différentes) :

1. **Premier lecteur, indépendamment de l'adjudication (CAH.Q13).** Taux de désaccord H1–agents sur tout l'échantillon (e_i = 1 si la lecture de H1 diffère de
   l'étiquette finale des agents ; `ne_sait_pas` exclus), par groupe et par classe, avec les mêmes estimateurs et intervalles que ci-dessous ;
   accord test-retest de H1 (accord brut, κ de Cohen) qui borne la propre erreur de H1. Ces résultats sont publiés **à côté** de ceux de la référence
   finale, même si la référence finale les contredit (le dispositif A est biaisé vers les agents : § 3.2, calcul exact du document).
2. **Erreur contre la référence finale** (e_i = 1 si l'étiquette finale des agents ≠ référence ; § 4.1) : pour (i) les accords, (ii) les adjudiqués,
   (iii) l'ensemble (repondéré), et par classe d'étiquette finale ; matrices de confusion 3 × 3 (non pondérée, pondérée) ; motif d'un `non` (P1,
   mesure secondaire).
3. **κ de Cohen** humain–agents (pondéré et non pondéré), entre humains (H1–H2 sur les éléments lus par les deux), avec l'accord observé, la
   sensibilité et la spécificité par classe (§ 4.4). Intervalle du κ : bootstrap par grappes (10 000 rééchantillonnages, graine
   `cah-2012-analyse`, grappe principale du § 8).
4. **`ne_sait_pas`** : taux par lecteur ; l'estimateur principal les exclut ; **deux bornes de sensibilité** les comptent toutes en erreurs, puis toutes en accords
   (même chose pour les éléments « non tranchés » et pour l'élément de P1 sans texte).
5. **Effets de plan** : deff = n / n_eff, n_eff (§ 5), pour chaque estimation.

## 4. Estimateur

Pour un domaine D (un groupe, une classe) : **p̂_D = Σ_{i∈D} w_i e_i / Σ_{i∈D} w_i** (estimateur par les poids, § 4.2 ; équivalent à Σ_h N_h p̂_h / N quand le domaine
est l'ensemble). Les taux **non pondérés** sont donnés côte à côte (ce qu'a vu l'humain).

**Variance en grappes (CAH.Q14).** Linéarisation du rapport avec corrélation arbitraire à l'intérieur d'une grappe (estimateur de Liang–Zeger) :
scores u_i = w_i (e_i − p̂_D) / Σ_{i∈D} w_i ; totaux de grappe T_g = Σ_{i∈g∩D} u_i ; **V̂ = G/(G−1) × Σ_g T_g²**, G = nombre de grappes contenant au moins un
élément de D ; sans correction de population finie (prudent) ; V̂ indéfinie si G < 2. Les strates ne sont pas utilisées dans V̂ (conservateur).

## 5. Intervalles, taille effective (méthode fixée d'avance)

1. **Taille effective** n_eff = min(n, p̂ (1 − p̂) / V̂), n = nombre d'éléments du domaine ; deff = n / n_eff.
2. **V̂ retenue = la plus grande** des variances candidates du § 8 (éléments seuls, chaque grappe, grappes croisées si positive).
3. Si p̂ = 0 ou 1 (V̂ linéarisée nulle) : n_eff = n / (deff_Kish × (1 + (m̄ − 1) ρ)), deff_Kish = n Σw² / (Σw)², m̄ = n / (nombre de grappes de la grappe principale), **ρ = 0,25**
   (valeur d'essai haute du § 4.5 ; 0,10 est donnée en sensibilité).
4. **Intervalle bilatéral à 95 %** (z = 1,96) : **Clopper–Pearson** (loi bêta, paramètres réels k_eff = p̂ n_eff et n_eff) quand k = 0, k = n ou k_eff < 5 ; **Wilson**
   sur n_eff sinon (annexe C). Une cellule de moins de 5 éléments est rapportée telle quelle, sans fusion décidée après coup (§ 4.3).
5. **Contrôle de sensibilité** : bootstrap stratifié par grappes (10 000 rééchantillonnages, graine `cah-2012-analyse`) ; écart publié, sans effet sur le critère.

Vérifié contre le tableau du § 4.3 (Wilson et Clopper–Pearson reproduisent ses valeurs au dixième de point) et sur deux cas synthétiques calculés à la main
(`test_estimateur_en_grappes_*`).

## 6. Critère CAH.Q10 (décision de la propriétaire du 20/12)

> **Si la borne basse à 95 % du taux d'erreur sur les accords entre agents dépasse 5 %, on révise la consigne et on réannote. Les intervalles sont publiés
> même sans déclenchement.**

Écriture opérationnelle, **par campagne** : T = borne basse de l'intervalle bilatéral à 95 % du § 5 pour **p̂ du groupe « accord »**, contre la **référence finale**
du § 2, sur le palier réellement lu (15 % si cœur et extension le sont). **Déclenchement si et seulement si T > 0,05 (strictement).** Précisions fixées d'avance :

- « borne basse à 95 % » est lue comme la borne basse de l'intervalle **bilatéral** à 95 % (celui de l'annexe C, z = 1,96) : **lecture retenue et déclarée**
  (choix technique de l'orchestrateur du 20/12, JOURNAL.md entrée 7, point 2 ; ce n'est pas une décision de la propriétaire). La **lecture unilatérale** (z = 1,645 ; Clopper–Pearson
  à α = 0,10) est **rapportée à côté, sans jamais déclencher** (`borne_basse_unilaterale`, `declencherait_en_unilateral` de `<camp>_q10.json`).
- Le critère porte sur la référence finale. Les résultats de H1 seul (§ 3, point 1) sont publiés ; s'ils auraient déclenché alors que la référence finale non (ou
  l'inverse), l'écart est **rapporté** sans modifier la décision.
- Les éléments `ne_sait_pas` non résolus sont exclus de T ; si la borne de sensibilité « toutes en erreurs » dépasse 5 % alors que T non, c'est rapporté.
- Domaine vide ou un seul groupe de grappes (G < 2) : critère non évaluable, rapporté tel quel.
- Une campagne qui déclenche ne déclenche pas l'autre.

**Que faire au déclenchement.** « Réviser la consigne et réannoter » : les résultats obtenus sont **conservés et publiés** (règle permanente) ; la consigne révisée n'est
essayée que sur des éléments **hors échantillon** (pilote ou complément), jamais sur ceux-ci (§ 4.4) ; la décision déroge à § 3.5 (« on ne corrige pas la consigne d'après
les erreurs ») **parce que la propriétaire l'a décidée pour ce seul cas**. Les modalités de la réannotation (mêmes éléments ou tirage dans le complément par la même
méthode ; annotateur) ne sont pas fixées ici : elles se décident au déclenchement, sur la seule base du critère.

**Pouvoir du critère** (`tirage/pouvoir_q10.tsv` : binomiale à n_eff donné ; `tirage/pouvoir_q10_plan.tsv` : simulation sur le plan réel, 600 tirages, poids, grappes et estimateur du protocole,
erreurs indépendantes de taux uniforme sur les accords ; erreur-type de la simulation ≤ 0,02). Palier 15 % : P1 compte 102 accords lus (103 tirés, dont un sans texte), c5 38.
Si le taux vrai d'erreur sur les accords vaut 5 %, le critère se déclenche avec une probabilité de 0,03 à 0,05 pour P1 et de 0,01 à 0,04 pour c5 (binomiale, deff de 1 à 2 ; simulation : 0,03 et 0,005) ;
à 10 % : 0,40 à 0,58 (binomiale) ou 0,60 (simulation) pour P1, 0,10 à 0,33 (binomiale) ou 0,10 (simulation) pour c5 ; à 20 % : 0,96 à 1,00 pour P1, 0,55 à 0,90 (binomiale) ou 0,65 (simulation) pour c5.
**c5 ne permet pas de distinguer 5 % de 10 % d'erreur sur les accords** ; il ne détecte avec un bon pouvoir que des erreurs d'au moins 30 % environ (simulation : 0,94 à 30 %).
**Effet du minimum de 6 accords par cellule en c5** (mesure gardée) : à total égal (38 accords à 15 %), il double les accords `juste` (12 au lieu de 6) mais **réduit** le pouvoir du critère
agrégé, parce que les poids deviennent plus inégaux (deff de Kish des poids 1,33 au lieu de 1,02) : à 10 % d'erreur uniforme, 0,10 au lieu de 0,14 ; à 20 %, 0,65 au lieu de 0,75 (simulation sur le plan antérieur,
minimum de 3). Sur une erreur concentrée dans les accords `juste` (30 % contre 5 % ailleurs), la borne basse de la seule classe `juste` dépasse 5 % avec une probabilité de 0,54 au lieu de 0,25. Le critère Q10 porte sur
l'ensemble des accords : le gain porte sur la lecture par classe, pas sur le critère. Ce n'est pas corrigeable après coup (voir `LISEZMOI.md`, points ouverts).

## 7. Dépendances et traitement des grappes (CAH.Q14)

| campagne | grappe | définition | population : grappes, taille max | échantillon à 15 % : grappes, taille max |
|---|---|---|---|---|
| P1 | `lemme` | lemme français tel qu'écrit (§ 4.5) | 855, 3 | 137, 2 |
| P1 | `synset` | synset (identifié par sa glose et ses lemmes anglais, faute d'identifiant dans les sources) | 898, 2 | 138, 1 |
| c5 | `texte` | (langue, fiche, type de texte) = une description (161 textes pour 334 couples ; un texte porte jusqu'à 48 notations) | 161, 48 | 39, 5 |
| c5 | `famille` | **deux premiers caractères de la notation** (31 familles) | 31, 37 | 18, 10 |

Justification de la famille : Iconclass range une notation par division (1er caractère) puis groupe (2e) ; deux notations d'un même groupe (« 31 », l'être humain ; « 71 », l'Ancien Testament…)
partagent leur vocabulaire et leurs règles de lecture (parties du corps, personnages bibliques), donc, plausiblement, des erreurs corrélées (hypothèse du protocole, non mesurée). Les deux premiers caractères
sont la règle proposée par le contrat du 20/12 et retenue. Pour c5, le texte et la famille sont **croisés** : aucun des deux n'emboîte l'autre.

**Règle fixée d'avance** : la variance retenue est la plus grande de (a) élément seul (singletons), (b) chaque grappe en une voie, (c) pour c5 le croisement texte × famille
(V_texte + V_famille − V_intersection, Cameron–Gelbach–Miller 2011) quand il est positif. Les quatre sont publiées (`variances` de `estimer`). Effet de plan attendu avant tirage
(`tirage/dependances.tsv`, ρ de 0,10 et 0,25) : P1 négligeable (≤ 1,02) ; c5 : 1,03 à 1,08 (texte), 1,18 à 1,46 (famille). Avec peu de grappes (domaine « accord » de c5 : 38 éléments
dans une vingtaine de familles), la correction G/(G−1) et le plafond n_eff ≤ n sont la seule protection : l'intervalle reste une approximation, d'où la règle du plus grand V̂ et la
sensibilité ρ.

## 8. Limites déclarées

- Un humain n'est pas la vérité (§ 4.7) ; un accord humain–agents rassure sans prouver. Le dispositif A est biaisé vers les agents (§ 3.2) ; le troisième lecteur réduit ce biais sans le supprimer.
- La précision seule est mesurée (pas le rappel). Les consignes sont les consignes gelées (leurs défauts connus produisent des désaccords qui ne sont pas des erreurs d'agent).
- c5 : 12 accords `juste` (minimum de 6 par cellule) et aucun accord `indecidable` dans l'échantillon à 15 % (43 et 7 dans la population ; les 7 `indecidable` sont fusionnés avec `fausse`) : l'erreur sur les accords de classe `juste`
  (fausses précisions) s'estime avec un intervalle large (n = 12) ; celle des accords `indecidable` n'est pas estimable. P1 : 1 accord `indecidable` (fusionné avec `non`).
- Le κ est instable quand une classe domine (§ 4.4) : l'accord observé, la sensibilité et la spécificité par classe sont toujours donnés.
- Aucune vérification externe (littérature) n'a été faite pour les méthodes citées (Wilson, Clopper–Pearson, Kish, Liang–Zeger, Cameron–Gelbach–Miller) : à vérifier avant publication.

## 9. Programme d'analyse (`scripts/10_analyse.py`, `cah_resultats.py`)

Écrit le 20/12, **exécuté sur des feuilles synthétiques seulement** (`scripts/test_cah_resultats.py`) ; aucune feuille réelle n'existe. Usage :
`python3 -I scripts/10_analyse.py . CAMP DEST --h1 F… [--h2 F…] [--h3 F…] [--h4 F…] [--palier 10|15] [--bootstrap N]`.

- **Entrées et arrêts.** Les feuilles remplies sont hachées d'abord (`empreintes_entrees.json`), puis contrôlées : colonnes exactes de la liste blanche, valeurs permises (mêmes règles que le contrôle de réception :
  `cah_reception.py`), code d'annotateur égal au rôle, id connu et unique. **Arrêt, sans repli**, si un élément manque dans H1, si la sélection de H2 ou de H3 diffère de celle que la règle impose
  (H2 : contestés + 20 % de témoins ; H3 : éléments non tranchés), si H2 ou H3 a lu un doublon du retest, si H3 ou H4 est fourni sans H2, si l'extension n'est lue qu'en partie. Le palier (10 % ou 15 %) est déduit
  de ce qui est lu : cœur seul = poids de 10 %, cœur + extension = poids de 15 % (`08_feuilles_h2.py` et `09_feuilles_h3.py` acceptent `--palier 10`).
- **Sans H2** : résultats de H1 seul, critère Q10 **non évaluable**. **Avec H2 sans H3** : les éléments à départager restent « non tranchés » (référence = agents par la règle), la référence est **déclarée incomplète**
  et les bornes de sensibilité les comptent en erreurs.
- **Tableaux** (`<camp>_*.tsv`) : éléments (lecture de chaque lecteur, référence, statut) ; H1 seul et référence finale par domaine (accords, adjudiqués, ensemble, chaque classe, chaque classe des accords) avec taux non pondéré et
  pondéré, intervalle, méthode, n_eff, deff, variance retenue, unilatéral, ρ = 0,10, bootstrap, bornes de sensibilité ; matrices de confusion (effectifs et somme des poids) ; κ pondéré et non pondéré (H1 et référence finale
  contre les agents) avec bootstrap par grappes, accord observé, sensibilité et spécificité des agents par classe ; test-retest de H1 (accord brut, κ, accord sur la spécificité en c5 ou le motif en P1) ; H1–H2 (accord brut, κ, **α de Krippendorff
  nominal**, § 4.4) ; `ne_sait_pas` par lecteur ; estimande secondaire de c5 (poids × `poids_c5`, descriptif) ; `<camp>_q10.json` ; `resultats_<camp>.md`.
- **Bootstrap** (§ 4.3, 10 000 rééchantillonnages, graine `cah-2012-analyse`) : pour un taux, **stratifié** par cellule du plan, grappes de la grappe principale rééchantillonnées dans chaque cellule, poids conservés
  (la corrélation entre cellules d'un même texte n'est pas reproduite : intervalle de contrôle, optimiste dans ce cas) ; pour le κ, grappes de la grappe principale rééchantillonnées sur tout le domaine.
- **Non couvert** : la comparaison du motif (P1) et de la spécificité (c5) avec ceux des agents, car la population et la clé ne portent que l'étiquette finale ; la seconde lecture de H3 (F-22 (b)) ; la publication
  groupée P1 + c5 (jamais regroupées, § 3).
