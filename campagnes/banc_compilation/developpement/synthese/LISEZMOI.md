# Synthèse quantitative de l'adjudication du banc de compilation (développement, lots 01 à 10)

Mesure seule. Tout vient de `adjudication/arbitrage/lot_NN/decisions/` (470 décisions, 893 points), de `adjudication/correspondance_xy.tsv`
(levée de l'anonymat X/Y), de `lots/cle_lots.tsv`, du relevé (`adjudication/releve/`), des bilans des arbitres et des errata. Rien n'est modifié.
`adjudication/second_arbitre/` n'est pas ouvert (contrôle en cours, non intégré).

- **Outil** : `outils/banc_compilation/synthese_adjudication.py` (branche du banc ; Python, bibliothèque standard ; tests : `tests/test_synthese_adjudication.py`).
  Justification du langage : outillage de mesure du banc, déjà en Python (comme `adjudication/outil/preparer_adjudication.py`), indépendant du moteur ; aucune connaissance construite.
- **Relance** : `python3 -I synthese_adjudication.py [--donnees RACINE] [--entrees DOSSIER] [--sortie DOSSIER]` (déterministe).
- **Entrées écrites à la main** (`entrees/`, avec leur source) : `complements_bilans.tsv` (accords rouverts et dépendances que les bilans listent sans que la décision le dise),
  `errata_unites.tsv` (unités touchées par E-4, E-7, E-8, E-9, E-10), `controle_bilans.tsv` (comptes des bilans, pour contrôler la détection et pour l'ancrage manuel).
- **Cinq mesures distinctes** (décision de la propriétaire, 15/12) : accord inter-annotateurs, justesse des annotations, qualité des connaissances lexicales, fidélité de la compilation, précision de l'indexation.
  Cette synthèse ne porte que sur les deux premières. Les κ sont rappelés de `lots/accord/`, non recalculés ; la justesse vient des classements de l'adjudication. Les 4 % / 10 % de base de l'indexation libre ne sont pas concernés.

## Fichiers

| fichier | contenu |
|---|---|
| `SYNTHESE.md` | le rapport : périmètre, κ rappelés, causes, justesse, par annotateur / langue / lot / construction / famille, résiduels, conservation, limites |
| `points.csv` | une ligne par point de décision (893) |
| `points_incertains.csv` | les points dont la cause est incertaine, avec la raison |
| `unites.csv`, `unites_non_tranchees.csv` | les 470 unités décidées ; les 2 unités non tranchées (207485a9, 7195d83c), hors de tous les taux |
| `synthese_{langue,lot,division,sous_famille,construction_directe,construction_exposition,cause,classement,type_point,dependance}.csv` | effectifs, taux d'erreur, causes, proportions et IC de Wilson 95 % |
| `synthese_annotateur.csv` | justesse par annotateur (points jugés / fautifs, fiches entièrement justes, trois lectures) |
| `croise_langue_cause.csv` | langue × cause |
| `justesse_points.csv`, `justesse_fiches.csv` | taux globaux, en variantes |
| `kappa_existants.csv` | κ des lots 01 à 10 et des dix lots (rappel) |
| `ancrage_par_lot.csv`, `controle_contre_bilans.csv` | ancrage (bornes mécaniques et pointage manuel des arbitres) ; accords rouverts calculés contre les bilans |
| `conservation.txt` | vérification des empreintes SHA-256 |

## Colonnes de `points.csv`

`lot`, `id_unite`, `notation`, `langue` ; `division` (premier chiffre de la notation Iconclass), `sous_famille` (deux premiers caractères) ;
`point`, `type_point` (`constructions`, `cN.fonctions`, `cN.etendue`, `lN.phi`, `lN.representabilite`, `marquage:eN`, `ambiguite`, `lectures`) ;
`constructions_point` (déclencheurs D1 à D13 en jeu quand le point porte sur une construction) et `constructions_unite` (déclencheurs des constructions de la fiche adjugée) ;
`classement` ; `erreur_de` (fiche anonyme X ou Y) et `annotateur_fautif` (désanonymisé, préfixe `ann_` : l'annotateur « X » du lot 09 est `ann_X`, distinct de la fiche X) ;
`regles` (R-n du champ), `regles_A` (A<n>-k du motif, O-13), `fonde_sur` (`texte` ou `regle`, O-11) ;
`accord_rouvert` (`oui`, `non`, `incertain` ; O-9, O-4, O-14), `o10_cite` (le motif cite O-10) ;
`dependances` (question ouverte, dépendance forte : `O-15`, `O-17`, `sorte_nom_action`, `implique_6`, …), `dependances_heuristiques` ;
`point_sorte` (O-8), `point_marquage` ; `ancrage` (`oui`, `non`, `indetermine` ; voir ci-dessous) ; `retenue` ;
`erratum_unite` ; `cause`, `causes_candidates`, `cause_incertaine`, `raisons_incertitude`.

## La règle de classement des causes

Déterministe : la première règle qui s'applique fixe la cause. Elle lit les champs de la décision (`point`, `classement`, `decision`, `valeur_X`, `valeur_Y`, `valeur_premiere`, `motif`, `regles`) et les entrées de `entrees/`.

1. **`erreur_ressource`** : le motif ou la décision cite un défaut de ressource comme raison (un des errata E-4, E-7, E-8, E-9, E-10 ; « défaut de ressource » ; « libellé/parent fautif ou erroné »), et ne dit pas qu'il est sans effet (« n'entre pas dans la décision », « n'est pas utilisé »).
   Un point d'une unité d'erratum dont le motif ne dit pas qu'il en dépend n'est **pas** classé ici : il garde sa cause normale et il est listé incertain (`erratum_unite`). Les bilans disent d'ailleurs qu'un défaut de ressource est sans effet sur le classement.
2. **`limite_langage`** (classements `erreur_annotation` et `erreur_des_deux` seulement ; guide d'annotation § 7.2 et § 7.3) : le point est un désaccord de représentabilité (`lN.representabilite`), ou la décision ou une valeur (X, Y, première) porte une marque de limite :
   `non_representable` / « non représentable », une limite `L1` à `L9`, « élément autre », « hors du langage ». Une marque présente dans le motif seul ne suffit pas (incertain : `limite_dans_le_motif_seul`).
3. **`interpretation`** : classement `intrinseque` ou `desaccord_de_forme` (GUIDE_ADJUDICATION § 4.1 et § 4.2) ; ou dépendance **forte** à une question ouverte (O-15 rôles patient/theme, O-16, O-17 portée de R-9, O-18 lettres doublées FF,
   sorte d'un nom d'action écrit comme référent, lecture de « implique » au § 6). Dépendance forte : le motif cite O-15, O-16, O-17 ou O-18, ou le point est listé au tableau `complements_bilans.tsv` d'après un bilan d'arbitre.
4. **`erreur_annotateur`** : les classements `erreur_annotation` et `erreur_des_deux` qui ne relèvent d'aucune règle précédente. Cette catégorie ne dit pas que la fiche était « fautive d'après le texte seul » : voir `fonde_sur` (O-11).

Une construction est dite « en jeu » par : pour `constructions`, les D<n> cités dans les valeurs et la décision ; pour `cN.fonctions` et `cN.etendue`, la construction cN, appariée par le relevé (`fonctions_differentes`) ou, à défaut, lue dans les fiches X, Y et adjugée ; pour les autres points, aucune (la colonne `constructions_unite` donne le contexte).
La cause n'est pas la fiche fautive : celle-ci vient du classement de l'arbitre (`erreur_de`).

### Points de cause incertaine (listés dans `points_incertains.csv`, non forcés)

| raison | sens | points |
|---|---|---|
| `erratum_unite` | unité touchée par E-4, E-7, E-8, E-9 ou E-10 ; le motif ne dit pas si le point dépend du défaut | 29 |
| `dependance_heuristique` | R-7 ou R-20 cités, patient et theme opposés, sans mention de O-15 : peut-être un point de rôle | 8 |
| `fonction_autre` | fonction `autre` d'un D1 : limite de la liste des fonctions du guide, non du langage des requêtes | 7 |
| `limite_dans_le_motif_seul` | une limite L<n> ou « non représentable » dans le motif seulement | 4 |
| `accord_rouvert_incertain` | unité 92L211 (lot 01) : le bilan dit qu'un des trois points `erreur_des_deux` est un accord rouvert, sans dire lequel | 3 |
| `ressource_citee_sans_effet` | le motif cite E-4 pour dire qu'il n'entre pas dans la décision (25F72(SQUID)) | 1 |
| `causes_concurrentes` | limite et question ouverte à la fois (71Z21) | 1 |

Un point peut avoir plusieurs raisons ; 51 points au total. Les errata E-3 (clé du schéma) et E-6 (lettre doublée à un seul parent) ne sont pas dans la règle : ils ne sont pas des défauts de la ressource de la liste demandée.

## Autres définitions

- **Accord rouvert** (O-9, O-4, O-14) : classement `erreur_des_deux` ou `desaccord_de_forme`, et le motif ou la décision dit « rouvert », « venue par O-4 » ou cite O-14, après retrait des négations (« non rouvert », « n'est pas rouvert » : O-10, O-9). Complété par les bilans (`complements_bilans.tsv`) pour 47F (lot 03) et le lot 01 (pilote, avant O-9).
  Contrôle : 54 points sûrs + 3 incertains ; les comptes des bilans sont retrouvés lot par lot, sauf le lot 01 (3 sûrs + 3 incertains pour 4 attendus). Les accords rouverts ne mesurent pas la justesse des accords en général (O-9).
- **O-10** : les accords contraires à une règle née après eux ne sont pas rouverts, donc pas des points ; ils sont listés dans les bilans. `o10_cite` marque les 7 points dont le motif les mentionne.
- **Point de sorte** (O-8) : la mention « point de sorte » dans la décision ou le motif (106 points ; retrouvé à l'identique des bilans pour les lots 01, 06, 08, 10).
- **Ancrage** (GUIDE_ADJUDICATION § 6) : la colonne `ancrage` est mécanique, et **n'est pas** le pointage manuel des arbitres. `oui` : `premiere_differe` faux sur l'unité, ou retenue = lecture première, ou valeur retenue ou décision écrite comme la lecture première ; `non` : lecture nouvelle ; `indetermine` : le reste. `ancrage_par_lot.csv` donne les bornes et le pointage manuel des bilans (714 / 892 = 80,0 %).
- **Justesse** : un point est « en erreur » si son classement est `erreur_annotation` ou `erreur_des_deux`. Points jugés d'un annotateur : tous les points adjugés des unités de son lot (chaque point juge les deux fiches). Une fiche est entièrement juste si aucun point ne la désigne fautive. Le taux est **conditionnel au désaccord** (les 521 unités sans désaccord ne sont pas adjugées).
  Variantes : tous les points ; hors marquage ; texte du guide seul (O-11) ; hors accords rouverts.
- **IC** : Wilson à 95 %, z = 1,96, sur la proportion du groupe.
- **Constructions** : deux tableaux, qui ne s'additionnent pas : (a) points qui portent sur une construction, (b) exposition (tous les points des unités dont la fiche adjugée contient la construction).
- **Unités non tranchées** (207485a9 O-18 ; 7195d83c « tournament ») : aucune décision, aucun défaut retenu par défaut ; comptées à part et sorties de tous les taux.
- **Conservation** : `conservation.txt` ; équivalent de `sha256sum -c` pour `lots/annotations_initiales/`, `lots/` et `adjudication/`.
