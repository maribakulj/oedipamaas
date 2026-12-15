# Bilan de NOYAU 0.4 (directive du 06/12 ; état au 08/12, complété les 14 et 15/12)

Ce bilan répond à la directive du 06/12 : il dit ce qui fonctionne, ce qui reste bloqué, les prochaines étapes et les décisions à prendre.

Toutes les mesures portent sur les bancs de **développement** (216 cas, 1 494 textes : 751 fr, 743 en). Aucune référence scellée ni le jeu indépendant n'ont été ouverts. Les mesures anciennes sont conservées.

Code mesuré : `claude/noyau-0-4` au commit 6f09031 (PR 31, CI verte).

## 1. Ce qui fonctionne

### Les fusions et l'infrastructure

- **Fusions de la directive.**
  - #27, #28 et #29 sont fusionnées. T1/T2 est conservé comme base historique gelée.
  - Le K de la tranche verticale reste une infrastructure d'essai. `--k-essai` est obligatoire, et chaque résultat marque le statut d'essai.
- **PR 31** (`claude/noyau-0-4` → `main`, non fusionnée).
  - Elle reprend la PR 30 : CI de chaîne complète sur un jeu de ressources redistribuables.
  - CI GitHub verte (`tests` et `chaine-complete-sur-extraits`).
  - Suite complète en local : 621 réussis.
- **Chaîne de la base.** Elle a trois maillons (`libelles_lus`, `definitions_index`, `requetes_index`), chacun portant l'empreinte du code et des entrées. Un maillon périmé est refusé (`index_perime`, code 2), sans repli. La chaîne se reconstruit par un seul script.

### La sûreté

Elle est mesurée, configurations c1 à c5, fr / en :
- **Aucune conclusion inconditionnelle** ne vient d'une connaissance proposée ou contestée.
  - Les `etablie` de 6f09031 sont un sous-ensemble strict de ceux de 3eccd53.
  - En français : 0 `etablie` dans toutes les configurations.
  - En anglais : 4 en c2 à c5, tous dc-017.
- **Conclusions dites fausses par la référence de développement.**
  - Il ne reste que dc-017#2 (en, `etablie`), par le nom propre `COLOSSEUM`, l'objet de la tranche 2.
  - Les conditionnelles dites fausses passent de 2 à 0 grâce à R-ANT (§ 3).
- **Les preuves.** Aucune hypothèse ne disparaît, aucune preuve ne mêle des hypothèses incompatibles, et le vérificateur contrôle tout.
  - Sur 1 908 faits relus (étude des hypothèses), il y a 0 violation.
  - Oracle et différentiels : 0 désaccord, sur 1 500 et 1 000 cas.
- **Les mutants de K** sont vérifiés (11 survivants traités ; 433 tests de mutants).

### La couverture (condition suffisante, 1 494 paires)

`ehs` = `etablie_sous_hypotheses`.

| config | fr `etablie` | fr `ehs` | en `etablie` | en `ehs` |
|---|---|---|---|---|
| c1 (K historique + d30) | 0 | 20 | 19 | 10 |
| c2 (K historique) | 0 | 20 | 4 | 25 |
| c3 (K vertical, attestées seules) | 0 | 0 | 4 | 17 |
| c4 (K vertical, complet) | 0 | 0 | 4 | 17 |
| **c5 (K Iconclass, complet)** | **0** | **18** | **4** | **25** |

- **Le français.** Il était vide avec le K vertical. Avec le K Iconclass, il retrouve le niveau du K historique : 18 conclusions conditionnelles, dont aucune n'est dite fausse par la référence.
- **Omissions proprement dites** (fr / en) :
  - c5 : 250 / 238 ;
  - c1 et c2 : 248 / 238 ;
  - c3 et c4 : 261 / 245.

  Les causes sont détaillées dans `mesure_noyau04_6f09031/synthese_tableaux.md`.
- **Évolution par rapport à `attestees_seules` et au K historique.** Voir les mesures 3eccd53 et 6f09031 (`evolution_par_paire.md`).

### Les performances

L'investigation instrumentée a trouvé que le chargeur de K recalcule la vue, comme le veut la spécification, avec un compilateur quadratique. La correction ne change aucune garantie, et les K produits sont identiques octet pour octet.

| | avant | après |
|---|---|---|
| construction du K Iconclass | 53 min | 18 min |
| chargement du K Iconclass | 38 min, pic 6,6 Go | 1,7 min, pic 2,7 Go |
| mesure c5 (1 494 paires) | 45 min | 3 min |

## 2. Ce qui reste bloqué

1. **La sélectivité et la qualité des hypothèses du K Iconclass** (décision A, § 4).
   - En moyenne, 257 codes conditionnels sont conclus par texte positif français, et 70 par texte anglais.
   - Ils **ne discriminent pas** : les textes négatifs en reçoivent autant (243 en français), et 68 % des codes d'un positif se retrouvent dans son négatif.
   - La cause est la largeur de l'espace d'hypothèses : environ 8 sens supposés par mot français, multipliés par les chaînes d'hyperonymie hypothétiques, et 92 % des codes conclus sur une seule condition.
   - 55 % des sens employés dans les preuves françaises sont absurdes (chutes Angel pour « ange », pièce d'échecs pour « chevalier »).
   - Ces conclusions sont honnêtes, puisqu'elles sont conditionnelles, mais en l'état elles ne sont pas exploitables pour produire des données.
   - **Précision mesurée le 14/12** (point 2 de la séquence ; `bancs_phase1/v3/precision_codage_libre/RESULTATS.md`).
     - Méthode : 100 couples (texte, code) par langue, tirés sur le moteur fusionné, puis double annotation à l'aveugle (κ 0,94) et adjudication de 6 désaccords.
     - Précision = juste / (juste + fausse) :

       | strate | fr | en |
       |---|---|---|
       | S1, appui lexical direct, vue (c) | 42,5 % [28,5 ; 57,8] | 42,5 % [28,5 ; 57,8] |
       | S2, le reste | 3,3 % [0,9 ; 11,4] | 6,7 % [2,6 ; 15,9] |
       | estimation pondérée par la population | 4,5 % [0,1 ; 8,9] | 10,3 % [4,4 ; 16,2] |

     - La vue (c) est nettement meilleure que le reste, et pas seulement plus concise. Pourtant, plus de la moitié de ses codes sont faux : l'appui lexical direct ne vaut pas plausibilité.
     - Les points de protocole relevés par l'adjudicateur (frontière fausse/indécidable, parties du corps, codes résiduels) déplacent S1 entre 40 et 45 % ; ils ne changent pas la conclusion.
     - Limites : bancs de développement, annotateurs agents d'un même type, S1 perceptible dans les feuilles.
   - **Diagnostic des sens témoins (X7.1, développement, 14/12** ; `bancs_phase1/v3/diagnostic_x71_dev/RESULTATS.md`).
     - Méthode : appuis de toutes les preuves des 200 codes ci-dessus, double annotation à l'aveugle (κ 0,57 à 0,88), 82 désaccords adjugés.
     - Répartition des appuis (lecture prudente, puis indulgente) :

       | langue | sens que le mot n'a pas (E1) | sens réel, hors contexte (E2) | corrects |
       |---|---|---|---|
       | fr | 70 % (58 %) | 20 % (30 %) | 9 % |
       | en | 3 % | 69 % | 24 % |

     - **En français, la priorité est la lexicalisation de K** (rattachement des lemmes français aux synsets par DBnary et WOLF), et non le contexte. Le critère d'arrêt de X7.1 est atteint ou frôlé en français.
     - **En anglais, le contexte est le levier** : 77 % des codes faux ne tiennent qu'à des sens hors contexte.
     - **L'a priori iconographique (E3) sépare nettement** les appuis corrects (53 sur 54 jugés iconographiques) des appuis erronés (environ deux tiers jugés non iconographiques).
     - Codes justes atteints par une mauvaise raison : 12 codes justes sur 19 en français et 8 sur 21 en anglais n'ont aucune preuve saine. Une correction peut aussi en faire perdre : ce sera à mesurer.
     - Conséquence pour la préférence par rang de traduction : en français, le rang vient des mêmes traductions DBnary que les défauts E1, donc son effet y est vraisemblablement limité. C'est à mesurer (M1), pas une conclusion.
   - **Cause des défauts E1 en français (étude du 14/12** ; `/home/user/donnees/etudes/lexicalisation_fr_1412/ETUDE.md`).
     - Démontré : la règle `pivot_traduction_anglaise_0_1` de K rattache un lemme français à **tous** les synsets dont un lemme anglais a la clé de la traduction DBnary (8 290 paires sur 8 290) ; le sens source de la traduction n'est pas utilisé.
     - Observé : 81 % des éléments E1 ≠ oui ont un appui DBnary, presque tous par un lemme anglais polysémique (sceau → *seal* le phoque, livre → *pound* le martèlement). La traduction est juste ; c'est le synset visé qui est un autre sens du mot anglais. L'accord DBnary + WOLF ne suffit pas (23 éléments sur 53 restent E1 ≠ oui).
     - Échelle : 6,4 sens par lemme nominal français contre 2,4 en anglais ; une traduction engendre en moyenne 3,08 synsets.
     - Aucun critère strict n'est gratuit : retirer les couples DBnary seuls écarte 60 % [49-70] des E1 = non mais retire 49,7 % des couples nominaux de K. Les 152 éléments ne sont pas un échantillon de K : aucune précision de K n'est démontrée.
     - Les options (D-ter) sont à décider ; aucune n'est appliquée.
2. **Les noms propres et les identifiants individuels** (tranche 2) : dc-017#2.
3. **Les omissions.** Ce sont les paires que la référence de développement dit `etablie` et que le moteur n'établit pas.
   - En c5, sur 261 paires en français et 257 en anglais : 11 et 16 deviennent conditionnelles (elles ne sont pas omises,
     seulement non certifiées) ; il reste **250 omissions proprement dites en français et 238 en anglais**.
   - S'y ajoutent 148 et 152 codes que la référence dit `etablie_sous_hypotheses` et que le moteur ne conclut pas.
   - Causes des 250 et 238 omissions en c5. L'attribution est littérale (`mesure_noyau04_6f09031/scripts/analyser.py`) :
     la première règle qui s'applique donne la cause.

     | cause | règle d'attribution | fr | en |
     |---|---|---|---|
     | compilation | la requête n'est pas compilée en entier (construction non prise en charge) | 162 (65 %) | 143 (60 %) |
     | mixte | plusieurs atomes manquent, avec des causes différentes | 42 (17 %) | 32 (13 %) |
     | lexicalisation | un mot candidat de la bonne sorte n'a aucun sens dans K | 19 (8 %) | 34 (14 %) |
     | connaissances | les mots ont des sens, mais aucun n'atteint le type de la requête | 11 (4 %) | 10 (4 %) |
     | lecteur | aucune assertion candidate de la bonne sorte dans le graphe du texte | 7 (3 %) | 5 (2 %) |
     | représentation | aucun atome manquant (identité, structure de la requête) | 1 | 10 (4 %) |
     | non attribuée | aucune des règles ne s'applique | 8 (3 %) | 4 (2 %) |

   - Ces causes sont inchangées depuis 3eccd53, et R-ANT ne les modifie pas. La compilation domine : c'est le principal
     levier de couverture, avant la lexicalisation (surtout en anglais) et les connaissances.
   - Limite : l'attribution est littérale et sa sensibilité dépend de la règle. La lecture « stricte » d'`analyser.py`
     (tous les candidats sans sens) peut déplacer des omissions entre lexicalisation et connaissances ; elle n'est pas
     chiffrée ici.
4. **Les autres index de la base** n'ont pas de contrôle de fraîcheur : `alternatives`, `cadres`, `cles`, `gabarits`, `lexique`, `propres`, `sujets`, `ressources`, `iconclass`, `wordnet`. Leur code producteur a changé depuis leur production (inventaire : `integration_noyau04/inventaire_base_fraicheur.md`). Ce point est à traiter, comme la chaîne principale.
5. **Le temps sur les textes longs.** En c5, 8 textes français sont encore interrompus par le délai de 300 s.

## 3. Ce qui a été fait depuis la qualification du 07/12

- **R-ANT, l'événement antérieur** (décisions de l'orchestrateur : `bancs_phase1/v3/diagnostic_co022/DECISION_R_ANT.md`).
  - La règle :
    - un événement que la grammaire dit antérieur reçoit la nouvelle modalité `anterieur` ;
    - les marques sont : participe composé (`having`, `ayant`), plus-que-parfait, passé antérieur, infinitif passé, subordonnée `after` / `après` hors présent fini ;
    - un tel événement ne fonde plus une condition d'événement figuré et n'est jamais nié ;
    - l'invariant exact : la règle ne crée aucun appui, elle retire du moment figuré les appuis des événements antérieurs.
  - Effet : 3 paires reviennent à `inconnue` (co-022#0, sa-015#2, mn-012#3), et aucun autre changement.
  - Les définitions qui contiennent un événement antérieur deviennent non prises en charge : 269 couples (notation, langue) sur 81 390 (fr 157, en 112). C'est une perte assumée, en attendant `ancrage/2`.
- **K.**
  - Les termes non clos sont refusés par le lecteur ; c'était un défaut antérieur, trouvé par la revue.
  - Le K Iconclass a été reconstruit sur des graines régénérées, à partir de la chaîne reconstruite.
- **CI.** La chaîne complète est adaptée à 0.4. Le K de CI déclare un périmètre restreint. Un test qui dépend de données hors dépôt est sauté explicitement sur le runner.

## 4. Décisions de la propriétaire

### A. Classement et filtrage des hypothèses, présentation des codes

C'est un arbitrage scientifique nouveau. Mesures : `bancs_phase1/v3/etude_hypotheses_kic/` et `etude_selectivite_c5/`.

| option | effet mesuré sur c5 |
|---|---|
| (a) garder tout, sans classement | 257 codes par texte en fr ; aucune discrimination |
| (b) ordonner les preuves par rang de traduction cumulé | **corrigé le 14/12** : ordonner les preuves que le moteur émet ne change rien (0 conclusion fr sur 19 dont la première preuve n'ait que des sens plausibles, comme aujourd'hui) ; 16 sur 19 est une borne observée sur des preuves **non émises**, qui prennent un autre sens témoin, et dont l'accès à coût d'hypothèses égal n'est pas établi. Le 08/12, ce bilan présentait à tort 16 sur 19 comme l'effet du simple réordonnancement. |
| (c) **présentation** : ne montrer que les codes dont le type de la requête est un mot du texte, tout le reste restant conservé | 7,7 codes par texte en fr, 7,3 en en ; les notations visées conservées sont exactement celles de c4 |
| (d) filtre de vérité sur le rang de sens (≤ 1 / ≤ 3) | 62 ou 109 codes par texte ; perd 9 ou 6 conclusions jugées justes |
| (e) filtre de provenance (exclure WOLF ou DBnary) | inefficace : 234 ou 160 codes par texte |

(c) ne change aucune conclusion : elle touche la présentation. (b), pour avoir un effet, doit changer le choix du sens témoin dans le noyau (§ D) ; son équivalence avec l'historique reste à établir, en calcul complet comme sous budget et délai. (d) et (e) changent ce qui est conclu.

### B. Chargeur de K (pistes B)

- Un cache de la vue chargée, indexé par l'empreinte de `k.pl`, rechargerait en 6,5 s au lieu de 100 s. Le cache n'étant pas authentifié, la vérification contre une altération à empreintes recalculées serait déplacée.
- Ne plus recalculer la vue au chargement ferait disparaître cette garantie.
- Aucune des deux n'est nécessaire aujourd'hui.

### C. Antériorité (R-ANT), suites

- **Une contradiction entre bancs.** La référence de développement dit `ecartee` pour co-022#0 et sa-015#2, tandis que les cas et la règle disent `inconnue` (monde ouvert, D3 du 29/11). La référence n'a pas été modifiée.
- **D1 (b).** Faut-il aussi marquer le parfait présent (`has danced`, `a dansé`) ? Le banc ne départage pas.
- **D5 et D6.** `être` + participe ; `after` / `après` + présent : non marqués aujourd'hui.
- **Le langage d'annotation des bancs.** Faut-il permettre `anterieur` aux annotateurs ? Il exprime déjà l'ancrage.

### D. Décisions du 14/12

- **Fusion.** PR 31 fusionnée comme version expérimentale du moteur ; PR 30 fermée. Pas de cache du chargeur (B) ; R-ANT
  conservée, co-022#0 et sa-015#2 à réadjuger indépendamment (C).
- **Usages de la sortie** (vue (c)) : `certifie`, `appui_lexical_direct`, `exploratoire` (et `hors_usage`). Le mot
  « plausible » est réservé à une future sélection contextuelle évaluée indépendamment. La vue (c) n'est jamais le seul
  accès aux conclusions (`docs/USAGES_SORTIE.md`).
- **Classement (b), option 1 sous conditions.** Une politique de préférence entre preuves admissibles, dans le noyau, en
  Prolog : configurable, déterministe, documentée, versionnée. Le départage historique est la baseline reproductible ; le
  rang de traduction cumulé (index DBnary + WordNet, sous contrôle de fraîcheur) en est une première implémentation
  expérimentale, pas une règle sémantique. Garanties : la préférence ne change ni la validité, ni le coût, ni la
  certification, ni la négation, ne supprime aucune hypothèse et n'écarte aucune interprétation. Mesures avant et après,
  rejeu complet de c5 ; le critère de minimisation n'est pas modifié pour retrouver les 16 cas de l'étude
  (`docs/POLITIQUE_PREFERENCE.md`, en conception).
- **CI.** Une version de référence fixée et reproductible, et une vérification de compatibilité avec les versions récentes
  de SWI-Prolog (après l'échec de `main` du 14/12 : SWI 11.0.3 refuse une coupure qui élague une table incomplète).
- **Sélection contextuelle des sens** (contexte, relations, pertinence iconographique, sans LLM à l'exécution) : étude
  menée en parallèle, sans attendre le classement par rang.

### D-2. Décisions du 14/12 (second message) : priorités et Q1

- **Q1, option (d) retenue.** Aucune attestation générale d'exhaustivité des inventaires de sens (WordNet ou autre) à ce
  stade. Trois propriétés indépendantes : l'exhaustivité d'un inventaire dans une ressource, la fidélité de la
  compilation d'une définition, la validité d'une preuve relativement au graphe, à K et à la requête compilée. Une
  meilleure compilation ne démontre pas l'exhaustivité. L'exhaustivité ne s'atteste jamais pour augmenter le nombre de
  codes certifiés. Retour à Q1 après la qualification de la compilation, par une étude des conditions où une déclaration
  d'exhaustivité est défendable. La simulation actuelle est conservée comme contre-épreuve diagnostique.
- **Q1-bis : révision ciblée.** La règle « "," et "and" = union de classes » est remise en question, sans la remplacer par
  une règle générale de conjonction. Les fonctions de la coordination sont à distinguer (énumération taxonomique,
  variantes, coordination d'entités, composition de scène, relations entre personnages, personnages et objets,
  possession et parenté, personnages et événements, rôles et apparences, références textuelles, ellipses). Ce qui ne se
  représente pas fidèlement est signalé partiel ou non pris en charge ; jamais de condition suffisante affaiblie.
  Révision de FONDEMENTS.md après étude des constructions.
- **Trois chantiers scientifiques en parallèle :** A. fidélité sémantique de la compilation Iconclass (prioritaire :
  inventaire des règles, typologie des pertes, fréquences fr/en, divergences entre langues, notes et hiérarchie, banc
  indépendant, contre-exemples ; statut `compilee` à redéfinir selon cinq niveaux : réussite syntaxique, fidélité,
  conservation des contraintes, validité comme condition suffisante, qualification empirique) ; B. lexicalisation et
  alignements de K, surtout en français (erreurs des ressources contre erreurs des règles de K ; aucune ressource retirée
  en bloc si le défaut se localise) ; C. désambiguïsation par occurrence et pertinence iconographique, surtout en anglais
  (définition, protocole, indépendance et non-circularité d'E3 ; généralisation à des descriptions nouvelles).
- **Corrections conservatrices validées :** signaler partielle toute compilation dont une perte sémantique est démontrée.
  Les changements des fondements, du langage ou des critères de certification passent par un arbitrage argumenté.
- **Mesures centrales :** la précision du codage libre (4,5 % fr, 10,3 % en, pondérée) est la baseline de développement.
  Les effets des corrections de compilation se mesurent sur la précision, la couverture et le rappel, les codes
  conditionnels, les requêtes compilées, partielles et non prises en charge, la qualité des preuves, les erreurs par
  construction et par famille, les performances. **L'amélioration par abstention se mesure à part de l'amélioration de
  la capacité à compiler et à raisonner.** Une baisse des requêtes `compilee` est acceptable si la fidélité progresse.
- **Préférence :** revue et mesures M0 à M7 à poursuivre, y compris sous contraintes de recherche ; une plausibilité des
  preuves n'est pas une précision des codes tant qu'elle n'est pas mesurée.
- **CI :** une version de référence de SWI-Prolog fixée (11.0.0 si sa compatibilité avec les dépendances et la chaîne
  complète est établie), et une vérification de compatibilité avec les versions récentes (11.0.3). Le dépassement de
  délai de la PR 32 est documenté ; il ne justifie ni un délai plus long ni une désactivation.
- **Préférence de la propriétaire :** une couverture réduite mais maîtrisée plutôt qu'une couverture élevée sur des
  définitions affaiblies. Les résultats négatifs et les contradictions se conservent.

### D-3. Chantier A, premiers résultats et gel conservatoire (orchestrateur, 14/12)

Fondements de l'étude (architecte formel ; `/home/user/donnees/etudes/compilation_A_1412/fondements/` : TYPOLOGIE.md,
REVISION_FONDEMENTS.md, PROTOCOLE_BANC.md). Comptes heuristiques, à confirmer par l'inventaire empirique en cours.
- **Direction exigée pour la sûreté :** pour certifier, la requête compilée doit impliquer la lecture fidèle du libellé
  sous toute interprétation admissible. Une perte structurelle est fausse sous toute interprétation : ni les hypothèses
  de sens ni la supervaluation ne la rattrapent. La fidélité de la compilation est une condition préalable, distincte de
  la valeur, de la robustesse et du statut de certification.
- **Typologie : 17 pertes**, dont 13 rendent la requête trop permissive (union indue, relation, référent, rôle,
  événement, modificateur, nombre, portée perdus ; « X as Y » réduit à Y ; figuration changée en genre ; différence de
  subdivision perdue ; exclusion omise…), une trop forte (conjonction indue) et trois déformantes (référence textuelle
  prise pour un type, nom propre lu comme type, sens substitué). Six mécanismes du compilateur les produisent.
  1 572 notations sont `compilee` dans les deux langues avec des structures différentes : l'une au moins est infidèle.
- **Constat de sûreté :** dans c5, des requêtes `compilee` démontrablement plus faibles que leur libellé se déclenchent
  déjà (11D3 « Christ as adult » → `type(adult)` : 110 codes conditionnels ; 11D3281 « Christ as woman » → `type(woman)` :
  58 ; des `genre(portrait)` et `genre(représentation)`). Seules deux barrières les tiennent hors des codes certifiés :
  les hypothèses lexicales et l'absence de famille justifiée ; aucune ne porte sur la fidélité.
- **Gel conservatoire, décidé par l'orchestrateur :** aucune justification de famille et aucune attestation
  d'exhaustivité (Q1) avant les corrections conservatrices C1 à C9 et leurs tests. Ce gel ne retire rien ; il empêche
  qu'une décision ultérieure lève les deux seules barrières.
- **Corrections conservatrices C1 à C9** (liste fermée, validée par la propriétaire dans son principe) : chacune rend
  `partielle` (ou non prise en charge) une compilation dont la perte est démontrée par un critère écrit, avec une raison
  nommée, et n'ajoute aucune conclusion. En cours d'implémentation, avec 22 cas minimaux de contre-exemples écrits
  indépendamment ; effets à mesurer (abstention séparée du gain de capacité) avant fusion.
- **Arbitrages préparés pour la propriétaire** (A1 à A8 : formes positives des fonctions reconnues, statuts à cinq
  niveaux, libellés ambigus, sorte « suffisante par règle », rubriques thématiques et textuelles, sources de la lecture,
  condition nécessaire, Q1) : ils seront présentés avec les mesures de l'inventaire et des corrections, dans le bilan
  numéroté. Une contradiction entre documents est relevée : le principe « sûr d'abord » (décision du 24/11, en tête de
  `definitions.pl`) contredit la ligne « classe » de FONDEMENTS § 3.2.

### D-4. Chantier C, critère iconographique E3 : étude et premières décisions (orchestrateur, 14/12)

Étude : `/home/user/donnees/etudes/critere_iconographique_1412/ETUDE_CRITERE_ICONOGRAPHIQUE.md` (scripts et résultats à côté,
avec leurs empreintes). Toutes les mesures portent sur l'échantillon X7.1 qui a suggéré le critère : elles le décrivent et ne
démontrent aucune généralisation.

- **Le protocole d'X7.1 ne mesurait pas un E3 indépendant.** La consigne était une seule phrase, sans définition de « oui » ni
  exemple. Elle était posée après E1 et E2, avec le texte et le mot sous les yeux. Les justifications montrent trois lectures
  (représentable ; rare ou technique ; figuré). L'adjudicateur en a ajouté une quatrième, plus permissive.
- **« 53 sur 54 » est presque tautologique.** Un sens employé dans une description d'œuvre est, par définition d'E3, un sens
  qu'emploient les descriptions d'œuvres. E3 dépend fortement d'E2 en anglais (φ = 0,73). Le test de halo n'est pas
  concluant avec ces données. L'information utile est dans l'autre sens : 66 % des appuis erronés sont E3 ≠ oui.
- **Au niveau du code, le signal est faible.** Un code dont une preuve a tous ses appuis E3 = oui est faux dans 71 % des cas
  (contre 80 % pour l'ensemble).
- **En anglais, E3 recoupe le rang de sens WordNet.** Dans la strate de rang ≥ 2 (12 appuis corrects, 110 erreurs), E3 garde
  les 12 corrects et écarte 82 erreurs. C'est là qu'il apporterait quelque chose.
- **Aucun signal calculé n'approche le jugement humain.** L'AUC de l'E3 humain est de 0,83. Les signaux calculés font de 0,64
  à 0,70 (IC95 ± 0,10). Les moins circulaires, tirés de la structure de WordNet, sont proches du rang déjà en place. Les
  signaux tirés d'Iconclass sont les plus circulaires.

Décisions de l'orchestrateur, prises sans préjuger des questions de la propriétaire :

- **G0 est lancé en mode exploratoire** (≈ 600 jugements, sur le sens seul, par d'autres annotateurs). Les trois sous-critères
  (représentable, littéral, usuel) et le jugement global sont annotés séparément. D1 pourra ainsi se trancher sans réannoter.
- **Les signaux tirés d'Iconclass servent en diagnostic seulement,** avec exclusion de la lignée de la notation évaluée.
- **Les critères de succès C1 à C7 et les seuils d'abandon sont figés comme pré-enregistrement de développement.** Ils ne
  seront pas modifiés d'après les résultats.
- **L'invariant I8 est adopté :** une table E3 est sans effet sur l'ensemble des conclusions et des statuts. E3 n'entre jamais
  comme hypothèse, statut ou exclusion. Il découle des garanties du 14/12 sur la préférence.

Questions pour la propriétaire (détail au § 7 de l'étude) :

- **D1.** La définition d'E3 : (a) permissive (un emploi iconographique connu existe) ; (b) usuelle (représentable, littéral et
  couramment employé) ; (c) scindée, la fréquence étant laissée au rang de traduction ; (d) abandon du jugement humain au profit
  de signaux calculés.
- **D2.** Le statut de l'E3 humain : outil de développement ; référence d'entraînement d'un a priori calculé ; ou référence
  contraignante pour la préférence en production.
- **D3.** Les signaux d'Iconclass : interdits ; diagnostic seulement (état actuel) ; ou admis en production après G2.
- **D4.** L'ambition du plan : G0 seul ; G0 et G1 en anglais (≈ 3 000 jugements) ; ou le plan complet (≈ 10 000).
- **D5.** Ratifier, modifier ou refuser les critères C1 à C7 (figés provisoirement).
- **D6.** La part humaine de l'annotation : agents seuls ; 15 % d'humains ; ou humains seuls sur G0.
- **D7.** Les licences d'une table E3 dérivée (DBnary, fastText, WoNeF).

Recommandation de l'orchestrateur : D1 (b) ou (c) selon G0, D2 (a) puis (b), D3 (b), D4 (b), D6 (b).

**Résultats de G0 (exploratoire, 14/12 ;** `g0/resultats_g0.json`, `g0/NOTE_ORCHESTRATEUR.md`). 251 sens jugés seuls, sans
texte, par deux annotateurs isolés, puis adjudication à l'aveugle des 41 désaccords. Ce sont les sens mêmes qui ont suggéré
le critère : rien n'est généralisé.
- **Accord :** κ de 0,83 à 0,86 selon le sous-critère ; le critère C1 fixé d'avance est satisfait. L'accord entre deux agents
  du même modèle ne vaut pas justesse.
- **Effet du texte :** l'E3 global sur le sens seul s'accorde avec celui de X7.1 (κ = 0,72) mais dit « oui » moins souvent
  (37,6 % contre 44 % ; écart −6,4 points, IC95 [−10,8 ; −2,0]). Le critère C5 est satisfait.
- **Halo :** pas de signe. L'association avec E2 est la même avec ou sans texte (φ 0,605 contre 0,617).
- **« 53 sur 53 » ne tient pas sans le texte.** Sur les appuis corrects, l'E3 sens seul vaut « oui » pour 48 sur 53 (IC95
  [0,80 ; 0,96]) : 13 sur 16 en français, 35 sur 37 en anglais. Sur les appuis erronés, il écarte 203 sur 288 (70 %, contre
  66 % avec le texte).
- **Les sous-critères ne se valent pas.** « Usuel » est proche du global (κ 0,68 avec X7.1). « Représentable » et « littéral »
  disent « oui » bien plus souvent et suivent mal X7.1 (κ 0,49 et 0,18). La variante (c) de D1 (sans la fréquence) serait
  donc un autre critère que celui d'X7.1, non une reformulation.
- **La consigne a des défauts démontrés** (relevés par l'auditeur) : la portée de « sans référent visible » pour `litteral`,
  et la lecture de « et » dans la question d'origine (l'un ou l'autre, ou les deux).
- **Conséquence pour la préférence :** un filtre par E3 perdrait des appuis corrects (3 sur 16 en français). E3 ne peut donc
  servir que de clé d'ordre, conformément à I8, jamais d'exclusion.

### D-bis. Q1 (exhaustivité) et Q1-bis (compilation de « and »), préparées le 14/12

Détail : `docs/DECISION_Q1_EXHAUSTIVITE.md`.
- Attester l'exhaustivité des noms anglais de WordNet rendrait 972 codes c5 certifiés, et presque aucun en français.
- Leur précision observée n'est que de 59 % (13/22) : 73 % pour les requêtes à un seul type, 29 % pour les unions.
- La cause est la compilation. La règle « "and" = union de classes » rend « Christ and prayer » par `ou(christ, prayer)`, et une partie de l'intitulé se perd sous le statut `compilee`.
- Recommandation de l'orchestrateur : option (d), qualifier et corriger la compilation avant d'attester quoi que ce soit, ce qui suppose de trancher Q1-bis.

### D-ter. Lexicalisation française de K, préparée le 14/12

Détail : `/home/user/donnees/etudes/lexicalisation_fr_1412/ETUDE.md`, § 4. Options, sans choix :
- **O1.** Ne rien retirer ; porter dans K, pour chaque couple, sa classe de preuve (source, nombre de synsets du pivot, rang, casse, confirmations), lisible par une politique de préférence. Compatible avec le monde ouvert (le sens reste une hypothèse `lecture_sens`).
- **O2.** La règle de WOLF : un couple DBnary seul n'est retenu que si le lemme anglais est monosémique (47 % des couples nominaux retirés, 4,2 % des lemmes sans sens ; sur les 152 éléments, 48 E1 = non écartés pour 5 E1 = oui perdus).
- **O3.** Rattacher chaque traduction à son sens source puis au synset (à la manière de Bond et Foster 2013) : demande un alignement de sens déterministe qui n'existe pas encore.
- **O4.** Qualifier d'abord un échantillon aléatoire stratifié des couples de K, avant de choisir un critère.
- **O5/O6.** Lire de nouvelles ressources pour confirmer les couples (DBnary anglais, 29 wordnets OMW aux licences hétérogènes) : décision de la propriétaire (ressources nouvelles, licences).
- **O7.** Verbes et adjectifs (WOLF seul) : aucun critère n'a de support ; WoNeF est disponible mais sa licence est discordante.
Recommandation de l'orchestrateur : O4 puis O1 (classe de preuve portée par K, exploitée par la préférence et mesurée), O2 comme variante mesurée et non comme filtre définitif ; O5/O6 seulement après O4.

**Qualification des couples, jugement 1 gelé (chantier B, 14/12).** Détail :
`/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples/campagne/RESULTATS_P1.md`. L'échantillon compte 915 couples
(lemme français, synset) de K, en 11 strates. Chaque couple a été jugé par deux annotateurs isolés, à la question « le mot
français a-t-il ce sens dans cette catégorie ? ». Les deux annotateurs s'accordent sur 862 couples (κ 0,88). Les 92 désaccords
ont été tranchés à l'aveugle. Deux pilotes ont précédé la campagne, et la consigne a été gelée en v3.
- **Couples faux, K entier :** 56,6 % [53,5 ; 59,7]. Ce n'est pas une mesure du moteur : une preuve n'emploie qu'une petite
  part des couples, et le noyau porte ces sens comme hypothèses.
- **Par source :** les couples de DBnary seul sont faux à 81,6 % [76,6 ; 85,8], ceux de WOLF seul à 49,5 % [43,5 ; 55,6], et
  ceux présents dans les deux à 28,3 % [23,6 ; 33,6].
- **Par polysémie du mot anglais pivot :** pour DBnary seul, la part de faux va de 36,6 % (un synset) à 91,4 % (quatre ou
  plus). Cela confirme la règle de pivot repérée par E1, qui rattache un lemme français à tous les synsets de sa traduction
  anglaise.
- **Par motif :** les faux viennent surtout d'un autre sens du mot (61 %) ou d'un sens voisin (28 %). Pour WOLF seul, la
  catégorie fausse pèse 19 % des faux. Le code montre que c'est une erreur de la ressource, pas de K.
- **Sensibilité :** selon l'annotateur retenu, la part de faux pour K entier va de 55,1 % à 56,6 %. Les deux règles
  d'arbitrage sans consigne n'y changent que 0,1 point.
- **Limites :** les annotateurs sont des agents du même modèle, dont l'accord n'est pas la justesse. Seule la précision est
  mesurée, pas le rappel. L'effet de grappe n'est pas modélisé.
- **Suite :** les jugements 2a (traduction) et 2b (sens du mot anglais) servent à séparer les erreurs de ressource des erreurs
  de transformation de K. Le jugement 2a est lancé.

Ces chiffres renforcent O4 puis O1 : porter la classe de preuve dans K et l'exploiter dans la préférence. Ils renforcent aussi
l'étude de O2 (ne garder de DBnary que les couples à pivot non ambigu) comme variante mesurée. Aucun de ces résultats ne
justifie de retirer une ressource entière, car le défaut se localise par strate (décision du 14/12).

### D-quater. Tranche 2 : source de la clôture des désignations (P-1), préparée le 14/12

Détail : `docs/NOYAU_0_4.md` (branche `claude/n04-tranche2`), « Arbitrage de la tranche 2 ». L'orchestrateur a tranché
les lectures du § 6, dont deux corrections de sûreté (prémisse d'un nom niée par K certain ; clôture postulée en
`attestees_seules`). Il reste une question à la propriétaire : **d'où vient, en production, `exhaustif(designe(L, Clé))` ?**
Sans elle, toute conclusion par nom est conditionnelle et la distinction documentaire ne réfute plus aucun `meme`.
- (a) Aucune source pour l'instant : les pertes du K vertical (HIERONYMUS, JEROME, PARIS, TOBIE conditionnels ; JEROME
  contre JEROME DE PRAGUE `inconnue`) sont gardées comme mesures défavorables.
- (b) Une relation `exhaustivite_designation` par clé, attestée par un relecteur humain nommé.
- (c) Une règle de clôture par ressource et par périmètre, qualifiée par une mesure de couverture, avec un seuil.
- (d) Un postulat du K nommé (« les individus d'Iconclass sont les seuls de leurs clés »), affiché comme convention.
Recommandation de l'orchestrateur : (a) maintenant, puis (b) sur les clés les plus fréquentes des bancs, (c) seulement
après une mesure ; (d) est la plus forte des fermetures et ne serait admissible que déclarée et mesurée.

**P-1 précisé par la revue sémantique de la tranche 2 (14/12).** La revue montre que la convention de comparaison
`individus(convention_cle)` clôt les désignations **par postulat**, et qu'une conclusion `etablie` fondée sur cette clôture
n'affichait pas toujours le postulat (défaut B1, en correction : la qualification doit lister tout postulat dont dépend une
contrainte). La question devient : **un postulat peut-il clore une désignation ?** (a) Oui, comme fait certain, identifiable par
`qualification.postulats` (ce que le code applique, conformément au § 1.2) ; (b) non, une clôture postulée vaut absence et donne
`designation_supposee` ; (c) oui en `complet`, invisible en `attestees_seules` (change le § 1.4). Sans effet sur les données tant
qu'aucune source de clôture n'est déclarée. Recommandation : (a), avec B1 corrigé.

### D-5. Chantier B : unités de comptage, accord et effectifs des trois campagnes (14/12)

Données : `/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples/` (campagnes `campagne/`, `campagne_p2a/`,
`campagne_p2b/` ; réponses initiales, désaccords, justifications et adjudications conservés, sommes de contrôle).

**Unités de comptage.**
- **P1** juge un *couple* (lemme français, synset) de K. Question : le mot français a-t-il ce sens ? 915 couples, tirés en
  11 strates.
- **P2a** juge une *unité* (couple, mot anglais w). Chaque appui DBnary passe par une ou plusieurs traductions anglaises,
  plafonnées à 3 par couple. Question : w traduit-il un sens du mot français ? 687 unités, issues des couples D et DW de
  l'échantillon, posées sans dépendre de P1.
- **P2b** juge les unités dont P2a final vaut « oui ». Question : ce synset est-il le sens traduit par w ? 613 unités
  retenues sur 701 unités P2b possibles.
- Chaque élément reçoit, de chaque annotateur, une **réponse** (oui, non ou indecidable) et, si elle vaut « non », un
  **motif** pris dans une liste fermée. Un élément compte une fois, quel que soit le nombre de ses dimensions.

**Répartition des annotateurs.** Chaque campagne a deux côtés isolés, A et B. Les deux côtés jugent les mêmes éléments, dans
des ordres différents. Chaque côté a été annoté par deux agents, qui se partagent les lots :
- P1 : lots 1–4 et 5–8 ;
- P2a : lots 1–3 et 4–6 ;
- P2b : lots 1–3 et 4–5.
Le κ « A contre B » mêle donc quatre paires d'agents. Le κ par paire est donné plus bas. Tous les annotateurs et
l'adjudicateur sont des agents d'un même modèle : leur accord mesure la reproductibilité de la consigne, **pas la justesse**.

**Calcul du κ.** Le κ de Cohen se calcule sur la seule **réponse**, à trois étiquettes (oui, non, indecidable), avant toute
adjudication, avec la fonction `kappa` de `scripts/04_estimateur.py`. L'accord sur le motif se compte à part. Un κ bas est un
résultat : on ne corrige pas la consigne après coup, et l'adjudication ne change pas le κ.

**Effectifs avant adjudication.**

| campagne | éléments | accord sur la réponse | κ (réponse) | réponses différentes | deux « non », motifs différents | accord réponse + motif | adjudiqués |
|---|---|---|---|---|---|---|---|
| P1 | 915 | 862 | 0,884 | 53 | 39 | 823 | 92 |
| P2a | 687 | 645 | 0,764 | 42 | 2 | 643 | 44 |
| P2b | 613 | 577 | 0,879 | 36 | 27 | 550 | 63 (en cours) |

Les éléments adjudiqués sont des éléments **distincts**. Ce sont, d'une part, ceux dont les réponses diffèrent (oui contre
indecidable compris) et, d'autre part, ceux où les deux annotateurs disent « non » avec des motifs différents. Pour P2b,
577/613 est l'accord sur la réponse, d'où 36 désaccords. Parmi ces 577, 27 sont deux « non » de motifs différents
(19 `autre_sens_du_mot_anglais` contre `sens_voisin`, 8 `autre_casse` contre `autre_sens_du_mot_anglais`). Ils sont adjudiqués
aussi, ce qui donne 36 + 27 = 63 éléments, et non 63 désaccords sur la réponse.

Ces 27 ne changent pas la classe d'attribution. Les deux motifs mènent à P2b = non, donc à une erreur de transformation
(`REGLE_ATTRIBUTION.md`, § 2). Seul le mécanisme peut changer (`casse_repliee`). On les adjudique pour les mécanismes.

κ par paire d'agents, sur la réponse :

| campagne | paire (lots A × lots B) | éléments | accord | κ |
|---|---|---|---|---|
| P2a | A1–3 × B1–3 / A1–3 × B4–6 / A4–6 × B1–3 / A4–6 × B4–6 | 182 / 163 / 163 / 179 | 170 / 154 / 154 / 167 | 0,742 / 0,735 / 0,797 / 0,771 |
| P2b | A1–3 × B1–3 / A1–3 × B4–5 / A4–5 × B1–3 / A4–5 × B4–5 | 211 / 158 / 158 / 86 | 193 / 152 / 150 / 82 | 0,825 / 0,921 / 0,898 / 0,902 |

**Effectifs après adjudication.**
- P1 (gelé) : 823 concordants et 92 adjudiqués ; résultats ci-dessus (D-ter).
- P2a (gelé) : 643 concordants et 44 adjudiqués. Réponses finales : 599 oui, 84 non (77 `sens_voisin`, 5 `sans_rapport`,
  1 `autre`, 1 `forme_fautive`) et 4 indecidable. Sur les 44 adjudiqués : 35 oui, 7 non `sens_voisin`, 1 non
  `forme_fautive`, 1 indecidable.
- P2b : adjudication aveugle en préparation. Les réponses initiales, les justifications et le procès-verbal d'avant
  remise sont conservés.

**Défauts de consigne relevés** (consigne gelée, non corrigée en cours de campagne) :
- P2a :
  - « la même chose dans la même phrase » s'oppose au motif `sens_voisin` (trop précis ou trop général), ce qui joue sur
    12 éléments ;
  - la casse d'une langue à l'autre ;
  - la partie commune demande « indecidable » en cas de double lecture, alors que la consigne d'adjudication demande de
    choisir une règle ;
  - l'existence du mot français n'est pas jugée.
- P2b : la casse inverse (mot anglais à majuscule, synset en minuscules), et la frontière entre l'indication et le synset
  (l'indication vise un autre sens du mot français).
- L'adjudicateur de P2a a retenu la lecture large : 35 oui sur 44. Une lecture stricte du premier défaut ferait passer à
  « non » plusieurs éléments. Cette sensibilité sera calculée et donnée avec l'estimation.

### D-6. Cinq mesures à ne pas confondre (14/12)

| mesure | ce qu'elle dit | ce qu'elle ne dit pas | état |
|---|---|---|---|
| **Accord interannotateurs** | la consigne se lit de la même façon par deux agents isolés (κ, D-5) | que les étiquettes soient justes | P1 0,884 ; P2a 0,764 ; P2b 0,879 ; G0 (E3) 0,83 à 0,86 |
| **Justesse des annotations** | les étiquettes finales sont celles d'un expert | — | **non mesurée**. Indices seulement : test-retest de G0 (100 %), adjudication aveugle, pilotes. Une contre-annotation humaine d'un sous-échantillon la mesurerait (arbitrage à poser au prochain bilan numéroté) |
| **Qualité des connaissances lexicales** | part de couples faux de K, et part due aux ressources ou à nos transformations | ce que le moteur en fait | P1 : 56,6 % de couples faux. Attribution ressource ou transformation après le gel de P2b (`REGLE_ATTRIBUTION.md`) |
| **Fidélité de la compilation** | une définition `compilee` ne perd pas de sens (Q_s ⊑ Φ) | que les sens lexicaux soient justes | chantier A : 32 perdues ou altérées sur 60 (un lecteur, population ciblée) ; C1–C9 : 18 253 → 13 578 `compilee` ; puis R1–R5, C10–C13, § 6.2 et § 6.3 (fusionnés) : 11 249 ; banc indépendant à faire |
| **Précision effective de l'indexation** | part des codes proposés qui conviennent à l'œuvre | la cause d'une erreur | indexation libre sur c5 : 4,5 % (fr) et 10 % (en), ligne de base ; à remesurer après les chantiers, abstention et capacité séparées |

Une amélioration de l'une ne prouve rien sur les autres. En particulier, un κ élevé ne prouve pas la qualité de K, et la
baisse des `compilee` (fidélité) n'est pas une baisse de précision.

### D-7. Chantier B : d'où viennent les couples faux de K (attribution, 14/12)

Données : `/home/user/donnees/etudes/lexicalisation_fr_1412/qualification_couples/campagne_p2b/RESULTATS_ATTRIBUTION.md`
(script 29, déterministe ; règle `REGLE_ATTRIBUTION.md` écrite avant les résultats, inchangée). Revue indépendante : recalcul
par un code séparé, effectifs identiques classe par classe et strate par strate ; estimateur par grappes conforme (couverture
simulée 94,1 % pour 95 %). Intervalles de Wilson ou par linéarisation, à 95 %.

Cette mesure porte sur la **qualité des connaissances lexicales** (D-6) et la partage entre les défauts des ressources
elles-mêmes et ceux que nos alignements introduisent (pivot anglais, repli de casse, appariement de catégories). Elle ne dit
rien de la fidélité de la compilation (chantier A) ni de la précision de l'indexation, et la justesse des annotations n'est
pas mesurée.

| part parmi les couples faux classés (n = 415 sur 441) | principal | bornes et sensibilités |
|---|---|---|
| ressource | 49,0 % [44,0 ; 54,1] | 47,0 à 51,1 % selon les 26 incohérents ; 54,1 % (A seul), 49,7 % (B seul) |
| transformation (nos alignements) | 38,8 % [34,1 ; 43,9] | 25,5 % si `pivot_polysemique` est réservé au motif « autre sens du mot anglais » |
| transformation non expliquée | 0,5 % | 13,9 % sous la même lecture |
| combinaison | 11,5 % | — |
| ressource et transformation, indéterminée | 0 ; 0,1 % | — |

- **Défauts propres aux ressources :** DBnary, traduction fausse, 16,3 % [12,6 ; 20,8] des unités (D et DW ; 23,5 % en D
  seul) ; WOLF, lien faux, 40,4 % [36,3 ; 44,6] des couples W et DW (49,5 % en W seul).
- **Défauts introduits par nos transformations :** sur 284 appuis D faux d'un couple faux, 212 viennent du pivot ou de la
  casse, 72 de la traduction. Les taux « appui D faux » (80,5 % en D seul) ne sont donc pas des taux d'erreur de DBnary.
- Le mécanisme dominant est le pivot polysémique (47,5 % des faux classés), puis le lien WOLF faux (44,7 %).
- 8,9 % [5,4 ; 14,3] des couples justes soutenus par DBnary le sont « par accident » (16,5 % en D seul).
- Conséquence pour la correction : ne pas retirer une ressource entière. Le défaut se localise par mécanisme (pivot, lien,
  traduction), comme la propriétaire l'a demandé.
- **Arbitrage à poser (bilan numéroté) :** l'ambiguïté du § 2 de la règle sur `pivot_polysemique` (13 points de
  transformation en jeu) et le sort des 26 couples incohérents (renvoyés à l'adjudication, non réadjugés).

### D-8. Décisions de la propriétaire du 15/12

1. **F-5 tranché : option (b), puis option (a).**
   - (b) Invariant de sûreté : la condition nécessaire compilée dans le dispositif actuel n'est pas un fondement de
     réfutation d'une notation ; sa non-satisfaction ne permet pas de conclure à l'exclusion. Les fondements et le contrat
     du moteur distinguent la non-satisfaction, l'absence de preuve, la négation explicite et la réfutation. L'invariant
     ne dépend pas des évolutions de la condition suffisante. Tests de régression et métamorphiques demandés, notamment
     quand une condition suffisante est renforcée.
   - (a) Compilation séparée de la condition nécessaire, qui garde la distinction obligatoire / facultatif / alternatif,
     par l'étude de la portée syntaxique et sémantique des modalités (« sometimes », « occasionally », « usually »,
     « often », « with or without » et leurs équivalents français), jamais par une suppression mécanique. Quand la
     portée n'est pas sûre, la limite de compilation est signalée. CE22 est corrigé par une règle générale, dont l'effet
     est mesuré sur toutes les définitions concernées.
   - Un usage réfutatif futur des conditions nécessaires demandera un arbitrage distinct et une qualification
     spécifique.
2. **Ressources Iconclass :** un registre versionné des errata et anomalies, qui distingue erreurs confirmées, anomalies
   suspectées, erreurs de langue, divergences sémantiques entre libellés, erreurs de traduction et ambiguïtés du
   référentiel. Les données originales sont conservées ; les corrections proposées sont documentées à part (provenance,
   justification). Les anomalies non vérifiées le sont avant d'être tenues pour établies. Pas de convergence
   artificielle du français et de l'anglais quand les libellés divergent réellement. La détection systématique des
   divergences est étudiée, sans devenir un chantier prioritaire.
3. **PR #39 et préférence :** pas de fusion avant la conclusion de l'étude formelle, qui doit dire si INC-5 et INC-6
   invalident seulement la démonstration ou aussi la propriété. Les invariants de sûreté ne sont pas modifiés pour
   préserver la politique de préférence. La politique historique reste le défaut, le rang de traduction reste
   expérimental. Si l'étude se prolonge, le traitement en flux peut être intégré séparément, si la séparation est
   propre.
4. **Adjudication :** elle continue à lectures premières scellées ; tout est conservé (annotations initiales, révisions,
   désaccords résiduels et leurs justifications) ; on distingue désaccords d'interprétation, limites du langage de
   représentation, erreurs des ressources et erreurs des annotateurs ; puis une synthèse quantitative du banc par
   langue, construction et famille iconographique.
5. **Chantier A, phase constructive :** une hiérarchie des constructions à prendre en charge selon leur fréquence, leur
   importance iconographique, leur expressivité dans le langage actuel et le gain de couverture attendu ; le but est de
   produire progressivement des compilations fidèles et suffisamment riches.

### D-9. Exécution des décisions du 15/12 (état du 15/12 au soir)

1. **F-5 (b), invariant INV-NEC.** La non-satisfaction de Q_n ne fonde ni réfutation ni exclusion ; non-satisfaction,
   absence de preuve, négation explicite et réfutation sont distinguées (`docs/FONDEMENTS_SEMANTIQUES.md` § 2.8,
   `docs/INTEGRATION_NOYAU.md` § 8). Tests de régression et métamorphiques à trois niveaux (relations, chaîne de la CI,
   base). PR #41 fusionnée, CI de main verte.
2. **F-5 (a), palier P1 : compilation séparée de Q_n** (branche `claude/a-f5a-necessaire`, `docs/NECESSAIRE_SEPAREE.md`).
   - La portée des marqueurs est lue (fréquence, option, alternatives parenthésées, libres et de liste, « etc. »,
     « soit », rattachement prépositionnel), jamais par suppression mécanique ; une portée incertaine porte une note
     `limite_necessaire(R)` (9 valeurs, liste fermée).
   - Sur 81 394 lignes : 1 363 Q_n affaiblies, 937 notes, 0 écart hors Q_n ; N0 ⇒ N vérifié par un garde dans le code ;
     idempotence ; « pas de note = portée sûre » vérifié par un détecteur indépendant. CE22 est corrigé par la règle
     générale, sans modifier son test.
   - Revue Opus : accepter avec corrections, toutes faites (avenant à la spécification). Tests indépendants : 230, plus
     314 de fidélité. Le test ancien `ce39` (92A en) reçoit une attente étroite dérivée de la spécification, golden
     inchangé.
   - Deux adjudications aveugles de 60 lignes (juges distincts, jugements scellés) :

     | tour | N0 non sûres | N non sûres | N trop faibles | N correctes | douteuses |
     |---|---|---|---|---|---|
     | 1 (avant les avenants) | 52 / 60 | 12 | 27 | 17 | 4 |
     | 2 (règle finale) | 55 / 60 | 12 | 24 | 20 | 4 |

     Les N non sûres restantes viennent de défauts antérieurs, hors du périmètre de la règle : rôles, causes et négations
     lus comme des objets, « e.g. » découpé, noms importés par la ressource. Le coût est la faiblesse : environ 500
     nécessaires vidées, conformément à la préférence pour une couverture réduite mais maîtrisée.
   - **Non fusionnée** : la mesure de l'effet sur la complétude des documents est en cours (F-27).
3. **Ressources Iconclass.** Registre versionné des défauts, v1.0.1, sous CC0 comme Iconclass (décision de la
   propriétaire), sur la branche de données ; les données originales sont intactes. Correction C14 (PR #42 fusionnée) :
   une ligne `compilee` dont le libellé est au registre devient `partielle` (42 lignes d'index fr, 41 notations) ; la
   jumelle qui importe un nom du libellé fautif aussi (S1 : 39 lignes en, 95B(NOM)). `compilee` passe de 11 249 à
   11 168 ; aucune requête n'est modifiée. Registre absent non déclaré ou corrompu : erreur ; registre ajouté, modifié ou
   supprimé : index périmé.
4. **Préférence.** L'étude formelle est conclue (`docs/POLITIQUE_PREFERENCE.md` § 6.1, § 6.1 bis, § 12.2) : INC-5 et
   INC-6 invalidaient la démonstration et la forme générale de la propriété, non la propriété pour
   `rang_traduction_cumule`, dont la classe et les statuts en calcul complet sont ceux d'`historique`. Aucun invariant
   de sûreté n'a été touché. Garantie G3 par 26 tests. `historique` reste le défaut, le rang reste expérimental. PR #39
   fusionnée, CI verte. Restent G1 et le critère A : F-26.
5. **Adjudication, contrôle par un second arbitre** (136 points, trois arbitres à lecture première scellée, indéterminés
   jugés à l'aveugle) : accord sur la valeur retenue 92,5 % sur le tirage de contrôle, 95 % sur les erreurs fondées sur
   une règle, 69,6 % (strict 66,1 %) sur les accords rouverts par le premier arbitre, qui sont la partie fragile.
   Points du guide v2.2 : F-30.
6. **Chantier A, phase constructive.** Hiérarchie des constructions et triage (fréquence, importance iconographique,
   expressivité, gain) ; lot 1 (références bibliques sans verset, libellés d'un seul verbe ; au plus 192 lignes, toutes
   adjugées) après la fusion de F-5 (a). Questions fermées : F-28, F-29.
7. **Décisions de l'orchestrateur depuis le matin (révisables).** Doublons de libellés à textes contradictoires gardés
   comme défauts ; extension S1 de C14 ; règle D-R0-éq (une règle qui lève une raison non fondée, Q_s équivalente au
   libellé, peut rendre `compilee`, sous les conditions de `/home/user/donnees/etudes/compilation_A_1412/triage_1512/TRI.md`) ; avenants de F-5 (a) (listes, conjoints non
   nominaux, déterminants, rattachement, « soit » corrélatif, lecture étroite de « a of x or y » avec note) ; attente
   étroite de `ce39`.
8. **Base locale.** Les changements d'empreinte (C14, F-5 (a)) la rendent périmée ; elle sera reconstruite une seule
   fois après la fusion de F-5 (a) (chaîne : environ 20 min ; index des rangs : environ 4 h).

### D-10. Décisions de la propriétaire du 15/12 sur F-0 à F-30 (second message)

La propriétaire a tranché l'ensemble du bilan numéroté. Chaque décision, ses conditions et ses suites sont inscrites au
registre versionné `docs/REGISTRE_DECISIONS.md` (F-23 (c)), qui fait foi. Le § 4.F est conservé tel qu'il a été
soumis, options écartées comprises.

| | décision | conditions principales |
|---|---|---|
| F-0 | décisions autonomes ratifiées | conserver leurs limites, notamment celle de B5 (règle par couple ; lecture exacte NP-complète ; nœud intermédiaire) |
| F-1 | postulat (a) avec B1 ; source (a) puis (b) sur les clés prioritaires | postulats toujours affichés ; une clôture postulée n'est pas une attestation empirique et ne qualifie pas seule une donnée d'entraînement ; pas de clôture conventionnelle générale |
| F-2 | (a) | mesurer les conflits avant de modifier les invariants de K |
| F-3 | (a) | revenir sur INC-6 si une perte significative de preuves pertinentes est démontrée |
| F-4 | (a), cinq conditions | pas d'autorisation par règle si le cadre est respecté |
| F-5 | (b) puis (a), maintenu | fusion de (a) après la mesure de F-27 |
| F-6 | A3 (a) restreinte, (d3) (c) | pas de solution générale aux coordinations ; compatibilité avec toutes les lectures admissibles établie |
| F-7 | (b) puis (a) | extension du langage seulement sur des limites d'expressivité démontrées |
| F-8 | A2 (a), A4 (a), A5 (b), A6 (a) | qualification par construction et par règle, héritage typé, provenance explicite |
| F-9 | mesurer S23 d'abord | la coprésence ne démontre pas une relation contextuelle |
| F-10 | E2b (c) jusqu'à V7, puis nouvel arbitrage avant INC-7 ; E2a (b) jusqu'après V3 ; « in general » après S15 | |
| F-11 | (a) maintenu, (c) à réaliser rapidement, puis (b) si qualifiée | 33/40 fidèles : le contrôle est peut-être trop conservateur |
| F-12 | (a) | réviser FONDEMENTS § 3.2 sans attendre |
| F-13 | A8 ratifié | gel des familles jusqu'à leur qualification |
| F-14 | (c) | règle v2 écrite avant toute nouvelle campagne |
| F-15 | (a) | contrôle indépendant ciblé possible, sans réécrire les résultats initiaux |
| F-16 | O1 et O2 en variante expérimentale ; **O3 prioritaire** ; O5/O6 : licences et pertinence ; O7 : diagnostic séparé | O1 ne corrige pas les alignements faux ; distinguer faux démontré et incertain ; comparer O1, O2, O3 |
| F-17 | diagnostiques | signal expérimental possible dans O3 |
| F-18 | D1 (b), D2 (a) puis (b), D3 (b), D4 (b), C1 à C7 ratifiés, D6 (b) 15 %, D7 licences | I8 maintenu ; trois pertinences distinguées (sens, sens dans le texte, notation) |
| F-19 | (a) provisoire | documenter que la minimisation est locale ; pas de second parcours sans intérêt démontré |
| F-20 | (b) | `historique` reste le défaut ; le rang reste expérimental |
| F-21 | (b), 10 à 15 % stratifiés | feuilles, consignes, protocole, charge ; ne pas présenter comme faite |
| F-22 | (b) | les deux lectures de l'arbitre sont conservées |
| F-23 | (c) | `docs/REGISTRE_DECISIONS.md`, sans beads |
| F-24 | (a) en deux phases (c) | qualification renforcée (300 cas ou plus) des familles destinées aux données d'entraînement ; dépendances, tailles effectives, intervalles ; scellé non tiré avant protocole définitif |
| F-25 | (c) | deux mesures ; le libellé local ne suffit pas en production si une contrainte héritée pertinente manque ; pas d'héritage logique automatique de toute la hiérarchie |
| F-26 | (b) G1, avec revue ciblée | critère A non implémenté ; mesurer d'abord l'incomplétude sur bancs réels avec K Iconclass |
| F-27 | (2) | trois complétudes distinguées ; nécessaire absente ≠ calcul interrompu ; protocole versionné ; mesure avant fusion de F-5 (a) |
| F-28 | Q1 (a), Q2 (a), Q4 (b) après Q1 | `renforcee(Regle)` explicite, au plus `etablissable` ; mesures équivalentes / renforcées séparées ; présence héritée ≠ participation |
| F-29 | (a) | aucune notation hors index dans les sorties qualifiées |
| F-30 | (a) et (c) ; (b) pour les cas qui touchent la référence de développement | versions précédentes conservées |

**Priorités (VIII).** (1) Récupération constructive de compilations fidèles ; (2) correction structurelle des
alignements lexicaux français ; (3) sélection contextuelle des sens et pertinence effective des codes. Le noyau n'est
plus étendu systématiquement quand l'erreur vient de la compilation ou de K. Une campagne comparable à la baseline du
14/12 (précision du codage libre) suit la reconstruction des index et les premières récupérations, avec des gains
séparés par abstention, correction des connaissances, compilation et sélection des preuves.

**Constat de conservation (15/12, relecture).** Les fichiers de travail cités dans ce bilan sous
`/home/user/donnees/etudes/compilation_A_1412/` et `/home/user/donnees/etudes/lexicalisation_fr_1412/`, ainsi que les
sous-dossiers de mesures du 07 au 15/12 de `bancs_phase1/v3/` (`mesure_noyau04_*`, `mesure_preference_c5f8ca7`,
`decision_q1_exhaustivite`, `precision_codage_libre`, `m1c`), ne sont présents ni dans l'environnement de travail actuel
ni sur la branche de données `donnees/banc-graphes` ; le reste de `bancs_phase1/v3/` y est archivé. Les résultats chiffrés de ce bilan restent ceux qui ont été mesurés ; les fichiers qui
les portent devront être retrouvés ou les mesures rejouées avant toute réutilisation (banc v0 de compilation, guide
gelé, campagnes P1, P2a, P2b, X7.1, c5, M0 à M7). Les études du 15/12 (O3, licences) sont archivées sur la branche de
données, dans `etudes_1512/`.

### E. Questions déjà formulées, inchangées

Elles sont dans les documents de décision et de qualification : D20 général, seuil d'exhaustivité (Q1), lacunes, plafond de preuves par code, 12 groupes de lacunes du guide, lettres Joconde / WoNeF, licence du banc d'origine, historique par K nommé, questions de l'étude de compilation, cadres verbaux dans la base.

### F. Arbitrages scientifiques en attente : bilan numéroté (15/12)

> **Tranché le 15/12.** La propriétaire a tranché F-0 à F-30 le 15/12 (§ D-10 et `docs/REGISTRE_DECISIONS.md`). Le texte
> ci-dessous est conservé tel qu'il a été soumis, avec ses options et recommandations, y compris les options écartées.
> F-24 et F-25 sont rangés en II (compilation) par thème, bien que numérotés après F-23.

Ce bilan regroupe les questions qui reviennent à la propriétaire. Chacune est donnée avec les résultats disponibles, les
options, leurs conséquences et la recommandation de l'orchestrateur. Les décisions déjà prises par l'orchestrateur, dans
le cadre fixé par la propriétaire, sont rappelées à part (F-0) : elles restent révisables. Aucun de ces arbitrages ne
bloque les corrections conservatrices, qui se poursuivent. La colonne « bloque » dit ce qui attend la réponse.

**F-0. Ce que l'orchestrateur a tranché depuis le 14/12 (révisable).**
- Tranche 2, B5, option (b') : dans INC-5, un couple de candidats n'est relié que s'il est dans une même composante
  d'alias quelconques **et** si ses classes d'alias certains ne sont pas séparées par un `distincts` certain. La règle est
  par couple : la lecture exacte, un chemin qui évite des couples interdits, est NP-complète. La limite du nœud
  intermédiaire est déclarée (`docs/NOYAU_0_4.md`, § 6). B5 ne fait que retirer des preuves.
- Tranche 2, précondition INV-X1 : une clôture `exhaustif(designe(L, Clé))` attestée, dont un membre visible n'est pas
  attesté, rend K invalide. Le moteur lève `k_invalide(inv_x1(…))` et le vérificateur refuse.
- Chantier A, § 6.2 (C8 et C9 monotones) et § 6.3 (C10 au possesseur, R3 sur les segments bruts, C11 étendue aux groupes,
  R5 sans aucun repli silencieux, raisons propres et raisons de voisinage). Effet cumulé : `compilee` passe de 13 578 à
  11 249. 2 329 lignes passent de `compilee` à `partielle` (en 840, fr 1 489). Aucune ligne ne devient `compilee`, et
  aucune requête ne change.
- Chantier B : la règle d'attribution est écrite avant les résultats et appliquée sans changement. Les ambiguïtés sont
  rapportées en sensibilités (F-14, F-17), pas tranchées. *(Renvoi corrigé le 15/12 : la version initiale disait « F-13, F-14 » ; F-13 est le gel A8.)*
- Préférence : Q1 (a) `historique` par défaut ; Q2 (a) ; Q3 à Q8 (a) ou (b), selon `docs/POLITIQUE_PREFERENCE.md`, § 12.

#### I. Noyau (tranche 2)

**F-1. Un postulat peut-il clore une désignation ? D'où vient la clôture en production ? (P-1)**
- *Résultats.* Le code applique (a) du second volet : `qualification.postulats` liste tout postulat dont dépend une
  contrainte (B1, fusionné). Aucune source de clôture n'est déclarée en production. Toute conclusion par nom y est donc
  conditionnelle (`designation_supposee`). Les pertes du K vertical (HIERONYMUS, JEROME, PARIS, TOBIE) sont gardées
  comme mesures défavorables.
- *Options.* Clôture par postulat : (a) oui, comme fait certain affiché dans `postulats` ; (b) non, une clôture postulée
  vaut absence ; (c) oui en `complet`, invisible en `attestees_seules`. Source de la clôture : (a) aucune ; (b) un
  relecteur humain nommé, clé par clé ; (c) une règle par ressource et par périmètre, qualifiée par une mesure de
  couverture ; (d) un postulat du K nommé.
- *Conséquences.* Avec une clôture de type (b), les conclusions par nom des clés relues deviennent `etablie`, au prix
  d'un travail humain. (d) ferme tout d'un coup, mais repose sur une convention, non sur une mesure.
- *Recommandation.* (a) pour le postulat, avec B1. Pour la source : (a) maintenant, puis (b) sur les clés les plus
  fréquentes des bancs.
- *Bloque.* Toute conclusion `etablie` par nom propre.

**F-2. Un alias non certain qui contredit un `distincts` certain : que fait K ? (option (c) de B5)**
- *Résultats.* B5 traite le conflit dans le noyau, couple par couple. K garde les deux faits.
- *Options.* (a) Rien de plus : le conflit reste dans K, et le noyau le neutralise pour INC-5 (état actuel). (b) K refuse
  l'alias non certain : nouvel invariant de construction, avec un témoin. (c) K le reclasse en alias « contesté »,
  visible et sans effet sur INC-5 ni sur INC-6.
- *Conséquences.* (b) change la validation de K et peut faire tomber des K existants, qui seraient à reconstruire et à
  mesurer. (c) étend le langage de K, et donc l'oracle et le vérificateur. (a) laisse l'excès de prudence de F-3.
- *Recommandation.* (a), en mesurant la fréquence de ces conflits dans le K Iconclass avant de choisir (b) ou (c).
- *Bloque.* Rien d'immédiat.

**F-3. INC-6 sous B5 (option (b)).**
- *Résultats.* INC-6 garde les alias quelconques. Une preuve peut donc être écartée à cause d'un alias que K réfute
  (excès de prudence déclaré).
- *Options.* (a) Maintenir. (b) Appliquer à INC-6 la même règle de couple que B5.
- *Conséquences.* (b) rend des preuves. C'est un changement non monotone, qui demande une nouvelle revue de sûreté, la
  mise à jour de l'oracle et un différentiel.
- *Recommandation.* (a) tant que la mesure de F-2 n'a pas montré de cas réels.
- *Bloque.* Rien.

#### II. Compilation des définitions (chantier A)

Résultats communs : la typologie compte 17 pertes. Les corrections C1 à C13 et les § 6.2 et 6.3 sont fusionnées (PR 38).
Le plan de récupération compte 19 familles et 8 vagues (`/home/user/donnees/etudes/compilation_A_1412/recuperation/PLAN_RECUPERATION.md`).

**F-4. D-R0. Une règle qui *ajoute* des conclusions (une récupération) est-elle admise ? À quelles conditions ?**
- *Options.* (a) Oui, règle par règle, à cinq conditions :
  - sa preuve Q ⊑ Φ (ou sa sorte) est écrite et revue ;
  - ses tests sont écrits avant ;
  - elle passe les contrôles mécaniques ;
  - elle est mesurée sur la partition de développement ;
  - son statut reste au plus `etablissable` jusqu'au banc indépendant.

  (b) Chaque règle est soumise à la propriétaire. (c) Aucune récupération avant le banc scellé.
- *Conséquences.* (a) permet de lancer V1 et V2 et d'amorcer la récupération que la propriétaire a demandée le 14/12.
  (b) est plus lente, avec la même sûreté. (c) n'apporte aucun gain avant le banc.
- *Recommandation.* (a). La vague 0 (partition de développement adjugée, contrôles mécaniques) se fait avant la première
  règle, quelle que soit la réponse.
- *Bloque.* Toute la récupération (V1 à V7).

**F-5. A7. La requête nécessaire Q_n.**
- *Options.* (a) La compiler à part. (b) Lui interdire de réfuter, comme invariant.
- *Conséquences.* Sans (b), tout renforcement de la suffisante (V2, V4) rend Q_n dangereuse. CE22 est le contre-exemple
  laissé rouge à dessein.
- *Recommandation.* (b) tout de suite, puis (a).
- *Constat du 15/12 (base réelle reconstruite sur main c6745e4).* CE22 échoue toujours, sans changement depuis 467c586 :
  la nécessaire compilée de 11F42122 (en) exige `type(virtue)`, que le libellé ne donne que sous « sometimes ». Le défaut
  reste latent : la sortie lit une nécessaire non satisfaite comme un non-établissement, jamais comme une réfutation, et
  aucun consommateur trouvé ne réfute N par elle ; c'est l'état de fait que (b) écrirait en invariant. Au moins 7 lignes
  `compilee` de l'index portent un marqueur facultatif (sometimes, often, parfois, souvent…), décompte minimal.
- *Bloque.* V2, V4 ; CE22.
- *Tranché par la propriétaire le 15/12 : (b), puis (a).* (b) est sur main (PR #41) ; (a) P1 est prêt et corrige CE22
  (§ D-9). Il reste la question du couplage de Q_n avec la complétude du document : F-27.

**F-6. A3 et (d3). Libellés ambigus et l'indice « l'autre langue énumère aussi ».**
- *Résultats.* 208 unions dépendent de l'indice (d3), dont « child and rain ». Le témoin est 41B2.
- *Options.* A3 : (a) la rencontre (lemme L3) ; (b) l'abstention. (d3) : (a) suffisant pour l'union ; (b) retiré ;
  (c) remplacé par la rencontre.
- *Conséquences.* A3 (a) regagne une bonne part de C1, en requêtes renforcées. Elle n'est sûre que si l'exclusion du
  thème, de l'objet composé et de la possession est complète, ce que le banc doit mesurer en premier. Avec (d3) (c),
  41B2 est compilée de façon sûre, avec une perte de rappel.
- *Recommandation.* A3 (a), limitée à {énumération, alternative, coprésence, paire}, et (d3) (c).
- *Bloque.* V1 et V2.

**F-7. A1. Les formes positives des fonctions reconnues** (possession, « as », coprésence, numéraux, ellipse).
- *Options.* (a) Fonction par fonction. (b) Seulement les atomes déjà produits. (c) Rien.
- *Forme liée.* La relation de possession doit être commune au lecteur (I04) et à la requête (décision 35).
- *Recommandation.* (b), puis (a).
- *Bloque.* V4, F7.

**F-8. A2, A4, A5, A6 (qualification par règle, désignation par le nom, rubriques, sources de la lecture).**

| | question | recommandation | effet |
|---|---|---|---|
| A2 | qualification par construction × règle | (a) note `recuperee(R)`, famille indexée par règle | évite qu'une justification obtenue sur une entrée de table s'étende à des aspects de même forme |
| A4 | désignation par le nom (sorte (c)) | (a) admise après qualification sur S13 et S19 | V3 : subdivisions sans différence lisible, individus à nom seul |
| A5 | rubriques thématiques et textuelles | (b) clôture par les descendants au codage, si l'héritage est typé | touche C7, le thème de C1 et les aspects, sans toucher le noyau |
| A6 | sources de la lecture (autre langue, mots-clés, hiérarchie) | (a) admises, avec citation | sinon, plus de `partielle` dans C1, F12, F19 |

**F-9. R-ctx. « X ~ Y » et « contexte : termes » : la coprésence vaut-elle le contexte ?**
- *Options.* (a) Une règle déclarée de sorte (c), qualifiée par entrée. (b) Non : la ligne reste `partielle`.
- *Conséquences.* (a) rend environ 1 250 lignes en et 1 700 fr, sans code nouveau, mais avec un risque empirique. Ces
  sous-décomptes sont indicatifs (un lecteur, sans adjudication).
- *Recommandation.* Mesurer d'abord la strate S23 sur la partition de développement, puis décider.
- *Lien avec le banc (guide v2, E1).* Le guide range tout « ~ » en `theme`. Un contexte partagé par le parent et toutes
  les sœurs rend donc la lecture non représentable, même quand cet élément n'est pas distinctif. Faut-il compter un
  contexte partagé dans Φ ? La question relève de la même décision que R-ctx. Le banc garde l'information
  (`non_distinctif`), si bien que les deux comptes restent calculables.

**F-10. Défauts et sujets : E2b, « (in general) », E2a.**

| | question | options | recommandation |
|---|---|---|---|
| E2b | exclusion, « (other) », « autres » comme hypothèses | (a) une nature `defaut` et INC-7, ce qui modifie le noyau et le vérificateur ; (b) la négation gardée du langage de référence, fidèle mais avec un rappel presque nul ; (c) `partielle` | (c) jusqu'à V7, puis (a) |
| « (in general) » | permission ou défaut | (a) permission, récupérable en V1 ; (b) défaut, renvoyé à E2b | à trancher au banc (strate S15) |
| E2a | un atome `sujet(X)` | (a) l'ajouter (langage, noyau, vérificateur, oracle), coût moyen à élevé ; (b) `partielle` | (b), à reprendre après V3 |

E2b (a) et E2a (a) modifient le langage et le noyau : ce sont des décisions de fondement.

**F-11. Le § 6.2 : maintenir, restreindre ou adjuger ?**
- *Résultats.* Environ 1 834 lignes passent de `compilee` à `partielle` par le seul § 6.2, sur un total de 2 329. Un
  échantillon de 40 a été jugé par un seul juge, sans adjudication :
  - le côté `compilee` est fidèle dans 33 cas sur 40 [0,68 ; 0,91] ;
  - il est infidèle dans 7 cas sur 40 [0,09 ; 0,32] ;
  - la divergence s'explique par la raison de la jumelle dans 21 cas sur 40 [0,38 ; 0,67].

  Le § 6.2 est donc très prudent : il écarte surtout des lignes fidèles.
- *Options.*
  - (a) Le maintenir, ce qui est l'état actuel. C'est la couverture « réduite mais maîtrisée » que la propriétaire a
    préférée.
  - (b) Le restreindre aux divergences que la raison propre de la jumelle n'explique pas. Une partie des 1 834 lignes
    redevient `compilee`. C'est une transition vers `compilee`, à traiter comme une récupération (F-4) avec sa preuve
    de non-régression.
  - (c) Adjuger les lignes par un banc stratifié à deux juges, puis choisir.
- *Conséquences.* (b) rend des conclusions, mais réintroduit les 7/40 infidèles sauf si la restriction les exclut. Rien ne
  le montre encore.
- *Recommandation.* (a) maintenant, (c) dans la vague 0, puis (b) seulement si le banc montre que la restriction garde
  les infidèles hors de `compilee`.
- *Bloque.* Rien. C'est le principal levier de récupération à court terme.

**F-12. « Sûr d'abord » contre FONDEMENTS § 3.2.**
- *Résultats.* La décision du 24/11, en tête de `definitions.pl`, s'abstient quand la lecture n'est pas sûre. La ligne
  « classe » de FONDEMENTS § 3.2 fait de « , » et de « and » une union de classes. Le code suit désormais « sûr
  d'abord » (C1, C11, R3, R4), conformément à Q1-bis.
- *Options.* (a) Réviser FONDEMENTS § 3.2 : l'union seulement pour les énumérations reconnues (A3), et ailleurs
  `partielle`, sans règle générale de conjonction. (b) Attendre la fin de l'étude des constructions coordonnées.
- *Recommandation.* (a) dès maintenant, sous forme d'une révision courte qui renvoie à Q1-bis. Le document de fondement
  dit aujourd'hui le contraire du code.

**F-13. A8, le gel des familles.** Recommandation : le ratifier. Aucune justification de famille et aucune attestation
d'exhaustivité avant qualification.

**F-24. Les tailles du banc indépendant de compilation et le passage au scellé.**
- *Résultats.* La vague 0 est lancée le 15/12 :
  - le détecteur de strates S1 à S23, écrit sur le libellé seul ;
  - l'affectation des groupes de fratrie, 25 % au développement et 75 % au scellé ;
  - un tirage de développement de 20 `compilee` et 10 non `compilee` par strate × langue, plus 30 lignes « voisinage
    seul » par langue pour F-11 (`/home/user/donnees/etudes/compilation_A_1412/banc/SPEC_V0.md`).

  Le scellé n'est pas tiré.
- *Options pour le scellé.*
  - (a) 60 `compilee` et 20 non `compilee` par strate × langue, soit environ 4 000 unités au plus. Avec 0 échec, cela
    borne l'affaiblissement à 5 % (95 %, Clopper-Pearson).
  - (b) 300 `compilee` sur les seules strates de phase 1, pour une borne de 1 %.
  - (c) La phase 1 seulement (S3, S7, S8, S9, S10, S12, S13, S14, S16, S17), puis la phase 2.
- *Conséquences.* Chaque unité demande une lecture Φ écrite par deux annotateurs, puis une adjudication. (a) représente
  plusieurs jours d'annotation par agents. (b) quintuple la charge sur les strates de phase 1.
- *Recommandation.* (a) en deux phases (c), avec la contre-annotation humaine de F-21 sur au moins 10 % par strate de
  phase 1.
- *Bloque.* Le niveau 5 (qualification empirique), donc tout statut `etabli` d'une règle de récupération.

**F-25. La lecture fidèle Φ d'une notation inclut-elle les conditions de ses ancêtres ?**
- *Résultats.* Le guide d'annotation v1 du banc est gelé le 15/12 (`/home/user/donnees/etudes/compilation_A_1412/banc/guide/`, avec ses
  empreintes). Il porte, à part de Φ, un champ `contexte_ancetres` : les conditions des ancêtres que le libellé ne
  reprend pas. Les deux lectures restent donc calculables sans réannoter.
- *Options.* (a) Φ du libellé seul : c'est la définition de TYPOLOGIE, retenue comme métrique principale. (b) Φ avec
  `contexte_ancetres`. (c) Les deux, publiées côte à côte.
- *Conséquences.* La lecture (b) est plus exigeante : une requête qui omet une condition d'un ancêtre devient un
  affaiblissement. Elle pèse donc sur la métrique de sûreté et sur le compte des `compilee` fidèles.
- *Recommandation.* (c). (a) reste la métrique principale, tant que le codage ne vérifie pas les conditions des
  ancêtres d'une autre façon.

#### III. Lexicalisation de K (chantier B)

**F-14. L'ambiguïté de `pivot_polysemique` dans la règle d'attribution (§ 2).**
- *Résultats.* La part due à nos transformations vaut 38,8 % [34,1 ; 43,9] sous la lecture large (principale). Sous la
  lecture stricte, qui réserve `pivot_polysemique` au motif « autre sens du mot anglais », elle tombe à 25,5 %, et la
  part « transformation non expliquée » passe de 0,5 % à 13,9 %.
- *Options.* (a) La lecture large, principale. (b) La lecture stricte. (c) Garder les deux, l'écart étant rapporté comme
  une incertitude de la règle.
- *Conséquences.* Dans tous les cas, le pivot reste le premier mécanisme correctible chez nous. Le choix change la part
  attribuée, pas l'ordre des corrections.
- *Recommandation.* (c) pour ce bilan. Une règle v2 écrite avant toute nouvelle campagne.

**F-15. Les 26 couples incohérents.** Ce sont des couples faux pour P1 dont une unité DBnary est pourtant correcte.
Ils viennent de D pour 17 et de DW pour 9. Le motif P1 est `sens_voisin` pour 19 d'entre eux. Ils pèsent 2,3 % de K
[1,4 ; 3,8]. Ils révèlent une tension entre les jugements P1 et P2, non un défaut identifié.
- *Options.* (a) Les laisser hors classe, avec des bornes de 47,0 % à 51,1 % pour la part due aux ressources.
  (b) Une réadjudication indépendante. (c) Les compter selon P1.
- *Recommandation.* (a). Ils sont gardés et non réadjugés d'après le résultat.

**F-16. Que faire de K français (O1 à O7) au vu de l'attribution ?**
- *Résultats.* Sur les 284 appuis DBnary faux d'un couple faux, 212 viennent du pivot ou de la casse et 72 de la
  traduction. Les liens faux de WOLF sont un défaut de la ressource (40,4 %). Aucun résultat ne justifie de retirer une
  ressource entière.
- *Options.*
  - O1 : porter la classe de preuve dans K et l'exploiter par la préférence.
  - O2 : la règle de WOLF (pivot monosémique), comme variante mesurée.
  - O3 : un alignement traduction → sens source.
  - O5/O6 : de nouvelles ressources (DBnary anglais, wordnets OMW), à décider avec leurs licences.
  - O7 : verbes et adjectifs.
- *Recommandation.* O1, avec O2 mesurée comme variante et non comme filtre définitif. O5/O6 : une étude de licences
  d'abord, sans téléchargement en production.
- *Bloque.* La correction du pivot (chantier B, étape suivante).

**F-17. La lecture des défauts de consigne de P2a et P2b.**
- *Résultats.*
  - P2a : l'adjudicateur a retenu la lecture large (35 oui sur 44), avec une sensibilité calculée.
  - P2b : la frontière entre l'indication de DBnary et le synset (l'indication vise un autre sens du mot français).
    Lue strictement, elle fait passer 15 éléments P2b de oui à non. Un seul couple change alors de classe ; 10 couples
    vrais cessent d'être « bons par accident ».
- *Question.* L'indication de sens de DBnary doit-elle servir de signal d'alignement (vers O3), ou seulement de
  diagnostic ?
- *Recommandation.* Diagnostic seulement jusqu'à une étude de sa fiabilité. Sinon, elle entrerait dans K sans
  qualification.

#### IV. Désambiguïsation et critère E3 (chantier C)

**F-18. D1 à D7** (§ D-4, résultats de G0 compris). Les recommandations sont inchangées après G0 :
- D1 (b), puisque « usuel » suit X7.1 et que (c) serait un autre critère ;
- D2 (a) puis (b) ;
- D3 (b) ;
- D4 (b) ;
- D5 : ratifier C1 à C7 ;
- D6 (b), 15 % d'humains ;
- D7 : une étude de licences.

I8 reste en vigueur : E3 ne sert que de clé d'ordre, jamais d'exclusion (3 appuis corrects sur 16 perdus en fr par un
filtre).

*Ajout du 15/12 (relecture).* Les questions Q1 à Q10 de `docs/ETUDE_SELECTION_CONTEXTUELLE.md` (§ 7) n'avaient pas été
reprises dans ce bilan. Elles ne sont donc pas tranchées par les décisions du 15/12. Elles sont inscrites au registre
comme questions ouvertes (`SEL.Q1` à `SEL.Q10`), avec leur rattachement éventuel (F-21, F-18.D7, I8, F-20).

#### V. Préférence entre preuves

**F-19. Le coût qui ne doit pas changer (Q2, constat 1).** Le critère historique n'est pas une minimisation globale : le
total d'hypothèses d'une preuve dépend des identifiants, sous l'historique comme sous toute politique. C'est un fait
nouveau.
- *Options.* (a) Le coût par candidat, L en clé primaire (état actuel). (b) La même chose, avec une garde de coût
  explicite (`preference: repli_cout`). Changer la minimisation elle-même est exclu.
- *Recommandation.* (a). (b) seulement si M3 montre des hausses de |Hs|.
- Résultats de M3 : voir F-20.

**F-20. Q9. Les critères d'adoption de la politique de rang comme défaut.**
- *Proposition.*
  - Condition dure : 0 changement de statut en calcul complet.
  - Le surcoût de temps et le taux d'`incomplet` sous des seuils fixés par la propriétaire.
  - Un gain à l'aveugle en M1(c).
- *Résultats M0 à M7 (15/12).* Détail dans `/home/user/donnees/bancs_phase1/v3/mesure_preference_c5f8ca7/RESULTATS.md`,
  avec les empreintes (H = `historique`, R = `rang_traduction_cumule`).
  - **Condition dure tenue.** En calcul complet, aucun statut ne change : 71 161 codes fr et 19 031 en, et 1 494 paires
    qui gardent leurs statuts, leur complétude, leur nombre de preuves et leurs solutions. En production, sur les
    documents complets des deux passes, aucun changement non plus. Les 70 394 codes conclus en fr et les 18 714 en sont
    identiques.
  - **Effet observé sur les témoins.** La part des premières preuves dont tous les sens sont plausibles (RG1) passe de
    9,1 % à 10,5 % en fr et de 18,9 % à 20,3 % en en. Sur tous les sens lexicaux, elle passe de 21,5 % à 29,8 % en en.
    Il s'agit d'une plausibilité des témoins, **pas d'une précision des codes**.
  - **M1 (c), la justesse à l'aveugle du sens témoin (15/12).**
    - *Détail.* `…/mesure_preference_c5f8ca7/m1c/depouillement/RESULTATS_M1C.md`, avec ses empreintes.
    - *Protocole.*
      - 240 éléments tirés au sort : 40 par langue et par strate. Les strates sont H_seul, R_seul (témoin d'une seule
        passe) et commun.
      - Deux annotateurs isolés par langue. Les feuilles ne montrent ni la politique, ni la strate, ni la notation.
      - La justesse est E2 = oui : le sens est celui du mot dans ce texte. Un E1 = non compte comme un échec.
    - *Accord avant adjudication.*
      - fr : κ E1 = 0,77 [0,67 ; 0,86] et κ E2 = 0,89 [0,75 ; 0,97].
      - en : κ E1 = 1,0 et κ E2 = 0,88 [0,80 ; 0,96]. En E1 anglais, les réponses sont presque constantes et l'IC n'est
        pas informatif.
    - *Adjudication.* Elle a suivi le protocole F-22 (b) : un arbitre a jugé seul les éléments, en lecture première
      scellée, avant de voir les avis.
      - 36 éléments adjugés (29 fr, 7 en).
      - 4 décisions révisées après lecture des avis, toutes en fr.
      - 5 incertains persistants.

    **Justesse du sens témoin, IC de Wilson à 95 %.** Lecture stricte : un incertain est un échec. Lecture indulgente :
    c'est un succès.

    | strate | fr stricte | fr indulgente | en stricte | en indulgente |
    |---|---|---|---|---|
    | H_seul | 12,5 % [5,5 ; 26,1] | 12,5 % | 10,0 % [4,0 ; 23,1] | 10,0 % |
    | R_seul | 25,0 % [14,2 ; 40,2] | 32,5 % [20,1 ; 48,0] | 45,0 % [30,7 ; 60,2] | 47,5 % |
    | commun | 10,0 % [4,0 ; 23,1] | 10,0 % | 20,0 % [10,5 ; 34,8] | 22,5 % |

    - *H_seul − R_seul* (Newcombe) :
      - fr : −12,5 pt [−29,2 ; +4,9] en stricte, −20,0 pt [−37,0 ; −1,6] en indulgente ;
      - en : −35,0 pt [−51,3 ; −15,6].
      
      Là où les deux politiques divergent, les témoins de R sont plus souvent justes. L'écart est net en anglais, et
      à la limite en français.
    - *Estimation par politique, pondérée par la population.* La strate commune pèse plus de 90 % de chaque
      estimation.
      - fr : H 10,2 %, R 11,2 %, soit R − H = +1,0 pt [−0,3 ; +2,4] en stricte et +1,7 pt [+0,3 ; +3,1] en indulgente.
      - en : H 19,3 %, R 22,0 %, soit R − H = +2,7 pt [+1,3 ; +4,0].
    - *Recomptage indépendant* par l'orchestrateur, à partir du jeu adjugé et de la clé : identique.
    - *Sensibilité.* L'annotateur A seul et l'annotateur B seul donnent les mêmes conclusions. Le seul mot outil
      (fr, strate commune) ne change pas l'écart entre strates.
    - *Constat le plus important.* Le gain de R est réel, mais petit. La justesse absolue des témoins reste très basse
      sous les deux politiques : de 10 à 22 %. La politique de rang ne résout donc pas la sélection des sens ; c'est
      l'objet du chantier C (F-18).
    - *Limites.*
      - n = 40 par strate ; un seul arbitre ; des annotateurs qui sont des modèles (F-21).
      - La justesse d'un sens témoin n'est pas la précision des codes (M4 (ii)).
  - **Constat 1 confirmé (Q2).** Le total d'hypothèses |Hs| d'une solution change dans 59 solutions fr (19 hausses,
    40 baisses) et dans 12 solutions en (7 hausses, 5 baisses). Les natures diffèrent dans 59 et 13 cas en production.
    La garde de coût (Q2, option (b)) supprimerait ces écarts, au prix d'un second parcours.
  - **Coût.** Le raisonnement fr prend environ 10 à 12 % de temps en plus (codage complet : 2 387 s → 2 673 s). En en,
    il ne change presque pas (277 s → 263 s).
  - **Sens sans rang (M0).** 53,7 % des sens de K en fr et 31,2 % en en n'ont pas de rang, surtout hors de WordNet.
    Les trois sens fr sans rang sont expliqués ci-dessous.
  - **Écart désormais expliqué (diagnostic du 15/12).** Sous R, il arrive encore qu'un sens de meilleur rang, à coût
    égal, ne soit pas retenu : 470 liens fr et 97 en, contre 15 543 et 3 283 sous H.
    - *Méthode.* Les 567 liens ont tous été rejoués en calcul complet.
    - *Résultat.* Tous viennent de la contrainte d'un seul sens témoin par occurrence (INC-1) et du cumul local de la
      v1 (Q4) :
      - (a) 184 fr et 72 en : le meilleur sens ne laisse aucun candidat à un atome suivant de la même occurrence,
        presque toujours un atome `type` ;
      - (b) 286 fr et 25 en : il est incompatible avec les choix précédents.
    - *Ce qui est exclu.* Aucun lien ne vient d'une différence de coût, d'un défaut de la mesure ou d'un défaut de
      l'implémentation.
    - *M0, les trois sens fr sans rang.*
      - `canard_siffleur` est un artefact de M0 : la clé testée était exacte, sans le pliage du moteur. Avec ce
        pliage, 9 faits fr gagnent un rang.
      - Les deux sens d'`efficacité` viennent d'une traduction DBnary précédée d'une espace insécable, que le
        constructeur de l'index ne rogne pas. Deux formes sont concernées.
      - *Décision de l'orchestrateur.* Normaliser les blancs de bord, y compris insécables, dans le constructeur de
        l'index des rangs. C'est une correction de forme, sans effet sur la sémantique. Elle sera faite avec un test,
        dans la PR de la préférence.
  - **Défaut opérationnel, indépendant de la politique.** La commande de production garde en mémoire toutes les lignes
    de sortie d'un lot et dépasse la pile de 3 Go à 600 documents. Il faut la corriger avant la campagne intégrale.
- *Décision à prendre par la propriétaire.*
  - **Les options :**
    - (a) adopter R comme défaut ;
    - (b) garder H comme défaut, avec R en option documentée ;
    - (c) attendre la mesure de la précision des codes (M4 (ii)).
  - **Ce qui est acquis :** la condition dure est tenue, et le gain à l'aveugle est positif mais petit (de +1 à
    +3 pt). Le surcoût est de 10 à 12 % du temps en fr.
  - **Les conséquences :**
    - (a) apporte un petit gain et ne change aucun statut, mais coûte du temps et laisse ouvert le constat 1 (Q2) ;
    - (b) ne change rien ;
    - (c) retarde la décision jusqu'à une mesure plus coûteuse.
  - **Recommandation :** (a) si le surcoût est sous le seuil que fixe la propriétaire, sinon (b). Aucune des deux ne
    dispense du chantier C.

#### VI. Méthode

**F-21. La justesse des annotations : une contre-annotation humaine ?**
- *Résultats.* Tous les annotateurs et adjudicateurs (P1, P2a, P2b, G0, précision c5, X7.1) sont des agents d'un même
  modèle. Le κ mesure la reproductibilité de la consigne, pas la justesse (D-6).
- *Options.* (a) Agents seuls, la limite étant déclarée. (b) Une contre-annotation humaine d'un sous-échantillon
  stratifié (de l'ordre de 10 à 15 % par campagne), avec le taux d'erreur des étiquettes finales et son intervalle.
  (c) Une adjudication humaine des seuls désaccords.
- *Conséquences.* (b) est la seule qui mesure la justesse. (c) ne la mesure pas sur les accords, qui sont la majorité.
- *Recommandation.* (b), au moins pour P1 et pour la précision c5, avant toute publication.

**F-22. Le protocole d'adjudication.**
- *Résultats.* L'adjudicateur voit l'élément et les deux avis, avec leurs justifications. Les avis sont anonymes et rangés
  au hasard. Il ne voit ni les sorties du moteur ni la classe d'attribution. Il tient un journal des règles, une règle par
  type d'ambiguïté. Il est du même fournisseur que les annotateurs.
- *Options.* (a) Le maintenir. (b) Un adjudicateur qui juge d'abord seul, avant de voir les deux réponses (aveugle
  total), en gardant les deux décisions. (c) Un adjudicateur humain.
- *Recommandation.* (b) pour les prochaines campagnes (P3, G1). Son coût est faible, et elle sépare l'effet d'ancrage.
- *Première application (M1 (c), 15/12).* L'arbitre a rendu 36 décisions. Il en a révisé 4 après avoir lu les avis
  anonymisés (11 %), chaque fois sur un argument. Les deux lectures sont gardées
  (`m1c/adjudication/arbitre/{lecture_premiere,decision_finale}/`). L'arbitre signale une frontière que les consignes
  ne fixent pas. Faut-il juger une glose générale qui couvre l'emploi (shield, E2 oui), ou suivre les lemmes du synset
  qui restreignent le référent (skin, E2 non) ? Le banc la garde comme une dépendance nommée de la consigne.

**F-23. Le registre des décisions (beads ou autre).**
- *Résultats.* L'étude factuelle de beads :
  - un binaire Go, avec une base Dolt ;
  - des effets sur git et les worktrees ;
  - des tickets ouverts sur les worktrees partagés ;
  - une compaction qui peut perdre de l'information.

  C'est une nouvelle dépendance et un nouveau langage dans la chaîne de travail.
- *Options.* (a) Ne rien ajouter : le bilan, la liste des tâches et le journal des délégations suffisent. (b) Adopter
  beads, hors des branches de code. (c) Un registre de décisions en texte dans le dépôt (`docs/REGISTRE_DECISIONS.md` :
  identifiant, date, question, options, décision, auteur, fichiers), sans dépendance.
- *Recommandation.* (c). (b) seulement si le besoin de coordination entre agents concurrents dépasse ce que (c) permet.

#### VII. Nouveaux arbitrages (15/12, soir)

**F-26. Préférence : la garantie G1 et le critère A (« deux phases »).**
- *Résultats.* La classe ne dépend que de l'ordre des candidats des atomes `nom` (théorème 1). Quand deux atomes `nom`
  sont couplés, le parcours actuel peut manquer une combinaison sans hypothèse (incomplétude sûre, § 6.1 bis) : 0 cas sur
  13 415 cas exécutables sans K Iconclass ; non mesuré sur les bancs réels de développement.
- *Options.* (a) Statu quo : G3, garantie par les tests. (b) G1 : le noyau ne demande aucune clé pour un candidat
  d'atome `nom` ; garantie structurelle, qui restreint le contrat de l'interface (§ 4.4). (c) Critère A : un parcours en
  deux phases, qui rend la classe complète, mais modifie `historique`, la référence, l'oracle et le critère de
  minimisation.
- *Recommandation.* (a) maintenant ; (b) si la politique de rang devient candidate au défaut (F-20) ; (c) seulement
  après une mesure de l'incomplétude sur les bancs réels, puisqu'elle change la référence.
- *Bloque.* Rien.

**F-27. Q_n et la complétude du document ; `necessaire: null`.**
- *Résultats.* Un calcul de Q_n interrompu rend le code incomplet ; la complétude du document est celle de tous ses
  codes ; l'exploitabilité d'un code exige celle du document (`codage.pl`, `code/7` ; `sortie_noyau.pl`). Une Q_n vidée
  n'est pas calculée, donc jamais interrompue : F-5 (a) ne peut que rendre des documents complets plus souvent. Mesure
  avant/après sur le corpus de développement en cours. Dans la sortie, `necessaire: null` désigne à la fois `aucune` et
  un calcul interrompu.
- *Options.* (1) Garder le couplage et le mesurer. (2) Découpler la complétude du document de Q_n. (3) Garder N0 pour
  le seul calcul de la complétude. Pour `null` : distinguer les deux valeurs dans la sortie (changement de format).
- *Recommandation.* (2), avec la distinction de `null`. Depuis INV-NEC, Q_n ne fonde aucune conclusion : son
  interruption ne cache rien, et la complétude devrait ne dépendre que de ce qui peut changer une conclusion. (3) garde
  un objet que l'on sait trop fort.
- *Bloque.* La fusion de F-5 (a), si la mesure montre qu'un code change d'exploitabilité.

**F-28. Renforcer la suffisante : Q1 (D-R0-renf), Q2 (A3), Q4 (A-4).** Suite de F-4 ; D-R0-éq a été tranchée par
l'orchestrateur (§ D-9).
- **Q1.** Une ligne dont la suffisante exige plus que le libellé (Q_s ⊑ Φ pour toute lecture admissible), avec la
  preuve écrite, peut-elle être `compilee` ? (a) Oui, note `renforcee(Regle)`, au plus `etablissable` (gel A8). (b) Non,
  `partielle`. (c) Un statut nouveau `compilee_renforcee` (format, codage, sortie, validateur). Recommandation : (a) ;
  aucune conclusion que le libellé ne garantit pas, au prix du rappel ; INV-NEC n'est pas touché.
- **Q2.** Une personne héritée d'un récit ou d'un gabarit, que la lecture ne relie à rien, rend-elle la ligne
  `compilee` ? (a) Non (statu quo D18). (b) Oui, « présence héritée = participation ». (c) Oui, si le libellé est
  autonome (tous ses arguments écrits), comme renforcement. Recommandation : (a) maintenant, (c) après Q1. Contre-exemple
  à (b) : 11H(KILIAN)682 en, « their corpses are buried ».
- **Q4.** Les 646 lignes `construction_modale(possible)` (316 en, 330 fr), aujourd'hui `non_prise_en_charge`,
  peuvent-elles recevoir une suffisante qui exige le contenu modalisé ? (a) Non. (b) Oui, renforcement, avec Q_n sans la
  région (dépend de Q1). (c) Une catégorie unique « facultatif » pour fréquence et possibilité. Recommandation : (a)
  jusqu'à Q1, puis (b) si Q1 (a).
- *Bloque.* Les lots de récupération qui renforcent (aspects « groupe », rencontres, fusions de variables).

**F-29. Q3 (sous A4, F-8) : instancier un gabarit à nom par un nom absent de l'index** (« 25G41(ROSE) » hors des
notations publiées ; 10 158 occurrences d'usage). (a) Non. (b) Oui sous A4 (a), clé de nom exacte. (c) Oui, avec
variantes. Recommandation : (a), défaut actuel. *Bloque.* Rien.

**F-30. Le guide d'adjudication v2.2.**
- *Résultats.* Les décisions ordinaires et celles fondées sur une règle sont reproduites à plus de 90 % ; les accords
  rouverts ne le sont qu'aux deux tiers. Constats : pas de classement pour un accord confirmé ou maintenu ; échappement
  des apostrophes dans les clés ; « female saint » (lettre du § 5.2 contre la pratique) ; R-25 contre § 5.6 pour un nom
  d'action écrit comme référent ; lecture de « implique » (§ 6) ; frontière entre désaccord de forme et erreur
  d'annotation.
- *Options.* (a) La v2.2 précise ces points pour les campagnes futures ; les décisions passées sont gardées telles
  quelles. (b) En plus, une réadjudication à l'aveugle des accords rouverts non reproduits, par un troisième lecteur.
  (c) En plus, l'exigence d'un second arbitre pour toute réouverture d'un accord.
- *Recommandation.* (a) et (c) ; (b) seulement pour les points qui changent une valeur de la référence de
  développement.
- *Bloque.* Rien.

## 5. Prochaines étapes

### 5.1 Au 08/12 (conservé)

1. Selon la décision A, la couche d'ordre et de présentation (b) et (c), qui ne touche pas au noyau.
2. La tranche 2 : identifiants individuels et noms propres (dc-017#2).
3. Le contrôle de fraîcheur des autres index de la base, puis leur reconstruction.
4. Le lecteur : appliquer F1 aux textes, les limites (« witch burning at the stake »), le défaut `ordre_k`.
5. L'archivage des mesures sur `donnees/banc-graphes`, après vérification des licences.
6. La campagne sur les ressources intégrales, obligatoire avant toute publication, à lancer après la décision A.

### 5.2 Au 15/12, après les décisions de la propriétaire

1. **Récupération constructive (chantier A).** F-11 (c) rapidement : banc stratifié à deux juges du § 6.2, puis (b) si
   la restriction est qualifiée ; règles de récupération sous F-4 (a) ; F-28 (renforcement) ; F-12 (révision de
   FONDEMENTS § 3.2) ; mesure de S23 (F-9) et de S15 (F-10).
2. **Alignements lexicaux français (chantier B).** O1, O2 et O3 en parallèle, comparés sur la précision des couples, la
   couverture, la précision du codage libre et les omissions ; règle d'attribution v2 (F-14) ; diagnostic O7 ; suites de
   l'étude de licences O5/O6.
3. **Sélection contextuelle (chantier C).** D1 à D6 selon F-18 ; trois pertinences distinguées ; I8 maintenu.
4. **Noyau.** G1 (F-26 (b)) avec revue ciblée ; mesures de l'incomplétude (F-26), des conflits d'alias (F-2) ; F-27 et la
   fusion de F-5 (a) ; documentation de la minimisation locale (F-19).
5. **Méthode.** Contre-annotation humaine (F-21) : feuilles, consignes, protocole, charge ; guide v2.2 (F-30) ;
   adjudication à lecture première (F-22) ; protocole de qualification renforcée (F-24) avant tout tirage du scellé.
6. **Campagne comparable au 14/12**, après la reconstruction des index et les premières récupérations.

Mesures : `/home/user/donnees/bancs_phase1/v3/mesure_noyau04_6f09031/` (état final), `mesure_noyau04_3eccd53/` (qualification du 07/12), `etude_hypotheses_kic/`, `etude_selectivite_c5/`, `diagnostic_co022/` ; `/home/user/donnees/k/etude_chargeur_iconclass/`.
