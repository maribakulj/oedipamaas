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
  ses options, dans l'« État des questions », § 4 (questions réellement ouvertes).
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

## XIV. Arbitrages du 20/12

Message de la propriétaire du 20/12 (« Après examen des travaux du 19 et du 20 décembre… »), en onze parties. Les
identifiants sont ceux des études quand elles en ont (`QB5-1`, `Q-B1`, `CAH.Q3`, `SEL.Q4`…) ; sinon, un identifiant de
date (`ORI-20`, `INT-20`…). Pas de nouveaux numéros F-, comme aux § XII et XIII. Sources des questions :
`docs/mesures/ETUDE_B5_F2L1_1912.md` § 7 (QB5, PR #64), `docs/CAMPAGNE_B_PILOTE.md` § 7 (Q-B, PR #66), `docs/CONTRE_ANNOTATION_HUMAINE.md`
§ 8 (CAH), `docs/ETUDE_SELECTION_CONTEXTUELLE.md` § 7 (SEL), `docs/BILAN_QUESTIONS_OUVERTES_1612.md` (classement du 16/12).

### ORI-20. Orientation scientifique générale
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **Constat :** la campagne c5 montre que les améliorations récentes du noyau, de K et de la compilation ne se
  traduisent pas encore par une amélioration substantielle de la précision du codage libre.
- **Décision :** priorité « beaucoup plus importante » à la fidélité des interprétations, à la correction des alignements
  lexicaux et à la sélection contextuelle des sens et des preuves. Les fondements, l'architecture Prolog et les garanties
  formelles acquises sont conservés. Aucun nouveau chantier théorique important sans limitation démontrée et objectif
  empirique mesurable.
- **Distinctions à tenir systématiquement :** (1) la fidélité de la compilation au libellé et à la notation
  contextualisée ; (2) la fidélité de la représentation du texte ; (3) la validité formelle de la conclusion ; (4) la
  pertinence empirique du code ; (5) son exploitabilité pour produire des données d'entraînement fiables.

### INT-20. Intégration des PR
- **Date :** 20/12. **Auteur :** propriétaire. **État :** en cours d'exécution.
- **Décision :**
  - #53, puis #63 après contrôle de la fusion d'essai ;
  - #64 sous réserve du maintien des garanties et des tests de non-régression ;
  - #65 : préparer le garde-fou relatif aux alias réfutés (QB5-1) avant son intégration définitive ; « ne pas considérer
    les désignations non attestées comme prises en charge tant que leur statut individuel n'est pas effectivement
    représentable » ;
  - préparation documentaire de la campagne B (#66) et de la campagne c5 (#67), avec les compléments méthodologiques
    ci-dessous ;
  - #50 intégrée comme outils expérimentaux indépendants de la production ;
  - #48 actualisée ou remplacée, pour qu'aucune liste d'arbitrages contradictoire ou périmée ne coexiste ;
  - vérifier la CI et les références sur les états effectivement intégrés ; les fusions n'effacent aucune décision
    ultérieure du registre.
- **Exécution :** #48 est remplacée par la PR qui inscrit cette section : son bilan est versé au dépôt comme document
  historique, et l'état des questions est tenu ici (« État des questions », en fin de registre).

### QB5-1. Exploitabilité d'une certification qui dépend d'un alias réfuté
- **Date :** 20/12. **Auteur :** propriétaire. **État :** en cours d'exécution (PR #65) : appliquée aux conclusions
  établies sans hypothèse ; conclusions sous hypothèses en diagnostic seulement (lot 2).
- **Options :** (a) C_E ; (b) C_E et C_X (lecture exacte bornée, `indetermine` ⇒ inexploitable) ; (c) C_C (polynomial,
  sur-approximé) ; (d) non, la limite reste déclarée.
- **Décision :** **(a), C_E.** Une conclusion dont la certification dépend d'un alias réfuté reste accessible, mais n'est
  pas exploitable pour la production de données d'entraînement fiables. Le motif, les relations concernées et leur
  provenance restent visibles.
- **Conditions :**
  - le moteur ne dispose pas nécessairement d'une énumération exhaustive des preuves : ne pas affirmer que toutes les
    preuves sont contaminées si seule la première a été examinée ; dans ce cas, qualification prudente de
    l'exploitabilité, qui distingue **absence de preuve indépendante observée** et **preuve d'absence** ;
  - traiter séparément l'application de C_E aux conclusions établies et son extension aux conclusions sous hypothèses ;
    ne pas extrapoler les garanties formelles ;
  - ajouter les contre-modèles de déblocage direct d'INC-6 (`inc6_direct`, `inc6_direct_non_vide`) à la spécification,
    aux tests ciblés et au générateur F8 ; corriger les propositions réfutées (F2-P1) et les limites déclarées **sans
    modifier rétroactivement les résultats antérieurs**.
- **Exécution (20/12, #65, commit b27a35e6) :** `oedipamaas/socle/alias_refutes.pl` construit K⁻ (K privé de ses alias
  réfutés) ; chaque preuve sans hypothèse acceptée sous K est rejouée par le vérificateur sous K⁻. Un code établi dont
  aucune preuve rendue ne tient sans les alias réfutés devient inexploitable (raison « alias réfuté », relations et
  provenance visibles). Si des preuves n'ont pas été examinées sous K⁻, la qualification est prudente, et aucune preuve
  d'absence n'est affirmée. Seules les erreurs de construction de K⁻ ou du vérificateur sous K⁻ reçoivent cette
  qualification prudente ; une K invalide (alias sans fondement) met toujours le document en erreur. Deux revues Opus
  ciblées, sans constat bloquant (archive `etudes_1912/revue_ce/`). Sans alias réfuté, la sortie est identique octet pour octet. Contre-modèles CF-07 à CF-13,
  famille f8i, jeu KSA-4. **Limites déclarées non couvertes :** chemin réfuté sans arête réfutée (X1), chemin
  parallèle (X2). Outil de mesure QB5-2 : `outils/diagnostic_b5`, hors production. Spécifications : archive
  `donnees/banc-graphes`, `etudes_1912/specs_arbitrages_ca/`.

### QB5-2. Mesure avant toute modification de B5, d'INC-6 ou de F-26
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** mesurer C_E et C_X sur le K réel de la campagne B avant toute modification substantielle de B5, d'INC-6
  ou de F-26. C_X et INC-6 par arête restent des instruments de diagnostic (Q-A5). **Aucun changement de noyau sur la
  seule base des proportions synthétiques** (Q-P1).

### Q-B1. Mesure d'un postulat de portée
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) estimer, comme instrument de diagnostic, sans effet sur le fondement ; (b) non ; (c) oui, avec un
  seuil qui pourrait fonder autre chose qu'un postulat.
- **Décision :** **(a).** Mesurer sur des textes réels la proportion de référents situés hors du périmètre d'une clôture,
  à titre de diagnostic seulement. « Une fréquence statistique ne constitue pas une attestation d'exhaustivité. »

### Q-B2. Notations à lettre doublée (D3)
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **Options :** (a) lever l'exclusion pour les types `individu` et `recit` ; (b) `partielle` seulement ; (c) garder
  l'exclusion.
- **Décision :** **levée ciblée** de l'exclusion pour les constructions qui concernent les individus et les récits,
  **sous réserve d'une analyse de leur fidélité sémantique**. Une notation compilable n'est pas pour autant fidèle ni
  qualifiée. `partielle` dans les cas indéterminés.

### Q-B3. Relecture du pilote
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée (préparation) ; identité des relecteurs réservée.
- **Décision :** préparer la relecture de Joseph et de Jupiter/Zeus après correction du lot 1. La propriétaire décide de
  l'identité des relecteurs quand le dossier est prêt.

### Q-B4. Archivage des textes
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **Décision :** archiver les textes dont la réutilisation est effectivement permise, avec provenance, attribution et
  licences explicites. En cas d'incertitude : conservation privée autorisée, et archivage des identifiants, des
  empreintes et des recettes de récupération. **Ne pas placer indistinctement les contenus tiers sous CC0** (voir F-36).

### B-20. Campagne B : suite
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- Poursuivre les corrections D2 et D1b, puis la préparation des clés v2 : inventaire des collisions, reconstruction
  versionnée des index, maintien des clés historiques.
- Clôtures : le périmètre explicite est nécessaire (B-19). Étudier à terme un raisonnement relatif à ce périmètre, sans
  supposer son extension globale. **Pas de modification du noyau avant la mesure d'utilité du pilote.**

### C5-20. Nouvelle campagne c5
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- La vue (c) en français et la politique de rang en anglais sont des résultats intéressants, **non des politiques
  définitives**. Le calcul intégral et les différentes vues restent disponibles.
- La campagne suivante devra : corriger les intervalles dégénérés dans les strates sans code juste observé ; mesurer
  l'incertitude sur la proportion de codes justes conservés ; distinguer les gains par abstention des gains par
  correction effective des connaissances ; comparer les états sur un ensemble commun de textes à exécution complète, en
  isolant les effets du délai ; contrôler la cohérence des dénombrements et des estimateurs ; inclure la séparation du
  titre et les nouveaux traitements des genres documentaires dans des ablations distinctes ; distinguer les résultats
  selon la langue, le genre, la famille de notations et la nature des appuis.
- « Le fait de n'observer aucun code juste dans un échantillon de résultats écartés ne permet pas de conclure à
  l'absence de perte de rappel dans la population. »
- Préparer une mesure explicite des omissions et du rappel de bout en bout, qui attribue les omissions à la
  compilation, à K, au lecteur, au noyau ou à la sélection des résultats.

### LEX-20. Lexicalisation française
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- « Qualifier sans retirer » reste la baseline. Les mauvais résultats de la corroboration des alignements ne conduisent
  pas à abandonner O3, mais à distinguer plus rigoureusement l'alignement entre ressources et le classement des sens.
- Priorités : les erreurs structurelles (pivots polysémiques, replis de casse, confusions entre sens sources et synsets
  cibles, alignements démontrés faux). Variantes expérimentales versionnées.
- **O3.Q1 (« faux démontré ») :** une exclusion automatique ne peut être envisagée qu'après qualification indépendante,
  contre-annotation humaine et seuil fixé avant la mesure. L'absence d'un appui n'est jamais interprétée comme sa
  négation. Aucune variante expérimentale n'est intégrée silencieusement à K de production.

### CAH-20. Contre-annotation humaine
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- **CAH.Q1 et Q2 :** un annotateur externe, avec second lecteur ciblé et arbitrage indépendant si nécessaire ; la
  propriétaire peut être arbitre de dernier recours. Documenter les situations où l'aveugle est incomplet.
- **CAH.Q3 :** contre-annotation stratifiée de 15 %, plancher de 40 éléments pour les petites campagnes prioritaires,
  couverture suffisante des accords entre agents.
- **CAH.Q4 :** préparer conditions, durées, compétences attendues, autorisations relatives aux textes et modalités de
  rémunération. **Aucun engagement auprès d'un tiers sans l'accord de la propriétaire.**
- **CAH.Q5 :** TSV pour le pilote (confirme C10 du 16/12).
- **CAH.Q7 et Q9 :** P1 et la nouvelle campagne c5 en priorité ; garder les références antérieures et documenter les
  données perdues.
- **CAH.Q10 :** si la borne basse à 95 % du taux d'erreur sur les accords entre agents dépasse 5 %, réviser la consigne
  et réannoter de façon appropriée. Les intervalles sont publiés même sans déclenchement.
- **CAH.Q13 :** troisième lecteur à l'aveugle en cas de désaccord à adjuger ; les résultats du premier lecteur sont
  publiés indépendamment de l'adjudication (confirme C13 du 16/12).
- **CAH.Q14 :** résoudre les écarts dans les probabilités d'inclusion et tenir compte des dépendances entre textes,
  lemmes et familles de notations avant le tirage définitif.
- **CAH.Q12 (banc de compilation) :** le périmètre complet de développement plutôt qu'une restriction à 660 lignes. Le
  protocole définitif est validé avant l'ouverture de tout scellé.

### SEL-20. Sélection contextuelle
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée. SEL.Q2 remplacée en partie par NEU-31, puis rétablie par SYM-31 (31/12, § XXIV).
- **SEL.Q1 (= CAH.Q11) :** deux agents indépendants et adjudication, cible de 25 % de contre-annotation humaine répartie
  entre langues.
- **SEL.Q2 :** comparaisons avec des méthodes neuronales autorisées en évaluation hors ligne, sous réserve des licences,
  sans en faire des dépendances du moteur ni des références de vérité.
- **SEL.Q3 :** priorité au classement et à l'abstention explicite. Une restriction sous budget indique les classes non
  examinées et l'incomplétude éventuelle. Aucune exclusion définitive fondée sur le seul rang.
- **SEL.Q4 :** principe du corpus préparé validé ; compléter le réservoir par des descriptions visuelles comparables en
  français et en anglais (limiter la confusion entre langue, genre et établissement source). Autorisé : une liste
  d'empreintes normalisées produite par un agent isolé du côté qualification, à partir des seuls textes d'entrée
  autorisés, sans transmission des références, des identifiants, des jugements ni du contenu des scellés aux agents de
  développement ; traiter aussi les quasi-doublons.
- **SEL.Q5 :** plusieurs sens admissibles par occurrence, mesures à granularité fine, complément par supersens.
- **SEL.Q6 :** couches lexicales dérivées séparables, distinctes du code et des contenus originaux, après analyse des
  licences. DBnary traité prudemment comme BY-SA en attendant confirmation. Les demandes de clarification aux ayants
  droit sont préparées, **jamais envoyées automatiquement**.
- **SEL.Q7 :** signaux issus de corpus patrimoniaux externes autorisés, strictement partitionnés, avec mesure du risque de
  circularité.
- **SEL.Q8 :** le terme « plausibilité » est réservé aux méthodes effectivement évaluées indépendamment (confirme C7).
- **SEL.Q10 :** lancer X7.0 et poursuivre X7.1 sans attendre les autres chantiers ; développer l'outil Prolog
  d'extraction des sens candidats, puis le pilote une fois le protocole et les exclusions figés.
- **Diagnostics :** distinguer un sens absent, un sens mal aligné, un sens lexicalement valide mais hors contexte, et un
  sens valide mais peu pertinent pour l'iconographie.

### R-20. Chantier R
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- Principes de séparation validés : figure, sujets déclarés, récit, convention iconographique, exploration. La
  non-interférence de la sortie figurative principale reste stricte (Q-R0) ; les relations entre canaux sont
  représentées explicitement, sans transfert automatique des statuts (CR-LIENS).
- Corriger en priorité les codes parasites liés aux noms de pont (« portrait »). Mesurer les réserves restantes sur de
  véritables notices et des descriptions mixtes avant de qualifier ces genres pour l'entraînement.
- Construire ensuite le canal A⁻ des sujets déclarés, avec identifiants, provenances et correspondances. Poursuivre les
  études sur l'aspect, la désignation conventionnelle et l'accomplissement des événements.
- Prototype narratif limité à une vingtaine d'épisodes, avec variantes, versions et sources explicites (Q-R6). Aucun
  enrichissement massif avant mesure d'utilité. Ne pas présumer un accomplissement à partir du seul nom d'un épisode
  (Q-R5).

### EXT-20. Comparaisons externes et objectif de production
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée ; partie « comparaisons » remplacée par EXT-20b (§ XV).
- Préparer un banc comparable de codage libre qui confronte Œdipamaas à des approches simples : appui lexical direct,
  BM25, recherche dense, classement contextuel, éventuellement codage direct par LLM hors ligne. Il ne s'agit pas de les
  substituer au moteur, mais de mesurer ce qu'apportent le raisonnement formel, la traçabilité et la qualification des
  hypothèses.
- Production de données d'entraînement : prioriser les familles de notations dont la fidélité, la pertinence et le
  volume potentiel sont les plus intéressants. Séparer la qualification générale du moteur et la qualification
  renforcée des familles destinées à cet usage.
- Préparer des courbes précision-couverture, avec le nombre absolu de codes justes, les omissions et le coût de
  production. Proposer des critères de qualification explicites **avant** leur mesure.

### REP-20. Reproductibilité et organisation
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- Les pertes de textes, de bases et de versions de ressources constatées dans c5 ne doivent pas se reproduire : archives
  privées complètes, archives publiques compatibles avec les licences, manifestes contrôlés, versions ou empreintes des
  ressources, **vérification effective de restauration dans un environnement distinct**.
- L'égalité des comptes de codes ne garantit pas l'identité de deux états du moteur : documenter précisément ce qui est
  reproductible et ce qui ne l'est pas.
- Le registre distingue à tout moment les décisions prises, les choix techniques réversibles, les limites démontrées et
  les questions réellement ouvertes (« État des questions », ci-dessous).
- Les travaux conformes avancent en parallèle sans attendre de nouveaux arbitrages. Ne sont soumises à la propriétaire
  que les questions qui modifient une garantie, introduisent un risque méthodologique important, engagent une dépense
  ou nécessitent une décision juridique ou scientifique véritable.

## XV. Recentrage scientifique et politique d'intégration (20/12, soir)

Message de la propriétaire du 20/12 au soir (« Recentrage scientifique et nouvelle politique d'intégration »).

### OBJ-20. Objet du projet
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- Œdipamaas n'a pas pour objectif de concurrencer les LLM généralistes sur la classification automatique de textes.
  Son objet reste la formalisation des définitions d'Iconclass, leur interprétation logique et la détermination des
  conditions sous lesquelles un texte satisfait ces définitions.
- Sa valeur : le caractère explicite, inspectable, reproductible et modifiable de ses connaissances et de ses
  raisonnements, ses capacités d'abstention, et la production d'annotations justifiées à faible coût computationnel.
  **Ne pas transformer le projet en compétition de performances brutes contre des modèles neuronaux.**

### EXT-20b. Comparaisons externes (remplace en partie EXT-20)
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée. **Remplace** la partie « comparaisons » d'EXT-20.
- La comparaison avec un LLM est facultative et secondaire ; pas de chantier spécifique coûteux à ce stade.
- Les comparaisons lexicales simples sont conservées quand elles isolent l'apport réel du raisonnement.
- **R7 est supprimé comme condition suspensive de qualification** : une famille d'annotations fiable ne devient pas
  invalide parce qu'un autre système obtient de meilleures performances. Le protocole du banc comparatif (#68) est
  corrigé en conséquence.
- Le reste d'EXT-20 (familles prioritaires pour la production, qualification renforcée séparée, courbes
  précision-couverture, critères fixés avant la mesure) est maintenu.

### PERF-20. Performances computationnelles
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée.
- Mesurer les performances réelles d'Œdipamaas, indépendamment des LLM : temps CPU et temps total par document ; débit
  en traitement par lots ; mémoire ; coût de la compilation initiale ; coût du lecteur, du noyau et de la sélection,
  séparément ; effets de la parallélisation, de l'indexation et de la mise en cache ; annotations justifiées par unité
  de temps ; coût estimé par millier d'annotations exploitables.
- Traiter des corpus patrimoniaux massifs sans dépendance à des GPU est un objectif à part entière.

### INT-20b. Politique d'intégration
- **Date :** 20/12. **Auteur :** propriétaire. **État :** décidée. **Remplace** la consigne générale « ne pas fusionner
  automatiquement » (`CLAUDE.md`, PR).
- Une PR est intégrée dès que : les tests pertinents passent sur une version actualisée de `main` ; la revue nécessaire
  est terminée, sans point bloquant ; les invariants et décisions scientifiques existants sont respectés ; les résultats
  et leurs limites sont documentés.
- Corrections conservatrices, outils indépendants, documentations et résultats expérimentaux n'attendent pas
  inutilement un arbitrage humain. Une expérimentation négative ou inachevée peut être intégrée si son statut est
  documenté. **Fusionner un rapport ne certifie pas ses conclusions.**
- Une PR ne reste ouverte que pour une raison explicite : test en échec, défaut identifié, dépendance non résolue ou
  arbitrage conceptuel réellement nécessaire.
- L'intégration est centralisée dans un seul fil, pour éviter les conflits entre agents ; `main` est vérifiée après
  chaque fusion. La propriétaire n'autorise plus individuellement chaque opération d'intégration ordinaire.

## XVI. Priorités du 22/12

Message de la propriétaire du 22/12. Elle juge satisfaisants les résultats des PR #71 à #78 et l'application de la
politique d'intégration (INT-20b), qui est maintenue.

### PRI-22. Priorités
- **Date :** 22/12. **Auteur :** propriétaire. **État :** décidée.
1. **Reproductibilité.** Identifier et résoudre la cause des divergences observées sur 12 textes parmi 600 lors de deux
   exécutions du même état du moteur. « La reproductibilité des conclusions est une condition essentielle du projet. »
   Distinguer les effets du délai des éventuels défauts de déterminisme (voir L-DET, « État des questions »).
2. **Alignements lexicaux et désignations.** Poursuivre leur correction. Récupérer en priorité les références
   nécessaires à l'évaluation O3-S (#73) **avant** de développer de nouvelles variantes.
3. **Performances.** Exploiter les premières mesures computationnelles (#76, PERF-20) pour identifier les principales
   possibilités d'optimisation du noyau, de l'indexation et du parallélisme, **sans modifier les garanties logiques**.
   Rejouer les mesures sur un état intégré et reproductible.
4. **Canaux distincts.** Le canal des sujets déclarés (A⁻) et le prototype narratif restent des composants distincts.
   Les résultats sur les différences entre récits sources et conventions iconographiques sont jugés particulièrement
   intéressants. **Aucun transfert automatique de faits entre ces couches** (CR-LIENS, Q-R14).
5. **Qualification des premières familles de notations.** Privilégier la production d'un ensemble d'annotations
   réellement fiables. Les prochains résultats doivent montrer des gains effectifs de validité sémantique et
   d'exploitabilité, au-delà du nombre de tests, de protocoles ou de conclusions formellement démontrées.
- Les travaux validés continuent d'être intégrés sans attendre de nouveaux arbitrages non bloquants.

## XVII. Priorités du 22/12 (après-midi)

Message de la propriétaire du 22/12, après les fusions #80 à #87. Elle juge les résultats du 22/12 encourageants,
notamment la résolution du défaut de reproductibilité (#84, voir L-DET) et la mesure ouverte du rappel (R-B, #83).
INT-20b est maintenue.

### PRI-22b. Priorités
- **Date :** 22/12. **Auteur :** propriétaire. **État :** décidée. Complète PRI-22 sans la retirer.
1. **Définitions compilées et sélection contextuelle.** Prioriser la correction effective des définitions compilées,
   compte tenu des causes d'omission identifiées (#82, #83), ainsi que la sélection contextuelle des sens (SEL-20).
2. **Mesures rejouées.** Rejouer les mesures pertinentes sur l'état intégré, avec le lecteur corrigé (#84). Les
   mesures faites avant #84 gardent leur valeur historique (voir L-DET).
3. **Statut des mesures.** Distinguer les résultats exploratoires R-B (`docs/mesures/RAPPEL_RB_E7_2212.md`) des futures
   mesures indépendantes.
4. **Prototype narratif.** Ne pas étendre N en l'absence de gain démontré (mesure d'utilité défavorable,
   `docs/CHANTIER_R.md` § 5.1, #86).
5. **Objectif principal.** La qualification effective des premières familles de notations (PRI-22, 5). Les chantiers
   autonomes se poursuivent sans attendre les arbitrages non bloquants.

### QC-1. Seuils de la qualification renforcée des familles
- **Date :** 22/12 (carte de décision du fil du banc comparatif). **Auteur :** propriétaire. **État :** décidée.
- **Question :** seuils des critères R1 à R9 (R7 retiré, EXT-20b) du § 7.2 de
  `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, fixés **avant toute mesure sur le jeu indépendant**. Options et calculs :
  `docs/mesures/QC1_PROPOSITION_SEUILS_2212.md` (PR #89).
- **Décision : jeu B.**
  - R1, précision stricte par famille × langue × vue : au plus 9 erreurs sur 200 codes jugés (borne unilatérale de
    Clopper-Pearson à 95 % ≥ 0,92 ; estimation ≥ 0,955).
  - R2, précision par genre (genre avec au moins 50 codes jugés, sinon non qualifié) : au plus 2 erreurs sur 50.
  - R3 à R9 comme proposés (R3 : 0 faux sur 200 textes de sûreté ou au plus 1 sur 300, par langue ; R4 : ≥ 90 % ;
    R5 : CAH.Q10 ; R6 : critère de priorité, non de qualification ; R8 et R9 inchangés).
- Le jeu A (au plus 2 erreurs sur 150) n'est pas la condition d'entrée ; la proposition suggère de l'afficher comme
  niveau supérieur, ce qui n'est pas décidé ici. Lecture à confirmer : plancher de 40 de la contre-annotation appliqué à
  chaque famille × langue (proposition, § 3).

## XVIII. Arbitrages du 22/12 (soir)

Message de la propriétaire du 22/12 au soir, après les fusions #88 à #90. Elle juge satisfaisants les nouveaux outils du
banc comparatif. Elle demande d'en privilégier l'emploi effectif et les corrections sémantiques du moteur, plutôt que de
multiplier les protocoles et les instruments de mesure. INT-20b est maintenue.

### QC-1b. Qualification des familles : niveaux et publication
- **Date :** 22/12 (soir). **Auteur :** propriétaire. **État :** décidée. Confirme QC-1 et la complète.
- **Niveau opérationnel B** (QC-1 confirmée) : au plus 9 erreurs sur 200. Il permet d'avancer, mais **il ne doit pas
  être présenté comme garantissant une précision réelle de 95,5 %** : 0,955 est une estimation, la garantie à 95 % est
  la borne de 0,92.
- **Niveau supérieur A, conservé** : borne inférieure de confiance à 95 % d'au moins 0,95, soit au plus 4 erreurs sur
  200 observations indépendantes.
- **Données semi-automatiquement qualifiées** (niveaux A ou B) et **données de référence validées humainement** restent
  distinguées.
- Les intervalles de confiance tiennent compte des **dépendances entre couples texte–notation** et des **probabilités
  d'inclusion** du plan d'échantillonnage (voir CAH-20, C14).
- **Publication systématique :** précision, rappel, volume absolu de codes justes et coût de production.
- Le **tableau des critères du protocole** (`docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, § 7.2) est harmonisé avec
  QC-1 ; les seuils précédents restent dans son historique.
- **Plancher de 40 contre-annotations humaines par famille et langue confirmé pour le pilote** (la lecture laissée à
  confirmer dans QC-1 est tranchée). Ce plancher n'est pas, à lui seul, une certification statistique suffisante.
- **Contre-annotation par un modèle, pour le moment** (précision de la propriétaire, 22/12 au soir) : il n'y a pas
  d'annotateur humain pour l'instant ; le plancher de 40 est rempli par un modèle de la famille Opus (le modèle employé
  est inscrit au journal des délégations, `docs/ORGANISATION_AGENTS.md`). Ces jugements sont **étiquetés comme venant
  d'un modèle** et ne comptent pas comme des données de référence validées humainement.
- Privilégier la **qualification effective de quelques familles prometteuses** plutôt que la qualification simultanée
  des dix familles prioritaires.

### OPT-22. Optimisations
- **Date :** 22/12 (soir). **Auteur :** propriétaire. **État :** décidée. Pistes et identifiants :
  `docs/mesures/OPTIMISATION_PISTES_2212.md`, § 4 et § 5 (PR #89).
- **Engagées :** P1 (index des clés par mot ou nom en premier argument), P3 (libérer `valider_db` après le contrôle
  INV-C3), P6 (un seul sha256 par fichier dans le contrôle de la chaîne).
- **P2 poursuivie** (vérificateur : recherche restreinte à la fermeture du nœud, fermetures mémorisées), avec une
  **vérification indépendante des preuves acceptées et rejetées, des contre-modèles et des mutants**. Modification
  critique : elle reçoit en plus la revue Opus ciblée.
- **Parallélisme :** privilégier le `fork` après chargement avec une file de travail (P4) plutôt que les fils
  d'exécution partagés (P4 bis).
- **E1 (cache du K) et E2 (mémoire dans `satisfaction.pl`) reportées** tant que leur nécessité n'est pas démontrée.
- **Aucune garantie logique n'est modifiée pour obtenir un gain de performance.**

### OBJ-22. Objectif prioritaire
- **Date :** 22/12 (soir). **Auteur :** propriétaire. **État :** décidée.
- Produire un **premier ensemble substantiel d'annotations Iconclass fiables, justifiées et reproductibles, à faible coût
  computationnel**.

## XIX. But du projet, cible de la V1 et attestation des connaissances (23-24/12)

Messages de la propriétaire du 23/12 au soir, puis deux décisions du 24/12 au matin, prises après l'audit du 23/12
(« Audit complet d'Œdipamaas et chemin vers une V1 fiable à 95 % », fil « Trouver le chemin vers une V1 fiable »). La
répartition des étapes de l'audit entre les fils de travail relève de l'organisation du projet : ce n'est pas une
décision de la propriétaire.

### BUT-23. But du projet
- **Date :** 23/12 (soir). **Auteur :** propriétaire. **État :** décidée.
- Ses termes : « c'est un projet de linguistique qui vise à faire un moteur de raisonnement généraliste, il ne doit pas
  avoir de bricolages, le raisonnement doit être parfait, c'est la chose qui garantie ensuite le prolongement à d'autres
  systemes, il ne faut pas de bricolages inélégants ».
- Conséquence retenue : une proposition de définitions écrites par un modèle de langage (essai sur 200 libellés) est
  retirée.

### HL-23. Fonctionnement hors ligne, sans modèle de langage à l'exécution
- **Date :** 23/12 (soir). **Auteur :** propriétaire. **État :** décidée.
- Ses termes : « mon systeme doit fonctionner hors ligne sans l'intervention d'un LLM (sauf pour le concevoir) ».

### STO-23. Stockage durable des jeux de qualification
- **Date :** 23/12 (soir). **Auteur :** propriétaire. **État :** décidée (exigence).
- Les jeux de qualification d'avant (banc scellé, bancs de qualification) sont perdus avec leurs conteneurs, et la
  propriétaire n'en a pas de copie : un jeu neuf est constitué. Elle exige de « trouver un moyen de les stocker pour
  éviter que le problème se reproduise ».
- La manière de les stocker (archive chiffrée, manifeste d'empreintes, restauration testée, seconde copie) est une mise
  en œuvre du projet, pas une décision de la propriétaire.

### V1-23. La V1 est le codage libre sur tout Iconclass
- **Date :** 23/12 (soir). **Auteur :** propriétaire. **État :** décidée ; précisée par V1-24.
- Ses termes : « la v1 pour moi c'est le codage libre sur tout iconclass ».

### V1-24. Cible de la V1
- **Date :** 24/12. **Auteur :** propriétaire. **État :** décidée (réponse « oui » à la question de savoir si la cible
  est bien celle-ci). Précise V1-23.
- **95 % de justesse des codes certifiés, dans tout Iconclass.** Aucune partie d'Iconclass n'est exclue d'avance.
- **L'abstention est permise** : le moteur s'abstient quand il n'est pas sûr, plutôt que de donner un code douteux.
- **Ensuite, augmenter la part des codes trouvés** (le rappel), sans toucher à l'exigence de 95 %. L'estimation de
  l'audit (rappel de 0,20 à 0,35 pour une V1 à 95 %) n'est pas un plafond ; elle reste à démontrer.
- La justesse se mesure selon QC-1b (§ XVIII) et le protocole du banc (`docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`,
  § 7).

### ATT-24. Attestation d'une connaissance sans relecteur humain
- **Date :** 24/12. **Auteur :** propriétaire. **État :** décidée (choix sur carte, option « Accord de deux
  ressources », recommandée ; options écartées : « Accord, plus contrôle humain » d'un échantillon de 40 liens par
  famille, et « Relecture humaine seulement »).
- **Un lien lexical est attesté quand deux ressources indépendantes s'accordent ; sans accord, le moteur s'abstient.**
- Aucun relecteur humain n'est requis pour attester un lien. Les liens ainsi attestés restent distincts des données de
  référence validées humainement (QC-1b).

---

## XX. Orientations du 24/12

Message de la propriétaire du 24/12 au matin, après l'analyse des travaux réalisés depuis le 23/12. Elle juge les
avancées encourageantes (performances computationnelles, reproductibilité, parallélisme, diagnostic de la sélection
contextuelle des sens) et précise les orientations et priorités. Ces orientations complètent BUT-23, HL-23, V1-24 et
ATT-24 (§ XIX). Tous les points ci-dessous : **auteur :** propriétaire ; **état :** décidée.

### ORI-24. Orientation scientifique fondamentale
- Œdipamaas reste **avant tout un projet de linguistique computationnelle et de formalisation des connaissances, dont
  Iconclass est le premier terrain d'application**. L'objectif n'est pas un classificateur spécialisé dans Iconclass par
  accumulation de règles particulières, mais un moteur de raisonnement dont les principes pourront être réutilisés pour
  d'autres systèmes de représentation des connaissances.
- Exigences confirmées : fonctionnement hors ligne, sans LLM à l'exécution ; moteur de raisonnement généraliste,
  explicite et inspectable ; séparation rigoureuse entre les connaissances, l'interprétation linguistique, la
  formalisation des définitions et la déduction logique ; refus des corrections ad hoc lorsqu'un principe linguistique
  plus général peut les expliquer ; possibilité de représenter plusieurs interprétations concurrentes d'un même texte,
  sans nécessairement trancher prématurément entre elles.
- Règles ad hoc et **particularités lexicales légitimes** se distinguent : les expressions lexicalisées, les
  irrégularités linguistiques et les noms propres ont leur place dans les ressources de connaissances, mais ne doivent
  pas conduire à multiplier les exceptions dans le moteur lui-même.

### PRE-24. Interprétation des résultats de précision
- La précision brute d'E11 (3,11 %) montre l'ampleur de la surgénération. Ce constat ne doit pas conduire
  principalement à ajouter des filtres en sortie : il faut d'abord comprendre et corriger pourquoi le moteur produit des
  conclusions sémantiquement inappropriées.
- Distinguer les erreurs de compilation des définitions, d'alignement lexical, d'interprétation syntaxique et
  sémantique, de sélection contextuelle des sens, et les véritables erreurs de raisonnement formel.
- Ne pas remettre en cause le noyau logique lorsqu'une conclusion formellement valide repose sur une prémisse
  incorrecte ; continuer à éprouver ses garanties par des contre-modèles et des oracles indépendants.

### SEN-24. Sélection contextuelle des sens
- Priorité élevée, justifiée par X7.1 (un sens acceptable figure parmi les candidats dans environ 95 % des occurrences
  étudiées ; 87 % des erreurs de tête de B2 sont des sens réels mais inadaptés au contexte).
- Pistes à explorer : restrictions de sélection des prédicats ; compatibilité des rôles sémantiques ; structure
  syntaxique et argumentative des phrases ; relations entre entités et événements ; approches symboliques de
  désambiguïsation lexicale, notamment Lesk étendu ; cohérence globale des interprétations possibles d'un texte.
- Ces mécanismes sont étudiés comme des **composants linguistiques généralistes**, pas seulement comme des améliorations
  de la classification Iconclass. Les données exploratoires restent distinctes des données qui mesurent indépendamment
  les gains.

### GRA-24. Compilation et interprétation grammaticale
- **PR #95 suspendue dans sa forme actuelle** (confirmé ; *fermée sans fusion le 31/12, § XXIV, INT-31*). Le passif réduit devient un cas d'étude d'un mécanisme plus
  général d'interprétation des structures grammaticales et d'attribution des rôles sémantiques : rechercher les
  principes communs aux constructions actives, passives, participiales, nominalisées et elliptiques, plutôt que des
  corrections indépendantes pour chacune.
- **PR #107** : distinguer strictement la reconnaissance d'un nom propre composé et l'identification effective de
  l'individu désigné. Qu'une forme nominale existe dans Iconclass ne suffit pas à établir l'identité de son référent
  dans un texte. Une ambiguïté non résolue reste représentée comme telle et ne conduit pas à une certification erronée.

### ATT-24b. Attestation : indépendance et provenance
- Le principe d'attestation par deux ressources indépendantes (ATT-24) est confirmé, mais l'**indépendance** doit être
  définie précisément : deux ressources qui dérivent directement ou indirectement d'une même source ne constituent pas
  nécessairement deux attestations distinctes.
- Représentation explicite de la **provenance des assertions lexicales**, distinguant : assertions originales ;
  assertions dérivées ; correspondances établies automatiquement ; correspondances validées indépendamment ;
  contradictions entre ressources.
- L'accord entre deux ressources est une condition d'attestation, **pas une garantie absolue de vérité sémantique**.

### V1-24b. Objectifs et qualification de la V1
- La V1 permet le codage libre sur l'ensemble d'Iconclass, sans exclusion préalable de divisions ou de familles
  (V1-23, V1-24) ; objectif : précision de 95 % des codes certifiés, avec possibilité d'abstention.
- Deux niveaux conservés (QC-1b) : **B**, qualification opérationnelle, borne inférieure de confiance de 92 % ; **A**,
  qualification supérieure, borne inférieure de confiance de 95 %, qui correspond à l'objectif de fiabilité de la V1. Le
  niveau B permet d'avancer progressivement mais ne constitue pas à lui seul l'atteinte de l'objectif final.
- Éviter que le moteur atteigne 95 % en ne produisant qu'un nombre insignifiant de codes : **proposer des objectifs
  progressifs de rappel, de couverture et de volume de production**, sans diminuer l'exigence de précision.
- **Vérifier que le plan d'échantillonnage assure effectivement les probabilités d'inclusion déclarées** : un tirage
  uniforme des textes suivi d'un tirage uniforme d'une notation par texte ne garantit pas nécessairement
  l'équiprobabilité des notations.
- Les données annotées par des modèles restent explicitement distinguées des références validées humainement.

### PERF-24. Performances computationnelles
- Satisfaction pour P1, P2, P3, P4 et P6 et pour la parallélisation par fork. Les gains sont à **confirmer sur un état
  intégré, avec des mesures comparables et des ressources reconstruites**.
- Pas de nouvelle phase massive d'optimisation : la priorité redevient l'amélioration sémantique.
- À terme, étudier une représentation factorisée des preuves (partage de sous-preuves) pour réduire le volume des
  sorties sans perdre leur inspectabilité.
- Report d'E1 et E2 maintenu tant que leur nécessité n'est pas démontrée (OPT-22).

### CONS-24. Conservation et reproductibilité des données
- La perte des anciens jeux de qualification ne doit pas se reproduire (STO-23). Politique systématique de stockage
  durable comprenant : les données originales et leurs versions ; les annotations et adjudications ; les manifestes et
  empreintes ; les scripts de génération et d'évaluation ; l'état exact du moteur et de ses ressources ; des copies
  indépendantes et des tests de restauration effectifs.
- La conservation des résultats scientifiques ne doit plus dépendre de la durée de vie d'un conteneur de développement.

### PRI-24. Priorités des prochains travaux
- Dans l'ordre : (1) formalisation des principes généraux d'interprétation linguistique ; (2) sélection contextuelle
  des sens ; (3) fiabilisation des connaissances lexicales et de leur provenance ; (4) amélioration effective des
  définitions compilées ; (5) production d'un premier ensemble substantiel de codes certifiés ; (6) augmentation
  progressive du rappel et de la couverture, à précision constante.
- Ne pas multiplier les protocoles, les instruments d'évaluation ou les études préparatoires lorsqu'ils existent déjà :
  les exploiter pour obtenir des améliorations sémantiques mesurables.
- Chantiers autonomes poursuivis en parallèle. **Politique d'intégration maintenue** (INT-20b) : fusionner les PR dès
  que les tests pertinents passent, que les revues nécessaires sont terminées et que les garanties scientifiques sont
  respectées.
- Arbitrage de la propriétaire sollicité seulement lorsqu'une décision engage réellement une orientation scientifique,
  une garantie logique, une question méthodologique substantielle ou une dépense.
- Ses termes : « L'objectif n'est pas de faire fonctionner artificiellement Œdipamaas sur Iconclass à tout prix, mais
  de construire un système dont la qualité de la formalisation linguistique et logique permettra ensuite de dépasser
  Iconclass. »

## XXI. Arbitrages et orientations du 25/12

Message de la propriétaire du 25/12 à midi, après une revue approfondie des travaux réalisés depuis le 24/12. Elle juge
les avancées encourageantes, notamment la formalisation des principes linguistiques, la séparation des couches
architecturales, l'intégration de VerbNet, la gestion de la provenance des connaissances et la rigueur avec laquelle les
résultats négatifs sont documentés. Les questions Q-A à Q-G sont celles de `docs/ETAPE2_SENS_LIBELLES.md` (§ 4.8 et
§ 10) ; QC-4 est celle de `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md` (§ 7.6 et § 11). Tous les points ci-dessous :
**auteur :** propriétaire ; **état :** décidée.

### ORI-25. Orientation scientifique et couches
- Œdipamaas reste avant tout un projet de linguistique computationnelle et de formalisation des connaissances, dont
  Iconclass constitue le premier terrain d'application (confirme ORI-24).
- **Séparation validée entre quatre couches** : noyau logique ; moteur d'interprétation linguistique ; ressources
  lexicales et sémantiques ; adaptateur propre au vocabulaire documentaire. Elle doit permettre, à terme, d'appliquer le
  moteur à d'autres systèmes de représentation des connaissances sans réécrire ses principes fondamentaux.
- Les connaissances sur le monde, **même attestées**, ne doivent pas automatiquement exclure une interprétation
  linguistique : les œuvres d'art, les mythologies, les allégories, les métaphores et les personnifications peuvent
  précisément représenter ce qui serait impossible dans le monde réel.
- Il faut toutefois veiller à ce que **l'incomplétude des ressources grammaticales** elles-mêmes ne conduise pas à
  éliminer des constructions linguistiques légitimes.

### E2-25. Arbitrages des questions de l'étape 2 (Q-A à Q-G)
- **Q-A : option C**, en limitant les postulats aux **identités structurelles effectivement garanties**. Les conventions
  sémantiques d'Iconclass restent des hypothèses tant que leur validité n'est pas établie. La correspondance entre
  traductions ne constitue pas une identité conceptuelle.
- **Q-B : option C.** Les catégories sémantiques et les restrictions de sélection doivent constituer des
  **préférences**, et non des contraintes d'exclusion absolues.
- **Q-C : option A pour le français.** L'accord entre WOLF et DBnary ne démontre ni l'indépendance des ressources ni
  l'exhaustivité de leurs inventaires. La clôture d'un inventaire, **y compris anglais**, doit être justifiée dans un
  périmètre explicite.
- **Q-D : option A**, interprétation stricte des classifieurs modifiés.
- **Q-E : option A.** L'élimination d'un sens admissible constitue une erreur. La mesure indulgente peut être publiée en
  complément, mais ne doit pas servir de référence principale.
- **Q-F : option B**, avec les réserves de MUL-25.
- **Q-G : option A.** Différer la qualification des contraintes de traduction jusqu'à l'obtention d'une population
  suffisante. Ne pas abaisser les exigences statistiques en fonction des résultats observés.

### F-28b. Suffisante renforcée (confirmation)
- La décision du 15/12 (F-28) est **maintenue** : une suffisante renforcée peut être compilée si son implication vers
  toutes les lectures admissibles est démontrée. Elle reste au plus `etablissable` jusqu'à qualification indépendante.
  Il n'est pas nécessaire de rouvrir cet arbitrage général.

### MUL-25. Multilinguisme (réserves de Q-F)
- Le moteur doit raisonner sur des **concepts** plutôt que sur des mots français ou anglais. Une description française
  peut également être confrontée à la formalisation conceptuelle d'un libellé anglais.
- L'anglais ne doit pas devenir une langue de référence implicitement supérieure : les différentes versions
  linguistiques d'un vocabulaire sont des **sources complémentaires de connaissances, avec une provenance explicite**.
- Une divergence entre deux versions linguistiques doit rester représentable. Une traduction ne garantit pas une
  équivalence sémantique exacte.
- Rechercher une architecture véritablement multilingue et conceptuelle, et non simplement contourner les insuffisances
  de WOLF en privilégiant systématiquement les libellés anglais.

### ATT-25. Attestation des connaissances lexicales
- Poursuivre le travail sur les **510 assertions** retenues par la politique révisée d'indépendance (PR #111). Avant leur
  intégration à la production certifiée : effectuer une nouvelle mesure représentative de cette population ;
  distinguer les équivalences lexicales des relations de généralisation, de spécialisation et de simple compatibilité ;
  documenter les cas douteux sans les considérer automatiquement comme corrects ; poursuivre la recherche de ressources
  réellement indépendantes ; représenter les contradictions entre ressources lorsqu'elles peuvent être caractérisées.
- Distinguer **l'attestation qu'un mot peut désigner un concept** de la détermination du concept effectivement désigné
  dans un contexte particulier.

### GRA-25. Interprétation linguistique et compilation
- L'échec de l'expérience sur les lectures multiples (PR #120) ne remet pas en cause cette orientation : la possibilité
  de représenter plusieurs interprétations concurrentes reste fondamentale.
- Concentrer les efforts sur : l'attribution des rôles sémantiques ; l'interprétation des structures argumentatives ;
  les relations entre entités et événements ; la factorisation des représentations concurrentes ; la maîtrise de la
  complexité combinatoire. Les 2 291 définitions anglaises et 2 544 définitions françaises dont les seuls obstacles
  identifiés concernent les rôles (`docs/mesures/ETAPE1_LECTURES_2412.md`) sont une piste prioritaire.
- Un **mécanisme général** pour les constructions actives, passives, participiales, nominalisées et elliptiques, et non
  une accumulation de correctifs spécifiques. La **PR #95 reste suspendue** dans sa forme actuelle (*fermée sans
  fusion le 31/12, § XXIV, INT-31*).

### SEL-25. Sélection contextuelle des sens
- Poursuite validée des expérimentations sur la combinaison B2-Lesk. Le gain de 4,6 points en français (PR #122) est
  encourageant, mais ne constitue pas encore une amélioration démontrée du codage Iconclass en production.
- Approche validée : **mesurer les effets sur les preuves réellement produites par le moteur avant tout branchement**.
- Les seuils expérimentaux sont fixés avant les mesures. Les données de développement et de qualification indépendante
  restent strictement séparées. Le fonctionnement hors ligne, sans LLM à l'exécution, reste une exigence absolue.

### QC-4. Objectifs progressifs de la V1
- Objectifs validés, **planchers et non plafonds** :

| jalon | niveau de précision | rappel certifié | couverture | codes certifiés justes pour 1 000 notices |
|---|---|---|---|---|
| J1 | B | 10 % | 25 % | 400 |
| J2 | B | 20 % | 45 % | 750 |
| V1 | A | 25 % | 55 % | 1 000 |

- La V1 conserve son objectif d'une borne inférieure de confiance de 95 % pour la précision des codes certifiés, avec
  possibilité d'abstention et sans exclusion préalable de familles de notations Iconclass (V1-24, V1-24b).
- Les jugements de modèles restent distincts des références validées humainement. Les plans de qualification tiennent
  compte des dépendances statistiques et garantissent les probabilités d'inclusion déclarées.
- **Faire vérifier le script de tirage indépendant avant toute nouvelle qualification.**

### PRI-25. Priorité aux améliorations effectives
- *Ordre des priorités remplacé par PRI-31 (31/12).*
- Analyser rapidement les **160 classifications erronées** préparées dans l'étape 0
  (`docs/mesures/ETAPE0_REGLE_DE_SORTIE_2412.md`) : identifier les causes effectives des erreurs, et pas uniquement les
  indicateurs présents dans les preuves.
- Dans l'ordre : (1) analyser les causes des classifications erronées ; (2) améliorer l'attribution des rôles
  sémantiques ; (3) améliorer la formalisation des définitions ; (4) fiabiliser les connaissances lexicales ; (5) mesurer
  les gains de sélection contextuelle ; (6) produire un premier ensemble substantiel de codes certifiés ; (7) mesurer les
  performances sémantiques et computationnelles sur un état intégré et reproductible. Chantiers en parallèle lorsqu'ils
  sont indépendants. Remplace l'ordre de PRI-24.
- Ne pas multiplier les protocoles, les études préparatoires et les instruments d'évaluation lorsque ceux dont nous
  disposons sont déjà suffisants.

### CONS-25. Conservation, intégration et autonomie
- Nouvelle politique de conservation des données **validée** (`docs/CONSERVATION_DONNEES.md`). Aucun script de tirage,
  aucune consigne d'annotation, aucune donnée scientifique nécessaire à la reproductibilité ne doit rester uniquement dans
  une session ou un conteneur temporaire. Préparer une procédure permettant à la propriétaire de conserver une seconde
  copie indépendante des archives.
- **Politique de fusion inchangée** (INT-20b) : fusionner dès que les tests pertinents passent, que les revues
  nécessaires sont terminées et que les garanties scientifiques sont respectées. Les résultats expérimentaux négatifs
  peuvent être intégrés à titre documentaire ou comme infrastructures non branchées sur la production.
- La propriétaire n'est sollicitée que pour les véritables arbitrages scientifiques, méthodologiques ou architecturaux.
  Les décisions techniques réversibles relèvent de l'autonomie des agents.
- Ses termes : « Le prochain jalon important doit être une amélioration mesurable de la capacité d'Œdipamaas à produire
  des classifications fiables, explicables et reproductibles, et non simplement une augmentation du volume de code, de
  documentation ou de tests. »

---

## XXII. Arbitrages et orientations du 26/12

Message de la propriétaire du 26/12, 1 h 44 UTC, en réponse au bilan du 25/12. Il répond à trois questions formulées
le 25/12 (*glose de l'orchestrateur :* options telles que le coordinateur les a posées ; le message ne les recopie pas) : l'extension du noyau aux relations entité–événement (prépositions) ; Q-H, la version d'un libellé qui fait foi
quand le français et l'anglais divergent (exemple « howdah » et « palanquin », 46C1316141), avec trois options (A, toutes les versions doivent établir le
code ; B, une version suffit ; C, fidélité déclarée version par version selon une provenance vérifiable) ; la voie vers des codes
certifiés sans clôture des inventaires de sens, avec trois options (A, clôture déclarée dans un périmètre explicite avec
erreur mesurée ; B, liens employés seulement dans les preuves qui tolèrent une inclusion ; C, relecteur). Tous les points
ci-dessous : **auteur :** propriétaire ; **état :** décidée.

### NOY-26. Extension du noyau logique
- **Principe validé** : étendre le noyau pour représenter des compléments et des relations sémantiques aujourd'hui
  insuffisamment exprimés.
- L'extension doit répondre à un **besoin général d'expressivité** du langage de représentation, non à la seule
  récupération de définitions Iconclass. Les 503 définitions supplémentaires potentiellement exploitables sont un résultat
  encourageant, mais ne doivent pas être le seul critère de décision.
- Ses souhaits : une formalisation explicite de la nouvelle expressivité ; la conservation des garanties logiques
  existantes ; des contre-modèles et des tests indépendants ; une vérification de la compatibilité avec les anciennes
  représentations ; une mesure des effets sur des descriptions réelles.
- Il faut notamment pouvoir **distinguer les différents rôles associés à un événement**, sans réduire tous les compléments à des
  relations sémantiques interchangeables.
- *Exécution (intégration, glose de l'orchestrateur) :* la PR de l'extension n'est fusionnée qu'une fois ces cinq
  conditions remplies et documentées, après une revue Opus ciblée (modification du noyau).

### VER-26. Versions divergentes des libellés (Q-H)
- **Option A comme solution conservatoire** (toutes les versions doivent établir le code), **puis option C comme
  orientation de fond** (fidélité déclarée version par version selon une provenance vérifiable). *Glose de l'orchestrateur :* l'option B (une
  version suffit) n'est pas retenue par le message.
- L'anglais ne doit pas devenir implicitement la langue de référence au seul motif que les ressources lexicales anglaises
  sont plus riches. Les versions linguistiques sont des **sources de connaissances**, dont la fidélité, la provenance et
  les éventuelles divergences sont représentables.
- Une version peut être **incomplète, plus générale, plus spécifique ou erronée** : il faut distinguer ces cas.
- L'objectif est de formaliser le concept associé à la notation, non de choisir arbitrairement une traduction qui ferait
  autorité.
- Il faut distinguer une divergence véritable d'une simple absence d'information : **l'absence d'une information ne
  constitue pas sa réfutation**.
- *Glose de l'orchestrateur :* prolonge MUL-25 (aucune langue de référence, divergences représentables).

### CLO-26. Exhaustivité des inventaires et premiers codes certifiés
- **Option A validée dans des périmètres explicitement définis et indépendamment évalués**, et **option B lorsque les
  garanties formelles permettent de l'appliquer**.
- Distinguer : la validité formelle d'une conclusion relativement à une base de connaissances ; la fiabilité empirique
  des connaissances et des hypothèses utilisées ; l'exhaustivité absolue des connaissances lexicales. Cette dernière ne lui
  semble pas constituer un objectif réaliste pour un système généraliste de traitement du langage naturel.
- Produire des résultats fiables à partir de **périmètres délimités et qualifiés**, sans prétendre à une connaissance
  exhaustive du langage.
- **Refus de toute déclaration de clôture arbitraire** visant simplement à débloquer la certification : le périmètre, la
  justification, la méthode de qualification et les limites doivent être explicites. Les clôtures admises doivent rester
  **révisables** lorsque de nouvelles connaissances apparaissent.
- La relecture humaine (option C) peut apporter une validation supplémentaire, mais ne doit pas devenir une condition
  systématique de construction de l'ensemble des ressources.
- *Glose de l'orchestrateur :* voir aussi E2-25 (Q-C, clôture justifiée dans un périmètre explicite) ; CLO-26 ne tranche
  pas CLO-1 (raisonner relativement au périmètre d'une clôture), qui reste ouverte.

### CONS-26. Conservation des données et clés
- **Principe validé** : chiffrement et séparation des clés du projet.
- **N'effacer pour l'instant ni les clés existantes ni les archives en clair.**
- Préparer une procédure permettant à la propriétaire : de récupérer et conserver les clés indépendamment du projet ; de
  disposer de copies indépendantes des archives ; de vérifier leur intégrité ; de tester effectivement leur déchiffrement
  et leur restauration.
- L'effacement des anciennes copies en clair n'interviendra qu'**après sa confirmation** que cette procédure a été
  réalisée avec succès.

### DOC-26. PR documentaires
- Les deux PR documentaires peuvent être ouvertes et fusionnées selon la
  politique d'intégration (INT-20b), à condition qu'elles respectent les arbitrages rendus et ne modifient pas de nouvelles
  garanties scientifiques sans validation.
- Les décisions documentaires et techniques réversibles relèvent de l'autonomie des agents.
- *Glose de l'orchestrateur :* il s'agit des PR du rejeu de Lesk et de l'architecture multilingue ; le point confirme
  CONS-25.

### RNG-26. Coût computationnel et sortie à deux rangs
- Le gain de précision du premier rang est encourageant ; le coût de la sortie complète à deux passes mérite une
  attention particulière.
- Distinguer clairement **un mode opérationnel**, qui n'emploie que le premier rang et déclare explicitement que les
  propositions du second rang n'ont pas été calculées, et **un mode exploratoire**, qui produit les deux rangs.
- Il ne lui paraît pas souhaitable d'imposer systématiquement une seconde exécution coûteuse pour produire des
  propositions dont la précision mesurée est de 1,1 %.
- À terme, étudier la possibilité de produire les deux rangs au cours d'un même raisonnement, notamment par une
  représentation factorisée des preuves ou une recherche tenant compte de la qualité des prémisses, sans sacrifier les
  garanties logiques.

### PRI-26. Priorités scientifiques
- Les résultats de l'analyse des 160 erreurs confirment qu'il faut désormais concentrer les efforts sur les problèmes linguistiques et sémantiques fondamentaux : la désambiguïsation lexicale ; les
  structures argumentatives et les rôles sémantiques ; la coordination ; les relations entre individus ; la distinction
  entre figuration, mention, négation et hypothèse ; les relations d'équivalence, de généralisation et de spécialisation
  entre concepts.
- L'échec de Lesk sur les codes produits ne doit pas conduire à abandonner la désambiguïsation : **comprendre pourquoi les gains
  observés sur la sélection des sens ne se traduisent pas en améliorations des classifications**.
- Les corrections qui introduisent des **pertes de rappel injustifiées, notamment dans la PR #132, ne doivent pas être fusionnées**
  avant la résolution des problèmes identifiés.
- Le prochain objectif demeure un **premier ensemble substantiel de codes certifiés**, avec une précision qualifiée, un
  rappel mesuré et un coût computationnel raisonnable.
- *Révisé par REO-26 (26/12, après-midi) pour l'organisation du travail ; priorités remplacées par PRI-31, et réserve sur la PR #132 levée par REL-31
  sous les conditions de fusion (31/12).*
- Œdipamaas doit rester un moteur généraliste de raisonnement linguistique et sémantique, hors ligne, sans LLM à l'exécution et
  sans accumulation de règles ad hoc propres à Iconclass.
- *Glose de l'orchestrateur :* voir aussi PRI-25 (ordre des priorités du 25/12).

---

## XXIII. Réorganisation du 26/12 (après-midi)

Le 26/12 à 14 h 53 UTC, le coordinateur (orchestrateur) a proposé à la propriétaire une réorganisation, à la suite d'un
audit des travaux. La propriétaire a répondu à 14 h 54, puis à 14 h 55. **Auteur :** propriétaire ; **état :**
décidée.

### REO-26. Un chemin complet vers un code fiable
- **La proposition acceptée** (texte de l'orchestrateur, résumé ici sans changer son contenu) :
  - un seul chantier principal : un chemin complet, du texte au code publiable, sur un périmètre étroit, en français et en
    anglais ;
  - trois décisions séparées : la preuve est-elle valide ? la définition est-elle fidèle au libellé ? le résultat est-il
    assez fiable, mesures à l'appui, pour être publié ? Chaque code est accompagné de son passage justificatif ;
  - une série commune de cas opposés : rôles inversés, négation, œuvre ou figure ;
  - les autres chantiers ne continuent que s'ils servent ce chemin ou le rappel ; les autres sont mis en pause.
- **Les constats qui la motivent**, selon l'orchestrateur : on améliore des morceaux sans construire un chemin complet vers
  un seul code fiable ; trois décisions sont confondues en un seul verdict, « certifié », qui reste à zéro, et une sortie
  vide ne permet pas de mesurer sa fiabilité ; réduire le bruit n'est pas certifier ; le rappel est négligé (59 des 130 oublis étudiés viennent
  d'abord de définitions mal compilées) ; les causes d'erreur sont jugées, pas démontrées ; l'apport du raisonnement sur
  une recherche de mots n'est pas encore montré (distinguer « Abraham sacrifie Isaac » de l'inverse). L'audit propose aussi
  de remplacer tour à tour la lecture du texte et la définition par une version vérifiée, pour voir laquelle répare
  l'erreur, et de compter les blocages qui se cumulent pour les lever ensemble.
- **Réponse de la propriétaire**, dans ses termes : « Oui d'accord », puis « Je ne veux pas non plus bacler ce qui etait
  en cours qui doit se finir proprement » (graphie d'origine).
- *Glose de l'orchestrateur :* la proposition se présentait comme un changement des priorités du 26/12 (PRI-26) ; son
  acceptation en révise donc l'organisation. La liste des problèmes de PRI-26 n'est pas retirée par le message, mais les
  chantiers qui les traitent ne continuent que s'ils servent le chemin ou le rappel, sauf les travaux en cours, qui doivent
  se finir proprement. La réserve de PRI-26 sur la PR #132 demeure
  *(levée le 31/12 par REL-31, sous les conditions de fusion)*.
- *Glose de l'orchestrateur (exécution) :* le chantier principal est le fil « Construire un chemin complet vers un code
  fiable ». Les travaux en cours (les PR #139, #142 et #132 notamment) vont à leur terme avec leurs critères, sans
  raccourci. La politique de fusion (INT-20b) est inchangée.

---

## XXIV. Arbitrages et orientations du 31/12

Message de la propriétaire du 31/12, 20 h 45 UTC, « à la suite de l'analyse des derniers développements » (douze points,
repris dans leur ordre). Tous les points ci-dessous : **auteur :** propriétaire ; **état :** décidée, sauf mention contraire (NEU-31 et un point de
PRI-31 sont remplacés par SYM-31). Les passages entre guillemets sont ses termes. La compatibilité avec les décisions antérieures est au tableau final de cette section.

### OBJ-31. Objectif prioritaire (point 1)
- La priorité est « un premier chemin complet, fiable et reproductible, allant d'une description réelle d'œuvre à des codes
  Iconclass correctement justifiés, en français et en anglais ».
- « La sophistication du noyau logique, le nombre de définitions compilées, le nombre de tests ou la quantité de
  documentation ne constituent pas en eux-mêmes des indicateurs de réussite. Ils doivent être au service de la qualité
  effective de l'indexation. »

### PUB-31. Publication et certification des codes : Q-P1, Q-P2, Q-P3 (point 2)
Questions et options : `docs/CHEMIN_COMPLET_2612.md`, § 5. (Ce Q-P1 n'est pas celui de la campagne A, § XII.)
- **Q-P1 : option C pour le premier pilote** (publication sous hypothèse, seulement pour l'inventaire du mot égal et la
  désignation) ; **B conservée « comme orientation générale à étudier à terme »** (toute nature d'hypothèse, strate par
  strate).
- **Q-P2 :** « j'autorise l'étude et la qualification distincte des liens lexicaux français non attestés, sans jamais les
  présenter comme des connaissances attestées ».
- **Q-P3 : non.** « Les codes conditionnels, même empiriquement qualifiés, ne doivent pas être confondus avec les codes
  établis dans les jalons J1, J2 et V1. »
- **Trois catégories distinctes :** codes établis ; codes conditionnels empiriquement qualifiés ; propositions
  exploratoires non qualifiées.
- « Aucune modification opportuniste des seuils ni aucun contournement des obstacles de fidélité ne sont autorisés. »
- *Glose de l'orchestrateur :* Q-P2 autorise l'étude et la qualification ; le message ne dit pas qu'une strate française
  ainsi qualifiée est publiable dans le pilote, dont l'option C exclut toute connaissance non attestée. Lecture prudente
  retenue : elle ne l'est pas sans décision.

### MUL-31. Architecture multilingue et clôture lexicale (point 3)
- **Lecture de CLO-26 pour Q-C' confirmée :** « Une clôture locale peut être étudiée aussi bien en français qu'en anglais,
  dans un périmètre explicitement défini, indépendamment évalué et révisable. » Aucune « déclaration arbitraire
  d'exhaustivité lexicale ».
- **Divergences entre versions d'un libellé :** « poursuivre vers l'option C de VER-26 : évaluer la fidélité des différentes
  versions, sans préséance systématique de l'anglais ». **Distinguer une version non formalisée, une version absente et une
  version contradictoire.**
- *Glose de l'orchestrateur :* les mentions « lecture à confirmer par la propriétaire » de `docs/ETAPE2_SENS_LIBELLES.md` et
  `docs/ARCHITECTURE_MULTILINGUE.md` sur Q-C' sont donc levées. L'option A de VER-26 reste la règle conservatoire tant que
  C n'est pas en place.

### IDE-31. Identité des entités et familles, CE7/CE8 (point 4)
- « Des variables différentes ne doivent pas nécessairement désigner des individus différents. Inversement, leur coréférence
  ne peut pas être autorisée systématiquement. »
- La distinction doit être **représentée explicitement** lorsqu'elle résulte de la cardinalité, de l'incompatibilité sémantique ou
  de la construction linguistique. Ses exemples : « un lion et un animal », « un lion et un agneau » et « deux lions » ne
  présentent pas les mêmes contraintes d'identité.
- À intégrer « dans les signatures et les protocoles de qualification des familles avant toute approbation concernée ».

### FID-31. Fidélité des définitions et D5 (point 5)
- Poursuivre **en priorité** le travail sur la fidélité des définitions et des requêtes compilées. Les résultats de FCR sont
  encourageants, mais « les quelque 49 718 définitions compilées non examinées constituent une limite importante ».
- **Étudier un mécanisme de fidélité propre aux définitions**, indépendamment du statut de leur requête correspondante.
- « Une définition ne doit jamais être considérée comme intégralement compilée lorsqu'une information sémantique
  essentielle disparaît. »

### PER-31. Contenu représenté et type de l'œuvre (point 6)
- **Distinguer explicitement :** ce que l'œuvre représente ; le type, le support, la technique ou les caractéristiques
  formelles de l'œuvre elle-même ; les entités simplement mentionnées dans son contexte historique, documentaire ou
  biographique. Toutes peuvent intéresser l'indexation patrimoniale, « mais elles ne doivent pas être confondues ».
- **Étudier deux périmètres d'indexation distincts**, le contenu représenté et les caractéristiques de l'œuvre, « avec des
  preuves et des évaluations séparées ». « Les conventions devront être fixées avant les prochaines mesures. »
- **Expressions déictiques** (« ce personnage ») : « je valide l'expérimentation sous option désactivée avant toute
  activation générale » (*glose de l'orchestrateur :* c'est l'option (c) de `docs/PORTEE_NEGATION_MODALITE.md`).
- *Glose de l'orchestrateur :* répond à la question du « type de l'œuvre » (`docs/mesures/FIGURATION_2512.md`) pour les
  mesures à venir. Les mesures déjà faites gardent leur verdict : F2 à F4 et les options de portée restent non
  qualifiées et désactivées (EVA-31 interdit de changer un critère après observation des résultats).
- *Exécution :* conventions proposées par l'orchestrateur dans `docs/PERIMETRES_INDEXATION.md` (PR #174), avec le critère
  des règles de filtrage (EVA-31).

### REL-31. Désignations relationnelles et PR #132 (point 7)
- « La mention d'un individu n'établit pas à elle seule la présence du groupe auquel il appartient. » La mention de Noé
  n'établit pas celle de ses fils ; la présence d'un seul fils de Noé n'établit pas automatiquement le groupe.
- L'appartenance partielle « peut néanmoins alimenter des propositions distinctes, explicitement conditionnelles ».
- **Partition de `Tetes` dans les signatures relationnelles : option (a), mot à mot**, « en conservant les identités
  lexicales entre la branche relationnelle et le reste de la requête ».
- « Achever les vérifications nécessaires et intégrer la PR #132 dès que ses véritables conditions de fusion sont
  satisfaites. »

### NEU-31. Méthodes statistiques et neuronales (point 8)
- **État : remplacée par SYM-31** le même jour (instructions du projet, 21 h 48 UTC). Le texte d'origine reste ci-dessous.
- « Je souhaite revenir explicitement sur la restriction générale des méthodes statistiques et neuronales. »
- **Conservé :** « un noyau de raisonnement logique formel, déterministe et vérifiable ». « En revanche, je ne vois aucune
  raison scientifique d'interdire par principe l'emploi de réseaux de neurones ou de méthodes statistiques pour améliorer
  la construction des représentations sémantiques. »
- **Autorisé : des expérimentations contrôlées**, notamment sur la désambiguïsation lexicale ; l'attribution des rôles
  sémantiques ; la résolution des coréférences ; la reconnaissance et la désambiguïsation des entités ; l'extraction des
  relations ; la distinction entre contenu représenté et contenu mentionné ; la compréhension et la compilation des libellés
  Iconclass.
- **Architecture neuro-symbolique à envisager :** « les modèles neuronaux proposent des interprétations et le noyau Prolog
  établit les conséquences logiques de ces interprétations ». Les prédictions neuronales « doivent rester identifiables
  comme telles et ne doivent pas être assimilées à des preuves ou à des connaissances certaines ».
- **Limites :** ne pas « remplacer Oedipamaas par un LLM, ni rendre son fonctionnement dépendant d'une API générative
  distante. L'autonomie, la maîtrise du coût de calcul, la traçabilité et la reproductibilité demeurent des objectifs
  centraux. »
- *Glose de l'orchestrateur :* HL-23 (hors ligne, sans LLM à l'exécution) n'est pas retirée par le message et reste en
  vigueur. Une prédiction neuronale entre donc comme hypothèse nommée, avec le modèle et sa version ; elle ne produit aucun
  code établi (lecture prudente retenue), et n'entre pas dans le K de production.

### EVA-31. Évaluation (point 9)
- Privilégier « les mesures de bout en bout sur des descriptions réelles », avec une distinction rigoureuse entre données
  de développement et données indépendantes de qualification.
- Distinguer les annotations produites par des modèles des annotations humaines. « Un accord entre plusieurs LLM ne
  constitue pas à lui seul une validation scientifique indépendante. »
- **Critères des règles de filtrage :** réflexion méthodologique autorisée, « à condition de fixer prospectivement les
  seuils, les tailles d'échantillon et les critères de non-régression ». « Il ne faut pas modifier les critères après
  observation des résultats pour faire passer une expérience. »

### INT-31. Intégration continue et organisation du travail (point 10)
- Les problèmes de reproductibilité liés à Stanza et UDPipe et les tests précédemment sautés « doivent être traités
  sérieusement ». Les versions des analyseurs, modèles linguistiques, ressources lexicales et dépendances déterminantes
  « doivent être identifiées et reproductibles ».
- « Une CI verte sur extraits ne suffit pas lorsque la modification concerne la compilation ou le raisonnement sur la base
  intégrale. »
- « Je ne veux plus d'une accumulation inutile de PR ouvertes. » « Dès qu'une PR est complète, relue, conforme aux décisions et que ses
  tests requis passent, elle doit être fusionnée sans attendre un nouvel arbitrage de ma part. »
- « Les expérimentations non qualifiées peuvent être intégrées sous une option explicitement désactivée si elles ne
  modifient pas le comportement de production. »
- « Limiter la multiplication des chantiers documentaires et privilégier les développements produisant des gains
  fonctionnels mesurables. »
- *Exécution (intégration) :* la règle des tests sur base complète est dans `docs/INTEGRATION.md`. La PR #95, suspendue
  par GRA-24 et GRA-25, est fermée sans fusion et sa branche est gardée ; les raisons sont dans son corps.

### CONS-31. Conservation des données (point 11)
- « Je n'autorise pas encore la suppression irréversible des archives en clair ou des clés de qualification. Il faut d'abord
  garantir leur sauvegarde indépendante et démontrer la restauration effective des archives chiffrées. »

### PRI-31. Suite du travail (point 12)
- *Le point (4) relève désormais du projet Neuroedipamaas (SYM-31) ; les cinq autres demeurent.*
- **Le prochain cycle se concentre principalement sur :** (1) la fidélité de la compilation ; (2) la qualification d'une
  première famille bilingue ; (3) l'amélioration de l'analyse sémantique ; (4) l'expérimentation d'approches
  neuro-symboliques ; (5) la validation sur des descriptions réelles d'œuvres ; (6) la résolution des problèmes
  d'intégration et de reproductibilité.
- La propriétaire n'est sollicitée que « lorsque subsiste un véritable arbitrage scientifique ou stratégique qui ne peut pas
  être déduit des orientations existantes ». « Les décisions techniques courantes et réversibles doivent être prises de
  manière autonome, documentées et évaluées. »

### SYM-31. Périmètre symbolique du projet (instructions du 31/12, 21 h 48 UTC)
- **Source :** instructions générales du projet, réécrites par la propriétaire une heure après le message ci-dessus (copie :
  `/mnt/project-files/registre_3112/INSTRUCTIONS_PROJET_3112_2248.md`). **Remplace NEU-31** et le point (4) de PRI-31.
- « Oedipamaas est un projet d'intelligence artificielle symbolique. » Le noyau Prolog « doit rester déterministe,
  vérifiable, autonome et indépendant d'un LLM » (§ 3).
- « Les expérimentations de nature neuro-symbolique, l'entraînement de réseaux de neurones et le développement de
  représentations sémantiques apprises relèvent d'un autre projet, Neuroedipamaas. Ne pas transférer ces chantiers dans
  Oedipamaas sans décision explicite du responsable du projet. »
- Raison donnée : « préserver l'indépendance scientifique entre ces deux approches, afin de permettre une comparaison
  rigoureuse de leurs capacités, de leurs limites, de leurs garanties et de leurs coûts ».
- « Les analyseurs linguistiques déjà prévus par l'architecture et les décisions du projet, notamment Stanza et UDPipe,
  restent autorisés dans leur rôle défini. »
- « Une comparaison avec un LLM n'est pas interdite, mais elle ne constitue pas un objectif central du projet. » Le
  fonctionnement normal du moteur ne dépend ni d'un LLM ni d'une API générative distante (§ 9).
- *Glose de l'orchestrateur :* SEL-20 (SEL.Q2) reprend sa portée du 20/12 : méthodes neuronales en comparaison, hors ligne,
  jamais dépendances du moteur ni références de vérité. Les instructions ne nomment pas les méthodes statistiques sans
  apprentissage neuronal ni représentation apprise (fréquences, par exemple) : elles restent régies par SEL-20 et SEN-24.
- *Glose de l'orchestrateur, D20 (`DECISIONS.md`, 25/11) :* elle admettait de petits modèles neuronaux locaux pour la
  syntaxe, le sens des mots et la paraphrase. Les analyseurs prévus demeurent. Lecture prudente : un modèle de sens ou de
  paraphrase relève de Neuroedipamaas, sauf décision explicite. D20 est donc remplacée en partie.
- *Glose de l'orchestrateur :* les autres paragraphes des instructions ont été comparés au registre. Ils le confirment, sans
  autre contradiction que D20 et NEU-31. Produire des annotations utilisables pour entraîner un modèle (objectif du 15/12) reste possible ;
  l'entraînement lui-même relève de l'autre projet.

### Compatibilité avec les décisions antérieures

*Glose de l'orchestrateur, demandée par la propriétaire (point 12).* Aucune contradiction n'oblige à une nouvelle décision.

| décision antérieure | effet du 31/12 |
|---|---|
| SEL-20 (SEL.Q2) : méthodes neuronales « en évaluation hors ligne, […] sans en faire des dépendances du moteur ni des références de vérité » | **maintenue** : élargie par NEU-31, puis rétablie dans sa portée par SYM-31 |
| SEN-24 : « approches symboliques de désambiguïsation lexicale » | **maintenue** (SYM-31) |
| HL-23, ORI-24, SEL-25, PRI-26 : hors ligne, sans LLM à l'exécution | **maintenues** et confirmées par SYM-31 |
| D20 (25/11) : petits modèles neuronaux locaux au moteur | **remplacée en partie** par SYM-31 : les analyseurs syntaxiques demeurent, pas les modèles de sens ni de paraphrase |
| BUT-23 : proposition de définitions écrites par un modèle de langage retirée | **maintenue** |
| OBJ-20, PERF-20 : pas de compétition contre des modèles neuronaux ; pas de dépendance à des GPU | **maintenues** |
| PRI-25 (ordre), PRI-26 (priorités) | **remplacées** par PRI-31 pour les priorités ; leurs principes demeurent, dont le refus des pertes de rappel injustifiées |
| REO-26 : un seul chantier principal, les autres en pause sauf s'ils servent ce chemin ou le rappel | **confirmée** dans son objet (OBJ-31) |
| PRI-26, REO-26 : réserve sur la PR #132 | **levée** par REL-31, sous les conditions de fusion |
| E2-25 (Q-C, option A pour le français) | **précisée** par MUL-31 : une clôture locale française est recevable aux conditions de CLO-26 |
| VER-26 : A à titre conservatoire, puis C | **maintenue et précisée** par MUL-31 : passer à C ; trois états de version à distinguer |
| QC-4, V1-24, V1-24b : jalons sur les codes certifiés | **maintenues** ; PUB-31 (Q-P3) exclut les codes conditionnels. Aucun code n'était établi au 26/12 (`docs/CHEMIN_COMPLET_2612.md`, § 5) |
| ATT-24, ATT-24b : accord de deux ressources, sinon abstention | **maintenues** pour l'attestation ; PUB-31 (Q-P2) ouvre une étude à part |
| QC-1b : contre-annotation par un modèle, pour le moment | **maintenue** ; EVA-31 demande de distinguer ces jugements des annotations humaines ; un accord entre plusieurs LLM ne vaut pas, à lui seul, validation scientifique indépendante |
| Q-R2, Q-R4 : ancrage des genres non descriptifs, codes de sujet séparés | **maintenues** ; PER-31 ajoute le périmètre des caractéristiques de l'œuvre et une expérience d'ancrage déictique, désactivée |
| INT-20b, CONS-25, DOC-26 | **maintenues** ; INT-31 ajoute l'option désactivée pour l'expérimental, et la base intégrale quand la compilation ou le raisonnement change |
| GRA-24, GRA-25 : PR #95 suspendue, mécanisme général à rechercher | **maintenues** quant au mécanisme général ; la suspension devient une fermeture |
| CONS-26 : n'effacer ni les clés ni les archives en clair avant confirmation | **maintenue** (CONS-31) |

---

## XXV. Décision du 02/01

### RES-02. Héberger le fichier des liens morphosémantiques de WordNet
- **Auteur :** propriétaire ; **date :** 02/01, 09 h 54 UTC ; **état :** exécutée (PR #205, #202 et #206).
- **Question posée, sur une carte :** « Héberger nous-mêmes le fichier de Princeton, dont la licence n'est pas écrite ? »
- **Option choisie :** « Héberger sur la branche de données ». La carte en donnait la conséquence : « La copie archivée va sur
  donnees/banc-graphes, qui est publique. La CI repasse, mais on redistribue un fichier dont le README de Princeton ne donne
  aucune licence. »
- **Fait constaté :** depuis le 01/01, Princeton ne sert plus `morphosemantic-links.xls`, et l'Internet Archive refuse les
  machines de GitHub. Aucune base ne pouvait plus se construire en CI.
- **Exécution (choix techniques de l'orchestrateur) :** la copie est au commit `4f1eb72d` de `donnees/banc-graphes`, avec sa
  provenance (`ressources_0102/princeton/LISEZMOI.md`). La CI la lit à ce commit, qui ne doit donc jamais être réécrit, après
  Princeton et sous contrôle d'empreinte. Une copie conforme reste aussi dans le cache de la CI.
- **Portée :** ce seul fichier. La décision n'autorise la redistribution d'aucune autre ressource ; les modèles d'UDPipe, en
  particulier, ne sont toujours pas redistribués.
- *Engagement écrit par l'orchestrateur avec la copie :* elle sera retirée si Princeton ou un ayant droit le demande.

---

## État des questions (tenu à jour ; dernière mise à jour : 02/01)

Quatre catégories, distinguées à la demande de la propriétaire (REP-20). Le classement des 43 questions O3, SEL, LIC et
CAH du 16/12 (`docs/BILAN_QUESTIONS_OUVERTES_1612.md`) est **historique** : son état courant est ici.

### 1. Décisions prises

Toute entrée des sections I à XXV d'auteur `propriétaire`, à l'état `décidée`, `en cours d'exécution` ou `exécutée`.
Questions du bilan du 16/12 tranchées depuis :

| identifiant | tranchée par | date |
|---|---|---|
| SEL.Q1 (= CAH.Q11), Q2, Q3, Q4, Q5, Q6, Q7, Q8, Q10 | SEL-20 | 20/12 |
| CAH.Q1, Q2, Q3, Q4, Q5, Q7, Q9, Q10, Q12, Q13, Q14 | CAH-20 | 20/12 |
| O3.Q1 (avec O3.Q8) : ce qu'une règle automatique peut retirer | LEX-20 : seulement après qualification indépendante, contre-annotation et seuil fixé d'avance | 20/12 |
| LIC.Q4 (= SEL.Q6) : DBnary et le partage à l'identique | SEL-20 : traité comme BY-SA en attendant confirmation | 20/12 |
| LIC.Q1 : contacts avec les auteurs | SEL-20 : demandes préparées, jamais envoyées automatiquement ; l'envoi reste à la propriétaire | 20/12 |
| SEL.Q2, O3.Q6, LIC.Q8 (artefacts appris, B4 du bilan) | SEL-20 (SEL.Q2) : évaluation hors ligne seulement, jamais dépendance du moteur ni référence de vérité ; confirmé par SYM-31 | 20/12, 31/12 |
| SEL.Q9 | réglée par correction de la prémisse (C8 du bilan) : B3 = politique `historique` | 16/12 |
| F-12.lecture | F-12 | 17/12 |
| Q-A, Q-B, Q-C, Q-D, Q-E, Q-F, Q-G (étape 2, `docs/ETAPE2_SENS_LIBELLES.md`) | E2-25 | 25/12 |
| QC-4 : objectifs progressifs de rappel, de couverture et de volume | QC-4 | 25/12 |
| extension du noyau aux relations entité–événement (prépositions) | NOY-26 : principe validé, avec cinq souhaits explicites | 26/12 |
| Q-H : version d'un libellé qui fait foi quand les versions divergent | VER-26 : A à titre conservatoire, puis C | 26/12 |
| codes certifiés sans clôture des inventaires de sens (options A, B, C) | CLO-26 : A dans des périmètres explicites et évalués indépendamment, B quand les garanties le permettent | 26/12 |
| modes de la sortie à deux rangs | RNG-26 : mode opérationnel (premier rang seul, déclaré) et mode exploratoire | 26/12 |
| organisation du travail : un chemin complet vers un code fiable | REO-26 : proposition de l'orchestrateur acceptée ; les travaux en cours doivent se finir proprement | 26/12 |
| Q-P1, Q-P2, Q-P3 (`docs/CHEMIN_COMPLET_2612.md`, § 5) : publication sous hypothèse et jalons | PUB-31 : C pour le premier pilote, B à étudier ; liens français non attestés étudiés à part ; les codes conditionnels ne comptent pas dans les jalons | 31/12 |
| Q-C' : clôture locale en français | MUL-31 : lecture de CLO-26 confirmée | 31/12 |
| CE7/CE8 : identité des variables dans les familles | IDE-31 : distinction explicite quand elle est justifiée, avant toute approbation | 31/12 |
| type de l'œuvre : contenu ou non | PER-31 : deux périmètres distincts à étudier, conventions fixées avant les prochaines mesures | 31/12 |
| ancrage déictique (« ce personnage ») | PER-31 : expérimentation sous option désactivée | 31/12 |
| un seul membre et le code du groupe (fils de Noé) ; partition de `Tetes` | REL-31 : non, proposition conditionnelle distincte au plus ; option (a), mot à mot | 31/12 |
| neuro-symbolique, entraînement de réseaux de neurones, représentations apprises | SYM-31 : hors d'Oedipamaas, dans le projet Neuroedipamaas, sauf décision explicite ; Stanza et UDPipe restent autorisés dans leur rôle (remplace NEU-31) | 31/12 |
| héberger `morphosemantic-links.xls`, sans licence écrite | RES-02 : oui, sur la branche de données, pour ce seul fichier | 02/01 |

### 2. Choix techniques réversibles (orchestrateur)

Pris dans le cadre fixé par la propriétaire ; aucun ne touche une garantie, une licence ou un critère d'acceptation.
Révisables par elle.

| n° | objet | choix | état |
|---|---|---|---|
| C1 | O3.Q10 catégories | noms d'abord ; verbes et adjectifs par un diagnostic O7 séparé | en vigueur |
| C2 | O3.Q2 statut K des classes | aucune nouvelle valeur de statut ; les classes qualifient la preuve d'un fait `proposee` | en vigueur |
| C3 | O3.Q3 gloses et liens de sens de DBnary | signal expérimental, en ablation (F-17) | en vigueur |
| C4 | O3.Q4 DBnary anglais | prototype C hors de K, sur échantillon, après A et B | en vigueur ; intégration encadrée par SEL-20 (SEL.Q6) |
| C5 | O3.Q5 fichier OMW du Wiktionnaire | ne pas l'employer | en vigueur |
| C6 | LIC.Q7 triangulation par wordnets étrangers | pas maintenant | en vigueur |
| C7 | SEL.Q8 noms des classes RG1 à RG4 | « rang 1 », « rangs 2-3 », « rang ≥ 4 » | confirmé par SEL-20 |
| C9 | SEL.Q10 ordre de X7.0 et X7.1 | X7.0 dès A2 et A4 tranchés | remplacé par SEL-20 (SEL.Q10) |
| C10 | CAH.Q5 outil | TSV pour le pilote | confirmé par CAH-20 |
| C11 | CAH.Q8 E3 dans X7.1 | pas de contre-annotation de E3 dans X7.1 (G0 le couvre) | en vigueur |
| C12 | CAH.Q9 campagnes « perdues » | contre-annoter les populations archivées et concevoir la nouvelle campagne avec sa contre-annotation | encadré par CAH-20 (CAH.Q7, Q9) |
| C13 | CAH.Q13 cas « H1 = agents ≠ H2 » | troisième lecteur à l'aveugle ; erreur selon H1 seul publiée | confirmé par CAH-20 |
| C14 | CAH.Q14 unité de tirage | « grappe ∩ cellule », g_h fixé avant le tirage | en vigueur, avec la condition de CAH-20 (dépendances, probabilités d'inclusion) |
| Q-A6 | emplacement des fichiers de la campagne A | cas ciblés et configuration de la couche C dans le dépôt, le reste sous `/home/user/donnees/` | en vigueur |
| Q-R9, Q-R12, Q-R16 | retirées de la liste de la propriétaire | relèvent de D5, D3 (29/11) et de l'orchestrateur | voir § XIII |

### 3. Limites démontrées

Résultats établis (contre-modèle exécuté ou mesure), qui bornent une garantie ou une méthode. Elles restent écrites
même quand une décision les traite.

| identifiant | limite | preuve | traitement |
|---|---|---|---|
| L-F31 | l'équivalence génitif du moteur = rôle du guide est fausse dans les deux sens | contre-modèles de l'analyse des conventions (§ X) | F-31 |
| L-F33 | 14 prépositions rangées sous le seul rôle `lieu` : « derrière » satisfait « devant » ; `remplace/2` masquait la perte | exécution (§ X) | F-33 |
| L-F34 | variantes à virgule lues en identité : la nécessaire tirée de la suffisante n'est pas sûre | analyse § 6 (F-34) | F-34 |
| L-B2 | (b2) fausse en tranche 2 : `attestees_seules` peut être plus fort que `complet` | CF3-03, noyau et oracle d'accord | Q-A2 (a) : (b2) restreinte |
| L-INC6c | INC-6 « par couple » n'est pas sûre | CF3-02 | Q-A5 : INC-6 par arête, diagnostic seulement |
| L-B5 | limite B5 (F2-L1) : un alias proposé que K réfute rend inconditionnelle une conclusion non certifiable sans lui | campagne A ; `docs/mesures/ETUDE_B5_F2L1_1912.md` | QB5-1 (a) ; mesure QB5-2 |
| L-INC6d | déblocage direct d'INC-6 par un alias réfuté (conflit direct isolé, vérité vide) ; F2-P1 (i) et (ii) réfutées | `inc6_direct`, `inc6_direct_non_vide` (même étude, § 8) | QB5-1 : garde-fou C_E et contre-modèles CF-07 à CF-13, f8i (#65) |
| L-X1X2 | C_E ne couvre ni un chemin réfuté sans arête réfutée (X1) ni un chemin parallèle (X2) | #65, spécification `etudes_1912/specs_arbitrages_ca/` | limites déclarées non couvertes |
| L-DES | les désignations non attestées ne sont pas représentables : `individu/3` n'a pas de statut par nom | PR #65 | INT-20 : non prises en charge tant que le statut individuel n'est pas représentable |
| L-O3 | aucune règle O1, O2-r, O3-A n'atteint le seuil strict (borne de Wilson de l'erreur ≤ 5 %) | PR #50 (moitié évaluation) | LEX-20 : « qualifier sans retirer » |
| L-C5 | les améliorations du noyau, de K et de la compilation ne se traduisent pas encore en précision du codage libre | campagne c5 (#67) | ORI-20 |
| L-ECH | aucun code juste observé dans un échantillon de résultats écartés ne prouve l'absence de perte de rappel | C5-20 | mesure des omissions de bout en bout |
| L-REP | l'égalité des comptes de codes ne garantit pas l'identité de deux états du moteur | c5 (#67) | REP-20 |
| L-DET | deux exécutions du même état du moteur divergent sur 12 textes parmi 600 ; cause : défaut de déterminisme (segmenteur UDPipe lisant tous les textes d'une langue en un seul bloc), pas le délai | `docs/CAMPAGNE_B_LOT1.md` § 8 (mesure du lot 1, #78) ; `docs/REPRODUCTIBILITE_LECTURE.md` (#84) | PRI-22 (1) : corrigé par #84 (`--immediate`), 0 écart décisionnel sur 570 textes complets ; restent dépendants de l'horloge, et signalés, les documents incomplets et le diagnostic des nécessaires interrompu ; les mesures par lots antérieures contiennent ce bruit (PRI-22b, 2) |

### 4. Questions réellement ouvertes

Formulées par des études ; **la propriétaire ne les a pas tranchées**. Le rattachement indiqué ne vaut pas décision.

| identifiant | question | source | rattachement, déclencheur |
|---|---|---|---|
| O3.Q2 à O3.Q10 (hors C1 à C5) | politique de rétention R1/R2/R3 (Q7), portée sur WOLF seul (Q9), etc. | `ETUDE_O3.md` § 6 ; bilan du 16/12, B1, B2 | B1 : après les courbes précision-couverture des prototypes ; B2 : après le prototype A |
| LIC.Q2 | WoNeF | `ETUDE_LICENCES.md` ; bilan, B10 | avant le diagnostic O7 |
| LIC.Q3, Q5, Q9 | séparation de la table E3 et du jeu d'annotations ; relecture juridique ; UDPipe 1 (NC) dans la V1 | bilan, B9 | avant toute diffusion de K, de la table E3 ou des annotations |
| LIC.Q6 | seuil de gain pour DBnary anglais (O5) | bilan, B3 | à fixer **avant** le prototype C |
| CAH.Q6 | banc de compilation : mode V ou E | `docs/CONTRE_ANNOTATION_HUMAINE.md` § 8 ; bilan, B8 | avant la contre-annotation du banc ; recommandation : mode V |
| CAH.Q8 | E3 dans X7.1 | idem | choix C11 en vigueur ; révisable |
| Q-B3 (identité) | qui relit Joseph et Jupiter/Zeus | `docs/CAMPAGNE_B_PILOTE.md` § 7 (PR #66) | quand le dossier du lot 1 est prêt |
| DES-1 | extension du format de K pour un statut individuel des désignations | PR #65 | avant la construction du K de la campagne B, si nécessaire |
| CLO-1 | raisonner relativement au périmètre d'une clôture, sans supposer son extension globale | B-20 | après la mesure d'utilité du pilote ; aucune modification du noyau avant |
| CE-H | extension de C_E aux conclusions sous hypothèses | QB5-1 | à traiter séparément, sans extrapoler les garanties |
| R-docs | qualification des genres `notice` et descriptions mixtes pour l'entraînement | R-20 | après mesure des réserves sur de véritables notices |
| PUB-31.fr | une strate française dont les liens non attestés auraient été qualifiés est-elle publiable, comme code conditionnel ? | PUB-31 (Q-P1 et Q-P2) | seulement si l'étude donne une strate au seuil ; d'ici là, non publiable |
