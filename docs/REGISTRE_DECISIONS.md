# Registre des décisions

Registre textuel et versionné des décisions du projet (décision F-23 (c) de la propriétaire, 15/12). Il ne dépend
d'aucun outil : on le lit et on le modifie comme tout document du dépôt, et git en garde l'historique.

## Règles du registre

- **Une entrée par décision**, avec : identifiant, date, question, options, décision, auteur, conditions et réserves,
  suites, fichiers. Les options écartées restent écrites.
- **Rien ne s'efface.** Une décision révisée garde son entrée ; une nouvelle entrée la remplace et chaque entrée renvoie
  à l'autre (« remplacée par », « remplace »).
- **Auteur.** `propriétaire` pour une décision de la propriétaire ; `orchestrateur` pour une décision prise dans le
  cadre qu'elle a fixé (révisable par elle). Aucun agent ne prend une décision de la propriétaire : il la formule, avec
  ses options, dans la section « Questions ouvertes ».
- **Identifiants préfixés.** Plusieurs documents emploient les mêmes noms courts (« Q1 » désigne quatre questions,
  « D1 » deux). Le registre les préfixe toujours par leur document ou leur arbitrage : `F-28.Q1`, `F-18.D1`,
  `SEL.Q1` (`docs/ETUDE_SELECTION_CONTEXTUELLE.md`, § 7), `Q1-exh` (`docs/DECISION_Q1_EXHAUSTIVITE.md`), `PREF.Q1`
  (`docs/POLITIQUE_PREFERENCE.md`, § 10 et 12), `O3.Q1` (étude O3).
- **États d'une entrée.** `décidée` ; `en cours d'exécution` ; `exécutée` (avec la PR) ; `remplacée`. Les suites
  renvoient aux PR et aux mesures.
- **Antériorité.** Les décisions antérieures au 15/12 restent dans leurs documents (`DECISIONS.md` D1 à D20,
  `docs/DECISIONS_PHASE1.md`, `docs/BILAN_NOYAU_0_4.md` § 4.A à D-9). Le registre ne les recopie pas ; il commence
  avec les arbitrages F-0 à F-30 du bilan numéroté.

Les options et leurs conséquences détaillées sont dans `docs/BILAN_NOYAU_0_4.md`, § 4.F ; ce registre en donne le
résumé et la décision. Décisions de la propriétaire du 15/12 : message du 15/12 sur le bilan #43 (sections I à IX),
reproduites ci-dessous sans reformulation de leur portée. Les précisions ajoutées par l'orchestrateur sont
marquées « *(glose de l'orchestrateur)* ».

---

## I. Noyau et individus

### F-0. Décisions autonomes de l'orchestrateur depuis le 14/12
- **Date :** 15/12. **Auteur :** propriétaire (ratification). **État :** décidée.
- **Question :** ratifier les décisions prises par l'orchestrateur (B5 (b'), précondition INV-X1, § 6.2 et 6.3 du
  chantier A, règle d'attribution du chantier B, PREF.Q1 à PREF.Q8).
- **Décision :** ratifiées, **sous réserve de conserver explicitement leurs limites**, notamment celle de B5 : la règle
  est par couple ; la lecture exacte (un chemin qui évite des couples interdits) est NP-complète ; la limite du nœud
  intermédiaire reste déclarée (`docs/NOYAU_0_4.md`, § 6) ; B5 ne fait que retirer des preuves.
- **Fichiers :** `docs/NOYAU_0_4.md` § 6 ; `docs/POLITIQUE_PREFERENCE.md` § 12.

### F-1. Clôture d'une désignation par postulat ; source de la clôture en production (P-1)
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** clôture par postulat (a) fait certain affiché dans `postulats`, (b) vaut absence, (c) `complet`
  seulement ; source (a) aucune, (b) relecteur humain nommé clé par clé, (c) règle par ressource qualifiée, (d) postulat
  du K nommé.
- **Décision :** postulat **(a)**, avec B1 et l'affichage systématique des postulats nécessaires. Source : **(a)
  maintenant, puis (b)** sur les clés prioritaires. **Pas de clôture générale conventionnelle**. *(Glose de l'orchestrateur : (d) est donc écartée ; (c) n'est ni
  retenue ni écartée.)*
- **Réserves :** une clôture postulée n'est pas une attestation empirique ; elle ne suffit jamais, à elle seule, à
  qualifier une donnée d'entraînement comme fiable.
- **Suites :** dresser la liste des clés prioritaires (les plus fréquentes des bancs) et le protocole de relecture (b).
- **Décision du 17/12 (propriétaire) :** pas encore de relecteur humain. Deux campagnes distinctes :
  **A. qualification fonctionnelle** sur un K synthétique représentatif et versionné (individus, alias certains et
  incertains, distinctions certaines, homonymes, désignations ambiguës, clôtures attestées et postulées, conflits entre
  alias et distinctions), avec mesures de F-2, F-3 et F-26, contre-exemples ciblés, oracle indépendant et tests de
  mutation ; **B. préparation de la qualification documentaire** : 20 à 50 clés prioritaires, leurs individus
  candidats, leurs sources et leurs ambiguïtés de désignation, et une procédure de relecture humaine (périmètre,
  critères d'exhaustivité). L'attestation humaine d'exhaustivité n'est pas un prérequis à la qualification du
  fonctionnement logique ; les tests du noyau ne l'attendent pas. **Aucune exhaustivité réelle ne s'infère de la seule
  présence d'individus dans K ; aucune clôture par postulat n'est présentée comme une attestation empirique.** La
  propriétaire n'est sollicitée à nouveau pour F-1 que lorsqu'une attestation humaine concrète est nécessaire, avec un
  dossier (clés, sources, charge de relecture).
- **Exécution (17/12) :** **A** : jeu KSA-2 (77 cas ciblés, 27 000 cas générés à graines fixes, couche compilée),
  deux oracles indépendants, 27 mutants tués sur 27 ; mesures dans `docs/mesures/CAMPAGNE_A_1712.md`. Elle a révélé
  le défaut G-8 du constructeur (clôtures par relation jamais compilées, PR #60) et des écarts au contrat (Q-A1 à Q-A4),
  regroupés pour arbitrage. **B** : dossier présenté le 17/12 (48 clés, 174 individus candidats, procédure de relecture,
  charge estimée 38 h pour 20 clés, 109 h pour 48 ; archive `donnees/banc-graphes`, `etudes_1712/campagne_b_1712/`).
  Relecture non faite. Q-A4 constaté : un code fondé sur une clôture postulée est aujourd'hui `exploitable` sous usage
  `normal`, contre la réserve ci-dessus ; latent (aucun K livré n'a de clôture).

### F-2. Alias non certain contre `distincts` certain (option (c) de B5)
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** : le conflit reste dans K, neutralisé par le noyau pour INC-5. **Mesurer la fréquence des
  conflits dans le K Iconclass avant toute modification des invariants de K** ((b) invariant de construction, (c) alias
  « contesté » : non retenues pour l'instant).
- **Mesure du 17/12 (orchestrateur) :** sur K Iconclass construit avec l'AAT extraite par SPARQL le 17/12
  (`explicit.zip` n'est plus servi par le Getty), 0 conflit, 0 incomplétude sur 7 certifications à au moins deux noms
  (Wilson 95 % [0 ; 0,35]). **Résultat non informatif** : ce K ne déclare aucun individu, aucun alias, aucune
  distinction (archive `donnees/banc-graphes`, `mesures_1712/f26_f2/`).
- **Suite (17/12) :** mesure sur le K synthétique de la campagne A (voir F-1).
- **Mesure du 17/12, campagne A (K synthétique KSA-2) :** familles F8 générées, 2 429 instances à conflit sur 3 000
  (81,0 % [79,5 ; 82,3], par construction de la famille), 1 654 directs isolés, 775 sur chemin. Limite B5 observée :
  162 instances où K est plus fort que K sans les arêtes réfutées. Sur la couche compilée : 0 conflit, **par structure**,
  car le constructeur n'émet aucun alias ni aucune distinction non attestés (question Q-A1 ouverte). **Ces taux n'ont
  aucune valeur de population** (`docs/mesures/CAMPAGNE_A_1712.md`).

### F-3. INC-6 sous B5
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** maintenir. **Revenir sur INC-6 si les mesures démontrent une perte significative de preuves
  pertinentes** ((b), changement non monotone, demanderait revue de sûreté, oracle et différentiel).
- **Suite (17/12) :** mesure sur le K synthétique de la campagne A (voir F-1).
- **Mesure du 17/12, campagne A :** F8 générées, perte due à INC-6 sur 942 instances sur 3 000 (31,4 %), dont 526
  (17,5 % [16,2 ; 18,9]) qu'INC-6 « par arête » (instrument de diagnostic, non sûr par couple) aurait évitées ; l'oracle
  sémantique confirme que ces 526 conclusions valent dans tout monde admissible. Taux sans valeur de population : la
  décision de revenir sur INC-6 attend des fréquences réelles (campagne B), question Q-P1.

## II. Compilation Iconclass (chantier A)

### F-4. D-R0 : règles de récupération (qui ajoutent des conclusions)
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)**, règle par règle, sous les cinq conditions : preuve Q ⊑ Φ (ou de sa sorte) écrite et revue ;
  tests écrits avant ; contrôles mécaniques passés ; mesure sur la partition de développement ; statut au plus
  `etablissable` jusqu'au banc indépendant. **Aucune autorisation de la propriétaire n'est requise pour une règle
  conforme à ce cadre** ((b) et (c) écartées).

### F-5. A7 : la requête nécessaire Q_n
- **Date :** 15/12 (premier message). **Auteur :** propriétaire. **État :** exécutée : (b) PR #41 ; (a) PR #54,
  fusionnée le 17/12 après la mesure de F-27 (PR #47). Le relevé des écarts de `test_chaine_ci_flux.py` demandé par
  la propriétaire le 17/12 (champs du protocole 1.3, métadonnées de version, changements sémantiques ; aucune
  référence historique régénérée d'après le code testé) est à rendre.
- **Décision :** **(b), puis (a)**, maintenue le 15/12.

### F-6. A3 et (d3) : libellés ambigus, indice « l'autre langue énumère aussi »
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **A3 (a)** (la rencontre), dans le périmètre restreint proposé {énumération, alternative,
  coprésence, paire}, et **(d3) (c)** (l'indice remplacé par la rencontre).
- **Réserves :** la rencontre ne doit pas devenir une solution générale aux coordinations ambiguës ; **la
  compatibilité avec toutes les lectures admissibles doit être établie**. *(Glose de l'orchestrateur : pour chaque usage.)*
- **Écart au 15/12 :** la rencontre n'est pas implémentée et l'indice (d3) est encore actif dans le code (`fidelite.pl` :
  208 unions qui ne tiennent qu'à lui, dont 41B2 « hearth and stove »). Condition de sûreté posée par le bilan : l'exclusion
  du thème, de l'objet composé et de la possession doit être complète, et mesurée d'abord.

### F-7. A1 : formes positives des fonctions reconnues
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(b), puis (a)**. Exploiter d'abord le langage existant ; **toute extension importante doit être
  motivée par des limites d'expressivité démontrées**.

### F-8. A2, A4, A5, A6
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **A2 (a)** (note `recuperee(R)`, famille indexée par règle), **A4 (a)** (désignation par le nom après
  qualification sur S13 et S19), **A5 (b)** (clôture par les descendants au codage, héritage typé), **A6 (a)** (autres
  sources de la lecture admises, avec citation).
- **Réserves :** qualification **par construction et par règle** ; **héritage typé** ; **provenance explicite** des
  informations utilisées.

### F-9. R-ctx : « X ~ Y », « contexte : termes »
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée (mesure d'abord).
- **Décision :** **mesurer la strate S23 avant toute décision.** La coprésence ne suffit pas à démontrer une relation
  contextuelle. La ligne reste `partielle` en attendant ((a) et (b) restent ouvertes).

### F-10. Défauts et sujets : E2b, « (in general) », E2a
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **E2b (c)** (`partielle`) jusqu'à V7, **puis nouvel arbitrage avant l'introduction d'INC-7** (la
  bascule vers (a) n'est pas acquise) ; **E2a (b)** jusqu'après V3 ; **« (in general) » : attendre les résultats de la
  strate S15**.

### F-11. Le § 6.2 : maintenir, restreindre ou adjuger
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée ; (c) à réaliser en priorité.
- **Décision :** **maintenir (a)**, **réaliser (c)** (banc stratifié à deux juges), **puis envisager (b)** si la
  restriction est effectivement qualifiée. *(Glose de l'orchestrateur, d'après la recommandation et non la décision :
  « qualifiée » s'entend d'une restriction qui garde les infidèles hors de `compilee`.)*
- **Motif noté par la propriétaire :** 33 lignes fidèles sur 40 [0,68 ; 0,91] indiquent que le contrôle actuel peut
  être excessivement conservateur. **Étude à mener rapidement.**

### F-12. « Sûr d'abord » contre FONDEMENTS § 3.2
- **Date :** 15/12. **Auteur :** propriétaire. **État :** exécutée (PR #46 : `docs/FONDEMENTS.md` § 3.2, révision du
  15/12).
- **Lecture retenue par l'orchestrateur, confirmée par la propriétaire le 17/12** (question `F-12.lecture` fermée) : l'union est gardée pour les énumérations et alternatives reconnues par C1 (sans l'indice
  (d3), que F-6 remplace par la rencontre) ; la rencontre A3 (F-6) produit une suffisante renforcée, distincte de
  l'union, et n'est pas encore implémentée.
- **Précisions de la propriétaire (17/12) :** la rencontre A3 n'est pas une règle générale de conjonction ; elle doit
  garantir que la requête implique chacune des lectures admissibles dans le périmètre autorisé ; elle porte
  `renforcee(Regle)`, respecte le plafond `etablissable` et demande la preuve, la revue et la qualification de F-4 et
  F-28. L'indice (d3) n'est remplacé qu'avec ces garanties ; les cas non résolus restent `partielle`.
- **Contradictions relevées, traitées le 16/12 (PR #46, après la fusion de G1, PR #45) :**
  - FONDEMENTS § 3.3 (« or », « and/or » sans condition, alors que C1 les soumet à son critère) : révision du 16/12 du
    § 3.3 ; la ligne du tableau est complétée, non remplacée ;
  - date de « sûr d'abord » (24/11 ou 25/11) : consignée le 24/11 (commit 16240e8) ; « 25 novembre » est la date portée
    par FONDEMENTS, conservée, avec une note ;
  - commentaire périmé en tête de `oedipamaas/socle/definitions.pl` (« classe : une union de têtes ») : corrigé
    (commentaire seulement, aucun code) ;
  - NOYAU § 4.3 omettait la clé de politique et l'exception G1 : le choix des appuis donne l'ordre sous une politique et
    G1 ; la phrase « garanti que par les tests de G3 », devenue fausse avec G1, est corrigée, comme la phrase
    correspondante de POLITIQUE_PREFERENCE § 6.1 ter.
- **Décision :** **(a)** : réviser FONDEMENTS § 3.2 sans attendre (union seulement pour les énumérations reconnues, A3 ;
  ailleurs `partielle` ; pas de règle générale de conjonction ; renvoi à Q1-bis).

### F-13. A8 : gel des familles
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** A8 ratifié ; **gel des familles jusqu'à leur qualification** (aucune justification de famille ni
  attestation d'exhaustivité avant).

### F-24. Tailles du banc indépendant de compilation ; passage au scellé
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée ; scellé non tiré.
- **Décision :** **(a) en deux phases (c)** : 60 `compilee` et 20 non `compilee` par strate × langue, phase 1 (S3, S7,
  S8, S9, S10, S12, S13, S14, S16, S17) puis phase 2.
- **Réserves :**
  - distinguer **la qualification initiale d'une construction** et **la qualification des familles destinées à produire
    automatiquement des données d'entraînement** ;
  - les familles prioritaires pour cette production reçoivent une **qualification statistique renforcée, pouvant
    atteindre 300 cas ou davantage** selon les objectifs de précision ;
  - tenir compte des dépendances entre notations apparentées (groupes de fratrie), des tailles effectives des
    échantillons, des intervalles de confiance et des limites de l'annotation par agents ;
  - **ne pas tirer ni ouvrir le jeu scellé avant la fixation définitive du protocole.**
- **Suites :** protocole de qualification renforcée à écrire (taille effective sous dépendance, objectifs de
  précision par famille) avant tout tirage.

### F-25. Φ et les conditions des ancêtres
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(c)** : deux mesures distinctes, **fidélité au libellé local** et **fidélité à la notation
  contextualisée dans sa hiérarchie**.
- **Réserves :**
  - pour la qualification finale destinée à la production, la fidélité au seul libellé local **ne suffit pas** lorsqu'une
    contrainte pertinente héritée est absente ;
  - distinguer les véritables relations de **subsomption sémantique** des relations hiérarchiques **documentaires,
    thématiques et narratives** ; **ne pas transformer automatiquement toute hiérarchie Iconclass en héritage logique.**

### F-28. Renforcer la suffisante (F-28.Q1, F-28.Q2, F-28.Q4)
- **Date :** 15/12. **Auteur :** propriétaire. **État :** en cours d'exécution : Q1 (a) implémentée et fusionnée
  (PR #44, 16/12 ; spécification `docs/RENFORCEMENT_SUFFISANTE.md`, registre des règles de renforcement vide) ; Q2 (a)
  est l'état du code ; Q4 (b) attend la fusion de F-5 (a).
- **Décision :**
  - **F-28.Q1 (a)** : une suffisante renforcée peut être `compilee` si son implication vers **toutes** les lectures
    admissibles du libellé est établie, documentée et revue. La note `renforcee(Regle)` reste explicite ; **pas de
    nouveau statut logique** pour l'instant. Les mesures distinguent toujours **compilations équivalentes** et
    **compilations suffisantes renforcées**. Une compilation renforcée reste **au plus `etablissable`** jusqu'à
    qualification indépendante.
  - **F-28.Q2 (a)** maintenant ; (c) étudiable après Q1, seulement si le caractère autonome du libellé et la validité de
    l'implication sont démontrés. **La présence héritée d'un personnage ne vaut jamais automatiquement participation.**
  - **F-28.Q4 (b)** après Q1, sous les mêmes garanties. **Ne pas fusionner fréquence, possibilité et caractère
    facultatif dans une catégorie unique** ((c) écartée).

### F-29. Instancier un gabarit à nom par un nom hors index
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)**. **Aucune notation hors index dans les sorties qualifiées.** Une instanciation exploratoire de
  gabarits pourra être étudiée séparément, sans être confondue avec une notation Iconclass effectivement publiée.

### F-30. Guide d'adjudication v2.2
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a) et (c)** (v2.2 pour les campagnes futures ; second arbitre pour toute réouverture d'un accord) ;
  **(b) pour les seuls cas qui ont une incidence sur la référence de développement**, en conservant les versions
  précédentes.

## III. Lexicalisation française (chantier B)

### F-14. Ambiguïté de `pivot_polysemique`
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(c)** : garder les deux lectures (large 38,8 %, stricte 25,5 %) ; **écrire la règle d'attribution v2
  avant toute nouvelle campagne.**

### F-15. Les 26 couples incohérents
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** : hors classe, avec leurs bornes (47,0 % à 51,1 %). Un contrôle indépendant ciblé est
  possible, **sans modifier rétrospectivement les résultats initiaux**.

### F-16. K français : O1 à O7
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée ; études O3 et licences rendues le 15/12.
- **Décision :**
  - **O1** (classes de preuve et provenance dans K) et **O2** (pivots monosémiques) validées **comme variante
    expérimentale** ;
  - **O3 devient un objectif prioritaire du chantier B** : étude bibliographique, spécification et prototypes
    d'alignement au niveau du sens (sens sources DBnary → synsets) ;
  - O1, O2 et O3 sont préparées **en parallèle** et comparées sur : précision des couples lexicaux, couverture lexicale,
    précision du codage libre, omissions ;
  - **O1 améliore la provenance et le classement, il ne corrige pas les alignements faux** : ne pas confondre les deux
    objectifs ;
  - les couples dont l'alignement est **démontré faux** doivent être distingués des couples **simplement incertains** ;
    ne pas conserver indéfiniment une erreur connue sous prétexte qu'elle est hypothétique ;
  - **O5 et O6** : étude de licences et de pertinence avant intégration ;
  - **O7** : diagnostic séparé pour les verbes et les adjectifs, sans extrapoler les résultats nominaux.
- **Décision du 17/12 (propriétaire), au vu des prototypes O1, O2, O3-A (PR #50) :** aucune variante ne réduit encore
  assez les erreurs sans perte importante de couverture. **« Qualifier sans retirer »** est validée comme baseline
  expérimentale. La recherche d'alignements au niveau du sens se poursuit, en distinguant précision lexicale, rappel
  lexical et effets réels sur le codage libre. **Aucune restriction étudiée n'est intégrée automatiquement dans K de
  production.**
- **Fichiers :** études du 15/12 : `/home/user/donnees/etudes/o3_alignement_sens/ETUDE_O3.md`,
  `/home/user/donnees/etudes/licences_o5_o6_d7/ETUDE_LICENCES.md`.
  Archive : branche `donnees/banc-graphes`, dossier `etudes_1512/`.

### F-17. Indications de sens de DBnary
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **diagnostiques** tant que leur fiabilité n'est pas qualifiée ; elles peuvent être étudiées comme
  **signal expérimental dans O3**. *(Glose de l'orchestrateur : toujours rapportées en ablation.)*

## IV. Désambiguïsation et pertinence iconographique (chantier C)

### F-18. D1 à D7 (critère E3)
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **F-18.D1 (b)**, en conservant les sous-critères séparés ; **F-18.D2 (a) puis (b)** ; **F-18.D3 (b)** ;
  **F-18.D4 (b)** ; **F-18.D5** : C1 à C7 ratifiés ; **F-18.D6 (b)**, 15 % de contre-annotation humaine ; **F-18.D7** :
  étude des licences (rendue le 15/12, voir F-16).
- **Maintenu :** **I8** : E3 n'est jamais une exclusion logique ni une condition de vérité.
- **Réserve :** distinguer la **pertinence iconographique générale d'un sens**, sa **pertinence dans un texte donné** et
  la **pertinence de la notation Iconclass proposée**.

## V. Préférence entre preuves

### F-19. Le coût qui ne doit pas changer
- **Date :** 15/12. **Auteur :** propriétaire. **État :** exécutée (PR #46 : `docs/POLITIQUE_PREFERENCE.md` § 6.1 ter,
  `docs/NOYAU.md` § 4.3) ; la règle « pas de second parcours sans intérêt démontré » reste en vigueur.
- **Décision :** **(a)** provisoirement. **Documenter que la minimisation actuelle est locale et non globale**, ainsi
  que les variations du nombre total d'hypothèses observées dans M3. **Pas de second parcours coûteux** sans
  démonstration de son intérêt scientifique ou opérationnel.

### F-20. La politique de rang comme défaut
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(b)** : `historique` reste la politique par défaut ; `rang_traduction_cumule` reste une politique
  **expérimentale documentée**. Motif : gains de justesse des sens témoins trop modestes (+1 à +3 pt), surcoût français
  (10 à 12 %), aucun gain démontré sur la précision des codes.

### F-26. Garantie G1 et critère A
- **Date :** 15/12. **Auteur :** propriétaire. **État :** en cours d'exécution : G1 exécutée (PR #45, fusionnée le
  16/12, revue Opus faite) ; mesure de l'incomplétude sur bancs réels faite le 17/12, non informative (K sans
  individus, voir F-2) ; reprise sur le K synthétique de la campagne A (F-1).
- **Décision :** **(b), garantie structurelle G1** : la politique de préférence ne peut pas modifier l'ordre des
  candidats des atomes `nom` ; la restriction est **inscrite dans le contrat de l'interface**, pas seulement garantie
  par G3 et des tests. **Revue ciblée** de la modification. **Critère A et parcours en deux phases : ne pas les
  implémenter** ; mesurer d'abord la fréquence de l'incomplétude sur les bancs réels avec K Iconclass et ses
  conséquences sur la couverture.
- **Mesure du 17/12, campagne A :** famille F9 générée, 277 certifications incomplètes sur 2 781 à au moins deux noms
  (10,0 % [8,9 ; 11,1]) ; le crochet de mesure et la recherche exhaustive de l'oracle s'accordent sur 27 080 instances.
  Le critère A, simulé dans l'oracle seulement, changerait ces 277 statuts. Sans clôture certaine, il n'y a aucune
  incomplétude (ce qui explique le zéro des bancs réels). Taux sans valeur de population (Q-P1) ; le critère A reste non
  implémenté.

## VI. Méthode scientifique

### F-21. Justesse des annotations
- **Date :** 15/12. **Auteur :** propriétaire. **État :** en cours d'exécution (préparation : PR #46 ; **contre-annotation
  non réalisée**).
- **Détail de l'état :** protocole, consignes, gabarits et charge préparés (`docs/CONTRE_ANNOTATION_HUMAINE.md`) ;
  décisions de mise en œuvre ouvertes (`CAH.Q1` à `CAH.Q14`).
- **Décision :** **(b)** : contre-annotation humaine **stratifiée de 10 à 15 % par campagne**, incluant des éléments sur
  lesquels les agents étaient d'accord. Préparer les feuilles, les consignes, le protocole et une estimation de la
  charge humaine. **Ne pas présenter cette validation comme réalisée tant qu'elle ne l'est pas.**

### F-22. Protocole d'adjudication
- **Date :** 15/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(b)** : l'adjudicateur juge d'abord seul (aveugle total), puis voit les avis ; **les deux lectures de
  l'arbitre sont conservées**.

### F-23. Registre des décisions
- **Date :** 15/12. **Auteur :** propriétaire. **État :** exécutée (ce document).
- **Décision :** **(c)** : registre textuel versionné dans le dépôt. Pas de nouvelle dépendance à beads pour le moment.

## VII. Nouveaux arbitrages

### F-27. Q_n et la complétude du document ; `necessaire: null`
- **Date :** 15/12. **Auteur :** propriétaire. **État :** exécutée : PR #47 fusionnée le 17/12, CI verte. **Résultat validé
  par la propriétaire le 17/12**, avec la réserve que le corpus ne contient aucun code actuellement exploitable.
- **Exécution (16/12) :** protocole de sortie **1.3** : `complet` (décisionnel), `complet_diagnostic`,
  `necessaire_etat` ∈ {`absente`, `calculee`, `interrompue`, `mal_formee`}, `interruption_diagnostique`. Mesure avant
  la fusion de F-5 (a) : sans pression de temps, rien ne change ; sous un délai de 30 s, 8 documents incomplets avec main
  contre 1 avec le découplage ; les 1 858 gains de complétude reproduisent exactement le calcul sans limite (0 écart),
  aucune perte ; aucun code nouvellement exploitable sur ce corpus. Résultats : corps de la PR #47 et
  `/mnt/project-files/f27/RESULTATS_F27.md`. F-27 ne bloque plus F-5 (a).
- **Décision :** **option (2)** : découpler la condition nécessaire Q_n de la complétude décisionnelle du document.
  Distinguer **la complétude des calculs susceptibles de modifier une conclusion**, **la complétude des calculs
  diagnostiques** et **l'exploitabilité effective des codes**. L'interruption d'un calcul diagnostique ne rend pas
  inexploitable une conclusion indépendante, mais reste visible. Le format de sortie distingue **une condition
  nécessaire absente** et **un calcul de condition nécessaire interrompu**. L'évolution du protocole est versionnée et
  documentée.
- **Condition :** avant la fusion de F-5 (a), mesurer les effets du découplage sur la complétude, l'exploitabilité, les
  statuts, les preuves et les interruptions ; vérifier que tout code nouvellement exploitable l'est pour une raison
  conforme au nouveau contrat, et non par la suppression d'une garantie.

## VIII. Priorités de développement (15/12)
- **Auteur :** propriétaire.
- Trois objectifs mesurables : (1) **la récupération constructive de compilations sémantiquement fidèles** ; (2) **la
  correction structurelle des alignements lexicaux français** ; (3) **l'amélioration de la sélection contextuelle des
  sens et de la pertinence effective des codes**.
- **Le noyau ne doit plus être étendu systématiquement lorsque les erreurs proviennent de la compilation ou de K.**
- Préparer **une nouvelle campagne comparable à la baseline du 14/12** sur la précision du codage libre, après la
  reconstruction des index et l'intégration des premières récupérations constructives. Distinguer les gains obtenus
  **par abstention**, **par correction des connaissances**, **par amélioration de la compilation** et **par sélection des
  preuves**.
- Objectif de la V1 : démontrer des propriétés formelles **et** produire des annotations Iconclass empiriquement
  fiables et utilisables pour l'entraînement d'un modèle.

## IX. Bilan et intégration (15/12)
- **Auteur :** propriétaire.
- Le bilan #43 (`docs/BILAN_NOYAU_0_4.md`) est le **document historique de référence**. Les décisions y sont intégrées
  (§ D-10) sans effacer les résultats antérieurs ni les options écartées. Fusion de la PR #43 autorisée après
  vérification de la cohérence documentaire.
- Les travaux conformes aux décisions validées se poursuivent en autonomie. Les nouveaux arbitrages réellement
  structurants sont regroupés ; les chantiers indépendants ne sont pas suspendus dans l'attente des réponses.

## X. Récupération constructive et conventions du moteur (16/12)

Les quatre questions F-31 à F-34 viennent de l'analyse formelle des conventions du moteur et du guide (étude hors
dépôt : `/home/user/donnees/etudes/compilation_A_1412/conventions_moteur_guide/ANALYSE.md`, § 8, avec ses
contre-modèles exécutés). Le résultat qui les motive : l'équivalence supposée entre un génitif du moteur
(`relation(N, de, X)`, « prophéties d'Ézéchiel ») et un rôle du guide (`role(E, agent, X)`) est fausse dans les deux
sens ; elle avait servi à juger fidèles 11 lignes F1 du lot 1.

### F-31. Le pont entre un complément prépositionnel et un rôle (Q-A)
- **Date :** 16/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) l'équivalence génitif = rôle (démontrée non valide) ; (b) un pont dirigé dans K, rôle ⇒ sens de la
  préposition, attesté par une ressource : la perte devient une perte de précision nommée (`affaiblie`, P5) ; (c) aucun
  pont : `deformee`.
- **Décision :** **(b) comme cible, (c) en attendant le pont.** L'équivalence (a) est écartée.
- **Conséquences :** dans les deux cas, les lignes concernées sont non conformes. Pour les juges de fidélité, une
  hypothèse de vocabulaire ne sert à accepter une ligne que si τ(Φ) ⊑ Φ. Le pont (b) est une entrée de K, avec
  attestation, et demande une mise à jour des juges.
- **Effet sur le lot 1 :** au plus 4 des 24 lignes F1 restent fidèles (au lieu de 15). La retenue de F1 est confirmée.

### F-32. Les lignes à génitif d'un nom d'action (Q-B)
- **Date :** 16/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) `partielle` ; (b) une règle déclarée de sorte (c) (TYPOLOGIE § 1.4) « le génitif d'un nom d'action
  vaut le rôle du guide », qui suppose le pont de F-31 (b), une qualification empirique, le plafond `etablissable` et le
  nom de la règle dans les raisons, jamais `equivalente` ; (c) changer la convention du moteur (un nom d'action devient
  un événement avec ses rôles), qui touche le noyau et le lecteur.
- **Décision :** **mesurer d'abord le nombre de lignes touchées ; puis (a) ; puis (b) comme étape suivante mesurée.**
  (c) n'est ouverte que si la mesure de (b) montre un coût de rappel important.

### F-33. Les prépositions de lieu (Q-C)
- **Date :** 16/12. **Auteur :** propriétaire. **État :** décidée.
- **Constat :** le lecteur range 14 prépositions sous le seul rôle `lieu`. Exécuté, « derrière » satisfait la requête
  de « devant ». Le contrôle de perte de contribution (`remplace/2`, `requetes_iconclass.pl`) masque cette perte.
- **Options :** (a) une traduction admise, seulement par règle qualifiée ; (b) une perte de précision (P7 par analogie,
  ou une classe nouvelle « relation généralisée »), mesurée à part, avec un détecteur, et la suppression du masquage ;
  (c) garder la préposition dans la requête (évolution du langage ou du lecteur).
- **Décision :** **(b) maintenant ; (c) comme direction.** (a) seulement par règle qualifiée.

### F-34. Les variantes séparées par une virgule et lues en identité (Q-D, M1b)
- **Date :** 16/12. **Auteur :** propriétaire. **État :** décidée.
- **Constat :** la suffisante est plus forte que le libellé (sûr pour la certification positive), mais la nécessaire,
  tirée de la suffisante, n'est pas sûre. Le statu quo est contraire à F-28 R1 et n'est pas une option.
- **Options :** (a) `partielle` ; (b) `compilee` avec la note `renforcee(variantes_virgule)` inscrite au registre
  (F-28), la preuve de l'analyse (§ 6), un domaine restreint (génitif et apposition absolue exclus, condition de domaine
  mesurée), Q_n compilée à part comme l'union des termes (F-5 (a)) et le plafond `etablissable` ; (c) l'union seulement
  là où une source exclut l'apposition.
- **Décision :** **(b), complétée par (c) ligne à ligne quand une source décide ; Q_n en union dans tous les cas.**
- **Condition :** suit F-5 (a) (Q_n compilée à part). C'est la première règle de renforcement nommée : les limites
  de #44 (§ 5 bis : raison d'exploitabilité d'un code renforcé d'une famille justifiée ; R7 appliqué seulement à
  `compiler_tout.pl`) sont levées avant (consigne de la propriétaire du 16/12) ; c'est fait sur `main`
  (`docs/RENFORCEMENT_SUFFISANTE.md`, § 5 ter, L1 et L2).

### F-35. Lignes du lot 1 dans les groupes scellés (L1-7)
- **Date :** 16/12. **Auteur :** propriétaire. **État :** décidée.
- **Question :** 121 lignes candidates du lot 1 appartiennent aux groupes du banc scellé ; le développement ne peut pas
  les adjuger.
- **Décision :** **(a) : adjudication côté qualification**, dans la phase 1 du banc scellé.

### F-36. Licence du contenu propre des campagnes
- **Date :** 16/12. **Auteur :** propriétaire. **État :** exécutée (branche `donnees/banc-graphes`, `NOTICES.md`).
- **Décision :** le contenu original de `campagnes/` est placé sous **CC0 1.0**. Les éléments de tiers gardent leur
  licence ; les fichiers exclus ne sont pas publiés.
- **Reste ouvert :** la licence du reste de l'archive de données.

## XI. Chantier R : connaissances narratives implicites (18/12)

L'étude est hors dépôt : la copie de travail est dans `/home/user/donnees/etudes/chantier_recits/` et l'archive publique
dans `etudes_1812/chantier_recits/` sur la branche `donnees/banc-graphes`. La question est au § 7 de
`R4_architectures/PROPOSITIONS_V2.md`, et le constat est l'écart E1 de `R1A_audit/AUDIT.md` : `genre: "titre"` fait du
titre une prémisse `affirme`/`represente`. Mesuré sur le banc R (développement, C3), cela donne 82 transferts vers la
figure.

### F-37. Le sens de `genre: "titre"` (Q-R1, E1)
- **Date :** 18/12, confirmée le 19/12 (Q-R1). **Auteur :** propriétaire. **État :** décidée ; mise en œuvre dans le lot D0 (PR #62).
- **Options :**
  - (a) une déclaration de titre, routée hors du processus de figure (S0) ;
  - (b) un genre sans effet, documenté ;
  - (c) un refus.
- **Décision :** **(a).** Un texte de genre `titre` est la déclaration du titre de l'œuvre. Il n'entre pas dans le
  processus de figure. Aucune assertion `affirme`/`represente` n'est tirée d'un titre (D15/I2 : un titre n'est pas une
  preuve de figuration).
- **Conséquences :**
  - **Effet écrit d'avance (X0-titre) :** la sortie de figure ne dépend ni du titre ni du sujet déclaré. Les écarts
    connus sous 16e54e6 doivent disparaître : `r_1_10` (fils-prodigue-taverne-F6.en), puis 34F et 41A1
    (mort-harold-F7.fr). Il ne doit rester aucun transfert C3.
  - **Test existant :** `test_bout_en_bout.pl:54-56`, qui porte sur le chemin historique, est relu.
  - **Lecture du titre :** elle relève du canal documentaire (A⁻), qui dépend de Q-R3, Q-R4 et Q-R15.
- **Non tranché ici :**
  - Q-R2 : les autres genres non descriptifs, dont `notice` (C4), et la sous-question `inconnu` ;
  - Q-R0, Q-R13 et les suivantes.
- **Suite (19/12) :** F-37 est maintenue (Q-R1, ci-dessous). Q-R0, Q-R2 à Q-R8, Q-R10, Q-R11 et Q-R13 à Q-R15 sont
  tranchées au § XIII.

## XII. Arbitrages du 19/12 : intégration, campagne A, campagne B, priorités

Message de la propriétaire du 19/12 (« Arbitrages du 19/12 — suite du développement »), après examen des résultats des
campagnes A et B, des propositions v2 du chantier R et de l'état des PR. Les décisions sur le chantier R (partie 4 du
message, Q-R0 à Q-R15) sont inscrites à part, dans la section XIII (PR #63). Les identifiants sont ceux des études
(`docs/mesures/CAMPAGNE_A_1712.md`, § 5 ; spécification de la campagne A, § 8, archive `donnees/banc-graphes`,
`etudes_1712/`) : des arbitrages du même jour sont inscrits en parallèle, et des numéros F- simultanés se heurteraient.

### INT-19. Intégration des PR
- **Date :** 19/12. **Auteur :** propriétaire. **État :** en cours d'exécution.
- **Décision :** fusionner #60, puis #61 après rebasage et contrôle de la CI ; fusionner #57 ; actualiser #53 sans
  perdre les amendements plus récents du registre. Pour #62, le principe de F-37 est validé ; **avant la fusion :
  exécuter explicitement les tests d'acceptation D0 et assurer l'archivage reproductible des résultats X0-titre.**

### Q-A1. Relations d'individus non attestées dans le constructeur (G-1)
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée ; à préparer.
- **Options :** (a) aligner le constructeur : émettre en `complet` les alias, distinctions et désignations non attestés,
  avec leur fondement `hypothese(…)`, invisibles en `attestees_seules` ; (b) garder le constructeur et amender
  `NOYAU_0_4.md` § 1.4 et `SPECIFICATION_K.md` § 7.2 ; (c) ne rien décider avant la campagne B.
- **Décision :** **(a), à préparer avant la construction du K de la campagne B, avec une revue ciblée des effets des
  relations non attestées.** La conduite provisoire (c) de la campagne A prend fin.

### Q-A2. La propriété (b2) en tranche 2
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) restreindre (b2) au domaine où elle est valide et l'écrire au contrat ; (b) faire voir à
  `attestees_seules`, pour INC-6, les alias non certains ; (c) faire lire à INC-6 les seuls alias certains.
- **Décision :** **(a). Restreindre formellement (b2) au domaine où elle est valide.**
- **Réserve :** « une conclusion devenue plus forte uniquement par masquage d'une information incertaine pertinente ne
  doit pas être considérée comme fiable pour l'entraînement sans vérification complémentaire ».

### Q-A3. Postulats des réfutations (G-5)
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) la sortie `ecartes` liste, par réfutation, les postulats des faits de la contrainte ; (b) les porter
  dans le terme de réfutation ; (c) déclarer la limite.
- **Décision :** **(a). Afficher les postulats nécessaires aux réfutations.**

### Q-A4. Exploitabilité d'une conclusion à clôture postulée (G-6)
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) `exploitable: false`, raison « clôture postulée », dès qu'un postulat de clôture est employé ;
  (b) idem pour tout postulat ; (c) interdire les clôtures postulées dans tout K d'usage `normal` ; (d) ne rien changer.
- **Décision :** **(a).** « Toute conclusion dépendant d'une clôture postulée doit rester accessible, mais être
  inexploitable pour la production de données d'entraînement fiables. »

### Q-A5. INC-6 par arête
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** INC-6 par arête est retenue **comme instrument de diagnostic uniquement**.

### Q-P1. Portée des mesures synthétiques
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) attendre les fréquences réelles ; (b) pondérer les familles synthétiques ; (c) fixer un seuil sur le
  jeu synthétique.
- **Décision :** **(a). Attendre les fréquences réelles avant de modifier INC-6 (F-3) ou d'implémenter le critère A
  (F-26).**

### A-19. Études séparées de la campagne A
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée ; à conduire.
- **Décision :** examiner séparément le contre-exemple F2-L1 et les limites de B5, notamment les cas où une conclusion
  devient inconditionnelle malgré l'introduction d'un alias réfuté (Q-P2 de la spécification de la campagne A).

### B-19. Campagne B : premier pilote
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :**
  - les 29 familles de relecture ne sont pas lancées immédiatement ;
  - confirmer l'usage des **clés du moteur**, distinctes des clés `(+...)` d'Iconclass ;
  - limiter le premier pilote aux **personnes et groupes nommés** ; préparer **deux familles contrastées** ; recalculer
    les priorités avec un échantillon de véritables descriptions ;
  - favoriser une **représentation explicite du périmètre des clôtures** : une attestation relative à un corpus ne peut
    pas être transformée implicitement en exhaustivité globale ;
  - préparer la résolution des défauts de compilation des noms, des appariements manqués et des notations 11HH avant
    un investissement humain important sur ces familles.

### P-19. Priorités scientifiques
- **Date :** 19/12. **Auteur :** propriétaire.
- Poursuivre les chantiers A, B et C indépendamment du chantier R.
- La précision du codage libre reste insuffisante ; la campagne R confirme une surgénération importante et des
  difficultés de compilation et de sélection lexicale.
- **Nouvelle campagne comparable à la baseline du 14/12, avec des ablations** permettant d'attribuer chaque gain à sa
  véritable cause (voir VIII).
- Maintenir « qualifier sans retirer » comme baseline lexicale. Préparer le dispositif de **contre-annotation humaine**,
  en commençant par P1 et c5, et le **jeu indépendant de sélection contextuelle** avec plusieurs sens de référence
  admissibles.
- Les arbitrages différés et les choix techniques conformes aux décisions existantes ne bloquent pas les autres travaux.
- **Pas de nouveau chantier théorique sans limitation démontrée ni objectif empirique mesurable.**

## XIII. Chantier R : arbitrages du 19/12 (Q-R0 à Q-R15)

Décisions de la propriétaire du 19/12 (message « Arbitrages du 19/12 — suite du développement », partie 4), sur les
questions du § 7 de `R4_architectures/PROPOSITIONS_V2.md` (archive : `etudes_1812/chantier_recits/` sur la branche
`donnees/banc-graphes`). Les options sont résumées ici ; leurs conséquences détaillées restent dans l'étude.

**Identifiants.** Ces entrées gardent les identifiants de l'étude (`Q-R0` à `Q-R15`), qui sont uniques dans le projet.
Elles ne prennent pas de numéro F-, comme les autres arbitrages du même jour (§ XII).

**Cadre commun (propriétaire, 19/12).**
- Le chantier R ne bloque pas les chantiers A, B et C, qui continuent indépendamment (partie 5).
- Aucun nouveau chantier théorique sans limitation démontrée ni objectif empirique mesurable (partie 5). Les études
  demandées ci-dessous (Q-R5, Q-R13 (b)) sont donc des études séparées, bornées, avec une mesure fixée d'avance.
- **Les canaux séparés restent reliés** : « la séparation des canaux ne doit pas entraîner la perte des relations entre
  eux. Prévoir des identifiants, des provenances et des correspondances explicites. » Voir CR-LIENS ci-dessous.

### Q-R0. La non-interférence (NI) stricte est-elle l'invariant du chantier ?
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) NI stricte : aucun titre, sujet, récit ni identification n'influe sur `sortie_fig` ; (b)
  NI-statuts : `sortie_fig` stricte toujours rendue, et un sous-canal marqué, statut ≤ `candidat`, sans certification
  positive ; (c) la lettre de D15 et de FONDEMENTS § 5 (transfert conditionnel).
- **Décision :** **(b).** « Non-interférence stricte pour la sortie figurative principale ; canal exploratoire séparé,
  sans certification positive transférée depuis le récit ou le titre. »
- **Conséquences :**
  - la sortie figurative principale vérifie NI stricte (X0, X0-titre : 0 différence) ; c'est elle seule que mesure la
    figure, et elle seule qui peut fournir des données d'entraînement de figure ;
  - le canal exploratoire est un enregistrement distinct, jamais fusionné dans la sortie principale ; ses statuts sont
    au plus `candidat` et il ne porte aucune certification positive venue du titre, du sujet, du récit ou d'une
    identification ;
  - Q-R5 (b)/(c), Q-R8 (b) et Q-R10 ne s'exercent que dans ce canal ou dans la présentation (voir ces entrées).

### Q-R1. Le sens de `genre: "titre"`
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée (confirmation de F-37).
- **Décision :** F-37 est maintenue. Mise en œuvre : PR #62 (lot D0), fusionnée le 19/12.

### Q-R2. Les genres non descriptifs sur le chemin de figure
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée ; à mettre en œuvre (lot D0-b).
- **Options :** (a) champ `sujet` seul ; (b) portée `non_ancre` par défaut ; (c) hypothèse explicite de figuration ;
  (d) statu quo documenté ; (e) refus. Sous-question `inconnu` : (i) lu comme description, (ii) refusé.
- **Décision :** **(b)**, « avec traitement progressif des assertions selon leur portée. En mode strict, le genre
  inconnu ne suffit pas à autoriser des conclusions figuratives. Prévoir la compatibilité avec les usages existants. »
- **Lecture de l'orchestrateur** *(glose de l'orchestrateur)* :
  - « progressif selon la portée » : dans un cartel, une notice ou un texte savant, une assertion n'a la portée
    `represente` que si le texte la rattache à l'image (verbe de création ou de monstration, cadre de l'image, etc.) ;
    le reste est `non_ancre` et n'appuie rien. C'est le mécanisme d'ancrage déjà écrit (`mondes.pl`, REFONTE F1,
    `ASSERTIONS.md:31` : « `non_ancre` … défaut hors des descriptions visuelles »), aujourd'hui actif seulement sous
    `OEDIPAMAAS_REFONTE=1` ; il devient le défaut du noyau pour ces genres. **Variante retenue : l'ancrage v1**
    (propagation depuis les ancres, `non_ancre` par défaut). L'ancrage v2 lit tout texte au présent ou sans verbe comme
    figuré : il ne réalise pas « `non_ancre` par défaut » (constat du 19/12 sur les exemples de la spécification, avant
    toute mesure ; `docs/CHANTIER_R.md`, § 4.1) ;
  - `inconnu` : hors mode strict, il reste lu comme une description (sous-option (i), compatibilité) ; en mode strict,
    il est traité comme un genre non descriptif (ancrage requis), sans refus de la commande ;
  - la commande publique ne change pas de forme : le mode strict est une option déclarée, et la sortie dit le genre
    effectif et le mode, pour qu'un usage d'entraînement puisse exiger le mode strict.
- **Mesure fixée d'avance :** X1 (§ 6 de l'étude) en C4 (`texte` + `notice`) et C8 (`cartel`, `savant`, `inconnu` en
  mode strict) : 0 code ≥ conditionnel issu d'un texte sans ancrage ; X1 et X2 du lot rapportés à part ; la perte de
  rappel sur les notices (F3 : ancrage v2, rappel 0,897, précision 38 %) publiée, sans seuil.

### Q-R3. Les canaux de sortie
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée (ordre de réalisation).
- **Options :** (a) figure seule ; (b) + `sujets` (A⁻) ; (c) + `comparaisons` ; (d) + `identifications` (B).
- **Décision :** « commencer par figure et sujets déclarés, puis comparaisons et identifications ». La figure existe ;
  le canal suivant est A⁻ (sujets déclarés). `comparaisons` attend `ancrage/2` ; `identifications` vient en dernier.
  Elle réalise la D24 de PLAN_V1 dans cet ordre.

### Q-R4. L'usage des codes de sujet
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) diagnostic seulement ; (b) données documentaires, jamais données de figure ; (c) seuil de
  rétention sur X-norm.
- **Décision :** « données documentaires séparées, qualifiables pour leurs propres usages ; jamais confondues avec les
  annotations de figure ». C'est (b), avec une qualification propre au canal documentaire. Le seuil (c) n'est pas fixé :
  il viendra avec la qualification de ce canal.

### Q-R5. Le nom d'épisode dans une description
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée ; une étude séparée demandée.
- **Options :** (a) lecture compositionnelle ; (b) désignation par l'auteur ; (c) deux lectures en supervaluation.
- **Décision :** « lecture compositionnelle provisoire, sans accomplissement présumé. Étudier séparément la
  désignation conventionnelle d'un épisode. »
- **Conséquences :** (a), mais sans l'accomplissement présumé que le statu quo gardait (F-31 : génitif ≠ rôle) : le nom
  d'épisode ne vaut pas, à lui seul, l'accomplissement de l'événement. L'étude de la désignation conventionnelle est
  séparée ; ses lectures (b)/(c) ne pourraient s'exercer que dans le canal exploratoire (Q-R0 (b)).

### Q-R6. Construire N (faits narratifs, C-txt) ?
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** « prototype narratif limité à une vingtaine d'épisodes, versions et sources explicites. Aucun
  enrichissement massif avant mesure d'utilité. » La liste d'épisodes est figée sans le banc ; les faits sont
  `connaissance_non_attestee` (F-1 du 17/12 : pas de relecteur humain) ; les licences des sources sont tenues par
  épisode (Perseus : BY-SA et offre des modifications). Ordre : après Q-R14 (X-ic) et A⁻.

### Q-R7. L'abduction d'identification
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** : une couche hors du noyau. Le noyau 0.4, son oracle et son vérificateur ne changent pas.

### Q-R8. Codes de figure sous identification, sur un document décrit (B+)
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(b)** : « conclusions sous identification dans un canal exploratoire » (le canal de Q-R0 (b)),
  jamais dans la sortie figurative principale.

### Q-R10. La désignation peut-elle ordonner la présentation des codes de figure ?
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** « classement de présentation optionnel et réversible, sans modification de la sortie figurative
  stricte ». Le classement est une vue calculée après coup sur la sortie sérialisée ; il ne change ni les codes, ni les
  statuts, ni les preuves, ni l'empreinte de la sortie principale, et la sortie sans classement reste disponible.

### Q-R11. La clôture des mentions dans `lettre` : mot ou référent
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée en principe ; mise en œuvre différée.
- **Décision :** « distinguer occurrence lexicale et désignation d'un référent. Différer l'implémentation. »

### Q-R13. Le récit rapporté dans une description ou une notice
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée ; (a) à mettre en œuvre (lot D-r) ; (b) en étude.
- **Options :** (a) portée `source` par une liste déclarée de marqueurs, le reste hors garantie déclarée ; (b) (a) +
  `non_ancre` pour le passé narratif sans ancrage visuel ; (c) statu quo.
- **Décision :** « option a immédiatement ; étude séparée de b ».
- **Mesure fixée d'avance :** X-desc (§ 6 de l'étude) : 0 assertion `affirme`/`represente` dans la portée d'un marqueur
  de la liste M ; les phrases sans marqueur comptées et publiées comme hors garantie. La liste M et le jeu de phrases
  sont figés avant toute exécution, sans lire le banc.

### Q-R14. La nature des faits tirés d'Iconclass
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** : monde `iconographie(E)`, convention de figuration, jamais `recit`. « Distinguer récit,
  convention iconographique et faits figurés. »

### Q-R15. Le statut le plus fort d'une désignation par le titre
- **Date :** 19/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** **(a)** : `designe_sous_hypothese(usage_conventionnel)` ; `declare` seulement quand le sujet cite la
  référence de l'épisode.

### CR-LIENS. Les relations entre canaux
- **Date :** 19/12. **Auteur :** propriétaire (principe) ; orchestrateur (forme). **État :** décidée en principe ; la
  forme est dans `docs/CHANTIER_R.md`, § 3.
- **Décision :** les canaux (figure, sujets déclarés, exploratoire, documentaire) portent des identifiants, des
  provenances et des correspondances explicites, de sorte qu'aucune relation entre eux ne se perde. Une correspondance
  relie des enregistrements ; elle ne transporte aucun statut d'un canal à l'autre.

### Questions retirées de la liste de la propriétaire (orchestrateur)
- **Q-R9** (postulats d'unicité) : relève de D5 du 29/11. **Q-R12** (R-PROJ, `ancrage/2`) : relève de D3 du 29/11,
  avec revue Opus. **Q-R16** (isolement par processus, S0 à S6) : orchestrateur. Aucune n'est ouverte ici.

---

## Questions ouvertes (non tranchées)

Ces questions ont été formulées par des études ; **la propriétaire ne les a pas tranchées**. Le rattachement à une
décision existante est indiqué quand il y en a un ; il ne vaut pas décision.

| identifiant | question | source | rattachement |
|---|---|---|---|
| SEL.Q1 | qui annote le jeu indépendant de sélection des sens | `docs/ETUDE_SELECTION_CONTEXTUELLE.md` § 7 | encadrée par F-21 (b) et F-18.D6 (b) : au moins 10 à 15 % humains ; le dispositif reste à choisir |
| SEL.Q2 | borne neuronale d'évaluation (modèles non commerciaux) | idem | touche F-18.D7, F-16 (O5/O6) ; ouverte |
| SEL.Q3 | restriction des sens admissibles | idem | encadrée par I8 (F-18) : jamais d'exclusion logique ; (b) et (c) restent ouvertes |
| SEL.Q4 | textes du jeu ; détenteur de la liste d'exclusion | idem | ouverte |
| SEL.Q5 | granularité de la métrique principale | idem | ouverte |
| SEL.Q6 | licences des tables dérivées (partage à l'identique) | idem | rejoint l'étude de licences du 15/12 (LIC.Q*) ; ouverte |
| SEL.Q7 | usage des corpus RKD, Wikidata, Joconde | idem | ouverte |
| SEL.Q8 | vocabulaire RG1 à RG4 | idem | ouverte |
| SEL.Q9 | sens du « classement historique » | idem | réglée de fait par la politique `historique` (F-0, F-20) ; à confirmer |
| SEL.Q10 | ordre et budget de X7.0 et X7.1 | idem | ouverte ; priorité VIII (3) |
| O3.Q1 à O3.Q10 | « faux démontré » pour une règle automatique, statut K des classes, etc. | `/home/user/donnees/etudes/o3_alignement_sens/ETUDE_O3.md` § 6 | à regrouper avec les prochains arbitrages structurants |
| LIC.Q1 à LIC.Q9 | contacts auteurs DBnary et WoNeF, couche SA dans K, preuves dans le jeu d'entraînement, etc. | `/home/user/donnees/etudes/licences_o5_o6_d7/ETUDE_LICENCES.md` | à regrouper avec les prochains arbitrages structurants |
| ~~F-12.lecture~~ | *fermée le 17/12 : lecture confirmée par la propriétaire (voir F-12)* | | |
| CAH.Q1 à CAH.Q14 | qui annote, nombre d'humains, rémunération, outil, fraction, forme pour le banc (dont la population du banc : 660 lignes ou 1 440), ordre des campagnes, campagnes perdues, seuil, règle du cas H1 d'accord avec les agents et H2 en désaccord, unité du tirage à deux degrés | `docs/CONTRE_ANNOTATION_HUMAINE.md` § 8 | mise en œuvre de F-21 (b) ; à regrouper avec les prochains arbitrages |
